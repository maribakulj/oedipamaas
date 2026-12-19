/* c9f.pl : effet sur compilee d'un rejeu de C9 après la fusion, sur l'index d'après la suite (Q_s fusionnées), pour les
   notations dont au moins une langue porte apposition_fusionnee. (b) signature C9 telle quelle ; (bq) signature sur la
   forme quotient (classes de meme contractées des deux côtés ; relation|role). Mesure structurelle.
   swipl -q -f none c9f.pl -- INDEX_APRES */
:- initialization(main, main).
:- use_module(library(occurs)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ugraphs)).
:- dynamic l/5.
vars(Q, Vs) :- findall(V, sub_term(v(V), Q), Vs0), sort(Vs0, Vs).
rel(Q, Ps, R) :- ( ( sub_term(T, Q), compound(T), functor(T, P, _), memberchk(P, Ps) ) -> R = oui ; R = non ).
genre(Q, G) :- ( Q = ou(_) -> G = ou ; Q = et(_) -> G = et ; G = atome ).
sig(Q, s(G, NV, R)) :- genre(Q, G), vars(Q, Vs), length(Vs, NV), rel(Q, [relation, role, meme], R).
qsig(Q, s(G, NC, R)) :- genre(Q, G), vars(Q, Vs), findall(A-B, sub_term(meme(v(A), v(B)), Q), Es0),
    findall(B-A, member(A-B, Es0), Es1), append(Es0, Es1, Es), vertices_edges_to_ugraph(Vs, Es, Gr), comp(Vs, Gr, [], 0, NC),
    rel(Q, [relation, role], R).
comp([], _, _, N, N).
comp([V|Vs], Gr, Vu, N0, N) :- ( memberchk(V, Vu) -> comp(Vs, Gr, Vu, N0, N) ; reachable(V, Gr, Rs), append(Vu, Rs, Vu1), N1 is N0 + 1, comp(Vs, Gr, Vu1, N1, N) ).
div(s(G1, V1, R1), s(G2, V2, R2)) :- ( memberchk(G1-G2, [ou-et, et-ou]) ; R1 \== R2 ; V1 =\= V2 ), !.
fz(Rs, F) :- ( memberchk(apposition_fusionnee(_, _, _), Rs) -> F = fusionnee ; F = non_fusionnee ).
main([Idx]) :-
    open(Idx, read, St, [encoding(utf8)]),
    repeat, read_term(St, T, []),
    ( T == end_of_file -> ! ; T = requete_compilee(N, L, _, requete(_, Q), _, S, Rs, _), memberchk(S, [compilee, partielle]) -> assertz(l(N, L, Q, S, Rs)), fail ; fail ),
    close(St),
    findall(N, ( l(N, L, _, _, Rs), memberchk(apposition_fusionnee(_, _, _), Rs) ), Ns0), sort(Ns0, Ns), length(Ns, NN),
    format("notations a fusion (ligne compilee ou partielle) : ~w~n", [NN]),
    forall(( member(N, Ns), once(l(N, en, Qe, Se, Re)), once(l(N, fr, Qf, Sf, Rf)) ),
           (   sig(Qe, A), sig(Qf, B), ( div(A, B) -> Db = div ; Db = egale ),
               qsig(Qe, C), qsig(Qf, D), ( div(C, D) -> Dq = div ; Dq = egale ),
               fz(Re, Fe), fz(Rf, Ff),
               ( memberchk(divergence_des_langues, Re) -> Deja = deja_c9 ; Deja = '-' ),
               format("~w\ten ~w ~w\tfr ~w ~w\tb ~w\tbq ~w\t~w~n", [N, Se, Fe, Sf, Ff, Db, Dq, Deja]) )).
