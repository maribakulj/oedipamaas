import re, collections, sys
sys.path.insert(0,'.')
parts=collections.defaultdict(list)
for l in open('l11_parties.pl',encoding='utf8'):
    m=re.match(r"partie\('((?:[^']|'')*)', (en|fr), (\d+), (\w+), (.*)\)\.$", l.strip())
    if m: parts[(m.group(1).replace("''","'"),m.group(2))].append(l.strip())
res=collections.Counter(); keep=[]
for l in open('l11.tsv',encoding='utf8'):
    n,lg,t,r,q=l.rstrip('\n').split('\t')
    ps=parts[(n,lg)]
    why=None
    if len(ps)!=1: why='plusieurs_parties'
    else:
        p=ps[0]
        if ', propre, ' not in p: why='pas_propre'
        elif (", [], [phrase([" not in p) or p.count("phrase(")!=1: why="marques_ou_phrases"
        else:
            mots=re.findall(r"mot\((\d+),", p)
            if len(mots)!=1: why='plusieurs_mots'
            else:
                mm=re.search(r"mot\(1,('(?:[^']|'')*'|[^,]+),('(?:[^']|'')*'|[^,]+),'(\w+)',\[([^\]]*)\]", p)
                form,lem,upos,feats=mm.groups(); form=form.strip("'"); lem=lem.strip("'")
                if upos!='VERB': why='pas_VERB'
                elif 'Voice' in feats: why='passif'
                elif lg=='en' and not ("'VerbForm'='Part'" in feats and "'Tense'='Pres'" in feats and form.endswith('ing')): why='en_pas_gerondif'
                elif lg=='fr' and "'VerbForm'='Inf'" not in feats: why='fr_pas_infinitif'
                elif form[0].isupper(): why='majuscule'
                elif not re.fullmatch(r"requete\('.*',evenement\(v\(\w+\),('?)"+re.escape(lem)+r"\1\)\)", q): why='Qs_autre'
    res[why or 'RETENUE']+=1; res[(why or 'RETENUE')+'_'+lg]+=1
    if not why: keep.append((n,lg,q))
print(res)
open('l11_retenues.tsv','w').write(''.join(f"{a}\t{b}\t{c}\n" for a,b,c in keep))
