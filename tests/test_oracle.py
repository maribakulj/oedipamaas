"""L'oracle Python du noyau (tests/oracle/oracle_noyau.py), écrit d'après docs/NOYAU.md seul, confronté aux deux
moteurs Prolog sur des cas tirés (graine fixe) : aucun désaccord (journal de qualification, D16)."""
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

ICI = Path(__file__).resolve().parent


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
@pytest.mark.parametrize("args", [["-n", "300"], ["-n", "300", "--jeu", "gen"]], ids=["oracle", "gen"])
def test_oracle_sans_desaccord(args, tmp_path):
    r = subprocess.run([sys.executable, str(ICI / "oracle" / "differentiel.py"), *args, "--sans-minimisation",
                        "--sortie", str(tmp_path / "desaccords.json")], capture_output=True, text=True, timeout=1800)
    assert r.returncode == 0, r.stdout + r.stderr
    assert "désaccords : 0" in r.stdout, r.stdout


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
@pytest.mark.parametrize("args", [["-n", "300"], ["-n", "300", "--jeu", "gen"]], ids=["oracle", "gen"])
def test_oracle_sans_desaccord_avec_individus_convention_cle(args, tmp_path):
    """Tranche 2 (docs/NOYAU_0_4.md, § 8) : la comparaison avec 0.3 emploie l'adaptateur avec ses trois options, dont
    individus(convention_cle) (option --individus du différentiel) : la vue de 0.3, hors INC-3."""
    r = subprocess.run([sys.executable, str(ICI / "oracle" / "differentiel.py"), *args, "--individus", "convention_cle",
                        "--sans-minimisation", "--sortie", str(tmp_path / "desaccords.json")],
                       capture_output=True, text=True, timeout=1800)
    assert r.returncode == 0, r.stdout + r.stderr
    assert "(individus : convention_cle)" in r.stdout, r.stdout
    assert "désaccords : 0" in r.stdout, r.stdout


def test_le_mode_d_individus_inconnu_est_refuse():
    """Aucun repli : un mode d'individus inconnu est une erreur, jamais le mode sans individus."""
    sys.path.insert(0, str(ICI / "oracle"))
    import differentiel as D
    with pytest.raises(ValueError):
        D.choisir_individus("convention_clef")
    D.choisir_individus("convention_cle")
    assert "individus(convention_cle)" in D.ADAPTATION
    D.choisir_individus("aucun")
    assert "individus" not in D.ADAPTATION
