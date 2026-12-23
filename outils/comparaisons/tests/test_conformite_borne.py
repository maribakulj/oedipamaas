"""Conformité de la borne de décision, d'après BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.2 et § 7.3 (commit 680c08aa). Tests
écrits indépendamment de l'implémentation : les valeurs attendues viennent du protocole, d'un calcul à la main écrit en
regard, ou du recalcul de ce fichier (série hypergéométrique de la bêta incomplète, somme binomiale). Données factices.

Borne de décision : quantile 5 % de Beta(n' - e', e' + 1), n' = n / d, e' = n' x (1 - p), p estimation pondérée stricte,
d = n x somme des W_t² / (somme des W_t)², W_t somme des poids (1/pi) des codes jugés du texte t. Niveau B si la borne
est d'au moins 0,92, niveau A d'au moins 0,95. `indecidable` hors dénominateur ; `trop_generale` faux en strict.

Propriétés générales : graine fixe 20261223 ; la variable d'environnement `CONFORMITE_GRAINE` ajoute une graine,
reproductible."""
import math
import os
import random
from fractions import Fraction

import pytest

import estimation_pool

JUSTE, GENERAL, FAUX, INDECIDABLE = (("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None),
                                     ("indecidable", None))
GRAINE_FIXE = 20261223
GRAINES = sorted({GRAINE_FIXE, int(os.environ.get("CONFORMITE_GRAINE", str(GRAINE_FIXE)))})


# ------------------------------------------------------------------ recalcul indépendant
def beta_incomplete(x, a, b):
    """I_x(a, b) = x^a (1-x)^b / (a B(a, b)) x somme_k (a+b)_k / (a+1)_k x^k : termes positifs, a > 0, b > 0."""
    if x <= 0:
        return 0.0
    if x >= 1:
        return 1.0
    terme = somme = 1.0
    k = 0
    while True:
        k += 1
        rapport = (a + b + k - 1) / (a + k) * x
        terme *= rapport
        somme += terme
        if rapport < 1 and terme < somme * 1e-17 * (1 - rapport):
            break
    return somme * math.exp(a * math.log(x) + b * math.log1p(-x) - math.log(a)
                            + math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b))


def borne_attendue(n_eff, e_eff, risque=0.05):
    """§ 7.3 : quantile 5 % de Beta(n' - e', e' + 1) ; 0,05^(1/n') sans erreur ; 0 sans aucun juste."""
    if n_eff - e_eff <= 1e-9:
        return 0.0
    if e_eff <= 0:
        return risque ** (1 / n_eff)
    bas, haut = 0.0, 1.0
    for _ in range(45):
        x = (bas + haut) / 2
        bas, haut = (x, haut) if beta_incomplete(x, n_eff - e_eff, e_eff + 1) < risque else (bas, x)
    return (bas + haut) / 2


def attendu(couples):
    """§ 7.3 appliqué à la lettre aux couples (fiche, verdict, pi) ; None sans code jugé juste ou fausse."""
    juges = [(t, v, 1 / Fraction(pi)) for t, v, pi in couples if v != INDECIDABLE]
    if not juges:
        return None
    n = len(juges)
    par_texte = {}
    for t, _, w in juges:
        par_texte[t] = par_texte.get(t, 0) + w
    total = sum(w for _, _, w in juges)
    d = n * sum(w * w for w in par_texte.values()) / (total * total)
    p = sum((w for _, v, w in juges if v == JUSTE), Fraction(0)) / total        # trop_generale : faux
    n_eff = n / d
    e_eff = n_eff * (1 - p)
    return {"d": float(d), "p": float(p), "n_eff": float(n_eff), "e_eff": float(e_eff),
            "borne": borne_attendue(float(n_eff), float(e_eff))}


# ------------------------------------------------------------------ interface : pool.jsonl -> joindre -> intervalles
def mesurer(couples, repliques=2, graine=GRAINE_FIXE):
    """`couples` : (fiche, verdict, pi). Renvoie la ligne (famille 25F, système L0, langue fr, liste entière)."""
    textes = [{"langue": "fr", "fiche": t, "type_de_texte": "positif"} for t in sorted({c[0] for c in couples})]
    lignes_pool, jugements = [], {}
    for i, (t, v, pi) in enumerate(couples):
        lignes_pool.append({"langue": "fr", "fiche": t, "type_de_texte": "positif", "notation": "25F%d" % i,
                            "rangs": {"L0": 1}, "rangs_u_k": {}, "o_c": False, "reemploi": False, "jugement": None,
                            "id": "i%d" % i, "probabilite_fraction": str(Fraction(pi))})
        jugements["i%d" % i] = v
    res = estimation_pool.intervalles(estimation_pool.joindre(lignes_pool, jugements), textes,
                                      familles=["25F"], repliques=repliques, graine=graine)
    (ligne,) = [x for x in res["lignes"] if (x["systeme"], x["langue"], x["seuil"]) == ("L0", "fr", None)]
    return ligne


def un_par_texte(n, erreurs, verdict_erreur=FAUX):
    """n textes d'un code, même probabilité : observations indépendantes (d = 1)."""
    return [(i, verdict_erreur if i < erreurs else JUSTE, 1) for i in range(n)]


# ------------------------------------------------------------------ valeurs à la main (§ 7.2)
@pytest.mark.parametrize("erreurs,n,valeur,b,a", [
    (9, 200, 0.9228, True, False),      # § 7.2 : au plus 9 erreurs pour B
    (10, 200, 0.9167, False, False),    # la suivante ne passe plus B
    (4, 200, 0.9548, True, True),       # au plus 4 erreurs pour A
    (5, 200, 0.9482, True, False),
    (2, 150, 0.9586, True, True),       # historique des seuils
    (2, 50, 0.8794, False, False),      # § 7.2, R2 : repère 0,879
    (1, 50, 0.9086, False, False),
])
def test_valeurs_a_la_main(erreurs, n, valeur, b, a):
    """Un code par texte, poids égaux : d = 1, n' = n, e' = nombre d'erreurs ; la borne est celle de Clopper-Pearson.
    Valeurs à quatre décimales vérifiées en arithmétique rationnelle exacte sur la somme binomiale."""
    x = mesurer(un_par_texte(n, erreurs))
    s = x["stricte"]
    assert s["effet_de_plan"] == 1.0 and s["taille_effective"] == n
    assert s["erreurs_effectives"] == pytest.approx(erreurs, abs=1e-9)
    assert s["borne_inferieure_95"] == pytest.approx(valeur, abs=5e-5)
    # recalcul exact : P(Bin(n, borne) >= n - erreurs) = 0,05
    q = s["borne_inferieure_95"]
    queue = math.fsum(math.comb(n, i) * q ** i * (1 - q) ** (n - i) for i in range(n - erreurs, n + 1))
    assert queue == pytest.approx(0.05, abs=1e-9)
    assert (x["niveau_B"], x["niveau_A"]) == (b, a)


@pytest.mark.parametrize("pi", [1, Fraction(1, 5), Fraction(1, 100)])
def test_sans_erreur(pi):
    """e' = 0 : 0,05^(1/200), quelle que soit la probabilité commune."""
    x = mesurer([(i, JUSTE, pi) for i in range(200)])
    assert x["stricte"]["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / 200), abs=1e-12)
    assert x["niveau_B"] and x["niveau_A"]


@pytest.mark.parametrize("n,b,a", [(36, True, False), (35, False, False), (59, True, True), (58, True, False)])
def test_seuils_sans_erreur(n, b, a):
    """Limite des niveaux sans erreur : 0,05^(1/n) >= 0,92 dès n = 36 ; >= 0,95 dès n = 59."""
    x = mesurer(un_par_texte(n, 0))
    assert (x["niveau_B"], x["niveau_A"]) == (b, a)


def test_unilaterale_et_non_bilaterale():
    """§ 7.2, « convention de la borne » : à 4 erreurs sur 200 la borne bilatérale (0,9496) refuserait A."""
    x = mesurer(un_par_texte(200, 4))
    assert x["stricte"]["borne_inferieure_95"] != pytest.approx(0.9496, abs=1e-3)
    assert x["niveau_A"]


@pytest.mark.parametrize("borne,b,a", [
    (0.92, True, False), (0.95, True, True),                    # « >= » : le seuil lui-même qualifie
    (0.92 - 1e-6, False, False), (0.95 - 1e-6, True, False),
    (1.0, True, True), (0.0, False, False),
])
def test_seuil_atteint(borne, b, a):
    res = estimation_pool.niveaux(borne)
    assert (res["niveau_B"], res["niveau_A"]) == (b, a)


# ------------------------------------------------------------------ d à la main sur trois structures (§ 7.3)
def groupes(faux=()):
    """Poids égaux, groupés : 40 textes d'un code et 10 textes de 4 codes ; n = 80, somme m² = 200, d = 2,5."""
    fiches = list(range(40)) + [40 + k for k in range(10) for _ in range(4)]
    return [(t, FAUX if i in faux else JUSTE, Fraction(1, 5)) for i, t in enumerate(fiches)]


def poids_inegaux(faux=()):
    """Un code par texte : 30 textes de poids 1, 10 de poids 5 ; n = 40, somme W² = 280, somme W = 80,
    d = 40 x 280 / 6400 = 1,75 (Kish)."""
    return [(i, FAUX if i in faux else JUSTE, 1 if i < 30 else Fraction(1, 5)) for i in range(40)]


def mixte(faux=()):
    """20 textes de deux codes de poids 1 et 5 (W = 6), 5 textes d'un code de poids 20 (W = 20) ; n = 45,
    somme W² = 20 x 36 + 5 x 400 = 2720, somme W = 220, d = 45 x 2720 / 48400 = 306/121."""
    res = [(t, w) for t in range(20) for w in (1, 5)] + [(t, 20) for t in range(20, 25)]
    return [(t, FAUX if i in faux else JUSTE, Fraction(1, w)) for i, (t, w) in enumerate(res)]


# (structure, indices faux, d, n, p pondérée stricte)
STRUCTURES = [
    (groupes, (), Fraction(5, 2), 80, Fraction(1)),
    (groupes, (0, 1), Fraction(5, 2), 80, Fraction(78, 80)),
    (poids_inegaux, (), Fraction(7, 4), 40, Fraction(1)),
    (poids_inegaux, (0, 1), Fraction(7, 4), 40, Fraction(78, 80)),        # erreurs légères
    (poids_inegaux, (30, 31), Fraction(7, 4), 40, Fraction(70, 80)),      # erreurs lourdes
    (mixte, (), Fraction(306, 121), 45, Fraction(1)),
    (mixte, (0,), Fraction(306, 121), 45, Fraction(219, 220)),            # un code de poids 1
    (mixte, (44,), Fraction(306, 121), 45, Fraction(200, 220)),           # un code de poids 20
]


@pytest.mark.parametrize("structure,faux,d,n,p", STRUCTURES,
                         ids=["%s-%s" % (s[0].__name__, "_".join(map(str, s[1])) or "sans") for s in STRUCTURES])
def test_effet_de_plan_a_la_main(structure, faux, d, n, p):
    couples = structure(faux)
    assert len(couples) == n
    s = mesurer(couples)["stricte"]
    n_eff = float(n / d)
    e_eff = float(n / d * (1 - p))
    assert s["estimation"] == pytest.approx(float(p), abs=1e-12)
    assert s["effet_de_plan"] == pytest.approx(float(d), abs=1e-12)
    assert s["taille_effective"] == pytest.approx(n_eff, abs=1e-9)
    assert s["erreurs_effectives"] == pytest.approx(e_eff, abs=1e-9)
    assert s["borne_inferieure_95"] == pytest.approx(borne_attendue(n_eff, e_eff), abs=1e-9)


def test_effet_de_plan_cas_limites():
    """Un seul texte : d = n et n' = 1 ; un code par texte à poids égaux : d = 1 ; un code de poids écrasant : n' proche
    de 1."""
    s = mesurer([(0, JUSTE, 1)] * 200)["stricte"]
    assert (s["effet_de_plan"], s["taille_effective"]) == (200.0, 1.0)
    assert s["borne_inferieure_95"] == pytest.approx(0.05, abs=1e-12)
    assert mesurer(un_par_texte(50, 0))["stricte"]["effet_de_plan"] == 1.0
    x = mesurer([(i, JUSTE, 1) for i in range(200)] + [(200, JUSTE, Fraction(1, 10 ** 6))])
    assert 1 <= x["stricte"]["taille_effective"] < 1.001 and not x["niveau_B"]


def test_memes_comptes_groupes_ne_valent_pas_des_observations_independantes():
    """Négatif : 200 codes et 4 erreurs en 20 textes de 10 codes : d = 10, n' = 20, e' = 0,4 ; aucun niveau, alors que
    les mêmes comptes à un code par texte passent A."""
    x = mesurer([(i // 10, FAUX if i < 4 else JUSTE, 1) for i in range(200)])
    s = x["stricte"]
    assert (s["effet_de_plan"], s["taille_effective"]) == (10.0, 20.0)
    assert s["borne_inferieure_95"] == pytest.approx(borne_attendue(20, 0.4), abs=1e-9)
    assert not x["niveau_B"] and not x["niveau_A"]


# ------------------------------------------------------------------ indecidable et trop_generale
def test_indecidable_hors_denominateur():
    """Ni dans n, ni dans les W_t, ni dans p : ajoutés dans un texte existant ou dans un texte neuf, avec n'importe quel
    poids, ils ne changent rien à la borne."""
    base = un_par_texte(200, 9)
    avec = base + [(0, INDECIDABLE, 1), (1, INDECIDABLE, Fraction(1, 1000)), (500, INDECIDABLE, Fraction(1, 100))]
    a, b = mesurer(base), mesurer(avec)
    assert b["stricte"] == a["stricte"] | {"repliques_sans_code": b["stricte"]["repliques_sans_code"],
                                           "percentile_5": b["stricte"]["percentile_5"],
                                           "percentile_95": b["stricte"]["percentile_95"],
                                           "bilaterale_95": b["stricte"]["bilaterale_95"],
                                           "degenere": b["stricte"]["degenere"]}
    assert (b["indecidables"], b["couples"], b["niveau_B"]) == (3, 200, True)


def test_indecidable_n_est_pas_une_erreur():
    """Négatif : 9 faux et 30 indécidables sur 230 passent B (0,9228) ; les mêmes 39 comptés faux ne passeraient pas."""
    couples = un_par_texte(200, 9) + [(200 + i, INDECIDABLE, 1) for i in range(30)]
    x = mesurer(couples)
    assert x["stricte"]["borne_inferieure_95"] == pytest.approx(0.9228, abs=5e-5) and x["niveau_B"]
    assert not mesurer([(t, FAUX if v == INDECIDABLE else v, pi) for t, v, pi in couples])["niveau_B"]


def test_tout_indecidable():
    x = mesurer([(i, INDECIDABLE, 1) for i in range(100)])
    assert x["couples"] == 0 and x["indecidables"] == 100
    assert x["stricte"]["borne_inferieure_95"] is None
    assert not x["niveau_B"] and not x["niveau_A"]


@pytest.mark.parametrize("generaux,valeur,b", [(9, 0.9228, True), (10, 0.9167, False)])
def test_trop_generale_faux_en_strict(generaux, valeur, b):
    """La précision stricte, qui décide, compte `trop_generale` faux ; la précision large ne décide pas."""
    x = mesurer(un_par_texte(200, generaux, GENERAL))
    assert x["stricte"]["borne_inferieure_95"] == pytest.approx(valeur, abs=5e-5)
    assert x["large"]["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / 200), abs=1e-12)
    assert x["niveau_B"] is b and x["niveau_A"] is False


def test_tout_trop_general():
    x = mesurer(un_par_texte(100, 100, GENERAL))
    assert x["stricte"]["borne_inferieure_95"] == 0.0 and not x["niveau_B"]
    assert x["large"]["estimation"] == 1.0


# ------------------------------------------------------------------ le bootstrap est descriptif (§ 7.3)
def test_le_percentile_du_bootstrap_ne_decide_pas():
    """40 textes de 5 codes, 2 faux : le percentile bootstrap dépasse 0,95, la borne de décision (d = 5, n' = 40,
    e' = 0,4) reste sous 0,92."""
    couples = [(i // 5, FAUX if i in (0, 5) else JUSTE, 1) for i in range(200)]
    x = mesurer(couples, repliques=2000)
    assert x["stricte"]["percentile_5"] >= 0.95
    assert x["stricte"]["borne_inferieure_95"] == pytest.approx(borne_attendue(40, 0.4), abs=1e-9)
    assert not x["niveau_B"] and not x["niveau_A"]


@pytest.mark.parametrize("erreurs", [0, 9])
def test_la_borne_ne_depend_ni_des_repliques_ni_de_la_graine(erreurs):
    """Cas limite sans erreur : bootstrap dégénéré (aucun percentile), la borne reste calculée."""
    a = mesurer(un_par_texte(200, erreurs), repliques=2, graine=1)["stricte"]
    b = mesurer(un_par_texte(200, erreurs), repliques=500, graine=2)["stricte"]
    for k in ("borne_inferieure_95", "effet_de_plan", "taille_effective", "erreurs_effectives"):
        assert a[k] == b[k]
    if not erreurs:
        assert b["percentile_5"] is None and b["borne_inferieure_95"] is not None


# ------------------------------------------------------------------ propriétés générales, structures tirées au sort
def tirer_structure(alea):
    """Textes, codes par texte, probabilités et verdicts (dont indécidables et trop généraux)."""
    poids_egaux = alea.random() < 0.3
    taux = alea.choice((0.5, 0.9, 0.99, 1.0))
    codes_max = alea.choice((1, 3, 12))
    couples = []
    for t in range(alea.randint(1, 40 if codes_max == 1 else 12)):
        for _ in range(alea.randint(1, codes_max)):
            verdict = JUSTE if alea.random() < taux else alea.choice((GENERAL, FAUX, INDECIDABLE))
            pi = Fraction(1, 5) if poids_egaux else Fraction(1, alea.choice((1, 2, 5, 20, 100)))
            couples.append((t, verdict, pi))
    return couples


@pytest.mark.parametrize("graine", GRAINES)
def test_conforme_au_recalcul_sur_structures_tirees(graine):
    alea = random.Random(graine)
    for i in range(400):
        couples = tirer_structure(alea)
        ref, x = attendu(couples), mesurer(couples)
        s, ou = x["stricte"], "graine %d, structure %d" % (graine, i)
        if ref is None:
            assert s["borne_inferieure_95"] is None and not x["niveau_B"], ou
            continue
        assert s["effet_de_plan"] == pytest.approx(ref["d"], rel=1e-12), ou
        assert s["estimation"] == pytest.approx(ref["p"], abs=1e-12), ou
        assert s["taille_effective"] == pytest.approx(ref["n_eff"], rel=1e-12), ou
        assert s["erreurs_effectives"] == pytest.approx(ref["e_eff"], abs=1e-9), ou
        assert s["borne_inferieure_95"] == pytest.approx(ref["borne"], abs=1e-8), ou
        assert x["niveau_B"] == (ref["borne"] >= 0.92) and x["niveau_A"] == (ref["borne"] >= 0.95), ou


@pytest.mark.parametrize("graine", GRAINES)
def test_monotonie_un_juste_devenu_faux(graine):
    """§ 7.3 : « la borne baisse toujours quand un juste devient faux » ; cas limite : un trop général devenu faux ne
    change pas la borne stricte. La baisse stricte n'est exigée qu'au-dessus de la résolution du calcul flottant
    (1e-12) : en dessous, la borne vaut numériquement zéro et l'on exige seulement qu'elle ne monte pas."""
    alea = random.Random(graine)
    pas = generaux = 0
    for i in range(500):
        couples = tirer_structure(alea)
        avant = mesurer(couples)
        for _ in range(4):
            candidats = [k for k, c in enumerate(couples) if c[1] in (JUSTE, GENERAL)]
            if not candidats:
                break
            k = alea.choice(candidats)
            t, ancien, pi = couples[k]
            couples[k] = (t, FAUX, pi)
            apres = mesurer(couples)
            a, b = avant["stricte"]["borne_inferieure_95"], apres["stricte"]["borne_inferieure_95"]
            ou = (graine, i, k, ancien, a, b)
            if ancien == JUSTE:
                assert b <= a, ou
                assert b < a or a < 1e-12, ou
                pas += 1
            else:
                assert b == a, ou
                generaux += 1
            for niveau in ("niveau_B", "niveau_A"):
                assert avant[niveau] or not apres[niveau], ou
            avant = apres
    assert pas > 500 and generaux > 0


@pytest.mark.parametrize("graine", GRAINES)
def test_effet_de_plan_independant_des_verdicts(graine):
    """d ne dépend pas des verdicts juste, trop général ou faux ; témoin négatif : changer une probabilité le change."""
    alea = random.Random(graine)
    changements = 0
    for i in range(400):
        couples = [(t, FAUX if v == INDECIDABLE else v, pi) for t, v, pi in tirer_structure(alea)]
        d = mesurer(couples)["stricte"]["effet_de_plan"]
        for autres in ([FAUX], [JUSTE], [GENERAL], [JUSTE, GENERAL, FAUX]):
            nouveaux = [(t, alea.choice(autres), pi) for t, _, pi in couples]
            assert mesurer(nouveaux)["stricte"]["effet_de_plan"] == d, (graine, i, autres)
        t, v, pi = couples[0]
        perturbes = [(t, v, pi / 1000)] + couples[1:]
        if len({c[0] for c in couples}) > 1:
            changements += mesurer(perturbes)["stricte"]["effet_de_plan"] != d
    assert changements > 100
