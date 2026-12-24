:- consult(charger).
voir(S) :- ( wordnet:s(S, 1, W, P, _, _) -> true ; W = '?', P = '?' ), ( wordnet:lexfile(S, Lf) -> true ; Lf = '?' ), format("   ~w ~w ~w ~w~n", [S, W, P, Lf]).
lib(N) :- forall(member(L,[en,fr]), ( iconclass:libelle(N, L, T) -> format("~w ~w : ~w~n", [N, L, T]) ; true )).
main :- forall(member(N, ['11D353','11D351','11C231','11F232','25F23(WEASEL)']), lib(N)),
        forall(member(S, [105539595,103138669,103138981,103139089,104174500,104174596,101726692,110771990]), voir(S)),
        forall(( member(W,[belette,grue,caille]), ressources:wolf(S,W) ), (format("wolf ~w ",[W]), voir(S))).
:- initialization((main, halt)).
