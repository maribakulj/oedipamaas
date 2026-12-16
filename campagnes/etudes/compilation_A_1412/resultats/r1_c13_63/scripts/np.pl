:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
   findall(k(St0,St1,Sous,Req), ( av(I,N,L,T,S,Ne,St0,Rs0,Fa), St0 \== compilee, ap(I,N,L,T2,S2,Ne2,St1,Rs1,Fa2), \+ append(Rs0,_,Rs1),
        ( (T,S,Ne,Fa) == (T2,S2,Ne2,Fa2) -> Req = requete_inchangee ; Req = requete_changee ),
        ( forall(member(R, Rs0), memberchk(R, Rs1)) -> Sous = ensemble_prolonge ; Sous = raison_perdue ) ), Ks), msort(Ks, K1), clumped(K1, K2),
   forall(member(K-C, K2), format("~q ~w~n", [K, C])).
