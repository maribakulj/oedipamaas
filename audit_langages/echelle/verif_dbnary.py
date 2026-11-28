# verif_dbnary.py -- comptage et extraction INDÉPENDANTS pour DBnary (Python stdlib seulement).
#
# Mini-analyseur Turtle écrit pour ces dumps (pas d'usage de SWI-Prolog) : il lit les .bz2
# en flux (module bz2), analyse chaque énoncé, compte les triplets, applique les mêmes
# règles d'extraction que dbnary_def.pl (réécrites ici d'après la description) et écrit les
# enregistrements au même format canonique. À lancer avec `python3 -I`.
#
#   python3 -I verif_dbnary.py DOSSIER_BZ2 SORTIE.tsv RESUME.txt
#
# Les erreurs d'encodage (UTF-8 invalide) et de syntaxe sont comptées et rapportées.
import bz2, re, sys, time

RDF = "http://www.w3.org/1999/02/22-rdf-syntax-ns#"
T_TYPE = RDF + "type"; T_VALUE = RDF + "value"
ONTO = "http://www.w3.org/ns/lemon/ontolex#"
DBN = "http://kaiko.getalp.org/dbnary#"
FRA = "http://kaiko.getalp.org/dbnary/fra/"
LEXV = "http://lexvo.org/id/iso639-3/"
DCT = "http://purl.org/dc/terms/"
LIME = "http://www.w3.org/ns/lemon/lime#"
LEXINFO = "http://www.lexinfo.net/ontology/2.0/lexinfo#"
SKOS = "http://www.w3.org/2004/02/skos/core#"

PREDS_ENTREE = ["http://www.w3.org/2000/01/rdf-schema#label", LEXINFO + "partOfSpeech",
                DBN + "partOfSpeech", LIME + "language", DCT + "language", ONTO + "sense"]
PREDS_TRAD = [DBN + "targetLanguage", DBN + "writtenForm", DBN + "isTranslationOf",
              DBN + "gloss", DBN + "usage"]
PREDS_VERSION = [DBN + "wiktionaryDumpVersion", DCT + "created", DCT + "modified",
                 DCT + "title", DCT + "language"]

TOKEN = re.compile(r'''
   (?P<ws>[ \t\r\n]+|\#[^\n]*)
 | (?P<iri><[^<>\s]*>)
 | (?P<strl>"""(?:[^"\\]|\\.|"(?!""))*""")
 | (?P<str>"(?:[^"\\\n\r]|\\.)*")
 | (?P<dir>@(?:prefix|base)\b)
 | (?P<lang>@[A-Za-z]+(?:-[A-Za-z0-9]+)*)
 | (?P<dt>\^\^)
 | (?P<bn>_:[A-Za-z0-9_][\w\-]*)
 | (?P<pn>(?:[A-Za-z][\w\-]*(?:\.[\w\-]+)*)?:(?:[^\s;,\[\]()<>"'\#\\.]|\\.|%[0-9A-Fa-f]{2}|\.(?=[^\s;,\[\]()<>"'\#]))*)
 | (?P<num>[+-]?(?:[0-9]+\.[0-9]+|\.[0-9]+|[0-9]+)(?:[eE][+-]?[0-9]+)?)
 | (?P<punct>[;,\[\]().])
 | (?P<kw>a(?=[\s\[<"])|true|false)
''', re.X | re.S)

UESC = re.compile(r'\\(?:u([0-9A-Fa-f]{4})|U([0-9A-Fa-f]{8})|(.))', re.S)
ECHAR = {'t': '\t', 'n': '\n', 'r': '\r', 'b': '\b', 'f': '\f', '"': '"', "'": "'", '\\': '\\'}


class Incomplet(Exception): pass
class Syntaxe(Exception): pass


def unesc_str(s):
    if '\\' not in s: return s
    def r(m):
        if m.group(1): return chr(int(m.group(1), 16))
        if m.group(2): return chr(int(m.group(2), 16))
        c = m.group(3)
        if c in ECHAR: return ECHAR[c]
        raise Syntaxe("échappement de chaîne inconnu \\" + c)
    return UESC.sub(r, s)


def unesc_iri(s):
    if '\\' not in s: return s
    def r(m):
        if m.group(1): return chr(int(m.group(1), 16))
        if m.group(2): return chr(int(m.group(2), 16))
        raise Syntaxe("échappement d'IRI inconnu")
    return UESC.sub(r, s)


def unesc_local(s):
    return re.sub(r'\\(.)', r'\1', s) if '\\' in s else s


def tokens(text):
    pos, n = 0, len(text)
    while pos < n:
        m = TOKEN.match(text, pos)
        if not m: raise Syntaxe("jeton illisible : %r" % text[pos:pos + 40])
        pos = m.end()
        k = m.lastgroup
        if k != 'ws': yield k, m.group(k)


class Analyseur:
    def __init__(self):
        self.prefix = {}
        self.base = FRA
        self.nb = 0

    def pn(self, t):
        pre, _, loc = t.partition(':')
        if pre not in self.prefix: raise Syntaxe("préfixe inconnu " + pre)
        return self.prefix[pre] + unesc_local(loc)

    def parse(self, text):
        """Analyse un énoncé complet ; renvoie la liste de triplets ([] pour @prefix)."""
        toks = list(tokens(text))
        if not toks: return []
        self.t = toks; self.i = 0; self.out = []
        if toks[0][0] == 'dir':
            kind = toks[0][1]
            if toks[-1] != ('punct', '.'): raise Incomplet()
            if kind == '@prefix':
                p = toks[1][1]; iri = toks[2][1]
                self.prefix[p[:-1]] = unesc_iri(iri[1:-1])
            else:
                self.base = unesc_iri(toks[1][1][1:-1])
            return []
        s = self.sujet()
        self.liste_po(s)
        self.attend('punct', '.')
        if self.i != len(self.t): raise Syntaxe("jetons après le point final")
        return self.out

    def peek(self):
        if self.i >= len(self.t): raise Incomplet()
        return self.t[self.i]

    def next(self):
        x = self.peek(); self.i += 1; return x

    def attend(self, k, v):
        x = self.next()
        if x != (k, v): raise Syntaxe("attendu %s, trouvé %r" % (v, x))

    def bnode(self):
        self.nb += 1
        return ('b', self.nb)

    def sujet(self):
        k, v = self.peek()
        if k == 'punct' and v == '[':
            self.i += 1
            b = self.bnode()
            if self.peek() == ('punct', ']'): self.i += 1
            else:
                self.liste_po(b); self.attend('punct', ']')
            return b
        return self.terme_simple()

    def terme_simple(self):
        k, v = self.next()
        if k == 'iri': return ('i', unesc_iri(v[1:-1]) if re.match(r'^[A-Za-z][A-Za-z0-9+.-]*:', v[1:-1]) else self.base + unesc_iri(v[1:-1]))
        if k == 'pn': return ('i', self.pn(v))
        if k == 'bn': return ('b', 'L' + v)
        raise Syntaxe("terme inattendu %r" % ((k, v),))

    def liste_po(self, s):
        while True:
            k, v = self.next()
            if k == 'kw' and v == 'a': p = ('i', T_TYPE)
            elif k == 'iri':
                self.i -= 1; p = self.terme_simple()
            elif k == 'pn':
                self.i -= 1; p = self.terme_simple()
            else: raise Syntaxe("prédicat inattendu %r" % ((k, v),))
            while True:
                o = self.objet()
                self.out.append((s, p, o))
                if self.peek() == ('punct', ','): self.i += 1; continue
                break
            if self.peek() == ('punct', ';'):
                while self.peek() == ('punct', ';'): self.i += 1
                if self.peek() in (('punct', '.'), ('punct', ']')): return
                continue
            return

    def objet(self):
        k, v = self.peek()
        if k == 'punct' and v == '[':
            return self.sujet()
        if k == 'punct' and v == '(':
            raise Syntaxe("collection non gérée")
        if k in ('str', 'strl'):
            self.i += 1
            txt = unesc_str(v[1:-1] if k == 'str' else v[3:-3])
            if self.i < len(self.t) and self.t[self.i][0] == 'lang':
                lg = self.t[self.i][1][1:]; self.i += 1
                return ('l', txt, lg, None)
            if self.i < len(self.t) and self.t[self.i][0] == 'dt':
                self.i += 1
                dt = self.terme_simple()
                return ('l', txt, None, dt[1])
            return ('l', txt, None, None)
        if k == 'num':
            self.i += 1
            dt = "http://www.w3.org/2001/XMLSchema#" + ("double" if re.search('[eE]', v) else "decimal" if '.' in v else "integer")
            return ('l', v, None, dt)
        if k == 'kw' and v in ('true', 'false'):
            self.i += 1
            return ('l', v, None, "http://www.w3.org/2001/XMLSchema#boolean")
        return self.terme_simple()


def esc(s):
    return s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t')


def forme(t):
    if t[0] == 'i': return '<' + t[1] + '>'
    if t[0] == 'b': return '_:' + str(t[1])
    _, txt, lg, dt = t
    if lg: return '"%s"@%s' % (esc(txt), lg)
    if dt: return '"%s"^^<%s>' % (esc(txt), dt)
    return '"%s"' % esc(txt)


def iri(x): return ('i', x)


def main():
    dossier, sortie, resume = sys.argv[1:4]
    fichiers = ['fr_dbnary_ontolex.ttl.bz2', 'fr_dbnary_lime.ttl.bz2',
                'fr_dbnary_enhancement.ttl.bz2', 'fr_dbnary_statistics.ttl.bz2']
    out = open(sortie, 'w', encoding='utf-8')
    trad_en = set()
    cpt = {'triplets': 0, 'erreurs_syntaxe': 0, 'erreurs_utf8': 0, 'entrees_anonymes': 0, 'sens_anonymes': 0}
    kinds = {}
    exemples = []
    t0 = time.time()

    def emet(kind, s, p, o):
        out.write("%s\t%s\t%s\t%s\n" % (kind, forme(s), forme(iri(p)) if isinstance(p, str) else forme(p), forme(o)))
        kinds[kind] = kinds.get(kind, 0) + 1

    for f in fichiers:
        an = Analyseur()
        tf = time.time(); n0 = cpt['triplets']
        buf = []
        with bz2.open(dossier + '/' + f, 'rb') as fh:
            for num, brut in enumerate(fh, 1):
                try:
                    ligne = brut.decode('utf-8')
                except UnicodeDecodeError:
                    cpt['erreurs_utf8'] += 1
                    if len(exemples) < 10: exemples.append("%s:%d UTF-8 invalide" % (f, num))
                    ligne = brut.decode('utf-8', 'replace')
                buf.append(ligne)
                if not ligne.rstrip().endswith('.'): continue
                texte = ''.join(buf)
                try:
                    ts = an.parse(texte)
                except Incomplet:
                    if len(buf) < 20000: continue
                    ts = []; cpt['erreurs_syntaxe'] += 1
                    exemples.append("%s:%d énoncé trop long/incomplet" % (f, num))
                except Syntaxe as e:
                    ts = []; cpt['erreurs_syntaxe'] += 1
                    if len(exemples) < 10: exemples.append("%s:%d %s" % (f, num, e))
                buf = []
                if not ts: continue
                cpt['triplets'] += len(ts)
                sujets = []
                for s, _, _ in ts:
                    if s[0] == 'i' and s not in sujets: sujets.append(s)
                for s, p, o in ts:
                    if s[0] == 'b' and p == iri(T_TYPE):
                        if o == iri(ONTO + 'LexicalEntry'): cpt['entrees_anonymes'] += 1
                        if o == iri(ONTO + 'LexicalSense'): cpt['sens_anonymes'] += 1
                for s in sujets:
                    types = [o for (s2, p, o) in ts if s2 == s and p == iri(T_TYPE)]
                    props = lambda P: [(p, o) for (s2, p, o) in ts if s2 == s and p[1] == P]
                    if f == 'fr_dbnary_ontolex.ttl.bz2':
                        if iri(ONTO + 'LexicalEntry') in types:
                            emet('entree', s, T_TYPE, iri(ONTO + 'LexicalEntry'))
                            for P in PREDS_ENTREE:
                                for p, o in props(P): emet('entree', s, p, o)
                        if iri(ONTO + 'LexicalSense') in types:
                            emet('sens', s, T_TYPE, iri(ONTO + 'LexicalSense'))
                            for p, o in props(DBN + 'senseNumber'): emet('sens', s, p, o)
                            for p, b in props(SKOS + 'definition'):
                                if b[0] == 'b':
                                    for (s2, p2, o2) in ts:
                                        if s2 == b and p2 == iri(T_VALUE): emet('sens', s, p, o2)
                                elif b[0] == 'l': emet('sens', s, p, b)
                        if iri(DBN + 'Translation') in types and any(p == iri(DBN + 'targetLanguage') and o == iri(LEXV + 'eng') for p, o in props(DBN + 'targetLanguage')):
                            emet('trad_en', s, T_TYPE, iri(DBN + 'Translation'))
                            for P in PREDS_TRAD:
                                for p, o in props(P): emet('trad_en', s, p, o)
                            trad_en.add(s)
                    elif f == 'fr_dbnary_lime.ttl.bz2':
                        if iri(LIME + 'Lexicon') in types:
                            for P in PREDS_VERSION:
                                for p, o in props(P): emet('version', s, p, o)
                    elif f == 'fr_dbnary_enhancement.ttl.bz2':
                        if s in trad_en:
                            for p, o in props(DBN + 'isTranslationOf'): emet('trad_en_sens', s, p, o)
            if buf and ''.join(buf).strip():
                cpt['erreurs_syntaxe'] += 1
                exemples.append("%s: fin de fichier au milieu d'un énoncé" % f)
        print("fichier %s triplets=%d reel=%.1fs" % (f, cpt['triplets'] - n0, time.time() - tf), flush=True)
    out.close()
    with open(resume, 'w', encoding='utf-8') as r:
        r.write("triplets_lus=%d\n" % cpt['triplets'])
        r.write("enregistrements_retenus=%d\n" % sum(kinds.values()))
        for k in sorted(kinds): r.write("retenus_kind(%s)=%d\n" % (k, kinds[k]))
        r.write("entrees_anonymes=%d\nsens_anonymes=%d\n" % (cpt['entrees_anonymes'], cpt['sens_anonymes']))
        r.write("traductions_en_vues=%d\n" % len(trad_en))
        r.write("erreurs_syntaxe=%d\nerreurs_utf8=%d\n" % (cpt['erreurs_syntaxe'], cpt['erreurs_utf8']))
        for e in exemples: r.write("exemple: %s\n" % e)
        r.write("reel_s=%.1f\n" % (time.time() - t0))


if __name__ == '__main__':
    main()
