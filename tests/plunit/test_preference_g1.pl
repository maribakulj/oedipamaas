:- encoding(utf8).
/*  G1, la garantie structurelle (docs/POLITIQUE_PREFERENCE.md, § 4.1 point 6, § 4.2, § 4.4, § 6.1 ; décision F-26 (b), 15/12) :
    le noyau ne demande aucune clé de préférence pour un candidat d'atome nom(_, _) ; pour ces atomes l'ordre des candidats est toujours
    l'ordre historique (msort des candidats), quelle que soit la politique. La classe ne dépend que de cet ordre (théorème 1 de l'étude
    formelle) : aucune politique ne peut donc la changer.

    Les politiques de test sont enregistrées à l'exécution (assertz) et retirées en fin de groupe, jamais en production. Chacune note ses
    appels (g1_appel/2) : la forme de l'atome qu'on lui a présenté.
      t_g1_leve_sur_nom      lève une exception sur un atome nom, clé 0 ailleurs
      t_g1_non_close_sur_nom rend une clé non close sur un atome nom, clé 0 ailleurs
      t_g1_prefere_n2        « préfère n2 » (clé 0 pour l'occurrence n2, 1 pour les autres, sur TOUT atome), le témoin de la proposition 2 bis
      t_g1_leve_sur_lexical  lève une exception sur un atome non nom : le contrôle négatif (la politique est encore appelée hors nom)  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).

:- dynamic g1_appel/2.         % g1_appel(Politique, Atome) : chaque appel de cle_candidat/4 reçu par une politique de test

g1_politiques([t_g1_leve_sur_nom, t_g1_non_close_sur_nom, t_g1_prefere_n2, t_g1_leve_sur_lexical]).

g1_cle(P, At, appui(O, _, _, _), C) :- assertz(g1_appel(P, At)), g1_cle_(P, At, O, C).
g1_cle_(t_g1_leve_sur_nom, At, _, C) :- ( At = nom(_, _) -> throw(g1_cle_demandee_pour_un_nom(At)) ; C = 0 ).
g1_cle_(t_g1_non_close_sur_nom, At, _, C) :- ( At = nom(_, _) -> C = _ ; C = 0 ).
g1_cle_(t_g1_prefere_n2, _, O, C) :- ( O == n2 -> C = 0 ; C = 1 ).
g1_cle_(t_g1_leve_sur_lexical, At, _, C) :- ( At = nom(_, _) -> C = 0 ; throw(g1_cle_demandee_hors_nom(At)) ).

g1_enregistrer :-
    g1_retirer,
    forall(( g1_politiques(Ps), member(P, Ps) ),
           (   assertz(preference:politique(P, 1, aucune)),
               assertz(( preference:cle_candidat(P, _, candidat(At, Ap, _, _), C) :- user:g1_cle(P, At, Ap, C) ))
           )).
g1_retirer :-
    retractall(g1_appel(_, _)),
    forall(( g1_politiques(Ps), member(P, Ps) ),
           (   retractall(preference:politique(P, _, _)), retractall(preference:cle_candidat(P, _, _, _)) )).

% le contre-exemple ce_incompletude (docs/POLITIQUE_PREFERENCE.md, § 6.1 bis) : un atome type et deux atomes nom couplés ; sous historique,
% etablie_sous_hypotheses, avec les occurrences e1, n1, n4
g1_k_faits([att(sens(en, n, w, sa)), att(sens(en, n, w, sb)), att(exhaustif(sens(en, n, w))),
            att(sous(sa, t1)), att(sous(sb, t1)),
            att(designe(en, 'AAA', i1)), att(exhaustif(designe(en, 'AAA'))),
            att(designe(en, 'BBB', i2)), att(exhaustif(designe(en, 'BBB'))),
            att(designe(en, 'CCC', i2)), att(exhaustif(designe(en, 'CCC')))]).
g1_scenario(K, G, Q) :-
    K = g1_kce, g1_k_faits(Fs), reconstruire_k(K, K, complet, Fs),
    graphe_de(en, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)], G),
    Q = requete(q, et([type(v(x), t1), nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])])).

g1_run(Pol, K, G, Q, Res) :-
    satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, Q, [langue_requete(en), preference(Pol), budget(inf)], Res).
g1_preuve(Res, P) :- Res = resultat(_, Els, _), include([E]>>( E = preuve(_, _, _, _, _, _) ), Els, [P]).
% les occurrences et les atomes d'une preuve, dans l'ordre des justifications
g1_appuis(preuve(_, _, _, _, Js, _), Os) :-
    findall(At-O, ( member(j(_, At, appui(O, _, _, _)), Js), requetes:atome(At) ), Os).
g1_noms(Os, Ns) :- findall(O, member(nom(_, _)-O, Os), Ns).
g1_vue(Pol, K, G, Q, Vue) :-
    satisfaction:oublier_tables,
    satisfaction:solutions_classees(K, G, Q, [langue_requete(en), preference(Pol)], Vue).

:- begin_tests(pref_g1, [setup(g1_enregistrer), cleanup(g1_retirer)]).

% le point de départ : sous historique, etablie_sous_hypotheses, les noms n1 puis n4
test(historique_de_reference) :-
    g1_scenario(K, G, Q), g1_run(historique, K, G, Q, R), g1_preuve(R, P), g1_appuis(P, Os),
    R = resultat(St, _, _), assertion(St == etablie_sous_hypotheses), g1_noms(Os, Ns), assertion(Ns == [n1, n4]).

% une politique qui lève une exception sur un atome nom n'est jamais appelée sur un nom : pas d'exception, même résultat que historique
test(politique_qui_leve_sur_un_nom_n_est_jamais_appelee_sur_un_nom) :-
    user:retractall(g1_appel(_, _)),
    g1_scenario(K, G, Q), g1_run(historique, K, G, Q, R0),
    g1_run(t_g1_leve_sur_nom, K, G, Q, R1),
    assertion(R1 == R0),
    findall(At, user:g1_appel(t_g1_leve_sur_nom, At), Ats), assertion(\+ ( member(At, Ats), At = nom(_, _) )).
% une clé non close sur un nom : aucune erreur politique_cle_non_close, l'ordre et la classe de historique
test(politique_a_cle_non_close_sur_un_nom_n_est_jamais_appelee_sur_un_nom) :-
    user:retractall(g1_appel(_, _)),
    g1_scenario(K, G, Q), g1_run(historique, K, G, Q, R0),
    g1_run(t_g1_non_close_sur_nom, K, G, Q, R1),
    assertion(R1 == R0),
    findall(At, user:g1_appel(t_g1_non_close_sur_nom, At), Ats), assertion(\+ ( member(At, Ats), At = nom(_, _) )).
% « préfère n2 » (proposition 2 bis) : avant G1, etablie ; sous G1, l'ordre des noms est l'ordre historique, donc le statut de historique
test(la_politique_prefere_n2_ne_change_ni_l_ordre_des_noms_ni_la_classe) :-
    user:retractall(g1_appel(_, _)),
    g1_scenario(K, G, Q), g1_run(historique, K, G, Q, R0), g1_run(t_g1_prefere_n2, K, G, Q, R1),
    R0 = resultat(St0, _, _), R1 = resultat(St1, _, _), assertion(St1 == St0), assertion(St1 == etablie_sous_hypotheses),
    g1_preuve(R0, P0), g1_preuve(R1, P1), g1_appuis(P0, Os0), g1_appuis(P1, Os1),
    g1_noms(Os0, N0), g1_noms(Os1, N1), assertion(N1 == N0), assertion(N1 == [n1, n4]),
    P1 = preuve(_, _, _, _, _, Hs1), P0 = preuve(_, _, _, _, _, Hs0), assertion(Hs1 == Hs0),
    verificateur:verifier(K, G, Q, en, P1, V), assertion(V == accepte),
    findall(At, user:g1_appel(t_g1_prefere_n2, At), Ats), assertion(\+ ( member(At, Ats), At = nom(_, _) )).
% la vue complète (solutions_classees/5) : la même projection {(substitution, classe)} que historique
test(la_vue_classee_est_celle_de_historique_sous_une_politique_qui_varie_sur_les_noms) :-
    g1_scenario(K, G, Q),
    g1_vue(historique, K, G, Q, V0), g1_vue(t_g1_prefere_n2, K, G, Q, V1),
    V0 = vue(Cert0, _, _, _), assertion(Cert0 \== []),
    g1_proj(V0, P0), g1_proj(V1, P1), assertion(P1 == P0).
% le contrôle négatif : hors nom, la politique est toujours appelée (G1 ne restreint que les atomes nom) et son exception remonte telle quelle
test(hors_nom_la_politique_est_encore_appelee, [throws(g1_cle_demandee_hors_nom(_))]) :-
    g1_scenario(K, G, Q), g1_run(t_g1_leve_sur_lexical, K, G, Q, _).
test(hors_nom_la_politique_recoit_des_atomes_type) :-
    user:retractall(g1_appel(_, _)),
    g1_scenario(K, G, Q), g1_run(t_g1_prefere_n2, K, G, Q, _),
    findall(At, user:g1_appel(t_g1_prefere_n2, At), Ats), assertion(Ats \== []), assertion(forall(member(At, Ats), At = type(_, _))).

:- end_tests(pref_g1).

% la projection de la vue : {(sigma, selection, classe)}, et Cmin, NCmin, Fmin tels quels
g1_proj(vue(Cert, C, N, F), proj(Cs, C, N, F)) :-
    findall(S-Sel-Cl, ( member(cert(Cl0, S, Sel), Cert), ( Cl0 == vraie -> Cl = vraie ; Cl = sous_hypotheses ) ), L), msort(L, Cs).
