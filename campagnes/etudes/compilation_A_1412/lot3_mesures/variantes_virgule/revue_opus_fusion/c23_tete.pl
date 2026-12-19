/* c23_tete.pl : C23 selon la lettre de SPEC_FUSION_M1.md § 3.1 (conjoints de tête : atteints depuis la racine par des `et`
   seulement ; une ligne peut avoir un `ou` ailleurs), réécrit indépendamment de domaine_m1.pl, pour comparer avec c23.tsv
   (dont c23/2 exige qu'aucun `ou` ne figure dans Q_s). Lecture seule, sans K.
   swipl -q -f none c23_tete.pl -- INDEX SORTIE */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(ugraphs)).

tete(et(Fs), A) :- !, member(F, Fs), tete(F, A).
tete(ou(_), _) :- !, fail.
tete(A, A).

classe(Ms, V, C) :- vertices_edges_to_ugraph([], Ms, G0), ( memberchk(V-_, G0) -> reachable(V, G0, C) ; C = [V] ).

c23(F, R) :-
    findall(A-B, ( tete(F, meme(v(A), v(B))) ), Ms0), findall(B-A, member(A-B, Ms0), Ms1), append(Ms0, Ms1, Ms),
    (   tete(F, distincts(v(A), v(B))), classe(Ms, A, C), memberchk(B, C), R = distincts(A, B)
    ;   tete(F, nombre(v(A), K1)), classe(Ms, A, C), member(B, C), tete(F, nombre(v(B), K2)), K1 \== K2, R = nombre(A, K1, B, K2)
    ).

main([Idx, Out]) :-
    open(Idx, read, S, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tou_dans_qs\ttemoin~n", []),
    repeat, read_term(S, T, []),
    (   T == end_of_file -> !
    ;   T = requete_compilee(N, L, _, requete(_, F), _, St, _, _)
    ->  ( sub_term(ou(_), F) -> Ou = oui ; Ou = non ),
        forall(c23(F, R), format(O, "~w\t~w\t~w\t~w\t~q~n", [N, L, St, Ou, R])), fail
    ;   fail ),
    close(S), close(O).
