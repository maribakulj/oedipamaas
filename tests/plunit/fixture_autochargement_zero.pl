/*  Fixture de test_autochargement_resolution.pl (pas un test) : chargée pendant le test de resoudre_autochargements/0.  */
:- module(fixture_autochargement_zero, []).
:- set_module(base(system)).
cas(H) :- list_to_heap([], H).
