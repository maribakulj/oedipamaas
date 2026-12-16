"""Chargement des libellés Iconclass (lecture seule). Usage : import lib (python3 -I avec sys.path explicite)."""
import os, glob, re
RES = "/home/user/donnees/ressources/iconclass"
def charger(avec_cles=True):
    """{(langue, notation): [libellé,...]} ; un libellé par ligne 'N|texte'."""
    d = {}
    for lg in ("en", "fr"):
        for f in sorted(glob.glob(f"{RES}/txt/{lg}/txt_{lg}_*.txt")):
            base = os.path.basename(f)
            if (not avec_cles) and ("keys" in base or "shakespeare" in base):
                continue
            with open(f, encoding="utf-8") as fh:
                for ln in fh:
                    ln = ln.rstrip("\n")
                    if "|" not in ln:
                        continue
                    n, t = ln.split("|", 1)
                    d.setdefault((lg, n), []).append((base, t))
    return d
def division(n):
    return n[0] if n and n[0].isdigit() else "?"

# ------------------------------------------------------------------ termes Prolog (write_term ignore_ops, quoted)
class T:
    __slots__ = ("f", "a")
    def __init__(self, f, a): self.f, self.a = f, a
    def __repr__(self): return f"{self.f}({', '.join(map(repr, self.a))})"
class S(str):
    """chaîne Prolog"""
_tok = re.compile(r"""\s*(?:(?P<q>'(?:[^'\\]|\\.|'')*')|(?P<s>"(?:[^"\\]|\\.)*")|(?P<n>-?\d+(?:\.\d+)?)|(?P<a>[^\W\dA-Z]\w*|_\w*|[^\w\s(),\[\]|'"]+)|(?P<p>[(),\[\]|]))""")
def _unq(s):
    return re.sub(r"\\(.)|''", lambda m: (m.group(1) if m.group(1) else "'"), s[1:-1])
def parse_terme(s):
    pos = [0]
    def tok():
        m = _tok.match(s, pos[0])
        if not m: raise ValueError("terme illisible vers %r" % s[pos[0]:pos[0]+40])
        pos[0] = m.end(); return m
    def peek():
        m = _tok.match(s, pos[0]); return m
    def terme():
        m = tok()
        if m.group("q") is not None: name = _unq(m.group("q")); quoted = True
        elif m.group("s") is not None: return S(_unq(m.group("s")))
        elif m.group("n") is not None:
            v = m.group("n"); return float(v) if "." in v else int(v)
        elif m.group("a") is not None: name = m.group("a"); quoted = False
        else:
            p = m.group("p")
            if p == "[":
                L = []
                n = peek()
                if n and n.group("p") == "]": tok(); return L
                while True:
                    L.append(terme()); n = tok()
                    if n.group("p") == "]": return L
                    if n.group("p") == "|":
                        L.append(("queue", terme())); tok(); return L
            raise ValueError("jeton %r" % p)
        n = peek()
        if n and n.group("p") == "(" and n.start("p") == m.end():
            tok(); args = []
            while True:
                args.append(terme()); n = tok()
                if n.group("p") == ")": return T(name, args)
        return name
    return terme()
def charger_index(chemin):
    """lignes de l'index : dict {(notation, langue): dict}"""
    out = {}
    with open(chemin, encoding="utf-8") as fh:
        for ln in fh:
            ch = ln.rstrip("\n").split("\t")
            if len(ch) != 8: raise ValueError("ligne d'index à %d champs" % len(ch))
            n = parse_terme(ch[0]); lg = ch[1]
            out.setdefault((n, lg), []).append(dict(notation=n, langue=lg, type=ch[2], suff=parse_terme(ch[3]), nec=parse_terme(ch[4]),
                                statut=ch[5], raisons=parse_terme(ch[6]), famille=parse_terme(ch[7])))
    return out
def atomes(req):
    """les atomes (feuilles) d'une requête : liste de T, aplatie sur et/ou/..."""
    if isinstance(req, T) and req.f == "requete": return atomes(req.a[1])
    if isinstance(req, T) and req.f in ("et", "ou"):
        L = req.a[0]; r = []
        for x in L: r += atomes(x)
        return r
    if isinstance(req, T): return [req]
    return []

def index_cache(chemin_tsv, cache):
    import pickle, os
    if os.path.exists(cache) and os.path.getmtime(cache) > os.path.getmtime(chemin_tsv):
        with open(cache, "rb") as fh: return pickle.load(fh)
    import sys; sys.setrecursionlimit(100000)
    ix = charger_index(chemin_tsv)
    with open(cache, "wb") as fh: pickle.dump(ix, fh)
    return ix
