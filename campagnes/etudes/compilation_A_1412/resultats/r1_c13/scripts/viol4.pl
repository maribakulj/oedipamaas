:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
    forall(( av(I,N,L,_,_,_,compilee,Rs0,_), ap(I,N,L,_,_,_,partielle,Rs1,_), findall(R, (member(R, Rs1), \+ memberchk(R, Rs0)), Nv),
             subtract(Nv, [non_couvert(un), non_couvert(une), non_couvert(one), non_couvert(both), non_couvert(only), non_couvert(two), non_couvert(deux)], Reste),
             Reste \== [], Reste = [non_couvert(_)|_] ),
           format("~w ~w ~q~n", [N, L, Reste])).
