"""Tests des corrections décidées par l'orchestration (délégation « corrections-mesure-v2 »), d'après PROTOCOLE_C5_SUIVANTE_RAPPEL.md §§ 4, 5, 7 à 9 :

  - § 4 : C est défini sur les états E0 à E7 ; une lecture filtrée se lit sur C ∩ textes complets du rejeu filtré (E7_pref), les textes perdus par le rejeu sont listés ;
  - § 4 : C vide pour une langue, fichier absent : message « DONNÉE MANQUANTE OU INCOHÉRENTE » et code 1, sans trace d'exception ;
  - § 5 : estimation de Horvitz-Thompson d'un sous-domaine supérieure à son volume : pas une erreur (Korn-Graubard et Wilson déclarés non définis, garanti calculé) ;
  - § 5 : strate recensée (n_h = N_h, y compris N = 1) : variance nulle, acceptée ; strate échantillonnée à moins de deux couples : refus ;
  - § 9 : « couples jugés » = J + F, indécidables comptés à part.

La fabrication des campagnes minimales est celle de tests_spec/outils_spec.py (importée, non modifiée).

    python3 -B -m pytest -q -p no:cacheprovider tests/test_corrections.py
"""
import pathlib
import sys

import numpy as np
import pytest

ICI = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / 'tests_spec'))
sys.path.insert(0, str(ICI.parent / 'scripts'))
import mesurer_v2 as M  # noqa: E402
import outils_spec as O  # noqa: E402


def _campagne_fr(rep_defaut='fausse'):
    cp = [O.couple('fr', f, '3%s%d' % (f[-1], j)) for f in ('f1', 'f2', 'f3') for j in range(3)]
    rep = {O.cle_couple(c): rep_defaut for c in cp}
    return cp, rep


def _ajouter_en(cp, rep):
    for j in range(3):
        c = O.couple('en', 'e1', '1%dA' % j)
        cp.append(c)
        rep[O.cle_couple(c)] = 'fausse'


# ---------------------------------------------------------------- § 4 : C sur les états, lectures filtrées sur le rejeu filtré
def test_texte_interrompu_seulement_dans_le_rejeu_filtre_reste_dans_C_et_sort_des_lectures_filtrees(tmp_path):
    cp, rep = _campagne_fr()
    _ajouter_en(cp, rep)
    rep[O.cle_couple(cp[0])] = 'juste'
    O.fabriquer_campagne(tmp_path / 'c', cp, rep, interrompus={'E7_pref': [('fr', 'positif', 'f3')]})
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-500:]
    ec = res['ensemble_commun']
    assert ec['textes_dans_C'] == {'fr': 3, 'en': 1} and ec['textes_hors_C'] == []                       # C : états E0 à E7 seulement
    assert ec['textes_dans_C_et_rejeu_filtre'] == {'fr': 2, 'en': 1}
    assert ec['textes_de_C_perdus_par_le_rejeu_filtre'] == [{'langue': 'fr', 'type_de_texte': 'positif', 'fiche': 'f3'}]
    assert [x['fiche'] for x in ec['hors_C_par_etat']['E7_pref']] == ['f3'] and ec['hors_C_par_etat']['E7_pref'][0]['hors_de_C'] is False
    assert ec['couples_tires_hors_de_C'] == 0 and ec['couples_tires_hors_de_C_et_du_rejeu_filtre'] == 3
    assert O.dom_etat(res, 'C', 'fr', 'E7')['textes'] == 3 and O.dom_etat(res, 'C', 'fr', 'E7')['volume_couples'] == 9      # les états gardent f3
    for f in ('A-c', 'A-pref', 'A-lex', 'A-cert', 'A-renf'):
        d = res['par_perimetre']['C']['fr']['filtres_de_E7'][f]
        assert d['textes'] in (0, 2) and d['volume_couples'] <= 6, (f, d['textes'], d['volume_couples'])       # f3 n'y est plus
    ac = res['par_perimetre']['C']['fr']['filtres_de_E7']['A-c']
    assert ac['textes'] == 2 and ac['volume_couples'] == 6
    assert res['rappel_filtres_R_f']['fr']['A-c']['volume_gardes'] == 6


def test_sans_perte_du_rejeu_aucun_texte_perdu(tmp_path):
    cp, rep = _campagne_fr()
    _ajouter_en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-500:]
    ec = res['ensemble_commun']
    assert ec['textes_de_C_perdus_par_le_rejeu_filtre'] == [] and ec['textes_dans_C_et_rejeu_filtre'] == ec['textes_dans_C']


# ---------------------------------------------------------------- § 4 : C vide, fichier absent
def test_C_vide_pour_une_langue_arret_prevu_code_1(tmp_path):
    cp, rep = _campagne_fr()
    _ajouter_en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep, interrompus={'E2': [('fr', 'positif', f) for f in ('f1', 'f2', 'f3')]})
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err and 'ensemble commun C vide' in err and 'fr' in err and 'Traceback' not in err, err[-400:]
    assert res is None


def test_C_vide_pour_l_anglais_arret_prevu(tmp_path):
    cp, rep = _campagne_fr()
    _ajouter_en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep, interrompus={'E4': [('en', 'positif', 'e1')]})
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 1 and 'ensemble commun C vide pour la langue en' in err and 'Traceback' not in err, err[-400:]


def test_fichier_codage_preuves_absent_code_1_sans_trace(tmp_path):
    cp, rep = _campagne_fr()
    _ajouter_en(cp, rep)
    camp = O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    (camp / 'etats' / 'E6' / 'codage_preuves.jsonl').unlink()
    code, out, err, res = O.lancer_mesure(camp, tmp_path / 's')
    assert code == 1 and 'DONNÉE MANQUANTE OU INCOHÉRENTE' in err and 'fichier absent' in err and 'Traceback' not in err, err[-400:]


def test_sha256_fichier_absent_arret_prevu(tmp_path):
    with pytest.raises(SystemExit) as e:
        M.sha256_fichier(tmp_path / 'absent.json')
    assert str(e.value).startswith('DONNÉE MANQUANTE OU INCOHÉRENTE')


# ---------------------------------------------------------------- § 5 : HT d'un sous-domaine supérieur à son volume
def test_estimation_HT_superieure_au_volume_est_publiee_non_tronquee_et_kg_wilson_non_definis(tmp_path):
    cp = [O.couple('fr', 'f1', '31A'), O.couple('fr', 'f2', '41B'), O.couple('fr', 'f1', '41C'), O.couple('fr', 'f2', '41D')]
    rep = {O.cle_couple(cp[0]): 'juste', O.cle_couple(cp[1]): 'fausse'}      # strate de 4 couples, 2 tirés (poids 2)
    _ajouter_en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-500:]
    assert res['publiable'] is True
    d = res['ventilations']['domaines']['fr']['E7']['cellules']['famille=3']
    assert d['volume_couples'] == 1 and d['estimation']['justes'] == 2.0                    # HT non tronqué : 2 pour un volume de 1
    assert 'Horvitz-Thompson non tronqué' in d['estimation']['note']
    for m in ('intervalle_korn_graubard', 'intervalle_wilson_n_eff'):
        assert d[m]['justes_par_texte_defini'] is False and d[m]['justes_par_texte'] is None and 'non défini' in d[m]['justes_par_texte_note']
    g = d['intervalle_clopper_pearson_bonferroni']
    assert g['precision'] is not None and g['justes_par_texte'] is not None             # le garanti reste calculé
    # un domaine ordinaire reste défini
    e7 = O.dom_etat(res, 'C', 'fr', 'E7')
    assert e7['intervalle_korn_graubard']['justes_par_texte_defini'] is True and 'note' not in e7['estimation']


def test_composante_de_R_f_avec_HT_superieur_au_volume_non_definie_sans_arret():
    # une strate de 4 couples, 2 tirés (poids 2), un seul couple du domaine (volume 1) tiré et juste : q = 2 > 1
    r = M.intervalle_composante(np.array([1]), np.array([1]), np.array([2]), np.array([4]), 1, 0.05)
    assert r['J'] == 2.0 and r['intervalle'] is None and r['kg'] is None and 'non défini' in r['note']
    ir = M.intervalle_rapport_filtre(np.array([1]), np.array([1]), np.array([0]), np.array([0]), np.array([2]), np.array([4]), 1, 0)
    assert ir['R_f'] is None and ir['R_f_point'] == 1.0


# ---------------------------------------------------------------- § 5 : strate recensée
def test_variance_d_une_strate_recensee_est_nulle_meme_pour_un_seul_couple():
    n_c, N_c = np.array([1.0, 3.0]), np.array([1.0, 3.0])
    assert M._var_strates(np.array([1.0, 0.5]), np.array([1.0, 0.7]), n_c, N_c) == 0.0


def test_strate_echantillonnee_a_un_seul_couple_est_refusee():
    with pytest.raises(SystemExit) as e:
        M._var_strates(np.array([1.0]), np.array([1.0]), np.array([1.0]), np.array([5.0]))
    assert 'DONNÉE MANQUANTE OU INCOHÉRENTE' in str(e.value) and 'échantillonnée' in str(e.value)


def test_variance_strate_echantillonnee_inchangee():
    # n = 4 sur N = 10 : N^2 (1 - n/N) / n * s2, s2 = (somme z^2 - (somme z)^2 / n) / (n - 1)
    sz, szz, n, N = 1.0, 2.0, 4.0, 10.0
    attendu = N * N * (1 - n / N) / n * ((szz - sz * sz / n) / (n - 1))
    assert abs(M._var_strates(np.array([sz]), np.array([szz]), np.array([n]), np.array([N])) - attendu) < 1e-12


def test_strate_recensee_d_un_seul_couple_mesure_publiee_et_intervalle_exact(tmp_path):
    cp = [O.couple('fr', 'f1', '31A'), O.couple('fr', 'f2', '31B'), O.couple('fr', 'f1', '41C', strate='S1')]
    rep = {O.cle_couple(cp[0]): 'juste', O.cle_couple(cp[1]): 'fausse', O.cle_couple(cp[2]): 'juste'}
    _ajouter_en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-500:]
    d = O.dom_etat(res, 'C', 'fr', 'E7')
    assert d['estimation']['precision'] == pytest.approx(2 / 3)
    g = d['intervalle_clopper_pearson_bonferroni']
    assert g['strates_recensees'] >= 1 and g['precision'][0] - 1e-6 <= 2 / 3 <= g['precision'][1] + 1e-6      # intervalle arrondi à 6 décimales
    assert d['intervalle_korn_graubard']['taille_effective']['variance_HT'] == 0.0           # tout est recensé : variance nulle


# ---------------------------------------------------------------- § 9 : couples jugés = J + F
@pytest.mark.parametrize('jugees,indecidables,insuffisant', [(19, 1, True), (20, 1, False), (19, 0, True), (20, 0, False)])
def test_couples_juges_sont_J_plus_F_les_indecidables_sont_comptes_a_part(tmp_path, jugees, indecidables, insuffisant):
    cp = [O.couple('fr', 'f%d' % (i % 3), '31A%d' % i) for i in range(jugees + indecidables)]
    rep = {O.cle_couple(c): ('juste' if i % 2 else 'fausse') for i, c in enumerate(cp[:jugees])}
    rep.update({O.cle_couple(c): 'indecidable' for c in cp[jugees:]})
    _ajouter_en(cp, rep)
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err[-500:]
    c = res['ventilations']['domaines']['fr']['E7']['cellules']['famille=3']
    assert c['couples_juges'] == jugees and c['couples_indecidables'] == indecidables
    assert c['echantillon']['indecidable'] == indecidables
    assert c['effectif_insuffisant'] is insuffisant and c['commentaire_comparatif_autorise'] is (not insuffisant)
    # la famille à deux caractères suit le même seuil (20 jugés)
    assert ('famille2=31' in res['ventilations']['domaines']['fr']['E7']['cellules']) is (not insuffisant)
