% Extrait de libelles_lus.pl (lecture seule) : une ligne par partie.
% Colonnes : N, L, Idx, Genre, Texte, Parentheses(~q), Mots (id|forme|lemme|cat|tete|rel ; séparés par ' ¦ ', phrases par ' ¶ ')
:- initialization(principal, main).
principal :-
    getenv(entree, In), getenv(sortie, Out),
    setup_call_cleanup(( open(In, read, S, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]) ),
                       boucle(S, O), ( close(S), close(O) )).
boucle(S, O) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = partie(N, L, I, G, Tx, Ps, Phs)
    ->  mots(Phs, M),
        format(O, '~q\t~q\t~q\t~q\t~q\t~q\t~w~n', [N, L, I, G, Tx, Ps, M]), boucle(S, O)
    ;   boucle(S, O)
    ).
mots(Phs, M) :-
    findall(P, ( member(phrase(Ms), Phs),
                 findall(W, ( member(mot(Id, F, Lm, C, _, H, R, _, _), Ms), format(atom(W), '~w|~w|~w|~w|~w|~w', [Id, F, Lm, C, H, R]) ), Ws),
                 atomic_list_concat(Ws, ' ¦ ', P) ), Ps),
    atomic_list_concat(Ps, ' ¶ ', M).
