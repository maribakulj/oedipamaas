/* sig.pl : signature C9 (genre, nombre de variables, relation|role|meme) des deux langues, avant fusion, et paires meme.
   Mesure structurelle seulement. swipl -q -f none sig.pl -- INDEX CAS */
:- initialization(main, main).
:- use_module(library(occurs)).
:- dynamic rq/4, cas/1.
sig(F, s(G, NV, Rel, NM)) :- ( F = ou(_) -> G = ou ; F = et(_) -> G = et ; G = atome ),
    findall(V, sub_term(v(V), F), Vs0), sort(Vs0, Vs), length(Vs, NV),
    ( ( sub_term(T, F), compound(T), functor(T, P, _), memberchk(P, [relation, role, meme]) ) -> Rel = oui ; Rel = non ),
    aggregate_all(count, sub_term(meme(_, _), F), NM).
rels_sans_meme(F, R) :- ( ( sub_term(T, F), compound(T), functor(T, P, _), memberchk(P, [relation, role]) ) -> R = oui ; R = non ).
main([Idx, Cas]) :-
    read_file_to_string(Cas, S, []), split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls), forall(member(L, Ls), (atom_string(A, L), assertz(cas(A)))),
    open(Idx, read, St, [encoding(utf8)]),
    repeat, read_term(St, T, []),
    ( T == end_of_file -> ! ; T = requete_compilee(N, L, _, requete(_, Q), _, Sta, _, _), cas(N) -> assertz(rq(N, L, Q, Sta)), fail ; fail ),
    close(St),
    forall(cas(N), ( forall(member(L, [fr, en]), ( rq(N, L, Q, Sta) -> sig(Q, Sg), rels_sans_meme(Q, Rsm), format("~w\t~w\t~w\t~q\trel_sans_meme=~w~n", [N, L, Sta, Sg, Rsm]) ; format("~w\t~w\tabsente~n", [N, L]) )) )).
