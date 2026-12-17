#!/usr/bin/env python3
"""Pour chaque clé retenue, les notations « à nom » d'Iconclass (type individu ou recit, nom entre parenthèses) dont une requête compilée contient la clé.
Usage : python3 -I candidats_iconclass.py CLES_PRIORITAIRES.tsv NOM_CLES.tsv ICONCLASS.pl SORTIE.tsv
Une notation « base » est la partie jusqu'à la parenthèse fermante (11H(JOHN)0 -> 11H(JOHN)). Libellés en/fr lus dans iconclass.pl (libelle/3).
"""
import csv, sys, re, collections
cles, nomcles, icpl, out = sys.argv[1:5]
sel = {(r['langue'], r['cle']) for r in csv.DictReader(open(cles, encoding='utf-8'), delimiter='\t')}
bases = collections.defaultdict(set)
for r in csv.DictReader(open(nomcles, encoding='utf-8'), delimiter='\t'):
    k = (r['langue'], r['cle'])
    if k in sel and r['type'] in ('individu', 'recit'):
        m = re.match(r"^([0-9A-Z]+\([^)]+\))", r['notation'])
        if m and '...' not in m.group(1): bases[k].add(m.group(1))
need = {b for v in bases.values() for b in v}
lab = collections.defaultdict(dict)
pat = re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(en|fr)', '((?:[^'\\]|\\.)*)'\)\.$")
for l in open(icpl, encoding='utf-8'):
    if l.startswith('libelle('):
        m = pat.match(l.rstrip('\n'))
        if m:
            n = m.group(1).replace("\\'", "'")
            if n in need: lab[n][m.group(2)] = m.group(3).replace("\\'", "'")
with open(out, 'w', encoding='utf-8') as g:
    g.write("langue\tcle\tbase_notation\tlibelle_en\tlibelle_fr\n")
    for k in sorted(bases):
        for b in sorted(bases[k]):
            g.write(f"{k[0]}\t{k[1]}\t{b}\t{lab[b].get('en','')}\t{lab[b].get('fr','')}\n")
print(sum(len(v) for v in bases.values()), 'couples (clé, notation à nom)')
