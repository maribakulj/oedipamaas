"""Diagnostic de portée de la règle (hors classement) : où les synsets / lemmes de LISTES.md apparaissent-ils dans les preuves ?"""
import json, sys, collections, re
sys.dont_write_bytecode=True; sys.path.insert(0,'/home/user/brouillons/e1')
from terme import parse, C
E1='/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E1'
lm=open(E1+'/LISTES.md',encoding='utf8').read()
bl=[json.loads(b) for b in re.findall(r"```json\n(.*?)\n```",lm,flags=re.S)]
ACC={int(k) for k in {**bl[0]['synsets_verbes'],**bl[0]['synsets_noms']}}
NOMS=bl[1]['noms_evenement']
cnt=collections.Counter(); atoms=collections.Counter(); ex=collections.defaultdict(set)
for l in open(E1+'/sorties/brut.jsonl',encoding='utf8'):
    d=json.loads(l)
    for c in d.get('codes') or []:
        for p in c['satisfaction']['preuves']:
            t=parse(p['terme']); lq=str([v for v in t.args[1] if isinstance(v,C) and v.f=='langues'][0].args[1])
            for j in t.args[4]:
                at=j.args[1]; ap=j.args[2]
                if not isinstance(ap,C) or ap.f!='appui': continue
                atoms[at.f if isinstance(at,C) else 'x']+=1
                lien=ap.args[3]
                chs=[]
                if isinstance(lien,C) and lien.f=='chemin': chs=[lien.args[1]]
                elif isinstance(lien,C) and lien.f=='couverture': chs=lien.args[2]
                for ch in chs:
                    ints=[x for x in ch if isinstance(x,int)]
                    if any(x in ACC for x in ints):
                        pos='dernier' if ch[-1] in ACC else ('premier' if ch[0] in ACC else 'milieu')
                        cnt[(at.f,len(ch)>=2,pos)]+=1
                        ex[(at.f,len(ch)>=2,pos)].add((c['notation'],str(at.args[1]) if isinstance(at,C) and len(at.args)>1 else '', str(lien.args[0]) if isinstance(lien,C) else ''))
                if isinstance(at,C) and at.f=='type' and isinstance(at.args[1],str) and str(at.args[1]) in NOMS.get(lq,[]):
                    cnt[('type_nom_liste',lq,type(lien).__name__ if not isinstance(lien,C) else lien.f)]+=1
print(atoms)
for k,v in sorted(cnt.items(),key=str): print(k,v, sorted(ex[k])[:6])
