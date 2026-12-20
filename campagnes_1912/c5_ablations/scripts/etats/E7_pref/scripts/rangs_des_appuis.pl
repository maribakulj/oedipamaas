/*  Les rangs des appuis lexicaux (ablation A-pref, campagne c5 du 19/12 ; docs/mesures/CAMPAGNE_C5_1912.md, § 3 ; docs/POLITIQUE_PREFERENCE.md, §§ 7.2, 7.3).
    Outil de mesure hors du dépôt, en Prolog (le rang se lit avec les fonctions du moteur : clés de K, index) ; code chargé : celui de /home/user/wt/E7 (853b607).

        swipl rangs_des_appuis.pl BASE APPUIS.jsonl SORTIE.jsonl

    BASE         le dossier de la base : BASE/rangs_sens.pl est CONTROLÉ (empreinte du code : preference:preparer_politique/3 de rang_traduction_cumule, aucun repli) puis lu.
    APPUIS.jsonl une ligne par appui distinct : {"lt":..,"cat":..,"w":..,"s0":..} (langue du texte, catégorie de l'atome, mot du texte, sens témoin).
    SORTIE.jsonl les mêmes champs + `rang` (entier : le plus petit rang de l'index sous l'une des clés de W, comme la clé de la politique, § 7.2 ; null : le sens n'a PAS de rang) ;
                 `cles` : les clés de recherche de W (k/cles.pl:cles_du_lemme/2, celles de K et de l'index) ; `base_du_rang` : la base du rang minimal (trad(E) ou lemme).
    Le rang vient de preference:rang_du_sens/5 (le prédicat que la clé de la politique appelle) ; aucune règle n'est refaite. Un appui sans rang reste null : il n'est pas de rang 1. */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/wt/E7/oedipamaas/socle')).
:- use_module(socle(preference)).
:- use_module('/home/user/wt/E7/oedipamaas/k/cles', [cles_du_lemme/2]).
:- use_module(library(json)).
:- use_module(library(aggregate)).

main :-
    current_prolog_flag(argv, [Base, Entree, Sortie]),
    preference:controler_registre,
    preference:preparer_politique(rang_traduction_cumule, Base, Desc),
    format(user_error, "index : ~w~n", [Desc.index.sha256]),
    setup_call_cleanup(open(Entree, read, In, [encoding(utf8)]), lire(In, Js), close(In)),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
                       forall(member(J, Js), ( ecrire(J, Out) )), close(Out)),
    length(Js, N), format(user_error, "~d appuis~n", [N]).

lire(In, Js) :-
    read_line_to_string(In, L),
    (   L == end_of_file -> Js = []
    ;   L == "" -> lire(In, Js)
    ;   atom_json_dict(L, J, []), Js = [J|R], lire(In, R)
    ).

ecrire(J, Out) :-
    atom_string(LT, J.lt), atom_string(Cat, J.cat), atom_string(W, J.w), ( number_string(S0, J.s0) -> true ; atom_string(S0, J.s0) ),   % K : les nœuds sont des entiers (convention wn30_pos_offset)
    cles_du_lemme(W, Cles),
    (   preference:rang_du_sens(LT, Cat, W, S0, R) -> true ; R = null ),
    (   R \== null
    ->  findall(B, ( member(Cle, Cles), rangs_sens:rang_sens(LT, Cat, Cle, S0, R, B0), format(string(B), "~w", [B0]) ), Bs0), sort(Bs0, Bs)
    ;   Bs = []
    ),
    findall(CS, ( member(C, Cles), atom_string(C, CS) ), CsS),
    json_write_dict(Out, J.put(_{rang: R, cles: CsS, base_du_rang: Bs}), [width(0)]), nl(Out).
