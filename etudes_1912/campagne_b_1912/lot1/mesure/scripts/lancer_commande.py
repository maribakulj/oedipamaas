#!/usr/bin/env python3
"""Mesure lot 1 (campagne B) : lance la COMMANDE du moteur (noyau 0.4, K historique, genre inconnu, délai par défaut 30 s)
sur les textes du corpus réel, pour UN état (code + base), par blocs de 50 documents, 3 processus à la fois (même protocole que
priorites_reelles/outils/hyp_noyau.py : lot JSONL, texte = titre + '. ' + description + '. ' + précisions).
Usage : python3 -I lancer_commande.py ETAT CODE_DIR BASE_DIR CORPUS_DIR SORTIE_DIR [--taille 50] [--fragments 3] [--delai-ms N] [--ids FICHIER] [--accepter-perime]
Sortie : SORTIE_DIR/brut/*.jsonl.gz (sortie brute de la commande), SORTIE_DIR/compact.jsonl (un enregistrement par document),
journal.txt. Un bloc dont le processus meurt est relancé (jusqu'à 3 passes), le premier document sans résultat est relancé seul.
Aucun repli silencieux : tout document sans résultat est listé (statut sans_sortie)."""
import sys, os, re, json, subprocess, time, argparse, glob, gzip, shutil, concurrent.futures as cf

RE_NOM = re.compile(r"[,\[]nom\(v\(\w+\),(\[(?:[^\]\\]|\\.)*\])\)")

def compact(d):
    """enregistrement compact d'un document de la sortie de la commande"""
    if d.get('erreur'): st = 'erreur'
    elif d.get('interruption'): st = 'interrompu'
    elif d.get('complet'): st = 'ok'
    else: st = 'incomplet'
    codes = []
    for c in d.get('codes') or []:
        pr = (c.get('satisfaction') or {}).get('preuves') or []
        noms = set(); al = set()
        for p in pr:
            for m in RE_NOM.findall(p.get('terme', '')): noms.add(m)
            if p.get('appui_lexical'): al.add(p['appui_lexical'])
        codes.append({'n': c['notation'], 'c': c['compilation']['statut'], 'cr': c['compilation'].get('raisons', []),
                      's': (c.get('satisfaction') or {}).get('statut'), 'cx': c.get('complet'),
                      'x': (c.get('exploitabilite') or {}).get('exploitable'), 'xr': (c.get('exploitabilite') or {}).get('raison'),
                      'h': [h['contenu'] for h in c.get('hypotheses', [])],
                      'hd': [h['contenu'] for h in c.get('hypotheses', []) if h.get('nature') == 'designation'],
                      'noms': sorted(noms), 'al': sorted(al), 'u': (c.get('usage') or {}).get('classe'),
                      'np': len(pr)})
    return {'id': d.get('document'), 'st': st, 'erreur': d.get('erreur'), 'interruption': d.get('interruption'),
            'ms': d.get('couts_ms'), 'codes': codes}

def lire(chemin):
    res = {}
    op = gzip.open if chemin.endswith('.gz') else open
    with op(chemin, 'rt', encoding='utf-8') as f:
        for l in f:
            try: d = json.loads(l)
            except ValueError: continue
            res[d['document']] = compact(d)
    return res

def main():
    ap = argparse.ArgumentParser()
    for x in ('etat', 'code', 'base', 'corpus', 'sortie'): ap.add_argument(x)
    ap.add_argument('--taille', type=int, default=50); ap.add_argument('--fragments', type=int, default=3)
    ap.add_argument('--delai-ms', type=int, default=None); ap.add_argument('--ids', default=None)
    ap.add_argument('--accepter-perime', action='store_true'); ap.add_argument('--melange', type=int, default=None, help='graine : ordre de traitement mélangé (tout préfixe traité est un échantillon aléatoire)'); ap.add_argument('--limite', type=int, default=0)
    a = ap.parse_args()
    a.sortie = os.path.abspath(a.sortie); a.base = os.path.abspath(a.base); a.code = os.path.abspath(a.code)
    brut = os.path.join(a.sortie, 'brut'); os.makedirs(brut, exist_ok=True)
    T = {}
    for lg in ('fr', 'en'):
        for l in open(os.path.join(a.corpus, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l); T[d['id']] = d
    ids = list(T)
    if a.ids: want = set(open(a.ids).read().split()); ids = [i for i in ids if i in want]
    if a.melange is not None:
        import random; random.Random(a.melange).shuffle(ids)
    if a.limite: ids = ids[:a.limite]
    env = dict(os.environ, LANG='C.utf8', LC_ALL='C.utf8', OEDIPAMAAS_UDPIPE='/home/user/donnees/udpipe-src/src/udpipe', OEDIPAMAAS_MODELES='/home/user/donnees/udpipe-modeles')
    if a.accepter_perime: env['OEDIPAMAAS_INDEX_PERIME'] = 'accepter'
    else: env.pop('OEDIPAMAAS_INDEX_PERIME', None)
    jr = open(os.path.join(a.sortie, 'journal.txt'), 'a')
    jr.write(f"== {time.strftime('%F %T')} état {a.etat} code {a.code} base {a.base} documents {len(ids)} taille {a.taille} fragments {a.fragments} délai {a.delai_ms or 'défaut'}\n")
    resultats = {}
    run = 'r' + time.strftime('%H%M') + '_'   # préfixe des fichiers de cette exécution (une reprise n'écrase pas les sorties brutes déjà gardées)
    for p in sorted(glob.glob(os.path.join(brut, 's*.jsonl.gz')) + glob.glob(os.path.join(brut, 's*.jsonl.partiel')) + glob.glob(os.path.join(brut, 's*.jsonl'))):
        r = lire(p); resultats.update(r); jr.write(f"sortie relue : {os.path.basename(p)} ({len(r)})\n")
        if not p.endswith('.gz'):   # sortie d'un processus interrompu ou mort à l'écriture du manifeste : compressée sous son nom, les lignes tronquées sont ignorées par lire()
            with open(p, 'rb') as fi, gzip.GzipFile(p.replace('.partiel', '') + '.gz', 'wb', mtime=0) as fo: shutil.copyfileobj(fi, fo)
            os.remove(p)
    def lancer(tag, ids_):
        e = os.path.join(brut, f'e{tag}.jsonl'); s = os.path.join(brut, f's{tag}.jsonl')
        with open(e, 'w', encoding='utf-8') as f:
            for i in ids_:
                d = T[i]; corps = '. '.join(x.strip() for x in (d['description'] or '', d['precisions'] or '') if x and x.strip())
                doc = {'id': i, 'titre': d['titre'].strip(), 'langue': d['langue']}
                if corps: doc['description'] = corps
                f.write(json.dumps(doc, ensure_ascii=False) + '\n')
        cmd = ['swipl', 'oedipamaas/socle/commande.pl', '--base', a.base, '--entree', e, '--sortie', s]
        if a.delai_ms: cmd += ['--delai-ms', str(a.delai_ms)]
        t0 = time.time()
        r = subprocess.run(cmd, cwd=a.code, env=env, capture_output=True, text=True)
        return tag, len(ids_), r.returncode, r.stderr[-600:], time.time() - t0
    def gz(tag):
        s = os.path.join(brut, f's{tag}.jsonl')
        if not os.path.exists(s) and os.path.exists(s + '.partiel'): os.rename(s + '.partiel', s)   # le processus est mort après l'écriture, avant le renommage (manifeste)
        if os.path.exists(s):
            with open(s, 'rb') as fi, gzip.GzipFile(s + '.gz', 'wb', mtime=0) as fo: shutil.copyfileobj(fi, fo)
            os.remove(s)
        e = os.path.join(brut, f'e{tag}.jsonl')
        if os.path.exists(e): os.remove(e)
    suspects = []
    for passe in range(1, 4):
        reste = [i for i in ids if i not in resultats and i not in suspects]
        jr.write(f"PASSE {passe} : {len(reste)} sans résultat\n"); jr.flush()
        if not reste: break
        frs = [reste[j:j + a.taille] for j in range(0, len(reste), a.taille)]
        with cf.ThreadPoolExecutor(a.fragments) as ex:
            futs = [ex.submit(lancer, f'{run}{passe}_{k}', frs[k]) for k in range(len(frs))]
            for k, fu in enumerate(futs):
                tag, n, rc, err, dt = fu.result()
                gz(tag)
                p = os.path.join(brut, f's{tag}.jsonl.gz')
                if os.path.exists(p): resultats.update(lire(p))
                jr.write(f"  bloc {tag} : {n} docs, code {rc}, {dt:.0f} s, reçus {sum(1 for i in frs[k] if i in resultats)}\n" + (err + "\n" if rc else '')); jr.flush()
                if rc:
                    prem = next((i for i in frs[k] if i not in resultats), None)
                    if prem: suspects.append(prem); jr.write(f"  bloc mort : suspect {prem}\n")
    for n_, i in enumerate(sorted(set(suspects) | {i for i in ids if i not in resultats})):
        if i in resultats: continue
        tag, n, rc, err, dt = lancer(f'{run}x_{n_}', [i]); gz(tag)
        p = os.path.join(brut, f's{tag}.jsonl.gz')
        if os.path.exists(p): resultats.update(lire(p))
        if i not in resultats: resultats[i] = {'id': i, 'st': 'sans_sortie', 'codes': [], 'erreur': None, 'interruption': None, 'ms': None}; jr.write(f"  {i} : aucun résultat (code {rc}) {err[-200:]}\n")
    with open(os.path.join(a.sortie, 'compact.jsonl'), 'w', encoding='utf-8') as g:
        for i in ids:
            if i in resultats: g.write(json.dumps(resultats[i], ensure_ascii=False) + '\n')
    from collections import Counter
    jr.write(f"fini : {dict(Counter(resultats[i]['st'] for i in ids))}\n"); jr.close()
    print(open(os.path.join(a.sortie, 'journal.txt')).read()[-1500:])

if __name__ == '__main__': main()
