"""Contrôle de rejeu (CAMPAGNE_C5_1912.md § 4.1) : comptes de codes conditionnels par texte de E0 contre ceux de la mesure 6f09031.
    python3 -I controle_rejeu.py E0_DIR STOCK.json SORTIE_DIR
STOCK.json = git show origin/donnees/banc-graphes:campagnes/bancs_phase1/v3/mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json
Aucun seuil n'arrête la campagne ; l'écart qualifie la comparabilité. Périmètre : les 400 textes de la campagne (les 200 textes anglais positifs et négatifs sont perdus).
Écrit controle_rejeu.json et controle_rejeu.md. Aucune liste n'est ajustée."""
import json, sys, collections, statistics, os
e0, stock_f, sortie = sys.argv[1:4]
GENRES = ('positif', 'negatif', 'indetermine')
stock = {}
for x in json.load(open(stock_f, encoding='utf-8')):
    for g in GENRES:
        v = x[g]
        c = v.get('comptes', {}) if 'comptes' in v else None
        stock[(x['langue'], g, x['k'])] = {'statut': v['statut'], 'interrompu': v['statut'] in ('interrompu', 'erreur'),
                                           'n': None if c is None else c.get('conditionnel', 0), 'comptes': c}
rj = {}
for l in open(os.path.join(e0, 'codage_preuves.jsonl'), encoding='utf-8'):
    d = json.loads(l)
    c = d['v'].get('comptes')
    rj[(d['langue'], d['g'], d['k'])] = {'statut': d['v']['statut'], 'interrompu': d['v']['statut'] in ('interrompu', 'erreur'),
                                         'n': len(d['conditionnels']), 'n_comptes': None if c is None else c.get('conditionnel', 0), 'comptes': c,
                                         'temps': d['v'].get('temps')}
res = {'textes_rejeu': len(rj), 'textes_du_perimetre_dans_le_stock': sum(1 for k in rj if k in stock),
       'textes_du_rejeu_absents_du_stock': [list(k) for k in rj if k not in stock],
       'egaux': [], 'differents': [], 'interrompus_dans_les_deux': [], 'interrompu_seulement_stock': [], 'interrompu_seulement_rejeu': [],
       'liste_vs_comptes_du_rejeu_differents': []}
for k in sorted(rj):
    if k not in stock:
        continue
    a, b = stock[k], rj[k]
    if a['interrompu'] and b['interrompu']:
        res['interrompus_dans_les_deux'].append(list(k))
    elif a['interrompu']:
        res['interrompu_seulement_stock'].append(list(k) + [b['n']])
    elif b['interrompu']:
        res['interrompu_seulement_rejeu'].append(list(k) + [a['n']])
    elif a['n'] == b['n']:
        res['egaux'].append(list(k) + [a['n']])
    else:
        res['differents'].append(list(k) + [a['n'], b['n']])
    if not b['interrompu'] and b['n'] != b['n_comptes']:
        res['liste_vs_comptes_du_rejeu_differents'].append(list(k) + [b['n'], b['n_comptes']])
# distribution des écarts (rejeu - stock) sur les textes comparables
ecarts = [r[4] - r[3] for r in res['differents']]
rel = [(r[4] - r[3]) / r[3] for r in res['differents'] if r[3]]
def quant(v, q):
    v = sorted(v); return v[min(len(v) - 1, int(q * len(v)))] if v else None
res['distribution_des_ecarts'] = {
    'n_differents': len(ecarts), 'somme_stock_sur_differents': sum(r[3] for r in res['differents']), 'somme_rejeu_sur_differents': sum(r[4] for r in res['differents']),
    'ecart_min': min(ecarts, default=None), 'ecart_max': max(ecarts, default=None), 'ecart_median': statistics.median(ecarts) if ecarts else None,
    'ecart_moyen': statistics.mean(ecarts) if ecarts else None, 'ecart_absolu_median': statistics.median(abs(e) for e in ecarts) if ecarts else None,
    'ecart_relatif_median': statistics.median(rel) if rel else None, 'ecart_relatif_q10_q90': [quant(rel, .1), quant(rel, .9)] if rel else None,
    'rejeu_plus_que_stock': sum(1 for e in ecarts if e > 0), 'rejeu_moins_que_stock': sum(1 for e in ecarts if e < 0),
    'histogramme_des_ecarts_relatifs_par_tranche_de_10pc': dict(sorted(collections.Counter(int(r * 10) * 10 for r in rel).items()))}
par = collections.defaultdict(lambda: collections.Counter())
for nom in ('egaux', 'differents', 'interrompus_dans_les_deux', 'interrompu_seulement_stock', 'interrompu_seulement_rejeu'):
    for r in res[nom]:
        par['%s|%s' % (r[0], r[1])][nom] += 1
res['par_langue_et_type'] = {k: dict(v) for k, v in sorted(par.items())}
# totaux par statut du noyau (tous les comptes), sur les textes comparables non interrompus des deux côtés
tot = {'stock': collections.Counter(), 'rejeu': collections.Counter()}
for k in rj:
    if k in stock and not stock[k]['interrompu'] and not rj[k]['interrompu']:
        for s, c in stock[k]['comptes'].items(): tot['stock'][s] += c
        for s, c in rj[k]['comptes'].items(): tot['rejeu'][s] += c
res['totaux_par_statut_sur_les_textes_comparables'] = {k: dict(v) for k, v in tot.items()}
n_cmp = len(res['egaux']) + len(res['differents'])
res['textes_comparables_non_interrompus'] = n_cmp
res['part_egaux'] = len(res['egaux']) / n_cmp if n_cmp else None
res['somme_conditionnels_stock_sur_comparables'] = sum(r[3] for r in res['egaux'] + res['differents'] if len(r) == 4) if False else None
# § 4.4 : les textes interrompus au 14/12 le restent dans E0 pour la comparaison à la baseline : écrits à part (E0/textes_exclus_1412.json)
excl1412 = sorted([k[0], k[1], k[2], stock[k]['statut'], rj[k]['statut'] if k in rj else None] for k in stock if stock[k]['interrompu'] and k in rj)
json.dump([{'langue': a_, 'type_de_texte': g_, 'fiche': f_, 'statut_14_12': s_, 'statut_rejeu_E0': r_} for a_, g_, f_, s_, r_ in excl1412],
          open(os.path.join(e0, 'textes_exclus_1412.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
json.dump(res, open(os.path.join(sortie, 'controle_rejeu.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
sc = sum(r[3] for r in res['differents']) + sum(r[3] for r in res['egaux']); rc = sum(r[4] for r in res['differents']) + sum(r[3] for r in res['egaux'])
D = res['distribution_des_ecarts']
md = ["# Contrôle de rejeu (CAMPAGNE_C5_1912.md, § 4.1) : E0 (6c9eadb, ressources du 19/12) contre la mesure 6f09031 (14/12)\n",
      "Comptes de codes `conditionnel` par texte, sur les 400 textes de la campagne (300 fr, 100 en indéterminés). Aucun seuil n'arrête la campagne ; l'écart qualifie la comparabilité.\n",
      "| | textes |", "|---|---|",
      "| dans le rejeu | %d |" % res['textes_rejeu'],
      "| comparables (non interrompus des deux côtés) | %d |" % n_cmp,
      "| **égaux** | %d (%.1f %%) |" % (len(res['egaux']), 100 * res['part_egaux'] if n_cmp else 0),
      "| **différents** | %d |" % len(res['differents']),
      "| interrompus dans les deux | %d |" % len(res['interrompus_dans_les_deux']),
      "| interrompu seulement au 14/12 | %d |" % len(res['interrompu_seulement_stock']),
      "| interrompu seulement dans le rejeu | %d |" % len(res['interrompu_seulement_rejeu']),
      "| liste de codes ≠ compte du rejeu (incohérence interne) | %d |" % len(res['liste_vs_comptes_du_rejeu_differents']),
      "", "Total des codes conditionnels sur les textes comparables : 14/12 %d, rejeu %d (%+.1f %%).\n" % (sc, rc, 100 * (rc - sc) / sc if sc else 0),
      "## Distribution des écarts (rejeu − 14/12) sur les textes différents\n", "```", json.dumps(D, ensure_ascii=False, indent=1), "```\n",
      "## Par langue et type de texte\n", "```", json.dumps(res['par_langue_et_type'], ensure_ascii=False, indent=1), "```\n",
      "## Totaux par statut du noyau (textes comparables)\n", "```", json.dumps(res['totaux_par_statut_sur_les_textes_comparables'], ensure_ascii=False, indent=1), "```\n",
      "Détail texte par texte : `controle_rejeu.json` (listes `egaux` [langue, type, fiche, n] et `differents` [langue, type, fiche, n_14/12, n_rejeu]).\n"]
open(os.path.join(sortie, 'controle_rejeu.md'), 'w', encoding='utf-8').write('\n'.join(md))
print('\n'.join(md[:14]))
