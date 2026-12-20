"""Fusionne les morceaux de E/morceaux/* en codage_preuves.jsonl, alternatives.jsonl et passe_rejeu.json (mêmes formats que le rejeu d'une pièce).
Les identifiants de clé (`c` des appuis, `id` des alternatives) sont propres à chaque exécution : ils sont décalés d'un offset par morceau (aucune autre modification).
Ordre de sortie : langue (en, fr), puis ordre de textes.json, puis type de texte (positif, negatif, indetermine), comme le rejeu d'une pièce.
    python3 -I fusionner_morceaux.py DOSSIER_ETAT"""
import json, sys, os
D = sys.argv[1]; R = os.path.dirname(D.rstrip('/'))
MORCEAUX = ['en_indetermine', 'fr_positif', 'fr_negatif', 'fr_indetermine']
ordre_fiches = {(x['langue'], x['k']): i for i, x in enumerate(json.load(open(R + '/textes/textes.json', encoding='utf-8')))}
G = {'positif': 0, 'negatif': 1, 'indetermine': 2}
lignes, alts, passes, offset = [], [], [], 0
for m in MORCEAUX:
    d = os.path.join(D, 'morceaux', m)
    assert os.path.exists(d + '/FINI'), 'morceau non terminé : ' + m
    n = 0
    for l in open(d + '/alternatives.jsonl', encoding='utf-8'):
        a = json.loads(l); a['id'] += offset; alts.append(a); n += 1
    for l in open(d + '/codage_preuves.jsonl', encoding='utf-8'):
        x = json.loads(l)
        for liste in ('conditionnels', 'autres'):
            for code in x.get(liste, []):
                for p in code['ps']:
                    for j in p['j']: j['c'] += offset
        lignes.append(x)
    passes.append(json.load(open(d + '/passe_rejeu.json', encoding='utf-8')))
    offset += n
lignes.sort(key=lambda x: (x['langue'], ordre_fiches[(x['langue'], x['k'])], G[x['g']]))
with open(D + '/codage_preuves.jsonl', 'w', encoding='utf-8') as f:
    for x in lignes: f.write(json.dumps(x, ensure_ascii=False) + '\n')
with open(D + '/alternatives.jsonl', 'w', encoding='utf-8') as f:
    for a in alts: f.write(json.dumps(a, ensure_ascii=False) + '\n')
p0 = dict(passes[0]); p0['debut'] = min(p['debut'] for p in passes); p0['fin'] = max(p['fin'] for p in passes)
p0['analyses'] = [a for p in passes for a in p['analyses']]
p0['morceaux'] = [{'morceau': m, 'debut': p['debut'], 'fin': p['fin'], 'duree_s': p['fin'] - p['debut']} for m, p in zip(MORCEAUX, passes)]
p0['duree_cumulee_des_morceaux_s'] = sum(p['fin'] - p['debut'] for p in passes)
json.dump(p0, open(D + '/passe_rejeu.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(lignes), 'textes,', len(alts), 'cles')
