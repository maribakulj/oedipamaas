"""Propriété 1 (spécification : Population, Strates) : population E11, N_h par strate, exclusions."""
import collections
import random

import pytest

import oracle_tirage as O


# --------------------------------------------------------------- validation de l'oracle
def test_regle_de_cellule_reproduit_les_effectifs_du_19_12(pop1912):
    cellules = O.lire_json(O.C1912 / 'echantillon' / 'tirage.json')['cellules']
    assert collections.Counter(pop1912.values()) == {s: c['population'] for s, c in cellules.items()}


def test_classes_de_la_comparaison_et_effectifs(passe1, pop, exclus):
    ex, comparaison = exclus
    assert len(passe1) == comparaison['textes'] == 400
    assert len(passe1) - len(ex) == comparaison['classes']['identique']
    assert len(pop[0]) + len(pop[1]) == comparaison['couples_complets_des_deux_cotes']


def test_textes_identiques_memes_couples_en_passe2(passe1, exclus):
    passe2 = O.lire_passe('passe2')
    assert [d for d in passe1 if d not in exclus[0] and sorted(passe1[d]) != sorted(passe2[d])] == []


# --------------------------------------------------------------- positifs
def test_population_e11_egale_la_reconstruction(pop, strate_de):
    lignes = O.lire_jsonl(O.OBJET / 'population_e11.jsonl')
    obtenu = {O.couple(r): (r['statut'], r['strate']) for r in lignes}
    assert len(obtenu) == len(lignes), 'doublons'
    attendu = {k: (s, strate_de[k]) for k, s in pop[0].items()}
    assert set(obtenu) == set(attendu)
    assert [k for k in attendu if obtenu[k] != attendu[k]] == []


def test_effectifs_par_strate(N_h, pop):
    e = O.lire_json(O.OBJET / 'effectifs.json')
    obtenu = {s: n for d in e['effectifs'].values() for s, n in d.items()}
    assert obtenu == dict(N_h)
    assert e['total'] == sum(N_h.values()) == len(pop[0])
    assert e['totaux'] == dict(collections.Counter(k[0] for k in pop[0]))
    assert all(N_h[s] == 0 for s in e['strates_vides'])


def test_textes_exclus_tous_listes(exclus):
    x = O.lire_json(O.OBJET / 'exclusions.json')
    assert {t['document']: t['raison'] for t in x['textes_exclus']} == exclus[0]
    assert x['textes_total'] == 400 and x['textes_retenus'] == 400 - len(exclus[0])


def test_couples_non_certifies_tous_listes(pop):
    x = O.lire_json(O.OBJET / 'exclusions.json')['couples_non_certifies_ecartes']
    attendu = sorted((O.doc_de(k), k[2]) for k in pop[1])
    assert sorted(map(tuple, x['couples'])) == attendu
    assert x['par_langue'] == dict(collections.Counter(k[0] for k in pop[1]))


def test_couples_19_12_absents_par_strate_et_raison(pop, pop1912, exclus):
    x = O.lire_json(O.OBJET / 'exclusions.json')
    non_cert = set(pop[1])
    attendu = collections.defaultdict(collections.Counter)
    for k, s in pop1912.items():
        if k in pop[0]:
            continue
        d = O.doc_de(k)
        raison = ('texte exclu : ' + exclus[0][d]) if d in exclus[0] else ('statut non_certifie dans E11' if k in non_cert else
                                                                         'notation absente de la sortie E11 pour ce texte')
        attendu[s][raison] += 1
    assert x['couples_19_12_absents_de_la_population_e11_par_strate'] == {s: dict(c) for s, c in attendu.items()}


# --------------------------------------------------------------- négatifs et cas limites
def test_negatif_reinclure_les_textes_exclus_se_voit(passe1, pop, exclus):
    # les textes interrompus portent aussi des codes de statut `incomplet` : on n'ajoute à la main que leurs codes conclus
    ajout = {(*O.decouper(d)[:2], n, O.decouper(d)[2]) for d in exclus[0] for n, s in passe1[d] if s in O.CONCLUS}
    presents = {O.couple(r) for r in O.lire_jsonl(O.OBJET / 'population_e11.jsonl')}
    assert not presents & ajout
    assert ajout, 'les textes exclus portent des codes conclus : le filtre est exercé'


def test_negatif_non_certifie_dans_la_population_se_voit(pop, strate_de):
    assert pop[1], 'il existe des couples non certifiés : le filtre est exercé'
    presents = {O.couple(r) for r in O.lire_jsonl(O.OBJET / 'population_e11.jsonl')}
    assert not presents & set(pop[1])


def test_negatif_statut_imprevu_refuse():
    with pytest.raises(AssertionError):
        O.population({'en-1-indetermine': [('1', 'suppose')]}, {})


def test_limite_mini_population():
    sorties = {'en-1-indetermine': [], 'fr-2-positif': [('1', 'non_certifie')], 'fr-2-negatif': [('1', 'etabli')], 'fr-4-positif': [('1', 'etabli')]}
    conclus, non_cert = O.population(sorties, {'fr-4-positif': 'effet_delai'})
    assert conclus == {('fr', 2, '1', 'negatif'): 'etabli'} and non_cert == [('fr', 2, '1', 'positif')]
    assert O.stratifier(conclus, {}) == {('fr', 2, '1', 'negatif'): 'fr|nouveau_E11'}


@pytest.mark.parametrize('graine', [O.GRAINE_FIXE, O.GRAINE_VARIABLE])
def test_generateur_partition_des_codes(graine):
    rng = random.Random(graine)
    for _ in range(50):
        sorties = {'fr-%d-positif' % i: [(str(j), rng.choice(['etabli', 'conditionnel', 'non_certifie'])) for j in range(rng.randrange(6))]
                   for i in range(1, rng.randrange(2, 9))}
        ex = {d: 'effet_delai' for d in sorties if rng.random() < 0.3}
        conclus, non_cert = O.population(sorties, ex)
        assert len(conclus) + len(non_cert) == sum(len(c) for d, c in sorties.items() if d not in ex)
        assert not set(conclus) & set(non_cert) and set(conclus.values()) <= O.CONCLUS
