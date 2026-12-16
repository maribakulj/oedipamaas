:- encoding(utf8).
:- initialization(main, main).
main :-
    open('/home/user/donnees/base/requetes_index.pl', read, S, [encoding(utf8)]),
    lire(S), close(S),
    forall(member(St, [compilee, partielle, non_prise_en_charge, invalide]),
           ( forall(member(L,[en,fr]), (aggregate_all(count, u(_,L,_,St,_), N), format("statut\t~w\t~w\t~w~n",[St,L,N]))) )),
    % raisons portées, par statut et langue ; et raison seule
    forall(( member(St,[partielle,non_prise_en_charge,invalide]) ),
      forall(( setof(F, N^L^T^Rs^R^A^(u(N,L,T,St,Rs), member(R,Rs), functor(R,F,A)), Fs), member(F,Fs) ),
        ( forall(member(L,[en,fr]),
            ( aggregate_all(count, (u(_,L,_,St,Rs), once((member(R,Rs), functor(R,F,_))) ), C),
              aggregate_all(count, (u(_,L,_,St,Rs), seule(F,Rs)), C1),
              format("raison\t~w\t~w\t~w\t~w\t~w~n",[St,F,L,C,C1]) )) ))).
seule(F, Rs) :- Rs \== [], forall(member(R,Rs), (functor(R,G,_), (G==F ; note(G)))), member(R0,Rs), functor(R0,F,_), !.
note(G) :- sub_atom(G,0,_,_,note).
:- dynamic u/5.
lire(S) :- read_term(S, T, []), ( T == end_of_file -> true ; ( T = requete_compilee(N,L,Ty,_,_,St,Rs,_) -> assertz(u(N,L,Ty,St,Rs)) ; true ), lire(S) ).
