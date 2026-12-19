/* fusion_controles.pl : fusion de référence (SPEC_FUSION_M1.md § 2) sur l'index, pour la mesure seulement ; contrôles C8, C9 et
   famille après fusion. Lecture seule, sans K.
   swipl -q -f none fusion_controles.pl -- INDEX DANS_PL FINAL_PL ENFANTS_PL */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(occurs)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- dynamic dans/4, final/2, enfant/3, rq/4.

a_type(Qs, V) :- sub_term(type(v(V), _), Qs), !.
% fusion d'une paire : la variable gardée porte les type ; l'autre est renommée ; le meme est retiré ; doublons retirés
fusionner_paire(X, Y, Q0, Q) :-
    ( a_type(Q0, X) -> G = X, R = Y ; G = Y, R = X ),
    retirer_meme(Q0, X, Y, Q1), renommer(Q1, R, G, Q2), dedoublonner(Q2, Q).
retirer_meme(et(As0), X, Y, et(As)) :- !, exclude([A]>>( A == meme(v(X), v(Y)) ; A == meme(v(Y), v(X)) ), As0, As1), maplist([A0, A1]>>retirer_meme(A0, X, Y, A1), As1, As).
retirer_meme(A, _, _, A).
renommer(v(R), R, G, v(G)) :- !.
renommer(T, R, G, T2) :- compound(T), !, T =.. [F|As], maplist([A, B]>>renommer(A, R, G, B), As, Bs), T2 =.. [F|Bs].
renommer(T, _, _, T).
dedoublonner(et(As0), et(As)) :- !, maplist(dedoublonner, As0, As1), sans_doublon(As1, As).
dedoublonner(A, A).
sans_doublon([], []).
sans_doublon([A|As], [A|Bs]) :- exclude(==(A), As, As1), sans_doublon(As1, Bs).
fusion(N, L, Q0, Q) :- findall(X-Y, dans(N, L, X, Y), Ps), foldl([X-Y, A, B]>>fusionner_paire(X, Y, A, B), Ps, Q0, Q).

vars(Q, Vs) :- findall(V, sub_term(v(V), Q), Vs0), sort(Vs0, Vs).
rels(Q, Rs) :- findall(P, ( member(P, [relation, role, meme]), once(( sub_term(T, Q), compound(T), functor(T, P, _), P \== v )) ), Rs).
racine(Q, F) :- functor(Q, F, _).
forme_c9(Q, c9(F, Rs, NV)) :- racine(Q, F), rels(Q, Rs), vars(Q, Vs), length(Vs, NV).
abstraite(Q, S) :- abstraire(Q, Q1), ( Q1 = et(As) -> msort(As, S) ; S = [Q1] ).
abstraire(v(_), v('_')) :- !.
abstraire(T, T2) :- compound(T), !, T =.. [F|As], maplist(abstraire, As, Bs), T2 =.. [F|Bs].
abstraire(T, T).
parents(N, Ps) :- findall(P, enfant(P, N, _), Ps0), sort(Ps0, Ps).
famille_preds(Q, Ps) :- findall(P, ( sub_term(T, Q), compound(T), functor(T, P, _), memberchk(P, [type, nom, propriete, evenement, role, relation, genre, meme, distincts, nombre]) ), Ps0), sort(Ps0, Ps).

main([Idx, Dans, Final, Enf]) :-
    consult(Dans), consult(Final), load_files(Enf, [module(user)]),
    open(Idx, read, S, [encoding(utf8)]),
    repeat, read_term(S, T, []),
    ( T == end_of_file -> ! ; T = requete_compilee(N, L, _, requete(_, Q), _, St, _, _) -> assertz(rq(N, L, Q, St)), fail ; fail ),
    close(S),
    findall(N-L, ( dans(N, L, _, _) ), NLs0), sort(NLs0, NLs), length(NLs, NbF), format("lignes a fusionner (tout statut) : ~w~n", [NbF]),
    forall(( member(St0, [compilee, partielle, non_prise_en_charge]) ), ( aggregate_all(count, ( member(N1-L1, NLs), rq(N1, L1, _, St0) ), C0), format("  ~w : ~w~n", [St0, C0]) )),
    % contrôles sur toutes les lignes fusionnées : meme restant sur la paire, bien formée au sens minimal
    aggregate_all(count, ( member(N2-L2, NLs), rq(N2, L2, Q2, _), fusion(N2, L2, Q2, F2), dans(N2, L2, X2, Y2), ( sub_term(v(X2), F2), sub_term(v(Y2), F2) ) ), Bad),
    format("lignes fusionnees ou les deux variables restent : ~w~n", [Bad]),
    aggregate_all(count, ( member(N3-L3, NLs), rq(N3, L3, Q3, _), fusion(N3, L3, Q3, F3), sub_term(distincts(v(A), v(A)), F3) ), Refl),
    format("distincts reflexif apres fusion : ~w~n", [Refl]),
    aggregate_all(count, ( member(N3b-L3b, NLs), rq(N3b, L3b, Q3b, _), fusion(N3b, L3b, Q3b, F3b), sub_term(T3, F3b), compound(T3), T3 =.. [_, v(A3), _, v(A3)] ), Refl2),
    format("relation ou role reflexif apres fusion : ~w~n", [Refl2]),
    % C9 : forme des deux langues, avant et après, pour les lignes finales
    forall(( final(N4, L4), rq(N4, L4, Q4, _), fusion(N4, L4, Q4, F4) ),
           (   ( L4 == fr -> L5 = en ; L5 = fr ),
               (   rq(N4, L5, Q5, St5), Q5 \== aucune
               ->  ( dans(N4, L5, _, _) -> fusion(N4, L5, Q5, F5), Fz = fusionnee ; F5 = Q5, Fz = non_fusionnee ),
                   forme_c9(Q4, A4), forme_c9(Q5, A5), forme_c9(F4, B4), forme_c9(F5, B5),
                   ( A4 == A5 -> Av = egales ; Av = differentes ), ( B4 == B5 -> Ap = egales ; Ap = differentes ),
                   format("C9\t~w\t~w\tjumelle ~w ~w\tavant ~w\tapres ~w~n", [N4, L4, St5, Fz, Av, Ap])
               ;   format("C9\t~w\t~w\tjumelle sans suffisante~n", [N4, L4])
               ),
               famille_preds(Q4, P4), famille_preds(F4, Pf4), format("FAM\t~w\t~w\t~w\t~w~n", [N4, L4, P4, Pf4]),
               % C8 : sœurs (même parent, même langue) dont la forme abstraite après fusion égale celle de la ligne
               abstraite(F4, S4), parents(N4, Ps4),
               forall(( member(P, Ps4), enfant(P, N6, _), N6 \== N4, rq(N6, L4, Q6, _), Q6 \== aucune,
                        ( dans(N6, L4, _, _) -> fusion(N6, L4, Q6, F6) ; F6 = Q6 ), abstraite(F6, S4), \+ abstraite(Q6, S4) ),
                      format("C8\t~w\t~w\tnouvelle collision possible avec ~w~n", [N4, L4, N6]))
           )).
