"""E3 : taux d'appuis corrects par strate de code (S1/S2), prévalence pondérée par la population de codes c5, VPP d'un filtre E3, intervalles exacts
(Clopper-Pearson) aux niveaux appui, élément, sens, fiche. Python : calcul exploratoire hors moteur.
usage : python3 -I 04_strates_et_prevalence.py <x71> <precision> <sortie.json>"""
import json, sys, math
from collections import Counter, defaultdict
D, P, OUT = sys.argv[1:4]
def cp(k, n, a=0.05):  # Clopper-Pearson par bissection sur la loi binomiale
    def cdf(x, n, p): return sum(math.comb(n, j)*p**j*(1-p)**(n-j) for j in range(0, x+1))
    def sf(x, n, p): return sum(math.comb(n, j)*p**j*(1-p)**(n-j) for j in range(x, n+1))
    lo = 0.0 if k == 0 else None; hi = 1.0 if k == n else None
    if lo is None:
        a_, b_ = 0.0, 1.0
        for _ in range(60):
            m = (a_+b_)/2
            if sf(k, n, m) < a/2: a_ = m
            else: b_ = m
        lo = (a_+b_)/2
    if hi is None:
        a_, b_ = 0.0, 1.0
        for _ in range(60):
            m = (a_+b_)/2
            if cdf(k, n, m) > a/2: a_ = m
            else: b_ = m
        hi = (a_+b_)/2
    return [round(lo, 3), round(hi, 3)]
cle = json.load(open(f"{D}/cle/cle_x71.json"))
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
pc = json.load(open(f"{P}/echantillon/cle.json")); pop = json.load(open(f"{P}/echantillon/population_effectifs.json"))["effectifs_par_langue_strate"]
ref = {}
for l in ("fr","en"):
    a = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}; b = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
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
rows = []
for i, c in cle.items():
    for ap in c["appuis"]:
        rows.append(dict(l=c["langue"], st=pc[ap["id_echantillon"]]["strate"], cl=classe(ref[i], ap, c["s0"]), e3=ref[i]["e3"], i=i, s0=c["s0"], fiche=(c["langue"], c["fiche"])))
out = {"par_strate": {}, "population_ponderee": {}, "intervalles_exacts_E3_oui_parmi_ok": {}}
for l in ("fr","en"):
    nl = sum(1 for k, v in pc.items() if v["langue"] == l)
    for st in ("S1","S2"):
        R = [r for r in rows if r["l"] == l and r["st"] == st]
        ok = [r for r in R if r["cl"] == "ok"]; ko = [r for r in R if r["cl"] != "ok"]
        out["par_strate"][f"{l}|{st}"] = {"codes_dans_echantillon": sum(1 for v in pc.values() if v["langue"] == l and v["strate"] == st), "population_codes": pop[f"{l}|{st}"],
            "appuis": len(R), "ok": len(ok), "part_ok": round(len(ok)/len(R), 3) if R else None,
            "E3_oui_parmi_ok": [sum(r["e3"]=="oui" for r in ok), len(ok)], "E3_oui_parmi_erreurs": [sum(r["e3"]=="oui" for r in ko), len(ko)]}
    # prévalence pondérée (pondération = population de codes de la strate ; on suppose le nombre d'appuis par code comparable entre strates)
    w = {st: pop[f"{l}|{st}"] for st in ("S1","S2")}; W = sum(w.values())
    po = sum(w[st]*out["par_strate"][f"{l}|{st}"]["part_ok"] for st in w)/W
    sens = sum(w[st]*(lambda o: o[0]/o[1] if o[1] else 0)(out["par_strate"][f"{l}|{st}"]["E3_oui_parmi_ok"]) * out["par_strate"][f"{l}|{st}"]["part_ok"] for st in w) / (po*W)
    fpr = sum(w[st]*(lambda o: o[0]/o[1])(out["par_strate"][f"{l}|{st}"]["E3_oui_parmi_erreurs"]) * (1-out["par_strate"][f"{l}|{st}"]["part_ok"]) for st in w) / ((1-po)*W)
    out["population_ponderee"][l] = {"prevalence_appuis_corrects": round(po, 3), "sensibilite": round(sens, 3), "taux_E3_oui_parmi_erreurs": round(fpr, 3),
        "VPP_E3_oui": round(po*sens/(po*sens+(1-po)*fpr), 3), "VPN_E3_non": round((1-po)*(1-fpr)/((1-po)*(1-fpr)+po*(1-sens)), 4),
        "note": "pondération par la population de codes de la strate ; hypothèse non vérifiée : même nombre d'appuis par code dans les deux strates"}
ok = [r for r in rows if r["cl"] == "ok"]
def niv(key):
    g = defaultdict(list)
    for r in ok: g[key(r)].append(r["e3"] == "oui")
    k = sum(any(v) for v in g.values()); k_all = sum(all(v) for v in g.values())
    return {"n": len(g), "E3_oui_(au_moins_un)": k, "E3_oui_(tous)": k_all, "CP_tous": cp(k_all, len(g))}
out["intervalles_exacts_E3_oui_parmi_ok"] = {"appuis": {"n": len(ok), "k": sum(r["e3"]=="oui" for r in ok), "CP": cp(sum(r["e3"]=="oui" for r in ok), len(ok))},
    "elements": niv(lambda r: r["i"]), "sens": niv(lambda r: r["s0"]), "fiches": niv(lambda r: r["fiche"])}
json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(out, ensure_ascii=False, indent=1))
