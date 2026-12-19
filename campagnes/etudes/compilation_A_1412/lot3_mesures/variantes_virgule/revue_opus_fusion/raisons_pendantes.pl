/* raisons_pendantes.pl : sur les lignes à paire dans D_M1 (tout statut), les raisons existantes qui citent v(R), la variable
   que la fusion retire (le côté N). Lecture seule, sans K.
   swipl -q -f none raisons_pendantes.pl -- INDEX PAIRES_D_M1_TSV SORTIE */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(occurs)).
:- dynamic dans/4.
main([Idx, Paires, Out]) :-
    read_file_to_string(Paires, S, [encoding(utf8)]), split_string(S, "\n", "", [_|Ls]),
    forall(( member(L0, Ls), split_string(L0, "\t", "", [N, Lg, _, X, Y, _, "dans"]) ),
           ( maplist(atom_string, [NA, LA, XA, YA], [N, Lg, X, Y]), assertz(dans(NA, LA, XA, YA)) )),
    open(Idx, read, In, [encoding(utf8)]), open(Out, write, O, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tR\traison~n", []),
    repeat, read_term(In, T, []),
    (   T == end_of_file -> !
    ;   T = requete_compilee(N, L, _, requete(_, Q), _, St, Rs, _), dans(N, L, _, _)
    ->  forall(( dans(N, L, X, Y), ( sub_term(nom(v(X), _), Q) -> R = X ; R = Y ), member(Ra, Rs), sub_term(v(R), Ra) ),
               format(O, "~w\t~w\t~w\t~w\t~q~n", [N, L, St, R, Ra])), fail
    ;   fail ),
    close(In), close(O).
