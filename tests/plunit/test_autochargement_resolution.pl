/*  La résolution des autochargements avant le premier document et le témoin des autochargements sous délai (spécification « aucun
    autochargement sous délai, garde par document » du 27/12, notée SPEC : D1, S1). Sans base ni K.

    SPEC, S1 : `oedipamaas/socle/autochargement.pl` exporte
      - resoudre_autochargements/0 : une seule fois par processus (drapeau), sur la racine du dépôt ;
      - resoudre_autochargements(+Racine) : même parcours, sans drapeau, limité aux prédicats dont le fichier source est sous Racine ;
      - autochargements_sous_delai(-N) : nombre d'appels à un prédicat non défini faits pendant qu'un délai de document est actif
        (nb_current(delai_actif, true)) depuis le début du processus.
    Parcours : AUCUN but n'est appelé ; prédicats définis localement, à clauses, dont le fichier est sous la racine ; le corps comme un
    but, plus tout terme lambda de yall trouvé n'importe où dans la tête ou le corps ; `M2:G2` dans M2 ; les arguments des méta-prédicats
    (entiers N : fermeture à N arguments ajoutés ; `^` ; `//`). Une exception pendant la résolution d'un prédicat n'est jamais silencieuse
    (avertissement qui le nomme, puis le parcours continue). Témoin : une clause de user:exception(undefined_predicate, …) qui, seulement
    sous délai, compte et avertit, puis échoue (l'autochargement ou l'existence_error ordinaires s'appliquent).

    La visibilité est lue avec current_predicate/1, qui n'autocharge pas. La fixture (fixture_autochargement.pl) a `system` pour base.

    GÉNÉRATEUR : graine fixée 20261227 ; graine variable : OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=<entier> (les tests ne tournent que si elle
    est posée ; la graine est écrite sur la sortie d'erreur). Nombre de modules tirés : OEDIPAMAAS_CAS_AUTOCHARGEMENT (60 par défaut).  */
% la fixture d'abord : ses lambdas doivent rester interprétées, donc elle est chargée avant tout ce qui chargerait library(yall)
:- use_module(fixture_autochargement, []).
:- use_module('../../oedipamaas/socle/autochargement').
:- use_module(library(plunit)).
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(time)).
:- use_module(library(filesex)).
:- encoding(utf8).

% plunit compte les avertissements avec aggregate_all/3, qu'il autocharge au premier besoin : chargé d'avance, pour qu'un avertissement émis
% pendant un délai (le témoin) ne se rappelle pas lui-même
:- @(use_module(library(aggregate)), plunit).

:- dynamic avant/1,            % avant(Module:Nom/Arité) : visible avant la première résolution
           resolu/0,
           capture/0,
           avertissement/1,    % le texte des avertissements émis pendant une capture
           non_defini/1.       % les appels de prédicats non définis des modules de la fixture pendant le contrôle d'exécution

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic dossier_des_tests/1.

:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.
user:message_hook(Terme, warning, Lignes) :-
    user:capture, format(string(S), "~q ~q", [Terme, Lignes]), assertz(user:avertissement(S)).

:- meta_predicate avec_capture(0).
avec_capture(But) :- setup_call_cleanup(assertz(capture), But, retractall(capture)).
vider_les_avertissements :- retractall(avertissement(_)).
averti_de(Nom) :- avertissement(S), sub_string(S, _, _, _, Nom).

visible(M:N/A) :- current_predicate(M:N/A).

% --- la fixture ----------------------------------------------------------------------------------------------------------

% cible(Construction, Module:Nom/Arité) : ce que la construction de la fixture rend nécessaire
cible(lambda_dans_le_corps, fixture_autochargement:list_to_heap/2).
cible(lambda_dans_le_corps, fixture_autochargement:maplist/2).
cible(fermeture, fixture_autochargement:empty_nb_set/1).
cible(fermeture_partielle, fixture_autochargement:add_nb_set/2).
cible(fermeture_deux_arguments, fixture_autochargement:transitive_closure/2).
cible(fermeture_deux_arguments, fixture_autochargement:maplist/3).
cible(fermeture_imbriquee, fixture_autochargement:list_to_ord_set/2).
cible(lambda_rangee_dans_un_fait, fixture_autochargement:top_sort/2).
cible(lambda_barre_rangee, fixture_autochargement:rb_new/1).
cible(lambda_a_variables_libres_rangee, fixture_autochargement:add_to_heap/4).
cible(lambda_dans_la_tete, fixture_autochargement:list_to_rbtree/2).
cible(lambda_enfouie_dans_une_donnee, fixture_autochargement:empty_heap/1).
cible(lambda_dans_une_variable, fixture_autochargement:heap_size/2).
cible(si_alors_sinon_et_negation, fixture_autochargement:rb_lookup/3).
cible(si_alors_sinon_et_negation, fixture_autochargement:base64/2).
cible(forall, fixture_autochargement:dedent_lines/3).
cible(forall, fixture_autochargement:indent_lines/3).
cible(findall, fixture_autochargement:reachable/3).
cible(catch, fixture_autochargement:neighbours/3).
cible(catch, fixture_autochargement:ugraph_layers/2).
cible(specification_chapeau, fixture_autochargement:ord_union/3).
cible(specification_dcg, fixture_autochargement:csv/3).
cible(meta_predicat_de_bibliotheque, fixture_autochargement:aggregate_all/3).
cible(meta_predicat_de_bibliotheque, fixture_autochargement:rb_insert/4).
cible(module_qualifie, fixture_autochargement_autre:vertices_edges_to_ugraph/3).
cible(fermeture_qualifiee, fixture_autochargement_autre:transpose_pairs/2).

construction(C) :- findall(C0, cible(C0, _), Cs0), list_to_set(Cs0, Cs), member(C, Cs).

% hors des cibles : des données qui ressemblent à des buts
non_cible(fixture_autochargement:map_list_to_pairs/3).
non_cible(fixture_autochargement:size_nb_set/2).

% l'état d'avant est relevé une fois, avant la première résolution ; puis la résolution, limitée au dossier des tests
preparer_la_fixture :-
    (   resolu -> true
    ;   retractall(avant(_)),
        forall(( cible(_, P) ; non_cible(P) ), ( visible(P) -> assertz(avant(P)) ; true )),
        dossier_des_tests(D),
        avec_capture(resoudre_autochargements(D)),
        assertz(resolu)
    ).

% les lambdas de la fixture sont bien interprétées (sans quoi les cas « lambda » ne prouveraient rien)
lambdas_interpretees :-
    clause(fixture_autochargement:cas_lambda_corps(_), B), sous_terme_lambda(B),
    clause(fixture_autochargement:rangee(R), true), R = '>>'(_, _).
sous_terme_lambda(T) :- sub_term_compose(S, T), S = '>>'(_, _), !.
sub_term_compose(T, T) :- compound(T).
sub_term_compose(S, T) :- compound(T), arg(_, T, A), sub_term_compose(S, A).

% --- les appels sous délai de la fixture -----------------------------------------------------------------------------------

% les arguments font terminer chaque appel (réussir, échouer ou lever une erreur d'usage) : seul l'autochargement est observé.
% cas_rangee_barre/1 n'est PAS appelé : la forme \X^Corps n'est pas exportée par library(yall) de SWI-Prolog 11.0.3 (son appel lève
% existence_error quoi qu'on fasse) ; seul le parcours de son corps est vérifié (cible rb_new/1)
appels_de_la_fixture([ cas_lambda_corps([[]]), cas_fermeture([_]), cas_fermeture_partielle(k, []), cas_fermeture_deux([[]], _),
                       cas_fermeture_imbriquee([[[b, a]]], _), cas_rangee([], _), cas_rangee_libres(pas_un_tas, _),
                       cas_en_tete([], _), cas_table(_), cas_variable(pas_un_tas, _), cas_si(b), cas_forall("a"), cas_findall([], _),
                       cas_catch([]), cas_chapeau(_), cas_dcg([0'a, 0',, 0'b]), cas_aggregat(pas_un_arbre, _), cas_module(_),
                       cas_module_fermeture([], _) ]).

% Les bibliothèques autochargent aussi EN INTERNE à leur premier appel (yall:must_be/2, base64:option/3, csv:eos/2 …) : ces prédicats ne
% sont pas sous la racine, la SPEC (S1, point 1) ne les vise pas. Ils sont chargés d'avance, hors délai, depuis un module à part de base
% `system` : rien n'est importé dans les modules de la fixture, dont les propres appels restent seuls observés.
prechauffer_les_internes_des_bibliotheques :-
    M = prechauffe_des_bibliotheques, set_module(M:base(system)),
    F = '>>'([X, Y], Y = X),
    forall(member(G, [ call(F, 1, _), call('/'({}, F), 1, _), list_to_heap([], H), add_to_heap(H, k, v, _),
                       empty_heap(_), heap_size(H, _), empty_nb_set(N), add_nb_set(k, N), transitive_closure([], _), top_sort([], _),
                       list_to_ord_set([b, a], _), rb_new(T), rb_insert(T, k, v, _), rb_lookup(k, _, T), list_to_rbtree([], _),
                       base64(b, _), dedent_lines("a", " ", _), indent_lines("> ", "a", _), reachable(a, [a-[]], _),
                       neighbours(a, [a-[]], _), ugraph_layers([], _), ord_union([a], [b], _), phrase(csv(_), [0'a, 0',, 0'b]),
                       aggregate_all(count, fail, _), maplist(=, [a], _), maplist(maplist(=), [[a]], _),
                       vertices_edges_to_ugraph([a], [], _), transpose_pairs([], _), setof(W, member(W, [a]), _) ]),
           ignore(catch(@(M:G, M), _, true))).

noter_non_defini(PI) :-
    (   PI = M:_, atom(M), sub_atom(M, 0, _, _, fixture_autochargement) -> assertz(non_defini(PI)) ; true ).

executer_la_fixture_sous_delai(Vus, Erreurs) :-
    retractall(non_defini(_)),
    prechauffer_les_internes_des_bibliotheques,
    appels_de_la_fixture(Gs),
    setup_call_cleanup(
        ( asserta((user:exception(undefined_predicate, PI, _) :- user:noter_non_defini(PI), fail), Ref), nb_setval(delai_actif, true) ),
        findall(G-E, ( member(G0, Gs), copy_term(G0, G),
                       ( catch(ignore(call_with_time_limit(10, fixture_autochargement:G)), Ex, true),
                         nonvar(Ex), ( Ex = error(existence_error(procedure, E), _) -> true ; Ex == time_limit_exceeded, E = Ex ) ) ), Erreurs),
        ( nb_setval(delai_actif, false), erase(Ref) )),
    findall(P, non_defini(P), Vus).

% --- le témoin ------------------------------------------------------------------------------------------------------------

sous_delai(Etat, But) :-
    setup_call_cleanup(nb_setval(delai_actif, Etat), But, nb_setval(delai_actif, false)).

% un prédicat qui n'existe nulle part, au nom neuf à chaque fois
appeler_un_absent(Nom) :-
    gensym_(predicat_absent_temoin_, Nom),
    catch(call(temoin_appels:Nom), error(existence_error(procedure, _), _), Leve = oui),
    Leve == oui.
gensym_(Base, Nom) :- flag(Base, N, N + 1), atom_concat(Base, N, Nom).

% le premier avertissement peut lui-même charger des messages : il est absorbé avant de compter
echauffer_le_temoin :- avec_capture(sous_delai(true, appeler_un_absent(_))).

compte(N) :- autochargements_sous_delai(N).

% --- les tests -------------------------------------------------------------------------------------------------------------

:- begin_tests(resolution_des_autochargements, [timeout(120)]).

% S1, contrôle : avant la résolution aucune cible n'est visible, les lambdas sont interprétées, aucun but n'a été appelé
test(la_fixture_demande_bien_une_resolution) :-
    lambdas_interpretees,
    preparer_la_fixture,
    findall(P, avant(P), Ps), assertion(Ps == []),
    assertion(\+ fixture_autochargement:appele(_)) .

% S1, positif : chaque construction de la fixture est visible après resoudre_autochargements(Racine)
test(visible_apres_la_resolution,
     [forall(construction(C)), setup(user:preparer_la_fixture)]) :-
    forall(cible(C, P), ( assertion(\+ avant(P)), assertion(visible(P)) )).

% S1, « aucun but n'est APPELÉ » ; contrôle de sensibilité : un appel effectif laisse bien une trace
test(aucun_but_n_est_appele, [setup(user:preparer_la_fixture), cleanup(retractall(fixture_autochargement:appele(_)))]) :-
    assertion(\+ fixture_autochargement:appele(_)),
    fixture_autochargement:cas_fermeture([]),
    assertion(fixture_autochargement:appele(cas_fermeture)).

% S1, négatif : une donnée qui ressemble à un but n'est pas parcourue
test(les_donnees_ne_sont_pas_parcourues, [forall(non_cible(P)), setup(user:preparer_la_fixture)]) :-
    assertion(\+ avant(P)),
    assertion(\+ visible(P)).

% S1, cas limite : but variable, module variable, prédicat absent partout : la résolution va au bout, et se refait sans erreur
test(buts_variables_et_predicats_absents_sans_erreur, [setup(user:preparer_la_fixture)]) :-
    dossier_des_tests(D), resoudre_autochargements(D), resoudre_autochargements(D),
    assertion(\+ visible(fixture_autochargement:predicat_absent_partout_yy/1)).

% D1 et S1 (« aucun autochargement sous délai » ; D1 nomme les lambdas interprétées, yall chargée au premier appel) : après la
% résolution, EXÉCUTER la fixture sous délai ne fait aucun appel à un prédicat non défini depuis les modules de la fixture, et ne lève
% aucune existence_error. (Les appels internes aux bibliothèques sont hors du périmètre de la racine et ne sont pas comptés ici.)
test(executer_apres_resolution_n_autocharge_rien, [setup(user:preparer_la_fixture), cleanup(retractall(fixture_autochargement:appele(_)))]) :-
    executer_la_fixture_sous_delai(Vus, Erreurs),
    assertion(Erreurs == []),
    assertion(Vus == []).

% S1 : resoudre_autochargements/0 parcourt la racine du dépôt, une seule fois par processus (drapeau) ; /1 n'a pas de drapeau.
% (ce test est le seul du fichier qui appelle /0 : c'est le premier appel du processus)
test(sans_argument_une_seule_fois_par_processus) :-
    dossier_des_tests(D),
    directory_file_path(D, fixture_autochargement_zero, F0), load_files(F0, [imports([])]),
    assertion(\+ visible(fixture_autochargement_zero:list_to_heap/2)),
    resoudre_autochargements,
    assertion(visible(fixture_autochargement_zero:list_to_heap/2)),
    directory_file_path(D, fixture_autochargement_tardif, F1), load_files(F1, [imports([])]),
    assertion(\+ visible(fixture_autochargement_tardif:empty_nb_set/1)),
    resoudre_autochargements,                                                % drapeau : rien de plus
    assertion(\+ visible(fixture_autochargement_tardif:empty_nb_set/1)),
    resoudre_autochargements(D),
    assertion(visible(fixture_autochargement_tardif:empty_nb_set/1)).

% S1, point 5 : une bibliothèque qui ne se charge pas : un avertissement qui nomme le prédicat, et le parcours continue.
% La faute est levée dans l'autochargement de SWI-Prolog, pour ce seul prédicat.
test(une_exception_de_resolution_est_signalee_et_le_parcours_continue,
     [setup(user:vider_les_avertissements), cleanup(user:oter_la_panne)]) :-
    module_temporaire(mod_panne, "cas(H) :- add_to_heap(a, b, c, H).\nautre(T) :- rb_new(T).\n", Dir),
    wrap_predicate('$autoload':verbose_autoload(PI, _), panne_de_test, W,
                   ( PI = mod_panne:add_to_heap/4 -> flag(pannes_levees, N, N + 1), throw(error(panne_injectee, context(injection/0, _))) ; W )),
    flag(pannes_levees, _, 0),
    avec_capture(resoudre_autochargements(Dir)),
    flag(pannes_levees, Levees, Levees),
    assertion(Levees >= 1),
    assertion(averti_de("add_to_heap")),
    assertion(visible(mod_panne:rb_new/1)),
    delete_directory_and_contents(Dir).

% S1, point 5, négatif : sans panne, la résolution n'avertit de rien
test(sans_panne_aucun_avertissement, [setup(user:vider_les_avertissements)]) :-
    module_temporaire(mod_sans_panne, "cas(H) :- add_to_heap(a, b, c, H).\nautre(T) :- rb_new(T).\n", Dir),
    avec_capture(resoudre_autochargements(Dir)),
    findall(A, avertissement(A), As), assertion(As == []),
    assertion(visible(mod_sans_panne:add_to_heap/4)), assertion(visible(mod_sans_panne:rb_new/1)),
    delete_directory_and_contents(Dir).

% propriété générale (S1), graine fixée : des modules tirés, sous la racine, sous un dossier frère dont le nom la prolonge, et dans un
% sous-dossier ; seules les cibles sous la racine donnée deviennent visibles, et aucun but n'est appelé
test(modules_tires_graine_fixee) :-
    modules_tires(20261227).

test(modules_tires_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', A), atom_number(A, G),
    format(user_error, "test_autochargement_resolution : graine ~w (OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=~w la rejoue)~n", [G, G]),
    modules_tires(G).

:- end_tests(resolution_des_autochargements).

:- begin_tests(autochargements_sous_delai, [timeout(60)]).

% S1, témoin : sous délai, un appel à un prédicat non défini incrémente le compteur, avertit en le nommant, puis ÉCHOUE (existence_error)
test(un_appel_non_defini_sous_delai_est_compte_et_signale, [setup(( user:echauffer_le_temoin, user:vider_les_avertissements ))]) :-
    compte(N0),
    avec_capture(sous_delai(true, appeler_un_absent(Nom))),
    compte(N1),
    assertion(N1 =:= N0 + 1),
    atom_string(Nom, S), assertion(averti_de(S)).

% S1 : « appels » : deux appels au même prédicat absent comptent deux fois
test(chaque_appel_compte, [setup(user:echauffer_le_temoin)]) :-
    compte(N0),
    avec_capture(sous_delai(true,
        forall(between(1, 2, _), catch(call(temoin_appels:predicat_absent_repete), error(existence_error(_, _), _), true)))),
    compte(N1),
    assertion(N1 =:= N0 + 2).

% S1 : le témoin échoue, donc le traitement ordinaire s'applique : un prédicat autochargeable appelé sous délai est autochargé et répond
test(l_autochargement_ordinaire_s_applique_apres_le_temoin) :-
    assertion(\+ visible(temoin_appels:list_to_ord_set/2)),
    compte(N0),
    avec_capture(sous_delai(true, temoin_appels:list_to_ord_set([b, a, b], L))),
    compte(N1),
    assertion(L == [a, b]),
    assertion(N1 > N0).

% S1, négatif : hors délai, ni compte ni avertissement ; le traitement ordinaire est le même
test(hors_delai_rien_n_est_compte, [setup(user:vider_les_avertissements)]) :-
    compte(N0),
    avec_capture(sous_delai(false, ( appeler_un_absent(_), temoin_appels:list_to_rbtree([a-1], T) ))),
    compte(N1),
    assertion(N1 =:= N0), assertion(nonvar(T)),
    assertion(\+ avertissement(_)).

% S1, négatif : sous délai, un prédicat défini ne compte pas
test(un_predicat_defini_ne_compte_pas) :-
    compte(N0),
    sous_delai(true, forall(between(1, 100, I), ( atom_number(A, I), atom_length(A, _) ))),
    compte(N1),
    assertion(N1 =:= N0).

% S1, cas limite : dans un fil où delai_actif n'est pas posé, rien n'est compté ; dans un fil où il l'est, l'appel est compté (le compte
% est celui du processus)
test(delai_non_pose_puis_pose_dans_un_fil, [setup(user:echauffer_le_temoin)]) :-
    compte(N0),
    thread_create(( \+ nb_current(delai_actif, _), appeler_un_absent(_) ), F1), thread_join(F1, E1),
    compte(N1),
    thread_create(( nb_setval(delai_actif, true), avec_capture(appeler_un_absent(_)) ), F2), thread_join(F2, E2),
    compte(N2),
    assertion(E1 == true), assertion(E2 == true),
    assertion(N1 =:= N0), assertion(N2 =:= N0 + 1).

% propriété générale (S1), graine fixée : le compte est exactement le nombre d'appels non définis faits sous délai
test(suites_tirees_graine_fixee, [setup(user:echauffer_le_temoin)]) :-
    suites_tirees(20261227).

test(suites_tirees_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _)), setup(user:echauffer_le_temoin)]) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', A), atom_number(A, G),
    format(user_error, "test_autochargement_resolution : graine ~w~n", [G]),
    suites_tirees(G).

:- end_tests(autochargements_sous_delai).

suites_tirees(Graine) :-
    set_random(seed(Graine)),
    forall(between(1, 30, K), une_suite(Graine, K)).

une_suite(Graine, K) :-
    random_between(0, 8, Long), length(Etats, Long), maplist([E]>>random_member(E, [true, false]), Etats),
    include(==(true), Etats, Sous), length(Sous, Attendu),
    compte(N0),
    avec_capture(forall(member(E, Etats), sous_delai(E, appeler_un_absent(_)))),
    compte(N1),
    (   N1 - N0 =:= Attendu -> true
    ;   format(user_error, "suite en échec : graine ~w, cas ~w, états ~w, compte ~w au lieu de ~w~n", [Graine, K, Etats, N1 - N0, Attendu]), fail
    ).

oter_la_panne :- ignore(catch(unwrap_predicate('$autoload':verbose_autoload/2, panne_de_test), _, true)).

% --- les modules tirés ------------------------------------------------------------------------------------------------------

% module_temporaire(+Nom, +Clauses, -Dossier) : un module de base `system`, dans un dossier neuf, chargé sans import
module_temporaire(Nom, Clauses, Dir) :-
    tmp_file(autochargement, Dir), make_directory(Dir),
    ecrire_module(Dir, Nom, Clauses).

ecrire_module(Dir, Nom, Clauses) :-
    atom_concat(Nom, '.pl', Fichier), directory_file_path(Dir, Fichier, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       format(S, ":- module(~q, []).~n:- set_module(base(system)).~n~s", [Nom, Clauses]), close(S)),
    load_files(F, [imports([])]).

% le bassin : des prédicats de bibliothèque autochargeables qu'un module de base `system` ne voit pas
bassin([list_to_heap/2, add_to_heap/4, heap_size/2, empty_nb_set/1, add_nb_set/2, size_nb_set/2, list_to_rbtree/2, rb_new/1,
        rb_insert/4, rb_lookup/3, vertices_edges_to_ugraph/3, transitive_closure/2, top_sort/2, reachable/3, neighbours/3,
        ugraph_layers/2, dedent_lines/3, indent_lines/3, base64/2, ord_union/3, transpose_pairs/2, map_list_to_pairs/3]).

enveloppe(G, (true, G)).
enveloppe(G, (G ; fail)).
enveloppe(G, (fail -> true ; G)).
enveloppe(G, (G -> true ; true)).
enveloppe(G, (G *-> true ; true)).
enveloppe(G, \+ G).
enveloppe(G, findall(x, G, _)).
enveloppe(G, findnsols(1, x, G, _)).
enveloppe(G, forall(G, true)).
enveloppe(G, forall(true, G)).
enveloppe(G, catch(G, _, true)).
enveloppe(G, catch(true, _, G)).
enveloppe(G, once(G)).
enveloppe(G, ignore(G)).
enveloppe(G, call(G)).
enveloppe(G, setof(V, W^(W = V, G), _)).
enveloppe(G, aggregate_all(count, G, _)).
enveloppe(G, call_cleanup(G, true)).
enveloppe(G, setup_call_cleanup(true, G, true)).
enveloppe(G, call(\_X^G, a)).
enveloppe(G, maplist([_E]>>G, [a])).
% (`_ = Terme` sur une variable inutilisée serait compilé en `true` : la variable est donc relue)
enveloppe(G, (L = [_P]>>G, nonvar(L))).

envelopper(0, G, G) :- !.
envelopper(N, G0, G) :-
    findall(G1, enveloppe(G0, G1), Gs), random_member(G1, Gs), N1 is N - 1, envelopper(N1, G1, G).

% un_cas(+Module, -Clauses, -ModuleDeLaCible, -Cible) : le texte d'un module dont une seule cible doit devenir visible
un_cas(Module, Texte, ModuleCible, Nom/Arite) :-
    bassin(B), random_member(Nom/Arite, B), length(Args, Arite), But =.. [Nom|Args],
    random_between(1, 5, Forme), random_between(0, 3, Prof),
    ModuleCible0 = Module,
    (   Forme =:= 1                                             % le but, enveloppé
    ->  envelopper(Prof, But, G), Clauses = [(cas(Args) :- compter, G)], ModuleCible = ModuleCible0
    ;   Forme =:= 2                                             % une fermeture, avec une partie des arguments
    ->  J is random(Arite), length(Donnes, J), append(Donnes, Restes, Args), Fermeture =.. [Nom|Donnes],
        envelopper(Prof, maplist_ou_call(Fermeture, Restes), G0), remplacer_fermeture(G0, G),
        Clauses = [(cas(Args) :- compter, G)], ModuleCible = ModuleCible0
    ;   Forme =:= 3                                             % une lambda rangée dans un fait, puis appelée
    ->  Clauses = [fait(Args>>But), (cas(X) :- compter, fait(L), call(L, X))], ModuleCible = ModuleCible0
    ;   Forme =:= 4                                             % une lambda rangée dans un fait, enfouie, jamais appelée
    ->  envelopper(Prof, But, G), Clauses = [fait(f(g([a-(Libre/([Y]>>(Y = Libre, G)))])))], ModuleCible = ModuleCible0
    ;   atom_concat(Module, '_autre', Autre),                   % module qualifié : la cible est dans l'autre module
        envelopper(Prof, Autre:But, G), Clauses = [(cas(Args) :- compter, G)], ModuleCible = Autre
    ),
    with_output_to(string(T0), forall(member(C, Clauses), portray_clause(C))),
    string_concat("compter :- flag(appels_modules_tires, N, N + 1).\n", T0, Texte).

% la place réservée maplist_ou_call(F, Args) devient call(F, Args...) ou maplist(F, Args...)
remplacer_fermeture(G0, G) :-
    (   nonvar(G0), G0 = maplist_ou_call(F, As)
    ->  random_member(Meta, [call, maplist]), G =.. [Meta, F|As]
    ;   compound(G0) -> compound_name_arguments(G0, N, A0), maplist(remplacer_fermeture, A0, A), compound_name_arguments(G, N, A)
    ;   G = G0
    ).

modules_tires(Graine) :-
    set_random(seed(Graine)),
    ( getenv('OEDIPAMAAS_CAS_AUTOCHARGEMENT', C0) -> atom_number(C0, Cas) ; Cas = 60 ),
    tmp_file(racine_tiree, Base), make_directory(Base),
    directory_file_path(Base, racine, R), directory_file_path(Base, racine_bis, Frere), directory_file_path(R, sous, Sous),
    forall(member(D, [R, Frere, Sous]), make_directory(D)),
    flag(appels_modules_tires, _, 0),
    findall(c(K, Lieu, M, P, Texte),
            ( between(1, Cas, K), format(atom(Mod), "gen_~w_~w", [Graine, K]), random_member(Lieu, [racine, frere, sous]),
              lieu(Lieu, R, Frere, Sous, D), un_cas(Mod, Texte, M, P), ecrire_module(D, Mod, Texte) ),
            Cs),
    length(Cs, Cas),
    % SWI-Prolog importe parfois un prédicat dès le CHARGEMENT du fichier (expansion des buts, quand des goal_expansion sont posées) : un tel
    % cas ne discrimine rien ; il est écarté et compté, et les deux tiers au moins doivent rester discriminants
    exclude(deja_visible, Cs, Cs1),
    length(Cs1, Utiles), Ecartes is Cas - Utiles,
    format(user_error, "modules tirés : graine ~w, ~w cas discriminants, ~w écartés (cible visible dès le chargement)~n", [Graine, Utiles, Ecartes]),
    assertion(3 * Utiles >= 2 * Cas),
    resoudre_autochargements(R),
    forall(( member(c(K, Lieu, M, P, Texte), Cs1), Lieu \== frere ),
           verifier_tire(Graine, K, Texte, visible(M:P), "sous la racine, cible non résolue")),
    forall(( member(c(K, frere, M, P, Texte), Cs1) ),
           verifier_tire(Graine, K, Texte, \+ visible(M:P), "hors de la racine (dossier frère), cible résolue quand même")),
    resoudre_autochargements(Frere),
    forall(( member(c(K, frere, M, P, Texte), Cs1) ),
           verifier_tire(Graine, K, Texte, visible(M:P), "racine du dossier frère donnée, cible non résolue")),
    flag(appels_modules_tires, Appels, Appels), assertion(Appels == 0),
    delete_directory_and_contents(Base).

deja_visible(c(_, _, M, P, _)) :- visible(M:P).

lieu(racine, R, _, _, R).
lieu(frere, _, F, _, F).
lieu(sous, _, _, S, S).

:- meta_predicate verifier_tire(+, +, +, 0, +).
verifier_tire(Graine, K, Texte, But, Quoi) :-
    (   call(But) -> true
    ;   format(user_error, "module tiré en échec (~s) : graine ~w, cas ~w~n~s~n", [Quoi, Graine, K, Texte]), fail
    ).
