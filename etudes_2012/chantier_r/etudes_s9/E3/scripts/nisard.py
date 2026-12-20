import re,html,sys
def texte(path):
    t=open(path,encoding='utf-8').read()
    i=t.find('class="mw-parser-output"')
    # corps : on supprime les styles et scripts, les notes (n), les numéros de pages
    t=re.sub(r'<style.*?</style>','',t,flags=re.S)
    t=re.sub(r'<sup[^>]*>.*?</sup>','',t,flags=re.S)
    t=re.sub(r'<span class="pagenum.*?</span>','',t,flags=re.S)
    paras=[]
    for m in re.finditer(r'<p[^>]*>(.*?)</p>',t,re.S):
        s=html.unescape(re.sub(r'<[^>]+>','',m.group(1)))
        s=re.sub(r'\s+',' ',s).strip()
        s=re.sub(r'\s*\(\d+\)(?=[\s,.;:!?»]|$)','',s)
        if s: paras.append(s)
    return paras
if __name__=='__main__':
    P=texte(sys.argv[1])
    print(len(P))
    for i,p in enumerate(P): print(i,len(p),p[:90])
