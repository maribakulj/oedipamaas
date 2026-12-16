"""E3 : test de halo intra-annotateur. Idée : si un annotateur X juge E3 en partie d'après son propre E1/E2, alors, à E1/E2 du partenaire Y fixé
(proxy de la vérité), E3_X dépend encore de E1_X/E2_X. On compare aussi phi intra (E3_X, Q_X) et inter (E3_X, Q_Y).
Limite structurelle : A et B sont des agents de même type : un halo commun aux deux n'est pas détectable par ce test.
Python : statistiques exploratoires hors moteur. usage : python3 -I 05_halo.py <x71> <sortie.json>"""
import json, sys, math, random
from collections import Counter, defaultdict
D, OUT = sys.argv[1:3]
rng = random.Random(20261214)
cle = json.load(open(f"{D}/cle/cle_x71.json"))
A, B = {}, {}
for l in ("fr","en"):
    A.update({r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}); B.update({r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))})
def phi(x, y):
    a = sum(u and v for u, v in zip(x, y)); b = sum(u and not v for u, v in zip(x, y)); c = sum((not u) and v for u, v in zip(x, y)); d = sum((not u) and (not v) for u, v in zip(x, y))
    den = math.sqrt((a+b)*(c+d)*(a+c)*(b+d)); return (a*d-b*c)/den if den else float("nan")
out = {}
for l in ("fr","en"):
    ids = sorted(i for i in cle if cle[i]["langue"] == l); res = {}
    for q in ("e1","e2"):
        idq = [i for i in ids if q in A[i] and q in B[i]]
        def stat(idl):
            intra = []; inter = []
            for X, Y in ((A,B),(B,A)):
                e3 = [X[i]["e3"] == "oui" for i in idl]
                intra.append(phi(e3, [X[i][q] == "oui" for i in idl])); inter.append(phi(e3, [Y[i][q] == "oui" for i in idl]))
            return sum(intra)/2, sum(inter)/2
        i0, x0 = stat(idq); diffs = []
        for _ in range(2000):
            s = [rng.choice(idq) for _ in idq]; a_, b_ = stat(s)
            if not (math.isnan(a_) or math.isnan(b_)): diffs.append(a_-b_)
        diffs.sort()
        # stratifié : à Q_Y fixé, E3_X oui selon Q_X
        tab = Counter()
        for X, Y in ((A,B),(B,A)):
            for i in idq: tab[(Y[i][q], X[i][q], X[i]["e3"] == "oui")] += 1
        strat = {}
        for qy in ("oui","non","incertain"):
            for qx in ("oui","non","incertain"):
                n = tab[(qy,qx,True)]+tab[(qy,qx,False)]
                if n: strat[f"Q_partenaire={qy}|Q_X={qx}"] = [tab[(qy,qx,True)], n]
        res[q] = {"n": len(idq), "phi_intra": round(i0, 3), "phi_inter": round(x0, 3), "diff_intra_moins_inter": round(i0-x0, 3), "IC95_boot": [round(diffs[int(.025*len(diffs))], 3), round(diffs[int(.975*len(diffs))], 3)], "E3_oui_selon_Q_X_et_Q_partenaire": strat}
    # désaccords : E3 diffère-t-il dans le sens de E1/E2 ?
    for q in ("e1","e2"):
        rk = {"oui": 2, "incertain": 1, "non": 0}; pos = neg = eg = 0
        for i in ids:
            if q in A[i] and q in B[i] and A[i][q] != B[i][q]:
                (y, n_) = (A, B) if rk[A[i][q]] > rk[B[i][q]] else (B, A)
                dy, dn = rk[y[i]["e3"]], rk[n_[i]["e3"]]
                pos += dy > dn; neg += dy < dn; eg += dy == dn
        res[q]["desaccord_sur_Q_(ordinal)"] = {"E3_plus_haut_chez_le_plus_favorable_sur_Q": int(pos), "plus_bas": int(neg), "egal": int(eg)}
    out[l] = res
json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(out, ensure_ascii=False, indent=1))
