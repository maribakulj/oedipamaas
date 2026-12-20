import json, collections, sys
C='/home/user/donnees/campagnes_1912/c5_ablations/'
cle=json.load(open(C+'echantillon/cle.json'))
ref=json.load(open(C+'reference.json'))
reemp=json.load(open(C+'echantillon/reemplois.json'))
pop=[json.loads(l) for l in open(C+'echantillon/population.jsonl')]
man=json.load(open(C+'echantillon/manifeste.json'))
tir=json.load(open(C+'echantillon/tirage.json'))
# 1) population par cellule recalculée indépendamment
def mot(p):
    pr=1 if p['a_pref_rang'] else 0
    return 'pr%dlx%d'%(pr,1 if p['a_lex'] else 0) if p['langue']=='fr' else 'pr%d'%pr
N=collections.Counter()
for p in pop:
    if p['classe']=='commun': c='|'.join((p['langue'],'commun',p['strate'],p['signature'],mot(p)))
    else: c='|'.join((p['langue'],p['classe'],p['strate'],p['signature']))
    N[c]+=1
n=collections.Counter(); 
for t in tir['tirage']: n[t['cellule']]+=1
bad=0
for t in tir['tirage']:
    if abs(t['poids']-N[t['cellule']]/n[t['cellule']])>1e-9 or t['N_cellule']!=N[t['cellule']]: bad+=1
print('poids incorrects',bad,'cellules',len(N),'avec echantillon',len(n), 'sans',[c for c in N if c not in n])
# poids =1 ?
print('cellules prises entières',[c for c in N if n[c]==N[c]])
# 2) HT: domaine par état
el=[]
for i,c in cle.items():
    el.append(dict(c,rep=ref[i]['reponse'] if isinstance(ref[i],dict) else ref[i]))
for r in reemp: el.append(dict(r,rep=r['reponse']))
def est(pred):
    J=F=I=0;
    for e in el:
        if pred(e):
            w=e['poids']
            if e['rep']=='juste':J+=w
            elif e['rep']=='fausse':F+=w
            else:I+=w
    return J,F,I
for lg,comp in (('fr',True),('en',False)):
    for k in range(8):
        J,F,I=est(lambda e:e['langue']==lg and e['signature'][k]=='1' and (not comp or e['comparable']))
        V=sum(1 for p in pop if p['langue']==lg and p['signature'][k]=='1' and (not comp or p['comparable']))
        print(lg,'E%d'%k,'P=%.4f'%(J/(J+F)),'J=%.1f F=%.1f I=%.1f  Nest=%.1f V=%d'%(J,F,I,J+F+I,V))
print('---- E0 fr par S et sous-cellule (comparable)')
for S in ('S1','S2'):
    J,F,I=est(lambda e:e['langue']=='fr' and e['signature'][0]=='1' and e['comparable'] and e['strate']==S)
    nj=sum(1 for e in el if e['langue']=='fr' and e['signature'][0]=='1' and e['comparable'] and e['strate']==S and e['rep']=='juste')
    nf=sum(1 for e in el if e['langue']=='fr' and e['signature'][0]=='1' and e['comparable'] and e['strate']==S and e['rep']=='fausse')
    V=sum(1 for p in pop if p['langue']=='fr' and p['signature'][0]=='1' and p['comparable'] and p['strate']==S)
    print(S,'P=%.4f'%(J/(J+F)),'J=%.1f F=%.1f V=%d'%(J,F,V),'ech juste/fausse',nj,nf)
cells=collections.defaultdict(lambda:[0,0,0,0])
for e in el:
    if e['langue']=='fr' and e['signature'][0]=='1' and e['classe']=='commun':
        r=cells[e['cellule']]; r[0]+=1; r[1]+= e['rep']=='juste'; r[2]+=e['rep']=='indecidable'; r[3]+= (not e['comparable'])
for k,v in sorted(cells.items()): print(k,'n=%d juste=%d indec=%d noncomparable=%d'%tuple(v),'N=',N[k],'w=%.1f'%(N[k]/v[0]))
