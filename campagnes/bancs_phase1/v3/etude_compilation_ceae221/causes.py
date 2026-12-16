import sys; sys.path.insert(0,'.')
from charge import *
def cause_atome(a, lecture):
    if a["sorte"] == "lexical":
        if a["candidats"] == 0: return "lecteur"
        sans, avec = a["sans_sens"], a["mots_candidats"] - a["sans_sens"]
        if lecture == "litterale":
            if sans > 0: return "lexicalisation"
            return "connaissances" if a["atteignant"] == 0 else "non_attribuee"
        if sans == a["mots_candidats"]: return "lexicalisation"
        return "connaissances" if a["atteignant"] == 0 else "non_attribuee"
    if a["sorte"] in ("role", "nom"):
        return "lecteur" if a["candidats"] == 0 else "non_attribuee"
    return "non_attribuee"
def causes_sans_regle1(p, lecture="litterale"):
    """Attribution du § 9 sans la règle 1 (compilation) : étape 2 à 4."""
    st, cp = p["st"], p["cp"]
    if st == "inconnue":
        at = [a for a in cp.get("atomes", []) if not a.get("satisfait")]
        if not at: return {"representation"}
        return {cause_atome(a, lecture) for a in at}
    return {"autre_"+st}
if __name__=="__main__":
    res,P=charger('c4')
    om=omissions(P)
    for l in ('fr','en'):
        for grp,flt in (("non compilee",lambda p:p['comp']!='compilee'),("compilee",lambda p:p['comp']=='compilee')):
            o=[p for p in om if p['langue']==l and flt(p)]
            for lec in ("litterale","stricte"):
                cnt=collections.Counter(); ch=collections.Counter()
                for p in o:
                    cs=causes_sans_regle1(p,lec)
                    cnt[tuple(sorted(cs))]+=1
                    for c in cs: ch[c]+=1
                print(l,grp,len(o),lec,dict(cnt.most_common()),'| chaque:',dict(ch))
