"""La NÉGATION NUE de NOYAU 0.4 contre l'oracle indépendant (tests/oracle/oracle_noyau_04.py, écrit d'après docs/NOYAU_0_4.md et
docs/NOYAU.md seuls) : les cas de tests/plunit/donnees_noyau04/cas_negation_nue_04.pl (chaque attendu cite le contrat, dans le
champ « Pourquoi » du cas) et deux propriétés générées, rejouables :

    OEDIPAMAAS_GRAINE_NEGATION_NUE   la graine (entier ; défaut 20261207)
    OEDIPAMAAS_CAS_NEGATION_NUE      le nombre de cas par propriété (défaut 150)

Aucun moteur Prolog n'est appelé (swipl ne sert que de lecteur de termes pour les données des cas). Le pendant Prolog, sur les deux
moteurs et le vérificateur, est tests/plunit/test_negation_nue_04.pl.
"""
import os
import random
import shutil
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "oracle"))
import oracle_noyau_04 as Q  # noqa: E402

DONNEES = Path(__file__).resolve().parent / "plunit" / "donnees_noyau04" / "cas_negation_nue_04.pl"
pytestmark = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent (lecteur des cas)")


def graine():
    return int(os.environ.get("OEDIPAMAAS_GRAINE_NEGATION_NUE", "20261207"))


def nombre_cas():
    return int(os.environ.get("OEDIPAMAAS_CAS_NEGATION_NUE", "150"))


@pytest.fixture(scope="module")
def donnees():
    return Q.charger_donnees(str(DONNEES))


@pytest.fixture(scope="module")
def resultats(donnees):
    return {x["id"]: x for x in Q.executer_cas(donnees, 1)}


def test_les_cas_de_la_negation_nue(resultats):
    """Chaque cas : même statut et mêmes hypothèses que l'attendu (écrit d'après le contrat, jamais corrigé)."""
    assert len(resultats) == 64
    ko = [(i, x["statut_oracle"], x["statut_attendu"], x["hyps_oracle"]) for i, x in resultats.items() if not x["accord"]]
    assert not ko, ko
    # les statuts du contrat sont tous représentés
    assert {x["statut_attendu"] for x in resultats.values()} == {
        "etablie", "etablie_sous_hypotheses", "contradictoire", "non_certifiee", "ecartee", "inconnue"}


def test_une_negation_nue_refute_chaque_referent(resultats):
    """NOYAU.md § 1.1 « entite nue, seule dans sa classe : type(X, T) pour tout référent » : x = e1 (le tigre) et x = e2 (la lionne
    niée) sont deux substitutions fausses (réfutations locales), aucune ne réussit."""
    v = resultats["nn_c5_un_tigre_pas_de_lionne_requete_lionne"]["vue"]
    assert v.statut == "ecartee" and not v.certifiables and not v.contradictoires and not v.non_certifiees
    assert sorted(map(sorted, v.fausses)) == [[("x", "e1")], [("x", "e2")]]


def test_une_lionne_pas_de_lionne(resultats):
    """§ 1.1 + § 4.4 : x = e1 est (1,1), x = e2 est (0,1)."""
    v = resultats["nn_c1_une_lionne_pas_de_lionne"]["vue"]
    assert v.statut == "contradictoire" and not v.certifiables
    assert v.contradictoires == [frozenset({("x", "e1")})] and v.fausses == [frozenset({("x", "e2")})]


def test_une_lionne_pas_de_lionne_ne_certifie_pas_un_lion(resultats):
    """§ 4.3 : « une lionne ne certifie pas un lion quand le texte dit aussi pas de lionne »."""
    v = resultats["nn_c2_une_lionne_pas_de_lionne_requete_lion"]["vue"]
    assert v.statut == "non_certifiee" and not v.certifiables and v.non_certifiees == [frozenset({("x", "e1")})]


@pytest.mark.parametrize("inc,cas", [((1, 3, 4), "nn_d4_un_puma_pas_de_felin"),
                                     ((1, 2, 3), "nn_d6_un_lynx_pas_de_lynx_exhaustivite_proposee"),
                                     ((1, 2, 3), "nn_d12_un_lion_pas_de_lion_sens_propose_complet")])
def test_l_oracle_sait_echouer_sans_l_incompatibilite(donnees, inc, cas):
    """Sans INC-2 (nn_d4) ou sans INC-4 (nn_d6, nn_d12), le cas qui l'éprouve change de statut : le banc n'est pas vide de sens."""
    res = {x["id"]: x for x in Q.executer_cas(donnees, 1, inc=inc)}
    assert not res[cas]["accord"] and res[cas]["statut_oracle"] == "etablie_sous_hypotheses"


# ---------------------------------------------------------------------------------------------------------
# Les propriétés générées (voir tests/plunit/test_negation_nue_04.pl : même modèle, écrit d'après le contrat)
# ---------------------------------------------------------------------------------------------------------

def _dans(aretes, i, j, vus=()):
    if i == j:
        return True
    return any(a == i and b not in vus and _dans(aretes, b, j, vus + (i,)) for a, b in aretes)


def _tirer(rng, exhaustif):
    n = rng.randint(4, 7)
    aretes = sorted((i, j) for i in range(1, n) for j in range(i) if rng.random() < 0.3)
    pos = [rng.randrange(n) for _ in range(rng.randint(1, 3))]
    neg = [rng.randrange(n) for _ in range(rng.randint(1, 2))]
    q = rng.randrange(n)
    entrees = []
    for i in range(n):
        entrees.append(("att", ("sens", "en", "n", f"w{i}", f"c{i}")))
        if exhaustif:
            entrees.append(("att", ("exhaustif", ("sens", "en", "n", f"w{i}"))))
    entrees += [("att", ("inclus", f"c{i}", f"c{j}")) for i, j in aretes]
    faits, k = [], 0
    for i in pos:
        k += 1
        faits.append(("entite", f"e{k}", f"w{i}", f"p_{k}"))
    for i in neg:
        k += 1
        faits += [("entite", f"e{k}", f"w{i}", f"p_{k}"), ("neg", f"e{k}")]
    return aretes, pos, neg, q, entrees, faits


def _modele_p1(aretes, pos, neg, q):
    """Tous les inventaires sont attestés exhaustifs : toute négation est certaine (NOYAU_0_4.md § 3.3, 1re classe)."""
    nie = lambda m: any(_dans(aretes, m, t) for t in neg)           # noqa: E731  (N § 1.1, N § 2 : T inclus dans W)
    pos_q = [r for r in pos if _dans(aretes, r, q)]
    if not nie(q) and any(not nie(r) for r in pos_q):
        return "etablie"                                           # N § 4.3 : la prémisse reformée avec le mot n'est pas niée
    if pos_q and nie(q):
        return "contradictoire"
    if pos_q:
        return "non_certifiee"
    return "ecartee" if nie(q) else "inconnue"


def _modele_p2(aretes, pos, q):
    """Aucun inventaire exhaustif : aucune négation n'est certaine (§ 3.3), R1 porte sens_inventorie (§ 3.2) ; G3."""
    return "etablie_sous_hypotheses" if any(_dans(aretes, r, q) for r in pos) else "inconnue"


@pytest.mark.parametrize("exhaustif,decalage", [(True, 0), (True, 7919), (False, 104729), (False, 1299709)])
def test_proprietes_generees(exhaustif, decalage):
    rng = random.Random(graine() + decalage)
    vus = set()
    for _ in range(nombre_cas()):
        aretes, pos, neg, q, entrees, faits = _tirer(rng, exhaustif)
        attendu = _modele_p1(aretes, pos, neg, q) if exhaustif else _modele_p2(aretes, pos, q)
        for mode in ("complet", "attestees_seules"):
            K = Q.construire_k(entrees, mode)
            g = Q.construire_graphe(faits)
            obtenu = Q.statut(g, K, ("type", "x", f"w{q}"), "en", "en")
            assert obtenu == attendu, (mode, attendu, obtenu, aretes, pos, neg, q, faits)
        vus.add(attendu)
    if nombre_cas() >= 100:
        assert vus >= ({"etablie", "contradictoire", "non_certifiee", "ecartee", "inconnue"} if exhaustif
                       else {"etablie_sous_hypotheses", "inconnue"})
