import csv,re,sys,glob,os
rows=list(csv.DictReader(open('/home/user/donnees/ressources/n_prototype/faits.tsv',encoding='utf-8'),delimiter='\t',quoting=csv.QUOTE_NONE))
byid={r['id']:r for r in rows}
SRC='/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/'
def srcfile(r):
    ep,v=r['episode'],r['version']
    fs=glob.glob(SRC+'ep*_%s_*%s.txt'%(ep,v.replace('ovide_','').replace('_','_')))
    if not fs:
        fs=glob.glob(SRC+'ep*_%s_%s.txt'%(ep,v.replace('ovide_','')))
    return fs[0]
cache={}
def body(r):
    f=srcfile(r)
    if f not in cache:
        L=open(f,encoding='utf-8').read().split('\n')
        i=L.index('# ---')
        cache[f]=[l for l in L[i+1:] if l.strip()]
    return cache[f]
BK={'Mt':'MAT','Mc':'MRK','Lc':'LUK','Jn':'JHN','Gn':'GEN'}
ROM={'I':1,'II':2,'III':3,'IV':4,'VIII':8,'X':10,'XIV':14}
def lookup(r,ref=None):
    ref=ref or r['reference']; B=body(r); out=[]
    m=re.match(r'(Mt|Mc|Lc|Jn|Gn) (\d+):(\d+)(?:-(?:(\d+):)?(\d+))?',ref)
    if m:
        bk,ch,v1=m.group(1),int(m.group(2)),int(m.group(3))
        ch2=int(m.group(4)) if m.group(4) else ch; v2=int(m.group(5)) if m.group(5) else v1
        for l in B:
            mm=re.match(r'(\w{3}) (\d+):(\d+)\t',l)
            if mm and mm.group(1)==BK[bk]:
                c,v=int(mm.group(2)),int(mm.group(3))
                if (c,v)>=(ch,v1) and (c,v)<=(ch2,v2): out.append(l)
        return out
    if 'Nisard' in ref:
        m=re.search(r'phrases? (\d+)\.(\d+)(?:-(?:(\d+)\.)?(\d+))?',ref)
        a=(int(m.group(1)),int(m.group(2)))
        b=(int(m.group(3)) if m.group(3) else a[0], int(m.group(4)) if m.group(4) else a[1])
        for l in B:
            mm=re.match(r'\[(\d+)\.(\d+)\]',l)
            if mm and a<=(int(mm.group(1)),int(mm.group(2)))<=b: out.append(l)
        return out
    if 'More' in ref:
        m=re.search(r'lignes? (\d+)(?:-(\d+))?',ref)
        a=int(m.group(1)); b=int(m.group(2)) if m.group(2) else a
        return ['L%d: %s'%(i,B[i-1]) for i in range(a,b+1) if 0<i<=len(B)]
    m=re.match(r'Mét\. (\w+), (\d+)(?:-(\d+))?',ref)
    if m:
        bk=ROM[m.group(1)]; a=int(m.group(2)); b=int(m.group(3)) if m.group(3) else a
        for l in B:
            mm=re.match(r'(\d+)\.(\d+)\t',l)
            if mm and int(mm.group(1))==bk and a<=int(mm.group(2))<=b: out.append(l)
        return out
    return []
def evs(r):
    d={}
    for q in rows:
        if q['episode']==r['episode'] and q['version']==r['version'] and q['sorte']=='evenement':
            m=re.match(r"evenement\((\w+), (.*)\)$",q['terme'])
            d[m.group(1)]=(m.group(2),q)
    return d
def show(i):
    r=byid[i]; E=evs(r)
    print('='*8,i,'|',r['reference'],'|',r['sorte'])
    print('TERME:',r['terme']); print('CIT:',r['citation'])
    ids=set(re.findall(r'\be\d+\b',r['terme']))
    for e in sorted(ids):
        if e in E:
            t,q=E[e]; print('  [%s=%s] ref=%s cit=%s'%(e,t,q['reference'],q['citation']))
    seen=set()
    refs=[r['reference']]+[E[e][1]['reference'] for e in sorted(ids) if e in E]
    for rf in refs:
        if rf in seen: continue
        seen.add(rf)
        ls=lookup(r,rf)
        print('  PASSAGE(%s):'%rf)
        for l in ls: print('    ',l[:900])
        if not ls: print('     !!! non trouvé')
if __name__=='__main__':
    ids=open('/home/user/brouillons/n_controle/TIRAGE.txt').read().split()
    a,b=int(sys.argv[1]),int(sys.argv[2])
    for i in ids[a:b]: show(i)
