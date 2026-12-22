"""Passages français (Nisard 1850) depuis le scan oeuvrescomplte00ovid.
usage: python3 -I build_fr.py DJVU_XML CORRECTIONS_FR.tsv E3_SOURCES SORTIE
Texte = lignes OCR des colonnes françaises, remplacées par les lignes lues sur les images (CORRECTIONS_FR.tsv :
identifiant feuille.colonne.ligne, ligne ; ligne vide = titre courant à ignorer). La transcription Wikisource
(E3_SOURCES) ne sert qu'au calcul des variantes : aucun de ses caractères n'entre dans les passages."""
import re,sys,html,json,glob,difflib,hashlib,statistics
XML,CORR,E3,OUT=sys.argv[1:5]
x=open(XML,encoding='utf-8').read().split('<OBJECT ')[1:]
def page(n):
    o=x[n]; W=int(re.search(r'width="(\d+)"',o).group(1)); H=int(re.search(r'height="(\d+)"',o).group(1))
    L=[]
    for l in re.findall(r'<LINE>(.*?)</LINE>',o,re.S):
        ws=[]
        for c,t in re.findall(r'<WORD coords="([\d,]+)"[^>]*>([^<]*)</WORD>',l):
            c=list(map(int,c.split(','))); ws.append((c[0],c[1],c[2],c[3],html.unescape(t)))
        if ws: L.append(ws)
    return W,H,L
def french(n):
    W,H,L=page(n)
    cols={0:[],1:[]}
    A=[w for ws in L for w in ws if H*0.07<w[1]<H*0.55 or H*0.07<w[3]<H*0.55]
    xs=range(int(W*0.38),int(W*0.66),3)
    nb={g:sum(1 for w in A if w[0]<g<w[2]) for g in xs}; m=min(nb.values()); c_=[g for g in xs if nb[g]==m]; G=c_[len(c_)//2]
    for ws in L:
        parts={0:[],1:[]}
        for w in ws: parts[0 if (w[0]+w[2])/2 < G else 1].append(w)
        for c in (0,1):
            if parts[c]:
                p=parts[c]; top=min(min(w[1],w[3]) for w in p); bot=max(max(w[1],w[3]) for w in p)
                cols[c].append((top,bot,' '.join(w[4] for w in p),min(w[0] for w in p),max(w[2] for w in p)))
    out={}
    for c in (0,1):
        ls=sorted(cols[c])
        def entete(l):
            a=[ch for ch in l[2] if ch.isalpha()]
            return l[0]<H*0.07 and (len(l[2])<=12 or sum(ch.isupper() for ch in a)>0.5*len(a))
        ls=[l for l in ls if not entete(l)]
        k=sum(1 for l in ls if l[1]<=H*0.07)
        # coupure latin : plus grand blanc entre lignes sous 30 % de la page
        cut=len(ls); best=0
        for i in range(1,len(ls)):
            g=ls[i][0]-ls[i-1][1]
            if ls[i][0]>H*0.3 and g>best: best,cut=g,i
        if best<40: cut=len(ls)
        out[c]=(ls[:cut],best,k)
    return W,H,out
PAGES=[291,292,293,305,306,307,319,320,321,337,348,349,350,411,412,413,414,415,456,457,461,527,528,529,530]
C={}
for l in open(CORR,encoding='utf-8'):
    k,t=l.rstrip('\n').split('\t'); assert k not in C,('doublon',k); C[k]=t
L=[]; used=set()
for n in PAGES:
    W,H,o=french(n)
    for c in (0,1):
        ls,g,k0=o[c]; marge=statistics.median(l[3] for l in ls)
        for i,l in enumerate(ls):
            k=f'{n}.{c}.{i-k0}'; t=' '.join(l[2].split())
            if k in C:
                t=C[k]; used.add(k)
                if not t: continue
            L.append((k,t,l[3]-marge,k in C))
assert not set(C)-used, sorted(set(C)-used)
idx={x[0]:i for i,x in enumerate(L)}
def typo(s):
    s=s.replace("'",'’')
    s=re.sub(r'\s+',' ',s)
    s=re.sub(r' +([,.])',r'\1',s)
    s=re.sub(r' *([;:!?])',r' \1',s)
    s=re.sub(r'« *','« ',s); s=re.sub(r' *»',' »',s)
    return s.strip()
# (rang, notation, [(ligne début, amorce, ligne fin, fin)])
B=[(13,'94N32',[('411.0.14','La Renommée','415.0.12','du frère.')]),
   (14,'92C421',[('456.1.25','Le temps coule','457.1.21','interrompues.'),('461.0.15','Tels sont','461.1.28','la brise.')]),
   (15,'97CC6',[('291.0.30','Inachus','293.0.24','vigilants.')]),
   (16,'97C1',[('319.0.22','Au milieu','321.1.30','de son opinion.')]),
   (17,'92B423',[('337.0.8','Ce','337.1.2','cour.')]),
   (18,'96A1821',[('527.1.9','Sous son règne','530.1.18','même amour.')]),
   (19,'92C35211',[('305.0.25','Cependant','307.1.0','parmi eux.')]),
   (20,'94P21',[('348.0.9','Le petit-fils','350.1.-1','roi.')])]
# mots coupés en fin de ligne : trait d'union conservé pour ces composés
PARA={'412.1.8','414.1.23','457.0.26','461.0.27','461.1.8','291.1.25','319.0.31','319.1.18','321.1.22','321.1.25','529.0.15','530.1.5','306.0.17','306.1.22','350.0.13','461.0.15'}
COMPOSES={'avait-il','petit-fils','petits-fils','au-delà','au-dessus','au-dessous','elle-même','lui-même','elles-mêmes','eux-mêmes','vis-à-vis','peut-être','moi-même','toi-même','demi-dieux','garde-t','beau-père','apprends-moi','dit-il','dit-elle','s’écrie-t','crie-t','entr-ouvre','pierre-ponce','s’écria-t','l’aurait-il'}
out={}; hyph=[]
for rg,nota,segs in B:
    paras=[]
    for d,am,f,fin in segs:
        txt=''; prems=True
        for k,t,ind,_ in L[idx[d]:idx[f]+1]:
            if k==d: assert am in t,(k,t,am); t=t[t.rindex(am) if am=='Ce' else t.index(am):]
            if k==f: assert fin in t,(k,t,fin); t=t[:t.index(fin)+len(fin)]
            nouveau = not prems and k in PARA
            if nouveau: paras.append(txt); txt=''
            m=re.search(r'(\S+)-$',txt)
            if m:
                g=m.group(1).lstrip('«(').replace("'",'’'); d2=re.match(r'[^\s,.;:!?»)]+',t).group(0)
                mot=g+'-'+d2
                garde = mot.lower() in COMPOSES or mot.split('-')[0].lower()+'-'+mot.split('-')[1].lower() in COMPOSES
                hyph.append((k,mot,'conservé' if garde else 'retiré'))
                txt = txt+t if garde else txt[:-1]+t
            else: txt = (txt+' '+t) if txt else t
            prems=False
        paras.append(txt)
    out[rg]=dict(nota=nota,paras=[typo(p) for p in paras],segs=segs)
for rg,v in out.items():
    s='\n'.join(v['paras'])
    s=re.sub(r' ?\(\d{1,2}\)','',s)                 # appels de note
    s=re.sub(r'(^|\n)(?:II|III|IV|V|VI|VII|VIII|IX|X)\. ',r'\1',s)   # numéros de fable
    v['texte']=s
    v['numeros_fable']=re.findall(r'(?:^|\n)((?:II|III|IV|V|VI|VII|VIII|IX|X))\. ','\n'.join(v['paras']))

# --- sorties ---------------------------------------------------------------
DATE='2026-12-22'
sha=lambda p:hashlib.sha256(open(p,'rb').read()).hexdigest()
ED=("Ovide, Œuvres complètes avec la traduction en français, publiées sous la direction de M. Nisard "
    "(Paris, J.-J. Dubochet, Le Chevalier et Comp. ; Garnier frères, 1850) ; Métamorphoses traduites par "
    "Louis Puget, Th. Guiard, Chevriau et Fouquier")
URL='https://archive.org/details/oeuvrescomplte00ovid'
LIC=("Domaine public : édition imprimée de 1850 ; numérisation de l'Université d'Ottawa, dont la collection Internet Archive "
     "déclare ne poser aucune restriction au-delà du droit de l'oeuvre ; transcription établie ici d'après les images, aucun droit revendiqué")
BRUT='brut/nisard_djvu.xml'
RANG={13:('VIII, vers 270-444'),14:('X, vers 519-559 et 708-739'),15:('I, vers 583-667'),16:('III, vers 138-252'),
      17:('IV, vers 171-189'),18:('XIV, vers 623-771'),19:('II, vers 401-495'),20:('IV, vers 663-764')}
srows=[]; crows=[]
for rg,v in out.items():
    nota=v['nota']; fn=f'ep{rg}_{nota}_fr_nisard1850scan.txt'
    passage=f'Ovide, Métamorphoses {RANG[rg]} (traduction en prose ; mêmes bornes que la transcription remplacée)'
    head=['# E3, passage source',f'# episode : rang {rg}, notation Iconclass {nota}',f'# version : {ED}',f'# passage : {passage}',
      '# provenance et licence : ../SOURCES.tsv et ../LICENCES.md',f'# date de recuperation : {DATE}',
      "# modifications : prose, un paragraphe de l'édition par ligne ; retirés : titres courants, appels de note, numéros romains de section ; "
      "mots coupés en fin de ligne recollés ; espacement typographique normalisé, apostrophes ’ ; coquilles corrigées (../CORRECTIONS_IMPRESSION_FR.tsv)",'# ---']
    p=f'{OUT}/SOURCES/{fn}'
    open(p,'w',encoding='utf-8').write('\n'.join(head)+'\n'+v['texte']+'\n')
    srows.append([nota,'fr_nisard1850scan',ED,passage,URL,LIC,'LICENCES.md, section 6',DATE,sha(p),'SOURCES/'+fn,BRUT,sha(f'{OUT}/{BRUT}')])
    ids=[]
    for d,am,f,fin in v['segs']:
        ids+=sorted({int(k.split('.')[0]) for k,*_ in L[idx[d]:idx[f]+1]})
    P_=v['texte'].split('\n')
    crows.append([nota,'fr_nisard1850scan',P_[0][:110],P_[-1][-110:],str(len(P_)),'paragraphes ; feuilles '+','.join(map(str,sorted(set(ids))))])
def ajoute(nom,rows):
    old=open(f'{OUT}/{nom}',encoding='utf-8').read().splitlines()
    old=[l for l in old if l.split('\t')[1:2]!=['fr_nisard1850scan']]
    open(f'{OUT}/{nom}','w',encoding='utf-8').write('\n'.join(old+['\t'.join(r) for r in rows])+'\n')
ajoute('SOURCES.tsv',srows); ajoute('CONTROLES.tsv',crows)
# --- variantes avec la transcription Wikisource ----------------------------
def toks(s): return re.findall(r'\w+|[^\w\s]',s.replace("'",'’'))
def corps(rg):
    w=open(glob.glob(f'{E3}/ep{rg}_*fr_nisard1850.txt')[0],encoding='utf-8').read().split('# ---\n',1)[1]
    return re.sub(r'(^|\n)\[\d+\.\w+\] ?',r'\1',w)
# (épisode, Wikisource, scan) -> (nature, effet sur le sens, lignes) ; classement fait à la main
AA=('graphie : capitale sans accent à l’impression','aucun')
CL={
 (13,'envoie','envoya'):('temps du verbe','temps : passé au lieu du présent',['411.1.2']),
 (13,'Caenée','Cænée'):('graphie : ligature','aucun',['412.0.7']),
 (13,'Arras','Arcas'):('nom propre fautif dans Wikisource','oui pour le nom : « compagnon d’Arcas » est illisible avec « Arras »',['412.0.20']),
 (13,'Pélagun','Pélagon'):('nom propre fautif dans Wikisource','nom seulement',['413.0.21']),
 (13,'À','A'):AA+(['413.1.24','414.0.6','414.1.20'],),
 (13,'tous','Tous'):('graphie : casse','aucun',['413.1.26']),
 (14,'Cnide','Gnide'):('graphie du nom','aucun (même lieu)',['457.0.9']),
 (15,'Ô','O'):AA+(['291.1.7'],),
 (15,'parole','paroles'):('nombre','faible : pluriel',['292.1.26']),
 (16,'À','A'):AA+(['319.1.26','320.0.15','320.1.13','321.1.11'],),
 (16,'Pémenis','Péménis'):('graphie du nom : accent','aucun',['321.0.3']),
 (16,'Labres','Labros'):('nom propre fautif dans Wikisource','nom seulement',['321.0.13']),
 (17,'À','A'):AA+(['337.0.13','337.0.23'],),
 (18,'et',''):('mot ajouté par Wikisource','faible : coordination',['529.1.4']),
 (19,'À','A'):AA+(['306.0.27','307.0.5'],),
 (19,'cortège','cortége'):('graphie ancienne','aucun',['306.0.30']),
 (19,'accents','accens'):('graphie ancienne','aucun',['307.0.13']),
 (20,'ta','la'):('mot différent','OUI : « la Gorgone à la tête hérissée de serpents » (la Gorgone) et non « à ta tête » (l’interlocuteur)',['348.1.28']),
 (20,'À','A'):AA+(['349.0.1','350.0.6'],),
 (20,'hyménée','Hyménée'):('graphie : casse (personnification)','faible : le dieu Hyménée',['350.0.21']),
}
V=[]; vus={}; ponct=[]
for rg,v in out.items():
    a=toks(corps(rg)); b=toks(v['texte'])
    al=lambda t:[x for x in t if re.match(r'\w',x)]
    A=al(a); B=al(b)
    for tag,i1,i2,j1,j2 in difflib.SequenceMatcher(None,A,B,autojunk=False).get_opcodes():
        if tag=='equal': continue
        cle=(rg,' '.join(A[i1:i2]),' '.join(B[j1:j2]))
        nature,sens,lignes=CL[cle]
        k=lignes[vus.get(cle,0)]; vus[cle]=vus.get(cle,0)+1
        V.append([str(rg),v['nota'],nature,cle[1],cle[2],sens,k,str(int(k.split('.')[0])-27),' '.join(B[max(0,j1-6):j2+5])])
    for tag,i1,i2,j1,j2 in difflib.SequenceMatcher(None,a,b,autojunk=False).get_opcodes():
        X=' '.join(a[i1:i2]); Y=' '.join(b[j1:j2])
        if tag!='equal' and re.sub(r'\W','',X)==re.sub(r'\W','',Y):
            ponct.append([str(rg),v['nota'],'ponctuation',X,Y,'aucun','','',' '.join(b[max(0,j1-6):j2+4])])
assert all(vus[c]==len(CL[c][2]) for c in CL)
with open(f'{OUT}/VARIANTES_FR.tsv','w',encoding='utf-8') as f:
    f.write('episode\tnotation\tnature\twikisource\tscan\teffet_sur_le_sens\tligne_scan\tpage_imprimee\tcontexte\n')
    for r in V+ponct: f.write('\t'.join(r)+'\n')
# --- coquilles et lettres illisibles ---------------------------------------
CI=[(13,'414.1.29','honnneur','honneur','coquille de composition'),
    (13,'411.0.25','C rès','Cérès','lettre effacée'),
    (16,'320.1.8','eou','cou','caractère abîmé ou coquille'),
    (16,'320.1.17','vojx','voix','coquille de composition'),
    (16,'319.1.15','S s','Ses','lettre effacée'),
    (17,'337.0.20','eombine','combine','caractère abîmé ou coquille'),
    (19,'305.1.4','qn’il','qu’il','lettre retournée'),
    (19,'307.0.28','aspfct','aspect','lettre abîmée')]
CI+=[(20,f'350.0.{i}','début de ligne caché par la reliure',L[idx[f'350.0.{i}']][1].split()[0],'lettre(s) initiale(s) rétablie(s) d’après le contexte') for i in range(-1,31)
     if i!=13]
with open(f'{OUT}/CORRECTIONS_IMPRESSION_FR.tsv','w',encoding='utf-8') as f:
    f.write('episode\tligne_scan\timprime_ou_visible\tretenu\tmotif\n')
    for r in CI: f.write('\t'.join(map(str,r))+'\n')
# --- mesures ----------------------------------------------------------------
tot=0; chg=0; wocr=[]; wfin=[]
for rg,v in out.items():
    for d,am,f_,fin in v['segs']:
        for i in range(idx[d],idx[f_]+1):
            k=L[i][0]; n,c,j=k.split('.'); W,H,o=french(int(n)); ocr=' '.join(o[int(c)][0][int(j)+o[int(c)][2]][2].split())
            a=toks(typo(ocr)); b=toks(typo(L[i][1])); tot+=1; chg+=a!=b
            wocr+= [t for t in a if re.match(r'\w',t)]; wfin+=[t for t in b if re.match(r'\w',t)]
faux=len(wfin)-sum(m.size for m in difflib.SequenceMatcher(None,wocr,wfin,autojunk=False).get_matching_blocks())
print(f'lignes {tot}, lignes OCR modifiées {chg} ; fragments de mots non retrouvés tels quels dans l’OCR {faux}/{len(wfin)}')
print('variantes mots',len(V),'ponctuation',len(ponct))
