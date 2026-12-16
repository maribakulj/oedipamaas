# profondeur hiérarchique des notations (champ C de notations.txt, CC0)
import pickle, sys
sys.path.insert(0,'.')
par={}; cur=None
for ln in open('/home/user/donnees/ressources/iconclass/notations.txt',encoding='utf-8'):
    ln=ln.rstrip('\n')
    if ln.startswith('N '): cur=ln[2:]
    elif ln.startswith('C ') : par[ln[2:]]=cur; 
    elif ln.startswith('; '): par[ln[2:]]=cur
def prof(n):
    d=0; seen=set()
    while n in par and n not in seen:
        seen.add(n); n=par[n]; d+=1
    return d
nots=set(par)|set(par.values())
D={n:prof(n) for n in nots if n}
pickle.dump((par,D),open('profondeur.pkl','wb'))
print(len(par),len(D),max(D.values()))
