"""Lecture des données Iconclass (CC0) pour le banc comparatif : notations, structure, libellés, mots-clés, univers.

Format : /home/user/donnees/iconclass-data/README.md. notations.txt : blocs séparés par une ligne « $ » ; champs « N »
(notation), « C » (enfants, valeurs suivantes sur des lignes « ; »), « K », « R » ; txt/<langue>/txt_<langue>_*.txt :
« notation|libellé » ; kw/<langue>/kw_<langue>_*.txt : « notation|mot-clé » (le fichier *_refs.txt n'est pas
indexé par notation : ignoré).

Indépendant du moteur (aucun import de oedipamaas/).
"""
import glob
import os
from collections import defaultdict


def lire_notations(chemin):
    """Renvoie (notations dans l'ordre du fichier sans doublon, enfants : notation -> liste), et un compte de
    singularités (blocs sans N, notations répétées)."""
    notations, vus, enfants = [], set(), defaultdict(list)
    singul = {"blocs_sans_N": 0, "N_repetes": []}
    bloc_n, champ, bloc_c = None, None, []

    def clore():
        nonlocal bloc_n, champ, bloc_c
        if bloc_n is None:
            if bloc_c or champ is not None:
                singul["blocs_sans_N"] += 1
        else:
            if bloc_n in vus:
                singul["N_repetes"].append(bloc_n)
            else:
                vus.add(bloc_n)
                notations.append(bloc_n)
            for c in bloc_c:
                if c not in enfants[bloc_n]:
                    enfants[bloc_n].append(c)
        bloc_n, champ, bloc_c = None, None, []

    with open(chemin, encoding="utf-8") as f:
        for ligne in f:
            ligne = ligne.rstrip("\n")
            if ligne == "$":
                clore()
            elif not ligne:
                continue
            elif ligne.startswith("; "):
                if champ == "C":
                    bloc_c.append(ligne[2:])
            else:
                champ, _, val = ligne.partition(" ")
                if champ == "N":
                    bloc_n = val
                elif champ == "C":
                    bloc_c.append(val)
    clore()
    singul["N_repetes"] = sorted(set(singul["N_repetes"]))
    return notations, dict(enfants), singul


def univers_tout(notations):
    """U-tout (FORMAT_SORTIE.md, « Univers de notations » ; protocole § 2.7) : toutes les notations de notations.txt
    sauf celles qui contiennent « + » (clés) ou « ( » (texte libre entre parenthèses). Ordre lexicographique."""
    return sorted(n for n in set(notations) if "+" not in n and "(" not in n)


def parents_depuis_enfants(enfants):
    """Règle d'ascendance (consigne du lot 1 : « parent selon la structure Iconclass ») : le parent d'une notation est
    toute notation qui la liste dans son champ C de notations.txt. Une notation peut avoir plusieurs parents (par
    exemple 11DD31 : 11D31 et 11DD3) ; tous sont retenus."""
    parents = defaultdict(set)
    for p, cs in enfants.items():
        for c in cs:
            parents[c].add(p)
    return parents


def ancetres(notation, parents, _memo=None, _pile=None):
    """Fermeture transitive des parents (ensemble, sans la notation elle-même)."""
    if _memo is None:
        _memo, _pile = {}, set()
    if notation in _memo:
        return _memo[notation]
    if notation in _pile:
        raise ValueError("cycle dans la structure Iconclass : %s" % notation)
    _pile.add(notation)
    res = set()
    for p in sorted(parents.get(notation, ())):
        res.add(p)
        res |= ancetres(p, parents, _memo, _pile)
    _pile.discard(notation)
    _memo[notation] = frozenset(res)
    return _memo[notation]


def _lire_paires(motif, multi):
    """Lit les fichiers « notation|valeur » (ordre des noms de fichier). multi=False : première occurrence conservée
    (les doublons sont comptés) ; multi=True : liste de toutes les valeurs."""
    res, doublons = {}, 0
    for chemin in sorted(glob.glob(motif)):
        if chemin.endswith("_refs.txt"):
            continue
        with open(chemin, encoding="utf-8") as f:
            for ligne in f:
                ligne = ligne.rstrip("\n")
                if not ligne:
                    continue
                n, sep, v = ligne.partition("|")
                if not sep:
                    raise ValueError("ligne sans « | » dans %s : %r" % (chemin, ligne[:60]))
                if multi:
                    res.setdefault(n, []).append(v)
                elif n in res:
                    doublons += 1
                else:
                    res[n] = v
    return res, doublons


def lire_libelles(dossier, langue):
    return _lire_paires(os.path.join(dossier, "txt", langue, "txt_%s_*.txt" % langue), False)


def lire_mots_cles(dossier, langue):
    res, _ = _lire_paires(os.path.join(dossier, "kw", langue, "kw_%s_*.txt" % langue), True)
    return res
