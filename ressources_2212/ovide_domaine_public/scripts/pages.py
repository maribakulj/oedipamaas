import sys,re,xml.etree.ElementTree as ET
# usage: pages.py djvu.xml motif  -> numero de feuille (0-base) et lignes contenant le motif
pat=re.compile(sys.argv[2]); n=-1
for ev,el in ET.iterparse(sys.argv[1],events=('end',)):
    if el.tag=='OBJECT':
        n+=1
        for ln in el.iter('LINE'):
            s=' '.join((w.text or '') for w in ln.iter('WORD'))
            if pat.search(s): print(n,el.get('usemap','')[-12:],s)
        el.clear()
