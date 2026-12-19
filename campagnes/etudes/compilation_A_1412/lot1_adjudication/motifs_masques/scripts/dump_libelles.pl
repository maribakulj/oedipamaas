% dump_libelles.pl : lit les faits partie/5+ de libelles_lus.pl et écrit,
% pour chaque partie de genre 'propre' d'indice 1, une ligne TSV :
%   notation, langue, libellé.
% Usage : swipl -q -f none -g main -t halt dump_libelles.pl -- ENTREE SORTIE
:- initialization(main, main).

main([In, Out]) :-
    open(In, read, S, [encoding(utf8)]),
    open(Out, write, O, [encoding(utf8)]),
    loop(S, O, 0, 0, N, K),
    close(S), close(O),
    format(user_error, "faits partie lus : ~d ; propre/1 écrits : ~d~n", [N, K]).

loop(S, O, N0, K0, N, K) :-
    read_term(S, T, []),
    (   T == end_of_file
    ->  N = N0, K = K0
    ;   N1 is N0 + 1,
        (   T = partie(Not, Lg, 1, propre, Lib, _, _)
        ->  K1 is K0 + 1,
            atom_string(Lib, LibS),
            format(O, "~w\t~w\t~s~n", [Not, Lg, LibS])
        ;   K1 = K0
        ),
        loop(S, O, N1, K1, N, K)
    ).
