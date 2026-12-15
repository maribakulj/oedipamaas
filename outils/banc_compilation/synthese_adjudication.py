#!/usr/bin/env python3
"""Synthèse quantitative de l'adjudication du banc de compilation (partition de développement, dix lots adjugés).

Mesure seule : l'outil lit les décisions des arbitres, les clés de désanonymisation et les errata ; il n'en juge, n'en
modifie aucun. Il ne recalcule pas l'accord inter-annotateurs (κ) : il le rappelle depuis `lots/accord/`.

Langage : Python, bibliothèque standard seulement. Justification (docs/ARCHITECTURE_LANGAGES.md, § 5) : outillage de
mesure du banc, déjà en Python (comme `preparer_adjudication.py`), indépendant du moteur ; aucune connaissance n'est
construite ni manipulée ici.

Cinq mesures sont distinctes (décision de la propriétaire, 15/12) : accord inter-annotateurs, justesse des annotations,
qualité des connaissances lexicales, fidélité de la compilation, précision de l'indexation. Cette synthèse porte sur
les deux premières seulement, et ne les mélange pas : les κ sont rappelés tels quels (lots/accord/), la justesse vient
des classements de l'adjudication (GUIDE_ADJUDICATION.md § 4 et § 6).

Usage :
    python3 -I synthese_adjudication.py [--donnees RACINE] [--entrees DOSSIER] [--sortie DOSSIER] [--iconclass FICHIER]

Les règles de classement des causes sont dans `LISEZMOI.md` du dossier de sortie ; chaque règle est citée ci-dessous
avec la section de la spécification dont elle vient.
"""
import argparse
import csv
import hashlib
import json
import math
import os
import re
import sys
from collections import Counter, OrderedDict, defaultdict

RACINE_DEFAUT = "/home/user/donnees/banc_compilation/developpement"

# --------------------------------------------------------------------------------------------------------------
# Constantes de la spécification
# --------------------------------------------------------------------------------------------------------------

# Guide d'annotation v2.1, § 2.1 (liste fermée des déclencheurs D1 à D13) : la fonction de la construction donne son
# déclencheur. Les fonctions de D1 sont celles que le tableau du § 2.1 lui attribue.
FONCTION_VERS_D = {
    "enumeration": "D1", "variante_alternative": "D1", "coordination_entites": "D1", "composition_scene": "D1",
    "rubrique_thematique": "D1", "paire_lexicalisee": "D1", "epithetes_coordonnees": "D1", "autre": "D1",
    "relation_personnages": "D2", "relation_personnage_objet": "D3", "possession_parente": "D4",
    "role_apparence": "D5", "reference_texte": "D6", "genre": "D7", "subdivision": "D8",
    "deux_points_aspects": "D9", "exclusion": "D10", "residuel": "D11", "numeral": "D12", "ellipse": "D13",
}
# Noms des constructions : colonne « construction » du § 2.1 du guide d'annotation v2.1.
NOM_D = OrderedDict([
    ("D1", "coordination"), ("D2", "relation entre figures (verbe, participe, nom d'action)"),
    ("D3", "« avec / with », « holding » entre une figure et une entité"), ("D4", "possession, parenté"),
    ("D5", "rôle ou apparence (« as », « en », « comme »)"), ("D6", "référence à un texte"),
    ("D7", "mot de genre"), ("D8", "notation à nom, suffixe après la parenthèse"),
    ("D9", "deux-points ou tilde d'aspects"), ("D10", "exclusion"), ("D11", "classe résiduelle"),
    ("D12", "numéral"), ("D13", "ellipse"),
])
# Divisions d'Iconclass (premier chiffre) : libellés de la ressource (`libelle(N, fr, ...)`), repris ici pour que
# l'outil se passe de la ressource.
NOM_DIVISION = {
    "0": "Art abstrait, non-figuratif", "1": "Religion et Magie", "2": "Nature",
    "3": "L'Etre Humain, l'Homme en général", "4": "Société, Civilisation, Culture",
    "5": "Idées et Concepts Abstraits", "6": "Histoire", "7": "Bible", "8": "Littérature",
    "9": "Mythologie et Histoire de l'Antiquité Classique",
}

CLASSEMENTS_ERREUR = ("erreur_annotation", "erreur_des_deux")  # GUIDE_ADJUDICATION.md § 4.1, § 6
CAUSES = ("interpretation", "limite_langage", "erreur_ressource", "erreur_annotateur")
Z95 = 1.959963984540054  # quantile normal 97,5 %

# Questions ouvertes (DECISIONS_ORCHESTRATEUR.md : O-15, O-16, O-17, O-18 ; observations de la vague 3 et de la
# vague 4 : « sorte d'un nom d'action référent », « implique » au § 6).
QUESTIONS_OUVERTES = ("O-15", "O-16", "O-17", "O-18", "sorte_nom_action", "implique_6")

# DECISIONS_ORCHESTRATEUR.md O-8 : un point de sorte s'écrit `lN.phi` avec la mention « point de sorte ».
RE_POINT_SORTE = re.compile(r"point de sorte", re.I)
# O-9 / O-4 / O-14 : un accord de X et Y rouvert. Le motif le dit ; les négations (« non rouvert », « n'est pas
# rouvert ») sont retirées avant la recherche (O-10 : un accord contraire à une règle née après lui n'est pas rouvert).
RE_NEG_ROUVERT = re.compile(r"(?:\bnon|\bpas|\bn'est pas|\bn'a pas été)\s+rouvert\w*", re.I)
RE_POS_ROUVERT = re.compile(r"rouvert|venue? par O-4|\(O-4|O-4 et O-14|\bO-14\b")
RE_O10 = re.compile(r"\bO-10\b")
RE_O15 = re.compile(r"\bO-15\b")
RE_O16 = re.compile(r"\bO-16\b")
RE_O17 = re.compile(r"\bO-17\b")
RE_O18 = re.compile(r"\bO-18\b")
RE_REGLE_A = re.compile(r"\bA\d+-\d+\b")  # O-13 : règle proposée, citée dans le motif (« règle A4-2 »)
RE_CODE_D = re.compile(r"\bD(1[0-3]|[1-9])\b")
RE_POINT_C = re.compile(r"^c(\d+)\.(fonctions|etendue)$")
RE_POINT_L = re.compile(r"^l\d+\.")
# Limite du langage de représentation (guide d'annotation v2.1 § 7.2 et § 7.3 : classe `non_representable`, limites
# L1 à L9, élément `autre`, éléments hors du langage). La recherche porte sur la décision et sur les valeurs
# (preuve forte) ou sur le motif seul (preuve faible : motif cité en passant).
RE_LIMITE = re.compile(
    r"non[_ ]repr[ée]sentable|(?<![\w])L[1-9](?![\w])|[ée]l[ée]ments? autre|elements_hors_langage|hors du langage")
# Défaut de ressource (ERRATA_GUIDE_V2_1.md E-4, E-7, E-8, E-9, E-10) cité par un motif comme raison.
RE_RESSOURCE = re.compile(
    r"\bE-(?:4|7|8|9|10)\b|d[ée]faut de (?:la )?ressource|(?:libell[ée]|parent) (?:fr |français |en |anglais )?(?:fautif|erron[ée])")
RE_SANS_EFFET = re.compile(r"n'entre pas|n'est pas (?:utilis|repris)|pas utilis|sans effet|ne l'utilise pas|n'est pas pris")
RE_FONCTION_AUTRE = re.compile(r"(?<![\w'])autre(?![\w'])")
RE_ROLE_PATIENT = re.compile(r"patient")
RE_ROLE_THEME = re.compile(r"th[eè]me")


# --------------------------------------------------------------------------------------------------------------
# Statistique
# --------------------------------------------------------------------------------------------------------------

def wilson(k, n, z=Z95):
    """Intervalle de Wilson à 95 % pour une proportion k/n. Retourne (p, bas, haut), ou (None, None, None) si n = 0.

    Spécification : décision de la propriétaire (15/12) : « proportions avec IC de Wilson 95 % ».
    """
    if n <= 0:
        return (None, None, None)
    if k < 0 or k > n:
        raise ValueError("wilson : k hors de [0, n] (k=%r, n=%r)" % (k, n))
    p = k / n
    z2 = z * z
    den = 1 + z2 / n
    centre = (p + z2 / (2 * n)) / den
    demi = z * math.sqrt(p * (1 - p) / n + z2 / (4 * n * n)) / den
    # bornes bornées par p : l'arrondi flottant ne doit pas sortir l'estimation de son intervalle
    return (p, max(0.0, min(p, centre - demi)), min(1.0, max(p, centre + demi)))


# --------------------------------------------------------------------------------------------------------------
# Lecture des entrées
# --------------------------------------------------------------------------------------------------------------

def lire_tsv(chemin):
    with open(chemin, encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f, delimiter="\t"))


def lire_json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)


def charger_correspondance(chemin):
    """correspondance_xy.tsv (GUIDE_ADJUDICATION.md § 1 et § 6) : lève l'anonymat X/Y -> annotateur, par unité.

    Les lettres d'annotateur sont préfixées `ann_` dans toutes les sorties : l'annotateur « X » du lot 09 n'est pas
    la fiche anonyme X.
    """
    res = {}
    for r in lire_tsv(chemin):
        if r["id"] in res:
            raise ValueError("correspondance : identifiant en double " + r["id"])
        res[r["id"]] = {"lot": r["lot"], "X": "ann_" + r["X"], "Y": "ann_" + r["Y"]}
    return res


def charger_cle(chemin):
    return {r["id"]: r for r in lire_tsv(chemin)}


def desanonymiser(erreur_de, correspondance_unite):
    """Fiches fautives (X, Y anonymes) -> annotateurs, d'après la correspondance de l'unité (§ 6)."""
    return [correspondance_unite[f] for f in erreur_de]


def division_et_sous_famille(notation):
    """Famille iconographique : division = premier caractère de la notation Iconclass, sous-famille = deux premiers."""
    if not notation:
        raise ValueError("notation vide")
    return notation[0], notation[:2]


def lire_decisions(dossier_arbitrage):
    """Toutes les décisions de lot_NN/decisions/*.json, triées par (lot, identifiant d'unité)."""
    res = []
    for lot in sorted(d for d in os.listdir(dossier_arbitrage) if re.fullmatch(r"lot_\d\d", d)):
        dd = os.path.join(dossier_arbitrage, lot, "decisions")
        if not os.path.isdir(dd):
            continue
        for nom in sorted(os.listdir(dd)):
            if not nom.endswith(".json"):
                continue
            d = lire_json(os.path.join(dd, nom))
            uid = os.path.splitext(os.path.basename(d["premiere"]["chemin"]))[0]
            res.append({"lot": lot[4:], "id": uid, "fichier": os.path.join(lot, "decisions", nom), "decision": d})
    res.sort(key=lambda r: (r["lot"], r["id"]))
    return res


# --------------------------------------------------------------------------------------------------------------
# Constructions en jeu
# --------------------------------------------------------------------------------------------------------------

def codes_d_dans(texte):
    return sorted(set("D" + m for m in RE_CODE_D.findall(texte or "")), key=lambda c: int(c[1:]))


def d_de_fonctions(fonctions):
    return sorted(set(FONCTION_VERS_D[f] for f in fonctions if f in FONCTION_VERS_D), key=lambda c: int(c[1:]))


def trier_d(codes):
    return sorted(set(codes), key=lambda c: int(c[1:]))


def constructions_du_point(pt, releve_unite, fiches):
    """Construction(s) en jeu pour un point de construction (`constructions`, `cN.fonctions`, `cN.etendue`).

    - `constructions` : déclencheurs D<n> cités dans les valeurs et la décision (le texte dit lesquelles).
    - `cN.fonctions` et `cN.etendue` : la construction cN. Le relevé (`constructions.fonctions_differentes`) apparie
      les constructions de X et de Y ; à défaut, la construction cN des fiches X, Y et adjugée.
    Retourne (liste de déclencheurs, source). Source vide si rien n'est établi.
    Autres points : liste vide (le point ne porte pas sur une construction ; voir `constructions_unite`).
    """
    nom = pt["point"]
    texte = " ".join([pt.get("valeur_X", ""), pt.get("valeur_Y", ""), pt.get("valeur_premiere", ""), pt.get("decision", "")])
    if nom == "constructions":
        codes = codes_d_dans(texte)
        if codes:
            return codes, "texte"
        return [], ""
    m = RE_POINT_C.match(nom)
    if not m:
        return [], ""
    cid = "c" + m.group(1)
    codes = []
    source = ""
    if releve_unite:
        for e in releve_unite.get("constructions", {}).get("fonctions_differentes", []):
            if e.get("X", {}).get("id") == cid or e.get("Y", {}).get("id") == cid:
                codes += codes_d_dans(e.get("declencheurs", ""))
                codes += d_de_fonctions(e.get("X", {}).get("fonctions", []) + e.get("Y", {}).get("fonctions", []))
                source = "releve"
    if not codes:
        for cle in ("X", "Y", "adjugee"):
            fiche = fiches.get(cle) if fiches else None
            if not fiche:
                continue
            for c in fiche.get("constructions", []):
                if c.get("id") == cid:
                    codes += d_de_fonctions(c.get("fonctions", []))
                    source = "fiches"
    codes += codes_d_dans(texte)
    if codes and not source:
        source = "texte"
    return trier_d(codes), source


def constructions_de_l_unite(fiche_adjugee):
    """Déclencheurs des constructions de la fiche adjugée (contexte : constructions de l'unité)."""
    if not fiche_adjugee:
        return []
    fs = []
    for c in fiche_adjugee.get("constructions", []):
        fs += c.get("fonctions", [])
    return d_de_fonctions(fs)


# --------------------------------------------------------------------------------------------------------------
# Drapeaux de point
# --------------------------------------------------------------------------------------------------------------

def est_point_sorte(pt):
    """O-8 : « point de sorte » dans la décision ou le motif."""
    return bool(RE_POINT_SORTE.search(pt.get("decision", "") + " " + pt.get("motif", "")))


def est_point_marquage(pt):
    """Un point `marquage:eN` (GUIDE_ADJUDICATION.md § 2, point 5 : désaccord mineur, compté à part)."""
    return pt["point"].startswith("marquage:")


def regles_citees(pt):
    """Règles du journal citées : le champ `regles` (R-n) et les règles A<n>-k du motif (O-13)."""
    a = sorted(set(RE_REGLE_A.findall(pt.get("decision", "") + " " + pt.get("motif", ""))))
    return list(pt.get("regles", [])), a


def fonde_sur(pt):
    """O-11 : « texte » si la décision repose sur le texte du guide seul ; « regle » si elle cite une règle du journal
    (champ `regles` non vide) ou une règle A<n>-k du motif (O-13)."""
    r, a = regles_citees(pt)
    return "regle" if (r or a) else "texte"


def accord_rouvert_par_le_motif(pt):
    """O-9 / O-4 / O-14 : le point est un accord de X et Y rouvert, quand le motif ou la décision le dit.

    Un accord est rouvert seulement pour une unité venue par O-4, ou quand il contredit un texte explicite du guide ;
    il est alors classé `erreur_des_deux` (ou `desaccord_de_forme` pour un point de forme d'une unité O-4). Les motifs
    qui disent qu'un accord n'est PAS rouvert (O-10, O-9) sont écartés.
    """
    if pt["classement"] not in ("erreur_des_deux", "desaccord_de_forme"):
        return False
    texte = RE_NEG_ROUVERT.sub("", pt.get("decision", "") + " || " + pt.get("motif", ""))
    return bool(RE_POS_ROUVERT.search(texte))


def ancrage_du_point(pt, premiere_differe):
    """Ancrage (GUIDE_ADJUDICATION.md § 6 : la décision égale-t-elle la lecture première ?).

    Mesure mécanique, qui ne remplace pas le pointage à la main des arbitres (BILAN_ARBITRE.md de chaque lot) :
    - « oui » : l'unité a `premiere_differe` faux, ou la retenue est la lecture première, ou la valeur retenue (X, Y)
      ou la décision s'écrit comme la valeur de la lecture première ;
    - « non » : la retenue est une lecture nouvelle ;
    - « indetermine » : tout le reste (il faut un jugement).
    """
    def n(s):
        return re.sub(r"\s+", " ", (s or "").lower()).strip(" .")
    r = pt.get("retenue")
    if not premiere_differe:
        return "oui"
    if r == "premiere":
        return "oui"
    if r in ("X", "Y") and n(pt.get("valeur_premiere")) == n(pt.get("valeur_" + r)):
        return "oui"
    if n(pt.get("decision")) == n(pt.get("valeur_premiere")):
        return "oui"
    if r == "nouvelle":
        return "non"
    return "indetermine"


# --------------------------------------------------------------------------------------------------------------
# Compléments tirés des bilans des arbitres et des errata (entrées de la synthèse)
# --------------------------------------------------------------------------------------------------------------

def charger_complements(chemin):
    """complements_bilans.tsv : accords rouverts et dépendances que les bilans listent sans que la décision le dise.

    Colonnes : champ (accord_rouvert | dependance), id, notation, langue, point_regex, texte_regex, exige_sorte,
    valeur (oui | incertain pour accord_rouvert ; code de question pour dependance), source.
    """
    lignes = lire_tsv(chemin)
    for r in lignes:
        if r["champ"] not in ("accord_rouvert", "dependance"):
            raise ValueError("complements : champ inconnu " + r["champ"])
        if not (r["id"] or r["notation"]):
            raise ValueError("complements : ligne sans id ni notation")
    return lignes


def complement_s_applique(ligne, uid, notation, langue, pt):
    if ligne["id"] and ligne["id"] != uid:
        return False
    if ligne["notation"] and ligne["notation"] != notation:
        return False
    if ligne["langue"] and ligne["langue"] not in ("*", langue):
        return False
    if ligne["point_regex"] and not re.search(ligne["point_regex"], pt["point"]):
        return False
    if ligne["texte_regex"] and not re.search(ligne["texte_regex"], pt.get("decision", "") + " " + pt.get("motif", "")):
        return False
    if ligne["exige_sorte"] == "oui" and not est_point_sorte(pt):
        return False
    return True


def charger_errata(chemin):
    """errata_unites.tsv : unités touchées par un défaut de ressource (ERRATA_GUIDE_V2_1.md E-4, E-7, E-8, E-9, E-10).

    Colonnes : erratum, id, notation_regex, langue, nature, source.
    """
    return lire_tsv(chemin)


def errata_de_l_unite(errata, uid, notation, langue):
    res = []
    for e in errata:
        if e["id"] and e["id"] != uid:
            continue
        if e["notation_regex"] and not re.fullmatch(e["notation_regex"], notation):
            continue
        if e["langue"] not in ("", "*", langue):
            continue
        if not e["id"] and not e["notation_regex"]:
            continue
        res.append(e["erratum"])
    return sorted(set(res))


def dependances_du_point(pt, uid, notation, langue, complements):
    """Dépendances d'un point à une question ouverte. Retourne (fortes, heuristiques).

    - O-15 (rôles patient/theme, R-7 contre R-20) : forte si le motif ou la décision cite O-15 ; heuristique si le
      point cite R-7 ou R-20 et que les valeurs opposent patient et theme.
    - O-16 (fiche exemplaire contre R-25), O-17 (portée de R-9), O-18 (qualification FF d'une lettre doublée) : fortes
      si le motif cite la décision ; O-18 aussi pour 11FF4321 à 11FF4324 (DECISIONS_ORCHESTRATEUR.md, O-18).
    - sorte d'un nom d'action référent, « implique » au § 6 : fortes d'après le tableau des compléments (bilans A7,
      A8, A9).
    """
    texte = pt.get("decision", "") + " " + pt.get("motif", "")
    fortes, heur = set(), set()
    if RE_O15.search(texte):
        fortes.add("O-15")
    elif {"R-7", "R-20"} & set(pt.get("regles", [])):
        v = " ".join([pt.get("valeur_X", ""), pt.get("valeur_Y", ""), pt.get("decision", "")])
        if RE_ROLE_PATIENT.search(v) and RE_ROLE_THEME.search(v):
            heur.add("O-15")
    if RE_O16.search(texte):
        fortes.add("O-16")
    if RE_O17.search(texte):
        fortes.add("O-17")
    if RE_O18.search(texte) or re.fullmatch(r"11FF432[1-4]", notation):
        fortes.add("O-18")
    for ligne in complements:
        if ligne["champ"] == "dependance" and complement_s_applique(ligne, uid, notation, langue, pt):
            fortes.add(ligne["valeur"])
    return sorted(fortes), sorted(heur - fortes)


# --------------------------------------------------------------------------------------------------------------
# Classement de la cause
# --------------------------------------------------------------------------------------------------------------

def classer_cause(pt, errata_unite=(), dependances_fortes=(), dependances_heur=()):
    """Cause d'un point de décision. Règle déterministe, première règle applicable (LISEZMOI.md § « La règle de classement »).

    Ordre : erreur_ressource > limite_langage > interpretation > erreur_annotateur.

    1. erreur_ressource : le motif ou la décision cite un défaut de ressource (errata E-4, E-7, E-8, E-9, E-10)
       comme raison, sans dire qu'il est sans effet. Un point d'une unité d'erratum dont le motif ne le dit pas
       n'est PAS classé ici : il est incertain (raison « erratum_unite »).
    2. limite_langage (classements erreur_annotation et erreur_des_deux seulement) : le point est un désaccord de
       représentabilité (`lN.representabilite`), ou la décision/les valeurs portent une marque de limite
       (non_representable, L1 à L9, élément `autre`, hors du langage ; guide d'annotation § 7.2, § 7.3).
    3. interpretation : classement `intrinseque` ou `desaccord_de_forme` (GUIDE_ADJUDICATION.md § 4.1, § 4.2) ; ou
       dépendance forte à une question ouverte (O-15, O-16, O-17, O-18, sorte d'un nom d'action référent,
       « implique » au § 6).
    4. erreur_annotateur : les classements erreur_annotation et erreur_des_deux restants.

    Retourne un dict : cause, candidates (catégories spécialisées dont la condition tient), incertitudes (raisons).
    """
    classement = pt["classement"]
    if classement not in ("erreur_annotation", "erreur_des_deux", "intrinseque", "desaccord_de_forme", "lecture_ajoutee"):
        raise ValueError("classement inconnu : %r" % classement)
    est_erreur = classement in CLASSEMENTS_ERREUR
    texte_decisif = " ".join([pt.get("decision", ""), pt.get("valeur_X", ""), pt.get("valeur_Y", ""), pt.get("valeur_premiere", "")])
    texte_motif = pt.get("motif", "")
    incert = []

    # 1. ressource
    cite_ressource = RE_RESSOURCE.search(texte_decisif + " " + texte_motif)
    ressource_dite = bool(cite_ressource) and not RE_SANS_EFFET.search(texte_decisif + " " + texte_motif)
    if cite_ressource and not ressource_dite:
        incert.append("ressource_citee_sans_effet")
    if errata_unite and not ressource_dite:
        incert.append("erratum_unite")

    # 2. limite du langage
    limite_forte = False
    limite_faible = False
    if est_erreur:
        if RE_POINT_L.match(pt["point"]) and pt["point"].endswith(".representabilite"):
            limite_forte = True
        elif RE_LIMITE.search(texte_decisif):
            limite_forte = True
        elif RE_LIMITE.search(texte_motif):
            limite_faible = True
        if (not limite_forte) and RE_POINT_C.match(pt["point"]) and pt["point"].endswith(".fonctions") \
                and RE_FONCTION_AUTRE.search(pt.get("decision", "")):
            incert.append("fonction_autre")  # limite de la liste des fonctions, non du langage des requêtes : pas forcé
    if limite_faible:
        incert.append("limite_dans_le_motif_seul")

    # 3. interprétation
    interp_classement = classement in ("intrinseque", "desaccord_de_forme")
    question_ouverte = bool(dependances_fortes)
    if dependances_heur and not dependances_fortes:
        incert.append("dependance_heuristique:" + "+".join(dependances_heur))

    candidates = []
    if ressource_dite:
        candidates.append("erreur_ressource")
    if limite_forte:
        candidates.append("limite_langage")
    if interp_classement or question_ouverte:
        candidates.append("interpretation")

    if ressource_dite:
        cause = "erreur_ressource"
    elif limite_forte:
        cause = "limite_langage"
    elif interp_classement or question_ouverte:
        cause = "interpretation"
    else:
        cause = "erreur_annotateur"
    if len(candidates) >= 2:
        incert.append("causes_concurrentes:" + "+".join(candidates))
    return {"cause": cause, "candidates": candidates, "incertitudes": sorted(set(incert))}


# --------------------------------------------------------------------------------------------------------------
# Construction du tableau des points
# --------------------------------------------------------------------------------------------------------------

def charger_fiche(chemin):
    try:
        return lire_json(chemin)
    except FileNotFoundError:
        return None


def construire(donnees, entrees):
    """Lit tout et retourne (lignes de points, lignes d'unités, unités non tranchées, contexte)."""
    adj = os.path.join(donnees, "adjudication")
    arb = os.path.join(adj, "arbitrage")
    corr = charger_correspondance(os.path.join(adj, "correspondance_xy.tsv"))
    cle = charger_cle(os.path.join(donnees, "lots", "cle_lots.tsv"))
    complements = charger_complements(os.path.join(entrees, "complements_bilans.tsv"))
    errata = charger_errata(os.path.join(entrees, "errata_unites.tsv"))
    releves = {}
    for nom in sorted(os.listdir(os.path.join(adj, "releve"))):
        m = re.fullmatch(r"releve_lot_(\d\d)\.json", nom)
        if m:
            for u in lire_json(os.path.join(adj, "releve", nom))["unites"]:
                releves[u["id"]] = u
    decisions = lire_decisions(arb)

    points, unites = [], []
    ids_decides = set()
    for rec in decisions:
        d, uid, lot = rec["decision"], rec["id"], rec["lot"]
        if uid in ids_decides:
            raise ValueError("unité décidée deux fois : " + uid)
        ids_decides.add(uid)
        if uid not in corr or uid not in cle:
            raise ValueError("unité sans correspondance X/Y ou sans clé : " + uid)
        if corr[uid]["lot"] != lot or cle[uid]["lot"] != lot:
            raise ValueError("lot incohérent pour " + uid)
        notation, langue = d["unite"]["notation"], d["unite"]["langue"]
        if cle[uid]["notation"] != notation or cle[uid]["langue"] != langue:
            raise ValueError("notation ou langue incohérente avec cle_lots.tsv pour " + uid)
        div, sfam = division_et_sous_famille(notation)
        fiches = {
            "X": charger_fiche(os.path.join(adj, d["fiches"]["X"])),
            "Y": charger_fiche(os.path.join(adj, d["fiches"]["Y"])),
            "adjugee": charger_fiche(os.path.join(arb, "lot_" + lot, d["fiche_adjugee"])),
        }
        d_unite = constructions_de_l_unite(fiches["adjugee"])
        errata_u = errata_de_l_unite(errata, uid, notation, langue)
        pdiff = bool(d.get("premiere_differe", {}).get("valeur"))
        fautifs = {"X": 0, "Y": 0}
        for pt in d["points"]:
            erreur_de = pt.get("erreur_de", [])
            annots = desanonymiser(erreur_de, corr[uid])
            c_point, c_src = constructions_du_point(pt, releves.get(uid), fiches)
            fortes, heur = dependances_du_point(pt, uid, notation, langue, complements)
            cl = classer_cause(pt, errata_u, fortes, heur)
            regles, regles_a = regles_citees(pt)
            rouvert = "oui" if accord_rouvert_par_le_motif(pt) else "non"
            for ligne in complements:
                if ligne["champ"] == "accord_rouvert" and complement_s_applique(ligne, uid, notation, langue, pt):
                    if rouvert == "non":
                        rouvert = ligne["valeur"]
            incert = list(cl["incertitudes"])
            if rouvert == "incertain":
                incert.append("accord_rouvert_incertain")
            if pt["point"] == "constructions" and not c_point:
                incert.append("construction_non_determinee")
            for f in erreur_de:
                fautifs[f] += 1
            ligne = OrderedDict([
                ("lot", lot), ("id_unite", uid), ("notation", notation), ("langue", langue),
                ("division", div), ("sous_famille", sfam),
                ("point", pt["point"]),
                ("type_point", re.sub(r"\d+", "N", pt["point"])),
                ("constructions_point", "+".join(c_point)),
                ("constructions_unite", "+".join(d_unite)),
                ("classement", pt["classement"]),
                ("erreur_de", "+".join(erreur_de)),
                ("annotateur_fautif", "+".join(annots)),
                ("regles", "+".join(regles)),
                ("regles_A", "+".join(regles_a)),
                ("fonde_sur", fonde_sur(pt)),
                ("accord_rouvert", rouvert),
                ("o10_cite", "oui" if RE_O10.search(pt.get("decision", "") + " " + pt.get("motif", "")) else "non"),
                ("dependances", "+".join(fortes)),
                ("dependances_heuristiques", "+".join(heur)),
                ("point_sorte", "oui" if est_point_sorte(pt) else "non"),
                ("point_marquage", "oui" if est_point_marquage(pt) else "non"),
                ("ancrage", ancrage_du_point(pt, pdiff)),
                ("retenue", pt.get("retenue", "")),
                ("erratum_unite", "+".join(errata_u)),
                ("cause", cl["cause"]),
                ("causes_candidates", "+".join(cl["candidates"])),
                ("cause_incertaine", "oui" if incert else "non"),
                ("raisons_incertitude", ";".join(sorted(set(incert)))),
            ])
            points.append(ligne)
        unites.append(OrderedDict([
            ("lot", lot), ("id_unite", uid), ("notation", notation), ("langue", langue),
            ("division", div), ("sous_famille", sfam),
            ("annotateur_X", corr[uid]["X"]), ("annotateur_Y", corr[uid]["Y"]),
            ("n_points", len(d["points"])),
            ("points_fautifs_X", fautifs["X"]), ("points_fautifs_Y", fautifs["Y"]),
            ("constructions_unite", "+".join(d_unite)),
            ("erratum_unite", "+".join(errata_u)),
        ]))
    # Unités à adjuger sans décision (O-18 : non tranchées) : à adjuger d'après le relevé, hors des décisions.
    non_tranchees = []
    for uid, u in sorted(releves.items()):
        if u.get("a_adjuger") and uid not in ids_decides:
            non_tranchees.append({"id_unite": uid, "lot": cle[uid]["lot"], "notation": cle[uid]["notation"], "langue": cle[uid]["langue"]})
    ctx = {"correspondance": corr, "cle": cle, "releves": releves,
           "n_a_adjuger": sum(1 for u in releves.values() if u.get("a_adjuger")),
           "n_unites": len(cle)}
    return points, unites, non_tranchees, ctx


# --------------------------------------------------------------------------------------------------------------
# Agrégation
# --------------------------------------------------------------------------------------------------------------

def est_erreur(ligne):
    return ligne["classement"] in CLASSEMENTS_ERREUR


def agreger(points, unites, cle_point, cle_unite, valeurs=None, multi=False):
    """Agrège par groupe. `cle_point(ligne)` et `cle_unite(unite)` donnent la clé (ou une liste de clés si `multi`).

    Retourne des lignes (un dict par groupe) : unités, fiches, fiches entièrement justes, points, points en erreur
    (classements erreur_annotation et erreur_des_deux), points par cause, avec proportions et IC de Wilson 95 %.
    Les proportions des causes sont des parts des points du groupe.
    """
    def cles(f, x):
        k = f(x)
        if k is None:
            return []
        return list(k) if multi else [k]
    par_pts = defaultdict(list)
    for l in points:
        for k in cles(cle_point, l):
            par_pts[k].append(l)
    par_un = defaultdict(list)
    if cle_unite is not None:
        for u in unites:
            for k in cles(cle_unite, u):
                par_un[k].append(u)
    groupes = sorted(set(par_pts) | set(par_un), key=lambda k: (str(k)))
    if valeurs is not None:
        groupes = [g for g in valeurs if g in set(par_pts) | set(par_un)] + [g for g in groupes if g not in valeurs]
    res = []
    for g in groupes:
        pts = par_pts.get(g, [])
        uns = par_un.get(g, [])
        n = len(pts)
        ne = sum(1 for p in pts if est_erreur(p))
        p, lo, hi = wilson(ne, n)
        row = OrderedDict([("valeur", g), ("unites", len(uns) if cle_unite is not None else None), ("points", n), ("points_erreur", ne),
                           ("taux_erreur_points", p), ("ic_bas", lo), ("ic_haut", hi)])
        if cle_unite is not None:
            fiches = 2 * len(uns)
            justes = sum((u["points_fautifs_X"] == 0) + (u["points_fautifs_Y"] == 0) for u in uns)
            pj, lj, hj = wilson(justes, fiches)
            row.update([("fiches", fiches), ("fiches_entierement_justes", justes), ("taux_fiches_justes", pj),
                        ("ic_fj_bas", lj), ("ic_fj_haut", hj)])
        cnt = Counter(p_["cause"] for p_ in pts)
        for c in CAUSES:
            pc, lc, hc = wilson(cnt[c], n)
            row["n_" + c] = cnt[c]
            row["p_" + c] = pc
            row["ic_bas_" + c] = lc
            row["ic_haut_" + c] = hc
        row["n_cause_incertaine"] = sum(1 for p_ in pts if p_["cause_incertaine"] == "oui")
        res.append(row)
    return res


def tableau_annotateurs(points, unites):
    """Justesse par annotateur (fiche). Points jugés : tous les points adjugés des unités de l'annotateur (chaque
    point juge les deux fiches). Points fautifs : ceux dont `erreur_de` désigne sa fiche. Fiches entièrement justes :
    aucune faute sur la fiche. Trois lectures : tous les points ; hors marquage (désaccord mineur, § 2 point 5) ; texte
    du guide seul (O-11 : la justesse au sens strict ne se mesure qu'avec les points fondés sur le texte seul).
    """
    par_unite = defaultdict(list)
    for p in points:
        par_unite[p["id_unite"]].append(p)
    ann = OrderedDict()
    for u in unites:
        for f in ("X", "Y"):
            a = u["annotateur_" + f]
            e = ann.setdefault(a, {"lot": u["lot"], "unites": 0, "juges": 0, "fautifs": 0, "juges_hm": 0, "fautifs_hm": 0,
                                    "fautifs_texte": 0, "fiches_justes": 0, "fiches_justes_hm": 0, "fiches_justes_texte": 0,
                                    "causes": Counter()})
            if e["lot"] != u["lot"]:
                raise ValueError("annotateur dans deux lots : " + a)
            e["unites"] += 1
            pts = par_unite.get(u["id_unite"], [])
            fautes = [p for p in pts if f in p["erreur_de"].split("+")]
            e["juges"] += len(pts)
            e["fautifs"] += len(fautes)
            e["juges_hm"] += sum(1 for p in pts if p["point_marquage"] == "non")
            e["fautifs_hm"] += sum(1 for p in fautes if p["point_marquage"] == "non")
            e["fautifs_texte"] += sum(1 for p in fautes if p["fonde_sur"] == "texte")
            e["fiches_justes"] += (len(fautes) == 0)
            e["fiches_justes_hm"] += (sum(1 for p in fautes if p["point_marquage"] == "non") == 0)
            e["fiches_justes_texte"] += (sum(1 for p in fautes if p["fonde_sur"] == "texte") == 0)
            for p in fautes:
                e["causes"][p["cause"]] += 1
    res = []
    for a, e in ann.items():
        row = OrderedDict([("annotateur", a), ("lot", e["lot"]), ("unites", e["unites"]), ("points_juges", e["juges"]),
                           ("points_fautifs", e["fautifs"])])
        p, lo, hi = wilson(e["fautifs"], e["juges"])
        row.update([("taux_erreur", p), ("ic_bas", lo), ("ic_haut", hi)])
        p, lo, hi = wilson(e["fautifs_hm"], e["juges_hm"])
        row.update([("points_juges_hors_marquage", e["juges_hm"]), ("points_fautifs_hors_marquage", e["fautifs_hm"]),
                    ("taux_erreur_hors_marquage", p), ("ic_hm_bas", lo), ("ic_hm_haut", hi)])
        p, lo, hi = wilson(e["fautifs_texte"], e["juges"])
        row.update([("points_fautifs_texte_seul", e["fautifs_texte"]), ("taux_erreur_texte_seul", p),
                    ("ic_texte_bas", lo), ("ic_texte_haut", hi)])
        for nom, cle_ in (("", "fiches_justes"), ("_hors_marquage", "fiches_justes_hm"), ("_texte_seul", "fiches_justes_texte")):
            p, lo, hi = wilson(e[cle_], e["unites"])
            row.update([("fiches_justes" + nom, e[cle_]), ("taux_fiches_justes" + nom, p),
                        ("ic_fj%s_bas" % nom, lo), ("ic_fj%s_haut" % nom, hi)])
        for c in CAUSES:
            row["fautes_" + c] = e["causes"][c]
        res.append(row)
    res.sort(key=lambda r: (r["lot"], r["annotateur"]))
    return res


def croise_langue_cause(points):
    """Langue × cause : effectifs et parts de la ligne (proportion de la langue), avec IC de Wilson 95 %."""
    res = []
    for langue in sorted(set(p["langue"] for p in points)):
        pts = [p for p in points if p["langue"] == langue]
        n = len(pts)
        cnt = Counter(p["cause"] for p in pts)
        for c in CAUSES:
            p, lo, hi = wilson(cnt[c], n)
            res.append(OrderedDict([("langue", langue), ("cause", c), ("n", cnt[c]), ("N_langue", n),
                                    ("proportion", p), ("ic_bas", lo), ("ic_haut", hi)]))
    return res


# --------------------------------------------------------------------------------------------------------------
# Conservation et κ
# --------------------------------------------------------------------------------------------------------------

def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def verifier_sha256(dossier, nom_somme="SHA256SUMS.txt"):
    """Équivalent de `sha256sum -c` : retourne (ok, total, anomalies). Une ligne = « <empreinte>  <chemin relatif> »."""
    chemin = os.path.join(dossier, nom_somme)
    ok, total, anomalies = 0, 0, []
    with open(chemin, encoding="utf-8") as f:
        for ligne in f:
            ligne = ligne.rstrip("\n")
            if not ligne.strip():
                continue
            m = re.fullmatch(r"([0-9a-f]{64}) [ *](.+)", ligne)
            if not m:
                anomalies.append("ligne illisible : " + ligne[:80])
                total += 1
                continue
            total += 1
            cible = os.path.join(dossier, m.group(2))
            if not os.path.isfile(cible):
                anomalies.append("absent : " + m.group(2))
            elif sha256_fichier(cible) != m.group(1):
                anomalies.append("empreinte différente : " + m.group(2))
            else:
                ok += 1
    return ok, total, anomalies


def kappas_existants(donnees):
    """κ inter-annotateurs déjà calculés (lots/accord/), rappelés sans être recalculés.

    Retourne des lignes par lot et pour les dix lots réunis : κ de la fonction (avec D8, ensembles égaux), κ de la
    représentabilité (classe de la première lecture), κ de l'ambiguïté. Échoue si un champ manque (pas de repli).
    """
    lignes = []
    base = os.path.join(donnees, "lots", "accord")
    noms = [("lot_%02d" % i, "lot_%02d" % i) for i in range(1, 11)] + [("combine_01_10", "dix lots")]
    for dossier, etiquette in noms:
        j = lire_json(os.path.join(base, dossier, "resultats_accord_lots_v21.json"))
        f = j["fonction"]["avec_D8"]["ensembles_egaux"]
        fs = j["fonction"]["sans_D8"]["ensembles_egaux"]
        r = j["representabilite"]["premiere_lecture"]
        a = j["ambiguite"]
        lignes.append(OrderedDict([
            ("perimetre", etiquette), ("unites", j["n_unites"]),
            ("kappa_fonction_avec_D8", f["kappa"]), ("ic_bas", f["ic95_bootstrap_unites"]["bas"]), ("ic_haut", f["ic95_bootstrap_unites"]["haut"]),
            ("kappa_fonction_sans_D8", fs["kappa"]),
            ("kappa_representabilite", r["kappa"]), ("kappa_representabilite_ic_bas", r["ic95_bootstrap_unites"]["bas"]),
            ("kappa_representabilite_ic_haut", r["ic95_bootstrap_unites"]["haut"]),
            ("kappa_ambiguite", a["kappa"]),
            ("kappa_ambiguite_ic_bas", a["ic95_bootstrap_unites"]["bas"] if "ic95_bootstrap_unites" in a else None),
            ("kappa_ambiguite_ic_haut", a["ic95_bootstrap_unites"]["haut"] if "ic95_bootstrap_unites" in a else None),
        ]))
    return lignes


# --------------------------------------------------------------------------------------------------------------
# Libellés de la ressource (facultatif)
# --------------------------------------------------------------------------------------------------------------

def libelles_sous_familles(chemin_iconclass, codes):
    """Libellés français (à défaut anglais) de codes Iconclass de un ou deux caractères, lus dans la ressource."""
    if not chemin_iconclass or not os.path.isfile(chemin_iconclass):
        return {}
    re_l = re.compile(r"^libelle\('([^']+)', '(fr|en)', '(.*)'\)\.\s*$")
    voulus = set(codes)
    res = {}
    with open(chemin_iconclass, encoding="utf-8") as f:
        for ligne in f:
            if not ligne.startswith("libelle('"):
                continue
            m = re_l.match(ligne)
            if m and m.group(1) in voulus:
                txt = m.group(3).replace("\\'", "'")
                if m.group(2) == "fr" or m.group(1) not in res:
                    res[m.group(1)] = txt
    return res


# --------------------------------------------------------------------------------------------------------------
# Sorties
# --------------------------------------------------------------------------------------------------------------

def ecrire_csv(chemin, lignes, colonnes=None):
    if not lignes and colonnes is None:
        colonnes = []
    elif colonnes is None:
        colonnes = list(lignes[0].keys())
    with open(chemin, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(colonnes)
        for l in lignes:
            w.writerow(["" if l.get(c) is None else (("%.6f" % l[c]) if isinstance(l[c], float) else l[c]) for c in colonnes])


def pct(x, d=1):
    return "—" if x is None else ("%.*f %%" % (d, 100 * x)).replace(".", ",")


def ic(row, p="taux_erreur_points", lo="ic_bas", hi="ic_haut"):
    if row.get(p) is None:
        return "—"
    return "%s [%s ; %s]" % (pct(row[p]), pct(row[lo]), pct(row[hi]))


def md_tableau(entetes, lignes):
    out = ["| " + " | ".join(entetes) + " |", "|" + "|".join("---" for _ in entetes) + "|"]
    for l in lignes:
        out.append("| " + " | ".join(str(x) for x in l) + " |")
    return "\n".join(out)


def lignes_causes(row):
    return [("%d (%s)" % (row["n_" + c], ic(row, "p_" + c, "ic_bas_" + c, "ic_haut_" + c))) for c in CAUSES]


def tableau_md_dimension(titre_col, rows, libelle=None, maximum=None):
    ent = [titre_col, "unités", "points", "en erreur (taux, IC 95 %)"] + list(CAUSES) + ["cause incertaine"]
    lignes = []
    for r in rows[:maximum] if maximum else rows:
        nom = r["valeur"] if libelle is None else libelle(r["valeur"])
        lignes.append([nom, "—" if r["unites"] is None else r["unites"], r["points"], "%d (%s)" % (r["points_erreur"], ic(r))] + lignes_causes(r) + [r["n_cause_incertaine"]])
    return md_tableau(ent, lignes)




# --------------------------------------------------------------------------------------------------------------
# Rapport
# --------------------------------------------------------------------------------------------------------------

def ancrage_par_lot(points, controle):
    """Ancrage par lot : bornes mécaniques (oui = minimum ; oui + indéterminé = maximum) et pointage à la main des arbitres."""
    res = []
    for ligne in controle:
        lot = ligne["lot"]
        pts = [p for p in points if p["lot"] == lot]
        n = len(pts)
        c = Counter(p["ancrage"] for p in pts)
        res.append(OrderedDict([
            ("lot", lot), ("points", n), ("oui_mecanique", c["oui"]), ("indetermine", c["indetermine"]), ("non", c["non"]),
            ("minimum", c["oui"] / n if n else None), ("maximum", (c["oui"] + c["indetermine"]) / n if n else None),
            ("manuel_k", int(ligne["ancrage_k_bilan"])), ("manuel_n", int(ligne["ancrage_n_bilan"])),
            ("manuel", int(ligne["ancrage_k_bilan"]) / int(ligne["ancrage_n_bilan"]))]))
    return res


def controle_contre_bilans(points, controle):
    """Accords rouverts calculés contre ceux que les bilans comptent (contrôle de la règle de détection)."""
    res = []
    for ligne in controle:
        lot = ligne["lot"]
        calc = sum(1 for p in points if p["lot"] == lot and p["accord_rouvert"] == "oui")
        inc = sum(1 for p in points if p["lot"] == lot and p["accord_rouvert"] == "incertain")
        res.append(OrderedDict([("lot", lot), ("accords_rouverts_calcules", calc), ("accords_rouverts_incertains", inc),
                                ("accords_rouverts_bilan", int(ligne["accords_rouverts_bilan"])),
                                ("points_calcules", sum(1 for p in points if p["lot"] == lot)),
                                ("points_bilan", int(ligne["points_bilan"]))]))
    return res


def justesse_globale(points, unites):
    """Justesse sur l'ensemble des unités décidées, en variantes. Le taux d'erreur est conditionnel : il ne porte que
    sur les points adjugés, jamais sur les accords non adjugés."""
    def taux(pts, nom):
        n = len(pts)
        k = sum(1 for p in pts if est_erreur(p))
        p, lo, hi = wilson(k, n)
        return OrderedDict([("variante", nom), ("points", n), ("points_en_erreur", k), ("taux", p), ("ic_bas", lo), ("ic_haut", hi)])
    res = [taux(points, "tous les points"),
           taux([p for p in points if p["point_marquage"] == "non"], "hors marquage (mineur)"),
           taux([p for p in points if p["fonde_sur"] == "texte"], "décisions fondées sur le texte du guide seul (O-11)"),
           taux([p for p in points if p["accord_rouvert"] != "oui"], "hors accords rouverts (O-9, O-4, O-14)"),
           taux([p for p in points if p["dependances"] == "" and not (p["dependances_heuristiques"])], "hors dépendances à une question ouverte")]
    # Fiches entièrement justes, par variante de faute.
    fiches = 2 * len(unites)
    par_unite = defaultdict(list)
    for p in points:
        par_unite[p["id_unite"]].append(p)
    def fj(filtre, nom):
        justes = 0
        for u in unites:
            for f in ("X", "Y"):
                if not any(f in p["erreur_de"].split("+") for p in par_unite.get(u["id_unite"], []) if filtre(p)):
                    justes += 1
        p, lo, hi = wilson(justes, fiches)
        return OrderedDict([("variante", nom), ("fiches", fiches), ("fiches_entierement_justes", justes), ("taux", p), ("ic_bas", lo), ("ic_haut", hi)])
    res_f = [fj(lambda p: True, "toute faute"),
             fj(lambda p: p["point_marquage"] == "non", "hors fautes de marquage"),
             fj(lambda p: p["fonde_sur"] == "texte", "fautes fondées sur le texte du guide seul (O-11)"),
             fj(lambda p: p["accord_rouvert"] != "oui", "hors accords rouverts")]
    return res, res_f


def ecrire_tout(donnees, entrees, sortie, iconclass=None):
    os.makedirs(sortie, exist_ok=True)
    points, unites, non_tranchees, ctx = construire(donnees, entrees)
    controle = lire_tsv(os.path.join(entrees, "controle_bilans.tsv"))
    kappas = kappas_existants(donnees)

    # ---- tableaux de base
    ecrire_csv(os.path.join(sortie, "points.csv"), points)
    incertains = [p for p in points if p["cause_incertaine"] == "oui"]
    ecrire_csv(os.path.join(sortie, "points_incertains.csv"), incertains, list(points[0].keys()))
    ecrire_csv(os.path.join(sortie, "unites.csv"), unites)
    ecrire_csv(os.path.join(sortie, "unites_non_tranchees.csv"), non_tranchees, ["id_unite", "lot", "notation", "langue"])

    # ---- agrégations
    par_langue = agreger(points, unites, lambda p: p["langue"], lambda u: u["langue"])
    par_lot = agreger(points, unites, lambda p: p["lot"], lambda u: u["lot"])
    par_division = agreger(points, unites, lambda p: p["division"], lambda u: u["division"], valeurs=[str(i) for i in range(10)])
    par_sfam = agreger(points, unites, lambda p: p["sous_famille"], lambda u: u["sous_famille"])
    est_c = lambda p: p["type_point"] in ("constructions", "cN.fonctions", "cN.etendue")
    constr_dir = agreger([p for p in points if est_c(p)], unites, lambda p: (p["constructions_point"].split("+") if p["constructions_point"] else ["non_determinee"]),
                         None, valeurs=list(NOM_D) + ["non_determinee"], multi=True)
    def cle_expo(x):
        return x["constructions_unite"].split("+") if x["constructions_unite"] else ["aucune"]
    constr_expo = agreger(points, unites, cle_expo, cle_expo, valeurs=list(NOM_D) + ["aucune"], multi=True)
    par_cause = agreger(points, unites, lambda p: "tous", lambda u: "tous")
    par_classement = agreger(points, unites, lambda p: p["classement"], None)
    par_type = agreger(points, unites, lambda p: p["type_point"], None)
    par_dep = agreger([p for p in points if p["dependances"]], unites, lambda p: p["dependances"].split("+"), None, multi=True)
    annot = tableau_annotateurs(points, unites)
    croise = croise_langue_cause(points)
    anc = ancrage_par_lot(points, controle)
    ctrl = controle_contre_bilans(points, controle)
    just, just_f = justesse_globale(points, unites)
    for nom, rows in (("langue", par_langue), ("lot", par_lot), ("division", par_division), ("sous_famille", par_sfam),
                      ("construction_directe", constr_dir), ("construction_exposition", constr_expo),
                      ("cause", par_cause), ("classement", par_classement), ("type_point", par_type),
                      ("dependance", par_dep)):
        ecrire_csv(os.path.join(sortie, "synthese_%s.csv" % nom), rows)
    ecrire_csv(os.path.join(sortie, "synthese_annotateur.csv"), annot)
    ecrire_csv(os.path.join(sortie, "croise_langue_cause.csv"), croise)
    ecrire_csv(os.path.join(sortie, "ancrage_par_lot.csv"), anc)
    ecrire_csv(os.path.join(sortie, "controle_contre_bilans.csv"), ctrl)
    ecrire_csv(os.path.join(sortie, "justesse_points.csv"), just)
    ecrire_csv(os.path.join(sortie, "justesse_fiches.csv"), just_f)
    ecrire_csv(os.path.join(sortie, "kappa_existants.csv"), kappas)

    # ---- conservation
    lignes_cons = []
    for rel in ("lots/annotations_initiales", "lots", "adjudication"):
        ok, total, anom = verifier_sha256(os.path.join(donnees, rel))
        lignes_cons.append((rel, ok, total, anom))
    with open(os.path.join(sortie, "conservation.txt"), "w", encoding="utf-8") as f:
        f.write("Vérification des empreintes SHA-256 (équivalent de `sha256sum -c`), faite par synthese_adjudication.py\n")
        for rel, ok, total, anom in lignes_cons:
            f.write("%s/SHA256SUMS.txt : %d fichiers vérifiés sur %d ; anomalies : %s\n" % (rel, ok, total, "aucune" if not anom else "; ".join(anom)))

    # ---- libellés
    libs = libelles_sous_familles(iconclass, set(p["sous_famille"] for p in points))
    def lib_sf(code):
        return "%s — %s" % (code, libs[code]) if code in libs else code
    def lib_div(code):
        return "%s — %s" % (code, NOM_DIVISION.get(code, "?"))
    def lib_d(code):
        return "%s — %s" % (code, NOM_D[code]) if code in NOM_D else code

    with open(os.path.join(sortie, "SYNTHESE.md"), "w", encoding="utf-8") as f:
        f.write(rapport_markdown(points, unites, non_tranchees, ctx, kappas, par_langue, par_lot, par_division, par_sfam,
                                 constr_dir, constr_expo, par_cause, par_classement, par_type, par_dep, annot, croise, anc, ctrl,
                                 just, just_f, lignes_cons, incertains, lib_sf, lib_div, lib_d))
    return {"points": points, "unites": unites, "non_tranchees": non_tranchees}


def rapport_markdown(points, unites, non_tranchees, ctx, kappas, par_langue, par_lot, par_division, par_sfam, constr_dir,
                     constr_expo, par_cause, par_classement, par_type, par_dep, annot, croise, anc, ctrl, just, just_f,
                     lignes_cons, incertains, lib_sf, lib_div, lib_d):
    L = []
    w = L.append
    n_pts = len(points)
    n_un = len(unites)
    glob_ = par_cause[0]
    w("# Synthèse quantitative de l'adjudication du banc de compilation (développement, dix lots)\n")
    w("Produite par `outils/banc_compilation/synthese_adjudication.py` (mesure seule : aucune fiche, aucune décision, aucune référence "
      "n'est modifiée). Les règles de classement des causes sont dans `LISEZMOI.md`. Tableaux détaillés : les CSV du dossier.\n")
    w("**Deux mesures seulement** sur les cinq que la propriétaire distingue : l'accord inter-annotateurs (§ 1, rappelé, non recalculé) "
      "et la justesse des annotations (§ 3 à § 6). La qualité des connaissances lexicales, la fidélité de la compilation et la "
      "précision de l'indexation ne sont pas mesurées ici ; les seuils de 4 % et 10 % de l'indexation libre ne sont pas concernés.\n")
    w("## 0. Périmètre\n")
    w("- Unités du développement : %d. À adjuger (relevé, E-5 compris) : %d. Décidées : **%d**. Non tranchées (O-18 et question du « nom d'action ») : "
      "**%d**, comptées à part et hors de tous les taux : %s." % (
          ctx["n_unites"], ctx["n_a_adjuger"], n_un, len(non_tranchees),
          ", ".join("%s (%s, %s, lot %s)" % (u["id_unite"], u["notation"], u["langue"], u["lot"]) for u in non_tranchees)))
    w("- Unités sans désaccord, non adjugées : %d. Elles ont pour référence la fiche commune ; **leur justesse n'est pas mesurée** "
      "(un accord ne prouve pas la justesse, ERRATA E-1 ; seules les unités venues par O-4 sont rouvertes sur le point non conforme)." % (
          ctx["n_unites"] - ctx["n_a_adjuger"]))
    w("- Points de décision : **%d** (un point par désaccord adjugé, ou par accord rouvert). Fiches adjugées : %d (2 par unité décidée)." % (n_pts, 2 * n_un))
    w("- Annotateurs : lettres préfixées `ann_` (l'annotateur « X » du lot 09 est `ann_X` ; les fiches anonymes sont X et Y). "
      "Levée de l'anonymat : `adjudication/correspondance_xy.tsv`.\n")

    w("## 1. Accord inter-annotateurs existant (rappel, non recalculé)\n")
    w("Source : `lots/accord/lot_NN/` et `lots/accord/combine_01_10/` (mesure faite avant l'adjudication, sur les fiches initiales). "
      "IC bootstrap sur les unités. Les annotateurs sont les deux de chaque lot ; la ligne « dix lots » les réunit.\n")
    w(md_tableau(["périmètre", "unités", "κ fonction (avec D8)", "IC 95 %", "κ fonction (sans D8)", "κ représentabilité", "κ ambiguïté"],
                 [[k["perimetre"], k["unites"], "%.3f" % k["kappa_fonction_avec_D8"],
                   "[%.3f ; %.3f]" % (k["ic_bas"], k["ic_haut"]), "%.3f" % k["kappa_fonction_sans_D8"],
                   "%.3f" % k["kappa_representabilite"], "%.3f" % k["kappa_ambiguite"]] for k in kappas]))
    w("\nLe κ de la fonction mesure l'accord sur les fonctions des constructions appariées ; il ne dit rien de la justesse. "
      "Le κ d'ambiguïté (0,645 sur les dix lots) est le plus bas ; il varie de 0,39 à 1,00 selon le lot.\n")

    w("## 2. Causes des points de décision\n")
    w("Quatre catégories, règle déterministe (voir `LISEZMOI.md`). Un point en cause `erreur_annotateur` n'est pas le seul qui compte "
      "pour la justesse : le classement de l'arbitre (`erreur_annotation`, `erreur_des_deux`) fixe qui est fautif, quelle que soit la cause.\n")
    w(tableau_md_dimension("ensemble", par_cause, libelle=lambda v: "tous les points"))
    w("\nPar classement de l'arbitre :\n")
    w(tableau_md_dimension("classement", par_classement))
    w("\nPar type de point :\n")
    w(tableau_md_dimension("point", par_type))
    c_inc = Counter()
    for p in incertains:
        for r in p["raisons_incertitude"].split(";"):
            if r:
                c_inc[r.split(":")[0]] += 1
    w("\n**Causes incertaines : %d points sur %d** (liste complète : `points_incertains.csv`). Raisons (un point peut en avoir plusieurs) : %s.\n" % (
        len(incertains), n_pts, ", ".join("%s %d" % (k, v) for k, v in sorted(c_inc.items()))))
    w("Dépendances à une question ouverte (points concernés ; un point peut en porter deux) :\n")
    w(tableau_md_dimension("question", par_dep))
    w("\nO-16 et O-18 : aucun point décidé n'en dépend (O-16 ne s'applique qu'à des accords non rouverts ; O-18 ne touche que l'unité non tranchée).\n")

    w("## 3. Justesse des annotations (sur les points adjugés)\n")
    w("**Lecture.** Le taux d'erreur est **conditionnel au désaccord** : chaque point adjugé est un désaccord entre X et Y (ou un accord rouvert), "
      "de sorte qu'au moins une fiche a tort dans la plupart des cas par construction. Ce n'est pas un taux d'erreur sur l'ensemble des annotations. "
      "« En erreur » = classement `erreur_annotation` ou `erreur_des_deux`. Les points `desaccord_de_forme` et `intrinseque` ne sont pas des erreurs.\n")
    w(md_tableau(["variante", "points", "en erreur", "taux [IC Wilson 95 %]"],
                 [[r["variante"], r["points"], r["points_en_erreur"], "%s [%s ; %s]" % (pct(r["taux"]), pct(r["ic_bas"]), pct(r["ic_haut"]))] for r in just]))
    w("\n**Fiches entièrement justes après adjudication** (parmi les %d fiches des unités décidées ; une fiche est juste si aucun point ne la désigne fautive) :\n" % (2 * n_un))
    w(md_tableau(["variante de faute", "fiches", "entièrement justes", "taux [IC Wilson 95 %]"],
                 [[r["variante"], r["fiches"], r["fiches_entierement_justes"], "%s [%s ; %s]" % (pct(r["taux"]), pct(r["ic_bas"]), pct(r["ic_haut"]))] for r in just_f]))
    w("\nO-11 : la justesse au sens strict ne se mesure qu'avec les décisions fondées sur le texte du guide seul ; celles qui citent une règle du "
      "journal (R-n, ou A<n>-k du motif, O-13) mesurent l'écart à des critères nés pendant l'adjudication.\n")

    w("## 4. Par annotateur\n")
    w("Points jugés : tous les points adjugés des unités de l'annotateur (chaque point juge les deux fiches). Points fautifs : ceux dont `erreur_de` le désigne. "
      "Fiches entièrement justes : parmi les fiches de l'annotateur dans les unités décidées de son lot.\n")
    w(md_tableau(["annotateur", "lot", "unités", "points jugés", "points fautifs", "taux d'erreur [IC 95 %]", "dont texte seul", "fiches justes", "taux de fiches justes [IC 95 %]"],
                 [[a["annotateur"], a["lot"], a["unites"], a["points_juges"], a["points_fautifs"],
                   ic(a, "taux_erreur", "ic_bas", "ic_haut"), a["points_fautifs_texte_seul"], a["fiches_justes"],
                   ic(a, "taux_fiches_justes", "ic_fj_bas", "ic_fj_haut")] for a in annot]))
    w("\nCauses des fautes de chaque annotateur : `synthese_annotateur.csv` (colonnes `fautes_*`). Les annotateurs d'un même lot sont jugés par le même arbitre, "
      "sur les mêmes unités : l'écart entre deux annotateurs d'une paire est plus fiable que l'écart entre deux lots.\n")

    w("## 5. Par langue, lot, construction, famille iconographique\n")
    w("### Par langue\n")
    w(tableau_md_dimension("langue", par_langue))
    w("\nLangue × cause (part de la ligne) : `croise_langue_cause.csv`.\n")
    w(md_tableau(["langue"] + list(CAUSES), [[l] + [("%d / %d (%s)" % (r["n"], r["N_langue"], ic(r, "proportion", "ic_bas", "ic_haut")))
                                                    for c in CAUSES for r in croise if r["langue"] == l and r["cause"] == c] for l in sorted(set(r["langue"] for r in croise))]))
    w("\n### Par lot\n")
    w(tableau_md_dimension("lot", par_lot))
    w("\n### Par construction\n")
    w("Deux lectures, qui ne s'additionnent pas (un point peut porter sur plusieurs constructions, une unité en contient plusieurs).\n")
    w("**(a) Points qui portent sur une construction** (`constructions`, `cN.fonctions`, `cN.etendue`) : la construction est celle que le point nomme. "
      "« non_determinee » : le texte du point ne donne pas de déclencheur.\n")
    w(tableau_md_dimension("construction", [r for r in constr_dir], libelle=lib_d))
    w("\n**(b) Exposition : tous les points des unités dont la fiche adjugée contient la construction** (unités et fiches comprises).\n")
    w(tableau_md_dimension("construction", [r for r in constr_expo], libelle=lib_d))
    w("\n### Par famille iconographique\n")
    w("Division = premier chiffre de la notation Iconclass ; sous-famille = deux premiers caractères.\n")
    w(tableau_md_dimension("division", par_division, libelle=lib_div))
    top = sorted(par_sfam, key=lambda r: (-r["points"], r["valeur"]))[:15]
    w("\nSous-familles les plus fournies (15 premières sur %d, par points ; liste complète : `synthese_sous_famille.csv`) :\n" % len(par_sfam))
    w(tableau_md_dimension("sous-famille", top, libelle=lib_sf))

    w("\n## 6. Désaccords résiduels et sans réponse\n")
    intr = [p for p in points if p["classement"] == "intrinseque"]
    w("- Points `intrinseque` (les deux lectures gardées dans la fiche adjugée) : **%d**, dans %d unités. Tous en cause « interpretation »." % (len(intr), len(set(p["id_unite"] for p in intr))))
    w("- Points `desaccord_de_forme` : **%d** (même lecture, écritures différentes ; cause « interpretation »)." % sum(1 for p in points if p["classement"] == "desaccord_de_forme"))
    w("- Unités non tranchées : %d (voir § 0). Aucune décision, aucune fiche adjugée ; aucun défaut retenu par défaut." % len(non_tranchees))
    w("- Accords de X et Y rouverts (comptés à part, O-9, O-4, O-14) : **%d points** (+ %d points incertains, lot 01) ; accords contraires à une règle née "
      "après eux, non rouverts (O-10) : listés dans les bilans, hors des points ; le motif cite O-10 sur %d points." % (
          sum(1 for p in points if p["accord_rouvert"] == "oui"), sum(1 for p in points if p["accord_rouvert"] == "incertain"),
          sum(1 for p in points if p["o10_cite"] == "oui")))
    w("- Points de sorte (O-8) : %d. Points de marquage : %d (désaccord mineur, compté à part)." % (
        sum(1 for p in points if p["point_sorte"] == "oui"), sum(1 for p in points if p["point_marquage"] == "oui")))

    w("\n## 7. Conservation\n")
    for rel, ok, total, anom in lignes_cons:
        w("- `%s/SHA256SUMS.txt` : %d fichiers vérifiés sur %d ; anomalies : %s." % (rel, ok, total, "**aucune**" if not anom else "; ".join(anom)))
    w("\nLes annotations initiales archivées (`lots/annotations_initiales/`, 40 fichiers : fiches et difficultés des 20 annotateurs), les fiches X et Y des paquets, les lectures "
      "premières scellées, toutes les décisions (motifs et sources compris) et les fiches adjugées sont conservées telles quelles ; la synthèse ne les modifie pas.\n")

    w("## 8. Limites de la mesure\n")
    w("1. **Ancrage des arbitres.** Chaque lot est adjugé par un seul arbitre, qui a d'abord écrit sa lecture première. La décision égale cette lecture sur "
      "75 à 89 % des points selon le lot (pointage à la main des arbitres, ci-dessous) alors que la lecture première ne s'accorde avec X que sur 31 à 52 % des points "
      "et avec Y que sur 34 à 37 % (bilans qui donnent ces comptes : lots 01, 03, 07, 10) : la justesse des références dépend fortement d'un seul jugement par unité. Le classement « erreur » est donc relatif au jugement de cet arbitre. "
      "La colonne `ancrage` de `points.csv` est mécanique (bornes) ; elle ne remplace pas ce pointage.\n")
    w(md_tableau(["lot", "points", "ancrage manuel (bilan)", "borne basse mécanique", "borne haute mécanique", "indéterminés"],
                 [[a["lot"], a["points"], "%d / %d (%s)" % (a["manuel_k"], a["manuel_n"], pct(a["manuel"], 0)), pct(a["minimum"], 0), pct(a["maximum"], 0), a["indetermine"]] for a in anc]))
    km = sum(a["manuel_k"] for a in anc)
    nm = sum(a["manuel_n"] for a in anc)
    w("\nEnsemble (pointage manuel) : %d / %d (%s)." % (km, nm, pct(km / nm, 1)))
    w("\n2. **Contrôle par un second arbitre : en cours, non intégré.** Aucun chiffre de ce contrôle n'entre dans cette synthèse ; les taux d'erreur et de fiches justes sont ceux "
      "du seul arbitre de chaque lot. Les accords rouverts (qui retiennent presque tous la lecture première) et les erreurs fondées sur une règle sont à contrôler en priorité (DECISIONS_ORCHESTRATEUR).")
    w("3. **Dépendances non tranchées.** %d points dépendent d'une question ouverte du guide ou du journal (O-15 rôles patient/theme : R-7 classe en erreur, R-20 en forme ; O-17 portée de R-9 ; "
      "sorte d'un nom d'action écrit comme référent : R-25 contre 5.6 ; lecture de « implique » au § 6). Ils sont classés `interpretation`. Si la v2.2 tranche autrement, ces points et la fiche fautive "
      "de certains d'entre eux changent ; %d points supplémentaires ne le sont que par une heuristique (R-7/R-20 et patient/theme), donc incertains. Les unités 207485a9 (O-18) et 7195d83c (nom d'action « tournament ») sont hors taux." % (
          sum(1 for p in points if p["dependances"]), sum(1 for p in points if p["dependances_heuristiques"])))
    w("4. **Critères nés pendant l'adjudication.** %s des points en erreur citent une règle du journal ou une règle A<n>-k (O-11) ; la justesse « au texte seul » est donnée à part (§ 3)." % pct(
        sum(1 for p in points if est_erreur(p) and p["fonde_sur"] == "regle") / max(1, sum(1 for p in points if est_erreur(p))), 0))
    w("5. **Taux conditionnels.** Les taux ne couvrent pas les %d unités sans désaccord, dont la justesse n'est pas auditée (E-1, O-9). Les taux par annotateur ne se comparent pas "
      "sans prudence : un annotateur par lot, un arbitre par lot, des unités différentes." % (ctx["n_unites"] - ctx["n_a_adjuger"]))
    w("6. **Causes déduites du texte.** La cause est calculée par règle sur les champs de la décision ; la plupart des motifs sont du texte libre. Les points où la règle ne peut pas conclure "
      "sont listés (`points_incertains.csv`), non forcés. `erreur_ressource` est vide : aucun motif ne dit qu'un point dépend d'un défaut de ressource (les bilans disent qu'un tel défaut est sans effet sur le classement) ; "
      "les %d points d'unités d'errata sont donc listés comme incertains. Sensibilité : si tous dépendaient du défaut, `erreur_ressource` vaudrait %d points (%s) et `erreur_annotateur` perdrait %d points." % (
        sum(1 for p in points if p["erratum_unite"]), sum(1 for p in points if p["erratum_unite"]),
        pct(sum(1 for p in points if p["erratum_unite"]) / n_pts), sum(1 for p in points if p["erratum_unite"] and p["cause"] == "erreur_annotateur")))
    w("7. **Contrôle de la détection des accords rouverts.** Comparaison aux comptes des bilans : voir `controle_contre_bilans.csv` (lot 01 : 3 points sûrs + 3 incertains pour 4 attendus ; autres lots : égalité).")
    w("8. **Mesures défavorables gardées** : aucun point, aucun lot, aucun annotateur n'est écarté, hors les deux unités non tranchées.")
    return "\n".join(L) + "\n"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--donnees", default=RACINE_DEFAUT)
    ap.add_argument("--entrees", default=None)
    ap.add_argument("--sortie", default=None)
    ap.add_argument("--iconclass", default="/home/user/donnees/banc_compilation/entrees/iconclass.pl")
    a = ap.parse_args(argv)
    sortie = a.sortie or os.path.join(a.donnees, "synthese")
    entrees = a.entrees or os.path.join(sortie, "entrees")
    ecrire_tout(a.donnees, entrees, sortie, a.iconclass)
    return 0


if __name__ == "__main__":
    sys.exit(main())
