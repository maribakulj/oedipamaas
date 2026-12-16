import csv, re, collections, sys
csv.field_size_limit(10**9)
src=open('/home/user/oedipamaas-compil-wt/oedipamaas/socle/fidelite.pl',encoding='utf8').read()
m=re.search(r"livres\(\[(.*?)\]\)\.", src, re.S); livres=re.findall(r"'([^']+)'", m.group(1))
L_ = '|'.join(re.escape(x) for x in sorted(livres, key=len, reverse=True))
unit = rf"(?:(?:[1-4]|I{{1,3}}|IV)\s*)?(?:{L_})\.?\s+\d+(?:\s*[:.,\-–]\s*\d+)*"
ref = re.compile(rf"\(\s*(?:cf\.\s*)?{unit}(?:\s*[;,]\s*{unit})*\s*\)")
tot=collections.Counter(); c=collections.Counter(); ex=collections.defaultdict(list)
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        rs = [x for x in d['raisons'].split(',') if x and x not in ('lemme_corrige','gerondif_non_reecrit','-')]
        if d['statut']!='partielle' or 'parenthese_non_lue' not in rs: continue
        k = 'seule' if rs==['parenthese_non_lue'] else 'avec_autres'
        tot[(d['L'],k)]+=1
        ps = re.findall(r"\([^()]*\)", d['brut'])
        if ps and all(ref.fullmatch(p) for p in ps):
            c[(d['L'],k)]+=1; ex[d['L']].append(d['N']+' '+d['brut'][:80])
print(tot); print(c)
for L in ex: print(L, ex[L][:5])
