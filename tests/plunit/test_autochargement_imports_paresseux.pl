/*  Les imports paresseux des bibliothèques et la garde de toute interrogation du parcours (spécification « aucun autochargement sous
    délai, garde par document » du 27/12, amendement 1 : S1.7 et S1.8). Sans base ni K.

    SPEC, S1.7 : après le parcours du dépôt, chaque import `:- autoload` déclaré par un module chargé (bibliothèques comprises) et non
    encore fait est résolu comme son premier appel, jusqu'au point fixe (un tour peut charger des modules qui déclarent d'autres
    imports) ; borne de 20 tours, et au-delà un avertissement qui nomme ce qui reste (jamais silencieux). Fait par
    resoudre_autochargements/0 et /1.
    SPEC, S1.8 : toute interrogation du parcours qui peut autocharger (predicate_property(_, defined) ET
    predicate_property(_, meta_predicate(_))) est sous la même garde d'exception (S1.5) : une bibliothèque qui ne se charge pas ne doit
    jamais faire échouer la résolution.

    SPEC, S1.9 (amendement 2) : « Une forme de déclaration d'autochargement que le point fixe ne reconnaît pas donne un
    avertissement qui la nomme (une fois par forme), jamais un silence. » Les formes reconnues sont celles de `:- autoload/2` (liste
    d'imports) et de `:- autoload/1`. La forme inconnue est simulée en écrivant soi-même le fait `M:'$autoload'/3` (le même interne
    que ci-dessous) avec un troisième argument d'une autre forme, comme le ferait une autre version de SWI-Prolog. « Une fois par
    forme » est vérifié à l'intérieur d'une résolution (plusieurs tours, plusieurs déclarations) ; chaque test prend des noms de forme
    neufs, et rien n'est exigé d'une résolution à l'autre.

    Ce fichier est à part de test_autochargement_resolution.pl parce qu'il demande un processus où les bibliothèques n'ont pas été
    « préchauffées » : rien ici n'appelle une bibliothèque avant le test d'exécution sous délai, qui est le premier.

    Les bibliothèques fabriquées sont écrites dans un dossier HORS de la racine donnée à la résolution : leurs clauses ne sont pas
    parcourues, seuls leurs imports paresseux sont en cause.

    OBSERVATION DES IMPORTS EN ATTENTE, avec deux interfaces INTERNES de SWI-Prolog, faute d'interface publique qui n'autocharge pas :
      - `M:'$autoload'(Fichier, Contexte, Imports)` (boot/autoload.pl), où `:- autoload` range sa déclaration ;
      - `'$get_predicate_attribute'(M:But, defined, 1)` : le prédicat est défini ou importé dans M. current_predicate/1 NE CONVIENT PAS
        ici : il réussit dès la déclaration, avant tout import (constaté sur SWI-Prolog 11.0.3 ; le test
        `un_import_declare_est_bien_vu_en_attente` le contrôle), et predicate_property/2 ferait l'import en l'observant.
    Cela ne dépend pas de l'implémentation testée.

    GÉNÉRATEURS : graine fixée 20261227 ; graine variable : OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=<entier> (les tests à graine variable ne
    tournent que si elle est posée ; la graine est écrite sur la sortie d'erreur). Nombre de cas : OEDIPAMAAS_CAS_IMPORTS (25 par
    défaut).  */
:- use_module('../../oedipamaas/socle/autochargement').
:- use_module(library(plunit)).
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(time)).
:- use_module(library(filesex)).
:- encoding(utf8).

% plunit compte les avertissements avec aggregate_all/3, qu'il autocharge au premier besoin : chargé d'avance
:- @(use_module(library(aggregate)), plunit).

:- dynamic capture/0, avertissement/1, auto_vu/1, forme_posee/1.

:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.
user:message_hook(Terme, Genre, Lignes) :-
    memberchk(Genre, [warning, error]), user:capture,
    format(string(S), "~q ~q", [Terme, Lignes]), assertz(user:avertissement(S)).

:- meta_predicate avec_capture(0).
avec_capture(But) :- retractall(avertissement(_)), setup_call_cleanup(assertz(capture), But, retractall(capture)).
averti_de(Nom) :- avertissement(S), sub_string(S, _, _, _, Nom), !.

% --- observation des imports paresseux ------------------------------------------------------------------------------------

% une déclaration `:- autoload` d'un module chargé (lecture du prédicat interne de SWI-Prolog, voir l'en-tête)
declaration(M, Fichier, Contexte, Imports) :-
    current_module(M),
    current_predicate(M:'$autoload'/3),
    M:'$autoload'(Fichier, Contexte, Imports).

% défini ou importé dans M même (une déclaration d'import paresseux non faite ne l'est pas)
defini_dans(M:N/A) :- functor(But, N, A), '$get_predicate_attribute'(M:But, defined, 1), !.

% défini depuis M sans autochargement : dans M ou dans ses modules d'import par défaut (le premier appel n'y chargerait rien)
visible_au_premier_appel(M, PI) :- defini_dans(M:PI), !.
visible_au_premier_appel(M, PI) :- import_module(M, Sup), visible_au_premier_appel(Sup, PI).

% en_attente(Module:Nom/Arité) : un import déclaré et non fait
en_attente(M:PI) :-
    declaration(M, _, _, import(PIs)), member(PI, PIs),
    \+ visible_au_premier_appel(M, PI).
% `:- autoload/1` : tous les exports du fichier déclaré ; un fichier non chargé est en attente en entier
en_attente(M:PI) :-
    declaration(M, Fichier, Contexte, all),
    (   fichier_charge(Fichier, Contexte, Lib)
    ->  module_property(Lib, exports(Es)), member(E, Es), indicateur(E, PI), \+ visible_au_premier_appel(M, PI)
    ;   PI = Fichier/all
    ).

indicateur(N/A, N/A) :- !.
indicateur(N//A0, N/A) :- !, A is A0 + 2.

fichier_charge(Fichier, Contexte, Lib) :-
    ( Contexte = Source:_ -> Options = [relative_to(Source)] ; Options = [] ),
    absolute_file_name(Fichier, Chemin, [file_type(prolog), access(read), file_errors(fail), solutions(first) | Options]),
    module_property(Lib, file(Chemin)), !.

imports_en_attente(L) :- findall(P, en_attente(P), L0), sort(L0, L).

% --- les bibliothèques fabriquées ------------------------------------------------------------------------------------------

neuf(Prefixe, Nom) :- flag(numero_des_modules, N, N + 1), format(atom(Nom), "~w_~w", [Prefixe, N]).

dossiers(Racine, Libs) :-
    tmp_file(imports, Base), make_directory(Base),
    directory_file_path(Base, racine, Racine), make_directory(Racine),
    directory_file_path(Base, bibliotheques, Libs), make_directory(Libs).

% ecrire(+Dossier, +Nom, +Exports, +Corps) : le fichier Dossier/Nom.pl du module Nom
ecrire(Dir, Nom, Exports, Corps) :-
    atom_concat(Nom, '.pl', F0), directory_file_path(Dir, F0, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       format(S, ":- module(~q, ~q).~n~s", [Nom, Exports, Corps]), close(S)).

charger(Dir, Nom) :- atom_concat(Nom, '.pl', F0), directory_file_path(Dir, F0, F), load_files(F, [imports([])]).

% un module de la racine, de base `system`, qui n'importe que ce qu'on lui dit
module_de_racine(Racine, Nom, Corps) :-
    format(string(C), ":- set_module(base(system)).~n~s", [Corps]),
    ecrire(Racine, Nom, [], C), charger(Racine, Nom).

% chaine(+Libs, +Longueur, -Noms) : Longueur+1 bibliothèques ; la K-ième déclare l'import paresseux du prédicat de la suivante.
% Aucune n'est chargée ; chacune compte ses appels (la résolution n'en fait aucun)
chaine(Libs, Long, Noms) :-
    Total is Long + 1, length(Noms, Total), maplist(neuf(maillon), Noms),
    ecrire_maillons(Libs, Noms).

ecrire_maillons(Libs, [Nom]) :- !,
    pred(Nom, P),
    format(string(C), "~q(x) :- flag(appels_des_libs, N, N + 1).~n", [P]),
    ecrire(Libs, Nom, [P/1], C).
ecrire_maillons(Libs, [Nom, Suivant|Ns]) :-
    pred(Nom, P), pred(Suivant, Q),
    format(string(C), ":- autoload(~q, [~q/1]).~n~q(X) :- flag(appels_des_libs, N, N + 1), ~q(X).~n", [Suivant, Q, P, Q]),
    ecrire(Libs, Nom, [P/1], C),
    ecrire_maillons(Libs, [Suivant|Ns]).

pred(Module, P) :- atom_concat(p_, Module, P).

% la tête de chaîne est importée et appelée (dans une clause) par un module de la racine
racine_sur(Racine, Libs, Tete, Mod) :-
    neuf(racine, Mod), pred(Tete, P),
    directory_file_path(Libs, Tete, Chemin),
    format(string(C), ":- use_module(~q, [~q/1]).~ncas(X) :- ~q(X).~n", [Chemin, P, P]),
    module_de_racine(Racine, Mod, C).

importe(Module, Suivant) :- pred(Suivant, P), defini_dans(Module:P/1).

% --- la fixture d'exécution : des prédicats de bibliothèque qui autochargent EN INTERNE ----------------------------------

% les lambdas sont rangées dans des faits, donc interprétées quoi qu'il arrive
corps_de_la_fixture_d_execution(
"lambda([X, Y]>>(Y = X)).
lambda_libre({K}/([X, Y]>>(Y = K-X))).
lambda_barre({}/([X, Y]>>(Y = X))).
e_lambda(R) :- lambda(L), call(L, 1, R).
e_lambda_libre(R) :- lambda_libre(L), call(L, 1, R).
e_lambda_barre(R) :- lambda_barre(L), call(L, 1, R).
e_base64(R) :- base64(abc, R).
e_dedent(R) :- dedent_lines(\"  a\\n  b\", R, []).
e_indent(R) :- indent_lines(\"> \", \"a\\nb\", R).
e_csv(R) :- phrase(csv(R), `a,b\\n`).
e_aggregat(R) :- aggregate_all(count-bag(X), member(X, [a, b]), R).
e_aggregat_chapeau(R) :- aggregate(count, X^member(X, [a, b]), R).
e_aggregat_max(R) :- aggregate_all(max(X), member(X, [1, 2]), R).
").

buts_de_la_fixture_d_execution([e_lambda(_), e_lambda_libre(_), e_lambda_barre(_), e_base64(_), e_dedent(_), e_indent(_), e_csv(_),
                                e_aggregat(_), e_aggregat_chapeau(_), e_aggregat_max(_)]).

poser_le_temoin :-
    retractall(auto_vu(_)),
    wrap_predicate('$autoload':verbose_autoload(PI, _), temoin_imports, W, ( user:noter_auto(PI), W )).
noter_auto(PI) :- assertz(auto_vu(PI)).
oter_le_temoin :- ignore(catch(unwrap_predicate('$autoload':verbose_autoload/2, temoin_imports), _, true)).

:- meta_predicate sous_delai(0).
sous_delai(But) :-
    setup_call_cleanup(nb_setval(delai_actif, true), call_with_time_limit(20, But), nb_setval(delai_actif, false)).

% --- l'injection de panne ----------------------------------------------------------------------------------------------------

% poser_la_panne(+Module:Nom/Arité, +Fois) : les Fois premiers autochargements de ce prédicat lèvent une exception (Fois = toujours)
poser_la_panne(Cible, Fois) :-
    flag(pannes_levees, _, 0),
    wrap_predicate('$autoload':verbose_autoload(PI, _), panne_imports, W,
                   ( user:doit_lever(PI, Cible, Fois) -> throw(error(panne_injectee, context(injection/0, _))) ; W )).
doit_lever(PI, Cible, Fois) :-
    PI =@= Cible, flag(pannes_levees, N, N), ( Fois == toujours -> true ; N < Fois ), flag(pannes_levees, M, M + 1).
oter_la_panne :- ignore(catch(unwrap_predicate('$autoload':verbose_autoload/2, panne_imports), _, true)).
pannes(N) :- flag(pannes_levees, N, N).

% --- les tests -----------------------------------------------------------------------------------------------------------------

:- begin_tests(imports_paresseux, [timeout(120)]).

% S1.7 et D1, positif : après la résolution, exécuter sous délai les buts de la racine ne fait AUCUN autochargement réel, ni dans la
% racine ni à l'intérieur des bibliothèques (témoin verbose_autoload). Ce test doit rester le premier du fichier.
test(executer_sous_delai_n_autocharge_rien_meme_dans_les_bibliotheques, [cleanup(user:oter_le_temoin)]) :-
    dossiers(Racine, _),
    corps_de_la_fixture_d_execution(C), neuf(execution, Mod), module_de_racine(Racine, Mod, C),
    resoudre_autochargements(Racine),
    imports_en_attente(Attente),
    buts_de_la_fixture_d_execution(Buts),
    autochargements_sous_delai(N0),
    poser_le_temoin,
    findall(B-E, ( member(B0, Buts), copy_term(B0, B),
                   catch(( sous_delai(@(Mod:B, Mod)) -> fail ; E = echec ), Ex, E = Ex) ), Problemes),
    oter_le_temoin,
    autochargements_sous_delai(N1),
    findall(P, auto_vu(P), Vus),
    assertion(Problemes == []),
    assertion(Vus == []),
    assertion(N1 =:= N0),
    % la propriété générale, observée dès le retour de la résolution
    assertion(Attente == []).

% contrôle de sensibilité du témoin : il voit un autochargement quand il y en a un
test(le_temoin_voit_un_autochargement, [cleanup(user:oter_le_temoin)]) :-
    set_module(sensibilite_temoin:base(system)),
    poser_le_temoin,
    sous_delai(@(sensibilite_temoin:list_to_assoc([], _), sensibilite_temoin)),
    oter_le_temoin,
    assertion(auto_vu(sensibilite_temoin:list_to_assoc/2)).

% contrôle de l'observation : une déclaration `:- autoload` non faite est vue en attente (current_predicate/1, lui, la dit présente),
% et l'import fait la retire
test(un_import_declare_est_bien_vu_en_attente) :-
    dossiers(_, Libs),
    chaine(Libs, 1, [A, B]), charger(Libs, A), pred(B, PB),
    assertion(\+ current_module(B)),
    assertion(en_attente(A:PB/1)), assertion(\+ importe(A, B)),
    functor(But, PB, 1), @(ignore(predicate_property(A:But, defined)), A),
    assertion(\+ en_attente(A:PB/1)), assertion(importe(A, B)).

% S1.7, « Fait par resoudre_autochargements/0 et /1 » : /0 aussi (seul appel de /0 de ce fichier, donc le premier du processus)
test(la_resolution_sans_argument_fait_aussi_les_imports_paresseux) :-
    dossiers(_, Libs),
    chaine(Libs, 3, [A, B, C, D]), charger(Libs, A),
    assertion(\+ importe(A, B)),
    resoudre_autochargements,
    assertion(importe(A, B)), assertion(importe(B, C)), assertion(importe(C, D)).

% S1.7, point fixe : chaque maillon résolu charge un module qui déclare à son tour un import ; aucun but n'est appelé
test(point_fixe_d_une_chaine_de_bibliotheques) :-
    dossiers(Racine, Libs),
    chaine(Libs, 4, Noms), Noms = [Tete|_], racine_sur(Racine, Libs, Tete, _),
    Noms = [A, B, C, D, E],
    % contrôle : avant, le premier import est en attente et les suivants ne sont pas même chargés
    pred(B, PB), assertion(en_attente(A:PB/1)),
    assertion(\+ current_module(C)), assertion(\+ current_module(E)),
    flag(appels_des_libs, _, 0),
    resoudre_autochargements(Racine),
    assertion(importe(A, B)), assertion(importe(B, C)), assertion(importe(C, D)), assertion(importe(D, E)),
    imports_en_attente(Attente), assertion(Attente == []),
    flag(appels_des_libs, Appels, Appels), assertion(Appels == 0).

% S1.7, négatif : une bibliothèque qu'aucun module chargé n'a chargée ni déclarée n'est pas chargée, ni ses imports résolus
test(une_bibliotheque_jamais_chargee_le_reste) :-
    dossiers(Racine, Libs),
    chaine(Libs, 2, [A, B, C]),
    neuf(seule, Mod), module_de_racine(Racine, Mod, "cas.\n"),
    resoudre_autochargements(Racine),
    assertion(\+ current_module(A)), assertion(\+ current_module(B)), assertion(\+ current_module(C)).

% S1.7, cas limite : vingt imports à la file (la borne est de 20 tours) : tous résolus, sans avertissement
test(vingt_maillons_tous_resolus_sans_avertissement) :-
    dossiers(Racine, Libs),
    chaine(Libs, 20, Noms), Noms = [Tete, Deuxieme|_], racine_sur(Racine, Libs, Tete, _),
    assertion(\+ importe(Tete, Deuxieme)),
    avec_capture(resoudre_autochargements(Racine)),
    imports_en_attente(Attente), assertion(Attente == []),
    findall(S, avertissement(S), As), assertion(As == []),
    last(Noms, Dernier), assertion(current_module(Dernier)).

% S1.7, cas limite : au-delà de la borne (30 imports à la file) : la résolution termine, réussit, et tout ce qui reste en attente est
% NOMMÉ par un avertissement (jamais silencieux). Une résolution qui enchaîne plusieurs maillons dans un même tour peut ne rien laisser.
test(au_dela_de_la_borne_ce_qui_reste_est_nomme) :-
    dossiers(Racine, Libs),
    chaine(Libs, 30, Noms), Noms = [Tete|_], racine_sur(Racine, Libs, Tete, _),
    avec_capture(resoudre_autochargements(Racine)),
    imports_en_attente(Attente), length(Attente, K),
    format(user_error, "au-delà de la borne : ~w import(s) laissé(s) en attente : ~q~n", [K, Attente]),
    forall(member(_:N/_, Attente), ( atom_string(N, S), assertion(averti_de(S)) )),
    % les vingt premiers tours ont bien été faits
    forall(( nextto(M, Suivant, Noms), nth1(I, Noms, M), I =< 20 ), assertion(importe(M, Suivant))).

% S1.7, cas limite : un import déclaré qu'on ne peut pas faire (le fichier visé n'exporte pas le prédicat, ou n'existe pas) : la
% résolution termine et réussit, le nomme dans un avertissement, et fait les autres
test(un_import_impossible_est_nomme_et_les_autres_sont_faits, [forall(member(Cause, [non_exporte, fichier_absent]))]) :-
    dossiers(Racine, Libs),
    neuf(cible, Cible), neuf(porteur, Porteur), neuf(absente, Absente),
    ecrire(Libs, Cible, [present_dans_la_cible/1], "present_dans_la_cible(x).\n"),
    neuf(pred_impossible, Impossible),
    ( Cause == non_exporte -> Vise = Cible ; Vise = Absente ),
    format(string(C), ":- autoload(~q, [~q/1]).~n:- autoload(~q, [present_dans_la_cible/1]).~nq(X) :- ~q(X), present_dans_la_cible(X).~n",
           [Vise, Impossible, Cible, Impossible]),
    ecrire(Libs, Porteur, [], C), charger(Libs, Porteur),
    assertion(\+ defini_dans(Porteur:present_dans_la_cible/1)),
    avec_capture(resoudre_autochargements(Racine)),
    atom_string(Impossible, S),
    assertion(averti_de(S)),
    assertion(defini_dans(Porteur:present_dans_la_cible/1)),
    % on retire le module au porteur de l'import impossible : il resterait en attente pour les tests suivants
    abolish(Porteur:'$autoload'/3).

% S1.7, cas limite : `:- autoload/1` (tous les exports du fichier) est aussi un import déclaré
test(autoload_sans_liste_tous_les_exports) :-
    dossiers(Racine, Libs),
    neuf(entiere, Lib), neuf(porteur, Porteur),
    ecrire(Libs, Lib, [un_de_tous/1, deux_de_tous/1], "un_de_tous(x).\ndeux_de_tous(y).\n"),
    format(string(C), ":- autoload(~q).~nq(X) :- un_de_tous(X), deux_de_tous(X).~n", [Lib]),
    ecrire(Libs, Porteur, [], C), charger(Libs, Porteur),
    assertion(\+ defini_dans(Porteur:un_de_tous/1)),
    resoudre_autochargements(Racine),
    assertion(defini_dans(Porteur:un_de_tous/1)),
    assertion(defini_dans(Porteur:deux_de_tous/1)).

% S1.7, propriété générale, graine fixée : des graphes de bibliothèques tirés (imports paresseux entre elles, en avant seulement)
test(graphes_tires_graine_fixee) :-
    graphes_tires(20261227).

test(graphes_tires_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _))]) :-
    graine_variable(G), graphes_tires(G).

:- end_tests(imports_paresseux).

:- begin_tests(garde_de_toute_interrogation, [timeout(60)]).

% S1.8, positif : l'autochargement d'un méta-prédicat non importé lève à CHAQUE essai (donc aussi à l'interrogation meta_predicate) :
% la résolution réussit, avertit en le nommant, et continue
test(un_meta_predicat_qui_ne_se_charge_pas_ne_fait_pas_echouer, [cleanup(user:oter_la_panne)]) :-
    dossiers(Racine, _), neuf(panne_meta, Mod),
    module_de_racine(Racine, Mod, "cas(L, R) :- maplist(succ, L, R).\nautre(T) :- rb_new(T).\n"),
    poser_la_panne(Mod:maplist/3, toujours),
    avec_capture(( catch(( resoudre_autochargements(Racine) -> Issue = reussite ; Issue = echec ), E, Issue = exception(E)) )),
    oter_la_panne,
    pannes(N), assertion(N >= 1),
    assertion(Issue == reussite),
    assertion(averti_de("maplist")),
    assertion(defini_dans(Mod:rb_new/1)).

% S1.8, négatif : sans panne, aucun avertissement, et la fermeture du méta-prédicat est bien parcourue
test(sans_panne_le_meta_predicat_est_resolu_sans_avertissement) :-
    dossiers(Racine, _), neuf(sans_panne_meta, Mod),
    module_de_racine(Racine, Mod, "cas(L) :- maplist(empty_nb_set, L).\n"),
    avec_capture(resoudre_autochargements(Racine)),
    findall(S, avertissement(S), As), assertion(As == []),
    assertion(defini_dans(Mod:maplist/2)), assertion(defini_dans(Mod:empty_nb_set/1)).

% S1.8, cas limite : la panne ne dure qu'un essai (la première interrogation lève, la suivante charge) : signalée, sans échec
test(une_panne_passagere_est_signalee, [cleanup(user:oter_la_panne)]) :-
    dossiers(Racine, _), neuf(panne_passagere, Mod),
    module_de_racine(Racine, Mod, "cas(L, R) :- maplist(succ, L, R).\nautre(T) :- rb_new(T).\n"),
    poser_la_panne(Mod:maplist/3, 1),
    avec_capture(resoudre_autochargements(Racine)),
    oter_la_panne,
    pannes(N), assertion(N == 1),
    assertion(averti_de("maplist")),
    assertion(defini_dans(Mod:rb_new/1)).

% S1.7 et S1.8 : l'exception est levée pendant la résolution d'un import paresseux de bibliothèque : signalée, les autres sont faits
test(une_panne_pendant_un_import_paresseux_est_signalee, [cleanup(user:oter_la_panne)]) :-
    dossiers(Racine, Libs),
    chaine(Libs, 1, [A, B]), chaine(Libs, 1, [C, D]), charger(Libs, A), charger(Libs, C),
    pred(B, PB),
    poser_la_panne(A:PB/1, toujours),
    avec_capture(( catch(( resoudre_autochargements(Racine) -> Issue = reussite ; Issue = echec ), E, Issue = exception(E)) )),
    oter_la_panne,
    pannes(N), assertion(N >= 1),
    assertion(Issue == reussite),
    atom_string(PB, S), assertion(averti_de(S)),
    assertion(importe(C, D)),
    abolish(A:'$autoload'/3).

% S1.8, propriété générale, graine fixée : méta-prédicat, position dans le corps et durée de la panne tirés
test(pannes_tirees_graine_fixee, [cleanup(user:oter_la_panne)]) :-
    pannes_tirees(20261227).

test(pannes_tirees_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _)), cleanup(user:oter_la_panne)]) :-
    graine_variable(G), pannes_tirees(G).

:- end_tests(garde_de_toute_interrogation).

:- begin_tests(forme_de_declaration_inconnue, [timeout(120), cleanup(user:oter_les_formes)]).

% S1.9, positif : la forme inconnue est nommée par un avertissement, et la résolution réussit
test(une_forme_inconnue_est_nommee, [forall(member(Genre, [compose, atome])), cleanup(user:oter_les_formes)]) :-
    dossiers(Racine, _),
    forme_neuve(Genre, Nom, Forme), declarer_forme(Forme),
    avec_capture(( resoudre_autochargements(Racine) -> Issue = reussite ; Issue = echec )),
    assertion(Issue == reussite),
    nombre_d_avertissements(Nom, N), assertion(N =:= 1).

% S1.9, négatif : les deux formes reconnues (liste d'imports ; tous les exports) ne donnent aucun avertissement
test(les_formes_reconnues_ne_sont_pas_signalees, [cleanup(user:oter_les_formes)]) :-
    dossiers(Racine, Libs),
    neuf(connue, Lib), neuf(porteur, Porteur), neuf(porteur_de_tout, Tout),
    pred(Lib, P),
    format(string(C), "~q(x).~n", [P]), ecrire(Libs, Lib, [P/1], C),
    format(string(C1), ":- autoload(~q, [~q/1]).~n", [Lib, P]), ecrire(Libs, Porteur, [], C1), charger(Libs, Porteur),
    format(string(C2), ":- autoload(~q).~n", [Lib]), ecrire(Libs, Tout, [], C2), charger(Libs, Tout),
    avec_capture(resoudre_autochargements(Racine)),
    findall(S, avertissement(S), As), assertion(As == []),
    assertion(defini_dans(Porteur:P/1)), assertion(defini_dans(Tout:P/1)).

% S1.9, cas limite : « une fois par forme » : la même forme déclarée trois fois (deux modules), sur une résolution de plusieurs tours
% (chaîne de bibliothèques) : un seul avertissement ; les imports reconnus sont tous faits
test(un_seul_avertissement_par_forme_sur_plusieurs_tours, [cleanup(user:oter_les_formes)]) :-
    dossiers(Racine, Libs),
    chaine(Libs, 4, Noms), Noms = [Tete, B|_], racine_sur(Racine, Libs, Tete, _),
    forme_neuve(compose, Nom, F1), F1 =.. [Nom|_], F2 =.. [Nom, [autre/2], []], F3 =.. [Nom, [encore/3], []],
    neuf(inconnu, M1), neuf(inconnu, M2),
    declarer_forme(M1, F1), declarer_forme(M1, F2), declarer_forme(M2, F3),
    avec_capture(resoudre_autochargements(Racine)),
    nombre_d_avertissements(Nom, N), assertion(N =:= 1),
    assertion(importe(Tete, B)), imports_en_attente(Attente), assertion(Attente == []).

% S1.9 : deux formes inconnues différentes sont toutes deux nommées ; une déclaration reconnue du même module est faite quand même
test(deux_formes_inconnues_sont_nommees_et_le_reste_est_fait, [cleanup(user:oter_les_formes)]) :-
    dossiers(Racine, Libs),
    neuf(voisine, Lib), neuf(mixte, M), pred(Lib, P),
    format(string(C), "~q(x).~n", [P]), ecrire(Libs, Lib, [P/1], C),
    atom_concat(Lib, '.pl', F0), directory_file_path(Libs, F0, Chemin),
    forme_neuve(compose, Nom1, F1), forme_neuve(atome, Nom2, F2),
    declarer_forme(M, F1), declarer_forme(M, F2),
    declarer_fait(M, Chemin, import([P/1])),
    avec_capture(resoudre_autochargements(Racine)),
    assertion(averti_de_la_forme(Nom1)), assertion(averti_de_la_forme(Nom2)),
    assertion(defini_dans(M:P/1)).

% S1.9, cas limite : une forme qui RESSEMBLE à une forme reconnue (même nom, autre arité) n'est pas prise pour elle
test(un_import_d_une_autre_arite_est_signale, [cleanup(user:oter_les_formes)]) :-
    dossiers(Racine, _),
    declarer_forme(import([list_to_heap/2], [])),
    avec_capture(resoudre_autochargements(Racine)),
    assertion(averti_de_la_forme(import)).

% S1.9, propriété générale, graine fixée : formes, modules et répétitions tirés
test(formes_tirees_graine_fixee, [cleanup(user:oter_les_formes)]) :-
    formes_tirees(20261227).

test(formes_tirees_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _)), cleanup(user:oter_les_formes)]) :-
    graine_variable(G), formes_tirees(G).

:- end_tests(forme_de_declaration_inconnue).

% --- les formes inconnues --------------------------------------------------------------------------------------------------

% forme_neuve(+Genre, -Nom, -Forme) : une forme de nom jamais employé (le nom se termine par « _fin » : aucun n'est le préfixe d'un autre)
forme_neuve(Genre, Nom, Forme) :-
    flag(numero_des_formes, N, N + 1), format(atom(Nom), "forme~w_inconnue_fin", [N]),
    ( Genre == atome -> Forme = Nom ; Forme =.. [Nom, [list_to_heap/2], []] ).

declarer_forme(Forme) :- neuf(inconnu, M), declarer_forme(M, Forme).
declarer_forme(M, Forme) :- declarer_fait(M, library(heaps), Forme).
declarer_fait(M, Fichier, Forme) :- assertz(M:'$autoload'(Fichier, '-', Forme)), assertz(forme_posee(M)).
% retirées après chaque test : elles seraient signalées par les résolutions suivantes
oter_les_formes :- forall(retract(forme_posee(M)), ignore(catch(abolish(M:'$autoload'/3), _, true))).

% le nombre d'avertissements qui nomment la forme
nombre_d_avertissements(Nom, N) :-
    atom_string(Nom, S), aggregate_all(count, ( avertissement(A), once(sub_string(A, _, _, _, S)) ), N).
averti_de_la_forme(Nom) :- nombre_d_avertissements(Nom, N), N >= 1.

formes_tirees(Graine) :-
    set_random(seed(Graine)), nombre_de_cas(Cas),
    forall(between(1, Cas, K), un_jeu_de_formes(Graine, K)).

% 1 à 4 formes inconnues, chacune déclarée 1 à 3 fois dans des modules tirés, au milieu d'une chaîne de bibliothèques tirée :
% chaque forme est nommée par un et un seul avertissement, et la chaîne est résolue
un_jeu_de_formes(Graine, K) :-
    dossiers(Racine, Libs),
    random_between(1, 4, Longueur), chaine(Libs, Longueur, Noms), Noms = [Tete|_], racine_sur(Racine, Libs, Tete, _),
    neuf(inconnu, M1), neuf(inconnu, M2),
    random_between(1, 4, NF),
    findall(Nom-Genre, ( between(1, NF, _), random_member(Genre, [compose, atome]), forme_neuve(Genre, Nom, _) ), Formes),
    forall(member(Nom-Genre, Formes),
           ( random_between(1, 3, R),
             forall(between(1, R, I),
                    ( random_member(M, [M1, M2]), ( Genre == atome -> F = Nom ; F =.. [Nom, [p/I], []] ), declarer_forme(M, F) )) )),
    avec_capture(( resoudre_autochargements(Racine) -> Issue = reussite ; Issue = echec )),
    oter_les_formes,
    findall(Nom-N, ( member(Nom-_, Formes), nombre_d_avertissements(Nom, N) ), Comptes),
    imports_en_attente(Attente),
    (   Issue == reussite, forall(member(_-N, Comptes), N =:= 1), Attente == []
    ->  true
    ;   format(user_error, "formes en échec : graine ~w, cas ~w, formes ~q, comptes ~q, attente ~q, issue ~w~n",
               [Graine, K, Formes, Comptes, Attente, Issue]),
        fail
    ).

% --- les générateurs -------------------------------------------------------------------------------------------------------

graine_variable(G) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', A), atom_number(A, G),
    format(user_error, "test_autochargement_imports_paresseux : graine ~w (OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=~w la rejoue)~n", [G, G]).

nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_IMPORTS', A) -> atom_number(A, N) ; N = 25 ).

graphes_tires(Graine) :-
    set_random(seed(Graine)), nombre_de_cas(Cas),
    forall(between(1, Cas, K), un_graphe(Graine, K)).

% 3 à 7 bibliothèques ; chacune déclare des imports paresseux tirés parmi les SUIVANTES ; la première est chargée par la racine.
% Attendu : les bibliothèques atteignables par les déclarations sont chargées et leurs imports faits ; les autres ne sont pas chargées.
un_graphe(Graine, K) :-
    dossiers(Racine, Libs),
    random_between(3, 7, Taille), length(Noms, Taille), maplist(neuf(noeud), Noms),
    aretes_tirees(Noms, Aretes),
    forall(member(N, Noms), ecrire_noeud(Libs, N, Aretes)),
    Noms = [Tete|_], racine_sur(Racine, Libs, Tete, _),
    flag(appels_des_libs, _, 0),
    avec_capture(resoudre_autochargements(Racine)),
    atteignables([Tete], Aretes, [], Atteints),
    findall(A-B, ( member(A-B, Aretes), memberchk(A, Atteints), \+ importe(A, B) ), Manques),
    findall(N, ( member(N, Noms), \+ memberchk(N, Atteints), current_module(N) ), Charges),
    findall(S, avertissement(S), As),
    flag(appels_des_libs, Appels, Appels),
    imports_en_attente(Attente),
    (   Manques == [], Charges == [], As == [], Appels == 0, Attente == []
    ->  true
    ;   format(user_error, "graphe en échec : graine ~w, cas ~w, arêtes ~q, manques ~q, chargés à tort ~q, avertissements ~q, appels ~w, attente ~q~n",
               [Graine, K, Aretes, Manques, Charges, As, Appels, Attente]),
        fail
    ).

aretes_tirees(Noms, Aretes) :-
    findall(A-B, ( append(_, [A|Suite], Noms), member(B, Suite), maybe(0.4) ), Aretes).

ecrire_noeud(Libs, N, Aretes) :-
    pred(N, P),
    findall(B, member(N-B, Aretes), Bs),
    maplist([B, D]>>( pred(B, Q), format(string(D), ":- autoload(~q, [~q/1]).~n", [B, Q]) ), Bs, Decls),
    maplist([B, G]>>( pred(B, Q), format(string(G), ", ~q(X)", [Q]) ), Bs, Appels),
    atomics_to_string(Decls, DeclsT), atomics_to_string(Appels, AppelsT),
    format(string(C), "~s~q(X) :- flag(appels_des_libs, K, K + 1), ( var(X) -> true ; true )~s.~n", [DeclsT, P, AppelsT]),
    ecrire(Libs, N, [P/1], C).

atteignables([], _, Vus, Vus).
atteignables([N|File], Aretes, Vus0, Vus) :-
    (   memberchk(N, Vus0)
    ->  atteignables(File, Aretes, Vus0, Vus)
    ;   findall(B, member(N-B, Aretes), Bs), append(File, Bs, File1),
        atteignables(File1, Aretes, [N|Vus0], Vus)
    ).

% un méta-prédicat de bibliothèque : le but tel qu'il est écrit dans le corps
meta_tire(maplist(succ, _)).
meta_tire(maplist(succ, _, _)).
meta_tire(include(integer, _, _)).
meta_tire(exclude(integer, _, _)).
meta_tire(partition(integer, _, _, _)).
meta_tire(foldl(plus, _, 0, _)).
meta_tire(aggregate_all(count, true, _)).
meta_tire(limit(1, true)).
meta_tire(distinct(true)).
meta_tire(concurrent_maplist(integer, _)).

position(G, G).
position(G, (fail -> true ; G)).
position(G, \+ G).
position(G, findall(x, G, _)).
position(G, catch(G, _, true)).

pannes_tirees(Graine) :-
    set_random(seed(Graine)), nombre_de_cas(Cas),
    forall(between(1, Cas, K), une_panne(Graine, K)).

une_panne(Graine, K) :-
    findall(M, meta_tire(M), Ms), random_member(Meta, Ms),
    functor(Meta, Nom, Arite),
    findall(G, position(Meta, G), Gs), random_member(But, Gs),
    random_member(Duree, [toujours, 1]),
    dossiers(Racine, _), neuf(panne_tiree, Mod),
    with_output_to(string(T), ( portray_clause((cas :- But)), portray_clause((autre(X) :- rb_new(X))) )),
    module_de_racine(Racine, Mod, T),
    poser_la_panne(Mod:Nom/Arite, Duree),
    avec_capture(( catch(( resoudre_autochargements(Racine) -> Issue = reussite ; Issue = echec ), E, Issue = exception(E)) )),
    oter_la_panne,
    pannes(N),
    atom_string(Nom, S),
    (   N >= 1, Issue == reussite, averti_de(S), defini_dans(Mod:rb_new/1)
    ->  true
    ;   format(user_error, "panne en échec : graine ~w, cas ~w, ~q, durée ~w, pannes levées ~w, issue ~q~n~s~n",
               [Graine, K, Mod:Nom/Arite, Duree, N, Issue, T]),
        fail
    ).
