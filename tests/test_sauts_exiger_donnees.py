"""tests/plunit_sauts.pl d'après docs/INTEGRATION.md § 2 et docs/TESTS_BASE_INTEGRALE.md (« Liste des sauts de la CI et mode
données exigées »). Les attendus viennent de ces textes : « chaque saut à lever, ou sans règle » est un échec, « 0 ou variable
absente : rien ne change », les catégories hors contrôle sont celles que la doc énumère. Graine : OEDIPAMAAS_GRAINE_SAUTS."""
import random
import re
import subprocess
import time
from pathlib import Path

import pytest

from sauts_commun import GRAINES, RACINE, RAPPORT, SANS_SWIPL, ecrire_essai, environnement, exiger, groupe, jouer

pytestmark = SANS_SWIPL


@pytest.fixture
def base(tmp_path):
    d = tmp_path / "base"
    d.mkdir()
    return d


def essai_simple(tmp_path, nom="test_bout_en_bout.pl", cond="configure", def_="configure :- fail.\n", g="bout_en_bout"):
    return ecrire_essai(tmp_path, nom, def_ + groupe(g, cond))


# --- mode ordinaire -------------------------------------------------------------------------------------------------

@pytest.mark.parametrize("valeur", [None, "0"])
def test_ordinaire_un_saut_s_affiche_et_ne_fait_pas_echouer(tmp_path, base, valeur):
    plus = {} if valeur is None else {"OEDIPAMAAS_EXIGER_DONNEES": valeur}
    r = jouer(essai_simple(tmp_path), environnement(OEDIPAMAAS_BASE=base, **plus))
    assert r.code == 0, r.texte
    assert r.sauts() == ["bout_en_bout"]
    assert not r.echecs() and not r.hors() and "PLUNIT-ECHEC" not in r.texte


def test_ordinaire_sans_base_sans_effet(tmp_path):
    r = jouer(essai_simple(tmp_path), environnement(OEDIPAMAAS_EXIGER_DONNEES="0"))
    assert r.code == 0 and r.sauts() == ["bout_en_bout"], r.texte


def test_ordinaire_un_echec_reste_un_echec(tmp_path):
    f = ecrire_essai(tmp_path, "essai.pl", groupe("g", None, "test(x) :- fail.") + groupe("s", "fail"))
    r = jouer(f, environnement())
    assert r.code != 0 and r.sauts() == ["s"] and not r.echecs(), r.texte


def _normaliser(texte):
    t = re.sub(r"\x1b\[[0-9;]*m", "", texte)
    t = re.sub(r"\d+\.\d+", "N", t)          # les durées
    t = re.sub(r"_\d+", "_", t)
    return sorted(l for l in t.splitlines() if l.strip())


def fichier_au_hasard(tmp_path, graine):
    """Rend le fichier et les sauts attendus (ceux dont la condition est fausse, et eux seuls)."""
    h = random.Random(graine)
    corps = "dit :- format(user_error, 'SAUTÉ : ressource d\\'essai~n', []), fail.\n"
    attendus = []
    for i in range(h.randint(3, 10)):
        sorte = h.choice(["vrai", "faux", "bavard", "test_faux", "echec", "message", "erreur"])
        if sorte == "vrai":
            corps += groupe(f"g{i}", None)
        elif sorte in ("faux", "bavard"):
            corps += groupe(f"g{i}", "fail" if sorte == "faux" else "dit")
            attendus.append(f"g{i}")
        elif sorte == "test_faux":
            corps += groupe(f"g{i}", None, "test(s, [condition(fail)]) :- true.\ntest(t) :- true.")
            attendus.append(f"g{i}:s")
        elif sorte == "echec":
            corps += groupe(f"g{i}", None, "test(e) :- fail.")
        elif sorte == "message":
            corps += groupe(f"g{i}", None, "test(m) :- format(user_error, 'SAUTÉ : dans le corps~n', []).")
        else:
            corps += groupe(f"g{i}", "predicat_absent_zz")
    return ecrire_essai(tmp_path, "essai.pl", corps), attendus


@pytest.mark.parametrize("graine", GRAINES)
def test_ordinaire_ne_change_aucun_resultat(tmp_path, graine):
    """Variable absente ou « 0 » : même sortie ; code retour de swipl sans le rapport ; les sauts attendus s'affichent."""
    f, attendus = fichier_au_hasard(tmp_path, graine)
    sans_rapport = subprocess.run(["swipl", "-g", "run_tests", "-t", "halt", str(f)], capture_output=True, env=environnement(),
                                  cwd=tmp_path, stdin=subprocess.DEVNULL, timeout=120)
    absente = jouer(f, environnement())
    zero = jouer(f, environnement(OEDIPAMAAS_EXIGER_DONNEES="0"))
    for r in (absente, zero):
        assert r.code == sans_rapport.returncode, (graine, r.texte)
        assert sorted(r.sauts()) == sorted(attendus), (graine, r.texte)
        assert not r.echecs() and not r.hors() and "PLUNIT-ECHEC" not in r.texte, (graine, r.texte)
    assert _normaliser(absente.texte) == _normaliser(zero.texte), graine


# --- activation du mode ---------------------------------------------------------------------------------------------

@pytest.mark.parametrize("plus", [{}, {"OEDIPAMAAS_BASE": ""}], ids=["absente", "vide"])
def test_exige_sans_base_erreur_explicite(tmp_path, plus):
    f = ecrire_essai(tmp_path, "essai.pl", groupe("g", None))
    r = jouer(f, environnement(OEDIPAMAAS_EXIGER_DONNEES="1", **plus))
    assert r.code != 0, r.texte
    assert "OEDIPAMAAS_BASE" in r.texte


@pytest.mark.parametrize("valeur", ["oui", "true", "2", "01", " 1"])
def test_valeur_inconnue_jamais_le_mode_ordinaire_en_silence(tmp_path, base, valeur):
    # la doc ne dit que « 1 », « 0 » et absente : toute autre valeur ne doit pas passer en silence (interface : erreur)
    r = jouer(essai_simple(tmp_path), environnement(OEDIPAMAAS_EXIGER_DONNEES=valeur, OEDIPAMAAS_BASE=base))
    assert r.code != 0, r.texte
    assert "oedipamaas_exiger_donnees" in r.texte.lower()


# --- saut à lever : échec nommé -------------------------------------------------------------------------------------

# (fichier, groupe, condition, définition, variables ou fichiers que la donnée manquante doit nommer)
LEVABLES = [
    ("test_bout_en_bout.pl", "bout_en_bout", "configure", "configure :- fail.\n",
     ["OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES"]),
    ("test_compilation_fidelite.pl", "index_monotone", "index_apres_disponible", "index_apres_disponible :- fail.\n",
     ["OEDIPAMAAS_INDEX_APRES"]),
    ("test_analyse_corrigee_base.pl", "libelles", "configure", "configure :- fail.\n",
     ["wordnet.qlf", "libelles_lus.qlf"]),
    ("test_c24_parenthese_gabarit_spec.pl", "c24_bout_en_bout", "base_donnee(c24_bout_en_bout)",
     "base_donnee(_) :- fail.\n", []),
    ("test_etiquettes.pl", "etiquettes_d2", "chaine_ou_saut", "chaine_ou_saut :- fail.\n",
     ["requetes_index.pl", "OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES"]),
    ("test_etiquettes.pl", "etiquettes_sortie_figee", "reference_applicable", "reference_applicable :- fail.\n",
     ["requetes_index.pl", "OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES"]),
]


@pytest.mark.parametrize("fichier, g, cond, def_, manques", LEVABLES, ids=[c[0][:-3] for c in LEVABLES])
def test_un_saut_a_lever_est_un_echec_nomme(tmp_path, base, fichier, g, cond, def_, manques):
    r = jouer(ecrire_essai(tmp_path, fichier, def_ + groupe(g, cond)), exiger(base))
    assert r.code != 0, r.texte
    assert list(r.echecs()) == [(fichier, g)], r.texte
    condition, manquante = r.echecs()[(fichier, g)]
    assert condition == cond
    assert manquante.strip()
    for m in manques:
        assert m in manquante, r.texte
    assert re.search(rf"^ERROR: PLUNIT-ECHEC-SAUT {re.escape(fichier)} {g} ", r.texte, re.M), "ligne « ERROR: » attendue"
    assert not r.hors()


def test_test_saute_dans_un_groupe_joue_avec_forall(tmp_path, base):
    corps = "base_disponible :- fail.\n" + groupe(
        "bruit", None, "test(a, [condition(base_disponible)]) :- true.\n"
        "test(b, [condition(base_disponible), forall(member(_, [1, 2, 3]))]) :- true.\ntest(c) :- true.")
    r = jouer(ecrire_essai(tmp_path, "test_compilation_fidelite.pl", corps), exiger(base))
    assert r.code != 0, r.texte
    assert sorted(e for _, e in r.echecs()) == ["bruit:a", "bruit:b"], r.texte


@pytest.mark.parametrize("fichier, g, cond", [
    ("test_inconnu_zz.pl", "g", "fail"),
    ("test_bout_en_bout.pl", "bout_en_bout", "autre_condition"),
    ("test_inconnu_zz.pl", "d1c", "getenv('OEDIPAMAAS_GRAINE_D1C', _)"),   # règle d'un autre fichier : pas héritée
])
def test_un_saut_sans_regle_est_un_echec(tmp_path, base, fichier, g, cond):
    r = jouer(ecrire_essai(tmp_path, fichier, "autre_condition :- fail.\n" + groupe(g, cond)), exiger(base))
    assert r.code != 0 and list(r.echecs()) == [(fichier, g)], r.texte


def test_variable_absente_et_donnee_absente(tmp_path, base):
    f = ecrire_essai(tmp_path, "test_compilation_fidelite.pl",
                     "index_apres_disponible :- fail.\n" + groupe("index_monotone", "index_apres_disponible"))
    inexistant = tmp_path / "nulle_part" / "requetes_index.pl"
    present = tmp_path / "requetes_index.pl"
    present.write_text("", encoding="utf-8")
    vus = {}
    for nom, plus in [("absente", {}), ("vide", {"OEDIPAMAAS_INDEX_APRES": ""}),
                      ("chemin_faux", {"OEDIPAMAAS_INDEX_APRES": inexistant}),
                      ("presente", {"OEDIPAMAAS_INDEX_APRES": present})]:
        r = jouer(f, exiger(base, **plus))
        assert r.code != 0, (nom, r.texte)     # condition fausse : à lever, donc échec dans les quatre cas
        vus[nom] = r.echecs()[("test_compilation_fidelite.pl", "index_monotone")][1]
    assert "OEDIPAMAAS_INDEX_APRES" in vus["absente"] and "OEDIPAMAAS_INDEX_APRES" in vus["chemin_faux"]
    assert vus["absente"] != vus["chemin_faux"], "variable non posée et donnée absente ne se distinguent pas"
    assert vus["presente"] != vus["absente"] and vus["presente"] != vus["chemin_faux"], vus


def test_fichier_de_base_present_n_est_plus_dit_manquant(tmp_path, base):
    f = ecrire_essai(tmp_path, "test_analyse_corrigee_base.pl", "configure :- fail.\n" + groupe("libelles", "configure"))
    (base / "wordnet.qlf").write_text("")
    r = jouer(f, exiger(base))
    m = r.echecs()[("test_analyse_corrigee_base.pl", "libelles")][1]
    assert "libelles_lus.qlf" in m and "wordnet.qlf" not in m, r.texte
    (base / "libelles_lus.qlf").write_text("")
    r = jouer(f, exiger(base))   # plus rien de vérifiable ne manque : toujours un échec, avec un manque non vide
    assert r.code != 0 and r.echecs()[("test_analyse_corrigee_base.pl", "libelles")][1].strip(), r.texte


def test_condition_en_erreur_n_est_pas_silencieuse(tmp_path, base):
    f = ecrire_essai(tmp_path, "test_bout_en_bout.pl",
                     "configure :- atom_length(_, _).\n" + groupe("bout_en_bout", "configure"))
    r = jouer(f, exiger(base))
    assert r.code != 0 and ("test_bout_en_bout.pl", "bout_en_bout") in r.echecs(), r.texte


# --- saut hors contrôle : annoncé, sans échec ------------------------------------------------------------------------

# les catégories énumérées par docs/TESTS_BASE_INTEGRALE.md
HORS = {
    "graine_variable": ("test_d1c_noms_joints_spec.pl", "d1c", "getenv('OEDIPAMAAS_GRAINE_D1C', _)", ""),
    "graine_variable_autre_forme": ("test_d1c_noms_joints_spec_v2.pl", "v2", "graine_env(_)", "graine_env(_) :- fail.\n"),
    "acceptation_d0": ("test_d0_titre.pl", "sans_titre_inchange", "acceptation_voulue", "acceptation_voulue :- fail.\n"),
    "chaine_ci": ("test_inv_nec_chaine_ci.pl", "chaine_ci", "chaine_voulue", "chaine_voulue :- fail.\n"),
    "chaine_ci_ou_saut": ("test_autochargement_chaine_ci.pl", "a", "chaine_ou_saut", "chaine_ou_saut :- fail.\n"),
    "index_heritage": ("test_heritage_noms.pl", "heritage_noms_index_complet", "apres_disponible",
                       "apres_disponible :- fail.\n"),
    "graine_par_defaut": ("test_preference_classe.pl", "d", "cl_graine_par_defaut", "cl_graine_par_defaut :- fail.\n"),
    "synthetique_sans_base": ("test_lot1_recuperation_impl.pl", "verbe_seul_synth", "synthese_disponible",
                              "synthese_disponible :- fail.\n"),
    "capacite_regr_s9": ("test_preference_regressions.pl", "regr_s9", "capacite_s9", "capacite_s9 :- fail.\n"),
    "capacite_swipl": ("test_necessaire_separee.pl", "l", "en_ligne_swipl", "en_ligne_swipl :- fail.\n"),
}


@pytest.mark.parametrize("cas", HORS.values(), ids=HORS.keys())
def test_un_saut_hors_controle_est_annonce_sans_echec(tmp_path, base, cas):
    fichier, g, cond, def_ = cas
    r = jouer(ecrire_essai(tmp_path, fichier, def_ + groupe(g, cond)), exiger(base))
    assert r.code == 0, r.texte
    assert list(r.hors()) == [(fichier, g)] and r.hors()[(fichier, g)].strip(), r.texte
    assert r.sauts() == [g] and not r.echecs() and "PLUNIT-ECHEC" not in r.texte


def test_hors_controle_ne_masque_pas_un_test_en_echec(tmp_path, base):
    f = ecrire_essai(tmp_path, "test_d0_titre.pl", "acceptation_voulue :- fail.\n" +
                     groupe("s", "acceptation_voulue") + groupe("g", None, "test(x) :- fail."))
    r = jouer(f, exiger(base))
    assert r.code != 0 and r.hors() and not r.echecs(), r.texte


@pytest.mark.parametrize("graine", GRAINES + [1, 2, 3])
def test_melange_tire_au_sort(tmp_path, base, graine):
    """Un même fichier mêle des sauts à lever, hors contrôle, des groupes joués et des tests sautés."""
    h = random.Random(graine)
    levables = ["commande_disponible", "chaine_ou_saut(x)"]
    hors = ["acceptation_voulue", "getenv('OEDIPAMAAS_GRAINE_D0', _)"]
    corps = "commande_disponible :- fail.\nchaine_ou_saut(_) :- fail.\nacceptation_voulue :- fail.\n"
    att_e, att_h, echec = set(), set(), False
    for i in range(h.randint(1, 9)):
        sorte = h.choice(["levable", "hors", "vrai", "levable_test", "hors_test"])
        if h.random() < 0.08:
            corps, echec = corps + groupe(f"e{i}", None, "test(x) :- fail."), True
        cond = h.choice(levables if sorte.startswith("levable") else hors)
        if sorte == "vrai":
            corps += groupe(f"g{i}", "true")
        elif sorte.endswith("_test"):
            corps += groupe(f"g{i}", None, f"test(s, [condition({cond})]) :- true.\ntest(t) :- true.")
            (att_e if sorte.startswith("levable") else att_h).add(f"g{i}:s")
        else:
            corps += groupe(f"g{i}", cond)
            (att_e if sorte == "levable" else att_h).add(f"g{i}")
    r = jouer(ecrire_essai(tmp_path, "test_d0_titre.pl", corps), exiger(base))
    assert {e for _, e in r.echecs()} == att_e, (graine, r.texte)
    assert {e for _, e in r.hors()} == att_h, (graine, r.texte)
    assert (r.code != 0) == (bool(att_e) or echec), (graine, r.code, r.texte)


def test_rien_de_saute_rien_a_dire(tmp_path, base):
    r = jouer(ecrire_essai(tmp_path, "essai.pl", groupe("g", None)), exiger(base))
    assert r.code == 0 and "PLUNIT-" not in r.texte, r.texte


def test_echec_ecrit_aussitot_lisible_si_le_processus_est_tue(tmp_path, base):
    f = ecrire_essai(tmp_path, "test_bout_en_bout.pl", "configure :- fail.\n" + groupe("bout_en_bout", "configure")
                     + groupe("long", None, "test(x) :- sleep(120)."))
    sortie = tmp_path / "err.txt"
    with sortie.open("wb") as s:
        p = subprocess.Popen(["swipl", "-g", f"use_module('{RAPPORT}')", "-g", "installer_plunit_sauts", "-g", "run_tests",
                              "-t", "halt", str(f)], stdout=s, stderr=s, stdin=subprocess.DEVNULL, env=exiger(base))
        try:
            fin = time.time() + 60
            while time.time() < fin and b"PLUNIT-ECHEC-SAUT" not in sortie.read_bytes():
                time.sleep(0.5)
        finally:
            p.kill()
            p.wait()
    assert b"ERROR: PLUNIT-ECHEC-SAUT test_bout_en_bout.pl bout_en_bout" in sortie.read_bytes()


def test_run_tests_cible_echoue_aussi(tmp_path, base):
    r = jouer(essai_simple(tmp_path), exiger(base), buts=("run_tests(bout_en_bout)",))
    assert r.code != 0 and r.echecs(), r.texte


def test_par_pytest_le_mode_exige_fait_echouer(tmp_path, base, monkeypatch):
    """tests/test_plunit.py (le lanceur du dépôt) transmet le mode : un saut à lever y fait échouer le fichier."""
    import importlib.util
    import os
    spec = importlib.util.spec_from_file_location("lanceur_teste", RACINE / "tests" / "test_plunit.py")
    lanceur = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(lanceur)
    f = essai_simple(tmp_path)
    for k in [k for k in os.environ if k.startswith("OEDIPAMAAS_")]:
        monkeypatch.delenv(k)
    with pytest.warns(lanceur.SautPlunit):
        lanceur.test_plunit(f)
    monkeypatch.setenv("OEDIPAMAAS_EXIGER_DONNEES", "1")
    monkeypatch.setenv("OEDIPAMAAS_BASE", str(base))
    with pytest.raises(AssertionError, match="PLUNIT-ECHEC-SAUT"), pytest.warns(lanceur.SautPlunit):
        lanceur.test_plunit(f)
