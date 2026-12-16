:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
nom(R, N) :- compound(R), !, functor(R, N, _).
nom(R, R).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
    findall(Cat, ( av(I,N,L,T,S,Ne,St0,Rs0,Fa), ap(I,N,L,T2,S2,Ne2,St1,Rs1,Fa2), St0 \== compilee, (T-S-Ne-St0-Rs0-Fa) \== (T2-S2-Ne2-St1-Rs1-Fa2),
        ( St1 == compilee -> Cat = devient_compilee(RN) ; Cat = autre(St0, St1, Dif) ),
        findall(X, ( member(R, Rs0), \+ memberchk(R, Rs1), nom(R, X) ), Perdus0), sort(Perdus0, Perdus),
        findall(X, ( member(R, Rs1), \+ memberchk(R, Rs0), nom(R, X) ), Gagnes0), sort(Gagnes0, Gagnes),
        RN = Perdus, Dif = perdus(Perdus)-gagnes(Gagnes) ), Cs),
    msort(Cs, Ss), clumped(Ss, Cl), forall(member(C-K, Cl), format("~q ~w~n", [C, K])).
