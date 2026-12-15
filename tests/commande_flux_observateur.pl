:- encoding(utf8).
/*  L'observateur d'écriture de la commande publique (aide de tests/test_chaine_ci_flux.py ; spécification 1 (a) : « chaque document
    traité est écrit, sous la forme d'une ligne JSONL, AVANT que le document suivant ne soit traité »).

    Il lance la commande publique (oedipamaas:main/1, celle que lance oedipamaas/socle/commande.pl) avec les mêmes arguments, mais
    enveloppe le prédicat public du noyau qui traite UN document, codage:coder/5 (une fois par document valide, dans l'ordre ; plus, au chargement, un appel d'échauffement par langue, avant tout document) : à
    chaque appel, avant que le noyau ne commence le document, il relève, sur le disque, le nombre de lignes COMPLÈTES (terminées par un
    saut de ligne) de SORTIE.partiel (où la commande écrit et vide chaque ligne pendant le lot : S n'apparaît, par renommage, qu'à la fin
    normale) et l'état de SORTIE elle-même, et l'ajoute au journal (une ligne « N M » par appel : N lignes complètes dans SORTIE.partiel,
    0 si le fichier n'existe pas ; M lignes complètes dans SORTIE, -1 si SORTIE n'existe pas ; -1 -1 sans --sortie).

        swipl tests/commande_flux_observateur.pl -- ARGUMENTS_DE_LA_COMMANDE
        variable : OEDIPAMAAS_FLUX_JOURNAL = le fichier du journal (obligatoire)

    L'observateur ne dépend pas de la manière dont la commande organise son travail (lot, flux) : il ne regarde que le fichier de sortie,
    au moment où chaque document valide commence son calcul. Il ne modifie ni l'entrée ni la sortie de la commande.  */
:- use_module('../oedipamaas/socle/oedipamaas', []).
:- use_module('../oedipamaas/socle/codage', []).
:- use_module(library(prolog_wrap)).
:- use_module(library(readutil)).

:- initialization(principal, main).

principal :-
    current_prolog_flag(argv, Argv),
    (   getenv('OEDIPAMAAS_FLUX_JOURNAL', Journal) -> true
    ;   format(user_error, "observateur : OEDIPAMAAS_FLUX_JOURNAL est requis~n", []), halt(3) ),
    (   append(_, ['--sortie', Sortie|_], Argv) -> true ; Sortie = aucune ),
    open(Journal, write, J0), close(J0),                                % le journal est créé, vide
    wrap_predicate(codage:coder(_, _, _, _, _), observateur, W, ( observer(Sortie, Journal), W )),
    oedipamaas:main(Argv).

observer(Sortie, Journal) :-
    (   Sortie == aucune -> N = -1, M = -1
    ;   atom_concat(Sortie, '.partiel', Partiel),
        lignes_completes(Partiel, N),
        (   exists_file(Sortie) -> lignes_completes(Sortie, M) ; M = -1 )
    ),
    setup_call_cleanup(open(Journal, append, J), format(J, "~d ~d~n", [N, M]), close(J)).

lignes_completes(F, N) :-
    (   exists_file(F)
    ->  setup_call_cleanup(open(F, read, S, [type(binary)]), compter(S, 0, N), close(S))
    ;   N = 0
    ).
compter(S, N0, N) :-
    get_byte(S, B),
    (   B == -1 -> N = N0
    ;   B =:= 10 -> N1 is N0 + 1, compter(S, N1, N)
    ;   compter(S, N0, N)
    ).
