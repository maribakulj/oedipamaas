"""Partie A.2 : les preuves « possibles de rang minimal » (q4d) ont-elles le même coût que la preuve du noyau ?
python3 -I cout_egal.py ETUDE_DIR SORTIE_JSON
Lit seulement : rejeu/preuves_paires.json, rejeu/alternatives.jsonl, q4d_ordre_par_rang_cumule.json.
Coût par candidat (satisfaction.pl, candidats_d_atome/4) : L = |hypotheses_d_appui|. Entre deux sens témoins S0, S0' d'un même
appui (même clé (LT,LQ,Cat,W,T), même occurrence, même atome), seules les hypothèses de connaissance du lien (HypsK, `nh` de la table)
diffèrent : sens_suppose / sens_inventorie / négations possibles ne dépendent pas de S0. Donc L(S0') - L(S0) = nh(S0') - nh(S0).
"""
import collections, json, sys
D, OUT = sys.argv[1], sys.argv[2]
paires = json.load(open(D + "/rejeu/preuves_paires.json", encoding="utf-8"))
alts = {}
for l in open(D + "/rejeu/alternatives.jsonl", encoding="utf-8"):
    j = json.loads(l)
    alts[j["id"]] = j
q4d = json.load(open(D + "/q4d_ordre_par_rang_cumule.json", encoding="utf-8"))

def s0_lien(lien):
    return lien["s0"] if lien["k"] == "couverture" else lien["ch"][0]

def alt_de(cle, s0):
    for a in alts[cle]["alts"]:
        if a["s0"] == s0:
            return a
    return None

def occurrences(pj):
    """mêmes règles que q4d_ordre.analyse_preuve : appuis lexicaux par occurrence ; les occurrences toutes en couverture sont ignorées"""
    ap = [j for j in pj["liens"] if j.get("cle") is not None and j["lien"]["k"] in ("chemin", "couverture")]
    par_o = collections.OrderedDict()
    for j in ap:
        par_o.setdefault(j["o"], []).append(j)
    res = []
    for o, js in par_o.items():
        if all(j["lien"]["k"] == "couverture" for j in js):
            continue
        comm = None
        for j in js:
            s = {a["s0"] for a in alts[j["cle"]]["alts"]}
            comm = s if comm is None else comm & s
        res.append((o, js, comm))
    return res

def conn(pj, remplace):
    """les faits des hypothèses de connaissance des liens (HypsK), avec les sens témoins remplacés par occurrence"""
    fs = set()
    for j in pj["liens"]:
        if j.get("cle") is None or j["lien"]["k"] not in ("chemin", "couverture"):
            continue
        s0 = remplace.get(j["o"], s0_lien(j["lien"]))
        a = alt_de(j["cle"], s0)
        fs |= set(a["hf"])
    return fs

res = []
for e in q4d:
    if e["mode_rang"] != ("rang_trad" if e["langue"] == "fr" else "rang_lemme"):
        continue
    p = next(x for x in paires if x["id"] == e["id"] and str(x["n"]) == str(e["n"]) and x["langue"] == e["langue"])
    cible = [tuple(x) for x in e["preuve_possible_de_rang_cumule_minimal"]["senses"]]
    # la preuve émise dont les occurrences dépendantes du sens portent ces (cat, mot) et admettent ces sens
    cands = []
    for i, pj in enumerate(p["preuves"]):
        occ = occurrences(pj)
        if len(occ) != len(cible):
            continue
        if all(js[0]["cat"] == c and js[0]["w"] == w and (s is None or s in comm) for (o, js, comm), (c, w, s) in zip(occ, cible)):
            cands.append(i)
    if not cands:
        res.append({"id": e["id"], "n": e["n"], "langue": e["langue"], "erreur": "preuve introuvable"})
        continue
    i = cands[0]
    pj = p["preuves"][i]
    occ = occurrences(pj)
    remplace, detail, egal_par_appui, plus_cher, moins_cher, change = {}, [], True, False, False, False
    for (o, js, comm), (c, w, s) in zip(occ, cible):
        s_hist = [s0_lien(j["lien"]) for j in js if j["lien"]["k"] == "chemin"][0]
        if s is None:
            continue
        if s != s_hist:
            change = True
        remplace[o] = s
        for j in js:
            ah, aa = alt_de(j["cle"], s0_lien(j["lien"])), alt_de(j["cle"], s)
            d = aa["nh"] - ah["nh"]
            if d != 0:
                egal_par_appui = False
            plus_cher |= d > 0
            moins_cher |= d < 0
            detail.append({"o": o, "atome": j["atome"], "w": w, "kind": j["lien"]["k"], "s0_noyau": s0_lien(j["lien"]), "s0_rang_min": s,
                           "nh_noyau": ah["nh"], "nh_rang_min": aa["nh"], "delta_L": d,
                           "hf_noyau": ah["hf"], "hf_rang_min": aa["hf"]})
    hyp_conn = {h["fait"] for h in pj["hyps"] if h.get("genre") == "connaissance"}
    c_hist, c_alt = conn(pj, {}), conn(pj, remplace)
    total_hist = len(pj["hyps"])
    total_alt = total_hist - len(c_hist) + len(c_alt)
    res.append({"id": e["id"], "n": e["n"], "langue": e["langue"], "reference": e["reference"], "preuve_index": i, "preuves_candidates": cands,
                "nb_preuves_emises": len(p["preuves"]),
                "change_de_sens": change, "egal_par_appui": egal_par_appui, "plus_cher_quelque_part": plus_cher, "moins_cher_quelque_part": moins_cher,
                "controle_conn": sorted(hyp_conn) == sorted(c_hist), "hyps_total_noyau": total_hist, "hyps_total_rang_min": total_alt,
                "tous_plausibles_RG3": e["preuve_possible_de_rang_cumule_minimal"]["classes"]["RG3_rang_traduction"]["tous_plausibles"],
                "detail": detail})
json.dump(res, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for lg in ("fr", "en"):
    rs = [r for r in res if r["langue"] == lg]
    ok = [r for r in rs if "erreur" not in r]
    print(lg, "conclusions", len(rs), "introuvables", len(rs) - len(ok),
          "controle_conn_ok", sum(r["controle_conn"] for r in ok),
          "change_de_sens", sum(r["change_de_sens"] for r in ok),
          "egal_par_appui", sum(r["egal_par_appui"] for r in ok),
          "egal_par_appui_et_change", sum(r["egal_par_appui"] and r["change_de_sens"] for r in ok),
          "plus_cher", sum(r["plus_cher_quelque_part"] for r in ok),
          "moins_cher", sum(r["moins_cher_quelque_part"] for r in ok),
          "total_egal", sum(r["hyps_total_noyau"] == r["hyps_total_rang_min"] for r in ok),
          "total_plus", sum(r["hyps_total_noyau"] < r["hyps_total_rang_min"] for r in ok),
          "total_moins", sum(r["hyps_total_noyau"] > r["hyps_total_rang_min"] for r in ok),
          "ambigus", sum(len(r["preuves_candidates"]) > 1 for r in ok))
    for r in ok:
        if lg == "fr":
            print("  ", r["id"], r["n"], "ref", r["reference"], "RG3tp", r["tous_plausibles_RG3"], "chg", r["change_de_sens"], "egal", r["egal_par_appui"],
                  "+" if r["plus_cher_quelque_part"] else "", "-" if r["moins_cher_quelque_part"] else "",
                  "tot", r["hyps_total_noyau"], "->", r["hyps_total_rang_min"], "cand", r["preuves_candidates"], "/", r["nb_preuves_emises"],
                  [(d["w"], d["kind"], d["nh_noyau"], d["nh_rang_min"]) for d in r["detail"] if d["s0_noyau"] != d["s0_rang_min"]])
