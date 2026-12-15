"""Les outils de mesure à l'interface du noyau 0.4 : outils/inference/experience.pl, outils/croise/croiser.pl (et
outils/bancs/mesurer_moteur.pl, par tests/test_mesure_bancs.py), avec le choix du K de outils/noyau/choix_k.pl
(docs/NOYAU_0_4.md, § 1.4 et § 7 ; docs/INTEGRATION_NOYAU.md, § 3, version 1.1).

Ce que la spécification dit, et que ces tests vérifient :
- avec l'adaptateur historique et les deux conventions D30 (--k-convention d30), 0.4 rend la vue de 0.3 (§ 1.4) : les statuts
  de satisfaction et de qualification de l'expérience croisée sont ceux de la mesure de 0.3 (la condition nécessaire est
  exclue : INC-3, E7) ; sans convention, les mêmes textes sont conditionnels (E6 : « sens_inventorie ») ;
- chaque texte dit sa langue et celle de ses requêtes, le mode de K, les natures d'hypothèses et le statut inconditionnel ou
  conditionnel ; un K d'essai est refusé sans --k-essai ; la convention D30 ne vaut que pour le K historique ;
- une mesure ancienne n'est jamais réécrite ; la sortie est déterministe.
Les tests demandent la base, WordNet en fichiers Prolog et les données de développement ; sans eux, ils sont sautés."""
import json
import os
import pathlib
import shutil
import subprocess

import pytest

R = pathlib.Path(__file__).resolve().parent.parent
D = pathlib.Path(os.environ.get("OEDIPAMAAS_DONNEES", "/home/user/donnees"))
BASE = pathlib.Path(os.environ.get("OEDIPAMAAS_BASE", D / "base"))
WN = D / "prolog"
MS = D / "inference" / "morphosemantique.pl"
FAITS = D / "banc_graphes" / "v2" / "faits_reference_vertical_v2.json"
REQ = D / "banc_graphes" / "v2" / "requetes_reference_vertical_v2.json"
LECTEUR = D / "banc_graphes" / "lecteur_vertical.json"
COMPILEES = D / "reference_d30" / "compilees_vertical.json"
FICHES = D / "vertical" / "fiches.json"
ANCIEN_CROISE = D / "croise" / "v2" / "croise_v2_vertical.json"
K_ATT = D / "k" / "verticale_04_attestees"

pytestmark = pytest.mark.skipif(
    not (shutil.which("swipl") and (BASE / "ressources.qlf").exists() and (WN / "wn_ent.pl").exists() and MS.exists()
         and FAITS.exists() and REQ.exists()),
    reason="la base, WordNet ou les données de développement manquent")

# k=51 et k=71 : des textes anglais établis en 0.3 ; k=16 : un texte français établi en 0.3
CIBLES = [{"k": 51, "genre": "positif"}, {"k": 16, "genre": "positif"}]


def swipl(script, *args, check=True):
    p = subprocess.run(["swipl", str(R / script), *map(str, args)], capture_output=True, text=True,
                       env=dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8"), timeout=900)
    if check:
        assert p.returncode == 0, p.stderr[-3000:]
    return p


@pytest.fixture(scope="module")
def cibles(tmp_path_factory):
    f = tmp_path_factory.mktemp("cibles") / "cibles.json"
    f.write_text(json.dumps(CIBLES))
    return f


def experience(cibles, sortie, *options, check=True):
    return swipl("outils/inference/experience.pl", BASE, WN, MS, FAITS, REQ, cibles, sortie, *options, check=check)


@pytest.fixture(scope="module")
def exp_d30(cibles, tmp_path_factory):
    s = tmp_path_factory.mktemp("exp") / "d30.json"
    experience(cibles, s, "--k-convention", "d30")
    return json.loads(s.read_text(encoding="utf-8")), s


@pytest.fixture(scope="module")
def exp_sans(cibles, tmp_path_factory):
    s = tmp_path_factory.mktemp("exp") / "sans.json"
    experience(cibles, s)
    return json.loads(s.read_text(encoding="utf-8"))


def test_experience_d30_rend_la_vue_de_0_3(exp_d30):
    r, _ = exp_d30
    assert [(t["k"], t["genre"]) for t in r] == [(51, "positif"), (16, "positif")]
    for t in r:
        for nom in ("base", "cls", "clsd"):
            c = t["configurations"][nom]
            assert c["statut"] == "etablie" and c["etablissement"] == "inconditionnel"
            assert c["conclusion"] == "deductive" and c["natures_hypotheses"] == [] and c["hypotheses_de_sens"] == []
        assert t["k_mode"]["mode"] == "historique"
        assert t["k_mode"]["options"] == ["exhaustivite(convention_d30)", "wolf(convention_d30)"]


def test_experience_dit_les_langues(exp_d30):
    r, _ = exp_d30
    assert r[0]["langues"] == {"texte": "en", "requete": "en", "source_requete": "requete"}
    assert r[1]["langues"] == {"texte": "fr", "requete": "fr", "source_requete": "requete"}


def test_experience_sans_convention_est_conditionnelle(exp_sans):
    # E6 : sans exhaustivité déclarée, un lien positif par couverture porte sens_inventorie (inventaire_non_exhaustif)
    for t in exp_sans:
        assert t["k_mode"]["mode"] == "historique" and t["k_mode"]["options"] == []
        c = t["configurations"]["base"]
        assert c["statut"] == "etablie_sous_hypotheses" and c["etablissement"] == "conditionnel"
        assert c["conclusion"] == "sous_hypotheses"
        assert "inventaire_non_exhaustif" in c["natures_hypotheses"]
        assert c["hypotheses_de_sens"] and all(h.startswith("hyp(") for h in c["hypotheses_de_sens"])


def test_experience_est_deterministe(cibles, exp_d30, tmp_path):
    r, s = exp_d30
    s2 = tmp_path / "bis.json"
    experience(cibles, s2, "--k-convention", "d30")
    assert s2.read_bytes() == s.read_bytes()


def test_une_mesure_ancienne_nest_pas_reecrite(cibles, exp_d30):
    _, s = exp_d30
    avant = s.read_bytes()
    p = experience(cibles, s, "--k-convention", "d30", check=False)
    assert p.returncode != 0 and "ne se r" in p.stderr
    assert s.read_bytes() == avant
    experience(cibles, s, "--k-convention", "d30", "--ecraser")          # explicitement demandé
    assert s.read_bytes() == avant


def test_la_convention_d30_ne_vaut_que_pour_le_k_historique(cibles, tmp_path):
    p = experience(cibles, tmp_path / "x.json", "--k", tmp_path, "--k-convention", "d30", check=False)
    assert p.returncode == 2 and "--k-convention ne vaut que pour le K historique" in p.stderr
    assert not (tmp_path / "x.json").exists()


def test_une_option_inconnue_est_une_erreur(cibles, tmp_path):
    p = experience(cibles, tmp_path / "x.json", "--k-convention", "d31", check=False)
    assert p.returncode != 0
    p = experience(cibles, tmp_path / "y.json", "--inconnue", check=False)
    assert p.returncode != 0 and not (tmp_path / "y.json").exists()


@pytest.mark.skipif(not (K_ATT / "manifeste.pl").exists(), reason="le K verticale_04_attestees manque")
def test_un_k_nomme_attestees_seules(cibles, tmp_path):
    # un K d'essai (usage tests) est refusé sans --k-essai, et la sortie le dit avec
    p = experience(cibles, tmp_path / "x.json", "--k", K_ATT, check=False)
    assert p.returncode == 2 and "k_d_essai_refuse" in p.stderr
    s = tmp_path / "att.json"
    experience(cibles, s, "--k", K_ATT, "--k-essai")
    r = json.loads(s.read_text(encoding="utf-8"))
    assert all(t["k_mode"]["mode"] == "attestees_seules" and t["k_mode"]["usage"] == "tests" for t in r)
    assert all(c["etablissement"] in ("inconditionnel", "conditionnel", "non_etabli")
               for t in r for c in t["configurations"].values())


@pytest.fixture(scope="module")
def croise_d30(tmp_path_factory):
    if not (LECTEUR.exists() and COMPILEES.exists() and FICHES.exists()):
        pytest.skip("les entrées de l'expérience croisée manquent")
    s = tmp_path_factory.mktemp("croise") / "d30.json"
    swipl("outils/croise/croiser.pl", BASE, LECTEUR, FAITS, COMPILEES, REQ, FICHES, s, "--k-convention", "d30")
    return json.loads(s.read_text(encoding="utf-8"))


def test_croiser_d30_rend_la_vue_de_0_3(croise_d30):
    # Requalifié (B2, 14/12 ; docs/NOYAU_0_4.md, § 8 et « Tranche 2 après la revue sémantique », B2). Ancien attendu, daté « B2, 14/12 » :
    #     assert c["satisfaction"] == o["conditions"][nom]["satisfaction"], (t["k"], nom)
    #     assert c.get("partiel") == o["conditions"][nom].get("partiel"), (t["k"], nom)
    #     assert str(c["qualification"]) == str(o["conditions"][nom]["qualification"]), (t["k"], nom)
    # Il contredisait le § 8 : l'outil tourne avec --k-convention d30, donc sans l'option individus(convention_cle) (mode « aucun ») ;
    # « sans individus ni convention, aucune conclusion par nom n'est sans hypothèse » (§ 8, tranche 2). La vue de 0.3 reste la vue de
    # référence, mesurée ; la seule différence admise est la conséquence du § 8 : une conclusion par nom « etablie » en 0.3 devient
    # « etablie_sous_hypotheses », avec pour seules hypothèses des désignations supposées (nature « designation »), et sa qualification
    # est alors « conditionnel » (codage.pl : la suffisante n'est établie que sous hypothèses). Les atomes manquants sont ceux de 0.3.
    # Hors cette différence : l'égalité avec 0.3 (satisfaction, atomes manquants, qualification).
    if not ANCIEN_CROISE.exists():
        pytest.skip("la mesure de 0.3 manque")
    ancien = {(o["k"], o["genre"]): o for o in json.loads(ANCIEN_CROISE.read_text(encoding="utf-8"))}
    assert len(croise_d30) == len(ancien)
    for t in croise_d30:
        o = ancien[(t["k"], t["genre"])]
        assert set(t["conditions"]) == set(o["conditions"])
        for nom, c in t["conditions"].items():
            o_c = o["conditions"][nom]
            assert c.get("partiel") == o_c.get("partiel"), (t["k"], nom)
            if c["satisfaction"] == o_c["satisfaction"] and str(c["qualification"]) == str(o_c["qualification"]):
                continue
            # une différence avec 0.3 : celle du § 8, et nulle autre (la nécessaire est exclue : INC-3, E7)
            ou = (t["k"], nom, c["satisfaction"], o_c["satisfaction"])
            assert o_c["satisfaction"] == "etablie" and c["satisfaction"] == "etablie_sous_hypotheses", ou
            assert c["natures_hypotheses"] == ["designation"], ou
            assert c["hypotheses"] and all(h.startswith("hyp(designation,designation_supposee(") for h in c["hypotheses"]), ou
            assert str(c["qualification"]) == "conditionnel", ou


def test_croiser_dit_les_langues_le_mode_et_la_condition(croise_d30):
    for t in croise_d30:
        assert t["langues"]["texte"] == t["langue"]
        assert set(t["langues"]) == {"texte", "requete_compilee", "requete_reference"}
        assert t["k_mode"]["mode"] == "historique" and t["k_mode"]["usage"] == "normal"
        for c in t["conditions"].values():
            if c["satisfaction"] in ("sans_requete", "graphe_en_erreur"):
                continue
            assert c["etablissement"] == {"etablie": "inconditionnel", "etablie_sous_hypotheses": "conditionnel"}.get(
                c["satisfaction"], "non_etabli")
            if c["satisfaction"] == "etablie_sous_hypotheses":
                assert c["natures_hypotheses"] and c["hypotheses"]
            else:
                assert c["natures_hypotheses"] == []
