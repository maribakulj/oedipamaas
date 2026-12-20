:- encoding(utf8).
/*  Les dix témoins de l'étude B5 / F2-L1 (docs/mesures/ETUDE_B5_F2L1_1912.md, § 3), repris de essai_limites.pl de l'architecte formel (19/12) :
    les faits de K (marques de la campagne A : att/1, prop/1 : ksa_k.pl les ramène à la forme avec référence), le graphe, la requête.
    Données seulement : aucun attendu ici (les verdicts du prototype sont dans tests/test_diagnostic_b5.pl, d'après sorties_limites.txt).
    Les K sont construits par ksa_k.pl (mode complet) ; la clé des noms est celle du K réel (cle_noyau), non l'upcase du harnais de NOYAU 0.4.

    temoin(?Nom, -Faits, -GrapheFaits, -Requete, -Commentaire)   l'ordre des clauses est l'ordre de l'étude.  */
:- module(temoins, [ temoin/5, noms_des_temoins/1 ]).
:- use_module(library(lists)).

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).

noms_des_temoins(Ns) :- findall(N, temoin(N, _, _, _, _), Ns).

temoin(f2_l1, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'F2-L1 (spec § 2.2) : arête réfutée intermédiaire') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i)), prop(alias(i_j, i_y)), att(distincts(i_i, i_j, src)), prop(alias(i_i, i_j))]], Fs).
temoin(l1_trois, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'témoin à 3 identifiants : arête réfutée (i_x, i_m) en tête de chemin') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_y)), att(distincts(i_x, i_m, src))]], Fs).
temoin(direct_isole, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'conflit direct isolé (F2-P1) : B5 neutralise') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y)), att(distincts(i_x, i_y, src))]], Fs).
temoin(chemin_sans_arete, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'chemin réfuté sans arête réfutée (distincts(i_x, i_n)) : K = K⁻') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src))]], Fs).
temoin(inc6_direct, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par un conflit direct isolé (p, q)') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
temoin(inc6_chemin, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par une arête réfutée intermédiaire (m, n)') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_q)), att(distincts(i_m, i_n, src))]], Fs).
temoin(inc6_direct_non_vide, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par un conflit direct isolé (p, q), mondes non vides (r possible)') :-
    clos(en, 'ABEL', [i_a, i_p, i_r], A), clos(en, 'CAIN', [i_a, i_q, i_r], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_a, i_r)), prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
temoin(cc_sur_approx, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'C_C sur-approxime : chemin direct valide, composante contaminée par distincts(i_x, i_m)') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y)), prop(alias(i_y, i_m)), att(distincts(i_x, i_m, src))]], Fs).
temoin(temoin_neutre, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'contrôle : alias certain (i_x, i_y), aucune réfutation') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y))]], Fs).
temoin(temoin_amnon, Fs, [entite(e1, homme, p_1), nom(n1, e1, amnon, p_2), entite(e2, homme, p_3), nom(n2, e2, absalom, p_4), distinct(e1, e2)],
    et([nom(v(x), ['AMNON']), nom(v(y), ['ABSALOM']), distincts(v(x), v(y))]), 'contrôle F3-P2 (K moins fort que K⁻)') :-
    clos(en, 'AMNON', [i_a], A), clos(en, 'ABSALOM', [i_b], B),
    append([A, B, [att(distincts(i_a, i_b, bible)), prop(alias(i_a, i_b))]], Fs).
