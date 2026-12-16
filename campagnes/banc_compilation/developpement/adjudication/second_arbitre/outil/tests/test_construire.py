"""Tests des fonctions pures de construire.py (allocation, tirage, repérage)."""
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import construire as k  # noqa: E402


def test_allocation_proportionnelle_et_plancher():
    pool = {f"{i:02d}": n for i, n in enumerate([100, 100, 100, 100, 100, 100, 100, 100, 100, 100], 1)}
    a = k.allouer(pool, 40, 2)
    assert sum(a.values()) == 40 and set(a.values()) == {4}
    pool = {"01": 1000, "02": 5, "03": 5, "04": 990}
    a = k.allouer(pool, 40, 2)
    assert sum(a.values()) == 40 and a["02"] == 2 and a["03"] == 2
    assert a["01"] + a["04"] == 36 and abs(a["01"] - a["04"]) <= 2


def test_allocation_plafonnee_au_pool():
    a = k.allouer({"01": 1, "02": 100, "03": 100}, 20, 2)
    assert a["01"] == 1 and sum(a.values()) == 20


def faux_pool(par_lot):
    return [{"lot": l, "fichier": f"{l}/f{i}", "indice": i % 3, "point": {}} for l, n in par_lot.items() for i in range(n)]


def test_tirage_deterministe_et_independant_de_l_ordre():
    pool = faux_pool({l: 30 + 5 * int(l) for l in k.LOTS})
    a, alloc, pops = k.tirer_strate(pool, "P3", 40, 20261215)
    b, _, _ = k.tirer_strate(list(reversed(pool)), "P3", 40, 20261215)
    assert {(q["fichier"], q["indice"]) for q in a} == {(q["fichier"], q["indice"]) for q in b}
    assert len(a) == 40 and sum(alloc.values()) == 40 and all(v >= 2 for v in alloc.values())
    assert all(sum(1 for q in a if q["lot"] == l) == alloc[l] for l in k.LOTS)
    autre, _, _ = k.tirer_strate(pool, "P3", 40, 20261216)
    assert {(q["fichier"], q["indice"]) for q in a} != {(q["fichier"], q["indice"]) for q in autre}
    assert pops["01"] == 35


def point(x, y, classement, regles=()):
    return {"point": "l1.phi", "valeur_X": x, "valeur_Y": y, "classement": classement, "regles": list(regles)}


def test_reperage_mecanique():
    assert k.accord_mecanique(point("a  b", "a b", "erreur_des_deux")) == "a"
    assert k.accord_mecanique(point("a", "a", "desaccord_de_forme")) is None
    assert k.accord_mecanique(point("a", "même défaut que X", "erreur_des_deux")) == "b"
    assert k.accord_mecanique(point("a", "mêmes choix qu'en l1", "erreur_annotation")) is None
    assert k.accord_mecanique(point("a", "b", "erreur_des_deux")) is None
    assert k.accord_mecanique(point("a", "La même écriture", "erreur_des_deux")) == "b"
