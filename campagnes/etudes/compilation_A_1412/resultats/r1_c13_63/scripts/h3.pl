cas('45B54', fr). cas('45B54', en). cas('11H(JOHN & PAUL)', en). cas('11H(JOHN & PAUL)', fr). cas('11H(CRISPIN & CRISPINIAN)', en). cas('11H(CRISPIN & CRISPINIAN)', fr). cas('11H(COSMAS & DAMIAN)', en). cas('11H(GERVASE & PROTASE)', fr). cas('11H(ANDREW)', en). cas('11H(AMAND)', fr). cas('82A(ORLANDO)', fr). cas('11D3279', en). cas('41B2', fr).
go :- forall(cas(N, L), ( requetes_iconclass:compiler(N, L, compilation(_,_,_,_,_,St,Rs,_)), format("~q ~w ~w ~q~n", [N,L,St,Rs]))),
  forall(member(G, [compiler('n_existe_pas', en, _), compiler_avec_voisins('n_existe_pas', en, _), compiler_avec_voisins('11D3279', en, _)]),
     ( catch(( call(requetes_iconclass:G) -> R = ok(G) ; R = echec ), E, R = exc(E)), format("~q~n", [R]))).
