#!/usr/bin/env python3
# EXPERIMENTATION (Python) : second tour de tirage (strates sous-echantillonnees). Graine fixee.
# Lancer : python3 -I tirage2.py ENTREE_TSV FEUILLE_1 SORTIE_FEUILLE_2
import csv, sys, random
ent, f1, sortie = sys.argv[1:4]
rows = list(csv.DictReader(open(ent, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
for i, r in enumerate(rows):
    r['id'] = '%s|%s|%s|%s|%s' % (r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl']); r['n'] = i
judged = {l.split('\t')[1] for l in open(f1, encoding='utf8') if not l.startswith('num')}
A = lambda r: r['C1a'] == '1'
B1 = lambda r: r['C1a'] != '1' and r['C2x'] == '1'
B2 = lambda r: r['C1a'] != '1' and r['C2x'] != '1' and r['C3'] == '1'
N = lambda r: all(r[k] == '0' for k in ('C1a', 'C2x', 'C3', 'C4')) and r['tete_sans_type'] == '0'
plan = [('fr', 'A', A, 20), ('fr', 'B1', B1, 15), ('fr', 'N', N, 20), ('en', 'A', A, 20), ('en', 'B1', B1, 15), ('en', 'B2', B2, 99)]
out = []
for lang, nm, f, k in plan:
    pool = sorted([r for r in rows if r['langue'] == lang and f(r) and r['id'] not in judged], key=lambda r: r['n'])
    rng = random.Random('20261216|tour2|%s|%s' % (lang, nm))
    s = pool if k >= len(pool) else rng.sample(pool, k)
    out += s
rng = random.Random(20261217); rng.shuffle(out)
start = 1 + sum(1 for _ in open(f1, encoding='utf8')) - 1
with open(sortie, 'w', encoding='utf8') as o:
    o.write('num\tid\tcode\tlangue\tlibelle\ttete\tprep\tcomplement\n')
    for k, r in enumerate(out, start):
        o.write('%d\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' % (k, r['id'], r['code'], r['langue'], r['libelle'], r['tete_lemmes'], r['prep'], r['compl']))
print(len(out))
