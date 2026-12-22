"""Construit ovide_domaine_public/. usage: python3 -I build_out.py SCRIPTS TRAVAIL BRUT E3 SORTIE (sorties seulement dans SORTIE)."""
import sys,os,re,json,glob,hashlib,shutil
sd,tr,brut,e3,out=sys.argv[1:6]
sys.path.insert(0,sd); import riley
DATE='2026-12-22'
sha=lambda p:hashlib.sha256(open(p,'rb').read()).hexdigest()
os.makedirs(out+'/SOURCES',exist_ok=True); os.makedirs(out+'/brut/pages_magnus',exist_ok=True); os.makedirs(out+'/scripts',exist_ok=True)
# --- bruts conservés
B=['pg21765.txt','pg26073.txt','metamorphoseonli00oviduoft_djvu.xml','meta_metamorphoseonli00oviduoft.json','pg21765_page.html','pg26073_page.html',
   'tll_about.html','tll_cred.html','lawikisource_rights.json','mit.html','pg28621.txt','metamorphoses01ovid_djvu.txt','meta_metamorphoses01ovid.json']
for f in B: shutil.copyfile(f'{brut}/{f}',f'{out}/brut/{f}')
for f in glob.glob(f'{brut}/img/mag_[0-9]*.jpg'): shutil.copyfile(f,f'{out}/brut/pages_magnus/'+os.path.basename(f))
for f in ['pages.py','extract_lat.py','crops.py','draft.py','marges.py','diff_lat.py','build_lat.py','corrections_lat.tsv','riley.py','build_out.py']:
    shutil.copyfile(f'{sd}/{f}',f'{out}/scripts/{f}')
EP=[('94N32',13,'VIII',[(270,444)]),('92C421',14,'X',[(519,559),(708,739)]),('97CC6',15,'I',[(583,667)]),('97C1',16,'III',[(138,252)]),
    ('92B423',17,'IV',[(171,189)]),('96A1821',18,'XIV',[(623,771)]),('92C35211',19,'II',[(401,495)]),('94P21',20,'IV',[(663,764)])]
URL_M='https://archive.org/details/metamorphoseonli00oviduoft'
V={'lat_magnus1914':dict(ed="P. Ovidi Nasonis Metamorphoseon libri XV, rec. et apparatu critico instr. Hugo Magnus (Berlin, Weidmann, 1914)",url=URL_M,
     lic="Domaine public : édition de 1914, éditeur mort en 1924 ; numérisation déclarée NOT_IN_COPYRIGHT (US) par Internet Archive ; transcription établie ici d'après les images, aucun droit revendiqué",
     preuve="LICENCES.md, section 1",raw='brut/metamorphoseonli00oviduoft_djvu.xml'),
   'en_riley1851':dict(ed="Ovid, Metamorphoses, literally translated by Henry T. Riley (1816-1878), Bohn 1851 ; réimpr. G. Bell 1893 et D. McKay 1899",
     url='https://www.gutenberg.org/ebooks/21765 ; https://www.gutenberg.org/ebooks/26073',
     lic="Domaine public : traducteur mort en 1878 ; transcription déclarée 'Public domain in the USA' par le diffuseur ; condition du diffuseur : retirer ses mentions de marque pour redistribuer sans sa licence",
     preuve="LICENCES.md, section 2",raw=None)}
rows=[]
def ecrire(rg,nota,vid,passage,corps,modif,raw):
    v=V[vid]; fn=f'ep{rg}_{nota}_{vid}.txt'
    head=['# E3, passage source',f'# episode : rang {rg}, notation Iconclass {nota}',f"# version : {v['ed']}",f'# passage : {passage}',
          '# provenance et licence : ../SOURCES.tsv et ../LICENCES.md',f'# date de recuperation : {DATE}',f'# modifications : {modif}','# ---']
    p=f'{out}/SOURCES/{fn}'
    open(p,'w',encoding='utf-8').write('\n'.join(head)+'\n'+corps.rstrip('\n')+'\n')
    rows.append([nota,vid,v['ed'],passage,v['url'],v['lic'],v['preuve'],DATE,sha(p),'SOURCES/'+fn,raw,';'.join(sha(f'{out}/{x}') for x in raw.split(';'))])
    return fn
body=lambda p:open(p,encoding='utf-8').read().split('# ---\n',1)[1]
L={}
for l in open(f'{tr}/lat_final.tsv',encoding='utf-8'):
    ep,v,p,t=l.rstrip('\n').split('\t'); L.setdefault(ep.split('_')[1],[]).append((v,t,int(p)))
F={}
for f,ks in [('pg21765.txt',['I.568-600','I.601-688','II.401-465','II.466-550','III.131-252','IV.167-233','IV.663-803']),
             ('pg26073.txt',['VIII.260-546','X.519-707','X.708-739','XIV.609-697','XIV.698-851'])]:
    X=riley.fables(f'{brut}/{f}')
    for k in ks: F[k]=(f,[riley.clean(p) for p in X[k]])
EN={ # segments : (fables, début, fin)
 '94N32':[(['VIII.260-546'],'Calydon, too, although it had Meleager','in the blood of the brother.')],
 '92C421':[(['X.519-707'],'“Winged time glides on insensibly','she mingles kisses in the midst of her words:--'),(['X.708-739'],'“She, indeed, thus warned him','by reason of its extreme slenderness.”')],
 '97CC6':[(['I.568-600','I.601-688'],'Inachus alone is absent','he may look about on all sides.')],
 '97C1':[(['III.131-252'],'Thy grandson, Cadmus, was the first','until his life was ended by many a wound.')],
 '92B423':[(['IV.167-233'],'This God is supposed to have been the first','the most noted story in all heaven.')],
 '96A1821':[(['XIV.609-697','XIV.698-851'],'Under this king Pomona lived','was sensible of a reciprocal wound.')],
 '92C35211':[(['II.401-465','II.466-550'],'But the omnipotent father surveys','though her father was among them.')],
 '94P21':[(['IV.663-803'],'The grandson of Hippotas had shut up','at a feast furnished with splendid preparations.')]}
ctl=[];var=[];vol=[]
words=lambda s:len(re.findall(r"[^\W\d_]+",s))
def cle(t):
    s=re.sub(r'[^a-z ]',' ',t.lower().replace('v','u').replace('ï','i').replace('j','i'))
    for a,b in [('inp','imp'),('inm','imm'),('inb','imb'),('adp','app'),('conp','comp'),('conl','coll'),('adcl','accl'),('adsp','asp'),('adsu','assu')]: s=s.replace(a,b)
    return s.split()
for nota,rg,livre,segs in EP:
    lat=L[nota]; nums=[int(v.split('.')[1]) for v,_,_ in lat]
    assert nums==[n for a,b in segs for n in range(a,b+1)],nota
    passage='Ovide, Métamorphoses %s, vers %s'%(livre,' et '.join(f'{a}-{b}' for a,b in segs))
    fn=ecrire(rg,nota,'lat_magnus1914',passage,'\n'.join(f'{v}\t{t}' for v,t,_ in lat),
      "vers seuls, sans apparat ni manchettes ; numérotation de la marge de l'édition ; ponctuation, guillemets, crochets [ ] et obèles † de l'édition conservés",'brut/metamorphoseonli00oviduoft_djvu.xml')
    feuilles=sorted({p for _,_,p in lat})
    ctl.append([nota,'lat_magnus1914',lat[0][0]+' '+lat[0][1],lat[-1][0]+' '+lat[-1][1],len(lat),'feuilles '+','.join(map(str,feuilles))])
    paras=[];used=[]
    for fabs,deb,fin in EN[nota]:
        t='\n\n'.join(p for k in fabs for p in F[k][1])
        assert t.count(deb)==1 and t.count(fin)==1,(nota,deb,t.count(deb),t.count(fin))
        paras.append(t[t.index(deb):t.index(fin)+len(fin)]); used+=fabs
    corps='\n\n'.join(paras)
    assert not re.search(r'Footnote|EXPLANATION|Ver\. \d|\[|\{|Gutenberg|FABLE',corps),nota
    files=sorted({F[k][0] for k in used})
    ecrire(rg,nota,'en_riley1851',passage+' (traduction en prose ; fables %s)'%', '.join(used),corps,
      "phrases entières couvrant les vers ; retirés : arguments en tête de fable, explications, notes et appels de notes, accolades des mots suppléés (mots conservés)",';'.join('brut/'+f for f in files))
    ctl.append([nota,'en_riley1851',corps[:110].replace('\n',' '),corps[-110:].replace('\n',' '),len(corps.split('\n\n')),'paragraphes'])
    # volumes et variantes
    old=[m.groups() for l in body(f'{e3}/SOURCES/ep{rg}_{nota}_lat_magnus1892.txt').splitlines() for m in [re.match(r'(\d+\.\d+)\t(.*)',l)] if m]
    olden=body(f'{e3}/SOURCES/ep{rg}_{nota}_en_more1922.txt')
    nw=' '.join(t for _,t,_ in lat); ow=' '.join(t for _,t in old)
    shift=1 if nota=='97CC6' else 0
    O={f"{v.split('.')[0]}.{int(v.split('.')[1])+shift}":t for v,t in old}
    if nota=='97C1': O.pop('3.251'); O.pop('3.252')
    N={v:t for v,t,_ in lat}
    nd=0
    for v in N:
        if v in O and cle(N[v])!=cle(O[v]): var.append([nota,v,N[v],O[v]]); nd+=1
    absent_old=[v for v in N if v not in O]; hors=[f'{v} {t}' for k,(v,t) in enumerate(old) if (nota=='97CC6' and k==len(old)-1) or (nota=='97C1' and v in('3.251','3.252'))]
    vol.append([nota,'latin',len(old),len(lat),words(ow),words(nw),nd,';'.join(absent_old),' | '.join(hors)])
    vol.append([nota,'anglais',len([l for l in olden.splitlines() if l.strip()]),len([l for l in corps.splitlines() if l.strip()]),words(olden),words(corps),'','',''])
def tsv(n,h,r):
    open(f'{out}/{n}','w',encoding='utf-8').write('\n'.join('\t'.join(map(str,x)) for x in [h]+r)+'\n')
tsv('SOURCES.tsv','episode version edition passage url licence preuve_licence date_recuperation sha256_passage fichier ressource_brute sha256_ressource_brute'.split(),rows)
tsv('CONTROLES.tsv',['episode','version','premier','dernier','nombre','detail'],ctl)
tsv('VOLUMES.tsv','episode langue lignes_perseus lignes_nouvelles mots_perseus mots_nouveaux vers_differant_par_les_mots vers_absents_de_l_ancien vers_anciens_hors_bornes'.split(),vol)
tsv('VARIANTES_LAT.tsv',['episode','vers','magnus1914','perseus_magnus1892'],var)
for r in vol: print(*r[:7],r[7],r[8][:60],sep=' | ')
print('variantes',len(var))
