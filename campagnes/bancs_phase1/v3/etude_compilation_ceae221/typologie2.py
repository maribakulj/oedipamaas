"""Types par définition, familles, comptes (définitions et paires fr/en) ; écrit liste_paires_types.tsv et typologie.json."""
import sys, json; sys.path.insert(0,'.')
from typologie import *
FAM = {"A1": "F1 analyse du gérondif (étiqueté nom)", "A2": "F2 composé nominal non lexicalisé", "B": "F3 complément prépositionnel non relié",
       "G": "F3 complément prépositionnel non relié", "C": "F3 complément prépositionnel non relié", "D": "F4 coordination nominale",
       "E": "F5 lien entre événements (proposition)", "H": "F5 lien entre événements (proposition)", "N": "F7 négation (without)",
       "K": "F6 mot plein sans atome ou parenthèse non lue", "L": "F5 lien entre événements (proposition)", "M": "F6 mot plein sans atome ou parenthèse non lue"}
def famille(t):
    k = t.split("_")[0]
    return FAM.get(k) or FAM.get(k[0]) or "Z autre"
def types_de_definition(c):
    a = c["adaptateur"]; ts = set()
    rs = ruptures(c)
    # alternative « ou » : toute la chaîne de conj du même groupe est une alternative
    rts = [type_rupture(r) for r in rs]
    if "D2_conj_alternative_ou" in rts: rts = ["D2_conj_alternative_ou" if t.startswith("D1") else t for t in rts]
    ts.update(rts)
    for r in a["raisons"]:
        if r.startswith("non_couvert"): ts.add("K_mot_plein_sans_atome")
        elif r.startswith("evenement_sans_participant"): ts.add("L_evenement_sans_participant")
        elif r.startswith("parenthese_non_lue"): ts.add("M_parenthese_non_lue")
        elif r.startswith("construction_negative"): ts.add("N_negation_without")
    ts = {t.replace(" [sur nom]", "") for t in ts}  # le « sur nom » est une sous-distinction, gardée dans le détail
    return ts, rts
def omission_par_cas(P, ref="etablie"):
    m = collections.defaultdict(lambda: collections.Counter())
    for p in P:
        if p["ref"] == ref and p["st"] != "etablie":
            m[p["k"][0]][p["langue"]] += 1
    return m
if __name__ == "__main__":
    res, P = charger('c4')
    om = omission_par_cas(P)
    cas = {c["id"]: c for c in res["cas"]}
    nc = [c for c in res["cas"] if c["adaptateur"]["statut_compilation"] != "compilee"]
    D = {}
    for c in nc:
        ts, rts = types_de_definition(c)
        D[c["id"]] = dict(types=sorted(ts), familles=sorted({famille(t) for t in ts}), net=c["adaptateur"]["net"],
                          raisons=[re.sub(r"\(.*", "", r) for r in c["adaptateur"]["raisons"]], statut=c["adaptateur"]["statut_compilation"],
                          fr=om[c["id"]]["fr"], en=om[c["id"]]["en"])
    json.dump(D, open("typologie_definitions.json", "w"), ensure_ascii=False, indent=1)
    print("définitions non compilées", len(D), "dont avec omissions fr/en", sum(1 for d in D.values() if d['fr']), sum(1 for d in D.values() if d['en']))
    print("omissions fr/en (non compilées):", sum(d['fr'] for d in D.values()), sum(d['en'] for d in D.values()))
    def table(niveau):
        key = "types" if niveau == "fin" else "familles"
        allk = sorted({k for d in D.values() for k in d[key]})
        rows = []
        for k in allk:
            au_moins = [d for d in D.values() if k in d[key]]
            seul = [d for d in au_moins if len(d[key]) == 1]
            rows.append((k, len(au_moins), sum(d['fr'] for d in au_moins), sum(d['en'] for d in au_moins), len(seul), sum(d['fr'] for d in seul), sum(d['en'] for d in seul)))
        return rows
    for niv in ("fin", "famille"):
        print("\n== niveau", niv, "\n type | défs(au moins) | fr | en | défs(seul) | fr(seul) | en(seul)")
        for r in table(niv): print(" | ".join(map(str, r)))
    # tailles des ensembles
    print(collections.Counter(len(d['familles']) for d in D.values()))
