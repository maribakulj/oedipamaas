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
    assert len(res) == 51  # 31 cas d'origine + 14 cas issus de l'audit (aud7, aud8, aud9) + 6 cas du point 10 (aud10 : mot retenu qui garde ses sens attestés, cas 114 et 119 de la propriété (b))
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
