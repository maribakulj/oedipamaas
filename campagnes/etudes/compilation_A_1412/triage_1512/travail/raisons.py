import sys, re, collections
VOIS = {'divergence_des_langues','collision_de_soeurs'}
NOTES = {'lemme_corrige','gerondif_non_reecrit'}
def tete(r):
    m = re.match(r"[a-z_]+", r); return m.group(0) if m else r
def split_top(s):
    # split a Prolog list text at top-level commas
    s = s.strip()
    assert s[0]=='[' and s[-1]==']', s[:50]
    s = s[1:-1]; out=[]; d=0; cur=''; q=None
    for c in s:
        if q:
            cur+=c
            if c==q: q=None
            continue
        if c in '"\'': q=c; cur+=c; continue
        if c in '([{': d+=1
        if c in ')]}': d-=1
        if c==',' and d==0: out.append(cur); cur=''; continue
        cur+=c
    if cur: out.append(cur)
    return out
def main():
    seule=collections.Counter(); portee=collections.Counter()
    for l in open(sys.argv[1], encoding='utf8'):
        n,lg,t,st,r = l.rstrip('\n').split('\t')[:5]
        if st!='partielle': continue
        rs=[tete(x) for x in split_top(r)] if r!='[]' else []
        propres=[x for x in rs if x not in VOIS and x not in NOTES]
        for x in set(propres): portee[x]+=1
        if len(set(propres))==1: seule[propres[0]]+=1
        if not propres: seule['(voisinage seul)']+=1
    for k,v in portee.most_common(): print(f"{k}\t{v}\t{seule[k]}")
    print('(voisinage seul)', seule['(voisinage seul)'])
if __name__=="__main__": main()
