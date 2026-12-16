"""Analyse X7.1 (dev) : types d'erreur des appuis, et lien avec la justesse adjugée des codes (précision c5).
Référence d'un élément = avis concordants, sinon décision adjugée.
Deux lectures de « incertain » : prudente (incertain = défaut) et indulgente (incertain = correct)."""
import json, sys
from collections import Counter, defaultdict
D, P = sys.argv[1], sys.argv[2]   # P = dossier precision_codage_libre
cle = json.load(open(f"{D}/cle/cle_x71.json"))
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
ref = {}
for l in ("fr", "en"):
    A = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}
    B = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    for i in A:
        same = all(A[i].get(q) == B[i].get(q) for q in ("e1", "e2", "e3")) and (A[i].get("k") or {}) == (B[i].get("k") or {})
        ref[i] = A[i] if same else adj[i]
assert set(ref) == set(cle)
# justesse adjugée des codes de l'échantillon de précision
pc = json.load(open(f"{P}/echantillon/cle.json")); padj = {d["id"]: d for d in json.load(open(f"{P}/adjudication/decisions.json"))}
pref = {}
for l in ("fr", "en"):
    A = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_A.json"))}
    B = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_B.json"))}
    for i in A:
        pref[i] = A[i]["reponse"] if (A[i]["reponse"] == B[i]["reponse"] and A[i].get("specificite") == B[i].get("specificite")) else padj[i]["reponse"]
POS = {"1": "n", "2": "v", "3": "a", "4": "r", "5": "s"}
def wn(s): return f"wn30:{s[1:]}-{POS[s[0]]}"
def defaut(r, ap, s0, lecture):
    bad = {"non"} if lecture == "indulgente" else {"non", "incertain"}
    if r["e1"] in bad: return "E1"
    if r.get("e2") in bad: return "E2"
    if ap["k"] == "p" and ap.get("sn") != s0:
        v = (r.get("k") or {})[wn(ap["sn"])]
        if v in bad: return "K"
    return "ok"
out = {}
for lecture in ("prudente", "indulgente"):
    A_ = defaultdict(Counter); E3 = defaultdict(Counter); preuves = defaultdict(lambda: defaultdict(set))
    for i, c in cle.items():
        r = ref[i]; l = c["langue"]
        for ap in c["appuis"]:
            d = defaut(r, ap, c["s0"], lecture)
            A_[l][d] += 1; E3[l][(d, r["e3"])] += 1
            preuves[ap["id_echantillon"]][ap["indice_preuve"]].add(d)
    codes = defaultdict(Counter)
    for cid, ps in preuves.items():
        l = pc[cid]["langue"]; jus = pref[cid]
        saine = any(s == {"ok"} for s in ps.values())
        if saine: cat = "une_preuve_sans_defaut_de_sens"
        elif all("E1" in s for s in ps.values()): cat = "toutes_preuves_avec_E1"
        elif all(s & {"E1"} == set() for s in ps.values()): cat = "defauts_E2_ou_K_seulement"
        else: cat = "mixte"
        codes[f"{l}|{jus}|{pc[cid]['strate']}"][cat] += 1
    out[lecture] = {"appuis": {l: dict(v) for l, v in A_.items()},
                    "appuis_x_e3": {l: {f"{a}/{b}": n for (a, b), n in v.items()} for l, v in E3.items()},
                    "codes": {k: dict(v) for k, v in sorted(codes.items())}}
json.dump(out, open(f"{D}/adjudication/analyse.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps(out, ensure_ascii=False, indent=1))
