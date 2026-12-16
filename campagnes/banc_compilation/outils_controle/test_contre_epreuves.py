"""Compare le verdict du contrôle R-F1 au verdict attendu de chaque contre-épreuve.
ATTENDU.json a été écrit d'après le guide v2.1 avant la première exécution du contrôle ; il ne se modifie pas
d'après les sorties du contrôle."""
import importlib.util
import json
import pathlib

import pytest

ICI = pathlib.Path(__file__).resolve().parent
CE = ICI / "contre_epreuves"
ATTENDU = json.loads((CE / "ATTENDU.json").read_text(encoding="utf-8"))

spec = importlib.util.spec_from_file_location("controle_conformite", ICI / "controle_conformite.py")
cc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cc)


@pytest.mark.parametrize("nom", sorted(ATTENDU))
def test_verdict_attendu(nom):
    fiche = json.loads((CE / nom).read_text(encoding="utf-8"))
    r = cc.controler_fiche(fiche)
    assert r["verdict"] == ATTENDU[nom]["verdict"], r["raison"]


def test_comptes_minimaux():
    v = [a["verdict"] for a in ATTENDU.values()]
    assert v.count("non_conforme") >= 4 and v.count("conforme") >= 4 and v.count("sans_objet") >= 1


def test_tous_les_fichiers_sont_attendus():
    noms = {p.name for p in CE.glob("*.json")} - {"ATTENDU.json"}
    assert noms == set(ATTENDU)
