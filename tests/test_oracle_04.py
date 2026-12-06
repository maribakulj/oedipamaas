"""L'oracle indépendant de NOYAU 0.4, tranche 1 (tests/oracle/oracle_noyau_04.py, écrit d'après docs/NOYAU_0_4.md et
docs/NOYAU.md seuls) : les cas de tests/plunit/donnees_noyau04/cas_0_4.pl, la régression § 8 (i), les propriétés § 8 (ii) à
(iv) sur 5 000 cas à graine fixe, l'export du différentiel. Aucun moteur Prolog n'est appelé (swipl ne sert que de lecteur de
termes pour les données des cas)."""
import shutil
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "oracle"))
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402

pytestmark = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent (lecteur des cas)")


@pytest.fixture(scope="module")
def donnees():
    return Q.charger_donnees()


def test_cas_tranche_1(donnees):
    """Chaque cas : même statut et mêmes hypothèses que l'attendu (écrit d'après le contrat, jamais corrigé)."""
    res = Q.executer_cas(donnees, 1)
    assert len(res) == 45  # 31 cas d'origine + 14 cas issus de l'audit (aud7, aud8, aud9)
    ko = [(x["id"], x["statut_oracle"], x["statut_attendu"], x["hyps_oracle"]) for x in res if not x["accord"]]
    assert not ko, ko


@pytest.mark.parametrize("inc,cas", [((1, 2, 4), "c25_deux_negations_autre_sens_incompatibles"),
                                     ((1, 2, 3), "c24_connaissance_supposee_qui_nie_sa_premisse"),
                                     ((2, 3, 4), "c27_agneau_deux_lectures")])
def test_chaque_incompatibilite_est_eprouvee(donnees, inc, cas):
    """Sans INC-3 (INC-4, INC-1), le cas qui l'éprouve change de statut : l'oracle sait échouer."""
    res = {x["id"]: x for x in Q.executer_cas(donnees, 1, inc=inc)}
    assert not res[cas]["accord"] and res[cas]["statut_oracle"] == "etablie_sous_hypotheses"


@pytest.mark.parametrize("jeu,n", [("oracle", 2000), ("gen", 1500)])
def test_regression_vue_04_egale_vue_03(jeu, n):
    """§ 8 (i) : K tout certain, exhaustif, une langue : la vue 0.4 (hors INC-3) égale la vue 0.3, hypothèses comprises."""
    r = Q.regression(n, 20261206, jeu)
    assert r["cas"] > 0.9 * n
    assert not r["ecarts"], r["ecarts"][:1]
    assert r["hypotheses_differentes"] == 0


def test_inc3_est_le_seul_ecart_avec_03():
    """E7 : bat/pipistrelle/cricket_bat sous un K 0.3 : 0.3 rend etablie_sous_hypotheses, 0.4 sans INC-3 aussi, avec INC-3
    non_certifiee."""
    K3 = O.Connaissances(
        frozenset({("bat", 10), ("bat", 11), ("pip", 12), ("cb", 13)}),
        frozenset({(12, 10), (13, 11), (12, "pip"), (13, "cb")}),
        frozenset({(12, 10), (13, 11)}), frozenset(), frozenset(), frozenset())
    g = O.Graphe(entites=(("e1", "pip"), ("e2", "cb"), ("e3", "bat")),
                 qualifs=(("e1", O.Qualif()), ("e2", O.Qualif()), ("e3", O.Qualif("neg"))))
    q = ("et", [("type", "x", "pip"), ("type", "y", "cb")])
    assert O.statut(g, K3, q) == "etablie_sous_hypotheses"
    K4 = Q.k04_depuis_03(K3, Q.mots_de(g, q))
    assert Q.statut(g, K4, q, "fr", "fr", inc=(1, 2, 4)) == "etablie_sous_hypotheses"
    assert Q.statut(g, K4, q, "fr", "fr") == "non_certifiee"


def test_proprietes_g1_g3_iv_sur_5000_cas():
    """§ 8 (ii) G1 (et G2), (iii) G3, (iv) aucune hypothèse de connaissance avec un K tout certain ou `attestees_seules`."""
    r = Q.proprietes(5000, 20261206)
    assert not r["k_invalides"]
    assert not r["g1"]["violations"] and r["g1"]["solutions"] > 1000 and r["g1"]["sans_connaissance"] > 100
    assert not r["g3"]["violations"] and r["g3"]["substitutions_fausses"]["suppression"] > 100
    assert not r["iv"]["violations"] and r["iv"]["cas_tout_certain"] == 5000 and r["iv"]["solutions"] > 1000
    for s in ("etablie", "etablie_sous_hypotheses", "non_certifiee", "contradictoire", "ecartee", "inconnue"):
        assert r["statuts"].get(s, 0) > 0, s
    for n in ("lecture_sens", "inventaire_non_exhaustif", "connaissance_non_attestee", "connaissance_contestee"):
        assert r["natures"].get(n, 0) > 0, n


def test_g3_sait_echouer(monkeypatch):
    """Défaut injecté : une négation tenue pour certaine dès qu'un couple est relié par des faits quelconques. G3 doit alors
    être violée (les propriétés ne sont pas vides de sens)."""
    def mauvais(self, LA, cat, T, LT, W2):
        N, S = self.noeuds(LA, cat, T), self.sens_ou_mot(LT, cat, W2)
        return ("certaine",) if any(s in self.atteint(n, False) for n in N for s in S) else None
    monkeypatch.setattr(Q.K04, "classer_negation", mauvais)
    r = Q.proprietes(1500, 20261206)
    assert r["g3"]["violations"]


def test_couverture_des_incompatibilites():
    """Le générateur éprouve chacune des quatre incompatibilités (le statut change si on la désactive)."""
    c = Q.couverture_inc(1500, 20261206)
    assert all(c[k] > 0 for k in (1, 2, 3, 4)), c


def test_ordre_standard():
    assert Q.ko(3) < Q.ko("a") < Q.ko(("mot", "fr", "x")) and Q.ko(("a", 1)) < Q.ko(("a", 1, 2))
    assert Q.ko(("inclus", "a", "b")) < Q.ko(("sous", "a", "b")) < Q.ko(("sens", "fr", "n", "w", "n1"))
    assert Q.ko("c10") < Q.ko("c2")


def test_chemin_canonique():
    """§ 3.1 : d'abord moins de faits non certains, puis plus court, puis l'ordre standard."""
    att, prop = ("attestee", ("prov", "x")), ("hypothese", "connaissance_non_attestee", ("prov", "x"), ("conditions", "toutes", "x"))
    pas = {("a", "b"): prop, ("b", "z"): att, ("a", "c"): att, ("c", "d"): att, ("d", "z"): att, ("a", "e"): att, ("e", "z"): att}
    fond = {("inclus", a, b): f for (a, b), f in pas.items()}
    K = Q.K04(set(), set(pas), set(pas), set(), fond, {x for p in pas for x in p})
    assert K.chemin_canon("a", "fr", "n", "z")[0] == ("a", "e", "z")      # le plus court sans fait non certain


def test_export_differentiel_relu(tmp_path):
    import differentiel_04 as D
    cas = list(Q.cas_aleatoires_04(7, 60))
    D.exporter(cas, str(tmp_path / "e.pl"))
    assert D.relire(str(tmp_path / "e.pl"), cas) == 0


def test_graine_fixe():
    a = [Q.statut(c.g, c.K, c.f, c.LT, c.LQ) for c in Q.cas_aleatoires_04(5, 50)]
    b = [Q.statut(c.g, c.K, c.f, c.LT, c.LQ) for c in Q.cas_aleatoires_04(5, 50)]
    assert a == b
