/*  (Copie de etude_selectivite_c5/scripts/arbre_parents.pl ; seul le chemin du socle change : le socle du worktree figé /home/user/oedipamaas-mesure-wt, commit 6c9eadb.)
    Pour une liste de notations (une par ligne dans ENTREE), écrit dans SORTIE les lignes « N<TAB>P » : le parent canonique
    de chaque notation et, de proche en proche, de ses ancêtres (arbre:parent/2 du dépôt, commit 3eccd53), et « N<TAB>- » pour une
    racine ou une notation sans parent. Aucun K n'est chargé : seulement l'arbre d'Iconclass (BASE/iconclass.pl).

        swipl arbre_parents.pl BASE ENTREE SORTIE                                                                                  */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-mesure-wt/oedipamaas/socle')).
:- use_module(socle(arbre)).
:- use_module(library(readutil)).
:- dynamic vu/1.

main :-
    current_prolog_flag(argv, [Base, Entree, Sortie]),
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
