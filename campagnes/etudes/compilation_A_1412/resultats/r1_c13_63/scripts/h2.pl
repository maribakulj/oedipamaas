cas('94B231', en). cas('94B231', fr). cas('98B(NERO)52', en). cas('73F27221', en). cas('71C1113', en). cas('71C1113', fr). cas('12C13(OSIRIS)681', en). cas('42B541', fr). cas('42B', en). cas('42B', fr).
go :- forall(cas(N, L), ( requetes_iconclass:compiler(N, L, compilation(_,_,_,_,_,St,Rs,_)), format("~q ~w ~w ~q~n", [N,L,St,Rs]))).
