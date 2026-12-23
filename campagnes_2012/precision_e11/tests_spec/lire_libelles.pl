:- encoding(utf8).
% Lit les faits libelle/3 (fr, en) de la base Iconclass par read_term/2, sans consulter le fichier
% (aucune directive n'est exécutée) ; écrit une ligne TSV par libellé.
:- initialization(principal, main).

principal :-
    current_prolog_flag(argv, [Fichier]),
    set_stream(user_output, encoding(utf8)),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), boucle(S), close(S)).

boucle(S) :-
    read_term(S, T, []),
    (   T == end_of_file
    ->  true
    ;   traiter(T),
        boucle(S)
    ).

traiter(libelle(N, L, Texte)) :-
    (L == fr ; L == en),
    !,
    (   separateur(Texte)
    ->  throw(libelle_avec_separateur(N, L))
    ;   format("~w\t~w\t~w~n", [N, L, Texte])
    ).
traiter(_).

separateur(Texte) :-
    member(C, ['\t', '\n']),
    sub_atom(Texte, _, _, _, C),
    !.
