"""Typologie des constructions d'alternative (famille A) dans la partie propre des libellés, avec la forme de leurs conjoints.
Usage : python3 -I 05_alternatives.py INDEX.pkl SORTIE_DIR"""
import sys, os, re, csv, pickle, collections, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, occ, net, estimateur as E
sys.setrecursionlimit(100000)
ixp, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
ix = pickle.load(open(ixp, "rb")); corpus = lib.charger(avec_cles=False)
FN = E.DET_PREP
def mot_seul(nt, toks, k_deb, k_fin, lg):
    """le conjoint formé des jetons k_deb..k_fin (sans déterminant ni préposition) est-il un seul mot plein ? -> bool"""
    ks = [k for k in range(k_deb, k_fin + 1) if toks[k][2].lower() not in FN[lg]]
    return len(ks) == 1
rows = []; agg = collections.defaultdict(lambda: dict(lig=set(), ex=[]))
random.seed(7)
for (n, lg), L in sorted(ix.items()):
    r = L[0]; tx = corpus.get((lg, n))
    if not tx: continue
    t = tx[0][1]; p1 = occ.parties(t)[0][2]
    nt, parens = net.net(p1); toks = E.jetons(nt); props = E.propositions(nt)
    typ = r["type"] if r["type"] in ("scene", "classe", "gabarit", "genre") else "autre"
    # --- alternatives libres
    for mt in re.finditer(E.ALT[lg], nt, flags=re.I):
        i, j = mt.start(), mt.end(); w = mt.group().lower()
        pa, pb = E.borne_prop(props, i)
        left = [k for k, (s, e, _) in enumerate(toks) if e <= i and s >= pa]
        right = [k for k, (s, e, _) in enumerate(toks) if s >= j and e <= pb]
        if w in ("either", "soit") : sub = "either/soit"
        elif w in ("and/or", "et/ou"): sub = "and/or"
        elif w == "ou bien": sub = "ou bien"
        else: sub = "or/ou"
        if not left or not right: pat = "sans conjoint (début/fin)"; det = "AMB"
        else:
            # conjoint gauche : jeton unique si le jeton précédent est un délimiteur ou un mot-outil ; droite : jeton unique si le suivant l'est
            kl = left[-1]; kr = next((k for k in right if toks[k][2].lower() not in FN[lg]), right[0])
            avant = nt[:toks[kl][0]].rstrip()
            gauche_seul = avant == "" or avant[-1] in ",;:" or (len(toks[kl - 1:kl]) and toks[kl - 1][2].lower() in FN[lg] and kl - 1 >= 0 and True)
            apres = nt[toks[kr][1]:].lstrip()
            droite_seul = apres == "" or apres[0] in ",;:~" or apres.split(" ")[0].lower() in FN[lg] or re.match(r"(and|or|et|ou)\b", apres, re.I) is not None
            # le jeton précédent le conjoint gauche est un verbe ou un nom ? on ne le sait pas : on exige un mot-outil ou un délimiteur
            if kl - 1 >= 0 and toks[kl - 1][2].lower() not in FN[lg] and avant[-1:] not in ",;:" and avant != "": gauche_seul = False
            pat = "conjoints d'un mot" if gauche_seul and droite_seul else "conjoints groupes ou propositions"
            det = "DET" if pat.startswith("conjoints d'un") else "AMB"
        agg[(lg, typ, "libre", sub, pat, det)]["lig"].add(n)
        agg[(lg, typ, "libre", sub, pat, det)]["ex"].append((n, t[:150]))
    for (o, f, c, cl) in parens:
        if cl != "alternative": continue
        pa, pb = E.borne_prop(props, o)
        left = [k for k, (s, e, _) in enumerate(toks) if e <= o and s >= pa]
        if not left: pat, det = "parenthèse sans antécédent", "AMB"
        else:
            kl = left[-1]; avant = nt[:toks[kl][0]].rstrip()
            seul = avant == "" or avant[-1] in ",;:" or toks[kl - 1][2].lower() in FN[lg] if kl >= 1 else True
            pat = "antécédent d'un mot" if seul else "antécédent groupe"; det = "DET" if seul else "AMB"
        sub = re.match(r"(or|ou|alternatively|alternativement|ou bien|and/or)", c.strip(), re.I).group(1).lower()
        agg[(lg, typ, "parenthèse", sub, pat, det)]["lig"].add(n)
        agg[(lg, typ, "parenthèse", sub, pat, det)]["ex"].append((n, t[:150]))
with open(f"{out}/typologie_alternatives.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.writer(fh, delimiter="\t"); w.writerow(["langue", "type_ligne", "forme", "sous_type", "conjoints", "determinable", "lignes", "exemple_1", "exemple_2"])
    for k, a in sorted(agg.items()):
        ex = []; seen = set(); random.shuffle(a["ex"])
        for e in a["ex"]:
            if e[0] in seen: continue
            seen.add(e[0]); ex.append(f"{e[0]} | {e[1]}")
            if len(ex) == 2: break
        while len(ex) < 2: ex.append("")
        w.writerow([*k, len(a["lig"]), *ex])
tot = collections.Counter()
for k, a in agg.items():
    tot[(k[0], k[2], k[5])] += len(a["lig"])
print(sorted(tot.items()))
