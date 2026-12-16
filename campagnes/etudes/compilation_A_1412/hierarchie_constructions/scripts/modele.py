# Poids des lignes (gain attendu pour les lignes non lues par conception) et ensemble latent de blocages.
import sys, pickle, re, collections
sys.path.insert(0,'.')
from classif import *
rows=pickle.load(open('lignes.pkl','rb')); lib=lire_lib()
use,modes,nworks=pickle.load(open('usage.pkl','rb'))
S_PAR_CONCEPTION={'S1','S2','S3','S5'}     # non lues : aucune raison de lecture n'a pu être produite
def traits(r):
    lab=r['lab']; L0=hors_paren(lab)
    dash=' - ' in L0; tilde=' ~ ' in L0
    lab2=re.sub(r'\((\.\.\.|with NAME|avec NOM|with [A-Z ]+|avec [A-ZÉ ]+)\)','',lab)
    par='(' in lab2
    nt=len(lab.split())
    nb=0 if nt<=3 else 1 if nt<=8 else 2 if nt<=16 else 3
    ps=lib.get((r['n'],r['l']),[])
    verb=any(w['pos']=='VERB' for p in ps if p['i']==1 for s in p['s'] for w in s)
    return dash,tilde,par,nb,verb
strat=collections.defaultdict(lambda:[0,0])
for r in rows:
    r['tr']=traits(r)
    if r['B'] and (r['B']&{'S1','S2','S3','S4','S5'}): continue
    dash,tilde,par,nb,verb=r['tr']
    if dash or tilde: continue
    k=(r['ty'],par,nb,verb)
    clean=(r['st']=='compilee') or not (r['B']-VOISINAGE)
    strat[k][0]+=1; strat[k][1]+=1 if clean else 0
def p0(r):
    dash,tilde,par,nb,verb=r['tr']
    ty=r['ty'] if r['ty'] in ('classe','scene','gabarit','individu','recit','genre') else 'classe'
    for k in ((ty,par,nb,verb),(ty,par,nb,None),(ty,None,None,None)):
        if k[3] is None and k[1] is not None:
            n=sum(v[0] for kk,v in strat.items() if kk[0]==k[0] and kk[1]==k[1] and kk[2]==k[2]); c=sum(v[1] for kk,v in strat.items() if kk[0]==k[0] and kk[1]==k[1] and kk[2]==k[2])
        elif k[1] is None:
            n=sum(v[0] for kk,v in strat.items() if kk[0]==k[0]); c=sum(v[1] for kk,v in strat.items() if kk[0]==k[0])
        else: n,c=strat[k]
        if n>=30: return c/n, n
    return 0.0,0
labs=lire_labels()
for r in rows:
    if 'A1' in r['B']:
        sub=classe_aspect_en(labs[(r['n'],'en')])
        r['B']=(r['B']-{'A1'})|{sub}
for r in rows:
    r['w']=1.0; r['Bfull']=set(r['B']); r['latent']=set()
    if r['st']!='compilee' and (r['B']&S_PAR_CONCEPTION) and len(r['B']-VOISINAGE)==1:
        dash,tilde,par,nb,verb=r['tr']
        p,n=p0(r)
        lat=set()
        if dash: lat.add(classe_aspect_en(labs[(r['n'],'en')]))
        if tilde: lat.add('A2')
        r['latent']=lat; r['Bfull']=set(r['B'])|lat; r['w']=p; r['wn']=n
pickle.dump(rows,open('lignes2.pkl','wb'))
sl=[r for r in rows if r['B']&S_PAR_CONCEPTION and r['st']!='compilee']
for c in ('S1','S2','S3','S5'):
    L=[r for r in sl if c in r['B']]
    print(c,len(L),'poids total (attendu, toutes constructions latentes levées)',round(sum(r['w'] for r in L),1),'avec latent A1/A2 :',sum(1 for r in L if r['latent']),'sans latent:',sum(1 for r in L if not r['latent']),'attendu sans latent',round(sum(r['w'] for r in L if not r['latent']),1))
print({k:(v[0],round(v[1]/v[0],3)) for k,v in sorted(strat.items(),key=lambda x:-x[1][0])[:12]})
