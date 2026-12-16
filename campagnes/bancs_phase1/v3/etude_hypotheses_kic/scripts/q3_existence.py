"""Q3 : pour chaque conclusion, existe-t-il une preuve (rendue par le noyau) dont tous les sens employés sont plausibles ?

    python3 -I q3_existence.py REJEU_DIR SORTIE_DIR

Les « sens employés » d'une preuve sont les sens témoins de ses appuis par `chemin` (lecture supposée) ; un appui par `couverture` (tous les sens du mot atteignent le type)
ne dépend pas du choix du sens et n'est pas compté ; le repli mot(L,W) n'est pas un sens de K. Classeurs : règles RG3 et RG4, et le classement manuel (échantillon,
SORTIE_DIR/classement_manuel.json) pour les sens qu'il couvre (les autres : « non classé », comptés).
Cette mesure ne porte que sur les preuves rendues (une par substitution) ; la survie avec les alternatives de sens est dans q4 (M1) et la phase C du rejeu (M2).
"""
import collections, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import etude
from etude import caract, REGLES, statut_reference

REJEU, SORTIE = sys.argv[1], sys.argv[2]
paires = json.load(open(REJEU + "/preuves_paires.json", encoding="utf-8"))
man = {}
if os.path.exists(SORTIE + "/classement_manuel.json"):
    for m in json.load(open(SORTIE + "/classement_manuel.json", encoding="utf-8")):
        man[tuple(m["cle"][0:1] + m["cle"][3:])] = m["classe"]          # (langue, mot, s0, type) : le classement ne dépend pas de la paire
ECH = {}
for e in json.load(open(SORTIE + "/echantillon_manuel_a_classer.json", encoding="utf-8")):
    ECH[tuple(e["cle"])] = e
# classement manuel par (langue, mot, s0, type) ; une même clé dans deux paires a le même classement par construction (même sens, même mot) sauf contexte différent : on ne généralise que si tous concordent
par_sens = collections.defaultdict(set)
for m in json.load(open(SORTIE + "/classement_manuel.json", encoding="utf-8")):
    la, i, n, mot, s0, typ = m["cle"]
    par_sens[(la, mot, s0, typ)].add(m["classe"])
man_s = {k: next(iter(v)) for k, v in par_sens.items() if len(v) == 1}
man_conflit = [k for k, v in par_sens.items() if len(v) > 1]

ORD = {"plausible": 0, "douteux": 1, "absurde": 2}
res = []
for p in paires:
    if p["statut"] not in ("etablie", "etablie_sous_hypotheses"):
        continue
    ent = {"id": p["id"], "n": p["n"], "langue": p["langue"], "reference": statut_reference(p["id"], p["n"]), "preuves": []}
    for pj in p["preuves"]:
        sens = []
        for j in pj["liens"]:
            if j.get("cle") is None or j["lien"]["k"] != "chemin":
                continue
            s0 = j["lien"]["ch"][0]
            c = caract(pj["lt"], j["cat"], j["w"], s0)
            sens.append({"mot": j["w"], "s0": s0, "type": j["t"], "RG3": REGLES["RG3_rang_traduction"](c), "RG4": REGLES["RG4_combinee"](c),
                         "manuel": man_s.get((pj["lt"], j["w"], s0, j["t"]), "non_classe")})
        ent["preuves"].append(sens)
    res.append(ent)

def tous(sens, cle, seuil):
    return all(s[cle] != "non_classe" and ORD[s[cle]] <= seuil for s in sens)

out = {"classement_manuel_conflits": [list(k) for k in man_conflit]}
for lg in ("fr", "en"):
    rs = [r for r in res if r["langue"] == lg]
    o = {"conclusions": len(rs),
         "sans_aucun_appui_par_chemin_(independantes_du_choix_de_sens)": sum(1 for r in rs if all(len(s) == 0 for s in r["preuves"]))}
    for cle in ("RG3", "RG4", "manuel"):
        o[f"{cle}/au_moins_une_preuve_tous_plausibles"] = sum(1 for r in rs if any(tous(s, cle, 0) for s in r["preuves"]))
        o[f"{cle}/au_moins_une_preuve_aucun_absurde"] = sum(1 for r in rs if any(tous(s, cle, 1) for s in r["preuves"]))
        o[f"{cle}/conclusions_dont_une_preuve_a_un_sens_non_classe"] = sum(1 for r in rs if any(any(x[cle] == "non_classe" for x in s) for s in r["preuves"]))
    o["reference_des_conclusions_avec_une_preuve_tous_plausibles_RG3"] = dict(collections.Counter(r["reference"] for r in rs if any(tous(s, "RG3", 0) for s in r["preuves"])))
    out[lg] = o
out["detail"] = res
json.dump(out, open(SORTIE + "/q3_existence_preuve_plausible.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for lg in ("fr", "en"):
    print(lg, json.dumps(out[lg], ensure_ascii=False))
