# Préparation des entrées d'acceptation (R-A1) à partir de celles de rappel-ra (aucune modification de celles-ci).
import json, sys
src = '/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra/ra1/requete_fermee/'
out = '/home/user/donnees/campagnes_2012/c5_suivante/requete_fermee/entrees/'
ent = json.load(open(src + 'entree_E7.json', encoding='utf-8'))
idx = json.load(open(src + 'index_E7.json', encoding='utf-8'))
assert len(ent) == 100 and len({e['id'] for e in ent}) == 100
with open(out + 'paires_ra1.tsv', 'w', encoding='utf-8', newline='\n') as f:
    f.write('id_texte\tnotation\n')
    for e in ent:
        f.write('%s\t%s\n' % (e['id'], idx[e['id']]['notation']))
with open(out + 'entrees_ra1.jsonl', 'w', encoding='utf-8', newline='\n') as f:
    for e in ent:
        f.write(json.dumps({'id': e['id'], 'description': e['description'], 'langue': e['langue'], 'genre': 'description'}, ensure_ascii=False) + '\n')
print('ok', len(ent))
