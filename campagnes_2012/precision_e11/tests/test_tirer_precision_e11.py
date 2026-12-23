"""Tests de l'auteur du tirage de précision E11 (sans réemploi).

    cd precision_e11 && PYTHONDONTWRITEBYTECODE=1 python3 -m pytest -q -p no:cacheprovider tests

Les premiers portent sur les fonctions (données synthétiques), les derniers sur les sorties produites (ignorés si elles sont absentes)."""
import collections
import hashlib
import importlib.util
import json
import pathlib
import re
import sys

import pytest

sys.dont_write_bytecode = True
RACINE = pathlib.Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location('tirer_precision_e11', RACINE / 'scripts' / 'tirer_precision_e11.py')
T = importlib.util.module_from_spec(spec)
spec.loader.exec_module(T)


def couple(i, langue='fr'):
    return (langue, i, '11A', 'positif')


def test_cle_strate():
    base = {'langue': 'fr', 'classe': 'commun', 'strate': 'S2', 'signature': '11111111', 'a_pref_rang': None, 'a_lex': True}
    assert T.cle_strate(base) == 'fr|commun|S2|11111111|pr0lx1'
    assert T.cle_strate(dict(base, langue='en', a_pref_rang=True)) == 'en|commun|S2|11111111|pr1'
    assert T.cle_strate(dict(base, classe='gagne', signature='00000011')) == 'fr|gagne|S2|00000011'


def test_identifiants():
    assert T.decomposer_id('fr-12-negatif') == ('fr', 12, 'negatif')
    assert T.decomposer_id('en-3-indetermine') == ('en', 3, 'indetermine')
    with pytest.raises(SystemExit):
        T.decomposer_id('en-3-positif')


def doc(codes, issue='complet', emp='x'):
    d = {'issue': issue, 'codes': codes}
    if issue == 'complet':
        d.update(emp_couples=emp, emp_preuves=emp, incomplet_budget=False)
    return d


def test_population_conclue():
    a = {'fr-1-positif': doc([('11A', 'conditionnel'), ('11B', 'non_certifie'), ('11C', 'etabli')]), 'fr-2-positif': doc([('11A', 'conditionnel')])}
    b = {'fr-1-positif': a['fr-1-positif'], 'fr-2-positif': doc([('11A', 'incomplet')], issue='interrompu')}
    lignes, exclus, non_conclus = T.population_conclue(a, b, {'fr-2-positif': 'effet_delai'})
    assert [(r['notation'], r['statut']) for r in lignes] == [('11A', 'conditionnel'), ('11C', 'etabli')]
    assert [x['document'] for x in exclus] == ['fr-2-positif'] and exclus[0]['raison'] == 'effet_delai'
    assert [r['notation'] for r in non_conclus] == ['11B']
    with pytest.raises(SystemExit):
        T.population_conclue(a, b, {})                                  # classe différente de la comparaison : arrêt
    z = {'fr-1-positif': doc([('11A', 'autre')])}
    with pytest.raises(SystemExit):
        T.population_conclue(z, z, {})                                  # statut imprévu : arrêt


def test_tirage_tailles_egales_a_l_allocation():
    membres = {'fr|a': [couple(i) for i in range(100)], 'fr|b': [couple(i) for i in range(100, 120)], 'fr|nouveau_E11': [couple(i) for i in range(200, 229)]}
    n_alloc = {'fr|a': 30, 'fr|b': 12, 'fr|nouveau_E11': 15}
    d = T.tirer(membres, n_alloc)
    assert {s: (x['N'], x['n'], len(x['tires'])) for s, x in d.items()} == {'fr|a': (100, 30, 30), 'fr|b': (20, 12, 12), 'fr|nouveau_E11': (29, 29, 29)}
    assert all(set(x['tires']) <= set(membres[s]) and len(set(x['tires'])) == x['n'] for s, x in d.items())
    assert T.tirer({s: list(reversed(v)) for s, v in membres.items()}, n_alloc) == d      # ne dépend pas de l'ordre d'entrée
    assert T.taille_echantillon('fr|nouveau_E11', 61, 15) == 15                           # au-delà de 60 : allocation
    with pytest.raises(SystemExit):
        T.taille_echantillon('fr|a', 8, 15)                                               # allocation au-delà de N_h : arrêt
    juges = {couple(i) for i in range(10)}
    n = T.compter_juges(d, juges)
    assert n == {s: len(set(x['tires']) & juges) for s, x in d.items()}


def test_probabilite_d_inclusion():
    """Chaque couple, jugé auparavant ou non, est tiré avec la fréquence n/N."""
    N, n, essais = 20, 7, 4000
    couples = [couple(i) for i in range(N)]
    compte = collections.Counter()
    for g in range(essais):
        compte.update(T.tirer({'fr|a': couples}, {'fr|a': n}, graine=g)['fr|a']['tires'])
    assert all(abs(compte[c] / essais - n / N) < 0.04 for c in couples)


def test_identifiants_opaques():
    ids = T.identifiants(500)
    assert len(set(ids)) == 500 and all(re.fullmatch('[0-9a-f]{8}', i) for i in ids) and T.identifiants(500) == ids
    assert not set(T.identifiants(500, frozenset(ids[:50]))) & set(ids[:50])


def test_elements_et_ordres():
    tires = [couple(i) for i in range(30)] + [couple(i, 'en') for i in range(5)]
    textes = {T.id_texte(k[0], k[1], k[3]): 'texte %d' % k[1] for k in tires}
    lib = {(n, lg): n + lg for n in ('1', '11', '11A') for lg in ('fr', 'en')}
    parents = {'11A': '11', '11': '1', '1': None}
    els = T.elements_des_couples(tires, textes, lib, parents)
    assert sorted(k for _, k in els.values()) == sorted(tires)
    e = next(iter(els.values()))[0]
    assert tuple(e) == T.CHAMPS_FEUILLE and [a['notation'] for a in e['ancetres']] == ['1', '11']
    a, b = T.ordonner(els, 'A', 'fr'), T.ordonner(els, 'B', 'fr')
    assert [x['id'] for x in a] != [x['id'] for x in b] and sorted(x['id'] for x in a) == sorted(x['id'] for x in b)
    assert T.ordonner(els, 'A', 'fr') == a and len(T.ordonner(els, 'A', 'en')) == 5


def test_libelle_absent_ecrit_la_mention_sans_changer_les_identifiants():
    """Option (b) du contrat : mention dans la langue du libellé manquant, jamais une autre langue, aucun couple écarté, clés et identifiants inchangés."""
    tires = [couple(i) for i in range(5)] + [couple(i, 'en') for i in range(5)]
    textes = {T.id_texte(k[0], k[1], k[3]): 't' for k in tires}
    parents = {'11A': '1', '1': None}
    complet = {(n, lg): n + lg for n in ('1', '11A') for lg in ('fr', 'en')}
    absents = frozenset({('1', 'fr'), ('11A', 'en')})
    troue = {x: v for x, v in complet.items() if x not in absents}
    a = T.elements_des_couples(tires, textes, complet, parents)
    b = T.elements_des_couples(tires, textes, troue, parents, absents=absents)
    assert {i: k for i, (_, k) in a.items()} == {i: k for i, (_, k) in b.items()}
    fr, en = '(pas de libellé français dans Iconclass)', '(no English label in Iconclass)'
    for e, k in b.values():
        assert tuple(e) == T.CHAMPS_FEUILLE and all(tuple(x) == T.CHAMPS_ANCETRE for x in e['ancetres'])
        obtenu = (e['libelle_langue_du_texte'], e['libelle_en'], e['ancetres'][0]['libelle_langue_du_texte'], e['ancetres'][0]['libelle_en'])
        assert obtenu == (('11Afr', en, fr, '1en') if k[0] == 'fr' else (en, en, '1en', '1en'))
    assert T.compter_mentions([k for k in tires if k[0] == 'fr'], absents, parents) == {
        'elements_portant_une_mention': 5, 'champs_portant_la_mention': {'fr': 5, 'en': 5}}
    assert T.compter_mentions([k for k in tires if k[0] == 'en'], absents, parents) == {
        'elements_portant_une_mention': 5, 'champs_portant_la_mention': {'fr': 0, 'en': 10}}
    with pytest.raises(KeyError):                                                   # manque non constaté : arrêt, pas de repli
        T.elements_des_couples(tires, textes, troue, parents)


def test_parents_sans_repli(tmp_path):
    f = tmp_path / 'p.tsv'
    f.write_text('11A\t11\n11\t-\n', encoding='utf-8')
    with pytest.raises(SystemExit):
        T.lire_parents(f, {'11A'})                                      # « 11 » sans parent n'est pas une racine
    f.write_text('11A\t11\n11\t1\n1\t-\n', encoding='utf-8')
    assert T.chaine_ancetres(T.lire_parents(f, {'11A'}), '11A') == ['1', '11']
    with pytest.raises(SystemExit):
        T.lire_parents(f, {'22'})                                       # notation absente


@pytest.mark.parametrize('langue', ['fr', 'en'])
def test_mise_en_forme_reproduit_les_feuilles_du_19_12(langue):
    """Les fonctions de ce tirage, appliquées aux éléments du 19/12, redonnent les feuilles du 19/12 octet pour octet (json et md)."""
    feuilles = T.C512 / 'feuilles'
    ref = json.loads((feuilles / (langue + '.json')).read_text(encoding='utf-8'))
    parents = {}
    for l in (T.C512 / 'echantillon' / 'parents.tsv').read_text(encoding='utf-8').splitlines():
        n, p = l.split('\t')
        parents[n] = None if p == '-' else p
    besoin = {x for e in ref['elements'] for x in [e['notation']] + T.chaine_ancetres(parents, e['notation'])}
    lib = T.lire_libelles(T.E11 / 'base' / 'iconclass.pl', {(n, lg) for n in besoin for lg in ('fr', 'en')})
    neuve = {c: ref[c] for c in T.CHAMPS_ENTETE}
    neuve['elements'] = [T.element_feuille(e['id'], e['texte'], e['notation'], langue, lib, parents) for e in ref['elements']]
    assert T.rendu_json(neuve).encode() == (feuilles / (langue + '.json')).read_bytes()
    assert T.rendu_md(neuve).encode() == (feuilles / (langue + '.md')).read_bytes()


def test_controle_format_detecte_les_ecarts():
    ref = json.loads((T.C512 / 'feuilles' / 'fr.json').read_text(encoding='utf-8'))
    copie = lambda: json.loads(json.dumps(ref))
    assert T.controler_format(copie(), ref)['conforme']
    a, b, c = copie(), copie(), copie()
    a['question'] += ' '
    b['elements'][0]['statut'] = 'etabli'
    del c['elements'][0]['ancetres'][0]['libelle_en']
    for f in (a, b, c):
        with pytest.raises(SystemExit):
            T.controler_format(f, ref)


# ------------------------------------------------------------------ sorties produites
def lire(nom):
    return json.loads((RACINE / nom).read_text(encoding='utf-8'))


def lire_lignes(nom):
    return [json.loads(l) for l in (RACINE / nom).read_text(encoding='utf-8').splitlines()]


produites = pytest.mark.skipif(not (RACINE / 'SHA256SUMS').exists(), reason='sorties non produites')
K = lambda r: (r['langue'], r['fiche'], r['notation'], r['type_de_texte'])
CHAMPS_CLE = {'langue', 'fiche', 'notation', 'type_de_texte', 'strate', 'N_h', 'n_h', 'probabilite_inclusion', 'poids_fraction'}


@produites
def test_sorties_coherentes():
    pop, tir, cle = lire_lignes('population_e11.jsonl'), lire('tirage.json'), lire('cle_privee.json')
    cellules = tir['cellules']
    assert sum(c['population'] for c in cellules.values()) == len(pop) == len({K(r) for r in pop})
    assert {r['statut'] for r in pop} <= set(T.CONCLUS)
    assert collections.Counter(r['strate'] for r in pop) == {s: c['population'] for s, c in cellules.items() if not c['vide']}
    tires = tir['tirage']
    assert len({K(t) for t in tires}) == len(tires) == sum(c['echantillon'] for c in cellules.values())
    assert collections.Counter(t['strate'] for t in tires) == {s: c['echantillon'] for s, c in cellules.items() if not c['vide']}
    assert {K(t) for t in tires} <= {K(r) for r in pop}
    assert {K(t) for t in tires} == {K(v) for v in cle.values()} and len(cle) == len(tires)       # tous les couples tirés sont à juger
    assert all(cle[t['id_feuille']]['notation'] == t['notation'] and K(cle[t['id_feuille']]) == K(t) for t in tires)
    for v in cle.values():
        c = cellules[v['strate']]
        assert v['probabilite_inclusion'] == '%d/%d' % (c['echantillon'], c['population'])
    assert tir['graine'] == 20261223 and tir['charge'] == tir['echantillon_total']


@produites
def test_tailles_egales_a_l_allocation():
    tir, alloc = lire('tirage.json'), lire('allocation.json')
    n_alloc = {s['strate']: s['n_h'] for d in alloc['langues'].values() for s in d['strates']}
    for s, c in tir['cellules'].items():
        if c['vide']:
            continue
        attendu = c['population'] if s.endswith('nouveau_E11') and c['population'] <= 60 else n_alloc[s]
        assert c['echantillon'] == attendu and c['n_allocation'] == n_alloc[s], s
    assert all(v['a_atteint'] and v['b_atteint'] and v['c_atteint'] for v in tir['controle_echantillon_realise'].values())


@produites
def test_aucun_fichier_ne_dit_quels_couples_avaient_ete_juges():
    tir, cle, pop = lire('tirage.json'), lire('cle_privee.json'), lire_lignes('population_e11.jsonl')
    assert all(set(v) == CHAMPS_CLE for v in cle.values())
    assert all(set(t) == CHAMPS_CLE | {'id_feuille'} for t in tir['tirage'])
    assert all(set(r) == {'langue', 'fiche', 'type_de_texte', 'notation', 'statut', 'strate', 'present_1912'} for r in pop)
    assert 'deja_juges' not in lire('effectifs.json')
    assert isinstance(lire('exclusions.json')['couples_juges_19_12_hors_population_e11_nombre'], int)


@produites
def test_compte_des_juges_du_19_12():
    tir = lire('tirage.json')
    juges = {K(t) for t in json.loads((T.C512 / 'echantillon' / 'tirage.json').read_text(encoding='utf-8'))['tirage']}
    compte = collections.Counter(t['strate'] for t in tir['tirage'] if K(t) in juges)
    assert all(c['juges_19_12_parmi_les_tires'] == compte[s] for s, c in tir['cellules'].items())
    assert tir['juges_19_12_parmi_les_tires']['total'] == sum(compte.values())


@produites
@pytest.mark.parametrize('langue', ['fr', 'en'])
def test_feuilles_produites(langue):
    ref = json.loads((T.C512 / 'feuilles' / (langue + '.json')).read_text(encoding='utf-8'))
    cle = lire('cle_privee.json')
    attendus = {i for i, v in cle.items() if v['langue'] == langue}
    textes = {x['id']: x['texte'] for x in map(json.loads, (T.E11 / 'entrees' / 'commande_P-comp.jsonl').read_text(encoding='utf-8').splitlines())}
    exemplaires = {}
    for x in 'AB':
        f = lire('feuilles/%s/%s.json' % (x, langue))
        assert list(f) == list(ref) and all(f[c] == ref[c] for c in T.CHAMPS_ENTETE)
        assert all(tuple(e) == T.CHAMPS_FEUILLE and all(tuple(a) == T.CHAMPS_ANCETRE for a in e['ancetres']) for e in f['elements'])
        md = (RACINE / 'feuilles' / x / (langue + '.md')).read_text(encoding='utf-8')
        assert md == T.rendu_md(f)
        # textes fixes du Markdown : tout ce qui précède les éléments est identique au 19/12
        md_ref = (T.C512 / 'feuilles' / (langue + '.md')).read_text(encoding='utf-8')
        assert md.split('## Éléments (')[0] == md_ref.split('## Éléments (')[0]
        ids = [e['id'] for e in f['elements']]
        assert len(ids) == len(set(ids)) and set(ids) == attendus
        for e in f['elements']:
            v = cle[e['id']]
            assert e['notation'] == v['notation'] and e['texte'] == textes[T.id_texte(langue, v['fiche'], v['type_de_texte'])]
        assert not set(ids) & {e['id'] for e in ref['elements']}
        exemplaires[x] = f['elements']
    par_id = lambda els: {e['id']: e for e in els}
    assert par_id(exemplaires['A']) == par_id(exemplaires['B'])
    assert [e['id'] for e in exemplaires['A']] != [e['id'] for e in exemplaires['B']]


@produites
def test_mentions_de_libelle_absent_comptees():
    """Plus de blocage ; les mentions présentes dans les feuilles sont celles comptées dans controle_format.json et le MANIFESTE, et les libellés sont réellement
    absents de la base."""
    assert not (RACINE / 'blocage.json').exists()
    controles = lire('controle_format.json')
    manifeste = lire('MANIFESTE.json')['ecarts_au_format_du_19_12']['libelle_iconclass_absent']['par_langue']
    manquants = set()
    for x in 'AB':
        for lg in T.LANGUES:
            f = lire('feuilles/%s/%s.json' % (x, lg))
            elements, champs = 0, {'fr': 0, 'en': 0}
            for e in f['elements']:
                n_avant = sum(champs.values())
                for y in [e] + e['ancetres']:
                    for champ, langue in (('libelle_langue_du_texte', lg), ('libelle_en', 'en')):
                        if y[champ] in T.MENTIONS_ABSENCE.values():
                            assert y[champ] == T.MENTIONS_ABSENCE[langue]
                            champs[langue] += 1
                            manquants.add((y['notation'], langue))
                elements += sum(champs.values()) > n_avant
            attendu = {'elements_portant_une_mention': elements, 'champs_portant_la_mention': champs}
            assert controles['%s/%s' % (x, lg)]['libelles_absents'] == attendu == manifeste[lg]
    assert not set(T.libelles_presents(T.E11 / 'base' / 'iconclass.pl', manquants))


@produites
def test_empreintes():
    for dossier in (RACINE, RACINE / T.ARCHIVE):
        for l in (dossier / 'SHA256SUMS').read_text(encoding='utf-8').splitlines():
            h, nom = l.split('  ', 1)
            assert hashlib.sha256((dossier / nom).read_bytes()).hexdigest() == h, nom
