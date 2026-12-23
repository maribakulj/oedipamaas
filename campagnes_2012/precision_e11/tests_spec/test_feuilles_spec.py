"""Propriétés 4, 5 et 6 (spécification : Feuilles, Clé) : bijection clé/feuilles, contenu de chaque élément, format du 19/12, absence de fuite."""
import collections
import copy
import json
import random
import re

import pytest

import oracle_tirage as O

SEUIL_P = 1e-3
LANGUES = ('fr', 'en')


# --------------------------------------------------------------- 4. clé <-> feuilles
def test_cle_bijective_avec_les_feuilles(cle, feuilles, tirage):
    assert O.defauts_cle(cle, feuilles, tirage['tirage']) == []
    assert all(re.fullmatch('[0-9a-f]{8}', i) for i in cle)


def test_negatif_cle_alteree(cle, feuilles, tirage):
    ids = [e['id'] for e in feuilles[('A', 'fr')]['elements']]
    f = dict(feuilles)
    f[('B', 'fr')] = dict(f[('B', 'fr')], elements=f[('B', 'fr')]['elements'][1:])
    assert 'ids!=cle' in {d[0] for d in O.defauts_cle(cle, f, tirage['tirage'])}
    c = copy.deepcopy(cle)
    c[ids[0]], c[ids[1]] = c[ids[1]], c[ids[0]]
    assert 'id_feuille' in {d[0] for d in O.defauts_cle(c, feuilles, tirage['tirage'])}
    c = copy.deepcopy(cle)
    c[ids[0]] = c[ids[1]]
    assert 'couple_deux_fois_dans_la_cle' in {d[0] for d in O.defauts_cle(c, feuilles, tirage['tirage'])}


def test_limite_identifiants_disjoints_entre_langues_et_ordres_differents(feuilles):
    ids = {(ex, lg): [e['id'] for e in f['elements']] for (ex, lg), f in feuilles.items()}
    assert not set(ids[('A', 'fr')]) & set(ids[('A', 'en')])
    for lg in LANGUES:
        assert sorted(ids[('A', lg)]) == sorted(ids[('B', lg)]) and ids[('A', lg)] != ids[('B', lg)]
        a = {e['id']: e for e in feuilles[('A', lg)]['elements']}
        assert all(a[e['id']] == e for e in feuilles[('B', lg)]['elements'])


# --------------------------------------------------------------- 5. contenu des éléments
def test_oracle_des_ancetres_reproduit_les_feuilles_du_19_12(parents, lib):
    for lg in LANGUES:
        for e in O.lire_json(O.C1912 / 'feuilles' / (lg + '.json'))['elements']:
            assert O.ancetres(parents, e['notation']) == [a['notation'] for a in e['ancetres']], e['notation']
            for x in [e] + e['ancetres']:
                assert (x['libelle_langue_du_texte'], x['libelle_en']) == (lib[(x['notation'], lg)], lib[(x['notation'], 'en')])


def test_notations_tirees_presentes_dans_le_depot_iconclass(cle, hierarchie):
    assert sorted({v['notation'] for v in cle.values()} - hierarchie[1]) == []


@pytest.mark.parametrize('ex', ['A', 'B'])
@pytest.mark.parametrize('lg', LANGUES)
def test_chaque_element_conforme(ex, lg, feuilles, cle, textes, lib, parents):
    mauvais = []
    for e in feuilles[(ex, lg)]['elements']:
        k = O.couple(cle[e['id']])
        assert k[0] == lg
        d = O.defauts_element(e, k, textes, lib, parents)
        if d:
            mauvais.append((e['id'], k, d))
    assert mauvais == [], (len(mauvais), mauvais[:3])


def test_texte_de_la_feuille_est_celui_remis_a_la_commande(textes, exclus):
    lots = {}
    for d in sorted((O.E11 / 'passe1' / 'commande' / 'P-comp').glob('lot_*')):
        lots.update({x['id']: x['texte'] for x in O.lire_jsonl(d / 'entree.jsonl')})
    assert lots == textes


def test_libelles_base_E11_identiques_au_depot_iconclass(cle, lib, parents):
    bruts = O.lire_libelles_bruts()
    besoin = set()
    for v in cle.values():
        besoin.update((n, lg) for n in [v['notation']] + O.ancetres(parents, v['notation']) for lg in (v['langue'], 'en'))
    ecarts = [(k, lib.get(k), bruts.get(k)) for k in sorted(besoin) if k in bruts and lib.get(k, '').strip() != bruts[k].strip()]      # la base E11 retire les espaces de bord du dépôt
    assert ecarts == [], (len(ecarts), ecarts[:5])
    assert [k for k in sorted(besoin) if lib.get(k) == O.DOUBLE] == [], 'libellé double pour une notation présentée'
    absents_base = sorted(k for k in besoin if k not in lib)
    assert [k for k in absents_base if k in bruts] == [], 'une mention ne doit pas masquer un libellé présent dans Iconclass'


def test_limite_mention_de_libelle_absent_exactement_la_ou_il_manque(feuilles, cle, lib):
    for (ex, lg), f in feuilles.items():
        for e in f['elements']:
            for x in [e] + e['ancetres']:
                assert (x['libelle_langue_du_texte'] == O.MENTION[lg]) == ((x['notation'], lg) not in lib), (ex, e['id'], x['notation'])
                assert (x['libelle_en'] == O.MENTION['en']) == ((x['notation'], 'en') not in lib), (ex, e['id'], x['notation'])


@pytest.mark.parametrize('champ', ['texte', 'notation', 'libelle_langue_du_texte', 'libelle_en', 'ancetres', 'champ_en_trop'])
def test_negatif_element_altere(champ, feuilles, cle, textes, lib, parents):
    e = copy.deepcopy(feuilles[('A', 'fr')]['elements'][0])
    k = O.couple(cle[e['id']])
    if champ == 'ancetres':
        e['ancetres'] = e['ancetres'][:-1]
    elif champ == 'champ_en_trop':
        e['statut'] = 'etabli'
    else:
        e[champ] = e[champ] + ' x'
    assert O.defauts_element(e, k, textes, lib, parents)


@pytest.mark.parametrize('graine', [O.GRAINE_FIXE, O.GRAINE_VARIABLE])
def test_generateur_hierarchie_sans_cycle_et_prefixes(graine, parents):
    """Propriété générale de l'oracle des ancêtres : chaîne finie, commençant à une racine d'un caractère."""
    rng = random.Random(graine)
    for n in rng.sample(sorted(parents), 500):
        try:
            c = O.ancetres(parents, n)
        except KeyError:
            continue
        assert len(c[0]) == 1 and len(set(c)) == len(c) and n not in c


def test_negatif_notation_sans_parent_refusee(parents):
    with pytest.raises(KeyError):
        O.ancetres(parents, '99ZZ9')
    assert O.ancetres(parents, '1') == []


# --------------------------------------------------------------- format du 19/12 et absence de champs en trop
def test_dossier_des_feuilles_exactement_huit_fichiers():
    noms = sorted(str(p.relative_to(O.OBJET / 'feuilles')) for p in (O.OBJET / 'feuilles').rglob('*') if p.is_file())
    assert noms == sorted('%s/%s.%s' % (ex, lg, x) for ex in 'AB' for lg in LANGUES for x in ('json', 'md'))


@pytest.mark.parametrize('lg', LANGUES)
def test_gabarit_md_reproduit_le_19_12(lg):
    f = O.lire_json(O.C1912 / 'feuilles' / (lg + '.json'))
    assert O.rendu_md(f) == (O.C1912 / 'feuilles' / (lg + '.md')).read_text(encoding='utf-8')


@pytest.mark.parametrize('ex', ['A', 'B'])
@pytest.mark.parametrize('lg', LANGUES)
def test_format_identique_au_19_12(ex, lg, feuilles):
    ref = O.lire_json(O.C1912 / 'feuilles' / (lg + '.json'))
    f = feuilles[(ex, lg)]
    assert list(f) == list(ref)
    assert {c: f[c] for c in f if c != 'elements'} == {c: ref[c] for c in ref if c != 'elements'}
    assert all(list(e) == O.CHAMPS_ELEMENT and all(list(a) == O.CHAMPS_ANCETRE for a in e['ancetres']) for e in f['elements'])
    brut = (O.OBJET / 'feuilles' / ex / (lg + '.json')).read_text(encoding='utf-8')
    ref_brut = (O.C1912 / 'feuilles' / (lg + '.json')).read_text(encoding='utf-8')
    fin = '\n' if ref_brut.endswith('\n') else ''
    assert brut == json.dumps(f, ensure_ascii=False, indent=1) + fin, 'aucun contenu hors de la structure (clé répétée, etc.)'
    assert (O.OBJET / 'feuilles' / ex / (lg + '.md')).read_text(encoding='utf-8') == O.rendu_md(f)


def test_negatif_gabarit_md_voit_un_ajout(feuilles):
    f = copy.deepcopy(feuilles[('A', 'en')])
    md = (O.OBJET / 'feuilles' / 'A' / 'en.md').read_text(encoding='utf-8')
    f['elements'][0]['texte'] += ' (S1)'
    assert O.rendu_md(f) != md


# --------------------------------------------------------------- 6. ordre et identifiants sans information
def _attributs(feuille, cle, pop):
    out = collections.defaultdict(list)
    for e in feuille['elements']:
        v = cle[e['id']]
        out['strate'].append(v['strate'])
        out['statut'].append(pop[0][O.couple(v)])
        out['texte'].append((v['fiche'], v['type_de_texte']))
        out['type'].append(v['type_de_texte'])
        out['notation'].append(v['notation'])
        out['canonique'].append((v['fiche'], v['type_de_texte'], v['notation']))
    return out


@pytest.mark.parametrize('graine', [O.GRAINE_FIXE, O.GRAINE_VARIABLE])
@pytest.mark.parametrize('ex', ['A', 'B'])
@pytest.mark.parametrize('lg', LANGUES)
def test_ordre_non_correle(graine, ex, lg, feuilles, cle, pop):
    a = _attributs(feuilles[(ex, lg)], cle, pop)
    rng = random.Random(graine)
    p = {}
    for nom in ('strate', 'statut', 'type'):
        p[nom + '/position'] = O.p_permutation(O.stat_kruskal, a[nom], rng)
        p[nom + '/blocs'] = O.p_permutation(O.stat_adjacents, a[nom], rng)
    for nom in ('texte', 'notation'):
        p[nom + '/blocs'] = O.p_permutation(O.stat_adjacents, a[nom], rng)
    pos = list(range(len(a['canonique'])))
    p['canonique/position'] = O.p_permutation(lambda v: abs(O.spearman(v, pos)), a['canonique'], rng)
    assert {k: v for k, v in p.items() if v < SEUIL_P} == {}


def test_ordres_A_et_B_independants_et_identifiants_opaques(feuilles, cle, pop):
    rng = random.Random(O.GRAINE_FIXE)
    for lg in LANGUES:
        a = [e['id'] for e in feuilles[('A', lg)]['elements']]
        b = {e['id']: i for i, e in enumerate(feuilles[('B', lg)]['elements'])}
        assert O.p_permutation(lambda v: abs(O.spearman(v, list(range(len(v))))), [b[i] for i in a], rng) > SEUIL_P
    ids = sorted(cle)      # ordre des identifiants : ne doit porter ni la strate ni l'ordre canonique
    assert O.p_permutation(O.stat_kruskal, [cle[i]['strate'] for i in ids], rng) > SEUIL_P
    assert O.p_permutation(O.stat_kruskal, [cle[i]['langue'] for i in ids], rng) > SEUIL_P
    rang_id = list(range(len(ids)))
    canon = [O.couple(cle[i]) for i in ids]
    assert O.p_permutation(lambda v: abs(O.spearman(v, rang_id)), canon, rng) > SEUIL_P


@pytest.mark.parametrize('cle_de_tri', ['strate', 'texte'])
def test_negatif_un_ordre_trie_serait_detecte(cle_de_tri, feuilles, cle, pop):
    a = _attributs(feuilles[('A', 'en')], cle, pop)
    rng = random.Random(O.GRAINE_FIXE)
    assert O.p_permutation(O.stat_adjacents, sorted(a[cle_de_tri]), rng) < SEUIL_P
    if cle_de_tri == 'strate':
        assert O.p_permutation(O.stat_kruskal, sorted(a[cle_de_tri]), rng) < SEUIL_P


def test_limite_une_seule_etiquette_ne_declenche_rien():
    assert O.p_permutation(O.stat_adjacents, ['x'] * 30, random.Random(0), reps=99) == 1.0
