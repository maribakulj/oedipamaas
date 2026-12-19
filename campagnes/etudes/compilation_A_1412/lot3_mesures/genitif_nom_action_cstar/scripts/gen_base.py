#!/usr/bin/env python3
# EXPERIMENTATION (Python) : genere (1) cstar_base.pl : drapeaux lexicaux par lemme (C1b, C4ce, gerondif) lus dans
# relations_genitives_annotees.tsv (produit par mesure_criteres.py a partir de WordNet 3.0, WOLF et du fichier morphosemantique) ;
# (2) relations_tetes.pl : une ligne `relation_tete(N, Code, Langue, Lemme).` par relation genitive de l'index.
# Lancer : python3 -I gen_base.py RELATIONS_TSV SORTIE_DIR
import csv, sys, os
src, out = sys.argv[1:3]
rows = list(csv.DictReader(open(src, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
def q(s): return "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"
base = {}
for r in rows:
    if r['tete_sans_type'] == '1': continue
    k = (r['langue'], r['tete_lemmes'])
    f = (int(r['C1b']), int(r['C4ce']), int(r['C6en']))
    assert base.setdefault(k, f) == f, k      # un lemme a toujours les memes drapeaux
with open(os.path.join(out, 'cstar_base.pl'), 'w', encoding='utf8') as o:
    o.write(":- module(cstar_base, [base_lemme/5]).\n:- encoding(utf8).\n"
            "% base_lemme(Langue, Lemme, C1b, C4ce, Gerondif) : drapeaux lexicaux d'un lemme de tete (1 = vrai).\n"
            "% C1b : un sens act/event/process (WordNet 3.0 ou synset WOLF) ; C4ce : un MEME sens act/event/process/communication\n"
            "% portant un lien morphosemantique `event` ; Gerondif (anglais) : lemme en -ing dont le radical est un verbe WordNet.\n")
    for (l, t), (a, b, c) in sorted(base.items()):
        o.write('base_lemme(%s, %s, %d, %d, %d).\n' % (l, q(t), a, b, c))
with open(os.path.join(out, 'relations_tetes.pl'), 'w', encoding='utf8') as o:
    o.write(":- encoding(utf8).\n")
    for i, r in enumerate(rows):
        lem = '' if r['tete_sans_type'] == '1' else r['tete_lemmes']
        o.write('relation_tete(%d, %s, %s, %s).\n' % (i, q(r['code']), r['langue'], q(lem)))
print(len(base), len(rows))
