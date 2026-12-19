"""L'oracle de NOYAU 0.4, tranche 2 (individus et noms propres) : tests/oracle/oracle_noyau_04.py (`tranche=2`, `Ctx2`) et le
différentiel tests/oracle/differentiel_04.py (`--tranche 2`).

Les attendus sont écrits d'après docs/NOYAU_0_4.md (§ 6, § 2 INC-5 et INC-6, § 4, § 1.2, § 1.3) et les décisions de la propriétaire
du 06/12, jamais d'après une sortie d'un moteur. Le § 6 est celui arbitré le 14/12 (« Arbitrage de la tranche 2 ») : l'oracle n'a plus de variante de lecture.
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
    assert len(res) >= 8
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
    # désignations non certainement exhaustives : la négation n'est que possible ; la prémisse (autre forme, même clé) n'est que
    # possiblement niée : negation_autre_designation(nom(R,[C])), nature designation, et rien n'est réfuté (G3)
    k3 = K2([att(dsg("fr", "PARIS", "i_troyen")), att(dsg("fr", "PARIS", "i_ville")), prop(exh("fr", "PARIS")),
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


def test_premisse_d_un_nom_est_l_atome_nom_R_C_lu_dans_LT():
    """§ 6 (arbitrage B) : la prémisse d'un appui de nom est l'atome `nom(R,[C])` lu dans LT ; niée de façon certaine par un nom nié
    de même forme d'origine, ou dont la clé touche certainement C ; possiblement (`negation_autre_designation(nom(R,[C]))`) par un
    nom nié dont la clé touche possiblement C (la même clé sous une autre forme, ou un couple relié)."""
    q = ("nom", "x", ["PARIS"])
    meme = G(ent("e1"), nom("n1", "e1", "Paris"), nom("n2", "e1", "Paris"), ("neg", "n2"))
    autre = G(ent("e1"), nom("n1", "e1", "Paris"), nom("n2", "e1", "paris"), ("neg", "n2"))
    k = K2([att(dsg("fr", "PARIS", "i_p"))])                   # désignation non close : la négation d'un nom n'est que possible
    assert vue(k, meme, q).statut == "non_certifiee"            # même forme : certaine
    v = vue(k, autre, q)                                        # autre forme, même clé : possible
    assert v.statut == "etablie_sous_hypotheses" and sorted(contenus(v)) == ["designation_supposee", "negation_autre_designation"]
    # désignation close : K, par ses seuls faits certains, nie la prémisse même d'une autre forme : elle ne certifie rien
    # (le nom niée contre l'atome est certain : valeur (1,1), contradictoire)
    kc = K2([att(dsg("fr", "PARIS", "i_p")), att(exh("fr", "PARIS"))])
    assert vue(kc, meme, q).statut == "contradictoire"
    assert vue(kc, autre, q).statut == "contradictoire"


def test_premisse_niee_par_une_autre_cle_que_k_dit_alias_clos():
    """§ 6 (arbitrage B) : « Jésus ; pas Christ » : K (Jésus = Christ, désignations closes) nie la prémisse `nom(e1,[JESUS])` de
    façon certaine ; la liste ne certifie rien (cas_arbitrage.pl : premisse_k_certain_liste, _atome, _disjonction)."""
    k = K2([att(dsg("fr", "JESUS", "i_j")), att(exh("fr", "JESUS")), att(dsg("fr", "CHRIST", "i_c")), att(exh("fr", "CHRIST")),
            att(ali("i_j", "i_c")), att(dsg("fr", "BARABBAS", "i_b")), att(exh("fr", "BARABBAS"))])
    g = G(ent("e1"), nom("n1", "e1", "jesus"), nom("n2", "e1", "christ"), ("neg", "n2"))
    assert vue(k, g, ("nom", "x", ["JESUS", "BARABBAS"])).statut == "non_certifiee"
    assert vue(k, g, ("nom", "x", ["JESUS"])).statut == "contradictoire"
    assert vue(k, g, ("ou", [("nom", "x", ["JESUS"]), ("nom", "x", ["BARABBAS"])])).statut == "non_certifiee"
    # l'alias seulement proposé : la prémisse n'est que possiblement niée
    kp = K2([att(dsg("fr", "JESUS", "i_j")), att(exh("fr", "JESUS")), att(dsg("fr", "CHRIST", "i_c")), att(exh("fr", "CHRIST")),
             prop(ali("i_j", "i_c")), att(dsg("fr", "BARABBAS", "i_b")), att(exh("fr", "BARABBAS"))])
    v = vue(kp, g, ("nom", "x", ["JESUS", "BARABBAS"]))
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["JESUS"])))) in hyps(v)


def test_premisse_niee_par_un_couple_relie_est_possible():
    """§ 6 (arbitrage B) : un nom nié de clé voisine dont un couple d'individus est relié par des alias quelconques nie
    possiblement la prémisse."""
    k = K2([att(dsg("en", "PARIS", "i5")), att(dsg("en", "CAIN", "i5"))])
    g = G(ent("e1"), nom("n1", "e1", "cain"), nom("n3", "e1", "cain"), ("neg", "n3"))
    v = vue(k, g, ("nom", "x", ["CAIN"]), "en", "en")
    assert v.statut == "non_certifiee"                               # n3 est de même forme que n1 : prémisse CAIN niée de façon certaine
    g = G(ent("e1"), nom("n2", "e1", "paris"), nom("n3", "e1", "cain"), ("neg", "n3"))
    v = vue(k, g, ("nom", "x", ["PARIS"]), "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["PARIS"])))) in hyps(v)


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
    assert vue(k, g, q, "en", "en").statut == "non_certifiee"           # INC-5 (c4473a2) : deux individus sans lien pour un même référent
    v = vue(k, g, q, "en", "en", inc=(1, 2, 3, 4, 6))                  # sans INC-5 : la règle de `meme`, éprouvée seule
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("meme", ("v", "x"), ("v", "y")))) in hyps(v)
    # aucune distinction du tout : meme est vrai sans cette hypothèse
    k0 = K2([att(dsg("en", "DAVID", "i_d")), att(dsg("en", "GOLIATH", "i_g"))])
    assert vue(k0, g, q, "en", "en").statut == "non_certifiee"          # INC-5 : deux désignations supposées, aucun individu relié
    v = vue(k0, g, q, "en", "en", inc=(1, 2, 3, 4, 6))
    assert v.statut == "etablie_sous_hypotheses"
    assert ("hyp", "designation", ("negation_autre_designation", ("meme", ("v", "x"), ("v", "y")))) not in hyps(v)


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


def test_ret_ne_depend_que_du_contenu_de_l_hypothese():
    """§ 6 (arbitrage C) : Ret(A, C, Ks) = {I ∈ Dom(LT,C) : I relié, par des alias quelconques, à un individu de Cibles(LQ,Ks)} ;
    le même pour R1, R2 et « par la clé » ; un Ret vide n'entre dans aucune incompatibilité."""
    k = K2([att(dsg("fr", "PIERRE", "p1")), att(dsg("fr", "PIERRE", "p2")), att(dsg("en", "PETER", "q1")), prop(ali("p1", "q1")),
            att(dsg("fr", "ALPHA", "a"))])
    ctx = Q.Ctx2(G(ent("e1")), k, "fr", "en")
    assert ctx.ret("PIERRE", ("PETER",)) == frozenset({"p1"})       # p2 n'est relié à aucune cible ; l'alias proposé compte
    assert ctx.ret("PIERRE", ("PIERRE",)) == frozenset()            # Cibles(en, PIERRE) est vide
    assert ctx.ret("PIERRE", ("PETER", "ZZZ")) == frozenset({"p1"})
    ctx2 = Q.Ctx2(G(ent("e1")), k, "fr", "fr")
    assert ctx2.ret("PIERRE", ("PIERRE",)) == frozenset({"p1", "p2"})


def test_inc5_meme_occurrence_deux_atomes_de_cles_differentes():
    """§ 6 (arbitrage C) : INC-5 porte sur deux hypothèses d'une même classe, même occurrence comprise : l'assertion « Pierre »
    appuie `nom(x,[ALPHA])` (Ret = {p1}) et `nom(x,[BETA])` (Ret = {p2}), sans individu relié."""
    k = K2([att(dsg("fr", "PIERRE", "p1")), att(dsg("fr", "PIERRE", "p2")), att(dsg("fr", "ALPHA", "a")), att(dsg("fr", "BETA", "b")),
            att(ali("p1", "a")), att(ali("p2", "b"))])
    g = G(ent("e1"), nom("n1", "e1", "pierre"))
    q = ("et", [("nom", "x", ["ALPHA"]), ("nom", "x", ["BETA"])])
    assert vue(k, g, q).statut == "non_certifiee"
    assert vue(k, g, q, inc=(1, 2, 3, 4, 6)).statut == "etablie_sous_hypotheses"      # sans INC-5
    k2 = K2([att(dsg("fr", "PIERRE", "p1")), att(dsg("fr", "ALPHA", "a")), att(dsg("fr", "BETA", "b")), att(ali("p1", "a")),
             att(ali("p1", "b"))])
    assert vue(k2, g, q).statut == "etablie_sous_hypotheses"


def test_inc5_ne_depend_pas_du_lien_cite():
    """§ 6 (arbitrage C) : deux « par la clé » dans une même classe dont K dit les candidats certainement distincts : INC-5 par
    le contenu des hypothèses (cas_arbitrage.pl : inc5_meme_classe)."""
    k = K2([att(dsg("en", "DAVID", "i_david")), att(dsg("en", "GOLIATH", "i_goliath")), att(dst("i_david", "i_goliath"))])
    g = G(ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "goliath"))
    q = ("et", [("nom", "x", ["DAVID"]), ("nom", "x", ["GOLIATH"])])
    assert vue(k, g, q, "en", "en").statut == "non_certifiee"


def test_inc6_intersection_des_composantes_d_alias():
    """§ 6 (arbitrage C) : INC-6, Comp(R) = intersection, sur les hypothèses `designation_supposee` de R, des composantes d'alias
    quelconques de leurs Ret non vides ; incompatible si Comp(A) et Comp(B) sont non vides et forment ensemble une seule composante.
    Éprouvé sur `inc_tranche_2` : par la porte d'entrée, D26 (les noms portés contre les candidats des noms ADMISSIBLES) empêche
    deux classes tenues pour distinctes d'avoir des Ret dans une même composante dès que les appuis sont des noms admissibles, et un
    nom non admissible n'est jamais certifiable (parole d'une source citée, ou prémisse niée) ; voir le rapport."""
    import types
    k = K2([att(ali("i1", "i1b")), att(dsg("fr", "X", "i1")), att(dsg("fr", "X", "i2")), att(dsg("fr", "X", "i1b"))])
    ctx = Q.Ctx2(G(ent("e1")), k, "fr", "fr", inc=(1, 2, 3, 4, 5, 6))
    cand = lambda h, r, ret: types.SimpleNamespace(desig=(("hyp", "designation", ("designation_supposee", h, "X", L(["X"]))), r, frozenset(ret)))
    tenues = [("A", "B")]
    # A suppose {i1, i2} puis {i2}, B suppose {i2} : forcées sur i2 (l'union des Ret n'y suffirait pas)
    assert ctx.inc_tranche_2((cand("a1", "A", {"i1", "i2"}), cand("a2", "A", {"i2"}), cand("a3", "B", {"i2"})), tenues)[0] == "INC-6"
    # A suppose {i1, i2}, B suppose {i2} : A n'est pas forcée
    assert ctx.inc_tranche_2((cand("a1", "A", {"i1", "i2"}), cand("a3", "B", {"i2"})), tenues) is None
    # des individus distincts : deux composantes
    assert ctx.inc_tranche_2((cand("a1", "A", {"i1"}), cand("a3", "B", {"i2"})), tenues) is None
    # deux identifiants d'un même individu (alias) : une seule composante
    assert ctx.inc_tranche_2((cand("a1", "A", {"i1"}), cand("a3", "B", {"i1b"})), tenues)[0] == "INC-6"
    # un Ret vide n'impose rien ; sans classes tenues pour distinctes, INC-6 ne joue pas
    assert ctx.inc_tranche_2((cand("a1", "A", set()), cand("a3", "B", {"i2"})), tenues) is None
    assert ctx.inc_tranche_2((cand("a1", "A", {"i1"}), cand("a3", "B", {"i1b"})), []) is None
    # sans INC-6 (inc sans 6) : rien
    ctx5 = Q.Ctx2(G(ent("e1")), k, "fr", "fr", inc=(1, 2, 3, 4, 5))
    assert ctx5.inc_tranche_2((cand("a1", "A", {"i1"}), cand("a3", "B", {"i1b"})), tenues) is None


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


# ---------------------------------------------------------------------------------------------------------
# B5 : INC-5 et un alias que K réfute (NOYAU_0_4.md, B5, option (b') ; § 6, INC-5) ; l'orientation des alias (revue finale, D1)
# ---------------------------------------------------------------------------------------------------------

def _k_david(*plus):
    return K2([att(dsg("en", "DAVID", "i_david")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_goliath")), *plus])


def _g_david_goliath():
    return G(ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "goliath"))


Q_DAVID_GOLIATH = ("et", [("nom", "x", ["DAVID"]), ("nom", "x", ["GOLIATH"])])


def test_b5_k1_k2_un_alias_que_k_refute_ne_relie_pas_deux_candidats(monkeypatch):
    """B5 (revue finale, cas/q4_non_monotonie.pl). K1 : DAVID clos sur i_david, GOLIATH ouvert, `distincts(i_david, i_goliath)` attesté.
    K2 = K1 + `alias(i_david, i_goliath)` seulement proposé. « David, Goliath » (une entité) : K1 `non_certifiee` ; avant B5, K2 devenait
    `etablie_sous_hypotheses` (un fait que K réfute de façon certaine rendait certifiable ce que son absence ne rendait pas) ; avec B5,
    les deux K donnent `non_certifiee` : les classes d'alias certains de i_david et i_goliath sont reliées par un `distincts` certain."""
    dis = att(dst("i_david", "i_goliath", "bible"))
    ali_p = prop(ali("i_david", "i_goliath"))
    g = _g_david_goliath()
    assert vue(_k_david(dis), g, Q_DAVID_GOLIATH, "en", "en").statut == "non_certifiee"              # K1
    k2 = _k_david(dis, ali_p)
    assert k2.valider() == []
    assert vue(k2, g, Q_DAVID_GOLIATH, "en", "en").statut == "non_certifiee"                         # K2 (B5)
    with monkeypatch.context() as m:                                                                  # sans B5 : l'ancien résultat
        m.setattr(Q.Ctx2, "B5", False)
        assert vue(k2, g, Q_DAVID_GOLIATH, "en", "en").statut == "etablie_sous_hypotheses"
    # sans distinction certaine, l'alias proposé relie bien les deux candidats (une distinction seulement proposée ne compte pas)
    assert vue(_k_david(ali_p), g, Q_DAVID_GOLIATH, "en", "en").statut == "etablie_sous_hypotheses"
    k4 = _k_david(prop(dst("i_david", "i_goliath", "bible")), ali_p)
    assert vue(k4, g, Q_DAVID_GOLIATH, "en", "en").statut == "etablie_sous_hypotheses"
    # sans alias : aucun lien (K0)
    assert vue(_k_david(), g, Q_DAVID_GOLIATH, "en", "en").statut == "non_certifiee"


def test_b5_aux_alias_certains_pres():
    """« les classes d'alias certains de I1 et de I2 ne sont reliées par aucun `distincts` certain » : la distinction peut porter sur des
    alias certains des candidats ; un alias certain relie (INV-K5 interdit alors une distinction certaine entre eux)."""
    g = _g_david_goliath()
    k = _k_david(att(ali("i_goliath", "i_g2")), att(dst("i_david", "i_g2", "bible")), prop(ali("i_david", "i_goliath")))
    assert k.valider() == []
    assert vue(k, g, Q_DAVID_GOLIATH, "en", "en").statut == "non_certifiee"
    k_ok = _k_david(att(ali("i_david", "i_goliath")))                                  # alias certain : relié
    assert vue(k_ok, g, Q_DAVID_GOLIATH, "en", "en").statut == "etablie"


def test_b5_ne_retire_que_des_preuves_et_inc6_ne_change_pas():
    """B5 est monotone (« ne fait que retirer des preuves ») : sur des cas tirés, les substitutions certifiées avec B5 sont parmi celles
    d'avant B5. INC-6 garde les alias quelconques : l'interrupteur B5 ne l'atteint pas."""
    vus = diff = 0
    jeux = list(Q.cas_aleatoires_t2(20261214, 1500)) + list(Q.cas_aleatoires_t2_double_alias(20261214, 600))
    for c in jeux:
        try:
            v1 = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2)
        except (O.MalFormee, Q.KInvalide):
            continue
        Q.Ctx2.B5 = False
        try:
            v0 = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2)
        finally:
            Q.Ctx2.B5 = True
        vus += 1
        assert {sg for _, sg, _ in v1.certifiables} <= {sg for _, sg, _ in v0.certifiables}, c.f
        diff += v1.statut != v0.statut
    assert vus > 1500 and diff >= 1, (vus, diff)


def test_b4_double_alias_les_deux_orientations_d_un_meme_alias(monkeypatch):
    """Revue finale, D1 (cas/b4_double_alias.pl) : `alias(i_a, i_b)` ET `alias(i_b, i_a)` tous deux proposés, `distincts` attesté dans l'un ou
    l'autre sens : K est valide, la preuve de CAIN depuis ABEL est incompatible (B4, quelle que soit l'orientation) : `non_certifiee` ;
    sans distinction, `etablie_sous_hypotheses`."""
    es = [att(dsg("en", "ABEL", "i_b")), att(exh("en", "ABEL")), att(dsg("en", "CAIN", "i_a")), att(exh("en", "CAIN")),
          prop(ali("i_a", "i_b")), prop(ali("i_b", "i_a"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    q = ("nom", "x", ["CAIN"])
    assert vue(K2(es), g, q, "en", "en").statut == "etablie_sous_hypotheses"
    for d in (att(dst("i_a", "i_b")), att(dst("i_b", "i_a"))):
        k = K2(es + [d])
        assert k.valider() == []
        assert vue(k, g, q, "en", "en").statut == "non_certifiee"
        with monkeypatch.context() as m:
            m.setattr(Q.Ctx2, "inc4_viole", Q.Ctx.inc4_viole)
            assert vue(k, g, q, "en", "en").statut == "etablie_sous_hypotheses"        # c'est B4 qui l'écarte


def test_generateur_double_alias_tire_les_deux_orientations_et_est_deterministe():
    a = list(Q.cas_aleatoires_t2_double_alias(20261214, 120))
    b = list(Q.cas_aleatoires_t2_double_alias(20261214, 120))
    assert [(c.f, sorted(map(repr, c.K.fond))) for c in a] == [(c.f, sorted(map(repr, c.K.fond))) for c in b]
    doubles = [c for c in a if ("ia", "ib") in c.K.ind_alias and ("ib", "ia") in c.K.ind_alias]
    assert len(doubles) >= 60, len(doubles)
    assert any(("ia", "ib", "bible") in c.K.ind_distincts for c in doubles) and any(("ib", "ia", "bible") in c.K.ind_distincts for c in doubles)
    assert all(c.K.valider_individus() == [] for c in a)                      # les K sont valides : les moteurs les reçoivent
    n_b4 = 0
    for c in a:
        v = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2)
        with pytest.MonkeyPatch.context() as m:
            m.setattr(Q.Ctx2, "inc4_viole", Q.Ctx.inc4_viole)
            n_b4 += Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2).statut != v.statut
    assert n_b4 >= 3, n_b4


def test_ordre_des_preconditions_inv_k5_puis_inv_x1_temoin_premier_dans_l_ordre_standard():
    """§ 6 : « INV-K5 se contrôle d'abord, puis INV-X1 ; un K qui viole les deux lève l'erreur d'INV-K5 ; dans chacune, le témoin est le
    premier dans l'ordre standard des termes »."""
    import differentiel_04 as D
    es = [att(dsg("fr", "A", "i_a")), prop(dsg("fr", "A", "i_z")), att(exh("fr", "A")),
          att(dsg("fr", "B", "i2")), att(ali("i2", "i1")), att(dst("i9", "i2")), att(ali("i9", "i2")), att(dst("i1", "i2"))]
    k = K2(es)
    kinds = {e[0] for e in k.valider()}
    assert kinds == {"INV-K5", "INV-X1"}
    g = G(ent("e1"), nom("n1", "e1", "a"))
    c = Q.Cas04(g, k, ("nom", "x", ["A"]), "fr", "fr", "complet", False, k, tranche=2)
    assert D.temoin_refus(c) == ("k_invalide", ("inv_k5", "i1", "i2"))        # inv_k5(i1,i2) < inv_k5(i9,i2) ; INV-X1 écarté


def test_inv_x1_des_designations_temoin_premier_dans_l_ordre_standard():
    """INV-X1 des désignations est une précondition de K (§ 6, 398d4ee) : les moteurs lèvent `k_invalide(inv_x1(L, Cle, I))`. Le témoin de
    l'oracle : (L, Cle, I), I un `designe` visible non attesté de la clé d'un `exhaustif` attesté ; le premier dans l'ordre standard."""
    import differentiel_04 as D
    es = [att(dsg("fr", "A", "i_a")), cont(dsg("fr", "A", "i_z")), prop(dsg("fr", "A", "i_c")), post("c", dsg("fr", "A", "i_m")),
          att(exh("fr", "A"))]
    k = K2(es)
    assert [e for e in k.valider() if e[0] == "INV-X1"] == [("INV-X1", "fr", "A", "i_c"), ("INV-X1", "fr", "A", "i_m"),
                                                            ("INV-X1", "fr", "A", "i_z")]
    g = G(ent("e1"), nom("n1", "e1", "a"))
    with pytest.raises(Q.KInvalide):
        vue(k, g, ("nom", "x", ["A"]))
    c = Q.Cas04(g, k, ("nom", "x", ["A"]), "fr", "fr", "complet", False, k, tranche=2)
    assert D.temoin_refus(c) == ("k_invalide", ("inv_x1", "fr", "A", "i_c"))
    # un exhaustif postulé ou proposé peut avoir des membres non attestés (une clôture : la liste est complète) ; un exhaustif attesté, non
    for marque in (lambda f: post("c", f), prop):
        assert not K2([att(dsg("fr", "A", "i_a")), prop(dsg("fr", "A", "i_z")), marque(exh("fr", "A"))]).valider()
    k5 = K2([att(dsg("fr", "A", "i1")), att(dsg("fr", "B", "i2")), att(ali("i1", "i2")), att(dst("i1", "i2"))])
    c5 = Q.Cas04(g, k5, ("nom", "x", ["B"]), "fr", "fr", "complet", False, k5, tranche=2)
    assert D.temoin_refus(c5) == ("k_invalide", ("inv_k5", "i1", "i2"))
    ok = Q.Cas04(g, K2([att(dsg("fr", "A", "i1"))]), ("nom", "x", ["A"]), "fr", "fr", "complet", False, None, tranche=2)
    assert D.temoin_refus(ok) is None


def test_export_des_refus_de_k_invalide(tmp_path):
    """La différentielle envoie aussi les K refusés, à part : `attendu(k_invalide(Témoin), [])` ; le refus des deux côtés est un accord, un
    moteur qui conclut une divergence (pilote : statut_egal/2 ; INV-X1 : même témoin)."""
    import differentiel_04 as D
    cas = D.cas_refus_inv_x1()
    assert len(cas) >= 3 and all(D.temoin_refus(c) for c in cas)
    ecrits = D.exporter_refus(cas + [Q.Cas04(cas[0].g, K2([att(dsg("fr", "A", "i1"))]), ("nom", "x", ["A"]), "fr", "fr", "complet", False, None,
                                              tranche=2)], str(tmp_path / "r.pl"))
    assert len(ecrits) == len(cas)                                # un K accepté n'y figure pas
    texte = (tmp_path / "r.pl").read_text(encoding="utf-8")
    assert texte.count("attendu(k_invalide(inv_x1(") == len(cas)
    assert "statut_egal(k_invalide(A), k_invalide(B))" in D.PILOTE_MESURE


def test_inc1_ne_vise_que_le_sens_temoin_pas_l_individu_temoin():
    """§ 2, INC-1 : « le même sens témoin S0 » : un SENS ; § 6 : « INC-1 ne vise pas » l'individu témoin I0 de
    `designation(C, I0, Chaines)`, le plus petit individu de Dom(LT, C). Une même assertion appuie `nom(x,[JESUS])` (R1) et
    `nom(y,[PETER])` (R2 : une chaîne, depuis b seulement) : chaque lien garde son témoin."""
    k = K2([att(dsg("fr", "JESUS", "a")), att(dsg("fr", "JESUS", "b")), att(exh("fr", "JESUS")), att(dsg("fr", "PETER", "b"))])
    g = G(ent("e1"), nom("n1", "e1", "jesus"))
    q = ("et", [("nom", "x", ["JESUS"]), ("nom", "y", ["PETER"]), ("meme", "x", "y")])
    v = vue(k, g, q)
    assert v.statut == "etablie_sous_hypotheses"
    liens = sorted(j[3][4] for j in v.preuves[0][3] if j[3] != "contrainte")
    assert [l[0] for l in liens] == ["designation", "designation_chaine"]
    assert liens[0][2] == "a"                                     # I0 : le plus petit de Dom, sans lien avec le départ de la chaîne de y


# ---------------------------------------------------------------------------------------------------------
# L'arbitrage de la tranche 2 (docs/NOYAU_0_4.md, « Arbitrage de la tranche 2 » ; cas_arbitrage.pl de l'architecte formel)
# ---------------------------------------------------------------------------------------------------------

def test_arbitrage_A_une_liste_de_cles_est_une_disjonction():
    """A : la négation de `nom(X, Ks)` demande que CHAQUE clé soit touchée ; `nom(X,[K1,K2])` et `ou([nom(X,[K1]), nom(X,[K2])])` ont
    le même statut (cas d24_paul_pas_pierre, liste_david_pas_goliath, disjonction_david_pas_goliath, k_vide_deux_pas_trois)."""
    kc = K2([])
    g = G(ent("e1"), nom("n1", "e1", "paul"), nom("n2", "e1", "pierre"), ("neg", "n2"))
    a = vue(kc, g, ("nom", "x", ["PIERRE", "PAUL"]), "fr", "fr")
    b = vue(kc, g, ("ou", [("nom", "x", ["PIERRE"]), ("nom", "x", ["PAUL"])]), "fr", "fr")
    assert a.statut == b.statut == "etablie_sous_hypotheses"
    assert hyps(a) == hyps(b) == (("hyp", "designation", ("designation_supposee", "n1", "PAUL", L(["PAUL"]))),)     # l'appui passe par PAUL : [Kq]
    # K vide, « 3 » nié, « 2 » affirmé : liste [DEUX, TROIS] : seule hypothèse, designation_supposee(n2, DEUX, [DEUX, TROIS]) : la
    # négation de TROIS ne touche pas DEUX, qui n'est touchée par rien ; pas de negation_autre_designation sur l'atome entier
    g = G(ent("e1"), nom("n1", "e1", "trois"), ("neg", "n1"), nom("n2", "e1", "deux"))
    v = vue(K2([]), g, ("nom", "y", ["DEUX", "TROIS"]), "en", "en")
    assert v.statut == "etablie_sous_hypotheses"
    assert hyps(v) == (("hyp", "designation", ("designation_supposee", "n2", "DEUX", L(["DEUX"]))),)
    # deux clés possiblement touchées (chacune niée) : la négation de la liste est possible
    g = G(ent("e1"), nom("n0", "e1", "deux"), nom("n1", "e1", "trois"), ("neg", "n1"), nom("n2", "e1", "deux"), ("neg", "n2"))
    # la même forme niée conteste la prémisse de « deux » : non certifiée
    assert vue(K2([]), g, ("nom", "y", ["DEUX", "TROIS"]), "en", "en").statut == "non_certifiee"


def test_arbitrage_A_negation_certaine_d_une_liste_demande_chaque_cle():
    """A : « pas Jésus ; pas Pierre » nie `nom(x,[CHRIST, PIERRE])` quand K clôt chaque clé : chaque clé certainement touchée, par
    plusieurs noms niés ; un seul nom nié ne nie pas la liste."""
    g2 = G(ent("e1"), nom("n1", "e1", "jesus"), ("neg", "n1"), nom("n2", "e1", "pierre"), ("neg", "n2"))
    assert vue(K2(K_NEG), g2, ("nom", "x", ["CHRIST", "PIERRE"])).statut == "ecartee"
    g1 = G(ent("e1"), nom("n1", "e1", "jesus"), ("neg", "n1"))
    assert vue(K2(K_NEG), g1, ("nom", "x", ["CHRIST", "PIERRE"])).statut == "inconnue"


def test_arbitrage_E2_attestees_seules_une_cle_qui_perd_un_designe_perd_son_exhaustif():
    """E2 / O7 : en `attestees_seules`, une clé dont un `designe` est retiré garde ses `designe` certains et n'a aucun
    `exhaustif(designe)` visible (INV-K4 étendu) ; la clôture postulée sur {i_a, i_b}, i_b seulement proposé, ne vaut pas pour {i_a}
    (cas cloture_postulee_complet et cloture_postulee_attestees_seules)."""
    es = [post("conv_jean", exh("fr", "JEAN")), att(dsg("fr", "JEAN", "i_a")), prop(dsg("fr", "JEAN", "i_b")),
          att(dsg("en", "JOHN", "i_x")), att(exh("en", "JOHN")), att(ali("i_a", "i_x"))]
    g = G(ent("e1"), nom("n1", "e1", "jean"))
    q = ("nom", "x", ["JOHN"])
    kc = K2(es)
    vc = vue(kc, g, q, "fr", "en")
    assert vc.statut == "etablie_sous_hypotheses"                    # R2 : i_b n'a pas de chaîne
    ka = K2(es, "attestees_seules")
    assert ("exhaustif", ("designe", "fr", "JEAN")) not in ka.fond and not ka.exh_designe_certain("fr", "JEAN")
    assert ka.dom("fr", "JEAN") == frozenset({"i_a"}) and ka.exh_designe_certain("en", "JOHN")      # JOHN garde le sien
    assert ka.ind_retenu == frozenset({("fr", "JEAN")}) and not ka.valider()
    va = vue(ka, g, q, "fr", "en")
    # Q-A2 (a), 19/12 : (b2) vaut sur un texte sans négation et un K sans alias non certain visible en `complet` ; ce K n'a qu'un alias
    # attesté (i_a, i_x), aucun alias proposé : dans le domaine, aucune garde nécessaire (contre-modèle hors domaine : cf3_03, ksa_cas.pl)
    assert va.statut == "etablie_sous_hypotheses"                    # jamais plus fort qu'en complet (propriété (b2), dans son domaine)
    assert contenus(va) == ["designation_supposee"] and not any(h[1] in Q.NATURES_CONNAISSANCE for h in hyps(va))


def test_arbitrage_E2_inv_k4_etendu_valide():
    """INV-K4 étendu : un K qui déclare une clé retenue avec un `exhaustif(designe)` ou un `designe` non certain est invalide."""
    k2 = K2([att(dsg("fr", "A", "i1")), post("c", exh("fr", "A"))])
    mauvais = Q.K04(k2.sens, k2.sous, k2.inclus, k2.exhaustif, k2.fond, k2.concepts, ind_designe=k2.ind_designe, ind_exh=k2.ind_exh,
                    ind_retenu={("fr", "A")}, cles_table={})
    assert [e[0] for e in mauvais.valider()] == ["retenu_avec_exhaustif"]
    k3 = K2([att(dsg("fr", "A", "i1")), prop(dsg("fr", "A", "i2"))])
    mauvais = Q.K04(k3.sens, k3.sous, k3.inclus, k3.exhaustif, k3.fond, k3.concepts, ind_designe=k3.ind_designe, ind_retenu={("fr", "A")},
                    cles_table={})
    assert [e[0] for e in mauvais.valider()] == ["retenu_avec_designe"]


def test_arbitrage_O6_distinction_supposee_a_quatre_arguments_en_tranche_1():
    """O6 / § 2 : `distinction_supposee(X, Y, N1, N2)` aussi en tranche 1 (le K sans individu, les noms de 0.3)."""
    g = G(ent("e1"), nom("n1", "e1", "tobie"), ent("e2"), nom("n2", "e2", "abel"))
    q = ("et", [("nom", "x", ["TOBIE"]), ("nom", "y", ["ABEL"]), ("distincts", "x", "y")])
    k = Q.construire_k([], "complet", "t1")
    v = Q.vue(g, k, q, "fr", "fr", tranche=1)
    hs = [h for _, _, hh in v.certifiables for h in hh if h[1] == "identite"]
    assert hs == [("hyp", "identite", ("distinction_supposee", ("v", "x"), ("v", "y"), L(["TOBIE"]), L(["ABEL"])))], v.statut


def test_arbitrage_pas_d_alias_nomme_dans_le_sens_du_pas():
    """§ 6 : un pas (A, B) se nomme `alias(A, B)` si ce fait est certain, sinon `alias(B, A)` s'il est certain, sinon celui des deux qui
    existe, en commençant par `alias(A, B)` : les deux orientations peuvent avoir deux fondements."""
    k = K2([att(dsg("fr", "X", "a")), att(dsg("fr", "Y", "b")), prop(ali("a", "b")), att(ali("b", "a"))])
    ar = k.aretes_alias()
    assert ar["a"] == [("b", ("alias", "b", "a"))] and ar["b"] == [("a", ("alias", "b", "a"))]      # le certain dans les deux sens
    k = K2([att(dsg("fr", "X", "a")), att(dsg("fr", "Y", "b")), prop(ali("a", "b")), cont(ali("b", "a"))])
    ar = k.aretes_alias()
    assert ar["a"] == [("b", ("alias", "a", "b"))] and ar["b"] == [("a", ("alias", "b", "a"))]      # sinon celui qu'on parcourt


# ---------------------------------------------------------------------------------------------------------
# L'arbitrage, suite (cas_arbitrage_2.pl) : la liste est exactement la disjonction ; INC-6 étendue
# ---------------------------------------------------------------------------------------------------------

K_TU = [att(dsg("fr", "TROIS", "i3")), att(exh("fr", "TROIS")), att(dsg("en", "UN", "i3")), post("p_exh", exh("en", "UN"))]


def test_suite_a1_l_appui_passe_par_une_cle_touchee_possiblement():
    """a1_liste_trois_un : « pas Trois ; Un » : le seul appui passe par TROIS (Dom(fr) = {i3} = Dom(en, UN)), possiblement touchée par le
    nom nié (C' = Kq) : `negation_autre_designation(nom(e2,[TROIS]))` ; la liste et la disjonction ont le même statut et les mêmes
    hypothèses."""
    g = G(ent("e2"), nom("n21", "e2", "trois"), ("neg", "n21"), nom("n22", "e2", "un"))
    liste = vue(K2(K_TU), g, ("nom", "x", ["TROIS", "UN"]), "en", "fr")
    disj = vue(K2(K_TU), g, ("ou", [("nom", "x", ["TROIS"]), ("nom", "x", ["UN"])]), "en", "fr")
    assert liste.statut == disj.statut == "etablie_sous_hypotheses"
    attendu = (("hyp", "designation", ("negation_autre_designation", ("nom", "e2", L(["TROIS"])))),)
    assert hyps(liste) == hyps(disj) == attendu


def test_suite_a2_paul_qui_n_est_pas_pierre_est_etablie_sans_hypothese():
    """a2 : une négation qui ne touche aucune clé d'appui ne retire rien : « Paul, qui n'est pas Pierre » est `etablie` par PAUL (K de
    convention : un individu `cle(C)` par clé, désignation exhaustive par postulat)."""
    k = K2([post("c", dsg("fr", c, "cle_" + c)) for c in ("PAUL", "PIERRE")] + [post("c", exh("fr", c)) for c in ("PAUL", "PIERRE")])
    g = G(ent("e1"), nom("n1", "e1", "paul"), nom("n2", "e1", "pierre"), ("neg", "n2"))
    for q in (("nom", "x", ["PIERRE", "PAUL"]), ("ou", [("nom", "x", ["PIERRE"]), ("nom", "x", ["PAUL"])])):
        v = vue(k, g, q)
        assert v.statut == "etablie" and not hyps(v), q


def test_suite_a3_un_couple_relie_suffit_dans_une_meme_cle():
    """a3 : « Simon ; pas Ermite » : Pierre désigne deux individus, l'apôtre (Simon) et l'ermite ; l'appui passe par PIERRE, que le nom
    nié ERMITE touche possiblement (un couple relié : (i_er, i_er)), alors même que Dom(PIERRE) ≠ Dom(ERMITE)."""
    k = K2([att(dsg("fr", "PIERRE", "i_ap")), att(dsg("fr", "PIERRE", "i_er")), att(exh("fr", "PIERRE")),
            att(dsg("fr", "SIMON", "i_ap")), att(exh("fr", "SIMON")), att(dsg("fr", "ERMITE", "i_er")), att(exh("fr", "ERMITE")),
            att(dsg("fr", "B", "i_b")), att(exh("fr", "B"))])
    g = G(ent("e1"), nom("n1", "e1", "simon"), nom("n2", "e1", "ermite"), ("neg", "n2"))
    liste = vue(k, g, ("nom", "x", ["PIERRE", "B"]))
    disj = vue(k, g, ("ou", [("nom", "x", ["PIERRE"]), ("nom", "x", ["B"])]))
    assert liste.statut == disj.statut == "etablie_sous_hypotheses"
    attendu = (("hyp", "designation", ("negation_autre_designation", ("nom", "e1", L(["PIERRE"])))),)
    assert hyps(liste) == hyps(disj) == attendu


G_SAUL = G(ent("e1"), nom("n1", "e1", "david"), nom("n2", "e1", "Saul"), nom("n3", "e1", "saul"), ("neg", "n3"),
           ent("e2"), nom("n4", "e2", "goliath"), nom("n5", "e2", "Saul"), nom("n6", "e2", "saul"), ("neg", "n6"))
K_SAUL = [att(dsg("en", "DAVID", "i_d")), att(exh("en", "DAVID")), att(dsg("en", "GOLIATH", "i_g")), att(exh("en", "GOLIATH")),
          att(dst("i_d", "i_g")), att(dsg("en", "SAUL", "i_s"))]


def test_suite_d1_inc6_atteignable_par_un_nom_possiblement_conteste():
    """d1_inc6_atteignable : « Saul » est possiblement contesté (« saul » nié, même clé, autre forme) : il certifie, sans être
    admissible (D50). David et Goliath sont documentairement distincts (D26 contre les seuls noms admissibles : SAUL, porté des deux
    côtés, ne bloque pas) ; les deux classes sont supposées désigner i_s : INC-6, non_certifiee."""
    q = ("et", [("nom", "x", ["SAUL"]), ("nom", "y", ["SAUL"]), ("distincts", "x", "y")])
    k = K2(K_SAUL)
    assert vue(k, G_SAUL, q, "en", "en").statut == "non_certifiee"
    assert vue(k, G_SAUL, q, "en", "en", inc=(1, 2, 3, 4, 5)).statut == "etablie_sous_hypotheses"        # sans INC-6
    # témoins : sans la contrainte, aucune incompatibilité ; la distinction documentaire seule, sans les noms contestés, est établie
    assert vue(k, G_SAUL, ("et", [("nom", "x", ["SAUL"]), ("nom", "y", ["SAUL"])]), "en", "en").statut == "etablie_sous_hypotheses"
    v = vue(k, G_SAUL, ("et", [("nom", "x", ["DAVID"]), ("nom", "y", ["GOLIATH"]), ("distincts", "x", "y")]), "en", "en")
    assert v.statut == "etablie" and not hyps(v)
    c = Q.Ctx2(G_SAUL, k, "en", "en")
    r1 = Q.O.representant(G_SAUL, "e1")
    assert c.noms_adm(r1) == {"DAVID"} and c.contestee(r1, "SAUL", "Saul")        # SAUL : possiblement contesté, non admissible


def test_suite_d1b_identite_close_et_distinction_du_texte():
    """d1b : K dit (attesté, clos) qu'un seul individu s'appelle Saul ; le texte en distingue deux (`distinct/2`) : jamais `etablie`
    (INC-6 sur toute contrainte `distincts`, quel que soit son fondement, et sur les appuis de désignation close)."""
    k = K2([att(dsg("en", "SAUL", "i_s")), att(exh("en", "SAUL"))])
    g = G(ent("e1"), nom("n1", "e1", "saul"), ent("e2"), nom("n2", "e2", "saul"), ("distinct", "e1", "e2"))
    q = ("et", [("nom", "x", ["SAUL"]), ("nom", "y", ["SAUL"]), ("distincts", "x", "y")])
    assert vue(k, g, q, "en", "en").statut == "non_certifiee"
    assert vue(k, g, q, "en", "en", inc=(1, 2, 3, 4, 5)).statut == "etablie"                # sans INC-6 : la distinction du texte seule


def test_suite_par_la_cle_exclu_des_qu_une_designation_est_certainement_exhaustive():
    """D4 : « par la clé » est exclu dès qu'une des deux désignations est certainement exhaustive, vide ou non."""
    g = G(ent("e1"), nom("n1", "e1", "tobie"))
    q = ("nom", "x", ["TOBIE"])
    assert vue(K2([att(dsg("fr", "ABEL", "i_a"))]), g, q).statut == "etablie_sous_hypotheses"        # ni l'une ni l'autre
    assert vue(K2([att(exh("fr", "TOBIE"))]), g, q).statut == "inconnue"                           # exhaustive et vide : exclu
    assert vue(K2([att(exh("en", "TOBIE"))]), g, q, "fr", "en").statut == "inconnue"                # côté LQ
    assert vue(K2([prop(exh("fr", "TOBIE"))]), g, q).statut == "etablie_sous_hypotheses"            # proposée = absente


def test_suite_inc4_sur_l_appui_par_une_cle():
    """INC-4 : l'appui par Kq cite `nom(X,[Kq])` : si le fait proposé d'une de ses hypothèses de connaissance, tenu pour certain, rend
    la négation de Kq certaine, la preuve n'est pas certifiable. Ici `designe(fr, CHRIST, i_c)` (proposé) clôt, une fois promu,
    Dom(CHRIST) = Dom(ERMITE) = {i_c} : « Barabbas ; pas Ermite » touche alors certainement CHRIST."""
    k = K2([att(dsg("fr", "BARABBAS", "i_b")), att(ali("i_b", "i_c")), prop(dsg("fr", "CHRIST", "i_c")), post("c", exh("fr", "CHRIST")),
            att(dsg("fr", "ERMITE", "i_c")), att(exh("fr", "ERMITE"))])
    g = G(ent("e1"), nom("n1", "e1", "barabbas"), nom("n2", "e1", "ermite"), ("neg", "n2"))
    q = ("nom", "x", ["CHRIST"])
    assert vue(k, g, q).statut == "non_certifiee"
    assert vue(k, g, q, inc=(1, 2, 3, 5, 6)).statut == "etablie_sous_hypotheses"                # sans INC-4


# ---------------------------------------------------------------------------------------------------------
# B4 : INC-4 étendue aux connaissances de la tranche 2 (NOYAU_0_4.md, « Tranche 2 après la revue sémantique »)
# ---------------------------------------------------------------------------------------------------------

def sans_b4(monkeypatch):
    """L'oracle sans B4 (INC-4 de la tranche 1 seule) : isole l'effet de B4 des autres incompatibilités."""
    monkeypatch.setattr(Q.Ctx2, "inc4_viole", Q.Ctx.inc4_viole)


def test_b4_exemple_de_la_revue_alias_propose_entre_deux_individus_certainement_distincts(monkeypatch):
    """B4 : « On tient pour certains les faits des hypothèses connaissance(…) d'une preuve. K doit alors rester conforme à INV-K5 […]
    un alias ABEL vers CAÏN seulement proposé, alors que K atteste distincts entre les deux. La preuve restait
    etablie_sous_hypotheses » : elle est désormais incompatible (INC-4), `non_certifiee` puisqu'elle est la seule."""
    base = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), prop(ali("i_a", "i_c")), att(dst("i_a", "i_c"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    q = ("nom", "x", ["CAIN"])
    assert K2(base).valider() == []                                  # K est valide : l'alias n'est que proposé
    assert vue(K2(base), g, q).statut == "non_certifiee"
    sans_b4(monkeypatch)
    v = vue(K2(base), g, q)                                          # sans B4, l'ancien résultat
    assert v.statut == "etablie_sous_hypotheses"
    assert "connaissance_non_attestee" in [h[1] for h in hyps(v)]


@pytest.mark.parametrize("alias, dist", [
    (prop(ali("i_c", "i_a")), att(dst("i_a", "i_c"))),               # l'alias proposé, dans l'autre sens
    (prop(ali("i_a", "i_c")), att(dst("i_c", "i_a"))),               # la distinction, dans l'autre sens
    (cont(ali("i_a", "i_c")), att(dst("i_a", "i_c"))),               # un alias contesté (même traitement qu'un proposé)
    (prop(ali("i_a", "i_c")), post("c", dst("i_a", "i_c"))),         # une distinction postulée est certaine
])
def test_b4_orientations_et_fondement_de_l_alias(alias, dist):
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), alias, dist]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    assert K2(es).valider() == []
    assert vue(K2(es), g, ("nom", "x", ["CAIN"])).statut == "non_certifiee"


def test_b4_la_cloture_par_alias_est_celle_de_d33():
    """INV-K5 vaut aux alias certains PRÈS (alias clos : réflexif, symétrique, transitif, D33) : l'alias proposé (i_x, i_c) relie, avec
    l'alias certain (i_a, i_x), i_a et i_c, que K tient pour distincts."""
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), att(ali("i_a", "i_x")), prop(ali("i_c", "i_x")),
          att(dst("i_a", "i_c"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    assert K2(es).valider() == []
    assert vue(K2(es), g, ("nom", "x", ["CAIN"])).statut == "non_certifiee"


def test_b4_seule_la_distinction_certaine_compte():
    """« les faits des hypothèses connaissance(…) » sont tenus pour certains ; les autres faits non certains de K le restent : une
    distinction seulement proposée ou contestée n'est pas une distinction certaine (INV-K5 : « certainement distincts »)."""
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    for dist in (prop(dst("i_a", "i_c")), cont(dst("i_a", "i_c"))):
        es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), prop(ali("i_a", "i_c")), dist]
        v = vue(K2(es), g, ("nom", "x", ["CAIN"]))
        assert v.statut == "etablie_sous_hypotheses"
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), prop(ali("i_a", "i_c"))]       # aucune distinction
    assert vue(K2(es), g, ("nom", "x", ["CAIN"])).statut == "etablie_sous_hypotheses"


def test_b4_ne_tient_pour_certains_que_les_faits_de_la_preuve():
    """Un autre alias proposé, qui violerait INV-K5 s'il était tenu pour certain, mais que la preuve ne cite pas, ne l'incompatibilise pas."""
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "DAN", "i_d")), att(dsg("fr", "CAIN", "i_c")),
          prop(ali("i_a", "i_d")), prop(ali("i_a", "i_c")), att(dst("i_a", "i_c"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    v = vue(K2(es), g, ("nom", "x", ["DAN"]))
    assert v.statut == "etablie_sous_hypotheses"
    cites = [h[2][1] for h in hyps(v) if h[2][0] == "connaissance"]
    assert cites == [("alias", "i_a", "i_d")]
    assert vue(K2(es), g, ("nom", "x", ["CAIN"])).statut == "non_certifiee"                      # celle-ci, elle, est citée


def test_b4_une_autre_preuve_reste_possible():
    """INC-4 écarte une COMBINAISON d'appuis : la classe porte deux noms, `abel` (alias proposé vers CAIN, qui viole INV-K5) et `kain`
    (alias proposé vers CAIN, sans conflit). La preuve par `kain` subsiste : `etablie_sous_hypotheses`, par l'alias de kain."""
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "KAIN", "i_k")), att(dsg("fr", "CAIN", "i_c")),
          prop(ali("i_a", "i_c")), prop(ali("i_k", "i_c")), att(dst("i_a", "i_c"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"), nom("n2", "e1", "kain"))
    v = vue(K2(es), g, ("nom", "x", ["CAIN"]))
    assert v.statut == "etablie_sous_hypotheses"
    assert all(("alias", "i_a", "i_c") not in [h[2][1] for h in hs if h[2][0] == "connaissance"] for _, _, hs in v.certifiables)
    assert any(("alias", "i_k", "i_c") in [h[2][1] for h in hs if h[2][0] == "connaissance"] for _, _, hs in v.certifiables)


def test_b4_n_existe_qu_en_tranche_2_et_l_interrupteur_4_le_coupe():
    """`inc` sans 4 désactive B4 avec le reste d'INC-4 (interrupteur de diagnostic)."""
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), prop(ali("i_a", "i_c")), att(dst("i_a", "i_c"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    q = ("nom", "x", ["CAIN"])
    assert vue(K2(es), g, q, inc=(1, 2, 3, 5, 6)).statut == "etablie_sous_hypotheses"
    assert vue(K2(es), g, q, inc=(1, 2, 3, 4, 5, 6)).statut == "non_certifiee"


def test_b4_attestees_seules_n_a_aucune_hypothese_donc_aucun_effet():
    """En `attestees_seules`, l'alias proposé n'est pas visible : pas de chaîne, pas de preuve, donc pas de B4 (inconnue)."""
    es = [att(dsg("fr", "ABEL", "i_a")), att(dsg("fr", "CAIN", "i_c")), prop(ali("i_a", "i_c")), att(dst("i_a", "i_c"))]
    g = G(ent("e1"), nom("n1", "e1", "abel"))
    assert vue(K2(es, "attestees_seules"), g, ("nom", "x", ["CAIN"])).statut == "inconnue"


def test_b4_propriete_sur_les_cas_aleatoires_et_couverture(monkeypatch):
    """Propriété (B4) : pour toute solution certifiable, tenir pour certains les faits de ses hypothèses `connaissance(…)` garde K conforme à
    INV-K5 ; et le générateur éprouve B4 (au moins un cas change de vue quand on l'ôte). Graine fixe."""
    changes, vus = 0, 0
    for c in Q.cas_aleatoires_t2(20261214, 3000):
        try:
            v = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2)
        except (O.MalFormee, Q.KInvalide):
            continue
        vus += 1
        for _, _, hs in v.certifiables:
            faits = [h[2][1] for h in hs if h[2][0] == "connaissance"]
            assert c.K.avec_certains(faits).inv_k5_violes() == [], (faits, c.f)
        with monkeypatch.context() as m:
            m.setattr(Q.Ctx2, "inc4_viole", Q.Ctx.inc4_viole)
            v0 = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, tranche=2)
        if (v0.statut, sorted(map(repr, v0.certifiables))) != (v.statut, sorted(map(repr, v.certifiables))):
            changes += 1
            assert v0.statut in ("etablie", "etablie_sous_hypotheses") or v0.certifiables      # B4 n'ôte que des preuves
    assert vus > 2500 and changes >= 1, (vus, changes)


def test_suite_inc5_etendue_aux_designations_closes():
    """INC-5 (c4473a2) : deux appuis de nom d'une même classe dont des désignations CLOSES visent deux individus sans lien ne sont
    plus `etablie` : K dit que Pierre est i_p et David i_d, le texte dit que c'est le même référent."""
    k = K2([att(dsg("fr", "PIERRE", "i_p")), att(exh("fr", "PIERRE")), att(dsg("fr", "DAVID", "i_d")), att(exh("fr", "DAVID"))])
    g = G(ent("e1"), nom("n1", "e1", "pierre"), nom("n2", "e1", "david"))
    q = ("et", [("nom", "x", ["PIERRE"]), ("nom", "x", ["DAVID"])])
    assert vue(k, g, q).statut == "non_certifiee"
    assert vue(k, g, q, inc=(1, 2, 3, 4, 6)).statut == "etablie"                          # sans INC-5
    k2 = K2([att(dsg("fr", "PIERRE", "i_p")), att(exh("fr", "PIERRE")), att(dsg("fr", "DAVID", "i_d")), att(exh("fr", "DAVID")),
             att(ali("i_p", "i_d"))])
    assert vue(k2, g, q).statut == "etablie"                                               # un alias relie les individus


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
    # K complet : l'alias proposé (i_c, i_j) est une hypothèse de connaissance, mais K atteste `distincts(i_j, i_c)` : B4 (INC-4 étendue,
    # NOYAU_0_4.md, « Tranche 2 après la revue sémantique ») : tenu pour certain, cet alias violerait INV-K5 ; la preuve est incompatible,
    # `non_certifiee` puisqu'elle est la seule. (Avant B4, ce test attendait `etablie_sous_hypotheses` : c'est l'exemple de la revue.)
    v = vue(K2(es), g, ("nom", "x", ["CHRIST"]), "fr", "en")
    assert v.statut == "non_certifiee"
    # Sans la distinction certaine, l'alias proposé reste une simple hypothèse de connaissance.
    es_sans = [e for e in es if e != att(dst("i_j", "i_c"))]
    v = vue(K2(es_sans), g, ("nom", "x", ["CHRIST"]), "fr", "en")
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
    hypothèses de désignation, la négation d'un nom (certaine et possible), la distinction documentaire, `distinction_supposee`, INC-5 (le
    statut change quand on le désactive), tous les statuts."""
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
            autre = Q.statut(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2, inc=(1, 2, 3, 4, 6))
            r["inc5_change"] += autre != v.statut
            autre = Q.statut(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2, inc=(1, 2, 3, 4, 5))
            r["inc6_change"] += autre != v.statut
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
