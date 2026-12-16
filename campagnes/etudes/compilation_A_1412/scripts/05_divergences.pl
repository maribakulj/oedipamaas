/*  Étude A, point 3 : divergences entre l'anglais et le français pour une même notation. Prolog.

        swipl scripts/05_divergences.pl par_notation.tsv SORTIE_DOSSIER

    Écrit : divergences_raisons.csv (pour les notations compilee dans une langue et non dans l'autre : les raisons de l'autre langue),
            divergences_exemples.md (6 exemples par catégorie, ordre sha256 de GRAINE|catégorie|N).
    Une notation est comparée quand elle a une ligne dans les deux langues (40 679 notations) ; les formes sont comparées quand elle est
    compilee dans les deux (6 489).
*/
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(sha)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).

:- dynamic row/12.
graine('oedipamaas-compilation-A-20261214').

main :-
    current_prolog_flag(argv, [Tsv, Out]),
    make_directory_path(Out), charger(Tsv),
    directory_file_path(Out, 'divergences_raisons.csv', P1), open(P1, write, S1, [encoding(utf8)]), raisons(S1), close(S1),
    directory_file_path(Out, 'divergences_exemples.md', P2), open(P2, write, S2, [encoding(utf8)]), exemples(S2), close(S2).

charger(F) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), ( read_line_to_string(S, _), lire(S) ), close(S)).
lire(S) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   split_string(Ln, "\t", "", [N0, L0, _, _, T, St, _, Top, NA0, _, Pr, Re, Ra, Fd, _, _, Brut, Su|_]),
        atom_string(N, N0), atom_string(L, L0), atom_string(Ta, T), atom_string(Sta, St), atom_string(Topa, Top), number_string(NA, NA0),
        split_string(Ra, ",", "", Ra0), maplist([X, Y]>>atom_string(Y, X), Ra0, Raa),
        atom_string(Pra, Pr), atom_string(Rea, Re), split_string(Fd, ",", "", _),
        assertz(row(N, L, Ta, Sta, Topa, NA, Pra, Rea, Raa, Brut, Su, _)), fail
    ).

raisons(S) :-
    format(S, "cellule;langue_des_raisons;raison;n~n", []),
    forall(( member(Lc-Lp, [en-fr, fr-en]) ),
           (   aggregate_all(count, ( row(N, Lc, _, compilee, _, _, _, _, _, _, _, _), row(N, Lp, _, partielle, _, _, _, _, _, _, _, _) ), Tot),
               format(S, "~w_compilee+~w_partielle;~w;TOTAL;~d~n", [Lc, Lp, Lp, Tot]),
               findall(R, ( row(N, Lc, _, compilee, _, _, _, _, _, _, _, _), row(N, Lp, _, partielle, _, _, _, _, Ra, _, _, _), member(R, Ra), R \== '-' ), Rs0),
               msort(Rs0, Rs), clumped(Rs, Cl),
               forall(member(R-C, Cl), format(S, "~w_compilee+~w_partielle;~w;~w;~d~n", [Lc, Lp, Lp, R, C])) )).

% --- Exemples ------------------------------------------------------------------------------------------------------------------------
categorie(statut_en_compilee_fr_partielle, N) :- row(N, en, _, compilee, _, _, _, _, _, _, _, _), row(N, fr, _, partielle, _, _, _, _, _, _, _, _).
categorie(statut_fr_compilee_en_partielle, N) :- row(N, fr, _, compilee, _, _, _, _, _, _, _, _), row(N, en, _, partielle, _, _, _, _, _, _, _, _).
categorie(connecteur_et_vs_ou, N) :- deux_compilees(N, Te, Tf, _, _), msort([Te, Tf], [et, ou]).
categorie(connecteur_atome_vs_et, N) :- deux_compilees(N, Te, Tf, _, _), msort([Te, Tf], [atome, et]).
categorie(connecteur_atome_vs_ou, N) :- deux_compilees(N, Te, Tf, _, _), msort([Te, Tf], [atome, ou]).
categorie(relation_dans_une_langue_seulement, N) :- deux_compilees(N, _, _, Pe, Pf), ( sub_atom(Pe, _, _, _, relation), \+ sub_atom(Pf, _, _, _, relation) ; sub_atom(Pf, _, _, _, relation), \+ sub_atom(Pe, _, _, _, relation) ).
categorie(type_de_libelle_different, N) :- row(N, en, Te, compilee, _, _, _, _, _, _, _, _), row(N, fr, Tf, compilee, _, _, _, _, _, _, _, _), Te \== Tf.
categorie(nombre_d_atomes_different_de_plus_de_2, N) :- row(N, en, _, compilee, _, Ae, _, _, _, _, _, _), row(N, fr, _, compilee, _, Af, _, _, _, _, _, _), abs(Ae - Af) > 2.
deux_compilees(N, Te, Tf, Pe, Pf) :- row(N, en, _, compilee, Te, _, Pe, _, _, _, _, _), row(N, fr, _, compilee, Tf, _, Pf, _, _, _, _, _).

exemples(S) :-
    format(S, "# Divergences en/fr : exemples (6 par catégorie, ordre sha256)~n~n", []),
    findall(C, clause(categorie(C, _), _), Cs0), sort(Cs0, Cs),
    forall(member(C, Cs),
           (   findall(O-N, ( categorie_goal(C, N), graine(G), atomic_list_concat([G, '|', C, '|', N], X), sha_hash(X, H, [algorithm(sha256)]), hash_atom(H, O) ), Ps0),
               sort(Ps0, Ps), pairs_values(Ps, Ns), length(Ns, Nb), length(Es, 6), ( append(Es, _, Ns) -> true ; Es = Ns ),
               format(S, "## ~w : ~d notations~n~n", [C, Nb]),
               forall(member(N, Es), exemple(S, N)) )).
categorie_goal(C, N) :- categorie(C, N).
exemple(S, N) :-
    format(S, "- **~w**~n", [N]),
    forall(( member(L, [en, fr]), row(N, L, T, St, Top, NA, _, _, Ra, Brut, Su, _) ),
           (   atomic_list_concat(Ra, ',', Raj),
               format(S, "  - ~w : `~w` ; type ~w, statut ~w, ~w (~d atomes), raisons ~w~n    - requête : `~w`~n", [L, Brut, T, St, Top, NA, Raj, Su]) )).
