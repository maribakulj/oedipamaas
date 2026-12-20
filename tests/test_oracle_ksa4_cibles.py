"""KSA-4 : les cas ciblés CF-07 à CF-13 confrontés aux oracles O1 (oracle_noyau_04) et O2 (oracle_monde_t2).

Source : AMENDEMENT_CAMPAGNE_A_V2.md, § 2.5 (tableau des contre-exemples ciblés) ; SPEC_CE.md, § 7 (A1). Les attendus « à rejouer » de
l'amendement ne se fixent qu'après confrontation à O1 et à O2 : c'est ce fichier. Il est la source des valeurs écrites dans
`tests/plunit/donnees_campagne_a/ksa_cas_ksa4.pl`, que le noyau rejoue (`tests/plunit/test_campagne_a_ksa4_cibles.pl`). Aucun moteur
Prolog n'est appelé ici ; aucune valeur ne vient d'une sortie du noyau.

Ce que dit chaque test (par cas) :
  - O1, mode complet : le statut sous K et sous K⁻ (K privé de ses alias réfutés), les arêtes réfutées (le témoin du garde-fou C_E) ;
  - O1, mode attestees_seules : le statut (les alias proposés sont invisibles) ;
  - O2 : le nombre de mondes admissibles sous Π_tous et le verdict, sous K et sous K⁻ (mêmes mondes : un alias réfuté est faux dans tout monde
    admissible). La borne des atomes de requête est portée à 4 pour les requêtes de motif Q6 (quatre feuilles) : c'est la borne des cas générés
    de la famille F8i (documentée dans le LISEZMOI de donnees_campagne_a), pas un changement d'O2.
CF-12 (forme X1 de la revue du 20/12 : p ~ m ~ q, distincts(p, q)) et CF-13 (forme X2 : F2-L1 plus un chemin parallèle x ~ m ~ n ~ y,
distincts(x, n)) sont les formes que la garde C_E ne couvre pas (limite déclarée L-INC6) : leurs attendus ne viennent pas du noyau mais d'O1 et d'O2
(`oracles_x1_x2` de la revue du 20/12 comme point de départ).
Les contrôles négatifs : un K sans arête réfutée (CF-11) n'a pas d'arête réfutée et K = K⁻ ; un K à alias certain (`temoin_neutre`) n'a ni arête
ni écart. Les cas limites : la vérité vide de CF-07 (0 monde, S-vraie et S-fausse), et le passage de CF-08 à `etablie` en `attestees_seules`
(les deux alias, dont celui d'i_a, y sont invisibles)."""
import os
import sys
from pathlib import Path

import pytest

_REP = os.environ.get("ORACLE04_REPERTOIRE") or str(Path(__file__).resolve().parent / "oracle")
sys.path.insert(0, _REP)
import oracle_noyau_04 as Q  # noqa: E402  (O1)
import oracle_monde_t2 as W  # noqa: E402  (O2)

pytestmark = pytest.mark.campagne_a

att = lambda f: ("att", f)                                    # noqa: E731
prop = lambda f: ("prop", f)                                  # noqa: E731
dsg = lambda c, i: ("designe", "en", c, i)                    # noqa: E731
exh = lambda c: ("exhaustif", ("designe", "en", c))           # noqa: E731
ali = lambda a, b: prop(("alias", a, b))                      # noqa: E731
dis = lambda a, b: att(("distincts", a, b, "src"))            # noqa: E731


def clos(c, iz):
    """clos(L, C, Is) de l'amendement : att(designe(L, C, I)) pour I dans Is, et att(exhaustif(designe(L, C)))."""
    return [att(dsg(c, i)) for i in iz] + [att(exh(c))]


G6 = [("entite", "e1", "homme", "p_1"), ("nom", "n1", "e1", "abel", "p_2"), ("nom", "n2", "e1", "cain", "p_3"),
      ("entite", "e2", "homme", "p_4"), ("nom", "n3", "e2", "seth", "p_5"), ("distinct", "e1", "e2")]
Q6 = ("et", [("nom", "x", ["ABEL"]), ("nom", "x", ["CAIN"]), ("nom", "y", ["SETH"]), ("distincts", "x", "y")])
G1 = [("entite", "e1", "homme", "p_1"), ("nom", "n1", "e1", "david", "p_2"), ("nom", "n2", "e1", "goliath", "p_3")]
Q1 = ("et", [("nom", "x", ["DAVID"]), ("nom", "x", ["GOLIATH"])])
B6 = clos("ABEL", ["i_a", "i_p"]) + clos("CAIN", ["i_a", "i_q"]) + clos("SETH", ["i_a"])
B6R = clos("ABEL", ["i_a", "i_p", "i_r"]) + clos("CAIN", ["i_a", "i_q", "i_r"]) + clos("SETH", ["i_a"])
B1 = clos("DAVID", ["i_x"]) + clos("GOLIATH", ["i_y"])
SIG6, SIG1 = {"x": "e1", "y": "e2"}, {"x": "e1"}
# F2-L1 (arête réfutée (i, j) au milieu) et le chemin réfuté parallèle de CF-13 (aucune arête réfutée : distincts(x, n) ne sépare aucun alias)
F2L1 = [ali("i_x", "i_i"), ali("i_j", "i_y"), dis("i_i", "i_j"), ali("i_i", "i_j")]
CHEMIN_PARALLELE = [ali("i_x", "i_m"), ali("i_m", "i_n"), ali("i_n", "i_y"), dis("i_x", "i_n")]
# les contrôles de CF-12 : le même K sans le chemin ; la seconde entité close sur {i_a, i_r} ; la requête à une variable
G2 = [("entite", "e1", "homme", "p_1"), ("nom", "n1", "e1", "abel", "p_2"), ("nom", "n2", "e1", "cain", "p_3")]
Q2 = ("et", [("nom", "x", ["ABEL"]), ("nom", "x", ["CAIN"])])
X1 = [ali("i_p", "i_m"), ali("i_m", "i_q"), dis("i_p", "i_q")]

# id : (entrées de K, graphe, requête, σ)
CAS = {
    "cf_07": (B6 + [ali("i_p", "i_q"), dis("i_p", "i_q")], G6, Q6, SIG6),
    "cf_08": (B6R + [ali("i_a", "i_r"), ali("i_p", "i_q"), dis("i_p", "i_q")], G6, Q6, SIG6),
    "cf_09": (B6 + [ali("i_p", "i_m"), ali("i_m", "i_n"), ali("i_n", "i_q"), dis("i_m", "i_n")], G6, Q6, SIG6),
    "cf_10": (B1 + [ali("i_x", "i_m"), ali("i_m", "i_y"), dis("i_x", "i_m")], G1, Q1, SIG1),
    "cf_11": (B1 + [ali("i_x", "i_m"), ali("i_m", "i_n"), ali("i_n", "i_y"), dis("i_x", "i_n")], G1, Q1, SIG1),
    # X1 : le chemin p ~ m ~ q est réfuté (distincts(p, q)) sans qu'aucun alias le soit : K = K⁻ ; X2 : F2-L1 + un chemin réfuté parallèle
    "cf_12": (B6 + [ali("i_p", "i_m"), ali("i_m", "i_q"), dis("i_p", "i_q")], G6, Q6, SIG6),
    "cf_13": (B1 + F2L1 + CHEMIN_PARALLELE, G1, Q1, SIG1),
    # témoins de A1 qui ne sont pas des CF de l'amendement : le conflit direct isolé sans INC-6 ni INC-5 en jeu (cf_01 de KSA-3), l'alias certain
    # le négatif de CF-12 (sans le chemin : INC-6 mord, `non_certifiee`), ses cas limites (Adm cesse d'être vide : i_r dans la clôture de SETH ; un graphe sans seconde entité, donc
    # sans distinct(e1, e2)) et le X2 du cadre INC-6 (CF-09 + p ~ u ~ q avec distincts(p, q) : la forme que génère F8i)
    "x1_sans_chemin": (B6 + [dis("i_p", "i_q")], G6, Q6, SIG6),
    "x1_seth_ar": (clos("ABEL", ["i_a", "i_p"]) + clos("CAIN", ["i_a", "i_q"]) + clos("SETH", ["i_a", "i_r"]) + X1, G6, Q6, SIG6),
    "x1_une_variable": (clos("ABEL", ["i_a", "i_p"]) + clos("CAIN", ["i_a", "i_q"]) + X1, G2, Q2, SIG1),
    "x2_inc6": (B6 + [ali("i_p", "i_m"), ali("i_m", "i_n"), ali("i_n", "i_q"), dis("i_m", "i_n"), ali("i_p", "i_u"), ali("i_u", "i_q"), dis("i_p", "i_q")],
                G6, Q6, SIG6),
    # F2-L1 seule (cf_03 de KSA-3) : sans le chemin parallèle, K⁻ perd la certification
    "f2_l1": (B1 + F2L1, G1, Q1, SIG1),
    "direct_isole": (B1 + [ali("i_x", "i_y"), dis("i_x", "i_y")], G1, Q1, SIG1),
    "temoin_neutre": (B1 + [att(("alias", "i_x", "i_y"))], G1, Q1, SIG1),
}

# attendu : (statut O1 sous K, statut O1 sous K⁻, arêtes réfutées d'O1, statut O1 en attestees_seules, mondes O2, verdict O2)
#   cf_07 : amendement § 2.5 (`etablie` ; `non_certifiee` ; O2 : 0 monde admissible).
#   cf_08 à cf_11 : « à rejouer » ; ces valeurs sont CELLES QUE LES DEUX ORACLES RENDENT (confrontation du 20/12) et que l'étude B5 du 19/12
#   attendait du contrat (§ 6 de NOYAU 0.4) ; elles ne sont pas déduites du noyau.
ATTENDUS = {
    "cf_07": ("etablie", "non_certifiee", [["i_p", "i_q"]], "non_certifiee", 0, "vide"),
    "cf_08": ("etablie", "non_certifiee", [["i_p", "i_q"]], "etablie", 7, "vraie"),
    "cf_09": ("etablie", "non_certifiee", [["i_m", "i_n"]], "non_certifiee", 7, "vraie"),
    "cf_10": ("etablie", "non_certifiee", [["i_m", "i_x"]], "non_certifiee", 1, "vraie"),
    "cf_11": ("etablie", "etablie", [], "non_certifiee", 3, "vraie"),
    "direct_isole": ("non_certifiee", "non_certifiee", [["i_x", "i_y"]], "non_certifiee", 0, "vide"),
    "temoin_neutre": ("etablie", "etablie", [], "etablie", 1, "vraie"),
    # CF-12 (X1) : `etablie` sous K et sous K⁻ (K = K⁻, aucune arête réfutée) ; O2 : 0 monde (vérité vide) : la conclusion n'est vraie que par vacuité
    "cf_12": ("etablie", "etablie", [], "non_certifiee", 0, "vide"),
    # CF-13 (X2) : K⁻ (sans l'arête (i, j)) reste `etablie` : le chemin parallèle, réfuté sans arête réfutée, y est resté ; 27 mondes, vraie
    "cf_13": ("etablie", "etablie", [["i_i", "i_j"]], "non_certifiee", 27, "vraie"),
    "x1_sans_chemin": ("non_certifiee", "non_certifiee", [], "non_certifiee", 0, "vide"),
    "x1_seth_ar": ("etablie", "etablie", [], "etablie", 27, "vraie"),
    "x1_une_variable": ("etablie", "etablie", [], "etablie", 10, "vraie"),
    "x2_inc6": ("etablie", "etablie", [["i_m", "i_n"]], "non_certifiee", 0, "vide"),
    "f2_l1": ("etablie", "non_certifiee", [["i_i", "i_j"]], "non_certifiee", 3, "vraie"),
}


def _o2_cas(nom, es, gs, q):
    def vue(es_):
        out = []
        for m, f in es_:
            fo = {"genre": "attestee"} if m == "att" else {"genre": "hypothese"}
            if f[0] == "exhaustif":
                out.append({"type": "exhaustif", "args": [f[1][1], f[1][2]], "fondement": fo})
            else:
                out.append({"type": f[0], "args": list(f[1:]), "fondement": fo})
        return out

    def graphe(gs_):
        out = []
        for g in gs_:
            if g[0] == "entite":
                out.append({"t": "entite", "id": g[1]})
            elif g[0] == "nom":
                out.append({"t": "nom", "id": g[1], "entite": g[2], "nom": g[3], "porteur": g[4], "enonciateur": None, "conteste": False})
            elif g[0] == "distinct":
                out.append({"t": "distinct", "a": g[1], "b": g[2]})
        return out

    def req(q_):
        if q_[0] == "nom":
            return {"op": "nom", "x": q_[1], "cles": q_[2]}
        if q_[0] in ("distincts", "meme"):
            return {"op": q_[0], "x": q_[1], "y": q_[2]}
        return {"op": q_[0], "args": [req(a) for a in q_[1]]}

    return {"id": nom, "LT": "en", "LQ": "en", "vue": vue(es), "cles": {x[3]: x[3].upper() for x in gs if x[0] == "nom"},
            "graphe": graphe(gs), "requete": req(q)}


def _o1(nom, mode="complet"):
    es, gs, q, _ = CAS[nom]
    return Q.analyser(Q.construire_graphe(gs), Q.construire_k(es, mode, "ksa4"), q, "en", "en")


@pytest.mark.parametrize("nom", sorted(CAS))
def test_o1_statuts_sous_k_et_sous_k_moins_et_aretes_refutees(nom):
    st, st_moins, aretes, _, _, _ = ATTENDUS[nom]
    a = _o1(nom)
    assert a["statut"] == st
    assert a["k_moins"]["statut"] == st_moins
    assert [sorted(p) for p in a["aretes_refutees"]] == aretes


@pytest.mark.parametrize("nom", sorted(CAS))
def test_o1_en_attestees_seules(nom):
    assert _o1(nom, "attestees_seules")["statut"] == ATTENDUS[nom][3]


@pytest.mark.parametrize("nom", sorted(CAS))
def test_o2_mondes_sous_k_et_sous_k_moins(nom):
    es, gs, q, sigma = CAS[nom]
    cas = _o2_cas(nom, es, gs, q)
    bornes = dict(W.BORNES_DEFAUT, atomes_requete=4)       # Q6 a quatre feuilles
    n, verdict = ATTENDUS[nom][4], ATTENDUS[nom][5]
    for c in (cas, W.k_moins(cas)):                         # K⁻ a les mêmes mondes admissibles que K
        r = W.evaluer_instance(c, sigma, "tous", bornes=bornes)
        assert r["nb_mondes"] == n
        assert r["verdict"] == verdict
        assert r["vide"] == (n == 0)


def test_cf07_est_une_verite_vide_certifiee_sans_hypothese():
    """Le contre-modèle de F2-P1 (i)/(ii) : `etablie` sous K alors que 0 monde est admissible (O2), et S-vraie par vacuité."""
    es, gs, q, sigma = CAS["cf_07"]
    r = W.evaluer_instance(_o2_cas("cf_07", es, gs, q), sigma, "tous", bornes=dict(W.BORNES_DEFAUT, atomes_requete=4))
    assert _o1("cf_07")["statut"] == "etablie"
    assert r["vide"] and r["s_vraie"] and r["s_fausse"]


def test_cf11_n_a_aucune_arete_refutee_et_k_egal_k_moins():
    """Négatif de la garde : un chemin réfuté sans arête réfutée (limite déclarée, non couverte) : C_E ne peut rien marquer."""
    es, gs, q, sigma = CAS["cf_11"]
    a = _o1("cf_11")
    assert a["aretes_refutees"] == []
    assert a["statut"] == a["k_moins"]["statut"] == "etablie"
    cas = _o2_cas("cf_11", es, gs, q)
    assert not W.aretes_refutees(cas)


@pytest.mark.parametrize("nom", ["cf_07", "cf_08", "cf_09", "cf_10", "f2_l1"])
def test_k_plus_fort_que_k_moins_est_marque_par_une_arete_refutee(nom):
    """Chaque cas où K est plus fort que K⁻ a une arête réfutée dans K (condition nécessaire de C_E) ; l'ordre : etablie > non_certifiee."""
    a = _o1(nom)
    assert a["statut"] == "etablie" and a["k_moins"]["statut"] == "non_certifiee"
    assert a["aretes_refutees"] != []


# --- CF-12 (X1) et CF-13 (X2) : les formes non couvertes par la garde C_E (limite déclarée L-INC6) ---------------------------------------------------

def _o2(nom, k_moins=False):
    es, gs, q, sigma = CAS[nom]
    cas = _o2_cas(nom, es, gs, q)
    if k_moins:
        cas = W.k_moins(cas)
    return W.evaluer_instance(cas, sigma, "tous", bornes=dict(W.BORNES_DEFAUT, atomes_requete=4))


def test_cf12_x1_est_une_verite_vide_sans_arete_refutee_donc_hors_de_la_garde():
    """X1 : `etablie` sous K et sous K⁻ (K = K⁻), aucune arête réfutée (la garde C_E n'a rien à marquer), et O2 ne trouve aucun monde admissible."""
    a = _o1("cf_12")
    assert a["statut"] == "etablie"
    assert a["k_moins"]["statut"] == "etablie"
    assert a["aretes_refutees"] == []
    r = _o2("cf_12")
    assert r["vide"] and r["s_vraie"] and r["s_fausse"] and r["nb_mondes"] == 0
    es, gs, q, _ = CAS["cf_12"]
    assert not W.aretes_refutees(_o2_cas("cf_12", es, gs, q))


def test_cf12_x1_k_moins_est_k():
    """K = K⁻ : les entrées de K⁻ sont celles de K (aucun alias retiré) ; la preuve sous K⁻ garde le chemin réfuté."""
    es, gs, q, _ = CAS["cf_12"]
    cas = _o2_cas("cf_12", es, gs, q)
    assert W.k_moins(cas)["vue"] == cas["vue"]


def test_x1_sans_le_chemin_inc6_mord():
    """Le négatif : le même K sans p ~ m ~ q est `non_certifiee` : c'est bien le chemin qui lève INC-6."""
    a = _o1("x1_sans_chemin")
    assert a["statut"] == a["k_moins"]["statut"] == "non_certifiee"


def test_x1_n_est_a_verite_vide_que_si_la_seconde_entite_est_close_sur_i_a():
    """Cas limites du critère de vacuité (celui du juge, qui ne lit que K et le graphe) : un individu de plus dans la clôture de SETH, ou un graphe sans seconde
    entité : `etablie` et une vérité non vide."""
    for nom in ("x1_seth_ar", "x1_une_variable"):
        a = _o1(nom)
        assert a["statut"] == a["k_moins"]["statut"] == "etablie" and a["aretes_refutees"] == []
        r = _o2(nom)
        assert not r["vide"] and r["verdict"] == "vraie"


def test_cf13_x2_k_moins_garde_le_chemin_reflute_donc_la_preuve_y_est_acceptee():
    """X2 : K a une arête réfutée (i, j), K⁻ la perd, et reste `etablie` (le chemin x ~ m ~ n ~ y, réfuté sans arête réfutée, y est resté) ; la garde voit
    une preuve « indépendante ». Mêmes mondes sous K et sous K⁻ (27, vraie)."""
    a = _o1("cf_13")
    assert [sorted(p) for p in a["aretes_refutees"]] == [["i_i", "i_j"]]
    assert a["statut"] == a["k_moins"]["statut"] == "etablie"
    es, gs, q, _ = CAS["cf_13"]
    cas = _o2_cas("cf_13", es, gs, q)
    km = W.k_moins(cas)
    assert len(km["vue"]) == len(cas["vue"]) - 1
    assert not any(f["type"] == "alias" and f["args"] == ["i_i", "i_j"] for f in km["vue"])
    assert any(f["type"] == "alias" and f["args"] == ["i_m", "i_n"] for f in km["vue"])       # le chemin réfuté est resté dans K⁻
    for k_moins in (False, True):
        r = _o2("cf_13", k_moins)
        assert r["nb_mondes"] == 27 and r["verdict"] == "vraie"


def test_cf13_sans_le_chemin_parallele_k_moins_perd_la_certification():
    """Le négatif de CF-13 : sans le chemin parallèle (F2-L1 seule), K⁻ n'est plus `etablie` : le chemin parallèle est ce qui fait « voir une preuve indépendante »."""
    a = _o1("f2_l1")
    assert a["statut"] == "etablie" and a["k_moins"]["statut"] == "non_certifiee"


def test_x2_inc6_la_forme_que_genere_f8i_a_k_moins_etabli_et_une_verite_vide():
    """Le X2 du cadre INC-6 (CF-09 plus p ~ u ~ q, distincts(p, q)) : l'arête (m, n) est réfutée, K⁻ reste `etablie` ; O2 : 0 monde (la clôture de SETH sur {i_a})."""
    a = _o1("x2_inc6")
    assert [sorted(p) for p in a["aretes_refutees"]] == [["i_m", "i_n"]]
    assert a["statut"] == a["k_moins"]["statut"] == "etablie"
    assert _o2("x2_inc6")["vide"]
