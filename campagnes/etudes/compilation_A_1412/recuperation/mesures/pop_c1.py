import csv, re, collections
csv.field_size_limit(10**9)
c=collections.Counter()
with open('/home/user/donnees/etudes/compilation_A_1412/resultats/par_notation.tsv', encoding='utf8') as f:
    for d in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
        if d['statut']!='compilee' or d['type']!='classe' or d['top']!='ou': continue
        L=d['L']; fl=set(d['drapeaux'].split(','))
        c[(L,'total')]+=1
        s=d['suff']
        noms = s.startswith('ou([nom(') and 'type(' not in s
        cats=[]
        if 'possessif' in fl: cats.append('possessif')
        if 'as_comme' in fl or 'en_prep_fr' in fl: cats.append('as_comme_en')
        if 'with_avec' in fl: cats.append('with_avec')
        if 'nombre' in fl: cats.append('numeral')
        if noms: cats.append('noms_propres_seuls')
        if 'nom(' in s and 'type(' in s: cats.append('noms_et_types')
        if 'coord_et' in fl: cats.append('and_et')
        if 'coord_ou' in fl: cats.append('or_ou')
        if 'virgule' in fl and 'coord_et' not in fl and 'coord_ou' not in fl: cats.append('virgule_seule')
        if 'deux_points' in fl: cats.append('deux_points')
        for k in cats: c[(L,k)]+=1
        if not ({'possessif','as_comme','en_prep_fr','with_avec','nombre'} & fl) and not noms: c[(L,'sans_contre_indice_lexical_ni_noms')]+=1
for k in sorted(c): print(k, c[k])
