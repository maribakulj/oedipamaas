"""Étude lexicalisation fr (14/12) : tableaux markdown tirés de resultats/criteres.json et discrimination.json (aucune saisie à la main).
    python3 -I 13_tableau_md.py RESULTATS_DIR > tableaux.md"""
import sys, json, pathlib
R = pathlib.Path(sys.argv[1])
c = json.load(open(R / 'criteres.json', encoding='utf-8'))
print('| critère | trait. | E1 = non écartés (/82) | E1 incertain écartés (/20) | E1 = oui perdus (/50) | appuis E1 prudent écartés (/128) | appuis E1 = oui perdus (/55) | couples nominaux retirés de K (/%d) | lemmes nominaux sans sens (/%d) | sens moyens restants (avant : %s) |' % (c['base']['couples_nominaux'], c['base']['lemmes_nominaux'], c['base']['moyenne_sens_par_lemme']))
print('|---|---|---|---|---|---|---|---|---|---|')
for k, v in c['criteres'].items():
    e, K = v['elements'], v['K']
    f = lambda s: s.replace('/', ' / ')
    print(f"| {v['libelle']} | {v['traitement']} | {f(e['E1_non_ecartes'])} ({e['pct']['non_ecartes']} %) | {f(e['E1_incertain_ecartes'])} | {f(e['E1_oui_perdus'])} ({e['pct']['oui_perdus']} %) | {f(e['appuis_E1_prudent_ecartes'])} | {f(e['appuis_E1_oui_perdus'])} | {K['couples_retires']:,} ({100*K['part_retiree']:.1f} %) | {K['lemmes_sans_sens']:,} ({100*K['part_lemmes_sans_sens']:.1f} %) | {K['moyenne_sens_par_lemme_restant']} |".replace(',', ' '))
