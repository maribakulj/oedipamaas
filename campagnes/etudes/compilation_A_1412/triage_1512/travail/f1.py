import sys, re, collections
sys.path.insert(0,'.')
from raisons import split_top, tete, VOIS, NOTES
L=['Genesis','Exodus','Leviticus','Numbers','Deuteronomy','Joshua','Judges','Ruth','Samuel','Kings','Chronicles','Ezra','Nehemiah','Tobit','Judith','Esther','Maccabees','Job','Psalms','Psalm','Proverbs','Ecclesiastes','Wisdom','Sirach','Ecclesiasticus','Isaiah','Jeremiah','Lamentations','Baruch','Ezekiel','Daniel','Hosea','Joel','Amos','Obadiah','Jonah','Micah','Nahum','Habakkuk','Zephaniah','Haggai','Zechariah','Malachi','Matthew','Mark','Luke','John','Acts','Romans','Corinthians','Galatians','Ephesians','Philippians','Colossians','Thessalonians','Timothy','Titus','Philemon','Hebrews','James','Peter','Jude','Revelation','Apocalypse','Genèse','Exode','Lévitique','Nombres','Deutéronome','Josué','Juges','Rois','Chroniques','Esdras','Néhémie','Tobie','Maccabées','Psaumes','Proverbes','Ecclésiaste','Sagesse','Siracide','Isaïe','Jérémie','Ézéchiel','Osée','Joël','Abdias','Jonas','Michée','Habacuc','Sophonie','Aggée','Zacharie','Malachie','Matthieu','Marc','Luc','Jean','Actes','Romains','Corinthiens','Galates','Éphésiens','Philippiens','Colossiens','Thessaloniciens','Timothée','Tite','Philémon','Hébreux','Jacques','Pierre']
REF=re.compile(r'^(?:[1-3] ?)?(?:'+'|'.join(L)+r')\.? +[0-9]+(?:[-:,.][0-9]+)*$')
lib={}
for l in open('libelles.tsv',encoding='utf8'):
    a=l.rstrip('\n').split('\t'); lib[(a[0],a[1])]=a[2] if len(a)>2 else ''
c=collections.Counter(); out=open('f1_candidats.tsv','w')
for l in open(sys.argv[1], encoding='utf8'):
    f=l.rstrip('\n').split('\t'); n,lg,t,st,r=f[:5]
    if st!='partielle': continue
    rs=split_top(r) if r!='[]' else []
    propres=[x for x in rs if tete(x) not in VOIS|NOTES]
    vois=[x for x in rs if tete(x) in VOIS]
    pn=[x for x in propres if tete(x)=='parenthese_non_lue']
    if not pn: continue
    args=[re.match(r'parenthese_non_lue\("(.*)"\)$',x) for x in pn]
    allref = all(a and REF.match(a.group(1).strip()) for a in args)
    anyref = any(a and REF.match(a.group(1).strip()) for a in args)
    if anyref: c['porte_ref']+=1
    if allref and len(pn)==len(propres):
        k='seule_ref_'+('avec_voisinage' if vois else 'sans_voisinage')
        c[k]+=1; c[k+'_'+lg]+=1
        out.write('\t'.join([n,lg,t,'|'.join(rs)[:200],lib.get((n,lg),'')])+'\n')
    elif allref: c['ref_plus_autres']+=1
print(c)
