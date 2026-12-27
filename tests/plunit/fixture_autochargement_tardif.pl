/*  Fixture de test_autochargement_resolution.pl (pas un test) : chargée APRÈS le premier appel de resoudre_autochargements/0.  */
:- module(fixture_autochargement_tardif, []).
:- set_module(base(system)).
cas(S) :- empty_nb_set(S).
