"""Mesures du protocole de précision (c5) à partir des décisions adjugées.
Référence = accord des deux annotateurs, ou décision de l'adjudicateur en cas de désaccord.
Précision = juste/(juste+fausse), intervalle de Wilson 95 %. Estimation par langue pondérée
par les effectifs de strate (tirage stratifié ; intervalle par approximation normale stratifiée)."""
import json, math, sys
from collections import defaultdict
D = sys.argv[1]
cle = json.load(open(f"{D}/echantillon/cle.json"))
eff = json.load(open(f"{D}/echantillon/population_effectifs.json"))["effectifs_par_langue_strate"]
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions.json"))}
def wilson(k, n, z=1.96):
    if n == 0: return None
    p = k / n; den = 1 + z*z/n; c = (p + z*z/(2*n)) / den
    h = z * math.sqrt(p*(1-p)/n + z*z/(4*n*n)) / den
    return [round(c - h, 4), round(c + h, 4)]
ref = {}; origine = defaultdict(int)
for l in ("fr", "en"):
    A = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}
    B = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
    for i in A:
        a, b = A[i], B[i]
        if a["reponse"] == b["reponse"] and a.get("specificite") == b.get("specificite"):
            ref[i] = {"reponse": a["reponse"], "specificite": a.get("specificite")}; origine["accord"] += 1
        else:
            d = adj[i]; ref[i] = {"reponse": d["reponse"], "specificite": d.get("specificite")}; origine["adjuge"] += 1
assert set(ref) == set(cle)
G = defaultdict(lambda: defaultdict(int))
for i, r in ref.items():
    c = cle[i]
    for g in (f"{c['langue']}", f"{c['langue']}|{c['strate']}", f"{c['langue']}|{c['strate']}|{c['type_de_texte']}",
              f"{c['langue']}|{c['strate']}|statut={c['statut_moteur']}"):
        G[g][r["reponse"]] += 1
        if r["reponse"] == "juste" and r["specificite"] == "trop_generale": G[g]["trop_generale"] += 1
out = {"origine_de_la_reference": dict(origine), "groupes": {}}
for g in sorted(G):
    j, f, ind = G[g]["juste"], G[g]["fausse"], G[g]["indecidable"]
    out["groupes"][g] = {"juste": j, "fausse": f, "indecidable": ind, "trop_generale": G[g]["trop_generale"],
                         "precision": round(j/(j+f), 4) if j+f else None, "wilson95": wilson(j, j+f)}
for l in ("fr", "en"):
    N = sum(eff[f"{l}|{s}"] for s in ("S1", "S2")); p = 0; v = 0
    for s in ("S1", "S2"):
        g = out["groupes"][f"{l}|{s}"]; n = g["juste"] + g["fausse"]; ph = g["precision"]; w = eff[f"{l}|{s}"] / N
        p += w * ph; v += w*w * ph*(1-ph) / n * (1 - n/eff[f"{l}|{s}"])
    out[f"estimation_ponderee_{l}"] = {"precision": round(p, 4), "ic95_normal": [round(p-1.96*math.sqrt(v), 4), round(p+1.96*math.sqrt(v), 4)],
                                       "poids_S1": round(eff[f'{l}|S1']/N, 4)}
json.dump(out, open(f"{D}/adjudication/mesures.json", "w"), ensure_ascii=False, indent=1)
for g, x in out["groupes"].items(): print(f"{g:32s} j={x['juste']:3d} f={x['fausse']:3d} i={x['indecidable']} tg={x['trop_generale']} P={x['precision']} {x['wilson95']}")
for l in ("fr", "en"): print(l, out[f"estimation_ponderee_{l}"])
print(out["origine_de_la_reference"])
