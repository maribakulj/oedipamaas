"""Lecture textuelle de requetes_index.pl (aucun chargement Prolog) : atomes nom(V, Cles) des conditions suffisante (S) et nécessaire (N).

Origine : l'analyseur de termes et les fonctions requis/tous/formule sont COPIÉS de
/tmp/cb/etudes_1712/campagne_b_1712/sources/outils/extraire_nom_cles.py (SHA-256 31260fce1241aeb233bc059520a4635cf2ed991db39399a826f2b5f77e9cf7de,
chaîne de la campagne B du 17/12, rejouée le 19/12 par priorites_reelles/outils/extraire_nom_cles.py, copie conforme). Seul ajout :
la lecture du 6e argument (statut) et la détection d'une propriété dans une formule (`a_propriete`).
Un atome nom(V, Cles) est « requis » dans une formule si, en descendant et(...) par toutes les branches et ou(...) par l'intersection des branches,
il figure dans toute lecture de la formule (même définition que le script du 17/12).
"""
import re

TOK = re.compile(r"""\s*(?:(?P<q>'(?:[^'\\]|\\.)*')|(?P<s>"(?:[^"\\]|\\.)*")|(?P<n>-?\d+(?:\.\d+)?)|(?P<a>[^\W\d_A-Z]\w*)|(?P<v>[A-Z_]\w*)|(?P<y>[~+\-*/\\^<>=:.?@#&$]+)|(?P<p>[()\[\],]))""")


def tokens(s, pos):
    m = TOK.match(s, pos)
    if not m:
        raise ValueError(f"jeton illisible à {pos}: {s[pos:pos+30]!r}")
    return m


class P:
    def __init__(self, s, pos=0):
        self.s, self.pos = s, pos

    def peek(self):
        return TOK.match(self.s, self.pos)

    def next(self):
        m = tokens(self.s, self.pos)
        self.pos = m.end()
        return m

    def term(self):
        m = self.next()
        if m.group('q') is not None:
            name = m.group('q')[1:-1].replace("\\'", "'")
        elif m.group('s') is not None:
            return ('str', m.group('s'))
        elif m.group('n') is not None:
            return ('num', m.group('n'))
        elif m.group('a') is not None:
            name = m.group('a')
        elif m.group('y') is not None:
            name = m.group('y')
        elif m.group('v') is not None:
            return ('var', m.group('v'))
        elif m.group('p') == '[':
            items = []
            n = self.peek()
            if n and n.group('p') == ']':
                self.next()
                return ('list', items)
            while True:
                items.append(self.term())
                n = self.next()
                if n.group('p') == ']':
                    return ('list', items)
                if n.group('p') != ',':
                    raise ValueError('liste mal formée')
        else:
            raise ValueError('terme inattendu')
        if self.s[self.pos:self.pos + 1] == '(':
            self.next()
            args = []
            while True:
                args.append(self.term())
                n2 = self.next()
                if n2.group('p') == ')':
                    return ('cmp', name, args)
                if n2.group('p') != ',':
                    raise ValueError('arguments mal formés')
        return ('atom', name)


def requis(t):
    """ensemble des atomes nom (tuple(Cles)) requis par la formule t"""
    if t[0] != 'cmp':
        return set()
    f, args = t[1], t[2]
    if f == 'nom' and len(args) == 2 and args[1][0] == 'list':
        return {tuple(a[1] for a in args[1][1] if a[0] == 'atom')}
    if f == 'et' and args and args[0][0] == 'list':
        r = set()
        for x in args[0][1]:
            r |= requis(x)
        return r
    if f == 'ou' and args and args[0][0] == 'list':
        rs = [requis(x) for x in args[0][1]]
        return set.intersection(*rs) if rs else set()
    return set()


def tous(t):
    if t[0] == 'list':
        r = set()
        for x in t[1]:
            r |= tous(x)
        return r
    if t[0] != 'cmp':
        return set()
    if t[1] == 'nom' and len(t[2]) == 2 and t[2][1][0] == 'list':
        return {tuple(a[1] for a in t[2][1][1] if a[0] == 'atom')}
    r = set()
    for a in t[2]:
        r |= tous(a)
    return r


def formule(arg):
    if arg[0] == 'cmp' and arg[1] == 'requete' and len(arg[2]) == 2:
        return arg[2][1]
    return None


def a_propriete(t, valeur):
    """vrai si la formule contient propriete(_, valeur)"""
    if t[0] == 'list':
        return any(a_propriete(x, valeur) for x in t[1])
    if t[0] != 'cmp':
        return False
    if t[1] == 'propriete' and len(t[2]) == 2 and t[2][1] == ('atom', valeur):
        return True
    return any(a_propriete(a, valeur) for a in t[2])


def lire(chemin):
    """Rend (lignes, erreurs). lignes : liste de dict(notation, langue, type, statut, atomes, proprietes)
    atomes : liste de (condition 'S'|'N', tuple_de_cles, requis bool)"""
    lignes, erreurs = [], 0
    with open(chemin, encoding='utf-8') as f:
        for l in f:
            if not l.startswith('requete_compilee('):
                continue
            try:
                p = P(l, len('requete_compilee'))
                p.next()
                args = []
                for i in range(6):
                    args.append(p.term())
                    if i < 5:
                        p.next()
            except Exception:
                erreurs += 1
                continue
            at, mage = [], False
            for cond, a in (('S', args[3]), ('N', args[4])):
                fo = formule(a)
                if fo is None:
                    continue
                req = requis(fo)
                for atome in sorted(tous(fo)):
                    at.append((cond, atome, atome in req))
                if a_propriete(fo, 'mage'):
                    mage = True
            lignes.append({'notation': args[0][1], 'langue': args[1][1], 'type': args[2][1], 'statut': args[5][1],
                           'atomes': at, 'mage': mage})
    return lignes, erreurs
