% Applique C* (cstar.pl) a chaque relation genitive (relations_tetes.pl) ; ecrit une marque par relation.
% Prolog, sans K. Usage (depuis le dossier du critere) : swipl -q -s scripts/cstar_marquer.pl -g "main('.')" -t halt
:- use_module('../cstar').
:- dynamic relation_tete/4.

marque(_, '', 0, sans_type) :- !.
marque(L, Lem, 1, '') :- cstar_tete(L, Lem), !.
marque(L, Lem, 0, Cl) :- exclu(Cl, L, Lem), !.
marque(_, _, 0, '').

main(Dir) :-
    atomic_list_concat([Dir, '/relations_tetes.pl'], F), consult(F),
    atomic_list_concat([Dir, '/cstar_marques.tsv'], O),
    open(O, write, S, [encoding(utf8)]),
    format(S, "n\tcode\tlangue\tmarque_cstar\tclasse_exclusion~n", []),
    forall(( relation_tete(N, C, L, Lem), marque(L, Lem, M, Cl) ),
           format(S, "~w\t~w\t~w\t~w\t~w~n", [N, C, L, M, Cl])),
    close(S).
