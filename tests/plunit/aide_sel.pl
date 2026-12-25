:- encoding(utf8).
/*  Aide des tests des outils SEL (outils/sel/preparer_contexte.pl, classer_x7_67.pl) : écrire des ressources factices dans
    un dossier temporaire et lancer l'outil par sa commande publique. Aucune donnée réelle n'est lue.  */
:- module(aide_sel, [ dossier_neuf/1, ecrire_texte/3, ecrire_termes/3, ecrire_tsv/4, faux_udpipe/2, outil/2,
                      lancer_swipl/3, lire_termes_de/2, lire_tsv_de/2, graine/1 ]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(process)).
:- use_module(library(readutil)).

% la graine variable des générateurs : OEDIPAMAAS_GRAINE_SEL (7 par défaut), en plus de la graine fixée 20261225
graine(G) :- G = 20261225.
graine(G) :-
    ( getenv('OEDIPAMAAS_GRAINE_SEL', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 7 ).

dossier_neuf(D) :-
    tmp_file(sel, D), make_directory(D).

ecrire_texte(Dossier, Relatif, Texte) :-
    directory_file_path(Dossier, Relatif, F),
    file_directory_name(F, Parent), make_directory_path(Parent),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

ecrire_termes(Dossier, Relatif, Termes) :-
    with_output_to(string(T), forall(member(X, Termes), ( write_term(X, [quoted(true), dotlists(false)]), write(' .\n') ))),
    ecrire_texte(Dossier, Relatif, T).

ecrire_tsv(Dossier, Relatif, Entete, Lignes) :-
    maplist([L, S]>>atomic_list_concat(L, '\t', S), [Entete|Lignes], Ls),
    atomic_list_concat(Ls, '\n', T0), atom_concat(T0, '\n', T),
    ecrire_texte(Dossier, Relatif, T).

ici(D) :- source_file(aide_sel:ici(_), F), !, file_directory_name(F, D).

% l'exécutable qui remplace UDPipe : un lanceur de faux_udpipe.pl
faux_udpipe(Dossier, Chemin) :-
    ici(Ici), directory_file_path(Ici, 'faux_udpipe.pl', Script),
    current_prolog_flag(executable, Swipl),
    format(atom(T), "#!/bin/sh\nexec '~w' '~w' \"$@\"\n", [Swipl, Script]),
    ecrire_texte(Dossier, 'faux_udpipe.sh', T),
    directory_file_path(Dossier, 'faux_udpipe.sh', Chemin),
    process_create(path(chmod), ['+x', Chemin], []).

outil(Nom, Chemin) :-
    ici(Ici), atomic_list_concat([Ici, '/../../outils/sel/', Nom], C0),
    absolute_file_name(C0, Chemin, [access(read)]).

% lancer_swipl(+Arguments, -Code, -Erreurs)
lancer_swipl(Args, Code, Erreurs) :-
    current_prolog_flag(executable, Swipl),
    setup_call_cleanup(
        process_create(Swipl, Args, [stdout(null), stderr(pipe(E)), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
        read_string(E, _, Erreurs),
        close(E)),
    process_wait(P, exit(Code)).

lire_termes_de(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)).
lire(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire(S, R) ).

% lire_tsv_de(+Fichier, -Lignes) : chaque ligne (sans l'en-tête) en liste d'atomes
lire_tsv_de(F, Lignes) :-
    read_file_to_string(F, T, [encoding(utf8)]),
    split_string(T, "\n", "", Ls0), exclude(==(""), Ls0, [_|Ls]),
    maplist([L, As]>>( split_string(L, "\t", "", Cs), maplist([C, A]>>atom_string(A, C), Cs, As) ), Ls, Lignes).
