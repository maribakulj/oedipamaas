/*  Pilote de test (NOYAU 0.4, Q3) : la commande publique, inchangée, avec une échéance SIMULÉE de façon déterministe.

    swipl tests/pilote_delai_simule_q3.pl --base BASE --texte T --k DOSSIER --k-essai --diagnostic ...   (mêmes arguments que commande.pl)

    Le moteur n'a pas de point d'arrêt à une date donnée, et un délai réel qui tomberait entre deux solutions n'est pas
    reproductible. Ce pilote met donc l'échéance de chaque requête dans le passé juste après sa première solution certifiée
    sous hypothèses (une enveloppe de satisfaction:certifiable/5, appelé une fois par solution certifiée) : la requête a
    certifié une solution entière, puis le prochain appui examiné lève temps_depasse. Le délai du document (--delai-ms), lui,
    reste réel et lointain : la vérification des preuves trouvées avant l'interruption a lieu avant son échéance.
    Ce fichier ne sert qu'aux tests (tests/test_commande_noyau.py) ; la commande n'en dépend pas.  */
:- use_module('../oedipamaas/socle/oedipamaas').
:- use_module('../oedipamaas/socle/satisfaction', []).
:- initialization(main, main).

main :-
    wrap_predicate(satisfaction:certifiable(_, M, _, _, Cl), delai_simule_q3, W,
                   ( call(W),
                     (   nonvar(Cl), Cl = sous_hypotheses(_)
                     ->  get_time(T), Passee is T - 1.0, retractall(M:echeance(_)), assertz(M:echeance(Passee))
                     ;   true
                     ))),
    current_prolog_flag(argv, Argv), oedipamaas:main(Argv).
