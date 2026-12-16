"""Accord par question (kappa de Cohen) et feuille d'adjudication à l'aveugle des désaccords (X7.1 dev)."""
import json, random, sys
D, OUT = sys.argv[1], sys.argv[2]
CATS = ["oui", "non", "incertain"]
def kappa(a, b):
    n = len(a)
    if n == 0: return None
    po = sum(x == y for x, y in zip(a, b)) / n
    pe = sum((a.count(c)/n)*(b.count(c)/n) for c in CATS + ["absent"])
    return round((po-pe)/(1-pe), 4) if pe < 1 else 1.0
res = {}
for l in ("fr", "en"):
    F = {e["id"]: e for e in json.load(open(f"{D}/feuilles/sens_{l}.json"))["elements"]}
    A = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}
    B = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    assert set(F) == set(A) == set(B)
    ids = sorted(F); r = {}
    for q in ("e1", "e2", "e3"):
        a = [A[i].get(q, "absent") for i in ids]; b = [B[i].get(q, "absent") for i in ids]
        r[q] = {"n": len(ids), "accord": sum(x == y for x, y in zip(a, b)), "kappa": kappa(a, b)}
    ka, kb = [], []
    for i in ids:
        for sn in (A[i].get("k") or {}):
            ka.append(A[i]["k"][sn]); kb.append(B[i]["k"][sn])
    r["k"] = {"n": len(ka), "accord": sum(x == y for x, y in zip(ka, kb)), "kappa": kappa(ka, kb)}
    des = []
    for i in ids:
        diff = [q for q in ("e1", "e2", "e3") if A[i].get(q) != B[i].get(q)]
        diff += [f"k:{sn}" for sn in (A[i].get("k") or {}) if A[i]["k"][sn] != B[i]["k"][sn]]
        if diff: des.append((i, diff))
    r["elements_en_desaccord"] = len(des)
    res[l] = r
    rng = random.Random(f"adjudication-x71-20261214-{l}")
    el = []
    for i, diff in des:
        av = [A[i], B[i]]; rng.shuffle(av)
        el.append(dict(F[i], questions_en_desaccord=diff, avis=[{k: v for k, v in a.items() if k != "id"} for a in av]))
    rng.shuffle(el)
    json.dump({"langue_du_texte": l, "elements": el}, open(f"{OUT}/adjudication_x71_{l}.json", "w"), ensure_ascii=False, indent=1)
json.dump(res, open(f"{D}/adjudication/accord_avant_adjudication.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1))
