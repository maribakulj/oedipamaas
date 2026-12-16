:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
   aggregate_all(count, (av(I,_,_,_,_,_,_,Rs0,_), ( memberchk(divergence_des_langues, Rs0) ; memberchk(collision_de_soeurs(_), Rs0) ), ap(I,_,_,_,_,_,_,Rs1,_), \+ ( member(R, Rs0), ( R = collision_de_soeurs(_) ; R == divergence_des_langues ), \+ memberchk(R, Rs1) ) ), K), format("conservent: ~w~n", [K]),
   aggregate_all(count, (av(I,_,_,_,_,_,_,Rs0,_), member(R, Rs0), ( R = collision_de_soeurs(_) ; R == divergence_des_langues ), ap(I,_,_,_,_,_,_,Rs1,_), \+ memberchk(R, Rs1)), K2), format("perdent une raison C8/C9: ~w~n", [K2]).
