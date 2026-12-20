"""E1 : relevé mécanique des présomptions d'accomplissement dans les preuves du moteur (protocole E1, ../PROTOCOLES.md).
Outil de mesure hors moteur (justification : LISTES.md, en tête). Lecture seule sur les sorties du moteur ; aucune règle du moteur
n'est appelée. Les classes (i)-(iv) et leurs listes viennent de LISTES.md (sha256 vérifié contre EMPREINTES.tsv).
Usage : python3 -I analyser.py DOSSIER_E1 [SORTIE.jsonl]
Écrit : analyse/lignes_codes.jsonl, analyse/erreurs.json, analyse/comptes.json, analyse/preuves_classes.jsonl."""
import json, sys, re, hashlib, collections
from pathlib import Path
sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from terme import parse, C, A

E1 = Path(sys.argv[1])
SORTIE = Path(sys.argv[2]) if len(sys.argv) > 2 else E1 / "sorties/brut.jsonl"
OUT = E1 / "analyse"; OUT.mkdir(exist_ok=True)
STATUTS_COND = ("etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation")   # contrat X1 (LISTES.md § 2)

# --- listes figées : LISTES.md, empreinte vérifiée -----------------------------------------------------------------------
lm = (E1 / "LISTES.md").read_bytes()
emp = dict(l.split("\t") for l in (E1 / "EMPREINTES.tsv").read_text(encoding="utf-8").splitlines()[1:])
if hashlib.sha256(lm).hexdigest() != emp["LISTES.md"]:
    raise SystemExit("LISTES.md modifié depuis le gel : arrêt")
blocs = [json.loads(b) for b in re.findall(r"```json\n(.*?)\n```", lm.decode("utf-8"), flags=re.S)]
SV = {int(k): v for k, v in blocs[0]["synsets_verbes"].items()}
SN = {int(k): v for k, v in blocs[0]["synsets_noms"].items()}
NOMS = blocs[1]["noms_evenement"]
ACC = {**{k: "verbe" for k in SV}, **{k: "nom" for k in SN}}

# --- requêtes compilées (types d'épisode) : lazy, scene / recit seulement -----------------------------------------------------
REQ = {}
pat = re.compile(r"requete_compilee\('([^']*)', (\w+), (scene|recit), ")
for l in open("/home/user/brouillons/e1/base_lecture/requetes_index.pl", encoding="utf-8"):
    m = pat.match(l)
    if m: REQ[(m.group(1), m.group(2))] = (m.group(3), l)
_cache = {}
def atomes_type(code, lq):
    """(genre, {(X, N)}) des atomes type(v(X), N) de la requête compilée (champs 4 et 5), ou None si pas scene/recit."""
    k = (code, lq)
    if k in _cache: return _cache[k]
    if k not in REQ: _cache[k] = None; return None
    genre, l = REQ[k]
    t = parse(l.strip().rstrip("."))
    out = set()
    def rec(x):
        if isinstance(x, C):
            if x.f == "type" and len(x.args) == 2 and isinstance(x.args[0], C) and x.args[0].f == "v" and isinstance(x.args[1], str):
                out.add((str(x.args[0].args[0]), str(x.args[1])))
            for a in x.args: rec(a)
        elif isinstance(x, list):
            for a in x: rec(a)
    rec(t.args[3]); rec(t.args[4])
    _cache[k] = (genre, out); return _cache[k]

def lien_lexical(lien):
    """Chaîne du lien lexical (liste d'entiers) ou None (sortie_noyau:lien_lexical/3). Lève ValueError si malformé."""
    def nd(x):   # un nœud : synset entier, ou mot(Langue, Mot) pour un mot sans sens (conservé en texte)
        return x if isinstance(x, int) else (f"mot({x.args[0]},{x.args[1]})" if isinstance(x, C) and x.f == "mot" else str(x))
    if isinstance(lien, C) and lien.f == "chemin":
        return [nd(x) for x in lien.args[1]]
    if isinstance(lien, C) and lien.f == "couverture":
        s0 = nd(lien.args[1]); chs = [[nd(x) for x in c] for c in lien.args[2]]
        cs = [c for c in chs if c and c[0] == s0]
        if len(cs) != 1: raise ValueError("couverture sans chaîne unique")
        return cs[0]
    return None

def classer_preuve(terme):
    t = parse(terme)
    if not (isinstance(t, C) and t.f == "preuve" and len(t.args) == 6): raise ValueError("forme de preuve inattendue")
    code = str(t.args[0])
    lg = [v for v in t.args[1] if isinstance(v, C) and v.f == "langues"]
    if len(lg) != 1: raise ValueError("langues absentes")
    LT, LQ = str(lg[0].args[0]), str(lg[0].args[1])
    ev_i, ev_ii, ev_dir = [], [], []
    for j in t.args[4]:
        if not (isinstance(j, C) and j.f == "j"): raise ValueError("jugement mal formé")
        at, ap = j.args[1], j.args[2]
        if not (isinstance(ap, C) and ap.f == "appui"): continue
        ch = lien_lexical(ap.args[3])
        if isinstance(at, C) and at.f == "type" and isinstance(at.args[0], C) and at.args[0].f == "v":
            X, N = str(at.args[0].args[0]), str(at.args[1])
            if N in NOMS.get(LQ, []):
                r = atomes_type(code, LQ)
                if r and r[0] in ("scene", "recit") and (X, N) in r[1]:
                    ev_i.append({"atome": f"type({X},{N})", "genre_requete": r[0], "mot": str(ap.args[3].args[0]) if ch else None, "chaine": ch})
        if isinstance(at, C) and at.f in ("evenement", "type") and ch:
            T = str(at.args[1]); W = str(ap.args[3].args[0])
            if len(ch) >= 2 and ch[-1] in ACC:
                ev_ii.append({"atome": f"{at.f}({T})", "mot": W, "chaine": ch, "liste": ACC[ch[-1]]})
            elif len(ch) == 1 and at.f == "evenement" and ch[0] in ACC:
                ev_dir.append({"atome": f"evenement({T})", "mot": W, "chaine": ch})
    cl = "iii" if ev_i and ev_ii else "i" if ev_i else "ii" if ev_ii else "iv"
    return {"classe": cl, "i": ev_i, "ii": ev_ii, "iv_evt_direct": ev_dir, "LT": LT, "LQ": LQ}

def classe_code(cls_acceptees):
    if "iv" in cls_acceptees: return "iv"
    s = set(cls_acceptees)
    return s.pop() if len(s) == 1 else "iii"

# --- lecture -----------------------------------------------------------------------------------------------------------------
index = json.load(open(E1 / "entrees/index.json", encoding="utf-8"))
docs = {}
for l in open(SORTIE, encoding="utf-8"):
    if l.strip():
        d = json.loads(l); docs[d["document"]] = d
attendus = [json.loads(l)["id"] for l in open(E1 / "entrees/docs.jsonl", encoding="utf-8") if l.strip()]
erreurs = {"documents_absents": [i for i in attendus if i not in docs], "documents_en_erreur": [], "documents_incomplets": [],
           "preuves_illisibles": [], "codes_sans_preuve": []}
lignes, preuves_out = [], []
for did in attendus:
    d = docs.get(did)
    if d is None: continue
    if d.get("erreur"): erreurs["documents_en_erreur"].append({"document": did, "erreur": d["erreur"]}); continue
    if not d.get("complet", True): erreurs["documents_incomplets"].append(did)
    for c in d.get("codes") or []:
        st = c["satisfaction"]["statut"]
        if st not in STATUTS_COND: continue
        pcl, acc = [], []
        for k, p in enumerate(c["satisfaction"].get("preuves") or []):
            try: r = classer_preuve(p["terme"])
            except (ValueError, KeyError, IndexError, TypeError) as e:
                erreurs["preuves_illisibles"].append({"document": did, "notation": c["notation"], "preuve": k, "erreur": str(e)}); continue
            r["verificateur"] = p.get("verificateur"); r["appui_lexical"] = p.get("appui_lexical")
            pcl.append(r)
            preuves_out.append({"document": did, "notation": c["notation"], "k": k, "classe": r["classe"], "verificateur": r["verificateur"]})
        acc = [r for r in pcl if r["verificateur"] == "accepte"]
        if not pcl:
            erreurs["codes_sans_preuve"].append({"document": did, "notation": c["notation"], "statut": st}); continue
        base = acc if acc else pcl
        cc = classe_code([r["classe"] for r in base])
        lignes.append({"document": did, "notation": c["notation"], "statut": st, "classe": cc, "sans_preuve_acceptee": not acc,
                       "classes_preuves": [r["classe"] for r in pcl], "n_preuves": len(pcl), "n_acceptees": len(acc),
                       "evt_direct": any(r["iv_evt_direct"] for r in base),
                       "i": [e for r in base for e in r["i"]][:4], "ii": [e for r in base for e in r["ii"]][:4],
                       "evt_direct_det": [e for r in base for e in r["iv_evt_direct"]][:2],
                       "compilation": c.get("compilation", {}).get("statut"), "appui_lexical": c.get("usage", {}).get("appui_lexical")})
with open(OUT / "lignes_codes.jsonl", "w", encoding="utf-8") as f:
    for r in lignes: f.write(json.dumps(r, ensure_ascii=False) + "\n")
with open(OUT / "preuves_classes.jsonl", "w", encoding="utf-8") as f:
    for r in preuves_out: f.write(json.dumps(r, ensure_ascii=False) + "\n")
json.dump(erreurs, open(OUT / "erreurs.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
cnt = collections.Counter(r["classe"] for r in lignes)
cnt_p = collections.Counter(r["classe"] for r in preuves_out)
json.dump({"documents_attendus": len(attendus), "documents_lus": len(docs), "codes_cond": len(lignes), "par_classe_code": cnt, "par_classe_preuve": cnt_p,
           "erreurs": {k: len(v) for k, v in erreurs.items()}}, open(OUT / "comptes.json", "w"), indent=1)
print(dict(cnt), dict(cnt_p), {k: len(v) for k, v in erreurs.items()})
