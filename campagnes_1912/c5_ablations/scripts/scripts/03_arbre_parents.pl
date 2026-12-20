/*  Adaptation de 03_arbre_parents.pl de la baseline du 14/12 (precision_codage_libre/scripts) : le chemin du socle est le 4e argument
    (le worktree figé de la baseline n'existe plus ; on passe le socle de l'état E0, commit 6c9eadb, dont arbre.pl est identique à celui de E7).
    Pour une liste de notations (une par ligne dans ENTREE), écrit dans SORTIE les lignes « N<TAB>P » : le parent canonique
    de chaque notation et, de proche en proche, de ses ancêtres (arbre:parent/2), et « N<TAB>- » pour une racine ou une notation sans
    parent. Aucun K n'est chargé : seulement l'arbre d'Iconclass (BASE/iconclass.pl).

        swipl 03_arbre_parents.pl BASE ENTREE SORTIE SOCLE                                                                         */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- use_module(library(readutil)).
:- dynamic vu/1.

main :-
    current_prolog_flag(argv, [Base, Entree, Sortie, Socle]),
    asserta(user:file_search_path(socle, Socle)),
    use_module(socle(arbre)),
    atom_concat(Base, '/iconclass', F),
    load_files(F, []),
    read_file_to_string(Entree, S, [encoding(utf8)]),
    split_string(S, "\n", "\r ", Ls0), exclude(==(""), Ls0, Ls),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
                       forall(member(L, Ls), ( atom_string(N, L), remonter(N, Out) )),
                       close(Out)).

remonter(N, _) :- vu(N), !.
remonter(N, Out) :-
    assertz(vu(N)),
    (   catch(arbre:parent(N, P), _, fail)
    ->  format(Out, "~w\t~w~n", [N, P]), remonter(P, Out)
    ;   format(Out, "~w\t-~n", [N])
    ).
