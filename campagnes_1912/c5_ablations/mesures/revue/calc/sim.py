import importlib.util, json, random, sys, collections
S='/home/user/donnees/campagnes_1912/c5_ablations/scripts/'
spec=importlib.util.spec_from_file_location('t',S+'02_tirage.py'); t=importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
pop=[json.loads(l) for l in open('/home/user/donnees/campagnes_1912/c5_ablations/echantillon/population.jsonl')]
rng=random.Random(11)
key=lambda p:(p['langue'],p['fiche'],p['type_de_texte'],p['notation'])
# vérité synthétique : y dépend de la classe/strate/filtre, et est corrélée par texte
tx={}
def y_of(p):
    base={'S1':0.45,'S2':0.012}[p['strate']]
    if p['classe']=='gagne': base*=1.5
    if p['classe']=='perdu': base*=0.2
    if p['a_pref_rang']: base*=1.5
    if p['a_lex']: base*=0.7
    return 1 if rng.random()<min(base,1) else 0
Y={key(p):y_of(p) for p in pop}
doms={
 'E0 fr comp':lambda p:p['langue']=='fr' and p['signature'][0]=='1' and p['comparable'],
 'E3 fr':lambda p:p['langue']=='fr' and p['signature'][3]=='1',
 'E7 fr':lambda p:p['langue']=='fr' and p['signature'][7]=='1',
 'E0 en':lambda p:p['langue']=='en' and p['signature'][0]=='1',
 'E7 en':lambda p:p['langue']=='en' and p['signature'][7]=='1',
 'A-pref-rang fr':lambda p:p['langue']=='fr' and p['signature'][7]=='1' and bool(p['a_pref_rang']),
 'A-lex fr':lambda p:p['langue']=='fr' and p['signature'][7]=='1' and bool(p['a_lex']),
 'A-pref-hist en':lambda p:p['langue']=='en' and p['signature'][7]=='1' and bool(p['a_pref_historique']),
 'retires E5->E6 fr':lambda p:p['langue']=='fr' and p['signature'][5]=='1' and p['signature'][6]=='0',
 'ajoutes E5->E6 fr':lambda p:p['langue']=='fr' and p['signature'][5]=='0' and p['signature'][6]=='1',
}
truth={k:(sum(Y[key(p)] for p in pop if f(p)), sum(1 for p in pop if f(p))) for k,f in doms.items()}
R=int(sys.argv[1]); acc={k:[0.0,0.0,[]] for k in doms}
for r in range(R):
    t1,_,_,_=t.phase1(pop,graine=1000+r)
    tir,_=t.complement(pop,t1,graine='x%d'%r)
    for k,f in doms.items():
        J=N=0.0
        for e in tir:
            if f(e):
                J+=e['poids']*Y[key(e)]; N+=e['poids']
        acc[k][0]+=J; acc[k][1]+=N
        acc[k][2].append(J)
for k in doms:
    Jt,Nt=truth[k]; mJ=acc[k][0]/R; mN=acc[k][1]/R
    v=acc[k][2]; sd=(sum((x-mJ)**2 for x in v)/(R-1))**.5
    print('%-20s J vrai %8.1f  J moyen %8.1f (se %6.1f, z=%5.2f) | N vrai %8d N moyen %9.1f'%(k,Jt,mJ,sd/R**.5,(mJ-Jt)/(sd/R**.5+1e-12),Nt,mN))
