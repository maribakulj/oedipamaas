#!/usr/bin/env python3
"""Libellés en/fr de notations Iconclass, lus dans iconclass.pl (base locale, commit Iconclass 0595358b).
Usage : python3 -I libelles_iconclass.py ICONCLASS.pl NOTATION [NOTATION...]
"""
import sys,re,collections
# usage: lab.py NOTATION... ; lit iconclass.pl (libelle/3) pour en et fr
pl=sys.argv[1]; args=sys.argv[2:]
want=set(args)
out=collections.defaultdict(dict)
pat=re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(en|fr)', '((?:[^'\\]|\\.)*)'\)\.$")
for l in open(pl,encoding='utf-8'):
    if not l.startswith('libelle('): continue
    m=pat.match(l.rstrip('\n'))
    if m and m.group(1).replace("\\'","'") in want:
        out[m.group(1).replace("\\'","'")][m.group(2)]=m.group(3).replace("\\'","'")
for n in args:
    print(n,'|en:',out[n].get('en'),'|fr:',out[n].get('fr'))
