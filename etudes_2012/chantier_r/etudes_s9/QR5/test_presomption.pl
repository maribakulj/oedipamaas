/*  Brouillon de test (non versionné) du plafond de présomption d'accomplissement (variantes v1-v3 de presomption.pl).
    Les preuves sont celles de la sortie réelle (terme preuve/6 tronqué aux jugements utiles). */
:- use_module('/home/user/wt-qr5/oedipamaas/socle/presomption').
:- use_module(library(plunit)).
:- encoding(utf8).

p(Js, preuve(c, [noyau(n), connaissances(k), graphe(g), langues(en, en)], figuration, [], Js, [])).
j_fall(j([], evenement(v(v_1_1), die), appui(v_3_6, v_3_6, p_3_6, chemin(fall, [202620213, 200358431])))).
j_murder_kill(j([], evenement(v(v_1_1), kill), appui(v_1, v_1, p_1, chemin(murder, [202482425, 201323958])))).
j_end(j([], type(v(e_1_1), death), appui(e_3_3, e_3_3, pn_3_3_3, chemin(end, [114562960])))).
j_sacrifice(j([1], type(v(e_1_2), sacrifice), appui(e_1_2, e_1_2, pn_1_2_2, couverture(sacrifice, 100130846, [[100130846], [100205891]])))).
j_neutre(j([1], type(v(e_1_2), lion), appui(e_1_2, e_1_2, pn, couverture(lion, 1, [[1]])))).

:- begin_tests(presomption).
test(v0_rien, [fail]) :- j_fall(J), p([J], P), presomption:preuve_presomptive(v0-en, scene, P, _).
test(v1_hyperonymie_fall, [true(R == hyperonymie)]) :- j_fall(J), p([J], P), presomption:preuve_presomptive(v1-en, scene, P, R).
test(v1_exempte_le_sens_d_accomplissement, [fail]) :- j_murder_kill(J), p([J], P), presomption:preuve_presomptive(v1-en, scene, P, _).
test(v1_ne_voit_pas_la_polysemie, [fail]) :- j_end(J), p([J], P), presomption:preuve_presomptive(v1-en, scene, P, _).
test(v2_lecture_supposee, [true(R == lecture_supposee)]) :- j_end(J), p([J], P), presomption:preuve_presomptive(v2-en, scene, P, R).
test(v2_garde_le_nom_d_episode, [fail]) :- j_sacrifice(J), p([J], P), presomption:preuve_presomptive(v2-en, scene, P, _).
test(v3_nom_d_episode, [true(R == nom_d_episode)]) :- j_sacrifice(J), p([J], P), presomption:preuve_presomptive(v3-en, scene, P, R).
test(v3_genre_classe_non_vise, [fail]) :- j_sacrifice(J), p([J], P), presomption:preuve_presomptive(v3-en, classe, P, _).
test(un_jugement_neutre_sauve_la_preuve_seulement_si_tous_les_jugements_sont_presomptifs) :-
    j_end(J1), j_neutre(J2), p([J1, J2], P),
    presomption:preuve_presomptive(v2-en, scene, P, lecture_supposee).     % le prédicat dit « un jugement » ; le plafond exige TOUTES les preuves
test(plafond_toutes_les_preuves, [true(S == non_certifie)]) :-
    j_end(J1), p([J1], P1), p([J1], P3),
    setup_call_cleanup(setenv('QR5_VARIANTE', v2), presomption:plafond_presomption(en, scene, [P1, P3], conditionnel, S, _), unsetenv('QR5_VARIANTE')).
test(plafond_une_preuve_saine_garde_le_code, [true(S == conditionnel)]) :-
    j_end(J1), j_neutre(J2), p([J1], P1), p([J2], P2),
    setup_call_cleanup(setenv('QR5_VARIANTE', v2), presomption:plafond_presomption(en, scene, [P1, P2], conditionnel, S, _), unsetenv('QR5_VARIANTE')).
test(determinisme, [true(L == [lecture_supposee])]) :- j_end(J), p([J], P), findall(R, presomption:preuve_presomptive(v2-en, scene, P, R), L).
:- end_tests(presomption).
