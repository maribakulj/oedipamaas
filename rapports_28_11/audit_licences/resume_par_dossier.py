#!/usr/bin/env python3
"""Agrege inventaire_fichiers.tsv par ressource et par dossier (2 niveaux). Usage : python3 -I resume_par_dossier.py <inventaire_fichiers.tsv> <sortie.tsv>"""
import collections, json, sys
agg = collections.defaultdict(lambda: [0, 0, 0])
for l in list(open(sys.argv[1], encoding="utf-8"))[1:]:
    c, t, s, fo, fa = l.rstrip("\n").split("\t")
    d = "/".join(c.split("/")[:3]) if c.count("/") >= 3 else "/".join(c.split("/")[:-1]) or "."
    for r, n in json.loads(fo).items():
        a = agg[(r, "fort", d)]; a[0] += 1; a[1] += int(t); a[2] += n
    for r, n in json.loads(fa).items():
        if r not in json.loads(fo):
            a = agg[(r, "faible", d)]; a[0] += 1; a[1] += int(t); a[2] += n
with open(sys.argv[2], "w", encoding="utf-8") as f:
    f.write("ressource\tniveau\tdossier\tfichiers\toctets\toccurrences\n")
    for (r, nv, d), a in sorted(agg.items()):
        f.write(f"{r}\t{nv}\t{d}\t{a[0]}\t{a[1]}\t{a[2]}\n")
