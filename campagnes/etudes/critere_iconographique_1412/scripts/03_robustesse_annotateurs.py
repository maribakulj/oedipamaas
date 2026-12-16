"""E3 : robustesse de (sensibilité, spécificité) au choix de la référence E3 (A seul, B seul, accord strict, adjudiquée) et à la classe de l'appui
(définie sur la référence adjugée de E1/E2/K, inchangée). Python : statistiques exploratoires hors moteur.
usage : python3 -I 03_robustesse_annotateurs.py <dossier_x71> <sortie.json>"""
import json, sys, math
from collections import Counter
D, OUT = sys.argv[1:3]
def wilson(k, n, z=1.96):
    p = k/n; d = 1+z*z/n; c = (p+z*z/(2*n))/d; h = z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/d; return [round(c-h,3), round(c+h,3)]
cle = json.load(open(f"{D}/cle/cle_x71.json"))
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
A, B, ref = {}, {}, {}
for l in ("fr","en"):
    a = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}; b = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    A.update(a); B.update(b)
    for i in a:
        same = all(a[i].get(q) == b[i].get(q) for q in ("e1","e2","e3")) and (a[i].get("k") or {}) == (b[i].get("k") or {})
        ref[i] = a[i] if same else adj[i]
POS = {"1":"n","2":"v","3":"a","4":"r","5":"s"}
def wn(s): return f"wn30:{s[1:]}-{POS[s[0]]}"
def classe(r, ap, s0):
    bad = {"non","incertain"}
    if r["e1"] in bad: return "E1"
    if r.get("e2") in bad: return "E2"
    if ap["k"] == "p" and ap.get("sn") != s0 and (r.get("k") or {})[wn(ap["sn"])] in bad: return "K"
    return "ok"
rows = [(c["langue"], i, classe(ref[i], ap, c["s0"])) for i, c in cle.items() for ap in c["appuis"]]
defs = {
 "adjugee": lambda i: ref[i]["e3"],
 "A_seul": lambda i: A[i]["e3"], "B_seul": lambda i: B[i]["e3"],
 "accord_strict_(oui si A=B=oui, sinon non)": lambda i: "oui" if A[i]["e3"] == B[i]["e3"] == "oui" else "non",
 "indulgent_(oui si A ou B oui)": lambda i: "oui" if "oui" in (A[i]["e3"], B[i]["e3"]) else "non",
 "adjugee_incertain=oui": lambda i: "oui" if ref[i]["e3"] in ("oui","incertain") else "non",
}
out = {}
for nom, f in defs.items():
    out[nom] = {}
    for l in ("fr","en","tous"):
        R = [(i, c) for ll, i, c in rows if l == "tous" or ll == l]
        ok = [i for i, c in R if c == "ok"]; ko = [i for i, c in R if c != "ok"]
        tp = sum(f(i) == "oui" for i in ok); fp = sum(f(i) == "oui" for i in ko)
        out[nom][l] = {"E3_oui_parmi_ok": [tp, len(ok), wilson(tp, len(ok))], "E3_oui_parmi_erreurs": [fp, len(ko), wilson(fp, len(ko))],
                       "specificite": round(1-fp/len(ko), 3)}
# parmi les 54 appuis ok : provenance de la décision E3
ok_ids = [i for ll, i, c in rows if c == "ok"]
out["ok_appuis_E3_provenance"] = {"appuis_ok": len(ok_ids), "elements_ok_distincts": len(set(ok_ids)),
    "E3_accord_A_B": sum(A[i]["e3"] == B[i]["e3"] for i in ok_ids), "E3_adjuge": sum(A[i]["e3"] != B[i]["e3"] for i in ok_ids),
    "paires_A_B_sur_ok": dict(Counter(f'{A[i]["e3"]}|{B[i]["e3"]}' for i in ok_ids)),
    "senses_distincts_ok": len({cle[i]["s0"] for i in ok_ids}), "fiches_distinctes_ok": len({(cle[i]["langue"], cle[i]["fiche"]) for i in ok_ids}),
    "type_de_texte_ok": dict(Counter(cle[i]["type_de_texte"] for i in ok_ids))}
# E3 vs type de texte et vs strate des codes
json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(out, ensure_ascii=False, indent=1))
