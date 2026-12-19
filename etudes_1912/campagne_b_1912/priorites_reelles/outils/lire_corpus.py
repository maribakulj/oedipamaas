#!/usr/bin/env python3
"""Étape 1 : lecture des noms par le moteur sur les 4 000 textes réels (campagne B, priorités réelles, 19/12/2026).

Usage : python3 -I lire_corpus.py CORPUS_DIR BASE_DIR SORTIE_DIR [--fragments N] [--lot N] [--limite N]
Entrées : CORPUS_DIR/textes_fr.jsonl, textes_en.jsonl (lus, jamais modifiés) ; BASE_DIR = base compilée du moteur.
Texte envoyé au moteur = ce que fait la commande (oedipamaas.pl, texte_et_titre/3) : titre + '. ' + description, FinTitre = longueur du
titre ; pour Joconde, les précisions sur le sujet sont jointes à la description par '. ' (le corpus les sépare par un saut de ligne ;
un TSV, et UDPipe, traitent mal ce séparateur : il ferait fusionner le dernier mot d'un champ avec le premier du suivant en un seul nom).
Le contrôle « texte du corpus == champs joints par \\n » est fait pour chaque ligne (erreur sinon).
Sorties (SORTIE_DIR) : entree_lecture.tsv (texte exact envoyé, échappé), faits_nom.tsv, statuts.tsv, journal_lecture.txt.
Un texte qui échoue est compté et listé dans statuts.tsv ; le script n'échoue pas silencieusement : code de sortie 3 si un fragment plante.
Appel du moteur : outils/lire_corpus.pl (copie adaptée de diagnostic_noms/scripts/lire_noms.pl), sous swipl, fragments en parallèle.
"""
import json, os, subprocess, sys, hashlib, time, argparse, concurrent.futures as cf

def esc(t):
    return t.replace('\\', '\\\\').replace('\n', '\\n').replace('\t', '\\t').replace('\r', '\\r')

def texte_moteur(d):
    titre = (d['titre'] or '').strip()
    corps = [x.strip() for x in (d.get('description') or '', d.get('precisions') or '') if x and x.strip()]
    brut = '\n'.join(x for x in [titre] + corps if x)
    if brut != d['texte']:
        raise SystemExit(f"texte du corpus différent des champs joints : {d['id']}")
    if not titre:
        raise SystemExit(f"titre vide : {d['id']}")
    return (titre + '. ' + '. '.join(corps)) if corps else titre, len(titre)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('corpus'); ap.add_argument('base'); ap.add_argument('sortie')
    ap.add_argument('--fragments', type=int, default=4); ap.add_argument('--lot', type=int, default=1)
    ap.add_argument('--limite', type=int, default=0, help='essai : n premiers textes de chaque langue')
    a = ap.parse_args()
    here = os.path.dirname(os.path.abspath(__file__))
    os.makedirs(a.sortie, exist_ok=True)
    lignes = []
    for lg in ('fr', 'en'):
        n = 0
        for l in open(os.path.join(a.corpus, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l)
            if d['langue'] != lg: raise SystemExit(f"langue inattendue {d['id']}")
            t, ft = texte_moteur(d)
            lignes.append((d['id'], lg, t, ft)); n += 1
            if a.limite and n >= a.limite: break
    if len({x[0] for x in lignes}) != len(lignes): raise SystemExit('identifiants dupliqués')
    entree = os.path.join(a.sortie, 'entree_lecture.tsv')
    with open(entree, 'w', encoding='utf-8') as f:
        for i, lg, t, ft in lignes: f.write(f"{i}\t{lg}\t{esc(t)}\t{ft}\n")
    # fragments : tranches contiguës dans chaque langue (un lot ne mélange pas les langues ; le .pl coupe aux changements de langue)
    frs = [[] for _ in range(a.fragments)]
    for k, x in enumerate(lignes): frs[k * a.fragments // len(lignes)].append(x)
    env = dict(os.environ, LC_ALL='C.UTF-8', OEDIPAMAAS_UDPIPE='/home/user/donnees/udpipe-src/src/udpipe',
               OEDIPAMAAS_MODELES='/home/user/donnees/udpipe-modeles')
    tmp = os.path.join(a.sortie, 'fragments'); os.makedirs(tmp, exist_ok=True)
    def lancer(k):
        e = os.path.join(tmp, f'e{k}.tsv'); n = os.path.join(tmp, f'n{k}.tsv'); s = os.path.join(tmp, f's{k}.tsv')
        with open(e, 'w', encoding='utf-8') as f:
            for i, lg, t, ft in frs[k]: f.write(f"{i}\t{lg}\t{esc(t)}\t{ft}\n")
        t0 = time.time()
        r = subprocess.run(['swipl', os.path.join(here, 'lire_corpus.pl'), a.base, f'--entree={e}', f'--noms={n}', f'--statuts={s}', f'--lot={a.lot}'],
                           env=env, capture_output=True, text=True)
        return k, r.returncode, r.stderr[-2000:], time.time() - t0
    t0 = time.time(); bad = 0
    with cf.ThreadPoolExecutor(a.fragments) as ex, open(os.path.join(a.sortie, 'journal_lecture.txt'), 'w') as jr:
        for k, rc, err, dt in ex.map(lancer, range(a.fragments)):
            jr.write(f"fragment {k} : {len(frs[k])} textes, code {rc}, {dt:.0f} s\n{err}\n"); bad += rc != 0
    # fusion dans l'ordre d'entrée
    with open(os.path.join(a.sortie, 'faits_nom.tsv'), 'w', encoding='utf-8') as g:
        g.write("id\tlangue\ttete\tnom_brut\tcle\tassertion\tdebut\tfin\n")
        for k in range(a.fragments):
            p = os.path.join(tmp, f'n{k}.tsv')
            if os.path.exists(p): g.write(open(p, encoding='utf-8').read())
    with open(os.path.join(a.sortie, 'statuts.tsv'), 'w', encoding='utf-8') as g:
        g.write("id\tlangue\tstatut\tn_faits_nom\tmessage\n")
        for k in range(a.fragments):
            p = os.path.join(tmp, f's{k}.tsv')
            if os.path.exists(p): g.write(open(p, encoding='utf-8').read())
    st = {}
    for l in open(os.path.join(a.sortie, 'statuts.tsv'), encoding='utf-8').read().splitlines()[1:]:
        c = l.split('\t'); st[c[0]] = c[2]
    manque = [x[0] for x in lignes if x[0] not in st]
    with open(os.path.join(a.sortie, 'journal_lecture.txt'), 'a') as jr:
        jr.write(f"textes : {len(lignes)} ; statuts écrits : {len(st)} ; sans statut : {len(manque)} ; durée {time.time()-t0:.0f} s\n")
        for s in sorted(set(st.values())): jr.write(f"  {s} : {sum(1 for v in st.values() if v == s)}\n")
        for i in manque: jr.write(f"SANS_STATUT {i}\n")
    print(open(os.path.join(a.sortie, 'journal_lecture.txt')).read())
    sys.exit(3 if bad or manque else 0)

if __name__ == '__main__':
    main()
