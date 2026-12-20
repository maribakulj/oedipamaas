import json, collections
C='/home/user/donnees/campagnes_1912/c5_ablations/'
cle=json.load(open(C+'echantillon/cle.json')); ref=json.load(open(C+'reference.json')); reemp=json.load(open(C+'echantillon/reemplois.json'))
el=[dict(c,rep=ref[i]['reponse']) for i,c in cle.items()]+[dict(r,rep=r['reponse']) for r in reemp]
cells=collections.defaultdict(lambda:collections.defaultdict(list))
for e in el: cells[e['cellule']][(e['type_de_texte'],e['fiche'])].append(e['rep'])
for k,v in sorted(cells.items()):
    n=sum(len(x) for x in v.values()); 
    rep=collections.Counter(r for x in v.values() for r in x)
    print('%-42s n=%2d textes=%2d max/texte=%2d %s'%(k,n,len(v),max(len(x) for x in v.values()),dict(rep)))
m=json.load(open('../mes/mesures.json'))
print('--- domaines dégénérés ou sans justes')
for lg in m['par_langue']:
  for per,b in m['par_langue'][lg].items():
    def chk(nom,x):
        ic=x['precision_bootstrap']['ic95']
        if x['precision'] is None or ic is None or ic[0]==ic[1] or x['echantillon']['juste']==0 or ic[0]==0.0 or ic[1]==1.0:
            print(lg,per,nom,'P=',x['precision'],'ic=',ic,'ech',x['echantillon'],'V=',x['volume_couples'])
    for e,v in b['etats'].items():
        for t,x in v.items(): chk(e+'|'+t,x)
    for f,x in b['filtres_de_E7'].items():
        chk(f,x)
        for S,y in x['par_S'].items(): chk(f+'|'+S,y)
    for t,x in b['transitions'].items():
        chk(t+' ajoutes',x['ajoutes']); chk(t+' retires',x['retires'])
