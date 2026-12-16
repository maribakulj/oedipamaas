"""Entrée du contrefactuel : pour chaque paire, la suffisante et la nécessaire de la définition, telles que l'outil les a écrites."""
import json, sys
r = json.load(open(sys.argv[1], encoding="utf-8"))
out = []
for c in r["cas"]:
    a = c["adaptateur"]
    for e in c["elements"]:
        out.append({"id": c["id"], "n": e["n"], "langue": e["langue"], "langue_requete": e.get("langue_requete") or a.get("langue_requete", "en"),
                    "description": e["description"], "variantes": {"suff": a["suffisante"], "nec": a["necessaire"]}})
json.dump(out, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False)
print(len(out))
