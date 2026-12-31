"""outils/ci/liste_sauts.py : la liste des sauts plunit se régénère des journaux de pytest, groupes compris, sans doublon.

PASSE1 et PASSE2 sont des lignes REPRISES TELLES QUELLES des journaux de la répétition locale du job de nuit (passe 1 : tous les
fichiers ; passe 2 : ceux rejoués avec OEDIPAMAAS_CI_BASE)."""
import importlib.util
import os
import shutil
import subprocess
from pathlib import Path

import pytest

_CHEMIN = Path(__file__).resolve().parent.parent / "outils" / "ci" / "liste_sauts.py"
_spec = importlib.util.spec_from_file_location("liste_sauts", _CHEMIN)
liste_sauts = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(liste_sauts)

PASSE1 = r"""\
tests/test_plunit.py::test_plunit[test_compilation_fidelite] PASSED      [ 17%]
tests/test_plunit.py::test_plunit[test_d0_titre] PASSED                  [ 20%]
tests/test_plunit.py::test_plunit[test_e2_passe_narratif] PASSED         [ 25%]
tests/test_plunit.py::test_plunit[test_heritage_noms] FAILED             [ 29%]
tests/test_plunit.py::test_plunit[test_lot1_recuperation_impl] PASSED    [ 47%]
tests/test_plunit.py::test_plunit[test_portee_codes] PASSED              [ 69%]
tests/test_plunit.py::test_plunit[test_d1c_noms_joints_spec] PASSED      [ 22%]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_compilation_fidelite.pl : SAUTÉ (groupe index_monotone) : la variable OEDIPAMAAS_INDEX_APRES (chemin d'un requetes_index.pl « après ») n'est pas définie
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_compilation_fidelite.pl : PLUNIT-SAUT unit(index_monotone) : condition index_apres_disponible fausse : SAUTÉ (groupe index_monotone) : la variable OEDIPAMAAS_INDEX_APRES (chemin d'un requetes_index.pl « après ») n'est pas définie
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_compilation_fidelite.pl : SAUTÉ (groupe invariant_echantillon) : la variable OEDIPAMAAS_INDEX_AVANT (chemin d'un requetes_index.pl produit avant le chantier A) n'est pas définie ; l'index de OEDIPAMAAS_BASE n'est pas utilisé en repli
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_compilation_fidelite.pl : PLUNIT-SAUT unit(invariant_echantillon) : condition base_disponible,index_ancien_disponible fausse : SAUTÉ (groupe invariant_echantillon) : la variable OEDIPAMAAS_INDEX_AVANT (chemin d'un requetes_index.pl produit avant le chantier A) n'est pas définie ; l'index de OEDIPAMAAS_BASE n'est pas utilisé en repli (il peut être l'index d'après)
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : test_d0_titre (equivalence_figure) : SAUTÉ ([OEDIPAMAAS_CI_BASE absente ou sans requetes_index.pl] ; OEDIPAMAAS_CI_CHAINE=1 absente)
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : PLUNIT-SAUT unit(equivalence_figure) : condition chaine_ou_saut(equivalence_figure) fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : PLUNIT-SAUT unit(sans_titre_inchange) : condition acceptation_voulue fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : test_d0_titre (commande_a1) : SAUTÉ ([OEDIPAMAAS_CI_BASE absente ou sans requetes_index.pl] ; OEDIPAMAAS_CI_CHAINE=1 absente)
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : PLUNIT-SAUT unit(commande_a1) : condition chaine_ou_saut(commande_a1) fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_e2_passe_narratif.pl : test_e2_passe_narratif (e2_commande) : SAUTÉ ([OEDIPAMAAS_CI_BASE] ; OEDIPAMAAS_CI_CHAINE=1 absente)
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_e2_passe_narratif.pl : PLUNIT-SAUT unit(e2_commande) : condition groupe_voulu(e2_commande) fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_heritage_noms.pl : test_heritage_noms : OEDIPAMAAS_INDEX_APRES non définie : le groupe heritage_noms_index_complet est SAUTÉ
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_heritage_noms.pl : PLUNIT-SAUT unit(heritage_noms_index_complet) : condition apres_disponible fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_recuperation_impl.pl : test_lot1_recuperation_impl : OEDIPAMAAS_INDEX_AVANT_LOT1 (requetes_index.pl produit avant le lot) absente : le groupe index_avant est SAUTÉ
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_recuperation_impl.pl : test_lot1_recuperation_impl : OEDIPAMAAS_LOT1_BORNES (dossier des listes LOT1_candidats_*.tsv) absente : le test des bornes est SAUTÉ
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_recuperation_impl.pl : PLUNIT-SAUT unit(verbe_seul_synth) : condition synthese_disponible fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_recuperation_impl.pl : PLUNIT-SAUT unit(index_avant) : condition comparaison_disponible fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_portee_codes.pl : test_portee_codes : SAUTÉ (il faut OEDIPAMAAS_BASE avec requetes_index.pl, OEDIPAMAAS_K_PRODUCTION, OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES)
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_portee_codes.pl : PLUNIT-SAUT unit(portee_codes_identite) : condition prerequis fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_portee_codes.pl : PLUNIT-SAUT unit(portee_codes_non_regression) : condition memes_donnees fausse
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d1c_noms_joints_spec.pl : PLUNIT-SAUT test(d1c_generatif,graine_variable,722) : condition getenv('OEDIPAMAAS_GRAINE_D1C',_20612) fausse
=========== 6 failed, 172 passed, 86 warnings in 4561.84s (1:16:01) ============
"""

PASSE2 = r"""\
tests/test_plunit.py::test_plunit[test_d0_titre] PASSED                  [ 20%]
tests/test_plunit.py::test_plunit[test_d0b_dr_impl] PASSED               [ 40%]
tests/test_plunit.py::test_plunit[test_e2_passe_narratif] PASSED         [ 60%]
tests/test_plunit.py::test_plunit[test_inv_nec_chaine_ci] PASSED         [ 80%]
tests/test_plunit.py::test_plunit[test_lot1_noms_chaine_ci] PASSED       [100%]
tests/test_plunit.py::test_plunit[test_d0_titre]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : PLUNIT-SAUT test(equivalence_figure,equivalence_sur_des_paires_tirees_graine_variable,636) : condition getenv('OEDIPAMAAS_GRAINE_D0',_43860) fausse
tests/test_plunit.py::test_plunit[test_d0_titre]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_d0_titre.pl : PLUNIT-SAUT unit(sans_titre_inchange) : condition acceptation_voulue fausse
tests/test_plunit.py::test_plunit[test_inv_nec_chaine_ci]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_inv_nec_chaine_ci.pl : test_inv_nec_chaine_ci : SAUTÉ (OEDIPAMAAS_CI_CHAINE=1 absente : la chaîne complète sur extraits n'est pas voulue)
tests/test_plunit.py::test_plunit[test_inv_nec_chaine_ci]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_inv_nec_chaine_ci.pl : PLUNIT-SAUT unit(chaine_ci) : condition chaine_voulue fausse
tests/test_plunit.py::test_plunit[test_lot1_noms_chaine_ci]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_noms_chaine_ci.pl : test_lot1_noms_chaine_ci : SAUTÉ (OEDIPAMAAS_CI_CHAINE=1 absente : la chaîne complète sur extraits n'est pas voulue)
tests/test_plunit.py::test_plunit[test_lot1_noms_chaine_ci]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_noms_chaine_ci.pl : PLUNIT-SAUT unit(chaine_ci) : condition chaine_voulue fausse
tests/test_plunit.py::test_plunit[test_lot1_noms_chaine_ci]
  /home/user/brouillons/nuit_ci/depot/tests/test_plunit.py:64: SautPlunit: test_lot1_noms_chaine_ci.pl : PLUNIT-SAUT unit(chaine_ci_v4) : condition chaine_voulue fausse
========== 5 passed, 173 deselected, 7 warnings in 934.09s (0:15:34) ===========
"""


def elements(journal, fichier):
    return sorted(e for f, e, _ in liste_sauts.lignes_de_saut(journal) if f == fichier)


def raison(journal, fichier, element):
    r = [r for f, e, r in liste_sauts.lignes_de_saut(journal) if (f, e) == (fichier, element)]
    assert len(r) == 1, r
    return r[0]


def ecrire(tmp_path, *textes):
    chemins = []
    for nom, texte in zip(("plunit.log", "plunit_ci_base.log"), textes):
        (tmp_path / nom).write_text(texte, encoding="utf-8")
        chemins.append(str(tmp_path / nom))
    return chemins


def tsv(tmp_path, journaux):
    sortie = tmp_path / "sauts.tsv"
    liste_sauts.main(["liste_sauts.py", str(sortie), *journaux])
    lignes = [l.split("\t") for l in sortie.read_text(encoding="utf-8").splitlines()]
    assert lignes[0] == ["fichier", "passe", "element", "raison"] and all(len(l) == 4 for l in lignes)
    return lignes[1:]


@pytest.mark.parametrize("fichier, attendus", [
    ("test_compilation_fidelite.pl", ["index_monotone", "invariant_echantillon"]),            # « SAUTÉ (groupe X) : … »
    ("test_d0_titre.pl", ["commande_a1", "equivalence_figure", "sans_titre_inchange"]),       # « fichier (X) : SAUTÉ (…) »
    ("test_e2_passe_narratif.pl", ["e2_commande"]),
    ("test_heritage_noms.pl", ["heritage_noms_index_complet"]),                               # « le groupe X est SAUTÉ »
    ("test_lot1_recuperation_impl.pl", ["", "index_avant", "verbe_seul_synth"]),              # "" : « le test des bornes »
    ("test_portee_codes.pl", ["portee_codes_identite", "portee_codes_non_regression"]),       # message sur le fichier entier
    ("test_d1c_noms_joints_spec.pl", ["d1c_generatif:graine_variable"]),                      # PLUNIT-SAUT test(…)
])
def test_un_saut_annonce_deux_fois_compte_une_fois(fichier, attendus):
    assert elements(PASSE1, fichier) == attendus


def test_l_element_et_la_raison_ne_sont_pas_confondus():
    r = raison(PASSE1, "test_d0_titre.pl", "commande_a1")
    assert r.startswith("([OEDIPAMAAS_CI_BASE absente") and "condition" not in r
    r = raison(PASSE1, "test_compilation_fidelite.pl", "index_monotone")
    assert r.startswith("la variable OEDIPAMAAS_INDEX_APRES")
    assert raison(PASSE1, "test_d0_titre.pl", "sans_titre_inchange") == "condition acceptation_voulue fausse"
    r = raison(PASSE1, "test_portee_codes.pl", "portee_codes_identite")
    assert r.startswith("condition prerequis fausse ; annonce du fichier : test_portee_codes : SAUTÉ (il faut")
    assert "le test des bornes est SAUTÉ" in raison(PASSE1, "test_lot1_recuperation_impl.pl", "")


def test_la_passe_2_fait_foi_pour_les_fichiers_rejoues(tmp_path):
    lignes = tsv(tmp_path, ecrire(tmp_path, PASSE1, PASSE2))
    d0 = [(p, e) for f, p, e, _ in lignes if f == "test_d0_titre.pl"]
    assert d0 == [("2", "equivalence_figure:equivalence_sur_des_paires_tirees_graine_variable"), ("2", "sans_titre_inchange")]
    assert not [l for l in lignes if l[0] == "test_e2_passe_narratif.pl"]                     # sauté en passe 1, joué en passe 2
    assert {p for f, p, _, _ in lignes if f == "test_portee_codes.pl"} == {"1"}               # non rejoué : la passe 1 reste
    assert sorted(e for f, _, e, _ in lignes if f == "test_lot1_noms_chaine_ci.pl") == ["chaine_ci", "chaine_ci_v4"]
    assert len(lignes) == len({(f, e) for f, _, e, _ in lignes}) == 14     # 13 en passe 1, moins 4 rejoués, plus 5


@pytest.mark.parametrize("defaut", ["absent", "vide", "tronqué", "interrompu"])
def test_un_journal_incomplet_ne_donne_pas_un_compte_muet(tmp_path, capsys, defaut):
    seconde = {"vide": "", "tronqué": PASSE2.rsplit("\n", 2)[0] + "\n",
               "interrompu": "!!!!!!!!!!!!!!!!!!!!!!!!!!! KeyboardInterrupt !!!!!!!!!!!!!!!!!!!!!!!!!!!\n" + PASSE2}.get(defaut)
    journaux = ecrire(tmp_path, PASSE1) + [str(tmp_path / "plunit_ci_base.log")]
    if seconde is not None:
        (tmp_path / "plunit_ci_base.log").write_text(seconde, encoding="utf-8")
    with pytest.raises(SystemExit) as fin:
        liste_sauts.main(["liste_sauts.py", str(tmp_path / "sauts.tsv"), *journaux])
    assert fin.value.code == 1
    assert "LISTE INCOMPLÈTE : passe 2" in capsys.readouterr().out
    # une passe 2 incomplète n'efface aucun saut de la passe 1
    assert "test_e2_passe_narratif.pl\t1\te2_commande" in (tmp_path / "sauts.tsv").read_text(encoding="utf-8")


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
def test_sur_la_sortie_de_plunit_sauts(tmp_path):
    """De bout en bout : un fichier plunit d'essai, le rapport réel (tests/plunit_sauts.pl), l'analyse."""
    from test_plunit import lancer_plunit, sauts_annonces
    essai = tmp_path / "essai.pl"
    essai.write_text(""":- encoding(utf8).
:- use_module(library(plunit)).
dit(G) :- format(user_error, "test_essai (~w) : SAUTÉ (ressource absente)~n", [G]), fail.
:- begin_tests(vue, [condition(dit(vue))]).
test(x) :- true.
:- end_tests(vue).
:- begin_tests(noms).
test(message) :- format(user_error, "SAUTÉ : dans le corps~n", []).
test(retire, [condition(fail)]) :- true.
:- end_tests(noms).
""", encoding="utf-8")
    r = lancer_plunit(essai, tmp_path)
    assert r.returncode == 0, r.stderr
    journal = "".join(f"SautPlunit: essai.pl : {s}\n" for s in sauts_annonces(r.stdout + "\n" + r.stderr))
    assert elements(journal, "essai.pl") == ["noms:message", "noms:retire", "vue"]
    assert raison(journal, "essai.pl", "vue") == "condition dit(vue) fausse : test_essai (vue) : SAUTÉ (ressource absente)"
    assert raison(journal, "essai.pl", "noms:message") == "SAUTÉ : dans le corps"


# les annonces de tests/plunit/aide_r.pl : la clé d'un prérequis (lecteur, commande) n'est pas un groupe
PREREQUIS_D0B = r"""\
  tests/test_plunit.py:64: SautPlunit: test_d0b_genres.pl : test_d0b_genres : prérequis lecteur : SAUTÉ ([OEDIPAMAAS_BASE absente (dossier de la base compilée)] ; OEDIPAMAAS_CI_CHAINE=1 absente)
  tests/test_plunit.py:64: SautPlunit: test_d0b_genres.pl : test_d0b_genres : prérequis commande : SAUTÉ ([OEDIPAMAAS_BASE absente (dossier de la base compilée)] ; OEDIPAMAAS_CI_CHAINE=1 absente)
  tests/test_plunit.py:64: SautPlunit: test_d0b_genres.pl : PLUNIT-SAUT unit(d0b_a3_lecteur) : condition lecteur_ou_saut fausse
  tests/test_plunit.py:64: SautPlunit: test_d0b_genres.pl : PLUNIT-SAUT unit(d0b_a1_a2) : condition commande_ou_saut fausse
"""


def test_un_prerequis_absent_n_est_pas_un_groupe():
    assert elements(PREREQUIS_D0B, "test_d0b_genres.pl") == ["d0b_a1_a2", "d0b_a3_lecteur"]
    for groupe, cle in (("d0b_a3_lecteur", "lecteur"), ("d0b_a1_a2", "commande")):
        r = raison(PREREQUIS_D0B, "test_d0b_genres.pl", groupe)
        assert r.startswith(f"condition {cle}_ou_saut fausse ; annonce du fichier : ")
        assert f"test_d0b_genres : prérequis {cle} : SAUTÉ ([OEDIPAMAAS_BASE absente" in r


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
@pytest.mark.parametrize("predicat, cle", [("chaine_ou_saut", "lecteur"), ("commande_ou_saut", "commande")])
def test_le_message_reel_de_aide_r_est_lu_comme_une_annonce_de_fichier(tmp_path, predicat, cle):
    """Lie le format écrit (tests/plunit/aide_r.pl) au format lu. chaine_ou_saut : aucun prérequis ; commande_ou_saut : prérequis
    réunis en apparence, mais une base sans requetes_index.pl (son propre message)."""
    from test_plunit import sauts_annonces
    env = {k: v for k, v in os.environ.items()
           if k not in ("OEDIPAMAAS_BASE", "OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES", "OEDIPAMAAS_CI_CHAINE")}
    if predicat == "commande_ou_saut":
        env.update(OEDIPAMAAS_BASE=str(tmp_path), OEDIPAMAAS_UDPIPE=shutil.which("swipl"), OEDIPAMAAS_MODELES=str(tmp_path))
    aide = (Path(__file__).resolve().parent / "plunit" / "aide_r.pl").as_posix()
    r = subprocess.run(["swipl", "-g", f"use_module('{aide}')", "-g", f"\\+ aide_r:{predicat}('test_d0b_genres', {cle})", "-t", "halt"],
                       capture_output=True, encoding="utf-8", cwd=tmp_path, env={**env, "LANG": "C.UTF-8"})
    assert r.returncode == 0 and "Warning" not in r.stderr, r.stderr
    annonces = [a for saut in sauts_annonces(r.stderr) for a in liste_sauts.analyser(saut)]
    assert [(genre, element) for genre, element, _ in annonces] == [("generale", "")], r.stderr
    assert annonces[0][2].startswith(f"test_d0b_genres : prérequis {cle} : SAUTÉ (")

