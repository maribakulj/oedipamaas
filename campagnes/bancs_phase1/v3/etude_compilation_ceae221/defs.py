"""Analyse des 216 définitions compilées : composantes, ruptures (non_lie), constructions."""
import sys; sys.path.insert(0,'.')
from charge import *
from terme import *
def comp_connexes(conj):
    V = set(); E = []
    for c in conj:
        for v in vars_(c): V.add(v)
        if c[0] in ("role", "relation", "meme"):
            vs = vars_(c); E.append((vs[0], vs[-1]))
    # variables ayant un atome (comme sans_atome/2)
    par = {v: v for v in V}
    def f(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for a, b in E: par[f(a)] = f(b)
    g = collections.defaultdict(set)
    for v in V: g[f(v)].add(v)
    return list(g.values())
def tokens(ph):
    return {(si+1, t[0]): t for si, s in enumerate(ph) for t in s}
def info_def(c):
    a = c["adaptateur"]
    conj = conjoints(a["suffisante"])
    comps = comp_connexes(conj)
    tk = tokens(a["phrases"])
    def tokvar(v):
        m = re.match(r"[ev]_(\d+)_(\d+)", v)
        return tk.get((int(m.group(1)), int(m.group(2)))) if m else None
    return dict(conj=conj, comps=comps, tk=tk, tokvar=tokvar)
