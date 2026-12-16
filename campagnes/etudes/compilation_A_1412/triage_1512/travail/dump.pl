:- initialization(main, main).
main :-
    getenv('ENTREE', In), getenv('SORTIE', Out),
    use_module(In),
    setup_call_cleanup(open(Out, write, S, [encoding(utf8)]),
      forall(requete_compilee(N, L, T, Qs, Qn, St, R, F),
        format(S, "~w\t~w\t~w\t~w\t~q\t~q\t~q\t~q~n", [N, L, T, St, R, Qs, Qn, F])),
      close(S)).
