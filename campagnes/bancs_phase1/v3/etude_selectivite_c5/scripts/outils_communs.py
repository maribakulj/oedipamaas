"""Fonctions communes de l'étude : lecture des requêtes, des preuves compactes, des alternatives de sens, de l'arbre et de WordNet."""
import json, collections, pickle, re, statistics, sys

REJEU = '/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/rejeu/'
SELECT = '/home/user/donnees/bancs_phase1/v3/mesure_noyau04_3eccd53/selectivite/'
WN = '/home/user/donnees/WordNet-3.0/dict/'


# --- les formules de requête --------------------------------------------------------------------------------------------
def atomes(f):
    """tous les atomes d'une formule (et/ou aplatis)"""
    if isinstance(f, tuple) and f[0] in ('et', 'ou'):
        return [a for g in f[1] for a in atomes(g)]
    return [f]


def a_ou(f):
    if isinstance(f, tuple) and f[0] == 'ou':
        return True
    if isinstance(f, tuple) and f[0] == 'et':
        return any(a_ou(g) for g in f[1])
    return False


def clauses(f, cap=5000):
    """forme normale disjonctive (listes d'atomes), bornée à cap clauses (le dépassement est signalé par None)"""
    if isinstance(f, tuple) and f[0] == 'et':
        cl = [[]]
        for g in f[1]:
            d = clauses(g, cap)
            if d is None:
                return None
            cl = [c + e for c in cl for e in d]
            if len(cl) > cap:
                return None
        return cl
    if isinstance(f, tuple) and f[0] == 'ou':
        out = []
        for g in f[1]:
            d = clauses(g, cap)
            if d is None:
                return None
            out += d
            if len(out) > cap:
                return None
        return out
    return [[f]]


def caracteres_requete(r):
    """r = [type, suffisante, necessaire, statut, raisons] ; la suffisante est requete(N, Formule)"""
    q = r[1][2]
    at = atomes(q)
    kinds = collections.Counter(a[0] for a in at)
    cl = clauses(q)
    return {'statut': r[3], 'n_atomes': len(at), 'n_clauses': (len(cl) if cl is not None else None), 'ou': a_ou(q),
            'kinds': dict(kinds), 'type_requete': r[0],
            'seule_type': len(at) == 1 and at[0][0] == 'type',
            'seule': at[0][0] if len(at) == 1 else None,
            'sans_evenement': 'evenement' not in kinds,
            'types': sorted({a[2] for a in at if a[0] == 'type'})}


# --- l'arbre -------------------------------------------------------------------------------------------------------------
def lire_parents(chemin):
    P = {}
    for l in open(chemin, encoding='utf-8'):
        n, p = l.rstrip('\n').split('\t')
        P[n] = None if p == '-' else p
    return P


def ancetres(P, n):
    out = []
    while P.get(n) is not None:
        n = P[n]
        out.append(n)
    return out


# --- WordNet (libellés des nœuds) ------------------------------------------------------------------------------------------
PREF = {'1': 'data.noun', '2': 'data.verb', '3': 'data.adj', '4': 'data.adv'}


def lire_wordnet():
    L = {}
    for pref, f in PREF.items():
        for ligne in open(WN + f, encoding='utf-8'):
            if ligne.startswith('  '):
                continue
            p = ligne.split('|', 1)[0].split()
            nw = int(p[3], 16)
            lem = [p[4 + 2 * i].replace('_', ' ') for i in range(nw)]
            L[pref + p[0]] = lem
    return L


def etiquette(wn, noeud):
    if noeud in wn:
        lem = wn[noeud]
        return '/'.join(lem[:3]) + {'1': '.n', '2': '.v', '3': '.a', '4': '.r'}[noeud[0]]
    return noeud


def centile(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(round(p * (len(v) - 1))))] if v else None


def stats(v):
    """moyenne / médiane / p90 / max (même définition du p90 que selectivite.py de la mesure)"""
    if not v:
        return {'moy': None, 'med': None, 'p90': None, 'max': None}
    return {'moy': round(statistics.mean(v), 2), 'med': statistics.median(v), 'p90': centile(v, 0.9), 'max': max(v)}
