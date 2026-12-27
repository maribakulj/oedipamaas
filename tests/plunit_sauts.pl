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
    n'existent plus (autre version de SWI-Prolog), installer_plunit_sauts/0 lève une erreur (swipl sort en échec), jamais un silence.  */
:- module(plunit_sauts, [installer_plunit_sauts/0]).
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- use_module(library(option)).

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
                   ( W2, plunit_sauts:noter(But, Sortie) )).

condition_notee(Enveloppee, Contexte, Options) :-
    nb_setval(plunit_sauts_sortie, ""),
    nb_setval(plunit_sauts_erreur, aucune),
    (   call(Enveloppee)
    ->  true
    ;   option(condition(Cond), Options),
        nb_getval(plunit_sauts_erreur, Erreur),
        noter_refus(Erreur, Contexte, Cond),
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
