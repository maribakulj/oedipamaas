"""E2 : analyse des sorties brutes du moteur avec et sans --experience passe_narratif (outil de mesure hors moteur ; lecture seule).
Usage : python3 -I analyser.py DOSSIER_E2
Lit : sorties/{sans,avec}.jsonl, sorties/lecture_docs.jsonl, sorties/xdesc.jsonl, sorties/x1_*_{sans,avec}.jsonl (si présents), E1/sorties/brut.jsonl (contrôle).
Écrit : analyse/analyse.json (tout le détail), analyse/tables.md (tableaux), analyse/pertes.tsv, analyse/retraits.tsv.
Classes des codes : comparaison.classe de R3_etalon (chargé tel quel ; ic.anc substitué par la même analyse de notations.txt, comme chantier_r_1912/scripts/analyser.py).
Aucun verdict : les chiffres sont rapportés tels quels."""
import json, sys, re, types, importlib.util, hashlib, math
from pathlib import Path
from collections import Counter, defaultdict

sys.dont_write_bytecode = True
E2 = Path(sys.argv[1])
E1 = E2.parent / "E1"
OUT = E2 / "analyse"; OUT.mkdir(exist_ok=True)
SORT = E2 / "sorties"
R3 = Path("/home/user/donnees/etudes/chantier_r_1912/entrees/R3_etalon")
STATUTS_COND = ("etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation")   # contrat X1

# --- étalon et comparaison (R3_etalon/comparaison.py tel quel) --------------------------------------------------------
def notations(chemin):
    par = {}; cur = None; mode = None
    for l in open(chemin, encoding="utf8"):
        l = l.rstrip("\n")
        if l.startswith("N "): cur = l[2:].strip(); mode = None
        elif l[:2] in ("C ", "K ", "R "): mode = l[0]; v = l[2:].strip()
        elif l.startswith("; "): v = l[2:].strip()
        else: mode = None if l == "$" else mode; continue
        if mode == "C": par[v] = cur
    return par
PAR = notations("/home/user/donnees/iconclass-data/notations.txt")
def anc(c):
    r = []
    while c in PAR: c = PAR[c]; r.append(c)
    return r
ic = types.ModuleType("ic"); ic.anc = anc
ce = types.ModuleType("construire_etalon"); ce.fermeture = lambda b: (_ for _ in ()).throw(RuntimeError("fermeture non utilisée"))
sys.modules["ic"] = ic; sys.modules["construire_etalon"] = ce
sp = importlib.util.spec_from_file_location("comparaison", R3 / "comparaison.py")
comparaison = importlib.util.module_from_spec(sp); sys.modules["comparaison"] = comparaison; sp.loader.exec_module(comparaison)
ETALON = {}
for l in open(R3 / "etalon_gele_developpement.jsonl", encoding="utf-8"):
    r = json.loads(l); ETALON[r["cas"]] = r

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def wilson(k, n, z=1.959964):
    if n == 0: return None
    p = k / n; d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d; h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0.0, c - h), min(1.0, c + h))
def fmt_ic(k, n):
    w = wilson(k, n)
    return "n/a" if w is None else f"{k}/{n} = {k/n:.3f} [IC95 Wilson {w[0]:.3f} ; {w[1]:.3f}]"

def lire(p):
    res = {}
    for l in open(p, encoding="utf-8"):
        if l.strip():
            s = json.loads(l); res[s["document"]] = s
    return res
def codes(s): return {c["notation"]: (c.get("satisfaction") or {}).get("statut") for c in (s.get("codes") or [])}
def cond(s): return {n for n, st in codes(s).items() if st in STATUTS_COND}

INDEX = json.load(open(E2 / "entrees/index.json", encoding="utf-8"))
SANS, AVEC = lire(SORT / "sans.jsonl"), lire(SORT / "avec.jsonl")
E1BRUT = lire(E1 / "sorties/brut.jsonl")
LEC = {}
for l in open(SORT / "lecture_docs.jsonl", encoding="utf-8"):
    r = json.loads(l); LEC[r["id"]] = r
res = {"empreintes": {}}

# --- 0. contrôle : sans l'option, sorties identiques à E1 -------------------------------------------------------------
def diff(a, b, chemin=""):
    out = []
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b)):
            if k not in a: out.append((chemin + "/" + k, "absent_E1", None, b[k]))
            elif k not in b: out.append((chemin + "/" + k, "absent_E2", a[k], None))
            else: out += diff(a[k], b[k], chemin + "/" + k)
    elif isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
        for n, (x, y) in enumerate(zip(a, b)): out += diff(x, y, f"{chemin}[]")
    elif a != b: out.append((chemin, "change", a, b))
    return out
def sans_chemins(s, chemins):
    s = json.loads(json.dumps(s))
    for ch in chemins:
        o = s
        for k in ch[:-1]: o = o.get(k) if isinstance(o, dict) else None
        if isinstance(o, dict): o.pop(ch[-1], None)
    return s
# exclusions (nommées ; toutes déclarées) : le temps, et l empreinte des sources (versions.regles : le code a changé entre d023b4c9 et 9c36ed73)
# et le message d'index périmé (il liste les fichiers du code modifiés depuis la production de l'index)
EXCL = [("couts_ms",), ("versions", "regles")]
ctrl = {"documents": len(SANS), "documents_E1": len(E1BRUT), "memes_documents": sorted(SANS) == sorted(E1BRUT), "exclusions": [".".join(c) for c in EXCL]}
motifs = Counter(); ident_strict = 0; ident_excl = 0; ex_dif = {}
for i in sorted(SANS):
    a, b = E1BRUT.get(i), SANS[i]
    if a is None: continue
    if json.dumps(a, sort_keys=True) == json.dumps(b, sort_keys=True): ident_strict += 1
    d = diff(sans_chemins(a, EXCL), sans_chemins(b, EXCL))
    if not d: ident_excl += 1
    for p, k, x, y in d: motifs[(re.sub(r"\[\]", "[]", p), k)] += 1; ex_dif.setdefault((p, k), (i, str(x)[:200], str(y)[:200]))
# aussi : les chemins qui diffèrent AVANT exclusion (pour les rapporter)
motifs_brut = Counter()
for i in sorted(SANS):
    a, b = E1BRUT.get(i), SANS[i]
    if a is None: continue
    for p, k, x, y in diff(a, b): motifs_brut[(p, k)] += 1
ctrl.update({"identiques_a_l_octet_pres_serialisation": ident_strict, "identiques_hors_exclusions": ident_excl,
             "chemins_qui_different_apres_exclusion": [{"chemin": p, "nature": k, "documents": n, "exemple": ex_dif[(p, k)]} for (p, k), n in motifs.items()],
             "chemins_qui_different_avant_exclusion": [{"chemin": p, "nature": k, "documents": n} for (p, k), n in motifs_brut.items()]})
res["controle_E1"] = ctrl

# --- 1. X1 sur le lot de descriptions : exécution ---------------------------------------------------------------------
def resume(D):
    return {"documents": len(D), "erreurs": sum(1 for s in D.values() if s.get("erreur")),
            "incomplets": sum(1 for s in D.values() if s.get("complet") is False),
            "codes_total": sum(len(codes(s)) for s in D.values()), "codes_ge_conditionnel": sum(len(cond(s)) for s in D.values()),
            "documents_avec_code": sum(1 for s in D.values() if cond(s)),
            "lecture_experience": dict(Counter(json.dumps((s.get("lecture") or {}).get("experience"), sort_keys=True) for s in D.values()))}
res["lot_descriptions"] = {"sans": resume(SANS), "avec": resume(AVEC)}

# --- 2. X2 : retraits, pertes, gains ----------------------------------------------------------------------------------
def cas_de(i):
    s = INDEX[i]["sources"][0]; return s.get("cas")
def phrase_de(texte, d):
    # la phrase du texte qui contient la position d (découpage simple sur . ! ? suivi d'une espace)
    pos = 0
    for m in re.finditer(r"(?<=[.!?])\s+", texte):
        if m.start() > d: break
        pos = m.end()
    fin = re.search(r"(?<=[.!?])\s+", texte[max(pos, d):])
    return texte[pos: (max(pos, d) + fin.start()) if fin else len(texte)]
def referents(code):
    out = set()
    for p in (code.get("satisfaction") or {}).get("preuves") or []:
        if p.get("verificateur") == "accepte": out |= set((p.get("referents") or {}).values())
    return out
def referents_tous(code):
    out = set()
    for p in (code.get("satisfaction") or {}).get("preuves") or []: out |= set((p.get("referents") or {}).values())
    return out

retraits = []; ajouts = []; par_doc = {}
for i in sorted(SANS):
    s, a = SANS[i], AVEC.get(i)
    if s.get("erreur") or a is None or a.get("erreur"): continue
    cs, ca = cond(s), cond(a)
    allc_s, allc_a = codes(s), codes(a)
    par_doc[i] = {"sans": len(cs), "avec": len(ca), "retires": len(cs - ca), "ajoutes": len(ca - cs)}
    texte = INDEX[i]["texte"]; lec = LEC.get(i, {})
    chg = {c["id"]: c for c in lec.get("changees", [])}
    cas = cas_de(i); rec = ETALON.get(cas) if cas else None
    codes_sans = {c["notation"]: c for c in s["codes"]}
    for n in sorted(cs - ca):
        cl = comparaison.classe(n, rec) if rec else (None, None)
        refs = referents_tous(codes_sans[n]); dem = sorted(r for r in refs if r in chg)
        props = []
        for r in dem:
            c = chg[r]; pr = c.get("predicat") or {}
            tense = lambda tr: (re.search(r"'Tense'='(\w+)'", tr or "") or [None, None])[1]
            props.append({"id": r, "genre": c["genre"], "lemme": c["lemme"], "passage": c["texte_passage"], "phrase": phrase_de(texte, c["passage"][0]),
                          "predicat": pr.get("forme"), "predicat_lemme": pr.get("lemme"), "predicat_rel": pr.get("rel"),
                          "predicat_traits": pr.get("traits"), "forme_finie": [(x["forme"], x["rel"], tense(x["traits"])) for x in pr.get("formes_finies", [])],
                          "au_passe_recalcule": pr.get("au_passe_recalcule"),
                          "gouverneurs_sans_forme_finie": [(g["forme"], g["rel"], [(x["forme"], x["rel"], tense(x["traits"])) for x in g["formes_finies"]]) for g in pr.get("gouverneurs_si_sans_forme_finie", [])]})
        retraits.append({"doc": i, "cas": cas, "code": n, "statut_sans": allc_s.get(n), "statut_avec": allc_a.get(n, "absent"), "classe": cl[0], "certitude": cl[1],
                         "jugement": "sans_jugement" if rec is None else "juge", "referents_demotes": dem, "propositions": props,
                         "n_preuves_acceptees": sum(1 for p in (codes_sans[n].get("satisfaction") or {}).get("preuves") or [] if p.get("verificateur") == "accepte"),
                         "libelle": (next((x.get("libelle_en") for x in rec["codes_figure"] if x["notation"] == n), None) if rec else None)})
    for n in sorted(ca - cs): ajouts.append({"doc": i, "code": n, "statut_sans": allc_s.get(n, "absent"), "statut_avec": allc_a.get(n)})
res["retraits_n"] = len(retraits); res["ajouts_n"] = len(ajouts); res["ajouts"] = ajouts
res["par_document"] = par_doc

def classe_groupe(r):
    if r["jugement"] == "sans_jugement": return "sans_jugement"
    c = r["classe"]
    if c in ("exact", "generalisation"): return c
    if c and c.startswith("interdit"): return "interdit"
    return c      # surspecification, hors_etalon
GRP = Counter(classe_groupe(r) for r in retraits)
res["retraits_par_classe"] = dict(GRP)
pertes = [r for r in retraits if classe_groupe(r) in ("exact", "generalisation")]
res["pertes_n"] = len(pertes)
res["pertes_par_certitude"] = dict(Counter((r["classe"], r["certitude"]) .__str__() for r in pertes))
# total jugé du côté « sans » (dénominateurs des IC)
tot_sans = Counter(); tot_avec = Counter()
for lab, D, T in (("sans", SANS, tot_sans), ("avec", AVEC, tot_avec)):
    for i, s in D.items():
        if s.get("erreur"): continue
        cas = cas_de(i); rec = ETALON.get(cas) if cas else None
        for n in cond(s):
            if rec is None: T["sans_jugement"] += 1; continue
            c, cert = comparaison.classe(n, rec)
            T[classe_groupe({"jugement": "juge", "classe": c})] += 1
            T["juges_total"] += 1
            if cert == "basse": T["certitude_basse"] += 1
res["codes_ge_cond_par_classe"] = {"sans": dict(tot_sans), "avec": dict(tot_avec)}
eg = tot_sans["exact"] + tot_sans["generalisation"]
res["ic"] = {"perte_exact_generalisation_sur_codes_exact_generalisation": [len(pertes), eg, wilson(len(pertes), eg)],
             "perte_exact_seul": [GRP["exact"], tot_sans["exact"], wilson(GRP["exact"], tot_sans["exact"])],
             "perte_generalisation_seule": [GRP["generalisation"], tot_sans["generalisation"], wilson(GRP["generalisation"], tot_sans["generalisation"])],
             "retraits_sur_codes_ge_cond": [len(retraits), sum(len(cond(s)) for s in SANS.values() if not s.get("erreur")),
                                            wilson(len(retraits), sum(len(cond(s)) for s in SANS.values() if not s.get("erreur")))]}

# précision et rappel contre l'étalon (docs jugés ; comptes calqués sur comparer_etalon.comptes, définitions du docstring de ce module)
def comptes(D):
    S = Counter()
    for i, s in D.items():
        if s.get("erreur"): continue
        cas = cas_de(i); rec = ETALON.get(cas) if cas else None
        if rec is None: continue
        cs = cond(s); S["docs"] += 1; S["n"] += len(cs)
        for e in cs:
            c, cert = comparaison.classe(e, rec)
            if cert == "basse": S["non_juges"] += 1
            else:
                S["juges"] += 1
                if c in ("exact", "generalisation"): S["correct"] += 1
                if c == "exact": S["exact"] += 1
                if c == "hors_etalon": S["hors"] += 1
        bases = [x["notation"] for x in rec["codes_figure"] if x["certitude"] != "basse"]
        S["bases"] += len(bases); S["trouv"] += sum(1 for b in bases if any(b == e or b in anc(e) for e in cs))
        S["exact_trouv"] += sum(1 for b in bases if b in cs)
    return S
CS, CA = comptes(SANS), comptes(AVEC)
res["precision_rappel"] = {"sans": dict(CS), "avec": dict(CA)}
# par document : les bases de l'étalon (haute+moyenne) retrouvées en moins
bases_perdues = []
for i in sorted(SANS):
    s, a = SANS[i], AVEC[i]
    cas = cas_de(i); rec = ETALON.get(cas) if cas else None
    if rec is None or s.get("erreur"): continue
    cs, ca = cond(s), cond(a)
    for x in rec["codes_figure"]:
        if x["certitude"] == "basse": continue
        b = x["notation"]
        ts = any(b == e or b in anc(e) for e in cs); ta = any(b == e or b in anc(e) for e in ca)
        if ts and not ta: bases_perdues.append({"doc": i, "cas": cas, "base": b, "certitude": x["certitude"], "rang": x["rang"]})
res["bases_non_retrouvees_avec_option"] = bases_perdues

# --- 3. X-desc ---------------------------------------------------------------------------------------------------------
XD = [json.loads(l) for l in open(SORT / "xdesc.jsonl", encoding="utf-8")]
xd = {"phrases": Counter(r["classe"] for r in XD), "etats": Counter(r["etat"] for r in XD)}
par_classe = {}
for c in ("marquee", "contre_exemple", "non_marquee"):
    rs = [r for r in XD if r["classe"] == c and r["etat"] == "ok"]
    par_classe[c] = {"phrases": len(rs), "assertions": sum(r["n_assertions"] for r in rs), "represente_sans": sum(r["represente_sans"] for r in rs),
                     "represente_avec": sum(r["represente_avec"] for r in rs), "phrases_touchees": sum(1 for r in rs if r["n_changees"]),
                     "assertions_changees": sum(r["n_changees"] for r in rs), "appliquee": dict(Counter(r["appliquee"] for r in rs))}
mq = [r for r in XD if r["classe"] == "marquee" and r["etat"] == "ok"]
xd["portee_des_marqueurs"] = {"phrases": len(mq),
    "assertions_dans_la_portee_sans": sum(r["portee"]["n_dans_portee_sans"] for r in mq), "assertions_dans_la_portee_avec": sum(r["portee"]["n_dans_portee_avec"] for r in mq),
    "represente_sans": sum(r["portee"]["represente_sans"] for r in mq), "represente_avec": sum(r["portee"]["represente_avec"] for r in mq),
    "represente_et_affirme_sans": sum(r["portee"]["represente_affirme_sans"] for r in mq), "represente_et_affirme_avec": sum(r["portee"]["represente_affirme_avec"] for r in mq),
    "phrases_avec_represente_sans": [r["id"] for r in mq if r["portee"]["represente_sans"]], "phrases_avec_represente_avec": [r["id"] for r in mq if r["portee"]["represente_avec"]]}
ce_ = [r for r in XD if r["classe"] == "contre_exemple" and r["etat"] == "ok"]
xd["contre_exemples"] = {"gardes_total": sum(len(r["gardes"]["gardes"]) for r in ce_),
    "gardes_ok_sans": sum(1 for r in ce_ for g in r["gardes"]["gardes"] if g["ok_sans"]), "gardes_ok_avec": sum(1 for r in ce_ for g in r["gardes"]["gardes"] if g["ok_avec"]),
    "sources_total": sum(len(r["gardes"]["sources"]) for r in ce_),
    "sources_ok_sans": sum(1 for r in ce_ for g in r["gardes"]["sources"] if g["tous_source_sans"]), "sources_ok_avec": sum(1 for r in ce_ for g in r["gardes"]["sources"] if g["tous_source_avec"])}
xd["par_classe"] = par_classe
xd["non_marquees_touchees"] = [{"id": r["id"], "texte": r["texte"], "represente_sans": r["represente_sans"], "represente_avec": r["represente_avec"],
                                "changees": [(c["genre"], c["lemme"], c["texte_passage"]) for c in r["changees"]]} for r in XD if r["classe"] == "non_marquee" and r["n_changees"]]
res["xdesc"] = json.loads(json.dumps(xd, default=dict))

# --- 4. X1 sur les textes non descriptifs du banc ---------------------------------------------------------------------
x1 = {}
for C in ("C4", "C8inconnu", "C8strict"):
    ps, pa = SORT / f"x1_{C}_sans.jsonl", SORT / f"x1_{C}_avec.jsonl"
    if not (ps.exists() and pa.exists()): continue
    D1, D2 = lire(ps), lire(pa)
    ident = sum(1 for i in D1 if cond(D1[i]) == cond(D2[i]) and codes(D1[i]) == codes(D2[i]))
    x1[C] = {"documents": len(D1), "erreurs_sans": sum(1 for s in D1.values() if s.get("erreur")), "erreurs_avec": sum(1 for s in D2.values() if s.get("erreur")),
             "codes_ge_cond_sans": sum(len(cond(s)) for s in D1.values()), "codes_ge_cond_avec": sum(len(cond(s)) for s in D2.values()),
             "documents_avec_code_sans": sum(1 for s in D1.values() if cond(s)), "documents_avec_code_avec": sum(1 for s in D2.values() if cond(s)),
             "documents_memes_codes_et_statuts": ident, "retires": sum(len(cond(D1[i]) - cond(D2[i])) for i in D1), "ajoutes": sum(len(cond(D2[i]) - cond(D1[i])) for i in D1),
             "lecture_experience_avec": dict(Counter(json.dumps((s.get("lecture") or {}).get("experience"), sort_keys=True) for s in D2.values())),
             "lecture_sans": dict(Counter(json.dumps((s.get("lecture") or {}).get("experience"), sort_keys=True) for s in D1.values()))}
res["x1_textes_non_descriptifs"] = x1
# C8inconnu : les codes retirés, un à un (pas d'étalon de sujet utilisé ici : non jugés)
x1_retires = []
if (SORT / "x1_C8inconnu_sans.jsonl").exists():
    D1, D2 = lire(SORT / "x1_C8inconnu_sans.jsonl"), lire(SORT / "x1_C8inconnu_avec.jsonl")
    for i in sorted(D1):
        for n in sorted(cond(D1[i]) - cond(D2[i])): x1_retires.append({"doc": i, "code": n, "statut_sans": codes(D1[i]).get(n), "statut_avec": codes(D2[i]).get(n, "absent")})
res["x1_C8inconnu_retires"] = x1_retires

# --- 5. nature des changements de lecture (les assertions dont la portée change), d'après le prédicat de leur proposition ---------------------------------------
nat = Counter(); nat_docs = Counter(); gen = Counter()
for i, r in LEC.items():
    if r.get("etat") != "ok": continue
    if r["changees"]: nat_docs["documents_touches"] += 1
    nat_docs["documents"] += 1
    for c in r["changees"]:
        pr = c.get("predicat") or {}
        ff = pr.get("formes_finies") or []
        tn = lambda tr: (re.search(r"'Tense'='(\w+)'", tr or "") or [None, None])[1]
        if not pr: k = "predicat_non_retrouve"
        elif ff and any(tn(x["traits"]) in ("Past", "Imp", "Pqp") for x in ff): k = "forme_finie_au_passe:" + "+".join(sorted({tn(x["traits"]) for x in ff if tn(x["traits"]) in ("Past", "Imp", "Pqp")}))
        elif ff: k = "passe_compose_fr (forme finie au " + "+".join(sorted({str(tn(x["traits"])) for x in ff})) + " + participe passé)"
        else: k = "herite_du_gouverneur (xcomp/conj)"
        nat[k] += 1; gen[c["genre"]] += 1
res["nature_changements_lecture"] = {"par_nature": dict(nat), "par_genre_d_assertion": dict(gen), "documents": dict(nat_docs),
                                     "assertions_totales_represente_sans": sum(r.get("represente_sans", 0) for r in LEC.values()), "represente_avec": sum(r.get("represente_avec", 0) for r in LEC.values()),
                                     "assertions_ajoutees_represente": sum(len(r.get("ajoutees", [])) for r in LEC.values()),
                                     "reste_identique_hors_portee": dict(Counter(r.get("reste_identique") for r in LEC.values())),
                                     "au_passe_recalcule_faux": sum(1 for r in LEC.values() for c in r.get("changees", []) if (c.get("predicat") or {}).get("au_passe_recalcule") is False)}

json.dump(res, open(OUT / "analyse.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1, default=str)
with open(OUT / "retraits.tsv", "w", encoding="utf-8") as f:
    f.write("doc\tcas\tcode\tclasse\tcertitude\tjugement\tstatut_sans\tstatut_avec\tn_preuves_acceptees\treferents_demotes\tlibelle\n")
    for r in retraits:
        f.write("\t".join(str(x) for x in (r["doc"], r["cas"], r["code"], r["classe"], r["certitude"], r["jugement"], r["statut_sans"], r["statut_avec"], r["n_preuves_acceptees"], ",".join(r["referents_demotes"]), r["libelle"])) + "\n")
with open(OUT / "pertes.json", "w", encoding="utf-8") as f: json.dump(pertes, f, ensure_ascii=False, indent=1)

# --- tables ------------------------------------------------------------------------------------------------------------
T = []
w = T.append
w("# Tables E2 (générées par scripts/analyser.py ; aucun verdict)\n")
w("## T0. Contrôle : sans l'option, comparaison à la sortie E1 (d023b4c9)\n")
w(f"Documents : {ctrl['documents']} (E1 : {ctrl['documents_E1']}) ; mêmes identifiants : {ctrl['memes_documents']}. Identiques à la sérialisation près (aucune exclusion) : {ctrl['identiques_a_l_octet_pres_serialisation']} ; identiques hors exclusions nommées ({', '.join(ctrl['exclusions'])}) : {ctrl['identiques_hors_exclusions']}.\n")
w("Chemins qui diffèrent avant exclusion (nombre de documents) :\n")
for c in ctrl["chemins_qui_different_avant_exclusion"]: w(f"- `{c['chemin']}` ({c['nature']}) : {c['documents']}")
w("\nChemins qui diffèrent après exclusion : " + ("aucun" if not ctrl["chemins_qui_different_apres_exclusion"] else ""))
for c in ctrl["chemins_qui_different_apres_exclusion"]: w(f"- `{c['chemin']}` ({c['nature']}) : {c['documents']}, exemple {c['exemple']}")
w("\n## T1. Exécution et codes ≥ conditionnel (statuts du contrat X1)\n")
w("| | sans | avec |\n|---|---|---|")
for k in ("documents", "erreurs", "incomplets", "codes_total", "codes_ge_conditionnel", "documents_avec_code"):
    w(f"| {k} | {res['lot_descriptions']['sans'][k]} | {res['lot_descriptions']['avec'][k]} |")
w(f"\n`lecture.experience` avec l'option : {res['lot_descriptions']['avec']['lecture_experience']} ; sans : {res['lot_descriptions']['sans']['lecture_experience']}\n")
w("## T2. X2 : codes retirés par l'option (≥ conditionnel sans, < conditionnel ou absent avec)\n")
w(f"Retirés : {len(retraits)} ; ajoutés (≥ conditionnel avec, non ≥ conditionnel sans) : {len(ajouts)}.\n")
w("| classe (jugement de développement) | retirés |\n|---|---|")
for k, v in sorted(GRP.items()): w(f"| {k} | {v} |")
w("\nDénominateurs (codes ≥ conditionnel, sans l'option) par classe : " + json.dumps(res["codes_ge_cond_par_classe"]["sans"], ensure_ascii=False) + "\n")
w("IC (Wilson, codes comptés comme indépendants ; ils ne le sont pas : documents et cas groupent) :\n")
for k, (a, b, wl) in res["ic"].items(): w(f"- {k} : {fmt_ic(a, b)}")
w("\n## T3. Précision et rappel contre l'étalon (docs jugés, ≥ conditionnel, comptes de comparer_etalon)\n")
w("| | sans | avec |\n|---|---|---|")
for k in ("docs", "n", "juges", "non_juges", "correct", "exact", "hors", "bases", "trouv", "exact_trouv"):
    w(f"| {k} | {CS[k]} | {CA[k]} |")
w(f"\nPrécision stricte (correct/juges) : sans {CS['correct']}/{CS['juges']} = {CS['correct']/CS['juges']:.4f}, avec {CA['correct']}/{CA['juges']} = {CA['correct']/CA['juges']:.4f}. Rappel des bases (haute+moyenne) : sans {CS['trouv']}/{CS['bases']}, avec {CA['trouv']}/{CA['bases']}.\n")
w("## T4. X-desc (jeu figé du lot D-r)\n")
w("| classe | phrases | assertions | `represente` sans | `represente` avec | phrases touchées | assertions changées |\n|---|---|---|---|---|---|---|")
for c, v in par_classe.items(): w(f"| {c} | {v['phrases']} | {v['assertions']} | {v['represente_sans']} | {v['represente_avec']} | {v['phrases_touchees']} | {v['assertions_changees']} |")
p = xd["portee_des_marqueurs"]
w(f"\nDans la portée des marqueurs ({p['phrases']} phrases marquées) : assertions {p['assertions_dans_la_portee_sans']} (sans) / {p['assertions_dans_la_portee_avec']} (avec) ; `represente` {p['represente_sans']} / {p['represente_avec']} ; `represente` et `affirme` {p['represente_et_affirme_sans']} / {p['represente_et_affirme_avec']}.\n")
c = xd["contre_exemples"]
w(f"Contre-exemples : lemmes qui gardent leur portée {c['gardes_ok_sans']}/{c['gardes_total']} (sans), {c['gardes_ok_avec']}/{c['gardes_total']} (avec) ; sources {c['sources_ok_sans']}/{c['sources_total']} (sans), {c['sources_ok_avec']}/{c['sources_total']} (avec).\n")
if x1:
    w("## T5. X1 : textes non descriptifs du banc (sujet_declare, 64 lignes)\n")
    w("| config. | codes ≥ cond. sans | avec | documents avec code sans | avec | retirés | ajoutés | docs identiques | `lecture.experience` (avec) |\n|---|---|---|---|---|---|---|---|---|")
    for C, v in x1.items():
        w(f"| {C} | {v['codes_ge_cond_sans']} | {v['codes_ge_cond_avec']} | {v['documents_avec_code_sans']} | {v['documents_avec_code_avec']} | {v['retires']} | {v['ajoutes']} | {v['documents_memes_codes_et_statuts']}/{v['documents']} | {v['lecture_experience_avec']} |")
nc = res["nature_changements_lecture"]
w("\n## T6. Lecture : assertions dont la portée change (`represente` -> `non_ancre`), sur les 79 documents lus\n")
w(f"`represente` : {nc['assertions_totales_represente_sans']} sans, {nc['represente_avec'] if 'represente_avec' in nc else ''} avec ; assertions rendues `represente` par l'option : {nc['assertions_ajoutees_represente']} ; documents touchés : {nc['documents'].get('documents_touches')}/{nc['documents'].get('documents')} ; reste des assertions identique (hors portée) : {nc['reste_identique_hors_portee']}.\n")
w("| nature de la forme verbale (d'après l'analyse UDPipe) | assertions changées |\n|---|---|")
for k, v in sorted(nc["par_nature"].items()): w(f"| {k} | {v} |")
w("\n| genre d'assertion | changées |\n|---|---|")
for k, v in sorted(nc["par_genre_d_assertion"].items()): w(f"| {k} | {v} |")
w(f"\nContrôle interne : assertions changées dont le recalcul de `pn_assertion_au_passe/4` n'est pas vrai : {nc['au_passe_recalcule_faux']}.")
w(f"\nX1 C8inconnu : {len(x1_retires)} codes retirés, listés dans `analyse/x1_C8inconnu_retires.tsv`.")
with open(OUT / "x1_C8inconnu_retires.tsv", "w", encoding="utf-8") as f:
    f.write("doc\tcode\tstatut_sans\tstatut_avec\n")
    for r in x1_retires: f.write(f"{r['doc']}\t{r['code']}\t{r['statut_sans']}\t{r['statut_avec']}\n")
# les occurrences de prédicat qui causent un changement : (document, phrase, jeton), avec la forme, sa relation, ses traits, la forme finie retenue
occ = {}
for i, r in LEC.items():
    if r.get("etat") != "ok": continue
    for c in r["changees"]:
        pr = c.get("predicat") or {}
        k = (i, pr.get("phrase"), pr.get("jeton"))
        o = occ.setdefault(k, {"doc": i, "phrase_n": pr.get("phrase"), "predicat": pr.get("forme"), "rel": pr.get("rel"), "cat": pr.get("cat"), "traits_predicat": pr.get("traits"),
                               "formes_finies": [(x["forme"], x["rel"], x["traits"]) for x in pr.get("formes_finies", [])],
                               "gouverneurs": [(g["forme"], g["rel"], [(x["forme"], x["traits"]) for x in g["formes_finies"]]) for g in pr.get("gouverneurs_si_sans_forme_finie", [])],
                               "assertions_changees": 0, "phrase": phrase_de(INDEX[i]["texte"], c["passage"][0])})
        o["assertions_changees"] += 1
res["predicats_causes"] = list(occ.values())
with open(OUT / "predicats_causes.tsv", "w", encoding="utf-8") as f:
    f.write("doc\tphrase\tpredicat\trel\tforme_finie_retenue\ttraits\tgouverneurs\tassertions_changees\tphrase_du_texte\n")
    for o in occ.values():
        ff = "; ".join(f"{a}/{b}" for a, b, _ in o["formes_finies"]) or "(aucune : hérité)"
        tr = "; ".join(t for _, _, t in o["formes_finies"]) or ""
        gv = "; ".join(f"{a}/{b}" for a, b, _ in o["gouverneurs"])
        f.write(f"{o['doc']}\t{o['phrase_n']}\t{o['predicat']}\t{o['rel']}\t{ff}\t{tr}\t{gv}\t{o['assertions_changees']}\t{o['phrase']}\n")
w(f"\n## T7. Occurrences de prédicat à l'origine des changements : {len(occ)} (liste : `analyse/predicats_causes.tsv`)\n")
json.dump(res, open(OUT / "analyse.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1, default=str)
(OUT / "tables.md").write_text("\n".join(T) + "\n", encoding="utf-8")
print("\n".join(T))
