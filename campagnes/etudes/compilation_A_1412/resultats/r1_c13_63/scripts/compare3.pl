% swipl compare3.pl -- AVANT.pl APRES.pl SORTIE_DIR
% Comptes par raison PROPRE et par raison de VOISINAGE (C8 collision_de_soeurs, C9 divergence_des_langues) ; la raison primaire d'une ligne
% est sa première raison propre (dans l'ordre de la liste des raisons de l'index ; les notes d'analyse ne sont pas des raisons).
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- dynamic av/6, ap/6.

lire(F, Pred) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, _Ty, _Su, _Ne, St, Rs, _Fa)
    ->  G =.. [Pred, I, N, L, St, Rs, 0], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I)
    ).

voisinage(collision_de_soeurs(_)).
voisinage(divergence_des_langues).
note(lemme_corrige(_, _, _)).
note(gerondif_non_reecrit(_)).
nom_raison(R, N) :- compound(R), !, functor(R, N, _).
nom_raison(R, R).
propres(Rs, Ps) :- findall(N, ( member(R, Rs), \+ voisinage(R), \+ note(R), nom_raison(R, N) ), Ps).
voisins(Rs, Vs) :- findall(N, ( member(R, Rs), voisinage(R), nom_raison(R, N) ), Vs0), sort(Vs0, Vs).
primaire(Rs, P) :- ( propres(Rs, [P|_]) -> true ; voisins(Rs, [V|_]) -> atom_concat(voisinage_seul_, V, P) ; P = aucune ).

main :-
    current_prolog_flag(argv, [A, B, Dir]),
    lire(A, av), lire(B, ap),
    directory_file_path(Dir, 'raisons_propres_voisinage.tsv', F),
    open(F, write, O, [encoding(utf8)]),
    format(O, "# index après : ~w~n# colonnes : section, langue, statut, raison, nombre de lignes~n", [B]),
    % lignes par statut
    forall(( member(L, [en, fr]), member(St, [compilee, partielle, non_prise_en_charge, invalide]) ),
           ( aggregate_all(count, ap(_,_,L,St,_,_), K), format(O, "statut\t~w\t~w\t-\t~w~n", [L, St, K]) )),
    % lignes portant la raison propre R (une ligne compte une fois par raison)
    findall(L-St-R, ( ap(_,_,L,St,Rs,_), propres(Rs, Ps0), sort(Ps0, Ps), member(R, Ps) ), P1), msort(P1, P2), clumped(P2, P3),
    forall(member((L-St-R)-K, P3), format(O, "propre_unites\t~w\t~w\t~w\t~w~n", [L, St, R, K])),
    findall(L-St-R, ( ap(_,_,L,St,Rs,_), voisins(Rs, Vs), member(R, Vs) ), V1), msort(V1, V2), clumped(V2, V3),
    forall(member((L-St-R)-K, V3), format(O, "voisinage_unites\t~w\t~w\t~w\t~w~n", [L, St, R, K])),
    findall(L-St-P, ( ap(_,_,L,St,Rs,_), St \== compilee, primaire(Rs, P) ), Q1), msort(Q1, Q2), clumped(Q2, Q3),
    forall(member((L-St-P)-K, Q3), format(O, "primaire\t~w\t~w\t~w\t~w~n", [L, St, P, K])),
    % partielle dont la seule raison propre est R ("raison seule") et sans voisinage
    findall(L-R, ( ap(_,_,L,partielle,Rs,_), propres(Rs, Ps0), sort(Ps0, [R]), voisins(Rs, []) ), S1), msort(S1, S2), clumped(S2, S3),
    forall(member((L-R)-K, S3), format(O, "raison_propre_seule_sans_voisinage\t~w\tpartielle\t~w\t~w~n", [L, R, K])),
    findall(L-R, ( ap(_,_,L,partielle,Rs,_), propres(Rs, Ps0), sort(Ps0, [R]) ), T1), msort(T1, T2), clumped(T2, T3),
    forall(member((L-R)-K, T3), format(O, "raison_propre_seule\t~w\tpartielle\t~w\t~w~n", [L, R, K])),
    % effet : lignes compilee -> non compilee, par raison primaire (après) et par raison propre portée
    findall(L-P, ( av(I,_,L,compilee,_,_), ap(I,_,_,St1,Rs1,_), St1 \== compilee, primaire(Rs1, P) ), E1), msort(E1, E2), clumped(E2, E3),
    forall(member((L-P)-K, E3), format(O, "effet_primaire\t~w\tcompilee->autre\t~w\t~w~n", [L, P, K])),
    findall(L-R-I, ( av(I,_,L,compilee,_,_), ap(I,_,_,St1,Rs1,_), St1 \== compilee, propres(Rs1, Ps0), sort(Ps0, Ps), member(R, Ps) ), E4), sort(E4, E5),
    pairs_keys(E5, E6), msort(E6, E7), clumped(E7, E8),
    forall(member((L-R)-K, E8), format(O, "effet_propre_unites\t~w\tcompilee->autre\t~w\t~w~n", [L, R, K])),
    findall(L-R-I, ( av(I,_,L,compilee,_,_), ap(I,_,_,St1,Rs1,_), St1 \== compilee, voisins(Rs1, Vs), member(R, Vs) ), E9), sort(E9, E10),
    pairs_keys(E10, E11), msort(E11, E12), clumped(E12, E13),
    forall(member((L-R)-K, E13), format(O, "effet_voisinage_unites\t~w\tcompilee->autre\t~w\t~w~n", [L, R, K])),
    % avant -> après : lignes dont l'ensemble des raisons propres a gagné R (toute ligne non compilee avant)
    findall(L-R-I, ( av(I,_,L,_,Rs0,_), ap(I,_,_,_,Rs1,_), propres(Rs0, P0), propres(Rs1, P1x), member(R, P1x), \+ memberchk(R, P0) ), G1), sort(G1, G2),
    pairs_keys(G2, G3), msort(G3, G4), clumped(G4, G5),
    forall(member((L-R)-K, G5), format(O, "gagne_propre_unites\t~w\ttoute_ligne\t~w\t~w~n", [L, R, K])),
    close(O).
