#!/usr/bin/env python3
"""Joint cle_relecture.tsv (détection) et jugements_relecture.tsv (juge unique : E équivalent, N nuance, R divergence réelle, ? indécidable).
Usage : python3 -I bilan_relecture.py <dossier_etude>"""
import sys, collections
d = sys.argv[1]
cle = {}
for l in list(open(d + '/cle_relecture.tsv', encoding='utf-8'))[1:]:
    p = l.rstrip('\n').split('\t'); cle[p[0]] = p[1]
j = {}
for l in list(open(d + '/jugements_relecture.tsv', encoding='utf-8'))[1:]:
    p = l.rstrip('\n').split('\t'); j[p[1]] = p[2]
assert set(cle) == set(j), 'notations différentes'
c = collections.Counter((cle[n], j[n]) for n in cle)
for st in ('signale', 'non_signale'):
    tot = sum(v for (s, _), v in c.items() if s == st)
    print(st, tot, {jj: c[(st, jj)] for jj in 'ENR?'})

# --- valeur prédictive estimée (formule de Bayes) à partir du rappel sur les cas connus et du taux de signalement de l'échantillon
import json, math
r = json.load(open(d + '/resultats_detection.json', encoding='utf-8'))
print('\nPPV estimée = rappel*p / (rappel*p + taux_ech*(1-p)) ; p = prévalence supposée de défauts mécaniques de même type que les cas connus')
for p in (0.001, 0.003, 0.01):
    print('p =', p)
    for k, v in r['detecteurs'].items():
        rap, tx = v['rappel_sur_connus'], v['taux_signalement_echantillon']
        print('  %-12s rappel %.3f taux %.3f PPV %.3f' % (k, rap, tx, rap * p / (rap * p + tx * (1 - p)) if (rap * p + tx * (1 - p)) else float('nan')))
