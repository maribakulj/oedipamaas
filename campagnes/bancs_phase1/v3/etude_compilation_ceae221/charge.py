"""Chargement commun : paires omises, compilation de la définition, atomes manquants (c3, c4)."""
import json, collections, re, pathlib, sys
M = pathlib.Path("/home/user/donnees/bancs_phase1/v3/mesure_noyau04_73f4d38")
NOMS = {"c3": "c3_vertical_attestees", "c4": "c4_vertical_complet", "c2": "c2_historique"}
def charger(cid):
    res = json.loads((M / f"resultats_{NOMS[cid]}.json").read_text())
    comp = {(x["id"], str(x["n"])): x for x in json.loads((M / f"complement_{NOMS[cid]}.json").read_text())}
    paires = []
    for c in res["cas"]:
        a = c["adaptateur"]
        for e in c["elements"]:
            k = (c["id"], str(e["n"]))
            paires.append(dict(k=k, cas=c, a=a, e=e, langue=e["langue"], ref=e["statut_a"], st=e["statut_c"], cp=comp.get(k),
                               comp=a["statut_compilation"]))
    return res, paires
def omissions(paires, ref="etablie"):
    return [p for p in paires if p["ref"] == ref and p["st"] != "etablie"]
