"""usage: python3 -I manifeste.py SORTIE : MANIFESTE.json et contrôle des empreintes de SOURCES.tsv."""
import sys,os,json,hashlib,re,csv
o=sys.argv[1]
sha=lambda p:hashlib.sha256(open(p,'rb').read()).hexdigest()
words=lambda s:len(re.findall(r"[^\W\d_]+",s))
body=lambda f:open(f,encoding='utf-8').read().split('# ---\n',1)[1]
rows=[l.split('\t') for l in open(o+'/SOURCES.tsv',encoding='utf-8').read().splitlines()][1:]
assert len(rows)==24 and all(sha(o+'/'+r[9])==r[8] for r in rows)
R={}
for r in rows: R.setdefault(r[0],{})[r[1]]=words(body(o+'/'+r[9]))
for k,v in R.items():
    a=v['en_riley1851']; b=v['lat_magnus1914']
    b=words(re.sub(r'^\d+\.\d+\t','',body(o+'/'+next(r[9] for r in rows if r[0]==k and r[1].startswith('lat'))),flags=re.M))
    print(k,'mots anglais/latin %.2f'%(a/b))
F={}
for d,_,fs in os.walk(o):
    for f in sorted(fs):
        p=os.path.join(d,f); n=os.path.relpath(p,o)
        if n!='MANIFESTE.json': F[n]={'sha256':sha(p),'octets':os.path.getsize(p)}
json.dump({'objet':'Ovide, Métamorphoses : latin (Magnus 1914), anglais (Riley 1851) et français (Nisard 1850) du domaine public, 8 épisodes','date_recuperation':'2026-12-22',
 'sources':{'brut/metamorphoseonli00oviduoft_djvu.xml':'https://archive.org/download/metamorphoseonli00oviduoft/metamorphoseonli00oviduoft_djvu.xml',
   'brut/pages_magnus/mag_N.jpg':'https://archive.org/download/metamorphoseonli00oviduoft/page/nN_w1200.jpg',
   'brut/pg21765.txt':'https://www.gutenberg.org/cache/epub/21765/pg21765.txt','brut/pg26073.txt':'https://www.gutenberg.org/cache/epub/26073/pg26073.txt',
   'brut/pg28621.txt':'https://www.gutenberg.org/cache/epub/28621/pg28621.txt (candidat écarté)',
   'brut/nisard_djvu.xml':'https://archive.org/download/oeuvrescomplte00ovid/oeuvrescomplte00ovid_djvu.xml',
   'brut/pages_nisard/nis_N.jpg':'https://archive.org/download/oeuvrescomplte00ovid/page/nN_w1800.jpg (titre et table : n10, n12 en w1200)',
   'brut/pages_nisard/goog1876_354.jpg':'https://archive.org/download/ovideoeuvrescom00nasogoog/page/n354_w1400.jpg (témoin)',
   'brut/meta_oeuvrescomplte00ovid.json':'https://archive.org/metadata/oeuvrescomplte00ovid',
   'brut/meta_collection_universityofottawa.json':'https://archive.org/metadata/universityofottawa/metadata',
   'brut/meta_ovideoeuvrescom00nasogoog.json':'https://archive.org/metadata/ovideoeuvrescom00nasogoog',
   'brut/hathitrust_oclc23397329.json':'https://catalog.hathitrust.org/api/volumes/brief/oclc/23397329.json',
   'brut/idref_Guiard.json':'https://www.idref.fr/Sru/Solr (recherche nom_t:Guiard)','brut/idref_Chevriau.json':'https://www.idref.fr/Sru/Solr (recherche nom_t:Chevriau)'},
 'licence':'voir LICENCES.md','traitement':'brut/ : données non fiables, lues par python3 -I depuis des scripts hors de brut/, rien n\'y est exécuté',
 'reproduction':'extract_lat.py, (téléchargement des pages), crops.py, draft.py, diff_lat.py, corrections_lat.tsv (lecture manuelle), build_lat.py, build_out.py ; français : build_fr.py avec corrections_fr.tsv ; puis manifeste.py',
 'fichiers':F},open(o+'/MANIFESTE.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
print(len(F),'fichiers')
