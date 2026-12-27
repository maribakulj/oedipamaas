"""La visibilité des sauts plunit (tests/plunit_sauts.pl et tests/test_plunit.py) : un groupe ou un test sauté se lit toujours,
même quand sa condition n'écrit rien ou que plunit jette ce qu'elle écrit ; un groupe qui tourne n'est pas signalé ; le rapport ne
change ni les résultats ni le code retour."""
import shutil

import pytest

from test_plunit import lancer_plunit, sauts_annonces

pytestmark = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")

ENTETE = """:- encoding(utf8).
:- use_module(library(plunit)).
dit_et_refuse :- format(user_error, "~nSAUTÉ : ressource d'essai absente~n", []), fail.
"""


def jouer(tmp_path, corps):
    f = tmp_path / "essai.pl"
    f.write_text(ENTETE + corps, encoding="utf-8")
    r = lancer_plunit(f, tmp_path)
    return r.returncode, sauts_annonces(r.stdout + "\n" + r.stderr)


def test_groupes_et_tests_sautes_sont_annonces(tmp_path):
    code, sauts = jouer(tmp_path, """
:- begin_tests(muet, [condition(fail)]).
test(x) :- true.
:- end_tests(muet).
:- begin_tests(bavard, [condition(dit_et_refuse)]).
test(x) :- true.
:- end_tests(bavard).
:- begin_tests(mixte).
test(saute, [condition(fail)]) :- fail.
test(dans_le_corps) :- format(user_error, "SAUTÉ : dans le corps~n", []).
:- end_tests(mixte).
""")
    assert code == 0
    texte = "\n".join(sauts)
    assert "unit(muet) : condition fail fausse" in texte
    assert "unit(bavard) : condition dit_et_refuse fausse : SAUTÉ : ressource d'essai absente" in texte
    assert "test(mixte,saute," in texte
    assert "mixte:dans_le_corps : SAUTÉ : dans le corps" in texte


def test_rien_n_est_annonce_quand_tout_tourne(tmp_path):
    code, sauts = jouer(tmp_path, """
:- begin_tests(present, [condition(true)]).
test(un_rang_saute_dans_le_nom) :- format(user_error, "un saut de ligne~n", []).
:- end_tests(present).
""")
    assert code == 0 and sauts == []


def test_le_code_retour_et_les_echecs_sont_inchanges(tmp_path):
    code, sauts = jouer(tmp_path, """
:- begin_tests(echoue).
test(x) :- fail.
:- end_tests(echoue).
:- begin_tests(muet, [condition(fail)]).
test(x) :- true.
:- end_tests(muet).
""")
    assert code != 0
    assert any("unit(muet)" in s for s in sauts)


def test_sortie_non_capturee_annoncee_aussi(tmp_path):
    code, sauts = jouer(tmp_path, """
:- set_test_options([output(always)]).
:- begin_tests(bavard, [condition(dit_et_refuse)]).
test(x) :- true.
:- end_tests(bavard).
""")
    assert code == 0
    assert "SAUTÉ : ressource d'essai absente" in "\n".join(sauts)
    assert any(s.startswith("PLUNIT-SAUT unit(bavard)") for s in sauts)
