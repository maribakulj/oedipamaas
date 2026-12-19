% D3 : le prédicat textuel du dépôt (lettres_doublees/1) contre l'analyse structurelle d'Iconclass (notation:analyser/2 : niveau double(L)).
% Usage : swipl d3_double_structurel.pl BASE LETTRES_DOUBLEES_DEPOT.pl SORTIE.tsv
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle/notation.pl', Nf), load_files(Nf, []).
main([Base, Pred, Sortie]) :-
    atom_concat(Base, '/iconclass.qlf', Q), load_files(Q, [redefine_module(true)]),
    load_files(Pred, []),
    findall(N, iconclass:n(N), Ns0), sort(Ns0, Ns), length(Ns, NN), must_be(positive_integer, NN),
    open(Sortie, write, S), format(S, "notation\ttextuel\tstructurel\tanalysable~n", []),
    forall(member(N, Ns),
           ( ( user:lettres_doublees(N) -> T = oui ; T = non ),
             (   notation:analyser(N, Niv) -> A = oui, ( is_list(Niv), memberchk(double(_), Niv) -> St = oui ; Niv = composee(Ps), member(P, Ps), memberchk(double(_), P) -> St = oui ; St = non ) ; A = non, St = '?' ),
             format(S, "~w\t~w\t~w\t~w~n", [N, T, St, A]) )),
    close(S).
