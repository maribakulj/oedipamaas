#!/usr/bin/env python3
"""Agrège, par clé de désignation (langue, clé), les mesures de priorité.
Usage : python3 -I agreger_cles.py NOM_CLES.tsv FREQ_DEV.tsv BRUT_DEV_V3.json SORTIE.tsv
Colonnes de sortie :
  langue, cle,
  n_notations        notations dont une requête (suffisante ou nécessaire) contient la clé dans un atome nom
  n_suff_requis      notations où la clé est dans un atome nom REQUIS par la condition suffisante (voir extraire_nom_cles.py)
  n_nec_requis       idem pour la condition nécessaire
  n_individu         notations de type individu ou recit dont un atome nom contient la clé (notation « à nom »)
  homonymes_iconclass  noms entre parenthèses distincts (« 11H(JOHN) », « 11H(JOHN THE BAPTIST) ») des notations à nom qui contiennent la clé
  domaines           préfixes de 3 caractères des notations de n_notations (effectifs)
  cas_dev, textes_dev  cas (sur 216) et textes (sur 1 494) du banc de développement v3 où le moteur lit un nom de cette clé
  textes_hyp_designation  textes de ce banc dont le noyau porte une hypothèse designation_supposee sur cette clé
"""
import csv, sys, json, re, collections
nom_cles, freq, brut, sortie = sys.argv[1:5]
ic = collections.defaultdict(lambda: {'N': set(), 'S': set(), 'Nec': set(), 'ind': set(), 'hom': set(), 'dom': collections.Counter()})
for r in csv.DictReader(open(nom_cles, encoding='utf-8'), delimiter='\t'):
    d = ic[(r['langue'], r['cle'])]
    n = r['notation']
    if n not in d['N']:
        d['dom'][n[:3]] += 1
    d['N'].add(n)
    if r['condition'] == 'S' and r['requis'] == 'oui': d['S'].add(n)
    if r['condition'] == 'N' and r['requis'] == 'oui': d['Nec'].add(n)
    if r['type'] in ('individu', 'recit'):
        d['ind'].add(n)
        m = re.match(r"^[0-9A-Z]+\(([^)]+)\)", n)
        if m and '...' not in m.group(1): d['hom'].add(m.group(1))
fq = {}
for r in csv.DictReader(open(freq, encoding='utf-8'), delimiter='\t'):
    fq[(r['langue_texte'], r['cle'])] = (int(r['nb_cas']), int(r['nb_textes']), r['formes'])
hyp = collections.defaultdict(set)
b = json.load(open(brut, encoding='utf-8'))
for t in b['textes']:
    s = json.dumps(t, ensure_ascii=False)
    for c in set(re.findall(r"designation_supposee\([^,]*,'((?:[^'\\]|\\.)*)'", s)):
        hyp[(t['langue'], c)].add((t['id'], str(t['n'])))
cles = set(ic) | set(fq)
with open(sortie, 'w', encoding='utf-8') as g:
    g.write("langue\tcle\tn_notations\tn_suff_requis\tn_nec_requis\tn_individu\thomonymes_iconclass\tdomaines\tcas_dev\ttextes_dev\tformes_dev\ttextes_hyp_designation\n")
    for k in sorted(cles):
        d = ic.get(k); f = fq.get(k, (0, 0, ''))
        if d is None: d = {'N': set(), 'S': set(), 'Nec': set(), 'ind': set(), 'hom': set(), 'dom': collections.Counter()}
        g.write('\t'.join(map(str, [k[0], k[1], len(d['N']), len(d['S']), len(d['Nec']), len(d['ind']), '|'.join(sorted(d['hom']))[:400],
                '|'.join(f"{p}:{n}" for p, n in d['dom'].most_common(6)), f[0], f[1], f[2], len(hyp.get(k, ()))])) + '\n')
print(len(cles), 'clés (langue, clé)')
