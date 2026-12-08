:- encoding(utf8).
/*  Génère t_vues_03.pl : les vues 0.3 des cas de t_gen03.pl, calculées par le moteur 0.3.
    À lancer dans un ARBRE 0.3 (le dernier commit avant NOYAU 0.4 : 103990d ; par exemple `git worktree add /tmp/arbre03 103990d`) :
        OEDIPAMAAS_RACINE_03=/tmp/arbre03 [OEDIPAMAAS_GRAINE_NOYAU04=20261206] [OEDIPAMAAS_CAS_NOYAU04=60] \
            swipl -q tests/plunit/donnees_noyau04/t_generer_vues_03.pl > tests/plunit/donnees_noyau04/t_vues_03.pl
    Les cas dépendent de la graine ; le test (propriété (i)) lit les cas ET les vues dans t_vues_03.pl.  */
:- use_module(library(random)).
:- use_module(library(lists)).
:- initialization(main, main).

main :-
    ( getenv('OEDIPAMAAS_RACINE_03', R) -> true ; R = '../../..' ),
    atomic_list_concat([R, '/oedipamaas/socle/satisfaction'], F), use_module(F),
    source_file(main, Src), file_directory_name(Src, Dir), atomic_list_concat([Dir, '/t_gen03'], Gen), use_module(Gen),
    ( getenv('OEDIPAMAAS_GRAINE_NOYAU04', A), atom_number(A, S0) -> S = S0 ; S = 20261206 ),
    ( getenv('OEDIPAMAAS_CAS_NOYAU04', B), atom_number(B, N0) -> N = N0 ; N = 60 ),
    format("% t_vues_03.pl : les cas de t_gen03.pl et leur vue 0.3 (moteur 0.3 ; graine ~w ; ~w cas). Généré par t_generer_vues_03.pl.~n", [S, N]),
    format(":- encoding(utf8).~n:- discontiguous cas03/5.~n"),
    set_random(seed(S)),
    forall(between(1, N, I),
           (   cas03_aleatoire(Faits03, c(Fs, Q)),
               atom_concat(k03_gen_, I, M), t_gen03:k03_module(M, essai_03, Faits03), t_gen03:graphe_03(Fs, G),
               catch(satisfaction:solutions_classees(M, G, Q, V), E, ( print_message(error, E), fail ))
           ->  portray_clause(cas03(I, Faits03, Fs, Q, V))
           ;   true )).
