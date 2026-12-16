:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
% union_reconnue sans R3 ni R4
old_reconnue(N, L, Ss) :-
    \+ ( member(S, Ss), member(M, S), fidelite:contre_mot(M) ),
    fidelite:noms_propres(Ss, Noms),
    fidelite:segments_de_l_autre(N, L, Autre),
    (   Autre = absente -> true
    ;   Autre = segments(Ss2), fidelite:segments_bruts(N, L, Ss1), length(Ss1, K), length(Ss2, K),
        \+ ( member(S2, Ss2), member(M2, S2), fidelite:contre_mot(M2) ) ),
    \+ fidelite:paire_lexicalisee(L, Ss),
    (   Noms == oui -> fidelite:tetes_proches(L, Ss)
    ;   Autre = segments(_) -> true
    ;   fidelite:tetes_proches(L, Ss) -> true
    ;   fidelite:mots_cles_separes(N, L, Ss) ), !.
segs(N, L, Ss) :- libelles_lus:partie(N, L, 1, _, Net, _, Ph0), requetes_iconclass:analyse_corrigee(L, Net, Ph0, Ph),
    definitions:mots(Ph, Ws0), definitions:defini(Ws0, Ws), definitions:segments_complets(L, Ws, Ss).
go :- lire('/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/impl_r1c13/avant/requetes_index.pl', av),
      lire('/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/impl_r1c13/apres1/requetes_index.pl', ap),
    findall(L-Cat, ( av(I,N,L,_,_,_,compilee,Rs0,_), ap(I,N,L,_,_,_,partielle,Rs1,_), member(coordination_non_resolue(_), Rs1), \+ memberchk(coordination_non_resolue(_), Rs0),
        b_setval(definitions_langue, L), segs(N, L, Ss),
        ( old_reconnue(N, L, Ss) -> true ; Cat0 = vieux ),
        ( nonvar(Cat0) -> Cat = deja_vieux
        ; ( member([mot(_, _, _, 'ADP', _, _, _, _, _)|_], Ss) -> R3a = a ; R3a = '-' ), ( member(S1, Ss), fidelite:a_complement_de(S1), member(S2, Ss), \+ fidelite:a_complement_de(S2) -> R3b = b ; R3b = '-' ), R3 = R3a+R3b,
          ( fidelite:segments_de_l_autre(N, L, segments(Ss2)), fidelite:segments_bruts(N, L, Ss1), length(Ss1, K), length(Ss2, K), fidelite:autre(L, L2), fidelite:paire_lexicalisee(L2, Ss2) -> R4 = r4 ; R4 = '-' ),
          Cat = R3/R4 ) ), Xs),
    msort(Xs, S), clumped(S, Cl), forall(member(X-K, Cl), format("~q ~w~n", [X, K])).
