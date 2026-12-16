% swipl compare.pl AVANT.pl APRES.pl SORTIE_DIR
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- dynamic av/9, ap/9.

lire(F, Pred) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)
    ->  G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I)
    ).

main :-
    current_prolog_flag(argv, [A, B, Dir]),
    lire(A, av), lire(B, ap),
    aggregate_all(count, av(_,_,_,_,_,_,_,_,_), Na), aggregate_all(count, ap(_,_,_,_,_,_,_,_,_), Nb),
    format("lignes: avant ~w, apres ~w~n", [Na, Nb]), Na == Nb,
    directory_file_path(Dir, 'transitions.tsv', F1),
    % transitions
    findall(St0-St1, ( av(I,_,_,_,_,_,St0,_,_), ap(I,_,_,_,_,_,St1,_,_) ), Ts), msort(Ts, Tss), clumped(Tss, Cl),
    open(F1, write, O1, [encoding(utf8)]),
    forall(member((A0-A1)-K, Cl), format(O1, "~w\t~w\t~w~n", [A0, A1, K])), close(O1),
    forall(member((A0-A1)-K, Cl), format("transition ~w -> ~w : ~w~n", [A0, A1, K])),
    % violations
    findall(I-V, ( av(I,N,L,T,S,Ne,St0,Rs0,Fa), ap(I,N2,L2,T2,S2,Ne2,St1,Rs1,Fa2), violation(N-L-T-S-Ne-St0-Rs0-Fa, N2-L2-T2-S2-Ne2-St1-Rs1-Fa2, V) ), Vs),
    length(Vs, NV), format("violations: ~w~n", [NV]),
    directory_file_path(Dir, 'violations.tsv', F2), open(F2, write, O2, [encoding(utf8)]),
    forall(( member(I-V, Vs), av(I,N,L,_,_,_,_,_,_) ), format(O2, "~w\t~w\t~w\t~q~n", [I, N, L, V])), close(O2),
    % raisons ajoutees par (langue, raison)
    findall(L-R, ( av(I,_,L,_,_,_,compilee,Rs0,_), ap(I,_,_,_,_,_,St1,Rs1,_), St1 \== compilee, member(R0, Rs1), \+ memberchk(R0, Rs0), nom_raison(R0, R) ), Rl),
    msort(Rl, Rls), clumped(Rls, Rc),
    directory_file_path(Dir, 'raisons_par_langue.tsv', F3), open(F3, write, O3, [encoding(utf8)]),
    forall(member((L-R)-K, Rc), format(O3, "~w\t~w\t~w~n", [R, L, K])), close(O3),
    % compilations passees de compilee a non-compilee, par langue
    findall(L, ( av(I,_,L,_,_,_,compilee,_,_), ap(I,_,_,_,_,_,St1,_,_), St1 \== compilee ), Ll), msort(Ll, Lls), clumped(Lls, Lc),
    format("passages compilee -> autre, par langue: ~w~n", [Lc]),
    % unites portant chaque raison nouvelle (par langue) et exclusivement
    directory_file_path(Dir, 'unites_par_raison.tsv', F4), open(F4, write, O4, [encoding(utf8)]),
    findall(L-R, ( av(I,_,L,_,_,_,compilee,Rs0,_), ap(I,_,_,_,_,_,St1,Rs1,_), St1 \== compilee, member(R0, Rs1), \+ memberchk(R0, Rs0), nom_raison(R0, R) ), P0),
    sort(P0, P1), forall(member(L-R, P1), true),
    findall(L-R-I, ( av(I,_,L,_,_,_,compilee,Rs0,_), ap(I,_,_,_,_,_,St1,Rs1,_), St1 \== compilee, member(R0, Rs1), \+ memberchk(R0, Rs0), nom_raison(R0, R) ), P2),
    sort(P2, P3), pairs_keys(P3, K3), msort(K3, K4), clumped(K4, Cu),
    forall(member((L-R)-K, Cu), format(O4, "~w\t~w\t~w~n", [R, L, K])), close(O4),
    % compilee -> compilee changees
    findall(I, ( av(I,_,_,_,_,_,compilee,_,_), ap(I,_,_,_,_,_,compilee,_,_), \+ ( av(I,N,L,T,S,Ne,St,Rs,Fa), ap(I,N,L,T,S,Ne,St,Rs,Fa) ) ), Ch),
    length(Ch, NCh), format("compilee -> compilee modifiees: ~w~n", [NCh]),
    % devenues compilee
    findall(I-N-L, ( ap(I,N,L,_,_,_,compilee,_,_), av(I,_,_,_,_,_,St0,_,_), St0 \== compilee ), Dv),
    length(Dv, NDv), format("devenues compilee: ~w~n", [NDv]),
    directory_file_path(Dir, 'devenues_compilee.tsv', F5), open(F5, write, O5, [encoding(utf8)]),
    forall(member(I-N-L, Dv), format(O5, "~w\t~w\t~w~n", [I, N, L])), close(O5).

nom_raison(R, N) :- compound(R), !, functor(R, N, _).
nom_raison(R, R).

% une violation de l'invariant : (1) hors compilee avant, une ligne qui change ; (2) compilee -> compilee, qui change ;
% (3) compilee -> non compilee : la requete change, ou les raisons d'avant ne sont pas un prefixe
violation(Av, Ap, V) :-
    Av = N-L-T-S-Ne-St0-Rs0-Fa, Ap = N2-L2-T2-S2-Ne2-St1-Rs1-Fa2,
    (   N-L \== N2-L2 -> V = ligne_decalee
    ;   St0 \== compilee -> ( Av \== Ap -> V = ligne_non_compilee_modifiee ; fail )
    ;   St1 == compilee -> ( Av \== Ap -> V = compilee_modifiee ; fail )
    ;   St1 == non_prise_en_charge -> ( ( S2 \== aucune ; Ne2 \== aucune ) -> V = non_prise_avec_requete ; fail )
    ;   ( T \== T2 -> V = type_change ; S \== S2 -> V = suffisante_change ; Ne \== Ne2 -> V = necessaire_change
        ; Fa \== Fa2 -> V = famille_change ; \+ append(Rs0, _, Rs1) -> V = raisons_non_prefixe ; fail )
    ).
