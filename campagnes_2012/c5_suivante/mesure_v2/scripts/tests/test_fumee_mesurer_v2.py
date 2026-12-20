"""Tests de fumée de mesurer_v2.py (sans donnée de campagne). Les tests d'après la spécification sont d'un autre agent.

    python3 -B -m pytest -q -p no:cacheprovider tests/test_fumee_mesurer_v2.py
"""
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'scripts'))
import mesurer_v2 as M  # noqa: E402


def test_shapley_somme_exacte():
    rng = np.random.default_rng(1)
    for _ in range(200):
        Jr, Jg, Ja = rng.uniform(0, 50, 3)
        Nr, Ng, Na = Jr + rng.uniform(1, 500), Jg + rng.uniform(1, 500), Ja + rng.uniform(1, 500)
        d = M.derives(Jr, Nr, Jg, Ng, Ja, Na)
        assert abs(float(d['part_abstention'] + d['part_ajout'] - d['delta_P'])) < 1e-13
        assert abs(float(d['P_abst']) - Jg / Ng) < 1e-15


def test_clopper_pearson_zero_juste():
    lo, hi = M.cp_binom_upper_lower(0, 94)
    assert lo == 0.0 and abs(hi - (1 - 0.025 ** (1 / 94))) < 1e-15
    lo, hi = M.cp_binom_upper_lower(2, 154)
    assert 0.001 < lo < 0.01 < hi < 0.05


def test_taille_necessaire_minimale():
    N, Jg = 10000, 300.0
    t = M.taille_necessaire(N, Jg)
    assert t['verifie_minimal'] and t['n'] > 0
    assert M.k_max_zero(N, t['n']) <= 100 < M.k_max_zero(N, t['n'] - 1)


def test_combinaison_beta_sans_couple_juge():
    Jt, N = M.combinaison_beta([0, 0], [0, 0], [2.0, 3.0], np.random.default_rng(0), 100)
    assert Jt is None and N == 0.0


def test_borne_basse_zero_si_aucun_juste():
    rng = np.random.default_rng(2)
    Jt, N = M.combinaison_beta([0, 0], [20, 15], [100.0, 50.0], rng, 20000)
    lo, hi = M.bornes_precision(Jt, N, 0, 35)
    assert lo == 0.0 and 0.0 < hi < 0.2
