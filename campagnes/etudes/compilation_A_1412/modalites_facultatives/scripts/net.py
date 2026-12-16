"""Reconstitution du texte lu (« Net ») d'une partie de libellé, comme libelles_iconclass:pretraiter/3, et mots d'atomes.
Reproduction Python des seules règles utiles à l'étude (parenthèses classées comme dans libelles_iconclass.pl, l. 78-100) ;
ce n'est PAS le code du moteur : l'étude mesure des bornes, pas la compilation."""
import re, unicodedata
import occ
def classer_paren(C, mot_avant):
    """même ordre de règles que libelles_iconclass:classer/3 ; renvoie le nom de la classe"""
    if C == "..." or re.match(r"^(with|avec) [A-Z][A-Z :]+$", C): return "gabarit"
    if C in ("story of", "scenes from", "histoire de", "histoire d'", "scènes de"): return "recit"
    if re.fullmatch(r"\d+", C): return "numero"
    if re.match(r"^Ripa\b", C): return "renvoi_ripa"
    if (re.search(r"[0-9]+[:,.][0-9]", C) or re.match(r"^(Ovid|Ovide|Homer|Homère|Virgil|Virgile|Dante|Ariosto|Tasso|Boccaccio|Petrarch)\b", C)
            or re.match(r"^[A-Z]{3,}, ", C)): return "renvoi"
    if re.match(r"^[A-Z][A-Z .&'-]+$", C) and not re.match(r"^[A-Z]$", C): return "nom"
    if re.match(r"^(not |except |without |excluding |non |sauf |sans |hors |pas )", C): return "exclusion"
    if C in ("other", "others", "autre", "autres"): return "residuel"
    if re.match(r"^(i\.e\.|c\.-à-d\.|c'est-à-dire|namely)\s*", C): return "definition"
    if re.match(r"^(e\.g\.|p\. ?ex\.|such as|for example|par exemple)", C): return "exemple"
    if re.match(r"^(or |alternatively|ou |ou bien |and/or)", C): return "alternative"
    if re.match(r"^(in general|en général|opposing concepts|concepts opposés|including |y compris|incl\.)", C): return "qualificatif"
    if re.match(r"^[A-Z][a-zà-ÿ'-]+( [A-Z][a-zà-ÿ'-]+)*$", C) and mot_avant and re.match(r"^[A-Z]", mot_avant): return "variante"
    if re.match(r"^[a-zà-ÿ]+$", C) and mot_avant and re.match(r"^[A-Z]", mot_avant): return "type"
    return "facultatif"
def parentheses_niveau0(t):
    """[(ouvrante, fermante, contenu)] des parenthèses de premier niveau"""
    P = occ.prof(t); out = []; i = 0
    while i < len(t):
        if t[i] == "(" and P[i] == 0:
            j = i
            while j < len(t) and not (t[j] == ")" and P[j + 1] == 0): j += 1
            out.append((i, min(j, len(t) - 1), t[i + 1:j])); i = j + 1
        else: i += 1
    return out
def net(partie):
    """-> (net, parens) ; net a la longueur de `partie` : le contenu des parenthèses est remplacé par des blancs, sauf les
    définitions « (i.e. …) » dont le texte est conservé ; parens = [(o, f, contenu, classe)]"""
    chars = list(partie); parens = []
    for (o, f, c) in parentheses_niveau0(partie):
        av = re.findall(r"[^\s,;:]+", partie[:o]); mot_av = av[-1] if av else ""
        cl = classer_paren(re.sub(r"\s+", " ", c.strip()), mot_av)
        parens.append((o, f, c, cl))
        if cl == "definition":
            chars[o] = " "; chars[f] = " "
        else:
            for k in range(o, f + 1): chars[k] = " "
    return "".join(chars), parens
def fold(w):
    w = unicodedata.normalize("NFD", w.lower()); w = "".join(c for c in w if unicodedata.category(c) != "Mn")
    return w
def racine(w):
    """racine grossière (comparaison de lemmes à des formes de surface) : minuscule, sans accent, sans pluriel ni -ed/-ing/-é/-ant"""
    w = fold(w).replace("’", "'")
    for suf in ("ies", "es", "s", "x"):
        if len(w) > 4 and w.endswith(suf): w = w[:-len(suf)] + ("y" if suf == "ies" else ""); break
    for suf in ("ing", "ed", "ée", "é", "ant", "ent", "er", "e", "d"):
        if len(w) > 5 and w.endswith(suf): w = w[:-len(suf)]; break
    return w
def jetons(s):
    return [(m.start(), m.end(), m.group()) for m in re.finditer(r"[^\W_]+(?:-[^\W_]+)*", s)]
def mots_atome(a):
    """mots (racines) d'un atome type/nom/genre/evenement/propriete : liste d'ensembles (alternatives) ; None si sans mot"""
    import lib
    if not isinstance(a, lib.T): return None
    f = a.f
    if f in ("type", "genre", "evenement", "propriete"):
        x = a.a[-1] if f != "genre" else a.a[0]
        if isinstance(x, str): return [frozenset(racine(m[2]) for m in jetons(x.replace("_", " ")))]
    if f == "nom":
        ks = a.a[1]
        if isinstance(ks, list): return [frozenset(racine(m[2]) for m in jetons(str(k))) for k in ks if isinstance(k, str)]
    return None
