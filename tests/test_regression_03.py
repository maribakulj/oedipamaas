"""La régression 0.3 contre 0.4 (tests/oracle/regression_03.py, tests/oracle/differentiel.py) : les propriétés de la comparaison elle-même.

docs/NOYAU_0_4.md, § 1.4 : avec les deux options de l'adaptateur historique et une seule langue, 0.4 rend la vue de 0.3, à la forme des
hypothèses près, sauf dans les cas INC-3 ; tout autre écart est un défaut. Ces tests vérifient que la comparaison :
  - ramène les hypothèses à la forme de 0.3 d'après le § 0 E4 et le § 2 (et rien d'autre : une hypothèse qui n'existe pas en 0.3 reste un écart) ;
  - classe INC-3 un écart que le texte de INC-3 explique (un cas construit, à la main, d'après le texte) ;
  - ne masque aucun autre écart (statut, hypothèse en trop, hypothèse inconnue).
"""
import os
import shutil
import sys
import tempfile
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "oracle"))
import differentiel as D  # noqa: E402
import oracle_noyau as O  # noqa: E402
import regression_03 as R  # noqa: E402

swipl = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")


def hyp(nature, *contenu):
    return ("hyp", nature, tuple(contenu))


def test_normalisation_des_hypotheses():
    assert R.normaliser_hypothese(hyp("lecture_sens", "sens_suppose", "e1", "chat", 3)) == ("sens_suppose", "e1", "chat", 3)
    assert R.normaliser_hypothese(hyp("lecture_sens", "negation_autre_sens", "en", ("type", "e1", "chat"))) == \
        ("negation_autre_sens", ("type", "e1", "chat"))
    assert R.normaliser_hypothese(
        hyp("identite", "distinction_supposee", ("v", "x"), ("v", "y"), R.Liste(("A",)), R.Liste(("B",)))) == \
        ("distinction_supposee", "x", "y")


@pytest.mark.parametrize("h", [
    hyp("connaissance_non_attestee", "connaissance", "sens(en,n,chat,3)", "prov", "cond"),
    hyp("inventaire_non_exhaustif", "sens_inventorie", "e1", "chat"),
    hyp("connaissance_contestee", "negation_non_etablie", "en", ("type", "e1", "chat"), R.Liste()),
    hyp("lecture_sens", "sens_suppose", "e1", "chat"),                    # mauvaise arité : pas la forme du § 2
    ("sens_suppose", "e1", "chat", 3),                                    # pas hyp(Nature, Contenu) : la forme de 0.3 n'est plus rendue
])
def test_ce_qui_n_existe_pas_en_0_3_reste_un_ecart(h):
    assert R.normaliser_hypothese(h)[0] == "hors_0_3"


# Un cas construit d'après le texte de INC-3 (§ 2) : « chat » nié (nue, hors classe) a deux sens, 3 (le félin) et 2 (l'objet) ;
# type(x, matou) a pour nœud {3}, type(y, 2) pour nœud {2} ; chaque sens de « chat » inclut tous les nœuds de l'un des deux types ;
# les deux atomes sont possiblement niés par lecture : 0.3 rend etablie_sous_hypotheses avec negation_autre_sens(type(e1, matou)) et
# negation_autre_sens(type(e2, 2)) ; 0.4 rejette ces deux hypothèses ensemble (INC-3) et rend non_certifiee (E7).
Q = O.Qualif
G_INC3 = O.Graphe(entites=(("e1", "matou"), ("e2", "chat"), ("e3", "chat")),
                  qualifs=(("e1", Q()), ("e2", Q()), ("e3", Q(polarite="neg"))))
Q_INC3 = ("et", [("type", "x", "matou"), ("type", "y", 2)])
# le même texte sans le second atome : une seule négation_autre_sens, aucune incompatibilité
Q_SANS = ("type", "x", "matou")


def executer(cas):
    K = O.k_de_test()
    rep = tempfile.mkdtemp(prefix="reg03_")
    try:
        return K, D.executer_moteurs(cas, K, rep)
    finally:
        shutil.rmtree(rep, ignore_errors=True)


@swipl
def test_inc3_est_classe_inc3():
    K, (ligne,) = executer([(G_INC3, Q_INC3)])
    c = D.classer(G_INC3, K, Q_INC3, ligne)
    so, _ = c["oracle"]
    assert so == "etablie_sous_hypotheses"                      # 0.3 : une solution, sous deux négations possibles
    assert ligne[0] == ligne[1] == "non_certifiee"              # 0.4 : INC-3, E7
    assert c["classe"] == "inc3", c["moteurs"]


@swipl
def test_sans_incompatibilite_c_est_un_accord():
    K, (ligne,) = executer([(G_INC3, Q_SANS)])
    c = D.classer(G_INC3, K, Q_SANS, ligne)
    assert c["oracle"][0] == "etablie_sous_hypotheses"
    assert c["classe"] == "accord", c["moteurs"]


@swipl
def test_un_autre_ecart_n_est_pas_masque_par_inc3():
    """Le cas INC-3 dont le moteur rendrait un autre statut que celui qu'INC-3 explique reste un écart."""
    K, (ligne,) = executer([(G_INC3, Q_INC3)])
    s1, s2, j1, j2 = ligne
    for faux in (("inconnue", s2, j1, j2), (s1, "etablie", j1, j2)):
        assert D.classer(G_INC3, K, Q_INC3, faux)["classe"] == "autre"
    # le statut du moteur est celui d'INC-3 mais il rend, en plus, une solution : écart
    sol = ("-", ("v", "x"), "e1"), ("-", ("v", "y"), "e2")
    cert = ("cert", ("sous_hypotheses", R.Liste((hyp("lecture_sens", "sens_suppose", "e2", "chat", 2),))), R.Liste(sol), R.Liste())
    avec = ("vue", R.Liste((cert,)), j1[2], j1[3], j1[4])
    assert D.classer(G_INC3, K, Q_INC3, (s1, s2, avec, j2))["classe"] == "autre"


@swipl
def test_une_hypothese_de_connaissance_est_un_ecart():
    """Avec la convention D30 tous les faits sont certains : une hypothèse `connaissance` n'a pas de raison d'être (§ 1.4)."""
    K, (ligne,) = executer([(G_INC3, Q_SANS)])
    s1, s2, j1, j2 = ligne
    c0 = next(c for c in j1[1] if c[1] != "vraie")
    h0 = hyp("connaissance_non_attestee", "connaissance", "sens(en,n,chat,3)", "prov", "cond")
    classe = c0[1]
    modifie = ("cert", ("sous_hypotheses", R.Liste(tuple(classe[1]) + (h0,))), c0[2], c0[3])
    faux = ("vue", R.Liste(tuple(modifie if c is c0 else c for c in j1[1])), j1[2], j1[3], j1[4])
    assert D.classer(G_INC3, K, Q_SANS, (s1, s2, faux, j2))["moteurs"]["optimise"][0] == "autre"


@swipl
def test_requete_mal_formee_est_une_erreur_du_moteur_optimise():
    mal = ("et", [("evenement", "e", "tuer"), ("nombre", "e", 1)])      # une contrainte sur un événement
    K, (ligne,) = executer([(G_INC3, mal)])
    assert ligne[0] == "erreur"
    assert D.classer(G_INC3, K, mal, ligne)["classe"] == "accord"
