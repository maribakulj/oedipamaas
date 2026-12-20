"""Reconstruit textes.json (format de outils/vertical/coder.pl : [{k, notation, langue, positif, negatif, indetermine}]).
    python3 -I construire_textes.py ENTREES_DIR STOCK.json SORTIE.json RAPPORT.json
Textes : les entrées de la mesure de préférence (ids « fr-<k>-<genre> », « en-<k>-indetermine » ; dédoublonnés, les doublons doivent avoir le même texte).
Fiches et notations visées : celles de codage_c5_iconclass_pas1.json (mesure 6f09031, branche donnees/banc-graphes), dans son ordre.
Les textes anglais positifs et négatifs n'existent pas : null, comptés ; aucun n'est écrit."""
import json, sys, glob, collections, os
entrees, stock, sortie, rapport = sys.argv[1:5]
ids = collections.defaultdict(list)
for f in sorted(glob.glob(os.path.join(entrees, '*.jsonl'))):
    for l in open(f, encoding='utf-8'):
        if l.strip():
            d = json.loads(l); ids[d['id']].append(d['texte'])
doublons_differents = [i for i, v in ids.items() if len(set(v)) > 1]
texte = {i: v[0] for i, v in ids.items()}
fiches = json.load(open(stock, encoding='utf-8'))
out, nulls, manquants = [], collections.Counter(), []
for x in fiches:
    e = {'k': x['k'], 'notation': x['notation'], 'langue': x['langue']}
    for g in ('positif', 'negatif', 'indetermine'):
        t = texte.get('%s-%d-%s' % (x['langue'], x['k'], g))
        if t is None:
            if x['langue'] == 'en' and g in ('positif', 'negatif'):
                nulls['en|' + g] += 1
            else:
                manquants.append('%s-%d-%s' % (x['langue'], x['k'], g))
        e[g] = t
    out.append(e)
utilises = {'%s-%d-%s' % (x['langue'], x['k'], g) for x in fiches for g in ('positif', 'negatif', 'indetermine')}
inutilises = sorted(set(ids) - utilises)
json.dump(out, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
r = {'fiches': len(out), 'par_langue': dict(collections.Counter(x['langue'] for x in out)), 'ids_distincts': len(ids),
     'ids_avec_doublon': sum(1 for v in ids.values() if len(v) > 1), 'doublons_a_texte_different': doublons_differents,
     'textes_anglais_positifs_negatifs_absents_null': dict(nulls), 'textes_manquants_inattendus': manquants, 'ids_des_entrees_hors_fiches': inutilises,
     'textes_non_nuls': sum(1 for x in out for g in ('positif', 'negatif', 'indetermine') if x[g] is not None)}
json.dump(r, open(rapport, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(r, ensure_ascii=False, indent=1))
