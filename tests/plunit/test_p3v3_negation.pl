/*  P3 v0.3 : la négation d'un événement (N1) avec les compléments et les lectures, l'entité nue (N2). Attendus écrits
    d'après la spécification seule : SPEC_P3_v02.md § 3.4 et § 6.1 (CM-A à CM-F) ; SPEC_P3_v03.md § 3.3, § 3.4,
    § 5.4 (lemme N), § 6.1 (CM R7 à R10).

    N1-certain(N, V) : T_i(N, V) pour toute lecture admissible i (définition du § 3.3). N1-possible : sur-approximation
    N1-poss' du § 3.3. Une négation possible n'est jamais un appui négatif : elle est l'hypothèse
    lecture_sans_negation(N, V, A), avec A sous laquelle T_A(N, V) est faux.

    Exigence de la propriétaire : un rôle non décidé ne satisfait jamais un rôle précis, et n'est pas pris pour un autre
    dans une négation ; garanties conservées.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_negation.pl  */
:- use_module(p3v3_commun).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

q_parler(requete(q, et([evenement(v(e), parler), role(v(e), agent, v(x)), type(v(x), homme)]))).

% =================================================================================================================
% § 6.1 de la v0.2 : CM-A à CM-F (sans Λ)
% =================================================================================================================

cm_a(G) :-
    graphe([entite(e_c, homme, p_1), entite(e_pain, pain, p_1), entite(e_ap, apotre, p_1), entite(e_f, foule, p_1),
            evenement(v1, donner, p_1), role(v1, agent, e_c), role(v1, theme, e_pain), complement(v1, 'à', e_ap),
            neg(v2), evenement(v2, donner, p_1), role(v2, agent, e_c), role(v2, theme, e_pain), complement(v2, 'à', e_f)], G).

:- begin_tests(p3v3_cm_v02).

% « il ne donne pas le pain à la foule » ne contredit pas « il donne le pain aux apôtres »
test(a_negation_etrangere, [true(S == etablie)]) :-
    cm_a(G), statut(G, requete(q, et([evenement(v(e), donner), role(v(e), agent, v(x)), type(v(x), homme)])), S).
% négatif : avec le même destinataire, la négation contredit
test(a_meme_complement_contredit, [true(S == contradictoire)]) :-
    graphe([entite(e_c, homme, p_1), entite(e_ap, apotre, p_1),
            evenement(v1, donner, p_1), role(v1, agent, e_c), complement(v1, 'à', e_ap),
            neg(v2), evenement(v2, donner, p_1), role(v2, agent, e_c), complement(v2, 'à', e_ap)], G),
    statut(G, requete(q, et([evenement(v(e), donner), role(v(e), agent, v(x)), type(v(x), homme)])), S).
% limite : un événement nié sans complément nie le prédicat d'un événement à complément (§ 1.1 : ses rôles suffisent)
test(a_nie_sans_complement, [true(S == contradictoire)]) :-
    graphe([entite(e_c, homme, p_1), entite(e_ap, apotre, p_1),
            evenement(v1, donner, p_1), role(v1, agent, e_c), complement(v1, 'à', e_ap),
            neg(v2), evenement(v2, donner, p_1), role(v2, agent, e_c)], G),
    statut(G, requete(q, et([evenement(v(e), donner), role(v(e), agent, v(x)), type(v(x), homme)])), S).
% limite : V doit avoir la même préposition
test(a_autre_preposition_ne_nie_pas, [true(S == etablie)]) :-
    graphe([entite(e_c, homme, p_1), entite(e_ap, apotre, p_1),
            evenement(v1, donner, p_1), role(v1, agent, e_c), complement(v1, 'à', e_ap),
            neg(v2), evenement(v2, donner, p_1), role(v2, agent, e_c), complement(v2, vers, e_ap)], G),
    statut(G, requete(q, et([evenement(v(e), donner), role(v(e), agent, v(x)), type(v(x), homme)])), S).

% CM-B : « à aucun roi » ne nie pas tous les rois (N2)
test(b_entite_nue_de_complement, [true(S == etablie)]) :-
    graphe([entite(e_r1, roi, p_1), entite(e_h, homme, p_1), evenement(v1, parler, p_1), role(v1, agent, e_h),
            complement(v1, 'à', e_r2), neg(e_r2), entite(e_r2, roi, p_1)], G),
    statut(G, requete(q, type(v(x), roi)), S).
test(b_entite_vraiment_nue, [true(niv(S, 0))]) :-
    graphe([entite(e_r1, roi, p_1), neg(e_r2), entite(e_r2, roi, p_1)], G),
    statut(G, requete(q, type(v(x), roi)), S).

% CM-C : la prémisse « événement » d'un complément
test(c_evenement_contredit, [true(S == non_certifiee)]) :-
    graphe([entite(e_h, homme, p_1), entite(e_ap, apotre, p_1), evenement(v1, donner, p_1), role(v1, agent, e_h),
            complement(v1, 'à', e_ap), neg(v2), evenement(v2, donner, p_1)], G),
    statut(G, requete(q, et([complement(v(e), 'à', v(y)), type(v(y), apotre)])), S).

% CM-D : antérieur ; CM-E : participant non ancré ; CM-F : une autre préposition
test(d_anterieur, [true(S == inconnue)]) :-
    graphe([entite(e_r, roi, p_1), mod(v1, anterieur), evenement(v1, parler, p_1), complement(v1, 'à', e_r)], G),
    statut(G, requete(q, et([evenement(v(e), parler), complement(v(e), 'à', v(y)), type(v(y), roi)])), S).
test(e_non_ancre, [true(S == inconnue)]) :-
    graphe([entite(e_h, homme, p_1), por(e_t, non_ancre), entite(e_t, arbre, p_1), evenement(v1, lier, p_1),
            role(v1, patient, e_h), complement(v1, 'à', e_t)], G),
    statut(G, requete(q, et([evenement(v(e), lier), complement(v(e), 'à', v(y)), type(v(y), arbre)])), S).
test(f_autre_preposition, [true(S == inconnue)]) :-
    graphe([entite(e_h, homme, p_1), entite(e_t, temple, p_1), evenement(v1, marcher, p_1), role(v1, agent, e_h),
            complement(v1, de, e_t)], G),
    statut(G, requete(q, et([evenement(v(e), marcher), complement(v(e), 'à', v(y))])), S).

:- end_tests(p3v3_cm_v02).

% =================================================================================================================
% § 6.1 de la v0.3 : R7 à R10
% =================================================================================================================

% R7 et R8 : v1 « parler » (h) à r ; v2 nié (h), role(destinataire) r
r78(LambdaV1, Extra, G) :-
    append([[entite(e_h, homme, p_1), entite(e_r, roi, p_1),
             evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r),
             neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), role(v2, destinataire, e_r)],
            LambdaV1, Extra], Fs),
    graphe(Fs, G).
r7(G) :- decide(v1, 'à', e_r, destinataire, D), r78([D], [], G).
r8(Valeurs, Extra, G) :- lam(1, v1, 'à', e_r, Valeurs, L), r78(L, Extra, G).

% R9 et R10 : v1 (h) à r, décidé destinataire ; v2 nié (h) à r
r910(LambdaV2, G) :-
    decide(v1, 'à', e_r, destinataire, D1),
    append([[entite(e_h, homme, p_1), entite(e_r, roi, p_1),
             evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r), D1,
             neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), complement(v2, 'à', e_r)], LambdaV2], Fs),
    graphe(Fs, G).

% le statut et les hypothèses de lecture de la première preuve
etat(G, Q, S, Hs) :-
    resultat(G, Q, resultat(S, El, _)),
    ( S == etablie_sous_hypotheses, El = [P|_] -> hyps_lsn(P, L), maplist([lsn(_, N, V, A), N-V-A]>>true, L, Hs) ; Hs = [] ).
etat(G, S, Hs) :- q_parler(Q), etat(G, Q, S, Hs).

:- begin_tests(p3v3_cm_negation).

test(r7_fait_decide_nie, [true(S == contradictoire)]) :- r7(G), etat(G, S, _).
test(r7_sans_lambda, [true(S == etablie)]) :- r78([], [], G), etat(G, S, _).
test(r7_site_reduit_par_exclusion, [true(S == contradictoire)]) :-
    exclure(1, lieu, X), r8([destinataire, lieu], [X], G), etat(G, S, _).
% limite : le fait décidé est un autre rôle que celui que nie v2
test(r7_autre_role_decide, [true(S == etablie)]) :-
    decide(v1, 'à', e_r, lieu, D), r78([D], [], G), etat(G, S, _).
% « la même classe » est la coréférence, non le type
test(r7_autre_roi, [true(S == etablie)]) :-
    decide(v1, 'à', e_r, destinataire, D),
    graphe([entite(e_h, homme, p_1), entite(e_r, roi, p_1), entite(e_r2, roi, p_1),
            evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r), D,
            neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), role(v2, destinataire, e_r2)], G),
    etat(G, S, _).
test(r7_meme_classe_par_coreference, [true(S == contradictoire)]) :-
    decide(v1, 'à', e_r, destinataire, D),
    graphe([entite(e_h, homme, p_1), entite(e_r, roi, p_1), entite(e_r2, roi, p_1), coref(e_r, e_r2),
            evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r), D,
            neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), role(v2, destinataire, e_r2)], G),
    etat(G, S, _).

% R8 : non décidé côté V -> sous hypothèses, avec A = [s1=role(lieu)]
test(r8_possible, [true(S-Hs == etablie_sous_hypotheses-[v2-v1-[Site=role(lieu)]])]) :-
    s(1, Site), r8([destinataire, lieu], [], G), etat(G, S, Hs).
test(r8_l_hypothese_est_une_lecture_de_relation, [true(Nat == lecture(relation))]) :-
    r8([destinataire, lieu], [], G), q_parler(Q), preuve1(G, Q, P), hyps_lsn(P, [lsn(Nat, _, _, _)]).
% la solution qui ne passe que par un rôle, ou un complément, de v1 passe par v1 : sous hypothèses aussi
test(r8_par_le_role_seul, [true(S == etablie_sous_hypotheses)]) :-
    r8([destinataire, lieu], [], G), statut(G, requete(q, role(v(e), agent, v(x))), S).
test(r8_par_le_complement_seul, [true(S == etablie_sous_hypotheses)]) :-
    r8([destinataire, lieu], [], G),
    statut(G, requete(q, et([complement(v(e), 'à', v(y)), type(v(y), roi)])), S).
% limite : l'exclusion de « lieu » rend la négation certaine ; celle de « destinataire » l'efface
test(r8_exclu_lieu, [true(S == contradictoire)]) :-
    exclure(1, lieu, X), r8([destinataire, lieu], [X], G), etat(G, S, _).
test(r8_exclu_destinataire, [true(S == etablie)]) :-
    exclure(1, destinataire, X), r8([destinataire, lieu], [X], G), etat(G, S, _).
% bot côté V : « destinataire » seul et bot -> possible, A = [s1=bot]
test(r8_bot_cote_v, [true(S-Hs == etablie_sous_hypotheses-[v2-v1-[Site=bot]])]) :-
    s(1, Site), r8([destinataire, bot], [], G), etat(G, S, Hs).
% négatif : aucune valeur admissible ne satisfait le requis -> ni appui ni hypothèse
test(r8_sans_destinataire_dans_le_domaine, [true(S-Hs == etablie-[])]) :-
    r8([lieu, instrument], [], G), etat(G, S, Hs).

% R9 : non décidé côté N -> les requis de tous ses sites comptent
test(r9_site_de_n, [true(S-Hs == etablie_sous_hypotheses-[v2-v1-[Site=role(lieu)]])]) :-
    s(2, Site), lam(2, v2, 'à', e_r, [destinataire, lieu], L), r910(L, G), etat(G, S, Hs).
test(r9_exclu_lieu_cote_n, [true(S == contradictoire)]) :-
    lam(2, v2, 'à', e_r, [destinataire, lieu], L), exclure(2, lieu, X), r910([X|L], G), etat(G, S, _).
% bot côté N : bot n'ajoute aucun requis, mais « lieu » reste dans ReqTous
test(r9_bot_cote_n, [true(S-Hs == etablie_sous_hypotheses-[v2-v1-[Site=role(lieu)]])]) :-
    s(2, Site), lam(2, v2, 'à', e_r, [lieu, bot], L), r910(L, G), etat(G, S, Hs).
test(r9_bot_et_destinataire_cote_n, [true(S == contradictoire)]) :-
    lam(2, v2, 'à', e_r, [destinataire, bot], L), r910(L, G), etat(G, S, _).

% R10 : v2 décidé lieu (deux écritures du fait décidé) -> pas de négation ; la v0.2 rendait « contradictoire »
test(r10_fait_sans_contexte, [true(S-Hs == etablie-[])]) :-
    decide(v2, 'à', e_r, lieu, D), r910([D], G), etat(G, S, Hs).
test(r10_site_reduit, [true(S-Hs == etablie-[])]) :-
    lam(2, v2, 'à', e_r, [destinataire, lieu], L), exclure(2, destinataire, X), r910([X|L], G), etat(G, S, Hs).
test(r10_site_a_une_valeur, [true(S-Hs == etablie-[])]) :-
    lam(2, v2, 'à', e_r, [lieu], L), r910(L, G), etat(G, S, Hs).
% sans Λ côté N : la règle de la v0.2 (rôles et compléments de N)
test(r10_sans_lambda_de_n, [true(S == contradictoire)]) :- r910([], G), etat(G, S, _).

% les deux côtés non décidés : il existe une lecture sans témoin (v1 = lieu et v2 = destinataire, par exemple) ;
% A, non unique, est contrôlée par le vérificateur (test_p3v3_preuves.pl)
test(deux_cotes_non_decides, [true(S == etablie_sous_hypotheses)]) :-
    lam(1, v1, 'à', e_r, [destinataire, lieu], L1), lam(2, v2, 'à', e_r, [destinataire, lieu], L2),
    append([[entite(e_h, homme, p_1), entite(e_r, roi, p_1),
             evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r),
             neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), complement(v2, 'à', e_r)], L1, L2], Fs),
    graphe(Fs, G), etat(G, S, _).

% le complément de N reste exigé de V (v0.2), même si Λ décide le même rôle des deux côtés
test(complement_toujours_exige, [true(S == etablie)]) :-
    decide(v1, vers, e_r, destinataire, D1), decide(v2, 'à', e_r, destinataire, D2),
    graphe([entite(e_h, homme, p_1), entite(e_r, roi, p_1),
            evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, vers, e_r), D1,
            neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), complement(v2, 'à', e_r), D2], G),
    etat(G, S, _).
% « chaque participant E présent » : un participant de N non ancré ôte toute force à la négation
test(participant_de_n_absent, [true(S == etablie)]) :-
    decide(v1, 'à', e_r, destinataire, D1), decide(v2, 'à', e_x, destinataire, D2),
    graphe([entite(e_h, homme, p_1), entite(e_r, roi, p_1), por(e_x, non_ancre), entite(e_x, roi, p_1), coref(e_r, e_x),
            evenement(v1, parler, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r), D1,
            neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h), complement(v2, 'à', e_x), D2], G),
    etat(G, S, _).
% une solution qui n'emploie pas l'événement douteux reste sans hypothèse (v3 « chanter » n'est pas concerné)
test(autre_solution_sans_hypothese, [true(S == etablie)]) :-
    r8([destinataire, lieu], [evenement(v3, chanter, p_1), role(v3, agent, e_h)], G),
    statut(G, requete(q, et([role(v(e), agent, v(x)), type(v(x), homme)])), S).
% le prédicat nié descend la seule inclusion : nier « bercer » ne nie pas « tenir » ; nier « tenir » nie « bercer »
test(hierarchie_sous_lambda, [true(S1-S2 == etablie-contradictoire)]) :-
    decide(v1, 'à', e_r, destinataire, D),
    Base = [entite(e_h, homme, p_1), entite(e_r, roi, p_1), role(v1, agent, e_h), complement(v1, 'à', e_r), D,
            neg(v2), role(v2, agent, e_h), role(v2, destinataire, e_r)],
    graphe([evenement(v1, tenir, p_1), evenement(v2, bercer, p_1)|Base], G1),
    graphe([evenement(v1, bercer, p_1), evenement(v2, tenir, p_1)|Base], G2),
    statut(G1, requete(q, et([evenement(v(e), tenir), role(v(e), agent, v(x))])), S1),
    statut(G2, requete(q, et([evenement(v(e), bercer), role(v(e), agent, v(x))])), S2).

:- end_tests(p3v3_cm_negation).
