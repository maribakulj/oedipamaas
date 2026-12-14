"""R-ANT, l'oracle indépendant : la modalité `anterieur` (docs/ASSERTIONS.md ; DECISION_R_ANT.md, D3-b, R1, R6, du
dossier donnees/bancs_phase1/v3/diagnostic_co022). Aucun moteur Prolog n'est appelé. Les attendus viennent de la
spécification : un appui, positif ou négatif, exige la modalité `affirme` (docs/NOYAU.md, § 1) ; l'événement `anterieur`
n'est donc ni appui positif ni appui négatif, et la règle ne crée aucun appui.

  - CE-A, « The woman, not having danced, dances. » : sans l'antériorité `contradictoire`, avec elle `etablie` (R1) ;
  - CE-B, « After the woman danced, she does not dance and she sings. » : `contradictoire`, puis `ecartee` (R1) ;
  - propriété générée (graine OEDIPAMAAS_GRAINE_ANTERIORITE, nombre OEDIPAMAAS_CAS_ANTERIORITE) : sur des événements d'un
    seul lemme, de polarité et de modalité (affirme ou anterieur) tirées, le statut est celui du modèle : positif seul
    `etablie`, négatif seul `ecartee`, les deux `contradictoire`, aucun `inconnue`.
Le changement du tuple MODALITES change les tirages des générateurs de graine fixe de l'oracle (rng.choice(MODALITES[1:]))."""
import os
import random
import shutil
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "oracle"))
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402

pytestmark = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent (lecteur des cas)")


def _graine():
    try:
        return int(os.environ.get("OEDIPAMAAS_GRAINE_ANTERIORITE", "20261207"))
    except ValueError:
        return 20261207


def _nombre():
    try:
        n = int(os.environ.get("OEDIPAMAAS_CAS_ANTERIORITE", "400"))
        return n if n > 0 else 400
    except ValueError:
        return 400


K_DANSE = [("att", ("sens", "en", "v", "dance", "c_danser")), ("att", ("exhaustif", ("sens", "en", "v", "dance"))),
           ("att", ("sens", "en", "v", "sing", "c_chanter")), ("att", ("exhaustif", ("sens", "en", "v", "sing"))),
           ("att", ("sens", "en", "n", "woman", "c_femme")), ("att", ("exhaustif", ("sens", "en", "n", "woman")))]
REQ = ("requete", "q", ("et", [("evenement", ("v", "e"), "dance"), ("role", ("v", "e"), "agent", ("v", "x"))]))


@pytest.fixture(scope="module")
def k():
    return Q.construire_k(K_DANSE)


@pytest.fixture(scope="module")
def req():
    return Q.construire_requete(REQ)


def _statut(faits, k, req):
    return Q.statut(Q.construire_graphe(faits), k, req, "en", "en")


BASE = [("entite", "e1", "woman")]


def _dance(v, neg=False, anterieur=False):
    """Un événement `dance` d'agent e1 (polarité et modalité demandées)."""
    return ([("evenement", v, "dance"), ("role", v, "agent", "e1")] + ([("neg", v)] if neg else [])
            + ([("mod", v, "anterieur")] if anterieur else []))


# ---------------------------------------------------------------------------------------------------------------------
# R6 : le vocabulaire (D3-b)
# ---------------------------------------------------------------------------------------------------------------------

def test_anterieur_est_dans_le_vocabulaire_de_l_oracle():
    assert "anterieur" in O.MODALITES
    assert "affirme" in O.MODALITES and O.MODALITES[0] == "affirme"   # les tirages `MODALITES[1:]` écartent affirme
    assert "anterieur" not in O.PORTEES and "anterieur" not in O.POLARITES


def test_un_graphe_avec_anterieur_est_valide():
    g = Q.construire_graphe(BASE + _dance("v1", anterieur=True))      # lève ValueError si la validation refuse
    assert O.valider(g) == []
    assert dict(g.qualifs)["v1"].modalite == "anterieur"


def test_une_valeur_hors_vocabulaire_reste_refusee():
    """Négatif : `anterieur` s'ajoute, rien d'autre ; une valeur voisine est refusée."""
    for mauvaise in ("anterieurement", "posterieur", "Anterieur"):
        with pytest.raises(ValueError):
            Q.construire_graphe(BASE + [("evenement", "v1", "dance"), ("role", "v1", "agent", "e1"), ("mod", "v1", mauvaise)])


def test_les_valeurs_existantes_restent_valides():
    for m in ("affirme", "probable", "possible", "traditionnel", "ancien", "non_affirme", "titre"):
        assert m in O.MODALITES
        Q.construire_graphe(BASE + [("evenement", "v1", "dance"), ("role", "v1", "agent", "e1"), ("mod", "v1", m)])


# ---------------------------------------------------------------------------------------------------------------------
# R1 : CE-A et CE-B
# ---------------------------------------------------------------------------------------------------------------------

def test_ce_a_sans_l_anteriorite_contradictoire(k, req):
    """Contre-épreuve : « The woman does not dance (v1) and dances (v2) » sans distinction de moment."""
    assert _statut(BASE + _dance("v1", neg=True) + _dance("v2"), k, req) == "contradictoire"


def test_ce_a_avec_l_anteriorite_etablie(k, req):
    """R1, CE-A : l'événement nié est antérieur, il ne fonde aucun appui négatif : `etablie`."""
    assert _statut(BASE + _dance("v1", neg=True, anterieur=True) + _dance("v2"), k, req) == "etablie"


def test_ce_a_sans_role_sur_l_evenement_nie(k, req):
    """Limite : l'événement nié antérieur sans rôle (le lecteur n'en pose pas toujours) : le même statut."""
    f = BASE + [("evenement", "v1", "dance"), ("neg", "v1"), ("mod", "v1", "anterieur")] + _dance("v2")
    assert _statut(f, k, req) == "etablie"


def test_ce_b_sans_l_anteriorite_contradictoire(k, req):
    """« After the woman danced (v1), she does not dance (v3) and she sings (v4) » sans l'antériorité de v1."""
    f = BASE + _dance("v1") + _dance("v3", neg=True) + [("evenement", "v4", "sing"), ("role", "v4", "agent", "e1")]
    assert _statut(f, k, req) == "contradictoire"


def test_ce_b_avec_l_anteriorite_ecartee(k, req):
    """R1, CE-B : la négation du texte au moment figuré n'est plus contredite : `ecartee`."""
    f = BASE + _dance("v1", anterieur=True) + _dance("v3", neg=True) + [("evenement", "v4", "sing"), ("role", "v4", "agent", "e1")]
    assert _statut(f, k, req) == "ecartee"


def test_ce_c_l_anterieur_seul_est_inconnue(k, req):
    """E2 : l'événement antérieur seul n'établit ni n'écarte rien : `inconnue`."""
    assert _statut(BASE + _dance("v1", anterieur=True), k, req) == "inconnue"
    assert _statut(BASE + _dance("v1", neg=True, anterieur=True), k, req) == "inconnue"


def test_l_anterieur_ne_change_pas_un_statut_independant(k, req):
    """Limite : un événement antérieur d'un autre lemme ne change rien à `etablie`."""
    f = BASE + _dance("v1") + [("evenement", "v2", "sing"), ("role", "v2", "agent", "e1"), ("mod", "v2", "anterieur")]
    assert _statut(f, k, req) == "etablie"


def test_les_autres_modalites_gardent_leur_effet(k, req):
    """Négatif : `possible` (autre qu'affirme) retire aussi l'appui, comme `anterieur` : le mécanisme est celui de D3-b."""
    assert _statut(BASE + _dance("v1") + _dance("v2", neg=True, anterieur=True), k, req) == "etablie"
    assert _statut(BASE + _dance("v1") + [("evenement", "v2", "dance"), ("role", "v2", "agent", "e1"), ("neg", "v2"),
                                          ("mod", "v2", "possible")], k, req) == "etablie"


# ---------------------------------------------------------------------------------------------------------------------
# Propriété générée : le statut est celui du modèle des appuis (graine fixe, graine variable par l'environnement)
# ---------------------------------------------------------------------------------------------------------------------

def _modele(evs):
    """evs : liste de (neg, anterieur). Appui positif : un événement de polarité pos et de modalité affirme ; appui négatif :
    un événement neg et affirme (docs/NOYAU.md, § 1 ; DECISION_R_ANT, D3-b). Statuts permis (docs/NOYAU.md, § 4.4) : un appui
    positif sans appui négatif, `etablie` ; les deux, `contradictoire` ; aucun appui, `inconnue` (E2). Un appui négatif seul
    donne `ecartee` ou `inconnue` (selon qu'une substitution ancrée est fausse : la spécification du statut, non celle de
    l'antériorité) : le modèle rend l'ensemble des statuts permis."""
    p = any(not neg and not ant for neg, ant in evs)
    n = any(neg and not ant for neg, ant in evs)
    return {"contradictoire"} if p and n else {"etablie"} if p else {"ecartee", "inconnue"} if n else {"inconnue"}


def _tirer(rng):
    return [(rng.random() < 0.45, rng.random() < 0.45) for _ in range(rng.randint(1, 5))]


def _graphe_de(evs):
    f = list(BASE)
    for i, (neg, ant) in enumerate(evs, 1):
        f += _dance(f"v{i}", neg=neg, anterieur=ant)
    return f


@pytest.mark.parametrize("decalage", [0, 104729])
def test_statut_selon_le_modele_des_appuis(k, req, decalage):
    s0 = _graine()
    rng = random.Random(s0 + decalage)
    n = _nombre()
    cas = [_tirer(rng) for _ in range(n)]
    print(f"anteriorite oracle : graine {s0} (OEDIPAMAAS_GRAINE_ANTERIORITE), décalage {decalage}, {n} cas", file=sys.stderr)
    ecarts = [(evs, _modele(evs), _statut(_graphe_de(evs), k, req)) for evs in cas]
    ecarts = [e for e in ecarts if e[2] not in e[1]]
    assert not ecarts, ecarts[:3]
    # le générateur éprouve chaque branche du modèle
    assert {frozenset(_modele(evs)) for evs in cas} == {frozenset({"etablie"}), frozenset({"contradictoire"}),
                                                       frozenset({"inconnue"}), frozenset({"ecartee", "inconnue"})}


@pytest.mark.parametrize("decalage", [0, 7919])
def test_l_anteriorite_ne_cree_aucun_appui_positif(k, req, decalage):
    """R1 : l'antériorité ne crée aucun appui. Un appui positif n'existe qu'avec un événement pos et affirme : si le statut
    avec l'antériorité a un appui positif (`etablie` ou `contradictoire`), le statut sans l'antériorité (les mêmes événements
    remis à `affirme`) en a un aussi. Et un graphe sans antériorité a le même statut avec ou sans la marque (rien à marquer)."""
    rng = random.Random(_graine() + decalage)
    positifs = ("etablie", "contradictoire")
    for _ in range(_nombre()):
        evs = _tirer(rng)
        apres = _statut(_graphe_de(evs), k, req)
        avant = _statut(_graphe_de([(neg, False) for neg, _ in evs]), k, req)
        if apres in positifs:
            assert avant in positifs, (evs, avant, apres)
        if not any(ant for _, ant in evs):
            assert apres == avant, (evs, avant, apres)


def test_graine_rejouable():
    a = [_tirer(random.Random(_graine())) for _ in range(3)]
    b = [_tirer(random.Random(_graine())) for _ in range(3)]
    assert a == b


def test_le_modele_sait_echouer(k, req):
    """Le modèle n'est pas vide de sens : une erreur de modèle (un antérieur compté comme affirme) est détectée."""
    evs = [(True, True), (False, False)]
    assert _modele(evs) == {"etablie"} and _statut(_graphe_de(evs), k, req) == "etablie"
    faux = [(neg, False) for neg, _ in evs]
    assert _modele(faux) == {"contradictoire"} and _statut(_graphe_de(evs), k, req) not in _modele(faux)
