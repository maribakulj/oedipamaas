/*  Témoin EXTERNE de test_autochargement_chaine_ci.pl (pas un test) : la commande publique, avec les mêmes arguments que
    socle/commande.pl, sans toucher au code du moteur.

    Variables d'environnement :
      ARBRE      racine du dépôt ;
      JOURNAL    fichier où chaque événement est écrit AVANT d'être traité, un terme par ligne :
                   auto(Ou, PI)     un autochargement de SWI-Prolog ('$autoload':verbose_autoload/2) ;
                   inconnu(Ou, PI)  un appel à un prédicat non défini, ou son sondage par predicate_property(_, defined)
                                    (user:exception/3) ;
                   compteur(N)      à la fin : autochargement:autochargements_sous_delai/1 du moteur, ou `absent` ;
                 Ou : sous_delai (nb_current(delai_actif, true)) ou hors_delai ;
      SONDE=1    contrôle de sensibilité : à chaque délai de document, un appel à un prédicat de bibliothèque qu'un module à part
                 (de base `system`) n'importe pas est fait sous ce délai.

    Ce fichier n'importe AUCUNE bibliothèque dans `user` (cela masquerait des autochargements du moteur) : prédicats système seulement. */
:- initialization(main, main).

:- multifile user:exception/3.
:- dynamic user:exception/3.

main :-
    getenv('ARBRE', A), atom_concat(A, '/oedipamaas/socle/oedipamaas', F), use_module(F),
    '$wrap_predicate'('$autoload':verbose_autoload(PI, _), temoin_auto, _, W, (user:noter_evenement(auto, PI), W)),
    assertz((user:exception(undefined_predicate, P, _) :- user:noter_evenement(inconnu, P), fail)),
    ( getenv('SONDE', '1') -> poser_la_sonde ; true ),
    at_halt(user:noter_le_compteur),
    current_prolog_flag(argv, Argv),
    oedipamaas:main(Argv).

noter_evenement(Genre, PI) :-
    ( nb_current(delai_actif, true) -> Ou = sous_delai ; Ou = hors_delai ),
    E =.. [Genre, Ou, PI],
    noter(E).

noter(E) :-
    getenv('JOURNAL', J),
    setup_call_cleanup(open(J, append, S), format(S, "~q.~n", [E]), close(S)).

noter_le_compteur :-
    (   current_predicate(autochargement:autochargements_sous_delai/1),
        autochargement:autochargements_sous_delai(N)
    ->  true
    ;   N = absent
    ),
    noter(compteur(N)).

% la sonde : call_with_time_limit/3 est le délai d'un document ; delai_actif est posé juste avant. Ce fichier est sous la racine du
% dépôt, donc parcouru par la résolution du moteur : le but de la sonde est construit à l'exécution, pour qu'elle ne le voie pas
poser_la_sonde :-
    set_module(temoin_sonde:base(system)),
    '$wrap_predicate'(time:call_with_time_limit(_, _, _), temoin_sonde, _, W, (user:sonder, W)).

sonder :-
    (   nb_current(delai_actif, true)
    ->  atom_concat(empty_, heap, Nom), But =.. [Nom, _], ignore(temoin_sonde:But)
    ;   true
    ).
