:- use_module(library(lists)).
:- initialization(main, main).
main :-
    use_module('/home/user/oedipamaas/tests/plunit/donnees_noyau04/t_harnais'),
    Base = [att(designe(en, 'DAVID', i_david)), att(designe(en, 'GOLIATH', i_goliath)), att(distincts(i_david, i_goliath, bible))],
    forall(member(Nom-Clot, [attestee-[att(exhaustif(designe(en,'DAVID'))), att(exhaustif(designe(en,'GOLIATH')))],
                             postulee-[post(p_clot_david, exhaustif(designe(en,'DAVID'))), post(p_clot_goliath, exhaustif(designe(en,'GOLIATH')))]]),
       ( append(Base, Clot, Fs), atom_concat(k_, Nom, M),
         t_harnais:reconstruire_k(M, M, complet, Fs),
         t_harnais:graphe_de(en, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)], G),
         satisfaction:satisfaire(M, G, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))])),
                                 [langue_requete(en), preference(historique), budget(inf)], R1),
         satisfaction:satisfaire(M, G, requete(q2, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
                                 [langue_requete(en), preference(historique), budget(inf)], resultat(St2, P2, _)),
         format("~w meme : ~q~n", [Nom, R1]),
         ( P2 = [preuve(_, _, _, _, Js, Hs)|_] -> true ; Js = none, Hs = none ),
         format("~w distincts : ~w ; justifs ~q ; hyps ~q~n", [Nom, St2, Js, Hs]) )).
