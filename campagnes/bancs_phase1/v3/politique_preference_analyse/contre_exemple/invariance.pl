/* Analyse (brouillon, aucun fichier du dépôt modifié) : on remplace EN MÉMOIRE le rangement des candidats
   (satisfaction:candidats_d_atome/4) par des départages adverses à L fixé, et l'on compare, sur les cas de tranche 1 du
   harnais, les statuts, les projections (Sigma, classe vraie|sous_hypotheses) des certifiables, et le verdict du vérificateur.
   swipl invariance.pl */
:- encoding(utf8).
:- initialization(main, main).
:- use_module('/home/user/oedipamaas-pref-wt/tests/plunit/donnees_noyau04/t_harnais').
:- use_module('/home/user/oedipamaas-pref-wt/oedipamaas/socle/satisfaction').
:- use_module('/home/user/oedipamaas-pref-wt/oedipamaas/socle/verificateur').
:- use_module(library(apply)).
:- use_module(library(lists)).

:- dynamic mode_/1.
mode_(historique).

installer :-
    abolish(satisfaction:candidats_d_atome/5),
    satisfaction:assertz((candidats_d_atome(K, M, S, A, Ai-Cs) :-
        satisfaction:lie(A, S, Ai), \+ satisfaction:appui(K, M, Ai, neg, _, _),
        findall((L-Hs)-Ap, ( satisfaction:appui_sain(K, M, Ai, Ap), satisfaction:hypotheses_d_appui(K, M, Ai, Ap, Hs), length(Hs, L) ), Cs0),
        Cs0 \== [], user:ranger(Cs0, Cs))).

% historique : msort ; inverse : L croissant, le reste décroissant ; hache : L, puis un hachage du candidat
ranger(Cs0, Cs) :- mode_(Mo), ranger(Mo, Cs0, Cs).
ranger(historique, Cs0, Cs) :- msort(Cs0, Cs).
ranger(inverse, Cs0, Cs) :- findall(L-(Neg-C), ( member(C, Cs0), C = (L-_)-_, Neg = C ), P0),
    msort(P0, P1), group_pairs_by_key(P1, G), findall(C, ( member(_-Cl, G), pairs_values(Cl, Vs), reverse(Vs, Rv), member(C, Rv) ), Cs).
ranger(hache(Gr), Cs0, Cs) :- findall(k(L, H, C), ( member(C, Cs0), C = (L-_)-_, term_hash(Gr-C, H) ), P0), msort(P0, P1),
    findall(C, member(k(_, _, C), P1), Cs).

projection(K, G, Q, LQ, St-Proj-Vs-NH) :-
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ), budget(inf)], resultat(St, Els, _)),
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)], vue(Cert, C, N, F)),
    findall(S-Cl, ( member(cert(Cl0, S, _), Cert), ( Cl0 == vraie -> Cl = vraie ; Cl = sous_hypotheses ) ), P0), msort(P0, P1),
    Proj = P1-C-N-F,
    findall(V, ( member(P, Els), P = preuve(_, _, _, _, _, _), verificateur:verifier(K, G, Q, LQ, P, V) ), Vs),
    findall(H, ( member(cert(sous_hypotheses(H), _, _), Cert) ), Hss), maplist(length, Hss, NH).

main :-
    installer,
    findall(Id, t_harnais:cas_tranche_1(Id), Ids),
    length(Ids, NI), format("cas : ~d~n", [NI]),
    Modes = [inverse, hache(1), hache(2), hache(3)],
    forall(member(Mo, Modes), ( nb_setval(c, s(0, 0, 0, 0, 0)), true )),
    forall(member(Mo, Modes),
      (   aggregate_all(count, member(_, Ids), _),
          findall(r(Id, Ok, Rej, Dh), ( member(Id, Ids),
                  catch(( t_harnais:preparer(Id, K, G, Q, _, LQ, _),
                          retractall(mode_(_)), assertz(mode_(historique)), satisfaction:oublier_tables, projection(K, G, Q, LQ, St0-P0-V0-H0),
                          retractall(mode_(_)), assertz(mode_(Mo)), satisfaction:oublier_tables, projection(K, G, Q, LQ, St1-P1-V1-H1),
                          ( St0 == St1, P0 == P1 -> Ok = 1 ; Ok = 0, format("  ECART ~w ~w : ~w / ~w~n", [Mo, Id, St0, St1]) ),
                          ( forall(member(V, V1), V == accepte), forall(member(V, V0), V == accepte) -> Rej = 0 ; Rej = 1, format("  REJET ~w ~w ~q ~q~n", [Mo, Id, V0, V1]) ),
                          sum_list(H0, S0), sum_list(H1, S1), Dh is S1 - S0 ),
                        E, ( format("  exception ~w ~q~n", [Id, E]), Ok = 0, Rej = 0, Dh = 0 )) ), Rs),
          aggregate_all(count, member(r(_, 1, _, _), Rs), NOk), aggregate_all(count, member(r(_, _, 1, _), Rs), NRej),
          aggregate_all(count, ( member(r(_, _, _, D), Rs), D =\= 0 ), NDh),
          aggregate_all(count, ( member(r(_, _, _, D), Rs), D > 0 ), NPlus),
          format("~w : statuts et projections identiques ~d/~d ; rejets ~d ; cas où le total d'hypothèses change ~d (en hausse ~d)~n", [Mo, NOk, NI, NRej, NDh, NPlus]) )).
