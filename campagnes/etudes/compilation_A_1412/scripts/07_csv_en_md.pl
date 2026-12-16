/*  Étude A : met en forme des CSV (séparateur « ; ») en tableaux Markdown. Prolog ; aucune mesure ici.
        swipl scripts/07_csv_en_md.pl DOSSIER_CSV SORTIE.md
    Écrit, pour chaque fichier .csv du dossier (ordre alphabétique), un titre et son tableau. */
:- initialization(main, main).
:- use_module(library(readutil)).
:- use_module(library(lists)).
main :-
    current_prolog_flag(argv, [Dir, Out]),
    directory_files(Dir, Fs0), include([F]>>sub_atom(F, _, _, 0, '.csv'), Fs0, Fs1), msort(Fs1, Fs),
    setup_call_cleanup(open(Out, write, S, [encoding(utf8)]), forall(member(F, Fs), ( directory_file_path(Dir, F, P), tableau(S, F, P) )), close(S)).
tableau(S, F, P) :-
    format(S, "## ~w~n~n", [F]),
    read_file_to_string(P, Str, [encoding(utf8)]), split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    (   Ls = [H|T]
    ->  split_string(H, ";", "", Hs), length(Hs, N), atomic_list_concat(Hs, ' | ', Hj), format(S, "| ~w |~n|", [Hj]),
        forall(between(1, N, _), format(S, "---|", [])), format(S, "~n", []),
        forall(member(L, T), ( split_string(L, ";", "", Cs), ( Cs == [""] -> true ; atomic_list_concat(Cs, ' | ', Lj), format(S, "| ~w |~n", [Lj]) ) ))
    ;   true ),
    format(S, "~n", []).
