:- consult(charger).
main :- forall(member(W, ['éventail', ventilateur, belette, grue, caille]), ( findall(S-Lf, ( ressources:wolf(S, W), ( wordnet:lexfile(S, Lf) -> true ; Lf = '?' ) ), L), format("wolf ~w : ~w~n", [W, L]) )),
        forall(member(W, [weasel, crane, quail]), ( findall(S-Lf, ( wordnet:s(S, _, W, n, _, _), wordnet:lexfile(S, Lf) ), L), format("wordnet ~w : ~w~n", [W, L]) )).
:- initialization((main, halt)).
