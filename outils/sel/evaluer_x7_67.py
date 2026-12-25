#!/usr/bin/env python3
"""Évaluateur des mesures X7.6 (cohérence), X7.7 (préférences de sélection) et « rôles et structure argumentative ».

Spécification : docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.5, § 2.6, § 4.4 à § 4.7, § 5.3 ; définitions et préinscription :
docs/mesures/SEL_X7_6_X7_7.md.

Langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : Python, pour la même raison que evaluer_x7_34.py (indépendance de
l'évaluateur vis-à-vis du moteur et des politiques qu'il évalue) : la référence, les métriques, le bootstrap et les tests
sont ceux de X7.3 et X7.4, importés sans changement ; seules la liste des politiques, les strates, l'identité de sens
(X7.6 i) et les personnifications (X7.7) sont ajoutées. Il ne lit que des TSV.

Sous-commandes :
  mesurer   -> resultats.json, RESULTATS.md, identite_paires.tsv
  nr        -> nr_resultats.json, NR.md (personnifications des cas de développement nr-016 à nr-021)
"""

import argparse
import json
import sys
from collections import OrderedDict
from itertools import combinations
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import evaluer_x7_34 as ev                                              # noqa: E402
from evaluer_x7_1 import Erreur, ecrire_sommes, ecrire_texte, ecrire_tsv, empreinte, lire_tsv  # noqa: E402

POLITIQUES_COHERENCE = ("lesk", "lesk_puis_b2", "b2_puis_lesk", "coh_lpb", "coh_puis_lpb", "lpb_puis_coh", "coh_bpl",
                        "coh_puis_bpl", "bpl_puis_coh")
POLITIQUES_AUTRES = ("b2", "b3", "selection", "selection_puis_b2", "b2_puis_selection", "roles", "roles_puis_b2",
                     "b2_puis_roles")
PRINCIPALES = (("x7_6", "coh_puis_lpb"), ("x7_7", "selection_puis_b2"), ("roles", "roles_puis_b2"))
# seconde passe contre sa première passe (critère d'abandon de X7.6)
PREMIERE_PASSE = OrderedDict([("coh_puis_lpb", "lesk_puis_b2"), ("lpb_puis_coh", "lesk_puis_b2"),
                              ("coh_puis_bpl", "b2_puis_lesk"), ("bpl_puis_coh", "b2_puis_lesk")])
SEUIL_IDENTITE = 0.85
SEUIL_PASSE = 0.02
SEUIL_COUVERTURE = 0.10
COLONNES_INFOS = ("occurrence", "langue", "nb_candidats", "aligne", "cat", "avec_frere", "nb_freres",
                  "selection_concernee", "selection_departage", "roles_concernee", "roles_departage")
LANGUES = ev.LANGUES


def configurer(politiques):
    """Les modules de X7.3 / X7.4 lisent la liste de leurs politiques dans leurs variables globales : on la fixe ici."""
    ev.POLITIQUES = tuple(politiques)
    ev.AFFICHEES = ("B0",) + tuple(politiques)


# --------------------------------------------------------------------------- identité de sens (X7.6, i)

def identite_paires(reference, occ_cle, mots_de):
    """Les paires d'occurrences annotées d'un même (texte, langue, catégorie, lemme), aucune X.

    mots_de : {occurrence: (langue, cat, lemme)} ; les sens sont identifiés par leur nœud K (identifiants identiques
    d'une occurrence à l'autre), ce que mots_de porte aussi sous la forme {occurrence: {sens: noeud}}."""
    groupes = OrderedDict()
    for o, ref in reference.items():
        if ref["x"]:
            continue
        groupes.setdefault((occ_cle[o]["texte"],) + mots_de[o][0], []).append(o)
    paires = []
    for cle, occurrences in groupes.items():
        for a, b in combinations(occurrences, 2):
            paires.append({"texte": cle[0], "langue": cle[1], "cat": cle[2], "lemme": cle[3], "a": a, "b": b})
    return paires


def ensembles(reference, mots_de, o, admis):
    """Les nœuds des sens de o admis par les deux annotateurs (admis : ensemble d'étiquettes)."""
    noeuds = mots_de[o][1]
    return {noeuds[s] for s, (a, b) in reference[o]["sens"].items() if a in admis and b in admis}


def mesurer_identite(paires, reference, mots_de):
    lignes = []
    for p in paires:
        sa, sb = ensembles(reference, mots_de, p["a"], {"A"}), ensembles(reference, mots_de, p["b"], {"A"})
        ia, ib = ensembles(reference, mots_de, p["a"], {"A", "P"}), ensembles(reference, mots_de, p["b"], {"A", "P"})
        ligne = dict(p)
        ligne["strict_coupe"] = None if not (sa and sb) else float(bool(sa & sb))
        ligne["strict_egal"] = None if not (sa and sb) else float(sa == sb)
        ligne["indulgent_coupe"] = None if not (ia and ib) else float(bool(ia & ib))
        lignes.append(ligne)
    return lignes


def resumer_identite(lignes):
    res = OrderedDict()
    for portee in LANGUES + ("ensemble",):
        dedans = [l for l in lignes if portee == "ensemble" or l["langue"] == portee]
        res[portee] = OrderedDict()
        for mesure in ("strict_coupe", "strict_egal", "indulgent_coupe"):
            if not dedans:
                res[portee][mesure] = {"valeur": None, "ic95": None, "n": 0, "paires": 0, "textes": 0}
                continue
            vals = {i: {"p": {mesure: l[mesure]}} for i, l in enumerate(dedans)}
            g = ev.Groupe(range(len(dedans)), vals, {i: l["texte"] for i, l in enumerate(dedans)},
                          {i: 1.0 for i in range(len(dedans))})
            m = g.estimer(g.colonne("p", mesure), "sans_poids")
            m["paires"], m["textes"] = len(dedans), g.n_textes
            res[portee][mesure] = m
    return res


# --------------------------------------------------------------------------- lecture

def lire_noeuds(chemin):
    """{occurrence: ((langue, cat, lemme), {sens_fiche: noeud_k})}."""
    res = {}
    for l in lire_tsv(chemin, ("occurrence", "sens_fiche", "langue", "cat", "lemme", "noeud_k")):
        cle = (l["langue"], l["cat"], l["lemme"])
        entree = res.setdefault(l["occurrence"], (cle, {}))
        if entree[0] != cle:
            raise Erreur(f"{chemin} : deux lemmes pour {l['occurrence']}")
        if l["sens_fiche"] in entree[1]:
            raise Erreur(f"{chemin} : sens en double {l['sens_fiche']}")
        entree[1][l["sens_fiche"]] = l["noeud_k"]
    return res


def lire_infos(chemin):
    infos = {l["occurrence"]: l for l in lire_tsv(chemin, COLONNES_INFOS)}
    if not infos:
        raise Erreur(f"{chemin} : vide")
    return infos


def controler_reproduction(classements_path, ancien_path):
    """B2 et Lesk recalculés ici doivent être ceux de X7.3 / X7.4, groupe pour groupe."""
    def lire(chemin, politiques):
        res = {}
        for l in lire_tsv(chemin, ("occurrence", "sens", "politique", "groupe")):
            if l["politique"] in politiques:
                res[(l["occurrence"], l["sens"], l["politique"])] = l["groupe"]
        return res
    communes = {"b2", "b3", "lesk", "lesk_puis_b2", "b2_puis_lesk"}
    ancien, nouveau = lire(ancien_path, communes), lire(classements_path, communes)
    if not ancien:
        raise Erreur(f"{ancien_path} : aucune politique commune")
    if ancien != nouveau:
        diff = sorted(k for k in set(ancien) | set(nouveau) if ancien.get(k) != nouveau.get(k))
        raise Erreur(f"B2 ou Lesk diffèrent de X7.3 / X7.4 : {len(diff)} couples, dont {diff[:5]}")
    return len(ancien)


# --------------------------------------------------------------------------- tests et verdicts

def tests_mcnemar(vals, reference):
    tests, ps = OrderedDict(), OrderedDict()
    for famille, politique in PRINCIPALES:
        for langue in LANGUES:
            occ = [o for o in vals if reference[o]["langue"] == langue and vals[o]["b2"]["a_strict_noeud"] is not None]
            b = sum(1 for o in occ if vals[o][politique]["a_strict_noeud"] == 1 and vals[o]["b2"]["a_strict_noeud"] == 0)
            c = sum(1 for o in occ if vals[o][politique]["a_strict_noeud"] == 0 and vals[o]["b2"]["a_strict_noeud"] == 1)
            nom = f"{famille}_{langue}"
            ps[nom] = ev.mcnemar_exact(b, c)
            tests[nom] = {"politique": politique, "occurrences": len(occ), "gagnees": b, "perdues": c, "p": ps[nom]}
    for nom, p in ev.holm(ps).items():
        tests[nom]["p_holm"] = p
    return tests


def succes_abandon(d):
    return {"succes_4_7": d["ic95"][0] > 0 and d["valeur"] >= 0.05, "abandon_4_7": d["ic95"][1] < 0.03}


def verdicts(mesures, contre_passe, identite, couverture):
    res = OrderedDict()
    res["x7_6"] = OrderedDict()
    for langue in LANGUES:
        taux = identite[langue]["strict_coupe"]["valeur"]
        passe = OrderedDict((lecture, contre_passe[langue]["coh_puis_lpb"]["sans_poids"][lecture])
                            for lecture in ("a_strict", "a_indulgent"))
        res["x7_6"][langue] = {
            "identite": taux,
            "identite_sous_le_seuil": None if taux is None else taux < SEUIL_IDENTITE,
            "delta_seconde_passe": passe,
            "abandon_seconde_passe": {l: passe[l]["valeur"] < SEUIL_PASSE for l in passe},
        }
    for famille, politique in PRINCIPALES:
        cle = {"x7_6": "x7_6_contre_b2", "x7_7": "x7_7", "roles": "roles"}[famille]
        res[cle] = OrderedDict()
        for langue in LANGUES:
            r = OrderedDict()
            for lecture in ("a_strict", "a_indulgent"):
                d = mesures[langue]["ensemble"]["ensemble"]["ecarts_b2"][politique]["sans_poids"][lecture]
                r[lecture] = {"delta": d, **succes_abandon(d)}
            if famille == "x7_7":
                r["couverture"] = couverture[langue]["selection_concernee"]
                r["arret_couverture"] = couverture[langue]["selection_concernee"]["part"] < SEUIL_COUVERTURE
            res[cle][langue] = r
    return res


# --------------------------------------------------------------------------- commande mesurer

def cmd_mesurer(args):
    politiques = POLITIQUES_AUTRES + POLITIQUES_COHERENCE
    configurer(politiques)
    reference, comptes, fichiers = ev.construire_reference(args.annotations, args.arbitrage)
    reproduits = controler_reproduction(args.classements, args.classements_x7_34)
    classements = ev.lire_classements(args.classements, reference)
    occ_cle = {l["occurrence"]: l for l in lire_tsv(args.occurrences, ("occurrence", "texte", "langue", "cat", "classe",
                                                                        "genre_groupe", "source", "poids"))}
    infos = lire_infos(args.infos)
    mots_de = lire_noeuds(args.noeuds)
    if not (set(occ_cle) == set(reference) == set(infos) == set(mots_de)):
        raise Erreur("occurrences différentes entre la clé, les informations de classement, les nœuds et la référence")
    for o, ref in reference.items():
        if occ_cle[o]["langue"] != ref["langue"] or infos[o]["langue"] != ref["langue"]:
            raise Erreur(f"langue incohérente pour {o}")
        if int(infos[o]["nb_candidats"]) != len(ref["sens"]) or set(mots_de[o][1]) != set(ref["sens"]):
            raise Erreur(f"candidats incohérents pour {o}")

    vals = ev.valeurs(reference, classements)
    texte_de = {o: occ_cle[o]["texte"] for o in vals}
    poids_de = {o: float(occ_cle[o]["poids"]) for o in vals}
    dimensions = OrderedDict([
        ("ensemble", lambda o: "ensemble"), ("categorie", lambda o: occ_cle[o]["cat"]),
        ("classe", lambda o: occ_cle[o]["classe"]), ("genre", lambda o: occ_cle[o]["genre_groupe"]),
        ("source", lambda o: occ_cle[o]["source"]), ("avec_frere", lambda o: infos[o]["avec_frere"]),
        ("selection_concernee", lambda o: infos[o]["selection_concernee"]),
        ("selection_departage", lambda o: infos[o]["selection_departage"]),
        ("roles_concernee", lambda o: infos[o]["roles_concernee"]),
        ("roles_departage", lambda o: infos[o]["roles_departage"]),
    ])
    mesures, contre_passe = OrderedDict(), OrderedDict()
    for langue in LANGUES:
        de_langue = [o for o in vals if reference[o]["langue"] == langue]
        mesures[langue] = OrderedDict()
        for dim, f in dimensions.items():
            mesures[langue][dim] = OrderedDict()
            for valeur in sorted({f(o) for o in de_langue}):
                g = ev.Groupe([o for o in de_langue if f(o) == valeur], vals, texte_de, poids_de)
                mesures[langue][dim][valeur] = ev.mesurer_groupe(g)
        contre_passe[langue] = OrderedDict()
        portees = {"tout": de_langue, "avec_frere": [o for o in de_langue if infos[o]["avec_frere"] == "oui"]}
        for politique, base in PREMIERE_PASSE.items():
            for portee, occ in portees.items():
                if not occ:
                    continue
                g = ev.Groupe(occ, vals, texte_de, poids_de)
                cle = politique if portee == "tout" else f"{politique}__avec_frere"
                contre_passe[langue][cle] = {
                    pond: {m: g.estimer(g.colonne(politique, m) - g.colonne(base, m), pond)
                           for m in ("a_strict", "a_indulgent", "n", "ndcg3", "a_strict_noeud")}
                    for pond in ("sans_poids", "avec_poids")}

    # couverture : sur les 400 occurrences de chaque langue, X comprises (préinscription)
    couverture = OrderedDict()
    for langue in LANGUES:
        occ = [o for o in reference if reference[o]["langue"] == langue]
        c = OrderedDict(occurrences=len(occ), exclues_x=sum(1 for o in occ if reference[o]["x"]),
                        noms=sum(1 for o in occ if infos[o]["cat"] == "n"))
        for nom, col in (("alignees", "aligne"), ("avec_frere", "avec_frere"),
                         ("selection_concernee", "selection_concernee"), ("selection_departage", "selection_departage"),
                         ("roles_concernee", "roles_concernee"), ("roles_departage", "roles_departage")):
            n = sum(1 for o in occ if infos[o][col] == "oui")
            c[nom] = {"n": n, "part": n / len(occ)}
        couverture[langue] = c

    paires = identite_paires(reference, occ_cle, mots_de)
    lignes_identite = mesurer_identite(paires, reference, mots_de)
    identite = resumer_identite(lignes_identite)

    tetes = OrderedDict()
    for langue in LANGUES:
        occ = [o for o in vals if reference[o]["langue"] == langue]
        tetes[langue] = OrderedDict()
        for p in politiques:
            tetes[langue][p] = {"tete_differente_de_b2": sum(1 for o in occ if set(classements[o][p][0]) != set(classements[o]["b2"][0])),
                                "occurrences": len(occ)}

    entrees = [args.classements, args.classements_x7_34, args.infos, args.occurrences, args.noeuds] + [str(f) for f in fichiers]
    resultats = OrderedDict([
        ("specification", "docs/mesures/SEL_X7_6_X7_7.md"),
        ("bootstrap", {"graine": ev.GRAINE, "tirages": ev.TIRAGES, "unite": "texte", "percentiles": [2.5, 97.5]}),
        ("reference", comptes), ("reproduction_x7_34", {"couples": reproduits}), ("couverture", couverture),
        ("identite", identite), ("verdicts", verdicts(mesures, contre_passe, identite, couverture)),
        ("tests", tests_mcnemar(vals, reference)), ("tetes", tetes), ("contre_premiere_passe", contre_passe),
        ("mesures", mesures), ("entrees_sha256", {str(e): empreinte(e) for e in entrees}),
    ])
    sortie = Path(args.sortie)
    colonnes = ("texte", "langue", "cat", "lemme", "a", "b", "strict_coupe", "strict_egal", "indulgent_coupe")
    ecrire_tsv(sortie / "identite_paires.tsv", colonnes,
               [{c: ("sans_objet" if l[c] is None else l[c]) for c in colonnes} for l in lignes_identite])
    ecrire_texte(sortie / "resultats.json", json.dumps(resultats, ensure_ascii=False, indent=1) + "\n")
    ecrire_texte(sortie / "RESULTATS.md", rediger(resultats))
    ecrire_sommes(sortie, ("RESULTATS.md", "identite_paires.tsv", "resultats.json"))
    print(f"écrit : {sortie}")


def rediger(r):
    pct = ev.pct
    L = ["# X7.6, X7.7 et rôles : résultats détaillés", "",
         "Données de développement, jugements de modèle. Valeurs en pourcentage (points pour les écarts), avec l'intervalle "
         "à 95 % (bootstrap par texte). « avec poids » : N_h/n_h.", "",
         f"Référence : {json.dumps(r['reference'], ensure_ascii=False)}", ""]
    for langue, c in r["couverture"].items():
        L.append(f"- {langue} : {json.dumps(c, ensure_ascii=False)}")
    L += ["", "## Identité de sens entre occurrences d'un même lemme (X7.6, i)", "",
          "| portée | paires | textes | A qui se coupent | A égaux | A ou P qui se coupent |", "|---|---|---|---|---|---|"]
    for portee, m in r["identite"].items():
        L.append(f"| {portee} | {m['strict_coupe']['paires']} | {m['strict_coupe']['textes']} | "
                 f"{pct(m['strict_coupe'])} (n = {m['strict_coupe']['n']}) | {pct(m['strict_egal'])} | "
                 f"{pct(m['indulgent_coupe'])} (n = {m['indulgent_coupe']['n']}) |")
    L += ["", "## Tests préinscrits (McNemar exact, A@1 strict départagé par le nœud, Holm)", "",
          "| comparaison | occurrences | gagnées | perdues | p | p (Holm) |", "|---|---|---|---|---|---|"]
    for nom, t in r["tests"].items():
        L.append(f"| {nom} ({t['politique']}) | {t['occurrences']} | {t['gagnees']} | {t['perdues']} | "
                 f"{t['p']:.3g} | {t['p_holm']:.3g} |")
    L += ["", "## Seconde passe contre sa première passe", "",
          "| langue | politique | pondération | ΔA@1 strict | ΔA@1 indulgent | ΔN@1 | ΔNDCG@3 |", "|---|---|---|---|---|---|---|"]
    for langue, politiques in r["contre_premiere_passe"].items():
        for p, v in politiques.items():
            for pond in ("sans_poids", "avec_poids"):
                L.append(f"| {langue} | {p} | {pond.replace('_', ' ')} | " + " | ".join(
                    pct(v[pond][m], True) for m in ("a_strict", "a_indulgent", "n", "ndcg3")) + " |")
    colonnes = (("a_strict", "A@1 strict"), ("a_indulgent", "A@1 indulgent"), ("n", "N@1"), ("n_au_moins_un", "N@1 (≥ 1)"),
                ("ndcg3", "NDCG@3"), ("rappel_a2", "rappel A@2"), ("abstention", "abstention"),
                ("a_strict_selectif", "A@1 sélectif"))
    for langue, dims in r["mesures"].items():
        for dim, groupes in dims.items():
            for valeur, g in groupes.items():
                L += ["", f"## {langue}, {dim} = {valeur} ({g['occurrences']} occurrences, {g['textes']} textes)", ""]
                for pond in ("sans_poids", "avec_poids"):
                    if pond == "avec_poids" and dim != "ensemble":
                        continue
                    L += [f"### {pond.replace('_', ' ')}", "",
                          "| politique | " + " | ".join(n for _, n in colonnes) + " |",
                          "|---" * (len(colonnes) + 1) + "|"]
                    for p, v in g["politiques"].items():
                        L.append("| " + " | ".join([p] + [pct(v[pond][m]) for m, _ in colonnes]) + " |")
                    L += ["", "Écarts à B2 :", "",
                          "| politique | ΔA@1 strict | ΔA@1 indulgent | ΔN@1 | ΔNDCG@3 | ΔA@1 strict (nœud) |",
                          "|---|---|---|---|---|---|"]
                    for p, v in g["ecarts_b2"].items():
                        L.append("| " + " | ".join([p] + [pct(v[pond][m], True) for m in
                                                          ("a_strict", "a_indulgent", "n", "ndcg3", "a_strict_noeud")]) + " |")
                    L.append("")
    L += ["## Têtes de classement différentes de celle de B2", "", "| langue | politique | têtes différentes |", "|---|---|---|"]
    for langue, politiques in r["tetes"].items():
        for p, t in politiques.items():
            L.append(f"| {langue} | {p} | {t['tete_differente_de_b2']} / {t['occurrences']} |")
    return "\n".join(L) + "\n"


# --------------------------------------------------------------------------- personnifications (nr)

MOTS_PERSONNIFICATION = ("justice", "fortitude", "force", "prudence", "charity", "charité", "truth", "vérité", "hope",
                         "espérance")
PIVOTS = ("nr-019", "nr-020", "nr-021")
PERSONNE = "00007846"


def lire_noms_wordnet(dossier):
    """{offset: [offsets des hyperonymes @ et @i]} des noms de WordNet 3.0."""
    hyper = {}
    with open(Path(dossier) / "data.noun", encoding="latin-1") as f:
        for ligne in f:
            if ligne.startswith("  "):
                continue
            champs = ligne.split("|")[0].split()
            nw = int(champs[3], 16)
            reste = champs[4 + 2 * nw:]
            parents = [reste[i + 1] for i in range(1, 4 * int(reste[0]), 4) if reste[i] in ("@", "@i")]
            hyper[champs[0]] = parents
    if PERSONNE not in hyper:
        raise Erreur("data.noun : person.n.01 absent")
    return hyper


def est_personne(identifiant, hyper):
    if not (identifiant.startswith("wn30:") and identifiant.endswith("-n")):
        return False
    vus, pile = set(), [identifiant[5:-2]]
    while pile:
        x = pile.pop()
        if x == PERSONNE:
            return True
        if x not in vus:
            vus.add(x)
            pile.extend(hyper[x])
    return False


def lire_cles_de_sens(dossier):
    res = {}
    with open(Path(dossier) / "index.sense", encoding="latin-1") as f:
        for ligne in f:
            cle, offset = ligne.split()[:2]
            res[cle] = offset
    return res


def cmd_nr(args):
    cas = {c["id"]: c for c in json.loads(Path(args.cas).read_text(encoding="utf-8"))}
    hyper = lire_noms_wordnet(args.wordnet)
    cles = lire_cles_de_sens(args.wordnet)
    identifiants, lemmes, textes = {}, {}, {}
    for l in lire_tsv(args.noeuds, ("occurrence", "sens_fiche", "lemme", "identifiant")):
        identifiants.setdefault(l["occurrence"], {})[l["sens_fiche"]] = l["identifiant"]
        lemmes[l["occurrence"]] = l["lemme"]
    for l in lire_tsv(args.occurrences, ("occurrence", "texte")):
        textes[l["occurrence"]] = l["texte"]
    infos = lire_infos(args.infos)
    tetes = {}
    for l in lire_tsv(args.classements, ("occurrence", "sens", "politique", "groupe")):
        if l["groupe"] == "1":
            tetes.setdefault((l["occurrence"], l["politique"]), []).append(l["sens"])
    if not (set(identifiants) == set(textes) == set(infos)):
        raise Erreur("occurrences différentes entre les nœuds, les occurrences et les informations")

    lignes = []
    for o in sorted(identifiants):
        cas_id = textes[o].split("#")[0]
        mot = lemmes[o].lower()
        ligne = OrderedDict(occurrence=o, texte=textes[o], lemme=mot, concernee=infos[o]["selection_concernee"],
                            departage=infos[o]["selection_departage"],
                            personnification="oui" if mot in MOTS_PERSONNIFICATION else "non")
        pivot = None
        if cas_id in PIVOTS and mot in (cas[cas_id]["pivot"]["lemme"], "force" if cas_id == "nr-019" else None,
                                        "charité" if cas_id == "nr-021" else None):
            offset = cles.get(cas[cas_id]["pivot"]["cle_de_sens"])
            if offset is None:
                raise Erreur(f"clé de sens absente de WordNet : {cas[cas_id]['pivot']['cle_de_sens']}")
            pivot = f"wn30:{offset}-n"
        for p in ("b2", "selection_puis_b2", "roles_puis_b2"):
            tete = tetes[(o, p)]
            ids = [identifiants[o][s] for s in tete]
            ligne[p] = " ".join(sorted(ids))
            ligne[p + "_personne"] = sum(est_personne(i, hyper) for i in ids) / len(ids)
            ligne[p + "_pivot"] = None if pivot is None else sum(i == pivot for i in ids) / len(ids)
        for p in ("selection_puis_b2", "roles_puis_b2"):
            ligne[p + "_change"] = "oui" if ligne[p] != ligne["b2"] else "non"
        lignes.append(ligne)

    def resumer(sel):
        res = OrderedDict(occurrences=len(sel), textes=len({x["texte"] for x in sel}))
        res["selection_concernees"] = sum(x["concernee"] == "oui" for x in sel)
        for p in ("selection_puis_b2", "roles_puis_b2"):
            res[p + "_tetes_changees"] = sum(x[p + "_change"] == "oui" for x in sel)
        for p in ("b2", "selection_puis_b2", "roles_puis_b2"):
            res[p + "_tete_de_personne"] = sum(x[p + "_personne"] for x in sel)
            avec = [x[p + "_pivot"] for x in sel if x[p + "_pivot"] is not None]
            res[p + "_pivot"] = {"n": len(avec), "somme": sum(avec)}
        return res

    personnif = [x for x in lignes if x["personnification"] == "oui"]
    if not personnif:
        raise Erreur("aucun mot de personnification dans les cas")
    resume = OrderedDict(tous_les_noms=resumer(lignes), mots_de_personnification=resumer(personnif))
    piv = resume["mots_de_personnification"]
    baisse = piv["selection_puis_b2_pivot"]["somme"] < piv["b2_pivot"]["somme"]
    resume["pivot_x7_7_en_baisse"] = baisse
    sortie = Path(args.sortie)
    colonnes = list(lignes[0])
    ecrire_tsv(sortie / "nr_occurrences.tsv", colonnes,
               [{c: ("sans_objet" if x[c] is None else x[c]) for c in colonnes} for x in lignes])
    ecrire_texte(sortie / "nr_resultats.json", json.dumps(resume, ensure_ascii=False, indent=1) + "\n")
    ecrire_sommes(sortie, ("nr_occurrences.tsv", "nr_resultats.json"))
    print(json.dumps(resume, ensure_ascii=False))


def analyser(argv):
    a = argparse.ArgumentParser(description="Évaluateur X7.6, X7.7 et rôles (indépendant du moteur).")
    sous = a.add_subparsers(dest="commande", required=True)
    p = sous.add_parser("mesurer")
    for nom in ("annotations", "arbitrage", "classements", "classements-x7-34", "infos", "occurrences", "noeuds", "sortie"):
        p.add_argument("--" + nom, required=True)
    p.set_defaults(f=cmd_mesurer)
    p = sous.add_parser("nr")
    for nom in ("cas", "wordnet", "classements", "infos", "occurrences", "noeuds", "sortie"):
        p.add_argument("--" + nom, required=True)
    p.set_defaults(f=cmd_nr)
    return a.parse_args(argv)


def main(argv=None):
    args = analyser(sys.argv[1:] if argv is None else argv)
    args.f(args)


if __name__ == "__main__":
    main()
