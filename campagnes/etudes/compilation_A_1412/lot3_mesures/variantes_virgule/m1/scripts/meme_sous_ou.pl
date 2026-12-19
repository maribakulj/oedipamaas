:- initialization(main, main).
:- use_module(library(occurs)).
commune(Qs) :- sub_term(meme(v(A), v(B)), Qs), sub_term(type(v(A), _), Qs), sub_term(type(v(B), _), Qs), \+ sub_term(nom(v(A), _), Qs), \+ sub_term(nom(v(B), _), Qs), !.
main([Idx]) :- open(Idx, read, S, [encoding(utf8)]), R = c(0,0,0),
    repeat, read_term(S, T, []),
    ( T == end_of_file -> !, R = c(A,B,C), format("lignes ~w ; meme sous ou ~w ; ou present ~w~n", [A,B,C])
    ; T = requete_compilee(_, _, _, Qs, _, compilee, _, _), once(sub_term(meme(_, _), Qs)), \+ commune(Qs)
    -> arg(1,R,A0), A1 is A0+1, nb_setarg(1,R,A1),
       ( sub_term(ou(Bs), Qs), sub_term(meme(_,_), Bs) -> arg(2,R,B0), B1 is B0+1, nb_setarg(2,R,B1) ; true ),
       ( sub_term(ou(_), Qs) -> arg(3,R,C0), C1 is C0+1, nb_setarg(3,R,C1) ; true ), fail
    ; fail ).
