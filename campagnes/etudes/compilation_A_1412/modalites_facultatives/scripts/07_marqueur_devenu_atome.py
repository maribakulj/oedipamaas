"""Un mot marqueur entré dans la requête comme un type/nom/événement (défaut de lecture voisin) : comptage dans la suffisante et la nécessaire.
Usage : python3 -I 07_marqueur_devenu_atome.py INDEX.pkl SORTIE_DIR"""
import sys, os, pickle, collections, csv
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, net
sys.setrecursionlimit(100000)
ix = pickle.load(open(sys.argv[1], "rb")); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
MOTS = {"en": {"sometimes", "usually", "often", "occasionally", "generally", "mostly", "possibly", "perhaps", "maybe", "especially", "particular", "alternatively", "either", "possible", "optional", "instead", "also", "other", "etc"},
        "fr": {"parfois", "souvent", "généralement", "habituellement", "éventuellement", "particulier", "notamment", "surtout", "possible", "également", "aussi", "autre", "etc", "soit"}}
c = collections.Counter(); rows = []
for (n, lg), L in ix.items():
    r = L[0]
    for part, req in (("suff", r["suff"]), ("nec", r["nec"])):
        for a in lib.atomes(req):
            w = net.mots_atome(a)
            if not w: continue
            for ws in w:
                if len(ws) == 1 and next(iter(ws)) in {net.racine(x) for x in MOTS[lg]}:
                    c[(lg, part, a.f, next(iter(ws)), r["statut"])] += 1; rows.append((lg, n, r["statut"], part, str(a)[:80]))
with open(f"{out}/marqueur_devenu_atome.tsv", "w", encoding="utf-8") as fh:
    fh.write("langue\tnotation\tstatut\tpartie\tatome\n")
    for x in rows: fh.write("\t".join(x) + "\n")
agg = collections.Counter()
for (lg, part, f, w, st), v in c.items(): agg[(lg, part, w)] += v
print(sorted(agg.items(), key=lambda kv: -kv[1])[:30])
print("lignes distinctes :", len({(x[0], x[1]) for x in rows}))
