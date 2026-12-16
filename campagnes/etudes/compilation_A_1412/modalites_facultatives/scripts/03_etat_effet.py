"""État actuel (statut, raisons, nécessaire) des lignes à marqueur et effet estimé de la règle sur la nécessaire.
Usage : python3 -I 03_etat_effet.py INDEX.pkl SORTIE_DIR"""
import sys, os, csv, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, occ, net, estimateur as E
sys.setrecursionlimit(100000)
ixp, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
import pickle
ix = pickle.load(open(ixp, "rb"))
corpus = lib.charger(avec_cles=False)
def fmt(a):
    def f(x):
        if isinstance(x, lib.T): return x.f + "(" + ",".join(f(y) for y in x.a if not (isinstance(y, lib.T) and y.f == "v")) + ")"
        if isinstance(x, list): return "[" + ",".join(f(y) for y in x) + "]"
        return str(x)
    return f(a)
def raisons_cles(rs):
    out = []
    for r in rs:
        out.append(r.f if isinstance(r, lib.T) else str(r))
    return out
rows = []
for (n, lg), L in sorted(ix.items()):
    r = L[0]
    txts = corpus.get((lg, n))
    if not txts: continue
    t = txts[0][1]
    pts = occ.parties(t); p1 = pts[0][2]
    R = E.regions_facultatives(lg, p1)
    if not R["marqueurs"]: continue
    toks = R["toks"]; allt = set(range(len(toks)))
    nec = E.atomes_nec(r["nec"])
    racine_nec = r["nec"].a[1].f if isinstance(r["nec"], lib.T) and r["nec"].f == "requete" and isinstance(r["nec"].a[1], lib.T) else "aucune"
    hors_champ = r["type"] in ("individu", "recit", "concept", "rubrique", "attribut", "inconnu")     # la nécessaire n'y vient pas du texte (nom de la clé)
    if hors_champ: nec = []
    def ret(region): return E.retirables(nec, toks, region, allt - region)
    F_min, F_max = R["fac_min"], R["fac_max"]
    A_min, A_max = R["alt_min"], R["alt_max"]
    if racine_nec == "ou": A_min, A_max = set(), set()      # l'alternative est déjà une union dans la nécessaire
    Q_min, Q_max = R["altp_min"], R["altp_max"]
    P = R["pat"]
    res = {}
    for nom, (mn, mx) in dict(F=(F_min, F_max), A=(A_min, A_max), Q=(Q_min, Q_max), P=(P, P)).items():
        res[nom] = ([fmt(a) for a in ret(mn)], [fmt(a) for a in ret(mx)])
    # région totale : réunion (borne basse = réunion des bornes basses)
    tot_min = F_min | A_min | Q_min | P; tot_max = F_max | A_max | Q_max | P
    rtmin, rtmax = ret(tot_min), ret(tot_max)
    rF=lambda: None
    CODE = dict(adv="A", verbe="V", option="O", pat="P", alt="L", altpar="Q", alt_det="D")
    kinds = sorted({CODE[m[0]] for m in R["marqueurs"]})
    rs = raisons_cles(r["raisons"])
    rows.append(dict(langue=lg, notation=n, type=r["type"], racine_nec=racine_nec, statut=r["statut"], raisons="|".join(sorted(set(rs))), marqueurs=";".join(f"{m[0]}:{m[1]}:{m[2]}:{'amb' if m[3] else 'det'}" for m in R["marqueurs"]),
                     genres="".join(kinds), nec_n=len(nec), F_min=len(res["F"][0]), F_max=len(res["F"][1]), A_min=len(res["A"][0]), A_max=len(res["A"][1]), Q_min=len(res["Q"][0]), Q_max=len(res["Q"][1]), P_min=len(res["P"][0]),
                     tot_min=len(rtmin), tot_max=len(rtmax), retire_min=" ; ".join(fmt(a) for a in rtmin), retire_max=" ; ".join(fmt(a) for a in rtmax),
                     retF_min=" ; ".join(res["F"][0]), retF_max=" ; ".join(res["F"][1]), retA_min=" ; ".join(res["A"][0]), retA_max=" ; ".join(res["A"][1]), retQ_min=" ; ".join(res["Q"][0]), retQ_max=" ; ".join(res["Q"][1]), vide_F_max=int(len(nec) > 0 and len(res["F"][1]) == len(nec)), vide_F_min=int(len(nec) > 0 and len(res["F"][0]) == len(nec)), nec_vide_max=int(len(nec) > 0 and len(rtmax) == len(nec)), nec_txt=" ; ".join(fmt(a) for a, _ in nec), libelle=p1))
cols = list(rows[0].keys())
with open(f"{out}/effet_par_ligne.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=cols, delimiter="\t"); w.writeheader()
    for r in rows: w.writerow(r)
print(len(rows), "lignes à marqueur (partie 1, texte lu)")
