"""E3 au niveau du code et de la préférence entre preuves (mesure exploratoire, même échantillon que celui qui a suggéré E3).
(1) code « E3-propre » = au moins une preuve dont tous les appuis ont E3 = oui ; précision de l'ensemble mis en avant ; RV+ au niveau du code.
(2) parmi les codes à plusieurs preuves dont certaines seulement sont saines : l'E3 choisit-il une preuve saine plus souvent que le hasard ?
Python : calcul exploratoire hors moteur. usage : python3 -I 06_niveau_code.py <x71> <precision> <sortie.json>"""
import json, sys, math, random
from collections import defaultdict, Counter
D, P, OUT = sys.argv[1:4]
rng = random.Random(20261214)
def wilson(k, n, z=1.96):
    if n == 0: return None
    p = k/n; d = 1+z*z/n; c = (p+z*z/(2*n))/d; h = z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/d; return [round(c-h,3), round(c+h,3)]
cle = json.load(open(f"{D}/cle/cle_x71.json"))
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
pc = json.load(open(f"{P}/echantillon/cle.json")); padj = {d["id"]: d for d in json.load(open(f"{P}/adjudication/decisions.json"))}
ref = {}; pref = {}
for l in ("fr","en"):
    a = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}; b = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    for i in a:
        same = all(a[i].get(q) == b[i].get(q) for q in ("e1","e2","e3")) and (a[i].get("k") or {}) == (b[i].get("k") or {})
        ref[i] = a[i] if same else adj[i]
    a = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_A.json"))}; b = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_B.json"))}
    for i in a: pref[i] = a[i]["reponse"] if (a[i]["reponse"] == b[i]["reponse"] and a[i].get("specificite") == b[i].get("specificite")) else padj[i]["reponse"]
POS = {"1":"n","2":"v","3":"a","4":"r","5":"s"}
def wn(s): return f"wn30:{s[1:]}-{POS[s[0]]}"
def classe(r, ap, s0):
    bad = {"non","incertain"}
    if r["e1"] in bad: return "E1"
    if r.get("e2") in bad: return "E2"
    if ap["k"] == "p" and ap.get("sn") != s0 and (r.get("k") or {})[wn(ap["sn"])] in bad: return "K"
    return "ok"
pre = defaultdict(lambda: defaultdict(list))
for i, c in cle.items():
    for ap in c["appuis"]: pre[ap["id_echantillon"]][ap["indice_preuve"]].append((ref[i]["e3"], classe(ref[i], ap, c["s0"])))
out = {}
for l in ("fr","en","tous"):
    codes = [cid for cid in pre if l == "tous" or pc[cid]["langue"] == l]
    def propre(cid): return any(all(e == "oui" for e, _ in v) for v in pre[cid].values())
    def juste(cid): return pref[cid] == "juste"
    n = len(codes); nj = sum(map(juste, codes)); pj = sum(juste(c) for c in codes if propre(c)); np_ = sum(map(propre, codes))
    kj = pj; kf = np_-pj
    out[l] = {"codes": n, "justes": nj, "precision_ensemble": [nj, n, wilson(nj, n)],
              "codes_E3_propres": np_, "precision_des_E3_propres": [pj, np_, wilson(pj, np_)],
              "rappel_des_justes_E3_propres": [pj, nj, wilson(pj, nj)],
              "part_des_faux_E3_propres": [kf, n-nj, wilson(kf, n-nj)],
              "RV+_code": round((pj/nj)/(kf/(n-nj)), 2)}
    # préférence entre preuves
    multi = [cid for cid in codes if len(pre[cid]) >= 2]
    mix = [cid for cid in multi if any(all(c == "ok" for _, c in v) for v in pre[cid].values()) and not all(all(c == "ok" for _, c in v) for v in pre[cid].values())]
    hits = 0.0; exp = 0.0; det = []
    for cid in mix:
        prs = list(pre[cid].items())
        score = lambda v: sum(e == "oui" for e, _ in v)/len(v)
        best = max(score(v) for _, v in prs); top = [v for _, v in prs if score(v) == best]
        h = sum(all(c == "ok" for _, c in v) for v in top)/len(top)   # espérance si ex æquo départagés au hasard
        e = sum(all(c == "ok" for _, c in v) for _, v in prs)/len(prs)
        hits += h; exp += e; det.append((cid[:4], len(prs), round(h, 2), round(e, 2)))
    out[l]["preference_entre_preuves"] = {"codes_a_>=2_preuves": len(multi), "dont_preuves_saines_et_non_saines": len(mix),
        "preuve_saine_choisie_par_E3_(espérance)": round(hits, 2), "preuve_saine_au_hasard_(espérance)": round(exp, 2)}
json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(out, ensure_ascii=False, indent=1))
