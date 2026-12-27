/*  La garde par document (spécification « aucun autochargement sous délai, garde par document » du 27/12, notée SPEC : S2, D2 et
    critère A2). Sans base ni K.

    SPEC, S2 : dans oedipamaas.pl, `parcourir/7` et `lancer(texte(...))` appellent `ligne_gardee/5` (même signature que `une_ligne/5`) :
      - succès de `une_ligne/5` : la ligne inchangée (identité octet pour octet de toute sortie sans exception) ;
      - exception E, sauf `unwind(_)` et '$aborted' (relevées telles quelles) : remettre l'état par document (`delai_actif` à faux,
        `verification_limite` à `aucune`), puis la ligne `ligne_en_erreur(Ctx, Vs, Id, erreur_interne, null, Msg, L0)` passée par
        `valider_ligne/4`, mesures `m(erreur)`, et `print_message(error, …)` ; Msg commence par « exception hors du calcul du
        document : » suivi de `message_texte/2` de E ;
      - échec de `une_ligne/5` : même traitement, Msg « la ligne du document n'a pas pu être établie (échec sans exception) » ;
      - Id : `Doc.id` pour `item(_, ok(Doc))`, l'Id de `item(_, erreur(Id, …))`.
    Le document reste présent dans la sortie (code de sortie 1, compté au manifeste) ; le lot continue ; le chemin historique passe par
    la même garde.

    FAUTES INJECTÉES, de l'extérieur, par wrap_predicate/4 (library(prolog_wrap)) sur `oedipamaas:une_ligne/5`, `preparer/5` et sur les
    prédicats que D2 nomme comme hors du `catch` du calcul (`avec_lecture/5`, `avec_declaration/3`, `usages_du_document/4`,
    `valider_ligne/4`). Le code de production n'a aucun crochet. Les documents « sains » sont des documents à titre seul (sans texte de
    figure : ni lecteur ni noyau) et des erreurs d'entrée : leur ligne s'établit sans base. Les termes d'erreur injectés ont un contexte
    clos (le texte de `message_texte/2` ne dépend donc pas d'une pile remplie au moment de la capture).

    Les versions d'une ligne sont reprises comme dans test_memoire_commande.pl (première ligne de
    tests/donnees_flux/sortie_reference_texte.jsonl.gz, complétée).

    GÉNÉRATEUR : graine fixée 20261227 ; graine variable : OEDIPAMAAS_GRAINE_GARDE=<entier> (le test ne tourne que si elle est posée ; la
    graine est écrite sur la sortie d'erreur). Nombre de lots tirés : OEDIPAMAAS_CAS_GARDE (60 par défaut).  */
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(library(plunit)).
:- use_module(library(prolog_wrap)).
:- use_module(library(json)).
:- use_module(library(zlib)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

% plunit compte les avertissements avec aggregate_all/3, qu'il autocharge au premier besoin : chargé d'avance, pour qu'un avertissement émis
% pendant un délai (témoin des autochargements de la SPEC) ne se rappelle pas lui-même
:- @(use_module(library(aggregate)), plunit).

:- dynamic vu/1,              % les lignes reçues par parcourir/7 : vu(r(Ligne, Mesures, DelaiActif, VerificationLimite))
           faute/2,           % faute(Numero, Action) : ce que l'enveloppe fait pour l'item de ce numéro
           message_erreur/1,  % les messages de niveau error émis pendant une capture
           capture/0,
           etat_a_l_appel/3.  % etat_a_l_appel(Numero, DelaiActif, VerificationLimite) : l'état à l'entrée de une_ligne/5

:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.
user:message_hook(Terme, error, _) :- user:capture, assertz(user:message_erreur(Terme)).

:- prolog_load_context(directory, D), asserta(dossier_garde(D)).
:- dynamic dossier_garde/1.

% --- l'environnement d'un lot sans base ----------------------------------------------------------------------------------

versions_de_reference(Vs) :-
    dossier_garde(D), atom_concat(D, '/../donnees_flux/sortie_reference_texte.jsonl.gz', F),
    setup_call_cleanup(gzopen(F, read, S, [encoding(utf8)]), read_line_to_string(S, L), close(S)),
    atom_json_dict(L, J, []), marqueurs_recit:descripteur_m(Mr), sortie_noyau:politique_du_noyau(Politique),
    Vs = J.versions.put(marqueurs_recit, Mr).put(k_rangs, "absents").put(second_rang, "sans_objet").put(politique, Politique).

% la baseline historique n'a ni noyau, ni K, ni politique, ni marqueurs : la forme de ses versions (versions_du_chemin/3)
versions_pour(noyau, Vs) :- versions_de_reference(Vs).
versions_pour(historique, Vs) :-
    versions_de_reference(V0),
    ( del_dict(marqueurs_recit, V0, _, V1) -> true ; V1 = V0 ),
    ( del_dict(preference, V1, _, V2) -> true ; V2 = V1 ),
    Vs = V2.put(_{politique: null, noyau: null, k: null, k_mode: null, k_rangs: null, second_rang: "sans_objet", langues: null}).

ctx(Raisonneur, ctx{base: '', raisonneur: Raisonneur, genre: description, budget: 1000, delai: 30000, diagnostic: false, strict: false,
                    experience: [], figuration: [], k: aucun, preference: historique, preference_desc: aucune}).

% item_sain(+Genre, +Numero, +Id, -Item) : un item dont la ligne s'établit sans base
item_sain(titre, N, Id, item(N, ok(Doc))) :-
    oedipamaas:lire_entree(_{id: Id, titre: "Saint Jérôme et le lion", langue: "fr"}, ok(Doc), inconnu).
item_sain(entree, N, Id, item(N, erreur(Id, texte_absent, texte, Msg))) :-
    format(string(Msg), "ligne ~d : texte absent", [N]).

id_de_l_item(item(_, ok(Doc)), Id) :- Id = Doc.id.
id_de_l_item(item(_, erreur(Id, _, _, _)), Id).

% la préparation du noyau : sans_description pour un document sans texte de figure, sinon une analyse en échec (jamais d'analyseur)
prep_factice(Items, noyau(Analyses)) :-
    findall(N-A, ( member(item(N, ok(D)), Items),
                   ( oedipamaas:texte_de_figure(D, _) -> A = erreur("analyse factice") ; A = sans_description ) ), Ps),
    list_to_assoc(Ps, Analyses).

% --- l'injection ---------------------------------------------------------------------------------------------------------

envelopper_une_ligne :-
    wrap_predicate(oedipamaas:une_ligne(_Prep, _Ctx, _Vs, Item, L), injection_garde, W, user:agir(Item, L, W)).

agir(item(N, _), L, W) :-
    ( nb_current(delai_actif, D) -> true ; D = non_pose ),
    ( nb_current(verification_limite, V) -> true ; V = non_pose ),
    assertz(etat_a_l_appel(N, D, V)),
    (   faute(N, A) -> fauter(A, L, W) ; call(W) ).

% l'état par document est d'abord sali : une exception en plein calcul le laisse ainsi
fauter(lever(E), _, _) :- salir, throw(E).
fauter(echouer, _, _) :- salir, fail.
fauter(remplacer(L), L, _).

salir :- nb_setval(delai_actif, true), nb_setval(verification_limite, 12345.0).

% les faits dynamiques vivent dans `user` : les blocs de tests (module plunit_…) passent par ces prédicats, jamais par assertz
poser_faute(N, A) :- assertz(faute(N, A)).
oter_les_fautes :- retractall(faute(_, _)).
:- meta_predicate avec_capture(0), proteger(0).
avec_capture(But) :- setup_call_cleanup(assertz(capture), proteger(But), ( retractall(capture), nb_setval(delai_actif, false) )).
% une exception qui sort (unwind, ou garde absente) laisse delai_actif sali : il est remis, sans toucher à l'état d'un succès (qui est vérifié)
proteger(But) :- catch(But, E, ( nb_setval(delai_actif, false), nb_setval(verification_limite, aucune), throw(E) )).

assertz_fautes(Fautes) :- forall(member(N-A, Fautes), poser_faute(N, A)).
% dans_un_fil(+But, -Etat) : l'état final d'un fil qui exécute But (les compteurs globaux nb_ y sont neufs)
:- meta_predicate dans_un_fil(0, -).
dans_un_fil(But, Etat) :- avec_capture(( thread_create(But, Id), thread_join(Id, Etat) )).
nombre_de_messages_d_erreur(N) :- aggregate_all(count, message_erreur(_), N).

preparer_etat :-
    retractall(vu(_)), retractall(faute(_, _)), retractall(message_erreur(_)), retractall(etat_a_l_appel(_, _, _)),
    nb_setval(delai_actif, false), nb_setval(verification_limite, aucune).

nettoyer :-
    forall(member(P-Nom, [une_ligne/5-injection_garde, preparer/5-preparation_factice, avec_lecture/5-injection_point,
                          avec_declaration/3-injection_point, usages_du_document/4-injection_point, valider_ligne/4-injection_point]),
           ignore(catch(unwrap_predicate(oedipamaas:P, Nom), _, true))),
    retractall(capture), preparer_etat.

collecter(Ligne-Mes, E0, E) :-
    ( nb_current(delai_actif, D) -> true ; D = non_pose ),
    ( nb_current(verification_limite, V) -> true ; V = non_pose ),
    assertz(vu(r(Ligne, Mes, D, V))), E is E0 + 1,
    nb_setval(delai_actif, false).      % l'état est relevé : remis ici, pour qu'une garde qui l'oublie donne un échec et non un blocage

% parcourir_les(+Raisonneur, +Prep, +Items, -Recus) : parcourir/7 ; Recus : r(Ligne, Mesures, DelaiActif, VerificationLimite), dans l'ordre
parcourir_les(Raisonneur, Prep, Items, Recus) :-
    ctx(Raisonneur, Ctx), versions_pour(Raisonneur, Vs),
    retractall(vu(_)),
    avec_capture(oedipamaas:parcourir(Ctx, Vs, Prep, Items, user:collecter, 0, N)),
    findall(R, vu(R), Recus),
    length(Recus, N).

noyau_des(Items, Prep) :- prep_factice(Items, Prep).

lignes_de(Recus, Ls) :- maplist([r(L, _, _, _), L]>>true, Recus, Ls).

conforme(Ligne) :- oedipamaas:atom_json_dict_ecrit(Ligne, J), oedipamaas:valider_sortie(J, Es), Es == [].

message_attendu_d_une_exception(E, Prefixe) :-
    oedipamaas:message_texte(E, M), string_concat("exception hors du calcul du document : ", M, Prefixe).

% ligne_d_erreur_conforme_a_la_spec(+Raisonneur, +Id, +Recu) : la ligne du document en faute, telle que S2 la prescrit : erreur_interne,
% champ nul, l'id du document, la ligne de ligne_en_erreur/7 passée par valider_ligne/4, mesures m(erreur), et l'état par document remis
ligne_d_erreur_conforme_a_la_spec(Raisonneur, Id, r(L, Mes, Delai, Limite)) :-
    assertion(Mes == m(erreur)),
    assertion(Delai == false),
    assertion(Limite == aucune),
    assertion(L.document == Id),
    assertion(L.complet == false),
    assertion(L.codes == null),
    assertion(L.erreur.code == "erreur_interne"),
    assertion(L.erreur.champ == null),
    assertion(conforme(L)),
    ctx(Raisonneur, Ctx), versions_pour(Raisonneur, Vs),
    oedipamaas:ligne_en_erreur(Ctx, Vs, Id, erreur_interne, null, L.erreur.message, L0),
    oedipamaas:valider_ligne(Ctx, Vs, L0, Attendue),
    assertion(L =@= Attendue).

commence_par(Msg, Prefixe) :- sub_string(Msg, 0, _, _, Prefixe).

trois_items([I1, I2, I3]) :-
    item_sain(titre, 1, "d1", I1), item_sain(titre, 2, "d2", I2), item_sain(entree, 3, "d3", I3).

% les lignes des mêmes items sans aucune faute (la référence de « les autres inchangées »)
sans_faute(Items, Lignes) :-
    noyau_des(Items, Prep), parcourir_les(noyau, Prep, Items, Rs), lignes_de(Rs, Lignes).

% la forme de D1 (prédicat resté inconnu), avec un nom qui dit que la faute est injectée
erreur_injectee(error(existence_error(procedure, injection:faute_injectee/2), context(injection/0, injection))).

% --- ligne_gardee/5 ------------------------------------------------------------------------------------------------------

:- begin_tests(garde_document, [setup(user:preparer_etat), cleanup(user:nettoyer), timeout(120)]).

% S2, succès : la ligne de une_ligne/5 est rendue telle quelle, quel que soit ce terme (identité)
test(succes_la_ligne_est_inchangee, [setup(preparer_etat), cleanup(nettoyer)]) :-
    envelopper_une_ligne,
    Sentinelle = sentinelle(_{a: [1, "é", null]}, x)-m(_{lecture: 1.5}, 2.0),
    poser_faute(1, remplacer(Sentinelle)),
    item_sain(titre, 1, "d1", I), ctx(noyau, Ctx), versions_de_reference(Vs), noyau_des([I], Prep),
    oedipamaas:ligne_gardee(Prep, Ctx, Vs, I, L),
    assertion(L =@= Sentinelle),
    oter_les_fautes,
    % et sur des lignes réelles : ligne_gardee et une_ligne donnent la même chose, et aucun message d'erreur n'est émis
    trois_items(Items), noyau_des(Items, P3),
    avec_capture(forall(member(It, Items),
                        ( oedipamaas:une_ligne(P3, Ctx, Vs, It, A), oedipamaas:ligne_gardee(P3, Ctx, Vs, It, B), assertion(A =@= B) ))),
    assertion(\+ message_erreur(_)).

% S2 : exception sur ligne_gardee/5 appelée seule : la ligne d'erreur, et le prédicat réussit
test(exception_ligne_gardee_rend_la_ligne_d_erreur, [setup(preparer_etat), cleanup(nettoyer)]) :-
    envelopper_une_ligne, erreur_injectee(E), poser_faute(1, lever(E)),
    item_sain(titre, 1, "d1", I), ctx(noyau, Ctx), versions_de_reference(Vs), noyau_des([I], Prep),
    proteger(oedipamaas:ligne_gardee(Prep, Ctx, Vs, I, L-Mes)),
    nb_getval(delai_actif, D), nb_getval(verification_limite, V), nb_setval(delai_actif, false),
    ligne_d_erreur_conforme_a_la_spec(noyau, "d1", r(L, Mes, D, V)),
    message_attendu_d_une_exception(E, P), assertion(commence_par(L.erreur.message, P)).

% A2 : une exception pour UN document sur trois : trois lignes, celle-ci erreur_interne avec son id et le début de message prescrit,
% conforme ; les deux autres intactes ; le lot continue
test(exception_pour_un_document_sur_trois, [setup(preparer_etat), cleanup(nettoyer)]) :-
    trois_items(Items), sans_faute(Items, [R1, _, R3]), preparer_etat,
    envelopper_une_ligne, erreur_injectee(E), poser_faute(2, lever(E)),
    noyau_des(Items, Prep), parcourir_les(noyau, Prep, Items, Recus),
    assertion(length(Recus, 3)),
    Recus = [r(L1, _, _, _), Faute, r(L3, _, _, _)],
    assertion(L1 =@= R1), assertion(L3 =@= R3),
    assertion(L1.erreur == null), assertion(L3.erreur.code == "texte_absent"),
    ligne_d_erreur_conforme_a_la_spec(noyau, "d2", Faute),
    Faute = r(L2, _, _, _),
    message_attendu_d_une_exception(E, P), assertion(commence_par(L2.erreur.message, P)),
    % jamais silencieux : un message de niveau error
    assertion(message_erreur(_)),
    % l'état par document est remis avant le document suivant
    assertion(etat_a_l_appel(3, false, aucune)).

% S2, cas limite : le premier et le dernier document, et tous les documents ; resource_error comprise (la ligne est rendue)
test(exception_au_premier_au_dernier_et_partout, [setup(preparer_etat), cleanup(nettoyer)]) :-
    trois_items(Items), noyau_des(Items, Prep), envelopper_une_ligne,
    E = error(resource_error(memory), context(injection/0, "mémoire épuisée (injectée)")),
    forall(member(Fautifs, [[1], [3], [1, 2, 3]]),
           ( preparer_etat, forall(member(N, Fautifs), poser_faute(N, lever(E))),
             parcourir_les(noyau, Prep, Items, Recus), assertion(length(Recus, 3)),
             forall(nth1(N, Recus, R),
                    (   memberchk(N, Fautifs)
                    ->  nth1(N, Items, It), id_de_l_item(It, Id), ligne_d_erreur_conforme_a_la_spec(noyau, Id, R),
                        R = r(L, _, _, _), message_attendu_d_une_exception(E, P), assertion(commence_par(L.erreur.message, P))
                    ;   R = r(L, _, _, _), ( L.erreur == null -> true ; assertion(L.erreur.code == "texte_absent") )
                    )) )).

% S2 : toute exception autre que unwind(_) et '$aborted' est gardée : un terme qui n'est pas error/2, un alarme de délai, un atome
test(toute_exception_ordinaire_est_gardee, [setup(preparer_etat), cleanup(nettoyer),
                                            forall(member(E, [time_limit_exceeded, time_limit_exceeded(garde), un_atome, "une chaîne", terme(1, [a]),
                                                              error(domain_error(usage_du_code, inconnu), context(injection/0, classe)),
                                                              error(representation_error(max_arity), context(injection/0, x))]))]) :-
    trois_items(Items), noyau_des(Items, Prep), envelopper_une_ligne, poser_faute(1, lever(E)),
    parcourir_les(noyau, Prep, Items, [Faute, _, _]),
    ligne_d_erreur_conforme_a_la_spec(noyau, "d1", Faute),
    Faute = r(L, _, _, _), message_attendu_d_une_exception(E, P), assertion(commence_par(L.erreur.message, P)).

% S2, échec sans exception : même traitement, message prescrit EXACT
test(echec_sans_exception, [setup(preparer_etat), cleanup(nettoyer)]) :-
    trois_items(Items), sans_faute(Items, [R1, _, R3]), preparer_etat,
    envelopper_une_ligne, poser_faute(2, echouer),
    noyau_des(Items, Prep), parcourir_les(noyau, Prep, Items, [r(L1, _, _, _), Faute, r(L3, _, _, _)]),
    assertion(L1 =@= R1), assertion(L3 =@= R3),
    ligne_d_erreur_conforme_a_la_spec(noyau, "d2", Faute),
    Faute = r(L2, _, _, _),
    assertion(L2.erreur.message == "la ligne du document n'a pas pu être établie (échec sans exception)"),
    assertion(message_erreur(_)),
    assertion(etat_a_l_appel(3, false, aucune)).

% S2 : un item en erreur d'entrée garde son id ; cas limite : l'id nul d'une ligne illisible
test(un_item_en_erreur_d_entree_garde_son_id, [setup(preparer_etat), cleanup(nettoyer),
                                              forall(member(Action-Id, [lever(un_atome)-"e-7", echouer-"e-7", lever(un_atome)-null, echouer-null, echouer-42]))]) :-
    I = item(1, erreur(Id, ligne_illisible, '', "ligne 1 : JSON invalide")),
    noyau_des([I], Prep), envelopper_une_ligne, poser_faute(1, Action),
    parcourir_les(noyau, Prep, [I], [Faute]),
    ligne_d_erreur_conforme_a_la_spec(noyau, Id, Faute).

% S2 : le chemin historique passe par la même garde
test(le_chemin_historique_passe_par_la_garde, [setup(preparer_etat), cleanup(nettoyer)]) :-
    item_sain(entree, 1, "h1", I1), item_sain(entree, 2, "h2", I2), Items = [I1, I2],
    Prep = historique(aucune, [], []),
    envelopper_une_ligne, erreur_injectee(E), poser_faute(1, lever(E)),
    parcourir_les(historique, Prep, Items, [Faute, r(L2, _, _, _)]),
    ligne_d_erreur_conforme_a_la_spec(historique, "h1", Faute),
    Faute = r(L1, _, _, _), assertion(L1.raisonneur == "historique-t1t2"),
    assertion(L2.erreur.code == "texte_absent"), assertion(L2.document == "h2").

% S2, négatif : unwind(_) et '$aborted' sont relevées telles quelles ; aucune ligne ni aucun message d'erreur pour ce document, rien après
% lui. La première faute, ordinaire, montre que la garde est bien là (sans elle, ce test ne prouverait rien).
% Dans un fil à part : SWI-Prolog relance de lui-même unwind(abort) après la reprise d'un catch ; l'état du fil final le montre. Le message
% compté distingue la relance d'une garde qui attraperait tout avant que SWI ne relance.
test(les_interruptions_de_controle_sont_relevees_telles_quelles,
     [setup(preparer_etat), cleanup(nettoyer),
      forall(member(U, [unwind(abort), '$aborted', unwind(keyboard_interrupt), unwind(injection_de_test)]))]) :-
    trois_items(Items), noyau_des(Items, Prep), envelopper_une_ligne,
    assertz_fautes([1-lever(un_atome), 2-lever(U)]),
    ctx(noyau, Ctx), versions_de_reference(Vs),
    dans_un_fil(oedipamaas:parcourir(Ctx, Vs, Prep, Items, user:collecter, 0, _), Etat),
    assertion(Etat == exception(U)),
    findall(R, vu(R), Recus),
    assertion(Recus = [_]),
    Recus = [Premiere], ligne_d_erreur_conforme_a_la_spec(noyau, "d1", Premiere),
    assertion(\+ etat_a_l_appel(3, _, _)),
    nombre_de_messages_d_erreur(N1), assertion(N1 =:= 1),
    % ligne_gardee/5 seule : même chose
    item_sain(titre, 2, "d2", I2),
    dans_un_fil(oedipamaas:ligne_gardee(Prep, Ctx, Vs, I2, _), Etat2),
    assertion(Etat2 == exception(U)),
    nombre_de_messages_d_erreur(N2), assertion(N2 =:= 1).

% D2 et S2 : une exception levée dans chacun des points nommés par D2, hors du catch du calcul (et non à l'entrée de une_ligne/5) : la
% garde la reçoit aussi. Le second document n'est pas touché.
test(exception_aux_points_hors_du_calcul, [setup(preparer_etat), cleanup(nettoyer),
                                          forall(member(Point, [avec_lecture, avec_declaration, usages_du_document, valider_ligne]))]) :-
    item_sain(titre, 1, "d1", I1), item_sain(titre, 2, "d2", I2), Items = [I1, I2],
    sans_faute(Items, [_, R2]), preparer_etat,
    noyau_des(Items, Prep),
    E = error(domain_error(usage_du_code, injection), context(injection/0, Point)),
    point(Point, Tete, Doc),
    wrap_predicate(oedipamaas:Tete, injection_point, W, user:une_fois(Doc, E, W)),
    poser_faute(point, lever(E)),
    parcourir_les(noyau, Prep, Items, Recus),
    assertion(\+ faute(point, _)),            % l'injection a bien eu lieu
    Recus = [Faute, r(L2, _, _, _)],
    ligne_d_erreur_conforme_a_la_spec(noyau, "d1", Faute),
    Faute = r(L1, _, _, _), message_attendu_d_une_exception(E, P), assertion(commence_par(L1.erreur.message, P)),
    assertion(L2 =@= R2).

% A2 et S2, lot entier par la commande (lancer/4, preparer/5 factice) : toutes les lignes, la fautive en erreur_interne, les autres
% identiques octet pour octet à celles du même lot sans faute, code 1, comptée au manifeste, aucun fichier partiel laissé
test(le_lot_de_la_commande_continue_code_1, [setup(preparer_etat), cleanup(nettoyer)]) :-
    envelopper_preparer,
    lancer_lot(Code0, Lignes0, M0, _),
    assertion(Code0 == 0), assertion(M0.erreurs == 2), assertion(length(Lignes0, 4)),
    envelopper_une_ligne, erreur_injectee(E), poser_faute(2, lever(E)),
    lancer_lot(Code, Lignes, M, Partiel),
    assertion(Code == 1),
    assertion(M.documents == 4), assertion(M.erreurs == 3),
    assertion(Partiel == absent),
    assertion(length(Lignes, 4)),
    Lignes0 = [A1, _, A3, A4], Lignes = [B1, B2, B3, B4],
    assertion(B1 == A1), assertion(B3 == A3), assertion(B4 == A4),
    atom_json_dict(B2, D2, []),
    assertion(D2.document == "d2"), assertion(D2.erreur.code == "erreur_interne"),
    message_attendu_d_une_exception(E, P), assertion(commence_par(D2.erreur.message, P)),
    assertion(oedipamaas:valider_sortie(D2, [])).

% S2, `lancer(texte(...))` : la même garde ; la ligne est écrite, code 1
test(le_mode_texte_est_garde, [setup(preparer_etat), cleanup(nettoyer)]) :-
    envelopper_preparer,
    lancer_texte(Code0, D0),
    assertion(Code0 == 0), assertion(D0.erreur.code == "analyse_impossible"),        % négatif : sans faute, rien ne change
    envelopper_une_ligne, erreur_injectee(E), poser_faute(1, lever(E)),
    lancer_texte(Code, D),
    assertion(Code == 1),
    assertion(D.document == "texte"), assertion(D.erreur.code == "erreur_interne"),
    message_attendu_d_une_exception(E, P), assertion(commence_par(D.erreur.message, P)),
    assertion(oedipamaas:valider_sortie(D, [])),
    oter_les_fautes, poser_faute(1, echouer),
    lancer_texte(CodeE, DE),
    assertion(CodeE == 1),
    assertion(DE.erreur.message == "la ligne du document n'a pas pu être établie (échec sans exception)").

% propriété générale (S2, A2), graine fixée : lots tirés, fautes tirées
test(lots_tires_graine_fixee, [setup(preparer_etat), cleanup(nettoyer)]) :-
    lots_tires(20261227).

test(lots_tires_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_GARDE', _)), setup(preparer_etat), cleanup(nettoyer)]) :-
    getenv('OEDIPAMAAS_GRAINE_GARDE', A), atom_number(A, Graine),
    format(user_error, "test_garde_document : graine ~w (OEDIPAMAAS_GRAINE_GARDE=~w la rejoue)~n", [Graine, Graine]),
    lots_tires(Graine).

:- end_tests(garde_document).

% --- les points de D2 ----------------------------------------------------------------------------------------------------

% point(+Nom, -Tete, -IdVise) : l'enveloppe lève pour le premier appel du document d1
point(avec_lecture, avec_lecture(_, Doc, _, _, _), Doc).
point(avec_declaration, avec_declaration(Doc, _, _), Doc).
point(usages_du_document, usages_du_document(Doc, _, _, _), Doc).
point(valider_ligne, valider_ligne(_, _, L0, _), L0).

% la ligne d'erreur de la garde repasse par valider_ligne/4 : la faute n'est levée qu'une fois
une_fois(Sujet, E, W) :-
    (   faute(point, _), is_dict(Sujet), ( get_dict(id, Sujet, "d1") -> true ; get_dict(document, Sujet, "d1") )
    ->  retractall(faute(point, _)), salir, throw(E)
    ;   call(W)
    ).

% --- la commande, sans base ----------------------------------------------------------------------------------------------

envelopper_preparer :-
    wrap_predicate(oedipamaas:preparer(_Ctx, Items, Vs, Ms, Prep), preparation_factice, _W,
                   ( user:versions_de_reference(Vs), Ms = 0.0, user:prep_factice(Items, Prep) )).

entree_du_lot("{\"id\":\"d1\",\"titre\":\"Saint Jérôme et le lion\",\"langue\":\"fr\"}
{\"id\":\"d2\",\"titre\":\"Saint Georges et le dragon\",\"langue\":\"fr\"}
{ceci n'est pas du JSON
{\"id\":\"sans-texte\",\"langue\":\"en\"}
").

% lancer_lot(-Code, -LignesTexte, -Manifeste, -Partiel) : lancer(lot(E, S), ...)
lancer_lot(Code, Lignes, Manifeste, Partiel) :-
    tmp_file(garde_lot, D), make_directory(D),
    directory_file_path(D, 'e.jsonl', E), directory_file_path(D, 's.jsonl', S), directory_file_path(D, 's.manifeste.json', FM),
    entree_du_lot(T),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]), write(O, T), close(O)),
    ctx(noyau, Ctx),
    avec_capture(with_output_to(string(_), oedipamaas:lancer(lot(E, S), fr, Ctx, Code))),
    read_file_to_string(S, Str, [encoding(utf8)]),
    split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Lignes),
    setup_call_cleanup(open(FM, read, I, [encoding(utf8)]), json_read_dict(I, Manifeste), close(I)),
    atom_concat(S, '.partiel', P), ( exists_file(P) -> Partiel = present ; Partiel = absent ),
    delete_directory_and_contents(D).

lancer_texte(Code, Ligne) :-
    ctx(noyau, Ctx),
    avec_capture(with_output_to(string(T), oedipamaas:lancer(texte('Saint Jérôme dans son étude.'), fr, Ctx, Code))),
    atom_json_dict(T, Ligne, []).

% --- le générateur -------------------------------------------------------------------------------------------------------

exception_tiree(E) :-
    random_member(E, [error(type_error(integer, a), context(injection/0, "tiré")),
                      error(domain_error(usage_du_code, x), context(injection/0, "tiré")),
                      error(existence_error(procedure, noms_propres:maplist/3), context(noms_propres:normaliser_nom/2, injection)),
                      error(resource_error(memory), context(injection/0, "tiré")),
                      time_limit_exceeded, time_limit_exceeded(delai), un_atome, personnalise(1, "é \" \\"), 17]).

action_tiree(A) :-
    random_between(1, 6, K),
    (   K =< 2 -> exception_tiree(E), A = lever(E)
    ;   K =:= 3 -> A = echouer
    ;   A = aucune
    ).

lot_tire(Items, Actions) :-
    random_between(1, 7, N),
    findall(I, between(1, N, I), Ns),
    maplist([I, It, A]>>( random_member(G, [titre, entree]), format(string(Id), "doc-~d", [I]), item_sain(G, I, Id, It), action_tiree(A) ),
            Ns, Items, Actions).

lots_tires(Graine) :-
    set_random(seed(Graine)),
    ( getenv('OEDIPAMAAS_CAS_GARDE', C0) -> atom_number(C0, Cas) ; Cas = 60 ),
    envelopper_une_ligne,
    forall(between(1, Cas, K), un_lot_tire(Graine, K)).

un_lot_tire(Graine, K) :-
    lot_tire(Items, Actions),
    preparer_etat, noyau_des(Items, Prep), sans_faute(Items, Refs), preparer_etat,
    forall(nth1(I, Actions, A), ( A == aucune -> true ; assertz(faute(I, A)) )),
    (   parcourir_les(noyau, Prep, Items, Recus), verifier_lot(Items, Actions, Refs, Recus)
    ->  true
    ;   format(user_error, "lot tiré en échec : graine ~w, cas ~w, actions ~q~n", [Graine, K, Actions]), fail
    ).

verifier_lot(Items, Actions, Refs, Recus) :-
    length(Items, N), length(Recus, N),
    maplist(verifier_document, Items, Actions, Refs, Recus).

verifier_document(_, aucune, Ref, r(L, _, _, _)) :- L =@= Ref.
verifier_document(It, lever(E), _, R) :-
    id_de_l_item(It, Id), ligne_d_erreur_conforme_a_la_spec(noyau, Id, R),
    R = r(L, _, _, _), message_attendu_d_une_exception(E, P), commence_par(L.erreur.message, P).
verifier_document(It, echouer, _, R) :-
    id_de_l_item(It, Id), ligne_d_erreur_conforme_a_la_spec(noyau, Id, R),
    R = r(L, _, _, _), L.erreur.message == "la ligne du document n'a pas pu être établie (échec sans exception)".
