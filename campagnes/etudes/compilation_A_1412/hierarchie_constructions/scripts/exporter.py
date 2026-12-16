# Export des résultats vers le dossier de sortie (CSV). Usage : python3 -I exporter.py DOSSIER_SORTIE
import sys, os, csv, gzip, pickle, collections, itertools, math
sys.path.insert(0,'.')
out=sys.argv[1]
from classif import *
from meta import META, MERGE, NOMS, CLOTURE
import rang as RG          # recalcule le classement (affiche ses sorties)
rows=RG.rows; G=RG.G
agg,tot=pickle.load(open('agg2.pkl','rb'))
glo=pickle.load(open('glouton.pkl','rb'))
def W(name,fields,data):
    with open(os.path.join(out,name),'w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=fields,delimiter=';'); w.writeheader()
        for d in data: w.writerow({k:d.get(k,'') for k in fields})
# 1. table des constructions
cs=[]
for c,d in agg.items():
    m=META.get(c,('','','',''))
    d=dict(d); d['E']=m[0]; d['R']=m[1]; d['cloture']=CLOTURE.get(c,''); d['justification']=m[2] if len(m)>2 else ''; d['arbitrage']=m[3] if len(m)>3 else ''
    if c in G:
        iso,pk=G[c]
        d['gain_iso_lignes']=round(iso['w'],1); d['gain_paquet_lignes']=round(pk['w'],1)
        d['gain_iso_usage_brut']=round(iso['raw'],1); d['gain_paquet_usage_brut']=round(pk['raw'],1)
    cs.append(d)
cs.sort(key=lambda d:-d['lignes'] if d.get('lignes') else 0)
F=['code','nom','E','R','cloture','lignes','en','fr','notations','iso_max','iso_att','iso_att_en','iso_att_fr','iso_notations','multi','gain_iso_lignes','gain_paquet_lignes','perdues','perdues_iso','usage_bloque','usage_iso','gain_iso_usage_brut','gain_paquet_usage_brut']+['div'+x for x in '0123456789']+['types','justification','arbitrage']
W('constructions.csv',F,cs)
# 2. classement par défaut
rk=[]
for i,c in enumerate(RG.ordre):
    iso,pk=G[c]; rk.append(dict(rang=i+1,code=c,nom=NOMS[c],E=RG.E[c],R=RG.R[c],cloture=CLOTURE[c],gain_iso_lignes=round(iso['w']),gain_paquet_lignes=round(pk['w']),usage_iso_sqrt=round(iso['sqrt']),usage_paquet_sqrt=round(pk['sqrt']),score_x1000=round(RG.sc[c]*1000,2)))
W('classement_defaut.csv',list(rk[0].keys()),rk)
W('sensibilite.csv',list(RG.sens[0].keys()),RG.sens)
# 3. lexicographique
lx=[dict(rang=i+1,code=c,nom=NOMS[c],E=RG.E[c],gain_paquet_lignes=round(G[c][1]['w'])) for i,c in enumerate(RG.lex)]
W('classement_lexicographique.csv',list(lx[0].keys()),lx)
# 4. glouton
gl=[]
for (pol,crit),L in glo.items():
    for i,x in enumerate(L): gl.append(dict(politique=pol,critere=crit,etape=i+1,code=x[0],gain_lignes=x[1],gain_usage_brut=x[2],dont_perdues=x[3],cumul_lignes=x[4],cumul_usage_brut=x[5],cumul_perdues=x[6]))
W('glouton.csv',list(gl[0].keys()),gl)
# 5. vue 'perdues' : lignes compilee avant le chantier A et non compilee maintenant
per=[r for r in RG.nc if r['av']=='compilee']
gp=collections.defaultdict(lambda:[0,0.0]); 
for r in per:
    B=RG.Req(r); gp[B][0]+=1; gp[B][1]+=r['u']/2
vp=[]
for c in RG.CAND+['V']:
    L=[r for r in per if c in RG.Req(r)]
    iso=sum(1 for r in per if RG.Req(r)==frozenset({c}))
    base=RG.PACK if c in RG.PACK else RG.PACK|{c}
    pk=sum(n for B,(n,u) in gp.items() if c in B and B<=base)
    if L: vp.append(dict(code=c,nom=NOMS[c],E=META[c][0],R=META[c][1],perdues=len(L),perdues_iso=iso,perdues_paquet=pk,usage_perdues_brut=sum(r['u']/2 for r in L)))
vp.sort(key=lambda d:-d['perdues_paquet'])
W('vue_perdues.csv',list(vp[0].keys()),vp)
# 6. co-blocage : paires
cp=collections.Counter()
for r in RG.nc:
    b=sorted(RG.Req(r)-{'V'})
    for a,c in itertools.combinations(b,2): cp[(a,c)]+=1
W('coblocage_paires.csv',['a','b','lignes'],[dict(a=a,b=b,lignes=n) for (a,b),n in cp.most_common(60)])
# 7. attribution ligne par ligne
with gzip.open(os.path.join(out,'attribution_lignes.tsv.gz'),'wt',encoding='utf-8') as f:
    f.write('notation\tlangue\ttype\tstatut_apres\tstatut_avant\tconstructions_requises\tconstructions_latentes\tpoids_attendu\tusage_dev\tlibelle\n')
    for r in rows:
        if r['st']=='compilee': continue
        f.write('\t'.join([r['n'],r['l'],r['ty'],r['st'],r['av'],','.join(sorted(RG.Req(r))),','.join(sorted(r['latent'])),'%.3f'%r['w'],str(r['u']),r['lab']])+'\n')
print('ok')
