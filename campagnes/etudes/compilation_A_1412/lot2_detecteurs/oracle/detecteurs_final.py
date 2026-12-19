# Conditions de surface proposées (diagnostic) : G, A, T, C. Lecture seule ; sortie dans ce brouillon.
import re, csv, sys, collections
D='/home/user/donnees/etudes/compilation_A_1412/lot1_adjudication/motifs_masques/'
tok={}; lib={}
for l in open('tokens.tsv',encoding='utf-8'):
    n,lg,lb,ts=l.rstrip('\n').split('\t'); lib[(n,lg)]=lb
    d={}
    for t in ts.split(' ; '):
        if t:
            pid,f,le,pos,h,dep=t.split('|'); d[pid]=dict(f=f,le=le,pos=pos,h=h,dep=dep)
    tok[(n,lg)]=d
GEN={'de',"d'",'du','des','of','d’'}
APPOS={'ville','cité','île','mont','montagne','royaume','pays','terre','fleuve','rivière','nom','ordre','mois','city','island','mount','kingdom','land','river','name','order','month'}
def gen_meme(n,lg,q):
    T=tok.get((n,lg),{}); hits=[]
    for a,b in re.findall(r"meme\(v\((e_\d+_\d+)\),v\((e_\d+_\d+)\)\)",q):
        pa,ia=a.split('_')[1:]; pb,ib=b.split('_')[1:]
        if pa!=pb: continue
        i,j=sorted([int(ia),int(ib)])
        btw=[T.get(f'{pa}.{k}') for k in range(i+1,j)]
        if any(t is None or t['pos']=='PUNCT' for t in btw): continue
        k=j-1; w=None
        while k>i:
            t=T[f'{pa}.{k}']
            if (t['pos']=='DET' and t['f'].lower() not in ('du','des')) or t['pos'] in ('ADJ','NUM'): k-=1; continue
            w=t['f'].lower(); break
        if w not in GEN: continue
        if T[f'{pa}.{i}']['le'].lower() in APPOS or T[f'{pa}.{i}']['f'].lower() in APPOS: continue
        vx,vy=(a,b)
        if re.search(rf"(relation|role)\(v\({vx}\),[^()]*,v\({vy}\)\)|(relation|role)\(v\({vy}\),[^()]*,v\({vx}\)\)",q): continue
        hits.append(f"{T[f'{pa}.{i}']['f']}={T[f'{pa}.{j}']['f']}")
    return hits
CORPS={'main','mains','cou','tête','bras','épaule','épaules','pied','pieds','dos','hand','hands','neck','head','arm','arms','shoulder','shoulders','foot','feet','back'}
def absolue(n,lg,q,corps=True):
    T=tok.get((n,lg),{}); hits=[]
    for a,b in re.findall(r"meme\(v\((e_\d+_\d+)\),v\((e_\d+_\d+)\)\)",q):
        pa,ia=a.split('_')[1:]; pb,ib=b.split('_')[1:]
        if pa!=pb: continue
        i,j=sorted([int(ia),int(ib)])
        k=j-1
        while k>i and T[f'{pa}.{k}']['pos']=='DET': k-=1
        if k<=i or T[f'{pa}.{k}']['f']!=',': continue
        # Y a un dépendant nominal introduit par à/au/aux/in (préposition de la partie du corps)
        for pid,t in T.items():
            if t['h']==str(j) and pid.split('.')[0]==pa and t['pos'] in ('NOUN','PROPN'):
                cases=[u['f'].lower() for p2,u in T.items() if p2.split('.')[0]==pa and u['h']==pid.split('.')[1] and u['dep']=='case']
                if any(c in ('à','au','aux','in') for c in cases) and (not corps or t['f'].lower() in CORPS):
                    hits.append(f"{T[f'{pa}.{i}']['f']}={T[f'{pa}.{j}']['f']} [{t['f']}]")
    return hits
TFR={'après','avant','pendant','durant','lors','depuis',"jusqu'",'jusqu','jusque'}
TEN_SUR={'after','during','while','since','until'}
def temporel(n,lg,q):
    T=tok.get((n,lg),{})
    rels={r.lower() for r in re.findall(r"relation\([^,]*\),'?([^',]*)'?,",q)}
    mots=[t['f'].lower() for t in T.values() if t['pos'] in ('ADP','SCONJ','ADV') and t['dep'] in ('case','mark','conj','fixed','advmod')]
    if lg=='fr':
        perdus=[m for m in mots if m in TFR and m not in rels]
    else:
        perdus=[m for m in mots if m in TEN_SUR and m not in rels]
        if 'before' in mots and 'before' not in rels:
            autre=tok.get((n,'fr'),{})
            if any(t['f'].lower() in ('avant','après') and t['pos']=='ADP' for t in autre.values()):
                perdus.append('before')
    return perdus
def contre(n,lg,q,etroit=True):
    hits=[]
    for x,r,y in re.findall(r"relation\(v\(([a-z_0-9]+)\),'?(against|contre)'?,v\(([a-z_0-9]+)\)\)",q):
        if re.search(rf"evenement\(v\({x}\),",q): continue
        if etroit and re.search(rf"type\(v\({x}\),",q): continue
        tete=re.findall(rf"relation\(v\(([a-z_0-9]+)\),'?(?:of|de|du|des|d\\\\'|\\\\'s)'?,v\({x}\)\)",q)+re.findall(rf"role\(v\(([a-z_0-9]+)\),[a-z_]+,v\({x}\)\)",q)
        if not tete: continue
        if any(re.search(rf"(relation\(v\({h}\),'?(against|contre)'?,v\({y}\)\)|role\(v\({h}\),[a-z_]+,v\({y}\)\))",q) for h in tete): continue
        hits.append(f"{x}->{y} (tete {','.join(tete)})")
    return hits
def lire(f):
    rows=list(csv.reader(open(f,encoding='utf-8'),delimiter='\t',quoting=csv.QUOTE_NONE))
    if rows[0][0]=='notation' or rows[0][0]=='rang':
        h=rows[0]; return [dict(zip(h,r)) for r in rows[1:]]
    return [dict(notation=r[0],langue=r[1],libelle=r[2],Q_s=r[3]) for r in rows]
out=open('retenus_final.tsv','w',encoding='utf-8')
out.write('source\tcondition\tnotation\tlangue\tlibelle\tdetail\n')
comptes=collections.Counter()
for src,f in [('M1',D+'M1_apposition_nom_commun_propre.tsv'),('M1b',D+'M1b_identite_noms_communs.tsv'),
              ('M2',D+'M2_preposition_temporelle_perdue.tsv'),('M3',D+'M3_contre_nom_propre.tsv'),
              ('toutes_compilee',D+'controle_toutes_compilee_drapeaux.tsv')]:
    for d in lire(f):
        n,lg,q=d['notation'],d['langue'],d['Q_s']
        res={'G':gen_meme(n,lg,q),'A':absolue(n,lg,q),'A_sans_liste':absolue(n,lg,q,False),'T':temporel(n,lg,q),
             'C_etroite':contre(n,lg,q),'C_large':contre(n,lg,q,False)}
        for c,h in res.items():
            if h:
                comptes[(src,c,lg)]+=1
                out.write(f"{src}\t{c}\t{n}\t{lg}\t{d['libelle']}\t{'; '.join(h)}\n")
        if any(res[c] for c in ('G','A','T','C_etroite')):
            comptes[(src,'union_G_A_T_Cetroite',lg)]+=1
for k in sorted(comptes): print(*k, comptes[k], sep='\t')
