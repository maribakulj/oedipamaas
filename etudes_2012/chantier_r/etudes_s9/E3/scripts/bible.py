import re,glob,os
def parse_usfm(path):
    """{(ch,v): texte} ; v = premier numéro d'un éventuel verset groupé."""
    verses={}
    ch=None; cur=None
    for raw in open(path,encoding='utf-8'):
        l=raw.rstrip('\n')
        m=re.match(r'\\c (\d+)',l)
        if m: ch=int(m.group(1)); cur=None; continue
        if ch is None: continue
        if re.match(r'\\(s\d?|r|d|ms\d?|mr|sr|b|ip|is\d?|cl|cp|qs|sp)\b',l):
            continue
        m=re.match(r'\\v (\d+)(?:-\d+)?\s*(.*)',l)
        if m:
            cur=(ch,int(m.group(1))); verses[cur]=m.group(2); continue
        m=re.match(r'\\(p|m|q\d?|pi\d?|li\d?|nb|mi)\b\s*(.*)',l)
        if m and cur:
            if m.group(2): verses[cur]+=' '+m.group(2)
            continue
        if cur and l and not l.startswith('\\'):
            verses[cur]+=' '+l
    for k,t in list(verses.items()):
        t=re.sub(r'\\x .*?\\x\*','',t)
        t=re.sub(r'\\f .*?\\f\*','',t)
        t=re.sub(r'\\\+?w ([^|\\]*?)\|[^\\]*?\\\+?w\*',r'\1',t)
        t=re.sub(r'\\\+?[a-z]+\d?\*?','',t)
        t=re.sub(r'\s+',' ',t.replace('¶',' ')).strip()
        t=re.sub(r'\s+([,.;:!?»])',r'\1',t)
        verses[k]=t
    return verses
BOOKS={'MAT':'MAT','MRK':'MRK','LUK':'LUK','JHN':'JHN','GEN':'GEN'}
def book_file(root,code):
    return glob.glob(f'{root}/x/*-{code}*.usfm')[0]
def passage(root,spec):
    """spec : 'MAT 27:62-28:15 ; MRK 16:1-16:8' -> liste de (réf, texte)"""
    out=[]
    for part in spec.split(';'):
        part=part.strip()
        code,rng=part.split()
        a,b=rng.split('-')
        c1,v1=map(int,a.split(':'))
        if ':' in b: c2,v2=map(int,b.split(':'))
        else: c2,v2=c1,int(b)
        V=parse_usfm(book_file(root,code))
        for (c,v) in sorted(V):
            if (c1,v1)<=(c,v)<=(c2,v2): out.append((f'{code} {c}:{v}',V[(c,v)]))
        exp=len([1 for k in V if (c1,v1)<=k<=(c2,v2)])
        assert exp>0,(root,part)
    return out
if __name__=='__main__':
    import sys
    for r,t in passage(sys.argv[1],sys.argv[2]): print(r,t)
