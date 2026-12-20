import json, collections
C='/home/user/donnees/campagnes_1912/c5_ablations/'
cle=json.load(open(C+'echantillon/cle.json')); ref=json.load(open(C+'reference.json'))
dec={d['id']:d for d in json.load(open(C+'annotations/decisions.json'))}
print('decisions',len(dec), list(dec.values())[0].keys())
A={};B={}
for lg in ('fr','en'):
    for r in json.load(open(C+'annotations/%s_A.json'%lg)): A[r['id']]=r
    for r in json.load(open(C+'annotations/%s_B.json'%lg)): B[r['id']]=r
print(len(A),len(B),len(cle), set(A)==set(cle), set(B)==set(cle))
print(list(A.values())[0])
stat=collections.Counter(); ecarts=0; surcharge=0; extra=0
for i in cle:
    a,b=A[i],B[i]
    accord=a['reponse']==b['reponse'] and a.get('specificite')==b.get('specificite')
    if accord:
        exp=(a['reponse'],a.get('specificite')); stat['accord']+=1
        if i in dec: extra+=1
    else:
        d=dec[i]; exp=(d['reponse'],d.get('specificite'))
        if a['reponse']==b['reponse']:
            stat['desaccord_specificite_seulement']+=1
            if d['reponse']!=a['reponse']: surcharge+=1
        else: stat['desaccord_reponse']+=1
    r=ref[i]; 
    if (r['reponse'],r.get('specificite'))!=exp: ecarts+=1
print(stat,'ecarts ref/règle',ecarts,'décision contredisant accord de réponse',surcharge,'décisions pour des accords parfaits (ignorées)',extra, 'décisions inutiles', len(set(dec)-set(cle)))
print(collections.Counter(r['reponse'] for r in ref.values()), collections.Counter(r.get('specificite') for r in ref.values()))
# kappa
def kappa(a,b):
    n=len(a); po=sum(x==y for x,y in zip(a,b))/n; cats=set(a)|set(b)
    pe=sum(a.count(c)/n*b.count(c)/n for c in cats); return (po-pe)/(1-pe), po
for lg in ('fr','en'):
    ids=[i for i in cle if cle[i]['langue']==lg]
    print(lg,kappa([A[i]['reponse'] for i in ids],[B[i]['reponse'] for i in ids]),len(ids))
# direction du désaccord: qui adjuge quoi
c=collections.Counter()
for i in cle:
    if A[i]['reponse']!=B[i]['reponse']: c[(A[i]['reponse'],B[i]['reponse'],dec[i]['reponse'])]+=1
print(c)
