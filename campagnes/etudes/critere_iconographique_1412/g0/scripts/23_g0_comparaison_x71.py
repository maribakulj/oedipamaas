"""G0 : effet du texte. Compare l'E3 de X7.1 (jugé avec le texte, dans la fiche E1/E2/K) à l'E3 « sens seul » de G0 sur les mêmes sens.
Variantes G0 calculées à partir des mêmes réponses (aucune réannotation pour changer d'option de D1) : global (consigne d'origine) ; abc = représentable ET littéral ET usuel ;
ab = représentable ET littéral ; et chaque sous-critère seul. Pour chacune : tableau croisé au niveau du sens, κ ternaire et binaire, écart de la part de « oui » et test exact de McNemar,
critère C5 (κ ≥ 0,60 et |écart| ≤ 0,10), association avec E2 de X7.1 (φ) dans X7.1 contre G0 (indice de halo), puis sensibilité et spécificité sur les appuis de X7.1 recalculées avec
l'E3 G0 (classes E1/E2/K inchangées), avec IC de Wilson et bootstrap par fiche. Aucun seuil n'est modifié d'après les résultats. Même échantillon que celui qui a suggéré E3 : exploratoire.
Référence G0 : avis concordants des deux annotateurs sur les quatre champs, sinon décision adjugée (adjudication/decisions_g0.json, mêmes champs).
Python : statistiques hors moteur, lecture seule. usage : python3 -I 23_g0_comparaison_x71.py <g0> <x71> <sortie.json>"""
import json, sys, math, random, os
from collections import Counter, defaultdict
G, D, OUT = sys.argv[1:4]
CH = ("representable", "litteral", "usuel", "e3_global"); rng = random.Random(20261214)
kg = json.load(open(f"{G}/cle/cle_g0.json"))["elements"]
A = {x["id"]: x for x in json.load(open(f"{G}/annotations/A.json"))}; B = {x["id"]: x for x in json.load(open(f"{G}/annotations/B.json"))}
chemin_adj = f"{G}/adjudication/decisions_g0.json"
adj = {x["id"]: x for x in json.load(open(chemin_adj))} if os.path.exists(chemin_adj) else {}
orig = {i: e for i, e in kg.items() if not e["doublon_de"]}
ref = {}; manque = []
for i in orig:
    if all(A[i][c] == B[i][c] for c in CH): ref[i] = {c: A[i][c] for c in CH}
    # correction de l'orchestrateur (14/12) : l'adjudication ne porte que sur les champs en désaccord ; les champs concordants gardent la valeur commune
    elif i in adj and all(c in adj[i] for c in CH if A[i][c] != B[i][c]): ref[i] = {c: (A[i][c] if A[i][c] == B[i][c] else adj[i][c]) for c in CH}
    else: manque.append(i)
if manque: print(f"ATTENTION : {len(manque)} désaccords sans décision adjugée ; ces sens sont exclus de la comparaison"); 
def conj(*v): return "non" if "non" in v else "oui" if all(x == "oui" for x in v) else "incertain"
def variantes(r):
    return {"global": r["e3_global"], "abc": conj(r["representable"], r["litteral"], r["usuel"]), "ab": conj(r["representable"], r["litteral"]),
            "representable": r["representable"], "litteral": r["litteral"], "usuel": r["usuel"]}
g0 = {i: variantes(r) for i, r in ref.items()}
par_synset = {e["s0_x71"]: i for i, e in orig.items()}
# --- X7.1 ---
cle = json.load(open(f"{D}/cle/cle_x71.json")); adj71 = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
r71 = {}
for l in ("fr", "en"):
    a = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}; b = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    for i in a:
        same = all(a[i].get(q) == b[i].get(q) for q in ("e1", "e2", "e3")) and (a[i].get("k") or {}) == (b[i].get("k") or {})
        r71[i] = a[i] if same else adj71[i]
POS = {"1": "n", "2": "v", "3": "a", "4": "r", "5": "s"}
def wn(s): return f"wn30:{s[1:]}-{POS[s[0]]}"
def classe(r, ap, s0):
    bad = {"non", "incertain"}
    if r["e1"] in bad: return "E1"
    if r.get("e2") in bad: return "E2"
    if ap["k"] == "p" and ap.get("sn") != s0 and (r.get("k") or {})[wn(ap["sn"])] in bad: return "K"
    return "ok"
def wilson(k, n, z=1.96):
    if n == 0: return None
    p = k/n; d = 1+z*z/n; c = (p+z*z/(2*n))/d; h = z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/d; return [round(c-h, 3), round(c+h, 3)]
def kappa(a, b, cats):
    n = len(a); po = sum(x == y for x, y in zip(a, b))/n; pe = sum((a.count(c)/n)*(b.count(c)/n) for c in cats)
    return (po-pe)/(1-pe) if pe < 1 else 1.0
def mcnemar_exact(b, c):
    n = b+c
    if n == 0: return 1.0
    k = min(b, c); p = sum(math.comb(n, j) for j in range(0, k+1))/2**n*2
    return round(min(1.0, p), 4)
def phi(x, y):
    a = sum(u and v for u, v in zip(x, y)); b = sum(u and not v for u, v in zip(x, y)); c = sum((not u) and v for u, v in zip(x, y)); d = sum((not u) and (not v) for u, v in zip(x, y))
    den = math.sqrt((a+b)*(c+d)*(a+c)*(b+d)); return (a*d-b*c)/den if den else None
# valeur X7.1 par sens (unanime sinon « incoherent »)
par_sens = defaultdict(list)
for i, c in cle.items():
    if c["s0"] in par_synset and par_synset[c["s0"]] in g0: par_sens[c["s0"]].append(i)
v71 = {}
for s, ids in par_sens.items():
    vals = {r71[i]["e3"] for i in ids}; v71[s] = vals.pop() if len(vals) == 1 else "incoherent"
res = {"sens_compares": len(v71), "sens_x71_incoherents_exclus_du_pairage": sum(v == "incoherent" for v in v71.values()), "g0_desaccords_sans_decision": len(manque), "variantes": {}}
CATS = ("oui", "non", "incertain")
for nom in ("global", "abc", "ab", "representable", "litteral", "usuel"):
    S = [s for s in v71 if v71[s] != "incoherent"]
    x = [v71[s] for s in S]; y = [g0[par_synset[s]][nom] for s in S]; n = len(S)
    bo = sum(u == "oui" and v != "oui" for u, v in zip(x, y)); co = sum(u != "oui" and v == "oui" for u, v in zip(x, y))
    px, py = sum(u == "oui" for u in x)/n, sum(v == "oui" for v in y)/n
    xb = [u if u == "oui" else "autre" for u in x]; yb = [v if v == "oui" else "autre" for v in y]
    k3 = kappa(x, y, CATS); kb = kappa(xb, yb, ("oui", "autre"))
    # IC bootstrap du κ binaire et de l'écart par sens
    ks, ds = [], []
    for _ in range(2000):
        ix = [rng.randrange(n) for _ in range(n)]
        try: ks.append(kappa([xb[k] for k in ix], [yb[k] for k in ix], ("oui", "autre")))
        except ZeroDivisionError: pass
        ds.append(sum(yb[k] == "oui" for k in ix)/n - sum(xb[k] == "oui" for k in ix)/n)
    ks.sort(); ds.sort()
    v = {"n_sens": n, "croise_x71_g0": {f"{u}|{w}": m for (u, w), m in sorted(Counter(zip(x, y)).items())}, "part_oui_x71": round(px, 3), "part_oui_g0": round(py, 3),
         "ecart_g0_moins_x71": round(py-px, 3), "IC95_ecart": [round(ds[int(.025*len(ds))], 3), round(ds[int(.975*len(ds))-1], 3)],
         "x71_oui_g0_pas_oui": bo, "g0_oui_x71_pas_oui": co, "p_mcnemar_exact": mcnemar_exact(bo, co),
         "kappa_ternaire": round(k3, 3), "kappa_binaire": round(kb, 3), "IC95_kappa_binaire": [round(ks[int(.025*len(ks))], 3), round(ks[int(.975*len(ks))-1], 3)]}
    v["C5"] = {"kappa_binaire_>=_0,60": kb >= .60, "|ecart|_<=_0,10": abs(py-px) <= .10}
    v["C5"]["satisfait"] = all(v["C5"].values())
    res["variantes"][nom] = v
# --- association avec E2 de X7.1 : indice de halo (élément par élément, E2 posée) ---
els = [i for i, c in cle.items() if c["s0"] in par_synset and par_synset[c["s0"]] in g0 and r71[i].get("e2") in ("oui", "non")]
fich = defaultdict(list)
for i in els: fich[(cle[i]["langue"], cle[i]["fiche"])].append(i)
def assoc(ids, nom):
    e2 = [r71[i]["e2"] == "oui" for i in ids]
    return phi([r71[i]["e3"] == "oui" for i in ids], e2), phi([g0[par_synset[cle[i]["s0"]]][nom] == "oui" for i in ids], e2)
res["association_avec_E2_x71"] = {"n_elements_E2_oui_ou_non": len(els)}
for nom in ("global", "abc", "ab", "representable", "litteral", "usuel"):
    p71, p0 = assoc(els, nom); dif = []
    fl = list(fich)
    for _ in range(1000):
        ids = [i for f in (rng.choice(fl) for _ in fl) for i in fich[f]]
        a, b = assoc(ids, nom)
        if a is not None and b is not None: dif.append(a-b)
    dif.sort()
    res["association_avec_E2_x71"][nom] = {"phi_E3_x71_E2": round(p71, 3) if p71 is not None else None, "phi_E3_g0_E2": round(p0, 3) if p0 is not None else None,
        "difference": round(p71-p0, 3) if None not in (p71, p0) else None, "IC95_boot_fiche": [round(dif[int(.025*len(dif))], 3), round(dif[int(.975*len(dif))-1], 3)] if dif else None,
        "lecture": "différence > 0 : E3 de X7.1 plus lié à E2 que l'E3 sens seul (halo possible, ou information du texte)"}
# --- sensibilité et spécificité recalculées sur les appuis de X7.1 ---
rows = []
for i, c in cle.items():
    if c["s0"] not in par_synset or par_synset[c["s0"]] not in g0: continue
    for ap in c["appuis"]:
        rows.append({"fiche": (c["langue"], c["fiche"]), "l": c["langue"], "cl": classe(r71[i], ap, c["s0"]), "x71": r71[i]["e3"], "g0": g0[par_synset[c["s0"]]]})
res["sens_spec_sur_appuis"] = {}
for nom in ("x71", "global", "abc", "ab", "representable", "litteral", "usuel"):
    val = (lambda r: r["x71"]) if nom == "x71" else (lambda r, nom=nom: r["g0"][nom])
    out = {}
    for lg in ("fr", "en", "tous"):
        R = [r for r in rows if lg == "tous" or r["l"] == lg]
        ok = [r for r in R if r["cl"] == "ok"]; ko = [r for r in R if r["cl"] != "ok"]
        if not ok or not ko: continue
        tp = sum(val(r) == "oui" for r in ok); fp = sum(val(r) == "oui" for r in ko)
        fl = sorted({r["fiche"] for r in R}); by = defaultdict(list)
        for r in R: by[r["fiche"]].append(r)
        sp = []
        for _ in range(1000):
            Rb = [r for f in (rng.choice(fl) for _ in fl) for r in by[f]]; kb_ = [r for r in Rb if r["cl"] != "ok"]
            if kb_: sp.append(sum(val(r) != "oui" for r in kb_)/len(kb_))
        sp.sort()
        out[lg] = {"E3_oui_parmi_ok": [tp, len(ok), wilson(tp, len(ok))], "E3_pas_oui_parmi_erreurs": [len(ko)-fp, len(ko), wilson(len(ko)-fp, len(ko))],
                   "IC95_boot_fiche_specificite": [round(sp[int(.025*len(sp))], 3), round(sp[int(.975*len(sp))-1], 3)],
                   "RV+": round((tp/len(ok))/(fp/len(ko)), 2) if fp else None}
    res["sens_spec_sur_appuis"][nom] = out
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1)
for nom, v in res["variantes"].items(): print(nom, {k: v[k] for k in ("n_sens", "part_oui_x71", "part_oui_g0", "ecart_g0_moins_x71", "p_mcnemar_exact", "kappa_binaire")}, v["C5"]["satisfait"])
