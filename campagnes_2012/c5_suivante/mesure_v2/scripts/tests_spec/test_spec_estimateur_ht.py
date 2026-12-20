"""Estimateur de Horvitz-Thompson (PROTOCOLE § 5, § 8 contrôle 2) et ensemble commun C (§ 4) sur une petite population ÉNUMÉRABLE.

Chaque strate est homogène (même famille de notation, mêmes filtres, même S) pour que tout sous-domaine publié soit une réunion de strates : voir
test_spec_robustesse.py pour le cas contraire.
La population fabriquée a trois strates de tirage (3 couples chacune, 2 tirés) : les 27 échantillons possibles sont tous exécutés par le programme,
et l'espérance exacte de l'estimateur est comparée à la vérité de la population (aucune simulation aléatoire).
Un des textes (f3) est interrompu en E4 : il est hors de C ; ses couples forment une strate de tirage recensée à part (voir test_spec_robustesse.py pour
le cas d'une strate mêlant textes de C et hors de C), ses couples tirés contribuent 0 (domaine d'estimation) et l'estimateur reste sans biais pour C.

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_estimateur_ht.py
"""
import itertools
import shutil

import pytest

import outils_spec as O

# couple -> (texte, strate, pr, vérité)
POP = [
    # strate A : S1, 3 couples
    ('11A1', 'f1', 'S1', False, 'juste'), ('11A2', 'f2', 'S1', False, 'fausse'), ('11A3', 'f1', 'S1', False, 'juste'),
    # strate B : S2, 3 couples
    ('31A', 'f1', 'S2', False, 'fausse'), ('31B', 'f2', 'S2', False, 'indecidable'), ('31C', 'f2', 'S2', False, 'juste'),
    # strate C : S2 avec filtre, 3 couples
    ('61E', 'f1', 'S2', True, 'juste'), ('61F', 'f2', 'S2', True, 'fausse'), ('61H', 'f1', 'S2', True, 'juste'),
    # strate D : S1 avec filtre, recensée (3 tirés sur 3), tous sur le texte f3 (hors de C)
    ('62G', 'f3', 'S1', True, 'juste'), ('62H', 'f3', 'S1', True, 'juste'), ('62I', 'f3', 'S1', True, 'fausse'),
]
EN = [('11A', 'juste'), ('12B', 'fausse'), ('13C', 'indecidable')]
HORS_C = ('fr', 'positif', 'f3')


def population():
    cp = [O.couple('fr', f, n, strate=s, pr=pr) for (n, f, s, pr, _) in POP]
    cp += [O.couple('en', 'e1', n) for n, _ in EN]
    return cp


def strates():
    """Les trois strates de couples français : indices dans POP."""
    return [[0, 1, 2], [3, 4, 5], [6, 7, 8]]          # les trois strates tirées partiellement (2 sur 3) ; la strate D (9, 10, 11) est recensée


@pytest.fixture(scope='module')
def enumeration(tmp_path_factory):
    """Exécute le programme sur les 27 échantillons ; retourne une liste de (indices tirés, resultats)."""
    racine = tmp_path_factory.mktemp('ht')
    sorties = []
    for k, choix in enumerate(itertools.product(*[list(itertools.combinations(s, 2)) for s in strates()])):
        tires = [i for c in choix for i in c] + [9, 10, 11]
        rep = {('fr', POP[i][1], 'positif', POP[i][0]): POP[i][4] for i in tires}
        for n, v in EN:
            rep[('en', 'e1', 'positif', n)] = v
        camp = racine / ('c%d' % k)
        O.fabriquer_campagne(camp, population(), rep, interrompus={'E4': [HORS_C]})
        code, out, err, res = O.lancer_mesure(camp, racine / ('s%d' % k))
        assert code == 0, err
        sorties.append((tires, res))
        shutil.rmtree(camp)
    return sorties


def poids(i):
    return 1.0 if i >= 9 else 3 / 2          # N_h = 3 ; n_h = 2 (strates A, B, C) ou 3 (strate D, recensée)


def est_dans_C(i):
    return POP[i][1] != 'f3'


def vrai_total(etiquette):
    return sum(1 for i in range(len(POP)) if est_dans_C(i) and POP[i][4] == etiquette)


def test_vingt_sept_echantillons(enumeration):
    assert len(enumeration) == 27


@pytest.mark.parametrize('etiquette,cle', [('juste', 'justes'), ('fausse', 'fausses'), ('indecidable', 'indecidables')])
def test_HT_sans_biais_sur_la_population_enumerable(enumeration, etiquette, cle):
    moyenne = sum(dom_E7(res)['estimation'][cle] for _, res in enumeration) / len(enumeration)
    assert abs(moyenne - vrai_total(etiquette)) < 1e-9, (moyenne, vrai_total(etiquette))


def dom_E7(res):
    return O.dom_etat(res, 'C', 'fr', 'E7')


def test_HT_est_calcule_comme_somme_des_poids_des_couples_tires_du_domaine(enumeration):
    for tires, res in enumeration:
        J = sum(poids(i) for i in tires if est_dans_C(i) and POP[i][4] == 'juste')
        F = sum(poids(i) for i in tires if est_dans_C(i) and POP[i][4] == 'fausse')
        e = dom_E7(res)['estimation']
        assert abs(e['justes'] - J) < 1e-12 and abs(e['fausses'] - F) < 1e-12 and abs(e['jugees'] - (J + F)) < 1e-12
        if J + F > 0:
            assert abs(e['precision'] - J / (J + F)) < 1e-12
        else:
            assert e['precision'] is None


def test_cas_negatif_sans_les_poids_l_estimation_serait_biaisee(enumeration):
    # garde-fou du test d'absence de biais : la somme NON pondérée des justes tirés dans C n'est pas sans biais ici (poids 3/2 != 1)
    moyenne = sum(sum(1 for i in tires if est_dans_C(i) and POP[i][4] == 'juste') for tires, _ in enumeration) / len(enumeration)
    assert abs(moyenne - vrai_total('juste')) > 0.5


def test_justes_par_texte_est_justes_sur_nombre_de_textes(enumeration):
    for _, res in enumeration:
        d = dom_E7(res)
        assert d['textes'] == 2                       # f1 et f2 (f3 est hors de C)
        assert abs(d['estimation']['justes_par_texte'] - d['estimation']['justes'] / 2) < 1e-12


def test_somme_des_estimations_par_texte_egale_l_estimation_d_ensemble(enumeration):
    """§ 8, contrôle 2 : somme par texte = estimation d'ensemble (arrondi flottant), vérifiée avec un calcul par texte indépendant."""
    for tires, res in enumeration:
        par_texte = {}
        for i in tires:
            if est_dans_C(i) and POP[i][4] == 'juste':
                par_texte[POP[i][1]] = par_texte.get(POP[i][1], 0.0) + poids(i)
        for etat in ('E0', 'E3', 'E7'):
            assert abs(sum(par_texte.values()) - O.dom_etat(res, 'C', 'fr', etat)['estimation']['justes']) < 1e-12
        assert res['controles']['2']['ok'] is True
        assert res['controles']['2']['ecart_max_absolu'] < 1e-9


def test_les_tires_hors_de_C_contribuent_zero_et_sont_comptes(enumeration):
    for tires, res in enumeration:
        n_hors = sum(1 for i in tires if not est_dans_C(i))
        assert n_hors == 3 and res['ensemble_commun']['couples_tires_hors_de_C'] == 3
        # le domaine est borné à C : les justes de f3 (poids 1) ne sont dans aucune estimation de C
        assert dom_E7(res)['estimation']['justes'] == sum(poids(i) for i in tires if est_dans_C(i) and POP[i][4] == 'juste')


# ---------------------------------------------------------------- § 4 : ensemble commun C
def _camp(tmp_path, interrompus, textes=('f1', 'f2', 'f3', 'f4')):
    cp = []
    rep = {}
    for k, f in enumerate(textes):
        for j in range(3):
            c = O.couple('fr', f, '3%d%d' % (k, j))
            cp.append(c)
            rep[O.cle_couple(c)] = 'juste' if j == 0 else 'fausse'
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = 'fausse'
    O.fabriquer_campagne(tmp_path / 'c', cp, rep, interrompus=interrompus)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err
    return res


def test_C_est_l_ensemble_des_textes_complets_dans_tous_les_etats(tmp_path):
    res = _camp(tmp_path, {})
    ec = res['ensemble_commun']
    assert ec['textes_total'] == {'fr': 4, 'en': 1} and ec['textes_dans_C'] == {'fr': 4, 'en': 1} and ec['textes_hors_C'] == []


@pytest.mark.parametrize('etat', ['E0', 'E3', 'E7'])
def test_un_texte_interrompu_dans_un_seul_etat_sort_de_C(tmp_path, etat):
    res = _camp(tmp_path, {etat: [('fr', 'positif', 'f2')]})
    ec = res['ensemble_commun']
    assert ec['textes_dans_C'] == {'fr': 3, 'en': 1}
    assert ec['textes_hors_C'] == [{'langue': 'fr', 'type_de_texte': 'positif', 'fiche': 'f2'}]
    # le texte est listé par état, et seulement dans l'état où il est interrompu
    assert [x['fiche'] for x in ec['hors_C_par_etat'][etat]] == ['f2']
    assert all(ec['hors_C_par_etat'][e] == [] for e in O.ETATS if e != etat)
    # toutes les comparaisons se font sur C : trois textes
    assert O.dom_etat(res, 'C', 'fr', 'E0')['textes'] == 3 and O.dom_etat(res, 'C', 'fr', 'E7')['textes'] == 3


def test_C_est_l_intersection_pas_l_union_des_etats_complets(tmp_path):
    # f1 interrompu en E1, f2 interrompu en E5, f3 en E1 et E5 : seul f4 est complet partout
    res = _camp(tmp_path, {'E1': [('fr', 'positif', 'f1'), ('fr', 'positif', 'f3')], 'E5': [('fr', 'positif', 'f2'), ('fr', 'positif', 'f3')]})
    ec = res['ensemble_commun']
    assert ec['textes_dans_C'] == {'fr': 1, 'en': 1}
    assert sorted(x['fiche'] for x in ec['textes_hors_C']) == ['f1', 'f2', 'f3']
    assert len(ec['textes_hors_C']) == 3                 # f3 compté une seule fois


def test_tous_les_textes_francais_interrompus_C_vide_arret_explicite_ou_resultat_sans_trace_d_erreur(tmp_path):
    """Cas limite : C n'a aucun texte français. Le programme doit produire un résultat (domaines vides) OU s'arrêter par le message prévu
    (DONNÉE MANQUANTE OU INCOHÉRENTE, code 1), jamais par une exception non gérée."""
    cp = []
    rep = {}
    for k, f in enumerate(('f1', 'f2')):
        for j in range(3):
            c = O.couple('fr', f, '3%d%d' % (k, j))
            cp.append(c)
            rep[O.cle_couple(c)] = 'juste'
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = 'fausse'
    O.fabriquer_campagne(tmp_path / 'c', cp, rep, interrompus={'E2': [('fr', 'positif', 'f1'), ('fr', 'positif', 'f2')]})
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert 'Traceback' not in err, err[-600:]
    if code == 0:
        assert res['ensemble_commun']['textes_dans_C']['fr'] == 0
    else:
        assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err
