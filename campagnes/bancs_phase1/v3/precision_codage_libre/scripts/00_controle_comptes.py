"""Contrôle préalable : les comptes de codes conditionnels par texte du rejeu (moteur 6c9eadb, K iconclass_04) égalent ceux de la mesure 6f09031.

    python3 -I 00_controle_comptes.py REJEU_DIR SORTIE.json

Compare, pour les 600 textes, le statut (interrompu ou non) et comptes.conditionnel de codage_c5_iconclass_pas1.json (mesure 6f09031) au nombre de
codes de codage_preuves.jsonl. Aucune liste n'est ajustée ; l'écart est écrit, texte par texte."""
import json, sys, collections

rejeu, sortie = sys.argv[1:3]
STOCK = '/home/user/donnees/bancs_phase1/v3/mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json'
stock = {}
for x in json.load(open(STOCK, encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        v = x[g]
        stock[(x['langue'], g, x['k'])] = {'interrompu': v['statut'] in ('interrompu', 'erreur'), 'statut': v['statut'],
                                           'n': None if 'comptes' not in v else v['comptes'].get('conditionnel', 0)}
rj = {}
for l in open(rejeu + '/codage_preuves.jsonl', encoding='utf-8'):
    d = json.loads(l)
    rj[(d['langue'], d['g'], d['k'])] = {'interrompu': d['v']['statut'] in ('interrompu', 'erreur'), 'statut': d['v']['statut'],
                                         'n': len(d['conditionnels']), 'n_comptes': None if 'comptes' not in d['v'] else d['v']['comptes'].get('conditionnel', 0)}
res = {'textes_stock': len(stock), 'textes_rejeu': len(rj), 'textes_absents_du_rejeu': [list(k) for k in stock if k not in rj],
       'egaux': 0, 'interrompus_dans_les_deux': [], 'interrompu_seulement_stock': [], 'interrompu_seulement_rejeu': [], 'comptes_differents': [],
       'liste_vs_comptes_du_rejeu_differents': []}
for k in sorted(stock):
    if k not in rj:
        continue
    a, b = stock[k], rj[k]
    if a['interrompu'] and b['interrompu']:
        res['interrompus_dans_les_deux'].append(list(k))
    elif a['interrompu']:
        res['interrompu_seulement_stock'].append(list(k) + [b['n']])
    elif b['interrompu']:
        res['interrompu_seulement_rejeu'].append(list(k) + [a['n']])
    elif a['n'] == b['n']:
        res['egaux'] += 1
    else:
        res['comptes_differents'].append(list(k) + [a['n'], b['n']])
    if not b['interrompu'] and b['n'] != b['n_comptes']:
        res['liste_vs_comptes_du_rejeu_differents'].append(list(k) + [b['n'], b['n_comptes']])
res['conforme'] = not (res['textes_absents_du_rejeu'] or res['interrompu_seulement_stock'] or res['interrompu_seulement_rejeu'] or res['comptes_differents']
                       or res['liste_vs_comptes_du_rejeu_differents'] or res['textes_stock'] != res['textes_rejeu'])
json.dump(res, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: (v if not isinstance(v, list) else (len(v), v[:12])) for k, v in res.items()}, ensure_ascii=False, indent=1))
