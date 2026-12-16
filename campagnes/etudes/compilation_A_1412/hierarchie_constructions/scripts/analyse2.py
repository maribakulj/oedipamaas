import sys, pickle, csv, collections, json, math
sys.path.insert(0,'.')
from classif import *
from meta import META, MERGE, NOMS
rows=pickle.load(open('lignes2.pkl','rb'))
use,modes,nworks=pickle.load(open('usage.pkl','rb'))
par,D=pickle.load(open('profondeur.pkl','rb'))
TOT=sum(use.values())
for r in rows:
    r['u']=use.get(r['n'],0); r['div']=r['n'][0]
    r['B']={MERGE.get(b,b) for b in r['B']}; r['Bfull']={MERGE.get(b,b) for b in r['Bfull']}
nc=[r for r in rows if r['st']!='compilee']
CODES=[c for c in NOMS if c!='V']
def Bg(r):
    b=r['Bfull']-VOISINAGE
    return b if b else {'V'}
base_usage_cov=sum(r['u']/2 for r in rows if r['st']=='compilee')
NC_LINES=len(nc); NC_USAGE=sum(r['u']/2 for r in nc)
res={}
for c in CODES:
    L=[r for r in nc if c in r['B']]
    Lfull=[r for r in nc if c in r['Bfull']]
    iso=[r for r in Lfull if Bg(r)=={c}]
    isoV=[r for r in Lfull if r['Bfull']=={c}]
    d=dict(code=c,nom=NOMS[c],E=META[c][0],R=META[c][1],
      lignes=len(L),en=sum(1 for r in L if r['l']=='en'),fr=sum(1 for r in L if r['l']=='fr'),notations=len({r['n'] for r in L}),
      iso_max=len([r for r in L if Bg(r)=={c}]),
      iso_att=round(sum(r['w'] for r in iso),1),
      iso_att_en=round(sum(r['w'] for r in iso if r['l']=='en'),1),iso_att_fr=round(sum(r['w'] for r in iso if r['l']=='fr'),1),
      iso_notations=len({r['n'] for r in iso}),
      iso_strict=round(sum(r['w'] for r in isoV),1),
      multi=len([r for r in L if len(r['B']-VOISINAGE)>=2]),
      perdues=len([r for r in L if r['av']=='compilee']),
      perdues_iso=round(sum(r['w'] for r in iso if r['av']=='compilee'),1),
      usage_bloque=sum(r['u']/2 for r in L), usage_iso=round(sum(r['w']*r['u']/2 for r in iso),1),
      usage_iso_max=sum(r['u']/2 for r in L if Bg(r)=={c}),
      notations_utilisees_iso=len({r['n'] for r in iso if r['u']>0}),
      )
    for dv in '0123456789':
        d['div'+dv]=sum(1 for r in L if r['div']==dv)
    d['types']='; '.join('%s %d'%(k,v) for k,v in collections.Counter(r['ty'] for r in L).most_common(4))
    res[c]=d
# ligne V : voisinage seul
Vseul=[r for r in nc if not (r['Bfull']-VOISINAGE)]
res['V']=dict(code='V',nom='Voisinage seul (aucune raison propre)',lignes=len(Vseul),iso_att=len(Vseul),usage_iso=sum(r['u']/2 for r in Vseul),perdues=len([r for r in Vseul if r['av']=='compilee']))
pickle.dump((res,dict(NC_LINES=NC_LINES,NC_USAGE=NC_USAGE,TOT=TOT,base_usage_cov=base_usage_cov)),open('agg2.pkl','wb'))
print('NC lignes',NC_LINES,'usage nc',NC_USAGE,'cov',base_usage_cov, 'TOT',TOT)
for d in sorted(res.values(),key=lambda x:-x.get('iso_att',0)):
    print(d['code'].ljust(4),d['nom'][:40].ljust(40),d['lignes'],d.get('notations'),'iso_max',d.get('iso_max'),'iso_att',d['iso_att'],'usage_iso',d['usage_iso'],'multi',d.get('multi'),'perd',d['perdues'],d.get('perdues_iso'))
