#!/usr/bin/env python3
"""Tirage de la mesure des assertions attestées par accord (docs/mesures/PROTOCOLE_ACCORD_2512.md).

Python : outil de mesure (CLAUDE.md, langage d'un nouveau composant). Les assertions sont lues par SWI-Prolog (read_term,
aucun analyseur maison des termes) ; le tirage emploie random.Random de Python 3, stable d'une version à l'autre.

    python3 -I outils/mesure/tirer_mesure_accord.py --provenance P --wordnet DICT --sortie DOSSIER [--graine 20261225]

Sortie (DOSSIER, hors dépôt) : lots/lot_{1..4}.json (ce que voit l'annotateur), cle_desaveuglement.json (à ne donner à
aucun annotateur), population.tsv (les assertions lues), MANIFESTE.json (empreintes des entrées, du script, des sorties).
"""
import argparse
import hashlib
import json
import os
import random
import subprocess
import sys

# Correction postérieure au tirage du 25/12 (revue de la PR 126, I5) : la sortie standard de swipl suit la locale, alors que
# Python la décode en UTF-8 ; sous une locale non UTF-8 les mots accentués étaient corrompus sans erreur. Elle est désormais
# forcée en UTF-8. Le tirage du 25/12, fait en UTF-8, n'est pas changé ; seule l'empreinte de ce script l'est (la version
# qui a servi est celle du manifeste du tirage).
EXPORT = r"""
:- initialization(main, main).
main :-
    set_stream(user_output, encoding(utf8)),
    current_prolog_flag(argv, [F]),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), boucle(S), close(S)).
boucle(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = assertion(fr, K, C, St, P, Ts) -> ligne(K, C, St, P, Ts) ; true ), boucle(S)
    ).
ligne(K, C, St, P, Ts) :-
    findall(L, member(temoin(_, _, _, L, _, _), Ts), Ls0), sort(Ls0, Ls), atomic_list_concat(Ls, ',', LA),
    findall(M, ( member(temoin(_, _, _, _, derivee, preuve(_, J)), Ts), functor(J, M, _) ), Ms0), sort(Ms0, Ms),
    atomic_list_concat(Ms, ',', MA),
    ( P = A-B -> format(atom(PA), '~w-~w', [A, B]) ; PA = aucune ),
    format('~w\t~w\t~w\t~w\t~w\t~w~n', [K, C, St, PA, LA, MA]).
"""


def sha(chemin):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()


def lire_population(provenance, brouillon):
    pl = os.path.join(brouillon, 'export_assertions.pl')
    with open(pl, 'w', encoding='utf-8') as f:
        f.write(EXPORT)
    r = subprocess.run(['swipl', pl, '--', provenance], capture_output=True, text=True, encoding='utf-8', check=True)
    lignes = []
    for l in r.stdout.splitlines():
        k, c, st, p, ls, ms = l.split('\t')
        lignes.append({'cle': k, 'concept': c, 'statut': st, 'paire': p, 'temoins': ls, 'modes': ms})
    return lignes


def lire_wordnet(dictdir):
    noms = {}
    with open(os.path.join(dictdir, 'lexnames'), encoding='utf-8') as f:
        for l in f:
            n, nom, _ = l.split()
            noms[int(n)] = nom
    syn = {}
    with open(os.path.join(dictdir, 'data.noun'), encoding='latin-1') as f:
        for l in f:
            if l.startswith('  '):
                continue
            corps, _, glose = l.partition(' | ')
            ch = corps.split()
            off, lex, nw = ch[0], int(ch[1]), int(ch[3], 16)
            lemmes = [ch[4 + 2 * i].replace('_', ' ') for i in range(nw)]
            i = 4 + 2 * nw
            np_ = int(ch[i])
            hyper = [ch[i + 1 + 4 * j + 1] for j in range(np_) if ch[i + 1 + 4 * j] in ('@', '@i')]
            syn[off] = {'lemmes': lemmes, 'definition': glose.strip(), 'domaine': noms[lex], 'hyper': hyper}
    return syn


def concept_vu(syn, c):
    off = c.split(':')[1].split('-')[0]
    s = syn[off]
    h = s['hyper'][0] if s['hyper'] else None
    d = {'lemmes_anglais': s['lemmes'], 'definition': s['definition'], 'domaine': s['domaine']}
    d['hyperonyme'] = ({'lemmes_anglais': syn[h]['lemmes'], 'definition': syn[h]['definition']} if h else None)
    return d


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--provenance', required=True)
    a.add_argument('--wordnet', required=True)
    a.add_argument('--sortie', required=True)
    a.add_argument('--graine', type=int, default=20261225)
    o = a.parse_args()
    depot = os.path.dirname(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
    sortie = os.path.realpath(o.sortie)
    if sortie == depot or sortie.startswith(depot + os.sep):
        sys.exit('refus : la sortie est dans le dépôt (les données ne vont jamais dans une branche de code)')
    if os.path.exists(os.path.join(sortie, 'cle_desaveuglement.json')):
        sys.exit('refus : un tirage existe déjà dans ce dossier (jamais de second tirage par-dessus)')
    os.makedirs(os.path.join(sortie, 'lots'), exist_ok=True)

    pop = lire_population(o.provenance, sortie)
    with open(os.path.join(sortie, 'population.tsv'), 'w', encoding='utf-8') as f:
        f.write('cle\tconcept\tstatut\tpaire\ttemoins\tmodes\n')
        for p in pop:
            f.write('\t'.join(p[k] for k in ('cle', 'concept', 'statut', 'paire', 'temoins', 'modes')) + '\n')
    cle = lambda p: (p['cle'], p['concept'])
    A = sorted((p for p in pop if p['statut'] == 'validee_independamment'), key=cle)
    B = sorted((p for p in pop if p['statut'] == 'temoins_dependants'), key=cle)
    C = sorted((p for p in pop if p['statut'] == 'temoin_unique' and p['temoins'] == 'wolf'), key=cle)
    rng = random.Random(o.graine)
    tA, tB, tC = rng.sample(A, 200), rng.sample(B, 100), rng.sample(C, 100)
    tous = [('A', p) for p in tA] + [('B', p) for p in tB] + [('C', p) for p in tC]
    rng.shuffle(tous)

    syn = lire_wordnet(o.wordnet)
    cles, lots = {}, [[], [], [], []]
    for i, (st, p) in enumerate(tous):
        ident = 'N%03d' % (i + 1)
        cles[ident] = {'strate': st, **p}
        lots[i // 100].append({'id': ident, 'mot_francais': p['cle'], 'concept': concept_vu(syn, p['concept'])})
    for n, lot in enumerate(lots, 1):
        with open(os.path.join(sortie, 'lots', 'lot_%d.json' % n), 'w', encoding='utf-8') as f:
            json.dump(lot, f, ensure_ascii=False, indent=1)
    with open(os.path.join(sortie, 'cle_desaveuglement.json'), 'w', encoding='utf-8') as f:
        json.dump(cles, f, ensure_ascii=False, indent=1)

    entrees = {o.provenance: sha(o.provenance), os.path.join(o.wordnet, 'data.noun'): sha(os.path.join(o.wordnet, 'data.noun')),
               os.path.realpath(__file__): sha(os.path.realpath(__file__))}
    sorties = {}
    for r, _, fs in os.walk(sortie):
        for fi in sorted(fs):
            if fi != 'MANIFESTE.json':
                ch = os.path.join(r, fi)
                sorties[os.path.relpath(ch, sortie)] = sha(ch)
    man = {'graine': o.graine, 'populations': {'A': len(A), 'B': len(B), 'C': len(C)},
           'tires': {'A': 200, 'B': 100, 'C': 100}, 'entrees': entrees, 'sorties': dict(sorted(sorties.items()))}
    with open(os.path.join(sortie, 'MANIFESTE.json'), 'w', encoding='utf-8') as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
    print(json.dumps(man['populations']))


if __name__ == '__main__':
    main()
