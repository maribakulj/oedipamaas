#!/usr/bin/env python3
"""Verifie, fichier par fichier, ce qui dans l'archive est copie ou derive de ressources tierces locales.
Usage : python3 -I verifier_derivations.py <worktree_archive> <ressources> <donnees> <sortie.json>
Lecture seule. Les ressources sont lues comme des donnees.
Controles :
  C1 VerbNet   : empreinte SHA-256 de chaque fichier de c3_contre_expertise/verbnet/ contre la ressource et l'archive officielle.
  C2 roles     : c3_contre_expertise/roles_verbnet.json : verbes et roles presents dans VerbNet 3.3 (derive).
  C3 WOLF/WoNeF: k_faits_*.pl : paires (synset, lemme) retrouvees dans WOLF (OMW 1.4) et dans WoNeF 0.1.
  C4 WordNet   : echantillon.txt : gloses reprises mot pour mot de data.* de WordNet 3.0.
  C5 WOLF      : bancs_phase1/etude_ressources/*.tsv : lemmes presents dans WOLF.
  C6 Iconclass : chaines de l'archive egales a un libelle Iconclass (en/fr).
  C7 Joconde   : chevauchement de segments de 7 mots entre les textes de l'archive et (a) les notices Joconde locales,
                 (b) les definitions/notes des 16 listes.
"""
import bz2, collections, glob, hashlib, io, json, os, re, subprocess, sys, tarfile, unicodedata

DEPOT, RESS, DON, SORTIE = sys.argv[1:5]
res = {}

def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()

def tracked():
    return [c for c in subprocess.run(["git", "-C", DEPOT, "ls-files", "-z"], capture_output=True, check=True)
            .stdout.decode().split("\0") if c]

def norm(s):
    s = unicodedata.normalize("NFC", s).lower()
    return re.sub(r"\s+", " ", s).strip()

# ---------------- C1 VerbNet ----------------
vn_arch = {}
with tarfile.open(os.path.join(RESS, "verbnet-3.3.tar.gz")) as tf:
    for m in tf:
        if m.isfile():
            vn_arch[os.path.basename(m.name)] = hashlib.sha256(tf.extractfile(m).read()).hexdigest()
vn_loc = {os.path.basename(p): sha(p) for p in glob.glob(os.path.join(RESS, "x/verbnet3.3/*"))}
arch = [c for c in tracked() if c.startswith("c3_contre_expertise/verbnet/")]
ident_arch = ident_loc = diff = 0; autres = []
for c in arch:
    b = os.path.basename(c)
    if b == "MANIFESTE.json" or not (b.endswith(".xml") or b.endswith(".dtd") or b.endswith(".xsd")):
        autres.append(c); continue
    h = sha(os.path.join(DEPOT, c))
    ident_arch += (vn_arch.get(b) == h); ident_loc += (vn_loc.get(b) == h); diff += (vn_arch.get(b) != h)
res["C1_verbnet"] = {"fichiers_archive": len(arch), "identiques_archive_officielle_nltk": ident_arch,
                     "identiques_copie_locale": ident_loc, "differents": diff, "autres_fichiers": autres,
                     "fichiers_dans_archive_officielle": len(vn_arch),
                     "octets": sum(os.path.getsize(os.path.join(DEPOT, c)) for c in arch)}

# ---------------- C2 roles_verbnet ----------------
d = json.load(open(os.path.join(DEPOT, "c3_contre_expertise/roles_verbnet.json"), encoding="utf-8"))
res["C2_roles_verbnet"] = {"cles": list(d), "verbes_verbnet": d.get("verbes_verbnet"),
                           "lignes_detail": len(d["detail"]),
                           "champs_detail": sorted({k for x in d["detail"] for k in x}),
                           "avec_roles_verbnet_non_vides": sum(1 for x in d["detail"] if x.get("verbnet"))}

# ---------------- C3 WOLF / WoNeF ----------------
wolf = set()
for l in open(os.path.join(RESS, "omw/omw-1.4/fra/wn-data-fra.tab"), encoding="utf-8"):
    if l.startswith("#"): continue
    p = l.rstrip("\n").split("\t")
    if len(p) >= 3 and p[1] == "fra:lemma":
        wolf.add((p[0], norm(p[2])))
wolf_lemmes = {l for _, l in wolf}
PO = {"1": "n", "2": "v", "3": "a", "4": "r"}
def vers_cle(num):
    s = str(num); return f"{s[1:]}-{PO[s[0]]}"
wonef = set()
for v in ("precision", "fscore", "coverage"):
    t = bz2.open(os.path.join(RESS, f"wonef/wonef-{v}-0.1.xml.bz2"), "rt", encoding="utf-8").read()
    for m in re.finditer(r"<SYNSET>(.*?)</SYNSET>", t, re.S):
        s = m.group(1)
        i = re.search(r"<ID>eng-30-(\d{8})-([a-z])</ID>", s)
        if not i: continue
        pos = {"b": "r"}.get(i.group(2), i.group(2))
        for lit in re.findall(r"<LITERAL[^>]*>([^<]*)</LITERAL>", s):
            if lit != "_EMPTY_":
                wonef.add((f"{i.group(1)}-{pos}", norm(lit)))
c3 = {}
for nom in ("k_faits_py.pl", "k_faits_pl.pl"):
    p = os.path.join(DEPOT, "audit_langages/experience/resultats/s400", nom)
    txt = open(p, encoding="utf-8").read()
    sens = re.findall(r'^k_sens\((\w), "((?:[^"\\]|\\.)*)", (\d+), "([^"]*)", (\w+)\)\.', txt, re.M)
    votes = re.findall(r'^k_vote\("((?:[^"\\]|\\.)*)", (\d+), (\d+), \[([^\]]*)\]\)\.', txt, re.M)
    n_w = sum(1 for (_, lem, num, _, _) in sens if (vers_cle(num), norm(lem)) in wolf)
    v_w = [(l, n) for l, n, _, src in votes if "WOLF" in src]
    v_n = [(l, n) for l, n, _, src in votes if "WoNeF" in src]
    c3[nom] = {"k_sens": len(sens), "k_sens_paires_dans_WOLF": n_w, "k_vote": len(votes),
               "votes_WOLF": len(v_w), "votes_WOLF_retrouves": sum((vers_cle(n), norm(l)) in wolf for l, n in v_w),
               "votes_WoNeF": len(v_n), "votes_WoNeF_retrouves": sum((vers_cle(n), norm(l)) in wonef for l, n in v_n),
               "synsets_distincts": len({n for _, _, n, _, _ in sens}), "octets": os.path.getsize(p)}
res["C3_wolf_wonef"] = c3
res["C3_taille_ressources"] = {"paires_WOLF": len(wolf), "paires_WoNeF_3_versions": len(wonef)}

# ---------------- C4 WordNet : echantillon.txt ----------------
gl = {}
for pos, fn in (("n", "noun"), ("v", "verb"), ("a", "adj"), ("r", "adv")):
    for l in open(os.path.join(DON, "WordNet-3.0/dict", f"data.{fn}"), encoding="latin-1"):
        if l.startswith("  "): continue
        m = re.match(r"(\d{8}) .*?\| (.*)$", l.rstrip("\n"))
        if m:
            gl[(m.group(1), pos)] = norm(m.group(2))
ok = tot = 0; bytes_gloses = 0
for l in open(os.path.join(DEPOT, "bancs_phase1/etude_ressources/echantillon.txt"), encoding="utf-8"):
    m = re.match(r"(\d{8})-([nvar]) \| .*? \| (.*)$", l.rstrip("\n"))
    if m:
        tot += 1
        g = norm(m.group(3))
        # la ligne peut etre tronquee : on compare le prefixe
        if gl.get((m.group(1), m.group(2)), "").startswith(g[:max(20, len(g) - 5)]):
            ok += 1; bytes_gloses += len(g)
res["C4_wordnet_echantillon"] = {"lignes_synset": tot, "glose_reprise_a_lidentique": ok, "octets_gloses": bytes_gloses}

# ---------------- C5 WOLF : etude_ressources ----------------
c5 = {}
for nom in ("wolf_mwe_trouvees.tsv", "candidats.tsv", "presents.tsv", "absents.tsv", "propn.tsv"):
    p = os.path.join(DEPOT, "bancs_phase1/etude_ressources", nom)
    rows = [l.rstrip("\n").split("\t") for l in open(p, encoding="utf-8")]
    n = len(rows); dans = sum(1 for r in rows if r and norm(r[0]) in wolf_lemmes)
    c5[nom] = {"lignes": n, "premiere_colonne_dans_WOLF": dans, "octets": os.path.getsize(p)}
res["C5_etude_ressources"] = c5

# ---------------- C6 Iconclass ----------------
labels = {}
for lang in ("en", "fr"):
    for p in glob.glob(os.path.join(RESS, f"iconclass/txt/{lang}/**/*.txt"), recursive=True):
        for l in open(p, encoding="utf-8"):
            if "|" in l:
                notation, lib = l.rstrip("\n").split("|", 1)
                n = norm(lib)
                if len(n.split()) >= 3: labels.setdefault(n, notation)
def chaines(o):
    if isinstance(o, str): yield o
    elif isinstance(o, dict):
        for v in o.values(): yield from chaines(v)
    elif isinstance(o, list):
        for v in o: yield from chaines(v)
hit = collections.Counter(); hit_str = collections.Counter()
for c in tracked():
    if not c.endswith((".json", ".tsv", ".txt", ".pl", ".md")): continue
    if os.path.getsize(os.path.join(DEPOT, c)) > 60_000_000: continue
    raw = open(os.path.join(DEPOT, c), encoding="utf-8", errors="replace").read()
    try:
        cand = set(chaines(json.loads(raw))) if c.endswith(".json") else set(re.split(r'[\t\n"]', raw))
    except Exception:
        cand = set(re.split(r'[\t\n"]', raw))
    n = 0
    for s in cand:
        if len(s) < 200 and norm(s) in labels:
            n += 1
    if n:
        hit[c] = n
res["C6_iconclass"] = {"libelles_iconclass_3mots_et_plus": len(labels), "fichiers_avec_libelle_egal": len(hit),
                       "total_chaines": sum(hit.values()), "plus_gros": hit.most_common(8)}

# ---------------- C7 Joconde / textes de musees ----------------
def mots(s): return re.findall(r"\w+", norm(s))
def shingles(ws, k=7): return {" ".join(ws[i:i + k]) for i in range(len(ws) - k + 1)}
ref = {}
srcs = {}
TEXTES = ["joconde/tirage.jsonl", "joconde/tirage3.jsonl", "joconde/entree.jsonl", "joconde/entree_desc.jsonl",
          "joconde/entree_desc_texte.jsonl", "mesure_ressources_lexicales/corpus/joconde_textes.jsonl",
          "cartels/chicago.jsonl", "cartels/cleveland.jsonl"]
CHAMPS = {"description", "titre", "texte", "precisions_sujet", "sujet_garnier", "title", "short_description",
          "creditline", "tombstone", "technique", "inscription", "text"}
def champs_texte(o, cle=None):
    if isinstance(o, str):
        if cle in CHAMPS: yield o
    elif isinstance(o, dict):
        for k, v in o.items(): yield from champs_texte(v, k)
    elif isinstance(o, list):
        for v in o: yield from champs_texte(v, cle)
for rel in TEXTES:
    p = os.path.join(DON, rel)
    if not os.path.exists(p):
        continue
    n0 = len(ref)
    for l in open(p, encoding="utf-8"):
        try: o = json.loads(l)
        except Exception: continue
        for s in champs_texte(o):
            if len(s) > 40:
                for sh in shingles(mots(s)): ref.setdefault(sh, rel)
    srcs[rel] = len(ref) - n0
n0 = len(ref)
for p in glob.glob(os.path.join(RESS, "joconde_vocabulaires/th*.ttl")):
    for m in re.finditer(r'(?:skos:definition|skos:note|skos:scopeNote|skos:prefLabel|skos:altLabel) "((?:[^"\\]|\\.)*)"', open(p, encoding="utf-8").read()):
        s = m.group(1)
        if len(mots(s)) >= 7:
            for sh in shingles(mots(s)): ref.setdefault(sh, "vocab:" + os.path.basename(p))
srcs["th*.ttl (definitions, notes, libelles >= 7 mots)"] = len(ref) - n0
hits = {}
def plus_longue_suite(w):
    """Longueur (en mots) de la plus longue suite de mots de w recouverte par des segments de 7 mots de ref."""
    best = cur = 0
    for i in range(len(w) - 6):
        if " ".join(w[i:i + 7]) in ref:
            cur = cur + 1 if cur else 7
            best = max(best, cur)
        else:
            cur = 0
    return best
for c in tracked():
    if not c.endswith((".json", ".md", ".txt", ".tsv", ".jsonl")): continue
    p = os.path.join(DEPOT, c)
    if os.path.getsize(p) > 60_000_000: continue
    raw = open(p, encoding="utf-8", errors="replace").read()
    try:
        cand = list(chaines(json.loads(raw))) if c.endswith(".json") else raw.split("\n")
    except Exception:
        cand = raw.split("\n")
    n7 = n12 = n20 = 0; best = 0; ex = None
    for s in cand:
        w = mots(s)
        if len(w) >= 7:
            L = plus_longue_suite(w)
            if L:
                n7 += 1
                if L >= 12: n12 += 1
                if L >= 20: n20 += 1
                if L > best:
                    best = L; ex = (" ".join(w[:60]), " ".join(w[0:0]))
    if n7: hits[c] = {"chaines_chevauchees_7": n7, "chaines_suite_12": n12, "chaines_suite_20": n20, "plus_longue_suite_mots": best,
                      "exemple": ex[0] if best >= 12 else None}
res["C7_joconde_textes"] = {"segments_7_mots_references": srcs, "fichiers_avec_chevauchement_7": len(hits),
                            "fichiers_avec_suite_12": sum(1 for v in hits.values() if v["chaines_suite_12"]),
                            "fichiers_avec_suite_20": sum(1 for v in hits.values() if v["chaines_suite_20"]),
                            "detail_suite_12": {k: v for k, v in sorted(hits.items(), key=lambda kv: -kv[1]["plus_longue_suite_mots"]) if v["chaines_suite_12"]}}
json.dump(res, open(SORTIE, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps(res, ensure_ascii=False, indent=1)[:6000])
