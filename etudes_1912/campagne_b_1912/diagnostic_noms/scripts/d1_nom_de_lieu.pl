/*  D1 : motifs « NOM de/of LIEU » dans les libellés d'Iconclass lus (libelles_lus.pl, toutes parties) : un PROPN, de/of/d', un PROPN dont un sens WordNet est une instance
    de lieu (noms_propres:sens_de_lieu/1). C'est le motif de « Joseph of Arimathea », que le lecteur des textes ne joint (interpretation.pl:dans_grappe/2) que si le nom porte
    un titre de saint. Sortie : langue, nombre de motifs, nombre de notations ; exemples.
    swipl d1_nom_de_lieu.pl BASE SORTIE.tsv */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(noms_propres)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(error)).
main([Base, Sortie]) :-
    atom_concat(Base, '/wordnet.qlf', W), load_files(W, [redefine_module(true)]),
    atom_concat(Base, '/libelles_lus', F), use_module(F, []),
    open(Sortie, write, S), format(S, "notation\tlangue\tmotif\tlieu\n", []), nb_setval(n, 0),
    forall(( libelles_lus:partie(N, L, _, _, _, _, Ph), member(phrase(Ms), Ph),
             append(_, [mot(_, A, _, 'PROPN', _, _, _, _, _), mot(_, P, _, 'ADP', _, _, _, _, _), mot(_, B, _, 'PROPN', _, _, _, _, _)|_], Ms),
             downcase_atom(P, Pm), memberchk(Pm, [of, de, 'd\'', 'd’', du]), lieu(B) ),
           ( format(S, "~w\t~w\t~w ~w ~w\toui\n", [N, L, A, P, B]), nb_getval(n, X), X1 is X + 1, nb_setval(n, X1) )),
    close(S), nb_getval(n, T), must_be(positive_integer, T).
lieu(B) :- downcase_atom(B, Bm), ( wordnet:s(S, _, Bm, n, _, _) ; wordnet:s(S, _, B, n, _, _) ), noms_propres:sens_de_lieu(S), !.
