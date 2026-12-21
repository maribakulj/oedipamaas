#!/usr/bin/env python3
"""Mesure lot 1 : effet du délai (30 s par document, défaut de la commande).
(a) comptes d'interruption par état et recouvrement ; (b) effet sur la comparaison si les textes interrompus étaient gardés (codes partiels comparés tels quels) ;
(c) échantillon seedé de textes interrompus relancés avec un délai de 120 s dans les trois états : complétude, et comparaison sur ceux qui sont complets dans les trois.
Usage : python3 -I delai.py RES_DIR CORPUS_DIR SORTIE_DIR"""
import sys, os, json, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from comparer import lire_compact, corpus, diff, COMP, ETATS
res, cdir, out = sys.argv[1:4]
R = {e: lire_compact(os.path.join(res, e, 'compact.jsonl')) for e in ETATS}; T = corpus(cdir); ids = list(T)
L = []
def w(s): L.append(s); print(s)
w('# (a) statuts par état (4000 textes)')
for e in ETATS: w(f"{e}\t{dict(collections.Counter(R[e][i]['st'] for i in ids))}")
pat = collections.Counter(tuple(R[e][i]['st'] for e in ETATS) for i in ids)
w('recouvrement (avant, d2seul, apres) : ' + '; '.join(f'{k}={v}' for k, v in pat.most_common()))
ok3 = [i for i in ids if all(R[e][i]['st'] == 'ok' for e in ETATS)]
w(f'complets dans les trois : {len(ok3)} ({100*len(ok3)/len(ids):.1f} %) ; par langue : ' + str({lg: sum(1 for i in ok3 if T[i]['langue'] == lg) for lg in ('fr', 'en')}))
inter = [i for i in ids if any(R[e][i]['st'] == 'interrompu' for e in ETATS)]
w(f"interrompus dans au moins un état : {len(inter)} ; par langue {dict(collections.Counter(T[i]['langue'] for i in inter))} ; par institution/strate : {dict(collections.Counter((T[i]['institution'] if T[i]['langue']=='en' else T[i]['strate']) for i in inter))}")
w('# (b) comparaison si les textes interrompus (mais sans erreur) étaient gardés')
kept = [i for i in ids if all(R[e][i]['st'] in ('ok', 'interrompu') for e in ETATS)]
only_int = [i for i in kept if i not in set(ok3)]
for nom, (x, y) in COMP.items():
    d1 = collections.Counter(d['type'] for d in diff(R[x], R[y], ok3, T)); d2 = collections.Counter(d['type'] for d in diff(R[x], R[y], only_int, T))
    w(f"{nom} : ensemble commun ({len(ok3)} textes) gagnés {d1['gagne']} perdus {d1['perdu']} statuts {d1['statut']} ; textes interrompus gardés ({len(only_int)} textes) gagnés {d2['gagne']} perdus {d2['perdu']} statuts {d2['statut']} ; codes par texte interrompu {sum(len(R[x][i]['codes']) for i in only_int)/max(1,len(only_int)):.0f} contre {sum(len(R[x][i]['codes']) for i in ok3)/len(ok3):.0f} (avant)")
w('# (c) relance à 120 s')
D = {}
for e in ETATS:
    p = os.path.join(res, f'delai_{e}', 'compact.jsonl')
    if os.path.exists(p): D[e] = lire_compact(p)
if len(D) == 3:
    s = sorted(D['avant'])
    for e in ETATS: w(f"{e}\t{dict(collections.Counter(D[e][i]['st'] for i in s))}")
    c3 = [i for i in s if all(D[e][i]['st'] == 'ok' for e in ETATS)]
    w(f'textes de l\'échantillon : {len(s)} ; complets à 120 s dans les trois : {len(c3)}')
    for nom, (x, y) in COMP.items():
        d = collections.Counter(t['type'] for t in diff(D[x], D[y], c3, T)); w(f"{nom} (délai 120 s, {len(c3)} textes) : gagnés {d['gagne']} perdus {d['perdu']} statuts {d['statut']} raisons {d['raisons']} noms {d['noms']}")
    # codes obtenus à 120 s et absents du résultat tronqué à 30 s (même état)
    for e in ETATS:
        perdus = sum(len({c['n'] for c in D[e][i]['codes']} - {c['n'] for c in R[e][i]['codes']}) for i in c3); inv = sum(len({c['n'] for c in R[e][i]['codes']} - {c['n'] for c in D[e][i]['codes']}) for i in c3)
        w(f"{e} : codes présents à 120 s et absents à 30 s : {perdus} ; présents à 30 s et absents à 120 s : {inv} (sur {len(c3)} textes)")
open(os.path.join(out, 'delai.txt'), 'w').write('\n'.join(L) + '\n')
