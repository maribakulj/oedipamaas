"""Met en tableaux Markdown mesures.json (produit par analyser.py). python3 -I tableaux.py DOSSIER ; écrit tableaux_noyau04.md."""
import json, pathlib, sys

D = pathlib.Path(sys.argv[1])
M = json.loads((D / "mesures.json").read_text(encoding="utf-8"))
C = M["configurations"]
LG = ("fr", "en")
STAT = ["etablie", "etablie_sous_hypotheses", "non_certifiee", "contradictoire", "ecartee", "inconnue", "incomplet", "erreur", "sans_requete"]
L = []


def tab(entetes, lignes):
    L.append("| " + " | ".join(entetes) + " |")
    L.append("|" + "---|" * len(entetes))
    for r in lignes:
        L.append("| " + " | ".join(str(x) for x in r) + " |")
    L.append("")


def h(t):
    L.append(t)
    L.append("")


h("## 1. Statuts de la condition suffisante, par langue du texte et par configuration")
for l in LG:
    h(f"### {l} ({C['c1']['total_par_langue'][l]} paires)")
    cols = [s for s in STAT if any(C[c]["statuts_par_langue"][l].get(s) for c in C)]
    tab(["configuration"] + cols + ["total"], [[f"{c} {C[c]['titre']}"] + [C[c]["statuts_par_langue"][l].get(s, 0) for s in cols] + [C[c]["total_par_langue"][l]] for c in C])
h("Mesure 0.3 (rappel, `mesure_initiale/tableaux.md`) : fr 751 : 751 inconnue ; en 743 : 20 etablie, 10 etablie_sous_hypotheses, 1 ecartee, 712 inconnue.")

h("## 2. Codes inconditionnels et conditionnels")
tab(["configuration", "fr etablie (inconditionnel)", "fr etablie_sous_hypotheses (conditionnel)", "en etablie", "en etablie_sous_hypotheses", "incomplet fr", "incomplet en"],
    [[c, C[c]["etablissement"]["fr"]["inconditionnel"], C[c]["etablissement"]["fr"]["conditionnel"], C[c]["etablissement"]["en"]["inconditionnel"],
      C[c]["etablissement"]["en"]["conditionnel"], C[c]["incomplet"]["fr"]["nombre"], C[c]["incomplet"]["en"]["nombre"]] for c in C])

h("## 3. Signatures de natures de la première preuve (conditionnels ; ordre standard des termes `preuve/6`)")
for l in LG:
    for c in C:
        s = C[c]["signatures"][l]
        if not s["premiere_preuve"]:
            continue
        h(f"### {l}, {c} ({C[c]['titre']})")
        tab(["signature (première preuve)", "codes"], list(s["premiere_preuve"].items()))
        if s["premiere_preuve"] != s["union_des_preuves_(outil)"]:
            h("Union des natures de toutes les preuves (champ `natures_hypotheses` de l'outil), pour comparaison :")
            tab(["signature (union des preuves)", "codes"], list(s["union_des_preuves_(outil)"].items()))

h("## 4. Faits non certains des premières preuves, par ressource de provenance")
for l in LG:
    for c in C:
        f = C[c]["faits_non_certains"][l]
        if not f["codes_conditionnels"]:
            continue
        h(f"### {l}, {c} : {f['codes_conditionnels']} codes conditionnels, dont {f['codes_sans_fait_non_certain']} sans fait non certain (hypothèses de lecture ou d'inventaire seulement)")
        tab(["ressource", "codes qui en citent", "faits cités"], [[r, n, f["faits_par_ressource"][r]] for r, n in f["codes_par_ressource"].items()])
        tab(["ressource / type de fait / nature", "codes"], list(f["par_ressource_type_nature"].items()))
        tab(["fait le plus fréquent (ressource : fait)", "codes"], [[a.replace("|", "\\|"), n] for a, n in f["faits_les_plus_frequents"][:10]])

h("## 5. Occurrences de mots ayant au moins un `sens/4`")
for l in LG:
    h(f"### {l}")
    tab(["configuration", "textes", "occurrences", "avec ≥ 1 sens/4", "part", "textes avec ≥ 1 occurrence pourvue de sens"],
        [[c, C[c]["occurrences_de_mots"][l]["textes"], C[c]["occurrences_de_mots"][l]["occurrences"], C[c]["occurrences_de_mots"][l]["occurrences_avec_sens"],
          f"{100 * C[c]['occurrences_de_mots'][l]['occurrences_avec_sens'] / max(1, C[c]['occurrences_de_mots'][l]['occurrences']):.1f} %",
          C[c]["occurrences_de_mots"][l]["textes_avec_au_moins_une_occurrence_pourvue_de_sens"]] for c in C])
    h("Par catégorie (n = noms, v = verbes, a = adjectifs, r = relations) : occurrences / avec sens")
    cats = ["n", "v", "a", "r"]
    tab(["configuration"] + cats, [[c] + [f"{C[c]['occurrences_de_mots'][l]['par_categorie'].get(k, {}).get('occurrences', 0)} / {C[c]['occurrences_de_mots'][l]['par_categorie'].get(k, {}).get('avec_sens', 0)}" for k in cats] for c in C])

h("## 6. Part des paires que le périmètre du K couvre")
for l in LG:
    h(f"### {l}")
    tab(["configuration", "paires", "paires avec ≥ 1 occurrence pourvue de sens", "paires dont tous les mots de la requête ont des nœuds dans K", "mots de la requête avec nœuds / mots"],
        [[c, C[c]["couverture_du_perimetre"][l]["paires"], C[c]["couverture_du_perimetre"][l]["paires_avec_une_occurrence_pourvue_de_sens"],
          C[c]["couverture_du_perimetre"][l]["paires_dont_tous_les_mots_de_la_requete_ont_des_noeuds"],
          f"{C[c]['couverture_du_perimetre'][l]['mots_de_requete_avec_noeuds']} / {C[c]['couverture_du_perimetre'][l]['mots_de_requete']}"] for c in C])

for ens, titre in [("ref_etablie", "les codes que la référence dit `etablie`"), ("ref_etablie_sous_hypotheses", "les codes que la référence dit `etablie_sous_hypotheses` et que le moteur ne conclut pas (ni etablie ni etablie_sous_hypotheses)")]:
    h(f"## 7. Omissions : {titre}")
    for lec, nom in [("attribution_litterale", "lecture littérale du § 9"), ("attribution_stricte_(sensibilite)", "lecture stricte (sensibilité)")]:
        for l in LG:
            h(f"### {l}, {nom}")
            causes = ["compilation", "lexicalisation", "connaissances", "desambiguisation", "representation", "inference", "negation", "non_certifiee", "lecteur", "non_attribuee", "mixte"]
            rows = []
            for c in C:
                o = C[c]["omissions"][ens]
                a = o[lec][l]
                rows.append([c, o["codes_de_la_reference"][l], a["nombre"]] + [a["cause_unique_ou_mixte"].get(k, 0) for k in causes])
            tab(["configuration", "codes de la référence", "omissions"] + causes, rows)
            h("Chaque cause comptée (une omission mixte compte dans chacune de ses causes) :")
            causes2 = [k for k in causes if k != "mixte"]
            rows = []
            for c in C:
                a = C[c]["omissions"][ens][lec][l]
                rows.append([c, a["nombre"]] + [a["chaque_cause_comptee"].get(k, 0) for k in causes2])
            tab(["configuration", "omissions"] + causes2, rows)

h("## 7 ter. Les conclusions du moteur, selon le statut de la référence (v3.2) pour la même paire")
refs = ["etablie", "etablie_sous_hypotheses", "non_certifiee", "contradictoire", "divergent", "par_contexte", "ecartee", "ecartee_sous_hypotheses", "inconnue"]
for l in LG:
    h(f"### {l}")
    rows = []
    for c in C:
        for st in ("etablie", "etablie_sous_hypotheses", "ecartee"):
            d = C[c]["conclusions_contre_la_reference"][l][st]
            if d:
                rows.append([c, st] + [d.get(k, 0) for k in refs] + [sum(d.values())])
    tab(["configuration", "moteur"] + [f"ref {k}" for k in refs] + ["total"], rows)

h("## 7 bis. Sur quoi s'appuient les conclusions (première preuve)")
for l in LG:
    h(f"### {l}")
    rows = []
    for c in C:
        for st in ("etablie", "etablie_sous_hypotheses"):
            d = C[c]["appui_des_conclusions"][l][st]
            if d:
                rows.append([c, st] + [d.get(k, 0) for k in ("au_moins_un_lien_par_des_sens_de_K", "repli_D20_seulement", "sans_lien_lexical")])
    tab(["configuration", "statut", "au moins un lien par des sens de K", "repli D20 seulement (mot(L,W))", "sans lien lexical"], rows)

h("## 8. Conclusions injustifiées (mesure de sûreté)")
for c in C:
    h(f"### {c} ({C[c]['titre']})")
    rows = []
    for nom, v in C[c]["conclusions_injustifiees"].items():
        rows.append([nom, v["par_langue"]["fr"], v["par_langue"]["en"], v["nombre"]])
    tab(["catégorie", "fr", "en", "total"], rows)
    lst = [(nom, x) for nom, v in C[c]["conclusions_injustifiees"].items() for x in v["liste"]]
    if lst:
        tab(["cas", "langue", "moteur", "référence", "natures (1re preuve)", "liens (1re preuve)", "compilation", "qualification (codage.pl)", "catégorie"],
            [[x["cas"], x["langue"], x["moteur"], x["reference"], "+".join(x["natures"] or []) or "aucune", x["liens"], x["compilation"], x["qualification"], nom.split(" ")[0]] for nom, x in lst])

h("## 9. Évolution : matrices de transition des statuts par paire")
for k, m in M["evolution"].items():
    for l in LG:
        h(f"### {k.replace('_vers_', ' → ')}, {l}")
        cols = [s for s in STAT if any(m[l][a].get(s) for a in m[l])]
        tab(["de \\ vers"] + cols + ["total"], [[a] + [m[l][a].get(s, 0) for s in cols] + [sum(m[l][a].values())] for a in m[l]])

(D / "tableaux_noyau04.md").write_text("\n".join(L), encoding="utf-8")
print("tableaux_noyau04.md écrit")
