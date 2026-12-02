"""L'interpréteur de référence du langage (docs/LANGAGE_REFERENCE.md, § 3), indépendant du moteur Prolog.

Il réalise la sémantique la plus simple : énumérer Ω, garder les interprétations qui ne violent aucune contrainte dure,
résoudre la description et la définition sous chaque interprétation, calculer sous chacune un modèle de Belnap par
contexte (la clôture des faits signés), évaluer la définition, former le profil, appliquer la table. Lisible avant
d'être rapide. Chaque fonction cite la définition qu'elle réalise : « déf. n » renvoie à
docs/INTERPRETATIONS_ADMISSIBLES.md (version 1.1), « § n » et « RS n » au document du langage.

Il n'importe rien de oedipamaas/ ni de tests/oracle/.
"""
from __future__ import annotations

import itertools
from contextlib import contextmanager
from dataclasses import dataclass, field, replace
from typing import Optional

from .connaissances import ordre
from .syntaxe import (RACINE, SORTES_CONTEXTE_FIGURATIVES, SORTES_EVENTUALITE, VALEUR_INCONNUE, Alternatifs,
                      Assertion, Atome, Cas, Compte, Concept, Conjonction, Connaissances, Contrainte, Definition,
                      DefinitionK, Description, Et, Existe, Hypothese, Incompatibilite, Inconnu, INCONNU, Non, Ou,
                      Proposition, Quantification, Regle, RestrictionSelection, Selon, Typique, Union, Var)

# ==============================================================================================================
# § 3.1 Les interprétations : Ω, les contraintes dures, I (étude § 2.1, § 3.3, § 3.4)
# ==============================================================================================================


def points_du_cas(cas: Cas) -> list:
    """P = P_D ⊎ P_Δ (étude § 2.1)."""
    return list(cas.description.points) + list(cas.definition.points)


def omega(points) -> list:
    """Ω = ∏_{p ∈ P} V(p) (étude § 2.1). Les points dans l'ordre de leurs identifiants ; chaque i est un dict."""
    pts = sorted(points, key=lambda p: p.id)
    out = []
    for valeurs in itertools.product(*[p.domaine for p in pts]):
        out.append({p.id: v for p, v in zip(pts, valeurs)})
    return out


def viole(i: dict, c: Contrainte) -> bool:
    """i viole c si la restriction de i à pts(c) est une combinaison interdite (étude § 3.3, § 3.4)."""
    for combinaison in c.interdits:
        if all(i.get(p) == v for (p, v) in combinaison):
            return True
    return False


def contraintes_derivees(cas: Cas) -> list:
    """§ 3.1, RS 2 : les contraintes que K fonde. Une restriction de sélection attestée exclut une combinaison de
    valeurs (le sens du prédicat, le sens de l'argument) si une incompatibilité attestée de forme `type` sépare le
    type requis du type de la valeur, et seulement dans un contexte de son domaine de validité (étude § 3.3, § 4.5,
    § 3.7 (e)). Les gardes de l'assertion et des introductions sont ajoutées à la combinaison. Côté D seulement
    (côté Δ, les contraintes sont écrites ; § 3.12)."""
    D, K = cas.description, cas.connaissances
    o = ordre(K)
    ctx_sorte = {c.id: c.sorte for c in D.contextes}
    points = {p.id: p for p in D.points}
    refs = {r.id: r for r in D.referents}
    asser = {a.id: a for a in D.assertions}
    restrictions = [e for e in K.entrees if isinstance(e, RestrictionSelection) and e.statut == "attestee"]
    incomp = [e for e in K.entrees if isinstance(e, Incompatibilite) and e.statut == "attestee" and e.forme == "type"]
    if not restrictions or not incomp:
        return []

    def type_intro(rid):
        r = refs.get(rid)
        if r is None or r.introduit_par not in asser:
            return None, ()
        a = asser[r.introduit_par]
        if isinstance(a.contenu, Atome) and a.contenu.pred == "type":
            return a.contenu.type, a.garde.conditions
        return None, ()

    def valeurs(t):  # [(condition ou None, type concret)]
        if isinstance(t, Alternatifs) and t.point in points:
            return [((t.point, v), Concept(v) if v != VALEUR_INCONNUE else INCONNU) for v in points[t.point].domaine]
        if t is None:
            return []
        return [(None, t)]

    def incompatible(requis, t):
        for inc in incomp:
            for (x, y) in ((inc.a, inc.b), (inc.b, inc.a)):
                if o.sous(Concept(requis), Concept(x)) is not None and o.sous(t, Concept(y)) is not None:
                    return inc
        return None

    out = []
    for a in D.assertions:
        c = a.contenu
        if not (isinstance(c, Atome) and c.pred == "role" and a.qualification.polarite == "pos"):
            continue
        e, x = c.args
        te, ge = type_intro(e)
        tx, gx = type_intro(x)
        for R in restrictions:
            if R.role != c.valeur or ctx_sorte.get(a.qualification.contexte) not in R.domaine:
                continue
            interdits = []
            for (ce, ve) in valeurs(te):
                if isinstance(ve, Inconnu) or o.sous(ve, Concept(R.predicat)) is None:
                    continue
                for (cx, vx) in valeurs(tx):
                    if isinstance(vx, Inconnu):
                        continue
                    inc = incompatible(R.requis, vx)
                    if inc is None:
                        continue
                    base = [p for p in (ce, cx) if p is not None]
                    gardes = list(a.garde.conditions) + list(ge) + list(gx)
                    for comb in itertools.product(*[[(p, v) for v in vs] for (p, vs) in gardes]):
                        tout = tuple(sorted(set(base) | set(comb)))
                        # une combinaison qui donne deux valeurs à un même point est vide : elle n'interdit rien
                        if len({p for p, _ in tout}) == len(tout):
                            interdits.append(tout)
            if interdits:
                out.append(Contrainte(f"rs:{R.id}:{a.id}", "restriction_de_selection", tuple(sorted(set(interdits))),
                                      source=f"{R.id} + incompatibilité attestée", sorte="restriction_de_selection"))
    return out


def contraintes_du_cas(cas: Cas) -> list:
    """Les contraintes dures : celles de D, celles de Δ, et celles que K fonde (§ 3.1)."""
    return list(cas.description.contraintes) + list(cas.definition.contraintes) + contraintes_derivees(cas)


def ancrage_incoherent(cas: Cas, i: dict) -> Optional[tuple]:
    """§ 3.3, RS 6, tel que le précise § 3.13, D3 : « une éventualité n'a qu'un ancrage par rapport au moment de sa
    situation » est une contrainte de cohérence des interprétations. Elle exclut une interprétation qui donnerait deux
    ancrages à une même éventualité (une classe de coréférence, dans un même contexte, dans une branche des alternatives
    de l'auteur) : deux appuis positifs d'ancrage de valeurs différentes, de l'auteur, sans hypothèse. Elle ne fonde
    aucun appui négatif (D3 ; D4) : un ancrage affirmé n'en réfute un autre que par une négation explicite ou une
    incompatibilité attestée. Rend (éventualité, valeurs) pour une incohérence, None sinon."""
    D = cas.description
    valeurs = {a.contenu.valeur for a in D.assertions if isinstance(a.contenu, Atome) and a.contenu.pred == "ancrage"
               and a.qualification.polarite == "pos"}
    if len(valeurs) < 2:  # pas deux valeurs écrites : rien à trouver (les règles de K peuvent en dériver ; non traité)
        return None
    Ri = resoudre_description(D, i)
    for w in branches_de(Ri):
        base = Base(Ri, cas.connaissances, w)
        par_eventualite = {}
        for f in base.faits.get("ancrage", []):
            if f.fond.hyps or not de_l_auteur(f.fond):
                continue
            par_eventualite.setdefault((base.classe(f.atome.args[0]), f.ctx), set()).add(f.atome.valeur)
        for (classe, _), vals in par_eventualite.items():
            if len(vals) > 1:
                return (min(classe), tuple(sorted(vals)))
    return None


def cle_preference(i: dict, preferences) -> tuple:
    """L'ordre des préférences (étude § 4.4) : il n'ordonne que l'examen et l'affichage, jamais I (T19)."""
    cle = []
    for pr in preferences:
        if pr.point is not None and pr.ordre:
            v = i.get(pr.point)
            cle.append(pr.ordre.index(v) if v in pr.ordre else len(pr.ordre))
        elif pr.couplage:
            vs = [i.get(p) for p in pr.couplage]
            cle.append(0 if len(set(vs)) == 1 else 1)
    return tuple(cle)


def interpretations_admissibles(cas: Cas, points=None, contraintes=None) -> list:
    """I = { i ∈ Ω : i ne viole aucune contrainte dure } (étude § 3.4, T1), moins les interprétations qui donneraient
    deux ancrages à une même éventualité (RS 6, § 3.13, D3 : une contrainte de cohérence). Ordonné par les préférences,
    puis par l'ordre de Ω ; l'ensemble ne dépend d'aucune préférence."""
    pts = points_du_cas(cas) if points is None else points
    cs = contraintes_du_cas(cas) if contraintes is None else contraintes
    I = [i for i in omega(pts) if not any(viole(i, c) for c in cs)]
    I = [i for i in I if ancrage_incoherent(cas, i) is None]  # § 3.13, D3 : RS 6, une contrainte de cohérence
    prefs = list(cas.description.preferences) + list(cas.definition.preferences)
    rang = {id(i): n for n, i in enumerate(I)}
    return sorted(I, key=lambda i: (cle_preference(i, prefs), rang[id(i)]))


def composantes(points, contraintes) -> list:
    """Les composantes de l'hypergraphe des contraintes dures (étude § 3.7 (e), règle e1)."""
    parent = {p.id: p.id for p in points}

    def racine(x):
        while parent[x] != x:
            x = parent[x]
        return x
    for c in contraintes:
        pts = sorted({p for comb in c.interdits for (p, _) in comb if p in parent})
        for a, b in zip(pts, pts[1:]):
            ra, rb = racine(a), racine(b)
            if ra != rb:
                parent[max(ra, rb)] = min(ra, rb)
    groupes = {}
    for p in parent:
        groupes.setdefault(racine(p), set()).add(p)
    return sorted(groupes.values(), key=lambda g: min(g))


# ==============================================================================================================
# § 3.2 La résolution : G_i = ρ(D, i), Q_i = ρ(Δ, i) (étude § 2.1)
# ==============================================================================================================


def resoudre_type(t, i: dict):
    """Sous i, un type d'ensemble de concepts alternatifs devient le concept choisi (ou ⊥) ; une union et une
    conjonction restent ce qu'elles sont (§ 1.4)."""
    if isinstance(t, Alternatifs):
        v = i[t.point]
        return INCONNU if v == VALEUR_INCONNUE else Concept(v)
    if isinstance(t, Union):
        return Union(tuple(resoudre_type(m, i) for m in t.membres))
    if isinstance(t, Conjonction):
        return Conjonction(tuple(resoudre_type(m, i) for m in t.membres))
    return t


def resoudre_atome(a: Atome, i: dict) -> Atome:
    return replace(a, type=resoudre_type(a.type, i)) if a.type is not None else a


def garde_vraie(garde, i: dict) -> bool:
    """Une garde est vraie sous i si chacune de ses conditions l'est (§ 1.6, G 10)."""
    return all(i.get(p) in vals for (p, vals) in garde.conditions)


def resoudre_contenu(c, i):
    if isinstance(c, Atome):
        return resoudre_atome(c, i)
    if isinstance(c, Proposition):
        return replace(c, atomes=tuple(resoudre_atome(a, i) for a in c.atomes))
    if isinstance(c, Quantification):
        return replace(c, restriction=tuple(resoudre_atome(a, i) for a in c.restriction),
                       portee=tuple(resoudre_atome(a, i) for a in c.portee))
    return c


def resoudre_description(D: Description, i: dict) -> Description:
    """ρ(D, i) : les assertions dont la garde est vraie, les types résolus ; plus aucun point (§ 3.2)."""
    asser = tuple(replace(a, contenu=resoudre_contenu(a.contenu, i), garde=replace(a.garde, conditions=()))
                  for a in D.assertions if garde_vraie(a.garde, i))
    presentes = {a.id for a in asser}
    alts = tuple(replace(al, branches=tuple(tuple(x for x in b if x in presentes) for b in al.branches))
                 for al in D.alternatives)
    return replace(D, assertions=asser, alternatives=alts, points=(), contraintes=(), preferences=())


def resoudre_formule(F, i: dict):
    """ρ(Δ, i) : un `Selon` devient la formule de la valeur choisie ; les types sont résolus (§ 3.2)."""
    if F is None:
        return None
    if isinstance(F, Atome):
        return resoudre_atome(F, i)
    if isinstance(F, Et):
        return Et(tuple(resoudre_formule(f, i) for f in F.enfants))
    if isinstance(F, Ou):
        return Ou(tuple(resoudre_formule(f, i) for f in F.enfants))
    if isinstance(F, Non):
        return Non(resoudre_formule(F.corps, i))
    if isinstance(F, Existe):
        return Existe(F.variables, resoudre_formule(F.corps, i))
    if isinstance(F, Compte):
        return replace(F, restriction=resoudre_formule(F.restriction, i), portee=resoudre_formule(F.portee, i))
    if isinstance(F, Selon):
        for (v, f) in F.cas:
            if v == i[F.point]:
                return resoudre_formule(f, i)
        raise ValueError(f"Selon({F.point}) sans cas pour {i[F.point]}")
    raise TypeError(F)


def resoudre_definition(Dl: Definition, i: dict) -> Definition:
    return replace(Dl, suffisante=resoudre_formule(Dl.suffisante, i),
                   necessaire=resoudre_formule(Dl.necessaire if Dl.necessaire is not None else Dl.suffisante, i),
                   points=(), contraintes=(), preferences=())


# ==============================================================================================================
# § 3.3 Les fondements d'un appui
# ==============================================================================================================


@dataclass(frozen=True)
class Fond:
    """Ce sur quoi repose un appui (déf. 2, déf. 3) : les énonciateurs (`auteur`, `cite:X`), les assertions
    employées (les prémisses), les entrées de K, les hypothèses non lexicales (avec leur nature, déf. 4)."""
    enonciateurs: frozenset = frozenset()
    bases: frozenset = frozenset()
    k: frozenset = frozenset()
    hyps: frozenset = frozenset()

    def __or__(self, o: "Fond") -> "Fond":
        return Fond(self.enonciateurs | o.enonciateurs, self.bases | o.bases, self.k | o.k, self.hyps | o.hyps)

    def domine(self, o: "Fond") -> bool:
        return (self.hyps <= o.hyps and self.enonciateurs <= o.enonciateurs and self.bases <= o.bases
                and self.k <= o.k)


VIDE = Fond()
MAX_OPTIONS = 24


def minimiser(options) -> list:
    """Les fondements minimaux (aucun n'est dominé par un autre) ; borné pour rester lisible."""
    uniques = list(dict.fromkeys(options))
    out = [o for o in uniques if not any(p is not o and p != o and p.domine(o) for p in uniques)]
    out.sort(key=lambda o: (len(o.hyps), len(o.enonciateurs), len(o.bases), sorted(map(str, o.hyps)),
                            sorted(o.enonciateurs), sorted(o.bases)))
    return out[:MAX_OPTIONS]


AUTEUR = "auteur"


def de_l_auteur(o: Fond) -> bool:
    return o.enonciateurs <= {AUTEUR}


# ==============================================================================================================
# § 3.13, D2 : la compatibilité des hypothèses réunies
# ==============================================================================================================


@dataclass(frozen=True)
class Ecart:
    """§ 3.13, D2 : une réunion d'hypothèses écartée parce qu'incompatible, avec le critère ((i), (ii) ou (iii)), son
    détail et l'endroit où elle a été écartée. L'écart est consigné, jamais silencieux."""
    hypotheses: frozenset
    critere: str
    detail: str
    lieu: str = ""


_JOURNAUX: list = []  # la pile des journaux d'écarts ouverts (voir `journaliser`)


@contextmanager
def journaliser():
    """Ouvre un journal : les écarts consignés pendant le bloc y sont recueillis (sans doublon)."""
    liste: list = []
    _JOURNAUX.append(liste)
    try:
        yield liste
    finally:
        _JOURNAUX.pop()


def consigner(e: Ecart):
    if _JOURNAUX and e not in _JOURNAUX[-1]:
        _JOURNAUX[-1].append(e)


def _donnees_hypothese(a: Assertion) -> tuple:
    """(occurrence, valeur, suppose) de l'hypothèse qu'est une assertion supposée (§ 3.13, D2). `suppose` : l'assertion
    atomique supposée, positive, ou sa négation (une proposition niée d'un seul atome, sans variable locale), sous la
    forme (polarité, prédicat, arguments, type, valeur, contexte). L'ancrage est le seul prédicat à valeur unique du
    langage (RS 6) : une assertion supposée d'ancrage donne une valeur à l'occurrence `ancrage(e)` (critère (i))."""
    c, q = a.contenu, a.qualification
    if isinstance(c, Atome) and q.polarite == "pos":
        at, pol = c, "pos"
    elif isinstance(c, Proposition) and q.polarite == "neg" and not c.locales and len(c.atomes) == 1:
        at, pol = c.atomes[0], "neg"
    else:
        return None, None, None
    sup = (pol, at.pred, tuple(at.args), at.type, at.valeur, q.contexte)
    if at.pred == "ancrage" and pol == "pos":
        return f"ancrage({at.args[0]})", at.valeur, sup
    return None, None, sup


def raison_incompatibilite(H, incompatibles=(), test_ii=None) -> Optional[tuple]:
    """§ 3.13, D2 : (critère, détail) si la réunion H est incompatible, None sinon. Une réunion est incompatible si :
    (i) deux hypothèses donnent deux valeurs différentes à un même point ou à une même occurrence ;
    (ii) les assertions qu'elles supposent, ajoutées à la base, rendent contradictoire (valeur B) un atome supposé :
         H contient un des ensembles `incompatibles` de la base (`Base.incompatibles`) ;
    (iii) elles supposent l'une une assertion, l'autre sa négation.
    `test_ii(H)`, s'il est donné, teste le critère (ii) sur la base augmentée de toutes les assertions supposées de la
    réunion (`incompatibilite_sur_base_augmentee`) : il voit une contradiction entre des hypothèses de deux branches."""
    avec_occurrence = [h for h in H if h.occurrence is not None]
    if len(avec_occurrence) > 1:
        vues = {}
        for h in sorted(avec_occurrence, key=str):
            if h.occurrence in vues and vues[h.occurrence] != h.valeur:
                return "i", f"{h.occurrence} = {vues[h.occurrence]} et {h.valeur}"
            vues[h.occurrence] = h.valeur
    sup = {h.suppose for h in H if h.suppose is not None}
    if len(sup) > 1:
        for t in sorted(sup, key=str):
            if t[0] == "pos" and ("neg",) + t[1:] in sup:
                return "iii", f"{t[1]}{t[2]} supposé, et sa négation"
    for g in incompatibles:
        if g <= H:
            return "ii", "un atome supposé devient contradictoire : " + ", ".join(sorted(str(h) for h in g))
    if test_ii is not None:
        g = test_ii(H)
        if g is not None:
            return "ii", "un atome supposé devient contradictoire, sur la base augmentée de la réunion : " + \
                ", ".join(sorted(str(h) for h in g))
    return None


def reunion_compatible(H, incompatibles=(), lieu: str = "", test_ii=None) -> bool:
    """§ 3.13, D2 : vrai si la réunion H est admise ; sinon l'écart est consigné (`consigner`) et le résultat est faux."""
    r = raison_incompatibilite(H, incompatibles, test_ii)
    if r is None:
        return True
    consigner(Ecart(frozenset(H), r[0], r[1], lieu))
    return False


def produit(a: list, b: list, base=None) -> list:
    """Le produit de deux listes de fondements. § 3.13, D2 : tout ensemble d'hypothèses retenu doit être compatible,
    qu'il soit seul ou qu'il résulte d'une réunion, même si l'un des ensembles réunis contient l'autre : un ensemble
    incompatible est écarté et consigné. Les critères (i) et (iii) se lisent sur les hypothèses seules ; le critère (ii)
    se lit sur la base (`Base.incompatibles`), une fois la base construite."""
    out = []
    inc = None
    for x in a:
        for y in b:
            f = x | y
            if f.hyps:
                if inc is None:
                    inc = base.incompatibles() if base is not None and base._pret and not base._en_calcul else ()
                if not reunion_compatible(f.hyps, inc, "produit des appuis"):
                    continue
            out.append(f)
    return minimiser(out)


# ==============================================================================================================
# § 3.3 Le modèle de Belnap sous (i, w) : la base des faits signés, close par K et par le langage
# ==============================================================================================================

PREDS_TYPES = ("type", "propriete", "relation")
PREDS_SANS_CONTEXTE = ("dans", "succede", "meme", "distinct", "meme_individu")


@dataclass(frozen=True)
class Fait:
    """Un appui positif : un atome clos (des référents), un contexte, ses fondements."""
    atome: Atome
    ctx: Optional[str]
    fond: Fond


@dataclass(frozen=True)
class Niee:
    """Une proposition niée : ¬∃ locales. ∧ atomes, dans un contexte, avec ses fondements. Toute négation du langage
    s'y ramène (§ 3.3) : une assertion négative, « aucun », la contraposition d'une règle de K, une incompatibilité
    indexée. Ces origines sont les seules (§ 3.13, D4) : l'exclusivité de l'ancrage (RS 6) n'en est plus une (D3), et
    la situation n'en a jamais été une (RS 5)."""
    locales: tuple  # noms
    atomes: tuple
    ctx: Optional[str]
    fond: Fond


@dataclass(frozen=True)
class Enonce:
    """Une quantification énoncée gardée telle quelle, pour les quantifications de la requête (§ 3.5, RS 11)."""
    q: Quantification
    ctx: str
    fond: Fond


class BudgetEpuise(Exception):
    pass


class Budget:
    """Le budget du calcul (étude § 3.7 (f)) : un nombre de substitutions examinées."""

    def __init__(self, n: Optional[int]):
        self.reste = n

    def depenser(self, n: int = 1):
        if self.reste is None:
            return
        if self.reste < n:
            self.reste = 0
            raise BudgetEpuise()
        self.reste -= n


def _repr(classe) -> str:
    return min(classe)


class Base:
    """§ 3.3 : le modèle de Belnap de la description résolue ρ(D, i), dans la branche w de ses alternatives, clos
    par K et par les propriétés du langage. Il porte, par contexte, des faits positifs et des propositions niées,
    chacun avec ses fondements.

    § 3.13, D4 : les propositions niées (les appuis négatifs) n'ont que ces sources, et aucune autre ; aucune ne vient du
    silence. (1) Une négation explicite de l'auteur (`_construire`, une assertion négative). (2) Une implication négative
    attestée : une incompatibilité contextualisée (`_rs_incompatibilites`, RS 9), ou une distinction documentaire ou
    dite (`distinction`, `distinct`). (3) Une quantification énoncée (`_construire`, RS 4 « aucun » ;
    `_rs_quantifications`, RS 10 « tous », « tous sauf », « seul »). Les négations dérivées (la contraposition d'une règle
    de K, RS 7 ; l'union des types niés, RS 13) sont rattachées à ces sources : elles transmettent une négation qui
    en vient. L'exclusivité de l'ancrage (RS 6) en était une et a été retirée (D3)."""

    def __init__(self, D: Description, K: Connaissances, w: dict, supposees=()):
        self.D, self.K, self.ordre, self.w = D, K, ordre(K), w
        self.contextes = {c.id: c for c in D.contextes}
        dans_alt = {x: (al.id, n) for al in D.alternatives for n, b in enumerate(al.branches) for x in b}
        self.assertions = {a.id: a for a in D.assertions
                           if a.id not in dans_alt or w.get(dans_alt[a.id][0]) == dans_alt[a.id][1]}
        self.referents = {r.id: r for r in D.referents}
        self.situations = [r.id for r in D.referents if r.sorte == "situation"]
        # Les référents présents et le fondement de leur introduction (RS 1 : un appui dit de quoi il parle).
        self.intro: dict[str, Fond] = {}
        for r in D.referents:
            if r.introduit_par is None:
                self.intro[r.id] = VIDE
                continue
            a = self.assertions.get(r.introduit_par)
            if a is None or a.qualification.polarite != "pos" or a.qualification.modalite == "possible":
                continue
            self.intro[r.id] = self._fond_propre(a)
        # Les classes de coréférence (RS 1) : la fermeture des `meme` affirmés de l'auteur entre présents.
        parent = {r: r for r in self.intro}

        def racine(x):
            while parent[x] != x:
                x = parent[x]
            return x
        for a in self.assertions.values():
            c = a.contenu
            q = a.qualification
            if isinstance(c, Atome) and c.pred == "meme" and q.polarite == "pos" and q.modalite == "affirme":
                x, y = c.args
                if x in parent and y in parent:
                    rx, ry = racine(x), racine(y)
                    if rx != ry:
                        parent[max(rx, ry)] = min(rx, ry)
        groupes = {}
        for r in parent:
            groupes.setdefault(racine(r), set()).add(r)
        self._classe = {r: frozenset(groupes[racine(r)]) for r in parent}
        self.faits: dict[str, list] = {}
        self._cles_faits = set()
        self.niees: list = []
        self._cles_niees = set()
        self.enonces: list = []
        self._incompatibles: Optional[tuple] = None
        self._pret = False
        self._en_calcul = False
        # § 3.13, D2 : les écarts produits pendant la construction et la clôture ne sont pas perdus : ils sont gardés ici
        # et repris dans le journal de la branche (`evaluer_branche`)
        with journaliser() as ecarts_construction:
            self._construire()
            self._ajouter_supposees(supposees)
            self._cloturer()
        self.ecarts_construction = tuple(ecarts_construction)
        for e in self.ecarts_construction:  # et, si un journal est ouvert autour, dans celui-ci aussi
            consigner(e)
        self._pret = True

    # --- les fondements -------------------------------------------------------------------------------------
    def _fond_propre(self, a: Assertion) -> Fond:
        q = a.qualification
        hyps = frozenset()
        if q.modalite == "supposee":
            occ, val, sup = _donnees_hypothese(a)
            hyps = frozenset({Hypothese(q.nature, q.contenu or a.id, occ, val, sup)})
        return Fond(frozenset({q.enonciateur}), frozenset({a.id}), frozenset(), hyps)

    def _fond_de(self, a: Assertion, ids) -> Optional[Fond]:
        """Le fondement d'un appui tiré de a : le sien et l'introduction de chaque référent qu'il cite (RS 1). None si
        un référent cité n'est pas présent : l'assertion n'appuie rien."""
        f = self._fond_propre(a)
        for x in ids:
            if x not in self.intro:
                return None
            if self.referents.get(x) is not None and self.referents[x].introduit_par == a.id:
                continue
            f = f | self.intro[x]
        return f

    def classe(self, x) -> Optional[frozenset]:
        if isinstance(x, frozenset):
            return x
        return self._classe.get(x)

    def classes(self, sorte=None) -> list:
        vues = []
        for c in dict.fromkeys(self._classe.values()):
            if sorte is None or compatible(sorte, self.sorte_classe(c)):
                vues.append(c)
        return vues

    def sorte_classe(self, c) -> str:
        return self.referents[_repr(c)].sorte

    def _ajouter_supposees(self, hyps):
        """§ 3.13, D2 (ii) : ajoute à la base les assertions que supposent des hypothèses (venues d'une autre branche),
        chacune sous son hypothèse, si elle n'y est pas déjà et si ses référents sont présents."""
        for h in hyps:
            if h.suppose is None:
                continue
            pol, pred, args, type_, valeur, ctx = h.suppose
            if any(isinstance(x, str) and x not in self.intro for x in args):
                continue
            atome = Atome(pred, tuple(args), type=type_, valeur=valeur)
            if pol == "pos" and any(f.ctx == (None if pred in PREDS_SANS_CONTEXTE else ctx) and f.atome == atome and
                                    h in f.fond.hyps for f in self.faits.get(pred, [])):
                continue
            f = Fond(hyps=frozenset({h}))
            for x in args:
                if isinstance(x, str):
                    f = f | self.intro[x]
            if pol == "pos":
                self.ajouter_fait(Fait(atome, None if pred in PREDS_SANS_CONTEXTE else ctx, f))
            else:
                self.ajouter_niee(Niee((), (atome,), ctx, f))

    def _assertion_deja_contredite(self, aid: str) -> bool:
        """Une assertion négative (« s n'est pas à la fois A et B ») que la base contredit déjà sans hypothèse : une
        instance de ses atomes est appuyée sans hypothèse. Une contradiction de la description, non des hypothèses
        (§ 3.13, D2 (ii), seconde revue) : ce qui s'en déduit n'est pas compté comme ajouté par un ensemble."""
        memo = self.__dict__.setdefault("_contredites", {})
        if aid not in memo:
            a = self.assertions.get(aid)
            memo[aid] = bool(a is not None and a.qualification.polarite == "neg" and
                             a.qualification.modalite != "supposee" and isinstance(a.contenu, Proposition) and
                             any(not o.hyps for (_, os) in solutions_selection(
                                 self, tuple(a.contenu.atomes), {}, a.qualification.contexte, {}) for o in os))
        return memo[aid]

    def incompatibles(self) -> tuple:
        """§ 3.13, D2 (ii), dans sa portée exacte : les ensembles minimaux d'hypothèses qui, ajoutés à la base, rendent
        contradictoire (valeur B) un atome OU une proposition niée qui ne l'était pas dans la base sans hypothèse.
        - Un atome : pour chaque fait, chaque réfutation de son atome (RS 13) donne l'ensemble des hypothèses du fait et
          de la réfutation.
        - Une proposition niée de plusieurs atomes (« s n'est pas à la fois A et B ») : chaque instance de ses atomes
          appuyée par des faits donne l'ensemble des hypothèses de la proposition et de ces faits.
        Une contradiction déjà présente sans hypothèse (l'atome ou la proposition a un appui des deux signes sans
        hypothèse) ne rend aucun ensemble incompatible : elle est une contradiction de la description, rapportée à part
        (valeur B), et n'est pas comptée ici. Calculé à la demande."""
        if self._incompatibles is None:
            out = set()
            self._en_calcul = True
            try:
                with journaliser() as ecarts_calcul:
                    for pred, fs in list(self.faits.items()):
                        if pred in PREDS_SANS_CONTEXTE:
                            continue
                        for f in fs:
                            refs = refutations_selection(self, (f.atome,), {}, f.ctx)
                            if any(not o.hyps for o in refs) and any(not o.hyps for o in appuis(self, f.atome, {}, f.ctx)):
                                continue  # l'atome est déjà B sans hypothèse : ce n'est pas une incompatibilité d'hypothèses
                            for o in refs:
                                if any(self._assertion_deja_contredite(b) for b in o.bases):
                                    continue  # cette réfutation vient d'une négation déjà contredite sans hypothèse
                                H = f.fond.hyps | o.hyps
                                if H:
                                    out.add(H)
                    for n in list(self.niees):
                        if len(n.atomes) < 2:
                            continue  # le cas d'un atome est celui des faits, ci-dessus
                        hs = {n.fond.hyps | o.hyps for (_, os) in solutions_selection(self, tuple(n.atomes), {}, n.ctx, {})
                              for o in os}
                        if frozenset() in hs:
                            continue  # déjà contredite sans hypothèse
                        out.update(h for h in hs if h)
            finally:
                self._en_calcul = False
            for e in ecarts_calcul:  # D2 : les écarts du calcul sont consignés dans le journal ouvert, s'il y en a un
                consigner(e)
            self._incompatibles = tuple(sorted((h for h in out if not any(g < h for g in out)),
                                               key=lambda h: (len(h), sorted(map(str, h)))))
        return self._incompatibles

    # --- l'ajout ---------------------------------------------------------------------------------------------
    def ajouter_fait(self, f: Fait) -> bool:
        cle = (f.atome, f.ctx, f.fond.enonciateurs, f.fond.hyps)
        if cle in self._cles_faits:
            return False
        self._cles_faits.add(cle)
        self.faits.setdefault(f.atome.pred, []).append(f)
        return True

    def ajouter_niee(self, n: Niee) -> bool:
        cle = (n.locales, n.atomes, n.ctx, n.fond.enonciateurs, n.fond.hyps)
        if cle in self._cles_niees:
            return False
        self._cles_niees.add(cle)
        self.niees.append(n)
        return True

    # --- RS 1 à RS 5 : ce que disent les assertions ----------------------------------------------------------
    def _construire(self):
        for a in self.assertions.values():
            q, c = a.qualification, a.contenu
            if q.modalite == "possible":
                continue  # RS 1 : seule une assertion affirmée (ou supposée, sous son hypothèse) appuie
            ctx = q.contexte
            if isinstance(c, Atome) and q.polarite == "pos":
                f = self._fond_de(a, [x for x in c.args if isinstance(x, str)])
                if f is None:
                    continue
                if c.pred == "meme":
                    continue  # la coréférence fait les classes ; elle n'est pas un fait de plus
                self.ajouter_fait(Fait(c, None if c.pred in PREDS_SANS_CONTEXTE else ctx, f))
            elif isinstance(c, Proposition) and q.polarite == "neg":
                consts = [x for at in c.atomes for x in at.args if isinstance(x, str)]
                f = self._fond_de(a, consts)
                if f is None:
                    continue
                self.ajouter_niee(Niee(tuple(n for (n, _) in c.locales), c.atomes, ctx, f))
            elif isinstance(c, Quantification) and q.polarite == "pos":
                consts = [x for at in c.restriction + c.portee for x in at.args if isinstance(x, str)] + list(c.membres)
                f = self._fond_de(a, consts)
                if f is None:
                    continue
                self.enonces.append(Enonce(c, ctx, f))
                if c.quant == "aucun":  # RS 4 : « aucun » est la négation d'une proposition, sur son domaine
                    x = c.variable[0]
                    atomes = c.restriction + c.portee
                    if c.situation is not None:
                        atomes = atomes + (Atome("dans", (Var(x), c.situation)),)
                    self.ajouter_niee(Niee((x,), atomes, ctx, f))
        # RS 5 : la situation d'un référent est un fait de structure, unique.
        for rid, r in self.referents.items():
            if rid in self.intro and r.situation is not None:
                self.ajouter_fait(Fait(Atome("dans", (rid, r.situation)), None, self.intro[rid]))

    # --- la clôture (RS 7 à RS 10) ---------------------------------------------------------------------------
    # § 3.13, D3 : RS 6 (l'exclusivité de l'ancrage) n'est plus une règle de la clôture : elle ne fonde plus d'appui
    # négatif. Elle reste une contrainte de cohérence des interprétations (`ancrage_incoherent`).
    def _cloturer(self):
        for _ in range(12):
            change = False
            change |= self._rs_regles()
            change |= self._rs_typiques()
            change |= self._rs_incompatibilites()
            change |= self._rs_quantifications()
            if not change:
                return

    def _contextes_actifs(self):
        return sorted({f.ctx for fs in self.faits.values() for f in fs if f.ctx is not None} | {RACINE})

    def _fond_k(self, e, nature_defaut="connaissance_non_attestee", contenu=None) -> Fond:
        hyps = frozenset()
        if getattr(e, "statut", "attestee") != "attestee":
            hyps = frozenset({Hypothese(nature_defaut, contenu or e.id)})
        return Fond(frozenset(), frozenset(), frozenset({e.id}), hyps)

    def _regles_effectives(self):
        """Les règles de K, et celles que fondent les définitions conceptuelles (G 21d, G 21e)."""
        for e in self.K.entrees:
            if isinstance(e, Regle):
                yield e, self._fond_k(e), e.sorte != "consequence_conditionnelle"
            elif isinstance(e, DefinitionK):
                x, s = e.variable
                tete = (Atome("type", (Var(x),), type=Concept(e.concept)),)
                vars_ = (e.variable,) + tuple(e.locales)
                if e.suffisante:
                    fk = self._fond_k(e)
                    if e.statut_suffisance != "etablie":
                        fk = fk | Fond(hyps=frozenset({Hypothese("abduction", f"suffisance de {e.id}")}))
                    yield Regle(e.id + ":suff", "condition_suffisante", vars_, e.suffisante, tete), fk, True
                if e.necessaire:
                    fk = self._fond_k(e)
                    if e.statut_necessite != "etablie":
                        fk = fk | Fond(hyps=frozenset({Hypothese("abduction", f"nécessité de {e.id}")}))
                    yield Regle(e.id + ":nec", "condition_necessaire", vars_, tete, e.necessaire), fk, True

    def _rs_regles(self) -> bool:
        """RS 7 : une règle de K transmet le vrai de la prémisse à la conclusion ; sauf une conséquence
        conditionnelle, elle transmet aussi le faux de la conclusion à la prémisse (la contraposition ; étude § 6.3,
        point 5 ; docs/FONDEMENTS_SEMANTIQUES.md § 3.3).
        LIMITE DE COMPLÉTUDE (revue du 29/11, M1), non étendue : la contraposition se fait classe par classe, pour chaque
        liaison τ des variables communes dont la conclusion est réfutée. Une négation globale de la conclusion (« aucune
        personne ») ne devient pas la négation globale de la prémisse (« aucun saint ») : la classe reste N, jamais R."""
        change = False
        for (r, fk, contrapose) in self._regles_effectives():
            sortes = dict(r.variables)
            for ctx in self._contextes_actifs():
                for (sigma, opts) in solutions_selection(self, tuple(r.premisse), {}, ctx, sortes):
                    for at in r.conclusion:
                        if all(sigma.get(v.nom) is not None for v in at.args if isinstance(v, Var)):
                            clos = instancier(at, sigma)
                            for o in opts:
                                change |= self.ajouter_fait(Fait(clos, None if clos.pred in PREDS_SANS_CONTEXTE
                                                                 else ctx, o | fk))
                if not contrapose:
                    continue
                vp = {v.nom for at in r.premisse for v in at.args if isinstance(v, Var)}
                vc = sorted({v.nom for at in r.conclusion for v in at.args if isinstance(v, Var)} & vp)
                for valeurs in itertools.product(*[self.classes(sortes.get(v)) for v in vc]):
                    tau = dict(zip(vc, valeurs))
                    for o in refutations_selection(self, tuple(r.conclusion), tau, ctx):
                        locales = tuple(sorted(vp - set(vc)))
                        atomes = tuple(instancier(at, tau) for at in r.premisse)
                        change |= self.ajouter_niee(Niee(locales, atomes, ctx, o | fk))
        return change

    def _rs_typiques(self) -> bool:
        """RS 8 : une connaissance typique ne déduit rien ; elle fonde une hypothèse de nature connaissance_typique
        (étude, déf. 4)."""
        change = False
        for e in self.K.entrees:
            if not isinstance(e, Typique) or e.forme not in ("type", "propriete"):
                continue
            for f in list(self.faits.get(e.forme, [])):
                if self.ordre.sous(f.atome.type, Concept(e.a)) is None:
                    continue
                x = f.atome.args[0]
                h = Fond(hyps=frozenset({Hypothese("connaissance_typique", f"{e.id}({x})")}), k=frozenset({e.id}))
                change |= self.ajouter_fait(Fait(Atome(e.forme, (x,), type=Concept(e.b)), f.ctx, f.fond | h))
        return change

    def _rs_incompatibilites(self) -> bool:
        """RS 9 : une incompatibilité attestée et indexée donne la négation de l'autre type pour le même porteur,
        dans le même contexte, et au même moment si elle est indexée par le moment (étude § 6.2). Les deux sens."""
        change = False
        for e in self.K.entrees:
            if not isinstance(e, Incompatibilite):
                continue
            fk = self._fond_k(e)
            for (a, b) in ((e.a, e.b), (e.b, e.a)):
                if e.forme in ("type", "propriete", "relation"):
                    for f in list(self.faits.get(e.forme, [])):
                        if self.ordre.sous(f.atome.type, Concept(a)) is None:
                            continue
                        n = Niee((), (Atome(e.forme, f.atome.args, type=Concept(b)),), f.ctx, f.fond | fk)
                        change |= self.ajouter_niee(n)
                elif e.forme == "etat":
                    for f in list(self.faits.get("type", [])):
                        ev = f.atome.args[0]
                        r = self.referents.get(ev)
                        if r is None or r.sorte != "etat" or self.ordre.sous(f.atome.type, Concept(a)) is None:
                            continue
                        for p in self.faits.get("role", []):
                            if p.atome.valeur != "porteur" or p.ctx != f.ctx or \
                                    self.classe(p.atome.args[0]) != self.classe(ev):
                                continue
                            x = p.atome.args[1]
                            atomes = [Atome("type", (Var("_S"),), type=Concept(b)),
                                      Atome("role", (Var("_S"), x), valeur="porteur")]
                            fond = f.fond | p.fond | fk
                            if "moment" in e.indexation:
                                anc = [g for g in self.faits.get("ancrage", []) if g.ctx == f.ctx and
                                       self.classe(g.atome.args[0]) == self.classe(ev)]
                                if r.situation is None or not anc:
                                    continue  # sans moment connu, l'incompatibilité indexée ne s'applique pas
                                g = anc[0]
                                atomes += [Atome("dans", (Var("_S"), r.situation)),
                                           Atome("ancrage", (Var("_S"),), valeur=g.atome.valeur)]
                                fond = fond | g.fond
                            change |= self.ajouter_niee(Niee(("_S",), tuple(atomes), f.ctx, fond))
        return change

    def _domaine(self, q: Quantification, ctx: str) -> list:
        """Le domaine d'une quantification énoncée : les classes qui ont un fait dans son contexte (et dans sa
        situation si elle est donnée) ; étude § 6.4 (le domaine par défaut est la situation du chemin)."""
        out = []
        for c in self.classes(q.variable[1] if q.variable[1] not in ("entite", None) else None):
            if q.variable[1] == "entite" and self.sorte_classe(c) not in ("individu", "collection"):
                continue
            if not any(f.ctx == ctx and any(self.classe(x) == c for x in f.atome.args if isinstance(x, str))
                       for fs in self.faits.values() for f in fs):
                continue
            if q.situation is not None and not any(self.referents[m].situation == q.situation for m in c):
                continue
            out.append(c)
        return out

    def _rs_quantifications(self) -> bool:
        """RS 10 : « tous » (et « tous sauf ») déduit la portée de chaque élément du domaine qui satisfait la
        restriction, et contrapose ; « seul » nie la restriction de tout élément du domaine établi distinct des
        seuls (étude § 6.4). Un élément « sauf » n'est retiré que s'il est établi distinct des exceptions."""
        change = False
        for en in self.enonces:
            q, ctx = en.q, en.ctx
            x = q.variable[0]
            membres = [self.classe(m) for m in q.membres if self.classe(m) is not None]
            for c in self._domaine(q, ctx):
                distinctions = []
                if q.quant in ("tous_sauf", "seul"):
                    if c in membres:
                        continue
                    ok = True
                    for m in membres:
                        d = distinction(self, c, m)
                        if not d:
                            ok = False
                            break
                        distinctions.append(d[0])
                    if not ok:
                        continue
                fd = en.fond
                for d in distinctions:
                    fd = fd | d
                sigma = {x: c}
                if q.quant in ("tous", "tous_sauf"):
                    for (s2, opts) in solutions_selection(self, q.restriction, sigma, ctx, {x: q.variable[1]}):
                        for at in q.portee:
                            clos = instancier(at, s2)
                            for o in opts:
                                change |= self.ajouter_fait(Fait(clos, None if clos.pred in PREDS_SANS_CONTEXTE
                                                                 else ctx, o | fd))
                    for o in refutations_selection(self, q.portee, sigma, ctx):
                        n = Niee((), tuple(instancier(at, sigma) for at in q.restriction), ctx, o | fd)
                        change |= self.ajouter_niee(n)
                elif q.quant == "seul":
                    n = Niee((), tuple(instancier(at, sigma) for at in q.restriction), ctx, fd)
                    change |= self.ajouter_niee(n)
        return change


def compatible(sorte_var, sorte_ref) -> bool:
    """La sorte d'une variable admet-elle celle d'un référent ? `entite` : individu ou collection (§ 1.1)."""
    if sorte_var is None:
        return True
    if sorte_var == "entite":
        return sorte_ref in ("individu", "collection")
    return sorte_var == sorte_ref


def instancier(at: Atome, sigma: dict) -> Atome:
    """Remplace les variables liées par le représentant de leur classe (ou l'identifiant du contexte)."""
    args = []
    for x in at.args:
        if isinstance(x, Var) and sigma.get(x.nom) is not None:
            v = sigma[x.nom]
            args.append(_repr(v) if isinstance(v, frozenset) else v)
        else:
            args.append(x)
    ctx = at.contexte
    if isinstance(ctx, Var) and sigma.get(ctx.nom) is not None:
        ctx = sigma[ctx.nom]
    return replace(at, args=tuple(args), contexte=ctx)


# ==============================================================================================================
# § 3.4 Les appuis positifs (RS 1, RS 12)
# ==============================================================================================================


def _valeur_terme(base: Base, t, sigma: dict):
    """La valeur d'un terme : la classe d'un référent, ou celle que σ donne à une variable (None si non liée)."""
    if isinstance(t, Var):
        return sigma.get(t.nom)
    if t in base.contextes and t not in base._classe:
        return t
    return base.classe(t)


def _ctx_effectif(at: Atome, sigma: dict, ctx):
    if at.pred in PREDS_SANS_CONTEXTE:
        return None
    if at.contexte is None:
        return ctx
    if isinstance(at.contexte, Var):
        return sigma.get(at.contexte.nom, "?non-lie")
    return at.contexte


def _hyps_k(ids) -> frozenset:
    return frozenset(Hypothese("connaissance_non_attestee", i) for i in ids)


def distinction(base: Base, c1, c2) -> list:
    """Les fondements d'une distinction entre deux classes : établie par le texte (`distinct`), ou documentaire
    (deux clés que K dit de deux individus, aucune classe ne portant la clé de l'autre ; NOYAU § 4.1)."""
    out = []
    for f in base.faits.get("distinct", []):
        a, b = (base.classe(x) for x in f.atome.args)
        if (a, b) in ((c1, c2), (c2, c1)):
            out.append(f.fond)
    noms1 = [f for f in base.faits.get("nom", []) if base.classe(f.atome.args[0]) == c1]
    noms2 = [f for f in base.faits.get("nom", []) if base.classe(f.atome.args[0]) == c2]
    for f1 in noms1:
        for f2 in noms2:
            d = base.ordre.distinction_documentee(f1.atome.valeur, f2.atome.valeur)
            if d is None:
                continue
            if any(base.ordre.meme_cle(g.atome.valeur, f2.atome.valeur) for g in noms1) or \
               any(base.ordre.meme_cle(g.atome.valeur, f1.atome.valeur) for g in noms2):
                continue
            out.append(f1.fond | f2.fond | Fond(k=frozenset({d.id})))
    return minimiser(out)


def _chemin_meme_individu(base: Base, c1, c2) -> list:
    """Un chemin de `meme_individu` entre deux classes (une équivalence, sans fusion ; étude § 7.4)."""
    if c1 == c2:
        return [VIDE]
    voisins = {}
    for f in base.faits.get("meme_individu", []):
        a, b = (base.classe(x) for x in f.atome.args)
        voisins.setdefault(a, []).append((b, f.fond))
        voisins.setdefault(b, []).append((a, f.fond))
    vus = {c1: VIDE}
    file = [c1]
    while file:
        x = file.pop(0)
        for (y, fd) in voisins.get(x, ()):
            if y not in vus:
                vus[y] = vus[x] | fd
                file.append(y)
    return [vus[c2]] if c2 in vus else []


def appuis(base: Base, at: Atome, sigma: dict, ctx) -> list:
    """Les appuis positifs d'un atome entièrement lié sous σ, dans le contexte ctx (§ 3.4, RS 12) :
    - un atome typé est appuyé par des faits du même prédicat, de mêmes arguments, dans le même contexte, dont la
      conjonction des types est incluse dans le type demandé (le treillis de K) ;
    - les autres, par un fait égal (un nom à alias près) ;
    - meme : la même classe ; distinct : une distinction ; meme_individu : un chemin d'identités ;
    - contexte_ouvert(C, E) : le contexte C est un enfant du contexte d'évaluation, ouvert par E, de la sorte dite."""
    vals = [_valeur_terme(base, t, sigma) for t in at.args]
    if any(v is None for v in vals):
        return []
    ce = _ctx_effectif(at, sigma, ctx)
    p = at.pred
    if p == "meme":
        return [VIDE] if vals[0] == vals[1] else []
    if p == "distinct":
        return distinction(base, vals[0], vals[1])
    if p == "meme_individu":
        return _chemin_meme_individu(base, vals[0], vals[1])
    if p == "contexte_ouvert":
        c = base.contextes.get(vals[0])
        if c is None or c.parent != ctx or c.sorte != at.valeur or c.ouvert_par not in vals[1]:
            return []
        return [base.intro.get(c.ouvert_par, VIDE)]
    candidats = [f for f in base.faits.get(p, []) if f.ctx == ce and
                 all(base.classe(x) == v for x, v in zip(f.atome.args, vals))]
    if p in PREDS_TYPES:
        out, reussis = [], []
        for k in (1, 2, 3):
            for combo in itertools.combinations(range(len(candidats)), k):
                if any(set(r) <= set(combo) for r in reussis):
                    continue
                types = [candidats[j].atome.type for j in combo]
                t = types[0] if k == 1 else Conjonction(tuple(types))
                r = base.ordre.sous(t, at.type)
                if r is None:
                    continue
                reussis.append(combo)
                fd = Fond(hyps=_hyps_k(r))
                for j in combo:
                    fd = fd | candidats[j].fond
                out.append(fd)
        return minimiser(out)
    out = []
    for f in candidats:
        if p == "nom":
            if base.ordre.meme_cle(f.atome.valeur, at.valeur):
                out.append(f.fond)
        elif f.atome.valeur == at.valeur:
            out.append(f.fond)
    return minimiser(out)


def liaisons_positives(base: Base, at: Atome, sigma: dict, ctx, sortes: dict) -> list:
    """Les extensions de σ qui donnent à l'atome un appui positif, avec leurs fondements : (σ', options)."""
    libres = [t.nom for t in at.args if isinstance(t, Var) and sigma.get(t.nom) is None]
    if isinstance(at.contexte, Var) and sigma.get(at.contexte.nom) is None:
        return []
    if not libres:
        o = appuis(base, at, sigma, ctx)
        return [(sigma, o)] if o else []
    candidats = []
    p = at.pred
    if p == "contexte_ouvert":
        for c in base.contextes.values():
            if c.parent == ctx and c.sorte == at.valeur and c.ouvert_par in base._classe:
                candidats.append((c.id, base.classe(c.ouvert_par)))
    elif p == "meme":
        a, b = at.args
        va, vb = _valeur_terme(base, a, sigma), _valeur_terme(base, b, sigma)
        if va is not None:
            candidats.append((va, va))
        elif vb is not None:
            candidats.append((vb, vb))
    elif p == "meme_individu":
        for c1 in base.classes():
            for c2 in base.classes():
                candidats.append((c1, c2))
    else:
        ce = _ctx_effectif(at, sigma, ctx)
        for f in base.faits.get(p, []):
            if f.ctx == ce:
                candidats.append(tuple(base.classe(x) for x in f.atome.args))
    out = []
    vus = set()
    for valeurs in candidats:
        s2 = dict(sigma)
        ok = True
        for t, v in zip(at.args, valeurs):
            if isinstance(t, Var):
                if s2.get(t.nom) is None:
                    sv = sortes.get(t.nom)
                    if isinstance(v, frozenset):
                        if sv == "contexte" or not compatible(sv, base.sorte_classe(v)):
                            ok = False
                            break
                    elif sv not in (None, "contexte"):
                        ok = False
                        break
                    s2[t.nom] = v
                elif s2[t.nom] != v:
                    ok = False
                    break
            elif _valeur_terme(base, t, sigma) != v:
                ok = False
                break
        if not ok:
            continue
        cle = tuple(sorted((k, str(sorted(v)) if isinstance(v, frozenset) else v) for k, v in s2.items()))
        if cle in vus:
            continue
        vus.add(cle)
        o = appuis(base, at, s2, ctx)
        if o:
            out.append((s2, o))
    return out


# ==============================================================================================================
# § 3.5 Les formules : sélections, appuis des feuilles, valeurs D⁺ et D⁻
# ==============================================================================================================


def selections(F) -> list:
    """Les sélections de F (sa forme disjonctive) : chaque sélection est une suite de feuilles — atomes, Non,
    Existe, Compte (§ 3.5). Un `Selon` doit avoir été résolu."""
    if isinstance(F, (Atome, Non, Existe, Compte)):
        return [(F,)]
    if isinstance(F, Et):
        out = [()]
        for f in F.enfants:
            out = [a + b for a in out for b in selections(f)]
        return out
    if isinstance(F, Ou):
        return [s for f in F.enfants for s in selections(f)]
    raise TypeError(f"formule non résolue : {F!r}")


def libres(F) -> set:
    """Les variables libres d'une formule (§ 1.8)."""
    if F is None:
        return set()
    if isinstance(F, Atome):
        s = {t.nom for t in F.args if isinstance(t, Var)}
        if isinstance(F.contexte, Var):
            s.add(F.contexte.nom)
        return s
    if isinstance(F, (Et, Ou)):
        return set().union(*[libres(f) for f in F.enfants]) if F.enfants else set()
    if isinstance(F, Non):
        return libres(F.corps)
    if isinstance(F, Existe):
        return libres(F.corps) - {n for (n, _) in F.variables}
    if isinstance(F, Compte):
        return (libres(F.restriction) | libres(F.portee)) - {F.variable[0]} | {m.nom for m in F.membres}
    if isinstance(F, Selon):
        return set().union(*[libres(f) for (_, f) in F.cas])
    if isinstance(F, tuple):
        return set().union(*[libres(f) for f in F]) if F else set()
    raise TypeError(F)


def sortes_de(F, acc=None) -> dict:
    """Les sortes déclarées par les Existe et les Compte d'une formule."""
    acc = {} if acc is None else acc
    if isinstance(F, (Et, Ou)):
        for f in F.enfants:
            sortes_de(f, acc)
    elif isinstance(F, Non):
        sortes_de(F.corps, acc)
    elif isinstance(F, Existe):
        acc.update(dict(F.variables))
        sortes_de(F.corps, acc)
    elif isinstance(F, Compte):
        acc[F.variable[0]] = F.variable[1]
        sortes_de(F.restriction, acc)
        sortes_de(F.portee, acc)
    return acc


def _atomes_conjonctifs(F):
    """Les atomes d'une formule purement conjonctive (sinon None)."""
    if isinstance(F, Atome):
        return (F,)
    if isinstance(F, Et) and all(isinstance(f, (Atome, Et)) for f in F.enfants):
        out = ()
        for f in F.enfants:
            a = _atomes_conjonctifs(f)
            if a is None:
                return None
            out += a
        return out
    return None


def _choisir(base, restants, sigma):
    """L'ordre de liaison (lisibilité d'abord) : un atome qui lie ; les autres feuilles une fois leurs variables liées."""
    def lies(f):
        return all(sigma.get(v) is not None for v in libres(f))
    for f in restants:
        if isinstance(f, Atome) and f.pred == "contexte_ouvert":
            return f
    for f in restants:
        if isinstance(f, Atome) and f.pred not in ("meme", "meme_individu", "distinct") and \
                not (isinstance(f.contexte, Var) and sigma.get(f.contexte.nom) is None) and \
                (any(isinstance(t, Var) and sigma.get(t.nom) is not None for t in f.args) or lies(f)):
            return f
    for f in restants:
        if isinstance(f, Atome) and f.pred not in ("meme", "meme_individu", "distinct") and \
                not (isinstance(f.contexte, Var) and sigma.get(f.contexte.nom) is None):
            return f
    for f in restants:
        if isinstance(f, Atome) and (lies(f) or f.pred in ("meme", "meme_individu", "distinct")):
            if f.pred == "meme" and not lies(f) and not any(sigma.get(v) is not None for v in libres(f)):
                continue
            return f
    for f in restants:
        if lies(f):
            return f
    return None


def solutions_selection(base: Base, S: tuple, sigma0: dict, ctx, sortes: dict) -> list:
    """Les arbres positifs d'une sélection (déf. 1) : les σ ⊇ σ0 qui lient ses variables et donnent à chaque
    feuille un appui positif, avec leurs fondements minimaux."""
    out = []

    def rec(restants, sigma, opts):
        if not restants:
            out.append((sigma, opts))
            return
        f = _choisir(base, restants, sigma)
        if f is None:
            return
        reste = tuple(g for g in restants if g is not f)
        if isinstance(f, Atome):
            for (s2, o) in liaisons_positives(base, f, sigma, ctx, sortes):
                no = produit(opts, o, base)
                if no:
                    rec(reste, s2, no)
        else:
            o = options_pos_feuille(base, f, sigma, ctx, sortes)
            if o:
                rec(reste, sigma, produit(opts, o, base))
    rec(tuple(S), dict(sigma0), [VIDE])
    return out


def solutions(base: Base, F, sigma0: dict, ctx, sortes: dict) -> list:
    """Les arbres positifs de F : ceux de ses sélections."""
    out = []
    for S in selections(F):
        out.extend(solutions_selection(base, S, sigma0, ctx, sortes))
    return out


def options_pos(base: Base, F, sigma: dict, ctx, sortes: dict) -> list:
    """D⁺(F, σ) avec ses fondements (déf. 1) : une sélection dont chaque feuille a un appui positif sous σ, sans
    lier de variable de plus."""
    out = []
    for S in selections(F):
        if not all(sigma.get(v) is not None for f in S for v in libres(f)):
            continue
        combos = [VIDE]
        for f in S:
            if isinstance(f, Atome):
                o = appuis(base, f, sigma, ctx)
            else:
                o = options_pos_feuille(base, f, sigma, ctx, sortes)
            combos = produit(combos, o, base)
            if not combos:
                break
        out.extend(combos)
    return minimiser(out)


def options_neg(base: Base, F, sigma: dict, ctx, sortes: dict) -> list:
    """D⁻(F, σ) avec ses fondements (§ 3.5, RS 13) : chaque sélection de F est réfutée sous σ."""
    combos = [VIDE]
    for S in selections(F):
        o = refutations_selection(base, S, sigma, ctx, sortes)
        combos = produit(combos, o, base)
        if not combos:
            return []
    return combos


def options_pos_feuille(base: Base, f, sigma, ctx, sortes) -> list:
    """L'appui positif d'une feuille non atomique (§ 3.5) :
    Non(G) : la négation échange les appuis : D⁺(¬G) = D⁻(G) ;
    Existe(x̄, G) : un arbre positif de G qui étend σ sur x̄ ;
    Compte : RS 11."""
    if isinstance(f, Non):
        return options_neg(base, f.corps, sigma, ctx, sortes)
    if isinstance(f, Existe):
        s2 = dict(sortes)
        s2.update(dict(f.variables))
        sig = {k: v for k, v in sigma.items() if k not in dict(f.variables)}
        return minimiser([o for (_, os) in solutions(base, f.corps, sig, ctx, s2) for o in os])
    if isinstance(f, Compte):
        return compte_pos(base, f, sigma, ctx, sortes)
    if isinstance(f, Atome):
        return appuis(base, f, sigma, ctx)
    raise TypeError(f)


def options_neg_feuille(base: Base, f, sigma, ctx, sortes) -> list:
    """L'appui négatif d'une feuille non atomique : D⁻(¬G) = D⁺(G) ; D⁻(∃x̄ G) = D⁻(G) sans lier x̄ (une
    réfutation qui vaut pour toute valeur) ; Compte : RS 11."""
    if isinstance(f, Non):
        return options_pos(base, f.corps, sigma, ctx, sortes)
    if isinstance(f, Existe):
        sig = {k: v for k, v in sigma.items() if k not in dict(f.variables)}
        s2 = dict(sortes)
        s2.update(dict(f.variables))
        return options_neg(base, f.corps, sig, ctx, s2)
    if isinstance(f, Compte):
        return compte_neg(base, f, sigma, ctx, sortes)
    raise TypeError(f)


# --- les négations : la proposition niée qu'une sélection entraîne (§ 3.5, RS 13) -----------------------------

def homomorphismes(base: Base, source: tuple, cible: tuple, sigma: dict, ctx_source, ctx_eval,
                   locales=None, etendre=False, fixe=None) -> list:
    """Les homomorphismes h de la proposition `source` dans les atomes `cible` (§ 3.5, RS 13) : chaque atome source
    a une image cible qui l'entraîne (même prédicat, même valeur, même contexte, type de la cible ⊑ type de la
    source) ; une constante (un référent) de la source va sur un terme cible dont la classe est la sienne ; une
    variable locale de la source va, de façon cohérente, sur n'importe quel terme cible, lié ou non.
    Avec `etendre`, une variable cible non liée peut être liée pour recevoir une constante ; le résultat donne alors
    l'extension de σ. Rend [(extension, hypothèses de K non attestées)]."""
    locales = set(locales or ())
    out = []

    def rec(k, m, ext, hyps):
        if k == len(source):
            out.append((dict(ext), hyps))
            return
        a = source[k]
        for b in cible:
            if b.pred != a.pred or len(b.args) != len(a.args):
                continue
            if a.pred == "nom":
                if not base.ordre.meme_cle(a.valeur, b.valeur):
                    continue
            elif a.valeur != b.valeur:
                continue
            if a.pred not in PREDS_SANS_CONTEXTE and ctx_source is not None:
                s_ctx = dict(sigma)
                s_ctx.update(ext)
                if _ctx_effectif(b, s_ctx, ctx_eval) != ctx_source:
                    continue
            h2 = hyps
            if a.type is not None:
                r = base.ordre.sous(b.type, a.type)
                if r is None:
                    continue
                h2 = h2 | _hyps_k(r)
            m2, ext2, ok = dict(m), dict(ext), True
            for (sa, sb) in zip(a.args, b.args):
                if isinstance(sa, Var) and sa.nom in locales:
                    if sa.nom in m2:
                        if m2[sa.nom] != sb:
                            ok = False
                            break
                    else:
                        if fixe and sa.nom in fixe and fixe[sa.nom] != sb:
                            ok = False
                            break
                        m2[sa.nom] = sb
                    continue
                cs = _valeur_terme(base, sa, sigma) if not isinstance(sa, Var) else sigma.get(sa.nom)
                if cs is None:
                    ok = False
                    break
                if isinstance(sb, Var):
                    vb = ext2.get(sb.nom, sigma.get(sb.nom))
                    if vb is None:
                        if etendre:
                            ext2[sb.nom] = cs
                            continue
                        ok = False
                        break
                    if vb != cs:
                        ok = False
                        break
                elif _valeur_terme(base, sb, sigma) != cs:
                    ok = False
                    break
            if ok:
                rec(k + 1, m2, ext2, h2)
    rec(0, {}, {}, frozenset())
    return out


def _niees_unaires(base: Base, at: Atome):
    for n in base.niees:
        if len(n.atomes) == 1 and n.atomes[0].pred == at.pred:
            yield n


def refutations_atome(base: Base, at: Atome, sigma: dict, ctx, etendre=False) -> list:
    """L'appui négatif d'un atome seul (§ 3.5, RS 13, cas unaire) :
    - un atome typé est réfuté si son type est inclus dans l'union des types niés de son prédicat pour les mêmes
      arguments (le treillis de K : nier A et nier B nie A ∪ B) ;
    - les autres, par une proposition niée égale ;
    - meme et meme_individu, par une distinction (la même classe dite deux donne B) ; distinct n'est jamais réfuté
      (la même classe : une substitution invalide, non une réfutation ; NOYAU § 4.1).
    Avec `etendre`, rend [(extension de σ, fondement)]."""
    p = at.pred
    if p in ("meme", "meme_individu"):
        vals = [_valeur_terme(base, t, sigma) for t in at.args]
        out = []
        if all(v is not None for v in vals):
            out = [({}, o) for o in distinction(base, vals[0], vals[1])]
        elif etendre:
            for f in base.faits.get("distinct", []):
                a, b = (base.classe(x) for x in f.atome.args)
                for (x, y) in ((a, b), (b, a)):
                    ext, ok = {}, True
                    for t, v in zip(at.args, (x, y)):
                        cur = _valeur_terme(base, t, sigma)
                        if cur is None and isinstance(t, Var):
                            if ext.get(t.nom, v) != v:
                                ok = False
                            ext[t.nom] = v
                        elif cur != v:
                            ok = False
                    if ok:
                        out.append((ext, f.fond))
        return out if etendre else minimiser([o for (_, o) in out])
    if p in ("distinct", "contexte_ouvert"):
        return []
    # les extensions possibles : celles qu'exige chaque proposition niée unaire, et l'extension vide
    groupes = {(): []}
    for n in _niees_unaires(base, at):
        for (ext, hk) in homomorphismes(base, n.atomes, (replace(at, type=n.atomes[0].type)
                                                       if at.type is not None else at,), sigma, n.ctx, ctx,
                                        locales=n.locales, etendre=etendre):
            cle = tuple(sorted((k, tuple(sorted(v)) if isinstance(v, frozenset) else v) for k, v in ext.items()))
            groupes.setdefault(cle, []).append((n, ext, hk))
    out = []
    for cle, membres in groupes.items():
        ext = dict(membres[0][1]) if membres else {}
        applicables = list(membres) + [m for c2, ms in groupes.items() if c2 != cle and set(c2) < set(cle)
                                       for m in ms]
        if not applicables:
            continue
        if at.type is None:
            for (n, e, hk) in applicables:
                out.append((ext, n.fond | Fond(hyps=_hyps_k(hk))))
            continue
        reussis = []
        for k in (1, 2, 3):
            for combo in itertools.combinations(range(len(applicables)), k):
                if any(set(r) <= set(combo) for r in reussis):
                    continue
                types = [applicables[j][0].atomes[0].type for j in combo]
                t = types[0] if k == 1 else Union(tuple(types))
                r = base.ordre.sous(at.type, t)
                if r is None:
                    continue
                reussis.append(combo)
                fd = Fond(hyps=_hyps_k(r))
                for j in combo:
                    fd = fd | applicables[j][0].fond | Fond(hyps=_hyps_k(applicables[j][2]))
                out.append((ext, fd))
    if etendre:
        return out
    return minimiser([o for (e, o) in out if not e])


def _atomes_de_selection(S: tuple) -> tuple:
    """Les atomes d'une sélection, et ceux du corps conjonctif de ses feuilles Existe (leurs variables locales
    restent non liées) : ce que la sélection entraîne."""
    out = []
    for f in S:
        if isinstance(f, Atome):
            out.append(f)
        elif isinstance(f, Existe):
            a = _atomes_conjonctifs(f.corps)
            if a:
                out.extend(a)
    return tuple(out)


def refutations_selection(base: Base, S: tuple, sigma: dict, ctx, sortes=None, etendre=False) -> list:
    """Une sélection est réfutée sous σ (§ 3.5, RS 13) si l'une de ses feuilles l'est, ou si ses atomes entraînent
    une proposition niée de la base (un homomorphisme de la proposition dans la sélection : étude § 6.4, D41). La
    réfutation porte sur la conjonction entière. Avec `etendre`, rend les extensions de σ qui la réfutent."""
    sortes = sortes or {}
    out = []
    for f in S:
        if isinstance(f, Atome):
            r = refutations_atome(base, f, sigma, ctx, etendre)
            out.extend(r)
        elif etendre:
            out.extend(_extensions_feuille(base, f, sigma, ctx, sortes))
        else:
            out.extend(options_neg_feuille(base, f, sigma, ctx, sortes))
    atomes = _atomes_de_selection(S)
    for n in base.niees:
        if len(n.atomes) == 1:
            continue  # le cas unaire est celui de refutations_atome (et des feuilles Existe)
        for (ext, hk) in homomorphismes(base, n.atomes, atomes, sigma, n.ctx, ctx, locales=n.locales,
                                        etendre=etendre):
            if etendre:
                out.append((ext, n.fond | Fond(hyps=_hyps_k(hk))))
            elif not ext:
                out.append(n.fond | Fond(hyps=_hyps_k(hk)))
    if etendre:
        return out
    return minimiser(out)


def _extensions_feuille(base, f, sigma, ctx, sortes) -> list:
    """Les extensions de σ qui réfutent une feuille non atomique (pour la recherche des réfutations minimales)."""
    out = []
    if isinstance(f, Non):
        for (s2, os) in solutions(base, f.corps, sigma, ctx, sortes):
            ext = {k: v for k, v in s2.items() if k not in sigma and k in libres(f)}
            for o in os:
                out.append((ext, o))
    elif isinstance(f, Existe):
        loc = dict(f.variables)
        s2 = dict(sortes)
        s2.update(loc)
        for ext in liaisons_refutantes(base, f.corps, {k: v for k, v in sigma.items() if k not in loc}, ctx, s2):
            if not any(k in loc for k in ext):
                e = {k: v for k, v in ext.items() if k not in sigma}
                out.append((e, VIDE))
    elif isinstance(f, Compte):
        vs = sorted(v for v in libres(f) if sigma.get(v) is None)
        for valeurs in itertools.product(*[base.classes(sortes.get(v)) for v in vs]):
            s2 = dict(sigma)
            s2.update(dict(zip(vs, valeurs)))
            for o in compte_neg(base, f, s2, ctx, sortes):
                out.append((dict(zip(vs, valeurs)), o))
    return out


def _compatibles(a: dict, b: dict) -> bool:
    return all(b.get(k, v) == v for k, v in a.items())


def _minimales(liaisons: list) -> list:
    uniques = []
    for l in liaisons:
        if l not in uniques:
            uniques.append(l)
    return [l for l in uniques if not any(m != l and all(l.get(k) == v for k, v in m.items()) for m in uniques)]


def liaisons_refutantes(base: Base, F, sigma0: dict, ctx, sortes: dict) -> list:
    """Les extensions minimales de σ0 sous lesquelles F est réfutée (§ 3.5) : chaque sélection l'est (déf. 1,
    les arbres négatifs, généralisés aux propositions niées)."""
    # On ne garde pas que les extensions minimales : une extension plus grande peut porter une réfutation d'un
    # autre fondement (de l'auteur, quand la plus petite n'est que d'une source citée), et la certification en dépend.
    par_selection = []
    for S in selections(F):
        exts = _uniques([e for (e, _) in refutations_selection(base, S, sigma0, ctx, sortes, etendre=True)])
        if not exts:
            return []
        par_selection.append(exts)
    combos = [dict()]
    for exts in par_selection:
        nouveaux = []
        for c in combos:
            for e in exts:
                if _compatibles(c, e):
                    d = dict(c)
                    d.update(e)
                    nouveaux.append(d)
        combos = _uniques(nouveaux)
    return [c for c in combos if _bien_sortee(base, c, sortes)]


def _bien_sortee(base: Base, sigma: dict, sortes: dict) -> bool:
    """Chaque variable liée l'est à une valeur de sa sorte (RF20 ; une classe de référents, ou un contexte)."""
    for v, x in sigma.items():
        s = sortes.get(v)
        if isinstance(x, frozenset):
            if s == "contexte" or not compatible(s, base.sorte_classe(x)):
                return False
        elif s not in (None, "contexte"):
            return False
    return True


def _uniques(liaisons: list) -> list:
    out = []
    for l in liaisons:
        if l not in out:
            out.append(l)
    return out


# --- RS 11 : les quantifications de la requête ---------------------------------------------------------------

def _enonces(base, ctx, quants):
    return [en for en in base.enonces if en.ctx == ctx and en.q.quant in quants]


def _comme_constantes(atomes: tuple, sigma: dict) -> tuple:
    return tuple(instancier(a, sigma) for a in atomes)


def _entraine(base, source_atomes, source_locales, cible_atomes, ctx, fixe=None) -> list:
    """source est entraînée par cible : un homomorphisme de source dans cible (les variables de cible non liées)."""
    return homomorphismes(base, source_atomes, cible_atomes, {}, ctx, ctx, locales=source_locales, fixe=fixe)


def _distincts_deux_a_deux(base, classes_opts, n) -> list:
    out = []
    for combo in itertools.combinations(classes_opts, n):
        fd = [VIDE]
        ok = True
        for (c, os) in combo:
            fd = produit(fd, os, base)
        for (a, _), (b, _) in itertools.combinations(combo, 2):
            d = distinction(base, a, b)
            if not d:
                ok = False
                break
            fd = produit(fd, d, base)
        if ok:
            out.extend(fd)
    return minimiser(out)


def _solutions_quant(base, f: Compte, sigma, ctx, sortes, formule=None) -> list:
    x = f.variable[0]
    s2 = dict(sortes)
    s2[x] = f.variable[1]
    sig = {k: v for k, v in sigma.items() if k != x}
    par_classe = {}
    for (s, os) in solutions(base, formule if formule is not None else f.restriction, sig, ctx, s2):
        if s.get(x) is not None:
            par_classe.setdefault(s[x], []).extend(os)
    return [(c, minimiser(os)) for c, os in par_classe.items()]


def compte_pos(base: Base, f: Compte, sigma: dict, ctx, sortes: dict) -> list:
    """RS 11, l'appui positif d'une quantification de la requête :
    au_moins(n) : n solutions de la restriction deux à deux établies distinctes, ou un énoncé « au moins m » ou
      « exactement m » (m ≥ n) dont la description entraîne la restriction ;
    exactement(n) : un énoncé « exactement n » de description équivalente ;
    aucun x. R : D⁻(∃x R) ;
    tous x. R → P : un énoncé « tous » dont la restriction est plus large et la portée plus étroite ;
    seul x. R → x ∈ M : un énoncé « seul » dont les seuls sont parmi σ(M) et dont la restriction est plus large."""
    x = f.variable[0]
    R = _atomes_conjonctifs(f.restriction) if f.restriction is not None else None
    Rc = _comme_constantes(R, sigma) if R else None
    out = []
    if f.quant == "aucun":
        return options_neg(base, Existe((f.variable,), f.restriction), sigma, ctx, sortes)
    if f.quant == "au_moins":
        sols = _solutions_quant(base, f, sigma, ctx, sortes)
        if f.n <= 1:
            out.extend(o for (_, os) in sols for o in os)
        else:
            out.extend(_distincts_deux_a_deux(base, sols, f.n))
        if Rc:
            for en in _enonces(base, ctx, ("au_moins", "exactement")):
                if en.q.n is not None and en.q.n >= f.n:
                    y = en.q.variable[0]
                    phi = en.q.restriction + en.q.portee
                    if _entraine(base, Rc, (x,), phi, ctx, fixe={x: Var(y)}):
                        out.append(en.fond)
    elif f.quant == "exactement":
        if Rc:
            for en in _enonces(base, ctx, ("exactement",)):
                if en.q.n == f.n:
                    y = en.q.variable[0]
                    phi = en.q.restriction + en.q.portee
                    if _entraine(base, Rc, (x,), phi, ctx, fixe={x: Var(y)}) and \
                            _entraine(base, phi, (y,), tuple(replace(a, args=tuple(Var(x) if a2 == Var(x) else a2
                                                                                  for a2 in a.args)) for a in Rc),
                                      ctx, fixe={y: Var(x)}):
                        out.append(en.fond)
    elif f.quant == "tous":
        P = _atomes_conjonctifs(f.portee) if f.portee is not None else ()
        Pc = _comme_constantes(P, sigma) if P is not None else None
        if Rc is not None and Pc is not None:
            for en in _enonces(base, ctx, ("tous",)):
                y = en.q.variable[0]
                if _entraine(base, en.q.restriction, (y,), Rc, ctx, fixe={y: Var(x)}) and \
                        _entraine(base, Pc, (x,), en.q.portee, ctx, fixe={x: Var(y)}):
                    out.append(en.fond)
    elif f.quant == "seul":
        ms = [sigma.get(m.nom) for m in f.membres]
        if Rc is not None and all(m is not None for m in ms):
            for en in _enonces(base, ctx, ("seul",)):
                y = en.q.variable[0]
                seuls = [base.classe(e) for e in en.q.membres]
                if all(s in ms for s in seuls) and _entraine(base, en.q.restriction, (y,), Rc, ctx, fixe={y: Var(x)}):
                    out.append(en.fond)
    return minimiser(out)


def compte_neg(base: Base, f: Compte, sigma: dict, ctx, sortes: dict) -> list:
    """RS 11, l'appui négatif d'une quantification de la requête :
    au_moins(n) : D⁻(∃x R), ou un énoncé « exactement m » (m < n) dont la description est entraînée par R ;
    exactement(n) : un énoncé « exactement m » (m ≠ n) de description équivalente, n + 1 solutions distinctes,
      ou D⁻(∃x R) pour n ≥ 1 ;
    aucun x. R : D⁺(∃x R) ;
    tous x. R → P : un contre-exemple (R appuyé, P réfuté) ;
    seul x. R → x ∈ M : un élément qui satisfait R, établi distinct de chaque σ(M)."""
    x = f.variable[0]
    R = _atomes_conjonctifs(f.restriction) if f.restriction is not None else None
    Rc = _comme_constantes(R, sigma) if R else None
    out = []
    if f.quant == "aucun":
        return options_pos(base, Existe((f.variable,), f.restriction), sigma, ctx, sortes)
    if f.quant in ("au_moins", "exactement") and (f.n or 0) >= 1:
        out.extend(options_neg(base, Existe((f.variable,), f.restriction), sigma, ctx, sortes))
    if f.quant == "au_moins" and Rc:
        for en in _enonces(base, ctx, ("exactement",)):
            if en.q.n is not None and en.q.n < f.n:
                y = en.q.variable[0]
                phi = en.q.restriction + en.q.portee
                if _entraine(base, phi, (y,), Rc, ctx, fixe={y: Var(x)}):
                    out.append(en.fond)
    if f.quant == "exactement":
        sols = _solutions_quant(base, f, sigma, ctx, sortes)
        out.extend(_distincts_deux_a_deux(base, sols, f.n + 1) if f.n + 1 <= len(sols) else [])
        if Rc:
            for en in _enonces(base, ctx, ("exactement",)):
                if en.q.n is not None and en.q.n != f.n:
                    y = en.q.variable[0]
                    phi = en.q.restriction + en.q.portee
                    if _entraine(base, Rc, (x,), phi, ctx, fixe={x: Var(y)}) and \
                            _entraine(base, phi, (y,), Rc, ctx, fixe={y: Var(x)}):
                        out.append(en.fond)
    if f.quant == "tous" and f.portee is not None:
        for (c, os) in _solutions_quant(base, f, sigma, ctx, sortes):
            s2 = dict(sigma)
            s2[x] = c
            neg = options_neg(base, f.portee, s2, ctx, sortes)
            out.extend(produit(os, neg, base))
    if f.quant == "seul":
        ms = [sigma.get(m.nom) for m in f.membres]
        if all(m is not None for m in ms):
            for (c, os) in _solutions_quant(base, f, sigma, ctx, sortes):
                if c in ms:
                    continue
                acc = os
                for m in ms:
                    acc = produit(acc, distinction(base, c, m), base)
                out.extend(acc)
    return minimiser(out)


# ==============================================================================================================
# § 3.6 à § 3.8 Le résultat sous une interprétation : lignes, certification, statut local (déf. 2, 5)
# ==============================================================================================================

# § 3.7, L22 : ER_H est le dixième statut local (une même substitution certifiée de chaque signe sous des hypothèses
# différentes). Il compte à la fois comme E_H et comme R_H partout où la spécification ne dit pas autre chose.
STATUTS_LOCAUX = ("E", "E_H", "R", "R_H", "ER_H", "B", "NC+", "NC-", "N", "?")
STATUTS_PLUS = ("E", "E_H", "ER_H")   # I⁺ de la déf. 10 (L22 : ER_H y est, avec E et E_H)
STATUTS_MOINS = ("R", "R_H", "ER_H")  # I⁻ de la déf. 10 (L22 : ER_H y est, avec R et R_H)


@dataclass(frozen=True)
class RefutationLocale:
    """§ 3.13, D1 : une réfutation locale, c'est-à-dire d'une substitution σ qui lie une variable de la condition
    nécessaire à un référent. Elle dit « cette définition est fausse pour ces référents » ; en monde ouvert, réfuter
    tous les référents connus ne suffit pas. Elle garde sa σ, ses fondements (énonciateurs, assertions, entrées de K) et
    ses hypothèses. Elle ne fait ni R, ni R_H, ni le côté négatif d'ER_H."""
    sigma: tuple
    fondements: Fond
    hypotheses: frozenset


@dataclass(frozen=True)
class Ligne:
    """Une substitution examinée et ce qu'en dit le modèle (déf. 5) : la valeur de Belnap (D⁺, D⁻) sans
    hypothèse, les ensembles minimaux d'hypothèses sous lesquels elle est certifiée de chaque signe (C⁺, C⁻ ; une
    liste vide : pas certifiée ; [∅] : certifiée sans hypothèse), les énonciateurs de chaque signe, la sorte d'une
    contradiction, et si c'est une solution (σ lie exactement une sélection)."""
    sigma: tuple  # ((variable, classe ou contexte), …) trié
    d_plus: bool
    d_moins: bool
    c_plus: tuple
    c_moins: tuple
    enonc_plus: frozenset
    enonc_moins: frozenset
    contradiction: Optional[str]
    solution: bool
    preuves_plus: tuple = ()
    preuves_moins: tuple = ()
    # § 3.13, D1 : parmi les certifications négatives (c_moins), celles d'une réfutation globale (cas (a) : σ|var(F_n)
    # vide) ; les autres, les réfutations locales, sont gardées avec leur σ, leurs fondements et leurs hypothèses.
    c_moins_globale: tuple = ()
    refutations_locales: tuple = ()
    # § 3.13, D2 : « D⁺ dit qu'une dérivation existe ; C⁺ dit qu'elle est certifiée » : une dérivation existe, même sous
    # hypothèses ou d'une source citée ; la sortie dit les deux, séparément.
    derivable_plus: bool = False
    derivable_moins: bool = False

    @property
    def valeur(self) -> str:
        return {(False, False): "N", (True, False): "V", (False, True): "F", (True, True): "B"}[
            (self.d_plus, self.d_moins)]

    def sigma_dict(self) -> dict:
        return dict(self.sigma)


def _sigma_cle(sigma: dict) -> tuple:
    return tuple(sorted(sigma.items(), key=lambda kv: kv[0]))


def premisses_niees(base: Base, o: Fond) -> bool:
    """Une prémisse d'un appui est niée (déf. 2 ; NOYAU § 4.3) : une assertion employée, reprise telle qu'elle est
    dite, a un appui négatif (sous les hypothèses de l'appui)."""
    for b in o.bases:
        a = base.assertions.get(b)
        if a is None or not isinstance(a.contenu, Atome) or a.contenu.pred in ("meme", "distinct", "meme_individu"):
            continue
        at = a.contenu
        ctx = a.qualification.contexte
        for n in refutations_selection(base, (at,), {}, ctx):
            if n.hyps <= o.hyps:
                return True
    return False


def _hyps_signe(Dl: Definition, signe: str) -> Fond:
    """Une condition dont le statut n'est pas établi ne fonde qu'une hypothèse (§ 1.9 ; FS § 4 : une classification
    par une définition d'un autre statut est une abduction)."""
    if signe == "+" and Dl.statut_suffisance != "etablie":
        return Fond(hyps=frozenset({Hypothese("abduction", f"suffisance de {Dl.id}")}))
    if signe == "-" and Dl.statut_necessite != "etablie":
        return Fond(hyps=frozenset({Hypothese("abduction", f"nécessité de {Dl.id}")}))
    return VIDE


def _retenir(base: Base, fonds: list, lieu: str) -> list:
    """§ 3.13, D2 : ne garde que les fondements dont l'ensemble d'hypothèses est compatible (critères (i) à (iii), le
    critère (ii) sur la base) ; les autres sont écartés et consignés."""
    inc = None
    out = []
    for o in fonds:
        if o.hyps:
            if inc is None:
                inc = base.incompatibles()
            if not reunion_compatible(o.hyps, inc, lieu):
                continue
        out.append(o)
    return out


def appuis_negatifs_globaux(base: Base, Dl: Definition, ctx, sortes: dict) -> list:
    """§ 3.13, D1 (a) : les appuis négatifs de la condition nécessaire sous σ vide (une proposition négative qui couvre le
    domaine de la requête : « aucun ange »). Ils valent pour toute substitution (lemme 1, monotonie)."""
    hn = _hyps_signe(Dl, "-")
    return _retenir(base, [o | hn for o in options_neg(base, Dl.necessaire, {}, ctx, sortes)], "réfutation globale")


def ligne(base: Base, Dl: Definition, sigma: dict, ctx, sortes: dict, solution: bool, neg_globaux=None) -> Ligne:
    """Les valeurs et les certifications d'une substitution (déf. 1, déf. 2, révisées au § 3.6) :
    val = (D⁺(suffisante, σ), D⁻(nécessaire, σ)) ;
    C⁺ sous H : une solution dont un arbre positif n'a que des appuis de l'auteur, de prémisses non niées, sous H,
      et aucun appui négatif de la définition sous σ et H ;
    C⁻ sous H : un arbre négatif dont les fondements sont de l'auteur (ou du texte, ou de K), sous H, et aucun
      appui positif de la définition sous σ et H.
    § 3.13, D1 : parmi les C⁻, ceux d'une réfutation globale (σ|var(F_n) vide, cas (a)) font les statuts R, R_H et le côté
    négatif d'ER_H ; les autres, locaux, sont gardés dans `refutations_locales`. `neg_globaux` : les appuis négatifs
    sous σ vide, calculés une fois par branche (`appuis_negatifs_globaux`)."""
    vn = libres(Dl.necessaire)
    hp, hn = _hyps_signe(Dl, "+"), _hyps_signe(Dl, "-")
    sn = {k: v for k, v in sigma.items() if k in vn}
    pos = _retenir(base, [o | hp for o in options_pos(base, Dl.suffisante, sigma, ctx, sortes)], "appui positif")
    neg = _retenir(base, [o | hn for o in options_neg(base, Dl.necessaire, sn, ctx, sortes)], "appui négatif")
    d_plus = any(not o.hyps for o in pos)
    d_moins = any(not o.hyps for o in neg)
    c_plus = []
    if solution:
        for o in pos:
            if de_l_auteur(o) and not premisses_niees(base, o) and not any(n.hyps <= o.hyps for n in neg):
                c_plus.append(o)
    c_moins = []
    for o in neg:
        if de_l_auteur(o) and not any(p.hyps <= o.hyps for p in pos):
            c_moins.append(o)
    if sn:  # une substitution qui lie une variable de F_n : seule une réfutation sous σ vide est globale
        if neg_globaux is None:
            neg_globaux = appuis_negatifs_globaux(base, Dl, ctx, sortes)
        c_moins_globale = [o for o in neg_globaux if de_l_auteur(o) and not any(p.hyps <= o.hyps for p in pos)]
        locales = [o for o in c_moins if not any(g.hyps <= o.hyps for g in c_moins_globale)]
    else:
        c_moins_globale, locales = c_moins, []

    def mini_h(os):
        hs = list(dict.fromkeys(o.hyps for o in os))
        return tuple(h for h in hs if not any(g < h for g in hs))
    ep = frozenset().union(*[o.enonciateurs for o in pos if not o.hyps]) if d_plus else frozenset()
    en = frozenset().union(*[o.enonciateurs for o in neg if not o.hyps]) if d_moins else frozenset()
    contradiction = None
    if d_plus and d_moins:
        interne = False
        for e in ep | en:
            if any(not o.hyps and o.enonciateurs <= {e} for o in pos) and \
                    any(not o.hyps and o.enonciateurs <= {e} for o in neg):
                interne = True
        contradiction = "interne" if interne else "documentaire"
    cle_sigma = _sigma_cle(sigma)
    refs_locales = tuple(RefutationLocale(cle_sigma, replace(o, hyps=frozenset()), o.hyps) for o in locales)
    return Ligne(cle_sigma, d_plus, d_moins, mini_h(c_plus), mini_h(c_moins), ep, en, contradiction,
                 solution, tuple(c_plus[:3]), tuple(c_moins[:3]), mini_h(c_moins_globale), refs_locales,
                 bool(pos), bool(neg))


@dataclass(frozen=True)
class ResultatBranche:
    """Le résultat dans une branche des alternatives de l'auteur (déf. 5)."""
    statut: str
    lignes: tuple
    hyps_plus: tuple = ()   # ensembles minimaux d'hypothèses (E_H ; ER_H : la famille de CP, § 3.7 L22)
    hyps_moins: tuple = ()  # (R_H ; ER_H : la famille des C⁻, § 3.7 L22)
    complet: bool = True
    # § 3.13, D1 : les réfutations locales de la branche, avec leur σ, leurs fondements et leurs hypothèses
    refutations_locales: tuple = ()
    # § 3.13, D2 : les ensembles d'hypothèses incompatibles de la base de la branche (critère (ii)), et les réunions
    # écartées pendant son évaluation
    incompatibles: tuple = ()
    ecarts: tuple = ()
    # § 3.13, D1 (b) : les réfutations globales par fermeture déclarée du domaine trouvées dans la branche
    fermetures: tuple = ()
    # § 3.13, D2 (ii) : (description résolue, K, branche w) pour refaire la base de la branche augmentée des hypothèses
    # d'une autre branche (`incompatibilite_sur_base_augmentee`)
    origine: Optional[tuple] = field(default=None, compare=False)


def statut_local(lignes, incompatibles=(), fermees=()) -> tuple:
    """Le statut local (déf. 5, NOYAU § 4.4 étendu ; § 3.7) : une solution certifiée sans hypothèse (E), sous des
    hypothèses non lexicales (E_H), une substitution contradictoire (B), une vraie non certifiable (NC+), une
    réfutation globale certifiée sans hypothèse (R), sous hypothèses (R_H), une fausse non certifiable (NC−), rien (N).
    Rend (statut, hypothèses minimales du signe). Pour ER_H (§ 3.7, L22) le second terme est le couple de deux
    familles (hyps_plus, hyps_moins).

    § 3.13, D1 : R, R_H et le côté négatif d'ER_H ne s'obtiennent que par une réfutation globale certifiée (les
    `c_moins_globale` des lignes : cas (a), σ vide ; `fermees` : les ensembles d'hypothèses des certifications du cas (b),
    la fermeture déclarée du domaine). Une classe qui n'a que des réfutations locales prend le statut que lui donnent
    ses autres lignes ; ses réfutations locales sont gardées (`Ligne.refutations_locales`).
    § 3.13, D2 : les réunions de la famille négative d'ER_H sont écartées si elles sont incompatibles
    (`incompatibles` : le critère (ii), `Base.incompatibles`) ; si toutes le sont, ce côté ne vaut pas."""
    def mini(hs):
        hs = list(dict.fromkeys(hs))
        return tuple(sorted((h for h in hs if not any(g < h for g in hs)), key=lambda h: (len(h), sorted(map(str, h)))))
    # § 3.13, D2 : tout ensemble d'hypothèses retenu est compatible, un ensemble unique de C⁺ ou de C⁻ comme une réunion
    inc = []

    def compatible_seul(h):
        if not h:
            return True
        if not inc:
            inc.append(incompatibles() if callable(incompatibles) else incompatibles)
        return reunion_compatible(h, inc[0], "ensemble retenu par le statut local")
    lignes = [replace(l, c_plus=tuple(h for h in l.c_plus if compatible_seul(h)),
                      c_moins_globale=tuple(h for h in l.c_moins_globale if compatible_seul(h))) for l in lignes]
    fermees = [h for h in fermees if compatible_seul(h)]
    cp = [h for l in lignes for h in l.c_plus]
    if any(not h for h in cp):
        return "E", ()
    # § 3.7, L22. Une ligne doublement conditionnelle est certifiée positive (C⁺ ≠ ∅, sans ∅ puisque ∅ ∉ CP) et
    # C⁻ ≠ ∅. Si une ligne certifiée positive a un C⁻ vide, la solution n'est contestée par rien : E_H, sans changement.
    # § 3.13, D1 : ce C⁻ est celui d'une réfutation globale ; une réfutation locale ne conteste pas la solution.
    if any(l.c_plus and not (l.c_moins_globale or fermees) for l in lignes):
        return "E_H", mini(cp)
    if cp:
        # toute ligne certifiée positive est doublement conditionnelle : ER_H, deux familles d'ensembles minimaux
        # hyps_moins : les réunions minimales d'un ensemble de C⁻ par ligne certifiée positive (le produit du
        # consensus, § 3.8) ; les C⁻ des lignes sans D⁺ n'y entrent pas (ils restent dans les réfutations citées, L6)
        hm = _unions([tuple(l.c_moins_globale) + tuple(fermees) for l in lignes if l.c_plus], incompatibles,
                     "famille négative d'ER_H")
        if hm:
            return "ER_H", (mini(cp), tuple(sorted(hm, key=lambda h: (len(h), sorted(map(str, h))))))
        return "E_H", mini(cp)  # § 3.13, D2 : toutes les réunions du côté négatif sont écartées, ce côté ne vaut pas
    if any(l.d_plus and l.d_moins for l in lignes):
        return "B", ()
    if any(l.d_plus for l in lignes):
        return "NC+", ()
    cm = [h for l in lignes if not l.d_plus for h in l.c_moins_globale] + list(fermees)
    if any(not h for h in cm):
        return "R", ()
    if cm:
        return "R_H", mini(cm)
    # une fausse non certifiable : fausse (D⁻) sans aucune certification négative. Une réfutation locale certifiée
    # (§ 3.13, D1) n'est pas « non certifiable » : elle ne fait pas de NC-, elle est gardée à part.
    if any(l.d_moins and not l.c_moins for l in lignes):
        return "NC-", ()
    return "N", ()


def retenues(lignes) -> tuple:
    """Les lignes que garde le résultat (NOYAU § 4.4) : les solutions certifiées, les substitutions minimales
    contradictoires, fausses et vraies non certifiables."""
    def minimales(ls):
        out = []
        for l in ls:
            s = set(l.sigma)
            if not any(set(m.sigma) < s for m in ls):
                out.append(l)
        return out
    certifiees = [l for l in lignes if l.c_plus]
    # y compris sous hypothèses (R_H) et les réfutations locales (§ 3.13, D1 : gardées, sans faire le statut)
    refutees = minimales([l for l in lignes if l.c_moins and not l.d_plus])
    b = minimales([l for l in lignes if l.d_plus and l.d_moins])
    f = minimales([l for l in lignes if l.d_moins and not l.d_plus])
    v = minimales([l for l in lignes if l.d_plus and not l.d_moins and not l.c_plus])
    out = list(dict.fromkeys(certifiees + refutees + b + f + v))
    return tuple(sorted(out, key=lambda l: (str(l.sigma), l.valeur)))


def refutations_locales_de(lignes) -> tuple:
    """§ 3.13, D1 : les réfutations locales de toutes les lignes sans appui positif, celles dont la σ est minimale
    (une réfutation sous une σ plus petite et des hypothèses incluses vaut pour la plus grande)."""
    items = [r for l in lignes if not l.d_plus for r in l.refutations_locales]
    out = [r for r in items if not any(m is not r and set(m.sigma) < set(r.sigma) and
                                       all(dict(r.sigma).get(k) == v for k, v in m.sigma) and
                                       m.hypotheses <= r.hypotheses for m in items)]
    out = list(dict.fromkeys(out))
    return tuple(sorted(out, key=lambda r: (str(r.sigma), sorted(map(str, r.hypotheses)))))


@dataclass(frozen=True)
class Fermeture:
    """§ 3.13, D1 (b) : une réfutation globale par fermeture déclarée du domaine : les hypothèses réunies (règle D2) des
    réfutations certifiées de chaque élément du domaine clos, les σ de ces éléments, la quantification qui ferme
    (son genre et les assertions qui la disent)."""
    hypotheses: frozenset
    sigmas: tuple
    quantification: str
    assertions: tuple


def _renommer(a: Atome, y: str, X: str) -> Atome:
    return replace(a, args=tuple(Var(X) if t == Var(y) else t for t in a.args))


def _ctx_atome(b: Atome, ctx):
    """Le contexte où un atome de F_n est évalué : le sien s'il le nomme, celui d'évaluation sinon (None : aucun)."""
    if b.pred in PREDS_SANS_CONTEXTE:
        return None
    return ctx if b.contexte is None else b.contexte


def _atome_entraine(base: Base, alpha: Atome, atomes: tuple, ctx_q=None, ctx=None) -> Optional[frozenset]:
    """§ 3.13, D1 (b), « elle couvre la variable » : ce que F_n exige de X entraîne l'atome `alpha` : pour un type ou une
    propriété, la conjonction des types de F_n sur les mêmes arguments est ⊑ celui de alpha (T(X) ⊑ R) ; pour un autre
    atome, F_n le contient tel quel. Seuls comptent les atomes de F_n évalués dans le contexte `ctx_q` de la quantification
    (`_ctx_atome`). Rend les hypothèses de K que l'entraînement demande, ou None. Dans le doute (une règle de K qui
    donnerait l'atome, par exemple), None : rien n'est fermé."""
    atomes = tuple(b for b in atomes if _ctx_atome(b, ctx) == (None if b.pred in PREDS_SANS_CONTEXTE else ctx_q))
    if alpha.pred in PREDS_TYPES:
        ts = [b.type for b in atomes if b.pred == alpha.pred and b.args == alpha.args and b.type is not None]
        if not ts or alpha.type is None:
            return None
        r = base.ordre.sous(ts[0] if len(ts) == 1 else Conjonction(tuple(ts)), alpha.type)
        return None if r is None else _hyps_k(r)
    for b in atomes:
        if (b.pred, b.args, b.valeur, b.type, b.contexte) == (alpha.pred, alpha.args, alpha.valeur, alpha.type,
                                                              alpha.contexte):
            return frozenset()
    return None


def _distinction_etendue(base: Base, ctx, c1, c2) -> list:
    """Les fondements d'une distinction entre deux classes : `distinction` (dite ou documentaire), ou des types
    incompatibles attestés (une incompatibilité de forme `type` dont chaque classe a un type sous un des deux côtés)."""
    out = list(distinction(base, c1, c2))
    for inc in base.K.entrees:
        if not (isinstance(inc, Incompatibilite) and inc.statut == "attestee" and inc.forme == "type"):
            continue
        for f1 in base.faits.get("type", []):
            if f1.ctx != ctx or base.classe(f1.atome.args[0]) != c1:
                continue
            for f2 in base.faits.get("type", []):
                if f2.ctx != ctx or base.classe(f2.atome.args[0]) != c2:
                    continue
                for (x, y) in ((inc.a, inc.b), (inc.b, inc.a)):
                    r1, r2 = base.ordre.sous(f1.atome.type, Concept(x)), base.ordre.sous(f2.atome.type, Concept(y))
                    if r1 is not None and r2 is not None:
                        out.append(f1.fond | f2.fond | Fond(k=frozenset({inc.id}), hyps=_hyps_k(r1) | _hyps_k(r2)))
    return minimiser(out)


def _domaine_clos(base: Base, en: Enonce, ctx, y: str, X: str, alphas: tuple) -> Optional[tuple]:
    """§ 3.13, D1 (b), « le domaine est connu » : (classes, fondements des identifications) de l'ensemble que `en` clôt
    (les éléments qui satisfont R et S : `alphas`), ou None si la description ne les identifie pas tous. `seul` : ses
    seuls ; `aucun autre` : les référents écartés par `distinct` ; `tous` ne ferme jamais rien (le langage ne donne pas de
    sens à l'énumération de ses membres : RS 10 ne nie R ∧ S hors d'eux que pour `seul` et `tous_sauf`) ;
    `exactement n` : n classes établies distinctes, dites ou de types incompatibles attestés."""
    q = en.q
    if q.quant in ("seul", "aucun"):  # `tous` ne ferme jamais rien (§ 3.13, D1 (b), seconde revue)
        if q.quant == "aucun":  # « aucun autre » : aucun y. R(y) ∧ S(y) ∧ distinct(y, e), e dans le domaine
            noms = [t for a in q.restriction if a.pred == "distinct" for t in a.args if t != Var(y)]
            if not noms or any(not isinstance(t, str) for t in noms):
                return None
        else:
            noms = list(q.membres)
        classes = [base.classe(m) for m in noms]
        if not classes or any(c is None for c in classes):
            return None
        return tuple(dict.fromkeys(classes)), [VIDE]
    if q.quant != "exactement":
        return None
    classes, fonds = [], [VIDE]
    for c in base._domaine(q, en.ctx):
        os = [o for (_, os_) in solutions_selection(base, tuple(alphas), {y: c}, en.ctx, {y: q.variable[1]})
              for o in os_]
        if os:
            classes.append(c)
            fonds = produit(fonds, minimiser(os), base)
    if len(classes) != q.n or not fonds:
        return None
    for a, b in itertools.combinations(classes, 2):
        d = _distinction_etendue(base, en.ctx, a, b)
        if not d:
            return None
        fonds = produit(fonds, d, base)
    return tuple(classes), fonds


def fermetures_declarees(base: Base, Dl: Definition, ctx, sortes: dict, lignes, neg_globaux=None) -> list:
    """§ 3.13, D1 (b), la reconnaissance de la fermeture déclarée (précision corrigée après la revue de sûreté). Le
    principe : une fermeture n'est reconnue que si tout candidat possible pour X appartient au domaine clos. Une
    quantification énoncée de l'auteur Q(R, S) ferme le domaine d'une variable X de la condition nécessaire si :
    - elle clôt : Q est `seul`, `exactement n` ou `aucun autre`, et clôt l'ensemble des éléments qui satisfont R ET S ;
      `au_moins n` ne clôt rien, et `tous` ne ferme jamais rien, même s'il énumère ses membres ;
    - elle couvre la variable : T(X) ⊑ R (et non l'inverse), et chaque atome de R et de S est un atome de F_n ou en
      découle (`_atome_entraine`) ;
    - elle couvre le contexte : elle est dite dans le contexte de chacun des atomes de F_n qui portent sur X ;
    - elle couvre la situation : si F_n confine X à une situation (un atome dans(X, s)), la quantification porte sur celle-
      là ; sinon elle doit couvrir toutes les situations de la description ; le contexte est le même ;
    - le domaine est connu (`_domaine_clos`).
    La réfutation est alors globale si chaque élément (chaque combinaison, si F_n a plusieurs variables, chacune fermée) est
    réfuté par une réfutation certifiée ; leurs hypothèses se réunissent sous D2 (`_unions`), celles de la quantification,
    de l'entraînement et de l'identification du domaine s'y ajoutent. Dans le doute, rien n'est fermé : F_n non
    conjonctive, variable non fermée (une situation, par exemple), règle de K nécessaire à l'entraînement.
    Limite : le témoin `uniforme_moins` de Syn est faux pour une classe R obtenue par fermeture (b), parce que les σ des
    éléments du domaine clos diffèrent (déf. 7) ; il ne l'est pas pour (a)."""
    if not base.enonces:
        return []
    vn = sorted(libres(Dl.necessaire))
    atomes = _atomes_conjonctifs(Dl.necessaire)
    if not vn or atomes is None:
        return []
    situations = {r.id for r in base.referents.values() if r.sorte == "situation"}
    par_variable = []
    for X in vn:
        if sortes.get(X) not in ("individu", "collection", "entite"):
            return []
        confinement = {b.args[1] for b in atomes if b.pred == "dans" and b.args and b.args[0] == Var(X)
                       and isinstance(b.args[1], str)}
        options = []
        for en in base.enonces:
            q = en.q
            if q.quant not in ("seul", "exactement", "aucun"):
                continue
            y = q.variable[0]
            alphas = tuple(_renommer(a, y, X) for a in tuple(q.restriction) + tuple(q.portee) if a.pred != "distinct")
            if not alphas or any(isinstance(t, Var) and t != Var(X) for a in alphas for t in a.args):
                continue
            hyps_ent, ok = frozenset(), True
            for a in alphas:  # elle couvre la variable : F_n entraîne R et S
                h = _atome_entraine(base, a, atomes, en.ctx, ctx)
                if h is None:
                    ok = False
                    break
                hyps_ent |= h
            if not ok:
                continue
            if any(_ctx_atome(b, ctx) not in (None, en.ctx) for b in atomes if Var(X) in b.args):
                continue  # elle couvre le contexte de chacun des atomes de F_n sur X
            if confinement:  # elle couvre la situation
                if q.situation is None or {q.situation} != confinement:
                    continue
            elif q.situation is not None and not all(
                    r.situation == q.situation for r in base.referents.values() if r.sorte in ("individu", "collection")):
                continue
            d = _domaine_clos(base, en, ctx, y, X, tuple(_renommer(a, X, y) for a in alphas))
            if d is None or not de_l_auteur(en.fond):
                continue
            classes, fonds = d
            classes = [c for c in classes if compatible(sortes.get(X), base.sorte_classe(c))]
            if classes:
                options.append((en, classes, [frozenset(en.fond.hyps | hyps_ent | f.hyps) for f in fonds]))
        if not options:
            return []
        par_variable.append(options)
    if neg_globaux is None:
        neg_globaux = appuis_negatifs_globaux(base, Dl, ctx, sortes)
    out = []
    for choix in itertools.islice(itertools.product(*par_variable), 50):
        domaines = [c for (_, c, _) in choix]
        familles = [tuple(hs) for (_, _, hs) in choix]
        combos = list(itertools.islice(itertools.product(*domaines), 500))
        refutes, sigmas = [], []
        for valeurs in combos:
            sigma = dict(zip(vn, valeurs))
            l = ligne(base, Dl, sigma, ctx, sortes, solution=False, neg_globaux=neg_globaux)
            if not l.c_moins:
                refutes = None
                break
            refutes.append(tuple(l.c_moins))
            sigmas.append(l.sigma)
        if not refutes:
            continue
        hs = _unions(refutes + familles, base.incompatibles, "fermeture déclarée")
        if hs:
            noms = "+".join(sorted({en.q.quant for (en, _, _) in choix}))
            ids = tuple(sorted({b for (en, _, _) in choix for b in en.fond.bases}))
            out.extend(Fermeture(h, tuple(sigmas), noms, ids) for h in hs)
    return out


def evaluer_branche(base: Base, Dl: Definition, ctx, budget: Budget) -> ResultatBranche:
    """Le résultat sous (i, w), dans le contexte ctx (déf. 5). La recherche : les arbres positifs de la condition
    suffisante, les réfutations minimales de la condition nécessaire, et leurs réunions ; chacune est ensuite
    évaluée par définition (ligne). C'est complet : D⁺ et D⁻ ne font que croître quand σ lie plus de variables.
    Le budget (étude § 3.7 (f)) : interrompu, le résultat est E si une solution certifiée sans hypothèse a été
    trouvée, R si aucune substitution n'a d'appui positif et qu'une réfutation globale certifiée (§ 3.13, D1) a été
    trouvée, ? sinon. Les écarts de réunions d'hypothèses (§ 3.13, D2) sont consignés dans le résultat."""
    with journaliser() as ecarts:
        for e in base.ecarts_construction:  # D2 : les écarts de la construction de la base
            consigner(e)
        r = _evaluer_branche(base, Dl, ctx, budget)
    return replace(r, ecarts=tuple(ecarts), origine=(base.D, base.K, base.w))


def _evaluer_branche(base: Base, Dl: Definition, ctx, budget: Budget) -> ResultatBranche:
    sortes = dict(Dl.variables)
    sortes.update(sortes_de(Dl.suffisante))
    sortes.update(sortes_de(Dl.necessaire))
    lignes = []
    vus = set()
    phase_positive_complete = False
    neg_globaux = None
    try:
        neg_globaux = appuis_negatifs_globaux(base, Dl, ctx, sortes)
        positives = []
        for (s, _) in solutions(base, Dl.suffisante, {}, ctx, sortes):
            s = {k: v for k, v in s.items() if k in libres(Dl.suffisante)}
            cle = _sigma_cle(s)
            if cle in vus:
                continue
            vus.add(cle)
            budget.depenser()
            l = ligne(base, Dl, s, ctx, sortes, solution=True, neg_globaux=neg_globaux)
            lignes.append(l)
            positives.append(s)
        phase_positive_complete = True
        negatives = liaisons_refutantes(base, Dl.necessaire, {}, ctx, sortes)
        candidats = list(negatives)
        for p in positives:
            for n in negatives:
                if _compatibles(p, n):
                    d = dict(p)
                    d.update(n)
                    candidats.append(d)
        for s in candidats:
            cle = _sigma_cle(s)
            if cle in vus:
                continue
            vus.add(cle)
            budget.depenser()
            lignes.append(ligne(base, Dl, s, ctx, sortes, solution=False, neg_globaux=neg_globaux))
    except BudgetEpuise:
        ferm = fermetures_declarees(base, Dl, ctx, sortes, lignes, neg_globaux)
        st, hs = statut_local(lignes, (), [f.hypotheses for f in ferm])
        loc = refutations_locales_de(lignes)
        if st == "E":
            return ResultatBranche("E", retenues(lignes), (), (), complet=False, refutations_locales=loc)
        if phase_positive_complete and not any(l.d_plus for l in lignes) and st == "R":
            return ResultatBranche("R", retenues(lignes), (), (), complet=False, refutations_locales=loc,
                                   fermetures=tuple(ferm))
        return ResultatBranche("?", retenues(lignes), (), (), complet=False, refutations_locales=loc)
    ferm = fermetures_declarees(base, Dl, ctx, sortes, lignes, neg_globaux)
    st, hs = statut_local(lignes, base.incompatibles, [f.hypotheses for f in ferm])
    loc = refutations_locales_de(lignes)
    # § 3.13, D2 (ii) : les ensembles incompatibles de la base, pour les réunions du consensus des branches (ils ne se
    # calculent que pour un statut qui porte des hypothèses)
    inc = base.incompatibles() if st in ("E_H", "R_H", "ER_H") else ()
    if st == "ER_H":  # § 3.7, L22 : le résultat garde les deux familles
        return ResultatBranche(st, retenues(lignes), hs[0], hs[1], True, loc, inc, fermetures=tuple(ferm))
    return ResultatBranche(st, retenues(lignes), hs if st == "E_H" else (), hs if st == "R_H" else (), True, loc, inc,
                           fermetures=tuple(ferm))


@dataclass(frozen=True)
class ResultatLocal:
    """R(i) dans un contexte (déf. 5) : le statut local, les hypothèses minimales non lexicales de son signe (avec
    leur nature), le résultat de chaque branche des alternatives de l'auteur, la complétude."""
    statut: str
    hypotheses: tuple
    branches: tuple
    complet: bool
    # § 3.7, L22 : les deux familles d'un ER_H (vides pour les autres statuts) ; `hypotheses` en est alors la réunion
    hyps_plus: tuple = ()
    hyps_moins: tuple = ()
    # § 3.13, D2 : les réunions d'hypothèses écartées au consensus des branches
    ecarts_consensus: tuple = ()

    @property
    def refutations_locales(self) -> tuple:
        """§ 3.13, D1 : les réfutations locales de chaque branche, [(indice de branche, RefutationLocale)]."""
        return tuple((k, r) for k, b in enumerate(self.branches) for r in b.refutations_locales)

    @property
    def ecarts(self) -> tuple:
        """§ 3.13, D2 : les réunions d'hypothèses écartées (dans les branches, puis au consensus)."""
        return tuple(dict.fromkeys(tuple(e for b in self.branches for e in b.ecarts) + tuple(self.ecarts_consensus)))

    def cle(self) -> tuple:
        """Ce qui fait la classe (déf. 6, lue au § 3.9) : le statut, les hypothèses, et les lignes gardées, les
        substitutions écrites sur leurs classes de mentions."""
        def resume(l: Ligne):
            sig = tuple((k, tuple(sorted(v)) if isinstance(v, frozenset) else v) for k, v in l.sigma)
            return (sig, l.valeur, tuple(sorted(tuple(sorted(map(str, h))) for h in l.c_plus)),
                    tuple(sorted(tuple(sorted(map(str, h))) for h in l.c_moins)),
                    tuple(sorted(tuple(sorted(map(str, h))) for h in l.c_moins_globale)))
        familles = ((tuple(tuple(sorted(map(str, h))) for h in self.hyps_plus),
                     tuple(tuple(sorted(map(str, h))) for h in self.hyps_moins)) if self.statut == "ER_H" else ())
        return (self.statut, tuple(tuple(sorted(map(str, h))) for h in self.hypotheses),
                tuple(tuple(sorted(resume(l) for l in b.lignes)) for b in self.branches), self.complet) + familles


def _unions(listes, incompatibles=(), lieu: str = "", test_ii=None):
    """Les réunions d'un ensemble par liste (les hypothèses réunies d'une branche à l'autre, § 3.8), minimales.
    § 3.13, D2 : une réunion n'est admise que si elle est compatible (critères (i) à (iii), `raison_incompatibilite`) ;
    une réunion incompatible est écartée, et l'écart est consigné. Si toutes sont écartées, le résultat est vide : le
    côté ne vaut pas. `incompatibles` : les ensembles du critère (ii), ou une fonction qui les rend (calcul différé).
    Tout ensemble retenu est vérifié (§ 3.13, choix confirmés), qu'il soit seul ou qu'il résulte d'une réunion, même
    si l'un des ensembles réunis contient l'autre. La base augmentée (`test_ii`) ne sert qu'aux vraies réunions."""
    inc = None
    acc = [frozenset()]
    for l in listes:
        suite = []
        for a in acc:
            for h in l:
                u = a | h
                if u in suite:
                    continue
                if u:  # D2 : tout ensemble retenu est vérifié, seul ou réuni, même emboîté dans l'autre
                    if inc is None:
                        inc = incompatibles() if callable(incompatibles) else incompatibles
                    if not reunion_compatible(u, inc, lieu, test_ii if a and h else None):
                        continue
                suite.append(u)
        acc = suite
    return tuple(h for h in acc if not any(g < h for g in acc))


def incompatibilite_sur_base_augmentee(rs: list):
    """§ 3.13, D2 (ii), pour une réunion d'hypothèses de plusieurs branches : le test se fait sur la base de chaque
    branche augmentée de TOUTES les assertions supposées de la réunion (celles des autres branches comprises). Rend une
    fonction H ↦ (un ensemble incompatible contenu dans H, ou None). Une approximation par branche (les ensembles
    `incompatibles` de chaque base) ne voit pas qu'une hypothèse de la branche 1 et une de la branche 2 se contredisent."""
    origines = [r.origine for r in rs if r.origine is not None]
    memo = {}

    def test(H):
        if H in memo:
            return memo[H]
        res = None
        supposees = tuple(sorted((h for h in H if h.suppose is not None), key=str))
        if supposees:
            for (D, K, w) in origines:
                for g in Base(D, K, w, supposees=supposees).incompatibles():
                    if g <= H:
                        res = g
                        break
                if res is not None:
                    break
        memo[H] = res
        return res
    return test


def combiner_branches(rs: list) -> tuple:
    """Une alternative de l'auteur se traite par cas (§ 3.8, extension signalée au § 3.12) : sous i, la valeur est
    le consensus des branches (ce qui vaut dans toutes : D⁺ si chaque branche a D⁺, D⁻ si chacune a D⁻), certifiée
    d'un signe si chaque branche l'est. Une branche n'est jamais une hypothèse à choisir. Rend (statut, hyps) ;
    pour ER_H, hyps est le couple (hyps_plus, hyps_moins) (§ 3.7, L22).
    § 3.13, D2 : les hypothèses réunies d'une branche à l'autre doivent être compatibles (`_unions`) ; une réunion
    incompatible est écartée et l'écart consigné (`journaliser`). Si toutes les réunions d'un côté sont écartées, ce côté
    ne vaut pas : un E_H (resp. R_H) dont toutes les réunions sont écartées est NC+ (resp. NC-), une branche ER_H dont un
    côté n'a plus de réunion perd ce côté."""
    if len(rs) == 1:
        r = rs[0]
        if r.statut == "ER_H":
            return "ER_H", (r.hyps_plus, r.hyps_moins)
        return r.statut, (r.hyps_plus or r.hyps_moins)
    if any(r.statut == "?" for r in rs):
        return "?", ()
    # § 3.13, D2 : les réunions d'hypothèses d'une branche à l'autre ne sont admises que si elles sont compatibles ; le
    # critère (ii) lit les ensembles incompatibles des bases des branches. Si toutes les réunions d'un côté sont
    # écartées, ce côté ne vaut pas (la valeur reste celle de chaque branche : le signe n'est plus certifié).
    inc = tuple(dict.fromkeys(g for r in rs for g in r.incompatibles))

    test_ii = incompatibilite_sur_base_augmentee(rs)

    def reunir(familles):
        return _unions(familles, inc, "consensus des branches", test_ii)
    # § 3.7, L22, signe par signe : le côté positif vaut si toutes les branches sont dans {E, E_H, ER_H}, le côté
    # négatif si elles sont toutes dans {R, R_H, ER_H} ; ses ensembles sont les réunions minimales d'un ensemble du
    # signe par branche (∅ pour E, R). Les deux côtés valent seulement si toutes les branches sont ER_H : ER_H. Un
    # seul côté : les règles existantes (E_H, R_H), l'ER_H y apportant sa famille du signe. Aucun : ER_H compte comme B.
    if any(r.statut == "ER_H" for r in rs):
        plus_vaut = all(r.statut in STATUTS_PLUS for r in rs)
        moins_vaut = all(r.statut in STATUTS_MOINS for r in rs)
        hp = reunir([r.hyps_plus or (frozenset(),) for r in rs]) if plus_vaut else ()
        hm = reunir([r.hyps_moins or (frozenset(),) for r in rs]) if moins_vaut else ()
        plus_vaut, moins_vaut = bool(hp), bool(hm)
        if plus_vaut and moins_vaut:
            return "ER_H", (hp, hm)
        if plus_vaut:
            return "E_H", hp
        if moins_vaut:
            return "R_H", hm
    sts = ["B" if r.statut == "ER_H" else r.statut for r in rs]
    dp = all(t in ("E", "E_H", "NC+", "B") for t in sts)
    dm = all(t in ("R", "R_H", "NC-", "B") for t in sts)
    if dp and not dm:
        if all(r.statut == "E" for r in rs):
            return "E", ()
        if all(r.statut in ("E", "E_H") for r in rs):
            u = reunir([r.hyps_plus or (frozenset(),) for r in rs])
            return ("E_H", u) if u else ("NC+", ())  # D2 : toutes les réunions écartées, le signe n'est pas certifié
        return "NC+", ()
    if dm and not dp:
        if all(r.statut == "R" for r in rs):
            return "R", ()
        if all(r.statut in ("R", "R_H") for r in rs):
            u = reunir([r.hyps_moins or (frozenset(),) for r in rs])
            return ("R_H", u) if u else ("NC-", ())
        return "NC-", ()
    if dp and dm:
        return "B", ()
    return "N", ()


def branches_de(D: Description) -> list:
    """Les branches w : une branche par alternative de l'auteur, toutes les combinaisons (§ 3.8)."""
    alts = list(D.alternatives)
    if not alts:
        return [{}]
    return [dict(zip([a.id for a in alts], choix)) for choix in itertools.product(*[range(len(a.branches))
                                                                                    for a in alts])]


def contextes_figuratifs(D: Description) -> list:
    """Les contextes où une définition peut être satisfaite (étude § 7.1 ; guide § 3)."""
    return [c.id for c in D.contextes if c.sorte in SORTES_CONTEXTE_FIGURATIVES]


def resultats_sous_i(cas: Cas, i: dict, budget: Budget, contextes=None) -> dict:
    """R(i) pour chaque contexte figuratif (déf. 5) : la résolution, la base de chaque branche, l'évaluation."""
    D = resoudre_description(cas.description, i)
    Dl = resoudre_definition(cas.definition, i)
    ctxs = contextes or contextes_figuratifs(D)
    bases = [Base(D, cas.connaissances, w) for w in branches_de(D)]
    out = {}
    for ctx in ctxs:
        rs = []
        for b in bases:
            try:
                rs.append(evaluer_branche(b, Dl, ctx, budget))
            except BudgetEpuise:
                rs.append(ResultatBranche("?", (), complet=False))
        with journaliser() as ecarts:
            st, hs = combiner_branches(rs)
        complet = all(r.complet for r in rs)
        if st == "ER_H":  # § 3.7, L22 : les deux familles ; `hypotheses` en est la réunion, pour la lecture par nature
            hp, hm = hs
            out[ctx] = ResultatLocal(st, tuple(dict.fromkeys(tuple(hp) + tuple(hm))), tuple(rs), complet,
                                     tuple(hp), tuple(hm), tuple(ecarts))
        else:
            out[ctx] = ResultatLocal(st, tuple(hs), tuple(rs), complet, ecarts_consensus=tuple(ecarts))
    return out


# ==============================================================================================================
# § 3.9 Le profil, les classes, les cylindres, la robustesse (déf. 6, 7, 8, 9)
# ==============================================================================================================


@dataclass
class Classe:
    """Une classe du profil (déf. 6) : ses interprétations, son résultat, sa description exacte par des cylindres
    maximaux, un témoin (étude § 3.7 (a))."""
    interpretations: list
    resultat: ResultatLocal
    cylindres: list = field(default_factory=list)
    resultats: list = field(default_factory=list)  # le résultat de chaque interprétation : une preuve par cas (déf. 8)

    @property
    def statut(self) -> str:
        return self.resultat.statut

    @property
    def temoin(self) -> dict:
        return self.interpretations[0]

    @property
    def refutations_locales(self) -> tuple:
        """§ 3.13, D1 : les réfutations locales de la classe, [(indice de branche, RefutationLocale)] : avec leur σ,
        leurs fondements et leurs hypothèses. Elles ne font pas le statut de la classe."""
        return self.resultat.refutations_locales


@dataclass
class Profil:
    """Le profil Π = (I, R) restreint à un contexte (déf. 6) : les classes, dans l'ordre des préférences."""
    contexte: str
    I: list
    classes: list
    points: list
    complet: bool
    preferences: list = field(default_factory=list)

    def statuts(self) -> list:
        """Le statut local de chaque interprétation (la suite des I^λ)."""
        return [c.statut for c in self.classes for _ in c.interpretations]

    def refutations_locales(self) -> list:
        """§ 3.13, D1 : les réfutations locales de toutes les classes, [(indice de classe, indice de branche,
        RefutationLocale)]."""
        return [(k, b, r) for k, c in enumerate(self.classes) for (b, r) in c.refutations_locales]


def dans_cylindre(i: dict, h: dict) -> bool:
    return all(i[p] in vs for p, vs in h.items())


def cylindres_maximaux(X: list, I: list, points, preferences=(), limite=50000) -> list:
    """La description exacte d'une partie X de I par des cylindres (déf. 6, déf. 7) : l'ensemble des cylindres
    maximaux h tels que ∅ ≠ [h] ⊆ X. Cet ensemble est canonique (il ne dépend d'aucune préférence) ; les préférences
    ne font que l'ordonner (T19). Un recouvrement minimal n'est pas unique (§ 3.12)."""
    if not X:
        return []
    cles_X = {tuple(sorted(i.items())) for i in X}
    variables = [p for p in sorted(points, key=lambda p: p.id) if len({i[p.id] for i in I}) > 1]
    if not variables or len(X) == len(I):
        return [{}]
    choix = []
    for p in variables:
        vals = [v for v in p.domaine if any(i[p.id] == v for i in I)]
        parties = [frozenset(c) for k in range(1, len(vals) + 1) for c in itertools.combinations(vals, k)]
        choix.append(parties)
    total = 1
    for c in choix:
        total *= len(c)
    if total > limite:
        return [{p.id: (i[p.id],) for p in variables} for i in X]  # repli : les singletons
    valides = []
    for combo in itertools.product(*choix):
        h = {p.id: vs for p, vs in zip(variables, combo)}
        dedans = [i for i in I if dans_cylindre(i, h)]
        if dedans and all(tuple(sorted(i.items())) in cles_X for i in dedans):
            valides.append(h)

    def plus_grand(a, b):  # b ⊋ a
        return a != b and all(a[p] <= b[p] for p in a)
    maximaux = [h for h in valides if not any(plus_grand(h, g) for g in valides)]
    out = []
    for h in maximaux:
        out.append({p: tuple(v for v in next(q for q in variables if q.id == p).domaine if v in vs)
                    for p, vs in h.items() if len(vs) < len({i[p] for i in I})})
    rang = lambda h: min(cle_preference(i, preferences) for i in X if dans_cylindre(i, h))
    out.sort(key=lambda h: (rang(h), sorted(h.items())))
    return out


def profils(cas: Cas, budget: Optional[int] = None, par_composantes: bool = False, contextes=None) -> dict:
    """Le profil de chaque contexte figuratif (déf. 6). Sans budget : complet. `par_composantes` : le calcul ne
    porte que sur les points dont dépend le résultat, fermés par les contraintes (étude § 3.6, § 3.7 (e)) ; le
    profil obtenu doit être le même (T17)."""
    pts = points_du_cas(cas)
    cs = contraintes_du_cas(cas)
    I = interpretations_admissibles(cas, pts, cs)
    prefs = list(cas.description.preferences) + list(cas.definition.preferences)
    ctxs = contextes or contextes_figuratifs(cas.description)
    b = Budget(budget)
    par_ctx = {c: {} for c in ctxs}
    ordre_cles = {c: [] for c in ctxs}
    memo = {}
    utiles = points_utilises(cas, cs) if par_composantes else None
    for i in I:
        if utiles is not None:
            cle_i = tuple(sorted((p, v) for p, v in i.items() if p in utiles))
            if cle_i in memo:
                res = memo[cle_i]
            else:
                res = _resultats_ou_interrompu(cas, i, b, ctxs)
                memo[cle_i] = res
        else:
            res = _resultats_ou_interrompu(cas, i, b, ctxs)
        for c in ctxs:
            k = res[c].cle()
            if k not in par_ctx[c]:
                par_ctx[c][k] = Classe([], res[c])
                ordre_cles[c].append(k)
            par_ctx[c][k].interpretations.append(i)
            par_ctx[c][k].resultats.append(res[c])
    out = {}
    for c in ctxs:
        classes = [par_ctx[c][k] for k in ordre_cles[c]]
        for cl in classes:
            cl.cylindres = cylindres_maximaux(cl.interpretations, I, pts, prefs)
        out[c] = Profil(c, I, classes, pts, all(cl.resultat.complet for cl in classes), prefs)
    return out


def _resultats_ou_interrompu(cas, i, budget, ctxs):
    if budget.reste == 0:
        return {c: ResultatLocal("?", (), (), False) for c in ctxs}
    return resultats_sous_i(cas, i, budget, ctxs)


def points_utilises(cas: Cas, contraintes) -> set:
    """Les points dont dépend le résultat : ceux des gardes et des types de D et de Δ, fermés par les contraintes
    (étude § 3.6, la localité ; § 3.7 (e), règle e1)."""
    u = set()

    def types(t):
        if isinstance(t, Alternatifs):
            u.add(t.point)
        elif isinstance(t, (Union, Conjonction)):
            for m in t.membres:
                types(m)

    def atomes(a):
        if isinstance(a, Atome):
            if a.type is not None:
                types(a.type)
        elif isinstance(a, Proposition):
            for x in a.atomes:
                atomes(x)
        elif isinstance(a, Quantification):
            for x in a.restriction + a.portee:
                atomes(x)

    def formule(F):
        if F is None:
            return
        if isinstance(F, Atome):
            atomes(F)
        elif isinstance(F, (Et, Ou)):
            for f in F.enfants:
                formule(f)
        elif isinstance(F, (Non,)):
            formule(F.corps)
        elif isinstance(F, Existe):
            formule(F.corps)
        elif isinstance(F, Compte):
            formule(F.restriction)
            formule(F.portee)
        elif isinstance(F, Selon):
            u.add(F.point)
            for (_, f) in F.cas:
                formule(f)
    for a in cas.description.assertions:
        for (p, _) in a.garde.conditions:
            u.add(p)
        atomes(a.contenu)
    formule(cas.definition.suffisante)
    formule(cas.definition.necessaire)
    tous = points_du_cas(cas)
    for comp in composantes(tous, contraintes):
        if comp & u:
            u |= comp
    return u


def robustesse(profil: Profil) -> dict:
    """La robustesse (déf. 7) : pour chaque statut local λ et pour chaque signe, totale, partielle ou nulle, et sa
    couverture par des cylindres maximaux."""
    I = profil.I
    out = {}
    groupes = {"+": STATUTS_PLUS, "-": STATUTS_MOINS}  # § 3.7, L22 : ER_H compte dans les deux couvertures
    groupes.update({s: (s,) for s in STATUTS_LOCAUX})
    for nom, statuts in groupes.items():
        X = [i for c in profil.classes if c.statut in statuts for i in c.interpretations]
        if not X:
            r = "nulle"
        elif len(X) == len(I):
            r = "totale"
        else:
            r = "partielle"
        out[nom] = (r, cylindres_maximaux(X, I, profil.points, profil.preferences) if X else [])
    return out


def _cas_certifies(profil: Profil, signe: str) -> list:
    """Pour chaque (classe, branche) d'un signe, les substitutions certifiées, sur leurs mentions."""
    out = []
    for c in profil.classes:
        if c.statut not in (STATUTS_PLUS if signe == "+" else STATUTS_MOINS):
            continue
        for b in c.resultat.branches:
            sols = []
            for l in b.lignes:
                # § 3.13, D1 : le signe négatif d'une classe est celui d'une réfutation globale
                if (signe == "+" and l.c_plus) or (signe == "-" and l.c_moins_globale and not l.d_plus):
                    sols.append({k: v for k, v in l.sigma})
            out.append(sols)
    return out


def uniforme(profil: Profil, signe: str = "+") -> bool:
    """Une conclusion d'un signe est uniforme (déf. 7) si une même substitution, au sens des mentions, est
    certifiée dans chaque classe et chaque branche de ce signe (∃σ∀i) ; par cas sinon (∀i∃σ_i).
    LIMITE (revue du 29/11) : `uniforme_moins` est faux pour une classe R obtenue par fermeture déclarée (§ 3.13, D1 (b)),
    parce que les σ des éléments du domaine clos diffèrent et qu'aucune ligne ne porte la réfutation globale ; il est
    vrai pour une réfutation de σ vide (cas (a))."""
    cas = _cas_certifies(profil, signe)
    if not cas or any(not sols for sols in cas):
        return False
    for s0 in cas[0]:
        variables = sorted(s0)
        for mentions in itertools.product(*[sorted(s0[v]) if isinstance(s0[v], frozenset) else [s0[v]]
                                            for v in variables]):
            mu = dict(zip(variables, mentions))
            if all(any(sorted(s) == variables and all((mu[v] in s[v]) if isinstance(s[v], frozenset) else
                                                      mu[v] == s[v] for v in variables) for s in sols)
                   for sols in cas):
                return True
    return False


# ==============================================================================================================
# § 3.10 Le statut synthétique et son ordre (déf. 10, 11) ; le dual (proposition 3)
# ==============================================================================================================

LIGNES = {
    1: "aucune_interpretation", 2: "incomplet", 3: "divergent", 4: "etablie", 5: "etablie_sous_hypotheses",
    6: "etablie_sous_hypotheses", 7: "ecartee", 8: "ecartee_sous_hypotheses", 9: "ecartee_sous_hypotheses",
    10: "contradictoire", 11: "non_certifiee", 12: "inconnue",
}


def lignes_satisfaites(statuts: list) -> list:
    """Les lignes de la table de la définition 10 dont la condition est vraie pour ce profil (la suite des statuts
    locaux de I). Chaque condition est écrite telle quelle, indépendamment des autres : T8 vérifie qu'il y en a
    exactement une."""
    I = statuts
    n = len(I)

    def ens(*ls):
        return [s for s in I if s in ls]
    # § 3.7, L22 : ER_H appartient à la fois à I⁺ et à I⁻
    Ip, Im, Iq = ens(*STATUTS_PLUS), ens(*STATUTS_MOINS), ens("?")
    out = []
    if n == 0:
        out.append(1)
    if n and Iq:
        out.append(2)
    if n and not Iq and Ip and Im:
        out.append(3)
    if n and len(ens("E")) == n:
        out.append(4)
    if n and len(Ip) == n and ens("E_H") and not Im:  # L22 : « toutes certifiées positives, dont une sous hypothèses » : I⁻ = ∅
        out.append(5)
    if n and not Iq and 0 < len(Ip) < n and not Im:
        out.append(6)
    if n and len(ens("R")) == n:
        out.append(7)
    if n and len(Im) == n and ens("R_H") and not Ip:  # L22 : la duale, I⁺ = ∅
        out.append(8)
    if n and not Iq and 0 < len(Im) < n and not Ip:
        out.append(9)
    if n and not Iq and not Ip and not Im and ens("B"):
        out.append(10)
    if n and not Iq and not Ip and not Im and not ens("B") and ens("NC+", "NC-"):
        out.append(11)
    if n and len(ens("N")) == n:
        out.append(12)
    return out


def signe_nc(statuts: list) -> str:
    s = set(statuts)
    return {frozenset({"NC+"}): "+", frozenset({"NC-"}): "-", frozenset({"NC+", "NC-"}): "+-"}.get(
        frozenset(s & {"NC+", "NC-"}), "")


@dataclass
class StatutSynthetique:
    """Syn(Π) (déf. 10) : un nom et ses attributs — la ligne de la table, le signe d'un NC, la couverture de chaque
    signe, les hypothèses non lexicales par classe avec leur nature, l'uniformité, les classes citées et leurs
    témoins. Il résume le profil ; il ne le remplace pas."""
    nom: str
    ligne: int
    signe: str = ""
    couverture_plus: list = field(default_factory=list)
    couverture_moins: list = field(default_factory=list)
    hypotheses: list = field(default_factory=list)  # [(indice de classe, Hypothese)]
    uniforme_plus: bool = False
    uniforme_moins: bool = False
    temoins: list = field(default_factory=list)
    contexte: str = RACINE
    refutations: list = field(default_factory=list)  # [(indice de classe, σ)] des réfutations globales des classes R, R_H
    # § 3.13, D1 : le témoin du cas (a) : chaque classe R, R_H a une réfutation certifiée de σ vide (« aucun ange »)
    refutation_fermee: bool = False
    # § 3.13, D1 : le témoin du cas (b) : chaque classe R, R_H a une réfutation globale par fermeture déclarée du domaine
    # (`seul`, `exactement n`, `tous`, `aucun autre` ; voir `fermetures_declarees`).
    fermeture_declaree: bool = False
    # § 3.13, D1 : les réfutations locales de toutes les classes, [(indice de classe, indice de branche,
    # RefutationLocale)] : avec leur σ, leurs fondements et leurs hypothèses. Elles ne changent pas le nom du statut.
    refutations_locales: list = field(default_factory=list)
    # § 3.13, D2 : les réunions d'hypothèses écartées, [(indice de classe, Ecart)]
    ecarts: list = field(default_factory=list)

    @property
    def niveaux(self) -> tuple:
        return niveaux(self.nom, self.signe)


def syn_statuts(statuts: list) -> tuple:
    """Le nom de Syn pour une suite de statuts locaux (déf. 10) : (nom, ligne, signe du NC)."""
    ls = lignes_satisfaites(statuts)
    if len(ls) != 1:
        raise AssertionError(f"la table n'est pas une fonction sur {statuts}: lignes {ls}")
    return LIGNES[ls[0]], ls[0], (signe_nc(statuts) if ls[0] == 11 else "")


def syn(profil: Profil) -> StatutSynthetique:
    """Syn(Π) avec ses attributs (déf. 10 ; étude § 3.7 (a) à (f))."""
    nom, ligne_, s = syn_statuts(profil.statuts())
    rb = robustesse(profil) if profil.I else {"+": ("nulle", []), "-": ("nulle", [])}
    hyps = []
    for k, c in enumerate(profil.classes):
        for H in c.resultat.hypotheses:
            for h in sorted(H):
                hyps.append((k, h))
    temoins = [c.temoin for c in profil.classes if c.statut in STATUTS_PLUS + STATUTS_MOINS] \
        if ligne_ in (3, 6, 9) else []
    # § 3.13, D1 : une réfutation est globale (cas (a) : « aucun ange », σ vide) ou locale. Seules les globales font R,
    # R_H, le côté négatif d'ER_H ; elles sont citées ici, avec le témoin `refutation_fermee`. Les locales (σ qui lie un
    # référent) sont gardées dans `refutations_locales`, pour toutes les classes ; elles n'entrent pas dans le nom.
    refs, fermees, declarees, locales, ecarts = [], [], [], [], []
    for k, c in enumerate(profil.classes):
        for (b, r) in c.resultat.refutations_locales:
            locales.append((k, b, r))
        for e in c.resultat.ecarts:
            ecarts.append((k, e))
        if c.statut not in STATUTS_MOINS:  # L22 : ER_H compte comme R_H
            continue
        sig = [dict(l.sigma) for b in c.resultat.branches for l in b.lignes if l.c_moins_globale and not l.d_plus]
        refs.extend((k, x) for x in sig)
        fermees.append(any(not x for x in sig))
        # § 3.13, D1 (b) : la classe doit son côté négatif à une fermeture déclarée (chaque élément du domaine clos est
        # cité avec sa σ) ; une classe qui a aussi une réfutation de σ vide a les deux témoins
        ferm = [f for b in c.resultat.branches for f in b.fermetures]
        refs.extend((k, dict(sg)) for f in ferm for sg in f.sigmas)
        declarees.append(bool(ferm))
    return StatutSynthetique(nom, ligne_, s, rb["+"][1], rb["-"][1], hyps,
                             uniforme(profil, "+"), uniforme(profil, "-"), temoins, profil.contexte, refs,
                             bool(fermees) and all(fermees), bool(declarees) and all(declarees), locales, ecarts)


DUAL_LOCAL = {"E": "R", "R": "E", "E_H": "R_H", "R_H": "E_H", "ER_H": "ER_H", "NC+": "NC-", "NC-": "NC+", "B": "B", "N": "N", "?": "?"}
DUAL_NOM = {"etablie": "ecartee", "ecartee": "etablie", "etablie_sous_hypotheses": "ecartee_sous_hypotheses",
            "ecartee_sous_hypotheses": "etablie_sous_hypotheses"}


def dual_statuts(statuts: list) -> list:
    """Le profil dual Π̄ (proposition 3), lu sur les statuts locaux."""
    return [DUAL_LOCAL[s] for s in statuts]


def dual_familles(statut: str, hyps_plus: tuple = (), hyps_moins: tuple = ()) -> tuple:
    """Le dual d'un statut local avec ses deux familles d'hypothèses (proposition 3 ; § 3.7, L22) : (statut dual,
    hyps_plus du dual, hyps_moins du dual). ER_H va sur ER_H, en échangeant hyps_plus et hyps_moins ; E_H et R_H, qui
    n'en portent qu'une, la portent de l'autre côté."""
    return DUAL_LOCAL[statut], hyps_moins, hyps_plus


def dual_nom(nom: str, signe: str = "") -> tuple:
    return DUAL_NOM.get(nom, nom), {"+": "-", "-": "+"}.get(signe, signe)


NIVEAUX = {
    "etablie": (3, 0), "etablie_sous_hypotheses": (2, 0), "ecartee": (0, 3), "ecartee_sous_hypotheses": (0, 2),
    "divergent": (2, 2), "contradictoire": (1, 1), "inconnue": (0, 0), "incomplet": (0, 0),
    "aucune_interpretation": (0, 0),
}


def niveaux(nom: str, signe: str = "") -> tuple:
    """(ℓ⁺, ℓ⁻) d'un statut synthétique (déf. 11)."""
    if nom == "non_certifiee":
        return {"+": (1, 0), "-": (0, 1), "+-": (1, 1)}[signe]
    return NIVEAUX[nom]


def inferieur(a: tuple, b: tuple) -> bool:
    """S ≤ S' (déf. 11) sur les couples (nom, signe)."""
    (p1, m1), (p2, m2) = niveaux(*a), niveaux(*b)
    return p1 <= p2 and m1 <= m2


# ==============================================================================================================
# § 3.11 L'index, la sûreté mesurée, l'approximation ∃σ∀i (étude § 3.6, déf. 12)
# ==============================================================================================================


def index_retient(cas: Cas) -> bool:
    """L'index (étude § 3.6) : une notation n'est écartée de l'examen que si I ≠ ∅ et que sa condition nécessaire
    n'a d'appui positif, même sous hypothèse, dans aucune interprétation, aucun contexte figuratif, aucune branche.
    Une réfutation ne retire rien."""
    I = interpretations_admissibles(cas)
    if not I:
        return True
    for i in I:
        D = resoudre_description(cas.description, i)
        Dl = resoudre_definition(cas.definition, i)
        sortes = dict(Dl.variables)
        sortes.update(sortes_de(Dl.necessaire))
        for w in branches_de(D):
            base = Base(D, cas.connaissances, w)
            for ctx in contextes_figuratifs(D):
                if solutions(base, Dl.necessaire, {}, ctx, sortes):
                    return True
    return False


def etablie_uniformement(profil: Profil) -> bool:
    """L'approximation ∃σ∀i du noyau 0.3 (étude § 3.5, « ∀i∃σ contre ∃σ∀i ») : une même substitution certifiée
    sans hypothèse dans toute interprétation."""
    return bool(profil.I) and all(c.statut == "E" for c in profil.classes) and uniforme(profil, "+")


def signes_licencies(verdict_sys_ref: str, verdict_ref_sys: str) -> set:
    """Les signes que le comparateur licencie pour la notation (étude § 2.6) : le positif si Q_sys ⊆ Q_ref, le
    négatif si Q_ref ⊆ Q_sys. `indetermine` et `non` ne licencient rien."""
    s = set()
    if verdict_sys_ref == "oui":
        s.add("+")
    if verdict_ref_sys == "oui":
        s.add("-")
    return s


def restreindre(statut: str, signes: set) -> str:
    """Le statut local rapporté pour la notation, quand seuls certains signes sont licenciés (étude § 2.6, la
    sémantique paraconsistante : une valeur B donne D⁺ sous S⁺_Q, D⁻ sous S⁻_Q)."""
    if "+" not in signes:
        statut = {"E": "N", "E_H": "N", "ER_H": "R_H", "NC+": "N", "B": "NC-"}.get(statut, statut)
    if "-" not in signes:
        statut = {"R": "N", "R_H": "N", "ER_H": "E_H", "NC-": "N", "B": "NC+"}.get(statut, statut)
    return statut


def _natures(hs) -> list:
    return sorted({h.nature for H in hs for h in H})


def mesures(statuts_m: list, statuts_r: list, hyps_m=None, hyps_r=None, divergent_r=False, complet_m=True) -> dict:
    """Les mesures de sûreté (déf. 12), sur des interprétations appariées (i' ~ i) : pour chaque i, le statut local
    mesuré et celui de référence, et leurs hypothèses."""
    hyps_m = hyps_m or [()] * len(statuts_m)
    hyps_r = hyps_r or [()] * len(statuts_r)
    m = {"e+_der": 0, "e+_cert": 0, "e-_der": 0, "e-_cert": 0, "d_nr": 0, "n_perdue": 0}
    for sm, sr, hm, hr in zip(statuts_m, statuts_r, hyps_m, hyps_r):
        # L22 : ER_H compte à la fois comme E_H et comme R_H. Les deux premiers tests sont lus signe par signe : le
        # signe que le système dérive manque à la référence. Une référence ER_H porte les deux signes : elle n'est
        # jamais « l'autre signe » (sans cela, ER_H contre ER_H compterait deux erreurs). Décidé le 28/11 (§ 3.7, L22,
        # « Les mesures »).
        if sm in STATUTS_PLUS:
            if sr in ("R", "R_H", "NC-", "N"):
                m["e+_der"] += 1
            elif sr == "B":
                m["e+_cert"] += 1
        if sm in STATUTS_MOINS:
            if sr in ("E", "E_H", "NC+", "N"):
                m["e-_der"] += 1
            elif sr == "B":
                m["e-_cert"] += 1
        if sm in STATUTS_PLUS + ("R", "R_H") and sr in STATUTS_PLUS + ("R", "R_H"):
            if (sm in ("E", "R") and sr in ("E_H", "R_H", "ER_H")) or _natures(hm) != _natures(hr) and hm and hr:
                m["n_perdue"] += 1
    if divergent_r and complet_m:
        nom = syn_statuts(statuts_m)[0] if statuts_m else "aucune_interpretation"
        if nom != "divergent":
            m["d_nr"] += 1
    return m


# ==============================================================================================================
# Le point d'entrée : évaluer un cas
# ==============================================================================================================


@dataclass
class Evaluation:
    """Ce que rend l'interpréteur pour un cas : le profil et le statut synthétique de chaque contexte figuratif ;
    le statut du cas se lit sur le contexte principal (guide § 7, précision 1)."""
    profils: dict
    statuts: dict

    @property
    def principal(self) -> StatutSynthetique:
        return self.statuts[RACINE]


def evaluer(cas: Cas, budget: Optional[int] = None, par_composantes: bool = False) -> Evaluation:
    ps = profils(cas, budget=budget, par_composantes=par_composantes)
    return Evaluation(ps, {c: syn(p) for c, p in ps.items()})
