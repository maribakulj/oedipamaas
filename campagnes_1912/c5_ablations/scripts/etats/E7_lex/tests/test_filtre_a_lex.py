"""Tests de l'ablation A-lex (etats/E7_lex/scripts/filtre_a_lex.py) : un petit cas construit à la main ; la couverture exacte des couples français de E7.
    python3 -m pytest -q etats/E7_lex/tests/test_filtre_a_lex.py"""
import os, sys
ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)                      # etats/E7_lex
sys.path.insert(0, os.path.join(RACINE, 'scripts'))
import filtre_a_lex as F


def appui(w, s0, cat='n', t='x', k='p'):
    return {'lt': 'fr', 'cat': cat, 'w': w, 't': t, 'k': k, 's0': s0}


# couples du classement : (clé, synset) -> (classe O3-A-R1, classe O3-A+-R1)
COUPLES = {('tombe', 'wn30:00000001-n'): ('couple_corrobore', 'couple_corrobore'),
           ('ange', 'wn30:00000002-n'): ('couple_incertain', 'couple_incertain'),            # S1 + S7 sans S2 (deux_signaux_non_independants) : non indépendant
           ('voile', 'wn30:00000003-n'): ('couple_non_soutenu', 'couple_non_soutenu'),
           ('barque', 'wn30:00000004-n'): ('couple_corrobore', 'couple_corrobore')}
CLES = {('fr', 'n', 'tombe', '100000001'): ['tombe'], ('fr', 'n', 'Tombe', '100000001'): ['tombe', 'Tombe'],
        ('fr', 'n', 'ange', '100000002'): ['ange'], ('fr', 'n', 'voile', '100000003'): ['voile'],
        ('fr', 'n', 'barque', '100000004'): ['barque'], ('fr', 'v', 'veiller', '200000009'): ['veiller'],
        ('fr', 'n', 'inconnu', '100000007'): ['inconnu']}


def cp(n, s1=False):
    return {'langue': 'fr', 'fiche': 1, 'type_de_texte': 'positif', 'notation': n, 's1_b2': s1}


def test_indicateur_a_lex_sur_un_petit_cas_construit_a_la_main():
    couples_e7 = [cp(n) for n in 'ABCDEFG'] + [{'langue': 'en', 'fiche': 1, 'type_de_texte': 'indetermine', 'notation': 'Z', 's1_b2': False}]
    codes = {(1, 'positif', 'A'): [[appui('tombe', '100000001')]],                                     # un appui corroboré
             (1, 'positif', 'B'): [[appui('tombe', '100000001'), appui('ange', '100000002')]],         # l'un des deux est incertain (S1+S7 sans S2)
             (1, 'positif', 'C'): [[appui('voile', '100000003')], [appui('barque', '100000004')]],     # la seconde preuve est corroborée : « au moins une preuve »
             (1, 'positif', 'D'): [[]],                                                                # aucun appui lexical français : ni vrai ni faux (null), vrai par vacuité
             (1, 'positif', 'E'): [[appui('veiller', '200000009', cat='v'), appui('tombe', '100000001')]],   # un verbe : hors périmètre
             (1, 'positif', 'F'): [[appui('inconnu', '100000007')]],                                   # couple absent du classement
             (1, 'positif', 'G'): [[appui('Tombe', '100000001')]]}                                     # deux clés de recherche, la seconde apparie
    L = {r['notation']: r for r in F.filtre(couples_e7, codes, CLES, COUPLES)}
    assert sorted(L) == list('ABCDEFG')                                         # les couples français seulement
    assert (L['A']['a_lex'], L['B']['a_lex'], L['C']['a_lex'], L['D']['a_lex'], L['E']['a_lex'], L['F']['a_lex'], L['G']['a_lex']) == \
        (True, False, True, None, False, False, True)
    assert L['D']['a_lex_avec_vacuite'] is True and L['D']['nombre_preuves_sans_appui_lexical_fr'] == 1
    assert L['E']['a_lex_nominaux_seuls'] is True and L['E']['preuves'][0][0]['classe'] == 'hors_perimetre_categorie'
    assert L['B']['a_lex_nominaux_seuls'] is False and L['B']['preuves'][0][1]['classe'] == 'couple_incertain'
    assert L['F']['preuves'][0][0]['classe'] == 'absent_du_classement'
    assert L['G']['preuves'][0][0]['cle'] == 'tombe'
    c = F.comptes(F.filtre(couples_e7, codes, CLES, COUPLES))
    assert c['fr|S2']['couples'] == 7 and c['fr|S2']['a_lex=true'] == 3 and c['fr|S2']['a_lex=null'] == 1


def test_synset_de_s0():
    assert F.synset_de_s0('110287213') == 'wn30:10287213-n'
    assert F.synset_de_s0('210287213') is None and F.synset_de_s0('1102') is None


def test_le_filtre_couvre_exactement_les_couples_francais_de_e7():
    e7 = os.path.join(os.path.dirname(RACINE), 'E7', 'couples.jsonl')
    f = os.path.join(RACINE, 'filtre_a_lex.jsonl')
    assert os.path.exists(f), "filtre_a_lex.jsonl absent : la chaîne n'a pas été exécutée"
    ke = [(r['fiche'], r['type_de_texte'], r['notation']) for r in F.lire_jsonl(e7) if r['langue'] == 'fr']
    kf = [(r['fiche'], r['type_de_texte'], r['notation']) for r in F.lire_jsonl(f)]
    assert len(set(ke)) == len(ke) and len(set(kf)) == len(kf) and set(ke) == set(kf) and len(ke) == len(kf)
