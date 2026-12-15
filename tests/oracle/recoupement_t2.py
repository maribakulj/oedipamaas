"""Recoupement des moteurs 0.4 par l'oracle de la tranche 2, sur les cas de la régression 0.3 (docs/NOYAU_0_4.md, « Tranche 2 après la
revue sémantique », B2 ; § 8 ; tests/test_oracle.py).

Ce module remplace l'outil de brouillon `croiser.py` (que la revue a jugé infidèle : il construisait un K vide en mode `aucun`, sans
`sens` ni `sous`, et rendait les cas lexicaux « recoupés » par hasard). Il vit ici parce qu'il sert à l'acceptation.

Trois choses :

1. La TRADUCTION FIDÈLE de K (`k04_fidele`) : le K de 0.3 tiré par les générateurs (`oracle_noyau.k_de_test`, `k_gen`) devient le K 0.4
   que l'adaptateur historique (§ 1.4, § 8) donne aux moteurs :
     - `sens`, `sous`, `inclus` : « les sens conceptuels de 0.3, tout attesté et exhaustif » (`oracle_noyau_04.k04_depuis_03`, déjà éprouvé
       par `oracle_noyau_04.regression` : exhaustivite(convention_d30), wolf(convention_d30), une seule langue, `en`) ;
     - `cle_de_nom` : la table des clés de K 0.3 (aucun nom d'un cas n'est sans clé : contrôlé) ;
     - `individus(convention_cle)` seulement (§ 8) : un individu `cle(C)` par clé C (`designe(en, C, cle(C))` et
       `exhaustif(designe(en, C))`, fondement `postulat('convention:cle_individu', _)`), `alias(cle(A), cle(B))` et
       `distincts(cle(A), cle(B), Src)` relevés de K 0.3, attestés comme K 0.3. Mode `aucun` : aucun individu (designe, alias, distincts
       et exhaustif(designe) vides).
   Les clés qui reçoivent un individu sont celles que le cas emploie : valeurs de `cle_de_nom`, clés de `alias` et de
   `distincts_documentes`, clés des atomes `nom` de la requête (l'adaptateur en donne à toute clé : une clé jamais lue n'a aucun effet).

2. Le PILOTE Prolog : comme `differentiel.executer_moteurs` (mêmes appels aux deux moteurs par l'adaptateur historique), mais il rend
   aussi, pour chaque moteur, la vue complète (hypothèses telles que les écrit 0.4, non ramenées à 0.3) et un résumé de ses preuves
   (nombre d'hypothèses ; la preuve cite-t-elle un appui de nom ?).

3. Les FAMILLES D'ÉCART déclarées (B2 (A)) et leurs classificateurs, écrits d'après la DÉFINITION de chaque famille, pas d'après les cas
   observés (voir `FAMILLES`). Un désaccord (régression 0.3, `individus(convention_cle)`) doit appartenir à une famille ET être recoupé
   par l'oracle de la tranche 2 : la vue complète de l'oracle (statut, solutions σ avec leurs hypothèses, substitutions contradictoires,
   non certifiées, fausses) égale celle du moteur.
"""
from __future__ import annotations

import collections
import itertools
import json
import os
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import differentiel as D  # noqa: E402
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402
import regression_03 as R  # noqa: E402

LANGUE = D.LANGUE        # "en" : la langue unique du texte et de la requête (§ 1.4)
MODES = ("aucun", "convention_cle")
POSTULAT_CLE = "convention:cle_individu"

# ---------------------------------------------------------------------------------------------------------------------------
# 1. La traduction fidèle de K
# ---------------------------------------------------------------------------------------------------------------------------


def cles_de_la_requete(f) -> set:
    """Les clés des atomes `nom` d'une requête (formule de l'oracle)."""
    return {k for _, x in O.feuilles(f) if x[0] == "nom" for k in x[2]}


def cles_du_cas(K3, g, f) -> set:
    """Les clés auxquelles l'adaptateur donne un individu pour ce cas (voir l'en-tête)."""
    cles = set(c for _, c in K3.cles)
    cles |= {c for ab in K3.alias for c in ab}
    cles |= {c for t in K3.distincts_documentes for c in t[:2]}
    cles |= cles_de_la_requete(f)
    return cles


def individu(cle):
    """L'individu `cle(C)` de la convention (un composé, comme dans l'adaptateur)."""
    return ("cle", cle)


def k04_fidele(K3, g, f, mode: str) -> Q.K04:
    """Le K 0.4 de l'oracle de la tranche 2 qui traduit K 0.3 comme l'adaptateur historique (voir l'en-tête). `mode` : `aucun` ou
    `convention_cle` (aucun repli : un autre mode est une erreur)."""
    if mode not in MODES:
        raise ValueError(f"mode d'individus inconnu : {mode!r} (connus : {MODES})")
    base = Q.k04_depuis_03(K3, Q.mots_de(g, f), LANGUE)
    manquants = [nom for _, _, nom in g.noms if K3.cle_de_nom(nom) is None]
    if manquants:
        raise ValueError(f"noms sans clé dans K 0.3 : {manquants} (la table des clés n'est pas fidèle)")
    # noms=None : la tranche 2 ne lit jamais alias/distincts de 0.3 (clés) ; cle_de_nom vient de la table des clés
    k = Q.K04(base.sens, base.sous, base.inclus, base.exhaustif, base.fond, base.concepts, None, base.perimetre, base.version,
              base.mode, base.nom, cles_table=dict(K3.cles))
    if mode == "aucun":
        return k
    faits = {}
    for c in sorted(cles_du_cas(K3, g, f)):
        faits[("designe", LANGUE, c, individu(c))] = Q.fondement_de("post", ("designe", LANGUE, c, individu(c)), POSTULAT_CLE)
        faits[("exhaustif", ("designe", LANGUE, c))] = Q.fondement_de("post", ("exhaustif", ("designe", LANGUE, c)), POSTULAT_CLE)
    for a, b in sorted(K3.alias):
        faits[("alias", individu(a), individu(b))] = Q.fondement_de("att", None)
    for a, b, s in sorted(K3.distincts_documentes):
        faits[("distincts", individu(a), individu(b), s)] = Q.fondement_de("att", None)
    return k.avec_individus(faits, dict(K3.cles))


# ---------------------------------------------------------------------------------------------------------------------------
# 2. Le pilote Prolog (vue complète et résumé des preuves de chaque moteur)
# ---------------------------------------------------------------------------------------------------------------------------

PILOTE = r"""
:- use_module(library(time)).
:- use_module('%(sat)s').
:- use_module('%(ref)s').
:- use_module('%(adaptateur)s', []).
:- use_module('%(k)s', []).

:- adaptateur_historique:adapter(%(km)s, %(adaptation)s, K04), assertz(k04(K04)).

nom_statut(S, N) :- ( compound(S) -> functor(S, N, _) ; N = S ).

json(T) :- var(T), !, write('"_"').
json(T) :- integer(T), !, write(T).
json(T) :- is_list(T), !, write('['), json_liste(T), write(']').
json(T) :- atomic(T), !, json_chaine(T).
json(T) :- compound(T), T =.. [F|As], write('{"f":'), json_chaine(F), write(',"a":['), json_liste(As), write(']}').
json_liste([]).
json_liste([X]) :- !, json(X).
json_liste([X|Xs]) :- json(X), write(','), json_liste(Xs).
json_chaine(A) :- atom_codes(A, Cs), write('"'), forall(member(C, Cs), json_code(C)), write('"').
json_code(0'") :- !, write('\\"').
json_code(0'\\) :- !, write('\\\\').
json_code(C) :- C < 32, !, format('\\u~|~`0t~16r~4+', [C]).
json_code(C) :- put_char(C).
json_vue(V) :- with_output_to(string(S), json(V)), write(S).

%% résumé d'une preuve : [NombreDHypotheses, CiteUnAppuiDeNom (0|1)]
resume_preuve(preuve(_, _, _, _, Js, Hs), [NH, CN]) :-
    length(Hs, NH),
    (   member(j(_, A, Appui), Js), compound(A), A = nom(_, _), compound(Appui), Appui = appui(_, _, _, _) -> CN = 1 ; CN = 0 ).
resume_preuves(R, Rs) :-
    (   R = resultat(S, Ps, _), memberchk(S, [etablie, etablie_sous_hypotheses]), is_list(Ps)
    ->  maplist(resume_preuve, Ps, Rs)
    ;   Rs = [] ).

moteur(optimise, K, G, F, N, J, P) :-
    catch(call_with_time_limit(60,
            (   satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(%(langue)s)], R)
            ->  R = resultat(S, _, _), nom_statut(S, N), resume_preuves(R, P)
            ;   N = echec, P = [] )),
          _, (N = erreur, P = [])),
    (   N == erreur -> J = null
    ;   catch(call_with_time_limit(60, satisfaction:solutions_classees(K, G, requete(q, F), [langue_requete(%(langue)s)], J)),
              _, J = null) ).
moteur(reference, K, G, F, N, J, P) :-
    catch(call_with_time_limit(60,
            (   satisfaction_reference:satisfaire_reference(K, G, requete(q, F), [langue_requete(%(langue)s)], R)
            ->  R = resultat(S, _, _), nom_statut(S, N), resume_preuves(R, P)
            ;   N = echec, P = [] )),
          _, (N = erreur, P = [])),
    (   N == erreur -> J = null
    ;   catch(call_with_time_limit(60, satisfaction_reference:vue_reference(K, G, requete(q, F), [langue_requete(%(langue)s)], J)),
              _, J = null) ).

principal :-
    k04(K),
    forall(cas(I, G, F),
           (   moteur(optimise, K, G, F, S1, J1, P1),
               moteur(reference, K, G, F, S2, J2, P2),
               format("~w\t~w\t~w\t", [I, S1, S2]), json_vue(J1), write('\t'), json_vue(J2), write('\t'),
               json_vue(P1), write('\t'), json_vue(P2), nl,
               flush_output )).

:- initialization((principal, halt), main).
"""

ADAPTATIONS = {"aucun": D.ADAPTATION_SANS_INDIVIDUS, "convention_cle": D.ADAPTATION_CONVENTION_CLE}


class Moteur:
    """Ce qu'un moteur rend pour un cas : statut, vue (décodée, ou None), résumés de ses preuves."""
    __slots__ = ("statut", "vue", "preuves")

    def __init__(self, statut, vue, preuves):
        self.statut, self.vue, self.preuves = statut, vue, preuves


def executer_moteurs(cas: list, K3, mode: str, rep: str) -> list:
    """Un seul appel de swipl pour tous les cas (graphe, requête) ; rend, par cas, {"optimise": Moteur, "reference": Moteur}."""
    if mode not in MODES:
        raise ValueError(f"mode d'individus inconnu : {mode!r} (connus : {MODES})")
    chemin_k = D.ecrire_k(rep, K3)
    chemin = os.path.join(rep, "cas_t2.pl")
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(":- encoding(utf8).\n")
        f.write(PILOTE % {"sat": D.SATISFACTION, "ref": D.REFERENCE, "adaptateur": D.ADAPTATEUR, "k": chemin_k, "km": K3.module,
                          "adaptation": ADAPTATIONS[mode], "langue": LANGUE})
        for i, (g, q) in enumerate(cas):
            f.write(f"cas({i}, {D.graphe_en_langue(g)}, {O.pl_formule(q)}).\n")
    env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8")
    p = subprocess.run(["swipl", chemin], cwd=D.REP_PLUNIT, env=env, capture_output=True, text=True, stdin=subprocess.DEVNULL,
                       timeout=60 + 150 * len(cas))
    res = {}
    nul = lambda t: None if t in ("null", '"null"') else R.lire_json(t)      # noqa: E731
    for ligne in p.stdout.splitlines():
        parts = ligne.split("\t")
        if len(parts) == 7 and parts[0].isdigit():
            res[int(parts[0])] = {"optimise": Moteur(parts[1], nul(parts[3]), json.loads(parts[5])),
                                  "reference": Moteur(parts[2], nul(parts[4]), json.loads(parts[6]))}
    if len(res) != len(cas):
        sys.stderr.write(p.stderr[-4000:])
        raise RuntimeError(f"swipl n'a rendu que {len(res)} lignes sur {len(cas)}")
    return [res[i] for i in range(len(cas))]


# ---------------------------------------------------------------------------------------------------------------------------
# 3. Les vues, ramenées à une forme comparable
# ---------------------------------------------------------------------------------------------------------------------------

def forme(t):
    """Un terme (de l'oracle ou décodé de la sortie d'un moteur) en forme canonique comparable : une liste (de l'oracle, du décodeur ou
    de Python) devient `("§liste", ...)` ; un composé reste un tuple. Les hypothèses 0.4 ne sont PAS ramenées à 0.3."""
    if isinstance(t, (Q.Liste, R.Liste, list)):
        return ("§liste",) + tuple(forme(x) for x in t)
    if isinstance(t, tuple):
        return tuple(forme(x) for x in t)
    if isinstance(t, (frozenset, set)):
        return frozenset(forme(x) for x in t)
    return t


def sigma_oracle(s):
    return frozenset((v, x) for v, x in s)


def vue_oracle_t2(g, K3, f, mode: str) -> dict:
    """La vue complète de l'oracle de la tranche 2 sur la traduction fidèle de K : {statut, solutions : {(σ, hypothèses)}, contradictoires,
    non_certifiees, fausses : ensembles de σ}. Une requête mal formée : statut `mal_formee`."""
    try:
        v = Q.vue(g, k04_fidele(K3, g, f, mode), f, LANGUE, LANGUE, tranche=2)
    except O.MalFormee:
        return {"statut": "mal_formee", "solutions": frozenset(), "contradictoires": frozenset(), "non_certifiees": frozenset(),
                "fausses": frozenset()}
    return {"statut": v.statut,
            "solutions": frozenset((sigma_oracle(sg), forme(frozenset(hy))) for _, sg, hy in v.certifiables),
            "contradictoires": frozenset(sigma_oracle(s) for s in v.contradictoires),
            "non_certifiees": frozenset(sigma_oracle(s) for s in v.non_certifiees),
            "fausses": frozenset(sigma_oracle(s) for s in v.fausses)}


def _sigma_moteur(sigma):
    return frozenset((x[1], val) for (_, x, val) in sigma)


def vue_moteur(m: Moteur) -> dict:
    """La vue complète d'un moteur, dans la même forme (None : le moteur n'a rendu aucune vue : erreur)."""
    j = m.vue
    if j is None:
        return {"statut": m.statut, "solutions": None}
    cert, contra, noncert, fausses = j[1], j[2], j[3], j[4]            # vue(Certifiables, Contradictoires, NonCertifiees, Fausses)
    sols = set()
    for (_, classe, sigma, _sel) in cert:
        hy = frozenset() if classe == "vraie" else forme(frozenset(classe[1]))
        sols.add((_sigma_moteur(sigma), hy))
    return {"statut": m.statut, "solutions": frozenset(sols),
            "contradictoires": frozenset(_sigma_moteur(s) for s in contra),
            "non_certifiees": frozenset(_sigma_moteur(s) for s in noncert),
            "fausses": frozenset(_sigma_moteur(s) for s in fausses)}


def egaux(vo: dict, vm: dict, moteur: str) -> bool:
    """La vue du moteur égale la vue de l'oracle : même statut, mêmes solutions (σ, hypothèses 0.4) et mêmes trois autres classes. Une
    requête mal formée (§ 3) : une erreur du moteur optimisé ; la référence ne contrôle pas la forme (non comparée, comme D.classer)."""
    if vo["statut"] == "mal_formee":
        return moteur == "reference" or vm["statut"] == "erreur"
    if vm["solutions"] is None or vm["statut"] != vo["statut"]:
        return False
    return all(vo[c] == vm[c] for c in ("solutions", "contradictoires", "non_certifiees", "fausses"))


def difference_de_vues(vo: dict, vm: dict) -> dict:
    """Pour un rapport : ce qui diffère (en clair)."""
    if vm["solutions"] is None:
        return {"statut": [vo["statut"], vm["statut"]]}
    d = {}
    if vo["statut"] != vm["statut"]:
        d["statut"] = [vo["statut"], vm["statut"]]
    for c in ("solutions", "contradictoires", "non_certifiees", "fausses"):
        if vo[c] != vm[c]:
            d[c] = {"oracle_seul": sorted(map(repr, vo[c] - vm[c])), "moteur_seul": sorted(map(repr, vm[c] - vo[c]))}
    return d


# ---------------------------------------------------------------------------------------------------------------------------
# 4. B2 (B) : l'invariant du § 8, « aucune preuve sans hypothèse ne cite un appui de nom » (sans individus ni convention)
# ---------------------------------------------------------------------------------------------------------------------------

def preuves_sans_hypothese_citant_un_nom(m: Moteur) -> int:
    """Le nombre de preuves du moteur sans hypothèse qui citent un appui de nom (le résumé du pilote : [nb d'hypothèses, cite un nom])."""
    return sum(1 for nh, cn in m.preuves if nh == 0 and cn == 1)


# ---------------------------------------------------------------------------------------------------------------------------
# 5. B2 (A) : les familles d'écart déclarées, et leurs classificateurs
# ---------------------------------------------------------------------------------------------------------------------------

FAMILLES = {
    "INC-3": """INC-3 (docs/NOYAU_0_4.md, § 2 ; § 0 E7 ; § 1.4 « sauf dans les cas INC-3 »). Définition : deux hypothèses negation_autre_sens
        incompatibles ne figurent pas dans une même preuve. Classificateur : la vue de l'oracle 0.3 à laquelle on ajoute la seule
        incompatibilité INC-3 (`regression_03.vue_inc3`) égale celle du moteur ; ou, au niveau d'une substitution σ, σ y diffère de la vue 0.3
        (solution perdue ou hypothèses changées) : INC-3 explique alors σ.""",
    "INC-5": """INC-5 étendue à tous les appuis de nom (§ 2 ; § 6 ; décision c4473a2). Définition : deux appuis de nom d'une MÊME classe, dont les
        candidats sont non vides et n'ont aucun couple relié par des alias quelconques, sont incompatibles. Sous la convention `cle(C)` : les
        candidats d'un appui par la clé Kq d'une assertion de nom de clé C sont {cle(C)} si C et Kq sont alias (K 0.3 : `alias_eq`), vides
        sinon ; deux appuis sont donc incompatibles quand les clés C1, C2 de leurs assertions ne sont pas alias. Motif (sur une sélection
        et σ) : deux atomes `nom` de la sélection, de variables de même classe σ, d'assertions de nom de la classe de clés C1 et C2,
        de clés demandées Kq1 et Kq2, avec alias_eq(C1, Kq1), alias_eq(C2, Kq2) et non alias_eq(C1, C2). Sens : la vue du moteur est plus
        faible : aucune solution σ ne s'ajoute à celles de 0.3.""",
    "INC-6": """INC-6 étendue à tous les appuis de nom et à toute contrainte `distincts` (§ 2 ; § 6, « suite »). Définition : deux classes que la
        preuve tient pour distinctes (une contrainte `distincts` de la preuve, quel que soit son fondement) dont les composantes d'alias de
        leurs candidats forment une seule composante, sont incompatibles. Sous la convention : motif (sélection, σ) : une contrainte
        `distincts(x, y)` de la sélection, avec deux classes σ(x) ≠ σ(y) qui portent chacune un atome `nom` de la sélection, d'assertions de
        nom de clés C1 et C2, de clés demandées Kq1 et Kq2, avec alias_eq(C1, Kq1), alias_eq(C2, Kq2) et alias_eq(C1, C2) (une seule
        composante). Sens : la vue du moteur est plus faible : aucune solution σ ne s'ajoute à celles de 0.3.""",
    "B3": """Distinction documentaire aux alias certains près (§ 6 ; B3, § 8 « écarts déclarés »). Définition : sous
        `individus(convention_cle)`, deux classes (ou deux noms admissibles d'une même classe, pour `meme`) sont certainement distinctes quand
        leurs noms admissibles (de l'auteur, porteur présent, non contestés : D50) sont, aux alias certains près, les deux clés d'un
        `distincts_documentes` ; 0.3 exigeait les clés documentées elles-mêmes. Motif (sélection, σ) : une contrainte `meme` ou `distincts`
        de la sélection dont les classes σ(x) et σ(y) (égales ou non) ont deux noms admissibles k1, k2 avec un triplet
        (c1, c2, S) de `distincts_documentes` tel que alias_eq(k1, c1) et alias_eq(k2, c2) (ou le triplet lu à l'envers) sans que k1 = c1
        et k2 = c2 (le cas littéral est celui de 0.3). Effet : la distinction supposée de 0.3 devient documentaire (sans hypothèse), et un
        `meme` qu'elle touche est réfuté.""",
}


def _alias_eq(K3, a, b) -> bool:
    return K3.alias_eq(a, b)


def _noms_de_classe(g, K3, r) -> list:
    """Les clés des assertions de nom de la classe r (toutes, quel que soit leur état)."""
    return [K3.cle_de_nom(nom) for _, e, nom in g.noms if O.representant(g, e) == r]


def motif_inc5(g, K3, sel, sigma) -> bool:
    atomes = [x for _, x in sel if x[0] == "nom"]
    for a1, a2 in itertools.combinations(atomes, 2):
        r = sigma.get(a1[1])
        if r is None or r != sigma.get(a2[1]):
            continue
        cles = _noms_de_classe(g, K3, r)
        for c1, c2 in itertools.product(cles, cles):
            if (not _alias_eq(K3, c1, c2) and any(_alias_eq(K3, c1, k) for k in a1[2])
                    and any(_alias_eq(K3, c2, k) for k in a2[2])):
                return True
    return False


def motif_inc6(g, K3, sel, sigma) -> bool:
    atomes = [x for _, x in sel if x[0] == "nom"]
    for _, c in sel:
        if c[0] != "distincts":
            continue
        r1, r2 = sigma.get(c[1]), sigma.get(c[2])
        if r1 is None or r2 is None or r1 == r2:
            continue
        for a1 in atomes:
            if sigma.get(a1[1]) != r1:
                continue
            for a2 in atomes:
                if sigma.get(a2[1]) != r2:
                    continue
                for c1 in _noms_de_classe(g, K3, r1):
                    for c2 in _noms_de_classe(g, K3, r2):
                        if (_alias_eq(K3, c1, c2) and any(_alias_eq(K3, c1, k) for k in a1[2])
                                and any(_alias_eq(K3, c2, k) for k in a2[2])):
                            return True
    return False


def _admissibles(g, K3, r) -> set:
    return O.noms_admissibles(g, K3, r)


def motif_b3(g, K3, sel, sigma) -> bool:
    for _, c in sel:
        if c[0] not in ("meme", "distincts"):
            continue
        r1, r2 = sigma.get(c[1]), sigma.get(c[2])
        if r1 is None or r2 is None:
            continue
        a1, a2 = _admissibles(g, K3, r1), _admissibles(g, K3, r2)
        for (c1, c2, _s) in K3.distincts_documentes:
            for d1, d2 in ((c1, c2), (c2, c1)):
                for k1 in a1:
                    for k2 in a2:
                        if _alias_eq(K3, k1, d1) and _alias_eq(K3, k2, d2) and not (k1 == d1 and k2 == d2):
                            return True
    return False


def selections_de(f, sigma: dict):
    """Les sélections de la requête dont les variables sont exactement celles de σ."""
    vs = set(sigma)
    for sel in O.selections(f):
        if {v for _, x in sel for v in O.variables_feuille(x)} == vs:
            yield sel


def _hyps_par_sigma(sols) -> dict:
    d = collections.defaultdict(set)
    for sg, hy in sols:
        d[sg].add(hy)
    return d


def classer_desaccord(g, K3, f, statut_03: str, sols_03, statut_m: str, sols_m, sols_inc3) -> dict:
    """Classe l'écart d'un moteur avec l'oracle 0.3 (régression 0.3, `individus(convention_cle)`) dans les familles déclarées (`FAMILLES`).

    Les solutions sont des ensembles {(σ, hypothèses)} à la forme de 0.3 (`regression_03.solutions_oracle` et `solutions_moteur` : la forme
    que compare le différentiel 0.3) ; `sols_inc3` : celles de 0.3 + INC-3. Éléments de l'écart :
      - PERDUE(σ) : σ certifiée par 0.3, plus par le moteur ; GAGNEE(σ) : l'inverse ;
      - HYPOTHESES(σ) : σ certifiée des deux côtés, les ensembles d'hypothèses diffèrent ;
      - STATUT : les statuts diffèrent, sans que cela se lise sur ces éléments (contradictoire, non certifiée, fausse).
    Chaque élément doit être expliqué par au moins une famille :
      - INC-3 : σ est PERDUE ou à HYPOTHESES différentes entre la vue 0.3 et la vue 0.3 + INC-3 ;
      - INC-5 et INC-6 : un élément PERDUE ou HYPOTHESES (jamais GAGNEE : ces incompatibilités ne retirent que des preuves) dont le motif de la
        famille vaut pour une sélection de σ ; pour STATUT, pour une substitution quelconque des classes du graphe ;
      - B3 : un élément de tout genre dont le motif B3 vaut pour une sélection de σ (pour STATUT : pour une substitution quelconque).
    Rend {"classe": "accord" | "classe" | "non_classe", "familles": {famille : nombre d'éléments expliqués}, "elements": [...],
          "non_classes": [...]}."""
    s3, sm, si3 = _hyps_par_sigma(sols_03), _hyps_par_sigma(sols_m), _hyps_par_sigma(sols_inc3)
    elements = []
    for sg in sorted(set(s3) | set(sm), key=repr):
        if sg in s3 and sg not in sm:
            elements.append(("PERDUE", sg))
        elif sg in sm and sg not in s3:
            elements.append(("GAGNEE", sg))
        elif s3[sg] != sm[sg]:
            elements.append(("HYPOTHESES", sg))
    if not elements and statut_03 != statut_m:
        elements.append(("STATUT", None))
    if not elements:
        return {"classe": "accord", "familles": {}, "elements": [], "non_classes": []}
    familles = collections.Counter()
    non_classes = []
    for (genre, sg) in elements:
        expliques = set()
        if sg is None:
            classes = sorted({O.representant(g, e) for e, _ in g.entites}, key=repr)
            for sel in O.selections(f):
                vs = sorted({v for _, x in sel for v in O.variables_feuille(x)})
                for valeurs in itertools.product(classes, repeat=len(vs)):
                    s = dict(zip(vs, valeurs))
                    if motif_inc5(g, K3, sel, s):
                        expliques.add("INC-5")
                    if motif_inc6(g, K3, sel, s):
                        expliques.add("INC-6")
                    if motif_b3(g, K3, sel, s):
                        expliques.add("B3")
        else:
            s = dict(sg)
            for sel in selections_de(f, s):
                if genre != "GAGNEE":
                    if motif_inc5(g, K3, sel, s):
                        expliques.add("INC-5")
                    if motif_inc6(g, K3, sel, s):
                        expliques.add("INC-6")
                if motif_b3(g, K3, sel, s):
                    expliques.add("B3")
            # INC-3 : la définition de la famille appliquée à l'oracle 0.3 (σ diffère entre 0.3 et 0.3 + INC-3)
            if genre in ("PERDUE", "HYPOTHESES") and sg in s3 and (sg not in si3 or s3[sg] != si3[sg]):
                expliques.add("INC-3")
        if expliques:
            for fam in expliques:
                familles[fam] += 1
        else:
            non_classes.append((genre, sg))
    return {"classe": "non_classe" if non_classes else "classe", "familles": dict(familles),
            "elements": [(g_, None if s_ is None else dict(s_)) for g_, s_ in elements],
            "non_classes": [(g_, None if s_ is None else dict(s_)) for g_, s_ in non_classes]}


# ---------------------------------------------------------------------------------------------------------------------------
# 6. Les campagnes
# ---------------------------------------------------------------------------------------------------------------------------

def k3_du_jeu(jeu: str):
    return O.k_gen(f"{D.REP_PLUNIT}/connaissances_gen.pl") if jeu == "gen" else O.k_de_test()


def campagne(jeu: str, graine: int, n: int, mode: str, rep: str = None) -> dict:
    """Joue `n` cas des générateurs de 0.3 (`jeu`, `graine`) sur les deux moteurs (adaptateur historique, `mode` d'individus) ; calcule, pour
    chaque cas : la vue de l'oracle de la tranche 2 sur la traduction fidèle de K, celle de l'oracle 0.3, et les compare.

    Rend un dictionnaire :
      "cas"            : n ;
      "divergences_t2" : [{indice, moteur, difference}] : cas où un moteur ≠ l'oracle de la tranche 2 (critère de (B) : aucune) ;
      "invariant_8"    : [{indice, moteur}] : preuves sans hypothèse qui citent un appui de nom (mode `aucun`) ;
      "ecarts_03"      : un élément par cas dont un moteur ≠ l'oracle 0.3 (D.classer : `autre`, hors INC-3 explicable seul) :
                         {indice, moteurs, statut_03, statuts_moteurs, statut_t2, classification, recoupe} ;
      "statuts"        : comptes des statuts de l'oracle 0.3, de l'oracle de la tranche 2 et des deux moteurs."""
    K3 = k3_du_jeu(jeu)
    cas = list(O.cas_aleatoires(graine, n, jeu))
    rep = rep or tempfile.mkdtemp(prefix="recoupement_t2_")
    os.makedirs(rep, exist_ok=True)
    moteurs = executer_moteurs(cas, K3, mode, rep)
    res = {"jeu": jeu, "graine": graine, "n": n, "mode": mode, "divergences_t2": [], "invariant_8": [], "ecarts_03": [],
           "statuts": {k: collections.Counter() for k in ("oracle_03", "oracle_t2", "optimise", "reference")}}
    for i, ((g, f), mo) in enumerate(zip(cas, moteurs)):
        vo = vue_oracle_t2(g, K3, f, mode)
        try:
            v03 = O.vue(g, K3, f)
            statut_03, sols_03 = v03.statut, R.solutions_oracle(v03.certifiables)
            v3 = R.vue_inc3(g, K3, f)
            statut_i3, sols_i3 = v3.statut, R.solutions_oracle(v3.certifiables)
        except O.MalFormee:
            statut_03, sols_03, statut_i3, sols_i3 = "mal_formee", frozenset(), "mal_formee", frozenset()
        res["statuts"]["oracle_03"][statut_03] += 1
        res["statuts"]["oracle_t2"][vo["statut"]] += 1
        ecart_03 = []
        for nom_m in ("optimise", "reference"):
            m = mo[nom_m]
            res["statuts"][nom_m][m.statut] += 1
            vm = vue_moteur(m)
            if not egaux(vo, vm, nom_m):
                res["divergences_t2"].append({"indice": i, "moteur": nom_m, "difference": difference_de_vues(vo, vm)})
            if mode == "aucun" and preuves_sans_hypothese_citant_un_nom(m):
                res["invariant_8"].append({"indice": i, "moteur": nom_m})
            if statut_03 == "mal_formee":
                continue
            # écart avec 0.3 : la même règle que le différentiel 0.3 (statut et solutions ramenées à la forme de 0.3 ; l'écart que INC-3
            # seule explique n'en est pas un)
            sols_m = R.solutions_moteur(m.vue) if m.vue is not None else frozenset()
            if R.comparer_moteur(statut_03, sols_03, m.statut, sols_m):
                continue
            if R.comparer_moteur(statut_i3, sols_i3, m.statut, sols_m):
                continue
            ecart_03.append((nom_m, m.statut, sols_m, vm))
        if ecart_03:
            classif, recoupe = {}, {}
            for nom_m, st_m, sols_m, vm in ecart_03:
                classif[nom_m] = classer_desaccord(g, K3, f, statut_03, sols_03, st_m, sols_m, sols_i3)
                recoupe[nom_m] = egaux(vo, vm, nom_m)
            res["ecarts_03"].append({"indice": i, "statut_03": statut_03, "statut_t2": vo["statut"],
                                     "statuts_moteurs": {m: mo[m].statut for m in mo}, "classification": classif, "recoupe": recoupe})
    res["statuts"] = {k: dict(v) for k, v in res["statuts"].items()}
    return res


def ecarts_non_classes(res: dict) -> list:
    return [e for e in res["ecarts_03"] if any(c["classe"] != "classe" for c in e["classification"].values())]


def ecarts_non_recoupes(res: dict) -> list:
    return [e for e in res["ecarts_03"] if not all(e["recoupe"].values())]


def familles_comptees(res: dict) -> dict:
    c = collections.Counter()
    for e in res["ecarts_03"]:
        for cl in e["classification"].values():
            for fam, k in cl["familles"].items():
                c[fam] += 1
    return dict(c)


# ---------------------------------------------------------------------------------------------------------------------------
# 7. Rapport et ligne de commande
# ---------------------------------------------------------------------------------------------------------------------------

GRAINES = (20261126, 20261214, 31415926)


def ecrire_resultats(res: dict, dossier: str) -> str:
    """Écrit le résultat d'une campagne (JSON) dans `dossier` ; rend le chemin. Dans le mode `aucun`, `ecarts_03` est la MESURE de la
    comparaison avec 0.3 (§ 8 : sans individus, aucune conclusion par nom n'est sans hypothèse ; 0.3 en a sans hypothèse) : jamais un critère."""
    os.makedirs(dossier, exist_ok=True)
    chemin = os.path.join(dossier, f"recoupement_{res['mode']}_{res['jeu']}_{res['graine']}.json")
    with open(chemin, "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1, default=repr)
    return chemin


def resume(res: dict) -> str:
    """Une ligne par campagne. Mode `convention_cle` (critère (A)) : écarts avec 0.3, non classés, non recoupés, familles. Mode `aucun`
    (critère (B)) : divergences avec l'oracle de la tranche 2 et invariant du § 8 ; l'écart avec 0.3 n'est qu'une MESURE (familles et
    classement n'ont pas de sens : les écarts par nom y sont voulus, § 8)."""
    base = (f"{res['mode']:15} jeu {res['jeu']:6} graine {res['graine']} n {res['n']} : divergences moteur/oracle t2 {len(res['divergences_t2'])} ; "
            f"invariant § 8 violé {len(res['invariant_8'])} ; ")
    if res["mode"] == "aucun":
        return base + f"MESURE : cas en écart avec 0.3 {len(res['ecarts_03'])} (non critère)"
    return base + (f"écarts avec 0.3 {len(res['ecarts_03'])} (non classés {len(ecarts_non_classes(res))}, non recoupés "
                   f"{len(ecarts_non_recoupes(res))}) ; familles {familles_comptees(res)}")


def main(argv=None) -> int:
    import argparse
    ap = argparse.ArgumentParser(description="Campagnes (A) et (B) de B2 : régression 0.3 sous convention_cle, mode aucun contre l'oracle de la tranche 2.")
    ap.add_argument("-n", type=int, default=2000)
    ap.add_argument("--graines", type=int, nargs="*", default=list(GRAINES))
    ap.add_argument("--sortie", required=True, help="dossier des résultats (hors du dépôt : /home/user/donnees/…)")
    a = ap.parse_args(argv)
    echec = False
    lignes = []
    for mode in MODES:
        for jeu in ("oracle", "gen"):
            for graine in a.graines:
                res = campagne(jeu, graine, a.n, mode)
                ecrire_resultats(res, a.sortie)
                lignes.append(resume(res))
                print(lignes[-1], flush=True)
                echec |= bool(res["divergences_t2"] or res["invariant_8"])
                if mode == "convention_cle":
                    echec |= bool(ecarts_non_classes(res) or ecarts_non_recoupes(res))
    with open(os.path.join(a.sortie, "RESUME.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(lignes) + "\n")
    return 1 if echec else 0


if __name__ == "__main__":
    sys.exit(main())
