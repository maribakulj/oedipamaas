:- encoding(utf8).
/*  Aide de test_coord_classes_spec.pl (SPEC_COORD_CLASSES v0.2) : exécute, dans un processus à part, le code d'un dossier donné (celui
    d'avant ou le courant). Ce fichier n'est pas un fichier de tests.

        swipl aide_coord_classes.pl CODE BASE PAIRES SORTIE compiler
    compile, par requetes_iconclass:compiler/3 du code sous CODE/oedipamaas et la base BASE, chaque N-L de la liste PAIRES (fast_write) ;
    écrit dans SORTIE la liste des compilation/8. Un échec ou une exception donne une ligne invalide, comme compiler_tout.pl.

        swipl aide_coord_classes.pl CODE BASE BASE_AVANT SORTIE MODE                                          (R7)
    calcule le problème de typage (typage_adaptateur_iconclass:probleme_typage/3, configuration par défaut) et écrit dans SORTIE, par
    fast_write/2 : resultat(Resume, Unites, Extra). La seule entrée de ce calcul que la règle touche est la définition des en-têtes, lue dans
    definitions_index ; MODE dit d'où elle vient :
        index   l'index BASE_AVANT/definitions_index.pl (les définitions d'avant) ;
        vif     recalculées par definitions:definition/3 du code sous CODE (ce qu'une base reconstruite contiendrait ;
                outils/definitions/compiler_definitions.pl écrit ces mêmes termes) ;
        coupe   contrôle de sensibilité : celles de l'index, chaque groupe de plusieurs alternatives coupé en groupes séparés, sans
                que rien ne les réunisse.
    Toute entrée absente arrête la commande avec un code non nul.

    La coordination des classes est une option désactivée par défaut : quand le code sous CODE a socle/coordination_classes.pl (le code
    courant ; le code d'avant la règle ne l'a pas), elle est activée avant tout calcul (activer_si_option/1).

        swipl aide_coord_classes.pl CODE BASE CAS SORTIE synthetique                                (lectures synthétiques)
    CAS (fast_write) est une liste de cas(Id, N, L, Parties) ; Parties, des p(Langue, Rang, Genre, Net, Marques, Phrases) qui remplacent,
    le temps du cas, toutes les parties de (N, Langue) dans libelles_lus:partie/7. Écrit la liste des avant(Id, Compilation, Definition)
    du code sous CODE : la valeur « d'avant » d'une lecture synthétique, que l'index ne peut pas donner.  */
:- set_prolog_flag(stack_limit, 4_294_967_296).
:- initialization(main, main).
:- use_module(library(prolog_wrap)).

main([Code, Base, FPaires, Sortie, compiler]) :- !,
    activer_si_option(Code),
    forall(member(Rel, ['socle/oedipamaas', 'socle/requetes_iconclass']), charger_code(Code, Rel, [])),
    oedipamaas:charger_base(Base),
    forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
    setup_call_cleanup(open(FPaires, read, E, [type(binary)]), fast_read(E, Paires), close(E)),
    findall(C, ( member(N-L, Paires), compiler_un(N, L, C) ), Cs),
    setup_call_cleanup(open(Sortie, write, S, [type(binary)]), fast_write(S, Cs), close(S)).
main([Code, Base, FCas, Sortie, synthetique]) :- !,
    activer_si_option(Code),
    forall(member(Rel, ['socle/oedipamaas', 'socle/definitions', 'socle/requetes_iconclass']), charger_code(Code, Rel, [])),
    oedipamaas:charger_base(Base),
    forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
    wrap_predicate(libelles_lus:partie(N, L, R, G, Net, Ms, Ph), aide_synthetique, Reel,
                   (   nonvar(N), nonvar(L), user:partie_synthetique(N, L, _, _, _, _, _)
                   ->  user:partie_synthetique(N, L, R, G, Net, Ms, Ph)
                   ;   Reel )),
    setup_call_cleanup(open(FCas, read, E, [type(binary)]), fast_read(E, Cas), close(E)),
    findall(avant(Id, C, D), ( member(cas(Id, N1, L1, Parties), Cas), compiler_synthetique(N1, L1, Parties, C, D) ), Rs),
    setup_call_cleanup(open(Sortie, write, S, [type(binary)]), fast_write(S, Rs), close(S)).
main([Code, Base, Avant, Sortie, Mode]) :-
    activer_si_option(Code),
    forall(member(Rel-Imports, ['socle/oedipamaas'-[], 'socle/definitions'-[], 'k/sortes'-all, 'k/adaptateur_historique'-[],
                                'typage/k_sans_casse'-[], 'typage/composes'-[], 'typage/adaptateur_iconclass'-[]]),
           charger_code(Code, Rel, Imports)),
    oedipamaas:charger_base(Base),
    forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
    ( Mode == index -> charger_fichier_pl(Avant, definitions_index) ; true ),
    typage_k_sans_casse:indexer,
    typage_composes:indexer,
    typage_adaptateur_iconclass:population_gabarits(Retenus, _),
    findall(P, member(g(_, P, _, _), Retenus), Ps0), sort(Ps0, Parents),
    preparer(Mode, Avant, Parents),
    atomic_list_concat([Code, '/oedipamaas/typage/config_defaut.pl'], FConfig),
    typage_adaptateur_iconclass:lire_config(FConfig, Config),
    typage_adaptateur_iconclass:probleme_typage(Config, Unites, Extra),
    resume(Parents, Unites, Resume),
    setup_call_cleanup(open(Sortie, write, S, [type(binary)]), fast_write(S, resultat(Resume, Unites, Extra)), close(S)).

% le code courant porte l'option (il la faut) ; le code d'avant la règle n'a pas le fichier : rien à activer.
% OEDIPAMAAS_AIDE_SANS_OPTION=1 : le code courant sans la règle (la référence des attendus qui reprennent le terme tel que le moteur
% le compile aujourd'hui, test_coord_classes_spec.pl, avec_reference_sans_option/1)
activer_si_option(Code) :-
    atomic_list_concat([Code, '/oedipamaas/socle/coordination_classes.pl'], F),
    (   \+ getenv('OEDIPAMAAS_AIDE_SANS_OPTION', '1'), exists_file(F)
    ->  use_module(F, []), coordination_classes:activer_coordination_classes
    ;   true
    ).

:- dynamic partie_synthetique/7.
compiler_synthetique(N, L, Parties, C, D) :-
    retractall(partie_synthetique(_, _, _, _, _, _, _)),
    forall(member(p(Lg, R, G, Net, Ms, Ph), Parties), assertz(partie_synthetique(N, Lg, R, G, Net, Ms, Ph))),
    abolish_all_tables,
    compiler_un(N, L, C),
    ( definitions:definition(N, L, D0) -> D = D0 ; D = aucune ),
    retractall(partie_synthetique(_, _, _, _, _, _, _)),
    abolish_all_tables.

compiler_un(N, L, C) :-
    (   catch(requetes_iconclass:compiler(N, L, C0), E, C0 = compilation(N, L, inconnu, aucune, aucune, invalide, [exception(E)], aucune))
    ->  C = C0
    ;   C = compilation(N, L, inconnu, aucune, aucune, invalide, [echec], aucune)
    ).

charger_code(Code, Rel, Imports) :-
    atomic_list_concat([Code, '/oedipamaas/', Rel, '.pl'], F),
    ( Imports == all -> use_module(F) ; use_module(F, Imports) ).

charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   charger_fichier_pl(Base, F)
    ).
charger_fichier_pl(Base, F) :- atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, []).

preparer(index, _, _).
preparer(vif, _, Parents) :-
    dynamic(definitions_index:definition/3),
    forall(( member(P, Parents), member(L, [en, fr]) ),
           ( definitions:definition(P, L, D) -> assertz(definitions_index:definition(P, L, D)) ; true )).
preparer(coupe, Avant, Parents) :-
    dynamic(definitions_index:definition/3),
    atomic_list_concat([Avant, '/definitions_index.pl'], F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), couper(S, Parents), close(S)).

couper(S, Parents) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   (   T = definition(N, L, def(Ty, Exige, C, K, M)), memberchk(N, Parents)
        ->  findall(G, ( member(un_de(As), Exige), ( As = [_, _|_] -> member(A, As), G = un_de([A]) ; G = un_de(As) ) ), Gs),
            assertz(definitions_index:definition(N, L, def(Ty, Gs, C, K, M)))
        ;   true
        ),
        couper(S, Parents)
    ).

% le résumé, pour les témoins de non-vacuité : en-têtes, en-têtes de classe à plusieurs têtes (le cas où « union » compte), unités
resume(Parents, Unites, resume(NParents, NPlusieurs, NUnites)) :-
    length(Parents, NParents), length(Unites, NUnites),
    findall(P-L, ( member(P, Parents), member(L, [en, fr]),
                   definitions_index:definition(P, L, def(classe, [un_de([_, _|_])], _, _, _)) ), Ms),
    length(Ms, NPlusieurs).
