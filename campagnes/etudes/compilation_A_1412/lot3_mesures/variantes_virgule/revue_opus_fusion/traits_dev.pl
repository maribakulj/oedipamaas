/* traits_dev.pl : pour les paires de développement dans D_M1 (tout statut), quelques traits de surface utiles à la
   recherche de contre-exemples (rattachement de X, énumération, nombre). Lecture seule, sans K.
   swipl -q -f none traits_dev.pl -- LIBELLES PAIRES_AVEC_PARTITION SORTIE */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(lists)).

pos(V, P, I) :- atom(V), atomic_list_concat([e, A, B], '_', V), atom_number(A, P), atom_number(B, I).

main([Lib, Paires, Out]) :-
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    read_file_to_string(Paires, S, [encoding(utf8)]), split_string(S, "\n", "", [_|Ls]),
    open(Out, write, O, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tX\tY\tformeX\tformeY\trelX\ttete_X\tetiq_tete_X\tnbY\tnbX\tconj_dans_phrase\tdeps_J\tlibelle~n", []),
    forall(( member(Lg, Ls), split_string(Lg, "\t", "", [N, L, St, X, Y, _, "dans", "developpement"]) ),
           ( atom_string(NA, N), atom_string(LA, L), atom_string(XA, X), atom_string(YA, Y),
             (   libelles_lus:partie(NA, LA, 1, _, Txt, _, Ph), pos(XA, P, I), pos(YA, P, J), nth1(P, Ph, phrase(Ms))
             ->  member(mot(I, Fx, _, _, Tx, Hx, Rx, _, _), Ms), member(mot(J, Fy, _, _, Ty, _, _, _, _), Ms),
                 ( Hx == 0 -> Fh = racine, Uh = '-' ; member(mot(Hx, Fh, _, Uh, _, _, _, _, _), Ms) ),
                 ( memberchk('Number'=Ny, Ty) -> true ; Ny = '?' ), ( memberchk('Number'=Nx, Tx) -> true ; Nx = '?' ),
                 ( member(mot(_, _, _, _, _, _, conj, _, _), Ms) -> Cj = oui ; Cj = non ),
                 findall(D-F, member(mot(_, F, _, _, _, J, D, _, _), Ms), Dj),
                 format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, St, X, Y, Fx, Fy, Rx, Fh, Uh, Ny, Nx, Cj, Dj, Txt])
             ;   format(O, "~w\t~w\t~w\t~w\t~w\t?~n", [N, L, St, X, Y])
             ) )),
    close(O).
