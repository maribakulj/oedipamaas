/*  Témoin EXTERNE de test_autochargement_chaine_ci.pl (pas un test) : la commande publique, avec les mêmes arguments que
    socle/commande.pl, sans toucher au code du moteur.

    Variables d'environnement :
      ARBRE      racine du dépôt ;
      JOURNAL    fichier où chaque événement est écrit AVANT d'être traité, un terme par ligne :
                   auto(Ou, PI)     un autochargement de SWI-Prolog ('$autoload':verbose_autoload/2) ;
                   inconnu(Ou, PI)  un appel à un prédicat non défini, ou son sondage par predicate_property(_, defined)
                                    (user:exception/3) ;
                   resolution_faite au retour d'autochargement:resoudre_autochargements/0 (SPEC, S1 : avant le premier document) ;
                   ligne_ecrite(Pid, N)  à chaque ligne de sortie, avec le compteur interne du processus qui l'écrit (les fils du lot
                                    parallèle ne passent pas par les traitements de fin) ;
                   compteur(N)      à la fin : autochargement:autochargements_sous_delai/1 du moteur, ou `absent` ;
                   fin_du_lot(Pid)  à l'arrêt du processus de la commande (le pilote en parallèle) : le témoin a vu tout le lot ;
                 L'ordre du journal est celui des événements (ajouts en fin de fichier, les fils d'un fork compris).
                 Ou : sous_delai (nb_current(delai_actif, true)) ou hors_delai ;
      MODE=parallele   la commande publique du lot parallèle (socle/lot_parallele.pl, comme commande_parallele.pl) au lieu de la série ;
      SONDE=1    contrôle de sensibilité : à chaque délai de document, un appel à un prédicat de bibliothèque qu'un module à part
                 (de base `system`) n'importe pas est fait sous ce délai ;
      SONDE=apres  contrôle de sensibilité de A1' : le même genre d'appel, à l'écriture d'une ligne, donc après la résolution et hors
                 de tout délai.

    Ce fichier n'importe AUCUNE bibliothèque dans `user` (cela masquerait des autochargements du moteur) : prédicats système seulement. */
:- initialization(main, main).

:- multifile user:exception/3.
:- dynamic user:exception/3.

main :-
    getenv('ARBRE', A),
    ( getenv('MODE', parallele) -> Point = lot_parallele ; Point = oedipamaas ),
    atomic_list_concat([A, '/oedipamaas/socle/', Point], F), use_module(F),
    ( Point == oedipamaas -> true ; atom_concat(A, '/oedipamaas/socle/oedipamaas', F0), use_module(F0, []) ),
    '$wrap_predicate'('$autoload':verbose_autoload(PI, _), temoin_auto, _, W, (user:noter_evenement(auto, PI), W)),
    assertz((user:exception(undefined_predicate, P, _) :- user:noter_evenement(inconnu, P), fail)),
    % sans résolution (main 652be28), l'enveloppe ne se pose pas : le journal n'a pas de `resolution_faite`, et les tests le voient
    catch('$wrap_predicate'(autochargement:resoudre_autochargements, temoin_resolution, _, R, (R, user:noter(resolution_faite))),
          _, true),
    '$wrap_predicate'(oedipamaas:ecrire_ligne(_, _), temoin_ligne, _, E, (user:avant_la_ligne, E)),
    ( getenv('SONDE', '1') -> poser_la_sonde ; true ),
    at_halt(user:noter_la_fin),
    current_prolog_flag(argv, Argv),
    Point:main(Argv).

avant_la_ligne :-
    ( getenv('SONDE', apres) -> sonder_apres ; true ),
    current_prolog_flag(pid, P),
    compteur_du_moteur(N),
    noter(ligne_ecrite(P, N)).

% un prédicat de bibliothèque qu'un module à part n'importe pas : le but est construit à l'exécution (voir poser_la_sonde/0)
sonder_apres :-
    set_module(temoin_sonde_apres:base(system)),
    atom_concat(empty_, heap, Nom), But =.. [Nom, _], ignore(temoin_sonde_apres:But).

noter_evenement(Genre, PI) :-
    ( nb_current(delai_actif, true) -> Ou = sous_delai ; Ou = hors_delai ),
    E =.. [Genre, Ou, PI],
    noter(E).

noter(E) :-
    getenv('JOURNAL', J),
    setup_call_cleanup(open(J, append, S), format(S, "~q.~n", [E]), close(S)).

compteur_du_moteur(N) :-
    (   current_predicate(autochargement:autochargements_sous_delai/1),
        autochargement:autochargements_sous_delai(N)
    ->  true
    ;   N = absent
    ).

noter_la_fin :-
    current_prolog_flag(pid, P), noter(fin_du_lot(P)),
    compteur_du_moteur(N),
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
