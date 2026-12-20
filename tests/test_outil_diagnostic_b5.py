"""Les tests plunit de l'outil de mesure QB5-2 (outils/diagnostic_b5/tests/), lancés par swipl : un fichier, un processus.
Hors production, sans base ni donnée : l'outil est exercé sur les témoins de l'étude B5 et sur le K de la campagne A en mémoire."""
import os
import shutil
import subprocess
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parent.parent
FICHIER = RACINE / "outils" / "diagnostic_b5" / "tests" / "test_diagnostic_b5.pl"


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
def test_outil_diagnostic_b5():
    r = subprocess.run(["swipl", "-g", "run_tests", "-t", "halt", str(FICHIER)], capture_output=True, text=True,
                       cwd=FICHIER.parent, env={**os.environ, "LANG": "C.UTF-8"})
    assert r.returncode == 0, r.stdout + r.stderr
