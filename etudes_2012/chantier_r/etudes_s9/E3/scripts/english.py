import re,html,sys
def events(path):
    """Liste ordonnée d'événements : ('livre',n) ('card',book,n) ('tale',book,ed,nom) ('l',book,texte)."""
    t=open(path,encoding='utf-8').read()
    book=0; last=0; ev=[]
    for m in re.finditer(r'<div1 type="Book" n="(\d+)"|<milestone n="(\d+)" unit="card" />|<milestone ed="(\w+)" n="([^"]*)" unit="tale" />|<l n="tr">(.*?)</l>',t,re.S):
        if m.group(1): book=int(m.group(1)); last=0; ev.append(('livre',book)); continue
        if m.group(2):
            n=int(m.group(2))
            if n<last and not (ev and ev[-1][0]=='livre'): book+=1; ev.append(('livre',book))
            last=n; ev.append(('card',book,n)); continue
        if m.group(3): ev.append(('tale',book,m.group(3),m.group(4))); continue
        txt=html.unescape(re.sub(r'\s+',' ',re.sub(r'<[^>]+>','',m.group(5)))).strip()
        ev.append(('l',book,txt))
    return ev
def idx(ev,book,marker):
    kind,_,val=marker.partition(':')
    for i,e in enumerate(ev):
        if e[0]=='card' and kind=='card' and e[1]==book and e[2]==int(val): return i
        if e[0]=='tale' and kind=='tale' and e[1]==book and e[2]=='More' and e[3]==val: return i
    raise KeyError((book,marker))
def segment(ev,book,start,end):
    i=idx(ev,book,start)
    if end=='fin_livre':
        j=next((k for k in range(i,len(ev)) if ev[k][0]=='livre' and k>i), len(ev))
    else: j=idx(ev,book,end)
    return [e[2] for e in ev[i:j] if e[0]=='l']
if __name__=='__main__':
    ev=events(sys.argv[1]); book=int(sys.argv[2])
    for i,e in enumerate(ev):
        if e[0] in('card','tale') and e[1]==book:
            nxt=next((x[2] for x in ev[i+1:i+8] if x[0]=='l'),'')
            print(e[2:],'|',nxt[:60])
