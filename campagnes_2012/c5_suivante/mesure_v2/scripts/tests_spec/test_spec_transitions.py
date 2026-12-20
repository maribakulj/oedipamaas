"""§ 7 : abstention et correction effective (identité comptable, partage de Shapley à deux facteurs, remplacements, transitions sans changement).

Population fabriquée RECENSÉE (poids 1), pour que les valeurs attendues se calculent à la main d'après les formules du § 7 :
  P_abst = (J - J_retirés) / (N - N_retirés) ; P_ajout = (J + J_ajoutés) / (N + N_ajoutés) ;
  partage de Shapley de ΔP = P(S') - P(S) : moyenne des deux ordres, somme exactement ΔP.
Les attentes sont calculées ici en fractions exactes, sans lire le programme.

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_transitions.py
"""
import random
from fractions import Fraction

import pytest

import mesurer_v2 as M
import outils_spec as O

SIG_G, SIG_R, SIG_A = '11111111', '10000000', '01111111'

#             (notation, texte, vérité)
GARDES = [('31A', 'f1', 'juste'), ('31B', 'f2', 'juste'), ('31C', 'f3', 'fausse'), ('41A', 'f1', 'juste'), ('41B', 'f2', 'juste'), ('41C', 'f3', 'fausse')]
RETIRES = [('73D82', 'f1', 'fausse'), ('11H(Q)', 'f2', 'fausse'), ('45A1', 'f1', 'juste'), ('52B', 'f3', 'fausse'), ('36C', 'f3', 'indecidable')]
AJOUTES = [('73D83', 'f1', 'juste'), ('11H(R)', 'f3', 'juste'), ('52C', 'f3', 'fausse')]


def comptes(lot):
    J = sum(1 for _, _, v in lot if v == 'juste')
    F = sum(1 for _, _, v in lot if v == 'fausse')
    return J, J + F, len(lot)             # justes, couples jugés (J + F, indécidables à part), volume


def fabriquer(tmp_path, gardes=GARDES, retires=RETIRES, ajoutes=AJOUTES, statuts_g=None, nhyp_g=None):
    cp, rep = [], {}
    for lot, sig in ((gardes, SIG_G), (retires, SIG_R), (ajoutes, SIG_A)):
        for n, f, v in lot:
            c = O.couple('fr', f, n, sig=sig, statuts=(statuts_g or {}).get(n, {}) if sig == SIG_G else {}, nhyp=(nhyp_g or {}).get(n, {}) if sig == SIG_G else {})
            cp.append(c)
            rep[O.cle_couple(c)] = v
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = ('juste', 'fausse', 'juste')[j]
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err
    return res


@pytest.fixture(scope='module')
def res(tmp_path_factory):
    return fabriquer(tmp_path_factory.mktemp('tr'), statuts_g={'31A': {'E1': 'autre'}}, nhyp_g={'31B': {'E1': 2}})


def attendu(retires=RETIRES, gardes=GARDES, ajoutes=AJOUTES):
    Jr, Nr, Vr = comptes(retires)
    Jg, Ng, Vg = comptes(gardes)
    Ja, Na, Va = comptes(ajoutes)
    P = Fraction(Jr + Jg, Nr + Ng)
    P2 = Fraction(Jg + Ja, Ng + Na)
    Pabs = Fraction(Jr + Jg - Jr, Nr + Ng - Nr)
    Paj = Fraction(Jr + Jg + Ja, Nr + Ng + Na)
    dP = P2 - P
    part_abs = ((Pabs - P) + (P2 - Paj)) / 2
    part_aj = ((Paj - P) + (P2 - Pabs)) / 2
    return dict(P=P, P2=P2, Pabs=Pabs, Paj=Paj, dP=dP, part_abs=part_abs, part_aj=part_aj, Jr=Jr, Nr=Nr, Jg=Jg, Ng=Ng, Ja=Ja, Na=Na, Vr=Vr, Vg=Vg, Va=Va)


@pytest.mark.parametrize('nom', ['E0->E1', 'E0->E7'])
def test_valeurs_du_paragraphe_7_a_la_main(res, nom):
    a = attendu()
    t = res['transitions']['fr'][nom]
    p = t['precision']
    for cle, v in (('P_S', a['P']), ('P_Sprime', a['P2']), ('P_abst', a['Pabs']), ('P_ajout', a['Paj']), ('delta_P', a['dP']),
                   ('part_abstention', a['part_abs']), ('part_ajout', a['part_aj'])):
        assert abs(p[cle]['valeur'] - float(v)) < 1e-12, (nom, cle)
    # la somme des deux parts est ΔP, sans résidu
    assert abs(p['part_abstention']['valeur'] + p['part_ajout']['valeur'] - p['delta_P']['valeur']) < 1e-13
    assert abs(t['somme_des_parts_moins_delta_P']) < 1e-13


@pytest.mark.parametrize('nom', ['E0->E1', 'E0->E7'])
def test_identite_comptable(res, nom):
    a = attendu()
    ic = res['transitions']['fr'][nom]['identite_comptable']
    # J(S') = J(S) - J_retirés + J_ajoutés ; N(S') = N(S) - N_retirés + N_ajoutés (N = couples jugés J + F)
    assert ic['J_S'] == pytest.approx(a['Jr'] + a['Jg']) and ic['J_Sprime'] == pytest.approx(a['Jg'] + a['Ja'])
    assert ic['N_S'] == pytest.approx(a['Nr'] + a['Ng']) and ic['N_Sprime'] == pytest.approx(a['Ng'] + a['Na'])
    assert ic['J_Sprime'] == pytest.approx(ic['J_S'] - ic['J_retires'] + ic['J_ajoutes'])
    assert ic['N_Sprime'] == pytest.approx(ic['N_S'] - ic['N_retires'] + ic['N_ajoutes'])
    assert abs(ic['ecart_J']) < 1e-9 and abs(ic['ecart_N']) < 1e-9 and ic['ecart_volume_exact'] == 0
    e = res['transitions']['fr'][nom]['effectifs_exacts']
    assert (e['retires'], e['gardes'], e['ajoutes'], e['S'], e['Sprime']) == (5, 6, 3, 11, 9)


def test_les_indecidables_sont_comptes_a_part_et_hors_de_N(res):
    ic = res['transitions']['fr']['E0->E1']['identite_comptable']
    assert ic['N_retires'] == pytest.approx(4)            # 5 retirés dont 1 indécidable : N = J + F = 4
    e = res['transitions']['fr']['E0->E1']['ensembles']['retires']
    assert e['estimation']['indecidables'] == pytest.approx(1) and e['estimation']['jugees'] == pytest.approx(4)


def test_statut_et_nombre_d_hypotheses_changes_chez_les_gardes(res):
    e = res['transitions']['fr']['E0->E1']['effectifs_exacts']
    assert e['gardes_avec_statut_change'] == 1 and e['gardes_avec_nombre_d_hypotheses_change'] == 1
    # E1 -> E2 : les mêmes couples reviennent à leur statut d'avant (1 changement chacun) ; E2 -> E3 : aucun
    assert res['transitions']['fr']['E1->E2']['effectifs_exacts']['gardes_avec_statut_change'] == 1
    assert res['transitions']['fr']['E2->E3']['effectifs_exacts']['gardes_avec_statut_change'] == 0
    assert res['transitions']['fr']['E2->E3']['effectifs_exacts']['gardes_avec_nombre_d_hypotheses_change'] == 0


def test_variation_des_justes_par_texte(res):
    a = attendu()
    v = res['transitions']['fr']['E0->E1']['variation_justes_par_texte']
    assert v['textes'] == 3
    assert abs(v['valeur'] - (a['Ja'] - a['Jr']) / 3) < 1e-12
    assert abs(v['justes_par_texte_S'] - (a['Jr'] + a['Jg']) / 3) < 1e-12 and abs(v['justes_par_texte_Sprime'] - (a['Jg'] + a['Ja']) / 3) < 1e-12


@pytest.mark.parametrize('nom', ['E1->E2', 'E2->E3', 'E3->E4', 'E4->E5', 'E5->E6', 'E6->E7'])
def test_transition_sans_changement_delta_P_est_zero_exactement(res, nom):
    t = res['transitions']['fr'][nom]
    e = t['effectifs_exacts']
    assert e['retires'] == 0 and e['ajoutes'] == 0
    p = t['precision']
    assert p['delta_P']['valeur'] == 0.0 and p['part_abstention']['valeur'] == 0.0 and p['part_ajout']['valeur'] == 0.0
    assert t['somme_des_parts_moins_delta_P'] == 0.0
    assert p['P_S']['valeur'] == p['P_Sprime']['valeur'] == p['P_abst']['valeur'] == p['P_ajout']['valeur']
    # « la différence est nulle exactement (dénombrement), sans intervalle » : aucun intervalle de largeur non nulle
    for c in ('delta_P', 'part_abstention', 'part_ajout'):
        iv = p[c]['intervalle_garanti']
        assert iv is None or iv == [0.0, 0.0], (nom, c, iv)
    assert t['variation_justes_par_texte']['valeur'] == 0.0


def test_cas_negatif_une_transition_avec_changement_a_un_delta_non_nul(res):
    assert res['transitions']['fr']['E0->E1']['precision']['delta_P']['valeur'] != 0.0
    assert res['transitions']['fr']['E0->E7']['precision']['delta_P']['valeur'] != 0.0


def test_transition_sans_changement_avec_echantillon_partiel(tmp_path):
    """Même sur un échantillon partiel (poids HT non triviaux), deux états de mêmes couples donnent ΔP = 0 exactement."""
    cp, rep = [], {}
    for k, (f, v) in enumerate([('f1', 'juste'), ('f2', 'fausse'), ('f1', 'juste'), ('f2', 'fausse'), ('f1', 'juste'), ('f3', 'fausse')]):
        c = O.couple('fr', f, '3%02d' % k)
        cp.append(c)
        if k < 4:
            rep[O.cle_couple(c)] = v
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = 'juste'
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, r = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err
    for k in range(7):
        t = r['transitions']['fr']['E%d->E%d' % (k, k + 1)]['precision']
        assert t['delta_P']['valeur'] == 0.0 and t['part_abstention']['valeur'] == 0.0 and t['part_ajout']['valeur'] == 0.0


# ------------------------------------------------------------------ remplacements
def test_remplacement_meme_texte_meme_famille_a_deux_caracteres(res):
    r = res['remplacements']['fr']['E0->E1']
    # candidats mécaniques : (f1, 73) et (f3, 52) ; observé : un faux retiré (73D82) et un juste ajouté (73D83) du même texte et de la même famille à deux caractères
    assert r['retires'] == 5 and r['ajoutes'] == 3
    assert r['candidats_textes_familles'] == 2
    assert r['observes_dans_l_echantillon'] == 1
    o = r['observes'][0]
    assert o['famille_2c'] == '73' and o['texte'][-1] == 'f1'


def test_pas_de_remplacement_sans_changement(res):
    for k in range(1, 7):
        r = res['remplacements']['fr']['E%d->E%d' % (k, k + 1)]
        assert r['observes_dans_l_echantillon'] == 0 and r['candidats_textes_familles'] == 0


@pytest.mark.parametrize('retire,ajoute,observes,candidats', [
    (('73D82', 'f1', 'fausse'), ('73D83', 'f1', 'juste'), 1, 1),     # positif
    (('73D82', 'f1', 'fausse'), ('71D83', 'f1', 'juste'), 0, 0),     # négatif : même texte, famille à deux caractères différente (73 / 71)
    (('73D82', 'f1', 'fausse'), ('73D83', 'f2', 'juste'), 0, 0),     # négatif : même famille, autre texte
    (('73D82', 'f1', 'juste'), ('73D83', 'f1', 'juste'), 0, 1),      # limite : le retiré n'est pas faux (pas un remplacement, mais un candidat mécanique)
    (('73D82', 'f1', 'fausse'), ('73D83', 'f1', 'fausse'), 0, 1),    # limite : l'ajouté n'est pas juste
])
def test_remplacement_cas_positif_negatif_limites(tmp_path, retire, ajoute, observes, candidats):
    r1, r2 = retire, ajoute
    gardes = [('31A', 'f1', 'juste'), ('31B', 'f2', 'fausse')]
    retires = [r1, ('52B', 'f3', 'indecidable')]
    ajoutes = [r2, ('64B', 'f3', 'indecidable')]
    r = fabriquer(tmp_path, gardes=gardes, retires=retires, ajoutes=ajoutes)['remplacements']['fr']['E0->E1']
    assert r['observes_dans_l_echantillon'] == observes
    assert r['candidats_textes_familles'] == candidats


# ------------------------------------------------------------------ la fonction de partage
def partage_exact(Jr, Nr, Jg, Ng, Ja, Na):
    P = Fraction(Jr + Jg, Nr + Ng)
    P2 = Fraction(Jg + Ja, Ng + Na)
    Pabs = Fraction(Jg, Ng)
    Paj = Fraction(Jr + Jg + Ja, Nr + Ng + Na)
    return P, P2, Pabs, Paj, P2 - P, ((Pabs - P) + (P2 - Paj)) / 2, ((Paj - P) + (P2 - Pabs)) / 2


@pytest.mark.parametrize('graine', O.graines())
def test_partage_de_Shapley_somme_exactement_delta_P_propriete_generale(graine):
    rng = random.Random(graine)
    for _ in range(500):
        Nr, Ng, Na = rng.randint(0, 300), rng.randint(1, 5000), rng.randint(0, 300)
        Jr, Jg, Ja = rng.randint(0, Nr), rng.randint(0, Ng), rng.randint(0, Na)
        if Nr + Ng == 0 or Ng + Na == 0:
            continue
        P, P2, Pabs, Paj, dP, pa, pj = partage_exact(Jr, Nr, Jg, Ng, Ja, Na)
        d = M.derives(Jr, Nr, Jg, Ng, Ja, Na)
        for cle, v in (('P_S', P), ('P_Sprime', P2), ('P_abst', Pabs), ('P_ajout', Paj), ('delta_P', dP), ('part_abstention', pa), ('part_ajout', pj)):
            assert abs(float(d[cle]) - float(v)) < 1e-12, (cle, (Jr, Nr, Jg, Ng, Ja, Na))
        assert abs(float(d['part_abstention'] + d['part_ajout'] - d['delta_P'])) < 1e-13


def test_partage_cas_limites_seulement_des_retraits_ou_seulement_des_ajouts():
    # seulement des ajouts : tout l'effet est dû à l'ajout, la part d'abstention est nulle
    d = M.derives(0, 0, 40, 100, 9, 10)
    assert abs(float(d['part_abstention'])) < 1e-15 and abs(float(d['part_ajout'] - d['delta_P'])) < 1e-15
    # seulement des retraits : tout l'effet est dû à l'abstention
    d = M.derives(1, 10, 40, 100, 0, 0)
    assert abs(float(d['part_ajout'])) < 1e-15 and abs(float(d['part_abstention'] - d['delta_P'])) < 1e-15
    # ni l'un ni l'autre : tout est nul
    d = M.derives(0, 0, 40, 100, 0, 0)
    assert float(d['delta_P']) == 0.0 and float(d['part_abstention']) == 0.0 and float(d['part_ajout']) == 0.0


def test_partage_ensemble_vide_ne_leve_pas():
    d = M.derives(0, 0, 0, 0, 0, 0)          # aucun couple jugé : précision non définie (nan), pas d'exception
    assert M.est_fini(d['delta_P']) is False
