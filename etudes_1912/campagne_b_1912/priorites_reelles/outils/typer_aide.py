#!/usr/bin/env python3
"""Aide au typage provisoire (JUGEMENT DE L'AGENT) : liste les clés à typer, puis assemble typologie_provisoire.tsv à partir des codes saisis.

Usage : python3 -I typer_aide.py lister CLES_A_TYPER.tsv DEBUT FIN
        python3 -I typer_aide.py assembler CLES_A_TYPER.tsv CODES.txt SORTIE_TYPOLOGIE.tsv
CODES.txt : une ligne « NUMERO CODE [note] » ; NUMERO = rang dans cles_a_typer.tsv (à partir de 1) ; CODE = lettre + sous-lettre optionnelle + « ? » si ambigu :
  P personne (Ps sacrée ou biblique, Pm mythologique, Pa artiste ou auteur réel, Ph personnage historique, Px autre/inconnue), G groupe nommé (Gd famille ou dynastie,
  Go ordre ou confrérie, Gp peuple, Gx autre), L lieu (ville, pays, édifice, institution comme lieu), O objet (œuvre nommée, livre, monument), T technique ou matériau,
  A autre (événement, période, organisation, adjectif de nationalité, date), N non-nom (mot commun, fragment, erreur de lecture), Q personne_ou_lieu (homonyme
  personne / lieu à décider ; la note dit les deux lectures).
Chaque clé du fichier d'entrée doit avoir un code : une clé manquante est une erreur (pas de repli).
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *
TYPES = {'P': 'personne', 'G': 'groupe_nomme', 'L': 'lieu', 'O': 'objet', 'T': 'technique', 'A': 'autre', 'N': 'non_nom', 'Q': 'personne_ou_lieu'}
SOUS = {'Ps': 'sacree_ou_biblique', 'Pm': 'mythologique', 'Pa': 'artiste_ou_auteur', 'Ph': 'historique', 'Px': 'autre', 'Gd': 'famille_ou_dynastie', 'Go': 'ordre_ou_confrerie', 'Gp': 'peuple', 'Gx': 'autre'}
def main():
    mode, f = sys.argv[1], sys.argv[2]
    R = lire_tsv(f)
    if mode == 'lister':
        a, b = int(sys.argv[3]), int(sys.argv[4])
        for i, r in enumerate(R, 1):
            if a <= i <= b: print(f"{i}|{r['langue']}|{r['cle']}|{r['n_textes']}t|{r['formes'][:60]}|{r['contexte'][:90]}")
    else:
        codes = {}
        for l in open(sys.argv[3], encoding='utf-8'):
            l = l.rstrip('\n')
            if not l.strip() or l.startswith('#'): continue
            p = l.split(None, 2); codes[int(p[0])] = (p[1], p[2] if len(p) > 2 else '')
        out = []
        for i, r in enumerate(R, 1):
            if i not in codes: raise SystemExit(f"clé sans code : {i} {r['langue']} {r['cle']}")
            c, note = codes[i]; amb = 'oui' if c.endswith('?') else 'non'; c = c.rstrip('?')
            if c[0] not in TYPES: raise SystemExit(f"code inconnu {c} (ligne {i})")
            out.append(dict(langue=r['langue'], cle=r['cle'], type=TYPES[c[0]], sous_type=SOUS.get(c, ''), ambigu=amb, note=note, n_textes=r['n_textes'],
                            jugement="agent (python-engineer), 19/12/2026 : typage provisoire, non vérifié par un tiers"))
        extra = set(codes) - set(range(1, len(R) + 1))
        if extra: raise SystemExit(f"codes pour des numéros absents : {sorted(extra)[:5]}")
        ecrire_tsv(sys.argv[4], ['langue', 'cle', 'type', 'sous_type', 'ambigu', 'note', 'n_textes', 'jugement'], out)
        print(len(out), 'clés typées')
if __name__ == '__main__': main()
