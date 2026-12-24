"""Tests de la borne de précision selon le plan de tirage, d'après BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.2 et § 7.3
(commit b0c8ce03 : borne de décision monotone, d = n × somme des W_t² / (somme des W_t)² ; bootstrap par texte
descriptif). Données
factices ; les valeurs attendues viennent du protocole ou d'un calcul fait ici."""
import json
import math
import random
import statistics
import subprocess
import sys
from fractions import Fraction

import pytest

import estimation_pool
import pool

JUSTE, GENERAL, FAUX = ("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None)


def texte(fiche, langue="fr"):
    return {"langue": langue, "fiche": fiche, "type_de_texte": "positif"}


def couple(fiche, notation, verdict, pi=1, langue="fr", rang=1, systeme="L0", o_c=False):
    rangs = {systeme: rang}
    return dict(texte(fiche, langue), notation=notation, rangs=rangs, rangs_u_k=rangs, o_c=o_c, pi=Fraction(pi),
                reponse=verdict[0], specificite=verdict[1])


def independants(n, erreurs, notation="25F1"):
    """Un couple par texte, même probabilité : observations indépendantes."""
    textes = [texte(i) for i in range(n)]
    return [couple(i, notation, FAUX if i < erreurs else JUSTE) for i in range(n)], textes


def ligne(res, famille="25F", systeme="L0", langue="fr", seuil=None):
    (l,) = [x for x in res["lignes"]
            if (x["famille"], x["systeme"], x["langue"], x["seuil"]) == (famille, systeme, langue, seuil)]
    return l


def cp_par_somme(k, n, risque=0.05):
    """Recalcul indépendant : P(Bin(n, p) >= k) = risque, avec des coefficients entiers."""
    bas, haut = 0.0, 1.0
    for _ in range(50):
        p = (bas + haut) / 2
        queue = math.fsum(math.comb(n, i) * p ** i * (1 - p) ** (n - i) for i in range(k, n + 1))
        bas, haut = (p, haut) if queue < risque else (bas, p)
    return bas


def beta_par_integration(x, a, b, pas=20000):
    """Recalcul indépendant de I_x(a, b) pour a, b >= 2 : règle de Simpson sur la densité."""
    cste = math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b)

    def densite(t):
        return math.exp(cste + (a - 1) * math.log(t) + (b - 1) * math.log1p(-t)) if 0 < t < 1 else 0.0

    h = x / pas
    somme = densite(0) + densite(x) + math.fsum((4 if i % 2 else 2) * densite(i * h) for i in range(1, pas))
    return somme * h / 3


def decision(s):
    """Borne de décision du § 7.3, recalculée à partir de l'estimation et de la taille effective publiées."""
    n = s["taille_effective"]
    assert s["erreurs_effectives"] == pytest.approx(n * (1 - s["estimation"]))
    return estimation_pool.clopper_pearson_inferieure(n - s["erreurs_effectives"], n)


def test_clopper_pearson_valeurs_du_protocole():
    """§ 7.2 : 9 erreurs sur 200 : 0,9228 (unilatérale) et 0,9163 (bilatérale à 95 %) ; 4 sur 200 : 0,9548 ; historique
    des seuils : 2 sur 150 : 0,959 ; § 7.3 : sans erreur, 0,05^(1/n)."""
    cp = estimation_pool.clopper_pearson_inferieure
    assert cp(191, 200) == pytest.approx(0.9228, abs=5e-5)
    assert cp(196, 200) == pytest.approx(0.9548, abs=5e-5)
    assert cp(148, 150) == pytest.approx(0.959, abs=5e-4)
    assert cp(200, 200) == pytest.approx(0.05 ** (1 / 200), abs=1e-12)
    assert cp(191, 200, 0.025) == pytest.approx(0.9163, abs=5e-5)
    for k, n in ((191, 200), (196, 200), (148, 150), (1, 7), (45, 50), (3, 1000)):
        assert cp(k, n) == pytest.approx(cp_par_somme(k, n), abs=1e-9), (k, n)
    assert cp(0, 7) == 0.0 and cp(7, 7) == pytest.approx(0.05 ** (1 / 7), abs=1e-12)
    for k, n in ((3, 2), (-1, 5), (0, 0)):
        with pytest.raises(pool.Erreur):
            cp(k, n)


def test_beta_incomplete_et_quantile_non_entiers():
    """§ 7.3 : un e' non entier passe par la loi bêta : borne inférieure = quantile 5 % de Beta(n' - e', e' + 1)."""
    inc, q = estimation_pool.beta_incomplete_regularisee, estimation_pool.quantile_beta
    for x, a, b in ((0.3, 2.5, 3.5), (0.9, 40.2, 3.7), (0.95, 180.6, 9.4), (0.5, 7, 7)):
        assert inc(x, a, b) == pytest.approx(beta_par_integration(x, a, b), abs=1e-9), (x, a, b)
    assert inc(0, 2, 3) == 0.0 and inc(1, 2, 3) == 1.0
    # cas à formule close : I_x(a, 1) = x^a, I_x(1, b) = 1 - (1 - x)^b
    assert inc(0.8, 3.3, 1) == pytest.approx(0.8 ** 3.3) and inc(0.2, 1, 0.4) == pytest.approx(1 - 0.8 ** 0.4)
    n, e = 187.3, 8.6
    borne = estimation_pool.clopper_pearson_inferieure(n - e, n)
    assert borne == pytest.approx(q(0.05, n - e, e + 1), abs=1e-12)
    assert beta_par_integration(borne, n - e, e + 1) == pytest.approx(0.05)
    # monotonie entre valeurs entières
    cp = estimation_pool.clopper_pearson_inferieure
    assert cp(191, 200) > cp(190.5, 200) > cp(190, 200)
    for args in ((0.5, 0, 1), (0.5, 1, 0), (1.2, 2, 2)):
        with pytest.raises(pool.Erreur):
            inc(*args)


def test_borne_superieure_de_clopper_pearson():
    """§ 7.3 : symétrique de la borne inférieure ; repères de R3 (§ 7.2 : au plus 2 pour 100 textes : 0 faux sur 200,
    au plus 1 sur 300)."""
    sup = estimation_pool.clopper_pearson_superieure
    for k, n in ((0, 200), (9, 200), (2.4, 30.5)):
        assert sup(k, n) == pytest.approx(1 - estimation_pool.clopper_pearson_inferieure(n - k, n), abs=1e-12)
    assert sup(0, 200) <= 0.02 < sup(1, 200)
    assert sup(1, 300) <= 0.02 < sup(2, 300)
    assert sup(5, 5) == 1.0


@pytest.mark.parametrize("n,erreurs,b,a", [
    (200, 4, True, True), (200, 5, True, False), (200, 9, True, False), (200, 10, False, False),
    (100, 2, True, False)])                       # § 7.3 : pas de seuil séparé sur n'
def test_un_code_par_texte_clopper_pearson_sur_les_comptes_bruts(n, erreurs, b, a):
    """§ 7.3 : « vaut le repère du § 7.2 quand chaque texte fournit un seul code (d = 1) » : 9/200 donne 0,9228 et passe
    B, 10 non ; 4/200 donne 0,9548 et passe A, 5 non."""
    couples, textes = independants(n, erreurs)
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    s = x["stricte"]
    assert (x["niveau_B"], x["niveau_A"]) == (b, a), s
    assert (s["effet_de_plan"], s["taille_effective"]) == (1.0, n)
    assert s["erreurs_effectives"] == pytest.approx(erreurs)
    assert s["borne_inferieure_95"] == pytest.approx(s["clopper_pearson"]["borne_inferieure_95"], abs=1e-12)
    assert s["borne_inferieure_95"] == pytest.approx(cp_par_somme(n - erreurs, n), abs=1e-9)
    if (n, erreurs) == (200, 9):
        assert s["borne_inferieure_95"] == pytest.approx(0.9228, abs=5e-5)
    if (n, erreurs) == (200, 4):
        assert s["borne_inferieure_95"] == pytest.approx(0.9548, abs=5e-5)


def test_textes_justes_ou_faux_en_bloc():
    """40 textes de 10 couples, 4 textes entièrement faux : d = 10, n' = 40, e' = 4 ; la borne est sous le repère
    d'indépendance."""
    textes = [texte(i) for i in range(40)]
    couples = [couple(i, "25F%d" % j, FAUX if i < 4 else JUSTE, rang=j) for i in range(40) for j in range(1, 11)]
    x = ligne(estimation_pool.intervalles(couples, textes))
    s = x["stricte"]
    assert (x["textes"], x["textes_du_tirage"], x["couples"], s["estimation"]) == (40, 40, 400, 0.9)
    assert (s["effet_de_plan"], s["taille_effective"]) == (10.0, 40.0)
    assert s["erreurs_effectives"] == pytest.approx(4.0)
    assert s["borne_inferieure_95"] == pytest.approx(cp_par_somme(36, 40), abs=1e-9)
    assert s["borne_inferieure_95"] < s["clopper_pearson"]["borne_inferieure_95"] - 0.03
    assert s["percentile_5"] < s["estimation"] < s["percentile_95"]              # descriptif, publié à côté
    assert s["clopper_pearson"]["justes"] == 360 and s["clopper_pearson"]["n"] == 400
    assert x["niveau_B"] is False and "borne de décision" in x["raison_niveau_B"]


def test_memes_comptes_groupes_par_texte_perdent_le_niveau():
    """§ 7.3 : 200 codes et 8 erreurs passent B à un code par texte ; groupés (50 textes de 4 codes, 2 textes
    entièrement faux), d = 4, la borne est plus basse et B n'est plus atteint."""
    couples, textes = independants(200, 8)
    seul = ligne(estimation_pool.intervalles(couples, textes))
    textes = [texte(i) for i in range(50)]
    couples = [couple(i, "25F%d" % j, FAUX if i < 2 else JUSTE, rang=j) for i in range(50) for j in range(1, 5)]
    groupe = ligne(estimation_pool.intervalles(couples, textes))
    assert seul["stricte"]["estimation"] == groupe["stricte"]["estimation"] == 0.96
    assert (groupe["stricte"]["effet_de_plan"], groupe["stricte"]["taille_effective"]) == (4.0, 50.0)
    assert groupe["stricte"]["borne_inferieure_95"] < seul["stricte"]["borne_inferieure_95"] - 0.02
    assert seul["niveau_B"] is True and groupe["niveau_B"] is False


@pytest.mark.parametrize("lourds_faux,legers_faux,b,a", [(6, 0, False, False), (0, 12, True, True)])
def test_poids_inegaux(lourds_faux, legers_faux, b, a):
    """§ 7.3 : 100 textes de poids 1 et 100 de poids 10, un code chacun. Les poids entrent dans p (ratio de
    Horvitz-Thompson) et dans d, effet de plan de Kish : 200 × (100 × 1 + 100 × 100) / 1100² = 202/121, n' = 12100/101.
    6 erreurs lourdes : B perdu alors que les comptes bruts passeraient ; 12 erreurs légères : A, alors que les comptes
    bruts ne passeraient pas B."""
    textes = [texte(i) for i in range(200)]
    poids = [1] * 100 + [10] * 100
    faux = set(range(legers_faux)) | set(range(100, 100 + lourds_faux))
    couples = [couple(i, "25F1", FAUX if i in faux else JUSTE, Fraction(1, poids[i])) for i in range(200)]
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    s = x["stricte"]
    p = 1 - (10 * lourds_faux + legers_faux) / 1100
    assert s["estimation"] == pytest.approx(p)
    assert (s["effet_de_plan"], s["taille_effective"]) == (pytest.approx(202 / 121), pytest.approx(12100 / 101))
    assert s["erreurs_effectives"] == pytest.approx(12100 / 101 * (1 - p))
    assert s["borne_inferieure_95"] == pytest.approx(decision(s), abs=1e-12)
    assert (x["niveau_B"], x["niveau_A"]) == (b, a)
    brut = s["clopper_pearson"]["borne_inferieure_95"]
    assert (brut >= 0.92) is not b


def test_deterministe_a_graine_fixee():
    """§ 7.3 : graine publique. Même graine : même sortie, quel que soit l'ordre des entrées ; une autre langue ne
    change pas les chiffres d'une langue (tirage par strate)."""
    couples, textes = independants(60, 6)
    a = estimation_pool.intervalles(couples, textes, repliques=500)
    assert a == estimation_pool.intervalles(couples[::-1], textes[::-1], repliques=500)
    assert a["methode"]["graine"] == 20261220 and a["methode"]["repliques"] == 500
    strates = estimation_pool.strates_des_textes(textes)
    m = estimation_pool.multiplicites(strates, 50)
    assert m == estimation_pool.multiplicites(strates, 50)
    assert m != estimation_pool.multiplicites(strates, 50, graine=1)
    assert all(sum(col[r] for col in m.values()) == 60 for r in range(50))       # autant de textes que la strate
    autres = [texte(i, "en") for i in range(10)]
    b = estimation_pool.intervalles(couples + [couple(0, "25F1", FAUX, langue="en")], textes + autres, repliques=500)
    assert ligne(b) == ligne(a)
    with pytest.raises(pool.Erreur, match="répliques"):
        estimation_pool.intervalles(couples, textes, repliques=1)


def test_poids_d_inclusion_inegaux_a_la_main():
    """§ 3.2 et § 7.3 : justes adéquat (π = 1, poids 1) et trop général (π = 1/5, poids 5), faux (π = 1/20, poids 20) :
    stricte 1/26, large 6/26. Avec deux langues (fr 2 textes annotés sur 10, poids 5 ; en 2 sur 4, poids 2) et en
    anglais un juste π = 1/5 et un faux π = 1 : globale stricte (5×1 + 2×5) / (5×26 + 2×6) = 15/142."""
    textes = [texte(1), texte(2), texte(3, "en"), texte(4, "en")]
    couples = [couple(1, "25F1", JUSTE), couple(1, "25F2", GENERAL, "1/5"), couple(2, "25F3", FAUX, "1/20"),
               couple(2, "25F4", ("indecidable", None)), couple(3, "25F1", JUSTE, "1/5", "en"),
               couple(4, "25F2", FAUX, 1, "en")]
    res = estimation_pool.intervalles(couples, textes, ensemble_commun={"fr": 10, "en": 4}, repliques=400)
    fr = ligne(res)
    for l in (fr, ligne(res, langue="globale")):                   # e' d'après l'estimation pondérée (§ 7.3)
        for g in ("stricte", "large"):
            assert l[g]["borne_inferieure_95"] == pytest.approx(decision(l[g]), abs=1e-12)
    # fr : W_t = 1 + 5 et 20 (l'indécidable ne compte pas), n = 3, d = 3 × (36 + 400) / 26²
    assert fr["stricte"]["effet_de_plan"] == pytest.approx(327 / 169)
    assert fr["stricte"]["estimation"] == pytest.approx(1 / 26) and fr["large"]["estimation"] == pytest.approx(6 / 26)
    assert (fr["couples"], fr["indecidables"], fr["textes"]) == (3, 1, 2)
    assert fr["stricte"]["clopper_pearson"]["justes"] == 1 and fr["large"]["clopper_pearson"]["justes"] == 2
    g = ligne(res, langue="globale")
    # globale : W_t = 30, 100, 10, 2 (fraction de tirage comprise), n = 5, d = 5 × 11004 / 142²
    assert g["stricte"]["effet_de_plan"] == pytest.approx(5 * 11004 / 142 ** 2)
    assert g["stricte"]["estimation"] == pytest.approx(15 / 142)
    assert g["large"]["estimation"] == pytest.approx(40 / 142)
    assert g["niveau_B"] is False and "par langue" in g["raison_niveau_B"]


def test_repliques_recalculent_le_ratio_de_horvitz_thompson():
    """§ 7.3 : chaque réplique garde tous les couples d'un texte tiré et leurs poids. Les quantiles sont recalculés ici
    à partir des seules multiplicités."""
    textes = [texte(1), texte(2), texte(3)]
    couples = [couple(1, "25F1", JUSTE), couple(1, "25F2", FAUX, "1/5"), couple(2, "25F3", JUSTE, "1/20"),
               couple(3, "25F4", FAUX)]
    m = estimation_pool.multiplicites(estimation_pool.strates_des_textes(textes), 1000)
    a, b, c = (m[k] for k in sorted(m))
    valeurs = sorted((a[r] + 20 * b[r]) / (6 * a[r] + 20 * b[r] + c[r]) for r in range(1000))
    s = ligne(estimation_pool.intervalles(couples, textes, repliques=1000))["stricte"]
    assert s["percentile_5"] == pytest.approx(valeurs[49])                     # rang 50 sur 1000 : percentile 5
    assert s["percentile_95"] == pytest.approx(valeurs[949])
    # § 7.3 : la borne de décision ne vient pas des répliques : W_t = 6, 20, 1, n = 4, d = 4 × 437 / 27²
    p = 21 / 27
    n = 27 ** 2 / 437
    assert s["effet_de_plan"] == pytest.approx(4 * 437 / 27 ** 2)
    assert s["borne_inferieure_95"] == pytest.approx(estimation_pool.quantile_beta(0.05, n * p, n * (1 - p) + 1))
    assert s["borne_superieure_95"] == pytest.approx(estimation_pool.quantile_beta(0.95, n * p + 1, n * (1 - p)))
    assert s["bilaterale_95"] == pytest.approx([valeurs[24], valeurs[974]])


def test_strates_de_langue_conservees():
    """§ 7.3 : rééchantillonnage dans chaque strate. fr tout juste, en tout faux, un couple par texte : chaque réplique
    stratifiée a la même précision globale (un tirage non stratifié la ferait varier)."""
    textes = [texte(i, lg) for lg in ("fr", "en") for i in range(5)]
    couples = [couple(i, "25F1", JUSTE if lg == "fr" else FAUX, langue=lg) for lg in ("fr", "en") for i in range(5)]
    g = ligne(estimation_pool.intervalles(couples, textes, repliques=300), langue="globale")
    s = g["stricte"]
    assert s["estimation"] == 0.5 and s["degenere"] is True
    # répliques toutes égales avec des erreurs : pas de cas spécial, un code par texte, d = 1
    assert (s["effet_de_plan"], s["taille_effective"], s["erreurs_effectives"]) == (1.0, 10.0, 5.0)
    assert s["percentile_5"] is None
    assert s["borne_inferieure_95"] == pytest.approx(cp_par_somme(5, 10), abs=1e-9)


@pytest.mark.parametrize("borne,b,a", [
    (0.92, True, False), (0.9199, False, False), (0.95, True, True), (0.9499, True, False), (None, False, False)])
def test_seuils_des_niveaux(borne, b, a):
    """§ 7.2 (R1) et § 7.3 : B si la borne de décision >= 0,92 ; A si >= 0,95."""
    r = estimation_pool.niveaux(borne)
    assert (r["niveau_B"], r["niveau_A"]) == (b, a)
    assert (r["raison_niveau_B"] is None) == b and (r["raison_niveau_A"] is None) == a


def test_borne_sur_la_precision_stricte():
    """§ 7.2, R1 : `trop_generale` compté faux. 300 codes dont 60 trop généraux : large 1,0, stricte 0,8."""
    textes = [texte(i) for i in range(300)]
    couples = [couple(i, "25F1", GENERAL if i < 60 else JUSTE) for i in range(300)]
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    assert x["large"]["estimation"] == 1.0 and x["stricte"]["estimation"] == 0.8 and x["niveau_B"] is False
    assert x["large"]["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / 300), abs=1e-12)


@pytest.mark.parametrize("n,b,a", [(250, True, True), (59, True, True), (36, True, False), (30, False, False)])
def test_aucune_erreur(n, b, a):
    """§ 7.3 : sans erreur, la borne est 0,05^(1/n') ; le bootstrap, sans dispersion, ne publie pas de percentiles."""
    couples, textes = independants(n, 0)
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    s = x["stricte"]
    assert s["degenere"] is True and s["estimation"] == 1.0
    assert [s[k] for k in ("percentile_5", "percentile_95", "bilaterale_95")] == [None] * 3
    assert (s["effet_de_plan"], s["taille_effective"], s["erreurs_effectives"]) == (1.0, n, 0.0)
    assert s["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / n), abs=1e-12)
    assert s["borne_superieure_95"] == 1.0
    assert (x["niveau_B"], x["niveau_A"]) == (b, a)


@pytest.mark.parametrize("textes_sans_code", [0, 9])
def test_deux_cents_justes_d_un_seul_texte_ne_qualifient_rien(textes_sans_code):
    """§ 7.3 : 200 codes justes d'un seul texte : d = 200² / 200, n' = 1, rien ne passe, que le tirage compte ou non
    d'autres textes sans code de la famille."""
    textes = [texte(i) for i in range(1 + textes_sans_code)]
    couples = [couple(0, "25F%d" % j, JUSTE, rang=j) for j in range(1, 201)]
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    s = x["stricte"]
    assert (x["textes"], x["couples"], s["degenere"]) == (1, 200, True)
    assert (s["effet_de_plan"], s["taille_effective"], s["erreurs_effectives"]) == (200.0, 1.0, 0.0)
    assert s["borne_inferieure_95"] == pytest.approx(0.05, abs=1e-12)
    assert (x["niveau_B"], x["niveau_A"]) == (False, False)


def test_deux_cents_justes_de_deux_cents_textes_passent_a():
    """§ 7.3 : un texte par code, d = 1, borne 0,05^(1/200)."""
    couples, textes = independants(200, 0)
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=500))
    s = x["stricte"]
    assert (s["degenere"], s["effet_de_plan"], s["taille_effective"]) == (True, 1.0, 200.0)
    assert s["borne_inferieure_95"] == pytest.approx(0.05 ** (1 / 200), abs=1e-12)
    assert (x["niveau_B"], x["niveau_A"]) == (True, True)


def test_repliques_toutes_egales_avec_des_erreurs():
    """§ 7.3 : 10 textes de 10 codes, chacun avec une erreur ; chaque réplique vaut 0,9 ; d = 10, n' = 10, e' = 1."""
    textes = [texte(i) for i in range(10)]
    couples = [couple(i, "25F%d" % j, FAUX if j == 1 else JUSTE, rang=j) for i in range(10) for j in range(1, 11)]
    s = ligne(estimation_pool.intervalles(couples, textes, repliques=500))["stricte"]
    assert s["degenere"] is True and s["percentile_5"] is None
    assert (s["effet_de_plan"], s["taille_effective"]) == (10.0, 10.0)
    assert s["erreurs_effectives"] == pytest.approx(1.0)
    assert s["borne_inferieure_95"] == pytest.approx(cp_par_somme(9, 10), abs=1e-9)


def test_aucun_juste():
    couples, textes = independants(20, 20)
    s = ligne(estimation_pool.intervalles(couples, textes, repliques=200))["stricte"]
    assert s["estimation"] == 0.0 and s["borne_inferieure_95"] == 0.0
    assert s["borne_superieure_95"] == pytest.approx(1 - 0.05 ** (1 / 20))


def test_repliques_sans_code_comptees():
    """Une famille présente dans 2 textes sur 10 : certaines répliques n'en tirent aucun ; elles sont comptées."""
    textes = [texte(i) for i in range(10)]
    couples = [couple(0, "25F1", JUSTE), couple(1, "25F1", FAUX)]
    s = ligne(estimation_pool.intervalles(couples, textes, repliques=1000))["stricte"]
    # probabilité qu'une réplique n'en tire aucun : 0,8 ** 10, soit environ 107 sur 1000
    assert 50 < s["repliques_sans_code"] < 170


def test_familles_systemes_vue_et_seuils():
    """Familles N3 par défaut (§ 6.1), préfixes demandés, couples sans famille comptés, vue O-c, seuils de rang."""
    textes = [texte(1), texte(2)]
    couples = [couple(1, "25F23(LION)", JUSTE, systeme="O", o_c=True, rang=1),
               couple(1, "25F3", FAUX, systeme="O", rang=12), couple(2, "41A1", FAUX), couple(2, "25", JUSTE)]
    res = estimation_pool.intervalles(couples, textes, seuils=[10], repliques=100)
    assert sorted({x["famille"] for x in res["lignes"]}) == ["25F", "41A"]
    assert res["couples_sans_famille_N3"] == 1 and res["methode"]["familles"] == "N3"
    assert ligne(res, systeme="O")["couples"] == 2 and ligne(res, systeme="O", seuil=10)["couples"] == 1
    assert ligne(res, systeme="O-c")["couples"] == 1 and ligne(res, systeme="O-c")["stricte"]["estimation"] == 1.0
    res = estimation_pool.intervalles(couples, textes, familles=["25F23", "73D", "73D"], repliques=100)
    assert res["couples_sans_famille_N3"] is None and res["methode"]["familles"] == ["25F23", "73D"]
    assert ligne(res, "25F23", "O")["couples"] == 1
    vide = ligne(res, "73D", "O")
    assert vide["couples"] == 0 and vide["stricte"]["estimation"] is None and vide["niveau_B"] is False
    assert vide["stricte"]["clopper_pearson"]["borne_inferieure_95"] is None
    with pytest.raises(pool.Erreur, match="vide"):
        estimation_pool.intervalles(couples, textes, familles=[""])


def test_entrees_incoherentes_refusees():
    couples, textes = independants(3, 1)
    with pytest.raises(pool.Erreur, match="absent des textes"):
        estimation_pool.intervalles(couples, textes[:2], repliques=10)
    with pytest.raises(pool.Erreur, match="double"):
        estimation_pool.intervalles(couples, textes + textes[:1], repliques=10)
    with pytest.raises(pool.Erreur, match="fiche"):
        estimation_pool.intervalles(couples, [{"langue": "fr"}], repliques=10)


def test_ligne_de_commande_champs_ajoutes(tmp_path):
    """La sortie gagne la clé « intervalles » ; les autres clés et les lignes ne changent pas."""
    textes = [texte(1), texte(2)]
    lignes_pool = [dict(texte(i), notation="25F%d" % i, rangs={"L0": 1}, rangs_u_k={}, o_c=False,
                        probabilite_fraction="1", reemploi=False, jugement=None, id="i%d" % i) for i in (1, 2)]
    (tmp_path / "pool.jsonl").write_text("".join(json.dumps(o) + "\n" for o in lignes_pool), encoding="utf-8")
    (tmp_path / "rapport_pool.json").write_text(json.dumps({"textes_retenus": textes, "ensemble_commun": {"fr": 4}}),
                                                encoding="utf-8")
    (tmp_path / "j.jsonl").write_text('{"id": "i1", "reponse": "juste", "specificite": "adequate"}\n'
                                      '{"id": "i2", "reponse": "fausse"}\n', encoding="utf-8")
    sortie = tmp_path / "res.json"
    subprocess.run([sys.executable, estimation_pool.__file__, "--dossier", str(tmp_path), "--jugements",
                    str(tmp_path / "j.jsonl"), "--sortie", str(sortie), "--famille", "25F", "--famille", "25F1",
                    "--repliques", "200", "--graine", "7"], check=True, capture_output=True)
    res = json.loads(sortie.read_text(encoding="utf-8"))
    assert set(res) == {"univers", "rapport_principal", "ensemble_commun", "lignes", "empreintes", "intervalles"}
    couples = estimation_pool.joindre(lignes_pool, pool.lire_jugements([str(tmp_path / "j.jsonl")]))
    assert res["lignes"] == estimation_pool.estimer(couples, textes, ensemble_commun={"fr": 4})
    i = res["intervalles"]
    assert (i["methode"]["repliques"], i["methode"]["graine"], i["methode"]["familles"]) == (200, 7, ["25F", "25F1"])
    assert ligne(i)["stricte"]["estimation"] == 0.5 and ligne(i, "25F1")["stricte"]["estimation"] == 1.0
    assert i["methode"]["plan_probabilites_egales"] is None and ligne(i)["statut_niveaux"] == "indicatif"
    subprocess.run([sys.executable, estimation_pool.__file__, "--dossier", str(tmp_path), "--jugements",
                    str(tmp_path / "j.jsonl"), "--sortie", str(tmp_path / "declare.json"), "--famille", "25F",
                    "--repliques", "2", "--plan-probabilites-egales", "L0"], check=True, capture_output=True)
    declare = json.loads((tmp_path / "declare.json").read_text(encoding="utf-8"))["intervalles"]
    assert declare["methode"]["plan_probabilites_egales"] == "L0" and ligne(declare)["statut_niveaux"] == "decisionnel"
    assert estimation_pool.main(["--dossier", str(tmp_path), "--jugements", str(tmp_path / "j.jsonl"), "--sortie",
                                 str(tmp_path / "refus.json"), "--repliques", "2", "--plan-probabilites-egales",
                                 "L0@10"]) == 1                                   # rang absent de --seuils
    assert not (tmp_path / "refus.json").exists()
    assert estimation_pool.main(["--dossier", str(tmp_path), "--jugements", str(tmp_path / "j.jsonl"), "--sortie",
                                 str(sortie), "--repliques", "1"]) == 1


@pytest.mark.parametrize("vues", [("L0", "L1a"), ("L1a", "L0"), ("L0", "L0")])
def test_ligne_de_commande_declaration_repetee_refusee(tmp_path, capsys, vues):
    """§ 7.3 : « La déclaration nomme la vue tirée » : une option répétée est refusée, aucune valeur n'est retenue."""
    sortie = tmp_path / "res.json"
    options = [o for v in vues for o in ("--plan-probabilites-egales", v)]
    assert estimation_pool.main(["--dossier", str(tmp_path), "--sortie", str(sortie)] + options) == 1
    assert "répétée" in capsys.readouterr().err
    assert not sortie.exists()


# ------------------------------------------------------------------ monotonie de la borne de décision (§ 7.3)
def par_blocs(comptes_de_faux, codes_par_texte):
    """Un bloc de `codes_par_texte` codes par texte, dont les `comptes_de_faux[t]` premiers sont faux."""
    textes = [texte(t) for t in range(len(comptes_de_faux))]
    couples = [couple(t, "25F%d" % j, FAUX if j < k else JUSTE)
               for t, k in enumerate(comptes_de_faux) for j in range(codes_par_texte)]
    return couples, textes


def cellule(couples, textes):
    return ligne(estimation_pool.intervalles(couples, textes, repliques=2))


def verifier_non_croissante(avant, apres, contexte):
    """Un juste devenu faux : aucune borne (stricte, large, basse, haute) ne monte, aucun niveau n'est gagné."""
    for g in ("stricte", "large"):
        for k in ("borne_inferieure_95", "borne_superieure_95"):
            assert apres[g][k] <= avant[g][k] + 1e-12, (contexte, g, k)
        assert apres[g]["effet_de_plan"] == avant[g]["effet_de_plan"], contexte      # d : la structure seule
    for niveau in ("niveau_B", "niveau_A"):
        assert avant[niveau] or not apres[niveau], (contexte, niveau)


@pytest.mark.parametrize("codes", [1, 4, 20])
@pytest.mark.parametrize("n_textes", [1, 10, 50, 60])
@pytest.mark.parametrize("concentre", [True, False])
def test_monotonie_sur_grille(n_textes, codes, concentre):
    """§ 7.3 : « la borne baisse toujours quand un juste devient faux » : erreurs ajoutées une à une, texte après texte
    (concentrées) ou à tour de rôle (dispersées)."""
    comptes = [0] * n_textes
    couples, textes = par_blocs(comptes, codes)
    avant = cellule(couples, textes)
    for i in range(min(n_textes * codes, 24)):
        t = i // codes if concentre else i % n_textes
        comptes[t] += 1
        couples, textes = par_blocs(comptes, codes)
        apres = cellule(couples, textes)
        verifier_non_croissante(avant, apres, (n_textes, codes, concentre, i + 1))
        assert apres["stricte"]["borne_inferieure_95"] < avant["stricte"]["borne_inferieure_95"]
        avant = apres


def test_monotonie_sur_structures_tirees_au_sort():
    """§ 7.3 : 1 000 structures (textes, codes par texte, poids, verdicts) tirées au sort ; à chaque pas, un juste devient
    faux (ou un trop général, qui ne change que la précision large)."""
    alea = random.Random(20261223)
    pas = 0
    for structure in range(1000):
        textes = [texte(t) for t in range(alea.randint(1, 12))]
        poids_egaux = alea.random() < 0.3
        taux_juste = alea.choice((0.5, 0.9, 0.99, 1.0))
        couples = []
        for t in range(len(textes)):
            for j in range(alea.randint(1, alea.choice((1, 3, 12)))):
                verdict = JUSTE if alea.random() < taux_juste else alea.choice((GENERAL, FAUX))
                pi = 1 if poids_egaux else Fraction(1, alea.choice((1, 2, 5, 20, 1000)))
                couples.append(couple(t, "25F%d" % j, verdict, pi))
        avant = cellule(couples, textes)
        for _ in range(3):
            justes = [c for c in couples if c["reponse"] == "juste"]
            if not justes:
                break
            alea.choice(justes).update(reponse="fausse", specificite=None)
            apres = cellule(couples, textes)
            verifier_non_croissante(avant, apres, structure)
            avant, pas = apres, pas + 1
    assert pas > 2500


def test_la_borne_ne_depend_pas_du_bootstrap():
    """§ 7.3 : le bootstrap « est publié, il ne décide pas » : autre graine, autre nombre de répliques, mêmes bornes."""
    couples, textes = par_blocs([4] + [0] * 59, 4)
    a, b = (ligne(estimation_pool.intervalles(couples, textes, repliques=r, graine=g))["stricte"]
            for r, g in ((2000, 1), (3, 2)))
    for k in ("borne_inferieure_95", "borne_superieure_95", "effet_de_plan", "taille_effective"):
        assert a[k] == b[k]


@pytest.mark.parametrize("erreurs", [0, 1])
def test_dix_textes_de_vingt_codes_rien_ne_passe(erreurs):
    """§ 7.3 : d = 20, n' = 10 : ni sans erreur (0,05^(1/10) = 0,741) ni avec une."""
    x = cellule(*par_blocs([erreurs] + [0] * 9, 20))
    s = x["stricte"]
    assert (x["couples"], s["effet_de_plan"], s["taille_effective"]) == (200, 20.0, 10.0)
    assert s["borne_inferieure_95"] <= 0.05 ** (1 / 10) + 1e-12
    assert (x["niveau_B"], x["niveau_A"]) == (False, False)


@pytest.mark.parametrize("pi", ["1", "1/7", "3/1000"])
def test_effet_de_plan_a_poids_egaux(pi):
    """§ 7.3 : « à poids égaux, d = Σ m_t² / n » (textes de 3, 1 et 4 codes : 26/8) ; « à un code par texte », poids
    égaux, d = 1."""
    textes = [texte(t) for t in range(3)]
    couples = [couple(t, "25F%d" % j, JUSTE, pi) for t, m in enumerate((3, 1, 4)) for j in range(m)]
    s = cellule(couples, textes)["stricte"]
    assert (s["effet_de_plan"], s["taille_effective"]) == (26 / 8, 64 / 26)
    textes = [texte(t) for t in range(200)]
    s = cellule([couple(t, "25F1", JUSTE, pi) for t in range(200)], textes)["stricte"]
    assert (s["effet_de_plan"], s["taille_effective"]) == (1.0, 200.0)


def test_un_code_de_poids_ecrasant_ne_qualifie_rien():
    """§ 7.3 : « un code de poids écrasant réduit donc n' presque à 1 ». 200 textes d'un code : 100 faux et 99 justes de
    poids 1, un juste de poids 10 000 : p = 10099/10199, d = 200 × (199 + 10⁸) / 10199², plus aucun niveau."""
    textes = [texte(t) for t in range(200)]
    couples = [couple(t, "25F1", FAUX if t < 100 else JUSTE, Fraction(1, 10000) if t == 199 else 1)
               for t in range(200)]
    x = cellule(couples, textes)
    s = x["stricte"]
    n = 10199 ** 2 / (199 + 10 ** 8)
    assert s["estimation"] == pytest.approx(10099 / 10199)
    assert s["effet_de_plan"] == pytest.approx(200 / n) and s["taille_effective"] == pytest.approx(n)
    assert 1 < s["taille_effective"] < 1.05
    assert s["borne_inferieure_95"] == pytest.approx(decision(s), abs=1e-12) and s["borne_inferieure_95"] < 0.1
    assert (x["niveau_B"], x["niveau_A"]) == (False, False)


def test_monotonie_sur_structures_a_poids_inegaux():
    """§ 7.3 : « d ne dépend pas des jugements : la borne baisse toujours quand un juste devient faux », sur 1 000
    structures dont les poids sont toutes inégaux. d recalculé ici à partir des W_t ; 1 <= d <= n."""
    alea = random.Random(20261224)
    pas = 0
    for structure in range(1000):
        textes = [texte(t) for t in range(alea.randint(2, 12))]
        taux_juste = alea.choice((0.5, 0.9, 0.99, 1.0))
        couples = []
        for t in range(len(textes)):
            for j in range(alea.randint(1, alea.choice((1, 1, 3, 12)))):
                verdict = JUSTE if alea.random() < taux_juste else alea.choice((GENERAL, FAUX))
                couples.append(couple(t, "25F%d" % j, verdict, Fraction(1, alea.choice((1, 2, 5, 20, 1000, 100000)))))
        couples[0]["pi"], couples[-1]["pi"] = Fraction(1), Fraction(1, 3)          # jamais tous égaux
        sommes = {}
        for c in couples:
            sommes[c["fiche"]] = sommes.get(c["fiche"], 0) + 1 / c["pi"]
        d = len(couples) * sum(w * w for w in sommes.values()) / sum(sommes.values()) ** 2
        assert 1 <= d <= len(couples)
        avant = cellule(couples, textes)
        assert avant["stricte"]["effet_de_plan"] == pytest.approx(float(d), rel=1e-12), structure
        for _ in range(3):
            justes = [c for c in couples if c["reponse"] == "juste"]
            if not justes:
                break
            alea.choice(justes).update(reponse="fausse", specificite=None)
            apres = cellule(couples, textes)
            verifier_non_croissante(avant, apres, structure)
            avant, pas = apres, pas + 1
    assert pas > 2500


# ------------------------------------------------------------------ règles écartées (§ 7.3, dernier alinéa des bornes)
# Documentation de ce qui n'est PLUS fait : ces fonctions rejouent ici les deux règles essayées le 23/12 ; le module ne
# les contient pas. Le percentile 5 du bootstrap et les multiplicités viennent du module.
def regle_ecartee(comptes_de_faux, codes, d_force, repliques=10000):
    """Minimum du percentile 5 et de Clopper-Pearson sur n / d, d estimé d'après les jugements (variance du bootstrap).
    Bootstrap dégénéré : d = n / nombre de textes (`d_force`, commit 21b8ffc1) ou d = 1 (commit 59ab3401, avec la
    « dispersion minimale » : 50 textes au moins, aucun au-delà de 10 % des codes)."""
    cles = ["%04d" % t for t in range(len(comptes_de_faux))]
    colonnes = estimation_pool.multiplicites({"fr": cles}, repliques)
    valeurs = sorted(sum((codes - k) * colonnes[c][r] for c, k in zip(cles, comptes_de_faux))
                     / (codes * len(cles)) for r in range(repliques))
    n = codes * len(cles)
    p = 1 - sum(comptes_de_faux) / n
    if valeurs[-1] - valeurs[0] <= 1e-9:
        d = codes if d_force else 1.0
        percentile = 1.0
    else:
        d = max(1.0, statistics.variance(valeurs) / (p * (1 - p) / n))
        percentile = estimation_pool.quantile(valeurs, 50)
    return min(percentile, estimation_pool.clopper_pearson_inferieure(n / d * p, n / d))


def test_regle_ecartee_effet_de_plan_force_non_monotone():
    """Premier contre-exemple : 10 textes de 20 codes, 0 erreur ne passait rien, 1 erreur passait A. La borne actuelle ne
    monte pas."""
    sans, avec = [0] * 10, [1] + [0] * 9
    assert regle_ecartee(sans, 20, True) < 0.92 and regle_ecartee(avec, 20, True) >= 0.95
    a, b = (cellule(*par_blocs(c, 20)) for c in (sans, avec))
    verifier_non_croissante(a, b, "10 x 20")
    assert b["niveau_B"] is False


@pytest.mark.parametrize("n_textes,codes", [(60, 4), (50, 20)])
def test_regle_ecartee_dispersion_minimale_non_monotone(n_textes, codes):
    """Second contre-exemple, dans la dispersion minimale : un texte à 4 erreurs, puis une cinquième erreur dans un autre
    texte : la dispersion des erreurs baisse le d estimé et la borne écartée montait. La borne actuelle baisse."""
    avant = [4] + [0] * (n_textes - 1)
    apres = [4, 1] + [0] * (n_textes - 2)
    assert regle_ecartee(apres, codes, False) > regle_ecartee(avant, codes, False)
    a, b = (cellule(*par_blocs(c, codes)) for c in (avant, apres))
    assert b["stricte"]["borne_inferieure_95"] < a["stricte"]["borne_inferieure_95"]
    verifier_non_croissante(a, b, (n_textes, codes))


def mixte(n, pi_dernier=1, erreurs=0):
    """n couples d'un texte chacun, le dernier à la probabilité `pi_dernier`."""
    couples, textes = independants(n, erreurs)
    couples[-1]["pi"] = Fraction(pi_dernier)
    return couples, textes


@pytest.mark.parametrize("plan,attendu", [(None, "indicatif"), ("L0", "decisionnel")])
def test_statut_vient_du_plan_declare(plan, attendu):
    """§ 7.3 : des pi tirés égaux ne prouvent pas le plan ; les niveaux ne dépendent pas de la déclaration."""
    res = estimation_pool.intervalles(*independants(200, 0), repliques=2, plan_probabilites_egales=plan)
    for langue in ("fr", "globale"):
        x = ligne(res, langue=langue)
        assert x["probabilites_egales"] is True
        assert x["statut_niveaux"] == (None if langue == "globale" else attendu)
    assert ligne(res)["niveau_A"] is True
    assert res["methode"]["plan_probabilites_egales"] == plan
    assert "plan_probabilites_egales" in res["methode"]["statut_niveaux"]


@pytest.mark.parametrize("verdict", [JUSTE, FAUX, ("indecidable", None)], ids=["juste", "fausse", "indecidable"])
def test_plan_declare_contredit(verdict):
    """§ 7.3 : un pi différent dans la même cellule, même sur un indécidable, contredit la déclaration ; une autre
    famille peut avoir son propre pi."""
    couples, textes = independants(5, 0)
    autres = couples + [couple(0, "25F1", verdict, "1/2")]
    with pytest.raises(pool.Erreur, match="contredit"):
        estimation_pool.intervalles(autres, textes, repliques=2, plan_probabilites_egales="L0")
    ailleurs = estimation_pool.intervalles(couples + [couple(0, "11H1", verdict, "1/2")], textes, repliques=2,
                                           plan_probabilites_egales="L0")
    assert ligne(ailleurs)["statut_niveaux"] == "decisionnel"
    x = ligne(estimation_pool.intervalles(*mixte(5, "1/2"), repliques=2))
    assert x["probabilites_egales"] is False and x["statut_niveaux"] == "indicatif"


def vues_melees():
    """Cinq textes : un code vu par L0 (rang 1), L1a (rang 20) et O (vue O-c) ; un code de L1a seul, de pi = 1/2."""
    couples, textes = independants(5, 0)
    for c in couples:
        c["rangs"] = c["rangs_u_k"] = {"L0": 1, "L1a": 20, "O": 1}
        c["o_c"] = True
    return couples + [couple(0, "25F2", JUSTE, "1/2", rang=30, systeme="L1a")], textes


@pytest.mark.parametrize("vue", ["L0", "L0@10", "O", "O@10", "O-c"])
def test_seules_les_lignes_de_la_vue_declaree_sont_decisionnelles(vue):
    """§ 7.3 : la déclaration nomme la vue tirée (système et seuil) ; les autres vues restent indicatives. Le code de
    L1a seul, hors de la vue déclarée, la fait refuser ; sans lui, elle est admise."""
    couples, textes = vues_melees()
    with pytest.raises(pool.Erreur, match="code hors de la vue déclarée"):
        estimation_pool.intervalles(couples, textes, seuils=[10, 50], repliques=2, plan_probabilites_egales=vue)
    res = estimation_pool.intervalles(couples[:-1], textes, seuils=[10, 50], repliques=2, plan_probabilites_egales=vue)
    assert res["methode"]["plan_probabilites_egales"] == vue
    for x in res["lignes"]:
        nom = x["systeme"] if x["seuil"] is None else "%s@%d" % (x["systeme"], x["seuil"])
        if x["langue"] == "globale" or x["probabilites_egales"] is None:
            assert x["statut_niveaux"] is None, nom
        else:
            assert x["statut_niveaux"] == ("decisionnel" if nom == vue else "indicatif"), nom
    assert ligne(res, systeme="L1a", seuil=10)["statut_niveaux"] is None               # aucun code au rang <= 10


def tire_sur_l0():
    """Contre-exemple r1 de la revue de la PR 105 : 100 codes justes de L0 et L1a, 100 codes faux de L0 seul, tirés sur
    L0 à pi = 1/2."""
    textes = [texte(i) for i in range(200)]
    couples = [couple(i, "25F1", JUSTE if i < 100 else FAUX, "1/2") for i in range(200)]
    for c in couples[:100]:
        c["rangs"] = c["rangs_u_k"] = {"L0": 1, "L1a": 1}
    return couples, textes


def test_declaration_d_une_vue_non_tiree_refusee():
    """§ 7.3 : tout code tiré de la cellule appartient à la vue déclarée."""
    with pytest.raises(pool.Erreur, match="code hors de la vue déclarée : famille 25F, vue L1a, langue fr, 100 "):
        estimation_pool.intervalles(*tire_sur_l0(), repliques=2, plan_probabilites_egales="L1a")
    res = estimation_pool.intervalles(*tire_sur_l0(), repliques=2, plan_probabilites_egales="L0")
    assert ligne(res)["statut_niveaux"] == "decisionnel"
    assert ligne(res, systeme="L1a")["statut_niveaux"] == "indicatif"


@pytest.mark.parametrize("vue,change", [
    ("L0", {"rangs": {"L1a": 1}}),                     # système absent
    ("L0@10", {"rangs": {"L0": 11}}),                  # rang au-delà du seuil
    ("O-c", {"rangs": {"O": 1}, "o_c": False}),        # o_c faux
    ("O-c", {"rangs": {"L0": 1}, "o_c": True}),        # O absent
], ids=["systeme", "rang", "o_c", "sans_O"])
@pytest.mark.parametrize("verdict", [JUSTE, ("indecidable", None)], ids=["juste", "indecidable"])
def test_un_code_hors_de_la_vue_suffit(vue, change, verdict):
    """§ 7.3 : un seul code hors de la vue, même indécidable, fait refuser la déclaration."""
    couples, textes = independants(5, 0)
    for c in couples:
        c["rangs"] = c["rangs_u_k"] = {"L0": 10, "O": 1}
        c["o_c"] = True
    autre = dict(couple(0, "25F2", verdict, o_c=True), **change)
    autre["rangs_u_k"] = autre["rangs"]
    res = estimation_pool.intervalles(couples, textes, seuils=[10], repliques=2, plan_probabilites_egales=vue)
    assert [x["statut_niveaux"] for x in res["lignes"] if x["langue"] == "fr"].count("decisionnel") == 1
    with pytest.raises(pool.Erreur, match="code hors de la vue déclarée"):
        estimation_pool.intervalles(couples + [autre], textes, seuils=[10], repliques=2, plan_probabilites_egales=vue)


def test_code_hors_de_la_vue_dans_une_famille_non_demandee():
    """§ 7.3 : tout code du pool appartient à la vue déclarée, même dans une famille absente de `familles`."""
    couples, textes = independants(5, 0)
    autre = couple(0, "11H1", JUSTE, systeme="L1a")
    with pytest.raises(pool.Erreur, match="code hors de la vue déclarée : famille 11H, "):
        estimation_pool.intervalles(couples + [autre], textes, familles=["25F"], repliques=2,
                                    plan_probabilites_egales="L0")


def test_appartenance_dans_l_univers_choisi():
    """§ 7.3 : la vue est celle de l'univers des lignes (rangs de U-K pour u_k)."""
    couples, textes = independants(3, 0)
    couples[0]["rangs_u_k"] = {}
    res = estimation_pool.intervalles(couples, textes, repliques=2, plan_probabilites_egales="L0")
    assert ligne(res)["statut_niveaux"] == "decisionnel"
    with pytest.raises(pool.Erreur, match="code hors de la vue déclarée"):
        estimation_pool.intervalles(couples, textes, "u_k", repliques=2, plan_probabilites_egales="L0")


@pytest.mark.parametrize("vue", ["L1a", "L1a@50"])
def test_vue_declaree_contredite(vue):
    """§ 7.3 : des pi différents dans la cellule famille × langue de la vue déclarée."""
    with pytest.raises(pool.Erreur, match="contredit"):
        estimation_pool.intervalles(*vues_melees(), seuils=[10, 50], repliques=2, plan_probabilites_egales=vue)


@pytest.mark.parametrize("demandee,justes,autre", [
    ("25", "25F1", "25G1"),                            # famille plus large que N3
    ("2", "25F1", "25G1"),                             # niveau N1
    ("31", "31A1", "31<n>"),                           # code sans famille N3
], ids=["25", "2", "31_sans_N3"])
def test_famille_demandee_a_probabilites_inegales_refusee(demandee, justes, autre):
    """§ 7.3 : même probabilité dans chaque famille demandée × langue (contre-exemples B1 de la revue de la PR 106 :
    200 codes justes à pi = 1 et un indécidable à pi = 1/200 d'une autre famille N3, ou sans N3)."""
    couples, textes = independants(200, 0, justes)
    lourd = couple(0, autre, ("indecidable", None), "1/200")
    with pytest.raises(pool.Erreur, match="contredit : famille %s, vue L0, langue fr, 2 .*de 1/200 à 1" % demandee):
        estimation_pool.intervalles(couples + [lourd], textes, familles=[demandee], repliques=2,
                                    plan_probabilites_egales="L0")
    egal = dict(lourd, pi=Fraction(1))                 # témoin : à pi égal, la déclaration est admise
    res = estimation_pool.intervalles(couples + [egal], textes, familles=[demandee], repliques=2,
                                      plan_probabilites_egales="L0")
    assert ligne(res, famille=demandee)["statut_niveaux"] == "decisionnel"
    sans_declaration = estimation_pool.intervalles(couples + [lourd], textes, familles=[demandee], repliques=2)
    assert ligne(sans_declaration, famille=demandee)["statut_niveaux"] == "indicatif"


def test_famille_n3_controlee_meme_si_non_demandee():
    """§ 7.3 : chaque famille N3 du pool × langue est contrôlée, sortie ou non."""
    couples, textes = independants(5, 0)
    autres = couples + [couple(0, "11H1", JUSTE), couple(1, "11H2", JUSTE, "1/2")]
    with pytest.raises(pool.Erreur, match="contredit : famille 11H, "):
        estimation_pool.intervalles(autres, textes, familles=["25F"], repliques=2, plan_probabilites_egales="L0")


def test_famille_demandee_probabilites_differentes_entre_langues_admises():
    """§ 7.3 : le contrôle est par famille demandée × langue ; les langues peuvent avoir chacune leur pi."""
    couples, textes = independants(5, 0)
    textes += [texte(i, "en") for i in range(5)]
    couples += [couple(i, "25G1", JUSTE, "1/2", langue="en") for i in range(5)]
    res = estimation_pool.intervalles(couples, textes, familles=["25"], repliques=2, plan_probabilites_egales="L0")
    for langue in ("fr", "en"):
        assert ligne(res, famille="25", langue=langue)["statut_niveaux"] == "decisionnel"


@pytest.mark.parametrize("vue", ["L2", "l0", "", "L0@", "L0@20", "L0@010", "L0@10@10", "@10", "O-c@10", "L0 "])
def test_vue_inconnue(vue):
    """§ 7.3 : la vue déclarée est celle d'une ligne de la sortie, sinon Erreur."""
    with pytest.raises(pool.Erreur, match="vue inconnue"):
        estimation_pool.intervalles(*independants(3, 0), seuils=[10], repliques=2, plan_probabilites_egales=vue)


@pytest.mark.parametrize("valeur", [True, False, 0, 1, ["L0"], ("L0", None)])
def test_declaration_sans_nom_de_vue(valeur):
    """§ 7.3 : la déclaration nomme la vue ; un booléen (ancienne interface) n'est pas interprété."""
    with pytest.raises(pool.Erreur, match="doit nommer la vue"):
        estimation_pool.intervalles(*independants(3, 0), repliques=2, plan_probabilites_egales=valeur)


@pytest.mark.parametrize("plan", [None, "L0"])
def test_cellule_sans_code_decide_sans_statut(plan):
    """§ 7.3 : sans code décidé, ni égalité à vide ni statut."""
    couples, textes = independants(3, 0)
    for c in couples:
        c["reponse"] = "indecidable"
    x = ligne(estimation_pool.intervalles(couples, textes, repliques=2, plan_probabilites_egales=plan))
    assert x["probabilites_egales"] is None and x["statut_niveaux"] is None


@pytest.mark.parametrize("borne,seuil,ecrite", [(0.9, 0.92, "0.900000"), (0.91999, 0.92, "0.919990"),
                                                (0.92 - 5e-10, 0.92, repr(0.92 - 5e-10))])
def test_raison_n_affiche_pas_une_borne_egale_au_seuil(borne, seuil, ecrite):
    assert estimation_pool.niveaux(borne)["raison_niveau_B"] == "borne de décision %s < %.2f" % (ecrite, seuil)


def test_beta_incomplete_au_seuil_de_symetrie_sans_recursion():
    """§ 7.3 (loi bêta) : à un ulp du seuil de symétrie, les deux côtés le dépassaient et l'appel bouclait."""
    a, b = 7.179231987488287, 7.905642649984382
    borne = estimation_pool.clopper_pearson_inferieure(a, b)
    assert 0 < borne < 1
    assert estimation_pool.beta_incomplete_regularisee(borne, a, b - a + 1) == pytest.approx(0.05, abs=1e-12)
    # x au-delà du seuil mais 1 - x arrondi à 1 : la valeur reste définie
    assert 0 <= estimation_pool.beta_incomplete_regularisee(1e-17, 1e-20, 1e20) <= 1


@pytest.mark.parametrize("nom,seuil", [("B", 0.92), ("A", 0.95)])
def test_borne_sous_le_seuil_sans_tolerance(nom, seuil):
    """§ 7.2, R1 : « >= seuil » ; une borne à 5e-10 sous le seuil n'atteint pas le niveau."""
    assert estimation_pool.niveaux(seuil - 5e-10)["niveau_" + nom] is False
    assert estimation_pool.niveaux(seuil)["niveau_" + nom] is True


@pytest.mark.parametrize("pi", [0, -1, 2, Fraction(3, 2), float("nan"), float("inf"), True, None, "1/2"])
def test_probabilite_d_inclusion_invalide(pi):
    """§ 3.2 : 0 < pi <= 1, nombre fini, non booléen ; sinon Erreur, dans `intervalles` comme dans `estimer`."""
    couples, textes = independants(3, 0)
    couples[1]["pi"] = pi
    with pytest.raises(pool.Erreur, match="probabilité d'inclusion"):
        estimation_pool.intervalles(couples, textes, repliques=10)
    with pytest.raises(pool.Erreur, match="probabilité d'inclusion"):
        estimation_pool.estimer(couples, textes)


@pytest.mark.parametrize("ecrit", ["0", "-1/2", "2", "1/0", "nan", "x", True, None])
def test_probabilite_d_inclusion_invalide_dans_le_pool(ecrit):
    """§ 3.2 : la valeur écrite dans le pool est refusée dès la jointure."""
    ligne_pool = {"id": "c1", "reemploi": False, "probabilite_fraction": ecrit}
    with pytest.raises(pool.Erreur, match="probabilité d'inclusion"):
        estimation_pool.joindre([ligne_pool], {"c1": JUSTE})
