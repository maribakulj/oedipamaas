"""Dépouillement des sorties de la mesure F-26 (crochet hook_f26.pl) : comptes, intervalles de Wilson, tableaux, exemples.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5 ; docs/AUDIT_LANGAGES.md, ligne 16 : « outils de mesure : comparaisons, bootstrap,
tableaux ») : ce script ne construit ni ne manipule de connaissances et n'entre dans aucun composant du moteur : il lit des JSON et des
JSONL de mesure et écrit des comptes. Le crochet qui interroge le moteur (hook_f26.pl) et le compteur de conflits de K (f2_conflits.pl) sont,
eux, en Prolog. Les erreurs sont explicites : aucun repli, aucun ensemble attendu vide accepté en silence.

Usage :
  python3 -I depouiller.py dev    BRUT_SANS.json BRUT_AVEC.json F26.jsonl COMPTES.json SORTIE.json
  python3 -I depouiller.py codage CODAGE_AVEC.json F26.jsonl COMPTES.json [CODAGE_SANS.json] SORTIE.json
"""
import collections, json, math, sys


def wilson(k, n, z=1.959964):
    """Intervalle de Wilson à 95 % pour une proportion k/n (n > 0) ; None si n == 0 (jamais de 0/0 déguisé)."""
    if n == 0:
        return None
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return [round(max(0.0, c - h), 4), round(min(1.0, c + h), 4)]


def lire_jsonl(chemin):
    out = []
    with open(chemin, encoding="utf-8") as f:
        for i, l in enumerate(f, 1):
            l = l.strip()
            if not l:
                continue
            try:
                out.append(json.loads(l))
            except json.JSONDecodeError as e:
                sys.exit(f"{chemin}:{i} : JSON invalide ({e})")
    return out


def certifications(lignes):
    """Les lignes `certification` et `requete`, regroupées par requête (seq) ; contrôles de cohérence du crochet."""
    cert = [l for l in lignes if l["type"] == "certification"]
    req = {l["seq"]: l for l in lignes if l["type"] == "requete"}
    alertes = [l for l in lignes if l["type"] in ("alerte", "analyse")]
    for c in cert:
        if c["seq"] not in req:
            sys.exit(f"certification sans ligne requete (seq {c['seq']})")
    return cert, req, alertes


def resume_cert(cert, req, alertes, comptes):
    par_requete = collections.defaultdict(list)
    for c in cert:
        par_requete[c["seq"]].append(c)
    n_cert2 = len(cert)
    n_req_cert2 = len(par_requete)
    inc = [c for c in cert if c["incomplet"]]
    hc_vide = sum(1 for c in cert if c["hc_vide"])
    ze = collections.Counter(c["zero_existe"] for c in cert)
    cls = collections.Counter(c["classe_rendue"] for c in cert)
    couplables = sum(c["candidats_nom_avec_individus"] for c in cert)
    att_diff = sum(1 for c in cert if c["combinaisons_atteignables"] != c["produit_des_candidats"])
    inc6_rej = sum(c["combinaisons_atteignables"] - c["combinaisons_admissibles_inc6"] for c in cert)
    # une requête dont TOUTES les certifications sont sous hypothèses et dont au moins une est incomplète changerait de statut (etablie_sous_hypotheses -> etablie)
    chg = [s for s, cs in par_requete.items()
           if all(c["classe_rendue"] == "sous" for c in cs) and any(c["incomplet"] for c in cs)]
    return {
        "requetes": comptes.get("requetes", 0),
        "requetes_a_au_moins_un_atome_nom": comptes.get("requetes_a_nom", 0),
        "requetes_a_au_moins_deux_atomes_nom": comptes.get("requetes_a_deux_noms", 0),
        "certifications_a_au_moins_un_nom": comptes.get("certifications_a_nom", 0),
        "certifications_a_au_moins_deux_noms": n_cert2,
        "requetes_avec_au_moins_une_certification_a_deux_noms": n_req_cert2,
        "classe_rendue_des_certifications_a_deux_noms": dict(cls),
        "statut_rendu_des_requetes_a_deux_noms_certifiees": dict(collections.Counter(req[s]["statut"] for s in par_requete)),
        "hc_vide": hc_vide,
        "hc_non_vide_donc_aucune_combinaison_sans_hypothese_possible": n_cert2 - hc_vide,
        "recherche_exhaustive_combinaison_sans_hypothese": dict(ze),
        "incompletudes": len(inc),
        "requetes_dont_le_statut_changerait_avec_le_critere_A": len(chg),
        "candidats_de_nom_reliés_a_des_individus_de_K": couplables,
        "certifications_dont_des_combinaisons_sont_ecartees_par_INC1_a_INC5": att_diff,
        "combinaisons_atteignables_rejetees_par_INC6_au_total": inc6_rej,
        "alertes_du_crochet": len(alertes),
        "analyses_interrompues": comptes.get("analyse_interrompue", 0),
        "controle_premiere_combinaison_differente": comptes.get("controle_premiere_combinaison_different", 0),
        "wilson95_incompletudes_sur_certifications_a_deux_noms": wilson(len(inc), n_cert2),
        "wilson95_incompletudes_sur_requetes_certifiees_a_deux_noms": wilson(len(chg), n_req_cert2),
    }


def mode_dev(sans, avec, jsonl, comptes_f, sortie):
    b0 = json.load(open(sans, encoding="utf-8"))
    b1 = json.load(open(avec, encoding="utf-8"))
    cle = lambda t: (t["id"], str(t["n"]), t["langue"])
    d0 = {cle(t): t["noyau"] for t in b0["textes"]}
    d1 = {cle(t): t["noyau"] for t in b1["textes"]}
    if d0.keys() != d1.keys():
        sys.exit("les deux mesures n'ont pas les mêmes textes")
    diffs = [list(k) for k in d0 if d0[k] != d1[k]]
    statuts = collections.Counter((t["langue"], t["noyau"]["statut"]) for t in b0["textes"])
    lignes = lire_jsonl(jsonl)
    appels = [l for l in lignes if l["type"] == "appel"]
    comptes = json.load(open(comptes_f, encoding="utf-8"))
    if len(appels) != comptes["requetes"]:
        sys.exit(f"{len(appels)} lignes d'appel contre {comptes['requetes']} requêtes comptées")
    cert, req, alertes = certifications(lignes)
    r = resume_cert(cert, req, alertes, comptes)
    cas = {t["id"] for t in b0["textes"]}
    ids_nom2 = sorted({l["id"] for l in req.values() if l["noms"] >= 2})
    ids_nom1 = sorted({l["id"] for l in req.values() if l["noms"] >= 1})
    n_paires_ehs = sum(1 for t in b0["textes"] if t["noyau"]["statut"] == "etablie_sous_hypotheses")
    n_paires_etablie = sum(1 for t in b0["textes"] if t["noyau"]["statut"] == "etablie")
    exemples = []
    for c in cert:
        rq = req[c["seq"]]
        exemples.append({"id": c["id"], "langue_texte": c["langue_texte"], "statut": rq["statut"], "classe": c["classe_rendue"],
                         "atomes_nom": c["atomes_nom"], "hc_vide": c["hc_vide"], "zero_existe": c["zero_existe"],
                         "candidats_par_atome_nom": [(d["atome"], d["candidats"], d["candidats_avec_individus"], d["liens"]) for d in c["detail_atomes"]],
                         "combinaisons_atteignables": c["combinaisons_atteignables"], "produit_des_candidats": c["produit_des_candidats"],
                         "hypotheses_de_la_premiere_combinaison": len(c["premiere_combinaison_hypotheses"])})
    sortie_d = {
        "bancs": {"cas": len(cas), "textes": len(b0["textes"]), "par_langue": dict(collections.Counter(t["langue"] for t in b0["textes"]))},
        "statuts_sans_crochet": {f"{l}:{s}": n for (l, s), n in sorted(statuts.items())},
        "non_perturbation": {"textes_comparés": len(d0), "differences_de_noyau_avec_et_sans_crochet": len(diffs), "differences": diffs[:20]},
        "couverture": {"paires_etablie": n_paires_etablie, "paires_etablie_sous_hypotheses": n_paires_ehs,
                       "paires_changeant_de_statut_avec_le_critere_A": r["requetes_dont_le_statut_changerait_avec_le_critere_A"]},
        "cas_dont_la_requete_a_au_moins_un_nom": len(ids_nom1), "cas_dont_la_requete_a_au_moins_deux_noms": len(ids_nom2),
        "cas_a_au_moins_deux_noms": ids_nom2,
        **r, "exemples_certifications_a_deux_noms": exemples,
    }
    json.dump(sortie_d, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps({k: v for k, v in sortie_d.items() if k not in ("cas_a_au_moins_deux_noms", "exemples_certifications_a_deux_noms")}, ensure_ascii=False, indent=1))


def mode_codage(avec, jsonl, comptes_f, sans, sortie):
    a = json.load(open(avec, encoding="utf-8"))
    lignes = lire_jsonl(jsonl)
    comptes = json.load(open(comptes_f, encoding="utf-8"))
    cert, req, alertes = certifications(lignes)
    r = resume_cert(cert, req, alertes, comptes)

    def tot(fiches):
        c = collections.Counter()
        interrompus = 0
        n = 0
        for fi in fiches:
            for g, v in fi.items():
                if not isinstance(v, dict) or "statut" not in v:
                    continue
                n += 1
                if v["statut"] in ("erreur", "interrompu"):
                    interrompus += 1
                    continue
                for k, x in v["comptes"].items():
                    c[k] += x
        return {"textes": n, "interrompus_ou_erreurs": interrompus, "codes_par_statut": dict(c)}
    out = {"codage_avec_crochet": tot(a)}
    if sans:
        b = json.load(open(sans, encoding="utf-8"))
        ta, tb = tot(a), tot(b)
        out["codage_sans_crochet"] = tb
        out["non_perturbation_comptes_identiques"] = ta == tb
        # comparaison fiche par fiche, texte par texte
        diff = []
        fb = {fi["k"]: fi for fi in b}
        for fi in a:
            for g, v in fi.items():
                if isinstance(v, dict) and "statut" in v:
                    w = fb[fi["k"]].get(g)
                    ka = v.get("comptes") if v.get("statut") not in ("erreur", "interrompu") else v.get("statut")
                    kb = w.get("comptes") if w and w.get("statut") not in ("erreur", "interrompu") else (w or {}).get("statut")
                    if ka != kb:
                        diff.append([fi["k"], g])
        out["textes_dont_les_comptes_different"] = diff
    out.update(r)
    json.dump(out, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps(out, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "dev" and len(sys.argv) == 7:
        mode_dev(*sys.argv[2:7])
    elif len(sys.argv) >= 2 and sys.argv[1] == "codage" and len(sys.argv) in (6, 7):
        if len(sys.argv) == 6:
            mode_codage(sys.argv[2], sys.argv[3], sys.argv[4], None, sys.argv[5])
        else:
            mode_codage(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6])
    else:
        sys.exit(__doc__)
