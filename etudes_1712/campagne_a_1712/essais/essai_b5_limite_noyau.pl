:- use_module(library(lists)).
:- initialization(main, main).
base([att(designe(en,'DAVID',i_x)), att(exhaustif(designe(en,'DAVID'))), att(designe(en,'GOLIATH',i_y)), att(exhaustif(designe(en,'GOLIATH'))),
      prop(alias(i_x,i_i)), prop(alias(i_j,i_y)), att(distincts(i_i,i_j,src))]).
main :-
    use_module('/home/user/oedipamaas/tests/plunit/donnees_noyau04/t_harnais'),
    t_harnais:graphe_de(en, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)], G),
    Q = requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
    base(B),
    forall(member(N-Fs, [sans_arete_refutee-B, avec_arete_refutee-[prop(alias(i_i,i_j))|B]]),
       ( atom_concat(kb5_, N, M), t_harnais:reconstruire_k(M, M, complet, Fs),
         satisfaction:satisfaire(M, G, Q, [langue_requete(en), preference(historique), budget(inf)], resultat(St, El, _)),
         ( El = [preuve(_, _, _, _, _, Hs)|_] -> true ; Hs = sans_preuve ),
         format("~w : ~w ; hyps ~q~n", [N, St, Hs]) )).
