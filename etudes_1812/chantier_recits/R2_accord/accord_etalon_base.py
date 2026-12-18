"""Accord C/D sur les notations de base (hors ancêtres ajoutés) et accord hiérarchique
(deux notations s'accordent si l'une est préfixe de l'autre). Mécanique."""
import json,collections
S='/home/user/scratch/semantic-annotator_recits_'
def le(p): return {d['cas']:d for d in map(json.loads,open(p,encoding='utf-8'))}
C=le(S+'etalon_C/etalon.jsonl'); D=le(S+'etalon_D/etalon.jsonl')
def base(l): return {e['notation'] for e in l if not e.get('justification','').lower().startswith('ancêtre')}
def hier(x,ys): return any(y.startswith(x) or x.startswith(y) for y in ys)
for liste in ('codes_figure','codes_sujet','codes_interdits_figure'):
    n=c=d=hc=hd=nc=nd=0
    for cas in C:
        bc=base(C[cas][liste]); bd=base(D[cas][liste])
        n+=len(bc&bd); c+=len(bc-bd); d+=len(bd-bc)
        nc+=len(bc); nd+=len(bd)
        hc+=sum(hier(x,bd) for x in bc); hd+=sum(hier(x,bc) for x in bd)
    print(f'{liste:24s} base C={nc} D={nd} commun={n} Jaccard={n/max(1,n+c+d):.3f} | hiérarchique : C couvert {hc}/{nc}, D couvert {hd}/{nd}')
