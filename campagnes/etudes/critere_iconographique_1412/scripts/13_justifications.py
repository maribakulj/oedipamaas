"""Comptage indicatif (expressions régulières simples) des mots employés dans les justifications des annotateurs A/B et de l'adjudicateur de X7.1, selon la valeur
d'E3. Sert à décrire la lecture d'E3 par les annotateurs (§ 1.2 de l'étude) ; indicatif, non une mesure de validité. Python : calcul hors moteur, lecture seule.
usage : python3 -I 13_justifications.py <x71> <sortie.json>"""
import json, sys, re
from collections import Counter
D, OUT = sys.argv[1:3]
rows = []
for l in ("fr", "en"):
    for ab in "AB": rows += json.load(open(f"{D}/annotations/{l}_{ab}.json"))
adj = json.load(open(f"{D}/adjudication/decisions_x71.json"))
def cnt(texts):
    c = Counter()
    for t in texts:
        t = t.lower()
        if "iconograph" in t: c["iconograph*"] += 1
        if re.search(r"rare|peu (fréquent|employ|iconograph|courant)|guère|rarement|spécialis|technique", t): c["rarete_technicite"] += 1
        if re.search(r"fréquent|courant|constant|usuel|récurrent|central|souvent", t): c["frequence_usage"] += 1
        if re.search(r"représentable|visible|figur(e|ent)|peint|scène", t): c["representable_scene"] += 1
        if re.search(r"figuré|métaphor|idiom|abstrait", t): c["figure_abstrait"] += 1
    return dict(c)
res = {"lignes_A_B": len(rows), "A_B_tout": cnt([r["justification"] for r in rows]),
       "A_B_e3_non": [cnt([r["justification"] for r in rows if r["e3"] == "non"]), sum(r["e3"] == "non" for r in rows)],
       "A_B_e3_oui": [cnt([r["justification"] for r in rows if r["e3"] == "oui"]), sum(r["e3"] == "oui" for r in rows)],
       "adjudication_points_e3": [cnt([d["justification"] for d in adj if "e3" in d["points_tranches"]]), sum("e3" in d["points_tranches"] for d in adj)]}
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(res, ensure_ascii=False, indent=1))
