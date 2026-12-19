#!/usr/bin/env python3
# EXPERIMENTATION (Python) : verification independante de C* (reimplementation lue dans cstar.pl) et comptes detailles.
# Lancer : python3 -I cstar_verif.py RELATIONS_TSV CSTAR_PL MARQUES_TSV SORTIE_COMPTES_TSV
import csv, re, sys, collections
rel, plf, mq, out = sys.argv[1:5]
src = open(plf, encoding='utf8').read()
def atoms(s): return [a[1:-1] if a.startswith("'") else a for a in re.findall(r"'[^']*'|[^\s,\[\]]+", s)]
excl = {}
for m in re.finditer(r"exclu_liste\((\w+), (\w+), \[(.*?)\]\)\.", src, re.S):
    excl.setdefault(m.group(2), {})[m.group(1)] = atoms(m.group(3))
add = {}
for m in re.finditer(r"^ajoute\((\w+), ('(?:[^']|\\')*'|\w+),", src, re.M):
    add.setdefault(m.group(1), []).append(m.group(2).strip("'"))
SUF = ('ation', 'ition', 'ution', 'sion', 'tion', 'ement', 'ment', 'age', 'ure', 'ance', 'ence', 'aison', 'ade', 'ée')
rows = list(csv.DictReader(open(rel, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
marks = list(csv.DictReader(open(mq, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
cnt = collections.Counter(); cls = collections.Counter(); addc = collections.Counter(); lines = collections.defaultdict(lambda: collections.defaultdict(set))
bad = 0
for r, m in zip(rows, marks):
    lang, L = r['langue'], r['tete_lemmes']
    assert m['code'] == r['code'] and m['langue'] == lang
    if r['tete_sans_type'] == '1':
        py = 0; base = 0
    else:
        base = int(r['C1b'] == '1' or r['C4ce'] == '1' or (lang == 'en' and r['C6en'] == '1') or (lang == 'fr' and len(L) > 5 and L.endswith(SUF)))
        ex = [c for c, lst in excl[lang].items() if L in lst]
        ad = L in add[lang]
        assert not (ex and ad), L
        py = int((base or ad) and not ex)
        if ex and base: cls[(lang, ex[0])] += 1
        if ad and not base: addc[(lang, L)] += 1
    if py != int(m['marque_cstar']): bad += 1
    cnt[(lang, 'relations')] += 1; cnt[(lang, 'base')] += base; cnt[(lang, 'cstar')] += py
    lines[lang]['all'].add(r['code'])
    if base: lines[lang]['base'].add(r['code'])
    if py: lines[lang]['cstar'].add(r['code'])
print('ecarts Prolog/Python :', bad)
with open(out, 'w', encoding='utf8') as o:
    o.write('langue\tmesure\tvaleur\n')
    for lang in ('fr', 'en'):
        o.write('%s\trelations_genitives\t%d\n%s\trelations_base_avant_listes\t%d\n%s\trelations_cstar\t%d\n' % (lang, cnt[(lang, 'relations')], lang, cnt[(lang, 'base')], lang, cnt[(lang, 'cstar')]))
        o.write('%s\tlignes_genitives\t%d\n%s\tlignes_base_avant_listes\t%d\n%s\tlignes_cstar\t%d\n' % (lang, len(lines[lang]['all']), lang, len(lines[lang]['base']), lang, len(lines[lang]['cstar'])))
        for (l, c), v in sorted(cls.items()):
            if l == lang: o.write('%s\trelations_retirees_classe_%s\t%d\n' % (lang, c, v))
        for (l, a), v in sorted(addc.items()):
            if l == lang: o.write('%s\trelations_ajoutees_%s\t%d\n' % (lang, a, v))
print(open(out, encoding='utf8').read())
