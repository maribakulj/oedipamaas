"""Oracle indépendant de NOYAU 0.4, tranche 1 (docs/NOYAU_0_4.md, avec docs/NOYAU.md, 0.3, pour tout ce que ce texte
ne modifie pas).

Écrit d'après ces deux documents seuls : aucun fichier Prolog du noyau (oedipamaas/socle/*.pl) ni de K
(oedipamaas/k/*.pl) n'a été lu, et aucune branche des agents qui implémentent 0.4. Les seules données lues sont
`tests/plunit/donnees_noyau04/cas_0_4.pl` (par swipl comme simple lecteur de termes : voir `charger_donnees`) et
l'oracle 0.3 (`oracle_noyau.py`), dont ce module réutilise le graphe, les états des appuis, la bonne forme des
requêtes, les contraintes (noms, distinctions, nombres : « inchangés en tranche 1 ») et la valeur de Belnap.

Le mode 0.3 est `oracle_noyau.py` lui-même, laissé tel quel ; `solutions_classees(..., version="0.3")` y renvoie.
Le mode 0.4 est ce module. Ce qui change, par section du contrat :
  § 1.1 / 1.2   K04 : `sens(L,Cat,Mot,N)`, `concept/1`, `sous/2`, `inclus/2`, `exhaustif/1`, `fondement/2` ; un fait est
                certain si son fondement est `attestee` ou `postulat` ;
  § 3.1         `Sens`, `Noeuds` (repli `mot(L,W)`), chemins canoniques (Dijkstra sur (faits non certains, longueur,
                ordre standard)) ;
  § 3.2         R1 (couverture) / R2 (lecture supposée), hypothèses `hyp(Nature, Contenu)` ;
  § 3.3         les trois classes de négation (certaine, possible par lecture, possible par connaissance) ;
  corr. 9       (« Corrections de l'orchestrateur après l'audit de sûreté », point 9 ; § 1.4, § 3.1 à 3.3) : la primitive
                `K:retenu(L,Cat,Mot)` ; le repli `mot(L,W)` d'un mot retenu n'est pas exhaustif : `sens_inventorie` en R1,
                une négation qui le touche est au mieux possible par lecture ; un K sans `retenu` vaut retenu vide ;
  corr. 13      (§ 3.1 à 3.3, D20) : la primitive `K:lexique_partiel(L)` : dans la langue L, un mot sans `sens/4` peut avoir des
                sens dans des ressources hors du périmètre du K ; son repli `mot(L,W)` est traité comme celui d'un mot retenu sans
                sens visible (`sens_inventorie` en R1 ; une négation qui le touche est au plus possible par lecture) ; un K sans
                `lexique_partiel` vaut lexique_partiel vide (D20 inchangé : `K04.repli_non_exhaustif`) ;
  corr. 11      l'ordre des preuves d'un résultat : l'ordre standard des termes `preuve/6` (`cle_standard`, `Vue04.preuves`) ;
  corr. 12      les faits d'un chemin forment un ensemble : sens(LT,Cat,W,S0) et sens(LQ,Cat,T,Sn) ne font qu'un fait quand le
                type a le même mot et la même langue que l'assertion et que S0 = Sn (`chemin_canon`) ;
  corr. 7, 8    INC-4 lu au sens du § 3.3 (négations non établies recalculées, prémisses des contraintes comprises) ;
  § 2           INC-1 à INC-4 ; § 3.4 statuts (tableau de 0.3 inchangé) ;
  § 6 (tranche 2, `tranche=2`, classe `Ctx2` et K04 avec individus) : `designe`, `alias` (clos), `distincts`,
                `exhaustif(designe)` ; `nom(X, Ks)` atome d'identité (R1, R2, « par la clé ») ; la négation d'un nom (D24) ; la
                distinction documentaire certaine ; `distincts(X,Y)` ; INC-5, INC-6 ; INV-K5 ; B4 (INC-4 étendue : les faits
                des hypothèses `connaissance(…)` d'une preuve tenus pour certains, K reste conforme à INV-K5 : `Ctx2.inc4_viole`). Le § 6 a été arbitré le 14/12
                (« Arbitrage de la tranche 2 » de NOYAU_0_4.md) : l'oracle n'a plus de variante de lecture ; ce qu'il
                suppose encore est noté « LECTURE ».

Campagne A, lot A3 (SPEC_CAMPAGNE_A.md, § 4.1 ; section 7 de ce module) : les extensions de l'oracle O1, toutes des interrupteurs ou des
calculs de DIAGNOSTIC qui ne changent pas le comportement par défaut : INC-6^arête (`vue(..., inc6="arete")`), le critère A simulé
(`choix="deux_phases"`), la recherche exhaustive d'une combinaison sans hypothèse, K⁻, les postulats employés par une preuve (AFF-1), les
réfutations et leurs fondements, l'export d'une ligne JSON par cas (`analyser`, `exporter_jsonl`). Un cas hors du contrat lève `HorsContrat`.
Les lectures que la spécification ne tranche pas sont notées « L-A3-n » dans la section 7.

Termes. Un terme Prolog est : un entier, un atome (str), un composé (tuple `(nom, arg, ...)`), une liste (`Liste`).
L'ordre standard de Prolog (`ko`) est : Var < Nombre < Atome < Chaîne < Composé ; les nombres par valeur, les
atomes par point de code, les composés par arité, puis nom, puis arguments de gauche à droite. Les nœuds manipulés
sont des entiers, des atomes, `('mot', L, W)` et `('ouvert', Id)`. LECTURE : `[]` se range avec les atomes, sous le
texte `[]` ; il n'est jamais comparé qu'entre listes de même longueur, où il n'intervient pas.
"""

from __future__ import annotations

import ast
import copy
import heapq
import itertools
import os
import random
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field
from typing import Optional

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import oracle_noyau as O  # noqa: E402

DEPOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CAS_0_4 = f"{DEPOT}/tests/plunit/donnees_noyau04/cas_0_4.pl"

# ---------------------------------------------------------------------------------------------------------
# 0. Les termes, et l'ordre standard de Prolog
# ---------------------------------------------------------------------------------------------------------


class Liste(tuple):
    """Une liste Prolog (pour la distinguer d'un composé, qui est un tuple `(nom, arg, ...)`)."""
    __slots__ = ()

    def __eq__(self, autre):
        return isinstance(autre, Liste) and tuple.__eq__(self, autre)

    def __ne__(self, autre):
        return not self.__eq__(autre)

    __hash__ = tuple.__hash__


def ko(t):
    """Clé de l'ordre standard des termes de Prolog (voir l'en-tête)."""
    if isinstance(t, bool):
        raise TypeError(t)
    if isinstance(t, int):
        return (1, t)
    if isinstance(t, str):
        return (3, t)
    if isinstance(t, Liste):
        if not t:
            return (3, "[]")
        return (5, 2, "[|]", ko(t[0]), ko(Liste(t[1:])))
    if isinstance(t, tuple):
        return (5, len(t) - 1, t[0]) + tuple(ko(a) for a in t[1:])
    raise TypeError(t)


class Chaine(str):
    """Une chaîne Prolog (type « string » de SWI-Prolog), à ne pas confondre avec un atome (`str`)."""
    __slots__ = ()


class Var:
    """Une variable Prolog non liée, pour l'ordre standard ; deux variables se comparent par leur numéro de création."""
    __slots__ = ("n",)
    _compteur = itertools.count()

    def __init__(self):
        self.n = next(Var._compteur)


def cle_standard(t):
    """Point 11 (docs/NOYAU_0_4.md, « Corrections », § 3.4, § 9) : la clé de l'ordre standard des termes de SWI-Prolog
    (compare/3, msort/2, sort/2), pour ordonner les termes `preuve/6` d'un résultat. Termes : entier ou flottant, `Var`,
    atome (`str`), `Chaine`, composé (tuple `(nom, arg, ...)`), liste (`Liste`, composé `'[|]'/2`, `[]` à part).
    Règles de la documentation de SWI-Prolog (section « Standard Order of Terms ») :
      - les nombres se comparent par valeur ; à valeur égale, le flottant précède l'entier ;
      - les atomes se comparent alphabétiquement, par point de code (l'ordre de `str` de Python) ;
      - un composé se compare par arité, puis par nom (comme un atome), puis par arguments de gauche à droite.
    LECTURE (mesurée contre `swipl` 11.0.0, test_ordre_standard_contre_swipl) : la documentation range « Var < Nombre <
    Atome < Chaîne < Composé » ; ce SWI-Prolog range les chaînes AVANT les atomes (Var < Nombre < Chaîne < [] < Atome <
    Composé), et `[]`, qui n'est pas un atome, avant tous les atomes (même avant '', mais après toute chaîne). C'est
    l'ordre mesuré que reproduit cette clé : c'est celui du moteur. Les termes des preuves n'ont ni chaîne ni flottant."""
    if isinstance(t, bool):
        raise TypeError(t)
    if isinstance(t, Var):
        return (0, t.n)
    if isinstance(t, (int, float)):
        return (1, t, 0 if isinstance(t, float) else 1)
    if isinstance(t, Chaine):
        return (2, str(t))
    if isinstance(t, str):
        return (4, t)
    if isinstance(t, Liste):
        if not t:
            return (3,)
        return (5, 2, "[|]", cle_standard(t[0]), cle_standard(Liste(t[1:])))
    if isinstance(t, tuple):
        return (5, len(t) - 1, t[0]) + tuple(cle_standard(a) for a in t[1:])
    raise TypeError(t)


def trier_standard(termes) -> list:
    """`msort/2` : les termes dans l'ordre standard, doublons gardés (tri stable)."""
    return sorted(termes, key=cle_standard)


def triee(termes) -> tuple:
    """Les termes distincts, dans l'ordre standard (sort/2)."""
    return tuple(sorted(set(termes), key=ko))


def pl(t) -> str:
    """Un terme en texte Prolog (pour l'export et les messages)."""
    if isinstance(t, int):
        return str(t)
    if isinstance(t, str):
        return O.pl_atome(t)
    if isinstance(t, Liste):
        return "[" + ", ".join(pl(x) for x in t) + "]"
    if isinstance(t, tuple):
        return f"{O.pl_atome(t[0])}({', '.join(pl(x) for x in t[1:])})"
    raise TypeError(t)


# ---------------------------------------------------------------------------------------------------------
# 1. K 0.4 (§ 1.1 à 1.4)
# ---------------------------------------------------------------------------------------------------------

CATEGORIES = ("n", "v", "a", "r")
# LECTURE (AMBIGUITES04, categorie) : la catégorie de chaque atome n'est pas dite. Par défaut celle de la nature du mot
# (nom commun, verbe, adjectif/propriété, relation) ; les K générés portent les mêmes faits pour les quatre.
CAT_ATOME = {"type": "n", "genre": "n", "propriete": "a", "evenement": "v", "relation": "r"}

CERTAINS = ("attestee", "postulat")


class ErreurK(Exception):
    """§ 1.2 : `fondement_absent(Fait)` : jamais un repli."""


class KInvalide(ErreurK):
    """§ 6, INV-K5 (et INV-K1, INV-X1 pour les faits d'individus) : le K viole un invariant que le compilateur refuse. L'oracle le
    signale (`vue(..., tranche=2)` lève cette erreur) : il ne raisonne pas dessus."""


class HorsContrat(ErreurK):
    """Campagne A, lot A3 (SPEC_CAMPAGNE_A, § 4.1) : « tout repli silencieux est interdit : un cas hors du contrat lève une erreur
    nommée ». Levée pour une option ou un cas que le contrat ne définit pas (un interrupteur de diagnostic inconnu, une règle de choix
    inconnue, une analyse demandée hors de la tranche 2)."""


class K04:
    """Un module de connaissances 0.4.

    sens        : faits (L, Cat, Mot, N)
    sous        : paires (A, B) visibles, y compris celles de `inclus` (INV-K2)
    inclus      : paires (A, B)
    exhaustif   : triplets (L, Cat, Mot)
    fond        : {fait: fondement}, un fait étant ('sens',L,Cat,W,N) | ('sous',A,B) | ('inclus',A,B) |
                  ('exhaustif',('sens',L,Cat,W)) ; un fondement ('attestee', Prov) | ('postulat', Id, Prov) |
                  ('hypothese', Nature, Prov, Conditions)
    retenu      : triplets (L, Cat, Mot) (K:retenu/3, corr. 9) : des sens du mot existent dans les ressources, non visibles
                  dans ce mode. Vide en `complet`, et par défaut (un K sans `retenu` vaut retenu vide).
    lexique_partiel : les langues L (K:lexique_partiel/1, corr. 13) dans lesquelles un mot sans `sens/4` peut avoir des sens
                  dans des ressources hors du périmètre de K. Vide par défaut (un K sans `lexique_partiel` vaut vide).
    concepts    : les nœuds de la hiérarchie (K:concept/1)
    noms        : O.Connaissances pour les noms (cles, alias, distincts_documentes : inchangés en tranche 1) ;
                  None : cle_de_nom = majuscules, aucun alias ni distinction documentaire.
    """

    def __init__(self, sens, sous, inclus, exhaustif, fond, concepts, noms=None, perimetre="essai",
                 version="oracle_04", mode="complet", nom="k04", retenu=(), lexique_partiel=(),
                 ind_designe=(), ind_alias=(), ind_distincts=(), ind_exh=(), cles_table=None, ind_retenu=()):
        self.ind_designe = frozenset(ind_designe)       # tranche 2 (§ 6) : faits designe(L, Cle, I), triplets (L, Cle, I)
        self.ind_alias = frozenset(ind_alias)           # alias(I1, I2) : paires (I1, I2), NON closes (le noyau les clôt, D33)
        self.ind_distincts = frozenset(ind_distincts)   # distincts(I1, I2, Src) : triplets
        self.ind_exh = frozenset(ind_exh)               # exhaustif(designe(L, Cle)) : paires (L, Cle)
        self.ind_retenu = frozenset(ind_retenu)         # § 6, INV-K4 étendu : les (L, Cle) dont un `designe` est retiré (attestees_seules)
        self.cles_table = dict(cles_table or {})        # cle_de_nom(Nom, Cle) du harnais : la table, sinon les majuscules
        self.sens = frozenset(sens)
        self.retenu = frozenset(retenu)
        self.lexique_partiel = frozenset(lexique_partiel)
        self.sous = frozenset(sous)
        self.inclus = frozenset(inclus)
        self.exhaustif = frozenset(exhaustif)
        self.fond = dict(fond)
        self.concepts = frozenset(concepts)
        self.noms = noms
        self.perimetre, self.version, self.mode, self.nom = perimetre, version, mode, nom
        self._init_index()

    # --- index ---------------------------------------------------------------------------------------------
    def _init_index(self):
        self._idx = {}
        for (L, c, w, n) in self.sens:
            self._idx.setdefault((L, c, w), set()).add(n)
        self._dom = {}
        for (L, c, i) in self.ind_designe:
            self._dom.setdefault((L, c), set()).add(i)
        self.succ_sous, self.succ_inclus = {}, {}
        for (a, b) in sorted(self.sous, key=lambda p: (ko(p[0]), ko(p[1]))):
            fait = ("inclus", a, b) if (a, b) in self.inclus else ("sous", a, b)
            self.succ_sous.setdefault(a, []).append((b, fait))
        for (a, b) in sorted(self.inclus, key=lambda p: (ko(p[0]), ko(p[1]))):
            self.succ_inclus.setdefault(a, []).append((b, ("inclus", a, b)))
        self._caches = {}

    def _cache(self, nom) -> dict:
        return self._caches.setdefault(nom, {})

    # --- fondements ----------------------------------------------------------------------------------------
    def fondement(self, fait):
        try:
            return self.fond[fait]
        except KeyError:
            raise ErreurK(("fondement_absent", fait)) from None

    def certain(self, fait) -> bool:
        """§ 1.2 : un fait est certain si son fondement est `attestee/1` ou `postulat/2`."""
        return self.fondement(fait)[0] in CERTAINS

    def est_fait(self, fait) -> bool:
        return fait in self.fond

    def hyp_connaissance(self, fait):
        """§ 2 : `hyp(Nature, connaissance(Fait, Provenance, Conditions))`, Nature celle de K:fondement."""
        f = self.fondement(fait)
        assert f[0] == "hypothese", f
        return ("hyp", f[1], ("connaissance", fait, f[2], f[3]))

    # --- sens et nœuds (§ 3.1) -----------------------------------------------------------------------------
    def repli(self, L, cat, w) -> bool:
        return not self._idx.get((L, cat, w))

    def est_retenu(self, L, cat, w) -> bool:
        """K:retenu(L,Cat,Mot) (corr. 9, § 1.4) : le repli `mot(L,W)` de ce mot n'est pas exhaustif."""
        return (L, cat, w) in self.retenu

    def est_lexique_partiel(self, L) -> bool:
        """K:lexique_partiel(L) (corr. 13, § 3.1 à 3.3) : dans la langue L, un mot sans `sens/4` peut avoir des sens dans des
        ressources hors du périmètre de K."""
        return L in self.lexique_partiel

    def repli_non_exhaustif(self, L, cat, w) -> bool:
        """Le repli `mot(L,W)` de (L,Cat,W) n'est pas un inventaire exhaustif : le mot est sans `sens/4` et il est retenu
        (corr. 9), ou sa langue est déclarée `lexique_partiel` (corr. 13 : « traité comme celui d'un mot retenu sans sens
        visible »)."""
        return self.repli(L, cat, w) and (self.est_retenu(L, cat, w) or self.est_lexique_partiel(L))

    def repli_exhaustif(self, L, cat, w) -> bool:
        """Le repli D20 `mot(L,W)` d'un mot absent de toute ressource, certainement exhaustif (§ 3.1, § 3.3) ; jamais celui
        d'un mot retenu (corr. 9) ni d'un mot d'une langue `lexique_partiel` (corr. 13)."""
        return self.repli(L, cat, w) and not self.repli_non_exhaustif(L, cat, w)

    def inventaire_certain(self, L, cat, w) -> bool:
        """L'inventaire de (L,Cat,W) est certainement exhaustif : un `exhaustif` certain, ou un repli D20 de mot non retenu."""
        return self.repli_exhaustif(L, cat, w) or self.exh_certain(L, cat, w)

    def sens_ou_mot(self, L, cat, w) -> frozenset:
        """Sens(L, Cat, W) : {N : K:sens(L,Cat,W,N)} s'il est non vide, sinon {mot(L, W)} (D20, dans la langue)."""
        s = self._idx.get((L, cat, w))
        return frozenset(s) if s else frozenset({("mot", L, w)})

    def noeuds(self, L, cat, T) -> frozenset:
        """Noeuds(L, Cat, T) : {T} si K:concept(T), sinon Sens(L, Cat, T). `('noeud', N)` : le nœud N lui-même (le type
        « au sens N » d'une lecture, § 2 INC-2)."""
        if isinstance(T, tuple) and T and T[0] == "noeud":
            return frozenset({T[1]})
        if T in self.concepts:
            return frozenset({T})
        return self.sens_ou_mot(L, cat, T)

    def exh_certain(self, L, cat, w) -> bool:
        f = ("exhaustif", ("sens", L, cat, w))
        return f in self.fond and self.certain(f)

    def sens_certain(self, L, cat, w, n) -> bool:
        """Le fait sens(L,Cat,W,N), s'il en est un (sinon : pas de fait, vrai)."""
        f = ("sens", L, cat, w, n)
        return f not in self.fond or self.certain(f)

    # --- atteignabilité par `inclus` -----------------------------------------------------------------------
    def atteint(self, n, certains: bool) -> frozenset:
        """Les nœuds atteints depuis n (n compris) par des pas `inclus` (certains seulement si `certains`)."""
        cache = self._cache("atteint")
        cle = (n, certains)
        if cle not in cache:
            vus, pile = {n}, [n]
            while pile:
                x = pile.pop()
                for b, f in self.succ_inclus.get(x, ()):
                    if certains and not self.certain(f):
                        continue
                    if b not in vus:
                        vus.add(b)
                        pile.append(b)
            cache[cle] = frozenset(vus)
        return cache[cle]

    # --- chemins canoniques (§ 3.1) ------------------------------------------------------------------------
    def chemin_canon(self, s0, LQ, cat, T, LT=None, W=None):
        """Le chemin canonique de s0 vers les nœuds de T (langue LQ) : le plus petit, dans l'ordre (nombre de faits
        non certains, longueur, ordre standard de la liste des nœuds), des chemins simples [s0, ..., Sn] par les pas K:sous
        avec Sn dans Noeuds(LQ,Cat,T). Dijkstra sur ces étiquettes : l'ordre est préservé par prolongement.
        § 3.1 + corr. 12 : les faits d'un chemin forment un ENSEMBLE : les pas (nommés `inclus` si K:inclus, sinon `sous`),
        sens(LT,Cat,W,S0) et sens(LQ,Cat,T,Sn) quand ce sont des faits de K. Si le type T a le même mot et la même langue
        que l'assertion (LT = LQ, W = T) et que S0 = Sn, ces deux faits n'en font qu'un : il compte une fois, et le chemin
        canonique est [S0]. Le fait sens(LT,Cat,W,s0) (donné par LT et W ; omis : aucun) s'ajoute à tout chemin de s0 : il
        ne départage que par cette identification, car les pas ne le contiennent pas (l'ordre reste préservé par
        prolongement : la partie d'étiquette qui dépend de l'extrémité Sn est calculée après la recherche).
        Rend (chemin: tuple de nœuds, pas: tuple de faits, fait_final: fait ou None), ou None."""
        cache = self._cache("canon")
        cle = (s0, LQ, cat, T, LT, W)
        if cle in cache:
            return cache[cle]
        cibles = self.noeuds(LQ, cat, T)
        f0 = ("sens", LT, cat, W, s0) if LT is not None and ("sens", LT, cat, W, s0) in self.fond else None
        regles = {}
        tas = [(0, 1, (ko(s0),), (s0,), ())]
        while tas:
            nc, ln, cles, chemin, pas = heapq.heappop(tas)
            n = chemin[-1]
            if n in regles:
                continue
            regles[n] = (nc, ln, cles, chemin, pas)
            for b, f in self.succ_sous.get(n, ()):
                if b in regles:
                    continue
                heapq.heappush(tas, (nc + (0 if self.certain(f) else 1), ln + 1, cles + (ko(b),), chemin + (b,),
                                     pas + (f,)))
        meilleur = None
        for t in cibles:
            if t not in regles:
                continue
            nc, ln, cles, chemin, pas = regles[t]
            fin = ("sens", LQ, cat, T, t)
            fin = fin if fin in self.fond else None
            ensemble = {f for f in (f0, fin) if f is not None}              # corr. 12 : un ensemble de faits
            etiquette = (nc + sum(1 for f in ensemble if not self.certain(f)), ln, cles)
            if meilleur is None or etiquette < meilleur[0]:
                meilleur = (etiquette, chemin, pas, fin)
        resultat = None if meilleur is None else (meilleur[1], meilleur[2], meilleur[3])
        cache[cle] = resultat
        return resultat

    # --- la négation (§ 3.3) -------------------------------------------------------------------------------
    def classer_negation(self, LA, cat, T, LT, W2):
        """Classe la négation d'une assertion de mot W2 (langue LT) pour l'atome de type T (langue LA) :
          ('certaine',) | ('lecture',) | ('connaissance', Faits) | None.
        § 3.3 : certaine si T est un nœud, ou exhaustif(sens(LA,Cat,T)) certain, ou T un repli ; idem pour W2 ; chaque fait
        `sens` de Noeuds(LA,Cat,T) et de Sens(LT,Cat,W2) est certain ; et chaque couple (n, s) est relié par des pas `inclus`
        certains (ou n = s). Possible par lecture : sinon, un couple relié par des pas `inclus` certains, ses faits de sens
        certains. Possible par connaissance seulement : sinon, un couple relié par des faits quelconques ; Faits est
        l'ensemble trié des faits non certains φ tels qu'un couple soit relié par un chemin passant par φ (accessibilité :
        indépendante du chemin).
        Corr. 9 (§ 1.4, § 3.3) : le repli `mot/2` d'un mot retenu (`K:retenu/3`) n'est pas exhaustif : une négation qui le
        touche n'est pas certaine ; elle est possible par lecture (`negation_autre_sens`) quand elle serait certaine si le
        repli était exhaustif ; les autres classes sont inchangées ; aucune hypothèse de connaissance n'apparaît."""
        cache = self._cache("neg")
        cle = (LA, cat, T, LT, W2)
        if cle in cache:
            return cache[cle]
        N = sorted(self.noeuds(LA, cat, T), key=ko)
        S = sorted(self.sens_ou_mot(LT, cat, W2), key=ko)
        est_noeud = (isinstance(T, tuple) and T and T[0] == "noeud") or T in self.concepts
        # corr. 9 : le repli d'un mot retenu compte ici comme exhaustif ; si la négation est alors certaine, elle est dégradée
        # en « possible par lecture » (ci-dessous), car elle n'est pas certaine
        cond_T = est_noeud or self.repli(LA, cat, T) or self.exh_certain(LA, cat, T)
        cond_W = self.repli(LT, cat, W2) or self.exh_certain(LT, cat, W2)
        # corr. 13 : de même pour le repli d'un mot sans `sens/4` d'une langue `lexique_partiel`
        touche_retenu = (not est_noeud and self.repli_non_exhaustif(LA, cat, T)) or self.repli_non_exhaustif(LT, cat, W2)
        ok_n = {n: self.sens_certain(LA, cat, T, n) for n in N}
        ok_s = {s: self.sens_certain(LT, cat, W2, s) for s in S}
        rel_c = {(n, s): s in self.atteint(n, True) for n in N for s in S}
        if cond_T and cond_W and all(ok_n.values()) and all(ok_s.values()) and all(rel_c.values()):
            res = ("lecture",) if touche_retenu else ("certaine",)
        elif any(rel_c[(n, s)] and ok_n[n] and ok_s[s] for n in N for s in S):
            res = ("lecture",)
        else:
            rel_q = [(n, s) for n in N for s in S if s in self.atteint(n, False)]
            if not rel_q:
                res = None
            else:
                faits = set()
                for n in N:
                    if not ok_n[n] and any(s in self.atteint(n, False) for s in S):
                        faits.add(("sens", LA, cat, T, n))
                for s in S:
                    if not ok_s[s] and any(s in self.atteint(n, False) for n in N):
                        faits.add(("sens", LT, cat, W2, s))
                for a, voisins in self.succ_inclus.items():
                    for b, f in voisins:
                        if self.certain(f):
                            continue
                        if any(a in self.atteint(n, False) and s in self.atteint(b, False) for n in N for s in S):
                            faits.add(f)
                res = ("connaissance", triee(faits))
        cache[cle] = res
        return res

    def nature_negation_non_etablie(self, faits) -> str:
        """§ 2 : `connaissance_contestee` si l'un des Faits l'est, sinon `connaissance_non_attestee`."""
        if any(self.fondement(f)[0] == "hypothese" and self.fondement(f)[1] == "connaissance_contestee" for f in faits):
            return "connaissance_contestee"
        return "connaissance_non_attestee"

    # --- noms (tranche 1 : inchangés) ----------------------------------------------------------------------
    def cle_de_nom(self, nom):
        if self.noms is None:
            return self.cles_table.get(nom, nom.upper())
        return self.noms.cle_de_nom(nom)

    def alias_eq(self, a, b) -> bool:
        return a == b if self.noms is None else self.noms.alias_eq(a, b)

    @property
    def distincts_documentes(self):
        return frozenset() if self.noms is None else self.noms.distincts_documentes

    # --- variantes de K ------------------------------------------------------------------------------------
    def avec_certains(self, faits):
        """INC-4 : K où les faits donnés sont tenus pour certains (leur fondement devient `attestee`)."""
        cle = frozenset(faits)
        cache = self._cache("avec_certains")
        if cle not in cache:
            k = copy.copy(self)
            k.fond = dict(self.fond)
            for f in cle:
                k.fond[f] = ("attestee", ("prov", "suppose"))
            k._caches = {}
            cache[cle] = k
        return cache[cle]

    def prive_des_non_certains(self):
        """§ 8 (iii) : K privé de ses faits non certains (suppression simple)."""
        gardes = {f for f in self.fond if self.fond[f][0] in CERTAINS}
        return self._restreint(gardes, "sans_non_certains")

    def attestees_seules(self, sens_attestes_gardes: bool = True):
        """`sens_attestes_gardes=False` rend la dérivation du point 9 seul (un mot retenu perd tous ses sens) : elle ne sert
        qu'à mesurer ce que le point 10 change (`couverture_point_10`) et à injecter le défaut d'un test ; le contrat est
        `True`.
        § 1.4 et corr. 10 (INV-K4), mode `attestees_seules` (celui du harnais) : les faits non certains retirés. Un
        (L,Cat,W) dont un fait sens est retiré (non attesté, contesté ou ouvert) est un mot retenu, par langue (E1) : il
        garde ses sens certains (attestés ou fondés par un postulat), perd tout `exhaustif`, et est déclaré `retenu/3`.
        Sans `exhaustif`, les règles du § 3.2 (`sens_inventorie`) et du § 3.3 (jamais certaine) suffisent ; seul un mot
        retenu sans aucun sens visible prend le repli `mot(L,W)` non exhaustif (corr. 9). Un inclus retiré retire son sous."""
        retires = {f for f in self.fond if self.fond[f][0] not in CERTAINS}
        mots = {(f[1], f[2], f[3]) for f in retires if f[0] == "sens"}
        # § 6 (mode `attestees_seules`, INV-K4 étendu) : une clé (L, Cle) dont un `designe` est retiré garde ses `designe` certains et
        # n'a aucun `exhaustif(designe(L, Cle))` visible
        cles_retirees = {(f[1], f[2]) for f in retires if f[0] == "designe"}
        gardes = set()
        for f in self.fond:
            if f in retires:
                continue
            if f[0] == "exhaustif" and f[1][0] == "designe" and (f[1][1], f[1][2]) in cles_retirees:
                continue
            if f[0] == "exhaustif" and f[1][0] == "sens" and (f[1][1], f[1][2], f[1][3]) in mots:     # corr. 10 : un mot retenu n'a aucun exhaustif
                continue
            if not sens_attestes_gardes and f[0] == "sens" and (f[1], f[2], f[3]) in mots:
                continue
            gardes.add(f)
        return self._restreint(gardes, "attestees_seules", retenu=mots, ind_retenu=cles_retirees)

    def _restreint(self, gardes, mode, retenu=(), ind_retenu=()):
        sens = {(f[1], f[2], f[3], f[4]) for f in gardes if f[0] == "sens"}
        inclus = {(f[1], f[2]) for f in gardes if f[0] == "inclus"}
        sous = {(f[1], f[2]) for f in gardes if f[0] == "sous"} | inclus
        exh = {(f[1][1], f[1][2], f[1][3]) for f in gardes if f[0] == "exhaustif" and f[1][0] == "sens"}
        concepts = {n for (_, _, _, n) in sens} | {x for p in sous for x in p}
        return K04(sens, sous, inclus, exh, {f: self.fond[f] for f in gardes}, concepts & (self.concepts | concepts),
                   self.noms, self.perimetre, self.version, mode, self.nom, retenu, self.lexique_partiel,
                   ind_designe={tuple(f[1:]) for f in gardes if f[0] == "designe"},
                   ind_alias={tuple(f[1:]) for f in gardes if f[0] == "alias"},
                   ind_distincts={tuple(f[1:]) for f in gardes if f[0] == "distincts"},
                   ind_exh={tuple(f[1][1:]) for f in gardes if f[0] == "exhaustif" and f[1][0] == "designe"},
                   cles_table=self.cles_table, ind_retenu=ind_retenu)

    def avec_lexique_partiel(self, langues):
        """Le même K, qui déclare `lexique_partiel(L)` pour chaque L de `langues` (corr. 13), sans autre changement."""
        k = copy.copy(self)
        k.lexique_partiel = frozenset(langues)
        k._caches = {}
        return k

    def avec_individus(self, faits: dict, cles_table=None):
        """Le même K plus des faits d'individus (tranche 2) : `faits` = {fait: fondement}, un fait étant ('designe',L,C,I) |
        ('alias',I1,I2) | ('distincts',I1,I2,Src) | ('exhaustif',('designe',L,C))."""
        k = copy.copy(self)
        k.fond = dict(self.fond)
        k.fond.update(faits)
        k.ind_designe = self.ind_designe | {tuple(f[1:]) for f in faits if f[0] == "designe"}
        k.ind_alias = self.ind_alias | {tuple(f[1:]) for f in faits if f[0] == "alias"}
        k.ind_distincts = self.ind_distincts | {tuple(f[1:]) for f in faits if f[0] == "distincts"}
        k.ind_exh = self.ind_exh | {tuple(f[1][1:]) for f in faits if f[0] == "exhaustif" and f[1][0] == "designe"}
        k.cles_table = dict(cles_table if cles_table is not None else self.cles_table)
        k._init_index()
        return k

    def valider(self) -> list:
        """§ 1.3 : INV-X1, INV-K1, INV-K2, INV-K3 (INV-X2 est vrai par construction : l'inventaire est compilé) ; corr. 9 :
        un mot retenu n'a aucun `exhaustif/1` et ses `sens/4` visibles sont certains (INV-K4, corr. 10)."""
        erreurs = []
        for f in (("sens", *s) for s in self.sens):
            if f not in self.fond:
                erreurs.append(("fondement_absent", f))
        for (a, b) in self.sous:
            f = ("inclus", a, b) if (a, b) in self.inclus else ("sous", a, b)
            if f not in self.fond:
                erreurs.append(("fondement_absent", f))
        for (a, b) in self.inclus:
            if (a, b) not in self.sous:
                erreurs.append(("INV-K2", a, b))
        for (L, c, w) in self.retenu:                                # INV-K4 (corr. 10) : ni exhaustif, sens visibles certains
            if (L, c, w) in self.exhaustif:
                erreurs.append(("retenu_avec_exhaustif", L, c, w))   # INV-K4
            for n in self._idx.get((L, c, w), ()):
                if ("sens", L, c, w, n) in self.fond and not self.certain(("sens", L, c, w, n)):
                    erreurs.append(("retenu_avec_sens", L, c, w))      # INV-K4 : un sens visible non certain
        for (L, c, w) in self.exhaustif:
            f = ("exhaustif", ("sens", L, c, w))
            if f not in self.fond:
                erreurs.append(("fondement_absent", f))
            elif self.fond[f][0] == "attestee":
                if any(self.fond[("sens", L, c, w, n)][0] != "attestee" for n in self._idx.get((L, c, w), ())):
                    erreurs.append(("INV-X1", f))
        mots = {w for (_, _, w, _) in self.sens}
        for n in self.concepts:
            if isinstance(n, str) and n in mots:
                erreurs.append(("INV-K3", n))
        return erreurs + self.valider_individus()

    # --- tranche 2 : individus (§ 6) -----------------------------------------------------------------------
    def valider_individus(self) -> list:
        """§ 1.2 (INV-K1 : un fait visible a un fondement), § 1.3 (INV-X1 : un `exhaustif` attesté n'a que des membres attestés,
        précision 6) et § 6 (INV-K5 : aucun alias certain entre deux individus certainement distincts) pour les faits d'individus.
        Un K qui viole l'un d'eux est refusé par le compilateur : l'oracle ne raisonne pas dessus (`KInvalide`, `vue`)."""
        erreurs = []
        faits = ([("designe", *t) for t in self.ind_designe] + [("alias", *t) for t in self.ind_alias]
                 + [("distincts", *t) for t in self.ind_distincts]
                 + [("exhaustif", ("designe", *t)) for t in self.ind_exh])
        for f in faits:
            if f not in self.fond:
                erreurs.append(("fondement_absent", f))
        for (L, c) in self.ind_exh:
            f = ("exhaustif", ("designe", L, c))
            if f in self.fond and self.fond[f][0] == "attestee":
                # le témoin de l'erreur `k_invalide(inv_x1(L, Cle, I))` des moteurs (§ 6) : (L, Cle, I), I un `designe` visible de (L, Cle)
                # dont le fondement n'est pas `attestee` ; un erreur par membre, dans l'ordre standard des termes (le premier est le témoin)
                for i in sorted(self._dom.get((L, c), ()), key=ko):
                    if self.fond[("designe", L, c, i)][0] != "attestee":
                        erreurs.append(("INV-X1", L, c, i))
        for (L, c) in self.ind_retenu:                              # INV-K4 étendu (§ 6) : ni exhaustif, designe visibles certains
            if (L, c) in self.ind_exh:
                erreurs.append(("retenu_avec_exhaustif", L, c))
            if any(not self.certain(("designe", L, c, i)) for i in self._dom.get((L, c), ()) if ("designe", L, c, i) in self.fond):
                erreurs.append(("retenu_avec_designe", L, c))
        return erreurs + self.inv_k5_violes()

    def inv_k5_violes(self) -> list:
        """§ 6, INV-K5 : « aucun alias certain entre deux individus certainement distincts ». Rend les `("INV-K5", a, b, src)` : un fait
        `distincts(a, b, src)` certain dont les deux individus sont dans une même classe d'alias certains (`alias` clos par le noyau,
        D33 : réflexif, symétrique, transitif ; les distinctions se lisent dans les deux sens). Contrôle de K (`valider_individus`) et,
        pour B4, de K où l'on tient pour certains les faits des hypothèses `connaissance(…)` d'une preuve (`Ctx2.inc4_viole`)."""
        cache = self._cache("inv_k5")
        if "v" not in cache:
            cache["v"] = [("INV-K5", a, b, src) for (a, b, src) in sorted(self.ind_distincts, key=ko)
                          if ("distincts", a, b, src) in self.fond and self.certain(("distincts", a, b, src))
                          and b in self.comp_alias(a, True)]
        return list(cache["v"])

    def dom(self, L, cle) -> frozenset:
        """Dom(L, Cle) = {I : K:designe(L, Cle, I)} (§ 6), les faits visibles."""
        return frozenset(self._dom.get((L, cle), ()))

    def exh_designe_certain(self, L, cle) -> bool:
        """`exhaustif(designe(L, Cle))` existe et son fondement est certain (§ 1.2)."""
        f = ("exhaustif", ("designe", L, cle))
        return f in self.fond and self.certain(f)

    def dom_certain(self, L, cle) -> bool:
        """« Certainement exhaustif non vide » (§ 6, négation d'un nom : « Dom(LT, C') et Dom(L, Kq) sont certainement exhaustifs et
        non vides, que leurs faits `designe` sont certains ») : Dom(L, Cle) est non vide, son `exhaustif` est certain et chacun de ses
        membres est un fait certain."""
        d = self._dom.get((L, cle))
        if not d or not self.exh_designe_certain(L, cle):
            return False
        return all(self.certain(("designe", L, cle, i)) for i in d)

    def comp_alias(self, i, certains: bool) -> frozenset:
        """La classe d'alias de l'individu i (§ 6 : `alias` clos par le noyau, D33 : réflexif, symétrique, transitif), par les
        faits `alias` certains seulement (`certains`) ou par tous les faits visibles (« alias quelconques »)."""
        cache = self._cache("comp_alias")
        cle = bool(certains)
        if cle not in cache:
            comp = {}
            for (a, b) in self.ind_alias:
                if certains and not self.certain(("alias", a, b)):
                    continue
                u = comp.get(a, {a}) | comp.get(b, {b})
                for x in u:
                    comp[x] = u
            cache[cle] = {k: frozenset(v) for k, v in comp.items()}
        return cache[cle].get(i, frozenset({i}))

    def alias_certain(self, i, j) -> bool:
        """i et j sont certainement alias : par des faits `alias` certains (ou i = j)."""
        return j in self.comp_alias(i, True)

    def alias_quelconque(self, i, j) -> bool:
        """i et j sont reliés par des alias quelconques (certains ou non) (ou i = j) : § 6, INC-5, D26 sur les candidats."""
        return j in self.comp_alias(i, False)

    # --- campagne A, lot A3 : arêtes d'alias réfutées, K⁻, témoins de la distinction documentaire --------------
    def alias_non_certain_paire(self, a, b) -> bool:
        """La paire {a, b} n'est portée que par des faits `alias` non certains (SPEC_CAMPAGNE_A, § 2.0 : « une arête d'alias non
        certaine »). Une paire dont l'une des deux orientations est un fait certain est une arête certaine."""
        for x, y in ((a, b), (b, a)):
            f = ("alias", x, y)
            if (x, y) in self.ind_alias and f in self.fond and self.certain(f):
                return False
        return True

    def aretes_refutees(self) -> frozenset:
        """SPEC_CAMPAGNE_A, § 2.0 : une arête d'alias non certaine (U, V) est RÉFUTÉE si `certainement_distincts(U, V)` : les classes
        d'alias certains de U et de V sont séparées par un `distincts` certain (`distincts_entre(U, V, True)`). Rend l'ensemble des
        paires `frozenset({U, V})`. Les alias certains ne sont jamais réfutés (INV-K5)."""
        cache = self._cache("aretes_refutees")
        if "r" not in cache:
            cache["r"] = frozenset(frozenset((a, b)) for (a, b) in self.ind_alias
                                   if a != b and self.alias_non_certain_paire(a, b) and self.distincts_entre(a, b, True))
        return cache["r"]

    def comp_alias_arete(self, i) -> frozenset:
        """La composante de i dans le graphe d'alias PRIVÉ DE SES ARÊTES RÉFUTÉES (SPEC_CAMPAGNE_A, § 2.3 : INC-6^arête, mode de
        diagnostic). Les arêtes sont les faits `alias` visibles, non orientés, sauf les arêtes réfutées."""
        cache = self._cache("comp_alias_arete")
        if "c" not in cache:
            refutees = self.aretes_refutees()
            comp = {}
            for (a, b) in self.ind_alias:
                if frozenset((a, b)) in refutees:
                    continue
                u = comp.get(a, {a}) | comp.get(b, {b})
                for x in u:
                    comp[x] = u
            cache["c"] = {k: frozenset(v) for k, v in comp.items()}
        return cache["c"].get(i, frozenset({i}))

    def sans_aretes_refutees(self):
        """K⁻ (SPEC_CAMPAGNE_A, § 2.0) : K privé de ses alias non certains réfutés. « K et K⁻ ont les mêmes mondes admissibles. » Le
        mode, les `retenu` et la table des clés sont ceux de K."""
        refutees = self.aretes_refutees()
        k = copy.copy(self)
        retires = {(a, b) for (a, b) in self.ind_alias if frozenset((a, b)) in refutees}
        k.fond = {f: v for f, v in self.fond.items() if not (f[0] == "alias" and (f[1], f[2]) in retires)}
        k.ind_alias = frozenset(self.ind_alias - retires)
        k._init_index()
        return k

    def temoins_distincts(self, i, j) -> list:
        """Les faits `distincts(a, b, src)` CERTAINS entre les classes d'alias certains de i et de j (dans un sens ou dans l'autre), dans
        l'ordre (source, fait) de l'ordre standard : le premier est le témoin canonique (NOYAU_0_4.md, § 6 : « Src la plus petite source
        d'un fait `distincts/3` certain entre leurs classes d'alias certains »)."""
        ci, cj = self.comp_alias(i, True), self.comp_alias(j, True)
        res = [("distincts", a, b, src) for (a, b, src) in self.ind_distincts
               if ("distincts", a, b, src) in self.fond and self.certain(("distincts", a, b, src))
               and ((a in ci and b in cj) or (b in ci and a in cj))]
        return sorted(res, key=lambda f: (ko(f[3]), ko(f)))

    def chemin_alias_certain(self, i, j) -> list:
        """Les faits `alias` d'un plus court chemin d'alias CERTAINS de i à j (liste vide si i = j), à départage par l'ordre standard des
        nœuds. Chaque pas est nommé comme au § 6 (« `alias(A, B)` si ce fait est certain, sinon `alias(B, A)` s'il est certain »)."""
        if i == j:
            return []
        voisins = {}
        for (a, b) in self.ind_alias:
            if a != b and ("alias", a, b) in self.fond and self.certain(("alias", a, b)):
                voisins.setdefault(a, set()).add(b)
                voisins.setdefault(b, set()).add(a)
        vus, file = {i: (i,)}, [i]
        for x in file:
            for y in sorted(voisins.get(x, ()), key=ko):
                if y not in vus:
                    vus[y] = vus[x] + (y,)
                    file.append(y)
        if j not in vus:
            raise ErreurK(("pas_de_chemin_certain", i, j))
        chemin = vus[j]

        def nom_du_pas(x, y):
            fxy = ("alias", x, y)
            return fxy if (x, y) in self.ind_alias and fxy in self.fond and self.certain(fxy) else ("alias", y, x)
        return [nom_du_pas(x, y) for x, y in zip(chemin, chemin[1:])]

    def distincts_entre(self, i, j, certains: bool) -> bool:
        """`distincts(I1', I2', _)` entre deux individus alias de i et de j (« aux alias certains près » si `certains`, et par des
        faits certains ; sinon aux alias quelconques près, par des faits quelconques)."""
        ci, cj = self.comp_alias(i, certains), self.comp_alias(j, certains)
        for (a, b, src) in self.ind_distincts:
            if certains and not self.certain(("distincts", a, b, src)):
                continue
            if (a in ci and b in cj) or (b in ci and a in cj):
                return True
        return False

    def aretes_alias(self) -> dict:
        """{i : [(j, fait)]} : un pas `alias` dans les deux sens (§ 6). Le pas (A, B) se nomme `alias(A, B)` si ce fait est certain,
        sinon `alias(B, A)` s'il est certain, sinon celui des deux qui existe, en commençant par `alias(A, B)` (§ 6)."""
        cache = self._cache("aretes_alias")
        if "a" not in cache:
            paires = {tuple(sorted((a, b), key=ko)) for (a, b) in self.ind_alias if a != b}
            aretes = {}
            for (a, b) in paires:
                for (x, y) in ((a, b), (b, a)):
                    fxy, fyx = ("alias", x, y), ("alias", y, x)
                    if fxy in self.fond and self.certain(fxy):
                        f = fxy
                    elif fyx in self.fond and self.certain(fyx):
                        f = fyx
                    elif (x, y) in self.ind_alias:
                        f = fxy
                    else:
                        f = fyx
                    aretes.setdefault(x, []).append((y, f))
            for k in aretes:
                aretes[k].sort(key=lambda p: ko(p[0]))
            cache["a"] = aretes
        return cache["a"]

    def chaine_designation(self, LT, cle, i, LQ, Ks):
        """Le chemin canonique de i ∈ Dom(LT, cle) vers Cibles = {J : designe(LQ, Kq, J), Kq ∈ Ks} par des pas `alias` (§ 6 :
        « Comme au § 3.2 »). Ses faits sont les pas, `designe(LT, cle, i)` et `designe(LQ, Kq, J)`
        (§ 1.2, G1/G2 : tout fait non certain d'un lien cité laisse son hypothèse), formant un ENSEMBLE (corr. 12) ; le plus petit
        dans l'ordre (nombre de faits non certains, longueur, ordre standard de la liste des nœuds), l'extrémité J étant
        départagée après la recherche ; pour un J, le fait `designe(LQ, Kq, J)` cité est le certain s'il y en a un, puis le plus
        petit Kq. Rend (chemin, pas, fait_final) ou None."""
        cache = self._cache("chaine")
        ck = (LT, cle, i, LQ, tuple(Ks))
        if ck in cache:
            return cache[ck]
        f0 = ("designe", LT, cle, i)
        fins = {}
        for k in sorted(set(Ks), key=ko):
            for j in self._dom.get((LQ, k), ()):
                f = ("designe", LQ, k, j)
                if j not in fins or (not self.certain(f), ko(f)) < (not self.certain(fins[j]), ko(fins[j])):
                    fins[j] = f
        aretes = self.aretes_alias()
        regles = {}
        tas = [(0, 1, (ko(i),), (i,), ())]
        while tas:
            nc, ln, cles, chemin, pas = heapq.heappop(tas)
            n = chemin[-1]
            if n in regles:
                continue
            regles[n] = (nc, ln, cles, chemin, pas)
            for b, f in aretes.get(n, ()):
                if b in regles:
                    continue
                heapq.heappush(tas, (nc + (0 if self.certain(f) else 1), ln + 1, cles + (ko(b),), chemin + (b,), pas + (f,)))
        meilleur = None
        for j, fin in fins.items():
            if j not in regles:
                continue
            nc, ln, cles, chemin, pas = regles[j]
            ensemble = {f0, fin}
            etiquette = (nc + sum(1 for f in ensemble if not self.certain(f)), ln, cles)
            if meilleur is None or etiquette < meilleur[0]:
                meilleur = (etiquette, chemin, pas, fin)
        res = None if meilleur is None else (meilleur[1], meilleur[2], meilleur[3])
        cache[ck] = res
        return res


# ---------------------------------------------------------------------------------------------------------
# 2. Le contexte d'une évaluation : graphe, K, langues, interrupteurs
# ---------------------------------------------------------------------------------------------------------

AUTEUR = O.AUTEUR
INCONNU, VRAI, FAUX, CONTRADICTOIRE = O.INCONNU, O.VRAI, O.FAUX, O.CONTRADICTOIRE


def categorie(atome) -> str:
    return CAT_ATOME[atome[0]]


def type_demande(atome):
    return O.type_demande(atome)


def remplace_type(atome, T):
    """L'atome reformé avec un autre type (mot ou nœud)."""
    t = atome[0]
    if t in ("type", "propriete", "evenement"):
        return (t, atome[1], T)
    if t == "relation":
        return ("relation", atome[1], T, atome[3])
    if t == "genre":
        return ("genre", T)
    raise ValueError(atome)


# les règles de choix d'une combinaison (`Ctx.choix`) : voir `Ctx.certification`
CHOIX = ("premier", "min", "deux_phases")
# les lectures d'INC-6 (`Ctx2.inc6`) : le contrat, puis le mode de diagnostic INC-6^arête (SPEC_CAMPAGNE_A, § 2.3)
INC6_MODES = ("quelconques", "arete")


@dataclass(frozen=True)
class Neg:
    """Une négation qui touche un atome : l'assertion niée N, son mot W2, sa catégorie, la classe, la langue LA et le type T
    de l'atome touché, et les Faits d'une négation par connaissance seulement."""
    N: object
    W2: object
    cat: str
    kind: str
    faits: tuple
    LA: str
    T: object


@dataclass
class Cand:
    """Un candidat d'un atome : un appui, son sens témoin S0 (None : pas de lien lexical), ses hypothèses (hyp -> vias)."""
    atome: tuple
    appui: tuple              # appui(Assertion, Entite, Passage, Lien), pour le rang
    occ: object               # l'assertion (l'occurrence), pour INC-1 ; None si pas de lien lexical
    S0: object
    mot: object
    lien: tuple
    hyps: dict
    premisses: list           # [(atome, langue)] : les prémisses citées (INC-4)
    faits: tuple              # les faits des chemins cités, et l'exhaustif (G1)
    q: object = AUTEUR
    inc2: bool = True         # INC-2 (l'assertion prise au sens S0) ne vaut que pour un lien lexical (tranche 1) ; pas pour un nom
    desig: object = None      # tranche 2 : (hyp designation_supposee, classe, individus retenus) ; INC-5, INC-6

    def rang(self):
        hs = triee(self.hyps)
        return (len(hs), tuple(ko(h) for h in hs), ko(self.appui))


def fusion(dst: dict, src: dict):
    for h, v in src.items():
        dst.setdefault(h, set()).update(v)


class Ctx:
    """Tout ce qu'une évaluation partage : graphe, K 0.4, langues LT (de doc/2) et LQ (option `langue_requete/1`), et les
    interrupteurs de diagnostic (INC-3, INC-4, ... : tous vrais par défaut ; ils servent aux tests de régression)."""

    def __init__(self, g: O.Graphe, K: K04, LT: str, LQ: str, inc=(1, 2, 3, 4), choix: str = "premier", passages=None):
        self.g, self.K, self.LT, self.LQ, self.inc = g, K, LT, LQ, tuple(inc)
        self.passages = passages or {}      # assertion -> passage (le graphe de l'oracle n'en porte pas) ; absent : « p »
        if choix not in CHOIX:              # SPEC_CAMPAGNE_A, § 4.1 : un cas hors du contrat lève une erreur nommée, jamais un repli
            raise HorsContrat(("choix_inconnu", choix))
        # 'premier' : la première combinaison conjointe (§ 3.2) ; 'min' : la moins chargée (diagnostic) ;
        # 'deux_phases' : le critère A simulé (POLITIQUE_PREFERENCE.md, § 6.1 bis ; décision F-26 : NON implémenté dans le noyau)
        self.choix = choix
        self.memo = {}

    # --- états : réutilisés de 0.3 -------------------------------------------------------------------------
    # --- les appuis positifs, avant le lien lexical (§ 1, § 4.1) -------------------------------------------
    def occurrences(self, atome, sigma) -> list:
        """Les appuis positifs d'un atome lié, du point de vue du graphe seul : (assertion, mot, cites, evenement, Q)."""
        g = self.g
        C = O.contexte_de(atome)
        t = atome[0]
        res = []
        if t == "type":
            _, x, T = atome
            for e, tete in g.entites:
                if O.representant(g, e) == sigma[x]:
                    st = O.etat(g, e, [], C)
                    if st and st[0] == "pos":
                        res.append((e, tete, (e,), None, st[1]))
        elif t == "nom":
            _, x, cles = atome
            for a, e, nom in g.noms:
                cle = self.K.cle_de_nom(nom)
                if O.representant(g, e) == sigma[x] and O.cle_correspond(self.K, cle, cles):
                    st = O.etat(g, a, [e], C)
                    if st and st[0] == "pos":
                        res.append((a, cle, (e,), None, st[1]))
        elif t == "propriete":
            _, x, P = atome
            for a, e, prop in g.proprietes:
                if O.representant(g, e) == sigma[x]:
                    st = O.etat(g, a, [e], C)
                    if st and st[0] == "pos":
                        res.append((a, prop, (e,), None, st[1]))
        elif t == "relation":
            _, x, R, y = atome
            for a, e1, rel, e2 in g.relations:
                if O.representant(g, e1) == sigma[x] and O.representant(g, e2) == sigma[y]:
                    st = O.etat(g, a, [e1, e2], C)
                    if st and st[0] == "pos":
                        res.append((a, rel, (e1, e2), None, st[1]))
        elif t == "evenement":
            _, ev, P = atome
            for v, pred in g.evenements:
                if v == sigma[ev]:
                    st = O.etat(g, v, [], C)
                    if st and st[0] == "pos":
                        res.append((v, pred, (), None, st[1]))
        elif t == "role":
            _, ev, R, x = atome
            for v, r, e in g.roles:
                if v == sigma[ev] and r == R and O.representant(g, e) == sigma[x]:
                    st = O.etat(g, v, [e], C)
                    if st and st[0] == "pos":
                        res.append((("role", v, r, e), r, (e,), v, st[1]))
        elif t == "genre":
            _, T = atome
            for e, tete in g.entites:
                st = O.etat(g, e, [], C)
                if st and st[0] == "pos":
                    # AMBIGUITES (0.3, premisse_genre) : l'existence n'est pas lue dans la figuration
                    res.append((e, tete, (), None, st[1]))
        return res

    # --- les liens positifs (§ 3.1, § 3.2) -----------------------------------------------------------------
    def liens(self, atome, occ_id, W) -> list:
        """Les liens positifs d'un appui de mot W pour l'atome lexical : [(S0, lien, hyps, faits)], un par sens témoin S0.
        R1 (couverture) si chaque s de Sens(LT,Cat,W) a un chemin ; sinon R2 (lecture supposée)."""
        K, LT, LQ = self.K, self.LT, self.LQ
        cat, T = categorie(atome), type_demande(atome)
        sens = sorted(K.sens_ou_mot(LT, cat, W), key=ko)
        chem = {s: K.chemin_canon(s, LQ, cat, T, LT, W) for s in sens}
        atteints = [s for s in sens if chem[s] is not None]
        if not atteints:
            return []

        def faits_de(s):
            path, pas, fin = chem[s]
            fs = []
            f0 = ("sens", LT, cat, W, s)
            if f0 in K.fond:
                fs.append(f0)
            fs.extend(pas)
            if fin is not None and fin not in fs:                            # corr. 12 : un ensemble de faits
                fs.append(fin)
            return fs

        sortie = []
        if len(atteints) == len(sens):                                       # R1 (§ 3.2)
            tous = []
            for s in sens:
                for f in faits_de(s):
                    if f not in tous:
                        tous.append(f)
            hyps = {K.hyp_connaissance(f): set() for f in tous if not K.certain(f)}
            if not K.repli(LT, cat, W):
                fx = ("exhaustif", ("sens", LT, cat, W))
                if fx in K.fond:
                    tous.append(fx)
                    if not K.certain(fx):
                        hyps[K.hyp_connaissance(fx)] = set()
                else:
                    hyps[("hyp", "inventaire_non_exhaustif", ("sens_inventorie", occ_id, W))] = set()
            elif K.repli_non_exhaustif(LT, cat, W):
                # corr. 9 (§ 3.2) : le repli d'un mot retenu n'est pas exhaustif ; pas de fait `exhaustif` à citer
                # corr. 13 : de même sous `lexique_partiel(LT)`
                hyps[("hyp", "inventaire_non_exhaustif", ("sens_inventorie", occ_id, W))] = set()
            chemins = Liste(Liste(chem[s][0]) for s in sens)
            for s0 in sens:
                sortie.append((s0, ("couverture", W, s0, chemins), dict(hyps), tuple(tous)))
        else:                                                                # R2
            for s0 in atteints:
                fs = faits_de(s0)
                hyps = {K.hyp_connaissance(f): set() for f in fs if not K.certain(f)}
                hyps[("hyp", "lecture_sens", ("sens_suppose", occ_id, W, T))] = set()
                sortie.append((s0, ("chemin", W, Liste(chem[s0][0])), hyps, tuple(fs)))
        return sortie

    # --- les négations (§ 1.1, § 3.3) ----------------------------------------------------------------------
    def structurelles(self, atome, sigma) -> list:
        """Les assertions niées qui touchent l'atome selon la table du § 1.1 de 0.3, avant tout test lexical :
        [(N, W2)]."""
        g = self.g
        C = O.contexte_de(atome)
        t = atome[0]
        res = []
        if t == "type":
            _, x, T = atome
            for e, tete in g.entites:
                st = O.etat(g, e, [], C)
                if not (st and st[0] == "neg" and O.entite_nue(g, e)):
                    continue
                classe = O.classe_de(g, e)
                if len(classe) == 1:
                    res.append((e, tete))
                elif O.representant(g, e) == sigma[x] and (any(O.presente(g, m, C) for m in classe)
                                                           or not O.LECTURES["classe_presente"]):
                    res.append((e, tete))
        elif t == "propriete":
            _, x, P = atome
            for a, e, prop in g.proprietes:
                if O.representant(g, e) == sigma[x]:
                    st = O.etat(g, a, [e], C)
                    if st and st[0] == "neg":
                        res.append((a, prop))
        elif t == "relation":
            _, x, R, y = atome
            for a, e1, rel, e2 in g.relations:
                if O.representant(g, e1) == sigma[x] and O.representant(g, e2) == sigma[y]:
                    st = O.etat(g, a, [e1, e2], C)
                    if st and st[0] == "neg":
                        res.append((a, rel))
        elif t == "evenement":
            _, ev, P = atome
            V = sigma[ev]
            if O.qualifiee(g, V, "pos", C):
                for N, pred in g.evenements:
                    if N == V:
                        continue
                    roles_n = [(r, e) for (n, r, e) in g.roles if n == N]
                    st = O.etat(g, N, [e for _, e in roles_n] if O.LECTURES["evenement_participants"] else [], C)
                    if not (st and st[0] == "neg"):
                        continue
                    if all(any(v2 == V and r2 == r and O.representant(g, e2) == O.representant(g, e)
                               for (v2, r2, e2) in g.roles) for r, e in roles_n):
                        res.append((N, pred))
        elif t == "genre":
            for e, tete in g.entites:
                st = O.etat(g, e, [], C)
                if st and st[0] == "neg" and (O.entite_nue(g, e) or not O.GENRE_NU):
                    res.append((e, tete))
        return res

    def negations(self, atome, sigma, LA) -> list:
        """Les négations (certaines, par lecture, par connaissance) de l'atome, avec leur langue LA (§ 3.3). Les noms et les
        rôles n'en ont pas de seulement possibles."""
        t = atome[0]
        if t in ("nom", "role", "meme", "distincts", "nombre"):
            return []
        cle = ("neg", atome, tuple(sorted((v, sigma[v]) for v in O.variables_feuille(atome))), LA)
        if cle in self.memo:
            return self.memo[cle]
        cat, T = categorie(atome), type_demande(atome)
        res = []
        for N, W2 in self.structurelles(atome, sigma):
            c = self.K.classer_negation(LA, cat, T, self.LT, W2)
            if c is not None:
                res.append(Neg(N, W2, cat, c[0], c[1] if len(c) > 1 else (), LA, T))
        self.memo[cle] = res
        return res

    def nom_nie(self, atome, sigma) -> list:
        """§ 1.1 : nom(A, E, Nom) nié, E présente : nom(X, Ks) si chaque clé de Ks est niée ainsi (D24). Rend la liste des
        assertions (une par clé) si l'atome est nié, sinon []."""
        g, K = self.g, self.K
        _, x, cles = atome
        par_cle = []
        for k in cles:
            niees = [a for a, e, nom in g.noms
                     if O.representant(g, e) == sigma[x] and O.cle_correspond(K, K.cle_de_nom(nom), [k])
                     and (st := O.etat(g, a, [e], O.FIGURATION)) and st[0] == "neg"]
            if not niees:
                return []
            par_cle.append(niees)
        return [tuple(sorted({a for n in par_cle for a in n}))]

    def nie_certain(self, atome, sigma, LA, K=None) -> bool:
        """L'atome a un appui négatif (une négation certaine, § 3.3 ; un nom nié, § 1.1)."""
        if K is not None and K is not self.K:
            return type(self)(self.g, K, self.LT, self.LQ, self.inc).nie_certain(atome, sigma, LA)
        t = atome[0]
        if t == "nom":
            return bool(self.nom_nie(atome, sigma))
        return any(n.kind == "certaine" for n in self.negations(atome, sigma, LA))

    def hyps_negation(self, atome, sigma, LA) -> dict:
        """§ 3.3 : si l'atome n'est pas nié de façon certaine, les hypothèses de ses négations possibles :
        `negation_autre_sens(L, A)` (par lecture), `negation_non_etablie(L, A, Faits)` (par connaissance seulement).
        {hyp: vias}, un via étant (N, W2, cat, LA, T)."""
        negs = self.negations(atome, sigma, LA)
        if any(n.kind == "certaine" for n in negs):
            return {}
        terme = O.instancier(atome, sigma)
        out = {}
        for n in negs:
            via = (n.N, n.W2, n.cat, n.LA, n.T)
            if n.kind == "lecture":
                h = ("hyp", "lecture_sens", ("negation_autre_sens", LA, terme))
            else:
                h = ("hyp", self.K.nature_negation_non_etablie(n.faits),
                     ("negation_non_etablie", LA, terme, Liste(n.faits)))
            out.setdefault(h, set()).add(via)
        return out

    # --- les prémisses d'un appui (§ 4.3 de 0.3, amendé) ---------------------------------------------------
    def premisses(self, atome, sigma, mot, cites, evenement) -> list:
        """Les prémisses citées : (atome, sigma, langue) : l'assertion reformée avec son mot (LT), l'existence de chaque
        entité citée (LT), l'événement d'un rôle (LT)."""
        res = []
        if atome[0] in ("type", "propriete", "relation", "evenement", "genre"):
            res.append((O.reforme(atome, mot), sigma, self.LT))
        elif atome[0] == "nom":
            res.append((O.reforme(atome, mot), sigma, self.LT))
        for e in cites:
            a, s = O.atome_existence(self.g, e)
            res.append((a, s, self.LT))
        if evenement is not None:
            a, s = O.atome_evenement(self.g, evenement)
            res.append((a, s, self.LT))
        return res

    def premisse_niee(self, prem) -> bool:
        return any(self.nie_certain(a, s, L) for a, s, L in prem)

    # --- la valeur (§ 4.1) ---------------------------------------------------------------------------------
    def a_lien(self, atome, occ) -> bool:
        if atome[0] in O.ATOMES_A_LIEN:
            return bool(self.liens(atome, occ[0], occ[1]))
        return True

    def positif(self, atome, sigma) -> bool:
        """Un appui positif existe (tout lien positif compte, quels que soient ses fondements : § 3.4)."""
        return any(self.a_lien(atome, o) for o in self.occurrences(atome, sigma))

    def valeur_atome(self, atome, sigma) -> tuple:
        if not O.lie(atome, sigma):
            return INCONNU
        cle = ("val", repr(atome), tuple(sorted((v, sigma[v]) for v in O.variables_feuille(atome))))
        if cle not in self.memo:
            self.memo[cle] = (int(self.positif(atome, sigma)), int(self.nie_certain(atome, sigma, self.LQ)))
        return self.memo[cle]

    def a_un_appui(self, atome, sigma) -> bool:
        return O.lie(atome, sigma) and self.valeur_atome(atome, sigma) != INCONNU

    # --- les candidats d'un atome (§ 3.2) ------------------------------------------------------------------
    def candidats(self, atome, sigma) -> Optional[list]:
        """§ 4.3 de 0.3, § 3.2 : l'atome est vrai (1,0), avec un appui de l'auteur dont aucune prémisse n'est niée. Les
        candidats sont les couples (appui, S0) avec leurs chemins canoniques, rangés par nombre d'hypothèses, puis dans
        l'ordre standard de (Hypothèses, Appui)."""
        if self.valeur_atome(atome, sigma) != VRAI:
            return None
        propres = self.hyps_negation(atome, sigma, self.LQ)
        res = []
        for (a, mot, cites, ev, q) in self.occurrences(atome, sigma):
            if q != AUTEUR:
                continue
            prem = self.premisses(atome, sigma, mot, cites, ev)
            if self.premisse_niee(prem):
                continue
            hnegs = {}
            fusion(hnegs, propres)
            for pa, ps, pl_ in prem:
                fusion(hnegs, self.hyps_negation(pa, ps, pl_))
            citees = [(atome, sigma, self.LQ)] + prem
            entite = cites[0] if cites else a
            if atome[0] in O.ATOMES_A_LIEN:
                for s0, lien, hl, faits in self.liens(atome, a, mot):
                    hyps = {h: set() for h in hl}
                    fusion(hyps, hnegs)
                    res.append(Cand(atome, ("appui", a, entite, "p", lien), a, s0,
                                    mot, lien, hyps, citees, faits, q))
            else:
                res.extend(self.candidats_sans_lien_lexical(atome, sigma, a, mot, entite, hnegs, citees, q))
        if not res:
            return None
        res.sort(key=lambda c: c.rang())
        return res

    def candidats_sans_lien_lexical(self, atome, sigma, a, mot, entite, hnegs, citees, q) -> list:
        """Les candidats d'un appui sans lien lexical (nom, rôle) en tranche 1 : un seul, sans sens témoin (`cle`, `alias`, `egal`)."""
        lien = ("cle", mot) if atome[0] == "nom" and mot in atome[2] else (
            ("alias", atome[2][0], mot) if atome[0] == "nom" else ("egal",))
        return [Cand(atome, ("appui", a, entite, "p", lien), None, None, mot, lien, dict(hnegs), citees, (), q)]

    # --- INC-2 : l'assertion prise au sens S0 (§ 2) --------------------------------------------------------
    def lecture_niee(self, atome, sigma, S0) -> bool:
        """L'assertion de l'occurrence, prise au sens S0 (`au_sens` de 0.3) : l'atome reformé avec le nœud S0, dans la langue
        du texte, est-il nié de façon certaine ?"""
        return self.nie_certain(remplace_type(atome, ("noeud", S0)), sigma, self.LT)

    def ok_inc2(self, atome, sigma, S0) -> bool:
        return not self.lecture_niee(atome, sigma, S0)

    # --- les incompatibilités (§ 2) ------------------------------------------------------------------------
    def inc3_viole(self, hyps: dict) -> Optional[tuple]:
        """INC-3 : deux `negation_autre_sens` sont incompatibles s'il existe une négation N qui touche les deux, dont
        l'inventaire du mot est certainement exhaustif (ou un repli de mot non retenu : corr. 9), et dont chaque sens s inclut (par des pas quelconques)
        tous les nœuds du type de A1 ou tous ceux du type de A2."""
        K = self.K
        nas = [(h, v) for h, v in hyps.items() if h[1] == "lecture_sens" and h[2][0] == "negation_autre_sens"]
        for (h1, v1), (h2, v2) in itertools.combinations(nas, 2):
            _, L1, A1 = h1[2]
            _, L2, A2 = h2[2]
            T1, T2 = type_demande(A1), type_demande(A2)
            for (N, W2, cat, _, _) in v1:
                if not any(v[0] == N for v in v2):
                    continue
                if not K.inventaire_certain(self.LT, cat, W2):         # corr. 9 : le repli d'un mot retenu ne l'est pas
                    continue
                n1, n2 = K.noeuds(L1, cat, T1), K.noeuds(L2, cat, T2)
                if all(all(s in K.atteint(n, False) for n in n1) or all(s in K.atteint(n, False) for n in n2)
                       for s in K.sens_ou_mot(self.LT, cat, W2)):
                    return (h1, h2, N)
        return None

    def inc4_viole(self, hyps: dict, premisses: list) -> Optional[tuple]:
        """INC-4 : en tenant pour certains les faits des hypothèses `connaissance(...)` de la preuve, aucune prémisse citée ne
        devient niée de façon certaine, et aucune `negation_non_etablie` de la preuve ne trouve de couple relié (§ 3.3)."""
        faits = [h[2][1] for h in hyps if h[2][0] == "connaissance"]
        K2 = self.K.avec_certains(faits)
        c2 = type(self)(self.g, K2, self.LT, self.LQ, self.inc)
        for a, s, L in premisses:
            if c2.nie_certain(a, s, L):
                return ("premisse", a, s)
        for h, vias in hyps.items():
            if h[2][0] == "negation_non_etablie":
                for (N, W2, cat, LA, T) in vias:
                    c = K2.classer_negation(LA, cat, T, self.LT, W2)
                    if c is not None and c[0] in ("certaine", "lecture"):
                        return ("negation", h, N)
        return None

    # --- la certification d'une sélection (§ 4.3, lot 4 de 0.3, § 3.2) -------------------------------------
    def preparer_certification(self, atomes, contraintes, sigma):
        """Les données d'une certification, avant le parcours des combinaisons : rend None (non certifiable) ou
        (listes de candidats par atome, hypothèses des contraintes, prémisses des contraintes, classes tenues pour distinctes
        (INC-6), justifications des contraintes [(contrainte, source ou None)])."""
        listes = []
        for a in atomes:
            c = self.candidats(a, sigma)
            if c is None:
                return None
            if 2 in self.inc:
                c = [x for x in c if x.S0 is None or not x.inc2 or self.ok_inc2(a, sigma, x.S0)]
                if not c:
                    return None
            listes.append(c)
        chyps, cprem, tenues, sources = {}, [], [], []
        for x in contraintes:
            r = self.contrainte_certifiee(x, sigma)
            if r is None:
                return None
            fusion(chyps, r[0])
            cprem.extend(r[1])
            if len(r) > 2 and r[2] is not None:
                tenues.append(r[2])                    # tranche 2 : deux classes que la preuve tient pour distinctes (INC-6)
            sources.append((x, r[3] if len(r) > 3 else None))
        return listes, chyps, cprem, tenues, sources

    def combinaisons_valides(self, atomes, listes, chyps, cprem, tenues, sigma):
        """TOUTES les combinaisons de candidats qui satisfont INC-1 à INC-6 (celles du contrat : INC-6 se contrôle sur la combinaison
        entière, NOYAU_0_4.md, § 6), dans l'ordre lexicographique des atomes, des candidats rangés : des couples
        (hypothèses triées, combinaison). C'est l'ensemble V de POLITIQUE_PREFERENCE.md, § 6.1."""
        for combi in self.combinaisons(atomes, listes, sigma):
            hyps = {}
            fusion(hyps, chyps)
            for c in combi:
                fusion(hyps, c.hyps)
            prem = list(cprem)
            for c in combi:
                prem.extend(c.premisses)
            if 3 in self.inc and self.inc3_viole(hyps):
                continue
            if 4 in self.inc and self.inc4_viole(hyps, prem):
                continue
            if self.inc_tranche_2(combi, tenues):
                continue
            yield (triee(hyps), combi)

    def certification(self, atomes, contraintes, sigma):
        """Rend None (non certifiable) ou (hypothèses triées, détail) : la première combinaison, dans l'ordre lexicographique
        des atomes de la sélection, des candidats rangés, qui satisfait INC-1 à INC-4 (et INC-5, INC-6 en tranche 2).
        `choix` : « premier » (le contrat) ; « min » (la moins chargée, diagnostic) ; « deux_phases » (le critère A simulé de
        POLITIQUE_PREFERENCE.md, § 6.1 bis : la première combinaison SANS hypothèse s'il en existe, sinon la première)."""
        prep = self.preparer_certification(atomes, contraintes, sigma)
        if prep is None:
            return None
        listes, chyps, cprem, tenues, _ = prep
        meilleur = None
        for res in self.combinaisons_valides(atomes, listes, chyps, cprem, tenues, sigma):
            if self.choix == "premier":
                return res
            if self.choix == "deux_phases":
                if not res[0]:
                    return res
                if meilleur is None:
                    meilleur = res
                continue
            if meilleur is None or len(res[0]) < len(meilleur[0]):
                meilleur = res
        return meilleur

    def existe_combinaison_nulle(self, atomes, contraintes, sigma) -> bool:
        """RECHERCHE EXHAUSTIVE (SPEC_CAMPAGNE_A, § 2.4 et § 4.1) : existe-t-il une combinaison atteignable SANS hypothèse
        (Hc = [], INC-1 à INC-6 satisfaites) ? Elle parcourt les combinaisons valides jusqu'à la première combinaison nulle, et ne
        s'arrête PAS à la première combinaison valide (qui peut avoir des hypothèses : c'est l'incomplétude de F-26)."""
        prep = self.preparer_certification(atomes, contraintes, sigma)
        if prep is None:
            return False
        listes, chyps, cprem, tenues, _ = prep
        if chyps:
            return False
        return any(not hyps for hyps, _ in self.combinaisons_valides(atomes, listes, chyps, cprem, tenues, sigma))

    def toutes_les_combinaisons(self, atomes, contraintes, sigma) -> list:
        """Toutes les combinaisons valides (hypothèses triées, combinaison), dans l'ordre du parcours ; [] si non certifiable."""
        prep = self.preparer_certification(atomes, contraintes, sigma)
        if prep is None:
            return []
        listes, chyps, cprem, tenues, _ = prep
        return list(self.combinaisons_valides(atomes, listes, chyps, cprem, tenues, sigma))

    def inc_tranche_2(self, combi, tenues):
        """INC-5 et INC-6 (§ 6) : propres à la tranche 2 (`Ctx2`) ; en tranche 1, aucune."""
        return None

    def combinaisons(self, atomes, listes, sigma):
        """Les combinaisons de candidats, une par atome, dans l'ordre lexicographique, qui satisfont INC-1 (une occurrence,
        un sens témoin) et INC-2 pour chaque occurrence (tous les atomes qu'elle appuie, pris au sens S0). Par parcours en
        profondeur qui abandonne un préfixe dès qu'il viole INC-1."""
        def rec(i, choisis):
            if i == len(listes):
                if 2 in self.inc:
                    par_occ = {}
                    for a, c in zip(atomes, choisis):
                        if c.occ is not None and c.inc2:
                            par_occ.setdefault((c.occ, c.S0), []).append(a)
                    for (occ, s0), ats in par_occ.items():
                        if any(self.lecture_niee(a, sigma, s0) for a in ats):
                            return
                yield tuple(choisis)
                return
            for c in listes[i]:
                if 1 in self.inc and c.occ is not None and any(
                        d.occ == c.occ and d.S0 != c.S0 for d in choisis):
                    continue
                yield from rec(i + 1, choisis + [c])
        return rec(0, [])

    # --- les contraintes (§ 4.1, § 4.3) --------------------------------------------------------------------
    def hyps_existence(self, entites):
        """D30 / 0.3 (existence_contrainte, 'hypothese') : la négation seulement possible de l'existence d'une entité d'une
        distinction établie ou d'un nombre demande une hypothèse. Rend (hyps, prémisses)."""
        hyps, prem = {}, []
        for e in entites:
            a, s = O.atome_existence(self.g, e)
            fusion(hyps, self.hyps_negation(a, s, self.LT))
            prem.append((a, s, self.LT))
        return hyps, prem

    def existence_niee(self, e) -> bool:
        a, s = O.atome_existence(self.g, e)
        return self.nie_certain(a, s, self.LT)

    def contrainte_certifiee(self, c, sigma):
        """Comme 0.3 (`contrainte_certifiee`), les hypothèses d'existence au langage 0.4. Rend None ou (hyps, prémisses)."""
        g, K = self.g, self.K
        v = self.valeur_contrainte(c, sigma)
        if v != VRAI:
            return None
        if c[0] == "nombre":
            r, k = sigma[c[1]], c[2]
            cands = [self.hyps_existence([e]) for e, n in g.nombres
                     if n == k and O.representant(g, e) == r and O.presente_selon_auteur(g, e, O.FIGURATION)
                     and not self.existence_niee(e)]
            return min(cands, key=lambda p: (len(p[0]), tuple(ko(h) for h in triee(p[0])))) if cands else None
        if c[0] == "distincts":
            r1, r2 = sigma[c[1]], sigma[c[2]]
            etablies = [(a, b) for a, b in O.distinction_etablie(g, r1, r2)
                        if not self.existence_niee(a) and not self.existence_niee(b)]
            if (O.LECTURES["distinction_niee"] == "etablie_prime" and O.distinction_etablie(g, r1, r2)
                    and not etablies):
                return None
            cands = [self.hyps_existence([a, b]) for a, b in etablies]
            if O.distinction_documentaire(g, K, r1, r2):
                cands.append(({}, []))
            if O.distinction_supposee(g, K, r1, r2):
                # § 2 : `distinction_supposee(X, Y, N1, N2)` (0.3, inchangé), X et Y les termes de la requête, N1 et N2 les noms (clés, triés)
                # qui la fondent (ceux de `O.distinction_supposee`)
                porteur = O.LECTURES["noms_porteur"] == "etat"
                n1 = triee({cl for cl in O.noms_portes(g, K, r1, False, porteur) if not O.nom_conteste(g, K, r1, cl)})
                n2 = triee({cl for cl in O.noms_portes(g, K, r2, False, porteur) if not O.nom_conteste(g, K, r2, cl)})
                cands.append(({("hyp", "identite", ("distinction_supposee", ("v", c[1]), ("v", c[2]), Liste(n1), Liste(n2))): set()}, []))
            return min(cands, key=lambda p: (len(p[0]), tuple(ko(h) for h in triee(p[0])))) if cands else None
        return ({}, [])

    def valeur_contrainte(self, c, sigma):
        """Les contraintes ne dépendent ni des sens ni des langues (tranche 1) : la valeur de 0.3."""
        return O.valeur_contrainte(self.g, self.K, c, sigma)

    def valeur_formule(self, f, sigma) -> tuple:
        if f[0] == "et":
            vs = [self.valeur_formule(e, sigma) for e in f[1]]
            return (int(all(p for p, _ in vs)), int(any(n for _, n in vs)))
        if f[0] == "ou":
            vs = [self.valeur_formule(e, sigma) for e in f[1]]
            return (int(any(p for p, _ in vs)), int(all(n for _, n in vs)))
        if O.est_atome(f):
            return self.valeur_atome(f, sigma)
        return self.valeur_contrainte(f, sigma)

    def ancree(self, f, sigma: frozenset) -> bool:
        s = dict(sigma)
        for v in s:
            if not any(O.est_atome(x) and v in O.variables_feuille(x) and self.a_un_appui(x, s)
                       for _, x in O.feuilles(f)):
                return False
        return True


# ---------------------------------------------------------------------------------------------------------
# 2 bis. Tranche 2 : individus et noms propres (docs/NOYAU_0_4.md, § 6, § 2 INC-5 et INC-6, § 4)
# ---------------------------------------------------------------------------------------------------------

class Ctx2(Ctx):
    """Le contexte de la tranche 2 (`vue(..., tranche=2)`). Ce qui change par rapport à la tranche 1, tout le reste (types, négations
    lexicales, INC-1 à INC-4, nombres, distinctions établies par le texte) étant hérité :

    § 6, `nom(X, Ks)` est un atome d'IDENTITÉ et EXACTEMENT la disjonction de ses clés (arbitrage, suite) : un appui passe par une clé
        Kq de Ks, Cibles = Dom(LQ, Kq), les hypothèses s'écrivent avec [Kq]. Pour l'assertion `nom(A, E, Nom, P)` de la classe σ(X),
        C = cle_de_nom(Nom), Dom = {I : designe(LT, C, I)} ; une chaîne relie I ∈ Dom à J ∈ Cibles par des pas `alias` (dans les deux
        sens ; alias clos, D33). Les liens (`liens_nom`), pour chaque Kq :
          R1  Dom non vide et chaque I a une chaîne : `designation(C, I0, [Chaine, ...])`, une chaîne par I (ordre standard),
              hypothèses de connaissance de chaque chaîne, et `designation_supposee(A, C, [Kq])` sauf si `exhaustif(designe(LT, C))`
              est certain (monde ouvert par défaut, P7) ;
          R2  sinon, s'il y a une chaîne : `designation_chaine(C, Chaine)`, `designation_supposee(A, C, [Kq])` et ses hypothèses de
              connaissance ;
          par la clé  si C = Kq et ni Dom(LT,C) ni Dom(LQ,C) n'est certainement exhaustif (vide ou non) : `designation_par_cle(C)`,
              TOUJOURS avec `designation_supposee(A, C, [Kq])` (une égalité de clés n'est jamais une preuve d'identité, P6).
        Une négation qui touche Kq rend l'appui par Kq conditionnel (`negation_autre_designation(nom(R,[Kq]))`) ou ne certifie rien.
    § 6, la négation d'un nom (D24) : `touche`, `nom_negation` ; la distinction documentaire certaine, seule à réfuter `meme` :
        `doc_certaine` ; `distincts(X,Y)` : établie, documentaire certaine, sinon `distinction_supposee` ; INC-5, INC-6 :
        `inc_tranche_2`."""

    def __init__(self, g, K, LT, LQ, inc=(1, 2, 3, 4), choix="premier", passages=None, inc6="quelconques"):
        super().__init__(g, K, LT, LQ, inc, choix, passages)
        # SPEC_CAMPAGNE_A, § 2.3 : INC-6 lit les composantes d'alias QUELCONQUES (le contrat, défaut) ou, en DIAGNOSTIC seulement
        # (« arete », instrument de mesure de F-3, décision Q-A5), celles du graphe d'alias privé de ses arêtes réfutées.
        if inc6 not in INC6_MODES:
            raise HorsContrat(("inc6_inconnu", inc6))
        self.inc6 = inc6

    # --- les noms d'une classe -----------------------------------------------------------------------------
    def assertions_nom(self, r, etat_voulu: str) -> list:
        """[(a, e, forme, cle, Q)] : les `nom/4` de la classe r dont l'état (de son porteur e présent) est `etat_voulu`."""
        g, K = self.g, self.K
        out = []
        for a, e, nom in g.noms:
            if O.representant(g, e) != r:
                continue
            cle = K.cle_de_nom(nom)
            if cle is None:
                continue
            st = O.etat(g, a, [e], O.FIGURATION)
            if st and st[0] == etat_voulu:
                out.append((a, e, nom, cle, st[1]))
        return out

    def noms_formes(self, r, auteur_seul: bool) -> set:
        """{(cle, forme d'origine)} des noms de la classe r dans l'état pos ; `auteur_seul` : d'un appui de l'auteur."""
        return {(cle, nom) for (_, _, nom, cle, Q) in self.assertions_nom(r, "pos") if not auteur_seul or Q == AUTEUR}

    def contestee(self, r, cle, forme) -> bool:
        """§ 6 : le nom (`nom(R, [Cle])`, de forme d'origine `forme`) est contesté (D50, 0.3 : « non contestés ») quand un nom nié d'un
        porteur présent le touche, certainement OU possiblement : un nom possiblement contesté certifie sans être admissible
        (arbitrage, suite, D1)."""
        return self.nom_negation(("nom", "_x", [cle], forme), {"_x": r}, self.LT) is not None

    def noms_adm(self, r) -> set:
        """Les noms admissibles (0.3, D50, cités par le § 6) : de l'auteur, d'un porteur présent selon l'auteur, non contestés."""
        return {cle for (cle, f) in self.noms_formes(r, True) if not self.contestee(r, cle, f)}

    def noms_de_classe(self, r) -> set:
        """Les noms du fondement d'une distinction supposée (0.3) : état pos, de tout énonciateur, non contestés."""
        return {cle for (cle, f) in self.noms_formes(r, False) if not self.contestee(r, cle, f)}

    def noms_affirmes(self, r) -> set:
        return O.noms_affirmes(self.g, self.K, r)

    # --- la négation d'un nom (§ 6, D24) -------------------------------------------------------------------
    def cle_niee(self, Cn, k, LA):
        """Une assertion de nom niée, de clé Cn, contre la clé demandée k (langue LA). § 6 : certaine si Dom(LT, Cn) et Dom(LA, k) sont
        certainement exhaustifs et non vides et chaque couple certainement alias ; possible sinon (un couple relié, ou Cn = k)."""
        K = self.K
        dn, dk = K.dom(self.LT, Cn), K.dom(LA, k)
        if K.dom_certain(self.LT, Cn) and K.dom_certain(LA, k) and all(K.alias_certain(i, j) for i in dn for j in dk):
            return "certaine"
        if Cn == k or any(K.alias_quelconque(i, j) for i in dn for j in dk):
            return "possible"
        return None

    def touche(self, r, Kq, LA):
        """§ 6 : la négation des noms niés de la classe r touche la clé Kq (lue dans LA) : « certaine », « possible » ou None."""
        classes = [self.cle_niee(Cn, Kq, LA) for (_, _, _, Cn, _) in self.assertions_nom(r, "neg")]
        return "certaine" if "certaine" in classes else ("possible" if "possible" in classes else None)

    def nom_negation(self, atome, sigma, LA):
        """La négation d'un atome `nom(X, Ks)` (langue LA des clés demandées) : ('certaine',) | None pour l'atome (appui négatif),
        d'après les `nom/4` niés de la classe σ(X) (état neg, porteur présent, tout énonciateur). § 6 (arbitrage, A et suite) : une
        liste de clés est une disjonction (D24) ; l'appui négatif de `nom(X, Ks)` demande que CHAQUE clé soit certainement touchée
        (par un même nom nié ou par plusieurs) ; une négation possible ou une négation qui ne touche qu'une clé de la liste ne
        retire rien à l'atome : elle est portée clé par clé, par l'appui qui passe par cette clé.
        L'atome à quatre éléments `("nom", x, [C], forme)` est la PRÉMISSE d'un appui de nom (§ 6, arbitrage B) : l'atome
        `nom(R, [C])` lu dans LT ; niée de façon CERTAINE par un nom nié de la classe de même forme d'origine, ou dont la clé touche
        certainement C (règle précédente, L = LT) ; POSSIBLEMENT (`negation_autre_designation(nom(R,[C]))`) par un nom nié dont la
        clé touche possiblement C (la même clé sous une autre forme, ou un couple relié)."""
        key = ("nom_negation", repr(atome), sigma[atome[1]], LA)
        if key in self.memo:
            return self.memo[key]
        r = sigma[atome[1]]
        Ks = tuple(atome[2])
        negs = self.assertions_nom(r, "neg")
        res = None
        if negs and len(atome) == 4:
            forme, k = atome[3], Ks[0]
            classes = [self.cle_niee(Cn, k, LA) for (_, _, _, Cn, _) in negs]
            if any(f == forme for (_, _, f, _, _) in negs) or "certaine" in classes:
                res = ("certaine",)
            elif any(c is not None for c in classes):
                res = ("possible",)
        elif negs:
            # appui NÉGATIF de la liste (D24) : chaque clé de Ks certainement touchée ; une négation seulement possible d'une clé n'est
            # pas celle de l'atome : elle est portée par l'appui qui passe par cette clé (`touche`, `candidats_sans_lien_lexical`)
            if all(self.touche(r, k, LA) == "certaine" for k in Ks):
                res = ("certaine",)
        self.memo[key] = res
        return res

    def nie_certain(self, atome, sigma, LA, K=None) -> bool:
        if atome[0] == "nom" and (K is None or K is self.K):
            n = self.nom_negation(atome, sigma, LA)
            return n is not None and n[0] == "certaine"
        return super().nie_certain(atome, sigma, LA, K)

    def hyps_negation(self, atome, sigma, LA) -> dict:
        """§ 6 : une négation de nom seulement possible : `negation_autre_designation(A)` (nature `designation`). Pour l'atome
        `nom(X, Ks)` (liste), c'est l'appui par Kq qui la porte (`candidats_sans_lien_lexical`) : rien ici."""
        if atome[0] != "nom":
            return super().hyps_negation(atome, sigma, LA)
        if len(atome) == 3:
            return {}
        n = self.nom_negation(atome, sigma, LA)
        if n is None or n[0] == "certaine":
            return {}
        return {("hyp", "designation", ("negation_autre_designation", ("nom", sigma[atome[1]], Liste(atome[2])))): set()}

    # --- les appuis d'un nom : R1, R2, par la clé ----------------------------------------------------------
    def occurrences(self, atome, sigma) -> list:
        """Un appui positif de nom : toute assertion `nom/4` de la classe σ(X) en état pos (la clé ne filtre plus : § 6, E8). Le
        « mot » de l'appui est ('nm', cle, forme d'origine)."""
        if atome[0] != "nom":
            return super().occurrences(atome, sigma)
        return [(a, ("nm", cle, nom), (e,), None, Q) for (a, e, nom, cle, Q) in self.assertions_nom(sigma[atome[1]], "pos")]

    def a_lien(self, atome, occ) -> bool:
        if atome[0] == "nom":
            return bool(self.liens_nom(atome, occ[0], occ[1]))
        return super().a_lien(atome, occ)

    def ret(self, C, Ks) -> frozenset:
        """§ 6 (arbitrage C) : Ret(A, C, Ks) = {I ∈ Dom(LT, C) : I est relié, par des alias quelconques, à un individu de
        Cibles(LQ, Ks)}, Cibles(LQ, Ks) = {J : designe(LQ, Kq, J), Kq ∈ Ks}. Un Ret vide : la désignation supposée porte sur un individu
        que K ne connaît pas ; il n'entre dans aucune incompatibilité."""
        K = self.K
        cibles = {j for k in Ks for j in K.dom(self.LQ, k)}
        return frozenset(i for i in K.dom(self.LT, C) if any(K.alias_quelconque(i, j) for j in cibles))

    def liens_nom(self, atome, a, mot) -> list:
        """Les liens positifs d'une assertion de nom `a` (clé C = mot[1]) pour l'atome `nom(X, Ks)` : [(I0, lien, hyps, faits,
        retenus, Kq)], un par clé Kq de Ks et par individu témoin I0 (R1 : chaque I de Dom ; R2 : le départ de chaque chaîne ; par la
        clé : I0 = None). § 6 (arbitrage, suite) : `nom(X, Ks)` est la disjonction de ses clés ; les règles valent pour une clé Kq
        (Cibles = Dom(LQ, Kq), hypothèses avec [Kq]). `retenus` : Ret(A, C, [Kq]) (§ 6, arbitrage C), le même pour R1, R2 et « par la
        clé » : il ne dépend que du contenu de l'hypothèse, jamais du lien cité (INC-5, INC-6) ; c'est aussi, pour un appui sans
        `designation_supposee` (R1 clos), l'ensemble des individus de Dom(LT, C) reliés à Dom(LQ, Kq) (INC-6 étendue). Les faits d'un
        lien sont les pas `alias` et les faits `designe` de ses extrémités (§ 1.2, G1/G2)."""
        K, LT, LQ = self.K, self.LT, self.LQ
        C = mot[1]
        key = ("liens_nom", tuple(atome[2]), a)
        if key in self.memo:
            return self.memo[key]
        dom = sorted(K.dom(LT, C), key=ko)
        sortie = []
        for Kq in sorted(set(atome[2]), key=ko):
            chaines = {i: K.chaine_designation(LT, C, i, LQ, (Kq,)) for i in dom}
            atteints = [i for i in dom if chaines[i] is not None]
            supposee = ("hyp", "designation", ("designation_supposee", a, C, Liste([Kq])))
            retenus = self.ret(C, (Kq,))

            def faits_de(i, chaines=chaines):
                chemin, pas, fin = chaines[i]
                fs = [("designe", LT, C, i)]
                fs.extend(pas)
                if fin not in fs:                                           # un ensemble de faits (corr. 12)
                    fs.append(fin)
                return fs
            if dom and len(atteints) == len(dom):                                # R1
                tous = []
                for i in dom:
                    for f in faits_de(i):
                        if f not in tous:
                            tous.append(f)
                hyps = {K.hyp_connaissance(f): set() for f in tous if not K.certain(f)}
                if not K.exh_designe_certain(LT, C):                             # § 6 (arbitrage J) : un exhaustif non certain = absent
                    hyps[supposee] = set()
                chaines_citees = Liste(Liste(chaines[i][0]) for i in dom)
                for i0 in dom:
                    sortie.append((i0, ("designation", C, i0, chaines_citees), dict(hyps), tuple(tous), retenus, Kq))
            elif atteints:                                                       # R2
                for i in atteints:
                    fs = faits_de(i)
                    hyps = {K.hyp_connaissance(f): set() for f in fs if not K.certain(f)}
                    hyps[supposee] = set()
                    sortie.append((i, ("designation_chaine", C, Liste(chaines[i][0])), hyps, tuple(fs), retenus, Kq))
            # § 6 : « par la clé » (C = Kq) est un candidat de plus, rangé avec R1 et R2, exclu dès qu'une des deux désignations est
            # certainement exhaustive (vide ou non : arbitrage, suite, D4)
            if C == Kq and not K.exh_designe_certain(LT, C) and not K.exh_designe_certain(LQ, C):
                sortie.append((None, ("designation_par_cle", C), {supposee: set()}, (), retenus, Kq))
        self.memo[key] = sortie
        return sortie

    def candidats_sans_lien_lexical(self, atome, sigma, a, mot, entite, hnegs, citees, q) -> list:
        """Les candidats d'un appui de nom : un par (clé Kq, lien). Une négation qui touche Kq certainement : l'appui par Kq ne
        certifie rien (il n'est pas candidat) ; possiblement : il porte `negation_autre_designation(nom(R, [Kq]))` (§ 6)."""
        if atome[0] != "nom":
            return super().candidats_sans_lien_lexical(atome, sigma, a, mot, entite, hnegs, citees, q)
        out = []
        r = sigma[atome[1]]
        for (i0, lien, hl, faits, retenus, Kq) in self.liens_nom(atome, a, mot):
            t = self.touche(r, Kq, self.LQ)
            if t == "certaine":
                continue
            hyps = {h: set() for h in hl}
            fusion(hyps, hnegs)
            if t == "possible":
                hyps[("hyp", "designation", ("negation_autre_designation", ("nom", r, Liste([Kq]))))] = set()
            h_sup = next((h for h in hl if h[2][0] == "designation_supposee"), None)
            desig = (h_sup, r, retenus)                                  # INC-5 (si h_sup), INC-6 (tout appui de nom)
            cit = [(("nom", atome[1], [Kq]), sigma, self.LQ)] + list(citees[1:])      # INC-4 : l'appui par Kq cite nom(X, [Kq])
            out.append(Cand(atome, ("appui", a, entite, "p", lien), None, i0, mot[1], lien, hyps,       # INC-1 ne vise pas I0 (§ 6)
                            cit, faits, q, inc2=False, desig=desig))
        return out

    def premisses(self, atome, sigma, mot, cites, evenement) -> list:
        """§ 6 : la prémisse d'un appui de nom est le nom reformé avec son mot (la clé) ET sa forme d'origine."""
        if atome[0] != "nom":
            return super().premisses(atome, sigma, mot, cites, evenement)
        res = super().premisses(atome, sigma, mot[1], cites, evenement)
        res[0] = (("nom", atome[1], [mot[1]], mot[2]), sigma, self.LT)
        return res

    # --- INC-4 étendue (B4, NOYAU_0_4.md, « Tranche 2 après la revue sémantique ») -----------------------------
    def inc4_viole(self, hyps: dict, premisses: list) -> Optional[tuple]:
        """INC-4 de la tranche 1 (prémisses citées, `negation_non_etablie`), plus B4 (§ 2, INC-4, « en tranche 2 (B4), K ainsi promu reste
        conforme à INV-K5 : aucun `distincts` certain n'a ses deux extrémités reliées par des alias certains ou supposés par la preuve »).
        Lecture : « K ainsi promu » = `K.avec_certains(faits)`, `faits` ceux des hypothèses `connaissance(…)` de CETTE preuve (les autres faits
        non certains de K le restent) ; « conforme à INV-K5 » = `inv_k5_violes()` est vide (alias clos par transitivité, D33). Une preuve qui
        viole B4 est incompatible ; elle est `non_certifiee` si elle est la seule. La clause « aucune désignation supposée ne contredit une
        désignation close » est retirée de B4 (c4bb0ba) : INV-X1 des désignations est une précondition de K (398d4ee ; `valider_individus`)."""
        if 4 in self.inc:
            faits = [h[2][1] for h in hyps if h[2][0] == "connaissance"]
            if faits:
                viol = self.K.avec_certains(faits).inv_k5_violes()
                if viol:
                    return ("inv_k5", viol[0])
        return super().inc4_viole(hyps, premisses)

    # --- INC-5, INC-6 (§ 2, § 6) ---------------------------------------------------------------------------
    B5 = True       # interrupteur de diagnostic : False = INC-5 d'avant B5 (alias quelconques seuls), pour mesurer ce que B5 change

    def relies_inc5(self, i, j) -> bool:
        """Un couple de candidats (I1, I2) d'INC-5 est « relié » (§ 6, INC-5 ; B5, option (b') du 14/12) quand il est dans une même composante
        d'alias QUELCONQUES (certains ou non) ET que les classes d'alias CERTAINS de I1 et de I2 ne sont reliées par aucun `distincts` certain
        (`distincts_entre(i, j, True)` : aux alias certains près, par des faits certains). Un alias que K réfute de façon certaine ne relie
        donc rien. Limite déclarée du contrat : un conflit sur un nœud intermédiaire du chemin d'alias n'est pas regardé."""
        if not self.K.alias_quelconque(i, j):
            return False
        return not (self.B5 and self.K.distincts_entre(i, j, True))

    def inc_tranche_2(self, combi, tenues):
        """INC-5 : deux appuis de nom d'une même classe (de la même occurrence ou de deux), dont les candidats (Ret(O, C, [Kq]) s'il porte
        `designation_supposee`, sinon Dom(LT, C) relié à Dom(LQ, Kq)) sont non vides et n'ont aucun couple relié (alias quelconques, sauf si les classes d'alias certains du couple sont reliées par un `distincts` certain : B5, `relies_inc5`). INC-6 : deux classes A et B que la preuve tient pour distinctes (une
        contrainte `distincts` de la preuve, QUEL QUE SOIT SON FONDEMENT) ; Comp(R) est l'intersection, sur les APPUIS DE NOM de R
        dans la preuve, des composantes d'alias quelconques de leurs candidats non vides (Ret(O, C, [Kq]) ; pour un appui sans
        `designation_supposee`, Dom(LT, C) relié à Dom(LQ, Kq) : la même formule) ; incompatible si Comp(A) et Comp(B) sont non vides
        et forment ensemble une seule composante. Contrôlé sur la combinaison entière (non monotone)."""
        K = self.K
        appuis = [c.desig for c in combi if c.desig is not None]
        if 5 in self.inc:                       # INC-5 étendue (c4473a2) : tous les appuis de nom, comme INC-6
            for (h1, r1, ret1), (h2, r2, ret2) in itertools.combinations(appuis, 2):
                if r1 == r2 and ret1 and ret2 and not any(self.relies_inc5(i, j) for i in ret1 for j in ret2):
                    return ("INC-5", h1, h2)
        if tenues and 6 in self.inc:
            if self.inc6 == "arete":                     # DIAGNOSTIC (SPEC_CAMPAGNE_A, § 2.3) : composantes sans arête réfutée
                comp = lambda ret: frozenset(K.comp_alias_arete(i) for i in ret)
            else:
                comp = lambda ret: frozenset(K.comp_alias(i, False) for i in ret)
            eff = {}
            for (h, r, ret) in appuis:
                if ret:
                    eff[r] = comp(ret) if r not in eff else eff[r] & comp(ret)
            for (r1, r2) in tenues:
                if r1 in eff and r2 in eff and len(eff[r1]) == 1 and eff[r1] == eff[r2]:
                    return ("INC-6", r1, r2)
        return None

    # --- les distinctions de deux classes (§ 6) ------------------------------------------------------------
    def candidats_de(self, noms) -> set:
        return {i for c in noms for i in self.K.dom(self.LT, c)}

    def relies(self, ca, cb) -> bool:
        return any(self.K.alias_quelconque(i, j) for i in ca for j in cb)

    def pairs_certainement_distincts(self, ca, cb) -> bool:
        return all(self.K.distincts_entre(i, j, True) for i in ca for j in cb)

    def doc_certaine(self, r1, r2) -> bool:
        """§ 6, la distinction documentaire certaine entre deux classes : les noms admissibles de chacune (0.3 : de l'auteur, porteur
        présent, non contestés, D50) ont une désignation certainement exhaustive (non vide : LECTURE, sinon elle serait vide de
        sens), chaque couple de candidats est certainement `distincts` (aux alias certains près), et D26 vaut sur les candidats
        (aucun nom porté par l'une n'a un candidat relié, par des alias quelconques, à un candidat des noms ADMISSIBLES de l'autre,
        arbitrage L ; 0.3 : « le nom documenté de l'autre»)."""
        if r1 == r2:
            return False
        key = ("doc", r1, r2)
        if key in self.memo:
            return self.memo[key]
        K, LT = self.K, self.LT
        n1, n2 = self.noms_adm(r1), self.noms_adm(r2)
        res = False
        if n1 and n2 and all(K.dom_certain(LT, c) for c in n1 | n2):
            c1, c2 = self.candidats_de(n1), self.candidats_de(n2)
            if self.pairs_certainement_distincts(c1, c2):
                p1, p2 = self.noms_affirmes(r1), self.noms_affirmes(r2)
                exclu = (self.relies(self.candidats_de(p1), c2) or self.relies(self.candidats_de(p2), c1))      # D26 (arbitrage L)
                res = not exclu
        self.memo[key] = res
        return res

    def interne_certaine(self, r) -> bool:
        """§ 6, « donne (1,1) dans une classe » : deux noms admissibles de la classe ont des désignations certainement exhaustives
        dont chaque couple de candidats est certainement `distincts` (LECTURE : le pendant, dans une classe, de `doc_certaine`, comme
        0.3 le faisait pour deux noms admissibles ; D26 ne s'y applique pas)."""
        K, LT = self.K, self.LT
        for c1, c2 in itertools.combinations(sorted(self.noms_adm(r)), 2):
            if (K.dom_certain(LT, c1) and K.dom_certain(LT, c2)
                    and self.pairs_certainement_distincts(K.dom(LT, c1), K.dom(LT, c2))):
                return True
        return False

    def interne_possible(self, r) -> bool:
        """§ 6, « une distinction seulement possible ne réfute rien ; un `meme` qu'elle touche est vrai sous
        negation_autre_designation(meme(X,Y)) ». LECTURE : dans une classe, deux noms admissibles différents dont un couple de
        candidats est `distincts` (par des faits quelconques, aux alias quelconques près) sans que la distinction soit certaine."""
        if self.interne_certaine(r):
            return False
        K, LT = self.K, self.LT
        return any(K.distincts_entre(i, j, False)
                   for c1, c2 in itertools.combinations(sorted(self.noms_adm(r)), 2)
                   for i in K.dom(LT, c1) for j in K.dom(LT, c2))

    def lies(self, a, b) -> bool:
        return a == b or any(self.K.alias_quelconque(i, j) for i in self.K.dom(self.LT, a) for j in self.K.dom(self.LT, b))

    def distinction_supposee(self, r1, r2) -> bool:
        """§ 6, `distincts(X,Y)` sinon `distinction_supposee` (aucune clé commune et aucun candidat relié) : la distinction supposée
        de 0.3 où l'alias entre clés devient « une clé commune, ou un candidat relié »."""
        if r1 == r2:
            return False
        n1, n2 = self.noms_de_classe(r1), self.noms_de_classe(r2)
        if not n1 or not n2:
            return False
        if any(self.lies(a, b) for a in n1 for b in n2):
            return False
        return not any(self.lies(a, b) for a in self.noms_affirmes(r1) for b in self.noms_affirmes(r2))

    def valeur_contrainte(self, c, sigma):
        if not O.lie(c, sigma):
            return INCONNU
        t = c[0]
        if t == "meme":
            r1, r2 = sigma[c[1]], sigma[c[2]]
            neg = bool(O.distinction_etablie(self.g, r1, r2) or self.doc_certaine(r1, r2)
                       or (r1 == r2 and self.interne_certaine(r1)))
            return (int(r1 == r2), int(neg))
        if t == "distincts":
            r1, r2 = sigma[c[1]], sigma[c[2]]
            pos = r1 != r2 and bool(O.distinction_etablie(self.g, r1, r2) or self.doc_certaine(r1, r2)
                                    or self.distinction_supposee(r1, r2))
            return (int(pos), 0)
        return super().valeur_contrainte(c, sigma)

    def contrainte_certifiee(self, c, sigma):
        """Comme la tranche 1, plus : la justification d'un `distincts` documentaire ou supposé marque les deux classes tenues
        pour distinctes (INC-6), et un `meme` dans une classe que touche une distinction seulement possible est vrai sous
        `negation_autre_designation(meme(X,Y))` (§ 6). Rend None ou (hypothèses, prémisses, classes tenues pour distinctes)."""
        if c[0] == "nombre":
            return super().contrainte_certifiee(c, sigma)
        v = self.valeur_contrainte(c, sigma)
        if v != VRAI:
            return None
        if c[0] == "meme":
            r = sigma[c[1]]
            if self.interne_possible(r):
                x, y = ("v", c[1]), ("v", c[2])          # § 6 : X et Y sont les termes de la requête, comme dans distinction_supposee/4
                return ({("hyp", "designation", ("negation_autre_designation", ("meme", x, y))): set()}, [], None, "egalite")
            return ({}, [], None, "egalite")
        r1, r2 = sigma[c[1]], sigma[c[2]]
        etablies = [(a, b) for a, b in O.distinction_etablie(self.g, r1, r2)
                    if not self.existence_niee(a) and not self.existence_niee(b)]
        if O.LECTURES["distinction_niee"] == "etablie_prime" and O.distinction_etablie(self.g, r1, r2) and not etablies:
            return None
        # le 4e élément de chaque candidat est la SOURCE de la justification de la contrainte (campagne A, AFF-1 : seule une distinction
        # `documentaire` emploie des faits de K ; l'ordre de préférence à hypothèses égales est celui du § 6 : établie, documentaire, supposée)
        cands = [(*self.hyps_existence([a, b]), (r1, r2), "etablie") for a, b in etablies]      # INC-6 : toute contrainte distincts, tout fondement
        if self.doc_certaine(r1, r2):
            cands.append(({}, [], (r1, r2), "documentaire"))
        if self.distinction_supposee(r1, r2):
            n1, n2 = triee(self.noms_de_classe(r1)), triee(self.noms_de_classe(r2))
            h = ("hyp", "identite", ("distinction_supposee", ("v", c[1]), ("v", c[2]), Liste(n1), Liste(n2)))
            cands.append(({h: set()}, [], (r1, r2), "supposee"))
        return min(cands, key=lambda p: (len(p[0]), tuple(ko(h) for h in triee(p[0])))) if cands else None


# ---------------------------------------------------------------------------------------------------------
# 3. Le résultat d'une requête (§ 3.4 = § 4.4 de 0.3)
# ---------------------------------------------------------------------------------------------------------

@dataclass
class Vue04(O.Vue):
    """La vue de 0.3 (statut, certifiables [(selection, sigma, hypotheses)], contradictoires, non_certifiees, fausses), plus
    `details` : pour chaque certifiable, les candidats retenus (liens, S0, faits cités) ;
    `preuves` : les preuves du résultat (point 11), dans l'ordre standard des termes `preuve/6` (voir `preuves_du_resultat`)."""
    details: list = field(default_factory=list)
    preuves: list = field(default_factory=list)
    ctx: object = field(default=None, compare=False, repr=False)       # le contexte de l'évaluation (campagne A : `analyser`)


def terme_formule(f):
    """Un atome ou une contrainte de l'oracle, en terme (variables v(Nom)) : le format de `Atome` dans `j(Chemin, Atome, Appui)`
    (docs/NOYAU.md, § 5)."""
    V = lambda v: ("v", v)
    t = f[0]
    if t in ("type", "propriete", "evenement"):
        return (t, V(f[1]), f[2])
    if t == "nom":
        return ("nom", V(f[1]), Liste(f[2]))
    if t == "role":
        return ("role", V(f[1]), f[2], V(f[3]))
    if t == "relation":
        return ("relation", V(f[1]), f[2], V(f[3]))
    if t == "genre":
        return ("genre", f[1])
    if t in ("meme", "distincts"):
        return (t, V(f[1]), V(f[2]))
    if t == "nombre":
        return ("nombre", V(f[1]), f[2])
    raise ValueError(f)


def preuve_projetee(ctx: Ctx, regime: str, sel, sigma, hyps, combi):
    """Une preuve du résultat, au format `preuve/6` (docs/NOYAU_0_4.md, § 4) SANS `Id` ni `Versions` (les mêmes pour toutes les
    preuves d'un résultat, donc sans effet sur leur ordre) :
        p(Regime, Sigma, Justifications, Hypotheses)
    Sigma : [v(X)-Valeur, ...] ; Justifications : [j(Chemin, Atome, Appui), ...] dans l'ordre de la formule, Appui =
    appui(Assertion, Entite, Passage, Lien) pour un atome ; pour une contrainte, le seul atome `contrainte` (l'oracle ne modélise
    pas le détail de sa justification : cette partie n'est pas comparée). Hypotheses : la liste triée (sort/2)."""
    sg = trier_standard(("-", ("v", v), x) for v, x in sigma)
    candidats = iter(combi)
    js = []
    for chemin, x in sel:
        if O.est_atome(x):
            c = next(candidats)
            _, a, entite, _, lien = c.appui
            # le passage d'un rôle est celui de son événement (les deux moteurs le citent ainsi : un rôle n'a pas de passage propre)
            passage = ctx.passages.get(a[1] if isinstance(a, tuple) else a, "p")
            js.append(("j", Liste(chemin), terme_formule(x), ("appui", _terme_assertion(a), entite, passage, _atome_si_nul(lien))))
        else:
            js.append(("j", Liste(chemin), terme_formule(x), "contrainte"))
    return ("p", regime, Liste(sg), Liste(js), Liste(hyps))


def _atome_si_nul(terme):
    """Un composé sans argument (`('egal',)`) est l'atome `egal` (pas le composé `egal()`), pour l'ordre et pour l'export."""
    return terme[0] if isinstance(terme, tuple) and not isinstance(terme, Liste) and len(terme) == 1 else terme


def _terme_assertion(a):
    return a if isinstance(a, (str, int)) else ("role",) + tuple(a[1:])


def preuves_du_resultat(ctx: Ctx, f, statut: str, sols, details) -> list:
    """Point 11 (docs/NOYAU_0_4.md, « Corrections » 11 ; § 3.4, § 9) : les preuves d'un résultat, rangées dans l'ordre standard
    des termes `preuve/6`. Un résultat `etablie` rend les solutions sans hypothèse ; `etablie_sous_hypotheses`, toutes les solutions
    certifiables (elles ont toutes une hypothèse) ; les autres statuts n'ont pas de preuve. (Le contrat ne dit pas quelles solutions
    un résultat `etablie` rend : on retient celles que rendent les deux moteurs actuels, sans hypothèse.)"""
    if statut not in ("etablie", "etablie_sous_hypotheses"):
        return []
    atomes = [x for _, x in O.feuilles(f) if O.est_atome(x)]
    regime = "classement" if atomes and all(x[0] == "genre" for x in atomes) else "figuration"
    res = [preuve_projetee(ctx, regime, sel, sg, hyps, combi) for (sel, sg, hyps), combi in zip(sols, details)
           if statut == "etablie_sous_hypotheses" or not hyps]
    return trier_standard(res)


def solutions_certifiables(ctx: Ctx, f) -> tuple:
    sols, details = [], []
    for sel in O.selections(f):
        vs = sorted({v for _, x in sel for v in O.variables_feuille(x)})
        domaines = [O.domaine(ctx.g, f, v) for v in vs]
        atomes = [x for _, x in sel if O.est_atome(x)]
        contraintes = [x for _, x in sel if not O.est_atome(x)]
        for valeurs in itertools.product(*domaines):
            sigma = dict(zip(vs, valeurs))
            r = ctx.certification(atomes, contraintes, sigma)
            if r is not None:
                hyps, combi = r
                sols.append((sel, frozenset(sigma.items()), hyps))
                details.append(combi)
    return sols, details


def vue(g: O.Graphe, K: K04, requete, LT: str, LQ: str, ancrage: bool = True, inc=None,
        choix: str = "premier", passages=None, tranche: int = 1, inc6: str = "quelconques") -> Vue04:
    """§ 4.4 de 0.3 : mêmes substitutions, mêmes classes, même tableau des statuts ; une requête mal formée lève `O.MalFormee`.
    `tranche=2` : individus et noms propres (§ 6, `Ctx2`) ; un K qui viole INV-K5 (ou INV-K1, INV-X1 d'un fait d'individu) lève
    `KInvalide` : l'oracle le signale, il ne raisonne pas dessus.
    Campagne A (SPEC_CAMPAGNE_A, § 4.1), interrupteurs de DIAGNOSTIC, jamais le comportement par défaut : `choix="deux_phases"` (le
    critère A simulé, POLITIQUE_PREFERENCE.md, § 6.1 bis) ; `inc6="arete"` (INC-6^arête, § 2.3 : INC-6 calculée sur les composantes
    du graphe d'alias privé de ses arêtes réfutées ; tranche 2 seulement). Une valeur inconnue, ou `inc6` hors de la tranche 2, lève
    `HorsContrat` : jamais de repli silencieux."""
    f = requete
    if inc6 not in INC6_MODES:
        raise HorsContrat(("inc6_inconnu", inc6))
    if inc6 != "quelconques" and tranche != 2:
        raise HorsContrat(("inc6_hors_tranche_2", inc6))
    inc = tuple(inc) if inc is not None else ((1, 2, 3, 4) if tranche == 1 else (1, 2, 3, 4, 5, 6))     # INC-5, INC-6 : tranche 2
    defaut = O.defaut_de_forme(f)
    if defaut:
        raise O.MalFormee(defaut)
    if tranche == 2:
        erreurs = K.valider_individus()
        if erreurs:
            raise KInvalide(erreurs)
    ctx = Ctx2(g, K, LT, LQ, inc, choix, passages, inc6) if tranche == 2 else Ctx(g, K, LT, LQ, inc, choix, passages)
    sols, details = solutions_certifiables(ctx, f)
    contra, fausses, vraies_nc = [], [], []
    for sigma in O.substitutions_partielles(g, f):
        if ancrage and not ctx.ancree(f, sigma):
            continue
        v = ctx.valeur_formule(f, dict(sigma))
        if v == CONTRADICTOIRE:
            contra.append(sigma)
        elif v == FAUX:
            fausses.append(sigma)
        elif v == VRAI and not any(s_sol <= sigma for _, s_sol, _ in sols):
            vraies_nc.append(sigma)
    contra, fausses, vraies_nc = O.minimales(contra), O.minimales(fausses), O.minimales(vraies_nc)
    if any(not h for _, _, h in sols):
        s = "etablie"
    elif sols:
        s = "etablie_sous_hypotheses"
    elif contra:
        s = "contradictoire"
    elif vraies_nc:
        s = "non_certifiee"
    elif fausses:
        s = "ecartee"
    else:
        s = "inconnue"
    return Vue04(s, sols, contra, vraies_nc, fausses, details, preuves_du_resultat(ctx, f, s, sols, details), ctx)


def statut(g, K, requete, LT, LQ, **kw) -> str:
    try:
        return vue(g, K, requete, LT, LQ, **kw).statut
    except O.MalFormee:
        return "mal_formee"
    except KInvalide:
        return "k_invalide"


def solutions_classees(K, g, requete, options, version="0.4", **kw):
    """`solutions_classees(K, G, Q, Options, Vue)` (précision 1 de l'orchestrateur : options en dernier, `langue_requete(LQ)`
    obligatoire) : `options` est un dict {"langue_requete": LQ, "langue_texte": LT} (LT est celle de `doc/2` du graphe : ici
    donnée, l'oracle ne lit pas de `doc/2`). Rend la vue ; `version="0.3"` rend celle de oracle_noyau.py, tel quel (K est alors
    un O.Connaissances et les langues sont ignorées)."""
    if version == "0.3":
        return O.vue(g, K, requete)
    if "langue_requete" not in options:
        raise ValueError("options_invalides")
    return vue(g, K, requete, options["langue_texte"], options["langue_requete"], **kw)


# ---------------------------------------------------------------------------------------------------------
# 4. Le harnais des cas (tests/plunit/donnees_noyau04/cas_0_4.pl) : lecture des données, K, graphe, requête
# ---------------------------------------------------------------------------------------------------------

LECTEUR = r"""
:- initialization(principal, main).
% Lecteur de termes : charge le fichier de données (faits k04/2, k04_variante/4, cas04/11, mutation04/4) et l'écrit
% en littéraux Python (atome -> chaîne, composé -> tuple (nom, args...), liste -> liste). Aucun module du noyau n'est chargé.
principal :-
    getenv('ORACLE04_ENTREE', Entree), getenv('ORACLE04_SORTIE', Sortie),
    consult(Entree),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, "{~n", []),
          dump(S, 'k04', k04(_, _)), dump(S, 'variantes', k04_variante(_, _, _, _)),
          dump(S, 'cas', cas04(_, _, _, _, _, _, _, _, _, _, _)), dump(S, 'mutations', mutation04(_, _, _, _)),
          format(S, "}~n", []) ),
        close(S)).
dump(S, Nom, Tete) :-
    findall(Tete, catch(Tete, _, fail), Ts),
    format(S, "'~w': [", [Nom]),
    forall(nth1(I, Ts, T), ( ( I > 1 -> format(S, ",~n", []) ; true ), ecrire(S, T) )),
    format(S, "],~n", []).
ecrire(S, T) :- integer(T), !, format(S, "~d", [T]).
ecrire(S, T) :- atom(T), !, atom_codes(T, Cs), format(S, "'", []), forall(member(C, Cs), esc(S, C)), format(S, "'", []).
ecrire(S, T) :- string(T), !, string_codes(T, Cs), format(S, "'", []), forall(member(C, Cs), esc(S, C)), format(S, "'", []).
ecrire(S, T) :- is_list(T), !, format(S, "[", []),
    forall(nth1(I, T, X), ( ( I > 1 -> format(S, ", ", []) ; true ), ecrire(S, X) )), format(S, "]", []).
ecrire(S, T) :- compound(T), !, compound_name_arguments(T, N, As), format(S, "(", []), ecrire(S, N),
    forall(member(A, As), ( format(S, ", ", []), ecrire(S, A) )), format(S, ")", []).
ecrire(S, T) :- format(S, "'~q'", [T]).
esc(S, C) :- ( C == 92 -> format(S, "\\\\", []) ; C == 39 -> format(S, "\\'", []) ; C == 10 -> format(S, "\\n", [])
              ; put_char(S, C) ).
"""


def _vers_termes(x):
    """Un littéral Python lu du lecteur -> termes de ce module : les listes deviennent des `Liste`."""
    if isinstance(x, list):
        return Liste(_vers_termes(y) for y in x)
    if isinstance(x, tuple):
        return tuple(_vers_termes(y) for y in x)
    return x


def charger_donnees(chemin: str = CAS_0_4) -> dict:
    """Lit les données Prolog des cas, par swipl comme simple lecteur de termes. Rend
    {'k04': [(nom, faits)], 'variantes': [...], 'cas': [...], 'mutations': [...]}."""
    with tempfile.TemporaryDirectory(prefix="oracle04_") as rep:
        script, sortie = os.path.join(rep, "lecteur.pl"), os.path.join(rep, "donnees.txt")
        with open(script, "w", encoding="utf-8") as f:
            f.write(LECTEUR)
        env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", ORACLE04_ENTREE=chemin, ORACLE04_SORTIE=sortie)
        p = subprocess.run(["swipl", script], capture_output=True, text=True, env=env,
                           stdin=subprocess.DEVNULL, timeout=120)
        if p.returncode != 0 or not os.path.exists(sortie):
            raise RuntimeError(p.stderr[-2000:])
        with open(sortie, encoding="utf-8") as f:
            d = ast.literal_eval(f.read())
    return {k: [_vers_termes(t) for t in v] for k, v in d.items()}


def _langue_du_fait(fait) -> str:
    """Harnais : L est la langue du fait (sens/4, designe/3, exhaustif(sens(L,_,_)), exhaustif(designe(L,_))), sinon `toutes`."""
    if fait[0] == "sens":
        return fait[1]
    if fait[0] == "designe":
        return fait[1]
    if fait[0] == "exhaustif":
        return fait[1][1]
    return "toutes"


def fondement_de(marque, fait, *id_postulat):
    """Harnais : att / prop / cont / post -> le fondement du fait."""
    if marque == "att":
        return ("attestee", ("prov", "essai"))
    if marque == "prop":
        return ("hypothese", "connaissance_non_attestee", ("prov", "essai"), ("conditions", _langue_du_fait(fait), "essai"))
    if marque == "cont":
        return ("hypothese", "connaissance_contestee", ("prov", "essai", Liste(("j_essai_1", "j_essai_2"))),
                ("conditions", _langue_du_fait(fait), "essai"))
    if marque == "post":
        return ("postulat", id_postulat[0], ("prov", "essai"))
    raise ValueError(marque)


def construire_k(entrees, mode: str = "complet", nom: str = "k", lexique_partiel=(), cles=None) -> K04:
    """Le constructeur du harnais : `entrees` = [att(F) | prop(F) | cont(F) | post(Id, F)] ; un `inclus(A,B)` rend aussi
    `sous(A,B)` visible, avec son fondement ; concept(N) pour tout N cible d'un sens/4 ou argument d'un sous/inclus ;
    mode `attestees_seules` : les faits non certains retirés, et le mot retenu par langue (`K04.attestees_seules`).
    `lexique_partiel` (corr. 13) : les langues pour lesquelles K déclare `lexique_partiel/1` (aucune par défaut : D20 inchangé)."""
    sens, sous, inclus, exh, fond = set(), set(), set(), set(), {}
    designe, alias, distincts, exh_d = set(), set(), set(), set()
    lp = set(lexique_partiel)
    for e in entrees:
        marque = e[0]
        if marque == "lexique_partiel":
            # corr. 13 : l'entrée `lexique_partiel(L)` du harnais (cas_0_4.pl) n'est pas un fait de connaissance
            lp.add(e[1])
            continue
        fait = e[2] if marque == "post" else e[1]
        fond_f = fondement_de(marque, fait, *( [e[1]] if marque == "post" else []))
        if fait[0] == "sens":
            sens.add(tuple(fait[1:]))
            fond[("sens", *fait[1:])] = fond_f
        elif fait[0] == "sous":
            sous.add((fait[1], fait[2]))
            fond[("sous", fait[1], fait[2])] = fond_f
        elif fait[0] == "inclus":
            inclus.add((fait[1], fait[2]))
            sous.add((fait[1], fait[2]))
            fond[("inclus", fait[1], fait[2])] = fond_f
        elif fait[0] == "exhaustif":
            s = fait[1]
            if s[0] == "designe":                                       # tranche 2 : exhaustif(designe(L, Cle))
                exh_d.add(tuple(s[1:]))
            else:
                assert s[0] == "sens"
                exh.add(tuple(s[1:]))
            fond[("exhaustif", s)] = fond_f
        elif fait[0] == "designe":                                      # tranche 2 : designe(L, Cle, I)
            designe.add(tuple(fait[1:]))
            fond[tuple(fait)] = fond_f
        elif fait[0] == "alias":                                        # tranche 2 : alias(I1, I2), sur des identifiants
            alias.add(tuple(fait[1:]))
            fond[tuple(fait)] = fond_f
        elif fait[0] == "distincts":                                    # tranche 2 : distincts(I1, I2, Source)
            distincts.add(tuple(fait[1:]))
            fond[tuple(fait)] = fond_f
        else:
            raise ValueError(fait)
    concepts = {n for (_, _, _, n) in sens} | {x for p in sous for x in p}
    k = K04(sens, sous, inclus, exh, fond, concepts, None, "essai", f"essai_0_4({nom}, complet)", "complet", nom,
            lexique_partiel=frozenset(lp), ind_designe=designe, ind_alias=alias, ind_distincts=distincts, ind_exh=exh_d,
            cles_table=cles)
    return k.attestees_seules() if mode == "attestees_seules" else k


def construire_graphe(faits) -> O.Graphe:
    """Le graphe d'un cas : comme tests/plunit/test_noyau_semantique.pl (marqueurs neg/1, mod/2, por/2, enon/2 ; qualificatifs
    par défaut : pos, affirme, represente, auteur ; alternative_de(A, B)), plus texte/1 et doc/2 (ignorés ici : la langue
    du texte est un argument)."""
    entites, noms, props, evs, roles, rels, corefs, dis, nbs = [], [], [], [], [], [], [], [], []
    marq = {"neg": set(), "mod": {}, "por": {}, "enon": {}}
    alts = []
    for f in faits:
        t = f[0]
        if t == "entite":
            entites.append((f[1], f[2]))
        elif t == "nom":
            noms.append((f[1], f[2], f[3]))
        elif t == "propriete":
            props.append((f[1], f[2], f[3]))
        elif t == "evenement":
            evs.append((f[1], f[2]))
        elif t == "role":
            roles.append((f[1], f[2], f[3]))
        elif t == "relation":
            rels.append((f[1], f[2], f[3], f[4]))
        elif t == "coref":
            corefs.append((f[1], f[2]))
        elif t == "distinct":
            dis.append((f[1], f[2]))
        elif t == "nombre":
            nbs.append((f[1], f[2]))
        elif t == "neg":
            marq["neg"].add(f[1])
        elif t in ("mod", "por", "enon"):
            marq[t][f[1]] = f[2]
        elif t == "alternative_de":
            alts.append((f[1], f[2]))
        elif t in ("texte", "doc"):
            pass
        else:
            raise ValueError(f"fait de graphe inconnu : {f}")
    ids = ([e for e, _ in entites] + [v for v, _ in evs] + [a for a, _, _ in noms] + [a for a, _, _ in props]
           + [a for a, _, _, _ in rels])
    qualifs = {}
    for i in ids:
        q = marq["enon"].get(i, AUTEUR)
        if isinstance(q, tuple):
            q = ("cite", q[1])
        qualifs[i] = O.Qualif("neg" if i in marq["neg"] else "pos", marq["mod"].get(i, "affirme"),
                              marq["por"].get(i, "represente"), q)
    g = O.Graphe(entites=tuple(entites), noms=tuple(noms), proprietes=tuple(props), evenements=tuple(evs),
                 roles=tuple(roles), relations=tuple(rels), corefs=tuple(corefs), distincts=tuple(dis),
                 nombres=tuple(nbs), qualifs=tuple(sorted(qualifs.items())),
                 alternatives=tuple((f"g{i}", m) for i, m in enumerate(alts, 1)))
    erreurs = O.valider(g)
    if erreurs:
        raise ValueError(erreurs)
    return g


def construire_requete(r):
    """requete(Id, Formule) lu du lecteur -> tuples de l'oracle (v(x) -> 'x')."""
    def v(x):
        assert x[0] == "v"
        return x[1]

    def f(t):
        n = t[0]
        if n in ("et", "ou"):
            return (n, [f(x) for x in t[1]])
        if n in ("type", "propriete", "evenement"):
            return (n, v(t[1]), t[2])
        if n == "nom":
            return ("nom", v(t[1]), list(t[2]))
        if n == "role":
            return ("role", v(t[1]), t[2], v(t[3]))
        if n == "relation":
            return ("relation", v(t[1]), t[2], v(t[3]))
        if n == "genre":
            return ("genre", t[1])
        if n in ("meme", "distincts"):
            return (n, v(t[1]), v(t[2]))
        if n == "nombre":
            return ("nombre", v(t[1]), t[2])
        raise ValueError(t)
    assert r[0] == "requete"
    return f(r[2])


def k_des_donnees(donnees: dict, nom: str, mode: str) -> K04:
    """K du cas : `k04(Nom, Faits)` ou `k04_variante(Nom, Base, Retirer, Ajouter)` (les faits de Base, moins Retirer, plus Ajouter)."""
    bases = {t[1]: t[2] for t in donnees["k04"]}
    variantes = {t[1]: t for t in donnees["variantes"]}

    def faits(n):
        if n in bases:
            return list(bases[n])
        _, _, base, retirer, ajouter = variantes[n]
        return [e for e in faits(base) if e not in list(retirer)] + list(ajouter)
    return construire_k(faits(nom), mode, nom)


def executer_cas(donnees: dict, tranche: int = 1, inc=None) -> list:
    """Passe chaque cas de la tranche dans l'oracle (les cas de la tranche 2 avec la sémantique de la tranche 2) ; rend une liste de
    dicts {id, attendu, obtenu, hyps_obtenues, accord, remarque}."""
    sortie = []
    for (_, cid, tr, garanties, kn, mode, LT, LQ, faits, requete, attendu, pourquoi) in donnees["cas"]:
        if tr != tranche:
            continue
        K = k_des_donnees(donnees, kn, mode)
        assert not K.valider(), (cid, K.valider())
        g = construire_graphe(faits)
        q = construire_requete(requete)
        v = vue(g, K, q, LT, LQ, inc=inc, tranche=tranche)
        st_att, hyps_att = attendu[1], attendu[2]
        ok_statut = v.statut == st_att
        remarque = ""
        hyps_obt = None
        if v.statut in ("etablie", "etablie_sous_hypotheses"):
            # « chaque cas n'a qu'une solution certifiable » : on prend celle dont le statut vient (sans hypothèse, ou la première)
            sols = [h for _, _, h in v.certifiables]
            cand = [h for h in sols if not h] if v.statut == "etablie" else sols
            hyps_obt = Liste(cand[0])
            if len(set(sols)) > 1:
                remarque = f"{len(set(sols))} solutions certifiables distinctes"
        ok_hyps = True
        if st_att in ("etablie", "etablie_sous_hypotheses"):
            ok_hyps = hyps_obt is not None and tuple(hyps_obt) == tuple(hyps_att) if v.statut == st_att else False
        elif hyps_att != "sans_objet":
            ok_hyps = False
        sortie.append({"id": cid, "garanties": garanties, "statut_attendu": st_att, "statut_oracle": v.statut,
                       "hyps_attendues": hyps_att, "hyps_oracle": hyps_obt, "accord": ok_statut and ok_hyps,
                       "remarque": remarque, "vue": v})
    return sortie


# ---------------------------------------------------------------------------------------------------------
# 5. Le générateur de cas 0.4 (deux langues, homographes interlinguistiques, fondements, exhaustivités tirés)
# ---------------------------------------------------------------------------------------------------------

LANGUES = ("fr", "en")
MOTS = ("lion", "felin", "animal", "chat", "chair", "coin", "angle", "pain", "piano", "dragon", "monstre", "chien",
        "homme", "saint", "objet", "rouge", "tuer", "tient")
NOEUDS = tuple(f"c{i}" for i in range(1, 11))
NOMS_PROPRES = O.NOMS_PROPRES
CLES = O.CLES_DEMANDEES
PROPS04, PREDS04, RELS04 = ("rouge", "angle", "objet"), ("tuer", "chat", "coin"), ("tient", "pain", "chair")
PROV_GEN = ("prov", "gen")

# répartition des fondements d'un fait (§ 1.2)
POIDS_FONDEMENT = (("att", 0.55), ("post", 0.07), ("prop", 0.25), ("cont", 0.13))


def _tirer(rng, poids):
    x, c = rng.random(), 0.0
    for nom, p in poids:
        c += p
        if x < c:
            return nom
    return poids[-1][0]


def _fond_gen(marque, fait, ident=None):
    """Les fondements du harnais des cas (att, prop, cont, post) : les mêmes provenances, pour que les hypothèses d'un cas tiré
    et celles du même cas rejoué par le harnais soient identiques."""
    return fondement_de(marque, fait, f"gen:{ident}") if marque == "post" else fondement_de(marque, fait)


def k04_aleatoire(rng: random.Random, tout_certain: bool = False, regime: str = "mixte") -> K04:
    """Un K 0.4 tiré : deux langues, 18 mots, 10 nœuds ; des homographes (le même mot, des sens différents d'une langue à
    l'autre) et des cognats (les mêmes nœuds) ; des sens ouverts ; une hiérarchie presque acyclique avec quelques cycles ;
    des pas `inclus` et `sous` seul ; des fondements tirés (attesté, postulat, non attesté, contesté) ; des exhaustivités
    tirées, dont l'attestée seulement si tous ses sens le sont (INV-X1). Les faits sont les mêmes pour les quatre catégories.
    `tout_certain` : aucun fait non certain (§ 8 (iv))."""
    poids = (("att", 0.85), ("post", 0.15)) if tout_certain else (
        (("att", 0.88), ("post", 0.05), ("prop", 0.05), ("cont", 0.02)) if regime == "propre" else POIDS_FONDEMENT)
    p_exh = 0.9 if regime == "propre" else 0.55
    entrees = []                                   # (marque, fait, ident)
    n_id = itertools.count(1)
    sens_par = {}
    for w in MOTS:
        premiers = None
        for L in LANGUES:
            r = rng.random()
            if r < 0.12:
                continue
            if premiers is not None and rng.random() < 0.35:
                ns = list(premiers)                                   # cognat
            else:
                k = 1 if r < 0.55 else (2 if r < 0.88 else 3)
                ns = rng.sample(NOEUDS, k)
                if not tout_certain and rng.random() < 0.05:
                    ns[-1] = ("ouvert", f"o{next(n_id)}")             # un sens ouvert : un nœud sans aucun pas
            premiers = premiers or ns
            sens_par[(L, w)] = ns
    marques_sens = {}
    for (L, w), ns in sens_par.items():
        for n in ns:
            m = _tirer(rng, poids)
            if isinstance(n, tuple) and not tout_certain:
                m = rng.choice(("prop", "cont"))
            marques_sens[(L, w, n)] = (m, next(n_id))
    pas = []
    for i, a in enumerate(NOEUDS):
        k = _tirer(rng, (("0", 0.25), ("1", 0.5), ("2", 0.25)))
        for _ in range(int(k)):
            b = rng.choice(NOEUDS[i + 1:]) if rng.random() < 0.92 and i + 1 < len(NOEUDS) else rng.choice(NOEUDS)
            if a != b and (a, b) not in [(x, y) for x, y, _ in pas]:
                pas.append((a, b, "inclus" if rng.random() < 0.75 else "sous"))
    sens, sous, inclus, exh, fond = set(), set(), set(), set(), {}
    for (L, w, n), (m, ident) in marques_sens.items():
        for c in CATEGORIES:
            f = ("sens", L, c, w, n)
            sens.add((L, c, w, n))
            fond[f] = _fond_gen(m, f, ident)
    for a, b, nature in pas:
        m = _tirer(rng, poids)
        ident = next(n_id)
        f = (nature, a, b)
        sous.add((a, b))
        if nature == "inclus":
            inclus.add((a, b))
        fond[f] = _fond_gen(m, f, ident)
    for (L, w), ns in sens_par.items():
        if rng.random() < p_exh:
            tous_att = all(marques_sens[(L, w, n)][0] == "att" for n in ns)
            ps = poids if not tous_att else poids
            m = _tirer(rng, ps)
            if m == "att" and not tous_att:
                m = "post" if rng.random() < 0.5 else ("att" if tout_certain and False else "post")
            if tout_certain and m not in ("att", "post"):
                m = "post"
            for c in CATEGORIES:
                f = ("exhaustif", ("sens", L, c, w))
                exh.add((L, c, w))
                fond[f] = _fond_gen(m, f, next(n_id))
    concepts = {n for (_, _, _, n) in sens} | {x for p in sous for x in p}
    return K04(sens, sous, inclus, exh, fond, concepts, None, "essai", "gen_0_4", "complet", "gen")


# --- des gabarits qui éprouvent chaque incompatibilité et chaque classe de négation -----------------------------

def _mots_du_noeud(K, L, n):
    return sorted(w for (L2, c, w, n2) in K.sens if L2 == L and c == "n" and n2 == n)


def _type_pour(rng, K, LQ, n):
    """Un type de requête (langue LQ) qui a pour nœud n : le nœud lui-même (concept) ou un mot de LQ qui l'a pour sens."""
    mots = _mots_du_noeud(K, LQ, n)
    if mots and (rng.random() < 0.7 or isinstance(n, tuple)):
        return rng.choice(mots)
    return n if not isinstance(n, tuple) else rng.choice(MOTS)


def _graphe_entites(entites, niees=(), extra=None) -> O.Graphe:
    """Un graphe d'entités nues : [(id, tête)], dont les `niees` sont niées ; le reste par défaut (affirmé, de l'auteur)."""
    qualifs = {e: O.Qualif("neg" if e in niees else "pos") for e, _ in entites}
    return O.Graphe(entites=tuple(entites), qualifs=tuple(sorted(qualifs.items())))


def gabarit(rng: random.Random, K: K04, LT: str, LQ: str):
    """Un (graphe, requête) tiré selon un gabarit ; None si K n'a pas ce qu'il faut. Gabarits : `inc1` (un mot polysémique,
    deux types de sens différents, une variable), `inc2` (un sens de l'occurrence nié), `inc3` (un mot nié, polysémique,
    dont chaque sens touche l'un de deux atomes), `inc4` (une négation dont une connaissance supposée ferait l'appui),
    `nie` (une entité niée au-dessus ou au-dessous d'une entité affirmée), `retenu` (corr. 9, quand K a des mots retenus
    dans la langue du texte, avec ou sans sens attesté visible (corr. 10) : « un w » seul, « un w … pas de w », ou « un w … pas
    de u » avec un autre mot retenu u, la requête portant sur le type w ou sur un nœud qui l'inclut)."""
    kind = rng.choice(("inc1", "inc2", "inc3", "inc4", "nie", "nie"))
    anc = lambda n, k=(1, 2, 3): _marche(rng, K, n, k)
    ret = sorted({w for (L, c, w) in K.retenu if L == LT and c == "n"})
    if ret and rng.random() < 0.4:
        # corr. 10 : un mot retenu garde ses sens certains ; on tire dans deux groupes, avec et sans sens visible (le second
        # prend le repli `mot(L,W)` non exhaustif de la corr. 9), à parts égales quand les deux existent
        avec = [w for w in ret if K.sens_ou_mot(LT, "n", w) and not K.repli(LT, "n", w)]
        sans = [w for w in ret if K.repli(LT, "n", w)]
        groupe = rng.choice([g for g in (avec, sans) if g])
        w = rng.choice(groupe)
        if groupe is avec and (LQ != LT or rng.random() < 0.5):
            T = _type_pour(rng, K, LQ, anc(rng.choice(sorted(K.sens_ou_mot(LT, "n", w), key=ko)), (0, 1, 1, 2)))
        else:
            T = w if LQ == LT else _type_pour(rng, K, LQ, rng.choice(NOEUDS))
        v = rng.choice(("seul", "nie_meme", "nie_meme", "nie_autre"))
        if v == "seul":
            return _graphe_entites([("e1", w)]), ("type", "x", T)
        u = w if v == "nie_meme" else rng.choice(ret)
        return _graphe_entites([("e1", w), ("e2", u)], {"e2"}), ("type", "x", T)
    poly = sorted(w for w in MOTS if len([n for n in K.sens_ou_mot(LT, "n", w) if not isinstance(n, tuple)]) >= 2
                  and not K.repli(LT, "n", w))
    desc = lambda n, k=(0, 1, 2): _marche(rng, K, n, k, sens_inverse=True)
    sens = lambda w: sorted((n for n in K.sens_ou_mot(LT, "n", w) if not isinstance(n, tuple)), key=ko)
    if kind in ("inc1", "inc2", "inc3") and not poly:
        kind = "nie"
    if kind == "inc1":
        w = rng.choice(poly)
        s1, s2 = rng.sample(sens(w), 2)
        T1, T2 = _type_pour(rng, K, LQ, anc(s1)), _type_pour(rng, K, LQ, anc(s2))
        return _graphe_entites([("e1", w)]), ("et", [("type", "x", T1), ("type", "x", T2)])
    if kind == "inc2":
        w = rng.choice(poly)
        s1, s2 = rng.sample(sens(w), 2)
        T = _type_pour(rng, K, LQ, anc(s1, (0, 1, 2)))
        n_nie = anc(s1, (0, 1, 1, 2))
        mots = _mots_du_noeud(K, LT, n_nie)
        u = rng.choice(mots) if mots else rng.choice(MOTS)
        return _graphe_entites([("e1", w), ("e2", u)], {"e2"}), ("type", "x", T)
    if kind == "inc3":
        w2 = rng.choice(poly)
        s1, s2 = rng.sample(sens(w2), 2)
        a1, a2 = desc(s1), desc(s2)
        m1, m2 = _mots_du_noeud(K, LT, a1), _mots_du_noeud(K, LT, a2)
        if not m1 or not m2:
            return None
        h1, h2 = rng.choice(m1), rng.choice(m2)
        T1, T2 = _type_pour(rng, K, LQ, a1), _type_pour(rng, K, LQ, a2)
        return (_graphe_entites([("e1", h1), ("e2", h2), ("e3", w2)], {"e3"}),
                ("et", [("type", "x", T1), ("type", "y", T2)]))
    if kind == "inc4":
        h = rng.choice([w for w in MOTS if not K.repli(LT, "n", w)] or MOTS)
        n0 = rng.choice(sens(h)) if sens(h) else None
        if n0 is None:
            return None
        n1 = anc(n0, (1, 1, 2))
        n2 = anc(n1, (0, 1, 2))
        mots = _mots_du_noeud(K, LT, n1)
        d = rng.choice(mots) if mots else rng.choice(MOTS)
        return (_graphe_entites([("e1", h), ("e2", d)], {"e2"}), ("type", "x", _type_pour(rng, K, LQ, n2)))
    # nie
    h = rng.choice([w for w in MOTS if not K.repli(LT, "n", w)] or MOTS)
    ns = sens(h)
    n0 = rng.choice(ns) if ns else ("mot", LT, h)
    if rng.random() < 0.5:
        n_nie = anc(n0, (0, 1, 2)) if not isinstance(n0, tuple) else n0
        mots = _mots_du_noeud(K, LT, n_nie)
        u = rng.choice(mots) if mots else rng.choice(MOTS)
        T = _type_pour(rng, K, LQ, desc(n0, (0, 0, 1)))
        return _graphe_entites([("e1", h), ("e2", u)], {"e2"}), ("type", "x", T)
    n_nie = desc(n0, (0, 1, 2))
    mots = _mots_du_noeud(K, LT, n_nie)
    u = rng.choice(mots) if mots else rng.choice(MOTS)
    ent = [("e1", u), ("e2", h)]
    T = _type_pour(rng, K, LQ, anc(n_nie, (0, 1, 2)))
    return _graphe_entites(ent, {"e1"}), ("type", "x", T)


def gabarit_lexique_partiel(rng: random.Random, K: K04, LT: str, LQ: str):
    """Corr. 13 : un (graphe, requête) sur un mot sans `sens/4` de la langue du texte, quand LT est `lexique_partiel` et que la
    requête est dans la même langue : « un w » seul, « un w … pas de w » ou « un w … pas de u » (u : un mot quelconque), le type
    demandé étant w. None si K ne s'y prête pas. Tiré par un générateur à part (`cas_aleatoires_04`)."""
    if LQ != LT or not K.est_lexique_partiel(LT):
        return None
    sans = sorted(w for w in MOTS if K.repli(LT, "n", w))
    if not sans:
        return None
    w = rng.choice(sans)
    v = rng.choice(("seul", "nie_meme", "nie_meme", "nie_autre"))
    if v == "seul":
        return _graphe_entites([("e1", w)]), ("type", "x", w)
    u = w if v == "nie_meme" else rng.choice(MOTS)
    return _graphe_entites([("e1", w), ("e2", u)], {"e2"}), ("type", "x", w)


@dataclass
class Cas04:
    g: O.Graphe
    K: K04
    f: tuple
    LT: str
    LQ: str
    mode: str = "complet"
    tout_certain: bool = False
    K_complet: Optional[K04] = None      # le K avant la dérivation du mode (le harnais dérive `attestees_seules` lui-même)
    tranche: int = 1                     # 2 : sémantique de la tranche 2 (individus et noms propres)


def _qualif04(rng: random.Random, entite: bool = False) -> O.Qualif:
    """Les entités sont le plus souvent présentes (pour que les liens positifs aient des appuis), une sur cinq niée."""
    return O.Qualif(
        polarite="pos" if rng.random() < (0.78 if entite else 0.7) else "neg",
        modalite="affirme" if rng.random() < 0.94 else rng.choice(O.MODALITES[1:]),
        portee="represente" if rng.random() < 0.95 else rng.choice(O.PORTEES[1:]),
        enonciateur=AUTEUR if rng.random() < 0.92 else O.cite("z"))


def graphe_aleatoire_04(rng: random.Random) -> O.Graphe:
    """Comme `oracle_noyau.graphe_aleatoire`, sur le vocabulaire 0.4 (MOTS), avec plus de négations d'entités nues."""
    n_ent = rng.randint(1, 4)
    ents = [f"e{i}" for i in range(1, n_ent + 1)]
    entites = tuple((e, rng.choice(MOTS)) for e in ents)
    qualifs = {e: _qualif04(rng, True) for e in ents}
    compteur = itertools.count(1)
    noms = []
    for _ in range(rng.choice((0, 0, 1, 2, 3))):
        a = f"a{next(compteur)}"
        e, n = rng.choice(ents), rng.choice(NOMS_PROPRES)
        if noms and rng.random() < 0.25:
            e, n = rng.choice(noms)[1:]
        noms.append((a, e, n))
        qualifs[a] = _qualif04(rng)
    props = []
    for _ in range(rng.choice((0, 0, 1, 1, 2))):
        a = f"a{next(compteur)}"
        props.append((a, rng.choice(ents), rng.choice(PROPS04 + MOTS[:4])))
        qualifs[a] = _qualif04(rng)
    evs, roles = [], []
    for i in range(1, rng.choice((0, 1, 1, 2)) + 1):
        v = f"v{i}"
        evs.append((v, rng.choice(PREDS04 + ("lion",))))
        qualifs[v] = _qualif04(rng)
        if i == 2 and rng.random() < 0.5:
            for (_, r, e) in [x for x in roles if x[0] == "v1"]:
                if rng.random() < 0.85:
                    roles.append((v, r, e))
            continue
        for _ in range(rng.choice((0, 1, 2, 2))):
            r = (v, rng.choice(("agent", "agent", "patient", "theme")), rng.choice(ents))
            if r not in roles:
                roles.append(r)
    rels = []
    for _ in range(rng.choice((0, 0, 1, 1))):
        a = f"a{next(compteur)}"
        rels.append((a, rng.choice(ents), rng.choice(RELS04 + ("felin",)), rng.choice(ents)))
        qualifs[a] = _qualif04(rng)
    corefs = []
    if n_ent >= 2:
        for _ in range(rng.choice((0, 0, 1, 1))):
            p = tuple(rng.sample(ents, 2))
            if p not in corefs and p[::-1] not in corefs:
                corefs.append(p)
    dis = []
    if n_ent >= 2 and rng.random() < 0.2:
        p = tuple(rng.sample(ents, 2))
        if p not in corefs and p[::-1] not in corefs:
            dis.append(p)
    nbs = [(e, rng.randint(1, 3)) for e in ents if rng.random() < 0.15]
    ids = list(qualifs)
    alts = []
    if rng.random() < 0.08 and len(ids) >= 2:
        alts.append(("g1", tuple(rng.sample(ids, 2))))
    g = O.Graphe(entites=entites, noms=tuple(noms), proprietes=tuple(props), evenements=tuple(evs),
                 roles=tuple(roles), relations=tuple(rels), corefs=tuple(corefs), distincts=tuple(dis),
                 nombres=tuple(nbs), qualifs=tuple(sorted(qualifs.items())), alternatives=tuple(alts))
    assert not O.valider(g), O.valider(g)
    return g


def _predecesseurs(K):
    cache = K._cache("pred")
    if "p" not in cache:
        p = {}
        for a, voisins in K.succ_sous.items():
            for b, _ in voisins:
                p.setdefault(b, []).append(a)
        cache["p"] = p
    return cache["p"]


def _marche(rng, K, n, pas=(0, 1, 1, 2, 3), sens_inverse=False):
    pred = _predecesseurs(K) if sens_inverse else None
    for _ in range(rng.choice(pas)):
        suiv = [b for b in pred.get(n, ())] if sens_inverse else [b for b, _ in K.succ_sous.get(n, ())]
        if not suiv:
            break
        n = rng.choice(sorted(suiv, key=ko))
    return n


def _type_demande04(rng, g, K=None, LT=None, LQ=None):
    """Un type demandé : le plus souvent un type voisin d'un mot du graphe (marche aléatoire dans K, vers le haut ou vers le
    bas : un sens d'une tête, quelques pas, puis le nœud lui-même ou un mot de LQ qui l'a pour sens), sinon au hasard."""
    r = rng.random()
    if K is not None and r < 0.75 and g.entites:
        w = rng.choice(g.entites)[1]
        n = rng.choice(sorted(K.sens_ou_mot(LT, "n", w), key=ko))
        n = _marche(rng, K, n, sens_inverse=rng.random() < 0.3)
        if rng.random() < 0.35 and not isinstance(n, tuple):
            return n
        mots = [w2 for (L, c, w2, n2) in K.sens if L == LQ and c == "n" and n2 == n]
        if mots:
            return rng.choice(sorted(mots))
        return n if not isinstance(n, tuple) else rng.choice(MOTS)
    if r < 0.82:
        return rng.choice(NOEUDS)
    return rng.choice([t for _, t in g.entites] + list(MOTS))


def rapprocher_tetes(rng, g, K, LT):
    """Les têtes des entités d'un graphe tiré sont rapprochées dans la hiérarchie de K (une sur deux : un mot qui a pour sens un
    voisin, vers le haut ou vers le bas, d'un sens de la première tête) : sans cela, négations et liens ne se touchent presque jamais."""
    from dataclasses import replace
    if len(g.entites) < 2:
        return g
    base = rng.choice(sorted(K.sens_ou_mot(LT, "n", g.entites[0][1]), key=ko))
    nouvelles = [g.entites[0]]
    for e, t in g.entites[1:]:
        if rng.random() < 0.6:
            n = _marche(rng, K, base, (0, 0, 1, 1, 2), sens_inverse=rng.random() < 0.5)
            mots = sorted(w for (L, c, w, n2) in K.sens if L == LT and c == "n" and n2 == n)
            if mots:
                t = rng.choice(mots)
        nouvelles.append((e, t))
    return replace(g, entites=tuple(nouvelles))


def _atome04(rng, g, K=None, LT=None, LQ=None):
    x = rng.choice(("x", "x", "y"))
    y = "y" if x == "x" else "x"
    k = rng.random()
    if k < 0.42:
        return ("type", x, _type_demande04(rng, g, K, LT, LQ))
    if k < 0.50:
        return ("propriete", x, rng.choice([p for _, _, p in g.proprietes] + list(MOTS)) if g.proprietes
                else rng.choice(MOTS))
    if k < 0.57:
        return ("evenement", "e", rng.choice([p for _, p in g.evenements] + list(MOTS)) if g.evenements
                else rng.choice(MOTS))
    if k < 0.63:
        return ("role", "e", rng.choice(("agent", "patient", "theme")), x)
    if k < 0.70:
        return ("relation", x, rng.choice([r for _, _, r, _ in g.relations] + list(MOTS)) if g.relations
                else rng.choice(MOTS), y)
    if k < 0.74:
        return ("genre", rng.choice(MOTS))
    if k < 0.84:
        return ("nom", x, [rng.choice(CLES)])
    if k < 0.90:
        return ("meme", "x", "y")
    if k < 0.96:
        return ("distincts", "x", "y")
    return ("nombre", x, rng.randint(1, 3))


def requete_aleatoire_04(rng: random.Random, g: O.Graphe, K=None, LT=None, LQ=None):
    """Une requête bien formée. Plus d'une fois sur deux, des atomes de type sur les mêmes variables (les lectures conjointes,
    INC-1, INC-3) ; sinon une formule tirée comme `oracle_noyau.requete_aleatoire`."""
    if rng.random() < 0.55:
        n = rng.choice((1, 1, 2, 2, 3))
        corps = []
        for _ in range(n):
            x = "x" if rng.random() < 0.65 else "y"
            corps.append(("type", x, _type_demande04(rng, g, K, LT, LQ)))
        if rng.random() < 0.15:
            corps.append(("propriete", "x", rng.choice(MOTS)))
        f = ("et", corps) if len(corps) > 1 else corps[0]
        if O.bien_formee(f):
            return f
    for _ in range(200):
        f = _formule04(rng, g, rng.choice((1, 2, 2)), K, LT, LQ)
        if O.bien_formee(f):
            return f
    return ("type", "x", "lion")


def _formule04(rng, g, profondeur, K=None, LT=None, LQ=None):
    if profondeur == 0 or rng.random() < 0.3:
        return _atome04(rng, g, K, LT, LQ)
    op = rng.choice(("et", "et", "ou"))
    n = rng.randint(2, 3) if op == "ou" else rng.randint(1, 3)
    return (op, [_formule04(rng, g, profondeur - 1, K, LT, LQ) for _ in range(n)])


P_LEXIQUE_PARTIEL = 0.2     # la part des K tirés qui déclarent `lexique_partiel` (corr. 13) : une minorité, jamais la majorité


def lexique_partiel_tire(graine: int, i: int) -> frozenset:
    """Les langues `lexique_partiel` du K du cas i (corr. 13) : vides pour 80 % des cas ; sinon le français, l'anglais ou les
    deux (2 / 5, 2 / 5, 1 / 5). Tirées par un générateur À PART (graine, i), pour ne pas déplacer le flux du générateur
    principal : les graphes, K et requêtes tirés sont ceux d'avant le point 13."""
    r = random.Random(f"lexique_partiel:{graine}:{i}")
    if r.random() >= P_LEXIQUE_PARTIEL:
        return frozenset()
    x = r.random()
    return frozenset(("fr",) if x < 0.4 else ("en",) if x < 0.8 else LANGUES)


def cas_aleatoires_04(graine: int, n: int, tout_certain: bool = False, lexique_partiel: bool = True):
    """n cas à graine fixe : un `Cas04` (graphe, K, requête, LT, LQ, mode). Un K sur quatre est dans le mode
    `attestees_seules` (dérivé du K complet tiré) ; `tout_certain` : K sans aucun fait non certain. Un cas sur deux suit un
    gabarit (`gabarit`), les autres sont tirés au hasard (`graphe_aleatoire_04`, `requete_aleatoire_04`).
    Corr. 13 : un K sur cinq environ déclare `lexique_partiel` pour une langue ou deux (`lexique_partiel_tire`), dans les deux
    modes (et `gabarit_lexique_partiel`) ; jamais avec `tout_certain` (un K tout certain n'a aucune hypothèse de connaissance, § 8 (iv), et un repli
    `lexique_partiel` ajoute `sens_inventorie`) ; `lexique_partiel=False` rend les cas d'avant le point 13 (mesure)."""
    rng = random.Random(graine)
    for i in range(n):
        K = k04_aleatoire(rng, tout_certain, "propre" if rng.random() < 0.5 else "mixte")
        lp = lexique_partiel_tire(graine, i) if lexique_partiel and not tout_certain else frozenset()
        if lp:
            K = K.avec_lexique_partiel(lp)
        mode = "complet" if tout_certain or rng.random() < 0.75 else "attestees_seules"
        K_complet = K
        if mode == "attestees_seules":
            K = K.attestees_seules()
        LT = rng.choice(LANGUES)
        LQ = LT if rng.random() < 0.6 else rng.choice(LANGUES)
        gf = gabarit(rng, K, LT, LQ) if rng.random() < 0.5 else None
        if gf is None:
            g = graphe_aleatoire_04(rng)
            g = rapprocher_tetes(rng, g, K, LT)
            f = requete_aleatoire_04(rng, g, K, LT, LQ)
        else:
            g, f = gf
            assert O.bien_formee(f), f
        if lp:
            # corr. 13 : sur les K `lexique_partiel`, deux cas sur cinq reprennent un gabarit sur un mot sans `sens/4` (tiré par un
            # générateur à part : le flux principal, donc les cas des K sans `lexique_partiel`, ne bouge pas). Sans lui, un mot
            # du texte sans sens visible n'est presque jamais celui de la requête.
            rl = random.Random(f"gabarit_lexique_partiel:{graine}:{i}")
            alt = gabarit_lexique_partiel(rl, K, LT, LQ) if rl.random() < 0.4 else None
            if alt is not None:
                g, f = alt
        yield Cas04(g, K, f, LT, LQ, mode, tout_certain, K_complet)


def couverture_lexique_partiel(n: int = 1500, graine: int = 20261206) -> dict:
    """Corr. 13 : combien de cas tirés ont un K `lexique_partiel` (part du total), combien changent de statut ou d'hypothèses
    quand K est pris sans `lexique_partiel` (le repli D20 exhaustif, comme avant le point 13), combien portent un
    `sens_inventorie` ou une négation par lecture qu'ils n'avaient pas, et combien perdent un `contradictoire`/`etablie`."""
    res = {"cas": 0, "avec_lexique_partiel": 0, "mal_formes": 0, "change": 0, "change_statut": 0,
           "sens_inventorie_en_plus": 0, "negation_par_lecture_en_plus": 0, "transitions": {}}
    for cas in cas_aleatoires_04(graine, n):
        res["cas"] += 1
        if not cas.K.lexique_partiel:
            continue
        res["avec_lexique_partiel"] += 1
        try:
            v = vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            res["mal_formes"] += 1
            continue
        v0 = vue(cas.g, cas.K.avec_lexique_partiel(()), cas.f, cas.LT, cas.LQ)
        if (v.statut, sorted(v.certifiables, key=repr)) == (v0.statut, sorted(v0.certifiables, key=repr)):
            continue
        res["change"] += 1
        if v.statut != v0.statut:
            res["change_statut"] += 1
            t = f"{v0.statut} -> {v.statut}"
            res["transitions"][t] = res["transitions"].get(t, 0) + 1
        h1 = {h[2][0] for _, _, hs in v.certifiables for h in hs}
        h0 = {h[2][0] for _, _, hs in v0.certifiables for h in hs}
        res["sens_inventorie_en_plus"] += "sens_inventorie" in h1 - h0
        res["negation_par_lecture_en_plus"] += "negation_autre_sens" in h1 - h0
    return res


def couverture_retenu(n: int = 1500, graine: int = 20261206) -> dict:
    """Corr. 9 : combien de cas tirés ont des mots retenus, et combien changent de statut ou d'hypothèses quand K est pris
    sans `retenu` (retenu vide : le repli D20 exhaustif). Le différentiel n'exerce le point 9 que si ces comptes sont > 0."""
    res = {"cas": 0, "avec_retenu": 0, "difference": 0, "sens_inventorie_retenu": 0, "negation_par_retenu": 0}
    for cas in cas_aleatoires_04(graine, n):
        if not cas.K.retenu:
            continue
        res["cas"] += 1
        try:
            v = vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            continue
        sans = copy.copy(cas.K)
        sans.retenu = frozenset()
        sans._caches = {}
        v0 = vue(cas.g, sans, cas.f, cas.LT, cas.LQ)
        res["avec_retenu"] += 1
        diff = (v.statut, sorted(v.certifiables, key=repr)) != (v0.statut, sorted(v0.certifiables, key=repr))
        res["difference"] += diff
        for _, _, hyps in v.certifiables:
            for h in hyps:
                if h[2][0] == "sens_inventorie" and cas.K.est_retenu(cas.LT, "n", h[2][2]) and diff:
                    res["sens_inventorie_retenu"] += 1
                if h[2][0] == "negation_autre_sens" and diff:
                    res["negation_par_retenu"] += 1
    return res


def couverture_point_10(n: int = 1500, graine: int = 20261206) -> dict:
    """Corr. 10 : sur les cas tirés en `attestees_seules`, combien ont un K avec des mots retenus avec un sens visible (un sens
    attesté ou fondé par un postulat gardé) et sans sens visible (repli non exhaustif du point 9), et combien changent de statut
    ou d'hypothèses quand K est dérivé comme au point 9 seul (`attestees_seules(sens_attestes_gardes=False)`)."""
    res = {"cas_attestees_seules": 0, "k_retenu_avec_sens": 0, "k_retenu_sans_sens": 0, "texte_retenu_avec_sens": 0,
           "texte_retenu_sans_sens": 0, "change": 0, "change_statut": 0}
    for cas in cas_aleatoires_04(graine, n):
        if cas.mode != "attestees_seules":
            continue
        res["cas_attestees_seules"] += 1
        K, K9 = cas.K, cas.K_complet.attestees_seules(sens_attestes_gardes=False)
        avec = {r for r in K.retenu if K._idx.get(r)}
        sans = K.retenu - avec
        res["k_retenu_avec_sens"] += bool(avec)
        res["k_retenu_sans_sens"] += bool(sans)
        tetes = {(cas.LT, "n", t) for _, t in cas.g.entites}
        res["texte_retenu_avec_sens"] += bool(tetes & avec)
        res["texte_retenu_sans_sens"] += bool(tetes & sans)
        try:
            v, v9 = vue(cas.g, K, cas.f, cas.LT, cas.LQ), vue(cas.g, K9, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            continue
        if (v.statut, sorted(v.certifiables, key=repr)) != (v9.statut, sorted(v9.certifiables, key=repr)):
            res["change"] += 1
            res["change_statut"] += v.statut != v9.statut
    return res


# ---------------------------------------------------------------------------------------------------------
# 5 bis. Le générateur de cas de la tranche 2 (individus, alias, distinctions, exhaustivités de désignation tirés)
# ---------------------------------------------------------------------------------------------------------

# (forme d'origine, clé) : les clés sont les majuscules de la forme (comme le harnais : `cle_de_nom(X, C) :- upcase_atom(X, C)`),
# sauf « Pâris », que K normalise comme « Paris » (CLES_T2) : deux formes d'origine d'une même clé PARIS (« Pâris » / « Paris »), et
# une troisième, « paris », qui n'en diffère que par la casse.
FORMES_T2 = (("David", "DAVID"), ("Goliath", "GOLIATH"), ("Saül", "SAÜL"), ("Pierre", "PIERRE"), ("Peter", "PETER"),
             ("Jésus", "JÉSUS"), ("Christ", "CHRIST"), ("Paris", "PARIS"), ("paris", "PARIS"), ("Pâris", "PARIS"),
             ("Abel", "ABEL"), ("Cain", "CAIN"), ("Tobie", "TOBIE"))
CLES_T2 = {"Pâris": "PARIS"}
CLES_NOMS_T2 = tuple(sorted({c for _, c in FORMES_T2}))
SOURCES_T2 = ("bible", "catalogue")


def _marque_t2(rng, tout_certain: bool) -> str:
    return _tirer(rng, (("att", 0.85), ("post", 0.15)) if tout_certain else POIDS_FONDEMENT)


def _nom_atome_t2(rng, cles, deux=0.2):
    ks = [rng.choice(cles)]
    if rng.random() < deux:
        k2 = rng.choice(cles)
        if k2 not in ks:
            ks.append(k2)
    return ks


def graphe_aleatoire_t2(rng: random.Random) -> O.Graphe:
    """Un graphe de noms propres : 1 à 3 entités, des assertions de nom (dont des négatives, des mêmes formes niées, des formes
    différentes d'une même clé, des énonciateurs cités), des coréférences (une classe a alors plusieurs noms : INC-5, INC-6), des
    distinctions du texte."""
    n_ent = rng.choice((1, 2, 2, 3))
    ents = [f"e{i}" for i in range(1, n_ent + 1)]
    entites = tuple((e, rng.choice(("homme", "homme", "saint", "lion"))) for e in ents)
    qualifs = {e: O.Qualif("pos" if rng.random() < 0.92 else "neg", "affirme" if rng.random() < 0.96 else "probable",
                           "represente", AUTEUR if rng.random() < 0.94 else O.cite("z")) for e in ents}
    theme = rng.sample(FORMES_T2, rng.randint(3, 5))
    noms, compteur = [], itertools.count(1)

    def qn(neg):
        return O.Qualif("neg" if neg else "pos", "affirme" if rng.random() < 0.95 else rng.choice(O.MODALITES[1:]),
                        "represente" if rng.random() < 0.95 else rng.choice(O.PORTEES[1:]),
                        AUTEUR if rng.random() < 0.93 else O.cite("z"))
    for e in ents:
        for _ in range(rng.choice((1, 1, 1, 2, 2, 3)) if rng.random() < 0.88 else 0):
            a = f"a{next(compteur)}"
            noms.append((a, e, rng.choice(theme)[0]))
            qualifs[a] = qn(rng.random() < 0.18)
    if noms and rng.random() < 0.18:                              # le même nom, de la même forme d'origine, nié (contestation certaine)
        a0, e0, f0 = rng.choice(noms)
        a = f"a{next(compteur)}"
        noms.append((a, e0, f0))
        qualifs[a] = qn(qualifs[a0].polarite == "pos")
    if noms and rng.random() < 0.15:                              # une autre forme de la même clé, niée (« paris » / « Pâris »)
        a0, e0, f0 = rng.choice(noms)
        cle0 = CLES_T2.get(f0, f0.upper())
        autres = [f for f, c in FORMES_T2 if c == cle0 and f != f0]
        if autres:
            a = f"a{next(compteur)}"
            noms.append((a, e0, rng.choice(autres)))
            qualifs[a] = qn(True)
    corefs = []
    if n_ent >= 2 and rng.random() < 0.3:
        corefs.append(tuple(rng.sample(ents, 2)))
    dis = []
    if n_ent >= 2 and rng.random() < 0.12:
        p = tuple(rng.sample(ents, 2))
        if p not in corefs and p[::-1] not in corefs:
            dis.append(p)
    g = O.Graphe(entites=entites, noms=tuple(noms), corefs=tuple(corefs), distincts=tuple(dis),
                 qualifs=tuple(sorted(qualifs.items())))
    assert not O.valider(g), O.valider(g)
    return g


COUSINS_T2 = {"PIERRE": "PETER", "PETER": "PIERRE", "JÉSUS": "CHRIST", "CHRIST": "JÉSUS", "DAVID": "GOLIATH", "GOLIATH": "DAVID",
              "ABEL": "CAIN", "CAIN": "ABEL"}


def requete_aleatoire_t2(rng: random.Random, g: O.Graphe, cles_texte=None, cles_dem=None):
    """Une requête de noms (bien formée) : un atome `nom`, deux atomes `nom` sur la même variable ou sur deux (avec `meme` ou
    `distincts`, ou l'un ou l'autre en `ou`), une disjonction, ou un type et un nom. Les clés demandées sont, le plus souvent, celles
    d'un nom de la classe visée (ou son « cousin » : « Pierre » / « Peter »), pour que les noms aient des appuis."""
    classes = {}
    for a, e, nm in g.noms:
        classes.setdefault(O.representant(g, e), []).append(CLES_T2.get(nm, nm.upper()))
    reps = sorted(classes) or [O.representant(g, g.entites[0][0])]

    def cle_de(r):
        mots = classes.get(r) or list(CLES_NOMS_T2)
        k = rng.random()
        c = rng.choice(mots)
        if k < 0.55:
            return c
        if k < 0.80:
            return COUSINS_T2.get(c, c)
        return rng.choice(CLES_NOMS_T2)

    def ks(r):
        out = [cle_de(r)]
        if rng.random() < 0.18:
            c2 = cle_de(rng.choice(reps))
            if c2 not in out:
                out.append(c2)
        return out
    rx = rng.choice(reps)
    ry = rng.choice([r for r in reps if r != rx] or reps) if rng.random() < 0.85 else rx
    k = rng.random()
    if k < 0.25:
        f = ("nom", "x", ks(rx))
    elif k < 0.35:
        f = ("ou", [("nom", "x", ks(rx)), ("nom", "x", ks(rx))])
    elif k < 0.42:
        f = ("et", [("type", "x", rng.choice(("homme", "saint", "lion"))), ("nom", "x", ks(rx))])
    elif k < 0.52:
        f = ("et", [("nom", "x", ks(rx)), ("nom", "x", ks(rx))])
    elif k < 0.64:
        f = ("et", [("nom", "x", ks(rx)), ("nom", "y", ks(ry))])
    else:
        c = rng.choice(("meme", "distincts", "meme", "distincts", "ou"))
        if c == "ou":
            f = ("et", [("nom", "x", ks(rx)), ("nom", "y", ks(ry)), ("ou", [("meme", "x", "y"), ("distincts", "x", "y")])])
        else:
            f = ("et", [("nom", "x", ks(rx)), ("nom", "y", ks(ry)), (c, "x", "y")])
    assert O.bien_formee(f), f
    return f


def _cles_f(f) -> list:
    return [c for _, x in O.feuilles(f) if x[0] == "nom" for c in x[2]]


def individus_aleatoires_t2(rng: random.Random, LT: str, LQ: str, g: O.Graphe, f, mode: str, tout_certain: bool = False,
                            invalide: bool = False) -> dict:
    """Les faits d'individus d'un K tiré pour le graphe g et la requête f : {fait: (marque, identifiant)}, marque att | post | prop |
    cont. Ce que le tirage comprend (chaque cas n'a pas tout) :
      - des désignations par (langue, clé) : plusieurs individus pour une clé (« Pierre »), la clé PARIS qui désigne deux individus
        (« Pâris » / « Paris » : deux individus de même clé), des homographes interlangues qui désignent des individus différents d'une
        langue à l'autre, sans polysémie ;
      - des ponts entre les noms du texte et les clés demandées (un individu commun, ou un alias) ;
      - des chaînes d'alias de 3 à 6 identifiants entre une désignation du texte et une désignation de la requête ;
      - des alias et des distinctions au hasard ; des exhaustivités de désignation tirées ;
      - trois scénarios ciblés : une distinction documentaire certaine entre deux classes (« David » / « Goliath ») ; une distinction
        certaine entre deux noms d'une même classe (`meme` : (1,1)) ; un nom nié dont la négation est certaine ; INC-6 et INC-5 : `gabarit_inc6_t2`, `gabarit_inc5_t2` (6 % des cas chacun) ;
      - `invalide` : un alias certain entre deux individus certainement distincts (INV-K5, que le compilateur refuse).
    Contraintes du tirage : un `exhaustif(designe(L,C))` attesté n'a que des membres attestés (INV-X1) ; un exhaustif postulé peut
    avoir des membres non certains (en `attestees_seules`, la clé qui perd un `designe` perd son exhaustif : § 6, INV-K4 étendu)."""
    faits = {}
    n_id = itertools.count(1)

    def put(fait, marque=None, force=False):
        if fait in faits and not force:
            return
        faits[fait] = (marque or _marque_t2(rng, tout_certain), next(n_id))

    cle_f = lambda nm: CLES_T2.get(nm, nm.upper())
    classes = {}
    for a, e, nm in g.noms:
        classes.setdefault(O.representant(g, e), []).append(cle_f(nm))
    atomes = [x for _, x in O.feuilles(f) if x[0] == "nom"]
    cles_texte = sorted({c for cs in classes.values() for c in cs})
    cles_dem = sorted({k for x in atomes for k in x[2]})
    inds = [f"i{k}" for k in range(1, rng.randint(4, 9) + 1)]
    cles = sorted(set(cles_texte) | set(cles_dem) | set(rng.sample(CLES_NOMS_T2, 3)))
    for c in cles:
        premiers = None
        for L in LANGUES:
            if rng.random() < 0.25:
                continue
            if premiers is not None and rng.random() < 0.6:
                ns = list(premiers)                                # les mêmes individus d'une langue à l'autre
            elif c == "PARIS" and rng.random() < 0.8:
                ns = rng.sample(inds, 2)                           # « Pâris » et « Paris » : deux individus d'une même clé
            else:
                ns = rng.sample(inds, 1 if rng.random() < 0.75 else 2)   # sinon : un homographe de l'autre langue, sans polysémie
            premiers = premiers or ns
            for i in ns:
                put(("designe", L, c, i))
    for cq in cles_dem:                                            # des ponts : un individu commun, ou un alias
        if cles_texte and rng.random() < 0.7:
            ct = rng.choice(cles_texte)
            i = rng.choice(inds)
            put(("designe", LT, ct, i))
            if rng.random() < 0.55:
                put(("designe", LQ, cq, i))
            else:
                j = rng.choice([x for x in inds if x != i] or inds)
                put(("designe", LQ, cq, j))
                if j != i and ("alias", j, i) not in faits:
                    put(("alias", i, j))
    if rng.random() < 0.45 and cles_texte and cles_dem:           # une chaîne d'alias longue
        ln = rng.randint(3, 6)
        chaine = [f"i{k}" for k in rng.sample(range(1, 40), ln)]
        for a, b in zip(chaine, chaine[1:]):
            put(("alias", a, b) if rng.random() < 0.6 else ("alias", b, a), "att" if rng.random() < 0.6 else None)
        put(("designe", LT, rng.choice(cles_texte), chaine[0]), "att" if rng.random() < 0.5 else None, True)
        put(("designe", LQ, rng.choice(cles_dem), chaine[-1]), "att" if rng.random() < 0.5 else None, True)
    for _ in range(rng.choice((0, 1, 1, 2, 3))):                   # des alias au hasard (une seule orientation par paire)
        a, b = rng.sample(inds, 2)
        if ("alias", b, a) not in faits:
            put(("alias", a, b))
    for _ in range(rng.choice((0, 1, 1, 2))):                      # des distinctions au hasard
        a, b = rng.sample(inds, 2)
        if ("distincts", b, a, "bible") not in faits:
            put(("distincts", a, b, rng.choice(SOURCES_T2)))

    def clore(L, c, individus, marque="att"):
        """La désignation (L, c) est exactement `individus`, certaine et exhaustive."""
        for k in [k for k in faits if k[0] == "designe" and k[1:3] == (L, c)]:
            del faits[k]
        for i in individus:
            put(("designe", L, c, i), marque, True)
        put(("exhaustif", ("designe", L, c)), marque, True)

    reps = sorted(classes)
    if len(reps) >= 2 and rng.random() < 0.4:                      # David / Goliath : deux classes, certainement distinctes
        ra, rb = rng.sample(reps, 2)
        ia, ib = rng.sample([f"d{k}" for k in range(1, 5)], 2)
        for r, i in ((ra, ia), (rb, ib)):
            for c in set(classes[r]):
                clore(LT, c, [i])
        put(("distincts", ia, ib, rng.choice(SOURCES_T2)), "att" if rng.random() < 0.85 else None, True)
    for r in reps:                                                 # deux noms d'une même classe, certainement distincts
        ks = sorted(set(classes[r]))
        if len(ks) >= 2 and rng.random() < 0.3:
            c1, c2 = rng.sample(ks, 2)
            clore(LT, c1, ["j1"])
            clore(LT, c2, ["j2"])
            put(("distincts", "j1", "j2", "bible"), "att", True)
    negs = [(a, cle_f(nm)) for a, e, nm in g.noms if g.qualif(a).polarite == "neg"]
    if negs and cles_dem and rng.random() < 0.4:                   # un nom nié, d'une négation certaine
        a, cn = rng.choice(negs)
        k = rng.choice(cles_dem)
        clore(LT, cn, ["n1"])
        clore(LQ, k, ["n1"])
    ouverts = set()
    # les exhaustivités de désignation, tirées
    for (L, c) in sorted({k[1:3] for k in faits if k[0] == "designe"}):
        if ("exhaustif", ("designe", L, c)) not in faits and (L, c) not in ouverts \
                and rng.random() < (0.5 if not tout_certain else 0.6):
            put(("exhaustif", ("designe", L, c)))
    if rng.random() < 0.08:                                        # exhaustif d'une désignation vide
        L, c = rng.choice(LANGUES), rng.choice(CLES_NOMS_T2)
        if not any(k[0] == "designe" and k[1:3] == (L, c) for k in faits):
            put(("exhaustif", ("designe", L, c)))
    # normalisation des fondements d'un exhaustif (INV-X1, et le choix du tirage pour le mode)
    for f_ in sorted([k for k in faits if k[0] == "exhaustif"], key=ko):
        _, L, c = f_[1]
        membres = [faits[k][0] for k in faits if k[0] == "designe" and k[1:3] == (L, c)]
        m = faits[f_][0]
        tous_att = all(x == "att" for x in membres)
        tous_certains = all(x in ("att", "post") for x in membres)
        if tout_certain:
            m = "att" if tous_att and m == "att" else "post"
        elif m == "att" and not tous_att:
            m = "post" if tous_certains else rng.choice(("prop", "cont"))
        elif m == "post" and not tous_certains and not rng.random() < 0.15:     # une clôture postulée sur un domaine non certain (E2)
            m = rng.choice(("prop", "cont"))
        faits[f_] = (m, faits[f_][1])
    if invalide:                                                   # INV-K5 : un alias certain entre deux individus certainement distincts
        a, b = rng.sample(inds, 2)
        for f_ in [k for k in faits if k[0] in ("alias", "distincts") and {k[1], k[2]} == {a, b}]:
            del faits[f_]
        put(("alias", a, b), "att", True)
        put(("distincts", a, b, "bible"), "att", True)
    return faits


def gabarit_inc6_t2(rng: random.Random, LT: str, LQ: str, tout_certain: bool = False):
    """Un gabarit d'INC-6 étendue (§ 6, arbitrage, suite : toute contrainte `distincts`, tout fondement, tout appui de nom) : deux classes
    que le graphe dit distinctes (`distinct/2`), dont les noms demandés « ka » et « kb » (le même, ou deux clés que K fait désigner
    un même individu) ont pour candidats, dans LT et dans LQ, ce même individu (désignations closes ou non, tirées). Rend
    (graphe, requête, faits) ; `faits` : {fait: (marque, identité)}."""
    ka = rng.choice(("SAUL", "DAVID", "PIERRE", "TOBIE"))
    kb = ka if rng.random() < 0.5 else rng.choice(("SIMON", "GOLIATH", "JEAN"))
    g = construire_graphe([("entite", "e1", "homme", "p1"), ("nom", "a1", "e1", ka.capitalize(), "p1"),
                           ("entite", "e2", "homme", "p2"), ("nom", "a2", "e2", kb.capitalize(), "p2"), ("distinct", "e1", "e2")])
    f = ("et", [("nom", "x", [ka]), ("nom", "y", [kb]), ("distincts", "x", "y")])
    marque = lambda: "att" if rng.random() < 0.7 else rng.choice(("post",) if tout_certain else ("post", "prop", "cont"))
    faits, n = {}, itertools.count(1)

    def put(fait, m):
        faits[fait] = (m, next(n))
    for k in sorted({ka, kb}):
        for L in sorted({LT, LQ}):
            put(("designe", L, k, "u1"), marque())
    for k in sorted({ka, kb}):                                       # des clôtures, avec leurs membres certains (INV-X1)
        for L in sorted({LT, LQ}):
            if rng.random() < 0.5 and faits[("designe", L, k, "u1")][0] in ("att", "post"):
                put(("exhaustif", ("designe", L, k)), "att" if faits[("designe", L, k, "u1")][0] == "att" else "post")
    return g, f, faits


def gabarit_inc5_t2(rng: random.Random, LT: str, LQ: str, tout_certain: bool = False):
    """Un gabarit d'INC-5 étendue (§ 6, c4473a2 : tous les appuis de nom) : une classe à deux noms « ka » et « kb » que K fait désigner,
    dans LT et dans LQ, deux individus sans lien (désignations closes ou non, tirées) ; la requête demande les deux. Avec un alias
    tiré entre les deux individus (une fois sur cinq), plus d'incompatibilité. Rend (graphe, requête, faits)."""
    ka, kb = rng.sample(("SAUL", "DAVID", "PIERRE", "TOBIE", "SIMON", "JEAN"), 2)
    g = construire_graphe([("entite", "e1", "homme", "p1"), ("nom", "a1", "e1", ka.capitalize(), "p1"),
                           ("nom", "a2", "e1", kb.capitalize(), "p1")])
    f = ("et", [("nom", "x", [ka]), ("nom", "x", [kb])])
    marque = lambda: "att" if rng.random() < 0.7 else rng.choice(("post",) if tout_certain else ("post", "prop", "cont"))
    faits, n = {}, itertools.count(1)

    def put(fait, m):
        faits[fait] = (m, next(n))
    for k, i in ((ka, "u1"), (kb, "u2")):
        for L in sorted({LT, LQ}):
            put(("designe", L, k, i), marque())
            if rng.random() < 0.5 and faits[("designe", L, k, i)][0] in ("att", "post"):
                put(("exhaustif", ("designe", L, k)), "att" if faits[("designe", L, k, i)][0] == "att" else "post")
    if rng.random() < 0.2:
        put(("alias", "u1", "u2"), marque())
    return g, f, faits


def gabarit_double_alias_t2(rng: random.Random, LT: str, LQ: str, tout_certain: bool = False):
    """Un gabarit des DEUX orientations d'un même alias (alias(a, b) ET alias(b, a), fondements tirés indépendamment : le § 6 nomme le pas
    selon le fondement et l'ordre, « en commençant par alias(A, B) ») : une classe au nom « ka » que K fait désigner `ia` dans LT, une
    requête sur « kb » que K fait désigner `ib` dans LQ ; une distinction `distincts(ia, ib)` ou `distincts(ib, ia)` de fondement tiré (ou
    aucune) ; des clôtures tirées. Aucun générateur ne tirait ces K (un seul fait d'alias par paire) : B4 et B5 en dépendent (revue finale,
    D1). Rend (graphe, requête, faits)."""
    ka, kb = rng.sample(("ABEL", "CAIN", "DAVID", "GOLIATH", "SAUL", "JEAN"), 2)
    deux_noms = rng.random() < 0.4          # B5 : la classe porte les deux noms, la requête demande les deux (INC-5 sur deux appuis)
    noms = [("nom", "a1", "e1", ka.capitalize(), "p1")] + ([("nom", "a2", "e1", kb.capitalize(), "p1")] if deux_noms else [])
    g = construire_graphe([("entite", "e1", "homme", "p1")] + noms)
    f = ("et", [("nom", "x", [ka]), ("nom", "x", [kb])]) if deux_noms or rng.random() < 0.3 else ("nom", "x", [kb])
    marque = lambda: "att" if rng.random() < 0.35 else rng.choice(("post",) if tout_certain else ("post", "prop", "cont", "prop"))
    faits, n = {}, itertools.count(1)

    def put(fait, m):
        faits[fait] = (m, next(n))
    put(("designe", LT, ka, "ia"), "att")
    put(("designe", LQ, kb, "ib"), "att")
    if deux_noms:
        put(("designe", LT, kb, "ib"), "att")
        put(("designe", LQ, ka, "ia"), "att")
    for k, L in ((ka, LT), (kb, LQ)):
        if rng.random() < 0.5:
            put(("exhaustif", ("designe", L, k)), rng.choice(("att", "post")))
    put(("alias", "ia", "ib"), marque())
    put(("alias", "ib", "ia"), marque())
    r = rng.random()
    if r < 0.8:
        a, b = ("ia", "ib") if r < 0.4 else ("ib", "ia")
        put(("distincts", a, b, "bible"), marque())
    return g, f, faits


def cas_aleatoires_t2_double_alias(graine: int, n: int, tout_certain: bool = False):
    """n cas à graine fixe de `gabarit_double_alias_t2` (un `Cas04` de `tranche=2`, mode `complet`), avec un K lexical tiré comme en
    tranche 2. Séparé de `cas_aleatoires_t2` pour ne pas déplacer ses tirages (ses tests ont des graines fixes). Les K qu'INV-K5 refuserait
    (alias certain et distinction certaine) sont réparés comme ailleurs (`k04_avec_individus`) : les moteurs ne reçoivent que des K valides."""
    for i in range(n):
        rng = random.Random(f"t2da:{graine}:{i}")
        K0 = k04_aleatoire(rng, tout_certain, "propre")
        LT = rng.choice(LANGUES)
        LQ = LT if rng.random() < 0.6 else rng.choice(LANGUES)
        g, f, faits = gabarit_double_alias_t2(rng, LT, LQ, tout_certain)
        K = k04_avec_individus(K0, faits)
        yield Cas04(g, K, f, LT, LQ, "complet", tout_certain, K, tranche=2)


def k04_avec_individus(K: K04, faits: dict, reparer: bool = True) -> K04:
    """Le K plus ses individus. `reparer` : une distinction certaine qui contredit un alias certain (INV-K5) sans l'avoir voulu est
    retirée (le tirage ne produit un K invalide que s'il le demande)."""
    fo = {f: _fond_gen(m, f, ident) for f, (m, ident) in faits.items()}
    k = K.avec_individus(fo, CLES_T2)
    while reparer:
        fautes = [e for e in k.valider_individus() if e[0] == "INV-K5"]
        if not fautes:
            break
        for (_, a, b, src) in fautes:
            fo.pop(("distincts", a, b, src), None)
        k = K.avec_individus(fo, CLES_T2)
    return k


def cas_aleatoires_t2(graine: int, n: int, tout_certain: bool = False, invalides: bool = True):
    """n cas de la tranche 2 à graine fixe (un `Cas04` de `tranche=2`) : un K lexical tiré comme en tranche 1 (deux langues, mots
    homographes, fondements), plus des individus (`individus_aleatoires_t2`), dans le mode `complet` (3 cas sur 4) ou
    `attestees_seules` (dérivé du K complet) ; un graphe de noms propres et une requête de noms ; LT, LQ tirées. Chaque cas a son
    propre générateur (graine, i) : un cas ne déplace pas les autres. `invalides` : 1 cas sur 25 environ porte un alias certain entre
    deux individus certainement distincts (INV-K5) : `vue(..., tranche=2)` lève alors `KInvalide`.
    Un cas sur trois reprend le graphe et la requête de la tranche 1 (`cas_aleatoires_04` : des types, des noms de la tranche 1), pour
    que les cas de la tranche 1 soient aussi joués avec la sémantique de la tranche 2 (un K à individus)."""
    for i in range(n):
        rng = random.Random(f"t2:{graine}:{i}")
        K0 = k04_aleatoire(rng, tout_certain, "propre" if rng.random() < 0.5 else "mixte")
        mode = "complet" if tout_certain or rng.random() < 0.75 else "attestees_seules"
        LT = rng.choice(LANGUES)
        LQ = LT if rng.random() < 0.55 else rng.choice(LANGUES)
        if rng.random() < 0.33:
            g = rapprocher_tetes(rng, graphe_aleatoire_04(rng), K0, LT)
            f = requete_aleatoire_04(rng, g, K0, LT, LQ)
        else:
            g = graphe_aleatoire_t2(rng)
            f = requete_aleatoire_t2(rng, g)
        demande_invalide = invalides and not tout_certain and rng.random() < 0.04
        tirage = rng.random()
        if not demande_invalide and tirage < 0.06:                     # INC-6 (étendue) : un gabarit
            g, f, faits = gabarit_inc6_t2(rng, LT, LQ, tout_certain)
        elif not demande_invalide and tirage < 0.12:                   # INC-5 (étendue) : un gabarit
            g, f, faits = gabarit_inc5_t2(rng, LT, LQ, tout_certain)
        else:
            faits = individus_aleatoires_t2(rng, LT, LQ, g, f, mode, tout_certain, invalide=demande_invalide)
        K_complet = k04_avec_individus(K0, faits, reparer=not demande_invalide)
        K = K_complet.attestees_seules() if mode == "attestees_seules" else K_complet
        yield Cas04(g, K, f, LT, LQ, mode, tout_certain, K_complet, tranche=2)


# ---------------------------------------------------------------------------------------------------------
# 6. Le K de 0.3 vu en 0.4 (régression, § 8 (i)) et les propriétés du § 8 sur l'oracle seul
# ---------------------------------------------------------------------------------------------------------

def mots_de(g: O.Graphe, f) -> set:
    """Les mots (et les identifiants de concept) qu'un graphe et une requête emploient."""
    ms = {t for _, t in g.entites} | {p for _, _, p in g.proprietes} | {p for _, p in g.evenements}
    ms |= {r for _, _, r, _ in g.relations}
    for _, x in O.feuilles(f):
        if x[0] in ("type", "propriete", "evenement"):
            ms.add(x[2])
        elif x[0] == "relation":
            ms.add(x[2])
        elif x[0] == "genre":
            ms.add(x[1])
    return ms


def k04_depuis_03(K3: "O.Connaissances", mots=(), langue: str = "fr") -> K04:
    """§ 8 : « les K de test adaptés : sens/4 = les sens conceptuels de 0.3, tout attesté et exhaustif ». Un mot qui a des
    identifiants de concept (entiers) les a pour sens ; un autre mot w a pour sens le nœud `n:w` (le mot n'est jamais son
    propre sens : E3) ; les pas de lexicalisation (un sens vers son lemme polysémique : E2) disparaissent de `sous` ; tout
    inventaire non vide est déclaré exhaustif ; tout fait est attesté. Les noms sont ceux de K3."""
    tous = set(mots)
    for a, b in K3.sous:
        tous |= {x for x in (a, b) if isinstance(x, str)}
    tous |= {m for m, _ in K3.sens_paires}
    mots_str = sorted(x for x in tous if isinstance(x, str))

    def entiers(w):
        return {t for t in K3.sens(w) if O.est_concept(t)}

    def noeud(x):
        return x if O.est_concept(x) else "n:" + x
    sens, fond, exh = set(), {}, set()
    prov = ("attestee", ("prov", "k03"))
    for w in mots_str:
        S = K3.sens(w)
        if not S:
            raise ValueError(f"mot inconnu de K3 : {w}")
        ns = entiers(w) or {"n:" + w}
        for c in CATEGORIES:
            for n in ns:
                sens.add((langue, c, w, n))
                fond[("sens", langue, c, w, n)] = prov
            exh.add((langue, c, w))
            fond[("exhaustif", ("sens", langue, c, w))] = prov
    sous, inclus = set(), set()
    for arcs, dst in ((K3.sous, sous), (K3.inclus, inclus)):
        for a, b in arcs:
            if isinstance(b, str) and entiers(b):
                continue                                        # lexicalisation : E2
            dst.add((noeud(a), noeud(b)))
    sous |= inclus
    for (a, b) in sous:
        fond[("inclus", a, b) if (a, b) in inclus else ("sous", a, b)] = prov
    concepts = {n for (_, _, _, n) in sens} | {x for p in sous for x in p} | {m for m in mots if O.est_concept(m)}
    return K04(sens, sous, inclus, exh, fond, concepts, K3, "k03", "oracle_03_vu_en_04", "complet", "k03")


def hyps_vers_03(hyps) -> tuple:
    """Les hypothèses 0.4 d'une solution, à la forme de 0.3 (§ 8 (i) : « à la forme des hypothèses près »)."""
    res = []
    for h in hyps:
        c = h[2]
        if c[0] == "sens_suppose":
            res.append(("sens_suppose",) + c[1:])
        elif c[0] == "negation_autre_sens":
            res.append(("negation_autre_sens", c[2]))
        elif c[0] == "distinction_supposee":
            res.append(("distinction_supposee", c[1][1], c[2][1]))        # 0.3 (oracle_noyau.py) : sans N1, N2, variables nues
        else:
            raise AssertionError(("hypothèse hors 0.3", h))
    return tuple(sorted(res, key=repr))


def resume_vue(v, hyps03: bool = False) -> tuple:
    """La vue, à comparer entre versions : le statut, les solutions certifiables (sélection, σ, sans hypothèse ?), les trois
    autres classes."""
    return (v.statut, frozenset((str(s), sg, not h) for s, sg, h in v.certifiables),
            frozenset(v.contradictoires), frozenset(v.non_certifiees), frozenset(v.fausses))


def regression(n: int = 1000, graine: int = 20261206, jeu: str = "oracle") -> dict:
    """§ 8 (i) : K tout certain, exhaustif, une langue : la vue 0.4 égale la vue 0.3 hors INC-3. Pour chaque cas tiré par les
    générateurs de 0.3 : vue 0.4 sans INC-3 = vue 0.3 ; et on compte les cas où INC-3 change le statut (E7)."""
    K3 = O.k_gen("") if jeu == "gen" else O.k_de_test()
    ecarts, inc3, hyps_diff, n_cas = [], [], 0, 0
    statuts = {}
    for g, q in O.cas_aleatoires(graine, n, jeu):
        try:
            v3 = O.vue(g, K3, q)
        except O.MalFormee:
            try:
                vue(g, None, q, "fr", "fr")
                raise AssertionError("0.4 accepte une requête mal formée")
            except O.MalFormee:
                continue
        n_cas += 1
        K4 = k04_depuis_03(K3, mots_de(g, q))
        v4 = vue(g, K4, q, "fr", "fr", inc=(1, 2, 4))
        statuts[v3.statut] = statuts.get(v3.statut, 0) + 1
        if resume_vue(v3) != resume_vue(v4):
            ecarts.append((g, q, v3.statut, v4.statut))
            continue
        d3 = {(str(s), sg): h for s, sg, h in v3.certifiables}
        d4 = {(str(s), sg): hyps_vers_03(h) for s, sg, h in v4.certifiables}
        hyps_diff += sum(1 for k in d3 if tuple(sorted(d3[k], key=repr)) != d4[k])
        vc = vue(g, K4, q, "fr", "fr")
        if vc.statut != v3.statut:
            inc3.append((v3.statut, vc.statut))
    return {"cas": n_cas, "ecarts": ecarts, "statuts_03": statuts, "inc3_change_le_statut": inc3,
            "hypotheses_differentes": hyps_diff}


def k_version_03_pur(K: K04, mode: str):
    """Les K dérivés d'un K complet pour (iii) : suppression simple des faits non certains, ou mode `attestees_seules`."""
    return K.prive_des_non_certains() if mode == "suppression" else K.attestees_seules()


NATURES_CONNAISSANCE = ("connaissance_non_attestee", "connaissance_contestee")


def proprietes(n: int = 5000, graine: int = 20261206) -> dict:
    """§ 8 (ii), (iii), (iv), sur l'oracle seul, sur n cas tirés à graine fixe. Rend les comptes et les contre-exemples.
      (ii)  G1 : une solution sans hypothèse `connaissance`/`negation_non_etablie` n'emploie que des faits certains (les
            faits des chemins cités et l'exhaustif), et (G2) chaque fait non certain cité a son hypothèse ;
      (iii) G3 : toute substitution fausse sous K l'est encore sous K privé de ses faits non certains (suppression simple) et
            sous K en mode `attestees_seules` ;
      (iv)  un K tout certain, et un K `attestees_seules`, ne donnent jamais d'hypothèse de connaissance."""
    r = {"n": n, "graine": graine, "statuts": {}, "g1": {"solutions": 0, "sans_connaissance": 0, "violations": []},
         "g3": {"substitutions_fausses": {"suppression": 0, "attestees_seules": 0}, "violations": []},
         "iv": {"cas_tout_certain": 0, "cas_attestees_seules": 0, "solutions": 0, "violations": []},
         "k_invalides": [], "natures": {}}

    def natures(hyps):
        for h in hyps:
            r["natures"][h[1]] = r["natures"].get(h[1], 0) + 1
            c = h[2][0] if h[2][0] != "connaissance" else "connaissance:" + h[2][1][0]
            r.setdefault("contenus", {})
            r["contenus"][c] = r["contenus"].get(c, 0) + 1

    for cas in cas_aleatoires_04(graine, n):
        if cas.K.valider():
            r["k_invalides"].append(cas.K.valider())
        try:
            v = vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            continue
        r["statuts"][v.statut] = r["statuts"].get(v.statut, 0) + 1
        for (sel, sigma, hyps), combi in zip(v.certifiables, v.details):
            r["g1"]["solutions"] += 1
            natures(hyps)
            sans = not any(h[1] in NATURES_CONNAISSANCE for h in hyps)
            hyps_set = set(hyps)
            for c in combi:
                for f in c.faits:
                    if not cas.K.certain(f):
                        if sans:
                            r["g1"]["violations"].append(("G1", f))
                        elif cas.K.hyp_connaissance(f) not in hyps_set:
                            r["g1"]["violations"].append(("G2", f))
            r["g1"]["sans_connaissance"] += sans
            if cas.mode == "attestees_seules":
                r["iv"]["solutions"] += 1
                if not sans:
                    r["iv"]["violations"].append(("attestees_seules", [h for h in hyps if h[1] in NATURES_CONNAISSANCE]))
        if cas.mode == "attestees_seules":
            r["iv"]["cas_attestees_seules"] += 1
        # (iii)
        ctx = Ctx(cas.g, cas.K, cas.LT, cas.LQ)
        fausses = [s for s in O.substitutions_partielles(cas.g, cas.f)
                   if ctx.ancree(cas.f, s) and ctx.valeur_formule(cas.f, dict(s)) == FAUX]
        if fausses:
            for mode in ("suppression", "attestees_seules"):
                K2 = k_version_03_pur(cas.K, mode)
                c2 = Ctx(cas.g, K2, cas.LT, cas.LQ)
                for s in fausses:
                    r["g3"]["substitutions_fausses"][mode] += 1
                    if c2.valeur_formule(cas.f, dict(s)) != FAUX:
                        r["g3"]["violations"].append((mode, s, cas.f))
    for cas in cas_aleatoires_04(graine + 1, n, tout_certain=True):
        assert not cas.K.valider(), cas.K.valider()
        r["iv"]["cas_tout_certain"] += 1
        try:
            v = vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            continue
        for _, _, hyps in v.certifiables:
            r["iv"]["solutions"] += 1
            if any(h[1] in NATURES_CONNAISSANCE for h in hyps):
                r["iv"]["violations"].append(("tout_certain", hyps))
    return r


def ecart_choix(n: int = 2000, graine: int = 20261206) -> dict:
    """Mesure de l'ambiguïté « première combinaison conjointe » (§ 3.2) contre « combinaison la moins chargée » (0.3 oracle) :
    combien de cas changent de statut, et combien de solutions changent d'hypothèses."""
    r = {"cas": 0, "statut_change": 0, "hypotheses_changent": 0}
    for cas in cas_aleatoires_04(graine, n):
        try:
            a = vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            continue
        b = vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ, choix="min")
        r["cas"] += 1
        r["statut_change"] += a.statut != b.statut
        r["hypotheses_changent"] += sorted(h for _, _, h in a.certifiables) != sorted(h for _, _, h in b.certifiables)
    return r


def couverture_inc(n: int = 1500, graine: int = 20261206) -> dict:
    """Combien de cas changent de statut quand on désactive INC-1, INC-2, INC-3 ou INC-4 (l'oracle n'est utile que si
    chacune est éprouvée par le générateur)."""
    res = {k: 0 for k in (1, 2, 3, 4)}
    for cas in cas_aleatoires_04(graine, n):
        try:
            base = statut(cas.g, cas.K, cas.f, cas.LT, cas.LQ)
        except O.MalFormee:
            continue
        for k in res:
            inc = tuple(x for x in (1, 2, 3, 4) if x != k)
            if statut(cas.g, cas.K, cas.f, cas.LT, cas.LQ, inc=inc) != base:
                res[k] += 1
    return res



# ---------------------------------------------------------------------------------------------------------
# 7. Campagne A, lot A3 : les extensions de l'oracle O1 (SPEC_CAMPAGNE_A, § 4.1)
# ---------------------------------------------------------------------------------------------------------
#
# Ajouts (aucun ne change le comportement par défaut de `vue`) :
#   - INC-6^arête : `vue(..., tranche=2, inc6="arete")`, `K04.comp_alias_arete` (§ 2.3) ; instrument de mesure de F-3 (Q-A5), pas le contrat ;
#   - le critère A simulé : `vue(..., choix="deux_phases")` (POLITIQUE_PREFERENCE.md, § 6.1 bis) ;
#   - la recherche exhaustive : `Ctx.existe_combinaison_nulle`, `Ctx.toutes_les_combinaisons` (§ 2.4) ;
#   - K⁻ : `K04.sans_aretes_refutees` (§ 2.0) ;
#   - les postulats employés par une preuve : `postulats_de_solution` (AFF-1, NOYAU_0_4.md, B1) ;
#   - les réfutations et leurs fondements : `fondements_refutation` ;
#   - l'export d'une ligne JSON par cas : `analyser`, `exporter_jsonl`.
#
# LECTURES (la spécification est muette ; chacune est une question remontée à l'orchestrateur, voir le rapport du lot) :
#   L-A3-1  AFF-1, faits d'une distinction documentaire : un fait de K n'est « employé » que s'il fonde la distinction : pour chaque clé des
#           noms admissibles des deux classes, `exhaustif(designe(LT, C))` et chaque `designe(LT, C, I)` ; pour CHAQUE couple de candidats, le
#           `distincts` certain témoin (le premier dans l'ordre (source, fait)) et un plus court chemin d'alias certains de chaque candidat à
#           l'extrémité de ce témoin. B1 (NOYAU_0_4.md) ne nomme que « les désignations closes, leur exhaustivité, les `designe` et les alias
#           certains qui la fondent » ; AFF-1 y ajoute les `distincts` certains. Le choix du témoin quand plusieurs faits certains fondent un
#           même couple n'est pas dit : sans effet sur les postulats tant qu'un seul fait certain fonde chaque couple.
#   L-A3-2  AFF-1, `exhaustif(designe(LT, C))` d'un appui de nom R1 : employé quand il est certain (c'est lui qui retire
#           `designation_supposee`) ; jamais employé par R2 ni par « par la clé » (qui exige son absence).
#   L-A3-3  Les postulats d'un résultat (`qualification.postulats`) : l'union de ceux de ses preuves (`preuves_du_resultat`) ; vide hors
#           `etablie` et `etablie_sous_hypotheses`.
#   L-A3-4  Une distinction `distincts(X, Y)` que fonde aussi le texte (« établie ») n'emploie aucun fait de K : l'ordre de préférence à
#           hypothèses égales est celui du § 6 (« établie, documentaire certaine, sinon distinction_supposee »).

def temoin_k_invalide(K: K04):
    """Le terme `k_invalide(T)` d'un K refusé, ou None si K est accepté. NOYAU_0_4.md, § 6 : « INV-K5 se contrôle d'abord, puis INV-X1 ;
    un K qui viole les deux lève l'erreur d'INV-K5. Dans chacune, le témoin est le premier dans l'ordre standard des termes. »"""
    erreurs = K.valider_individus()
    k5 = [("inv_k5", e[1], e[2]) for e in erreurs if e[0] == "INV-K5"]
    x1 = [("inv_x1", e[1], e[2], e[3]) for e in erreurs if e[0] == "INV-X1"]
    termes = k5 or x1
    if termes:
        return ("k_invalide", min(termes, key=cle_standard))
    if erreurs:
        raise ErreurK(("k_invalide_hors_contrat", erreurs[0]))      # INV-K1 ... : pas de témoin au contrat, jamais un repli
    return None


def postulats_de_faits(K: K04, faits) -> frozenset:
    """Les identifiants P des faits dont le fondement est `postulat(P, _)`."""
    return frozenset(K.fond[f][1] for f in faits if f in K.fond and K.fond[f][0] == "postulat")


def faits_du_candidat(ctx: Ctx, c: Cand) -> list:
    """Les faits de K qu'emploie un appui (AFF-1) : ceux des chemins cités (`Cand.faits`) ; pour un appui de nom R1, aussi
    `exhaustif(designe(LT, C))` quand il est certain (L-A3-2)."""
    fs = list(c.faits)
    if c.lien and c.lien[0] == "designation":
        fx = ("exhaustif", ("designe", ctx.LT, c.mot))
        if ctx.K.exh_designe_certain(ctx.LT, c.mot):
            fs.append(fx)
    return fs


def faits_de_separation(ctx: Ctx2, cles1, cles2) -> list:
    """Les faits de K qui fondent une distinction documentaire entre deux ensembles de clés (L-A3-1) : pour chaque clé, l'exhaustivité de
    sa désignation et chacun de ses `designe` ; pour chaque couple de candidats, le `distincts` certain témoin et un plus court chemin
    d'alias certains de chaque candidat à l'extrémité de ce témoin."""
    K, LT = ctx.K, ctx.LT
    faits = set()
    for c in set(cles1) | set(cles2):
        faits.add(("exhaustif", ("designe", LT, c)))
        faits.update(("designe", LT, c, i) for i in K.dom(LT, c))
    for i in ctx.candidats_de(cles1):
        for j in ctx.candidats_de(cles2):
            temoins = K.temoins_distincts(i, j)
            if not temoins:
                raise ErreurK(("pas_de_distincts_certain", i, j))
            t = temoins[0]
            ci = K.comp_alias(i, True)
            x, y = (t[1], t[2]) if t[1] in ci else (t[2], t[1])        # x relié à i, y relié à j
            faits.add(t)
            faits.update(K.chemin_alias_certain(i, x))
            faits.update(K.chemin_alias_certain(j, y))
    return sorted(faits, key=ko)


def source_documentaire(ctx: Ctx2, r1, r2):
    """`Src` de `documentaire(I1, I2, Src, Cles1, Cles2)` (NOYAU_0_4.md, § 6) : I1 et I2 les plus petits candidats des classes, Src la plus
    petite source d'un fait `distincts/3` certain entre leurs classes d'alias certains."""
    i1 = min(ctx.candidats_de(ctx.noms_adm(r1)), key=ko)
    i2 = min(ctx.candidats_de(ctx.noms_adm(r2)), key=ko)
    return ctx.K.temoins_distincts(i1, i2)[0][3]


def faits_de_la_solution(ctx: Ctx, sel, sigma: dict, combi) -> list:
    """Les faits de K qu'emploie une solution : ceux de ses appuis, et ceux de ses contraintes `documentaire`."""
    faits = []
    for c in combi:
        faits.extend(faits_du_candidat(ctx, c))
    for _, x in sel:
        if O.est_atome(x) or x[0] != "distincts":
            continue
        r = ctx.contrainte_certifiee(x, sigma)
        if r is not None and len(r) > 3 and r[3] == "documentaire":
            r1, r2 = sigma[x[1]], sigma[x[2]]
            faits.extend(faits_de_separation(ctx, ctx.noms_adm(r1), ctx.noms_adm(r2)))
    return faits


def postulats_de_solution(ctx: Ctx, sel, sigma: dict, combi) -> frozenset:
    """AFF-1 : les postulats employés par la preuve d'une solution (faits de ses chemins cités, exhaustivités, et faits de ses contraintes
    `documentaire`)."""
    return postulats_de_faits(ctx.K, faits_de_la_solution(ctx, sel, sigma, combi))


def raisons_negatives(ctx: Ctx, f, sigma: dict) -> list:
    """Les appuis négatifs d'une formule de valeur (·, 1) pour σ : « et » : chaque conjoint nié ; « ou » : tous ; un atome : sa négation
    certaine ; `meme` : la distinction établie, documentaire ou interne. Chaque raison : un dict {nature, ...} ; une raison documentaire
    porte sa source et les postulats des faits qui la fondent (AFF-3, G-5 : la sortie du noyau ne les porte pas aujourd'hui)."""
    if f[0] in ("et", "ou"):
        vs = [(e, ctx.valeur_formule(e, sigma)) for e in f[1]]
        concernes = [e for e, (_, n) in vs if n] if f[0] == "et" else [e for e, _ in vs]
        return [r for e in concernes for r in raisons_negatives(ctx, e, sigma)]
    if O.est_atome(f):
        nature = "nom_nie_certain" if f[0] == "nom" else "negation_certaine"
        return [{"nature": nature, "atome": pl(terme_formule(f))}]
    if f[0] == "meme" and isinstance(ctx, Ctx2):
        r1, r2 = sigma[f[1]], sigma[f[2]]
        raisons = []
        if O.distinction_etablie(ctx.g, r1, r2):
            raisons.append({"nature": "distinction_etablie", "postulats": []})
        if ctx.doc_certaine(r1, r2):
            n1, n2 = ctx.noms_adm(r1), ctx.noms_adm(r2)
            raisons.append({"nature": "documentaire", "source": source_documentaire(ctx, r1, r2),
                            "postulats": sorted(postulats_de_faits(ctx.K, faits_de_separation(ctx, n1, n2)), key=ko)})
        if r1 == r2 and ctx.interne_certaine(r1):
            K, LT = ctx.K, ctx.LT
            for c1, c2 in itertools.combinations(sorted(ctx.noms_adm(r1)), 2):
                if (K.dom_certain(LT, c1) and K.dom_certain(LT, c2)
                        and ctx.pairs_certainement_distincts(K.dom(LT, c1), K.dom(LT, c2))):
                    raisons.append({"nature": "documentaire_interne",
                                    "postulats": sorted(postulats_de_faits(ctx.K, faits_de_separation(ctx, {c1}, {c2})), key=ko)})
                    break
        return raisons
    return [{"nature": "contrainte_niee", "contrainte": pl(terme_formule(f))}]


def fondements_refutation(ctx: Ctx, f, sigma: dict) -> dict:
    """Une réfutation de f pour σ : ses raisons et l'union des postulats qu'elles emploient (AFF-3)."""
    raisons = raisons_negatives(ctx, f, sigma)
    postulats = sorted({p for r in raisons for p in r.get("postulats", [])}, key=ko)
    return {"sigma": dict(sorted(sigma.items())), "raisons": raisons, "postulats": postulats}


def _sigma_dict(sg) -> dict:
    return dict(sorted(dict(sg).items()))


def _classe(hyps) -> str:
    """POLITIQUE_PREFERENCE.md, § 6.1 bis : la classe `vraie` n'est rendue que pour une preuve sans hypothèse."""
    return "sous_hypotheses" if hyps else "vraie"


def _resume_vue(v: Vue04) -> dict:
    """Le résumé d'une vue de variante (statut, certifications : σ, classe, hypothèses)."""
    return {"statut": v.statut,
            "certifications": sorted(({"sigma": _sigma_dict(sg), "classe": _classe(h), "hypotheses": [pl(x) for x in h]}
                                      for _, sg, h in v.certifiables), key=lambda d: (sorted(d["sigma"].items()), d["hypotheses"]))}


def analyser(g: O.Graphe, K: K04, requete, LT: str, LQ: str, passages=None) -> dict:
    """Le calcul de O1 pour un cas de la tranche 2 (SPEC_CAMPAGNE_A, § 4.1), en un dict JSON-able (`exporter_jsonl` : une ligne par cas) :
    statut ; pour chaque certification : σ, classe, hypothèses, postulats employés, existence d'une combinaison nulle (recherche
    exhaustive), incomplétude ; postulats du résultat (union de ceux de ses preuves) ; statut sous le critère A simulé, sous INC-1 à
    INC-5 (sans INC-6), sous INC-6^arête ; arêtes réfutées et résultats sous K⁻ ; réfutations et leurs fondements.
    Un K invalide rend {"erreur": "k_invalide", "temoin": ...} ; une requête mal formée {"erreur": "mal_formee"} : jamais de repli."""
    base = {"mode": K.mode, "langues": {"texte": LT, "requete": LQ}, "requete": O.pl_formule(requete)}
    try:
        v = vue(g, K, requete, LT, LQ, tranche=2, passages=passages)
    except O.MalFormee as e:
        return dict(base, erreur="mal_formee", defaut=str(e))
    except KInvalide:
        return dict(base, erreur="k_invalide", temoin=pl(temoin_k_invalide(K)[1]))
    ctx = v.ctx
    certifs, postulats_preuves = [], []
    for ((sel, sg, hyps), combi) in zip(v.certifiables, v.details):
        sigma = dict(sg)
        atomes = [x for _, x in sel if O.est_atome(x)]
        contraintes = [x for _, x in sel if not O.est_atome(x)]
        nulle = (not hyps) or ctx.existe_combinaison_nulle(atomes, contraintes, sigma)
        postulats = postulats_de_solution(ctx, sel, sigma, combi)
        certifs.append({"selection": [[list(ch), pl(terme_formule(x))] for ch, x in sel], "sigma": _sigma_dict(sg),
                        "classe": _classe(hyps), "hypotheses": [pl(h) for h in hyps],
                        "postulats": sorted(postulats, key=ko), "combinaison_nulle_existe": nulle,
                        "incomplete": bool(hyps) and nulle})
        if v.statut == "etablie_sous_hypotheses" or (v.statut == "etablie" and not hyps):
            postulats_preuves.append(postulats)
    kmoins = K.sans_aretes_refutees()
    vm = vue(g, kmoins, requete, LT, LQ, tranche=2, passages=passages)
    return dict(
        base, statut=v.statut,
        certifications=sorted(certifs, key=lambda d: (sorted(d["sigma"].items()), d["hypotheses"], d["selection"])),
        postulats=sorted(frozenset().union(*postulats_preuves), key=ko) if postulats_preuves else [],
        incompletudes=sum(1 for c in certifs if c["incomplete"]),
        statut_critere_a=vue(g, K, requete, LT, LQ, tranche=2, choix="deux_phases", passages=passages).statut,
        statut_sans_inc6=vue(g, K, requete, LT, LQ, tranche=2, inc=(1, 2, 3, 4, 5), passages=passages).statut,
        statut_inc6_arete=vue(g, K, requete, LT, LQ, tranche=2, inc6="arete", passages=passages).statut,
        aretes_refutees=sorted(sorted(p, key=ko) for p in K.aretes_refutees()),
        k_moins=_resume_vue(vm),
        refutations=[fondements_refutation(ctx, requete, dict(sg)) for sg in v.fausses])


def exporter_jsonl(cas, chemin: str, prefixe: str = "cas") -> int:
    """Écrit une ligne JSON par cas (`analyser`, plus l'identifiant `prefixe`-i) ; `cas` : des `Cas04` de la tranche 2. Rend le nombre de
    lignes. Le format commun d'entrée des cas (lot A2) n'est pas encore défini : cet export est celui de O1 seulement."""
    import json
    n = 0
    with open(chemin, "w", encoding="utf-8") as f:
        for i, c in enumerate(cas):
            rec = {"id": f"{prefixe}-{i}"}
            rec.update(analyser(c.g, c.K, c.f, c.LT, c.LQ))
            f.write(json.dumps(rec, ensure_ascii=False, sort_keys=True) + "\n")
            n += 1
    return n


if __name__ == "__main__":
    import argparse
    import json
    ap = argparse.ArgumentParser(description="Oracle NOYAU 0.4 : cas, régression, propriétés")
    ap.add_argument("action", choices=("cas", "regression", "proprietes", "couverture", "retenu", "point10", "lexique_partiel"))
    ap.add_argument("-n", type=int, default=5000)
    ap.add_argument("--graine", type=int, default=20261206)
    ap.add_argument("--jeu", choices=("oracle", "gen"), default="oracle")
    a = ap.parse_args()
    if a.action == "cas":
        for x in executer_cas(charger_donnees()):
            print("OK " if x["accord"] else "KO ", x["id"], x["statut_oracle"], x["statut_attendu"])
    elif a.action == "regression":
        res = regression(a.n, a.graine, a.jeu)
        print(json.dumps({k: (v if k != "ecarts" else len(v)) for k, v in res.items() if k != "inc3_change_le_statut"},
                         default=str, ensure_ascii=False, indent=1))
        print("INC-3 change le statut :", len(res["inc3_change_le_statut"]))
    elif a.action == "proprietes":
        res = proprietes(a.n, a.graine)
        print(json.dumps(res, default=str, ensure_ascii=False, indent=1))
    elif a.action == "lexique_partiel":
        print(couverture_lexique_partiel(a.n, a.graine))
    elif a.action == "retenu":
        print(couverture_retenu(a.n, a.graine))
    elif a.action == "point10":
        print(couverture_point_10(a.n, a.graine))
    else:
        print(couverture_inc(a.n, a.graine))
