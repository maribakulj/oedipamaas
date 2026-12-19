# finalise.py : lit motifs_brut.tsv (sortie Prolog), produit les listes TSV,
# l'échantillon reproductible, COMPTES.tsv. Usage : python3 -I finalise.py BRUT SORTIE_DIR
import sys, os, re, hashlib, collections

brut, outdir = sys.argv[1], sys.argv[2]
os.makedirs(outdir, exist_ok=True)

rows = []
with open(brut, encoding="utf8") as f:
    for line in f:
        parts = line.rstrip("\n").split("\t")
        if len(parts) != 10:
            sys.exit("ligne mal formée: %r" % line[:120])
        n, lg, lib, qs, m1, m1b, m2, m2s, m3, mots = parts
        rows.append(dict(n=n, l=lg, lib=lib, qs=qs, M1=m1 == "1", M1b=m1b == "1",
                         M2=m2 == "1", M2s=m2s == "1", M3=m3 == "1", mots=mots,
                         F1=bool(re.search(r"\(Livre \d+\)", lib))))

LANGS = ["fr", "en"]
MOTIFS = [("M1", "M1_apposition_nom_commun_propre.tsv", "M1"),
          ("M1b", "M1b_identite_noms_communs.tsv", "M1b"),
          ("M2", "M2_preposition_temporelle_perdue.tsv", "M2"),
          ("M3", "M3_contre_nom_propre.tsv", "M3")]

def cle(r):
    return hashlib.sha256(("M-ech|" + r["n"] + "|" + r["l"]).encode("utf8")).hexdigest()

def ecrire(path, rs):
    with open(path, "w", encoding="utf8") as f:
        f.write("notation\tlangue\tlibelle\tQ_s\tF1\n")
        for r in rs:
            f.write("%s\t%s\t%s\t%s\t%d\n" % (r["n"], r["l"], r["lib"], r["qs"], int(r["F1"])))

comptes = []
comptes.append(("compilee", "fr", sum(r["l"] == "fr" for r in rows), sum(r["l"] == "fr" and r["F1"] for r in rows)))
comptes.append(("compilee", "en", sum(r["l"] == "en" for r in rows), sum(r["l"] == "en" and r["F1"] for r in rows)))
comptes.append(("compilee", "total", len(rows), sum(r["F1"] for r in rows)))

for key, fname, lab in MOTIFS:
    sel = [r for r in rows if r[key]]
    ecrire(os.path.join(outdir, fname), sorted(sel, key=lambda r: (r["n"], r["l"])))
    for lg in LANGS:
        s = [r for r in sel if r["l"] == lg]
        comptes.append((lab, lg, len(s), sum(r["F1"] for r in s)))
    comptes.append((lab, "total", len(sel), sum(r["F1"] for r in sel)))
    ech = sorted(sel, key=cle)[:10]
    with open(os.path.join(outdir, "ech_%s.tsv" % lab), "w", encoding="utf8") as f:
        f.write("rang\tcle_sha256\tnotation\tlangue\tlibelle\tQ_s\tF1\n")
        for i, r in enumerate(ech, 1):
            f.write("%d\t%s\t%s\t%s\t%s\t%s\t%d\n" % (i, cle(r), r["n"], r["l"], r["lib"], r["qs"], int(r["F1"])))

# sensibilité M2 (égalité stricte)
s2 = [r for r in rows if r["M2s"]]
for lg in LANGS:
    comptes.append(("M2_strict_sensibilite", lg, sum(r["l"] == lg for r in s2), sum(r["l"] == lg and r["F1"] for r in s2)))
comptes.append(("M2_strict_sensibilite", "total", len(s2), sum(r["F1"] for r in s2)))

# contrôles
comptes.append(("controle_libelle_MANQUANT", "total", sum(r["lib"] == "MANQUANT" for r in rows), 0))
comptes.append(("controle_livre_sans_parenthese", "total",
                sum(1 for r in rows if re.search(r"livre", r["lib"], re.I) and not r["F1"]), 0))

with open(os.path.join(outdir, "COMPTES.tsv"), "w", encoding="utf8") as f:
    f.write("motif\tlangue\tlignes\tdont_F1\n")
    for m, lg, n, fa in comptes:
        f.write("%s\t%s\t%d\t%d\n" % (m, lg, n, fa))
print("ok", len(rows), "lignes compilee ;", "M1", sum(r["M1"] for r in rows), "M1b", sum(r["M1b"] for r in rows),
      "M2", sum(r["M2"] for r in rows), "M3", sum(r["M3"] for r in rows))
