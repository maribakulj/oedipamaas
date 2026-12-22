"""usage: python3 -I build_lat.py draft.tsv corrections.tsv lat_final.tsv
Numérote selon les marges de Magnus 1914 (97CC6 : repère Perseus + 1 ; 97C1 : ajout 251-252, retrait des vers de Sémélé)."""
import sys,re
d,c,o=sys.argv[1:4]
C=dict(l.rstrip('\n').split('\t') for l in open(c,encoding='utf-8'))
E={}
for l in open(d,encoding='utf-8'):
    ep,v,p,t=l.rstrip('\n').split('\t'); b,n=map(int,v.split('.')); p=int(p)
    if ep.endswith('97CC6'): n+=1
    E.setdefault(ep,{})[(b,n)]=(p,t)
# 97CC6 : 583 ajouté (page 74), 668 retiré ; 97C1 : 251-252 ajoutés (page 140), vers de Sémélé retirés
e=E['ep15_97CC6']; del e[(1,668)]; e[(1,583)]=(74,None)
e=E['ep16_97C1']; e[(3,251)]=(140,None); e[(3,252)]=(140,None)
used=set()
with open(o,'w',encoding='utf-8') as f:
    for ep,rows in E.items():
        for (b,n),(p,t) in sorted(rows.items()):
            k=f'{b}.{n}'
            if k in C: t=C[k]; used.add(k)
            assert t is not None,(ep,k)
            f.write(f'{ep}\t{k}\t{p}\t{t}\n')
print('corrections non employées',sorted(set(C)-used))
