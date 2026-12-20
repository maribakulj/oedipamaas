:- encoding(utf8).
% Revue C_E : l'outil QB5-2 sur X1 (INC-6 levée par un chemin réfuté sans arête réfutée) et sur CF-11 (forme INC-5), pour comparer C_X / C_C.
:- use_module('/home/user/wt-qa1/outils/diagnostic_b5/diag_b5').
clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).
x(x1_inc6_chemin_sans_arete, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
  et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))])) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_m)), prop(alias(i_m, i_q)), att(distincts(i_p, i_q, src))]], Fs).
x(cf11_chemin_sans_arete, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
  et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])) :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src))]], Fs).
main :-
    forall(x(Nom, Fs, GF, R),
           ( ksa_harnais:ksa_graphe_de(en, GF, G),
             Doc = doc(Nom, Nom, temoin, en, en, G, requete(q, R), false),
             diag_b5:avec_k_de_marques(Nom, complet, Fs, [], Doc, [], L),
             format("~w : statut_K=~w statut_Kmoins=~w lot=~w C_E=~w C_X=~w C_C=~w INC6_arete=~w qualification=~w~n",
                    [Nom, L.statut_K, L.statut_Kmoins, L.lot, L.'C_E', L.'C_X', L.'C_C', L.'INC6_arete', L.qualification]) )).
:- initialization((main, halt)).
