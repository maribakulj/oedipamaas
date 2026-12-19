:- initialization(main, main).
:- use_module(library(occurs)).
commune(Qs) :- sub_term(meme(v(A), v(B)), Qs), sub_term(type(v(A), _), Qs), sub_term(type(v(B), _), Qs), \+ sub_term(nom(v(A), _), Qs), \+ sub_term(nom(v(B), _), Qs), !.
main([Idx]) :- open(Idx, read, S, [encoding(utf8)]),
    repeat, read_term(S, T, []),
    ( T == end_of_file -> !
    ; T = requete_compilee(N, L, _, Qs, _, compilee, _, _), once(sub_term(meme(_, _), Qs)), \+ commune(Qs)
    -> findall(A-B, sub_term(meme(v(A), v(B)), Qs), Ms), length(Ms, K),
       ( member(A-B, Ms), ( sub_term(distincts(v(A), v(B)), Qs) ; sub_term(distincts(v(B), v(A)), Qs) ) -> format("distincts_sur_paire ~w ~w~n", [N, L]) ; true ),
       ( K > 1, member(A1-B1, Ms), member(A2-B2, Ms), A1-B1 \== A2-B2, ( A1 == A2 ; A1 == B2 ; B1 == A2 ; B1 == B2 ) -> format("chaine ~w ~w ~w~n", [N, L, Ms]) ; true ),
       ( K > 1 -> format("deux_paires ~w ~w ~w~n", [N, L, Ms]) ; true ), fail
    ; fail ).
