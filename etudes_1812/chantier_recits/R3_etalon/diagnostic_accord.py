#!/usr/bin/env python3
"""Diagnostic de l'écart C/D en figure : d'où vient le faible accord (sans sortie du moteur)."""
import json, os, sys
from collections import Counter
ICI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, ICI)
from ic import anc
from comparaison import charge_etalon, classe
ET = charge_etalon()
def charge(p): return {json.loads(l)['cas']: json.loads(l) for l in open(p, encoding='utf8')}
C = charge('/home/user/scratch/semantic-annotator_recits_etalon_C/etalon.jsonl')
D = charge('/home/user/scratch/semantic-annotator_recits_etalon_D/etalon.jsonl')
def split(rec):
    b = {x['notation'] for x in rec['codes_figure'] if not x.get('justification','').startswith('ancêtre')}
    a = {x['notation'] for x in rec['codes_figure'] if x.get('justification','').startswith('ancêtre')}
    return b, a
out = []
tot = Counter()
for cas in sorted(ET):
    cb, ca = split(C[cas]); db, da = split(D[cas])
    tot['C_bases'] += len(cb); tot['D_bases'] += len(db); tot['C_ancetres'] += len(ca); tot['D_ancetres'] += len(da)
    allc, alld = cb | ca, db | da
    # écarts dus aux seuls ancêtres : entrées d'ancêtre présentes chez l'un, absentes chez l'autre
    tot['ecart_ancetres'] += len((ca - alld)) + len((da - allc))
    tot['ecart_total_entrees'] += len(allc ^ alld)
    for nom, mine, other, oth_all in (('C', cb, db, alld), ('D', db, cb, allc)):
        for n in mine - other:
            rel = 'meme_ligne' if any(n in anc(o) or o in anc(n) for o in other) else ('dans_entrees_autre' if n in oth_all else 'sans_lien')
            c, cert = classe(n, ET[cas])
            rang = next((x['rang'] for x in ET[cas]['codes_figure'] if x['notation'] == n), '')
            tot[f'{nom}_seul_base:{rel}'] += 1
            tot[f'{nom}_seul_base->adjuge:{c}{"/"+rang if rang else ""}{" (basse)" if cert=="basse" else ""}'] += 1
for k in sorted(tot): out.append(f'{k:70s} {tot[k]}')
open(os.path.join(ICI, 'DIAGNOSTIC_ACCORD.txt'), 'w', encoding='utf8').write('\n'.join(out) + '\n')
print('\n'.join(out))
