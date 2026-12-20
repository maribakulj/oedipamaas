"""Tests de l'ablation A-pref (etats/E7_pref/scripts/filtre_a_pref.py) : un petit cas construit à la main ; la couverture exacte des couples de E7.
    python3 -m pytest -q etats/E7_pref/tests/test_filtre_a_pref.py"""
import json, os, sys, tempfile
import pytest

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)                      # etats/E7_pref
sys.path.insert(0, os.path.join(RACINE, 'scripts'))
import filtre_a_pref as F


def appui(w, s0, t='x', k='p', cat='n', lt='fr', o='e_1'):
    return {'lt': lt, 'cat': cat, 'w': w, 't': t, 'k': k, 's0': s0, 'o': o}


def code(n, *preuves):
    """preuves : listes d'appuis, DANS L'ORDRE du noyau"""
    return {'n': n, 'ps': [], 'ordre': [{'i': i + 1, 'sigma': '[s%d]' % (i + 1), 'j': list(p), 'x': 0} for i, p in enumerate(preuves)]}


RANGS = {('fr', 'n', 'tombe', '100000001'): 1, ('fr', 'n', 'tombe', '100000002'): 2,
         ('fr', 'n', 'ange', '100000003'): 1, ('fr', 'n', 'voile', '100000004'): None,
         ('fr', 'n', 'foudre', '100000005'): 1}


def couple(notation, s1=False, langue='fr', fiche=1, type_de_texte='positif'):
    return {'langue': langue, 'fiche': fiche, 'type_de_texte': type_de_texte, 'notation': notation, 's1_b2': s1}


def test_indicateur_sur_un_petit_cas_construit_a_la_main():
    # A : la première preuve (historique) emploie un sens de rang 2 ; sous la politique, le sens de rang 1 : retenu seulement sous rang_traduction_cumule
    # B : un appui sans rang : jamais compté de rang 1, même si l'autre appui l'est
    # C : aucun appui lexical : ni vrai ni faux
    # D : deux appuis de rang 1 : retenu sous les deux ; la SECONDE preuve de rang 2 n'y change rien (seule la première compte)
    # E : conclu sous historique seulement
    cs = [couple('A'), couple('B', s1=True), couple('C'), couple('D'), couple('E')]
    hist = {('fr', 1, 'positif', 'A'): code('A', [appui('tombe', '100000002')]),
            ('fr', 1, 'positif', 'B'): code('B', [appui('ange', '100000003'), appui('voile', '100000004')]),
            ('fr', 1, 'positif', 'C'): code('C', []),
            ('fr', 1, 'positif', 'D'): code('D', [appui('tombe', '100000001'), appui('ange', '100000003', k='c')], [appui('tombe', '100000002')]),
            ('fr', 1, 'positif', 'E'): code('E', [appui('foudre', '100000005')])}
    pref = {('fr', 1, 'positif', 'A'): code('A', [appui('tombe', '100000001')]),
            ('fr', 1, 'positif', 'B'): code('B', [appui('ange', '100000003'), appui('voile', '100000004')]),
            ('fr', 1, 'positif', 'C'): code('C', []),
            ('fr', 1, 'positif', 'D'): code('D', [appui('tombe', '100000001'), appui('ange', '100000003', k='c')], [appui('tombe', '100000002')])}
    L = {r['notation']: r for r in F.filtre(cs, hist, pref, RANGS)}
    assert [(r['a_pref_historique'], r['a_pref_rang']) for r in (L[n] for n in 'ABCDE')] == \
        [(False, True), (False, False), (None, None), (True, True), (True, None)]
    assert L['B']['raison_rang'] == 'appui_sans_rang' and L['B']['rang_traduction_cumule']['nombre_sans_rang'] == 1
    assert L['A']['raison_historique'] == 'un_appui_de_rang_superieur_a_1' and L['A']['meme_premiere_preuve'] is False
    assert L['B']['meme_premiere_preuve'] is True
    assert L['C']['raison_rang'] == 'sans_appui_lexical'
    assert L['D']['historique']['nombre_preuves'] == 2 and L['D']['historique']['nombre_appuis_lexicaux'] == 2
    assert L['E']['raison_rang'] == 'non_conclu_dans_ce_rejeu' and L['E']['conclu_sous_rang_traduction_cumule'] is False
    assert [r['notation'] for r in F.filtre(cs, hist, pref, RANGS)] == list('ABCDE')      # exactement les couples fournis, dans l'ordre
    c = F.comptes(F.filtre(cs, hist, pref, RANGS))
    assert c['fr|S1']['couples'] == 1 and c['fr|S2']['couples'] == 4
    assert c['fr|S2']['retenus_par_les_deux'] == 1 and c['fr|S2']['retenus_seulement_sous_rang_traduction_cumule'] == 1
    assert c['fr|S2']['retenus_seulement_sous_historique'] == 1


def test_un_rang_est_un_entier_exact_pas_un_booleen_ni_un_rang_absent_compte_comme_1():
    v, raison, _ = F.indicateur([appui('voile', '100000004')], RANGS)
    assert v is False and raison == 'appui_sans_rang'


def _e7_et_filtre():
    e7 = os.path.join(os.path.dirname(RACINE), 'E7', 'couples.jsonl')
    f = os.path.join(RACINE, 'filtre_a_pref.jsonl')
    assert os.path.exists(f), 'filtre_a_pref.jsonl absent : la chaîne n\'a pas été exécutée'
    return list(F.lire_jsonl(e7)), list(F.lire_jsonl(f))


def test_le_filtre_couvre_exactement_les_couples_de_e7():
    e7, filtre = _e7_et_filtre()
    ke = [F.cle_couple(r) for r in e7]
    kf = [F.cle_couple(r) for r in filtre]
    assert len(set(ke)) == len(ke), 'couples de E7 en double'
    assert len(set(kf)) == len(kf), 'couples du filtre en double'
    assert set(ke) == set(kf) and len(ke) == len(kf) == 75945
    for r in filtre:
        assert r['a_pref_historique'] in (True, False, None) and r['a_pref_rang'] in (True, False, None)
