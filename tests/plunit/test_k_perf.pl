:- encoding(utf8).
/*  Les corrections de performance du chargeur et du compilateur de K (sans changement de garantie) :
    - compiler:ensemble_assoc/2 donne la même appartenance que ord_memberchk/2 sur une liste ordonnée close, ou sortie d'un findall/3 dont les variables
      sont renommées (comparaison standard, sans unification) ;
    - l'index valider_db:hyper_ab/3 est exactement le motif relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, _) de la règle K1,
      dans l'ordre des relations, et il est vidé avec la base ;
    - valider:verifier_c3_termes_lus/2 rend les mêmes violations que valider:verifier_c3/2 sur des termes valides ;
      verifier_c3/2 refuse toujours (INV-C2) un terme hors schéma, et le chargeur refuse (INV-C2) un k.pl dont un terme est hors schéma,
      avant tout contrôle INV-C3 (c'est ce qui permet au chargeur de ne pas refaire le contrôle de schéma), qu'il soit inconnu, mal typé
      ou non clos (un terme de K est clos : INV-C2, décision de l'orchestrateur du 07/12) ;
    - deux chargements successifs de deux K différents : la vue du second ne garde rien du premier (index hyper_ab et tables).
    Termes écrits à la main, ou K construits par construire.pl à partir de tests/donnees_ci/ (extraits du dépôt) ; aucune lecture de /home/user/donnees. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/k/compiler', []).
:- use_module('../../oedipamaas/k/valider', []).
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).

:- begin_tests(k_perf_ensemble_assoc).

test(appartenance_identique_a_ord_memberchk_sur_atomes_et_termes) :-
    Ens0 = [z, a, 'B', f(x, 1), f(x, 2), g(h(a)), 3, 1.5, [a, b], "s", ''],
    sort(Ens0, Ens),
    compiler:ensemble_assoc(Ens, A),
    Sondes = [z, a, 'B', b, f(x, 1), f(x, 3), f(_, 1), g(h(a)), g(_), 3, 4, 1.5, [a, b], [a], "s", '', y],
    forall(member(S, Sondes),
           (   ( ord_memberchk(S, Ens) -> M1 = oui ; M1 = non ),
               ( get_assoc(S, A, _) -> M2 = oui ; M2 = non ),
               M1 == M2 )).
test(ensemble_vide) :-
    compiler:ensemble_assoc([], A), \+ get_assoc(a, A, _).
% la précondition du commentaire : avec des variables PARTAGÉES avec la sonde, ord_memberchk/2 et get_assoc/3 divergent (ce cas est inatteignable aux
% deux appels du compilateur, dont les ensembles sortent d'un findall/3) ; le test fixe ce que la précondition exclut
test(precondition_variables_partagees_avec_la_sonde_exclues) :-
    Ens = [X, a], ord_memberchk(X, Ens),
    compiler:ensemble_assoc(Ens, A), \+ get_assoc(X, A, _).

:- end_tests(k_perf_ensemble_assoc).

% --- un K minimal à la main : deux hyperonymies lues, une hyperonymie par vote, une instance, une relation d'origine postulat_reference --------------
prov(L, I, prov('f:wordnet30:data.noun', ligne(L), I)).
termes(Termes) :-
    prov(1, r12, P1), prov(2, r23, P2), prov(3, r13, P3), prov(4, rinst, P4), prov(5, rpost, P5), prov(6, r12b, P6),
    Termes = [ ressource(wordnet30, '3.0', 'licence', wordnet, 'source', '2026-12-07'),
               relation(r12, hyperonymie, [a, b], lecture, ressource_externe, P1),
               relation(r12b, hyperonymie, [a, b], lecture, ressource_externe, P6),
               relation(r23, hyperonymie, [b, c], lecture, ressource_externe, P2),
               relation(r13, hyperonymie, [a, c], vote, ressource_externe, P3),
               relation(rinst, instance, [a, b], lecture, ressource_externe, P4),
               relation(rpost, hyperonymie, [c, d], lecture, postulat_reference, P5),
               concept(a, wordnet30, '3.0', prov('f:wordnet30:data.noun', ligne(1), a), [categorie-n]),
               concept(b, wordnet30, '3.0', prov('f:wordnet30:data.noun', ligne(2), b), [categorie-n]) ].

% un dossier de K dont le k.pl n'a que le texte donné (format/3, sans argument), le manifeste ne portant que sa propre empreinte
dossier_k_avec(D, Format) :-
    tmp_file(k_perf, D), make_directory(D),
    empreinte_terme([], H),
    directory_file_path(D, 'manifeste.pl', FM),
    setup_call_cleanup(open(FM, write, S, [encoding(utf8)]), ecrire_terme(S, empreinte_k(H)), close(S)),
    directory_file_path(D, 'k.pl', FK),
    setup_call_cleanup(open(FK, write, S1, [encoding(utf8)]), format(S1, Format, []), close(S1)),
    directory_file_path(D, 'violations.pl', FV),
    setup_call_cleanup(open(FV, write, S2, [encoding(utf8)]), true, close(S2)).

:- begin_tests(k_perf_hyper_ab).

test(hyper_ab_est_le_motif_de_k1_dans_l_ordre_des_relations) :-
    termes(T), valider:charger_db(T),
    findall(A-B-R, valider_db:hyper_ab(A, B, R), Index),
    findall(A-B-R, member(relation(R, hyperonymie, [A, B], lecture, ressource_externe, _), T), Motif),
    Index == Motif, Index == [a-b-r12, a-b-r12b, b-c-r23],
    findall(R, valider_db:hyper_ab(a, b, R), Rs), Rs == [r12, r12b],
    \+ valider_db:hyper_ab(a, c, _),             % le vote n'est pas une lecture
    \+ valider_db:hyper_ab(c, d, _),             % le postulat de référence n'est pas une ressource externe
    valider:liberer_db.
test(la_base_rechargee_remplace_l_index_et_liberer_db_le_vide) :-
    termes(T), valider:charger_db(T),
    valider:charger_db([]),
    \+ valider_db:hyper_ab(_, _, _),
    valider:charger_db(T), valider_db:hyper_ab(a, b, r12),
    valider:liberer_db,
    \+ valider_db:hyper_ab(_, _, _),
    \+ valider_db:relation(_, _, _, _, _, _).

:- end_tests(k_perf_hyper_ab).

:- begin_tests(k_perf_schema).

test(verifier_c3_termes_lus_rend_les_memes_violations_que_verifier_c3) :-
    termes(T),
    valider:verifier_c3(T, V1), valider:verifier_c3_termes_lus(T, V2),
    V1 == V2,
    % avec une violation de K1 (un fondement d'inclusion incohérent avec les statuts) : les mêmes violations des deux côtés
    T2 = [ qualification(r12, attestee, normal, [], []), qualification(r12b, attestee, normal, [], []),
           qualification(r23, attestee, normal, [], []),
           regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', e, j, hyperonymie, inclusion, [c]),
           qualification('regle:hyperonymie_vers_inclusion_0_1', attestee, normal, [], []),
           inclusion_k(a, b, 'regle:hyperonymie_vers_inclusion_0_1', r12, prov('f:wordnet30:data.noun', ligne(1), a)),
           fondement_k(inclus(a, b), hypothese(connaissance_contestee, prov_k([rel(r12)], []), conditions(toutes, iconographie_fr))) | T ],
    valider:verifier_c3(T2, W1), valider:verifier_c3_termes_lus(T2, W2),
    W1 == W2,
    memberchk(violation('INV-K1', _, inclus(a, b), fondement_d_inclusion_incoherent_avec_les_statuts(attendu(attestee), lu(connaissance_contestee))), W1).
test(verifier_c3_refuse_toujours_un_terme_hors_schema, [true(R == 'INV-C2')]) :-
    termes(T), catch(valider:verifier_c3([foo(1)|T], _), error(k_lecture(R, _, _), _), true).
test(le_chargeur_refuse_un_k_dont_un_terme_est_hors_schema_par_la_lecture, [true(R == 'INV-C2'), setup(dossier_k_hors_schema(D)), cleanup(delete_directory_and_contents(D))]) :-
    catch(connaissances_k:charger(D), error(k_lecture(R, _, _), _), true).

% INV-C2 : un terme MAL TYPÉ (foncteur et arité connus, argument du mauvais type) est refusé par la lecture, comme un terme inconnu
refus_c2(Texte, Err) :-
    catch(( lire_termes_texte(Texte, t, k, _), Err = accepte ), error(k_lecture('INV-C2', _, refus(Err, _)), _), true).
test(un_terme_mal_type_est_refuse_par_la_lecture, [true(Err = argument_invalide(relation/6, 4, methode, bidon))]) :-
    refus_c2("relation(r1, hyperonymie, [a, b], bidon, ressource_externe, prov('f:x', ligne(1), i)).", Err).
test(un_argument_de_type_atom_donne_en_entier_est_refuse, [true(Err = argument_invalide(mode_k/1, 1, atom, 1))]) :-
    refus_c2("mode_k(1).", Err).
test(un_terme_inconnu_est_refuse_par_la_lecture, [true(Err = terme_inattendu(foo/1))]) :-
    refus_c2("foo(1).", Err).
test(le_chargeur_refuse_un_k_dont_un_terme_est_mal_type_par_la_lecture, [true(R == 'INV-C2'), setup(dossier_k_avec(D, "mode_k(1).~n")), cleanup(delete_directory_and_contents(D))]) :-
    catch(connaissances_k:charger(D), error(k_lecture(R, _, refus(argument_invalide(mode_k/1, 1, atom, 1), _)), _), true).

% INV-C2 : un terme de K est CLOS. Les types methode, origine, loc, statut, bool et espece_i s'écrivent par unification de tête : sans le contrôle
% de clôture ils réussiraient sur une variable (type_ok/2 le montre), et le lecteur acceptait le terme (revue de la performance de K, E1).
non_clos(relation(r1, hyperonymie, [a, b], _, ressource_externe, prov('f:x', ligne(1), i)), methode).
non_clos(relation(r1, hyperonymie, [a, b], lecture, _, prov('f:x', ligne(1), i)), origine).
non_clos(relation(r1, hyperonymie, [a, b], lecture, ressource_externe, prov('f:x', _, i)), loc).
non_clos(qualification(r1, _, normal, [], []), statut).
non_clos(perimetre_restreint_k(_), bool).
non_clos(relation_individus_k(r1, _, a, b, c), espece_i).

test(un_type_a_unification_de_tete_reussit_sur_une_variable, [forall(non_clos(_, Ty))]) :-
    k_format:type_ok(Ty, _).
test(contre_exemple_de_la_revue_refuse_par_la_lecture, [true(Err == non_clos)]) :-
    refus_c2("relation(r1, hyperonymie, [a, b], M, ressource_externe, prov('f:x', ligne(1), i)).", Err).
test(un_terme_non_clos_est_refuse_par_type, [forall(non_clos(T, _)), true(Err == non_clos)]) :-
    terme_valide(k, T, Err).
test(un_terme_non_clos_est_refuse_par_la_lecture, [forall(non_clos(T, _)), true(Err == non_clos)]) :-
    format(string(Texte), "~q.", [T]), refus_c2(Texte, Err).
test(verifier_c3_refuse_un_terme_non_clos, [forall(non_clos(T, _)), true(R == 'INV-C2')]) :-
    termes(Ts), catch(valider:verifier_c3([T|Ts], _), error(k_lecture(R, _, _), _), true).
test(le_chargeur_refuse_un_k_dont_un_terme_n_est_pas_clos, [true(R == 'INV-C2'), setup(dossier_k_avec(D, "relation(r1, hyperonymie, [a, b], _, ressource_externe, prov('f:x', ligne(1), i)).~n")), cleanup(delete_directory_and_contents(D))]) :-
    catch(connaissances_k:charger(D), error(k_lecture(R, _, refus(non_clos, _)), _), true).

% un dossier de K : un manifeste réduit à sa propre empreinte, un k.pl dont le seul terme n'est pas dans le schéma, un violations.pl vide
dossier_k_hors_schema(D) :-
    tmp_file(k_perf, D), make_directory(D),
    empreinte_terme([], H),
    directory_file_path(D, 'manifeste.pl', FM),
    setup_call_cleanup(open(FM, write, S, [encoding(utf8)]), ecrire_terme(S, empreinte_k(H)), close(S)),
    directory_file_path(D, 'k.pl', FK),
    setup_call_cleanup(open(FK, write, S1, [encoding(utf8)]), format(S1, "foo(1).~n", []), close(S1)),
    directory_file_path(D, 'violations.pl', FV),
    setup_call_cleanup(open(FV, write, S2, [encoding(utf8)]), true, close(S2)).

:- end_tests(k_perf_schema).

% --- deux chargements successifs de deux K différents ------------------------------------------------------------------------------------
% Deux K construits par construire.pl sur les extraits du dépôt (tests/donnees_ci/, comme test_k_ci.pl) : le premier avec toutes les graines de
% WordNet de oedipamaas/k/configs/ci.pl, le second avec les deux premières seulement (un sous-arbre plus petit : moins d'hyperonymies, moins de mots).
% Aucun K pré-construit sous /home/user/donnees.
:- begin_tests(k_perf_deux_k).

racine(R) :- source_file(connaissances_k:charger(_), F), file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).

% construire_k(+Config, +Sortie) : la commande de la spécification (§ 6.3), lancée depuis la racine du dépôt ; elle doit rendre 0
construire_k(Config, Sortie) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    process_create(path(swipl), [P, '--config', Config, '--sortie', Sortie],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true
    ;   throw(error(construction_de_k_en_echec(Statut, Out, Err), _))
    ).

% la configuration de la CI, avec deux graines au lieu de six et sans jugement (les jugements d'essai portent sur des mots que ces deux graines
% n'atteignent plus : INV-J1 les refuserait) ; la ligne config(wordnet_graines, ...) absente est une erreur. Le fichier s'appelle configs/ci.pl
% (la configuration déclare redaction_fichier 'configs/ci.pl', relatif à son dossier parent), sous le dossier donné.
config_a_deux_graines(Dossier, Config) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/configs/ci.pl', Ci),
    directory_file_path(Dossier, configs, Sous), make_directory_path(Sous),
    directory_file_path(Sous, 'jugements_ci.pl', Jug),
    setup_call_cleanup(open(Jug, write, SJ, [encoding(utf8)]), true, close(SJ)),
    read_file_to_string(Ci, T, [encoding(utf8)]), split_string(T, "\n", "", Ls0),
    findall(L, ( member(L0, Ls0), ( sub_string(L0, 0, _, _, "config(wordnet_graines, ") -> L = "config(wordnet_graines, [lion, lamb])." ; L = L0 ) ), Ls),
    (   Ls \== Ls0 -> true ; throw(error(graines_introuvables_dans(Ci), _)) ),
    directory_file_path(Sous, 'ci.pl', Config),
    atomic_list_concat(Ls, '\n', A),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), write(S, A), close(S)).

% les deux K de l'essai, construits une fois (dans des dossiers temporaires, effacés à la fin du groupe)
:- dynamic k_construit/3.
deux_k(Tmp, K1, K2) :-
    (   k_construit(Tmp, K1, K2) -> true
    ;   tmp_file(k_perf_deux, Tmp), make_directory_path(Tmp),
        directory_file_path(Tmp, k1, K1), directory_file_path(Tmp, k2, K2),
        directory_file_path(Tmp, cfg, Cfg), make_directory_path(Cfg),
        config_a_deux_graines(Cfg, Config2),
        construire_k('oedipamaas/k/configs/ci.pl', K1), construire_k(Config2, K2),
        assertz(k_construit(Tmp, K1, K2)),
        at_halt(catch(delete_directory_and_contents(Tmp), _, true))
    ).

% la vue chargée : les tables du module de K (poser/1) et l'index hyper_ab de valider_db
tables([n_sens/4, n_concept/1, n_inclus/4, n_designe/3, n_alias/2, n_distincts/3, n_sans_appui/6, n_qualif/3, n_hdoc/2, n_dist_ind/5, n_ambigue/3,
        n_retenu/5, n_exh/3, n_fond/2, n_lexique_partiel/1, k_version/1, k_mode/1, k_usage/1, k_manifeste/1, k_perimetre/1, dossier_charge/1]).
vue(Vue) :-
    tables(Ts),
    findall(N/A-Fs, ( member(N/A, Ts), functor(H, N, A), findall(H, connaissances_k:H, Fs0), msort(Fs0, Fs) ), Tables),
    findall(A-B-R, valider_db:hyper_ab(A, B, R), HyperAb),
    Vue = vue(Tables, HyperAb).

% le motif de la règle K1 sur les termes du k.pl du dossier (ce que l'index doit contenir, dans l'ordre des relations)
hyper_ab_attendu(Dossier, Attendu) :-
    directory_file_path(Dossier, 'k.pl', FK), lire_termes(FK, k, Ts),
    findall(A-B-R, member(relation(R, hyperonymie, [A, B], lecture, ressource_externe, _), Ts), Attendu).

test(les_deux_k_different_par_l_index_et_par_les_tables, [setup(deux_k(_, K1, K2))]) :-
    hyper_ab_attendu(K1, H1), hyper_ab_attendu(K2, H2),
    H1 \== [], H2 \== [], H1 \== H2,
    subtract(H1, H2, Seul1), Seul1 \== [],         % le premier K a des hyperonymies que le second n'a pas
    connaissances_k:charger(K1), vue(V1),
    connaissances_k:charger(K2), vue(V2),
    V1 \== V2.
test(la_vue_du_second_chargement_ne_garde_rien_du_premier, [setup(deux_k(_, K1, K2))]) :-
    % référence : le second K chargé après un autre K, deux fois, avec le premier K entre les deux
    connaissances_k:charger(K2), vue(V2a),
    connaissances_k:charger(K1), vue(V1),
    connaissances_k:charger(K2), vue(V2b),
    V2a == V2b,
    V1 \== V2b,
    % l'index est exactement le motif de K2, et rien de K1 n'y reste
    V2b = vue(Tables2, HyperAb2),
    hyper_ab_attendu(K2, Attendu2), HyperAb2 == Attendu2,
    hyper_ab_attendu(K1, Attendu1), subtract(Attendu1, Attendu2, Residu), Residu \== [],
    forall(member(X, Residu), \+ memberchk(X, HyperAb2)),
    % les tables : aucun fait de K1 absent de K2 n'y reste
    V1 = vue(Tables1, _),
    forall(( member(NA-Fs1, Tables1), memberchk(NA-Fs2, Tables2), member(F, Fs1), \+ memberchk(F, Fs2) ),
           \+ ( memberchk(NA-Fs2b, Tables2), memberchk(F, Fs2b) )),
    memberchk(dossier_charge/1-[dossier_charge(K2)], Tables2).
test(un_chargement_refuse_par_la_lecture_laisse_la_vue_precedente_intacte, [setup(deux_k(_, K1, _))]) :-
    connaissances_k:charger(K1), vue(V1),
    dossier_k_avec(D, "foo(1).~n"),
    catch(connaissances_k:charger(D), error(k_lecture('INV-C2', _, _), _), true),
    delete_directory_and_contents(D),
    vue(V1b), V1 == V1b.

:- end_tests(k_perf_deux_k).
