#!/usr/bin/env python3
"""Fréquence des noms propres (atomes nom lus par le moteur) dans les bancs de développement disponibles.
Usage : python3 -I frequences_banc.py BRUT_DEV_V3.json BRUT_CODAGE_1SUR5.json SORTIE.tsv
Entrées (sorties du moteur, déjà produites le 17/12, hors jeu scellé) :
  - brut_dev_v3_avec_crochet.json : {definitions, textes, versions}; textes[i].faits contient ['nom', noeud, entite, forme, id]
  - codage_codage_v1sur5_avec_crochet.json : liste de 40 fiches (sans les textes) -> NON utilisé pour les noms (les textes
    sont dans textes_vertical_branche.json, lus par frequences_banc_vertical.py)
La clé est celle du moteur : normaliser_nom/2 de oedipamaas/socle/noms_propres.pl (capitales, accents listés retirés, espaces simples).
Sortie : cle, langue_texte, nb_textes, nb_cas, formes_observees (séparées par |).
"""
import json, sys, collections
ACC = dict(zip("éèêëàâîïôöùûüçÉÈÀÇ", "eeeeaaiioouuucEEAC"))
def normaliser_nom(s):
    return ' '.join(''.join(ACC.get(c, c) for c in s).upper().split())
brut = json.load(open(sys.argv[1], encoding='utf-8'))
textes = collections.defaultdict(set)   # (cle, langue) -> {(id, n)}
cas = collections.defaultdict(set)
formes = collections.defaultdict(set)
for t in brut['textes']:
    vus = set()
    for f in t['faits']:
        if f[0] == 'nom':
            vus.add(f[3])
    for forme in vus:
        k = (normaliser_nom(forme), t['langue'])
        textes[k].add((t['id'], str(t['n'])))
        cas[k].add(t['id'])
        formes[k].add(forme)
with open(sys.argv[3], 'w', encoding='utf-8') as g:
    g.write("cle\tlangue_texte\tnb_textes\tnb_cas\tformes\n")
    for k in sorted(textes, key=lambda k: (-len(cas[k]), k)):
        g.write(f"{k[0]}\t{k[1]}\t{len(textes[k])}\t{len(cas[k])}\t{'|'.join(sorted(formes[k]))}\n")
print(len(brut['textes']), 'textes ;', len({i for s in cas.values() for i in s}), 'cas avec au moins un nom ;', len(textes), '(clé, langue)')
