import sys; sys.path.insert(0,'.')
from defs import *
def ruptures(c):
    """Pour chaque composante non principale : le jeton sommet (tête hors de la composante), sa relation de dépendance, la préposition (case), la tête."""
    a = c["adaptateur"]; i = info_def(c); tk = i["tk"]
    comps = i["comps"]
    # jetons par composante
    def toks_of(comp):
        out = set()
        for v in comp:
            m = re.match(r"[ev]_(\d+)_(\d+)", v)
            if m: out.add((int(m.group(1)), int(m.group(2))))
        return out
    comp_toks = [toks_of(k) for k in comps]
    owner = {}
    for ci, ts in enumerate(comp_toks):
        for t in ts: owner[t] = ci
    # composante principale : celle qui contient la racine, sinon la plus grande
    root = [k for k, t in tk.items() if t[6] == "root"]
    main = None
    for r in root:
        if r in owner: main = owner[r]; break
    if main is None: main = max(range(len(comps)), key=lambda x: len(comps[x]))
    out = []
    for ci, ts in enumerate(comp_toks):
        if ci == main: continue
        # sommet : le jeton de la composante dont la tête est hors de la composante (on remonte aussi par les jetons non liés)
        tops = []
        for (s, i_) in ts:
            t = tk[(s, i_)]
            if (s, t[5]) not in ts: tops.append((s, i_))
        for (s, i_) in tops:
            t = tk[(s, i_)]
            # chaîne de têtes jusqu'à un jeton d'une autre composante
            h = t[5]; chain = []
            cur = (s, i_); dep = t[6]
            case = [x for x in tk.values() if x[5] == t[0] and x[6] == "case" and True]
            case = [x[2] for x in case if (s, x[0]) in tk and tk[(s, x[0])] is x]
            # la préposition : enfant 'case' du sommet
            prep = [tk[(s, x)][2] for x in range(1, 200) if (s, x) in tk and tk[(s, x)][5] == t[0] and tk[(s, x)][6] == "case"]
            mark = [tk[(s, x)][2] for x in range(1, 200) if (s, x) in tk and tk[(s, x)][5] == t[0] and tk[(s, x)][6] in ("mark", "cc")]
            # tête : remonter jusqu'à un jeton possédé par une autre composante
            hh = (s, t[5]); hops = 0; relais = []
            while hh in tk and hh not in owner and tk[hh][6] != "root" and hops < 10:
                relais.append(tk[hh][2] + "/" + tk[hh][6]); hh = (s, tk[hh][5]); hops += 1
            tete = tk.get(hh)
            out.append(dict(top=t[2], upos=t[3], dep=dep, prep=prep, mark=mark, head=(tete[2] + ":" + tete[3] if tete else "racine"),
                            owner_head=owner.get(hh), relais=relais, comp=ci, main=main))
    return out
if __name__ == "__main__":
    res, P = charger('c4')
    for c in res['cas']:
        a = c['adaptateur']
        if a['statut_compilation'] == 'compilee': continue
        print(c['id'], '|', a['net'])
        for r in ruptures(c): print('    ', r)
