#!/usr/bin/env python3
"""Mesure « hyp » : textes dont le noyau porte une hypothèse designation_supposee sur une clé (commande complète, noyau 0.4, K historique).

Usage : python3 -I hyp_noyau.py CORPUS_DIR BASE_DIR CLES.tsv LECTURE_DIR SORTIE_DIR [--fragments 3] [--taille 50] [--depot /home/user/oedipamaas] [--passes 3]
CLES.tsv : colonnes langue, cle (les clés des familles retenues) ; la commande complète n'est lancée QUE sur les textes où le lecteur a lu au moins une
de ces clés (faits_nom.tsv de LECTURE_DIR). Même commande que repro_commande.sh du diagnostic : `swipl oedipamaas/socle/commande.pl --base BASE
--entree E.jsonl --sortie S.jsonl` (raisonneur par défaut : noyau 0.4 ; K historique ; genre inconnu), mais en lot JSONL et avec le protocole natif
{"id", "titre", "description", "langue"} (texte_et_titre/3 : titre + '. ' + description).  Pour Joconde, les précisions sont jointes à la description par '. '.
Même regex que agreger_cles.py du 17/12 : designation_supposee\\([^,]*,'CLE' sur la ligne JSON du document ; la clé comptée est celle du terme (clé du moteur).
Mémoire : la commande accumule de la mémoire document après document (~4 Go et la limite de pile de 1 Go de SWI-Prolog atteinte vers 120 à 170 documents, mesuré :
un fragment de 176 documents est mort par « Stack limit (1.0Gb) exceeded » dans json_string_codes) : les documents sont donc traités par lots de 50, 3 processus à la fois
(chaque lot recharge la base : ~12 s). Chaque processus tient jusqu'à ~4 Go ; la machine a 16 Go : 3 processus par défaut (la machine a 16 Go ; 4 fragments + un autre processus lourd ont déclenché
un arrêt par manque de mémoire lors de la première exécution). Si un fragment est tué ou ne rend pas tous ses documents, les documents sans résultat sont
relancés (jusqu'à --passes passes) ; chaque reprise est écrite dans journal_hyp.txt (« PASSE n : m documents sans résultat »). Les sorties déjà présentes
dans SORTIE_DIR/brut (s*.jsonl, .jsonl.gz, .jsonl.partiel d'une exécution interrompue) sont relues et comptent comme résultats (journalisé).
Un document en erreur est compté et listé (hyp_statuts.tsv), jamais ignoré.
La sortie brute de chaque fragment est gardée compressée (brut/s*.jsonl.gz). Sorties : hyp_par_cle.tsv (langue, cle, textes_hyp), hyp_textes.tsv (id, cles),
hyp_statuts.tsv (id, statut_commande), journal_hyp.txt.
"""
import sys, os, re, json, subprocess, time, collections, argparse, glob, gzip, shutil, concurrent.futures as cf
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *

RE_HYP = re.compile(r"designation_supposee\([^,]*,'((?:[^'\\]|\\.)*)'")

def lire_resultats(chemin, jr):
    """(id -> (statut, ensemble de clés)) pour un fichier de sortie, complet ou partiel (les lignes tronquées sont ignorées et journalisées)."""
    res = {}
    op = gzip.open if chemin.endswith('.gz') else open
    with op(chemin, 'rt', encoding='utf-8') as f:
        for l in f:
            try: d = json.loads(l)
            except ValueError:
                jr.write(f"ligne tronquée ignorée dans {chemin}\n"); continue
            i = d.get('document')
            if not isinstance(i, str): raise SystemExit(f"ligne de sortie sans identifiant de document ({chemin})")
            st = 'erreur' if d.get('erreur') else 'interrompu' if d.get('interruption') else 'ok' if d.get('complet') else 'incomplet'
            res[i] = (st, {c.replace("\\'", "'") for c in RE_HYP.findall(l)})
    return res

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('corpus'); ap.add_argument('base'); ap.add_argument('cles'); ap.add_argument('lecture'); ap.add_argument('sortie')
    ap.add_argument('--fragments', type=int, default=3); ap.add_argument('--depot', default='/home/user/oedipamaas'); ap.add_argument('--passes', type=int, default=3); ap.add_argument('--taille', type=int, default=50)
    a = ap.parse_args()
    a.sortie = os.path.abspath(a.sortie); a.base = os.path.abspath(a.base); a.corpus = os.path.abspath(a.corpus)   # la commande tourne depuis le dépôt : chemins absolus
    brut = os.path.join(a.sortie, 'brut'); os.makedirs(brut, exist_ok=True)
    T = corpus(a.corpus)
    K = {(r['langue'], r['cle']) for r in lire_tsv(a.cles)}
    cibles = []; vus = set()
    for r in lire_tsv(os.path.join(a.lecture, 'faits_nom.tsv')):
        if (r['langue'], unesc(r['cle'])) in K and r['id'] not in vus:
            vus.add(r['id']); cibles.append(r['id'])
    cibles.sort()
    env = dict(os.environ, LC_ALL='C.UTF-8', OEDIPAMAAS_UDPIPE='/home/user/donnees/udpipe-src/src/udpipe', OEDIPAMAAS_MODELES='/home/user/donnees/udpipe-modeles')
    shutil.copyfile(a.cles, os.path.join(a.sortie, 'hyp_cles_mesurees.tsv'))   # les clés pour lesquelles hyp est défini (les autres : non mesuré)
    jr = open(os.path.join(a.sortie, 'journal_hyp.txt'), 'w')
    jr.write(f"textes cibles : {len(cibles)} (contiennent au moins une des {len(K)} clés)\n")
    resultats = {}
    # sorties déjà présentes (exécution interrompue)
    for p in sorted(glob.glob(os.path.join(brut, 's*.jsonl')) + glob.glob(os.path.join(brut, 's*.jsonl.gz')) + glob.glob(os.path.join(brut, 's*.jsonl.partiel'))):
        r = lire_resultats(p, jr); resultats.update(r)
        jr.write(f"sortie existante relue : {os.path.basename(p)} ({len(r)} documents)\n")
    def lancer(passe, k, ids):
        e = os.path.join(brut, f'e{passe}_{k}.jsonl'); s = os.path.join(brut, f's{passe}_{k}.jsonl')
        with open(e, 'w', encoding='utf-8') as f:
            for i in ids:
                d = T[i]; corps = '. '.join(x.strip() for x in (d['description'] or '', d['precisions'] or '') if x and x.strip())
                doc = {'id': i, 'titre': d['titre'].strip(), 'langue': d['langue']}
                if corps: doc['description'] = corps
                f.write(json.dumps(doc, ensure_ascii=False) + '\n')
        t0 = time.time()
        r = subprocess.run(['swipl', 'oedipamaas/socle/commande.pl', '--base', a.base, '--entree', e, '--sortie', s], cwd=a.depot, env=env, capture_output=True, text=True)
        return passe, k, len(ids), r.returncode, r.stderr[-800:], time.time() - t0
    suspects = []   # un fragment qui meurt (mémoire, plantage) : le premier document sans résultat est suspect ; il est relancé SEUL, hors lot
    for passe in range(1, a.passes + 1):
        reste = [i for i in cibles if i not in resultats and i not in suspects]
        jr.write(f"PASSE {passe} : {len(reste)} documents sans résultat (hors {len(suspects)} suspects)\n"); jr.flush()
        if not reste: break
        frs = [reste[j:j + a.taille] for j in range(0, len(reste), a.taille)]    # lots de a.taille documents, a.fragments processus à la fois
        with cf.ThreadPoolExecutor(a.fragments) as ex:
            futs = [ex.submit(lancer, passe, k, frs[k]) for k in range(len(frs))]
            sorties = [fu.result() for fu in futs]
        for p in sorted(glob.glob(os.path.join(brut, f's{passe}_*.jsonl')) + glob.glob(os.path.join(brut, f's{passe}_*.jsonl.partiel'))):
            resultats.update(lire_resultats(p, jr))
        for p, k, n, rc, err, dt in sorties:
            jr.write(f"  passe {p} fragment {k} : {n} documents, code de sortie {rc}, {dt:.0f} s\n" + (err + "\n" if rc else '')); jr.flush()
            if rc:
                prem = next((i for i in frs[k] if i not in resultats), None)
                if prem: suspects.append(prem); jr.write(f"  fragment {k} mort : premier document sans résultat = suspect {prem}\n")
    # suspects : un par processus, seul
    for n_, i in enumerate(sorted(set(suspects) | {i for i in cibles if i not in resultats})):
        if i in resultats: continue
        p, k, n, rc, err, dt = lancer('s', n_, [i])
        for q in glob.glob(os.path.join(brut, f's{p}_{k}.jsonl')) + glob.glob(os.path.join(brut, f's{p}_{k}.jsonl.partiel')):
            resultats.update(lire_resultats(q, jr))
        if i not in resultats:
            resultats[i] = ('plantage_commande', set()); jr.write(f"  suspect {i} relancé seul : code {rc}, aucun résultat (statut plantage_commande) {err[-300:]}\n")
        else: jr.write(f"  suspect {i} relancé seul : résultat obtenu ({dt:.0f} s)\n")
    # compression de ce qui est en clair
    for p in glob.glob(os.path.join(brut, 's*.jsonl')) + glob.glob(os.path.join(brut, 's*.jsonl.partiel')):
        with open(p, 'rb') as fi, gzip.GzipFile(p.replace('.partiel', '') + '.gz', 'wb', mtime=0) as fo: shutil.copyfileobj(fi, fo)
        os.remove(p)
    manque = [i for i in cibles if i not in resultats]
    par = collections.defaultdict(set)
    for i in cibles:
        if i in resultats:
            for c in resultats[i][1]: par[(T[i]['langue'], c)].add(i)
    ecrire_tsv(os.path.join(a.sortie, 'hyp_statuts.tsv'), ['id', 'statut_commande'], [dict(id=i, statut_commande=resultats[i][0] if i in resultats else 'sans_sortie') for i in cibles])
    ecrire_tsv(os.path.join(a.sortie, 'hyp_textes.tsv'), ['id', 'cles'], [dict(id=i, cles='|'.join(sorted(resultats[i][1])) if i in resultats else '') for i in cibles])
    ecrire_tsv(os.path.join(a.sortie, 'hyp_par_cle.tsv'), ['langue', 'cle', 'textes_hyp'],
               [dict(langue=k[0], cle=k[1], textes_hyp=len(v)) for k, v in sorted(par.items(), key=lambda x: (x[0][0], -len(x[1]), x[0][1]))])
    comptes = collections.Counter(resultats[i][0] for i in cibles if i in resultats)
    jr.write(f"documents traités : {len(cibles) - len(manque)} sur {len(cibles)} ; sans sortie : {len(manque)} ; statuts : {dict(comptes)}\n")
    for i in manque: jr.write(f"SANS_SORTIE {i}\n")
    jr.close()
    print(open(os.path.join(a.sortie, 'journal_hyp.txt')).read())
    sys.exit(3 if manque else 0)

if __name__ == '__main__':
    main()
