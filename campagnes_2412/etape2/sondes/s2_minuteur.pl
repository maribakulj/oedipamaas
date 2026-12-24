:- consult(charger).
t :- statistics(cputime,T0), aggregate_all(count, (definitions_index:sens(N, en, W, Ss, Os), memberchk(bilingue,Os), Ss\==[], compilation:mots_de(N, fr, Ws2), member(W2,Ws2), member(S,Ss), compilation:sens_lex(fr, W2, _, S)), C), statistics(cputime,T1), D is T1-T0, writeln(C-D).
:- initialization((t, halt)).
