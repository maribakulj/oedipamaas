"""Étape 2 : tirage stratifié simple emboîté (10 % ⊂ 15 %), probabilités d'inclusion exactes, clés, effectifs, pilote.

    python3 -I 02_tirage.py OUT

Lit OUT/population/*. Écrit :
  tirage/{p1,c5}_effectifs.tsv        N_h, n_h à 10 % et 15 %, π exacte (n_h/N_h), poids, π simulée moyenne
  tirage/{p1,c5}_couverture.tsv       couverture par statut et étiquette finale (accords entre agents compris), à 10 % et 15 %
  tirage/{p1,c5}_equilibrage.tsv      tableau population / échantillon et probabilité exacte d'absence de représentant (§ 2.4 point 6)
  tirage/{p1,c5}_poids_par_statut.tsv effectifs et poids d'un accord et d'un adjudiqué (§ 2.3)
  tirage/dependances.tsv              grappes (texte, lemme, synset, famille de notations) : population et échantillon, deff attendu
  tirage/journal_tirage.jsonl         événements de tirage (annexe B.1), sans horodatage (octets reproductibles)
  tirage/resume.json                  effectifs tirés par campagne (repris par le rapport)
  cle/{p1,c5}_cle_tirage.tsv          clé de tirage (annexe B.2) : FICHIER À PART, jamais remis à un annotateur
  cle/{p1,c5}_cle_pilote.tsv          clé du pilote
  cle/{p1,c5}_attente_texte.tsv       éléments tirés dont le texte manque (aucun texte inventé)
La graine publique est fixée dans cah_commun.GRAINE_PUBLIQUE avant tout calcul (§ 2.4 point 2) ; un seul tirage par version de population.
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_plan as T
import cah_remise as R

N_SIMULATIONS = 2000        # contrôle de la probabilité d'inclusion (CAH.Q14) ; graines sans rapport avec le tirage publié
FICHIERS_SCRIPTS = ["cah_commun.py", "cah_sources.py", "cah_plan.py", "cah_remise.py", "01_population.py", "02_tirage.py"]


def empreinte_scripts():
    d = os.path.dirname(os.path.abspath(__file__))
    return {f: "sha256:" + C.sha256_fichier(os.path.join(d, f)) for f in FICHIERS_SCRIPTS}


def lire_population(out, nom):
    chemin = os.path.join(out, "population", "%s_population.tsv" % nom)
    _, recs = C.lire_tsv(chemin)
    return recs, "sha256:" + C.sha256_fichier(chemin)


def f6(x):
    return "%.6f" % x if x is not None else ""


def frac(x):
    return "%d/%d" % (x.numerator, x.denominator)


def grappes_de(e):
    return C.decoder_cles(e["grappe"])


def traiter(out, camp, nom, journal, resume, poids_c5=None):
    pop, emp = lire_population(out, nom)
    cfg = T.CONFIG[camp]
    N = len(pop)
    ids_contenu = {json.loads(l)["id"] for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8")}
    dispo = {e["id"]: e["id"] in ids_contenu for e in pop}
    seed = C.graine_effective(camp, emp)
    cellules, fusions = T.construire_cellules(camp, pop)
    # n(f) = max(⌈f·N⌉, plancher) (§ 2.3, CAH.Q3), augmenté du strict nécessaire pour les minima par cellule (JOURNAL.md entrée 7, point 1)
    tailles, tailles_base = T.tailles_paliers(camp, cellules, N)
    viol = T.verifier_monotonie(cellules, tailles)
    if viol:
        sys.exit("ARRÊT : l'allocation n'est pas monotone entre 10 %% et 15 %% (emboîtement non garanti) : %s" % viol)
    res = T.tirer(camp, pop, seed, tailles, cellules)
    s10, s15 = res["10"]["echantillon"], res["15"]["echantillon"]
    assert s10 <= s15, "emboîtement violé"
    allocs = {p: T.allouer(cellules, tailles[p]) for p in tailles}
    # § 2.4 point 6 : le complément de couverture n'est pas appliqué (il casserait l'exactitude de π) ; il est contrôlé
    couvertures = {p: T.controle_couverture(camp, pop, cellules, allocs[p], res[p]["echantillon"]) for p in tailles}
    for p in tailles:
        for c in couvertures[p]:
            if c["non_representee"]:
                sys.exit("ARRÊT (escalade) : %s, palier %s %% : la modalité %s=%s (%d éléments) n'a aucun représentant ; le complément de "
                         "couverture du § 2.4 point 6 la corrigerait mais casserait l'exactitude de π." % (camp, p, c["variable"], c["modalite"], c["N"]))

    # simulation de π (contrôle) : graines sans rapport avec le tirage publié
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
                "echantillon", "pi_10", "pi_15", "pi_10_exact", "pi_15_exact", "poids_10", "poids_15", "pi_sim_10", "pi_sim_15",
                "temoin", "lot", "texte_disponible"]
    if poids_c5 is not None:
        colonnes += ["poids_c5", "poids_c5_fraction"]
    lignes = []
    for p in plan:
        i = p["id_origine"]
        e = par_id[i]
        in10 = i in s10
        pi10, pi15 = res["10"]["pi"][i], res["15"]["pi"][i]
        l = {
            "id_feuille": p["id_feuille"], "id_origine": i, "cellule": res["15"]["cellule"][i], "statut": e["statut"],
            "etiquette_finale": e["etiquette_finale"], "strates": e["strates"], "grappe": e["grappe"],
            "rang_cle": res["15"]["rang"][i], "echantillon": p["groupe"],
            "pi_10": f6(float(pi10)) if in10 else "", "pi_15": f6(float(pi15)),
            "pi_10_exact": frac(pi10) if in10 else "", "pi_15_exact": frac(pi15),
            "poids_10": f6(float(1 / pi10)) if in10 else "", "poids_15": f6(float(1 / pi15)),
            "pi_sim_10": f6(sim["10"][i]) if in10 else "", "pi_sim_15": f6(sim["15"][i]),
            "temoin": p["temoin"], "lot": p["lot"], "texte_disponible": int(p["dispo"]),
        }
        if poids_c5 is not None:
            l["poids_c5"], l["poids_c5_fraction"] = poids_c5[i]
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

    # --- effectifs, π exacte et π simulée par cellule
    lignes_eff = []
    for k in sorted(cellules, key=T.nom_cellule):
        nc = T.nom_cellule(k)
        membres = [e["id"] for e in cellules[k]]
        row = [nc, len(membres)]
        for p in ("10", "15"):
            nh = allocs[p][k]
            pi = res[p]["pi"][membres[0]]
            moy_sim = sum(sim[p][i] for i in membres) / len(membres)
            ecart_max = max(abs(sim[p][i] - float(pi)) for i in membres)
            row += [nh, frac(pi), f6(float(pi)), f6(len(membres) / nh) if nh else "", f6(moy_sim), f6(ecart_max)]
        row += [int(any(f["resultat"] == nc for f in fusions))]
        lignes_eff.append(row)
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_effectifs.tsv" % nom),
                 ["cellule", "N_h", "n_h_10", "pi_exacte_10", "pi_10", "poids_10", "pi_simulee_moyenne_10", "ecart_max_simulation_10",
                  "n_h_15", "pi_exacte_15", "pi_15", "poids_15", "pi_simulee_moyenne_15", "ecart_max_simulation_15", "cellule_fusionnee"], lignes_eff)

    # --- couverture par statut et étiquette finale (accords entre agents : CAH.Q3)
    lignes_cov = []
    for st in ("accord", "adjudique"):
        for et in sorted({e["etiquette_finale"] for e in pop}):
            membres = [e["id"] for e in pop if e["statut"] == st and e["etiquette_finale"] == et]
            if not membres:
                continue
            n10, n15 = sum(1 for i in membres if i in s10), sum(1 for i in membres if i in s15)
            lignes_cov.append([st, et, len(membres), n10, n15, f6(n10 / len(membres)), f6(n15 / len(membres))])
        membres = [e["id"] for e in pop if e["statut"] == st]
        n10, n15 = sum(1 for i in membres if i in s10), sum(1 for i in membres if i in s15)
        lignes_cov.append([st, "toutes", len(membres), n10, n15, f6(n10 / len(membres)), f6(n15 / len(membres))])
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_couverture.tsv" % nom),
                 ["statut", "etiquette_finale", "N", "n_10", "n_15", "taux_10", "taux_15"], lignes_cov)

    # --- poids par statut (tableau du § 2.3)
    lignes_st = []
    for st in ("accord", "adjudique"):
        Ns = sum(1 for e in pop if e["statut"] == st)
        n10 = sum(1 for i in s10 if par_id[i]["statut"] == st)
        n15 = sum(1 for i in s15 if par_id[i]["statut"] == st)
        lignes_st.append([st, Ns, n10, f6(Ns / n10) if n10 else "", n15, f6(Ns / n15) if n15 else ""])
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_poids_par_statut.tsv" % nom), ["statut", "N", "n_10", "poids_10", "n_15", "poids_15"], lignes_st)

    # --- équilibrage (§ 2.4 point 6) avec la probabilité exacte d'absence de représentant
    mods = T.modalites(camp, pop)
    proba = {(c["variable"], c["modalite"]): c["probabilite_aucun_representant"] for c in couvertures["10"]}
    lignes_eq = []
    for (var, val), ids in sorted(mods.items()):
        pr = proba.get((var, val))
        lignes_eq.append([var, val, len(ids), len(set(ids) & s10), len(set(ids) & s15),
                          "oui" if len(ids) > C.SEUIL_COUVERTURE else "non", ("%.3e" % pr) if pr is not None else ""])
    C.ecrire_tsv(os.path.join(out, "tirage", "%s_equilibrage.tsv" % nom),
                 ["variable", "modalite", "N_population", "n_10", "n_15", "modalite_de_plus_de_30", "proba_exacte_aucun_representant_a_10"], lignes_eq)

    # --- dépendances (CAH.Q14) : grappes de la population et de l'échantillon (hors doublons du retest)
    lignes_dep = []
    for g in sorted({k for e in pop for k in grappes_de(e)}):
        for portee, ids in (("population", [e["id"] for e in pop]), ("echantillon_15", sorted(s15))):
            tail = {}
            for i in ids:
                cle = grappes_de(par_id[i])[g]
                tail[cle] = tail.get(cle, 0) + 1
            n = len(ids)
            mb = n / len(tail)
            lignes_dep.append([camp, g, portee, n, len(tail), max(tail.values()), "%.3f" % mb, "%.3f" % (max(tail.values()) / n),
                               "%.3f" % (1 + (mb - 1) * C.RHO_ESSAI[0]), "%.3f" % (1 + (mb - 1) * C.RHO_ESSAI[1])])
    for j in lignes_dep:
        journal_dep.append(j)

    # --- journal (annexe B.1) : un enregistrement par tirage, sans horodatage
    for p in ("10", "15"):
        journal.append({
            "campagne": camp, "evenement": "tirage", "fraction": int(p) / 100.0, "n_total": tailles[p], "n_total_avant_minima": tailles_base[p],
            "minimum_par_cellule": {"accord": C.MIN_ACCORD_PAR_CELLULE, "adjudique": C.MIN_PAR_CELLULE},
            "empreinte_population": emp, "graine_publique": C.GRAINE_PUBLIQUE, "graine_effective": "sha256:" + seed,
            "version_script": empreinte_scripts(), "plan": "stratifie_simple_prefixe_de_cle_pi_exacte",
            "cellules": [{"cellule": nc, "N_h": len(ms), "n_h": allocs[p][k],
                          "fusion": next((f for f in fusions if f["resultat"] == nc), None)}
                         for nc, ms, k in sorted(((T.nom_cellule(k), v, k) for k, v in cellules.items()), key=lambda t: t[0])],
            "complement_couverture": [], "controle_couverture_proba_max_absence": max([c["probabilite_aucun_representant"] for c in couvertures[p]] or [0.0]),
            "fusions": fusions,
        })
    journal.append({"campagne": camp, "evenement": "pilote", "graine_publique": C.GRAINE_PUBLIQUE + ":pilote",
                    "graine_effective": "sha256:" + seed_pil, "n_elements": len(pilote_ids)})
    n_att = sum(1 for p in plan if not p["dispo"])
    z = []          # écart de la fréquence simulée à π exacte, en écarts-types de Monte-Carlo, pour TOUS les éléments (pas seulement les tirés)
    for p in ("10", "15"):
        for i in par_id:
            pi = float(res[p]["pi"][i])
            if 0 < pi < 1:
                z.append(abs(sim[p][i] - pi) / math.sqrt(pi * (1 - pi) / N_SIMULATIONS))
            else:
                assert sim[p][i] == pi
    resume[camp] = {
        "N": N, "tailles": tailles, "tailles_avant_minima": tailles_base,
        "n_10": len(s10), "n_15": len(s15), "adjudiques_10": sum(1 for i in s10 if par_id[i]["statut"] == "adjudique"),
        "adjudiques_15": sum(1 for i in s15 if par_id[i]["statut"] == "adjudique"),
        "accords_10": sum(1 for i in s10 if par_id[i]["statut"] == "accord"), "accords_15": sum(1 for i in s15 if par_id[i]["statut"] == "accord"),
        "emboite": s10 <= s15, "cellules": len(cellules),
        "doublons_retest": sum(p["temoin"] for p in plan), "lignes_de_remise": len(plan),
        "elements_en_attente_de_texte": n_att, "pilote": len(pilote_ids),
        "z_max_simulation_vs_pi_exacte": round(max(z), 3), "z2_moyen_simulation": round(sum(x * x for x in z) / len(z), 3),
        "n_simulations": N_SIMULATIONS,
        "proba_max_absence_de_representant": max([c["probabilite_aucun_representant"] for p in couvertures for c in couvertures[p]] or [0.0]),
    }
    return lignes_dep


journal_dep = []


def main(out):
    journal, resume = [], {}
    traiter(out, "P1", "p1", journal, resume)
    poids = {}
    for r in C.lire_tsv(os.path.join(out, "population", "c5_poids_origine.tsv"))[1]:
        poids[r["id"]] = (r["poids_c5"], r["poids_c5_fraction"])
    traiter(out, "C5", "c5", journal, resume, poids_c5=poids)
    C.ecrire_tsv(os.path.join(out, "tirage", "dependances.tsv"),
                 ["campagne", "grappe", "portee", "n_elements", "n_grappes", "taille_max", "taille_moyenne", "part_plus_grande",
                  "deff_grappes_rho_0_10", "deff_grappes_rho_0_25"], journal_dep)
    C.ecrire_jsonl(os.path.join(out, "tirage", "journal_tirage.jsonl"), journal)
    C.ecrire_json(os.path.join(out, "tirage", "resume.json"), resume)
    print(json.dumps(resume, ensure_ascii=False, indent=1, sort_keys=True))


if __name__ == "__main__":
    main(sys.argv[1])
