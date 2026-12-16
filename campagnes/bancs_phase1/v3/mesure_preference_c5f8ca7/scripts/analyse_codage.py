"""Analyse des passes « codage » (M1, M2, M3, M4, M5, M6) : historique contre rang_traduction_cumule, sur les 600 textes de la sélectivité c5
(200 fiches : 100 fr, 100 en ; positif, négatif, indéterminé). Python, stdlib seulement (outil de mesure hors moteur ; lib_mesure.py).

    python3 -I analyse_codage.py DOSSIER_H DOSSIER_R SORTIE.json

DOSSIER_X : brut/NOM/ (codage.jsonl, alternatives.jsonl, passe.json), produits par mesure_pref.pl (réglage complet ou production).
Unité : le couple (texte, notation). Un texte interrompu par le garde-fou de mur (statut `interrompu`) ou en erreur est exclu des comparaisons et listé ;
un texte interrompu dans UNE passe seulement est un écart opérationnel (de temps), listé à part et jamais compté comme changement de statut."""
import collections, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_mesure as L

dH, dR, sortie = sys.argv[1], sys.argv[2], sys.argv[3]
CONCLUS = ("etabli", "conditionnel")
GENRES = ("positif", "negatif", "indetermine")
LANGUES = ("fr", "en")


def charger(d):
    ts = {}
    for x in L.lire_jsonl(os.path.join(d, "codage.jsonl")):
        ts[(x["langue"], x["k"], x["g"])] = x
    return ts, L.lire_alternatives(os.path.join(d, "alternatives.jsonl")), json.load(open(os.path.join(d, "passe.json"), encoding="utf-8"))


H, altH, passeH = charger(dH)
R, altR, passeR = charger(dR)
assert set(H) == set(R), "les deux passes n'ont pas les mêmes textes"
classeur = L.Classeur()


def mesure_ok(x):
    return "comptes" in x["v"]


out = {"passes": {n: {"dossier": d, "commit": p.get("commit"), "reglage": p.get("reglage"), "preference": p.get("preference"), "k": p.get("k_mode", {}).get("version"),
                      "garde_mur_par_texte": p.get("garde_mur_par_texte")} for n, d, p in (("H", dH, passeH), ("R", dR, passeR))},
       "textes": len(H)}

# ------------------------------------------------------------------------------------------------------------------------ M2
m2 = {}
for lg in LANGUES:
    ks = sorted(k for k in H if k[0] == lg)
    ok_deux = [k for k in ks if mesure_ok(H[k]) and mesure_ok(R[k])]
    interr_H = [k for k in ks if not mesure_ok(H[k])]
    interr_R = [k for k in ks if not mesure_ok(R[k])]
    seulement_H = [k for k in interr_H if k not in interr_R]
    seulement_R = [k for k in interr_R if k not in interr_H]
    chg_codes, chg_texte, chg_visee, chg_inc = [], [], [], []
    n_codes = 0
    for k in ok_deux:
        h, r = H[k], R[k]
        sh, sr = h["codes_par_statut"], r["codes_par_statut"]
        stat_h = {n: s for s, ns in sh.items() for n in ns}
        stat_r = {n: s for s, ns in sr.items() for n in ns}
        n_codes += len(stat_h)
        diff = {n: [stat_h.get(n, "sans_suffisante"), stat_r.get(n, "sans_suffisante")] for n in set(stat_h) | set(stat_r) if stat_h.get(n) != stat_r.get(n)}
        if diff:
            chg_codes.append({"texte": list(k), "codes": diff})
        if h["v"].get("comptes") != r["v"].get("comptes"):
            chg_texte.append({"texte": list(k), "H": h["v"].get("comptes"), "R": r["v"].get("comptes")})
        if (h["v"].get("statut"), h["v"].get("complet")) != (r["v"].get("statut"), r["v"].get("complet")):
            chg_visee.append({"texte": list(k), "H": [h["v"].get("statut"), h["v"].get("complet")], "R": [r["v"].get("statut"), r["v"].get("complet")]})
        ih, ir = h.get("codes_incomplets", []), r.get("codes_incomplets", [])
        if ih != ir:
            chg_inc.append({"texte": list(k), "H": ih, "R": ir})
    m2[lg] = {"textes": len(ks), "mesures_completes_dans_les_deux_passes": len(ok_deux), "codes_hors_sans_suffisante_compares": n_codes,
              "interrompus_ou_en_erreur_H": [{"texte": list(k), "statut": H[k]["v"].get("statut"), "cause": H[k]["v"].get("interruption")} for k in interr_H],
              "interrompus_ou_en_erreur_R": [{"texte": list(k), "statut": R[k]["v"].get("statut"), "cause": R[k]["v"].get("interruption")} for k in interr_R],
              "interrompus_dans_H_seulement": [list(k) for k in seulement_H], "interrompus_dans_R_seulement": [list(k) for k in seulement_R],
              "changements_de_statut_de_code": chg_codes, "nb_textes_avec_changement_de_statut_de_code": len(chg_codes),
              "nb_changements_de_statut_de_code": sum(len(c["codes"]) for c in chg_codes),
              "textes_aux_comptes_differents": chg_texte, "textes_a_visee_differente": chg_visee,
              "textes_a_codes_incomplets_differents": chg_inc, "nb_textes_a_codes_incomplets_differents": len(chg_inc),
              "textes_avec_codes_incomplets_H": sum(1 for k in ok_deux if H[k].get("codes_incomplets")),
              "textes_avec_codes_incomplets_R": sum(1 for k in ok_deux if R[k].get("codes_incomplets"))}
out["M2"] = m2


# ------------------------------------------------------------------------------------------------------------------------ M4
def m4(ts, lg):
    res = {}
    for g in GENRES:
        ok = [x for k, x in ts.items() if k[0] == lg and k[2] == g and mesure_ok(x)]
        concl = [sum(x["v"]["comptes"].get(s, 0) for s in CONCLUS) for x in ok]
        res[g] = {"mesures_completes": len(ok), "codes_conclus": L.stats_liste(concl),
                  "notation_visee_conclue": sum(1 for x in ok if x["v"]["statut"] in CONCLUS),
                  "statut_de_la_visee": dict(collections.Counter(x["v"]["statut"] for x in ok)),
                  "codes_conditionnels": sum(x["v"]["comptes"].get("conditionnel", 0) for x in ok),
                  "codes_etablis": sum(x["v"]["comptes"].get("etabli", 0) for x in ok)}
    tous = sum(res[g]["codes_conclus"]["somme"] for g in GENRES)
    res["codes_conclus_tous_textes"] = tous
    res["notations_visees_concluses_des_textes_positifs"] = res["positif"]["notation_visee_conclue"]
    return res


out["M4"] = {lg: {"H": m4(H, lg), "R": m4(R, lg)} for lg in LANGUES}
# l'égalité des ensembles de codes : les notations visées conservées (statut de la visée identique, texte par texte)
out["M4_visees_conservees"] = {lg: {"textes_positifs_a_visee_conclue_H": sum(1 for k, x in H.items() if k[0] == lg and k[2] == "positif" and mesure_ok(x) and x["v"]["statut"] in CONCLUS),
                                    "dont_conclue_aussi_dans_R": sum(1 for k, x in H.items() if k[0] == lg and k[2] == "positif" and mesure_ok(x) and mesure_ok(R[k])
                                                                      and x["v"]["statut"] in CONCLUS and R[k]["v"]["statut"] in CONCLUS)} for lg in LANGUES}
out["M4_note"] = ("(i) la qualité des preuves sélectionnées (M1, M3) est ce que la politique vise ; (ii) la pertinence des codes est ce qu'elle ne change pas, par construction "
                  "(proposition 3). Une amélioration de (i) n'est jamais présentée comme une amélioration de (ii) ; un écart de (ii) viendrait d'un effet opérationnel (M2, M5) "
                  "et serait expliqué un par un.")


# ------------------------------------------------------------------------------------------------------------------------ M1
def m1_une(ts, alts, lg, kinds=("chemin",)):
    cpt = {r: collections.Counter() for r in L.REGLES}
    n_codes = 0
    for k, x in ts.items():
        if k[0] != lg or not mesure_ok(x):
            continue
        for code in x["conditionnels"]:
            n_codes += 1
            existe = {r: False for r in L.REGLES}
            for i, p in enumerate(code["ps"]):
                lt = lg
                cl = L.classer_preuve(classeur, lt, L.sens_chemin_code(p, alts, kinds))
                for r in L.REGLES:
                    c = cpt[r]
                    for portee in (["toutes", "premiere"] if i == 0 else ["toutes"]):
                        c[f"{portee}/preuves"] += 1
                        c[f"{portee}/tous_plausibles"] += cl[r]["tous_plausibles"]
                        c[f"{portee}/aucun_absurde"] += cl[r]["aucun_absurde"]
                        if not cl["vide"]:
                            c[f"{portee}/avec_sens_chemin"] += 1
                            c[f"{portee}/avec_sens_chemin_tous_plausibles"] += cl[r]["tous_plausibles"]
                            c[f"{portee}/avec_sens_chemin_aucun_absurde"] += cl[r]["aucun_absurde"]
                    if cl[r]["tous_plausibles"] and not cl["vide"]:
                        existe[r] = True
            for r in L.REGLES:
                cpt[r]["codes_dont_une_preuve_tous_plausibles_avec_sens_chemin"] += existe[r]
    res = {"codes_conditionnels": n_codes, "par_regle": {}}
    for r in L.REGLES:
        c = cpt[r]
        d = {k: v for k, v in sorted(c.items())}
        for portee in ("premiere", "toutes"):
            n, nc = c[f"{portee}/preuves"], c[f"{portee}/avec_sens_chemin"]
            d[f"{portee}/part_tous_plausibles"] = L.part(c[f"{portee}/tous_plausibles"], n)
            d[f"{portee}/part_tous_plausibles_parmi_les_preuves_a_sens_chemin"] = L.part(c[f"{portee}/avec_sens_chemin_tous_plausibles"], nc)
            d[f"{portee}/part_aucun_absurde_parmi_les_preuves_a_sens_chemin"] = L.part(c[f"{portee}/avec_sens_chemin_aucun_absurde"], nc)
        res["par_regle"][r] = d
    return res


out["M1_a_b"] = {lg: {"H": m1_une(H, altH, lg), "R": m1_une(R, altR, lg)} for lg in LANGUES}
# COMPLÉMENT (hors définition de l'étude) : tous les sens témoins lexicaux, `chemin` ET `couverture`
out["M1_a_b_tous_liens_lexicaux"] = {lg: {"H": m1_une(H, altH, lg, ("chemin", "couverture")), "R": m1_une(R, altR, lg, ("chemin", "couverture"))} for lg in LANGUES}
out["M1_note"] = ("RG3 est CIRCULAIRE (le rang que la politique minimise) ; RG1, RG2 et RG4 sont les autres règles de l'étude. Population : les codes conditionnels (texte, notation) des textes "
                  "mesurés complets ; première preuve = la première dans l'ordre du moteur. Ce n'est pas une mesure de la qualité des preuves (cela exige M1 (c), l'annotation à l'aveugle).")


# ------------------------------------------------------------------------------------------------------------------------ M3
def liens_lex(p):
    return p["j"]


def sig_lien(j, alts):
    a = alts[j["c"]]
    return (a["cat"], a["w"], a["t"])


def tie_info(alts, j):
    a = alts.get(j["c"])
    al = a["alts"] if a and isinstance(a["alts"], list) else []
    me = [x for x in al if x["s0"] == j["s0"]]
    if not me:
        return None, None
    me = me[0]

    def cle(r):
        return (1, 0) if r is None else (0, r)
    egal = sum(1 for x in al if x["s0"] != j["s0"] and x["nh"] == me["nh"] and x["r"] == me["r"])
    meilleur = any(x["nh"] == me["nh"] and cle(x["r"]) < cle(me["r"]) for x in al)
    return egal, meilleur


def liens_stats(ts, alts, lg):
    c = collections.Counter()
    for k, x in ts.items():
        if k[0] != lg or not mesure_ok(x):
            continue
        for code in x["conditionnels"]:
            for p in code["ps"]:
                for j in p["j"]:
                    c["liens_lexicaux"] += 1
                    c[f"liens_{j['k']}"] += 1
                    if j.get("r") is None:
                        c["temoins_sans_rang"] += 1
                        c[f"temoins_sans_rang_{j['k']}"] += 1
                    e, m = tie_info(alts, j)
                    if e is None:
                        c["liens_sans_alternatives_connues"] += 1
                        continue
                    if e > 0:
                        c["choix_tranches_par_le_residu_des_egalites"] += 1
                    if m:
                        c["liens_avec_un_sens_de_meilleur_rang_a_cout_egal_non_retenu"] += 1
    return dict(c)


def m3_une_langue(lg):
    cod = collections.Counter()
    dn_h, dn_b = collections.Counter(), collections.Counter()
    nat = collections.Counter()
    ch_sens = collections.Counter()
    ch_genre = collections.Counter()
    exemples = []
    for k in sorted(k for k in H if k[0] == lg and mesure_ok(H[k]) and mesure_ok(R[k])):
        ch, cr = {c["n"]: c for c in H[k]["conditionnels"]}, {c["n"]: c for c in R[k]["conditionnels"]}
        for n in sorted(set(ch) | set(cr)):
            if n not in ch or n not in cr:
                cod["codes_conditionnels_dans_une_seule_passe"] += 1
                continue
            cod["codes_conditionnels_communs"] += 1
            ph = {p["sg"]: p for p in ch[n]["ps"]}
            pr = {p["sg"]: p for p in cr[n]["ps"]}
            if len(ch[n]["ps"]) != len(cr[n]["ps"]):
                cod["codes_a_nombre_de_preuves_different"] += 1
            changed_code = False
            for sg in sorted(set(ph) | set(pr)):
                if sg not in ph or sg not in pr:
                    cod["solutions_non_appariees"] += 1
                    continue
                a, b = ph[sg], pr[sg]
                cod["solutions_appariees"] += 1
                dn = b["nh"] - a["nh"]
                if dn > 0:
                    dn_h[dn] += 1
                elif dn < 0:
                    dn_b[dn] += 1
                else:
                    cod["delta_nh_nul"] += 1
                # témoin par lien (clé du lien : cat, mot, type, occurrence) ; le lien lexical porte le sens témoin
                la = {(sig_lien(j, altH), j["o"], j["k"]): j for j in a["j"]}
                lb = {(sig_lien(j, altR), j["o"], j["k"]): j for j in b["j"]}
                # les liens du même (cat, mot, type) dans l'ordre : appariement par position quand l'occurrence ou le genre change
                ga, gb = collections.defaultdict(list), collections.defaultdict(list)
                for j in a["j"]:
                    ga[sig_lien(j, altH)].append(j)
                for j in b["j"]:
                    gb[sig_lien(j, altR)].append(j)
                chg = 0
                for s, ja in ga.items():
                    jb = gb.get(s, [])
                    for x_, y_ in zip(ja, jb):
                        if x_["s0"] != y_["s0"]:
                            chg += 1

                            def cle(r):
                                return (1, 0) if r is None else (0, r)
                            ch_sens["meilleur_rang" if cle(y_.get("r")) < cle(x_.get("r")) else ("rang_egal" if cle(y_.get("r")) == cle(x_.get("r")) else "pire_rang")] += 1
                            ch_genre[x_["k"]] += 1
                if chg:
                    cod["solutions_avec_changement_de_temoin"] += 1
                    changed_code = True
                    cod["liens_changes"] += chg
                nh_, nr_ = set(a["n"]), set(b["n"])
                if nh_ != nr_:
                    cod["solutions_a_natures_differentes"] += 1
                    for x_ in nr_ - nh_:
                        nat[f"+{x_}"] += 1
                    for x_ in nh_ - nr_:
                        nat[f"-{x_}"] += 1
                if a["sk"] != b["sk"]:
                    cod["solutions_a_faits_de_sens_differents"] += 1
                if len(exemples) < 5 and (chg or dn):
                    exemples.append({"texte": list(k), "code": n, "sigma": sg, "d_nh": dn, "liens_changes": chg})
            if changed_code:
                cod["codes_avec_au_moins_une_solution_a_temoin_change"] += 1
    return {"codes": dict(cod), "delta_nh": {"hausses": dict(dn_h), "baisses": dict(dn_b)}, "changements_de_nature_(ensembles)": dict(nat),
            "changements_de_temoin_par_sens_du_rang": dict(ch_sens), "changements_de_temoin_par_genre_de_lien": dict(ch_genre),
            "liens_H": liens_stats(H, altH, lg), "liens_R": liens_stats(R, altR, lg), "exemples": exemples}


out["M3"] = {lg: m3_une_langue(lg) for lg in LANGUES}


# ------------------------------------------------------------------------------------------------------------------------ M5, M6
def m5(ts, lg):
    ok = [x for k, x in ts.items() if k[0] == lg and mesure_ok(x)]
    tot = [x["v"]["mesure"]["total_mur"] for x in ok]
    lec = [x["v"]["mesure"]["lecture"]["mur"] for x in ok]
    cod = [x["v"]["mesure"]["codage"]["mur"] for x in ok if x["v"]["mesure"]["codage"]]
    cpu = [x["v"]["mesure"]["codage"]["cpu"] for x in ok if x["v"]["mesure"]["codage"]]
    ap = [x["appels_compatibles"] for x in ok]
    ints = [k for k, x in ts.items() if k[0] == lg and not mesure_ok(x)]
    return {"textes_mesures": len(ok), "textes_interrompus_ou_en_erreur": len(ints), "mur_total_par_texte_s": L.stats_liste(tot), "mur_lecture_s": L.stats_liste(lec),
            "mur_codage_s": L.stats_liste(cod), "cpu_codage_s": L.stats_liste(cpu), "appels_compatibles": L.stats_liste(ap),
            "textes_plus_lents_5": sorted(((round(x["v"]["mesure"]["total_mur"], 2), x["k"], x["g"]) for x in ok), reverse=True)[:5]}


out["M5"] = {lg: {"H": m5(H, lg), "R": m5(R, lg)} for lg in LANGUES}
out["M5_passes"] = {n: {k: p.get(k) for k in ("mur_traitement", "cpu_total", "pic_rss_ko", "chargement", "analyses")} for n, p in (("H", passeH), ("R", passeR))}
json.dump(out, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for lg in LANGUES:
    print(lg, "changements de statut de code :", m2[lg]["nb_changements_de_statut_de_code"], "| interrompus H/R seulement :",
          len(m2[lg]["interrompus_dans_H_seulement"]), len(m2[lg]["interrompus_dans_R_seulement"]), "| solutions appariées :", out["M3"][lg]["codes"].get("solutions_appariees"))
