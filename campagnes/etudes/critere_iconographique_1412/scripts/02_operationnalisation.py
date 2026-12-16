"""E3 : opérationnalisations sans jugement humain, mesure EXPLORATOIRE sur les éléments X7.1 (même échantillon que celui qui a suggéré E3 :
aucune conclusion de généralisation). Justification Python : expérimentation hors moteur, lecture seule de bases textuelles (WordNet prolog,
index des définitions Iconclass 0.3, cartels), AUC et bootstrap ; ne charge pas le K (k.pl n'est jamais ouvert).
usage : python3 -I 02_operationnalisation.py <dossier_x71> <dossier_precision> <donnees> <sortie.json>"""
import json, re, sys, math, random
from collections import Counter, defaultdict
D, P, DON, OUT = sys.argv[1:5]
rng = random.Random(20261214)
# ---------- WordNet (base/wordnet.pl) ----------
S = defaultdict(list); HYP = defaultdict(set); LEX = {}
for ln in open(f"{DON}/base/wordnet.pl", encoding="utf8"):
    if ln.startswith("s("):
        m = re.match(r"s\((\d+),(\d+),'((?:[^']|'')*)',(\w),(\d+),(\d+)\)\.", ln)
        if m: S[int(m[1])].append((m[3].replace("''", "'"), int(m[6])))
    elif ln.startswith("hyp(") or ln.startswith("ins("):
        m = re.match(r"(?:hyp|ins)\((\d+),(\d+)\)\.", ln)
        if m: HYP[int(m[1])].add(int(m[2]))
    elif ln.startswith("lexfile("):
        m = re.match(r"lexfile\((\d+),\s*'([^']+)'\)\.", ln)
        if m: LEX[int(m[1])] = m[2]
def ancestors(s, maxd=50):
    seen = {}; fr = [s]; d = 0
    while fr and d < maxd:
        d += 1; nx = []
        for x in fr:
            for y in HYP.get(x, ()):
                if y not in seen: seen[y] = d; nx.append(y)
        fr = nx
    return seen
PHYS, ABS = 100001930, 100002137
# ---------- index des définitions Iconclass (sens/5) ----------
SENS = defaultdict(lambda: defaultdict(set))   # synset -> notation -> origines
TAILLE = defaultdict(dict)   # synset -> notation -> plus petite taille de liste de sens candidats du mot de libellé
rx = re.compile(r"sens\('((?:[^']|'')*)',\s*(\w+),\s*(?:'(?:[^']|'')*'|[^,]+),\s*\[([\d,]*)\],\s*\[([^\]]*)\]\)\.")
nl = 0
for ln in open(f"{DON}/base/definitions_index.pl", encoding="utf8"):
    if ln.startswith("sens("):
        m = rx.match(ln)
        if not m: continue
        nl += 1
        L = [x for x in m[3].split(",") if x]
        for sy in L:
            nt = m[1].replace("''", "'")
            SENS[int(sy)][nt].update(m[4].replace(" ", "").split(","))
            TAILLE[int(sy)][nt] = min(TAILLE[int(sy)].get(nt, 99), len(L))
# ---------- art-corpus anglais (cartels) : fréquence de lemme ----------
CNT = Counter(); NTOK = 0
for f in ("chicago", "cleveland"):
    for ln in open(f"{DON}/cartels/{f}.jsonl", encoding="utf8"):
        for w in re.findall(r"[a-z]+", (json.loads(ln).get("description") or "").lower()):
            CNT[w] += 1; NTOK += 1
def artfreq(s):
    best = 0
    for lem, _ in S.get(s, []):
        if " " in lem or "_" in lem: continue
        l = lem.lower(); best = max(best, CNT[l] + CNT[l+"s"] + CNT[l+"es"])
    return best
def tagsum(s): return sum(t for _, t in S.get(s, []))
# ---------- référence X7.1 ----------
cle = json.load(open(f"{D}/cle/cle_x71.json"))
adj = {d["id"]: d for d in json.load(open(f"{D}/adjudication/decisions_x71.json"))}
ref = {}
for l in ("fr", "en"):
    a = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_A.json"))}
    b = {r["id"]: r for r in json.load(open(f"{D}/annotations/{l}_B.json"))}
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
def anc_prefix(n1, n2):  # n2 est ancêtre, descendant ou identique à n1 (préfixe de notation)
    a, b = n1.replace("(", "").replace(")", ""), n2.replace("(", "").replace(")", "")
    return a.startswith(b) or b.startswith(a)
def s1(s, notation, mode):
    """mode = <mesure>[:<exclusion>] ; mesure in tout|frac|resolu ; exclusion in -|notation|lignee|division"""
    base, _, ex = mode.partition(":"); ex = ex or "-"
    d = SENS.get(s, {})
    nn = notation.replace("(", "").replace(")", "")
    def garde(n):
        if ex == "-": return True
        if ex == "notation": return n != notation
        if ex == "lignee": return not anc_prefix(notation, n)
        if ex == "division": return n[:2] != nn[:2]
    ns = [n for n in d if garde(n)]
    if base == "tout": return len(ns)
    if base == "frac": return sum(1.0/TAILLE[s][n] for n in ns)
    if base == "resolu": return sum(1 for n in ns if TAILLE[s][n] <= 2)
def s1h(s, notation, mode, k=2):
    tot = s1(int(s), notation, mode)
    for a, dd in ancestors(int(s), k).items(): tot += s1(a, notation, mode)
    return tot
def auc(pos, neg):
    if not pos or not neg: return None
    w = 0
    for p in pos:
        for n in neg: w += 1 if p > n else .5 if p == n else 0
    return w/(len(pos)*len(neg))
rows = []
for i, c in cle.items():
    s0 = c["s0"]; r = ref[i]
    if not s0.isdigit(): continue
    si = int(s0); an = ancestors(si)
    for ap in c["appuis"]:
        rows.append(dict(i=i, l=c["langue"], fiche=(c["langue"], c["fiche"]), s0=si, notation=ap["notation"], cl=classe(r, ap, s0), e3=r["e3"], e1=r["e1"], e2=r.get("e2","absent"),
            lex=LEX.get(si, "?"), phys="physique" if PHYS in an else "abstrait" if ABS in an else "autre",
            depth=max(an.values(), default=0), tag=math.log1p(tagsum(si)), art=math.log1p(artfreq(si)) if c["langue"] == "en" else None))
FEATS = {}
def build(rows):
    for r in rows:
        r["f_lex_phys"] = 1.0 if r["phys"] == "physique" else 0.0
        r["f_depth"] = r["depth"]; r["f_tag"] = r["tag"]
        r["f_art"] = r["art"]
        for base in ("tout", "frac", "resolu"):
            for ex in ("-", "notation", "lignee", "division"):
                r[f"f_S1_{base}:{ex}"] = math.log1p(s1(r["s0"], r["notation"], f"{base}:{ex}"))
        for ex in ("-", "lignee", "division"):
            r[f"f_S1h_tout:{ex}"] = math.log1p(s1h(r["s0"], r["notation"], f"tout:{ex}"))
build(rows)
# encodage cible du fichier lexicographique, leave-sense-out (sur E3 final oui/non)
by_lex = defaultdict(list)
for r in rows:
    if r["e3"] in ("oui","non"): by_lex[r["lex"]].append(r)
glob = sum(r["e3"]=="oui" for v in by_lex.values() for r in v)/sum(len(v) for v in by_lex.values())
for r in rows:
    pool = [x for x in by_lex.get(r["lex"], []) if x["s0"] != r["s0"] and x["fiche"] != r["fiche"]]
    k = sum(x["e3"]=="oui" for x in pool); n = len(pool)
    r["f_lexname_loo"] = (k + 3*glob)/(n + 3)
names = ["f_lex_phys","f_lexname_loo","f_depth","f_tag","f_art"] + [f"f_S1_{b}:{e}" for b in ("tout","frac","resolu") for e in ("-","notation","lignee","division")] + [f"f_S1h_tout:{e}" for e in ("-","lignee","division")]
res = {"sens_lus_definitions_index": nl, "synsets_dans_definitions_index": len(SENS), "tokens_cartels": NTOK, "lignes": len(rows),
       "lexnames_s0": dict(Counter(r["lex"] for r in {x["s0"]: x for x in rows}.values())), "auc": {}, "E3_oui_par_lexname": {}, "E3_oui_par_phys": {}}
def cluster_boot(R, feat, tgt_pos, tgt_neg, B=2000):
    fiches = sorted({r["fiche"] for r in R}); by = defaultdict(list)
    for r in R: by[r["fiche"]].append(r)
    vals = []
    for _ in range(B):
        Rb = [r for f in (rng.choice(fiches) for _ in fiches) for r in by[f]]
        p = [r[feat] for r in Rb if tgt_pos(r) and r[feat] is not None]; n = [r[feat] for r in Rb if tgt_neg(r) and r[feat] is not None]
        a = auc(p, n)
        if a is not None: vals.append(a)
    vals.sort(); return [round(vals[int(.025*len(vals))], 3), round(vals[int(.975*len(vals))], 3)] if vals else None
for l in ("fr", "en", "tous"):
    R = [r for r in rows if l == "tous" or r["l"] == l]
    out = {}
    for f in names:
        Rf = [r for r in R if r[f] is not None]
        if not Rf: continue
        # cible 1 : E3 humain oui vs non (éléments : on dédoublonne par élément)
        E = list({r["i"]: r for r in Rf if r["e3"] in ("oui","non")}.values())
        a1 = auc([r[f] for r in E if r["e3"]=="oui"], [r[f] for r in E if r["e3"]=="non"])
        # cible 2 : appui correct vs erroné
        a2 = auc([r[f] for r in Rf if r["cl"]=="ok"], [r[f] for r in Rf if r["cl"]!="ok"])
        out[f] = {"AUC_vs_E3_humain": round(a1, 3) if a1 is not None else None, "n_elements_E3": len(E),
                  "AUC_vs_appui_correct": round(a2, 3) if a2 is not None else None, "n_ok": sum(r["cl"]=="ok" for r in Rf),
                  "IC95_fiche_appui_correct": cluster_boot(Rf, f, lambda r: r["cl"]=="ok", lambda r: r["cl"]!="ok", 1000)}
    # référence : E3 humain comme prédicteur de la correction des appuis
    hum = [(1.0 if r["e3"]=="oui" else 0.5 if r["e3"]=="incertain" else 0.0, r["cl"]) for r in R]
    out["E3_humain_lui_meme"] = {"AUC_vs_appui_correct": round(auc([h for h, c in hum if c=="ok"], [h for h, c in hum if c!="ok"]), 3)}
    res["auc"][l] = out
    # tableaux simples
    E = list({r["i"]: r for r in R}.values())
    res["E3_oui_par_lexname"][l] = {k: [sum(1 for r in E if r["lex"]==k and r["e3"]=="oui"), sum(1 for r in E if r["lex"]==k)] for k in sorted({r["lex"] for r in E})}
    res["E3_oui_par_phys"][l] = {k: [sum(1 for r in E if r["phys"]==k and r["e3"]=="oui"), sum(1 for r in E if r["phys"]==k)] for k in ("physique","abstrait","autre")}
    ap = R
    res.setdefault("appuis_ok_par_phys", {})[l] = {k: [sum(1 for r in ap if r["phys"]==k and r["cl"]=="ok"), sum(1 for r in ap if r["phys"]==k)] for k in ("physique","abstrait","autre")}
    # part des s0 couverts par l'index Iconclass, selon la classe
    res.setdefault("couverture_S1", {})[l] = {c: {m: [sum(1 for r in R if r["cl"]==c and r[f"f_S1_tout:{m}"]>0), sum(1 for r in R if r["cl"]==c)] for m in ("-","notation","lignee","division")} for c in ("ok","E1","E2","K")}
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1))
