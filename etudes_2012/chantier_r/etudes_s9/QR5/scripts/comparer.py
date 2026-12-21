"""Q-R5 : compare deux sorties du moteur (base, variante) sur le même lot. Outil de mesure hors moteur (lecture seule de sorties JSONL).
Usage : python3 -I comparer.py BASE.jsonl VARIANTE.jsonl [SORTIE.json]
Codes >= conditionnel = statuts etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation (contrat X1).
Jugement de développement : classe_dev recopié de E1/scripts/rapport.py (étalon R3 de développement, non modifié)."""
import json, sys, collections
E1 = "/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E1"
COND = {"etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation"}
def charge(p):
    r = {}
    for l in open(p, encoding="utf-8"):
        if l.strip():
            d = json.loads(l); r[d["document"]] = d
    return r
def statuts(docs):
    out = {}
    for did, d in docs.items():
        for c in d.get("codes") or []:
            out[(did, c["notation"])] = c["satisfaction"]["statut"] if "statut" in c.get("satisfaction", {}) else c.get("statut")
    return out
# --- étalon ---
PAR = {}; cur = None; mode = None
for l in open("/home/user/donnees/iconclass-data/notations.txt", encoding="utf-8"):
    l = l.rstrip("\n")
    if l.startswith("N "): cur = l[2:].strip(); mode = None; continue
    if l[:2] in ("C ", "K ", "R "): mode = l[0]; v = l[2:].strip()
    elif l.startswith("; "): v = l[2:].strip()
    else:
        if l == "$": mode = None
        continue
    if mode == "C": PAR[v] = cur
def anc(c):
    r = []
    while c in PAR: c = PAR[c]; r.append(c)
    return r
ETALON = {}
for l in open("/home/user/donnees/etudes/chantier_r_1912/entrees/R3_etalon/etalon_gele_developpement.jsonl", encoding="utf-8"):
    r = json.loads(l); ETALON[r["cas"]] = r
def classe_dev(e, rec):
    F = {x["notation"]: x for x in rec["codes_figure"]}; G = {x["notation"]: x for x in rec["codes_figure_fermeture"]}
    if e in F: return "exact"
    if e in G: return "generalisation"
    ancs = set(anc(e)); meilleur = None
    for i in rec["codes_interdits_figure"]:
        n = i["notation"]
        if n == e or (i["portee"] == "descendants" and n in ancs):
            if meilleur is None or len(n) > len(meilleur["notation"]): meilleur = i
    if meilleur: return "interdit:" + meilleur["erreur"]
    if any(b in ancs for b in F): return "surspecification"
    return "hors_etalon"
index = json.load(open(E1 + "/entrees/index.json", encoding="utf-8"))
def dev(did, nota):
    s = [x for x in index[did]["sources"] if x["fichier"] == "cas_v1_1_developpement"]
    return classe_dev(nota, ETALON[s[0]["cas"]]) if s else None
TREIZE = {("B009","44G5111"),("B041","44G5111"),("B061","44G5111"),("B030","31E1"),("B058","31E1"),("B032","11L541411"),("B032","31F27"),
          ("B062","11L541411"),("B062","31F27"),("B051","42D4"),("sonde_S02","71C131"),("sonde_S03","71C131"),("sonde_S03","43C1131")}
if __name__ == "__main__":
    V = charge(sys.argv[2]); B = {k: v for k, v in charge(sys.argv[1]).items() if k in V}
    sb, sv = statuts(B), statuts(V)
    cb = {k for k, s in sb.items() if s in COND}; cv = {k for k, s in sv.items() if s in COND}
    retires = sorted(cb - cv); ajoutes = sorted(cv - cb)
    cl = collections.Counter(dev(d, n) or "sans_jugement" for d, n in retires)
    chg = [(k, sb[k], sv.get(k)) for k in sorted(sb) if k in sv and sb[k] != sv[k] and not (k in retires)]
    manque = sorted(set(sb) - set(sv))
    res = {"codes_base_cond": len(cb), "codes_variante_cond": len(cv), "retires": len(retires), "ajoutes": len(ajoutes),
           "retires_parmi_les_13": len([k for k in retires if k in TREIZE]), "les_13_non_retires": sorted(TREIZE - set(retires)),
           "retires_hors_13": [list(k) + [dev(*k)] for k in retires if k not in TREIZE],
           "retires_par_jugement_dev": dict(cl), "autres_changements_de_statut": [list(c) for c in chg][:50], "n_autres": len(chg),
           "codes_disparus_de_la_sortie": [list(k) for k in manque][:50],
           "documents_en_erreur": [d for d, x in V.items() if x.get("erreur")]}
    print(json.dumps(res, ensure_ascii=False, indent=1))
    if len(sys.argv) > 3: json.dump(res, open(sys.argv[3], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
