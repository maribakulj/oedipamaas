"""Propriétés 2 et 3 (spécification : Allocation, Tirage) : n_h, appartenance, unicité, probabilités n_h/N_h, pas de réemploi.

Les tests « generateur » importent `tirer` et `taille_echantillon` du script pour leur interface seulement ; l'attendu vient de la spécification.
"""
import collections
import copy
import importlib.util
import math
import random
import sys

import pytest

import oracle_tirage as O

sys.dont_write_bytecode = True
_spec = importlib.util.spec_from_file_location('tirer_teste', O.OBJET / 'scripts' / 'tirer_precision_e11.py')
T = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(T)


# --------------------------------------------------------------- allocation
def test_allocation_publiee_egale_allouer_sur_les_N_h_independants(allocation_independante, N_h):
    pub = O.lire_json(O.OBJET / 'allocation.json')

    def table(a):
        return {s['strate']: (s['N_h'] if 'N_h' in s else s.get('N'), s['n_h']) for d in a['langues'].values() for s in d['strates']}
    assert table(pub) == table(allocation_independante)
    assert set(table(pub)) == set(N_h)
    assert allocation_independante['atteint'] is True
    assert pub['parametres']['objectif_demi_largeur'] == {'fr': 0.05, 'en': 0.05}


def test_somme_N_h_et_n_h_borne(tirage, N_h, pop, n_attendus):
    cellules = tirage['cellules']
    assert sum(c['population'] for c in cellules.values()) == len(pop[0])
    for s, c in cellules.items():
        assert c['population'] == N_h.get(s, 0), s
        assert c['echantillon'] == n_attendus.get(s, 0), s
        assert 0 <= c['echantillon'] <= c['population'], s
    assert set(N_h) <= set(cellules)
    assert tirage['graine'] == O.GRAINE_TIRAGE


# --------------------------------------------------------------- appartenance, unicité, probabilités
def test_tirage_conforme(tirage, strate_de, n_attendus):
    assert O.defauts_tirage(tirage['tirage'], strate_de, n_attendus) == []


def _muter(tirage, i, **champs):
    t = copy.deepcopy(tirage['tirage'])
    t[i].update(champs)
    return t


@pytest.mark.parametrize('genre', ['doublon', 'hors_population', 'mauvaise_strate', 'probabilite', 'effectifs', 'taille_realisee', 'poids'])
def test_negatif_defaut_injecte_detecte(genre, tirage, strate_de, n_attendus):
    t = tirage['tirage']
    i = next(j for j, x in enumerate(t) if x['strate'] == 'fr|commun|S2|11111111|pr0lx0')
    mute = {'doublon': lambda: t + [t[i]],
            'hors_population': lambda: _muter(tirage, i, notation='99Z99'),
            'mauvaise_strate': lambda: _muter(tirage, i, strate='fr|commun|S2|11111111|pr1lx0'),
            'probabilite': lambda: _muter(tirage, i, probabilite_inclusion='1/2'),
            'effectifs': lambda: _muter(tirage, i, N_h=t[i]['N_h'] + 1),
            'taille_realisee': lambda: t[:i] + t[i + 1:],
            'poids': lambda: _muter(tirage, i, poids_fraction='3')}[genre]()
    assert genre in {d[0] for d in O.defauts_tirage(mute, strate_de, n_attendus)}


def test_limite_strates_recensees_et_vides(tirage, N_h, strate_de):
    cellules = tirage['cellules']
    recensees = [s for s, c in cellules.items() if c['echantillon'] == c['population'] > 0]
    assert 'fr|nouveau_E11' in recensees, 'spécification : nouveau_E11 recensée en entier'
    tires = {O.couple(t) for t in tirage['tirage']}
    for s in recensees:
        assert {k for k, v in strate_de.items() if v == s} <= tires, s
    for s, c in cellules.items():
        if not N_h.get(s):
            assert c['vide'] and c['echantillon'] == 0, s


def test_replication_du_tirage_avec_la_graine_publiee(tirage, strate_de, n_attendus):
    """Procédure documentée par le script : une instance random.Random(20261223), strates triées, couples en ordre (langue, fiche, type, notation)."""
    rng = random.Random(O.GRAINE_TIRAGE)
    membres = collections.defaultdict(list)
    for k, s in strate_de.items():
        membres[s].append(k)
    attendu = set()
    for s in sorted(membres):
        c = sorted(membres[s], key=lambda k: (k[0], k[1], k[3], k[2]))
        attendu.update(rng.sample(c, n_attendus[s]))
    assert {O.couple(t) for t in tirage['tirage']} == attendu


# --------------------------------------------------------------- jugements du 19/12 non réemployés
def _queue_hypergeometrique(N, K, n, x):
    """P(X >= x), X hypergéométrique."""
    total = math.comb(N, n)
    return sum(math.comb(K, i) * math.comb(N - K, n - i) for i in range(x, min(K, n) + 1)) / total


def test_pas_de_reemploi_des_couples_juges_le_19_12(tirage, strate_de, cle):
    juges = {O.couple(t) for t in O.lire_json(O.C1912 / 'echantillon' / 'tirage.json')['tirage']}
    tires = {O.couple(t) for t in tirage['tirage']}
    membres = collections.defaultdict(set)
    for k, s in strate_de.items():
        membres[s].add(k)
    total = 0
    for s, m in sorted(membres.items()):
        K, x, n = len(m & juges), len(m & tires & juges), len(m & tires)
        total += x
        assert x == tirage['cellules'][s]['juges_19_12_parmi_les_tires'], s
        if n < len(m):      # recouvrement compatible avec un tirage qui ignore le 19/12
            assert _queue_hypergeometrique(len(m), K, n, x) > 1e-4, (s, x)
    assert total == tirage['juges_19_12_parmi_les_tires']['total']
    assert all(set(v) == O.CHAMPS_CLE for v in cle.values())
    assert all(set(t) == O.CHAMPS_CLE | {'id_feuille'} for t in tirage['tirage'])


def test_negatif_un_reemploi_integral_serait_detecte():
    assert _queue_hypergeometrique(1000, 20, 100, 20) < 1e-4


# --------------------------------------------------------------- propriété générale du tirage (générateur)
def _strates_aleatoires(rng):
    membres, n = {}, {}
    for j in range(rng.randrange(1, 6)):
        s = 'fr|s%d' % j
        N = rng.randrange(1, 80)
        membres[s] = [('fr', f, str(f % 7), 'positif') for f in range(j * 1000, j * 1000 + N)]
        n[s] = rng.randrange(1, N + 1)
    return membres, n


@pytest.mark.parametrize('graine', [O.GRAINE_FIXE, O.GRAINE_VARIABLE])
def test_generateur_tirer_taille_sans_remise_et_reproductible(graine):
    rng = random.Random(graine)
    for _ in range(100):
        membres, n = _strates_aleatoires(rng)
        g = rng.randrange(10 ** 9)
        d = T.tirer(membres, n, graine=g)
        melange = {s: rng.sample(m, len(m)) for s, m in membres.items()}
        assert T.tirer(melange, n, graine=g) == d, "le tirage ne dépend pas de l'ordre de lecture"
        for s, m in membres.items():
            assert d[s]['N'] == len(m) and d[s]['n'] == n[s] == len(d[s]['tires']) == len(set(d[s]['tires']))
            assert set(d[s]['tires']) <= set(m)


@pytest.mark.parametrize('graine', [O.GRAINE_FIXE, O.GRAINE_VARIABLE])
def test_generateur_probabilite_d_inclusion_empirique(graine):
    rng = random.Random(graine)
    N, n, reps = 20, 7, 4000
    membres = {'fr|s': [('fr', f, 'x', 'positif') for f in range(N)]}
    compte = collections.Counter()
    for _ in range(reps):
        compte.update(T.tirer(membres, {'fr|s': n}, graine=rng.randrange(10 ** 12))['fr|s']['tires'])
    p = n / N
    for k in membres['fr|s']:
        assert abs(compte[k] / reps - p) < 5 * math.sqrt(p * (1 - p) / reps), k


@pytest.mark.parametrize('n_alloc', [0, 11])
def test_negatif_taille_hors_bornes_refusee(n_alloc):
    with pytest.raises(SystemExit):
        T.taille_echantillon('fr|s', 10, n_alloc)


# Rectificatif de l'orchestration (23/12) : la spécification transmise à ce test omettait le seuil du contrat
# d'origine, « recensée entièrement si elle est petite (≤ 60) ». Au-delà, la strate suit l'allocation. Le test porte
# désormais sur la spécification complète ; l'ancienne attente (aucun seuil) est gardée ici pour mémoire.
@pytest.mark.parametrize('N', [1, 29, 60])
def test_nouveau_E11_recense_en_entier_jusqu_a_60(N):
    assert T.taille_echantillon('fr|nouveau_E11', N, min(N, 18)) == N


@pytest.mark.parametrize('N', [61, 200])
def test_nouveau_E11_suit_l_allocation_au_dela_de_60(N):
    assert T.taille_echantillon('fr|nouveau_E11', N, 18) == 18
