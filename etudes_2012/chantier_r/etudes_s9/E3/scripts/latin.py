import re,sys,html
def lines_latin(path):
    """retourne {(livre, vers): texte} en comptant les <l> à partir des attributs n explicites."""
    t=open(path,encoding='utf-8').read()
    out={}
    book=None
    pos=0
    # découpe par balises <div1 ...> et <l ...>...</l>
    for m in re.finditer(r'<div1 type="Book" n="(\d+)"|<l( n="(\d+)")?>(.*?)</l>',t,re.S):
        if m.group(1):
            book=int(m.group(1)); cur=0; continue
        if book is None: continue
        if m.group(3): cur=int(m.group(3))
        else: cur+=1
        txt=re.sub(r'<[^>]+>','',m.group(4)); txt=html.unescape(re.sub(r'\s+',' ',txt)).strip()
        out[(book,cur)]=txt
    return out
if __name__=='__main__':
    L=lines_latin(sys.argv[1])
    for b,s,e in [tuple(map(int,x.split(','))) for x in sys.argv[2:]]:
        for v in range(s,e+1): print(b,v,L.get((b,v),'??'))
