"""Inventaire des marqueurs de modalité et d'option, par langue, marqueur et division Iconclass.
Usage : python3 -I 01_inventaire.py SORTIE_DIR   (lit /home/user/donnees/ressources/iconclass, lecture seule)"""
import sys, os, collections, csv
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, occ, marqueurs
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
corpus = lib.charger(avec_cles=False)
cles = {k: v for k, v in lib.charger(avec_cles=True).items() if k not in corpus}
def passe(corp, etiquette):
    stat = collections.defaultdict(lambda: dict(occ=0, lig=set(), notes=set(), libre=set(), paren=set(), part1=set(), div=collections.defaultdict(set)))
    toutes = []
    for (lg, n), v in corp.items():
        for f, t in v:
            for o in occ.occurrences(lg, t):
                s = stat[(lg, o["fam"], o["id"])]
                s["occ"] += 1; s["lig"].add((lg, n, t)); s["notes"].add(n)
                (s["paren"] if o["prof"] > 0 else s["libre"]).add((lg, n, t))
                if o["part"] == 1: s["part1"].add((lg, n, t))
                s["div"][lib.division(n)].add((lg, n, t))
                toutes.append((lg, n, o["fam"], o["id"], o["texte"], o["part"], o["prof"], t))
    return stat, toutes
stat, toutes = passe(corpus, "corpus")
with open(f"{out}/inventaire_marqueurs.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.writer(fh, delimiter="\t")
    w.writerow(["langue", "famille", "marqueur", "occurrences", "lignes", "notations", "lignes_hors_parenthese", "lignes_en_parenthese", "lignes_partie1"] + [f"div{d}" for d in "0123456789"])
    for (lg, fam, mid), s in sorted(stat.items(), key=lambda kv: (kv[0][0], kv[0][1], -len(kv[1]["lig"]))):
        w.writerow([lg, fam, mid, s["occ"], len(s["lig"]), len(s["notes"]), len(s["libre"]), len(s["paren"]), len(s["part1"])] + [len(s["div"].get(d, ())) for d in "0123456789"])
# total par famille et langue (lignes distinctes, un libellé compté une fois par famille)
fam_lig = collections.defaultdict(set); fam_div = collections.defaultdict(lambda: collections.defaultdict(set)); fam_notes = collections.defaultdict(set)
for (lg, n, fam, mid, tx, part, prof, t) in toutes:
    fam_lig[(lg, fam)].add((lg, n, t)); fam_notes[(lg, fam)].add(n); fam_div[(lg, fam)][lib.division(n)].add((lg, n, t))
with open(f"{out}/inventaire_familles.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.writer(fh, delimiter="\t")
    w.writerow(["langue", "famille", "libelle_famille", "lignes", "notations"] + [f"div{d}" for d in "0123456789"])
    for (lg, fam) in sorted(fam_lig):
        w.writerow([lg, fam, marqueurs.FAMILLES[fam], len(fam_lig[(lg, fam)]), len(fam_notes[(lg, fam)])] + [len(fam_div[(lg, fam)].get(d, ())) for d in "0123456789"])
# lignes qui portent au moins un marqueur retenu (F, H, O, A, P) / au moins F, H, O
for nom, fams in [("FHO", "FHO"), ("FHOA", "FHOA"), ("FHOAP", "FHOAP"), ("FHOAXDP", "FHOAXDP")]:
    ens = collections.defaultdict(set)
    for (lg, n, fam, mid, tx, part, prof, t) in toutes:
        if fam in fams: ens[lg].add((lg, n, t))
    print(nom, {lg: len(v) for lg, v in ens.items()}, "notations", {lg: len({x[1] for x in v}) for lg, v in ens.items()})
# keys + shakespeare, pour mémoire
st2, t2 = passe(cles, "cles")
print("clés/shakespeare : lignes avec marqueur", len({(x[0], x[1], x[7]) for x in t2 if x[2] in "FHOADXP"}), "sur", sum(len(v) for v in cles.values()))
# toutes les occurrences, pour les étapes suivantes
with open(f"{out}/occurrences_brutes.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.writer(fh, delimiter="\t"); w.writerow(["langue", "notation", "famille", "marqueur", "texte", "partie", "profondeur", "libelle"])
    for r in toutes: w.writerow(r)
print("lignes du corpus : ", {lg: sum(len(v) for (l, n), v in corpus.items() if l == lg) for lg in ("en", "fr")})
