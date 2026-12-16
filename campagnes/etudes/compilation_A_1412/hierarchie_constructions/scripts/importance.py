# Indicateurs d'importance iconographique par construction : profondeur moyenne, part de notations employées dans le corpus (partition dev).
import sys, os, csv, pickle, statistics
sys.path.insert(0,'.')
import rang as RG
par,D=pickle.load(open('profondeur.pkl','rb'))
use=RG.use
out=sys.argv[1]
res=[]
allnc={r['n'] for r in RG.nc}
for c in RG.CAND+['V']:
    L=[r for r in RG.nc if c in RG.Req(r)]
    ns={r['n'] for r in L}
    dep=[D.get(n,0) for n in ns]
    used=[n for n in ns if use.get(n,0)>0]
    res.append(dict(code=c,notations=len(ns),profondeur_moyenne=round(statistics.mean(dep),2) if dep else '',profondeur_mediane=statistics.median(dep) if dep else '',notations_employees=len(used),part_employees=round(len(used)/len(ns),3),occurrences_dev=sum(use.get(n,0) for n in ns),occ_par_notation_employee=round(sum(use.get(n,0) for n in ns)/max(1,len(used)),1)))
tot_used=sum(1 for n in allnc if use.get(n,0)>0)
res.sort(key=lambda d:-d['occurrences_dev'])
with open(os.path.join(out,'importance.csv'),'w',newline='',encoding='utf-8') as f:
    w=csv.DictWriter(f,fieldnames=list(res[0].keys()),delimiter=';'); w.writeheader(); w.writerows(res)
print('notations avec ligne non compilée',len(allnc),'dont employées',tot_used)
allN=set(RG.use)|set(r['n'] for r in RG.rows)
print('profondeur moyenne toutes notations',round(statistics.mean(D.get(n,0) for n in {r['n'] for r in RG.rows}),2))
for d in res[:12]: print(d)
# extrêmes alpha
for a in (0,1):
    o,s=RG.classement(a,'sqrt','pack','A','B','B'); print('alpha',a,o[:8])
    o,s=RG.classement(a,'raw','pack','A','B','B'); print('alpha',a,'raw',o[:8])
