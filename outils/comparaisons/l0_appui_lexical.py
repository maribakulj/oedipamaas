"""L0 : appui lexical direct, sans raisonnement (protocole § 2.2 ; consigne du lot 1).

« Une notation est proposée quand un lemme de contenu du texte est égal au lemme d'un mot-clé Iconclass de la
notation, ou au noyau nominal de son libellé, dans la langue du texte. [...] Score : somme des IDF des lemmes
appariés (IDF calculé sur les libellés et mots-clés de l'univers, § 2.7). Pas de WordNet, pas de hiérarchie, pas de
négation. »

Lectures retenues (consigne du lot 1, à la lettre) :
- lemme d'un mot-clé : mot-clé d'un seul mot (un seul jeton hors ponctuation) = son lemme en minuscule ; mot-clé de
  plusieurs mots = lemme de son dernier jeton NOUN ou PROPN (aucun appui s'il n'en a pas) ;
- noyau nominal du libellé : lemme du premier jeton NOUN ou PROPN du libellé (aucun appui s'il n'en a pas) ; la
  mention « de tête » est lue « premier nom du libellé » (aucune analyse en dépendances) ;
- libellé et mots-clés dans la langue du texte : pas de libellé de repli anglais en L0 (le repli est une règle de L1,
  § 2.3) ;
- score : somme, sur les lemmes distincts du texte appariés, de IDF = ln(N / df), N = nombre de notations de
  l'univers, df = nombre de documents « libellé + mots-clés » (documents de L1a, § 2.3, augmentés des lemmes d'appui
  de L0) qui contiennent le lemme ;
- toutes les notations appariées sont émises (aucune coupure à 200 : la consigne ne la prévoit que pour L1).
"""
import math

from lemmes import UPOS_NOM, est_alphabetique


def lemme_mot_cle(jetons):
    """Lemme d'appui d'un mot-clé lemmatisé (liste de (lemme, upos)), ou None."""
    mots = [(l, u) for l, u in jetons if u != "PUNCT"]
    if not mots:
        return None
    if len(mots) == 1:
        l = mots[0][0].lower()
        return l if est_alphabetique(l) else None
    for l, u in reversed(mots):
        if u in UPOS_NOM:
            l = l.lower()
            return l if est_alphabetique(l) else None
    return None


def noyau_libelle(jetons):
    """Lemme du premier NOUN/PROPN du libellé lemmatisé, ou None."""
    for l, u in jetons:
        if u in UPOS_NOM:
            l = l.lower()
            if est_alphabetique(l):
                return l
    return None


class IndexL0:
    def __init__(self, appuis, docs_lemmes, notations):
        """appuis : notation -> {lemme: [sources triées]} ; docs_lemmes : notation -> ensemble de lemmes (document
        de L1a) ; notations : univers."""
        self.N = len(notations)
        df = {}
        for n in notations:
            for l in docs_lemmes.get(n, ()) | set(appuis.get(n, {})):
                df[l] = df.get(l, 0) + 1
        self.df = df
        self.inv = {}
        for n in notations:
            for l in appuis.get(n, {}):
                self.inv.setdefault(l, []).append(n)
        self.appuis = appuis

    def idf(self, lemme):
        return math.log(self.N / self.df[lemme])

    def proposer(self, lemmes_texte):
        """Renvoie la liste [(notation, score, details)] non triée."""
        acc = {}
        for l in sorted(set(lemmes_texte)):
            for n in self.inv.get(l, ()):
                acc.setdefault(n, []).append(l)
        res = []
        for n, ls in acc.items():
            score = 0.0
            for l in ls:
                score += self.idf(l)
            res.append((n, score, {"mots_apparies": ls,
                                   "appuis": {l: self.appuis[n][l] for l in ls}}))
        return res
