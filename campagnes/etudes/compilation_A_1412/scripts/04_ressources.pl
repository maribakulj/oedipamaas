/*  Étude A, point 4 : ce que les ressources d'Iconclass apportent pour lever une ambiguïté de lecture (aucune décision : des comptes et
    des exemples). Prolog.

        swipl scripts/04_ressources.pl DEPOT BASE DATA par_notation.tsv SORTIE

    Ressources mesurées :
      - les libellés des 13 langues de iconclass-data/txt/LANGUE/ (cz de en es fi fr hu it jp nl pl pt zh) ;
      - les mots clés de iconclass-data/kw/LANGUE/ (cz de en es fi fr it nl pt zh) ;
      - la hiérarchie : arbre:parent/2 du dépôt (le même arbre que le compilateur : requetes_iconclass:heritage/4) sur
        BASE/iconclass.qlf (les données brutes d'Iconclass, jamais le K Iconclass) ;
      - les notes : il n'y en a pas dans les données (voir le rapport : champs N C R K T de notations.txt).
    Populations (définitions dans pop/3) tirées de par_notation.tsv. Ordre des exemples : sha256 de GRAINE|N (déterministe).
*/
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(sha)).
:- use_module(library(aggregate)).
:- use_module(library(pairs)).

:- dynamic row/9, lib/3, kw/3.
graine('oedipamaas-compilation-A-20261214').
langues([cz, de, en, es, fi, fr, hu, it, jp, nl, pl, pt, zh]).
langues_kw([cz, de, en, es, fi, fr, it, nl, pt, zh]).

main :-
    current_prolog_flag(argv, [Depot, Base, Data, Tsv, Out]),
    make_directory_path(Out),
    atom_concat(Base, '/iconclass.qlf', Q), load_files(Q, [silent(true)]),
    forall(member(M, [notation, arbre]), ( format(atom(F), "~w/oedipamaas/socle/~w.pl", [Depot, M]), use_module(F) )),
    charger_tsv(Tsv), charger_libelles(Data), charger_kw(Data),
    directory_file_path(Out, 'ressources.md', P), open(P, write, S, [encoding(utf8)]),
    rapport(S), close(S).

% --- Lecture ------------------------------------------------------------------------------------------------------------------
charger_tsv(F) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), ( read_line_to_string(S, _), lire_tsv(S) ), close(S)).
lire_tsv(S) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   split_string(Ln, "\t", "", [N0, L0, _, _, T, St, _, Top, _, _, _, _, _, Fd, Pe, Net, Brut|_]),
        atom_string(N, N0), atom_string(L, L0), atom_string(Ta, T), atom_string(Sta, St), atom_string(Topa, Top),
        split_string(Fd, ",", "", Fl0), maplist([X, Y]>>atom_string(Y, X), Fl0, Fl),
        assertz(row(N, L, Ta, Sta, Topa, Fl, Pe, Net, Brut)), fail
    ).
charger_libelles(Data) :-
    langues(Ls),
    forall(( member(L, Ls), format(atom(D), "~w/txt/~w", [Data, L]), directory_files(D, Fs), member(F, Fs), sub_atom(F, _, _, 0, '.txt'),
             \+ sub_atom(F, _, _, _, keys), \+ sub_atom(F, _, _, _, shakespeare), directory_file_path(D, F, P) ),
           lire_paires(P, L, lib)).
charger_kw(Data) :-
    langues_kw(Ls),
    forall(( member(L, Ls), format(atom(D), "~w/kw/~w", [Data, L]), directory_files(D, Fs), member(F, Fs), sub_atom(F, _, _, 0, '.txt'),
             \+ sub_atom(F, _, _, _, keys), \+ sub_atom(F, _, _, _, refs), directory_file_path(D, F, P) ),
           lire_paires(P, L, kw)).
lire_paires(P, L, Kind) :- setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lp(S, L, Kind), close(S)).
lp(S, L, Kind) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   sub_string(Ln, B, 1, A, "|") -> sub_string(Ln, 0, B, _, N0), B1 is B + 1, sub_string(Ln, B1, A, 0, T0),
        atom_string(N, N0), atom_string(T, T0), G =.. [Kind, N, L, T], assertz(G), fail
    ;   fail
    ).

% --- Populations ------------------------------------------------------------------------------------------------------------------
% pop(Nom, Langue, N)
pop(and_classe, L, N) :- row(N, L, classe, compilee, _, Fl, _, _, _), memberchk(coord_et, Fl).
pop(perdu_plein_classe_scene, L, N) :- row(N, L, T, compilee, _, Fl, _, _, _), memberchk(T, [classe, scene]), memberchk(perdu_plein, Fl).
pop(statut_different, L, N) :- row(N, L, _, compilee, _, _, _, _, _), L2 = fr, L == en, row(N, L2, _, St, _, _, _, _, _), St \== compilee.
pop(statut_different, L, N) :- L == fr, row(N, fr, _, compilee, _, _, _, _, _), row(N, en, _, St, _, _, _, _, _), St \== compilee.
pop(connecteur_different, L, N) :- member(L, [en, fr]), row(N, en, _, compilee, Te, _, _, _, _), row(N, fr, _, compilee, Tf, _, _, _, _), Te \== Tf.
pop(gabarit_suffixe, L, N) :- row(N, L, gabarit, compilee, _, Fl, _, _, _), memberchk(notation_suffixe_apres_nom, Fl).

noms_pop([and_classe, perdu_plein_classe_scene, statut_different, connecteur_different, gabarit_suffixe]).

ordre(N, K) :- graine(G), atomic_list_concat([G, '|', N], X), sha_hash(X, H, [algorithm(sha256)]), hash_atom(H, K).
pop_triee(Pop, L, Ns) :-
    findall(K-N, ( pop(Pop, L, N), ordre(N, K) ), Ps0), sort(Ps0, Ps), pairs_values(Ps, Ns).

% --- Rapport ----------------------------------------------------------------------------------------------------------------------
rapport(S) :-
    format(S, "# Ressources pour lever les ambiguïtés : comptes (script 04_ressources.pl)~n~n", []),
    format(S, "Graine d'ordre des exemples : `~w` (sha256 de GRAINE|N, ordre croissant).~n~n", [oedipamaas_compilation_A_20261214]),
    resume_ressources(S),
    forall(( noms_pop(Ps), member(Pop, Ps), member(L, [en, fr]) ), mesure_pop(S, Pop, L)),
    exemples(S).

resume_ressources(S) :-
    format(S, "## Les ressources~n~n| langue | libellés (txt) | notations avec libellé | mots clés (kw) | notations avec mot clé |~n|---|---|---|---|---|~n", []),
    langues(Ls),
    forall(member(L, Ls),
           ( aggregate_all(count, lib(_, L, _), A), aggregate_all(count, N, lib(N, L, _), B),
             aggregate_all(count, kw(_, L, _), C), aggregate_all(count, N, kw(N, L, _), D),
             format(S, "| ~w | ~d | ~d | ~d | ~d |~n", [L, A, B, C, D]) )),
    aggregate_all(count, lib(_, en, _), _),
    format(S, "~n", []).

mesure_pop(S, Pop, L) :-
    pop_triee(Pop, L, Ns), length(Ns, Nb),
    format(S, "## Population `~w`, langue ~w : ~d notations~n~n", [Pop, L, Nb]),
    (   Nb =:= 0 -> true
    ;   multilingue(S, Pop, L, Ns, Nb), mots_cles(S, L, Ns, Nb), hierarchie(S, Pop, L, Ns, Nb)
    ).

% (a) les autres langues : disponibilité, différence avec la langue de la ligne, structure
multilingue(S, Pop, L, Ns, Nb) :-
    langues(Ls0), exclude(==(L), Ls0, Ls),
    format(S, "### Libellés des autres langues~n~n| langue | présent | texte différent de ~w | plus de « ; » que ~w | sans coordonnant de la langue (pertinent pour and_classe seulement) | texte égal à l'anglais (repli probable) |~n|---|---|---|---|---|---|~n", [L, L]),
    ( Pop == and_classe -> true ; true ),
    forall(member(Lg, Ls),
           ( aggregate_all(count, ( member(N, Ns), lib(N, Lg, _) ), P),
             aggregate_all(count, ( member(N, Ns), lib(N, Lg, T), lib(N, L, T0), T \== T0 ), D),
             aggregate_all(count, ( member(N, Ns), lib(N, Lg, T), lib(N, L, T0), pv(T, A), pv(T0, B), A > B ), V),
             aggregate_all(count, ( member(N, Ns), lib(N, Lg, T), \+ a_coordonnant(Lg, T) ), SC),
             aggregate_all(count, ( member(N, Ns), lib(N, Lg, T), lib(N, en, Te), T == Te ), Eg),
             format(S, "| ~w | ~d | ~d | ~d | ~d | ~d |~n", [Lg, P, D, V, SC, Eg]) )),
    format(S, "~n(Effectif de la population : ~d.)~n~n", [Nb]).
pv(T, N) :- atomic_list_concat(Ps, ';', T), length(Ps, K), N is K - 1.
a_coordonnant(Lg, T) :-
    downcase_atom(T, Tl), coordonnant(Lg, Cs),
    split_string(Tl, " ,;:()'\"/.", "", Ws0), exclude(==(""), Ws0, Ws),
    member(C, Cs),
    (   sub_atom(C, 0, 1, _, X), char_code(X, Code), Code >= 128 -> sub_atom(Tl, _, _, _, C)
    ;   atom_string(C, Cs1), memberchk(Cs1, Ws)
    ), !.
coordonnant(en, [and, 'and/or']). coordonnant(fr, [et]). coordonnant(de, [und]). coordonnant(es, [y, e]). coordonnant(it, [e, ed]).
coordonnant(nl, [en]). coordonnant(pt, [e]). coordonnant(pl, [i, oraz]). coordonnant(fi, [ja]). coordonnant(hu, ['és']). coordonnant(cz, [a, i]).
coordonnant(zh, ['和', '与', '及', '以及', '跟']). coordonnant(jp, ['と', 'や', '及び', 'および']).

% (b) les mots clés : une notation sans mot clé, avec un seul, avec plusieurs
mots_cles(S, L, Ns, Nb) :-
    format(S, "### Mots clés (langue ~w)~n~n", [L]),
    aggregate_all(count, N, ( member(N, Ns), kw(N, L, _) ), A), aggregate_all(count, N, ( member(N, Ns), findall(K, kw(N, L, K), Ks), length(Ks, C), C >= 2 ), B),
    format(S, "- notations avec au moins un mot clé en ~w : ~d / ~d ; avec au moins deux : ~d~n~n", [L, A, Nb, B]).

% (c) la hiérarchie : le texte du parent et des ancêtres
hierarchie(S, Pop, L, Ns, Nb) :-
    format(S, "### Hiérarchie (arbre:parent/2)~n~n", []),
    aggregate_all(count, N, ( member(N, Ns), arbre:parent(N, _) ), AP),
    aggregate_all(count, N, ( member(N, Ns), arbre:parent(N, P), lib(P, L, _) ), AT),
    format(S, "- notations avec un parent : ~d / ~d ; dont le parent a un libellé en ~w : ~d~n", [AP, Nb, L, AT]),
    (   memberchk(Pop, [perdu_plein_classe_scene]) ->
        aggregate_all(count, N, ( member(N, Ns), perdus_de(N, L, Ws), member(W, Ws), arbre:parent(N, P), lib(P, L, Tp), mot_dans(W, Tp) ), A1),
        aggregate_all(count, N, ( member(N, Ns), perdus_de(N, L, Ws), member(W, Ws), arbre:ancetre(N, An), lib(An, L, Tp), mot_dans(W, Tp) ), A2),
        format(S, "- notations dont un mot plein perdu figure dans le libellé du parent : ~d ; dans celui d'un ancêtre (à un niveau quelconque) : ~d~n", [A1, A2])
    ;   true ),
    (   memberchk(Pop, [and_classe]) ->
        aggregate_all(count, N, ( member(N, Ns), arbre:parent(N, P), lib(P, L, Tp), a_coordonnant(L, Tp) ), B1),
        aggregate_all(count, N, ( member(N, Ns), arbre:parent(N, P), lib(P, L, Tp), sub_atom(Tp, _, _, _, ',') ), B2),
        format(S, "- notations dont le parent contient lui-même un coordonnant : ~d ; une virgule : ~d~n", [B1, B2])
    ;   true ),
    format(S, "~n", []).
perdus_de(N, L, Ws) :-
    row(N, L, _, _, _, _, Pe, _, _), split_string(Pe, ",", "", Ps), findall(W, ( member(P, Ps), sub_string(P, 0, 5, _, "hors:"), split_string(P, ":", "", [_, Pos, W0|_]), Pos \== "adp", atom_string(W1, W0), downcase_atom(W1, W) ), Ws), Ws \== [].
mot_dans(W, T) :- downcase_atom(T, Tl), atom_length(W, Lw), Lw >= 3, sub_atom(Tl, B, Lw, A, W), mot_borne(Tl, B, Lw, A), !.
mot_borne(T, B, _, A) :- ( B =:= 0 -> true ; B1 is B - 1, sub_atom(T, B1, 1, _, C), \+ char_type(C, alpha) ), ( A =:= 0 -> true ; sub_atom(T, _, 1, A1, X), A1 =:= A - 1, \+ char_type(X, alpha) ).

% --- Exemples (les 8 premiers de chaque population, langue de la population) ------------------------------------------------------
exemples(S) :-
    format(S, "## Exemples (8 premiers par population, ordre sha256)~n~n", []),
    forall(( noms_pop(Ps), member(Pop, Ps), member(L, [en, fr]) ),
           ( pop_triee(Pop, L, Ns), length(Ns, Nb), prefixe(8, Ns, Es),
             format(S, "### ~w (~w), ~d notations~n~n", [Pop, L, Nb]),
             forall(member(N, Es), exemple(S, L, N)) )).
prefixe(K, L, P) :- length(P, K), append(P, _, L), !.
prefixe(_, L, L).
exemple(S, L, N) :-
    format(S, "- **~w** (ligne ~w)~n", [N, L]),
    forall(( row(N, Lg, T, St, Top, _, Pe, _, _), member(Lg, [en, fr]) ), format(S, "  - ~w : type ~w, statut ~w, tête ~w, perdus `~w`~n", [Lg, T, St, Top, Pe])),
    langues(Ls),
    forall(( member(Lg, Ls), lib(N, Lg, T) ), format(S, "  - ~w : ~w~n", [Lg, T])),
    forall(( member(Lg, [en, fr]), findall(K, kw(N, Lg, K), Ks), Ks \== [] ), ( atomic_list_concat(Ks, ' | ', Kj), format(S, "  - mots clés ~w : ~w~n", [Lg, Kj]) )),
    (   arbre:parent(N, P) -> ( lib(P, L, Tp) -> true ; Tp = '?' ), format(S, "  - parent ~w : ~w~n", [P, Tp]),
        ( arbre:parent(P, Q), lib(Q, L, Tq) -> format(S, "  - grand-parent ~w : ~w~n", [Q, Tq]) ; true )
    ;   true ).
