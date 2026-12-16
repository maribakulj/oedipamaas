:- encoding(utf8).
:- initialization(main, main).
:- consult(invariance).
:- consult(ce_cout_k).
main :-
    installer, construire(kA), construire(kB), graphe(G), Q = requete(q, et([type(v(x), t1), type(v(x), t2)])),
    forall(( member(Mo, [historique, inverse]), member(Km, [kA, kB]) ),
           ( retractall(mode_(_)), assertz(mode_(Mo)), satisfaction:oublier_tables,
             satisfaction:satisfaire(Km, G, Q, [langue_requete(fr)], resultat(St, [P], _)), P = preuve(_, _, _, _, Js, Hs), length(Hs, N),
             verificateur:verifier(Km, G, Q, fr, P, V),
             findall(S0, member(j(_, _, appui(_, _, _, chemin(_, [S0|_]))), Js), S0s),
             format("~w ~w : ~w, temoins ~w, ~d hypotheses, ~w~n", [Mo, Km, St, S0s, N, V]) )).
