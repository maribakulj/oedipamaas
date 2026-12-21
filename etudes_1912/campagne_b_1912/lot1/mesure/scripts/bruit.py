#!/usr/bin/env python3
"""Plancher de bruit : même état (avant), deux exécutions, sur les textes complets dans les deux. Usage : bruit.py RES/avant/compact.jsonl RES/controle_avant/compact.jsonl CORPUS SORTIE.tsv"""
import sys, os, json, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from comparer import lire_compact, corpus, diff
A = lire_compact(sys.argv[1]); B = lire_compact(sys.argv[2]); T = corpus(sys.argv[3])
ids = [i for i in B if i in A and A[i]['st'] == 'ok' and B[i]['st'] == 'ok']
D = diff(A, B, ids, T)
c = collections.Counter(d['type'] for d in D)
dist = {t: len({d['id'] for d in D if d['type'] == t}) for t in c}
with open(sys.argv[4], 'w') as g:
    g.write('mesure\tvaleur\n'); g.write(f'textes_comparables\t{len(ids)}\n')
    for t, n in sorted(c.items()): g.write(f'{t}\t{n}\ttextes {dist[t]}\n')
    for d in D:
        if d['type'] in ('gagne', 'perdu', 'statut', 'raisons', 'noms'): g.write(f"#\t{d['type']}\t{d['id']}\t{d['notation']}\n")
print(len(ids), dict(c), dist)
