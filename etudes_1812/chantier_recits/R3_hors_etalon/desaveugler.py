"""Désaveuglement de l'échantillon hors-étalon (règle fixée le 18/12, PLAN.md) : calibration sur les témoins,
précision des hors-étalon avec intervalle de Wilson, extrapolation au pool."""
import json,collections,math
K={d['item']:d for d in map(json.loads,open('cles_SCELLEES.jsonl',encoding='utf-8'))}
J={d['item']:d for d in map(json.loads,open('jugements.jsonl',encoding='utf-8'))}
assert K.keys()==J.keys()
def wilson(k,n,z=1.96):
    p=k/n; d=1+z*z/n; c=p+z*z/(2*n); r=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n)); return (c-r)/d,(c+r)/d
orig=collections.Counter(); cal=collections.Counter(); he=collections.Counter(); he_cert=collections.Counter(); he_err=collections.Counter(); stat=collections.Counter()
for it,k in K.items():
    j=J[it]; o={'hors_etalon_moteur':'hors_etalon'}.get(k['origine'],k['origine'])
    orig[o]+=1
    if o!='hors_etalon':
        attendu='figure' if 'figure' in o else 'interdit'
        cal[(o,j['verdict']==attendu)]+=1
    else:
        he[j['verdict']]+=1; he_cert[(j['verdict'],j['certitude'])]+=1
        if j['verdict']=='interdit': he_err[j['erreur']]+=1
        stat[(tuple(sorted(set(k['statut'].values()))),j['verdict'])]+=1
print('origines',dict(orig)); print('calibration témoins',dict(cal))
n=sum(he.values()); print('hors-étalon n=',n, dict(he)); print('interdits par type',dict(he_err))
for lab,k in (('figure (juste)',he['figure']),('faux',he['faux']),('interdit',he['interdit']),('neutre',he['neutre'])):
    lo,hi=wilson(k,n); print(f'{lab:15s} {k}/{n} = {k/n:.3f} [{lo:.3f} ; {hi:.3f}]  extrapolé au pool 10111 : {k/n*10111:.0f} [{lo*10111:.0f} ; {hi*10111:.0f}]')
print('statuts',dict(stat))
