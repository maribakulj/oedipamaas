/*  Étude A, point 5 : l'échantillon de travail. Prolog.

        swipl scripts/03_echantillon.pl par_notation.tsv SORTIE_DOSSIER

    Population : les lignes (notation, langue) au statut compilee qui portent au moins une CONSTRUCTION À RISQUE (risque/1 : la même liste que
    02_agreger.pl). Tirage : pour chaque langue, les lignes sont classées par sha256(GRAINE | N | langue) croissant ; les 30 premières. Le tirage
    est déterministe (pas de générateur aléatoire de SWI-Prolog) et ne dépend que de la graine et du contenu de l'index.

    Écrit echantillon_60.tsv (une ligne par cas), echantillon_60.md (lecture), et echantillon_strate.tsv (complément : jusqu'à 4 cas par
    construction et par langue, même ordre de hachage, pour couvrir les constructions rares).

    La « règle responsable » est une ATTRIBUTION DU CHERCHEUR : la table regle_de/3 relie un drapeau (et le type de la ligne) aux règles du code
    (identifiants R*, voir INVENTAIRE_REGLES.md) qui, à la lecture du code, traitent cette construction. Ce n'est pas une trace d'exécution.
*/
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(sha)).
:- use_module(library(pairs)).

:- dynamic row/13.
graine('oedipamaas-compilation-A-20261214').

main :-
    current_prolog_flag(argv, [Tsv, Out]),
    make_directory_path(Out),
    charger(Tsv),
    directory_file_path(Out, 'echantillon_60.tsv', P1), directory_file_path(Out, 'echantillon_60.md', P2),
    findall(L-Ids, ( member(L, [en, fr]), tirage(L, 30, Ids) ), Ts),
    open(P1, write, S1, [encoding(utf8)]), open(P2, write, S2, [encoding(utf8)]),
    format(S1, "id\tlangue\tN\ttype\tfamille\tbrut\tnet\trequete_suffisante\trequete_necessaire\tconstructions_a_risque\tmots_pleins_perdus\treglesresponsables(attribution)~n", []),
    format(S2, "# Échantillon de travail : 60 cas (30 fr, 30 en)~n~nGraine `~w` ; population : statut compilee et au moins une construction à risque ; ordre : sha256(graine|N|langue).~n~n", [graine]),
    ecrire(Ts, 1, S1, S2), close(S1), close(S2),
    directory_file_path(Out, 'echantillon_strate.tsv', P3), open(P3, write, S3, [encoding(utf8)]),
    format(S3, "construction\tlangue\tN\ttype\tbrut\trequete_suffisante\tmots_pleins_perdus~n", []),
    strate(S3), close(S3).

charger(F) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), ( read_line_to_string(S, _), lire(S) ), close(S)).
lire(S) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   split_string(Ln, "\t", "", [N0, L0, F1, _, T, St, _, _, _, _, _, _, _, Fd, Pe, Net, Brut, Su, Ne|_]),
        atom_string(N, N0), atom_string(L, L0), atom_string(Ta, T), atom_string(Sta, St), atom_string(F1a, F1),
        split_string(Fd, ",", "", Fl0), maplist([X, Y]>>atom_string(Y, X), Fl0, Fl),
        assertz(row(N, L, F1a, Ta, Sta, Fl, Pe, Net, Brut, Su, Ne, _, _)), fail
    ).

risque(coord_et). risque(coord_ou). risque(coord_et_ou). risque(virgule). risque(point_virgule). risque(possessif). risque(as_comme).
risque(en_prep_fr). risque(with_avec). risque(relatif). risque(negation_lex). risque(nombre). risque(quantificateur). risque(adverbe).
risque(ref_numerique). risque(m_exclusion). risque(m_alternative). risque(m_residuel). risque(m_qualificatif). risque(m_type).
risque(m_facultatif_vide). risque(perdu_plein).

ordre(L, N, K) :- graine(G), atomic_list_concat([G, '|', N, '|', L], X), sha_hash(X, H, [algorithm(sha256)]), hash_atom(H, K).
population(L, N) :- row(N, L, _, _, compilee, Fl, _, _, _, _, _, _, _), once(( member(F, Fl), risque(F) )).
tirage(L, K, Ids) :-
    findall(O-N, ( population(L, N), ordre(L, N, O) ), Ps0), sort(Ps0, Ps), pairs_values(Ps, Ns), length(Ids, K), append(Ids, _, Ns).

ecrire(Ts, _, S1, S2) :- ecrire_(Ts, 1, S1, S2).
ecrire_([], _, _, _).
ecrire_([L-Ids|T], I0, S1, S2) :- ecrire_ids(Ids, L, I0, I1, S1, S2), ecrire_(T, I1, S1, S2).
ecrire_ids([], _, I, I, _, _).
ecrire_ids([N|Ns], L, I0, I, S1, S2) :- cas(L, N, I0, S1, S2), I1 is I0 + 1, ecrire_ids(Ns, L, I1, I, S1, S2).

cas(L, N, I, S1, S2) :-
    row(N, L, F1, T, _, Fl, Pe, Net, Brut, Su, Ne, _, _),
    ( I < 10 -> atom_concat('E0', I, Id) ; atom_concat('E', I, Id) ),
    include(risque, Fl, Rq), perdus_hors(Pe, Ph),
    regles(T, Fl, Pe, Rg),
    j(Rq, Rqj), j(Ph, Phj), j(Rg, Rgj),
    format(S1, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [Id, L, N, T, F1, Brut, Net, Su, Ne, Rqj, Phj, Rgj]),
    format(S2, "### ~w : ~w (~w), type ~w, famille ~w~n~n- libellé : `~w`~n- lu (Net) : `~w`~n- requête suffisante : `~w`~n- requête nécessaire : `~w`~n- constructions à risque : ~w~n- mots pleins perdus : ~w~n- règles (attribution du chercheur) : ~w~n~n",
           [Id, N, L, T, F1, Brut, Net, Su, Ne, Rqj, Phj, Rgj]).
j([], '-') :- !.
j(L, J) :- atomic_list_concat(L, ', ', J).
perdus_hors(Pe, Ph) :-
    split_string(Pe, ",", "", Ps), findall(X, ( member(P, Ps), sub_string(P, 0, 5, _, "hors:"), sub_string(P, 5, _, 0, X0), atom_string(X, X0) ), Ph).

strate(S) :-
    findall(F, risque(F), Fs),
    forall(( member(F, Fs), member(L, [en, fr]) ),
           (   findall(O-N, ( row(N, L, _, _, compilee, Fl, _, _, _, _, _, _, _), memberchk(F, Fl), graine(G), atomic_list_concat([G, '|', F, '|', N, '|', L], X), sha_hash(X, H, [algorithm(sha256)]), hash_atom(H, O) ), Ps0),
               sort(Ps0, Ps), pairs_values(Ps, Ns), premiers(4, Ns, Es),
               forall(member(N, Es), ( row(N, L, _, T, _, _, Pe, _, Brut, Su, _, _, _), perdus_hors(Pe, Ph), j(Ph, Phj),
                                       format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [F, L, N, T, Brut, Su, Phj]) )) )).

premiers(K, L, P) :- length(P, K), append(P, _, L), !.
premiers(_, L, L).

% --- L'attribution des règles (hypothèse du chercheur, voir l'en-tête) -------------------------------------------------------------
regles(T, Fl, Pe, Rg) :-
    findall(R, ( member(F, Fl), regle_de(T, F, R) ), Rs0),
    (   sub_atom(Pe, _, _, _, 'hors:') -> findall(R, regle_perdu(T, Pe, R), Rp) ; Rp = [] ),
    append(Rs0, Rp, Rs1), sort(Rs1, Rg).
regle_perdu(T, Pe, R) :- member(R, ['C11']), memberchk(T, [scene]), sub_atom(Pe, _, _, _, 'hors:').
regle_perdu(classe, Pe, 'C08') :- sub_atom(Pe, _, _, _, 'hors:').
regle_perdu(classe, Pe, 'C11') :- sub_atom(Pe, _, _, _, 'hors:').
regle_perdu(gabarit, _, 'C03').
regle_perdu(T, _, 'C05') :- memberchk(T, [individu, recit]).
regle_perdu(genre, _, 'C06').
regle_perdu(_, Pe, 'I01') :- ( sub_atom(Pe, _, _, _, 'hors:INTJ') ; sub_atom(Pe, _, _, _, 'hors:X') ).

regle_de(classe, F, R) :- member(F, [coord_et, coord_ou, coord_et_ou, virgule, point_virgule]), member(R, ['D01', 'D02', 'D04', 'C08']).
regle_de(scene, F, R) :- member(F, [coord_et, coord_ou, coord_et_ou, virgule, point_virgule]), member(R, ['I01', 'I05', 'C07', 'C09']).
regle_de(gabarit, F, 'C03') :- member(F, [coord_et, coord_ou, coord_et_ou, virgule, point_virgule]).
regle_de(T, F, 'C05') :- memberchk(T, [individu, recit]), member(F, [coord_et, coord_ou, coord_et_ou, virgule, point_virgule]).
regle_de(genre, F, 'C06') :- member(F, [coord_et, coord_ou, coord_et_ou, virgule, point_virgule]).
regle_de(_, possessif, R) :- member(R, ['I04', 'I01']).
regle_de(_, as_comme, R) :- member(R, ['I04', 'I03']).
regle_de(_, en_prep_fr, R) :- member(R, ['I04', 'I03']).
regle_de(_, with_avec, R) :- member(R, ['I03', 'I04']).
regle_de(_, relatif, R) :- member(R, ['I03', 'I02']).
regle_de(_, negation_lex, R) :- member(R, ['I06', 'C10']).
regle_de(_, nombre, R) :- member(R, ['C11', 'I07']).
regle_de(_, quantificateur, R) :- member(R, ['C11', 'D05']).
regle_de(_, adverbe, 'C11').
regle_de(_, ref_numerique, R) :- member(R, ['C11', 'L02']).
regle_de(_, F, R) :- member(F, [m_exclusion, m_alternative, m_residuel, m_qualificatif, m_type]), member(R, ['L01', 'L02']).
regle_de(_, m_facultatif_vide, R) :- member(R, ['L01', 'C12']).
regle_de(_, notation_suffixe_apres_nom, 'C03').
regle_de(_, partie_attribut, 'L04').
