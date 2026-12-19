/* domaine_m1_v4.pl : D_M1 v4 (SPEC_FUSION_M1.md v4, § 1 : m0 à m18), C23 et contrôles, sur l'index et les libellés lus. Lecture seule, sans K.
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

conditions(Qs, Rs, L, Ph, A, B, X, Y, Echecs) :-
    ( member(R0, Rs), nonvar(R0), R0 = gerondif_reecrit(_, _) -> M0 = [m0_gerondif_reecrit] ; M0 = [] ),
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
        % m15 : aucun des deux termes n'est au pluriel (classe plurielle contre un membre)
        ( member(mot(K8, _, _, _, Fe8, _, _, _, _), Ms), ( K8 == I ; K8 == J ), is_list(Fe8), memberchk('Number'='Plur', Fe8) -> M15 = [m15_pluriel] ; M15 = [] ),
        ( memberchk(t(J, _, Uj, I, Dj), Ts), rel_appos(Dj), memberchk(t(I, _, Ui, _, _), Ts), memberchk(Ui, ['NOUN', 'PROPN']), memberchk(Uj, ['NOUN', 'PROPN']) -> M6 = [] ; M6 = [m6_apposition] ),
        ( forall(( member(t(K, F, U, Hk, D), Ts), K > I, K < J ),
                 ( ( sous_arbre(Ts, I, K) ; sous_arbre(Ts, J, K) ),
                   ( U == 'PUNCT' -> memberchk(F, [',', ':']) ; true ),
                   \+ memberchk(t(Hk, _, 'PUNCT', _, _), Ts),
                   \+ genitif(F) )) -> M7 = [] ; M7 = [m7_entre] ),
        ( forall(member(t(K2, _, U2, J, D2), Ts), dependant_admis(Ts, Parts, K2, U2, D2)) -> M8 = [] ; M8 = [m8_second_terme] ),
        % m10 : aucun verbe entre les termes
        ( member(t(K3, _, U3, _, _), Ts), K3 > I, K3 < J, memberchk(U3, ['VERB', 'AUX']) -> M10 = [m10_verbe_entre] ; M10 = [] ),
        % m11 : aucun nom ni pronom entre les termes, hors des flat de X
        ( member(t(K4, _, U4, H4, D4), Ts), K4 > I, K4 < J, memberchk(U4, ['NOUN', 'PROPN', 'PRON']),
          \+ ( H4 == I, memberchk(D4, [flat, 'flat:name']) ) -> M11 = [m11_nom_entre] ; M11 = [] ),
        % m12 : la forme
        ( member(t(K5, _, 'PUNCT', _, _), Ts), K5 > I, K5 < J -> Forme = ponctuee ; Forme = contigue ),
        (   Forme == contigue
        ->  ( a_type(Qs, X), forall(( member(t(K6, _, _, _, _), Ts), K6 > I, K6 < J ), sous_arbre(Ts, I, K6)) -> M12 = [] ; M12 = [m12_contigue] )
        ;   ( complement_genitif(Ts, I) -> M12 = [m12_genitif_ponctue] ; M12 = [] )
        ),
        % m13 : la fin du second terme
        ( J1 is J + 1, memberchk(t(J1, '.', _, _, _), Ts) -> M13a = [m13_point] ; M13a = [] ),
        findall(K7, sous_arbre_tous(Ts, J, K7), SJ), max_list(SJ, E), W is E + 1,
        (   \+ memberchk(t(W, _, _, _, _), Ts) -> M13b = []
        ;   memberchk(t(W, _, 'PUNCT', _, _), Ts) -> M13b = []
        ;   E > J, memberchk(t(E, _, 'PUNCT', _, _), Ts) -> M13b = []
        ;   Forme == contigue, sous_arbre(Ts, I, W) -> M13b = []
        ;   Forme == contigue, memberchk(t(I, _, _, HI, _), Ts), ( HI == 0 -> true ; sous_arbre(Ts, HI, W) ) -> M13b = []
        ;   M13b = [m13_suite]
        ),
        % m16 (v4) : forme ponctuée, aucun conjoint de I après J (énumération)
        ( Forme == ponctuee, member(t(K9, _, _, I, D9), Ts), K9 > J, rel_conj(D9) -> M16 = [m16_enumeration] ; M16 = [] ),
        % m17 (v4) : forme ponctuée, I non racine : le premier mot non PUNCT après E est dans le sous-arbre de h(I)
        memberchk(t(I, _, _, HI17, DI), Ts),
        (   Forme == ponctuee, HI17 \== 0,
            findall(K10, ( member(t(K10, _, U10, _, _), Ts), K10 > E, U10 \== 'PUNCT' ), Apres), Apres \== [],
            min_list(Apres, Suite), \+ sous_arbre(Ts, HI17, Suite)
        ->  M17 = [m17_frontiere] ; M17 = []
        ),
        % m18 (v4) : forme contiguë, X complément nominal : le gouverneur de X est connu pour n'être pas un être
        (   Forme == contigue, sub_atom(DI, 0, _, _, nmod),
            \+ gouverneur_non_etre(Qs, X, HI17)
        ->  M18 = [m18_complement_contigu] ; M18 = []
        )
    ;   M1 == [] -> M6 = [m6_apposition], M7 = [], M8 = [], M10 = [], M11 = [], M12 = [], M13a = [], M13b = [], M15 = [m15_pluriel], M16 = [], M17 = [], M18 = []
    ;   M6 = [], M7 = [], M8 = [], M10 = [], M11 = [], M12 = [], M13a = [], M13b = [], M15 = [], M16 = [], M17 = [], M18 = []
    ),
    ( memberchk(L, [fr, en]) -> M9 = [] ; M9 = [m9_langue] ),
    ( cote_t(Qs, X, Y, Tv), forall(sub_term(type(v(Tv), Tt), Qs), etre(Tt)) -> M14 = [] ; M14 = [m14_etre] ),
    append([M0, M1, M2, M3, M4a, M4b, M5, M6, M7, M8, M9, M10, M11, M12, M13a, M13b, M14, M15, M16, M17, M18], Echecs).

rel_conj(D) :- ( D == conj ; sub_atom(D, 0, _, _, 'conj:') ).
% m18 : le gouverneur H de X (rang H, même phrase) a une variable e_P_H qui porte au moins un type, aucun nom,
% et dont aucun type n'est dans L_etres. Sinon (racine, pas de variable, nom, type d'être) : la condition échoue.
gouverneur_non_etre(Qs, X, H) :- H \== 0, pos(X, P, _), atomic_list_concat([e, P, H], '_', G),
    sub_term(type(v(G), _), Qs), \+ sub_term(nom(v(G), _), Qs),
    forall(sub_term(type(v(G), T), Qs), \+ etre(T)).
sous_arbre_tous(Ts, R, K) :- member(t(K, _, _, _, _), Ts), sous_arbre(Ts, R, K).
complement_genitif(Ts, I) :- memberchk(t(I, _, _, _, D), Ts), memberchk(D, [nmod, 'nmod:poss']),
    ( member(t(_, Fc, _, I, Dc), Ts), rel_case(Dc), ( genitif(Fc) ; possessif(Fc) ) -> true
    ; member(t(_, Fd, 'DET', I, det), Ts), downcase_atom(Fd, Fdl), memberchk(Fdl, [du, des]) ).
% L_etres (m14) : les types admis du côté T, dans toutes les formes : personnes (titre, fonction, parenté, âge, état), êtres
% mythologiques ou divins, animaux. Liste fermée, tirée des paires de développement ; un type absent exclut la paire.
etre(T) :- memberchk(T, [ami, amie, ange, archange, archangel, 'aède', baby, batelier, bride, brother, 'bébé', captain, captive, centaure,
    chasseur, chef, chieftain, 'chèvre', commander, concubine, constable, coursier, daughter, devin, dieu, 'dieu-fleuve', dragon, empereur,
    emperor, enfant, ermite, eunuque, father, favori, favourite, femme, fille, fils, friend, 'frère', gardener, gardien, 'garçon', girl, god,
    gouverneur, governor, 'géant', herdsman, hermit, 'high priest', horse, 'héros', 'hétaïre', incarnation, jardinier, king, maidservant,
    minstrel, monk, mother, 'mère', 'médecin', 'nouveau-né', nurse, nymph, nymphe, oncle, philosophe, philosopher, physician, priest, prince,
    princess, princesse, prophet, 'prophète', 'prêtre', 'père', queen, reine, roi, scribe, seer, servant, servante, serviteur, shepherd,
    sister, soeur, soldat, soldier, son, 'son-in-law', sow, truie, tueur, tyran, uncle, youth, 'épouse']).
cote_t(Qs, X, Y, T) :- ( sub_term(type(v(X), _), Qs) -> T = X ; T = Y ).

% C23 (§ 3.1) : les conjoints de tête (atteints depuis la racine par des et seulement) ; ≡ fermeture des meme de tête
tete(et(As), A) :- !, member(B, As), tete(B, A).
tete(ou(_), _) :- !, fail.
tete(A, A).
fermer(Hs, C0, C) :- findall(W, ( member(U, C0), ( memberchk(meme(v(U), v(W)), Hs) ; member(meme(v(W), v(U)), Hs) ), \+ memberchk(W, C0) ), Ws0),
    sort(Ws0, Ws), ( Ws == [] -> msort(C0, C) ; append(C0, Ws, C1), fermer(Hs, C1, C) ).
fermer_(Hs, C0, C) :- findall(W, ( member(U, C0), ( member(meme(v(U), v(W)), Hs) ; member(meme(v(W), v(U)), Hs) ), \+ memberchk(W, C0) ), Ws0),
    sort(Ws0, Ws), ( Ws == [] -> msort(C0, C) ; append(C0, Ws, C1), fermer_(Hs, C1, C) ).
c23(Qs, distincts(A, B)) :- findall(H, tete(Qs, H), Hs), member(distincts(v(A), v(B)), Hs), fermer_(Hs, [A], C), memberchk(B, C).
c23(Qs, nombre(A, K1, B, K2)) :- findall(H, tete(Qs, H), Hs), member(nombre(v(A), K1), Hs), fermer_(Hs, [A], C), member(B, C), member(nombre(v(B), K2), Hs), K1 \== K2.
c23_ou(_) :- fail.

main([Idx, Lib, Out, Out23]) :-
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    open(Idx, read, S, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]), open(Out23, write, O23, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tX\tY\techecs\tdomaine~n", []),
    format(O23, "notation\tlangue\tstatut\ttemoin~n", []),
    repeat, read_term(S, T, []),
    (   T == end_of_file -> !
    ;   T = requete_compilee(N, L, _, requete(_, Qs), _, St, Rs, _)
    ->  forall(c23(Qs, R), format(O23, "~w\t~w\t~w\t~q~n", [N, L, St, R])),
        ( c23_ou(Qs) -> format(O23, "~w\t~w\t~w\tsous_ou~n", [N, L, St]) ; true ),
        (   sub_term(meme(v(A0), v(B0)), Qs), \+ commune(Qs, A0, B0)
        ->  ( libelles_lus:partie(N, L, 1, _, _, _, Ph) -> true ; Ph = [] ),
            forall(( sub_term(meme(v(A), v(B)), Qs), \+ commune(Qs, A, B) ),
                   ( conditions(Qs, Rs, L, Ph, A, B, X, Y, E), ( E == [] -> Dd = dans ; Dd = hors ), atomic_list_concat(E, ',', Ea),
                     format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, St, X, Y, Ea, Dd]) ))
        ;   true
        ), fail
    ;   fail ),
    close(S), close(O), close(O23).
