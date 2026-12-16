"""Prépare l'entrée de complement.pl depuis un resultats_*.json de mesurer_moteur.py."""
import json, sys
r = json.load(open(sys.argv[1], encoding="utf-8"))
out = []
for c in r["cas"]:
    a = c["adaptateur"]
    for e in c["elements"]:
        out.append({"id": c["id"], "n": e["n"], "langue": e["langue"], "langue_requete": e.get("langue_requete") or a.get("langue_requete", "en"),
                    "description": e["description"], "suffisante": a["suffisante"]})
json.dump(out, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False)
print(len(out))
