:- use_module(library(lists)).
:- initialization(main, main).
k(sans_alias, [att(designe(en,'AMNON',i_a)), att(exhaustif(designe(en,'AMNON'))),
               att(designe(en,'ABSALOM',i_b)), att(exhaustif(designe(en,'ABSALOM')))]).
k(alias_prop, Fs) :- k(sans_alias, F0), append(F0, [prop(alias(i_a,i_b))], Fs).
k(conflit, Fs) :- k(sans_alias, F0), append(F0, [prop(alias(i_a,i_b)), att(distincts(i_a,i_b,bible))], Fs).
main :-
    use_module('/home/user/oedipamaas/tests/plunit/donnees_noyau04/t_harnais'),
    t_harnais:graphe_de(en, [entite(e1, homme, p_1), nom(n1, e1, amnon, p_2), entite(e2, homme, p_3), nom(n2, e2, absalom, p_4), distinct(e1, e2)], G),
    Q = requete(q, et([nom(v(x), ['AMNON']), nom(v(y), ['ABSALOM']), distincts(v(x), v(y))])),
    forall(( member(N, [sans_alias, alias_prop, conflit]), member(Mode, [complet, attestees_seules]) ),
       ( k(N, Fs), atomic_list_concat([k, N, Mode], '_', M),
         t_harnais:reconstruire_k(M, M, Mode, Fs),
         satisfaction:satisfaire(M, G, Q, [langue_requete(en), preference(historique), budget(inf)], resultat(St, El, _)),
         ( El = [preuve(_, _, _, _, Js, Hs)|_] -> last(Js, J), format("~w ~w : ~w ; ~q ; hyps ~q~n", [N, Mode, St, J, Hs])
         ; format("~w ~w : ~w~n", [N, Mode, St]) ) )).
