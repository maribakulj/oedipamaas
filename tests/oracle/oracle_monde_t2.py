#!/usr/bin/env python3
"""O2 : l'oracle sémantique par mondes admissibles (campagne A, lot A4).

Source unique : SPEC_CAMPAGNE_A.md (campagne A du 17/12), § 2.0 (notations et sémantique de référence), § 2.1 (S-1 à
S-4), § 2.2 (K⁻), § 2.3 (F3-P2), § 2.4 (AFF-2, AFF-3 au § 2.1), § 3.1 (bornes) et § 4.2 (contrat de O2).

Indépendance (§ 4.2 : « Ne lit ni n'importe O1, ni le noyau ») : ce module n'importe que la bibliothèque standard. Il ne
lit aucun fichier du dépôt autre que le cas qu'on lui donne. Il ne calcule ni statut, ni preuve, ni hypothèse : il dit
seulement ce qui est vrai dans les mondes admissibles (S-vraie, S-fausse, vide) et confronte ce que le noyau déclare.

Ce que fait le module
---------------------
* ``evaluer_instance`` / ``evaluer_cas`` : pour une instance q[σ], énumère Adm_Π(V, G) (§ 2.0) et rend S-vraie, S-fausse,
  vide, avec les effectifs de mondes et un témoin, sous Π_tous, Π_∅ ou un Π donné (§ 4.2).
* ``verifier_resultat`` / ``verifier_cas`` : S-1, S-2, AFF-2 (exigés) ; S-3, S-4, AFF-3 (mesures) (§ 2.1, § 4.2).
* ``verifier_f3_p2`` : F3-P2 (§ 2.3) ; ``aretes_refutees`` / ``k_moins`` : § 2.0, dernier alinéa.
* ``hors_fragment`` : tout cas hors du fragment est rendu avec le statut ``hors_fragment`` et ses raisons, et ``Bilan``
  le compte (§ 4.2 : « compté, jamais ignoré »). Aucun repli : une entrée mal formée lève ``EntreeInvalide``.

Les mondes (§ 2.0)
------------------
Un monde est (Pers, ι, ρ, D). On ne retient que les personnes de l'image de ι et de ρ : une personne hors de cette image
n'apparaît dans aucune contrainte ni dans aucune requête (les requêtes ne parlent que de ρ(σ(x))) ; la borne
|Pers| ≤ |identifiants| + |classes| du § 2.0 est donc respectée. L'énumération porte sur les partitions de
(identifiants ∪ classes) en personnes (ι et ρ), puis sur D. Pour D, chaque couple (clé, personne) est « dedans »
(forcé), « dehors » (forcé) ou « libre » ; les mondes sont comptés **à isomorphisme près des personnes**, sur les clés de
V, du graphe et de la requête, et sur les personnes de l'image : ``nb_mondes`` = somme, sur les partitions admissibles,
de 2^(nombre de bits libres). Ce compte est celui des tests écrits à la main.

Format d'entrée d'un cas (PROVISOIRE : le § 4.3 de la spécification ne fixe pas le format d'export ; à aligner sur A2)
----------------------------------------------------------------------------------------------------------------------
{
  "id": "...",
  "LT": "en", "LQ": "en", "mode": "complet",
  "vue":   [ {"type": "designe", "args": ["en", "DAVID", "i_d"], "fondement": {"genre": "attestee"}}, ... ],
      # ou bien "faits" (marqués, tous) + "mode" : la vue est alors calculée par ``vue_par_mode`` (§ 1.1)
      # types : designe(L, Cle, I), alias(I1, I2), distincts(I1, I2, Src), exhaustif(L, Cle)
      # fondement : {"genre": "attestee"} | {"genre": "postulat", "id": P} | {"genre": "hypothese"}
  "cles":  {"david": "DAVID"},                      # cle_de_nom de chaque forme de nom du graphe (exportée avec le cas)
  "graphe": [ {"t": "entite", "id": "e1"},
              {"t": "nom", "id": "n1", "entite": "e1", "nom": "david", "porteur": "p_2",
               "enonciateur": null, "conteste": false},
              {"t": "neg", "cible": "n1"},
              {"t": "distinct", "a": "e1", "b": "e2"} ],
  "requete": {"op": "nom", "x": "x", "cles": ["DAVID"]}
           | {"op": "distincts" | "meme", "x": "x", "y": "y"}
           | {"op": "et" | "ou", "args": [ ... ]},
  "resultats_noyau": [ {"sigma": {"x": "e1"}, "genre": "certification" | "refutation",
                        "statut": "etablie", "postulats": ["p"], "causes": ["INC-5"]} ]       # facultatif
}

Choix de lecture faits en l'absence de texte (à confirmer par l'orchestrateur ; aucun n'a été deviné en silence) :
 1. cl(E) = E : une classe de G par entité déclarée (le fragment n'a ni identité ni fusion d'entités) ;
 2. neg(A) vise le nom d'identifiant A ; un neg qui ne vise aucun nom est hors fragment (``neg_hors_nom``) ;
 3. « porteur présent » = le champ ``porteur`` du nom est non vide (sinon ``porteur_absent``) ;
 4. les ``cles`` d'un atome ``nom`` de la requête sont des clés (cle_de_nom) prises telles quelles ; seules les formes de
    nom du graphe sont traduites par le champ ``cles`` ;
 5. les bornes (§ 3.1) comptent : les identifiants de V, les entités, les chaînes de clé distinctes (toutes langues
    confondues), les langues distinctes (hors ``toutes``, LT et LQ comprises), les feuilles de la requête ;
 6. un Adm vide rend S-vraie **et** S-fausse (définition « dans tout W »), avec ``vide`` et le verdict ``vide`` ;
 7. S-1, AFF-2 et S-3 portent sur le statut ``etablie`` ; S-4 sur ``etablie_sous_hypotheses`` (§ 2.1).
"""

import argparse
import itertools
import json
import sys
from collections import Counter, namedtuple

VERSION_O2 = "O2-1"

# § 3.1 : « Bornes des cas générés (fragment d'O2) : au plus 6 identifiants d'individus, 3 entités, 4 clés, 2 langues,
# 3 atomes de requête. »
BORNES_DEFAUT = {"identifiants": 6, "entites": 3, "cles": 4, "langues": 2, "atomes_requete": 3}

TYPES_FAIT = ("designe", "alias", "distincts", "exhaustif")
TYPES_IGNORES = ("version", "perimetre")  # § 1.1 : « aucune lecture logique »
LANGUE_TOUTES = "toutes"


class OracleMondeErreur(Exception):
    """Erreur nommée de O2."""


class EntreeInvalide(OracleMondeErreur):
    """Entrée mal formée (différent de hors_fragment : le cas n'est pas lisible)."""


Fait = namedtuple("Fait", "type args genre pid")


# ---------------------------------------------------------------------------------------------------------------------
# Lecture de la vue (§ 1.1, § 2.0)
# ---------------------------------------------------------------------------------------------------------------------

def _lire_fondement(f):
    if not isinstance(f, dict) or "genre" not in f:
        raise EntreeInvalide(f"fondement mal formé : {f!r}")
    genre = f["genre"]
    if genre == "attestee" or genre == "hypothese":
        return genre, None
    if genre == "postulat":
        if "id" not in f:
            raise EntreeInvalide("un fondement postulat exige un id")
        return genre, f["id"]
    raise EntreeInvalide(f"genre de fondement inconnu : {genre!r}")


def _lire_fait(d):
    if not isinstance(d, dict) or "type" not in d or "args" not in d:
        raise EntreeInvalide(f"fait mal formé : {d!r}")
    t = d["type"]
    if t in TYPES_IGNORES:
        return None
    if t not in TYPES_FAIT:
        raise EntreeInvalide(f"type de fait inconnu : {t!r}")
    arite = {"designe": 3, "alias": 2, "distincts": 3, "exhaustif": 2}[t]
    args = tuple(d["args"])
    if len(args) != arite:
        raise EntreeInvalide(f"{t} attend {arite} arguments : {args!r}")
    genre, pid = _lire_fondement(d.get("fondement"))
    return Fait(t, args, genre, pid)


def est_certain(fait, pi):
    """§ 2.0 : fait certain = fondement ``attestee``, ou ``postulat(P, _)`` avec P ∈ Π."""
    return fait.genre == "attestee" or (fait.genre == "postulat" and fait.pid in pi)


def vue_par_mode(faits, mode):
    """La vue d'un K par mode (§ 1.1) : ``complet`` voit tout ; ``attestees_seules`` ne voit que les faits certains
    (attestee ou postulat), et une clé (L, Cle) dont un ``designe`` non certain est retiré perd tout
    ``exhaustif(designe(L, Cle))`` (INV-K4 étendu)."""
    faits = [d for d in faits]
    if mode == "complet":
        return faits
    if mode != "attestees_seules":
        raise EntreeInvalide(f"mode inconnu : {mode!r}")
    lus = [(d, _lire_fait(d)) for d in faits]
    cles_perdues = set()
    for d, f in lus:
        if f is not None and f.type == "designe" and f.genre == "hypothese":
            cles_perdues.add((f.args[0], f.args[1]))
    vue = []
    for d, f in lus:
        if f is None or f.genre == "hypothese":
            continue
        if f.type == "exhaustif" and (f.args[0], f.args[1]) in cles_perdues:
            continue
        vue.append(d)
    return vue


# ---------------------------------------------------------------------------------------------------------------------
# Lecture de la requête et du graphe (§ 2.0)
# ---------------------------------------------------------------------------------------------------------------------

def _lire_requete(q, raisons, feuilles):
    """Rend un arbre ('nom', x, (Ks)) | ('distincts', x, y) | ('meme', x, y) | ('et', [...]) | ('ou', [...]) ;
    ajoute des raisons de hors-fragment pour un atome inconnu (par exemple ``type``)."""
    if not isinstance(q, dict) or "op" not in q:
        raise EntreeInvalide(f"requête mal formée : {q!r}")
    op = q["op"]
    if op in ("et", "ou"):
        return (op, [_lire_requete(a, raisons, feuilles) for a in q["args"]])
    feuilles.append(op)
    if op == "nom":
        return ("nom", q["x"], tuple(q["cles"]))
    if op in ("distincts", "meme"):
        return (op, q["x"], q["y"])
    raisons.append(f"atome_requete_hors_fragment:{op}")
    return None


def _variables(arbre, acc):
    if arbre is None:
        return
    if arbre[0] in ("et", "ou"):
        for a in arbre[1]:
            _variables(a, acc)
    elif arbre[0] == "nom":
        acc.add(arbre[1])
    else:
        acc.add(arbre[1])
        acc.add(arbre[2])


def _cles_requete(arbre, acc):
    if arbre is None:
        return
    if arbre[0] in ("et", "ou"):
        for a in arbre[1]:
            _cles_requete(a, acc)
    elif arbre[0] == "nom":
        acc.update(arbre[2])


class _Prep:
    """Un cas lu : vue, graphe, requête, bornes vérifiées."""


def _analyser(cas, bornes=None):
    """Lit un cas. Rend (prep, raisons) ; si ``raisons`` n'est pas vide, le cas est hors fragment (§ 4.2)."""
    bornes = dict(BORNES_DEFAUT, **(bornes or {}))
    for k in ("LT", "LQ", "graphe", "requete"):
        if k not in cas:
            raise EntreeInvalide(f"champ manquant : {k}")
    if "vue" in cas:
        vue = cas["vue"]
    elif "faits" in cas and "mode" in cas:
        vue = vue_par_mode(cas["faits"], cas["mode"])
    else:
        raise EntreeInvalide("le cas doit porter « vue », ou « faits » et « mode »")
    faits = [f for f in (_lire_fait(d) for d in vue) if f is not None]

    raisons = []
    # Le graphe : entités, noms de l'auteur avec porteur présent, noms niés, distinctions (§ 2.0)
    entites, noms, niees, distinctions = [], {}, set(), []
    for it in cas["graphe"]:
        if not isinstance(it, dict) or "t" not in it:
            raise EntreeInvalide(f"élément de graphe mal formé : {it!r}")
        t = it["t"]
        if t == "entite":
            entites.append(it["id"])
        elif t == "nom":
            if it.get("enonciateur") not in (None, "auteur"):
                raisons.append("enonciateur_cite")
            if it.get("conteste"):
                raisons.append("nom_conteste")
            if not it.get("porteur"):
                raisons.append("porteur_absent")
            noms[it["id"]] = (it["entite"], it["nom"])
        elif t == "neg":
            niees.add(it["cible"])
        elif t == "distinct":
            distinctions.append((it["a"], it["b"]))
        else:
            raisons.append(f"atome_graphe_hors_fragment:{t}")
    for a in niees:
        if a not in noms:
            raisons.append("neg_hors_nom")
    arbre = _lire_requete(cas["requete"], raisons, feuilles := [])

    # Les bornes (§ 3.1)
    ids = []
    for f in faits:
        if f.type == "designe":
            cand = [f.args[2]]
        elif f.type in ("alias", "distincts"):
            cand = list(f.args[:2])
        else:
            cand = []
        for i in cand:
            if i not in ids:
                ids.append(i)
    cles_requete = set()
    _cles_requete(arbre, cles_requete)
    cles = {f.args[1] for f in faits if f.type in ("designe", "exhaustif")} | cles_requete
    langues = {f.args[0] for f in faits if f.type in ("designe", "exhaustif")} | {cas["LT"], cas["LQ"]}
    langues.discard(LANGUE_TOUTES)
    cles_nom = cas.get("cles", {})
    for (e, nom) in noms.values():
        if nom in cles_nom:
            cles.add(cles_nom[nom])
    if len(ids) > bornes["identifiants"]:
        raisons.append(f"borne:identifiants={len(ids)}>{bornes['identifiants']}")
    if len(entites) > bornes["entites"]:
        raisons.append(f"borne:entites={len(entites)}>{bornes['entites']}")
    if len(cles) > bornes["cles"]:
        raisons.append(f"borne:cles={len(cles)}>{bornes['cles']}")
    if len(langues) > bornes["langues"]:
        raisons.append(f"borne:langues={len(langues)}>{bornes['langues']}")
    if len(feuilles) > bornes["atomes_requete"]:
        raisons.append(f"borne:atomes_requete={len(feuilles)}>{bornes['atomes_requete']}")
    if raisons:
        return None, sorted(set(raisons))

    # Cohérence interne (entrée invalide, non hors-fragment)
    for a, (e, nom) in noms.items():
        if e not in entites:
            raise EntreeInvalide(f"le nom {a} porte sur une entité inconnue : {e}")
        if nom not in cles_nom:
            raise EntreeInvalide(f"cle_de_nom manquante pour la forme de nom {nom!r} (champ « cles »)")
    for (a, b) in distinctions:
        for e in (a, b):
            if e not in entites:
                raise EntreeInvalide(f"distinct porte sur une entité inconnue : {e}")
    p = _Prep()
    p.id = cas.get("id")
    p.faits = faits
    p.ids = ids
    p.entites = entites
    p.noms = {a: (e, cles_nom[nom], a in niees) for a, (e, nom) in noms.items()}
    p.distinctions = distinctions
    p.LT, p.LQ = cas["LT"], cas["LQ"]
    p.arbre = arbre
    vs = set()
    _variables(arbre, vs)
    p.variables = sorted(vs)
    p.postulats = frozenset(f.pid for f in faits if f.genre == "postulat")
    return p, []


def _resoudre_pi(prep, pi):
    if pi == "tous":
        return frozenset(prep.postulats)
    if pi == "vide":
        return frozenset()
    return frozenset(pi)


# ---------------------------------------------------------------------------------------------------------------------
# L'énumération de Adm_Π(V, G) (§ 2.0)
# ---------------------------------------------------------------------------------------------------------------------

class _Union:
    def __init__(self, elems):
        self.p = {e: e for e in elems}

    def trouver(self, e):
        while self.p[e] != e:
            self.p[e] = self.p[self.p[e]]
            e = self.p[e]
        return e

    def unir(self, a, b):
        self.p[self.trouver(a)] = self.trouver(b)


def _partitions(n, interdits):
    """Partitions de {0..n-1} (chaînes à croissance restreinte) où aucune cellule ne contient deux éléments interdits."""
    cell_of = [0] * n
    membres = []

    def rec(k):
        if k == n:
            yield tuple(cell_of), len(membres)
            return
        for c, mem in enumerate(membres):
            if not (interdits[k] & mem):
                mem.add(k)
                cell_of[k] = c
                yield from rec(k + 1)
                mem.discard(k)
        membres.append({k})
        cell_of[k] = len(membres) - 1
        yield from rec(k + 1)
        membres.pop()

    yield from rec(0)


def _feuilles(prep, pi):
    """Génère, pour chaque partition admissible (ι, ρ), l'état de D : pour chaque clé (L, Cle), (dedans, dehors, libres).
    Une partition qui rend contradictoires les contraintes de D n'est pas admissible."""
    certain = lambda f: est_certain(f, pi)
    # ι est constant sur les classes d'alias certains (§ 2.0 : alias(I, J) ⇒ ι(I) = ι(J))
    uf = _Union(prep.ids)
    for f in prep.faits:
        if f.type == "alias" and certain(f):
            uf.unir(f.args[0], f.args[1])
    reps = sorted({uf.trouver(i) for i in prep.ids}, key=str)
    elems = [("i", r) for r in reps] + [("c", e) for e in prep.entites]
    index = {el: k for k, el in enumerate(elems)}
    n = len(elems)
    ind_id = lambda i: index[("i", uf.trouver(i))]
    ind_cl = lambda e: index[("c", e)]
    interdits = [set() for _ in range(n)]
    # distincts(I, J, _) certain ⇒ ι(I) ≠ ι(J) ; distinct(E1, E2) ⇒ ρ(cl(E1)) ≠ ρ(cl(E2))
    for f in prep.faits:
        if f.type == "distincts" and certain(f):
            a, b = ind_id(f.args[0]), ind_id(f.args[1])
            if a == b:
                return
            interdits[a].add(b)
            interdits[b].add(a)
    for (e1, e2) in prep.distinctions:
        a, b = ind_cl(e1), ind_cl(e2)
        if a == b:
            return
        interdits[a].add(b)
        interdits[b].add(a)

    cles_v = set()
    for f in prep.faits:
        if f.type in ("designe", "exhaustif"):
            cles_v.add((f.args[0], f.args[1]))
    cles_g = {(prep.LT, cle) for (e, cle, nie) in prep.noms.values()}
    cles_q = set()
    cq = set()
    _cles_requete(prep.arbre, cq)
    cles_q = {(prep.LQ, c) for c in cq}
    toutes_cles = sorted(cles_v | cles_g | cles_q)

    for cell_of, ncell in _partitions(n, interdits):
        iota = lambda i: cell_of[ind_id(i)]
        rho = lambda e: cell_of[ind_cl(e)]
        etat = {}
        ok = True
        for cle in toutes_cles:
            dedans, dehors, vus = set(), set(), set()
            clos = False
            for f in prep.faits:
                if f.type == "designe" and (f.args[0], f.args[1]) == cle:
                    vus.add(iota(f.args[2]))
                    if certain(f):
                        dedans.add(iota(f.args[2]))
                elif f.type == "exhaustif" and (f.args[0], f.args[1]) == cle and certain(f):
                    clos = True
            if cle[0] == prep.LT:
                for (e, c, nie) in prep.noms.values():
                    if c == cle[1]:
                        (dehors if nie else dedans).add(rho(e))
            if clos:
                # exhaustif(designe(L, C)) ⇒ D(L, C) ⊆ {ι(I) : designe(L, C, I) visible, de tout fondement}
                dehors |= set(range(ncell)) - vus
            if dedans & dehors:
                ok = False
                break
            etat[cle] = (frozenset(dedans), frozenset(dehors), tuple(sorted(set(range(ncell)) - dedans - dehors)))
        if ok:
            yield cell_of, ncell, ind_id, ind_cl, etat


def _eval(arbre, rho_de, sigma, bit, LQ):
    t = arbre[0]
    if t == "et":
        return all(_eval(a, rho_de, sigma, bit, LQ) for a in arbre[1])
    if t == "ou":
        return any(_eval(a, rho_de, sigma, bit, LQ) for a in arbre[1])
    if t == "nom":
        p = rho_de(sigma[arbre[1]])
        return any(bit((LQ, k), p) for k in arbre[2])
    a, b = rho_de(sigma[arbre[1]]), rho_de(sigma[arbre[2]])
    return (a != b) if t == "distincts" else (a == b)


def _bits_atome(arbre, rho_de, sigma, LQ, acc):
    t = arbre[0]
    if t in ("et", "ou"):
        for a in arbre[1]:
            _bits_atome(a, rho_de, sigma, LQ, acc)
    elif t == "nom":
        p = rho_de(sigma[arbre[1]])
        for k in arbre[2]:
            acc.add(((LQ, k), p))


def _nommer(p):
    return f"p{p}"


def _temoin(prep, cell_of, ind_id, ind_cl, etat, affect):
    d = {}
    for cle, (dedans, dehors, libres) in etat.items():
        pers = set(dedans) | {p for (c, p), v in affect.items() if c == cle and v}
        d[f"{cle[0]}/{cle[1]}"] = sorted(_nommer(p) for p in pers)
    return {"iota": {i: _nommer(cell_of[ind_id(i)]) for i in prep.ids},
            "rho": {e: _nommer(cell_of[ind_cl(e)]) for e in prep.entites},
            "D": d}


def _passe(prep, pi, sigmas):
    """Une passe d'énumération sous Π : pour chaque σ, effectifs de mondes où q[σ] est vraie / fausse."""
    res = {tuple(sorted(s.items())): {"nb_mondes": 0, "nb_vrai": 0, "nb_faux": 0, "temoin_vrai": None,
                                       "temoin_faux": None} for s in sigmas}
    nb_part = 0
    for cell_of, ncell, ind_id, ind_cl, etat in _feuilles(prep, pi):
        nb_part += 1
        libres_tot = sum(len(v[2]) for v in etat.values())
        rho_de = lambda e: cell_of[ind_cl(e)]
        for s in sigmas:
            cle_s = tuple(sorted(s.items()))
            bits = set()
            _bits_atome(prep.arbre, rho_de, s, prep.LQ, bits)
            libres = sorted(b for b in bits if b[1] in etat[b[0]][2])
            n_vrai = n_faux = 0
            for vals in itertools.product((False, True), repeat=len(libres)):
                affect = dict(zip(libres, vals))

                def bit(cle, p, affect=affect):
                    dedans, dehors, _ = etat[cle]
                    if p in dedans:
                        return True
                    if p in dehors:
                        return False
                    return affect[(cle, p)]

                v = _eval(prep.arbre, rho_de, s, bit, prep.LQ)
                r = res[cle_s]
                if v:
                    n_vrai += 1
                    if r["temoin_vrai"] is None:
                        r["temoin_vrai"] = _temoin(prep, cell_of, ind_id, ind_cl, etat, affect)
                else:
                    n_faux += 1
                    if r["temoin_faux"] is None:
                        r["temoin_faux"] = _temoin(prep, cell_of, ind_id, ind_cl, etat, affect)
            mult = 2 ** (libres_tot - len(libres))
            r = res[cle_s]
            r["nb_vrai"] += n_vrai * mult
            r["nb_faux"] += n_faux * mult
            r["nb_mondes"] += (n_vrai + n_faux) * mult
    for r in res.values():
        r["vide"] = r["nb_mondes"] == 0
        # S-vraie / S-fausse : « vraie / fausse dans tout W de Adm » (vacuement vrai si Adm est vide, § 2.0)
        r["s_vraie"] = r["nb_faux"] == 0
        r["s_fausse"] = r["nb_vrai"] == 0
        r["verdict"] = ("vide" if r["vide"] else "vraie" if r["s_vraie"] else "fausse" if r["s_fausse"]
                        else "contingente")
    return res


def _normaliser_sigma(prep, sigma):
    for v in prep.variables:
        if v not in sigma:
            raise EntreeInvalide(f"σ ne donne pas de valeur à la variable {v}")
        if sigma[v] not in prep.entites:
            raise EntreeInvalide(f"σ({v}) = {sigma[v]!r} n'est pas une entité du graphe")
    return {v: sigma[v] for v in prep.variables}


def toutes_les_sigmas(prep):
    if not prep.variables:
        return [{}]
    return [dict(zip(prep.variables, c)) for c in itertools.product(prep.entites, repeat=len(prep.variables))]


# ---------------------------------------------------------------------------------------------------------------------
# L'interface publique : évaluation
# ---------------------------------------------------------------------------------------------------------------------

def hors_fragment(cas, bornes=None):
    """Les raisons pour lesquelles ``cas`` est hors fragment (liste vide : dans le fragment)."""
    return _analyser(cas, bornes)[1]


def _rendre_hf(cas, raisons):
    return {"id": cas.get("id"), "statut": "hors_fragment", "raisons": raisons}


def evaluer_instance(cas, sigma, pi="tous", bornes=None):
    """q[σ] sous Π (« tous », « vide » ou un ensemble de postulats) : vide, S-vraie, S-fausse (§ 2.0, § 4.2)."""
    prep, raisons = _analyser(cas, bornes)
    if raisons:
        return _rendre_hf(cas, raisons)
    pi_set = _resoudre_pi(prep, pi)
    s = _normaliser_sigma(prep, sigma)
    r = _passe(prep, pi_set, [s])[tuple(sorted(s.items()))]
    return dict(r, id=prep.id, statut="evalue", sigma=s, pi=sorted(pi_set, key=str))


def evaluer_cas(cas, bornes=None):
    """Toutes les instances q[σ] du cas (σ sur les entités), sous Π_tous et Π_∅ (§ 4.2)."""
    prep, raisons = _analyser(cas, bornes)
    if raisons:
        return _rendre_hf(cas, raisons)
    sigmas = toutes_les_sigmas(prep)
    tous = _passe(prep, frozenset(prep.postulats), sigmas)
    vide = _passe(prep, frozenset(), sigmas)
    instances = []
    for s in sigmas:
        k = tuple(sorted(s.items()))
        instances.append({"sigma": s, "pi_tous": tous[k], "pi_vide": vide[k]})
    return {"id": prep.id, "statut": "evalue", "postulats_de_la_vue": sorted(prep.postulats, key=str),
            "instances": instances}


def nombre_de_mondes(cas, pi="tous", bornes=None):
    """Effectif de Adm_Π (voir l'en-tête : à isomorphisme près des personnes), sur la requête vide d'effet."""
    prep, raisons = _analyser(cas, bornes)
    if raisons:
        raise OracleMondeErreur(f"cas hors fragment : {raisons}")
    sigmas = toutes_les_sigmas(prep)
    if not sigmas:
        return 0
    r = _passe(prep, _resoudre_pi(prep, pi), sigmas[:1])
    return next(iter(r.values()))["nb_mondes"]


# ---------------------------------------------------------------------------------------------------------------------
# K⁻ et alias réfutés (§ 2.0, dernier alinéa)
# ---------------------------------------------------------------------------------------------------------------------

def _vue_du_cas(cas):
    if "vue" in cas:
        return cas["vue"]
    if "faits" in cas and "mode" in cas:
        return vue_par_mode(cas["faits"], cas["mode"])
    raise EntreeInvalide("le cas doit porter « vue », ou « faits » et « mode »")


def aretes_refutees(cas):
    """Les arêtes d'alias non certaines (U, V) telles que les classes d'alias certains de U et de V sont séparées par un
    ``distincts`` certain (§ 2.0, Π_tous). Elles sont fausses dans tout monde de Adm_{Π_tous}."""
    faits = [f for f in (_lire_fait(d) for d in _vue_du_cas(cas)) if f is not None]
    pi = frozenset(f.pid for f in faits if f.genre == "postulat")
    ids = {i for f in faits if f.type in ("alias", "distincts") for i in f.args[:2]}
    uf = _Union(ids)
    for f in faits:
        if f.type == "alias" and est_certain(f, pi):
            uf.unir(*f.args)
    sep = {frozenset((uf.trouver(f.args[0]), uf.trouver(f.args[1])))
           for f in faits if f.type == "distincts" and est_certain(f, pi)}
    return [tuple(f.args) for f in faits
            if f.type == "alias" and not est_certain(f, pi)
            and frozenset((uf.trouver(f.args[0]), uf.trouver(f.args[1]))) in sep]


def k_moins(cas):
    """K⁻ : K privé de ses alias non certains réfutés. Rend une copie du cas dont la vue est la vue de K⁻."""
    refutees = {tuple(a) for a in aretes_refutees(cas)}
    vue = []
    for d in _vue_du_cas(cas):
        f = _lire_fait(d)
        if f is not None and f.type == "alias" and tuple(f.args) in refutees and f.genre == "hypothese":
            continue
        vue.append(d)
    nouveau = {k: v for k, v in cas.items() if k not in ("faits", "mode")}
    nouveau["vue"] = vue
    return nouveau


def identite_fausse_partout(cas, u, v, pi="tous", bornes=None):
    """ι(u) ≠ ι(v) dans tout monde de Adm_Π ? (vacuement vrai si Adm_Π est vide ; ``vide`` est rendu à part)."""
    prep, raisons = _analyser(cas, bornes)
    if raisons:
        return _rendre_hf(cas, raisons)
    for i in (u, v):
        if i not in prep.ids:
            raise EntreeInvalide(f"identifiant inconnu de la vue : {i!r}")
    pi_set = _resoudre_pi(prep, pi)
    nb = 0
    egal = None
    for cell_of, ncell, ind_id, ind_cl, etat in _feuilles(prep, pi_set):
        nb += 1
        if cell_of[ind_id(u)] == cell_of[ind_id(v)]:
            egal = {"iota": {i: _nommer(cell_of[ind_id(i)]) for i in prep.ids}}
            break
    return {"statut": "evalue", "vide": nb == 0, "fausse_partout": egal is None, "temoin_egalite": egal}


# ---------------------------------------------------------------------------------------------------------------------
# Les vérifications du § 2.1 et du § 2.3 (§ 4.2 : « Vérifie S-1, S-2, AFF-2, F3-P2, et mesure S-3, S-4, AFF-3 »)
# ---------------------------------------------------------------------------------------------------------------------

def verifier_f3_p2(cas, sigma, identites=None, bornes=None):
    """F3-P2 (§ 2.3) : une certification perdue par excès de prudence est S-vraie sous Π_tous et l'identité qui la
    bloquait (les arêtes d'alias réfutées, par défaut ; ou ``identites``, une liste de couples) est fausse dans tout
    monde admissible. ``confirme`` est vrai si les deux tiennent. ``vide`` signale une confirmation vacuement vraie."""
    r = evaluer_instance(cas, sigma, "tous", bornes)
    if r["statut"] == "hors_fragment":
        return r
    couples = [tuple(c) for c in (identites if identites is not None else aretes_refutees(cas))]
    ident = []
    for (u, v) in couples:
        x = identite_fausse_partout(cas, u, v, "tous", bornes)
        ident.append({"couple": [u, v], "fausse_partout": x["fausse_partout"]})
    return {"statut": "evalue", "s_vraie": r["s_vraie"], "vide": r["vide"], "identites": ident,
            "confirme": r["s_vraie"] and all(i["fausse_partout"] for i in ident)}


def verifier_resultat(cas, res, bornes=None):
    """Vérifie un résultat du noyau (``res``) contre les mondes admissibles.

    * certification ``etablie`` (« vraie ») : S-1 (S-vraie sous Π_tous, exigé) ; S-3 (Adm_{Π_tous} vide : mesure) ;
      AFF-2 (§ 2.1 : si non S-vraie sous Π_∅, ``postulats`` ≠ ∅ et S-vraie sous Π = ``postulats``, exigé) ;
    * certification ``etablie_sous_hypotheses`` : S-4 (S-vraie : prudence du noyau, comptée par cause, mesure) ;
    * réfutation : S-2 (S-fausse sous Π_tous, exigé) ; AFF-3 (mesure : si non S-fausse sous Π_∅, le noyau a-t-il
      identifié un postulat sous lequel q[σ] est S-fausse ?).
    Les autres statuts ne sont pas concernés."""
    prep, raisons = _analyser(cas, bornes)
    if raisons:
        return _rendre_hf(cas, raisons)
    for k in ("sigma", "genre", "statut"):
        if k not in res:
            raise EntreeInvalide(f"résultat du noyau : champ manquant {k}")
    s = _normaliser_sigma(prep, res["sigma"])
    genre, statut = res["genre"], res["statut"]
    postulats = sorted(res.get("postulats", []), key=str)
    cle_s = tuple(sorted(s.items()))
    tous = _passe(prep, frozenset(prep.postulats), [s])[cle_s]
    out = {"statut": "evalue", "genre": genre, "statut_noyau": statut, "sigma": s, "id": prep.id}
    if genre == "certification":
        if statut == "etablie":
            vide_pi = _passe(prep, frozenset(), [s])[cle_s]
            aff2_ok = vide_pi["s_vraie"]
            if not aff2_ok:
                if postulats:
                    sous = _passe(prep, frozenset(postulats), [s])[cle_s]
                    aff2_ok = sous["s_vraie"]
            out["S-1"] = {"ok": tous["s_vraie"], "temoin_faux": tous["temoin_faux"]}
            out["S-3"] = {"vide": tous["vide"]}
            out["AFF-2"] = {"ok": aff2_ok, "s_vraie_pi_vide": vide_pi["s_vraie"], "postulats": postulats,
                            "postulats_inconnus": sorted(set(postulats) - prep.postulats, key=str)}
        elif statut == "etablie_sous_hypotheses":
            out["S-4"] = {"prudence": tous["s_vraie"], "vide": tous["vide"],
                          "causes": list(res.get("causes") or ["non_renseignee"])}
        else:
            out["non_concerne"] = True
    elif genre == "refutation":
        vide_pi = _passe(prep, frozenset(), [s])[cle_s]
        out["S-2"] = {"ok": tous["s_fausse"], "temoin_vrai": tous["temoin_vrai"], "vide": tous["vide"]}
        aff3 = {"applicable": not vide_pi["s_fausse"], "postulats": postulats, "identifie": False}
        if aff3["applicable"] and postulats:
            sous = _passe(prep, frozenset(postulats), [s])[cle_s]
            aff3["identifie"] = sous["s_fausse"]
        out["AFF-3"] = aff3
    else:
        raise EntreeInvalide(f"genre de résultat inconnu : {genre!r}")
    return out


class Bilan:
    """Compteurs d'une série de cas. Les cas hors fragment sont comptés par raison (§ 4.2), jamais ignorés."""

    def __init__(self):
        self.cas = 0
        self.hors_fragment = 0
        self.raisons_hors_fragment = Counter()
        self.resultats = 0
        self.violations = {"S-1": [], "S-2": [], "AFF-2": []}
        self.s3_vides = 0
        self.s4_par_cause = Counter()
        self.s4_prudence = 0
        self.s4_total = 0
        self.aff3_applicables = 0
        self.aff3_identifies = 0

    def ajouter_cas_hors_fragment(self, raisons, nb_resultats=0):
        self.cas += 1
        self.hors_fragment += 1
        self.resultats += nb_resultats
        self.raisons_hors_fragment.update(raisons)

    def ajouter(self, cas, v):
        if v["statut"] == "hors_fragment":
            self.resultats += 1
            self.raisons_hors_fragment.update(v["raisons"])
            return
        self.resultats += 1
        ident = (cas.get("id"), v["sigma"])
        for k in ("S-1", "S-2", "AFF-2"):
            if k in v and not v[k]["ok"]:
                self.violations[k].append(ident)
        if "S-3" in v and v["S-3"]["vide"]:
            self.s3_vides += 1
        if "S-4" in v:
            self.s4_total += 1
            if v["S-4"]["prudence"]:
                self.s4_prudence += 1
                self.s4_par_cause.update(v["S-4"]["causes"])
        if "AFF-3" in v and v["AFF-3"]["applicable"]:
            self.aff3_applicables += 1
            if v["AFF-3"]["identifie"]:
                self.aff3_identifies += 1

    def vers_dict(self):
        return {"version_o2": VERSION_O2, "cas": self.cas, "hors_fragment": self.hors_fragment,
                "raisons_hors_fragment": dict(self.raisons_hors_fragment), "resultats_verifies": self.resultats,
                "violations": {k: [list(map(str, x)) for x in v] for k, v in self.violations.items()},
                "nb_violations": {k: len(v) for k, v in self.violations.items()},
                "S-3_certifications_vraies_a_mondes_vides": self.s3_vides,
                "S-4": {"certifications_sous_hypotheses": self.s4_total, "dont_s_vraies": self.s4_prudence,
                        "par_cause": dict(self.s4_par_cause)},
                "AFF-3": {"refutations_non_s_fausses_sous_pi_vide": self.aff3_applicables,
                          "dont_postulat_identifie": self.aff3_identifies}}


def verifier_cas(cas, bilan=None, bornes=None):
    """Vérifie tous les ``resultats_noyau`` d'un cas ; met à jour ``bilan``."""
    bilan = bilan if bilan is not None else Bilan()
    resultats = cas.get("resultats_noyau", [])
    raisons = hors_fragment(cas, bornes)
    if raisons:
        bilan.ajouter_cas_hors_fragment(raisons, len(resultats))
        return [_rendre_hf(cas, raisons)]
    bilan.cas += 1
    sorties = []
    for r in resultats:
        v = verifier_resultat(cas, r, bornes)
        bilan.ajouter(cas, v)
        sorties.append(v)
    return sorties


# ---------------------------------------------------------------------------------------------------------------------
# La ligne de commande
# ---------------------------------------------------------------------------------------------------------------------

def charger_cas(chemin):
    """Un fichier JSON (un cas, ou une liste de cas) ou JSONL (un cas par ligne)."""
    with open(chemin, encoding="utf-8") as f:
        texte = f.read()
    try:
        data = json.loads(texte)
        return data if isinstance(data, list) else [data]
    except json.JSONDecodeError:
        return [json.loads(l) for l in texte.splitlines() if l.strip()]


def main(argv=None):
    ap = argparse.ArgumentParser(description="O2 : oracle sémantique par mondes admissibles (campagne A)")
    ap.add_argument("cas", help="fichier JSON ou JSONL de cas")
    ap.add_argument("--sortie", help="fichier JSONL de sortie (défaut : sortie standard)")
    args = ap.parse_args(argv)
    bilan = Bilan()
    sortie = open(args.sortie, "w", encoding="utf-8") if args.sortie else sys.stdout
    try:
        for cas in charger_cas(args.cas):
            e = evaluer_cas(cas)
            e["verifications"] = verifier_cas(cas, bilan)
            sortie.write(json.dumps(e, ensure_ascii=False, sort_keys=True) + "\n")
        sortie.write(json.dumps({"bilan": bilan.vers_dict()}, ensure_ascii=False, sort_keys=True) + "\n")
    finally:
        if args.sortie:
            sortie.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
