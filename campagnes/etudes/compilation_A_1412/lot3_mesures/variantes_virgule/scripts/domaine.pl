/*  domaine.pl : le domaine D de la règle renforcee(variantes_virgule) (F-34), évalué sur les lignes candidates
    (extraire.pl), et les sources de l'option (c). Lecture seule ; aucune connaissance K n'est chargée.

        swipl -q -f none domaine.pl -- CANDIDATES MOTS_CLES_ET_LIBELLES SORTIE_DIR

    Définitions (PREUVE_VARIANTES_VIRGULE.md, § 3) :
      paire M1b     : meme(X, Y) de Q_s, X et Y ont chacun au moins un atome type/2 (motifs.pl, M1b) ;
      paire commune : paire M1b dont ni X ni Y n'a d'atome nom/2 ; sinon paire « nom » (relève de M1) ;
      X, Y          : pris dans l'ordre du libellé (comme C16, C17 : P-3, P-10) ;
      D(X, Y)       : d1 à d9 (ci-dessous) ;
      ligne dans D  : ligne compilee dont toutes les paires communes sont dans D, et qui en a au moins une.
    Le jeton est t(P, I, Forme, Lemme, Pos, Tete, Dep) (lecture brute ; pour une ligne compilee, la lecture corrigée n'en diffère
    que par des lemmes verbaux : D ne lit aucun lemme). */
:- initialization(main, main).
:- encoding(utf8).
:- include(domaine_predicats).

% ---------------------------------------------------------------- sortie
main([C, KL, Dir]) :-
    load_files(C, [module(user)]), load_files(KL, [module(user)]),
    directory_file_path(Dir, 'lignes_m1b_compilee.tsv', F1),
    directory_file_path(Dir, 'paires_communes.tsv', F2),
    open(F1, write, O1, [encoding(utf8)]), open(F2, write, O2, [encoding(utf8)]),
    format(O1, "notation\tlangue\tclasse\tcondition\tsource_s1\tsource_s1x\tsource_s2\tsource_s3\tlibelle~n", []),
    format(O2, "notation\tlangue\tX\tY\tmot_X\tmot_Y\tcondition\ttoutes_conditions_echouees~n", []),
    forall(cand(N, L, compilee, Rs, Qs, _Qn, Lib, _Ps, Ts),
           ( ( participes(N, L, Parts) -> true ; Parts = [] ), b_setval(participes, Parts), ligne_contexte(N, L, Rs),
             classe_ligne(L, Qs, Ts, Cl, Det),
             ( Cl = hors_d(R) -> Cl0 = hors_d ; Cl0 = Cl, R = '' ),
             ( Cl == dans_d, source_s1(N, L) -> S1 = 1 ; S1 = 0 ),
             ( Cl == dans_d, source_s1x(N, L) -> S1x = 1 ; S1x = 0 ),
             ( Cl == dans_d, source_s2(N, L, Ls2) -> atomic_list_concat(Ls2, ',', S2) ; S2 = '' ),
             ( Cl == dans_d, member(X-Y-dans_d, Det), mot_var(Ts, X, FX), mot_var(Ts, Y, FY), source_s3(N, L, FX, FY) -> S3 = 1 ; S3 = 0 ),
             format(O1, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, Cl0, R, S1, S1x, S2, S3, Lib]),
             forall(member(X-Y-Rp, Det), ( mot_var(Ts, X, FX2), mot_var(Ts, Y, FY2),
                                            echecs_d(L, Qs, Ts, X-Y, Es), atomic_list_concat(Es, ',', Es1),
                                            format(O2, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, X, Y, FX2, FY2, Rp, Es1]) )) )),
    close(O1), close(O2).

mot_var(Ts, V, F) :- ( pos(V, P, I), jeton(Ts, P, I, t(_, _, F, _, _, _, _)) -> true ; F = '?' ).
