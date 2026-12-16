/*  Étude A : croisements utilisés par l'inventaire des règles (comptes exacts, lignes compilee). Prolog.

        swipl scripts/06_croisements.pl par_notation.tsv SORTIE.csv

    Chaque ligne : une mesure nommée, la langue, un effectif.
*/
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).

:- dynamic row/9.

main :-
    current_prolog_flag(argv, [Tsv, Out]),
    charger(Tsv),
    setup_call_cleanup(open(Out, write, S, [encoding(utf8)]), mesures(S), close(S)).

charger(F) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), ( read_line_to_string(S, _), lire(S) ), close(S)).
lire(S) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   split_string(Ln, "\t", "", [N0, L0, _, _, T, St, _, Top, NA0, _, _, _, Ra, Fd, Pe|_]),
        atom_string(N, N0), atom_string(L, L0), atom_string(Ta, T), atom_string(Sta, St), atom_string(Topa, Top), number_string(NA, NA0),
        split_string(Fd, ",", "", Fl0), maplist([X, Y]>>atom_string(Y, X), Fl0, Fl),
        split_string(Ra, ",", "", Ra0), maplist([X, Y]>>atom_string(Y, X), Ra0, Raa),
        atom_string(Pea, Pe),
        assertz(row(N, L, Ta, Sta, Topa, NA, Fl, Raa, Pea)), fail
    ).

c(S, Nom, L, Goal) :- aggregate_all(count, Goal, C), format(S, "~w;~w;~d~n", [Nom, L, C]).

mesures(S) :-
    format(S, "mesure;langue;n~n", []),
    forall(member(L, [en, fr]),
           (   % (a) la coordination d'une CLASSE ou d'une SCÈNE compilee, par forme de tête de la requête
               forall(( member(T, [classe, scene]), member(F, [coord_et, coord_ou, virgule, point_virgule, coord_et_ou]), member(Top, [ou, et, atome]) ),
                      ( format(atom(Nom), "~w+~w+tete_~w", [T, F, Top]),
                        c(S, Nom, L, ( row(_, L, T, compilee, Top, _, Fl, _, _), memberchk(F, Fl) )) )),
               forall(member(T, [classe, scene]), ( format(atom(Nom), "~w+tete_ou", [T]), c(S, Nom, L, row(_, L, T, compilee, ou, _, _, _, _)) )),
               % (b) une classe lue en union (tête ou) qui porte aussi une construction relationnelle
               forall(member(F, [possessif, with_avec, relatif, as_comme, en_prep_fr, prep_lieu, participe, apposition]),
                      ( format(atom(Nom), "classe+tete_ou+~w", [F]), c(S, Nom, L, ( row(_, L, classe, compilee, ou, _, Fl, _, _), memberchk(F, Fl) )) )),
               % (c) le gabarit
               c(S, 'gabarit+total', L, row(_, L, gabarit, compilee, _, _, _, _, _)),
               c(S, 'gabarit+suffixe_apres_nom', L, ( row(_, L, gabarit, compilee, _, _, Fl, _, _), memberchk(notation_suffixe_apres_nom, Fl) )),
               c(S, 'gabarit+sans_suffixe+mot_plein_perdu', L, ( row(_, L, gabarit, compilee, _, _, Fl, _, _), \+ memberchk(notation_suffixe_apres_nom, Fl), memberchk(perdu_plein, Fl) )),
               c(S, 'gabarit+sans_suffixe+aucun_mot_perdu', L, ( row(_, L, gabarit, compilee, _, _, Fl, _, _), \+ memberchk(notation_suffixe_apres_nom, Fl), \+ memberchk(perdu_plein, Fl) )),
               % (d) le genre : nombre d'alternatives
               c(S, 'genre+total', L, row(_, L, genre, compilee, _, _, _, _, _)),
               c(S, 'genre+tete_ou', L, row(_, L, genre, compilee, ou, _, _, _, _)),
               c(S, 'genre+au_moins_4_alternatives', L, ( row(_, L, genre, compilee, ou, A, _, _, _), A >= 4 )),
               c(S, 'genre+au_moins_8_alternatives', L, ( row(_, L, genre, compilee, ou, A, _, _, _), A >= 8 )),
               % (e) les notes de compilation sur les lignes compilee
               c(S, 'compilee+raison_lemme_corrige', L, ( row(_, L, _, compilee, _, _, _, Ra, _), memberchk(lemme_corrige, Ra) )),
               c(S, 'compilee+raison_gerondif_non_reecrit', L, ( row(_, L, _, compilee, _, _, _, Ra, _), memberchk(gerondif_non_reecrit, Ra) )),
               % (f) les mots mal étiquetés (INTJ, X) jamais couverts, sur classe et scène
               c(S, 'classe_ou_scene+mot_perdu_INTJ', L, ( row(_, L, T, compilee, _, _, _, _, Pe), memberchk(T, [classe, scene]), sub_atom(Pe, _, _, _, 'hors:INTJ:') )),
               c(S, 'classe_ou_scene+mot_perdu_X', L, ( row(_, L, T, compilee, _, _, _, _, Pe), memberchk(T, [classe, scene]), sub_atom(Pe, _, _, _, 'hors:X:') )),
               % (g) les constructions rendues sans la partie lexicale : adverbe et nombre perdus
               c(S, 'classe_ou_scene+adverbe_present', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(adverbe, Fl) )),
               c(S, 'classe_ou_scene+adverbe_perdu', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(perdu_adv, Fl) )),
               c(S, 'classe_ou_scene+nombre_present', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(nombre, Fl) )),
               c(S, 'classe_ou_scene+nombre_perdu', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(perdu_num, Fl) )),
               c(S, 'classe_ou_scene+ref_numerique_present', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(ref_numerique, Fl) )),
               c(S, 'classe_ou_scene+quantificateur', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(quantificateur, Fl) )),
               % (h) les parenthèses non lues, sur les compilee
               forall(member(M, [m_exclusion, m_alternative, m_residuel, m_qualificatif, m_exemple, m_variante, m_type, m_numero, m_renvoi, m_nom, m_definition, m_facultatif_vide, m_facultatif_plein]),
                      ( format(atom(Nom), "compilee+~w", [M]), c(S, Nom, L, ( row(_, L, _, compilee, _, _, Fl, _, _), memberchk(M, Fl) )) )),
               % (i) les parenthèses d'une partie de gabarit : jamais lues (mg_*)
               c(S, 'toutes_langues_statuts+mg_*', L, ( row(_, L, _, _, _, _, Fl, _, _), once(( member(F, Fl), sub_atom(F, 0, 3, _, mg_) )) )),
               c(S, 'partie_attribut_presente(compilee)', L, ( row(_, L, _, compilee, _, _, Fl, _, _), memberchk(partie_attribut, Fl) )),
               % (j) classes ou scènes à mot plein perdu (hors catégorie / exemple), par type de mot
               forall(member(F, [perdu_nom, perdu_verbe, perdu_adj, perdu_adv, perdu_num, perdu_propre, perdu_autre, perdu_prep]),
                      ( format(atom(Nom), "classe_ou_scene+~w", [F]), c(S, Nom, L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(F, Fl) )) )),
               c(S, 'classe_ou_scene+total_compilee', L, ( row(_, L, T, compilee, _, _, _, _, _), memberchk(T, [classe, scene]) )),
               c(S, 'classe_ou_scene+perdu_plein', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(perdu_plein, Fl) )),
               c(S, 'classe_ou_scene+perdu_nva', L, ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]), memberchk(perdu_nva, Fl) )),
               c(S, 'classe_ou_scene+perdu_plein_ou_exclusion_ou_alternative', L,
                 ( row(_, L, T, compilee, _, _, Fl, _, _), memberchk(T, [classe, scene]),
                   ( memberchk(perdu_plein, Fl) ; memberchk(m_exclusion, Fl) ; memberchk(m_alternative, Fl) ; memberchk(m_residuel, Fl) ; memberchk(m_qualificatif, Fl) ) ))
           )),
    ( atom(S) -> true ; true ).
