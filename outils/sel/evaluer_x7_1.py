#!/usr/bin/env python3
"""Évaluateur du diagnostic X7.1 de la sélection des sens.

Spécification : docs/mesures/SEL_X7_1_DIAGNOSTIC.md (citée « § n » dans ce fichier).

§ 7 : Python est justifié par l'indépendance de l'évaluateur vis-à-vis du moteur qu'il évalue. Ce programme ne lit que
des TSV, n'emploie que la bibliothèque standard et ne charge aucun code du moteur.

§ 1 et § 4 : les chiffres produits sont des mesures sur des données de développement, des diagnostics ; ils ne mesurent
aucun gain et les intervalles sont descriptifs.

Sous-commandes :
  reference        étiquettes finales et vérifications du § 3 -> reference_dev.tsv
  feuilles-typage  feuilles de typage à l'aveugle du § 5 et leur clé séparée
  typage-final     fusion des deux typages et de la décision d'arbitrage (§ 5), accord brut et kappa de Cohen
  mesurer          mesures du § 4, typage des erreurs -> resultats.json, RESULTATS_X7_1.md
"""

import argparse
import hashlib
import json
import random
import sys
from collections import OrderedDict
from fractions import Fraction
from pathlib import Path

# § 5 : graine du tirage de contrôle. § 4 : la graine du bootstrap en est dérivée et écrite dans les sorties.
GRAINE = "20261223:x7_1"
GRAINE_BOOTSTRAP = GRAINE + ":bootstrap"
TIRAGES = 10000  # § 4 : 10 000 rééchantillonnages
PART_CONTROLE = 20  # § 5 : 20 % des autres couples N
SEUIL_E2_E3 = Fraction(30, 100)  # § 1 : règle de décision indicative

LANGUES = ("fr", "en")
ETIQUETTES_SENS = ("A", "P", "N", "I")
ETIQUETTES_M = ("oui", "non", "X")  # codage de la ligne « -M » des feuilles du pilote
TYPES_E = ("E1", "E2", "E3")
CATEGORIES = {"nom": "n", "verbe": "v", "adjectif": "a"}  # feuilles -> colonne cat de classements.tsv (§ 2)
CLASSES = ("1", "2-3", "4-9", "10+")

# § 5 : les libellés du sens (lemmes_en, lemmes_fr) sont montrés au typage ; ils sont donc exigés des annotations.
COLONNES_ANNOTATION = ("occurrence", "sens", "lemme", "categorie", "lemmes_en", "lemmes_fr", "etiquette_A_P_N_I")
COLONNES_STABLES = ("texte", "forme", "lemme", "categorie", "rang_affichage", "lemmes_en", "lemmes_fr",
                    "glose_wordnet_ou_libelle", "definitions_wiktionnaire_entrees_liees")
COLONNES_REFERENCE = (
    "campagne", "langue", "occurrence", "sens", "categorie", "lemme", "forme", "texte", "lemmes_en", "lemmes_fr",
    "glose_wordnet_ou_libelle", "definitions_wiktionnaire_entrees_liees",
    "etiquette_1", "etiquette_2", "etiquette_finale", "origine", "marque_m", "exclue_x", "nb_sens", "classe",
)
# Format produit par l'outil de classement Prolog (§ 2, § 6).
COLONNES_CLASSEMENTS = (
    "occurrence", "sens", "langue", "cat", "lemme", "noeud_k", "fondement", "cle_b2",
    "rang_b2", "rang_b2f", "rang_b3", "tete_b2", "tete_b2f", "tete_b3", "groupe_tete_b2", "taille_groupe_tete_b2",
)
POLITIQUES_ORDRE = ("b2", "b2f", "b3")  # § 2 : ordres totaux lus dans classements.tsv
COLONNES_FEUILLE_TYPAGE = (
    "identifiant", "texte", "lemme", "categorie", "lemmes_en", "lemmes_fr", "glose_wordnet_ou_libelle",
    "definitions_wiktionnaire_entrees_liees", "etiquette_finale", "etiquette_E1_E2_E3", "justification",
)
# § 5 : ce que les deux annotateurs de typage ont vu doit être identique.
COLONNES_STABLES_TYPAGE = COLONNES_FEUILLE_TYPAGE[1:-2]
COLONNES_CLE_TYPAGE = ("identifiant", "langue", "occurrence", "sens", "en_tete_b2", "en_tete_b3", "controle")
COLONNES_TYPAGE_FINAL = ("identifiant", "langue", "typage_1", "typage_2", "typage_final", "origine")
# § 2 : raison pour laquelle B1 n'est pas calculée.
NOTE_B1 = ("B1 (premier sens) n'est pas calculée : en anglais, la clé de B2 est déjà le numéro de sens WordNet du mot "
           "lui-même, B1 et B2 coïncident par définition (§ 2) ; en français, l'étude ne la définit que par le rang "
           "du synset dans K, on ne la calcule pas non plus.")

LIMITES = (
    "Données de développement : aucun gain n'est mesuré ; les intervalles sont descriptifs (§ 1, § 4).",
    "Le classement est projeté sur l'occurrence : les interactions entre atomes d'une preuve sont ignorées (§ 2).",
    "La clé primaire L du noyau n'est pas simulée : le diagnostic porte sur la clé de la politique à L égal ; "
    "B2-f (fondement d'abord) est une indication, pas l'ordre du noyau (§ 2).",
    "Les jugements sont des jugements de modèle, sans validation humaine (statut du document).",
    "Le recoupement des textes avec la qualification n'est pas vérifié (statut du document, SEL.Q4).",
)


class Erreur(Exception):
    """§ 3 : « Toute autre situation est une erreur, pas un repli. »"""


# --------------------------------------------------------------------------- lecture et écriture

def lire_tsv(chemin, obligatoires):
    """Lit un TSV par ses en-têtes (aucune position de colonne codée en dur) ; refuse toute ligne mal formée."""
    chemin = Path(chemin)
    try:
        contenu = chemin.read_text(encoding="utf-8-sig")
    except (OSError, UnicodeError) as e:
        raise Erreur(f"lecture impossible de {chemin} : {e}") from e
    lignes = [ligne.rstrip("\r") for ligne in contenu.split("\n")]
    while lignes and lignes[-1] == "":
        lignes.pop()
    if not lignes:
        raise Erreur(f"{chemin} : fichier vide")
    entetes = lignes[0].split("\t")
    if len(set(entetes)) != len(entetes):
        raise Erreur(f"{chemin} : en-têtes en double")
    manquantes = [c for c in obligatoires if c not in entetes]
    if manquantes:
        raise Erreur(f"{chemin} : colonnes absentes : {', '.join(manquantes)}")
    resultat = []
    for numero, ligne in enumerate(lignes[1:], start=2):
        valeurs = ligne.split("\t")
        if len(valeurs) != len(entetes):
            raise Erreur(f"{chemin}, ligne {numero} : {len(valeurs)} champs pour {len(entetes)} en-têtes")
        resultat.append(dict(zip(entetes, valeurs)))
    return resultat


def ecrire_texte(chemin, texte):
    chemin.parent.mkdir(parents=True, exist_ok=True)
    chemin.write_bytes(texte.encode("utf-8"))


def ecrire_tsv(chemin, colonnes, lignes):
    sortie = ["\t".join(colonnes)]
    for ligne in lignes:
        valeurs = [str(ligne[c]) for c in colonnes]
        if any("\t" in v or "\n" in v for v in valeurs):
            raise Erreur(f"{chemin} : tabulation ou saut de ligne dans une valeur")
        sortie.append("\t".join(valeurs))
    ecrire_texte(chemin, "\n".join(sortie) + "\n")


def empreinte(chemin):
    return hashlib.sha256(Path(chemin).read_bytes()).hexdigest()


def ecrire_sommes(dossier, noms):
    ecrire_texte(dossier / "SHA256SUMS", "".join(f"{empreinte(dossier / nom)}  {nom}\n" for nom in noms))


def rang_hache(*morceaux):
    """Ordre pseudo-aléatoire déterminé par la graine, indépendant de la version de Python."""
    return hashlib.sha256("|".join(morceaux).encode("utf-8")).hexdigest()


# --------------------------------------------------------------------------- reference (§ 3)

def lire_annotation(chemin):
    """Une feuille d'annotation : couples (occurrence, sens), ligne « -M » comprise."""
    lignes = OrderedDict()
    for ligne in lire_tsv(chemin, COLONNES_ANNOTATION):
        cle = (ligne["occurrence"], ligne["sens"])
        if cle in lignes:
            raise Erreur(f"{chemin} : couple en double {cle}")
        if not cle[1].startswith(cle[0] + "-"):
            raise Erreur(f"{chemin} : identifiant de sens {cle[1]} sans le préfixe de son occurrence {cle[0]}")
        etiquette = ligne["etiquette_A_P_N_I"]
        admises = ETIQUETTES_M if est_ligne_m(cle) else ETIQUETTES_SENS
        if etiquette != "" and etiquette not in admises:
            raise Erreur(f"{chemin} : étiquette inattendue « {etiquette} » pour {cle} (admises : {', '.join(admises)})")
        lignes[cle] = ligne
    return lignes


def est_ligne_m(cle):
    return cle[1] == cle[0] + "-M"


def classe_ambiguite(nb_sens):
    if nb_sens <= 1:
        return "1"
    if nb_sens <= 3:
        return "2-3"
    if nb_sens <= 9:
        return "4-9"
    return "10+"


def construire_campagne(dossier_annotations, dossier_arbitrage):
    """§ 3 : étiquettes finales d'une campagne. Rend (lignes de référence, comptes, lignes sans étiquette, entrées)."""
    dossier_annotations, dossier_arbitrage = Path(dossier_annotations), Path(dossier_arbitrage)
    campagne = dossier_annotations.resolve().name
    entrees = []
    feuilles = [OrderedDict(), OrderedDict()]
    langue_de = OrderedDict()
    for langue in LANGUES:
        paire = []
        for numero in (1, 2):
            chemin = dossier_annotations / f"annotateur_{numero}" / f"pilote_{langue}.tsv"
            entrees.append(chemin)
            paire.append(lire_annotation(chemin))
        a1, a2 = paire
        if set(a1) != set(a2):
            differences = sorted(set(a1) ^ set(a2))[:5]
            raise Erreur(f"{campagne}, {langue} : les deux annotateurs n'ont pas les mêmes couples, ex. {differences}")
        for cle in a1:
            for colonne in COLONNES_STABLES:
                if a1[cle].get(colonne, "") != a2[cle].get(colonne, ""):
                    raise Erreur(f"{campagne}, {langue} : colonne « {colonne} » différente entre annotateurs pour {cle}")
            if langue_de.setdefault(cle[0], langue) != langue:
                raise Erreur(f"{campagne} : occurrence {cle[0]} présente dans deux langues")
            feuilles[0][cle] = a1[cle]
            feuilles[1][cle] = a2[cle]
    a1, a2 = feuilles

    chemin_decision = dossier_arbitrage / "phase2_decision.tsv"
    entrees.append(chemin_decision)
    decisions = OrderedDict()
    for ligne in lire_tsv(chemin_decision, ("occurrence", "sens", "etiquette_finale")):
        cle = (ligne["occurrence"], ligne["sens"])
        if cle in decisions:
            raise Erreur(f"{chemin_decision} : décision en double pour {cle}")
        if cle not in a1:
            raise Erreur(f"{chemin_decision} : décision sur un couple absent des annotations {cle}")
        admises = ETIQUETTES_M if est_ligne_m(cle) else ETIQUETTES_SENS
        if ligne["etiquette_finale"] not in admises:
            raise Erreur(f"{chemin_decision} : étiquette finale « {ligne['etiquette_finale']} » inadmise pour {cle}")
        decisions[cle] = ligne["etiquette_finale"]

    # § 3 : chaque désaccord a une décision de phase 2, et chaque décision porte sur un désaccord.
    desaccords = [c for c in a1 if a1[c]["etiquette_A_P_N_I"] != a2[c]["etiquette_A_P_N_I"]]
    sans_decision = [c for c in desaccords if c not in decisions]
    if sans_decision:
        raise Erreur(f"{campagne} : {len(sans_decision)} désaccords sans décision de phase 2, ex. {sans_decision[:5]}")
    sans_desaccord = [c for c in decisions if a1[c]["etiquette_A_P_N_I"] == a2[c]["etiquette_A_P_N_I"]]
    if sans_desaccord:
        raise Erreur(f"{campagne} : {len(sans_desaccord)} décisions sans désaccord, ex. {sans_desaccord[:5]}")

    occurrences = OrderedDict()
    for cle in a1:
        occurrences.setdefault(cle[0], []).append(cle)

    lignes_reference, sans_etiquette = [], []
    comptes = {"desaccords": len(desaccords), "decisions": len(decisions)}
    for occurrence, cles in occurrences.items():
        ligne_m = (occurrence, occurrence + "-M")
        if ligne_m not in cles:
            raise Erreur(f"{campagne} : occurrence {occurrence} sans ligne M")
        sens = [c for c in cles if c != ligne_m]
        if not sens:
            raise Erreur(f"{campagne} : occurrence {occurrence} sans aucun sens")
        # § 3 : X marqué par un annotateur ou par l'arbitre -> occurrence exclue, comptée, non évaluée.
        exclue = "X" in (a1[ligne_m]["etiquette_A_P_N_I"], a2[ligne_m]["etiquette_A_P_N_I"], decisions.get(ligne_m))
        # § 3 : lignes sans étiquette comptées et listées ; hors occurrence X, on s'arrête.
        for cle in cles:
            vides = [i + 1 for i, f in enumerate(feuilles) if f[cle]["etiquette_A_P_N_I"] == ""]
            if vides and not exclue:
                raise Erreur(f"{campagne} : ligne sans étiquette hors occurrence X : {cle}, annotateur(s) {vides}")
            for numero in vides:
                sans_etiquette.append({"campagne": campagne, "occurrence": cle[0], "sens": cle[1], "annotateur": numero})
        marque_m = "X" if exclue else decisions.get(ligne_m, a1[ligne_m]["etiquette_A_P_N_I"])
        finales = {}
        for cle in sens:
            finales[cle] = "" if exclue else decisions.get(cle, a1[cle]["etiquette_A_P_N_I"])
        # § 3 : sur une occurrence M, aucune politique ne peut avoir A@1 ; un sens final A la contredirait.
        if marque_m == "oui" and "A" in finales.values():
            raise Erreur(f"{campagne} : occurrence {occurrence} marquée M mais un sens a l'étiquette finale A")
        for cle in sens:
            base = a1[cle]
            lignes_reference.append({
                "campagne": campagne, "langue": langue_de[occurrence], "occurrence": occurrence, "sens": cle[1],
                "categorie": base["categorie"], "lemme": base["lemme"], "forme": base.get("forme", ""),
                "texte": base.get("texte", ""), "lemmes_en": base["lemmes_en"], "lemmes_fr": base["lemmes_fr"],
                "glose_wordnet_ou_libelle": base.get("glose_wordnet_ou_libelle", ""),
                "definitions_wiktionnaire_entrees_liees": base.get("definitions_wiktionnaire_entrees_liees", ""),
                "etiquette_1": base["etiquette_A_P_N_I"], "etiquette_2": a2[cle]["etiquette_A_P_N_I"],
                "etiquette_finale": finales[cle],
                "origine": "exclue" if exclue else ("arbitrage" if cle in decisions else "accord"),
                "marque_m": marque_m, "exclue_x": "oui" if exclue else "non",
                "nb_sens": len(sens), "classe": classe_ambiguite(len(sens)),
            })
    return lignes_reference, comptes, sans_etiquette, entrees


def cmd_reference(args):
    lignes, sans_etiquette, entrees, campagnes = [], [], [], {}
    for annotations, arbitrage in args.campagne:
        nouvelles, comptes, vides, lus = construire_campagne(annotations, arbitrage)
        nom = Path(annotations).resolve().name
        if nom in campagnes:
            raise Erreur(f"campagne en double : {nom}")
        deja = {ligne["occurrence"] for ligne in lignes}
        communes = sorted(deja & {ligne["occurrence"] for ligne in nouvelles})
        if communes:
            raise Erreur(f"occurrences communes à deux campagnes, ex. {communes[:5]}")
        campagnes[nom] = comptes
        lignes += nouvelles
        sans_etiquette += vides
        entrees += lus

    par_langue = {}
    for langue in LANGUES:
        de_langue = [ligne for ligne in lignes if ligne["langue"] == langue]
        occ = {ligne["occurrence"]: ligne for ligne in de_langue}
        evaluees = [o for o, ligne in occ.items() if ligne["exclue_x"] == "non"]
        par_langue[langue] = {
            "occurrences": len(occ),
            "couples": len(de_langue),
            "occurrences_exclues_x": len(occ) - len(evaluees),
            "occurrences_evaluees": len(evaluees),
            "occurrences_m": sum(1 for o in evaluees if occ[o]["marque_m"] == "oui"),
            "couples_evalues": sum(1 for ligne in de_langue if ligne["exclue_x"] == "non"),
            "etiquettes_finales": {e: sum(1 for ligne in de_langue if ligne["etiquette_finale"] == e)
                                   for e in ETIQUETTES_SENS},
        }
    total = {k: sum(v[k] for v in par_langue.values())
             for k in ("occurrences", "couples", "occurrences_exclues_x", "occurrences_evaluees", "occurrences_m",
                       "couples_evalues")}
    total["lignes_sans_etiquette"] = len(sans_etiquette)
    total["desaccords"] = sum(c["desaccords"] for c in campagnes.values())
    total["decisions"] = sum(c["decisions"] for c in campagnes.values())

    sortie = Path(args.sortie)
    ecrire_tsv(sortie / "reference_dev.tsv", COLONNES_REFERENCE, lignes)
    rapport = {
        "total": total, "par_langue": par_langue, "campagnes": campagnes,
        "occurrences_exclues_x": sorted({ligne["occurrence"] for ligne in lignes if ligne["exclue_x"] == "oui"}),
        "lignes_sans_etiquette": sans_etiquette,
        "entrees_sha256": {str(chemin): empreinte(chemin) for chemin in entrees},
    }
    ecrire_texte(sortie / "rapport_reference.json", json.dumps(rapport, ensure_ascii=False, indent=2) + "\n")
    ecrire_sommes(sortie, ("rapport_reference.json", "reference_dev.tsv"))
    print(json.dumps({"total": total, "par_langue": par_langue}, ensure_ascii=False, indent=2))


# --------------------------------------------------------------------------- chargement pour les mesures

def charger_reference(chemin):
    """Occurrences de reference_dev.tsv, dans l'ordre du fichier."""
    occurrences = OrderedDict()
    for ligne in lire_tsv(chemin, COLONNES_REFERENCE):
        o = occurrences.setdefault(ligne["occurrence"], {
            "occurrence": ligne["occurrence"], "langue": ligne["langue"], "categorie": ligne["categorie"],
            "lemme": ligne["lemme"], "texte": ligne["texte"], "classe": ligne["classe"],
            "marque_m": ligne["marque_m"], "exclue": ligne["exclue_x"] == "oui", "sens": OrderedDict(),
        })
        if ligne["sens"] in o["sens"]:
            raise Erreur(f"{chemin} : couple en double ({ligne['occurrence']}, {ligne['sens']})")
        if ligne["langue"] not in LANGUES:
            raise Erreur(f"{chemin} : langue inconnue « {ligne['langue']} »")
        if not o["exclue"] and ligne["etiquette_finale"] not in ETIQUETTES_SENS:
            raise Erreur(f"{chemin} : étiquette finale inadmise ({ligne['occurrence']}, {ligne['sens']})")
        o["sens"][ligne["sens"]] = ligne
    return occurrences


def entier(valeur, quoi):
    if not (valeur.isascii() and valeur.isdigit()):
        raise Erreur(f"entier attendu pour {quoi}, lu « {valeur} »")
    return int(valeur)


def booleen_01(valeur, quoi):
    if valeur not in ("0", "1"):
        raise Erreur(f"0 ou 1 attendu pour {quoi}, lu « {valeur} »")
    return int(valeur)


def oui_non(valeur, quoi):
    if valeur not in ("oui", "non"):
        raise Erreur(f"oui ou non attendu pour {quoi}, lu « {valeur} »")
    return valeur == "oui"


def charger_classements(chemin, reference):
    """classements.tsv (§ 6), contrôlé contre la référence et contre les ordres définis au § 2."""
    par_occurrence = OrderedDict()
    for ligne in lire_tsv(chemin, COLONNES_CLASSEMENTS):
        occurrence, sens = ligne["occurrence"], ligne["sens"]
        if occurrence not in reference:
            raise Erreur(f"{chemin} : occurrence absente de la référence : {occurrence}")
        groupe = par_occurrence.setdefault(occurrence, OrderedDict())
        if sens in groupe:
            raise Erreur(f"{chemin} : couple en double ({occurrence}, {sens})")
        groupe[sens] = ligne

    resultat = OrderedDict()
    for occurrence, ref in reference.items():
        if ref["exclue"]:
            continue  # § 3 : occurrence X non évaluée
        lignes = par_occurrence.get(occurrence)
        if lignes is None:
            raise Erreur(f"{chemin} : aucun classement pour l'occurrence évaluée {occurrence}")
        if set(lignes) != set(ref["sens"]):
            raise Erreur(f"{chemin} : sens classés différents des sens annotés pour {occurrence} : "
                         f"{sorted(set(lignes) ^ set(ref['sens']))[:5]}")
        classes = {}
        for sens, ligne in lignes.items():
            ou = f"({occurrence}, {sens})"
            if ligne["langue"] != ref["langue"]:
                raise Erreur(f"{chemin} : langue différente de la référence {ou}")
            if ligne["cat"] != CATEGORIES.get(ref["categorie"], ref["categorie"]):
                raise Erreur(f"{chemin} : catégorie différente de la référence {ou}")
            classes[sens] = {
                "noeud": ligne["noeud_k"], "cle_b2": ligne["cle_b2"],
                "fondement": booleen_01(ligne["fondement"], f"fondement {ou}"),
                "groupe": oui_non(ligne["groupe_tete_b2"], f"groupe_tete_b2 {ou}"),
                "taille": ligne["taille_groupe_tete_b2"],
            }
            for politique in POLITIQUES_ORDRE:
                classes[sens]["rang_" + politique] = entier(ligne["rang_" + politique], f"rang_{politique} {ou}")
                classes[sens]["tete_" + politique] = oui_non(ligne["tete_" + politique], f"tete_{politique} {ou}")
        verifier_ordres(chemin, occurrence, classes)
        resultat[occurrence] = classes
    return resultat


def verifier_ordres(chemin, occurrence, classes):
    """§ 2 : B2 = (clé, nœud), B2-f = (fondement, clé, nœud), B3 = nœud ; on vérifie ce que ces définitions imposent.

    L'ordre standard des termes Prolog n'est pas recalculé : B3 en tient lieu, et la clé reste un texte opaque.
    """
    n = len(classes)
    ordres = {}
    for politique in POLITIQUES_ORDRE:
        ordre = sorted(classes.values(), key=lambda c: c["rang_" + politique])
        if [c["rang_" + politique] for c in ordre] != list(range(1, n + 1)):
            raise Erreur(f"{chemin} : rang_{politique} n'est pas un ordre total 1..{n} pour {occurrence}")
        if any(c["tete_" + politique] != (c["rang_" + politique] == 1) for c in classes.values()):
            raise Erreur(f"{chemin} : tete_{politique} incohérent avec rang_{politique} pour {occurrence}")
        ordres[politique] = ordre
    b2 = ordres["b2"]
    # Les sens de même clé sont contigus dans B2, et départagés par l'ordre du nœud (celui de B3).
    blocs = [c["cle_b2"] for i, c in enumerate(b2) if i == 0 or c["cle_b2"] != b2[i - 1]["cle_b2"]]
    if len(blocs) != len(set(blocs)):
        raise Erreur(f"{chemin} : rang_b2 sépare des sens de même cle_b2 pour {occurrence}")
    for a, b in zip(b2, b2[1:]):
        if a["cle_b2"] == b["cle_b2"] and a["noeud"] != b["noeud"] and a["rang_b3"] > b["rang_b3"]:
            raise Erreur(f"{chemin} : ex æquo de B2 non départagés dans l'ordre du nœud pour {occurrence}")
    # B2-f est B2 précédé du fondement : tri stable de B2 par fondement.
    if [c["rang_b2"] for c in ordres["b2f"]] != [c["rang_b2"] for c in sorted(b2, key=lambda c: c["fondement"])]:
        raise Erreur(f"{chemin} : rang_b2f n'est pas l'ordre (fondement, clé, nœud) pour {occurrence}")
    # § 2 : le groupe de tête de B2 est l'ensemble des ex æquo (même clé) du sens de rang 1.
    attendus = {s for s, c in classes.items() if c["cle_b2"] == b2[0]["cle_b2"]}
    if attendus != {s for s, c in classes.items() if c["groupe"]}:
        raise Erreur(f"{chemin} : groupe_tete_b2 incohérent avec cle_b2 pour {occurrence}")
    if any(entier(classes[s]["taille"], f"taille_groupe_tete_b2 {occurrence}") != len(attendus) for s in attendus):
        raise Erreur(f"{chemin} : taille_groupe_tete_b2 incohérente pour {occurrence}")


def tete(classes, politique):
    return next(s for s, c in classes.items() if c["rang_" + politique] == 1)


# --------------------------------------------------------------------------- feuilles-typage (§ 5)

def choisir_couples_a_typer(reference, classements):
    """§ 5 : couples N en tête de B2 ou de B3, plus 20 % des autres couples N des mêmes occurrences.

    Le tirage et l'ordre sont faits par langue (une feuille par langue) ; 20 % est arrondi au plus proche (moitié vers
    le haut).
    """
    choisis = {langue: [] for langue in LANGUES}
    autres = {langue: [] for langue in LANGUES}
    for occurrence, classes in classements.items():
        ref = reference[occurrence]
        etiquettes = {s: ligne["etiquette_finale"] for s, ligne in ref["sens"].items()}
        tetes = {p: tete(classes, p) for p in ("b2", "b3")}
        en_tete = {s for s in tetes.values() if etiquettes[s] == "N"}
        if not en_tete:
            continue
        for sens, etiquette in etiquettes.items():
            if etiquette != "N":
                continue
            couple = {"langue": ref["langue"], "occurrence": occurrence, "sens": sens,
                      "en_tete_b2": "oui" if sens == tetes["b2"] else "non",
                      "en_tete_b3": "oui" if sens == tetes["b3"] else "non",
                      "controle": "non"}
            (choisis if sens in en_tete else autres)[ref["langue"]].append(couple)
    for langue in LANGUES:
        effectif = (len(autres[langue]) * PART_CONTROLE + 50) // 100
        tires = sorted(autres[langue], key=lambda c: rang_hache(GRAINE, "tirage", c["occurrence"], c["sens"]))
        for couple in tires[:effectif]:
            couple["controle"] = "oui"
            choisis[langue].append(couple)
        choisis[langue].sort(key=lambda c: rang_hache(GRAINE, "ordre", c["occurrence"], c["sens"]))
    return choisis


def cmd_feuilles_typage(args):
    reference = charger_reference(args.reference)
    classements = charger_classements(args.classements, reference)
    choisis = choisir_couples_a_typer(reference, classements)
    sortie = Path(args.sortie)
    cle, resume = [], {}
    for langue in LANGUES:
        feuille = []
        sans_description = 0
        for numero, couple in enumerate(choisis[langue], start=1):
            ref = reference[couple["occurrence"]]
            ligne = ref["sens"][couple["sens"]]
            if not ligne["texte"]:
                raise Erreur(f"texte absent de la référence pour {couple['occurrence']} : la feuille est impossible")
            # § 5 : identifiant opaque ; ni rang, ni politique, ni nœud, ni notation, ni identifiant interne.
            identifiant = f"TYP-{langue}-{numero:03d}"
            glose = ligne["glose_wordnet_ou_libelle"]
            definitions = ligne["definitions_wiktionnaire_entrees_liees"]
            if not definitions and (not glose or glose.startswith("(")):
                sans_description += 1
            feuille.append({
                "identifiant": identifiant, "texte": ligne["texte"], "lemme": ligne["lemme"],
                "categorie": ligne["categorie"], "lemmes_en": ligne["lemmes_en"], "lemmes_fr": ligne["lemmes_fr"],
                "glose_wordnet_ou_libelle": glose,
                "definitions_wiktionnaire_entrees_liees": definitions,
                "etiquette_finale": ligne["etiquette_finale"], "etiquette_E1_E2_E3": "", "justification": "",
            })
            cle.append(dict(couple, identifiant=identifiant))
        ecrire_tsv(sortie / "feuilles" / f"typage_{langue}.tsv", COLONNES_FEUILLE_TYPAGE, feuille)
        resume[langue] = {
            "couples": len(feuille),
            "en_tete": sum(1 for c in choisis[langue] if c["controle"] == "non"),
            "controle": sum(1 for c in choisis[langue] if c["controle"] == "oui"),
            "sans_glose_ni_definition": sans_description,
        }
    ecrire_tsv(sortie / "cle" / "typage_cle.tsv", COLONNES_CLE_TYPAGE, cle)
    noms = [f"feuilles/typage_{langue}.tsv" for langue in LANGUES] + ["cle/typage_cle.tsv"]
    ecrire_sommes(sortie, noms)
    print(json.dumps({"graine": GRAINE, "feuilles": resume}, ensure_ascii=False, indent=2))


# --------------------------------------------------------------------------- typage-final (§ 5, règle du § 3)

def lire_cle(chemin):
    cle = OrderedDict()
    for ligne in lire_tsv(chemin, COLONNES_CLE_TYPAGE):
        identifiant = ligne["identifiant"]
        if identifiant in cle:
            raise Erreur(f"{chemin} : identifiant en double {identifiant}")
        if ligne["langue"] not in LANGUES:
            raise Erreur(f"{chemin} : langue inconnue « {ligne['langue']} »")
        cle[identifiant] = ligne
    return cle


def lire_typage_annotateur(chemins, cle):
    """Feuilles de typage remplies d'un annotateur : elles couvrent exactement les identifiants de la clé."""
    lignes = {}
    for chemin in chemins:
        for ligne in lire_tsv(chemin, COLONNES_FEUILLE_TYPAGE):
            identifiant = ligne["identifiant"]
            if identifiant not in cle:
                raise Erreur(f"{chemin} : identifiant absent de la clé : {identifiant}")
            if identifiant in lignes:
                raise Erreur(f"{chemin} : typage en double pour {identifiant}")
            if ligne["etiquette_E1_E2_E3"] not in TYPES_E:  # § 5 : E1, E2 ou E3
                raise Erreur(f"{chemin} : typage inadmis « {ligne['etiquette_E1_E2_E3']} » pour {identifiant}")
            if not ligne["justification"].strip():  # § 5 : « avec une justification d'une ligne »
                raise Erreur(f"{chemin} : justification absente pour {identifiant}")
            lignes[identifiant] = ligne
    manquants = [i for i in cle if i not in lignes]
    if manquants:
        raise Erreur(f"{', '.join(map(str, chemins))} : {len(manquants)} couples sans typage, ex. {manquants[:5]}")
    return lignes


def kappa_cohen(paires):
    """§ 5 : accord brut et kappa de Cohen ; kappa indéfini (None) si l'accord attendu vaut 1."""
    n = len(paires)
    observe = Fraction(sum(1 for a, b in paires if a == b), n)
    attendu = sum((Fraction(sum(1 for a, _ in paires if a == t), n) * Fraction(sum(1 for _, b in paires if b == t), n)
                   for t in TYPES_E), Fraction(0))
    kappa = None if attendu == 1 else (observe - attendu) / (1 - attendu)
    return {
        "couples": n, "accords": int(observe * n),
        "accord_brut": float(observe), "accord_brut_exact": f"{observe.numerator}/{observe.denominator}",
        "kappa": None if kappa is None else float(kappa),
        "kappa_exact": None if kappa is None else f"{kappa.numerator}/{kappa.denominator}",
    }


def cmd_typage_final(args):
    cle = lire_cle(args.cle)
    a1 = lire_typage_annotateur(args.annotateur_1, cle)
    a2 = lire_typage_annotateur(args.annotateur_2, cle)
    for identifiant in cle:
        for colonne in COLONNES_STABLES_TYPAGE:
            if a1[identifiant][colonne] != a2[identifiant][colonne]:
                raise Erreur(f"colonne « {colonne} » différente entre annotateurs pour {identifiant}")

    decisions = {}
    for ligne in lire_tsv(args.decision, ("identifiant", "etiquette_finale")):
        identifiant = ligne["identifiant"]
        if identifiant not in cle:
            raise Erreur(f"{args.decision} : décision sur un identifiant absent de la clé : {identifiant}")
        if identifiant in decisions:
            raise Erreur(f"{args.decision} : décision en double pour {identifiant}")
        if ligne["etiquette_finale"] not in TYPES_E:
            raise Erreur(f"{args.decision} : décision inadmise « {ligne['etiquette_finale']} » pour {identifiant}")
        decisions[identifiant] = ligne["etiquette_finale"]

    # § 3, repris au § 5 : accord, sinon décision ; chaque désaccord est décidé, chaque décision porte sur un désaccord.
    typages = {i: (a1[i]["etiquette_E1_E2_E3"], a2[i]["etiquette_E1_E2_E3"]) for i in cle}
    sans_decision = [i for i, (x, y) in typages.items() if x != y and i not in decisions]
    if sans_decision:
        raise Erreur(f"{len(sans_decision)} désaccords sans décision de phase 2, ex. {sans_decision[:5]}")
    sans_desaccord = [i for i in decisions if typages[i][0] == typages[i][1]]
    if sans_desaccord:
        raise Erreur(f"{len(sans_desaccord)} décisions sans désaccord, ex. {sans_desaccord[:5]}")

    lignes = [{"identifiant": i, "langue": cle[i]["langue"], "typage_1": x, "typage_2": y,
               "typage_final": decisions.get(i, x), "origine": "arbitrage" if i in decisions else "accord"}
              for i, (x, y) in typages.items()]
    par_langue = {}
    for langue in LANGUES:
        paires = [typages[i] for i in cle if cle[i]["langue"] == langue]
        par_langue[langue] = kappa_cohen(paires) if paires else {"couples": 0}

    sortie = Path(args.sortie)
    ecrire_tsv(sortie / "typage_final.tsv", COLONNES_TYPAGE_FINAL, lignes)
    entrees = [args.cle, *args.annotateur_1, *args.annotateur_2, args.decision]
    rapport = {"par_langue": par_langue, "desaccords": len(decisions),
               "entrees_sha256": {str(c): empreinte(c) for c in entrees}}
    ecrire_texte(sortie / "rapport_typage.json", json.dumps(rapport, ensure_ascii=False, indent=2) + "\n")
    ecrire_sommes(sortie, ("rapport_typage.json", "typage_final.tsv"))
    print(json.dumps({"par_langue": par_langue}, ensure_ascii=False, indent=2))


# --------------------------------------------------------------------------- mesurer (§ 4)

def textes_des_occurrences(reference, classements):
    """Unité du bootstrap (§ 4) : le texte, colonne « texte » de la référence, marques d'occurrence retirées."""
    resultat = {}
    for occurrence in classements:
        nu = reference[occurrence]["texte"].replace("⟦", "").replace("⟧", "")
        if not nu:
            raise Erreur(f"texte absent de la référence pour {occurrence}")
        resultat[occurrence] = nu
    return resultat


def part_tete(etiquettes_tete, admises):
    """Part (exacte) des sens de tête dont l'étiquette est dans « admises » ; plusieurs têtes : espérance (§ 2)."""
    return Fraction(sum(1 for e in etiquettes_tete if e in admises), len(etiquettes_tete))


METRIQUES_TETE = (("a_strict", ("A",)), ("a_indulgent", ("A", "P")), ("n", ("N",)), ("i", ("I",)))


def valeurs_occurrence(ref, classes):
    """§ 4 : valeurs d'une occurrence pour chaque politique et métrique."""
    etiquettes = {s: ligne["etiquette_finale"] for s, ligne in ref["sens"].items()}
    tetes = {
        "B0": list(etiquettes.values()),  # § 2 : espérance exacte sur tous les ordres
        "B2": [etiquettes[tete(classes, "b2")]],  # ex æquo départagés par l'ordre du nœud, comme le noyau
        "B2_esperance": [etiquettes[s] for s, c in classes.items() if c["groupe"]],  # § 2 : moyenne du groupe
        "B2_f": [etiquettes[tete(classes, "b2f")]],  # § 2 : indicatif, pas l'ordre du noyau
        "B3": [etiquettes[tete(classes, "b3")]],
    }
    valeurs = {(p, m): part_tete(t, admises) for p, t in tetes.items() for m, admises in METRIQUES_TETE}
    # § 4 : abstention, oracle (au moins un sens A), part M.
    valeurs[("-", "abstention_b2")] = Fraction(int(all(c["groupe"] for c in classes.values())))
    valeurs[("-", "oracle_a")] = Fraction(int("A" in etiquettes.values()))
    valeurs[("-", "part_m")] = Fraction(int(ref["marque_m"] == "oui"))
    return valeurs


def percentile(tries, q):
    """Percentile par interpolation linéaire entre les deux rangs voisins."""
    position = (len(tries) - 1) * q
    bas = int(position)
    haut = min(bas + 1, len(tries) - 1)
    return tries[bas] + (tries[haut] - tries[bas]) * (position - bas)


def bootstrap(unites, etiquette_groupe):
    """§ 4 : bootstrap par texte. unites : liste de (texte, {métrique: Fraction}), une par occurrence.

    Rend {métrique: {valeur exacte, ic95}}. Les textes sont rééchantillonnés avec remise ; la statistique est le
    rapport somme des valeurs / nombre d'occurrences tirées.
    """
    textes = sorted({t for t, _ in unites})
    rang = {t: i for i, t in enumerate(textes)}
    effectifs = [0] * len(textes)
    metriques = list(unites[0][1])
    sommes = {m: [0.0] * len(textes) for m in metriques}
    for texte, valeurs in unites:
        effectifs[rang[texte]] += 1
        for m in metriques:
            sommes[m][rang[texte]] += float(valeurs[m])
    generateur = random.Random(f"{GRAINE_BOOTSTRAP}:{etiquette_groupe}")
    indices = range(len(textes))
    tirages = {m: [] for m in metriques}
    for _ in range(TIRAGES):
        echantillon = generateur.choices(indices, k=len(textes))
        total = sum(map(effectifs.__getitem__, echantillon))
        for m in metriques:
            tirages[m].append(sum(map(sommes[m].__getitem__, echantillon)) / total)
    resultat = {}
    for m in metriques:
        exacte = sum((v[m] for _, v in unites), Fraction(0)) / len(unites)
        tries = sorted(tirages[m])
        resultat[m] = {"exact": f"{exacte.numerator}/{exacte.denominator}", "valeur": float(exacte),
                       "ic95": [percentile(tries, 0.025), percentile(tries, 0.975)]}
    return resultat


def mesures_par_langue(reference, classements, textes):
    resultat = {}
    for langue in LANGUES:
        occurrences = [o for o in classements if reference[o]["langue"] == langue]
        if not occurrences:
            continue
        valeurs = {o: valeurs_occurrence(reference[o], classements[o]) for o in occurrences}
        groupes = [("ensemble", "ensemble", occurrences)]
        for categorie in sorted({reference[o]["categorie"] for o in occurrences}):
            groupes.append(("categorie", categorie, [o for o in occurrences if reference[o]["categorie"] == categorie]))
        for classe in CLASSES:
            choisies = [o for o in occurrences if reference[o]["classe"] == classe]
            if choisies:
                groupes.append(("classe", classe, choisies))
        resultat[langue] = []
        for dimension, nom, choisies in groupes:
            mesures = bootstrap([(textes[o], valeurs[o]) for o in choisies], f"{langue}:{dimension}:{nom}")
            politiques = OrderedDict()
            for (politique, metrique), valeur in mesures.items():
                politiques.setdefault(politique, OrderedDict())[metrique] = valeur
            globales = politiques.pop("-")
            resultat[langue].append({
                "dimension": dimension, "valeur": nom, "occurrences": len(choisies),
                "textes": len({textes[o] for o in choisies}), "politiques": politiques, **globales,
            })
    return resultat


def charger_typage(chemin_typage, chemin_cle, reference, classements):
    """typage_final.tsv rapporté aux couples par la clé ; la clé doit être celle de ces données (§ 5)."""
    cle = lire_cle(chemin_cle)
    attendus = {tuple(c[k] for k in COLONNES_CLE_TYPAGE[1:])
                for couples in choisir_couples_a_typer(reference, classements).values() for c in couples}
    lus = {tuple(c[k] for k in COLONNES_CLE_TYPAGE[1:]) for c in cle.values()}
    if attendus != lus or len(lus) != len(cle):
        raise Erreur(f"{chemin_cle} : la clé ne correspond pas à la référence et aux classements fournis, "
                     f"ex. {sorted(attendus ^ lus)[:3]}")
    types = {}
    for ligne in lire_tsv(chemin_typage, COLONNES_TYPAGE_FINAL):
        identifiant = ligne["identifiant"]
        if identifiant not in cle:
            raise Erreur(f"{chemin_typage} : identifiant absent de la clé : {identifiant}")
        if identifiant in types:
            raise Erreur(f"{chemin_typage} : typage en double pour {identifiant}")
        if ligne["typage_final"] not in TYPES_E:
            raise Erreur(f"{chemin_typage} : typage inadmis « {ligne['typage_final']} » pour {identifiant}")
        types[identifiant] = ligne["typage_final"]
    manquants = [i for i in cle if i not in types]
    if manquants:
        raise Erreur(f"{len(manquants)} couples de la clé sans typage, ex. {manquants[:5]}")
    return {(ligne["occurrence"], ligne["sens"]): (types[i], ligne) for i, ligne in cle.items()}


def repartition(reference, textes, couples, etiquette_groupe):
    """Répartition E1/E2/E3 de couples (occurrence, type), par portée ; intervalles par texte (§ 4)."""
    resultat = {}
    for portee in ("ensemble",) + LANGUES:
        unites = []
        for occurrence, type_e in couples:
            if portee != "ensemble" and reference[occurrence]["langue"] != portee:
                continue
            valeurs = {t: Fraction(int(type_e == t)) for t in TYPES_E}
            valeurs["E2+E3"] = valeurs["E2"] + valeurs["E3"]
            unites.append((textes[occurrence], valeurs))
        if not unites:
            resultat[portee] = {"couples": 0}
            continue
        resultat[portee] = {
            "couples": len(unites),
            "effectifs": {t: int(sum(v[t] for _, v in unites)) for t in TYPES_E},
            "parts": bootstrap(unites, f"{etiquette_groupe}:{portee}"),
        }
    return resultat


def mesures_typage(reference, classements, textes, typage):
    """§ 1 et § 5 : répartition E1/E2/E3 des N@1 de B2 et de B3, des couples de contrôle, et règle indicative."""
    resultat = {}
    for politique in ("B2", "B3"):
        colonne = "en_tete_" + politique.lower()
        couples = []
        for occurrence, classes in classements.items():
            sens = tete(classes, politique.lower())
            if reference[occurrence]["sens"][sens]["etiquette_finale"] != "N":
                continue
            entree = typage.get((occurrence, sens))
            if entree is None or entree[1][colonne] != "oui":
                raise Erreur(f"clé de typage incohérente : ({occurrence}, {sens}) est N@1 de {politique}")
            couples.append((occurrence, entree[0]))
        resultat[politique] = repartition(reference, textes, couples, f"typage:{politique}")
        for portee in resultat[politique].values():
            if portee["couples"]:  # § 1 : E2 + E3 < 30 % des N@1
                portee["e2_e3_sous_30_pour_cent"] = Fraction(portee["parts"]["E2+E3"]["exact"]) < SEUIL_E2_E3
    # § 5 : tirage de contrôle des autres couples N.
    controle = [(occurrence, type_e) for (occurrence, _), (type_e, c) in typage.items() if c["controle"] == "oui"]
    resultat["controle"] = repartition(reference, textes, controle, "typage:controle")
    return resultat


def pourcent(mesure):
    bas, haut = mesure["ic95"]
    return f"{100 * mesure['valeur']:.1f} [{100 * bas:.1f} ; {100 * haut:.1f}]"


def rediger(resultats):
    lignes = ["# Diagnostic X7.1 : résultats", "",
              "Mesures sur des données de développement. Valeurs en pourcentage, avec l'intervalle descriptif à 95 % "
              f"(bootstrap par texte, {resultats['bootstrap']['tirages']} tirages, graine "
              f"`{resultats['bootstrap']['graine']}`, suivie du nom du groupe).", "", "## Limites", ""]
    lignes += [f"- {limite}" for limite in resultats["limites"]]
    lignes += ["", "## Référence", "",
               f"Occurrences évaluées : {resultats['reference']['occurrences_evaluees']} ; exclues (X) : "
               f"{resultats['reference']['occurrences_exclues_x']}.", "", resultats["b1"], ""]
    noms = {"B0": "B0 (aléatoire)", "B2": "B2", "B2_esperance": "B2, espérance ex æquo",
            "B2_f": "B2-f (indicatif)", "B3": "B3"}
    for langue, groupes in resultats["mesures"].items():
        lignes += [f"## Langue : {langue}", ""]
        for g in groupes:
            titre = {"ensemble": "Ensemble", "categorie": "Catégorie ", "classe": "Classe "}[g["dimension"]]
            titre += "" if g["dimension"] == "ensemble" else g["valeur"]
            lignes += [f"### {titre} ({g['occurrences']} occurrences, {g['textes']} textes)", "",
                       f"Abstention de B2 : {pourcent(g['abstention_b2'])}. Oracle (au moins un sens A) : "
                       f"{pourcent(g['oracle_a'])}. Part M : {pourcent(g['part_m'])}.", "",
                       "| Politique | A@1 strict | A@1 indulgent | N@1 | I@1 |", "|---|---|---|---|---|"]
            for politique, nom in noms.items():
                m = g["politiques"][politique]
                lignes.append("| " + " | ".join([nom] + [pourcent(m[k]) for k, _ in METRIQUES_TETE]) + " |")
            lignes.append("")
    lignes += ["## Typage des erreurs", ""]
    if resultats["typage"] is None:
        lignes += ["Aucun typage arbitré fourni : la répartition E1/E2/E3 et la règle E2+E3 < 30 % ne sont pas "
                   "évaluées.", ""]
    else:
        lignes += ["| Couples typés | Portée | Effectif | E1 | E2 | E3 | E2+E3 | E2+E3 < 30 % |",
                   "|---|---|---|---|---|---|---|---|"]
        titres = {"B2": "N@1 de B2", "B3": "N@1 de B3", "controle": "Contrôle (autres couples N)"}
        for groupe, portees in resultats["typage"].items():
            for portee, r in portees.items():
                if r["couples"] == 0:
                    lignes.append(f"| {titres[groupe]} | {portee} | 0 | | | | | sans objet |")
                    continue
                cellules = [f"{r['effectifs'][t]} : {pourcent(r['parts'][t])}" for t in TYPES_E]
                cellules.append(pourcent(r["parts"]["E2+E3"]))
                seuil = r.get("e2_e3_sous_30_pour_cent")
                cellules.append("sans objet" if seuil is None else ("oui" if seuil else "non"))
                lignes.append("| " + " | ".join([titres[groupe], portee, str(r["couples"])] + cellules) + " |")
        lignes += ["", "Règle de l'étude (§ 1), à titre indicatif seulement : si E2+E3 < 30 % des N@1 de B2, la "
                   "priorité va à l'inventaire et à l'alignement de K. Elle oriente l'ordre des travaux, elle ne "
                   "tranche pas.", ""]
    return "\n".join(lignes)


def cmd_mesurer(args):
    if bool(args.typage) != bool(args.cle):
        raise Erreur("--typage et --cle vont ensemble")
    reference = charger_reference(args.reference)
    classements = charger_classements(args.classements, reference)
    if not classements:
        raise Erreur("aucune occurrence à évaluer")
    textes = textes_des_occurrences(reference, classements)
    typage = None
    if args.typage:
        types = charger_typage(args.typage, args.cle, reference, classements)
        typage = mesures_typage(reference, classements, textes, types)
    entrees = [args.reference, args.classements] + ([args.typage, args.cle] if args.typage else [])
    resultats = {
        "specification": "docs/mesures/SEL_X7_1_DIAGNOSTIC.md",
        "limites": list(LIMITES),
        "bootstrap": {"graine": GRAINE_BOOTSTRAP, "tirages": TIRAGES, "percentiles": [2.5, 97.5], "unite": "texte"},
        "entrees_sha256": {Path(c).name: empreinte(c) for c in entrees},
        "reference": {
            "occurrences_evaluees": len(classements),
            "occurrences_exclues_x": sum(1 for o in reference.values() if o["exclue"]),
        },
        "b1": NOTE_B1,
        "mesures": mesures_par_langue(reference, classements, textes),
        "typage": typage,
    }
    sortie = Path(args.sortie)
    ecrire_texte(sortie / "resultats.json", json.dumps(resultats, ensure_ascii=False, indent=2) + "\n")
    ecrire_texte(sortie / "RESULTATS_X7_1.md", rediger(resultats))
    ecrire_sommes(sortie, ("RESULTATS_X7_1.md", "resultats.json"))
    print(f"écrit : {sortie / 'resultats.json'}, {sortie / 'RESULTATS_X7_1.md'}, {sortie / 'SHA256SUMS'}")


# --------------------------------------------------------------------------- ligne de commande

def analyser(argv):
    analyseur = argparse.ArgumentParser(description="Évaluateur du diagnostic X7.1 (indépendant du moteur).")
    sous = analyseur.add_subparsers(dest="commande", required=True)

    p = sous.add_parser("reference", help="étiquettes finales (§ 3)")
    p.add_argument("--campagne", nargs=2, action="append", required=True,
                   metavar=("ANNOTATIONS", "ARBITRAGE"),
                   help="dossier des annotations (annotateur_1/, annotateur_2/) et dossier de l'arbitrage ; répétable")
    p.add_argument("--sortie", required=True, help="dossier de sortie")
    p.set_defaults(fonction=cmd_reference)

    p = sous.add_parser("feuilles-typage", help="feuilles de typage à l'aveugle (§ 5)")
    p.add_argument("--reference", required=True)
    p.add_argument("--classements", required=True)
    p.add_argument("--sortie", required=True, help="dossier de sortie (feuilles/, cle/)")
    p.set_defaults(fonction=cmd_feuilles_typage)

    p = sous.add_parser("typage-final", help="fusion des typages et de l'arbitrage (§ 5)")
    p.add_argument("--cle", required=True, help="clé des feuilles de typage (typage_cle.tsv)")
    p.add_argument("--annotateur-1", nargs="+", required=True, help="feuilles remplies (typage_fr.tsv typage_en.tsv)")
    p.add_argument("--annotateur-2", nargs="+", required=True, help="feuilles remplies (typage_fr.tsv typage_en.tsv)")
    p.add_argument("--decision", required=True, help="phase2_decision.tsv (identifiant, etiquette_finale)")
    p.add_argument("--sortie", required=True)
    p.set_defaults(fonction=cmd_typage_final)

    p = sous.add_parser("mesurer", help="mesures du § 4 et typage des erreurs")
    p.add_argument("--reference", required=True)
    p.add_argument("--classements", required=True)
    p.add_argument("--typage", help="typage_final.tsv produit par typage-final")
    p.add_argument("--cle", help="clé des feuilles de typage (typage_cle.tsv)")
    p.add_argument("--sortie", required=True)
    p.set_defaults(fonction=cmd_mesurer)
    return analyseur.parse_args(argv)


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
