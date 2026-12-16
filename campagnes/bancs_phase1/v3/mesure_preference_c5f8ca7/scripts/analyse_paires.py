"""Analyse des passes « paires » (M1, M2, M3, M5, M6) : historique contre rang_traduction_cumule, sur les 1494 paires de c5.
Python, stdlib seulement (outil de mesure hors moteur ; lib_mesure.py).

    python3 -I analyse_paires.py DOSSIER_H DOSSIER_R SORTIE.json [--entree50 etude_hypotheses_kic/entree_paires.json]

DOSSIER_X : brut/NOM/ (paires.jsonl, alternatives.jsonl, passe.json). Les préalables sont ceux du § 9 :
  M1  la part des preuves rendues (la première, dans l'ordre du moteur, et toutes) dont tous les sens `chemin` sont plausibles, par règle
      (RG3 : CIRCULAIRE, puisque le rang que la politique minimise est celui de RG3 ; RG1, RG2, RG4 : les autres), sur les 50 paires de l'étude
      puis sur toutes les conclusions sous hypothèses de c5 ;
  M2  les changements de statut (et de complétude) ;
  M3  par solution certifiée (la substitution Sigma identifie la solution) : le changement de témoin par occurrence, la distribution de Delta|Hs|
      (hausses et baisses séparées) et du vecteur des L, les changements de nature, le nombre de choix tranchés par le résidu des égalités,
      le nombre de témoins sans rang retenus ;
  M5  le temps du noyau par paire et le nombre d'appels à compatibles/5 ;  M6  tout par langue.
Un résultat défavorable est gardé tel quel."""
import collections, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_mesure as L

dH, dR, sortie = sys.argv[1], sys.argv[2], sys.argv[3]
entree50 = "/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/entree_paires.json"
if "--entree50" in sys.argv:
    entree50 = sys.argv[sys.argv.index("--entree50") + 1]
CINQUANTE = {(x["id"], str(x["n"])) for x in json.load(open(entree50, encoding="utf-8"))}


def charger(d):
    ps = {}
    for x in L.lire_jsonl(os.path.join(d, "paires.jsonl")):
        ps[(x["id"], str(x["n"]))] = x
    return ps, L.lire_alternatives(os.path.join(d, "alternatives.jsonl")), json.load(open(os.path.join(d, "passe.json"), encoding="utf-8"))


H, altH, passeH = charger(dH)
R, altR, passeR = charger(dR)
assert set(H) == set(R), "les deux passes n'ont pas les mêmes paires"
classeur = L.Classeur()
CONCL = ("etablie", "etablie_sous_hypotheses")
LANGUES = ("fr", "en")


def langue(x):
    return x["langue"]


out = {"passes": {"H": {"dossier": dH, "commit": passeH.get("commit"), "reglage": passeH.get("reglage"), "preference": passeH.get("preference")},
                  "R": {"dossier": dR, "commit": passeR.get("commit"), "reglage": passeR.get("reglage"), "preference": passeR.get("preference")}},
       "paires": len(H), "paires_sans_ligne_complete": [list(k) for k, v in list(H.items()) + list(R.items()) if "echec" in v]}

# ------------------------------------------------------------------------------------------------------------------------ M2
m2 = {}
for lg in LANGUES:
    ks = sorted(k for k in H if langue(H[k]) == lg)
    mat = collections.Counter((H[k].get("statut"), R[k].get("statut")) for k in ks)
    chg = [{"id": k[0], "n": k[1], "H": H[k].get("statut"), "R": R[k].get("statut"), "complet_H": H[k].get("complet"), "complet_R": R[k].get("complet")}
           for k in ks if H[k].get("statut") != R[k].get("statut")]
    chg_c = [{"id": k[0], "n": k[1], "complet_H": H[k].get("complet"), "complet_R": R[k].get("complet")} for k in ks if H[k].get("complet") != R[k].get("complet")]
    diff_n = [{"id": k[0], "n": k[1], "H": H[k].get("nb_preuves"), "R": R[k].get("nb_preuves")} for k in ks if H[k].get("nb_preuves") != R[k].get("nb_preuves")]
    # les solutions (Sigma) rendues
    diff_sigma = []
    for k in ks:
        sh = sorted(p["x4"] for p in H[k].get("preuves", []))
        sr = sorted(p["x4"] for p in R[k].get("preuves", []))
        if sh != sr:
            diff_sigma.append({"id": k[0], "n": k[1]})
    m2[lg] = {"paires": len(ks),
              "statuts_H": dict(collections.Counter(H[k].get("statut") for k in ks)), "statuts_R": dict(collections.Counter(R[k].get("statut") for k in ks)),
              "matrice_H_R": {f"{a}->{b}": v for (a, b), v in sorted(mat.items(), key=str)},
              "changements_de_statut": chg, "nb_changements_de_statut": len(chg),
              "changements_de_completude": chg_c, "nb_changements_de_completude": len(chg_c),
              "paires_avec_nombre_de_preuves_different": diff_n, "paires_avec_ensemble_de_solutions_different": diff_sigma,
              "incomplets_H": [list(k) for k in ks if H[k].get("complet") not in (None, "complet") or H[k].get("statut") == "incomplet"],
              "incomplets_R": [list(k) for k in ks if R[k].get("complet") not in (None, "complet") or R[k].get("statut") == "incomplet"],
              "erreurs_H": [list(k) for k in ks if H[k].get("statut") == "erreur"], "erreurs_R": [list(k) for k in ks if R[k].get("statut") == "erreur"]}
out["M2"] = m2


# ------------------------------------------------------------------------------------------------------------------------ M1
def m1_une(ps, alt, cles, lg, kinds=("chemin",)):
    """ps : {clé : ligne} ; cles : les paires retenues ; une langue"""
    res = {"conclusions": 0, "preuves_premieres": 0, "preuves_toutes": 0}
    cpt = {r: collections.Counter() for r in L.REGLES}
    for k in cles:
        x = ps[k]
        if langue(x) != lg or x.get("statut") not in CONCL:
            continue
        res["conclusions"] += 1
        premiere = True
        existe = {r: False for r in L.REGLES}
        for p in x["preuves"]:
            cl = L.classer_preuve(classeur, p["lt"], L.sens_chemin_paire(p, kinds))
            for r in L.REGLES:
                c = cpt[r]
                for portee in (["toutes", "premiere"] if premiere else ["toutes"]):
                    c[f"{portee}/preuves"] += 1
                    c[f"{portee}/tous_plausibles"] += cl[r]["tous_plausibles"]
                    c[f"{portee}/aucun_absurde"] += cl[r]["aucun_absurde"]
                    if not cl["vide"]:
                        c[f"{portee}/avec_sens_chemin"] += 1
                        c[f"{portee}/avec_sens_chemin_tous_plausibles"] += cl[r]["tous_plausibles"]
                        c[f"{portee}/avec_sens_chemin_aucun_absurde"] += cl[r]["aucun_absurde"]
                if cl[r]["tous_plausibles"] and not cl["vide"]:
                    existe[r] = True
            premiere = False
        for r in L.REGLES:
            cpt[r]["conclusions_dont_une_preuve_tous_plausibles_avec_sens_chemin"] += existe[r]
    res["par_regle"] = {}
    for r in L.REGLES:
        c = cpt[r]
        d = {k: v for k, v in sorted(c.items())}
        for portee in ("premiere", "toutes"):
            n = c[f"{portee}/preuves"]
            nc = c[f"{portee}/avec_sens_chemin"]
            d[f"{portee}/part_tous_plausibles"] = L.part(c[f"{portee}/tous_plausibles"], n)
            d[f"{portee}/part_tous_plausibles_parmi_les_preuves_a_sens_chemin"] = L.part(c[f"{portee}/avec_sens_chemin_tous_plausibles"], nc)
            d[f"{portee}/part_aucun_absurde_parmi_les_preuves_a_sens_chemin"] = L.part(c[f"{portee}/avec_sens_chemin_aucun_absurde"], nc)
        res["par_regle"][r] = d
    res["preuves_premieres"] = cpt["RG3"]["premiere/preuves"]
    res["preuves_toutes"] = cpt["RG3"]["toutes/preuves"]
    return res


m1 = {}
for nom, cles in (("50_paires", [k for k in H if k in CINQUANTE]), ("toutes_conclusions_c5", list(H))):
    m1[nom] = {}
    for lg in LANGUES:
        m1[nom][lg] = {"H": m1_une(H, altH, cles, lg), "R": m1_une(R, altR, cles, lg)}
out["M1_a_b"] = m1
# COMPLÉMENT (hors définition de l'étude) : tous les sens témoins lexicaux, `chemin` ET `couverture` (en anglais la plupart des liens sont des couvertures, que M1 (a)(b) ignore)
m1t = {}
for nom, cles in (("50_paires", [k for k in H if k in CINQUANTE]), ("toutes_conclusions_c5", list(H))):
    m1t[nom] = {lg: {"H": m1_une(H, altH, cles, lg, ("chemin", "couverture")), "R": m1_une(R, altR, cles, lg, ("chemin", "couverture"))} for lg in LANGUES}
out["M1_a_b_tous_liens_lexicaux"] = m1t
out["M1_note"] = ("RG3 est CIRCULAIRE : il classe par le rang même que la politique minimise ; sa hausse mesure la cohérence de la politique avec sa propre définition. "
                  "RG1, RG2 et RG4 sont les autres règles de l'étude. Une proposition (a) ou (b) n'est PAS une amélioration de la qualité des preuves : cela exige (c), l'annotation à l'aveugle.")


# ------------------------------------------------------------------------------------------------------------------------ M3
def liens_lex(p):
    return [j for j in p["liens"] if j.get("k") in ("couverture", "chemin")]


def cle_lien(j):
    return (j["c"], j["atome"])


def alt_de(alt, j):
    a = alt.get(j["cle"])
    return a["alts"] if a and isinstance(a["alts"], list) else []


def egalite_residuelle(alt, j):
    """le nombre d'autres sens témoins de même coût de connaissance (nh) et de même rang que le sens retenu : le choix est départagé par les identifiants"""
    al = alt_de(alt, j)
    me = [a for a in al if a["s0"] == j["s0"]]
    if not me:
        return None
    me = me[0]
    return sum(1 for a in al if a["s0"] != j["s0"] and a["nh"] == me["nh"] and a["r"] == me["r"])


def meilleur_rang_a_cout_egal(alt, j):
    """True si un autre sens témoin de même nh a un rang strictement meilleur (ou un rang quand le retenu n'en a pas) que le retenu"""
    al = alt_de(alt, j)
    me = [a for a in al if a["s0"] == j["s0"]]
    if not me:
        return None
    me = me[0]
    def cle(r):
        return (1, 0) if r is None else (0, r)
    return any(a["nh"] == me["nh"] and cle(a["r"]) < cle(me["r"]) for a in al)


def compter_liens(ps, alt, lg, pop):
    c = collections.Counter()
    for k, x in ps.items():
        if langue(x) != lg or x.get("statut") not in CONCL:
            continue
        for p in x["preuves"]:
            for j in liens_lex(p):
                c["liens_lexicaux"] += 1
                c[f"liens_{j['k']}"] += 1
                if j.get("r") is None:
                    c["temoins_sans_rang"] += 1
                    c[f"temoins_sans_rang_{j['k']}"] += 1
                e = egalite_residuelle(alt, j)
                if e is None:
                    c["liens_sans_alternatives_connues"] += 1
                elif e > 0:
                    c["choix_tranches_par_le_residu_des_egalites"] += 1
                    c[f"choix_tranches_par_le_residu_{j['k']}"] += 1
                b = meilleur_rang_a_cout_egal(alt, j)
                if b:
                    c["liens_avec_un_sens_de_meilleur_rang_a_cout_egal_non_retenu"] += 1
    return dict(c)


def comparer_preuves(ph, pr, altH_, altR_):
    d = {"d_nh": pr["nh"] - ph["nh"]}
    vh, vr = ph["vecteur_l"], pr["vecteur_l"]
    d["vecteur_connu"] = None not in vh and None not in vr and len(vh) == len(vr)
    if d["vecteur_connu"]:
        d["vecteur_identique"] = vh == vr
        d["d_somme_l"] = sum(vr) - sum(vh)
        d["lex"] = 0 if vh == vr else (-1 if vr < vh else 1)
    # témoins par lien lexical (même conjoint et même atome)
    lh = {cle_lien(j): j for j in liens_lex(ph)}
    lr = {cle_lien(j): j for j in liens_lex(pr)}
    ch = []
    for k, jh in lh.items():
        jr = lr.get(k)
        if jr is None:
            continue
        if jh["s0"] != jr["s0"]:
            def cle(r):
                return (1, 0) if r is None else (0, r)
            sens = "meilleur_rang" if cle(jr.get("r")) < cle(jh.get("r")) else ("rang_egal" if cle(jr.get("r")) == cle(jh.get("r")) else "pire_rang")
            ch.append({"atome": jh["atome"], "o": jh["o"], "H": jh["s0"], "R": jr["s0"], "rang_H": jh.get("r"), "rang_R": jr.get("r"), "sens": sens, "k": jh["k"],
                       "mot": jh.get("w")})
    d["changements_de_temoin"] = ch
    d["liens_lexicaux"] = len(lh)
    d["occurrences_changees"] = len({c["o"] for c in ch})
    nat_h, nat_r = ph["natures"], pr["natures"]
    d["natures_H"], d["natures_R"] = nat_h, nat_r
    d["natures_differentes"] = {n: nat_r.get(n, 0) - nat_h.get(n, 0) for n in set(nat_h) | set(nat_r) if nat_r.get(n, 0) != nat_h.get(n, 0)}
    d["sk_H"], d["sk_R"] = ph["sk"], pr["sk"]
    d["sk_differents"] = ph["sk"] != pr["sk"]
    return d


m3 = {}
for lg in LANGUES:
    ks = sorted(k for k in H if langue(H[k]) == lg and H[k].get("statut") in CONCL and R[k].get("statut") in CONCL)
    sol = []
    non_appariees = []
    for k in ks:
        ph = {p["x4"]: p for p in H[k]["preuves"]}
        pr = {p["x4"]: p for p in R[k]["preuves"]}
        for s in sorted(set(ph) | set(pr)):
            if s not in ph or s not in pr:
                non_appariees.append({"id": k[0], "n": k[1], "sigma": s, "dans": "H" if s in ph else "R"})
                continue
            d = comparer_preuves(ph[s], pr[s], altH, altR)
            d.update({"id": k[0], "n": k[1], "sigma": s})
            sol.append(d)
    dn = [d["d_nh"] for d in sol]
    haus = [v for v in dn if v > 0]
    bais = [v for v in dn if v < 0]
    vc = [d for d in sol if d["vecteur_connu"]]
    ch_all = [c for d in sol for c in d["changements_de_temoin"]]
    m3[lg] = {
        "solutions_appariees": len(sol), "solutions_non_appariees": non_appariees,
        "solutions_avec_au_moins_un_changement_de_temoin": sum(1 for d in sol if d["changements_de_temoin"]),
        "changements_de_temoin_par_lien": len(ch_all), "occurrences_changees": sum(d["occurrences_changees"] for d in sol),
        "changements_de_temoin_par_sens_du_rang": dict(collections.Counter(c["sens"] for c in ch_all)),
        "changements_de_temoin_par_genre_de_lien": dict(collections.Counter(c["k"] for c in ch_all)),
        "delta_nh": {"identiques": sum(1 for v in dn if v == 0), "hausses": len(haus), "baisses": len(bais),
                     "distribution_hausses": dict(collections.Counter(haus)), "distribution_baisses": dict(collections.Counter(bais)),
                     "somme_delta": sum(dn)},
        "delta_vecteur_l": {"solutions_a_vecteur_connu": len(vc), "identiques": sum(1 for d in vc if d["vecteur_identique"]),
                            "differents": sum(1 for d in vc if not d["vecteur_identique"]),
                            "lex_R_moins_cher": sum(1 for d in vc if d["lex"] < 0), "lex_R_plus_cher": sum(1 for d in vc if d["lex"] > 0),
                            "distribution_delta_somme": dict(collections.Counter(d["d_somme_l"] for d in vc))},
        "changements_de_nature": {"solutions_a_natures_differentes": sum(1 for d in sol if d["natures_differentes"]),
                                  "par_nature_(somme_des_deltas)": dict(collections.Counter()),
                                  "connaissance_contestee_apparait": sum(1 for d in sol if d["natures_differentes"].get("connaissance_contestee", 0) > 0),
                                  "connaissance_contestee_disparait": sum(1 for d in sol if d["natures_differentes"].get("connaissance_contestee", 0) < 0),
                                  "sk_differents": sum(1 for d in sol if d["sk_differents"])},
        "liens_H": compter_liens(H, altH, lg, "H"), "liens_R": compter_liens(R, altR, lg, "R"),
        "detail_des_solutions_a_changement": [d for d in sol if d["changements_de_temoin"] or d["d_nh"] != 0 or d["natures_differentes"]],
    }
    nat = collections.Counter()
    for d in sol:
        for n, v in d["natures_differentes"].items():
            nat[n] += v
    m3[lg]["changements_de_nature"]["par_nature_(somme_des_deltas)"] = dict(nat)
out["M3"] = m3


# ------------------------------------------------------------------------------------------------------------------------ M5, M6
def m5(ps, lg):
    ks = [k for k, x in ps.items() if langue(x) == lg]
    mn = [ps[k]["mur_noyau"] for k in ks if "mur_noyau" in ps[k]]
    ml = [ps[k]["mur_lecture"] for k in ks if "mur_lecture" in ps[k]]
    ap = [ps[k]["appels_compatibles"] for k in ks if "appels_compatibles" in ps[k]]
    inf = [ps[k]["inferences_noyau"] for k in ks if "inferences_noyau" in ps[k]]
    kc = [k for k in ks if ps[k].get("statut") in CONCL]
    return {"paires": len(ks), "mur_noyau_s": L.stats_liste(mn), "mur_lecture_s": L.stats_liste(ml), "appels_compatibles": L.stats_liste(ap),
            "inferences_noyau": L.stats_liste(inf),
            "conclusions": {"n": len(kc), "mur_noyau_s": L.stats_liste([ps[k]["mur_noyau"] for k in kc]),
                            "appels_compatibles": L.stats_liste([ps[k]["appels_compatibles"] for k in kc])}}


out["M5"] = {lg: {"H": m5(H, lg), "R": m5(R, lg)} for lg in LANGUES}
out["M5_passes"] = {"H": {k: passeH.get(k) for k in ("mur_traitement", "cpu_total", "pic_rss_ko", "chargement")},
                    "R": {k: passeR.get(k) for k in ("mur_traitement", "cpu_total", "pic_rss_ko", "chargement")}}
json.dump(out, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for lg in LANGUES:
    print(lg, "statuts changés :", m2[lg]["nb_changements_de_statut"], "| solutions appariées :", m3[lg]["solutions_appariees"],
          "| avec changement de témoin :", m3[lg]["solutions_avec_au_moins_un_changement_de_temoin"])
