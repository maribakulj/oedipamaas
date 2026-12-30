"""Le relais d'exécution sur GPU Colab (outils/colab/) : carnet, essai d'entraînement, vérificateur de sortie.

Les attendus viennent de la spécification du relais (données synthétiques seulement) et, pour les noms des champs, du
format documenté dans outils/colab/README.md, § 2. Le carnet est exécuté cellule par cellule, avec un google.colab et
un torch factices et un dépôt git local substitué à l'adresse de la spécification ; aucun accès réseau. Les tests de
l'essai (et l'essai de bout en bout) demandent torch et sont sautés sans lui ; les autres non.

Les propriétés générales sont essayées avec une graine fixée et une graine variable :
OEDIPAMAAS_GRAINE_COLAB=<entier> (défaut 1) rejoue les mêmes cas.
"""
import ast
import calendar
import datetime
import hashlib
import json
import math
import os
import platform
import random
import re
import shutil
import string
import subprocess
import sys
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parent.parent
COLAB = RACINE / "outils" / "colab"
CARNET = COLAB / "relais_gpu.ipynb"
URL = "https://github.com/maribakulj/oedipamaas"

GRAINE_FIXE = 20261230
GRAINE_VARIABLE = int(os.environ.get("OEDIPAMAAS_GRAINE_COLAB", "1"))
GRAINES_DE_CAS = [GRAINE_FIXE, GRAINE_VARIABLE]
PARAMETRES = ("BRANCHE", "COMMIT", "DOSSIER_DRIVE", "EPOQUES", "GRAINE")


def sha256(octets):
    return hashlib.sha256(octets).hexdigest()


def lire(dossier, nom="manifeste.json"):
    return json.loads((dossier / nom).read_text(encoding="utf-8"))


def ecrire(dossier, objet, nom="manifeste.json"):
    (dossier / nom).write_text(json.dumps(objet), encoding="utf-8")


# ==================================================================================================================
# verifier_sortie.py, sans torch
# ==================================================================================================================

def verifier(dossier):
    """-S : la bibliothèque standard seule. Sortie en UTF-8 strict, comme dans une locale UTF-8 ordinaire."""
    env = {k: v for k, v in os.environ.items() if not k.startswith("PYTHON")}
    env["PYTHONIOENCODING"] = "utf-8:strict"
    return subprocess.run([sys.executable, "-S", "-B", str(COLAB / "verifier_sortie.py"), str(dossier)],
                          capture_output=True, text=True, encoding="utf-8", errors="replace", env=env, timeout=60)


def doit_passer(dossier):
    r = verifier(dossier)
    assert r.returncode == 0, r.stdout + r.stderr
    assert "ÉCART" not in r.stdout + r.stderr and "Traceback" not in r.stderr, r.stdout + r.stderr


def doit_echouer(dossier, *noms):
    """Code non nul, aucune trace Python, et pour chaque problème une ligne « ÉCART : » qui le nomme. Chaque élément de
    `noms` est un fragment, ou un n-uplet de fragments dont un au moins doit figurer."""
    r = verifier(dossier)
    tout = r.stdout + "\n" + r.stderr
    assert r.returncode != 0, tout
    assert "Traceback" not in tout, tout[-2000:]
    ecarts = [ligne for ligne in tout.splitlines() if ligne.startswith("ÉCART : ")]
    assert ecarts, tout[-2000:]
    for nom in noms:
        fragments = (nom,) if isinstance(nom, str) else nom
        assert any(f in ligne for f in fragments for ligne in ecarts), (fragments, ecarts[:10])


def entree(nom, octets):
    return {"nom": nom, "taille": len(octets), "sha256": sha256(octets)}


def resommer(dossier, nom):
    """Remet la taille et la somme de `nom` au manifeste, pour que seul le défaut visé subsiste."""
    manifeste = lire(dossier)
    for e in manifeste["fichiers"]:
        if e["nom"] == nom:
            e.update(entree(nom, (dossier / nom).read_bytes()))
    ecrire(dossier, manifeste)


def fabriquer_sortie(dossier):
    """Une sortie conforme écrite à la main d'après le format (README, § 2), sans l'essai."""
    dossier.mkdir(parents=True)
    (dossier / "modele.pt").write_bytes(b"poids factices " * 20)
    ecrire(dossier, {"format": 1, "perte_par_epoque": [0.5, 0.25], "exactitude_evaluation": 0.9,
                     "duree_totale_s": 1.0, "duree_par_epoque_s": [0.4, 0.4], "debit_exemples_par_s": 1000.0},
           "mesures.json")
    ecrire(dossier, {"format": 1, "commit": "0123456789abcdef" * 2 + "01234567",
                     "horodatage_utc": "2026-01-02T03:04:05Z", "peripherique": "cpu", "gpu": None,
                     "versions": {"python": "3.12.0", "torch": "2.0.0"}, "parametres": {"epoques": 2, "graine": 0},
                     "fichiers": [entree(n, (dossier / n).read_bytes()) for n in ("modele.pt", "mesures.json")]})
    return dossier


@pytest.fixture
def sortie(tmp_path):
    return fabriquer_sortie(tmp_path / "sortie")


def changer(dossier, champ, valeur, nom="manifeste.json"):
    objet = lire(dossier, nom)
    objet[champ] = valeur
    ecrire(dossier, objet, nom)
    if nom != "manifeste.json":
        resommer(dossier, nom)


def ajouter_entree(dossier, nouvelle):
    manifeste = lire(dossier)
    manifeste["fichiers"].append(nouvelle)
    ecrire(dossier, manifeste)


def test_verificateur_sortie_conforme(sortie):
    doit_passer(sortie)


def test_verificateur_sortie_conforme_sur_gpu(sortie):
    changer(sortie, "peripherique", "cuda")
    changer(sortie, "gpu", "Tesla T4")
    doit_passer(sortie)


@pytest.mark.parametrize("peripherique,gpu", [("cpu", "Tesla T4"), ("cuda", None), ("tpu", None), ("cpu", 3),
                                              ("cuda", "")])
def test_verificateur_peripherique_et_gpu(sortie, peripherique, gpu):
    changer(sortie, "peripherique", peripherique)
    changer(sortie, "gpu", gpu)
    doit_echouer(sortie, ("gpu", "peripherique"))


@pytest.mark.parametrize("nom", ["modele.pt", "mesures.json", "manifeste.json"])
def test_verificateur_fichier_manquant(sortie, nom):
    (sortie / nom).unlink()
    doit_echouer(sortie, nom)


@pytest.mark.parametrize("nom", ["modele.pt", "mesures.json"])
def test_verificateur_produit_ni_present_ni_liste(sortie, nom):
    manifeste = lire(sortie)
    manifeste["fichiers"] = [e for e in manifeste["fichiers"] if e["nom"] != nom]
    ecrire(sortie, manifeste)
    (sortie / nom).unlink()
    doit_echouer(sortie, nom)


@pytest.mark.parametrize("nom", ["modele.pt", "mesures.json", "manifeste.json"])
def test_verificateur_dossier_a_la_place_d_un_fichier(sortie, nom):
    (sortie / nom).unlink()
    (sortie / nom).mkdir()
    doit_echouer(sortie, nom)


def test_verificateur_tube_nomme_a_la_place_d_un_fichier(sortie):
    (sortie / "modele.pt").unlink()
    os.mkfifo(sortie / "modele.pt")
    doit_echouer(sortie, "modele.pt")


@pytest.mark.parametrize("champ", ["sha256", "taille"])
def test_verificateur_somme_ou_taille_fausse_au_manifeste(sortie, champ):
    """Un seul des deux champs est faux : chacun est contrôlé pour lui-même."""
    manifeste = lire(sortie)
    e = manifeste["fichiers"][0]
    e[champ] = "f" * 64 if champ == "sha256" else e["taille"] + 1
    ecrire(sortie, manifeste)
    doit_echouer(sortie, "modele.pt")


@pytest.mark.parametrize("graine", GRAINES_DE_CAS)
@pytest.mark.parametrize("nom", ["modele.pt", "mesures.json"])
def test_verificateur_alterations_aleatoires(tmp_path, nom, graine):
    """Propriété : tout octet changé, ajouté ou retiré est détecté."""
    alea = random.Random(f"{graine}-{nom}")
    for i, genre in enumerate(["octet", "ajout", "retrait"] * 3):
        dossier = fabriquer_sortie(tmp_path / str(i))
        octets = bytearray((dossier / nom).read_bytes())
        rang = alea.randrange(len(octets))
        if genre == "octet":
            octets[rang] ^= alea.randrange(1, 256)
        elif genre == "ajout":
            octets.insert(rang, alea.randrange(256))
        else:
            del octets[rang]
        (dossier / nom).write_bytes(bytes(octets))
        doit_echouer(dossier, nom)


@pytest.mark.parametrize("nom", ["notes.txt", ".DS_Store", "modele.pt.bak", "Manifeste.json"])
def test_verificateur_fichier_en_trop(sortie, nom):
    (sortie / nom).write_text("x")
    doit_echouer(sortie, nom)


def test_verificateur_sous_dossier_en_trop(sortie):
    (sortie / "autre").mkdir()
    doit_echouer(sortie, "autre")


@pytest.mark.parametrize("nom", ["modele.pt", "mesures.json", "manifeste.json"])
def test_verificateur_lien_symbolique(sortie, tmp_path, nom):
    """La cible a le bon contenu : le seul défaut est le lien."""
    cible = tmp_path / ("cible_" + nom)
    shutil.move(sortie / nom, cible)
    (sortie / nom).symlink_to(cible)
    doit_echouer(sortie, nom)


def test_verificateur_lien_symbolique_interne(sortie):
    (sortie / "copie.pt").symlink_to("modele.pt")
    ajouter_entree(sortie, entree("copie.pt", (sortie / "modele.pt").read_bytes()))
    doit_echouer(sortie, "copie.pt")


def test_verificateur_lien_symbolique_pendant(sortie):
    (sortie / "pendant").symlink_to("nulle_part")
    doit_echouer(sortie, "pendant")


@pytest.mark.parametrize("rang", [0, 1])
def test_verificateur_entree_en_double(sortie, rang):
    """Le double est identique et exact : le seul défaut est la répétition."""
    ajouter_entree(sortie, lire(sortie)["fichiers"][rang])
    doit_echouer(sortie, ("modele.pt", "mesures.json"))


def test_verificateur_manifeste_qui_se_liste(sortie):
    """Aucune somme ne peut y être juste : on exige une ligne qui nomme l'auto-inscription, hors somme et taille."""
    ajouter_entree(sortie, entree("manifeste.json", (sortie / "manifeste.json").read_bytes()))
    doit_echouer(sortie, "manifeste.json")
    lignes = [ligne for ligne in verifier(sortie).stdout.splitlines() if ligne.startswith("ÉCART : ")]
    assert any("manifeste.json" in ligne and "sha256" not in ligne and "taille" not in ligne
               for ligne in lignes), lignes


@pytest.mark.parametrize("forme", ["./modele.pt", "../sortie/modele.pt", "../dehors", "../sortie/../dehors",
                                   "absolu"])
def test_verificateur_nom_non_simple(sortie, tmp_path, forme):
    """Le chemin désigne un fichier réel dont la taille et la somme sont exactes : seul le nom est en cause."""
    (tmp_path / "dehors").write_bytes(b"ailleurs")
    nom = str(tmp_path / "dehors") if forme == "absolu" else forme
    ajouter_entree(sortie, entree(nom, (sortie / nom).read_bytes()))
    doit_echouer(sortie, ("manifeste.json", "nom"))


def test_verificateur_barre_oblique_inverse(sortie):
    (sortie / "a\\b").write_bytes(b"x")
    ajouter_entree(sortie, entree("a\\b", b"x"))
    doit_echouer(sortie, ("manifeste.json", "nom"))


@pytest.mark.parametrize("nom", ["", ".", "..", "a/", "a\0b", None, 3, ["modele.pt"], {"a": 1}])
def test_verificateur_nom_interdit(sortie, nom):
    ajouter_entree(sortie, {"nom": nom, "taille": 1, "sha256": "0" * 64})
    doit_echouer(sortie, ("manifeste.json", "nom"))


@pytest.mark.parametrize("nouvelle", ["texte", None, 3, [], {}, {"nom": "x"},
                                      {"nom": "x", "taille": "1", "sha256": "0" * 64},
                                      {"nom": "x", "taille": 1.5, "sha256": "0" * 64},
                                      {"nom": "x", "taille": -1, "sha256": "0" * 64},
                                      {"nom": "x", "taille": True, "sha256": "0" * 64},
                                      {"nom": "x", "taille": 1, "sha256": 4},
                                      {"nom": "x", "taille": 1, "sha256": "abc"}])
def test_verificateur_entree_mal_formee(sortie, nouvelle):
    (sortie / "x").write_bytes(b"x")
    ajouter_entree(sortie, nouvelle)
    doit_echouer(sortie, ("manifeste.json", "x"))


@pytest.mark.parametrize("commit", ["a" * 40, "0" * 40, "9f" * 20])
def test_verificateur_commit_accepte(sortie, commit):
    changer(sortie, "commit", commit)
    doit_passer(sortie)


@pytest.mark.parametrize("commit", ["", "abc", "a" * 39, "a" * 41, "A" * 40, "g" * 40, "0" * 40 + "\n",
                                    " " + "0" * 39, "١" * 40, None, 0, ["a" * 40]])
def test_verificateur_commit_refuse(sortie, commit):
    changer(sortie, "commit", commit)
    doit_echouer(sortie, "commit")


@pytest.mark.parametrize("graine", GRAINES_DE_CAS)
def test_verificateur_commit_genere(sortie, graine):
    alea = random.Random(graine)
    for _ in range(5):
        changer(sortie, "commit", "".join(alea.choices("0123456789abcdef", k=40)))
        doit_passer(sortie)
    for _ in range(8):
        bon = "".join(alea.choices("0123456789abcdef", k=40))
        rang = alea.randrange(40)
        mauvais = alea.choice([bon[:rang], bon + bon[:rang + 1], bon[:rang] + alea.choice("ghzABCDEF -./") +
                               bon[rang + 1:]])
        changer(sortie, "commit", mauvais)
        doit_echouer(sortie, "commit")


@pytest.mark.parametrize("horodatage", ["2026-12-31T00:00:00Z", "2028-02-29T23:59:59Z"])
def test_verificateur_horodatage_accepte(sortie, horodatage):
    changer(sortie, "horodatage_utc", horodatage)
    doit_passer(sortie)


@pytest.mark.parametrize("horodatage", [
    "hier", "", "2026-1-2T3:4:5Z", "2026-01-02T03:04:05", "2026-01-02T03:04:05+00:00", "2026-01-02 03:04:05Z",
    "2026-01-02t03:04:05z", "2026-01-02T03:04:05.5Z", "20260102T030405Z", " 2026-01-02T03:04:05Z",
    "2026-01-02T03:04:05Z\n", "2026-13-01T00:00:00Z", "2026-02-30T00:00:00Z", "2026-02-29T00:00:00Z",
    "2026-01-02T24:00:00Z", "2026-01-02T03:60:00Z", "٢٠٢٦-01-02T03:04:05Z", "２０２６-01-02T03:04:05Z", None, 0])
def test_verificateur_horodatage_refuse(sortie, horodatage):
    changer(sortie, "horodatage_utc", horodatage)
    doit_echouer(sortie, "horodatage")


@pytest.mark.parametrize("graine", GRAINES_DE_CAS)
def test_verificateur_horodatage_genere(sortie, graine):
    """Une date réelle au format strict passe ; la même, abîmée (forme ou jour inexistant), échoue."""
    alea = random.Random(graine)
    for _ in range(6):
        annee, mois = alea.randrange(2000, 2100), alea.randrange(1, 13)
        jour = alea.randrange(1, calendar.monthrange(annee, mois)[1] + 1)
        bon = f"{annee}-{mois:02}-{jour:02}T{alea.randrange(24):02}:{alea.randrange(60):02}:{alea.randrange(60):02}Z"
        changer(sortie, "horodatage_utc", bon)
        doit_passer(sortie)
        rang = alea.randrange(len(bon))
        inexistant = f"{annee}-{mois:02}-{calendar.monthrange(annee, mois)[1] + 1:02}{bon[10:]}"
        changer(sortie, "horodatage_utc", alea.choice(
            [bon[:rang] + bon[rang + 1:], bon[:rang] + "x" + bon[rang + 1:], bon[:rang] + " " + bon[rang:],
             inexistant]))
        doit_echouer(sortie, "horodatage")


@pytest.mark.parametrize("texte", ["", "{", "[]", "3", "null", '"texte"'])
@pytest.mark.parametrize("nom", ["manifeste.json", "mesures.json"])
def test_verificateur_json_mal_forme(sortie, nom, texte):
    (sortie / nom).write_text(texte, encoding="utf-8")
    if nom != "manifeste.json":
        resommer(sortie, nom)
    doit_echouer(sortie, nom)


@pytest.mark.parametrize("nom", ["manifeste.json", "mesures.json"])
def test_verificateur_utf8_invalide(sortie, nom):
    (sortie / nom).write_bytes(b'{"a": "\xff\xfe"}')
    if nom != "manifeste.json":
        resommer(sortie, nom)
    doit_echouer(sortie, nom)


@pytest.mark.parametrize("champ", ["format", "commit", "horodatage_utc", "peripherique", "gpu", "versions",
                                   "parametres", "fichiers"])
def test_verificateur_manifeste_champ_absent(sortie, champ):
    manifeste = lire(sortie)
    del manifeste[champ]
    ecrire(sortie, manifeste)
    doit_echouer(sortie, champ)


@pytest.mark.parametrize("champ,valeur", [
    ("format", 2), ("format", "1"), ("format", True), ("versions", {"python": "3"}), ("versions", []),
    ("versions", {"python": 3, "torch": "2"}), ("parametres", {"graine": 0}), ("parametres", {"epoques": 2}),
    ("parametres", {"epoques": "2", "graine": 0}), ("parametres", []), ("fichiers", {}), ("fichiers", "modele.pt")])
def test_verificateur_manifeste_champ_invalide(sortie, champ, valeur):
    changer(sortie, champ, valeur)
    doit_echouer(sortie, champ)


CHAMPS_MESURES = ["format", "perte_par_epoque", "duree_par_epoque_s", "exactitude_evaluation", "duree_totale_s",
                  "debit_exemples_par_s"]


@pytest.mark.parametrize("champ", CHAMPS_MESURES)
def test_verificateur_mesures_champ_absent(sortie, champ):
    mesures = lire(sortie, "mesures.json")
    del mesures[champ]
    ecrire(sortie, mesures, "mesures.json")
    resommer(sortie, "mesures.json")
    doit_echouer(sortie, champ)


@pytest.mark.parametrize("champ,valeur", [
    ("format", True), ("format", 2), ("perte_par_epoque", [0.5]), ("perte_par_epoque", [0.5, 0.2, 0.1]),
    ("perte_par_epoque", []), ("perte_par_epoque", [0.5, float("nan")]), ("perte_par_epoque", [0.5, "0.2"]),
    ("perte_par_epoque", 0.5), ("duree_par_epoque_s", "0.4"), ("duree_par_epoque_s", [0.4]),
    ("exactitude_evaluation", 1.5), ("exactitude_evaluation", -0.1), ("exactitude_evaluation", None),
    ("exactitude_evaluation", True), ("duree_totale_s", -1), ("duree_totale_s", float("inf")),
    ("debit_exemples_par_s", None), ("debit_exemples_par_s", "1000")])
def test_verificateur_mesures_hors_schema(sortie, champ, valeur):
    changer(sortie, champ, valeur, "mesures.json")
    doit_echouer(sortie, champ)


@pytest.mark.parametrize("valeur", [0, 1])
def test_verificateur_exactitude_aux_bornes(sortie, valeur):
    changer(sortie, "exactitude_evaluation", valeur, "mesures.json")
    doit_passer(sortie)


@pytest.mark.parametrize("chiffres", [400, 5000])
@pytest.mark.parametrize("nom,chemin", [
    ("mesures.json", ("duree_totale_s",)), ("mesures.json", ("debit_exemples_par_s",)),
    ("mesures.json", ("exactitude_evaluation",)), ("mesures.json", ("perte_par_epoque", 0)),
    ("mesures.json", ("duree_par_epoque_s", 1)), ("mesures.json", ("format",)), ("manifeste.json", ("format",)),
    ("manifeste.json", ("fichiers", 0, "taille")), ("manifeste.json", ("parametres", "epoques"))])
def test_verificateur_entier_geant(sortie, nom, chemin, chiffres):
    objet = lire(sortie, nom)
    cible = objet
    for cle in chemin[:-1]:
        cible = cible[cle]
    cible[chemin[-1]] = "@GEANT@"
    (sortie / nom).write_text(json.dumps(objet).replace('"@GEANT@"', "9" * chiffres), encoding="utf-8")
    if nom != "manifeste.json":
        resommer(sortie, nom)
    doit_echouer(sortie)


@pytest.mark.parametrize("longueur", [300, 5000])
def test_verificateur_nom_tres_long(sortie, longueur):
    ajouter_entree(sortie, {"nom": "x" * longueur, "taille": 1, "sha256": "0" * 64})
    doit_echouer(sortie)


@pytest.mark.parametrize("champ,valeur", [
    ("commit", "\ud800"), ("horodatage_utc", "\ud800"), ("peripherique", "\ud800"), ("gpu", "\ud800"),
    ("versions", {"python": "\ud800", "torch": "2"}), ("fichiers", [{"nom": "\ud800", "taille": 1,
                                                                     "sha256": "0" * 64}])])
def test_verificateur_surrogate(sortie, champ, valeur):
    if champ == "gpu":
        changer(sortie, "peripherique", "cuda")
    changer(sortie, champ, valeur)
    doit_echouer(sortie)


def test_verificateur_nom_de_fichier_non_utf8(sortie):
    with open(os.fsencode(sortie) + b"/\xff\xfe", "wb") as f:
        f.write(b"x")
    doit_echouer(sortie)


def test_verificateur_nom_non_utf8_liste(sortie):
    with open(os.fsencode(sortie) + b"/\xff", "wb") as f:
        f.write(b"x")
    ajouter_entree(sortie, entree("\udcff", b"x"))
    doit_echouer(sortie)


@pytest.mark.parametrize("nom", ["manifeste.json", "mesures.json"])
@pytest.mark.parametrize("forme", ["tableaux", "objets", "champ"])
def test_verificateur_json_tres_profond(sortie, nom, forme):
    n = 200_000
    texte = {"tableaux": "[" * n + "]" * n, "objets": '{"a":' * n + "1" + "}" * n,
             "champ": '{"format": 1, "gpu": ' + "[" * n + "]" * n + "}"}[forme]
    (sortie / nom).write_text(texte, encoding="utf-8")
    if nom != "manifeste.json":
        resommer(sortie, nom)
    doit_echouer(sortie, nom)


# Chemins obligatoires et familles de types admises (README, § 2).
CHEMINS_TYPES = {
    "manifeste.json": {("format",): "nombre", ("commit",): "texte", ("horodatage_utc",): "texte",
                       ("peripherique",): "texte", ("gpu",): "nul", ("versions",): "objet",
                       ("versions", "python"): "texte", ("versions", "torch"): "texte", ("parametres",): "objet",
                       ("parametres", "epoques"): "nombre", ("parametres", "graine"): "nombre",
                       ("fichiers",): "liste", ("fichiers", 0): "objet", ("fichiers", 0, "nom"): "texte",
                       ("fichiers", 1, "taille"): "nombre", ("fichiers", 1, "sha256"): "texte"},
    "mesures.json": {("format",): "nombre", ("perte_par_epoque",): "liste", ("perte_par_epoque", 1): "nombre",
                     ("duree_par_epoque_s",): "liste", ("duree_par_epoque_s", 0): "nombre",
                     ("exactitude_evaluation",): "nombre", ("duree_totale_s",): "nombre",
                     ("debit_exemples_par_s",): "nombre"},
}
VALEURS = {"nombre": [7, -3, 2.5], "texte": ["", "zz", "é" * 50], "nul": [None], "bool": [True, False],
           "liste": [[], [1], [[]]], "objet": [{}, {"a": None}]}


@pytest.mark.parametrize("graine", GRAINES_DE_CAS)
def test_verificateur_types_inattendus(tmp_path, graine):
    """Propriété : remplacer un champ obligatoire par une valeur d'un autre type donne un ÉCART, sans trace."""
    alea = random.Random(graine)
    tous = [(nom, chemin, t) for nom, chemins in CHEMINS_TYPES.items() for chemin, t in chemins.items()]
    for i, (nom, chemin, attendu) in enumerate(alea.sample(tous, 14)):
        dossier = fabriquer_sortie(tmp_path / str(i))
        famille = alea.choice([f for f in VALEURS if f != attendu])
        objet = lire(dossier, nom)
        cible = objet
        for cle in chemin[:-1]:
            cible = cible[cle]
        cible[chemin[-1]] = alea.choice(VALEURS[famille])
        ecrire(dossier, objet, nom)
        if nom != "manifeste.json":
            resommer(dossier, nom)
        doit_echouer(dossier)


@pytest.mark.parametrize("cas", ["absent", "fichier", "vide", "nom_trop_long"])
def test_verificateur_dossier_inutilisable(tmp_path, cas):
    dossier = tmp_path / ("x" * 300 if cas == "nom_trop_long" else cas)
    if cas == "fichier":
        dossier.write_text("x")
    elif cas == "vide":
        dossier.mkdir()
    doit_echouer(dossier)


# ==================================================================================================================
# essai_gpu.py, sur CPU, avec torch
# ==================================================================================================================

# Lance l'essai tel quel, en observant par les crochets publics de torch les entrées du réseau et les pas
# d'optimisation. Une passe compte comme entraînement si le gradient est actif et qu'un pas la suit avant la passe
# suivante ; toute autre passe est de l'évaluation.
OBSERVATEUR = r'''
import array, hashlib, json, runpy, sys
import torch
from torch.optim.optimizer import register_optimizer_step_post_hook

script, rapport = sys.argv[1], sys.argv[2]
sys.argv = [script, *sys.argv[3:]]
evenements, racine, profondeur, apres_dernier_pas = [], [None], [0], []

def parametre(module):
    return next(iter(module.parameters()), None) is not None

def avant(module, args):
    if parametre(module):
        if profondeur[0] == 0:
            racine[0] = module
            evenements.append(("passe", args[0].detach().cpu().clone(), torch.is_grad_enabled()))
        profondeur[0] += 1

def apres(module, args, sortie):
    if parametre(module):
        profondeur[0] -= 1

torch.nn.modules.module.register_module_forward_pre_hook(avant)
torch.nn.modules.module.register_module_forward_hook(apres)
def pas(*a):
    evenements.append(("pas",))
    apres_dernier_pas[:] = [t.detach().cpu().clone() for t in racine[0].state_dict().values()]

register_optimizer_step_post_hook(pas)
try:
    runpy.run_path(script, run_name="__main__")
except SystemExit as fin:
    if fin.code not in (0, None):
        raise

def empreinte(tenseur):
    return hashlib.sha256(array.array("d", tenseur.reshape(-1).double().tolist()).tobytes()).hexdigest()[:20]

entrainement, evaluation = [], []
for i, e in enumerate(evenements):
    if e[0] == "passe":
        suivi = i + 1 < len(evenements) and evenements[i + 1][0] == "pas"
        (entrainement if suivi and e[2] else evaluation).extend(empreinte(ligne) for ligne in e[1])

def tenseurs(objet):
    if torch.is_tensor(objet):
        yield objet
    elif isinstance(objet, dict):
        for v in objet.values():
            yield from tenseurs(v)

sortie = sys.argv[sys.argv.index("--sortie") + 1]
sauves = [empreinte(t) for t in tenseurs(torch.load(sortie + "/modele.pt", weights_only=True))]
finaux = [empreinte(t) for t in apres_dernier_pas]
json.dump({"entrainement": entrainement, "evaluation": evaluation, "sauves": sauves, "finaux": finaux,
           "torch": str(torch.__version__)}, open(rapport, "w"))
'''


def environnement_cpu(**plus):
    # CUDA_VISIBLE_DEVICES vide : l'essai testé est celui sur CPU, même sur une machine qui a un GPU.
    return {**os.environ, "CUDA_VISIBLE_DEVICES": "", "PYTHONDONTWRITEBYTECODE": "1", **plus}


def essai(*arguments, cwd=None, script=None, env=None):
    return subprocess.run([sys.executable, str(script or COLAB / "essai_gpu.py"), *map(str, arguments)],
                          capture_output=True, text=True, cwd=cwd, env=env or environnement_cpu(), timeout=600)


@pytest.fixture(scope="module")
def executions(tmp_path_factory):
    """executions(graine, epoques, essai_n) : un essai observé, mis en cache pour le module."""
    pytest.importorskip("torch")
    base = tmp_path_factory.mktemp("essais")
    observateur = base / "observateur.py"
    observateur.write_text(OBSERVATEUR, encoding="utf-8")
    cache = {}

    def executer(graine, epoques=5, numero=0):
        cle = (graine, epoques, numero)
        if cle not in cache:
            dossier = base / f"g{graine}_e{epoques}_{numero}"
            rapport = base / f"g{graine}_e{epoques}_{numero}.json"
            debut = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
            # TZ à UTC+12 : un horodatage en heure locale se verrait.
            r = subprocess.run(
                [sys.executable, str(observateur), str(COLAB / "essai_gpu.py"), str(rapport), "--sortie",
                 str(dossier), "--commit", "1234567890" * 4, "--epoques", str(epoques), "--graine", str(graine)],
                capture_output=True, text=True, env=environnement_cpu(TZ="Etc/GMT-12"), timeout=600)
            fin = datetime.datetime.now(datetime.timezone.utc)
            assert r.returncode == 0, f"graine {graine} : {r.stdout}{r.stderr}"
            cache[cle] = {"dossier": dossier, "debut": debut, "fin": fin, **json.loads(rapport.read_text())}
        return cache[cle]

    return executer


GRAINES_D_ESSAI = sorted({0, GRAINE_FIXE, GRAINE_VARIABLE % 2**32, 2**32 - 1})


@pytest.mark.parametrize("graine", GRAINES_D_ESSAI)
def test_essai_apprend(executions, graine):
    mesures = lire(executions(graine)["dossier"], "mesures.json")
    pertes = mesures["perte_par_epoque"]
    assert len(pertes) == 5 and all(math.isfinite(p) and p >= 0 for p in pertes), f"graine {graine} : {pertes}"
    assert pertes[-1] < 0.8 * pertes[0], f"graine {graine} : la perte ne baisse pas : {pertes}"
    assert pertes[-1] < math.log(2), f"graine {graine} : perte au niveau du hasard : {pertes}"
    assert mesures["exactitude_evaluation"] >= 0.75, f"graine {graine} : {mesures['exactitude_evaluation']}"


@pytest.mark.parametrize("graine", GRAINES_D_ESSAI)
def test_essai_evaluation_tenue_a_l_ecart(executions, graine):
    x = executions(graine)
    entrainement, evaluation = set(x["entrainement"]), set(x["evaluation"])
    assert len(entrainement) >= 100 and len(evaluation) >= 100, (graine, len(entrainement), len(evaluation))
    assert not entrainement & evaluation, f"graine {graine} : {len(entrainement & evaluation)} exemples communs"
    n = len(x["evaluation"])
    exactitude = lire(x["dossier"], "mesures.json")["exactitude_evaluation"]
    assert abs(exactitude * n - round(exactitude * n)) < 0.01, (graine, exactitude, n)


@pytest.mark.parametrize("epoques", [1, 3])
def test_essai_epoques_effectives(executions, epoques):
    """Chaque exemple d'entraînement est parcouru EPOQUES fois au plus, et autant de fois en tout."""
    x = executions(GRAINE_FIXE, epoques)
    mesures = lire(x["dossier"], "mesures.json")
    assert len(mesures["perte_par_epoque"]) == epoques and len(mesures["duree_par_epoque_s"]) == epoques
    occurrences = {}
    for e in x["entrainement"]:
        occurrences[e] = occurrences.get(e, 0) + 1
    assert set(occurrences.values()) == {epoques}
    assert lire(x["dossier"])["parametres"]["epoques"] == epoques


@pytest.mark.parametrize("graine", [GRAINE_FIXE, GRAINE_VARIABLE % 2**32])
def test_essai_deterministe_a_graine_egale(executions, graine):
    a, b = executions(graine, 3, 0), executions(graine, 3, 1)
    assert a["entrainement"] == b["entrainement"] and a["evaluation"] == b["evaluation"]
    assert a["sauves"] == b["sauves"]
    ma, mb = (lire(x["dossier"], "mesures.json") for x in (a, b))
    assert ma["perte_par_epoque"] == mb["perte_par_epoque"]
    assert ma["exactitude_evaluation"] == mb["exactitude_evaluation"]


@pytest.mark.parametrize("graine,autre", [(0, GRAINE_FIXE), (GRAINE_FIXE, 2**32 - 1),
                                          (GRAINE_VARIABLE % 2**32, (GRAINE_VARIABLE + 1) % 2**32)])
def test_essai_les_donnees_dependent_de_la_graine(executions, graine, autre):
    a, b = executions(graine), executions(autre)
    donnees_a = set(a["entrainement"]) | set(a["evaluation"])
    donnees_b = set(b["entrainement"]) | set(b["evaluation"])
    assert donnees_a != donnees_b, f"graines {graine} et {autre} : mêmes données"
    assert set(a["evaluation"]) != set(b["evaluation"]), f"graines {graine} et {autre} : même évaluation"


def test_essai_modele_sauve_est_le_modele_entraine(executions):
    x = executions(GRAINE_FIXE)
    assert x["finaux"] and sorted(x["sauves"]) == sorted(x["finaux"])


def test_essai_sortie_et_manifeste(executions):
    x = executions(GRAINE_FIXE, 3)
    dossier = x["dossier"]
    assert sorted(p.name for p in dossier.iterdir()) == ["manifeste.json", "mesures.json", "modele.pt"]
    doit_passer(dossier)
    m = lire(dossier)
    assert "format" in m and m["commit"] == "1234567890" * 4
    assert re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z", m["horodatage_utc"])
    instant = datetime.datetime.strptime(m["horodatage_utc"], "%Y-%m-%dT%H:%M:%SZ").replace(
        tzinfo=datetime.timezone.utc)
    assert x["debut"] <= instant <= x["fin"], (x["debut"], instant, x["fin"])
    assert m["peripherique"] == "cpu" and m["gpu"] is None
    assert m["versions"]["python"] == platform.python_version() and m["versions"]["torch"] == x["torch"]
    assert m["parametres"]["graine"] == GRAINE_FIXE and m["parametres"]["epoques"] == 3
    assert sorted(e["nom"] for e in m["fichiers"]) == ["mesures.json", "modele.pt"]
    for e in m["fichiers"]:
        octets = (dossier / e["nom"]).read_bytes()
        assert e["taille"] == len(octets) and e["sha256"] == sha256(octets)
    mesures = lire(dossier, "mesures.json")
    assert mesures["duree_totale_s"] > 0 and mesures["debit_exemples_par_s"] > 0
    assert all(d > 0 for d in mesures["duree_par_epoque_s"])


@pytest.mark.parametrize("existant", [False, True])
def test_essai_hors_du_depot_avec_les_seuls_arguments_obligatoires(tmp_path, existant):
    """Copié seul dans un dossier vide : aucune donnée du dépôt n'est nécessaire. Un --sortie vide existant convient."""
    pytest.importorskip("torch")
    script = tmp_path / "essai_gpu.py"
    shutil.copy(COLAB / "essai_gpu.py", script)
    dossier = tmp_path / "a" / "b" / "sortie"
    if existant:
        dossier.mkdir(parents=True)
    r = essai("--sortie", dossier, "--commit", "0" * 40, script=script, cwd=tmp_path)
    assert r.returncode == 0, r.stdout + r.stderr
    doit_passer(dossier)
    parametres = lire(dossier)["parametres"]
    assert parametres["epoques"] == len(lire(dossier, "mesures.json")["perte_par_epoque"]) >= 1
    assert type(parametres["graine"]) is int and 0 <= parametres["graine"] <= 2**32 - 1


def refus(r):
    assert r.returncode != 0, r.stdout + r.stderr
    assert "Traceback" not in r.stderr, r.stderr[-2000:]


@pytest.mark.parametrize("absent", ["--commit", "--sortie"])
def test_essai_arguments_obligatoires(tmp_path, absent):
    pytest.importorskip("torch")
    arguments = {"--commit": "0" * 40, "--sortie": str(tmp_path / "s")}
    del arguments[absent]
    r = essai(*[x for paire in arguments.items() for x in paire], cwd=tmp_path)
    refus(r)
    assert list(tmp_path.iterdir()) == []


@pytest.mark.parametrize("contenu", ["deja", ".cache", "sous-dossier"])
def test_essai_refuse_un_dossier_non_vide(tmp_path, contenu):
    pytest.importorskip("torch")
    if contenu == "sous-dossier":
        (tmp_path / contenu).mkdir()
    else:
        (tmp_path / contenu).write_text("x")
    refus(essai("--sortie", tmp_path, "--commit", "0" * 40, "--epoques", 1))
    assert [p.name for p in tmp_path.iterdir()] == [contenu]


@pytest.mark.parametrize("octets", [b"x", b""])
def test_essai_refuse_un_fichier(tmp_path, octets):
    pytest.importorskip("torch")
    fichier = tmp_path / "sortie"
    fichier.write_bytes(octets)
    refus(essai("--sortie", fichier, "--commit", "0" * 40, "--epoques", 1))
    assert fichier.read_bytes() == octets and [p.name for p in tmp_path.iterdir()] == ["sortie"]


@pytest.mark.parametrize("graine", ["-1", str(-2**63), str(2**32), str(2**63), str(2**64), "9" * 40, "1.5", "abc"])
def test_essai_refuse_la_graine_avant_de_creer(tmp_path, graine):
    pytest.importorskip("torch")
    r = essai(f"--graine={graine}", "--sortie", tmp_path / "a" / "b", "--commit", "0" * 40, "--epoques", 1)
    refus(r)
    assert list(tmp_path.iterdir()) == []


@pytest.mark.parametrize("graine", GRAINES_DE_CAS)
def test_essai_graines_hors_bornes_generees(tmp_path, graine):
    pytest.importorskip("torch")
    alea = random.Random(graine)
    for hors in (alea.randrange(2**32, 2**70), -alea.randrange(1, 2**70)):
        refus(essai(f"--graine={hors}", "--sortie", tmp_path / "s", "--commit", "0" * 40, "--epoques", 1))
        assert list(tmp_path.iterdir()) == [], (graine, hors)


# ==================================================================================================================
# Le carnet : structure
# ==================================================================================================================

def carnet():
    return json.loads(CARNET.read_text(encoding="utf-8"))


def texte_source(cellule):
    return "".join(cellule["source"])


def sources_du_code():
    return [texte_source(c) for c in carnet()["cells"] if c["cell_type"] == "code"]


def defauts_de_format(nb):
    defauts = []
    if nb.get("nbformat") != 4 or type(nb.get("nbformat_minor")) is not int:
        defauts.append("version")
    if not isinstance(nb.get("metadata"), dict) or not isinstance(nb.get("cells"), list) or not nb["cells"]:
        return defauts + ["structure"]
    identifiants = [c.get("id") for c in nb["cells"]]
    if nb.get("nbformat_minor", 0) >= 5 and (None in identifiants or len(set(identifiants)) != len(identifiants)):
        defauts.append("identifiants")
    for i, c in enumerate(nb["cells"]):
        if c.get("cell_type") not in ("code", "markdown", "raw") or "source" not in c or "metadata" not in c:
            defauts.append(f"cellule {i}")
        elif c["cell_type"] == "code":
            if c.get("outputs") != [] or "execution_count" not in c or c["execution_count"] is not None:
                defauts.append(f"sortie enregistrée {i}")
        elif "outputs" in c or "execution_count" in c:
            defauts.append(f"cellule {i}")
    return defauts


def test_carnet_format_nbformat_4_sans_sortie():
    assert defauts_de_format(carnet()) == []
    for source in sources_du_code():
        compile(source, str(CARNET), "exec")  # exécutable tel quel : c'est ce que fait l'exécution plus bas


@pytest.mark.parametrize("alteration", [{"outputs": [{"output_type": "stream", "name": "stdout", "text": "x"}]},
                                        {"execution_count": 0}, {"execution_count": 3}])
def test_carnet_le_controle_voit_une_sortie_enregistree(alteration):
    nb = carnet()
    next(c for c in nb["cells"] if c["cell_type"] == "code").update(alteration)
    assert defauts_de_format(nb)


INTERDITS = (r"ngrok", r"cloudflared", r"localtunnel", r"\bssh", r"colab_ssh", r"tailscale",
             r"\bpip[0-9.]*\b[^\n]{0,40}\binstall\b", r"[!%]\s*pip")


def interdits(textes):
    return [motif for motif in INTERDITS for t in textes if re.search(motif, t.lower())]


def test_carnet_sans_tunnel_ni_installation():
    assert interdits(sources_du_code()) == []


@pytest.mark.parametrize("ligne", ["from pyngrok import ngrok", "!cloudflared tunnel", "run(['ssh', '-R'])",
                                   "run(['pip', 'install', '.'])", "!pip install -e .",
                                   "run([sys.executable, '-m', 'pip', 'install', '.'])", "run('pip -q install .')",
                                   "run(['pip3', '--quiet', 'install', '.'])"])
def test_carnet_le_controle_voit_un_interdit(ligne):
    assert interdits([ligne])


def parametres_assignes(source):
    return {n.id for noeud in ast.parse(source).body if isinstance(noeud, (ast.Assign, ast.AnnAssign))
            for cible in (noeud.targets if isinstance(noeud, ast.Assign) else [noeud.target])
            for n in ast.walk(cible) if isinstance(n, ast.Name)}


def test_carnet_une_cellule_de_parametres():
    assert [s for s in sources_du_code() if set(PARAMETRES) <= parametres_assignes(s)], "cellule de paramètres absente"


# ==================================================================================================================
# Le carnet : exécution réelle des cellules, google.colab et torch factices, dépôt git local
# ==================================================================================================================

JOUER = r'''
import ast, json, os, sys, types
from pathlib import Path

conf = json.loads(Path(sys.argv[1]).read_text())
montage = Path(conf["montage"])
journal = {"processus": [], "drive": [], "gpu": [], "erreur": None}

def auditer(evenement, args):
    if evenement == "subprocess.Popen":
        argv = args[1] if isinstance(args[1], (list, tuple)) else [args[1]]
        journal["processus"].append([os.fsdecode(a) for a in argv])
    elif evenement == "os.system":
        journal["processus"].append([os.fsdecode(args[0])])

sys.addaudithook(auditer)

def arbre():
    return sorted([str(p.relative_to(montage)), p.stat().st_size] for p in montage.rglob("*") if p.is_file())

def monter(point, *a, **k):
    journal["drive"].append(["mount", str(point)])
    (Path(point) / "MyDrive").mkdir(parents=True, exist_ok=True)
    for nom, cible in conf["liens"].items():
        (Path(point) / "MyDrive" / nom).symlink_to(cible, target_is_directory=True)

def demonter(*a, **k):
    journal["drive"].append(["flush", arbre()])

def disponible():
    journal["gpu"].append("is_available")
    return conf["gpu"] is not None

google, colab, drive, torch = (types.ModuleType(n) for n in ("google", "google.colab", "google.colab.drive", "torch"))
drive.mount, drive.flush_and_unmount = monter, demonter
colab.drive, google.colab = drive, colab
torch.__version__ = "0.0-factice"
torch.cuda = types.SimpleNamespace(is_available=disponible, get_device_name=lambda *a: conf["gpu"],
                                   device_count=lambda: int(conf["gpu"] is not None))
sys.modules.update({"google": google, "google.colab": colab, "google.colab.drive": drive, "torch": torch})

nb = json.loads(Path(conf["carnet"]).read_text(encoding="utf-8"))
espace = {"__name__": "__main__"}
regle = False
for rang, cellule in enumerate(c for c in nb["cells"] if c["cell_type"] == "code"):
    source = "".join(cellule["source"]).replace("/content/drive", str(montage))
    try:
        arbre_syntaxe = ast.parse(source)
        # Comme le formulaire de Colab : les valeurs sont changées dans le source de la cellule de paramètres, avant
        # son exécution (un contrôle placé dans cette cellule voit donc les valeurs demandées).
        affectations = {n.targets[0].id: n for n in arbre_syntaxe.body if isinstance(n, ast.Assign)
                        and len(n.targets) == 1 and isinstance(n.targets[0], ast.Name)}
        if not regle and set(conf["parametres"]) <= set(affectations):
            for nom, valeur in conf["parametres"].items():
                affectations[nom].value = ast.copy_location(ast.Constant(valeur), affectations[nom].value)
            regle = True
        exec(compile(arbre_syntaxe, f"cellule{rang}", "exec"), espace)
    except BaseException as e:
        journal["erreur"] = {"type": type(e).__name__, "message": str(e)[:500], "cellule": rang}
        break
journal["parametres_regles"] = regle
journal["arbre"] = arbre() if montage.exists() else []
sys.stdout.flush()
Path(conf["journal"]).write_text(json.dumps(journal))
'''

# Substitut d'essai_gpu.py dans le dépôt local : note ce qu'il reçoit et l'état du clone d'où il est lancé.
ESPION = r'''
import argparse, json, os, subprocess, sys
from pathlib import Path

p = argparse.ArgumentParser(allow_abbrev=False)
p.add_argument("--commit", required=True)
p.add_argument("--sortie", required=True)
p.add_argument("--epoques")
p.add_argument("--graine")
a = p.parse_args()
depot = Path(__file__).resolve().parents[2]

def git(*c):
    return subprocess.run(["git", "-C", str(depot), *c], capture_output=True, text=True).stdout.strip()

Path(os.environ["ESPION"]).write_text(json.dumps({
    "commit": a.commit, "sortie": a.sortie, "epoques": a.epoques, "graine": a.graine, "marque": "@MARQUE@",
    "tete": git("rev-parse", "HEAD"), "peu_profond": git("rev-parse", "--is-shallow-repository")}))
if os.environ.get("ESPION_ECHOUE"):
    sys.exit(3)
sortie = Path(a.sortie).resolve()
if sortie.is_relative_to(os.environ["ZONE_ESPION"]):
    sortie.mkdir(parents=True, exist_ok=True)
    (sortie / "manifeste.json").write_text(json.dumps({"espion": True}))
'''

BRANCHE_A_BARRE = "claude/essai-relais"
# Des références dont le nom est hexadécimal sans avoir 40 caractères : git les résout, le carnet doit les refuser.
NOMS_HEXA = ("cafe123", "a" * 39, "c" * 41)


def git(depot, *arguments):
    env = {**os.environ, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1"}
    return subprocess.run(["git", "-C", str(depot), "-c", "user.name=essai", "-c", "user.email=essai@invalid",
                           "-c", "commit.gpgsign=false", *arguments],
                          capture_output=True, text=True, check=True, env=env).stdout.strip()


def construire_depot(depot, essai_reel=False):
    """main : « ancien » puis « tete » ; une branche à « / » avec son propre commit."""
    (depot / "outils" / "colab").mkdir(parents=True)
    git(depot, "init", "-q", "-b", "main")
    commits = {}

    def commiter(nom):
        cible = depot / "outils" / "colab" / "essai_gpu.py"
        if essai_reel:
            shutil.copy(COLAB / "essai_gpu.py", cible)
            (depot / "marque").write_text(nom)
        else:
            cible.write_text(ESPION.replace("@MARQUE@", nom), encoding="utf-8")
        git(depot, "add", "-A")
        git(depot, "commit", "-q", "-m", nom)
        commits[nom] = git(depot, "rev-parse", "HEAD")

    commiter("ancien")
    commiter("tete")
    git(depot, "checkout", "-q", "-b", BRANCHE_A_BARRE)
    commiter("branche")
    git(depot, "checkout", "-q", "main")
    for nom in NOMS_HEXA:
        git(depot, "branch", nom, commits["ancien"])
    return commits


@pytest.fixture(scope="module")
def depot_local(tmp_path_factory):
    depot = tmp_path_factory.mktemp("depot") / "oedipamaas"
    return depot, construire_depot(depot)


def jouer(dossier, depot, parametres, *, gpu=None, smi="absent", liens=None, echec=False):
    """Joue toutes les cellules de code du carnet dans un processus neuf. `smi` : absent, present ou panne."""
    dossier = dossier.resolve()
    dossier.mkdir(parents=True, exist_ok=True)
    binaires = dossier / "bin"
    binaires.mkdir()
    (binaires / "git").symlink_to(shutil.which("git"))  # le PATH ne contient que git et, au besoin, nvidia-smi
    if smi != "absent":
        script = binaires / "nvidia-smi"
        script.write_text("#!/bin/sh\n" + (f"echo '{gpu}'\n" if smi == "present" else
                                           "echo 'NVIDIA-SMI has failed'\nexit 9\n"))
        script.chmod(0o755)
    montage = dossier / "content" / "drive"
    conf = {"carnet": str(CARNET), "montage": str(montage), "parametres": parametres, "gpu": gpu,
            "liens": liens or {}, "journal": str(dossier / "journal.json")}
    (dossier / "conf.json").write_text(json.dumps(conf))
    (dossier / "jouer.py").write_text(JOUER, encoding="utf-8")
    temporaire = dossier / "tmp"
    temporaire.mkdir()
    env = environnement_cpu(
        PATH=str(binaires), TMPDIR=str(temporaire), HOME=str(dossier), TZ="Etc/GMT-12",
        ESPION=str(dossier / "espion.json"), ZONE_ESPION=str(dossier),
        GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1", GIT_ALLOW_PROTOCOL="file",
        GIT_CONFIG_COUNT="1", GIT_CONFIG_KEY_0=f"url.file://{depot}.insteadOf", GIT_CONFIG_VALUE_0=URL)
    if echec:
        env["ESPION_ECHOUE"] = "1"
    debut = datetime.datetime.now(datetime.timezone.utc)
    r = subprocess.run([sys.executable, str(dossier / "jouer.py"), str(dossier / "conf.json")], capture_output=True,
                       text=True, cwd=dossier, env=env, timeout=600)
    fin = datetime.datetime.now(datetime.timezone.utc)
    assert r.returncode == 0, r.stdout + r.stderr
    journal = json.loads((dossier / "journal.json").read_text())
    espion = dossier / "espion.json"
    journal.update(essai=json.loads(espion.read_text()) if espion.exists() else None, affiche=r.stdout + r.stderr,
                   mon_drive=montage / "MyDrive", montage=montage, debut=debut, fin=fin)
    return journal


def parametres(**plus):
    return {"BRANCHE": "main", "COMMIT": "", "DOSSIER_DRIVE": "oedipamaas_colab", "EPOQUES": 3, "GRAINE": 1234, **plus}


def reussite(j):
    assert j["erreur"] is None, (j["erreur"], j["affiche"][-2000:])
    assert j["parametres_regles"] and j["essai"] is not None, j["affiche"][-2000:]
    return j["essai"]


def sous_commandes_git(j):
    return [mot for argv in j["processus"] if argv and Path(argv[0]).name == "git" for mot in argv[1:]]


def verifier_sortie_demandee(j, dossier_drive, commit):
    """--sortie = <MyDrive>/<DOSSIER_DRIVE>/<horodatage UTC>_<commit court>."""
    sortie = Path(j["essai"]["sortie"])
    assert sortie.is_absolute()
    assert sortie.parent.resolve() == (j["mon_drive"] / dossier_drive).resolve(), sortie
    assert sortie.resolve().is_relative_to(j["mon_drive"].resolve()), sortie
    horodatage, _, court = sortie.name.rpartition("_")
    assert 4 <= len(court) < 40 and commit.startswith(court), sortie.name
    chiffres = re.sub(r"[^0-9]", "", horodatage)
    assert len(chiffres) >= 12, sortie.name
    instant = datetime.datetime.strptime(chiffres[:12], "%Y%m%d%H%M").replace(tzinfo=datetime.timezone.utc)
    minute = datetime.timedelta(minutes=1)
    assert j["debut"] - minute <= instant <= j["fin"] + minute, (sortie.name, j["debut"])


@pytest.mark.parametrize("branche,nom", [("main", "tete"), (BRANCHE_A_BARRE, "branche")])
def test_carnet_execution_a_la_tete_de_la_branche(tmp_path, depot_local, branche, nom):
    depot, commits = depot_local
    j = jouer(tmp_path, depot, parametres(BRANCHE=branche))
    recu = reussite(j)
    assert recu["marque"] == nom and recu["tete"] == commits[nom]
    assert recu["commit"] == commits[nom]  # le commit effectif, alors que COMMIT est vide
    assert recu["peu_profond"] == "true"
    assert any(URL in argv or URL + ".git" in argv for argv in j["processus"])
    assert (recu["epoques"], recu["graine"]) == ("3", "1234")
    assert j["drive"][0] == ["mount", str(j["montage"])]
    verifier_sortie_demandee(j, "oedipamaas_colab", commits[nom])
    assert interdits([" ".join(argv) for argv in j["processus"]]) == []


@pytest.mark.parametrize("branche,cible", [("main", "ancien"), ("main", "tete"), ("main", "branche"),
                                           (BRANCHE_A_BARRE, "ancien")])
def test_carnet_execution_au_commit_demande(tmp_path, depot_local, branche, cible):
    depot, commits = depot_local
    recu = reussite(jouer(tmp_path, depot, parametres(BRANCHE=branche, COMMIT=commits[cible])))
    assert recu["marque"] == cible, "le code exécuté n'est pas celui du commit demandé"
    assert recu["tete"] == recu["commit"] == commits[cible]
    assert Path(recu["sortie"]).name.rpartition("_")[2] == commits[cible][:len(
        Path(recu["sortie"]).name.rpartition("_")[2])]


@pytest.mark.parametrize("forme", ["court", "39", "41", "non_hexa", "HEAD", "main", "option"])
def test_carnet_refuse_un_commit_mal_forme(tmp_path, depot_local, forme):
    depot, commits = depot_local
    sha = commits["ancien"]
    commit = {"court": sha[:7], "39": sha[:39], "41": sha + "0", "non_hexa": "g" * 40, "HEAD": "HEAD",
              "main": "main", "option": "--upload-pack=true"}[forme]
    j = jouer(tmp_path, depot, parametres(COMMIT=commit))
    assert j["erreur"] is not None and j["essai"] is None, (commit, j["affiche"][-1000:])
    assert j["arbre"] == []


@pytest.mark.parametrize("nom", NOMS_HEXA)
def test_carnet_refuse_un_commit_que_git_resoudrait(tmp_path, depot_local, nom):
    j = jouer(tmp_path, depot_local[0], parametres(BRANCHE=nom, COMMIT=nom))
    assert j["erreur"] is not None and j["essai"] is None, (nom, j["affiche"][-1000:])
    assert j["arbre"] == []


@pytest.mark.parametrize("nom,valeur", [("COMMIT", "0" * 40), ("BRANCHE", "absente"), ("BRANCHE", "claude/absente")])
def test_carnet_sans_repli_si_la_reference_n_existe_pas(tmp_path, depot_local, nom, valeur):
    j = jouer(tmp_path, depot_local[0], parametres(**{nom: valeur}))
    assert j["erreur"] is not None and j["essai"] is None, j["affiche"][-1000:]
    assert j["arbre"] == []


@pytest.mark.parametrize("epoques,graine", [(1, 0), (7, 2**32 - 1)])
def test_carnet_transmet_epoques_et_graine(tmp_path, depot_local, epoques, graine):
    recu = reussite(jouer(tmp_path, depot_local[0], parametres(EPOQUES=epoques, GRAINE=graine)))
    assert (recu["epoques"], recu["graine"]) == (str(epoques), str(graine))


def test_carnet_s_arrete_si_l_essai_echoue(tmp_path, depot_local):
    j = jouer(tmp_path, depot_local[0], parametres(), echec=True)
    assert j["essai"] is not None and j["erreur"] is not None, j["affiche"][-1000:]


@pytest.mark.parametrize("dossier", ["essais", "a/b/c", "dossier avec espaces", "a..b/.cache", "...", "..a/b.."])
def test_carnet_dossier_drive_admis(tmp_path, depot_local, dossier):
    depot, commits = depot_local
    j = jouer(tmp_path, depot, parametres(DOSSIER_DRIVE=dossier))
    reussite(j)
    verifier_sortie_demandee(j, dossier, commits["tete"])


def refus_avant_le_clone(j):
    assert j["erreur"] is not None, j["affiche"][-1000:]
    assert j["essai"] is None
    assert not {"clone", "fetch", "init", "ls-remote"} & set(sous_commandes_git(j)), j["processus"]
    assert j["arbre"] == []


@pytest.mark.parametrize("dossier", ["", "..", "../x", "a/..", "a/../..", "a/../b", ".", "./x", "x/.", "a/./b", "a//b",
                                     "a/", "/oedipamaas_colab", "/", "//x"])
def test_carnet_refuse_le_dossier_drive_avant_le_clone(tmp_path, depot_local, dossier):
    if dossier == "/oedipamaas_colab":
        dossier = str(tmp_path / "hors_drive")  # absolu, mais dans le brouillon si le carnet ne refusait pas
    j = jouer(tmp_path, depot_local[0], parametres(DOSSIER_DRIVE=dossier))
    refus_avant_le_clone(j)
    assert not (tmp_path / "hors_drive").exists()


def test_carnet_refuse_un_dossier_absolu_meme_sous_mon_drive(tmp_path, depot_local):
    absolu = str(tmp_path.resolve() / "content" / "drive" / "MyDrive" / "x")
    refus_avant_le_clone(jouer(tmp_path, depot_local[0], parametres(DOSSIER_DRIVE=absolu)))


@pytest.mark.parametrize("graine", GRAINES_DE_CAS)
def test_carnet_dossier_drive_genere(tmp_path, depot_local, graine):
    depot, commits = depot_local
    alea = random.Random(graine)
    lettres = string.ascii_letters + string.digits + " -_.é"

    def composant():
        while True:
            c = "".join(alea.choices(lettres, k=alea.randrange(1, 9))).strip()
            if c not in ("", ".", ".."):
                return c

    for i in range(3):
        composants = [composant() for _ in range(alea.randrange(1, 4))]
        bon = "/".join(composants)
        j = jouer(tmp_path / f"bon{i}", depot, parametres(DOSSIER_DRIVE=bon))
        reussite(j)
        verifier_sortie_demandee(j, bon, commits["tete"])
        composants.insert(alea.randrange(len(composants) + 1), alea.choice(["", ".", ".."]))
        mauvais = "/".join(composants) or "."
        refus_avant_le_clone(jouer(tmp_path / f"mauvais{i}", depot, parametres(DOSSIER_DRIVE=mauvais)))


@pytest.mark.parametrize("dossier", ["lien", "lien/sous"])
def test_carnet_refuse_une_sortie_qui_quitte_mon_drive_par_un_lien(tmp_path, depot_local, dossier):
    ailleurs = tmp_path.resolve() / "ailleurs"
    ailleurs.mkdir()
    j = jouer(tmp_path, depot_local[0], parametres(DOSSIER_DRIVE=dossier), liens={"lien": str(ailleurs)})
    assert j["erreur"] is not None and j["essai"] is None, j["affiche"][-1000:]
    assert list(ailleurs.iterdir()) == []


def test_carnet_admet_un_lien_qui_reste_sous_mon_drive(tmp_path, depot_local):
    cible = tmp_path.resolve() / "content" / "drive" / "MyDrive" / "vrai"
    cible.mkdir(parents=True)
    j = jouer(tmp_path, depot_local[0], parametres(DOSSIER_DRIVE="lien"), liens={"lien": str(cible)})
    reussite(j)


@pytest.mark.parametrize("gpu,smi", [("GPU-FACTICE-T4", "present"), (None, "absent"), (None, "panne"),
                                     (None, "present")])
def test_carnet_verifie_le_gpu_sans_en_exiger(tmp_path, depot_local, gpu, smi):
    j = jouer(tmp_path, depot_local[0], parametres(), gpu=gpu, smi=smi)
    reussite(j)
    assert j["gpu"] or any(Path(argv[0]).name == "nvidia-smi" for argv in j["processus"] if argv)
    if gpu:
        assert gpu in j["affiche"]


def test_carnet_termine_par_flush_et_rappel_d_archivage(tmp_path, depot_local):
    j = jouer(tmp_path, depot_local[0], parametres())
    reussite(j)
    assert [e[0] for e in j["drive"]] == ["mount", "flush"]
    ecrits = j["drive"][-1][1]
    assert any(nom.endswith("manifeste.json") for nom, _ in ecrits), ecrits
    assert j["arbre"] == ecrits  # rien n'est écrit dans Drive après le flush
    assert "archiv" in j["affiche"].lower()


def test_carnet_de_bout_en_bout_sur_cpu(tmp_path):
    """Le vrai essai_gpu.py, lancé par le carnet sans GPU : sortie conforme dans Drive, manifeste qui dit « cpu »."""
    pytest.importorskip("torch")
    depot = tmp_path / "depot"
    commits = construire_depot(depot, essai_reel=True)
    j = jouer(tmp_path / "jeu", depot, parametres(BRANCHE=BRANCHE_A_BARRE, EPOQUES=2, GRAINE=99))
    assert j["erreur"] is None, (j["erreur"], j["affiche"][-2000:])
    dossiers = list((j["mon_drive"] / "oedipamaas_colab").iterdir())
    assert len(dossiers) == 1
    doit_passer(dossiers[0])
    m = lire(dossiers[0])
    assert m["commit"] == commits["branche"] and commits["branche"].startswith(dossiers[0].name.rpartition("_")[2])
    assert m["peripherique"] == "cpu" and m["gpu"] is None
    assert (m["parametres"]["epoques"], m["parametres"]["graine"]) == (2, 99)
    assert [e[0] for e in j["drive"]] == ["mount", "flush"]
