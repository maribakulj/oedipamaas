"""Tests de l'intervalle simultané de Clopper-Pearson (Bonferroni), d'après la décision de l'orchestration (délégation « intervalle-garanti ») :
  - par strate, Clopper-Pearson exact ; simultanéité par Bonferroni ; bornes de la précision = somme W_h L_h, somme W_h U_h (W_h = poids de volume) ;
  - strates sans couple jugé : [0 ; 1], comptées dans H, déclarées ;
  - couverture >= 95 % garantie, estimation ponctuelle dans l'intervalle ;
  - grandeurs de transition : borne conservatrice par la même construction (arithmétique d'intervalles).

    python3 -B -m pytest -q -p no:cacheprovider tests/test_intervalle_garanti.py
"""
import itertools
import pathlib
import sys

import numpy as np
import pytest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'scripts'))
import mesurer_v2 as M  # noqa: E402


def test_cp_queue_egale_clopper_pearson_entier():
    for x, n, alpha in ((0, 20, 0.0036), (3, 20, 0.01), (20, 20, 0.0036), (7, 150, 0.002), (1, 15, 0.0125)):
        lo, hi = M.cp_queue(x, n, alpha / 2)
        ref = M.cp_binom_upper_lower(x, n, alpha)
        assert abs(lo - ref[0]) < 1e-9 and abs(hi - ref[1]) < 1e-9
    assert M.cp_queue(0, 0, 0.01) == (0.0, 1.0)


def test_une_strate_sans_indecidable_c_est_clopper_pearson_a_alpha_sur_2():
    # une seule strate (H = 1), tirage partiel, aucun indécidable : 2 intervalles (p et c) de niveau 1 - alpha/2
    r = M.intervalle_garanti_precision([3], [17], [0], [1000])
    lo, hi = M.cp_queue(3, 20, 0.05 / 4)
    assert r['H'] == 1 and r['intervalles_simultanes'] == 2
    assert r['intervalle'][0] <= lo + 1e-12 and r['intervalle'][1] >= hi - 1e-12      # la boîte sur M ne rétrécit jamais p
    # la forme littérale (1 - alpha/H par strate) est exactement le Clopper-Pearson à alpha
    ll, hl = M.cp_queue(3, 20, 0.05 / 2)
    assert abs(r['precision_litterale'][0] - ll) < 1e-12 and abs(r['precision_litterale'][1] - hl) < 1e-12


def test_forme_litterale_somme_W_L_et_W_U():
    J, F, N = [0, 3, 1], [20, 17, 9], [1000, 100, 50]
    r = M.intervalle_garanti_precision(J, F, [0, 0, 0], N)
    W = np.array(N) / sum(N)
    q = 0.05 / (2 * 3)
    L = sum(w * M.cp_queue(j, j + f, q)[0] for w, j, f in zip(W, J, F))
    U = sum(w * M.cp_queue(j, j + f, q)[1] for w, j, f in zip(W, J, F))
    assert abs(r['precision_litterale'][0] - L) < 1e-12 and abs(r['precision_litterale'][1] - U) < 1e-12
    assert abs(r['niveau_par_strate_litteral'] - (1 - 0.05 / 3)) < 1e-15
    # l'intervalle garanti publié contient la forme littérale (ses intervalles sont plus larges : 2H au lieu de H, et la boîte sur les poids)
    assert r['intervalle'][0] <= L + 1e-12 and r['intervalle'][1] >= U - 1e-12


def test_strate_sans_couple_tire_borne_0_1_comptee_dans_H():
    # la strate 2 (400 couples du domaine sur 1500) n'a rien de tiré : bornes [0 ; 1], comptée dans H, déclarée
    r = M.intervalle_garanti_precision([2, 1, 0], [18, 9, 0], [0, 0, 0], [1000, 100, 400])
    assert r['H'] == 3 and r['strates_sans_couple_tire'] == 1 and r['volume_strates_sans_couple_tire'] == 400
    assert abs(r['part_du_volume_sans_couple_tire'] - 400 / 1500) < 1e-15
    # borne haute : au moins le poids de la strate non tirée (p = 1)
    assert r['intervalle'][1] >= 400 / 1500
    # borne basse : p = 0 dans la strate non tirée
    r0 = M.intervalle_garanti_precision([2, 1], [18, 9], [0, 0], [1000, 100])
    assert r['intervalle'][0] <= r0['intervalle'][0] + 1e-12


def test_strate_recensee_sans_incertitude():
    r = M.intervalle_garanti_precision([2, 5], [8, 15], [0, 0], [10, 20])
    assert r['strates_recensees'] == 2
    exact = 7 / 30
    assert abs(r['intervalle'][0] - exact) < 1e-12 and abs(r['intervalle'][1] - exact) < 1e-12


def test_domaine_vide():
    assert M.intervalle_garanti_precision([0, 0], [0, 0], [0, 0], [0, 0]) is None
    assert M.intervalle_garanti_justes([0, 0], [0, 0], [0, 0], [0, 0]) is None


def test_incoherence_arrete_sans_repli():
    with pytest.raises(SystemExit):
        M.intervalle_garanti_precision([5], [20], [0], [10])


def test_extremum_rapport_contre_tous_les_sommets():
    rng = np.random.default_rng(3)
    for _ in range(300):
        H = int(rng.integers(1, 6))
        p = rng.uniform(0, 1, H)
        lo = rng.uniform(0, 50, H)
        hi = lo + rng.uniform(0, 80, H)
        for maximiser in (False, True):
            brute = None
            for choix in itertools.product((0, 1), repeat=H):
                m = np.where(np.array(choix) == 1, hi, lo)
                if m.sum() <= 0:
                    continue
                r = float((m * p).sum() / m.sum())
                brute = r if brute is None else (max(brute, r) if maximiser else min(brute, r))
            got = M._extremum_rapport(list(p), list(lo), list(hi), maximiser)
            assert (got is None and brute is None) or abs(got - brute) < 1e-12


def _couvre(N, n, K, Ukind, reps, seed, I_pop=None):
    """Fréquence de couverture de P = J/(J+F) de la population. Indécidables tirés d'abord, puis les justes parmi les jugés."""
    rng = np.random.default_rng(seed)
    N, n, K = np.array(N), np.array(n), np.array(K)
    U = np.zeros_like(N) if I_pop is None else np.array(I_pop)
    Mj = N - U
    P = K.sum() / Mj.sum()
    c = ponct_hors = 0
    for _ in range(reps):
        Iu = rng.hypergeometric(U, N - U, n)
        J = rng.hypergeometric(K, Mj - K, n - Iu)
        F = n - Iu - J
        if (J + F).sum() == 0:
            continue
        r = M.intervalle_garanti_precision(J, F, Iu, N)
        c += int(r['intervalle'][0] <= P <= r['intervalle'][1])
    return c / reps


def test_couverture_garantie_taux_faibles_strate_dominante():
    # le cas de l'orchestration : strate de 72 % du volume avec 20 tirés, taux vrai de 2 %
    N, n = [51195, 13830, 2088, 1145], [20, 15, 15, 15]
    K = [round(0.02 * x) for x in N]
    assert _couvre(N, n, K, None, 1500, 11) >= 0.95
    K = [round(0.005 * x) for x in N]
    assert _couvre(N, n, K, None, 1500, 12) >= 0.95


def test_couverture_garantie_avec_indecidables_inegaux():
    N, n = [3000, 800, 150], [25, 20, 15]
    U = [300, 0, 60]                                  # indécidables concentrés dans deux strates
    K = [round(0.05 * (a - u)) for a, u in zip(N, U)]
    K[2] = round(0.45 * (150 - 60))
    assert _couvre(N, n, K, None, 1500, 13, U) >= 0.95


def test_estimation_ponctuelle_etendue_et_declaree():
    r = M.intervalle_garanti_precision([0, 3], [20, 17], [0, 0], [1000, 100], p_point=0.9)
    assert r['etendu_pour_inclure_l_estimation_ponctuelle'] is True and r['intervalle'][1] >= 0.9
    r = M.intervalle_garanti_precision([0, 3], [20, 17], [0, 0], [1000, 100], p_point=0.05)
    assert r['etendu_pour_inclure_l_estimation_ponctuelle'] is False


def test_justes_totaux_bornes_deterministes_et_couverture():
    # au moins les justes tirés, au plus N - non-justes tirés ; strate non tirée : [0 ; N]
    r = M.intervalle_garanti_justes([2, 0], [18, 0], [0, 0], [1000, 300])
    assert r['intervalle'][0] >= 2 and r['intervalle'][1] <= 1000 - 18 + 300
    rng = np.random.default_rng(5)
    N, n = np.array([2000, 400, 90]), np.array([20, 15, 15])
    K = np.array([40, 20, 40])
    c = 0
    for _ in range(1500):
        J = rng.hypergeometric(K, N - K, n)
        F = n - J
        iv = M.intervalle_garanti_justes(J, F, np.zeros(3, int), N)['intervalle']
        c += int(iv[0] <= K.sum() <= iv[1])
    assert c / 1500 >= 0.95


def test_combinaison_intervalles_signes():
    assert M.combinaison_intervalles_garantis([[0.2, 0.3], [0.1, 0.15]], [1.0, -1.0]) == pytest.approx([0.05, 0.2])
    assert M.combinaison_intervalles_garantis([[0.2, 0.3], None], [1.0, -1.0]) is None
    v = M.combinaison_intervalles_garantis([[0.0, 1.0], [0.0, 1.0], [0.0, 1.0], [0.0, 1.0]], [-0.5, 0.5, 0.5, -0.5])
    assert v == pytest.approx([-1.0, 1.0])


def test_zero_juste_le_cas_de_l_orchestration_est_large_et_publie_tel_quel():
    # 20 tirés sur 51 195 (72 %), aucun juste : la borne haute vaut au moins 0,72 x (1 - (0,05/56)^(1/20))
    r = M.intervalle_garanti_precision([0, 0], [20, 15], [0, 0], [51195, 19800])
    assert r['intervalle'][0] == 0.0
    w = 51195 / (51195 + 19800)
    assert r['intervalle'][1] >= w * (1 - (0.05 / 8) ** (1 / 20)) - 1e-9
