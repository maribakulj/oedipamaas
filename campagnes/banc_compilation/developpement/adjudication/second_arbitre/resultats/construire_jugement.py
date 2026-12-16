import json, glob, random, unicodedata, os, sys
S=sys.argv[1]
R='/home/user/donnees/banc_compilation/developpement/adjudication'
SA=R+'/second_arbitre'
def norm(s): return " ".join(unicodedata.normalize("NFC", s or "").split())
d=json.load(open(S+'/comparaison.json'))
ind=[x for x in d['desaccords'] if x['statut_retenue']=='indetermine']
premiers={}
for f in glob.glob(R+'/arbitrage/lot_*/decisions/*.json'):
    j=json.load(open(f)); premiers.setdefault((j['unite']['notation'],j['unite']['langue']),[]).append(j)
rng=random.Random(20261216)
cle={}; out=[]
for x in ind:
    u=x['id_anonyme']; sec=None
    for k in ('S1','S2','S3'):
        p=f'{SA}/arbitres/{k}/decisions/{u}.json'
        if os.path.exists(p): sec=json.load(open(p))
    fs=premiers[(x['notation'],x['langue'])]; assert len(fs)==1,(u,len(fs))
    p1=fs[0]['points'][x['indice_point']]
    cands=[pt for pt in sec['points']
           if pt['point']==p1['point'] and norm(pt['valeur_X'])==norm(p1['valeur_X']) and norm(pt['valeur_Y'])==norm(p1['valeur_Y'])]
    assert len(cands)>=1,(u,x['indice_point'])
    if len(cands)>1: print('plusieurs', u, x['indice_point'])
    p2=cands[0]
    t=lambda p: p['valeur_premiere'] if p['retenue']=='premiere' else p['decision']
    lect=[('premier',t(p1)),('second',t(p2))]; rng.shuffle(lect)
    cle[x['cle_jugement']]={'A':lect[0][0],'B':lect[1][0]}
    feuille=open(f'{SA}/paquets/{u}/feuille.md',encoding='utf-8').read()
    out.append(f"\n\n========== Cas {x['cle_jugement']} ==========\n\n### Feuille de l'unité\n\n{feuille}\n\n### Point `{p1['point']}`\n\n- Valeur de X : {p1['valeur_X']}\n- Valeur de Y : {p1['valeur_Y']}\n\n### Lecture A\n\n{lect[0][1]}\n\n### Lecture B\n\n{lect[1][1]}\n")
open(S+'/jugement/CAS.md','w',encoding='utf-8').write(f"# {len(ind)} cas à juger\n"+''.join(out))
json.dump(cle,open(S+'/prive/cle.json','w'),indent=1)
print(len(ind))
