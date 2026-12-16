:- initialization(main, main).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
nom(R, N) :- compound(R), !, functor(R, N, _).
nom(R, R).
cnt(Goal-Tmpl, Titre) :- findall(Tmpl, Goal, Xs), msort(Xs, S), clumped(S, Cl), format("~w: ~q~n", [Titre, Cl]).
main :- current_prolog_flag(argv, [A, B]), lire(A, av), lire(B, ap),
    cnt(( av(I,_,L,_,_,_,compilee,Rs0,_), ap(I,_,_,T,_,_,partielle,Rs1,_), member(possessif_non_lie(_), Rs1), \+ memberchk(possessif_non_lie(_), Rs0) )-(T-L), 'C10 compilee->partielle par type et langue'),
    cnt(( av(I,_,L,_,_,_,compilee,Rs0,_), ap(I,_,_,T,_,_,partielle,Rs1,_), member(possessif_non_lie(_), Rs1), \+ memberchk(possessif_non_lie(_), Rs0), \+ ( member(R, Rs1), \+ memberchk(R, Rs0), nom(R,X), X \== possessif_non_lie ) )-(T-L), 'C10 seule raison'),
    cnt(( av(I,_,L,T,_,_,St0,Rs0,_), St0 \== compilee, ap(I,_,_,_,_,_,St1,Rs1,_), St1 \== compilee, member(possessif_non_lie(_), Rs1), \+ memberchk(possessif_non_lie(_), Rs0) )-(T-L-St0), 'C10 ajoutee a lignes deja non compilee'),
    cnt(( av(I,N,L,_,_,_,partielle,_,_), ap(I,N,L,_,_,_,compilee,_,_), ( L == en -> L2 = fr ; L2 = en ), ap(_,N,L2,_,_,_,St2,Rs2,_), findall(X, (member(R, Rs2), nom(R,X)), X0), sort(X0, X1) )-(St2-X1), 'flips: jumeau'),
    cnt(( av(I,_,L,T,_,_,compilee,_,_), ap(I,_,_,_,_,_,partielle,Rs1,_), member(groupe_lu_comme_union, Rs1) )-(T-L), 'C11 par type').
