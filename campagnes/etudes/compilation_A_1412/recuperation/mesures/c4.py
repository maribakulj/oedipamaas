import csv, collections
csv.field_size_limit(10**9)
rows={}
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        rows[(d['N'],d['L'])]=d
c=collections.Counter(); ex=[]
for (N,L),d in rows.items():
    if L=='en' and d['statut']=='compilee' and d['type']=='gabarit' and 'notation_suffixe_apres_nom' in d['drapeaux']:
        o=rows.get((N,'fr'))
        if o: 
            rs=[x for x in o['raisons'].split(',') if x not in ('-','lemme_corrige')]
            c[(o['type'],o['statut'],'+'.join(sorted(set(rs)))[:60])]+=1
            if len(ex)<6 and o['type']!='gabarit': ex.append((N,d['brut'][:70],'||',o['brut'][:70],o['statut']))
for k,v in c.most_common(15): print(v,k)
for e in ex: print(e)
