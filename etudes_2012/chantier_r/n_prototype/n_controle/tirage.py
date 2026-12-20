import random,csv,collections
rows=list(csv.DictReader(open('/home/user/donnees/ressources/n_prototype/faits.tsv',encoding='utf-8'),delimiter='\t',quoting=csv.QUOTE_NONE))
print(len(rows))
import glob,re,os
eps=[]
for f in sorted(glob.glob('/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep*_*.txt')):
    m=re.match(r'ep(\d+)_([0-9A-Z]+)_',os.path.basename(f))
    e=m.group(2)
    if e not in eps: eps.append(e)
print(eps)
by=collections.defaultdict(list)
for r in rows: by[r['episode']].append(r['id'])
print({e:len(by[e]) for e in by}, set(by)-set(eps))
rng=random.Random("n_controle_2012")
out=[]
for e in eps:
    ids=sorted(by[e]); rng.shuffle(ids); out+= ids[:12]
open('/home/user/brouillons/n_controle/TIRAGE.txt','w').write('\n'.join(out)+'\n')
print(len(out))
