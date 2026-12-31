"""La visibilité des sauts plunit (tests/plunit_sauts.pl et tests/test_plunit.py) : un groupe ou un test sauté se lit toujours,
même quand sa condition n'écrit rien ou que plunit jette ce qu'elle écrit ; un groupe qui tourne n'est pas signalé ; le rapport ne
change ni les résultats ni le code retour. Une condition qui lève une erreur ou appelle un prédicat inexistant n'est pas une
condition fausse : plunit saute et sort avec 0, tests/test_plunit.py doit échouer. Graine variable : OEDIPAMAAS_GRAINE_CONDITIONS."""
import os
import random
import shutil

import pytest

import test_plunit as lanceur
from test_plunit import conditions_en_erreur, lancer_plunit, sauts_annonces

pytestmark = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")

ENTETE = """:- encoding(utf8).
:- use_module(library(plunit)).
dit_et_refuse :- format(user_error, "~nSAUTÉ : ressource d'essai absente~n", []), fail.
"""


def ecrire(tmp_path, corps):
    f = tmp_path / "essai.pl"
    f.write_text(ENTETE + corps, encoding="utf-8")
    return f


def jouer(tmp_path, corps):
    r = lancer_plunit(ecrire(tmp_path, corps), tmp_path)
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


EN_ERREUR = ["predicat_qui_n_existe_pas", "throw(boum)", "atom_length(_, _)"]


def fichier_a_condition(niveau, condition):
    if niveau == "groupe":
        return f":- begin_tests(a, [condition({condition})]).\ntest(x) :- true.\n:- end_tests(a).\n"
    options = f"condition({condition})" + (", forall(member(_, [1, 2]))" if niveau == "test_forall" else "")
    return f":- begin_tests(a).\ntest(x, [{options}]) :- true.\ntest(y) :- true.\n:- end_tests(a).\n"


@pytest.mark.parametrize("niveau", ["groupe", "test", "test_forall"])
@pytest.mark.parametrize("condition", EN_ERREUR)
def test_une_condition_en_erreur_fait_echouer(tmp_path, niveau, condition):
    f = ecrire(tmp_path, fichier_a_condition(niveau, condition))
    with pytest.raises(AssertionError, match="condition plunit en erreur") as echec:
        lanceur.test_plunit(f)
    assert "PLUNIT-ERREUR " in str(echec.value)
    r = lancer_plunit(f, tmp_path)
    assert r.returncode == 0  # le cas visé : swipl seul ne dit rien par son code retour
    sortie = r.stdout + "\n" + r.stderr
    assert any(e.startswith("PLUNIT-ERREUR ") and "en erreur" in e for e in conditions_en_erreur(sortie))
    assert not any(s.startswith("PLUNIT-SAUT ") for s in sauts_annonces(sortie))


@pytest.mark.parametrize("condition", ["fail", "catch(throw(boum), _, fail)", "dit_et_refuse"])
def test_une_condition_fausse_reste_un_saut(tmp_path, condition):
    f = ecrire(tmp_path, fichier_a_condition("groupe", condition))
    with pytest.warns(lanceur.SautPlunit, match="fausse"):
        lanceur.test_plunit(f)


def test_parler_d_une_erreur_de_condition_n_en_est_pas_une(tmp_path):
    lanceur.test_plunit(ecrire(tmp_path, """
:- set_test_options([output(always)]).
:- begin_tests(a).
test(x) :- format(user_error, "error in condition~n", []).
:- end_tests(a).
"""))


def test_la_ligne_de_plunit_suffit_sans_celle_du_rapport():
    # second filet : si le terme du message de plunit changeait, la ligne de plunit resterait repérée
    for ligne in ["ERROR: [Thread main] PL-Unit: unit a: error in condition: Unknown message: boum",
                  "ERROR:     error in condition: Unknown message: boum",
                  "\x1b[1;31mERROR: [Thread main]     error in condition: x\x1b[0m"]:
        assert len(conditions_en_erreur("% Start unit: a\n" + ligne + "\n")) == 1
    assert conditions_en_erreur("error in condition\nPLUNIT-SAUT unit(a) : condition fail fausse\n") == []


@pytest.mark.parametrize("graine", sorted({1, 20261227, int(os.environ.get("OEDIPAMAAS_GRAINE_CONDITIONS", "1"))}))
def test_melange_tire_au_sort(tmp_path, graine):
    hasard = random.Random(graine)
    conditions = [hasard.choice(["true", "fail"] + EN_ERREUR) for _ in range(hasard.randint(1, 8))]
    corps = "".join(fichier_a_condition("groupe", c).replace("(a", f"(g{i}") for i, c in enumerate(conditions))
    r = lancer_plunit(ecrire(tmp_path, corps), tmp_path)
    sortie = r.stdout + "\n" + r.stderr
    erreurs = [e for e in conditions_en_erreur(sortie) if e.startswith("PLUNIT-ERREUR ")]
    sauts = [s for s in sauts_annonces(sortie) if s.startswith("PLUNIT-SAUT ")]
    assert [e.split()[1] for e in erreurs] == [f"unit(g{i})" for i, c in enumerate(conditions) if c in EN_ERREUR], graine
    assert [s.split()[1] for s in sauts] == [f"unit(g{i})" for i, c in enumerate(conditions) if c == "fail"], graine
    assert bool(conditions_en_erreur(sortie)) == any(c in EN_ERREUR for c in conditions), graine


@pytest.mark.parametrize("interne", ["condition/3", "capture_output/2"])
def test_sans_les_predicats_internes_de_plunit_le_code_est_un_echec(tmp_path, interne):
    f = ecrire(tmp_path, ":- begin_tests(a).\ntest(x) :- true.\n:- end_tests(a).\n")
    r = lancer_plunit(f, tmp_path, avant=[f"abolish(plunit:{interne})"])
    assert r.returncode != 0
    assert "predicat_interne_de_plunit" in r.stderr


def test_avec_les_predicats_internes_le_code_est_zero(tmp_path):
    f = ecrire(tmp_path, ":- begin_tests(a).\ntest(x) :- true.\n:- end_tests(a).\n")
    assert lancer_plunit(f, tmp_path, avant=["true"]).returncode == 0
