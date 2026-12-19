#!/usr/bin/env python3
# EXPERIMENTATION (Python) : tirage de validation fraiche (complements des detecteurs recommandes). Graine fixee.
# Lancer : python3 -I tirage3.py ENTREE_TSV FEUILLE_PRECEDENTE SORTIE_FEUILLE_3 SORTIE_APPARTENANCE
import csv, sys, random
ent, fprev, sortie, app = sys.argv[1:5]
rows = list(csv.DictReader(open(ent, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
for i, r in enumerate(rows):
    r['id'] = '%s|%s|%s|%s|%s' % (r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl']); r['n'] = i
prev = list(csv.DictReader(open(fprev, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
judged = {p['id'] for p in prev}
F = lambda r, *ks: any(r[k] == '1' for k in ks)
comp = {
 'en': ('U3_en', lambda r: not F(r, 'C1b', 'C4ce', 'C3', 'C6en'), 40),
 'fr': ('U7_fr', lambda r: not F(r, 'C1b', 'C4ce', 'C5fr'), 50),
}
newrows = []; appart = []
for lang, (nm, f, k) in comp.items():
    pool = sorted([r for r in rows if r['langue'] == lang and r['tete_sans_type'] == '0' and f(r)], key=lambda r: r['n'])
    s = random.Random('20261216|tour3|%s' % lang).sample(pool, k)
    appart.append((lang, nm, len(pool), s))
    newrows += [r for r in s if r['id'] not in judged]
start = len(prev) + 1
with open(sortie, 'w', encoding='utf8') as o:
    o.write('num\tid\tcode\tlangue\tlibelle\ttete\tprep\tcomplement\n')
    for k, r in enumerate(newrows, start):
        o.write('%d\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' % (k, r['id'], r['code'], r['langue'], r['libelle'], r['tete_lemmes'], r['prep'], r['compl']))
with open(app, 'w', encoding='utf8') as o:
    o.write('langue\tcomplement_de\ttaille_population\tn_tires\tidentifiants\n')
    for lang, nm, N, s in appart:
        o.write('%s\t%s\t%d\t%d\t%s\n' % (lang, nm, N, len(s), ' ;; '.join(r['id'] for r in s)))
print(len(newrows), [(a[0], a[2]) for a in appart])
