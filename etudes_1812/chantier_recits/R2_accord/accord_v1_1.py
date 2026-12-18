"""Accord A/B sur le delta v1.1 et accord C/D sur l'étalon Iconclass (R3 § 3).
Calcul mécanique, sans sortie du moteur."""
import json,collections,sys
S='/home/user/scratch/semantic-annotator_recits_'
def load(p): return {(d['id_ligne'],d['id_assertion']):d for d in map(json.loads,open(p,encoding='utf-8'))}
A=load(S+'A/v1_1/annotations.jsonl'); B=load(S+'B/v1_1/annotations.jsonl')
attendus=set()
for l in open('../banc/A_ANNOTER_V1_1.tsv',encoding='utf-8').read().split('\n')[1:]:
    if l:
        c=l.split('\t'); 
        for a in c[1].split(','): attendus.add((c[0],a.strip()))
print('delta : A',len(A),'B',len(B),'attendus',len(attendus),'A=B=attendus',A.keys()==B.keys()==attendus)
def kappa(pairs):
    n=len(pairs); po=sum(a==b for a,b in pairs)/n
    ca=collections.Counter(a for a,_ in pairs); cb=collections.Counter(b for _,b in pairs)
    pe=sum(ca[k]*cb[k] for k in set(ca)|set(cb))/n/n
    return po,(po-pe)/(1-pe) if pe<1 else 1.0
ks=sorted(A.keys()&B.keys())
for champ in ('niveau','valeur','piege'):
    po,k=kappa([(A[x][champ],B[x][champ]) for x in ks]); print(f'{champ:7s} n={len(ks)} accord={po:.3f} kappa={k:.3f}')
desac=[k for k in ks if A[k]['niveau']!=B[k]['niveau'] or A[k]['valeur']!=B[k]['valeur']]
print('desaccords niveau ou valeur :',len(desac))
print(collections.Counter((A[k]['valeur'],B[k]['valeur']) for k in desac if A[k]['valeur']!=B[k]['valeur']).most_common())
print(collections.Counter((A[k]['niveau'],B[k]['niveau']) for k in desac if A[k]['niveau']!=B[k]['niveau']).most_common())
with open('desaccords_v1_1.jsonl','w',encoding='utf-8') as f:
    for k in desac: f.write(json.dumps({'id_ligne':k[0],'id_assertion':k[1],'A':A[k],'B':B[k]},ensure_ascii=False)+'\n')
# étalon
def le(p): return {d['cas']:d for d in map(json.loads,open(p,encoding='utf-8'))}
C=le(S+'etalon_C/etalon.jsonl'); D=le(S+'etalon_D/etalon.jsonl')
print('\nétalon : C',len(C),'D',len(D),'mêmes cas',C.keys()==D.keys())
tot=collections.defaultdict(lambda:[0,0,0])
ecarts=[]
for cas in sorted(C):
    r={'cas':cas}
    for liste in ('codes_figure','codes_sujet','codes_interdits_figure'):
        c={e['notation'] for e in C[cas][liste]}; d={e['notation'] for e in D[cas][liste]}
        t=tot[liste]; t[0]+=len(c&d); t[1]+=len(c-d); t[2]+=len(d-c)
        r[liste]={'commun':sorted(c&d),'C_seul':sorted(c-d),'D_seul':sorted(d-c)}
    # croisements : figure chez l'un, interdit chez l'autre
    fc={e['notation'] for e in C[cas]['codes_figure']}; fd={e['notation'] for e in D[cas]['codes_figure']}
    ic={e['notation'] for e in C[cas]['codes_interdits_figure']}; idd={e['notation'] for e in D[cas]['codes_interdits_figure']}
    r['croise']=sorted((fc&idd)|(fd&ic)); tot['croise'][0]+=len(r['croise'])
    ecarts.append(r)
for liste,(n,c,d) in tot.items():
    if liste=='croise': print('figure chez l\'un / interdit chez l\'autre :',n); continue
    print(f'{liste:24s} commun={n} C_seul={c} D_seul={d} Jaccard={n/(n+c+d):.3f}')
with open('ecarts_etalon.jsonl','w',encoding='utf-8') as f:
    for r in ecarts: f.write(json.dumps(r,ensure_ascii=False)+'\n')
