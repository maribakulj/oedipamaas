#!/usr/bin/env python3
"""Tirage des codes de qualification, plan (P1) : tirage aléatoire simple sans remise, cellule par cellule.

Langage : Python (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil statistique de qualification, qui relève de la mesure et
des expériences, hors moteur et indépendant de lui, comme outils/comparaisons/estimation_pool.py. Bibliothèque standard
seulement ; rien n'est importé du moteur.

Spécification : spécification de l'outil de tirage des codes de qualification, plan P1 (25/12/2026), ci-après SPEC ;
docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.3, alinéa « Plan du jeu indépendant (rectificatif du 24/12) »,
ci-après BANC.

    cellule c = (vue, famille, langue), N_c codes (SPEC, « Entrée » ; BANC § 7.3) ;
    rang(code) = sha256(G + ":" + id_code) en hexadécimal ; on retient les n_c = min(K, N_c) premiers rangs croissants
    (SPEC, « Plan (P1) ») ;
    pi = n_c / N_c pour chaque code de c (SPEC, « Plan (P1) » ; BANC § 7.3 : pi = n/N).

Seul le fichier donné par --codes est lu (SPEC, « Interdits »).

Usage :
    tirer_codes_qualification.py --codes FICHIER.tsv --n K --graine G --sortie DOSSIER [--commit C]
"""
import argparse
import datetime
import hashlib
import json
import os
import platform
import shutil
import sys
import uuid
from decimal import Decimal

PLAN = "P1"                                                             # BANC § 7.3, plan (P1)
COLONNES = ("id_code", "id_texte", "vue", "famille", "langue")          # SPEC, « Entrée »
ENTETE_TIRAGE = COLONNES + ("N_cellule", "n_cellule", "pi", "pi_fraction", "rang")               # SPEC, « Sorties »
ENTETE_CELLULES = ("vue", "famille", "langue", "N_cellule", "T_cellule", "n_cellule", "pi", "max_M_t")   # idem


class Refus(Exception):
    """SPEC, « Refus » : code de sortie 2, message en français, rien n'est écrit."""


class _Analyseur(argparse.ArgumentParser):
    def error(self, message):
        self.print_usage(sys.stderr)
        self.exit(2, "refus : arguments invalides (%s)\n" % message)


def lire_codes(octets):
    """SPEC, « Entrée » et « Refus » : liste des codes, chacun réduit aux colonnes obligatoires (les autres colonnes
    sont ignorées et non recopiées)."""
    try:
        texte = octets.decode("utf-8")
    except UnicodeDecodeError as e:
        raise Refus("fichier d'entrée non lisible en UTF-8 (%s)" % e)
    lignes = texte.split("\n")
    if lignes[-1] == "":            # fin de la dernière ligne
        lignes.pop()
    if not lignes:
        raise Refus("fichier vide (aucun code)")
    lignes = [ligne[:-1] if ligne.endswith("\r") else ligne for ligne in lignes]
    entete = lignes[0].split("\t")
    manquantes = [c for c in COLONNES if c not in entete]
    if manquantes:                                                      # SPEC, « Refus » : en-tête incomplet
        raise Refus("en-tête incomplet, colonnes obligatoires absentes : %s" % ", ".join(manquantes))
    doubles = [c for c in COLONNES if entete.count(c) > 1]
    if doubles:
        raise Refus("en-tête ambigu, colonnes obligatoires répétées : %s" % ", ".join(doubles))
    positions = [entete.index(c) for c in COLONNES]
    codes, vus = [], set()
    for numero, ligne in enumerate(lignes[1:], start=2):
        champs = ligne.split("\t")
        if len(champs) > len(entete):
            raise Refus("ligne %d : plus de champs que l'en-tête" % numero)
        code = {}
        for colonne, position in zip(COLONNES, positions):
            valeur = champs[position] if position < len(champs) else ""
            if valeur == "":                                            # SPEC, « Refus » : valeur vide
                raise Refus("ligne %d : valeur vide dans la colonne %s" % (numero, colonne))
            code[colonne] = valeur
        if code["id_code"] in vus:                                      # SPEC, « Refus » : id_code en double
            raise Refus("ligne %d : id_code en double : %s" % (numero, code["id_code"]))
        vus.add(code["id_code"])
        codes.append(code)
    if not codes:                                                       # SPEC, « Refus » : fichier vide
        raise Refus("fichier vide (aucun code)")
    return codes


def rang(graine, id_code):
    """SPEC, « Plan (P1) » : sha256(G + ":" + id_code) en hexadécimal."""
    return hashlib.sha256((graine + ":" + id_code).encode("utf-8")).hexdigest()


def _decimal(n, total):
    """SPEC, « Sorties » : pi écrit en décimal à 12 chiffres après la virgule. La valeur exacte est n/N (pi_fraction) ;
    cette écriture ne sert à aucun calcul du tirage."""
    return format(Decimal(n) / Decimal(total), ".12f")


def _tsv(entete, lignes):
    return "".join("\t".join(str(v) for v in ligne) + "\n" for ligne in [entete] + lignes).encode("utf-8")


def tirer(codes, graine, k):
    """SPEC, « Plan (P1) » : renvoie (lignes de tirage.tsv, lignes de cellules.tsv)."""
    cellules = {}
    for code in codes:                  # SPEC, « Entrée » : la cellule est le triplet (vue, famille, langue)
        cellules.setdefault((code["vue"], code["famille"], code["langue"]), []).append(code)
    tirage, resume_cellules = [], []
    for cellule in sorted(cellules):    # SPEC, « Sorties » : tri par (vue, famille, langue, rang)
        population = cellules[cellule]
        classes = sorted(((rang(graine, c["id_code"]), c) for c in population), key=lambda rc: rc[0])
        for (r1, c1), (r2, c2) in zip(classes, classes[1:]):
            if r1 == r2:                # SPEC, « Plan (P1) » : égalité de rangs, refus
                raise Refus("rangs égaux pour les codes %s et %s" % (c1["id_code"], c2["id_code"]))
        grand_n = len(population)
        n = min(k, grand_n)             # SPEC, « Plan (P1) » : n_c = min(K, N_c)
        pi = _decimal(n, grand_n)
        for r, c in classes[:n]:
            tirage.append([c[col] for col in COLONNES] + [grand_n, n, pi, "%d/%d" % (n, grand_n), r])
        par_texte = {}                  # BANC § 7.3 : T textes de la cellule, M_t codes portés par le texte t
        for c in population:
            par_texte[c["id_texte"]] = par_texte.get(c["id_texte"], 0) + 1
        resume_cellules.append(list(cellule) + [grand_n, len(par_texte), n, pi, max(par_texte.values())])
    return tirage, resume_cellules


def ecrire(dossier, fichiers):
    """SPEC, « Sorties » : écriture atomique. Les fichiers sont écrits dans un dossier temporaire voisin, renommé en
    une fois : le dossier de sortie est complet ou n'existe pas."""
    temporaire = os.path.join(os.path.dirname(dossier), ".tirage-tmp-" + uuid.uuid4().hex)
    os.mkdir(temporaire)
    try:
        for nom, contenu in fichiers.items():
            with open(os.path.join(temporaire, nom), "xb") as f:
                f.write(contenu)
                f.flush()
                os.fsync(f.fileno())
        if os.path.lexists(dossier):
            raise Refus("le dossier de sortie existe déjà : %s" % dossier)
        os.rename(temporaire, dossier)
    finally:
        if os.path.isdir(temporaire):
            shutil.rmtree(temporaire)


def executer(args):
    dossier = os.path.abspath(args.sortie)
    if os.path.lexists(dossier):                                        # SPEC, « Refus » : dossier existant
        raise Refus("le dossier de sortie existe déjà : %s" % dossier)
    if args.graine == "":                                               # SPEC, « Refus » : graine vide
        raise Refus("graine vide")
    if args.n < 1:                                                      # SPEC, « Refus » : K < 1
        raise Refus("K doit être un entier au moins égal à 1 (reçu : %d)" % args.n)
    try:
        (args.graine + (args.commit or "")).encode("utf-8")
    except UnicodeEncodeError:
        raise Refus("graine ou commit non représentable en UTF-8")
    with open(args.codes, "rb") as f:                                   # SPEC, « Interdits » : seul fichier lu
        octets = f.read()
    codes = lire_codes(octets)
    lignes_tirage, lignes_cellules = tirer(codes, args.graine, args.n)
    tirage = _tsv(ENTETE_TIRAGE, lignes_tirage)
    cellules = _tsv(ENTETE_CELLULES, lignes_cellules)
    resume = {                                                          # SPEC, « Sorties », resume.json
        "plan": PLAN,
        "graine": args.graine,
        "K": args.n,
        "sha256_entree": hashlib.sha256(octets).hexdigest(),
        "nombre_lignes": len(codes),                                    # lignes de données, en-tête non compté
        "commit": args.commit,
        "version_python": platform.python_version(),
        "date_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "sha256_tirage": hashlib.sha256(tirage).hexdigest(),
        "sha256_cellules": hashlib.sha256(cellules).hexdigest(),
        "nombre_cellules": len(lignes_cellules),
        "total_tire": len(lignes_tirage),
    }
    ecrire(dossier, {
        "tirage.tsv": tirage,
        "cellules.tsv": cellules,
        "resume.json": (json.dumps(resume, ensure_ascii=False, indent=2) + "\n").encode("utf-8"),
    })


def main(argv=None):
    p = _Analyseur(description="Tirage des codes de qualification, plan P1.", allow_abbrev=False)
    p.add_argument("--codes", required=True, help="TSV des codes (id_code, id_texte, vue, famille, langue)")
    p.add_argument("--n", required=True, type=int, metavar="K", help="codes à tirer dans chaque cellule")
    p.add_argument("--graine", required=True, metavar="G", help="chaîne publiée avant le tirage")
    p.add_argument("--sortie", required=True, metavar="DOSSIER", help="dossier à créer")
    p.add_argument("--commit", metavar="C", help="commit du dépôt, recopié au résumé")
    args = p.parse_args(argv)
    try:
        executer(args)
    except (Refus, OSError) as e:
        print("refus : %s" % e, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
