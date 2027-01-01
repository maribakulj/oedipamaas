:- encoding(utf8).
/*  Les deux configurations de production de la sortie à deux rangs : oedipamaas/k/configs/iconclass_04.pl (passe 1) et
    iconclass_04_marque.pl (passe 2). Source des attentes : docs/PIVOT_SENS_A_SENS.md, § 3 bis (option pivot_rang_2, I9) et § 4
    (adoption du 25/12 : `cache` en passe 1, `visible_marque` en passe 2 ; « Adoption de 0.2.2 (26/12) » : les deux passes
    déclarent pivot_sens_a_sens_0_2_2, et la fusion exige la même règle dans les deux) ; réserve N2 de la revue de la
    PR #133 (deux passes qui ne diffèrent que par ces trois clés).

    Les fichiers sont lus comme des listes de termes par la lecture sûre du dépôt (lire_k, schéma config) : rien n'est consulté,
    les commentaires ne comptent pas.

      (a) les deux listes ne diffèrent que par config(nom_de_la_configuration, _), config(redaction_fichier, _) et
          config(pivot_rang_2, _) ;
      (b) la passe 1 déclare la règle pivot_sens_a_sens_0_2_2, et aucun pivot_rang_2 (ou `cache`) ;
      (c) la passe 2 déclare la même règle, et pivot_rang_2 = visible_marque ;
      (d) même k_nomme.

    LECTURE : « comme des listes de termes » : hors des trois clés, mêmes termes dans le même ordre ; les deux clés de nom sont
    déclarées exactement une fois dans chaque fichier (sinon le filtrage cacherait une déclaration en double).

    Générateur : graine fixée 2512, et graine variable OEDIPAMAAS_GRAINE (entier ; 7 par défaut).  */
:- use_module('../../oedipamaas/k/lire_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).

:- dynamic ici_/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).

fichier(passe1, F) :- chemin_config('iconclass_04.pl', F).
fichier(passe2, F) :- chemin_config('iconclass_04_marque.pl', F).
chemin_config(Nom, F) :- ici_(D), atomic_list_concat([D, '/../../oedipamaas/k/configs/', Nom], F).

termes_de(Passe, Ts) :- fichier(Passe, F), lire_termes(F, config, Ts).
deux(T1, T2) :- termes_de(passe1, T1), termes_de(passe2, T2).

% --- les quatre propriétés : la liste des défauts, vide si la propriété tient ------------------------------------------------------
cle_de_passe(nom_de_la_configuration).
cle_de_passe(redaction_fichier).
cle_de_passe(pivot_rang_2).
terme_de_passe(config(Cle, _)) :- cle_de_passe(Cle).

valeurs(Cle, Ts, Vs) :- findall(V, member(config(Cle, V), Ts), Vs).

% différence de multi-ensembles
moins(L, [], L).
moins(L, [X|Xs], R) :- ( selectchk_identique(X, L, L1) -> true ; L1 = L ), moins(L1, Xs, R).
selectchk_identique(X, [Y|Ys], R) :- ( X == Y -> R = Ys ; R = [Y|R1], selectchk_identique(X, Ys, R1) ).

defauts_a(T1, T2, Ds) :-
    exclude(terme_de_passe, T1, R1), exclude(terme_de_passe, T2, R2),
    findall(D, defaut_a(T1, T2, R1, R2, D), Ds).
defaut_a(_, _, R1, R2, differences(Seulement1, Seulement2)) :-
    R1 \== R2, moins(R1, R2, Seulement1), moins(R2, R1, Seulement2).
defaut_a(T1, T2, _, _, pas_une_seule_declaration(Passe, Cle, Vs)) :-
    member(Passe-Ts, [passe1-T1, passe2-T2]), member(Cle, [nom_de_la_configuration, redaction_fichier]),
    valeurs(Cle, Ts, Vs), Vs \= [_].

defauts_b(T1, Ds) :- findall(D, defaut_b(T1, D), Ds).
regle_adoptee(pivot_sens_a_sens_0_2_2).
defaut_b(T, regle(Vs)) :- valeurs(regle_pivot_dbnary, T, Vs), regle_adoptee(R), Vs \== [R].
defaut_b(T, rang_2(Vs)) :- valeurs(pivot_rang_2, T, Vs), Vs \== [], Vs \== [cache].

defauts_c(T2, Ds) :- findall(D, defaut_c(T2, D), Ds).
defaut_c(T, regle(Vs)) :- valeurs(regle_pivot_dbnary, T, Vs), regle_adoptee(R), Vs \== [R].
defaut_c(T, rang_2(Vs)) :- valeurs(pivot_rang_2, T, Vs), Vs \== [visible_marque].

% (b)+(c) : la même règle dans les deux fichiers
defauts_meme_regle(T1, T2, Ds) :-
    valeurs(regle_pivot_dbnary, T1, V1), valeurs(regle_pivot_dbnary, T2, V2),
    (   V1 = [A], V2 = [B], A == B -> Ds = [] ; Ds = [regles(V1, V2)] ).

k_nommes(Ts, Ks) :- include([T]>>(nonvar(T), functor(T, k_nomme, 6)), Ts, Ks).
defauts_d(T1, T2, Ds) :-
    k_nommes(T1, K1), k_nommes(T2, K2),
    (   K1 = [A], K2 = [B], A == B -> Ds = [] ; Ds = [k_nomme(K1, K2)] ).

% --- mutations en mémoire des listes lues --------------------------------------------------------------------------------------
sans_cle(Cle, Ts, R) :- exclude({Cle}/[T]>>(T = config(C, _), C == Cle), Ts, R).
avec_valeur(Cle, V, Ts, R) :- sans_cle(Cle, Ts, R0), append(R0, [config(Cle, V)], R).
remplacer(Cle, V, Ts, R) :- maplist({Cle, V}/[T, U]>>(( T = config(C, _), C == Cle ) -> U = config(C, V) ; U = T), Ts, R).

altere(config(C, V), config(C, autre(V))) :- !.
altere(T, U) :- T =.. [F|As], append(Debut, [Dernier], As), !, append(Debut, [autre(Dernier)], Bs), U =.. [F|Bs].

% =================================================================================================================================
:- begin_tests(configs_deux_passes_a).

% positif
test(les_deux_fichiers_ne_different_que_par_les_trois_cles, [true(Ds == [])]) :- deux(T1, T2), defauts_a(T1, T2, Ds).
% cas limite : la lecture n'est pas vide, et chaque fichier contient bien les clés comparées
test(les_deux_lectures_ne_sont_pas_vides) :-
    deux(T1, T2), length(T1, N1), length(T2, N2), N1 > 10, N2 > 10,
    memberchk(config(pivot, _), T1), memberchk(config(pivot, _), T2).
% négatif : un terme de plus, de moins ou changé hors des trois clés est vu
test(une_option_de_plus_en_passe_2_est_vue) :-
    deux(T1, T2), append(T2, [config(dbnary_entrees, toutes)], M), defauts_a(T1, M, Ds), Ds \== [].
test(une_option_de_moins_en_passe_2_est_vue) :-
    deux(T1, T2), sans_cle(sens_ouverts_categories, T2, M), M \== T2, defauts_a(T1, M, Ds), Ds \== [].
test(une_option_changee_en_passe_1_est_vue) :-
    deux(T1, T2), remplacer(familles_editoriales, [wordnet], T1, M), M \== T1, defauts_a(M, T2, Ds), Ds \== [].
% cas limite : un terme en double compte (comparaison de listes, pas d'ensembles)
test(un_terme_repete_est_vu) :-
    deux(T1, T2), T2 = [P|_], defauts_a(T1, [P|T2], Ds), Ds \== [].
test(un_nom_declare_deux_fois_est_vu) :-
    deux(T1, T2), append(T2, [config(redaction_fichier, 'x.pl')], M), defauts_a(T1, M, Ds), Ds \== [].

:- end_tests(configs_deux_passes_a).

:- begin_tests(configs_deux_passes_b).

test(la_passe_1_declare_la_regle_0_2_2_et_reste_en_cache, [true(Ds == [])]) :- termes_de(passe1, T1), defauts_b(T1, Ds).
% cas limite : `cache` écrit en toutes lettres est admis
test(cache_explicite_est_admis, [true(Ds == [])]) :-
    termes_de(passe1, T1), avec_valeur(pivot_rang_2, cache, T1, M), defauts_b(M, Ds).
test(une_passe_1_fautive_est_vue,
     [forall(member(Cle-V, [ pivot_rang_2-visible_marque, regle_pivot_dbnary-pivot_traduction_anglaise_0_1,
                        regle_pivot_dbnary-pivot_sens_a_sens_0_2 ]))]) :-
    termes_de(passe1, T1), avec_valeur(Cle, V, T1, M), defauts_b(M, Ds), Ds \== [].
test(une_passe_1_sans_regle_est_vue) :-
    termes_de(passe1, T1), sans_cle(regle_pivot_dbnary, T1, M), defauts_b(M, Ds), Ds \== [].
test(deux_regles_contradictoires_sont_vues) :-
    termes_de(passe1, T1), append(T1, [config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)], M),
    defauts_b(M, Ds), Ds \== [].

:- end_tests(configs_deux_passes_b).

:- begin_tests(configs_deux_passes_c).

test(la_passe_2_declare_la_regle_0_2_2_et_visible_marque, [true(Ds == [])]) :- termes_de(passe2, T2), defauts_c(T2, Ds).
test(une_passe_2_fautive_est_vue,
     [forall(member(Cle-V, [ pivot_rang_2-cache, regle_pivot_dbnary-pivot_traduction_anglaise_0_1,
                        regle_pivot_dbnary-pivot_sens_a_sens_0_2 ]))]) :-
    termes_de(passe2, T2), avec_valeur(Cle, V, T2, M), defauts_c(M, Ds), Ds \== [].
test(une_passe_2_sans_l_option_est_vue) :-
    termes_de(passe2, T2), sans_cle(pivot_rang_2, T2, M), defauts_c(M, Ds), Ds \== [].
% cas limite : la valeur attendue et une autre, déclarées toutes deux
test(deux_valeurs_contradictoires_sont_vues) :-
    termes_de(passe2, T2), append(T2, [config(pivot_rang_2, cache)], M), defauts_c(M, Ds), Ds \== [].
% cas limite : une déclaration en commentaire ne compte pas
test(une_option_en_commentaire_ne_compte_pas) :-
    termes_de(passe1, T1), fichier(passe1, F), read_file_to_string(F, Texte0, [encoding(utf8)]),
    string_concat(Texte0, "\n% config(pivot_rang_2, visible_marque).\n/* config(pivot_rang_2, visible_marque). */\n", Texte),
    lire_termes_texte(Texte, passe1_commentee, config, T), T == T1, defauts_c(T, Ds), Ds \== [].

:- end_tests(configs_deux_passes_c).

:- begin_tests(configs_deux_passes_meme_regle).

test(les_deux_passes_declarent_la_meme_regle, [true(Ds == [])]) :- deux(T1, T2), defauts_meme_regle(T1, T2, Ds).
% négatif : règles différentes entre les deux fichiers (retour à 0.2 dans un seul)
test(regles_differentes_entre_les_deux_fichiers,
     [forall(member(Passe, [passe1, passe2])), true(Ds \== [])]) :-
    deux(T1, T2),
    (   Passe == passe1
    ->  remplacer(regle_pivot_dbnary, pivot_sens_a_sens_0_2, T1, M), M \== T1, defauts_meme_regle(M, T2, Ds)
    ;   remplacer(regle_pivot_dbnary, pivot_sens_a_sens_0_2, T2, M), M \== T2, defauts_meme_regle(T1, M, Ds) ).
% cas limite : la règle absente des deux fichiers n'est pas « la même règle »
test(regle_absente_des_deux_est_vue, [true(Ds \== [])]) :-
    deux(T1, T2), sans_cle(regle_pivot_dbnary, T1, M1), sans_cle(regle_pivot_dbnary, T2, M2),
    defauts_meme_regle(M1, M2, Ds).

:- end_tests(configs_deux_passes_meme_regle).

:- begin_tests(configs_deux_passes_d).

test(meme_k_nomme, [true(Ds == [])]) :- deux(T1, T2), defauts_d(T1, T2, Ds).
test(un_k_nomme_different_est_vu) :-
    deux(T1, T2), maplist([T, U]>>(( nonvar(T), functor(T, k_nomme, 6) ) -> altere(T, U) ; U = T), T2, M), M \== T2,
    defauts_d(T1, M, Ds), Ds \== [].
% cas limites : aucun k_nomme, ou deux (même identiques)
test(k_nomme_absent_des_deux_est_vu) :-
    deux(T1, T2), exclude([T]>>functor(T, k_nomme, 6), T1, M1), exclude([T]>>functor(T, k_nomme, 6), T2, M2),
    defauts_d(M1, M2, Ds), Ds \== [].
test(k_nomme_double_est_vu) :-
    deux(T1, T2), k_nommes(T2, [K]), defauts_d(T1, [K|T2], Ds), Ds \== [].

:- end_tests(configs_deux_passes_d).

% --- propriété générale : toute mutation d'un terme hors des trois clés est vue ; changer un nom ne l'est pas --------------------
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE : un entier', A) )
    ;   G = 7
    ).
graines([2512, V]) :- graine_variable(V).

mutation(Ts, supprimer(I), M) :- tirer(Ts, I, _), nth1(I, Ts, _, M).
mutation(Ts, dupliquer(I), M) :- tirer(Ts, I, X), nth1(I, M, X, Ts).
mutation(Ts, alterer(I), M) :- tirer(Ts, I, X), altere(X, Y), nth1(I, Ts, _, R), nth1(I, M, Y, R).
mutation(Ts, inserer(I), M) :- length(Ts, N), N1 is N + 1, random_between(1, N1, I), nth1(I, M, config(option_neuve, I), Ts).
% un terme hors des trois clés, au hasard
tirer(Ts, I, X) :-
    findall(J-Y, ( nth1(J, Ts, Y), \+ terme_de_passe(Y) ), L), random_member(I-X, L).

manquees(Graine, Manquees) :-
    set_random(seed(Graine)), deux(T1, T2),
    findall(M,
            ( between(1, 50, _), random_member(Passe, [1, 2]), random_member(G, [supprimer, dupliquer, alterer, inserer]),
              Op =.. [G, _],
              ( Passe == 1 -> Ts = T1 ; Ts = T2 ),
              (   mutation(Ts, Op, U)
              ->  ( Passe == 1 -> defauts_a(U, T2, Ds) ; defauts_a(T1, U, Ds) ), Ds == [], M = Passe-Op
              ;   M = mutation_impossible(Passe, Op) ) ),
            Manquees).

:- begin_tests(configs_deux_passes_generateur).

test(toute_mutation_hors_des_trois_cles_est_vue, [true(Echecs == [])]) :-
    graines(Gs), findall(G-Ms, ( member(G, Gs), manquees(G, Ms), Ms \== [] ), Echecs).
% négatif : la valeur des deux clés de nom est libre
test(les_noms_sont_libres, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-Cle, ( member(G, Gs), set_random(seed(G)), deux(T1, T2), member(Cle, [nom_de_la_configuration, redaction_fichier]),
                     random_between(1, 1000000, N), remplacer(Cle, N, T2, M), defauts_a(T1, M, Ds), Ds \== [] ),
            Echecs).

:- end_tests(configs_deux_passes_generateur).
