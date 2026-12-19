/*  D1 : clés compilées K = M1 M2 … Mn dont le PREMIER mot M1 est un nom commun connu (WordNet en ; WOLF fr) et dont le reste R = M2 … Mn est lui-même une clé
    compilée de la même langue (« ANGEL RAPHAEL » = ANGEL + RAPHAEL). Mesure l'inclusion d'un nom commun dans un nom propre.
    swipl d1_nom_commun_inclus.pl BASE CLES_REQUETES.tsv SORTIE.tsv   (CLES_REQUETES : sortie de mesure_cles_requetes.pl) */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(readutil)).
:- use_module(library(error)).
:- dynamic cle/3.
main([Base, Cles, Sortie]) :-
    forall(member(F, ['/wordnet.qlf', '/ressources.qlf']), ( atom_concat(Base, F, C), load_files(C, [redefine_module(true)]) )),
    read_file_to_string(Cles, Str, []), split_string(Str, "\n", "", Ls), Ls = [_|Corps],
    forall(( member(Ln, Corps), Ln \== "", split_string(Ln, "\t", "", [L, K, N|_]) ),
           ( atom_string(La, L), atom_string(Ka, K), number_string(Nn, N), assertz(cle(La, Ka, Nn)) )),
    aggregate_all(count, cle(_, _, _), Nc), must_be(positive_integer, Nc),
    open(Sortie, write, S), format(S, "langue\tcle\tmot_commun\treste\tnb_notations_cle\tnb_notations_reste\n", []),
    forall(( cle(L, K, N), atomic_list_concat([W0, R|Rs], ' ', K), atomic_list_concat([R|Rs], ' ', Reste),
             downcase_atom(W0, W), commun(L, W), cle(L, Reste, N2) ),
           format(S, "~w\t~w\t~w\t~w\t~w\t~w\n", [L, K, W0, Reste, N, N2])),
    close(S).
% un nom commun : au moins un sens nominal qui n'est pas une instance (WordNet), un mot WOLF d'un synset nominal (français)
commun(en, W) :- wordnet:s(S, _, W, n, _, _), \+ wordnet:ins(S, _), !.
commun(fr, W) :- ressources:wolf(S, W), S // 100000000 =:= 1, \+ wordnet:ins(S, _), !.
