"""Étape 2 : tirage emboîté (10 % ⊂ 15 %), clés de tirage, effectifs et poids, contrôle de couverture, pilote.

    python3 -I 02_tirage.py OUT

Lit OUT/population/*. Écrit :
  tirage/{p1,c5}_effectifs.tsv        N_h, capacité, n_h à 10 % et 15 %, G_h, g_h, poids N_h/n_h, π moyen simulé
  tirage/{p1,c5}_equilibrage.tsv      tableau population / échantillon pour chaque variable d'équilibrage (§ 2.4 point 6)
  tirage/{p1,c5}_poids_par_statut.tsv effectifs et poids d'un accord et d'un adjudiqué (§ 2.3, tableau indicatif)
  tirage/journal_tirage.jsonl         événements de tirage (annexe B.1), sans horodatage (octets reproductibles)
  tirage/resume.json                  effectifs tirés par campagne (repris par le rapport)
  cle/{p1,c5}_cle_tirage.tsv          clé de tirage (annexe B.2) : FICHIER À PART, jamais remis à un annotateur
  cle/{p1,c5}_cle_pilote.tsv          clé du pilote
  cle/{p1,c5}_attente_texte.tsv       éléments tirés dont le texte manque (aucun texte inventé)
La graine publique est fixée dans cah_commun.GRAINE_PUBLIQUE avant tout calcul (§ 2.4 point 2) ; un seul tirage par version de population.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_tirage as T
import cah_remise as R

N_SIMULATIONS = 2000        # contrôle de la probabilité d'inclusion (§ 2.5, CAH.Q14) ; graines sans rapport avec le tirage publié
FICHIERS_SCRIPTS = ["cah_commun.py", "cah_sources.py", "cah_tirage.py", "cah_remise.py", "01_population.py", "02_tirage.py"]


def empreinte_scripts():
    d = os.path.dirname(os.path.abspath(__file__))
    return {f: "sha256:" + C.sha256_fichier(os.path.join(d, f)) for f in FICHIERS_SCRIPTS}


def lire_population(out, nom):
    chemin = os.path.join(out, "population", "%s_population.tsv" % nom)
    _, recs = C.lire_tsv(chemin)
    return recs, "sha256:" + C.sha256_fichier(chemin)


def f6(x):
    return "%.6f" % x if x is not None else ""


def traiter(out, camp, nom, journal, resume, poids_origine=None):
    pop, emp = lire_population(out, nom)
    cfg = T.CONFIG[camp]
    N = len(pop)
    ids_contenu = {json.loads(l)["id"] for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8")}
    dispo = {e["id"]: e["id"] in ids_contenu for e in pop}
    seed = C.graine_effective(camp, emp)
    tailles = {p: T.effectif_total(N, int(p), cfg["plancher"][p]) for p in ("10", "15")}
    cellules, fusions = T.construire_cellules(camp, pop)
    viol = T.verifier_monotonie(camp, pop, tailles, cellules)
    if viol:
        sys.exit("ARRÊT : l'allocation n'est pas monotone entre 10 %% et 15 %% (emboîtement non garanti) : %s" % viol)
    res = T.tirer(camp, pop, seed, tailles, cellules)
    s10, s15 = res["10"]["echantillon"], res["15"]["echantillon"]
    assert s10 <= s15, "emboîtement violé"

    # simulation de π (contrôle, CAH.Q14) : graines sans rapport avec le tirage publié
    graines_sim = [C.graine_effective(camp, emp, "simulation-%d" % j) for j in range(N_SIMULATIONS)]
    sim = T.simuler_pi(camp, pop, tailles, graines_sim, cellules)

    par_id = {e["id"]: e for e in pop}
    # --- plan de remise : cœur (10 %) puis extension (15 % moins 10 %)
    coeur = sorted(s10)
    ext = sorted(s15 - s10)
    plan = R.planifier_groupe(camp, "coeur", coeur, dispo, seed, 1)
    plan += R.planifier_groupe(camp, "extension", ext, dispo, seed, len(plan) + 1)
    # --- pilote : tiré dans le complément (hors échantillon à 15 %)
    seed_pil = C.graine_effective(camp, emp, C.GRAINE_PUBLIQUE + ":pilote")
    pilote_ids = R.tirer_pilote(camp, pop, seed_pil, s15, dispo)
    assert not (set(pilote_ids) & s15), "le pilote ne doit jamais toucher l'échantillon"
    plan_pil = R.planifier_pilote(camp, pilote_ids, seed_pil)

    # --- clé de tirage (annexe B.2, plus colonnes de contrôle) : fichier à part
    colonnes = ["id_feuille", "id_origine", "cellule", "statut", "etiquette_finale", "strates", "grappe", "rang_cle",
                "echantillon", "complement_couverture", "pi_10", "pi_15", "poids_10", "poids_15", "pi_sim_10", "pi_sim_15",
                "temoin", "lot", "texte_disponible"]
    if poids_origine is not None:
        colonnes.append("poids_c5_origine")
    lignes = []
    for p in plan:
        i = p["id_origine"]
        e = par_id[i]
        in10, in15 = i in s10, i in s15
        l = {
            "id_feuille": p["id_feuille"], "id_origine": i, "cellule": res["15"]["cellule"][i], "statut": e["statut"],
            "etiquette_finale": e["etiquette_finale"], "strates": e["strates"], "grappe": e["grappe"],
            "rang_cle": res["15"]["rang"].get(i, ""), "echantillon": p["groupe"],
            "complement_couverture": int(i in res["15"]["complement"] or i in res["10"]["complement"]),
            "pi_10": f6(res["10"]["pi"][i]) if in10 else "", "pi_15": f6(res["15"]["pi"][i]),
            "poids_10": f6(1 / res["10"]["pi"][i]) if in10 else "", "poids_15": f6(1 / res["15"]["pi"][i]),
            "pi_sim_10": f6(sim["10"][i]) if in10 else "", "pi_sim_15": f6(sim["15"][i]),
            "temoin": p["temoin"], "lot": p["lot"], "texte_disponible": int(p["dispo"]),
        }
        if poids_origine is not None:
            l["poids_c5_origine"] = f6(poids_origine[i])
        lignes.append(l)
    C.ecrire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom), colonnes, lignes)
    lignes_pil = [{"id_feuille": p["id_feuille"], "id_origine": p["id_origine"], "cellule": res["15"]["cellule"][p["id_origine"]],
                   "statut": par_id[p["id_origine"]]["statut"], "etiquette_finale": par_id[p["id_origine"]]["etiquette_finale"],
                   "strates": par_id[p["id_origine"]]["strates"], "grappe": par_id[p["id_origine"]]["grappe"], "echantillon": "pilote",
                   "lot": p["lot"]} for p in plan_pil]
    C.ecrire_tsv(os.path.join(out, "cle", "%s_cle_pilote.tsv" % nom),
                 ["id_feuille", "id_origine", "cellule", "statut", "etiquette_finale", "strates", "grappe", "echantillon", "lot"], lignes_pil)
    attente = [[p["id_feuille"], p["id_origine"], res["15"]["cellule"][p["id_origine"]], p["groupe"], p["lot"], p["temoin"]]
               for p in plan if not p["dispo"]]
    C.ecrire_tsv(os.path.join(out, "cle", "%s_attente_texte.tsv" % nom),
                 ["id_feuille", "id_origine", "cellule", "echantillon", "lot", "temoin"], attente)

    # --- tableau des effectifs et des poids par cellule
    lignes_eff = []
    for k in sorted(cellules, key=T.nom_cellule):
        nc = T.nom_cellule(k)
        membres = [e["id"] for e in cellules[k]]
        row = [nc, len(membres), res["15"]["capacite"][nc], res["15"]["G_h"][nc]]
        for p in ("10", "15"):
            nh = sum(1 for i in membres if i in res[p]["echantillon"])
            row += [nh, res[p]["g_h"][nc], f6(len(membres) / nh) if nh else ""]
            pis = [res[p]["pi"][i] for i in membres if i in res[p]["echantillon"]]
            row += [f6(sum(1 / x for x in pis) / len(pis)) if pis else "",
                    f6(sum(1 / sim[p][i] for i in membres if i in res[p]["echantillon"] and sim[p][i] > 0) / max(1, sum(1 for i in membres if i in res[p]["echantillon"] and sim[p][i] > 0)))]
        row += [int(any(f["resultat"] == nc for f in fusions))]
        lignes_eff.append(row)
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_effectifs.tsv" % nom),
                 ["cellule", "N_h", "capacite_k3", "G_h", "n_h_10", "g_h_10", "poids_N_sur_n_10", "poids_moyen_1_sur_pi_10", "poids_moyen_1_sur_pi_sim_10",
                  "n_h_15", "g_h_15", "poids_N_sur_n_15", "poids_moyen_1_sur_pi_15", "poids_moyen_1_sur_pi_sim_15", "cellule_fusionnee"], lignes_eff)

    # --- poids par statut (tableau indicatif du § 2.3)
    lignes_st = []
    for st in ("accord", "adjudique"):
        Ns = sum(1 for e in pop if e["statut"] == st)
        n10 = sum(1 for i in s10 if par_id[i]["statut"] == st)
        n15 = sum(1 for i in s15 if par_id[i]["statut"] == st)
        lignes_st.append([st, Ns, n10, f6(Ns / n10) if n10 else "", n15, f6(Ns / n15) if n15 else ""])
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_poids_par_statut.tsv" % nom),
                 ["statut", "N", "n_10", "poids_10", "n_15", "poids_15"], lignes_st)

    # --- équilibrage : tableau population / échantillon (§ 2.4 point 6)
    mods = T.modalites(camp, pop)
    lignes_eq = []
    for (var, val), ids in sorted(mods.items()):
        lignes_eq.append([var, val, len(ids), len(set(ids) & s10), len(set(ids) & s15),
                          "oui" if len(ids) > C.SEUIL_COUVERTURE else "non", int(bool(set(ids) & res["15"]["complement"]))])
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_equilibrage.tsv" % nom),
                 ["variable", "modalite", "N_population", "n_10", "n_15", "modalite_de_plus_de_30", "complement_de_couverture"], lignes_eq)

    # --- journal (annexe B.1) : un enregistrement par tirage, sans horodatage
    for p in ("10", "15"):
        journal.append({
            "campagne": camp, "evenement": "tirage", "fraction": int(p) / 100.0, "n_total": tailles[p],
            "empreinte_population": emp, "graine_publique": C.GRAINE_PUBLIQUE, "graine_effective": "sha256:" + seed,
            "version_script": empreinte_scripts(),
            "cellules": [{"cellule": nc, "N_h": len(ms), "n_h": sum(1 for e in ms if e["id"] in res[p]["echantillon"]),
                          "fusion": next((f for f in fusions if f["resultat"] == nc), None)}
                     for nc, ms in sorted(((T.nom_cellule(k), v) for k, v in cellules.items()))],
            "complement_couverture": sorted(res[p]["complement"]), "fusions": fusions,
        })
    journal.append({"campagne": camp, "evenement": "pilote", "graine_publique": C.GRAINE_PUBLIQUE + ":pilote",
                    "graine_effective": "sha256:" + seed_pil, "n_elements": len(pilote_ids)})
    n_att = sum(1 for p in plan if not p["dispo"])
    resume[camp] = {
        "N": N, "tailles": tailles,
        "n_10": len(s10), "n_15": len(s15), "adjudiques_10": sum(1 for i in s10 if par_id[i]["statut"] == "adjudique"),
        "adjudiques_15": sum(1 for i in s15 if par_id[i]["statut"] == "adjudique"),
        "emboite": s10 <= s15, "complement_couverture": sorted(res["15"]["complement"]),
        "doublons_retest": sum(p["temoin"] for p in plan), "lignes_de_remise": len(plan),
        "elements_en_attente_de_texte": n_att, "pilote": len(pilote_ids),
        "ecart_max_pi_formule_vs_simulation_10": round(max(abs(res["10"]["pi"][i] - sim["10"][i]) for i in s10), 4),
        "ecart_max_pi_formule_vs_simulation_15": round(max(abs(res["15"]["pi"][i] - sim["15"][i]) for i in s15), 4),
        "ecart_moyen_pi_10": round(sum(abs(res["10"]["pi"][i] - sim["10"][i]) for i in s10) / len(s10), 4),
        "ecart_moyen_pi_15": round(sum(abs(res["15"]["pi"][i] - sim["15"][i]) for i in s15) / len(s15), 4),
    }


def main(out):
    journal, resume = [], {}
    emp_json = json.load(open(os.path.join(out, "population", "empreintes.json"), encoding="utf-8"))
    traiter(out, "P1", "p1", journal, resume)
    traiter(out, "C5", "c5", journal, resume, poids_origine=emp_json["C5"]["poids_origine_c5"])
    C.ecrire_jsonl(os.path.join(out, "tirage", "journal_tirage.jsonl"), journal)
    C.ecrire_json(os.path.join(out, "tirage", "resume.json"), resume)
    print(json.dumps(resume, ensure_ascii=False, indent=1, sort_keys=True))


if __name__ == "__main__":
    main(sys.argv[1])
