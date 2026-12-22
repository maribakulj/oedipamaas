#!/usr/bin/env python3
"""Population (PROTOCOLE § 2) et textes à lire. Usage : python3 -I preparer.py"""
import hashlib, importlib.util, os, random, sys

_s = importlib.util.spec_from_file_location('commun', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'commun.py'))
C = importlib.util.module_from_spec(_s)
_s.loader.exec_module(C)

par = C.parents()
assert len(par) > 1000, 'hiérarchie Iconclass non lue'
EP = [r['notation'] for r in C.episodes()]

# banc R de développement : les 66 documents distincts (langue, texte) du lot E1
docs = {d['id']: d for d in C.jsonl(C.ETUDES + '/E1/entrees/docs.jsonl')}
index = C.json.load(open(C.ETUDES + '/E1/entrees/index.json', encoding='utf-8'))
banc = {f: {l['id']: l for l in C.jsonl('%s/%s.jsonl' % (C.BANC, f))} for f in ('cas_developpement', 'cas_v1_1_developpement')}
etalon = {r['cas']: r for r in C.jsonl(C.ETALON)}

# champs d'étalon retenus : figure, sujet et leurs fermetures ; les interdits ne sont pas un contenu du document
CHAMPS = ('codes_figure', 'codes_figure_fermeture', 'codes_sujet', 'codes_sujet_fermeture')
lignes = []
for i, ix in sorted(index.items()):
    if ix['type'] != 'banc':
        continue
    d = docs[i]
    cas = sorted({s['cas'] for s in ix['sources']})
    assert len(cas) == 1
    cas = cas[0]
    for s in ix['sources']:
        assert banc[s['fichier']][s['id']]['description_figuree'] == d['texte'], (i, s)
    assert cas in etalon, cas
    trouves = []
    for champ in CHAMPS:
        for x in etalon[cas][champ]:
            for e in EP:
                if C.sous_notation(x['notation'], e, par):
                    trouves.append('%s:%s(%s,%s)' % (champ, x['notation'], e, x.get('certitude')))
    lignes.append({'id': i, 'cas': cas, 'langue': d['langue'], 'texte': d['texte'], 'trouves': trouves,
                   'fichiers': '+'.join(sorted({s['fichier'] for s in ix['sources']}))})

positifs = [l for l in lignes if l['trouves']]
autres = [l for l in lignes if not l['trouves']]
temoins = random.Random(C.GRAINE).sample([l['id'] for l in autres], 20)
pop = [(l, 'positif') for l in positifs] + [(l, 'temoin') for l in autres if l['id'] in temoins]
pop.sort(key=lambda x: x[0]['id'])

C.ecrire_tsv(C.RACINE + '/POPULATION.tsv',
             ['document', 'source', 'cas', 'langue', 'notations_etalon_pertinentes', 'role', 'sha256_texte'],
             [[l['id'], 'banc_R_dev:' + l['fichiers'], l['cas'], l['langue'], ' ; '.join(l['trouves']) or '-', r,
               hashlib.sha256(l['texte'].encode()).hexdigest()] for l, r in pop])
C.ecrire_jsonl(C.BROUILLON + '/population.jsonl',
               [{'id': l['id'], 'texte': l['texte'], 'langue': l['langue'], 'genre': 'description'} for l, _ in pop])

# textes de N à lire : citations des versions retenues, et « The <atome>. » pour les participants et les objets
faits = [r for r in C.tsv(C.N_DIR + '/faits.tsv') if r['version'] in C.VERSIONS]
cit = sorted({(C.VERSIONS[r['version']], r['citation']) for r in faits
              if r['sorte'] in ('evenement', 'role', 'participant', 'objet', 'lieu')})
atomes = set()
for r in faits:
    t = r['terme']
    inner = t[t.index('(') + 1:-1]
    if r['sorte'] == 'participant' or r['sorte'] == 'objet':
        atomes.add(inner)
    elif r['sorte'] == 'role':
        atomes.add(inner.split(',', 2)[2].strip())
    elif r['sorte'] == 'lieu':
        atomes.add(inner.split(',', 1)[1].strip())
textes = [{'id': 'C%05d' % i, 'langue': l, 'texte': t, 'genre': 'description'} for i, (l, t) in enumerate(cit)]
textes += [{'id': 'A%05d' % i, 'langue': 'en', 'atome': a, 'genre': 'description',
            'texte': 'The %s.' % a.strip("'").replace('_', ' ')} for i, a in enumerate(sorted(atomes))]
C.ecrire_jsonl(C.BROUILLON + '/textes_n.jsonl', textes)
print('banc : %d documents ; positifs %d ; temoins %d ; citations %d ; atomes %d'
      % (len(lignes), len(positifs), len(temoins), len(cit), len(atomes)))
