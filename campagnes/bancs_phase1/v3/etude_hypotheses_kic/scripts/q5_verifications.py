"""Q5 : contrôles des résultats contre les données brutes, et recherche des cas d'escalade.

    python3 -I q5_verifications.py REJEU_DIR SORTIE_DIR

 1. Phase A du rejeu contre les résultats stockés de la mesure (complement_c5_iconclass.json) : statut, nombre de preuves, natures, hypothèses de la première preuve.
 2. Phase B contre le stockage de la sélectivité (codage_c5_iconclass_pas1.json) : comptes par statut et conditionnels_par_sens, texte par texte.
 3. Escalade (a) : une conclusion inconditionnelle (etablie) dont une preuve emploie un fait de K non certain (fondement lu directement dans k.pl).
 4. Escalade (b) : une hypothèse disparue : un fait non certain d'un chemin (sens du mot, sens du type, pas d'inclusion) absent des hypothèses de la preuve.
 5. Escalade (c) : deux hypothèses incompatibles dans une preuve : deux sens témoins différents pour une occurrence (INC-1) ; deux sens_suppose différents pour une occurrence.
 6. Relecture : n preuves brutes tirées (graine fixée), leurs sens vérifiés dans k.pl et WordNet.
"""
import collections, json, os, random, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import etude, ressources_lex as R
from etude import lire_alternatives, lire_jsonl

REJEU, SORTIE = sys.argv[1], sys.argv[2]
MES = etude.MESURE


def nor(x):
    """les identifiants d'occurrence (e_2_13, v_3_7, r_2_18) portent un numéro de lot qui dépend de l'ordre de lecture : normalisés"""
    return re.sub(r"\b[evr]_\d+_\d+", "OCC", x or "")
SC = etude.SCRATCH
paires = json.load(open(REJEU + "/preuves_paires.json", encoding="utf-8"))
stock = {(x["id"], str(x["n"]), x["langue"]): x for x in json.load(open(MES + "/complement_c5_iconclass.json", encoding="utf-8"))}
r = etude.res()
out = {}

# --- pas d'inclusion : fondement
pas = {}
for l in open(SC + "/donnees_k/pas.pl", encoding="utf-8"):
    m = re.match(r"^fondement_k\((inclus|sous)\('(wn30:[^']+)','(wn30:[^']+)'\),(attestee|hypothese)\((\w*)", l)
    if m:
        pas[(R.noeud_entier(m.group(2)), R.noeud_entier(m.group(3)))] = (m.group(1), m.group(4), m.group(5))
out["pas_inclusion_dans_k"] = {"total": len(pas), "fondements": {f"{k[0]}/{k[1]}": c for k, c in collections.Counter((v[1], v[2]) for v in pas.values()).items()}}

# --- 1
ecarts = []
nb = 0
for p in paires:
    k = (p["id"], str(p["n"]), p["langue"])
    s = stock[k]
    nb += 1
    ok = p["statut"] == s["statut"]
    if p["statut"] in ("etablie", "etablie_sous_hypotheses"):
        ok = ok and p["nb_preuves"] == s["nb_preuves"]
        nat = sorted({h["nature"] for pj in p["preuves"] for h in pj["hyps"]})
        ok = ok and nat == s["natures_toutes_les_preuves"] if p["statut"] == "etablie_sous_hypotheses" else ok
        # première preuve : mêmes hypothèses (comme chaînes)
        if p["statut"] == "etablie_sous_hypotheses":
            h1 = sorted((h["nature"], nor(h.get("fait") or h.get("contenu"))) for h in p["preuves"][0]["hyps"])
            h0 = sorted((h["nature"], nor(h.get("fait") or h.get("contenu"))) for h in s["premiere_preuve"]["hypotheses"])
            ok = ok and h1 == h0
    if not ok:
        ecarts.append(k)
out["phase_a_contre_mesure"] = {"paires": nb, "ecarts": ecarts}

# --- 2
st = json.load(open(MES + "/selectivite/codage_c5_iconclass_pas1.json", encoding="utf-8"))
ref = {(f["k"], g): f[g] for f in st for g in ("positif", "negatif", "indetermine")}
n = ok = 0
ecarts = []
dossier = REJEU + "/codage"
fichiers = ([os.path.join(dossier, f) for f in sorted(os.listdir(dossier))] if os.path.isdir(dossier) else [])
textes = [json.load(open(f, encoding="utf-8")) for f in fichiers] if fichiers else list(lire_jsonl(REJEU + "/codage_preuves.jsonl"))
for t in textes:
    n += 1
    x = ref[(int(t["k"]), t["g"])]
    same = (t["v"].get("comptes") == x.get("comptes") and t["v"].get("conditionnels_par_sens") == x.get("conditionnels_par_sens") and t["v"].get("statut") == x.get("statut"))
    if "comptes" not in x:
        same = t["v"].get("statut") == x.get("statut")
    if same:
        ok += 1
    else:
        ecarts.append((t["k"], t["g"], t["v"].get("statut"), x.get("statut"), t["v"].get("comptes"), x.get("comptes")))
out["phase_b_contre_selectivite"] = {"textes_rejoues": n, "identiques": ok, "ecarts": ecarts[:20], "nb_ecarts": len(ecarts)}

# --- 3, 4, 5
def faits_chemin(la, lq, cat, w, t, ch):
    fs = [("sens", la, cat, w, ch[0])]
    fs.append(("sens", lq, cat, t, ch[-1]))
    fs += [("pas", ch[i], ch[i + 1]) for i in range(len(ch) - 1)]
    return fs

inc_a = []      # etablie avec fait non certain
disparues = []
incompat = []
verif = 0
for p in paires:
    if p["statut"] not in ("etablie", "etablie_sous_hypotheses"):
        continue
    for ip, pj in enumerate(p["preuves"]):
        hyp_faits = {h["fait"].replace("'", "") for h in pj["hyps"] if h["genre"] == "connaissance"}
        par_o = collections.defaultdict(set)
        for j in pj["liens"]:
            if j.get("cle") is None or j["lien"]["k"] not in ("chemin", "couverture"):
                continue
            l = j["lien"]
            if l["k"] == "chemin":
                chs = [l["ch"]]
            else:
                chs = l["chs"]
            par_o[j["o"]].add(l["ch"][0] if l["k"] == "chemin" else l["s0"])
            for ch in chs:
                for f in faits_chemin(pj["lt"], pj["lq"], j["cat"], j["w"], j["t"], ch):
                    verif += 1
                    if f[0] == "sens":
                        _, la, cat, mot, nd = f
                        info = r.sens.get((la, cat, mot, nd))
                        if info is None:
                            # repli D20 : nœud mot(L,W) sans fait de K
                            continue
                        certain = info["fond"] == "attestee"
                        txt = f"sens({la},{cat},{mot},{nd})"
                    else:
                        _, a, b = f
                        info = pas.get((a, b))
                        if info is None:
                            disparues.append((p["id"], p["n"], ip, "pas inconnu de K", a, b)); continue
                        certain = info[1] == "attestee"
                        txt = f"{info[0]}({a},{b})"
                    if not certain:
                        if p["statut"] == "etablie":
                            inc_a.append((p["id"], p["n"], ip, txt))
                        # le fait doit figurer dans les hypothèses (pour une couverture : tous les chemins)
                        if txt not in hyp_faits:
                            disparues.append((p["id"], p["n"], ip, "fait non certain absent des hypothèses", txt))
        # INC-1 : un seul sens témoin par occurrence
        for o, ss in par_o.items():
            if len(ss) > 1:
                incompat.append((p["id"], p["n"], ip, "occurrence à deux sens témoins", o, sorted(ss)))
        sup = collections.defaultdict(set)
        for h in pj["hyps"]:
            m = re.match(r"sens_suppose\(([^,]+),([^,]+),([^)]+)\)", h.get("contenu") or "")
            if m:
                sup[m.group(1)].add((m.group(2), m.group(3)))
        for o, v in sup.items():
            if len(v) > 1:
                incompat.append((p["id"], p["n"], ip, "deux sens_suppose pour une occurrence", o, sorted(v)))
out["controles_escalade"] = {"faits_verifies": verif, "etablie_avec_fait_non_certain": inc_a, "hypotheses_disparues": disparues, "hypotheses_incompatibles": incompat,
                             "etablie_sans_aucune_hypothese": [(p["id"], p["n"], all(not pj["hyps"] for pj in p["preuves"])) for p in paires if p["statut"] == "etablie"]}

# --- 6 : relecture brute
rng = random.Random(20261207)
cands = [(p["id"], str(p["n"]), p["langue"]) for p in paires if p["statut"] == "etablie_sous_hypotheses"]
ech = rng.sample(sorted(cands), 8)
rel = []
K_SENS = SC + "/donnees_k/sens.pl"
for (i, n, lg) in ech:
    p = next(q for q in paires if (q["id"], str(q["n"]), q["langue"]) == (i, n, lg))
    for ip, pj in enumerate(p["preuves"]):
        for j in pj["liens"]:
            if j.get("cle") is None or j["lien"]["k"] != "chemin":
                continue
            s0 = j["lien"]["ch"][0]
            wp = R.noeud_wn(s0)
            fait = f"fondement_k(sens({pj['lt']},{j['cat']},"
            ligne = None
            motre = re.escape(j["w"])
            nd = f"wn30:{wp[0]}-{wp[1]}" if wp else s0
            pat = re.compile(r"^fondement_k\(sens\(" + pj["lt"] + "," + j["cat"] + r",'?" + motre + r"'?,'" + re.escape(nd) + r"'\)")
            for l in open(K_SENS, encoding="utf-8"):
                if pat.match(l):
                    ligne = l.strip()[:260]
                    break
            wnl = None
            for l in open(R.WN_DIR + "/data." + {"n": "noun", "v": "verb", "a": "adj", "r": "adv"}[wp[1] if wp else "n"], encoding="utf-8"):
                if wp and l.startswith(wp[0] + " "):
                    wnl = l.strip()[:200]
                    break
            c = etude.caract(pj["lt"], j["cat"], j["w"], s0)
            rel.append({"paire": f"{i}#{n} ({lg})", "preuve": ip + 1, "mot": j["w"], "sens_temoin": s0, "ligne_k_pl": ligne, "ligne_data_wordnet": wnl,
                        "rang_lemme_calcule": c["rang_lemme"], "sources_calculees": c["sources"]})
out["relecture_brute"] = rel
json.dump(out, open(SORTIE + "/q5_verifications.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps({k: (v if k in ("phase_a_contre_mesure",) else (len(v) if isinstance(v, list) else {kk: (len(vv) if isinstance(vv, list) else vv) for kk, vv in v.items()})) for k, v in out.items()}, ensure_ascii=False)[:1500])
