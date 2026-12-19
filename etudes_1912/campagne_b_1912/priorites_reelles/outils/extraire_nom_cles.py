#!/usr/bin/env python3
"""Extrait de requetes_index.pl (base locale) les atomes nom(Var,[Cle,...]) des requêtes Iconclass compilées.

Usage : python3 -I extraire_nom_cles.py REQUETES_INDEX.pl SORTIE.tsv

requete_compilee(Notation, Langue, Type, Suffisante, Necessaire, Statut, Raisons, Famille) (oedipamaas/socle/codage.pl, l. 4 ;
requetes_iconclass.pl, en-tête) : Suffisante = condition suffisante (requete(N, Formule) | aucune), Necessaire = condition nécessaire.
Lecture textuelle d'un analyseur de termes minimal (aucune exécution, aucun chargement Prolog). Seuls les 5 premiers arguments sont lus.

Un atome nom(V, Cles) est « requis » dans une formule si, en descendant et(...) par toutes les branches et ou(...) par l'intersection
des branches, il figure dans toute lecture de la formule. Une clé d'une liste Cles est une variante de nom du même individu : l'atome est
satisfait par l'une d'elles (liste_complete). non(...) n'est jamais requis. Sortie : une ligne par (notation, langue, condition, atome, clé).
"""
import re, sys

TOK = re.compile(r"""\s*(?:(?P<q>'(?:[^'\\]|\\.)*')|(?P<s>"(?:[^"\\]|\\.)*")|(?P<n>-?\d+(?:\.\d+)?)|(?P<a>[^\W\d_A-Z]\w*)|(?P<v>[A-Z_]\w*)|(?P<y>[~+\-*/\\^<>=:.?@#&$]+)|(?P<p>[()\[\],]))""")

def tokens(s, pos):
    m = TOK.match(s, pos)
    if not m: raise ValueError(f"jeton illisible à {pos}: {s[pos:pos+30]!r}")
    return m

class P:
    def __init__(self, s, pos=0): self.s, self.pos = s, pos
    def peek(self):
        m = TOK.match(self.s, self.pos); return m
    def next(self):
        m = tokens(self.s, self.pos); self.pos = m.end(); return m
    def term(self):
        m = self.next()
        if m.group('q') is not None: name = m.group('q')[1:-1].replace("\\'", "'")
        elif m.group('s') is not None: return ('str', m.group('s'))
        elif m.group('n') is not None: return ('num', m.group('n'))
        elif m.group('a') is not None: name = m.group('a')
        elif m.group('y') is not None: name = m.group('y')
        elif m.group('v') is not None: return ('var', m.group('v'))
        elif m.group('p') == '[':
            items = []
            n = self.peek()
            if n and n.group('p') == ']': self.next(); return ('list', items)
            while True:
                items.append(self.term())
                n = self.next()
                if n.group('p') == ']': return ('list', items)
                if n.group('p') != ',': raise ValueError('liste mal formée')
        else: raise ValueError('terme inattendu')
        if self.s[self.pos:self.pos + 1] == '(':
            self.next(); args = []
            while True:
                args.append(self.term())
                n2 = self.next()
                if n2.group('p') == ')': return ('cmp', name, args)
                if n2.group('p') != ',': raise ValueError('arguments mal formés')
        return ('atom', name)

def requis(t):
    """ensemble des atomes nom (V, tuple(Cles)) requis par la formule t"""
    if t[0] != 'cmp': return set()
    f, args = t[1], t[2]
    if f == 'nom' and len(args) == 2 and args[1][0] == 'list':
        return {tuple(a[1] for a in args[1][1] if a[0] == 'atom')}
    if f == 'et' and args and args[0][0] == 'list':
        r = set()
        for x in args[0][1]: r |= requis(x)
        return r
    if f == 'ou' and args and args[0][0] == 'list':
        rs = [requis(x) for x in args[0][1]]
        return set.intersection(*rs) if rs else set()
    return set()

def tous(t):
    if t[0] == 'list':
        r = set()
        for x in t[1]: r |= tous(x)
        return r
    if t[0] != 'cmp': return set()
    if t[1] == 'nom' and len(t[2]) == 2 and t[2][1][0] == 'list':
        return {tuple(a[1] for a in t[2][1][1] if a[0] == 'atom')}
    r = set()
    for a in t[2]: r |= tous(a)
    return r

def formule(arg):
    if arg[0] == 'cmp' and arg[1] == 'requete' and len(arg[2]) == 2: return arg[2][1]
    return None

def main(src, out):
    n_lignes = n_avec = n_err = 0
    with open(src, encoding='utf-8') as f, open(out, 'w', encoding='utf-8') as g:
        g.write("notation\tlangue\ttype\tcondition\trequis\tcle\tliste_complete\n")
        for l in f:
            if not l.startswith('requete_compilee('): continue
            n_lignes += 1
            try:
                p = P(l, len('requete_compilee'))
                p.next()  # (
                args = []
                for i in range(5):
                    args.append(p.term())
                    if i < 4: p.next()  # ,
            except Exception as e:
                n_err += 1; sys.stderr.write(f"erreur ligne {n_lignes}: {e}\n"); continue
            notation, langue, typ = args[0][1], args[1][1], args[2][1]
            vu = False
            for cond, a in (('S', args[3]), ('N', args[4])):
                fo = formule(a)
                if fo is None: continue
                req, tout = requis(fo), tous(fo)
                for atome in sorted(tout):
                    for c in atome:
                        g.write(f"{notation}\t{langue}\t{typ}\t{cond}\t{'oui' if atome in req else 'non'}\t{c}\t{'|'.join(atome)}\n")
                        vu = True
            n_avec += vu
    print(f"lignes lues : {n_lignes} ; avec au moins un atome nom : {n_avec} ; erreurs d'analyse : {n_err}")

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
