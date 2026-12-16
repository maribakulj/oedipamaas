"""Lecteur minimal de termes Prolog (suffisant pour les faits requete_compilee/8 de requetes_index.pl)."""
import re

class Atome(str):
    pass

TOK = re.compile(r"""\s*(?:
    (?P<num>-?\d+(?:\.\d+)?)|
    (?P<atq>'(?:[^'\\]|\\.|'')*')|
    (?P<str>"(?:[^"\\]|\\.)*")|
    (?P<var>[A-Z_]\w*)|
    (?P<at>[^\W\d_]\w*)|
    (?P<punct>[()\[\],|]|:-|\.|/|-|\+|=|\\\+|<|>|:|;|~)
    )""", re.X)

def tokens(s):
    pos = 0
    n = len(s)
    out = []
    while pos < n:
        m = TOK.match(s, pos)
        if not m or m.end() == pos:
            if s[pos:].strip() == "":
                break
            raise ValueError("jeton illisible : " + s[pos:pos + 60])
        pos = m.end()
        k = m.lastgroup
        v = m.group(k)
        if k == "atq":
            v = v[1:-1].replace("\\'", "'").replace("''", "'").replace("\\\\", "\\")
            k = "at"
        elif k == "str":
            v = v[1:-1]
        elif k == "num":
            v = float(v) if "." in v else int(v)
        out.append((k, v))
    return out

class P:
    def __init__(self, toks):
        self.t = toks
        self.i = 0
    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else (None, None)
    def nxt(self):
        x = self.peek(); self.i += 1; return x
    def terme(self):
        k, v = self.nxt()
        if k in ("num", "str", "var"):
            return v
        if k == "at":
            if self.peek() == ("punct", "("):
                self.nxt()
                args = [self.terme()]
                while self.peek() == ("punct", ","):
                    self.nxt(); args.append(self.terme())
                assert self.nxt() == ("punct", ")")
                return (v, *args)
            return Atome(v)
        if (k, v) == ("punct", "["):
            xs = []
            if self.peek() == ("punct", "]"):
                self.nxt(); return xs
            xs.append(self.terme())
            while self.peek() == ("punct", ","):
                self.nxt(); xs.append(self.terme())
            assert self.nxt() == ("punct", "]")
            return xs
        if k == "punct" and v in ("~", "=", "<", ">", "+", "-", "/"):
            return Atome(v)
        raise ValueError("terme inattendu %r" % ((k, v),))

def lire_requete_compilee(ligne, nargs=7):
    """Lit les nargs premiers arguments de requete_compilee/8 ; le 8e (famille, avec l'opérateur /) est ignoré."""
    pre = "requete_compilee("
    assert ligne.startswith(pre)
    p = P(tokens(ligne[len(pre):]))
    args = [p.terme()]
    while len(args) < nargs:
        assert p.nxt() == ("punct", ",")
        args.append(p.terme())
    return args
