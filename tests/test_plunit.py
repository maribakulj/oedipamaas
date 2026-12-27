"""Les tests Prolog (plunit) de tests/plunit, lancés par swipl : un fichier, un processus. Les tests d'UDPipe
demandent OEDIPAMAAS_UDPIPE (le binaire) et OEDIPAMAAS_MODELES (le dossier des modèles), ceux de bout en bout aussi
OEDIPAMAAS_BASE (la base compilée) ; sinon ils sont sautés. Le groupe invariant_echantillon de test_compilation_fidelite.pl
demande en plus OEDIPAMAAS_INDEX_AVANT (requetes_index.pl d'avant le chantier A) ; sans elle, il est sauté, avec un message.

Aucun saut n'est silencieux : tests/plunit_sauts.pl (chargé avant run_tests) écrit une ligne pour chaque groupe ou test dont la
condition plunit est fausse, et pour chaque test réussi dont la sortie capturée parle d'un saut ; ces lignes, comme les « SAUTÉ »
écrits directement sur les sorties, deviennent des avertissements pytest (SautPlunit), listés en fin de session. Un saut ne fait
pas échouer : il se lit."""
import os
import re
import shutil
import subprocess
import warnings
from pathlib import Path

import pytest

RACINE_TESTS = Path(__file__).resolve().parent
ICI = RACINE_TESTS / "plunit"
RAPPORT = RACINE_TESTS / "plunit_sauts.pl"

_ANSI = re.compile(r"\x1b\[[0-9;]*m")
# les lignes de plunit_sauts.pl (parfois au milieu d'une ligne de progression de plunit), ou un saut annoncé directement
_SAUT = re.compile(r"PLUNIT-(?:SAUT|MESSAGE) .*|.*(?:\bSAUTÉE?S?\b|(?i:\bsauté\b|\bsaute ?[:(])|tests? (?:is|are) blocked|PL-Unit: .* blocked).*")


class SautPlunit(UserWarning):
    """Un test ou un groupe plunit sauté (ou un saut annoncé par un test réussi)."""


def sauts_annonces(sortie):
    """Les sauts lisibles dans la sortie de swipl, dans l'ordre, sans doublon."""
    trouves = (m.group(0).strip() for ligne in _ANSI.sub("", sortie).splitlines() for m in [_SAUT.search(ligne)] if m)
    return list(dict.fromkeys(trouves))


def lancer_plunit(fichier, dossier):
    return subprocess.run(["swipl", "-g", f"use_module('{RAPPORT.as_posix()}')", "-g", "installer_plunit_sauts",
                           "-g", "run_tests", "-t", "halt", str(fichier)], capture_output=True, encoding="utf-8", errors="replace", cwd=dossier,
                          env={**os.environ, "LANG": "C.UTF-8"})


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
@pytest.mark.parametrize("fichier", sorted(ICI.glob("test_*.pl")), ids=lambda p: p.stem)
def test_plunit(fichier):
    r = lancer_plunit(fichier, fichier.parent)
    for saut in sauts_annonces(r.stdout + "\n" + r.stderr):
        warnings.warn(f"{fichier.name} : {saut}", SautPlunit)
    assert r.returncode == 0, r.stdout + r.stderr
