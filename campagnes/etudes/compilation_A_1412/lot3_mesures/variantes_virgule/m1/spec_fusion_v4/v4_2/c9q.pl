/* c9q.pl : signature C9 (fidelite:divergence/2 : genre, nombre de variables, présence de relation|role|meme) des lignes
   compilee fusionnées (final.pl) et de leur jumelle, (1) avant fusion, (2) après fusion (fusion de référence σ, paires de
   dans.pl), (3) sur la forme quotient (toutes les classes de meme contractées, des deux côtés). Mesure structurelle.
   swipl -q -f none c9q.pl -- INDEX DANS_PL FINAL_PL */
:- initialization(main, main).
:- use_module(library(occurs)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ugraphs)).
:- dynamic rq/3, dans/4, final/2.
a_type(Q, V) :- sub_term(type(v(V), _), Q), !.
vars(Q, Vs) :- findall(V, sub_term(v(V), Q), Vs0), sort(Vs0, Vs).
rel(Q, Ps, R) :- ( ( sub_term(T, Q), compound(T), functor(T, P, _), memberchk(P, Ps) ) -> R = oui ; R = non ).
genre(Q, G) :- ( Q = ou(_) -> G = ou ; Q = et(_) -> G = et ; G = atome ).
sig(Q, s(G, NV, R)) :- genre(Q, G), vars(Q, Vs), length(Vs, NV), rel(Q, [relation, role, meme], R).
% quotient : nombre de classes du graphe des meme ; relation|role seulement
qsig(Q, s(G, NC, R)) :- genre(Q, G), vars(Q, Vs), findall(A-B, sub_term(meme(v(A), v(B)), Q), Es0),
    findall(B-A, member(A-B, Es0), Es1), append(Es0, Es1, Es), vertices_edges_to_ugraph(Vs, Es, Gr), composantes(Gr, NC),
    rel(Q, [relation, role], R).
composantes(Gr, N) :- vertices(Gr, Vs), comp(Vs, Gr, [], 0, N).
comp([], _, _, N, N).
comp([V|Vs], Gr, Vu, N0, N) :- ( memberchk(V, Vu) -> comp(Vs, Gr, Vu, N0, N) ; reachable(V, Gr, Rs), append(Vu, Rs, Vu1), N1 is N0 + 1, comp(Vs, Gr, Vu1, N1, N) ).
ren(v(V), S, v(W)) :- !, ( memberchk(V-W0, S) -> W = W0 ; W = V ).
ren(T, S, T2) :- compound(T), !, T =.. [F|As], maplist(ren_(S), As, Bs), T2 =.. [F|Bs].
ren(T, _, T).
ren_(S, A, B) :- ren(A, S, B).
est_meme(X, Y, A) :- ( A == meme(v(X), v(Y)) ; A == meme(v(Y), v(X)) ).
rmm(et(As0), Ps, et(As)) :- !, exclude(meme_de(Ps), As0, As1), maplist(rmm_(Ps), As1, As).
rmm(A, _, A).
rmm_(Ps, A, B) :- rmm(A, Ps, B).
meme_de(Ps, A) :- member(X-Y, Ps), est_meme(X, Y, A), !.
dedoub(et(As0), et(As)) :- !, maplist(dedoub, As0, As1), sd(As1, As).
dedoub(A, A).
sd([], []).
sd([A|As], [A|Bs]) :- exclude(==(A), As, As1), sd(As1, Bs).
fusion(N, L, Q0, Q) :- findall(X-Y, dans(N, L, X, Y), Ps), findall(R-G, ( member(X-Y, Ps), ( a_type(Q0, X) -> G = X, R = Y ; G = Y, R = X ) ), S),
    rmm(Q0, Ps, Q1), ren(Q1, S, Q2), dedoub(Q2, Q).
div(s(G1, V1, R1), s(G2, V2, R2), D) :- ( ( memberchk(G1-G2, [ou-et, et-ou]) ; R1 \== R2 ; V1 =\= V2 ) -> D = div ; D = egale ).
main([Idx, Dans, Final]) :-
    consult(Dans), consult(Final),
    findall(N, final(N, _), Ns0), sort(Ns0, Ns),
    open(Idx, read, St, [encoding(utf8)]),
    repeat, read_term(St, T, []),
    ( T == end_of_file -> ! ; T = requete_compilee(N, L, _, requete(_, Q), _, Sx, _, _), memberchk(N, Ns), memberchk(Sx, [compilee, partielle]) -> assertz(rq(N, L, Q)), fail ; fail ),
    close(St),
    forall(final(N, L), (
        ( L == fr -> L2 = en ; L2 = fr ),
        (   rq(N, L, Q), rq(N, L2, T0)
        ->  fusion(N, L, Q, F), ( dans(N, L2, _, _) -> fusion(N, L2, T0, T1), Fz = jumelle_fusionnee ; T1 = T0, Fz = jumelle_non_fusionnee ),
            sig(Q, A), sig(T0, B), div(A, B, Av), sig(F, C), sig(T1, D), div(C, D, Ap), qsig(F, E), qsig(T1, H), div(E, H, Aq),
            format("~w\t~w\tavant ~w\tapres ~w\tquotient ~w\t~w~n", [N, L, Av, Ap, Aq, Fz])
        ;   format("~w\t~w\tsans_jumelle_c9~n", [N, L]) ) )).
