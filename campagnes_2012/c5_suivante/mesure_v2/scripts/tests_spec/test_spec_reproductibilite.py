"""Reproductibilité (PROTOCOLE § 11 ; LISEZMOI : « deux exécutions de mesurer_v2.py donnent le même resultats_v2.json à l'octet ») sur les données du 19/12.

Le programme lit la campagne du 19/12 (lecture seule) ; les sorties vont dans des dossiers temporaires. Environ une minute par exécution.

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_reproductibilite.py
"""
import hashlib
import subprocess
import sys

import pytest

import outils_spec as O

COUVERTURE = O.RACINE / 'couverture.json'


def executer(sortie, *args):
    sortie.mkdir()
    r = subprocess.run([sys.executable, '-B', str(O.SCRIPTS / 'mesurer_v2.py'), '--sortie', str(sortie), '--couverture', str(COUVERTURE), *args],
                       capture_output=True, text=True)
    return r


@pytest.fixture(scope='module')
def deux_executions(tmp_path_factory):
    d = tmp_path_factory.mktemp('repro')
    return executer(d / 'a'), executer(d / 'b'), d


def test_les_deux_executions_reussissent(deux_executions):
    a, b, _ = deux_executions
    assert a.returncode == 0, a.stderr[-500:]
    assert b.returncode == 0, b.stderr[-500:]


def test_deux_executions_donnent_des_sorties_identiques_a_l_octet(deux_executions):
    a, b, d = deux_executions
    fa, fb = (d / 'a' / 'resultats_v2.json').read_bytes(), (d / 'b' / 'resultats_v2.json').read_bytes()
    assert hashlib.sha256(fa).hexdigest() == hashlib.sha256(fb).hexdigest()
    assert fa == fb
    assert a.stdout == b.stdout


def test_la_sortie_livree_est_celle_que_le_programme_produit(deux_executions):
    """Le fichier resultats_v2.json livré (SHA256SUMS) doit être ce que produit le programme livré avec les mêmes entrées."""
    a, b, d = deux_executions
    livre = O.RACINE / 'resultats_v2.json'
    assert livre.read_bytes() == (d / 'a' / 'resultats_v2.json').read_bytes()


def test_graine_differente_change_les_intervalles_simules_pas_l_estimation(tmp_path):
    """Cas négatif : la graine pilote les tirages Beta et le bootstrap (secondaires) ; les estimations de Horvitz-Thompson et l'intervalle garanti n'en dépendent pas."""
    import json
    r1 = executer(tmp_path / 'g1', '--tirages-beta', '2000', '--tirages-bootstrap', '500', '--graine', '1')
    r2 = executer(tmp_path / 'g2', '--tirages-beta', '2000', '--tirages-bootstrap', '500', '--graine', '2')
    assert r1.returncode == 0 and r2.returncode == 0, (r1.stderr[-300:], r2.stderr[-300:])
    a = json.loads((tmp_path / 'g1' / 'resultats_v2.json').read_text(encoding='utf-8'))
    b = json.loads((tmp_path / 'g2' / 'resultats_v2.json').read_text(encoding='utf-8'))
    da, db = a['par_perimetre']['C']['fr']['etats']['E7'], b['par_perimetre']['C']['fr']['etats']['E7']
    assert da['estimation'] == db['estimation']
    assert da['intervalle_clopper_pearson_bonferroni'] == db['intervalle_clopper_pearson_bonferroni']
    assert da['intervalle_beta_non_valide']['precision'] != db['intervalle_beta_non_valide']['precision']


def _domaines(o, chemin=()):
    """Tous les blocs de domaine (qui portent à la fois « estimation » et l'intervalle garanti)."""
    if isinstance(o, dict):
        if 'estimation' in o and 'intervalle_clopper_pearson_bonferroni' in o:
            yield chemin, o
        for k, v in o.items():
            yield from _domaines(v, chemin + (k,))


def test_estimation_ponctuelle_toujours_dans_l_intervalle_garanti_sans_extension(deux_executions):
    """§ 5 (validation) : l'estimation ponctuelle est toujours dans l'intervalle garanti ; vérifiée sur chaque domaine publié, à partir des nombres seuls."""
    import json
    a, b, d = deux_executions
    res = json.loads((d / 'a' / 'resultats_v2.json').read_text(encoding='utf-8'))
    n = 0
    for chemin, dom in _domaines(res):
        p = dom['estimation']['precision']
        g = dom['intervalle_clopper_pearson_bonferroni']
        if p is None or g.get('precision') is None:
            continue
        n += 1
        assert g['precision'][0] - 1e-6 <= p <= g['precision'][1] + 1e-6, chemin
        assert g['etendu_pour_inclure_l_estimation_ponctuelle'] is False, chemin
        assert 0.0 <= g['precision'][0] <= g['precision'][1] <= 1.0, chemin
        assert g['H'] >= 1 and g['strates_sans_couple_tire'] <= g['H'], chemin
    assert n > 100                                          # on a bien parcouru les états, filtres et ventilations


def test_controles_du_19_12_passent_et_la_sortie_est_publiable(deux_executions):
    import json
    a, b, d = deux_executions
    res = json.loads((d / 'a' / 'resultats_v2.json').read_text(encoding='utf-8'))
    assert res['publiable'] is True
    assert all(res['controles'][str(i)]['ok'] for i in range(1, 7))
