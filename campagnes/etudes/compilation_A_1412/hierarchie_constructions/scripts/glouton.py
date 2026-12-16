import sys, pickle, collections, csv, itertools
sys.path.insert(0,'.')
from classif import *
from meta import META, MERGE, NOMS
rows=pickle.load(open('lignes2.pkl','rb'))
use,modes,nworks=pickle.load(open('usage.pkl','rb'))
res,tot=pickle.load(open('agg2.pkl','rb'))
NC_LINES=tot['NC_LINES']; NC_USAGE=tot['NC_USAGE']
for r in rows:
    r['u']=use.get(r['n'],0)
    r['B']={MERGE.get(b,b) for b in r['B']}; r['Bfull']={MERGE.get(b,b) for b in r['Bfull']}
nc=[r for r in rows if r['st']!='compilee']
def Bg(r):
    b=r['Bfull']-VOISINAGE
    return frozenset(b) if b else frozenset({'V'})
# regrouper les lignes par ensemble requis
grp=collections.defaultdict(lambda:[0.0,0.0,0,0.0])
for r in nc:
    g=grp[Bg(r)]
    g[0]+=r['w']; g[1]+=r['w']*r['u']/2; g[2]+=1
    if r['av']=='compilee': g[3]+=r['w']
print('ensembles distincts',len(grp))
EM={c:META[c][0] for c in NOMS}; EM['V']='J'
def candidats(pol):
    ok={'P0':{'0','K','J'},'P1':{'0','K','1','J'},'P2':{'0','K','1','2','J'}}[pol]
    return [c for c in EM if EM[c] in ok and c not in ('V1','V2')]
def glouton(pol, crit, k=30):
    sup=set(); ordre=[]; cum=[0.0,0.0,0.0]
    cands=candidats(pol)
    for step in range(k):
        best=None
        for c in cands:
            if c in sup: continue
            s2=sup|{c}
            dl=du=dp=0.0
            for B,(wl,wu,n,wp) in grp.items():
                if c in B and B<=s2 and not B<=sup:
                    dl+=wl; du+=wu; dp+=wp
            if crit=='lignes': sc=dl
            elif crit=='usage': sc=du
            else: sc=0.5*dl/NC_LINES+0.5*du/NC_USAGE
            if best is None or sc>best[0]: best=(sc,c,dl,du,dp)
        if best is None or best[2]==0 and best[3]==0 and step>0:
            # pas de gain direct : prendre quand même un candidat qui entre dans le plus d'ensembles ? arrêt
            break
        sup.add(best[1]); cum[0]+=best[2]; cum[1]+=best[3]; cum[2]+=best[4]
        ordre.append((best[1],round(best[2],1),round(best[3],1),round(best[4],1),round(cum[0],1),round(cum[1],1),round(cum[2],1)))
    return ordre
out={}
for pol in ('P0','P1','P2'):
    for crit in ('lignes','usage','melange'):
        out[(pol,crit)]=glouton(pol,crit)
pickle.dump(out,open('glouton.pkl','wb'))
for k,v in out.items():
    print(k)
    for x in v[:14]: print('  ',x)
