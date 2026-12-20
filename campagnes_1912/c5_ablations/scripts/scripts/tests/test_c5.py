"""Tests de la campagne c5 du 19/12 : reproductibilité, poids, absence de fuite sur les feuilles, mesurer.py sur un cas synthétique calculable à la main.

    python3 -m pytest -q scripts/tests/test_c5.py

Les tests de l'échantillon réel relancent lancer.sh dans un dossier temporaire (jamais dans echantillon/ ni feuilles/ du dossier de campagne)."""
import importlib.util
import json
import pathlib
import shutil
import subprocess
import sys

import pytest

S = pathlib.Path(__file__).resolve().parent.parent
C5 = S.parent
D14 = pathlib.Path('/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre')
ETATS = C5 / 'etats'


def charger_mesurer():
    spec = importlib.util.spec_from_file_location('mesurer_c5', S / 'mesurer.py')
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def lancer(dest):
    r = subprocess.run(['bash', str(S / 'lancer.sh'), str(dest)], capture_output=True, text=True)
    assert r.returncode == 0, r.stdout + r.stderr
    return dest


@pytest.fixture(scope='module')
def run1(tmp_path_factory):
    return lancer(tmp_path_factory.mktemp('run1'))


@pytest.fixture(scope='module')
def run2(tmp_path_factory):
    return lancer(tmp_path_factory.mktemp('run2'))


# ---------------------------------------------------------------- reproductibilité, effectifs, poids
def test_reproductibilite_sha256sums(run1, run2):
    a = (run1 / 'echantillon' / 'SHA256SUMS').read_text()
    b = (run2 / 'echantillon' / 'SHA256SUMS').read_text()
    assert a == b and len(a.splitlines()) > 15
    for nom in ('echantillon/tirage.json', 'echantillon/cle.json', 'feuilles/fr.json', 'feuilles/en.json', 'echantillon/manifeste.json'):
        assert nom in a


def test_effectifs_par_cellule(run1):
    man = json.load(open(run1 / 'echantillon' / 'manifeste.json', encoding='utf-8'))
    c = man['cellules']
    # § 4.3 (première phase) : strate plus petite prise entière, répartition entre signatures au plus fort reste (cellules hors commun, inchangées)
    assert c['fr|perdu|S1|11111100']['echantillon'] == 20 and c['fr|perdu|S1|11111100']['population'] == 24
    assert (c['fr|perdu|S2|11000000']['echantillon'], c['fr|perdu|S2|11111100']['echantillon']) == (3, 27)
    assert (c['fr|gagne|S1|00000011']['echantillon'], c['fr|gagne|S1|01111111']['echantillon']) == (2, 18)
    assert c['fr|gagne|S2|00000011']['echantillon'] == 30 and c['fr|gagne|S2|00000011']['population'] == 362
    assert c['en|gagne|S1|01111111']['echantillon'] == 20
    assert not any('transitoire' in k for k in c)
    # les cellules commun de la première phase sont remplacées par leurs sous-cellules (deuxième phase)
    assert not any(k.count('|') == 3 and '|commun|' in k for k in c)
    sous = {k: v for k, v in c.items() if '|commun|' in k}
    assert sorted(sous) == sorted(['%s|commun|%s|11111111|%s' % (lg, s_, m) for lg, ms in (('fr', ('pr0lx0', 'pr0lx1', 'pr1lx0', 'pr1lx1')), ('en', ('pr0', 'pr1')))
                                   for s_ in ('S1', 'S2') for m in ms])
    for k, v in sous.items():
        assert v['echantillon'] == max(v['phase1'], min(15, v['population'])) and v['phase1'] + v['phase2'] == v['echantillon']
        assert v['phase1'] + v['phase2'] >= 1
    assert sum(v['population'] for k, v in sous.items() if k.startswith('fr|commun|S1')) == 2088
    assert sum(v['population'] for k, v in sous.items() if k.startswith('fr|commun|S2')) == 67904
    assert sum(v['population'] for k, v in sous.items() if k.startswith('en|commun|S1')) == 488
    assert sum(v['population'] for k, v in sous.items() if k.startswith('en|commun|S2')) == 4853
    assert sum(v['phase1'] for v in sous.values()) == 30 * 4 and man['nombre_phase1'] == 240
    assert man['nombre_complement'] == sum(v['phase2'] for v in sous.values()) == man['complement']['nombre'] <= 250
    assert man['nombre_tire'] == 240 + man['nombre_complement'] and man['nombre_sur_feuilles'] + man['nombre_reemplois'] == man['nombre_tire']
    assert man['population_union'] == 76110
    assert man['controle_signatures']['ok'] is True
    assert sum(v['sur_feuille'] + v['reemploi_1412'] for v in c.values()) == man['nombre_tire']
    assert sum(man['elements_par_feuille'].values()) == man['nombre_sur_feuilles']
    assert 'ÉCART DE MISE EN ŒUVRE' in man['ecart_de_mise_en_oeuvre'] and 'ÉCART DE MISE EN ŒUVRE' in man['choix_d_execution'][0]
    assert man['complement']['graine'] == '20261219:complement'


def test_prefixe_les_240_couples_de_la_premiere_phase_sont_presents(run1):
    """règle du 20/12 : « les couples déjà tirés restent tirés » ; fixture = tirage.json avant le complément."""
    avant = json.load(open(S / 'tests' / 'phase1_240.json', encoding='utf-8'))['couples']
    assert len(avant) == 240
    tir = json.load(open(run1 / 'echantillon' / 'tirage.json', encoding='utf-8'))['tirage']
    k = lambda t: (t['langue'], t['fiche'], t['type_de_texte'], t['notation'])
    assert [tuple(a[:4]) for a in avant] == [k(t) for t in tir[:240]]                       # mêmes couples, même ordre de tirage
    assert all(t['phase'] == 1 for t in tir[:240]) and all(t['phase'] == 2 for t in tir[240:])
    assert {tuple(a[:4]) for a in avant} <= {k(t) for t in tir} and len({k(t) for t in tir}) == len(tir)
    for a, t in zip(avant, tir):
        assert t['cellule_phase1'] == a[4]


def test_poids_d_inclusion(run1):
    tir = json.load(open(run1 / 'echantillon' / 'tirage.json', encoding='utf-8'))
    par_cellule = {}
    for t in tir['tirage']:
        par_cellule.setdefault(t['cellule'], []).append(t)
    for nom, ts in par_cellule.items():
        d = tir['cellules'][nom]
        assert len(ts) == d['echantillon']
        assert abs(sum(t['poids'] for t in ts) - d['population']) < 1e-9          # la somme des poids estime l'effectif de la cellule, sans erreur
        assert all(t['N_cellule'] == d['population'] and t['n_cellule'] == d['echantillon'] for t in ts)
    assert abs(sum(t['poids'] for t in tir['tirage']) - 76110) < 1e-6
    # Σ poids = N par sous-cellule : poids N_sous-cellule / n_sous-cellule (écart de mise en œuvre du 20/12)
    for nom, d in tir['cellules'].items():
        if '|commun|' in nom:
            assert all(abs(t['poids'] - d['population'] / d['echantillon']) < 1e-12 for t in tir['tirage'] if t['cellule'] == nom)
    cle = json.load(open(run1 / 'echantillon' / 'cle.json', encoding='utf-8'))
    assert all(abs(c['poids'] - c['N_cellule'] / c['n_cellule']) < 1e-12 for c in cle.values())


def test_reemplois_hors_feuilles(run1):
    reemp = json.load(open(run1 / 'echantillon' / 'reemplois.json', encoding='utf-8'))
    cle14 = json.load(open(D14 / 'echantillon' / 'cle.json', encoding='utf-8'))
    ids_feuilles = set()
    for lg in ('fr', 'en'):
        ids_feuilles |= {e['id'] for e in json.load(open(run1 / 'feuilles' / ('%s.json' % lg), encoding='utf-8'))['elements']}
    cle = json.load(open(run1 / 'echantillon' / 'cle.json', encoding='utf-8'))
    assert ids_feuilles == set(cle)
    for r in reemp:
        k = (r['langue'], r['fiche'], r['type_de_texte'], r['notation'])
        assert r['marque'] == 'reemploi_1412' and r['reponse'] in ('juste', 'fausse', 'indecidable')
        c14 = cle14[r['id_1412']]
        assert k == (c14['langue'], c14['fiche'], c14['type_de_texte'], c14['notation'])
        assert not any((c['langue'], c['fiche'], c['type_de_texte'], c['notation']) == k for c in cle.values())


# ---------------------------------------------------------------- absence de fuite
INTERDITES = {'S1', 'S2', 'commun', 'perdu', 'gagne', 'transitoire', 'positif', 'negatif', 'indetermine', 'conditionnel'} | {'E%d' % i for i in range(8)}


def test_feuilles_sans_fuite(run1):
    cle = json.load(open(run1 / 'echantillon' / 'cle.json', encoding='utf-8'))
    for lg in ('fr', 'en'):
        f = json.load(open(run1 / 'feuilles' / ('%s.json' % lg), encoding='utf-8'))
        assert list(f) == ['titre', 'langue_du_texte', 'question', 'table_des_reponses', 'accompagnement_des_reponses', 'format_de_reponse', 'elements']
        for e in f['elements']:
            assert list(e) == ['id', 'texte', 'notation', 'libelle_langue_du_texte', 'libelle_en', 'ancetres']
            c = cle[e['id']]
            # aucune valeur de la clé (strate, classe, signature, état, filtre) ne figure parmi les valeurs de l'élément
            valeurs = json.dumps({k: v for k, v in e.items() if k != 'texte'}, ensure_ascii=False)
            assert c['signature'] not in valeurs and c['cellule'] not in valeurs and c['cellule_phase1'] not in valeurs
            assert c['motif_filtres'] is None or c['motif_filtres'] not in valeurs         # le complément (phase 2) et les filtres ne se lisent pas
            assert not {'phase', 'a_pref_rang', 'a_pref_historique', 'a_lex', 'motif_filtres', 'cellule', 'poids'} & set(e)
            assert not INTERDITES & {e['id'], e['notation'], e['libelle_en'], e['libelle_langue_du_texte']}
            assert c['type_de_texte'] not in ('positif', 'negatif', 'indetermine') or c['type_de_texte'] not in valeurs
        md = (run1 / 'feuilles' / ('%s.md' % lg)).read_text(encoding='utf-8')
        for mot in ('signature', 'strate', 'S1', 'S2', 'statut', 'poids', 'commun', 'perdu', 'gagne', 'conditionnel', 'phase', 'complément', 'filtre'):
            assert mot not in md.split('## Éléments')[0], mot
    # en-tête identique, mot pour mot, à celui du 14/12
    f14 = json.load(open(D14 / 'feuilles' / 'fr.json', encoding='utf-8'))
    fr = json.load(open(run1 / 'feuilles' / 'fr.json', encoding='utf-8'))
    for k in ('question', 'table_des_reponses', 'accompagnement_des_reponses', 'format_de_reponse'):
        assert fr[k] == f14[k]


def test_verifier_detecte_une_fuite(run1, tmp_path):
    dest = tmp_path / 'copie'
    shutil.copytree(run1, dest)
    p = dest / 'feuilles' / 'fr.json'
    f = json.load(open(p, encoding='utf-8'))
    f['elements'][0]['strate'] = 'S1'
    json.dump(f, open(p, 'w', encoding='utf-8'), ensure_ascii=False)
    r = subprocess.run([sys.executable, '-I', str(S / '05_verifier.py'), str(dest), str(D14), str(ETATS)], capture_output=True, text=True)
    assert r.returncode == 1 and 'fr_cles_identiques_tous_elements' in r.stdout


def test_verifier_detecte_un_reemploi_sur_la_feuille(run1, tmp_path):
    dest = tmp_path / 'copie2'
    shutil.copytree(run1, dest)
    reemp = json.load(open(dest / 'echantillon' / 'reemplois.json', encoding='utf-8'))
    r0 = reemp[0]
    p = dest / 'feuilles' / ('%s.json' % r0['langue'])
    f = json.load(open(p, encoding='utf-8'))
    textes = {}
    for x in json.load(open(ETATS / 'textes' / 'textes.json', encoding='utf-8')):
        textes[(x['langue'], 'indetermine', x['k'])] = x['indetermine']
    e = dict(f['elements'][0])
    e['id'] = 'deadbeef'
    e['texte'] = textes[(r0['langue'], r0['type_de_texte'], r0['fiche'])]
    e['notation'] = r0['notation']
    f['elements'].append(e)
    json.dump(f, open(p, 'w', encoding='utf-8'), ensure_ascii=False)
    r = subprocess.run([sys.executable, '-I', str(S / '05_verifier.py'), str(dest), str(D14), str(ETATS)], capture_output=True, text=True)
    assert r.returncode == 1 and 'reemplois_absents_des_feuilles_par_texte_et_notation' in r.stdout


def test_transitoire_non_vide_arrete_le_tirage(tmp_path):
    pop = tmp_path / 'population.jsonl'
    ligne = {'langue': 'fr', 'fiche': 1, 'type_de_texte': 'positif', 'notation': '11A', 'signature': '01000000', 'classe': 'transitoire', 'strate': 'S2',
             'premier_etat': 'E1', 's1_b2_premier_etat': False, 'a_c': False, 'a_cert': False, 'a_renf': False, 'comparable': True, 'statut_moteur': 'conditionnel',
             'nombre_hypotheses': 1, 'nombre_preuves': 1}
    pop.write_text(json.dumps(ligne) + '\n', encoding='utf-8')
    r = subprocess.run([sys.executable, '-I', str(S / '02_tirage.py'), str(pop), str(tmp_path), str(D14)], capture_output=True, text=True)
    assert r.returncode != 0 and 'transitoire' in r.stderr


# ---------------------------------------------------------------- mesurer.py sur un cas synthétique
NOMS = ['E%d' % i for i in range(8)]


def groupe(langue, type_t, sig, n, comp=True, a_c=False, a_cert=False, a_renf=False, strate='S2', ph=False, pr=False, lx=False):
    return {'langue': langue, 'type_de_texte': type_t, 'comparable': comp, 'signature': sig, 'a_c': a_c, 'a_cert': a_cert, 'a_renf': a_renf, 'strate': strate,
            'a_pref_historique': ph, 'a_pref_rang': pr, 'a_lex': lx, 'n': n}


def element(i, cellule, N, n, sig, fiche, rep, comp=True, a_c=False, a_renf=False, type_t='indetermine', strate='S2', ph=False, pr=False, lx=False):
    return {'langue': 'fr', 'fiche': fiche, 'type_de_texte': type_t, 'notation': '11A%d' % i, 'classe': 'x', 'strate': strate, 'signature': sig, 'cellule': cellule,
            'N_cellule': N, 'n_cellule': n, 'poids': N / n, 'poids_fraction': '%d/%d' % (N, n), 'a_c': a_c, 'a_cert': False, 'a_renf': a_renf, 'comparable': comp,
            'a_pref_historique': ph, 'a_pref_rang': pr, 'a_lex': lx, 'reponse_attendue': rep}


@pytest.fixture()
def cas(tmp_path):
    """Cellule A (fr, signature 11111111, E0 à E7) : N = 100, n = 4 (2 justes, 2 fausses), poids 25 ; cellule B (11000000, perdu) : N = 10, n = 2 réemployés
    (2 justes), poids 5 ; cellule C (00000011, gagne, filtre A-c) : N = 20, n = 2 (1 juste, 1 indécidable), poids 10.
    Calculs à la main : E0 = A + B : J = 2*25 + 2*5 = 60, F = 50, P = 60/110 ; E7 = A + C : J = 50 + 10 = 60, F = 50, P = 60/110 aussi ;
    A-c = C : J = 10, F = 0, P = 1 ; retirés E1->E2 = B : P = 1 ; ajoutés E5->E6 = C : P = 1 ; A-cert vide."""
    ech = tmp_path / 'echantillon'
    ech.mkdir()
    A, B, C = 'fr|commun|S2|11111111', 'fr|perdu|S2|11000000', 'fr|gagne|S1|00000011'
    cle = {}
    reponses = {}
    for i, rep in enumerate(['juste', 'juste', 'fausse', 'fausse']):
        e = element(i, A, 100, 4, '11111111', 10 + i, rep, a_renf=True)
        cle['a%07d' % i] = {k: v for k, v in e.items() if k != 'reponse_attendue'}
        cle['a%07d' % i]['reemploi_1412'] = False
        reponses['a%07d' % i] = rep
    for i, rep in enumerate(['juste', 'indecidable']):
        e = element(10 + i, C, 20, 2, '00000011', 20 + i, rep, a_c=True, a_renf=True)
        cle['c%07d' % i] = {k: v for k, v in e.items() if k != 'reponse_attendue'}
        cle['c%07d' % i]['reemploi_1412'] = False
        reponses['c%07d' % i] = rep
    reemplois = []
    for i in range(2):
        e = element(20 + i, B, 10, 2, '11000000', 30 + i, 'juste')
        reemplois.append(dict({k: v for k, v in e.items() if k != 'reponse_attendue'}, reemploi_1412=True, id_1412='old%05d' % i, reponse='juste', specificite='adequate',
                              marque='reemploi_1412'))
    json.dump(cle, open(ech / 'cle.json', 'w'))
    json.dump(reemplois, open(ech / 'reemplois.json', 'w'))
    json.dump({'nombre_tire': 8}, open(ech / 'manifeste.json', 'w'))
    textes = {}
    for nom in NOMS:
        textes[nom] = {'fr': {'positif': {'complet': 5, 'comparable': 4}, 'negatif': {'complet': 5, 'comparable': 5}, 'indetermine': {'complet': 10, 'comparable': 10}},
                       'en': {'indetermine': {'complet': 10, 'comparable': 10}}}
    json.dump({'etats': NOMS, 'nulls': {'comptes': {}}, 'groupes': [groupe('fr', 'indetermine', '11111111', 100, a_renf=True), groupe('fr', 'indetermine', '11000000', 10),
                                           groupe('fr', 'indetermine', '00000011', 20, a_c=True, a_renf=True)], 'textes_codes': textes},
              open(ech / 'volumes.json', 'w'))
    ref = {i: {'reponse': r, 'specificite': 'adequate' if r == 'juste' else None} for i, r in reponses.items()}
    json.dump(ref, open(tmp_path / 'reference.json', 'w'))
    return tmp_path


def test_mesurer_precision_HT_calculee_a_la_main(cas):
    m = charger_mesurer()
    sortie = cas / 'mesures.json'
    m.main(['--echantillon', str(cas / 'echantillon'), '--reference', str(cas / 'reference.json'), '--sortie', str(sortie), '--tirages', '300'])
    r = json.load(open(sortie))['par_langue']['fr']['complet']
    e0, e7 = r['etats']['E0']['tous'], r['etats']['E7']['tous']
    assert e0['precision'] == pytest.approx(60 / 110) and e7['precision'] == pytest.approx(60 / 110)
    assert e0['justes_estimes'] == pytest.approx(60) and e0['fausses_estimees'] == pytest.approx(50)
    assert e7['indecidables_estimes'] == pytest.approx(10)                       # un indécidable de poids 10, compté à part
    assert e7['part_indecidable_estimee'] == pytest.approx(10 / 120)
    assert e0['volume_couples'] == 110 and e7['volume_couples'] == 120
    assert e0['textes_dans_echantillon'] == 6 and e7['textes_dans_echantillon'] == 6     # amas = textes : 4 + 2 (E0), 4 + 2 (E7)
    assert e0['textes_codes'] == 20                                             # 5 + 5 + 10 textes
    assert e0['volume_par_texte'] == pytest.approx(110 / 20)
    assert e0['justes_par_texte'] == pytest.approx((60 / 110) * 110 / 20) and e0['justes_par_texte'] == pytest.approx(3.0)   # P x V / textes = J_estimes / textes
    # filtres de E7
    ac = r['filtres_de_E7']['A-c']
    assert ac['precision'] == pytest.approx(1.0) and ac['volume_couples'] == 20
    cert = r['filtres_de_E7']['A-cert']
    assert cert['vide'] is True and cert['precision'] is None and 'vide' in cert['note_filtre']
    renf = r['filtres_de_E7']['A-renf']
    assert renf['volume_couples'] == 120 and 'identique' in renf['note_filtre']
    for f in ('A-pref-historique', 'A-pref-rang', 'A-pref-rang-seulement', 'A-lex'):      # aucun couple de ce cas n'a de filtre vrai : ensembles vides
        assert r['filtres_de_E7'][f]['vide'] is True and r['filtres_de_E7'][f]['precision'] is None
    # transitions : B retiré en E2 (E1->E2), C ajouté en E6 (E5->E6)
    t12 = r['transitions']['E1->E2']
    assert t12['retires']['precision'] == pytest.approx(1.0) and t12['retires']['volume_couples'] == 10 and t12['ajoutes']['volume_couples'] == 0
    # P(E2) = 0,5 (A seul : 2 justes sur 4) ; P(E1) = 60/110 : delta = 0,5 - 60/110
    assert t12['contraste']['delta_precision'] == pytest.approx(0.5 - 60 / 110)
    assert t12['contraste']['delta_justes_par_texte'] == pytest.approx(0.5 * 100 / 20 - 3.0)
    assert t12['requalification_abstention_indicateur'] is False                 # l'ensemble retiré est juste
    t56 = r['transitions']['E5->E6']
    assert t56['ajoutes']['precision'] == pytest.approx(1.0) and t56['ajoutes']['volume_couples'] == 20 and t56['cause_declaree'].startswith('compilation')
    # une transition sans changement
    assert 'aucun couple ajouté ni retiré' in r['transitions']['E2->E3']['note']
    # intervalles : bornes dans [0, 1] et tirages valides
    for m_ in (e0, e7, ac):
        lo, hi = m_['precision_bootstrap']['ic95']
        assert 0 <= lo <= hi <= 1 and m_['precision_bootstrap']['tirages_valides'] > 0


def test_mesurer_bootstrap_deterministe_et_graine(cas):
    m = charger_mesurer()
    args = ['--echantillon', str(cas / 'echantillon'), '--reference', str(cas / 'reference.json'), '--tirages', '200']
    m.main(args + ['--sortie', str(cas / 'a.json')])
    m.main(args + ['--sortie', str(cas / 'b.json')])
    m.main(args + ['--sortie', str(cas / 'c.json'), '--graine', '7'])
    assert (cas / 'a.json').read_bytes() == (cas / 'b.json').read_bytes()
    a = json.load(open(cas / 'a.json'))['par_langue']['fr']['complet']['etats']['E0']['tous']
    c = json.load(open(cas / 'c.json'))['par_langue']['fr']['complet']['etats']['E0']['tous']
    assert a['precision'] == c['precision']                                      # l'estimation ponctuelle ne dépend pas de la graine
    assert json.load(open(cas / 'a.json'))['graine_bootstrap'] == 20261219


def test_mesurer_refuse_une_reference_manquante(cas):
    m = charger_mesurer()
    ref = json.load(open(cas / 'reference.json'))
    ref.pop(sorted(ref)[0])
    json.dump(ref, open(cas / 'reference.json', 'w'))
    with pytest.raises(SystemExit):
        m.main(['--echantillon', str(cas / 'echantillon'), '--reference', str(cas / 'reference.json'), '--sortie', str(cas / 'x.json'), '--tirages', '10'])


def test_kappa_et_baseline(cas):
    m = charger_mesurer()
    ids = sorted(json.load(open(cas / 'echantillon' / 'cle.json')))
    ann = cas / 'ann'
    ann.mkdir()
    A = ['juste', 'juste', 'fausse', 'fausse', 'juste', 'indecidable']
    B = ['juste', 'fausse', 'fausse', 'fausse', 'juste', 'juste']
    for nom, rs in (('A', A), ('B', B)):
        json.dump([{'id': i, 'reponse': r} for i, r in zip(ids, rs)], open(ann / ('fr_%s.json' % nom), 'w'))
    # baseline minimale : en|indetermine S1 : 100 couples, 5 justes / 5 fausses ; S2 : 900 couples, 2 justes / 18 fausses ; fr publié 0,19
    b = cas / 'b14'
    (b / 'adjudication').mkdir(parents=True)
    (b / 'echantillon').mkdir()
    json.dump({'estimation_ponderee_fr': {'precision': 0.19, 'ic95_normal': [0.1, 0.28]},
               'groupes': {'en|S1|indetermine': {'juste': 5, 'fausse': 5, 'precision': 0.5}, 'en|S2|indetermine': {'juste': 2, 'fausse': 18, 'precision': 0.1}}},
              open(b / 'adjudication' / 'mesures.json', 'w'))
    json.dump({'effectifs': {'en|S1|indetermine': 100, 'en|S2|indetermine': 900}, 'effectifs_par_langue': {'fr': 6000, 'en': 1000},
               'textes_retenus_par_langue_texte': {'fr|positif': 20, 'fr|negatif': 20, 'fr|indetermine': 10, 'en|indetermine': 10}},
              open(b / 'echantillon' / 'population_effectifs.json', 'w'))
    sortie = m.main(['--echantillon', str(cas / 'echantillon'), '--reference', str(cas / 'reference.json'), '--sortie', str(cas / 'k.json'), '--tirages', '50',
                     '--annotations', str(ann), '--baseline', str(b)])
    # accord brut 4 / 6 ; pe = 3/6 x 3/6 + 2/6 x 3/6 = 5/12 ; kappa = (2/3 - 5/12) / (7/12) = 3/7
    k = sortie['accord_avant_adjudication']['fr']
    assert k['accord_brut'] == 4 and k['kappa_reponse'] == pytest.approx(3 / 7)
    assert 'non_calcule' in sortie['accord_avant_adjudication']['en']
    c = sortie['comparaison_baseline']['lectures']
    assert c['en']['14_12_publie']['precision'] == pytest.approx(0.1 * 0.5 + 0.9 * 0.1)
    assert c['en']['14_12_publie']['volume_par_texte'] == pytest.approx(1000 / 10)
    assert c['fr']['14_12_publie']['volume_par_texte'] == pytest.approx(6000 / 50)
    assert c['fr']['E0_rejoue']['precision'] == pytest.approx(60 / 110)
    assert c['fr']['E7']['precision'] == pytest.approx(60 / 110)
    assert c['fr']['ecarts']['E0_rejoue_moins_14_12'] == pytest.approx(60 / 110 - 0.19)
    # le périmètre comparable de fr compte 4 + 5 + 10 textes
    assert c['fr']['E0_rejoue']['textes_codes'] == 19


def test_construire_reference(cas, tmp_path):
    ech = cas / 'echantillon'
    cle = json.load(open(ech / 'cle.json'))
    # annotations fr sur les 6 éléments : accord sur 5, désaccord sur un seul, décidé par l'adjudicateur
    ids = sorted(cle)
    ann = tmp_path / 'ann2'
    ann.mkdir()
    A = [{'id': i, 'reponse': 'juste', 'specificite': 'adequate'} for i in ids]
    B = [dict(x) for x in A]
    B[0] = {'id': ids[0], 'reponse': 'fausse'}
    json.dump(A, open(ann / 'fr_A.json', 'w'))
    json.dump(B, open(ann / 'fr_B.json', 'w'))
    json.dump([], open(ann / 'en_A.json', 'w'))
    json.dump([], open(ann / 'en_B.json', 'w'))
    sortie = tmp_path / 'ref.json'
    r = subprocess.run([sys.executable, '-I', str(S / 'construire_reference.py'), str(ech), str(ann), str(sortie)], capture_output=True, text=True)
    assert r.returncode != 0 and 'désaccord sans décision' in (r.stderr + r.stdout)      # pas de repli silencieux
    json.dump([{'id': ids[0], 'reponse': 'juste', 'specificite': 'trop_generale'}], open(ann / 'decisions.json', 'w'))
    r = subprocess.run([sys.executable, '-I', str(S / 'construire_reference.py'), str(ech), str(ann), str(sortie)], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr
    ref = json.load(open(sortie))
    assert ref[ids[0]]['origine'] == 'adjudication' and ref[ids[0]]['specificite'] == 'trop_generale'
    assert all(ref[i]['origine'] == 'accord' for i in ids[1:])


# ---------------------------------------------------------------- deuxième phase : règle du complément (écart de mise en œuvre du 20/12)
def charger_tirage():
    spec = importlib.util.spec_from_file_location('tirage_c5', S / '02_tirage.py')
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def pop_synthetique(effectifs, p_juste, strate='S2'):
    """population fr « commun » : effectifs par motif (a_pref_rang, a_lex) ; y = 1 pour les couples « justes » (fixés d'avance, déterministes)."""
    pop, y = [], {}
    n = 0
    for (pr, lx), N in effectifs.items():
        for i in range(N):
            n += 1
            p = {'langue': 'fr', 'fiche': n // 7, 'type_de_texte': 'indetermine', 'notation': '11A%d' % n, 'signature': '11111111', 'classe': 'commun', 'strate': strate,
                 'a_pref_historique': bool(pr and i % 2), 'a_pref_rang': bool(pr), 'a_lex': bool(lx)}
            pop.append(p)
            y[(p['langue'], p['fiche'], p['type_de_texte'], p['notation'])] = 1 if i < round(p_juste[(pr, lx)] * N) else 0
    return pop, y


def test_complement_regle_15_ou_toute_la_sous_cellule():
    t = charger_tirage()
    pop, _ = pop_synthetique({(0, 0): 300, (0, 1): 12, (1, 0): 60, (1, 1): 40}, {(0, 0): .1, (0, 1): .5, (1, 0): .8, (1, 1): .5})
    t1, _, _, _ = t.phase1(pop, graine=5)
    tirage, det = t.complement(pop, t1, graine='x')
    assert len(t1) == 30
    cle = lambda x: (x['langue'], x['fiche'], x['type_de_texte'], x['notation'])
    assert [cle(a) for a in t1] == [cle(b) for b in tirage[:30]]                      # le préfixe est conservé dans l'ordre
    assert len({cle(x) for x in tirage}) == len(tirage)                              # sans remise, aucun doublon avec la première phase
    for nom, d in det.items():
        N = d['population']
        assert d['echantillon'] == max(d['phase1'], min(15, N))
        ts = [x for x in tirage if x['cellule'] == nom]
        assert len(ts) == d['echantillon'] and sum(x['phase'] == 1 for x in ts) == d['phase1']
        assert abs(sum(x['poids'] for x in ts) - N) < 1e-9                           # Σ poids = N par sous-cellule
    assert det['fr|commun|S2|11111111|pr0lx1']['echantillon'] == 12                  # sous-cellule plus petite que 15 : prise entière
    assert all(d['echantillon'] >= 15 or d['echantillon'] == d['population'] or d['phase2'] == 0 for d in det.values())
    # reproductibilité : même graine, même complément ; autre graine, autre complément
    assert t.complement(pop, t1, graine='x')[0] == tirage
    assert [cle(a) for a in t.complement(pop, t1, graine='y')[0]] != [cle(a) for a in tirage]
    # graine nommée du protocole
    assert t.GRAINE_COMPLEMENT == '20261219:complement' and t.CIBLE_SOUS_CELLULE == 15 and t.PLAFOND_COMPLEMENT == 250


def test_complement_precision_de_E7_sans_biais():
    """L'estimateur de Horvitz-Thompson (poids N_sous-cellule / n_sous-cellule) du nombre de couples justes, donc des fausses et de la précision, est sans biais
    sur de nombreux tirages à deux phases ; les poids phase 1 seuls (N_cellule / n_phase1 sur un échantillon agrandi) ne le seraient pas."""
    t = charger_tirage()
    pop, y = pop_synthetique({(0, 0): 300, (0, 1): 12, (1, 0): 60, (1, 1): 40}, {(0, 0): .1, (0, 1): .5, (1, 0): .8, (1, 1): .5})
    N_tot = len(pop)
    J_vrai = sum(y.values())
    cle = lambda x: (x['langue'], x['fiche'], x['type_de_texte'], x['notation'])
    R = 1500
    Js, Ps, naif = [], [], []
    for r in range(R):
        t1, _, _, _ = t.phase1(pop, graine=r)
        tirage, _ = t.complement(pop, t1, graine='%d:c' % r)
        assert abs(sum(x['poids'] for x in tirage) - N_tot) < 1e-9
        J = sum(x['poids'] * y[cle(x)] for x in tirage)
        F = sum(x['poids'] * (1 - y[cle(x)]) for x in tirage)
        Js.append(J)
        Ps.append(J / (J + F))
        naif.append(sum(y[cle(x)] for x in tirage) / len(tirage) * N_tot)             # moyenne non pondérée : biaisée (les petites sous-cellules sont sur-représentées)
    moy = sum(Js) / R
    sd = (sum((x - moy) ** 2 for x in Js) / (R - 1)) ** .5
    assert abs(moy - J_vrai) < 4 * sd / R ** .5, (moy, J_vrai, sd)
    P_vrai = J_vrai / N_tot
    moyP = sum(Ps) / R
    sdP = (sum((x - moyP) ** 2 for x in Ps) / (R - 1)) ** .5
    assert abs(moyP - P_vrai) < 4 * sdP / R ** .5 + 0.005, (moyP, P_vrai, sdP)       # rapport de deux estimateurs sans biais : biais d'ordre 1/n, négligeable ici
    assert abs(sum(naif) / R - J_vrai) > 20                                          # le contrôle a de la puissance : sans pondération, le biais est détecté


def test_complement_plafond_escalade(tmp_path, monkeypatch):
    t = charger_tirage()
    pop, _ = pop_synthetique({(0, 0): 300, (0, 1): 50, (1, 0): 60, (1, 1): 40}, {(0, 0): .1, (0, 1): .5, (1, 0): .8, (1, 1): .5})
    (tmp_path / 'population.jsonl').write_text('\n'.join(json.dumps(p) for p in pop) + '\n', encoding='utf-8')
    monkeypatch.setattr(t, 'PLAFOND_COMPLEMENT', 10)
    with pytest.raises(SystemExit) as e:
        t.main([str(tmp_path / 'population.jsonl'), str(tmp_path), str(D14)])
    assert e.value.code == 4 and not (tmp_path / 'tirage.json').exists()              # arrêt avant toute écriture


def test_motif_filtres_null_compte_comme_faux():
    t = charger_tirage()
    assert t.motif_filtres({'langue': 'fr', 'a_pref_rang': None, 'a_lex': None}) == 'pr0lx0'
    assert t.motif_filtres({'langue': 'fr', 'a_pref_rang': True, 'a_lex': None}) == 'pr1lx0'
    assert t.motif_filtres({'langue': 'fr', 'a_pref_rang': True, 'a_lex': True}) == 'pr1lx1'
    assert t.motif_filtres({'langue': 'en', 'a_pref_rang': True, 'a_lex': False}) == 'pr1'
    assert t.motif_filtres({'langue': 'en', 'a_pref_rang': None, 'a_lex': False}) == 'pr0'


def test_population_porte_les_filtres_et_les_null(run1):
    vol = json.load(open(run1 / 'echantillon' / 'volumes.json', encoding='utf-8'))
    assert vol['nulls']['comptes']['fr|S1|a_lex'] == 163 and vol['nulls']['comptes']['fr|S2|a_pref_rang'] == 229          # nombres des JOURNAL.md de E7_pref et E7_lex
    assert sum(g['n'] for g in vol['groupes']) == 76110
    pop = [json.loads(l) for l in open(run1 / 'echantillon' / 'population.jsonl', encoding='utf-8')]
    e7 = [p for p in pop if p['signature'][7] == '1']
    assert len(e7) == 75945 and all(p['a_pref_rang'] in (True, False, None) for p in e7)
    assert not any(p['a_pref_rang'] or p['a_pref_historique'] or p['a_lex'] for p in pop if p['signature'][7] == '0')
    assert not any(p['a_lex'] for p in pop if p['langue'] == 'en')
    man = json.load(open(run1 / 'echantillon' / 'manifeste.json', encoding='utf-8'))
    assert man['complement']['nulls_dans_cellules_commun'] == {} and man['complement']['nulls_dans_E7_toute_la_population'] == vol['nulls']['comptes']


# ---------------------------------------------------------------- mesurer.py : cas synthétique à deux phases, calculé à la main
@pytest.fixture()
def cas2(tmp_path):
    """fr, indéterminé, signature 11111111 (commun). Cellule « commun » S2 subdivisée en deux sous-cellules (deux phases de tirage) et S1 en une :
      X = fr|commun|S2|11111111|pr1lx1 : N = 10, n = 5 (2 en phase 1 + 3 en phase 2), poids 2 ; a_pref_historique, a_pref_rang, a_lex vrais ; 4 justes, 1 fausse ;
      Y = fr|commun|S2|11111111|pr1lx0 : N = 40, n = 4, poids 10 ; rang seul (a_pref_rang) ; 3 justes, 1 fausse ;
      W = fr|commun|S2|11111111|pr0lx0 : N = 50, n = 5, poids 10 ; aucun filtre ; 1 juste, 4 fausses ;
      V = fr|commun|S1|11111111|pr1lx0 : N = 6, n = 3, poids 2 ; historique et rang vrais, a_lex faux ; 3 justes.
    Calculs à la main (HT) : X : J = 8, F = 2 ; Y : J = 30, F = 10 ; W : J = 10, F = 40 ; V : J = 6, F = 0.
      E7 : J = 54, F = 52, P = 54/106 ; S1 : P = 1 ; S2 : J = 48, F = 52, P = 0,48.
      A-pref historique = X + V : J = 14, F = 2, P = 7/8 (S2 : X : 0,8 ; S1 : 1) ; A-pref rang = X + Y + V : J = 44, F = 12, P = 11/14 (S2 : 38/50 = 0,76) ;
      retenu sous rang seulement = Y : J = 30, F = 10, P = 0,75 (S1 : vide) ; A-lex = X : P = 0,8 (S1 : vide) ; rang - historique = 11/14 - 7/8."""
    ech = tmp_path / 'echantillon'
    ech.mkdir()
    cle, reponses = {}, {}
    plans = [('X', 'fr|commun|S2|11111111|pr1lx1', 10, ['juste'] * 4 + ['fausse'], 'S2', True, True, True),
             ('Y', 'fr|commun|S2|11111111|pr1lx0', 40, ['juste'] * 3 + ['fausse'], 'S2', False, True, False),
             ('W', 'fr|commun|S2|11111111|pr0lx0', 50, ['juste'] + ['fausse'] * 4, 'S2', False, False, False),
             ('V', 'fr|commun|S1|11111111|pr1lx0', 6, ['juste'] * 3, 'S1', True, True, False)]
    num = 0
    for nom, cell, N, reps, strate, ph, pr, lx in plans:
        n = len(reps)
        for j, rep_ in enumerate(reps):
            num += 1
            e = element(num, cell, N, n, '11111111', 100 + num, rep_, a_renf=True, strate=strate, ph=ph, pr=pr, lx=lx)
            e.pop('reponse_attendue')
            e.update({'reemploi_1412': False, 'phase': 1 if j < 2 else 2})
            i = '%s%07d' % (nom.lower(), j)
            cle[i] = e
            reponses[i] = rep_
    json.dump(cle, open(ech / 'cle.json', 'w'))
    json.dump([], open(ech / 'reemplois.json', 'w'))
    json.dump({'nombre_tire': 17}, open(ech / 'manifeste.json', 'w'))
    textes = {nom: {'fr': {'positif': {'complet': 5, 'comparable': 5}, 'negatif': {'complet': 5, 'comparable': 5}, 'indetermine': {'complet': 10, 'comparable': 10}},
                    'en': {'indetermine': {'complet': 10, 'comparable': 10}}} for nom in NOMS}
    groupes = [groupe('fr', 'indetermine', '11111111', 10, a_renf=True, ph=True, pr=True, lx=True),
               groupe('fr', 'indetermine', '11111111', 40, a_renf=True, pr=True),
               groupe('fr', 'indetermine', '11111111', 50, a_renf=True),
               groupe('fr', 'indetermine', '11111111', 6, a_renf=True, strate='S1', ph=True, pr=True)]
    json.dump({'etats': NOMS, 'groupes': groupes, 'textes_codes': textes, 'nulls': {'comptes': {'fr|S1|a_lex': 3}}}, open(ech / 'volumes.json', 'w'))
    json.dump({i: {'reponse': r, 'specificite': None} for i, r in reponses.items()}, open(tmp_path / 'reference.json', 'w'))
    return tmp_path


def test_mesurer_deux_phases_calcule_a_la_main(cas2):
    m = charger_mesurer()
    sortie = cas2 / 'mesures.json'
    res = m.main(['--echantillon', str(cas2 / 'echantillon'), '--reference', str(cas2 / 'reference.json'), '--sortie', str(sortie), '--tirages', '300'])
    r = res['par_langue']['fr']['complet']
    f = r['filtres_de_E7']
    e7 = r['etats']['E7']['tous']
    assert e7['precision'] == pytest.approx(54 / 106) and e7['justes_estimes'] == pytest.approx(54) and e7['fausses_estimees'] == pytest.approx(52)
    assert e7['volume_couples'] == 106
    assert r['E7_par_S']['S1']['precision'] == pytest.approx(1.0) and r['E7_par_S']['S2']['precision'] == pytest.approx(0.48)
    assert r['E7_par_S']['S1']['volume_couples'] == 6 and r['E7_par_S']['S2']['volume_couples'] == 100
    h, rg, rs, lx = f['A-pref-historique'], f['A-pref-rang'], f['A-pref-rang-seulement'], f['A-lex']
    assert h['precision'] == pytest.approx(7 / 8) and h['volume_couples'] == 16
    assert rg['precision'] == pytest.approx(11 / 14) and rg['volume_couples'] == 56
    assert rs['precision'] == pytest.approx(0.75) and rs['volume_couples'] == 40
    assert lx['precision'] == pytest.approx(0.8) and lx['volume_couples'] == 10
    assert h['par_S']['S2']['precision'] == pytest.approx(0.8) and h['par_S']['S1']['precision'] == pytest.approx(1.0)
    assert rg['par_S']['S2']['precision'] == pytest.approx(0.76) and rg['par_S']['S1']['precision'] == pytest.approx(1.0)
    assert rs['par_S']['S2']['precision'] == pytest.approx(0.75) and rs['par_S']['S1']['vide'] is True
    assert lx['par_S']['S2']['precision'] == pytest.approx(0.8) and lx['par_S']['S1']['vide'] is True
    assert r['A-pref_rang_contre_historique']['tous']['delta_precision'] == pytest.approx(11 / 14 - 7 / 8)
    assert r['A-pref_rang_contre_historique']['par_S']['S2']['delta_precision'] == pytest.approx(0.76 - 0.8)
    assert rg['contraste_a_E7']['delta_precision'] == pytest.approx(11 / 14 - 54 / 106)
    assert res['filtres_null_comptes_comme_non_retenus']['comptes'] == {'fr|S1|a_lex': 3}
    # bootstrap : bornes dans [0, 1]
    for m_ in (e7, h, rg, rs, lx):
        lo, hi = m_['precision_bootstrap']['ic95']
        assert 0 <= lo <= hi <= 1
    # E7 entier reste sans biais malgré les deux phases : la somme des poids de chaque sous-cellule redonne sa population
    cle = json.load(open(cas2 / 'echantillon' / 'cle.json'))
    for cell in {c['cellule'] for c in cle.values()}:
        ts = [c for c in cle.values() if c['cellule'] == cell]
        assert sum(c['poids'] for c in ts) == pytest.approx(ts[0]['N_cellule'])


def test_mesurer_refuse_des_volumes_sans_nulls(cas2):
    m = charger_mesurer()
    v = json.load(open(cas2 / 'echantillon' / 'volumes.json'))
    v.pop('nulls')
    json.dump(v, open(cas2 / 'echantillon' / 'volumes.json', 'w'))
    with pytest.raises(SystemExit):
        m.main(['--echantillon', str(cas2 / 'echantillon'), '--reference', str(cas2 / 'reference.json'), '--sortie', str(cas2 / 'x.json'), '--tirages', '10'])
