% S8 : combien de synsets nominaux ont une sorte d'hyperonymie qui contredit leur fichier lexicographique (INV-S2) ?
:- consult(charger).
:- ensure_loaded(sortes_communes).
main :- preparer_sortes,
  findall(S, ( wordnet:lexfile(S, Lf), lexsorte(Lf, _), S < 200000000 ), Ss0), sort(Ss0, Ss), length(Ss, N),
  include([S]>>( \+ coherent(S) ), Ss, In), length(In, NI),
  format("synsets nominaux dont le fichier lexicographique a une sorte : ~d ; incohérents : ~d~n", [N, NI]),
  findall(Lf, ( member(S, In), wordnet:lexfile(S, Lf) ), L0), msort(L0, L1), clumped(L1, C), format("par fichier : ~w~n", [C]),
  length(P, 15), append(P, _, In), forall(member(S, P), ( wordnet:s(S, 1, W, _, _, _), wordnet:lexfile(S, Lf), findall(A, sous_sorte(S, A), As), format("  ~w ~w ~w ~w~n", [S, W, Lf, As]) )).
:- initialization((main, halt)).
