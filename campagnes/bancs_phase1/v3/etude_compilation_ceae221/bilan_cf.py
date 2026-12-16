import sys,json; sys.path.insert(0,'.')
from charge import *
CONC=('etablie','etablie_sous_hypotheses')
def charge_cf(cid):
    res,P=charger(cid)
    cf={(x['id'],str(x['n'])):x for x in json.load(open(f'sortie_cf3_{cid}.json'))}
    def st(p,v):
        vs=cf[p['k']]['variantes']
        return vs[v]['statut'] if v in vs else vs['suff']['statut']
    return res,P,cf,st
if __name__=="__main__":
    for cid in ('c2','c3','c4'):
        res,P,cf,st=charge_cf(cid)
        bad=[p['k'] for p in P if cf[p['k']]['variantes']['suff']['statut']!=p['st']]
        print('==',cid,'contrôle suff/outil : désaccords',len(bad))
        # nécessaire : nombre de conclusions par langue
        for v in ('suff','nec'):
            C=collections.Counter((p['langue'],st(p,v)) for p in P)
            print(' ',v,{f"{l}:{s}":n for (l,s),n in sorted(C.items())})
        # liens
        for v in ('liens_pp_verbe','liens_conj','liens_tous','suff_forme'):
            T=collections.Counter()
            for p in P:
                a,b=p['st'],st(p,v)
                if a!=b: T[(p['langue'],a+'->'+b,p['ref'])]+=1
            gain=sum(n for (l,t,r),n in T.items() if t.split('->')[1] in CONC and t.split('->')[0] not in CONC)
            perte=sum(n for (l,t,r),n in T.items() if t.split('->')[0] in CONC and t.split('->')[1] not in CONC)
            print(' ',v,'changements',sum(T.values()),'gagnées',gain,'perdues',perte)
            for k,n in sorted(T.items()): print('      ',k,n)
