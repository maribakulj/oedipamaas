"""Inventaire de la population c5 (rejeu 6c9eadb) disponible pour une généralisation d'E3 : textes/fiches non utilisés par X7.1, éléments (texte, nœud, sens témoin),
sens distincts nouveaux. Lecture seule. Python : dénombrement hors moteur. usage : python3 -I 07_inventaire_population.py <x71> <precision> <sortie.json>"""
import json, sys
from collections import Counter, defaultdict
D, P, OUT = sys.argv[1:4]
cle = json.load(open(f"{D}/cle/cle_x71.json"))
used_f = {(c["langue"], c["fiche"]) for c in cle.values()}
used_s = {c["s0"] for c in cle.values()}
pc = json.load(open(f"{P}/echantillon/cle.json")); used_codes = set(pc)
used_f_prec = {(v["langue"], v["fiche"]) for v in pc.values()}
res = defaultdict(lambda: Counter()); elems = defaultdict(set); senses = defaultdict(set); codes = defaultdict(set); texts = defaultdict(set)
allf = defaultdict(set)
for ln in open(f"{P}/rejeu_6c9eadb/codage_preuves.jsonl"):
    d = json.loads(ln); l = d["langue"]; f = (l, d["k"]); allf[l].add(d["k"])
    cat = "fiche_utilisee_X71" if f in used_f else "fiche_non_utilisee_X71"
    texts[(l, cat)].add((d["k"], d["g"]))
    for c in d.get("conditionnels", []):
        codes[(l, cat)].add((d["k"], d["g"], c["n"]))
        for p in c["ps"]:
            for a in p["j"]:
                elems[(l, cat)].add((d["k"], d["g"], a["o"], a["s0"])); senses[(l, cat)].add(a["s0"])
out = {}
for l in ("fr","en"):
    out[l] = {"fiches_total": len(allf[l]), "fiches_utilisees_X71": len({f for ll, f in used_f if ll == l})}
    for cat in ("fiche_utilisee_X71","fiche_non_utilisee_X71"):
        k = (l, cat)
        out[l][cat] = {"textes": len(texts[k]), "codes_conditionnels": len(codes[k]), "elements": len(elems[k]), "sens_distincts": len(senses[k]),
                       "sens_distincts_non_vus_dans_X71": len(senses[k]-used_s)}
json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(out, ensure_ascii=False, indent=1))
