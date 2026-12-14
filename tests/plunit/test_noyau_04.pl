:- encoding(utf8).
/*  Le banc des cas de NOYAU 0.4, tranche 1 (docs/NOYAU_0_4.md), écrit d'après le contrat seul, avant l'implémentation.
    Les attendus sont ceux de donnees_noyau04/cas_0_4.pl (non modifiés). Pour chaque cas : le K de test, le graphe, la
    requête ; satisfaction:satisfaire/5 avec langue_requete(LQ) ET satisfaction_reference (même vue) ; statut et hypothèses
    comparés ; chaque preuve rendue passée à verificateur:verifier/6, qui doit l'accepter. Puis le banc de mutations
    (§ 5) : chaque preuve altérée est rejetée, avec la raison attendue.

    Les cas de TRANCHE 2 (individus, noms propres ; t2_01 à t2_08 et m17 à m20) ne sont pas exécutés ici : leur
    implémentation est une autre tranche (§ 8). Ils restent dans cas_0_4.pl.

    Les interfaces supposées sont listées en tête de donnees_noyau04/t_harnais.pl.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

% tous les cas de la tranche 1, avec la liste des problèmes ; un test échoue s'il y en a, et les affiche
pour_tous_les_cas(Nom, Pred) :-
    findall(Id, cas_tranche_1(Id), Ids),
    findall(Id-Pb, ( member(Id, Ids), call(Pred, Id, Pbs), member(Pb, Pbs) ), Tous),
    signaler(Nom, Tous),
    Tous == [].

:- begin_tests(noyau_04_k_de_test).

% les K de test eux-mêmes respectent INV-K1, K2, K3, X1 : ce banc ne dépend d'aucune implémentation (il valide le harnais)
test(invariants_des_k_de_test) :-
    findall(Nom-Mode-Pb, ( member(Nom-Mode, [k1-complet, k1-attestees_seules, k1_agneau_clos-complet, k1_bat_ouvert-complet,
                                      k_e3-complet, k_ouvert-complet, k_ouvert-attestees_seules, k_langues-complet,
                                      k_lp-complet, k_lp_en-complet, k_lp_en-attestees_seules, k_lp_fr-complet]),
                           k_module(Nom, Mode, K), problemes_invariants_k(K, Pbs), member(Pb, Pbs) ), Tous),
    Tous == [].
test(mode_attestees_seules_ne_garde_que_le_certain) :-
    k_module(k1, attestees_seules, K),
    findall(F, ( K:fondement(F, Fo), \+ t_harnais:certain(Fo) ), Hors), assertion(Hors == []),
    % point 10 : « lion » (fr) n a qu un sens proposé : retenu, aucun sens visible ; « lion » (en) reste
    assertion(\+ K:sens(fr, n, lion, _)), assertion(K:retenu(fr, n, lion)), assertion(K:sens(en, n, lion, c_lion)),
    % « dragon » (fr) : un sens attesté, un sens proposé : retenu, mais il GARDE son sens attesté et perd le proposé ; « agneau » de même
    assertion(K:retenu(fr, n, dragon)), assertion(K:sens(fr, n, dragon, c_dragon_monstre)), assertion(\+ K:sens(fr, n, dragon, c_dragon_soldat)),
    assertion(K:retenu(fr, n, agneau)), assertion(K:sens(fr, n, agneau, c_agneau_animal)), assertion(\+ K:sens(fr, n, agneau, c_agneau_viande)),
    % un mot retenu n a aucun exhaustif (INV-K4)
    assertion(\+ K:exhaustif(sens(fr, n, dragon))), assertion(\+ K:exhaustif(sens(fr, n, agneau))),
    % un inclus retiré retire son sous
    assertion(\+ K:inclus(c_reptile_fabuleux, c_dragon_monstre)), assertion(\+ K:sous(c_reptile_fabuleux, c_dragon_monstre)).
test(mode_complet_rend_les_fondements) :-
    k_module(k1, complet, K),
    assertion(K:fondement(sens(fr, n, lion, c_lion),
                          hypothese(connaissance_non_attestee, prov(essai), conditions(fr, essai)))),
    assertion(K:fondement(inclus(c_griffon, c_monstre),
                          hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))),
    assertion(K:fondement(sous(c_griffon, c_monstre),
                          hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))),
    assertion(K:fondement(exhaustif(sens(en, n, panther)),
                          hypothese(connaissance_non_attestee, prov(essai), conditions(en, essai)))).
% point 13 : le harnais déclare K:lexique_partiel/1 pour les K qui portent l'entrée lexique_partiel(L), dans les deux modes, et eux seuls
test(lexique_partiel_declare_par_le_harnais) :-
    k_module(k_lp_en, complet, K1), assertion(K1:lexique_partiel(en)), assertion(\+ K1:lexique_partiel(fr)),
    k_module(k_lp_en, attestees_seules, K2), assertion(K2:lexique_partiel(en)), assertion(\+ K2:lexique_partiel(fr)),
    k_module(k_lp_fr, complet, K3), assertion(K3:lexique_partiel(fr)), assertion(\+ K3:lexique_partiel(en)),
    k_module(k_lp, complet, K4), assertion(\+ K4:lexique_partiel(_)),
    k_module(k1, complet, K5), assertion(\+ K5:lexique_partiel(_)),
    % l'entrée n'est pas un fait de connaissance : ni sens, ni fondement, ni nœud de plus
    assertion(\+ K1:sens(en, n, lion, _)), assertion(\+ ( K1:fondement(F, _), F = lexique_partiel(_) )),
    assertion(\+ K1:concept(en)),
    t_harnais:k_sans_lexique_partiel(c01_lionne_exhaustive, K6), assertion(\+ K6:lexique_partiel(_)),
    t_harnais:k_sans_lexique_partiel(p13_lion_seul_lexique_partiel_en, K7), assertion(\+ K7:lexique_partiel(_)),
    assertion(K7:sens(en, n, lioness, c_lionne)),
    K7:version(V7), K1:version(V1), assertion(V7 == V1).
test(variantes) :-
    k_module(k1_agneau_clos, complet, K), assertion(\+ K:sens(fr, n, agneau, c_agneau_viande)),
    assertion(K:exhaustif(sens(fr, n, agneau))),
    k_module(k1_bat_ouvert, complet, K2), assertion(\+ K2:exhaustif(sens(en, n, bat))).

:- end_tests(noyau_04_k_de_test).

:- begin_tests(noyau_04_cas).

test(moteur_optimise_statut_et_hypotheses) :-
    pour_tous_les_cas(moteur_optimise, problemes_cas_optimise).
test(moteur_de_reference_statut_et_hypotheses) :-
    pour_tous_les_cas(moteur_de_reference, problemes_cas_reference).
test(vues_identiques_des_deux_moteurs) :-
    pour_tous_les_cas(vues, problemes_cas_vues).
test(preuves_acceptees_par_le_verificateur) :-
    pour_tous_les_cas(verificateur, problemes_cas_verifie).
test(hypotheses_triees_sans_doublon_de_forme_hyp) :-
    pour_tous_les_cas(forme_des_hypotheses, problemes_cas_tri).

% E1, E2 : la langue de la requête est une option obligatoire (§ 3.1) ; absente, une erreur options_invalides
test(langue_requete_obligatoire, [throws(error(options_invalides(_), _))]) :-
    t_harnais:preparer(c01_lionne_exhaustive, K, G, Q, _, _, _),
    satisfaction:satisfaire(K, G, Q, [], _).

:- end_tests(noyau_04_cas).

:- begin_tests(noyau_04_mutations).

test(banc_non_vide) :-
    mutations_tranche_1(Ms), length(Ms, N), assertion(N >= 30).
test(toute_mutation_rejetee_avec_la_raison_attendue) :-
    mutations_tranche_1(Ms),
    findall(Id-Pb, ( member(M, Ms), M = m(Id, _, _, _), problemes_mutation(M, Pbs), member(Pb, Pbs) ), Tous),
    signaler(mutations, Tous),
    Tous == [].
% la preuve non altérée des mêmes cas est acceptée (contre-épreuve : le banc ne rejette pas tout)
test(contre_epreuve_preuves_non_alterees) :-
    mutations_tranche_1(Ms), findall(C, member(m(_, C, _, _), Ms), Cs0), sort(Cs0, Cs),
    findall(C-Pb, ( member(C, Cs), problemes_cas_verifie(C, Pbs), member(Pb, Pbs) ), Tous),
    signaler(contre_epreuve, Tous),
    Tous == [].

% le harnais lui-même : chaque mutation s'applique à une preuve écrite à la main d'après le contrat (ne dépend d'aucun moteur)
test(harnais_chaque_mutation_s_applique) :-
    mutations_tranche_1(Ms),
    findall(Id-Pb, ( member(M, Ms), M = m(Id, _, _, _), problemes_application(M, Pbs), member(Pb, Pbs) ), Tous),
    signaler(application_des_mutations, Tous),
    Tous == [].

:- end_tests(noyau_04_mutations).

% =================================================================================================================
% Le délai doux (§ 3.4, P9, D32) : ce que 0.4 y ajoute
% =================================================================================================================

pb_delai(Id, Pb) :- t_harnais:avec_exceptions(user:pb_delai_(Id, Pbs), Pbs), member(Pb, Pbs).
pb_delai_(Id, Pbs) :-
    t_harnais:preparer(Id, K, G, Q, _, LQ, _),
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(S0, _, C0)),
    t_harnais:vue_optimisee(K, G, Q, LQ, V0),
    findall(P, ( member(T, [0.0001, 0.0005, 0.002, 0.01]),
                 satisfaction:satisfaire(K, G, Q, [langue_requete(LQ), temps(T)], resultat(S, _, C)),
                 (   S == incomplet -> fail
                 ;   S == etablie_sous_hypotheses, ( S0 \== etablie_sous_hypotheses ; C \== complet ) -> P = d32(T, S, C)
                 ;   S == etablie, S0 \== etablie -> P = etablie_sans_l_etre(T, S0)
                 ;   S \== S0 -> P = statut_different_sans_interruption(T, S0, S)
                 ) ), P1),
    t_harnais:vue_optimisee(K, G, Q, LQ, V1),
    (   V1 == V0, C0 == complet -> P2 = [] ; P2 = [recalcul_different_ou_incomplet(S0, C0)] ),
    append(P1, P2, Pbs).

% un K qui délègue à k1 et lève time_limit_exceeded dans la primitive nommée ; sans option temps/1 elle sort de satisfaire/5
piege(Prim, Cas, E) :-
    t_harnais:k_module(k1, complet, K0),
    atomic_list_concat([k04_piege, Prim, Cas], '_', M),
    (   current_module(M) -> true
    ;   forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                            cle_de_nom/2, alias/2, distincts_documentes/3, retenu/3]),
               ( functor(H, N, A), H =.. [_|As],
                 (   N == Prim -> assertz(M:(H :- throw(time_limit_exceeded)))
                 ;   Corps =.. [N|As], assertz(M:(H :- K0:Corps)) ) ))
    ),
    t_harnais:preparer(Cas, _, G, Q, _, LQ, _),
    catch(( satisfaction:satisfaire(M, G, Q, [langue_requete(LQ)], _), E = rien ), E, true).

:- begin_tests(noyau_04_delai).

% (c) un calcul interrompu ne rend jamais etablie_sous_hypotheses (D32) ; il ne rend etablie que pour une solution sans
% hypothèse, que la même requête sans limite rend aussi (b : les tables ne sont pas réutilisées incomplètes : le recalcul
% après interruption donne exactement le résultat du calcul sans limite)
test(interruption_ne_conclut_jamais_sous_hypotheses_et_le_recalcul_est_identique) :-
    findall(Id-Pb, ( cas_tranche_1(Id), pb_delai(Id, Pb) ), Mal),
    signaler(delai, Mal), Mal == [].

% (a) K ne rattrape aucune exception : time_limit_exceeded levée par K traverse sens/4, fondement/2, exhaustif/1
test(a_exception_de_k_traverse_sens) :- piege(sens, c04_lion_anglais_polyseme, E), E == time_limit_exceeded.
test(a_exception_de_k_traverse_fondement) :- piege(fondement, c05_lion_francais_complet, E), E == time_limit_exceeded.
test(a_exception_de_k_traverse_exhaustif) :- piege(exhaustif, c01_lionne_exhaustive, E), E == time_limit_exceeded.

:- end_tests(noyau_04_delai).
