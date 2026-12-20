"""Analyseur de termes Prolog sérialisés (champ `terme` des preuves). Outil de mesure hors moteur (LISTES.md).
Représentation : atome -> A('nom') ; chaîne "…" -> S('…') ; entier -> int ; liste -> list ; composé -> C(foncteur, args) ;
opérateur infixe (symboles) -> C(op, [g, d]). Toute erreur lève ValueError (aucun repli)."""
from collections import namedtuple
import re
C = namedtuple("C", "f args")
class A(str): pass
class S(str): pass
SYM = set("+-*/\\^<>=~:.?@#&$")
def tokens(s):
    i, n = 0, len(s)
    while i < n:
        c = s[i]
        if c.isspace(): i += 1; continue
        if c in "()[],|": yield (c, c); i += 1; continue
        if c == "'":
            j = i + 1; b = []
            while True:
                if j >= n: raise ValueError("atome entre apostrophes non clos")
                if s[j] == "\\" and j + 1 < n:
                    e = s[j+1]; b.append({"n": "\n", "t": "\t"}.get(e, e)); j += 2; continue
                if s[j] == "'":
                    if j + 1 < n and s[j+1] == "'": b.append("'"); j += 2; continue
                    break
                b.append(s[j]); j += 1
            yield ("atom", "".join(b)); i = j + 1; continue
        if c == '"':
            j = i + 1; b = []
            while True:
                if j >= n: raise ValueError("chaîne non close")
                if s[j] == "\\" and j + 1 < n:
                    e = s[j+1]; b.append({"n": "\n", "t": "\t"}.get(e, e)); j += 2; continue
                if s[j] == '"':
                    if j + 1 < n and s[j+1] == '"': b.append('"'); j += 2; continue
                    break
                b.append(s[j]); j += 1
            yield ("str", "".join(b)); i = j + 1; continue
        if c.isdigit():
            j = i
            while j < n and s[j].isdigit(): j += 1
            yield ("int", int(s[i:j])); i = j; continue
        if c.isalpha() or c == "_":
            j = i
            while j < n and (s[j].isalnum() or s[j] == "_"): j += 1
            w = s[i:j]
            yield ("var" if (c.isupper() or c == "_") else "atom", w); i = j; continue
        if c in SYM:
            j = i
            while j < n and s[j] in SYM: j += 1
            yield ("op", s[i:j]); i = j; continue
        raise ValueError(f"caractère inattendu {c!r} en {i}")
def parse(s):
    toks = list(tokens(s)); pos = [0]
    def peek(): return toks[pos[0]] if pos[0] < len(toks) else (None, None)
    def nxt():
        t = peek(); pos[0] += 1; return t
    def expect(k):
        t = nxt()
        if t[0] != k: raise ValueError(f"attendu {k}, lu {t}")
    def arg():
        g = primary()
        while peek()[0] == "op":
            op = nxt()[1]; d = primary(); g = C(op, [g, d])
        return g
    def primary():
        k, v = nxt()
        if k == "int": return v
        if k == "str": return S(v)
        if k == "var": return A(v)
        if k == "op" and v == "-" and peek()[0] == "int": return -nxt()[1]
        if k == "[":
            out = []
            if peek()[0] == "]": nxt(); return out
            while True:
                out.append(arg())
                t = nxt()
                if t[0] == "]": return out
                if t[0] == "|":
                    raise ValueError("liste partielle")
                if t[0] != ",": raise ValueError(f"liste : lu {t}")
        if k == "(":
            g = arg(); expect(")"); return g
        if k == "atom":
            if peek()[0] == "(":
                nxt(); args = []
                if peek()[0] == ")": nxt(); return C(v, args)
                while True:
                    args.append(arg())
                    t = nxt()
                    if t[0] == ")": return C(v, args)
                    if t[0] != ",": raise ValueError(f"arguments : lu {t}")
            return A(v)
        raise ValueError(f"jeton inattendu {k} {v!r}")
    t = arg()
    if pos[0] != len(toks): raise ValueError("jetons en trop")
    return t
