% S2 : la règle « bilingue » (compilation.pl, choisir/5, 1re clause) : partenaires, homonymie partagée, éliminations
% suspectes sous 25F (animaux) et 25G (plantes).
:- consult(charger).
autre(en, fr). autre(fr, en).
partenaires(N, L, Ss, Ps) :-
    autre(L, L2), compilation:mots_de(N, L2, Ws2),
    findall(W2, ( member(W2, Ws2), once(( member(S, Ss), compilation:sens_lex(L2, W2, _, S) )) ), Ps0), sort(Ps0, Ps).
lexfiles(Ss, Lfs) :- findall(Lf, ( member(S, Ss), wordnet:lexfile(S, Lf) ), L0), sort(L0, Lfs).
bil(L, N, W, Ss) :- definitions_index:sens(N, L, W, Ss, Os), memberchk(bilingue, Os), Ss \== [].
sous_branche(N, R) :- sub_atom(N, 0, _, _, R).   % préfixe de notation (les sous-notations de R)
main :-
    forall(member(L, [en, fr]),
      ( aggregate_all(count, bil(L, _, _, _), T),
        aggregate_all(count, ( bil(L, N, _, Ss), partenaires(N, L, Ss, [_]) ), P1),
        aggregate_all(count, ( bil(L, N, _, Ss), partenaires(N, L, Ss, [_,_|_]) ), P2),
        aggregate_all(count, ( bil(L, _, _, Ss), lexfiles(Ss, [_,_|_]) ), H),
        format("~w : ~d entrées bilingue ; un seul partenaire ~d ; deux ou plus ~d ; gardés sur plusieurs lexfiles ~d~n",
               [L, T, P1, P2, H]),
        forall(member(R-Lf, ['25F'-'noun.animal', '25G'-'noun.plant']),
          ( findall(N-W-Ss, ( bil(L, N, W, Ss), sous_branche(N, R), lexfiles(Ss, Lk), \+ memberchk(Lf, Lk),
                              compilation:sens_lex(L, W, n, S0), wordnet:lexfile(S0, Lf) ), Xs0), sort(Xs0, Xs),
            length(Xs, NX), format("   sous ~w : ~d entrées dont le sens ~w est éliminé par « bilingue »~n", [R, NX, Lf]),
            premiers(12, Xs, Pre),
            forall(member(N-W-Ss, Pre),
              ( lexfiles(Ss, Lk), partenaires(N, L, Ss, Ps),
                ( iconclass:libelle(N, L, Lb) -> true ; Lb = '' ), autre(L, L2), ( iconclass:libelle(N, L2, Lb2) -> true ; Lb2 = '' ),
                format("      ~w ~q : gardé ~w ~w par ~w ; « ~w » / « ~w »~n", [N, W, Ss, Lk, Ps, Lb, Lb2]) )) ))
      )).
premiers(K, Xs, P) :- length(Xs, L), M is min(K, L), length(P, M), append(P, _, Xs).
:- initialization((main, halt)).
