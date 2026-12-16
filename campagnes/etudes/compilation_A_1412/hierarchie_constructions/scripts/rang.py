import sys, pickle, collections, math, itertools, csv, statistics
sys.path.insert(0,'.')
from classif import *
from meta import META, MERGE, NOMS, CLOTURE
rows=pickle.load(open('lignes2.pkl','rb'))
use,modes,nworks=pickle.load(open('usage.pkl','rb'))
for r in rows:
    r['u']=use.get(r['n'],0)
    r['B']={MERGE.get(b,b) for b in r['B']}; r['Bfull']={MERGE.get(b,b) for b in r['Bfull']}
nc=[r for r in rows if r['st']!='compilee']
def Req(r):
    b=r['Bfull']-VOISINAGE
    return frozenset(b) if b else frozenset({'V'})
TR={'raw':lambda u:u/2,'sqrt':lambda u:math.sqrt(u)/2,'bin':lambda u:(1.0 if u>0 else 0.0)/2}
NC_LINES=len(nc); NC_U={t:sum(f(r['u']) for r in nc) for t,f in TR.items()}
EXCL={'V','S4'}                     # non classés : adjudication, hors champ
CAND=[c for c in NOMS if c not in EXCL]
E={c:META[c][0] for c in NOMS}; R={c:META[c][1] for c in NOMS}
PACK={c for c in CAND if E[c] in ('0','K')}
# regroupement des lignes par ensemble requis
grp=collections.defaultdict(lambda:{'w':0.0,'raw':0.0,'sqrt':0.0,'bin':0.0,'n':0})
for r in nc:
    g=grp[Req(r)]; g['w']+=r['w']; g['n']+=1
    for t,f in TR.items(): g[t]+=r['w']*f(r['u'])
def gains(c):
    iso={'w':0,'raw':0,'sqrt':0,'bin':0}; pk={'w':0,'raw':0,'sqrt':0,'bin':0}
    base=PACK if c in PACK else PACK|{c}
    for B,g in grp.items():
        if c in B:
            if B=={c} or B==frozenset({c}):
                for k in iso: iso[k]+=g[k]
            if B<=base:
                for k in pk: pk[k]+=g[k]
    return iso,pk
G={c:gains(c) for c in CAND}
FE={'A':{'0':1.0,'K':0.7,'1':0.5,'2':0.1,'H':0,'J':0},'B':{'0':1.0,'K':1.0,'1':1.0,'2':1.0,'H':1.0,'J':1.0},'C':{'0':1.0,'K':0.5,'1':0.25,'2':0.0,'H':0,'J':0}}
FR={'A':{0:1.0,1:1.0,2:1.0},'B':{0:1.0,1:0.75,2:0.5},'C':{0:1.0,1:0.5,2:0.25}}
FC={'A':{'F':1,'W':1,'O':1},'B':{'F':1,'W':0.8,'O':0.5},'C':{'F':1,'W':0.6,'O':0.3}}
def score(c,alpha,tr,basis,es,rs,cs='B'):
    iso,pk=G[c]; g=(iso if basis=='iso' else pk)
    sl=g['w']/NC_LINES; su=g[tr]/NC_U[tr]
    return (alpha*sl+(1-alpha)*su)*FE[es][E[c]]*FR[rs][R[c]]*FC[cs][CLOTURE[c]]
def classement(alpha,tr,basis,es,rs,cs='B'):
    sc={c:score(c,alpha,tr,basis,es,rs,cs) for c in CAND}
    ordre=sorted(CAND,key=lambda c:-sc[c])
    return ordre,sc
DEF=(0.5,'sqrt','pack','A','B','B')
ordre,sc=classement(*DEF)
print('CLASSEMENT PAR DÉFAUT (alpha=.5, sqrt, gain en paquet, E=A, R=B)')
for i,c in enumerate(ordre[:25]):
    iso,pk=G[c]
    print(i+1,c.ljust(4),NOMS[c][:55].ljust(55),'E',E[c],'R',R[c],'iso',round(iso['w']),'paquet',round(pk['w']),'u_iso(sqrt)',round(iso['sqrt']),'u_paq',round(pk['sqrt']),'score',round(sc[c]*1000,2))
# sensibilité
combos=list(itertools.product((0,0.25,0.5,0.75,1),('raw','sqrt','bin'),('iso','pack'),('A','B','C'),('A','B','C'),('A','B','C')))
rk=collections.defaultdict(list); top8=collections.Counter(); top5=collections.Counter()
for cb in combos:
    o,s=classement(*cb)
    for i,c in enumerate(o): rk[c].append(i+1)
    for c in o[:8]: top8[c]+=1
    for c in o[:5]: top5[c]+=1
print(len(combos),'pondérations')
sens=[]
for c in sorted(CAND,key=lambda c:statistics.median(rk[c])):
    sens.append(dict(code=c,nom=NOMS[c],E=E[c],R=R[c],rang_median=statistics.median(rk[c]),rang_min=min(rk[c]),rang_max=max(rk[c]),freq_top8=round(top8[c]/len(combos),3),freq_top5=round(top5[c]/len(combos),3)))
for d in sens[:22]: print(d['code'].ljust(4),NOMS[d['code']][:50].ljust(50),d['rang_median'],d['rang_min'],d['rang_max'],d['freq_top8'])
# restreint aux constructions exprimables tel quel (E0/K) : la sensibilité sans la dimension expressivité est trompeuse
pickle.dump((G,sens,ordre,sc,combos),open('rang.pkl','wb'))
# lexicographique : (classe d'expressivité) puis gain en paquet mixte
def lex_key(c):
    cls={'0':0,'K':0,'1':1,'2':2}[E[c]]
    iso,pk=G[c]
    return (cls, -(0.5*pk['w']/NC_LINES+0.5*pk['sqrt']/NC_U['sqrt']))
lex=sorted(CAND,key=lex_key)
print('LEXICOGRAPHIQUE')
for i,c in enumerate(lex[:14]): print(i+1,c,NOMS[c][:55],E[c],round(G[c][1]['w']))
pickle.dump(lex,open('lex.pkl','wb'))
