"""Campagne A, lot A7 : le tableau des mutants (MN, MO : resultats/<id>.json de tests/mutations/mesurer.py ; MC : brut/mc_resultats.json de mesurer_mc.py) -> brut/table_mutants.md"""
import json
from pathlib import Path

R = Path("/home/user/donnees/campagne_a/KSA-2/mutants/resultats")
B = Path("/home/user/donnees/mesures/campagne_a_1712/brut")
sys_path = "/tmp/wt-ca/tests/mutations"
import sys
sys.path.insert(0, sys_path)
from mutants import MUTANTS
mc = json.loads((B / "mc_resultats.json").read_text())
L = ["| id | famille | statut | tué par (cas ciblés ou tests) | « tué par » de la spécification | cas de la spécification parmi les tueurs |", "|---|---|---|---|---|---|"]
n = {"MN": [0, 0], "MO": [0, 0], "MC": [0, 0]}
for m in MUTANTS:
    i, f = m["id"], m["famille"]
    if f == "MC":
        r = mc[i]
        statut = r["statut"]
        tu = ", ".join(r.get("echecs", [])) or ("construction refusée au setup : " + "; ".join(r.get("setup", []))[:110])
        cas = tu
        spec = ", ".join(m["tueurs_spec"])
        ok = "n/a (tests de la couche C)"
    else:
        r = json.loads((R / f"{i}.json").read_text())
        statut = r["statut"]
        cas = sorted({x["cas"] for x in r.get("tueurs", [])})
        pt = r.get("pytest_oracle_a3", {}).get("echecs", [])
        tu = ", ".join(cas) + (f" ; pytest O1 : {', '.join(pt)}" if pt else "")
        spec = ", ".join(m["tueurs_spec"])
        ok = ", ".join(sorted(set(c.lower() for c in m["tueurs_spec"]) & set(cas))) or "—"
    if f in n and not i.endswith(("6a", "6b")):
        n[f][1] += 1
        n[f][0] += 1 if statut == "tue" else 0
    L.append(f"| {i} | {f} | {statut} | {tu[:260]} | {spec[:120]} | {ok} |")
L.append("")
L.append("Score (mutants de la spécification, hors lectures fines MN6a et MN6b) : " + ", ".join(f"{k} {a}/{b}" for k, (a, b) in n.items()))
(B / "table_mutants.md").write_text("\n".join(L) + "\n", encoding="utf-8")
print("\n".join(L[-1:]))
