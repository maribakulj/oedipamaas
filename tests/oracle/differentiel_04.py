"""Banc différentiel de NOYAU 0.4 (tranche 1) : l'oracle (oracle_noyau_04.py) contre les deux moteurs Prolog, à venir.

Ce module prépare le différentiel sans l'implémenter contre le code des moteurs (qu'il n'a pas lu) :
  1. le générateur : `oracle_noyau_04.cas_aleatoires_04` (deux langues, homographes interlinguistiques et cognats, fondements
     tirés : attesté, postulat, non attesté, contesté ; exhaustivités tirées ; sens ouverts ; K en modes `complet` et
     `attestees_seules` ; gabarits qui éprouvent INC-1 à INC-4) ;
  2. l'export : `exporter(cas, chemin)` écrit un fichier de DONNÉES Prolog au format du harnais de cas_0_4.pl :
        k04_diff(NomK, [att(F) | prop(F) | cont(F) | post(Id, F), ...])               % K complet
        cas_diff(Id, NomK, Mode, LT, LQ, Faits, requete(q, Formule), attendu(Statut, Hyps))
     (graphe en marqueurs neg/1, mod/2, por/2, enon/2 ; Hyps : la liste triée de la première solution certifiable, ou
     sans_objet). Le harnais construit K (le mode `attestees_seules` se dérive du K complet) et le graphe comme pour cas_0_4.pl ;
  3. l'appel (interface prévue, non exécutée ici) : `satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(LQ)], R)` et
     `satisfaction_reference:solutions_classees(K, G, requete(q, F), [langue_requete(LQ)], Vue)` (options en dernier) ;
     `comparer` attend {id: (statut, hypotheses)} par moteur ;
  4. la comparaison : `comparer(oracle, moteur)` : même statut, et, pour `etablie` / `etablie_sous_hypotheses`, mêmes hypothèses.

Usage : python3 differentiel_04.py [-n 500] [--graine 20261206] [--exporter CHEMIN] [--relire]
  --relire : relit l'export par le lecteur de termes et vérifie que l'oracle y rend les mêmes statuts et hypothèses (auto-test du format).
"""
from __future__ import annotations

import argparse
import ast
import collections
import os
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402


def faits_k(K: Q.K04) -> list:
    """Les entrées du harnais (att/prop/cont/post) d'un K, dans un ordre stable."""
    entrees = []
    for f in sorted(K.fond, key=Q.ko):
        fait = f
        fo = K.fond[f]
        if fo[0] == "attestee":
            entrees.append(("att", fait))
        elif fo[0] == "postulat":
            entrees.append(("post", fo[1], fait))
        elif fo[1] == "connaissance_non_attestee":
            entrees.append(("prop", fait))
        else:
            entrees.append(("cont", fait))
    return entrees


def faits_graphe(g: O.Graphe) -> list:
    """Le graphe au format des cas : assertions, puis marqueurs ; passages p_1, p_2, ... distincts."""
    faits, marq = [], []
    n = iter(range(1, 10 ** 6))
    for e, t in g.entites:
        faits.append(("entite", e, t, f"p_{next(n)}"))
    for a, e, nom in g.noms:
        faits.append(("nom", a, e, nom, f"p_{next(n)}"))
    for a, e, p in g.proprietes:
        faits.append(("propriete", a, e, p, f"p_{next(n)}"))
    for v, p in g.evenements:
        faits.append(("evenement", v, p, f"p_{next(n)}"))
    faits += [("role", v, r, e) for v, r, e in g.roles]
    for a, e1, r, e2 in g.relations:
        faits.append(("relation", a, e1, r, e2, f"p_{next(n)}"))
    faits += [("coref", a, b) for a, b in g.corefs] + [("distinct", a, b) for a, b in g.distincts]
    faits += [("nombre", e, k) for e, k in g.nombres]
    for i, q in g.qualifs:
        if q.polarite == "neg":
            marq.append(("neg", i))
        if q.modalite != "affirme":
            marq.append(("mod", i, q.modalite))
        if q.portee != "represente":
            marq.append(("por", i, q.portee))
        if q.enonciateur != O.AUTEUR:
            marq.append(("enon", i, ("cite", q.enonciateur[1])))
    for _, ms in g.alternatives:
        marq.append(("alternative_de", ms[0], ms[1]))
    return faits + marq


def attendu_de(v: Q.Vue04):
    if v.statut == "etablie":
        return Q.Liste(next(h for _, _, h in v.certifiables if not h))
    if v.statut == "etablie_sous_hypotheses":
        return Q.Liste(v.certifiables[0][2])
    return "sans_objet"


def resultat_oracle(c: Q.Cas04):
    try:
        v = Q.vue(c.g, c.K, c.f, c.LT, c.LQ)
        return v.statut, attendu_de(v)
    except O.MalFormee:
        return "mal_formee", "sans_objet"


def exporter(cas: list, chemin: str):
    """Écrit les cas (liste de `Cas04`) et leur résultat d'oracle."""
    vus = {}
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(":- encoding(utf8).\n:- discontiguous k04_diff/2, cas_diff/8.\n")
        for i, c in enumerate(cas):
            kc = c.K_complet or c.K
            nom = vus.get(id(kc))
            if nom is None:
                nom = vus[id(kc)] = f"kd{len(vus)}"
                f.write(f"k04_diff({nom}, [{', '.join(Q.pl(e) for e in faits_k(kc))}]).\n")
            st, hy = resultat_oracle(c)
            gr = ", ".join(Q.pl(x) for x in faits_graphe(c.g))
            f.write(f"cas_diff(g{i}, {nom}, {c.mode}, {c.LT}, {c.LQ}, [{gr}], requete(q, {O.pl_formule(c.f)}), "
                    f"attendu({st}, {Q.pl(hy)})).\n")


def comparer(oracle: dict, moteur: dict) -> list:
    """oracle, moteur : {id: (statut, hypotheses)} ; rend la liste des désaccords (id, oracle, moteur). Une requête mal formée est
    une erreur du moteur."""
    d = []
    for i, (st, hy) in oracle.items():
        m = moteur[i]
        if st == "mal_formee":
            ok = m[0] == "erreur"
        else:
            ok = m[0] == st and (st not in ("etablie", "etablie_sous_hypotheses") or tuple(m[1]) == tuple(hy))
        if not ok:
            d.append((i, (st, hy), m))
    return d


REP_PLUNIT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "plunit")

# L'interface d'appel des moteurs (ajoutée à l'implémentation : elle manquait). Le pilote charge le harnais de tests/plunit
# (construire_k/4 et graphe_de/3 : le K et le graphe « comme le harnais », sans les relire du contrat), les données exportées,
# et pour chaque cas appelle les DEUX moteurs avec l'interface du contrat :
#   satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(LQ)], resultat(S, Els, Complet))
#   satisfaction_reference:satisfaire_reference(K, G, requete(q, F), [langue_requete(LQ)], resultat(S, Els, Complet))
# Le statut et, pour etablie / etablie_sous_hypotheses, les hypothèses de la première preuve (triées) sont comparés, en
# Prolog, à attendu(Statut, Hyps) de l'oracle ; une exception du moteur est le statut « erreur » (celui d'une requête mal formée).
PILOTE = r"""
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module('%(harnais)s', [construire_k/4, graphe_de/3]).
:- use_module('%(sat)s', []).
:- use_module('%(ref)s', []).
:- dynamic k04_diff/2, cas_diff/8.
:- discontiguous k04_diff/2, cas_diff/8.
:- consult('%(donnees)s').

k_diff(Nom, Mode, M) :-
    atomic_list_concat([kd, Nom, Mode], '_', M),
    (   current_module(M) -> true
    ;   k04_diff(Nom, Fs), construire_k(M, Nom, Mode, Fs)
    ).

%% le graphe, comme tests/plunit/test_noyau_semantique.pl (graphe_cas/2) : le marqueur alternative_de(A, B) devient
%% alternative(g_A, [A, B])
graphe_cas(LT, Fs0, G) :-
    exclude([F]>>( F = alternative_de(_, _) ), Fs0, Fs1), graphe_de(LT, Fs1, G0),
    findall(alternative(Gr, [A, B]), ( member(alternative_de(A, B), Fs0), atom_concat(g_, A, Gr) ), Alts),
    append(G0, Alts, G).

resultat(Moteur, K, G, Q, LQ, St, Hy) :-
    catch(( appeler(Moteur, K, G, Q, LQ, resultat(S, Els, _)),
            St = S,
            (   memberchk(S, [etablie, etablie_sous_hypotheses]), member(preuve(_, _, _, _, _, Hs), Els)
            ->  sort(Hs, Hy)
            ;   Hy = sans_objet ) ),
          _, ( St = erreur, Hy = sans_objet )), !.
resultat(_, _, _, _, _, echec, sans_objet).
appeler(moteur, K, G, Q, LQ, R) :- satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R).
appeler(reference, K, G, Q, LQ, R) :- satisfaction_reference:satisfaire_reference(K, G, Q, [langue_requete(LQ)], R).

attendu_ok(mal_formee, _, erreur, _) :- !.
attendu_ok(St, Hy, St, Hy2) :- ( memberchk(St, [etablie, etablie_sous_hypotheses]) -> msort(Hy, A), msort(Hy2, B), A == B ; true ).

pilote :-
    forall(cas_diff(Id, Nom, Mode, LT, LQ, Faits, Q, attendu(St, Hy)),
           (   k_diff(Nom, Mode, K), graphe_cas(LT, Faits, G),
               forall(member(Moteur, [moteur, reference]),
                      (   resultat(Moteur, K, G, Q, LQ, S, H),
                          (   attendu_ok(St, Hy, S, H) -> format("ok(~q, ~q).~n", [Moteur, Id])
                          ;   format("desaccord(~q, ~q, oracle(~q, ~q), obtenu(~q, ~q)).~n", [Moteur, Id, St, Hy, S, H]) ) ))
           )).
:- pilote.
"""


def appeler_moteurs(chemin_donnees: str):
    """Appelle les deux moteurs sur les cas exportés ; rend (nombre de cas comparés par moteur, [lignes de désaccord])."""
    racine = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    with tempfile.TemporaryDirectory(prefix="diff04_") as rep:
        script = os.path.join(rep, "pilote.pl")
        with open(script, "w", encoding="utf-8") as f:
            f.write(PILOTE % {"harnais": f"{REP_PLUNIT}/donnees_noyau04/t_harnais.pl",
                              "sat": f"{racine}/oedipamaas/socle/satisfaction.pl",
                              "ref": f"{racine}/oedipamaas/socle/satisfaction_reference.pl",
                              "donnees": chemin_donnees})
        env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8")
        r = subprocess.run(["swipl", "-g", "halt", script], capture_output=True, text=True, env=env,
                           stdin=subprocess.DEVNULL, timeout=3000)
    if r.returncode != 0:
        raise RuntimeError(r.stderr[-3000:])
    ok = collections.Counter()
    desaccords = []
    for ligne in r.stdout.splitlines():
        if ligne.startswith("ok("):
            ok[ligne[3:ligne.index(",")]] += 1
        elif ligne.startswith("desaccord("):
            desaccords.append(ligne)
    return ok, desaccords


LECTEUR_DIFF = Q.LECTEUR.replace("dump(S, 'cas', cas04(_, _, _, _, _, _, _, _, _, _, _))",
                                 "dump(S, 'cas', cas_diff(_, _, _, _, _, _, _, _))").replace(
    "dump(S, 'k04', k04(_, _))", "dump(S, 'k04', k04_diff(_, _))").replace(
    "dump(S, 'variantes', k04_variante(_, _, _, _)),", "").replace(
    "dump(S, 'mutations', mutation04(_, _, _, _))", "true")


def relire(chemin: str, cas: list) -> int:
    """Auto-test du format : relit le fichier par le lecteur de termes, reconstruit K et le graphe comme le harnais, rejoue
    l'oracle et compare à ce qui est exporté. Rend le nombre de désaccords."""
    with tempfile.TemporaryDirectory(prefix="diff04_") as rep:
        script, sortie = os.path.join(rep, "l.pl"), os.path.join(rep, "o.txt")
        with open(script, "w", encoding="utf-8") as f:
            f.write(LECTEUR_DIFF)
        env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", ORACLE04_ENTREE=chemin, ORACLE04_SORTIE=sortie)
        r = subprocess.run(["swipl", script], capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL,
                           timeout=300)
        if r.returncode != 0:
            raise RuntimeError(r.stderr[-2000:])
        with open(sortie, encoding="utf-8") as f:
            donnees = {k: [Q._vers_termes(t) for t in v] for k, v in ast.literal_eval(f.read()).items()}
    bases = {t[1]: t[2] for t in donnees["k04"]}
    desaccords = 0
    for (_, cid, nomk, mode, LT, LQ, faits, requete, attendu) in donnees["cas"]:
        K = Q.construire_k(list(bases[nomk]), mode, nomk)
        try:
            v = Q.vue(Q.construire_graphe(faits), K, Q.construire_requete(requete), LT, LQ)
            st, hy = v.statut, attendu_de(v)
        except O.MalFormee:
            st, hy = "mal_formee", "sans_objet"
        att = attendu[2]
        if (st, tuple(hy) if hy != "sans_objet" else hy) != (attendu[1], tuple(att) if att != "sans_objet" else att):
            desaccords += 1
    return desaccords


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("-n", type=int, default=500)
    ap.add_argument("--graine", type=int, default=20261206)
    ap.add_argument("--exporter")
    ap.add_argument("--relire", action="store_true")
    ap.add_argument("--sans-moteurs", action="store_true", help="ne pas appeler les moteurs (l'oracle seul)")
    ap.add_argument("--sortie", help="écrit les désaccords (une ligne Prolog chacun)")
    ap.add_argument("--afficher", type=int, default=10, help="nombre de désaccords affichés")
    a = ap.parse_args(argv)
    cas = list(Q.cas_aleatoires_04(a.graine, a.n))
    dist = collections.Counter(resultat_oracle(c)[0] for c in cas)
    print(f"{len(cas)} cas tirés (graine {a.graine}) ; statuts de l'oracle : {dict(dist)}")
    chemin = a.exporter or os.path.join(tempfile.gettempdir(), f"oedipamaas_diff04_{a.graine}_{a.n}.pl")
    exporter(cas, chemin)
    if a.exporter:
        print("écrit :", a.exporter)
        if a.relire:
            print("désaccords après relecture :", relire(a.exporter, cas))
    if not a.sans_moteurs:
        ok, des = appeler_moteurs(chemin)
        print(f"accords : {dict(ok)} ; désaccords : {len(des)}")
        if a.sortie:
            with open(a.sortie, "w", encoding="utf-8") as f:
                f.write("\n".join(des) + "\n")
            print("désaccords écrits :", a.sortie)
        for d in des[:a.afficher]:
            print(" ", d[:600])


if __name__ == "__main__":
    main()
