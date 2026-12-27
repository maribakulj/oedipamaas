/*  P3 v0.3 : les preuves, le vérificateur, la version 0.5. Attendus écrits d'après la spécification seule :
    SPEC_P3_v03.md § 3.1 (appui (ρ2)), § 3.3, § 3.6 (vérificateur), § 6.2 (mutations V1 à V7 et l'acceptation),
    § 8.1 (version 0.5, 0.4 admise sans terme nouveau), I-R1 et I-V (§ 9) ; docs/NOYAU.md § 5 et § 6.

    Chaque mutation est portée sur le graphe visé avec son empreinte recalculée (NOYAU § 6 : que le contrôle visé
    rejette, non l'empreinte), et chaque rejet a un témoin : la preuve non altérée est acceptée.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_preuves.pl  */
:- use_module(p3v3_commun).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

base([entite(e_h, homme, p_1), entite(e_p, homme, p_1), entite(e_r, roi, p_1),
      evenement(v1, parler, p_1), role(v1, agent, e_h)]).
scene(Extra, G) :- base(B), append(B, Extra, Fs), graphe(Fs, G).

q(R, T, requete(q, et([evenement(v(e), parler), role(v(e), R, v(x)), type(v(x), T)]))).
q_c(requete(q, et([evenement(v(e), parler), complement(v(e), avec, v(x)), type(v(x), homme)]))).

r1(Extra, G) :-
    lam(1, v1, avec, e_p, [instrument, accompagnement], L), append([complement(v1, avec, e_p)|L], Extra, X), scene(X, G).
r2(G) :- exclure(1, instrument, X), r1([X], G).
r3(G) :- lam(1, v1, avec, e_p, [accompagnement, bot], L), scene([complement(v1, avec, e_p)|L], G).
% deux faits décidés sur deux compléments (accompagnement par « avec », instrument par « à »)
deux(G) :-
    decide(v1, avec, e_p, accompagnement, D1), decide(v1, 'à', e_p, instrument, D2),
    scene([complement(v1, avec, e_p), complement(v1, 'à', e_p), D1, D2], G).

r8(Extra, G) :-
    lam(1, v1, 'à', e_r, [destinataire, lieu], L),
    append([[complement(v1, 'à', e_r), neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h),
             role(v2, destinataire, e_r)], L, Extra], X), scene(X, G).
r8_trois(G) :-
    lam(1, v1, 'à', e_r, [destinataire, lieu, source], L), exclure(1, source, E),
    scene([complement(v1, 'à', e_r), E, neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h),
           role(v2, destinataire, e_r)|L], G).
r7(G) :-
    decide(v1, 'à', e_r, destinataire, D),
    scene([complement(v1, 'à', e_r), D, neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h),
           role(v2, destinataire, e_r)], G).
q_r8(requete(q, et([evenement(v(e), parler), role(v(e), agent, v(x)), type(v(x), homme)]))).

% la preuve acceptée d'un graphe
preuve_acceptee(G, Q, P) :- preuve1(G, Q, P), verif(G, Q, P, V), assertion(V == accepte).
% la preuve mutée, portée sur G avec son empreinte, est rejetée
rejetee(G, Q, P) :-
    avec_graphe_hash(P, G, P1), verif(G, Q, P1, V), assertion(V \== accepte), V \== accepte.

% remplacer l'appui de l'atome de foncteur F
mute_appui(F, Ap1, preuve(I, Vs, R, S, Js, H), preuve(I, Vs, R, S, Js1, H)) :-
    once(( append(A, [j(C, At, _)|B], Js), functor(At, F, _) )), append(A, [j(C, At, Ap1)|B], Js1).
mute_hyps(Hs, preuve(I, Vs, R, S, J, _), preuve(I, Vs, R, S, J, Hs)).
mute_version(V, preuve(I, [noyau(_)|Vs], R, S, J, H), preuve(I, [noyau(V)|Vs], R, S, J, H)).

% =================================================================================================================
% La version (§ 8.1)
% =================================================================================================================

:- begin_tests(p3v3_version).

test(noyau_0_5, [true(V == 'noyau 0.5')]) :- version_du_noyau(V).
test(les_preuves_disent_0_5, [true(V == 'noyau 0.5')]) :-
    scene([], G), q_r8(Q), preuve1(G, Q, preuve(_, [noyau(V)|_], _, _, _, _)).

% l'acceptation contrôlée de 0.4 : ni la preuve ni le graphe n'ont de terme nouveau (les cinq tests existants)
test(preuve_0_4_sur_ancien_graphe_acceptee, [true(V == accepte)]) :-
    scene([], G), q_r8(Q), preuve1(G, Q, P), mute_version('noyau 0.4', P, P4), verif(G, Q, P4, V).
% limite : le graphe porte un complément que la preuve ne cite pas
test(preuve_0_4_graphe_avec_complement, [true(Rs \== [])]) :-
    scene([complement(v1, 'à', e_r)], G), q_r8(Q), preuve_acceptee(G, Q, P), mute_version('noyau 0.4', P, P4),
    verif(G, Q, P4, rejete(Rs)), assertion(memberchk(version_incompatible, Rs)).
test(preuve_0_4_graphe_avec_lambda) :-
    r1([], G), q_r8(Q), preuve_acceptee(G, Q, P), mute_version('noyau 0.4', P, P4),
    verif(G, Q, P4, V), assertion(( V = rejete(Rs), memberchk(version_incompatible, Rs) )).
test(autre_version_refusee, [forall(member(Vn, ['noyau 0.3', 'noyau 0.6', 'noyau 5', x]))]) :-
    scene([], G), q_r8(Q), preuve_acceptee(G, Q, P), mute_version(Vn, P, P1),
    verif(G, Q, P1, V), assertion(( V = rejete(Rs), memberchk(version_incompatible, Rs) )).

:- end_tests(p3v3_version).

% =================================================================================================================
% La forme de la preuve : appuis et hypothèses
% =================================================================================================================

:- begin_tests(p3v3_formes).

test(appui_rho2) :-
    r2(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P),
    appuis_des_atomes(P, role, As),
    assertion(memberchk(appui(role_de_complement(v1, avec, e_p, accompagnement), e_p, p_1, egal), As)).
% I-R1 : aucun appui de role ne cite un complement
test(aucun_appui_de_role_par_complement) :-
    r2(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P),
    appuis_des_atomes(P, role, As), assertion(\+ member(appui(complement(_, _, _), _, _, _), As)).
test(r8_hypothese) :-
    r8([], G), q_r8(Q), preuve_acceptee(G, Q, P), hyps_lsn(P, L),
    s(1, Site), assertion(L = [lsn(lecture(relation), v2, v1, [Site=role(lieu)])]).
test(sans_lambda_aucune_hypothese_de_lecture, [true(L == [])]) :-
    scene([], G), q_r8(Q), preuve1(G, Q, P), hyps_lsn(P, L).
% des deux côtés non décidés : A quelconque, mais acceptée par le vérificateur
test(deux_cotes_temoin_accepte, [true(V == accepte)]) :-
    lam(1, v1, 'à', e_r, [destinataire, lieu], L1), lam(2, v2, 'à', e_r, [destinataire, lieu], L2),
    append([[complement(v1, 'à', e_r), neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h),
             complement(v2, 'à', e_r)], L1, L2], X),
    scene(X, G), q_r8(Q), preuve1(G, Q, P), verif(G, Q, P, V).

:- end_tests(p3v3_formes).

% =================================================================================================================
% § 6.2 : les mutations du vérificateur, toutes rejetées
% =================================================================================================================

:- begin_tests(p3v3_mutations).

% V1 : un appui (ρ2) qui cite un fait non décidé (la preuve de R2 portée sur R1, sur R3)
test(v1_fait_non_decide, [forall(member(Cible, [r1, r3]))]) :-
    r2(G2), q(accompagnement, homme, Q), preuve_acceptee(G2, Q, P),
    ( Cible == r1 -> r1([], G) ; r3(G) ), rejetee(G, Q, P).
test(v1_bot_et_exclusion) :-                                      % limite : il reste un rôle et bot
    r2(G2), q(accompagnement, homme, Q), preuve_acceptee(G2, Q, P),
    lam(1, v1, avec, e_p, [instrument, accompagnement, bot], L), exclure(1, instrument, X),
    scene([complement(v1, avec, e_p), X|L], G), rejetee(G, Q, P).
% V2 : le rôle du fait cité diffère de celui de l'atome
test(v2_autre_role) :-
    deux(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P),
    mute_appui_role(role_de_complement(v1, 'à', e_p, instrument), P, P1), rejetee(G, Q, P1).
test(v2_role_invente) :-
    deux(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P),
    mute_appui_role(role_de_complement(v1, avec, e_p, instrument), P, P1), rejetee(G, Q, P1).
% V3 : un complement cité pour un role, et l'inverse
test(v3_complement_pour_role) :-
    r2(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P),
    mute_appui_role(complement(v1, avec, e_p), P, P1), rejetee(G, Q, P1).
test(v3_role_pour_complement) :-
    r2(G), q_c(Q), preuve_acceptee(G, Q, P),
    mute_appui(complement, appui(role_de_complement(v1, avec, e_p, accompagnement), e_p, p_1, egal), P, P1),
    rejetee(G, Q, P1).
% V4 : un appui (ρ2) sans le complement(V, L, E) dans le graphe
test(v4_sans_complement) :-
    r2(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P),
    mute_appui_role(role_de_complement(v1, sans, e_p, accompagnement), P, P1), rejetee(G, Q, P1).
test(v4_graphe_sans_le_complement) :-
    r2(G0), q(accompagnement, homme, Q), preuve_acceptee(G0, Q, P),
    once(select(complement(v1, avec, e_p), G0, G)), rejetee(G, Q, P).
test(v4_appui_absent_du_graphe) :-
    r2(G0), q(accompagnement, homme, Q), preuve_acceptee(G0, Q, P),
    exclude([F]>>( F = fait_en(_, role_de_complement(_, _, _, accompagnement)) ), G0, G1),
    exclude([F]>>( F = choix(_, _, _) ; F = fait_en(_, _) ; F = exclu(_, _) ), G1, G), rejetee(G, Q, P).
% V5 : dans R8, la négation n'est que possible ; présentée sans hypothèse, ou certaine (R7), la preuve est rejetée
test(v5_sans_hypothese) :-
    r8([], G), q_r8(Q), preuve_acceptee(G, Q, P), mute_hyps([], P, P1), rejetee(G, Q, P1).
test(v5_negation_certaine) :-
    r8([], G8), q_r8(Q), preuve_acceptee(G8, Q, P), r7(G7), rejetee(G7, Q, P).
test(v5_sans_hypothese_sur_r7) :-                                  % limite : ni hypothèse ni rien sur R7
    r8([], G8), q_r8(Q), preuve_acceptee(G8, Q, P), mute_hyps([], P, P0), r7(G7), rejetee(G7, Q, P0).
% V6 : l'affectation fait de V un témoin, est exclue, hors domaine, d'un site étranger, ou N et V échangés
test(v6_temoin, [forall(member(Val, [destinataire, instrument]))]) :-
    r8([], G), q_r8(Q), preuve_acceptee(G, Q, P), s(1, S),
    mute_hyps([hyp(lecture(relation), lecture_sans_negation(v2, v1, [S=role(Val)]))], P, P1), rejetee(G, Q, P1).
test(v6_valeur_exclue) :-
    r8_trois(G), q_r8(Q), preuve_acceptee(G, Q, P), s(1, S),
    mute_hyps([hyp(lecture(relation), lecture_sans_negation(v2, v1, [S=role(source)]))], P, P1), rejetee(G, Q, P1).
test(v6_site_etranger) :-
    r8([], G), q_r8(Q), preuve_acceptee(G, Q, P), s(1, S), s(9, S9),
    mute_hyps([hyp(lecture(relation), lecture_sans_negation(v2, v1, [S=role(lieu), S9=role(lieu)]))], P, P1),
    rejetee(G, Q, P1).
test(v6_n_et_v_echanges) :-
    r8([], G), q_r8(Q), preuve_acceptee(G, Q, P), s(1, S),
    mute_hyps([hyp(lecture(relation), lecture_sans_negation(v1, v2, [S=role(lieu)]))], P, P1), rejetee(G, Q, P1).
test(v6_hypothese_en_double_de_trop) :-
    r2(G), q_r8(Q), preuve_acceptee(G, Q, P), s(1, S),
    mute_hyps([hyp(lecture(relation), lecture_sans_negation(v1, v1, [S=role(accompagnement)]))], P, P1),
    rejetee(G, Q, P1).
% V7 : en-tête 0.4 avec complement cité, ou graphe à Λ ou complement
test(v7_complement_cite) :-
    r2(G), q_c(Q), preuve_acceptee(G, Q, P), mute_version('noyau 0.4', P, P1), rejetee(G, Q, P1).
test(v7_rho2_cite) :-
    r2(G), q(accompagnement, homme, Q), preuve_acceptee(G, Q, P), mute_version('noyau 0.4', P, P1),
    rejetee(G, Q, P1).
test(v7_hypothese_de_lecture) :-
    r8([], G), q_r8(Q), preuve_acceptee(G, Q, P), mute_version('noyau 0.4', P, P1), rejetee(G, Q, P1).

% les mutations classiques (§ 6 de NOYAU ; v0.2 § 11), sur le complément
test(preposition_changee) :-
    r2(G), q_c(Q), preuve_acceptee(G, Q, P),
    mute_appui(complement, appui(complement(v1, 'à', e_p), e_p, p_1, egal), P, P1), rejetee(G, Q, P1).
test(participant_change) :-
    r2(G), q_c(Q), preuve_acceptee(G, Q, P),
    mute_appui(complement, appui(complement(v1, avec, e_h), e_h, p_1, egal), P, P1), rejetee(G, Q, P1).
test(complement_retire) :-
    r2(G0), q_c(Q), preuve_acceptee(G0, Q, P), once(select(complement(v1, avec, e_p), G0, G1)),
    exclude([F]>>( F = choix(_, _, _) ; F = fait_en(_, _) ; F = exclu(_, _) ), G1, G), rejetee(G, Q, P).
test(evenement_nie_apres_coup) :-
    r2(G0), q_c(Q), preuve_acceptee(G0, Q, P), once(select(polarite(v1, pos), G0, G1)), rejetee([polarite(v1, neg)|G1], Q, P).
test(participant_seulement_possible) :-
    r2(G0), q_c(Q), preuve_acceptee(G0, Q, P), once(select(modalite(e_p, affirme), G0, G1)),
    rejetee([modalite(e_p, possible)|G1], Q, P).

% remplacer l'appui de l'atome de rôle qui n'est pas « agent »
mute_appui_role(C, preuve(I, Vs, R, S, Js, H), preuve(I, Vs, R, S, Js1, H)) :-
    once(( append(A, [j(Ch, role(X, Ro, Y), appui(_, E, P, L))|B], Js), Ro \== agent )),
    append(A, [j(Ch, role(X, Ro, Y), appui(C, E, P, L))|B], Js1).

:- end_tests(p3v3_mutations).
