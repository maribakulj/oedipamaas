% S10 : contre-modèle minimal de l'union implicite du lemme côté Δ (41D262 « fan »).
:- consult(charger).
main :- forall(member(N, ['41D262', '41B1321']), forall(member(L, [en, fr]), ( iconclass:libelle(N, L, T) -> format("~w ~w : ~w~n", [N, L, T]) ; true ))),
  forall(wordnet:s(S, _, fan, n, K, _), ( wordnet:lexfile(S, Lf), format("fan#~w ~w ~w~n", [K, S, Lf]) )),
  forall(wordnet:s(S, _, groupie, n, K, _), ( findall(P, wordnet:hyp(S, P), Ps), findall(W, ( member(P, Ps), wordnet:s(P, 1, W, _, _, _) ), Ws), format("groupie#~w ~w hyperonymes ~w ~w~n", [K, S, Ps, Ws]) )),
  ( forall(wordnet:s(S, _, groupie, n, _, _), ( wordnet:s(F, _, fan, n, _, _), compilation:sous_sens(S, F) )) -> writeln('chaque sens de groupie est sous un sens de fan : oui') ; writeln(non) ).
:- initialization((main, halt)).
