:- encoding(utf8).
/*  Aide de test_coord_classes_spec.pl : la coordination des classes est une option désactivée par défaut
    (oedipamaas/socle/coordination_classes.pl) ; les tests de la règle s'exécutent avec elle. Charger ce fichier l'active, pour le
    processus (un fichier de tests, un processus), comme le fait --coordination-classes. Ce fichier n'est pas un fichier de tests.  */
:- module(activation_coord_classes, []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).

:- coordination_classes:activer_coordination_classes.
