#!/usr/bin/env python3
"""Évaluateur des mesures X7.3 (domaines) et X7.4 (Lesk étendu) sur un jeu au format SEL.

Spécification : docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 4.4 à § 4.7 ; protocole SEL 0.2, § 7 et § 10 ; définitions et
préinscription : docs/mesures/SEL_X7_3_X7_4.md.

Langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : Python, justifié par l'indépendance de l'évaluateur vis-à-vis du moteur et
des politiques qu'il évalue (étude, § 2.8). Il ne lit que des TSV et ne charge aucun code Prolog. numpy sert au
rééchantillonnage. evaluer_x7_1.py ne convient pas (deux annotateurs et lots d'un autre format, politiques figées, ni
NDCG, ni poids, ni ex æquo quelconques) : on n'en reprend que la lecture stricte des TSV.

Toute situation non prévue est une erreur, jamais un repli.

Sous-commandes :
  mesurer          -> resultats.json, RESULTATS.md, reference.tsv
  feuilles-r-gloses  feuilles aveugles du sous-échantillon, gloses et définitions masquées (pour une annotation future)
"""

import argparse
import hashlib
import json
import math
import sys
from collections import OrderedDict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from evaluer_x7_1 import Erreur, ecrire_sommes, ecrire_texte, ecrire_tsv, empreinte, lire_tsv  # noqa: E402

GRAINE = 20261219          # préinscription
TIRAGES = 10000
PART_R_GLOSES = 20         # % des occurrences de chaque langue
SEUIL_X7_4 = 0.03
LANGUES = ("fr", "en")
ETIQUETTES = ("A", "P", "N", "I")
ETIQUETTES_M = ("oui", "non", "X")
POLITIQUES = ("b2", "b3", "lesk", "lesk_puis_b2", "b2_puis_lesk", "domaines", "domaines_puis_b2", "b2_puis_domaines",
              "lesk_sans_propre", "lesk_sans_propre_puis_b2")
AFFICHEES = ("B0",) + POLITIQUES
PRINCIPALES = (("x7_4", "lesk_puis_b2", "ensemble"), ("x7_3", "domaines_puis_b2", "domaines_differents"))
COLONNES_ANNOTATION = ("occurrence", "sens", "etiquette_A_P_N_I")
# métriques : (nom, dénominateur). adm : au moins un sens A strict ; adm_p : au moins un sens A ou P des deux ; tout : hors X
METRIQUES = (
    ("a_strict", "adm"), ("a_indulgent", "adm_p"), ("a_strict_tout", "tout"), ("a_indulgent_tout", "tout"),
    ("n", "tout"), ("n_au_moins_un", "tout"), ("i", "tout"), ("ndcg3", "adm_p"),
    ("rappel_a1", "adm"), ("rappel_a2", "adm"), ("rappel_a3", "adm"),
    ("a_strict_noeud", "adm"), ("a_indulgent_noeud", "adm_p"), ("n_noeud", "tout"),
    ("abstention", "tout"), ("a_strict_selectif", "adm_non_abstenu"),
)


# --------------------------------------------------------------------------- référence

def lire_feuilles(dossier, langue):
    """Les lots d'un annotateur pour une langue, réunis : {(occurrence, sens): étiquette}."""
    lots = sorted(Path(dossier).glob(f"sel_{langue}_lot*.tsv"))
    if not lots:
        raise Erreur(f"{dossier} : aucun lot pour la langue {langue}")
    resultat = OrderedDict()
    for lot in lots:
        for ligne in lire_tsv(lot, COLONNES_ANNOTATION):
            cle = (ligne["occurrence"], ligne["sens"])
            if cle in resultat:
                raise Erreur(f"{lot} : couple en double {cle}")
            if not cle[1].startswith(cle[0] + "-"):
                raise Erreur(f"{lot} : sens {cle[1]} sans le préfixe de son occurrence")
            etiquette = ligne["etiquette_A_P_N_I"].strip()
            admises = ETIQUETTES_M if cle[1] == cle[0] + "-M" else ETIQUETTES
            if etiquette != "" and etiquette not in admises:
                raise Erreur(f"{lot} : étiquette inattendue « {etiquette} » pour {cle}")
            resultat[cle] = etiquette
    return resultat, lots


def lire_arbitrage(chemin):
    """{sens: étiquette}. Une ligne « <occurrence>-M » porte X : l'arbitre marque l'occurrence ; X n'est admis que là."""
    decisions = {}
    for ligne in lire_tsv(chemin, ("sens", "etiquette")):
        sens, etiquette = ligne["sens"], ligne["etiquette"].strip()
        if sens in decisions:
            raise Erreur(f"{chemin} : décision en double pour {sens}")
        if etiquette not in (("X",) if sens.endswith("-M") else ETIQUETTES):
            raise Erreur(f"{chemin} : étiquette d'arbitrage inadmise « {etiquette} »")
        decisions[sens] = etiquette
    return decisions


def construire_reference(dossier_annotations, chemin_arbitrage):
    """Par occurrence : {'langue', 'x', 'm', 'sens': {sens: (e1, e2)}} ; les désaccords A/N sont tous arbitrés."""
    dossier = Path(dossier_annotations)
    decisions = lire_arbitrage(chemin_arbitrage)
    occurrences = OrderedDict()
    fichiers, employees = [Path(chemin_arbitrage)], set()
    comptes = {"desaccords_sens": 0, "arbitres": 0, "desaccords_m": 0}
    for langue in LANGUES:
        f1, l1 = lire_feuilles(dossier / "annotateur_1", langue)
        f2, l2 = lire_feuilles(dossier / "annotateur_2", langue)
        fichiers += l1 + l2
        if set(f1) != set(f2):
            raise Erreur(f"{langue} : les deux annotateurs n'ont pas les mêmes couples : {sorted(set(f1) ^ set(f2))[:5]}")
        par_occurrence = OrderedDict()
        for cle in f1:
            par_occurrence.setdefault(cle[0], []).append(cle)
        for occ, cles in par_occurrence.items():
            if occ in occurrences:
                raise Erreur(f"occurrence {occ} dans deux langues")
            m = (occ, occ + "-M")
            if m not in cles:
                raise Erreur(f"occurrence {occ} sans ligne M")
            x = "X" in (f1[m], f2[m]) or decisions.get(m[1]) == "X"      # préinscrit : un annotateur ou l'arbitrage
            if m[1] in decisions:
                employees.add(m[1])
            if not x and (f1[m] == "" or f2[m] == ""):
                raise Erreur(f"ligne M vide : {occ}")
            comptes["desaccords_m"] += int(f1[m] != f2[m])
            sens = OrderedDict()
            for cle in cles:
                if cle == m:
                    continue
                e1, e2 = f1[cle], f2[cle]
                if not x and (e1 == "" or e2 == ""):
                    raise Erreur(f"ligne sans étiquette hors occurrence X : {cle}")
                comptes["desaccords_sens"] += int(e1 != e2)
                if {e1, e2} == {"A", "N"} and not x:
                    if cle[1] not in decisions:
                        raise Erreur(f"désaccord A/N non arbitré : {cle[1]}")
                if cle[1] in decisions:
                    if {e1, e2} != {"A", "N"}:
                        raise Erreur(f"arbitrage sur un couple qui n'est pas un désaccord A/N : {cle[1]} ({e1}/{e2})")
                    e1 = e2 = decisions[cle[1]]
                    employees.add(cle[1])
                    comptes["arbitres"] += 1
                sens[cle[1]] = (e1, e2)
            if not sens:
                raise Erreur(f"occurrence {occ} sans aucun sens")
            occurrences[occ] = {"langue": langue, "x": x, "m": (f1[m], f2[m]), "sens": sens}
    if employees != set(decisions):
        raise Erreur(f"décisions d'arbitrage sans couple : {sorted(set(decisions) - employees)[:5]}")
    return occurrences, comptes, fichiers


# --------------------------------------------------------------------------- classements

def lire_classements(chemin, reference):
    """{occurrence: {politique: [groupe1, groupe2, ...]}} ; chaque politique classe exactement les sens annotés."""
    brut = {}
    for ligne in lire_tsv(chemin, ("occurrence", "sens", "politique", "groupe")):
        o, s, p = ligne["occurrence"], ligne["sens"], ligne["politique"]
        if p not in POLITIQUES:
            raise Erreur(f"{chemin} : politique inconnue « {p} »")
        groupe = brut.setdefault(o, {}).setdefault(p, {})
        if s in groupe:
            raise Erreur(f"{chemin} : couple en double ({o}, {p}, {s})")
        if not (ligne["groupe"].isdigit() and int(ligne["groupe"]) >= 1):
            raise Erreur(f"{chemin} : groupe inattendu « {ligne['groupe']} »")
        groupe[s] = int(ligne["groupe"])
    if set(brut) != set(reference):
        raise Erreur(f"{chemin} : occurrences différentes de la référence : {sorted(set(brut) ^ set(reference))[:5]}")
    resultat = {}
    for o, politiques in brut.items():
        if set(politiques) != set(POLITIQUES):
            raise Erreur(f"{chemin} : politiques manquantes pour {o} : {sorted(set(POLITIQUES) - set(politiques))}")
        resultat[o] = {}
        for p, rangs in politiques.items():
            if set(rangs) != set(reference[o]["sens"]):
                raise Erreur(f"{chemin} : {p} ne classe pas exactement les sens de {o} "
                             f"(retrait ou ajout) : {sorted(set(rangs) ^ set(reference[o]['sens']))[:5]}")
            n = max(rangs.values())
            groupes = [sorted(s for s, g in rangs.items() if g == k) for k in range(1, n + 1)]
            if any(not g for g in groupes):
                raise Erreur(f"{chemin} : numéros de groupe non consécutifs ({o}, {p})")
            resultat[o][p] = groupes
        if any(len(g) != 1 for g in resultat[o]["b3"]):
            raise Erreur(f"{chemin} : b3 (ordre du nœud) doit être un ordre total pour {o}")
    return resultat


# --------------------------------------------------------------------------- métriques

def escompte(rang):
    return 1.0 / math.log2(rang + 1)


def dcg3_espere(groupes, gains):
    """DCG@3 espéré sur tous les ordres compatibles avec les ex æquo."""
    total, position = 0.0, 1
    for groupe in groupes:
        m = len(groupe)
        somme = sum(escompte(r) for r in range(position, position + m) if r <= 3)
        total += sum(gains[s] for s in groupe) * somme / m
        position += m
    return total


def rappel_espere(groupes, admis, k):
    """Nombre espéré de sens de « admis » parmi les k premiers rangs, divisé par |admis|."""
    total, position = 0.0, 1
    for groupe in groupes:
        m = len(groupe)
        dedans = max(0, min(m, k - position + 1))
        total += sum(1 for s in groupe if s in admis) * dedans / m
        position += m
    return total / len(admis)


GAINS = {"A": 2.0, "P": 1.0, "N": 0.0, "I": 0.0}


def mesures_occurrence(sens, groupes, rang_noeud):
    """Valeurs d'une occurrence pour un classement ; None si la métrique n'y est pas définie."""
    adm = {s for s, (a, b) in sens.items() if a == b == "A"}
    adm_p = {s for s, (a, b) in sens.items() if a in "AP" and b in "AP"}
    neg = {s for s, (a, b) in sens.items() if a == b == "N"}
    neg1 = {s for s, (a, b) in sens.items() if "N" in (a, b)}
    ind = {s for s, (a, b) in sens.items() if a == b == "I"}
    gains = {s: (GAINS[a] + GAINS[b]) / 2 for s, (a, b) in sens.items()}
    tete = groupes[0]
    part = lambda ens: sum(1 for s in tete if s in ens) / len(tete)
    noeud = min(tete, key=lambda s: rang_noeud[s])
    abstention = 1.0 if len(groupes) == 1 else 0.0
    v = {
        "a_strict": part(adm) if adm else None,
        "a_indulgent": part(adm_p) if adm_p else None,
        "a_strict_tout": part(adm),
        "a_indulgent_tout": part(adm_p),
        "n": part(neg), "n_au_moins_un": part(neg1), "i": part(ind),
        "ndcg3": None,
        "a_strict_noeud": float(noeud in adm) if adm else None,
        "a_indulgent_noeud": float(noeud in adm_p) if adm_p else None,
        "n_noeud": float(noeud in neg),
        "abstention": abstention,
        "a_strict_selectif": part(adm) if adm and not abstention else None,
    }
    for k in (1, 2, 3):
        v[f"rappel_a{k}"] = rappel_espere(groupes, adm, k) if adm else None
    if adm_p:
        ideal = sum(g * escompte(r) for r, g in enumerate(sorted(gains.values(), reverse=True)[:3], start=1))
        v["ndcg3"] = dcg3_espere(groupes, gains) / ideal
    return v


def valeurs(reference, classements):
    """{occurrence: {politique: valeurs}}, avec B0 (un seul groupe) ; les occurrences X sont exclues."""
    resultat = OrderedDict()
    for o, ref in reference.items():
        if ref["x"]:
            continue
        politiques = classements[o]
        noeud = {g[0]: i for i, g in enumerate(politiques["b3"])}
        tous = dict(politiques, B0=[sorted(ref["sens"])])
        resultat[o] = {p: mesures_occurrence(ref["sens"], tous[p], noeud) for p in AFFICHEES}
        b0 = resultat[o]["B0"]
        # B0 départagé « par le nœud » n'a pas de sens : espérance sur tous les ordres
        for m in ("a_strict", "a_indulgent", "n"):
            b0[m + "_noeud"] = b0[m]
    return resultat


# --------------------------------------------------------------------------- agrégation et bootstrap

class Groupe:
    """Les occurrences d'une strate, rééchantillonnées par texte (mêmes tirages pour toutes les métriques : apparié)."""

    def __init__(self, occurrences, vals, texte_de, poids_de):
        self.occ = list(occurrences)
        if not self.occ:
            raise Erreur("strate vide")
        textes = sorted({texte_de[o] for o in self.occ})
        rang = {t: i for i, t in enumerate(textes)}
        self.n_textes = len(textes)
        self.texte = np.array([rang[texte_de[o]] for o in self.occ])
        self.poids = {"sans_poids": np.ones(len(self.occ)), "avec_poids": np.array([poids_de[o] for o in self.occ])}
        self.vals = vals
        rng = np.random.default_rng(GRAINE)
        self.tirages = rng.multinomial(self.n_textes, [1 / self.n_textes] * self.n_textes, size=TIRAGES).astype(float)

    def colonne(self, politique, metrique):
        x = [self.vals[o][politique][metrique] for o in self.occ]
        return np.array([np.nan if v is None else v for v in x])

    def estimer(self, x, ponderation):
        """x : une valeur par occurrence, NaN hors dénominateur. Rend valeur, ic95, effectif."""
        masque = ~np.isnan(x)
        n = int(masque.sum())
        if n == 0:
            return {"valeur": None, "ic95": None, "n": 0}
        w = self.poids[ponderation] * masque
        num = np.bincount(self.texte, weights=w * np.nan_to_num(x), minlength=self.n_textes)
        den = np.bincount(self.texte, weights=w, minlength=self.n_textes)
        tn, td = self.tirages @ num, self.tirages @ den
        valides = td > 0
        ratios = tn[valides] / td[valides]
        res = {"valeur": float(num.sum() / den.sum()),
               "ic95": [float(np.percentile(ratios, 2.5)), float(np.percentile(ratios, 97.5))], "n": n}
        if not valides.all():
            res["tirages_sans_denominateur"] = int((~valides).sum())
        return res


def mesurer_groupe(g):
    resultat = {"occurrences": len(g.occ), "textes": g.n_textes, "politiques": OrderedDict(), "ecarts_b2": OrderedDict(),
                "ecarts_b0": OrderedDict()}
    for ponderation in ("sans_poids", "avec_poids"):
        for p in AFFICHEES:
            for m, _ in METRIQUES:
                x = g.colonne(p, m)
                resultat["politiques"].setdefault(p, {}).setdefault(ponderation, {})[m] = g.estimer(x, ponderation)
                for base, cle in (("b2", "ecarts_b2"), ("B0", "ecarts_b0")):
                    if p != base and m in ("a_strict", "a_indulgent", "n", "ndcg3", "rappel_a2", "a_strict_tout",
                                           "a_indulgent_tout", "a_strict_noeud", "a_indulgent_noeud", "n_au_moins_un"):
                        d = x - g.colonne(base, m)
                        resultat[cle].setdefault(p, {}).setdefault(ponderation, {})[m] = g.estimer(d, ponderation)
    return resultat


def mcnemar_exact(b, c):
    n = b + c
    if n == 0:
        return 1.0
    queue = sum(math.comb(n, k) for k in range(0, min(b, c) + 1)) / 2 ** n
    return min(1.0, 2 * queue)


def holm(valeurs_p):
    """{nom: p} -> {nom: p ajustée} (Holm, descendant, monotone, bornée à 1)."""
    ordre = sorted(valeurs_p, key=lambda k: (valeurs_p[k], k))
    ajuste, courant = {}, 0.0
    for i, nom in enumerate(ordre):
        courant = max(courant, min(1.0, (len(ordre) - i) * valeurs_p[nom]))
        ajuste[nom] = courant
    return ajuste


def echantillon_r_gloses(occurrences_par_langue):
    """20 % des occurrences de chaque langue : les plus petits sha256("20261219|r_gloses|occurrence")."""
    choisies = set()
    for occ in occurrences_par_langue.values():
        k = (len(occ) * PART_R_GLOSES + 50) // 100
        ordre = sorted(occ, key=lambda o: hashlib.sha256(f"{GRAINE}|r_gloses|{o}".encode()).hexdigest())
        choisies.update(ordre[:k])
    return choisies


def verdicts(mesures):
    """Critères d'arrêt préinscrits (tableau X7), lecture stricte et lecture indulgente."""
    res = {"x7_4": {}, "x7_3": {}}
    for lecture in ("a_strict", "a_indulgent"):
        d = {l: mesures[l]["ensemble"]["ensemble"]["ecarts_b2"]["lesk_puis_b2"]["sans_poids"][lecture] for l in LANGUES}
        res["x7_4"][lecture] = {
            "delta": {l: d[l] for l in LANGUES},
            "arret": all(d[l]["valeur"] < SEUIL_X7_4 for l in LANGUES),
            "succes_4_7": {l: d[l]["ic95"][0] > 0 and d[l]["valeur"] >= 0.05 for l in LANGUES},
            "abandon_4_7": {l: d[l]["ic95"][1] < SEUIL_X7_4 for l in LANGUES},
        }
        # une langue sans occurrence à domaines différents : X7.3 y est sans objet (ni arrêt, ni succès, ni abandon)
        d3 = {l: mesures[l]["domaines_differents"]["oui"]["ecarts_b2"]["domaines_puis_b2"]["sans_poids"][lecture]
              for l in LANGUES if "oui" in mesures[l]["domaines_differents"]}
        res["x7_3"][lecture] = {
            "delta": {l: d3.get(l, "sans_objet") for l in LANGUES},
            "arret": {l: d3[l]["valeur"] <= 0 if l in d3 else "sans_objet" for l in LANGUES},
            "succes_4_7": {l: d3[l]["ic95"][0] > 0 and d3[l]["valeur"] >= 0.05 if l in d3 else "sans_objet"
                           for l in LANGUES},
            "abandon_4_7": {l: d3[l]["ic95"][1] < SEUIL_X7_4 if l in d3 else "sans_objet" for l in LANGUES},
        }
    return res


# --------------------------------------------------------------------------- commande mesurer

def cmd_mesurer(args):
    reference, comptes, fichiers = construire_reference(args.annotations, args.arbitrage)
    classements = lire_classements(args.classements, reference)
    occ_cle = {l["occurrence"]: l for l in lire_tsv(args.occurrences, ("occurrence", "texte", "langue", "cat", "classe",
                                                                      "genre_groupe", "source", "poids"))}
    infos = {l["occurrence"]: l for l in lire_tsv(args.infos, ("occurrence", "langue", "nb_candidats", "domaines_differents",
                                                               "deux_domaines_non_vides_distincts"))}
    if set(occ_cle) != set(reference) or set(infos) != set(reference):
        raise Erreur("occurrences différentes entre la clé, les informations de classement et la référence")
    natures = {}
    for l in lire_tsv(args.noeuds, ("sens_fiche", "nature")):
        natures[l["sens_fiche"]] = l["nature"]
    for o, ref in reference.items():
        if occ_cle[o]["langue"] != ref["langue"] or infos[o]["langue"] != ref["langue"]:
            raise Erreur(f"langue incohérente pour {o}")
        if int(infos[o]["nb_candidats"]) != len(ref["sens"]):
            raise Erreur(f"nombre de candidats incohérent pour {o}")
        for s in ref["sens"]:
            if s not in natures:
                raise Erreur(f"sens sans nature : {s}")

    vals = valeurs(reference, classements)
    texte_de = {o: occ_cle[o]["texte"] for o in vals}
    poids_de = {o: float(occ_cle[o]["poids"]) for o in vals}
    r_gloses = echantillon_r_gloses({l: [o for o in reference if reference[o]["langue"] == l] for l in LANGUES})

    dimensions = OrderedDict([
        ("ensemble", lambda o: "ensemble"), ("categorie", lambda o: occ_cle[o]["cat"]),
        ("classe", lambda o: occ_cle[o]["classe"]), ("genre", lambda o: occ_cle[o]["genre_groupe"]),
        ("source", lambda o: occ_cle[o]["source"]), ("domaines_differents", lambda o: infos[o]["domaines_differents"]),
        ("deux_domaines", lambda o: infos[o]["deux_domaines_non_vides_distincts"]),
        ("r_gloses", lambda o: "echantillon" if o in r_gloses else "hors_echantillon"),
    ])
    mesures = OrderedDict()
    for langue in LANGUES:
        de_langue = [o for o in vals if reference[o]["langue"] == langue]
        mesures[langue] = OrderedDict()
        for dim, f in dimensions.items():
            mesures[langue][dim] = OrderedDict()
            for valeur in sorted({f(o) for o in de_langue}):
                g = Groupe([o for o in de_langue if f(o) == valeur], vals, texte_de, poids_de)
                mesures[langue][dim][valeur] = mesurer_groupe(g)

    # McNemar exact (A@1 strict, départage par le nœud) sur les comparaisons principales, Holm
    tests, ps = OrderedDict(), OrderedDict()
    for famille, politique, portee in PRINCIPALES:
        for langue in LANGUES:
            occ = [o for o in vals if reference[o]["langue"] == langue
                   and (portee == "ensemble" or infos[o]["domaines_differents"] == "oui")
                   and vals[o]["b2"]["a_strict_noeud"] is not None]
            b = sum(1 for o in occ if vals[o][politique]["a_strict_noeud"] == 1 and vals[o]["b2"]["a_strict_noeud"] == 0)
            c = sum(1 for o in occ if vals[o][politique]["a_strict_noeud"] == 0 and vals[o]["b2"]["a_strict_noeud"] == 1)
            nom = f"{famille}_{langue}"
            ps[nom] = mcnemar_exact(b, c)
            tests[nom] = {"politique": politique, "portee": portee, "occurrences": len(occ), "gagnees": b, "perdues": c,
                          "p": ps[nom]}
    for nom, p in holm(ps).items():
        tests[nom]["p_holm"] = p

    # types de candidats en tête, et changements de tête par rapport à B2
    tetes = OrderedDict()
    for langue in LANGUES:
        occ = [o for o in vals if reference[o]["langue"] == langue]
        for p in POLITIQUES:
            par_type, change = {}, 0
            for o in occ:
                g = classements[o][p][0]
                for s in g:
                    t = par_type.setdefault(natures[s], {"poids": 0.0, "a_strict": 0.0, "n": 0.0})
                    e1, e2 = reference[o]["sens"][s]
                    t["poids"] += 1 / len(g)
                    t["a_strict"] += (e1 == e2 == "A") / len(g)
                    t["n"] += (e1 == e2 == "N") / len(g)
                change += int(set(g) != set(classements[o]["b2"][0]))
            tetes.setdefault(langue, OrderedDict())[p] = {"par_nature": par_type, "tete_differente_de_b2": change,
                                                          "occurrences": len(occ)}

    couverture = OrderedDict()
    for langue in LANGUES:
        occ = [o for o in reference if reference[o]["langue"] == langue]
        ev = [o for o in occ if not reference[o]["x"]]
        couverture[langue] = {
            "occurrences": len(occ), "exclues_x": len(occ) - len(ev), "evaluees": len(ev),
            "textes": len({texte_de[o] for o in ev}),
            "sans_sens_A_strict": sum(1 for o in ev if vals[o]["b2"]["a_strict"] is None),
            "sans_sens_A_ou_P": sum(1 for o in ev if vals[o]["b2"]["a_indulgent"] is None),
            "M_des_deux": sum(1 for o in ev if reference[o]["m"] == ("oui", "oui")),
            "domaines_differents": sum(1 for o in ev if infos[o]["domaines_differents"] == "oui"),
            "deux_domaines_non_vides_distincts": sum(1 for o in ev if infos[o]["deux_domaines_non_vides_distincts"] == "oui"),
            "echantillon_r_gloses": sum(1 for o in ev if o in r_gloses),
        }

    entrees = [args.classements, args.infos, args.occurrences, args.noeuds] + [str(f) for f in fichiers]
    resultats = OrderedDict([
        ("specification", "docs/mesures/SEL_X7_3_X7_4.md"),
        ("bootstrap", {"graine": GRAINE, "tirages": TIRAGES, "unite": "texte", "percentiles": [2.5, 97.5],
                       "generateur": "numpy default_rng (PCG64), réinitialisé à chaque strate"}),
        ("reference", comptes), ("couverture", couverture), ("verdicts", verdicts(mesures)), ("tests", tests),
        ("tetes", tetes), ("mesures", mesures),
        ("entrees_sha256", {str(e): empreinte(e) for e in entrees}),
    ])
    sortie = Path(args.sortie)
    lignes = [{"occurrence": o, "sens": s, "annotateur_1": e[0], "annotateur_2": e[1], "exclue_x": "oui" if r["x"] else "non"}
              for o, r in reference.items() for s, e in r["sens"].items()]
    ecrire_tsv(sortie / "reference.tsv", ("occurrence", "sens", "annotateur_1", "annotateur_2", "exclue_x"), lignes)
    ecrire_texte(sortie / "resultats.json", json.dumps(resultats, ensure_ascii=False, indent=1) + "\n")
    ecrire_texte(sortie / "RESULTATS.md", rediger(resultats))
    ecrire_sommes(sortie, ("RESULTATS.md", "reference.tsv", "resultats.json"))
    print(f"écrit : {sortie}")


def pct(m, signe=False):
    if m["valeur"] is None:
        return "sans objet"
    f = "{:+.1f}" if signe else "{:.1f}"
    bas, haut = m["ic95"]
    return f"{f.format(100 * m['valeur'])} [{f.format(100 * bas)} ; {f.format(100 * haut)}]"


def rediger(r):
    L = ["# X7.3 et X7.4 : résultats détaillés", "",
         "Données de développement, jugements de modèle. Valeurs en pourcentage (points pour les écarts), avec l'intervalle "
         "à 95 % (bootstrap par texte). Colonnes « pond. » : poids N_h/n_h.", "",
         f"Référence : {json.dumps(r['reference'], ensure_ascii=False)}", ""]
    for langue, c in r["couverture"].items():
        L.append(f"- {langue} : {json.dumps(c, ensure_ascii=False)}")
    L += ["", "## Tests préinscrits (McNemar exact, A@1 strict départagé par le nœud, Holm)", "",
          "| comparaison | occurrences | gagnées | perdues | p | p (Holm) |", "|---|---|---|---|---|---|"]
    for nom, t in r["tests"].items():
        L.append(f"| {nom} ({t['politique']}, {t['portee']}) | {t['occurrences']} | {t['gagnees']} | {t['perdues']} | "
                 f"{t['p']:.3g} | {t['p_holm']:.3g} |")
    colonnes = (("a_strict", "A@1 strict"), ("a_indulgent", "A@1 indulgent"), ("n", "N@1"), ("n_au_moins_un", "N@1 (≥ 1)"),
                ("ndcg3", "NDCG@3"), ("rappel_a2", "rappel A@2"), ("abstention", "abstention"),
                ("a_strict_selectif", "A@1 sélectif"))
    for langue, dims in r["mesures"].items():
        for dim, groupes in dims.items():
            for valeur, g in groupes.items():
                titre = f"## {langue}, {dim} = {valeur} ({g['occurrences']} occurrences, {g['textes']} textes)"
                L += ["", titre, ""]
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
                    L += ["", "Écarts à B0 :", "",
                          "| politique | ΔA@1 strict | ΔA@1 indulgent | ΔN@1 | ΔNDCG@3 |", "|---|---|---|---|---|"]
                    for p, v in g["ecarts_b0"].items():
                        L.append("| " + " | ".join([p] + [pct(v[pond][m], True) for m in
                                                          ("a_strict", "a_indulgent", "n", "ndcg3")]) + " |")
                    L.append("")
    L += ["## Têtes de classement", "", "| langue | politique | tête différente de B2 | par nature (effectif ; A strict ; N) |",
          "|---|---|---|---|"]
    for langue, politiques in r["tetes"].items():
        for p, t in politiques.items():
            natures = ", ".join(f"{k} {v['poids']:.0f} ; {v['a_strict']:.0f} ; {v['n']:.0f}"
                                for k, v in sorted(t["par_nature"].items()))
            L.append(f"| {langue} | {p} | {t['tete_differente_de_b2']} / {t['occurrences']} | {natures} |")
    return "\n".join(L) + "\n"


# --------------------------------------------------------------------------- feuilles R-gloses

MASQUEES = ("glose_wordnet_ou_libelle", "definitions_wiktionnaire_entrees_liees")


def cmd_feuilles_r_gloses(args):
    feuilles = {}
    for langue in LANGUES:
        chemin = Path(args.aveugle) / f"sel_{langue}.tsv"
        colonnes = chemin.read_text(encoding="utf-8").split("\n", 1)[0].split("\t")
        for c in MASQUEES + ("occurrence", "etiquette_A_P_N_I"):
            if c not in colonnes:
                raise Erreur(f"{chemin} : colonne absente {c}")
        feuilles[langue] = (colonnes, lire_tsv(chemin, colonnes))
    choisies = echantillon_r_gloses({l: sorted({x["occurrence"] for x in lignes}) for l, (_, lignes) in feuilles.items()})
    sortie = Path(args.sortie)
    noms = []
    for langue, (colonnes, lignes) in feuilles.items():
        retenues = []
        for ligne in lignes:
            if ligne["occurrence"] not in choisies:
                continue
            if ligne["etiquette_A_P_N_I"]:
                raise Erreur("la feuille source n'est pas aveugle : une étiquette y est déjà écrite")
            copie = dict(ligne)
            if not ligne["sens"].endswith("-M"):
                for c in MASQUEES:
                    copie[c] = "(glose masquée : contrôle R-gloses)"
            retenues.append(copie)
        ecrire_tsv(sortie / f"r_gloses_{langue}.tsv", colonnes, retenues)
        noms.append(f"r_gloses_{langue}.tsv")
    ecrire_sommes(sortie, noms)
    print(f"{len(choisies)} occurrences, feuilles dans {sortie}")


def analyser(argv):
    a = argparse.ArgumentParser(description="Évaluateur X7.3 et X7.4 (indépendant du moteur).")
    sous = a.add_subparsers(dest="commande", required=True)
    p = sous.add_parser("mesurer")
    for nom in ("annotations", "arbitrage", "classements", "infos", "occurrences", "noeuds", "sortie"):
        p.add_argument("--" + nom, required=True)
    p.set_defaults(fonction=cmd_mesurer)
    p = sous.add_parser("feuilles-r-gloses")
    p.add_argument("--aveugle", required=True)
    p.add_argument("--sortie", required=True)
    p.set_defaults(fonction=cmd_feuilles_r_gloses)
    return a.parse_args(argv)


def main(argv=None):
    args = analyser(argv)
    try:
        args.fonction(args)
    except Erreur as e:
        print(f"erreur : {e}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
