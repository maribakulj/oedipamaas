"""Banc différentiel de régression 0.3 : l'oracle de NOYAU 0.3 (oracle_noyau.py) contre les deux moteurs 0.4.

Tire N cas (graine fixe), les écrit dans un seul fichier Prolog, appelle swipl une fois. Le K 0.3 tiré passe par
l'adaptateur historique (docs/NOYAU_0_4.md, § 1.4 : « avec les deux options, et une seule langue, 0.4 doit rendre la vue de
0.3, à la forme des hypothèses près, sauf dans les cas INC-3 »), langue du texte et de la requête : en :
  adaptateur_historique:adapter(K03, [langue(en), exhaustivite(convention_d30), wolf(convention_d30)], K04)
  satisfaction:satisfaire(K04, G, requete(q, F), [langue_requete(en)], resultat(S, _, _))         statut de l'optimisé
  satisfaction:solutions_classees(K04, G, requete(q, F), [langue_requete(en)], Vue)               ses solutions certifiables
  satisfaction_reference:satisfaire_reference(K04, G, requete(q, F), [langue_requete(en)], resultat(S, _, _))
  satisfaction_reference:vue_reference(K04, G, requete(q, F), [langue_requete(en)], Vue)
compare, pour chaque moteur, le statut et l'ensemble des solutions certifiables avec leurs hypothèses, ramenées à la forme
de 0.3 (normaliser_hypothese ; NOYAU_0_4, § 0 E4 et § 2). Un écart est classé : accord, INC-3 (écart déclaré,
regression_03.vue_inc3) ou autre écart (un échec : seuls ceux-là sont comptés par la ligne « désaccords : N »). Écrit les
désaccords (JSON), imprime la distribution des statuts de l'oracle et les écarts, puis minimise le premier désaccord de chaque famille.

Usage : python3 differentiel.py [-n 500] [--graine 20261126] [--jeu oracle|gen] [--sortie CHEMIN]
                                [--sans-minimisation] [--minimiser N] [--depot CHEMIN] [--individus aucun|convention_cle]
  --individus convention_cle : le mode du K avec identifiants individuels de la tranche 2 (docs/NOYAU_0_4.md, § 8 : « Les
                 comparaisons avec 0.3 emploient l'adaptateur avec ses trois options ») : l'adaptateur reçoit en plus
                 individus(convention_cle) (un individu cle(C) par clé, désignation exhaustive par postulat). Sans l'option
                 (défaut, « aucun »), le mode d'avant la tranche 2 : aucun individu, designe/3, alias/2 et distincts/3 vides.
  --inc3-pas inclus|sous : la lecture de « par des pas quelconques » dans INC-3 (regression_03.INC3_LECTURES) ;
  --jeu oracle : le K et le générateur de oracle_noyau.py (types entiers, polysémie, alias non clos, ...) ;
  --jeu gen    : le K des tests génératifs (tests/plunit/connaissances_gen.pl) et la reproduction en Python
                 de leur générateur (genre, portée oeuvre, lemme_a, ...).
"""

from __future__ import annotations

import argparse
import collections
import json
import os
import subprocess
import sys
import tempfile
from dataclasses import replace

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import oracle_noyau as O  # noqa: E402
import regression_03 as R  # noqa: E402

DEPOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))   # la racine du dépôt
# --depot permet de charger les mêmes deux fichiers d'une autre copie du dépôt (par exemple une extraction
# de HEAD), par la même interface.
SATISFACTION = f"{DEPOT}/oedipamaas/socle/satisfaction.pl"
REFERENCE = f"{DEPOT}/oedipamaas/socle/satisfaction_reference.pl"
ADAPTATEUR = f"{DEPOT}/oedipamaas/k/adaptateur_historique.pl"
REP_PLUNIT = f"{DEPOT}/tests/plunit"


def choisir_depot(depot):
    global SATISFACTION, REFERENCE, REP_PLUNIT, ADAPTATEUR
    ADAPTATEUR = f"{depot}/oedipamaas/k/adaptateur_historique.pl"
    SATISFACTION = f"{depot}/oedipamaas/socle/satisfaction.pl"
    REFERENCE = f"{depot}/oedipamaas/socle/satisfaction_reference.pl"
    REP_PLUNIT = f"{depot}/tests/plunit"
SORTIE = os.path.join(tempfile.gettempdir(), "oedipamaas_oracle_desaccords.json")   # hors du dépôt

ADAPTATION_SANS_INDIVIDUS = "[langue(en), exhaustivite(convention_d30), wolf(convention_d30)]"
ADAPTATION_CONVENTION_CLE = "[langue(en), exhaustivite(convention_d30), wolf(convention_d30), individus(convention_cle)]"
ADAPTATION = ADAPTATION_SANS_INDIVIDUS      # le mode (--individus) le remplace : choisir_individus
INDIVIDUS = ("aucun", "convention_cle")


def choisir_individus(mode):
    """Le mode du K : `aucun` (sans individus : l'adaptation de la tranche 1) ou `convention_cle` (NOYAU_0_4, § 8 :
    option individus(convention_cle) de l'adaptateur, un individu par clé). Un autre mode est une erreur : aucun repli."""
    global ADAPTATION
    if mode not in INDIVIDUS:
        raise ValueError(f"mode d'individus inconnu : {mode!r} (connus : {INDIVIDUS})")
    ADAPTATION = ADAPTATION_CONVENTION_CLE if mode == "convention_cle" else ADAPTATION_SANS_INDIVIDUS
LANGUE = "en"      # une seule langue : celle du texte (doc/2 du graphe) et celle de la requête (NOYAU_0_4, § 1.4)

PILOTE = r"""
:- use_module(library(time)).
:- use_module('%(sat)s').
:- use_module('%(ref)s').
:- use_module('%(adaptateur)s', []).
:- use_module('%(k)s', []).

:- adaptateur_historique:adapter(%(km)s, %(adaptation)s, K04), assertz(k04(K04)).

nom_statut(S, N) :- ( compound(S) -> functor(S, N, _) ; N = S ).

%% le terme -> JSON (listes, composés f(a, ...) -> {"f":..., "a":[...]}, atomes et chaînes -> chaînes, entiers) : aucun sens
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

moteur(optimise, K, G, F, N, J) :-
    catch(call_with_time_limit(60,
            (   satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(%(langue)s)], resultat(S, _, _))
            ->  nom_statut(S, N)
            ;   N = echec )),
          _, N = erreur),
    (   N == erreur -> J = null
    ;   catch(call_with_time_limit(60, satisfaction:solutions_classees(K, G, requete(q, F), [langue_requete(%(langue)s)], J)),
              _, J = null) ).
moteur(reference, K, G, F, N, J) :-
    catch(call_with_time_limit(60,
            (   satisfaction_reference:satisfaire_reference(K, G, requete(q, F), [langue_requete(%(langue)s)], resultat(S, _, _))
            ->  nom_statut(S, N)
            ;   N = echec )),
          _, N = erreur),
    (   N == erreur -> J = null
    ;   catch(call_with_time_limit(60, satisfaction_reference:vue_reference(K, G, requete(q, F), [langue_requete(%(langue)s)], J)),
              _, J = null) ).

principal :-
    k04(K),
    forall(cas(I, G, F),
           (   moteur(optimise, K, G, F, S1, J1),
               moteur(reference, K, G, F, S2, J2),
               format("~w\t~w\t~w\t", [I, S1, S2]), json_vue(J1), write('\t'), json_vue(J2), nl,
               flush_output )).

:- initialization((principal, halt), main).
"""


def ecrire_k(rep: str, K) -> str:
    if K.fichier:
        return K.fichier
    chemin = os.path.join(rep, "k_oracle.pl")
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(O.pl_connaissances(K))
    return chemin


def graphe_en_langue(g) -> str:
    """Le graphe de l'oracle (pl_graphe écrit doc(fr, inconnu)) dans la langue unique de la comparaison."""
    return O.pl_graphe(g).replace("doc(fr, inconnu)", f"doc({LANGUE}, inconnu)")


def executer_moteurs(cas: list, K, rep: str) -> list:
    """Un seul fichier Prolog, un seul appel à swipl ; rend, par cas, (statut_optimise, statut_reference, vue_optimise, vue_reference) :
    les vues sont les termes decodés (regression_03.lire_json) de solutions_classees/5 et vue_reference/5, ou None."""
    chemin_k = ecrire_k(rep, K)
    chemin = os.path.join(rep, "cas.pl")
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(":- encoding(utf8).\n")
        f.write(PILOTE % {"sat": SATISFACTION, "ref": REFERENCE, "adaptateur": ADAPTATEUR, "k": chemin_k, "km": K.module,
                          "adaptation": ADAPTATION, "langue": LANGUE})
        for i, (g, q) in enumerate(cas):
            f.write(f"cas({i}, {graphe_en_langue(g)}, {O.pl_formule(q)}).\n")
    env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8")
    p = subprocess.run(["swipl", chemin], cwd=REP_PLUNIT, env=env, capture_output=True, text=True,
                       stdin=subprocess.DEVNULL,
                       timeout=60 + 150 * len(cas))
    res = {}
    for ligne in p.stdout.splitlines():
        parts = ligne.split("\t")
        if len(parts) == 5 and parts[0].isdigit():
            vues = [None if t == "null" or t == '"null"' else R.lire_json(t) for t in parts[3:5]]
            res[int(parts[0])] = (parts[1], parts[2], vues[0], vues[1])
    if len(res) != len(cas):
        sys.stderr.write(p.stderr[-4000:])
        raise RuntimeError(f"swipl n'a rendu que {len(res)} lignes sur {len(cas)}")
    return [res[i] for i in range(len(cas))]


# --- Minimisation -----------------------------------------------------------------------------------------

def _sans_ids(g: O.Graphe, ids: set) -> O.Graphe:
    """Retire des assertions (et tout ce qui s'y rapporte), en gardant un graphe valide."""
    ents = {e for e, _ in g.entites if e not in ids}
    evs = {v for v, _ in g.evenements if v not in ids}
    noms = tuple(x for x in g.noms if x[0] not in ids and x[1] in ents)
    props = tuple(x for x in g.proprietes if x[0] not in ids and x[1] in ents)
    rels = tuple(x for x in g.relations if x[0] not in ids and x[1] in ents and x[3] in ents)
    gardes = ents | evs | {x[0] for x in noms + props + rels}
    alts = []
    for gid, ms in g.alternatives:
        ms2 = tuple(m for m in ms if m in gardes)
        if len(ms2) >= 2:
            alts.append((gid, ms2))
    return O.Graphe(
        entites=tuple(x for x in g.entites if x[0] in ents), noms=noms, proprietes=props,
        evenements=tuple(x for x in g.evenements if x[0] in evs),
        roles=tuple(x for x in g.roles if x[0] in evs and x[2] in ents), relations=rels,
        corefs=tuple(x for x in g.corefs if x[0] in ents and x[1] in ents),
        distincts=tuple(x for x in g.distincts if x[0] in ents and x[1] in ents),
        nombres=tuple(x for x in g.nombres if x[0] in ents),
        qualifs=tuple(x for x in g.qualifs if x[0] in gardes), alternatives=tuple(alts))


def reductions_graphe(g: O.Graphe):
    for i in g.ids_assertions():
        yield _sans_ids(g, {i})
    for champ in ("roles", "corefs", "distincts", "nombres", "alternatives"):
        val = getattr(g, champ)
        for k in range(len(val)):
            yield replace(g, **{champ: val[:k] + val[k + 1:]})
    defaut = O.Qualif()
    for k, (i, q) in enumerate(g.qualifs):
        for attr in ("polarite", "modalite", "portee", "enonciateur"):
            if getattr(q, attr) != getattr(defaut, attr):
                q2 = replace(q, **{attr: getattr(defaut, attr)})
                yield replace(g, qualifs=g.qualifs[:k] + ((i, q2),) + g.qualifs[k + 1:])


def reductions_formule(f):
    if f[0] in ("et", "ou"):
        enfants = f[1]
        for e in enfants:                    # remplacer le nœud par un enfant
            yield e
        for k in range(len(enfants)):        # retirer un enfant
            yield (f[0], enfants[:k] + enfants[k + 1:])
        for k, e in enumerate(enfants):      # réduire un enfant
            for e2 in reductions_formule(e):
                yield (f[0], enfants[:k] + [e2] + enfants[k + 1:])
        if f[0] == "et" and len(enfants) == 1:
            yield enfants[0]


# --- La classification des écarts ---------------------------------------------------------------------------------------------------

def vue_oracle(g, K, q):
    """(statut, solutions comparables, Vue) de l'oracle 0.3 ; statut `mal_formee` si la requête l'est (§ 3)."""
    try:
        v = O.vue(g, K, q)
    except O.MalFormee:
        return "mal_formee", frozenset(), O.Vue("mal_formee")
    return v.statut, R.solutions_oracle(v.certifiables), v


def famille(moteur, so, sm, sols_o, sols_m) -> str:
    """Une étiquette de famille d'écart, pour regrouper et minimiser : le moteur, le statut de l'oracle et du moteur et, quand les
    statuts sont les mêmes, ce qui diffère dans les solutions certifiables (leurs hypothèses, ou leurs substitutions)."""
    if so != sm:
        return f"{moteur}:statut oracle={so} moteur={sm}"
    if {sg for sg, _ in sols_o} != {sg for sg, _ in sols_m}:
        return f"{moteur}:solutions (substitutions) statut={so}"
    cote = "oracle seul" if not (sols_m - sols_o) else "moteur seul" if not (sols_o - sols_m) else "les deux"
    tetes = sorted({h[0] for _, hy in (sols_o ^ sols_m) for h in hy})
    return f"{moteur}:hypotheses statut={so} ({cote} ; {', '.join(tetes) or 'aucune'})"


def classer(g, K, q, ligne, vo=None) -> dict:
    """Classe un cas : pour chaque moteur, `accord`, `inc3` (écart que l'oracle augmenté d'INC-3 explique, et lui seul) ou `autre`.
    Rend {"classe": accord|inc3|autre, "moteurs": {moteur: (classe, famille)}, "oracle": (statut, solutions)}."""
    so, sols_o, v = vo or vue_oracle(g, K, q)
    s1, s2, j1, j2 = ligne
    res, inc3 = {}, None
    for moteur, sm, j in (("optimise", s1, j1), ("reference", s2, j2)):
        sols_m = R.solutions_moteur(j) if j is not None else frozenset()
        if so == "mal_formee":
            # § 3 : une requête mal formée est une erreur de satisfaire/5 ; satisfaire_reference/5 ne contrôle pas la forme
            # (non comparé, comme avant 0.4)
            res[moteur] = ("accord" if moteur == "reference" or sm == "erreur" else "autre",
                           None if moteur == "reference" or sm == "erreur" else f"{moteur}:mal_formee non rejetee ({sm})")
            continue
        if R.comparer_moteur(so, sols_o, sm, sols_m):
            res[moteur] = ("accord", None)
            continue
        if inc3 is None:
            v3 = R.vue_inc3(g, K, q)
            inc3 = (v3.statut, R.solutions_oracle(v3.certifiables))
        if R.comparer_moteur(inc3[0], inc3[1], sm, sols_m):
            res[moteur] = ("inc3", f"{moteur}:INC-3 statut oracle={so} moteur={sm}")
        else:
            res[moteur] = ("autre", famille(moteur, so, sm, sols_o, sols_m))
    classes = [c for c, _ in res.values()]
    classe = "autre" if "autre" in classes else "inc3" if "inc3" in classes else "accord"
    return {"classe": classe, "moteurs": res, "oracle": (so, sols_o), "inc3": inc3, "vue": v}


def minimiser(g, q, cible, K, rep):
    """Réduit (graphe, requête) tant que le cas garde un écart `autre` de la famille `cible`."""
    while True:
        candidats = []
        for g2 in reductions_graphe(g):
            if not O.valider(g2) and O.referents(g2):
                candidats.append((g2, q))
        for q2 in reductions_formule(q):
            if O.bien_formee(q2):
                candidats.append((g, q2))
        if not candidats:
            return g, q
        resultats = executer_moteurs(candidats, K, rep)
        for (g2, q2), r in zip(candidats, resultats):
            c = classer(g2, K, q2, r)
            if any(cl == "autre" and fam == cible for cl, fam in c["moteurs"].values()):
                g, q = g2, q2
                break
        else:
            return g, q


def classes_vue(v):
    """Ce que l'oracle retient (§ 4.4), en clair, pour le JSON."""
    sub = lambda s: {k: (repr(val)) for k, val in sorted(s)}
    return {"certifiables": [{"sigma": sub(s), "hypotheses": [list(h) for h in hy]}
                             for _, s, hy in v.certifiables],
            "contradictoires": [sub(s) for s in v.contradictoires],
            "non_certifiees": [sub(s) for s in v.non_certifiees],
            "fausses": [sub(s) for s in v.fausses]}


def taille(g, q):
    return len(O.pl_graphe(g)) + len(O.pl_formule(q))


def main():
    if "--noyau" in sys.argv and sys.argv[sys.argv.index("--noyau") + 1] == "0.4":
        # NOYAU 0.4 : voir differentiel_04.py (générateur, export, interface d'appel des moteurs)
        import differentiel_04
        i = sys.argv.index("--noyau")
        return differentiel_04.main(sys.argv[1:i] + sys.argv[i + 2:])
    ap = argparse.ArgumentParser()
    ap.add_argument("-n", type=int, default=500)
    ap.add_argument("--graine", type=int, default=20261126)
    ap.add_argument("--jeu", choices=("oracle", "gen"), default="oracle")
    ap.add_argument("--sortie", default=SORTIE)
    ap.add_argument("--sans-minimisation", action="store_true")
    ap.add_argument("--minimiser", type=int, default=5, help="nombre de désaccords à minimiser (un par motif)")
    ap.add_argument("--depot", default=DEPOT)
    ap.add_argument("--individus", choices=INDIVIDUS, default="aucun",
                    help="le mode du K : aucun (défaut, comme avant la tranche 2) ou convention_cle (individus de la tranche 2)")
    ap.add_argument("--inc3-pas", choices=("inclus", "sous"), default="inclus",
                    help="lecture de « par des pas quelconques » (NOYAU_0_4, § 2, INC-3) : pas inclus (défaut) ou tout pas")
    ap.add_argument("--lecture", action="append", default=[],
                    help="cle=valeur : une variante de lecture de l'oracle (oracle_noyau.LECTURES)")
    args = ap.parse_args()
    choisir_depot(args.depot)
    choisir_individus(args.individus)
    R.INC3_LECTURES["pas"] = args.inc3_pas
    for kv in args.lecture:
        cle, val = kv.split("=", 1)
        if cle not in O.LECTURES:
            ap.error(f"lecture inconnue : {cle}")
        O.LECTURES[cle] = {"True": True, "False": False}.get(val, val)
    if args.lecture:
        print("lectures :", O.LECTURES)

    K = O.k_gen(f"{REP_PLUNIT}/connaissances_gen.pl") if args.jeu == "gen" else O.k_de_test()
    cas = list(O.cas_aleatoires(args.graine, args.n, args.jeu))
    vues = []
    for g, q in cas:
        try:
            vues.append(O.vue(g, K, q))
        except O.MalFormee as e:
            vues.append(O.Vue("mal_formee"))
    oracle = [v.statut for v in vues]
    os.makedirs(os.path.dirname(args.sortie), exist_ok=True)
    rep = tempfile.mkdtemp(prefix="differentiel_", dir=os.path.dirname(args.sortie))
    moteurs = executer_moteurs(cas, K, rep)

    classements = [classer(g, K, q, m, (v.statut, R.solutions_oracle(v.certifiables), v))
                   for (g, q), v, m in zip(cas, vues, moteurs)]

    distribution = collections.Counter(oracle)
    print(f"{len(cas)} cas tirés (jeu {args.jeu}, graine {args.graine}), moteurs de {args.depot}")
    print(f"adaptation : {ADAPTATION} (individus : {args.individus}), langue du texte et de la requête : {LANGUE}")
    print("distribution des statuts :")
    d1 = collections.Counter(m[0] for m in moteurs)
    d2 = collections.Counter(m[1] for m in moteurs)
    print(f"  {'statut':26} {'oracle':>7} {'optimisé':>9} {'référence':>10}")
    for s_ in sorted(set(distribution) | set(d1) | set(d2)):
        print(f"  {s_:26} {distribution[s_]:7} {d1[s_]:9} {d2[s_]:10}")
    mf = [(s1, s2) for so, (s1, s2, _, _) in zip(oracle, moteurs) if so == "mal_formee"]
    if mf:
        print(f"requêtes mal formées : {len(mf)} ; erreur du moteur optimisé : {sum(a == 'erreur' for a, _ in mf)} ; "
              f"statuts de la référence : {dict(collections.Counter(b for _, b in mf))} (non comparée)")

    comptes = collections.Counter(c["classe"] for c in classements)
    par_moteur = {m: collections.Counter(c["moteurs"][m][0] for c in classements) for m in ("optimise", "reference")}
    sous_hyp = sum(1 for v in vues if v.statut == "etablie_sous_hypotheses")
    print(f"accords : {comptes['accord']} ; écarts INC-3 : {comptes['inc3']} ; autres écarts : {comptes['autre']} "
          f"(cas ; dont etablie_sous_hypotheses chez l'oracle : {sous_hyp})")
    for m, c in par_moteur.items():
        print(f"  {m:10} accord {c['accord']}  INC-3 {c['inc3']}  autre {c['autre']}")

    desaccords, ecarts_inc3 = [], []
    for i, ((g, q), so, (s1, s2, _, _), c) in enumerate(zip(cas, oracle, moteurs, classements)):
        if c["classe"] == "accord":
            continue
        fiche = {"indice": i, "classe": c["classe"], "oracle": so, "optimise": s1, "reference": s2,
                 "familles": {m: f for m, (cl, f) in c["moteurs"].items() if cl != "accord"},
                 "oracle_classes": classes_vue(vues[i]),
                 "graphe": O.pl_graphe(g), "requete": O.pl_formule(q)}
        if c["classe"] == "autre":
            sols_m = {"optimise": moteurs[i][2], "reference": moteurs[i][3]}
            fiche["difference"] = {m: R.difference(c["oracle"][1], R.solutions_moteur(j)) for m, j in sols_m.items()
                                   if j is not None and c["moteurs"][m][0] == "autre"}
            desaccords.append(fiche)
        else:
            ecarts_inc3.append(fiche)
    familles = collections.Counter(f for d in desaccords for f in d["familles"].values())
    print(f"désaccords : {len(desaccords)}")
    for f, n in familles.most_common():
        print(f"  {n:4}  {f}")
    print(f"écarts INC-3 : {len(ecarts_inc3)} (déclarés : NOYAU_0_4, § 1.4 et § 0 E7)")

    if not args.sans_minimisation:
        vus = set()
        for d in desaccords:
            for m, f in d["familles"].items():
                cl = classements[d["indice"]]["moteurs"][m][0]
                if cl != "autre" or f in vus or len(vus) >= args.minimiser:
                    continue
                vus.add(f)
                g, q = cas[d["indice"]]
                gm, qm = minimiser(g, q, f, K, rep)
                d.setdefault("minimise", {})[f] = {"graphe": O.pl_graphe(gm), "requete": O.pl_formule(qm)}
                print(f"\n# cas {d['indice']} : {f}  (taille {taille(g, q)} -> {taille(gm, qm)})")
                print("  G =", d["minimise"][f]["graphe"])
                print("  F =", d["minimise"][f]["requete"])

    with open(args.sortie, "w", encoding="utf-8") as f:
        json.dump({"jeu": args.jeu, "graine": args.graine, "individus": args.individus, "n": len(cas), "distribution_oracle": dict(distribution),
                   "accords": comptes["accord"], "ecarts_inc3": ecarts_inc3, "desaccords": desaccords},
                  f, ensure_ascii=False, indent=1)
    print(f"\nécrit : {args.sortie}")


if __name__ == "__main__":
    sys.exit(main())
