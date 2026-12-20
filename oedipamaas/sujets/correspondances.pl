/*  L'outil des correspondances entre la sortie de figure et la sortie de sujets (docs/CANAL_SUJETS.md, § 7).
        swipl oedipamaas/sujets/correspondances.pl --figure FIGURE.jsonl --sujets SUJETS.jsonl --sortie CORRESPONDANCES.jsonl
    Lit les deux fichiers sans les modifier ; écrit CORRESPONDANCES et CORRESPONDANCES.manifeste.json (le chemin donné plus « .manifeste.json »). Voir
    calcul_correspondances.pl. Code de sortie 0 ; 2 pour une option manquante, un lot qui n'est pas le même (aucun document en commun : § 7 ter, D7), une ligne non conforme,
    une sortie (ou son manifeste) qui est un des fichiers d'entrée (D8) : rien n'est alors écrit. */
:- initialization(main, main).
:- use_module(calcul_correspondances).
:- use_module(commun).
:- use_module(library(lists)).

main :-
    current_prolog_flag(argv, Argv),
    (   catch(run(Argv), E, ( print_message(error, E), halt(2) )) -> true
    ;   format(user_error, "échec interne des correspondances (un prédicat a échoué : aucun repli)~n", []), halt(2)
    ),
    halt(0).

run(Argv) :-
    lire_options(Argv, [figure, sujets, sortie], Opts),
    forall(member(K, [figure, sujets, sortie]),
           ( T =.. [K, _], ( memberchk(T, Opts) -> true
                           ; throw(error(existence_error(option, K), context(main/0, 'option obligatoire (--figure, --sujets, --sortie)'))) ) )),
    memberchk(figure(F), Opts), memberchk(sujets(S), Opts), memberchk(sortie(O), Opts),
    calculer_correspondances(F, S, O).
