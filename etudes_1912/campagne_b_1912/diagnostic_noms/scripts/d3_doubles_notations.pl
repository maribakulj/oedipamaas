% D3 : ce que le prédicat requetes_iconclass:lettres_doublees/1 exclut, mesuré sur TOUTES les notations d'iconclass.qlf.
% Le prédicat est lu du dépôt tel quel (lignes extraites par le script d'appel : lettres_doublees_depot.pl), non réécrit.
% Usage : swipl d3_doubles_notations.pl BASE LETTRES_DOUBLEES_DEPOT.pl SORTIE.tsv
:- initialization(main, main).
main([Base, Pred, Sortie]) :-
    atom_concat(Base, '/iconclass.qlf', Q), load_files(Q, [redefine_module(true)]),
    load_files(Pred, []),
    findall(N, iconclass:n(N), Ns0), sort(Ns0, Ns), length(Ns, NN), format("notations : ~d~n", [NN]),
    must_be(positive_integer, NN),
    open(Sortie, write, S),
    format(S, "notation\texclue\tparenthese\tprefixe_avant_parenthese\tdoublee_hors_parenthese\tdoublee_dans_parenthese\tsection~n", []),
    forall(member(N, Ns),
           ( ( user:lettres_doublees(N) -> E = oui ; E = non ),
             ( sub_atom(N, B, 1, _, '(') -> sub_atom(N, 0, B, _, Pre), Par = oui ; Pre = N, Par = non ),
             ( doublee(Pre) -> DH = oui ; DH = non ),
             ( Par == oui, sub_atom(N, B, _, 0, Reste), doublee(Reste) -> DD = oui ; DD = non ),
             ( paire(Pre, P2) -> sub_atom(Pre, 0, 2, _, D2), atom_concat(D2, P2, Sec) ; Sec = - ),
             format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, E, Par, Pre, DH, DD, Sec]) )),
    close(S).
% une lettre majuscule doublée (même critère que le dépôt, sur une chaîne sans parenthèse) : sert de témoin indépendant
doublee(A) :- atom_codes(A, Cs), append(_, [X, X|_], Cs), code_type(X, upper), \+ code_type(X, digit(_)), !.
% la première paire de lettres doublées : « 11HH(…) » → HH
paire(A, P) :- atom_codes(A, Cs), append(_, [X, X|_], Cs), code_type(X, upper), \+ code_type(X, digit(_)), !, atom_codes(P, [X, X]).
