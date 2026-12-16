import sys,json,itertools; sys.path.insert(0,'.')
from typologie2 import *
from bilan_cf import charge_cf, CONC
res,P=charger('c4')
D=json.load(open('typologie_definitions.json'))
# regénère les familles avec la table à jour
import typologie2
for i,d in D.items():
    d['familles']=sorted({typologie2.famille(t) for t in d['types']})
json.dump(D,open('typologie_definitions.json','w'),ensure_ascii=False,indent=1)
pairs_def=collections.defaultdict(collections.Counter)
for p in P: pairs_def[p['k'][0]][p['langue']]+=1
print("défs non compilées",len(D),"paires fr/en dans ces défs",sum(pairs_def[i]['fr'] for i in D),sum(pairs_def[i]['en'] for i in D))
fams=sorted({f for d in D.values() for f in d['familles']})
def cnt(ids): return (len(ids),sum(D[i]['fr'] for i in ids),sum(D[i]['en'] for i in ids))
print("\nFAMILLES : au moins / seul (défs, fr, en)")
for f in fams:
    al=[i for i,d in D.items() if f in d['familles']]; se=[i for i in al if len(D[i]['familles'])==1]
    print(f, cnt(al), cnt(se))
print("\nTYPES FINS")
tf=sorted({t for d in D.values() for t in d['types']})
for t in tf:
    al=[i for i,d in D.items() if t in d['types']]; se=[i for i in al if len(D[i]['types'])==1]
    print(t, cnt(al), cnt(se))
# plus fine: seul-type fin ; seul famille
# glouton : familles à lever pour faire passer des définitions à compilée
print("\nGLOUTON (familles levées cumulativement)")
lev=set(); rest=dict(D)
while rest:
    best=None
    for f in fams:
        if f in lev: continue
        l2=lev|{f}
        ids=[i for i,d in rest.items() if set(d['familles'])<=l2]
        c=cnt(ids)
        if best is None or (c[1]+c[2])>(best[1][1]+best[1][2]): best=(f,c)
    if best is None: break
    lev.add(best[0]); ids=[i for i,d in D.items() if set(d['familles'])<=lev]
    print(best[0],'cumul défs/fr/en :',cnt(ids))
    if len(lev)==len(fams): break
# couples
print("\nPAIRES de familles (défs, fr, en) rendues compilées :")
res_c=[]
for a,b in itertools.combinations(fams,2):
    ids=[i for i,d in D.items() if set(d['familles'])<={a,b}]
    res_c.append((cnt(ids),a,b))
for c,a,b in sorted(res_c,key=lambda x:-(x[0][1]+x[0][2]))[:6]: print(c,a,'+',b)
# conclusions déjà là (c2, c4) dans les défs non compilées, par famille « seul »
for cid in ('c2','c4'):
    r,PP,cf,st=charge_cf(cid)
    print("\n",cid,"conclusions (etablie ou cond.) dans les défs non compilées, par famille, 'seul'/'au moins' ; (tous réf) / (réf=etablie)")
    for f in fams:
        for nom,flt in (("au moins",lambda i:f in D[i]['familles']),("seul",lambda i:D[i]['familles']==[f])):
            xs=[p for p in PP if p['k'][0] in D and flt(p['k'][0]) and p['st'] in CONC]
            c=collections.Counter((p['langue'],p['ref']=='etablie') for p in xs)
            print(' ',f,nom,{f"{l}:{'ref_etablie' if b else 'autre'}":n for (l,b),n in sorted(c.items())})
