:- initialization(principal, main).
:- encoding(utf8).
:- include(domaine_predicats).
principal :- current_prolog_flag(argv, [C]), load_files(C, [module(user)]),
    findall(K, ( cand(N, L, St, Rs, Qs, _, _, _, Ts), memberchk(St, [compilee]),
                 ( participes(N, L, Parts) -> true ; Parts = [] ), b_setval(participes, Parts), ligne_contexte(N, L, Rs),
                 paires_m1b(Qs, Ps), include(commune(Qs), Ps, Pc), member(X-Y, Pc), condition_d(L, Qs, Ts, X-Y, dans_d),
                 pos(Y, P, J), ( member(t(P, _, _, _, _, J, D), Ts), base(D, B), \+ memberchk(B, [det, punct]) -> K = y_avec_dependant ; K = y_nu ) ), Ks),
    msort(Ks, S), clumped(S, Cl), print(Cl), nl.
