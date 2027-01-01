"""outils/ci/liste_tests_sautes.pl d'après docs/TESTS_BASE_INTEGRALE.md et docs/INTEGRATION.md § 2 : la liste (fichier, groupe ou
test, condition, ce qui la lève) est régénérée d'un journal du job `tests` à partir de toutes les lignes PLUNIT-SAUT ; le même
journal donne le même fichier ; un saut sans règle fait échouer la génération. Le journal d'essai est une vraie sortie de pytest
sur tests/test_plunit.py, dans une copie réduite de l'arbre. Graine : OEDIPAMAAS_GRAINE_SAUTS."""
import random
import re
import shutil
import subprocess
import sys

import pytest

from sauts_commun import GENERATEUR, GRAINES, RACINE, RAPPORT, REGLES, SANS_SWIPL, TSV, ecrire_essai, environnement, groupe

pytestmark = SANS_SWIPL

ENTETE = "fichier\tgroupe\tcondition\tleve_par"

ESSAIS = {
    # fichier entier : tous ses groupes sautés
    "test_compilation_fidelite.pl": "base_disponible :- fail.\nindex_apres_disponible :- fail.\n"
    + groupe("bruit", "base_disponible") + groupe("index_monotone", "index_apres_disponible"),
    # un groupe sur deux
    "test_bout_en_bout.pl": "configure :- format(user_error, 'SAUTÉ : essai~n', []), fail.\n"
    + groupe("bout_en_bout", "configure") + groupe("joue", None),
    # un test seul, dans un groupe joué, plus un test hors contrôle à variable
    "test_d0_titre.pl": groupe(
        "g", None, "test(graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_D0', _)), forall(member(_, [1, 2]))]) :- true.\n"
        "test(t) :- true."),
}
ATTENDUES = [
    ("test_bout_en_bout.pl", "bout_en_bout", r"configure"),
    ("test_compilation_fidelite.pl", "bruit", r"base_disponible"),
    ("test_compilation_fidelite.pl", "index_monotone", r"index_apres_disponible"),
    ("test_d0_titre.pl", "g:graine_variable", r"getenv\('OEDIPAMAAS_GRAINE_D0',\s?_\w*\)"),
]


def arbre(racine, essais):
    (racine / "tests" / "plunit").mkdir(parents=True)
    (racine / "outils" / "ci").mkdir(parents=True)
    shutil.copy(RAPPORT, racine / "tests")
    shutil.copy(RACINE / "tests" / "test_plunit.py", racine / "tests")
    shutil.copy(REGLES, racine / "outils" / "ci")
    for nom, corps in essais.items():
        ecrire_essai(racine / "tests" / "plunit", nom, corps)
    return racine


def pytest_sur(racine, *options):
    r = subprocess.run([sys.executable, "-m", "pytest", *options, "-p", "no:cacheprovider", "tests/test_plunit.py"],
                       cwd=racine, capture_output=True, encoding="utf-8", env=environnement())
    assert r.returncode == 0, r.stdout + r.stderr
    return r.stdout


@pytest.fixture(scope="module")
def journal(tmp_path_factory):
    return pytest_sur(arbre(tmp_path_factory.mktemp("arbre"), ESSAIS), "-q")


def generer(tmp_path, texte, nom="liste", avant=None):
    j, s = tmp_path / f"{nom}.log", tmp_path / f"{nom}.tsv"
    j.write_bytes(texte.encode("utf-8"))
    if avant is not None:
        s.write_text(avant, encoding="utf-8")
    r = subprocess.run(["swipl", str(GENERATEUR), str(j), str(s)], capture_output=True, encoding="utf-8",
                       errors="replace", env=environnement(), cwd=tmp_path, stdin=subprocess.DEVNULL, timeout=120)
    return r.returncode, (s.read_bytes() if s.exists() else None), r.stdout + r.stderr


def lignes(octets):
    l = octets.decode("utf-8").split("\n")
    assert l[0] == ENTETE and l[-1] == ""
    res = [tuple(x.split("\t")) for x in l[1:-1]]
    assert all(len(x) == 4 for x in res), res
    return res


def verifier_attendues(octets):
    res = lignes(octets)
    assert [(f, g) for f, g, _, _ in res] == [(f, g) for f, g, _ in ATTENDUES], res
    for (_, _, c, _), (_, _, motif) in zip(res, ATTENDUES):
        assert re.fullmatch(motif, c), c
    d = {(f, g): v for f, g, _, v in res}
    # ce qui lève : les variables que chaque fichier demande ; la graine facultative est hors contrôle
    for v in ("OEDIPAMAAS_BASE", "OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES"):
        assert v in d[("test_bout_en_bout.pl", "bout_en_bout")]
    assert "OEDIPAMAAS_BASE" in d[("test_compilation_fidelite.pl", "bruit")]
    assert "OEDIPAMAAS_INDEX_APRES" in d[("test_compilation_fidelite.pl", "index_monotone")]
    assert d[("test_d0_titre.pl", "g:graine_variable")].startswith("hors contrôle")
    assert not any(v.startswith("hors contrôle") for (f, g), v in d.items() if f != "test_d0_titre.pl")


def test_fichier_entier_groupe_et_test_sautes(tmp_path, journal):
    code, tsv, sortie = generer(tmp_path, journal)
    assert code == 0, sortie
    verifier_attendues(tsv)
    assert b"joue" not in tsv and b"\r" not in tsv


def test_meme_journal_meme_fichier(tmp_path, journal):
    a = generer(tmp_path, journal, "a")[1]
    b = generer(tmp_path, journal, "b", avant="ancien contenu\n")[1]
    assert a == b and a is not None


def test_journal_verbeux_de_pytest(tmp_path, tmp_path_factory):
    code, tsv, sortie = generer(tmp_path, pytest_sur(arbre(tmp_path_factory.mktemp("v"), ESSAIS), "-v"))
    assert code == 0, sortie
    verifier_attendues(tsv)


def horodater(texte, fin="\n"):
    return "\ufeff" + "".join(f"2027-01-01T12:00:{i % 60:02d}.{i:07d}Z {l}{fin}" for i, l in enumerate(texte.splitlines()))


@pytest.mark.parametrize("fin", ["\n", "\r\n"], ids=["lf", "crlf"])
def test_journal_de_github_horodate(tmp_path, journal, fin):
    reference = generer(tmp_path, journal, "ref")[1]
    code, tsv, sortie = generer(tmp_path, horodater(journal, fin), "gh")
    assert code == 0, sortie
    assert tsv == reference


# --- ce qui doit échouer, sans rien écrire ---------------------------------------------------------------------------

def refuse(tmp_path, texte):
    code, tsv, sortie = generer(tmp_path, texte, avant="ancien\n")
    assert code != 0, sortie
    assert tsv == b"ancien\n", "la liste existante a été écrite malgré l'échec"
    return sortie


def test_journal_vide(tmp_path):
    refuse(tmp_path, "")


def test_journal_sans_bilan(tmp_path, journal):
    coupe = "\n".join(l for l in journal.splitlines() if not re.search(r"\b\d+ passed\b", l)) + "\n"
    refuse(tmp_path, coupe)


def test_journal_sans_aucun_saut(tmp_path):
    refuse(tmp_path, "....\n4 passed in 1.00s\n")


def test_saut_sans_regle(tmp_path, tmp_path_factory):
    essais = dict(ESSAIS, **{"test_nouveau_zz.pl": groupe("neuf", "fail")})
    sortie = refuse(tmp_path, pytest_sur(arbre(tmp_path_factory.mktemp("n"), essais), "-q"))
    assert "test_nouveau_zz.pl" in sortie


def test_condition_nouvelle_dans_un_fichier_connu(tmp_path, journal):
    sortie = refuse(tmp_path, journal.replace("condition configure fausse", "condition nouvelle_condition fausse"))
    assert "nouvelle_condition" in sortie and "test_bout_en_bout.pl" in sortie


def test_condition_en_erreur_dans_le_journal(tmp_path, journal):
    ligne = ("  /r/tests/test_plunit.py:96: SautPlunit: test_bout_en_bout.pl : PLUNIT-ERREUR unit(x) : condition c en erreur "
             "(et non fausse) : throw(boum)\n")
    refuse(tmp_path, ligne + journal)


def test_fichier_annonce_sans_ligne_plunit_saut_n_est_pas_perdu(tmp_path, journal):
    """Un fichier qui annonce un saut sans aucune condition plunit : il figure dans la liste ou la génération échoue."""
    ligne = "  /r/tests/test_plunit.py:96: SautPlunit: test_zz_entier.pl : test_zz_entier : SAUTÉ (ressource absente)\n"
    code, tsv, sortie = generer(tmp_path, ligne + journal, avant="ancien\n")
    assert (code == 0 and b"test_zz_entier.pl\t*\t" in tsv) or (code != 0 and "test_zz_entier.pl" in sortie), sortie


# --- limites et propriété générale -----------------------------------------------------------------------------------

def annonce(fichier, element, condition, i):
    cond = re.sub(r"(?<![A-Za-z0-9_'])_(?![A-Za-z0-9_'])", f"_{1000 + i}", condition)
    if ":" in element:
        g, t = element.split(":", 1)
        saut = f"test({g},{t},{i + 1})"
    else:
        saut = f"unit({element})"
    return f"  /r/tests/test_plunit.py:96: SautPlunit: {fichier} : PLUNIT-SAUT {saut} : condition {cond} fausse"


def bilan(annonces):
    return "\n".join(["....", "=== warnings summary ===", *annonces, "3 passed, 9 warnings in 1.00s", ""])


def test_liste_suivie_regeneree_a_l_identique(tmp_path):
    """Cohérence de la liste suivie avec les règles : un journal qui annonce chacune de ses lignes la redonne, à l'octet."""
    suivie = TSV.read_bytes()
    rangs = lignes(suivie)
    code, tsv, sortie = generer(tmp_path, bilan([annonce(f, g, c, i) for i, (f, g, c, _) in enumerate(rangs)]))
    assert code == 0, sortie
    assert tsv == suivie


def test_liste_suivie_sans_doublon():
    rangs = lignes(TSV.read_bytes())
    assert rangs and len({(f, g, c) for f, g, c, _ in rangs}) == len(rangs)


@pytest.mark.parametrize("graine", GRAINES + [1, 2])
def test_generateur_tire_au_sort(tmp_path, graine):
    """Sous-ensemble tiré des lignes suivies, doublons, ordre mélangé, bruit : exactement ces lignes, une fois chacune."""
    h = random.Random(graine)
    rangs = lignes(TSV.read_bytes())
    choisies = h.sample(rangs, h.randint(1, 60))
    annonces = [annonce(f, g, c, i) for i, (f, g, c, _) in enumerate(choisies)]
    annonces += h.choices(annonces, k=h.randint(0, 20))
    h.shuffle(annonces)
    for _ in range(10):
        annonces.insert(h.randrange(len(annonces) + 1), h.choice(
            ["", "  tests/test_plunit.py::test_plunit[test_x]", "autre ligne sans rapport", "  warnings.warn(f\"x\")"]))
    code, tsv, sortie = generer(tmp_path, bilan(annonces))
    assert code == 0, (graine, sortie)
    obtenues = lignes(tsv)
    assert sorted(obtenues) == sorted(choisies), graine
    melange = list(annonces)
    h.shuffle(melange)
    assert generer(tmp_path, bilan(melange), "m")[1] == tsv, graine


# --- les catégories de la doc dans les règles (interface regle_saut/4) -----------------------------------------------

def regles():
    but = ("forall(regles_sauts:regle_saut(F, C, Cl, _), (\\+ \\+ (numbervars(C-Cl, 0, _), "
           "( Cl = hors(_) -> K = hors ; K = Cl ), format('~w\\t~q\\t~w~n', [F, C, K]))))")
    r = subprocess.run(["swipl", "-g", f"use_module('{REGLES}')", "-g", but, "-t", "halt"], capture_output=True,
                       encoding="utf-8", env=environnement(), stdin=subprocess.DEVNULL)
    assert r.returncode == 0, r.stderr
    return [tuple(l.split("\t")) for l in r.stdout.splitlines()]


CATEGORIES = {   # docs/TESTS_BASE_INTEGRALE.md, « Restent hors contrôle »
    "graine variable": lambda f, c: "OEDIPAMAAS_GRAINE" in c or c.startswith("graine_env("),
    "acceptation D0": lambda f, c: f == "test_d0_titre.pl" and c == "acceptation_voulue",
    "chaîne sur extraits": lambda f, c: "_chaine_ci" in f,
    "index de l'héritage": lambda f, c: f == "test_heritage_noms.pl" and c == "apres_disponible",
    "graine par défaut": lambda f, c: c.endswith("graine_par_defaut"),
    "synthétique sans base": lambda f, c: c == "synthese_disponible",
    "capacité du système": lambda f, c: c in ("capacite_s9", "en_ligne_swipl"),
    "référence figée révolue": lambda f, c: f == "test_etiquettes.pl" and c == "reference_applicable",
}


def test_hors_controle_exactement_les_categories_de_la_doc():
    rs = regles()
    assert rs
    assert not [r for r in rs if r[2] == "hors" and not any(p(r[0], r[1]) for p in CATEGORIES.values())]
    assert not [r for r in rs if r[2] != "hors" and any(p(r[0], r[1]) for p in CATEGORIES.values())]
    for nom, p in CATEGORIES.items():
        assert any(p(f, c) and k == "hors" for f, c, k in rs), nom


def test_aucune_regle_attrape_tout():
    assert not [r for r in regles() if r[1].startswith("$VAR") or re.fullmatch(r"[A-Z]|_\w*", r[1])]
