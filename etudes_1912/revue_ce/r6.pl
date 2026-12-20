:- consult(e2e).
cas(inc6_douze_hors_sujet, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]), 'x') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    findall(F, (between(1,12,I), format(atom(U),'i_c~|~`0t~d~2+',[I]), format(atom(V),'i_d~|~`0t~d~2+',[I]), member(F,[prop(alias(U,V)), att(distincts(U,V,src2))])), Extra),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))], Extra], Fs).
:- (e2e(inc6_douze_hors_sujet, complet) -> true ; writeln(echec)).
