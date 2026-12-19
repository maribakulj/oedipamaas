:- encoding(utf8).
:- consult(charge).
:- initialization(main, main).
main :- charger, current_prolog_flag(argv, [N, L, Ph|_]), atom_number(Ph, P),
   fidelite:lecture_de_la_ligne(N, L, Ts),
   forall(member(t(P, I, F, Le, Pos, H, D), Ts), format("~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [I,F,Le,Pos,H,D,x])).
