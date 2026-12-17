#!/usr/bin/env python3
"""Sélection des clés prioritaires et notations ancres.
Usage : python3 -I selectionner_cles.py AGREG.tsv NOM_CLES.tsv TYPOLOGIE.tsv ICONCLASS.pl SORTIE_CLES.tsv SORTIE_ECARTEES.tsv SORTIE_COUVERTURE.txt

Règle de sélection (mécanique, à partir de AGREG.tsv ; la nature « éligible » vient de TYPOLOGIE.tsv, jugement du rédacteur) :
  A : clé lue par le moteur dans au moins 3 cas (sur 216) du banc de développement v3, et dans au moins une condition suffisante Iconclass ;
  E : sinon, clé portant au moins une hypothèse designation_supposee dans ce banc (effet observé sur un statut) ;
  B : clé d'un groupe nommé à effectif fixé (structure d'Iconclass, hors fréquence du banc), liste explicite de TYPOLOGIE.tsv (nature groupe_denombre).
Une ligne de TYPOLOGIE qui ne satisfait aucun de ces trois critères est une erreur (pas de repli silencieux).
Rang : A par (cas_dev, n_suff_requis) décroissants ; E par (hyp, n_suff_requis) ; B par n_suff_requis. Les écartées (cas >= 3 ou hyp >= 1, non éligibles : lieux, objets, techniques) sont écrites à part.
"""
import csv, sys, re, collections
agreg, nomcles, typo, icpl, out_cles, out_ecart, out_cov = sys.argv[1:8]
ag = {(r['langue'], r['cle']): r for r in csv.DictReader(open(agreg, encoding='utf-8'), delimiter='\t')}
ty = {(r['langue'], r['cle']): r for r in csv.DictReader(open(typo, encoding='utf-8'), delimiter='\t')}
def iv(r, k): return int(r[k])
sel = []
for k, t in ty.items():
    r = ag.get(k)
    if r is None: sys.exit(f"clé absente des mesures : {k}")
    if t['nature'] == 'groupe_denombre':
        if iv(r, 'n_suff_requis') < 5: sys.exit(f"groupe < 5 notations : {k}")
        tier = 'B'
    elif iv(r, 'cas_dev') >= 3 and iv(r, 'n_suff_requis') >= 1: tier = 'A'
    elif iv(r, 'textes_hyp_designation') >= 1: tier = 'E'
    else: sys.exit(f"clé de la typologie hors critères : {k}")
    sel.append((tier, k, t, r))
ordre = {'A': 0, 'E': 1, 'B': 2}
def cle_tri(x):
    tier, k, t, r = x
    if tier == 'A': return (0, -iv(r, 'cas_dev'), -iv(r, 'n_suff_requis'), k)
    if tier == 'E': return (1, -iv(r, 'textes_hyp_designation'), -iv(r, 'n_suff_requis'), k)
    return (2, -iv(r, 'n_suff_requis'), 0, k)
sel.sort(key=cle_tri)
# notations ancres
nc = collections.defaultdict(list)
for r in csv.DictReader(open(nomcles, encoding='utf-8'), delimiter='\t'):
    if r['condition'] == 'S' and r['requis'] == 'oui':
        nc[(r['langue'], r['cle'])].append((r['notation'], r['type']))
ancres = {}
for tier, k, t, r in sel:
    c = sorted(set(nc.get(k, [])), key=lambda x: (x[1] not in ('individu', 'recit'), len(x[0]), x[0]))
    ancres[k] = [n for n, _ in c[:3]]
need = {n for v in ancres.values() for n in v}
lab = collections.defaultdict(dict)
pat = re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(en|fr)', '((?:[^'\\]|\\.)*)'\)\.$")
for l in open(icpl, encoding='utf-8'):
    if l.startswith('libelle('):
        m = pat.match(l.rstrip('\n'))
        if m:
            n = m.group(1).replace("\\'", "'")
            if n in need: lab[n][m.group(2)] = m.group(3).replace("\\'", "'")
with open(out_cles, 'w', encoding='utf-8') as g:
    g.write("rang\ttier\tfamille\tlangue\tcle\tnature\tcas_dev\ttextes_dev\ttextes_hyp_designation\tn_notations\tn_suff_requis\tn_nec_requis\tn_individu\thomonymes_iconclass\tformes_dev\tancres\n")
    for i, (tier, k, t, r) in enumerate(sel, 1):
        anc = ' ## '.join(f"{n} [en: {lab[n].get('en','(absent)')[:90]} ; fr: {lab[n].get('fr','(absent)')[:90]}]" for n in ancres[k])
        g.write('\t'.join([str(i), tier, t['famille'], k[0], k[1], t['nature'], r['cas_dev'], r['textes_dev'], r['textes_hyp_designation'], r['n_notations'],
                           r['n_suff_requis'], r['n_nec_requis'], r['n_individu'], r['homonymes_iconclass'], r['formes_dev'], anc]) + '\n')
# écartées
with open(out_ecart, 'w', encoding='utf-8') as g:
    g.write("langue\tcle\tcas_dev\ttextes_dev\ttextes_hyp_designation\tn_suff_requis\traison\n")
    for k, r in sorted(ag.items(), key=lambda x: (-int(x[1]['cas_dev']), x[0])):
        if k in ty: continue
        if int(r['n_notations']) >= 1 and (int(r['cas_dev']) >= 3 or int(r['textes_hyp_designation']) >= 1):
            g.write(f"{k[0]}\t{k[1]}\t{r['cas_dev']}\t{r['textes_dev']}\t{r['textes_hyp_designation']}\t{r['n_suff_requis']}\tnon éligible : lieu ou objet (jugement du rédacteur)\n")
# couverture : parts des (notation, langue) à atome nom requis par la condition suffisante qui contiennent au moins une clé retenue
cles_sel = {k for _, k, _, _ in sel}
tot = set(); hit = set(); totall = set(); hitall = set()
for r in csv.DictReader(open(nomcles, encoding='utf-8'), delimiter='\t'):
    kk = (r['langue'], r['cle'])
    if r['condition'] == 'S':
        totall.add((r['notation'], r['langue']))
        if kk in cles_sel: hitall.add((r['notation'], r['langue']))
        if r['requis'] == 'oui':
            tot.add((r['notation'], r['langue']))
            if kk in cles_sel: hit.add((r['notation'], r['langue']))
with open(out_cov, 'w', encoding='utf-8') as g:
    g.write(f"clés retenues (langue, clé) : {len(cles_sel)}\n")
    g.write(f"(notation, langue) dont la condition suffisante compilée contient un atome nom : {len(totall)} ; dont l'atome est requis : {len(tot)}\n")
    g.write(f"parmi les atomes requis, ceux qui contiennent au moins une clé retenue : {len(hit)} ({100*len(hit)/len(tot):.1f} %)\n")
    g.write(f"parmi tous les atomes (requis ou non), ceux qui contiennent au moins une clé retenue : {len(hitall)} ({100*len(hitall)/len(totall):.1f} %)\n")
print(open(out_cov).read())
