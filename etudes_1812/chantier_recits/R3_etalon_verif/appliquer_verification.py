"""Applique la règle fixée d'avance (R3_PROTOCOLE § 3 bis, point 3) : une entrée d'origine « auditeur » dont le verdict
du vérificateur (figure / interdit / neutre) diffère passe en certitude basse. Rien d'autre ne change. Calibration sur
les témoins C+D."""
import json,collections
E='/home/user/scratch/semantic-auditor_recits_etalon/etalon_adjuge.jsonl'
cles={d['item']:d for d in map(json.loads,open('cles_SCELLEES.jsonl',encoding='utf-8'))}
ver={d['item']:d for d in map(json.loads,open('verification.jsonl',encoding='utf-8'))}
assert cles.keys()==ver.keys()
attendu={'codes_figure':'figure','codes_interdits_figure':'interdit'}
acc=collections.Counter(); abaisser=set(); detail=[]
for it,k in cles.items():
    v=ver[it]; assert (v['cas'],v['notation'])==(k['cas'],k['notation'])
    ok=v['verdict']==attendu[k['liste']]
    acc[(k['origine'],k['liste'],ok)]+=1
    if k['origine']=='auditeur' and not ok:
        abaisser.add((k['cas'],k['notation'],k['liste'])); detail.append({**k,'verdict_verificateur':v['verdict'],'justification_verificateur':v['justification']})
n=0
with open('etalon_gele.jsonl','w',encoding='utf-8') as f:
    for l in open(E,encoding='utf-8'):
        d=json.loads(l)
        for liste in attendu:
            for e in d[liste]:
                if (d['cas'],e['notation'],liste) in abaisser:
                    e['certitude_avant_verification']=e['certitude']; e['certitude']='basse'; e['abaisse_par_verification']=True; n+=1
        f.write(json.dumps(d,ensure_ascii=False)+'\n')
with open('abaissees.jsonl','w',encoding='utf-8') as f:
    for x in detail: f.write(json.dumps(x,ensure_ascii=False)+'\n')
for k in sorted(acc): print(k,acc[k])
for o in ('auditeur','C+D'):
    t=sum(v for k,v in acc.items() if k[0]==o); a=sum(v for k,v in acc.items() if k[0]==o and k[2])
    print(f'{o}: accord {a}/{t} = {a/t:.3f}')
print('entrées abaissées :',n)
