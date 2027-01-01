"""Le contrôle de docs/INTEGRATION.md § 2 sur les vrais fichiers de outils/ci/tests_sautes.tsv, joués en mode « données
exigées » avec une base VIDE et aucune autre donnée : ce qui est à lever ne doit pas y passer en silence. Les fichiers sont
joués dans une copie de l'arbre sous tmp_path, jamais dans l'arbre. Plus de deux minutes (un processus swipl par fichier, quatre
à la fois) : lancé seulement avec OEDIPAMAAS_SAUTS_FICHIERS_REELS=1, sinon sauté."""
import os
import shutil
import subprocess
from concurrent.futures import ThreadPoolExecutor

import pytest

from sauts_commun import RACINE, SANS_SWIPL, TSV, exiger, jouer

pytestmark = [SANS_SWIPL, pytest.mark.skipif(
    os.environ.get("OEDIPAMAAS_SAUTS_FICHIERS_REELS") != "1",
    reason="SAUTÉ : les fichiers réels de tests_sautes.tsv (plusieurs minutes) ne sont joués qu'avec "
           "OEDIPAMAAS_SAUTS_FICHIERS_REELS=1")]

RANGS = [tuple(l.split("\t")) for l in TSV.read_text(encoding="utf-8").splitlines()[1:]]
FICHIERS = sorted({r[0] for r in RANGS})


@pytest.fixture(scope="module")
def sorties(tmp_path_factory):
    base = tmp_path_factory.mktemp("base_vide")
    copie = tmp_path_factory.mktemp("arbre") / "depot"
    shutil.copytree(RACINE, copie, symlinks=True, ignore=shutil.ignore_patterns(".git", "__pycache__"))

    def un(f):
        try:
            return f, jouer(copie / "tests" / "plunit" / f, exiger(base), rapport=copie / "tests" / "plunit_sauts.pl",
                            delai=420)
        except subprocess.TimeoutExpired:
            return f, None

    with ThreadPoolExecutor(4) as ex:
        return dict(ex.map(un, FICHIERS))


@pytest.mark.parametrize("fichier", FICHIERS)
def test_aucun_saut_silencieux(sorties, fichier):
    r = sorties[fichier]
    assert r is not None, "délai dépassé"
    sauts, echecs, hors = r.sauts(), {e for _, e in r.echecs()}, {e for _, e in r.hors()}
    assert set(sauts) == echecs | hors and not (echecs & hors), (set(sauts) - echecs - hors, echecs & hors)
    assert {f for f, _ in list(r.echecs()) + list(r.hors())} <= {fichier}
    if echecs:
        assert r.code != 0, r.texte[-3000:]
        assert all(m.strip() for _, m in r.echecs().values())
    classes = {g: leve.startswith("hors contrôle") for f, g, _, leve in RANGS if f == fichier}
    assert not [g for g in echecs if classes.get(g) is True], "classé hors contrôle par la liste, compté en échec"
    assert not [g for g in hors if classes.get(g) is False], "à lever d'après la liste, annoncé hors contrôle"
