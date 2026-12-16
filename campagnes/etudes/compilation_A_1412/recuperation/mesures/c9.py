import csv, collections, re
csv.field_size_limit(10**9)
rows={}
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        if d['statut']=='compilee': rows[(d['N'],d['L'])]=d
def sig(s):
    root = 'ou' if s.startswith('ou(') else ('et' if s.startswith('et(') else 'atome')
    rel = bool(re.search(r'\b(relation|role|meme)\(', s))
    nv = len(set(re.findall(r"v\(([^()]+)\)", s)))
    return root, rel, nv
c=collections.Counter(); ty=collections.Counter()
for (N,L),d in rows.items():
    if L!='en' or (N,'fr') not in rows: continue
    a=sig(d['suff']); b=sig(rows[(N,'fr')]['suff'])
    i = {a[0],b[0]}=={'ou','et'}; ii = a[1]!=b[1]; iii = a[2]!=b[2]
    if i or ii or iii:
        c['total']+=1
        c[('i' if i else '')+('ii' if ii else '-')+('iii' if iii else '')]+=1
        if ii: c['rel_en_seul' if a[1] else 'rel_fr_seul']+=1
        if iii: c['plus_de_var_fr' if b[2]>a[2] else 'plus_de_var_en']+=1
        ty[(d['type'], rows[(N,'fr')]['type'])]+=1
print(c); print(ty.most_common(8))
