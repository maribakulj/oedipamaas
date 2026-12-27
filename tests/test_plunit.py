"""Les tests Prolog (plunit) de tests/plunit, lancés par swipl : un fichier, un processus. Les tests d'UDPipe
demandent OEDIPAMAAS_UDPIPE (le binaire) et OEDIPAMAAS_MODELES (le dossier des modèles), ceux de bout en bout aussi
OEDIPAMAAS_BASE (la base compilée) ; sinon ils sont sautés. Le groupe invariant_echantillon de test_compilation_fidelite.pl
demande en plus OEDIPAMAAS_INDEX_AVANT (requetes_index.pl d'avant le chantier A) ; sans elle, il est sauté, avec un message.

Sauts signalés (tests/plunit_sauts.pl, chargé avant run_tests) : chaque groupe ou test dont la condition plunit est fausse ;
chaque « SAUTÉ », « sauté », « saute : », « saute ( » ou test bloqué écrit directement sur les sorties ; chaque test réussi dont
la sortie capturée contient « sauté », « saute : », « saute: » ou « saute ( ». Ils deviennent des avertissements pytest
(SautPlunit), listés en fin de session : un saut ne fait pas échouer, il se lit. N'est pas signalé : un contrôle omis dans le
corps d'un test réussi avec une autre formulation (« n'est pas recoupée », « n'est PAS vérifiée ») ou sans rien écrire.

Une condition qui lève une erreur ou appelle un prédicat inexistant n'est pas un saut : plunit sort avec 0, le test échoue ici."""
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


# la ligne de plunit_sauts.pl, et à défaut (autre forme du message dans une autre version de SWI-Prolog) celle de plunit
_EN_ERREUR = re.compile(r"PLUNIT-ERREUR .*|^ERROR: .*\berror in condition: .*", re.M)


def conditions_en_erreur(sortie):
    """Les conditions plunit qui ont levé une erreur (dont prédicat inexistant), dans l'ordre, sans doublon."""
    return list(dict.fromkeys(m.group(0).strip() for m in _EN_ERREUR.finditer(_ANSI.sub("", sortie))))


def sauts_annonces(sortie):
    """Les sauts lisibles dans la sortie de swipl, dans l'ordre, sans doublon."""
    trouves = (m.group(0).strip() for ligne in _ANSI.sub("", sortie).splitlines() for m in [_SAUT.search(ligne)] if m)
    return list(dict.fromkeys(trouves))


def lancer_plunit(fichier, dossier, avant=()):
    """avant : des buts joués avant l'installation du rapport (les tests du rapport lui-même)."""
    preparation = [x for but in avant for x in ("-g", but)]
    return subprocess.run(["swipl", "-g", f"use_module('{RAPPORT.as_posix()}')", *preparation, "-g", "installer_plunit_sauts",
                           "-g", "run_tests", "-t", "halt", str(fichier)], capture_output=True, encoding="utf-8", errors="replace", cwd=dossier,
                          env={**os.environ, "LANG": "C.UTF-8"})


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
@pytest.mark.parametrize("fichier", sorted(ICI.glob("test_*.pl")), ids=lambda p: p.stem)
def test_plunit(fichier):
    r = lancer_plunit(fichier, fichier.parent)
    sortie = r.stdout + "\n" + r.stderr
    for saut in sauts_annonces(sortie):
        warnings.warn(f"{fichier.name} : {saut}", SautPlunit)
    erreurs = conditions_en_erreur(sortie)
    assert not erreurs, "\n".join([f"{fichier.name} : condition plunit en erreur (groupe ou test non joué)", *erreurs, "", sortie])
    assert r.returncode == 0, r.stdout + r.stderr
