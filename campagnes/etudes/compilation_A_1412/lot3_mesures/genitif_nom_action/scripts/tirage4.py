#!/usr/bin/env python3
# EXPERIMENTATION (Python) : validation 4, tirage frais dans le complement (prive des relations deja jugees) des detecteurs finaux.
# Lancer : python3 -I tirage4.py ENTREE_TSV FEUILLE_PRECEDENTE SORTIE_FEUILLE_4 SORTIE_APPARTENANCE   (detecteurs.py dans le meme dossier)
import csv, sys, random, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from detecteurs import EN_R, FR_R1, FR_R2
ent, fprev, sortie, app = sys.argv[1:5]
rows = list(csv.DictReader(open(ent, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
for i, r in enumerate(rows):
    r['id'] = '%s|%s|%s|%s|%s' % (r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl']); r['n'] = i
prev = list(csv.DictReader(open(fprev, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
judged = {p['id'] for p in prev}
plan = [('en', 'EN_R', EN_R, 40), ('fr', 'FR_R1', FR_R1, 50)]
newrows = []; ap = []
for lang, nm, f, k in plan:
    comp = sorted([r for r in rows if r['langue'] == lang and r['tete_sans_type'] == '0' and not f(r)], key=lambda r: r['n'])
    rem = [r for r in comp if r['id'] not in judged]
    s = random.Random('20261216|tour4|%s' % lang).sample(rem, k)
    ap.append((lang, nm, len(comp), len(rem), s)); newrows += s
start = len(prev) + 1
with open(sortie, 'w', encoding='utf8') as o:
    o.write('num\tid\tcode\tlangue\tlibelle\ttete\tprep\tcomplement\n')
    for k, r in enumerate(newrows, start):
        o.write('%d\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' % (k, r['id'], r['code'], r['langue'], r['libelle'], r['tete_lemmes'], r['prep'], r['compl']))
with open(app, 'w', encoding='utf8') as o:
    o.write('langue\tdetecteur\tcomplement_taille\treste_non_juge\tn_tires\tidentifiants\n')
    for lang, nm, n, nr, s in ap: o.write('%s\t%s\t%d\t%d\t%d\t%s\n' % (lang, nm, n, nr, len(s), ' ;; '.join(r['id'] for r in s)))
print([(a[0], a[1], a[2], a[3]) for a in ap], len(newrows))
