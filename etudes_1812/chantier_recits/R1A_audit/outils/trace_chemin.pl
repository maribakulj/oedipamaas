/* Trace des modules chargés par la commande publique (sonde d'audit, hors dépôt).
   swipl trace_chemin.pl SRC SORTIE -- ARGUMENTS DE LA COMMANDE
   Charge SRC/oedipamaas/socle/oedipamaas.pl exactement comme commande.pl, puis, à l'arrêt, écrit dans SORTIE la liste
   des fichiers source chargés (source_file/1) et des modules (module_property file). */
:- initialization(main, main).
main :-
    current_prolog_flag(argv, [Src, Sortie, '--'|Argv]),
    atom_concat(Src, '/oedipamaas/socle/oedipamaas.pl', F),
    use_module(F),
    at_halt(ecrire(Sortie)),
    oedipamaas:main(Argv).
ecrire(Sortie) :-
    setup_call_cleanup(open(Sortie, write, S),
        forall(( source_file(X), \+ sub_atom(X, 0, _, _, '/usr/') ), format(S, "~w~n", [X])),
        close(S)).
