/*  P3 v0.3 : l'arbre de base (le code d'avant P3), matérialisé par « git archive » dans un dossier temporaire, pour les
    propriétés de conservativité (SPEC_P3_v03.md § 5.3, T2 ; § 4.2, I-T1). Le commit de base est 652be28d (main au
    départ du travail), ou OEDIPAMAAS_BASE_COMMIT_P3. Sans ce commit dans le dépôt (clone superficiel de la CI), les
    groupes qui en dépendent sont sautés avec un avertissement écrit ; rien d'autre n'est substitué.  */
:- module(arbre_de_base, [ commit_de_base/1, base_disponible/0, dossier_de_base/1, lancer_sur_la_base/4 ]).
:- encoding(utf8).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(lists)).

:- prolog_load_context(directory, D), directory_file_path(D, '../../..', R0),
   absolute_file_name(R0, R, [file_type(directory)]), asserta(racine(R)).
:- dynamic extrait/1.

commit_de_base(C) :- ( getenv('OEDIPAMAAS_BASE_COMMIT_P3', C) -> true ; C = '652be28d' ).

base_disponible :-
    racine(R), commit_de_base(C), atom_concat(C, '^{commit}', Obj),
    catch(( process_create(path(git), ['-C', R, 'cat-file', '-e', Obj], [stderr(null), stdout(null), process(P)]),
            process_wait(P, exit(0)) ), _, fail).

dossier_de_base(D) :- extrait(D), !.
dossier_de_base(D) :-
    racine(R), commit_de_base(C),
    tmp_file(p3v3_base, D), make_directory(D),
    directory_file_path(D, 'base.tar', Tar),
    format(atom(Sortie), "--output=~w", [Tar]),
    process_create(path(git), ['-C', R, archive, '--format=tar', Sortie, C, '--', 'oedipamaas',
                               'tests/plunit/adaptation_04.pl', 'tests/plunit/connaissances_essai.pl'], []),
    process_create(path(tar), ['-xf', Tar, '-C', D], []),
    delete_file(Tar),
    asserta(extrait(D)),
    at_halt(ignore(delete_directory_and_contents(D))).

% lancer_sur_la_base(+Script, +Entrees, +Args, -Sorties) : un processus swipl sur l'arbre de base ; les entrées et les
% sorties passent par des fichiers de termes
lancer_sur_la_base(Script, Entrees, Args, Sorties) :-
    dossier_de_base(D),
    tmp_file_stream(text, FE, SE), set_stream(SE, encoding(utf8)),
    forall(member(E, Entrees), format(SE, "~q.~n", [E])), close(SE),
    tmp_file_stream(text, FS, SS), close(SS),
    process_create(path(swipl), ['-g', main, '-t', halt, Script, '--', D, FE, FS|Args],
                   [environment(['LANG'='C.UTF-8']), stderr(std), process(P)]),
    process_wait(P, exit(Code)),
    ( Code == 0 -> true ; throw(error(base_en_echec(Code), lancer_sur_la_base/4)) ),
    setup_call_cleanup(open(FS, read, S, [encoding(utf8)]), lire_termes(S, Sorties), close(S)),
    delete_file(FE), delete_file(FS).
lire_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes(S, R) ).
