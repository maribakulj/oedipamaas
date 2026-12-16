"""Q1 (exhaustivité) : codes c5 que l'attestation d'exhaustivité des inventaires de sens rendrait certifiés
(une preuve dont la seule hypothèse est inventaire_non_exhaustif), par langue, strate, forme et statut de compilation de la
requête ; précision observée dans l'échantillon adjugé (precision_codage_libre). Lecture seule."""
import json, re, sys, collections
P, BASE, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
cle = json.load(open(f"{P}/echantillon/cle.json"))
padj = {d["id"]: d for d in json.load(open(f"{P}/adjudication/decisions.json"))}
ref = {}
for l in ("fr", "en"):
    A = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_A.json"))}
    B = {r["id"]: r for r in json.load(open(f"{P}/annotations/{l}_B.json"))}
    for i in A:
        ref[i] = A[i]["reponse"] if (A[i]["reponse"] == B[i]["reponse"] and A[i].get("specificite") == B[i].get("specificite")) else padj[i]["reponse"]
key = {(c["langue"], c["fiche"], c["type_de_texte"], c["notation"]): i for i, c in cle.items()}
strate = {}
for l in open(f"{P}/echantillon/population.jsonl"):
    r = json.loads(l); strate[(r["langue"], r["fiche"], r["texte"], r["notation"])] = r["strate"]
R = {}
for line in open(f"{BASE}/requetes_index.pl"):
    m = re.match(r"requete_compilee\('([^']+)', (fr|en), (\w+), requete\('[^']+',(.*?)\), requete\(.*, (\w+), \[", line)
    if m:
        f = m.group(4)
        forme = "ou" if f.startswith("ou(") else "et" if f.startswith("et(") else "type" if f.startswith("type(") else f.split("(")[0]
        R[(m.group(1), m.group(2))] = (forme, m.group(5))
pop = collections.Counter(); ech = collections.Counter()
for l in open(f"{P}/rejeu_6c9eadb/codage_preuves.jsonl"):
    x = json.loads(l)
    for c in x["conditionnels"]:
        if not any(frozenset(p["n"]) == {"inventaire_non_exhaustif"} for p in c["ps"]): continue
        k = (x["langue"], x["k"], x["g"], c["n"]); forme, st = R.get((c["n"], x["langue"]), ("?", "?"))
        g = (x["langue"], strate.get(k, "hors_population"), forme, st)
        pop[g] += 1
        if k in key: ech[g + (ref[key[k]],)] += 1
res = {"certifiables_population": {"|".join(k): v for k, v in sorted(pop.items())},
       "echantillon_adjuge": {"|".join(k): v for k, v in sorted(ech.items())}}
json.dump(res, open(f"{OUT}/resultats_q1.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1))
