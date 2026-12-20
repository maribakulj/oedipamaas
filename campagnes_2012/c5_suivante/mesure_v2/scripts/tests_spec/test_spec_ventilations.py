"""§ 9 : ventilations. Familles de notations (premier chiffre ; notations à nom et clés à part), nature de l'appui (une seule par couple, dans l'ordre
du § 9 : 1 nom propre, 2 appui lexical direct, 3 traduction, 4 relation de K, 5 postulat), cellule de moins de 20 couples jugés marquée.

Campagne fabriquée RECENSÉE (tous les couples tirés, poids 1) : les effectifs attendus se comptent directement. La lecture des preuves compactes suit
la règle documentée dans l'en-tête de mesurer_v2.py (format d'entrée) ; l'ORDRE de priorité est celui du § 9.

    python3 -B -m pytest -q -p no:cacheprovider tests_spec/test_spec_ventilations.py
"""
import collections

import pytest

import outils_spec as O

DESIGNATION = [{'j': [], 'n': ['designation'], 'sk': [], 'x': 1}]
APPUI_NON_LEXICAL_SEUL = [{'j': [], 'n': [], 'sk': [], 'x': 2}]
RELATION = [{'j': ['mot'], 'n': [], 'sk': [], 'x': 0}]
TRADUCTION = [{'j': ['mot'], 'n': [], 'sk': ['sens(a,b,c,d)'], 'x': 0}]
POSTULAT = [{'j': ['mot'], 'n': ['connaissance_non_attestee'], 'sk': [], 'x': 0}]
TRADUCTION_ET_POSTULAT = [{'j': ['mot'], 'n': ['connaissance_non_attestee'], 'sk': ['sens(a,b,c,d)'], 'x': 0}]

# (notation, preuves, s1_b2, nature attendue d'après l'ordre du § 9)
NATURES = [
    ('71A', DESIGNATION, False, 1), ('71B', APPUI_NON_LEXICAL_SEUL, False, 1), ('71C', DESIGNATION, True, 1),     # nom propre devant appui lexical
    ('72A', RELATION, True, 2), ('72B', TRADUCTION, True, 2),                                                    # appui lexical direct devant traduction
    ('73A', TRADUCTION, False, 3), ('73B', TRADUCTION_ET_POSTULAT, False, 3),                                    # traduction devant relation de K et postulat
    ('73C', POSTULAT + TRADUCTION, False, 3),
    ('74A', RELATION, False, 4), ('74B', POSTULAT + RELATION, False, 4),                                         # relation de K devant postulat (deux preuves)
    ('75A', POSTULAT, False, 5),
    ('70A', [], False, 0),                                                                                       # aucune preuve lue
]


def campagne(tmp_path):
    cp = []
    for i in range(22):
        cp.append(O.couple('fr', 'f%d' % (i % 4), '31A%d' % i))                  # famille 3 : 22 couples (famille à deux caractères « 31 » : 22)
    for i in range(19):
        cp.append(O.couple('fr', 'f%d' % (i % 4), '41B%d' % i))                  # famille 4 : 19 couples (< 20)
    for i in range(20):
        cp.append(O.couple('fr', 'f%d' % (i % 4), '51C%d' % i))                  # famille 5 : 20 couples (limite)
    cp.append(O.couple('fr', 'f0', '11H(PETER)'))                                 # notation à nom (parenthèses)
    cp.append(O.couple('fr', 'f1', '25F[LION]'))                                  # notation à nom (crochets)
    cp.append(O.couple('fr', 'f2', '61B2(+11)'))                                  # clé
    for n, pr, s1, _ in NATURES:
        cp.append(O.couple('fr', 'f3', n, preuves=pr, s1_b2=s1))
    for j in range(3):
        cp.append(O.couple('en', 'e1', '1%dA' % j))
    rep = {O.cle_couple(c): ('juste' if k % 3 else 'fausse') for k, c in enumerate(cp)}
    O.fabriquer_campagne(tmp_path / 'c', cp, rep)
    code, out, err, res = O.lancer_mesure(tmp_path / 'c', tmp_path / 's')
    assert code == 0, err
    return res


@pytest.fixture(scope='module')
def cellules(tmp_path_factory):
    res = campagne(tmp_path_factory.mktemp('vent'))
    return res['ventilations']['domaines']['fr']['E7']['cellules']


def jugees(c):
    return c['couples_juges']


def test_familles_premier_chiffre(cellules):
    assert jugees(cellules['famille=3']) == 22
    assert jugees(cellules['famille=4']) == 19
    assert jugees(cellules['famille=5']) == 20
    assert jugees(cellules['famille=7']) == sum(1 for n, *_ in NATURES if n[0] == '7')


def test_notations_a_nom_et_cles_forment_des_familles_a_part(cellules):
    assert jugees(cellules['famille=nom']) == 2           # '11H(PETER)' (parenthèses) et '25F[LION]' (crochets) : ni famille 1 ni famille 2
    assert jugees(cellules['famille=cle']) == 1           # '61B2(+11)' : ni famille 6
    assert 'famille=6' not in cellules and 'famille=2' not in cellules
    assert 'famille=1' not in cellules or jugees(cellules['famille=1']) == 0


def test_chaque_couple_dans_une_seule_famille(cellules):
    total = sum(jugees(c) for k, c in cellules.items() if k.startswith('famille=') and '|' not in k)
    attendu = 22 + 19 + 20 + 2 + 1 + len(NATURES)
    assert total == attendu


def test_famille_a_deux_caracteres_quand_l_effectif_le_permet(cellules):
    assert 'famille2=31' in cellules and jugees(cellules['famille2=31']) == 22


def test_nature_de_l_appui_une_seule_par_couple_dans_l_ordre_du_paragraphe_9(cellules):
    attendu = collections.Counter(nat for *_, nat in NATURES)
    attendu[4] += 22 + 19 + 20 + 2 + 1                     # les couples à preuve par défaut (relation de K, sans appui lexical direct)
    noms = {0: 'nature=0_sans_preuve_lue', 1: 'nature=1_nom_propre', 2: 'nature=2_appui_lexical_direct', 3: 'nature=3_traduction_ressource',
            4: 'nature=4_relation_de_K', 5: 'nature=5_postulat_ou_hypothese'}
    for nat, nom in noms.items():
        obtenu = jugees(cellules[nom]) if nom in cellules else 0
        assert obtenu == attendu[nat], (nom, obtenu, attendu[nat])
    # une seule nature par couple : la somme des cellules de nature est le nombre de couples du domaine
    assert sum(jugees(c) for k, c in cellules.items() if k.startswith('nature=') and '|' not in k) == sum(attendu.values())


def test_cellules_croisees_famille_et_nature(cellules):
    assert jugees(cellules['famille=7|nature=1_nom_propre']) == 3
    assert jugees(cellules['famille=7|nature=3_traduction_ressource']) == 3
    assert jugees(cellules['famille=3|nature=4_relation_de_K']) == 22


# ---- cellule de moins de 20 couples jugés
@pytest.mark.parametrize('cle,jug,insuffisant', [
    ('famille=4', 19, True),            # 19 : marquée
    ('famille=5', 20, False),           # limite : 20 n'est pas « moins de 20 »
    ('famille=3', 22, False),
    ('famille=nom', 2, True),           # très petite cellule
])
def test_cellule_de_moins_de_20_couples_juges_marquee(cellules, cle, jug, insuffisant):
    c = cellules[cle]
    assert c['couples_juges'] == jug
    assert c['effectif_insuffisant'] is insuffisant
    assert c['commentaire_comparatif_autorise'] is (not insuffisant)


def test_cellule_insuffisante_publiee_avec_son_intervalle(cellules):
    c = cellules['famille=4']
    assert c['effectif_insuffisant'] is True
    iv = c['intervalle_clopper_pearson_bonferroni']['precision']
    assert iv is not None and 0.0 <= iv[0] <= iv[1] <= 1.0
