import sys, pickle; sys.path.insert(0,'.')
from classif import *
rows=lire('tsv/apres.tsv'); avant={ (r['n'],r['l']):r for r in lire('tsv/avant.tsv') }
lab=lire_labels(); lib=lire_lib()
for r in rows:
    r['lab']=lab[(r['n'],r['l'])]
    r['av']=avant[(r['n'],r['l'])]['st']
    if r['st']!='compilee':
        r['B']=attribuer(r, lib.get((r['n'],r['l']),[]), r['lab'])
    else: r['B']=set()
    for k in ('rs','fs'): pass
pickle.dump(rows,open('lignes.pkl','wb'))
print(len(rows)); import classif; print(classif.ORIG)
