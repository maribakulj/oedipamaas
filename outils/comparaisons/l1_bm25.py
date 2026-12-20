"""L1 : BM25 (protocole § 2.3 ; consigne du lot 1).

Documents : une notation = lemmes de contenu de son libellé et de ses mots-clés dans la langue du texte (L1a) ; plus
les libellés de tous ses ancêtres (L1b). Requête : lemmes de contenu (distincts) du texte entier. Paramètres fixés :
k1 = 1,2 ; b = 0,75 (Robertson et Zaragoza, « The Probabilistic Relevance Framework : BM25 and Beyond », 2009).

    score(d, q) = somme sur t dans q de IDF(t) * tf(t,d) * (k1 + 1) / (tf(t,d) + k1 * (1 - b + b * |d| / avgdl))
    IDF(t) = ln(1 + (N - df(t) + 0,5) / (df(t) + 0,5))

Lectures retenues : la requête est l'ensemble des lemmes distincts du texte (pas de pondération par fréquence dans
la requête) ; N et avgdl portent sur toutes les notations de l'univers (longueur des documents sans lemme = 0) ;
les ancêtres sont la fermeture transitive des parents de la structure Iconclass (iconclass.parents_depuis_enfants) ;
seules les 200 premières notations de score > 0 sont gardées (§ 2.3 : consigne du lot 1).
"""
import math
from collections import Counter

K1 = 1.2
B = 0.75
TOP = 200


class IndexBM25:
    def __init__(self, docs):
        """docs : liste ordonnée [(notation, Counter de lemmes)]."""
        self.notations = [n for n, _ in docs]
        self.tfs = [c for _, c in docs]
        self.N = len(docs)
        self.longueurs = [sum(c.values()) for c in self.tfs]
        self.avgdl = sum(self.longueurs) / self.N
        self.inv = {}
        for i, c in enumerate(self.tfs):
            for t, tf in c.items():
                self.inv.setdefault(t, []).append((i, tf))
        self.idf = {t: math.log(1 + (self.N - len(p) + 0.5) / (len(p) + 0.5)) for t, p in self.inv.items()}

    def classer(self, lemmes_texte, top=TOP):
        """[(notation, score, mots_apparies)] pour les `top` premières notations de score > 0, triées par score
        décroissant puis notation croissante."""
        requete = sorted(set(t for t in lemmes_texte if t in self.inv))
        acc = {}
        for t in requete:                       # ordre fixe : sommes reproductibles
            idf = self.idf[t]
            for i, tf in self.inv[t]:
                norme = tf + K1 * (1 - B + B * self.longueurs[i] / self.avgdl)
                acc[i] = acc.get(i, 0.0) + idf * tf * (K1 + 1) / norme
        cand = [(self.notations[i], s, i) for i, s in acc.items() if s > 0]
        cand.sort(key=lambda x: (-x[1], x[0]))
        res = []
        for n, s, i in cand[:top]:
            res.append((n, s, [t for t in requete if t in self.tfs[i]]))
        return res
