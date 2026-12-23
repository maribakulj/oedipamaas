:- encoding(utf8).
/*  Le chargeur de K rend les termes de la base de travail du contrôle INV-C3 (module valider_db) dès la fin du contrôle
    (docs/mesures/OPTIMISATION_PISTES_2212.md, P3). L'index auxiliaire hyper_ab (les hyperonymies lues, quelques Mo) reste.
    Les refus INV-C3 au chargement, avant et après la libération, sont contrôlés par l'unité p3_chargement_de_k de
    test_optim_conformite.pl.
    K construit par construire.pl à partir de tests/donnees_ci/ (extraits du dépôt) ; aucune lecture de /home/user/donnees. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/k/valider', []).
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/lire_k').

racine(R) :- source_file(connaissances_k:charger(_), F), file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).

construire_k(Sortie) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    process_create(path(swipl), [P, '--config', 'oedipamaas/k/configs/ci.pl', '--sortie', Sortie],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(construction_de_k_en_echec(Statut, Out, Err), _)) ).

:- dynamic k_construit/1.
un_k(K) :-
    (   k_construit(K) -> true
    ;   tmp_file(k_liberation, Tmp), make_directory_path(Tmp), directory_file_path(Tmp, k, K),
        construire_k(K), assertz(k_construit(K)),
        at_halt(catch(delete_directory_and_contents(Tmp), _, true))
    ).

% les clauses restantes des foncteurs du schéma k dans la base de travail
restes(Restes) :-
    findall(F/A-N, ( format_k:schema(k, F/A, _), functor(H, F, A), current_predicate(valider_db:F/A),
                     aggregate_all(count, valider_db:H, N), N > 0 ), Restes).

hyper_ab_attendu(Dossier, Attendu) :-
    directory_file_path(Dossier, 'k.pl', FK), lire_termes(FK, k, Ts),
    findall(A-B-R, member(relation(R, hyperonymie, [A, B], lecture, ressource_externe, _), Ts), Attendu).

:- begin_tests(liberation_valider_db).

test(les_termes_du_controle_sont_rendus_au_chargement, [setup(un_k(K))]) :-
    % avant le chargement, le même contrôle remplit la base : le test porte bien sur des clauses présentes
    directory_file_path(K, 'k.pl', FK), lire_termes(FK, k, Ts),
    valider:charger_db(Ts), restes(Avant), assertion(Avant \== []), valider:liberer_db,
    connaissances_k:charger(K),
    restes(Apres), assertion(Apres == []),
    findall(A-B-R, valider_db:hyper_ab(A, B, R), H), hyper_ab_attendu(K, He), assertion(He \== []), assertion(H == He),
    aggregate_all(count, connaissances_k:n_inclus(_, _, _, _), NI), assertion(NI > 0),
    connaissances_k:charger(K), restes(Apres2), assertion(Apres2 == []).

:- end_tests(liberation_valider_db).
