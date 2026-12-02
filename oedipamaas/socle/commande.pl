/*  Point d'entrée de la commande publique (socle/oedipamaas.pl, main/1) :
    swipl oedipamaas/socle/commande.pl --base BASE --entree ENTREE.jsonl --sortie SORTIE.jsonl
    swipl oedipamaas/socle/commande.pl --aide
    Par défaut, le lecteur C7 puis le noyau (protocole JSON/JSONL 1.0, docs/INTEGRATION_NOYAU.md, § 3) ;
    --raisonneur historique-t1t2 : la baseline historique (T1/T2). */
:- use_module(oedipamaas).
:- initialization(main, main).
main :- current_prolog_flag(argv, Argv), oedipamaas:main(Argv).
