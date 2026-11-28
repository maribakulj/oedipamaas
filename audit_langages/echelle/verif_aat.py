# verif_aat.py -- comptage et extraction INDÉPENDANTS pour l'AAT (Python stdlib seulement).
#
# Lit les membres N-Triples de explicit.zip ligne à ligne (zipfile), sans bibliothèque RDF
# ni SWI-Prolog, applique les règles d'extraction décrites dans aat_flux.pl et écrit les
# enregistrements au format canonique. Compte aussi, indépendamment de SWI : les lignes
# vides/commentaires, les lignes non conformes à la forme N-Triples, les octets non UTF-8,
# et le nombre de triplets par membre.   À lancer avec `python3 -I`.
#
#   python3 -I verif_aat.py ARCHIVE.zip SORTIE.tsv RESUME.txt [MEMBRE ...]
import re, sys, time, zipfile

TYPE = "http://www.w3.org/1999/02/22-rdf-syntax-ns#type"
CLASSES = ["http://vocab.getty.edu/ontology#" + c for c in ("Concept", "Facet", "GuideTerm", "Hierarchy")]
IDENT = "http://purl.org/dc/elements/1.1/identifier"
LITFORM = "http://www.w3.org/2008/05/skos-xl#literalForm"
LABELS = {"http://www.w3.org/2008/05/skos-xl#prefLabel", "http://www.w3.org/2008/05/skos-xl#altLabel",
          "http://vocab.getty.edu/ontology#prefLabelGVP", "http://vocab.getty.edu/ontology#prefLabelLoC"}
BROADER = "http://vocab.getty.edu/ontology#broader"
DEFAUT = ["AATOut_1Subjects.nt", "AATOut_2Terms.nt", "AATOut_HierarchicalRels.nt"]

LIGNE = re.compile(r'^<([^>]*)> <([^>]*)> (<[^>]*>|_:\S+|"(?:[^"\\]|\\.)*"(?:@[A-Za-z0-9-]+|\^\^<[^>]*>)?) \.$')
LIT = re.compile(r'^"((?:[^"\\]|\\.)*)"(?:@([A-Za-z0-9-]+)|\^\^<([^>]*)>)?$')
UESC = re.compile(r'\\(?:u([0-9A-Fa-f]{4})|U([0-9A-Fa-f]{8})|(.))')
ECHAR = {'t': '\t', 'n': '\n', 'r': '\r', 'b': '\b', 'f': '\f', '"': '"', "'": "'", '\\': '\\'}


def unesc(s):
    if '\\' not in s: return s
    def r(m):
        if m.group(1): return chr(int(m.group(1), 16))
        if m.group(2): return chr(int(m.group(2), 16))
        return ECHAR[m.group(3)]
    return UESC.sub(r, s)


def esc(s):
    return s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t')


def lang_ok(t):
    return t in ("fr", "en") or t.startswith("fr-") or t.startswith("en-")


def main():
    archive, sortie, resume = sys.argv[1:4]
    membres = sys.argv[4:] or DEFAUT
    t0 = time.time()
    cpt = {}
    def inc(k, d=1): cpt[k] = cpt.get(k, 0) + d
    concepts = set(); classes = set(); idents = []; liens = []; lits = {}; hier = []
    exemples = []
    with zipfile.ZipFile(archive) as z:
        for m in membres:
            n0 = cpt.get('triplets', 0)
            with z.open(m) as fh:
                for num, brut in enumerate(fh, 1):
                    try:
                        l = brut.decode('utf-8')
                    except UnicodeDecodeError:
                        inc('lignes_utf8_invalide')
                        if len(exemples) < 10: exemples.append("%s:%d UTF-8 invalide" % (m, num))
                        l = brut.decode('utf-8', 'replace')
                    l = l.rstrip('\r\n')
                    if not l.strip() or l.lstrip().startswith('#'):
                        inc('lignes_vides_ou_commentaire'); continue
                    mm = LIGNE.match(l)
                    if not mm:
                        inc('lignes_non_conformes')
                        if len(exemples) < 10: exemples.append("%s:%d ligne non conforme : %s" % (m, num, l[:80]))
                        continue
                    inc('triplets')
                    s, p, o = unesc(mm.group(1)), unesc(mm.group(2)), mm.group(3)
                    if p == TYPE:
                        if o[1:-1] in CLASSES: concepts.add(s); classes.add((s, o[1:-1]))
                    elif p == IDENT:
                        lm = LIT.match(o)
                        if lm: idents.append((s, lm))
                    elif p in LABELS:
                        if o.startswith('<'): liens.append((s, p, unesc(o[1:-1])))
                    elif p == LITFORM:
                        lm = LIT.match(o)
                        if lm and lm.group(2):
                            if lang_ok(lm.group(2)):
                                lits.setdefault(s, []).append('"%s"@%s' % (esc(unesc(lm.group(1))), lm.group(2)))
                            else: inc('literalForm_autre_langue')
                        else: inc('literalForm_sans_langue')
                    elif p.startswith(BROADER):
                        hier.append((s, p, unesc(o[1:-1]) if o.startswith('<') else o))
            print("membre %s triplets=%d" % (m, cpt.get('triplets', 0) - n0), flush=True)
    kinds = {}
    with open(sortie, 'w', encoding='utf-8') as out:
        def emet(k, s, p, o):
            out.write("%s\t<%s>\t<%s>\t%s\n" % (k, s, p, o)); kinds[k] = kinds.get(k, 0) + 1
        for c, cl in classes: emet('concept', c, TYPE, '<' + cl + '>')
        for s, lm in idents:
            if s in concepts:
                t = lm.group(3)
                emet('identifiant', s, IDENT, '"%s"' % esc(unesc(lm.group(1))) if not t else '"%s"^^<%s>' % (esc(unesc(lm.group(1))), t))
        termes_lies = set()
        for c, k, t in liens:
            termes_lies.add(t)
            if c in concepts:
                for L in lits.get(t, []): emet('libelle', c, k, L)
            else: inc('liens_hors_concept')
        inc('termes_sans_lien', sum(len(v) for t, v in lits.items() if t not in termes_lies))
        for s, p, o in hier:
            if s not in concepts: inc('hier_hors_concept')
            emet('hierarchie', s, p, o if o.startswith('"') or o.startswith('_:') else '<' + o + '>')
    with open(resume, 'w', encoding='utf-8') as r:
        r.write("triplets_lus=%d\n" % cpt.get('triplets', 0))
        r.write("enregistrements_retenus=%d\n" % sum(kinds.values()))
        for k in sorted(kinds): r.write("retenus_kind(%s)=%d\n" % (k, kinds[k]))
        for k in sorted(cpt):
            if k != 'triplets': r.write("%s=%d\n" % (k, cpt[k]))
        for e in exemples: r.write("exemple: %s\n" % e)
        r.write("reel_s=%.1f\n" % (time.time() - t0))


if __name__ == '__main__':
    main()
