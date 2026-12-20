import json, random, collections
C='/home/user/donnees/campagnes_1912/c5_ablations/'
cle=json.load(open(C+'echantillon/cle.json')); ref=json.load(open(C+'reference.json')); reemp=json.load(open(C+'echantillon/reemplois.json'))
el=[dict(c,rep=ref[i]['reponse']) for i,c in cle.items()]+[dict(r,rep=r['reponse']) for r in reemp]
cells=collections.defaultdict(lambda:[0,0,0])  # j,f,N-comparable estimated
for e in el:
    if e['langue']=='fr' and e['signature'][0]=='1' and e['comparable'] and e['rep']!='indecidable':
        c=cells[e['cellule']]; c[0]+= e['rep']=='juste'; c[1]+= e['rep']=='fausse'; c[2]=e['N_cellule']
# cellules: p_c ~ Beta(.5+j, .5+f) ; total justes = sum N_c p_c ; fausses = N_c (1-p_c)  (N de cellule : E0 fr, comparable approx = N cellule)
rng=random.Random(1); out=[]
for _ in range(20000):
    J=F=0
    for k,(j,f,N) in cells.items():
        p=rng.betavariate(.5+j,.5+f); J+=N*p; F+=N*(1-p)
    out.append(J/(J+F))
out.sort(); print('Jeffreys par cellule, fr E0: médiane %.4f IC95 [%.4f ; %.4f]'%(out[10000],out[500],out[19500]))
