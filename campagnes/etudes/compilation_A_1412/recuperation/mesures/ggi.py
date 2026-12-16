import csv, collections, re, sys
csv.field_size_limit(10**9)
R=sys.argv[1]
c=collections.Counter(); fam=collections.Counter()
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        rs=[x for x in d['raisons'].split(',') if x not in ('-','lemme_corrige','gerondif_non_reecrit')]
        if d['statut']=='partielle' and rs==[R]:
            asp = bool(re.search(r'\s[-~]\s', d['brut']))
            suf = bool(re.search(r'\)[^)]+$', d['N']))
            c[(d['L'], 'aspect' if asp else 'simple', 'suffixe' if suf else 'nom_final')]+=1
            fam[(d['L'], d['N'][:2])]+=1
for k in sorted(c): print(k, c[k])
print(sorted(fam.items(), key=lambda x:-x[1])[:14])
