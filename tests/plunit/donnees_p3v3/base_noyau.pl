/*  Lancé par arbre_de_base:lancer_sur_la_base/4 : le noyau de l'arbre de base sur des cas cas(I, Graphe, Requete).
    Sortie : res(I, Resultat).  */
:- encoding(utf8).
:- use_module(library(lists)).

main :-
    current_prolog_flag(argv, Argv), append(_, [D, FE, FS|_], Argv), length([D, FE, FS], 3), !,
    directory_file_path(D, 'tests/plunit', T), working_directory(_, T),
    directory_file_path(T, 'adaptation_04.pl', A), directory_file_path(T, 'connaissances_essai.pl', K),
    use_module(A, []), use_module(K, []),
    directory_file_path(D, 'oedipamaas/socle/satisfaction.pl', Sat), use_module(Sat, []),
    adaptation_04:k04(connaissances_essai, [fr, en], K4),
    setup_call_cleanup(open(FE, read, SE, [encoding(utf8)]), lire(SE, Cas), close(SE)),
    setup_call_cleanup(open(FS, write, SS, [encoding(utf8)]),
                       forall(member(cas(I, G, Q), Cas),
                              ( satisfaction:satisfaire(K4, G, Q, [langue_requete(fr)], R),
                                format(SS, "~q.~n", [res(I, R)]) )),
                       close(SS)).
lire(S, Cs) :- read_term(S, T, []), ( T == end_of_file -> Cs = [] ; Cs = [T|R], lire(S, R) ).
