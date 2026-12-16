:- dynamic ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
lien(v0, As, E) :- fidelite:lie_a_une_autre(As, E).
lien(v1, As, E) :- member(A, As), ( A = relation(X, _, Y) ; A = meme(X, Y) ), ( X == E, Y \== E ; Y == E, X \== E ), !.
lien(v4, As, E) :- member(A, As), ( A = relation(X, _, Y) ; A = meme(X, Y) ), ( X == E, Y \== E ; Y == E, X \== E ), !.
lien(v4, As, E) :- member(role(X, _, Y), As), X == E, Y \== E, !.
v(Var, L, As, Ms, M) :-
    arg(6, M, Hid), Hid > 0, member(Mh, Ms), arg(1, Mh, Hid),
    fidelite:formes_du_mot(L, Mh, Fs), member(A, As), fidelite:porte_le_nom(A, Fs, E), lien(Var, As, E), !.
go :- lire('/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/impl_r1c13/apres1/requetes_index.pl', ap),
    forall(member(Var, [v0, v1, v4, v3]),
      ( findall(N-L, ( ap(_,N,L,_,requete(_, F),_,compilee,_,_), requetes:atomes(F, As0), findall(A, member(_-A, As0), As),
                       fidelite:partie_lue(N, L, Ph), member(phrase(Ms), Ph), member(M, Ms), fidelite:possessif(M, _),
                       ( Var == v3 -> true ; \+ v(Var, L, As, Ms, M) ) ), Xs0), sort(Xs0, Xs), length(Xs, K),
        findall(L, member(_-L, Xs), Ls), msort(Ls, Ls1), clumped(Ls1, Cl),
        format("~w : encore compilee et flaguee: ~w ~w~n", [Var, K, Cl]),
        ( Var == v4 -> forall(( member(X, Xs), memberchk(X, ['42B541'-fr]) ), format("   42B541 fr flague~n")) ; true ) )).
