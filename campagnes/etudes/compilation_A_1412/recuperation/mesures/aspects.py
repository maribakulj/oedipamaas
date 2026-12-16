import csv, re, collections, sys
csv.field_size_limit(10**9)
seule = sys.argv[1]=='seule'
c = {'en':collections.Counter(),'fr':collections.Counter()}; tot=collections.Counter(); typ=collections.Counter()
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        rs = [x for x in d['raisons'].split(',') if x and x not in ('lemme_corrige','gerondif_non_reecrit','-')]
        if d['statut']!='partielle' or 'aspect_non_lie_a_la_personne' not in rs: continue
        if seule and rs!=['aspect_non_lie_a_la_personne']: continue
        parts = re.split(r'\s+[-~]\s+', d['brut'])
        asp = ' ~ '.join(p.strip() for p in parts[1:]) if len(parts)>1 else '(?)'
        c[d['L']][asp]+=1; tot[d['L']]+=1; typ[(d['L'],d['type'])]+=1
for L in ('en','fr'):
    n=len(c[L]); top=c[L].most_common()
    cum=0; k50=k80=k90=None
    for i,(a,v) in enumerate(top,1):
        cum+=v
        if k50 is None and cum>=0.5*tot[L]: k50=i
        if k80 is None and cum>=0.8*tot[L]: k80=i
        if k90 is None and cum>=0.9*tot[L]: k90=i
    print(L, 'unites', tot[L], 'aspects distincts', n, 'k50', k50, 'k80', k80, 'k90', k90)
    for a,v in top[:int(sys.argv[2])]: print('   ', v, a[:110])
print(typ)
