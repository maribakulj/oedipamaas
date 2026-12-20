"""Un morceau de textes.json : un seul (langue, type de texte) ; les autres textes sont mis à null (rejeu_phase_b.pl les saute : adaptation A1) et les fiches vides retirées.
    python3 -I decouper_textes.py TEXTES.json MORCEAU SORTIE.json     MORCEAU = en_indetermine | fr_positif | fr_negatif | fr_indetermine"""
import json, sys
src, m, sortie = sys.argv[1:4]
lang, genre = m.split('_')
out = []
for x in json.load(open(src, encoding='utf-8')):
    if x['langue'] != lang or x[genre] is None:
        continue
    y = dict(x)
    for g in ('positif', 'negatif', 'indetermine'):
        if g != genre: y[g] = None
    out.append(y)
json.dump(out, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(m, len(out), 'fiches')
