"""Clopper-Pearson exact (PROTOCOLE § 5 : « Par strate : Clopper-Pearson ; avec 0 juste sur n, borne haute 1 - 0,025^(1/n), publiée » ;
RESULTATS_V2.md § 0 : intervalle exact par strate).

Les valeurs attendues viennent (1) des tables classiques du Clopper-Pearson à 95 % bilatéral, (2) des formules fermées des cas 0/n et n/n,
(3) d'une implémentation indépendante par inversion de la loi binomiale (outils_spec.cp_exact, module `math` seul), (4) de la définition
elle-même (la probabilité de queue vaut q aux bornes).

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_clopper_pearson.py
"""
import random

import pytest

import mesurer_v2 as M
import outils_spec as O


# ---- valeurs de table (95 % bilatéral, q = 0,025 par queue), quatre décimales
TABLE = [
    (0, 10, 0.0, 0.3085), (1, 10, 0.0025, 0.4450), (5, 10, 0.1871, 0.8129), (10, 10, 0.6915, 1.0),
    (3, 20, 0.0321, 0.3789), (0, 20, 0.0, 0.1684), (0, 1, 0.0, 0.975), (1, 1, 0.025, 1.0),
]


@pytest.mark.parametrize('x,n,lo,hi', TABLE)
def test_valeurs_de_table_par_la_fonction_publiee(x, n, lo, hi):
    a, b = M.cp_binom_upper_lower(x, n, 0.05)
    assert abs(a - lo) < 6e-5 and abs(b - hi) < 6e-5


@pytest.mark.parametrize('x,n,lo,hi', TABLE)
def test_valeurs_de_table_par_la_fonction_par_queue(x, n, lo, hi):
    a, b = M.cp_queue(x, n, 0.025)
    assert abs(a - lo) < 6e-5 and abs(b - hi) < 6e-5


@pytest.mark.parametrize('x,n,lo,hi', TABLE)
def test_implementation_independante_retrouve_la_table(x, n, lo, hi):
    a, b = O.cp_exact(x, n, 0.025)
    assert abs(a - lo) < 6e-5 and abs(b - hi) < 6e-5


def test_zero_sur_n_borne_haute_fermee():
    # cas limite : 0 juste sur n, borne haute 1 - 0,025^(1/n), pour toutes les tailles de 1 à 300
    for n in range(1, 301):
        lo, hi = M.cp_binom_upper_lower(0, n, 0.05)
        assert lo == 0.0
        assert abs(hi - (1 - 0.025 ** (1.0 / n))) < 1e-12, n


def test_n_sur_n_borne_basse_fermee():
    for n in (1, 2, 5, 20, 94, 300):
        lo, hi = M.cp_binom_upper_lower(n, n, 0.05)
        assert hi == 1.0 and abs(lo - 0.025 ** (1.0 / n)) < 1e-12


def test_cas_negatif_les_formules_ne_s_appliquent_qu_aux_extremes():
    # 1 sur n n'a pas la borne basse 0 ; n-1 sur n n'a pas la borne haute 1
    assert M.cp_binom_upper_lower(1, 30, 0.05)[0] > 0.0
    assert M.cp_binom_upper_lower(29, 30, 0.05)[1] < 1.0


def test_aucune_observation_donne_l_intervalle_entier():
    assert M.cp_queue(0, 0, 0.01) == (0.0, 1.0)


def test_toutes_petites_tailles_contre_l_implementation_independante():
    for n in range(1, 26):
        for x in range(0, n + 1):
            for q in (0.025, 0.0125, 0.005):
                a, b = M.cp_queue(x, n, q)
                c, d = O.cp_exact(x, n, q)
                assert abs(a - c) < 1e-8 and abs(b - d) < 1e-8, (x, n, q, (a, b), (c, d))


@pytest.mark.parametrize('graine', O.graines())
def test_propriete_generale_queues_exactes_aux_bornes(graine):
    """Définition : P(X >= x | p = L) = q et P(X <= x | p = U) = q (graine fixe, et TESTS_SPEC_GRAINE si définie)."""
    rng = random.Random(graine)
    for _ in range(150):
        n = rng.randint(1, 120)
        x = rng.randint(0, n)
        q = rng.choice((0.025, 0.01, 0.005, 0.00125))
        lo, hi = M.cp_queue(x, n, q)
        assert 0.0 <= lo <= x / n <= hi <= 1.0, (x, n, q)
        if x > 0:
            assert abs(O._queue_haute(x, n, lo) - q) < 1e-7, (x, n, q, lo)
        if x < n:
            assert abs(O._queue_basse(x, n, hi) - q) < 1e-7, (x, n, q, hi)


@pytest.mark.parametrize('graine', O.graines())
def test_propriete_generale_monotonie_et_niveau(graine):
    rng = random.Random(graine)
    for _ in range(80):
        n = rng.randint(2, 100)
        x = rng.randint(0, n - 1)
        # un niveau plus grand (queue plus petite) donne un intervalle plus large
        a1, b1 = M.cp_queue(x, n, 0.025)
        a2, b2 = M.cp_queue(x, n, 0.005)
        assert a2 <= a1 + 1e-12 and b2 >= b1 - 1e-12
        # les bornes croissent avec x
        a3, b3 = M.cp_queue(x + 1, n, 0.025)
        assert a3 >= a1 - 1e-12 and b3 >= b1 - 1e-12


def test_borne_haute_zero_juste_publiee_par_strate_dans_les_resultats(tmp_path):
    """§ 5 : « avec 0 juste sur n, borne haute 1 - 0,025^(1/n), publiée » : lue dans resultats_v2.json d'une campagne fabriquée."""
    cp = []
    for i in range(30):
        cp.append(O.couple('fr', 'f%d' % (i % 3), '3%02d' % i, strate='S2'))      # strate A : 30 couples
    for i in range(6):
        cp.append(O.couple('fr', 'f%d' % (i % 3), '5%02d' % i, strate='S1'))      # strate B : 6 couples
    for i in range(3):
        cp.append(O.couple('en', 'e1', '1%dA' % i))
    rep = {}
    for c in cp[:10]:
        rep[O.cle_couple(c)] = 'fausse'                       # 10 tirés, 0 juste
    for c in cp[30:36]:
        rep[O.cle_couple(c)] = 'juste'
    for c in cp[36:]:
        rep[O.cle_couple(c)] = 'juste'
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err
    st = res['strates_clopper_pearson']
    a = st['fr|commun|S2|11111111|pr0lx0']
    assert (a['juste'], a['fausse']) == (0, 10)
    assert abs(a['borne_haute_zero_juste'] - (1 - 0.025 ** (1 / 10))) < 1e-12
    lo, hi = a['clopper_pearson_95']
    assert lo == 0.0 and abs(hi - (1 - 0.025 ** 0.1)) < 1e-5
    b = st['fr|commun|S1|11111111|pr0lx0']
    assert (b['juste'], b['fausse']) == (6, 0)                # n/n : borne haute 1, borne basse 0,025^(1/6)
    assert b['borne_haute_zero_juste'] is None
    assert abs(b['clopper_pearson_95'][0] - 0.025 ** (1 / 6)) < 1e-5 and b['clopper_pearson_95'][1] == 1.0
