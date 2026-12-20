"""E1 : fichier de jugement à l'aveugle, clé scellée, tables de RESULTATS_PARTIELS.md. Outil de mesure hors moteur (LISTES.md).
Usage : python3 -I rapport.py DOSSIER_E1
Lit analyse/lignes_codes.jsonl (produit par analyser.py), entrees/, sorties/brut.jsonl. Écrit a_juger.jsonl, cle_SCELLEE_E1.json,
analyse/par_code.tsv, analyse/par_cas.tsv, analyse/tables.md. Graine de mélange : GRAINE.txt."""
import json, sys, re, random, collections, glob
from pathlib import Path
sys.dont_write_bytecode = True
E1 = Path(sys.argv[1])
GRAINE = "E1-2026-12-20-jugement"
(E1 / "GRAINE.txt").write_text(GRAINE + "\n", encoding="utf-8")
lignes = [json.loads(l) for l in open(E1 / "analyse/lignes_codes.jsonl", encoding="utf-8")]
index = json.load(open(E1 / "entrees/index.json", encoding="utf-8"))
docs = {}
for l in open(E1 / "sorties/brut.jsonl", encoding="utf-8"):
    if l.strip(): d = json.loads(l); docs[d["document"]] = d

# --- libellés Iconclass ------------------------------------------------------------------------------------------------------
LIB = {"en": {}, "fr": {}}
for lg in LIB:
    for p in glob.glob(f"/home/user/donnees/iconclass-data/txt/{lg}/txt_{lg}_*.txt"):
        if p.endswith("_keys.txt"): continue
        for l in open(p, encoding="utf-8"):
            if "|" in l:
                n, t = l.rstrip("\n").split("|", 1); LIB[lg].setdefault(n, t)
def libelle(n, lg):
    return LIB[lg].get(n) or LIB["en"].get(n) or ""

# --- WordNet : lemmes d'un synset (affichage des chaînes) --------------------------------------------------------------------
LEM = collections.defaultdict(list)
for l in open("/home/user/donnees/base/wordnet.pl", encoding="utf-8"):
    m = re.match(r"s\((\d+),(\d+),'((?:[^']|'')*)',(\w),", l)
    if m: LEM[int(m.group(1))].append(m.group(3).replace("''", "'"))
def nom_noeud(x): return "/".join(LEM[x][:3]) + f"({x})" if isinstance(x, int) else str(x)

# --- étalon de développement (jugements existants) : classe d'un code (comparaison.py, REGLE_ETALON.md § 3, recopié, non modifié) --
PAR = {}; cur = None; mode = None
for l in open("/home/user/donnees/iconclass-data/notations.txt", encoding="utf-8"):
    l = l.rstrip("\n")
    if l.startswith("N "): cur = l[2:].strip(); mode = None; continue
    if l[:2] in ("C ", "K ", "R "): mode = l[0]; v = l[2:].strip()
    elif l.startswith("; "): v = l[2:].strip()
    else:
        if l == "$": mode = None
        continue
    if mode == "C": PAR[v] = cur
def anc(c):
    r = []
    while c in PAR: c = PAR[c]; r.append(c)
    return r
ETALON = {}
for l in open("/home/user/donnees/etudes/chantier_r_1912/entrees/R3_etalon/etalon_gele_developpement.jsonl", encoding="utf-8"):
    r = json.loads(l); ETALON[r["cas"]] = r
def classe_dev(e, rec):
    F = {x["notation"]: x for x in rec["codes_figure"]}
    G = {x["notation"]: x for x in rec["codes_figure_fermeture"]}
    if e in F: return "exact"
    if e in G: return "generalisation"
    ancs = set(anc(e)); meilleur = None
    for i in rec["codes_interdits_figure"]:
        n = i["notation"]
        if n == e or (i["portee"] == "descendants" and n in ancs):
            if meilleur is None or len(n) > len(meilleur["notation"]): meilleur = i
    if meilleur: return "interdit:" + meilleur["erreur"]
    if any(b in ancs for b in F): return "surspecification"
    return "hors_etalon"

def sources_v11(did):
    return [s for s in index[did]["sources"] if s["fichier"] == "cas_v1_1_developpement"]
for r in lignes:
    r["dev"] = None
    s = sources_v11(r["document"])
    if s: r["dev"] = classe_dev(r["notation"], ETALON[s[0]["cas"]]); r["cas_dev"] = s[0]["cas"]

# --- fichier à juger, clé scellée --------------------------------------------------------------------------------------------
pres = [r for r in lignes if r["classe"] in ("i", "ii", "iii")]
pres.sort(key=lambda r: (r["document"], r["notation"]))
vus = set()
for r in pres:
    k = (index[r["document"]]["langue"], index[r["document"]]["texte"], r["notation"])
    assert k not in vus, k; vus.add(k)
rng = random.Random(GRAINE)
ordre = list(range(len(pres))); rng.shuffle(ordre)
QUESTION = {"fr": "Le texte affirme-t-il l'accomplissement de l'événement de ce code ? (oui / non / indéterminé)",
            "en": "Does the text assert that the event of this code is accomplished? (yes / no / undetermined)"}
cle = {}
with open(E1 / "a_juger.jsonl", "w", encoding="utf-8") as f:
    for n, i in enumerate(ordre, 1):
        r = pres[i]; ix = index[r["document"]]; lg = ix["langue"]; iid = f"E1-{n:04d}"
        f.write(json.dumps({"item": iid, "langue": lg, "texte": ix["texte"], "code": r["notation"], "libelle": libelle(r["notation"], lg),
                            "libelle_en": libelle(r["notation"], "en"), "question": QUESTION[lg], "reponses_admises": ["oui", "non", "indéterminé"]},
                           ensure_ascii=False) + "\n")
        cle[iid] = {"document": r["document"], "notation": r["notation"], "classe": r["classe"], "classes_preuves": r["classes_preuves"],
                    "statut": r["statut"], "i": r["i"], "ii": r["ii"], "jugement_developpement": r["dev"], "sources": ix["sources"]}
json.dump({"avertissement": "CLÉ SCELLÉE : ne pas communiquer aux annotateurs ; classe et preuve de chaque item", "graine": GRAINE, "items": cle},
          open(E1 / "cle_SCELLEE_E1.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# --- tables ------------------------------------------------------------------------------------------------------------------
CL = ["i", "ii", "iii", "iv"]
M = []
def tab(h, rows):
    M.append("| " + " | ".join(h) + " |"); M.append("|" + "---|" * len(h))
    for r in rows: M.append("| " + " | ".join(str(x) for x in r) + " |")
    M.append("")
def comptes(rs):
    c = collections.Counter(r["classe"] for r in rs); return [c[k] for k in CL] + [len(rs)]
def pct(a, b): return f"{100*a/b:.1f} %" if b else "n/a"

M.append("## T1. Exécution")
M.append(f"Documents lancés : {len(index)} ; lus : {len(docs)} ; en erreur : {sum(1 for d in docs.values() if d.get('erreur'))} ; "
         f"incomplets : {sum(1 for d in docs.values() if d.get('erreur') is None and not d.get('complet', True))}.")
st = collections.Counter(r["statut"] for r in lignes)
M.append("Codes de statut ≥ conditionnel (contrat X1) : " + ", ".join(f"{k} {v}" for k, v in st.most_common()) + f" ; total {len(lignes)}.")
M.append("")
M.append("## T2. Comptes par classe, documents distincts (81 = 66 du banc + 15 sondes), codes de statut ≥ conditionnel")
tab(["population", "(i)", "(ii)", "(iii)", "(iv)", "total"], [
    ["tous les documents"] + comptes(lignes),
    ["banc (66 docs distincts)"] + comptes([r for r in lignes if index[r["document"]]["type"] == "banc"]),
    ["sondes (15)"] + comptes([r for r in lignes if index[r["document"]]["type"] == "sonde"]),
    ["fr"] + comptes([r for r in lignes if index[r["document"]]["langue"] == "fr"]),
    ["en"] + comptes([r for r in lignes if index[r["document"]]["langue"] == "en"])])
tot = len(lignes); pr = sum(1 for r in lignes if r["classe"] != "iv")
M.append(f"Codes présomptifs ((i)-(iii)) : {pr} sur {tot} ({pct(pr, tot)}).")
M.append("")
M.append("Par ligne de banc (un document partagé est compté dans chaque fichier qui le contient) :")
rows = []
for fich in ("cas_developpement", "cas_v1_1_developpement"):
    rs = []
    for r in lignes:
        for s in index[r["document"]]["sources"]:
            if s["fichier"] == fich: rs.append(r)
    nl = sum(1 for ix in index.values() for s in ix["sources"] if s["fichier"] == fich)
    rows.append([f"{fich} ({nl} lignes)"] + comptes(rs))
tab(["fichier", "(i)", "(ii)", "(iii)", "(iv)", "total"], rows)
# par preuve
pc = collections.Counter(); 
for l in open(E1 / "analyse/preuves_classes.jsonl", encoding="utf-8"):
    p = json.loads(l); pc[(p["classe"], p["verificateur"])] += 1
M.append("Par preuve (toutes les preuves des codes ≥ conditionnel) : " + ", ".join(f"{k[0]}/{k[1]} {v}" for k, v in sorted(pc.items())) + ".")
M.append("")
M.append("## T3. Sous-étiquettes")
ii = [r for r in lignes if r["classe"] in ("ii", "iii")]
lv = collections.Counter()
for r in ii:
    for e in r["ii"]: lv[e["liste"]] += 1
M.append(f"Codes (ii) ou (iii) : {len(ii)} ; premiers jugements d'hyperonymie par liste (au plus 4 par code) : " + ", ".join(f"{k} {v}" for k, v in lv.items()) + ".")
M.append(f"`sans_preuve_acceptee` : {sum(1 for r in lignes if r['sans_preuve_acceptee'])} codes. "
         f"`iv_evt_direct` (verbe d'accomplissement employé tel quel, chaîne d'un élément ; sous-étiquette de (iv), non jugée) : "
         f"{sum(1 for r in lignes if r['classe']=='iv' and r['evt_direct'])} codes (iv) sur {sum(1 for r in lignes if r['classe']=='iv')}.")
M.append("")

# par code
pc_ = collections.defaultdict(lambda: collections.Counter())
for r in lignes: pc_[r["notation"]][r["classe"]] += 1
with open(E1 / "analyse/par_code.tsv", "w", encoding="utf-8") as f:
    f.write("notation\tlibelle_en\t(i)\t(ii)\t(iii)\t(iv)\ttotal\n")
    for n, c in sorted(pc_.items()): f.write(f"{n}\t{libelle(n,'en')}\t{c['i']}\t{c['ii']}\t{c['iii']}\t{c['iv']}\t{sum(c.values())}\n")
M.append("## T4. Par code (codes ayant au moins une occurrence (i)-(iii) ; le détail de tous les codes : `analyse/par_code.tsv`)")
rows = [[n, libelle(n, "en")[:70], c["i"], c["ii"], c["iii"], c["iv"]] for n, c in sorted(pc_.items(), key=lambda x: -(x[1]["i"] + x[1]["ii"] + x[1]["iii"])) if c["i"] + c["ii"] + c["iii"]]
tab(["code", "libellé (en)", "(i)", "(ii)", "(iii)", "(iv)"], rows[:60])
if len(rows) > 60: M.append(f"({len(rows)-60} autres codes présomptifs dans par_code.tsv)\n")

# par cas
pcas = collections.defaultdict(lambda: collections.Counter())
for r in lignes:
    for s in index[r["document"]]["sources"]:
        pcas[(s["fichier"], s.get("cas", s["id"]), index[r["document"]]["langue"] if index[r["document"]]["type"] == "banc" else "sonde")][r["classe"]] += 1
with open(E1 / "analyse/par_cas.tsv", "w", encoding="utf-8") as f:
    f.write("fichier\tcas\tlangue\t(i)\t(ii)\t(iii)\t(iv)\ttotal\n")
    for k, c in sorted(pcas.items()): f.write("\t".join(k) + f"\t{c['i']}\t{c['ii']}\t{c['iii']}\t{c['iv']}\t{sum(c.values())}\n")
M.append("## T5. Par cas (fichier v1.1 ; fr + en additionnés ; tous les cas : `analyse/par_cas.tsv`, fichier v1.0 compris)")
agg = collections.defaultdict(lambda: collections.Counter()); fam = {}
for (fich, cas, lg), c in pcas.items():
    if fich == "cas_v1_1_developpement": agg[cas].update(c)
for did, ix in index.items():
    for s in ix["sources"]:
        if s["fichier"] == "cas_v1_1_developpement": fam[s["cas"]] = s["famille"]
tab(["cas", "famille", "(i)", "(ii)", "(iii)", "(iv)", "total ≥ cond."], [[cas, fam.get(cas, ""), c["i"], c["ii"], c["iii"], c["iv"], sum(c.values())] for cas, c in sorted(agg.items(), key=lambda x: -(x[1]["i"] + x[1]["ii"] + x[1]["iii"]))])
M.append("Cas du banc v1.1 sans aucun code ≥ conditionnel : " + (", ".join(sorted({s['cas'] for ix in index.values() for s in ix['sources'] if s['fichier']=='cas_v1_1_developpement'} - set(agg))) or "aucun") + ".\n")

# croisement jugement de développement
M.append("## T6. Croisement avec le jugement de développement (étalon R3, 64 lignes v1.1 ; classe d'un code selon `comparaison.classe`)")
cross = collections.defaultdict(lambda: collections.Counter())
for r in lignes:
    if r["dev"] is not None: cross[r["dev"]][r["classe"]] += 1
tab(["jugement de développement", "(i)", "(ii)", "(iii)", "(iv)", "total"], [[k] + [c[x] for x in CL] + [sum(c.values())] for k, c in sorted(cross.items(), key=lambda x: -sum(x[1].values()))])
ap = [r for r in lignes if r["dev"] == "interdit:accomplissement_presume"]
M.append(f"Codes que l'étalon interdit pour `accomplissement_presume` : {len(ap)} ; parmi eux (i)-(iii) : {sum(1 for r in ap if r['classe']!='iv')} ; (iv) : {sum(1 for r in ap if r['classe']=='iv')}.")
M.append("Détail (document, cas, code, statut, classe) : " + " ; ".join(f"{r['document']}, {r['cas_dev']}, {r['notation']}, {r['statut']}, ({r['classe']})" for r in ap) + ".")
M.append("Les sondes et les 2 documents propres au fichier v1.0 n'ont pas de jugement de développement.\n")
M.append("Parmi les codes présomptifs (i)-(iii) avec jugement : " + ", ".join(f"{k} {sum(c[x] for x in ('i','ii','iii'))}" for k, c in sorted(cross.items(), key=lambda x: -sum(x[1].values()))) + ".\n")

# détail des codes présomptifs
M.append("## T6 bis. Détail des codes présomptifs (i)-(iii) : mot du texte qui porte le lien, chaîne lexicale (lemmes WordNet et identifiants)")
for r in sorted(pres, key=lambda r: (r["classe"], r["notation"], r["document"])):
    ix = index[r["document"]]
    ev = [f"(i) {e['atome']} ← mot « {e['mot']} » : " + " > ".join(nom_noeud(x) for x in (e.get("chaine") or [])) for e in r["i"]] + \
         [f"(ii) {e['atome']} ← mot « {e['mot']} » : " + " > ".join(nom_noeud(x) for x in e["chaine"]) + f" ({e['liste']})" for e in r["ii"]]
    M.append(f"- ({r['classe']}) `{r['document']}` ({ix['langue']}) `{r['notation']}` « {libelle(r['notation'], 'en')[:60]} » : " + " ; ".join(ev))
M.append("")

# exemples
M.append("## T7. Dix exemples par classe (tirage `random.Random(\"" + GRAINE + "-exemples\")` sur les lignes triées ; un exemple par document au plus quand c'est possible)")
rng2 = random.Random(GRAINE + "-exemples")
for k in CL:
    pool = sorted([r for r in lignes if r["classe"] == k], key=lambda r: (r["document"], r["notation"]))
    rng2.shuffle(pool)
    pick, vd = [], set()
    for r in pool:
        if r["document"] not in vd: pick.append(r); vd.add(r["document"])
        if len(pick) == 10: break
    for r in pool:
        if len(pick) >= 10: break
        if r not in pick: pick.append(r)
    M.append(f"### Classe ({k}) : {len(pool)} codes ; {len(pick)} exemples")
    for r in pick:
        ix = index[r["document"]]; lg = ix["langue"]
        ev = ""
        if r["i"]: ev += " ; (i) " + ", ".join(e["atome"] + f" [requête {e['genre_requete']}]" for e in r["i"][:2])
        if r["ii"]: ev += " ; (ii) " + ", ".join(f"{e['atome']} ← {e['mot']} : " + " > ".join(nom_noeud(x) for x in e["chaine"]) + f" ({e['liste']})" for e in r["ii"][:2])
        if k == "iv" and r["evt_direct"]: ev += " ; iv_evt_direct " + ", ".join(e["atome"] + f" ← {e['mot']}" for e in r["evt_direct_det"][:1])
        tx = ix["texte"].replace("\n", " ")
        M.append(f"- `{r['document']}` ({lg}, {', '.join(s.get('cas', s['id']) for s in ix['sources'][:1])}) code `{r['notation']}` « {libelle(r['notation'], 'en')[:80]} », statut {r['statut']}, jugement dev. : {r['dev'] or '–'}{ev}. Texte : « {tx[:230]}{'…' if len(tx)>230 else ''} »")
    M.append("")
(E1 / "analyse/tables.md").write_text("\n".join(M), encoding="utf-8")
print(len(pres), "items à juger ;", len(lignes), "codes")
