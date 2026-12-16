:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
nom(R, N) :- compound(R), !, functor(R, N, _).
nom(R, R).
voisin(N) :- memberchk(N, [collision_de_soeurs, divergence_des_langues]).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
   findall(K, ( av(I,_,_,_,_,_,St0,Rs0,_), St0 \== compilee, ap(I,_,_,_,_,_,_,Rs1,_), \+ append(Rs0,_,Rs1),
        findall(X, (member(R,Rs0), nom(R,X)), Xs0), sort(Xs0, Xs), ( forall(member(X,Xs), voisin(X)) -> K = voisinage_seul_avant ; K = avait_une_raison_propre ) ), Ks),
   msort(Ks, K1), clumped(K1, K2), print(K2), nl.
