#!/usr/bin/env python3
"""Mesure lot 1 : faits `nom` lus par le moteur (lire_corpus.py, un texte par appel) dans deux états ; faits changés, par langue.
Usage : python3 -I comparer_noms.py LECT_A LECT_B CORPUS_DIR SORTIE_DIR [--etiquette-a avant --etiquette-b apres]
Un fait = (nom brut, clé, début, fin) ; identique = mêmes quatre valeurs ; modifié = fait de A et fait de B de même texte dont les passages se
recouvrent (ex. « angel Raphael » -> « Raphael ») ; disparu = fait de A sans fait de B qui le recouvre ; apparu = l'inverse.
Seuls les textes lus avec succès (statut ok ou repli_unitaire) dans les deux états sont comparés ; les autres sont comptés."""
import sys, os, csv, json, collections, argparse

def lire(rep):
    st = {}
    for l in open(os.path.join(rep, 'statuts.tsv'), encoding='utf-8').read().split('\n')[1:]:
        if l: c = l.split('\t'); st[c[0]] = c[2]
    F = collections.defaultdict(list)
    for l in open(os.path.join(rep, 'faits_nom.tsv'), encoding='utf-8').read().split('\n')[1:]:
        if not l: continue
        c = l.split('\t')
        F[c[0]].append(dict(nom=c[3], cle=c[4], tete=c[2], deb=int(c[6]), fin=int(c[7])))
    return st, F

def rec(a, b): return a['deb'] < b['fin'] and b['deb'] < a['fin']

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('a'); ap.add_argument('b'); ap.add_argument('corpus'); ap.add_argument('sortie')
    ap.add_argument('--etiquette-a', default='avant'); ap.add_argument('--etiquette-b', default='apres')
    x = ap.parse_args()
    sa, Fa = lire(x.a); sb, Fb = lire(x.b)
    T = {}
    for lg in ('fr', 'en'):
        for l in open(os.path.join(x.corpus, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l); T[d['id']] = d
    ok = {'ok', 'repli_unitaire'}
    ids = [i for i in T if sa.get(i) in ok and sb.get(i) in ok]
    out = []; cnt = collections.Counter()
    for i in ids:
        lg = T[i]['langue']; A = list(Fa[i]); B = list(Fb[i])
        cnt[(lg, 'textes')] += 1; cnt[(lg, f'faits_{x.etiquette_a}')] += len(A); cnt[(lg, f'faits_{x.etiquette_b}')] += len(B)
        key = lambda f: (f['nom'], f['cle'], f['deb'], f['fin'])
        sB = collections.Counter(map(key, B)); resteA = []
        for f in A:
            if sB[key(f)] > 0: sB[key(f)] -= 1
            else: resteA.append(f)
        resteB = []
        for f in B:
            if key(f) in sB and sB[key(f)] > 0: sB[key(f)] -= 1; resteB.append(f)
        cnt[(lg, 'identiques')] += len(A) - len(resteA)
        usedB = set()
        for f in resteA:
            m = next((j for j, g in enumerate(resteB) if j not in usedB and rec(f, g)), None)
            if m is None: t = 'disparu'; g = None
            else: t = 'modifie'; usedB.add(m); g = resteB[m]
            cnt[(lg, t)] += 1
            out.append(dict(id=i, langue=lg, type=t, nom_a=f['nom'], cle_a=f['cle'], nom_b=g['nom'] if g else '', cle_b=g['cle'] if g else '', deb=f['deb'], fin=f['fin']))
        for j, g in enumerate(resteB):
            if j not in usedB:
                cnt[(lg, 'apparu')] += 1
                out.append(dict(id=i, langue=lg, type='apparu', nom_a='', cle_a='', nom_b=g['nom'], cle_b=g['cle'], deb=g['deb'], fin=g['fin']))
    os.makedirs(x.sortie, exist_ok=True)
    cols = ['id', 'langue', 'type', 'nom_a', 'cle_a', 'nom_b', 'cle_b', 'deb', 'fin']
    with open(os.path.join(x.sortie, f'faits_nom_diff_{x.etiquette_a}_{x.etiquette_b}.tsv'), 'w', encoding='utf-8') as g:
        g.write('\t'.join(cols) + '\n')
        for r in out: g.write('\t'.join(str(r[c]).replace('\t', ' ') for c in cols) + '\n')
    with open(os.path.join(x.sortie, f'faits_nom_resume_{x.etiquette_a}_{x.etiquette_b}.tsv'), 'w', encoding='utf-8') as g:
        g.write('langue\tmesure\tvaleur\n')
        for lg in ('fr', 'en'):
            for k in ('textes', f'faits_{x.etiquette_a}', f'faits_{x.etiquette_b}', 'identiques', 'modifie', 'disparu', 'apparu'):
                g.write(f'{lg}\t{k}\t{cnt[(lg, k)]}\n')
        ex = [i for i in T if i not in set(ids)]
        g.write(f'tous\ttextes_non_comparables_lecture\t{len(ex)}\n')
    print({k: v for k, v in sorted(cnt.items())}, 'non comparables', len(T) - len(ids))

if __name__ == '__main__': main()
