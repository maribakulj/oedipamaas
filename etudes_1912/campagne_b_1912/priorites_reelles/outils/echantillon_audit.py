#!/usr/bin/env python3
"""Échantillon d'audit des noms de clés rares (non typées : moins de 3 textes) : sert à estimer la part de personnes/groupes parmi elles.

Usage : python3 -I echantillon_audit.py CORPUS_DIR LECTURE_DIR FREQ_DIR SORTIE.tsv [--n 100]
Tire, avec random.Random("20261219:audit"), n occurrences de noms (n/2 par langue) parmi celles dont la clé est lue dans moins de 3 textes ;
écrit langue, id, cle, forme, contexte (±40 caractères). Les jugements de l'agent vont dans audit_rares.tsv (colonnes id, langue, cle, forme, jugement),
jamais dans ce fichier.
"""
import sys, os, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *
def main():
    corp, lec, fq, sortie = sys.argv[1:5]; n = int(sys.argv[6]) if len(sys.argv) > 6 and sys.argv[5] == '--n' else 100
    T = corpus(corp)
    nt = {(r['langue'], r['cle']): int(r['n_textes']) for r in lire_tsv(os.path.join(fq, 'freq_reel.tsv'))}
    faits = lire_tsv(os.path.join(lec, 'faits_nom.tsv'))
    rnd = random.Random("20261219:audit"); out = []
    for lg in ('fr', 'en'):
        pool = [r for r in faits if r['langue'] == lg and nt[(lg, unesc(r['cle']))] < 3]
        pool.sort(key=lambda r: (r['id'], int(r['debut']), r['assertion']))
        for r in rnd.sample(pool, n // 2):
            tx = texte_moteur(T[r['id']]); d, f = int(r['debut']), int(r['fin'])
            out.append(dict(langue=lg, id=r['id'], cle=unesc(r['cle']), forme=unesc(r['nom_brut']), contexte=tx[max(0, d - 40):f + 40].replace('\n', ' ')))
    ecrire_tsv(sortie, ['langue', 'id', 'cle', 'forme', 'contexte'], out)
    print(len(out), 'occurrences tirées')
if __name__ == '__main__':
    main()
