import sys, hashlib, csv
csv.field_size_limit(10**9)
raison, typ, k = sys.argv[1], sys.argv[2], int(sys.argv[3])
rows=[]
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    r = csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE)
    for d in r:
        rs = [x for x in d['raisons'].split(',') if x and x not in ('lemme_corrige','gerondif_non_reecrit','-')]
        if d['statut']=='partielle' and rs==[raison] and (typ=='*' or d['type']==typ):
            h = hashlib.sha256(('recup-1412|'+d['N']+'|'+d['L']).encode()).hexdigest()
            rows.append((h,d))
rows.sort(key=lambda x:x[0])
for h,d in rows[:k]:
    print(d['N'], d['L'], d['type'], '|', d['brut'][:140], '|', d['suff'][:230])
