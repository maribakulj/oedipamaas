# Lecture du TSV extrait de l'index ; découpe des raisons au niveau 0.
import re, collections
def split0(s):
    """s = '[a,b(c,d),"x,y"]' -> liste de termes (chaînes) de niveau 0."""
    assert s[0]=='[' and s[-1]==']'
    s=s[1:-1]
    out=[];d=0;cur=[];q=None;i=0
    while i<len(s):
        c=s[i]
        if q:
            cur.append(c)
            if c=='\\' and i+1<len(s): cur.append(s[i+1]); i+=1
            elif c==q: q=None
        elif c in '"\'': q=c;cur.append(c)
        elif c in '([{': d+=1;cur.append(c)
        elif c in ')]}': d-=1;cur.append(c)
        elif c==',' and d==0: out.append(''.join(cur));cur=[]
        else: cur.append(c)
        i+=1
    if cur: out.append(''.join(cur))
    return out
def functor(t):
    m=re.match(r"[a-z_][A-Za-z0-9_]*",t)
    return m.group(0) if m else t
def lire(path):
    rows=[]
    with open(path,encoding='utf-8') as f:
        for ln in f:
            p=ln.rstrip('\n').split('\t')
            N=p[0]
            if N.startswith("'") and N.endswith("'"): N=N[1:-1].replace("\\'","'")
            R=split0(p[4]) if p[4]!='[]' else []
            rows.append(dict(n=N,l=p[1],ty=p[2],st=p[3],raw=p[4],rs=R,fs=[functor(x) for x in R],fam=p[5],qs=p[6],qn=p[7]))
    return rows

def unq(s):
    s=s.strip()
    if s.startswith("'") and s.endswith("'"): s=s[1:-1].replace("\\'","'").replace("\\\\","\\")
    return s
def lire_lib(path='tsv/lib.tsv'):
    d={}
    with open(path,encoding='utf-8') as f:
        for ln in f:
            x=ln.rstrip('\n').split('\t')
            N=unq(x[0]); L=x[1]; I=int(x[2]); G=x[3]; T=unq(x[4])
            sents=[]
            for ph in x[6].split(' ¶ '):
                ws=[]
                for w in ph.split(' ¦ '):
                    p=w.split('|')
                    if len(p)<6: continue
                    # forme peut contenir '|' : rare ; on prend les 6 derniers
                    ws.append(dict(id=int(p[0]),f=p[1],lem=p[2],pos=p[3],head=int(p[4]),rel=p[5]))
                sents.append(ws)
            d.setdefault((N,L),[]).append(dict(i=I,g=G,t=T,par=x[5],s=sents))
    return d

import glob
def lire_labels():
    d={}
    for l in ('en','fr'):
        for f in sorted(glob.glob(f'/home/user/donnees/ressources/iconclass/txt/{l}/txt_{l}_*.txt')):
            if f.endswith('keys.txt') or f.endswith('shakespeare.txt'): continue
            for ln in open(f,encoding='utf-8'):
                ln=ln.rstrip('\n')
                if '|' not in ln: continue
                n,t=ln.split('|',1)
                d[(n,l)]=t
    return d
