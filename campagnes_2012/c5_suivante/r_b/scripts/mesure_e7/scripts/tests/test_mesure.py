"""Petits cas construits à la main d'après les règles écrites (§§ 10.2 et 10.3). Écrits par l'auteur des scripts : ils ne satisfont pas
l'exigence d'auteurs distincts du § 12.1 (à faire par un autre agent)."""
import pathlib
import sys

import pytest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
import causes as A
import estimer as S
import mesurer as M


def atome(sorte='lexical', candidats=1, sans=0, atteignant=0, mots=1, plus_stricts=False, satisfait=False):
    a = {'sorte': sorte, 'candidats': candidats, 'sans_sens': sans, 'atteignant': atteignant, 'mots_candidats': mots,
         'satisfait': satisfait}
    if plus_stricts:
        a['candidats_plus_stricts_que_le_noyau'] = True
    return a


def test_lecteur_refuse_si_candidats_null_ou_plus_stricts():
    assert A.cause_atome(atome(candidats=0), 'litterale') == ('lecteur', False)
    assert A.cause_atome(atome(candidats=0, plus_stricts=True), 'litterale') == ('non_attribuee', True)
    assert A.cause_atome(atome('role', candidats=0, plus_stricts=True), 'stricte') == ('non_attribuee', True)
    assert A.cause_atome(atome('genre', candidats=None), 'stricte') == ('non_attribuee', True)


def test_lectures_de_k_et_atome_satisfait():
    a = atome(candidats=2, sans=1, mots=2)
    assert A.cause_atome(a, 'litterale')[0] == 'lexicalisation'
    assert A.cause_atome(a, 'stricte')[0] == 'connaissances'
    with pytest.raises(ValueError):
        A.cause_atome(atome(satisfait=True), 'litterale')


def test_attribuer_ordre():
    ix = {'statut': 'compilee', 'suffisante': 'q', 'raisons': '[]'}
    assert A.attribuer(None, None, 'litterale')[0] == 'hors_portee'
    assert A.attribuer(dict(ix, statut='non_prise_en_charge', suffisante='aucune'), {'statut': 'sans_requete'}, 'litterale')[0] == 'hors_portee'
    p = A.attribuer(dict(ix, statut='partielle'), {'statut': 'inconnue', 'atomes': [atome()]}, 'litterale')
    assert p[0] == 'compilation' and p[1] == {'compilation', 'connaissances'}
    assert A.attribuer(ix, {'statut': 'inconnue', 'atomes': [atome(satisfait=True)]}, 'litterale')[0] == 'noyau'
    assert A.attribuer(ix, {'statut': 'etablie_sous_hypotheses', 'atomes': []}, 'litterale')[0] == 'selection_generation'
    assert A.attribuer(ix, {'statut': 'inconnue', 'atomes': [atome(), atome(candidats=0)]}, 'litterale')[0] == 'mixte'


def test_classer_famille_parents(tmp_path):
    f = tmp_path / 'p.tsv'
    f.write_text('94I2111\t94I211\n94I211\t94I21\n94I21\t-\n', encoding='utf-8')
    par, vues = M.lire_parents(f)
    anc = M.ancetres(par, '94I2111')
    assert anc == ['94I211', '94I21'] and '94I21' in vues
    assert M.classer('94I2111', {'94I2111'}, anc) == ('exact', None)
    assert M.classer('94I2111', {'94I21'}, anc) == ('en_amont', 2)
    assert M.classer('94I2111', {'94I21111'}, anc) == ('omis', None)
    assert [M.famille(n) for n in ('31A', '25G4(IVY)', '31A23(+2)')] == ['3', 'nom', 'cle']


def test_clopper_pearson_et_moyenne():
    lo, hi = S.clopper_pearson(0, 10)
    assert lo == 0 and abs(hi - (1 - 0.025 ** 0.1)) < 1e-9
    lo, hi = S.clopper_pearson(10, 10)
    assert hi == 1 and abs(lo - 0.025 ** 0.1) < 1e-9
    w = {'a': 1.0, 'b': 3.0, 'vide': 5.0}
    kn = {'a': (1, 1), 'b': (0, 2), 'vide': (0, 0)}
    assert S.moyenne(['a', 'b', 'vide'], kn, w) == 0.25
    assert S.rapport(['a', 'b', 'vide'], kn, w) == 1 / 7
