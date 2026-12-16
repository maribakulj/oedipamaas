% Extrait de l'index (lecture seule) : une ligne TSV par compilation.
% Colonnes : notation, langue, type, statut, raisons, famille, Q_s, Q_n (termes ~q sur une ligne).
:- initialization(principal, main).
principal :-
    getenv(entree, In), getenv(sortie, Out),
    setup_call_cleanup(( open(In, read, S, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]) ),
                       boucle(S, O), ( close(S), close(O) )).
boucle(S, O) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Qs, Qn, St, R, F)
    ->  format(O, '~q\t~q\t~q\t~q\t~q\t~q\t~q\t~q~n', [N, L, Ty, St, R, F, Qs, Qn]), boucle(S, O)
    ;   boucle(S, O)
    ).
