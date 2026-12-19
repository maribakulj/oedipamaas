% feuilles.pl : génère les feuilles d'annotation (format du banc de compilation)
% et la clé de lot, par extraction mécanique depuis iconclass.pl.
% Usage :
%   LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -q outils/feuilles.pl -- gen SRC.tsv SORTIE.md [CLE.tsv]
% SRC.tsv : en-tête puis lignes id, notation, langue (colonnes 1 à 3 utilisées).
% Règles : parents = P tel que enfant(P, N, _) ; sœurs = autres enfants de ces parents,
% triés par rang puis ordre des parents (tri stable) ; enfants = enfant(N, C, Rang), par rang ;
% libellés et mots-clés par langue, dans l'ordre des faits du fichier.

:- encoding(utf8).
:- use_module('/home/user/donnees/banc_compilation/entrees/iconclass.pl').
:- initialization(main, main).

main :-
    current_prolog_flag(argv, Argv),
    dispatch(Argv).

dispatch(['gen', Src, OutF]) :- !, gen(Src, OutF, none).
dispatch(['gen', Src, OutF, OutC]) :- !, gen(Src, OutF, OutC).
dispatch(_) :-
    format(user_error, "usage : feuilles.pl -- gen SRC.tsv SORTIE.md [CLE.tsv]~n", []),
    halt(2).

gen(Src, OutF, OutC) :-
    read_rows(Src, Rows),
    length(Rows, NL),
    format(user_error, "lignes lues : ~w~n", [NL]),
    setup_call_cleanup(open(OutF, write, S, [encoding(utf8)]),
        forall(member(row(Id, N, L), Rows), section(S, Id, N, L)),
        close(S)),
    (   OutC == none
    ->  true
    ;   setup_call_cleanup(open(OutC, write, C, [encoding(utf8)]),
            ( format(C, 'id\tnotation\tlangue\tlot\tstrate_tirage\tquota~n', []),
              forall(member(row(Id, N, L), Rows),
                     format(C, '~w\t~w\t~w\t01\tlot1\tlot1~n', [Id, N, L]))
            ),
            close(C))
    ).

read_rows(Src, Rows) :-
    setup_call_cleanup(open(Src, read, St, [encoding(utf8)]),
        read_lines(St, All),
        close(St)),
    All = [_Header | Lines],
    findall(row(Id, N, L),
            ( member(F, Lines),
              F = [Id0, N0, L0 | _],
              Id0 \== "",
              atom_string(Id, Id0), atom_string(N, N0), atom_string(L, L0)
            ),
            Rows).

read_lines(St, Rows) :-
    read_line_to_string(St, Line),
    (   Line == end_of_file
    ->  Rows = []
    ;   split_string(Line, "\t", "", F),
        Rows = [F | T],
        read_lines(St, T)
    ).

lib(X, L, T) :-
    (   libelle(X, L, T0) -> T = T0 ; T = '(absent)' ).

libelle_line(S, N, L) :-
    lib(N, L, T),
    format(S, '- **Libellé (~w)** : ~w~n', [L, T]).

parents(N, Ps) :-
    findall(P, enfant(P, N, _), Ps0),
    list_to_set(Ps0, Ps).

sisters(N, Ps, Ss) :-
    findall(R-O-S, (nth1(O, Ps, P), enfant(P, S, R), S \== N), Cs),
    keysort(Cs, Sorted),
    pairs_values(Sorted, Vals),
    list_to_set(Vals, Ss).

children(N, Cs) :-
    findall(R-C, enfant(N, C, R), Cs0),
    keysort(Cs0, Sorted),
    pairs_values(Sorted, Cs).

keywords(N, L, Ks) :-
    findall(K, mot_cle(N, L, K), Ks).

entry_line(S, X) :-
    lib(X, en, E), lib(X, fr, F),
    format(S, '  - ~w — en : ~w ; fr : ~w~n', [X, E, F]).

kw_line(S, K) :-
    format(S, '  - ~w~n', [K]).

block_entries(S, Label, [], _) :- !,
    format(S, '- **~w** : aucun~n', [Label]).
block_entries(S, Label, Items, Pred) :-
    format(S, '- **~w** :~n', [Label]),
    forall(member(X, Items), call(Pred, S, X)).

kw_block(S, Label, []) :- !,
    format(S, '- **~w** : aucun~n', [Label]).
kw_block(S, Label, Ks) :-
    format(S, '- **~w** :~n', [Label]),
    forall(member(K, Ks), kw_line(S, K)).

section(S, Id, N, L) :-
    format(S, '### ~w — ~w (~w)~n~n', [Id, N, L]),
    % ordre des libellés : la langue de la section en premier (constaté sur les modèles fr et en)
    (   L == en
    ->  libelle_line(S, N, en), libelle_line(S, N, fr)
    ;   libelle_line(S, N, fr), libelle_line(S, N, en)
    ),
    parents(N, Ps),
    block_entries(S, 'Parent(s)', Ps, entry_line),
    sisters(N, Ps, Ss),
    block_entries(S, 'Sœurs', Ss, entry_line),
    children(N, Cs),
    block_entries(S, 'Enfants', Cs, entry_line),
    keywords(N, en, Ken), kw_block(S, 'Mots-clés (en)', Ken),
    keywords(N, fr, Kfr), kw_block(S, 'Mots-clés (fr)', Kfr),
    format(S, '- **Notes** : non disponibles dans la base~n~n', []).
