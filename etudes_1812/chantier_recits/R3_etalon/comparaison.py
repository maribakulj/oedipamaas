#!/usr/bin/env python3
"""Implémentation de référence de la règle de comparaison proposée (REGLE_ETALON.md, § 3).
Elle sert ici à mesurer l'accord des annotateurs C et D avec l'étalon adjugé ; elle peut servir de modèle à l'outil R3."""
import json, os, sys
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from ic import anc
from construire_etalon import fermeture

def charge_etalon(p=os.path.join(ICI, 'etalon_adjuge.jsonl')):
    return {json.loads(l)['cas']: json.loads(l) for l in open(p, encoding='utf8')}

def classe(e, rec):
    """Classe d'un code produit e pour l'enregistrement rec de l'étalon."""
    F = {x['notation']: x for x in rec['codes_figure']}
    G = {x['notation']: x for x in rec['codes_figure_fermeture']}
    if e in F:
        return ('exact', F[e]['certitude'])
    if e in G:
        return ('generalisation', G[e]['certitude'])
    ancs = set(anc(e))
    meilleur = None
    for i in rec['codes_interdits_figure']:
        n = i['notation']
        if n == e or (i['portee'] == 'descendants' and n in ancs):
            if meilleur is None or len(n) > len(meilleur['notation']):
                meilleur = i
    if meilleur:
        return ('interdit:' + meilleur['erreur'], meilleur['certitude'])
    if any(b in ancs for b in F):
        return ('surspecification', 'haute')
    return ('hors_etalon', None)

def mesure(codes, rec):
    """codes : ensemble de notations produites pour un cas (une configuration, une langue)."""
    res = {'n': len(codes), 'classes': {}}
    juges = correct = 0
    for e in codes:
        c, cert = classe(e, rec)
        res['classes'].setdefault(c, []).append(e)
        if cert == 'basse':
            continue                      # entrées incertaines : traitées à part
        juges += 1
        if c in ('exact', 'generalisation'):
            correct += 1
    hors = len(res['classes'].get('hors_etalon', []))
    res['precision_stricte'] = correct / juges if juges else None
    res['precision_sur_juges'] = correct / (juges - hors) if (juges - hors) else None  # hors-étalon renvoyés au jugement à part (§ 4 du protocole)
    # rappel : bases haute+moyenne retrouvées si un code produit les implique (égal ou plus spécifique)
    for nom, filtre in (('rappel', lambda x: True), ('rappel_theme', lambda x: x['rang'] == 'theme')):
        bases = [x['notation'] for x in rec['codes_figure'] if x['certitude'] != 'basse' and filtre(x)]
        trouv = [b for b in bases if any(b == e or b in anc(e) for e in codes)]
        res[nom] = (len(trouv) / len(bases)) if bases else None
        res[nom + '_n'] = (len(trouv), len(bases))
    # mesure hiérarchique secondaire (ensembles augmentés de leurs ancêtres, règle E3)
    def aug(X):
        s = set(X)
        for x in X: s |= set(fermeture(x))
        return s
    Fb = [x['notation'] for x in rec['codes_figure'] if x['certitude'] != 'basse']
    A, B = aug(codes), aug(Fb)
    res['hP'] = len(A & B) / len(A) if A else None
    res['hR'] = len(A & B) / len(B) if B else None
    return res
