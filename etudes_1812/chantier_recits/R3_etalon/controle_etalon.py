#!/usr/bin/env python3
"""Contrôle mécanique de etalon_adjuge.jsonl."""
import json, sys, os
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from ic import EN, FR, NOT, anc
DEV = [l.strip() for l in open('/home/user/donnees/etudes/chantier_recits/banc/CAS_DEVELOPPEMENT_V1_1.txt') if l.strip()]
ERRS = {'identification_par_titre', 'transfert_titre_vers_figure', 'transfert_recit_vers_figure',
        'accomplissement_presume', 'lecture_litterale', 'autre'}
L = [json.loads(l) for l in open(os.path.join(ICI, 'etalon_adjuge.jsonl'), encoding='utf8')]
pb = []; avert = []; en_seul = set(); txt_seul = set(); tous = set()
print('cas :', len(L), '; attendus :', len(DEV), '; mêmes cas :', sorted(x['cas'] for x in L) == sorted(DEV))
if sorted(x['cas'] for x in L) != sorted(DEV): pb.append('ensemble des cas')
for r in L:
    cas = r['cas']
    fig = [e['notation'] for e in r['codes_figure']]
    ferm = [e['notation'] for e in r['codes_figure_fermeture']]
    sferm = [e['notation'] for e in r['codes_sujet_fermeture']]
    suj = [e['notation'] for e in r['codes_sujet']]
    inter = r['codes_interdits_figure']
    for nom, lst in (('figure', fig), ('fermeture', ferm), ('sujet', suj), ('sujet_fermeture', sferm), ('interdits', [e['notation'] for e in inter])):
        if len(lst) != len(set(lst)): pb.append(f'{cas} doublon dans {nom}')
        for n in lst:
            tous.add(n)
            if n not in NOT and n not in EN and n not in FR: pb.append(f'{cas} {nom} {n} absente de la copie locale')
            if n not in FR: en_seul.add(n)
            if n not in NOT: txt_seul.add(n)
    for e in r['codes_figure']:
        if e['rang'] not in ('theme', 'motif') or e['certitude'] not in ('haute', 'moyenne', 'basse') or not e['justification']:
            pb.append(f'{cas} figure {e["notation"]} champ invalide')
    for e in r['codes_sujet']:
        if e['certitude'] not in ('haute', 'moyenne', 'basse') or not e['justification']: pb.append(f'{cas} sujet {e["notation"]} champ invalide')
    for e in inter:
        if e['erreur'] not in ERRS: pb.append(f'{cas} interdit {e["notation"]} type d erreur invalide {e["erreur"]}')
        if e['certitude'] not in ('haute', 'moyenne', 'basse') or e['portee'] not in ('exacte', 'descendants') or not e['justification']:
            pb.append(f'{cas} interdit {e["notation"]} champ invalide')
    # aucune notation à la fois en figure (base ou fermeture) et interdite, ni couverte par un interdit à portée « descendants »
    figset = set(fig) | set(ferm)
    for e in inter:
        n = e['notation']
        if n in figset: pb.append(f'{cas} {n} à la fois figure et interdit')
        if e['portee'] == 'descendants':
            for x in figset:
                if n in anc(x): pb.append(f'{cas} {x} (figure) descend de l interdit {n}')
        for x in fig:
            if n in anc(x) and n not in ferm:
                avert.append(f'{cas} interdit {n} est un ancêtre exclu de la base {x} (exclusion E3)')
print('notations distinctes :', len(tous))
print('présentes seulement dans txt/en (absentes de txt/fr) :', sorted(en_seul) or 'aucune')
nontrad = sorted(n for n in tous if n in FR and n in EN and FR[n].strip() == EN[n].strip())
print('libellé de txt/fr identique au libellé anglais (non traduit) :', nontrad or 'aucune')
print('absentes de notations.txt (présentes dans txt) :', sorted(txt_seul) or 'aucune')
print('figure (bases) :', sum(len(r['codes_figure']) for r in L), '; fermeture :', sum(len(r['codes_figure_fermeture']) for r in L),
      '; sujet :', sum(len(r['codes_sujet']) for r in L), '; interdits :', sum(len(r['codes_interdits_figure']) for r in L))
from collections import Counter
print('certitude figure :', dict(Counter(e['certitude'] for r in L for e in r['codes_figure'])))
print('rang figure :', dict(Counter(e['rang'] for r in L for e in r['codes_figure'])))
print('certitude sujet :', dict(Counter(e['certitude'] for r in L for e in r['codes_sujet'])))
print('erreurs interdits :', dict(Counter(e['erreur'] for r in L for e in r['codes_interdits_figure'])))
print('certitude interdits :', dict(Counter(e['certitude'] for r in L for e in r['codes_interdits_figure'])))
print('origine figure :', dict(Counter(e['origine'] for r in L for e in r['codes_figure'])))
print('origine sujet :', dict(Counter(e['origine'] for r in L for e in r['codes_sujet'])))
print('origine interdits :', dict(Counter(e['origine'] for r in L for e in r['codes_interdits_figure'])))
for a in avert: print('AVERTISSEMENT', a)
for p in pb: print('PROBLEME', p)
print('RESULTAT', 'OK' if not pb else f'{len(pb)} PROBLEMES')
