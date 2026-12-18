#!/usr/bin/env python3
"""Lecture des traces R3 (lecture seule) : termes de preuve, graphes, index des requêtes, étalon.

Rôle : formal-architect (typologie R3). Aucune écriture hors du dossier de brouillon.
"""
import json, re, os, functools, collections

R = '/home/user/donnees/etudes/chantier_recits'
M = R + '/R3_mesures'
IDX = '/home/user/donnees/base_mesure_r3/requetes_index.pl'
OUT = '/home/user/scratch/formal-architect_recits_typologie'

# ---------------------------------------------------------------- termes Prolog
class T:
    __slots__ = ('f', 'a')
    def __init__(self, f, a): self.f, self.a = f, a
    def __repr__(self):
        if not self.a: return str(self.f)
        return '%s(%s)' % (self.f, ','.join(map(srepr, self.a)))

def srepr(x):
    if isinstance(x, list): return '[' + ','.join(map(srepr, x)) + ']'
    return repr(x) if isinstance(x, T) else (str(x))

_tok = re.compile(r"\s*(?:(?P<q>'(?:[^'\\]|\\.|'')*')|(?P<s>\"(?:[^\"\\]|\\.)*\")|(?P<n>-?\d+(?:\.\d+)?)|(?P<a>[^\W\d][\w]*)|(?P<p>[()\[\],|])|(?P<o>[-+*/\\^<>=~:.?@#&$]+))")

def parse(s):
    toks = []
    i = 0
    while i < len(s):
        m = _tok.match(s, i)
        if not m:
            if s[i].isspace(): i += 1; continue
            raise ValueError('jeton %r à %d dans %s' % (s[i], i, s[max(0,i-40):i+40]))
        i = m.end()
        k = m.lastgroup; v = m.group(k)
        if k == 'q': v = v[1:-1].replace("''", "'").replace("\\'", "'"); k = 'a'
        elif k == 's': v = v[1:-1]; k = 'a'
        elif k == 'n': v = float(v) if '.' in v else int(v)
        toks.append((k, v))
    pos = [0]
    def peek(): return toks[pos[0]] if pos[0] < len(toks) else (None, None)
    def nxt():
        t = toks[pos[0]]; pos[0] += 1; return t
    def term():
        k, v = nxt()
        if k == 'p' and v == '[':
            items = []
            if peek() == ('p', ']'): nxt(); return items
            while True:
                items.append(expr())
                k2, v2 = nxt()
                if v2 == ']': return items
                if v2 == '|': items.append(expr()); nxt(); return items
        if k == 'p' and v == '(':
            e = expr(); nxt(); return e
        if k in ('a', 'o'):
            if peek() == ('p', '('):
                nxt(); args = []
                while True:
                    args.append(expr())
                    k2, v2 = nxt()
                    if v2 == ')': break
                return T(v, args)
            return T(v, [])
        if k == 'n': return v
        raise ValueError('inattendu %r %r' % (k, v))
    def expr():
        left = term()
        # opérateurs binaires simples (-, |, :, etc.)
        while True:
            k, v = peek()
            if k == 'o' or (k == 'p' and v == '|' and False):
                nxt(); right = term(); left = T(v, [left, right])
            else:
                return left
    return expr()

def atom(x):
    return x.f if isinstance(x, T) and not x.a else x

# ---------------------------------------------------------------- preuves
def justifs(terme_str):
    """Liste des justifications j(Pos, Atome, Appui) d'un terme preuve/6."""
    t = parse(terme_str)
    # preuve(Code, Meta, figuration, Liens, Js, Hyps)
    js = t.a[4]; hy = t.a[5]
    out = []
    for j in js:
        pos, at, ap = j.a
        kind = None; kargs = []; aid = None
        if isinstance(ap, T) and ap.f == 'appui':
            aid = atom(ap.a[0])
            k = ap.a[-1]
            kind = k.f if isinstance(k, T) else k
            kargs = k.a if isinstance(k, T) else []
        out.append({'atome': at.f, 'args': at.a, 'appui': ap.f if isinstance(ap, T) else ap,
                    'assertion': aid, 'appui_args': [atom(x) for x in ap.a[:-1]] if isinstance(ap, T) else [],
                    'genre_appui': kind, 'genre_args': kargs})
    hyps = [(h.a[0].f if isinstance(h.a[0], T) else h.a[0], h.a[1]) for h in hy]
    return out, hyps, t

# ---------------------------------------------------------------- données
def jl(p):
    with open(p) as f:
        for l in f:
            if l.strip(): yield json.loads(l)

def brut(passage, mode, conf):
    return {d['document'].split('::')[0]: d for d in jl('%s/%s/brut/%s/%s.jsonl' % (M, passage, mode, conf))}

def graphes(passage, mode, conf):
    out = {}
    for d in jl('%s/%s/graphes/%s/%s.jsonl' % (M, passage, mode, conf)):
        out[d['id'].split('::')[0]] = d
    return out

def entrees(passage, conf):
    return {d['id'].split('::')[0]: d for d in jl('%s/%s/entrees/%s.jsonl' % (M, passage, conf))}

class Graphe:
    """Vue indexée d'un graphe lu (liste de faits {f, a})."""
    def __init__(self, g):
        self.raw = g
        self.texte = ''
        self.q = collections.defaultdict(dict)  # id -> qualifs
        self.entite = {}; self.evenement = {}; self.nom = {}; self.passage = {}
        self.role = []; self.relation = []; self.propriete = []; self.autres = []
        for x in g.get('graphe') or []:
            f, a = x['f'], x['a']
            if f == 'texte': self.texte = a[0]
            elif f in ('modalite', 'polarite', 'portee', 'enonciateur'): self.q[a[0]][f] = a[1]
            elif f == 'entite': self.entite[a[0]] = (a[1], a[2])
            elif f == 'evenement': self.evenement[a[0]] = (a[1], a[2])
            elif f == 'nom': self.nom[a[0]] = (a[1], a[2], a[3])
            elif f == 'passage': self.passage[a[0]] = (a[1], a[2])
            elif f == 'role': self.role.append(tuple(a))
            elif f == 'relation': self.relation.append(tuple(a))
            elif f == 'propriete': self.propriete.append(tuple(a))
            else: self.autres.append((f, a))
    def mot(self, pid):
        if pid in self.passage:
            a, b = self.passage[pid]; return self.texte[a:b]
        return None
    def lemme(self, i):
        if i in self.entite: return self.entite[i][0]
        if i in self.evenement: return self.evenement[i][0]
        if i in self.nom: return self.nom[i][1]
        return None
    def surface(self, i):
        for d in (self.entite, self.evenement):
            if i in d: return self.mot(d[i][1])
        if i in self.nom: return self.nom[i][1]
        return None
    def qual(self, i):
        q = self.q.get(i, {})
        return (q.get('modalite'), q.get('portee'), q.get('polarite'), q.get('enonciateur'))

# ---------------------------------------------------------------- index des requêtes
@functools.lru_cache(maxsize=1)
def _idx_lignes():
    d = collections.defaultdict(list)
    with open(IDX, encoding='utf-8') as f:
        for l in f:
            if l.startswith('requete_compilee('):
                m = re.match(r"requete_compilee\('((?:[^'\\]|\\.|'')*)', (\w+), ", l)
                if m: d[m.group(1).replace("''", "'")].append(l.rstrip().rstrip('.'))
    return d

def requete(notation, langue):
    for l in _idx_lignes().get(notation, []):
        t = parse(l)
        if atom(t.a[1]) == langue:
            return {'type': atom(t.a[2]), 'suff': t.a[3], 'nec': t.a[4], 'statut': atom(t.a[5]),
                    'raisons': [srepr(x) for x in t.a[6]], 'famille': srepr(t.a[7]), 'brut': l}
    return None

# ---------------------------------------------------------------- étalon, libellés
@functools.lru_cache(maxsize=1)
def etalon():
    return {d['cas']: d for d in jl(R + '/R3_etalon/etalon_gele.jsonl')}

@functools.lru_cache(maxsize=1)
def libelles():
    """Libellés EN (copie locale lue par l'étalon : ic.py)."""
    import glob
    B = '/home/user/donnees/ressources/iconclass/'
    out = {}
    for lang in ('en', 'fr'):
        d = {}
        for f in glob.glob(B + 'txt/%s/txt_%s_*.txt' % (lang, lang)):
            for l in open(f, encoding='utf8'):
                l = l.rstrip('\n')
                if '|' in l:
                    k, v = l.split('|', 1); d[k] = v
        out[lang] = d
    return out

def lib(code, lang='en'):
    return libelles()[lang].get(code, '??')

def cas_de(ligne):
    return ligne.rsplit('.', 1)[0]

def lang_de(ligne):
    return ligne.rsplit('.', 1)[1]
