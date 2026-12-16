"""Q4 (d) et Q3 : ordonner les preuves par rang de sens cumulé, et existence d'une preuve dont tous les sens sont plausibles (par conclusion).

    python3 -I q4d_ordre.py REJEU_DIR SORTIE_DIR

Pour chaque conclusion : la preuve que rend le moteur en premier (ordre standard des termes) ; son rang cumulé (somme, sur ses appuis lexicaux par `chemin`, du rang de sens
du sens témoin : rang_lemme, et rang de traduction pour le français) ; la preuve de rang cumulé minimal que permettent les alternatives (liens_pos) : pour chaque occurrence, le
sens commun à tous ses appuis de rang minimal ; et si tous les sens de chacune sont plausibles selon RG3 et RG4, ou plausibles/douteux.
Les appuis par `couverture` (tous les sens atteignent le type) ne comptent pas : le choix du sens n'y change rien.
"""
import collections, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import etude
from etude import caract, REGLES, statut_reference, lire_alternatives

REJEU, SORTIE = sys.argv[1], sys.argv[2]
alts = lire_alternatives(REJEU + "/alternatives.jsonl")
paires = json.load(open(REJEU + "/preuves_paires.json", encoding="utf-8"))
ORD = {"plausible": 0, "douteux": 1, "absurde": 2}
RANG_INCONNU = 99      # rang absent (aucune traduction, nœud hors WordNet) : compté comme 99 dans la somme, pour ne départager que les sens de rang connu ; valeur de convention de la mesure


def rang(la, cat, mot, s0, mode):
    c = caract(la, cat, mot, s0)
    r = c["rang_trad"] if (mode == "rang_trad" and la == "fr") else c["rang_lemme"]
    return r if r is not None else RANG_INCONNU


def analyse_preuve(pj, mode):
    """rang cumulé du sens témoin du moteur, et du sens de rang minimal par occurrence ; classes de chacun"""
    lt = pj["lt"]
    ap = [j for j in pj["liens"] if j.get("cle") is not None and j["lien"]["k"] in ("chemin", "couverture")]
    par_o = collections.defaultdict(list)
    for j in ap:
        par_o[j["o"]].append(j)
    moteur, mini = [], []
    for o, js in par_o.items():
        if all(j["lien"]["k"] == "couverture" for j in js):
            continue                      # sens-indépendant
        j0 = js[0]
        temoin = [j["lien"]["ch"][0] for j in js if j["lien"]["k"] == "chemin"][0]
        moteur.append((j0["cat"], j0["w"], temoin))
        comm = None
        for j in js:
            s = {a["s0"] for a in alts[j["cle"]]["alts"]}
            comm = s if comm is None else comm & s
        best = min(comm, key=lambda s: (rang(lt, j0["cat"], j0["w"], s, mode), s)) if comm else None
        mini.append((j0["cat"], j0["w"], best))
    def resume(lst):
        rc = sum(rang(lt, c, w, s, mode) for c, w, s in lst if s)
        cl = {}
        for nom in ("RG3_rang_traduction", "RG4_combinee"):
            cs = [REGLES[nom](caract(lt, c, w, s)) for c, w, s in lst if s]
            cl[nom] = {"tous_plausibles": all(x == "plausible" for x in cs), "aucun_absurde": all(x != "absurde" for x in cs), "pire": max(cs, key=lambda x: ORD[x]) if cs else "plausible"}
        return {"rang_cumule": rc, "senses": [(c, w, s) for c, w, s in lst], "classes": cl}
    return resume(moteur), resume(mini)


res = []
for p in paires:
    if p["statut"] not in ("etablie", "etablie_sous_hypotheses"):
        continue
    for mode in ("rang_lemme", "rang_trad"):
        premiere, _ = analyse_preuve(p["preuves"][0], mode)
        # le meilleur sur toutes les preuves émises
        toutes = [analyse_preuve(pj, mode) for pj in p["preuves"]]
        moteur_best = min(toutes, key=lambda t: t[0]["rang_cumule"])[0]
        mini_best = min(toutes, key=lambda t: t[1]["rang_cumule"])[1]
        res.append({"id": p["id"], "n": p["n"], "langue": p["langue"], "reference": statut_reference(p["id"], p["n"]), "mode_rang": mode,
                    "premiere_preuve_du_moteur": premiere, "preuve_emise_de_rang_cumule_minimal": moteur_best, "preuve_possible_de_rang_cumule_minimal": mini_best})
json.dump(res, open(SORTIE + "/q4d_ordre_par_rang_cumule.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
# synthèse
sy = {}
for lg in ("fr", "en"):
    for mode in ("rang_lemme", "rang_trad"):
        rs = [r for r in res if r["langue"] == lg and r["mode_rang"] == mode]
        ent = {"conclusions": len(rs)}
        for nom in ("RG3_rang_traduction", "RG4_combinee"):
            for cle, lab in (("premiere_preuve_du_moteur", "moteur_1re"), ("preuve_emise_de_rang_cumule_minimal", "emise_rang_min"), ("preuve_possible_de_rang_cumule_minimal", "possible_rang_min")):
                ent[f"{nom}/{lab}/tous_plausibles"] = sum(1 for r in rs if r[cle]["classes"][nom]["tous_plausibles"])
                ent[f"{nom}/{lab}/aucun_absurde"] = sum(1 for r in rs if r[cle]["classes"][nom]["aucun_absurde"])
        ent["rang_cumule_moyen/moteur_1re"] = round(sum(r["premiere_preuve_du_moteur"]["rang_cumule"] for r in rs) / max(1, len(rs)), 2)
        ent["rang_cumule_moyen/possible_min"] = round(sum(r["preuve_possible_de_rang_cumule_minimal"]["rang_cumule"] for r in rs) / max(1, len(rs)), 2)
        ent["conclusions_dont_la_1re_preuve_du_moteur_n_est_pas_de_rang_minimal"] = sum(1 for r in rs if r["premiere_preuve_du_moteur"]["rang_cumule"] > r["preuve_possible_de_rang_cumule_minimal"]["rang_cumule"])
        sy[f"{lg}/{mode}"] = ent
json.dump(sy, open(SORTIE + "/q4d_synthese.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for k, v in sy.items():
    print(k, json.dumps(v, ensure_ascii=False))
