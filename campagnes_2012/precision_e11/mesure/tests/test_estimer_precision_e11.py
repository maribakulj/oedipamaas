"""Tests de l'estimation de précision E11 (PROTOCOLE_C5_SUIVANTE_RAPPEL.md §§ 5 et 8).

Depuis precision_e11/mesure :
PYTHONDONTWRITEBYTECODE=1 python3 -m pytest -q -p no:cacheprovider --basetemp=<brouillon> tests
"""
import collections
import importlib.util
import json
import pathlib
import re
import subprocess
import sys

import pytest

sys.dont_write_bytecode = True
MESURE = pathlib.Path(__file__).resolve().parent.parent
PRECISION = MESURE.parent
SCRIPT = MESURE / 'scripts' / 'estimer_precision_e11.py'
spec = importlib.util.spec_from_file_location('estimer_precision_e11', SCRIPT)
E = importlib.util.module_from_spec(spec)
spec.loader.exec_module(E)


def publie():
    return json.loads((MESURE / 'resultats.json').read_text(encoding='utf-8'))


def test_effectifs_du_contrat():
    R = publie()
    assert R['echantillon_juge'] == {'fr': 1450, 'en': 1068}
    assert sum(R['echantillon_juge'].values()) == 2518
    assert R['population']['textes_retenus'] == {'fr': 295, 'en': 100}


def test_horvitz_thompson_recalcule_sans_mesurer_v2():
    """§ 5 : « proportion de Horvitz-Thompson par langue, rapport des justes estimés aux couples jugés », refaite ici depuis la clé et la référence."""
    cle = json.loads((PRECISION / 'cle_privee.json').read_text(encoding='utf-8'))
    somme = collections.defaultdict(float)
    for ligne in (PRECISION / 'reference_precision_e11.jsonl').read_text(encoding='utf-8').splitlines():
        r = json.loads(ligne)
        c = cle[r['id']]
        somme[c['langue'], r['reponse']] += c['N_h'] / c['n_h']
        somme['ensemble', r['reponse']] += c['N_h'] / c['n_h']
    R = publie()
    for d in ('fr', 'en', 'ensemble'):
        j, f = somme[d, 'juste'], somme[d, 'fausse']
        assert R['domaines'][d]['justes']['total_HT'] == pytest.approx(j, abs=1e-6)
        assert R['domaines'][d]['precision']['estimation_HT'] == pytest.approx(j / (j + f), abs=1e-8)


def test_estimation_dans_les_intervalles_et_controles():
    R = publie()
    assert R['publiable'] and R['estimations_hors_de_l_intervalle_garanti'] == []
    for d in R['domaines'].values():
        if d['vide']:
            continue
        lo, hi = d['precision']['intervalle_garanti']
        assert lo - 1e-6 <= d['precision']['estimation_HT'] <= hi + 1e-6
        lo, hi = d['justes']['intervalle_garanti']
        assert lo - 1e-6 <= d['justes']['total_HT'] <= hi + 1e-6


def petit_tirage():
    """Deux strates : A recensée (2 couples, 1 juste), B (10 couples, 2 tirés : 1 juste, 1 fausse)."""
    population = [{'langue': 'fr', 'fiche': i, 'type_de_texte': 'positif', 'notation': 'N%d' % i, 'strate': 'fr|x|S1|A' if i < 2 else 'fr|x|S2|B'} for i in range(12)]
    cle, reference = {}, []
    for i, rep in ((0, 'juste'), (1, 'fausse'), (2, 'juste'), (3, 'fausse')):
        p = population[i]
        N, n = (2, 2) if i < 2 else (10, 2)
        cle['id%d' % i] = {'strate': p['strate'], 'N_h': N, 'n_h': n, 'langue': 'fr', 'fiche': i, 'type_de_texte': 'positif', 'notation': p['notation']}
        reference.append({'id': 'id%d' % i, 'langue': 'fr', 'reponse': rep})
    return population, cle, reference


def test_adaptateur_sur_un_tirage_calcule_a_la_main():
    D = E.AD.construire(E.mv, *petit_tirage())
    mot = E.mv.Moteur(D, 0, 10)
    mot.methode_principale = 'clopper_pearson_bonferroni'
    r, h, _ = mot.evaluer(E.mv.Domaine('t', None, E.mv.np.ones(12, dtype=bool), 4), avec_tirages=False)
    assert h['Jhat'] == pytest.approx(1 + 5) and h['Fhat'] == pytest.approx(1 + 5)
    lo, hi = r['intervalle_principal']['precision']
    assert lo < 0.5 < hi
    recense = E.mv.np.array([True, True] + [False] * 10)
    r, h, _ = mot.evaluer(E.mv.Domaine('a', None, recense, 2), avec_tirages=False)
    assert r['intervalle_principal']['precision'] == [0.5, 0.5]


def test_adaptateur_refuse_un_jugement_manquant():
    population, cle, reference = petit_tirage()
    with pytest.raises(SystemExit):
        E.AD.construire(E.mv, population, cle, reference[:-1])


def test_kappa_et_precision_du_sous_echantillon():
    paires = [('juste', 'juste')] * 2 + [('fausse', 'fausse')] * 6 + [('juste', 'fausse')] + [('fausse', 'juste')]
    k = E.kappa_cohen(paires)
    # p_o = 0,8 ; p_e = 0,3^2 + 0,7^2 = 0,58
    assert k['kappa'] == pytest.approx((0.8 - 0.58) / 0.42)
    p = E.precision_sous_echantillon([('juste', 1.0), ('fausse', 3.0), ('indecidable', 100.0)])
    assert p['precision_ponderee_par_le_plan'] == 0.25 and p['proportion_brute_non_ponderee'] == 0.5


def test_cout_par_juste_inverse_les_bornes():
    c = E.cout_par_juste(7200.0, 100.0, [50.0, 200.0])
    assert c['cpu_s_par_juste'] == 72.0 and c['cpu_s_par_juste_intervalle'] == [36.0, 144.0]
    assert c['heures_cpu_pour_1000_justes'] == pytest.approx(20.0)
    assert E.cout_par_juste(1.0, 1.0, [0.0, 2.0])['cpu_s_par_juste_intervalle'] == [0.5, None]


def test_deux_executions_identiques(tmp_path):
    sorties = []
    for nom in ('un', 'deux'):
        subprocess.run([sys.executable, '-I', '-B', str(SCRIPT), '--sortie', str(tmp_path / nom)], check=True, capture_output=True)
        sorties.append({f: (tmp_path / nom / f).read_bytes() for f in ('resultats.json', 'RESULTATS_PRECISION_E11.md')})
    assert sorties[0] == sorties[1]
    assert sorties[0] == {f: (MESURE / f).read_bytes() for f in sorties[0]}


def test_aucune_donnee_privee_dans_les_sorties():
    cle = json.loads((PRECISION / 'cle_privee.json').read_text(encoding='utf-8'))
    for f in ('resultats.json', 'RESULTATS_PRECISION_E11.md'):
        s = (MESURE / f).read_text(encoding='utf-8')
        assert not set(re.findall(r'\b[0-9a-f]{8}\b', s)) & set(cle)
        assert '"texte"' not in s and 'libelle' not in s
