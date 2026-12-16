"""E3 apporte-t-il quelque chose au-delà du rang de sens WordNet (premier sens = a priori de fréquence) ? Anglais seulement (le lemme du mot est fiable).
Rang = SenseNum de WordNet pour (synset du sens témoin, lemme du mot du texte). Mesure EXPLORATOIRE, même échantillon que celui qui a suggéré E3.
Python : calcul hors moteur. usage : python3 -I 11_redondance_rang.py <x71> <wordnet.pl> <sortie.json>"""
import json, re, sys, math
from collections import defaultdict, Counter
D, WN, OUT = sys.argv[1:4]
R = {}
for ln in open(WN, encoding="utf8"):
    m = re.match(r"s\((\d+),(\d+),'((?:[^']|'')*)',(\w),(\d+),(\d+)\)\.", ln)
    if m: R[(m[1], m[3].replace("''", "'").lower())] = int(m[5])
cle = json.load(open(f"{D}/cle/cle_x71.json")); adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
feu = {e["id"]: e for e in json.load(open(f"{D}/feuilles/sens_en.json"))["elements"]}
ref = {}
a = {r["id"]: r for r in json.load(open(f"{D}/annotations/en_A.json"))}; b = {r["id"]: r for r in json.load(open(f"{D}/annotations/en_B.json"))}
for i in a:
    same = all(a[i].get(q) == b[i].get(q) for q in ("e1","e2","e3")) and (a[i].get("k") or {}) == (b[i].get("k") or {})
    ref[i] = a[i] if same else adj[i]
POS = {"1":"n","2":"v","3":"a","4":"r","5":"s"}
def wn(s): return f"wn30:{s[1:]}-{POS[s[0]]}"
def classe(r, ap, s0):
    bad = {"non","incertain"}
    if r["e1"] in bad: return "E1"
    if r.get("e2") in bad: return "E2"
    if ap["k"] == "p" and ap.get("sn") != s0 and (r.get("k") or {})[wn(ap["sn"])] in bad: return "K"
    return "ok"
tab = Counter(); sans_rang = 0
for i, c in cle.items():
    if c["langue"] != "en" or not c["s0"].isdigit(): continue
    lem = feu[i]["mot"]["lemme"].lower(); rk = R.get((c["s0"], lem))
    for ap in c["appuis"]:
        cl = classe(ref[i], ap, c["s0"])
        if rk is None: sans_rang += 1; g = "rang inconnu"
        else: g = "rang 1" if rk == 1 else "rang 2-3" if rk <= 3 else "rang >= 4"
        tab[(g, "ok" if cl == "ok" else "erreur", ref[i]["e3"])] += 1
out = {"appuis_sans_rang": sans_rang}
for g in ("rang 1", "rang 2-3", "rang >= 4", "rang inconnu"):
    out[g] = {"ok": {e: tab[(g, "ok", e)] for e in ("oui","non","incertain")}, "erreur": {e: tab[(g, "erreur", e)] for e in ("oui","non","incertain")}}
json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(out, ensure_ascii=False, indent=1))
