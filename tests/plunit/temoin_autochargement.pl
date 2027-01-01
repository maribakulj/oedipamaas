/*  Témoin de tests/plunit/test_autochargement_chaine_ci_rp.pl (ce n'est pas un test) : le point d'entrée de la commande publique
    (comme socle/commande.pl), plus un journal des autochargements de SWI-Prolog. Le code testé n'est pas modifié : l'enveloppe est posée
    de l'extérieur, sur '$autoload':verbose_autoload/2 (le point par où passe tout autochargement, avant qu'il soit fait).

    Variables : JOURNAL (obligatoire), le fichier où chaque autochargement est écrit, un terme par ligne : sous_delai(PI) pendant qu'un
    délai de document est actif, hors_delai(PI) sinon. SONDE=1 : au premier appel de assertions:valider/2 sous délai actif (le moteur
    valide les assertions de chaque document sous son délai), un prédicat de bibliothèque est appelé depuis un module qui ne l'importe
    pas (témoin de sensibilité : le journal doit le montrer).

    Ce script n'importe que library(prolog_wrap) : un import de plus dans `user` serait hérité par les modules du moteur et masquerait le
    défaut cherché.  */
:- use_module(library(prolog_wrap)).
:- initialization(main, main).
:- dynamic sondee/0.

main :-
    (   getenv('JOURNAL', J), J \== '' -> true ; throw(error(existence_error(variable_d_environnement, 'JOURNAL'), _)) ),
    racine_du_depot(Racine),
    atom_concat(Racine, '/oedipamaas/socle/oedipamaas', F), use_module(F),
    wrap_predicate('$autoload':verbose_autoload(PI, _), temoin, W, ( noter(J, PI), call(W) )),
    (   getenv('SONDE', '1')
    ->  (   predicate_property(assertions:valider(_, _), defined) -> true ; throw(error(existence_error(procedure, assertions:valider/2), _)) ),
        % le module de la sonde n'hérite que de `system` : aucun import de `user` ne peut lui fournir le prédicat
        set_module(sonde_autochargement:base(system)),
        wrap_predicate(assertions:valider(_, _), sonde, C, ( sonder, call(C) ))
    ;   true ),
    current_prolog_flag(argv, Argv), oedipamaas:main(Argv).

% la racine du dépôt : deux niveaux au-dessus de ce fichier (tests/plunit/)
racine_du_depot(Racine) :-
    source_file(racine_du_depot(_), Fichier),
    file_directory_name(Fichier, D1), file_directory_name(D1, D2), file_directory_name(D2, Racine).

noter(J, PI) :-
    ( nb_current(delai_actif, true) -> E = sous_delai(PI) ; E = hors_delai(PI) ),
    setup_call_cleanup(open(J, append, S, [encoding(utf8)]), format(S, "~q.~n", [E]), close(S)).

sonder :-
    (   nb_current(delai_actif, true), \+ sondee
    ->  assertz(sondee),
        % ce fichier est sous la racine du dépôt : la résolution des autochargements du moteur (avant le premier document) le
        % parcourt et résout tout appel écrit. Le but est donc construit à l'exécution (comme temoin_autochargement_delai.pl)
        atom_concat(max_, assoc, Nom), But =.. [Nom, t, _, _],
        ignore(sonde_autochargement:But)
    ;   true ).
