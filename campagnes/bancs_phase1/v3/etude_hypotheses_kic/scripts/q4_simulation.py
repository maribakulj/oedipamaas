"""Q3 et Q4 : simulation de filtres de sens par post-traitement des preuves rejouées (M1, voir etude.py).

    python3 -I q4_simulation.py REJEU_DIR SORTIE_DIR

Écrit SORTIE_DIR/q4_variantes_conclusions.json, q4_variantes_selectivite.json et .md.
Ne modifie ni K, ni le moteur, ni les références. Les filtres s'appliquent aux sens du MOT DU TEXTE ; les nœuds de la requête ne sont pas filtrés.
"""
import collections, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import etude
from etude import statut_reference, lire_alternatives, lire_jsonl, stats_liste, variantes, code_survit, preuve_survit

REJEU, SORTIE = sys.argv[1], sys.argv[2]
alts = lire_alternatives(REJEU + "/alternatives.jsonl")
paires = json.load(open(REJEU + "/preuves_paires.json", encoding="utf-8"))
VARS = variantes()


def compact_paire(pj):
    jl = []
    for j in pj["liens"]:
        if j.get("cle") is None or j["lien"]["k"] not in ("couverture", "chemin"):
            continue
        l = j["lien"]
        jl.append({"o": j["o"], "c": j["cle"], "k": "c" if l["k"] == "couverture" else "p", "s0": l["s0"] if l["k"] == "couverture" else l["ch"][0]})
    return {"j": jl}


# ------------------------------------------------------------------------------------------------------------------------------
# Q3/Q4 sur les conclusions (paires)
concl = [p for p in paires if p["statut"] in ("etablie", "etablie_sous_hypotheses")]
res_c = {}
for nom, permis in VARS:
    cache = {}
    lignes = []
    for p in concl:
        ps = [compact_paire(pj) for pj in p["preuves"]]
        surv = [preuve_survit(x["j"], alts, permis, cache) for x in ps]
        lignes.append({"id": p["id"], "n": p["n"], "langue": p["langue"], "statut": p["statut"], "reference": statut_reference(p["id"], p["n"]),
                       "preuves": len(ps), "preuves_survivantes": sum(surv), "garde": any(surv), "premiere_preuve_survit": bool(surv and surv[0])})
    res_c[nom] = lignes

# ------------------------------------------------------------------------------------------------------------------------------
# Q4 sur la sélectivité (codes par texte)
GENRES = ("positif", "negatif", "indetermine")
textes = list(lire_jsonl(REJEU + "/codage_preuves.jsonl"))
valid = collections.Counter()
for t in textes:
    if "comptes" in t["v"]:
        valid[(t["langue"], "conditionnel_compte_stocke_egal_au_nombre_de_codes_rejoues")] += (t["v"]["comptes"].get("conditionnel", 0) == len(t["conditionnels"]))
        valid[(t["langue"], "textes_mesures")] += 1
res_s = {}
for nom, permis in VARS:
    cache = {}
    agr = {l: {g: {"codes": [], "visee": 0, "visee_baseline": 0, "interrompus": 0, "textes": 0} for g in GENRES} for l in ("fr", "en")}
    for t in textes:
        l, g = t["langue"], t["g"]
        a = agr[l][g]
        a["textes"] += 1
        if "comptes" not in t["v"]:
            a["interrompus"] += 1
            continue
        c = t["v"]["comptes"]
        surv = [x for x in t["conditionnels"] if code_survit(x, alts, permis, cache)]
        conclus = c.get("etabli", 0) + len(surv)
        a["codes"].append(conclus)
        base_visee = t["v"]["statut"] in ("etabli", "conditionnel")
        a["visee_baseline"] += base_visee
        if t["v"]["statut"] == "etabli" or (t["v"]["statut"] == "conditionnel" and any(x["n"] == t["notation"] for x in surv)):
            a["visee"] += 1
    res_s[nom] = {l: {g: {"textes": agr[l][g]["textes"], "interrompus": agr[l][g]["interrompus"], "visee_conclue": agr[l][g]["visee"],
                            "visee_conclue_baseline": agr[l][g]["visee_baseline"], "codes_conclus": stats_liste(agr[l][g]["codes"]),
                            "total_codes": sum(agr[l][g]["codes"])} for g in GENRES} for l in ("fr", "en")}

json.dump({"validation_rejeu": {f"{k[0]}:{k[1]}": v for k, v in valid.items()}, "conclusions": res_c}, open(SORTIE + "/q4_variantes_conclusions.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(res_s, open(SORTIE + "/q4_variantes_selectivite.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# ------------------------------------------------------------------------------------------------------------------------------
md = ["# Q3 et Q4 : variantes de filtres (simulation M1 par post-traitement des preuves rejouées)", "",
      "Les filtres portent sur les sens du MOT DU TEXTE. `perdues` : conclusions sans preuve survivante. Statut de la référence de développement entre parenthèses.", ""]
for lg in ("fr", "en"):
    md += [f"## Conclusions {lg}", "", "| variante | gardées | perdues | statuts de la référence des perdues |", "|---|---|---|---|"]
    for nom, _ in VARS:
        ls = [x for x in res_c[nom] if x["langue"] == lg]
        g = [x for x in ls if x["garde"]]
        p = [x for x in ls if not x["garde"]]
        md.append(f"| {nom} | {len(g)} | {len(p)} | {dict(collections.Counter(x['reference'] for x in p))} |")
    md.append("")
md += ["## Codes conclus par texte (etabli + conditionnels survivants)", ""]
for lg in ("fr", "en"):
    md += [f"### {lg}", "", "| variante | positif : moy / méd / p90 / max | négatif : moy / méd / p90 / max | indét. : moy / méd / p90 / max | visée conclue (pos) | (nég+indét) |", "|---|---|---|---|---|---|"]
    for nom, _ in VARS:
        cel = []
        for g in GENRES:
            s = res_s[nom][lg][g]["codes_conclus"]
            cel.append(f"{s['moyenne']} / {s['mediane']} / {s['p90']} / {s['max']}")
        r = res_s[nom][lg]
        md.append(f"| {nom} | {cel[0]} | {cel[1]} | {cel[2]} | {r['positif']['visee_conclue']} (base {r['positif']['visee_conclue_baseline']}) | "
                  f"{r['negatif']['visee_conclue'] + r['indetermine']['visee_conclue']} (base {r['negatif']['visee_conclue_baseline'] + r['indetermine']['visee_conclue_baseline']}) |")
    md.append("")
open(SORTIE + "/q4_variantes.md", "w", encoding="utf-8").write("\n".join(md) + "\n")
print("ok")
