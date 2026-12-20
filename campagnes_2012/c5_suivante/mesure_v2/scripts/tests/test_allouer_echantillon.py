"""Tests de scripts/allouer_echantillon.py d'après la décision de l'orchestration :
  (a) P(0 juste observé | taux 2 %) <= 5 % dans toute strate de plus de 5 % du volume ;
  (b) couverture simulée de Korn-Graubard >= 93 % ; (c) demi-largeur du garanti <= objectif ; sortie allocation.json et table ; rien n'est tiré.

    python3 -B -m pytest -q -p no:cacheprovider tests/test_allouer_echantillon.py
"""
import json
import math
import pathlib
import sys

import pytest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'scripts'))
import allouer_echantillon as A  # noqa: E402
import mesurer_v2 as M  # noqa: E402


def test_p_zero_juste_binomial_limite():
    # N très grand : (1 - 0,02)^n
    assert abs(A.p_zero_juste(10 ** 7, 200000, 100) - 0.98 ** 100) < 1e-3
    assert A.p_zero_juste(100, 2, 99) == 0.0 or A.p_zero_juste(100, 2, 99) < 1e-12
    assert A.p_zero_juste(100, 0, 50) == 1.0


def test_n_min_zero_juste_est_minimal():
    for N in (51195, 13830, 3803, 455):
        n = A.n_min_zero_juste(N, 0.02)
        K = round(0.02 * N)
        assert A.p_zero_juste(N, K, n) <= 0.05 < A.p_zero_juste(N, K, n - 1)
    assert A.n_min_zero_juste(51195, 0.02) == 149      # ln(0,05)/ln(0,98) = 148,3 : la valeur binomiale arrondie au-dessus


def test_esp_demi_largeur_strate_entiere_nulle_et_valeur_connue():
    assert A.esp_demi_largeur(40, 5, 40, 0.001) == 0.0
    # K = 0 : x = 0 sûrement, la demi-largeur est (1 - q^(1/n)) / 2
    q, n = 0.002, 30
    assert abs(A.esp_demi_largeur(5000, 0, n, q) - (1 - q ** (1 / n)) / 2) < 1e-12


def test_esp_demi_largeur_contre_enumeration_exacte():
    N, K, n, q = 60, 9, 12, 0.01
    tot = 0.0
    for x in range(0, min(n, K) + 1):
        pm = math.comb(K, x) * math.comb(N - K, n - x) / math.comb(N, n)
        lo, hi = M.cp_queue(x, n, q)
        tot += pm * (hi - lo) / 2
    assert abs(A.esp_demi_largeur(N, K, n, q) - tot) < 1e-9


def test_esp_demi_largeur_decroit_avec_n():
    v = [A.esp_demi_largeur(20000, 400, n, 0.002) for n in (20, 50, 100, 200, 400, 800)]
    assert all(a > b for a, b in zip(v, v[1:]))


def _strates():
    return [{'nom': 'fr|commun|S1|1111|pr1', 'N': 3000, 'n19': 25}, {'nom': 'fr|commun|S2|1111|pr0', 'N': 40000, 'n19': 20},
            {'nom': 'fr|commun|S2|1111|pr1', 'N': 9000, 'n19': 15}, {'nom': 'fr|gagne|S1|0111', 'N': 150, 'n19': 18}, {'nom': 'fr|perdu|S2|1100', 'N': 12, 'n19': 3}]


def test_hypotheses_homogene_realiste_observe():
    s = _strates()
    h = A.hypotheses(s, {'fr|commun|S1|1111|pr1': 0.5, 'fr|commun|S2|1111|pr0': 0.0})
    assert h['homogene|0.02'] == [0.02] * 5
    assert h['realiste|0.02'] == [0.45, 0.02, 0.02, 0.45, 0.02]
    assert h['observe_19_12'] == [0.5, 0.0, 0.0, 0.0, 0.0]
    assert 'homogene|0.005' in h and 'realiste|0.1' in h and 'homogene|0' in h


def test_est_transition():
    assert A.est_transition('fr|gagne|S1|0111') and A.est_transition('fr|perdu|S2|1100') and not A.est_transition('fr|commun|S2|11')


def test_etape1_respecte_planchers_a_et_objectif():
    s = _strates()
    h = A.hypotheses(s, {})
    n, d = A.etape1(s, h, 0.05, 15, 30)
    Ntot = sum(x['N'] for x in s)
    assert d['atteint']
    for i, x in enumerate(s):
        assert n[i] <= x['N']
        assert n[i] >= min(x['N'], 30 if A.est_transition(x['nom']) else 15)          # planchers du protocole § 5
        if x['N'] / Ntot > 0.05:                                                       # contrainte (a)
            assert A.p_zero_juste(x['N'], round(0.02 * x['N']), n[i]) <= 0.05
    assert n[4] == 12 and n[3] >= 30                                                  # la petite strate de transition est tirée en entier
    assert max(d['demi_largeur_litterale_attendue'].values()) <= 0.05


def test_etape1_plus_serree_coute_plus():
    s = _strates()
    h = A.hypotheses(s, {})
    c = {o: sum(A.etape1(s, h, o, 15, 30)[0]) for o in (0.10, 0.05, 0.03)}
    assert c[0.10] <= c[0.05] < c[0.03]


def test_simulation_graine_publiee_reproductible():
    s = _strates()
    N = [x['N'] for x in s]
    a = A.simuler(('x', N, [60, 150, 60, 40, 12], [0.02] * 5, 150, 20261219))
    b = A.simuler(('x', N, [60, 150, 60, 40, 12], [0.02] * 5, 150, 20261219))
    assert a == b and 0.0 <= a['couverture_korn_graubard'] <= 1.0 and a['couverture_garanti'] >= 0.95


def test_programme_de_bout_en_bout_sur_effectifs_declares(tmp_path):
    eff = tmp_path / 'eff.json'
    eff.write_text(json.dumps({'effectifs': {'fr': {s['nom']: s['N'] for s in _strates()}}, 'deja_juges': {s['nom']: s['n19'] for s in _strates()}}), encoding='utf-8')
    res = tmp_path / 'resultats.json'
    res.write_text(json.dumps({'strates_clopper_pearson': {'fr|commun|S1|1111|pr1': {'juste': 5, 'fausse': 20}}}), encoding='utf-8')
    sortie = tmp_path / 'allocation.json'
    code = A.main(['--effectifs', str(eff), '--resultats', str(res), '--sortie', str(sortie), '--objectif-fr', '0.10', '--critere-kg', '0.5',
                   '--repetitions', '60', '--repetitions-finales', '60', '--processus', '1'])
    assert code == 0
    d = json.loads(sortie.read_text(encoding='utf-8'))
    fr = d['langues']['fr']
    assert d['ne_tire_rien'] is True
    assert fr['echantillon_total'] == sum(x['n_h'] for x in fr['strates']) == d['echantillon_total']['total']
    assert all(x['charge'] == max(0, x['n_h'] - x['deja_juges_19_12']) for x in fr['strates'])
    assert fr['charge_totale'] == sum(x['charge'] for x in fr['strates']) == d['charge_totale']['total']
    assert {x['strate']: x['N_h'] for x in fr['strates']} == {x['nom']: x['N'] for x in _strates()}
    assert all(x['n_h'] <= x['N_h'] for x in fr['strates'])
    assert fr['controles']['a_atteint'] is True
    assert fr['deja_juges_19_12_total'] == sum(s['n19'] for s in _strates())
