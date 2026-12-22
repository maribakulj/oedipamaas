"""Fables de Riley (Gutenberg) sans arguments, explications ni notes. usage: python3 -I riley.py pg.txt B.a-b [...]"""
import re,sys
def fables(path):
    t=open(path,encoding='utf-8-sig').read().replace('\r\n','\n')
    t=t[t.index('*** START OF'):t.index('*** END OF')]
    hs=list(re.finditer(r'^FABLE[^\n\[]*\[([IVXL]+)\.([0-9]+)-([0-9]+)\][^\n]*\n',t,re.M))
    out={}
    for k,m in enumerate(hs):
        end=hs[k+1].start() if k+1<len(hs) else len(t)
        bloc=t[m.end():end]
        bloc=re.split(r'^EXPLANATION',bloc,flags=re.M)[0]
        paras=[];skip=False
        for par in re.split(r'\n(?:[ \t]*\n)+',bloc.strip('\n')):
            if not par.strip(): continue
            if skip:
                if par.rstrip().endswith(']'): skip=False
                continue
            if re.match(r'\s*\[(Footnote|Sidenote|Transcriber)',par):
                if not par.rstrip().endswith(']'): skip=True
                continue
            if par.startswith(' '):   # argument de la fable (en retrait), signalé
                print('RETRAIT',m.group(1),m.group(2),par.strip()[:90].replace('\n',' '),file=sys.stderr); continue
            paras.append(par)
        out[f'{m.group(1)}.{m.group(2)}-{m.group(3)}']=paras
    return out
def clean(p):
    p=re.sub(r'\[[0-9]+\]','',p); p=p.replace('{','').replace('}','').replace('_','')
    return re.sub(r'\s+',' ',p).strip()
if __name__=='__main__':
    F=fables(sys.argv[1])
    for k in sys.argv[2:]:
        print('=====',k,sum(len(p) for p in F[k]))
        for p in F[k]: print(clean(p)); print()
