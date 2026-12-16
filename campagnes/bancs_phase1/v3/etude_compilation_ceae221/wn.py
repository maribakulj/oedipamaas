import pathlib, collections
D = pathlib.Path("/home/user/donnees/WordNet-3.0/dict")
def idx(pos):
    s = set()
    for l in (D / f"index.{pos}").read_text(encoding="latin-1").splitlines():
        if not l.startswith("  "): s.add(l.split(" ")[0])
    return s
NOUN, VERB, ADJ = idx("noun"), idx("verb"), idx("adj")
def exc(pos):
    m = {}
    for l in (D / f"{pos}.exc").read_text(encoding="latin-1").splitlines():
        p = l.split()
        if len(p) >= 2: m[p[0]] = p[1]
    return m
EXC = {"noun": exc("noun"), "verb": exc("verb")}
