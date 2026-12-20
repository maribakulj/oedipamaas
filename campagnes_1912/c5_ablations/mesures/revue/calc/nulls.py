import json
C='/home/user/donnees/campagnes_1912/c5_ablations/'
cle=json.load(open(C+'echantillon/cle.json')); ref=json.load(open(C+'reference.json')); reemp=json.load(open(C+'echantillon/reemplois.json'))
el=[dict(c,rep=ref[i]['reponse']) for i,c in cle.items()]+[dict(r,rep=r['reponse']) for r in reemp]
pop=[json.loads(l) for l in open(C+'echantillon/population.jsonl')]
def run(lg,comp,field,nullval):
    J=F=0
    for e in el:
        if e['langue']!=lg or e['signature'][7]!='1' or (comp and not e['comparable']): continue
        v=e[field]
        v=nullval if v is None else bool(v)
        if not v: continue
        if e['rep']=='juste': J+=e['poids']
        elif e['rep']=='fausse': F+=e['poids']
    V=sum(1 for p in pop if p['langue']==lg and p['signature'][7]=='1' and (not comp or p['comparable']) and (nullval if p[field] is None else bool(p[field])))
    return J/(J+F) if J+F else None,V,J
for lg,comp,fields in (('fr',True,('a_lex','a_pref_rang','a_pref_historique')),('en',False,('a_pref_rang','a_pref_historique'))):
    for f in fields:
        print(lg,f,'null=faux: P=%.4f V=%d J=%.1f'%run(lg,comp,f,False),' | null=vrai (lecture littérale, vacuité): P=%.4f V=%d J=%.1f'%run(lg,comp,f,True))
