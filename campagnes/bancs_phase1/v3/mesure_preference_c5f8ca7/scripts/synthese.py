"""Les tableaux de RESULTATS.md (M0 à M6), formatés depuis les résultats JSON de resultats/ : aucun chiffre n'est saisi à la main.

    python3 -I synthese.py RESULTATS_DIR > RESULTATS_DIR/tableaux.md

Python (stdlib seulement) : outil de mesure hors du moteur ; il relit les JSON produits par m0_couverture.py, analyse_paires.py, analyse_codage.py et analyse_commande.py."""
import json, os, sys

D = sys.argv[1]
L = lambda n: json.load(open(os.path.join(D, n), encoding="utf-8")) if os.path.exists(os.path.join(D, n)) else None
pc = lambda x: "—" if x is None else "%.1f %%" % (100 * x)
f1 = lambda x: "—" if x is None else ("%.2f" % x)
LG = ("fr", "en")
REG = ("RG1", "RG2", "RG3", "RG4")


def tab(entetes, lignes):
    out = ["| " + " | ".join(entetes) + " |", "|" + "|".join("---" for _ in entetes) + "|"]
    out += ["| " + " | ".join(str(c) for c in l) + " |" for l in lignes]
    return "\n".join(out) + "\n"


m0 = L("m0_couverture.json")
cod = L("codage_complet.json")
pc_ = L("paires_complet.json")
pp = L("paires_production.json")
cmd = L("commande_production.json")

if m0:
    print("## M0 : couverture de l'index sur les sens de K (iconclass_04)\n")
    rows = []
    for lg in LG:
        for cat in ("n", "v", "a", "toutes"):
            c = m0["couverture_par_langue_et_categorie"][lg].get(cat)
            if c:
                rows.append([lg, cat, c["faits"], c["avec_rang"], c["sans_rang"], pc(c["part_sans_rang"]), ", ".join("%s %d" % kv for kv in sorted(c.get("raisons_des_sans_rang", {}).items()))])
    print(tab(["langue", "catégorie", "faits sens de K", "avec rang", "sans rang", "part sans rang", "raisons (première qui s'applique)"], rows))
    print("Entrées de l'index sans fait de K : %s (sur %s)\n" % (m0["index_entrees_hors_K"], m0["index_entrees_total"]))


def m1_table(titre, d, cles_lg=LG, premiere=True):
    rows = []
    for lg in cles_lg:
        for w, nom in (("H", "historique"), ("R", "rang_traduction_cumule")):
            x = d[lg][w]
            for r in REG:
                v = x["par_regle"][r]
                rows.append([lg, nom, r, v["premiere/preuves"] if "premiere/preuves" in v else "—",
                             pc(v["premiere/part_tous_plausibles_parmi_les_preuves_a_sens_chemin"]), pc(v["premiere/part_aucun_absurde_parmi_les_preuves_a_sens_chemin"]),
                             pc(v["toutes/part_tous_plausibles_parmi_les_preuves_a_sens_chemin"]), pc(v["toutes/part_aucun_absurde_parmi_les_preuves_a_sens_chemin"])])
    print("### " + titre + "\n")
    print(tab(["langue", "politique", "règle", "preuves (1res)", "1re preuve : tout plausible", "1re : aucun absurde", "toutes : tout plausible", "toutes : aucun absurde"], rows))


if cod:
    print("## Codage en calcul complet (réglages de la mesure c5 : budget par défaut 300 000, pas de délai du noyau, garde-fou de mur 300 s par texte)\n")
    print("### M2 : changements de statut de code\n")
    rows = []
    for lg in LG:
        m = cod["M2"][lg]
        rows.append([lg, m["textes"], m["mesures_completes_dans_les_deux_passes"], len(m["interrompus_ou_en_erreur_H"]), len(m["interrompus_ou_en_erreur_R"]),
                     m["codes_hors_sans_suffisante_compares"], m["nb_changements_de_statut_de_code"], len(m["textes_aux_comptes_differents"]), len(m["textes_a_visee_differente"]),
                     m["nb_textes_a_codes_incomplets_differents"]])
    print(tab(["langue", "textes", "mesurés complets dans les 2 passes", "interrompus H", "interrompus R", "codes comparés", "CHANGEMENTS DE STATUT", "textes aux comptes différents", "visée différente", "codes incomplets différents"], rows))
    print("### M1 (a)(b) : plausibilité des sens `chemin` des preuves des codes conditionnels (RG3 est circulaire)\n")
    m1_table("sens `chemin` (définition de l'étude)", cod["M1_a_b"])
    m1_table("complément : tous les sens lexicaux (`chemin` et `couverture`)", cod["M1_a_b_tous_liens_lexicaux"])
    print("### M3 : ce que la politique change dans les preuves\n")
    rows = []
    for lg in LG:
        m = cod["M3"][lg]
        c = m["codes"]
        dn = m.get("delta_nh", {})
        rows.append([lg, c["codes_conditionnels_communs"], c["solutions_appariees"], c["solutions_avec_changement_de_temoin"], c["liens_changes"],
                     sum(m["changements_de_temoin_par_sens_du_rang"].values()), m["changements_de_temoin_par_sens_du_rang"].get("meilleur_rang", 0),
                     "%d / %d" % (sum(dn.get("hausses", {}).values()), sum(dn.get("baisses", {}).values())), c.get("solutions_a_natures_differentes", 0)])
    print(tab(["langue", "codes", "solutions appariées", "avec changement de témoin", "liens changés", "changements (total)", "dont vers un meilleur rang", "Δ|Hs| : hausses / baisses", "natures différentes"], rows))
    rows = []
    for lg in LG:
        m = cod["M3"][lg]
        for w in "HR":
            x = m["liens_" + w]
            rows.append([lg, w, x["liens_lexicaux"], x.get("liens_chemin", 0), x.get("liens_couverture", 0), x.get("temoins_sans_rang", 0), x.get("temoins_sans_rang_chemin", 0),
                         x.get("liens_avec_un_sens_de_meilleur_rang_a_cout_egal_non_retenu", 0), x.get("choix_tranches_par_le_residu_des_egalites", 0)])
    print(tab(["langue", "passe", "liens lexicaux", "chemin", "couverture", "témoins sans rang", "dont chemin", "meilleur rang à coût égal non retenu", "choix tranchés par le résidu"], rows))
    print("### M4 : sélectivité (codes conclus par texte) et notations visées\n")
    rows = []
    for lg in LG:
        for g in ("positif", "negatif", "indetermine"):
            for w in "HR":
                x = cod["M4"][lg][w][g]
                c = x["codes_conclus"]
                rows.append([lg, g, w, x["mesures_completes"], c["somme"], c["moyenne"], c["p50"], c["p90"], c["max"], x["notation_visee_conclue"]])
    print(tab(["langue", "texte", "passe", "textes mesurés", "codes conclus (somme)", "moyenne", "p50", "p90", "max", "visée conclue"], rows))
    print("Visées conservées (textes positifs) : %s\n" % json.dumps(cod["M4_visees_conservees"], ensure_ascii=False))
    print("### M5 : temps et appels à compatibles/5 (outil de mesure : enveloppes de comptage actives, surcoût inclus ; machine partagée)\n")
    rows = []
    for lg in LG:
        for w in "HR":
            x = cod["M5"][lg][w]
            t = x["mur_total_par_texte_s"]
            rows.append([lg, w, x["textes_mesures"], x["textes_interrompus_ou_en_erreur"], t["somme"], t["p50"], t["p90"], t["max"], x["appels_compatibles"]["somme"], x["appels_compatibles"]["p50"], x["appels_compatibles"]["max"]])
    print(tab(["langue", "passe", "textes", "interrompus", "mur total (s)", "p50 (s)", "p90 (s)", "max (s)", "appels compatibles/5 (somme)", "p50", "max"], rows))
    rows = []
    for w in "HR":
        p = cod["M5_passes"][w]
        c = p["chargement"]
        rows.append([w, round(p["mur_traitement"]), round(p["cpu_total"]), round(p["pic_rss_ko"] / 1e6, 2), round(c["base_et_k_mur"], 1), round(c["index_mur"], 2), round(c["rss_apres_index_ko"] / 1e6, 2), round(c["rss_apres_k_ko"] / 1e6, 2)])
    print(tab(["passe", "mur traitement (s)", "cpu total (s)", "pic RSS (Go)", "chargement base+K (s)", "chargement index (s)", "RSS après index (Go)", "RSS après K (Go)"], rows))


def paires(titre, d):
    print("## %s\n" % titre)
    rows = []
    for lg in LG:
        m = d["M2"][lg]
        rows.append([lg, m["paires"], json.dumps(m["statuts_H"]), json.dumps(m["statuts_R"]), m["nb_changements_de_statut"], m["nb_changements_de_completude"],
                     len(m["paires_avec_nombre_de_preuves_different"]), len(m["paires_avec_ensemble_de_solutions_different"]), len(m["incomplets_H"]), len(m["incomplets_R"]), len(m["erreurs_H"]) + len(m["erreurs_R"])])
    print(tab(["langue", "paires", "statuts H", "statuts R", "CHANGEMENTS DE STATUT", "de complétude", "nombre de preuves différent", "solutions différentes", "incomplets H", "incomplets R", "erreurs"], rows))
    m1_table("M1 (a)(b) sur les 1494 paires de c5 (conclusions), sens `chemin`", d["M1_a_b"]["toutes_conclusions_c5"])
    m1_table("M1 (a)(b), complément : tous les sens lexicaux", d["M1_a_b_tous_liens_lexicaux"]["toutes_conclusions_c5"])
    rows = []
    for lg in LG:
        m = d["M3"][lg]
        dn = m["delta_nh"]
        dv = m["delta_vecteur_l"]
        rows.append([lg, m["solutions_appariees"], m["solutions_avec_au_moins_un_changement_de_temoin"], m["changements_de_temoin_par_lien"], json.dumps(m["changements_de_temoin_par_sens_du_rang"]),
                     "%d / %d" % (dn["hausses"], dn["baisses"]), "%d / %d" % (dv["identiques"], dv["differents"]), m["liens_H"]["temoins_sans_rang"], m["liens_R"]["temoins_sans_rang"]])
    print(tab(["langue", "solutions appariées", "avec changement de témoin", "liens changés", "sens du changement", "Δ|Hs| hausses / baisses", "vecteur L identique / différent", "témoins sans rang H", "témoins sans rang R"], rows))


if pc_:
    paires("Paires (1494) en calcul complet : budget(inf), temps(120), 1e9 inférences", pc_)
if pp:
    paires("Paires (1494) aux réglages de production : budget 300 000, échéance 30 s", pp)

if cmd:
    print("## Commande publique aux réglages de production (budget 300 000, délai 30 000 ms, garde dure 65 s), 600 documents\n")
    print("### M2 : changements de statut\n")
    rows = []
    for lg in LG:
        m = cmd["M2"][lg]
        rows.append([lg, m["documents"], json.dumps(m["etats_H_R"]), m["codes_compares_documents_complets_dans_les_deux"], m["nb_changements_de_statut_documents_complets_dans_les_deux"],
                     "; ".join("%s : %d doc., %d codes" % (k, v["documents"], v["nb_codes_en_difference"]) for k, v in m["documents_non_complets_dans_au_moins_une_passe_par_cause"].items()) or "aucun"])
    print(tab(["langue", "documents", "états H/R", "codes comparés (documents complets dans les 2)", "changements de statut (documents complets dans les 2)", "documents non complets dans au moins une passe, par cause"], rows))
    for k in ("M1_M3", "M1_M3_tous_liens_lexicaux"):
        d = cmd[k]
        rows = []
        for lg in LG:
            for w, nom in (("H", "historique"), ("R", "rang_traduction_cumule")):
                x = d[lg]["M1_a_b"][w]
                for r in REG:
                    v = x[r]
                    rows.append([lg, nom, r, v.get("preuves"), pc(v["part_tous_plausibles_parmi_les_preuves_a_sens_chemin"]), pc(v["part_aucun_absurde_parmi_les_preuves_a_sens_chemin"])])
        print("### M1 (a)(b), %s\n" % ("sens `chemin`" if k == "M1_M3" else "complément : tous les sens lexicaux"))
        print(tab(["langue", "politique", "règle", "preuves", "tout plausible (parmi celles à sens lexical)", "aucun absurde"], rows))
        rows = []
        for lg in LG:
            m = d[lg]["M3"]
            dn = m.get("delta_nh", {})
            rows.append([lg, d[lg]["documents_complets_dans_les_deux"], m.get("solutions_appariees", 0), m.get("solutions_avec_au_moins_un_changement_de_temoin", 0),
                         m.get("changements_de_temoin_par_lien_chemin", 0), json.dumps(m["changements_de_temoin_par_sens_du_rang"]), "%d / %d / %d" % (dn.get("identiques", 0), dn.get("hausses", 0), dn.get("baisses", 0)),
                         m.get("solutions_a_natures_differentes", 0), m["nb_non_appariees"],
                         "%d / %d" % (d[lg]["M1_a_b"]["temoins_chemin_sans_rang_H"], d[lg]["M1_a_b"]["temoins_chemin_sans_rang_R"])])
        print(tab(["langue", "documents complets dans les 2", "solutions appariées", "avec changement de témoin", "liens changés", "sens du changement", "Δ|Hs| identiques / hausses / baisses", "natures différentes", "solutions non appariées", "témoins sans rang H / R"], rows))
    print("### M4 : sélectivité\n")
    rows = []
    for lg in LG:
        for g in ("positif", "negatif", "indetermine"):
            for w in "HR":
                x = cmd["M4"][lg][w][g]
                c = x["codes_conclus"]
                rows.append([lg, g, w, x["documents_complets"], c.get("somme"), c.get("moyenne"), c.get("p50"), c.get("p90"), c.get("max"), x["notation_visee_conclue"]])
    print(tab(["langue", "texte", "passe", "documents complets", "codes conclus (somme)", "moyenne", "p50", "p90", "max", "visée conclue"], rows))
    print("Visées conservées : %s\n" % json.dumps(cmd["M4_visees_conservees"], ensure_ascii=False))
    print("### M5 : temps de la commande (ms par document ; machine partagée)\n")
    rows = []
    for lg in LG:
        for w in "HR":
            x = cmd["M5"][lg][w]
            ph = x["phases_ms"]
            t = ph["total_document"]
            rows.append([lg, w, x["documents"], json.dumps(x["etats"]), round(ph["raisonnement"]["somme"] / 1000), ph["raisonnement"]["p50"], ph["raisonnement"]["p90"], ph["raisonnement"]["max"],
                         round(ph["verification"]["somme"] / 1000), ph["verification"]["p50"], ph["verification"]["p90"], ph["verification"]["max"],
                         round(t["somme"] / 1000), t["p50"], t["p90"], t["max"]])
    print(tab(["langue", "passe", "documents", "états", "raisonnement Σ (s)", "p50 (ms)", "p90", "max", "vérification Σ (s)", "p50", "p90", "max", "total Σ (s)", "p50", "p90", "max"], rows))
