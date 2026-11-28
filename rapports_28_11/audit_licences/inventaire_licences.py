#!/usr/bin/env python3
"""Inventaire des fichiers de l'archive de donnees qui contiennent ou derivent d'une ressource tierce.

Usage : python3 -I inventaire_licences.py <worktree_archive> <dossier_sortie> [<ressources>]
Lecture seule : le depot n'est lu que par `git ls-files`, `git rev-list` et `git cat-file`.
Methode : signatures (expressions regulieres) par ressource, deux niveaux.
  fort  = motif qui ne peut venir que de la ressource (balise VerbNet, identifiant WordNet, triplet source:wolf,
          ark Joconde, ...) ; le fichier contient ou derive de la ressource ;
  faible = simple mention du nom (texte, commentaire, chemin) ; le fichier cite la ressource.
Les fichiers .gz et l'archive .tar.xz sont ouverts et leurs membres examines. L'historique (tous les blobs
atteignables depuis HEAD) est examine de la meme facon.
"""
import collections, gzip, hashlib, io, json, os, re, subprocess, sys, tarfile

DEPOT = sys.argv[1]
SORTIE = sys.argv[2]
os.makedirs(SORTIE, exist_ok=True)

def sig(*pats):
    return [re.compile(p) for p in pats]

FORT = {
    "verbnet":   sig(rb"<VNCLASS", rb"<VNSUBCLASS", rb"<MEMBER name=", rb"vn_class-3", rb"VerbNet-[0-9.]+"),
    "wordnet":   sig(rb"\bwn30:\d{8}-[nvar]\b", rb"\b\d{8}-[nvarsANVARS]\b", rb"[A-Za-z_'\.\-]+%[1-5]:\d\d:\d\d:",
                     rb"ENG30-\d{8}", rb"eng-30-\d{8}", rb"\bwn30_ids\b"),
    "wolf":      sig(rb"src:wolf", rb"lex:src:wolf", rb"fra:lemma", rb"wolf\.tab", rb"wn-data-fra"),
    "wonef":     sig(rb"src:wonef", rb"wonef\.xml", rb"<LITERAL", rb"\blnote\b"),
    "dbnary":    sig(rb"kaiko\.getalp", rb"dbnary\.ttl", rb"ontolex#LexicalEntry"),
    "aat":       sig(rb"vocab\.getty\.edu/aat/\d+", rb"\baat:\d{8,9}\b", rb"aat\.getty"),
    "iconclass": sig(rb"iconclass\.org/", rb"iconclass/data"),
    "joconde":   sig(rb"ark:/67717", rb"data\.culture\.fr/thesaurus", rb"\bT5\d\d-\d+\b", rb"pop\.culture\.gouv\.fr"),
    "garnier":   sig(rb"(?i)thesaurus_garnier", rb"(?i)garnier"),
    "framenet":  sig(rb"(?i)framenet"),
    "nombank":   sig(rb"(?i)nombank|propbank"),
}
FAIBLE = {
    "verbnet": rb"(?i)verbnet", "wordnet": rb"(?i)wordnet|\bwn30\b|synset", "wolf": rb"(?i)\bwolf\b",
    "wonef": rb"(?i)wonef", "dbnary": rb"(?i)dbnary", "aat": rb"(?i)\bAAT\b|getty|art & architecture",
    "iconclass": rb"(?i)iconclass", "joconde": rb"(?i)joconde", "garnier": rb"(?i)garnier",
    "framenet": rb"(?i)framenet", "nombank": rb"(?i)nombank|propbank",
    "wiktionnaire": rb"(?i)wiktionn?a|wiktionary", "wikidata": rb"(?i)wikidata|wikimedia",
}
FAIBLE = {k: re.compile(v) for k, v in FAIBLE.items()}
CHEMINS = [  # regles de chemin (le chemin suffit a designer le contenu)
    ("verbnet", re.compile(r"(^|/)verbnet[^/]*/")),
    ("wolf", re.compile(r"wolf")),
    ("wonef", re.compile(r"wonef")),
    ("wordnet", re.compile(r"wn30|wordnet")),
]

def analyser(chemin, brut):
    fort, faible = {}, {}
    for r, pats in FORT.items():
        n = sum(len(p.findall(brut)) for p in pats)
        if n:
            fort[r] = n
    for r, p in FAIBLE.items():
        n = len(p.findall(brut))
        if n:
            faible[r] = n
    for r, p in CHEMINS:
        if p.search(chemin.lower()):
            fort[r] = fort.get(r, 0) + 1
    return fort, faible

def git(*args, binaire=False):
    p = subprocess.run(["git", "-C", DEPOT, *args], capture_output=True, check=True)
    return p.stdout if binaire else p.stdout.decode("utf-8", "replace")

def contenus_derives(chemin, brut):
    """Rend [(chemin_logique, octets)] : le fichier lui-meme, plus le contenu des .gz et des .tar.xz."""
    out = [(chemin, brut)]
    if chemin.endswith(".gz"):
        try:
            out.append((chemin + "!gz", gzip.decompress(brut)))
        except Exception as e:
            out.append((chemin + "!gz-illisible", b""))
    elif chemin.endswith(".tar.xz"):
        try:
            with tarfile.open(fileobj=io.BytesIO(brut), mode="r:xz") as tf:
                for m in tf:
                    if m.isfile():
                        out.append((chemin + "!" + m.name, tf.extractfile(m).read()))
        except Exception as e:
            out.append((chemin + "!tar-illisible", b""))
    return out

# ---------- fichiers de HEAD ----------
retires = {}
fr = os.path.join(DEPOT, "audit_langages", "RETIRES.tsv")
if os.path.exists(fr):
    for l in open(fr, encoding="utf-8"):
        if l.startswith("#") or l.startswith("chemin\t"):
            continue
        c = l.rstrip("\n").split("\t")
        if len(c) >= 4:
            retires[c[0]] = c[3]

fichiers = [c for c in git("ls-files", "-z").split("\0") if c]
lignes = []
resume = collections.defaultdict(lambda: {"fort": [], "faible": [], "octets_fort": 0})
membres_tar = collections.defaultdict(lambda: collections.defaultdict(int))
for c in fichiers:
    brut = open(os.path.join(DEPOT, c), "rb").read()
    taille = len(brut)
    sha = hashlib.sha256(brut).hexdigest()
    fort_tot, faible_tot = collections.Counter(), collections.Counter()
    for chem, contenu in contenus_derives(c, brut):
        f, w = analyser(chem if chem != c else c, contenu)
        if "!" in chem and chem.endswith(tuple()) is False:
            pass
        for r, n in f.items():
            fort_tot[r] += n
            if "!" in chem and c.endswith(".tar.xz"):
                membres_tar[r][chem] += n
        for r, n in w.items():
            faible_tot[r] += n
    lignes.append((c, taille, sha, dict(fort_tot), dict(faible_tot)))
    for r in fort_tot:
        resume[r]["fort"].append(c); resume[r]["octets_fort"] += taille
    for r in faible_tot:
        if r not in fort_tot:
            resume[r]["faible"].append(c)

with open(os.path.join(SORTIE, "inventaire_fichiers.tsv"), "w", encoding="utf-8") as f:
    f.write("chemin\ttaille\tsha256\tfort\tfaible\n")
    for c, t, s, fo, fa in lignes:
        if fo or fa:
            f.write(f"{c}\t{t}\t{s}\t{json.dumps(fo, sort_keys=True)}\t{json.dumps(fa, sort_keys=True)}\n")

with open(os.path.join(SORTIE, "inventaire_resume.tsv"), "w", encoding="utf-8") as f:
    f.write("ressource\tfichiers_fort\toctets_fort\tfichiers_faible_seulement\n")
    for r in sorted(resume):
        f.write(f"{r}\t{len(resume[r]['fort'])}\t{resume[r]['octets_fort']}\t{len(resume[r]['faible'])}\n")

with open(os.path.join(SORTIE, "inventaire_membres_tar.tsv"), "w", encoding="utf-8") as f:
    f.write("ressource\tmembre\toccurrences\n")
    for r in sorted(membres_tar):
        for m, n in sorted(membres_tar[r].items()):
            f.write(f"{r}\t{m}\t{n}\n")

# ---------- historique : blobs absents de HEAD ----------
tete = set()
for l in git("ls-tree", "-r", "HEAD").splitlines():
    meta, chemin = l.split("\t", 1)
    tete.add(meta.split()[2])
objs = collections.OrderedDict()
for l in git("rev-list", "--objects", "HEAD").splitlines():
    p = l.split(" ", 1)
    if len(p) == 2:
        objs.setdefault(p[0], p[1])
# type et taille
entree = "\n".join(objs) + "\n"
info = subprocess.run(["git", "-C", DEPOT, "cat-file", "--batch-check=%(objectname) %(objecttype) %(objectsize)"],
                      input=entree.encode(), capture_output=True, check=True).stdout.decode().splitlines()
blobs = [(x.split()[0], int(x.split()[2])) for x in info if x.split()[1] == "blob"]
hist = []
for sha, taille in blobs:
    if sha in tete:
        continue
    chemin = objs[sha]
    brut = git("cat-file", "blob", sha, binaire=True)
    fort_tot = collections.Counter()
    for chem, contenu in contenus_derives(chemin, brut):
        f, _ = analyser(chem, contenu)
        fort_tot.update(f)
    hist.append((chemin, sha, taille, dict(fort_tot)))
with open(os.path.join(SORTIE, "historique_blobs_hors_tete.tsv"), "w", encoding="utf-8") as f:
    f.write("chemin\tsha_blob\ttaille\tfort\n")
    for c, s, t, fo in sorted(hist):
        f.write(f"{c}\t{s}\t{t}\t{json.dumps(fo, sort_keys=True)}\n")

# commits : premier commit qui porte chaque fichier tiers retire
log = git("log", "--format=%H %cI %s", "--name-status", "-M", "HEAD")
with open(os.path.join(SORTIE, "historique_commits.txt"), "w", encoding="utf-8") as f:
    f.write(git("log", "--format=%h %cI %s").replace("\r", ""))

print("fichiers HEAD :", len(fichiers))
print("blobs historiques absents de HEAD :", len(hist))
print("retires (RETIRES.tsv) :", len(retires))
for r in sorted(resume):
    print(f"{r:12s} fort={len(resume[r]['fort']):4d} ({resume[r]['octets_fort']:>10d} o)  faible_seul={len(resume[r]['faible']):4d}")
