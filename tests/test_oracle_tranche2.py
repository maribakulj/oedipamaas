"""L'oracle de NOYAU 0.4, tranche 2 (individus et noms propres) : tests/oracle/oracle_noyau_04.py (`tranche=2`, `Ctx2`) et le
différentiel tests/oracle/differentiel_04.py (`--tranche 2`).

Les attendus sont écrits d'après docs/NOYAU_0_4.md (§ 6, § 2 INC-5 et INC-6, § 4, § 1.2, § 1.3) et les décisions de la propriétaire
du 06/12, jamais d'après une sortie d'un moteur. Là où le contrat laisse une lecture, le test la cite et la fixe (`LECTURES_T2`).
Aucun moteur Prolog n'est appelé ici, sauf swipl comme lecteur de termes (les cas de cas_0_4.pl, le format d'export).

Contenu : les cas du contrat ; chaque règle du § 6 (R1, R2, « par la clé », la négation d'un nom, la distinction documentaire,
`distincts`, `meme`, INC-5, INC-6, INV-K5) ; les fondements certains et non certains ; les générateurs (graine fixe : deux individus de
même clé, homographes interlangues, chaînes d'alias longues, K invalides) ; les propriétés G1/G2, (iv) et « sans individus, aucune
conclusion par nom n'est sans hypothèse » ; l'export du différentiel."""
import collections
import copy
import dataclasses
import shutil
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "oracle"))
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402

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
    return Q.construire_k(entrees, mode, "t2", cles=cles)


def G(*faits):
    return Q.construire_graphe(list(faits))


def ent(e, t="homme", p=None):
    return ("entite", e, t, p or f"p_{e}")


def nom(a, e, n):
    return ("nom", a, e, n, f"p_{a}")


def vue(k, g, f, LT="fr", LQ="fr", **kw):
    return Q.vue(g, k, f, LT, LQ, tranche=2, **kw)


def hyps(v):
    """Les hypothèses de l'unique solution certifiable (la première, sans hypothèse si une l'est)."""
    hs = [h for _, _, h in v.certifiables]
    assert hs, v.statut
    return min(hs, key=len)


def contenus(v):
    return [h[2][0] for h in hyps(v)]


def liens_nom(v):
    """Les liens des justifications de nom des preuves du résultat."""
    return [j[3][4] for p in v.preuves for j in p[3] if j[3] != "contrainte" and j[2][0] == "nom"]


@pytest.fixture(scope="module")
def donnees():
    if shutil.which("swipl") is None:
        pytest.skip("swipl absent (lecteur des cas)")
    return Q.charger_donnees()


# ---------------------------------------------------------------------------------------------------------
# Les cas du contrat (tests/plunit/donnees_noyau04/cas_0_4.pl, tranche 2)
# ---------------------------------------------------------------------------------------------------------

def test_cas_tranche_2_du_contrat(donnees):
    res = Q.executer_cas(donnees, 2)
    assert len(res) == 8
    ko = [(x["id"], x["statut_oracle"], x["statut_attendu"], x["hyps_oracle"]) for x in res if not x["accord"]]
    assert not ko, ko


def test_cas_tranche_1_inchanges_par_la_tranche_2(donnees):
    """Les cas de la tranche 1 se jouent toujours en `tranche=1` (le défaut), tels quels."""
    res = Q.executer_cas(donnees, 1)
    assert len(res) == 63 and all(x["accord"] for x in res)


# ---------------------------------------------------------------------------------------------------------
# § 6, R1, R2, « par la clé » : les liens et leurs hypothèses
# ---------------------------------------------------------------------------------------------------------

def test_r1_designation_close_et_lien():
    """R1 : Dom non vide, une chaîne par individu ; `designation(C, I0, [Chaine, ...])` ; exhaustif certain : pas de
    `designation_supposee` ; la chaîne passe par l'alias, dans les deux sens."""
    k = K2([att(dsg("fr", "JESUS", "i_j")), att(exh("fr", "JESUS")), att(dsg("en", "CHRIST", "i_c")), att(ali("i_c", "i_j"))])
    g = G(ent("e1"), nom("n1", "e1", "jesus"))
    v = vue(k, g, ("nom", "x", ["CHRIST"]), "fr", "en")
    assert v.statut == "etablie"
    assert liens_nom(v) == [("designation", "JESUS", "i_j", L([L(["i_j", "i_c"])]))]


def test_r1_sans_exhaustif_certain_designation_supposee():
    """Monde ouvert par défaut (P7, décision du 06/12) : sans exhaustif certain, `designation_supposee(A, C, Ks)`. Un exhaustif
    seulement proposé ne l'écarte pas (§ 6 : « sauf si exhaustif(designe(LT,C)) est certain »)."""
    base = [att(dsg("fr", "JESUS", "i_j")), att(dsg("en", "CHRIST", "i_c")), att(ali("i_c", "i_j"))]
    g = G(ent("e1"), nom("n1", "e1", "jesus"))
    for extra in ([], [prop(exh("fr", "JESUS"))], [cont(exh("fr", "JESUS"))]):
        v = vue(K2(base + extra), g, ("nom", "x", ["CHRIST"]), "fr", "en")
        assert v.statut == "etablie_sous_hypotheses"
        assert hyps(v) == (("hyp", "designation", ("designation_supposee", "n1", "JESUS", L(["CHRIST"]))),)
    k = K2(base + [post("convention", exh("fr", "JESUS"))])        # un exhaustif postulé est certain
    assert vue(k, g, ("nom", "x", ["CHRIST"]), "fr", "en").statut == "etablie"


def test_r1_fait_non_certain_de_la_chaine_laisse_son_hypothese():
    """G2 : tout fait non certain d'un lien cité laisse son hypothèse : l'alias, le `designe` du texte, le `designe` de la requête ;
    la nature est celle de `K:fondement` (non attesté ou contesté)."""
    g = G(ent("e1"), nom("n1", "e1", "jesus"))
    sup = ("hyp", "designation", ("designation_supposee", "n1", "JESUS", L(["CHRIST"])))
    for fait, marque, nature in ((ali("i_c", "i_j"), prop, "connaissance_non_attestee"),
                                 (ali("i_c", "i_j"), cont, "connaissance_contestee"),
                                 (dsg("fr", "JESUS", "i_j"), prop, "connaissance_non_attestee"),
                                 (dsg("en", "CHRIST", "i_c"), cont, "connaissance_contestee")):
        faits = {ali("i_c", "i_j"): att, dsg("fr", "JESUS", "i_j"): att, dsg("en", "CHRIST", "i_c"): att}
        faits[fait] = marque
        # INV-X1 : un exhaustif certain n'a que des membres certains ; si le membre varie, la désignation n'est pas close
        close = fait != dsg("fr", "JESUS", "i_j")
        k = K2([m(f) for f, m in faits.items()] + ([att(exh("fr", "JESUS"))] if close else []))
        v = vue(k, g, ("nom", "x", ["CHRIST"]), "fr", "en")
        assert v.statut == "etablie_sous_hypotheses", (fait, v.statut)
        hs = hyps(v)
        conn = [h for h in hs if h[2][0] == "connaissance"]
        assert len(conn) == 1 and conn[0][1] == nature and conn[0][2][1] == fait, hs
        assert (sup in hs) == (not close)


def test_r1_chaque_individu_doit_avoir_sa_chaine_sinon_r2():
    """« Pierre » désigne l'apôtre et l'ermite : sans chaîne pour l'ermite, R1 ne vaut pas ; R2 : `designation_chaine(C, Chaine)`
    et `designation_supposee`, même si la désignation est exhaustive."""
    k = K2([att(dsg("fr", "PIERRE", "i_a")), att(dsg("fr", "PIERRE", "i_e")), att(exh("fr", "PIERRE")),
            att(dsg("en", "PETER", "i_a")), att(exh("en", "PETER"))])
    g = G(ent("e1"), nom("n1", "e1", "pierre"))
    v = vue(k, g, ("nom", "x", ["PETER"]), "fr", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert contenus(v) == ["designation_supposee"]
    assert liens_nom(v) == [("designation_chaine", "PIERRE", L(["i_a"]))]
    # avec l'alias de l'ermite, R1 : une chaîne par individu, dans l'ordre standard, et plus d'hypothèse
    k = K2([att(dsg("fr", "PIERRE", "i_a")), att(dsg("fr", "PIERRE", "i_e")), att(exh("fr", "PIERRE")),
            att(dsg("en", "PETER", "i_a")), att(ali("i_e", "i_a"))])
    v = vue(k, g, ("nom", "x", ["PETER"]), "fr", "en")
    assert v.statut == "etablie"
    assert liens_nom(v)[0][0] == "designation" and liens_nom(v)[0][3] == L([L(["i_a"]), L(["i_e", "i_a"])])


def test_chaine_d_alias_longue_et_chemin_canonique():
    """Une chaîne de 5 pas d'alias, dans les deux sens ; deux routes : la canonique est celle qui a le moins de faits non certains,
    puis la plus courte (§ 3.1, par analogie) ; ses faits non certains laissent leur hypothèse, ceux de l'autre route non."""
    g = G(ent("e1"), nom("n1", "e1", "david"))
    base = [att(dsg("fr", "DAVID", "a1")), att(exh("fr", "DAVID")), att(dsg("en", "KING", "a6"))]
    longue = [att(ali("a1", "a2")), att(ali("a3", "a2")), att(ali("a3", "a4")), att(ali("a5", "a4")), att(ali("a5", "a6"))]
    v = vue(K2(base + longue), g, ("nom", "x", ["KING"]), "fr", "en")
    assert v.statut == "etablie"
    assert liens_nom(v) == [("designation", "DAVID", "a1", L([L(["a1", "a2", "a3", "a4", "a5", "a6"])]))]
    # une route courte non certaine contre la longue certaine : la longue (moins de faits non certains)
    v = vue(K2(base + longue + [prop(ali("a1", "a6"))]), g, ("nom", "x", ["KING"]), "fr", "en")
    assert v.statut == "etablie" and len(liens_nom(v)[0][3][0]) == 6
    # un pas non certain au milieu de la seule route : son hypothèse, où qu'il soit
    mil = [longue[0], longue[1], cont(longue[2][1]), longue[3], longue[4]]
    v = vue(K2(base + mil), g, ("nom", "x", ["KING"]), "fr", "en")
    assert v.statut == "etablie_sous_hypotheses" and contenus(v) == ["connaissance"]
    assert hyps(v)[0][1] == "connaissance_contestee" and hyps(v)[0][2][1] == ali("a3", "a4")


def test_par_la_cle_toujours_designation_supposee():
    """« Par la clé » : C ∈ Ks, ni Dom(LT,C) ni Dom(LQ,C) certainement exhaustifs non vides : `designation_par_cle(C)` avec
    `designation_supposee`, quelle que soit K (une égalité de clés n'est jamais une preuve d'identité, P6)."""
    g = G(ent("e1"), nom("n1", "e1", "tobie"))
    sup = ("hyp", "designation", ("designation_supposee", "n1", "TOBIE", L(["TOBIE"])))
    v = vue(K2([att(dsg("fr", "ABEL", "i_a"))]), g, ("nom", "x", ["TOBIE"]))
    assert v.statut == "etablie_sous_hypotheses" and hyps(v) == (sup,)
    assert liens_nom(v) == [("designation_par_cle", "TOBIE")]
    # avec un individu non clos, ou clos mais vide (exhaustif d'une désignation vide), ou clos de la seule langue de la requête
    for es in ([att(dsg("fr", "TOBIE", "i_t"))], [prop(exh("fr", "TOBIE"))],
               [att(dsg("fr", "TOBIE", "i_t")), prop(exh("fr", "TOBIE")), prop(dsg("fr", "TOBIE", "i_u"))]):
        v = vue(K2(es), g, ("nom", "x", ["TOBIE"]))
        assert sup in hyps(v), es
    # un nom dont la clé n'est pas demandée et sans individu : aucun appui
    assert vue(K2([]), g, ("nom", "x", ["ABEL"])).statut == "inconnue"


def test_par_la_cle_ne_vaut_pas_si_la_designation_est_certainement_close():
    """Dom(LT,C) certainement exhaustif non vide : pas de « par la clé » ; si aucune chaîne n'atteint les cibles, aucun appui."""
    g = G(ent("e1"), nom("n1", "e1", "tobie"))
    k = K2([att(dsg("fr", "TOBIE", "i_t")), att(exh("fr", "TOBIE")), att(dsg("en", "TOBIE", "i_u"))])
    assert vue(k, g, ("nom", "x", ["TOBIE"]), "fr", "en").statut == "inconnue"
    # mais « par la clé » demande que NI l'une NI l'autre ne soit close : la désignation de LQ close suffit à l'écarter
    k = K2([att(dsg("fr", "TOBIE", "i_t")), att(dsg("en", "TOBIE", "i_u")), att(exh("en", "TOBIE"))])
    assert vue(k, g, ("nom", "x", ["TOBIE"]), "fr", "en").statut == "inconnue"


def test_homographe_interlangue_sans_polysemie():
    """Une clé qui désigne des individus différents dans deux langues ne crée aucune polysémie : Dom(LT,C) ne contient jamais
    ceux de LQ ; ce sont les chaînes qui relient (ici aucune) ; « par la clé » reste l'hypothèse."""
    k = K2([att(dsg("fr", "PAUL", "i_fr")), att(dsg("en", "PAUL", "i_en"))])
    assert k.dom("fr", "PAUL") == frozenset({"i_fr"}) and k.dom("en", "PAUL") == frozenset({"i_en"})
    g = G(ent("e1"), nom("n1", "e1", "paul"))
    v = vue(k, g, ("nom", "x", ["PAUL"]), "fr", "en")
    assert v.statut == "etablie_sous_hypotheses" and liens_nom(v) == [("designation_par_cle", "PAUL")]
    # des désignations closes des deux côtés, sans alias : aucun lien, aucun appui
    k2 = K2([att(dsg("fr", "PAUL", "i_fr")), att(exh("fr", "PAUL")), att(dsg("en", "PAUL", "i_en")), att(exh("en", "PAUL"))])
    assert vue(k2, g, ("nom", "x", ["PAUL"]), "fr", "en").statut == "inconnue"
    # et si K les dit alias, R1 les relie
    k3 = K2([att(dsg("fr", "PAUL", "i_fr")), att(exh("fr", "PAUL")), att(dsg("en", "PAUL", "i_en")), att(ali("i_fr", "i_en"))])
    assert vue(k3, g, ("nom", "x", ["PAUL"]), "fr", "en").statut == "etablie"


def test_deux_individus_de_meme_cle_paris():
    """« Pâris » et « Paris » : K normalise les deux formes en PARIS, qui désigne deux individus. R1 exige une chaîne pour chacun :
    sans alias entre eux et la cible, R2 ; le nom nié d'une forme voisine est une négation seulement possible."""
    cles = {"Pâris": "PARIS"}
    k = K2([att(dsg("fr", "PARIS", "i_troyen")), att(dsg("fr", "PARIS", "i_ville")), att(exh("fr", "PARIS")),
            att(dsg("en", "PARIS", "i_troyen")), att(exh("en", "PARIS"))], cles=cles)
    assert k.cle_de_nom("Pâris") == "PARIS" and k.cle_de_nom("Paris") == "PARIS" and k.cle_de_nom("Jean") == "JEAN"
    g = G(ent("e1"), nom("n1", "e1", "Pâris"))
    v = vue(k, g, ("nom", "x", ["PARIS"]), "fr", "en")
    assert v.statut == "etablie_sous_hypotheses" and contenus(v) == ["designation_supposee"]
    assert liens_nom(v)[0][0] == "designation_chaine"      # l'individu de la ville n'a pas de chaîne vers les cibles
    k2 = K2([att(dsg("fr", "PARIS", "i_troyen")), att(dsg("fr", "PARIS", "i_ville")), att(exh("fr", "PARIS")),
             att(dsg("en", "PARIS", "i_troyen")), att(exh("en", "PARIS")), att(ali("i_ville", "i_troyen"))], cles=cles)
    v = vue(k2, g, ("nom", "x", ["PARIS"]), "fr", "en")
    assert v.statut == "etablie" and liens_nom(v)[0][0] == "designation"
    # « Pâris ; pas Paris » : une autre forme de la même clé, niée. Désignations closes : la négation est CERTAINE (D24 : exhaustifs
    # non vides, chaque couple certainement alias) : valeur (1,1), contradictoire.
    g2 = G(ent("e1"), nom("n1", "e1", "Pâris"), nom("n2", "e1", "Paris"), ("neg", "n2"))
    assert vue(k2, g2, ("nom", "x", ["PARIS"]), "fr", "en").statut == "contradictoire"
    # désignation anglaise non certainement exhaustive : la négation n'est que possible ; la prémisse (autre forme) n'est que
    # possiblement contestée : negation_autre_designation(nom(R,[C])), nature designation, et rien n'est réfuté (G3)
    k3 = K2([att(dsg("fr", "PARIS", "i_troyen")), att(dsg("fr", "PARIS", "i_ville")), att(exh("fr", "PARIS")),
             att(dsg("en", "PARIS", "i_troyen")), prop(exh("en", "PARIS")), att(ali("i_ville", "i_troyen"))], cles=cles)
    v = vue(k3, g2, ("nom", "x", ["PARIS"]), "fr", "en")
    assert v.statut == "etablie_sous_hypotheses" and not v.fausses
    neg = ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["PARIS"]))))
    assert neg in hyps(v)


# ---------------------------------------------------------------------------------------------------------
# § 6 : la négation d'un nom (D24), la prémisse d'un appui de nom
# ---------------------------------------------------------------------------------------------------------

K_NEG = [att(dsg("fr", "JESUS", "i_j")), att(exh("fr", "JESUS")), att(dsg("fr", "CHRIST", "i_c")), att(exh("fr", "CHRIST")),
         att(ali("i_j", "i_c")), att(dsg("fr", "PIERRE", "i_p")), att(exh("fr", "PIERRE"))]


def test_negation_certaine_d_un_nom_refute():
    """Certaine : Dom(LT,C') et les cibles certainement exhaustifs non vides, chaque couple certainement alias : « pas Jésus »
    nie `nom(X, [CHRIST])` (valeur négative) ; un appui positif par un autre nom donne alors (1,1)."""
    g = G(ent("e1"), nom("n1", "e1", "jesus"), ("neg", "n1"))
    v = vue(K2(K_NEG), g, ("nom", "x", ["CHRIST"]))
    assert v.statut == "ecartee" and v.fausses
    g2 = G(ent("e1"), nom("n1", "e1", "pierre"), nom("n2", "e1", "jesus"), ("neg", "n2"))
    v = vue(K2(K_NEG + [att(ali("i_p", "i_c"))]), g2, ("nom", "x", ["CHRIST"]))
    assert v.statut == "contradictoire"          # pierre est alias de christ (appui positif), jesus nié (appui négatif)


def test_negation_d_une_liste_de_noms_chaque_cle_niee_d24():
    """D24 : une liste de noms est une disjonction : niée si CHAQUE clé l'est ; une seule clé niée ne nie rien de certain."""
    g = G(ent("e1"), nom("n1", "e1", "jesus"), ("neg", "n1"), nom("n2", "e1", "pierre"), ("neg", "n2"))
    assert vue(K2(K_NEG), g, ("nom", "x", ["CHRIST", "PIERRE"])).statut == "ecartee"
    g1 = G(ent("e1"), nom("n1", "e1", "jesus"), ("neg", "n1"))
    assert vue(K2(K_NEG), g1, ("nom", "x", ["CHRIST", "PIERRE"])).statut == "inconnue"     # PIERRE n'est pas niée


def test_negation_possible_est_une_hypothese_sur_la_conclusion_positive():
    """Possible : un couple relié (alias non certain ou désignation non close), ou C' ∈ Ks : `negation_autre_designation(A)`,
    nature `designation` ; elle ne réfute rien (G3)."""
    k = K2([att(dsg("fr", "JESUS", "i_j")), att(dsg("fr", "CHRIST", "i_c")), att(ali("i_j", "i_c")), att(exh("fr", "CHRIST")),
            att(dsg("fr", "PIERRE", "i_p")), att(exh("fr", "PIERRE")), att(ali("i_p", "i_c"))])
    g = G(ent("e1"), nom("n1", "e1", "pierre"), nom("n2", "e1", "jesus"), ("neg", "n2"))
    v = vue(k, g, ("nom", "x", ["CHRIST"]))
    assert v.statut == "etablie_sous_hypotheses" and not v.contradictoires
    assert ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["CHRIST"])))) in hyps(v)
    # un alias seulement proposé rend la négation seulement possible, même quand les désignations sont closes
    k2 = K2([att(dsg("fr", "JESUS", "i_j")), att(exh("fr", "JESUS")), att(dsg("fr", "CHRIST", "i_c")), att(exh("fr", "CHRIST")),
             prop(ali("i_j", "i_c")), att(dsg("fr", "PIERRE", "i_p")), att(exh("fr", "PIERRE")), att(ali("i_p", "i_c"))])
    v = vue(k2, g, ("nom", "x", ["CHRIST"]))
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["CHRIST"])))) in hyps(v)


def test_nom_nie_de_meme_cle_sans_individu_est_possible():
    """C' ∈ Ks : « pas Tobie » contre `nom(X, [TOBIE])` sans aucun individu : seulement possible."""
    g = G(ent("e1"), nom("n1", "e1", "tobie"), nom("n2", "e1", "Tobie"), ("neg", "n2"))      # une autre forme, la même clé
    v = vue(K2([]), g, ("nom", "x", ["TOBIE"]))
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["TOBIE"])))) in hyps(v)
    g = G(ent("e1"), nom("n1", "e1", "tobie"), nom("n2", "e1", "tobie"), ("neg", "n2"))      # la même forme : prémisse contestée
    assert vue(K2([]), g, ("nom", "x", ["TOBIE"])).statut == "non_certifiee"
    g = G(ent("e1"), nom("n1", "e1", "tobie"), nom("n2", "e1", "TOBIE"), ("neg", "n2"))
    v = vue(K2([]), g, ("nom", "x", ["TOBIE"]))
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["TOBIE"])))) in hyps(v)


def test_premisse_d_un_nom_meme_forme_certaine_meme_cle_possible():
    """§ 6 : « La prémisse d'un appui de nom n'est contestée de façon certaine que par un nom nié de la classe de même forme
    d'origine ; de même clé seulement : negation_autre_designation(nom(R,[C])). »"""
    k = K2([att(dsg("fr", "PARIS", "i_p"))])          # non close : la négation d'un nom n'est que possible
    q = ("nom", "x", ["PARIS"])
    meme = G(ent("e1"), nom("n1", "e1", "Paris"), nom("n2", "e1", "Paris"), ("neg", "n2"))
    assert vue(k, meme, q).statut == "non_certifiee"
    autre = G(ent("e1"), nom("n1", "e1", "Paris"), nom("n2", "e1", "paris"), ("neg", "n2"))
    v = vue(k, autre, q)
    assert v.statut == "etablie_sous_hypotheses" and sorted(contenus(v)) == ["designation_supposee", "negation_autre_designation"]
    # désignation close : la négation est certaine ; positif et négatif : contradictoire (valeur de Belnap, § 3 de 0.3)
    kc = K2([att(dsg("fr", "PARIS", "i_p")), att(exh("fr", "PARIS"))])
    assert vue(kc, meme, q).statut == "contradictoire"
    # l'oracle sait échouer : la lecture « individus » (la même forme ne suffit pas) change ce cas
    Q.LECTURES_T2["premisse_nom"] = "individus"
    try:
        assert vue(k, meme, q).statut == "etablie_sous_hypotheses"
    finally:
        Q.LECTURES_T2["premisse_nom"] = "meme_forme"


def test_nom_nie_d_un_porteur_absent_ne_conteste_rien_d50():
    """D50 : un nom nié d'un porteur non présent n'est pas une contestation."""
    k = K2([att(dsg("fr", "PARIS", "i_p")), att(exh("fr", "PARIS"))])
    g = G(ent("e1"), nom("n1", "e1", "Paris"), ent("e2", "homme"), nom("n2", "e2", "Paris"), ("neg", "n2"), ("neg", "e2"))
    assert vue(k, g, ("nom", "x", ["PARIS"])).statut == "etablie"


# ---------------------------------------------------------------------------------------------------------
# § 6 : la distinction documentaire certaine, `meme`, `distincts`
# ---------------------------------------------------------------------------------------------------------

K_DG = [att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")),
        att(dst("i_d", "i_g"))]
G_DG = G(ent("e1"), nom("n1", "e1", "david"), ent("e2"), nom("n2", "e2", "goliath"))
Q_DG = lambda c: ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), (c, "x", "y")])   # noqa: E731


def test_distinction_documentaire_certaine_refute_meme_et_etablit_distincts():
    v = vue(K2(K_DG), G_DG, Q_DG("meme"), "en", "en")
    assert v.statut == "ecartee"
    v = vue(K2(K_DG), G_DG, Q_DG("distincts"), "en", "en")
    assert v.statut == "etablie" and not hyps(v)


@pytest.mark.parametrize("retirer,pourquoi", [
    (att(exh("en", "DAVID")), "la désignation de David n'est pas certainement exhaustive"),
    (att(dst("i_d", "i_g")), "aucune distinction"),
])
def test_distinction_seulement_possible_ne_refute_rien(retirer, pourquoi):
    es = [e for e in K_DG if e != retirer]
    v = vue(K2(es), G_DG, Q_DG("meme"), "en", "en")
    assert v.statut == "inconnue", pourquoi


def test_distinction_non_certaine_ne_refute_pas():
    """Une désignation exhaustive mais seulement proposée, une distinction proposée, un membre non certain : aucune réfutation
    (« certainement » : exhaustif certain, membres certains, distinction certaine) ; `distincts` n'est alors pas établie non plus,
    mais `distinction_supposee` vaut (aucune clé commune, aucun candidat relié)."""
    for variante in (prop(exh("en", "DAVID")), prop(dst("i_d", "i_g")), prop(dsg("en", "DAVID", "i_d")), cont(dst("i_d", "i_g"))):
        es = [variante if e[1] == variante[1] else e for e in K_DG]
        if variante[1][0] == "designe":
            es = [prop(exh("en", "DAVID")) if e == att(exh("en", "DAVID")) else e for e in es]      # INV-X1
        k = K2(es)
        assert vue(k, G_DG, Q_DG("meme"), "en", "en").statut == "inconnue", variante
        v = vue(k, G_DG, Q_DG("distincts"), "en", "en")
        assert v.statut == "etablie_sous_hypotheses" and contenus(v)[-1] == "distinction_supposee", (variante, v.statut)


def test_distinction_documentaire_aux_alias_certains_pres():
    """« chaque couple de candidats est certainement distincts (aux alias certains près) » : la distinction porte sur d'autres
    identifiants alias certains des candidats ; un alias seulement proposé ne suffit pas."""
    es = [att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")),
          att(dst("i_d2", "i_g2")), att(ali("i_d", "i_d2")), att(ali("i_g2", "i_g"))]
    assert vue(K2(es), G_DG, Q_DG("meme"), "en", "en").statut == "ecartee"
    es[-1] = prop(ali("i_g2", "i_g"))
    assert vue(K2(es), G_DG, Q_DG("meme"), "en", "en").statut == "inconnue"


def test_d26_sur_les_candidats():
    """D26 : si une classe porte un nom dont un candidat est relié (alias quelconques) à un candidat de l'autre, pas de
    distinction documentaire. Ici e1 porte aussi « Goliath » (nié, donc non admissible mais « porté »)."""
    g = G(ent("e1"), nom("n1", "e1", "david"), nom("n3", "e1", "goliath"), ("mod", "n3", "possible"),
          ent("e2"), nom("n2", "e2", "goliath"))     # porté (assertion positive) sans être admissible : D26 (0.3 § 4.1)
    assert vue(K2(K_DG), g, Q_DG("meme"), "en", "en").statut == "inconnue"
    # la même exclusion, par un alias seulement proposé entre candidats
    g2 = G(ent("e1"), nom("n1", "e1", "david"), nom("n3", "e1", "saul"), ("mod", "n3", "possible"), ent("e2"), nom("n2", "e2", "goliath"))
    k = K2(K_DG + [att(dsg("en", "SAUL", "i_s")), prop(ali("i_s", "i_g"))])
    assert vue(k, g2, Q_DG("meme"), "en", "en").statut == "inconnue"
    assert vue(K2(K_DG + [att(dsg("en", "SAUL", "i_s"))]), g2, Q_DG("meme"), "en", "en").statut == "ecartee"


def test_meme_dans_une_classe_deux_noms_certainement_distincts():
    """§ 6 : la distinction certaine « donne (1,1) dans une classe » : deux noms admissibles de la classe."""
    g = G(ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "goliath"))
    q = ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), ("meme", "x", "y")])
    v = vue(K2(K_DG), g, q, "en", "en")
    assert v.statut == "contradictoire"
    # une distinction seulement possible : meme est vrai sous negation_autre_designation(meme(X,Y))
    k = K2([e for e in K_DG if e != att(exh("en", "DAVID"))])
    v = vue(k, g, q, "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("meme", "e1", "e1"))) in hyps(v)
    # aucune distinction du tout : meme est vrai sans cette hypothèse
    k0 = K2([att(dsg("en", "DAVID", "i_d")), att(dsg("en", "GOLIATH", "i_g"))])
    assert vue(k0, g, q, "en", "en").statut == "non_certifiee"          # INC-5 : deux désignations supposées, aucun individu relié
    v = vue(k0, g, q, "en", "en", inc=(1, 2, 3, 4, 6))
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("meme", "e1", "e1"))) not in hyps(v)


def test_distincts_supposee_hypothese_identite_a_quatre_arguments():
    """§ 2 : `distinction_supposee(X, Y, N1, N2)`, nature `identite`, 0.3 inchangé : X, Y les variables, N1, N2 les clés des classes."""
    g = G(ent("e1"), nom("n1", "e1", "tobie"), ent("e2"), nom("n2", "e2", "abel"))
    q = ("et", [("nom", "x", ["TOBIE"]), ("nom", "y", ["ABEL"]), ("distincts", "x", "y")])
    v = vue(K2([]), g, q)
    assert v.statut == "etablie_sous_hypotheses"
    h = [h for h in hyps(v) if h[1] == "identite"]
    assert h == [("hyp", "identite", ("distinction_supposee", ("v", "x"), ("v", "y"), L(["TOBIE"]), L(["ABEL"])))]
    # une clé commune, ou un candidat relié, retire la supposition
    g2 = G(ent("e1"), nom("n1", "e1", "tobie"), ent("e2"), nom("n2", "e2", "Tobie"))
    assert vue(K2([]), g2, ("et", [("nom", "x", ["TOBIE"]), ("nom", "y", ["TOBIE"]), ("distincts", "x", "y")])).statut == "inconnue"
    k = K2([att(dsg("fr", "TOBIE", "i_t")), att(dsg("fr", "ABEL", "i_a")), prop(ali("i_t", "i_a"))])
    assert vue(k, g, q).statut == "inconnue"


def test_distincts_etabli_par_le_texte_inchange():
    g = G(ent("e1"), nom("n1", "e1", "tobie"), ent("e2"), nom("n2", "e2", "abel"), ("distinct", "e1", "e2"))
    q = ("et", [("nom", "x", ["TOBIE"]), ("nom", "y", ["ABEL"]), ("distincts", "x", "y")])
    v = vue(K2([att(dsg("fr", "TOBIE", "i_t")), att(dsg("fr", "ABEL", "i_a"))]), g, q)
    assert v.statut == "etablie_sous_hypotheses"            # par la clé : une égalité de clés n'est pas une identité
    assert not [h for h in hyps(v) if h[1] == "identite"]


# ---------------------------------------------------------------------------------------------------------
# INC-5, INC-6, INV-K5
# ---------------------------------------------------------------------------------------------------------

def test_inc5_deux_designations_supposees_sans_individu_relie():
    """INC-5 : une classe a deux noms ; chacun est supposé désigner un individu de K, sans individu relié : la preuve réunirait des
    hypothèses incompatibles (le même référent serait deux individus sans lien)."""
    g = G(ent("e1"), nom("n1", "e1", "pierre"), nom("n2", "e1", "david"))
    q = ("et", [("nom", "x", ["PIERRE"]), ("nom", "x", ["DAVID"])])
    k = K2([att(dsg("fr", "PIERRE", "i_p")), att(dsg("fr", "DAVID", "i_d"))])
    assert vue(k, g, q).statut == "non_certifiee"
    assert vue(k, g, q, inc=(1, 2, 3, 4)).statut == "etablie_sous_hypotheses"        # sans INC-5 : l'oracle sait échouer
    # un alias, même seulement proposé, relie les candidats : plus d'incompatibilité
    k2 = K2([att(dsg("fr", "PIERRE", "i_p")), att(dsg("fr", "DAVID", "i_d")), prop(ali("i_p", "i_d"))])
    assert vue(k2, g, q).statut == "etablie_sous_hypotheses"
    # deux classes différentes ne sont pas concernées
    g2 = G(ent("e1"), nom("n1", "e1", "pierre"), ent("e2"), nom("n2", "e2", "david"))
    q2 = ("et", [("nom", "x", ["PIERRE"]), ("nom", "y", ["DAVID"])])
    assert vue(k, g2, q2).statut == "etablie_sous_hypotheses"
    # un nom sans candidat (K ne le connaît pas) ne retient rien : pas d'incompatibilité
    assert vue(K2([att(dsg("fr", "PIERRE", "i_p"))]), g, q).statut == "etablie_sous_hypotheses"


def test_inc6_deux_classes_distinctes_designant_le_meme_individu():
    """INC-6 : deux classes que la preuve tient pour distinctes (ici par `distinction_supposee`), dont les désignations supposées
    ne retiennent qu'un même individu. « Par la clé » retient Dom(LQ, C) (LECTURES_T2['retenus']) : la requête en anglais ramène
    « Pierre » et « Jean » au même individu."""
    g = G(ent("e1"), nom("n1", "e1", "pierre"), ent("e2"), nom("n2", "e2", "jean"))
    q = ("et", [("nom", "x", ["PIERRE"]), ("nom", "y", ["JEAN"]), ("distincts", "x", "y")])
    k = K2([att(dsg("fr", "PIERRE", "p1")), att(dsg("fr", "JEAN", "p2")), att(dsg("en", "PIERRE", "q1")), att(dsg("en", "JEAN", "q1"))])
    assert vue(k, g, q, "fr", "en").statut == "non_certifiee"
    assert vue(k, g, q, "fr", "en", inc=(1, 2, 3, 4, 5)).statut == "etablie_sous_hypotheses"      # sans INC-6
    k2 = K2([att(dsg("fr", "PIERRE", "p1")), att(dsg("fr", "JEAN", "p2")), att(dsg("en", "PIERRE", "q1")), att(dsg("en", "JEAN", "q2"))])
    assert vue(k2, g, q, "fr", "en").statut == "etablie_sous_hypotheses"


def test_inv_k5_alias_certain_entre_deux_individus_certainement_distincts():
    """INV-K5 : le K est invalide ; l'oracle le signale (`KInvalide`, statut `k_invalide`), il ne raisonne pas dessus."""
    es = [att(dsg("fr", "A", "i1")), att(dsg("fr", "B", "i2")), att(ali("i1", "i2")), att(dst("i1", "i2"))]
    k = K2(es)
    assert [e[0] for e in k.valider()] == ["INV-K5"]
    g = G(ent("e1"), nom("n1", "e1", "a"))
    with pytest.raises(Q.KInvalide):
        vue(k, g, ("nom", "x", ["B"]))
    assert Q.statut(g, k, ("nom", "x", ["B"]), "fr", "fr", tranche=2) == "k_invalide"
    # aux alias certains près : i1 ~ i3, i3 distinct de i2, i2 ~ i1 (chaîne certaine de deux pas)
    k2 = K2([att(ali("i1", "i3")), att(ali("i3", "i2")), att(dst("i1", "i2"))])
    assert [e[0] for e in k2.valider()] == ["INV-K5"]
    # pas d'invariant violé si l'alias ou la distinction n'est pas certain
    for es2 in ([prop(ali("i1", "i2")), att(dst("i1", "i2"))], [att(ali("i1", "i2")), prop(dst("i1", "i2"))],
                [cont(ali("i1", "i2")), att(dst("i1", "i2"))]):
        assert not K2(es2).valider()
        vue(K2(es2), g, ("nom", "x", ["B"]))        # il raisonne


def test_inv_x1_exhaustif_attesto_de_designation_n_a_que_des_membres_attestes():
    k = K2([att(dsg("fr", "A", "i1")), prop(dsg("fr", "A", "i2")), att(exh("fr", "A"))])
    assert [e[0] for e in k.valider()] == ["INV-X1"]
    assert not K2([att(dsg("fr", "A", "i1")), prop(dsg("fr", "A", "i2")), post("conv", exh("fr", "A"))]).valider()
    assert not K2([att(dsg("fr", "A", "i1")), prop(dsg("fr", "A", "i2")), prop(exh("fr", "A"))]).valider()


def variante(**lectures):
    """Contexte : des variantes de LECTURES_T2 le temps d'un test (restaurées ensuite)."""
    import contextlib

    @contextlib.contextmanager
    def cm():
        avant = dict(Q.LECTURES_T2)
        Q.LECTURES_T2.update(lectures)
        try:
            yield
        finally:
            Q.LECTURES_T2.clear()
            Q.LECTURES_T2.update(avant)
    return cm()


def test_inc1_ne_vise_que_le_sens_temoin_pas_l_individu_temoin():
    """§ 2, INC-1 : « le même sens témoin S0 » : un SENS ; le contrat ne demande pas que l'individu témoin I0 de
    `designation(C, I0, Chaines)` soit le même pour deux liens d'une occurrence. Une même assertion appuie `nom(x,[JESUS])` (R1 : tout
    individu de Dom a sa chaîne) et `nom(y,[PETER])` (R2 : une chaîne, depuis b seulement) : chaque lien garde son témoin."""
    k = K2([att(dsg("fr", "JESUS", "a")), att(dsg("fr", "JESUS", "b")), att(exh("fr", "JESUS")), att(dsg("fr", "PETER", "b"))])
    g = G(ent("e1"), nom("n1", "e1", "jesus"))
    q = ("et", [("nom", "x", ["JESUS"]), ("nom", "y", ["PETER"]), ("meme", "x", "y")])
    v = vue(k, g, q)
    assert v.statut == "etablie_sous_hypotheses"
    liens = sorted(j[3][4] for j in v.preuves[0][3] if j[3] != "contrainte")
    assert [l[0] for l in liens] == ["designation", "designation_chaine"]
    assert liens[0][2] == "a"                                     # le plus petit des témoins, sans lien avec celui de y
    with variante(inc1_individus="temoin"):
        v2 = vue(k, g, q)
        assert sorted(j[3][4] for j in v2.preuves[0][3] if j[3] != "contrainte")[0][2] == "b"      # la variante l'impose : l'oracle sait échouer


def test_hypothese_de_meme_designe_les_classes_par_defaut_variante_variables():
    """§ 6 : « negation_autre_designation(meme(X,Y)) » : la notation du contrat est ambiguë entre les représentants de classe (comme
    `nom(R,[C])`) et les variables (comme `distincts(X,Y)`) ; l'oracle prend les représentants (LECTURES_T2['meme_hyp'])."""
    g = G(ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "goliath"))
    q = ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), ("meme", "x", "y")])
    k = K2([e for e in K_DG if e != att(exh("en", "DAVID"))])
    assert ("hyp", "designation", ("negation_autre_designation", ("meme", "e1", "e1"))) in hyps(vue(k, g, q, "en", "en"))
    with variante(meme_hyp="variables"):
        assert (("hyp", "designation", ("negation_autre_designation", ("meme", ("v", "x"), ("v", "y"))))
                in hyps(vue(k, g, q, "en", "en")))


def test_premisse_contestee_par_un_nom_de_cle_voisine_lecture_large_et_litterale():
    """§ 6 : « de même clé seulement : negation_autre_designation(nom(R,[C])) ». Un nom nié de clé CAIN dont les individus sont reliés à
    ceux de la prémisse PARIS : l'oracle (lecture `reliee`) émet l'hypothèse de prémisse ; la lecture littérale `meme_cle` ne l'émet que
    pour un nom nié de clé PARIS."""
    k = K2([att(dsg("en", "PARIS", "i5")), att(dsg("en", "CAIN", "i5"))])
    g = G(ent("e1"), nom("n1", "e1", "cain"), nom("n2", "e1", "paris"), nom("n3", "e1", "cain"), ("neg", "n3"))
    neg_p = ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["PARIS"]))))
    sol = [h for _, _, h in vue(k, g, ("nom", "x", ["CAIN"]), "en", "en").certifiables]
    assert any(neg_p in h for h in sol)
    with variante(premisse_cle="meme_cle"):
        sol = [h for _, _, h in vue(k, g, ("nom", "x", ["CAIN"]), "en", "en").certifiables]
        assert sol and not any(neg_p in h for h in sol)


# ---------------------------------------------------------------------------------------------------------
# Les modes de K et les fondements
# ---------------------------------------------------------------------------------------------------------

def test_attestees_seules_ne_voit_que_les_faits_certains_d_individus():
    es = [att(dsg("fr", "JESUS", "i_j")), prop(dsg("fr", "JESUS", "i_k")), att(dsg("en", "CHRIST", "i_c")), prop(ali("i_c", "i_j")),
          prop(exh("fr", "JESUS")), att(dst("i_j", "i_c")), cont(dst("i_j", "i_k"))]
    k = K2(es, "attestees_seules")
    assert k.dom("fr", "JESUS") == frozenset({"i_j"}) and not k.ind_alias and not k.ind_exh
    assert k.ind_distincts == frozenset({("i_j", "i_c", "bible")})
    assert not k.valider()
    g = G(ent("e1"), nom("n1", "e1", "jesus"))
    v = vue(k, g, ("nom", "x", ["CHRIST"]), "fr", "en")
    assert v.statut == "inconnue"                                   # sans alias visible, aucune chaîne ; JESUS ≠ CHRIST : pas de clé
    v = vue(K2(es), g, ("nom", "x", ["CHRIST"]), "fr", "en")
    assert v.statut == "etablie_sous_hypotheses"                    # K complet : l'alias proposé est une hypothèse
    assert [h[1] for h in hyps(v)].count("connaissance_non_attestee") >= 1


def test_k_tout_certain_ne_donne_aucune_hypothese_de_connaissance():
    for marque in (att, lambda f: post("conv", f)):
        k = K2([marque(dsg("fr", "JESUS", "i_j")), marque(exh("fr", "JESUS")), marque(dsg("en", "CHRIST", "i_c")),
                marque(ali("i_c", "i_j"))])
        v = vue(k, G(ent("e1"), nom("n1", "e1", "jesus")), ("nom", "x", ["CHRIST"]), "fr", "en")
        assert v.statut == "etablie" and not hyps(v)


def sans_individus(K):
    """Le même K sans aucun fait d'individu (ni désignation, ni alias, ni distinction, ni exhaustivité de désignation)."""
    k = copy.copy(K)
    k.fond = {f: fo for f, fo in K.fond.items()
              if f[0] not in ("designe", "alias", "distincts") and not (f[0] == "exhaustif" and f[1][0] == "designe")}
    k.ind_designe = k.ind_alias = k.ind_distincts = k.ind_exh = frozenset()
    k._init_index()
    return k


def test_sans_individu_aucune_conclusion_par_nom_n_est_sans_hypothese_cas_aleatoires():
    """§ 8, tranche 2, invariant : « sans individus ni convention, aucune conclusion par nom n'est sans hypothèse », sur les K des
    cas tirés privés de leurs individus : toute solution qui s'appuie sur un nom porte `designation_supposee`."""
    n_noms = 0
    for cas in Q.cas_aleatoires_t2(20261206, 3000):
        K = sans_individus(cas.K)
        assert not K.valider()
        try:
            v = Q.vue(cas.g, K, cas.f, cas.LT, cas.LQ, tranche=2)
        except O.MalFormee:
            continue
        for sel, _, hs in v.certifiables:
            if any(x[0] == "nom" for _, x in sel):
                n_noms += 1
                assert any(h[2][0] == "designation_supposee" for h in hs), (cas.f, hs)
    assert n_noms > 100


# ---------------------------------------------------------------------------------------------------------
# Le générateur de la tranche 2 (graine fixe)
# ---------------------------------------------------------------------------------------------------------

def test_generateur_t2_deterministe_et_independant_de_la_taille():
    a = [(repr(c.g), sorted(c.K.fond, key=Q.ko), c.f, c.LT, c.LQ, c.mode) for c in Q.cas_aleatoires_t2(7, 40)]
    b = [(repr(c.g), sorted(c.K.fond, key=Q.ko), c.f, c.LT, c.LQ, c.mode) for c in Q.cas_aleatoires_t2(7, 40)]
    assert a == b
    c = [(repr(x.g), sorted(x.K.fond, key=Q.ko), x.f, x.LT, x.LQ, x.mode) for x in Q.cas_aleatoires_t2(7, 25)]
    assert c == a[:25]                                  # chaque cas a son propre générateur
    d = [(repr(x.g), x.f) for x in Q.cas_aleatoires_t2(8, 40)]
    assert d != [(x[0], x[2]) for x in a]


def test_generateur_t2_les_cas_demandes_sont_tires():
    """Le générateur tire (3 000 cas) : deux individus de même clé, des homographes interlangues, des chaînes d'alias de 4 pas et plus,
    des alias et des distinctions de tout fondement, des exhaustivités de tout fondement, des K invalides (INV-K5), les deux modes."""
    r = collections.Counter()
    for c in Q.cas_aleatoires_t2(20261206, 3000):
        K = c.K_complet
        r["cas"] += 1
        r["invalide"] += bool(K.valider_individus() and c.K.valider_individus())
        r["k_valide_" + str(not K.valider())] += 1
        r["mode_" + c.mode] += 1
        for (L_, cle), ds in K._dom.items():
            if cle == "PARIS" and len(ds) >= 2:
                r["deux_individus_de_meme_cle"] += 1
            if len(ds) >= 1 and (("en" if L_ == "fr" else "fr"), cle) in K._dom and not (K._dom[(("en" if L_ == "fr" else "fr"), cle)] & ds):
                r["homographe_interlangue_disjoint"] += 1
        comp = {}
        for a, b in K.ind_alias:
            comp.setdefault(a, set()).add(b)
            comp.setdefault(b, set()).add(a)
        longueur = max((len(K.comp_alias(i, False)) for i in comp), default=0)
        r["chaine_alias_6"] += longueur >= 6
        for f, fo in K.fond.items():
            if f[0] in ("designe", "alias", "distincts") or (f[0] == "exhaustif" and f[1][0] == "designe"):
                r[(f[0] if f[0] != "exhaustif" else "exhaustif_designe", fo[0] if fo[0] != "hypothese" else fo[1])] += 1
    assert r["cas"] == 3000 and r["mode_complet"] > 1800 and r["mode_attestees_seules"] > 500
    assert r["deux_individus_de_meme_cle"] > 100 and r["homographe_interlangue_disjoint"] > 100 and r["chaine_alias_6"] > 100
    assert 30 < r["invalide"] < 300 and r["k_valide_True"] > 2500
    for t in ("designe", "alias", "distincts", "exhaustif_designe"):
        for fo in ("attestee", "postulat", "connaissance_non_attestee", "connaissance_contestee"):
            assert r[(t, fo)] > 0, (t, fo)


def test_generateur_t2_k_invalides_signales_pas_raisonnes():
    n = 0
    for c in Q.cas_aleatoires_t2(20261206, 800):
        if c.K_complet.valider():
            n += 1
            assert any(e[0] == "INV-K5" for e in c.K_complet.valider()), c.K_complet.valider()
            assert Q.statut(c.g, c.K_complet, c.f, c.LT, c.LQ, tranche=2) in ("k_invalide", "mal_formee")
    assert n >= 5


def test_generateur_t2_couvre_les_regles_du_contrat():
    """Chaque règle du § 6 est éprouvée par des cas tirés (l'oracle n'est utile que s'il est mis à l'épreuve) : les trois liens, les
    hypothèses de désignation, la négation d'un nom (certaine et possible), la distinction documentaire, `distinction_supposee`, INC-5 et
    INC-6 (le statut change quand on les désactive), tous les statuts."""
    r = collections.Counter()
    chaine_longue = 0
    for cas in Q.cas_aleatoires_t2(20261206, 4000):
        try:
            v = Q.vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2)
        except (O.MalFormee, Q.KInvalide):
            continue
        r["st_" + v.statut] += 1
        for (_, _, hs) in v.certifiables:
            for h in hs:
                r["hyp_" + h[2][0]] += 1
        for p in v.preuves:
            for j in p[3]:
                if j[3] != "contrainte" and j[2][0] == "nom":
                    lien = j[3][4]
                    r["lien_" + lien[0]] += 1
                    if lien[0] == "designation_chaine":
                        chaine_longue += len(lien[2]) >= 4
        if v.statut == "non_certifiee":
            for k in (5, 6):
                autre = Q.statut(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2, inc=tuple(x for x in (1, 2, 3, 4, 5, 6) if x != k))
                r[f"inc{k}_change"] += autre != v.statut
    for k in ("lien_designation", "lien_designation_chaine", "lien_designation_par_cle", "hyp_designation_supposee",
              "hyp_negation_autre_designation", "hyp_distinction_supposee", "hyp_connaissance", "inc5_change", "inc6_change"):
        assert r[k] > 0, (k, dict(r))
    for s in ("etablie", "etablie_sous_hypotheses", "non_certifiee", "contradictoire", "ecartee", "inconnue"):
        assert r["st_" + s] > 100, (s, dict(r))
    assert chaine_longue > 0


# ---------------------------------------------------------------------------------------------------------
# Les propriétés du § 8 sur la tranche 2 : G1, G2, (iv), refus d'un K invalide
# ---------------------------------------------------------------------------------------------------------

def test_g1_g2_sur_les_cas_de_la_tranche_2():
    """G1 : une solution sans hypothèse de connaissance n'emploie que des faits certains ; G2 : chaque fait non certain cité a son
    hypothèse. (iv) un K `attestees_seules` ne donne aucune hypothèse de connaissance."""
    n_sol = n_sans = n_att = 0
    for cas in Q.cas_aleatoires_t2(20261206, 2500):
        try:
            v = Q.vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2)
        except (O.MalFormee, Q.KInvalide):
            continue
        for (_, _, hs), combi in zip(v.certifiables, v.details):
            n_sol += 1
            sans = not any(h[1] in Q.NATURES_CONNAISSANCE for h in hs)
            n_sans += sans
            for c in combi:
                for f in c.faits:
                    if not cas.K.certain(f):
                        assert not sans, ("G1", f)
                        assert cas.K.hyp_connaissance(f) in set(hs), ("G2", f)
            if cas.mode == "attestees_seules":
                n_att += 1
                assert sans
    assert n_sol > 1000 and n_sans > 300 and n_att > 100


def test_tout_certain_pas_d_hypothese_de_connaissance_tranche_2():
    n = 0
    for cas in Q.cas_aleatoires_t2(11, 800, tout_certain=True):
        assert not cas.K.valider(), cas.K.valider()
        try:
            v = Q.vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2)
        except O.MalFormee:
            continue
        for _, _, hs in v.certifiables:
            n += 1
            assert not any(h[1] in Q.NATURES_CONNAISSANCE for h in hs), hs
    assert n > 100


def test_g3_une_substitution_fausse_l_est_encore_sans_les_faits_non_certains():
    """G3 (§ 8 iii) : toute substitution fausse sous K l'est encore sous K privé de ses faits non certains (aucune réfutation ne
    repose sur une connaissance incertaine ; la tranche 2 y ajoute les réfutations par un nom nié et par une distinction)."""
    n = 0
    for cas in Q.cas_aleatoires_t2(20261206, 1500):
        if cas.K.valider():
            continue
        ctx = Q.Ctx2(cas.g, cas.K, cas.LT, cas.LQ)
        try:
            fausses = [s for s in O.substitutions_partielles(cas.g, cas.f)
                       if ctx.ancree(cas.f, s) and ctx.valeur_formule(cas.f, dict(s)) == Q.FAUX]
        except O.MalFormee:
            continue
        if not fausses:
            continue
        K2_ = cas.K.prive_des_non_certains()
        c2 = Q.Ctx2(cas.g, K2_, cas.LT, cas.LQ)
        for s in fausses:
            n += 1
            assert c2.valeur_formule(cas.f, dict(s)) == Q.FAUX, (cas.f, s)
    assert n > 50


# ---------------------------------------------------------------------------------------------------------
# L'export du différentiel (tranche 2)
# ---------------------------------------------------------------------------------------------------------

def test_export_differentiel_tranche_2_relu_sans_desaccord(tmp_path):
    if shutil.which("swipl") is None:
        pytest.skip("swipl absent")
    import differentiel_04 as D
    cas = list(Q.cas_aleatoires_t2(20261206, 150))
    cas += [dataclasses.replace(c, tranche=2) for c in Q.cas_aleatoires_04(20261206, 60)]
    ecrits = D.exporter(cas, str(tmp_path / "e.pl"))
    invalides = sum(1 for c in cas if D.resultat_oracle(c)[0] == "k_invalide")
    assert len(ecrits) + invalides == len(cas) and invalides > 0
    texte = (tmp_path / "e.pl").read_text(encoding="utf-8")
    assert "att(designe(" in texte and "att(alias(" in texte and "exhaustif(designe(" in texte
    assert "k04_diff_cles(" in texte and "'Pâris'-'PARIS'" in texte
    assert D.relire(str(tmp_path / "e.pl"), cas) == 0


def test_pilote_tranche_2_pose_la_table_des_cles_et_mesure_sans_lien():
    import differentiel_04 as D
    assert "k04_diff_cles" in D.PILOTE and "cle_table" in D.PILOTE and "upcase_atom" in D.PILOTE
    assert "ensemble_sans_lien" in D.PILOTE_MESURE and "res_h(" in D.PILOTE


def test_rapport_distingue_l_ecart_de_forme_d_un_lien():
    import differentiel_04 as D
    d = collections.defaultdict(list, cas=["g0", "g1"], ensemble_total=["g0", "g1"], ensemble_ecarts=["g0", "g1"],
                                ordre_total=[], sans_lien_total=["g0", "g1"], sans_lien_ecarts=["g1"])
    texte, echec = D.rapport({"m": d})
    assert echec and "qui subsistent sans le lien" in texte and "1 qui ne tiennent qu'à la forme d'un lien" in texte
