/*  Point d'entrée du lot parallèle (socle/lot_parallele.pl, docs/LOT_PARALLELE.md) :
    swipl oedipamaas/socle/commande_parallele.pl --base BASE --entree ENTREE.jsonl --sortie SORTIE.jsonl [--fils N] [options]
    swipl oedipamaas/socle/commande_parallele.pl --aide
    La commande en série reste oedipamaas/socle/commande.pl, inchangée. Linux (fork) seulement. */
:- use_module(lot_parallele).
:- initialization(main, main).
main :-
    current_prolog_flag(argv, Argv),
    lot_parallele:main(Argv).
