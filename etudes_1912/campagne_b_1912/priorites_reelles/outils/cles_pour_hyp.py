#!/usr/bin/env python3
"""Liste des clés pour lesquelles on mesure hyp : les clés du 17/12 (48) + les N premières clés du critère A du nouveau classement.
Usage : python3 -I cles_pour_hyp.py CLASSEMENT.tsv CLES_PRIORITAIRES_1712.tsv N SORTIE.tsv"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *
cl, anc, n, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
A = sorted([r for r in lire_tsv(cl) if r['critere'] == 'A'], key=lambda r: int(r['rang_A_deux']))[:n]
ks = {(r['langue'], r['cle']) for r in lire_tsv(anc)} | {(r['langue'], r['cle']) for r in A}
ecrire_tsv(out, ['langue', 'cle'], [dict(langue=a, cle=b) for a, b in sorted(ks)])
print(len(ks), 'clés')
