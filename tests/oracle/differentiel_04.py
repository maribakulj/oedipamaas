"""Banc différentiel de NOYAU 0.4 (tranche 1) : l'oracle (oracle_noyau_04.py) contre les deux moteurs Prolog, à venir.

Ce module prépare le différentiel sans l'implémenter contre le code des moteurs (qu'il n'a pas lu) :
  1. le générateur : `oracle_noyau_04.cas_aleatoires_04` (deux langues, homographes interlinguistiques et cognats, fondements
     tirés : attesté, postulat, non attesté, contesté ; exhaustivités tirées ; sens ouverts ; K en modes `complet` et
     `attestees_seules` ; gabarits qui éprouvent INC-1 à INC-4) ;
  2. l'export : `exporter(cas, chemin)` écrit un fichier de DONNÉES Prolog au format du harnais de cas_0_4.pl :
        k04_diff(NomK, [att(F) | prop(F) | cont(F) | post(Id, F), ...])               % K complet
        k04_diff_lexique_partiel(NomK, [Langue, ...])                                 % seulement si K déclare lexique_partiel (corr. 13)
        cas_diff(Id, NomK, Mode, LT, LQ, Faits, requete(q, Formule), attendu(Statut, Preuves))
     (`k04_diff_lexique_partiel` : les langues L pour lesquelles le K déclare `K:lexique_partiel(L)`, point 13 du contrat ; le pilote
     les ajoute au module de K après `construire_k`, et le K de chaque mode les porte ; sans ce fait, un K sans `lexique_partiel`)
     (graphe en marqueurs neg/1, mod/2, por/2, enon/2 ; Preuves : les preuves de l'oracle, dans l'ordre standard des termes
     `preuve/6` ; la liste vide hors `etablie` et `etablie_sous_hypotheses`). Le harnais construit K (le mode `attestees_seules` se dérive du K complet) et le graphe comme pour cas_0_4.pl ;
  3. l'appel (interface prévue, non exécutée ici) : `satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(LQ)], R)` et
     `satisfaction_reference:solutions_classees(K, G, requete(q, F), [langue_requete(LQ)], Vue)` (options en dernier) ;
     
  4. la comparaison (point 11 du contrat : « Corrections de l'orchestrateur », docs/NOYAU_0_4.md ; « première preuve » n'est
     plus un critère). Trois mesures distinctes, par moteur :
       (a) l'égalité des STATUTS ;
       (b) l'égalité des ENSEMBLES de preuves (pour les résultats dont l'oracle rend des preuves : `etablie`,
           `etablie_sous_hypotheses`) ;
       (c) l'égalité de l'ORDRE des preuves (l'ordre standard des termes `preuve/6`, § 3.4 et § 9).
     Le différentiel ÉCHOUE (code de sortie 1) sur toute différence de (a) ou de (b) ; (c) est rapporté seulement.
     Une preuve est comparée sans son `Id` ni ses `Versions` (les mêmes pour toutes les preuves d'un résultat) :
        p(Regime, Sigma, [j(Chemin, Atome, Appui)...], Hypotheses)
     avec, pour une contrainte, le seul atome `contrainte` (l'oracle ne modélise pas le détail de leur justification).

  5. (tranche 2, `--tranche 2`) les individus et les noms propres (docs/NOYAU_0_4.md, § 6) : le générateur
     `oracle_noyau_04.cas_aleatoires_t2` (individus, alias dont des chaînes longues, distinctions, exhaustivités de désignation tirés ;
     « Pâris » / « Paris » ; homographes interlangues ; K invalides qu'INV-K5 refuse) et les cas de la tranche 1 rejoués avec la
     sémantique de la tranche 2 ; les faits d'individus s'exportent `att(designe(L, Cle, I))`, `att(alias(I1, I2))`,
     `att(distincts(I1, I2, Src))`, `att(exhaustif(designe(L, Cle)))` (le harnais de `cas_0_4.pl`) ; la table des clés (`cle_de_nom`)
     quand elle diffère des majuscules : `k04_diff_cles(NomK, [Nom-Cle, ...])` (le pilote la pose dans le module de K). Un K
     qu'INV-K5 refuse n'est pas envoyé aux moteurs : il est compté à part (« K invalides »). Une quatrième mesure, seulement rapportée :
     (d) l'égalité des ensembles de preuves SANS le lien (le 4e argument de `appui/4`), pour séparer l'écart de forme d'un lien (que le
     contrat ne fixe pas : `designation/3`, `designation_chaine/2`, `designation_par_cle/1`) d'un écart de sémantique.

Usage : python3 differentiel_04.py [-n 500] [--graine 20261206] [--tranche 1|2] [--exporter CHEMIN] [--relire]
  --relire : relit l'export par le lecteur de termes et vérifie que l'oracle y rend les mêmes statuts et hypothèses (auto-test du format).
"""
from __future__ import annotations

import argparse
import ast
import collections
import dataclasses
import os
import re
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


def passages_depuis_faits(faits: list) -> dict:
    """assertion -> passage, d'après les faits du graphe exportés (entite, nom, propriete, evenement, relation) : le graphe de
    l'oracle ne porte pas les passages, que les preuves citent (`appui(Assertion, Entite, Passage, Lien)`)."""
    p = {}
    for f in faits:
        if f[0] in ("entite", "nom", "propriete", "evenement", "relation"):
            p[f[1]] = f[-1]
    return p


def attendu_de(v: Q.Vue04):
    """Les preuves de l'oracle, dans l'ordre standard des termes `preuve/6` (vide hors `etablie` et `etablie_sous_hypotheses`)."""
    return Q.Liste(v.preuves)


def resultat_oracle(c: Q.Cas04):
    try:
        v = Q.vue(c.g, c.K, c.f, c.LT, c.LQ, passages=passages_depuis_faits(faits_graphe(c.g)), tranche=c.tranche)
        return v.statut, attendu_de(v)
    except O.MalFormee:
        return "mal_formee", Q.Liste()
    except Q.KInvalide:
        return "k_invalide", Q.Liste()


def exporter(cas: list, chemin: str):
    """Écrit les cas (liste de `Cas04`) et leur résultat d'oracle. Un cas dont le K est refusé (INV-K5 : `KInvalide`) n'est pas
    écrit (les moteurs ne le reçoivent pas) ; `exporter` rend la liste des identifiants `g<i>` des cas écrits."""
    vus = {}
    ecrits = []
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(":- encoding(utf8).\n:- discontiguous k04_diff/2, k04_diff_lexique_partiel/2, k04_diff_cles/2, cas_diff/8.\n")
        for i, c in enumerate(cas):
            st, ps = resultat_oracle(c)
            if st == "k_invalide":
                continue
            kc = c.K_complet or c.K
            lp = tuple(sorted(c.K.lexique_partiel))                 # corr. 13 : une propriété du K du cas, pas de ses faits
            cles = tuple(sorted(kc.cles_table.items()))             # tranche 2 : cle_de_nom autre que les majuscules
            nom = vus.get((id(kc), lp, cles))
            if nom is None:
                nom = vus[(id(kc), lp, cles)] = f"kd{len(vus)}"
                f.write(f"k04_diff({nom}, [{', '.join(Q.pl(e) for e in faits_k(kc))}]).\n")
                if lp:
                    f.write(f"k04_diff_lexique_partiel({nom}, [{', '.join(lp)}]).\n")
                if cles:
                    f.write(f"k04_diff_cles({nom}, [{', '.join(Q.pl(n) + '-' + Q.pl(c_) for n, c_ in cles)}]).\n")
            gr = ", ".join(Q.pl(x) for x in faits_graphe(c.g))
            f.write(f"cas_diff(g{i}, {nom}, {c.mode}, {c.LT}, {c.LQ}, [{gr}], requete(q, {O.pl_formule(c.f)}), "
                    f"attendu({st}, {Q.pl(ps)})).\n")
            ecrits.append(f"g{i}")
    return ecrits


REP_PLUNIT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "plunit")

# L'interface d'appel des moteurs (ajoutée à l'implémentation : elle manquait). Le pilote charge le harnais de tests/plunit
# (construire_k/4 et graphe_de/3 : le K et le graphe « comme le harnais », sans les relire du contrat), les données exportées,
# et pour chaque cas appelle les DEUX moteurs avec l'interface du contrat :
#   satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(LQ)], resultat(S, Els, Complet))
#   satisfaction_reference:satisfaire_reference(K, G, requete(q, F), [langue_requete(LQ)], resultat(S, Els, Complet))
# Il mesure, par moteur et par cas (point 11 du contrat), trois choses distinctes, et rien d'autre :
#   (a) Statut   : le statut du moteur est celui de l'oracle (une exception du moteur est le statut « erreur », celui d'une
#                  requête mal formée) ;
#   (b) Ensemble : pour `etablie` et `etablie_sous_hypotheses` quand (a) tient : sort/2 des preuves du moteur = sort/2 de
#                  celles de l'oracle ;
#   (c) Ordre    : quand (b) tient : les preuves sont dans le même ordre (l'ordre standard des termes `preuve/6`).
# Une preuve est comparée SANS son Id ni ses Versions (les mêmes pour toutes celles d'un résultat) :
#   p(Regime, Sigma, Justifications, Hypotheses), le détail d'une justification de contrainte étant remplacé par `contrainte`
# (l'oracle ne le modélise pas). Sortie : une ligne res(Moteur, Id, Statut, Ensemble, Ordre). (valeurs 1, 0 ou na) par cas, et
# desaccord/ordre(...) pour le détail de chaque écart.
# Les trois mesures, seules (testées à part : tests/test_oracle_04.py, test_pilote_mesures).
PILOTE_MESURE = r"""
projeter(preuve(_, _, Reg, Sig, Js, Hs), p(Reg, Sig, Js2, Hs)) :- !, maplist(projeter_j, Js, Js2).
projeter(X, element_inattendu(X)).
projeter_j(j(C, A, contrainte(_)), j(C, A, contrainte)) :- !.
projeter_j(J, J).

statut_egal(mal_formee, erreur) :- !.
% un K invalide (§ 6, INV-K5, INV-X1) : le refus des deux côtés est un accord ; le témoin doit être le même : inv_k5(I1, I2) ou
% inv_x1(L, Cle, I), le premier dans l'ordre standard des termes (§ 6 : INV-K5 se contrôle d'abord) ; temoin/3 le rapporte à part
statut_egal(k_invalide(A), k_invalide(B)) :- !, A == B.
statut_egal(S, S).

% (d) tranche 2 : les preuves sans le lien de leurs appuis (le contrat ne fixe pas la forme des liens de désignation)
sans_lien(p(Reg, Sig, Js, Hs), p(Reg, Sig, Js2, Hs)) :- !, maplist(sans_lien_j, Js, Js2).
sans_lien(X, X).
sans_lien_j(j(C, A, appui(As, E, P, _)), j(C, A, appui(As, E, P, lien))) :- !.
sans_lien_j(J, J).
ensemble_sans_lien(Ps0, Ps, H) :-
    maplist(sans_lien, Ps0, A0), maplist(sans_lien, Ps, A1), sort(A0, B0), sort(A1, B1),
    (   B0 == B1 -> H = 1 ; H = 0 ).

mesure(St0, Ps0, St, Ps, Statut, Ens, Ord) :-
    (   statut_egal(St0, St) -> Statut = 1 ; Statut = 0 ),
    (   Statut == 1, memberchk(St0, [etablie, etablie_sous_hypotheses])
    ->  sort(Ps0, A), sort(Ps, B),
        (   A == B -> Ens = 1 ; Ens = 0 ),
        (   Ens == 1 -> ( Ps0 == Ps -> Ord = 1 ; Ord = 0 ) ; Ord = na )
    ;   Ens = na, Ord = na ).

"""

PILOTE = r"""
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module('%(harnais)s', [construire_k/4, graphe_de/3]).
%(chargements)s
:- dynamic k04_diff/2, k04_diff_lexique_partiel/2, k04_diff_cles/2, cas_diff/8.
:- discontiguous k04_diff/2, k04_diff_lexique_partiel/2, k04_diff_cles/2, cas_diff/8.
:- consult('%(donnees)s').

k_diff(Nom, Mode, M) :-
    atomic_list_concat([kd, Nom, Mode], '_', M),
    (   current_module(M) -> true
    ;   k04_diff(Nom, Fs), construire_k(M, Nom, Mode, Fs),
        %% point 13 : K:lexique_partiel(L), pour chaque langue déclarée par les données ; le prédicat est dynamique, vide sans
        %% déclaration (un K qui ne la définit pas vaut lexique_partiel vide)
        dynamic(M:lexique_partiel/1),
        forall(( k04_diff_lexique_partiel(Nom, Ls), member(L, Ls) ), assertz(M:lexique_partiel(L))),
        %% tranche 2 : K:cle_de_nom/2 d'une table (« Pâris » a la clé PARIS), les majuscules sinon (le harnais)
        forall(k04_diff_cles(Nom, Ps),
               (   dynamic(M:cle_table/2), retractall(M:cle_de_nom(_, _)),
                   forall(member(N-C, Ps), assertz(M:cle_table(N, C))),
                   assertz(M:(cle_de_nom(X, C) :- ( cle_table(X, C0) -> C = C0 ; upcase_atom(X, C) ))) ))
    ).

%% le graphe, comme tests/plunit/test_noyau_semantique.pl (graphe_cas/2) : le marqueur alternative_de(A, B) devient
%% alternative(g_A, [A, B])
graphe_cas(LT, Fs0, G) :-
    exclude([F]>>( F = alternative_de(_, _) ), Fs0, Fs1), graphe_de(LT, Fs1, G0),
    findall(alternative(Gr, [A, B]), ( member(alternative_de(A, B), Fs0), atom_concat(g_, A, Gr) ), Alts),
    append(G0, Alts, G).

%(appels)s

resultat(Moteur, K, G, Q, LQ, St, Ps) :-
    catch(( appeler(Moteur, K, G, Q, LQ, resultat(S, Els, _)),
            St = S,
            (   memberchk(S, [etablie, etablie_sous_hypotheses]) -> maplist(projeter, Els, Ps) ; Ps = [] ) ),
          E, (   E = error(k_invalide(T), _) -> St = k_invalide(T), Ps = [] ; St = erreur, Ps = [] )), !.
resultat(_, _, _, _, _, echec, []).

%(mesure)s
pilote :-
    forall(cas_diff(Id, Nom, Mode, LT, LQ, Faits, Q, attendu(St0, Ps0)),
           (   k_diff(Nom, Mode, K), graphe_cas(LT, Faits, G),
               forall(moteur(Moteur),
                      (   resultat(Moteur, K, G, Q, LQ, S, Ps),
                          mesure(St0, Ps0, S, Ps, Statut, Ens, Ord),
                          format("res(~q, ~q, ~q, ~q, ~q).~n", [Moteur, Id, Statut, Ens, Ord]),
                          (   Ens == 0 -> ensemble_sans_lien(Ps0, Ps, H), format("res_h(~q, ~q, ~q).~n", [Moteur, Id, H])
                          ;   true ),
                          (   St0 = k_invalide(_) -> ( S == St0 -> W = 1 ; W = 0 ), format("temoin(~q, ~q, ~q).~n", [Moteur, Id, W])
                          ;   true ),
                          (   ( Statut == 0 ; Ens == 0 )
                          ->  format("desaccord(~q, ~q, oracle(~q, ~q), obtenu(~q, ~q)).~n", [Moteur, Id, St0, Ps0, S, Ps])
                          ;   Ord == 0
                          ->  format("ordre(~q, ~q, oracle(~q), obtenu(~q)).~n", [Moteur, Id, Ps0, Ps])
                          ;   true ) ))
           )).
:- pilote.
"""

# Les moteurs appelés par défaut : (nom, fichier relatif à la racine du dépôt, appel du module).
MOTEURS = (("moteur", "oedipamaas/socle/satisfaction.pl", "satisfaction:satisfaire"),
           ("reference", "oedipamaas/socle/satisfaction_reference.pl", "satisfaction_reference:satisfaire_reference"))


def temoin_refus(c: Q.Cas04):
    """Le terme `k_invalide(T)` que rend l'oracle pour un K refusé, ou None si le K est accepté. T : `inv_k5(I1, I2)` (le fait
    `distincts(I1, I2, _)` violé) ou `inv_x1(L, Cle, I)` (§ 6 ; INV-X1 des désignations). § 6 : « INV-K5 se contrôle d'abord, puis INV-X1 ;
    un K qui viole les deux lève l'erreur d'INV-K5. Dans chacune, le témoin est le premier dans l'ordre standard des termes. »"""
    try:
        erreurs = (c.K_complet or c.K).valider_individus()
    except Q.ErreurK:
        return None
    k5 = [("inv_k5", e[1], e[2]) for e in erreurs if e[0] == "INV-K5"]
    x1 = [("inv_x1", e[1], e[2], e[3]) for e in erreurs if e[0] == "INV-X1"]
    termes = k5 or x1
    return ("k_invalide", min(termes, key=Q.cle_standard)) if termes else None


def cas_refus_inv_x1() -> list:
    """Des K qu'INV-X1 des désignations refuse (aucun générateur n'en produit : un `exhaustif` attesté n'a, au tirage, que des membres
    attestés) : un `exhaustif(designe(L, Cle))` attesté dont un `designe` visible est proposé, postulé ou contesté ; plusieurs
    membres fautifs (le témoin est le premier dans l'ordre standard) ; deux langues."""
    att = lambda f: ("att", f)                                    # noqa: E731
    base = [att(("designe", "fr", "JESUS", "i_a")), att(("designe", "fr", "JESUS", "i_b"))]
    exh = att(("exhaustif", ("designe", "fr", "JESUS")))
    Ks = [base + [("prop", ("designe", "fr", "JESUS", "i_z")), exh],
          base + [("post", "conv", ("designe", "fr", "JESUS", "i_z")), exh],
          base + [("cont", ("designe", "fr", "JESUS", "i_z")), ("prop", ("designe", "fr", "JESUS", "i_c")), exh],
          [att(("designe", "en", "CHRIST", "i_a")), ("prop", ("designe", "en", "CHRIST", "i_k")), att(("exhaustif", ("designe", "en", "CHRIST")))]]
    cas = []
    for k, es in enumerate(Ks):
        K = Q.construire_k(es, "complet", f"x1_{k}")
        L = "en" if k == 3 else "fr"
        g = Q.construire_graphe([("entite", "e1", "homme", "p_e1"), ("nom", "n1", "e1", "jesus", "p_n1")])
        cas.append(Q.Cas04(g, K, ("nom", "x", ["JESUS" if k < 3 else "CHRIST"]), L, L, "complet", False, K, tranche=2))
    return cas


def exporter_refus(cas: list, chemin: str) -> list:
    """Écrit seulement les cas dont K est refusé (INV-K5, INV-X1) : `attendu(k_invalide(Témoin), [])`. Les moteurs doivent lever
    `error(k_invalide(Témoin), _)` : le pilote compare le refus (accord) et le témoin. Rend les identifiants écrits."""
    ecrits = []
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(":- encoding(utf8).\n:- discontiguous k04_diff/2, k04_diff_lexique_partiel/2, k04_diff_cles/2, cas_diff/8.\n")
        for i, c in enumerate(cas):
            t = temoin_refus(c)
            if t is None:
                continue
            kc = c.K_complet or c.K
            cles = tuple(sorted(kc.cles_table.items()))
            f.write(f"k04_diff(kr{i}, [{', '.join(Q.pl(e) for e in faits_k(kc))}]).\n")
            if cles:
                f.write(f"k04_diff_cles(kr{i}, [{', '.join(Q.pl(n) + '-' + Q.pl(c_) for n, c_ in cles)}]).\n")
            gr = ", ".join(Q.pl(x) for x in faits_graphe(c.g))
            f.write(f"cas_diff(r{i}, kr{i}, {c.mode}, {c.LT}, {c.LQ}, [{gr}], requete(q, {O.pl_formule(c.f)}), attendu({Q.pl(t)}, [])).\n")
            ecrits.append(f"r{i}")
    return ecrits


def rapport_refus(mesures: dict) -> tuple:
    """(e) Le refus d'un K invalide : accord (les deux côtés refusent, même famille ; INV-X1 : même témoin) ; le témoin d'INV-K5 est rapporté."""
    echec, lignes = False, []
    for moteur, d in mesures.items():
        n, na = len(d["cas"]), len(d["statut_ecarts"])
        nt, ne = len(d["temoin_total"]), len(d["temoin_ecarts"])
        echec = echec or na > 0
        lignes.append(f"{moteur} : refus de K invalide, accord {n - na}/{n}" + ("" if na == 0 else f"   ÉCARTS : {na}")
                      + f" ; témoin identique {nt - ne}/{nt} (critère pour INV-K5 et INV-X1)")
    return "\n".join(lignes), echec


def appeler_moteurs(chemin_donnees: str, moteurs=MOTEURS, racine: str = None):
    """Appelle les moteurs sur les cas exportés ; rend (mesures, lignes) : `mesures` = {moteur: Counter} (clés : cas, statut,
    ensemble, ordre, ensemble_total, ordre_total, ainsi que « statut_ecarts », « ensemble_ecarts », « ordre_ecarts » : les
    identifiants), `lignes` = les lignes de détail (`desaccord(...)`, `ordre(...)`) du pilote."""
    racine = racine or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    chargements = "\n".join(f":- use_module('{f if os.path.isabs(f) else racine + '/' + f}', [])." for _, f, _ in moteurs)
    appels = "\n".join(f"appeler({n}, K, G, Q, LQ, R) :- {m}(K, G, Q, [langue_requete(LQ)], R)." for n, _, m in moteurs)
    appels += "\n" + "\n".join(f"moteur({n})." for n, _, _ in moteurs)
    with tempfile.TemporaryDirectory(prefix="diff04_") as rep:
        script = os.path.join(rep, "pilote.pl")
        with open(script, "w", encoding="utf-8") as f:
            f.write(PILOTE % {"harnais": f"{racine}/tests/plunit/donnees_noyau04/t_harnais.pl", "chargements": chargements,
                              "appels": appels, "donnees": chemin_donnees,
                              "mesure": PILOTE_MESURE})
        env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8")
        r = subprocess.run(["swipl", "-g", "halt", script], capture_output=True, text=True, env=env,
                           stdin=subprocess.DEVNULL, timeout=3000)
    if r.returncode != 0:
        raise RuntimeError(r.stderr[-3000:])
    mesures = {n: collections.defaultdict(list) for n, _, _ in moteurs}
    lignes = []
    for ligne in r.stdout.splitlines():
        mt = _LIGNE_TEMOIN.fullmatch(ligne)
        if mt:                                                       # (e) un K invalide : le témoin du refus est-il celui de l'oracle ?
            mesures[mt.group(1)]["temoin_total"].append(mt.group(2))
            if mt.group(3) == "0":
                mesures[mt.group(1)]["temoin_ecarts"].append(mt.group(2))
            continue
        mh = _LIGNE_RES_H.fullmatch(ligne)
        if mh:                                                       # (d) : l'ensemble diffère, sans le lien : ... ?
            mesures[mh.group(1)]["sans_lien_total"].append(mh.group(2))
            if mh.group(3) == "0":
                mesures[mh.group(1)]["sans_lien_ecarts"].append(mh.group(2))
            continue
        m = _LIGNE_RES.fullmatch(ligne)
        if m:
            moteur, cid, statut, ens, ordre = m.groups()
            d = mesures[moteur]
            d["cas"].append(cid)
            if statut == "0":
                d["statut_ecarts"].append(cid)
            if ens != "na":
                d["ensemble_total"].append(cid)
                if ens == "0":
                    d["ensemble_ecarts"].append(cid)
            if ordre != "na":
                d["ordre_total"].append(cid)
                if ordre == "0":
                    d["ordre_ecarts"].append(cid)
        elif ligne.startswith(("desaccord(", "ordre(")):
            lignes.append(ligne)
    return mesures, lignes


_LIGNE_RES = re.compile(r"res\((\w+), (\w+), ([01]), ([01]|na), ([01]|na)\)\.")
_LIGNE_RES_H = re.compile(r"res_h\((\w+), (\w+), ([01])\)\.")
_LIGNE_TEMOIN = re.compile(r"temoin\((\w+), (\w+), ([01])\)\.")


def rapport(mesures: dict) -> tuple:
    """Le texte des trois compteurs par moteur, et l'échec (vrai si une différence de (a) ou de (b))."""
    echec, lignes = False, []
    for moteur, d in mesures.items():
        n, na, nb, nc = len(d["cas"]), len(d["statut_ecarts"]), len(d["ensemble_ecarts"]), len(d["ordre_ecarts"])
        echec = echec or na > 0 or nb > 0
        lignes += [f"{moteur} : {n} cas",
                   f"  (a) statuts égaux            : {n - na}/{n}" + ("" if na == 0 else f"   ÉCARTS : {na}"),
                   f"  (b) ensembles de preuves égaux : {len(d['ensemble_total']) - nb}/{len(d['ensemble_total'])}"
                   + ("" if nb == 0 else f"   ÉCARTS : {nb}"
                      + (f" (dont {len(d['sans_lien_ecarts'])} qui subsistent sans le lien des appuis, {len(d['sans_lien_total']) - len(d['sans_lien_ecarts'])} "
                         f"qui ne tiennent qu'à la forme d'un lien)" if d["sans_lien_total"] else "")),
                   f"  (c) ordre des preuves égal   : {len(d['ordre_total']) - nc}/{len(d['ordre_total'])}"
                   + ("" if nc == 0 else f"   (rapporté, n'échoue pas : {nc} écarts)")]
    return "\n".join(lignes), echec


LECTEUR_DIFF = Q.LECTEUR.replace("dump(S, 'cas', cas04(_, _, _, _, _, _, _, _, _, _, _))",
                                 "dump(S, 'cas', cas_diff(_, _, _, _, _, _, _, _))").replace(
    "dump(S, 'k04', k04(_, _))", "dump(S, 'k04', k04_diff(_, _)), dump(S, 'lexique_partiel', k04_diff_lexique_partiel(_, _)), "
                                 "dump(S, 'cles', k04_diff_cles(_, _))").replace(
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
    lexiques = {t[1]: tuple(t[2]) for t in donnees["lexique_partiel"]}
    cles = {t[1]: {n: c for n, c in (p[1:] if p[0] == "-" else p for p in t[2])} for t in donnees["cles"]}
    desaccords = 0
    for (_, cid, nomk, mode, LT, LQ, faits, requete, attendu) in donnees["cas"]:
        K = Q.construire_k(list(bases[nomk]), mode, nomk, lexique_partiel=lexiques.get(nomk, ()), cles=cles.get(nomk))
        tranche = cas[int(cid[1:])].tranche             # le cas g<i> est le i-ième de la liste exportée
        try:
            v = Q.vue(Q.construire_graphe(faits), K, Q.construire_requete(requete), LT, LQ,
                      passages=passages_depuis_faits(faits), tranche=tranche)
            st, ps = v.statut, attendu_de(v)
        except O.MalFormee:
            st, ps = "mal_formee", Q.Liste()
        if (st, tuple(ps)) != (attendu[1], tuple(attendu[2])):
            desaccords += 1
    return desaccords


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("-n", type=int, default=500)
    ap.add_argument("--graine", type=int, default=20261206)
    ap.add_argument("--tranche", type=int, choices=(1, 2), default=1,
                    help="1 : les cas de la tranche 1 (défaut) ; 2 : individus et noms propres (cas_aleatoires_t2, plus les cas de la "
                         "tranche 1 rejoués avec la sémantique de la tranche 2)")
    ap.add_argument("--racine", help="la racine d'un dépôt dont on appelle les moteurs et le harnais (défaut : ce dépôt)")
    ap.add_argument("--exporter")
    ap.add_argument("--relire", action="store_true")
    ap.add_argument("--sans-moteurs", action="store_true", help="ne pas appeler les moteurs (l'oracle seul)")
    ap.add_argument("--sortie", help="écrit le détail des écarts (une ligne Prolog chacun : desaccord(...) pour (a) et (b), ordre(...) pour (c))")
    ap.add_argument("--afficher", type=int, default=10, help="nombre de désaccords affichés")
    a = ap.parse_args(argv)
    cas = list(Q.cas_aleatoires_04(a.graine, a.n))
    if a.tranche == 2:
        cas = ([dataclasses.replace(c, tranche=2) for c in cas] + list(Q.cas_aleatoires_t2(a.graine, a.n))
               + list(Q.cas_aleatoires_t2_double_alias(a.graine, max(1, a.n // 3))))
    dist = collections.Counter(resultat_oracle(c)[0] for c in cas)
    print(f"{len(cas)} cas tirés (graine {a.graine}, tranche {a.tranche}) ; statuts de l'oracle : {dict(dist)}")
    if dist.get("k_invalide"):
        print(f"{dist['k_invalide']} cas dont le K viole INV-K5 : signalés, non envoyés aux moteurs")
    chemin = a.exporter or os.path.join(tempfile.gettempdir(), f"oedipamaas_diff04_{a.graine}_{a.n}.pl")
    exporter(cas, chemin)
    if a.exporter:
        print("écrit :", a.exporter)
        if a.relire:
            print("désaccords après relecture :", relire(a.exporter, cas))
    echec = False
    if not a.sans_moteurs:
        mesures, lignes = appeler_moteurs(chemin, racine=a.racine)
        texte, echec = rapport(mesures)
        print(texte)
        if a.sortie:
            with open(a.sortie, "w", encoding="utf-8") as f:
                f.write("\n".join(lignes) + "\n")
            print("détail des écarts écrit :", a.sortie)
        for d in lignes[:a.afficher]:
            print(" ", d[:600])
        if echec:
            print("ÉCHEC : une différence de (a) statuts ou de (b) ensembles de preuves.")
        refus = [c for c in cas if temoin_refus(c)] + cas_refus_inv_x1()
        if refus:
            chemin_r = os.path.splitext(chemin)[0] + "_refus.pl"
            exporter_refus(refus, chemin_r)
            mesures_r, _ = appeler_moteurs(chemin_r, racine=a.racine)
            texte_r, echec_r = rapport_refus(mesures_r)
            print(texte_r)
            if echec_r:
                print("ÉCHEC : un K invalide n'est pas refusé de la même façon par l'oracle et par un moteur.")
            echec = echec or echec_r
    return 1 if echec else 0


if __name__ == "__main__":
    sys.exit(main())
