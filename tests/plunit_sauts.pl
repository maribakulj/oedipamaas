/*  Rendre visibles les tests plunit sautés (chargé par tests/test_plunit.py, avant run_tests ; il ne change aucun résultat).

    Pourquoi. Un groupe ou un test dont la condition est fausse est retiré par plunit sans rien écrire, et la sortie de sa condition
    (les « SAUTÉ : ... » des fichiers de tests) est capturée puis jetée (option output(on_failure), le défaut). Le fichier passe donc en
    silence : c'est ainsi que le groupe vue_1_2 de test_f27_decouplage.pl est resté sauté en CI alors qu'il échouait.

    Ce que fait ce module, sur user_error, hors de toute capture :
      PLUNIT-SAUT <groupe ou test> : condition <but> fausse [: <ce que la condition a écrit>]
      PLUNIT-MESSAGE <test> : <ce qu'un test réussi a écrit, quand il y est question d'un saut>
      PLUNIT-ERREUR <groupe ou test> : condition <but> en erreur (et non fausse) : <résultat>
    La troisième ligne n'est pas un saut : la condition a levé une erreur (dont prédicat inexistant) ; plunit saute quand même et
    sort avec 0, c'est tests/test_plunit.py qui échoue. L'erreur est reconnue au message plunit(error(condition, ...)).
    Un saut légitime (ressource absente) reste un saut : rien n'échoue. Les deux prédicats de plunit enveloppés sont internes : s'ils
    n'existent plus (autre version de SWI-Prolog), installer_plunit_sauts/0 lève une erreur (swipl sort en échec), jamais un silence.

    Mode « données exigées » (docs/TESTS_BASE_INTEGRALE.md), pour le contrôle sur base intégrale : OEDIPAMAAS_EXIGER_DONNEES=1, avec
    OEDIPAMAAS_BASE (obligatoire dans ce mode : son absence est une erreur). Un saut que l'environnement intégral doit lever
    (outils/ci/regles_sauts.pl) devient un échec nommé, écrit aussitôt (il reste lisible si le processus est tué avant la fin), et
    run_tests échoue après les tests :
      ERROR: PLUNIT-ECHEC-SAUT <fichier> <groupe ou test> : condition <but> fausse ; donnée manquante : <ce qui manque>
    Un saut sans règle est un échec aussi. Un saut hors contrôle (graine facultative, chaîne sur extraits…) est annoncé :
      PLUNIT-SAUT-HORS-CONTROLE <fichier> <groupe ou test> : <raison>
    Variable absente ou « 0 » : rien ne change. Toute autre valeur est une erreur.  */
:- module(plunit_sauts, [installer_plunit_sauts/0]).
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- use_module(library(option)).
:- use_module(library(aggregate)).
:- use_module('../outils/ci/regles_sauts').

% saut_exige(Fichier, Element, But, Manque) : les échecs nommés du mode « données exigées », déjà écrits
:- dynamic saut_exige/4, mode_exige/0.

:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.

% plunit n'annonce une condition en erreur que par ce message : condition/3 échoue ensuite comme pour une condition fausse
user:message_hook(plunit(Message), _, _) :-
    compound(Message),
    Message =.. [error, condition, _Contexte | Reste],
    last(Reste, Resultat),
    nb_setval(plunit_sauts_erreur, erreur(Resultat)),
    fail.

exiger(P) :-
    ( predicate_property(plunit:P, defined) -> true ; existence_error(predicat_interne_de_plunit, P) ).

installer_plunit_sauts :-
    exiger(condition(_, _, _)),
    exiger(capture_output(_, _)),
    wrap_predicate(plunit:condition(_Module, Contexte, Options), plunit_sauts, W1,
                   plunit_sauts:condition_notee(W1, Contexte, Options)),
    wrap_predicate(plunit:capture_output(But, Sortie), plunit_sauts, W2,
                   ( W2, plunit_sauts:noter(But, Sortie) )),
    installer_donnees_exigees.

installer_donnees_exigees :-
    retractall(mode_exige),
    (   donnees_exigees
    ->  exiger(run_tests(_, _)),
        exiger(current_unit(_, _, _, _)),
        assertz(mode_exige),
        flag(plunit_sauts_profondeur, _, 0),
        wrap_predicate(plunit:run_tests(_, _), plunit_sauts_exige, W, plunit_sauts:jouer_exige(W))
    ;   true ).

donnees_exigees :-
    getenv('OEDIPAMAAS_EXIGER_DONNEES', V),
    (   V == '0' -> fail
    ;   V == '1' -> exiger_la_base
    ;   domain_error(oedipamaas_exiger_donnees_0_ou_1, V) ).

exiger_la_base :-
    (   getenv('OEDIPAMAAS_BASE', B), B \== '' -> true ; existence_error(variable_d_environnement, 'OEDIPAMAAS_BASE') ),
    (   exists_directory(B) -> true ; existence_error(directory, B) ).

% run_tests s'appelle lui-même (run_tests/1 puis /2) : le bilan n'est écrit qu'au retour du premier appel, qui échoue s'il reste un
% saut exigé
jouer_exige(Enveloppee) :-
    flag(plunit_sauts_profondeur, P, P + 1),
    ( P =:= 0 -> retractall(saut_exige(_, _, _, _)) ; true ),
    ( catch(Enveloppee, E, true) -> Reussi = true ; Reussi = false ),
    flag(plunit_sauts_profondeur, _, P),
    ( P =:= 0 -> bilan_exige(N) ; N = 0 ),
    ( nonvar(E) -> throw(E) ; true ),
    Reussi == true,
    N =:= 0.

bilan_exige(N) :-
    aggregate_all(count, saut_exige(_, _, _, _), N),
    (   N > 0 -> format(user_error, "ERROR: PLUNIT-ECHEC-SAUT : ~d saut(s) en mode données exigées~n", [N]) ; true ).

% un même saut (groupe ou test, but) n'est écrit et compté qu'une fois
echec_saut(F, El, C, M) :-
    (   saut_exige(F, El, C, _) -> true
    ;   assertz(saut_exige(F, El, C, M)),
        format(user_error, "ERROR: PLUNIT-ECHEC-SAUT ~w ~w : condition ~s fausse ; donnée manquante : ~s~n", [F, El, C, M])
    ).

% en mode « données exigées », classer le saut : échec nommé, ou annonce d'un saut hors contrôle (ne doit jamais échouer)
exiger_saut(Erreur, Contexte, Cond0) :-
    (   mode_exige
    ->  element_du_contexte(Contexte, Groupe, Element),
        fichier_du_groupe(Groupe, Fichier),
        strip_module(Cond0, _, Cond),
        copy_term(Cond, Fige), numbervars(Fige, 0, _, [singletons(false)]),
        format(string(Texte), "~W", [Fige, [quoted(true), numbervars(true), max_depth(6)]]),
        (   Erreur == aucune
        ->  findall(Cl-Es, ( regle_saut(Fichier, Motif, Cl, Es), subsumes_term(Motif, Fige) ), Regles),
            classer(Regles, Fichier, Element, Texte)
        ;   % plunit sort avec 0 sur une condition en erreur : en mode exigé, c'est un échec aussi
            echec_saut(Fichier, Element, Texte, "condition en erreur (PLUNIT-ERREUR ci-dessus)") )
    ;   true ).

classer([hors(Raison)-_], Fichier, Element, _) :- !,
    format(user_error, "PLUNIT-SAUT-HORS-CONTROLE ~w ~w : ~w~n", [Fichier, Element, Raison]).
classer([donnees-Es], Fichier, Element, Texte) :- !,
    exigences_manquantes(Es, Ms),
    (   Ms \== []
    ->  atomics_to_string(Ms, " ; ", Manque)
    ;   findall(T, ( member(autre(T), Es) ; member(non_nomme(T), Es) ), Ts), Ts \== []
    ->  atomics_to_string(Ts, " ; ", T0), format(string(Manque), "non vérifiée ici : ~s", [T0])
    ;   levee_en_texte(donnees, Es, Levee),
        format(string(Manque), "aucune absence constatée (exigé : ~s) : donnée invalide ou exigence non répertoriée", [Levee])
    ),
    echec_saut(Fichier, Element, Texte, Manque).
classer(Regles, Fichier, Element, Texte) :-
    length(Regles, N),
    format(string(Manque), "inconnue : ~d règle pour ce saut dans outils/ci/regles_sauts.pl (il en faut une)", [N]),
    echec_saut(Fichier, Element, Texte, Manque).

element_du_contexte(unit(G), G, G) :- !.
element_du_contexte(test(G, Nom, _), G, G:Nom) :- !.
element_du_contexte(Autre, Autre, Autre).

% le fichier qui a écrit le groupe ; « ? » s'il est introuvable (le saut n'a alors pas de règle, donc il échoue)
fichier_du_groupe(Groupe, Fichier) :-
    (   plunit:current_unit(Groupe, Module, _, _),
        source_file(Module:'unit body'(_, _), Chemin)
    ->  file_base_name(Chemin, Fichier)
    ;   Fichier = '?' ).

condition_notee(Enveloppee, Contexte, Options) :-
    nb_setval(plunit_sauts_sortie, ""),
    nb_setval(plunit_sauts_erreur, aucune),
    (   call(Enveloppee)
    ->  true
    ;   option(condition(Cond), Options),
        nb_getval(plunit_sauts_erreur, Erreur),
        noter_refus(Erreur, Contexte, Cond),
        exiger_saut(Erreur, Contexte, Cond),
        fail
    ).

noter_refus(erreur(Resultat), Contexte, Cond) :-
    format(user_error, "PLUNIT-ERREUR ~w : condition ~W en erreur (et non fausse) : ~W~n",
           [Contexte, Cond, [quoted(true), max_depth(6)], Resultat, [quoted(true), max_depth(8)]]).
noter_refus(aucune, Contexte, Cond) :-
    nb_getval(plunit_sauts_sortie, Ecrit0),
    sur_une_ligne(Ecrit0, Ecrit),
    ( Ecrit == "" -> Suite = "" ; format(string(Suite), " : ~s", [Ecrit]) ),
    format(user_error, "PLUNIT-SAUT ~w : condition ~W fausse~s~n",
           [Contexte, Cond, [quoted(true), max_depth(6)], Suite]).

% la sortie capturée : Messages-Texte (Texte non lié quand rien n'est capturé, output(always) : elle est déjà sur user_error)
noter(But0, _-Texte) :-
    string(Texte),
    !,
    strip_module(But0, _, But),
    (   compound(But), compound_name_arguments(But, run_test_6, [Groupe, Nom|_])
    ->  sur_une_ligne(Texte, L),
        (   parle_d_un_saut(L)
        ->  format(user_error, "PLUNIT-MESSAGE ~w:~w : ~s~n", [Groupe, Nom, L])
        ;   true
        )
    ;   nb_setval(plunit_sauts_sortie, Texte)
    ).
noter(_, _).

parle_d_un_saut(L) :-
    string_lower(L, Min),
    member(Mot, ["sauté", "saute :", "saute:", " saute ("]),
    sub_string(Min, _, _, _, Mot),
    !.

sur_une_ligne(Texte, Ligne) :-
    split_string(Texte, "\n", " \t\r", Parts0),
    exclude_vides(Parts0, Parts),
    atomics_to_string(Parts, " | ", Ligne).
exclude_vides([], []).
exclude_vides([""|Ps], Qs) :- !, exclude_vides(Ps, Qs).
exclude_vides([P|Ps], [P|Qs]) :- exclude_vides(Ps, Qs).
