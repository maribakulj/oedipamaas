#!/usr/bin/env python3
"""Pour chaque clé retenue présente dans le banc de développement v3, jusqu'à 3 cas (identifiants) et le contexte (80 caractères de chaque côté) du nom lu par le moteur.
Usage : python3 -I exemples_banc.py CLES_PRIORITAIRES.tsv BRUT_DEV_V3.json SORTIE.tsv
Le texte est celui du banc de développement (descriptions écrites par des agents pour le banc, hors jeu scellé) ; extraits courts à titre de preuve de lecture.
"""
import csv, sys, json, collections
ACC = dict(zip("éèêëàâîïôöùûüçÉÈÀÇ", "eeeeaaiioouuucEEAC"))
def normaliser_nom(s): return ' '.join(''.join(ACC.get(c, c) for c in s).upper().split())
cles, brut, out = sys.argv[1:4]
sel = {(r['langue'], r['cle']) for r in csv.DictReader(open(cles, encoding='utf-8'), delimiter='\t')}
b = json.load(open(brut, encoding='utf-8'))
ex = collections.defaultdict(dict)
for t in b['textes']:
    texte = next((f[1] for f in t['faits'] if f[0] == 'texte'), '')
    for f in t['faits']:
        if f[0] != 'nom': continue
        k = (t['langue'], normaliser_nom(f[3]))
        if k in sel and t['id'] not in ex[k] and len(ex[k]) < 3:
            i = texte.find(f[3])
            ctx = texte[max(0, i - 80): i + len(f[3]) + 80].replace('\t', ' ').replace('\n', ' ') if i >= 0 else ''
            ex[k][t['id']] = (str(t['n']), f[3], ctx)
with open(out, 'w', encoding='utf-8') as g:
    g.write("langue\tcle\tcas\ttexte_n\tforme\tcontexte\n")
    for k in sorted(ex):
        for cid, (n, forme, ctx) in sorted(ex[k].items()):
            g.write(f"{k[0]}\t{k[1]}\t{cid}\t{n}\t{forme}\t…{ctx}…\n")
print(sum(len(v) for v in ex.values()), 'exemples pour', len(ex), 'clés')
