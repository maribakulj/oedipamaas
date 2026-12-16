"""Typologie des configurations de portée (F, H, O) et des constructions d'alternative (A), avec exemples réels.
Usage : python3 -I 04_typologie.py DOSSIER_INV SORTIE_DIR"""
import sys, os, csv, re, collections, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, occ, net
inv, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
R = list(csv.DictReader(open(f"{inv}/occurrences_classees.tsv", encoding="utf-8"), delimiter="\t"))
BOIL = re.compile(r"may be attached|on peut apposer")
def cfg(r):
    """nom de configuration et déterminabilité par délimiteurs"""
    if r["niveau"] == "parenthese":
        return ("P-INI", "DET") if r["gauche"] == "initial" else ("P-INT", "DET")
    g, f = r["gauche"], r["fin"]
    if r["marqueur"] == "il_se_peut": return ("L-IMPERS", "DET")      # « il se peut que … » : la proposition qui suit, sujet compris
    virg_apres = f == ","
    if g in ("debut_prop", "apres_titre"): return ("L-DEB", "DET")
    if g == "virgule": return ("L-VIRG-fin", "DET") if not virg_apres else ("L-VIRG-virg", "AMB")
    if g == "copule": return ("L-COP-fin", "DET") if not virg_apres else ("L-COP-virg", "AMB")
    if g == "relatif": return ("L-REL-fin", "DET") if not virg_apres else ("L-REL-virg", "AMB")
    if g.startswith("coord"): return ("L-COORD-fin", "DET") if not virg_apres else ("L-COORD-virg", "AMB")
    if g == "apres_mot": return ("L-SUJ-fin", "AMB") if not virg_apres else ("L-SUJ-virg", "AMB")
    return ("L-AUTRE", "AMB")
rows = [r for r in R if r["famille"] in "FHO" and r["partie"] == "1" and not BOIL.search(r["libelle"][int(r["deb"]):int(r["deb"]) + 30] if False else "")]
# exclure les marqueurs « capacité » (peut être identifié), mois « May » déjà exclu par la casse
rows = [r for r in rows if not re.match(r"(peut|peuvent) être identifi", r["libelle"][int(r["fin_m"]) - len(r["texte"]):int(r["fin_m"]) + 20])]
random.seed(11)
agg = collections.defaultdict(lambda: dict(occ=0, lig=set(), ex=[]))
for r in rows:
    c, d = cfg(r)
    k = (r["langue"], r["famille"], c, d)
    a = agg[k]; a["occ"] += 1; a["lig"].add((r["notation"], r["libelle"]))
    t = r["libelle"]; i, j = int(r["deb"]), int(r["fin_m"])
    a["ex"].append((r["notation"], r["texte"], t[max(0, i - 40):i] + "[[" + t[i:j] + "]]" + t[j:j + 60]))
with open(f"{out}/typologie_FHO.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.writer(fh, delimiter="\t"); w.writerow(["langue", "famille", "configuration", "determinable", "occurrences", "lignes", "exemple_1", "exemple_2"])
    for k, a in sorted(agg.items()):
        ex = []
        seen = set()
        random.shuffle(a["ex"])
        for e in a["ex"]:
            if e[2] in seen: continue
            seen.add(e[2]); ex.append(f"{e[0]} | {e[2]}")
            if len(ex) == 2: break
        while len(ex) < 2: ex.append("")
        w.writerow([*k, a["occ"], len(a["lig"]), *ex])
# synthèse par langue et famille : DET / AMB
syn = collections.Counter()
for k, a in agg.items(): syn[(k[0], k[1], k[3])] += len(a["lig"])
print(sorted(syn.items()))
tot = collections.Counter()
for (lg, fam, d), n in syn.items(): tot[(lg, d)] += n
print(tot)
