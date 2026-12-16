import sys, re
sys.path.insert(0,'.')
from raisons import split_top, tete, VOIS, NOTES
cible=sys.argv[2]; mode=sys.argv[3] if len(sys.argv)>3 else 'seule'
for l in open(sys.argv[1], encoding='utf8'):
    f=l.rstrip('\n').split('\t'); n,lg,t,st,r=f[:5]
    if st!='partielle': continue
    rs=split_top(r) if r!='[]' else []
    propres=[x for x in rs if tete(x) not in VOIS|NOTES]
    tetes=set(tete(x) for x in propres)
    if cible in tetes and (mode!='seule' or tetes=={cible}):
        print('\t'.join([n,lg,t,'|'.join(propres),f[5][:300]]))
