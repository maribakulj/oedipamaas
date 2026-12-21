#!/usr/bin/env python3
"""Mesure lot 1 : tables de synthèse (comparaison avant -> apres, D2 : avant -> d2seul, D1b : d2seul -> apres) sur l'ensemble commun.
Dimensions : langue ; genre (Joconde : chaque domaine du champ domaine_filtrage, un texte compte pour chacun de ses domaines ; EN : institution) ;
famille de notations (1er chiffre, 2 premiers caractères) ; nature de l'appui (nom / autre). Pour chaque cellule : codes gagnés, perdus (tous / attribués à une cause
du lot par expliquer.py), statuts changés (statut de compilation, de satisfaction ou exploitabilité), textes touchés.
Usage : python3 -I synthese.py TABLES_DIR CORPUS_DIR SORTIE_DIR"""
import sys, os, csv, json, collections
T_, C_, OUT = sys.argv[1:4]
corp = {}
for lg in ('fr', 'en'):
    for l in open(os.path.join(C_, f'textes_{lg}.jsonl'), encoding='utf-8'):
        d = json.loads(l); corp[d['id']] = d
comm = json.load(open(os.path.join(T_, 'commun_ids.json'))); cs = set(comm)
def genres(i):
    d = corp[i]
    return [x.strip() for x in (d.get('domaine_filtrage') or '?').split(';')] if d['langue'] == 'fr' else [d['institution']]
cause = {}
for r in csv.DictReader(open(os.path.join(T_, 'diff_causes.tsv'), encoding='utf-8'), delimiter='\t'):
    cause[(r['comparaison'], r['id'], r['notation'], r['type'])] = r['cause']
for comp in ('total', 'D2', 'D1b'):
    rows = list(csv.DictReader(open(os.path.join(T_, f'codes_diff_{comp}.tsv'), encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE))
    cells = collections.defaultdict(lambda: collections.Counter()); tx = collections.defaultdict(set)
    dims = lambda r: [('langue', r['langue']), ('div1', r['div1']), ('div2', r['div2']), ('nature', r['nature'])] + [('genre', g) for g in genres(r['id'])]
    for r in rows:
        ca = cause[(comp, r['id'], r['notation'], r['type'])]
        for k in dims(r):
            cells[k][r['type']] += 1
            if ca != 'non_attribue': cells[k][r['type'] + '_attribue'] += 1
            tx[k].add(r['id'])
    nt = collections.Counter()
    for i in comm:
        for g in genres(i): nt[('genre', g)] += 1
        nt[('langue', corp[i]['langue'])] += 1
    with open(os.path.join(OUT, f'synthese_{comp}.tsv'), 'w', encoding='utf-8') as g:
        g.write('dimension\tvaleur\ttextes_commun\tgagnes\tgagnes_attribues\tperdus\tperdus_attribues\tstatuts\tnoms_changes\traisons\thyp\ttextes_touches\n')
        for k in sorted(cells):
            c = cells[k]
            g.write('\t'.join(map(str, [k[0], k[1], nt.get(k, ''), c['gagne'], c['gagne_attribue'], c['perdu'], c['perdu_attribue'], c['statut'], c['noms'], c['raisons'], c['hyp'], len(tx[k])])) + '\n')
