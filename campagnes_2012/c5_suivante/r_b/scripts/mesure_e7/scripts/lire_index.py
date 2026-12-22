"""Lecture (sans moteur) des faits requete_compilee/8 de BASE/requetes_index.pl, pour les notations demandées.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant, qui lit un fichier de données
produit par le moteur (l'index des requêtes compilées) et en extrait le texte des arguments ; il ne compile ni ne transforme
rien : le terme de la suffisante est rendu tel qu'il est écrit (chaîne ~q), comme outils/bancs/mesurer_moteur.pl le fait pour
complement.pl.

    lire_requetes(chemin, {(notation, langue)}) -> {(notation, langue): {type, suffisante, necessaire, statut, raisons, famille}}
"""
import re


def decouper_args(s):
    """Les arguments de plus haut niveau d'un terme « f(a, b, ...) » : texte de s entre la parenthèse ouvrante et la fermante."""
    args, prof, cur, i, n = [], 0, [], 0, len(s)
    q = None
    while i < n:
        c = s[i]
        if q:
            cur.append(c)
            if c == '\\' and i + 1 < n:
                i += 1
                cur.append(s[i])
            elif c == q:
                if i + 1 < n and s[i + 1] == q:      # '' dans un atome entre guillemets simples
                    i += 1
                    cur.append(s[i])
                else:
                    q = None
        elif c in "'\"":
            q = c
            cur.append(c)
        elif c in '([{':
            prof += 1
            cur.append(c)
        elif c in ')]}':
            prof -= 1
            cur.append(c)
        elif c == ',' and prof == 0:
            args.append(''.join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    args.append(''.join(cur).strip())
    return args


def atome(s):
    s = s.strip()
    if s.startswith("'") and s.endswith("'"):
        return s[1:-1].replace("''", "'").replace("\\'", "'").replace('\\\\', '\\')
    return s


def lire_requetes(chemin, demandees):
    out = {}
    pref = 'requete_compilee('
    with open(chemin, encoding='utf-8') as f:
        for l in f:
            if not l.startswith(pref):
                continue
            corps = l.rstrip('\n')
            assert corps.endswith(').'), corps[-30:]
            a = decouper_args(corps[len(pref):-2])
            assert len(a) == 8, (len(a), corps[:100])
            cle = (atome(a[0]), atome(a[1]))
            if cle in demandees:
                out[cle] = {'type': a[2], 'suffisante': a[3], 'necessaire': a[4], 'statut': a[5], 'raisons': a[6], 'famille': a[7]}
    return out
