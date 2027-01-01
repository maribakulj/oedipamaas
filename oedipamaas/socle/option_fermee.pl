/*  Le contrôle d'une option à valeurs fermées, dont l'erreur ne dépend pas de la version de SWI-Prolog.

    Pourquoi. must_be(oneof(Valeurs), V) lève type_error(oneof(Valeurs), V) en 11.0.x et domain_error(oneof(Valeurs), V) en 11.1.x.
    L'erreur que le moteur documente et que ses tests attendent est la première : elle est levée ici, par nous.  */
:- module(option_fermee, [ parmi/2 ]).       % +Valeurs, @V
:- encoding(utf8).
:- use_module(library(error)).
:- use_module(library(lists)).

% parmi(+Valeurs, @V) : V est l'une des Valeurs ; sinon instantiation_error (V non instanciée) ou type_error(oneof(Valeurs), V),
% comme must_be(oneof(Valeurs), V) de SWI-Prolog 11.0.x.
parmi(Valeurs, V) :-
    must_be(list(ground), Valeurs),
    (   \+ ground(V) -> instantiation_error(V)
    ;   memberchk(V, Valeurs) -> true
    ;   type_error(oneof(Valeurs), V)
    ).
