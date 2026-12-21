#!/usr/bin/env python3
"""Mesure lot 1 : classe chaque différence de codes (comparer.py) selon ce qui l'explique, et donne les décomptes par cause, par langue.
Usage : python3 -I expliquer.py TABLES_DIR LISTES_AVANT.json LISTES_D2SEUL.json LISTES_APRES.json FAITS_NOM_DIFF.tsv SORTIE_DIR REQUETES_CHANGEES.json
Causes (déclarées, mécaniques) :
 D2_cle_retiree      : code perdu dont la clé de désignation (hypothèse designation_supposee de l'état avant) a été retirée de la liste de noms de la notation (langue du texte)
 D2_liste_noms       : code conservé dont la liste de noms de la preuve a changé (noms ou hypothèses de désignation)
 D1b_lecture_changee : le texte a au moins un fait `nom` changé entre avant et apres (comparer_noms.py)
 requete_recompilee  : la requête compilée de la notation diffère entre les deux bases (requetes_index.pl) : effet de la recompilation (D2 : listes de noms ; D1b : lecture des libellés), pas de la lecture du texte
 non_attribue        : aucune des causes ci-dessus : compatible avec le bruit d'exécution (voir bruit_avant_vs_controle.tsv), ou effet indirect non identifié."""
import sys, os, csv, re, json, collections
T, LA, LD, LP, ND, OUT, RQ = sys.argv[1:8]
RQ = {k: set(v) for k, v in json.load(open(RQ)).items()}   # notations dont la requête compilée diffère entre les deux bases (requetes_index.pl)
RE_HYP = re.compile(r"designation_supposee\([^,]*,'((?:[^'\\]|\\.)*)'")
LA, LD, LP = (json.load(open(p)) for p in (LA, LD, LP))
def cles(L, n, lg): return {k for l in L.get(f'{n}|{lg}', {'listes': []})['listes'] for k in l}
chg = collections.defaultdict(set)
for r in csv.DictReader(open(ND, encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE): chg[r['id']].add(r['type'])
os.makedirs(OUT, exist_ok=True)
resume = collections.Counter(); lignes = []
for comp in ('D2', 'D1b', 'total'):
    rows = list(csv.DictReader(open(os.path.join(T, f'codes_diff_{comp}.tsv'), encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE))
    for r in rows:
        lg, n = r['langue'], r['notation']; cause = 'non_attribue'
        A = {'D2': LA, 'D1b': LD, 'total': LA}[comp]; B = {'D2': LD, 'D1b': LP, 'total': LP}[comp]
        if r['type'] == 'perdu' and r['nature'] == 'nom':
            ks = {m.replace("\\'", "'") for m in RE_HYP.findall(r['hyp_avant'])}
            if ks & (cles(A, n, lg) - cles(B, n, lg)): cause = 'D2_cle_retiree'
        if r['type'] == 'noms' and cles(A, n, lg) != cles(B, n, lg): cause = 'D2_liste_noms'
        if cause == 'non_attribue' and comp in ('D1b', 'total') and r['id'] in chg: cause = 'D1b_lecture_changee'
        if cause == 'non_attribue' and n in RQ[comp]: cause = 'requete_recompilee'
        resume[(comp, r['langue'], r['type'], cause)] += 1
        lignes.append((comp, r['id'], r['langue'], r['type'], n, cause))
with open(os.path.join(OUT, 'causes.tsv'), 'w', encoding='utf-8') as g:
    g.write('comparaison\tlangue\ttype\tcause\teffectif\n')
    for k, v in sorted(resume.items()): g.write('\t'.join(map(str, k)) + f'\t{v}\n')
with open(os.path.join(OUT, 'diff_causes.tsv'), 'w', encoding='utf-8') as g:
    g.write('comparaison\tid\tlangue\ttype\tnotation\tcause\n')
    for l in lignes: g.write('\t'.join(l) + '\n')
tot = collections.Counter()
for (c, lg, t, ca), v in resume.items(): tot[(c, t, ca)] += v
for k, v in sorted(tot.items()): print(k, v)
