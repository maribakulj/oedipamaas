"""Régression 0.3 : la comparaison de l'oracle de NOYAU 0.3 (oracle_noyau.py) avec les moteurs 0.4 passés par l'adaptateur historique.

Texte de référence (docs/NOYAU_0_4.md) :
  § 1.4  « Avec les deux options [exhaustivite(convention_d30), wolf(convention_d30)], et une seule langue, 0.4 doit rendre la vue
         de 0.3, à la forme des hypothèses près, sauf dans les cas INC-3 (test de régression ; tout autre écart est un défaut, ou
         un écart à déclarer). »
  § 0 E4 « Les hypothèses s'écrivent hyp(Nature, Contenu), et les négations portent la langue de leur type :
         negation_autre_sens(L, Atome). »
  § 2    la table des hypothèses (Contenu, Nature), et les incompatibilités INC-1 à INC-4.
  § 0 E7 « la limite déclarée "les negation_autre_sens ne sont pas confrontées entre elles" est levée pour une même occurrence niée
         (INC-3, G4). Certaines conclusions conditionnelles de 0.3 deviennent non_certifiee. »

Ce module ne lit aucune sortie de moteur pour décider de ce qu'il tolère : la forme des hypothèses vient de la table du § 2 et de E4 ;
l'écart INC-3 est celui que le texte de INC-3 décrit, calculé sur l'oracle 0.3 (`vue_inc3`) : l'oracle auquel on ajoute la seule
incompatibilité INC-3. Un écart est INC-3 si, et seulement si, le moteur rend la vue de cet oracle ; sinon c'est un autre écart.

Ce qui est comparé, pour chaque moteur : (1) le statut ; (2) l'ensemble des solutions certifiables, chacune une substitution σ et
l'ensemble des hypothèses de sa preuve, ramenées à la forme de 0.3. Les contradictoires, les non certifiées et les fausses ne sont
pas comparées en dehors du statut qu'elles déterminent.
"""
from __future__ import annotations

import contextlib
import itertools
import json

import oracle_noyau as O


# --- Lecture de ce que rendent les moteurs (JSON écrit par le pilote Prolog) ----------------------------------------------------

class Liste(tuple):
    """Une liste Prolog (se compare comme un tuple)."""


def decoder(j):
    """Un terme Prolog -> Python : atome/chaîne -> str ; entier -> int ; liste -> Liste ; composé f(a, b) -> ('f', a, b)."""
    if isinstance(j, list):
        return Liste(decoder(x) for x in j)
    if isinstance(j, dict):
        return (j["f"], *[decoder(x) for x in j["a"]])
    return j


def lire_json(texte: str):
    return decoder(json.loads(texte))


# --- Les hypothèses : la forme 0.3 (NOYAU 0.4, § 0 E4 et § 2) ---------------------------------------------------------------------

def normaliser_hypothese(h):
    """Une hypothèse du moteur 0.4, hyp(Nature, Contenu), ramenée à la forme de 0.3 (NOYAU.md, § 4.3 : sens_suppose(Occurrence, Mot,
    Type), negation_autre_sens(Atome), distinction_supposee(X, Y, Noms1, Noms2)).
      - hyp(lecture_sens, sens_suppose(O, W, T))          -> sens_suppose(O, W, T)         (§ 2 : même contenu)
      - hyp(lecture_sens, negation_autre_sens(L, A))      -> negation_autre_sens(A)        (§ 0 E4 : 0.4 ajoute la langue L)
      - hyp(identite, distinction_supposee(X, Y, N1, N2)) -> distinction_supposee(X, Y)    (§ 2 : « 0.3, inchangé » ; X et Y sont les
        variables de la requête (NOYAU.md, § 4.3), écrites v(Nom) en 0.4 ; l'oracle 0.3 ne calcule pas les noms N1, N2 : il n'est
        comparé que sur X et Y)
    Toute autre hypothèse (connaissance, negation_non_etablie, sens_inventorie, designation_*, ou une forme qui n'est pas
    hyp(Nature, Contenu)) n'existe pas en 0.3 : avec la convention D30 (tous les faits certains, tous les inventaires exhaustifs,
    une seule langue), 0.4 n'en a pas besoin ; elle reste telle quelle (« hors_0_3 ») et fait un écart."""
    if isinstance(h, tuple) and len(h) == 3 and h[0] == "hyp" and isinstance(h[2], tuple):
        nature, c = h[1], h[2]
        if nature == "lecture_sens" and c[0] == "sens_suppose" and len(c) == 4:
            return tuple(c)
        if nature == "lecture_sens" and c[0] == "negation_autre_sens" and len(c) == 3:
            return ("negation_autre_sens", tuple(c[2]))
        if nature == "identite" and c[0] == "distinction_supposee" and len(c) == 5:
            return ("distinction_supposee", _variable(c[1]), _variable(c[2]))
    return ("hors_0_3", h)


def _variable(x):
    """Une variable de requête s'écrit v(Nom) (NOYAU.md, § 3) ; l'oracle 0.3 la nomme par Nom."""
    return x[1] if isinstance(x, tuple) and len(x) == 2 and x[0] == "v" else x


def solutions_moteur(vue) -> frozenset:
    """vue(Certifiables, ...) du moteur -> {(σ, {hypothèses 0.3})} ; σ : frozenset de (variable, valeur)."""
    cert = vue[1]
    res = set()
    for c in cert:
        _, classe, sigma, _sel = c
        sg = frozenset((v[1], val) for (_, v, val) in sigma)
        hyps = frozenset() if classe == "vraie" else frozenset(normaliser_hypothese(h) for h in classe[1])
        res.add((sg, hyps))
    return frozenset(res)


def solutions_oracle(sols) -> frozenset:
    """[(sélection, σ, hypothèses)] de l'oracle -> {(σ, {hypothèses})}."""
    return frozenset((sg, frozenset(hyps)) for _, sg, hyps in sols)


# --- INC-3 (NOYAU 0.4, § 2), appliquée à l'oracle 0.3 ----------------------------------------------------------------------------

# Le texte : « negation_autre_sens(L1,A1) et negation_autre_sens(L2,A2) sont incompatibles s'il existe une négation N qui touche les
# deux, dont l'inventaire du mot est certainement exhaustif, et dont chaque sens s inclut (par des pas quelconques) tous les nœuds du
# type de A1 ou tous ceux du type de A2. »
# Lectures (le texte est elliptique ; voir SYNTHESE) :
#  - « chaque sens s inclut … tous les nœuds du type de A1 ou tous ceux du type de A2 » : pour chaque sens s, s inclut tous les nœuds
#    de A1, ou s inclut tous les nœuds de A2 (le « ou » est dans la portée de « chaque sens ») ;
#  - « s inclut n » : n atteint s (ou n = s) ; « par des pas quelconques » : par des pas `inclus`, certains ou non (§ 3.3 : « des
#    faits quelconques »). Avec la convention D30 tous les faits sont certains.
#  - « touche » : au sens du § 3.3, N est une négation possible par lecture de l'atome (celle que l'oracle appelle `possible`).
#  - « l'inventaire du mot est certainement exhaustif » : avec exhaustivite(convention_d30), chaque inventaire non vide est exhaustif,
#    et le repli mot(L, W) l'est (§ 3.3, § 1.4) : la condition est toujours remplie ici.
INC3_LECTURES = {"pas": "inclus"}      # "inclus" (lecture étroite) | "sous" (pas quelconques : sous ou inclus)

POSITIONS_VARIABLES = {"type": (1,), "propriete": (1,), "evenement": (1,), "relation": (1, 3), "genre": ()}


def _noeuds(K, mot) -> set:
    """Sens(L, Cat, W) du § 3.1 : les sens de K s'il y en a, sinon le repli mot(L, W) (D20, dans la langue)."""
    s = O.sens_conceptuels(K, mot)
    return s if s else {("mot", mot)}


def _noeuds_du_type(K, T) -> set:
    """Noeuds(L, Cat, T) du § 3.1 : {T} si T est un concept, sinon Sens(L, Cat, T)."""
    return {T} if O.est_concept(T) else _noeuds(K, T)


def _inclut(K, n, s) -> bool:
    """s inclut n : n = s, ou un chemin de pas de n vers s."""
    if n == s:
        return True
    if isinstance(n, tuple):          # un repli mot(L, W) n'a aucun pas
        return False
    return K.atteint("sous" if INC3_LECTURES["pas"] == "sous" else "inclus", n, s)


def _mot_de_assertion(g, a):
    for liste in (g.entites, g.evenements):
        for x, mot in liste:
            if x == a:
                return mot
    for liste in (g.proprietes,):
        for x, _, mot in liste:
            if x == a:
                return mot
    for x, _, mot, _ in g.relations:
        if x == a:
            return mot
    return None


def _niees_possibles(g, K, atome) -> set:
    """Les négations N qui touchent l'atome (instancié) : § 3.3, possible par lecture."""
    if atome[0] not in POSITIONS_VARIABLES:
        return set()
    sigma, a2 = {}, list(atome)
    for pos in POSITIONS_VARIABLES[atome[0]]:
        nom = f"_i{pos}"
        sigma[nom], a2[pos] = atome[pos], nom
    try:
        return set(O.appuis_negatifs(g, K, tuple(a2), sigma, "possible"))
    except (KeyError, ValueError, TypeError):
        return set()


def inc3_incompatibles(g, K, a1, a2) -> bool:
    """§ 2, INC-3, pour deux atomes de negation_autre_sens."""
    communes = _niees_possibles(g, K, a1) & _niees_possibles(g, K, a2)
    if not communes:
        return False
    n1 = _noeuds_du_type(K, O.type_demande(a1))
    n2 = _noeuds_du_type(K, O.type_demande(a2))
    for n in communes:
        mot = _mot_de_assertion(g, n)
        if mot is None:
            continue
        # « dont l'inventaire du mot est certainement exhaustif » : toujours vrai avec exhaustivite(convention_d30)
        if all(all(_inclut(K, x, s) for x in n1) or all(_inclut(K, x, s) for x in n2) for s in _noeuds(K, mot)):
            return True
    return False


def hypotheses_incompatibles_inc3(g, K, hyps) -> bool:
    atomes = sorted({h[1] for h in hyps if h[0] == "negation_autre_sens"}, key=repr)
    return any(inc3_incompatibles(g, K, a, b) for a, b in itertools.combinations(atomes, 2))


def _certification_atomes_inc3(g, K, atomes, sigma):
    """O.certification_atomes (NOYAU.md, § 4.3, lot 4), où l'on écarte les combinaisons d'appuis dont les hypothèses réunies sont
    INC-3-incompatibles (une preuve 0.4 ne réunit pas d'hypothèses incompatibles, G4)."""
    listes = []
    for a in atomes:
        c = O.candidats_atome(g, K, a, sigma)
        if c is None:
            return None
        listes.append(c)
    trouvees = []
    for combi in itertools.product(*listes):
        if not O.lectures_conjointes(g, K, [(a, ap) for a, (ap, _) in zip(atomes, combi)], sigma):
            continue
        hs = tuple(sorted({h for _, hh in combi for h in hh}, key=repr))
        if hypotheses_incompatibles_inc3(g, K, hs):
            continue
        trouvees.append(hs)
    if not trouvees:
        return None
    return min(trouvees, key=lambda h: (len(h), repr(h)))


@contextlib.contextmanager
def _avec_inc3():
    avant = O.certification_atomes
    O.certification_atomes = _certification_atomes_inc3
    try:
        yield
    finally:
        O.certification_atomes = avant


def vue_inc3(g, K, q):
    """La vue de l'oracle 0.3 à laquelle s'ajoute INC-3 (et rien d'autre)."""
    with _avec_inc3():
        return O.vue(g, K, q)


# --- La comparaison -------------------------------------------------------------------------------------------------------------

def nom_statut(s: str) -> str:
    return s


def comparer_moteur(statut_oracle, sols_oracle, statut_moteur, sols_moteur) -> bool:
    """Accord : même statut et mêmes solutions certifiables (mêmes σ, mêmes hypothèses 0.3)."""
    if statut_oracle == "mal_formee":
        return statut_moteur == "erreur"
    if statut_moteur != statut_oracle:
        return False
    if statut_oracle in ("etablie", "etablie_sous_hypotheses") or sols_oracle or sols_moteur:
        return sols_oracle == sols_moteur
    return True


def difference(sols_oracle, sols_moteur) -> dict:
    return {"oracle_seul": sorted(map(_vers_json, sols_oracle - sols_moteur), key=repr),
            "moteur_seul": sorted(map(_vers_json, sols_moteur - sols_oracle), key=repr)}


def _vers_json(s):
    sg, hy = s
    return {"sigma": {v: repr(x) for v, x in sorted(sg)}, "hypotheses": sorted(map(repr, hy))}
