% S1 : répartition des sens/5 de definitions_index (E11) par langue et par origine ; sens gardés vs candidats.
:- consult(charger).
cands(L, W, N) :- aggregate_all(count, S, distinct(S, compilation:sens_lex(L, W, _, S)), N).
cle(Os, K) :- sort(Os, K).
main :-
    forall(member(L, [en, fr]),
      ( aggregate_all(count, definitions_index:sens(_, L, _, _, _), T),
        format("~w : ~d entrées sens/5~n", [L, T]),
        forall(member(Cl, [vide, un, plusieurs]),
          ( aggregate_all(count, ( definitions_index:sens(_, L, _, Ss, _), classe(Ss, Cl) ), C),
            format("   gardés ~w : ~d~n", [Cl, C]) )),
        findall(K, ( definitions_index:sens(_, L, _, _, Os), cle(Os, K) ), Ks), msort(Ks, Ks1), clumped(Ks1, Cs),
        forall(member(K-C, Cs), format("   origines ~w : ~d~n", [K, C])),
        % un seul sens gardé : la part où le mot n'avait qu'un sens (monosémie) et la part où une règle a éliminé
        aggregate_all(count, ( definitions_index:sens(_, L, W, [_], _), cands(L, W, 1) ), M1),
        aggregate_all(count, ( definitions_index:sens(_, L, W, [_], _), cands(L, W, Nc), Nc > 1 ), M2),
        format("   un seul gardé : monosémique ~d, réduit d'au moins deux ~d~n", [M1, M2]),
        % plusieurs gardés alors que le mot en a autant (rien éliminé)
        aggregate_all(count, ( definitions_index:sens(_, L, W, Ss, _), Ss = [_,_|_], length(Ss, G), cands(L, W, G) ), R0),
        format("   plusieurs gardés, aucun éliminé : ~d~n", [R0])
      )).
classe([], vide) :- !.
classe([_], un) :- !.
classe([_,_|_], plusieurs).
:- initialization((main, halt)).
