% Tetes mot à mot dans la signature d'une famille, écrit d'après docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 16 à 16.2 et 17.3
% (option (a) du § 16.1), et C6 (partition d'égalité des mots), sans lire l'implémentation. De signature_famille, seule l'interface est
% reprise : signature/3, signature_valide/1. La règle du § 17.3, dans l'en-tête r(Nombre, Tete, Tetes, Ks) :
%   - chaque élément de Tetes est un emplacement de mot, au même titre que Tete et que le mot de type/2, propriete/2, evenement/2 et
%     genre/1 : le même mot reçoit le même mot abstrait partout ;
%   - Tetes est un ensemble (ni ordre ni répétitions), écrit comme la liste de ses mots abstraits, dans l'ordre canonique ; son nombre
%     d'éléments distincts compte ;
%   - Ks est un seul emplacement de nom, comparé comme ensemble ; jamais égal à un élément de Tetes, même de graphie identique ;
%   - une forme écrite où Tetes n'est pas une liste, ou hors de l'ordre canonique, n'est pas une signature valide.
% Les chaînes écrites en entier sont rédigées à la main ; elles ne portent que sur des requêtes sans symétrie, où les indices suivent
% l'ordre de première apparition. Sans base. Graine des générateurs : 1731, et une graine variable, reproductible par
% OEDIPAMAAS_GRAINE_TETES.
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(time)).
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/signature_famille').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).

% --- Aides ------------------------------------------------------------------------------------------------------------------------

sig(F, S) :- signature(individu, requete(n, F), S).

% une branche minimale : clés de la notation Ks, clés du possesseur KsX
branche(X, Nb, T, Ts, Ks, KsX,
        relationnelle(v(p), r(Nb, T, Ts, Ks), v(X), [type(v(p), T), relation(v(p), of, v(X)), nom(v(X), KsX)])).
% la requête : la notation par ses clés ou par la branche, avec des atomes au dehors
requete_de(T, Ts, Ks, KsX, Dehors, F) :-
    branche(dr_x1, pluriel, T, Ts, Ks, KsX, B), Ou = ou([nom(v(p), Ks), B]),
    ( Dehors == [] -> F = Ou ; F = et([Ou|Dehors]) ).
requete_de(T, Ts, Dehors, F) :- requete_de(T, Ts, ['K'], ['X'], Dehors, F).

sig_de(T, Ts, Dehors, S) :- requete_de(T, Ts, Dehors, F), sig(F, S).

% les en-têtes lus dans une signature écrite
entetes(S, Es) :- term_string(Terme, S), findall(R, ( sub_term(R, Terme), compound(R), R = r(_, _, _, _) ), Es).
entete(S, Nb, T, Ts, K) :- entetes(S, [r(Nb, T, Ts, K)]).
% le mot abstrait de l'atome Foncteur dont la première place n'est pas dans la branche
mot_dehors(S, Foncteur, W) :-
    term_string(signature(_, et(Ms)), S), member(M, Ms), compound(M), compound_name_arguments(M, Foncteur, As), last(As, W), !.

dehors(type, W, [type(v(p), W)]).
dehors(propriete, W, [propriete(v(p), W)]).
dehors(evenement, W, [evenement(v(e), W), role(v(e), agent, v(p))]).
dehors(genre, W, [genre(W)]).

% la chaîne S où l'en-tête lu est réécrit avec la troisième place Texte
avec_tetes(S, r(Nb, T, Ts, K), Texte, U) :-
    atomic_list_concat(Ts, ',', L), format(string(Avant), "r(~w,~w,[~w],~w)", [Nb, T, L, K]),
    format(string(Apres), "r(~w,~w,~w,~w)", [Nb, T, Texte, K]),
    once(sub_string(S, D, N, A, Avant)), sub_string(S, 0, D, _, Debut), FinD is D + N, sub_string(S, FinD, A, 0, Fin),
    atomics_to_string([Debut, Apres, Fin], U).

% --- Le partage d'un élément de Tetes ---------------------------------------------------------------------------------------------

:- begin_tests(tetes_partage).

% avec Tete : positif (chaîne écrite à la main), négatif, limite (un seul des deux éléments est Tete)
test(element_egal_a_tete_meme_mot_abstrait,
     [true(S == "signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w2],w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w3)])]))")]) :-
    sig_de(son, [son], [], S).
test(element_autre_que_tete_autre_mot_abstrait,
     [true(S == "signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w3],w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w4)])]))")]) :-
    sig_de(fils, [son], [], S).
test(un_seul_des_deux_elements_est_la_tete) :-
    sig_de(son, [child, son], [], S), entete(S, _, T, Ts, _),
    assertion(Ts = [_, _]), assertion(memberchk(T, Ts)).

% avec type au dehors : l'exemple du § 17.3, son jumeau renommé, et deux éléments interchangeables
test(exemple_de_la_specification_type_son_et_type_homme) :-
    sig_de(fils, [son], [type(v(p), son)], S1), sig_de(fils, [son], [type(v(p), homme)], S2), assertion(S1 \== S2),
    entete(S1, _, _, [E1], _), mot_dehors(S1, type, W1), assertion(W1 == E1),
    entete(S2, _, T2, [E2], _), mot_dehors(S2, type, W2), assertion(W2 \== E2), assertion(W2 \== T2).
test(type_partage_renomme_meme_signature, [true(S1 == S2)]) :-
    sig_de(fils, [son], [type(v(p), son)], S1), sig_de(fille, [daughter], [type(v(p), daughter)], S2).
test(deux_elements_interchangeables) :-
    sig_de(fils, [son, child], [type(v(p), son)], S1), sig_de(fils, [son, child], [type(v(p), child)], S2),
    sig_de(fils, [son, child], [type(v(p), homme)], S3),
    assertion(S1 == S2), assertion(S1 \== S3).

% avec type, propriete, evenement, genre au dehors : partagé ou non, renommé, et l'élément Tete distinct de l'autre
test(partage_au_dehors_positif, [forall(dehors(C, _, _))]) :-
    dehors(C, son, D1), dehors(C, daughter, D2),
    sig_de(fils, [son], D1, S1), sig_de(fille, [daughter], D2, S2), assertion(S1 == S2),
    entete(S1, _, _, [E], _), mot_dehors(S1, C, W), assertion(W == E).
test(partage_au_dehors_negatif, [forall(dehors(C, _, _))]) :-
    dehors(C, son, D1), dehors(C, homme, D2),
    sig_de(fils, [son], D1, S1), sig_de(fils, [son], D2, S2), assertion(S1 \== S2).
test(partage_au_dehors_limite_element_tete_ou_non, [forall(dehors(C, _, _))]) :-
    dehors(C, son, D1), dehors(C, child, D2),
    sig_de(son, [son, child], D1, S1), sig_de(son, [son, child], D2, S2), assertion(S1 \== S2),
    entete(S2, _, T, Ts, _), mot_dehors(S2, C, W), assertion(W \== T), assertion(memberchk(W, Ts)).

% entre deux branches : les éléments de l'une et de l'autre suivent la même partition
test(partage_entre_deux_branches) :-
    deux_branches([son], [son], F1), deux_branches([daughter], [daughter], F2), deux_branches([son], [wife], F3),
    sig(F1, S1), sig(F2, S2), sig(F3, S3), assertion(S1 == S2), assertion(S1 \== S3),
    entetes(S1, [r(_, _, L1, _), r(_, _, L2, _)]), assertion(L1 == L2),
    entetes(S3, [r(_, _, M1, _), r(_, _, M2, _)]), assertion(M1 \== M2).

deux_branches(Ts1, Ts2, ou([nom(v(p), ['K']), B1, B2])) :-
    branche(dr_x1, pluriel, fils, Ts1, ['K'], ['X'], B1), branche(dr_x2, singulier, fils, Ts2, ['K'], ['Y'], B2).

:- end_tests(tetes_partage).

% --- Tete dans ou hors de Tetes ---------------------------------------------------------------------------------------------------

:- begin_tests(tetes_tete_dans_ou_hors).

test(dans_et_hors_different) :-
    sig_de(son, [son], [], S1), sig_de(son, [child], [], S2), assertion(S1 \== S2).
test(dans_renomme_egal) :-
    sig_de(son, [son, child], [], S1), sig_de(fille, [girl, fille], [], S2), assertion(S1 == S2).
test(limite_meme_nombre_d_elements) :-
    sig_de(son, [son, child, boy], [], S1), sig_de(son, [lad, child, boy], [], S2), assertion(S1 \== S2),
    entete(S1, _, T1, L1, _), entete(S2, _, T2, L2, _),
    assertion(( length(L1, 3), length(L2, 3) )), assertion(memberchk(T1, L1)), assertion(\+ memberchk(T2, L2)).

:- end_tests(tetes_tete_dans_ou_hors).

% --- Un ensemble : ordre et répétitions sans effet, nombre d'éléments distincts significatif ---------------------------------------

:- begin_tests(tetes_ensemble).

test(ordre_sans_effet, [forall(( member(T, [a, z]), member(D, [[], [type(v(p), b)]]) ))]) :-
    findall(S, ( permutation([a, b, c], P), sig_de(T, P, D, S) ), Ss), sort(Ss, U), assertion(U = [_]).
test(repetitions_sans_effet) :-
    sig_de(a, [a, b, c], [type(v(p), b)], S),
    forall(member(L, [[a, b, a, c, c], [c, c, b, a], [b, b, b, a, c, a]]),
           ( sig_de(a, L, [type(v(p), b)], S2), assertion(S2 == S) )).
test(repetition_n_est_pas_un_autre_mot) :-
    sig_de(z, [a, a], [], S1), sig_de(z, [a, b], [], S2), assertion(S1 \== S2).
test(limite_trente_repetitions, [forall(member(T, [a, z]))]) :-
    length(L, 30), maplist(=(a), L), sig_de(T, [a], [], S), sig_de(T, L, [], S2),
    assertion(S2 == S), entete(S2, _, _, Ts, _), assertion(Ts = [_]).

test(le_nombre_distinct_compte, [forall(member(T, [a, z]))]) :-
    findall(S-N, ( member(L, [[a], [a, b], [a, b, c]]), sig_de(T, L, [], S), entete(S, _, _, Ts, _), length(Ts, N) ), Ps),
    pairs_keys_values(Ps, Ss, Ns), sort(Ss, U), assertion(length(U, 3)), assertion(Ns == [1, 2, 3]).
test(les_mots_des_elements_ne_comptent_pas, [true(S1 == S2)]) :-
    sig_de(z, [a, b], [], S1), sig_de(y, [c, d], [], S2).
test(limite_repetition_contre_element_de_plus) :-
    sig_de(z, [a, b], [], S1), sig_de(z, [a, b, b], [], S2), sig_de(z, [a, b, c], [], S3),
    assertion(S1 == S2), assertion(S1 \== S3).
% limite de taille : les lemmes d'un synset peuvent être nombreux ; douze éléments interchangeables se signent, sans dépendre de l'ordre
test(douze_elements) :-
    numlist(1, 12, Is), maplist([I, W]>>atom_concat(m, I, W), Is, L), reverse(L, R), L = [_|Onze],
    call_with_time_limit(60, ( sig_de(z, L, [], S1), sig_de(z, R, [], S2), sig_de(z, Onze, [], S3) )),
    assertion(S1 == S2), assertion(S1 \== S3), entete(S1, _, _, Ts, _), sort(Ts, U), assertion(length(U, 12)),
    assertion(signature_valide(S1)).

:- end_tests(tetes_ensemble).

% --- Ks n'est jamais un élément de Tetes ------------------------------------------------------------------------------------------

:- begin_tests(tetes_cles).

test(meme_graphie_emplacements_distincts) :-
    requete_de(fils, ['A'], ['A'], ['X'], [], F1), requete_de(fils, [b], ['A'], ['X'], [], F2), sig(F1, S1), sig(F2, S2),
    assertion(S1 == S2),
    assertion(S1 == "signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w3],w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w4)])]))").
% Ks est égal à un emplacement de nom de mêmes variantes (ensemble) ; à aucun autre
test(cles_partagees_avec_un_nom_de_memes_variantes) :-
    requete_de(fils, [son], ['A', 'B'], ['X'], [nom(v(q), ['B', 'A', 'A'])], F1),
    requete_de(fils, [son], ['A', 'B'], ['X'], [nom(v(q), ['A'])], F2),
    sig(F1, S1), sig(F2, S2), assertion(S1 \== S2),
    entete(S1, _, _, _, K1), mot_dehors(S1, nom, N1), assertion(N1 == K1),
    entete(S2, _, _, _, K2), mot_dehors(S2, nom, N2), assertion(N2 \== K2).
test(un_nom_de_meme_graphie_n_est_pas_l_element) :-
    sig_de(fils, [son], [nom(v(q), [son])], S1), sig_de(fils, [son], [nom(v(q), ['Z'])], S2),
    assertion(S1 == S2), entete(S1, _, _, [E], _), mot_dehors(S1, nom, N), assertion(N \== E).
test(limite_tout_de_meme_graphie,
     [true(S == "signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w2],w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w1)])]))")]) :-
    requete_de(son, [son], [son], [son], [], F), sig(F, S).

:- end_tests(tetes_cles).

% --- Les formes écrites -----------------------------------------------------------------------------------------------------------

:- begin_tests(tetes_formes_ecrites).

% positif : les chaînes écrites par signature/3, et une chaîne à la forme du § 17.3 rédigée à la main
test(formes_ecrites_par_signature_valides, [forall(member(L, [[son], [son, child], [son, child, boy]]))]) :-
    sig_de(son, L, [type(v(p), child)], S), assertion(signature_valide(S)).
test(forme_redigee_a_la_main_valide) :-
    assertion(signature_valide("signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w3],w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w4)])]))")).
% l'ancienne forme (un seul symbole pour Tetes), avec Tete dans ou hors
test(ancienne_forme_refusee, [forall(member(W, ["w3", "w2"]))]) :-
    format(string(S), "signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,~w,w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w4)])]))", [W]),
    assertion(\+ signature_valide(S)).
% Tetes non liste, liste vide ou impropre, mot écrit, indice des clés, ordre non canonique, répétition ; l'espace (C6 : seule la
% chaîne écrite par signature/3 est valide)
test(forme_non_canonique_refusee, [forall(cas_non_canonique(Nom))]) :-
    sig_de(fils, [son, child], [type(v(p), child)], S), assertion(signature_valide(S)),
    entete(S, Nb, T, [A, B], K),
    texte_non_canonique(Nom, A, B, K, Texte),
    avec_tetes(S, r(Nb, T, [A, B], K), Texte, U),
    assertion(U \== S),
    ( signature_valide(U) -> format(user_error, "~Nacceptée (~w) : ~s~n", [Nom, U]), fail ; true ).

cas_non_canonique(N) :-
    member(N, [ordre_inverse, repetition, seul_symbole, liste_vide, liste_impropre, liste_imbriquee, mot_ecrit, indice_des_cles,
               terme_non_liste, espace]).
texte_non_canonique(ordre_inverse, A, B, _, T) :- format(string(T), "[~w,~w]", [B, A]).
texte_non_canonique(repetition, A, B, _, T) :- format(string(T), "[~w,~w,~w]", [A, A, B]).
texte_non_canonique(seul_symbole, A, _, _, T) :- format(string(T), "~w", [A]).
texte_non_canonique(liste_vide, _, _, _, "[]").
texte_non_canonique(liste_impropre, A, B, _, T) :- format(string(T), "[~w|~w]", [A, B]).
texte_non_canonique(liste_imbriquee, A, B, _, T) :- format(string(T), "[[~w],~w]", [A, B]).
texte_non_canonique(mot_ecrit, A, _, _, T) :- format(string(T), "[~w,son]", [A]).
texte_non_canonique(indice_des_cles, A, _, K, T) :- format(string(T), "[~w,~w]", [K, A]).
texte_non_canonique(terme_non_liste, A, B, _, T) :- format(string(T), "tetes(~w,~w)", [A, B]).
texte_non_canonique(espace, A, B, _, T) :- format(string(T), "[~w, ~w]", [A, B]).

:- end_tests(tetes_formes_ecrites).

% --- La forme canonique par force brute -------------------------------------------------------------------------------------------
% Deux requêtes ont la même signature si et seulement si elles sont égales à une renumérotation près des variables, des mots et des
% noms (trois sortes de symboles, jamais confondues), à l'ordre des membres des « et » et « ou » près, Tetes étant un ensemble. La
% forme canonique est le plus petit terme sur toutes les numérotations ; un invariant (les places où paraît un symbole) réduit
% l'énumération sans changer l'équivalence.

abstraire(et(Fs), et(Gs)) :- !, maplist(abstraire, Fs, Gs).
abstraire(ou(Fs), ou(Gs)) :- !, maplist(abstraire, Fs, Gs).
abstraire(relationnelle(P, r(Nb, T, Ts, Ks), X, As), relationnelle(P, r(Nb, m(T), tetes(Us), n(K)), X, Bs)) :- !,
    sort(Ts, Distincts), maplist([W, m(W)]>>true, Distincts, Us), sort(Ks, K), maplist(abstraire, As, Bs).
abstraire(type(X, W), type(X, m(W))) :- !.
abstraire(propriete(X, W), propriete(X, m(W))) :- !.
abstraire(evenement(X, W), evenement(X, m(W))) :- !.
abstraire(genre(W), genre(m(W))) :- !.
abstraire(nom(X, Ks), nom(X, n(K))) :- !, sort(Ks, K).
abstraire(A, A).

est_symbole(v(_)).
est_symbole(m(_)).
est_symbole(n(_)).

occurrence(T, Place, T-Place) :- nonvar(T), est_symbole(T), !.
occurrence(T, Place, O) :- is_list(T), !, member(E, T), occurrence(E, Place, O).
occurrence(T, _, O) :- compound(T), compound_name_arguments(T, F, As), nth1(I, As, A), occurrence(A, F/I, O).

renommer_(M, T, U) :- nonvar(T), est_symbole(T), !, memberchk(T-U, M).
renommer_(M, et(Fs), et(S)) :- !, maplist(renommer_(M), Fs, Gs), msort(Gs, S).
renommer_(M, ou(Fs), ou(S)) :- !, maplist(renommer_(M), Fs, Gs), msort(Gs, S).
renommer_(M, tetes(Ws), tetes(S)) :- !, maplist(renommer_(M), Ws, Us), sort(Us, S).
renommer_(M, T, U) :- is_list(T), !, maplist(renommer_(M), T, U).
renommer_(M, T, U) :- compound(T), !, compound_name_arguments(T, F, As), maplist(renommer_(M), As, Bs), compound_name_arguments(U, F, Bs).
renommer_(_, T, T).

% l'invariant d'un symbole : les places où il paraît, puis les atomes et les branches qui le portent, chaque autre symbole réduit à ses
% places
places_de_symbole(Os, S, S-Ps) :- findall(P, member(S-P, Os), Ps0), msort(Ps0, Ps).
porteur(T, T) :- compound(T), compound_name_arity(T, F, _), memberchk(F, [type, propriete, evenement, genre, nom, relation, role,
                                                                          relationnelle]).
porteur(T, P) :- compound(T), T \= relationnelle(_, _, _, _), ( is_list(T) -> member(A, T) ; arg(_, T, A) ), porteur(A, P).
invariant(Porteurs, Places, S-Ps, (Ps-Voisins)-S) :-
    findall(V, ( member(P, Porteurs), once(occurrence(P, racine, S-_)), maplist(marquer(S), Places, M), renommer_(M, P, V) ), Vs),
    msort(Vs, Voisins).
marquer(S, X-Ps, X-c(Q)) :- ( X == S -> Q = moi ; Q = Ps ).

% un ordre des symboles d'une sorte qui respecte l'ordre des invariants
groupes(Invariants, Sorte, Gs) :-
    include({Sorte}/[_-S]>>functor(S, Sorte, 1), Invariants, L), keysort(L, Cles), group_pairs_by_key(Cles, Groupes), pairs_values(Groupes, Gs).
ordre(Gs, Ordre) :- maplist([G, P]>>permutation(G, P), Gs, Perms), append(Perms, Ordre).
numeroter(Sorte, Ordre, M) :- findall(S-N, ( nth1(I, Ordre, S), compound_name_arguments(N, Sorte, [I]) ), M).

canon(F, C) :-
    abstraire(F, A), findall(O, occurrence(A, racine, O), Os), pairs_keys(Os, Ss0), sort(Ss0, Ss),
    maplist(places_de_symbole(Os), Ss, Places), findall(P, porteur(A, P), Porteurs),
    maplist(invariant(Porteurs, Places), Places, Is),
    groupes(Is, v, GV), groupes(Is, m, GM), groupes(Is, n, GN),
    Min = min(aucun),
    forall(( ordre(GV, V), ordre(GM, W), ordre(GN, N) ),
           ( numeroter(v, V, MV), numeroter(m, W, MW), numeroter(n, N, MN), append([MV, MW, MN], M), renommer_(M, A, T),
             arg(1, Min, T0), ( ( T0 == aucun ; T @< T0 ) -> nb_setarg(1, Min, T) ; true ) )),
    arg(1, Min, C).

% --- Le générateur : des requêtes à branche, Tetes de 1 à 3 éléments ---------------------------------------------------------------
% Une requête tirée est s(Branches, ClesDuNom, Dehors) ; mots et clés viennent de petits ensembles qui se recouvrent en graphie.

lemme(W) :- random_member(W, [son, child, fils, homme]).
cles(Ks) :- random_member(Ks, [[son], ['NOAH'], ['LOT', 'LOTH'], [child, son]]).
elements(Ts) :- random_between(1, 3, N), length(Ts, N), maplist(lemme, Ts).
marques(M) :- random_member(M, [une(of), une('\'s'), une(de), deux]).

branche_tiree(b(Nb, T, Ts, Ks, M, KsX)) :-
    random_member(Nb, [singulier, pluriel]), lemme(T), elements(Ts), cles(Ks), cles(KsX), marques(M).
un_dehors(D) :-
    (   maybe(0.8) -> random_member(G, [type, propriete, evenement, genre]), lemme(W), D = d(G, W)
    ;   cles(K), D = d(nom, K) ).

tirer(s(Bs, KsNom, Ds)) :-
    branche_tiree(B), B = b(_, _, _, Ks, _, _),
    ( maybe(0.15) -> branche_tiree(B2), Bs = [B, B2] ; Bs = [B] ),
    ( maybe(0.75) -> KsNom = Ks ; cles(KsNom) ),
    random_between(0, 2, N), length(Ds, N), maplist(un_dehors, Ds).

construire(s(Bs, KsNom, Ds), F) :-
    foldl(construire_branche, Bs, Gs, 1, _),
    foldl(construire_dehors, Ds, Ls, 1, _), append(Ls, Atomes),
    Ou = ou([nom(v(p), KsNom)|Gs]), ( Atomes == [] -> F = Ou ; F = et([Ou|Atomes]) ).
construire_branche(b(Nb, T, Ts, Ks, M, KsX),
                   relationnelle(v(p), r(Nb, T, Ts, Ks), v(X), [type(v(p), T), D, nom(v(X), KsX)]), I, J) :-
    J is I + 1, atom_concat(dr_x, I, X),
    ( M = une(Mot) -> D = relation(v(p), Mot, v(X)) ; D = ou([relation(v(p), of, v(X)), relation(v(p), '\'s', v(X))]) ).
construire_dehors(d(nom, K), [nom(v(q), K)], I, J) :- !, J is I + 1.
construire_dehors(d(evenement, W), [evenement(v(E), W), role(v(E), agent, v(p))], I, J) :- !, J is I + 1, atom_concat(e, I, E).
construire_dehors(d(G, W), [A], I, J) :- J is I + 1, dehors(G, W, [A]).

% transformations qui gardent la classe : ordre des membres, de Tetes, répétitions, noms des variables, mots et noms (partition gardée)
memes_mots_autres(s(Bs, K, Ds), s(Cs, L, Es)) :-
    findall(W, mot_de(s(Bs, K, Ds), W), Ws0), sort(Ws0, Ws),
    random_permutation([son, child, fils, homme, 'NOAH', a, b, w1, w2], Reserve),
    length(Ws, N), length(Neufs, N), append(Neufs, _, Reserve), pairs_keys_values(MW, Ws, Neufs),
    findall(S, nom_de(s(Bs, K, Ds), S), Ss0), sort(Ss0, Ss),
    foldl([S, S-[C|Autres], I, J]>>( J is I + 1, atom_concat(cle_, I, C),
                                      random_member(Autres, [[], [son], [child, son]]) ), Ss, MN, 1, _),
    maplist(renommer_branche(MW, MN), Bs, Cs0), maplist(repeter, Cs0, Cs1), random_permutation(Cs1, Cs),
    renommer_nom(MN, K, L), maplist(renommer_dehors(MW, MN), Ds, Es0), random_permutation(Es0, Es).
mot_de(s(Bs, _, _), W) :- member(b(_, T, Ts, _, _, _), Bs), member(W, [T|Ts]).
mot_de(s(_, _, Ds), W) :- member(d(G, W), Ds), G \== nom.
nom_de(s(_, K, _), S) :- sort(K, S).
nom_de(s(Bs, _, _), S) :- member(b(_, _, _, K, _, X), Bs), ( sort(K, S) ; sort(X, S) ).
nom_de(s(_, _, Ds), S) :- member(d(nom, K), Ds), sort(K, S).
image(M, W, N) :- memberchk(W-N, M).
renommer_nom(MN, K, L) :- sort(K, S), memberchk(S-L, MN).
renommer_branche(MW, MN, b(Nb, T, Ts, K, M, X), b(Nb, U, Us, L, M, Y)) :-
    image(MW, T, U), maplist(image(MW), Ts, Us), renommer_nom(MN, K, L), renommer_nom(MN, X, Y).
renommer_dehors(_, MN, d(nom, K), d(nom, L)) :- !, renommer_nom(MN, K, L).
renommer_dehors(MW, _, d(G, W), d(G, U)) :- image(MW, W, U).
repeter(b(Nb, T, Ts, K, M, X), b(Nb, T, Us, K, M, X)) :-
    ( maybe(0.5) -> random_member(E, Ts), random_permutation([E|Ts], Us) ; random_permutation(Ts, Us) ).

melanger(et(Fs), et(Gs)) :- !, maplist(melanger, Fs, Hs), random_permutation(Hs, Gs).
melanger(ou(Fs), ou(Gs)) :- !, maplist(melanger, Fs, Hs), random_permutation(Hs, Gs).
melanger(relationnelle(P, R, X, [A, D, N]), relationnelle(P, R, X, [A, E, N])) :- !, melanger(D, E).
melanger(A, A).
autres_variables(F, G) :-
    requetes:variables(F, Vs), length(Vs, N), numlist(1, N, Is), random_permutation(Is, Ps),
    maplist([V, I, V-v(Z)]>>atom_concat(z, I, Z), Vs, Ps, M), remplacer_variables(M, F, G).
remplacer_variables(M, v(N), W) :- !, memberchk(v(N)-W, M).
remplacer_variables(M, T, U) :- is_list(T), !, maplist(remplacer_variables(M), T, U).
remplacer_variables(M, T, U) :- compound(T), !, compound_name_arguments(T, F, As), maplist(remplacer_variables(M), As, Bs),
    compound_name_arguments(U, F, Bs).
remplacer_variables(_, T, T).

equivalente(Spec, G) :- memes_mots_autres(Spec, Spec2), construire(Spec2, F0), melanger(F0, F1), autres_variables(F1, G).

% une seule place changée ; la classe change le plus souvent, l'oracle décide
muter(s([b(Nb, T, Ts, K, M, X)|Bs], KN, Ds), s([B|Bs], KN2, Ds2)) :-
    random_between(1, 8, I),
    muter_(I, b(Nb, T, Ts, K, M, X), B, KN-Ds, KN2-Ds2).
muter_(1, b(Nb, _, Ts, K, M, X), b(Nb, T, Ts, K, M, X), R, R) :- lemme(T).
muter_(2, b(Nb, T, Ts, K, M, X), b(Nb, T, Us, K, M, X), R, R) :-
    length(Ts, N), random_between(1, N, J), nth1(J, Ts, _, Reste), lemme(W), nth1(J, Us, W, Reste).
muter_(3, b(Nb, T, Ts, K, M, X), b(Nb, T, [W|Ts], K, M, X), R, R) :- lemme(W).
muter_(4, b(Nb, T, Ts, K, M, X), b(Nb, T, Us, K, M, X), R, R) :- ( Ts = [_, _|_] -> once(select(_, Ts, Us)) ; Us = Ts ).
muter_(5, b(Nb, T, Ts, _, M, X), b(Nb, T, Ts, K, M, X), R, R) :- cles(K).
muter_(6, b(Nb, T, Ts, K, M, X), b(Nb2, T, Ts, K, M, X), R, R) :- ( Nb == pluriel -> Nb2 = singulier ; Nb2 = pluriel ).
muter_(7, B, B, _-Ds, L-Ds) :- cles(L).
muter_(8, B, B, K-Ds, K-Es) :- ( select(_, Ds, D, Es) -> un_dehors(D) ; un_dehors(D), Es = [D] ).

% ce que le § 17.3 impose à chaque en-tête écrit, lu sans connaître la numérotation
attendu_entete(b(Nb, T, Ts, _, _, _), e(Nb, N, Dans)) :- sort(Ts, U), length(U, N), ( memberchk(T, U) -> Dans = dans ; Dans = hors ).
lu_entete(r(Nb, T, Ts, K), e(Nb, N, Dans)) :-
    assertion(is_list(Ts)), sort(Ts, U), length(Ts, N), assertion(length(U, N)), assertion(\+ memberchk(K, Ts)),
    assertion(T \== K), ( memberchk(T, Ts) -> Dans = dans ; Dans = hors ).

un_cas(Verdict) :-
    tirer(Spec), construire(Spec, F),
    assertion(requetes:bien_formee(requete(g, F), [])),
    sig(F, SF), assertion(signature_valide(SF)),
    % invariance
    equivalente(Spec, E), sig(E, SE),
    ( SE == SF -> true ; format(user_error, "~Ninvariance : ~q ~q~n~s~n~s~n", [F, E, SF, SE]) ), assertion(SE == SF),
    % la forme des en-têtes
    Spec = s(Bs, _, _), maplist(attendu_entete, Bs, A0), msort(A0, Att),
    entetes(SF, Rs), maplist(lu_entete, Rs, L0), msort(L0, Lus),
    ( Lus == Att -> true ; format(user_error, "~Nen-têtes : ~q~n~s~n", [F, SF]) ), assertion(Lus == Att),
    % l'ordre inverse d'une liste écrite n'est pas canonique
    (   member(r(Nb, T, Ts, K), Rs), Ts = [_, _|_]
    ->  reverse(Ts, Is), atomic_list_concat(Is, ',', IS), format(string(Texte), "[~w]", [IS]),
        avec_tetes(SF, r(Nb, T, Ts, K), Texte, U), assertion(\+ signature_valide(U))
    ;   true ),
    % complétude : égales exactement quand les formes canoniques le sont
    random_between(1, 20, I),
    (   I =< 6 -> equivalente(Spec, G)
    ;   I =< 17 -> muter(Spec, M), construire(M, G)
    ;   tirer(S2), construire(S2, G) ),
    sig(G, SG), canon(F, CF), canon(G, CG),
    ( CF == CG -> Verdict = egales ; Verdict = differentes ),
    ( SF == SG -> Obs = egales ; Obs = differentes ),
    ( Obs == Verdict -> true
    ; format(user_error, "~Ncomplétude, attendu ~w :~n ~q~n ~q~n ~s~n ~s~n", [Verdict, F, G, SF, SG]) ),
    assertion(Obs == Verdict).

campagne(Graine, N) :-
    set_random(seed(Graine)), length(Vs, N), maplist(un_cas, Vs),
    aggregate_all(count, member(egales, Vs), E), aggregate_all(count, member(differentes, Vs), D),
    assertion(E > N // 10), assertion(D > N // 10).

% une variable posée mais illisible est une erreur, pas un repli silencieux
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_TETES', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE_TETES : un entier', A) )
    ;   get_time(T), G is truncate(T * 1000) mod 1000000 ),
    format(user_error, "~N% graine variable : OEDIPAMAAS_GRAINE_TETES=~w~n", [G]).

:- begin_tests(tetes_force_brute).

% l'oracle contrôlé d'abord sur des paires dont le résultat vient du texte du § 17.3, sans la signature du code
test(oracle_sur_les_paires_de_la_specification, [forall(paire(Att, F, G))]) :-
    canon(F, CF), canon(G, CG), ( CF == CG -> Obs = egales ; Obs = differentes ), assertion(Obs == Att).
% les mêmes paires, contre signature/3
test(signature_sur_les_paires_de_la_specification, [forall(paire(Att, F, G))]) :-
    sig(F, SF), sig(G, SG), ( SF == SG -> Obs = egales ; Obs = differentes ), assertion(Obs == Att).

paire(differentes, F, G) :- requete_de(fils, [son], [type(v(p), son)], F), requete_de(fils, [son], [type(v(p), homme)], G).
paire(differentes, F, G) :- requete_de(son, [son], [], F), requete_de(son, [child], [], G).
paire(egales, F, G) :- requete_de(z, [a, b], [], F), requete_de(z, [b, a, b], [], G).
paire(differentes, F, G) :- requete_de(z, [a], [], F), requete_de(z, [a, b], [], G).
paire(egales, F, G) :- requete_de(fils, ['A'], ['A'], ['X'], [], F), requete_de(fils, [b], ['A'], ['X'], [], G).
paire(egales, F, G) :- requete_de(fils, [son, child], [type(v(p), son)], F), requete_de(fils, [son, child], [type(v(p), child)], G).

% exhaustif sur un petit univers : Tete, toutes les listes de 1 à 3 éléments, un type au dehors ; mêmes classes des deux côtés
test(exhaustif_petit_univers) :-
    findall(S-C, ( member(T, [son, fils]), member(N, [1, 2, 3]), length(L, N), maplist([X]>>member(X, [son, child, boy]), L),
                   member(W, [son, child, man]), requete_de(T, L, [type(v(p), W)], F), sig(F, S), canon(F, C) ), Ps),
    length(Ps, NP), assertion(NP == 234),
    sort(Ps, U), pairs_keys_values(U, Ss0, Cs0), sort(Ss0, Ss), sort(Cs0, Cs),
    length(U, NU), length(Ss, NS), length(Cs, NC),
    assertion(NS == NC), assertion(NU == NC), assertion(NC > 1).

test(generateur_graine_fixee) :- campagne(1731, 300).
test(generateur_graine_variable) :- graine_variable(G), campagne(G, 300).

:- end_tests(tetes_force_brute).

% --- La garde du § 16.2 reste (§ 17.4) : une signature à branche n'est pas approuvable ---------------------------------------------

avec_politique(Es, Goal) :-
    setup_call_cleanup(assertz(codage:familles_justifiees(Es), Ref), once(Goal), erase(Ref)).
issue(Goal, I) :- catch(( Goal -> I = vrai ; I = faux ), error(E, _), I = erreur(E)).

refusee_partout(E, F) :-
    avec_politique([E],
        ( issue(codage:familles_de_la_politique(_), I1),
          issue(sortie_noyau:politique_du_noyau(_), I2),
          issue(codage:famille_de_requete_justifiee(individu/1/[[type]], requete(n, F), en), I3) )),
    forall(member(I, [I1, I2, I3]), assertion(( I = erreur(domain_error(famille_sans_branche, E2)), E2 =@= E ))).

:- begin_tests(tetes_garde).

test(signature_a_branche_refusee, [forall(( member(T, [son, fils]), member(L, [[son], [son, child], [son, child, boy]]) ))]) :-
    requete_de(T, L, [], F), sig(F, S), assertion(signature_valide(S)), assertion(sub_string(S, _, _, _, "relationnelle(")),
    refusee_partout(famille_justifiee(S, en), F).
% négatif : la même notation sans branche s'approuve comme avant, et n'approuve pas la requête à branche
test(sans_branche_approuvee_sans_ouvrir_la_branche) :-
    Sans = nom(v(p), ['K']), sig(Sans, S), requete_de(son, [son], [], Avec),
    avec_politique([famille_justifiee(S, en)],
                   ( assertion(codage:famille_de_requete_justifiee(individu/1/[[type]], requete(n, Sans), en)),
                     assertion(\+ codage:famille_de_requete_justifiee(individu/1/[[type]], requete(n, Avec), en)) )).
% limite : la forme du § 17.3 rédigée à la main, refusée par la garde quelle que soit la langue
test(forme_redigee_a_la_main_refusee, [forall(member(Lg, [en, fr, essai]))]) :-
    requete_de(son, [son], [], F),
    refusee_partout(famille_justifiee("signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w2],w1),v2,[type(v1,w2),relation(v1,of,v2),nom(v2,w3)])]))", Lg), F).
test(generateur_toujours_refusee_graine_fixee) :- campagne_garde(1731, 60).
test(generateur_toujours_refusee_graine_variable) :- graine_variable(G), campagne_garde(G, 60).

campagne_garde(Graine, N) :-
    set_random(seed(Graine)),
    forall(between(1, N, _),
           ( tirer(Spec), construire(Spec, F), sig(F, S), refusee_partout(famille_justifiee(S, en), F) )).

:- end_tests(tetes_garde).
