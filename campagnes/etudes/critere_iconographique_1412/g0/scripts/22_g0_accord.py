"""G0 : accord entre annotateurs A et B, par sous-critère et pour le jugement global (κ de Cohen ternaire et binaire, AC1 de Gwet, accord brut, IC95 par bootstrap sur les synsets),
cohérence (test-retest) sur les 25 doublons cachés pour chaque annotateur, indicateurs de recevabilité (C1 de l'étude : κ ≥ 0,67 et borne inférieure ≥ 0,60 ; test-retest ≥ 0,85 ;
« incertain » ≤ 15 %), et feuille d'adjudication à l'aveugle des désaccords (avis mélangés, sans indication d'annotateur). Les seuils sont ceux de l'étude, figés ; ce script ne les modifie pas.
Python : calcul statistique hors moteur, lecture seule. usage : python3 -I 22_g0_accord.py <g0>   (lit g0/annotations/A.json et B.json ; écrit g0/adjudication/)"""
import json, sys, random
from collections import Counter
G = sys.argv[1]
CH = ("representable", "litteral", "usuel", "e3_global"); V = ("oui", "non", "incertain")
kg = json.load(open(f"{G}/cle/cle_g0.json"))["elements"]
feuille = {e["id"]: e for e in json.load(open(f"{G}/feuilles/feuille_A.json"))["elements"]}
def charge(n):
    r = json.load(open(f"{G}/annotations/{n}.json")); err = []
    ids = [x.get("id") for x in r]
    if len(ids) != len(set(ids)): err.append("identifiants en double")
    if set(ids) != set(kg): err.append(f"identifiants différents de la feuille : manquants {len(set(kg)-set(ids))}, en trop {len(set(ids)-set(kg))}")
    for x in r:
        for c in CH:
            if x.get(c) not in V: err.append(f"{x.get('id')} : {c} = {x.get(c)!r}")
            if not str(x.get(c + "_motif", "")).strip(): err.append(f"{x.get('id')} : motif de {c} absent")
    return {x["id"]: x for x in r}, err
A, ea = charge("A"); B, eb = charge("B")
if ea or eb:
    print("ERREURS DE FORMAT", {"A": ea[:20], "B": eb[:20]}); sys.exit(1)
orig = sorted(i for i, e in kg.items() if not e["doublon_de"]); dup = {i: e["doublon_de"] for i, e in kg.items() if e["doublon_de"]}
def kappa(a, b, cats):
    n = len(a); po = sum(x == y for x, y in zip(a, b))/n; pe = sum((a.count(c)/n)*(b.count(c)/n) for c in cats)
    return (po-pe)/(1-pe) if pe < 1 else 1.0
def ac1(a, b, cats):
    n = len(a); po = sum(x == y for x, y in zip(a, b))/n; q = len(cats)
    pe = sum(((a.count(c)+b.count(c))/(2*n))*(1-(a.count(c)+b.count(c))/(2*n)) for c in cats)/(q-1)
    return (po-pe)/(1-pe) if pe < 1 else 1.0
rng = random.Random(20261214)
def boot(f, n, B_=2000):
    v = []
    for _ in range(B_):
        idx = [rng.randrange(n) for _ in range(n)]
        try: v.append(f(idx))
        except ZeroDivisionError: pass
    v.sort(); return [round(v[int(.025*len(v))], 3), round(v[int(.975*len(v))-1], 3)]
res = {"synsets_compares": len(orig), "champs": {}, "test_retest": {}}
for c in CH:
    a = [A[i][c] for i in orig]; b = [B[i][c] for i in orig]; n = len(a)
    ab = [x if x == "oui" else "autre" for x in a]; bb = [x if x == "oui" else "autre" for x in b]
    k3 = kappa(a, b, V); kb = kappa(ab, bb, ("oui", "autre")); g = ac1(a, b, V)
    res["champs"][c] = {"accord_brut": [sum(x == y for x, y in zip(a, b)), n], "kappa_ternaire": round(k3, 3), "IC95_kappa_ternaire": boot(lambda ix: kappa([a[k] for k in ix], [b[k] for k in ix], V), n),
        "kappa_binaire_oui_contre_reste": round(kb, 3), "IC95_kappa_binaire": boot(lambda ix: kappa([ab[k] for k in ix], [bb[k] for k in ix], ("oui", "autre")), n),
        "AC1_ternaire": round(g, 3), "IC95_AC1": boot(lambda ix: ac1([a[k] for k in ix], [b[k] for k in ix], V), n),
        "marges_A": dict(Counter(a)), "marges_B": dict(Counter(b)), "matrice_A_B": {f"{x}|{y}": m for (x, y), m in sorted(Counter(zip(a, b)).items())},
        "part_incertain_A_B": [round(a.count("incertain")/n, 3), round(b.count("incertain")/n, 3)],
        "desaccords_polaires_oui_non": sum({x, y} == {"oui", "non"} for x, y in zip(a, b))}
    rt = {}
    for nom, S in (("A", A), ("B", B)):
        x = [S[d][c] for d in dup]; y = [S[o][c] for o in dup.values()]
        rt[nom] = {"accord": [sum(u == v for u, v in zip(x, y)), len(x)], "kappa": round(kappa(x, y, V), 3) if len(set(x+y)) > 1 else None}
    tot = sum(r["accord"][0] for r in rt.values()); ntot = sum(r["accord"][1] for r in rt.values())
    rt["agrege"] = {"accord": [tot, ntot], "part": round(tot/ntot, 3)}
    res["test_retest"][c] = rt
    res["champs"][c]["recevabilite_C1"] = {"kappa_>=_0,67": k3 >= .67, "borne_inf_>=_0,60": res["champs"][c]["IC95_kappa_ternaire"][0] >= .60,
        "test_retest_>=_0,85": rt["agrege"]["part"] >= .85, "incertain_<=_15_%": max(res["champs"][c]["part_incertain_A_B"]) <= .15}
# adjudication à l'aveugle : tout désaccord sur l'un des quatre champs
r2 = random.Random("adjudication-g0-20261214"); des = []
for i in orig:
    diff = [c for c in CH if A[i][c] != B[i][c]]
    if diff:
        av = [A[i], B[i]]; r2.shuffle(av)
        f = feuille[i]
        des.append({"id": i, "lemmes_en": f["lemmes_en"], "glose_en": f["glose_en"], "hyperonymes": f["hyperonymes"], "champs_en_desaccord": diff,
                    "avis": [{k: v for k, v in a_.items() if k != "id"} for a_ in av]})
r2.shuffle(des)
res["synsets_en_desaccord"] = len(des); res["desaccords_par_champ"] = {c: sum(c in d["champs_en_desaccord"] for d in des) for c in CH}
json.dump({"titre": "Adjudication G0 (à l'aveugle) : pour chaque champ en désaccord, rends la valeur adjugée ; pour les autres champs reprends la valeur commune", "elements": des},
          open(f"{G}/adjudication/feuille_adjudication.json", "w"), ensure_ascii=False, indent=1)
json.dump(res, open(f"{G}/adjudication/accord_avant_adjudication.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps({c: {k: v for k, v in r.items() if k in ("accord_brut", "kappa_ternaire", "IC95_kappa_ternaire", "kappa_binaire_oui_contre_reste", "AC1_ternaire", "recevabilite_C1")} for c, r in res["champs"].items()}, ensure_ascii=False, indent=1))
print("retest", {c: res["test_retest"][c]["agrege"] for c in CH}, "desaccords", len(des))
