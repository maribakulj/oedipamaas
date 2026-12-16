"""Synthèse chiffrée : effet estimé sur la nécessaire, limites, cas de type CE22, interaction avec la négation, parenthèses modales.
Usage : python3 -I 06_synthese.py INDEX.pkl DOSSIER_EFFET SORTIE_DIR"""
import sys, os, re, csv, pickle, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib, occ, net, estimateur as E
sys.setrecursionlimit(100000)
ixp, eff, out = sys.argv[1:4]; os.makedirs(out, exist_ok=True)
ix = pickle.load(open(ixp, "rb")); corpus = lib.charger(avec_cles=False)
R = list(csv.DictReader(open(f"{eff}/effet_par_ligne.tsv", encoding="utf-8"), delimiter="\t"))
I = lambda r, k: int(r[k])
def cause(r):
    c = []
    if I(r, "F_max") > 0: c.append("F")        # fréquence, hedge, modal, option
    if I(r, "A_max") > 0: c.append("L")        # alternative libre
    if I(r, "Q_max") > 0: c.append("Q")        # alternative entre parenthèses
    return "".join(c)
res = []
def ligne(label, rs):
    return dict(ensemble=label, lignes=len(rs), nec_change_borne_basse=sum(1 for r in rs if I(r, "tot_min") > 0), nec_change_borne_haute=sum(1 for r in rs if I(r, "tot_max") > 0),
                limites_declarees=sum(1 for r in rs if r["retire_min"] != r["retire_max"] and I(r, "tot_max") > 0),
                nec_vide_borne_haute=sum(1 for r in rs if I(r, "nec_vide_max") > 0 and I(r, "tot_max") > 0), nec_vide_par_F_borne_haute=sum(1 for r in rs if I(r, "vide_F_max") > 0), nec_vide_par_F_borne_basse=sum(1 for r in rs if I(r, "vide_F_min") > 0), suffisante_modifiee=0)
for lg in ("en", "fr"):
    for st in ("tous", "compilee", "partielle", "non_prise_en_charge"):
        rs = [r for r in R if r["langue"] == lg and (st == "tous" or r["statut"] == st)]
        res.append(dict(langue=lg, statut=st, cause="toutes", **ligne("lignes à marqueur", rs)))
        for c in ("F", "L", "Q"):
            rc = [r for r in rs if c in cause(r)]
            res.append(dict(langue=lg, statut=st, cause=c, **ligne("lignes dont la cause " + c + " est non vide", rc)))
with open(f"{out}/effet_synthese.tsv", "w", encoding="utf-8", newline="") as fh:
    cols = ["langue", "statut", "cause", "ensemble", "lignes", "nec_change_borne_basse", "nec_change_borne_haute", "limites_declarees", "nec_vide_borne_haute", "nec_vide_par_F_borne_haute", "nec_vide_par_F_borne_basse", "suffisante_modifiee"]
    w = csv.DictWriter(fh, fieldnames=cols, delimiter="\t"); w.writeheader(); [w.writerow(x) for x in res]
# --- cas de type CE22 : nécessaire qui exige ce que le libellé ne donne que sous un marqueur de fréquence/hedge/option (F), ou sous une alternative
with open(f"{out}/cas_type_CE22.tsv", "w", encoding="utf-8", newline="") as fh:
    cols = ["langue", "notation", "statut", "type", "raisons", "cause", "borne", "atomes_retires_bas", "atomes_retires_haut", "nec", "libelle"]
    w = csv.writer(fh, delimiter="\t"); w.writerow(cols)
    n = 0
    for r in sorted(R, key=lambda r: (r["statut"] != "compilee", r["langue"], r["notation"])):
        if I(r, "tot_max") == 0: continue
        borne = "certaine" if I(r, "tot_min") > 0 else "possible"
        w.writerow([r["langue"], r["notation"], r["statut"], r["type"], r["raisons"], cause(r), borne, r["retire_min"], r["retire_max"], r["nec_txt"], r["libelle"]]); n += 1
print("cas de type CE22 (toutes causes, borne haute) :", n)
# --- interaction avec la négation : un marqueur F/H/O libre et un négateur dans la même proposition
NEG = {"en": r"(?<![\w-])(not|no|without|never|neither|nor|cannot|non-\w+)(?![\w-])", "fr": r"(?<![\w-])(ne|n'|pas|sans|non|jamais|aucun|aucune|ni)(?![\w-])"}
neg_rows = []
for r in R:
    lg = r["langue"]; p1 = r["libelle"]
    nt, _ = net.net(p1); props = E.propositions(nt)
    for m in re.finditer(E.ADV[lg] + "|" + E.VERBE[lg] + "|" + E.OPTION[lg], nt, flags=re.I):
        pa, pb = E.borne_prop(props, m.start())
        seg = nt[pa:pb]
        nm = re.search(NEG[lg], seg, flags=re.I)
        if nm: neg_rows.append((lg, r["notation"], r["statut"], r["type"], m.group(), nm.group(), p1)); break
with open(f"{out}/negation_et_modalite.tsv", "w", encoding="utf-8", newline="") as fh:
    w = csv.writer(fh, delimiter="\t"); w.writerow(["langue", "notation", "statut", "type", "marqueur", "negateur", "libelle"])
    for x in neg_rows: w.writerow(x)
print("lignes avec négateur dans la proposition du marqueur :", collections.Counter((x[0]) for x in neg_rows))
# --- parenthèses ouvertes par un marqueur F/H/O : effet sur les raisons (parenthese_non_lue) de la suffisante
NOTES = {"lemme_corrige", "gerondif_reecrit", "gerondif_non_reecrit"}
MOD_PAR = {"en": r"^(sometimes|usually|often|occasionally|generally|mostly|frequently|possibly|perhaps|maybe|probably)\b", "fr": r"^(parfois|quelquefois|souvent|généralement|habituellement|occasionnellement|éventuellement|peut-être|probablement)\b"}
cnt = collections.Counter(); ex = collections.defaultdict(list)
for (n, lg), L in sorted(ix.items()):
    r = L[0]
    if r["statut"] != "partielle": continue
    nom = lambda x: x.f if isinstance(x, lib.T) else str(x)
    rs = [x for x in r["raisons"] if nom(x) not in NOTES]
    pnl = [x for x in rs if nom(x) == "parenthese_non_lue"]
    if not pnl: continue
    autres = [x for x in rs if nom(x) != "parenthese_non_lue"]
    modal = [x for x in pnl if re.match(MOD_PAR[lg], str(x.a[0]).strip(), re.I)]
    cnt[(lg, "partielle avec parenthese_non_lue")] += 1
    if modal: cnt[(lg, "dont au moins une parenthèse ouverte par un marqueur F/H")] += 1
    if modal and len(modal) == len(pnl) and not autres:
        cnt[(lg, "partielle SEULEMENT par des parenthèses ouvertes par un marqueur F/H")] += 1; ex[lg].append(n)
for k, v in sorted(cnt.items()): print(k, v)
with open(f"{out}/partielle_par_parenthese_modale_seule.tsv", "w", encoding="utf-8") as fh:
    fh.write("langue\tnotation\n")
    for lg in ex:
        for n in ex[lg]: fh.write(f"{lg}\t{n}\n")
# --- construction_modale déjà détectée par le moteur (dépendances) : par marqueur lexical
c = collections.defaultdict(lambda: [0, 0])
for r in R:
    for m in r["marqueurs"].split(";"):
        p = m.split(":")
        if p[0] in ("adv", "verbe", "option"):
            k = (r["langue"], p[1].lower()); c[k][0] += 1
            if "construction_modale" in r["raisons"]: c[k][1] += 1
with open(f"{out}/detection_actuelle_par_marqueur.tsv", "w", encoding="utf-8") as fh:
    fh.write("langue\tmarqueur\tlignes_hors_parenthese\tdont_construction_modale\n")
    for (lg, m), (a, b) in sorted(c.items(), key=lambda kv: (kv[0][0], -kv[1][0])): fh.write(f"{lg}\t{m}\t{a}\t{b}\n")
