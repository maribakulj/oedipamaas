/*  Refus d'un lexique des noms joints : un appel répété ne l'accepte pas. Aucune base intégrale : lexiques jetables
    écrits par le test, un processus enfant par scénario (aucun état partagé). L'enfant ne charge que le module public.

    Spécification (les attendus en viennent, pas du code) :
    1. après un refus (noms_joints_index.pl sans nom_relationnel/1 : existence_error(noms_relationnels, F) ; sans
       nombre_relationnel/2 : existence_error(nombres_des_noms_relationnels, F)), ou après une erreur pendant le chargement
       du fichier, rien du lexique refusé ne reste en usage : l'appel répété lève la même erreur, pour charger_noms_joints/1,
       exiger_noms_joints/1 et charger_ressources/1. Une erreur de syntaxe ou de directive est une erreur pendant le
       chargement : le lexique est refusé, l'appel lève l'erreur que load_files écrit, et l'appel répété aussi.
       charger_base/1 répété après un refus lève la même erreur que la première fois ; le refus précède le chargement
       d'Iconclass et de WordNet (une base qui n'a que le lexique suffit) ;
    2. après un refus, un appel sur une base au lexique complet la charge et réussit, et ses noms seuls sont en usage ;
    3. inchangé : un module noms_joints_index fourni en mémoire est gardé, complet ou non ; lexique absent :
       charger_noms_joints réussit, exiger_noms_joints lève existence_error(file, F) ; un lexique complet déjà chargé n'est
       pas rechargé ;
    4. lexique tronqué, qui exporte les trois prédicats sans les faits de l'un d'eux : error(existence_error(K, F), _), K =
       noms_joints si nom_joint/1 manque, sinon noms_relationnels ou nombres_des_noms_relationnels selon le premier manquant ;
       répété, même erreur. Un prédicat déclaré dynamique et vide compte comme défini (inchangé) ;
    5. tout ce que charger_noms_joints/1 lève est un terme error/2 ;
    6. charger_ressources/1 sur une base au lexique complet mais sans iconclass.qlf lève, et le lexique de cette base n'est
       plus en usage ; une seconde base au lexique complet charge ses noms à elle seule ; un lexique présent avant l'appel
       est gardé.

    Générateur : suites d'appels tirées au sort, comparées à un modèle écrit d'après les trois points ci-dessus. Graine
    fixée, variable par OEDIPAMAAS_GRAINE_REFUS ; nombre de suites par OEDIPAMAAS_CAS_REFUS.
*/

:- use_module(library(plunit)).
:- use_module(library(process)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).

:- dynamic dossier_des_tests/1, travail/1.

:- prolog_load_context(directory, D), assertz(dossier_des_tests(D)).

module_public(M) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/oedipamaas.pl', M0), absolute_file_name(M0, M).

% ---------------------------------------------------------------------------------------------------------------------
% Lexiques jetables. genre(Base, Nature) ; les noms de chaque base sont distincts des autres.

lexique(complet_a, complet,
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).
nom_joint('ALPHA').\nnom_joint('RELA').\nnom_relationnel('RELA').\nnombre_relationnel('RELA', pluriel).\n").
lexique(complet_b, complet,
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).
nom_joint('BETA').\nnom_joint('RELB').\nnom_relationnel('RELB').\nnombre_relationnel('RELB', singulier).\n").
% négatif : des directives qui réussissent ne font pas refuser le lexique
lexique(complet_directives, complet,
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).
:- discontiguous nom_joint/1.\n:- true.
nom_joint('IOTA').\nnom_relationnel('IOTA').\nnombre_relationnel('IOTA', pluriel).\n").
lexique(sans_relationnels, refus(noms_relationnels),
        ":- module(noms_joints_index, [nom_joint/1, nombre_relationnel/2]).
nom_joint('GAMMA').\nnombre_relationnel('GAMMA', singulier).\n").
lexique(sans_nombres, refus(nombres_des_noms_relationnels),
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1]).
nom_joint('DELTA').\nnom_relationnel('DELTA').\n").
% erreurs pendant le chargement, après des faits déjà lus : une directive qui lève, un encodage inconnu. Point 5 : le terme
% jeté n'est pas un error/2, ce que l'appel lève doit l'être (son contenu n'est pas spécifié)
lexique(jet_en_chargement, erreur(erreur(_)),
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).
nom_joint('EPSILON').\nnom_relationnel('EPSILON').\nnombre_relationnel('EPSILON', pluriel).
:- throw(erreur_de_chargement).\n").
lexique(encodage_en_chargement, erreur(erreur(domain_error(encoding, inconnu))),
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).
nom_joint('ZETA').\nnom_relationnel('ZETA').\nnombre_relationnel('ZETA', pluriel).
:- encoding(inconnu).\nnom_joint('ETA').\n").
% erreurs de syntaxe et de directive : load_files les écrit ; le lexique est complet par ailleurs
lexique(syntaxe_clause, erreur(erreur(syntax_error(_))), T) :-
    avec_faits("nom_joint('B' 'C' x y).\nnom_joint('APRES').\n", T).
lexique(syntaxe_fichier_tronque, erreur(erreur(syntax_error(_))), T) :- avec_faits("nom_joint('TRONQ", T).
lexique(syntaxe_directive, erreur(erreur(syntax_error(_))), T) :- avec_faits(":- foo(.\n", T).
lexique(syntaxe_en_tete, erreur(erreur(syntax_error(_))),
        ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2.
nom_joint('KAPPA').\nnom_relationnel('KAPPA').\nnombre_relationnel('KAPPA', pluriel).\n").
lexique(directive_instanciation, erreur(erreur(instantiation_error)), T) :- avec_faits(":- atom_length(_, _).\n", T).
lexique(directive_predicat_absent, erreur(erreur(existence_error(procedure, _:predicat_absent_zzz/0))), T) :-
    avec_faits(":- predicat_absent_zzz.\n", T).
lexique(absent, absent, "").
% point 5 : d'autres termes jetés qui ne sont pas des error/2
lexique(jet_compose, erreur(erreur(_)), T) :- avec_faits(":- throw(echec(lecture)).\n", T).
lexique(jet_nombre, erreur(erreur(_)), T) :- avec_faits(":- throw(42).\n", T).
% point 4 : les trois sont exportés, des faits manquent (fichier coupé)
lexique(tronque_sans_relationnels, refus(noms_relationnels), T) :-
    exporte_les_trois("nom_joint('LAMBDA').\nnombre_relationnel('LAMBDA', pluriel).\n", T).
lexique(tronque_sans_nombres, refus(nombres_des_noms_relationnels), T) :-
    exporte_les_trois("nom_joint('MU').\nnom_relationnel('MU').\n", T).
lexique(tronque_sans_joints, refus(noms_joints), T) :-
    exporte_les_trois("nom_relationnel('NU').\nnombre_relationnel('NU', pluriel).\n", T).
lexique(tronque_joints_seuls, refus(noms_relationnels), T) :- exporte_les_trois("nom_joint('XI').\n", T).
lexique(tronque_en_tete_seul, refus(noms_joints), T) :- exporte_les_trois("", T).
lexique(non_exporte_joints, refus(noms_joints),
        ":- module(noms_joints_index, [nom_relationnel/1, nombre_relationnel/2]).
nom_relationnel('PI').\nnombre_relationnel('PI', pluriel).\n").
% point 4 : déclaré dynamique et vide compte comme défini
lexique(dynamique_vide_joints, dynamique, T) :-
    exporte_les_trois(":- dynamic nom_joint/1.\nnom_relationnel('RHO').\nnombre_relationnel('RHO', pluriel).\n", T).
lexique(dynamique_vide_relationnels, dynamique, T) :-
    exporte_les_trois(":- dynamic nom_relationnel/1.\nnom_joint('SIGMA').\nnombre_relationnel('SIGMA', pluriel).\n", T).
lexique(dynamique_vide_nombres, dynamique, T) :-
    exporte_les_trois(":- dynamic nombre_relationnel/2.\nnom_joint('TAU').\nnom_relationnel('TAU').\n", T).
lexique(dynamique_vide_tous, dynamique, T) :-
    exporte_les_trois(":- dynamic nom_joint/1, nom_relationnel/1, nombre_relationnel/2.\n", T).

contenu_dynamique(dynamique_vide_joints, etat([], ['RHO'], ['RHO'-pluriel])).
contenu_dynamique(dynamique_vide_relationnels, etat(['SIGMA'], [], ['SIGMA'-pluriel])).
contenu_dynamique(dynamique_vide_nombres, etat(['TAU'], ['TAU'], [])).
contenu_dynamique(dynamique_vide_tous, etat([], [], [])).

tronque(G) :-
    member(G, [tronque_sans_relationnels, tronque_sans_nombres, tronque_sans_joints, tronque_joints_seuls,
               tronque_en_tete_seul, non_exporte_joints]).

exporte_les_trois(Faits, T) :-
    string_concat(":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).\n", Faits, T).

% point 6 : bases au lexique complet sans iconclass.qlf : base_sans_iconclass(Nom, LexiqueComplet, RessourcesPresentes)
base_sans_iconclass(sans_ic_a, complet_a, []).
base_sans_iconclass(sans_ic_b, complet_b, ['wordnet.qlf']).

avec_faits(Suite, T) :-
    string_concat(":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).
nom_joint('THETA').\nnom_relationnel('THETA').\nnombre_relationnel('THETA', pluriel).\n", Suite, T).

contenu_en_usage(complet_a, etat(['ALPHA', 'RELA'], ['RELA'], ['RELA'-pluriel])).
contenu_en_usage(complet_b, etat(['BETA', 'RELB'], ['RELB'], ['RELB'-singulier])).
contenu_en_usage(complet_directives, etat(['IOTA'], ['IOTA'], ['IOTA'-pluriel])).

vide(etat([], [], [])).

refusee(G) :-
    member(G, [sans_relationnels, sans_nombres, jet_en_chargement, encodage_en_chargement, syntaxe_clause,
               syntaxe_fichier_tronque, syntaxe_directive, syntaxe_en_tete, directive_instanciation,
               directive_predicat_absent]).
entree(P) :- member(P, [noms, exiger, ressources]).

% ---------------------------------------------------------------------------------------------------------------------
% Bases jetables et programme de l'enfant

ecrire_fichier(F, Texte) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

environnement(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']).

preparer :-
    retractall(travail(_)),
    tmp_file(noms_joints_refus, D), make_directory(D), assertz(travail(D)),
    % ressources minimales que charger_ressources/1 charge avant le lexique
    directory_file_path(D, 'iconclass.pl', I), directory_file_path(D, 'wordnet.pl', W),
    ecrire_fichier(I, ":- module(iconclass, [n/1]).\nn('1').\n"),
    ecrire_fichier(W, ":- module(wordnet, [s/6, exc/3]).\n:- dynamic s/6, exc/3.\n"),
    environnement(Env),
    process_create(path(swipl), ['-g', "qcompile('iconclass.pl'), qcompile('wordnet.pl')", '-t', halt],
                   [cwd(D), environment(Env)]),
    forall(lexique(Nom, _, Texte), creer_base(Nom, Texte)),
    forall(refusee(G), ( base_seule(G, B), make_directory(B) )),
    forall(base_sans_iconclass(Nom, Complet, Qs), creer_sans_iconclass(Nom, Complet, Qs)),
    directory_file_path(D, 'enfant.pl', P), programme_enfant(Code), ecrire_fichier(P, Code).

creer_sans_iconclass(Nom, Complet, Qs) :-
    travail(D), base(Nom, B), make_directory(B),
    forall(member(Q, Qs), ( directory_file_path(D, Q, De), directory_file_path(B, Q, Vers), copy_file(De, Vers) )),
    lexique(Complet, _, Texte), fichier_lexique(Nom, F), ecrire_fichier(F, Texte).

% base_seule(+Genre, -Base) : une base qui n'a que le lexique refusé
base_seule(G, B) :- atom_concat(seule_, G, Nom), base(Nom, B).
fichier_seul(G, F) :- base_seule(G, B), directory_file_path(B, 'noms_joints_index.pl', F).

base(Nom, B) :- travail(D), directory_file_path(D, Nom, B).
fichier_lexique(Nom, F) :- base(Nom, B), directory_file_path(B, 'noms_joints_index.pl', F).

creer_base(Nom, Texte) :-
    base(Nom, B), make_directory(B),
    travail(D),
    forall(member(Q, ['iconclass.qlf', 'wordnet.qlf']),
           ( directory_file_path(D, Q, De), directory_file_path(B, Q, Vers), copy_file(De, Vers) )),
    (   Nom == absent -> true ; fichier_lexique(Nom, F), ecrire_fichier(F, Texte) ).

nettoyer :-
    (   retract(travail(D)) -> delete_directory_and_contents(D) ; true ).

programme_enfant("
:- initialization(enfant, main).     % (le module public exporte main/1 : autre nom)
enfant :-
    current_prolog_flag(argv, [Module, Script, Sortie]),
    use_module(Module),
    setup_call_cleanup(open(Script, read, E, [encoding(utf8)]), read_term(E, Actions, []), close(E)),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), maplist(faire(S), Actions), close(S)).

faire(S, appeler(P, Base)) :-
    catch(( appel(P, Base) -> I = ok ; I = echec ), Ex, true),
    ( nonvar(Ex) -> ( Ex = error(F, _) -> I = erreur(F) ; I = levee(Ex) ) ; true ),
    etat(Et),
    write_term(S, r(I, Et), [quoted(true), fullstop(true), nl(true)]).
% un module impossible à fournir en mémoire (restes d'un lexique refusé) s'écrit dans les résultats
faire(S, poser(Faits)) :-
    catch(forall(member(F, Faits), assertz(noms_joints_index:F)), error(E, _), true),
    (   var(E) -> true ; etat(Et), write_term(S, r(pose_impossible(E), Et), [quoted(true), fullstop(true), nl(true)]) ).
faire(_, charger_par_l_hote(F)) :- load_files(F, []).
faire(_, reecrire(F, Texte)) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

appel(noms, B) :- oedipamaas:charger_noms_joints(B).
appel(exiger, B) :- oedipamaas:exiger_noms_joints(B).
appel(ressources, B) :- oedipamaas:charger_ressources(B).
appel(base, B) :- oedipamaas:charger_base(B).

% ce qui répond aujourd'hui dans le module que le lecteur consulte
etat(etat(J, R, N)) :-
    faits(X, nom_joint(X), J), faits(Y, nom_relationnel(Y), R), faits(K-V, nombre_relationnel(K, V), N).
faits(T, G, L) :-
    (   predicate_property(noms_joints_index:G, defined) -> findall(T, noms_joints_index:G, L0), sort(L0, L) ; L = [] ).
").

% jouer(+Actions, -Resultats) : un processus neuf ; un r(Issue, Etat) par action appeler/2
jouer(Actions, Resultats) :-
    travail(D),
    directory_file_path(D, 'enfant.pl', P), directory_file_path(D, 'script.pl', Sc), directory_file_path(D, 'sortie.pl', So),
    (   exists_file(So) -> delete_file(So) ; true ),
    % chaque scénario repart des lexiques d'origine (reecrire/2 les modifie)
    forall(( lexique(Nom, Nature, Texte), Nature \== absent ), ( fichier_lexique(Nom, F), ecrire_fichier(F, Texte) )),
    forall(( refusee(G), lexique(G, _, TG) ), ( fichier_seul(G, FG), ecrire_fichier(FG, TG) )),
    setup_call_cleanup(open(Sc, write, S, [encoding(utf8)]),
                       write_term(S, Actions, [quoted(true), fullstop(true), nl(true)]), close(S)),
    module_public(M), environnement(Env),
    process_create(path(swipl), [P, '--', M, Sc, So],
                   [environment(Env), stdin(null), stderr(pipe(Err)), process(Pid)]),
    call_cleanup(read_string(Err, _, Message), close(Err)),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; format(user_error, "enfant : ~w~n~w~n", [Statut, Message]), fail ),
    setup_call_cleanup(open(So, read, E, [encoding(utf8)]), lire_termes(E, Resultats), close(E)).

lire_termes(E, L) :-
    read_term(E, T, []),
    (   T == end_of_file -> L = [] ; L = [T|Q], lire_termes(E, Q) ).

appel_sur(P, Nom, appeler(P, B)) :- base(Nom, B).

% attendu(+NomDeBase, +Entree, -Motif) sur un processus où rien n'est en usage ; Motif se compare par subsumes_term/2
attendu(Nom, _, erreur(existence_error(Sorte, F))) :- lexique(Nom, refus(Sorte), _), !, fichier_lexique(Nom, F).
attendu(Nom, _, Issue) :- lexique(Nom, erreur(Issue), _), !.
attendu(absent, exiger, erreur(existence_error(file, F))) :- !, fichier_lexique(absent, F).
attendu(_, _, ok).

% ---------------------------------------------------------------------------------------------------------------------
% 1. Après un refus, l'appel répété lève la même erreur et rien ne reste en usage

:- begin_tests(noms_joints_refus_repete, [setup(preparer), cleanup(nettoyer)]).

test(premier_appel_refuse, [forall((refusee(G), entree(P))), nondet]) :-
    appel_sur(P, G, A), jouer([A], [r(I, _)]),
    attendu(G, P, Att),
    assertion(subsumes_term(Att, I)).

test(appel_repete_meme_erreur, [forall((refusee(G), entree(P))), nondet]) :-
    appel_sur(P, G, A), jouer([A, A, A], [r(I1, _), r(I2, _), r(I3, _)]),
    attendu(G, P, Att),
    assertion(subsumes_term(Att, I1)),
    assertion([I2, I3] == [I1, I1]).

test(rien_du_lexique_refuse_en_usage, [forall((refusee(G), entree(P))), nondet]) :-
    appel_sur(P, G, A), jouer([A, A], [r(_, E1), r(_, E2)]),
    vide(V),
    assertion([E1, E2] == [V, V]).

% cas limite : le second appel passe par un autre point d'entrée que le premier
test(points_d_entree_croises,
     [forall((refusee(G), entree(P1), entree(P2), P1 \== P2)), nondet]) :-
    appel_sur(P1, G, A1), appel_sur(P2, G, A2), jouer([A1, A2], [r(I1, _), r(I, E)]),
    attendu(G, P2, Att), vide(V),
    assertion(subsumes_term(Att-V, I-E)),
    assertion(I == I1).

% négatif : un second lexique refusé donne sa propre erreur, avec son propre fichier, non le succès ni celle du premier
test(un_autre_refus_donne_sa_propre_erreur,
     [forall(member(G1-G2, [sans_relationnels-sans_nombres, sans_nombres-sans_relationnels,
                            jet_en_chargement-sans_nombres, sans_relationnels-encodage_en_chargement,
                            syntaxe_clause-directive_instanciation, directive_predicat_absent-syntaxe_directive])),
      nondet]) :-
    appel_sur(noms, G1, A1), appel_sur(noms, G2, A2), jouer([A1, A2], [_, r(I, E)]),
    attendu(G2, noms, Att), vide(V),
    assertion(subsumes_term(Att-V, I-E)).

:- end_tests(noms_joints_refus_repete).

% ---------------------------------------------------------------------------------------------------------------------
% 1 bis. charger_base/1

:- begin_tests(noms_joints_refus_charger_base, [setup(preparer), cleanup(nettoyer)]).

attendu_seul(G, Att) :-
    attendu(G, base, Att0),
    (   Att0 = erreur(Formel), nonvar(Formel), Formel = existence_error(S, F0), S \== procedure, fichier_lexique(G, F0)
    ->  fichier_seul(G, F), Att = erreur(existence_error(S, F))
    ;   Att = Att0 ).

% base qui n'a que le lexique : le refus précède Iconclass et WordNet
test(base_seule_premier_appel_refuse_le_lexique, [forall(refusee(G)), nondet]) :-
    base_seule(G, B), jouer([appeler(base, B)], [r(I, E)]),
    attendu_seul(G, Att), vide(V),
    assertion(subsumes_term(Att-V, I-E)).

test(base_seule_appel_repete_meme_erreur, [forall(refusee(G)), nondet]) :-
    base_seule(G, B), A = appeler(base, B), jouer([A, A, A], [r(I1, _), r(I2, E2), r(I3, E3)]),
    vide(V),
    assertion(I1 = erreur(_) ; I1 = levee(_)),
    assertion([I2-E2, I3-E3] == [I1-V, I1-V]).

% base dont les ressources sont là : le second appel ne passe pas outre le lexique refusé
test(base_avec_ressources_appel_repete_meme_erreur, [forall(refusee(G)), nondet]) :-
    appel_sur(base, G, A), jouer([A, A, A], [r(I1, _), r(I2, E2), r(I3, E3)]),
    attendu(G, base, Att), vide(V),
    assertion(subsumes_term(Att, I1)),
    assertion([I2-E2, I3-E3] == [I1-V, I1-V]).

% cas limite : un autre point d'entrée après charger_base/1
test(charger_base_puis_autre_entree, [forall((refusee(G), entree(P))), nondet]) :-
    appel_sur(base, G, A1), appel_sur(P, G, A2), jouer([A1, A2], [r(I1, _), r(I2, E2)]),
    vide(V),
    assertion(I2-E2 == I1-V).

% négatif : après le refus par charger_base/1, une base au lexique complet se charge
test(charger_base_puis_lexique_complet, [forall(refusee(G)), nondet]) :-
    base_seule(G, B), appel_sur(noms, complet_b, A2), jouer([appeler(base, B), A2], [_, R]),
    contenu_en_usage(complet_b, C),
    assertion(R == r(ok, C)).

:- end_tests(noms_joints_refus_charger_base).

% ---------------------------------------------------------------------------------------------------------------------
% 2. Après un refus, une base au lexique complet se charge, ses noms seuls en usage

:- begin_tests(noms_joints_refus_puis_complet, [setup(preparer), cleanup(nettoyer)]).

test(base_complete_apres_refus, [forall((refusee(G), entree(P))), nondet]) :-
    appel_sur(P, G, A1), appel_sur(P, complet_b, A2), jouer([A1, A2], [_, r(I, E)]),
    contenu_en_usage(complet_b, C),
    assertion(I-E == ok-C).

% cas limite : le même fichier, corrigé sur place entre les deux appels
test(fichier_corrige_sur_place, [forall(refusee(G)), nondet]) :-
    appel_sur(noms, G, A), fichier_lexique(G, F), lexique(complet_b, _, Texte),
    jouer([A, reecrire(F, Texte), A], [_, r(I, E)]),
    contenu_en_usage(complet_b, C),
    assertion(I-E == ok-C).

% négatif du refus : un lexique complet aux directives qui réussissent se charge, sans ou après un refus
test(directives_reussies_acceptees, [forall((entree(P), member(Avant, [rien, syntaxe_directive]))), nondet]) :-
    appel_sur(P, complet_directives, A),
    (   Avant == rien -> Actions = [A] ; appel_sur(noms, Avant, A0), Actions = [A0, A] ),
    jouer(Actions, Rs), last(Rs, R),
    contenu_en_usage(complet_directives, C),
    assertion(R == r(ok, C)).

% négatif : après un refus, une base sans lexique ne rend pas le lexique refusé
test(base_sans_lexique_apres_refus, [forall(refusee(G)), nondet]) :-
    appel_sur(noms, G, A1), appel_sur(noms, absent, A2), appel_sur(exiger, absent, A3),
    jouer([A1, A2, A3], [_, r(I2, E2), r(I3, E3)]),
    attendu(absent, exiger, Att), vide(V),
    assertion(I2-E2 == ok-V),
    assertion(I3-E3 == Att-V).

:- end_tests(noms_joints_refus_puis_complet).

% ---------------------------------------------------------------------------------------------------------------------
% 3. Inchangé

:- begin_tests(noms_joints_refus_inchange, [setup(preparer), cleanup(nettoyer)]).

en_memoire(complet, [nom_joint('MEM'), nom_joint('RELM'), nom_relationnel('RELM'), nombre_relationnel('RELM', singulier)],
           etat(['MEM', 'RELM'], ['RELM'], ['RELM'-singulier])).
en_memoire(incomplet, [nom_joint('MEM')], etat(['MEM'], [], [])).

test(module_en_memoire_garde,
     [forall((en_memoire(_, Faits, C), member(G, [complet_a, sans_nombres, jet_en_chargement, absent]))), nondet]) :-
    findall(A, (entree(P), appel_sur(P, G, A)), Appels),
    jouer([poser(Faits)|Appels], Rs),
    assertion(Rs == [r(ok, C), r(ok, C), r(ok, C)]).

% cas limite : module incomplet chargé d'un fichier par l'hôte, avant tout appel
test(module_incomplet_charge_par_l_hote, nondet) :-
    fichier_lexique(sans_relationnels, F),
    appel_sur(noms, complet_a, A1), appel_sur(exiger, sans_nombres, A2),
    jouer([charger_par_l_hote(F), A1, A2], Rs),
    C = etat(['GAMMA'], [], ['GAMMA'-singulier]),
    assertion(Rs == [r(ok, C), r(ok, C)]).

% cas limite : module fourni en mémoire après un refus
test(module_en_memoire_apres_un_refus, [forall((refusee(G), en_memoire(incomplet, Faits, C))), nondet]) :-
    appel_sur(noms, G, A), jouer([A, poser(Faits), A], Rs),
    assertion(Rs = [_, r(ok, C)]).

test(lexique_absent, nondet) :-
    appel_sur(noms, absent, A1), appel_sur(exiger, absent, A2), appel_sur(ressources, absent, A3),
    jouer([A1, A2, A2, A3, A1], Rs),
    attendu(absent, exiger, Att), vide(V),
    assertion(Rs == [r(ok, V), r(Att, V), r(Att, V), r(ok, V), r(ok, V)]).

% négatif : l'absence n'est pas un refus, une base complète se charge ensuite
test(complet_apres_absent, [forall(entree(P)), nondet]) :-
    appel_sur(P, absent, A1), appel_sur(P, complet_a, A2), jouer([A1, A2], [_, R]),
    contenu_en_usage(complet_a, C),
    assertion(R == r(ok, C)).

test(lexique_complet_non_recharge, [forall((entree(P1), entree(P2))), nondet]) :-
    appel_sur(P1, complet_a, A1), appel_sur(P2, complet_b, A2), jouer([A1, A2], Rs),
    contenu_en_usage(complet_a, C),
    assertion(Rs == [r(ok, C), r(ok, C)]).

% cas limite : fichier réécrit, ou base refusée, après le chargement d'un lexique complet
test(complet_non_recharge_si_fichier_change_ou_autre_base_refusee, [forall(refusee(G)), nondet]) :-
    appel_sur(noms, complet_a, A), appel_sur(exiger, G, A2), fichier_lexique(complet_a, F), lexique(G, _, Texte),
    jouer([A, reecrire(F, Texte), A, A2], Rs),
    contenu_en_usage(complet_a, C),
    assertion(Rs == [r(ok, C), r(ok, C), r(ok, C)]).

:- end_tests(noms_joints_refus_inchange).

% ---------------------------------------------------------------------------------------------------------------------
% Suites d'appels tirées au sort, contre le modèle des points 1 à 3

:- begin_tests(noms_joints_refus_generateur, [setup(preparer), cleanup(nettoyer)]).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_REFUS', A) -> atom_number(A, G) ; G = 5150 ).
nombre_de_suites(N) :- ( getenv('OEDIPAMAAS_CAS_REFUS', A) -> atom_number(A, N) ; N = 25 ).

% les bases refusées pèsent double
bases_tirables(Bs) :-
    findall(G, refusee(G), Gs), findall(T, tronque(T), Ts),
    append([[complet_a, complet_b, complet_directives, absent], Gs, Gs, Ts], Bs).

tirer_appel(P-Nom) :-
    random_member(P, [noms, exiger, ressources]), bases_tirables(Bs), random_member(Nom, Bs).

tirer_suite(Suite) :- random_between(2, 6, L), length(Suite, L), maplist(tirer_appel, Suite).

% modele(+Appels, +EnUsage, -Resultats) : EnUsage = rien ou la base complète chargée
modele([], _, []).
modele([P-Nom|Q], rien, [r(I, E)|R]) :- !,
    attendu(Nom, P, I),
    (   lexique(Nom, complet, _) -> contenu_en_usage(Nom, E), U = Nom ; vide(E), U = rien ),
    modele(Q, U, R).
modele([_|Q], U, [r(ok, E)|R]) :- contenu_en_usage(U, E), modele(Q, U, R).

test(suites_d_appels) :-
    graine(G), nombre_de_suites(N), set_random(seed(G)),
    length(Suites, N), maplist(tirer_suite, Suites),
    findall(ecart(Suite, attendu(Att), obtenu(Obt)),
            ( member(Suite, Suites),
              findall(A, (member(P-Nom, Suite), appel_sur(P, Nom, A)), Actions),
              once(modele(Suite, rien, Att)), jouer(Actions, Obt), \+ subsumes_term(Att, Obt) ),
            Ecarts),
    length(Ecarts, NE),
    (   Ecarts == [] -> true
    ;   map_list_to_pairs([ecart(S, _, _), Long]>>length(S, Long), Ecarts, Paires),
        keysort(Paires, [_-ecart(Min, MA, MO)|_]),
        format(user_error, "graine ~w : ~w suite(s) sur ~w s'écartent du modèle ; la plus courte : ~q~n  ~q~n  ~q~n",
               [G, NE, N, Min, MA, MO])
    ),
    assertion(NE == 0).

:- end_tests(noms_joints_refus_generateur).

% ---------------------------------------------------------------------------------------------------------------------
% 4. Lexique tronqué ; dynamique et vide compte comme défini

:- begin_tests(noms_joints_refus_tronque, [setup(preparer), cleanup(nettoyer)]).

entree_ou_base(P) :- member(P, [noms, exiger, ressources, base]).

test(refus_repete_puis_complet, [forall((tronque(G), entree_ou_base(P))), nondet]) :-
    appel_sur(P, G, A), appel_sur(noms, complet_b, A2), jouer([A, A, A2], [r(I1, E1), r(I2, E2), R]),
    attendu(G, noms, Att), vide(V), contenu_en_usage(complet_b, C),
    assertion(subsumes_term(Att, I1)),
    assertion(I2 == I1),
    assertion([E1, E2] == [V, V]),
    assertion(R == r(ok, C)).

% négatif : un prédicat dynamique et vide ne fait pas refuser le lexique
test(dynamique_vide_accepte, [forall((contenu_dynamique(G, C), entree(P))), nondet]) :-
    appel_sur(P, G, A), jouer([A, A], Rs),
    assertion(Rs == [r(ok, C), r(ok, C)]).

% cas limite : ce lexique, complet, n'est pas rechargé
test(dynamique_vide_non_recharge, [forall(contenu_dynamique(G, C)), nondet]) :-
    appel_sur(noms, G, A), appel_sur(noms, complet_b, A2), jouer([A, A2], Rs),
    assertion(Rs == [r(ok, C), r(ok, C)]).

:- end_tests(noms_joints_refus_tronque).

% ---------------------------------------------------------------------------------------------------------------------
% 5. Tout ce que charger_noms_joints/1 lève est un error/2

:- begin_tests(noms_joints_refus_forme_des_erreurs, [setup(preparer), cleanup(nettoyer)]).

leve_au_chargement(G) :- refusee(G).
leve_au_chargement(G) :- tronque(G).
leve_au_chargement(G) :- member(G, [jet_compose, jet_nombre]).

test(ce_qui_est_leve_est_error_2, [forall(leve_au_chargement(G)), nondet]) :-
    appel_sur(noms, G, A), jouer([A, A], [r(I1, E1), r(I2, E2)]),
    vide(V),
    assertion(I1 = erreur(_)),
    assertion(I2 =@= I1),
    assertion([E1, E2] == [V, V]).

:- end_tests(noms_joints_refus_forme_des_erreurs).

% ---------------------------------------------------------------------------------------------------------------------
% 6. charger_ressources/1 sans iconclass.qlf

:- begin_tests(noms_joints_refus_sans_iconclass, [setup(preparer), cleanup(nettoyer)]).

leve(I) :- I \== ok, I \== echec.

test(leve_et_rien_en_usage, [forall(base_sans_iconclass(N, _, _)), nondet]) :-
    appel_sur(ressources, N, A), jouer([A, A], [r(I1, E1), r(I2, E2)]),
    vide(V),
    assertion(leve(I1)),
    assertion(leve(I2)),
    assertion([E1, E2] == [V, V]).

test(seconde_base_charge_ses_noms_seuls,
     [forall((member(N-C2, [sans_ic_a-complet_b, sans_ic_b-complet_a]), entree(P))), nondet]) :-
    appel_sur(ressources, N, A), appel_sur(P, C2, A2), jouer([A, A2], [r(I, _), R]),
    contenu_en_usage(C2, C),
    assertion(leve(I)),
    assertion(R == r(ok, C)).

% négatif : un lexique présent avant l'appel (chargé, ou fourni en mémoire) est gardé
test(lexique_deja_charge_garde,
     [forall((entree(P), member(Avant-N, [complet_a-sans_ic_b, complet_a-sans_ic_a, complet_b-sans_ic_a]))), nondet]) :-
    appel_sur(P, Avant, A1), appel_sur(ressources, N, A2),
    % Iconclass chargé par le premier appel rendrait le cas sans objet : noms_joints et exiger seulement
    (   P == ressources -> appel_sur(noms, Avant, A0) ; A0 = A1 ),
    jouer([A0, A2], [R1, r(_, E2)]),
    contenu_en_usage(Avant, C),
    assertion(R1 == r(ok, C)),
    assertion(E2 == C).

test(lexique_en_memoire_garde, [forall(base_sans_iconclass(N, _, _)), nondet]) :-
    appel_sur(ressources, N, A), Faits = [nom_joint('MEM')], C = etat(['MEM'], [], []),
    jouer([poser(Faits), A, A], [r(I1, E1), r(I2, E2)]),
    assertion(leve(I1)),
    assertion(leve(I2)),
    assertion([E1, E2] == [C, C]).

% suites tirées au sort sur des lexiques complets, avec et sans iconclass.qlf. Modèle : le premier lexique chargé reste ;
% charger_ressources/1 sur une base sans iconclass.qlf lève et ne change rien. Après un charger_ressources/1 réussi
% (Iconclass chargé), la spécification ne dit rien de ces bases : ce cas n'est pas tiré.
bases_completes([complet_a, complet_b, sans_ic_a, sans_ic_b]).
tirer_suite_ic(L, Charge, [P-N|Q]) :-
    L > 0, !,
    bases_completes(Bs), random_member(N, Bs), random_member(P0, [noms, exiger, ressources]),
    (   P0 == ressources, Charge == oui, base_sans_iconclass(N, _, _) -> P = noms ; P = P0 ),
    ( P == ressources, \+ base_sans_iconclass(N, _, _) -> Charge1 = oui ; Charge1 = Charge ),
    L1 is L - 1, tirer_suite_ic(L1, Charge1, Q).
tirer_suite_ic(_, _, []).

noms_de(N, E) :- base_sans_iconclass(N, Complet, _), !, contenu_en_usage(Complet, E).
noms_de(N, E) :- contenu_en_usage(N, E).

% conforme(+Appels, +EnUsage, +Resultats)
conforme([], _, []).
conforme([ressources-N|Q], U, [r(I, E)|R]) :- base_sans_iconclass(N, _, _), !,
    leve(I), ( U == rien -> vide(E) ; E == U ), conforme(Q, U, R).
conforme([_-N|Q], U, [r(ok, E)|R]) :-
    ( U == rien -> noms_de(N, U1) ; U1 = U ), E == U1, conforme(Q, U1, R).

test(suites_avec_et_sans_iconclass) :-
    (   getenv('OEDIPAMAAS_GRAINE_REFUS', A0) -> atom_number(A0, G) ; G = 5150 ),
    set_random(seed(G)),
    length(Suites, 25),
    maplist([S]>>( random_between(2, 5, L), tirer_suite_ic(L, non, S) ), Suites),
    findall(S-Obt,
            ( member(S, Suites), findall(Ap, (member(P-N, S), appel_sur(P, N, Ap)), Actions),
              jouer(Actions, Obt), \+ conforme(S, rien, Obt) ),
            Ecarts),
    (   Ecarts = [E|_] -> length(Ecarts, K), format(user_error, "graine ~w : ~w ecart(s), par exemple ~q~n", [G, K, E])
    ;   true ),
    assertion(Ecarts == []).

:- end_tests(noms_joints_refus_sans_iconclass).
