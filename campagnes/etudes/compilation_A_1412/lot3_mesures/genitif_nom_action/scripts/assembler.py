#!/usr/bin/env python3
# EXPERIMENTATION (Python) : assemble les listes TSV finales. Lancer : python3 -I assembler.py RUN_DIR OUT_DIR
import csv, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from detecteurs import EN_R, FR_R1, FR_R2
run, out = sys.argv[1:3]
rows = list(csv.DictReader(open(run + '/genitifs_annotes.tsv', encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
for r in rows: r['id'] = '%s|%s|%s|%s|%s' % (r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl'])
# 1. lignes marquees par les detecteurs finaux (une ligne = un couple code/langue)
lines = {}
for r in rows:
    k = (r['code'], r['langue'])
    d = lines.setdefault(k, dict(code=r['code'], langue=r['langue'], libelle=r['libelle'], tetes=[], preps=set(), EN_R=0, FR_R1=0, FR_R2=0))
    d['tetes'].append(r['tete_lemmes'] or '(sans type)'); d['preps'].add(r['prep'])
    if r['langue'] == 'en': d['EN_R'] |= int(EN_R(r))
    else:
        d['FR_R1'] |= int(FR_R1(r)); d['FR_R2'] |= int(FR_R2(r))
with open(out + '/lignes_marquees_detecteur.tsv', 'w', encoding='utf8') as f:
    f.write('code\tlangue\tmarquee_detecteur_final\tmarquee_avec_DBnary\ttetes_genitives\tprepositions\tlibelle\n')
    for k in sorted(lines):
        d = lines[k]
        main = d['EN_R'] if d['langue'] == 'en' else d['FR_R1']
        alt = d['EN_R'] if d['langue'] == 'en' else d['FR_R2']
        f.write('%s\t%s\t%d\t%d\t%s\t%s\t%s\n' % (d['code'], d['langue'], main, alt, '|'.join(d['tetes']), '|'.join(sorted(d['preps'])), d['libelle']))
# 2. echantillon joint : feuille + jugements + drapeaux
feuille = {int(r['num']): r for r in csv.DictReader(open(run + '/feuille_annotation.tsv', encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE)}
jug = {int(r['num']): r for r in csv.DictReader(open(run + '/jugements.tsv', encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE)}
byid = {r['id']: r for r in rows}
def tour(n): return 1 if n <= 263 else 2 if n <= 358 else 3 if n <= 436 else 4
with open(out + '/echantillon_jugements.tsv', 'w', encoding='utf8') as f:
    f.write('num\ttour\tcode\tlangue\tlibelle\ttete\tprep\tcomplement\ttete_action_O_D_N\trole_du_genitif\tnote\tC1a\tC1b\tC2e\tC2x\tC3\tC4\tC5fr\talt_C1a\tdetecteur_final\n')
    for n in sorted(feuille):
        r = byid[feuille[n]['id']]; j = jug[n]
        det = EN_R(r) if r['langue'] == 'en' else FR_R1(r)
        f.write('\t'.join([str(n), str(tour(n)), r['code'], r['langue'], r['libelle'], r['tete_lemmes'], r['prep'], r['compl'], j['tete_action'], j['role_genitif'], j['note'],
                           r['C1a'], r['C1b'], r['C2e'], r['C2x'], r['C3'], r['C4'], r['C5fr'], r['alt_C1a'], str(int(det))]) + '\n')
n = {lg: sum(1 for d in lines.values() if d['langue'] == lg) for lg in ('en', 'fr')}
print(n, sum(d['EN_R'] for d in lines.values()), sum(d['FR_R1'] for d in lines.values()), sum(d['FR_R2'] for d in lines.values()))
