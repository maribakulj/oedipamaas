"""Cas calculés à la main pour l'évaluateur X7.6 / X7.7 / rôles (outils/sel/evaluer_x7_67.py)."""

import importlib.util
import sys
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RACINE / "outils" / "sel"))
spec = importlib.util.spec_from_file_location("evaluer_x7_67", RACINE / "outils" / "sel" / "evaluer_x7_67.py")
ev = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ev)


def _ref(etiquettes, x=False, langue="fr"):
    return {"langue": langue, "x": x, "m": ("non", "non"), "sens": etiquettes}


def test_identite_paires_et_ensembles():
    reference = {
        "o1": _ref({"o1-a": ("A", "A"), "o1-b": ("N", "N")}),
        "o2": _ref({"o2-a": ("A", "A"), "o2-b": ("A", "P")}),
        "o3": _ref({"o3-a": ("N", "N"), "o3-b": ("A", "A")}),
        "o4": _ref({"o4-a": ("A", "A"), "o4-b": ("A", "A")}, x=True),
        "o5": _ref({"o5-a": ("N", "N"), "o5-b": ("N", "N")}),
    }
    occ = {o: {"texte": "t1"} for o in reference}
    occ["o3"] = {"texte": "t2"}
    mots_de = {o: (("fr", "n", "roi"), {f"{o}-a": "10", f"{o}-b": "20"}) for o in reference}
    mots_de["o3"] = (("fr", "n", "roi"), {"o3-a": "10", "o3-b": "20"})
    paires = ev.identite_paires(reference, occ, mots_de)
    # o4 est X ; o3 est seule dans t2 ; restent (o1,o2), (o1,o5), (o2,o5)
    assert [(p["a"], p["b"]) for p in paires] == [("o1", "o2"), ("o1", "o5"), ("o2", "o5")]
    lignes = ev.mesurer_identite(paires, reference, mots_de)
    # o1 : A = {10} ; o2 : A = {10} (20 n'est que A/P) ; A ou P = {10} et {10, 20}
    assert lignes[0]["strict_coupe"] == 1.0 and lignes[0]["strict_egal"] == 1.0 and lignes[0]["indulgent_coupe"] == 1.0
    # o5 n'a aucun sens A : hors dénominateur
    assert lignes[1]["strict_coupe"] is None and lignes[1]["indulgent_coupe"] is None
    res = ev.resumer_identite(lignes)
    assert res["fr"]["strict_coupe"]["n"] == 1 and res["fr"]["strict_coupe"]["valeur"] == 1.0
    assert res["en"]["strict_coupe"]["paires"] == 0 and res["en"]["strict_coupe"]["valeur"] is None


def test_identite_differente():
    reference = {"o1": _ref({"o1-a": ("A", "A"), "o1-b": ("N", "N")}), "o2": _ref({"o2-a": ("N", "N"), "o2-b": ("A", "A")})}
    occ = {o: {"texte": "t"} for o in reference}
    mots_de = {o: (("fr", "n", "roi"), {f"{o}-a": "10", f"{o}-b": "20"}) for o in reference}
    lignes = ev.mesurer_identite(ev.identite_paires(reference, occ, mots_de), reference, mots_de)
    assert lignes[0]["strict_coupe"] == 0.0 and lignes[0]["indulgent_coupe"] == 0.0


def test_configurer_fixe_les_politiques_des_modules_importes():
    ev.configurer(("b2", "b3"))
    assert ev.ev.POLITIQUES == ("b2", "b3") and ev.ev.AFFICHEES == ("B0", "b2", "b3")


def test_reproduction_de_x7_34(tmp_path):
    entete = "occurrence\tsens\tpolitique\tgroupe\n"
    ancien = tmp_path / "ancien.tsv"
    ancien.write_text(entete + "o\to-a\tb2\t1\no\to-a\tdomaines\t1\n", encoding="utf-8")
    nouveau = tmp_path / "nouveau.tsv"
    nouveau.write_text(entete + "o\to-a\tb2\t1\no\to-a\troles\t1\n", encoding="utf-8")
    assert ev.controler_reproduction(nouveau, ancien) == 1
    nouveau.write_text(entete + "o\to-a\tb2\t2\n", encoding="utf-8")
    with pytest.raises(ev.Erreur):
        ev.controler_reproduction(nouveau, ancien)


def test_personne_par_fermeture():
    hyper = {"00007846": [], "10000000": ["00007846"], "20000000": ["30000000"], "30000000": []}
    assert ev.est_personne("wn30:10000000-n", hyper)
    assert not ev.est_personne("wn30:20000000-n", hyper)
    assert not ev.est_personne("wn30:10000000-v", hyper)
    assert not ev.est_personne("aat:300410287", hyper)


def test_succes_et_abandon_4_7():
    assert ev.succes_abandon({"valeur": 0.06, "ic95": [0.01, 0.1]}) == {"succes_4_7": True, "abandon_4_7": False}
    assert ev.succes_abandon({"valeur": 0.06, "ic95": [-0.01, 0.1]}) == {"succes_4_7": False, "abandon_4_7": False}
    assert ev.succes_abandon({"valeur": 0.0, "ic95": [-0.02, 0.02]}) == {"succes_4_7": False, "abandon_4_7": True}


def test_noeuds_un_seul_lemme_par_occurrence(tmp_path):
    f = tmp_path / "noeuds.tsv"
    entete = "occurrence\tsens_fiche\tlangue\tcat\tlemme\tnoeud_k\n"
    f.write_text(entete + "o\to-a\tfr\tn\troi\t1\no\to-b\tfr\tn\treine\t2\n", encoding="utf-8")
    with pytest.raises(ev.Erreur):
        ev.lire_noeuds(f)
    f.write_text(entete + "o\to-a\tfr\tn\troi\t1\no\to-b\tfr\tn\troi\t2\n", encoding="utf-8")
    assert ev.lire_noeuds(f) == {"o": (("fr", "n", "roi"), {"o-a": "1", "o-b": "2"})}
