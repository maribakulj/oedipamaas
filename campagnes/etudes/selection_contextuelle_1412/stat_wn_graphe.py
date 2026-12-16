"""Taille du graphe WordNet 3.0 (lecture seule de dict/data.*) et couverture des pointeurs de domaine (;c ;u ;r).
Sortie : synsets, arêtes par type, gloses. Reproduit les chiffres du document."""
import sys,collections
d=sys.argv[1]
syn=collections.Counter(); ptr=collections.Counter(); dom=collections.Counter(); gl=0
for pos in ('noun','verb','adj','adv'):
    for l in open(f'{d}/data.{pos}',encoding='utf-8'):
        if l.startswith('  '): continue
        head,_,gloss=l.partition('|')
        t=head.split(); wc=int(t[3],16); i=4+2*wc; pc=int(t[i]); i+=1
        syn[pos]+=1
        if gloss.strip(): gl+=1
        kinds=set()
        for k in range(pc):
            s=t[i+4*k]; ptr[s]+=1; kinds.add(s)
        for s in (';c',';u',';r'):
            if s in kinds: dom[(pos,s)]+=1
print('synsets',dict(syn),'total',sum(syn.values()),'avec glose',gl)
print('pointeurs total',sum(ptr.values()))
print('par symbole',dict(ptr.most_common(14)))
print('synsets portant un pointeur de domaine (;c thème, ;u usage, ;r région) :',dict(dom))
