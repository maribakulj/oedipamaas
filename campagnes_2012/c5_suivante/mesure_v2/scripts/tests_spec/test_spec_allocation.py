"""allouer_echantillon.py (PROTOCOLE § 5 : critères (a), (b), (c) ; planchers ; strate entière ; les couples déjà jugés comptent dans l'échantillon).

Les attentes viennent du texte du § 5 et d'un calcul exact indépendant (loi hypergéométrique par `math.comb`) :
  (a) dans toute strate de plus de 5 % du volume, P(aucun juste observé | taux 2 %) <= 5 % (N_h choisis multiples de 50 : K = 0,02 N_h est entier) ;
  (c) demi-largeur de l'intervalle garanti au plus égale à l'objectif : vérifiée par simulation indépendante avec la fonction publiée de l'intervalle garanti,
      avec une marge (graine fixe, et TESTS_SPEC_GRAINE) ; monotonie de la charge en fonction de l'objectif.
Le programme ne tire rien : seul `allocation.json` et sa table sont écrits.

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_allocation.py
"""
import json
import math
import subprocess
import sys

import numpy as np
import pytest

import mesurer_v2 as M
import outils_spec as O

FR = {'fr|commun|S1|11111111|pr1lx1': 300, 'fr|commun|S2|11111111|pr0lx0': 2000, 'fr|perdu|S2|11000000': 12, 'fr|perdu|S1|10000000': 15,
      'fr|gagne|S1|00000001': 25, 'fr|gagne|S2|00000011': 31}
EN = {'en|commun|S2|11111111|pr0': 1000, 'en|commun|S1|11111111|pr1': 150}
DEJA = {'fr|commun|S2|11111111|pr0lx0': 20, 'fr|perdu|S2|11000000': 12}


def lancer_alloc(tmp_path, nom, obj_fr, obj_en=0.10, deja=DEJA, fr=FR, en=EN, graine=None, extra=()):
    eff = tmp_path / ('eff_%s.json' % nom)
    eff.write_text(json.dumps({'effectifs': {'fr': fr, 'en': en}, 'deja_juges': deja}), encoding='utf-8')
    res = tmp_path / 'res_vide.json'
    res.write_text(json.dumps({'strates_clopper_pearson': {}}), encoding='utf-8')
    sortie = tmp_path / ('sortie_%s' % nom)
    sortie.mkdir()
    cmd = [sys.executable, '-B', str(O.SCRIPTS / 'allouer_echantillon.py'), '--effectifs', str(eff), '--resultats', str(res), '--sortie', str(sortie / 'allocation.json'),
           '--objectif-fr', str(obj_fr), '--objectif-en', str(obj_en), '--repetitions', '100', '--repetitions-finales', '200', '--processus', '2']
    if graine is not None:
        cmd += ['--graine', str(graine)]
    cmd += list(extra)
    r = subprocess.run(cmd, capture_output=True, text=True)
    out = json.loads((sortie / 'allocation.json').read_text(encoding='utf-8'))
    return r.returncode, r.stderr, out, sortie


@pytest.fixture(scope='module')
def runs(tmp_path_factory):
    d = tmp_path_factory.mktemp('alloc')
    return {o: lancer_alloc(d, 'o%g' % o, o) for o in (0.10, 0.07, 0.05)} | {'en_serre': lancer_alloc(d, 'ens', 0.10, 0.05)}


def strates(out, lg='fr'):
    return {s['strate']: s for s in out['langues'][lg]['strates']}


def p0(N, K, n):
    """P(0 juste) pour n tirés sans remise d'une strate de N couples dont K justes (hypergéométrique exacte)."""
    return math.comb(N - K, n) / math.comb(N, n) if n <= N - K else 0.0


# ---------------------------------------------------------------- critère (a)
@pytest.mark.parametrize('objectif', [0.10, 0.07, 0.05])
def test_critere_a_P_zero_juste_au_taux_2_pour_cent_inferieur_a_5_pour_cent(runs, objectif):
    code, err, out, _ = runs[objectif]
    for lg, eff in (('fr', FR), ('en', EN)):
        total = sum(eff.values())
        for nom, s in strates(out, lg).items():
            N = eff[nom]
            if N / total > 0.05:
                K = round(0.02 * N)
                assert K == 0.02 * N                      # entier par construction des effectifs du test
                assert p0(N, K, s['n_h']) <= 0.05, (lg, nom, s['n_h'], p0(N, K, s['n_h']))


def test_critere_a_valeur_publiee_egale_au_calcul_exact(runs):
    out = runs[0.10][2]
    for lg, eff in (('fr', FR), ('en', EN)):
        for nom, s in strates(out, lg).items():
            assert abs(s['p_zero_juste_taux_2_pour_cent'] - p0(eff[nom], round(0.02 * eff[nom]), s['n_h'])) < 1e-9


def test_critere_a_cas_negatif_une_strate_de_moins_de_5_pour_cent_n_est_pas_soumise_au_critere(runs):
    # strate de 31 couples (1,3 % du volume) : son P(0 juste) à 2 % n'a pas à être <= 5 % (elle est tirée au plancher, 30 ou 31)
    s = strates(runs[0.10][2])['fr|gagne|S2|00000011']
    assert s['n_h'] >= 30                                  # plancher des strates de transition, pas l'effet de (a)
    assert s['minimum_a'] is None


def test_critere_a_est_minimal_la_ou_il_est_la_contrainte_determinante(runs):
    out = runs[0.10][2]
    eff = {**FR, **EN}
    trouve = 0
    for lg in ('fr', 'en'):
        for nom, s in strates(out, lg).items():
            if s['contrainte_determinante'] == '(a)':
                trouve += 1
                N = eff[nom]
                assert p0(N, round(0.02 * N), s['n_h']) <= 0.05 < p0(N, round(0.02 * N), s['n_h'] - 1), nom
    assert trouve >= 1                                     # à l'objectif de 10 points, (a) est la contrainte d'au moins une strate


# ---------------------------------------------------------------- strate entière, planchers
def test_strate_entiere_quand_le_plancher_depasse_l_effectif(runs):
    s = strates(runs[0.10][2])
    assert s['fr|perdu|S2|11000000']['n_h'] == 12 and s['fr|perdu|S2|11000000']['tirage_complet'] is True    # 12 < 15
    assert s['fr|perdu|S1|10000000']['n_h'] == 15 and s['fr|perdu|S1|10000000']['tirage_complet'] is True    # limite : N_h = plancher
    assert s['fr|gagne|S1|00000001']['n_h'] == 25 and s['fr|gagne|S1|00000001']['tirage_complet'] is True    # 25 < 30 (transition)
    assert 'entière' in s['fr|gagne|S1|00000001']['contrainte_determinante']


def test_planchers_et_bornes_de_n_h(runs):
    for o in (0.10, 0.07, 0.05):
        out = runs[o][2]
        for lg, eff in (('fr', FR), ('en', EN)):
            for nom, s in strates(out, lg).items():
                N = eff[nom]
                plancher = 30 if ('|gagne|' in nom or '|perdu|' in nom) else 15
                assert min(N, plancher) <= s['n_h'] <= N, (o, nom, s['n_h'])
                assert (s['n_h'] >= N) == s['tirage_complet']
    s = strates(runs[0.10][2])['fr|gagne|S2|00000011']
    assert 30 <= s['n_h'] <= 31                                          # limite : N_h = 31, plancher 30


def test_une_strate_non_entiere_n_est_pas_declaree_entiere(runs):
    s = strates(runs[0.10][2])['fr|commun|S2|11111111|pr0lx0']
    assert s['n_h'] < 2000 and s['tirage_complet'] is False and 'entière' not in s['contrainte_determinante']


# ---------------------------------------------------------------- les couples déjà jugés comptent dans l'échantillon
def test_charge_est_ce_qui_reste_a_juger_apres_les_deja_juges(runs):
    """§ 5 : « Les couples déjà jugés le 19/12 comptent dans l'échantillon de leur strate » : la charge (couples À JUGER, en-tête de la table du plan)
    est n_h moins les couples déjà jugés de la strate (au moins 0)."""
    out = runs[0.10][2]
    for lg in ('fr', 'en'):
        for nom, s in strates(out, lg).items():
            assert s['charge'] == max(0, s['n_h'] - s['deja_juges_19_12']), (nom, s['n_h'], s['deja_juges_19_12'], s['charge'])
    s = strates(out)
    assert s['fr|perdu|S2|11000000']['charge'] == 0          # limite : strate recensée déjà jugée en entier : rien à juger
    assert s['fr|commun|S2|11111111|pr0lx0']['deja_juges_19_12'] == 20


def test_charge_totale_est_la_somme_des_charges(runs):
    out = runs[0.10][2]
    for lg in ('fr', 'en'):
        assert out['langues'][lg]['charge_totale'] == sum(s['charge'] for s in out['langues'][lg]['strates'])
    assert out['charge_totale']['total'] == out['charge_totale']['fr'] + out['charge_totale']['en']


# ---------------------------------------------------------------- monotonie
def test_la_charge_ne_decroit_pas_quand_l_objectif_se_resserre(runs):
    c = {o: runs[o][2]['langues']['fr']['charge_totale'] for o in (0.10, 0.07, 0.05)}
    assert c[0.10] <= c[0.07] <= c[0.05], c
    assert c[0.10] < c[0.05]                               # cas limite : un objectif deux fois plus serré coûte strictement plus
    ce = {o: runs[o][2]['langues']['en']['charge_totale'] for o in (0.10, 0.07, 0.05)}
    assert ce[0.10] <= ce[0.07] <= ce[0.05], ce            # l'objectif en anglais est resté à 10 points : l'anglais ne dépend pas de l'objectif français
    assert ce[0.10] == ce[0.05]


def test_chaque_langue_a_son_objectif(runs):
    base, serre = runs[0.10][2], runs['en_serre'][2]
    assert serre['langues']['en']['charge_totale'] > base['langues']['en']['charge_totale']
    assert serre['langues']['fr']['charge_totale'] == base['langues']['fr']['charge_totale']


def test_la_charge_ne_depasse_jamais_la_population(runs):
    for k, (code, err, out, _) in runs.items():
        for lg, eff in (('fr', FR), ('en', EN)):
            assert out['langues'][lg]['charge_totale'] <= sum(eff.values())


# ---------------------------------------------------------------- critère (c) par simulation indépendante
def demi_largeur_moyenne(strates_n, taux, reps, graine):
    rng = np.random.default_rng(graine)
    Nd = [x[0] for x in strates_n]
    n = [x[1] for x in strates_n]
    K = [int(round(t * N)) for t, N in zip(taux, Nd)]
    tot = 0.0
    for _ in range(reps):
        J = [int(rng.hypergeometric(k, N - k, m)) if m < N else k for k, N, m in zip(K, Nd, n)]
        F = [m - j for m, j in zip(n, J)]
        lo, hi = M.intervalle_garanti_precision(J, F, [0] * len(J), Nd)['intervalle']
        tot += (hi - lo) / 2
    return tot / reps


@pytest.mark.parametrize('graine', O.graines())
@pytest.mark.parametrize('objectif', [0.10, 0.05])
def test_critere_c_demi_largeur_attendue_du_garanti_au_plus_l_objectif(runs, objectif, graine):
    out = runs[objectif][2]
    lignes = out['langues']['fr']['strates']
    sn = [(s['N_h'], s['n_h']) for s in lignes]
    S1 = ['|S1|' in s['strate'] for s in lignes]
    for taux in (0.005, 0.02, 0.10):
        homogene = demi_largeur_moyenne(sn, [taux] * len(sn), 300, graine)
        realiste = demi_largeur_moyenne(sn, [0.45 if s1 else taux for s1 in S1], 300, graine)
        # marge de 10 % : simulation indépendante de 300 répétitions contre les 200 à 10 000 du programme (lambda au pas de 2 %)
        assert homogene <= 1.10 * objectif, (objectif, taux, homogene)
        assert realiste <= 1.10 * objectif, (objectif, taux, realiste)


# ---------------------------------------------------------------- sortie
def test_code_de_sortie_conforme_a_l_atteinte_des_criteres(runs):
    for k, (code, err, out, _) in runs.items():
        assert code == (0 if out['atteint'] else 1), (k, code, err[-300:])
        assert code == 0, (k, err[-300:])                  # à ces objectifs et effectifs, tous les critères sont atteignables


def test_rien_n_est_tire_seuls_allocation_json_et_sa_table_sont_ecrits(runs):
    code, err, out, sortie = runs[0.10]
    assert out['ne_tire_rien'] is True
    assert sorted(p.name for p in sortie.iterdir()) == ['allocation.json', 'allocation.md']


def test_deux_executions_memes_graines_sortie_identique(tmp_path):
    a = json.loads((lancer_alloc(tmp_path, 'a', 0.10)[3] / 'allocation.json').read_text(encoding='utf-8'))
    b = json.loads((lancer_alloc(tmp_path, 'b', 0.10)[3] / 'allocation.json').read_text(encoding='utf-8'))
    for x in (a, b):
        x.pop('source_des_effectifs')                      # seuls les chemins des entrées diffèrent (fichiers d'effectifs distincts)
    assert a == b


def test_graine_differente_peut_changer_la_simulation_pas_les_criteres(tmp_path):
    code, err, out, _ = lancer_alloc(tmp_path, 'g', 0.10, graine=7)
    assert code == 0 and out['atteint'] is True and out['graine'] == 7
