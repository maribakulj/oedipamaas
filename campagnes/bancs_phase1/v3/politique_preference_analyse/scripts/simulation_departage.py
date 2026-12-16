"""Simulation d'un départage pur (même coût par appui) : pour chaque occurrence dépendante du sens, le groupe d'égalité =
les sens témoins communs à ses appuis dont nh est celui du sens retenu par le noyau, pour CHAQUE appui. Le départage par rang
prend le plus petit rang du groupe. Rangs connus : le sens du noyau (q1, sens_employe) et le sens de rang minimal (q4d).
python3 -I simulation_departage.py ETUDE_DIR COUT_EGAL_JSON SORTIE_JSON"""
import collections, json, sys
D, CE, OUT = sys.argv[1:4]
ce = json.load(open(CE, encoding="utf-8"))
q1 = json.load(open(D + "/q1_preuves_par_conclusion.json", encoding="utf-8"))
paires = json.load(open(D + "/rejeu/preuves_paires.json", encoding="utf-8"))
alts = {}
for l in open(D + "/rejeu/alternatives.jsonl", encoding="utf-8"):
    j = json.loads(l); alts[j["id"]] = j
res = []
for r in ce:
    if r["langue"] != "fr":
        continue
    q = next(x for x in q1 if x["id"] == r["id"] and str(x["n"]) == str(r["n"]) and x["langue"] == "fr")
    pq = q["preuves"][r["preuve_index"]]
    classe_hist = {}
    for a in pq["appuis_lexicaux"]:
        if a["genre_lien"] == "chemin":
            classe_hist[(a["occurrence"], a["sens_temoin"])] = a["classes"]["RG3_rang_traduction"]
    pj = next(x for x in paires if x["id"] == r["id"] and str(x["n"]) == str(r["n"]) and x["langue"] == "fr")["preuves"][r["preuve_index"]]
    par_o = collections.OrderedDict()
    for j in pj["liens"]:
        if j.get("cle") is not None and j["lien"]["k"] in ("chemin", "couverture"):
            par_o.setdefault(j["o"], []).append(j)
    mini = {d["o"]: d["s0_rang_min"] for d in r["detail"]}
    occs = []
    for o, js in par_o.items():
        if all(j["lien"]["k"] == "couverture" for j in js):
            continue
        hist = [j["lien"]["ch"][0] for j in js if j["lien"]["k"] == "chemin"][0]
        def nh(j, s):
            return next(a["nh"] for a in alts[j["cle"]]["alts"] if a["s0"] == s)
        comm = None
        for j in js:
            s = {a["s0"] for a in alts[j["cle"]]["alts"]}
            comm = s if comm is None else comm & s
        groupe = sorted(s for s in comm if all(nh(j, s) == nh(j, hist) for j in js))
        m = mini.get(o)
        if m in groupe:
            choix, classe, sur = m, "plausible?", "mini"        # le rang minimal global est dans le groupe
        elif groupe == [hist]:
            choix, classe, sur = hist, classe_hist.get((o, hist)), "seul"
        else:
            choix, classe, sur = None, None, "indetermine"
        occs.append({"o": o, "w": js[0]["w"], "hist": hist, "mini": m, "groupe": groupe, "choix": choix, "classe_choix": classe, "base": sur,
                     "classe_hist": classe_hist.get((o, hist))})
    res.append({"id": r["id"], "n": r["n"], "mini_tous_plausibles": r["tous_plausibles_RG3"], "occurrences": occs})
json.dump(res, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for x in res:
    print(x["id"], x["n"], "mini_tp", x["mini_tous_plausibles"], [(o["w"], o["base"], o["classe_hist"], len(o["groupe"])) for o in x["occurrences"]])
