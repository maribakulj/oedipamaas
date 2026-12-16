import re,sys,collections
pat=re.compile(r"^sens\('((?:[^'\\]|\\.)*)', ?(en|fr), ?(.*), ?\[([0-9, ]*)\], ?\[([^\]]*)\]\)\.$")
c=collections.Counter(); flags=collections.Counter(); notations=collections.defaultdict(int)
nsens=collections.defaultdict(list)
for l in open(sys.argv[1],encoding='utf-8'):
    if not l.startswith('sens('): continue
    m=pat.match(l.rstrip('\n'))
    if not m: c['non_lu']+=1; continue
    nota,lg,mot,ids,fl=m.groups()
    n=len([x for x in ids.split(',') if x.strip()])
    c[(lg,'entrees')]+=1
    nsens[lg].append(n)
    flags[(lg,fl)]+=1
for lg,v in nsens.items():
    v2=sorted(v)
    print(lg,'entrees',len(v),'sans sens',sum(1 for x in v if x==0),'>=2 sens',sum(1 for x in v if x>=2),'part >=2 parmi >=1 : %.1f%%'%(100*sum(1 for x in v if x>=2)/max(1,sum(1 for x in v if x>=1))),'moy(>=1) %.2f'%(sum(x for x in v if x>=1)/max(1,sum(1 for x in v if x>=1))),'p90',v2[int(.9*len(v2))],'max',v2[-1])
print(c['non_lu'])
for k,v in flags.most_common(12): print(k,v)
