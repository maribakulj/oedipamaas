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

    AMENDEMENT 2 (il précise S2, et l'attendu de ligne_d_erreur_conforme_a_la_spec/3 le suit) :
      - S2.2 : « La ligne de remplacement de la garde suit la convention des autres `erreur_interne` : `versions.langues` rempli comme
        pour le document, et `declarations` présent si le document a un titre (calculé sous sa propre garde ; si ce calcul échoue,
        absent et le message le dit). » « Comme pour le document » : {texte: L, requete: L}, L la langue du document, sur le chemin du
        noyau. Les déclarations sont celles de docs/INTEGRATION_NOYAU.md (protocole 1.4, « Déclaration de titre » : le champ `titre`,
        sinon le `texte` de genre titre ; `titre_texte` quand les deux existent et diffèrent ; espaces de bord retirés) ; la baseline
        historique ne porte ni langues ni déclarations (même section) ; une erreur d'entrée n'a pas de document.
      - S2.3 : « Le message de la garde est reproductible à l'octet : aucune variable libre nommée par son adresse (copie du terme
        puis numérotation des variables avant l'écriture). »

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
           etat_a_l_appel/3,  % etat_a_l_appel(Numero, DelaiActif, VerificationLimite) : l'état à l'entrée de une_ligne/5
           terme_courant/1.   % le terme à variables en cours de levée (générateur de S2.3)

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
    % les versions d'un lot, avant tout document : `langues` est nul (il est rempli ligne par ligne)
    Vs = J.versions.put(marqueurs_recit, Mr).put(k_rangs, "absents").put(second_rang, "sans_objet").put(politique, Politique)
              .put(langues, null).

% la baseline historique n'a ni noyau, ni K, ni politique, ni marqueurs : la forme de ses versions (versions_du_chemin/3)
versions_pour(noyau, Vs) :- versions_de_reference(Vs).
versions_pour(historique, Vs) :-
    versions_de_reference(V0),
    ( del_dict(marqueurs_recit, V0, _, V1) -> true ; V1 = V0 ),
    ( del_dict(preference, V1, _, V2) -> true ; V2 = V1 ),
    Vs = V2.put(_{politique: null, noyau: null, k: null, k_mode: null, k_rangs: null, second_rang: "sans_objet", langues: null}).

ctx(Raisonneur, ctx{base: '', raisonneur: Raisonneur, genre: description, budget: 1000, delai: 30000, diagnostic: false, strict: false,
                    experience: [], figuration: [], k: aucun, preference: historique, preference_desc: aucune}).

% item_sain(+Forme, +Numero, +Id, -Item) : un item dont la ligne s'établit sans base
item_sain(titre, N, Id, Item) :- item_document(_{titre: "Saint Jérôme et le lion", langue: "fr"}, N, Id, Item).
item_sain(entree, N, Id, item(N, erreur(Id, texte_absent, texte, Msg))) :-
    format(string(Msg), "ligne ~d : texte absent", [N]).

% item_document(+Champs, +Numero, +Id, -Item) : l'item d'un document lu par la commande elle-même
item_document(Champs, N, Id, item(N, ok(Doc))) :- oedipamaas:lire_entree(Champs.put(id, Id), ok(Doc), inconnu).

% formes de documents : Forme, Champs d'entrée, Déclarations attendues (aucune : pas de champ)
forme(titre_seul,      _{titre: "Saint Georges et le dragon", langue: "fr"}, _{titre: "Saint Georges et le dragon"}).
forme(titre_anglais,   _{titre: "The Judgement of Paris", langue: "en"}, _{titre: "The Judgement of Paris"}).
forme(titre_decrit,    _{titre: "La Vierge", description: "Une femme assise tient un enfant.", langue: "fr"}, _{titre: "La Vierge"}).
forme(titre_avec_bords, _{titre: "  Le Berger \t", langue: "fr"}, _{titre: "Le Berger"}).
forme(genre_titre,     _{texte: "Vanitas", genre: "titre", langue: "en"}, _{titre: "Vanitas"}).
forme(titre_et_texte,  _{titre: "Judith", texte: "Judith et Holopherne", genre: "titre", langue: "fr"},
                       _{titre: "Judith", titre_texte: "Judith et Holopherne"}).
forme(titre_et_meme_texte, _{titre: "Judith", texte: " Judith ", genre: "titre", langue: "en"}, _{titre: "Judith"}).
forme(sans_titre,      _{description: "Two men fight with swords.", langue: "en"}, aucune).
forme(titre_blanc,     _{titre: "   ", description: "Une femme tient une lyre.", langue: "fr"}, aucune).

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
                          avec_declaration/3-injection_point, usages_du_document/4-injection_point, valider_ligne/4-injection_point,
                          declaration_de_titre/2-injection_point]),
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

% ce que S2.2 attend d'un item : les versions et les déclarations de la ligne de remplacement
attendu_de_l_item(noyau, item(_, ok(Doc)), Vs0, Vs, Decl) :- !,
    atom_string(Doc.langue, L), Vs = Vs0.put(langues, _{texte: L, requete: L}),
    declarations_de_la_spec(Doc, Decl).
attendu_de_l_item(_, _, Vs, Vs, aucune).

% docs/INTEGRATION_NOYAU.md, « Déclaration de titre » (écrit ici, sans appeler le moteur)
declarations_de_la_spec(Doc, Decl) :-
    ( chaine_non_vide(Doc, titre, Titre) -> true ; Titre = aucun ),
    ( genre_titre(Doc), chaine_non_vide(Doc, texte, Texte) -> true ; Texte = aucun ),
    (   Titre == aucun, Texte == aucun -> Decl = aucune
    ;   Titre == aucun -> Decl = _{titre: Texte}
    ;   ( Texte == aucun ; Texte == Titre ) -> Decl = _{titre: Titre}
    ;   Decl = _{titre: Titre, titre_texte: Texte}
    ).
genre_titre(Doc) :- get_dict(genre, Doc, G), ( G == titre ; G == "titre" ), !.
chaine_non_vide(Doc, K, V) :- get_dict(K, Doc, V0), split_string(V0, "", " \t\n", [V]), V \== "".

id_de_l_item(item(_, ok(Doc)), Id) :- get_dict(id, Doc, Id).
id_de_l_item(item(_, erreur(Id, _, _, _)), Id).

% ligne_d_erreur_conforme_a_la_spec(+Raisonneur, +Item, +Recu) : la ligne du document en faute, telle que S2 et S2.2 la prescrivent :
% erreur_interne, champ nul, l'id du document, la ligne de ligne_en_erreur/7 (avec les langues du document) complétée de ses
% déclarations et passée par valider_ligne/4, mesures m(erreur), et l'état par document remis
ligne_d_erreur_conforme_a_la_spec(Raisonneur, Item, r(L, Mes, Delai, Limite)) :-
    id_de_l_item(Item, Id),
    assertion(Mes == m(erreur)),
    assertion(Delai == false),
    assertion(Limite == aucune),
    assertion(L.document == Id),
    assertion(L.complet == false),
    assertion(L.codes == null),
    assertion(L.erreur.code == "erreur_interne"),
    assertion(L.erreur.champ == null),
    assertion(conforme(L)),
    ctx(Raisonneur, Ctx), versions_pour(Raisonneur, Vs0),
    attendu_de_l_item(Raisonneur, Item, Vs0, Vs, Decl),
    oedipamaas:ligne_en_erreur(Ctx, Vs, Id, erreur_interne, null, L.erreur.message, L0),
    ( Decl == aucune -> L1 = L0 ; L1 = L0.put(declarations, Decl) ),
    oedipamaas:valider_ligne(Ctx, Vs, L1, Attendue),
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
    ligne_d_erreur_conforme_a_la_spec(noyau, I, r(L, Mes, D, V)),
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
    Items = [_, I2, _], ligne_d_erreur_conforme_a_la_spec(noyau, I2, Faute),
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
                    ->  nth1(N, Items, It), ligne_d_erreur_conforme_a_la_spec(noyau, It, R),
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
    Items = [I1|_], ligne_d_erreur_conforme_a_la_spec(noyau, I1, Faute),
    Faute = r(L, _, _, _), message_attendu_d_une_exception(E, P), assertion(commence_par(L.erreur.message, P)).

% S2, échec sans exception : même traitement, message prescrit EXACT
test(echec_sans_exception, [setup(preparer_etat), cleanup(nettoyer)]) :-
    trois_items(Items), sans_faute(Items, [R1, _, R3]), preparer_etat,
    envelopper_une_ligne, poser_faute(2, echouer),
    noyau_des(Items, Prep), parcourir_les(noyau, Prep, Items, [r(L1, _, _, _), Faute, r(L3, _, _, _)]),
    assertion(L1 =@= R1), assertion(L3 =@= R3),
    Items = [_, I2, _], ligne_d_erreur_conforme_a_la_spec(noyau, I2, Faute),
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
    ligne_d_erreur_conforme_a_la_spec(noyau, I, Faute).

% S2 : le chemin historique passe par la même garde
test(le_chemin_historique_passe_par_la_garde, [setup(preparer_etat), cleanup(nettoyer)]) :-
    item_sain(entree, 1, "h1", I1), item_sain(entree, 2, "h2", I2), Items = [I1, I2],
    Prep = historique(aucune, [], []),
    envelopper_une_ligne, erreur_injectee(E), poser_faute(1, lever(E)),
    parcourir_les(historique, Prep, Items, [Faute, r(L2, _, _, _)]),
    ligne_d_erreur_conforme_a_la_spec(historique, I1, Faute),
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
    Recus = [Premiere], Items = [I1|_], ligne_d_erreur_conforme_a_la_spec(noyau, I1, Premiere),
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
    ligne_d_erreur_conforme_a_la_spec(noyau, I1, Faute),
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
    langues_et_declarations(D2, "fr", _{titre: "Saint Georges et le dragon"}),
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
    langues_et_declarations(D, "fr", aucune),                                        % --texte d'une description : pas de titre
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

% --- amendement 2 : S2.2 et S2.3 ----------------------------------------------------------------------------------------

:- begin_tests(garde_document_amendement_2, [setup(user:preparer_etat), cleanup(user:nettoyer), timeout(120)]).

% S2.2, positif et limites (titre seul, genre titre, titre et texte, espaces de bord, deux langues) : la ligne de remplacement porte
% versions.langues et les déclarations du document, pour une exception comme pour un échec sans exception
test(ligne_de_remplacement_avec_langues_et_declarations,
     [setup(preparer_etat), cleanup(nettoyer),
      forall(( member(F, [titre_seul, titre_anglais, titre_decrit, titre_avec_bords, genre_titre, titre_et_texte,
                          titre_et_meme_texte]),
               member(A, [lever(un_atome), echouer]) ))]) :-
    forme(F, Champs, Decl), item_document(Champs, 1, "d1", I),
    ligne_en_faute(I, A, L),
    atom_string(Champs.langue, Langue),
    langues_et_declarations(L, Langue, Decl).

% S2.2, négatif : un document sans titre (ou au titre blanc) a ses langues et AUCUN champ declarations
test(document_sans_titre_sans_declarations, [setup(preparer_etat), cleanup(nettoyer),
                                             forall(member(F, [sans_titre, titre_blanc]))]) :-
    forme(F, Champs, _), item_document(Champs, 1, "d1", I),
    ligne_en_faute(I, lever(un_atome), L),
    atom_string(Champs.langue, Langue),
    langues_et_declarations(L, Langue, aucune).

% S2.2, négatif : une erreur d'entrée n'a pas de document (ni langues ni déclarations) ; la baseline n'en porte pas non plus
test(erreur_d_entree_et_baseline_sans_langues_ni_declarations, [setup(preparer_etat), cleanup(nettoyer)]) :-
    item_sain(entree, 1, "e1", I),
    ligne_en_faute(I, lever(un_atome), L),
    assertion(L.versions.langues == null), assertion(\+ get_dict(declarations, L, _)),
    preparer_etat, nettoyer, envelopper_une_ligne, poser_faute(1, lever(un_atome)),
    item_sain(titre, 1, "h1", IT),
    parcourir_les(historique, historique(aucune, [], []), [IT], [r(H, _, _, _)]),
    assertion(H.erreur.code == "erreur_interne"),
    assertion(H.versions.langues == null), assertion(\+ get_dict(declarations, H, _)),
    assertion(conforme(H)).

% S2.2, cas limite : « calculé sous sa propre garde ; si ce calcul échoue, absent et le message le dit » : le calcul de la
% déclaration du document d1 lève ; la ligne est rendue sans declarations, son message le dit, les autres documents sont intacts
test(le_calcul_de_la_declaration_echoue, [setup(preparer_etat), cleanup(nettoyer),
                                          forall(member(E, [error(domain_error(injection, calcul), context(injection/0, x)),
                                                            error(resource_error(memory), context(injection/0, x)),
                                                            un_atome]))]) :-
    item_sain(titre, 1, "d1", I1), item_sain(titre, 2, "d2", I2), Items = [I1, I2],
    sans_faute(Items, [_, R2]), preparer_etat,
    noyau_des(Items, Prep),
    wrap_predicate(oedipamaas:declaration_de_titre(Doc, _), injection_point, W, user:titre_en_panne(Doc, E, W)),
    flag(calculs_en_panne, _, 0),
    parcourir_les(noyau, Prep, Items, Recus),
    flag(calculs_en_panne, N, N), assertion(N >= 1),                                % l'injection a bien eu lieu
    assertion(Recus = [_, _]),
    Recus = [r(L1, M1, D1, V1), r(L2, _, _, _)],
    assertion(M1 == m(erreur)), assertion(D1 == false), assertion(V1 == aucune),
    assertion(L1.erreur.code == "erreur_interne"),
    assertion(commence_par(L1.erreur.message, "exception hors du calcul du document : ")),
    assertion(\+ get_dict(declarations, L1, _)),
    assertion(mentionne_la_declaration(L1.erreur.message)),
    langues_du_texte(L1, "fr"),
    assertion(conforme(L1)),
    assertion(L2 =@= R2).

% S2.2 et S2 : l'arrêt demandé PENDANT le calcul de la déclaration de la ligne de remplacement n'est pas avalé par sa garde
test(un_arret_pendant_le_calcul_de_la_declaration_est_releve, [setup(preparer_etat), cleanup(nettoyer),
                                                             forall(member(U, [unwind(injection_de_test), '$aborted']))]) :-
    item_sain(titre, 1, "d1", I), noyau_des([I], Prep), ctx(noyau, Ctx), versions_de_reference(Vs),
    envelopper_une_ligne, poser_faute(1, lever(un_atome)),
    wrap_predicate(oedipamaas:declaration_de_titre(Doc, _), injection_point, W, user:titre_en_panne(Doc, U, W)),
    flag(calculs_en_panne, _, 0),
    dans_un_fil(oedipamaas:ligne_gardee(Prep, Ctx, Vs, I, _), Etat),
    assertion(Etat == exception(U)).

% S2.3 : le message est le même à l'octet sur deux exécutions d'une exception dont le terme contient une variable libre ; la seconde
% exécution a des piles occupées autrement (les adresses des variables changent). Il nomme encore le terme et garde le début prescrit
test(message_reproductible_avec_des_variables_libres, [setup(preparer_etat), cleanup(nettoyer),
                                                       forall(terme_a_variables(Nom, Foncteur, _))]) :-
    message_de_la_garde(Nom, 0, M1),
    message_de_la_garde(Nom, 200000, M2),
    assertion(M1 == M2),
    assertion(sans_adresse_de_variable(M1)), assertion(sans_adresse_de_variable(M2)),
    assertion(commence_par(M1, "exception hors du calcul du document : ")),
    assertion(sub_string(M1, _, _, _, Foncteur)).

% S2.3, négatif : la numérotation ne confond pas des variables distinctes et ne sépare pas une variable partagée
test(le_partage_des_variables_reste_lisible, [setup(preparer_etat), cleanup(nettoyer)]) :-
    message_de_la_garde(partage_xxy, 0, XXY), message_de_la_garde(partage_xyy, 0, XYY),
    message_de_la_garde(partage_xyz, 0, XYZ), message_de_la_garde(partage_xxx, 0, XXX),
    sort([XXY, XYY, XYZ, XXX], Distincts),
    assertion(length(Distincts, 4)).

% S2.3, négatif : un terme clos qui RESSEMBLE à des variables (atomes, chaînes) est écrit tel quel
test(les_atomes_qui_ressemblent_a_des_variables_sont_intacts, [setup(preparer_etat), cleanup(nettoyer)]) :-
    E = g('_123', "_G4567", '_'),
    message_de_l_exception(E, 0, M), message_attendu_d_une_exception(E, P), assertion(commence_par(M, P)).

% S2.3 et A2, à l'octet sur la sortie de la commande : deux lancements du même lot écrivent la même ligne d'erreur
test(la_ligne_ecrite_est_reproductible_a_l_octet, [setup(preparer_etat), cleanup(nettoyer)]) :-
    envelopper_preparer, envelopper_une_ligne,
    poser_faute(2, lever(error(type_error(integer, _), _))),
    lancer_lot(C1, Lignes1, _, _),
    occuper_les_piles(200000, Garde), lancer_lot(C2, Lignes2, _, _), assertion(length(Garde, 200000)),
    assertion(C1 == 1), assertion(C2 == 1),
    Lignes1 = [_, B1|_], Lignes2 = [_, B2|_],
    assertion(sub_string(B2, _, _, _, "erreur_interne")),
    assertion(B1 == B2).

% S2.3, propriété générale, graine fixée : termes tirés contenant des variables (partagées ou non)
test(termes_tires_graine_fixee, [setup(preparer_etat), cleanup(nettoyer)]) :-
    termes_tires(20261227).

test(termes_tires_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_GARDE', _)), setup(preparer_etat), cleanup(nettoyer)]) :-
    getenv('OEDIPAMAAS_GRAINE_GARDE', A), atom_number(A, Graine),
    format(user_error, "test_garde_document : graine ~w (OEDIPAMAAS_GRAINE_GARDE=~w la rejoue)~n", [Graine, Graine]),
    termes_tires(Graine).

:- end_tests(garde_document_amendement_2).

% --- les aides de l'amendement 2 -----------------------------------------------------------------------------------------

% la ligne de remplacement d'un item seul, contrôlée par l'attendu complet de S2 et S2.2
ligne_en_faute(Item, Action, L) :-
    preparer_etat, nettoyer, envelopper_une_ligne, Item = item(N, _), poser_faute(N, Action),
    noyau_des([Item], Prep), parcourir_les(noyau, Prep, [Item], [R]),
    ligne_d_erreur_conforme_a_la_spec(noyau, Item, R), R = r(L, _, _, _).

langues_du_texte(L, Langue) :-
    get_dict(versions, L, Vs),
    ( get_dict(langues, Vs, Lg), is_dict(Lg), get_dict(texte, Lg, T), get_dict(requete, Lg, Q) -> Vu = T-Q ; Vu = non_rempli ),
    assertion(Vu == Langue-Langue).

langues_et_declarations(L, Langue, Attendues) :-
    langues_du_texte(L, Langue),
    ( get_dict(declarations, L, D) -> true ; D = aucune ),
    paires(D, Vu), paires(Attendues, Attendu),                 % une ligne relue du JSON n'a pas la même étiquette de dictionnaire
    assertion(Vu == Attendu).
paires(D, Ps) :- ( is_dict(D) -> dict_pairs(D, _, Ps) ; Ps = D ).

% « le message le dit » : il parle de la déclaration (déclaration, declarations…)
mentionne_la_declaration(M) :- string_lower(M, B), sub_string(B, _, _, _, "claration"), !.

titre_en_panne(Doc, E, W) :-
    ( get_dict(id, Doc, "d1") -> flag(calculs_en_panne, N, N + 1), throw(E) ; call(W) ).

% les termes à variables libres : Nom, foncteur attendu dans le message, terme (variables neuves à chaque appel)
terme_a_variables(erreur_de_type, "type_error", error(type_error(integer, a), _)).
terme_a_variables(erreur_sans_formel, "error", error(_, context(injection/0, _))).
terme_a_variables(existence, "existence_error", error(existence_error(procedure, injection:absente/2), context(injection:appelant/1, _))).
terme_a_variables(ressource, "resource_error", error(resource_error(memory), _)).
terme_a_variables(terme_quelconque, "terme", terme(_, [_|_], "chaine", 'Atome')).
terme_a_variables(partage_xxy, "p", p(X, X, _)).
terme_a_variables(partage_xyy, "p", p(_, Y, Y)).
terme_a_variables(partage_xyz, "p", p(_, _, _)).
terme_a_variables(partage_xxx, "p", p(Z, Z, Z)).
% une variable à attribut est une variable libre
terme_a_variables(avec_contrainte, "gelee", gelee(X)) :- freeze(X, true).
terme_a_variables(avec_attribut, "attribuee", attribuee(X, X, _)) :- put_attr(X, injection_de_test, valeur).

% des piles occupées de N cellules de liste : les variables créées ensuite sont ailleurs
occuper_les_piles(0, []) :- !.
occuper_les_piles(N, L) :- numlist(1, N, L).

message_de_la_garde(Nom, Occupation, M) :-
    once(terme_a_variables(Nom, _, _)),
    message_de(Occupation, ( once(terme_a_variables(Nom, _, E)), throw(E) ), M).
message_de_l_exception(E, Occupation, M) :- message_de(Occupation, throw(E), M).

% message_de(+Occupation, +Lanceur, -Message) : le message de la ligne de ligne_gardee/5 quand Lanceur lève dans une_ligne/5 ; le terme
% est construit au moment de la levée, au-dessus des piles occupées
:- meta_predicate message_de(+, 0, -).
message_de(Occupation, Lanceur, M) :-
    nettoyer,
    occuper_les_piles(Occupation, Garde),
    item_sain(titre, 1, "d1", I), ctx(noyau, Ctx), versions_de_reference(Vs), noyau_des([I], Prep),
    wrap_predicate(oedipamaas:une_ligne(_, _, _, _, _), injection_garde, _, user:Lanceur),
    avec_capture(oedipamaas:ligne_gardee(Prep, Ctx, Vs, I, L-_)),
    assertion(length(Garde, Occupation)),
    assertion(L.erreur.code == "erreur_interne"),
    M = L.erreur.message.

% une variable nommée par son adresse s'écrit « _ » suivi de chiffres, ou « _G », « _L » et des chiffres
sans_adresse_de_variable(M) :-
    string_codes(M, Cs), \+ adresse(Cs).
adresse(Cs) :- append(_, [0'_|R], Cs), ( R = [C|_] ; R = [0'G, C|_] ; R = [0'L, C|_] ), code_type(C, digit), !.

% --- le générateur de termes à variables ---------------------------------------------------------------------------------

termes_tires(Graine) :-
    set_random(seed(Graine)),
    forall(between(1, 40, K), un_terme_tire(Graine, K)).

% le terme est tiré une fois, gardé comme clause (chaque levée en prend une copie aux variables neuves)
un_terme_tire(Graine, K) :-
    terme_tire(3, [_, _, _], T0),
    term_variables(T0, V0), ( V0 == [] -> T = v(_, T0) ; T = T0 ),
    retractall(terme_courant(_)), assertz(terme_courant(T)),
    message_de(0, ( terme_courant(E1), throw(E1) ), M1),
    message_de(150000, ( terme_courant(E2), throw(E2) ), M2),
    (   M1 == M2, sans_adresse_de_variable(M1) -> true
    ;   format(user_error, "terme en échec : graine ~w, cas ~w : ~q~n  ~s~n  ~s~n", [Graine, K, T, M1, M2]), fail
    ).

terme_tire(P, Vars, T) :-
    (   P =:= 0 -> feuille(Vars, T)
    ;   random_between(1, 6, K),
        (   K =< 2 -> feuille(Vars, T)
        ;   P1 is P - 1,
            (   K =:= 3 -> terme_tire(P1, Vars, A), terme_tire(P1, Vars, B), T = [A|B]
            ;   K =:= 4 -> terme_tire(P1, Vars, A), T = error(A, _)
            ;   random_member(F, [f, type_error, context, 'Foncteur']), random_between(1, 3, N),
                length(As, N), maplist(terme_tire(P1, Vars), As), T =.. [F|As]
            )
        )
    ).
feuille(Vars, T) :-
    random_between(1, 6, K),
    ( K =< 2 -> random_member(T, Vars) ; K =:= 3 -> T = _ ; random_member(T, [a, 17, "texte é", [], 'Atome blanc']) ).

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
    maplist(document_tire, Ns, Items, Actions).

% une erreur d'entrée, ou un document d'une forme tirée (titre, genre titre, description sans titre, deux langues)
document_tire(I, Item, Action) :-
    format(string(Id), "doc-~d", [I]),
    findall(F, forme(F, _, _), Formes),
    random_member(G, [entree|Formes]),
    ( G == entree -> item_sain(entree, I, Id, Item) ; forme(G, Champs, _), item_document(Champs, I, Id, Item) ),
    action_tiree(Action).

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
    ligne_d_erreur_conforme_a_la_spec(noyau, It, R),
    R = r(L, _, _, _), message_attendu_d_une_exception(E, P), commence_par(L.erreur.message, P).
verifier_document(It, echouer, _, R) :-
    ligne_d_erreur_conforme_a_la_spec(noyau, It, R),
    R = r(L, _, _, _), L.erreur.message == "la ligne du document n'a pas pu être établie (échec sans exception)".
