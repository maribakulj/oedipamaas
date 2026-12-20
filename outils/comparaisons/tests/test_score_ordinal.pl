:- encoding(utf8).
/*  Tests plunit de outils/comparaisons/score_ordinal.pl, écrits d'après le § 2.1 du protocole (ordre des niveaux, départage).
        swipl -g run_tests -t halt outils/comparaisons/tests/test_score_ordinal.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module('../score_ordinal').

c(Notation, Ex, S1, St, H, P, Rg, C) :-
    D0 = _{notation: Notation, statut: St, exploitable: Ex, s1_b2: S1, nombre_hypotheses: H, nombre_preuves: P,
           classe_d_usage: exploratoire, certifie: false},
    ( Rg == aucun -> C = D0 ; C = D0.put(a_pref_rang, Rg) ).

avec_pref([pref_disponible(true)]).
sans_pref([]).

:- begin_tests(niveaux).

test(niveau_1_exploitable, [true(N == 1)]) :- c('A', true, false, conditionnel, 1, 1, false, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_1_l_emporte_sur_tout, [true(N == 1)]) :- c('A', true, true, etabli, 0, 3, true, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_2_vue_c_et_rang_1, [true(N == 2)]) :- c('A', false, true, conditionnel, 1, 1, true, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_3_vue_c, [true(N == 3)]) :- c('A', false, true, conditionnel, 1, 1, false, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_3_vue_c_rang_null, [true(N == 3)]) :- c('A', false, true, conditionnel, 1, 1, null, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_4_rang_1_sans_vue_c, [true(N == 4)]) :- c('A', false, false, conditionnel, 1, 1, true, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_5_etablie_sans_hypothese, [true(N == 5)]) :- c('A', false, false, etabli, 0, 1, false, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(niveau_6_le_reste, [true(N == 6)]) :- c('A', false, false, conditionnel, 3, 1, false, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(vue_c_avant_etabli, [true(N == 3)]) :- c('A', false, true, etabli, 0, 1, false, C), niveau_ordinal(C, [pref_disponible(true)], N).
test(rang_1_avant_etabli, [true(N == 4)]) :- c('A', false, false, etabli, 0, 1, true, C), niveau_ordinal(C, [pref_disponible(true)], N).

% sans a_pref_rang : les niveaux 2 et 4 ne sont jamais attribués
test(sans_pref_pas_de_niveau_2_ni_4, [true(Ns == [1, 3, 3, 5, 6])]) :-
    c('A', true, true, conditionnel, 1, 1, aucun, C1), c('B', false, true, conditionnel, 1, 1, aucun, C2), c('C', false, true, etabli, 0, 1, aucun, C3),
    c('D', false, false, etabli, 0, 1, aucun, C4), c('E', false, false, conditionnel, 2, 1, aucun, C5),
    maplist([C, N]>>niveau_ordinal(C, [], N), [C1, C2, C3, C4, C5], Ns).
test(pref_declaree_mais_absente, [throws(error(existence_error(champ_du_couple, a_pref_rang), _))]) :-
    c('A', false, true, conditionnel, 1, 1, aucun, C), niveau_ordinal(C, [pref_disponible(true)], _).
test(champ_requis_absent, [throws(error(existence_error(champ_du_couple, s1_b2), _))]) :-
    niveau_ordinal(_{notation: 'A', statut: conditionnel, exploitable: false}, [], _).
test(exploitable_mal_type, [throws(error(type_error(boolean, oui), _))]) :-
    niveau_ordinal(_{notation: 'A', statut: conditionnel, exploitable: oui, s1_b2: false}, [], _).
test(statut_chaine_json, [true(N == 5)]) :-
    niveau_ordinal(_{notation: 'A', statut: "etabli", exploitable: false, s1_b2: false}, [], N).
test(les_six_niveaux_existent, [true(Ns == [1, 2, 3, 4, 5, 6])]) :- niveaux(Ns).

:- end_tests(niveaux).

:- begin_tests(score).

test(le_niveau_domine, [true(S1 > S2)]) :-       % niveau 3 avec beaucoup d'hypotheses et peu de preuves > niveau 4 avec 0 hypothese et beaucoup de preuves
    c('A', false, true, conditionnel, 9999, 0, true, _), c('A', false, true, conditionnel, 9999, 0, false, Ca), c('B', false, false, conditionnel, 0, 9999, true, Cb),
    score_du_couple(Ca, [pref_disponible(true)], S1), score_du_couple(Cb, [pref_disponible(true)], S2).
test(moins_d_hypotheses_d_abord, [true(S1 > S2)]) :-
    c('A', false, true, conditionnel, 1, 1, false, Ca), c('A', false, true, conditionnel, 2, 50, false, Cb),
    score_du_couple(Ca, [], S1), score_du_couple(Cb, [], S2).
test(plus_de_preuves_ensuite, [true(S1 > S2)]) :-
    c('A', false, true, conditionnel, 2, 5, false, Ca), c('A', false, true, conditionnel, 2, 4, false, Cb),
    score_du_couple(Ca, [], S1), score_du_couple(Cb, [], S2).
test(score_entier, [true(integer(S))]) :- c('A', false, true, conditionnel, 2, 5, false, C), score_du_couple(C, [], S).
test(hypotheses_hors_bornes, [throws(error(type_error(between(0, 9999), 10000), _))]) :-
    c('A', false, true, conditionnel, 10000, 5, false, C), score_du_couple(C, [], _).
test(hypotheses_negatives, [fail]) :-
    c('A', false, true, conditionnel, -1, 5, false, C), catch(score_du_couple(C, [], _), error(_, _), fail).

:- end_tests(score).

:- begin_tests(classement).

% un texte : l'ordre attendu est écrit à la main d'après § 2.1, avant l'outil
texte([C1, C2, C3, C4, C5, C6, C7, C8]) :-
    c('Z1', true,  false, conditionnel, 3, 1, false, C1),     % niveau 1
    c('B2', false, true,  conditionnel, 1, 2, true,  C2),     % niveau 2
    c('B1', false, true,  conditionnel, 1, 2, true,  C3),     % niveau 2, meme score que B2 : la notation departage
    c('C0', false, true,  conditionnel, 1, 1, false, C4),     % niveau 3, 1 hypothese, 1 preuve
    c('C9', false, true,  conditionnel, 1, 3, false, C5),     % niveau 3, 1 hypothese, 3 preuves : avant C0
    c('D1', false, false, conditionnel, 2, 1, true,  C6),     % niveau 4
    c('E1', false, false, etabli,       0, 1, false, C7),     % niveau 5
    c('F1', false, false, conditionnel, 1, 9, false, C8).     % niveau 6

test(ordre_complet, [true(Ns == ['Z1', 'B1', 'B2', 'C9', 'C0', 'D1', 'E1', 'F1'])]) :-
    texte(Cs), classer_texte(Cs, [pref_disponible(true)], Cl),
    pairs_values(Cl, Vs), maplist([V, N]>>get_dict(notation, V, N), Vs, Ns).
test(rangs_a_partir_de_1, [true(Rs == [1, 2, 3, 4, 5, 6, 7, 8])]) :-
    texte(Cs), classer_texte(Cs, [pref_disponible(true)], Cl), pairs_keys(Cl, Rs).
test(ordre_independant_de_l_entree, [true(Cl1 == Cl2)]) :-
    texte(Cs), reverse(Cs, Rs), classer_texte(Cs, [pref_disponible(true)], Cl1), classer_texte(Rs, [pref_disponible(true)], Cl2).
test(sans_pref_ordre, [true(Ns == ['Z1', 'C9', 'B1', 'B2', 'C0', 'E1', 'F1', 'D1'])]) :-
    % sans a_pref_rang : niveau 1 : Z1 ; niveau 3 : B1, B2, C0, C9 (toutes a 1 hypothese : plus de preuves d'abord, C9 (3), B1 et B2 (2, notation), C0 (1)) ;
    % niveau 5 : E1 ; niveau 6 : F1 (1 hypothese) avant D1 (2 hypotheses, son rang 1 n'etant plus lu)
    texte(Cs0), maplist([C0, C]>>del_dict(a_pref_rang, C0, _, C), Cs0, Cs),
    classer_texte(Cs, [], Cl), pairs_values(Cl, Vs), maplist([V, N]>>get_dict(notation, V, N), Vs, Ns0),
    Ns0 = Ns.
test(notation_en_double, [throws(error(domain_error(notations_distinctes_dans_un_texte, _), _))]) :-
    c('A', false, true, conditionnel, 1, 1, false, C1), c('A', false, false, conditionnel, 1, 1, false, C2),
    classer_texte([C1, C2], [], _).
test(texte_vide, [true(Cl == [])]) :- classer_texte([], [], Cl).
test(ordre_lexicographique_des_codes, [true(Ns == ['11D3', '11D31', '11Q'])]) :-
    c('11Q', false, false, conditionnel, 1, 1, false, C1), c('11D31', false, false, conditionnel, 1, 1, false, C2), c('11D3', false, false, conditionnel, 1, 1, false, C3),
    classer_texte([C1, C2, C3], [], Cl), pairs_values(Cl, Vs), maplist([V, N]>>get_dict(notation, V, N), Vs, Ns).

:- end_tests(classement).

:- begin_tests(details).

test(champs_des_details, [true(Ks == [a_pref_rang, certifie, classe_d_usage, exploitable, niveau, nombre_hypotheses, nombre_preuves, s1_b2, statut])]) :-
    c('A', false, true, conditionnel, 1, 2, true, C0), classer_texte([C0], [pref_disponible(true)], [_-C]),
    details_ordinal(C, [pref_disponible(true)], D), dict_keys(D, Ks).
test(sans_pref_pas_de_a_pref_rang, [true(Ks == [certifie, classe_d_usage, exploitable, niveau, nombre_hypotheses, nombre_preuves, s1_b2, statut])]) :-
    c('A', false, true, conditionnel, 1, 2, aucun, C0), classer_texte([C0], [], [_-C]),
    details_ordinal(C, [], D), dict_keys(D, Ks).

dict_keys(D, Ks) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks0), msort(Ks0, Ks).

:- end_tests(details).
