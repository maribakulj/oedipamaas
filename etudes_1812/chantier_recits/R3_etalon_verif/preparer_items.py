"""Prépare la vérification à l'aveugle des entrées d'étalon à annotation unique (origine auditeur),
mêlées à 30 entrées témoins C+D, sans origine, liste ni justification. Graine fixe."""
import json,random,hashlib
E='/home/user/scratch/semantic-auditor_recits_etalon/etalon_adjuge.jsonl'
rng=random.Random(20261218)
items=[];cles=[];temoins=[]
for l in open(E,encoding='utf-8'):
    d=json.loads(l)
    for liste in ('codes_figure','codes_interdits_figure'):
        for e in d[liste]:
            it={'cas':d['cas'],'notation':e['notation'],'libelle_en':e.get('libelle_en')}
            k={'cas':d['cas'],'notation':e['notation'],'liste':liste,'origine':e['origine'],'erreur':e.get('erreur'),'certitude':e.get('certitude')}
            if e['origine']=='auditeur': items.append(it);cles.append(k)
            elif e['origine']=='C+D': temoins.append((it,k))
rng.shuffle(temoins)
for it,k in temoins[:30]: items.append(it);cles.append(k)
ordre=list(range(len(items)));rng.shuffle(ordre)
with open('items.jsonl','w',encoding='utf-8') as f, open('cles_SCELLEES.jsonl','w',encoding='utf-8') as g:
    for n,i in enumerate(ordre):
        f.write(json.dumps({'item':f'v{n:03d}',**items[i]},ensure_ascii=False)+'\n')
        g.write(json.dumps({'item':f'v{n:03d}',**cles[i]},ensure_ascii=False)+'\n')
print(len(items),'items dont témoins',min(30,len(temoins)))
