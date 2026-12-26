/*  Tests de l'implémentation de `config(pivot_rang_2, R2)` (docs/PIVOT_SENS_A_SENS.md, § 3 bis) : la validation de l'option,
    les alignements, relations, votes et marques que rend la transformation, le schéma de rang_relation/2, le contrôle INV-I10,
    et la chaîne complète sur les extraits de tests/donnees_ci (aucun prérequis hors du dépôt).

    I8 et I9 ne sont contrôlés ici que sur les faits de sens dont le nœud est un concept. Sur les sens ouverts (ouvert(Id)), la
    spécification se contredit (le Via réduit de la précision 0.2.1 et l'absence de relation en `cache` changent les sens ouverts) :
    la question est remontée à l'orchestrateur, et aucun test ne fixe ce comportement.  */
:- use_module('../../oedipamaas/k/transformer').
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/valider').
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- encoding(utf8).

% --- la validation de l'option ----------------------------------------------------------------------------------------------
r02(config(regle_pivot_dbnary, pivot_sens_a_sens_0_2)).
r01(config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)).
rang2(V, config(pivot_rang_2, V)).

:- begin_tests(pivot_rang2_impl_option).

test(absente_cache, [nondet]) :-
    pivot_rang_2_config([], R0), R0 == cache, r02(R), pivot_rang_2_config([R], R1), R1 == cache.
test(les_deux_valeurs) :-
    r02(R), rang2(cache, C), rang2(visible_marque, V),
    pivot_rang_2_config([R, C], R1), R1 == cache, pivot_rang_2_config([R, V], R2), R2 == visible_marque.
test(cache_admis_avec_la_regle_0_1) :-
    r01(R), rang2(cache, C), pivot_rang_2_config([R, C], R1), R1 == cache.
test(visible_marque_sans_regle,
     [throws(error(k_lecture('INV-E1', configuration(pivot_rang_2), exige_la_regle(pivot_sens_a_sens_0_2, _)), _))]) :-
    rang2(visible_marque, V), pivot_rang_2_config([V], _).
test(visible_marque_avec_la_regle_0_1,
     [throws(error(k_lecture('INV-E1', configuration(pivot_rang_2), exige_la_regle(pivot_sens_a_sens_0_2, _)), _))]) :-
    r01(R), rang2(visible_marque, V), pivot_rang_2_config([R, V], _).
test(valeur_inconnue, [throws(error(k_lecture('INV-E1', configuration(pivot_rang_2), valeur_mal_typee(_, visible)), _))]) :-
    r02(R), pivot_rang_2_config([R, config(pivot_rang_2, visible)], _).
test(valeur_non_atomique, [throws(error(k_lecture('INV-E1', configuration(pivot_rang_2), valeur_mal_typee(_, f(x))), _))]) :-
    r02(R), pivot_rang_2_config([R, config(pivot_rang_2, f(x))], _).
test(declaree_deux_fois,
     [throws(error(k_lecture('INV-E1', configuration(pivot_rang_2), cle_declaree_plusieurs_fois([cache, visible_marque])), _))]) :-
    r02(R), rang2(cache, C), rang2(visible_marque, V), pivot_rang_2_config([R, C, V], _).

:- end_tests(pivot_rang2_impl_option).

% --- la transformation -------------------------------------------------------------------------------------------------------
% WordNet : « bat » (deux synsets), « club » (deux, dont un commun avec « bat »), « mole » (un seul).
wn(Id, Lemme, C, entree(wordnet30, '3.0', Id, Lemme, prov(f, ligne(1), Id), [concept-C, categorie-n, langue-en, lex_id-0])).
fr(E, Forme, Sens, entree(dbnary_fr, v1, E, Forme, prov(f, bloc(E), E), [categorie-noun, langue-fr, sens-Sens])).
en(Tr, Forme, E, Sens, entree(dbnary_fr, v1, Tr, Forme, prov(f, bloc(Tr), Tr), [langue-en, traduction_de-E, sens-Sens])).

% « a » : sens 1 convergence bat/club (wn30:2-n, rang 1 ; wn30:1-n et wn30:3-n au rang 2) ; sens 2 monosémique (mole, rang 1)
jeu(Es) :-
    wn(w1, bat, 'wn30:1-n', W1), wn(w2, bat, 'wn30:2-n', W2), wn(w3, club, 'wn30:2-n', W3), wn(w4, club, 'wn30:3-n', W4),
    wn(w5, mole, 'wn30:4-n', W5),
    fr('db:a', a, ['db:a1', 'db:a2'], A),
    en('db:t1', bat, 'db:a', ['db:a1'], T1), en('db:t2', club, 'db:a', ['db:a1'], T2), en('db:t3', mole, 'db:a', ['db:a2'], T3),
    Es = [W1, W2, W3, W4, W5, A, T1, T2, T3].

termes(Options, R) :-
    jeu(Es),
    transformer([config(pivot, wordnet30)|Options],
                [ressource(dbnary_fr, v1, l, dbnary, s, d), ressource(wordnet30, '3.0', l, wordnet, s, d)|Es], R).

couples_de_relations(R, Methode, Ps) :-
    findall(C, member(relation(_, lexicalisation, [e(dbnary_fr, _, 'db:a'), C], alignement_automatique(Methode), _, _), R), Ps0),
    msort(Ps0, Ps).
marques(R, Ms) :- findall(Id-N, member(rang_relation(Id, N), R), Ms).
votes_de(R, Vs) :- findall(V, ( member(V, R), V = vote(_, _, _, _, _, _) ), Vs).

:- begin_tests(pivot_rang2_impl_transformation).

test(cache_identique_a_sans_option) :-
    r02(Regle), rang2(cache, C), termes([Regle], R0), termes([Regle, C], R1), R0 == R1,
    marques(R0, M), M == [].

test(visible_marque_statut_relation_vote) :-
    r02(Regle), rang2(visible_marque, V), termes([Regle, V], R),
    findall(C-S, member(alignement(_, _, _, _, _, _, C, alignement_automatique(pivot_forme_seule_0_2), S, _), R), Als0),
    msort(Als0, Als), Als == ['wn30:1-n'-proposee, 'wn30:3-n'-proposee],
    couples_de_relations(R, pivot_forme_seule_0_2, P2), P2 == ['wn30:1-n', 'wn30:3-n'],
    couples_de_relations(R, pivot_sens_a_sens_0_2, P1), P1 == ['wn30:2-n', 'wn30:4-n'],
    \+ member(alignement(_, _, _, _, _, _, _, _, rang_inferieur, _), R).

% I10, par construction : une marque par relation de rang 2, et pour elles seules
test(i10_une_marque_par_relation_de_rang_2) :-
    r02(Regle), rang2(visible_marque, V), termes([Regle, V], R),
    findall(Id-2, member(relation(Id, lexicalisation, _, alignement_automatique(pivot_forme_seule_0_2), _, _), R), P0),
    msort(P0, P), marques(R, M0), msort(M0, M), M == P, length(M, 2).

% les votes, les couples et les Via de rang 2 sont ceux de la règle 0.1
test(votes_et_via_de_la_regle_0_1) :-
    r01(R1), r02(R2), rang2(visible_marque, V), termes([R1], A), termes([R2, V], B),
    votes_de(A, Va), votes_de(B, Vb), Va == Vb,
    findall(C-Via, member(alignement(_, _, _, _, _, _, C, _, _, Via), A), Pa),
    forall(member(alignement(_, _, _, _, _, _, C, alignement_automatique(pivot_forme_seule_0_2), _, Via), B),
           memberchk(C-Via, Pa)).

test(determinisme, [nondet]) :-
    r02(Regle), rang2(visible_marque, V), termes([Regle, V], R1), termes([Regle, V], R2), R1 == R2.

:- end_tests(pivot_rang2_impl_transformation).

:- begin_tests(pivot_rang2_impl_format).

test(marque_admise) :- terme_valide(k, rang_relation('rel:x', 2), E), E == [].
test(rang_1_refuse, [fail]) :- terme_valide(k, rang_relation('rel:x', 1), []).
test(relation_vide_refusee, [fail]) :- terme_valide(k, rang_relation('', 2), []).
test(manifeste) :- terme_valide(manifeste, pivot_rang_2(visible_marque), E), E == [].

:- end_tests(pivot_rang2_impl_format).

% --- la chaîne complète sur les extraits -------------------------------------------------------------------------------------
racine(R) :- source_file(connaissances_k:charger(_), F), file_directory_name(F, D1), file_directory_name(D1, D2),
    file_directory_name(D2, R).

% la configuration de la CI, copiée avec des lignes ajoutées, son K nommé mis en mode `complet` (la CI est en `attestees_seules`,
% où une relation `proposee` ne donne aucun fait visible : I8 et I9 y seraient vides sur le rang 2) ; SansLion : sans le jugement qui vise un couple de rang 2 (sous la
% règle 0.2, ce jugement est une erreur de configuration, dans les deux modes : précision 0.3.2)
config_ci(Ajouts, SansLion, Dossier, Config) :-
    racine(R), tmp_file(rang2_cfg, Dossier), make_directory_path(Dossier),
    directory_file_path(R, 'oedipamaas/k/configs', Src),
    directory_file_path(Src, 'ci.pl', C0), directory_file_path(Dossier, 'ci.pl', Config),
    read_file_to_string(C0, S1, [encoding(utf8)]), en_mode_complet(S1, S0),
    directory_file_path(Src, 'jugements_ci.pl', J0), directory_file_path(Dossier, 'jugements_ci.pl', J),
    read_file_to_string(J0, SJ0, [encoding(utf8)]),
    ( SansLion == true -> sans_jugement_lion(SJ0, SJ) ; SJ = SJ0 ),
    ecrire(J, SJ),
    atomics_to_string([S0|Ajouts], S), ecrire(Config, S).
en_mode_complet(S0, S) :-
    once(sub_string(S0, Av, L, Ap, "iconographie_fr, attestees_seules).")),
    sub_string(S0, 0, Av, _, Debut), Fin0 is Av + L, sub_string(S0, Fin0, Ap, 0, Fin),
    atomics_to_string([Debut, "iconographie_fr, complet).", Fin], S).
sans_jugement_lion(S0, S) :-
    once(sub_string(S0, Av, _, _, "jugement(j_db_lion1_lion,")),
    sub_string(S0, 0, Av, _, Debut), sub_string(S0, Av, _, 0, Reste),
    once(sub_string(Reste, B, L, _, "[]).")), F is B + L, sub_string(Reste, F, _, 0, Fin),
    string_concat(Debut, Fin, S).
ecrire(F, S) :- setup_call_cleanup(open(F, write, W, [encoding(utf8)]), format(W, "~s", [S]), close(W)).

construire(Config, Sortie, Code) :- construire(Config, Sortie, Code, _).
construire(Config, Sortie, Code, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    process_create(path(swipl), [P, '--config', Config, '--sortie', Sortie],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    set_stream(E, encoding(utf8)),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).

ligne_02("config(regle_pivot_dbnary, pivot_sens_a_sens_0_2).\n").
ligne_vm("config(pivot_rang_2, visible_marque).\n").
ligne_cache("config(pivot_rang_2, cache).\n").
ligne_du_mode(sans_option, []).
ligne_du_mode(cache, [L]) :- ligne_cache(L).
ligne_du_mode(visible_marque, [L]) :- ligne_vm(L).

% les K de la chaîne, construits une fois : K(Nom, Dossier, Code)
:- dynamic k_de_test/3, a_nettoyer/1.
variante(regle_0_1, [], false).                  % tous les jugements de la CI : la règle 0.1 les accepte
variante(regle_0_1_sans_lion, [], true).
variante(cache, [L2, C], true) :- ligne_02(L2), ligne_cache(C).
variante(sans_option, [L2], true) :- ligne_02(L2).
variante(vm, [L2, V], true) :- ligne_02(L2), ligne_vm(V).
variante(vm_bis, [L2, V], true) :- ligne_02(L2), ligne_vm(V).

construire_les_variantes :-
    retractall(k_de_test(_, _, _)), retractall(a_nettoyer(_)),
    forall(variante(Nom, Ajouts, SansLion),
           ( config_ci(Ajouts, SansLion, DC, Cfg), tmp_file(rang2_k, D), assertz(a_nettoyer(DC)), assertz(a_nettoyer(D)),
             construire(Cfg, D, Code), assertz(k_de_test(Nom, D, Code)) )).
nettoyer :- forall(retract(a_nettoyer(D)), ( exists_directory(D) -> delete_directory_and_contents(D) ; true )).

lire(Nom, Fichier, Schema, Ts) :-
    k_de_test(Nom, D, _), directory_file_path(D, Fichier, F), lire_termes(F, Schema, Ts).

% les faits de sens dont le nœud est un concept, avec la nature de leur fondement, tels que le module les a chargés
faits_de_concept(Nom, Faits) :-
    k_de_test(Nom, D, 0), connaissances_k:charger(D),
    findall(f(L, Cat, Cle, N, Nature),
            ( connaissances_k:n_fond(sens(L, Cat, Cle, N), F), N \= ouvert(_), nature(F, Nature) ),
            Fs0),
    sort(Fs0, Faits), Faits \== [].
nature(attestee(_), attestee).
nature(postulat(P, _), postulat(P)).
nature(hypothese(N, _, _), hypothese(N)).

% le rang d'un fait de concept : 2 si toutes les relations que cite la provenance de son fondement sont de rang 2
faits_de_rang_1(Faits) :-
    findall(f(L, Cat, Cle, N),
            ( connaissances_k:n_fond(sens(L, Cat, Cle, N), F), N \= ouvert(_),
              provenance(F, Items), findall(R, member(rel(R), Items), Rs), Rs \== [],
              \+ forall(member(R, Rs), connaissances_k:rang_relation(R, 2)) ),
            Fs0),
    sort(Fs0, Faits).
provenance(attestee(prov_k(I, _)), I).
provenance(postulat(_, prov_k(I, _)), I).
provenance(hypothese(_, prov_k(I, _), _), I).

mutation_i10(Ts, Attendu) :-
    valider(Ts, [], Vs),
    findall(N-Id-Det, member(violation('INV-I10', N, relation(Id), Det), Vs), L),
    L == Attendu.

:- begin_tests(pivot_rang2_impl_chaine, [setup(construire_les_variantes), cleanup(nettoyer)]).

test(codes_de_sortie) :-
    findall(N-C, k_de_test(N, _, C), L),
    L == [regle_0_1-0, regle_0_1_sans_lion-0, cache-0, sans_option-0, vm-0, vm_bis-0].

test(valeur_invalide_code_2, [setup((config_ci(["config(pivot_rang_2, visible_marque).\n"], false, DC, Cfg), tmp_file(rang2_ko, D))),
                              cleanup(( delete_directory_and_contents(DC), ( exists_directory(D) -> delete_directory_and_contents(D) ; true ) ))]) :-
    construire(Cfg, D, Code), Code == 2, \+ exists_directory(D).

test(determinisme) :-
    k_de_test(vm, D1, _), k_de_test(vm_bis, D2, _),
    directory_file_path(D1, 'k.pl', K1), directory_file_path(D2, 'k.pl', K2),
    read_file_to_string(K1, S1, [encoding(utf8)]), read_file_to_string(K2, S2, [encoding(utf8)]), S1 == S2.

% cache et option absente : les mêmes termes (hors l'empreinte du fichier de configuration, qui diffère de la ligne ajoutée)
test(cache_identique_a_sans_option) :-
    lire(cache, 'k.pl', k, T0), lire(sans_option, 'k.pl', k, T1),
    exclude(est_fichier_redaction, T0, S0), exclude(est_fichier_redaction, T1, S1), S0 == S1,
    \+ member(rang_relation(_, _), S0).

test(manifeste_nomme_le_choix) :-
    lire(vm, 'manifeste.pl', manifeste, Mv), memberchk(pivot_rang_2(visible_marque), Mv),
    lire(sans_option, 'manifeste.pl', manifeste, Mc), memberchk(pivot_rang_2(cache), Mc),
    lire(regle_0_1, 'manifeste.pl', manifeste, M1), memberchk(pivot_rang_2(cache), M1).

test(marques_dans_k_et_chargees) :-
    lire(vm, 'k.pl', k, Ts),
    findall(Id, member(relation(Id, lexicalisation, _, alignement_automatique(pivot_forme_seule_0_2), _, _), Ts), R0),
    msort(R0, R), findall(Id, member(rang_relation(Id, 2), Ts), M0), msort(M0, M), M == R, M \== [],
    length(M, N),
    lire(vm, 'manifeste.pl', manifeste, Man), memberchk(comptes(transformer_relations_de_rang_2, N), Man),
    k_de_test(vm, D, 0), connaissances_k:charger(D),
    findall(Id, connaissances_k:rang_relation(Id, 2), C0), msort(C0, C), C == M,
    % un autre K chargé ensuite ne garde aucune marque du précédent
    k_de_test(cache, D2, 0), connaissances_k:charger(D2),
    \+ connaissances_k:rang_relation(_, _).

% I8, sur les nœuds de concept, avec les jugements de la CI qui visent des couples de rang 1 ou d'autres ressources
test(i8_faits_de_concept_de_la_regle_0_1) :-
    faits_de_concept(regle_0_1_sans_lion, F1), faits_de_concept(vm, F2), F1 == F2.

% précision 0.3.2 : le jugement sur le couple de rang 2 est une erreur de configuration (code 2), aucun k.pl
test(jugement_sur_un_rang_2_erreur_de_configuration,
     [forall(member(Mode, [cache, visible_marque, sans_option])),
      setup(( ligne_02(L2), ligne_du_mode(Mode, L), config_ci([L2|L], false, DC, Cfg), tmp_file(rang2_j, D) )),
      cleanup(( delete_directory_and_contents(DC), delete_directory_and_contents(D) ))]) :-
    construire(Cfg, D, Code, Err), Code == 2,
    forall(member(Mot, ["jugement_sur_un_couple_de_rang_2", "j_db_lion1_lion", "lion__nom__1", "wn30:02129165-n"]),
           once(sub_string(Err, _, _, _, Mot))),
    directory_file_path(D, 'k.pl', FK), \+ exists_file(FK).

% le même jugement sous la règle 0.1, et celui de « licorne » (couple de rang 1) sous la règle 0.2, s'appliquent
test(jugement_accepte_sous_la_0_1_et_sur_un_rang_1,
     [forall(member(Nom-Mot-C, [regle_0_1-'/lion__nom__1'-'wn30:02129165-n', regle_0_1-'/licorne__nom__1'-'wn30:10737964-n',
                                cache-'/licorne__nom__1'-'wn30:10737964-n', vm-'/licorne__nom__1'-'wn30:10737964-n']))]) :-
    lire(Nom, 'k.pl', k, Ts),
    once(( member(relation(Id, lexicalisation, [e(dbnary_fr, _, E), C], _, _, _), Ts), sub_atom(E, _, _, 0, Mot) )),
    memberchk(qualification(Id, S, _, Eff, _), Ts), S == attestee, Eff \== [],
    \+ memberchk(rang_relation(Id, 2), Ts).

% I9, sur les nœuds de concept
% (non vide : des faits de concept de rang 2 existent, sans quoi I9 ne contrôlerait rien)
test(i9_faits_de_concept_de_rang_1) :-
    faits_de_concept(cache, Fc0), findall(f(L, C, K, N), member(f(L, C, K, N, _), Fc0), Fc1), sort(Fc1, Fc),
    faits_de_concept(vm, Fm0), findall(f(L, C, K, N), member(f(L, C, K, N, _), Fm0), Fm1), sort(Fm1, Fm),
    faits_de_rang_1(Fv), Fv == Fc,
    ord_subtract(Fm, Fv, Rang2), Rang2 \== [].

% INV-I10 : aucun écart sur le K construit, et chaque mutation est rapportée
test(i10_k_construit) :- lire(vm, 'k.pl', k, Ts), mutation_i10(Ts, []).

test(i10_marque_retiree) :-
    lire(vm, 'k.pl', k, Ts), once(select(rang_relation(Id, 2), Ts, Ts1)),
    mutation_i10(Ts1, [primaire-Id-relation_de_rang_2_sans_marque]).

test(i10_marque_d_une_relation_de_rang_1) :-
    lire(vm, 'k.pl', k, Ts),
    once(member(relation(Id, lexicalisation, _, alignement_automatique(pivot_sens_a_sens_0_2), _, _), Ts)),
    mutation_i10([rang_relation(Id, 2)|Ts], [primaire-Id-marque_sans_relation_de_rang_2]).

test(i10_marque_sans_relation) :-
    lire(vm, 'k.pl', k, Ts),
    mutation_i10([rang_relation('rel:inexistante', 2)|Ts], [primaire-'rel:inexistante'-marque_sans_relation_de_rang_2]).

test(i10_relation_sans_alignement) :-
    lire(vm, 'k.pl', k, Ts),
    once(member(relation(Id, lexicalisation, [e(R, V, E), C], alignement_automatique(pivot_forme_seule_0_2), _, _), Ts)),
    once(select(alignement(_, R, V, E, _, _, C, _, _, _), Ts, Ts1)),
    mutation_i10(Ts1, [primaire-Id-relation_sans_alignement_de_rang_2]).

:- end_tests(pivot_rang2_impl_chaine).

est_fichier_redaction(fichier(_, redaction, 'ci.pl', _, _)).
