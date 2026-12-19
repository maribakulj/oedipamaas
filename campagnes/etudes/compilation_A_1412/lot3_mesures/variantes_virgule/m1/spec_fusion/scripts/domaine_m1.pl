/* domaine_m1.pl : D_M1 (SPEC_FUSION_M1.md § 1), C23 et contrôles, sur l'index et les libellés lus. Lecture seule, sans K.
   swipl -q -f none domaine_m1.pl -- INDEX LIBELLES SORTIE_PAIRES SORTIE_C23
   Conditions : m1 à m9 du § 1 de la spécification. La lecture est celle des libellés lus (formes, étiquettes, têtes,
   relations, traits) ; D_M1 ne lit aucun lemme. */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(occurs)).
:- use_module(library(lists)).
:- use_module(library(apply)).

pos(V, P, I) :- atom(V), atomic_list_concat([e, A, B], '_', V), catch((atom_number(A, P), atom_number(B, I)), _, fail), integer(P), integer(I).
commune(Qs, A, B) :- sub_term(type(v(A), _), Qs), sub_term(type(v(B), _), Qs), \+ sub_term(nom(v(A), _), Qs), \+ sub_term(nom(v(B), _), Qs).
a_nom(Qs, V) :- sub_term(nom(v(V), _), Qs), !.
a_type(Qs, V) :- sub_term(type(v(V), _), Qs), !.
nb_meme(Qs, V, K) :- findall(x, ( sub_term(meme(v(A), v(B)), Qs), ( A == V ; B == V ) ), Xs), length(Xs, K).
genitif(F0) :- downcase_atom(F0, F), memberchk(F, [de, 'd\'', 'd’', du, des, of]).
possessif(F0) :- downcase_atom(F0, F), memberchk(F, ['\'s', '’s', '\'', '’']).
rel_case(D) :- ( D == case ; sub_atom(D, 0, _, _, 'case:') ).
rel_appos(D) :- ( D == appos ; sub_atom(D, 0, _, _, 'appos:') ).
sous_arbre(_, R, K) :- K == R, !.
sous_arbre(Ts, R, K) :- memberchk(t(K, _, _, H, _), Ts), H \== 0, H \== K, sous_arbre(Ts, R, H).
feuille(Ts, K) :- forall(member(t(_, _, U, K, _), Ts), U == 'PUNCT').

% m8 : les dépendants directs admis du second terme J
dependant_admis(Ts, _, K, _, D) :- memberchk(D, [det, punct, nummod, flat, 'flat:name', compound]), !, feuille(Ts, K),
    \+ ( D == det, memberchk(t(K, Fk, _, _, _), Ts), genitif(Fk) ).
dependant_admis(Ts, Parts, K, 'ADJ', D) :- ( D == amod ; sub_atom(D, 0, _, _, 'amod:') ), !, \+ memberchk(K, Parts), feuille(Ts, K).
dependant_admis(Ts, _, K, U, D) :- memberchk(D, [nmod, 'nmod:poss']), memberchk(U, ['NOUN', 'PROPN']), !,
    findall(Fc, ( member(t(_, Fc, _, K, Dc), Ts), rel_case(Dc) ), Fcs),
    (   Fcs \== [] -> forall(member(Fc, Fcs), ( genitif(Fc) ; possessif(Fc) ))
    ;   member(t(_, Fd, 'DET', K, det), Ts), downcase_atom(Fd, Fdl), memberchk(Fdl, [du, des])
    ).
dependant_admis(_, _, _, U, 'acl:relcl') :- memberchk(U, ['VERB', 'AUX']).

conditions(Qs, L, Ph, A, B, X, Y, Echecs) :-
    ( pos(A, P, Ia), pos(B, P, Ib), Ia \== Ib -> ( Ia < Ib -> X = A, Y = B, I = Ia, J = Ib ; X = B, Y = A, I = Ib, J = Ia ), M1 = [] ; X = A, Y = B, M1 = [m1_positions] ),
    ( nb_meme(Qs, X, 1), nb_meme(Qs, Y, 1) -> M2 = [] ; M2 = [m2_unicite] ),
    ( sub_term(ou(_), Qs) -> M3 = [m3_conjonctive] ; M3 = [] ),
    ( ( a_nom(Qs, X), \+ a_type(Qs, X), a_type(Qs, Y), \+ a_nom(Qs, Y) ; a_nom(Qs, Y), \+ a_type(Qs, Y), a_type(Qs, X), \+ a_nom(Qs, X) ) -> M4a = [] ; M4a = [m4_sortes] ),
    ( ( sub_term(nombre(v(X), _), Qs) ; sub_term(nombre(v(Y), _), Qs) ) -> M4b = [m4_nombre] ; M4b = [] ),
    ( ( sub_term(distincts(v(V1), v(V2)), Qs) ; sub_term(relation(v(V1), _, v(V2)), Qs) ; sub_term(role(v(V1), _, v(V2)), Qs) ),
      ( V1 == X, V2 == Y ; V1 == Y, V2 == X ) -> M5 = [m5_compatibles] ; M5 = [] ),
    (   M1 == [], nth1(P, Ph, phrase(Ms))
    ->  findall(t(K, F, U, H, D), member(mot(K, F, _, U, _, H, D, _, _), Ms), Ts),
        findall(K, ( member(mot(K, _, _, _, Fe, _, _, _, _), Ms), is_list(Fe), memberchk('VerbForm'='Part', Fe) ), Parts),
        ( memberchk(t(J, _, Uj, I, Dj), Ts), rel_appos(Dj), memberchk(t(I, _, Ui, _, _), Ts), memberchk(Ui, ['NOUN', 'PROPN']), memberchk(Uj, ['NOUN', 'PROPN']) -> M6 = [] ; M6 = [m6_apposition] ),
        ( forall(( member(t(K, F, U, Hk, D), Ts), K > I, K < J ),
                 ( ( sous_arbre(Ts, I, K) ; sous_arbre(Ts, J, K) ),
                   ( U == 'PUNCT' -> memberchk(F, [',', ':']) ; true ),
                   \+ memberchk(t(Hk, _, 'PUNCT', _, _), Ts),
                   \+ genitif(F) )) -> M7 = [] ; M7 = [m7_entre] ),
        ( forall(member(t(K2, _, U2, J, D2), Ts), dependant_admis(Ts, Parts, K2, U2, D2)) -> M8 = [] ; M8 = [m8_second_terme] )
    ;   M1 == [] -> M6 = [m6_apposition], M7 = [], M8 = []
    ;   M6 = [], M7 = [], M8 = []
    ),
    ( memberchk(L, [fr, en]) -> M9 = [] ; M9 = [m9_langue] ),
    append([M1, M2, M3, M4a, M4b, M5, M6, M7, M8, M9], Echecs).

% C23 : une classe de meme (fermeture des meme de Q_s, Q_s sans ou) qui contient les deux termes d'un distincts, ou deux nombre différents
fermer(Qs, C0, C) :- findall(W, ( member(U, C0), ( sub_term(meme(v(U), v(W)), Qs) ; sub_term(meme(v(W), v(U)), Qs) ), \+ memberchk(W, C0) ), Ws0),
    sort(Ws0, Ws), ( Ws == [] -> msort(C0, C) ; append(C0, Ws, C1), fermer(Qs, C1, C) ).
c23(Qs, distincts(A, B)) :- \+ sub_term(ou(_), Qs), sub_term(distincts(v(A), v(B)), Qs), fermer(Qs, [A], C), memberchk(B, C).
c23(Qs, nombre(A, K1, B, K2)) :- \+ sub_term(ou(_), Qs), sub_term(nombre(v(A), K1), Qs), fermer(Qs, [A], C), member(B, C), sub_term(nombre(v(B), K2), Qs), K1 \== K2.
c23_ou(Qs) :- sub_term(ou(_), Qs), sub_term(distincts(v(A), v(B)), Qs), sub_term(meme(v(X), v(Y)), Qs), ( A-B == X-Y ; A-B == Y-X ).

main([Idx, Lib, Out, Out23]) :-
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    open(Idx, read, S, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]), open(Out23, write, O23, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tX\tY\techecs\tdomaine~n", []),
    format(O23, "notation\tlangue\tstatut\ttemoin~n", []),
    repeat, read_term(S, T, []),
    (   T == end_of_file -> !
    ;   T = requete_compilee(N, L, _, requete(_, Qs), _, St, _, _)
    ->  forall(c23(Qs, R), format(O23, "~w\t~w\t~w\t~q~n", [N, L, St, R])),
        ( c23_ou(Qs) -> format(O23, "~w\t~w\t~w\tsous_ou~n", [N, L, St]) ; true ),
        (   sub_term(meme(v(A0), v(B0)), Qs), \+ commune(Qs, A0, B0)
        ->  ( libelles_lus:partie(N, L, 1, _, _, _, Ph) -> true ; Ph = [] ),
            forall(( sub_term(meme(v(A), v(B)), Qs), \+ commune(Qs, A, B) ),
                   ( conditions(Qs, L, Ph, A, B, X, Y, E), ( E == [] -> Dd = dans ; Dd = hors ), atomic_list_concat(E, ',', Ea),
                     format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, St, X, Y, Ea, Dd]) ))
        ;   true
        ), fail
    ;   fail ),
    close(S), close(O), close(O23).
