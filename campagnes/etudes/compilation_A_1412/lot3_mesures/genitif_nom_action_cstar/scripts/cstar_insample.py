#!/usr/bin/env python3
# EXPERIMENTATION (Python) : comptes BRUTS (non ponderes, en echantillon) de C* sur les 526 jugements du premier tour.
# ATTENTION : ces jugements etaient connus quand les listes de C* ont ete composees ; les chiffres sont optimistes.
# Lancer : python3 -I cstar_insample.py JUGEMENTS_TSV RELATIONS_TSV MARQUES_TSV SORTIE
import csv, sys, collections
jg, rel, mq, out = sys.argv[1:5]
rows = list(csv.DictReader(open(rel, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
marks = list(csv.DictReader(open(mq, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
key = {}
for r, m in zip(rows, marks):
    key.setdefault((r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl']), []).append(int(m['marque_cstar']))
J = list(csv.DictReader(open(jg, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
c = collections.Counter(); miss = 0
for j in J:
    k = (j['code'], j['langue'], j['prep'], j['tete'], j['complement'])
    if k not in key: miss += 1; continue
    m = max(key[k]); y = j['tete_action_O_D_N']
    c[(j['langue'], m, y)] += 1
with open(out, 'w', encoding='utf8') as o:
    o.write('# comptes bruts en echantillon (non ponderes) ; jugements non independants de la composition des listes\n')
    o.write('# non apparies : %d\nlangue\tC*\tjugement\teffectif\n' % miss)
    for k, v in sorted(c.items()): o.write('%s\t%d\t%s\t%d\n' % (*k, v))
print(open(out, encoding='utf8').read())
