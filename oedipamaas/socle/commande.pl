/*  Point d'entrée de la commande publique (socle/oedipamaas.pl, main/1) :
    swipl oedipamaas/socle/commande.pl --base BASE --entree ENTREE.jsonl --sortie SORTIE.jsonl
    swipl oedipamaas/socle/commande.pl --aide
    Par défaut, le lecteur C7 puis le noyau (protocole JSON/JSONL 1.0, docs/INTEGRATION_NOYAU.md, § 3) ;
    --raisonneur historique-t1t2 : la baseline historique (T1/T2).
    Facultatif : OEDIPAMAAS_MESURE_ETAPES=1 mesure le coût par étape (lecteur, noyau, sélection) dans un fichier à part, sans changer la
    sortie (socle/mesure_etapes.pl, docs/MESURE_ETAPES.md) ; absente, le module de mesure n'est pas chargé. */
:- use_module(oedipamaas).
:- initialization(main, main).
:- dynamic dossier_de_la_commande/1.
:- prolog_load_context(directory, D), asserta(dossier_de_la_commande(D)).
main :-
    current_prolog_flag(argv, Argv),
    (   mesure_demandee -> mesure_etapes_activer ; true ),
    oedipamaas:main(Argv).

% l'option de mesure par étape : sans elle, rien de plus n'est chargé ni posé
mesure_demandee :-
    (   current_prolog_flag(oedipamaas_mesure_etapes, true) -> true
    ;   getenv('OEDIPAMAAS_MESURE_ETAPES', V0), downcase_atom(V0, V),
        \+ memberchk(V, ['', '0', non, no, false, off, faux, n])
    ).
mesure_etapes_activer :-
    dossier_de_la_commande(D), directory_file_path(D, mesure_etapes, F),
    use_module(F), mesure_etapes:activer.
