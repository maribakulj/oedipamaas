#!/usr/bin/env python3
"""Vérifie localement un dossier de sortie du relais Colab (outils/colab/README.md, §§ 1 et 2).

Bibliothèque standard seulement (README, § 4). Contrôle la présence et le schéma de manifeste.json et de mesures.json,
les tailles et les sha256, et signale tout fichier manquant ou en trop. Code de sortie 0 si conforme, 1 sinon. Une entrée
malformée donne une ligne « ÉCART : … », jamais une trace Python (README, § 2).

Usage : python3 outils/colab/verifier_sortie.py DOSSIER
"""
import argparse
import datetime
import hashlib
import json
import math
import re
import sys
import unicodedata
from pathlib import Path

FORMAT = 1  # README, § 2
MANIFESTE = "manifeste.json"
MESURES = "mesures.json"
PRODUITS = ("modele.pt", MESURES)  # les fichiers que le manifeste doit lister (README, § 2)
NOM_MAX_OCTETS = 255  # longueur maximale d'un nom de fichier ; au-delà, l'entrée est malformée (README, § 2)


def est_entier(v):
    return isinstance(v, int) and not isinstance(v, bool)


def est_nombre(v):
    """Un nombre fini, représentable en flottant : ni NaN, ni Infinity, ni entier démesuré (README, § 2)."""
    if est_entier(v):
        return abs(v) <= sys.float_info.max  # comparaison exacte, sans conversion
    return isinstance(v, float) and math.isfinite(v)


def est_texte(v):
    return isinstance(v, str) and v != ""


def lisible(texte):
    """Le texte sur une seule ligne affichable : sauts de ligne, contrôles et surrogates sont échappés, pour qu'un nom ou
    une valeur ne puisse ni casser l'affichage ni imiter une ligne de synthèse (README, § 2)."""
    return "".join(c if c.isprintable() or unicodedata.category(c) == "Zs"
                   else c.encode("unicode_escape").decode("ascii") for c in texte)


def controler_valeurs(nom, contenu, ecarts):
    """À toute profondeur, ni surrogate isolé, ni nombre non fini ou démesuré (README, § 2). Sans récursion."""
    for champ, valeur in contenu.items():
        defauts, pile = set(), [champ, valeur]
        while pile:
            v = pile.pop()
            if isinstance(v, dict):
                pile.extend(v.keys())
                pile.extend(v.values())
            elif isinstance(v, list):
                pile.extend(v)
            elif isinstance(v, str):
                if any("\ud800" <= c <= "\udfff" for c in v):
                    defauts.add("surrogate isolé")
            elif (est_entier(v) or isinstance(v, float)) and not est_nombre(v):
                defauts.add("nombre non fini ou démesuré")
        for defaut in sorted(defauts):
            ecarts.append(f"{nom} : champ « {champ[:80]} » : {defaut}")


def lire_objet(chemin, ecarts):
    """L'objet JSON du fichier, ou None après avoir signalé l'écart."""
    if chemin.is_symlink():
        return None  # déjà signalé par controler_liens
    if not chemin.is_file():
        ecarts.append(f"{chemin.name} : fichier manquant")
        return None
    try:
        contenu = json.loads(chemin.read_text(encoding="utf-8"))
    except RecursionError:
        ecarts.append(f"{chemin.name} : JSON illisible (imbrication trop profonde)")
        return None
    except (OSError, ValueError) as erreur:  # UnicodeDecodeError est une ValueError
        ecarts.append(f"{chemin.name} : JSON illisible ({erreur})")
        return None
    if not isinstance(contenu, dict):
        ecarts.append(f"{chemin.name} : un objet JSON est attendu")
        return None
    controler_valeurs(chemin.name, contenu, ecarts)
    return contenu


def controler_liens(dossier, ecarts):
    """Aucun lien symbolique dans le dossier, listé ou non (README, § 2)."""
    for chemin in sorted(dossier.iterdir()):
        if chemin.is_symlink():
            ecarts.append(f"{chemin.name} : lien symbolique refusé")


def controler_champs(nom, objet, regles, ecarts):
    for champ, (valide, attendu) in regles.items():
        if champ not in objet:
            ecarts.append(f"{nom} : champ « {champ} » absent")
        elif not valide(objet[champ]):
            ecarts.append(f"{nom} : champ « {champ} » invalide ({attendu} attendu)")


def commit_valide(v):
    """Exactement 40 caractères hexadécimaux minuscules (README, § 2)."""
    return isinstance(v, str) and re.fullmatch(r"[0-9a-f]{40}", v) is not None


def horodatage_valide(v):
    """Strictement AAAA-MM-JJTHH:MM:SSZ, en chiffres ASCII, et une date qui existe (README, § 2)."""
    lu = isinstance(v, str) and re.fullmatch(r"([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})Z", v)
    if not lu:
        return False
    try:
        datetime.datetime(*map(int, lu.groups()))
    except ValueError:
        return False
    return True


def nom_simple(nom):
    """Un simple nom de fichier du dossier : ni séparateur, ni « .. », ni le manifeste lui-même (README, § 2)."""
    if not est_texte(nom) or nom in (".", MANIFESTE) or ".." in nom or any(c in nom for c in "/\\\0"):
        return False
    try:
        return len(nom.encode("utf-8")) <= NOM_MAX_OCTETS
    except UnicodeEncodeError:  # surrogate isolé
        return False


def controler_manifeste(manifeste, ecarts):
    """Schéma du manifeste (README, § 2). Rend les entrées bien formées de « fichiers », par nom."""
    controler_champs(MANIFESTE, manifeste, {
        "format": (lambda v: est_entier(v) and v == FORMAT, f"la version {FORMAT}"),
        "commit": (commit_valide, "40 caractères hexadécimaux minuscules"),
        "horodatage_utc": (horodatage_valide, "AAAA-MM-JJTHH:MM:SSZ"),
        "peripherique": (lambda v: v in ("cpu", "cuda"), "cpu ou cuda"),
        "gpu": (lambda v: v is None or est_texte(v), "un nom ou null"),
        "versions": (lambda v: isinstance(v, dict) and est_texte(v.get("python")) and est_texte(v.get("torch")),
                     "un objet avec python et torch"),
        "parametres": (lambda v: isinstance(v, dict) and est_entier(v.get("epoques")) and v["epoques"] >= 1
                       and est_entier(v.get("graine")), "un objet avec epoques (>= 1) et graine"),
        "fichiers": (lambda v: isinstance(v, list), "une liste"),
    }, ecarts)
    # README, § 2 : gpu porte le nom du GPU avec cuda, et vaut null sur CPU.
    if manifeste.get("peripherique") in ("cpu", "cuda") and "gpu" in manifeste:
        if (manifeste["gpu"] is None) != (manifeste["peripherique"] == "cpu"):
            ecarts.append(f"{MANIFESTE} : « gpu » incohérent avec « peripherique » = {manifeste['peripherique']}")

    entrees = {}
    liste = manifeste.get("fichiers")
    for rang, entree in enumerate(liste if isinstance(liste, list) else []):
        nom = entree.get("nom") if isinstance(entree, dict) else None
        if not nom_simple(nom):
            # ni repr d'une structure quelconque (profonde, énorme), ni nom entier : le message reste borné
            vu = repr(nom[:60]) if isinstance(nom, str) else type(nom).__name__
            ecarts.append(f"{MANIFESTE} : fichiers[{rang}] : « nom » absent ou interdit ({vu})")
            continue
        if nom in entrees:
            ecarts.append(f"{MANIFESTE} : {nom} est listé deux fois")
            continue
        taille, somme = entree.get("taille"), entree.get("sha256")
        if not (est_entier(taille) and taille >= 0) or not (isinstance(somme, str)
                                                            and re.fullmatch(r"[0-9a-f]{64}", somme)):
            ecarts.append(f"{MANIFESTE} : {nom} : « taille » ou « sha256 » mal formé")
            somme = None
        entrees[nom] = (taille, somme)
    for nom in PRODUITS:
        if nom not in entrees:
            ecarts.append(f"{MANIFESTE} : {nom} n'est pas listé")
    return entrees


def controler_mesures(mesures, epoques, ecarts):
    """Schéma de mesures.json (README, § 2) ; une valeur par époque."""
    def serie(v):
        return (isinstance(v, list) and len(v) > 0 and all(est_nombre(x) and x >= 0 for x in v)
                and (epoques is None or len(v) == epoques))

    attendu = f"{epoques} nombres" if epoques is not None else "une liste de nombres"
    controler_champs(MESURES, mesures, {
        "format": (lambda v: est_entier(v) and v == FORMAT, f"la version {FORMAT}"),
        "perte_par_epoque": (serie, attendu),
        "duree_par_epoque_s": (serie, attendu),
        "exactitude_evaluation": (lambda v: est_nombre(v) and 0 <= v <= 1, "un nombre entre 0 et 1"),
        "duree_totale_s": (lambda v: est_nombre(v) and v > 0, "un nombre positif"),
        "debit_exemples_par_s": (lambda v: est_nombre(v) and v > 0, "un nombre positif"),
    }, ecarts)


def verifier(dossier):
    """Rend (écarts, manifeste, mesures). Tous les écarts sont relevés, pas seulement le premier."""
    ecarts = []
    if not dossier.is_dir():
        return [f"{dossier} : ce n'est pas un dossier"], None, None
    controler_liens(dossier, ecarts)
    manifeste = lire_objet(dossier / MANIFESTE, ecarts)
    mesures = lire_objet(dossier / MESURES, ecarts)

    entrees, epoques = {}, None
    if manifeste is not None:
        entrees = controler_manifeste(manifeste, ecarts)
        parametres = manifeste.get("parametres")
        if isinstance(parametres, dict) and est_entier(parametres.get("epoques")):
            epoques = parametres["epoques"]
    if mesures is not None:
        controler_mesures(mesures, epoques, ecarts)

    for nom, (taille, somme) in entrees.items():
        chemin = dossier / nom
        if chemin.is_symlink():
            continue  # déjà signalé par controler_liens
        if not chemin.is_file():
            if nom != MESURES:  # son absence est déjà signalée par lire_objet
                ecarts.append(f"{nom} : fichier manquant")
            continue
        if somme is None:
            continue
        try:
            octets = chemin.read_bytes()
        except OSError as erreur:
            ecarts.append(f"{nom} : lecture impossible ({erreur})")
            continue
        if len(octets) != taille:
            ecarts.append(f"{nom} : taille {len(octets)}, {taille} attendue")
        if hashlib.sha256(octets).hexdigest() != somme:
            ecarts.append(f"{nom} : sha256 différent de celui du manifeste")

    # « En trop » ne se décide que contre une liste lisible.
    if manifeste is not None and isinstance(manifeste.get("fichiers"), list):
        for chemin in sorted(dossier.iterdir()):
            if chemin.name != MANIFESTE and chemin.name not in entrees:
                ecarts.append(f"{chemin.name} : fichier en trop")
    return ecarts, manifeste, mesures


def main(argv=None):
    analyseur = argparse.ArgumentParser(description="Vérifie un dossier de sortie du relais Colab.")
    analyseur.add_argument("dossier", type=Path)
    args = analyseur.parse_args(argv)
    if hasattr(sys.stdout, "reconfigure"):  # un terminal non UTF-8 ne doit pas transformer un écart en trace
        sys.stdout.reconfigure(errors="backslashreplace")
    try:
        ecarts, manifeste, mesures = verifier(args.dossier)
    except Exception as erreur:  # README, § 2 : dernier filet ; refus visible, rien n'est déclaré conforme
        ecarts = [f"vérification interrompue ({type(erreur).__name__} : {str(erreur)[:200]})"]
    if ecarts:
        for ecart in ecarts:
            print(lisible(f"ÉCART : {ecart}"))
        print(lisible(f"NON CONFORME : {len(ecarts)} écart(s) dans {args.dossier}"))
        return 1
    print(lisible(
        f"CONFORME : commit={manifeste['commit']} peripherique={manifeste['peripherique']} gpu={manifeste['gpu']} "
        f"epoques={manifeste['parametres']['epoques']} graine={manifeste['parametres']['graine']} "
        f"exactitude={mesures['exactitude_evaluation']:.4f} duree={mesures['duree_totale_s']:.2f}s "
        f"debit={mesures['debit_exemples_par_s']:.0f} exemples/s"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
