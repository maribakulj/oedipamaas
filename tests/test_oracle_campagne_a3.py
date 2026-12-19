"""Campagne A, lot A3 : les extensions de l'oracle O1 (`tests/oracle/oracle_noyau_04.py`, § 7 de ce module ; spécification :
`SPEC_CAMPAGNE_A.md`, § 4.1, avec § 2.2 à 2.5 pour les attendus et § 5.4 pour les mutants de l'oracle MO1 à MO5).

Les attendus sont écrits d'après le contrat (docs/NOYAU_0_4.md, § 6 et « Tranche 2 après la revue sémantique » ; docs/POLITIQUE_PREFERENCE.md,
§ 6.1 bis) et le § 2.5 de la spécification de la campagne, jamais d'après une sortie de l'oracle ou d'un moteur. Les cas sont tous de la
couche I (un K fourni directement à l'interface, comme dans `test_oracle_tranche2.py`). Aucun moteur Prolog n'est appelé.

Ce que chaque groupe de tests tue (mutants de l'oracle, § 5.4) :
  MO1 (B5 désactivé)                           : CF-01, CF-02, CF-03 ;
  MO2 (INC-6 aux alias certains seulement)      : CF3-01, CF3-03 (et la définition d'INC-6^arête) ;
  MO3 (clôture proposée comptée comme certaine) : CA-01, CA-04, CA-05, CH-02, CH-03 ;
  MO4 (postulats des contraintes omis)          : CP-01 et ses variantes (AFF-1) ;
  MO5 (recherche exhaustive arrêtée à la première combinaison) : le contrôle F26-P4.

Pour appliquer un mutant sans toucher au dépôt : copier `tests/oracle/` dans un dossier, y modifier la copie, et lancer ce fichier avec
`ORACLE04_REPERTOIRE=<le dossier copié>` (il doit contenir `oracle_noyau.py` et `oracle_noyau_04.py`)."""
import itertools
import json
import os
import random
import sys
from pathlib import Path

import pytest

_REP = os.environ.get("ORACLE04_REPERTOIRE") or str(Path(__file__).resolve().parent / "oracle")
sys.path.insert(0, _REP)
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402

pytestmark = pytest.mark.campagne_a

L = Q.Liste
att = lambda f: ("att", f)                      # noqa: E731
prop = lambda f: ("prop", f)                    # noqa: E731
cont = lambda f: ("cont", f)                    # noqa: E731
post = lambda i, f: ("post", i, f)              # noqa: E731
dsg = lambda L_, c, i: ("designe", L_, c, i)    # noqa: E731
exh = lambda L_, c: ("exhaustif", ("designe", L_, c))   # noqa: E731
ali = lambda a, b: ("alias", a, b)              # noqa: E731
dst = lambda a, b, s="bible": ("distincts", a, b, s)    # noqa: E731


def K2(entrees, mode="complet", cles=None):
    return Q.construire_k(entrees, mode, "ca3", cles=cles)


def G(*faits):
    return Q.construire_graphe(list(faits))


def ent(e, t="homme"):
    return ("entite", e, t, f"p_{e}")


def nom(a, e, n):
    return ("nom", a, e, n, f"p_{a}")


def vue(k, g, f, LT="en", LQ="en", **kw):
    return Q.vue(g, k, f, LT, LQ, tranche=2, **kw)


def statut(k, g, f, LT="en", LQ="en", **kw):
    return vue(k, g, f, LT, LQ, **kw).statut


def hyps_du_premier(v):
    return min((h for _, _, h in v.certifiables), key=len)


def contenus(v):
    return sorted(h[2][0] for h in hyps_du_premier(v))


# ---------------------------------------------------------------------------------------------------------
# Les cas du § 2.5 de la spécification
# ---------------------------------------------------------------------------------------------------------

G_D = G(ent("e1"), nom("n1", "e1", "david"))
Q_D = ("nom", "x", ["DAVID"])
DAVID = [att(dsg("en", "DAVID", "i_d"))]
SUPPOSEE = ("hyp", "designation", ("designation_supposee", "n1", "DAVID", L(["DAVID"])))


def test_ca_01_la_presence_ne_clot_rien():
    """CA-01 (EX-2, NOYAU_0_4.md § 6 : « monde ouvert par défaut ») : un individu sans clôture ne rend jamais un nom inconditionnel ;
    l'hypothèse est `designation_supposee(n1, DAVID, [DAVID])`, et K ne porte aucun postulat."""
    a = Q.analyser(G_D, K2(DAVID), Q_D, "en", "en")
    assert a["statut"] == "etablie_sous_hypotheses" and a["postulats"] == []
    assert hyps_du_premier(vue(K2(DAVID), G_D, Q_D)) == (SUPPOSEE,)


def test_ca_02_cloture_attestee_pas_de_postulat():
    k = K2(DAVID + [att(exh("en", "DAVID"))])
    a = Q.analyser(G_D, k, Q_D, "en", "en")
    assert a["statut"] == "etablie" and a["postulats"] == []


def test_ca_03_cloture_postulee_meme_statut_postulat_nomme():
    """CA-03 (AFF-1, B1) : une clôture postulée est un fait certain (§ 1.2, P-1 (a)) : même statut que l'attestée, mais le postulat est
    identifiable. Le témoin de CA-02 : mêmes statut et hypothèses, aucun postulat."""
    k = K2(DAVID + [post("p_clot_david", exh("en", "DAVID"))])
    a = Q.analyser(G_D, k, Q_D, "en", "en")
    assert a["statut"] == "etablie" and a["postulats"] == ["p_clot_david"]
    assert a["certifications"][0]["postulats"] == ["p_clot_david"]
    a2 = Q.analyser(G_D, K2(DAVID + [att(exh("en", "DAVID"))]), Q_D, "en", "en")
    assert (a["statut"], a["certifications"][0]["hypotheses"]) == (a2["statut"], a2["certifications"][0]["hypotheses"])


@pytest.mark.parametrize("marque", [prop, cont], ids=["ca_04_proposee", "ca_05_contestee"])
def test_ca_04_05_cloture_non_certaine_vaut_absence(marque):
    """CA-04, CA-05 (NOYAU_0_4.md § 6 : « un `exhaustif(designe(LT, C))` visible et non certain se traite comme absent : designation_supposee,
    sans hypothèse de connaissance sur l'exhaustif »)."""
    k = K2(DAVID + [marque(exh("en", "DAVID"))])
    v = vue(k, G_D, Q_D)
    assert v.statut == "etablie_sous_hypotheses" and hyps_du_premier(v) == (SUPPOSEE,)
    assert Q.analyser(G_D, k, Q_D, "en", "en")["postulats"] == []


def test_ca_06_membre_propose_sous_cloture_postulee():
    """CA-06 : `complet` : hypothèse de connaissance sur le membre proposé seule, postulat de la clôture ; `attestees_seules` : le membre est
    retiré, la clôture avec lui (INV-K4 étendu, § 6) : `designation_supposee`, aucun postulat."""
    faits = [att(dsg("en", "DAVID", "i_d")), prop(dsg("en", "DAVID", "i_e")), post("p", exh("en", "DAVID"))]
    a = Q.analyser(G_D, K2(faits), Q_D, "en", "en")
    assert a["statut"] == "etablie_sous_hypotheses" and a["postulats"] == ["p"]
    h = hyps_du_premier(vue(K2(faits), G_D, Q_D))
    assert [x[2][0] for x in h] == ["connaissance"] and h[0][2][1] == dsg("en", "DAVID", "i_e")
    b = Q.analyser(G_D, K2(faits, "attestees_seules"), Q_D, "en", "en")
    assert b["statut"] == "etablie_sous_hypotheses" and b["postulats"] == []
    assert b["certifications"][0]["hypotheses"] == [Q.pl(SUPPOSEE)]


def test_ca_07_08_k_invalide_erreur_nommee_dans_l_export():
    """CA-07 (INV-X1) et CA-08 (INV-K5) : l'export rend une erreur nommée avec le témoin, jamais un résultat."""
    k7 = K2([att(dsg("en", "DAVID", "i_d")), prop(dsg("en", "DAVID", "i_e")), att(exh("en", "DAVID"))])
    a = Q.analyser(G_D, k7, Q_D, "en", "en")
    assert a["erreur"] == "k_invalide" and a["temoin"] == "inv_x1(en, 'DAVID', i_e)" and "statut" not in a
    k8 = K2([att(ali("i_a", "i_b")), att(dst("i_a", "i_b", "s"))])
    a = Q.analyser(G_D, k8, Q_D, "en", "en")
    assert a["erreur"] == "k_invalide" and a["temoin"] == "inv_k5(i_a, i_b)"
    # l'ordre des deux préconditions (§ 6) : un K qui viole les deux lève l'erreur d'INV-K5
    k78 = K2([att(dsg("en", "DAVID", "i_d")), prop(dsg("en", "DAVID", "i_e")), att(exh("en", "DAVID")),
              att(ali("i_a", "i_b")), att(dst("i_a", "i_b", "s"))])
    assert Q.analyser(G_D, k78, Q_D, "en", "en")["temoin"] == "inv_k5(i_a, i_b)"


def test_ch_02_03_homonymes_sans_cloture_designation_supposee():
    """CH-01 : `PARIS` clos sur deux individus, chacun avec sa chaîne : `etablie` (R1). CH-02 : sans clôture : `designation_supposee`.
    CH-03 : « Paris » et « Pâris » ont la même `cle_de_nom` : la clé commune n'identifie pas les individus."""
    g = G(ent("e1"), nom("n1", "e1", "paris"))
    q = ("nom", "x", ["PARIS"])
    deux = [att(dsg("en", "PARIS", "i_ville")), att(dsg("en", "PARIS", "i_berger"))]
    assert statut(K2(deux + [att(exh("en", "PARIS"))]), g, q) == "etablie"
    v = vue(K2(deux), g, q)
    assert v.statut == "etablie_sous_hypotheses"
    assert hyps_du_premier(v) == (("hyp", "designation", ("designation_supposee", "n1", "PARIS", L(["PARIS"]))),)
    cles = {"Pâris": "PARIS"}
    g3 = G(ent("e1"), nom("n1", "e1", "Pâris"))
    v3 = vue(K2(deux, cles=cles), g3, q)
    assert v3.statut == "etablie_sous_hypotheses" and contenus(v3) == ["designation_supposee"]


def test_ci_02_par_la_cle_exclu_si_la_designation_de_la_requete_est_close():
    """CI-02 (§ 6 : « par la clé » exclu dès qu'une des deux désignations est certainement exhaustive) : fr : e1 « paris », en : PARIS ;
    sans aucune clôture : `etablie_sous_hypotheses` par la clé ; Dom(en, PARIS) clos sur un autre individu : `inconnue`."""
    g = G(ent("e1"), nom("n1", "e1", "paris"))
    q = ("nom", "x", ["PARIS"])
    ouvert = K2([att(dsg("fr", "PARIS", "i_ville")), att(dsg("en", "PARIS", "i_berger"))])
    assert statut(ouvert, g, q, "fr", "en") == "etablie_sous_hypotheses"
    clos = K2([att(dsg("fr", "PARIS", "i_ville")), att(dsg("en", "PARIS", "i_berger")), att(exh("en", "PARIS"))])
    assert statut(clos, g, q, "fr", "en") == "inconnue"


# ---------------------------------------------------------------------------------------------------------
# F-2, F-3 : B5, INC-6, INC-6^arête (MO1, MO2)
# ---------------------------------------------------------------------------------------------------------

G_DG = G(ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "goliath"))
Q_DG = ("et", [("nom", "x", ["DAVID"]), ("nom", "x", ["GOLIATH"])])
CLOS_DG = [att(dsg("en", "DAVID", "i_x")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_y")), att(exh("en", "GOLIATH")),
           att(dst("i_x", "i_y", "src"))]


@pytest.mark.parametrize("marque", [prop, cont], ids=["cf_01_proposee", "cf_02_contestee"])
def test_cf_01_02_b5_un_alias_refute_ne_relie_rien(marque):
    """CF-01, CF-02 (B5, NOYAU_0_4.md « Tranche 2 après la revue sémantique ») : David et Goliath sur une entité, `distincts` attesté entre
    leurs individus ; l'alias seulement proposé ou contesté ne les relie pas pour INC-5 : `non_certifiee`, comme sans l'alias (tue MO1)."""
    assert statut(K2(CLOS_DG), G_DG, Q_DG) == "non_certifiee"
    assert statut(K2(CLOS_DG + [marque(ali("i_x", "i_y"))]), G_DG, Q_DG) == "non_certifiee"


def test_cf_01_b5_est_un_interrupteur_de_diagnostic():
    """B5 désactivé (`Ctx2.B5 = False`, INC-5 d'avant B5) : l'alias réfuté relie à nouveau les deux candidats : la combinaison nulle est
    acceptée. Le test garde l'interrupteur éprouvé, sans le laisser éteint."""
    k = K2(CLOS_DG + [prop(ali("i_x", "i_y"))])
    assert Q.Ctx2.B5 is True
    try:
        Q.Ctx2.B5 = False
        assert statut(k, G_DG, Q_DG) == "etablie"
    finally:
        Q.Ctx2.B5 = True
    assert statut(k, G_DG, Q_DG) == "non_certifiee"


def test_cf_03_limite_declaree_de_b5_alias_refute_sur_un_chemin():
    """CF-03 = F2-L1 (limite ratifiée par F-0) : `alias(i_x, i_i)`, `alias(i_j, i_y)` proposés, `distincts(i_i, i_j)` attesté, et l'arête réfutée
    `alias(i_i, i_j)` : avec elle, `etablie` (le chemin relie i_x et i_y, dont les classes d'alias certains ne sont pas séparées) ; sans
    elle, `non_certifiee`. Un fait que K réfute rend inconditionnel ce que son absence rendait non certifiable."""
    chemin = [prop(ali("i_x", "i_i")), prop(ali("i_j", "i_y")), att(dst("i_i", "i_j", "src"))]
    sans = K2(CLOS_DG[:-1] + chemin)
    avec = K2(CLOS_DG[:-1] + chemin + [prop(ali("i_i", "i_j"))])
    assert statut(sans, G_DG, Q_DG) == "non_certifiee"
    assert statut(avec, G_DG, Q_DG) == "etablie"
    assert avec.aretes_refutees() == frozenset({frozenset({"i_i", "i_j"})})
    assert statut(avec.sans_aretes_refutees(), G_DG, Q_DG) == "non_certifiee"          # K⁻ : la limite de B5 disparaît


def test_cf_04_b4_alias_propose_que_k_refute():
    """CF-04 (B4) : ABEL et CAÏN clos, `alias` proposé entre eux, `distincts` attesté : la seule preuve (par l'alias) promeut un alias qui
    viole INV-K5 : `non_certifiee`."""
    k = K2([att(dsg("en", "ABEL", "i_a")), att(exh("en", "ABEL")), att(dsg("en", "CAIN", "i_c")), att(exh("en", "CAIN")),
            att(dst("i_a", "i_c")), prop(ali("i_a", "i_c"))])
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    assert statut(k, g, ("nom", "x", ["CAIN"])) == "non_certifiee"


G_AA = G(ent("e1"), nom("n1", "e1", "amnon"), ent("e2"), nom("n2", "e2", "absalom"), ("distinct", "e1", "e2"))
Q_AA = ("et", [("nom", "x", ["AMNON"]), ("nom", "y", ["ABSALOM"]), ("distincts", "x", "y")])
AMNON = [att(dsg("en", "AMNON", "i_a")), att(exh("en", "AMNON")), att(dsg("en", "ABSALOM", "i_b")), att(exh("en", "ABSALOM"))]


def test_cf3_01_amnon_inc6_perd_une_certification_par_exces_de_prudence():
    """CF3-01 = F3-P2 (SPEC § 2.3) : `AMNON` et `ABSALOM` clos, `distincts(i_a, i_b)` attesté, `alias(i_a, i_b)` proposé ; deux entités
    distinguées. `complet` : `non_certifiee` (INC-6 lit l'alias proposé) ; sans INC-6 : `etablie` ; INC-6^arête : `etablie` ;
    `attestees_seules` : `etablie` (l'alias est invisible) ; K⁻ : `etablie` (tue MO2 : INC-6 aux alias certains seulement)."""
    k = K2(AMNON + [att(dst("i_a", "i_b")), prop(ali("i_a", "i_b"))])
    assert statut(k, G_AA, Q_AA) == "non_certifiee"
    assert statut(k, G_AA, Q_AA, inc=(1, 2, 3, 4, 5)) == "etablie"
    assert statut(k, G_AA, Q_AA, inc6="arete") == "etablie"
    assert statut(K2(AMNON + [att(dst("i_a", "i_b")), prop(ali("i_a", "i_b"))], "attestees_seules"), G_AA, Q_AA) == "etablie"
    assert statut(k.sans_aretes_refutees(), G_AA, Q_AA) == "etablie"
    a = Q.analyser(G_AA, k, Q_AA, "en", "en")
    assert (a["statut"], a["statut_sans_inc6"], a["statut_inc6_arete"], a["k_moins"]["statut"]) == \
        ("non_certifiee", "etablie", "etablie", "etablie")
    assert a["aretes_refutees"] == [["i_a", "i_b"]]


def test_cf3_01_l_alias_certain_est_lu_par_inc6_aux_deux_lectures():
    """Un alias CERTAIN entre i_a et i_b violerait INV-K5 avec le `distincts` : K invalide. Sans `distincts`, l'alias certain relie les
    deux classes : INC-6 les trouve confondues (une seule composante) : `non_certifiee` sous le contrat comme sous INC-6^arête."""
    k = K2(AMNON + [att(ali("i_a", "i_b"))])
    assert statut(k, G_AA, Q_AA) == "non_certifiee"
    assert statut(k, G_AA, Q_AA, inc6="arete") == "non_certifiee"


def test_cf3_02_saul_alias_refute_accroche_a_la_composante():
    """CF3-02 : `SAUL` clos sur i_s, `distincts(i_s, i_x)` attesté, `alias(i_s, i_x)` proposé ; deux entités nommées « saul » et distinguées.
    Le contrat rend `non_certifiee` (K dit qu'un seul individu s'appelle Saul) ; INC-6^arête aussi : l'arête réfutée ne coupe pas
    la composante qui porte les deux appuis."""
    k = K2([att(dsg("en", "SAUL", "i_s")), att(exh("en", "SAUL")), att(dst("i_s", "i_x")), prop(ali("i_s", "i_x"))])
    g = G(ent("e1"), nom("n1", "e1", "saul"), ent("e2"), nom("n2", "e2", "saul"), ("distinct", "e1", "e2"))
    q = ("et", [("nom", "x", ["SAUL"]), ("nom", "y", ["SAUL"]), ("distincts", "x", "y")])
    assert statut(k, g, q) == "non_certifiee"
    assert statut(k, g, q, inc6="arete") == "non_certifiee"
    assert statut(k, g, q, inc=(1, 2, 3, 4, 5)) == "etablie"


def test_cf3_03_amnon_sans_distincts_complet_plus_prudent_que_attestees_seules():
    """CF3-03 (contre-modèle de (b2), Q-A2) : AMNON sans `distincts`, texte sans négation : `complet` : `non_certifiee` (INC-6 lit l'alias proposé) ;
    `attestees_seules` : `etablie`. Les attendus de chaque mode sont écrits séparément ; (b2) n'est pas affirmée en tranche 2."""
    faits = AMNON + [prop(ali("i_a", "i_b"))]
    assert statut(K2(faits), G_AA, Q_AA) == "non_certifiee"
    assert statut(K2(faits, "attestees_seules"), G_AA, Q_AA) == "etablie"
    assert Q.analyser(G_AA, K2(faits), Q_AA, "en", "en")["aretes_refutees"] == []            # pas de distincts : aucune arête réfutée
    assert statut(K2(faits), G_AA, Q_AA, inc6="arete") == "non_certifiee"                    # sans arête réfutée, INC-6^arête = INC-6


def test_cf3_04_t2_28_deux_saul_distingues_non_certifiee_sous_toutes_les_variantes():
    k = K2([att(dsg("en", "SAUL", "i_s")), att(exh("en", "SAUL"))])
    g = G(ent("e1"), nom("n1", "e1", "saul"), ent("e2"), nom("n2", "e2", "saul"), ("distinct", "e1", "e2"))
    q = ("et", [("nom", "x", ["SAUL"]), ("nom", "y", ["SAUL"]), ("distincts", "x", "y")])
    for kw in ({}, {"inc6": "arete"}, {"choix": "deux_phases"}, {"choix": "min"}):
        assert statut(k, g, q, **kw) == "non_certifiee", kw


def test_aretes_refutees_et_composantes_inc6_arete():
    """§ 2.0 : une arête non certaine est réfutée si les classes d'alias certains de ses extrémités sont séparées par un `distincts` certain ;
    les alias certains ne le sont jamais ; § 2.3 : INC-6^arête lit les composantes du graphe privé de ces arêtes."""
    k = K2([att(ali("i_1", "i_2")), prop(ali("i_2", "i_3")), prop(ali("i_3", "i_4")), cont(ali("i_1", "i_4")),
            att(dst("i_2", "i_4"))])
    # (i_1, i_4) : les classes d'alias certains {i_1, i_2} et {i_4} sont séparées par distincts(i_2, i_4) : réfutée ; (i_2, i_3) et (i_3, i_4) non
    assert k.aretes_refutees() == frozenset({frozenset({"i_1", "i_4"})})
    assert k.comp_alias("i_1", False) == frozenset({"i_1", "i_2", "i_3", "i_4"})
    assert k.comp_alias_arete("i_1") == frozenset({"i_1", "i_2", "i_3", "i_4"})   # le chemin i_2 - i_3 - i_4 relie encore (limite déclarée)
    # AMNON : l'arête réfutée est la seule qui relie : INC-6^arête sépare
    ka = K2(AMNON + [att(dst("i_a", "i_b")), prop(ali("i_a", "i_b"))])
    assert ka.comp_alias("i_a", False) == frozenset({"i_a", "i_b"}) and ka.comp_alias_arete("i_a") == frozenset({"i_a"})
    k2 = k.sans_aretes_refutees()
    assert ("alias", "i_1", "i_4") not in k2.fond and ("alias", "i_2", "i_3") in k2.fond and k2.mode == k.mode
    assert k2.aretes_refutees() == frozenset()
    # un alias certain n'est jamais réfuté
    assert K2([att(ali("i_1", "i_2"))]).aretes_refutees() == frozenset()


def test_interrupteurs_inconnus_erreur_nommee_jamais_un_repli():
    """§ 4.1 : « un cas hors du contrat lève une erreur nommée »."""
    with pytest.raises(Q.HorsContrat):
        vue(K2(DAVID), G_D, Q_D, inc6="couple")
    with pytest.raises(Q.HorsContrat):
        vue(K2(DAVID), G_D, Q_D, choix="critere_b")
    with pytest.raises(Q.HorsContrat):
        Q.vue(G_D, K2(DAVID), Q_D, "en", "en", tranche=1, inc6="arete")      # INC-6 est de la tranche 2
    with pytest.raises(Q.HorsContrat):
        Q.Ctx(G_D, K2(DAVID), "en", "en", choix="x")
    with pytest.raises(Q.HorsContrat):
        Q.Ctx2(G_D, K2(DAVID), "en", "en", inc6="x")


def test_le_comportement_par_defaut_ne_change_pas():
    """Q-A5 : INC-6^arête et le critère A sont des modes de diagnostic distincts ; `vue` sans option rend ce qu'elle rendait."""
    k = K2(AMNON + [att(dst("i_a", "i_b")), prop(ali("i_a", "i_b"))])
    v0 = vue(k, G_AA, Q_AA)
    v1 = vue(k, G_AA, Q_AA, inc6="quelconques", choix="premier")
    assert v0 == v1 and v0.statut == "non_certifiee"


# ---------------------------------------------------------------------------------------------------------
# F-26 : recherche exhaustive, critère A simulé (MO5)
# ---------------------------------------------------------------------------------------------------------
#
# Le motif de l'incomplétude (POLITIQUE_PREFERENCE.md, § 6.1 bis) : deux atomes `nom` d'une même classe, couplés par INC-5 étendue, chacun avec
# des candidats nuls, et un candidat avec hypothèse qui échappe au conflit. Cas construit à la main (e1 a deux noms, n1 « bbb » de clé B et n2
# « ccc » de clé C ; requête `nom(x, [D])` et `nom(x, [A])`, langues en/en) :
#   Dom(B) = {c, d} clos ; Dom(C) = {b} clos ; Dom(D) = {b, c, d} ; Dom(A) = {b, d} ; aucun alias.
#   atome 1 [D] : par n1 (R1 clos, Cibles ⊇ Dom(B)) nul, candidats {c, d} ; par n2 nul, candidats {b}.
#   atome 2 [A] : par n2 nul, candidats {b} ; par n1 : c n'a pas de chaîne vers Dom(A), R2 : `designation_supposee(n1, B, [A])`, candidats {d}.
#   Ordre : l'atome 1 d'abord, ses candidats nuls par identifiant d'occurrence (n1 puis n2) ; l'atome 2 : le nul (n2) puis le conditionnel (n1).
#   (n1, n2) : {c, d} contre {b} : aucun couple relié, INC-5 viole. (n1, n1) : {c, d} contre {d} : relié ; valide, avec une hypothèse : c'est la
#   PREMIÈRE combinaison valide. (n2, n2) : {b} contre {b} : valide et NULLE. Le parcours rend donc `etablie_sous_hypotheses` alors qu'il existe
#   une combinaison sans hypothèse (incomplétude) ; le critère A rend `etablie`. L'échange des identifiants n1 et n2 met la combinaison nulle en
#   premier : `etablie` (contrôle de renommage).

def k_incompletude():
    return K2([att(dsg("en", "B", "i_c")), att(dsg("en", "B", "i_d")), att(exh("en", "B")),
               att(dsg("en", "C", "i_b")), att(exh("en", "C")),
               att(dsg("en", "D", "i_b")), att(dsg("en", "D", "i_c")), att(dsg("en", "D", "i_d")),
               att(dsg("en", "A", "i_b")), att(dsg("en", "A", "i_d"))])


Q_INC = ("et", [("nom", "x", ["D"]), ("nom", "x", ["A"])])


def g_incompletude(echange=False):
    a, b = ("n2", "n1") if echange else ("n1", "n2")
    return G(ent("e1"), nom(a, "e1", "b"), nom(b, "e1", "c"))


def test_f26_p4_controle_positif_une_incompletude():
    """CF26-01 : le parcours rend `etablie_sous_hypotheses`, la recherche exhaustive trouve une combinaison nulle : 1 incomplétude ; le critère A
    simulé rend `etablie` (tue MO5 : une recherche qui s'arrête à la première combinaison valide ne la trouve pas)."""
    k, g = k_incompletude(), g_incompletude()
    v = vue(k, g, Q_INC)
    assert v.statut == "etablie_sous_hypotheses"
    assert contenus(v) == ["designation_supposee"]
    ctx = v.ctx
    (sel, sg, hyps), = v.certifiables
    atomes = [x for _, x in sel]
    assert ctx.existe_combinaison_nulle(atomes, [], dict(sg)) is True
    toutes = ctx.toutes_les_combinaisons(atomes, [], dict(sg))
    assert toutes[0][0] == hyps and len(hyps) == 1                            # la première combinaison valide est conditionnelle,
    assert any(not h for h, _ in toutes[1:])                                  # et une combinaison nulle vient après
    a = Q.analyser(g, k, Q_INC, "en", "en")
    assert a["incompletudes"] == 1 and a["certifications"][0]["incomplete"] is True
    assert a["certifications"][0]["combinaison_nulle_existe"] is True
    assert a["statut"] == "etablie_sous_hypotheses" and a["statut_critere_a"] == "etablie"


def test_f26_p4_choix_deux_phases_rend_la_premiere_combinaison_nulle():
    k, g = k_incompletude(), g_incompletude()
    v = vue(k, g, Q_INC, choix="deux_phases")
    assert v.statut == "etablie" and v.certifiables[0][2] == ()
    # `min` (la moins chargée) et `deux_phases` s'accordent ici ; `premier` est le contrat
    assert vue(k, g, Q_INC, choix="min").statut == "etablie"
    assert vue(k, g, Q_INC).statut == "etablie_sous_hypotheses"


def test_f26_p4_renommage_des_occurrences():
    """CF26-03 (`ce_renommage`) : l'échange des identifiants n1 et n2 fait passer le statut de `etablie_sous_hypotheses` à `etablie` ;
    l'existence d'une certification ne change pas (proposition 1)."""
    k = k_incompletude()
    v1, v2 = vue(k, g_incompletude(), Q_INC), vue(k, g_incompletude(echange=True), Q_INC)
    assert (v1.statut, v2.statut) == ("etablie_sous_hypotheses", "etablie")
    assert [s for _, s, _ in v1.certifiables] == [s for _, s, _ in v2.certifiables]
    a2 = Q.analyser(g_incompletude(echange=True), k, Q_INC, "en", "en")
    assert a2["incompletudes"] == 0 and a2["statut_critere_a"] == "etablie"


def test_f26_p4_controle_negatif_deux_noms_vers_le_meme_individu():
    """CF26-02 : les deux noms désignent le même individu : `etablie`, 0 incomplétude."""
    k = K2([att(dsg("en", "B", "i_c")), att(exh("en", "B")), att(dsg("en", "C", "i_c")), att(exh("en", "C")),
            att(dsg("en", "D", "i_c")), att(dsg("en", "A", "i_c"))])
    a = Q.analyser(g_incompletude(), k, Q_INC, "en", "en")
    assert a["statut"] == "etablie" and a["incompletudes"] == 0 and a["statut_critere_a"] == "etablie"


def test_f26_p1_sans_cloture_aucune_incompletude():
    """CF26-04 / F26-P1 : le cas d'incomplétude sans aucune clôture : `etablie_sous_hypotheses`, 0 incomplétude (aucun candidat nul d'atome `nom`)."""
    k = K2([att(dsg("en", "B", "i_c")), att(dsg("en", "B", "i_d")), att(dsg("en", "C", "i_b")),
            att(dsg("en", "D", "i_b")), att(dsg("en", "D", "i_c")), att(dsg("en", "D", "i_d")),
            att(dsg("en", "A", "i_b")), att(dsg("en", "A", "i_d"))])
    a = Q.analyser(g_incompletude(), k, Q_INC, "en", "en")
    assert a["statut"] == "etablie_sous_hypotheses" and a["incompletudes"] == 0 and a["statut_critere_a"] == "etablie_sous_hypotheses"


def test_f26_cloture_postulee_la_combinaison_nulle_cite_les_postulats():
    """CF26-05 : le cas d'incomplétude avec des clôtures postulées au lieu d'attestées : même statut ; les postulats de la preuve rendue sont
    ceux des clôtures de ses appuis (n1 par B, ou les deux), et la combinaison nulle cite ceux de B ou C selon son parcours (AFF-2)."""
    faits = [att(dsg("en", "B", "i_c")), att(dsg("en", "B", "i_d")), post("p_B", exh("en", "B")),
             att(dsg("en", "C", "i_b")), post("p_C", exh("en", "C")),
             att(dsg("en", "D", "i_b")), att(dsg("en", "D", "i_c")), att(dsg("en", "D", "i_d")),
             att(dsg("en", "A", "i_b")), att(dsg("en", "A", "i_d"))]
    k, g = K2(faits), g_incompletude()
    a = Q.analyser(g, k, Q_INC, "en", "en")
    assert a["statut"] == "etablie_sous_hypotheses" and a["incompletudes"] == 1 and a["statut_critere_a"] == "etablie"
    # la preuve rendue par le parcours cite l'exhaustivité de B (appui par n1, R1 clos pour l'atome 1) ; l'appui par n1 de l'atome 2 est R2 :
    # il n'emploie pas la clôture (L-A3-2)
    assert a["postulats"] == ["p_B"]
    # le critère A : la combinaison nulle (n2, n2) n'emploie que la clôture de C
    ctx = Q.Ctx2(g, k, "en", "en", (1, 2, 3, 4, 5, 6), "deux_phases")
    sols, details = Q.solutions_certifiables(ctx, Q_INC)
    (sel, sg, hyps), combi = sols[0], details[0]
    assert hyps == () and Q.postulats_de_solution(ctx, sel, dict(sg), combi) == frozenset({"p_C"})


def _petit_cas(rng, p_cloture, nb_noms=(2, 3, 4), nb_atomes=2):
    """Un cas de la couche I tiré à graine fixe : 4 clés, 4 individus, désignations, clôtures (probabilité `p_cloture`), alias attestés ; une
    entité de 2 à 4 noms ; une requête de `nb_atomes` atomes `nom`."""
    cles, inds = ["A", "B", "C", "D"], ["a", "b", "c", "d"]
    faits = []
    for ky in cles:
        faits += [att(dsg("en", ky, "i_" + i)) for i in inds if rng.random() < 0.3]
        if rng.random() < p_cloture:
            faits.append(att(exh("en", ky)))
    faits += [att(ali("i_" + a, "i_" + b)) for a, b in itertools.combinations(inds, 2) if rng.random() < 0.2]
    noms = cles[:rng.choice(nb_noms)]
    g = G(ent("e1"), *[nom(f"n{j + 1}", "e1", n.lower()) for j, n in enumerate(noms)])
    q = ("et", [("nom", "x", [rng.choice(cles)]) for _ in range(nb_atomes)])
    return K2(faits), g, q


def _cas_motif(rng, cloture=True, nb_atomes=2):
    """Le motif de l'incomplétude (voir `k_incompletude`), tiré avec des perturbations : les quatre clés permutées, les identifiants d'occurrence
    échangés (une fois sur deux), les atomes de la requête permutés (une fois sur quatre), un nom de plus, des désignations, des clôtures et des
    alias en plus. `cloture=False` : aucune clôture ; `nb_atomes=1` : le premier atome seul. Le générateur est écrit pour atteindre le motif (le
    mécanisme visé doit se produire dans au moins 5 % des cas, § 3.1 de la spécification), jamais d'après une sortie."""
    kb, kc, kd, ka = rng.sample(["A", "B", "C", "D"], 4)
    faits = [att(dsg("en", kb, "i_c")), att(dsg("en", kb, "i_d")), att(dsg("en", kc, "i_b")),
             att(dsg("en", kd, "i_b")), att(dsg("en", kd, "i_c")), att(dsg("en", kd, "i_d")),
             att(dsg("en", ka, "i_b")), att(dsg("en", ka, "i_d"))]
    if cloture:
        faits += [att(exh("en", kb)), att(exh("en", kc))]
    for ky in (kb, kc, kd, ka):
        if rng.random() < 0.12:
            faits.append(att(dsg("en", ky, "i_" + rng.choice("abcdef"))))
        if cloture and rng.random() < 0.08:
            faits.append(att(exh("en", ky)))
    if rng.random() < 0.15:
        faits.append(att(ali("i_" + rng.choice("abcd"), "i_" + rng.choice("efg"))))
    noms = [(kb, "n1"), (kc, "n2")]
    if rng.random() < 0.5:
        noms = [(kb, "n2"), (kc, "n1")]
    if rng.random() < 0.2:
        noms.append((rng.choice([kd, ka]), "n3"))
    g = G(ent("e1"), *[nom(a, "e1", n.lower()) for n, a in noms])
    atomes = [("nom", "x", [kd]), ("nom", "x", [ka])]
    if rng.random() < 0.25:
        atomes.reverse()
    return K2(faits), g, ("et", atomes[:nb_atomes])


def test_f26_p1_p2_proprietes_sur_des_cas_tires():
    """F26-P1 : si aucune clé du texte n'a de clôture certaine, aucune incomplétude (sur des cas du motif sans clôture et sur des cas tirés au
    hasard). F26-P2 : une incomplétude demande au moins deux atomes `nom` : avec un seul atome, 0. Graine fixe ; la propriété est le théorème
    du § 2.4 de la spécification."""
    n_cas = 0
    for i in range(400):
        for cas in (_cas_motif(random.Random(f"f26p1m:{i}"), cloture=False), _petit_cas(random.Random(f"f26p1:{i}"), 0.0)):
            k, g, q = cas
            if k.valider_individus():
                continue
            n_cas += 1
            assert Q.analyser(g, k, q, "en", "en")["incompletudes"] == 0, (i, "F26-P1")
        k, g, q = _cas_motif(random.Random(f"f26p2m:{i}"), nb_atomes=1)
        assert Q.analyser(g, k, q, "en", "en")["incompletudes"] == 0, (i, "F26-P2")
        k, g, q = _petit_cas(random.Random(f"f26p2:{i}"), 0.7, nb_atomes=1)
        if not k.valider_individus():
            assert Q.analyser(g, k, q, "en", "en")["incompletudes"] == 0, (i, "F26-P2")
    assert n_cas > 700


def test_f26_couverture_du_generateur_du_motif():
    """Le générateur du motif atteint l'incomplétude dans au moins 5 % des cas (§ 3.1 : seuil de couverture), et la recherche exhaustive et le
    critère A simulé s'accordent : une incomplétude du parcours est exactement un cas où le critère A change la certification."""
    n = inc = 0
    for i in range(400):
        k, g, q = _cas_motif(random.Random(f"motif:{i}"))
        if k.valider_individus():
            continue
        v, vb = vue(k, g, q), vue(k, g, q, choix="deux_phases")
        n_inc = Q.analyser(g, k, q, "en", "en")["incompletudes"]
        n += 1
        inc += n_inc > 0
        # une incomplétude (recherche exhaustive) <=> la solution du critère A est sans hypothèse alors que celle du parcours en a
        par_sigma = {sg: h for _, sg, h in v.certifiables}
        par_sigma_b = {sg: h for _, sg, h in vb.certifiables}
        changees = sum(1 for sg in par_sigma if par_sigma[sg] and not par_sigma_b[sg])
        assert changees == n_inc, i
    assert n > 350 and inc >= 0.05 * n, (n, inc)


def test_proposition_1_l_existence_ne_depend_pas_du_choix_et_deux_phases_n_est_jamais_plus_faible():
    """POLITIQUE_PREFERENCE.md, proposition 1 : les certifications (sélection, σ) sont les mêmes sous `premier`, `min` et `deux_phases` ; le
    statut du critère A n'est jamais plus faible que celui du parcours (il choisit la première combinaison nulle s'il en existe)."""
    rang = {"non_certifiee": 0, "etablie_sous_hypotheses": 1, "etablie": 2}
    n = n_inc = 0
    for i in range(300):
        for k, g, q in (_cas_motif(random.Random(f"prop1m:{i}")), _petit_cas(random.Random(f"prop1:{i}"), 0.7)):
            if k.valider_individus():
                continue
            v = vue(k, g, q)
            vb = vue(k, g, q, choix="deux_phases")
            vm = vue(k, g, q, choix="min")
            cle = lambda x: sorted((str(s), tuple(sorted(sg))) for s, sg, _ in x.certifiables)   # noqa: E731
            assert cle(v) == cle(vb) == cle(vm), i
            if v.statut in rang:
                assert rang[vb.statut] >= rang[v.statut], i
            n += 1
            n_inc += vb.statut != v.statut
    assert n > 500 and n_inc >= 0.03 * n, (n, n_inc)


# ---------------------------------------------------------------------------------------------------------
# AFF-1 : les postulats employés par une preuve (MO4)
# ---------------------------------------------------------------------------------------------------------

G_ROI = G(ent("e1"), nom("n1", "e1", "david"), nom("n3", "e1", "roi"), ent("e2"), nom("n2", "e2", "goliath"))
Q_DIST = ("et", [("type", "x", "homme"), ("type", "y", "homme"), ("distincts", "x", "y")])


def k_roi(post_distincts=False, cloture_roi=True):
    """CP-01 : DAVID et ROI désignent, sur une même entité, deux individus alias certains (le plus petit candidat est i_d) ; GOLIATH, sur
    une autre ; la clôture de ROI est postulée (`p_roi`), celle des autres attestée ; un seul fait `distincts` fonde la distinction (entre
    la classe d'alias certains {i_d, i_r} et i_g), attesté, ou postulé (`p_dist`) : un seul témoin par couple, la lecture L-A3-1 n'a pas à choisir."""
    d1 = post("p_dist", dst("i_r", "i_g", "bible")) if post_distincts else att(dst("i_r", "i_g", "bible"))
    return K2([att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")),
               att(dsg("en", "ROI", "i_r")), (post("p_roi", exh("en", "ROI")) if cloture_roi else att(exh("en", "ROI"))),
               att(ali("i_d", "i_r")),
               att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")), d1])


def test_cp_01_la_cloture_postulee_d_un_nom_hors_du_plus_petit_candidat_est_listee():
    """CP-01 (B1, NOYAU_0_4.md : « contre-exemple : DAVID et ROI sur une même entité, clôture de ROI postulée ») : la distinction `distincts(x, y)` est
    documentaire ; ROI ne désigne pas le plus petit candidat (i_d) ; son postulat doit figurer parmi ceux de la preuve (tue MO4)."""
    a = Q.analyser(G_ROI, k_roi(), Q_DIST, "en", "en")
    assert a["statut"] == "etablie" and a["postulats"] == ["p_roi"]
    assert a["certifications"][0]["postulats"] == ["p_roi"]
    # témoin : même K, la clôture de ROI attestée : même statut, aucun postulat
    b = Q.analyser(G_ROI, k_roi(cloture_roi=False), Q_DIST, "en", "en")
    assert b["statut"] == "etablie" and b["postulats"] == []


def test_aff_1_les_faits_distincts_et_alias_postules_d_une_contrainte_documentaire():
    """AFF-1 : « clôtures, `designe`, alias et `distincts` certains d'une contrainte `documentaire` » : un `distincts` postulé employé par la
    distinction entre dans les postulats."""
    a = Q.analyser(G_ROI, k_roi(post_distincts=True), Q_DIST, "en", "en")
    assert a["statut"] == "etablie" and a["postulats"] == ["p_dist", "p_roi"]
    k = K2([att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")), post("p_alias", ali("i_d", "i_r")),
            att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")), att(dst("i_r", "i_g", "bible"))])
    g = G(ent("e1"), nom("n1", "e1", "david"), ent("e2"), nom("n2", "e2", "goliath"))
    a = Q.analyser(g, k, Q_DIST, "en", "en")
    assert a["statut"] == "etablie" and a["postulats"] == ["p_alias"]      # le chemin d'alias certains de i_d au `distincts` est employé


def test_aff_1_une_distinction_etablie_par_le_texte_n_emploie_aucun_fait_de_k():
    """L-A3-4 : si le texte établit la distinction (`distinct(e1, e2)`), la justification de la contrainte est `etablie` (§ 6 : « établie,
    documentaire certaine, sinon distinction_supposee ») : aucun postulat de K."""
    g = G(ent("e1"), nom("n1", "e1", "david"), nom("n3", "e1", "roi"), ent("e2"), nom("n2", "e2", "goliath"), ("distinct", "e1", "e2"))
    a = Q.analyser(g, k_roi(), Q_DIST, "en", "en")
    assert a["statut"] == "etablie" and a["postulats"] == []


def test_aff_1_les_postulats_du_resultat_sont_ceux_des_preuves_rendues():
    """`etablie` : les preuves sans hypothèse seulement ; un résultat sans preuve (`non_certifiee`, `inconnue`) : aucun postulat."""
    k = K2(DAVID + [post("p_clot_david", exh("en", "DAVID"))])
    g = G(ent("e1"), nom("n1", "e1", "david"))
    assert Q.analyser(g, k, ("nom", "x", ["GOLIATH"]), "en", "en")["postulats"] == []         # inconnue
    assert Q.analyser(g, k, ("nom", "x", ["GOLIATH"]), "en", "en")["statut"] == "inconnue"


def test_cp_02_refutation_fondee_sur_des_clotures_postulees_g5():
    """CP-02 / G-5 : CF-05 sans l'alias, clôtures postulées : `ecartee` ; la réfutation est `documentaire(bible)` comme avec des clôtures
    attestées. O1 calcule, pour mesurer AFF-3, les postulats que cette réfutation emploie ; la sortie du noyau ne les porte pas (Q-A3)."""
    g = G(ent("e1"), nom("n1", "e1", "david"), ent("e2"), nom("n2", "e2", "goliath"))
    q = ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), ("meme", "x", "y")])
    dist = att(dst("i_d", "i_g", "bible"))
    attes = K2([att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")), dist])
    postu = K2([att(dsg("en", "DAVID", "i_d")), post("p_d", exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_g")),
                post("p_g", exh("en", "GOLIATH")), dist])
    a, b = Q.analyser(g, attes, q, "en", "en"), Q.analyser(g, postu, q, "en", "en")
    assert a["statut"] == b["statut"] == "ecartee"
    assert a["refutations"][0]["raisons"] == [{"nature": "documentaire", "source": "bible", "postulats": []}]
    assert b["refutations"][0]["raisons"] == [{"nature": "documentaire", "source": "bible", "postulats": ["p_d", "p_g"]}]
    assert b["refutations"][0]["postulats"] == ["p_d", "p_g"] and a["refutations"][0]["postulats"] == []
    assert b["postulats"] == []                                    # aucune preuve : B1 ne couvre que les preuves (G-5)


def test_cf_05_06_un_alias_refute_fait_perdre_un_appui_negatif_hors_inc6():
    """CF-05, CF-06 (D26 et distinction supposée lisent l'alias réfuté) : sans l'alias : `ecartee` (documentaire) et `etablie` ;
    avec : `non_certifiee` et `inconnue` ; K⁻ rend les statuts sans l'alias."""
    g = G(ent("e1"), nom("n1", "e1", "david"), ent("e2"), nom("n2", "e2", "goliath"))
    base = [att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")),
            att(dst("i_d", "i_g", "bible"))]
    q5 = ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), ("meme", "x", "y")])
    q6 = ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), ("distincts", "x", "y")])
    sans, avec = K2(base), K2(base + [prop(ali("i_d", "i_g"))])
    assert (statut(sans, g, q5), statut(sans, g, q6)) == ("ecartee", "etablie")
    assert (statut(avec, g, q5), statut(avec, g, q6)) == ("non_certifiee", "inconnue")
    assert Q.analyser(g, avec, q5, "en", "en")["k_moins"]["statut"] == "ecartee"
    assert Q.analyser(g, avec, q6, "en", "en")["k_moins"]["statut"] == "etablie"


# ---------------------------------------------------------------------------------------------------------
# F3-P1 : l'inclusion des certifications ; couverture du générateur
# ---------------------------------------------------------------------------------------------------------

def _cas_f3(rng):
    """Famille F8/F3 tirée : trois clés, cinq individus, alias certains / proposés / contestés, `distincts` attestés (INV-K5 respecté par
    rejet), deux entités nommées, requêtes à `distincts`, `meme` ou deux noms. Une fois sur deux, le motif AMNON est planté (une arête
    d'alias non certaine entre deux individus certainement distincts, que deux noms désignent) puis perturbé : sans cela, INC-6^arête diffère
    d'INC-6 dans moins de 5 % des cas (mécanisme visé trop rare, § 3.1 de la spécification)."""
    cles, inds = ["A", "B", "C"], ["a", "b", "c", "d", "e"]
    faits = []
    for ky in cles:
        faits += [att(dsg("en", ky, "i_" + i)) for i in inds if rng.random() < 0.25]
        if rng.random() < 0.8:
            faits.append(att(exh("en", ky)))
    for a, b in itertools.combinations(inds, 2):
        r = rng.random()
        if r < 0.12:
            faits.append(att(ali("i_" + a, "i_" + b)))
        elif r < 0.30:
            faits.append((prop if rng.random() < 0.7 else cont)(ali("i_" + a, "i_" + b)))
        elif r < 0.42:
            faits.append(att(dst("i_" + a, "i_" + b)))
    n1, n2 = rng.sample(cles, 2)
    if rng.random() < 0.5:
        i, j = rng.sample(inds, 2)
        faits += [att(dsg("en", n1, "i_" + i)), att(dsg("en", n2, "i_" + j)), att(exh("en", n1)), att(exh("en", n2)),
                  att(dst("i_" + i, "i_" + j)), (prop if rng.random() < 0.7 else cont)(ali("i_" + i, "i_" + j))]
        g = G(ent("e1"), nom("n1", "e1", n1.lower()), ent("e2"), nom("n2", "e2", n2.lower()), ("distinct", "e1", "e2"))
        q = ("et", [("nom", "x", [n1]), ("nom", "y", [n2]), ("distincts", "x", "y")])
        return K2(list(dict.fromkeys(faits))), g, q
    forme = rng.random()
    if forme < 0.4:
        g = G(ent("e1"), nom("n1", "e1", n1.lower()), ent("e2"), nom("n2", "e2", n2.lower()), ("distinct", "e1", "e2"))
        q = ("et", [("nom", "x", [rng.choice(cles)]), ("nom", "y", [rng.choice(cles)]), ("distincts", "x", "y")])
    elif forme < 0.7:
        g = G(ent("e1"), nom("n1", "e1", n1.lower()), ent("e2"), nom("n2", "e2", n2.lower()))
        q = ("et", [("nom", "x", [rng.choice(cles)]), ("nom", "y", [rng.choice(cles)]),
                    (rng.choice(["meme", "distincts"]), "x", "y")])
    else:
        g = G(ent("e1"), nom("n1", "e1", n1.lower()), nom("n2", "e1", n2.lower()))
        q = ("et", [("nom", "x", [rng.choice(cles)]), ("nom", "x", [rng.choice(cles)])])
    return K2(list(dict.fromkeys(faits))), g, q


def test_f3_p1_inclusion_des_certifications_et_couverture():
    """F3-P1 : les certifications sous INC-6 sont parmi celles sous INC-6^arête, elles-mêmes parmi celles sans INC-6 (`inc = (1, …, 5)`).
    Couverture publiée : le nombre de cas où INC-6 mord (statut changé par INC-6), et où INC-6^arête diffère d'INC-6 (F3-P2)."""
    n = mord = differe = 0
    for i in range(500):
        k, g, q = _cas_f3(random.Random(f"f3:{i}"))
        if k.valider_individus():
            continue
        cert = lambda **kw: {(str(s), tuple(sorted(sg))) for s, sg, _ in vue(k, g, q, **kw).certifiables}   # noqa: E731
        c6, ca, c5 = cert(), cert(inc6="arete"), cert(inc=(1, 2, 3, 4, 5))
        assert c6 <= ca <= c5, i
        n += 1
        mord += c6 != c5
        differe += c6 != ca
    assert n > 400
    assert mord >= 0.05 * n and differe >= 0.05 * n, (n, mord, differe)      # le mécanisme visé se produit (couverture du générateur)


def test_k_moins_a_les_memes_certifications_hors_limite_et_prudence_comptees():
    """F2-P2 (mesure) : K⁻ n'a plus d'alias réfuté ; sur ces cas, `analyser` rend les deux résultats ; un K sans arête réfutée est son propre K⁻."""
    n = avec_refutees = 0
    for i in range(300):
        k, g, q = _cas_f3(random.Random(f"f3:{i}"))
        if k.valider_individus():
            continue
        a = Q.analyser(g, k, q, "en", "en")
        n += 1
        if not a["aretes_refutees"]:
            assert a["k_moins"]["statut"] == a["statut"], i
        else:
            avec_refutees += 1
            assert k.sans_aretes_refutees().ind_alias == k.ind_alias - {(x, y) for (x, y) in k.ind_alias
                                                                         if frozenset((x, y)) in k.aretes_refutees()}
    assert n > 250 and avec_refutees >= 0.05 * n


# ---------------------------------------------------------------------------------------------------------
# L'export JSON : une ligne par cas
# ---------------------------------------------------------------------------------------------------------

def test_export_jsonl_une_ligne_par_cas_deterministe(tmp_path):
    cas = [Q.Cas04(G_D, K2(DAVID + [post("p_clot_david", exh("en", "DAVID"))]), Q_D, "en", "en", "complet", False, None, 2),
           Q.Cas04(G_AA, K2(AMNON + [att(dst("i_a", "i_b")), prop(ali("i_a", "i_b"))]), Q_AA, "en", "en", "complet", False, None, 2),
           Q.Cas04(G_D, K2([att(ali("i_a", "i_b")), att(dst("i_a", "i_b", "s"))]), Q_D, "en", "en", "complet", False, None, 2)]
    p1, p2 = tmp_path / "a.jsonl", tmp_path / "b.jsonl"
    assert Q.exporter_jsonl(cas, str(p1)) == 3 and Q.exporter_jsonl(cas, str(p2)) == 3
    assert p1.read_bytes() == p2.read_bytes()
    lignes = [json.loads(x) for x in p1.read_text(encoding="utf-8").splitlines()]
    assert [x["id"] for x in lignes] == ["cas-0", "cas-1", "cas-2"]
    assert lignes[0]["statut"] == "etablie" and lignes[0]["postulats"] == ["p_clot_david"]
    assert lignes[1]["statut"] == "non_certifiee" and lignes[1]["statut_inc6_arete"] == "etablie"
    assert lignes[2]["erreur"] == "k_invalide" and lignes[2]["temoin"] == "inv_k5(i_a, i_b)"
    for x in lignes[:2]:
        assert {"mode", "langues", "requete", "statut", "certifications", "postulats", "incompletudes", "statut_critere_a",
                "statut_sans_inc6", "statut_inc6_arete", "aretes_refutees", "k_moins", "refutations"} <= set(x)


def test_export_jsonl_sur_le_generateur_de_la_tranche_2(tmp_path):
    """Le générateur existant (`cas_aleatoires_t2`) passe dans l'export : aucune exception, une ligne par cas valide, des statuts du contrat."""
    cas = [c for c in Q.cas_aleatoires_t2(20261206, 60)]
    p = tmp_path / "g.jsonl"
    assert Q.exporter_jsonl(cas, str(p)) == len(cas)
    statuts = {"etablie", "etablie_sous_hypotheses", "non_certifiee", "ecartee", "contradictoire", "inconnue"}
    for ligne in p.read_text(encoding="utf-8").splitlines():
        x = json.loads(ligne)
        assert x.get("erreur") in (None, "k_invalide", "mal_formee")
        assert x.get("statut") in statuts | {None}


def test_le_defaut_du_contrat_inchange_sur_le_generateur():
    """`analyser` appelle `vue` avec les options du contrat : son statut est celui de `vue` (non-régression de l'intégration)."""
    for c in Q.cas_aleatoires_t2(20261206, 80):
        try:
            v = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2)
        except (O.MalFormee, Q.KInvalide):
            continue
        assert Q.analyser(c.g, c.K, c.f, c.LT, c.LQ)["statut"] == v.statut
