"""Configurations syntaxiques des occurrences de marqueurs (familles F, H, O, A, D, X) : table des occurrences classées.
Usage : python3 -I 02_portee.py SORTIE_DIR"""
import sys, os, csv, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, occ, portee
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
corpus = lib.charger(avec_cles=False)
rows = []
for (lg, n), v in sorted(corpus.items()):
    for f, t in v:
        for o in occ.occurrences(lg, t):
            if o["fam"] not in "FHOADXP" : continue
            c = portee.classer(lg, t, o)
            rows.append(dict(langue=lg, notation=n, famille=o["fam"], marqueur=o["id"], texte=o["texte"], partie=o["part"], deb=o["deb"], fin_m=o["fin"], libelle=t, **c))
with open(f"{out}/occurrences_classees.tsv", "w", encoding="utf-8", newline="") as fh:
    cols = ["langue", "notation", "famille", "marqueur", "texte", "partie", "niveau", "gauche", "droite", "fin", "tete", "virgules", "reste", "deb", "fin_m", "libelle"]
    w = csv.DictWriter(fh, fieldnames=cols, delimiter="\t", extrasaction="ignore"); w.writeheader()
    for r in rows: w.writerow(r)
print(len(rows), "occurrences classées")
