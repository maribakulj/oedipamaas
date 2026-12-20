"""Écrit etats/SYNTHESE.md : par état et par langue x type de texte, textes codés, exclus, couples conclus, couples S1 (règle b2).
    python3 -I synthese.py"""
import json, os
R = '/home/user/donnees/campagnes_1912/c5_ablations/etats'
ETATS = ['E%d' % i for i in range(8)]
COMMITS = {'E0': '6c9eadb', 'E1': '467c586', 'E2': 'c6745e4', 'E3': 'bdfba75', 'E4': '0a36e4d', 'E5': '9c5aa55', 'E6': 'd883734', 'E7': '853b607'}
out = ["# Synthèse des états E0 à E7 : phase B rejouée (campagne c5 du 19/12)\n",
       "Mêmes textes (300 fr ; 100 en indéterminés), mêmes ressources, mêmes libellés, délai de mur 300 s, pas 1. « Couples conclus » : codes de statut `conditionnel` ou `etabli` (le champ `statut` les distingue) ; `candidats` : `etablissable` et `candidat` (suffisante établie, hors codes ; fichier `candidats.jsonl`). S1 : règle b2 (01_population.py).\n",
       "## Totaux par état\n",
       "| état | commit | textes codés | exclus | couples conclus | dont S1 | candidats | statuts des couples | erreur |", "|---|---|---|---|---|---|---|---|---|"]
detail = []
for E in ETATS:
    d = os.path.join(R, E)
    if os.path.exists(d + '/ERREUR.txt'):
        out.append('| %s | %s | - | - | - | - | - | - | %s |' % (E, COMMITS[E], open(d + '/ERREUR.txt').read().strip().replace('|', '/')))
        continue
    if not os.path.exists(d + '/resume.json'):
        out.append('| %s | %s | - | - | - | - | - | - | non exécuté |' % (E, COMMITS[E]))
        continue
    r = json.load(open(d + '/resume.json'))
    tc = sum(v['textes_codes'] for v in r.values()); te = sum(v['textes_exclus'] for v in r.values())
    cc = sum(v['couples_conclus'] for v in r.values()); s1 = sum(v['couples_s1'] for v in r.values()); ca = sum(v['candidats'] for v in r.values())
    stat = {}
    for v in r.values():
        for k, n in v['couples_par_statut'].items(): stat[k] = stat.get(k, 0) + n
    out.append('| %s | %s | %d | %d | %d | %d | %d | %s | |' % (E, COMMITS[E], tc, te, cc, s1, ca, ', '.join('%s %d' % kv for kv in sorted(stat.items()))))
    detail.append('### %s (commit %s)\n\n| langue | type de texte | textes codés | exclus | couples conclus | dont S1 | candidats |\n|---|---|---|---|---|---|---|' % (E, COMMITS[E]))
    for k, v in r.items():
        l, g = k.split('|')
        detail.append('| %s | %s | %d | %d | %d | %d | %d |' % (l, g, v['textes_codes'], v['textes_exclus'], v['couples_conclus'], v['couples_s1'], v['candidats']))
    detail.append('')
out += ['', '## Détail par langue et type de texte\n'] + detail
open(R + '/SYNTHESE.md', 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('\n'.join(out[:20]))
