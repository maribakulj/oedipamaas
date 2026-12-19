/* extraire_m1.pl : lignes compilee dont Q_s a un meme mais aucune paire commune (F-34) ; par paire : sortes des deux côtés,
   positions, lien syntaxique. Lecture seule, sans K.  swipl -q -f none extraire_m1.pl -- INDEX LIBELLES SORTIE_TSV */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(occurs)).
:- use_module(library(lists)).
pos(V, P, I) :- atom(V), atomic_list_concat([K, A, B], '_', V), memberchk(K, [e, v]), catch((atom_number(A, P), atom_number(B, I)), _, fail), integer(P), integer(I).
sorte(Qs, V, S) :- ( sub_term(nom(v(V), _), Qs) -> N = n ; N = '' ), ( sub_term(type(v(V), _), Qs) -> T = t ; T = '' ),
    ( sub_term(propriete(v(V), _), Qs) -> P = p ; P = '' ), atomic_list_concat([N, T, P], S0), ( S0 == '' -> S = vide ; S = S0 ).
commune(Qs) :- sub_term(meme(v(A), v(B)), Qs), sub_term(type(v(A), _), Qs), sub_term(type(v(B), _), Qs), \+ sub_term(nom(v(A), _), Qs), \+ sub_term(nom(v(B), _), Qs), !.
main([Idx, Lib, Out]) :-
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    open(Idx, read, S, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]),
    format(O, "notation\tlangue\tX\tY\tsorte_X\tsorte_Y\tmot_X\tmot_Y\tlien\tentre\ttypes_X\ttypes_Y\tnoms\tlibelle~n", []),
    repeat, read_term(S, T, []),
    (   T == end_of_file -> !
    ;   T = requete_compilee(N, L, _, Qs, _, compilee, _, _), once(sub_term(meme(_, _), Qs)), \+ commune(Qs)
    ->  ( libelles_lus:partie(N, L, 1, _, Net, _, Ph) -> true ; Net = '', Ph = [] ),
        findall(t(P, I, F, Le, Pos, H, D), ( nth1(P, Ph, phrase(Ms)), member(mot(I, F, Le, Pos, _, H, D, _, _), Ms) ), Ts),
        forall(sub_term(meme(v(X0), v(Y0)), Qs),
               ( ( pos(X0, P, I0), pos(Y0, P, J0), J0 < I0 -> X = Y0, Y = X0 ; X = X0, Y = Y0 ),
                 sorte(Qs, X, SX), sorte(Qs, Y, SY), mot(Ts, X, MX), mot(Ts, Y, MY), lien(Ts, X, Y, Li), entre(Ts, X, Y, E),
                 findall(Ty, sub_term(type(v(X), Ty), Qs), TX), findall(Ty, sub_term(type(v(Y), Ty), Qs), TY),
                 findall(K, ( member(V, [X, Y]), sub_term(nom(v(V), K), Qs) ), Ns),
                 format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, X, Y, SX, SY, MX, MY, Li, E, TX, TY, Ns, Net]) )),
        fail
    ;   fail
    ),
    close(S), close(O).
mot(Ts, V, F) :- ( pos(V, P, I), memberchk(t(P, I, F, _, _, _, _), Ts) -> true ; F = '-' ).
lien(Ts, X, Y, Li) :-
    (   pos(X, P, I), pos(Y, P, J)
    ->  (   memberchk(t(P, J, _, _, _, I, D), Ts) -> format(atom(Li), "Y<-~w-X", [D])
        ;   memberchk(t(P, I, _, _, _, J, D), Ts) -> format(atom(Li), "X<-~w-Y", [D])
        ;   memberchk(t(P, J, _, _, _, HJ, DJ), Ts), memberchk(t(P, I, _, _, _, HI, DI), Ts), format(atom(Li), "autre(X:~w->~w,Y:~w->~w)", [DI, HI, DJ, HJ]) )
    ;   Li = sans_position ).
entre(Ts, X, Y, E) :- ( pos(X, P, I), pos(Y, P, J), I < J -> findall(F, ( member(t(P, K, F, _, _, _, _), Ts), K > I, K < J ), Fs), atomic_list_concat(Fs, ' ', E) ; E = '-' ).
