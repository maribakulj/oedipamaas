"""Analyse avant/après des lots D0-b et D-r (docs/CHANTIER_R.md, §§ 4.1 A6 et 4.2 R4) sur le banc R, développement.
Lecture seule sur les sorties brutes. Écrit analyse.json (tout le détail) dans DOSSIER/analyse/ ; RESULTATS.md est rédigé à la main d'après.
Usage : python3 -I analyser.py DOSSIER_RACINE
La classe d'un code (exact, generalisation, interdit:*, surspecification, hors_etalon) vient de R3_etalon/comparaison.py (chargé tel quel,
sha256 consigné) ; le calcul des comptes vient de comparer_etalon.Evaluateur (chargé tel quel). Deux modules de R3_etalon ne sont pas
chargeables ici (ic.py : ressources Iconclass absentes à l'ancien chemin ; construire_etalon.py : lit des fichiers d'annotateurs à l'import) :
ils sont remplacés par des substituts (ic : même analyse de notations.txt, chemin /home/user/donnees/iconclass-data, même commit ;
construire_etalon : fermeture non utilisée, mesure hiérarchique non calculée)."""
import json, sys, re, types, importlib.util, hashlib
from pathlib import Path
from collections import Counter, defaultdict

RACINE = Path(sys.argv[1])
ENT = RACINE / "entrees"
SORT = RACINE / "sorties"
OUT = RACINE / "analyse"; OUT.mkdir(exist_ok=True)
sys.dont_write_bytecode = True

STATUTS_COND = ("etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation")   # contrat (X1)
STATUTS_COMPARER = ("etabli", "etablissable", "candidat", "conditionnel")                              # comparer_etalon (T2)
CONFIGS = ["C1", "C2", "C4", "C8cartel", "C8savant", "C8inconnu", "C8strict", "P1notice"]

# --- substituts et chargement du script de comparaison existant -------------------------------------------------------
def notations(chemin):
    s = set(); par = {}; cur = None; mode = None
    for l in open(chemin, encoding="utf8"):
        l = l.rstrip("\n")
        if l.startswith("N "): cur = l[2:].strip(); s.add(cur); mode = None
        elif l[:2] in ("C ", "K ", "R "): mode = l[0]; v = l[2:].strip()
        elif l.startswith("; "): v = l[2:].strip()
        else: mode = None if l == "$" else mode; continue
        if mode == "C": par[v] = cur
    return s, par
NOT, PAR = notations("/home/user/donnees/iconclass-data/notations.txt")
def anc(c):
    r = []
    while c in PAR: c = PAR[c]; r.append(c)
    return r
ic = types.ModuleType("ic"); ic.anc = anc
ce = types.ModuleType("construire_etalon"); ce.fermeture = lambda b: (_ for _ in ()).throw(RuntimeError("fermeture non disponible"))
sys.modules["ic"] = ic; sys.modules["construire_etalon"] = ce
def charger(nom, chemin):
    sp = importlib.util.spec_from_file_location(nom, chemin); m = importlib.util.module_from_spec(sp); sys.modules[nom] = m; sp.loader.exec_module(m); return m
comparaison = charger("comparaison", ENT / "R3_etalon/comparaison.py")
comparer = charger("comparer_etalon", ENT / "R3_mesures/comparaison/comparer_etalon.py")

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

ETALON = {}
for l in open(ENT / "R3_etalon/etalon_gele_developpement.jsonl", encoding="utf-8"):
    r = json.loads(l); ETALON[r["cas"]] = r
EV = comparer.Evaluateur({"complet": ETALON}, comparaison, ic, ce)
BANC = {}
for l in open(ENT / "banc/cas_v1_1_developpement.jsonl", encoding="utf-8"):
    r = json.loads(l); BANC[r["id"]] = r

def lire(cote, c):
    p = SORT / cote / "brut" / f"{c}.jsonl"
    res = {}
    for l in open(p, encoding="utf-8"):
        if l.strip():
            s = json.loads(l); res[s["document"].split("::")[0]] = s
    return res
DATA = {(cote, c): lire(cote, c) for cote in ("avant", "apres") for c in CONFIGS if (SORT / cote / "brut" / f"{c}.jsonl").exists()}
MAN = {(cote, c): json.loads((SORT / cote / "brut" / f"{c}.manifeste.json").read_text()) for (cote, c) in DATA}

def codes(s):
    return {c["notation"]: (c.get("satisfaction") or {}).get("statut") for c in (s.get("codes") or [])}

res = {"empreintes": {}, "x1": {}, "identite": {}, "x2": {}}

# --- X1 ---------------------------------------------------------------------------------------------------------------
for (cote, c), d in DATA.items():
    nd = len(d); err = [i for i, s in d.items() if s.get("erreur")]
    tot = sum(len(codes(s)) for s in d.values())
    cond = {i: {n: st for n, st in codes(s).items() if st in STATUTS_COND} for i, s in d.items()}
    res["x1"][f"{cote}/{c}"] = {
        "documents": nd, "documents_en_erreur": len(err), "erreurs": sorted({(d[i]["erreur"]["code"], d[i]["erreur"]["champ"]) for i in err}),
        "codes_total": tot, "codes_ge_conditionnel": sum(len(v) for v in cond.values()),
        "documents_avec_code_ge_conditionnel": sum(1 for v in cond.values() if v),
        "par_statut": dict(Counter(st for s in d.values() for st in codes(s).values())),
        "documents_incomplets": sum(1 for s in d.values() if s.get("complet") is False),
        "lecture": dict(Counter(json.dumps(s.get("lecture"), sort_keys=True) for s in d.values())),
        # ajout mesure 3 : distribution de lecture.marqueurs_sans_portee (protocole 1.5, amendement 3) ; documents concernés
        "marqueurs_sans_portee_distribution": dict(sorted(Counter((s.get("lecture") or {}).get("marqueurs_sans_portee", "absent") for s in d.values()).items(), key=str)),
        "marqueurs_sans_portee_documents": {i: (s.get("lecture") or {}).get("marqueurs_sans_portee") for i, s in d.items() if (s.get("lecture") or {}).get("marqueurs_sans_portee")},
        "protocoles": dict(Counter(str(s.get("protocole")) for s in d.values())),
        "cles_toplevel": sorted({k for s in d.values() for k in s}),
        "detail": {i: v for i, v in cond.items() if v}}

# --- identité C1/C2 ---------------------------------------------------------------------------------------------------
EXCLUS = [("protocole",), ("versions", "regles"), ("couts_ms",), ("lecture",), ("versions", "marqueurs_recit")]
# exclusion ajoutée par l'outil (hors contrat, à rapporter) : le message « index périmé accepté » liste les fichiers du code modifiés
# par rapport à la production de l'index ; il dépend du worktree (OEDIPAMAAS_INDEX_PERIME=accepter), non de la lecture.
EXCLUS_ENV = [("versions", "reglages", "index_perime")]
def sans(s, env=True):
    s = json.loads(json.dumps(s))
    for ch in EXCLUS + (EXCLUS_ENV if env else []):
        o = s
        for k in ch[:-1]:
            o = o.get(k) if isinstance(o, dict) else None
        if isinstance(o, dict): o.pop(ch[-1], None)
    return s
def diff(a, b, chemin=""):
    out = []
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b)):
            if k not in a: out.append((chemin + "/" + k, "absent_avant", None, b[k]))
            elif k not in b: out.append((chemin + "/" + k, "absent_apres", a[k], None))
            else: out += diff(a[k], b[k], chemin + "/" + k)
    elif isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
        for n, (x, y) in enumerate(zip(a, b)): out += diff(x, y, f"{chemin}[{n}]")
    elif a != b: out.append((chemin, "change", a, b))
    return out
MARQ = re.compile(r"\b(selon|d['’]apr[eè]s|according to|dans (?:l['’]histoire|le r[ée]cit|la l[ée]gende)|in the (?:biblical )?(?:story|legend|account)|la l[ée]gende|the legend|raconte|as told|tells? (?:that|of))", re.I)
for c in ("C1", "C2"):
    a, b = DATA[("avant", c)], DATA[("apres", c)]
    ident = 0; ecarts = []
    ident_contrat = sum(1 for i in a if not diff(sans(a[i], False), sans(b[i], False)))
    for i in a:
        da = diff(sans(a[i]), sans(b[i]))
        if not da: ident += 1; continue
        txt = BANC[i]["description_figuree"]
        ecarts.append({"document": i, "marqueur_M_dans_description": MARQ.findall(txt), "description": txt,
                       "ecarts": [(p, k, str(x)[:300], str(y)[:300]) for p, k, x, y in da][:25], "n_ecarts": len(da),
                       "codes_avant": codes(a[i]), "codes_apres": codes(b[i])})
    res["identite"][c] = {"documents": len(a), "identiques": ident, "identiques_exclusions_du_contrat_seules": ident_contrat, "ecarts": ecarts}

# --- X2 : précision / rappel contre l'étalon --------------------------------------------------------------------------
def comptes_ligne(i, codes_sel):
    cas = BANC[i]["cas"]
    return EV.comptes("complet", cas, set(codes_sel), controle=False, hierarchique=False)
def agreger(par_ligne):
    S = Counter()
    for v in par_ligne.values(): S.update(v)
    r = lambda n, d: (n / d) if d else None
    return {"n_codes": S["n"], "juges": S["juges"], "correct": S["correct"], "exact": S["c:exact"],
            "generalisation": S["c:generalisation"], "surspecification": S["c:surspecification"], "hors_etalon": S["c:hors_etalon"],
            "interdits": sum(v for k, v in S.items() if k.startswith("c:interdit")), "non_juges": S["non_juges"],
            "bases": S["bases"], "retrouvees": S["trouv"], "bases_theme": S["bases_theme"], "retrouvees_theme": S["trouv_theme"],
            "P_stricte": r(S["correct"], S["juges"]), "P_juges": r(S["correct"], S["juges"] - S["hors"]), "R": r(S["trouv"], S["bases"]),
            "R_theme": r(S["trouv_theme"], S["bases_theme"]), "P_exacte": r(S["c:exact"], S["juges"]), "R_exact": r(S["exact_trouv"], S["bases"])}
FILTRES = {"statut>=conditionnel (def. comparer_etalon : sans conditionnel_par_derivation)": STATUTS_COMPARER,
           "statut>=conditionnel (def. du contrat X1 : avec conditionnel_par_derivation)": STATUTS_COND, "tous les codes": None}
res["x2"] = {}
detail_x2 = {}
for c in ("C1", "C2", "P1notice"):
    for nom, filt in FILTRES.items():
        for cote in ("avant", "apres"):
            d = DATA[(cote, c)]
            pl = {i: comptes_ligne(i, {n for n, st in codes(s).items() if filt is None or st in filt}) for i, s in d.items() if not s.get("erreur")}
            res["x2"].setdefault(c, {}).setdefault(nom, {})[cote] = agreger(pl)
            detail_x2[(c, nom, cote)] = pl
# gains et pertes par document (filtre contrat, config C1 et C2 et P1notice)
GP = {}
nom_ref = "statut>=conditionnel (def. du contrat X1 : avec conditionnel_par_derivation)"
for c in ("C1", "C2", "P1notice"):
    lst = []
    for i in DATA[("avant", c)]:
        sa, sb = DATA[("avant", c)][i], DATA[("apres", c)][i]
        ca = {n for n, st in codes(sa).items() if st in STATUTS_COND}; cb = {n for n, st in codes(sb).items() if st in STATUTS_COND}
        # aussi les changements de statut sur les tous codes
        tous_a, tous_b = codes(sa), codes(sb)
        if ca == cb and tous_a == tous_b: continue
        cas = BANC[i]["cas"]
        lst.append({"document": i, "perdus": sorted(ca - cb), "gagnes": sorted(cb - ca),
                    "classes_perdus": {n: EV.classe("complet", cas, n)[0] for n in sorted(ca - cb)},
                    "classes_gagnes": {n: EV.classe("complet", cas, n)[0] for n in sorted(cb - ca)},
                    "statuts_changes": {n: [tous_a.get(n), tous_b.get(n)] for n in sorted(set(tous_a) | set(tous_b)) if tous_a.get(n) != tous_b.get(n)},
                    "rappel_avant": detail_x2[(c, nom_ref, "avant")][i]["trouv"] if i in detail_x2[(c, nom_ref, "avant")] else None,
                    "rappel_apres": detail_x2[(c, nom_ref, "apres")][i]["trouv"] if i in detail_x2[(c, nom_ref, "apres")] else None,
                    "bases": detail_x2[(c, nom_ref, "avant")][i]["bases"] if i in detail_x2[(c, nom_ref, "avant")] else None})
    GP[c] = lst
res["gains_pertes"] = GP

# --- supplément : C4 contre codes_sujet (documentaire, hors figure) ----------------------------------------------------
def rappel_sujet(cote, c):
    d = DATA[(cote, c)]; b = t = 0
    for i, s in d.items():
        if s.get("erreur"): continue
        cs = {n for n, st in codes(s).items() if st in STATUTS_COND}
        bases = [x["notation"] for x in ETALON[BANC[i]["cas"]]["codes_sujet"] if x["certitude"] != "basse"]
        b += len(bases); t += sum(1 for x in bases if any(x == e or x in anc(e) for e in cs))
    return {"bases_sujet": b, "retrouvees": t}
res["rappel_sujet_C4"] = {cote: rappel_sujet(cote, "C4") for cote in ("avant", "apres")}

# --- empreintes -------------------------------------------------------------------------------------------------------
res["empreintes"] = {
    "entrees": {p.name: sha(p) for p in sorted((ENT / "docs").glob("*.jsonl"))},
    "banc/cas_v1_1_developpement.jsonl": sha(ENT / "banc/cas_v1_1_developpement.jsonl"),
    "R3_etalon/etalon_gele_developpement.jsonl": sha(ENT / "R3_etalon/etalon_gele_developpement.jsonl"),
    "R3_etalon/comparaison.py": sha(ENT / "R3_etalon/comparaison.py"),
    "R3_mesures/comparaison/comparer_etalon.py": sha(ENT / "R3_mesures/comparaison/comparer_etalon.py"),
    "sorties_brutes": {f"{cote}/{c}": sha(SORT / cote / "brut" / f"{c}.jsonl") for (cote, c) in DATA}}
res["manifestes"] = {f"{cote}/{c}": {k: m.get(k) for k in ("documents", "erreurs", "incomplets", "protocole", "documents_par_ancrage")} for (cote, c), m in MAN.items()}
json.dump(res, open(OUT / "analyse.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1, default=list)
print("ok")
