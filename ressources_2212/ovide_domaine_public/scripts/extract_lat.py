"""Localise les vers Magnus 1914 dans l'OCR (djvu.xml). Perseus sert seulement de repère et de contrôle.
usage: python3 -I extract_lat.py magnus_djvu.xml DOSSIER_E3 sortie.json"""
import sys,re,json,glob,difflib,xml.etree.ElementTree as ET
xmlf,e3,out=sys.argv[1:4]
def norm(s):
    s=re.sub(r'\s*\d+\s*$','',s.lower()).replace('v','u').replace('j','i')
    return re.sub(r'[^a-z]','',s)
lines=[];n=-1
for ev,el in ET.iterparse(xmlf,events=('end',)):
    if el.tag=='OBJECT':
        n+=1; H=int(el.get('height'));W=int(el.get('width'))
        for ln in el.iter('LINE'):
            ws=list(ln.iter('WORD'))
            if not ws: continue
            c=[list(map(int,w.get('coords').split(',')[:4])) for w in ws]
            lines.append(dict(p=n,t=' '.join(w.text or '' for w in ws),x0=min(a[0] for a in c),x1=max(a[2] for a in c),y0=min(a[3] for a in c),y1=max(a[1] for a in c),H=H,W=W))
        el.clear()
for l in lines: l['n']=norm(l['t'])
def grams(s): return {s[i:i+4] for i in range(len(s)-3)}
G=[grams(l['n']) for l in lines]
idx={}
for i,g in enumerate(G):
    for x in g: idx.setdefault(x,[]).append(i)
def best(t):
    g=grams(t);c={}
    for x in g:
        L=idx.get(x,[])
        if len(L)<1500:
            for i in L: c[i]=c.get(i,0)+1
    cand=sorted(c,key=lambda i:-c[i])[:12]
    sc=[(difflib.SequenceMatcher(None,t,lines[i]['n'],autojunk=False).ratio(),i) for i in cand]
    return max(sc) if sc else (0,None)
res={}
for f in sorted(glob.glob(e3+'/SOURCES/*_lat_magnus1892.txt')):
    ep=f.split('/')[-1].replace('_lat_magnus1892.txt','')
    body=open(f,encoding='utf-8').read().split('# ---\n',1)[1]
    V=[]
    for l in body.splitlines():
        m=re.match(r'(\d+)\.(\d+)\t(.*)',l)
        if m: V.append((int(m.group(1)),int(m.group(2)),m.group(3)))
    rows=[]
    for b,v,t in V:
        s,i=best(norm(t))
        rows.append(dict(livre=b,vers=v,perseus=t,score=round(s,3),i=i,ocr=lines[i]['t'] if i is not None else None,
          p=lines[i]['p'] if i is not None else None,box=[lines[i][k] for k in ('x0','y0','x1','y1','W','H')] if i is not None else None))
    res[ep]=rows
    low=[r for r in rows if r['score']<0.85]
    seq=[r['i'] for r in rows]
    nonmono=[(rows[k]['vers'],seq[k-1],seq[k]) for k in range(1,len(seq)) if not (0<seq[k]-seq[k-1]<=1)]
    print(ep,len(rows),'vers; faibles',len(low),'; pages',sorted({r['p'] for r in rows if r['score']>=0.85}))
    for r in low: print('   faible',r['vers'],r['score'],'|',r['perseus'],'||',r['ocr'],r['p'])
    print('   ruptures',nonmono)
json.dump(res,open(out,'w'),ensure_ascii=False)
