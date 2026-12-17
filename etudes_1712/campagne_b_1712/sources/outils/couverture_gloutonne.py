#!/usr/bin/env python3
"""Combien de clés (langue, clé) faut-il pour toucher une part donnée des (notation, langue) à atome nom requis ? (recouvrement glouton)
Usage : python3 -I couverture_gloutonne.py NOM_CLES.tsv SORTIE.txt
Mesure structurelle d'Iconclass seul (aucune fréquence de corpus). Une (notation, langue) est « touchée » si une de ses clés est retenue.
Une notation à plusieurs clés (atomes en conjonction) est touchée dès qu'une de ses clés est retenue : c'est une borne basse du travail pour la CLORE entièrement.
"""
import csv, sys, collections
nc, out = sys.argv[1:3]
par_cle = collections.defaultdict(set); univers = set()
for r in csv.DictReader(open(nc, encoding='utf-8'), delimiter='\t'):
    if r['condition'] == 'S' and r['requis'] == 'oui':
        u = (r['notation'], r['langue']); univers.add(u); par_cle[(r['langue'], r['cle'])].add(u)
reste = set(univers); choisies = []; seuils = [0.10, 0.25, 0.50, 0.75, 0.90, 1.0]; res = {}
total = len(univers)
while reste and seuils:
    k = max(par_cle, key=lambda k: len(par_cle[k] & reste))
    reste -= par_cle[k]; choisies.append(k)
    part = 1 - len(reste) / total
    while seuils and part >= seuils[0] - 1e-12:
        res[seuils.pop(0)] = len(choisies)
with open(out, 'w', encoding='utf-8') as g:
    g.write(f"(notation, langue) à atome nom requis (condition suffisante) : {total} ; clés (langue, clé) distinctes : {len(par_cle)}\n")
    for s, n in sorted(res.items()): g.write(f"clés nécessaires (recouvrement glouton) pour toucher {int(s*100)} % : {n}\n")
    g.write("10 premières clés du recouvrement : " + ', '.join(f"{k[0]}:{k[1]}" for k in choisies[:10]) + "\n")
print(open(out).read())
