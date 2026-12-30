"""outils/ci/liste_sauts.py : la liste des sauts plunit se régénère des journaux de pytest, groupes compris, sans doublon."""
import importlib.util
from pathlib import Path

_CHEMIN = Path(__file__).resolve().parent.parent / "outils" / "ci" / "liste_sauts.py"
_spec = importlib.util.spec_from_file_location("liste_sauts", _CHEMIN)
liste_sauts = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(liste_sauts)

JOURNAL = """\
  tests/test_plunit.py:64: SautPlunit: test_a.pl : PLUNIT-SAUT unit(libelles) : condition configure fausse
  tests/test_plunit.py:64: SautPlunit: test_a.pl : PLUNIT-SAUT unit(libelles) : condition configure fausse
  tests/test_plunit.py:64: SautPlunit: test_b.pl : SAUTÉ (groupe invariant) : la variable X n'est pas définie
  tests/test_plunit.py:64: SautPlunit: test_c.pl : PLUNIT-MESSAGE g:t : sauté faute de base
    warnings.warn(f"{fichier.name} : {saut}", SautPlunit)
ligne sans saut
"""


def test_groupes_et_raisons():
    s = liste_sauts.lignes_de_saut(JOURNAL)
    assert ("test_a.pl", "unit(libelles)", "condition configure fausse") in s
    assert ("test_b.pl", "groupe invariant", "la variable X n'est pas définie") in s
    assert any(f == "test_c.pl" for f, _, _ in s)


def test_sans_doublon_ni_ligne_de_code():
    s = liste_sauts.lignes_de_saut(JOURNAL)
    assert len(s) == 3                       # le doublon et la ligne de code source (warnings.warn) ne comptent pas


def test_tsv(tmp_path):
    j = tmp_path / "plunit.log"
    j.write_text(JOURNAL, encoding="utf-8")
    sortie = tmp_path / "sauts.tsv"
    liste_sauts.main(["liste_sauts.py", str(sortie), str(j)])
    lignes = sortie.read_text(encoding="utf-8").splitlines()
    assert lignes[0] == "fichier\telement\traison"
    assert len(lignes) == 4 and all(len(l.split("\t")) == 3 for l in lignes)
