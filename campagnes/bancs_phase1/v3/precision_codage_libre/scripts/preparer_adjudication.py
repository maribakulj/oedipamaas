"""Accord avant adjudication (kappa de Cohen) et feuille d'adjudication à l'aveugle.
N'utilise que les feuilles et les annotations : ni strate, ni moteur, ni clé."""
import json, random, sys, os
D = sys.argv[1]; OUT = sys.argv[2]
def kappa(a, b, cats):
    n = len(a); po = sum(x == y for x, y in zip(a, b)) / n
    pe = sum((a.count(c) / n) * (b.count(c) / n) for c in cats)
    return (po - pe) / (1 - pe) if pe < 1 else 1.0
res = {}
for l in ("fr", "en"):
    f = json.load(open(f"{D}/feuilles/{l}.json"))["elements"]
    A = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}
    B = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    ids = [e["id"] for e in f]; assert set(ids) == set(A) == set(B)
    ra = [A[i]["reponse"] for i in ids]; rb = [B[i]["reponse"] for i in ids]
    sa = [A[i]["reponse"] + "/" + A[i].get("specificite", "") for i in ids]
    sb = [B[i]["reponse"] + "/" + B[i].get("specificite", "") for i in ids]
    res[l] = {"n": len(ids), "accord_brut": sum(x == y for x, y in zip(ra, rb)),
              "kappa_reponse": round(kappa(ra, rb, ["juste", "fausse", "indecidable"]), 4),
              "accord_avec_specificite": sum(x == y for x, y in zip(sa, sb)),
              "desaccords_reponse": [i for i in ids if A[i]["reponse"] != B[i]["reponse"]],
              "desaccords_specificite_seule": [i for i in ids if A[i]["reponse"] == B[i]["reponse"] == "juste" and A[i].get("specificite") != B[i].get("specificite")]}
    rng = random.Random(f"adjudication-20261214-{l}")
    el = []
    for e in f:
        i = e["id"]
        if i in res[l]["desaccords_reponse"] or i in res[l]["desaccords_specificite_seule"]:
            avis = [A[i], B[i]]; rng.shuffle(avis)
            el.append(dict(e, avis=[{k: v for k, v in a.items() if k != "id"} for a in avis]))
    rng.shuffle(el)
    json.dump({"langue_du_texte": l, "elements": el}, open(f"{OUT}/adjudication_{l}.json", "w"), ensure_ascii=False, indent=1)
json.dump(res, open(f"{D}/adjudication/accord_avant_adjudication.json", "w"), ensure_ascii=False, indent=1)
for l in res: print(l, {k: (v if not isinstance(v, list) else len(v)) for k, v in res[l].items()})
