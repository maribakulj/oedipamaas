/*  La sonde des connaissances (27/11) : pour chaque atome manquant d'un échec de l'expérience croisée, ce que K sait.
        swipl outils/croise/sonder.pl BASE ECHECS.json FAITS_REFERENCE.json SORTIE.json
                                     [--k historique|DOSSIER [--k-convention d30] [--k-essai]] [--ecraser]
    À l'interface du noyau 0.4 (docs/NOYAU_0_4.md, § 1 et § 3.1) : K à sens/4 (langue, catégorie, mot, nœud) et le lien positif
    de la satisfaction (nœuds du type, chemin canonique), le K étant choisi comme les autres outils de mesure
    (outils/noyau/choix_k.pl ; défaut : l'adaptateur du K historique, sans convention). Les mots du graphe et le mot demandé se lisent
    dans la langue du graphe de référence (« langue » de FAITS_REFERENCE.json), la langue du texte et celle de la requête de référence
    étant celle de la fiche. Une sortie qui existe n'est jamais réécrite (sauf --ecraser).
    ECHECS.json : la sortie de outils/croise/diagnostiquer.py (--json) ; FAITS_REFERENCE.json : les graphes de
    référence en assertions (outils/graphes/vers_faits.py).
    Pour chaque atome manquant à lien lexical (type, genre, propriete, evenement, relation) de mot demandé T :
      sens_demande    le nombre de sens que K donne à T dans sa catégorie (0 : T inconnu de K) ;
      mots_du_graphe  pour chaque mot W du graphe de la même catégorie : ses sens (0 : inconnu de K), un lien positif
                      de W vers T (le chemin canonique du premier sens de W qui atteint un nœud de T), `certain` (D30 : tous
                      les sens de W atteignent T) et `faits_certains` (les faits de ce chemin sont tous certains, § 1.2 : le
                      lien ne porte aucune hypothèse de connaissance) ;
      ailleurs        les mots du graphe d'une autre catégorie qui ont le même lemme que T (un prédicat pour un type…).
    Sortie : [{k, genre, notation, langue, k_mode, atomes}] ; un échec sans graphe de référence dans FAITS_REFERENCE.json est une erreur
    (echecs_sans_faits_de_reference), jamais une sonde amputée. Rien n'est jugé ici : la cause est décidée ensuite, cas par cas.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module('../noyau/choix_k').

main :-
    current_prolog_flag(argv, [Base, Echecs, Faits, Sortie|Args]),
    options_k(Args, Opts, Rest),
    ( Rest == [] -> true ; throw(error(usage_incorrect(arguments_inconnus(Rest)), _)) ),
    sortie_neuve(Sortie, Opts),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(codage)), use_module(socle(satisfaction)),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K), k_mode_json(KInfo, Km),
    satisfaction:ouvrir_session(K),
    lire(Echecs, Es), lire(Faits, Fs),
    findall(J, ( member(E, Es), sonder(K, Km, E, Fs, J) ), Js),
    length(Es, NEs), length(Js, NJs),
    ( NEs =:= NJs -> true ; throw(error(echecs_sans_faits_de_reference(NEs, NJs), _)) ),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), json_write_dict(S, Js, [width(140)]), close(S)),
    length(Js, N), format("~d échecs sondés~n", [N]).

lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

sonder(K, Km, E, Fs, _{k: E.k, genre: E.genre, notation: E.notation, langue: L, k_mode: Km, atomes: As}) :-
    once(( member(F, Fs), F.k =:= E.k, F.genre == E.genre )), atom_string(L, F.langue),
    maplist(fait, F.faits, G),
    findall(A, ( member(S, E.manquants), term_string(T, S), sonder_atome(K, L, G, T, A) ), As).

fait(["texte", T], texte(T)) :- !.
fait([F|As], T) :- atom_string(Fa, F), maplist(arg_json, As, Bs), T =.. [Fa|Bs].
arg_json(X, X) :- number(X), !.
arg_json(X, A) :- string(X), !, atom_string(A, X).
arg_json(["cite", X], cite(A)) :- !, atom_string(A, X).
arg_json(L, As) :- is_list(L), !, maplist(arg_json, L, As).

categorie(type(_, T), n, T). categorie(genre(T), n, T). categorie(propriete(_, T), a, T).
categorie(evenement(_, T), v, T). categorie(relation(_, T, _), r, T).
mots(G, n, Ws) :- findall(W, ( member(entite(_, W, _), G), W \== nom_propre ), Ws0), sort(Ws0, Ws).
mots(G, a, Ws) :- findall(W, member(propriete(_, _, W, _), G), Ws0), sort(Ws0, Ws).
mots(G, v, Ws) :- findall(W, member(evenement(_, W, _), G), Ws0), sort(Ws0, Ws).
mots(G, r, Ws) :- findall(W, member(relation(_, _, W, _, _), G), Ws0), sort(Ws0, Ws).

sonder_atome(K, L, G, A, _{atome: As, mot: Ts, categorie: Cs, sens_demande: Nt, mots_du_graphe: Ms, ailleurs: Al}) :-
    categorie(A, Cat, T), !, format(string(As), "~q", [A]), atom_string(T, Ts), atom_string(Cat, Cs),
    nb_sens(K, L, Cat, T, Nt),
    mots(G, Cat, Ws),
    findall(_{mot: Wst, sens: Nw, lien: Ls, certain: Ce, faits_certains: Fc},
            ( member(W, Ws), atom_string(W, Wst), nb_sens(K, L, Cat, W, Nw),
              (   lien_pos(K, L, Cat, W, T, Ch, Fc0) -> format(string(Ls), "~q", [Ch]), Fc = Fc0,
                  ( tous_les_sens_atteignent(K, L, Cat, W, T) -> Ce = true ; Ce = false )
              ;   Ls = null, Ce = null, Fc = null ) ),
            Ms),
    findall(_{categorie: C2s, mot: W2s}, ( member(C2, [n, a, v, r]), C2 \== Cat, mots(G, C2, W2s0), member(W2, W2s0),
                                            meme_lemme(T, W2), atom_string(C2, C2s), atom_string(W2, W2s) ), Al).
sonder_atome(_, _, _, A, _{atome: As, categorie: "sans_lien_lexical"}) :- format(string(As), "~q", [A]).

% les sens de K (K:sens/4, dans la langue L : le mot lui-même n'en fait jamais partie ; le repli D20 est du noyau) : 0 si K ne
% connaît pas le mot
nb_sens(K, L, Cat, W, N) :- findall(S, K:sens(L, Cat, W, S), Ss0), sort(Ss0, Ss), length(Ss, N).

% le lien positif de W vers T (NOYAU 0.4, § 3.1) : les nœuds de T lus dans la langue L, le chemin canonique d'un sens de W vers
% l'un d'eux ; le premier sens (dans l'ordre standard) qui en a un. Ch : la liste des nœuds ; Fc : true si les faits du chemin
% (sens, pas) sont tous certains.
lien_pos(K, L, Cat, W, T, Ch, Fc) :-
    satisfaction:sens_mot(K, L, Cat, W, Ss, k),
    satisfaction:noeuds_type(K, L, Cat, T, Ns, NK),
    member(S0, Ss), satisfaction:chemin_canon(K, S0, k, L, W, Ns, NK, L, Cat, T, Ch), !,
    satisfaction:faits_chemin(K, k, NK, L, L, Cat, W, T, Ch, Fs),
    ( forall(member(F, Fs), satisfaction:fait_certain(K, [], F)) -> Fc = true ; Fc = false ).

% D30 : tous les sens de W atteignent T
tous_les_sens_atteignent(K, L, Cat, W, T) :-
    satisfaction:sens_mot(K, L, Cat, W, Ss, k),
    satisfaction:noeuds_type(K, L, Cat, T, Ns, NK),
    forall(member(S0, Ss), once(satisfaction:chemin_canon(K, S0, k, L, W, Ns, NK, L, Cat, T, _))).
% même lemme, ou l'un préfixe de l'autre sur au moins quatre lettres (singer / sing, death / die n'y sont pas : la
% dérivation n'est pas un préfixe ; elle est relevée par diagnostiquer.py)
meme_lemme(T, W) :- T == W, !.
meme_lemme(T, W) :- atom_length(T, Lt), atom_length(W, Lw), Lt >= 4, Lw >= 4,
    ( sub_atom(T, 0, Lw, _, W) ; sub_atom(W, 0, Lt, _, T) ), !.
