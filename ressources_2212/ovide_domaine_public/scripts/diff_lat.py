import sys,re
P={}
import json
R=json.load(open(sys.argv[1]));
D={(a,b):(c,d) for a,b,c,d in (l.rstrip('\n').split('\t') for l in open(sys.argv[2]))}
def q(s): 
    s=re.sub(r"[‘’“”'\"‹›´`^°*]+","",s); return re.sub(r'\s+',' ',s).strip()
def mot(s): return re.sub(r'[^a-z ]','',q(s).lower().replace('v','u'))
nm=nw=0
for ep,rows in R.items():
    for r in rows:
        v=f"{r['livre']}.{r['vers']}"; p,t=D[(ep,v)]
        a,b=q(t),q(r['perseus'])
        if a==b: continue
        kind='MOTS' if mot(a)!=mot(b) else 'ponct'
        if kind=='ponct' and a.lower()==b.lower(): kind='casse'
        print(f"{p} {v} {kind} | M: {t}  || P: {r['perseus']}")
