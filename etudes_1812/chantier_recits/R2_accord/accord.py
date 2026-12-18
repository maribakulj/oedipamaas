import json,sys,collections
def load(p): return {(d['id_ligne'],d['id_assertion']):d for d in map(json.loads,open(p,encoding='utf-8'))}
A=load('/home/user/scratch/semantic-annotator_recits_A/annotations.jsonl')
B=load('/home/user/scratch/semantic-annotator_recits_B/annotations.jsonl')
assert A.keys()==B.keys(), 'cles differentes'
part={}
for l in open('/home/user/donnees/etudes/chantier_recits/banc/partition.tsv',encoding='utf-8').read().split('\n')[1:]:
    if l: g,p=l.split('\t'); part[g]=p
grp={json.loads(l)['id']:json.loads(l)['groupe'] for l in open('/home/user/donnees/etudes/chantier_recits/banc/vue_annotateurs.jsonl',encoding='utf-8')}
def kappa(pairs):
    n=len(pairs); po=sum(a==b for a,b in pairs)/n
    ca=collections.Counter(a for a,_ in pairs); cb=collections.Counter(b for _,b in pairs)
    pe=sum(ca[k]*cb[k] for k in set(ca)|set(cb))/n/n
    return po,(po-pe)/(1-pe) if pe<1 else 1.0
for champ in ('niveau','valeur','piege'):
    for sel in ('tout','developpement','scelle'):
        ks=[k for k in A if sel=='tout' or part[grp[k[0]]]==sel]
        po,k=kappa([(A[x][champ],B[x][champ]) for x in ks])
        print(f'{champ:7s} {sel:13s} n={len(ks):4d} accord={po:.3f} kappa={k:.3f}')
desac=[k for k in A if A[k]['niveau']!=B[k]['niveau'] or A[k]['valeur']!=B[k]['valeur']]
print('desaccords niveau ou valeur :',len(desac))
c=collections.Counter((A[k]['valeur'],B[k]['valeur']) for k in desac); print(c.most_common(10))
c=collections.Counter((A[k]['niveau'],B[k]['niveau']) for k in desac if A[k]['niveau']!=B[k]['niveau']); print(c.most_common(10))
with open('desaccords.jsonl','w',encoding='utf-8') as f:
    for k in sorted(desac):
        f.write(json.dumps({'id_ligne':k[0],'id_assertion':k[1],'partition':part[grp[k[0]]],'A':A[k],'B':B[k]},ensure_ascii=False)+'\n')
