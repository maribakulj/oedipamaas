:- consult(e2e).
cas(neutre_plus_alias_hors_sujet, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'x') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y)), prop(alias(i_u, i_v)), att(distincts(i_u, i_v, src))]], Fs).
% alias réfuté contesté (cont) ou 2 alias réfutés, un pertinent, un non
cas(inc6_plus_hors_sujet, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]), 'x') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src)), prop(alias(i_u, i_v)), att(distincts(i_u, i_v, src2))]], Fs).
:- forall(member(N,[neutre_plus_alias_hors_sujet, inc6_plus_hors_sujet]), (e2e(N, complet) -> true ; format("ECHEC ~w~n",[N]))).
