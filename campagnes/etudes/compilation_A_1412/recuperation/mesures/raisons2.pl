:- encoding(utf8).
:- initialization(main, main).
:- dynamic u/5.
note(lemme_corrige). note(gerondif_non_reecrit).
lire(S) :- read_term(S, T, []), ( T == end_of_file -> true ; ( T = requete_compilee(N,L,Ty,_,_,St,Rs,_) -> assertz(u(N,L,Ty,St,Rs)) ; true ), lire(S) ).
cle(Rs, K) :- findall(F, (member(R,Rs), functor(R,F,_), \+ note(F)), Fs0), sort(Fs0, K).
main :-
    open('/home/user/donnees/base/requetes_index.pl', read, S, [encoding(utf8)]), lire(S), close(S),
    % combinaisons de raisons (sans notes) des partielle, par langue
    forall(member(St,[partielle]),
      ( findall(K-L, (u(_,L,_,St,Rs), cle(Rs,K)), KLs), msort(KLs, Ss), clumped(Ss, Cs),
        forall(member((K-L)-C, Cs), (atomic_list_concat(K,'+',A), format("combi\t~w\t~w\t~w\t~w~n",[St,A,L,C]))) )),
    % raison seule, sans notes, et type de libellé
    forall(( member(St,[partielle]), member(L,[en,fr]) ),
      ( findall(F-Ty, (u(_,L,Ty,St,Rs), cle(Rs,[F])), FTs), msort(FTs, S2), clumped(S2, C2),
        forall(member((F-Ty)-C, C2), format("seuletype\t~w\t~w\t~w\t~w\t~w~n",[St,L,F,Ty,C])) )),
    % compilee porteuses de notes
    forall(member(L,[en,fr]), (aggregate_all(count, (u(_,L,_,compilee,Rs), Rs \== []), C), format("compilee_avec_notes\t~w\t~w~n",[L,C]))).
