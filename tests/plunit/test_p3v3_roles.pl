/*  P3 v0.3 : l'atome complement/3, le rôle d'un complément, T1 (la règle du coordinateur). Attendus écrits d'après la
    spécification seule : SPEC_P3_v03.md §§ 1 à 3, 5.2, 6.1 (CM R1 à R6, R12 à R14) ; SPEC_P3_v02.md §§ 3.1 à 3.3 ;
    § 14 (D-R1 (b)).

    Exigence de la propriétaire couverte : des rôles distincts ; un complément ne se réduit pas à une relation
    interchangeable ; un rôle non décidé ne satisfait jamais un rôle précis.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_roles.pl
    Faux moteur : OEDIPAMAAS_P3_MOTEUR=faux (p3v3_modele.pl).  */
:- use_module(p3v3_commun).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

% =================================================================================================================
% La scène : h, p, b des hommes ; r un roi ; v1 « parler », h agent
% =================================================================================================================

scene(Extra, G) :-
    append([entite(e_h, homme, p_1), entite(e_p, homme, p_1), entite(e_b, homme, p_1), entite(e_r, roi, p_1),
            evenement(v1, parler, p_1), role(v1, agent, e_h)], Extra, Fs),
    graphe(Fs, G).

% la requête « parler à quelqu'un de type T dans le rôle R »
q_role(R, T, requete(q, et([evenement(v(e), parler), role(v(e), R, v(x)), type(v(x), T)]))).
q_compl(L, T, requete(q, et([evenement(v(e), parler), complement(v(e), L, v(x)), type(v(x), T)]))).

vocabulaire([agent, patient, theme, instrument, destinataire, lieu,                 % les six d'avant
             destination, source, accompagnement, beneficiaire, sujet]).            % D-R1 (b), § 14

% r1 (CM R1) : complement(v1, avec, p), site à deux valeurs
r1(Extra, G) :-
    lam(1, v1, avec, e_p, [instrument, accompagnement], L),
    append([complement(v1, avec, e_p)|L], Extra, X), scene(X, G).

st(G, R, T, St) :- q_role(R, T, Q), statut(G, Q, St).

% aucun des onze rôles (avec le type du participant) n'est établi, ni sous hypothèses
aucun_role(G, T, Etablis) :-
    vocabulaire(Rs),
    findall(R-S, ( member(R, Rs), R \== agent, st(G, R, T, S), niv(S, N), N > 0 ), Etablis).

% =================================================================================================================
% La forme des requêtes (v0.2 § 3.2 ; D-R1 (b))
% =================================================================================================================

:- use_module('../../oedipamaas/socle/requetes', [bien_formee/2]).

:- begin_tests(p3v3_requetes, [condition(\+ faux)]).

test(complement_bien_forme) :-
    bien_formee(requete(q, et([evenement(v(e), parler), complement(v(e), 'à', v(x)), type(v(x), roi)])), Es),
    assertion(Es == []).
test(preposition_non_atomique_refusee, [forall(member(L, [1, v(p), ''])), true(Es \== [])]) :-
    bien_formee(requete(q, et([evenement(v(e), parler), complement(v(e), L, v(x))])), Es).
test(deux_sortes_evenement_dans_type, [true(memberchk(deux_sortes(v(e)), Es))]) :-
    bien_formee(requete(q, et([complement(v(e), to, v(x)), type(v(e), roi)])), Es).
test(deux_sortes_referent_en_evenement, [true(memberchk(deux_sortes(v(e)), Es))]) :-
    bien_formee(requete(q, et([evenement(v(e), parler), complement(v(x), to, v(e))])), Es).
% limite : le même identifiant aux deux positions de complement
test(deux_sortes_meme_variable, [true(memberchk(deux_sortes(v(e)), Es))]) :-
    bien_formee(requete(q, complement(v(e), to, v(e))), Es).
test(contrainte_sur_l_evenement_d_un_complement, [true(memberchk(contrainte_sur_evenement(v(e)), Es))]) :-
    bien_formee(requete(q, et([complement(v(e), to, v(x)), meme(v(e), v(x))])), Es).
test(vocabulaire_ferme) :-
    requetes:roles(Rs0), msort(Rs0, Rs), vocabulaire(V0), msort(V0, V), assertion(Rs == V).
test(roles_nouveaux_admis_en_requete, [forall(member(R, [destination, source, accompagnement, beneficiaire, sujet])),
                                       true(Es == [])]) :-
    bien_formee(requete(q, role(v(e), R, v(x))), Es).
test(role_hors_vocabulaire, [forall(member(R, [porteur, 'Destination', recipient, goal, co_agent, topic])),
                             true(memberchk(role_inconnu(R), Es))]) :-
    bien_formee(requete(q, role(v(e), R, v(x))), Es).
% un terme composé (vn(...), option (c) écartée) n'est pas un rôle
test(role_compose_refuse, [true(Es \== [])]) :-
    bien_formee(requete(q, role(v(e), vn(goal), v(x))), Es).

:- end_tests(p3v3_requetes).

% =================================================================================================================
% L'atome complement/3 (v0.2 § 3.3, inchangé en v0.3)
% =================================================================================================================

:- begin_tests(p3v3_complement).

test(appui_positif) :-
    scene([complement(v1, 'à', e_r)], G), q_compl('à', roi, Q), statut(G, Q, S), assertion(S == etablie).
test(appui_egal_avec_passage_de_l_evenement) :-
    scene([complement(v1, 'à', e_r)], G), q_compl('à', roi, Q), preuve1(G, Q, P),
    appuis_des_atomes(P, complement, As), assertion(As == [appui(complement(v1, 'à', e_r), e_r, p_1, egal)]).
test(autre_preposition, [forall(member(L, [de, vers, avec, 'au', 'A']))]) :-
    scene([complement(v1, 'à', e_r)], G), q_compl(L, roi, Q), statut(G, Q, S), assertion(S == inconnue).
% limite : un composé n'est pas son composant
test(compose_distinct, [true(S1-S2 == inconnue-inconnue)]) :-
    scene([complement(v1, 'à_travers', e_r)], G), q_compl('à', roi, Q1), q_compl(travers, roi, Q2),
    statut(G, Q1, S1), statut(G, Q2, S2).
% la langue du texte différente de celle de la requête : aucun appui
test(langue_differente, [true(S == inconnue)]) :-
    scene([langue(en), complement(v1, to, e_r)], G), q_compl(to, roi, Q), statut(G, Q, fr, S).
test(langue_identique, [true(S == etablie)]) :-
    scene([langue(en), complement(v1, to, e_r)], G), q_compl(to, roi, Q), statut(G, Q, en, S).
% aucun appui négatif propre : sous un événement nié, le complément n'est pas « faux »
test(pas_d_appui_negatif, [true(S == inconnue)]) :-
    scene([neg(v2), evenement(v2, parler, p_1), complement(v2, 'à', e_r)], G),
    statut(G, requete(q, complement(v(e), 'à', v(x))), S).
% énonciateur effectif : un participant seulement cité
test(participant_cite, [true(S == non_certifiee)]) :-
    scene([enon(e_q, cite(catalogue)), entite(e_q, roi, p_1), complement(v1, 'à', e_q)], G),
    statut(G, requete(q, et([evenement(v(e), parler), complement(v(e), 'à', v(x))])), S).
test(participant_absent, [forall(member(M, [mod(e_q, possible), por(e_q, non_ancre), neg(e_q)]))]) :-
    scene([M, entite(e_q, roi, p_1), complement(v1, 'à', e_q)], G),
    statut(G, requete(q, complement(v(e), 'à', v(x))), S), assertion(niv(S, 0)).
% le troisième terme est un référent : la coréférence compte
test(coreference, [true(S == etablie)]) :-
    scene([entite(e_q, homme, p_1), coref(e_q, e_r), complement(v1, 'à', e_q)], G),
    q_compl('à', roi, Q), statut(G, Q, S).

% un complément n'est pas une relation entre référents
test(pas_une_relation, [true(S == inconnue)]) :-
    scene([complement(v1, avec, e_p)], G),
    statut(G, requete(q, et([type(v(x), homme), type(v(y), homme), relation(v(x), avec, v(y))])), S).

:- end_tests(p3v3_complement).

% =================================================================================================================
% La validation du terme complement/3 (v0.2 § 3.1)
% =================================================================================================================

:- begin_tests(p3v3_validation_complement).

test(valide) :- scene([complement(v1, 'à', e_r)], G), erreurs(G, E), assertion(E == []).
test(evenement_inconnu) :-
    scene([complement(v9, 'à', e_r)], G), erreurs(G, E),
    assertion(memberchk(evenement_inconnu(complement(v9, 'à', e_r)), E)).
test(entite_inconnue) :-
    scene([complement(v1, 'à', e_zz)], G), erreurs(G, E),
    assertion(memberchk(entite_inconnue(complement(v1, 'à', e_zz)), E)).
test(evenement_a_la_place_de_l_entite, [true]) :-                    % limite : E doit être une entité
    scene([complement(v1, 'à', v1)], G), erreurs(G, E),
    assertion(memberchk(entite_inconnue(complement(v1, 'à', v1)), E)).
test(preposition_non_atomique, [forall(member(L, [3, "à"]))]) :-
    scene([complement(v1, L, e_r)], G), refuse(G).

:- end_tests(p3v3_validation_complement).

% =================================================================================================================
% § 6.1 : les contre-modèles de rôle
% =================================================================================================================

:- begin_tests(p3v3_cm_roles).

% CM-R1 : un appui pris dans une lecture quelconque donnerait « etablie »
test(r1_non_decide, [true(S == inconnue)]) :- r1([], G), st(G, accompagnement, homme, S).
test(r1_aucun_role, [true(L == [])]) :- r1([], G), aucun_role(G, homme, L).
% CM-R2 : l'exclusion décide
test(r2_exclusion_decide, [true(S == etablie)]) :-
    exclure(1, instrument, X), r1([X], G), st(G, accompagnement, homme, S).
test(r2_l_autre_reste_exclu, [true(S == inconnue)]) :-
    exclure(1, instrument, X), r1([X], G), st(G, instrument, homme, S).
% la préférence n'ôte rien (§ 2.2)
test(preference_n_ote_rien, [true(S == inconnue)]) :-
    s(1, Site), r1([prefere([Site=role(instrument)], justif(cadre, verbnet, essai))], G),
    st(G, accompagnement, homme, S).
test(indice_n_ote_rien, [true(S == inconnue)]) :-
    s(1, Site), r1([exclusion_non_attestee([Site=role(instrument)], justif(semblables, x, y))], G),
    st(G, accompagnement, homme, S).
% CM-R3 : bot ne décide jamais rien
test(r3_bot, [true(S == inconnue)]) :-
    lam(1, v1, avec, e_p, [accompagnement, bot], L), scene([complement(v1, avec, e_p)|L], G),
    st(G, accompagnement, homme, S).
test(r3_bot_apres_exclusion, [true(S == inconnue)]) :-              % limite : il ne reste qu'un rôle et bot
    lam(1, v1, avec, e_p, [instrument, accompagnement, bot], L), exclure(1, instrument, X),
    scene([complement(v1, avec, e_p), X|L], G), st(G, accompagnement, homme, S).
% CM-R4 : un complément seul n'est pas un rôle
test(r4_complement_seul, [true(S == inconnue)]) :-
    scene([complement(v1, avec, e_p)], G), st(G, accompagnement, homme, S).
test(r4_aucun_role, [true(L == [])]) :- scene([complement(v1, avec, e_p)], G), aucun_role(G, homme, L).
% limite : une préposition qui porte le nom d'un rôle ne le donne pas
test(preposition_au_nom_de_role, [forall(member(R, [instrument, destinataire, lieu, source, destination, sujet]))]) :-
    scene([complement(v1, R, e_p)], G), st(G, R, homme, S), assertion(S == inconnue).
% CM-R6 : (ρ1), la clause de 0.4, inchangée
test(r6_role_de_g0, [true(S == etablie)]) :-
    scene([role(v1, instrument, e_b)], G), st(G, instrument, homme, S).
test(r6_role_de_g0_sans_egard_a_lambda, [true(S == etablie)]) :-
    lam(1, v1, avec, e_p, [instrument, accompagnement], L),
    scene([role(v1, instrument, e_b), complement(v1, avec, e_p)|L], G), st(G, instrument, homme, S).

% CM-R12 : l'état de l'événement est exigé
r12(G) :-
    decide(v1, 'à', e_r, destinataire, D),
    graphe([entite(e_h, homme, p_1), entite(e_r, roi, p_1), neg(v1), evenement(v1, parler, p_1), role(v1, agent, e_h),
            complement(v1, 'à', e_r), D], G).
test(r12_evenement_nie) :-
    r12(G), st(G, destinataire, roi, S), assertion(niv(S, 0)), assertion(S == inconnue).
test(r12_controle_positif, [true(S == etablie)]) :-
    decide(v1, 'à', e_r, destinataire, D),
    graphe([entite(e_h, homme, p_1), entite(e_r, roi, p_1), evenement(v1, parler, p_1), role(v1, agent, e_h),
            complement(v1, 'à', e_r), D], G), st(G, destinataire, roi, S).

% CM-R13 : un participant non ancré n'est pas présent
r13(Portee, G) :-
    decide(v1, to, e_ed, destination, D),
    graphe([langue(en), entite(e_m, mandylion, p_1), por(e_ed, Portee), entite(e_ed, ville, p_1),
            evenement(v1, apporter, p_1), role(v1, patient, e_m), complement(v1, to, e_ed), D], G).
q13(requete(q, et([evenement(v(e), apporter), role(v(e), destination, v(y))]))).
test(r13_non_ancre, [true(S == inconnue)]) :- r13(non_ancre, G), q13(Q), statut(G, Q, en, S).
test(r13_controle_positif, [true(S == etablie)]) :- r13(represente, G), q13(Q), statut(G, Q, en, S).
test(r13_autre_role, [true(S == inconnue)]) :-
    r13(represente, G), statut(G, requete(q, role(v(e), lieu, v(y))), en, S).

% CM-R14 : une décision par site, non par événement
r14(G) :-
    lam(1, v1, avec, e_p, [instrument, accompagnement], L1), lam(2, v1, 'à', e_r, [destinataire, lieu], L2),
    exclure(1, instrument, X),
    append([[complement(v1, avec, e_p), complement(v1, 'à', e_r), X], L1, L2], E), scene(E, G).
test(r14_seul_le_role_decide, [true(Ss == [accompagnement-etablie, instrument-inconnue,
                                           destinataire-inconnue, lieu-inconnue])]) :-
    r14(G), findall(R-S, ( member(R-T, [accompagnement-homme, instrument-homme, destinataire-roi, lieu-roi]),
                          st(G, R, T, S) ), Ss).
% deux sites sur le même complément événementiel, les deux décidés : chacun son rôle, jamais celui de l'autre
test(deux_sites_decides_non_croises, [true(Ss == [accompagnement-homme-etablie, destinataire-roi-etablie,
                                                  accompagnement-roi-inconnue, destinataire-homme-inconnue])]) :-
    decide(v1, avec, e_p, accompagnement, D1), decide(v1, 'à', e_r, destinataire, D2),
    scene([complement(v1, avec, e_p), complement(v1, 'à', e_r), D1, D2], G),
    findall(R-T-S, ( member(R-T, [accompagnement-homme, destinataire-roi, accompagnement-roi, destinataire-homme]),
                     st(G, R, T, S) ), Ss).

% =================================================================================================================
% T1 : un rôle décidé satisfait lui seul, jamais un autre (les onze rôles)
% =================================================================================================================

test(t1_un_role_decide_ne_satisfait_que_lui, [forall((vocabulaire(Rs), member(R, Rs), R \== agent))]) :-
    decide(v1, zorg, e_p, R, D), scene([complement(v1, zorg, e_p), D], G),
    vocabulaire(Tous),
    findall(R2-S, ( member(R2, Tous), R2 \== agent, st(G, R2, homme, S), S \== inconnue ), L),
    assertion(L == [R-etablie]).
% la préposition ne compte pas pour un rôle décidé (§ 3.1) : mêmes statuts avec « à », « avec », « zorg »
test(preposition_indifferente, [forall(member(L, ['à', avec, derriere, zorg]))]) :-
    decide(v1, L, e_p, destinataire, D), scene([complement(v1, L, e_p), D], G),
    st(G, destinataire, homme, S), assertion(S == etablie).
% un site sans bot réduit par exclusions : la preuve cite le fait décidé
test(appui_rho2_cite_le_fait_decide) :-
    exclure(1, instrument, X), r1([X], G), q_role(accompagnement, homme, Q), preuve1(G, Q, P),
    appuis_des_atomes(P, role, As),
    assertion(As == [appui(role(v1, agent, e_h), e_h, p_1, egal)]
             ; memberchk(appui(role_de_complement(v1, avec, e_p, accompagnement), e_p, p_1, egal), As)).
% une lecture n'appuie jamais un complement d'une autre préposition
test(lecture_n_appuie_pas_un_complement, [true(S == inconnue)]) :-
    decide(v1, avec, e_p, accompagnement, D), scene([complement(v1, avec, e_p), D], G),
    q_compl(accompagnement, homme, Q), statut(G, Q, S).
% le complément reste satisfait par sa seule préposition, que le rôle soit décidé ou non
test(complement_independant_de_lambda, [forall(member(Excl, [sans, avec_exclusion]))]) :-
    ( Excl == sans -> X = [] ; exclure(1, instrument, E), X = [E] ),
    r1(X, G), q_compl(avec, homme, Q), statut(G, Q, S), assertion(S == etablie).
% (ρ2) ne compare pas les langues ; le jumeau complement, si
test(rho2_sans_langue, [true(S1-S2 == etablie-inconnue)]) :-
    decide(v1, to, e_r, destinataire, D), scene([langue(en), complement(v1, to, e_r), D], G),
    q_role(destinataire, roi, Q1), statut(G, Q1, fr, S1), q_compl(to, roi, Q2), statut(G, Q2, fr, S2).
% limite (§ 1.3) : la preuve par cas n'est pas faite en 0.3 : une requête « l'un ou l'autre » n'est pas établie
test(pas_de_preuve_par_cas, [true(S == inconnue)]) :-
    r1([], G),
    Q = requete(q, et([evenement(v(e), parler), type(v(x), homme),
                       ou([role(v(e), instrument, v(x)), role(v(e), accompagnement, v(x))])])),
    statut(G, Q, S).

:- end_tests(p3v3_cm_roles).

% =================================================================================================================
% § 3.1 : état de l'événement, présence, énonciateur, prémisses ; (ρ2) a celles d'un rôle
% =================================================================================================================

% une variante : un marqueur posé sur l'événement v1 ou sur le participant du complément
variante(neg(v1)). variante(mod(v1, possible)). variante(mod(v1, anterieur)). variante(mod(v1, titre)).
variante(por(v1, histoire)). variante(enon(v1, cite(etude))).
variante(mod(e_r, possible)). variante(por(e_r, non_ancre)). variante(neg(e_r)). variante(enon(e_r, cite(etude))).

v_decide(M, G) :-
    decide(v1, 'à', e_r, destinataire, D), scene([M, complement(v1, 'à', e_r), D], G).
v_g0(M, G) :- scene([M, complement(v1, 'à', e_r), role(v1, destinataire, e_r)], G).

:- begin_tests(p3v3_premisses).

test(jamais_etabli_sous_un_etat_non_admissible, [forall(variante(M))]) :-
    v_decide(M, G), q_role(destinataire, roi, Q), statut(G, Q, S), assertion(niv(S, 0)).
% métamorphique : un fait décidé se comporte comme un rôle de G0 (mêmes prémisses, même énonciateur, § 3.1)
test(comme_un_role_de_g0, [forall(variante(M))]) :-
    v_decide(M, G1), v_g0(M, G2), q_role(destinataire, roi, Q), statut(G1, Q, S1), statut(G2, Q, S2),
    assertion(S1 == S2).
test(source_citee, [true(S == non_certifiee)]) :-
    v_decide(enon(e_r, cite(etude)), G), q_role(destinataire, roi, Q), statut(G, Q, S).
% l'existence du porteur niée : « il n'y a pas de roi » (une entité nue niée, seule) ôte la prémisse
test(existence_du_porteur_niee, [true(S == non_certifiee)]) :-
    decide(v1, 'à', e_r, destinataire, D),
    scene([neg(e_n), entite(e_n, roi, p_1), complement(v1, 'à', e_r), D], G),
    statut(G, requete(q, et([evenement(v(e), parler), role(v(e), destinataire, v(x))])), S).
% l'événement nié de façon certaine par un autre événement : la prémisse manque au rôle
test(evenement_contredit, [true(S == non_certifiee)]) :-
    decide(v1, 'à', e_r, destinataire, D),
    scene([complement(v1, 'à', e_r), D, neg(v2), evenement(v2, parler, p_1), role(v2, agent, e_h)], G),
    statut(G, requete(q, role(v(e), destinataire, v(x))), S).

:- end_tests(p3v3_premisses).
