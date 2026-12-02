"""Les décisions de la propriétaire du 29/11 : D1 (réfutation locale et globale), D2 (compatibilité des hypothèses
réunies et certification distinguée de la dérivation), D3 (ancrage et imminence), D4 (fondements d'un appui négatif).
Spécification : docs/LANGAGE_REFERENCE.md, § 3.13 (D1 à D5), avec § 3.5 (RS 13), § 3.6, § 3.7 (L22), § 3.8 (le
consensus des branches), § 3.10 et § 4 (la syntaxe concrète nr-1).

Les valeurs attendues viennent de la spécification, jamais de l'interpréteur : chaque test dit la règle qu'il applique.
Les cas sont écrits dans la syntaxe concrète (`json_concret.lire_cas`), donc indépendamment des classes de
`syntaxe.py`. Un test qui échoue contre l'interpréteur est un résultat : il n'est pas affaibli.

Variables d'environnement : SEMREF_29_11_N (cas tirés par propriété), SEMREF_29_11_GRAINE (la graine variable ; la
graine fixée, 20261129, est toujours jouée en plus).

DOUTES de lecture, marqués « DOUTE » dans le texte et repris dans le rapport :
 - DOUTE-A : le § 3.13 nomme `refutations_locales`, `refutation_fermee` et `fermeture_declaree` sans dire sur quel
   objet ils se lisent. Les tests cherchent `refutations_locales` sur le statut synthétique, sur la classe, sur son
   résultat et sur chaque branche ; `refutation_fermee` et `fermeture_declaree` sur le statut synthétique.
 - DOUTE-B : « l'écart est consigné » (D2) : aucun nom n'est fixé ; le test cherche un champ dont le nom contient
   « ecart » sur le statut synthétique, la classe, son résultat et ses branches.
 - DOUTE-C : le statut local d'une branche dont la seule réunion positive est écartée n'est pas fixé (le texte dit
   « ce côté ne vaut pas ») : les tests disent qu'il n'est ni E, ni E_H, ni ER_H, sans dire lequel.
 - DOUTE-D : la spécification ne dit pas comment une hypothèse porte « une valeur d'un point ou d'une occurrence » (D2 (i))
   ; les hypothèses naissent d'assertions supposées dont le contenu est un texte libre. « Deux sens d'une même
   occurrence » est écrit par deux assertions supposées de types incompatibles dans K sur un même référent (donc
   aussi un cas de (ii)), et le cas (i) pur par deux ancrages supposés d'une même éventualité (D3 : RS 6 reste une
   contrainte de cohérence).
 - DOUTE-E : les valeurs d'ancrage de D3 (`projete`, `accompli`, `hors_du_temps`) diffèrent de celles du § 1.6 et de
   `syntaxe.ANCRAGES` (`imminente`, `anterieure`, `hors_temps`). Les tests prennent la valeur de D3 si
   `ANCRAGES` la contient, sinon l'ancienne.
 - DOUTE-G : D1 (b) ne dit pas comment reconnaître « la fermeture du domaine des variables de la condition nécessaire ».
   Les tests la lisent ainsi : une quantification affirmée par l'auteur (`seul`, `exactement n`) dont la restriction
   est celle de la définition clôt le domaine des éléments qui la satisfont ; le domaine clos (les membres de « seul »,
   les n éléments de « exactement ») doit être connu en entier, et chaque élément réfuté. « Exactement trois », avec
   deux éléments connus, ne ferme donc rien (N).
 - DOUTE-H : une incompatibilité NON attestée de K ne rend pas incompatible la réunion de deux hypothèses (le
   test D2 « non attestée » lit « valeur B » comme une valeur sans hypothèse, § 3.6) ; le texte ne le dit pas.
 - DOUTE-F : le contrat dit que les réfutations locales sont visibles « dans le statut synthétique » ; le § 3.13 dit
   qu'elles « n'entrent pas dans le statut synthétique ». Les tests lisent les deux : le NOM et les niveaux du statut ne
   changent pas, l'attribut `refutations_locales` les montre.
"""
from __future__ import annotations

import dataclasses
import os
import random
import sys
from pathlib import Path

import pytest

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent))
sys.path.insert(0, str(ICI))

from semantique_reference import formation, interprete as I, json_concret as J  # noqa: E402
from semantique_reference.syntaxe import ANCRAGES, RACINE, Hypothese  # noqa: E402
from semantique_reference_gen import tirer_cas  # noqa: E402

N = int(os.environ.get("SEMREF_29_11_N", "40"))
GRAINE_FIXE = 20261129
GRAINE_VARIABLE = int(os.environ.get("SEMREF_29_11_GRAINE", str(GRAINE_FIXE + 1)))
GRAINES = sorted({GRAINE_FIXE, GRAINE_VARIABLE})

EN_COURS = "en_cours"
PROJETE = "projete" if "projete" in ANCRAGES else "imminente"          # DOUTE-E
ACCOMPLI = "accompli" if "accompli" in ANCRAGES else "anterieure"      # DOUTE-E
HORS_TEMPS = "hors_du_temps" if "hors_du_temps" in ANCRAGES else "hors_temps"  # DOUTE-E

NAT_IDENT = "identification_iconographique"
NAT_TYP = "connaissance_typique"


# =============================================================================================================
# L'écriture des cas (syntaxe concrète nr-1, § 4)
# =============================================================================================================

def atome(pred, *args, type=None, valeur=None, ctx=None):
    d = {"pred": pred, "args": list(args)}
    if ctx is not None:
        d["contexte"] = ctx
    if type is not None:
        d["type"] = type
    if valeur is not None:
        d["valeur"] = valeur
    return d


def T(x, t):
    return atome("type", x, type=t)


def Pr(x, t):
    return atome("propriete", x, type=t)


def anc(e, v):
    return atome("ancrage", e, valeur=v)


def supp(nature, contenu, **q):
    return {"modalite": "supposee", "nature": nature, "contenu": contenu, **q}


def aff(ident, a, qualification=None):
    d = {"id": ident, "contenu": {"atome": a}}
    if qualification:
        d["qualification"] = qualification
    return d


def nie(ident, atomes, locales=(), qualification=None):
    """Une proposition niée ¬∃ locales. ∧ atomes (RS 3)."""
    q = {"polarite": "neg"}
    q.update(qualification or {})
    return {"id": ident, "contenu": {"non": {"locales": [list(x) for x in locales], "atomes": list(atomes)}},
            "qualification": q}


def quant(ident, q, variable, restriction, portee=(), membres=(), n=None, qualification=None):
    c = {"quant": q, "variable": list(variable), "restriction": list(restriction)}
    if portee:
        c["portee"] = list(portee)
    if membres:
        c["membres"] = list(membres)
    if n is not None:
        c["n"] = n
    d = {"id": ident, "contenu": {"quantification": c}}
    if qualification:
        d["qualification"] = qualification
    return d


def ref(ident, sorte="individu", situation=None, intro="auto", contexte=None):
    d = {"id": ident, "sorte": sorte}
    if contexte is not None:
        d["contexte"] = contexte
    if situation is not None:
        d["situation"] = situation
    if intro == "auto":
        intro = None if sorte == "situation" else f"i_{ident}"
    if intro is not None:
        d["introduit_par"] = intro
    return d


def individus(*ids, type="oc:homme", situation="s1", sorte="individu"):
    """Des référents d'une même situation et leurs assertions d'introduction type(r, T)."""
    refs = [ref(situation, "situation")] if situation else []
    asser = []
    for r in ids:
        refs.append(ref(r, sorte, situation))
        asser.append(aff(f"i_{r}", T(r, type)))
    return refs, asser


def definition(variables, F, necessaire=None, ident="q"):
    d = {"id": ident, "variables": [list(v) for v in variables], "suffisante": F}
    if necessaire is not None:
        d["necessaire"] = necessaire
    return d


def et(*fs):
    return {"et": list(fs)}


def ou(*fs):
    return {"ou": list(fs)}


def non(f):
    return {"non": f}


def cas(refs, assertions, df, K=(), points=(), alternatives=(), contextes=None, ident="c29"):
    D = {"id": "d", "langue": "fr", "texte": "", "referents": list(refs), "assertions": list(assertions),
         "contextes": contextes or [{"id": RACINE, "sorte": "figuration"}]}
    if points:
        D["points"] = list(points)
    if alternatives:
        D["alternatives"] = list(alternatives)
    return J.lire_cas({"notation": "nr-1", "id": ident, "description": D, "definition": df,
                       "connaissances": {"version": "K-29-11", "entrees": list(K)}})


SRC = {"ressource": "test 29/11"}


def k_incompat(a, b, forme="type", indexation=("porteur", "contexte"), statut="attestee", ident=None):
    return {"entree": "incompatibilite", "id": ident or f"inc_{a}_{b}", "a": a, "b": b, "forme": forme,
            "indexation": list(indexation), "source": SRC, "statut": statut}


def k_incl(sous, sur, statut="attestee"):
    return {"entree": "inclusion", "id": f"incl_{sous}_{sur}", "sous": sous, "sur": sur, "source": SRC,
            "statut": statut}


def k_antonymie(a, b):
    return {"entree": "antonymie", "id": f"ant_{a}_{b}", "a": a, "b": b, "source": SRC}


def k_opposition(a, b):
    return {"entree": "opposition_typique", "id": f"opp_{a}_{b}", "a": a, "b": b, "source": SRC}


def k_distinction(c1, c2):
    return {"entree": "distinction", "id": f"dist_{c1}_{c2}", "cle1": c1, "cle2": c2, "source": SRC}


def nom_(x, cle):
    return atome("nom", x, valeur=cle)


# =============================================================================================================
# La lecture des résultats
# =============================================================================================================

def evaluer(c):
    defauts = formation.verifier(c)
    assert defauts == [], [str(d) for d in defauts]
    return I.evaluer(c)


def classe_unique(ev, ctx=RACINE):
    p = ev.profils[ctx]
    assert len(p.classes) == 1, [cl.statut for cl in p.classes]
    return p.classes[0]


def statut_local(c):
    return classe_unique(evaluer(c)).statut


def lignes_de(cl):
    return [l for b in cl.resultat.branches for l in b.lignes]


def valeur_ligne(c, sigma, ctx=RACINE, i=None, solution=False, w=None):
    """La ligne (déf. 2, § 3.6) de la substitution `sigma` ({variable: référent}) : val = (D⁺, D⁻) et les
    certifications. Calculée par `ligne`, indépendamment de ce que le résultat garde."""
    if i is None:
        Is = I.interpretations_admissibles(c)
        i = Is[0] if Is else {}
    D = I.resoudre_description(c.description, i)
    Dl = I.resoudre_definition(c.definition, i)
    base = I.Base(D, c.connaissances, w or {})
    sortes = dict(Dl.variables)
    sortes.update(I.sortes_de(Dl.suffisante))
    sortes.update(I.sortes_de(Dl.necessaire))
    s = {v: base.classe(r) for v, r in sigma.items()}
    return I.ligne(base, Dl, s, ctx, sortes, solution)


def _aplatir(o, vus=None):
    """Tous les objets atteignables depuis `o` (dataclasses, dictionnaires, suites, ensembles)."""
    vus = vus if vus is not None else set()
    if id(o) in vus:
        return
    vus.add(id(o))
    yield o
    if dataclasses.is_dataclass(o) and not isinstance(o, type):
        for f in dataclasses.fields(o):
            yield from _aplatir(getattr(o, f.name), vus)
    elif isinstance(o, dict):
        for k, v in o.items():
            yield from _aplatir(k, vus)
            yield from _aplatir(v, vus)
    elif isinstance(o, (list, tuple, set, frozenset)):
        for x in o:
            yield from _aplatir(x, vus)


def natures_dans(o):
    """Les natures des hypothèses atteignables depuis `o` (une entrée de réfutation locale, par exemple)."""
    return sorted(x.nature for x in _aplatir(o) if isinstance(x, Hypothese))


def contenus_dans(o):
    return sorted(x.contenu for x in _aplatir(o) if isinstance(x, Hypothese))


def _sources_locales(ev, ctx):
    s = ev.statuts[ctx]
    p = ev.profils[ctx]
    out = [s]
    for cl in p.classes:
        out += [cl, cl.resultat] + list(cl.resultat.branches)
    return out


def refutations_locales(ev, ctx=RACINE):
    """Les réfutations locales gardées (D1) : (trouvé, [entrées]). DOUTE-A : l'emplacement n'est pas fixé."""
    trouve, out, vus = False, [], set()
    for o in _sources_locales(ev, ctx):
        if hasattr(o, "refutations_locales"):
            trouve = True
            for e in getattr(o, "refutations_locales") or ():
                cle = (repr(sorted(sigma_de(e).items(), key=str)), tuple(contenus_dans(e)))  # une même réfutation vue de plusieurs endroits
                if cle not in vus:
                    vus.add(cle)
                    out.append(e)
    return trouve, out


def sigma_de(e) -> dict:
    """La σ d'une entrée de réfutation locale : le premier objet atteignable qui a une `sigma` (une ligne, une
    réfutation locale, un dictionnaire) ; l'entrée peut être enveloppée dans un couple (indice de classe, entrée)."""
    for o in _aplatir(e):
        s = o.get("sigma") if isinstance(o, dict) else getattr(o, "sigma", None)
        if s is not None:
            return dict(s)
    return {}


def lie(e, var, referent) -> bool:
    v = sigma_de(e).get(var)
    return v is not None and (referent in v if isinstance(v, (frozenset, set, tuple, list)) else v == referent)


def locales_sur(ev, var, referent, ctx=RACINE):
    trouve, ls = refutations_locales(ev, ctx)
    assert trouve, "aucun objet du profil ni du statut synthétique n'a d'attribut `refutations_locales` (D1)"
    return [e for e in ls if lie(e, var, referent)]


def champs_ecart(ev, ctx=RACINE):
    """DOUTE-B : les champs dont le nom contient « ecart », non vides, sur le statut, la classe, son résultat, ses
    branches."""
    out = []
    for o in _sources_locales(ev, ctx):
        if dataclasses.is_dataclass(o):
            for f in dataclasses.fields(o):
                if "ecart" in f.name and getattr(o, f.name):
                    out.append((type(o).__name__, f.name, getattr(o, f.name)))
        for nom in dir(o):
            if "ecart" in nom and not nom.startswith("_") and not callable(getattr(o, nom, None)):
                v = getattr(o, nom)
                if v and not any(x[1] == nom and x[0] == type(o).__name__ for x in out):
                    out.append((type(o).__name__, nom, v))
    return out


def toutes_les_familles(cl):
    """Tous les ensembles d'hypothèses que garde une classe : son résultat, ses branches, ses lignes."""
    out = []
    r = cl.resultat
    out += list(r.hypotheses) + list(getattr(r, "hyps_plus", ())) + list(getattr(r, "hyps_moins", ()))
    for b in r.branches:
        out += list(b.hyps_plus) + list(b.hyps_moins)
        for l in b.lignes:
            out += list(l.c_plus) + list(l.c_moins)
    return [frozenset(h) for h in out]


# =============================================================================================================
# D1. Une réfutation locale n'est jamais une réfutation globale (§ 3.13, D1)
# =============================================================================================================

def cas_negation_nommee(avec_aucun=False, concept_aucun="oc:ange", qualification_aucun=None, situation="s1"):
    """D : un homme `a` ; (selon le cas) « a n'est pas un ange » ou « aucun ange ». Δ : un ange (X)."""
    refs, asser = individus("a", situation=situation)
    if avec_aucun:
        asser.append(quant("aucun", "aucun", ("z", "individu"), [T("?z", concept_aucun)],
                           qualification=qualification_aucun))
    else:
        asser.append(nie("n1", [T("a", "oc:ange")]))
    return cas(refs, asser, definition([("X", "individu")], T("?X", "oc:ange")))


def test_D1_negation_d_un_referent_nomme_donne_N_et_une_refutation_locale_gardee():
    """D1 : « a n'est pas un ange », face à la définition existentielle « un ange », réfute la substitution X = a
    (valeur F, certifiée de l'auteur) : une réfutation locale. Le statut local n'est ni R ni R_H : la classe prend le
    statut de ses autres lignes, N ; la réfutation locale est gardée avec sa σ."""
    c = cas_negation_nommee()
    l = valeur_ligne(c, {"X": "a"})
    assert l.valeur == "F" and any(not h for h in l.c_moins)   # la réfutation de σ = {X: a} est certifiée
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert cl.statut == "N" and ev.principal.nom == "inconnue"
    assert ev.principal.niveaux == (0, 0)
    assert not ev.principal.refutation_fermee
    gardees = locales_sur(ev, "X", "a")
    assert len(gardees) >= 1


def test_D1_les_refutations_locales_sont_visibles_dans_le_profil_et_le_statut_synthetique():
    """D1, DOUTE-A et DOUTE-F : « le profil, les traces et la sortie les montrent ». Le profil (la classe, son
    résultat ou ses branches) et le statut synthétique portent la réfutation locale ; le NOM et les niveaux du statut
    synthétique ne changent pas (elles n'entrent pas dans le statut)."""
    ev = evaluer(cas_negation_nommee())
    p = ev.profils[RACINE]
    dans_profil = []
    for cl in p.classes:
        for o in [cl, cl.resultat] + list(cl.resultat.branches):
            dans_profil += list(getattr(o, "refutations_locales", ()) or ())
    assert any(lie(e, "X", "a") for e in dans_profil), "la réfutation locale n'est pas dans le profil"
    s = ev.principal
    assert hasattr(s, "refutations_locales"), "le statut synthétique n'a pas d'attribut `refutations_locales`"
    assert any(lie(e, "X", "a") for e in s.refutations_locales)
    assert (s.nom, s.niveaux) == ("inconnue", (0, 0))


def test_D1_la_refutation_locale_garde_ses_fondements():
    """D1 : « avec leur σ, leurs fondements et leurs hypothèses ». Une négation supposée (nature typique) d'un
    référent nommé : la réfutation est locale, de nature connaissance_typique, gardée avec cette hypothèse ; la classe
    est N (pas R_H)."""
    refs, asser = individus("a")
    asser.append(nie("n1", [T("a", "oc:ange")], qualification=supp(NAT_TYP, "h_neg")))
    c = cas(refs, asser, definition([("X", "individu")], T("?X", "oc:ange")))
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    gardees = locales_sur(ev, "X", "a")
    assert len(gardees) == 1
    assert NAT_TYP in natures_dans(gardees[0]) and "h_neg" in contenus_dans(gardees[0])


def test_D1_aucun_X_est_une_refutation_globale_cas_a():
    """D1 (a) : « aucun ange » est une proposition négative qui couvre le domaine de la requête : réfutation de σ
    vide, donc globale. Le statut local est R (écartée), `ecartee`, et `refutation_fermee` est vrai (le témoin du
    cas (a))."""
    c = cas_negation_nommee(avec_aucun=True)
    l = valeur_ligne(c, {})
    assert l.valeur == "F" and any(not h for h in l.c_moins)
    ev = evaluer(c)
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee"
    assert ev.principal.refutation_fermee


def test_D1_temoin_du_cas_a_n_est_pas_la_fermeture_declaree():
    """D1 : « `refutation_fermee` devient le témoin du cas (a) ; le cas (b) a son propre témoin, `fermeture_declaree` ».
    Pour « aucun ange » : `fermeture_declaree` existe et est faux (aucune quantification ne clôt un domaine)."""
    ev = evaluer(cas_negation_nommee(avec_aucun=True))
    assert hasattr(ev.principal, "fermeture_declaree"), "DOUTE-A : le statut synthétique n'a pas `fermeture_declaree`"
    assert not ev.principal.fermeture_declaree


def test_D1_aucun_autre_concept_ne_refute_rien():
    """D1 (a), négatif : « aucun lion » ne réfute pas « un ange » (rien ne se déduit du silence) : N, aucune
    réfutation, ni locale ni fermée."""
    c = cas_negation_nommee(avec_aucun=True, concept_aucun="oc:lion")
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not ev.principal.refutation_fermee
    assert valeur_ligne(c, {"X": "a"}).valeur == "N"


def test_D1_aucun_sous_hypothese_donne_R_H_cas_a():
    """D1 : « le statut local R, ou R_H, ne s'obtient que par une réfutation globale certifiée, sans hypothèse ou sous
    hypothèses ». Un « aucun ange » supposé (nature convention) : R_H, ecartee_sous_hypotheses, réfutation fermée."""
    c = cas_negation_nommee(avec_aucun=True, qualification_aucun=supp("convention", "h_aucun"))
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert cl.statut == "R_H" and ev.principal.nom == "ecartee_sous_hypotheses"
    assert ev.principal.refutation_fermee
    assert [h.nature for hs in cl.resultat.hypotheses for h in hs] == ["convention"]


def test_D1_aucun_plus_large_couvre_toute_la_condition_cas_limite_a():
    """D1 (a), limite : « ¬∃ couvrant toute la condition nécessaire ». « Aucun ange » réfute la conjonction « un ange
    ailé » sans liaison (RS 13 : un homomorphisme de ¬∃z. ange(z) dans la sélection) : réfutation de σ vide, R."""
    refs, asser = individus("a")
    asser.append(quant("aucun", "aucun", ("z", "individu"), [T("?z", "oc:ange")]))
    c = cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:ange"), Pr("?X", "oc:aile"))))
    assert valeur_ligne(c, {}).valeur == "F"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "R" and ev.principal.refutation_fermee


def test_D1_aucun_dans_un_contexte_non_figuratif_ne_refute_rien():
    """D1 (a), limite : « aucun ange » dit dans un contexte d'histoire (non figuratif) ne réfute pas la définition
    évaluée dans la figuration (T24, § 3.9 : seuls les contextes figuratifs comptent). Statut N."""
    refs, asser = individus("a")
    asser.append(quant("aucun", "aucun", ("z", "individu"), [T("?z", "oc:ange")],
                       qualification={"contexte": "h"}))
    ctxs = [{"id": RACINE, "sorte": "figuration"}, {"id": "h", "sorte": "histoire", "parent": RACINE}]
    c = cas(refs, asser, definition([("X", "individu")], T("?X", "oc:ange")), contextes=ctxs)
    assert evaluer(c).principal.nom == "inconnue"


# -- (b) la fermeture déclarée --------------------------------------------------------------------------------

def cas_seul(refute_p=True, refute_q=True, avec_seul=True):
    """D : p et q, deux hommes établis distincts ; « seul p est moine » (RS 10 : ¬moine(q)) ; p est moine, et p n'est
    pas saint. Δ : un moine saint. Chaque élément connu est réfuté : p par « pas saint », q par « seul p »."""
    refs, asser = individus("p", "q")
    asser.append(aff("dpq", atome("distinct", "p", "q")))
    asser.append(aff("mp", T("p", "oc:moine")))
    if refute_p:
        asser.append(nie("np", [Pr("p", "oc:saint")]))
    if avec_seul:
        asser.append(quant("seul", "seul", ("z", "individu"), [T("?z", "oc:moine")], membres=("p",)))
    elif refute_q:
        asser.append(nie("nq", [T("q", "oc:moine")]))
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:moine"), Pr("?X", "oc:saint"))))


def test_D1_seul_X_chaque_element_refute_donne_ecartee_cas_b():
    """D1 (b) : « seul p est moine » clôt le domaine ; p est réfuté (« pas saint ») et tout autre élément l'est par la
    quantification : réfutation globale par fermeture déclarée. Chaque substitution est F ; R, `ecartee`."""
    c = cas_seul()
    assert valeur_ligne(c, {"X": "p"}).valeur == "F" and valeur_ligne(c, {"X": "q"}).valeur == "F"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee"


def test_D1_temoin_du_cas_b_est_la_fermeture_declaree():
    """D1 : le cas (b) a son propre témoin : `fermeture_declaree` vrai, `refutation_fermee` faux (ce n'est pas le
    cas (a) : aucune réfutation de σ vide)."""
    s = evaluer(cas_seul()).principal
    assert hasattr(s, "fermeture_declaree"), "DOUTE-A : le statut synthétique n'a pas `fermeture_declaree`"
    assert s.fermeture_declaree and not s.refutation_fermee


def test_D1_seul_X_un_element_non_refute_donne_N():
    """D1 (b), négatif : « chaque élément de ce domaine clos est réfuté ». Si p n'est pas réfuté (rien ne dit qu'il n'est
    pas saint), la fermeture ne suffit pas : N, et q reste réfuté localement (X = q) sans être global."""
    c = cas_seul(refute_p=False)
    assert valeur_ligne(c, {"X": "p"}).valeur == "N"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not getattr(ev.principal, "fermeture_declaree", False)
    assert locales_sur(ev, "X", "q")


def test_D1_tous_les_referents_connus_refutes_sans_fermeture_donne_N():
    """D1 : « en monde ouvert, réfuter tous les référents connus ne suffit pas ». Les mêmes p et q, tous deux réfutés
    par des négations explicites, sans quantification qui clôt le domaine : N, `ecartee` jamais ; deux réfutations
    locales gardées."""
    c = cas_seul(avec_seul=False, refute_q=True)
    for r in ("p", "q"):
        assert valeur_ligne(c, {"X": r}).valeur == "F"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert locales_sur(ev, "X", "p") and locales_sur(ev, "X", "q")
    assert not getattr(ev.principal, "fermeture_declaree", False) and not ev.principal.refutation_fermee


def test_D1_la_situation_unique_ou_le_silence_n_est_pas_une_fermeture():
    """D1 : « la convention de la situation unique, ou le silence du texte, n'est pas une fermeture ». Deux hommes
    réfutés, tous deux dans la seule situation s1 : N. Même cas sans aucune situation : N."""
    for situation in ("s1", None):
        refs, asser = individus("p", "q", situation=situation)
        asser += [nie("np", [T("p", "oc:ange")]), nie("nq", [T("q", "oc:ange")])]
        c = cas(refs, asser, definition([("X", "individu")], T("?X", "oc:ange")))
        ev = evaluer(c)
        assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue", situation


def cas_exactement(n, refute_a=True, refute_b=True, avec_enonce=True):
    """D : deux anges a et b, distincts ; « exactement n anges » ; chacun n'est pas saint. Δ : un ange saint."""
    refs, asser = individus("a", "b", type="oc:ange")
    asser.append(aff("dab", atome("distinct", "a", "b")))
    if refute_a:
        asser.append(nie("na", [Pr("a", "oc:saint")]))
    if refute_b:
        asser.append(nie("nb", [Pr("b", "oc:saint")]))
    if avec_enonce:
        asser.append(quant("ex", "exactement", ("z", "individu"), [T("?z", "oc:ange")], n=n))
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:ange"), Pr("?X", "oc:saint"))))


def test_D1_exactement_deux_chaque_element_refute_donne_ecartee_cas_b():
    """D1 (b) : « exactement deux anges », les deux connus et distincts, chacun réfuté (« pas saint ») : le domaine
    clos est épuisé et réfuté. R, `ecartee`."""
    ev = evaluer(cas_exactement(2))
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee"


def test_D1_temoin_du_cas_b_exactement_est_la_fermeture_declaree():
    """D1 : même cas, le témoin du cas (b) : `fermeture_declaree` vrai, `refutation_fermee` faux."""
    s = evaluer(cas_exactement(2)).principal
    assert getattr(s, "fermeture_declaree", False) and not s.refutation_fermee


def test_D1_exactement_deux_un_element_non_refute_donne_N():
    """D1 (b), négatif : l'un des deux anges n'est pas réfuté : N."""
    ev = evaluer(cas_exactement(2, refute_b=False))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert locales_sur(ev, "X", "a")


def test_D1_exactement_deux_sans_l_enonce_donne_N():
    """D1 (b), négatif : sans l'énoncé « exactement deux », les deux anges réfutés ne ferment rien : N."""
    ev = evaluer(cas_exactement(2, avec_enonce=False))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"


def test_D1_exactement_trois_avec_deux_connus_refutes_donne_N():
    """D1 (b), limite : « exactement trois anges » mais deux seulement sont connus, tous deux réfutés : le domaine clos
    a un troisième élément, non réfuté (non connu) : N. Le domaine clos doit être entièrement réfuté."""
    ev = evaluer(cas_exactement(3))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"


# -- (b), la reconnaissance de la fermeture (§ 3.13, « La reconnaissance du cas (b) ») ---------------------------

K_LION_FELIN = [k_incl("oc:lion", "oc:felin")]


def cas_entrainement(R, TX, type_p, K=K_LION_FELIN):
    """D : un seul élément p, de type `type_p`, qui n'est pas saint ; « seul p est un R ». Δ : un TX saint. La fermeture
    demande T(X) ⊑ R : tout candidat possible pour X doit être dans le domaine clos."""
    refs, asser = individus("p", type=type_p)
    asser += [nie("np", [Pr("p", "oc:saint")]),
              quant("seul", "seul", ("z", "individu"), [T("?z", R)], membres=("p",))]
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", TX), Pr("?X", "oc:saint"))), K=K)


def test_D1b_seul_un_lion_ne_ferme_pas_les_felins():
    """D1 (b), le sens de l'entraînement, négatif : « seul p est un lion » clôt les lions, non les félins (T(X) = félin
    n'est pas ⊑ lion : un félin qui n'est pas un lion est un candidat possible). p est réfuté (« pas saint ») mais la
    fermeture n'est pas reconnue : N, réfutation locale gardée, `fermeture_declaree` faux."""
    c = cas_entrainement(R="oc:lion", TX="oc:felin", type_p="oc:lion")
    assert valeur_ligne(c, {"X": "p"}).valeur == "F"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not getattr(ev.principal, "fermeture_declaree", False)
    assert locales_sur(ev, "X", "p")


def test_D1b_seul_un_felin_ferme_les_lions():
    """D1 (b), le sens de l'entraînement, positif : « seul p est un félin » clôt les félins, donc les lions (T(X) = lion ⊑
    félin) : tout lion est p ; p est réfuté (« pas saint ») : R, `ecartee`, `fermeture_declaree` vrai,
    `refutation_fermee` faux."""
    c = cas_entrainement(R="oc:felin", TX="oc:lion", type_p="oc:felin")
    ev = evaluer(c)
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee"
    assert getattr(ev.principal, "fermeture_declaree", False) and not ev.principal.refutation_fermee


def test_D1b_seul_un_lion_ferme_les_lions_cas_limite_du_meme_type():
    """D1 (b), limite : T(X) = R (le même type, T ⊑ T) : la fermeture est reconnue : R."""
    ev = evaluer(cas_entrainement(R="oc:lion", TX="oc:lion", type_p="oc:lion"))
    assert classe_unique(ev).statut == "R" and getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_un_entrainement_par_une_inclusion_non_attestee_ne_ferme_rien():
    """D1 (b), limite (« dans le doute, rien n'est fermé » ; une inclusion non attestée ne fonde qu'une hypothèse,
    § 3.4) : « seul p est un félin », T(X) = lion, mais lion ⊑ félin n'est pas attesté : la classe n'est pas R sans
    hypothèse."""
    c = cas_entrainement(R="oc:felin", TX="oc:lion", type_p="oc:felin", K=[k_incl("oc:lion", "oc:felin", "non_attestee")])
    assert classe_unique(evaluer(c)).statut != "R"


def cas_portee(atomes_fn, quant_avec_portee=True, aucun_autre=False):
    """D : deux anges a et b, distincts, assis, aucun n'est ailé ; « exactement deux anges sont assis » (restriction :
    ange ; portée : assis) ou, avec `aucun_autre`, « aucun ange assis autre que a » (seul a est un ange assis). Δ :
    un ange, plus les atomes `atomes_fn`."""
    refs, asser = individus("a", "b", type="oc:ange") if not aucun_autre else individus("a", type="oc:ange")
    asser += [aff("sa", Pr("a", "oc:assis")), nie("na", [Pr("a", "oc:aile")])]
    if not aucun_autre:
        asser += [aff("dab", atome("distinct", "a", "b")), aff("sb", Pr("b", "oc:assis")),
                  nie("nb", [Pr("b", "oc:aile")])]
        asser.append(quant("ex", "exactement", ("z", "individu"), [T("?z", "oc:ange")],
                           portee=[Pr("?z", "oc:assis")] if quant_avec_portee else (), n=2))
    else:
        asser.append(quant("aa", "aucun", ("z", "individu"),
                           [T("?z", "oc:ange"), Pr("?z", "oc:assis"), atome("distinct", "?z", "a")]))
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:ange"), *atomes_fn())),
               K=[k_incl("oc:assis_sur_un_trone", "oc:assis")])


def test_D1b_exactement_deux_anges_assis_ne_ferme_pas_un_ange_aile():
    """D1 (b), la portée, négatif : « exactement deux anges sont assis » clôt les anges ASSIS, non les anges. Face à F_n
    « ange ailé » (rien n'y dit assis), un ange qui n'est pas assis est un candidat possible : les deux anges connus sont
    réfutés (« pas ailé »), la fermeture n'est pas reconnue : N."""
    c = cas_portee(lambda: [Pr("?X", "oc:aile")])
    assert valeur_ligne(c, {"X": "a"}).valeur == "F"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_exactement_deux_anges_assis_ferme_un_ange_assis_aile():
    """D1 (b), la portée, positif : face à « ange assis ailé », S(X) = assis est un atome de F_n : tout candidat est
    dans les anges assis, qui sont a et b, tous deux réfutés : R."""
    ev = evaluer(cas_portee(lambda: [Pr("?X", "oc:assis"), Pr("?X", "oc:aile")]))
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee"
    assert getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_la_portee_decoule_de_K_cas_limite():
    """D1 (b), limite : « S(X) est l'un des atomes de F_n, ou en découle par K ». F_n dit « assis sur un trône », qui
    entraîne assis (inclusion attestée de K) : la fermeture est reconnue : R."""
    ev = evaluer(cas_portee(lambda: [Pr("?X", "oc:assis_sur_un_trone"), Pr("?X", "oc:aile")]))
    assert classe_unique(ev).statut == "R"


def test_D1b_exactement_deux_anges_sans_portee_ferme_les_anges_cas_limite():
    """D1 (b), limite : sans portée, « exactement deux anges » clôt les anges : face à « ange ailé », R."""
    ev = evaluer(cas_portee(lambda: [Pr("?X", "oc:aile")], quant_avec_portee=False))
    assert classe_unique(ev).statut == "R"


def test_D1b_aucun_ange_autre_que_a_n_est_assis_ne_ferme_pas_un_ange_aile():
    """D1 (b), « aucun autre », négatif : « aucun ange autre que a n'est assis » clôt les anges assis ({a}) ; face à
    « ange ailé », un ange non assis reste possible : N (a est réfuté, localement)."""
    ev = evaluer(cas_portee(lambda: [Pr("?X", "oc:aile")], aucun_autre=True))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"


def test_D1b_aucun_ange_autre_que_a_n_est_assis_ferme_un_ange_assis_aile():
    """D1 (b), « aucun autre », positif : face à « ange assis ailé », le domaine clos est {a}, réfuté : R."""
    ev = evaluer(cas_portee(lambda: [Pr("?X", "oc:assis"), Pr("?X", "oc:aile")], aucun_autre=True))
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee"
    assert getattr(ev.principal, "fermeture_declaree", False)


def cas_situation(quant_situation, c_type, deux_situations=True):
    """D : a et b, deux anges distincts de la situation s1, non ailés ; c, de la situation s2 (type `c_type`), sur qui
    rien n'est dit ; « exactement deux anges » (dans `quant_situation`, ou partout si None). Δ : un ange ailé, sans
    contrainte de situation."""
    refs = [ref("s1", "situation")] + ([ref("s2", "situation")] if deux_situations else [])
    asser = []
    for r, t, s in (("a", "oc:ange", "s1"), ("b", "oc:ange", "s1")) + ((("c", c_type, "s2"),) if deux_situations else ()):
        refs.append(ref(r, "individu", s))
        asser.append(aff(f"i_{r}", T(r, t)))
    asser += [aff("dab", atome("distinct", "a", "b")), nie("na", [Pr("a", "oc:aile")]), nie("nb", [Pr("b", "oc:aile")])]
    q = quant("ex", "exactement", ("z", "individu"), [T("?z", "oc:ange")], n=2)
    if quant_situation:
        q["contenu"]["quantification"]["situation"] = quant_situation
    asser.append(q)
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:ange"), Pr("?X", "oc:aile"))))


def test_D1b_une_quantification_limitee_a_s1_ne_ferme_pas_un_domaine_qui_s_etend_a_s2():
    """D1 (b), la situation, négatif : « exactement deux anges dans s1 » ; un ange c est dans s2, non réfuté ; F_n ne confine
    pas X à une situation : le domaine de X s'étend à s2, que la quantification ne couvre pas : N."""
    c = cas_situation("s1", "oc:ange")
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert valeur_ligne(c, {"X": "c"}).valeur == "N"


def test_D1b_une_quantification_sur_toutes_les_situations_ferme():
    """D1 (b), la situation, positif : sans situation donnée, la quantification couvre toutes les situations de la
    description ; c (dans s2) n'est pas un ange : le domaine clos est {a, b}, réfutés : R."""
    ev = evaluer(cas_situation(None, "oc:homme"))
    assert classe_unique(ev).statut == "R" and getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_une_quantification_limitee_a_s1_ferme_quand_la_description_n_a_que_s1():
    """D1 (b), la situation, limite : la quantification limitée à s1 couvre « toutes les situations de la description » si
    la description n'a que s1 : R."""
    ev = evaluer(cas_situation("s1", "oc:homme", deux_situations=False))
    assert classe_unique(ev).statut == "R"


def cas_tous(n_anges=2, quantificateur="tous"):
    refs, asser = individus(*["a", "b"][:n_anges], type="oc:ange")
    for r in ["a", "b"][:n_anges]:
        asser += [aff(f"s{r}", Pr(r, "oc:assis")), nie(f"n{r}", [Pr(r, "oc:aile")])]
    if n_anges == 2:
        asser.append(aff("dab", atome("distinct", "a", "b")))
    if quantificateur == "tous":
        asser.append(quant("q", "tous", ("z", "individu"), [T("?z", "oc:ange")], portee=[Pr("?z", "oc:assis")]))
    else:
        asser.append(quant("q", "exactement", ("z", "individu"), [T("?z", "oc:ange")],
                           portee=[Pr("?z", "oc:assis")], n=n_anges))
    return cas(refs, asser, definition([("X", "individu")],
                                       et(T("?X", "oc:ange"), Pr("?X", "oc:assis"), Pr("?X", "oc:aile"))))


def test_D1b_tous_les_anges_sont_assis_ne_ferme_rien():
    """D1 (b) : « `tous R sont S` ne clôt pas l'ensemble des R, et ne ferme donc rien » : « tous les anges sont assis », deux
    anges connus assis et réfutés (« pas ailés ») : N."""
    ev = evaluer(cas_tous())
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_tous_n_est_pas_exactement_n_le_meme_cas_avec_exactement_ferme():
    """D1 (b), positif de contrôle : les mêmes données avec « exactement deux anges sont assis » ferment : R."""
    assert classe_unique(evaluer(cas_tous(quantificateur="exactement"))).statut == "R"


def test_D1b_tous_avec_un_seul_ange_connu_ne_ferme_pas_non_plus():
    """D1 (b), limite : « tous les anges sont assis » avec un seul ange connu, réfuté : N (la liste des éléments connus
    n'est pas le domaine)."""
    assert classe_unique(evaluer(cas_tous(n_anges=1))).statut == "N"


K_TYPES_INCOMPATIBLES = [k_incompat("oc:A", "oc:B")]


def cas_distincts_par_types(t1, t2, K, avec_distinct=False):
    """D : deux anges a et b ; a est de type t1, b de type t2 ; « exactement deux anges » ; ni l'un ni l'autre n'est ailé.
    Leur distinction ne vient que des types (incompatibles dans K), sauf `avec_distinct`."""
    refs, asser = individus("a", "b", type="oc:ange")
    asser += [aff("ta", T("a", t1)), aff("tb", T("b", t2)), nie("na", [Pr("a", "oc:aile")]),
              nie("nb", [Pr("b", "oc:aile")]),
              quant("ex", "exactement", ("z", "individu"), [T("?z", "oc:ange")], n=2)]
    if avec_distinct:
        asser.append(aff("dab", atome("distinct", "a", "b")))
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:ange"), Pr("?X", "oc:aile"))), K=K)


def test_D1b_deux_elements_distincts_par_des_types_incompatibles_attestes_ferment():
    """D1 (b) : « leur distinction vient de `distinct` ou de types incompatibles attestés ». a est un A, b un B, A et B
    incompatibles (attesté) : « exactement deux anges » est identifié : R."""
    ev = evaluer(cas_distincts_par_types("oc:A", "oc:B", K_TYPES_INCOMPATIBLES))
    assert classe_unique(ev).statut == "R" and getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_deux_elements_sans_distinction_ne_ferment_pas():
    """D1 (b), négatif : a est un A, b un A2, rien d'incompatible, aucun `distinct` : on ne sait pas qu'ils sont deux :
    N (« dans le doute, rien n'est fermé »)."""
    ev = evaluer(cas_distincts_par_types("oc:A", "oc:A2", K_TYPES_INCOMPATIBLES))
    assert classe_unique(ev).statut == "N"


def test_D1b_une_incompatibilite_non_attestee_ne_distingue_pas():
    """D1 (b), limite : les types incompatibles doivent l'être par une entrée attestée (§ 1.10) : non attestée, ils ne
    distinguent pas a et b : pas de R sans hypothèse."""
    ev = evaluer(cas_distincts_par_types("oc:A", "oc:B", [k_incompat("oc:A", "oc:B", statut="non_attestee")]))
    assert classe_unique(ev).statut != "R"


# -- 29/11 § 3.13, seconde revue : « tous » ne ferme jamais, le contexte des atomes, la portée exacte de D2 (ii) ----

def cas_tous_avec_membres(quantificateur, avec_q, q_type="oc:ange"):
    """D : deux anges a et b, distincts, assis, non ailés ; (avec_q) un troisième élément q, distinct de a et de b, de
    type `q_type`, sur qui rien n'est dit (non réfuté). Une quantification énumère les membres (a, b) : « tous les anges
    sont assis » (`tous`) ou « seuls a et b sont des anges » (`seul`). Δ : un ange assis ailé."""
    refs, asser = individus("a", "b", type="oc:ange")
    asser += [aff("dab", atome("distinct", "a", "b"))]
    for r in ("a", "b"):
        asser += [aff(f"s{r}", Pr(r, "oc:assis")), nie(f"n{r}", [Pr(r, "oc:aile")])]
    if avec_q:
        refs.append(ref("q", "individu", "s1"))
        asser += [aff("i_q", T("q", q_type)), aff("dqa", atome("distinct", "q", "a")),
                  aff("dqb", atome("distinct", "q", "b"))]
    if quantificateur == "tous":
        asser.append(quant("qt", "tous", ("z", "individu"), [T("?z", "oc:ange")], portee=[Pr("?z", "oc:assis")],
                           membres=("a", "b")))
    else:
        asser.append(quant("qt", "seul", ("z", "individu"), [T("?z", "oc:ange")], membres=("a", "b")))
    return cas(refs, asser, definition([("X", "individu")],
                                       et(T("?X", "oc:ange"), Pr("?X", "oc:assis"), Pr("?X", "oc:aile"))))


def test_D1b_tous_avec_membres_enumeres_ne_ferme_pas_meme_sans_element_inconnu():
    """29/11 § 3.13, « `tous` ne ferme jamais rien, même s'il énumère ses membres ». Positif de la règle : « tous les
    anges (a, b) sont assis », a et b réfutés, aucun autre élément connu : N, pas de fermeture déclarée."""
    ev = evaluer(cas_tous_avec_membres("tous", avec_q=False))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_tous_avec_membres_enumeres_un_ange_distinct_non_refute_donne_N():
    """29/11 § 3.13, négatif (la construction de la revue) : « tous les anges (a, b) sont assis », et un ange q, établi
    distinct de a et de b, que rien ne réfute : q reste un candidat possible : N (une fermeture reconnue à tort donnerait
    R). Les lignes de a et de b sont F, celle de q est N."""
    c = cas_tous_avec_membres("tous", avec_q=True)
    assert valeur_ligne(c, {"X": "a"}).valeur == "F" and valeur_ligne(c, {"X": "q"}).valeur == "N"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert not getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_seul_avec_les_memes_membres_ferme_encore_cas_limite():
    """29/11 § 3.13, limite : la même énumération par `seul` (« seuls a et b sont des anges ») ferme : un troisième élément
    q, distinct de a et de b et qui n'est pas un ange (RS 10 : ¬ange(q)), est réfuté ; a et b le sont : R."""
    ev = evaluer(cas_tous_avec_membres("seul", avec_q=True, q_type="oc:homme"))
    assert classe_unique(ev).statut == "R" and getattr(ev.principal, "fermeture_declaree", False)


def cas_contexte(quant_ctx, elements_ctx, avec_c=False, aile_ctx="v"):
    """D : un songe e (principal) ouvre la vision v. Deux anges a et b, distincts, dans `elements_ctx`, non ailés (dit
    dans v, ou dans le principal si `aile_ctx` est le principal) ; « exactement deux anges » dit dans `quant_ctx` ;
    (avec_c) un ange c dans v que rien ne réfute. Δ : un ange@v ailé@`aile_ctx` (les atomes de F_n sur X nomment leur
    contexte)."""
    ctxs = [{"id": RACINE, "sorte": "figuration"},
            {"id": "v", "sorte": "vision", "parent": RACINE, "ouvert_par": "e"}]
    refs = [ref("e", "changement", None, contexte=RACINE)]
    asser = [aff("i_e", T("e", "oc:songe"))]
    for r in ("a", "b"):
        refs.append(ref(r, "individu", None, contexte=elements_ctx))
        asser.append(aff(f"i_{r}", T(r, "oc:ange"), {"contexte": elements_ctx}))
        asser.append(nie(f"n{r}", [Pr(r, "oc:aile")], qualification={"contexte": aile_ctx}))
    asser.append(aff("dab", atome("distinct", "a", "b"), {"contexte": elements_ctx}))
    if avec_c:
        refs.append(ref("c", "individu", None, contexte="v"))
        asser.append(aff("i_c", T("c", "oc:ange"), {"contexte": "v"}))
    asser.append(quant("ex", "exactement", ("z", "individu"), [T("?z", "oc:ange")], n=2,
                       qualification={"contexte": quant_ctx}))
    F = et(atome("type", "?X", type="oc:ange", ctx="v"), atome("propriete", "?X", type="oc:aile", ctx=aile_ctx))
    return cas(refs, asser, definition([("X", "individu")], F), contextes=ctxs)


def test_D1b_la_quantification_dite_dans_le_contexte_des_atomes_ferme():
    """29/11 § 3.13, « elle couvre le contexte », positif : F_n nomme le contexte v pour ses atomes sur X ; la
    quantification « exactement deux anges » est dite dans v, où sont a et b, réfutés : R (ce n'est pas le contexte
    d'évaluation qui compte, c'est celui des atomes)."""
    c = cas_contexte("v", "v")
    assert valeur_ligne(c, {"X": "a"}).valeur == "F"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "R" and getattr(ev.principal, "fermeture_declaree", False)


def test_D1b_la_quantification_dite_dans_un_autre_contexte_ne_ferme_pas():
    """29/11 § 3.13, négatif : « exactement deux anges » est dit dans le principal (où sont a et b, réfutés dans v) ;
    F_n parle des anges de v, où un ange c n'est pas réfuté : la quantification ne couvre pas le contexte des atomes : N,
    même si elle est dite dans le contexte d'évaluation."""
    c = cas_contexte(RACINE, RACINE, avec_c=True)
    assert valeur_ligne(c, {"X": "c"}).valeur == "N"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"


def test_D1b_une_quantification_qui_ne_couvre_qu_un_des_contextes_des_atomes_ne_ferme_pas():
    """29/11 § 3.13, limite : « dite dans le contexte de CHACUN des atomes de F_n qui portent sur X ». F_n a un atome dans v
    (ange@v) et un atome dans le principal (ailé) ; la quantification, dite dans le principal (le contexte d'évaluation, où
    sont a et b, réfutés « pas ailés »), ne couvre pas v : N."""
    c = cas_contexte(RACINE, RACINE, aile_ctx=RACINE)
    assert valeur_ligne(c, {"X": "a"}).valeur == "F"
    assert classe_unique(evaluer(c)).statut == "N"


# -- D2 (ii) sur une proposition niée, et la contradiction déjà présente --------------------------------------------

K_FIG2 = [k_incl("oc:A", "oc:figure"), k_incl("oc:A2", "oc:figure")]


def cas_proposition_niee(supposes, nie_atomes=("oc:A", "oc:B"), suffisante=None):
    """D : s0 ; « s0 n'est pas à la fois A et B » (affirmé, une proposition niée) ; chaque (type, nature, contenu) de
    `supposes` est une assertion supposée type(s0, type). Δ : suffisante (par défaut « A et B »), nécessaire « une
    figure » (que rien ne réfute)."""
    refs, asser = individus("s0", type="oc:figure")
    asser.append(nie("ne", [T("s0", t) for t in nie_atomes]))
    for k, (t, nat, cont) in enumerate(supposes):
        asser.append(aff(f"x{k}", T("s0", t), supp(nat, cont)))
    F = suffisante or et(T("?X", "oc:A"), T("?X", "oc:B"))
    return cas(refs, asser, definition([("X", "individu")], F, necessaire=T("?X", "oc:figure")),
               K=K_FIG2 + [k_incl("oc:B", "oc:figure")])


def test_D2ii_une_proposition_niee_rend_incompatible_l_ensemble_qui_la_contredit():
    """29/11 § 3.13 (portée exacte de D2 (ii)) : « s n'est pas à la fois A et B » est affirmé ; h1 suppose A(s), h2 suppose
    B(s). Sous {h1, h2}, la proposition niée devient contradictoire (valeur B) : l'ensemble est écarté, l'écart est
    consigné. Aucun E_H sous {h1, h2}."""
    ev = evaluer(cas_proposition_niee([("oc:A", NAT_IDENT, "h1"), ("oc:B", NAT_TYP, "h2")]))
    _statut_hors(ev, ("E", "E_H", "ER_H", "R", "R_H"))
    assert not any({"h1", "h2"} <= {h.contenu for h in H} for H in _familles_de_la_classe(ev))
    assert _ecart_a_deux_hypotheses(ev), "l'écart de {h1, h2} n'est pas consigné"


def test_D2ii_une_proposition_niee_sur_d_autres_atomes_ne_rend_rien_incompatible():
    """D2 (ii), négatif : la proposition niée porte sur « A et C » ; {h1, h2} suppose A et B : rien n'est contredit : E_H sous
    {h1, h2}, aucun écart."""
    ev = evaluer(cas_proposition_niee([("oc:A", NAT_IDENT, "h1"), ("oc:B", NAT_TYP, "h2")],
                                      nie_atomes=("oc:A", "oc:C")))
    assert classe_unique(ev).statut == "E_H"
    assert any({"h1", "h2"} <= {h.contenu for h in H} for H in _familles_de_la_classe(ev))
    assert champs_ecart(ev) == []


def test_D2ii_une_proposition_niee_n_est_pas_contredite_par_un_seul_de_ses_atomes():
    """D2 (ii), limite : {h1} suppose seulement A(s) ; « pas à la fois A et B » n'est pas contredite par A seul : E_H sous
    {h1}, aucun écart (Δ : « un A »)."""
    ev = evaluer(cas_proposition_niee([("oc:A", NAT_IDENT, "h1")], suffisante=T("?X", "oc:A")))
    assert classe_unique(ev).statut == "E_H"
    assert any({h.contenu for h in H} == {"h1"} for H in _familles_de_la_classe(ev))
    assert champs_ecart(ev) == []


K_LION = [k_incl("oc:lion", "oc:figure"),
          {"entree": "regle", "id": "r_crin", "sorte": "consequence_conditionnelle", "variables": [["x", "individu"]],
           "premisse": [T("?x", "oc:lion")], "conclusion": [Pr("?x", "oc:criniere")], "source": SRC,
           "statut": "attestee"}]


def cas_contradiction(preexistante, ailleurs=False, avec_regle=True):
    """D : s ; h suppose lion(s) ; (avec_regle) K : lion ⇒ crinière (une conséquence conditionnelle : sans contraposition,
    pour que la négation de la crinière ne réfute pas « lion »). Δ : un lion. La description dit ¬crinière(s) ; si
    `preexistante`, elle dit aussi crinière(s) : la contradiction est dans la description, sans hypothèse. `ailleurs` :
    la contradiction préexistante porte sur un autre référent t."""
    refs, asser = individus("s", type="oc:figure")
    asser.append(aff("hl", T("s", "oc:lion"), supp(NAT_IDENT, "h")))
    cible = "s"
    if ailleurs:
        refs.append(ref("t", "individu", "s1"))
        asser.append(aff("i_t", T("t", "oc:figure")))
        cible = "t"
    if preexistante:
        asser.append(aff("crin", Pr(cible, "oc:criniere")))
    if not ailleurs:
        asser.append(nie("ncrin", [Pr("s", "oc:criniere")]))
    else:
        asser.append(nie("ncrin", [Pr("t", "oc:criniere")]))
    return cas(refs, asser, definition([("X", "individu")], T("?X", "oc:lion")),
               K=K_LION if avec_regle else K_LION[:1])


def test_D2ii_une_contradiction_deja_presente_sans_hypothese_ne_rend_pas_incompatible():
    """29/11 § 3.13 : « une contradiction déjà présente sans hypothèse ne rend aucun ensemble incompatible ». crinière(s) et
    ¬crinière(s) sont dits par l'auteur ; h suppose lion(s) ; K : lion ⇒ crinière ; Δ : un lion. {h} n'ajoute aucune
    contradiction nouvelle : E_H sous {h}, aucun écart."""
    ev = evaluer(cas_contradiction(preexistante=True))
    assert classe_unique(ev).statut == "E_H"
    assert any({h.contenu for h in H} == {"h"} for H in _familles_de_la_classe(ev))
    assert champs_ecart(ev) == []


def test_D2ii_une_contradiction_que_l_hypothese_introduit_rend_l_ensemble_incompatible():
    """29/11 § 3.13, négatif : sans « crinière(s) » dit sans hypothèse, c'est h (lion ⇒ crinière) qui rend contradictoire
    ¬crinière(s) : {h} est écarté et l'écart consigné, aucun E_H."""
    ev = evaluer(cas_contradiction(preexistante=False))
    _statut_hors(ev, ("E", "E_H", "ER_H"))
    assert not any("h" in {x.contenu for x in H} for H in _familles_de_la_classe(ev))
    assert any("h" in contenus_dans(v) for (_, _, v) in champs_ecart(ev)), "l'écart de {h} n'est pas consigné"


def test_D2ii_une_contradiction_preexistante_ailleurs_ne_rend_pas_incompatible_cas_limite():
    """29/11 § 3.13, limite : la contradiction préexistante porte sur un autre référent (t) ; h suppose lion(s) sans rien
    contredire de s : E_H sous {h}, aucun écart."""
    ev = evaluer(cas_contradiction(preexistante=True, ailleurs=True, avec_regle=False))
    assert classe_unique(ev).statut == "E_H"
    assert champs_ecart(ev) == []


# -- ER_H : le côté négatif --------------------------------------------------------------------------------

K_AB = [k_incompat("oc:A", "oc:B")]


def cas_figure_double(negatif_global):
    """D : une figure s0, supposée de type A (identification) ; le côté négatif est, soit le type B supposé (typique)
    que K déclare incompatible avec A (une réfutation locale : elle porte sur s0), soit « aucun A » supposé (typique),
    une proposition négative qui couvre le domaine (globale). Δ : un A."""
    refs, asser = individus("s0", type="oc:figure")
    asser.append(aff("hA", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")))
    if negatif_global:
        asser.append(nie("hN", [T("?z", "oc:A")], locales=[("z", "individu")], qualification=supp(NAT_TYP, "h_N")))
    else:
        asser.append(aff("hB", T("s0", "oc:B"), supp(NAT_TYP, "h_B")))
    return cas(refs, asser, definition([("X", "individu")], T("?X", "oc:A")), K=K_AB)


def test_D1_cote_negatif_ER_H_avec_une_refutation_locale_donne_E_H():
    """D1 : « le côté négatif d'ER_H obéit à la même règle. ER_H demande une réfutation globale sous H₂. Sinon la
    classe est E_H, et la réfutation locale sous H₂ reste attachée à sa σ et à ses conditions. » Ici la réfutation
    sous H₂ (B supposé, incompatible avec A) ne porte que sur s0 : E_H, hyps_plus = {identification}, aucune famille
    négative ; la réfutation locale est attachée, avec sa nature connaissance_typique."""
    c = cas_figure_double(negatif_global=False)
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert cl.statut == "E_H"
    b = cl.resultat.branches[0]
    assert sorted(tuple(sorted(h.nature for h in H)) for H in b.hyps_plus) == [(NAT_IDENT,)]
    assert not b.hyps_moins
    assert ev.principal.nom == "etablie_sous_hypotheses" and ev.principal.niveaux == (2, 0)
    gardees = locales_sur(ev, "X", "s0")
    assert len(gardees) == 1
    assert NAT_TYP in natures_dans(gardees[0]) and "h_B" in contenus_dans(gardees[0])


def test_D1_cote_negatif_ER_H_avec_une_refutation_globale_reste_ER_H():
    """D1, positif de la règle : « aucun A » supposé (typique) est une réfutation globale sous H₂ ; la même σ est
    certifiée positive sous H₁ (identification) : ER_H, hyps_plus {identification}, hyps_moins {typique}, divergent
    (2, 2) (§ 3.7 L22, § 3.10)."""
    ev = evaluer(cas_figure_double(negatif_global=True))
    cl = classe_unique(ev)
    assert cl.statut == "ER_H"
    b = cl.resultat.branches[0]
    assert sorted(tuple(sorted(h.nature for h in H)) for H in b.hyps_plus) == [(NAT_IDENT,)]
    assert sorted(tuple(sorted(h.nature for h in H)) for H in b.hyps_moins) == [(NAT_TYP,)]
    assert (ev.principal.nom, ev.principal.niveaux) == ("divergent", (2, 2))


def test_D1_cote_negatif_ER_H_sans_negatif_reste_E_H():
    """D1, limite : sans côté négatif du tout (A supposé seul), E_H, sans aucune réfutation locale gardée."""
    refs, asser = individus("s0", type="oc:figure")
    asser.append(aff("hA", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")))
    ev = evaluer(cas(refs, asser, definition([("X", "individu")], T("?X", "oc:A")), K=K_AB))
    assert classe_unique(ev).statut == "E_H"
    assert locales_sur(ev, "X", "s0") == []


# =============================================================================================================
# D2. La compatibilité des hypothèses réunies, et la certification distinguée de la dérivation
# =============================================================================================================

K_ID = [k_incompat("oc:A", "oc:B"), k_incl("oc:A", "oc:U"), k_incl("oc:B", "oc:U"), k_incl("oc:A2", "oc:U")]
ALT = [{"id": "alt", "branches": [["alt_a"], ["alt_b"]]}]


def cas_deux_branches(assertion_a, assertion_b, F=None, K=K_ID, extra=()):
    """D : une figure s0 ; une alternative de l'auteur à deux branches, chacune une assertion supposée. Δ : un U (A, B
    et A2 sont des U). La valeur de chaque branche est E_H sous son hypothèse ; la valeur sous i est leur consensus
    (§ 3.8) : les hypothèses réunies d'une branche à l'autre (D2)."""
    refs, asser = individus("s0", type="oc:figure")
    asser += [dict(assertion_a, id="alt_a"), dict(assertion_b, id="alt_b")] + list(extra)
    return cas(refs, asser, definition([("X", "individu")], F or T("?X", "oc:U")), K=K, alternatives=ALT)


def _cote_positif_vaut(statut):
    return statut in ("E", "E_H", "ER_H")


def test_D2_deux_identifications_incompatibles_reunies_par_le_consensus_sont_ecartees():
    """D2 (ii) : une branche suppose que s0 est un A (identification), l'autre que s0 est un B (identification) ; K
    déclare A et B incompatibles. Chaque branche est E_H sous son hypothèse. La réunion {h_A, h_B}, ajoutée à la base,
    rend contradictoire un atome supposé : écartée. Toutes les réunions du côté positif le sont : le côté ne vaut pas
    (DOUTE-C : ni E, ni E_H, ni ER_H). Aucune famille ne contient les deux hypothèses."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          aff("x", T("s0", "oc:B"), supp(NAT_IDENT, "h_B")))
    ev = evaluer(c)
    cl = classe_unique(ev)
    # chaque branche, prise seule, est certifiée sous sa propre hypothèse
    assert [b.statut for b in cl.resultat.branches] == ["E_H", "E_H"]
    assert not _cote_positif_vaut(cl.statut), cl.statut
    assert ev.principal.nom not in ("etablie", "etablie_sous_hypotheses", "divergent")
    for H in toutes_les_familles(cl):
        assert not {"h_A", "h_B"} <= {h.contenu for h in H}, H


def test_D2_deux_identifications_compatibles_reunies_sont_gardees():
    """D2, négatif : si les deux identifications sont compatibles (s0 est un A dans une branche, un A2 dans l'autre ; K ne
    déclare rien d'incompatible entre A et A2), la réunion est admise : E_H, un ensemble {h_A, h_A2}."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          aff("x", T("s0", "oc:A2"), supp(NAT_IDENT, "h_A2")))
    cl = classe_unique(evaluer(c))
    assert cl.statut == "E_H"
    assert [sorted(h.contenu for h in H) for H in cl.resultat.branches[0].hyps_plus] == [["h_A"]]
    assert [sorted(h.contenu for h in H) for H in cl.resultat.hypotheses] == [["h_A", "h_A2"]]


def test_D2_incompatibilite_non_attestee_ne_rend_pas_incompatible():
    """D2, limite : une incompatibilité non attestée de K ne fonde qu'une hypothèse, non un appui négatif sans
    hypothèse (§ 1.10) : elle ne rend pas contradictoire un atome supposé (valeur B). Les deux branches A et B,
    avec K « incompatible » non attesté, gardent une réunion : le côté positif vaut sous l'hypothèse B-A."""
    K = [k_incompat("oc:A", "oc:B", statut="non_attestee")] + K_ID[1:]
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          aff("x", T("s0", "oc:B"), supp(NAT_IDENT, "h_B")), K=K)
    cl = classe_unique(evaluer(c))
    assert _cote_positif_vaut(cl.statut), cl.statut


def test_D2_deux_sens_d_une_meme_occurrence_sont_ecartes():
    """D2 (i), DOUTE-D : deux sens d'une même occurrence (le référent s0) supposés par deux branches, concepts que K
    dit incompatibles (deux sens du même mot) : la réunion donne deux valeurs à la même occurrence : écartée. Même
    forme que les identifications, d'autre nature (convention)."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp("convention", "sens_A")),
                          aff("x", T("s0", "oc:B"), supp("convention", "sens_B")))
    cl = classe_unique(evaluer(c))
    assert not _cote_positif_vaut(cl.statut), cl.statut
    for H in toutes_les_familles(cl):
        assert not {"sens_A", "sens_B"} <= {h.contenu for h in H}, H


def cas_ancrages_supposes(a, b):
    """D : un événement e ; une alternative de l'auteur dont chaque branche suppose un ancrage d'e. Δ : un événement
    frapper dont l'ancrage est a ou b."""
    refs, asser = individus("e", type="oc:frapper", sorte="changement")
    asser += [dict(aff("x", anc("e", a), supp("convention", f"anc_{a}")), id="alt_a"),
              dict(aff("x", anc("e", b), supp("convention", f"anc_{b}")), id="alt_b")]
    F = et(T("?S", "oc:frapper"), ou(anc("?S", a), anc("?S", b)))
    return cas(refs, asser, definition([("S", "changement")], F), alternatives=ALT)


def test_D2_deux_ancrages_supposes_d_une_meme_eventualite_sont_ecartes():
    """D2 (i), cas pur : deux ancrages différents d'une même éventualité ne se réunissent pas (D3 : RS 6 reste la
    contrainte de cohérence : « deux ancrages à une même éventualité »). Chaque branche est E_H seule ; le côté
    positif du consensus ne vaut pas."""
    cl = classe_unique(evaluer(cas_ancrages_supposes(EN_COURS, PROJETE)))
    assert [b.statut for b in cl.resultat.branches] == ["E_H", "E_H"]
    assert not _cote_positif_vaut(cl.statut), cl.statut
    for H in toutes_les_familles(cl):
        assert not {f"anc_{EN_COURS}", f"anc_{PROJETE}"} <= {h.contenu for h in H}, H


def test_D2_deux_fois_le_meme_ancrage_se_reunissent():
    """D2 (i), négatif et limite : deux hypothèses de même valeur ne donnent pas deux valeurs différentes : la
    réunion est admise (même ancrage supposé dans les deux branches, par deux hypothèses distinctes)."""
    refs, asser = individus("e", type="oc:frapper", sorte="changement")
    asser += [dict(aff("x", anc("e", EN_COURS), supp("convention", "h1")), id="alt_a"),
              dict(aff("x", anc("e", EN_COURS), supp("convention", "h2")), id="alt_b")]
    c = cas(refs, asser, definition([("S", "changement")], et(T("?S", "oc:frapper"), anc("?S", EN_COURS))),
            alternatives=ALT)
    cl = classe_unique(evaluer(c))
    assert cl.statut == "E_H"
    assert [sorted(h.contenu for h in H) for H in cl.resultat.hypotheses] == [["h1", "h2"]]


F_A_OU_NON_A = et(T("?X", "oc:figure"), ou(T("?X", "oc:A"), non(T("?X", "oc:A"))))


def test_D2_une_hypothese_et_sa_negation_reunies_par_le_consensus_sont_ecartees():
    """D2 (iii) : une branche suppose type(s0, A), l'autre suppose sa négation ; Δ : « une figure qui est A ou n'est pas
    A ». Chaque branche est certifiée sous son hypothèse ; la réunion suppose une assertion et sa négation : écartée,
    le côté positif ne vaut pas (DOUTE-C)."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          nie("x", [T("s0", "oc:A")], qualification=supp(NAT_IDENT, "h_nonA")),
                          F=F_A_OU_NON_A, K=[])
    cl = classe_unique(evaluer(c))
    assert [b.statut for b in cl.resultat.branches] == ["E_H", "E_H"]
    assert not _cote_positif_vaut(cl.statut), cl.statut
    for H in toutes_les_familles(cl):
        assert not {"h_A", "h_nonA"} <= {h.contenu for h in H}, H


def test_D2_une_hypothese_et_une_autre_hypothese_independante_se_reunissent():
    """D2 (iii), négatif : la négation d'un autre atome n'est pas la négation de l'hypothèse : « s0 est un A » dans
    une branche, « s0 n'est pas un A2 » dans l'autre : compatibles (K ne dit rien) ; E_H, réunion {h_A, h_nonA2}."""
    F = et(T("?X", "oc:figure"), ou(T("?X", "oc:A"), non(T("?X", "oc:A2"))))
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          nie("x", [T("s0", "oc:A2")], qualification=supp(NAT_IDENT, "h_nonA2")), F=F, K=[])
    cl = classe_unique(evaluer(c))
    assert cl.statut == "E_H"
    assert [sorted(h.contenu for h in H) for H in cl.resultat.hypotheses] == [["h_A", "h_nonA2"]]


def test_D2_l_ecart_est_consigne():
    """D2 : « une réunion incompatible est écartée, et l'écart est consigné ». DOUTE-B : un champ dont le nom contient
    « ecart », non vide, sur le statut, la classe, son résultat ou ses branches, nomme les deux hypothèses."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          aff("x", T("s0", "oc:B"), supp(NAT_IDENT, "h_B")))
    ev = evaluer(c)
    champs = champs_ecart(ev)
    assert champs, "aucun champ « ecart… » non vide : l'écart n'est pas consigné"
    contenus = {x for (_, _, v) in champs for x in contenus_dans(v)}
    assert {"h_A", "h_B"} <= contenus, champs


def test_D2_sans_ecart_rien_n_est_consigne():
    """D2, négatif : une réunion compatible n'est pas écartée ; aucun écart consigné."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          aff("x", T("s0", "oc:A2"), supp(NAT_IDENT, "h_A2")))
    assert champs_ecart(evaluer(c)) == []


def test_D2_les_appuis_positifs_et_negatifs_sont_tous_conserves():
    """D2 : « les appuis positifs et négatifs, leurs substitutions et leurs conditions respectives sont tous conservés ».
    La figure à la fois A (H₁) et B (H₂), A et B incompatibles, Δ un A : ER_H garde la σ unique avec ses deux
    conditions (C⁺ = {H₁}, C⁻ = {H₂}) : la réunion H₁ ∪ H₂ n'est jamais formée, et le résultat n'est pas écarté."""
    refs, asser = individus("s0", type="oc:figure")
    asser += [aff("hA", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")), aff("hB", T("s0", "oc:B"), supp(NAT_TYP, "h_B"))]
    l = valeur_ligne(cas(refs, asser, definition([("X", "individu")], T("?X", "oc:A")), K=K_AB), {"X": "s0"},
                     solution=True)
    assert [sorted(h.contenu for h in H) for H in l.c_plus] == [["h_A"]]
    assert [sorted(h.contenu for h in H) for H in l.c_moins] == [["h_B"]]


# -- la certification de bout en bout se distingue de la présence d'une dérivation --------------------------------

def test_D2_une_derivation_non_certifiable_n_est_jamais_rapportee_certifiee():
    """D2 : « D⁺ dit qu'une dérivation existe ; C⁺ dit qu'elle est certifiée (déf. 2) ; la sortie dit les deux,
    séparément, pour chaque solution ». Un appui d'une source citée seulement : D⁺ vrai, C⁺ vide ; statut NC+ et
    `non_certifiee` : jamais E, jamais `etablie`."""
    refs, asser = individus("a")
    asser.append(aff("c1", T("a", "oc:ange"), {"enonciateur": "cite:X"}))
    c = cas(refs, asser, definition([("X", "individu")], T("?X", "oc:ange")))
    l = valeur_ligne(c, {"X": "a"}, solution=True)
    assert l.d_plus is True and not l.c_plus       # la dérivation existe, elle n'est pas certifiée
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert cl.statut == "NC+" and ev.principal.nom == "non_certifiee" and ev.principal.signe == "+"
    assert all(not l.c_plus for l in lignes_de(cl))


def test_D2_une_derivation_certifiee_est_rapportee_avec_les_deux_signes_de_la_sortie():
    """D2, positif : la même description dite par l'auteur : D⁺ vrai et C⁺ = {∅} : E, `etablie`. La sortie dit D⁺ et C⁺
    séparément (deux champs distincts d'une ligne)."""
    refs, asser = individus("a")
    asser.append(aff("c1", T("a", "oc:ange")))
    c = cas(refs, asser, definition([("X", "individu")], T("?X", "oc:ange")))
    l = valeur_ligne(c, {"X": "a"}, solution=True)
    assert l.d_plus is True and [sorted(h) for h in l.c_plus] == [[]]
    ev = evaluer(c)
    assert classe_unique(ev).statut == "E" and ev.principal.nom == "etablie"


def test_D2_derivation_sous_hypotheses_incompatibles_n_est_pas_rapportee_certifiee():
    """D2, limite : une dérivation (D⁺ sous hypothèses, branche par branche) dont les hypothèses réunies sont
    incompatibles n'est pas certifiable : ni le résultat de la classe, ni le statut synthétique, ni les hypothèses qu'il
    cite ne la rapportent certifiée avec la réunion ; chaque branche, seule, reste certifiée sous sa propre hypothèse
    (la dérivation de chaque branche existe, et sa certification est sa propre ligne)."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                          aff("x", T("s0", "oc:B"), supp(NAT_IDENT, "h_B")))
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert not _cote_positif_vaut(cl.statut) and ev.principal.nom not in ("etablie", "etablie_sous_hypotheses")
    assert not {"h_A", "h_B"} <= {h.contenu for (_, h) in ev.principal.hypotheses}
    for b in cl.resultat.branches:
        assert b.statut == "E_H" and len({h.contenu for H in b.hyps_plus for h in H}) == 1


# -- D2 (ii) sur tout ensemble retenu, et l'identité d'une hypothèse (§ 3.13, « Les choix de l'implémentation ») ----

def _familles_de_la_classe(ev):
    return [H for cl in ev.profils[RACINE].classes for H in toutes_les_familles(cl)]


def _ecart_a_deux_hypotheses(ev):
    """DOUTE-B : un écart consigné dont la réunion écartée a (au moins) deux hypothèses distinctes."""
    for (_, _, v) in champs_ecart(ev):
        for x in _aplatir(v):
            if isinstance(x, frozenset) and len(x) >= 2 and all(isinstance(y, Hypothese) for y in x):
                return True
    return False


K_FIG = [k_incompat("oc:A", "oc:B"), k_incl("oc:A", "oc:figure"), k_incl("oc:A2", "oc:figure")]


def cas_ensemble_unique(h1, h2, B="oc:B"):
    """D : une figure s0 ; h1 suppose type(s0, A), h2 suppose type(s0, B). Δ : suffisante « A et B », nécessaire « une
    figure » (que ni A ni B ne réfutent). Le seul ensemble qui certifie la solution est {h1, h2}."""
    refs, asser = individus("s0", type="oc:figure")
    asser += [aff("x1", T("s0", "oc:A"), supp(*h1)), aff("x2", T("s0", B), supp(*h2))]
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:A"), T("?X", B)),
                                       necessaire=T("?X", "oc:figure")), K=K_FIG)


def _statut_hors(ev, interdits):
    cl = classe_unique(ev)
    assert cl.statut not in interdits, (cl.statut, sorted(map(str, _familles_de_la_classe(ev))))


def test_D2ii_un_ensemble_unique_incompatible_est_ecarte_et_consigne():
    """D2 (ii), ensemble unique : h1 suppose type(s, A), h2 suppose type(s, B), A et B incompatibles dans K. La solution
    « A et B » n'est dérivée que sous {h1, h2}, qui rend contradictoire un atome supposé : cet ensemble est écarté. Aucun
    E_H ni R_H sous {h1, h2} ; l'écart est consigné."""
    ev = evaluer(cas_ensemble_unique((NAT_IDENT, "h1"), (NAT_TYP, "h2")))
    _statut_hors(ev, ("E", "E_H", "ER_H", "R", "R_H"))
    assert not any({"h1", "h2"} <= {h.contenu for h in H} for H in _familles_de_la_classe(ev))
    assert _ecart_a_deux_hypotheses(ev), "l'écart de {h1, h2} n'est pas consigné"


def test_D2ii_un_ensemble_unique_compatible_est_garde():
    """D2 (ii), négatif : les mêmes hypothèses, avec un type B' compatible (rien d'incompatible dans K) : {h1, h2} est
    retenu : E_H, aucun écart consigné."""
    ev = evaluer(cas_ensemble_unique((NAT_IDENT, "h1"), (NAT_TYP, "h2"), B="oc:A2"))
    cl = classe_unique(ev)
    assert cl.statut == "E_H"
    assert any({"h1", "h2"} <= {h.contenu for h in H} for H in _familles_de_la_classe(ev))
    assert champs_ecart(ev) == []


K_NICHE = K_FIG + [{"entree": "regle", "id": "r_P", "sorte": "implication", "variables": [["x", "individu"]],
                    "premisse": [T("?x", "oc:A"), T("?x", "oc:B")], "conclusion": [Pr("?x", "oc:P")],
                    "source": SRC, "statut": "attestee"}]


def cas_ensembles_inclus(B="oc:B"):
    """D : s0, h1 suppose A, h2 suppose B ; K : A et B ⇒ P (la règle). Δ : suffisante « A et P », nécessaire « une
    figure ». « A » est appuyé sous {h1}, « P » sous {h1, h2} : la réunion est {h1, h2}, où {h1} est inclus dans {h1, h2}."""
    refs, asser = individus("s0", type="oc:figure")
    asser += [aff("x1", T("s0", "oc:A"), supp(NAT_IDENT, "h1")), aff("x2", T("s0", B), supp(NAT_TYP, "h2"))]
    K = list(K_NICHE)
    K[-1] = dict(K[-1], premisse=[T("?x", "oc:A"), T("?x", B)])
    return cas(refs, asser, definition([("X", "individu")], et(T("?X", "oc:A"), Pr("?X", "oc:P")),
                                       necessaire=T("?X", "oc:figure")), K=K)


def test_D2ii_deux_ensembles_dont_l_un_inclut_l_autre_sont_aussi_verifies():
    """D2 (ii), ensembles inclus : « D2 (ii) s'applique à tout ensemble d'hypothèses retenu, qu'il soit seul ou qu'il résulte
    d'une réunion, même si l'un des ensembles réunis contient l'autre ». {h1} (pour A) et {h1, h2} (pour P) se réunissent en
    {h1, h2}, incompatible (A, B incompatibles) : écarté et consigné, aucun E_H."""
    ev = evaluer(cas_ensembles_inclus())
    _statut_hors(ev, ("E", "E_H", "ER_H", "R", "R_H"))
    assert _ecart_a_deux_hypotheses(ev)


def test_D2ii_ensembles_inclus_compatibles_sont_gardes():
    """D2 (ii), négatif et limite : si B est remplacé par A2 (compatible avec A), la réunion {h1, h2} est retenue : E_H."""
    ev = evaluer(cas_ensembles_inclus(B="oc:A2"))
    assert classe_unique(ev).statut == "E_H"
    assert any({"h1", "h2"} <= {h.contenu for h in H} for H in _familles_de_la_classe(ev))


def cas_seul_contre_la_base(avec_b_affirme):
    """D : s0 ; h1 suppose type(s0, A) ; la base affirme (ou non) « s0 est un B », donc ¬A(s0) sans hypothèse (K). Δ :
    suffisante « un A », nécessaire « une figure » (que rien ne réfute)."""
    refs, asser = individus("s0", type="oc:figure")
    asser.append(aff("x1", T("s0", "oc:A"), supp(NAT_IDENT, "h1")))
    if avec_b_affirme:
        asser.append(aff("b", T("s0", "oc:B")))
    return cas(refs, asser, definition([("X", "individu")], T("?X", "oc:A"), necessaire=T("?X", "oc:figure")), K=K_FIG)


def test_D2ii_un_ensemble_incompatible_avec_la_base_a_lui_seul_est_ecarte():
    """D2 (ii), un seul ensemble : « un ensemble incompatible avec la base, à lui seul, est écarté ». {h1} suppose A(s0) ;
    la base affirme B(s0), donc ¬A(s0) : l'atome supposé devient contradictoire (valeur B). Aucun E_H sous {h1} ; l'écart
    est consigné."""
    ev = evaluer(cas_seul_contre_la_base(True))
    _statut_hors(ev, ("E", "E_H", "ER_H"))
    assert not any("h1" in {h.contenu for h in H} for H in _familles_de_la_classe(ev))
    assert any("h1" in contenus_dans(v) for (_, _, v) in champs_ecart(ev)), "l'écart de {h1} n'est pas consigné"


def test_D2ii_un_ensemble_compatible_avec_la_base_est_garde():
    """D2 (ii), négatif : sans « s0 est un B » dans la base, {h1} est compatible : E_H sous {h1}, aucun écart."""
    ev = evaluer(cas_seul_contre_la_base(False))
    assert classe_unique(ev).statut == "E_H"
    assert any({h.contenu for h in H} == {"h1"} for H in _familles_de_la_classe(ev))
    assert champs_ecart(ev) == []


MEME_NATURE = (NAT_IDENT, "h")


def test_D2_identite_deux_hypotheses_de_meme_nature_et_contenu_mais_d_assertions_differentes_ne_se_confondent_pas():
    """§ 3.13 : « l'identité d'une hypothèse est le triplet (nature, contenu, assertion supposée) ». h1 et h2 ont la même
    nature et le même contenu, mais supposent type(s, A) et type(s, B), incompatibles : deux hypothèses distinctes. Leur
    réunion est écartée et consignée (comme avec des contenus différents) ; elles ne se fondent pas en une seule."""
    ev = evaluer(cas_ensemble_unique(MEME_NATURE, MEME_NATURE))
    _statut_hors(ev, ("E", "E_H", "ER_H", "R", "R_H"))
    assert _ecart_a_deux_hypotheses(ev), "la réunion de deux hypothèses de même nature et de même contenu s'est confondue"


def test_D2_identite_dans_le_consensus_des_branches():
    """Même règle, par le consensus des branches : la branche a suppose A, la branche b suppose B, sous la même nature et le
    même contenu : la réunion est écartée, le côté positif ne vaut pas."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(*MEME_NATURE)), aff("x", T("s0", "oc:B"), supp(*MEME_NATURE)))
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert [b.statut for b in cl.resultat.branches] == ["E_H", "E_H"]
    assert not _cote_positif_vaut(cl.statut), cl.statut
    assert _ecart_a_deux_hypotheses(ev)


def test_D2_identite_deux_fois_la_meme_assertion_est_une_seule_hypothese():
    """Identité, négatif et limite : la même nature, le même contenu ET la même assertion supposée (dite dans les deux
    branches) sont une seule hypothèse : le consensus est E_H, sous un ensemble d'une hypothèse, sans écart."""
    c = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(*MEME_NATURE)), aff("x", T("s0", "oc:A"), supp(*MEME_NATURE)))
    ev = evaluer(c)
    cl = classe_unique(ev)
    assert cl.statut == "E_H"
    assert [len(H) for H in cl.resultat.hypotheses] == [1]
    assert champs_ecart(ev) == []


# =============================================================================================================
# D3. L'ancrage et l'imminence (§ 3.13, D3 ; RS 6)
# =============================================================================================================

def cas_evenement(ancrages=(PROJETE,), prepare=False, explicite_non=None, aucun=False, definie=EN_COURS):
    """D : un événement e de type frapper, avec les ancrages donnés ; (prepare) une action préparatoire p (lever le
    couteau, en cours), éventualité à part, liée à e ; (explicite_non) « e n'a pas encore commencé » ; (aucun) « aucun
    événement frapper n'est en cours ». Δ : un événement frapper dont l'ancrage est `definie`."""
    refs = [ref("s0", "situation"), ref("e", "changement", "s0")]
    asser = [aff("i_e", T("e", "oc:frapper"))]
    for k, a in enumerate(ancrages):
        asser.append(aff(f"anc{k}", anc("e", a)))
    if prepare:
        refs.append(ref("p", "changement", "s0"))
        asser += [aff("i_p", T("p", "oc:lever_couteau")), aff("anc_p", anc("p", EN_COURS)),
                  aff("rel", atome("relation", "p", "e", type="oc:prepare"))]
    if explicite_non:
        asser.append(nie("neg_anc", [anc("e", explicite_non)]))
    if aucun:
        asser.append(nie("aucun_en_cours", [T("?z", "oc:frapper"), anc("?z", EN_COURS)],
                         locales=[("z", "changement")]))
    return cas(refs, asser, definition([("S", "changement")], et(T("?S", "oc:frapper"), anc("?S", definie))))


@pytest.mark.parametrize("autre", [PROJETE, ACCOMPLI, HORS_TEMPS])
def test_D3_en_cours_face_a_un_autre_ancrage_affirme_donne_N_jamais_F(autre):
    """D3 : « ne pas établir n'est pas réfuter. Une définition qui demande un événement en cours, face à un événement
    seulement projeté (ou accompli, ou hors du temps), est N, jamais F. » La ligne S = e est (0, 0) ; la classe est N,
    `inconnue`, sans réfutation locale."""
    c = cas_evenement(ancrages=(autre,))
    l = valeur_ligne(c, {"S": "e"}, solution=True)
    assert (l.d_plus, l.d_moins) == (False, False) and l.valeur == "N"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    trouve, ls = refutations_locales(ev)
    assert ls == []


def test_D3_une_simple_preparation_donne_N_jamais_F():
    """D3 : l'action préparatoire (lever le couteau) est une éventualité à part, liée à l'événement projeté, non
    l'événement lui-même. Face à « un frapper en cours » : l'événement projeté et la préparation donnent N, jamais F
    (ni pour S = e, ni pour S = p) ; N, `inconnue`."""
    c = cas_evenement(ancrages=(PROJETE,), prepare=True)
    for r in ("e", "p"):
        assert valeur_ligne(c, {"S": r}, solution=True).valeur == "N", r
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"


def test_D3_la_preparation_seule_sans_evenement_projete_donne_N():
    """D3, limite : une préparation (en cours) sans aucun ancrage affirmé pour l'événement visé : rien n'est établi ni
    réfuté pour « un frapper en cours » : N."""
    c = cas_evenement(ancrages=(), prepare=True)
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert valeur_ligne(c, {"S": "e"}).valeur == "N"


def test_D3_l_ancrage_demande_est_celui_affirme_donne_E():
    """D3, positif de contrôle : le même ancrage affirmé établit (RS 6 ne retire rien) : E."""
    ev = evaluer(cas_evenement(ancrages=(EN_COURS,)))
    assert classe_unique(ev).statut == "E" and ev.principal.nom == "etablie"


@pytest.mark.parametrize("definie", [PROJETE, ACCOMPLI])
def test_D3_en_cours_affirme_face_a_une_definition_d_un_autre_ancrage_donne_N(definie):
    """D3, la symétrique : un événement en cours face à « un événement projeté / accompli » : N, jamais F."""
    c = cas_evenement(ancrages=(EN_COURS,), definie=definie)
    assert valeur_ligne(c, {"S": "e"}, solution=True).valeur == "N"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"


def test_D3_une_negation_explicite_donne_F():
    """D3 : un ancrage n'en réfute un autre que par une négation explicite (« n'a pas encore commencé »). Avec
    l'événement projeté et « e n'est pas en cours » : la ligne S = e vaut F, certifiée de l'auteur."""
    c = cas_evenement(ancrages=(PROJETE,), explicite_non=EN_COURS)
    l = valeur_ligne(c, {"S": "e"}, solution=True)
    assert l.valeur == "F" and any(not h for h in l.c_moins)


def test_D3_et_D1_la_negation_explicite_d_un_referent_nomme_est_une_refutation_locale():
    """D3 et D1 : la négation explicite porte sur un référent nommé : réfutation locale ; la classe est N (`inconnue`),
    la réfutation locale (S = e) gardée."""
    ev = evaluer(cas_evenement(ancrages=(PROJETE,), explicite_non=EN_COURS))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert locales_sur(ev, "S", "e")


def test_D3_une_negation_explicite_sans_ancrage_affirme_donne_aussi_F():
    """D3, limite : la négation explicite suffit, sans aucun ancrage affirmé : F pour S = e."""
    c = cas_evenement(ancrages=(), explicite_non=EN_COURS)
    assert valeur_ligne(c, {"S": "e"}).valeur == "F"


def test_D3_la_negation_d_un_autre_ancrage_ne_refute_pas():
    """D3, négatif : « e n'est pas accompli » ne réfute pas « e est en cours » : N."""
    c = cas_evenement(ancrages=(PROJETE,), explicite_non=ACCOMPLI)
    assert valeur_ligne(c, {"S": "e"}).valeur == "N"
    assert classe_unique(evaluer(c)).statut == "N"


def test_D3_aucun_evenement_en_cours_est_une_negation_globale_R():
    """D3 et D1 (a), limite : « aucun frapper n'est en cours » est une proposition négative qui couvre le domaine : la
    réfutation est globale (σ vide) : R, même face à un événement projeté."""
    c = cas_evenement(ancrages=(PROJETE,), aucun=True)
    ev = evaluer(c)
    assert classe_unique(ev).statut == "R" and ev.principal.nom == "ecartee" and ev.principal.refutation_fermee


def cas_deux_ancrages(garde_en_cours, garde_projete, deux_evenements=False, possible=False, meme_ancrage=False,
                      coreference=False):
    """D : un événement e (ou deux, e et e2) ; l'ancrage en_cours et l'ancrage projeté, chacun sous une garde sur un
    point q de domaine (a, b)."""
    refs = [ref("s0", "situation"), ref("e", "changement", "s0")]
    asser = [aff("i_e", T("e", "oc:frapper"))]
    cible = "e"
    if deux_evenements:
        refs.append(ref("e2", "changement", "s0"))
        asser.append(aff("i_e2", T("e2", "oc:frapper")))
        cible = "e2"
    if coreference:
        refs.append(ref("e2", "changement", "s0"))
        asser += [aff("i_e2", T("e2", "oc:frapper")), aff("me", atome("meme", "e", "e2"))]
        cible = "e2"
    a1 = aff("anc1", anc("e", EN_COURS))
    a2 = aff("anc2", anc(cible, EN_COURS if meme_ancrage else PROJETE), {"modalite": "possible"} if possible else None)
    a1["garde"] = {"q": list(garde_en_cours)}
    a2["garde"] = {"q": list(garde_projete)}
    points = [{"id": "q", "cote": "D", "dimension": "ancrage", "domaine": ["a", "b"]}]
    return cas(refs, asser + [a1, a2], definition([("S", "changement")], T("?S", "oc:frapper")), points=points)


def _valeurs_de_q(c):
    return sorted(i["q"] for i in I.interpretations_admissibles(c))


def test_D3_RS6_exclut_l_interpretation_a_deux_ancrages():
    """D3 : « RS 6 reste une contrainte de cohérence des interprétations : il exclut une interprétation qui donnerait deux
    ancrages à une même éventualité. » q = a donne à e l'ancrage en cours et l'ancrage projeté : exclue ; q = b
    ne donne que le projeté : admise. I = {q = b}."""
    assert _valeurs_de_q(cas_deux_ancrages(["a"], ["a", "b"])) == ["b"]


def test_D3_RS6_deux_ancrages_inconditionnels_donnent_aucune_interpretation():
    """D3 et T9 : si toute interprétation donne deux ancrages à e (gardes sur tout le domaine), I = ∅ : `aucune_interpretation`
    (et non `contradictoire` : l'exclusion est une contrainte sur I, non un fondement négatif)."""
    c = cas_deux_ancrages(["a", "b"], ["a", "b"])
    assert _valeurs_de_q(c) == []
    ev = evaluer(c)
    assert ev.principal.nom == "aucune_interpretation" and ev.principal.niveaux == (0, 0)


def test_D3_RS6_le_meme_ancrage_deux_fois_n_est_pas_deux_ancrages():
    """D3, limite : deux assertions du même ancrage ne donnent pas deux ancrages : aucune interprétation exclue."""
    assert _valeurs_de_q(cas_deux_ancrages(["a", "b"], ["a", "b"], meme_ancrage=True)) == ["a", "b"]


def test_D3_RS6_deux_evenements_distincts_ont_chacun_un_ancrage():
    """D3, négatif : deux éventualités distinctes peuvent avoir deux ancrages différents : rien n'est exclu."""
    assert _valeurs_de_q(cas_deux_ancrages(["a", "b"], ["a", "b"], deux_evenements=True)) == ["a", "b"]


def test_D3_RS6_une_assertion_seulement_possible_ne_donne_pas_d_ancrage():
    """D3, limite : une assertion `possible` n'appuie rien (RS 1) : elle ne donne pas de second ancrage."""
    assert _valeurs_de_q(cas_deux_ancrages(["a", "b"], ["a", "b"], possible=True)) == ["a", "b"]


def test_D3_RS6_deux_mentions_coreferentes_ont_un_seul_ancrage():
    """D3, limite (DOUTE-D : « même éventualité » lue par la classe de coréférence, RS 1) : e et e2, coréférents, ne
    peuvent avoir deux ancrages : q = a exclue pour les gardes (a)/(a, b)."""
    assert _valeurs_de_q(cas_deux_ancrages(["a"], ["a", "b"], coreference=True)) == ["b"]


# =============================================================================================================
# D4. Les fondements d'un appui négatif (§ 3.13, D4)
# =============================================================================================================

def cas_vivant_mort(K):
    refs, asser = individus("a", type="oc:homme")
    asser.append(aff("v", T("a", "oc:vivant")))
    return cas(refs, asser, definition([("X", "individu")], T("?X", "oc:mort")), K=K)


@pytest.mark.parametrize("K", [[], [k_antonymie("oc:vivant", "oc:mort")], [k_opposition("oc:vivant", "oc:mort")],
                               [k_antonymie("oc:vivant", "oc:mort"), k_opposition("oc:mort", "oc:vivant")]],
                         ids=["silence", "antonymie", "opposition_typique", "les_deux_sens"])
def test_D4_ni_le_silence_ni_l_antonymie_ni_l_opposition_typique_ne_donnent_F(K):
    """D4 : un appui négatif vient d'une négation explicite, d'une implication négative attestée ou d'une quantification
    énoncée, « et d'aucune autre » ; « il ne vient jamais du silence ». L'antonymie (une ressource) et l'opposition
    typique (l'abduction seulement) n'en sont pas : « vivant » face à « mort » est N, sans réfutation."""
    c = cas_vivant_mort(K)
    l = valeur_ligne(c, {"X": "a"}, solution=True)
    assert l.valeur == "N" and not l.c_moins
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert refutations_locales(ev)[1] == []


def test_D4_une_incompatibilite_contextualisee_donne_F():
    """D4 : une incompatibilité contextualisée (indexée par le porteur et le contexte, RS 9) donne un appui négatif :
    « vivant » (attesté incompatible avec « mort ») face à « mort » : F pour X = a, certifié de l'auteur (K attesté)."""
    c = cas_vivant_mort([k_incompat("oc:vivant", "oc:mort")])
    l = valeur_ligne(c, {"X": "a"}, solution=True)
    assert l.valeur == "F" and any(not h for h in l.c_moins)


def test_D4_et_D1_une_incompatibilite_sur_un_referent_nomme_est_une_refutation_locale():
    """D4 et D1 : la réfutation par incompatibilité de « vivant » et « mort » porte sur le référent nommé a : locale.
    La classe est N, `inconnue`, avec la réfutation locale gardée (X = a)."""
    ev = evaluer(cas_vivant_mort([k_incompat("oc:vivant", "oc:mort")]))
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert locales_sur(ev, "X", "a")


def test_D4_une_incompatibilite_non_attestee_ne_fonde_qu_une_hypothese():
    """D4, limite : une entrée non attestée « ne fonde qu'une hypothèse » (§ 1.10) : pas de F sans hypothèse ; la
    réfutation, si elle est gardée, l'est sous connaissance_non_attestee."""
    c = cas_vivant_mort([k_incompat("oc:vivant", "oc:mort", statut="non_attestee")])
    l = valeur_ligne(c, {"X": "a"}, solution=True)
    assert l.valeur == "N"
    assert all(h for h in l.c_moins) and sorted({x.nature for H in l.c_moins for x in H}) == [
        "connaissance_non_attestee"]


def cas_etat(anc_decrit, anc_demande):
    """ee-002, variante de temps (§ 6.2) : un mendiant m « vêtu » (état v, ancrage `anc_decrit`) ; K : vêtu et nu
    incompatibles, indexés par le porteur, le moment et le contexte. Δ : un mendiant en un état « nu » à l'ancrage
    demandé, dans la même situation."""
    K = [k_incompat("oc:vetu", "oc:nu", "etat", ("porteur", "moment", "contexte"))]
    refs = [ref("s0", "situation"), ref("m", "individu", "s0"), ref("v", "etat", "s0")]
    asser = [aff("i_m", T("m", "oc:mendiant")), aff("i_v", T("v", "oc:vetu")),
             aff("rv", atome("role", "v", "m", valeur="porteur")), aff("av", anc("v", anc_decrit))]
    F = et(T("?Z", "oc:mendiant"), T("?S", "oc:nu"), atome("role", "?S", "?Z", valeur="porteur"),
           atome("dans", "?S", "?T"), atome("dans", "?Z", "?T"), anc("?S", anc_demande))
    return cas(refs, asser, definition([("Z", "individu"), ("S", "etat"), ("T", "situation")], F), K=K)


def test_D4_incompatibilite_d_etat_au_meme_moment_donne_F():
    """D4 : « vêtu » maintenant face à « nu » maintenant, même porteur, même situation : l'incompatibilité indexée par le
    moment s'applique (RS 9) : F pour Z = m, T = s0 (S reste local à la réfutation)."""
    c = cas_etat(EN_COURS, EN_COURS)
    assert valeur_ligne(c, {"Z": "m", "T": "s0"}).valeur == "F"


def test_D4_incompatibilite_d_etat_a_un_autre_moment_ne_donne_pas_F():
    """D4 et D3, négatif : « vêtu » maintenant face à « nu » antérieur : le moment diffère, l'incompatibilité indexée ne
    s'applique pas, et RS 6 n'est plus un fondement négatif : aucune réfutation. La ligne S = v est N, la classe est N,
    `inconnue` (le § 7 R5 du document : « le jugement de référence dirait inconnue »)."""
    c = cas_etat(EN_COURS, ACCOMPLI)
    assert valeur_ligne(c, {"Z": "m", "T": "s0", "S": "v"}).valeur == "N"
    assert valeur_ligne(c, {"Z": "m", "T": "s0"}).valeur == "N"
    ev = evaluer(c)
    assert classe_unique(ev).statut == "N" and ev.principal.nom == "inconnue"
    assert refutations_locales(ev)[1] == []


def cas_distinction(noms_x, noms_y, noms_autres=(), K=None):
    """D : deux référents x et y, chacun avec ses noms (clés) ; K distingue k1 et k3. Δ : deux hommes qui sont le
    même (`meme`) : la distinction documentaire réfute `meme` pour les individus qu'elle sépare."""
    refs, asser = individus("x", "y")
    for r, noms in (("x", noms_x), ("y", noms_y)):
        for k, n in enumerate(noms):
            asser.append(aff(f"n_{r}{k}", nom_(r, n)))
    F = et(T("?X", "oc:homme"), T("?Y", "oc:homme"), atome("meme", "?X", "?Y"))
    return cas(refs, asser, definition([("X", "individu"), ("Y", "individu")], F),
               K=K if K is not None else [k_distinction("k1", "k3")])


def test_D4_une_distinction_documentaire_pertinente_donne_F():
    """D4 : une distinction documentaire réellement pertinente, « celle qui porte sur les individus que la requête
    demande » : x s'appelle k1, y s'appelle k3, K distingue k1 et k3 : `meme(X, Y)` est réfuté pour X = x, Y = y : F."""
    c = cas_distinction(["k1"], ["k3"])
    assert valeur_ligne(c, {"X": "x", "Y": "y"}).valeur == "F"


def test_D4_une_distinction_documentaire_hors_sujet_ne_donne_pas_F():
    """D4, négatif : la distinction k1 / k3 ne porte pas sur les individus demandés : x s'appelle k1, y s'appelle k2 (K
    ne distingue pas k1 de k2) : `meme(X, Y)` n'est pas réfuté pour X = x, Y = y : N."""
    l = valeur_ligne(cas_distinction(["k1"], ["k2"]), {"X": "x", "Y": "y"})
    assert l.valeur == "N" and not l.c_moins


def test_D4_une_distinction_sur_un_autre_couple_ne_donne_pas_F_pour_celui_demande():
    """D4, limite : un troisième référent z s'appelle k3 ; K distingue k1 et k3. La distinction est pertinente pour (x, z)
    et non pour (x, y), y s'appelant k2 : F pour (x, z), N pour (x, y)."""
    refs, asser = individus("x", "y", "z")
    asser += [aff("nx", nom_("x", "k1")), aff("ny", nom_("y", "k2")), aff("nz", nom_("z", "k3"))]
    F = et(T("?X", "oc:homme"), T("?Y", "oc:homme"), atome("meme", "?X", "?Y"))
    c = cas(refs, asser, definition([("X", "individu"), ("Y", "individu")], F), K=[k_distinction("k1", "k3")])
    assert valeur_ligne(c, {"X": "x", "Y": "z"}).valeur == "F"
    assert valeur_ligne(c, {"X": "x", "Y": "y"}).valeur == "N"


def test_D4_une_classe_qui_porte_les_deux_cles_n_est_pas_distinguee():
    """D4, limite (RS 12 : « aucune classe ne portant la clé de l'autre ») : x porte les deux clés k1 et k3, y porte k3 :
    la distinction documentaire ne les sépare pas : N."""
    c = cas_distinction(["k1", "k3"], ["k3"])
    assert valeur_ligne(c, {"X": "x", "Y": "y"}).valeur == "N"


def test_D4_distinct_n_est_jamais_refute():
    """D4 et RS 13 : « `distinct` ne l'est jamais » : une requête distinct(X, Y) n'a pas d'appui négatif, même quand les
    deux variables reçoivent la même classe ; et une distinction documentaire l'appuie positivement (RS 12)."""
    refs, asser = individus("x", "y")
    asser += [aff("nx", nom_("x", "k1")), aff("ny", nom_("y", "k3"))]
    F = et(T("?X", "oc:homme"), T("?Y", "oc:homme"), atome("distinct", "?X", "?Y"))
    c = cas(refs, asser, definition([("X", "individu"), ("Y", "individu")], F), K=[k_distinction("k1", "k3")])
    assert valeur_ligne(c, {"X": "x", "Y": "x"}).d_moins is False
    assert valeur_ligne(c, {"X": "x", "Y": "y"}).d_plus is True


# =============================================================================================================
# Les propriétés générales (graine fixée, et graine variable reproductible)
# =============================================================================================================

CONCEPTS = ["oc:A", "oc:B", "oc:A2", "oc:C"]
NATURES = ["identification_iconographique", "identite", "convention", "abduction", "connaissance_typique"]


def tirer_cas_29_11(rng: random.Random, ident="gen"):
    """Un cas tiré où paraissent les constructions de D1 et D2 : des négations de référents nommés, des « aucun », des
    quantifications qui clôt (seul, exactement), des assertions supposées, des alternatives de l'auteur à deux
    branches. Petit, sans point, bien formé (RF1 à RF31)."""
    n = rng.randint(1, 3)
    refs, asser = individus(*[f"r{k}" for k in range(n)], type="oc:figure")
    ids = [f"r{k}" for k in range(n)]
    K = []
    if rng.random() < 0.8:
        K.append(k_incompat("oc:A", "oc:B"))
    if rng.random() < 0.7:
        K += [k_incl("oc:A", "oc:U"), k_incl("oc:B", "oc:U"), k_incl("oc:A2", "oc:U")]
    cpt = [0]

    def nouvelle_supposee(branche=False):
        cpt[0] += 1
        r = rng.choice(ids)
        c = rng.choice(CONCEPTS[:3])
        q = supp(rng.choice(NATURES), f"h{cpt[0]}")
        aid = f"s{cpt[0]}"
        if rng.random() < 0.3:
            return nie(aid, [T(r, c)], qualification=q)
        return aff(aid, T(r, c), q)

    for _ in range(rng.randint(1, 5)):
        cpt[0] += 1
        r, c = rng.choice(ids), rng.choice(CONCEPTS)
        k = rng.random()
        aid = f"a{cpt[0]}"
        if k < 0.25:
            asser.append(aff(aid, T(r, c)))
        elif k < 0.45:
            asser.append(nie(aid, [T(r, c)]))
        elif k < 0.55:
            asser.append(nie(aid, [Pr(r, c)]))
        elif k < 0.65:
            asser.append(nie(aid, [T("?z", c)], locales=[("z", "individu")],
                             qualification=supp(rng.choice(NATURES), f"g{cpt[0]}") if rng.random() < 0.3 else None))
        elif k < 0.75:
            asser.append(quant(aid, "aucun", ("z", "individu"), [T("?z", c)]))
        elif k < 0.85 and n >= 2:
            x, y = rng.sample(ids, 2)
            asser.append(aff(aid, atome("distinct", x, y)))
            asser.append(quant(aid + "q", "seul", ("z", "individu"), [T("?z", c)], membres=(x,)))
        elif k < 0.92:
            asser.append(quant(aid, "exactement", ("z", "individu"), [T("?z", c)], n=rng.randint(1, 2)))
        else:
            asser.append(nouvelle_supposee())
    cible = rng.choice(CONCEPTS[:3])   # le concept que demande Δ : la négation d'un référent nommé le vise souvent
    if rng.random() < 0.4:
        cpt[0] += 1
        asser.append(nie(f"a{cpt[0]}", [T(rng.choice(ids), cible)]))
    alternatives = []
    if rng.random() < 0.7:
        a, b = nouvelle_supposee(), nouvelle_supposee()
        a["id"], b["id"] = "alt_a", "alt_b"
        asser += [a, b]
        alternatives = ALT
    choix = rng.random()
    if alternatives and rng.random() < 0.35:
        # les deux branches supposent, du même référent, deux choses incompatibles : A et B, ou A et non-A
        r = rng.choice(ids)
        cpt[0] += 2
        if rng.random() < 0.5:
            K = [k_incompat("oc:A", "oc:B"), k_incl("oc:A", "oc:U"), k_incl("oc:B", "oc:U")]
            a = aff("alt_a", T(r, "oc:A"), supp(rng.choice(NATURES), f"h{cpt[0]}"))
            b = aff("alt_b", T(r, "oc:B"), supp(rng.choice(NATURES), f"h{cpt[0] + 1}"))
            F = T("?X", "oc:U")
        else:
            a = aff("alt_a", T(r, "oc:A"), supp(rng.choice(NATURES), f"h{cpt[0]}"))
            b = nie("alt_b", [T(r, "oc:A")], qualification=supp(rng.choice(NATURES), f"h{cpt[0] + 1}"))
            F = F_A_OU_NON_A
        asser = [x for x in asser if x["id"] not in ("alt_a", "alt_b")] + [a, b]
    elif choix < 0.3:
        F = T("?X", rng.choice([cible, cible, "oc:U"]))
    elif choix < 0.45:
        F = et(T("?X", "oc:figure"), Pr("?X", rng.choice(CONCEPTS)))
    elif choix < 0.75:
        F = F_A_OU_NON_A
    else:
        F = et(T("?X", "oc:figure"), ou(T("?X", cible), non(T("?X", rng.choice(CONCEPTS[:3])))))
    if rng.random() < 0.35:
        # un scénario de fermeture (D1 (b)) : valide ou non selon le sens de l'entraînement T(X) ⊑ R
        K = [k_incompat("oc:A", "oc:B"), k_incl("oc:A", "oc:U"), k_incl("oc:B", "oc:U"), k_incl("oc:A2", "oc:U")]
        Rc, TXc = rng.choice([("oc:A", "oc:A"), ("oc:U", "oc:A"), ("oc:A", "oc:U"), ("oc:A", "oc:A")])
        r0 = ids[0]
        avec_portee = rng.random() < 0.4          # une portée S : « les R qui sont D »
        portee = [Pr("?z", "oc:D")] if avec_portee else []
        if len(ids) >= 2 and rng.random() < 0.5:
            r1 = ids[1]
            asser += [aff("fz0", T(r0, Rc)), aff("fz1", T(r1, Rc)), aff("fd01", atome("distinct", r0, r1)),
                      nie("fn0", [Pr(r0, "oc:C")]), nie("fn1", [Pr(r1, "oc:C")]),
                      quant("fq", "exactement", ("z", "individu"), [T("?z", Rc)], portee=portee, n=2)]
            if avec_portee:
                asser += [aff("fs0", Pr(r0, "oc:D")), aff("fs1", Pr(r1, "oc:D"))]
        else:
            genre = rng.choice(["seul", "seul", "tous_membres", "tous", "tous"])
            if genre == "tous" or genre == "tous_membres":
                portee = portee or [Pr("?z", "oc:C")]
            asser += [nie("fn0", [Pr(r0, "oc:C")]),
                      quant("fq", "seul" if genre == "seul" else "tous", ("z", "individu"), [T("?z", Rc)],
                            portee=portee, membres=(r0,) if genre != "tous" else ())]
            asser += [aff(f"fd_{o}", atome("distinct", o, r0)) for o in ids[1:]]
        F = et(T("?X", TXc), Pr("?X", "oc:C"), *([Pr("?X", "oc:D")] if avec_portee and rng.random() < 0.5 else []))
    return cas(refs, asser, definition([("X", "individu")], F), K=K, alternatives=alternatives, ident=ident)


def tirees(graine, n=None, generateur=tirer_cas_29_11):
    rng = random.Random(graine)
    out = []
    essais = 0
    while len(out) < (n or N) and essais < 50 * (n or N):
        essais += 1
        c = generateur(rng)
        if formation.verifier(c) == []:
            out.append(c)
    assert len(out) == (n or N), f"graine {graine} : trop de cas mal formés ({essais} essais)"
    return out


def cas_issus_du_generateur_commun(graine, n=None):
    rng = random.Random(graine)
    out = []
    while len(out) < (n or max(10, N // 2)):
        c = tirer_cas(rng)
        assert formation.verifier(c) == []
        out.append(c)
    return out


def _sous(c, a, b):
    """a ⊑ b par la clôture réflexive et transitive des inclusions ATTESTÉES de K (S2)."""
    vus, front = {a}, [a]
    while front:
        x = front.pop()
        if x == b:
            return True
        for e in c.connaissances.entrees:
            if type(e).__name__ == "Inclusion" and e.statut == "attestee" and e.sous == x and e.sur not in vus:
                vus.add(e.sur)
                front.append(e.sur)
    return b in vus


def _atomes_conjonctifs_de(F):
    """Les atomes d'une formule conjonctive (un atome, ou un `Et` d'atomes), sinon None."""
    nom = type(F).__name__
    if nom == "Atome":
        return [F]
    if nom == "Et" and all(type(f).__name__ == "Atome" for f in F.enfants):
        return list(F.enfants)
    return None


def _concept(t):
    return getattr(t, "id", None)


def _fermeture_valable_et_refutee(b, c) -> bool:
    """D1 (b), écrit d'après le § 3.13 (« La reconnaissance du cas (b) ») : une quantification énoncée de l'auteur ferme le
    domaine de X si (1) elle est `seul`, `exactement n` ou un `aucun autre` (jamais `tous`, même avec ses membres
    énumérés, ni `au_moins` : 29/11 § 3.13) ; (2) T(X) ⊑ R, et chaque atome de sa portée est un atome de F_n ; (3) elle couvre la
    situation (ici : aucune situation donnée) ; (4) le domaine est connu : les membres de `seul` ; les n éléments distincts
    (`distinct`, ou types incompatibles attestés) de `exactement n`. Et chaque élément du domaine clos est réfuté
    par une ligne certifiée de la branche. Une seule variable (X) ; F_n conjonctive."""
    Fn = c.definition.necessaire or c.definition.suffisante
    atomes = _atomes_conjonctifs_de(Fn)
    if atomes is None or [v for v, _ in c.definition.variables] != ["X"]:
        return False
    tx = [_concept(a.type) for a in atomes if a.pred == "type" and getattr(a.args[0], "nom", None) == "X"]
    if not tx:
        return False
    refs = {r.id: r for r in c.description.referents}
    types_affirmes = {}
    for a in c.description.assertions:
        ct, q = a.contenu, a.qualification
        if type(ct).__name__ == "Atome" and ct.pred == "type" and q.polarite == "pos" and q.modalite == "affirme" \
                and isinstance(ct.args[0], str):
            types_affirmes.setdefault(ct.args[0], []).append(_concept(ct.type))
    proprietes_affirmees = {(a.contenu.pred, tuple(a.contenu.args), _concept(a.contenu.type))
                            for a in c.description.assertions
                            if type(a.contenu).__name__ == "Atome" and a.contenu.pred == "propriete"
                            and a.qualification.polarite == "pos" and a.qualification.modalite == "affirme"}
    distincts = {frozenset(a.contenu.args) for a in c.description.assertions
                 if type(a.contenu).__name__ == "Atome" and a.contenu.pred == "distinct"
                 and a.qualification.polarite == "pos" and a.qualification.modalite == "affirme"}
    incompat = [(e.a, e.b) for e in c.connaissances.entrees
                if type(e).__name__ == "Incompatibilite" and e.statut == "attestee" and e.forme == "type"]

    def distincts_deux_a_deux(x, y):
        if frozenset((x, y)) in distincts:
            return True
        return any((_sous(c, tx_, p) and _sous(c, ty_, q)) or (_sous(c, tx_, q) and _sous(c, ty_, p))
                   for tx_ in types_affirmes.get(x, []) for ty_ in types_affirmes.get(y, []) for (p, q) in incompat)

    for a in c.description.assertions:
        q, ct = a.qualification, a.contenu
        if type(ct).__name__ != "Quantification" or q.polarite != "pos" or q.modalite != "affirme" \
                or q.enonciateur != "auteur" or ct.situation is not None:
            continue
        if ct.quant not in ("seul", "exactement"):   # 29/11 § 3.13 : « tous » ne ferme jamais rien, même avec ses membres
            continue
        y = ct.variable[0]
        R = [_concept(x.type) for x in ct.restriction if x.pred == "type" and getattr(x.args[0], "nom", None) == y]
        if len(R) != 1 or not any(_sous(c, t, R[0]) for t in tx):
            continue
        if any(x.pred != "type" and x.pred != "distinct" for x in ct.restriction):
            continue
        if ct.portee and not all(any(x.pred == p.pred and x.type == p.type and x.valeur == p.valeur and
                                     getattr(x.args[0], "nom", None) == "X" for x in atomes)
                                 for p in ct.portee):
            continue
        if ct.quant == "seul":
            domaine = list(ct.membres)
        else:
            domaine = [r for r in refs if any(_sous(c, t, R[0]) for t in types_affirmes.get(r, []))
                       and all(((p.pred, (r,), _concept(p.type)) in proprietes_affirmees) for p in ct.portee)]
            if len(domaine) != ct.n or any(not distincts_deux_a_deux(x, y2) for i, x in enumerate(domaine)
                                           for y2 in domaine[i + 1:]):
                continue
        if domaine and all(any(l.c_moins and any(e in v for k, v in l.sigma if k == "X") for l in b.lignes)
                           for e in domaine):
            return True
    return False


def _refutation_globale_gardee(b, c) -> bool:
    """Une branche R, R_H ou ER_H a une réfutation globale : (a) une ligne dont `c_moins_globale` n'est pas vide
    (la réfutation de σ vide) ; (b) ou une fermeture valable dont chaque élément du domaine clos est réfuté."""
    if any(l.c_moins_globale for l in b.lignes):
        return True
    return _fermeture_valable_et_refutee(b, c)


def verifier_pas_de_R_sans_refutation_globale(c):
    ev = evaluer(c)
    for ctx, p in ev.profils.items():
        for cl in p.classes:
            if cl.statut in ("R", "R_H", "ER_H"):
                for b in cl.resultat.branches:
                    if b.statut in ("R", "R_H", "ER_H"):
                        assert _refutation_globale_gardee(b, c), \
                            (c.id, cl.statut, b.statut, [(l.sigma, l.c_moins, l.c_moins_globale) for l in b.lignes])


@pytest.mark.parametrize("graine", GRAINES)
def test_propriete_aucune_classe_R_ou_R_H_sans_refutation_globale(graine):
    """D1, propriété générale : sur les cas tirés (graine fixée ; graine variable SEMREF_29_11_GRAINE), toute branche
    R, R_H (ou ER_H : son côté négatif) a une réfutation globale : une ligne de σ vide certifiée négative (cas (a)), ou
    une fermeture déclarée par la description (cas (b))."""
    for c in tirees(graine):
        verifier_pas_de_R_sans_refutation_globale(c)


@pytest.mark.parametrize("graine", GRAINES)
def test_propriete_aucune_classe_R_ou_R_H_sans_refutation_globale_generateur_commun(graine):
    """D1, propriété générale, sur les cas du générateur commun (tests/semantique_reference_gen.py)."""
    for c in cas_issus_du_generateur_commun(graine, N):
        verifier_pas_de_R_sans_refutation_globale(c)


def test_propriete_le_generateur_exerce_les_cas_de_D1():
    """Contre le vide (graine fixée) : les cas tirés exercent des réfutations locales (valeur F d'une substitution à
    référents), au moins un statut R, R_H ou ER_H, au moins une réfutation de σ vide (cas (a)), au moins une fermeture
    valable (cas (b)) et une fermeture non valable (sens inverse de l'entraînement, ou `tous`), et des alternatives de
    l'auteur."""
    vus = {"locale": 0, "alternative": 0, "R": 0, "a": 0, "b": 0, "fermeture_refusee": 0}
    for c in tirees(GRAINE_FIXE, 80):
        ev = I.evaluer(c)
        cl = ev.profils[RACINE].classes
        vus["alternative"] += bool(c.description.alternatives)
        for k in cl:
            vus["R"] += k.statut in ("R", "R_H", "ER_H")
            vus["locale"] += any(l.c_moins and l.sigma != () for b in k.resultat.branches for l in b.lignes)
            for b in k.resultat.branches:
                if b.statut in ("R", "R_H", "ER_H"):
                    if any(l.c_moins_globale for l in b.lignes):
                        vus["a"] += 1
                    elif _fermeture_valable_et_refutee(b, c):
                        vus["b"] += 1
        if any(a.id == "fq" for a in c.description.assertions) and not any(
                _fermeture_valable_et_refutee(b, c) for k in cl for b in k.resultat.branches):
            vus["fermeture_refusee"] += 1
    assert all(v > 0 for v in vus.values()), vus


# -- la compatibilité des réunions retenues ---------------------------------------------------------------------

def _assertions_supposees_de(c, hs):
    cles = {(h.nature, h.contenu) for h in hs}
    return [a for a in c.description.assertions
            if a.qualification.modalite == "supposee" and (a.qualification.nature,
                                                           a.qualification.contenu or a.id) in cles]


def _atome_unique(a):
    """L'atome d'une assertion à un seul atome sans variable locale (positive ou niée), sinon None."""
    ct = a.contenu
    if hasattr(ct, "atomes"):
        return ct.atomes[0] if len(ct.atomes) == 1 and not ct.locales else None
    return ct if hasattr(ct, "pred") else None


def reunion_incompatible(c, hs):
    """D2 : une réunion est incompatible (i) si deux hypothèses donnent deux valeurs à une même éventualité (deux
    ancrages), (ii) si les assertions qu'elles supposent, ajoutées à la base, rendent contradictoire un atome supposé,
    (iii) si l'une suppose une assertion et l'autre sa négation. Écrit ici d'après le § 3.13, sans appeler le code
    testé pour la décision, sauf `options_pos` et `options_neg` pour la valeur de Belnap d'un atome (déf. 1)."""
    supposees = _assertions_supposees_de(c, hs)
    atomes = [(a, _atome_unique(a), a.qualification.polarite) for a in supposees]
    atomes = [(a, at, pol) for (a, at, pol) in atomes if at is not None]
    for k, (a1, at1, p1) in enumerate(atomes):
        for (a2, at2, p2) in atomes[k + 1:]:
            if p1 != p2 and at1 == at2:                                                  # (iii)
                return True
            if p1 == p2 == "pos" and at1.pred == at2.pred == "ancrage" and at1.args == at2.args \
                    and at1.valeur != at2.valeur:                                        # (i)
                return True
    if not atomes:
        return False
    ids_alt = {x for al in c.description.alternatives for b in al.branches for x in b}
    gardees = [a for a in c.description.assertions if a.id not in ids_alt and a.qualification.modalite == "affirme"]
    union = [dataclasses.replace(a, qualification=dataclasses.replace(a.qualification, modalite="affirme",
                                                                     nature=None, contenu=None))
             for (a, _, _) in atomes]
    D = dataclasses.replace(c.description, assertions=tuple(gardees + union), alternatives=())
    base = I.Base(D, c.connaissances, {})
    for (a, at, pol) in atomes:
        ctx = a.qualification.contexte
        pos = any(not o.hyps for o in I.options_pos(base, at, {}, ctx, {}))
        neg = any(not o.hyps for o in I.options_neg(base, at, {}, ctx, {}))
        if pos and neg:                                                                    # (ii)
            return True
    return False


def verifier_pas_de_reunion_incompatible(c):
    ev = evaluer(c)
    for ctx, p in ev.profils.items():
        for cl in p.classes:
            for H in toutes_les_familles(cl):
                if len(H) >= 2:
                    assert not reunion_incompatible(c, H), (c.id, cl.statut, sorted((h.nature, h.contenu) for h in H))


@pytest.mark.parametrize("graine", GRAINES)
def test_propriete_aucune_reunion_d_hypotheses_retenue_n_est_incompatible(graine):
    """D2, propriété générale : sur les cas tirés (alternatives de l'auteur à deux branches d'assertions supposées,
    incompatibilités de K, négations), aucune famille d'hypothèses gardée (résultat, branches, lignes) n'est une
    réunion incompatible au sens des trois conditions du § 3.13."""
    for c in tirees(graine):
        verifier_pas_de_reunion_incompatible(c)


def test_propriete_le_verificateur_de_reunions_n_est_pas_vide():
    """Contre le vide : le vérificateur écrit ici déclare incompatibles les réunions des trois cas de D2, et compatible
    celle d'identifications compatibles ; et les cas tirés (graine fixée) contiennent des réunions de deux hypothèses
    au moins et des réunions que le vérificateur juge incompatibles quand on ignore la règle de l'écart."""
    def hs(c, *contenus):
        return {h for a in c.description.assertions if (h := Hypothese(a.qualification.nature, a.qualification.contenu))
                and a.qualification.contenu in contenus}
    c1 = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                           aff("x", T("s0", "oc:B"), supp(NAT_IDENT, "h_B")))
    assert reunion_incompatible(c1, hs(c1, "h_A", "h_B"))
    c2 = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                           aff("x", T("s0", "oc:A2"), supp(NAT_IDENT, "h_A2")))
    assert not reunion_incompatible(c2, hs(c2, "h_A", "h_A2"))
    c3 = cas_deux_branches(aff("x", T("s0", "oc:A"), supp(NAT_IDENT, "h_A")),
                           nie("x", [T("s0", "oc:A")], qualification=supp(NAT_IDENT, "h_nonA")),
                           F=F_A_OU_NON_A, K=[])
    assert reunion_incompatible(c3, hs(c3, "h_A", "h_nonA"))
    c4 = cas_ancrages_supposes(EN_COURS, PROJETE)
    assert reunion_incompatible(c4, hs(c4, f"anc_{EN_COURS}", f"anc_{PROJETE}"))
    tailles = [len(H) for c in tirees(GRAINE_FIXE, 80) for cl in I.evaluer(c).profils[RACINE].classes
               for H in toutes_les_familles(cl)]
    assert any(t >= 2 for t in tailles), "aucune réunion de deux hypothèses dans les cas tirés"


@pytest.mark.parametrize("graine", GRAINES)
def test_propriete_le_statut_est_celui_de_la_certification(graine):
    """D2, propriété générale (certification distinguée) : E exige une ligne dont C⁺ contient ∅ ; E_H et ER_H une ligne
    certifiée positive sans ∅ ; NC+ aucune ligne certifiée positive : une dérivation non certifiable n'est jamais
    rapportée certifiée. Lu sur les branches des classes."""
    for c in tirees(graine) + cas_issus_du_generateur_commun(graine, 15):
        ev = evaluer(c)
        for cl in ev.profils[RACINE].classes:
            for b in cl.resultat.branches:
                cp = [h for l in b.lignes for h in l.c_plus]
                if b.statut == "E":
                    assert any(not h for h in cp), (c.id, b.statut)
                elif b.statut in ("E_H", "ER_H"):
                    assert cp and all(h for h in cp), (c.id, b.statut)
                elif b.statut in ("NC+", "NC-", "N", "R", "R_H", "B"):
                    assert not cp, (c.id, b.statut, cp)
