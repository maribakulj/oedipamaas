# Fréquence d'usage des notations : corpus RKD (ODC-By 1.0) + Wikidata P1257 (CC0), partie dev (65 450 œuvres).
import sys, json, re, collections, pickle
sys.path.insert(0,'.')
from lib_idx import *
def decouper_colon(code):
    out=[];d=0;cur=''
    for ch in code:
        if ch=='(': d+=1
        elif ch==')': d=max(0,d-1)
        if ch==':' and d==0: out.append(cur); cur=''
        else: cur+=ch
    out.append(cur); return out
def normaliser(code, idx):
    """retourne la liste des notations de l'index auxquelles se rattache ce code (peut être vide)"""
    out=[]
    for c in decouper_colon(code.strip()):
        c=c.strip()
        c=re.sub(r'\(\+[^)]*\)','',c)        # clés (+…) retirées
        c=re.sub(r'\s+[a-z].*$','',c) if re.match(r'^[0-9][0-9A-Z]*\s+[a-z]',c) else c   # « 44G56 pirate… » : texte parasite
        c=c.strip()
        if not c: continue
        if c in idx: out.append((c,'exact')); continue
        m=re.match(r'^([0-9][0-9A-Z]*)\((.*)\)(.*)$', c)
        if m:
            tpl=m.group(1)+'(...)'+m.group(3)
            if tpl in idx: out.append((tpl,'gabarit')); continue
            if m.group(1)+m.group(3) in idx: out.append((m.group(1)+m.group(3),'sans_nom')); continue
            if m.group(1) in idx: out.append((m.group(1),'racine')); continue
        out.append((None,'absent'))
    return out
if __name__=='__main__':
    rows=lire('tsv/apres.tsv'); idx=set(r['n'] for r in rows)
    use=collections.Counter(); modes=collections.Counter(); nworks=0
    for ln in open('/home/user/donnees/corpus/corpus.jsonl',encoding='utf-8'):
        d=json.loads(ln)
        if d['partie']!='dev': continue
        nworks+=1
        seen=set()
        for code in d['codes']:
            for n,m in normaliser(code, idx):
                modes[m]+=1
                if n: seen.add(n)
        for n in seen: use[n]+=1
    pickle.dump((use,modes,nworks),open('usage.pkl','wb'))
    print(nworks,sum(use.values()),len(use),modes)
