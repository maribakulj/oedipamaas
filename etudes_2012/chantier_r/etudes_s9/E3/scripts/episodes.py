#!/usr/bin/env python3
"""Étude E3 : liste des 20 épisodes (outil d'étude hors moteur, Python justifié : expérimentation).
Usage : python3 -I episodes.py EXTRAIT.jsonl ICONCLASS_DATA_DIR DECISIONS.tsv SOURCES_PREVUES.tsv SORTIE_DIR
Règle (PROTOCOLES.md, E3) : rang par nombre d'éléments Wikidata (qid distincts) dont P1257 est la notation ou la prolonge
(préfixe de chaîne) ; parcours dans l'ordre (égalité : ordre des notations) ; on écarte une notation qui en prolonge une
déjà prise ; les autres écartements viennent de DECISIONS.tsv (jugement écrit, un code par notation parcourue).
Arrêt : 12 bibliques (71, 73) et 8 de la division 9. Une notation parcourue sans décision fait échouer le script."""
import json, sys, collections, csv, os
extrait, icdir, decfile, srcfile, out = sys.argv[1:6]
q = collections.defaultdict(set)
for l in open(extrait, encoding='utf-8'):
    d = json.loads(l); q[d['notation']].add(d['qid'])
def labels(lang):
    lab = {}
    for f in ['0_1', '2_3', '4', '5_6_7_8', '9']:
        for l in open(f'{icdir}/txt/{lang}/txt_{lang}_{f}.txt', encoding='utf-8'):
            k, _, v = l.rstrip('\n').partition('|'); lab[k] = v
    return lab
en, fr = labels('en'), labels('fr')
dec = {}
for l in open(decfile, encoding='utf-8'):
    if l.startswith('#') or not l.strip(): continue
    n, c, r = (l.rstrip('\n').split('\t') + ['', ''])[:3]
    assert n not in dec, n
    dec[n] = (c, r)
src = {}
for l in open(srcfile, encoding='utf-8'):
    if l.startswith('#') or not l.strip(): continue
    p = l.rstrip('\n').split('\t'); src[p[0]] = p[1:]
cands = [n for n in en if n and (n[:2] in ('71', '73') or n[0] == '9')]
cnt = {}
for n in cands:
    s = set()
    for m, v in q.items():
        if m.startswith(n): s |= v
    if s: cnt[n] = len(s)
ordre = sorted(cnt, key=lambda n: (-cnt[n], n))
quota = {'bible': 12, 'ovide': 8}
pris = {'bible': [], 'ovide': []}
ecarts = []
for n in ordre:
    g = 'bible' if n[:2] in ('71', '73') else 'ovide'
    if len(pris[g]) >= quota[g]: continue
    parent = next((p for p in pris[g] if n.startswith(p) and n != p), None)
    if parent:
        ecarts.append((g, n, cnt[n], 'E5', 'prolonge ' + parent)); continue
    if n not in dec:
        sys.exit(f'décision manquante : {n} ({cnt[n]}) {en[n]}')
    c, r = dec[n]
    if c == 'INCLUS': pris[g].append(n)
    else: ecarts.append((g, n, cnt[n], c, r))
os.makedirs(out, exist_ok=True)
rg = 0
with open(f'{out}/EPISODES.tsv', 'w', encoding='utf-8') as f:
    w = csv.writer(f, delimiter='\t', lineterminator='\n')
    w.writerow(['rang', 'groupe', 'notation', 'libelle_en', 'libelle_fr', 'compte_wikidata', 'source_prevue_fr', 'source_prevue_en'])
    for g in ('bible', 'ovide'):
        for n in pris[g]:
            rg += 1
            s = src[n]
            w.writerow([rg, g, n, en[n], fr.get(n, ''), cnt[n]] + s[:2])
with open(f'{out}/ECARTES.tsv', 'w', encoding='utf-8') as f:
    w = csv.writer(f, delimiter='\t', lineterminator='\n')
    w.writerow(['groupe', 'notation', 'compte_wikidata', 'code', 'raison', 'libelle_en'])
    for g, n, c, code, r in ecarts: w.writerow([g, n, c, code, r, en[n]])
print({g: len(v) for g, v in pris.items()}, 'écartées', len(ecarts), 'parcourues', len(ecarts) + 20)
