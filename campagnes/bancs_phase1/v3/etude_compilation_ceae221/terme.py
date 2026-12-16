"""Petit lecteur de termes Prolog (suite des suffisantes) : atomes, chaînes entre quotes, termes composés, listes."""
import re
TOK = re.compile(r"""\s*(?:('(?:[^'\\]|\\.|'')*')|("(?:[^"\\]|\\.)*")|([A-Za-z_][A-Za-z0-9_]*)|(-?\d+)|([(),\[\]|]))""")
class T(tuple):
    pass
def lire(s):
    pos = 0; toks = []
    while pos < len(s):
        m = TOK.match(s, pos)
        if not m:
            if s[pos:].strip() == "": break
            raise ValueError("terme illisible : " + s[pos:pos+30])
        pos = m.end()
        for i, g in enumerate(m.groups()):
            if g is not None:
                toks.append((i, g)); break
    it = [0]
    def peek(): return toks[it[0]] if it[0] < len(toks) else None
    def nxt(): t = toks[it[0]]; it[0] += 1; return t
    def terme():
        k, g = nxt()
        if k == 0: v = g[1:-1].replace("\\'", "'").replace("''", "'"); fonct = v
        elif k == 1: return ("str", g[1:-1])
        elif k == 3: return ("int", int(g))
        elif k == 2: fonct = g
        elif g == "[":
            xs = []
            if peek() == (4, "]"): nxt(); return ("list", xs)
            while True:
                xs.append(terme()); t = nxt()
                if t == (4, "]"): break
            return ("list", xs)
        else: raise ValueError("inattendu " + g)
        if peek() == (4, "("):
            nxt(); args = []
            while True:
                args.append(terme()); t = nxt()
                if t == (4, ")"): break
            return (fonct, *args)
        return ("atom", fonct)
    return terme()
def vars_(t, out=None):
    out = [] if out is None else out
    if isinstance(t, tuple):
        if t[0] == "v" and len(t) == 2 and t[1][0] == "atom": out.append(t[1][1])
        else:
            for a in t[1:]:
                if isinstance(a, tuple): vars_(a, out)
                elif isinstance(a, list): [vars_(x, out) for x in a]
    return out
def plat(t):
    """terme -> chaîne lisible"""
    if t[0] == "atom": return t[1]
    if t[0] == "str": return t[1]
    if t[0] == "int": return str(t[1])
    if t[0] == "list": return "[" + ",".join(plat(x) for x in t[1]) + "]"
    if t[0] == "v": return plat(t[1])
    return t[0] + "(" + ",".join(plat(a) for a in t[1:]) + ")"
def conjoints(s):
    """La suffisante requete(Id, F) -> liste des conjoints atomiques de F (et(...) aplati ; ou(...) gardé)."""
    q = lire(s); F = q[2]
    def aplat(f):
        if f[0] == "et": return [x for g in f[1][1] for x in aplat(g)]
        return [f]
    return aplat(F)
