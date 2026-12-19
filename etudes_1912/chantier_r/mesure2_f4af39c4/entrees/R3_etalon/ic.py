import glob,re
B='/home/user/donnees/ressources/iconclass/'
def load(lang):
    d={}
    for f in glob.glob(B+f'txt/{lang}/txt_{lang}_*.txt'):
        for l in open(f,encoding='utf8'):
            l=l.rstrip('\n')
            if '|' in l:
                k,v=l.split('|',1); d[k]=v
    return d
def notations():
    s=set();par={}
    cur=None;mode=None
    for l in open(B+'notations.txt',encoding='utf8'):
        l=l.rstrip('\n')
        if l.startswith('N '): cur=l[2:].strip(); s.add(cur); mode=None
        elif l[:2] in ('C ','K ','R '): mode=l[0]; v=l[2:].strip()
        elif l.startswith('; '): v=l[2:].strip()
        else: mode=None if l=='$' else mode; continue
        if mode=='C': par[v]=cur
    return s,par
EN=load('en'); FR=load('fr')
NOT,PAR=notations()
def lab(c): return FR.get(c) or ('[EN] '+EN.get(c,'??'))
def anc(c):
    r=[]
    while c in PAR: c=PAR[c]; r.append(c)
    return r
