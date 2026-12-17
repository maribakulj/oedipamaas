"""Campagne A, lot A7 : le tableau CAS PAR CAS des 174 instances ciblées de KSA-2 : verdict du noyau contre l'attendu (ksa_juge.pl), verdict d'O1 contre l'attendu (juge_o1.py),
différentiel noyau/O1 (écarts), état d'O2 (évalué | hors_fragment avec raison | sans résultat noyau), classement des désaccords (noyau / attendu / oracle / non classé : aucun si aucun écart).
    python3 -I cas_par_cas.py"""
import json
from pathlib import Path

B = Path("/home/user/donnees/mesures/campagne_a_1712/brut")
L = lambda p: [json.loads(x) for x in open(p, encoding="utf-8") if x.strip()]
jn = {r["instance"]: r for r in L(B / "juge_noyau.jsonl")}
jo = {r["instance"]: r for r in L(B / "juge_o1.jsonl")}
o1 = {r["instance"]: r for r in L(B / "o1/ksa1.jsonl")}
o2 = {r["instance"]: r for r in L(B / "o2/ksa1.jsonl")}
lignes = ["instance\tnoyau/attendu\tO1/attendu\tdiff noyau-O1\tO2\tdésaccord (classe)"]
desaccords = 0
for i in jn:
    n, o = jn[i], jo[i]
    d = o1[i]["diff"]
    p = o2[i]
    etat = p["etat"] + (":" + ",".join(p.get("raisons", [])) if p["etat"] == "hors_fragment" else "")
    viol = [k for v in p.get("verifications", []) for k in ("S-1", "S-2", "AFF-2") if k in v and not v[k]["ok"]]
    if n["verdict"] == "ko" or o["verdict"] == "ko" or d or viol:
        desaccords += 1
        classe = "non classé (à adjuger)"
    else:
        classe = "—"
    nv = n["verdict"] + (":" + ";".join(n["raisons"])[:70] if n["verdict"] != "ok" else "")
    ov = o["verdict"] + (":" + ";".join(o["raisons"])[:70] if o["verdict"] != "ok" else "")
    lignes.append(f"{i}\t{nv}\t{ov}\t{len(d)} écart(s)\t{etat}{' VIOL:' + ','.join(viol) if viol else ''}\t{classe}")
(B.parent / "cas_par_cas.tsv").write_text("\n".join(lignes) + "\n", encoding="utf-8")
print(len(jn), "instances,", desaccords, "désaccords")
