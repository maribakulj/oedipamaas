#!/usr/bin/env python3
"""Listes de clés `nom([...])` des définitions d'une base (definitions_index.pl), par (notation, langue) : format JSON {notation|langue: [[clés]…]}.
Usage : python3 -I listes_noms.py DEFINITIONS_INDEX.pl SORTIE.json"""
import sys, re, json
RE_DEF = re.compile(r"^definition\('((?:[^'\\]|\\.|'')*)', (fr|en), def\((\w+),")
RE_NOM = re.compile(r"nom\(\[((?:[^\]]|\](?!\)))*)\]\)")
RE_ATOM = re.compile(r"'((?:[^'\\]|\\.|'')*)'|([^,'\s][^,]*)")
def atomes(s): return [(m.group(1) if m.group(1) is not None else m.group(2)).replace("\\'", "'").replace("''", "'") for m in RE_ATOM.finditer(s)]
def lire(p):
    out = {}
    for l in open(p, encoding='utf-8'):
        m = RE_DEF.match(l)
        if not m: continue
        n = m.group(1).replace("\\'", "'").replace("''", "'")
        out[f"{n}|{m.group(2)}"] = {'type': m.group(3), 'listes': [atomes(x) for x in RE_NOM.findall(l)]}
    return out
if __name__ == '__main__':
    json.dump(lire(sys.argv[1]), open(sys.argv[2], 'w'), ensure_ascii=False)
