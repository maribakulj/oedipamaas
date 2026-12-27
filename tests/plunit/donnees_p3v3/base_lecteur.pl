/*  Lancé par arbre_de_base:lancer_sur_la_base/4 : le lecteur de l'arbre de base sur des cas cas(I, Langue, Texte,
    Phrases) ; argument facultatif : le lexique des noms joints de la base (noms_joints_index.pl). Sortie : res(I, Faits) ou res(I, echec).  */
:- encoding(utf8).
:- use_module(library(lists)).

main :-
    arguments(D, FE, FS, Lex),
    directory_file_path(D, 'tests/plunit', T), working_directory(_, T),
    directory_file_path(D, 'oedipamaas/socle/interpretation.pl', I), use_module(I, []),
    ( Lex == aucun -> true ; use_module(Lex, []) ),
    setup_call_cleanup(open(FE, read, SE, [encoding(utf8)]), lire(SE, Cas), close(SE)),
    setup_call_cleanup(open(FS, write, SS, [encoding(utf8)]),
                       forall(member(cas(Id, La, Texte, Ph), Cas),
                              ( ( interpretation:interpreter(Texte, La, description, Ph, Fs0) -> Fs = Fs0 ; Fs = echec ),
                                format(SS, "~q.~n", [res(Id, Fs)]) )),
                       close(SS)).
arguments(D, FE, FS, Lex) :-
    current_prolog_flag(argv, Argv),
    (   append(_, [D, FE, FS, Lex], Argv), atom_concat(_, 'noms_joints_index.pl', Lex) -> true
    ;   append(_, [D, FE, FS], Argv), Lex = aucun ), !.
lire(S, Cs) :- read_term(S, T, []), ( T == end_of_file -> Cs = [] ; Cs = [T|R], lire(S, R) ).
