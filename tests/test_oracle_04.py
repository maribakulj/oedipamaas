"""L'oracle indépendant de NOYAU 0.4, tranche 1 (tests/oracle/oracle_noyau_04.py, écrit d'après docs/NOYAU_0_4.md et
docs/NOYAU.md seuls) : les cas de tests/plunit/donnees_noyau04/cas_0_4.pl, la régression § 8 (i), les propriétés § 8 (ii) à
(iv) sur 5 000 cas à graine fixe, l'export du différentiel. Aucun moteur Prolog n'est appelé (swipl ne sert que de lecteur de
termes pour les données des cas)."""
import os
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
    assert len(res) == 63  # 31 cas d'origine + 14 cas issus de l'audit (aud7, aud8, aud9) + 6 cas du point 10 (aud10 : mot retenu qui garde ses sens attestés, cas 114 et 119 de la propriété (b)) + 12 cas du point 13 (p13 : lexique_partiel/1, un K à périmètre restreint n'a pas de repli exhaustif)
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


# --- Corrections 7 à 9 du contrat (docs/NOYAU_0_4.md, « Corrections de l'orchestrateur après l'audit de sûreté ») ---------
# Le point 9 : `K:retenu(L,Cat,Mot)` ; le repli `mot(L,W)` d'un mot retenu n'est pas exhaustif (§ 1.4, § 3.2, § 3.3).

def _graphe(entites, niees=()):
    return O.Graphe(entites=tuple(entites), qualifs=tuple((e, O.Qualif("neg" if e in niees else "pos")) for e, _ in entites))


def _k_bat(mode):
    """`bat` a un sens proposé seulement (non attesté) : en `attestees_seules`, il est retenu et n'a aucun `sens/4`."""
    return Q.construire_k([("prop", ("sens", "en", "n", "bat", "c_bat"))], mode)


def _sans_retenu(K):
    """Le même K, sans la primitive `retenu` : un K sans `retenu` vaut retenu vide (point 9), donc le repli D20."""
    return Q.K04(K.sens, K.sous, K.inclus, K.exhaustif, K.fond, K.concepts)


def _hyps(v):
    return [tuple(h[2][0] for h in hs) for _, _, hs in v.certifiables]


Q_BAT = ("type", "x", "bat")
G_UN_BAT_PAS_DE_BAT = _graphe([("e1", "bat"), ("e2", "bat")], {"e2"})
G_UN_BAT = _graphe([("e1", "bat")])


def test_retenu_k_expose_la_retenue():
    """Point 9 : `retenu` est vide en `complet` ; définie en `attestees_seules` pour chaque (langue, catégorie, clé) dont un
    sens est retiré ; par langue (E1) ; un K sans `retenu` vaut retenu vide."""
    assert _k_bat("complet").retenu == frozenset()
    K = _k_bat("attestees_seules")
    assert K.retenu == frozenset({("en", "n", "bat")}) and K.est_retenu("en", "n", "bat")
    assert not K.est_retenu("fr", "n", "bat") and not K.est_retenu("en", "v", "bat")
    assert K.valider() == [] and _sans_retenu(K).retenu == frozenset()


def test_un_bat_pas_de_bat_mot_retenu_est_etablie_sous_hypotheses():
    """Point 9 : « un bat … pas de bat », bat retenu : la négation n'est que possible par lecture ; `etablie_sous_hypotheses`
    (et non `contradictoire`, comme avec le repli D20)."""
    K = _k_bat("attestees_seules")
    v = Q.vue(G_UN_BAT_PAS_DE_BAT, K, Q_BAT, "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    (hyps,), = [[h for _, _, h in v.certifiables]]
    assert hyps == (("hyp", "inventaire_non_exhaustif", ("sens_inventorie", "e1", "bat")),
                    ("hyp", "lecture_sens", ("negation_autre_sens", "en", ("type", "e1", "bat"))))
    assert not v.contradictoires and not v.fausses


def test_un_bat_seul_requete_de_type_bat_mot_retenu_porte_sens_inventorie():
    """Point 9, § 3.2 : R1 sur le repli d'un mot retenu ajoute `sens_inventorie(O, W)`."""
    v = Q.vue(G_UN_BAT, _k_bat("attestees_seules"), Q_BAT, "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert [h for _, _, h in v.certifiables] == [(("hyp", "inventaire_non_exhaustif", ("sens_inventorie", "e1", "bat")),)]


def test_sans_retenu_le_comportement_d20_est_inchange():
    """Point 9 : les mêmes cas sans `retenu` (K dérivé, retenu vidé) : le repli D20 est exhaustif ; « un bat … pas de bat »
    est `contradictoire`, « un bat » seul est `etablie` sans hypothèse."""
    K0 = _sans_retenu(_k_bat("attestees_seules"))
    v = Q.vue(G_UN_BAT_PAS_DE_BAT, K0, Q_BAT, "en", "en")
    assert v.statut == "contradictoire" and not v.certifiables
    v = Q.vue(G_UN_BAT, K0, Q_BAT, "en", "en")
    assert v.statut == "etablie" and [h for _, _, h in v.certifiables] == [()]


def test_mot_absent_de_toute_ressource_garde_la_regle_d20():
    """Point 9 : le repli d'un mot absent de toute ressource reste exhaustif, même si d'autres mots sont retenus."""
    K = _k_bat("attestees_seules")
    g = _graphe([("e1", "zzz"), ("e2", "zzz")], {"e2"})
    assert Q.vue(g, K, ("type", "x", "zzz"), "en", "en").statut == "contradictoire"
    assert Q.vue(_graphe([("e1", "zzz")]), K, ("type", "x", "zzz"), "en", "en").statut == "etablie"


def test_negation_sur_mot_retenu_jamais_certaine_et_sans_connaissance():
    """§ 3.3 (point 9) : la négation d'un mot retenu est possible par lecture quand elle serait certaine avec un repli
    exhaustif ; jamais certaine ; aucune hypothèse de connaissance (le mode reste sans hypothèse de connaissance)."""
    K = _k_bat("attestees_seules")
    assert K.classer_negation("en", "n", "bat", "en", "bat") == ("lecture",)
    assert K.classer_negation("en", "n", "bat", "en", "zzz") is None                 # aucun couple relié
    assert _sans_retenu(K).classer_negation("en", "n", "bat", "en", "bat") == ("certaine",)
    for g in (G_UN_BAT_PAS_DE_BAT, G_UN_BAT):
        v = Q.vue(g, K, Q_BAT, "en", "en")
        assert all(h[1] not in Q.NATURES_CONNAISSANCE for _, _, hs in v.certifiables for h in hs)
    # même une négation par un mot dont le seul sens visible est retenu à la requête : le type retenu ne la rend pas certaine
    g = _graphe([("e1", "bat"), ("e2", "bat")], {"e1"})
    assert Q.vue(g, K, Q_BAT, "en", "en").statut == "etablie_sous_hypotheses"


def test_inc3_ne_tient_pas_pour_exhaustif_le_repli_d_un_mot_retenu():
    """§ 2 INC-3 (« dont l'inventaire du mot est certainement exhaustif », lu à la lettre avec le point 9) : deux
    `negation_autre_sens` dont la négation touche un mot retenu ne sont pas incompatibles. Avec le repli D20 (sans `retenu`),
    la négation est certaine : `contradictoire`."""
    g = _graphe([("e1", "bat"), ("e2", "bat"), ("e3", "bat")], {"e3"})
    q = ("et", [("type", "x", "bat"), ("type", "y", "bat")])
    K = _k_bat("attestees_seules")
    assert Q.vue(g, K, q, "en", "en").statut == "etablie_sous_hypotheses"
    assert Q.vue(g, _sans_retenu(K), q, "en", "en").statut == "contradictoire"


def test_retenu_sait_echouer(monkeypatch):
    """Défaut injecté : le mot retenu ignoré (repli D20). Les cas du point 9 changent de statut : le test n'est pas vide."""
    K = _k_bat("attestees_seules")
    monkeypatch.setattr(Q.K04, "est_retenu", lambda self, L, c, w: False)
    assert Q.vue(G_UN_BAT_PAS_DE_BAT, K, Q_BAT, "en", "en").statut == "contradictoire"
    assert Q.vue(G_UN_BAT, K, Q_BAT, "en", "en").statut == "etablie"


def test_le_generateur_exerce_le_point_9():
    """Le générateur (et donc le différentiel) produit des K avec mots retenus, et des cas où `retenu` change le résultat :
    des `sens_inventorie` de mot retenu et des négations seulement possibles par lecture."""
    c = Q.couverture_retenu(1500, 20261206)
    assert c["avec_retenu"] > 100 and c["difference"] > 20, c
    assert c["sens_inventorie_retenu"] > 0 and c["negation_par_retenu"] > 0, c


def test_k_avec_retenu_et_sens_est_invalide():
    """Un mot retenu n'a aucun `sens/4` visible : sinon K est invalide (jamais un repli silencieux)."""
    K = _k_bat("complet")
    K2 = Q.K04(K.sens, K.sous, K.inclus, K.exhaustif, K.fond, K.concepts, retenu={("en", "n", "bat")})
    assert ("retenu_avec_sens", "en", "n", "bat") in K2.valider()


def _k_wyvern():
    """Le K du cas c24 : wyvern -> dragon par un pas `inclus` seulement proposé, dragon -> monster attesté."""
    return Q.construire_k([("att", ("sens", "en", "n", "wyvern", "c_w")), ("att", ("exhaustif", ("sens", "en", "n", "wyvern"))),
                           ("att", ("sens", "en", "n", "dragon", "c_d")), ("att", ("exhaustif", ("sens", "en", "n", "dragon"))),
                           ("att", ("sens", "en", "n", "monster", "c_m")), ("att", ("exhaustif", ("sens", "en", "n", "monster"))),
                           ("prop", ("inclus", "c_w", "c_d")), ("att", ("inclus", "c_d", "c_m"))])


PHI = ("inclus", "c_w", "c_d")


def test_point_7_preuve_sans_connaissance_ne_declenche_pas_inc4():
    """Point 7 (INC-4, lecture B) : « un wyvern, pas de dragon », type wyvern : la négation de dragon n'est que possible par
    connaissance (`negation_non_etablie`) ; la preuve n'a aucune hypothèse de connaissance : INC-4 ne se déclenche pas
    (la lecture littérale de la précision 3 la rendait incompatible avec elle-même) ; `etablie_sous_hypotheses`."""
    g = _graphe([("e1", "wyvern"), ("e2", "dragon")], {"e2"})
    v = Q.vue(g, _k_wyvern(), ("type", "x", "wyvern"), "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    (hyps,) = [h for _, _, h in v.certifiables]
    assert [h[2][0] for h in hyps] == ["negation_non_etablie"] and tuple(hyps[0][2][3]) == (PHI,)


def test_point_7_connaissance_supposee_qui_rend_la_negation_certaine_ou_possible():
    """Point 7 : en tenant pour certains les faits des hypothèses `connaissance` de la preuve, la négation N est recalculée
    (§ 3.3) ; si elle devient certaine ou possible par lecture, la preuve est incompatible. Cas c24 : le lien suppose PHI,
    donc `no dragon` devient certaine pour l'assertion `wyvern` ; `non_certifiee`."""
    g = _graphe([("e1", "wyvern"), ("e2", "dragon")], {"e2"})
    K = _k_wyvern()
    v = Q.vue(g, K, ("type", "x", "monster"), "en", "en")
    assert v.statut == "non_certifiee"
    ctx = Q.Ctx(g, K, "en", "en")
    h_neg = ("hyp", "connaissance_non_attestee", ("negation_non_etablie", "en", ("type", "e1", "wyvern"), Q.Liste((PHI,))))
    via = {("e2", "dragon", "n", "en", "wyvern")}
    assert ctx.inc4_viole({h_neg: via}, []) is None                       # aucune connaissance supposée : pas de violation
    h_conn = K.hyp_connaissance(PHI)
    assert ctx.inc4_viole({h_neg: via, h_conn: set()}, [])[0] == "negation"
    # le recalcul sous PHI tenu pour certain : la négation de dragon devient certaine pour l'assertion `wyvern` (§ 3.3)
    assert K.avec_certains([PHI]).classer_negation("en", "n", "wyvern", "en", "dragon") == ("certaine",)


def test_point_8_inc4_couvre_les_premisses_des_contraintes():
    """Point 8 : l'existence d'une entité citée par `nombre(E)` / `distinct(E1,E2)` est une prémisse citée : INC-4 la
    recalcule sous les faits de connaissance de la preuve, et la certification la transmet à INC-4."""
    g = O.Graphe(entites=(("e1", "wyvern"), ("e2", "dragon"), ("e3", "wyvern")), nombres=(("e3", 1),),
                 qualifs=(("e1", O.Qualif()), ("e2", O.Qualif("neg")), ("e3", O.Qualif())))
    K = _k_wyvern()
    ctx = Q.Ctx(g, K, "en", "en")
    hyps_n, prem = ctx.hyps_existence(["e3"])
    assert prem == [(("type", "_x", "wyvern"), {"_x": "e3"}, "en")]
    h_conn = {K.hyp_connaissance(PHI): set()}
    assert ctx.inc4_viole(h_conn, []) is None
    assert ctx.inc4_viole(h_conn, prem)[0] == "premisse"
    vus = []
    original = Q.Ctx.inc4_viole
    Q.Ctx.inc4_viole = lambda self, hyps, premisses: (vus.append(list(premisses)), original(self, hyps, premisses))[1]
    try:
        r = ctx.certification([("type", "y", "wyvern")], [("nombre", "y", 1)], {"y": "e3"})
    finally:
        Q.Ctx.inc4_viole = original
    assert r is not None and vus and all(prem[0] in p for p in vus), vus


# --- Le point 10 : un mot retenu garde ses sens attestés (§ 1.4, INV-K4) ----------------------------------------------------

def _k_coin(mode):
    """Le cas 114 : chair a le sens attesté c7 (inventaire déclaré exhaustif) ; coin a le sens attesté c7, partagé avec chair, et un
    sens proposé c8."""
    return Q.construire_k([("att", ("sens", "en", "n", "chair", "c7")), ("att", ("exhaustif", ("sens", "en", "n", "chair"))),
                           ("att", ("sens", "en", "n", "coin", "c7")), ("prop", ("sens", "en", "n", "coin", "c8"))], mode)


def _k_b1(mode):
    """Le cas 119 : chair a le sens attesté c7, qui atteint c9 par un pas `inclus` attesté ; b1 n'a qu'un sens contesté, c9, qui
    atteint donc chair."""
    return Q.construire_k([("att", ("sens", "en", "n", "chair", "c7")), ("att", ("exhaustif", ("sens", "en", "n", "chair"))),
                           ("att", ("inclus", "c7", "c9")), ("cont", ("sens", "en", "n", "b1", "c9"))], mode)


Q_CHAIR = ("type", "x", "chair")
G_CHAIR_PAS_DE_COIN = _graphe([("e1", "chair"), ("e2", "coin")], {"e2"})
G_CHAIR_PAS_DE_B1 = _graphe([("e1", "chair"), ("e2", "b1")], {"e2"})


def test_point_10_un_mot_retenu_garde_ses_sens_attestes_et_perd_le_reste():
    """Point 10 : en `attestees_seules`, coin est retenu (un sens proposé) mais garde son sens attesté c7 ; il perd tout
    `exhaustif` ; K est valide (INV-K4). b1, dont l'unique sens est contesté, est retenu sans aucun sens visible. Un sens fondé
    par un postulat est gardé."""
    K = _k_coin("attestees_seules")
    assert K.retenu == frozenset({("en", "n", "coin")})
    assert K.sens_ou_mot("en", "n", "coin") == frozenset({"c7"}) and not K.repli("en", "n", "coin")
    assert K.sens_ou_mot("en", "n", "chair") == frozenset({"c7"}) and K.exh_certain("en", "n", "chair")
    assert K.valider() == []
    Kb = _k_b1("attestees_seules")
    assert Kb.retenu == frozenset({("en", "n", "b1")}) and Kb.repli("en", "n", "b1")
    Kp = Q.construire_k([("post", "p1", ("sens", "en", "n", "mot", "c1")), ("prop", ("sens", "en", "n", "mot", "c2")),
                         ("att", ("exhaustif", ("sens", "en", "n", "mot")))], "attestees_seules")
    assert Kp.retenu == frozenset({("en", "n", "mot")}) and Kp.sens_ou_mot("en", "n", "mot") == frozenset({"c1"})
    assert Kp.exhaustif == frozenset() and Kp.valider() == []


def test_point_10_inv_k4_un_mot_retenu_n_a_ni_exhaustif_ni_sens_non_certain():
    """INV-K4 (§ 1.3) : un K dont un mot retenu a un `exhaustif`, ou un sens visible non certain, est invalide."""
    K = _k_coin("complet")
    assert Q.K04(K.sens, K.sous, K.inclus, K.exhaustif, K.fond, K.concepts, retenu={("en", "n", "chair")}).valider() == [
        ("retenu_avec_exhaustif", "en", "n", "chair")]
    assert ("retenu_avec_sens", "en", "n", "coin") in Q.K04(K.sens, K.sous, K.inclus, K.exhaustif, K.fond, K.concepts,
                                                          retenu={("en", "n", "coin")}).valider()


def test_point_10_cas_114_a_chair_no_coin():
    """Point 10, cas 114 : « a chair … no coin ». En `attestees_seules`, coin garde c7, partagé avec chair : la négation est
    possible par lecture, `etablie_sous_hypotheses` avec `negation_autre_sens`, et non `etablie` (le défaut du point 9, où coin
    perdait aussi son sens attesté)."""
    K = _k_coin("attestees_seules")
    assert K.classer_negation("en", "n", "chair", "en", "coin") == ("lecture",)
    v = Q.vue(G_CHAIR_PAS_DE_COIN, K, Q_CHAIR, "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert [h for _, _, h in v.certifiables] == [(("hyp", "lecture_sens", ("negation_autre_sens", "en", ("type", "e1", "chair"))),)]
    # le défaut du point 9 seul : le sens attesté est jeté, la négation ne touche plus rien
    K9 = _k_coin("complet").attestees_seules(sens_attestes_gardes=False)
    assert Q.vue(G_CHAIR_PAS_DE_COIN, K9, Q_CHAIR, "en", "en").statut == "etablie"
    # en `complet`, même lecture : le mode conservateur ne conclut pas plus fort
    assert Q.vue(G_CHAIR_PAS_DE_COIN, _k_coin("complet"), Q_CHAIR, "en", "en").statut == "etablie_sous_hypotheses"


def test_point_10_cas_119_pas_de_b1_difference_declaree():
    """Point 10, cas 119 : « a chair … no b1 », b1 n'ayant qu'un sens contesté qui atteint chair. En `complet`, la négation est
    possible par connaissance (`negation_non_etablie`, nature contestée) : `etablie_sous_hypotheses`. En `attestees_seules`, b1 n'a
    aucun sens visible : la négation ne touche rien, `etablie`. Différence déclarée (le mode conservateur ne l'est pas pour la
    négation), non un défaut."""
    vc = Q.vue(G_CHAIR_PAS_DE_B1, _k_b1("complet"), Q_CHAIR, "en", "en")
    assert vc.statut == "etablie_sous_hypotheses"
    (hyps,) = [h for _, _, h in vc.certifiables]
    assert [(h[1], h[2][0]) for h in hyps] == [("connaissance_contestee", "negation_non_etablie")]
    va = Q.vue(G_CHAIR_PAS_DE_B1, _k_b1("attestees_seules"), Q_CHAIR, "en", "en")
    assert va.statut == "etablie" and [h for _, _, h in va.certifiables] == [()]


def test_point_10_mot_retenu_avec_sens_atteste_en_appui_positif_porte_sens_inventorie():
    """Point 10 (b1) : « a coin », type chair ; coin est retenu et garde c7 : R1 le couvre, et, sans `exhaustif`, la preuve porte
    `sens_inventorie(O, coin)` (§ 3.2) : `etablie_sous_hypotheses`, sans hypothèse de connaissance. Même cas avec une négation
    qui le touche : jamais certaine."""
    K = _k_coin("attestees_seules")
    v = Q.vue(_graphe([("e1", "coin")]), K, Q_CHAIR, "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert [h for _, _, h in v.certifiables] == [(("hyp", "inventaire_non_exhaustif", ("sens_inventorie", "e1", "coin")),)]
    g = _graphe([("e1", "coin"), ("e2", "coin")], {"e2"})
    v = Q.vue(g, K, ("type", "x", "coin"), "en", "en")
    assert v.statut == "etablie_sous_hypotheses" and not v.contradictoires
    assert K.classer_negation("en", "n", "coin", "en", "coin") == ("lecture",)


def test_point_10_sait_echouer():
    """Défaut injecté : un mot retenu perd ses sens attestés (le point 9 seul). Les cas 114 et le positif de coin changent."""
    K9 = _k_coin("complet").attestees_seules(sens_attestes_gardes=False)
    assert Q.vue(G_CHAIR_PAS_DE_COIN, K9, Q_CHAIR, "en", "en").statut == "etablie"
    assert Q.vue(_graphe([("e1", "coin")]), K9, Q_CHAIR, "en", "en").statut == "inconnue"


def test_point_10_le_generateur_produit_des_mots_retenus_avec_et_sans_sens_attestes():
    """Le générateur (et donc le différentiel) produit, en `attestees_seules`, des K avec des mots retenus qui gardent un sens
    visible et des mots retenus sans sens visible, des textes qui les emploient, et des cas qui changent de résultat avec le point 10."""
    c = Q.couverture_point_10(1500, 20261206)
    assert c["texte_retenu_avec_sens"] > 50 and c["texte_retenu_sans_sens"] > 30, c
    assert c["k_retenu_avec_sens"] > 100 and c["k_retenu_sans_sens"] > 100, c
    assert c["change"] > 30 and c["change_statut"] > 30, c


# --- Points 11 et 12 du contrat (docs/NOYAU_0_4.md, « Corrections de l'orchestrateur après l'audit de sûreté ») -------------
# Point 12 (§ 3.1) : les faits d'un chemin forment un ensemble. Point 11 (§ 3.4, § 9) : l'ordre standard des preuves.
# Les attendus des cas minimaux m1a, m1b, m2, m3 sont tirés du contrat, jamais de la sortie d'un composant.

import itertools  # noqa: E402
import random  # noqa: E402
import subprocess  # noqa: E402
import tempfile  # noqa: E402


def _k(*entrees, mode="complet"):
    return Q.construire_k(list(entrees), mode, "t")


def _graphe_e(*faits):
    return Q.construire_graphe(list(faits))


def _lien(preuve, i=0):
    """Le lien de la i-ème justification d'une preuve projetée p(Regime, Sigma, Justifications, Hypotheses)."""
    return preuve[3][i][3][4]


def _sigma(preuve):
    return [(x[1][1], x[2]) for x in preuve[2]]


def _natures(preuve):
    return [h[1] for h in preuve[4]]


# Les K des cas minimaux (les mêmes faits que les cas du dossier de l'audit du différentiel).
_KM1 = ("att", ("sens", "fr", "n", "chat", "c1")), ("att", ("sens", "fr", "n", "felin", "c2")), \
    ("cont", ("sens", "fr", "n", "fauve", "c2")), ("att", ("exhaustif", ("sens", "fr", "n", "fauve"))), \
    ("prop", ("sous", "c1", "c2"))
_KM2 = ("att", ("sens", "fr", "n", "chat", "c1")), ("att", ("sens", "fr", "n", "felin", "c2")), ("prop", ("sous", "c1", "c2"))
_KM3 = ("prop", ("sens", "fr", "n", "chair", "c7")), ("att", ("sens", "fr", "n", "chair", "c9")), \
    ("att", ("sous", "c7", "c9")), ("att", ("exhaustif", ("sens", "fr", "n", "chair")))
_PASSAGES = {"e1": "p_1", "e2": "p_2"}


def _vue_min(K, graphe, requete):
    return Q.vue(graphe, K, requete, "fr", "fr", passages=_PASSAGES)


def test_m1a_deux_referents_ordre_des_preuves():
    """m1a (famille F1 : deux σ). Contrat, point 11 : les preuves sont rangées dans l'ordre standard des termes `preuve/6`, non
    par nombre d'hypothèses. Les deux référents appuient `type(x, felin)` : e1 (chat) sous deux hypothèses (le pas non attesté
    sous(c1,c2) et un inventaire non exhaustif), e2 (fauve) sous une seule (un sens contesté). Même régime ; Sigma
    [v(x)-e1] précède [v(x)-e2] : la preuve de e1, la plus chargée, est la première."""
    v = _vue_min(Q.construire_k(list(_KM1)), _graphe_e(("entite", "e1", "chat", "p_1"), ("entite", "e2", "fauve", "p_2")),
                 ("type", "x", "felin"))
    assert v.statut == "etablie_sous_hypotheses"
    assert [_sigma(p) for p in v.preuves] == [[("x", "e1")], [("x", "e2")]]
    p1, p2 = v.preuves
    assert _natures(p1) == ["connaissance_non_attestee", "inventaire_non_exhaustif"]
    assert p1[4][0][2][1] == ("sous", "c1", "c2") and p1[4][1][2] == ("sens_inventorie", "e1", "chat")
    assert _lien(p1) == ("couverture", "chat", "c1", Q.Liste([Q.Liste(["c1", "c2"])]))
    assert _natures(p2) == ["connaissance_contestee"] and p2[4][0][2][1] == ("sens", "fr", "n", "fauve", "c2")
    assert _lien(p2) == ("couverture", "fauve", "c2", Q.Liste([Q.Liste(["c2"])]))
    assert [p[3][0][1] for p in v.preuves] == [Q.Liste(), Q.Liste()]       # atome unique : chemin []
    assert [p[1] for p in v.preuves] == ["figuration"] * 2


def test_m1b_meme_sigma_autre_selection():
    """m1b (famille F2 : même σ, autre sélection). `ou([type(x,chat), type(x,felin)])`, un seul référent e1. Les deux sélections
    lient x à e1 : deux preuves de même Sigma, ordonnées ensuite par leurs justifications, donc par le chemin de l'atome : [1]
    (chat, sous la seule hypothèse d'inventaire) avant [2] (felin, qui y ajoute le pas non attesté)."""
    v = _vue_min(Q.construire_k(list(_KM1)), _graphe_e(("entite", "e1", "chat", "p_1")),
                 ("ou", [("type", "x", "chat"), ("type", "x", "felin")]))
    assert v.statut == "etablie_sous_hypotheses" and len(v.preuves) == 2
    assert [_sigma(p) for p in v.preuves] == [[("x", "e1")]] * 2
    assert [p[3][0][1] for p in v.preuves] == [Q.Liste([1]), Q.Liste([2])]
    assert [p[3][0][2][2] for p in v.preuves] == ["chat", "felin"]
    assert [_natures(p) for p in v.preuves] == [["inventaire_non_exhaustif"],
                                                ["connaissance_non_attestee", "inventaire_non_exhaustif"]]


def test_m2_disjonction_de_variables_differentes():
    """m2 (latent). `ou([type(y,chat), type(x,felin)])` : les deux branches lient des variables différentes. L'ordre standard
    compare Sigma d'abord : v(x) précède v(y) ; la preuve de la branche felin (σ = [v(x)-e1], deux hypothèses) précède celle de
    la branche chat (σ = [v(y)-e1], une hypothèse), contrairement à un classement par nombre d'hypothèses."""
    v = _vue_min(Q.construire_k(list(_KM2)), _graphe_e(("entite", "e1", "chat", "p_1")),
                 ("ou", [("type", "y", "chat"), ("type", "x", "felin")]))
    assert v.statut == "etablie_sous_hypotheses" and len(v.preuves) == 2
    assert [_sigma(p) for p in v.preuves] == [[("x", "e1")], [("y", "e1")]]
    assert [p[3][0][1] for p in v.preuves] == [Q.Liste([2]), Q.Liste([1])]
    assert [_natures(p) for p in v.preuves] == [["connaissance_non_attestee", "inventaire_non_exhaustif"],
                                                ["inventaire_non_exhaustif"]]


def test_m3_chemin_trivial_compte_une_fois():
    """m3 (famille F3, point 12). chair a deux sens : c7 (proposé, non certain) et c9 (attesté), c7 sous c9 (attesté) ; la requête
    demande le type `chair` dans la même langue. Pour S0 = c7, le chemin [c7] a pour faits {sens(fr,n,chair,c7)} : le fait
    sens(LT,…,S0) et le fait sens(LQ,…,Sn) sont un seul fait (même mot, même langue, S0 = Sn), qui compte une fois : 1 fait non
    certain. Le chemin [c7,c9] a {sens(c7), sous(c7,c9), sens(c9)} : 1 aussi. À égalité de faits non certains, le plus court :
    [c7]. Le chemin canonique est [S0]. Le lien est couverture(chair, c7, [[c7], [c9]]) et l'unique hypothèse est celle du sens c7."""
    K = Q.construire_k(list(_KM3))
    assert K.chemin_canon("c7", "fr", "n", "chair", "fr", "chair")[0] == ("c7",)
    assert K.chemin_canon("c9", "fr", "n", "chair", "fr", "chair")[0] == ("c9",)
    v = _vue_min(K, _graphe_e(("entite", "e1", "chair", "p_1")), ("type", "x", "chair"))
    assert v.statut == "etablie_sous_hypotheses" and len(v.preuves) == 1
    p = v.preuves[0]
    assert _lien(p) == ("couverture", "chair", "c7", Q.Liste([Q.Liste(["c7"]), Q.Liste(["c9"])]))
    assert _natures(p) == ["connaissance_non_attestee"] and p[4][0][2][1] == ("sens", "fr", "n", "chair", "c7")


def test_point_12_ne_confond_ni_les_langues_ni_les_mots():
    """Le fait compte une fois seulement quand le type a le même mot ET la même langue que l'assertion et que S0 = Sn : sinon
    deux faits distincts. Deux sens proposés pour le type (fr/felin ; en/chair) : le chemin trivial [c7] en a deux, le chemin
    [c7,c9] un seul, et il l'emporte."""
    att, prop = "att", "prop"
    # autre mot, même langue : sens(fr,chair,c7) et sens(fr,felin,c7) sont deux faits
    K = _k((prop, ("sens", "fr", "n", "chair", "c7")), (prop, ("sens", "fr", "n", "felin", "c7")),
           (att, ("sens", "fr", "n", "felin", "c9")), (att, ("sous", "c7", "c9")))
    assert K.chemin_canon("c7", "fr", "n", "felin", "fr", "chair")[0] == ("c7", "c9")
    # même mot, autre langue
    K = _k((prop, ("sens", "fr", "n", "chair", "c7")), (prop, ("sens", "en", "n", "chair", "c7")),
           (att, ("sens", "en", "n", "chair", "c9")), (att, ("sous", "c7", "c9")))
    assert K.chemin_canon("c7", "en", "n", "chair", "fr", "chair")[0] == ("c7", "c9")
    # même mot, même langue : un seul fait
    K = _k((prop, ("sens", "fr", "n", "chair", "c7")), (att, ("sens", "fr", "n", "chair", "c9")), (att, ("sous", "c7", "c9")))
    assert K.chemin_canon("c7", "fr", "n", "chair", "fr", "chair")[0] == ("c7",)


def _canon_exhaustif(K, s0, LQ, cat, T, LT, W):
    """Le chemin canonique par énumération de tous les chemins simples (§ 3.1) : le plus petit dans l'ordre (nombre de faits non
    certains de l'ENSEMBLE des faits, longueur, ordre standard de la liste des nœuds)."""
    cibles = K.noeuds(LQ, cat, T)
    meilleur = None

    def rec(chemin):
        nonlocal meilleur
        n = chemin[-1]
        if n in cibles:
            faits = {("sous", a, b) for a, b in zip(chemin, chemin[1:])}
            faits = {("inclus", a, b) if ("inclus", a, b) in K.fond else ("sous", a, b) for _, a, b in faits}
            faits |= {f for f in (("sens", LT, cat, W, s0), ("sens", LQ, cat, T, n)) if f in K.fond}
            etiquette = (sum(1 for f in faits if not K.certain(f)), len(chemin), Q.cle_standard(Q.Liste(chemin)))
            if meilleur is None or etiquette < meilleur[0]:
                meilleur = (etiquette, tuple(chemin))
        for a, b in sorted(K.sous, key=lambda p: (Q.ko(p[0]), Q.ko(p[1]))):
            if a == n and b not in chemin:
                rec(chemin + [b])

    rec([s0])
    return None if meilleur is None else meilleur[1]


def test_chemin_canonique_egale_l_enumeration_exhaustive():
    """§ 3.1 : « une recherche de Dijkstra sur ces étiquettes le trouve (l'ordre est préservé par prolongement) » : sur des K
    aléatoires (même mot et même langue le plus souvent : le cas du point 12), le chemin de l'oracle est celui de l'énumération
    de tous les chemins simples, avec les faits en ensemble."""
    rng = random.Random(20261206)
    noeuds = ["c1", "c2", "c3", "c4", "c5", "c6"]
    verifies = 0
    for _ in range(400):
        ent = []
        for a, b in itertools.permutations(noeuds, 2):
            if rng.random() < 0.3:
                ent.append((rng.choice(["att", "att", "prop"]), ("sous", a, b)))
        mot_t = rng.choice(["w", "w", "t"])
        for n in noeuds:
            if rng.random() < 0.5:
                ent.append((rng.choice(["att", "prop"]), ("sens", "fr", "n", "w", n)))
            if rng.random() < 0.4:
                ent.append((rng.choice(["att", "prop"]), ("sens", rng.choice(["fr", "fr", "en"]), "n", mot_t, n)))
        if not ent:
            continue
        K = _k(*ent)
        LQ = rng.choice(["fr", "fr", "en"])
        for s0 in sorted(K.sens_ou_mot("fr", "n", "w"), key=Q.ko):
            if isinstance(s0, tuple):
                continue
            canon = K.chemin_canon(s0, LQ, "n", mot_t, "fr", "w")
            attendu = _canon_exhaustif(K, s0, LQ, "n", mot_t, "fr", "w")
            assert (None if canon is None else canon[0]) == attendu, (ent, s0, LQ, mot_t)
            verifies += canon is not None
    assert verifies > 300


# --- le comparateur d'ordre standard (point 11) ------------------------------------------------------------------------

def test_ordre_standard_documente():
    """Var < Nombre < ... < Composé ; les composés par arité, puis nom, puis arguments ; les atomes alphabétiquement (par
    caractère)."""
    k = Q.cle_standard
    assert k(Q.Var()) < k(-5) < k(0) < k(3) < k("a") < k(("a", 1))
    # nombres : par valeur ; à valeur égale, le flottant avant l'entier
    assert k(2) < k(2.5) < k(3) and k(1.0) < k(1) < k(2.0) < k(2)
    # atomes : alphabétique par caractère (majuscules avant minuscules, préfixe avant extension)
    assert k("Z") < k("a") < k("ab") < k("b") and k("a") < k("a b") < k("ab") and k("") < k("a")
    # composés : arité, puis nom, puis arguments
    assert k(("z", "a")) < k(("a", "a", "a"))                      # arité d'abord : 1 < 2... et 2 < 3
    assert k(("zz", "x")) < k(("a", "x", "y")) < k(("b", "x", "y")) < k(("b", "x", "z")) < k(("b", "y", "a"))
    assert k(("f", ("g", 1))) < k(("f", ("g", 2))) < k(("f", ("h", 0)))
    # une liste est le composé '[|]'/2 ; [] précède tous les atomes
    assert k(Q.Liste()) < k("") < k("a")
    assert k(Q.Liste(["a"])) < k(Q.Liste(["b", "c"])) < k(("f", "x", "y"))       # '[|]'/2 : arité 2, nom '[|]' avant 'f'
    # un élément de preuve : Sigma d'abord (v(x) avant v(y)), puis les justifications
    assert k(("-", ("v", "x"), "e2")) < k(("-", ("v", "y"), "e1"))


def _pl(t) -> str:
    """Un terme de test en texte Prolog."""
    if isinstance(t, Q.Var):
        return "_"
    if isinstance(t, Q.Chaine):
        return '"' + str(t).replace("\\", "\\\\").replace('"', '\\"') + '"'
    if isinstance(t, float):
        return repr(t)
    if isinstance(t, int):
        return str(t)
    if isinstance(t, Q.Liste):
        return "[" + ", ".join(_pl(x) for x in t) + "]"
    if isinstance(t, tuple):
        return O.pl_atome(t[0]) + "(" + ", ".join(_pl(x) for x in t[1:]) + ")"
    return O.pl_atome(t)


TERMES_ORDRE = [
    Q.Var(), -3, 0, 1, 1.0, 0.5, 2, 2.0, 7, 10, 100, -0.5,
    "a", "b", "B", "Z", "ab", "a b", "é", "ÿ", "", "[]", "[a", "{}", "foo", "Foo", "x1", "x10", "x2",
    Q.Chaine(""), Q.Chaine("a"), Q.Chaine("B"), Q.Chaine("zz"),
    Q.Liste(), Q.Liste(["a"]), Q.Liste(["b", "c"]), Q.Liste(["a", "b"]), Q.Liste([1, 2]), Q.Liste([Q.Liste()]),
    ("f", "x"), ("f", "y"), ("f", "x", "y"), ("f", "x", "x"), ("g", "a"), ("g", "a", "b"), ("e", "a", "b", "c"),
    ("a", "z"), ("b", "a"), ("f", ("g", 1)), ("f", ("g", 2)), ("f", ("h", 0)), ("f", 1), ("f", 1.0), ("f", Q.Liste()),
    ("-", ("v", "x"), "e1"), ("-", ("v", "x"), "e2"), ("-", ("v", "y"), "e1"),
    ("j", Q.Liste([1]), ("type", ("v", "x"), "chat"), ("appui", "e1", "e1", "p_1", ("chemin", "chat", Q.Liste(["c1"])))),
    ("j", Q.Liste([2]), ("type", ("v", "x"), "chat"), ("appui", "e1", "e1", "p_1", ("chemin", "chat", Q.Liste(["c1"])))),
    ("p", "figuration", Q.Liste([("-", ("v", "x"), "e1")]), Q.Liste(), Q.Liste()),
    ("p", "classement", Q.Liste([("-", ("v", "x"), "e1")]), Q.Liste(), Q.Liste()),
    ("hyp", "lecture_sens", ("sens_suppose", "e1", "chat", "felin")), ("hyp", "connaissance_non_attestee", "z"),
]


def test_ordre_standard_contre_swipl():
    """Le comparateur contre `msort/2` de swipl, sur des termes représentatifs : nombres (entiers, flottants, à valeur égale),
    atomes (casse, espace, accents, vide, '[]', '{}'), chaînes, [], listes, composés (arité, nom, arguments), éléments de
    preuve. La clé de Python et swipl rangent les mêmes termes dans le même ordre ; en cas de termes égaux, par numéro."""
    rng = random.Random(7)
    indexes = list(range(len(TERMES_ORDRE)))
    rng.shuffle(indexes)
    var_i = next(i for i, t in enumerate(TERMES_ORDRE) if isinstance(t, Q.Var))
    with tempfile.TemporaryDirectory() as rep:
        script = Path(rep) / "ordre.pl"
        lignes = [":- initialization(main).", "main :- L = ["]
        lignes.append(",\n".join(f"  {_pl(TERMES_ORDRE[i])}-{i}" for i in indexes))
        lignes.append("  ], msort(L, S), forall(member(_-I, S), (write(I), nl)), halt.")
        script.write_text("\n".join(lignes) + "\n", encoding="utf-8")
        r = subprocess.run(["swipl", str(script)], capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=60,
                           env=dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8"))
    assert r.returncode == 0, r.stderr[-2000:]
    de_swipl = [int(x) for x in r.stdout.split()]
    assert sorted(de_swipl) == sorted(indexes)
    de_python = [i for i in sorted(indexes, key=lambda i: (Q.cle_standard(TERMES_ORDRE[i]), i))]
    assert de_python == de_swipl
    assert de_python[0] == var_i                                   # la variable précède tout


def test_sigma_et_justifications_dans_l_ordre_des_preuves():
    """Les preuves d'un résultat sont rendues dans l'ordre standard (`v.preuves` est trié par la clé standard, sans doublon
    d'ordre : aucune paire n'est dans le désordre)."""
    cas = list(Q.cas_aleatoires_04(20261206, 300))
    vues = [Q.vue(c.g, c.K, c.f, c.LT, c.LQ) for c in cas]
    avec = [v for v in vues if len(v.preuves) > 1]
    assert len(avec) > 10
    for v in avec:
        cles = [Q.cle_standard(p) for p in v.preuves]
        assert cles == sorted(cles)


# --- la mesure du différentiel (point 11) : le pilote Prolog, sans moteur ---------------------------------------------------

def test_pilote_mesures():
    """Les trois mesures du pilote (a) statut, (b) ensemble, (c) ordre : le critère « première preuve » a disparu ; un même
    ensemble dans un autre ordre n'est qu'un écart de (c)."""
    import differentiel_04 as D
    P1, P2, P3 = ("p(figuration, [v(x)-e1], [], []), p(figuration, [v(x)-e2], [], []), "
                  "p(figuration, [v(x)-e3], [], [hyp(a, b)])").split("), ")
    P1, P2, P3 = P1 + ")", P2 + ")", P3
    cas = [
        ("etablie_sous_hypotheses", f"[{P1}, {P2}]", "etablie_sous_hypotheses", f"[{P1}, {P2}]", "1, 1, 1"),
        ("etablie_sous_hypotheses", f"[{P1}, {P2}]", "etablie_sous_hypotheses", f"[{P2}, {P1}]", "1, 1, 0"),
        ("etablie_sous_hypotheses", f"[{P1}, {P2}]", "etablie_sous_hypotheses", f"[{P1}]", "1, 0, na"),
        ("etablie_sous_hypotheses", f"[{P1}]", "etablie_sous_hypotheses", f"[{P1}, {P3}]", "1, 0, na"),
        ("etablie_sous_hypotheses", f"[{P1}]", "etablie", f"[{P1}]", "0, na, na"),
        ("inconnue", "[]", "inconnue", "[]", "1, na, na"),
        ("mal_formee", "[]", "erreur", "[]", "1, na, na"),
    ]
    with tempfile.TemporaryDirectory() as rep:
        script = Path(rep) / "m.pl"
        corps = "\n".join(f"  mesure({a}, {b}, {c}, {d}, S{i}, E{i}, O{i}), format(\"~w, ~w, ~w~n\", [S{i}, E{i}, O{i}]),"
                          for i, (a, b, c, d, _) in enumerate(cas))
        script.write_text(":- use_module(library(lists)).\n:- use_module(library(apply)).\n" + D.PILOTE_MESURE
                          + f":- initialization(main).\nmain :-\n{corps}\n  halt.\n", encoding="utf-8")
        r = subprocess.run(["swipl", str(script)], capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=60,
                           env=dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8"))
    assert r.returncode == 0, r.stderr[-2000:]
    assert r.stdout.splitlines() == [c[4] for c in cas], (r.stdout, r.stderr[-1500:])


def test_rapport_differentiel():
    """Les trois compteurs ; échec sur (a) ou (b), pas sur (c)."""
    import collections
    import differentiel_04 as D
    d = lambda **kw: collections.defaultdict(list, kw)
    ok, echec = D.rapport({"m": d(cas=["g0", "g1"], ensemble_total=["g0", "g1"], ordre_total=["g0", "g1"], ordre_ecarts=["g1"])})
    assert not echec and "(c) ordre des preuves égal   : 1/2" in ok and "(a) statuts égaux            : 2/2" in ok
    assert D.rapport({"m": d(cas=["g0"], statut_ecarts=["g0"])})[1]
    assert D.rapport({"m": d(cas=["g0"], ensemble_total=["g0"], ensemble_ecarts=["g0"])})[1]


def test_export_porte_les_preuves_dans_l_ordre():
    """`attendu(Statut, Preuves)` : les preuves de l'oracle, en ordre standard, listées pour les seuls statuts établis."""
    import differentiel_04 as D
    for c in itertools.islice(Q.cas_aleatoires_04(3, 40), 40):
        st, ps = D.resultat_oracle(c)
        assert (len(ps) > 0) == (st in ("etablie", "etablie_sous_hypotheses"))


# --- Le point 13 : `K:lexique_partiel(L)` ; le repli d'un mot sans `sens/4` n'est pas exhaustif (§ 3.1 à 3.3, D20) ----------
# Un K à périmètre restreint déclare que, dans la langue L, un mot sans `sens/4` peut avoir des sens hors de son périmètre.
# Le repli `mot(L, W)` est alors traité comme celui d'un mot retenu sans sens visible (point 9) : `sens_inventorie` en R1 ;
# une négation qui le touche est au plus possible par lecture. Sans `lexique_partiel`, D20 est inchangé.

Q_LION = ("type", "x", "lion")
G_UN_LION = _graphe([("e1", "lion")])
G_UN_LION_PAS_DE_LION = _graphe([("e1", "lion"), ("e2", "lion")], {"e2"})


def _k_sans_lion(*langues):
    """Un K sans aucun `sens/4` pour lion (ni pour aucun mot), qui déclare `lexique_partiel` pour les langues données."""
    return Q.construire_k([], "complet", lexique_partiel=langues)


def test_lexique_partiel_k_le_declare_par_langue():
    """Point 13 : un K sans `lexique_partiel` vaut lexique_partiel vide ; la déclaration est par langue ; les modes dérivés la
    gardent."""
    assert Q.construire_k([], "complet").lexique_partiel == frozenset()
    K = _k_sans_lion("en")
    assert K.lexique_partiel == frozenset({"en"}) and K.est_lexique_partiel("en") and not K.est_lexique_partiel("fr")
    assert K.attestees_seules().lexique_partiel == frozenset({"en"})
    assert K.prive_des_non_certains().lexique_partiel == frozenset({"en"})
    assert K.valider() == []


def test_un_lion_sous_lexique_partiel_est_etablie_sous_hypotheses_avec_sens_inventorie():
    """Point 13, § 3.2 : « a lion », sous `lexique_partiel(en)` et sans `sens/4` pour lion : R1 ajoute `sens_inventorie`."""
    v = Q.vue(G_UN_LION, _k_sans_lion("en"), Q_LION, "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert [h for _, _, h in v.certifiables] == [(("hyp", "inventaire_non_exhaustif", ("sens_inventorie", "e1", "lion")),)]


def test_un_lion_pas_de_lion_sous_lexique_partiel_est_une_negation_par_lecture():
    """Point 13, § 3.3 : « a lion … no lion » sous `lexique_partiel` : la négation n'est pas certaine, elle est possible par
    lecture (`negation_autre_sens`) ; ce n'est pas `contradictoire`. Aucune hypothèse de connaissance."""
    K = _k_sans_lion("en")
    assert K.classer_negation("en", "n", "lion", "en", "lion") == ("lecture",)
    v = Q.vue(G_UN_LION_PAS_DE_LION, K, Q_LION, "en", "en")
    assert v.statut == "etablie_sous_hypotheses" and not v.contradictoires and not v.fausses
    (hyps,), = [[h for _, _, h in v.certifiables]]
    assert hyps == (("hyp", "inventaire_non_exhaustif", ("sens_inventorie", "e1", "lion")),
                    ("hyp", "lecture_sens", ("negation_autre_sens", "en", ("type", "e1", "lion"))))
    assert all(h[1] not in Q.NATURES_CONNAISSANCE for h in hyps)


def test_sans_lexique_partiel_le_comportement_d20_est_inchange():
    """Point 13 : les mêmes cas sans `lexique_partiel` gardent D20 : « a lion » est `etablie` sans hypothèse, « a lion … no
    lion » est `contradictoire` (négation certaine)."""
    K = _k_sans_lion()
    assert K.classer_negation("en", "n", "lion", "en", "lion") == ("certaine",)
    v = Q.vue(G_UN_LION, K, Q_LION, "en", "en")
    assert v.statut == "etablie" and [h for _, _, h in v.certifiables] == [()]
    v = Q.vue(G_UN_LION_PAS_DE_LION, K, Q_LION, "en", "en")
    assert v.statut == "contradictoire" and not v.certifiables


def test_lexique_partiel_d_une_autre_langue_ne_change_rien():
    """Point 13 : la déclaration est par langue (comme `sens/4`) : `lexique_partiel(fr)` ne touche pas un texte anglais ; et la
    langue du texte compte pour le mot du texte, celle de la requête pour le type."""
    K = _k_sans_lion("fr")
    assert Q.vue(G_UN_LION, K, Q_LION, "en", "en").statut == "etablie"
    assert Q.vue(G_UN_LION_PAS_DE_LION, K, Q_LION, "en", "en").statut == "contradictoire"
    # la langue du mot : `mot(fr, lion)` et `mot(en, lion)` sont deux nœuds ; seul celui de la langue déclarée est partiel
    Ken = _k_sans_lion("en")
    assert Ken.classer_negation("fr", "n", "lion", "fr", "lion") == ("certaine",)
    assert Ken.classer_negation("en", "n", "lion", "en", "lion") == ("lecture",)
    assert Ken.classer_negation("en", "n", "lion", "fr", "lion") is None               # aucun couple relié


def test_lexique_partiel_ne_touche_pas_un_mot_qui_a_des_sens():
    """Point 13 : seul un mot SANS `sens/4` prend le repli non exhaustif ; un mot qui a des sens et un `exhaustif` certain
    garde sa négation certaine, même sous `lexique_partiel`."""
    K = Q.construire_k([("att", ("sens", "en", "n", "lion", "c1")), ("att", ("exhaustif", ("sens", "en", "n", "lion")))],
                       "complet", lexique_partiel=("en",))
    assert K.classer_negation("en", "n", "lion", "en", "lion") == ("certaine",)
    assert Q.vue(G_UN_LION_PAS_DE_LION, K, Q_LION, "en", "en").statut == "contradictoire"
    assert Q.vue(G_UN_LION, K, Q_LION, "en", "en").statut == "etablie"


def test_lexique_partiel_et_mot_retenu_se_cumulent_sans_double_hypothese():
    """Point 13 : un mot retenu (point 9) d'une langue `lexique_partiel` n'a qu'une hypothèse `sens_inventorie`."""
    K = _k_bat("attestees_seules").avec_lexique_partiel(("en",))
    v = Q.vue(G_UN_BAT, K, Q_BAT, "en", "en")
    assert [h for _, _, h in v.certifiables] == [(("hyp", "inventaire_non_exhaustif", ("sens_inventorie", "e1", "bat")),)]
    assert Q.vue(G_UN_BAT_PAS_DE_BAT, K, Q_BAT, "en", "en").statut == "etablie_sous_hypotheses"


def test_inc3_ne_tient_pas_pour_exhaustif_le_repli_d_un_mot_de_lexique_partiel():
    """§ 2 INC-3 (« dont l'inventaire du mot est certainement exhaustif », avec le point 13) : comme pour un mot retenu, deux
    `negation_autre_sens` dont la négation touche le repli d'un `lexique_partiel` ne sont pas incompatibles."""
    g = _graphe([("e1", "lion"), ("e2", "lion"), ("e3", "lion")], {"e3"})
    q = ("et", [("type", "x", "lion"), ("type", "y", "lion")])
    assert Q.vue(g, _k_sans_lion("en"), q, "en", "en").statut == "etablie_sous_hypotheses"
    assert Q.vue(g, _k_sans_lion(), q, "en", "en").statut == "contradictoire"


def test_lexique_partiel_sait_echouer(monkeypatch):
    """Défaut injecté : `lexique_partiel` ignoré (repli D20 exhaustif). Les cas du point 13 changent de statut : le test n'est
    pas vide."""
    K = _k_sans_lion("en")
    monkeypatch.setattr(Q.K04, "est_lexique_partiel", lambda self, L: False)
    assert Q.vue(G_UN_LION_PAS_DE_LION, K, Q_LION, "en", "en").statut == "contradictoire"
    assert Q.vue(G_UN_LION, K, Q_LION, "en", "en").statut == "etablie"


def test_le_generateur_exerce_le_point_13_sans_en_faire_la_majorite():
    """Le générateur (et donc le différentiel) tire des K `lexique_partiel`, en minorité ; les graphes, K et requêtes tirés sont
    ceux d'avant le point 13 (hors le gabarit des K `lexique_partiel`) ; `lexique_partiel` change des statuts et ajoute des `sens_inventorie` et des négations par
    lecture. `tout_certain` n'en tire jamais (§ 8 (iv))."""
    c = Q.couverture_lexique_partiel(1500, 20261206)
    assert 0.1 < c["avec_lexique_partiel"] / c["cas"] < 0.35, c
    assert c["change"] > 20 and c["change_statut"] > 5, c
    assert c["sens_inventorie_en_plus"] > 0 and c["negation_par_lecture_en_plus"] > 0, c
    avant = list(Q.cas_aleatoires_04(11, 80, lexique_partiel=False))
    apres = list(Q.cas_aleatoires_04(11, 80))
    cle = lambda c: (c.LT, c.LQ, c.mode, c.K.sens, c.K.fond)
    assert [cle(c) for c in avant] == [cle(c) for c in apres]                  # K, langues et modes : ceux d'avant
    assert [(c.g, c.f) for c, d in zip(avant, apres) if not d.K.lexique_partiel] == \
        [(c.g, c.f) for c in apres if not c.K.lexique_partiel]                 # sans `lexique_partiel` : cas identiques
    assert all(not c.K.lexique_partiel for c in avant) and any(c.K.lexique_partiel for c in apres)
    assert all(not c.K.lexique_partiel for c in Q.cas_aleatoires_04(11, 80, tout_certain=True))


def test_export_differentiel_transmet_lexique_partiel(tmp_path):
    """L'export écrit `k04_diff_lexique_partiel(NomK, [Langues])` pour les K qui la déclarent, relu par le lecteur de termes ;
    le pilote en fait des `lexique_partiel/1` du module de K."""
    import differentiel_04 as D
    cas = list(Q.cas_aleatoires_04(7, 120))
    avec = [c for c in cas if c.K.lexique_partiel]
    assert avec and len(avec) < len(cas) / 2
    D.exporter(cas, str(tmp_path / "e.pl"))
    texte = (tmp_path / "e.pl").read_text(encoding="utf-8")
    assert texte.count("k04_diff_lexique_partiel(kd") == len({id(c.K_complet or c.K) for c in avec})
    assert D.relire(str(tmp_path / "e.pl"), cas) == 0
    assert "lexique_partiel(M" in D.PILOTE.replace("assertz(M:lexique_partiel(L))", "lexique_partiel(M")
