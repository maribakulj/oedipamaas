% Verification : les relations genitives de Q_s apparaissent-elles dans Q_n (lignes compilee) ?
main :-
    open('/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', read, In, [encoding(utf8)]),
    read_term(In,_,[module(user)]), read_term(In,_,[module(user)]),
    loop(In, 0, 0, 0, S, N, B), close(In), format("lignes_Qs_genitif=~w lignes_Qn_genitif=~w Qs_et_Qn=~w~n", [S,N,B]).
loop(In, S0, N0, B0, S, N, B) :-
    read_term(In, T, [module(user)]),
    (   T == end_of_file -> S=S0, N=N0, B=B0
    ;   T = requete_compilee(_,_,_,requete(_,Qs),requete(_,Qn),compilee,_,_)
    ->  ( gen(Qs) -> S1 is S0+1 ; S1 = S0 ), ( gen(Qn) -> N1 is N0+1 ; N1 = N0 ),
        ( gen(Qs), gen(Qn) -> B1 is B0+1 ; B1 = B0 ), loop(In, S1, N1, B1, S, N, B)
    ;   loop(In, S0, N0, B0, S, N, B) ).
gen(F) :- sub_term(R, F), nonvar(R), R = relation(_,P,_), memberchk(P, [de,of,'\'s']), !.
