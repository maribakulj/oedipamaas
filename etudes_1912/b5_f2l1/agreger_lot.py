"""Étude B5 / F2-L1 : agrégation des sorties de lot_f8.pl (mode complet, F8 générées). python3 -I agreger_lot.py"""
import glob, json, math, re, collections
RANG = {"etablie": 2, "etablie_sous_hypotheses": 1}
def wilson(k, n, z=1.96):
    if n == 0: return (float("nan"),)*2
    p = k/n; d = 1+z*z/n; c = (p + z*z/(2*n))/d; h = z*math.sqrt(p*(1-p)/n + z*z/(4*n*n))/d
    return (100*(c-h), 100*(c+h))
ref162 = set(json.load(open("liste_162.json")))
L = []
for f in sorted(glob.glob("sorties_lot/f8_*.tsv")):
    for l in open(f):
        Id, meta, st, stm, vkm, cr, rs, nh = l.rstrip("\n").split("\t")
        var = re.search(r"variante\(v\((\w+),(\w+)\)\)", meta).groups()
        L.append(dict(id=Id, var=var, st=st, stm=stm, vkm=vkm, cr=cr, rs=rs))
n = len(L)
pf = {x["id"] for x in L if RANG.get(x["st"], 0) > RANG.get(x["stm"], 0)}
print("instances complet :", n)
print("K plus fort que K- (noyau, ce lot) :", len(pf), "; égal à la liste O1 du 17/12 :", pf == ref162)
et = [x for x in L if x["st"] == "etablie"]
ce = [x for x in et if x["cr"].startswith("d(depend")]
cc = [x for x in et if ",contamine," in x["cr"]]
cx = [x for x in et if re.match(r"d\(\w+,depend,", x["cr"])]
ci = [x for x in et if re.match(r"d\(\w+,indetermine,", x["cr"])]
print("etablie sous K :", len(et))
print("C_E = depend :", len(ce), "; ensemble = K plus fort :", {x["id"] for x in ce} == pf)
print("vérificateur rejette la preuve de K sous K- :", sum(x["vkm"] == "rejete" for x in et), "; = C_E :", {x["id"] for x in et if x["vkm"] == "rejete"} == {x["id"] for x in ce})
print("C_C = contamine :", len(cc), "; C_E ⊆ C_C :", {x["id"] for x in ce} <= {x["id"] for x in cc})
print("C_X = depend :", len(cx), "; indetermine :", len(ci), "; C_E(INC-5) ⊆ C_X ⊆ C_C :", {x["id"] for x in ce} <= {x["id"] for x in cx} <= {x["id"] for x in cc})
print("C_C sans C_E (chemin réfuté sans arête réfutée retirable) :", len({x["id"] for x in cc} - {x["id"] for x in ce}))
k, m = len(ce), len(et)
print(f"part de C_E parmi les etablie : {k}/{m} = {100*k/m:.1f} % [{wilson(k,m)[0]:.1f} ; {wilson(k,m)[1]:.1f}]")
nconf = sum(1 for x in L if x["rs"] != "[]")
print(f"part de C_E parmi les instances à conflit : {k}/{nconf} = {100*k/nconf:.1f} % [{wilson(k,nconf)[0]:.1f} ; {wilson(k,nconf)[1]:.1f}]")
c = collections.Counter((x["var"], x["st"], x["cr"].split(",[")[0] if x["cr"] != "-" else "-") for x in L)
for key, v in sorted(c.items()): print(v, key)
