"""Fiches du pilote : reproductibilité, champs de jugement vides, aveugle du relecteur, concordance des effectifs avec les mesures existantes."""
import collections
import csv
import json
import os
import re

import pytest

import construire_fiches
import lecture_requetes
from conftest import AGREG, BASE, FREQ, RACINE

FICHES = {f['id']: os.path.join(RACINE, 'fiches', f"fiche_{f['id']}_v1.md") for f in construire_fiches.FAMILLES}


@pytest.fixture(scope='module')
def reconstruites(tmp_path_factory):
    """deux reconstructions indépendantes, dans des dossiers neufs"""
    sorties = []
    for i in (1, 2):
        d = tmp_path_factory.mktemp(f'sortie{i}')
        assert construire_fiches.main(['--sortie', str(d)]) == 0
        sorties.append(d)
    return sorties


def lire(p):
    return open(p, encoding='utf-8').read()


def test_reconstruction_identique_et_conforme_aux_fiches_livrees(reconstruites):
    a, b = reconstruites
    for fid, livree in FICHES.items():
        nom = os.path.basename(livree)
        assert lire(a / 'fiches' / nom) == lire(b / 'fiches' / nom), 'deux exécutions donnent deux fiches différentes'
        assert lire(a / 'fiches' / nom) == lire(livree), 'la fiche livrée n\'est pas celle que le script produit'
    assert lire(a / 'outils' / 'stats_fiches.json') == lire(b / 'outils' / 'stats_fiches.json')
    assert lire(a / 'outils' / 'ENTREES.sha256') == lire(b / 'outils' / 'ENTREES.sha256')


def lignes_de_tableau(texte, apres, avant=None, entetes=False):
    """les lignes de données des tableaux situés entre deux marqueurs (en-têtes et filets exclus, sauf entetes=True)"""
    i = texte.index(apres)
    j = texte.index(avant, i + len(apres)) if avant else len(texte)
    out, precedente_est_tableau = [], False
    for l in texte[i:j].split('\n'):
        est = l.startswith('|')
        if est and not re.match(r'^\|(---\|)+$', l):
            if precedente_est_tableau or entetes:
                out.append([c.strip() for c in l.strip().strip('|').split('|')])
        precedente_est_tableau = est
    return out


@pytest.mark.parametrize('fid', list(FICHES))
def test_aucun_champ_de_jugement_rempli(fid):
    t = lire(FICHES[fid])
    # B : gabarit de portée, 3 lignes vides (après l'en-tête)
    for l in lignes_de_tableau(t, '## B.', '## C.'):
        assert all(c == '' for c in l), l
    # C : tableau de sources vide
    for l in lignes_de_tableau(t, '## C.', '## D.'):
        assert all(c == '' for c in l), l
    # D.2 : individus ; E : alias et distinctions
    for debut, fin in (('### D.2', '## E.'), ('## E.', '## F.')):
        for l in lignes_de_tableau(t, debut, fin):
            if l[0].startswith(fid + '-'):
                assert all(c == '' for c in l[1:]), l          # l'id interne seul est pré-rempli
            else:
                assert all(c == '' for c in l), l
    # F : état et preuve vides
    for l in lignes_de_tableau(t, '## F.', '## G.'):
        assert l[-1] == '' and l[-2] == '', l
    # G : tous les champs de décision vides (seule la clé et la ligne obligatoire sont écrites)
    for bloc in re.split(r'\n### G\.', t[t.index('## G.'):t.index('## H.')])[1:]:
        champs = {l[0]: l[1] for l in lignes_de_tableau('### G.' + bloc, '### G.')}
        for c in ('régime (S / R / P / C / O)', 'identifiant de la portée (B)', 'énoncé en une phrase', "ce que la clôture n'affirme pas (obligatoire)",
                  "raisons d'un O", "points à soumettre à l'orchestrateur"):
            assert champs[c] == '', (c, champs[c])
    # A : relecteur et dates ; A.2 durées ; I : signature
    for l in lignes_de_tableau(t, '### A.2', '## B.'):
        assert all(c == '' for c in l[1:]), l
    for l in lignes_de_tableau(t, '## I.', '## Annexe 1'):
        if l[0] != 'version':
            assert l[1] == '', l
    assert '| code du relecteur | … |' in t
    # H : trois lignes « … »
    h = t[t.index('## H.'):t.index('## I.')]
    assert h.count('- consigne : …') == 1 and h.count('- sources : …') == 1 and h.count('- compilation Iconclass : …') == 1


@pytest.mark.parametrize('fid', list(FICHES))
def test_portee_explicite_et_ligne_obligatoire(fid):
    t = lire(FICHES[fid])
    stats = json.load(open(os.path.join(RACINE, 'outils', 'stats_fiches.json'), encoding='utf-8'))[fid]
    b = t[t.index('## B.'):t.index('## C.')]
    assert 'portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)' in b
    assert "portee(<id>, '<corpus>', '<édition>', '<AAAA-MM-JJ>', [<types d'individus>], [<langues>])." in b
    assert "portee(p_vulgate_nt, 'Nova Vulgata', 'editio typica altera', '2026-12-19', [personne], [la, fr, en]).   % exemple, sans valeur" in b
    assert 'sans valeur' in b and "n'est pas** le `perimetre(iconographie_fr)`" in b
    ligne = ("cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; "
             "sa transposition au domaine du K exige un postulat de portée distinct, affiché")
    g = t[t.index('## G.'):t.index('## H.')]
    assert g.count(ligne) == len(stats['cles_retenues']) + 1       # une fois par clé, plus la consigne en tête de champ
    assert g.count('### G.') == len(stats['cles_retenues'])
    assert g.count("| identifiant de la portée (B) |") == len(stats['cles_retenues'])
    if stats.get('groupe', False):   # 19/12 : P-2 n'est plus un groupe (Jupiter remplace les Mages) ; consigne propre aux groupes
        assert 'une portée **par liste de source**' in b


@pytest.mark.parametrize('fid', list(FICHES))
def test_aveugle_ni_formes_du_corpus_ni_texte_ni_sortie_du_moteur(fid):
    t = lire(FICHES[fid])
    with open(FREQ, encoding='utf-8', newline='') as f:
        lignes = list(csv.DictReader(f, delimiter='\t'))
    stats = json.load(open(os.path.join(RACINE, 'outils', 'stats_fiches.json'), encoding='utf-8'))[fid]
    retenues = {tuple(k.split(':', 1)) for k in stats['cles_retenues']}
    fuites = [r['formes'] for r in lignes if (r['langue'], r['cle']) in retenues and r['formes'] and r['formes'] in t]
    assert fuites == [], f"formes lues par le moteur dans le corpus présentes dans la fiche : {fuites}"
    for marque in ('aic:', 'cleveland:', 'joconde:', 'strates', 'faits_nom', 'designation_supposee', 'hyp '):
        assert marque not in t, marque
    # aucun nombre d'occurrences ni de « textes » autre que l'effectif agrégé annoncé : la colonne `n_occurrences` n'est pas lue
    assert 'occurrences' not in t.replace("nombre d'institutions", '')


@pytest.mark.parametrize('fid', list(FICHES))
def test_cles_retenues_relevees_pas_inventees_et_effectifs_concordants(fid):
    stats = json.load(open(os.path.join(RACINE, 'outils', 'stats_fiches.json'), encoding='utf-8'))[fid]
    with open(AGREG, encoding='utf-8', newline='') as f:
        agreg = {(r['langue'], r['cle']): r for r in csv.DictReader(f, delimiter='\t')}
    with open(FREQ, encoding='utf-8', newline='') as f:
        freq = {(r['langue'], r['cle']): r for r in csv.DictReader(f, delimiter='\t')}
    assert stats['cles_retenues']
    for k, e in stats['effectifs'].items():
        lk = tuple(k.split(':', 1))
        assert lk in agreg or lk in freq, f"clé inventée : {k}"
        if lk in agreg:     # la mesure du diagnostic / de la chaîne du 17/12, produite par un autre script
            a = agreg[lk]
            assert (e['notations'], e['S'], e['N']) == (int(a['n_notations']), int(a['n_suff_requis']), int(a['n_nec_requis'])), k
        if lk in freq:
            assert (e['n_textes'], e['n_institutions']) == (int(freq[lk]['n_textes']), int(freq[lk]['n_institutions'])), k
        else:
            assert e['n_textes'] == 0 and e['n_institutions'] == 0, k


def test_cles_retenues_attendues_de_lorchestrateur():
    s = json.load(open(os.path.join(RACINE, 'outils', 'stats_fiches.json'), encoding='utf-8'))
    p1, p2 = set(s['P-1']['cles_retenues']), set(s['P-2']['cles_retenues'])
    assert {'fr:JOSEPH', 'en:JOSEPH', 'fr:JOSEPH DE NAZARETH', "fr:JOSEPH D'ARIMATHIE", 'en:JOSEPH OF ARIMATHAEA'} <= p1
    # 19/12, choix révisé de l'orchestrateur : P-2 = Jupiter (Zeus), en remplacement des Mages (aucune notation à nom)
    assert {'fr:JUPITER', 'en:JUPITER', 'fr:ZEUS', 'en:ZEUS'} <= p2


def test_analyseur_de_requetes_concorde_avec_toutes_les_mesures_du_17_12():
    """l'analyseur copié du script du 17/12 redonne, sur la base du 19/12, S, N et le nombre de notations des 17 560 clés mesurées par ailleurs"""
    lignes, erreurs = lecture_requetes.lire(os.path.join(BASE, 'requetes_index.pl'))
    assert erreurs == 0 and len(lignes) == 81394
    A, S, N = (collections.defaultdict(set) for _ in range(3))
    for l in lignes:
        for cond, atome, req in l['atomes']:
            for k in atome:
                A[(l['langue'], k)].add(l['notation'])
                if req:
                    (S if cond == 'S' else N)[(l['langue'], k)].add(l['notation'])
    with open(AGREG, encoding='utf-8', newline='') as f:
        for r in csv.DictReader(f, delimiter='\t'):
            k = (r['langue'], r['cle'])
            assert (len(A[k]), len(S[k]), len(N[k])) == (int(r['n_notations']), int(r['n_suff_requis']), int(r['n_nec_requis'])), k


def test_analyseur_requis_et_atomes_sur_un_exemple():
    ligne = ("requete_compilee('X1', en, scene, requete('X1',et([nom(v(a),['A','B']),ou([nom(v(b),['C']),nom(v(c),['D'])]),propriete(v(a),mage)])), "
             "requete('X1',nom(v(a),['A'])), partielle, [], scene/1/[[nom]]).\n")
    p = lecture_requetes.P(ligne, len('requete_compilee'))
    p.next()
    args = []
    for i in range(6):
        args.append(p.term())
        if i < 5:
            p.next()
    fo = lecture_requetes.formule(args[3])
    assert lecture_requetes.requis(fo) == {('A', 'B')}
    assert lecture_requetes.tous(fo) == {('A', 'B'), ('C',), ('D',)}
    assert lecture_requetes.a_propriete(fo, 'mage') and not lecture_requetes.a_propriete(fo, 'autre')
    assert args[5] == ('atom', 'partielle')
