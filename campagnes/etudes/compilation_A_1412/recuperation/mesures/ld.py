import csv, collections, re
csv.field_size_limit(10**9)
c=collections.Counter(); ex={}
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        if d['L']!='en' or 'lettres_doublees' not in d['raisons']: continue
        m=re.match(r'^(\d+[A-Z]*?)([A-Z])\2', d['N'])
        k=(m.group(1)+m.group(2)*2) if m else d['N'][:4]
        c[k]+=1; ex.setdefault(k, d['brut'][:60])
print(len(c), sum(c.values()))
for k,v in c.most_common(25): print(v,k,'|',ex[k])
