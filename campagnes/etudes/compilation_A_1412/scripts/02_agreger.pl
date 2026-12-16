/*  Étude A : agrégation (comptes exacts) de sorties/par_notation.tsv, produit par 01_mesure_par_notation.pl. Prolog.

        swipl scripts/02_agreger.pl par_notation.tsv DOSSIER_SORTIE

    Écrit dans DOSSIER_SORTIE des CSV (séparateur « ; ») : statuts, constructions, perdus, familles, divergences.
    Aucune décision ici : des effectifs.  « risque » : voir risque/1 (la liste est une convention de cette étude, pas du compilateur).
*/
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).

:- dynamic row/14, fl/3, perdu/5.

main :-
    current_prolog_flag(argv, [Tsv, Out]),
    make_directory_path(Out),
    charger(Tsv),
    ecrire_statuts(Out), ecrire_constructions(Out), ecrire_perdus(Out), ecrire_familles(Out), ecrire_risque(Out),
    ecrire_divergences(Out).

% --- Lecture ----------------------------------------------------------------------------------------------------------------
charger(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), ( read_line_to_string(S, _), lire(S) ), close(S)).
lire(S) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   split_string(Ln, "\t", "", Cs), Cs = [N0, L0, F1, F2, T, St, Fo, Top, NA, NT, Pr, Re, Ra, Fd, Pe|_],
        atom_string(N, N0), atom_string(L, L0), maplist(atom_string, [F1a, F2a, Ta, Sta, Foa, Topa, Pra, Rea, Raa], [F1, F2, T, St, Fo, Top, Pr, Re, Ra]),
        number_string(NAl, NA), number_string(NTo, NT),
        liste(Fd, Fl), liste_p(Pe, Pl),
        assertz(row(N, L, F1a, F2a, Ta, Sta, Foa, Topa, NAl, NTo, Pra, Rea, Raa, Fl)),
        forall(member(X, Fl), assertz(fl(N, L, X))),
        forall(member(P, Pl), ( split_string(P, ":", "", [C, Po|Fs]), atomic_list_concat(Fs, ':', Fm), atom_string(Ca, C), atom_string(Pa, Po), assertz(perdu(N, L, Ca, Pa, Fm)) )),
        fail
    ).
liste("-", []) :- !.
liste(S, L) :- split_string(S, ",", "", Ps0), maplist([X, Y]>>atom_string(Y, X), Ps0, L).
% les formes perdues peuvent contenir « , » : on ne coupe que devant un début « hors: » « cat: » « ex: »
liste_p("-", []) :- !.
liste_p(S, L) :- liste(S, L0), recoller(L0, L).
recoller(L0, L) :- foldl(rec, L0, [], R0), reverse(R0, L).
rec(X, [A|R], [A1|R]) :- \+ debut_perdu(X), !, atomic_list_concat([A, X], ',', A1).
rec(X, R, [X|R]).
debut_perdu(X) :- member(P, [hors, cat, ex]), atom_concat(P, ':', Pre), sub_atom(X, 0, _, _, Pre), !.

n_lang(L, N) :- aggregate_all(count, row(_, L, _, _, _, _, _, _, _, _, _, _, _, _), N).

% --- Statuts -------------------------------------------------------------------------------------------------------------------
ecrire_statuts(Out) :-
    ouvrir(Out, 'statuts.csv', S),
    format(S, "langue;type;statut;n~n", []),
    forall(( member(L, [en, fr]), setof(T-St, N^F1^F2^Fo^To^NA^NT^Pr^Re^Ra^Fl^row(N, L, F1, F2, T, St, Fo, To, NA, NT, Pr, Re, Ra, Fl), Ks), member(T-St, Ks) ),
           ( aggregate_all(count, row(_, L, _, _, T, St, _, _, _, _, _, _, _, _), C), format(S, "~w;~w;~w;~d~n", [L, T, St, C]) )),
    forall(( member(L, [en, fr]), member(St, [compilee, partielle, non_prise_en_charge, invalide]) ),
           ( aggregate_all(count, row(_, L, _, _, _, St, _, _, _, _, _, _, _, _), C), format(S, "~w;TOUS;~w;~d~n", [L, St, C]) )),
    close(S).

ouvrir(Out, F, S) :- directory_file_path(Out, F, P), open(P, write, S, [encoding(utf8)]).

% --- Constructions -------------------------------------------------------------------------------------------------------------
ecrire_constructions(Out) :-
    ouvrir(Out, 'constructions.csv', S),
    format(S, "drapeau;langue;n_compilee;n_partielle;n_non_prise_en_charge;n_invalide;n_total;n_compilee_classe;n_compilee_scene;n_compilee_gabarit;n_compilee_autres~n", []),
    setof(F, N^L^fl(N, L, F), Fs0), exclude(perdu_drapeau, Fs0, Fs),
    forall(( member(F, Fs), member(L, [en, fr]) ),
           ( cpt(L, F, compilee, C1), cpt(L, F, partielle, C2), cpt(L, F, non_prise_en_charge, C3), cpt(L, F, invalide, C4), C is C1 + C2 + C3 + C4,
             cpt_t(L, F, compilee, classe, K1), cpt_t(L, F, compilee, scene, K2), cpt_t(L, F, compilee, gabarit, K3), K4 is C1 - K1 - K2 - K3,
             format(S, "~w;~w;~d;~d;~d;~d;~d;~d;~d;~d;~d~n", [F, L, C1, C2, C3, C4, C, K1, K2, K3, K4]) )),
    close(S).
perdu_drapeau(F) :- sub_atom(F, 0, _, _, perdu).
cpt(L, F, St, C) :- aggregate_all(count, ( fl(N, L, F), row(N, L, _, _, _, St, _, _, _, _, _, _, _, _) ), C).
cpt_t(L, F, St, T, C) :- aggregate_all(count, ( fl(N, L, F), row(N, L, _, _, T, St, _, _, _, _, _, _, _, _) ), C).

% --- Mots perdus ----------------------------------------------------------------------------------------------------------------
ecrire_perdus(Out) :-
    ouvrir(Out, 'perdus_lignes.csv', S),
    format(S, "langue;type;n_compilee;avec_perdu_plein;avec_perdu_nom_verbe_adj;avec_perdu_prep;avec_perdu_nom;avec_perdu_verbe;avec_perdu_adj;avec_perdu_adv;avec_perdu_num;avec_perdu_propre;avec_perdu_autre;avec_perdu_cat_ou_ex~n", []),
    forall(( member(L, [en, fr]), member(T, [classe, scene, gabarit, genre, individu, recit, 'TOUS']) ),
           ( cpt_type(L, T, C0), cptp(L, T, perdu_plein, A1), cptp(L, T, perdu_nva, A2), cptp(L, T, perdu_prep, A3), cptp(L, T, perdu_nom, A4),
             cptp(L, T, perdu_verbe, A5), cptp(L, T, perdu_adj, A6), cptp(L, T, perdu_adv, A7), cptp(L, T, perdu_num, A8),
             cptp(L, T, perdu_propre, A9), cptp(L, T, perdu_autre, A10), cpt_catex(L, T, A11),
             format(S, "~w;~w;~d;~d;~d;~d;~d;~d;~d;~d;~d;~d;~d;~d~n", [L, T, C0, A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11]) )),
    close(S),
    ouvrir(Out, 'perdus_jetons.csv', S2),
    format(S2, "langue;type;region;pos;n_jetons;n_lignes~n", []),
    forall(( member(L, [en, fr]), member(T, [classe, scene, gabarit, genre, individu, recit]), member(R, [hors, cat, ex]),
             member(P, ['NOUN', 'PROPN', 'VERB', 'ADJ', 'ADV', 'NUM', adp, autre]) ),
           ( aggregate_all(count, ( row(N, L, _, _, T, compilee, _, _, _, _, _, _, _, _), perdu_pos(N, L, R, P, _) ), NJ),
             aggregate_all(count, N, ( row(N, L, _, _, T, compilee, _, _, _, _, _, _, _, _), perdu_pos(N, L, R, P, _) ), NL),
             ( NJ =:= 0 -> true ; format(S2, "~w;~w;~w;~w;~d;~d~n", [L, T, R, P, NJ, NL]) ) )),
    close(S2).
perdu_pos(N, L, R, P, F) :- perdu(N, L, R, P0, F), ( P == autre -> \+ memberchk(P0, ['NOUN', 'PROPN', 'VERB', 'ADJ', 'ADV', 'NUM', adp]) ; P0 == P ).
cpt_type(L, 'TOUS', C) :- !, aggregate_all(count, row(_, L, _, _, _, compilee, _, _, _, _, _, _, _, _), C).
cpt_type(L, T, C) :- aggregate_all(count, row(_, L, _, _, T, compilee, _, _, _, _, _, _, _, _), C).
cptp(L, 'TOUS', F, C) :- !, aggregate_all(count, ( fl(N, L, F), row(N, L, _, _, _, compilee, _, _, _, _, _, _, _, _) ), C).
cptp(L, T, F, C) :- aggregate_all(count, ( fl(N, L, F), row(N, L, _, _, T, compilee, _, _, _, _, _, _, _, _) ), C).
cpt_catex(L, T, C) :-
    aggregate_all(count, N, ( row(N, L, _, _, T0, compilee, _, _, _, _, _, _, _, _), ( T == 'TOUS' -> true ; T0 == T ),
                              ( perdu(N, L, cat, _, _) ; perdu(N, L, ex, _, _) ) ), C).

% --- Familles -------------------------------------------------------------------------------------------------------------------
ecrire_familles(Out) :-
    ouvrir(Out, 'familles.csv', S),
    format(S, "langue;famille;libelle_famille;n_notations;compilee;partielle;non_prise_en_charge;invalide;compilee_avec_risque;compilee_avec_perdu_plein;compilee_classe_ou_scene;compilee_classe_ou_scene_avec_risque~n", []),
    forall(( member(L, [en, fr]), member(F, ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'TOUTES']) ),
           ( fam_cpt(L, F, tout, T), fam_cpt(L, F, compilee, C1), fam_cpt(L, F, partielle, C2), fam_cpt(L, F, non_prise_en_charge, C3), fam_cpt(L, F, invalide, C4),
             fam_risque(L, F, any, R1), fam_cptp(L, F, perdu_plein, R2), fam_cs(L, F, K), fam_cs_risque(L, F, K2),
             libelle_famille(F, Lb), format(S, "~w;~w;~w;~d;~d;~d;~d;~d;~d;~d;~d;~d~n", [L, F, Lb, T, C1, C2, C3, C4, R1, R2, K, K2]) )),
    close(S),
    ouvrir(Out, 'familles2.csv', S2),
    format(S2, "langue;famille2;n_notations;compilee;partielle;non_prise_en_charge;invalide~n", []),
    forall(( member(L, [en, fr]), setof(F2, N^F1^T^St^Fo^To^NA^NT^Pr^Re^Ra^Fl^row(N, L, F1, F2, T, St, Fo, To, NA, NT, Pr, Re, Ra, Fl), F2s), member(F2, F2s) ),
           ( aggregate_all(count, row(_, L, _, F2, _, _, _, _, _, _, _, _, _, _), T0),
             aggregate_all(count, row(_, L, _, F2, _, compilee, _, _, _, _, _, _, _, _), C1),
             aggregate_all(count, row(_, L, _, F2, _, partielle, _, _, _, _, _, _, _, _), C2),
             aggregate_all(count, row(_, L, _, F2, _, non_prise_en_charge, _, _, _, _, _, _, _, _), C3),
             aggregate_all(count, row(_, L, _, F2, _, invalide, _, _, _, _, _, _, _, _), C4),
             format(S2, "~w;~w;~d;~d;~d;~d;~d~n", [L, F2, T0, C1, C2, C3, C4]) )),
    close(S2).
libelle_famille('0', 'Art abstrait (0)'). libelle_famille('1', 'Religion et magie (1)'). libelle_famille('2', 'Nature (2)').
libelle_famille('3', 'Etre humain (3)'). libelle_famille('4', 'Societe, civilisation, culture (4)'). libelle_famille('5', 'Idees abstraites et concepts (5)').
libelle_famille('6', 'Histoire (6)'). libelle_famille('7', 'Bible (7)'). libelle_famille('8', 'Litterature (8)').
libelle_famille('9', 'Mythologie classique et histoire ancienne (9)'). libelle_famille('TOUTES', 'toutes').
fam_row(L, 'TOUTES', N, St, T) :- !, row(N, L, _, _, T, St, _, _, _, _, _, _, _, _).
fam_row(L, F, N, St, T) :- row(N, L, F, _, T, St, _, _, _, _, _, _, _, _).
fam_cpt(L, F, tout, C) :- !, aggregate_all(count, fam_row(L, F, _, _, _), C).
fam_cpt(L, F, St, C) :- aggregate_all(count, fam_row(L, F, _, St, _), C).
fam_risque(L, F, any, C) :- aggregate_all(count, N, ( fam_row(L, F, N, compilee, _), a_risque(N, L) ), C).
fam_cptp(L, F, Fl, C) :- aggregate_all(count, ( fam_row(L, F, N, compilee, _), fl(N, L, Fl) ), C).
fam_cs(L, F, C) :- aggregate_all(count, ( fam_row(L, F, _, compilee, T), memberchk(T, [classe, scene]) ), C).
fam_cs_risque(L, F, C) :- aggregate_all(count, N, ( fam_row(L, F, N, compilee, T), memberchk(T, [classe, scene]), a_risque(N, L) ), C).

% --- Les constructions à risque ------------------------------------------------------------------------------------------------------
% Convention de l'étude : un drapeau dont la perte ou la lecture simplifiée peut changer le sens ; « of/de », les prépositions de lieu, les
% participes, les apostrophes, les deux-points ne figurent pas (trop fréquents ou sans perte en soi).
risque(coord_et). risque(coord_ou). risque(coord_et_ou). risque(virgule). risque(point_virgule). risque(possessif). risque(as_comme).
risque(en_prep_fr). risque(with_avec). risque(relatif). risque(negation_lex). risque(nombre). risque(quantificateur). risque(adverbe).
risque(ref_numerique). risque(m_exclusion). risque(m_alternative). risque(m_residuel). risque(m_qualificatif). risque(m_type).
risque(m_facultatif_vide). risque(perdu_plein).
a_risque(N, L) :- risque(F), fl(N, L, F), !.

ecrire_risque(Out) :-
    ouvrir(Out, 'risque_par_type.csv', S),
    format(S, "langue;type;n_compilee;n_compilee_a_risque~n", []),
    forall(( member(L, [en, fr]), member(T, [classe, scene, gabarit, genre, individu, recit]) ),
           ( aggregate_all(count, row(_, L, _, _, T, compilee, _, _, _, _, _, _, _, _), C),
             aggregate_all(count, N, ( row(N, L, _, _, T, compilee, _, _, _, _, _, _, _, _), a_risque(N, L) ), R),
             format(S, "~w;~w;~d;~d~n", [L, T, C, R]) )),
    close(S).

% --- Divergences fr / en pour une même notation --------------------------------------------------------------------------------------------
ecrire_divergences(Out) :-
    ouvrir(Out, 'divergences_statuts.csv', S),
    format(S, "statut_en;statut_fr;n~n", []),
    forall(( member(A, [compilee, partielle, non_prise_en_charge, invalide]), member(B, [compilee, partielle, non_prise_en_charge, invalide]) ),
           ( aggregate_all(count, ( row(N, en, _, _, _, A, _, _, _, _, _, _, _, _), row(N, fr, _, _, _, B, _, _, _, _, _, _, _, _) ), C),
             format(S, "~w;~w;~d~n", [A, B, C]) )),
    close(S),
    % les formes, quand les deux langues sont compilee
    ouvrir(Out, 'divergences_formes.csv', S2),
    format(S2, "critere;n~n", []),
    aggregate_all(count, ( row(N, en, _, _, _, compilee, _, _, _, _, _, _, _, _), row(N, fr, _, _, _, compilee, _, _, _, _, _, _, _, _) ), Nb),
    format(S2, "notations_compilee_en_et_fr;~d~n", [Nb]),
    forall(div_critere(Nom, Gb),
           ( aggregate_all(count, ( both_compilee(N, E, F), call(Gb, E, F) ), C), format(S2, "~w;~d~n", [Nom, C]) )),
    close(S2),
    ouvrir(Out, 'divergences_connecteurs.csv', S2b),
    format(S2b, "connecteur_en;connecteur_fr;n~n", []),
    forall(( member(A, [ou, et, atome]), member(B, [ou, et, atome]) ),
           ( aggregate_all(count, ( both_compilee(N, e(_, A, _, _, _), f(_, B, _, _, _)) ), C), format(S2b, "~w;~w;~d~n", [A, B, C]) )),
    close(S2b),
    ouvrir(Out, 'divergences_liste.tsv', S3),
    format(S3, "N\ttype_en\ttype_fr\tstatut_en\tstatut_fr\ttop_en\ttop_fr\tnat_en\tnat_fr\tpreds_en\tpreds_fr\trels_en\trels_fr\tbrut_note~n", []),
    forall(( row(N, en, _, _, Te, Se, _, To, _, NAe, Pe, Re, _, _), row(N, fr, _, _, Tf, Sf, _, Tof, _, NAf, Pf, Rf, _, _),
             ( Se \== Sf ; Te \== Tf ; To \== Tof ; NAe =\= NAf ; Pe \== Pf ; Re \== Rf ) ),
           format(S3, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~d\t~d\t~w\t~w\t~w\t~w\t-~n", [N, Te, Tf, Se, Sf, To, Tof, NAe, NAf, Pe, Pf, Re, Rf])),
    close(S3).

both_compilee(N, e(Te, To, NA, Pr, Re), f(Tf, Tof, NAf, Prf, Ref)) :-
    row(N, en, _, _, Te, compilee, _, To, _, NA, Pr, Re, _, _), row(N, fr, _, _, Tf, compilee, _, Tof, _, NAf, Prf, Ref, _, _).
:- discontiguous div_critere/2.
div_critere(type_different, g_type).
div_critere(connecteur_de_tete_different, g_top).
div_critere(nombre_d_atomes_different, g_nat).
div_critere(ensemble_de_predicats_different, g_preds).
div_critere(relations_ou_roles_differents, g_rels).
div_critere(relation_dans_une_langue_seulement, g_rel_une).
g_type(e(T, _, _, _, _), f(T2, _, _, _, _)) :- T \== T2.
g_top(e(_, T, _, _, _), f(_, T2, _, _, _)) :- T \== T2.
g_nat(e(_, _, N, _, _), f(_, _, N2, _, _)) :- N =\= N2.
g_preds(e(_, _, _, P, _), f(_, _, _, P2, _)) :- P \== P2.
g_rels(e(_, _, _, _, R), f(_, _, _, _, R2)) :- R \== R2.
g_rel_une(e(_, _, _, P, _), f(_, _, _, P2, _)) :- ( sub_atom(P, _, _, _, relation), \+ sub_atom(P2, _, _, _, relation) ; sub_atom(P2, _, _, _, relation), \+ sub_atom(P, _, _, _, relation) ).
