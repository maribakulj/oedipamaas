:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
   findall(N-L, (av(I,N,L,_,_,_,partielle,Rs0,_), memberchk(divergence_des_langues, Rs0)), P), length(P, K), format("avant: partielle avec divergence: ~w~n", [K]),
   findall(L-Tr, ( av(I,_,L,_,_,_,compilee,_,_), ap(I,_,_,_,_,_,partielle,Rs1,_), ( memberchk(divergence_des_langues, Rs1) -> Tr = divergence ; Tr = autre ) ), Xs), msort(Xs, S), clumped(S, C), format("compilee->partielle (vs apres R1-C13) : ~q~n", [C]),
   findall(L-Tr, ( av(I,N,L,_,_,_,compilee,_,_), ap(I,N,L,_,_,_,partielle,Rs1,_), member(collision_de_soeurs(_), Rs1) ), Ys), msort(Ys, S2), clumped(S2, C2), format("avec collision: ~q~n", [C2]),
   findall(X, (ap(I,N,L,_,_,_,partielle,Rs1,_), memberchk(divergence_des_langues, Rs1)), D), length(D, DK), findall(x, (ap(_,_,_,_,_,_,partielle,Rs2,_), member(collision_de_soeurs(_), Rs2)), E), length(E, EK), format("lignes partielle avec divergence: ~w, avec collision: ~w~n", [DK, EK]).
