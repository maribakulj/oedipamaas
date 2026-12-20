"""Publication de l'intervalle garanti dans resultats_v2.json (RESULTATS_V2.md § 0) : strate sans couple tiré, méthode principale, estimation ponctuelle.

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_garanti_publie.py
"""
import json
import pathlib

import pytest

import outils_spec as O

GARDES = [('31A', 'f1', 'juste'), ('31B', 'f2', 'juste'), ('31C', 'f3', 'fausse'), ('41A', 'f1', 'juste')]


@pytest.fixture(scope='module')
def campagne(tmp_path_factory):
    """Une strate de 4 couples tirée à 3 ; le couple 41A (seul de la famille 4) n'est pas tiré ; les couples tirés sont 2 justes (poids 4/3) et une fausse."""
    racine = tmp_path_factory.mktemp('garanti')
    cp, rep = [], {}
    for n, f, v in GARDES:
        c = O.couple('fr', f, n)
        cp.append(c)
        if n != '41A':
            rep[O.cle_couple(c)] = v
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = ('juste', 'fausse', 'juste')[j]
    return O.fabriquer_campagne(racine / 'c', cp, rep), racine


def lancer(campagne, nom, *args, couverture=None):
    camp, racine = campagne
    code, out, err, res = O.lancer_mesure(camp, racine / nom, *args, couverture=couverture)
    assert code == 0, err[-400:]
    return res


def test_strate_sans_couple_tire_est_declaree_0_1_et_comptee_dans_H(campagne):
    res = lancer(campagne, 's1')
    d = res['ventilations']['domaines']['fr']['E7']['cellules']['famille=4']
    g = d['intervalle_clopper_pearson_bonferroni']
    assert d['couples_juges'] == 0 and d['volume_couples'] == 1
    assert g['H'] == 1 and g['strates_sans_couple_tire'] == 1 and g['volume_strates_sans_couple_tire'] == 1
    assert g['part_du_volume_sans_couple_tire'] == 1.0
    assert g['precision'] == [0.0, 1.0]


def test_domaine_complet_pas_de_strate_sans_couple_tire_et_estimation_dans_l_intervalle(campagne):
    res = lancer(campagne, 's2')
    d = O.dom_etat(res, 'C', 'fr', 'E7')
    g = d['intervalle_clopper_pearson_bonferroni']
    assert g['H'] == 1 and g['strates_sans_couple_tire'] == 0 and g['strates_recensees'] == 0
    p = d['estimation']['precision']
    assert abs(p - 2 / 3) < 1e-12                                   # (2 justes x 4/3) / (3 jugés x 4/3)
    lo, hi = g['precision']
    assert lo <= p <= hi and g['etendu_pour_inclure_l_estimation_ponctuelle'] is False
    # Clopper-Pearson de 2 justes sur 3 jugés, forme littérale au niveau 1 - 0,05/H (H = 1)
    ll, lh = O.cp_exact(2, 3, 0.025)
    assert abs(g['precision_litterale'][0] - ll) < 1e-5 and abs(g['precision_litterale'][1] - lh) < 1e-5
    assert lo <= ll + 1e-5 and hi >= lh - 1e-5


def test_methode_principale_par_defaut_sans_couverture_est_aucune_et_les_candidates_sont_publiees(campagne):
    res = lancer(campagne, 's3')
    d = O.dom_etat(res, 'C', 'fr', 'E7')
    assert d['intervalle_principal']['methode_retenue'] is None and d['intervalle_principal']['precision'] is None
    for cle in ('intervalle_clopper_pearson_bonferroni', 'intervalle_korn_graubard', 'intervalle_wilson_n_eff', 'intervalle_beta_non_valide'):
        assert cle in d and d[cle]['statut']


def test_methode_principale_forcee_est_le_clopper_pearson_garanti(campagne):
    res = lancer(campagne, 's4', '--methode-principale', 'clopper_pearson_bonferroni')
    d = O.dom_etat(res, 'C', 'fr', 'E7')
    assert d['intervalle_principal']['methode_retenue'] == 'clopper_pearson_bonferroni'
    assert d['intervalle_principal']['precision'] == d['intervalle_clopper_pearson_bonferroni']['precision']


def test_validation_de_couverture_livree_retient_le_clopper_pearson_et_la_sortie_la_lit_avant_le_calcul(campagne):
    res = lancer(campagne, 's5', couverture=O.RACINE / 'couverture.json')
    v = res['validation_estimateur']
    assert v['methode_retenue'] == 'clopper_pearson_bonferroni' and v['methode_principale_employee'] == 'clopper_pearson_bonferroni'
    d = O.dom_etat(res, 'C', 'fr', 'E7')
    assert d['intervalle_principal']['methode_retenue'] == 'clopper_pearson_bonferroni'
    assert v['methodes']['clopper_pearson_bonferroni']['couverture_minimale'] >= 0.95


def test_couverture_json_incomplet_arret_sans_repli(campagne, tmp_path):
    camp, racine = campagne
    mauvais = tmp_path / 'couverture.json'
    mauvais.write_text(json.dumps({'methodes': {}}), encoding='utf-8')
    code, out, err, res = O.lancer_mesure(camp, tmp_path / 's6', couverture=mauvais)
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err and res is None
