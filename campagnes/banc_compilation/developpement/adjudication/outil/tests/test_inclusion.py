"""Tests du comparateur d'inclusion branché à l'adjudication (`comparateur_inclusion.py`, `preparer_adjudication.py`). Les attendus viennent de la sémantique des
requêtes (GUIDE_ANNOTATION.md § 7.1 et § 7.2 ; GUIDE_ADJUDICATION.md § 2, point 3 ; NOYAU.md § 3) : une conjonction est commutative, une variable se renomme, une
variable de plus peut tomber sur le même référent (« aucune distinction implicite »), un atome de plus restreint, un `ou` de plus élargit. Aucun attendu n'est une sortie
de l'outil. Aucune fiche d'annotateur n'est lue : les fiches sont fabriquées.

    python3 -m pytest -q tests/
"""
import sys, pathlib

import pytest

ICI = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent))
sys.dont_write_bytecode = True
import preparer_adjudication as P          # noqa: E402

P.initialiser()
CI = P.CI
EQ, DIFF, JUGER = 'equivalente_par_inclusion', 'differente', 'a_juger'
REP = 'representable_equivalente'


def juger(qx, qy, cx=REP, cy=REP):
    return CI.juger_paire(cx, qx, cy, qy)


# ------------------------------------------------------------------------------------------------------------------------ des paires équivalentes écrites autrement

@pytest.mark.parametrize('qx,qy', [
    # l'ordre des conjoints
    ('et([type(v(x), monk), type(v(y), nun)])', 'et([type(v(y), nun), type(v(x), monk)])'),
    # le renommage des variables
    ('et([type(v(x), monk), type(v(y), nun)])', 'et([type(v(e1), monk), type(v(e2), nun)])'),
    # les deux ensemble, avec un événement, des rôles et une relation
    ('et([evenement(v(e), give), role(v(e), agent, v(x)), role(v(e), patient, v(y)), type(v(x), breast), type(v(y), milk), relation(v(x), of, v(y))])',
     'et([relation(v(a), of, v(b)), type(v(b), milk), type(v(a), breast), role(v(ev), patient, v(b)), role(v(ev), agent, v(a)), evenement(v(ev), give)])'),
    # l'ordre des branches d'un `ou`
    ('ou([type(v(x), monk), type(v(x), nun)])', 'ou([type(v(z), nun), type(v(z), monk)])'),
    # un `et` imbriqué ou aplati
    ('et([nom(v(x), [\'BONIFACE\']), et([type(v(x), martyr), type(v(x), archbishop)])])', 'et([nom(v(a), [\'BONIFACE\']), type(v(a), archbishop), type(v(a), martyr)])'),
    # une liste de noms est une disjonction : l'ordre des clés, ou l'écriture par un `ou`
    ('nom(v(x), [\'A\', \'B\'])', 'nom(v(y), [\'B\', \'A\'])'),
    ('nom(v(x), [\'A\', \'B\'])', 'ou([nom(v(y), [\'B\']), nom(v(y), [\'A\'])])'),
    # aucune distinction implicite : une seconde variable de même type peut tomber sur le même référent
    ('et([type(v(x), monk), type(v(y), monk)])', 'type(v(z), monk)'),
    # un conjoint répété
    ('et([type(v(x), monk), type(v(x), monk)])', 'type(v(x), monk)'),
    # une liste de noms à un seul nom, entre apostrophes avec un caractère échappé
    ('relation(v(x), \'\\\'s\', v(y))', 'relation(v(a), \'\\\'s\', v(b))'),
])
def test_paires_equivalentes_ecrites_autrement(qx, qy):
    """GUIDE_ADJUDICATION § 2, point 3 : inclusion mutuelle démontrée -> équivalente par inclusion."""
    r = juger(qx, qy)
    assert r['statut'] == EQ, r.get('raison')
    assert r['inclusion_X_dans_Y'] == 'oui' and r['inclusion_Y_dans_X'] == 'oui'
    assert 'traduction_X' in r and 'traduction_Y' in r            # la preuve garde les deux traductions


# ------------------------------------------------------------------------------------------------------------------------ une inclusion stricte

@pytest.mark.parametrize('qx,qy,sens', [
    ('et([type(v(x), lion), propriete(v(x), aile)])', 'type(v(x), lion)', 'X_strictement_dans_Y'),                    # un atome de plus restreint
    ('type(v(x), lion)', 'et([type(v(x), lion), propriete(v(x), aile)])', 'Y_strictement_dans_X'),
    ('type(v(x), monk)', 'ou([type(v(x), monk), type(v(x), nun)])', 'X_strictement_dans_Y'),                         # un `ou` de plus élargit
    ('et([type(v(x), monk), type(v(y), monk), distincts(v(x), v(y))])', 'type(v(z), monk)', 'X_strictement_dans_Y'),  # deux moines distincts impliquent un moine
    ('nom(v(x), [\'A\'])', 'nom(v(x), [\'A\', \'B\'])', 'X_strictement_dans_Y'),                                          # un nom parmi deux
    ('et([type(v(x), monk), nombre(v(x), 3)])', 'type(v(x), monk)', 'X_strictement_dans_Y'),
])
def test_inclusion_stricte(qx, qy, sens):
    """GUIDE_ADJUDICATION § 2, point 3 : non-inclusion démontrée dans un sens -> différente, avec le sens de l'inclusion."""
    r = juger(qx, qy)
    assert r['statut'] == DIFF and r['sens'] == sens, (r['statut'], r.get('sens'), r.get('raison'))
    assert 'non' in (r['inclusion_X_dans_Y'], r['inclusion_Y_dans_X']) and 'oui' in (r['inclusion_X_dans_Y'], r['inclusion_Y_dans_X'])


@pytest.mark.parametrize('qx,qy', [
    ('et([type(v(x), monk), type(v(y), nun)])', 'et([type(v(x), monk), type(v(y), friar)])'),                              # deux mots différents (lexique vide)
    ('et([evenement(v(e), give), role(v(e), agent, v(x)), role(v(e), patient, v(y)), type(v(x), monk), type(v(y), nun)])',
     'et([evenement(v(e), give), role(v(e), patient, v(x)), role(v(e), agent, v(y)), type(v(x), monk), type(v(y), nun)])'),   # rôles échangés entre le moine et la moniale
    ('et([type(v(x), monk), nombre(v(x), 3)])', 'et([type(v(x), monk), nombre(v(x), 4)])'),
    ('evenement(v(e), run)', 'type(v(e), run)'),                                                                        # `evenement` et `type` sont deux prédicats : jamais l'un pour l'autre
    ('type(v(x), monk)', 'propriete(v(x), monk)'),
])
def test_differentes_dans_les_deux_sens(qx, qy):
    r = juger(qx, qy)
    assert r['statut'] == DIFF and r['sens'] == 'incomparables', (r['statut'], r.get('sens'))


def test_difference_lexicale_ou_structurelle():
    """Information : deux mots différents ne se lient que par un lexique (K vide : la non-inclusion vaut relativement à lui) ; un atome de plus subsiste pour tout lexique."""
    assert juger('type(v(x), monk)', 'type(v(x), friar)')['difference'] == 'lexicale_seule'
    assert juger('et([type(v(x), monk), propriete(v(x), old)])', 'type(v(x), friar)')['difference'] == 'structurelle'
    assert juger('type(v(x), monk)', 'et([type(v(x), monk), propriete(v(x), old)])')['difference'] == 'structurelle'


# ------------------------------------------------------------------------------------------------------------------------ une paire non éligible

@pytest.mark.parametrize('cx,cy', [(REP, 'representable_seulement_plus_forte'), ('non_representable', REP), ('representable_seulement_plus_forte', 'non_representable')])
def test_paire_non_eligible_par_la_classe(cx, cy):
    """GUIDE_ANNOTATION § 7.2 : seule une lecture `representable_equivalente` a un `q_ref` qui dit exactement Φ ; pour les autres classes, l'inclusion des `q_ref` ne dit
    rien de Φ. La paire reste à juger, même si les deux `q_ref` sont identiques ; le comparateur n'est pas appelé."""
    q = 'et([type(v(x), monk), type(v(y), nun)])'
    r = juger(q, q, cx, cy)
    assert r['statut'] == JUGER and r['code'] == 'classe'
    assert 'inclusion_X_dans_Y' not in r and 'traduction_X' not in r
    assert cx in r['raison'] and cy in r['raison']


def test_paire_non_eligible_sans_q_ref():
    r = juger(None, 'type(v(x), monk)')
    assert r['statut'] == JUGER and r['code'] == 'q_ref_absent'


# ------------------------------------------------------------------------------------------------------------------------ une traduction impossible

@pytest.mark.parametrize('q,code', [
    ("ou([type(v(x), peinture), genre('représentation_surréaliste')])", 'genre'),        # un prédicat de l'œuvre, sans variable : pas d'équivalent exact (RF7)
    ("et([type(v(x), 'AQUILIUS M'.'), type(v(y), a)])", 'syntaxe'),                      # Prolog illisible (apostrophe non échappée)
    ('et([evenement(v(e), run), propriete(v(e), fast)])', 'sorte'),                       # NOYAU § 3 : la sorte d'une variable est unique
    ('et([evenement(v(e), run), role(v(e), agent, v(x)), relation(v(e), cause, v(x))])', 'sorte'),
    ('et([evenement(v(e), run), role(v(e), theme, v(f)), evenement(v(f), jump)])', 'sorte'),
    ('et([evenement(v(e), run), role(v(e), agent, v(x)), meme(v(e), v(x))])', 'sorte'),
    ('et([evenement(v(e), run), role(v(e), agent, v(x)), nombre(v(e), 2)])', 'sorte'),
    ('et([type(v(x), monk), distincts(v(x), v(x))])', 'distincts_x_x'),
    ('ou([et([type(v(x), monk), type(v(y), nun)]), et([type(v(x), monk), distincts(v(x), v(y))])])', 'contrainte_non_liee'),   # § 7.1 : une contrainte ne lie aucune variable
    ('et([evenement(v(e), run), role(v(e), porteur, v(x))])', 'role'),                    # `porteur` n'est pas dans la liste fermée de § 7.1
    ('et([])', 'forme'),
    ('ou([type(v(x), monk)])', 'forme'),                                                  # un `ou` a au moins deux branches
    ('nom(v(x), [])', 'nom'),
    ('type(v(x), \'wn30:lion\')', 'terme'),                                               # un préfixe de concept hors de { lex:, oc: }
    ('negation(type(v(x), monk))', 'forme'),                                              # pas de négation dans le langage
])
def test_traduction_impossible_la_paire_reste_a_juger(q, code):
    """Un élément sans équivalent exact : la traduction est refusée, la paire reste « à juger » avec la raison (aucun repli)."""
    ok = 'type(v(x), monk)'
    for r in (juger(q, ok), juger(ok, q)):
        assert r['statut'] == JUGER and r['code'] == 'traduction:' + code, (r['statut'], r['code'])
        assert 'traduction impossible' in r['raison'] and r['raison'].strip()
        assert 'inclusion_X_dans_Y' not in r


def test_traduction_impossible_des_deux_cotes_dit_les_deux_raisons():
    r = juger("genre('a')", 'et([])')
    assert r['statut'] == JUGER and r['code'] == 'traduction:genre+forme'
    assert 'X : ' in r['raison'] and 'Y : ' in r['raison']


def test_un_q_ref_trop_grand_depasse_le_budget():
    """Le budget est fixé par la taille de la requête (déterministe) : au-delà, la paire reste à juger avec la raison."""
    gros = 'et([' + ', '.join('type(v(x%d), t%d)' % (i, i) for i in range(CI.MAX_ATOMES + 1)) + '])'
    r = juger(gros, 'type(v(x), monk)')
    assert r['statut'] == JUGER and r['code'] == 'traduction:budget'
    beaucoup = 'et([' + ', '.join('ou([type(v(x%d), a), type(v(x%d), b)])' % (i, i) for i in range(7)) + '])'     # 2^7 = 128 sélections
    r = juger(beaucoup, 'type(v(x), monk)')
    assert r['statut'] == JUGER and r['code'] == 'traduction:budget'


def test_sorties_mixtes_refusees_par_defaut():
    assert CI.SORTES_MIXTES_ADMISES is False


# ------------------------------------------------------------------------------------------------------------------------ la traduction elle-même

def test_traduction_d_une_requete():
    """La traduction décrite en tête de `comparateur_inclusion.py` (docs/NOTATION_REFERENCE.md § 2 et § 3 : un événement est un atome `type` de sorte `processus`)."""
    F, sortes = CI.traduire("et([nom(v(x), ['A', 'B']), type(v(x), monk), evenement(v(e), run), role(v(e), agent, v(x)), relation(v(x), of, v(y)), "
                            "type(v(y), 'oc:foo'), propriete(v(y), old), nombre(v(y), 3), distincts(v(x), v(y))])")
    assert sortes == {'x': 'entite', 'y': 'entite', 'e': 'processus'}
    t = CI.lisible(F)
    for att in ('ou(nom(?x)=A, nom(?x)=B)', 'type(?x):lex:monk', 'type(?e):evt:lex:run', 'role(?e,?x)=agent', 'relation(?x,?y):lex:of', 'type(?y):oc:foo', 'propriete(?y):lex:old',
                'nombre(?y)=3', 'distinct(?x,?y)'):
        assert att in t, (att, t)


def test_prefixe_lex_implicite_ou_explicite():
    F1, _ = CI.traduire('type(v(x), monk)')
    F2, _ = CI.traduire("type(v(x), 'lex:monk')")
    assert F1 == F2


def test_le_resultat_ne_depend_pas_de_la_sorte_choisie_pour_un_evenement():
    """La sorte d'un événement (processus, état, changement) n'est pas dite par `evenement` : le verdict n'en dépend pas."""
    paires = [('et([evenement(v(e), give), role(v(e), agent, v(x))])', 'et([role(v(f), agent, v(y)), evenement(v(f), give)])'),
              ('et([evenement(v(e), give), role(v(e), agent, v(x))])', 'evenement(v(f), give)')]
    avant = CI.SORTE_EVENEMENT
    try:
        res = []
        for sorte in ('processus', 'etat', 'changement'):
            CI.SORTE_EVENEMENT = sorte
            CI._CACHE.clear()
            res.append([(juger(a, b)['statut'], juger(a, b).get('sens')) for a, b in paires])
    finally:
        CI.SORTE_EVENEMENT = avant
        CI._CACHE.clear()
    assert res[0] == res[1] == res[2] == [(EQ, None), (DIFF, 'X_strictement_dans_Y')]


def test_le_comparateur_est_l_interpreteur_de_reference_et_non_le_moteur():
    """GUIDE_ADJUDICATION § 1 : l'arbitre ne dépend d'aucune sortie du moteur. Le comparateur est `semantique_reference/inclusion.py` ; rien de `oedipamaas/` n'est importé."""
    assert pathlib.Path(CI.SR.inclusion.__file__).resolve() == (CI.RACINE_INTERPRETE / 'semantique_reference' / 'inclusion.py').resolve()
    assert not any(m == 'oedipamaas' or m.startswith('oedipamaas.') for m in sys.modules)
    code = pathlib.Path(CI.__file__).read_text(encoding='utf-8')
    assert 'import oedipamaas' not in code and 'from oedipamaas' not in code and 'swipl' not in code.lower() and 'subprocess.run([\'swipl' not in code


def test_deterministe():
    q1, q2 = 'et([type(v(x), monk), type(v(y), nun), distincts(v(x), v(y))])', 'et([type(v(a), nun), type(v(b), monk)])'
    a = juger(q1, q2)
    CI._CACHE.clear()
    assert a == juger(q1, q2)


# ------------------------------------------------------------------------------------------------------------------------ au niveau de l'unité

def cons(id_, fonctions, etendue, **kw):
    return {'id': id_, 'fonctions': list(fonctions), 'etendue': etendue, **kw}


def ref(id_, nom=None, marque='difference', type_=None, sorte='individu'):
    e = {'id': id_, 'nature': 'referent', 'marque': marque, 'sorte': sorte}
    if nom is not None:
        e['nom'] = nom
    if type_ is not None:
        e['type'] = type_
    return e


def lec(id_, elements, q_ref, classe=REP):
    return {'id': id_, 'paraphrase': 'une lecture', 'phi': {'forme': 'schema_controle', 'elements': elements}, 'elements_facultatifs': [],
            'representabilite': {'classe': classe, 'q_ref': q_ref}}


def fiche(annotateur, lectures, ambiguite='aucune', constructions=None):
    return {'version_schema': 'fiche-banc-definitions/2.1', 'version_guide': '2.1', 'unite': {'id': 'aaaa0001', 'notation': '11H(TEST)1', 'langue': 'en'},
            'annotateur': annotateur, 'constructions': constructions or [cons('c1', ['coordination_entites'], 'Alpha and Beta')], 'contexte_ancetres': [], 'lectures': lectures,
            'lectures_ecartees': [], 'ambiguite': ambiguite, 'confiance': 'haute', 'commentaire': ''}


def cf(vx, vy):
    return {'X': {'verdict': vx, 'constructions': []}, 'Y': {'verdict': vy, 'constructions': []}}


def el_type(id_, porte_sur, type_, marque='difference'):
    return {'id': id_, 'nature': 'type', 'marque': marque, 'porte_sur': porte_sur, 'type': type_}


def deux_ecritures(sorte_b='individu'):
    """Deux écritures d'une même lecture : un type conjoint écrit en deux éléments `type`, ou en un type `conjonction` ; autres identifiants. Φ non identiques (formes
    différentes), mais isomorphes, mêmes sortes (sauf `sorte_b`) ; `q_ref` équivalents."""
    a = lec('l1', [ref('e1', type_='lex:animal'), el_type('e2', 'e1', 'lex:lion')], 'et([type(v(x), animal), type(v(y), lion), meme(v(x), v(y))])')
    a['representabilite']['q_ref'] = 'et([type(v(x), animal), type(v(x), lion)])'
    b = lec('l1', [ref('e7', type_={'conjonction': ['lex:animal', 'lex:lion']}, sorte=sorte_b)], 'et([type(v(m), lion), type(v(m), animal)])')
    return a, b


def deux_ecritures_referent_en_plus():
    """Même sens (une variable de plus peut tomber sur le même référent), mais Φ à trois référents contre deux : les Φ ne sont pas isomorphes."""
    a = lec('l1', [ref('e1', type_='lex:monk'), ref('e2', type_='lex:nun')], 'et([type(v(x), monk), type(v(y), nun)])')
    b = lec('l1', [ref('e5', type_='lex:nun'), ref('e7', type_='lex:monk'), ref('e9', type_='lex:monk')], 'et([type(v(m), monk), type(v(n), nun), type(v(o), monk)])')
    return a, b


def test_unite_dont_les_lectures_sont_equivalentes_par_inclusion_sort_de_l_adjudication():
    a, b = deux_ecritures()
    fa, fb = fiche('E', [a]), fiche('F', [b])
    assert P.V2.forme_normale_v2(a) != P.V2.forme_normale_v2(b)            # Φ non identiques : avant le comparateur, la paire était « à juger »
    r = P.comparer_unite(fa, fb, 'X', 'Y')
    assert r['avant_inclusion']['motifs'] == ['lectures']
    assert r['motifs'] == [] and r['lectures']['desaccord'] is False
    assert r['lectures']['equivalentes'] == [] and r['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]
    assert r['lectures']['a_juger'] == [] and r['lectures']['sans_candidate'] == []
    (p,) = r['lectures']['paires_evaluees']
    assert p['statut'] == EQ and p['traduction_X'] and p['traduction_Y'] and p['q_ref_X'] and p['q_ref_Y']
    st = P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])
    assert st['a_adjuger'] is False and st['a_adjuger_avant_inclusion'] is True and st['sortie_par_inclusion'] is True


def test_l_orientation_x_y_ne_change_pas_le_verdict():
    a, b = deux_ecritures()
    r1 = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    r2 = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'Y', 'X')            # les noms sont échangés : la fiche de a est Y, celle de b est X
    assert r1['motifs'] == r2['motifs'] == []
    assert r2['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]
    p1, p2 = r1['lectures']['paires_evaluees'][0], r2['lectures']['paires_evaluees'][0]
    assert p1['q_ref_X'] == a['representabilite']['q_ref'] and p1['q_ref_Y'] == b['representabilite']['q_ref']
    assert p2['q_ref_X'] == b['representabilite']['q_ref'] and p2['q_ref_Y'] == a['representabilite']['q_ref']    # X est la fiche nommée X


def test_phi_qui_ne_differe_que_par_la_sorte_est_signale():
    """Information : la sorte d'un référent n'est pas dans les `q_ref` ; le comparateur ne la voit pas."""
    a = lec('l1', [ref('e1', type_='lex:monk', sorte='individu')], 'type(v(x), monk)')
    b = lec('l1', [ref('e1', type_='lex:monk', sorte='concept')], 'type(v(y), monk)')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['lectures']['paires_evaluees'][0]['phi_identique_hors_sorte'] is True
    c = lec('l1', [ref('e1', type_='lex:monk'), ref('e2', type_='lex:nun')], 'et([type(v(y), monk), type(v(z), nun)])')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [c]), 'X', 'Y')
    assert r['lectures']['paires_evaluees'][0]['phi_identique_hors_sorte'] is False


# ------------------------------------------------------------------------------------------------------------------------ le motif « sorte » (décision de l'orchestrateur)

def test_sorte_differente_retient_l_unite():
    """Deux lectures équivalentes par inclusion dont les référents correspondants ont des sortes différentes (individu / concept) : motif « sorte » ; l'unité reste à adjuger."""
    a = lec('l1', [ref('e1', type_='lex:monk', sorte='individu')], 'type(v(x), monk)')
    b = lec('l1', [ref('e1', type_='lex:monk', sorte='concept')], 'type(v(y), monk)')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['motifs'] == ['sorte'] and r['avant_inclusion']['motifs'] == ['lectures']
    assert r['lectures']['desaccord'] is False and r['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]
    (d,) = r['lectures']['sortes_referents']
    assert d['correspondance'] == 'etablie' and d['differe'] is True
    (rf,) = d['referents']
    assert (rf['X']['sorte'], rf['Y']['sorte'], rf['differe']) == ('individu', 'concept', True)
    st = P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])
    assert st['a_adjuger'] is True and st['sortie_par_inclusion'] is False


def test_etat_contre_processus_est_une_sorte_differente():
    a = lec('l1', [ref('e1', type_='lex:attack', sorte='etat')], 'type(v(x), attack)')
    b = lec('l1', [ref('e1', type_='lex:attack', sorte='processus')], 'type(v(x), attack)')
    assert P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')['motifs'] == ['sorte']


def test_sorte_dans_les_deux_orientations_et_avec_deux_referents_echanges():
    """La correspondance suit la structure, non les identifiants : deux référents de sortes échangées mais de rôles différents diffèrent ; la correspondance associe le moine au moine."""
    a = lec('l1', [ref('e1', type_='lex:monk', sorte='individu'), ref('e2', type_='lex:nun', sorte='concept')], 'et([type(v(x), monk), type(v(y), nun)])')
    b = lec('l1', [ref('e2', type_='lex:nun', sorte='individu'), ref('e1', type_='lex:monk', sorte='concept')], 'et([type(v(y), nun), type(v(x), monk)])')
    for na, nb in (('X', 'Y'), ('Y', 'X')):
        r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), na, nb)
        assert r['motifs'] == ['sorte']
        (d,) = r['lectures']['sortes_referents']
        assert {(x['X']['label'], x['X']['sorte'], x['Y']['sorte']) for x in d['referents']} == (
            {('monk', 'individu', 'concept'), ('nun', 'concept', 'individu')} if na == 'X' else {('monk', 'concept', 'individu'), ('nun', 'individu', 'concept')})


def test_memes_sortes_et_phi_isomorphes_aucun_motif_sorte():
    a, b = deux_ecritures()
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert P.V2.forme_normale_v2(a) != P.V2.forme_normale_v2(b)
    assert r['motifs'] == [] and r['lectures']['sortes_referents'][0]['differe'] is False
    a, b = deux_ecritures(sorte_b='concept')
    assert P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')['motifs'] == ['sorte']


def test_correspondance_non_etablie_garde_le_motif_sorte_avec_la_mention():
    """Si la correspondance des référents n'est pas sûre (Φ non isomorphes), l'unité garde le motif « sorte » : pas de repli silencieux, la mention est dans le relevé."""
    import re
    a, b = deux_ecritures_referent_en_plus()
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]            # le comparateur apparie bien les deux lectures
    assert r['motifs'] == ['sorte']
    (d,) = r['lectures']['sortes_referents']
    assert d['correspondance'] == 'non_etablie' and d['differe'] is True
    rec = {'id': 'aaaa0001', 'notation': '11H(TEST)1', 'langue': 'en', **r, 'conformite': cf('conforme', 'conforme'), **P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])}
    texte = P.rendre_releve_phase2(rec)
    assert 'correspondance des référents non établie' in texte


def test_releve_phase2_montre_la_sorte_de_chaque_referent_apparie_sans_lettre_d_annotateur():
    import re
    a = lec('l1', [ref('e1', type_='lex:monk', sorte='individu')], 'type(v(x), monk)')
    b = lec('l1', [ref('e1', type_='lex:monk', sorte='concept')], 'type(v(y), monk)')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    rec = {'id': 'aaaa0001', 'notation': '11H(TEST)1', 'langue': 'en', **r, 'conformite': cf('conforme', 'conforme'), **P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])}
    texte = P.rendre_releve_phase2(rec)
    assert 'X e1 « monk » : individu ; Y e1 « monk » : concept (différent)' in texte
    assert not re.search(r'(?<![A-Za-z0-9_\-])[E-WZ](?![A-Za-z0-9_\-])', re.sub(r'«[^»]*»', '', texte))


# ------------------------------------------------------------------------------------------------------------------------ le motif « écart q_ref/Φ » (décision de l'orchestrateur)

def test_q_ref_qui_ne_dit_pas_phi_retient_l_unite():
    """Un `oui` d'inclusion ne vaut que si le `q_ref` dit Φ. Les deux `q_ref` sont équivalents (`type animal`), mais Φ dit aussi `lion` : ils ne disent pas Φ. Les Φ sont isomorphes
    (même sortes) : seul le motif « ecart_q_ref » est levé."""
    a, b = deux_ecritures()
    a['representabilite']['q_ref'] = 'type(v(x), animal)'
    b['representabilite']['q_ref'] = 'type(v(y), animal)'
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]
    assert r['motifs'] == ['ecart_q_ref'] and r['lectures']['desaccord'] is False
    (d,) = r['lectures']['ecarts_q_ref_phi']
    assert d['ecart_X']['phi_sans_q_ref'] == ['type:lion'] == d['ecart_Y']['phi_sans_q_ref'] and d['ecart_X']['q_ref_sans_phi'] == []
    st = P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])
    assert st['a_adjuger'] and not st['sortie_par_inclusion']


def test_concept_declare_ecrit_comme_lemme_dans_le_q_ref():
    """Le cas d'un concept déclaré `oc:apostle` dans Φ et écrit `apostle` dans le `q_ref` : écart de vocabulaire ; les Φ ne sont pas isomorphes (un type diffère) : la correspondance
    des référents n'est pas établie, le motif « sorte » est levé aussi."""
    a = lec('l1', [ref('e1', type_='lex:martyr'), el_type('e2', 'e1', 'lex:apostle')], 'et([type(v(x), martyr), type(v(x), apostle)])')
    b = lec('l1', [ref('e1', type_='lex:martyr'), el_type('e2', 'e1', 'oc:apostle')], 'et([type(v(y), martyr), type(v(y), apostle)])')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]
    assert r['motifs'] == ['sorte', 'ecart_q_ref']
    assert r['lectures']['ecarts_q_ref_phi'][0]['ecart_Y']['phi_sans_q_ref'] == ['type:oc:apostle']
    assert r['lectures']['sortes_referents'][0]['correspondance'] == 'non_etablie'


def test_q_ref_qui_ne_dit_pas_tous_les_noms_de_phi_retient_l_unite():
    a = lec('l1', [ref('e1', nom=['A', 'B'])], "nom(v(x), ['A', 'B'])")
    b = lec('l1', [ref('e1', nom=['A', 'B'], sorte='individu'), el_type('e2', 'e1', 'lex:saint')], "nom(v(y), ['B', 'A'])")
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert 'ecart_q_ref' in r['motifs']
    assert r['lectures']['ecarts_q_ref_phi'][0]['ecart_Y']['phi_sans_q_ref'] == ['type:saint']


def test_q_ref_conforme_a_phi_pas_de_motif_ecart():
    a, b = deux_ecritures()
    assert P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')['lectures']['desaccord_ecart_q_ref'] is False


def test_l_ecart_ne_compte_que_pour_les_paires_appariees_par_inclusion():
    """Deux lectures de Φ identique n'ont pas besoin du `q_ref` : aucun motif d'écart, aucune entrée."""
    a = lec('l1', [ref('e1', type_='lex:monk')], 'type(v(x), nun)')           # un q_ref faux, sans effet : Φ est identique
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [a]), 'X', 'Y')
    assert r['motifs'] == [] and r['lectures']['ecarts_q_ref_phi'] == [] and r['lectures']['sortes_referents'] == []


def test_les_deux_motifs_ensemble_et_avec_les_autres():
    a = lec('l1', [ref('e1', type_='lex:martyr', sorte='individu'), el_type('e2', 'e1', 'lex:apostle')], 'et([type(v(x), martyr), type(v(x), apostle)])')
    b = lec('l1', [ref('e1', type_='lex:martyr', sorte='concept'), el_type('e2', 'e1', 'oc:apostle')], 'et([type(v(y), martyr), type(v(y), apostle)])')
    r = P.comparer_unite(fiche('E', [a], ambiguite='aucune'), fiche('F', [b], ambiguite='intrinseque'), 'X', 'Y')
    assert r['motifs'] == ['ambiguite', 'sorte', 'ecart_q_ref']


def test_inclusion_stricte_garde_le_desaccord():
    a = lec('l1', [ref('e1', type_='lex:lion')], 'type(v(x), lion)')
    b = lec('l1', [ref('e1', type_='lex:lion'), ref('e2', nom=['A'])], 'et([type(v(x), lion), propriete(v(x), aile)])')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['motifs'] == ['lectures'] and r['lectures']['desaccord'] is True
    (p,) = r['lectures']['a_juger']
    assert p['comparateur']['statut'] == DIFF and p['comparateur']['sens'] == 'Y_strictement_dans_X'
    assert r['lectures']['equivalentes_par_inclusion'] == []
    st = P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])
    assert st['a_adjuger'] and not st['sortie_par_inclusion']


def test_classe_differente_garde_la_paire_a_juger():
    a, b = deux_ecritures()
    b['representabilite']['classe'] = 'representable_seulement_plus_forte'
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['motifs'] == ['lectures']
    (p,) = r['lectures']['a_juger']
    assert p['comparateur']['statut'] == JUGER and p['comparateur']['code'] == 'classe' and p['representabilite_differe'] is True
    assert r['representabilite'] == []                      # la représentabilité ne se compare que sur des lectures correspondantes


def test_traduction_impossible_garde_la_paire_a_juger_dans_l_unite():
    a, b = deux_ecritures()
    b['representabilite']['q_ref'] = "ou([type(v(x), monk), genre('g')])"
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['motifs'] == ['lectures']
    assert r['lectures']['a_juger'][0]['comparateur']['code'] == 'traduction:genre'


def test_les_autres_motifs_ne_changent_pas():
    """Constructions, ambiguïté, conformité et marquage ne changent pas : une unité ne sort que si tous ses motifs tombent."""
    a, b = deux_ecritures()
    # ambiguïté
    r = P.comparer_unite(fiche('E', [a], ambiguite='aucune'), fiche('F', [b], ambiguite='intrinseque'), 'X', 'Y')
    assert r['motifs'] == ['ambiguite']
    st = P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])
    assert st['a_adjuger'] and not st['sortie_par_inclusion']
    # constructions
    cb = [cons('c1', ['coordination_entites'], 'Alpha and Beta'), cons('c2', ['relation_personnages'], 'of Gamma')]
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b], constructions=cb), 'X', 'Y')
    assert r['motifs'] == ['constructions']
    # conformité : une fiche non conforme retient l'unité, même sans désaccord
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    st = P.statut_unite(r['motifs'], cf('conforme', 'non_conforme'), r['avant_inclusion']['motifs'])
    assert st['a_adjuger'] is True and st['sortie_par_inclusion'] is False and st['motif_conformite_seul'] is True


def test_le_marquage_se_compare_sur_les_lectures_de_phi_identique_seulement():
    """§ 2, point 5 : « le marquage d'un élément correspondant ». Deux lectures de Φ identique : comparé, comme avant. Deux lectures équivalentes par inclusion mais de Φ
    différent : aucun élément correspondant, le marquage n'est pas comparé."""
    a = lec('l1', [ref('e1', type_='lex:monk', marque='difference')], 'type(v(x), monk)')
    b = lec('l1', [ref('e1', type_='lex:monk', marque='non_distinctif')], 'type(v(x), monk)')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b]), 'X', 'Y')
    assert r['motifs'] == ['marquage']
    a2, c = deux_ecritures()
    c['phi']['elements'][0]['marque'] = 'non_distinctif'
    r = P.comparer_unite(fiche('E', [a2]), fiche('F', [c]), 'X', 'Y')
    assert r['motifs'] == [] and r['lectures']['equivalentes_par_inclusion']


def test_deux_lectures_dont_une_seule_est_equivalente():
    """Une lecture de plus dans une fiche reste sans candidate (comme pour Φ identique) : le désaccord de lecture reste, avec la lecture sans candidate."""
    a, b = deux_ecritures()
    c = lec('l2', [ref('e1', type_='lex:abbot')], 'type(v(x), abbot)')
    r = P.comparer_unite(fiche('E', [a]), fiche('F', [b, c], ambiguite='intrinseque'), 'X', 'Y')
    assert 'lectures' in r['motifs']
    assert r['lectures']['equivalentes_par_inclusion'] == [{'X': 'l1', 'Y': 'l1'}]
    assert [(s['fiche'], s['lecture']['id']) for s in r['lectures']['sans_candidate']] == [('Y', 'l2')]


def test_releve_phase2_dit_les_verdicts_sans_lettre_d_annotateur():
    import re
    a, b = deux_ecritures()
    c = lec('l2', [ref('e1', type_='lex:lion')], "ou([type(v(x), lion), genre('g')])")
    d = lec('l2', [ref('e1', type_='lex:lion'), ref('e2', nom=['A'])], 'et([type(v(x), lion), propriete(v(x), aile)])')
    r = P.comparer_unite(fiche('E', [a, c]), fiche('F', [b, d]), 'X', 'Y')
    rec = {'id': 'aaaa0001', 'notation': '11H(TEST)1', 'langue': 'en', **r, 'conformite': cf('conforme', 'conforme'), **P.statut_unite(r['motifs'], cf('conforme', 'conforme'), r['avant_inclusion']['motifs'])}
    texte = P.rendre_releve_phase2(rec)
    assert 'Équivalentes par inclusion mutuelle' in texte and 'X l1 = Y l1' in texte
    assert 'traduction impossible' in texte
    assert not re.search(r'(?<![A-Za-z0-9_\-])[E-WZ](?![A-Za-z0-9_\-])', re.sub(r'«[^»]*»', '', texte))
    for mot in P.MOTS_INTERDITS:
        assert mot.lower() not in texte.lower()
