/*  Le tirage de la mesure L1 (docs/SENS_LIBELLE_PAR_L_ARBRE.md, §4) : des fiches aveugles et leur clé, à part.
        swipl outils/typage/tirer_sens_arbre.pl BASE RESSOURCE SORTIE --k=DOSSIER --graine=20261230
              --causes=causes_adjugees.json --mesure-arret=DOSSIER --gloses=wn_g.pl
    BASE : la base de référence ; --k : le K de production du calcul ; RESSOURCE : le dossier écrit par
    calculer_sens_arbre.pl --toutes (sens_arbre.pl) ; SORTIE reçoit aveugle/fiches.jsonl (ni notation, ni sens fixé, ni
    témoin), cle/cle.tsv et cle/effectifs.tsv.
    Population (amendement L1_2612, D2) : les points où H_b vaut et qui ont au moins deux sens dans V_K, sur toutes les
    notations ; une fixation est un point. Exclusions, à la notation du point : les 160 cas, les classes M001 à M200 de la
    mesure d'arrêt et leur liste d'exclusion (seules les colonnes de notation sont lues), les 14 notations du §4. Classe :
    (langue, mot, s*, sorte du témoin déterminant). 100 classes par langue, réparties entre les divisions
    (tirage_classes.pl). Moins de 200 fixations ou de 59 classes : les effectifs sont écrits et le tirage s'arrête par une
    erreur. Les fiches montrent tous les sens de V_K (D4), dans un ordre tiré au hasard. Un sens AAT ne peut pas être dans un
    point fixé sans correspondance déclarée : s'il s'en trouve un, c'est une erreur.  */
:- encoding(utf8).
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas', R), asserta(user:file_search_path(moteur, R)).
:- use_module(moteur(socle/oedipamaas), []).
:- use_module(moteur(socle/arbre), []).
:- use_module(moteur(typage/sens_arbre_iconclass)).
:- use_module(moteur(k/commun_k), [noeud_wn/2]).
:- use_module(tirage_classes).
:- use_module(library(main)).
:- use_module(library(option)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).

% les notations vues pendant la conception (§4 de la note)
vue_a_la_conception(N) :-
    member(N, ['22A', '25F', '41A7634', '33A71', '41A7633', '49C17', '31A2211', '45B4', '45C1', '49D124', '41D268',
               '31B62350', '41A32', '46C24111']).

par_langue(100).
minimum_fixations(200).
minimum_classes(59).

main(Argv) :-
    argv_options(Argv, Positionnels, Opts),
    (   Positionnels = [Base0, Ressource, Sortie], option(graine(Graine), Opts), integer(Graine),
        option(causes(Causes), Opts), option(mesure_arret(Mesure), Opts), option(gloses(Gloses), Opts),
        option(k(DossierK0), Opts)
    ->  true
    ;   throw(error(domain_error(arguments, Argv),
                    context(main/1, 'usage : BASE RESSOURCE SORTIE --k=D --graine=N --causes=F --mesure-arret=D --gloses=F'))) ),
    absolute_file_name(DossierK0, DossierK, [file_type(directory), access(read)]),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    lire_exclusions(Causes, Mesure, Exclues),
    lire_population(Ressource, Population),
    exclude({Exclues}/[x(p(M, _, _), _)]>>memberchk(M, Exclues), Population, Restantes),
    fixations(Restantes, Fixations),
    classes(Graine, Fixations, Classes),
    length(Restantes, NF), length(Classes, NC), length(Population, NP),
    format(user_error, "points fixés à au moins deux sens : ~d ; après exclusions : ~d ; classes : ~d~n", [NP, NF, NC]),
    directory_file_path(Sortie, cle, DCle), make_directory_path(DCle),
    directory_file_path(Sortie, aveugle, DAveugle),
    minimum_fixations(MF), minimum_classes(MC),
    (   NF >= MF, NC >= MC
    ->  true
    ;   ecrire_effectifs(DCle, NP, Restantes, Classes, []),
        throw(error(domain_error(effectifs_suffisants, fixations(NF)-classes(NC)), context(main/1, 'tirage arrêté'))) ),
    par_langue(K),
    tirer(Graine, K, Classes, Tirees, quotas(Qen-Qfr, ParDivision)),
    format(user_error, "tirées : ~d en, ~d fr~n", [Qen, Qfr]),
    ecrire_effectifs(DCle, NP, Restantes, Classes, ParDivision),
    % l'ordre des fiches ne dit rien de la classe ni de la division
    findall(H-C, ( member(C, Tirees), C = cl(L, Cl, Id-_, _), hachage(Graine, ordre-L-Cl-Id, H) ), HC0),
    msort(HC0, HC), pairs_values(HC, Ordonnees),
    charger_base_arbre(Base, compile(DossierK)),
    charger_gloses(Gloses),
    findall(M, ( member(cl(_, _, p(M, _, _)-_, _), Ordonnees) ), Ms0), sort(Ms0, Ms),
    preparer_parentheses(Ms),
    make_directory_path(DAveugle),
    findall(I-C, nth1(I, Ordonnees, C), Numerotees),
    maplist(fiche(Graine, Restantes), Numerotees, Fiches, Lignes),
    directory_file_path(DAveugle, 'fiches.jsonl', FFiches),
    setup_call_cleanup(open(FFiches, write, SF, [encoding(utf8)]),
                       forall(member(Fi, Fiches), ( json_write_dict(SF, Fi, [width(0)]), nl(SF) )), close(SF)),
    directory_file_path(DCle, 'cle.tsv', FCle),
    setup_call_cleanup(open(FCle, write, SC, [encoding(utf8)]),
                       ( format(SC, "fiche\tlangue\tnotation\tpoint\tmot\tsens_fixe\tchoix_du_sens_fixe\tsorte\tbranche\c
                                     \tnombre_de_sens\teffectif_de_la_classe\tchoix_et_sens\ttemoins~n", []),
                         forall(member(Li, Lignes), ecrire_ligne(SC, Li)) ), close(SC)),
    length(Fiches, NFi), format(user_error, "écrit : ~d fiches, ~w ; clé ~w~n", [NFi, FFiches, FCle]).

% ---- les entrées ----------------------------------------------------------------------------------------------------------

lire_exclusions(Causes, Mesure, Exclues) :-
    setup_call_cleanup(open(Causes, read, J, [encoding(utf8)]), json_read_dict(J, D), close(J)),
    findall(N, ( member(E, D), atom_string(N, E.notation) ), A),
    length(A, 160),
    directory_file_path(Mesure, 'cle/cle.tsv', FCle),
    lire_tsv(FCle, Tete, Lignes),
    nth1(I1, Tete, "notation"), nth1(I2, Tete, "notations_de_la_classe"),
    length(Lignes, 200),
    findall(N, ( member(Cs, Lignes), nth1(I1, Cs, V), atom_string(N, V) ), B1),
    findall(N, ( member(Cs, Lignes), nth1(I2, Cs, V), term_string(Liste, V), must_be(list, Liste), Liste \== [],
                 member(X, Liste), text_to_string(X, XS), atom_string(N, XS) ), B2),
    directory_file_path(Mesure, 'exclusions/notations_exclues.tsv', FListe),
    lire_tsv(FListe, TeteL, LignesL),
    nth1(I3, TeteL, "notation"),
    findall(N, ( member(Cs, LignesL), nth1(I3, Cs, V), atom_string(N, V) ), C),
    ( C \== [] -> true ; domain_error(ensemble_non_vide, FListe) ),
    findall(N, vue_a_la_conception(N), Vues),
    append([A, B1, B2, C, Vues], X), sort(X, Exclues),
    length(Exclues, NE), format(user_error, "notations exclues : ~d~n", [NE]).

lire_tsv(F, Tete, Lignes) :-
    read_file_to_string(F, S, [encoding(utf8)]), split_string(S, "\n", "\r", [T|Ls0]),
    split_string(T, "\t", "", Tete), exclude(==(""), Ls0, Ls),
    maplist([L, Cs]>>split_string(L, "\t", "", Cs), Ls, Lignes).

% x(Point, fixation(Mot, s*, Sorte, Temoins, Branche, Inventaire)) pour chaque point fixé à au moins deux sens
lire_population(Ressource, Population) :-
    directory_file_path(Ressource, 'sens_arbre.pl', FR), load_files(FR, []),
    findall(P, sens_arbre:point_arbre(P, _, [_, _|_], fixe(_, _)), Ps0), sort(Ps0, Ps),
    ( Ps \== [] -> true ; domain_error(ensemble_non_vide, points_fixes_a_deux_sens) ),
    maplist(fixation_du_point, Ps, Population).

fixation_du_point(P, x(P, fixation(W, S, So, T, B, Inv))) :-
    findall(f(W0, S0, I0), sens_arbre:point_arbre(P, W0, I0, fixe(S0, _)), Fs),
    ( Fs = [f(W, S, Inv)] -> true ; domain_error(un_fait_par_point, P-Fs) ),
    (   sens_arbre:hb(P, hyp(_, connaissance(sens_par_arbre(P, S, temoins(T, determinant(D, _)), B, _), _, _)))
    ->  functor(D, So, _)
    ;   existence_error(hypothese_de_branche, P) ).

fixations(Xs, Fs) :-
    findall(fix(L, P, k(L, W, S, So), B),
            ( member(x(P, fixation(W, S, So, _, B, _)), Xs), P = p(_, L, _) ), Fs),
    length(Xs, N), length(Fs, N).

% ---- les sorties ----------------------------------------------------------------------------------------------------------

charger_gloses(F) :- load_files(user:F, []), ( user:g(_, _) -> true ; domain_error(fichier_de_gloses, F) ).

libelles(N, L, Ts) :- findall(T, iconclass:libelle(N, L, T), Ts).

ascendants(N, As) :- ( arbre:parent(N, P) -> ascendants(P, As0), append(As0, [P], As) ; As = [] ).

soeurs(N, Ss) :- ( arbre:parent(N, P) -> arbre:enfants(P, Es), exclude(==(N), Es, Ss) ; Ss = [] ).

% la fiche aveugle et la ligne de la clé
fiche(Graine, Restantes, I-cl(L, _, P-_, Effectif), Fiche, Ligne) :-
    memberchk(x(P, fixation(W, S, So, Temoins, B, Inventaire)), Restantes), !,
    format(atom(Id), "F~|~`0t~d~3+", [I]),
    P = p(M, L, _),
    libelles(M, L, Libelle), Libelle \== [],
    ascendants(M, As),
    findall(Ts, ( member(A, As), libelles(A, L, Ts), Ts \== [] ), Ascendants),
    soeurs(M, Ss),
    findall(Ts, ( member(F, Ss), libelles(F, L, Ts), Ts \== [] ), Soeurs),
    marquage_du_point(P, marque(Texte, D, Fin)),
    Long is Fin - D,
    sub_atom(Texte, 0, D, _, Avant), sub_atom(Texte, D, Long, _, Milieu), sub_atom(Texte, Fin, _, 0, Apres),
    atomic_list_concat([Avant, '⟨', Milieu, '⟩', Apres], Occurrence),
    findall(H-Se, ( member(Se, Inventaire), hachage(Graine, sens-P-Se, H) ), HS0), msort(HS0, HS),
    pairs_values(HS, Melanges),
    findall(K-Se, nth1(K, Melanges, Se), Choix),
    maplist(entree_de_sens, Choix, Sens),
    once(( member(KFixe-SX, Choix), SX == S )),
    Fiche = _{fiche: Id, langue: L, libelle: Libelle, ascendants: Ascendants, soeurs: Soeurs, occurrence: Occurrence,
              mot: W, sens: Sens},
    length(Inventaire, NS),
    Ligne = ligne(Id, L, M, P, W, S, KFixe, So, B, NS, Effectif, Choix, Temoins).

% la glose WordNet d'un sens de V_K. Le nœud d'un point fixé est un synset, fermé (entier) ou ouvert ('wn30:…')
entree_de_sens(K-Noeud, _{choix: K, lemmes: Lemmes, glose: G}) :-
    (   integer(Noeud) -> S = Noeud
    ;   Noeud = ouvert(Id), noeud_wn(Id, S0) -> S = S0
    ;   domain_error(sens_de_wordnet_dans_un_point_fixe, Noeud) ),
    findall(Lm, wordnet:s(S, _, Lm, _, _, _), Lemmes),
    ( Lemmes \== [] -> true ; existence_error(synset, S) ),
    ( user:g(S, G) -> true ; existence_error(glose, S) ).

ecrire_ligne(S, ligne(Id, L, N, P, W, Se, K, So, B, NS, Eff, Choix, T)) :-
    findall(A, ( member(C-X, Choix), format(atom(A), "~w=~w", [C, X]) ), Paires),
    atomic_list_concat(Paires, ';', Texte),
    format(S, "~w\t~w\t~w\t~q\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~q~n", [Id, L, N, P, W, Se, K, So, B, NS, Eff, Texte, T]).

ecrire_effectifs(DCle, NPopulation, Restantes, Classes, ParDivision) :-
    directory_file_path(DCle, 'effectifs.tsv', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "mesure\tlangue\tdivision\tn~n", []),
          format(S, "points_fixes_a_au_moins_2_sens\t\t\t~d~n", [NPopulation]),
          forall(member(L, [en, fr]),
                 ( aggregate_all(count, member(x(p(_, L, _), _), Restantes), NF),
                   aggregate_all(count, member(cl(L, _, _, _), Classes), NC),
                   format(S, "fixations_apres_exclusions\t~w\t\t~d~n", [L, NF]),
                   format(S, "classes\t~w\t\t~d~n", [L, NC]) )),
          forall(member(div(L, D, Dispo, Q), ParDivision),
                 ( format(S, "classes_de_la_division\t~w\t~w\t~d~n", [L, D, Dispo]),
                   format(S, "classes_tirees_de_la_division\t~w\t~w\t~d~n", [L, D, Q]) )) ),
        close(S)).
