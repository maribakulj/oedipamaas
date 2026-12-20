/*  La commande du canal A⁻ des sujets déclarés (docs/CANAL_SUJETS.md ; mise en œuvre : § 9).
        swipl oedipamaas/sujets/commande_sujets.pl --entree ENTREE.jsonl --sortie SORTIE.jsonl --table DOSSIER_TABLE
    ENTREE : les lignes JSONL de la commande de figure (docs/INTEGRATION_NOYAU.md, § 3) ; SORTIE.jsonl : une ligne par document ;
    SORTIE.manifeste.json (le chemin de SORTIE plus « .manifeste.json ») : comptes par statut et empreintes. DOSSIER_TABLE : table_sujets.pl + table_sujets.manifeste.json
    (construire_table.pl) ; pas de table par défaut (pas de repli : sans table, la commande refuse).
    C'est un processus distinct de la commande de figure : il ne charge aucun module de oedipamaas/socle/ (S1).
    Code de sortie : 0 ; 2 pour une option manquante ou inconnue, une entrée fautive, une table absente ou incohérente, une ligne de
    sortie non conforme (rien n'est alors laissé à la place de SORTIE.jsonl), une sortie (ou son manifeste) qui est un des fichiers d'entrée,
    la table comprise (§ 7 ter, D8). */
:- initialization(main, main).
:- use_module(canal_sujets).
:- use_module(commun).
:- use_module(library(lists)).

main :-
    current_prolog_flag(argv, Argv),
    (   Argv == ['--aide'] -> aide
    ;   catch(run(Argv), E, ( signaler(E), halt(2) )) -> true
    ;   format(user_error, "échec interne du canal (un prédicat a échoué : aucun repli)~n", []), halt(2)
    ),
    halt(0).

aide :-
    format("swipl oedipamaas/sujets/commande_sujets.pl --entree ENTREE.jsonl --sortie SORTIE.jsonl --table DOSSIER_TABLE~n").

run(Argv) :-
    lire_options(Argv, [entree, sortie, table], Opts),
    forall(member(K, [entree, sortie, table]),
           ( T =.. [K, _], ( memberchk(T, Opts) -> true
                           ; throw(error(existence_error(option, K), context(main/0, 'option obligatoire (--entree, --sortie, --table)'))) ) )),
    memberchk(entree(E), Opts), memberchk(sortie(S), Opts), memberchk(table(T0), Opts),
    traiter_lot(E, S, T0).

signaler(error(entree_sujets(N, Code, Champ), Msg)) :- !,
    format(user_error, "entrée refusée, ligne ~w : ~w (champ ~w) : ~w~n", [N, Code, Champ, Msg]).
signaler(E) :- print_message(error, E).
