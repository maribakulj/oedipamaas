"""Tests de fumée des intervalles de Korn-Graubard, de Wilson à taille effective et de R_f (sans donnée de campagne).

    python3 -B -m pytest -q -p no:cacheprovider tests/test_intervalle_kg.py

Ils vérifient des propriétés mathématiques (valeurs de référence des lois de Student et Bêta, variance d'un tirage aléatoire simple, déclaration du cas
n_eff = n), pas la couverture : celle-ci est dans couverture.json (simuler_couverture.py).
"""
import math
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'scripts'))
import mesurer_v2 as M  # noqa: E402


def test_student_97_5():
    for df, ref in ((1, 12.7062047), (2, 4.302653), (10, 2.228139), (30, 2.042272), (120, 1.979930)):
        assert abs(M.t_ppf_975(float(df)) - ref) < 1e-5


def test_beta_ppf_contre_clopper_pearson_entier():
    for x, n in ((0, 20), (1, 20), (5, 60), (59, 60), (60, 60), (3, 154)):
        cp = M.cp_binom_upper_lower(x, n)
        lo = 0.0 if x == 0 else M.beta_ppf(0.025, x, n - x + 1)
        hi = 1.0 if x == n else M.beta_ppf(0.975, x + 1, n - x)
        assert abs(lo - cp[0]) < 1e-9 and abs(hi - cp[1]) < 1e-9


def test_variance_ht_tirage_simple():
    # une strate, tout jugé : V(p) = (1 - f) p (1 - p) / (n - 1)
    N, n, J = 1000.0, 40, 12
    p, V, den = M.rapport_ht([J], [n - J], [n], [N])
    assert abs(p - J / n) < 1e-15 and abs(den - N) < 1e-9
    assert abs(V - (1 - n / N) * p * (1 - p) / (n - 1)) < 1e-15


def test_kg_tirage_simple_egale_clopper_pearson():
    # une strate, df = n - 1 : le facteur de degrés de liberté vaut 1 ; n_eff = n (n - 1) / n ... cap à n ; avec V = p(1-p)/n exact on retrouve CP(x, n)
    n, J = 80, 6
    p = J / n
    r = M.korn_graubard(p, p * (1 - p) / n, n, 1)
    cp = M.cp_binom_upper_lower(J, n)
    assert abs(r['n_eff'] - n) < 1e-9 and not r['n_eff_par_defaut']
    assert abs(r['intervalle'][0] - cp[0]) < 1e-9 and abs(r['intervalle'][1] - cp[1]) < 1e-9


def test_kg_cas_degeneres_declares():
    r0 = M.korn_graubard(0.0, 0.0, 50, 3)
    assert r0['n_eff_par_defaut'] and r0['raison_n_eff_par_defaut'] == 'p_estime_nul' and r0['n_eff'] == 50 and r0['effet_de_plan'] == 1.0
    assert r0['intervalle'][0] == 0.0 and abs(r0['intervalle'][1] - (1 - 0.025 ** (1 / 50))) < 1e-12
    r1 = M.korn_graubard(1.0, 0.0, 50, 3)
    assert r1['raison_n_eff_par_defaut'] == 'p_estime_un' and r1['intervalle'][1] == 1.0
    rv = M.korn_graubard(0.2, 0.0, 50, 3)
    assert rv['raison_n_eff_par_defaut'] == 'variance_estimee_nulle'
    assert M.korn_graubard(0.2, 0.01, 0, 1) is None


def test_kg_propriete_n_eff_et_point_dans_l_intervalle():
    rng = np.random.default_rng(3)
    for _ in range(200):
        n = int(rng.integers(5, 400))
        p = float(rng.uniform(0.001, 0.999))
        V = float(rng.uniform(1e-6, 0.05))
        H = int(rng.integers(1, n + 3))
        r = M.korn_graubard(p, V, n, H)
        assert r['n_eff'] <= n + 1e-9
        assert r['intervalle'][0] <= p <= r['intervalle'][1]
        assert r['df_plancher_applique'] == (n - H < 1)


def test_kg_df_reduit_la_taille_effective():
    a = M.korn_graubard(0.1, 0.002, 100, 2)         # df = 98
    b = M.korn_graubard(0.1, 0.002, 100, 60)        # df = 40
    assert b['n_eff'] < a['n_eff'] and b['intervalle'][1] - b['intervalle'][0] > a['intervalle'][1] - a['intervalle'][0]


def test_wilson_valeur_connue_et_zero():
    lo, hi = M.wilson_n_eff(0.5, 100.0)
    assert abs(lo - 0.40383) < 1e-4 and abs(hi - 0.59617) < 1e-4
    lo, hi = M.wilson_n_eff(0.0, 50.0)
    assert lo == 0.0 and abs(hi - M.Z975 ** 2 / (50 + M.Z975 ** 2)) < 1e-12


def test_total_rapporte_au_volume():
    # une strate : q = J^ / volume ; V(J^) = N^2 (1 - f) s^2 / n avec s^2 variance empirique de l'indicatrice
    N, n, J, vol = 500.0, 25, 5, 400
    q, V = M.total_ht_rapporte([J], [n], [N], vol)
    assert abs(q - (N / n * J) / vol) < 1e-15
    s2 = (J - J * J / n) / (n - 1)
    assert abs(V - N * N * (1 - n / N) / n * s2 / vol ** 2) < 1e-15


def test_rf_encadrement_monotone_et_point():
    N = np.array([300.0, 5000.0])
    n = np.array([20, 20])
    # strate 0 : gardés (N=300), 20 tirés, 9 justes ; strate 1 : écartés (N=5000), 20 tirés, 0 juste
    r = M.intervalle_rapport_filtre([9, 0], [20, 0], [0, 0], [0, 20], n, N, 300, 5000, alpha=0.025)
    lo, hi = r['R_f']
    assert 0.0 <= lo <= r['R_f_point'] <= hi <= 1.0
    assert r['R_f_point'] == 1.0 and r['ecarte']['intervalle'][0] == 0.0 and r['ecarte']['intervalle'][1] > 0
    # aucun juste écarté tiré : la borne basse de R_f n'est pas 1 (borne de Clopper-Pearson de J_ecarte)
    assert lo < 1.0


def test_rf_domaine_ecarte_vide():
    r = M.intervalle_rapport_filtre([5], [20], [0], [0], np.array([20]), np.array([100.0]), 100, 0, alpha=0.025)
    assert r['ecarte']['intervalle'] == [0.0, 0.0] and r['R_f'][1] == 1.0
