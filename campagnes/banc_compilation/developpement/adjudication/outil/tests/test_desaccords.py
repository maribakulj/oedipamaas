"""Tests du calcul des désaccords de `preparer_adjudication.py`, écrits d'après le § 2 de GUIDE_ADJUDICATION.md (v2.1) et la décision E-5 de
ERRATA_GUIDE_V2_1.md, sur des paires de fiches fabriquées. Aucun test ne lit les fiches des annotateurs.

    python3 -m pytest -q tests/
"""
import sys, pathlib, hashlib, re

import pytest

ICI = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent))
sys.dont_write_bytecode = True
import preparer_adjudication as P          # noqa: E402

P.initialiser()


# ------------------------------------------------------------------------------------------------------------------------ fiches fabriquées

def cons(id_, fonctions, etendue, **kw):
    return {'id': id_, 'fonctions': list(fonctions), 'etendue': etendue, **kw}


def ref(id_, nom=None, marque='difference', type_=None, mots=None):
    e = {'id': id_, 'nature': 'referent', 'marque': marque, 'sorte': 'individu'}
    if nom is not None:
        e['nom'] = nom
    if type_ is not None:
        e['type'] = type_
    if mots:
        e['mots'] = mots
    return e


def type_el(id_, porte_sur, type_, marque='difference'):
    return {'id': id_, 'nature': 'type', 'marque': marque, 'porte_sur': porte_sur, 'type': type_, 'mots': type_[3:]}


def lec(id_, elements, classe='representable_equivalente', paraphrase='une lecture'):
    return {'id': id_, 'paraphrase': paraphrase, 'phi': {'forme': 'schema_controle', 'elements': elements}, 'elements_facultatifs': [],
            'representabilite': {'classe': classe, 'q_ref': 'et([])'}}


def fiche(annotateur, constructions, lectures, ambiguite='aucune', notation='11H(TEST)1', **kw):
    f = {'version_schema': 'fiche-banc-definitions/2.1', 'version_guide': '2.1', 'unite': {'id': 'aaaa0001', 'notation': notation, 'langue': 'en'},
         'annotateur': annotateur, 'constructions': constructions, 'contexte_ancetres': [], 'lectures': lectures, 'lectures_ecartees': [],
         'ambiguite': ambiguite, 'confiance': 'haute', 'commentaire': ''}
    f.update(kw)
    return f


def simple(annotateur='E', **kw):
    """Une fiche de base : une construction, une lecture à deux référents."""
    d = {'constructions': [cons('c1', ['coordination_entites'], 'Alpha and Beta')],
         'lectures': [lec('l1', [ref('e1', ['ALPHA'], mots='Alpha'), ref('e2', ['BETA'], mots='Beta')])]}
    d.update(kw)
    return fiche(annotateur, d['constructions'], d['lectures'], d.get('ambiguite', 'aucune'), **{k: v for k, v in d.items() if k not in ('constructions', 'lectures', 'ambiguite')})


def comparer(fa, fb):
    return P.comparer_unite(fa, fb, 'X', 'Y')


# ------------------------------------------------------------------------------------------------------------------------ référence

def test_deux_fiches_equivalentes_sans_desaccord():
    """§ 2 : « Une unité sans désaccord a pour référence la fiche commune »."""
    r = comparer(simple('E'), simple('F'))
    assert r['motifs'] == []
    assert r['lectures']['equivalentes'] == [{'X': 'l1', 'Y': 'l1'}]


def test_ecriture_equivalente_de_phi_n_est_pas_un_desaccord():
    """§ 2, point 3 (premier temps, avant le comparateur d'inclusion) : Φ normalisé identique = équivalent (autres identifiants, autre ordre des éléments, `mots` ignorés)."""
    a = simple('E')
    b = simple('F', lectures=[lec('l1', [ref('e7', ['BETA'], mots='Béta'), ref('e3', ['ALPHA'], mots='Alpha')])])
    assert comparer(a, b)['motifs'] == []


def test_confiance_et_commentaire_ne_font_pas_de_desaccord():
    """§ 2 : « La confiance et le commentaire ne font pas de désaccord »."""
    a = simple('E')
    b = simple('F')
    b['confiance'] = 'basse'
    b['commentaire'] = 'tout autre chose'
    assert comparer(a, b)['motifs'] == []


# ------------------------------------------------------------------------------------------------------------------------ point 1 : constructions

def test_construction_sans_correspondante_etendues_disjointes():
    """§ 2, point 1 : une construction de l'une n'a pas de correspondante dans l'autre (les étendues ne se recouvrent pas)."""
    a = simple('E', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta')])
    b = simple('F', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta'), cons('c2', ['coordination_entites'], 'Gamma and Delta')])
    r = comparer(a, b)
    assert 'constructions' in r['motifs']
    assert r['constructions']['non_appariees'] == [{'fiche': 'Y', 'declencheurs': 'D1', 'construction': {'id': 'c2', 'fonctions': ['coordination_entites'], 'etendue': 'Gamma and Delta'}}]
    assert r['constructions']['fonctions_differentes'] == []


def test_construction_en_plus_est_attribuee_au_bon_cote():
    a = simple('E', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta'), cons('c2', ['relation_personnages'], 'Beta of Gamma')])
    b = simple('F')
    r = comparer(a, b)
    assert [n['fiche'] for n in r['constructions']['non_appariees']] == ['X']
    r2 = P.comparer_unite(a, b, 'Y', 'X')           # tirage inverse : la fiche 1 est Y
    assert [n['fiche'] for n in r2['constructions']['non_appariees']] == ['Y']


def test_meme_etendue_declencheurs_differents_ne_s_apparient_pas():
    """§ 2, point 1 et appariement par (déclencheur, étendue) : D1 contre D2 sur la même étendue = deux constructions sans correspondante."""
    a = simple('E', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta')])
    b = simple('F', constructions=[cons('c1', ['relation_personnages'], 'Alpha and Beta')])
    r = comparer(a, b)
    assert r['motifs'] == ['constructions']
    assert len(r['constructions']['non_appariees']) == 2
    assert r['constructions']['appariees'] == 0


def test_fonctions_differentes_sur_constructions_correspondantes():
    """§ 2, point 1 : deux constructions correspondantes n'ont pas le même ensemble de `fonctions` (ici deux fonctions du même déclencheur D1)."""
    a = simple('E', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta')])
    b = simple('F', constructions=[cons('c1', ['enumeration'], 'Alpha and Beta')])
    r = comparer(a, b)
    assert r['motifs'] == ['constructions']
    assert r['constructions']['non_appariees'] == []
    (f,) = r['constructions']['fonctions_differentes']
    assert f['X']['fonctions'] == ['coordination_entites'] and f['Y']['fonctions'] == ['enumeration'] and f['declencheurs'] == 'D1'


def test_etendues_qui_se_recouvrent_sans_etre_identiques_s_apparient():
    """§ 2, point 1 : « les étendues ne se recouvrent pas » : un recouvrement suffit à l'appariement. Seules les fonctions comptent ensuite."""
    a = simple('E', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta')])
    b = simple('F', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta in the garden')])
    assert comparer(a, b)['motifs'] == []


def test_ensemble_de_fonctions_sans_ordre():
    """§ 2, point 1 : c'est l'ensemble des `fonctions` qui est comparé, non leur ordre."""
    a = simple('E', constructions=[cons('c1', ['coordination_entites', 'enumeration'], 'Alpha and Beta')])
    b = simple('F', constructions=[cons('c1', ['enumeration', 'coordination_entites'], 'Alpha and Beta')])
    assert comparer(a, b)['motifs'] == []
    c = simple('F', constructions=[cons('c1', ['enumeration'], 'Alpha and Beta')])
    assert comparer(a, c)['motifs'] == ['constructions']


def test_precisions_differentes_ne_sont_pas_un_point_du_paragraphe_2():
    """§ 2 ne liste pas les précisions ; § 4.2 bis les juge par leur effet sur Φ : notées pour information, sans motif."""
    a = simple('E', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta', precisions={'coordination_entites': ['copresence']})])
    b = simple('F', constructions=[cons('c1', ['coordination_entites'], 'Alpha and Beta', precisions={'coordination_entites': ['designation_d_episode']})])
    r = comparer(a, b)
    assert r['motifs'] == []
    assert len(r['information']['precisions_differentes']) == 1


# ------------------------------------------------------------------------------------------------------------------------ point 2 : ambiguïté

def test_ambiguite_aucune_contre_intrinseque():
    """§ 2, point 2."""
    deux = [lec('l1', [ref('e1', ['ALPHA'])]), lec('l2', [ref('e1', ['BETA'])])]
    a = simple('E')
    b = simple('F', lectures=deux, ambiguite='intrinseque')
    r = comparer(a, b)
    assert 'ambiguite' in r['motifs']
    assert r['ambiguite'] == {'X': 'aucune', 'Y': 'intrinseque', 'desaccord': True}
    c = simple('E', lectures=deux, ambiguite='intrinseque')
    assert comparer(b, c)['ambiguite']['desaccord'] is False


# ------------------------------------------------------------------------------------------------------------------------ point 3 : lectures

def test_lectures_phi_different_paire_a_juger():
    """§ 2, point 3 : une paire de Φ non identique que le comparateur d'inclusion ne décide pas (ici : `q_ref` non traduisible) est « à juger »."""
    a = simple('E')
    b = simple('F', lectures=[lec('l1', [ref('e1', ['ALPHA']), ref('e2', ['GAMMA'])])])
    r = comparer(a, b)
    assert r['motifs'] == ['lectures']
    (p,) = r['lectures']['a_juger']
    assert p['X']['id'] == 'l1' and p['Y']['id'] == 'l1'
    assert r['lectures']['equivalentes'] == [] and r['lectures']['sans_candidate'] == []


def test_lecture_en_plus_sans_candidate():
    """§ 2, point 3 : une lecture de l'une qui n'a pas de lecture mutuellement incluse dans l'autre est un désaccord, même sans paire à former."""
    base = lec('l1', [ref('e1', ['ALPHA']), ref('e2', ['BETA'])])
    autre = lec('l2', [ref('e1', ['ALPHA'])])
    a = simple('E', lectures=[base])
    b = simple('F', lectures=[base, autre], ambiguite='intrinseque')
    r = comparer(a, b)
    assert 'lectures' in r['motifs']
    assert r['lectures']['equivalentes'] == [{'X': 'l1', 'Y': 'l1'}]
    assert r['lectures']['a_juger'] == []
    assert [(s['fiche'], s['lecture']['id']) for s in r['lectures']['sans_candidate']] == [('Y', 'l2')]


def test_deux_lectures_dans_un_autre_ordre_sont_equivalentes():
    l1 = lec('l1', [ref('e1', ['ALPHA'])])
    l2 = lec('l2', [ref('e1', ['BETA'])])
    a = simple('E', lectures=[l1, l2], ambiguite='intrinseque')
    b = simple('F', lectures=[dict(l2, id='l1'), dict(l1, id='l2')], ambiguite='intrinseque')
    r = comparer(a, b)
    assert r['motifs'] == []
    assert sorted((p['X'], p['Y']) for p in r['lectures']['equivalentes']) == [('l1', 'l2'), ('l2', 'l1')]


def test_lectures_ecartees_ne_comptent_pas():
    """§ 2 compare les lectures ; les lectures écartées sont hors de Φ."""
    a = simple('E')
    b = simple('F')
    b['lectures_ecartees'] = [{'id': 'x1', 'paraphrase': 'écartée', 'point_structurel': 'fonction', 'sources': [{'source': 'libelle', 'citation': 'c'}]}]
    assert comparer(a, b)['motifs'] == []


# ------------------------------------------------------------------------------------------------------------------------ point 4 : représentabilité

def test_representabilite_de_deux_lectures_correspondantes():
    """§ 2, point 4 : les trois classes, pour deux lectures correspondantes (Φ identique)."""
    a = simple('E')
    b = simple('F')
    b['lectures'][0]['representabilite'] = {'classe': 'non_representable', 'elements_hors_langage': [{'elements': ['e1'], 'limite': 'L1'}]}
    r = comparer(a, b)
    assert r['motifs'] == ['representabilite']
    assert r['representabilite'] == [{'X': {'lecture': 'l1', 'classe': 'representable_equivalente'}, 'Y': {'lecture': 'l1', 'classe': 'non_representable'}}]


def test_representabilite_d_une_paire_a_juger_n_est_pas_un_motif_a_part():
    """Deux lectures de Φ non identique ne sont pas « correspondantes » : la différence de classe est une information de la paire à juger."""
    a = simple('E')
    b = simple('F', lectures=[lec('l1', [ref('e1', ['ALPHA']), ref('e2', ['GAMMA'])], classe='representable_seulement_plus_forte')])
    r = comparer(a, b)
    assert r['motifs'] == ['lectures']
    assert r['representabilite'] == []
    assert r['lectures']['a_juger'][0]['representabilite_differe'] is True


# ------------------------------------------------------------------------------------------------------------------------ point 5 : marquage

def test_marquage_seul_est_un_desaccord_mineur():
    """§ 2, point 5 : `difference` contre `non_distinctif` sur un élément correspondant ; mineur, adjugé, compté à part."""
    a = simple('E')
    b = simple('F', lectures=[lec('l1', [ref('e1', ['ALPHA'], marque='non_distinctif', mots='Alpha'), ref('e2', ['BETA'], mots='Beta')])])
    r = comparer(a, b)
    assert r['motifs'] == ['marquage']
    st = P.statut_unite(r['motifs'], {'X': {'verdict': 'sans_objet'}, 'Y': {'verdict': 'sans_objet'}})
    assert st['mineur_seul'] is True and st['a_adjuger'] is True and st['motif_conformite'] is False
    assert r['marquage'][0]['vu_par_accord_pilote_v2'] is True


def test_marquage_d_un_element_type():
    """§ 2, point 5 + guide d'annotation § 5.13 (l'élément `type` a sa propre marque) : la marque d'un élément `type` compte aussi."""
    base = [ref('e1', ['ALPHA'])]
    a = simple('E', lectures=[lec('l1', base + [type_el('e2', 'e1', 'lex:saint', 'difference')])])
    b = simple('F', lectures=[lec('l1', base + [type_el('e2', 'e1', 'lex:saint', 'non_distinctif')])])
    r = comparer(a, b)
    assert r['motifs'] == ['marquage']
    assert r['marquage'][0]['vu_par_accord_pilote_v2'] is False           # accord_pilote_v2 perd cette marque à la conversion
    assert {e['nature'] for e in r['marquage'][0]['elements_differents']['X']} == {'type'}


def test_pas_de_marquage_si_les_lectures_ne_correspondent_pas():
    """Le marquage se compare sur un élément correspondant : une paire à juger n'en a pas."""
    a = simple('E')
    b = simple('F', lectures=[lec('l1', [ref('e1', ['ALPHA'], marque='non_distinctif'), ref('e2', ['GAMMA'])])])
    r = comparer(a, b)
    assert r['motifs'] == ['lectures'] and r['marquage'] == []


# ------------------------------------------------------------------------------------------------------------------------ E-3

NOTATION_E3 = "98B(AQUILIUS, M'.)1"


def test_ecart_de_cle_e3_marque_mais_non_retire():
    """ERRATA E-3 : même définition que accord_lots_v21 (Φ non identique en brut, identique modulo la clé de notation). L'écart est marqué, le désaccord de lecture reste."""
    a = simple('E', notation=NOTATION_E3, lectures=[lec('l1', [ref('e1', ['AQUILIUS'], mots='Aquilius')])])
    b = simple('F', notation=NOTATION_E3, lectures=[lec('l1', [ref('e1', ["AQUILIUS M'."], mots='Aquilius')])])
    r = comparer(a, b)
    assert r['ecart_cle_E3'] is True
    assert 'lectures' in r['motifs'] and r['seul_ecart_cle_E3'] is True
    assert len(r['lectures']['a_juger']) == 1


def test_pas_d_ecart_e3_si_phi_differe_aussi_par_autre_chose():
    a = simple('E', notation=NOTATION_E3, lectures=[lec('l1', [ref('e1', ['AQUILIUS'])])])
    b = simple('F', notation=NOTATION_E3, lectures=[lec('l1', [ref('e1', ["AQUILIUS M'."]), ref('e2', ['BETA'])])])
    r = comparer(a, b)
    assert r['ecart_cle_E3'] is False and r['motifs'] == ['lectures']


def test_pas_d_ecart_e3_pour_une_notation_sans_virgule():
    a = simple('E', lectures=[lec('l1', [ref('e1', ['AQUILIUS'])])])
    b = simple('F', lectures=[lec('l1', [ref('e1', ["AQUILIUS M'."])])])
    assert comparer(a, b)['ecart_cle_E3'] is False


# ------------------------------------------------------------------------------------------------------------------------ E-5 : conformité

def cf(vx, vy):
    return {'X': {'verdict': vx, 'constructions': []}, 'Y': {'verdict': vy, 'constructions': []}}


@pytest.mark.parametrize('vx,vy,motif', [('conforme', 'conforme', False), ('sans_objet', 'conforme', False), ('non_conforme', 'conforme', True),
                                          ('conforme', 'indetermine', True), ('indetermine', 'non_conforme', True), ('sans_objet', 'sans_objet', False)])
def test_unite_sans_desaccord_mais_non_conforme_va_a_l_arbitre(vx, vy, motif):
    """ERRATA E-5 (décision de l'orchestrateur, complète le § 2) : sans désaccord, mais une fiche `non_conforme` ou `indetermine` -> à adjuger, motif « conformité » seul."""
    st = P.statut_unite([], cf(vx, vy))
    assert st['a_adjuger'] is motif
    assert st['motif_conformite'] is motif
    assert st['motif_conformite_seul'] is motif
    assert st['mineur_seul'] is False


def test_motif_conformite_n_est_pas_seul_quand_il_y_a_un_desaccord():
    st = P.statut_unite(['lectures'], cf('non_conforme', 'conforme'))
    assert st['a_adjuger'] and st['motif_conformite'] and not st['motif_conformite_seul']
    st = P.statut_unite(['lectures'], cf('conforme', 'conforme'))
    assert st['a_adjuger'] and not st['motif_conformite']


def test_unite_sans_desaccord_ni_non_conformite_ne_va_pas_a_l_arbitre():
    """§ 2 : « Une unité sans désaccord ... ne passe pas par l'arbitre »."""
    assert P.statut_unite([], cf('conforme', 'sans_objet'))['a_adjuger'] is False


# ------------------------------------------------------------------------------------------------------------------------ § 1, § 3.1

def test_tirage_xy_premier_octet_pair():
    """§ 1 + consigne : premier octet de sha256("xy-"+id) pair -> fiche 1 = X."""
    for i in ('0a448917', '9609632f', '15137589', 'abc', 'x'):
        octet = hashlib.sha256(('xy-' + i).encode()).digest()[0]
        assert P.fiche1_est_x(i) is (octet % 2 == 0)
    pairs = [i for i in map('id{:03d}'.format, range(60)) if hashlib.sha256(('xy-' + i).encode()).digest()[0] % 2 == 0]
    assert 10 < len(pairs) < 50                                    # le tirage n'est pas dégénéré


def test_ordre_phase1_tire_par_sha256():
    ids = ['b', 'a', 'c', 'd']
    attendu = sorted(ids, key=lambda i: hashlib.sha256(('adj-phase1-' + i).encode()).hexdigest())
    assert sorted(ids, key=P.cle_ordre_phase1) == attendu


def test_decouper_feuille_garde_la_section_telle_quelle():
    md = '### aaaa0001 — 11H(X)1 (en)\n\n- **Libellé (en)** : a\n- **Notes** : b\n\n### bbbb0002 — 11H(X)2 (fr)\n\n- **Libellé (fr)** : c\n\n'
    d = P.decouper_feuille(md)
    assert list(d) == ['aaaa0001', 'bbbb0002']
    assert d['aaaa0001'] == '### aaaa0001 — 11H(X)1 (en)\n\n- **Libellé (en)** : a\n- **Notes** : b\n'
    assert d['bbbb0002'].endswith('c\n') and 'aaaa0001' not in d['bbbb0002']


def test_releve_phase2_ne_cite_pas_les_lettres_des_annotateurs():
    """§ 1 : les fiches sont renommées X et Y ; le relevé de phase 2 ne cite jamais les lettres des annotateurs."""
    a = simple('E')
    b = simple('F', lectures=[lec('l1', [ref('e1', ['ALPHA']), ref('e2', ['GAMMA'])])], ambiguite='aucune')
    r = comparer(a, b)
    rec = {'id': 'aaaa0001', 'notation': '11H(TEST)1', 'langue': 'en', **r, 'conformite': cf('conforme', 'non_conforme'), **P.statut_unite(r['motifs'], cf('conforme', 'non_conforme'))}
    texte = P.rendre_releve_phase2(rec)
    assert not re.search(r'(?<![A-Za-z0-9_\-])[E-WZ](?![A-Za-z0-9_\-])', texte)
    assert 'X' in texte and 'Y' in texte
    for mot in P.MOTS_INTERDITS:
        assert mot.lower() not in texte.lower()


def test_releve_phase2_motif_conformite_seul():
    r = comparer(simple('E'), simple('F'))
    conf = cf('conforme', 'indetermine')
    rec = {'id': 'aaaa0001', 'notation': '11H(TEST)1', 'langue': 'en', **r, 'conformite': conf, **P.statut_unite(r['motifs'], conf)}
    assert 'seul motif de conformité' in P.rendre_releve_phase2(rec)
