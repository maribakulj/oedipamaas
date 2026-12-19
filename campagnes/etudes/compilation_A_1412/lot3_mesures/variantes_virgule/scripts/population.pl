/*  population.pl : sur toutes les lignes candidates (tout statut), la part des paires communes dans D, et le croisement avec
    C16 (genitif_lu_comme_identite) et C17 (absolue_lue_comme_apposition) du lot 2. Réutilise domaine.pl sans son main.
        swipl -q -f none population.pl -- CANDIDATES SORTIE_TSV */
:- initialization(principal, main).
:- encoding(utf8).
:- include(domaine_predicats).

principal :- current_prolog_flag(argv, [C, Out]),
    load_files(C, [module(user)]),
    open(Out, write, O, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tX\tY\tcondition\tc16\tc17~n", []),
    forall(cand(N, L, St, Rs, Qs, _Qn, _Lib, _Ps, Ts),
           ( ( participes(N, L, Parts) -> true ; Parts = [] ), b_setval(participes, Parts), ligne_contexte(N, L, Rs),
             paires_m1b(Qs, Ps), include(commune(Qs), Ps, Pc),
             forall(member(X-Y, Pc),
                    ( condition_d(L, Qs, Ts, X-Y, R),
                      ( ( memberchk(genitif_lu_comme_identite(X, Y), Rs) ; memberchk(genitif_lu_comme_identite(Y, X), Rs) ) -> C16 = 1 ; C16 = 0 ),
                      ( ( memberchk(absolue_lue_comme_apposition(X, Y), Rs) ; memberchk(absolue_lue_comme_apposition(Y, X), Rs) ) -> C17 = 1 ; C17 = 0 ),
                      format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, St, X, Y, R, C16, C17]) )) )),
    close(O).
