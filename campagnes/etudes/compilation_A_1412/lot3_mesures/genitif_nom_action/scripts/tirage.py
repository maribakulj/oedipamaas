#!/usr/bin/env python3
# EXPERIMENTATION (Python) : tirage des echantillons, graine fixee. Lancer : python3 -I tirage.py ENTREE_TSV SORTIE_DIR
import csv, sys, random, os
ent, sortie = sys.argv[1], sys.argv[2]
rows = list(csv.DictReader(open(ent, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
for i, r in enumerate(rows):
    r['id'] = '%s|%s|%s|%s|%s' % (r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl'])
    r['n'] = i
SEED = 20261216
N = 30
plan = {'fr': ['C1a', 'C2x', 'C4', 'NON'], 'en': ['C1a', 'C2x', 'C3', 'C4', 'NON']}
def flagged(r, c):
    if c == 'NON':   # aucun des criteres C1a, C2x, C3, C4 ; tete avec un lemme de type
        return all(r[k] == '0' for k in ('C1a', 'C2x', 'C3', 'C4')) and r['tete_sans_type'] == '0'
    return r[c] == '1'
tir = {}
for lang, crits in plan.items():
    for c in crits:
        pool = sorted([r for r in rows if r['langue'] == lang and flagged(r, c)], key=lambda r: r['n'])
        rng = random.Random('%d|%s|%s' % (SEED, lang, c))
        s = rng.sample(pool, N)
        tir[(lang, c)] = (len(pool), [r['n'] for r in s])
# pool des lignes a juger (dedoublonnees), ordre melange
a_juger = sorted({n for v in tir.values() for n in v[1]})
rng = random.Random(SEED)
rng.shuffle(a_juger)
with open(os.path.join(sortie, 'tirage_appartenances.tsv'), 'w', encoding='utf8') as f:
    f.write('langue\tcritere\ttaille_population\tn_tires\tidentifiants_ligne_tsv\n')
    for (lang, c), (np_, ns) in sorted(tir.items()):
        f.write('%s\t%s\t%d\t%d\t%s\n' % (lang, c, np_, len(ns), ' ;; '.join(rows[n]['id'] for n in ns)))
with open(os.path.join(sortie, 'feuille_annotation.tsv'), 'w', encoding='utf8') as f:
    f.write('num\tid\tcode\tlangue\tlibelle\ttete\tprep\tcomplement\n')
    for k, n in enumerate(a_juger, 1):
        r = rows[n]
        f.write('%d\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' % (k, r['id'], r['code'], r['langue'], r['libelle'], r['tete_lemmes'], r['prep'], r['compl']))
print(len(a_juger), {k: v[0] for k, v in tir.items()})
