"""Simulation (hors dépôt, forme seulement) de règles de compilation qui relieraient les composantes : ce que la requête dirait si le
compilateur lisait le lien. C'est un contrefactuel de mesure, pas une implémentation : on y mesure ce que des atomes de liaison
ajoutés font aux statuts du noyau (ils ne peuvent que durcir la requête)."""
import sys; sys.path.insert(0, '.')
from typologie2 import *
from variantes import ecrire
DEST = {"to"}
def var_de(tok, comp_vars):
    s, i = tok
    for pre in ("v", "e"):
        v = f"{pre}_{s}_{i}"
        if v in comp_vars: return v
    return None
def atomes_de_liaison(c, scenario):
    """scenario : set de {'pp_verbe', 'pp_nom', 'conj'} ; rend la liste d'atomes (tuples) à ajouter + l'étiquette de chaque."""
    a = c["adaptateur"]; i = info_def(c); tk = i["tk"]; comps = i["comps"]; conj = i["conj"]
    out = []
    def toks_of(comp):
        o = set()
        for v in comp:
            m = re.match(r"[ev]_(\d+)_(\d+)", v)
            if m: o.add((int(m.group(1)), int(m.group(2))))
        return o
    comp_toks = [toks_of(k) for k in comps]
    owner = {}
    for ci, ts in enumerate(comp_toks):
        for t in ts: owner[t] = ci
    root = [k for k, t in tk.items() if t[6] == "root"]
    main = None
    for r in root:
        if r in owner: main = owner[r]; break
    if main is None: main = max(range(len(comps)), key=lambda x: len(comps[x]))
    for ci, ts in enumerate(comp_toks):
        if ci == main: continue
        for (s, i_) in ts:
            t = tk[(s, i_)]
            if (s, t[5]) in ts: continue
            dep = t[6]
            prep = [tk[(s, x)][2] for x in range(1, 200) if (s, x) in tk and tk[(s, x)][5] == t[0] and tk[(s, x)][6] == "case"]
            p = " ".join(prep)
            hh = (s, t[5]); hops = 0
            while hh in tk and hh not in owner and tk[hh][6] != "root" and hops < 10: hh = (s, tk[hh][5]); hops += 1
            if hh not in owner: continue
            hvar = var_de(hh, comps[owner[hh]]); tvar = var_de((s, i_), comps[ci])
            if not hvar or not tvar: continue
            # (1) complément prépositionnel d'un verbe
            if dep in ("obl", "nmod", "obl:agent") and p and "pp_verbe" in scenario and hvar.startswith("v_") and p not in ("without", "as", "by"):
                role = "destinataire" if p in DEST else "lieu"
                out.append((("role", ("v", ("atom", hvar)), ("atom", role), ("v", ("atom", tvar))), "pp_verbe:" + p))
            # (2) complément prépositionnel d'un nom
            elif dep in ("obl", "nmod") and p and "pp_nom" in scenario and hvar.startswith("e_") and p != "without":
                out.append((("relation", ("v", ("atom", hvar)), ("atom", p), ("v", ("atom", tvar))), "pp_nom:" + p))
            # (3) coordination nominale distribuée (pas l'alternative « ou »)
            elif dep == "conj" and "conj" in scenario and t[3] in ("NOUN", "PROPN") and "or" not in [tk[(s, x)][2] for x in range(1, 200) if (s, x) in tk and tk[(s, x)][5] == t[0] and tk[(s, x)][6] == "cc"]:
                for cj in conj:
                    if cj[0] in ("role", "relation") and cj[-1] == ("v", ("atom", hvar)):
                        nv = ("v", ("atom", tvar))
                        out.append((cj[:-1] + (nv,), "conj:" + cj[0]))
    return out
def requete_avec(c, ajouts, necessaire=False):
    qt = lire(c["adaptateur"]["suffisante"]); Id = qt[1]
    conj = conjoints(c["adaptateur"]["suffisante"])
    exist = {plat(x) for x in conj}
    nouv = [x for x, _ in ajouts if plat(x) not in exist]
    allc = conj + nouv
    body = allc[0] if len(allc) == 1 else ("et", ("list", allc))
    return "requete(" + ecrire(Id) + "," + ecrire(body) + ")"
if __name__ == "__main__":
    res, P = charger('c4')
    tot = collections.Counter(); defs = collections.Counter()
    for c in res["cas"]:
        if c["adaptateur"]["statut_compilation"] == "compilee": continue
        al = atomes_de_liaison(c, {"pp_verbe", "pp_nom", "conj"})
        for _, lab in al: tot[lab.split(":")[0]] += 1
        # la définition est-elle entièrement reliée après ajout ?
        if al:
            conj = conjoints(c["adaptateur"]["suffisante"]) + [x for x, _ in al]
            defs["reliée" if len(comp_connexes(conj)) == 1 else "reste_non_reliée"] += 1
        else: defs["aucun_ajout"] += 1
    print(tot, defs)
