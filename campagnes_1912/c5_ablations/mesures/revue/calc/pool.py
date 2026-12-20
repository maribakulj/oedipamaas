import json, collections, random, math
C='/home/user/donnees/campagnes_1912/c5_ablations/'
B='/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre/'
cle=json.load(open(C+'echantillon/cle.json')); ref=json.load(open(C+'reference.json')); reemp=json.load(open(C+'echantillon/reemplois.json'))
pop={ (p['langue'],p['fiche'],p['type_de_texte'],p['notation']):p for p in map(json.loads,open(C+'echantillon/population.jsonl'))}
c14=json.load(open(B+'echantillon/cle.json')); pe=json.load(open(B+'echantillon/population_effectifs.json'))
dec={d['id']:d for d in json.load(open(B+'adjudication/decisions.json'))}
ref14={}
for lg in ('fr','en'):
    A={r['id']:r for r in json.load(open(B+'annotations/%s_A.json'%lg))}; Bb={r['id']:r for r in json.load(open(B+'annotations/%s_B.json'%lg))}
    for i in A:
        a,b=A[i],Bb[i]
        ref14[i]=a['reponse'] if (a['reponse']==b['reponse'] and a.get('specificite')==b.get('specificite')) else dec[i]['reponse']
# 14/12 fr couples
old=[]
miss=0; notE0=0; notcomp=0; sdiff=0
for i,c in c14.items():
    if c['langue']!='fr': continue
    k=(c['langue'],c['fiche'],c['type_de_texte'],c['notation'])
    p=pop.get(k)
    if p is None: miss+=1; continue
    if p['signature'][0]!='1': notE0+=1
    if not p['comparable']: notcomp+=1
    if p['strate']!=c['strate']: sdiff+=1
    old.append(dict(id=i,k=k,S=c['strate'],t=c['type_de_texte'],fiche=c['fiche'],rep=ref14[i],p=p))
print('fr 14/12:',len(old),'hors U',miss,'pas dans E0',notE0,'non comparable',notcomp,'S différente',sdiff)
print(collections.Counter(o['p']['classe'] for o in old), collections.Counter((o['S'],o['rep']) for o in old))
print('signatures',collections.Counter(o['p']['signature'] for o in old))
# dans l'échantillon c5 actuel ?
cur={(c['langue'],c['fiche'],c['type_de_texte'],c['notation']) for c in cle.values()}|{(r['langue'],r['fiche'],r['type_de_texte'],r['notation']) for r in reemp}
print('recouvrement 14/12 fr avec l\'échantillon c5:',sum(1 for o in old if o['k'] in cur))
# populations 14/12 par (S,type) vs actuelles E0 comparables
cnt=collections.Counter((p['strate'],p['type_de_texte']) for p in pop.values() if p['langue']=='fr' and p['signature'][0]=='1' and p['comparable'])
print('N14 vs N actuel par S,type:',{k:(pe['effectifs']['fr|%s|%s'%k],cnt[k]) for k in cnt})
# quotas 14/12
nS=collections.Counter((o['S'],o['t']) for o in old); print('n 14/12 par S,type',dict(nS))
print('=========== mise en commun (calcul à part)')
# éléments du nouvel échantillon, E0 fr comparable
new=[]
for i,c in cle.items(): new.append(dict(c,rep=ref[i]['reponse']))
for r in reemp: new.append(dict(r,rep=r['reponse']))
newE0=[e for e in new if e['langue']=='fr' and e['signature'][0]=='1' and e['comparable']]
Ntype=collections.Counter((p['strate'],p['type_de_texte']) for p in pop.values() if p['langue']=='fr' and p['signature'][0]=='1' and p['comparable'])
# (a) estimateur par union : pi_union = 1-(1-pi_old)(1-pi_new)
def pi_old(S,t): return nS[(S,t)]/Ntype[(S,t)]
def pi_new(e): return e['n_cellule']/e['N_cellule']
def ht_union():
    # dictionnaire cle -> (rep,S,pi)
    d={}
    for o in old:
        d[o['k']]=[o['rep'],o['S'],pi_old(o['S'],o['t']),None,o['fiche'],o['t']]
    for e in newE0:
        k=(e['langue'],e['fiche'],e['type_de_texte'],e['notation'])
        po=pi_old(e['strate'],e['type_de_texte'])
        d[k]=[e['rep'],e['strate'],1-(1-po)*(1-pi_new(e)),None,e['fiche'],e['type_de_texte']]
    # old elements: pi_new de leur sous-cellule
    cellN={}
    # pi_new pour un couple de l'ancien échantillon: n_sous/N_sous de sa sous-cellule
    sub={}
    for e in newE0: sub[e['cellule']]=(e['n_cellule'],e['N_cellule'])
    for o in old:
        p=o['p']; pr=1 if p['a_pref_rang'] else 0; lx=1 if p['a_lex'] else 0
        name='|'.join(('fr','commun',p['strate'],p['signature'],'pr%dlx%d'%(pr,lx)))
        n,N=sub[name]; po=pi_old(o['S'],o['t'])
        d[o['k']][2]=1-(1-po)*(1-n/N)
    return d
d=ht_union()
def summarize(d,keys=None):
    out={}
    for S in ('S1','S2','tous'):
        J=F=0; nj=nf=0
        for k,(rep,s,pi,_,_,_) in d.items():
            if S!='tous' and s!=S: continue
            if rep=='juste': J+=1/pi; nj+=1
            elif rep=='fausse': F+=1/pi; nf+=1
        out[S]=(J,F,nj,nf)
    return out
r=summarize(d)
for S,(J,F,nj,nf) in r.items(): print('union HT',S,'P=%.4f'%(J/(J+F)),'J=%.1f F=%.1f'%(J,F),'echantillon j/f',nj,nf)
# (b) estimateur composite : lambda * new + (1-lambda) * old, par S
def ht_new(S=None,sample=newE0):
    J=F=0
    for e in sample:
        if S and e['strate']!=S: continue
        if e['rep']=='juste': J+=e['poids']
        elif e['rep']=='fausse': F+=e['poids']
    return J,F
def ht_old(S=None):
    J=F=0
    for o in old:
        if S and o['S']!=S: continue
        w=Ntype[(o['S'],o['t'])]/nS[(o['S'],o['t'])]
        if o['rep']=='juste': J+=w
        elif o['rep']=='fausse': F+=w
    return J,F
for S in ('S1','S2'):
    Jn,Fn=ht_new(S); Jo,Fo=ht_old(S)
    nn=sum(1 for e in newE0 if e['strate']==S); no=sum(1 for o in old if o['S']==S)
    lam=nn/(nn+no)
    print(S,'nouveau P=%.4f (n=%d)  14/12 P=%.4f (n=%d)  composite lam=%.2f P=%.4f'%(Jn/(Jn+Fn),nn,Jo/(Jo+Fo),no,lam,(lam*Jn+(1-lam)*Jo)/(lam*(Jn+Fn)+(1-lam)*(Jo+Fo))))
    print('   justes S, estimés: nouveau %.0f 14/12 %.0f composite %.0f; fausses nouveau %.0f 14/12 %.0f'%(Jn,Jo,lam*Jn+(1-lam)*Jo,Fn,Fo))
# total composite (ratio global)
lamS={S:(sum(1 for e in newE0 if e['strate']==S),sum(1 for o in old if o['S']==S)) for S in ('S1','S2')}
J=F=0
for S in ('S1','S2'):
    Jn,Fn=ht_new(S); Jo,Fo=ht_old(S); nn,no=lamS[S]; lam=nn/(nn+no)
    J+=lam*Jn+(1-lam)*Jo; F+=lam*Fn+(1-lam)*Fo
print('composite E0 fr: P=%.4f'%(J/(J+F)))
# S2 : borne binomiale (Clopper-Pearson, exacte) pour 0/94 nouveau et 2/154 mis en commun
def cp_upper(k,n,alpha=0.025):
    lo,hi=0.0,1.0
    for _ in range(100):
        mid=(lo+hi)/2
        cdf=sum(math.comb(n,i)*mid**i*(1-mid)**(n-i) for i in range(k+1))
        if cdf>alpha: lo=mid
        else: hi=mid
    return hi
print('S2 nouveau 0/94 sup 97,5%% = %.4f'%cp_upper(0,94),' ; mis en commun 2/154 sup = %.4f'%cp_upper(2,154))
# P(0 juste sur 94 | p=0.033 du 14/12) ; P(>=2 sur 60 | p combiné)
print('P(0/94|p=2/60)=%.3f'%((1-2/60)**94), ' P(0/94|p=2/154)=%.3f'%((1-2/154)**94))
# combien de justes dans le nouvel échantillon S2 (comparable) ? dans toutes sous-cellules fr S2 : juste 0 ; en S2 ?
print('========= bootstrap de l\'estimateur composite (par texte, par cellule de chaque échantillon)')
rng=random.Random(20261219)
# cellules nouvel échantillon (sous-cellules) et ancien (S,type)
newcells=collections.defaultdict(lambda:collections.defaultdict(list))
for e in newE0: newcells[e['cellule']][(e['type_de_texte'],e['fiche'])].append((e['strate'],e['poids'],e['rep']))
oldcells=collections.defaultdict(lambda:collections.defaultdict(list))
for o in old: oldcells[(o['S'],o['t'])][(o['t'],o['fiche'])].append((o['S'],Ntype[(o['S'],o['t'])]/nS[(o['S'],o['t'])],o['rep']))
def draw(cells):
    acc={'S1':[0,0],'S2':[0,0]}
    for amas in cells.values():
        L=[v for _,v in sorted(amas.items())]; m=len(L)
        for _ in range(m):
            for S,w,rep in L[rng.randrange(m)]:
                if rep=='juste': acc[S][0]+=w
                elif rep=='fausse': acc[S][1]+=w
    return acc
lam={S:lamS[S][0]/sum(lamS[S]) for S in lamS}
res_new=[];res_comp=[];res_S2n=[];res_S2c=[]
for _ in range(10000):
    a=draw(newcells); b=draw(oldcells)
    def P(x,y): return x/(x+y) if x+y>0 else None
    Jn=sum(a[S][0] for S in a); Fn=sum(a[S][1] for S in a)
    J=sum(lam[S]*a[S][0]+(1-lam[S])*b[S][0] for S in a); F=sum(lam[S]*a[S][1]+(1-lam[S])*b[S][1] for S in a)
    res_new.append(P(Jn,Fn)); res_comp.append(P(J,F))
    res_S2c.append(P(lam['S2']*a['S2'][0]+(1-lam['S2'])*b['S2'][0], lam['S2']*a['S2'][1]+(1-lam['S2'])*b['S2'][1]))
def q(v,x):
    v=sorted(x for x in v if x is not None); return v[int(x*(len(v)-1))]
print('nouvel échantillon seul, IC bootstrap [%.4f ; %.4f]'%(q(res_new,.025),q(res_new,.975)))
print('composite, IC bootstrap [%.4f ; %.4f] ; S2 composite [%.4f ; %.4f]'%(q(res_comp,.025),q(res_comp,.975),q(res_S2c,.025),q(res_S2c,.975)))
