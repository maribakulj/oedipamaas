import json,csv,math,collections
rows={r['id']:r for r in csv.DictReader(open('/home/user/donnees/ressources/n_prototype/faits.tsv',encoding='utf-8'),delimiter='\t',quoting=csv.QUOTE_NONE)}
order=open('TIRAGE.txt').read().split()
J={}
for k in range(1,13):
    for l in open('j%02d.txt'%k,encoding='utf-8'):
        l=l.rstrip('\n')
        if not l: continue
        i,j,m,n=l.split('|',3); J[i]=(j,m or None,n)
assert set(J)==set(order) and len(order)==240
with open('CONTROLE.jsonl','w',encoding='utf-8') as f:
    for i in order:
        j,m,n=J[i]; f.write(json.dumps({"id":i,"jugement":j,"motif":m,"note":n},ensure_ascii=False)+'\n')
def wilson(k,n,z=1.96):
    p=k/n; d=1+z*z/n; c=p+z*z/(2*n); a=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))
    return (c-a)/d,(c+a)/d
c=collections.Counter(v[0] for v in J.values()); print(c)
k=c['fidele']; lo,hi=wilson(k,240); print(k/240,lo,hi)
print(collections.Counter(v[1] for v in J.values() if v[0]!='fidele'))
for i in order:
    if J[i][0]!='fidele': print(i,J[i][0],J[i][1])
acc=collections.Counter((rows[i]['terme'].split(',')[-1].strip(' )')) for i in order if rows[i]['sorte']=='accomplissement'); print(acc)
print(collections.Counter(rows[i]['sorte'] for i in order))
print(collections.Counter(rows[i]['version'] for i in order))
