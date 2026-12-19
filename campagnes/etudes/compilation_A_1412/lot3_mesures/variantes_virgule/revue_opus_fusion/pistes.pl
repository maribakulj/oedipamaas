/* pistes.pl : deux resserrements candidats de D_M1, mesurés sur les paires de développement dans D_M1 (tout statut).
   k1 : aucun mot VERB ou AUX strictement entre I et J ; k2 : X (le mot I) n'a aucun dépendant conj placé entre I et J.
   swipl -q -f none pistes.pl -- LIBELLES TRAITS_DEV_TSV SORTIE */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(lists)).
pos(V, P, I) :- atomic_list_concat([e, A, B], '_', V), atom_number(A, P), atom_number(B, I).
main([Lib, Tr, Out]) :-
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    read_file_to_string(Tr, S, [encoding(utf8)]), split_string(S, "\n", "", [_|Ls]),
    open(Out, write, O, [encoding(utf8)]), format(O, "notation\tlangue\tstatut\tX\tY\tk1_verbe_entre\tk2_conj_de_X_entre~n", []),
    forall(( member(Lg, Ls), split_string(Lg, "\t", "", [N, L, St, X, Y|_]) ),
           ( atom_string(NA, N), atom_string(LA, L), atom_string(XA, X), atom_string(YA, Y), pos(XA, P, I), pos(YA, P, J),
             libelles_lus:partie(NA, LA, 1, _, _, _, Ph), nth1(P, Ph, phrase(Ms)),
             ( member(mot(K, _, _, U, _, _, _, _, _), Ms), K > I, K < J, memberchk(U, ['VERB', 'AUX']) -> K1 = exclu ; K1 = garde ),
             ( member(mot(K2, _, _, _, _, I, conj, _, _), Ms), K2 > I, K2 < J -> K2r = exclu ; K2r = garde ),
             format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, St, X, Y, K1, K2r]) )),
    close(O).
