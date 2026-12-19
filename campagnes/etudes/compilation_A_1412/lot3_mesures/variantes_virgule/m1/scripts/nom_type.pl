:- initialization(main, main).
:- use_module(library(occurs)).
main([Idx]) :- open(Idx, read, S, [encoding(utf8)]), R = c(0,''),
    repeat, read_term(S, T, []),
    ( T == end_of_file -> !, R = c(K, E), format("lignes ~w ; exemple ~w~n", [K, E])
    ; T = requete_compilee(N, L, _, Qs, _, compilee, _, _), sub_term(nom(v(V), _), Qs), sub_term(type(v(V), _), Qs)
    -> arg(1, R, K0), K1 is K0+1, nb_setarg(1, R, K1), ( K0 =:= 0 -> format(atom(A), "~w ~w ~w", [N, L, V]), nb_setarg(2, R, A) ; true ), fail
    ; fail ).
