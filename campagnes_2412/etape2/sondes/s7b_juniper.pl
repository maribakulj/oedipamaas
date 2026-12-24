:- consult(charger).
:- ensure_loaded(sortes_communes).
main :- preparer_sortes, findall(S, wordnet:s(S,_,juniper,n,_,_), Ss), forall(member(S, Ss), ( wordnet:lexfile(S, Lf), findall(A, sous_sorte(S, A), As), format("~w ~w ~w~n", [S, Lf, As]) )),
  findall(S, wordnet:s(S,_,shrub,n,_,_), Hs), forall(member(S, Hs), ( wordnet:lexfile(S, Lf), findall(A, sous_sorte(S, A), As), format("shrub ~w ~w ~w~n", [S, Lf, As]) )).
:- initialization((main, halt)).
