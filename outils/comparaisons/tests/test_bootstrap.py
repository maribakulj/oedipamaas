"""Tests de la borne de précision selon le plan de tirage (bootstrap par texte), d'après
BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.2 et § 7.3 (version de la PR 103 : borne de décision). Données factices ; les
valeurs attendues viennent du protocole ou d'un calcul fait ici."""
import json
import math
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
    """Borne (b) du § 7.3, recalculée à partir de l'estimation et de la taille effective publiées."""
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
def test_reperes_des_niveaux_sur_codes_independants(n, erreurs, b, a):
    """§ 7.2 : sur 200 codes indépendants, au plus 9 erreurs pour B et 4 pour A ; § 7.3 : la borne (b) garantit qu'aucun
    plan ne qualifie plus facilement, le percentile du bootstrap n'est jamais employé seul."""
    couples, textes = independants(n, erreurs)
    x = ligne(estimation_pool.intervalles(couples, textes))
    s = x["stricte"]
    assert (x["niveau_B"], x["niveau_A"]) == (b, a), s
    assert s["effet_de_plan"] >= 1 and s["taille_effective"] <= n
    assert s["borne_inferieure_95"] == pytest.approx(min(s["percentile_5"], decision(s)))
    assert s["borne_inferieure_95"] <= cp_par_somme(n - erreurs, n) + 1e-9


def test_textes_justes_ou_faux_en_bloc():
    """40 textes de 10 couples, 4 textes entièrement faux : d vaut environ 10 (les couples d'un texte), n' tombe vers
    40 pour 400 codes, et la borne est sous le repère d'indépendance."""
    textes = [texte(i) for i in range(40)]
    couples = [couple(i, "25F%d" % j, FAUX if i < 4 else JUSTE, rang=j) for i in range(40) for j in range(1, 11)]
    x = ligne(estimation_pool.intervalles(couples, textes))
    s = x["stricte"]
    assert (x["textes"], x["textes_du_tirage"], x["couples"], s["estimation"]) == (40, 40, 400, 0.9)
    assert 8.5 < s["effet_de_plan"] < 11.5 and 35 < s["taille_effective"] < 47
    assert s["taille_effective"] == pytest.approx(x["couples"] / s["effet_de_plan"])
    assert s["borne_inferieure_95"] == pytest.approx(min(s["percentile_5"], decision(s)))
    assert s["borne_inferieure_95"] < s["clopper_pearson"]["borne_inferieure_95"] - 0.03
    assert s["borne_superieure_95"] >= s["percentile_95"]
    assert s["clopper_pearson"]["justes"] == 360 and s["clopper_pearson"]["n"] == 400
    assert x["niveau_B"] is False and "borne de décision" in x["raison_niveau_B"]


def test_memes_comptes_groupes_par_texte_perdent_le_niveau():
    """§ 7.3 : 200 codes et 8 erreurs passent B s'ils sont indépendants ; groupés (50 textes de 4 codes, 2 textes
    entièrement faux), d > 1, la borne est plus basse et B n'est plus atteint."""
    couples, textes = independants(200, 8)
    seul = ligne(estimation_pool.intervalles(couples, textes))
    textes = [texte(i) for i in range(50)]
    couples = [couple(i, "25F%d" % j, FAUX if i < 2 else JUSTE, rang=j) for i in range(50) for j in range(1, 5)]
    groupe = ligne(estimation_pool.intervalles(couples, textes))
    assert seul["stricte"]["estimation"] == groupe["stricte"]["estimation"] == 0.96
    assert groupe["stricte"]["effet_de_plan"] > 2
    assert groupe["stricte"]["borne_inferieure_95"] < seul["stricte"]["borne_inferieure_95"] - 0.02
    assert seul["niveau_B"] is True and groupe["niveau_B"] is False


def test_poids_inegaux_augmentent_l_effet_de_plan():
    """§ 7.3 : 100 textes de poids 1 et 100 de poids 10, un code chacun, 5 erreurs de poids 10 : p = 1 - 50/1100. La
    variance linéarisée du ratio, calculée ici, donne d d'environ 1,8 ; la borne tombe sous B, alors que les comptes
    bruts (5 sur 200) passeraient."""
    textes = [texte(i) for i in range(200)]
    poids = [1] * 100 + [10] * 100
    faux = set(range(100, 105))
    couples = [couple(i, "25F1", FAUX if i in faux else JUSTE, Fraction(1, poids[i])) for i in range(200)]
    x = ligne(estimation_pool.intervalles(couples, textes))
    s = x["stricte"]
    p = 1 - 50 / 1100
    variance = sum(w ** 2 * ((i not in faux) - p) ** 2 for i, w in enumerate(poids)) / 1100 ** 2
    attendu = variance / (p * (1 - p) / 200)
    assert s["estimation"] == pytest.approx(p) and 1.7 < attendu < 1.9
    assert s["effet_de_plan"] == pytest.approx(attendu, rel=0.08)
    assert s["taille_effective"] == pytest.approx(200 / s["effet_de_plan"])
    assert s["borne_inferieure_95"] == pytest.approx(min(s["percentile_5"], decision(s)))
    assert s["borne_inferieure_95"] < 0.92 < s["clopper_pearson"]["borne_inferieure_95"]
    assert x["niveau_B"] is False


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
            assert l[g]["effet_de_plan"] >= 1
            assert l[g]["borne_inferieure_95"] <= decision(l[g]) + 1e-12
    assert fr["stricte"]["estimation"] == pytest.approx(1 / 26) and fr["large"]["estimation"] == pytest.approx(6 / 26)
    assert (fr["couples"], fr["indecidables"], fr["textes"]) == (3, 1, 2)
    assert fr["stricte"]["clopper_pearson"]["justes"] == 1 and fr["large"]["clopper_pearson"]["justes"] == 2
    g = ligne(res, langue="globale")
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
    # § 7.3 : avec trois textes, la borne retenue est la plus basse (en haut : la plus haute) des deux
    p = 21 / 27
    moyenne = math.fsum(valeurs) / 1000
    d = max(1.0, math.fsum((v - moyenne) ** 2 for v in valeurs) / 999 / (p * (1 - p) / 4))
    n = 4 / d
    cp_bas = estimation_pool.quantile_beta(0.05, n * p, n * (1 - p) + 1)
    cp_haut = estimation_pool.quantile_beta(0.95, n * p + 1, n * (1 - p))
    assert s["effet_de_plan"] == pytest.approx(d)
    assert s["borne_inferieure_95"] == pytest.approx(min(valeurs[49], cp_bas))
    assert s["borne_superieure_95"] == pytest.approx(max(valeurs[949], cp_haut))
    assert s["bilaterale_95"] == pytest.approx([valeurs[24], valeurs[974]])


def test_strates_de_langue_conservees():
    """§ 7.3 : rééchantillonnage dans chaque strate. fr tout juste, en tout faux, un couple par texte : chaque réplique
    stratifiée a la même précision globale (un tirage non stratifié la ferait varier)."""
    textes = [texte(i, lg) for lg in ("fr", "en") for i in range(5)]
    couples = [couple(i, "25F1", JUSTE if lg == "fr" else FAUX, langue=lg) for lg in ("fr", "en") for i in range(5)]
    g = ligne(estimation_pool.intervalles(couples, textes, repliques=300), langue="globale")
    s = g["stricte"]
    assert s["estimation"] == 0.5 and s["degenere"] is True
    # répliques toutes égales avec des erreurs : d = 1 (plancher), la borne (b) seule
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
def test_aucune_erreur_borne_de_clopper_pearson_seule(n, b, a):
    """§ 7.3 : « sans erreur observée, le bootstrap dégénéré est ignoré et seule la borne (b) compte » : 0,05^(1/n')."""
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
    """§ 7.3 : « 200 codes justes venus d'un seul texte valent une observation, et ne qualifient rien » : d = n / nombre
    de textes de la cellule, que le tirage compte ou non d'autres textes sans code de la famille."""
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
    """§ 7.3 : « ou toutes les répliques égales » : 10 textes de 10 codes, chacun avec une erreur ; chaque réplique vaut
    0,9, donc d = 100 / 10, n' = 10, e' = 1."""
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
    assert estimation_pool.main(["--dossier", str(tmp_path), "--jugements", str(tmp_path / "j.jsonl"), "--sortie",
                                 str(sortie), "--repliques", "1"]) == 1
