#!/usr/bin/env python3
"""E3 : FAITS_ICONO.tsv. Usage : python3 -I build_faits.py ICONCLASS_DIR DECOUPAGE.tsv E3_DIR SCRIPTS_DIR
Libellés anglais et sous-notations directes (champ C de notations.txt) pris au commit 0595358b ; le découpage est lu dans
DECOUPAGE.tsv (fait à la main selon REGLE_DECOUPAGE.md). Échoue si un libellé n'est pas couvert ou si une ligne de
découpage n'appartient à aucun libellé retenu. Écrit aussi CONTROLE_MOTS_AJOUTES.tsv (mots pleins absents du libellé)."""
import sys, csv, re
ic, dec, E3, sd = sys.argv[1:5]
lab = {}
for f in ['5_6_7_8', '9']:
    for l in open(f'{ic}/txt/en/txt_en_{f}.txt', encoding='utf-8'):
        k, _, v = l.rstrip('\n').partition('|'); lab[k] = v
kids = {}
for c in open(f'{ic}/notations.txt', encoding='utf-8').read().split('\n$\n'):
    n = None; cur = None; ks = []
    for l in c.split('\n'):
        if not l.strip(): continue
        k, _, v = l.partition(' ')
        if k != ';': cur = k
        if k == 'N': n = v
        if cur == 'C': ks.append(v)
    if n: kids[n] = ks
eps = list(csv.DictReader(open(f'{E3}/EPISODES.tsv', encoding='utf-8'), delimiter='\t'))
units = []
for e in eps:
    for n in [e['notation']] + kids[e['notation']]:
        units.append((e['rang'], e['notation'], n))
D = {}
for l in open(dec, encoding='utf-8'):
    if l.startswith('#') or not l.strip(): continue
    n, c, a = (l.rstrip('\n').split('\t') + ['', ''])[:3]
    D.setdefault(n, []).append((c, a))
assert set(D) <= {u[2] for u in units}, set(D) - {u[2] for u in units}
miss = [u[2] for u in units if u[2] not in D]
assert not miss, miss
CATS = {'participant', 'action', 'objet', 'circonstance', 'episode', 'representation', 'non_assertif'}
STOP = set('a an the of to in on at by for and or with without is are be as it its his her their he she they them that who which up from into not no still sometimes usually often may also e.g. one both other others this these those has have takes place there'.split())
def stem(w):
    w = w.lower().strip(".,;:()'\"")
    for suf in ('ing', 'ed', 'es', 'er', 's', 'e', 'd'):
        if w.endswith(suf) and len(w) - len(suf) >= 3: return w[:-len(suf)]
    return w
n_id = 0; rows = []; ctrl = []
for rg, en, n in units:
    for c, a in D[n]:
        assert c in CATS, (n, c)
        n_id += 1; fid = f'F{n_id:03d}'
        rows.append([fid, en, n, lab[n], a, c])
        if a:
            lw = {stem(w) for w in re.findall(r"[A-Za-z']+", lab[n])}
            lw |= {stem(w.replace("'s", '')) for w in re.findall(r"[A-Za-z']+", lab[n])}
            new = [w for w in re.findall(r"[A-Za-z']+", a) if w.lower() not in STOP and stem(w.replace("'s", '')) not in lw and stem(w) not in lw]
            if new: ctrl.append([fid, n, a, ' '.join(new)])
with open(f'{E3}/FAITS_ICONO.tsv', 'w', encoding='utf-8') as f:
    w = csv.writer(f, delimiter='\t', lineterminator='\n')
    w.writerow(['id_fait', 'episode', 'notation_source', 'libelle_origine', 'assertion', 'categorie'])
    w.writerows(rows)
with open(f'{E3}/CONTROLE_MOTS_AJOUTES.tsv', 'w', encoding='utf-8') as f:
    w = csv.writer(f, delimiter='\t', lineterminator='\n')
    w.writerow(['id_fait', 'notation_source', 'assertion', 'mots_absents_du_libelle'])
    w.writerows(ctrl)
import collections
print(len(units), 'libellés', len(rows), 'lignes', sum(1 for r in rows if r[5] != 'non_assertif'), 'faits confrontables', collections.Counter(r[5] for r in rows))
print(len(ctrl), 'assertions avec mots absents')
