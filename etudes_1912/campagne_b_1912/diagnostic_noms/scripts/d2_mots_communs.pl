/*  D2 : clés d'une liste de noms qui sont un MOT COMMUN (adjectif ou nom de classe de WordNet / WOLF, sans sens d'instance) et ne figurent pas dans le nom de la
    notation (« DOMINICAN », « CARTHUSIAN », « ROMAN », « CARMELITE »). Entrée : sortie de d2_variantes.pl (VARIANTE_0 = dépôt) ; sortie : notation, langue, cle.
    swipl d2_mots_communs.pl BASE D2_VARIANTE.tsv SORTIE.tsv */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(readutil)).
:- use_module(library(error)).
main([Base, Entree, Sortie]) :-
    forall(member(F, ['/wordnet.qlf', '/ressources.qlf']), ( atom_concat(Base, F, C), load_files(C, [redefine_module(true)]) )),
    read_file_to_string(Entree, Str, []), split_string(Str, "\n", "", Ls), Ls = [_|Corps],
    open(Sortie, write, S), format(S, "notation\tlangue\tcle\n", []), nb_setval(n, 0),
    forall(( member(Ln, Corps), Ln \== "", split_string(Ln, "\t", "", [N0, L0, _, _, Ks0]),
             atom_string(N, N0), atom_string(L, L0), split_string(Ks0, "|", "", Ks), member(K0, Ks), atom_string(K, K0),
             \+ sub_atom(K, _, _, _, ' '), \+ sub_atom(N, _, _, _, K), downcase_atom(K, W), commun(L, W) ),
           ( format(S, "~w\t~w\t~w\n", [N, L, K]), nb_getval(n, X), X1 is X + 1, nb_setval(n, X1) )),
    close(S), nb_getval(n, T), must_be(positive_integer, T), format(user_error, "clés-mots communs : ~d~n", [T]).
% commun : AUCUN sens d'instance (WordNet) mais au moins un sens nominal ou adjectival de classe
commun(en, W) :- \+ ( wordnet:s(S, _, W, _, _, _), wordnet:ins(S, _) ), ( wordnet:s(_, _, W, n, _, _) ; wordnet:s(_, _, W, a, _, _) ), !.
commun(fr, W) :- ressources:wolf(S, W), S // 100000000 =:= 1, \+ wordnet:ins(S, _), \+ ( ressources:wolf(S2, W), wordnet:ins(S2, _) ), !.
