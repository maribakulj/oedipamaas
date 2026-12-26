/*  Tests de l'implémentation de la règle `pivot_sens_a_sens_0_2_2` (docs/PIVOT_SENS_A_SENS.md, précision 0.2.2) : la
    détermination sur l'inventaire nominal complet du fichier WordNet de la configuration, les couples déterminés hors de K,
    la propriété qui remplace I8 bis (un couple quitte ou rejoint le rang 1), les deux modes du rang 2, les erreurs, la
    reconnaissance de la règle par la sortie et par la fusion, et la chaîne complète sur les extraits de tests/donnees_ci
    (aucun prérequis hors du dépôt).

    Le jeu inventé. K (les entrées données à transformer/3) est un extrait du data.noun écrit par le test : les synsets
    2, 5, 9 sont dans le fichier et hors de K.

      synset (dans K)  lemmes            sens de l'entrée   0.2 (inventaire de K)      0.2.2 (inventaire complet)
      1 (oui) 2 (non)  alpha             x : alpha, beta    divergence(1, 3)           determine(3) : (x,3) entre
      3 (oui)          beta
      4 (oui) 5 (non)  gamma             y : gamma          determine(4)               indetermine : (y,4) sort
      6 (oui)          delta_mot         z : delta mot      determine(6)               determine(6)
      7 (oui)          eta, theta                           -                          -
      8 (oui) 9 (non)  eps               w : eps, zeta      divergence(8, 10)          determine(9) : hors de K
      10 (oui) 9 (non) zeta                                                                                              */
:- use_module('../../oedipamaas/k/transformer').
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/flux', [ compte/2, raz_comptes/0, oublier_fichiers_lus/0 ]).
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module('../../oedipamaas/socle/sortie_noyau', [ second_rang/2 ]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- encoding(utf8).

% --- le jeu inventé ----------------------------------------------------------------------------------------------------------
synset_du_fichier(1, [alpha]).      synset_du_fichier(2, [alpha]).
synset_du_fichier(3, [beta]).
synset_du_fichier(4, [gamma]).      synset_du_fichier(5, [gamma]).
synset_du_fichier(6, [delta_mot]).
synset_du_fichier(7, [eta, theta]).
synset_du_fichier(8, [eps]).        synset_du_fichier(9, [eps, zeta]).
synset_du_fichier(10, [zeta]).
hors_de_k(2). hors_de_k(5). hors_de_k(9).

c(N, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-n', [N]).

% un data.noun au format de WordNet 3.0, avec une ligne de licence
ecrire_data_noun(F) :-
    tmp_file_stream(F, S, [encoding(utf8), extension(noun)]),
    format(S, "  1 ligne de licence~n", []),
    forall(synset_du_fichier(O, Lemmes),
           (   length(Lemmes, NL), format(S, "~|~`0t~d~8+ 03 n ~|~`0t~16r~2+", [O, NL]),
               forall(member(L, Lemmes), format(S, " ~w 0", [L])),
               format(S, " 000 | une glose~n", []) )),
    close(S).

entree_wn(N, Lemme, entree(wordnet30, '3.0', Id, Lemme, prov(f, ligne(1), Id), [concept-C, categorie-n, langue-en, lex_id-0])) :-
    c(N, C), atomic_list_concat([C, '/', Lemme], Id).
fr(E, Sens, entree(dbnary_fr, v1, E, E, prov(f, bloc(E), E), [categorie-noun, langue-fr, sens-Sens])).
en(Tr, Forme, E, S, entree(dbnary_fr, v1, Tr, Forme, prov(f, bloc(Tr), Tr), [langue-en, traduction_de-E, sens-[S]])).

dbnary([X, T1, T2, Y, T3, Z, T4, W, T5, T6]) :-
    fr('db:x', ['db:x1'], X), en('db:t1', alpha, 'db:x', 'db:x1', T1), en('db:t2', beta, 'db:x', 'db:x1', T2),
    fr('db:y', ['db:y1'], Y), en('db:t3', gamma, 'db:y', 'db:y1', T3),
    fr('db:z', ['db:z1'], Z), en('db:t4', 'delta mot', 'db:z', 'db:z1', T4),
    fr('db:w', ['db:w1'], W), en('db:t5', eps, 'db:w', 'db:w1', T5), en('db:t6', zeta, 'db:w', 'db:w1', T6).

% les entrées de K : extrait (les synsets hors de K en moins) ou tout le fichier
entrees(Perimetre, Es) :-
    findall(E, ( synset_du_fichier(N, Ls), ( Perimetre == extrait -> \+ hors_de_k(N) ; true ),
                 member(L, Ls), entree_wn(N, L, E) ), Wn),
    dbnary(Db), append(Wn, Db, Es).

ressources([ressource(dbnary_fr, v1, l, dbnary, s, d), ressource(wordnet30, '3.0', l, wordnet, s, d)]).

cfg(Regle, Fichier, Options, [config(pivot, wordnet30), config(regle_pivot_dbnary, Regle), config(wordnet_fichier, Fichier)|Options]).

termes(Perimetre, Cfg, R) :-
    entrees(Perimetre, Es), ressources(Rs), append(Rs, Es, T),
    raz_comptes, oublier_fichiers_lus,
    transformer(Cfg, T, R).

resultat(Regle, Perimetre, Options, R) :-
    ecrire_data_noun(F), cfg(Regle, F, Options, Cfg),
    call_cleanup(termes(Perimetre, Cfg, R), delete_file(F)).

couples(R, Methode, Ps) :-
    findall(E-C, member(alignement(_, dbnary_fr, _, E, _, _, C, alignement_automatique(Methode), _, _), R), Ps0),
    sort(Ps0, Ps).
rang_1(R, Ps) :- couples(R, pivot_sens_a_sens_0_2, Ps).
rang_2(R, Ps) :- couples(R, pivot_forme_seule_0_2, Ps).
paires(L, Ps) :- maplist([E-N, E-C]>>c(N, C), L, Ps0), sort(Ps0, Ps).

via(R, E, N, Via) :- c(N, C), memberchk(alignement(_, dbnary_fr, _, E, _, _, C, _, _, Via), R).

erreur_de(G, F) :- catch((G, F = aucune), error(F0, _), F = F0).

:- begin_tests(pivot_022_choix).

test(la_regle_est_admise) :-
    regle_pivot_config([config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2)], pivot_sens_a_sens_0_2_2).
test(rang_2_visible_admis) :-
    pivot_rang_2_config([config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2), config(pivot_rang_2, visible_marque)],
                        visible_marque).
test(rang_2_visible_refuse_avec_la_regle_0_1,
     [throws(error(k_lecture('INV-E1', configuration(pivot_rang_2), exige_la_regle(_, pivot_traduction_anglaise_0_1)), _))]) :-
    pivot_rang_2_config([config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1), config(pivot_rang_2, visible_marque)], _).
test(deux_rangs, [all(R == [pivot_sens_a_sens_0_2, pivot_sens_a_sens_0_2_2])]) :- regle_a_deux_rangs(R).
test(une_regle_voisine_reste_inconnue,
     [throws(error(k_lecture('INV-E1', configuration(regle_pivot_dbnary), valeur_mal_typee(_, _)), _))]) :-
    regle_pivot_config([config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_3)], _).

:- end_tests(pivot_022_choix).

:- begin_tests(pivot_022_inventaire).

test(la_regle_0_2_reste_sur_l_inventaire_de_k) :-
    resultat(pivot_sens_a_sens_0_2, extrait, [], R), rang_1(R, P), paires(['db:y'-4, 'db:z'-6], P).

test(un_couple_sort_un_couple_entre) :-
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], R), rang_1(R, P), paires(['db:x'-3, 'db:z'-6], P).

% I1, I2 : rang 1 et rang 2 partagent les couples de la règle 0.1 ; rien n'est effacé
test(partition_de_la_regle_0_1) :-
    resultat(pivot_traduction_anglaise_0_1, extrait, [], R0), couples(R0, pivot_traduction_anglaise_0_1, P0),
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], R), rang_1(R, P1), rang_2(R, P2),
    ord_intersection(P1, P2, []), ord_union(P1, P2, P0),
    paires(['db:w'-8, 'db:w'-10, 'db:x'-1, 'db:x'-3, 'db:y'-4, 'db:z'-6], P0),
    length(P1, 2), length(P2, 4).

% le synset 9, déterminé, est hors de K : aucun couple, un compte ; les couples de K de ce sens restent au rang 2
test(determination_hors_de_k_ecartee_et_comptee) :-
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], R), compte(transformer_couples_determines_hors_de_k, 1),
    c(9, C9), \+ member(alignement(_, _, _, _, _, _, C9, _, _, _), R),
    rang_2(R, P2), paires(['db:w'-8, 'db:w'-10], W), ord_subset(W, P2).

% K non restreint : 0.2 et 0.2.2 donnent les mêmes termes
test(k_non_restreint_meme_resultat) :-
    resultat(pivot_sens_a_sens_0_2, tout, [], A), resultat(pivot_sens_a_sens_0_2_2, tout, [], B),
    compte(transformer_couples_determines_hors_de_k, H), H == 0, A == B.

% le synset hors de K, quand il est dans K, est bien celui que la détermination désigne
test(k_non_restreint_le_synset_determine_est_au_rang_1) :-
    resultat(pivot_sens_a_sens_0_2_2, tout, [], R), rang_1(R, P), paires(['db:w'-9, 'db:x'-3, 'db:z'-6], P).

% les méthodes et les statuts ne changent pas de nom ; Via : les traductions du sens qui détermine, puis la justification
test(methodes_et_via) :-
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], R),
    via(R, 'db:x', 3, V1), V1 == ['db:t2', determination('db:x1', mono(beta))],
    via(R, 'db:x', 1, V2), V2 == ['db:t1'],
    c(3, C3), memberchk(alignement(_, _, _, 'db:x', _, _, C3, alignement_automatique(pivot_sens_a_sens_0_2), proposee, _), R),
    c(1, C1), memberchk(alignement(_, _, _, 'db:x', _, _, C1, alignement_automatique(pivot_forme_seule_0_2), rang_inferieur, _), R),
    \+ ( member(T, R), sub_term(S, T), S == pivot_sens_a_sens_0_2_2 ).

% I3 : chaque justification écrite est retrouvée par accord:determination/3 sur l'inventaire complet
test(justifications_retrouvees_sur_l_inventaire_complet) :-
    findall(K-C, ( synset_du_fichier(N, Ls), c(N, C), member(L, Ls), atomic_list_concat(Ms, '_', L),
                   atomic_list_concat(Ms, ' ', K) ), Ps0),
    sort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Inv),
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], R), dbnary(Db),
    findall(C-S-J, ( member(alignement(_, dbnary_fr, _, _, _, _, C, _, proposee, Via), R),
                     member(determination(S, J), Via) ), Js),
    length(Js, 2),
    forall(member(C-S-J, Js),
           ( findall(F, ( member(entree(_, _, _, F, _, A), Db), memberchk(langue-en, A), memberchk(sens-[S], A) ), Fs),
             determination(Fs, Inv, determine(C, J)) )).

test(rang_2_visible_marque) :-
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], Cache),
    resultat(pivot_sens_a_sens_0_2_2, extrait, [config(pivot_rang_2, visible_marque)], Marque),
    findall(Id, member(relation(Id, lexicalisation, _, alignement_automatique(pivot_forme_seule_0_2), _, _), Marque), I0),
    findall(Id, member(rang_relation(Id, 2), Marque), M0), sort(I0, I), sort(M0, M), I == M, length(M, 4),
    findall(Rel, ( member(Rel, Cache), Rel = relation(_, lexicalisation, _, _, _, _) ), A0),
    findall(Rel, ( member(Rel, Marque), Rel = relation(Id, lexicalisation, _, _, _, _), \+ memberchk(Id, M) ), B0),
    sort(A0, A), sort(B0, B), A == B.

test(determinisme) :-
    resultat(pivot_sens_a_sens_0_2_2, extrait, [], A), resultat(pivot_sens_a_sens_0_2_2, extrait, [], B), A == B.

:- end_tests(pivot_022_inventaire).

:- begin_tests(pivot_022_erreurs).

test(sans_wordnet_fichier,
     [true(F = k_lecture('INV-E1', configuration(wordnet_fichier), _))]) :-
    erreur_de(termes(extrait, [config(pivot, wordnet30), config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2)], _), F).

test(fichier_introuvable, [true(F = k_lecture('INV-R3', _, _))]) :-
    erreur_de(termes(extrait, [config(pivot, wordnet30), config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2),
                               config(wordnet_fichier, '/nulle/part/data.noun')], _), F).

% un fichier qui n'est pas la ressource dont K est extrait : erreur, pas un rang 1 vide
test(k_absent_du_fichier_lu,
     [true(F = k_lecture('INTERNE', pivot_sens_a_sens_0_2_2, lemme_de_k_absent_de_l_inventaire_de_reference(_, _, _)))]) :-
    tmp_file_stream(P, S, [encoding(utf8), extension(noun)]),
    format(S, "00000001 03 n 01 alpha 0 000 | une glose~n", []), close(S),
    erreur_de(termes(extrait, [config(pivot, wordnet30), config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2),
                               config(wordnet_fichier, P)], _), F),
    delete_file(P).

% précision 0.3.2 : un jugement sur un couple qui est au rang 2 sous 0.2.2 (sorti du rang 1) est une erreur
test(jugement_sur_un_couple_de_rang_2,
     [true(F = k_lecture('INV-E1', configuration(jugements), jugement_sur_un_couple_de_rang_2(j1, 'db:y', _)))]) :-
    ecrire_data_noun(P), c(4, C4),
    cfg(pivot_sens_a_sens_0_2_2, P,
        [jugement(j1, lexicalisation(dbnary_fr, 'db:y', C4), a, b, c, d, e, f, g, h)], Cfg),
    erreur_de(termes(extrait, Cfg, _), F), delete_file(P).

:- end_tests(pivot_022_erreurs).

% --- la sortie d'une passe unique (protocole 1.8) ------------------------------------------------------------------------------
k_fictif(M, Regle, Rang2) :-
    retractall(M:manifeste(_)), assertz(M:manifeste([regle_pivot_dbnary(Regle), pivot_rang_2(Rang2)])).

:- begin_tests(pivot_022_sortie).

test(cache_non_calcule) :-
    k_fictif(k022_cache, pivot_sens_a_sens_0_2_2, cache), second_rang(k022_cache, V), V == "non_calcule".
test(marque_passage_unique) :-
    k_fictif(k022_marque, pivot_sens_a_sens_0_2_2, visible_marque), second_rang(k022_marque, V), V == "passage_unique".
test(regle_voisine_erreur, [throws(error(domain_error(regle_pivot_dbnary_du_manifeste, _), _))]) :-
    k_fictif(k023, pivot_sens_a_sens_0_2_3, cache), second_rang(k023, _).

:- end_tests(pivot_022_sortie).

% --- la chaîne complète sur les extraits, et la fusion ----------------------------------------------------------------------------
racine(R) :- source_file(connaissances_k:charger(_), F), file_directory_name(F, D1), file_directory_name(D1, D2),
    file_directory_name(D2, R).

:- dynamic travail/1, k_construit/2.

preparer :- tmp_file(pivot_022, T), make_directory_path(T), assertz(travail(T)).
nettoyer :- retractall(k_construit(_, _)), forall(retract(travail(T)), delete_directory_and_contents(T)).

options_k(k022, pivot_sens_a_sens_0_2_2, cache).
options_k(k022m, pivot_sens_a_sens_0_2_2, visible_marque).
options_k(k02, pivot_sens_a_sens_0_2, cache).
options_k(k02m, pivot_sens_a_sens_0_2, visible_marque).

% la configuration de la CI avec la règle et le mode, sans le jugement j_db_lion1_lion (couple de rang 2)
construire_k(Nom, D) :- k_construit(Nom, D), !.
construire_k(Nom, D) :-
    options_k(Nom, Regle, Rang2), travail(T), racine(R),
    atomic_list_concat([T, '/cfg_', Nom], C), make_directory(C),
    directory_file_path(C, 'ci.pl', Cfg), directory_file_path(C, 'jugements_ci.pl', J),
    directory_file_path(R, 'oedipamaas/k/configs/ci.pl', C0), directory_file_path(R, 'oedipamaas/k/configs/jugements_ci.pl', J0),
    read_file_to_string(C0, S0, [encoding(utf8)]),
    format(string(S), "~sconfig(regle_pivot_dbnary, ~q).~nconfig(pivot_rang_2, ~q).~n", [S0, Regle, Rang2]),
    ecrire(Cfg, S),
    read_file_to_string(J0, SJ0, [encoding(utf8)]), sans_jugement_lion(SJ0, SJ), ecrire(J, SJ),
    atomic_list_concat([T, '/k_', Nom], D), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    process_create(path(swipl), [P, '--config', Cfg, '--sortie', D],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    set_stream(E, encoding(utf8)), read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    ( Statut == exit(0) -> true ; throw(error(construction_de_k(Nom, Statut, Err), _)) ),
    assertz(k_construit(Nom, D)).

sans_jugement_lion(S0, S) :-
    sub_string(S0, Av, _, _, "jugement(j_db_lion1_lion,"), !,
    sub_string(S0, 0, Av, _, Debut), sub_string(S0, Av, _, 0, Reste),
    sub_string(Reste, B, L, _, "[])."), !, F is B + L, sub_string(Reste, F, _, 0, Fin),
    string_concat(Debut, Fin, S).
ecrire(F, S) :- setup_call_cleanup(open(F, write, W, [encoding(utf8)]), format(W, "~s", [S]), close(W)).

manifeste(Nom, M) :- construire_k(Nom, D), directory_file_path(D, 'manifeste.pl', F), lire_termes(F, manifeste, M).

:- begin_tests(pivot_022_chaine, [setup(preparer), cleanup(nettoyer)]).

test(k_construit_charge_et_deterministe) :-
    construire_k(k022, D), travail(T), directory_file_path(T, 'k_022_bis', D2),
    directory_file_path(T, 'cfg_k022/ci.pl', Cfg), racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    process_create(path(swipl), [P, '--config', Cfg, '--sortie', D2],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(null), stderr(null), process(Pid)]),
    process_wait(Pid, exit(0)),
    directory_file_path(D, 'k.pl', K1), directory_file_path(D2, 'k.pl', K2),
    read_file_to_string(K1, S1, [encoding(utf8)]), read_file_to_string(K2, S2, [encoding(utf8)]), S1 == S2,
    manifeste(k022, M), memberchk(regle_pivot_dbnary(pivot_sens_a_sens_0_2_2), M),
    memberchk(comptes(transformer_couples_determines_hors_de_k, N), M), integer(N),
    connaissances_k:charger(D).

% la passe 1 en 0.2.2 ne diffère du K 0.2 que par le rang des couples (alignements, relations) et ce qui en dérive
test(les_couples_sont_ceux_de_la_regle_0_2) :-
    maplist([Nom, Ps]>>( construire_k(Nom, D), directory_file_path(D, 'k.pl', K), lire_termes(K, k, Ts),
                         findall(E-C, member(alignement(_, dbnary_fr, _, E, _, _, C, _, _, _), Ts), P0), sort(P0, Ps) ),
            [k02, k022], [A, B]),
    A == B, A \== [].

% la commande de fusion contrôle les manifestes avant de lire les passes : avec des passes vides, des manifestes admis
% mènent à l'erreur passe_vide, et deux règles différentes à entrees_de_k_differentes (chargée comme module, l'outil
% lancerait son main/0 : on l'emploie par sa ligne de commande)
fusionner(N1, N2, Code, Err) :-
    construire_k(N1, D1), construire_k(N2, D2), travail(T), racine(R),
    atomic_list_concat([T, '/vide_', N1, N2], V), ecrire(V, ""),
    atom_concat(V, '.sortie', S), atom_concat(V, '.rapport', Rap),
    directory_file_path(R, 'outils/sortie/fusion_rangs.pl', Outil),
    process_create(path(swipl), [Outil, '--passe1', V, '--k1', D1, '--passe2', V, '--k2', D2, '--sortie', S, '--rapport', Rap],
                   [environment(['LANG'='C.UTF-8']), stdout(null), stderr(pipe(E)), process(Pid)]),
    set_stream(E, encoding(utf8)), read_string(E, _, Err), close(E), process_wait(Pid, exit(Code)),
    \+ exists_file(S).
dit(Err, Mot) :- once(sub_string(Err, _, _, _, Mot)).

test(la_fusion_admet_la_regle_0_2_2_dans_les_deux_passes) :-
    fusionner(k022, k022m, Code, Err), Code == 1,
    dit(Err, "passe_vide(passe_1"), \+ dit(Err, "manifeste_inattendu"), \+ dit(Err, "entrees_de_k_differentes").

test(la_fusion_refuse_deux_regles_differentes, [forall(member(N1-N2, [k02-k022m, k022-k02m]))]) :-
    fusionner(N1, N2, Code, Err), Code == 1,
    dit(Err, "entrees_de_k_differentes"), dit(Err, "regle_pivot_dbnary(pivot_sens_a_sens_0_2_2)"),
    dit(Err, "regle_pivot_dbnary(pivot_sens_a_sens_0_2)").

:- end_tests(pivot_022_chaine).
