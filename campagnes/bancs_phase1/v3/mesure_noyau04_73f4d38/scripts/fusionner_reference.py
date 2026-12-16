"""Fusionne la référence de développement la plus récente : reference.json (v3, 216 cas) dont les familles rq, ep, mn
sont remplacées par la v3.2 (reference_v3_2/, qui complète la v3.1). Même format que reference.json
({id: {statut_synthetique, variantes: {n: statut}, axes, axes_variantes}}), lu par mesurer_moteur.py (--reference).
Les axes d'un élément dont le statut a changé sont retirés : l'outil les recalcule du statut (AXES)."""
import json, sys, pathlib
V3 = pathlib.Path("/home/user/donnees/bancs_phase1/v3")
R = json.loads((V3 / "reference.json").read_text())
sortie = {}
changes = []
for k, r in R.items():
    sortie[k] = json.loads(json.dumps(r))
for fam in ("reference_quantification", "espace_partie_temps", "modalite_negation_contextes"):
    for e in json.loads((V3 / "reference_v3_2" / f"{fam}.json").read_text()):
        r = sortie[e["id"]]
        if r["statut_synthetique"] != e["statut_reference"]:
            changes.append((e["id"], "base", r["statut_synthetique"], e["statut_reference"]))
            r["statut_synthetique"] = e["statut_reference"]; r["axes"] = None
        for v in e["variantes"]:
            n = str(v["n"])
            if r["variantes"][n] != v["statut_reference"]:
                changes.append((v["id"], n, r["variantes"][n], v["statut_reference"]))
                r["variantes"][n] = v["statut_reference"]; r["axes_variantes"][n] = None
    
for r in sortie.values():
    if r["axes"] is None: del r["axes"]
    r["axes_variantes"] = {n: a for n, a in r["axes_variantes"].items() if a is not None}
pathlib.Path(sys.argv[1]).write_text(json.dumps(sortie, ensure_ascii=False, indent=1), encoding="utf-8")
print(len(sortie), "cas ;", len(changes), "éléments changés par la v3.2")
