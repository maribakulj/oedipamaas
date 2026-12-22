"""Tests des outils R-B : tirage (§ 10.2), recherche Iconclass et contrôle des annotations (CONSIGNE_RB_PHASE1.md)."""

import collections
import json
import os
import subprocess
import sys

import pytest

OUTILS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RB = os.path.dirname(OUTILS)
sys.path.insert(0, OUTILS)
import chercher_iconclass as ci  # noqa: E402
import construire_tirage as ct  # noqa: E402
import verifier_notations as vn  # noqa: E402


@pytest.fixture(scope="module")
def index(tmp_path_factory):
    chemin = str(tmp_path_factory.mktemp("idx") / "iconclass.sqlite")
    ci.construire(ci.DONNEES, chemin)
    return chemin


@pytest.fixture(scope="module")
def ic(index):
    return ci.Iconclass(ci.DONNEES, index)


@pytest.fixture(scope="module")
def tirage():
    fichiers = ct.construire()
    return (fichiers, json.loads(fichiers["tirage/MANIFESTE.json"]), json.loads(fichiers["tirage/cle_ids.json"]))


def feuille(fichiers, nom, annotateur="A"):
    return [json.loads(l) for l in fichiers["feuilles/%s/%s/textes.jsonl" % (nom, annotateur)].decode().split("\n") if l]


# ---- tirage

def test_comptes_par_strate(tirage):
    comptes = {s: c["tires"] for s, c in tirage[1]["comptes_par_strate"].items()}
    assert comptes == {"pcomp_fr_positif": 14, "pcomp_fr_negatif": 13, "pcomp_fr_indetermine": 13,
                       "pcomp_en_indetermine": 20, "preel_fr_notice_joconde": 12, "preel_fr_description_palissy": 12,
                       "preel_en_etiquette_aic": 12, "preel_en_etiquette_cleveland": 12,
                       "preel_en_description_visuelle": 12}


def test_premiers_par_rang_dans_chaque_strate(tirage):
    population = ct.lire_p_comp(ct.P_COMP)[0] + ct.lire_p_reel(ct.P_REEL)[0]
    tires = {v["id"] for v in tirage[2].values()}
    for strate in ct.EFFECTIFS:
        rangs = sorted((ct.rang(d["id"]), d["id"]) for d in population if d["strate"] == strate)
        n = sum(i in tires for _, i in rangs)
        assert {i for _, i in rangs[:n]} == {i for _, i in rangs} & tires


def test_feuilles_sans_autre_champ_ni_fuite(tirage):
    fichiers, _, cle = tirage
    complet = feuille(fichiers, "complet")
    assert [d["id_texte"] for d in complet] == ["rb-%03d" % i for i in range(1, 121)]
    for d in complet:
        assert set(d) in ({"id_texte", "langue", "description"}, {"id_texte", "langue", "titre", "description"})
    brut = fichiers["feuilles/complet/A/textes.jsonl"].decode()
    for fiche in cle.values():
        assert fiche["id"] not in brut and fiche["strate"] not in brut
    for nom in ("pilote", "complet"):
        assert fichiers["feuilles/%s/A/textes.jsonl" % nom] == fichiers["feuilles/%s/B/textes.jsonl" % nom]


def test_pilote(tirage):
    fichiers, manifeste, cle = tirage
    pilote, complet = feuille(fichiers, "pilote"), feuille(fichiers, "complet")
    assert len(pilote) == 10 and all(d in complet for d in pilote)
    langues = collections.Counter(d["langue"] for d in pilote)
    assert langues["fr"] >= 4 and langues["en"] >= 4
    assert {d["id_texte"] for d in pilote} == {k for k, v in cle.items() if v["pilote"]}


def test_ajustement_du_pilote():
    tires = [{"id": str(i), "langue": "fr" if i < 12 else "en", "rang": "%02d" % i} for i in range(20)]
    pilote, ajustements = ct.choisir_pilote(tires)
    assert [t["id"] for t in pilote] == ["0", "1", "2", "3", "4", "5", "12", "13", "14", "15"]
    assert len(ajustements) == 4


def test_deux_executions_identiques(tirage):
    assert ct.construire() == tirage[0]


def test_fichiers_ecrits_a_jour():
    assert ct.main(["--verifier", RB]) == 0


def test_index_deterministe(index, tmp_path):
    autre = str(tmp_path / "bis.sqlite")
    ci.construire(ci.DONNEES, autre)
    with open(index, "rb") as a, open(autre, "rb") as b:
        assert a.read() == b.read()


# ---- recherche

@pytest.mark.parametrize("notation, statut", [
    ("25F23(LION)", "listée"), ("11H(JEROME)", "listée"), ("11H(...)", "listée"), ("25F23(UNICORN)", "nom"),
    ("61B2(NAPOLEON)11", "nom"), ("25F23(LION)(+12)", "clé"), ("25F23(+46)", "clé"), ("61B2(NAPOLEON)(+5)", "clé"),
])
def test_existence(ic, notation, statut):
    assert ic.analyser(notation)["statut"] == statut


@pytest.mark.parametrize("notation", [
    "25F23(lion)", "25f23", "25F23(+99999)", "25F23(LION", "25F23(LION) ", "25F23()", "99Z", "", "25F23(...)(LION)",
    "41D211(ROBE À L\u2019ANGLAISE)",
])
def test_inexistence(ic, notation):
    assert ic.analyser(notation) is None


def test_ancetres_et_enfants(ic):
    assert ic.ancetres("25F23(LION)") == ["2", "25", "25F", "25F2", "25F23", "25F23(...)"]
    assert ic.ancetres("61B2(NAPOLEON)11")[-3:] == ["61B2(...)", "61B2(NAPOLEON)", "61B2(NAPOLEON)1"]
    assert ic.ancetres("25F23(LION)(+12)")[-2:] == ["25F23(LION)", "25F23(LION)(+1)"]
    enfants = [e for e, _ in ic.enfants("11H(JEROME)")]
    assert enfants == ["11H(JEROME)%d" % i for i in range(10)]
    assert "25F23(LION)" in [e for e, _ in ic.enfants("25F23(...)")]
    assert ic.parents("11DD31") == ["11DD3", "11D31"]


def test_recherche_fr_et_en(ic):
    assert "25F23(LION)" in ic.chercher(["lion"])[2]
    assert "25F23(LION)" in ic.chercher(["predatory", "lion"])[2]
    assert ic.chercher(["saint Jérôme", "désert"])[2][0] == "11H(JEROME)36"  # « St » = « saint »
    assert "11H(JEROME)36" in ic.chercher(["JEROME", "desert"], "en")[2]
    assert ic.chercher(["lion", "zzzz"])[2] == [] and ic.chercher(["lion", "zzzz"])[3]
    with pytest.raises(ci.Erreur):
        ic.chercher(["le", "de"])


def test_ligne_de_commande(index):
    def lancer(*args):
        return subprocess.run([sys.executable, "-B", "-I", os.path.join(OUTILS, "chercher_iconclass.py"),
                               "--index", index, *args], capture_output=True, text=True)
    r = lancer("notation", "25F23(LION)", "--cles")
    assert r.returncode == 0 and "existe" in r.stdout and "(+12)" in r.stdout
    assert lancer("notation", "99Z").returncode == 1
    r = lancer("chercher", "lion", "zzzz")
    assert "PARTIELS" in r.stdout


def test_n_ouvre_que_iconclass(tmp_path):
    """Contrat et consigne, règle 7 : ni K, ni base, ni sortie d'Oedipamaas."""
    code = (
        "import sys; sys.path.insert(0, %r); import chercher_iconclass as ci\n"
        "ouverts = []\n"
        "sys.addaudithook(lambda e, a: ouverts.append(str(a[0])) if e in ('open', 'sqlite3.connect') else None)\n"
        "ci.construire(ci.DONNEES, %r); ic = ci.Iconclass(ci.DONNEES, %r); ic.chercher(['lion'])\n"
        "print('\\n'.join(ouverts))\n"
    ) % (OUTILS, str(tmp_path / "i.sqlite"), str(tmp_path / "i.sqlite"))
    r = subprocess.run([sys.executable, "-B", "-I", "-c", code], capture_output=True, text=True, check=True)
    ouverts = [l for l in r.stdout.split("\n") if l]
    assert ouverts
    for chemin in ouverts:
        assert chemin.startswith((ci.DONNEES, str(tmp_path), "file:" + str(tmp_path))), chemin


# ---- contrôle des annotations

def ligne(**champs):
    d = {"id_texte": "rb-001", "notation": "25F23(LION)", "libelle": "animaux prédateurs : lion", "extrait": "un lion",
         "certitude": "forte", "rattachement": "exact", "source": "description", "alternative_de": None,
         "remarque": ""}
    d.update(champs)
    return json.dumps(d, ensure_ascii=False)


TEXTES = {"rb-001": {"id_texte": "rb-001", "description": "On voit un lion."},
          "rb-002": {"id_texte": "rb-002", "description": "Bois, XVIe siècle."}}
VIDE = json.dumps({"id_texte": "rb-002", "notation": None, "remarque": "aucun contenu"})


def test_fichier_conforme(ic):
    erreurs, avertissements, comptes = vn.verifier([ligne(), VIDE], ic, TEXTES)
    assert erreurs == [] and avertissements == []
    assert comptes == {"lignes": 2, "notations": 1, "textes": 2, "textes_sans_notation": 1}


@pytest.mark.parametrize("lignes, attendu", [
    (["{", VIDE], "JSON non valide"),
    ([ligne(notation="25F23(+99999)"), VIDE], "notation inexistante"),
    ([ligne(certitude="moyenne"), VIDE], "certitude"),
    ([ligne(source="image"), VIDE], "source"),
    ([ligne(rattachement="proche"), VIDE], "rattachement"),  # consigne 0.2, règle 11
    ([ligne(source="titre"), VIDE], "sans titre"),
    ([ligne(extrait=""), VIDE], "extrait"),
    ([ligne(score=1), VIDE], "non prévus"),
    (['{"id_texte": "rb-001", "notation": "25F23(LION)"}', VIDE], "champs absents"),
    ([ligne(), ligne(), VIDE], "déjà donnée"),
    ([ligne()], "aucune ligne pour le texte rb-002"),
    ([ligne(id_texte="rb-999"), ligne(), VIDE], "texte inconnu"),
    ([ligne(), VIDE, json.dumps({"id_texte": "rb-001", "notation": None, "remarque": "x"})], "et des notations"),
    ([ligne(), json.dumps({"id_texte": "rb-002", "notation": None, "remarque": ""})], "demande une remarque"),
    ([ligne(alternative_de=3), VIDE], "alternative_de"),
])
def test_erreurs(ic, lignes, attendu):
    erreurs = vn.verifier(lignes, ic, TEXTES)[0]
    assert any(attendu in e for e in erreurs), erreurs


@pytest.mark.parametrize("lignes, attendu", [
    ([ligne(), ligne(notation="25F23", libelle="animaux prédateurs"), VIDE], "ancêtre"),
    ([ligne(notation="25F23(UNICORN)"), VIDE], "nom libre"),
    ([ligne(alternative_de="11D"), VIDE], "alternative_de"),
    ([ligne(extrait="un tigre"), VIDE], "littéral"),
    ([ligne(libelle="autre"), VIDE], "libellé différent"),
])
def test_avertissements(ic, lignes, attendu):
    erreurs, avertissements, _ = vn.verifier(lignes, ic, TEXTES)
    assert erreurs == [] and any(attendu in a for a in avertissements), (erreurs, avertissements)


def test_fichier_vide(ic):
    assert vn.verifier([""], ic)[0]
