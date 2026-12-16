"""E3 (X7.1 dev) : accord, tableaux croisés, halo, cohérence par sens, sensibilité/spécificité.
Justification Python : analyse exploratoire hors moteur (statistiques, bootstrap), sans lien avec l'oracle ; lecture seule des sorties X7.1.
usage : python3 -I 01_dependance.py <dossier_x71> <dossier_precision> <sortie.json>"""
import json, sys, random, math
from collections import Counter, defaultdict
D, P, OUT = sys.argv[1:4]
def wilson(k, n, z=1.96):
    if n == 0: return (None, None)
    p = k/n; d = 1+z*z/n
    c = (p+z*z/(2*n))/d; h = z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/d
    return (round(c-h, 4), round(c+h, 4))
CATS = ["oui", "non", "incertain"]
def kappa(a, b, cats=CATS):
    n = len(a); po = sum(x == y for x, y in zip(a, b))/n
    pe = sum((a.count(c)/n)*(b.count(c)/n) for c in cats)
    return (po-pe)/(1-pe)
def ac1(a, b, cats=CATS):
    n = len(a); po = sum(x == y for x, y in zip(a, b))/n
    q = len(cats); pi = {c: (a.count(c)+b.count(c))/(2*n) for c in cats}
    pe = sum(pi[c]*(1-pi[c]) for c in cats)/(q-1)
    return (po-pe)/(1-pe)
def pabak(a, b, cats=CATS):
    n = len(a); po = sum(x == y for x, y in zip(a, b))/n; q = len(cats)
    return (q*po-1)/(q-1)
cle = json.load(open(f"{D}/cle/cle_x71.json"))
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
feu = {}
A, B, ref = {}, {}, {}
for l in ("fr", "en"):
    for e in json.load(open(f"{D}/feuilles/sens_{l}.json"))["elements"]: feu[e["id"]] = e
    a = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}
    b = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    A.update(a); B.update(b)
    for i in a:
        same = all(a[i].get(q) == b[i].get(q) for q in ("e1","e2","e3")) and (a[i].get("k") or {}) == (b[i].get("k") or {})
        ref[i] = a[i] if same else adj[i]
pc = json.load(open(f"{P}/echantillon/cle.json"))
padj = {d["id"]: d for d in json.load(open(f"{P}/adjudication/decisions.json"))}
pref = {}
for l in ("fr", "en"):
    a = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_A.json"))}
    b = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_B.json"))}
    for i in a:
        pref[i] = a[i]["reponse"] if (a[i]["reponse"] == b[i]["reponse"] and a[i].get("specificite") == b[i].get("specificite")) else padj[i]["reponse"]
POS = {"1":"n","2":"v","3":"a","4":"r","5":"s"}
def wn(s): return f"wn30:{s[1:]}-{POS[s[0]]}"
def classe(r, ap, s0, lecture):
    bad = {"non"} if lecture == "indulgente" else {"non","incertain"}
    if r["e1"] in bad: return "E1"
    if r.get("e2") in bad: return "E2"
    if ap["k"] == "p" and ap.get("sn") != s0 and (r.get("k") or {})[wn(ap["sn"])] in bad: return "K"
    return "ok"
res = {}
# ---- A. accord E3
res["accord_e3"] = {}
for l in ("fr","en"):
    ids = sorted(i for i in cle if cle[i]["langue"] == l)
    a = [A[i]["e3"] for i in ids]; b = [B[i]["e3"] for i in ids]
    conf = Counter(zip(a, b))
    ab = ["oui" if x == "oui" else "non_ou_incertain" for x in a]; bb = ["oui" if x == "oui" else "non_ou_incertain" for x in b]
    sel = [(x, y) for x, y in zip(a, b) if x != "incertain" and y != "incertain"]
    res["accord_e3"][l] = {
        "n": len(ids), "accord_brut": sum(x == y for x, y in zip(a, b)),
        "kappa_ternaire": round(kappa(a, b), 3), "AC1_ternaire": round(ac1(a, b), 3), "PABAK_ternaire": round(pabak(a, b), 3),
        "kappa_binaire_oui_vs_reste": round(kappa(ab, bb, ["oui","non_ou_incertain"]), 3),
        "accord_binaire_oui_vs_reste": sum(x == y for x, y in zip(ab, bb)),
        "kappa_sans_incertain": round(kappa([x for x,_ in sel],[y for _,y in sel],["oui","non"]), 3), "n_sans_incertain": len(sel),
        "marges_A": dict(Counter(a)), "marges_B": dict(Counter(b)),
        "matrice_A_B": {f"{x}|{y}": n for (x, y), n in sorted(conf.items())},
        "reference_finale": dict(Counter(ref[i]["e3"] for i in ids))}
    # adjudication des E3 en désaccord
    dis = [i for i in ids if A[i]["e3"] != B[i]["e3"]]
    res["accord_e3"][l]["adjudication_e3"] = {"desaccords": len(dis), "decision": dict(Counter(adj[i]["e3"] for i in dis)),
        "decision_hors_des_deux_avis": sum(adj[i]["e3"] not in (A[i]["e3"], B[i]["e3"]) for i in dis),
        "desaccords_avec_incertain": sum("incertain" in (A[i]["e3"], B[i]["e3"]) for i in dis)}
# ---- B. tableaux croisés (éléments, référence finale)
res["croise_elements"] = {}
for l in ("fr","en"):
    ids = [i for i in cle if cle[i]["langue"] == l]
    res["croise_elements"][l] = {
      "E3xE1": dict(Counter(f'{ref[i]["e3"]}|{ref[i]["e1"]}' for i in ids)),
      "E3xE2": dict(Counter(f'{ref[i]["e3"]}|{ref[i].get("e2","absent")}' for i in ids)),
      "E3x(E1&E2 oui)": dict(Counter(f'{ref[i]["e3"]}|{"oui" if ref[i]["e1"]=="oui" and ref[i].get("e2")=="oui" else "autre"}' for i in ids))}
# ---- C. appuis : classe x E3 ; E3 x justesse du code
def phi(t):  # t = (a,b,c,d)
    a,b,c,d = t; den = math.sqrt((a+b)*(c+d)*(a+c)*(b+d)); return round((a*d-b*c)/den, 3) if den else None
res["appuis"] = {}
rng = random.Random(20261214)
for lecture in ("prudente","indulgente"):
    rows = []
    for i, c in cle.items():
        for ap in c["appuis"]:
            rows.append(dict(i=i, l=c["langue"], fiche=(c["langue"], c["fiche"]), cl=classe(ref[i], ap, c["s0"], lecture), e3=ref[i]["e3"],
                             e1=ref[i]["e1"], e2=ref[i].get("e2","absent"), code=ap["id_echantillon"], jus=pref[ap["id_echantillon"]], k=ap["k"], s0=c["s0"]))
    out = {}
    for l in ("fr","en","tous"):
        R = [r for r in rows if l == "tous" or r["l"] == l]
        ok = [r for r in R if r["cl"] == "ok"]; ko = [r for r in R if r["cl"] != "ok"]
        tp = sum(r["e3"] == "oui" for r in ok); fn = len(ok)-tp   # E3 oui parmi appuis corrects
        fp = sum(r["e3"] == "oui" for r in ko); tn = len(ko)-fp   # E3 oui parmi erronés
        tn_strict = sum(r["e3"] == "non" for r in ko)
        sens = tp/len(ok); spec = tn/len(ko)
        # bootstrap par fiche (grappes)
        fiches = sorted(set(r["fiche"] for r in R)); by = defaultdict(list)
        for r in R: by[r["fiche"]].append(r)
        bs = []
        for _ in range(4000):
            S = [r for f in (rng.choice(fiches) for _ in fiches) for r in by[f]]
            o = [r for r in S if r["cl"]=="ok"]; kk = [r for r in S if r["cl"]!="ok"]
            if not o or not kk: continue
            bs.append((sum(r["e3"]=="oui" for r in o)/len(o), sum(r["e3"]!="oui" for r in kk)/len(kk)))
        bs_s = sorted(x[0] for x in bs); bs_p = sorted(x[1] for x in bs)
        q = lambda v, p: round(v[int(p*(len(v)-1))], 4)
        out[l] = {"n_appuis": len(R), "n_ok": len(ok), "n_erreurs": len(ko), "fiches": len(fiches), "fiches_avec_ok": len(set(r["fiche"] for r in ok)),
                  "E3_oui_parmi_ok": [tp, len(ok), wilson(tp, len(ok))],
                  "E3_oui_parmi_erreurs": [fp, len(ko), wilson(fp, len(ko))],
                  "E3_non_strict_parmi_erreurs": [tn_strict, len(ko), wilson(tn_strict, len(ko))],
                  "sensibilite(E3 oui | ok)": round(sens, 4), "specificite(E3 non ou incertain | erreur)": round(spec, 4),
                  "boot_fiche_sens_IC95": [q(bs_s, .025), q(bs_s, .975)], "boot_fiche_spec_IC95": [q(bs_p, .025), q(bs_p, .975)],
                  "RV+": round(sens/(1-spec), 2) if spec < 1 else None, "RV-": round((1-sens)/spec, 3),
                  "OR_haldane": round(((tp+.5)*(tn+.5))/((fn+.5)*(fp+.5)), 1), "phi": phi((tp, fn, fp, tn)),
                  "precision_de_E3_oui_comme_filtre": [tp, tp+fp, wilson(tp, tp+fp)],
                  "classes_x_e3": {f'{c}|{e}': n for (c, e), n in sorted(Counter((r["cl"], r["e3"]) for r in R).items())}}
    res["appuis"][lecture] = out
    # E3 x justesse du code (appuis)
    jj = {}
    for l in ("fr","en"):
        R = [r for r in rows if r["l"] == l]
        jj[l] = {f'{r_j}|{c}|{e}': n for (r_j, c, e), n in sorted(Counter((r["jus"], "ok" if r["cl"]=="ok" else r["cl"], r["e3"]) for r in R).items())}
        jj[l+"_E3oui_par_justesse"] = {j: [sum(r["e3"]=="oui" for r in R if r["jus"]==j), sum(r["jus"]==j for r in R)] for j in ("juste","fausse")}
        # parmi erronés seulement : E3 oui selon que le code est juste ou faux
        jj[l+"_erreurs_E3oui_par_justesse"] = {j: [sum(r["e3"]=="oui" for r in R if r["jus"]==j and r["cl"]!="ok"), sum(r["jus"]==j and r["cl"]!="ok" for r in R)] for j in ("juste","fausse")}
    res["appuis"][lecture]["x_justesse_code"] = jj
    if lecture == "prudente":
        # E3 x code : un code est "E3-sain" si une preuve a tous ses appuis E3 oui
        pre = defaultdict(lambda: defaultdict(list))
        for i, c in cle.items():
            for ap in c["appuis"]: pre[ap["id_echantillon"]][ap["indice_preuve"]].append((ref[i]["e3"], classe(ref[i], ap, c["s0"], lecture)))
        tab = Counter()
        for cid, ps in pre.items():
            e3oui = any(all(e == "oui" for e, _ in v) for v in ps.values())
            sain = any(all(c == "ok" for _, c in v) for v in ps.values())
            tab[(pc[cid]["langue"], pref[cid], "preuve_toute_E3_oui" if e3oui else "aucune_preuve_toute_E3_oui", "preuve_saine" if sain else "aucune_preuve_saine")] += 1
        res["codes_x_e3"] = {"|".join(k): n for k, n in sorted(tab.items())}
        # par strate
        tab2 = Counter()
        for cid, ps in pre.items():
            e3oui = any(all(e == "oui" for e, _ in v) for v in ps.values())
            tab2[(pc[cid]["langue"], pref[cid], "E3_toute_preuve" if e3oui else "non")] += 1
        res["codes_x_e3_justesse"] = {"|".join(k): n for k, n in sorted(tab2.items())}
# ---- D. halo : association intra- vs inter-annotateur, et sens du désaccord
def yule(x, y, pos="oui"):
    a = sum(u==pos and v==pos for u,v in zip(x,y)); b = sum(u==pos and v!=pos for u,v in zip(x,y))
    c = sum(u!=pos and v==pos for u,v in zip(x,y)); d = sum(u!=pos and v!=pos for u,v in zip(x,y))
    return ((a*d-b*c)/(a*d+b*c) if (a*d+b*c) else None, (a,b,c,d))
def phi2(x, y, pos="oui"):
    a,b,c,d = yule(x,y,pos)[1]; return phi((a,b,c,d))
res["halo"] = {}
for l in ("fr","en"):
    ids = sorted(i for i in cle if cle[i]["langue"] == l)
    def v(S, i, q): return S[i].get(q, "absent")
    h = {}
    for q in ("e1","e2"):
        # on restreint aux éléments où la question est posée par les deux (e2 absent si e1 non)
        idq = [i for i in ids if v(A,i,q) != "absent" and v(B,i,q) != "absent"]
        intra = []
        for S, T in ((A,B),(B,A)):
            intra.append(phi2([v(S,i,"e3") for i in idq], [v(S,i,q) for i in idq]))
        cross = []
        for S, T in ((A,B),(B,A)):
            cross.append(phi2([v(S,i,"e3") for i in idq], [v(T,i,q) for i in idq]))
        h[q] = {"n": len(idq), "phi_intra": intra, "phi_inter": cross}
        # désaccord sur q : l'annotateur qui dit oui à q dit-il aussi plus souvent oui à E3 ?
        dd = [i for i in idq if v(A,i,q) != v(B,i,q) and "incertain" not in (v(A,i,q), v(B,i,q))]
        pos = neg = 0; egal = 0
        for i in dd:
            y, n_ = (A, B) if v(A,i,q) == "oui" else (B, A)
            ey, en_ = v(y,i,"e3"), v(n_,i,"e3")
            rk = {"oui": 2, "incertain": 1, "non": 0}
            if rk[ey] > rk[en_]: pos += 1
            elif rk[ey] < rk[en_]: neg += 1
            else: egal += 1
        h[q]["desaccord_sur_q"] = {"n": len(dd), "E3_plus_favorable_chez_celui_qui_dit_oui": pos, "E3_moins_favorable": neg, "E3_egal": egal}
        # désaccord E3 selon accord/désaccord sur q
        dis3 = lambda i: v(A,i,"e3") != v(B,i,"e3")
        ag = [i for i in idq if v(A,i,q) == v(B,i,q)]; dg = [i for i in idq if v(A,i,q) != v(B,i,q)]
        h[q]["P(desaccord E3 | accord sur q)"] = [sum(map(dis3, ag)), len(ag)]
        h[q]["P(desaccord E3 | desaccord sur q)"] = [sum(map(dis3, dg)), len(dg)]
    res["halo"][l] = h
# ---- E. cohérence par sens
res["coherence_par_sens"] = {}
for scope in ("fr","en","tous"):
    by = defaultdict(list)
    for i, c in cle.items():
        if scope == "tous" or c["langue"] == scope: by[c["s0"]].append(i)
    multi = {s: ids for s, ids in by.items() if len(ids) >= 2}
    const = sum(len({ref[i]["e3"] for i in ids}) == 1 for ids in multi.values())
    # sens à E2 variable
    var2 = {s: ids for s, ids in multi.items() if len({ref[i].get("e2","absent") for i in ids if ref[i]["e1"]=="oui"}) >= 2}
    const_var2 = sum(len({ref[i]["e3"] for i in ids}) == 1 for ids in var2.values())
    # paires d'éléments du même sens : accord E3
    pairs = [(x, y) for ids in multi.values() for k, x in enumerate(ids) for y in ids[k+1:]]
    pa = sum(ref[x]["e3"] == ref[y]["e3"] for x, y in pairs)
    # pour comparaison : accord de paires au hasard (marges)
    allids = list(cle) if scope == "tous" else [i for i in cle if cle[i]["langue"] == scope]
    pm = Counter(ref[i]["e3"] for i in allids); n = len(allids)
    pe = sum((pm[c]/n)**2 for c in pm)
    res["coherence_par_sens"][scope] = {"sens_distincts": len(by), "sens_avec_>=2_elements": len(multi), "elements_dans_ces_sens": sum(len(v) for v in multi.values()),
        "sens_E3_constant": const, "paires": len(pairs), "paires_E3_identique": pa, "accord_attendu_au_hasard": round(pe, 3),
        "sens_a_E2_variable": len(var2), "dont_E3_constant": const_var2}
    res["coherence_par_sens"][scope]["exemples_incoherents"] = [
        {"s0": s, "e3": [(ref[i]["e3"], ref[i]["e2"] if "e2" in ref[i] else "absent") for i in ids]} for s, ids in list(multi.items()) if len({ref[i]["e3"] for i in ids}) > 1][:20]
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1))
