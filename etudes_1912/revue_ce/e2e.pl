:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('/home/user/wt-qa1/tests/plunit/donnees_noyau04/t_harnais').
:- use_module('/home/user/wt-qa1/tests/plunit/inv_nec_relations', [ligne/6, installer_index/1]).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/codage', [coder/5]).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/oedipamaas', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/sortie_noyau', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/alias_refutes').
:- use_module('/home/user/wt-qa1/oedipamaas/socle/satisfaction', []).

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).

% cas(Nom, Faits, GrapheFaits, Requete, Commentaire)
cas(f2_l1, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'F2-L1 (spec § 2.2) : arête réfutée intermédiaire') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i)), prop(alias(i_j, i_y)), att(distincts(i_i, i_j, src)), prop(alias(i_i, i_j))]], Fs).
cas(l1_trois, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'témoin à 3 identifiants : arête réfutée (i_x, i_m) en tête de chemin') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_y)), att(distincts(i_x, i_m, src))]], Fs).
cas(direct_isole, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'conflit direct isolé (F2-P1) : B5 neutralise') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y)), att(distincts(i_x, i_y, src))]], Fs).
cas(chemin_sans_arete, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'chemin réfuté sans arête réfutée (distincts(i_x, i_n)) : K = K⁻') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src))]], Fs).
cas(inc6_direct, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par un conflit direct isolé (p, q)') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
cas(inc6_chemin, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par une arête réfutée intermédiaire (m, n)') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_q)), att(distincts(i_m, i_n, src))]], Fs).
cas(inc6_direct_non_vide, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par un conflit direct isolé (p, q), mondes non vides (r possible)') :-
    clos(en, 'ABEL', [i_a, i_p, i_r], A), clos(en, 'CAIN', [i_a, i_q, i_r], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_a, i_r)), prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
cas(cc_sur_approx, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'C_C sur-approxime : chemin direct valide, composante contaminée par distincts(i_x, i_m)') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y)), prop(alias(i_y, i_m)), att(distincts(i_x, i_m, src))]], Fs).
cas(temoin_neutre, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'contrôle : alias certain (i_x, i_y), aucune réfutation') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y))]], Fs).
cas(temoin_amnon, Fs, [entite(e1, homme, p_1), nom(n1, e1, amnon, p_2), entite(e2, homme, p_3), nom(n2, e2, absalom, p_4), distinct(e1, e2)],
    et([nom(v(x), ['AMNON']), nom(v(y), ['ABSALOM']), distincts(v(x), v(y))]), 'contrôle F3-P2 (K moins fort que K⁻)') :-
    clos(en, 'AMNON', [i_a], A), clos(en, 'ABSALOM', [i_b], B),
    append([A, B, [att(distincts(i_a, i_b, bible)), prop(alias(i_a, i_b))]], Fs).


% e2e : coder avec l'enveloppe des verdicts, puis codes_vers_json
e2e(N, Mode) :-
    cas(N, Fs, GF, Q0, _),
    t_harnais:graphe_de(en, GF, G),
    atom_concat(e2e_, N, M),
    t_harnais:reconstruire_k(M, N, Mode, Fs),
    ligne('N1', en, Q0, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees([f])),
    coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
    findall(H-V, oedipamaas:verdict_preuve(H, V), Vs), VsK = Vs,
    findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM),
    oedipamaas:retirer_verdicts,
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    forall(member(J, Js), affiche(N, Mode, J, VsK, VsM)),
    ( R = [] -> format("~w : aucun code~n", [N]) ; true ).

affiche(N, Mode, J, VsK, VsM) :-
    get_dict(satisfaction, J, S), get_dict(statut, S, St), get_dict(exploitabilite, J, E), get_dict(exploitable, E, Ex), get_dict(raison, E, Ra),
    format("~w ~w statut=~w exploitable=~w~n   raison=~s~n   K=~q~n   K-=~q~n", [N, Mode, St, Ex, Ra, VsK, VsM]).

main :-
    forall(member(N, [f2_l1,l1_trois,direct_isole,chemin_sans_arete,inc6_direct,inc6_chemin,inc6_direct_non_vide,cc_sur_approx,temoin_neutre,temoin_amnon]),
           catch(e2e(N, complet), E, (print_message(error, E), format("~w : ERREUR ~q~n", [N, E])))).
