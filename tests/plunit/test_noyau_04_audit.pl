:- encoding(utf8).
/*  Les tests de NOYAU 0.4 issus de l'audit de sûreté, écrits d'après docs/NOYAU_0_4.md (section « Corrections de
    l'orchestrateur après l'audit de sûreté », points 7 à 10, avec § 1.4 et § 2 à 3.3) et non d'après l'implémentation.

    Les cas d'acceptation (aud7_*, aud8_*, aud9_*, aud10_*) et leurs mutations (m21 à m32) sont dans
    donnees_noyau04/cas_0_4.pl ; ils sont exécutés par test_noyau_04.pl (les deux moteurs, le vérificateur, les mutations)
    et par test_verificateur_04.pl (les mutations contre le vérificateur). Ce fichier ajoute :
      - noyau_04_audit_k            les K de test des nouveaux cas respectent les invariants (dont INV-K4, point 10), et
                                    exportent K:retenu/3 ; un mot retenu garde ses sens certains ;
      - noyau_04_audit_modele       sans aucun moteur : la classe des négations (§ 3.3) et INC-4 (point 7) du modèle de test ;
      - noyau_04_audit_ordre_de_chargement   G5 de l'audit (verificateur:instancie/3) : le vérificateur accepte des preuves
                                    valides, quel que soit l'ordre de chargement (deux processus fils) ;
      - noyau_04_audit_garantie_conservatrice   (a) en attestees_seules aucune preuve ne porte d'hypothèse de connaissance ;
                                    (b1) en attestees_seules, aucune négation n'est certaine à travers un mot retenu, et
                                    toute preuve qui emploie un mot retenu en appui positif porte sens_inventorie ;
                                    (b2) sur un texte sans négation, le statut en attestees_seules n'est jamais plus fort
                                    que celui en complet (point 10 : la propriété d'origine « jamais plus fort, même avec une
                                    négation » n'est pas une conséquence du contrat ; cas 114 et 119 de cas_0_4.pl).
                                    Ordre des statuts : force_du_statut/2 ci-dessous. Propriétés générées (chacune avec le
                                    moteur optimisé et le moteur de référence) :
        OEDIPAMAAS_GRAINE_NOYAU04   la graine (entier ; défaut 20261206), affichée ;
        OEDIPAMAAS_CAS_NOYAU04      le nombre de cas par propriété (défaut 120).
    Les interfaces supposées sont listées en tête de donnees_noyau04/t_harnais.pl.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module(donnees_noyau04/t_modele).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(occurs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).

:- prolog_load_context(directory, D), asserta(racine_audit(D)).

nouveaux_k([k_aud_a1, k_aud_a2, k_aud_a3, k_aud_a7, k_aud_a7c, k_aud_a8, k_aud_a9, k_aud_b, k_aud_bat, k_aud_sans_bat,
            k_aud_bat_att, k_aud_114, k_aud_119]).

% =================================================================================================================
% Les K de test des nouveaux cas, et K:retenu/3 (§ 1.4, point 9)
% =================================================================================================================

:- begin_tests(noyau_04_audit_k).

test(invariants_des_k_des_nouveaux_cas) :-
    nouveaux_k(Ns),
    findall(Nom-Mode-Pb, ( member(Nom, Ns), member(Mode, [complet, attestees_seules]),
                           k_module(Nom, Mode, K), problemes_invariants_k(K, Pbs), member(Pb, Pbs) ), Tous),
    signaler(invariants_k_audit, Tous), Tous == [].
% retenu/3 : vide en complet ; en attestees_seules, un fait par (langue, catégorie, mot) dont un sens est retiré
test(retenu_vide_en_complet) :-
    nouveaux_k(Ns),
    forall(member(Nom, Ns), ( k_module(Nom, complet, K), \+ K:retenu(_, _, _) )).
test(retenu_en_attestees_seules) :-
    % bat n a qu un sens proposé : retenu, aucun sens visible (point 10 : il perd ses sens non certains)
    k_module(k_aud_bat, attestees_seules, K),
    assertion(K:retenu(fr, n, bat)), assertion(\+ K:sens(fr, n, bat, _)),
    assertion(\+ K:retenu(en, n, bat)),                                   % la retenue est par langue (E1)
    k_module(k_aud_sans_bat, attestees_seules, K2),
    assertion(K2:retenu(fr, n, lion)), assertion(\+ K2:retenu(fr, n, bat)),
    assertion(K2:sens(fr, n, chat, c_chat)), assertion(\+ K2:retenu(fr, n, chat)).
% point 10 : un mot retenu garde ses sens attestés et perd ses sens proposés, contestés ; il n a aucun exhaustif (INV-K4)
test(un_mot_retenu_garde_ses_sens_atteste_point_10) :-
    k_module(k_aud_bat_att, attestees_seules, K),
    assertion(K:retenu(fr, n, bat)),
    assertion(K:sens(fr, n, bat, c_chauve_souris)), assertion(\+ K:sens(fr, n, bat, c_batte)),
    assertion(\+ K:exhaustif(sens(fr, n, bat))),
    % en complet : rien n est retenu, les deux sens sont visibles
    k_module(k_aud_bat_att, complet, Kc),
    assertion(\+ Kc:retenu(_, _, _)), assertion(Kc:sens(fr, n, bat, c_chauve_souris)), assertion(Kc:sens(fr, n, bat, c_batte)).
% un mot retenu perd tout exhaustif, même attesté ou postulé pour un mot dont tous les sens sont certains ailleurs
test(un_mot_retenu_perd_tout_exhaustif_point_10) :-
    % k_aud_114 : (en, coin) a un sens attesté, un sens proposé, un exhaustif proposé ; (fr, pain) a tous ses sens certains
    k_module(k_aud_114, attestees_seules, K),
    assertion(K:retenu(en, n, coin)), assertion(K:sens(en, n, coin, c7)), assertion(\+ K:sens(en, n, coin, c1)),
    assertion(\+ K:exhaustif(sens(en, n, coin))),
    assertion(\+ K:retenu(fr, n, pain)), assertion(K:exhaustif(sens(fr, n, pain))),
    % (en, pain) : un sens postulé, un exhaustif postulé, rien d incertain : visible en entier
    assertion(\+ K:retenu(en, n, pain)), assertion(K:exhaustif(sens(en, n, pain))).
% INV-K4 (point 10), sur les K de test eux-mêmes : un mot retenu n a aucun exhaustif ; ses sens visibles sont tous certains
test(inv_k4_sur_les_k_de_test) :-
    nouveaux_k(Ns),
    findall(Nom-Mode-Pb,
            ( member(Nom, Ns), k_module(Nom, attestees_seules, K), Mode = attestees_seules, K:retenu(L, C, W),
              (   K:exhaustif(sens(L, C, W)) -> Pb = exhaustif_d_un_mot_retenu(L, C, W)
              ;   K:sens(L, C, W, N), K:fondement(sens(L, C, W, N), Fo), \+ certain(Fo), Pb = sens_incertain_visible(L, C, W, N) ) ),
            Tous),
    signaler(inv_k4, Tous), Tous == [].
% contre-épreuve : le contrôle INV-K4 de problemes_invariants_k sait échouer (un K fautif forgé)
test(inv_k4_est_detecte_sur_un_k_fautif) :-
    M = k04_forge_inv_k4,
    t_harnais:reconstruire_k(M, forge, attestees_seules, [att(sens(en, n, w, c1)), att(exhaustif(sens(en, n, w)))]),
    assertz(M:retenu(en, n, w)),
    problemes_invariants_k(M, Pbs), assertion(memberchk(inv_k4(_), Pbs)).
% un mot dont tous les sens sont certains n'est jamais retenu
test(un_mot_certain_n_est_pas_retenu) :-
    k_module(k1, attestees_seules, K),
    assertion(\+ K:retenu(en, n, lion)), assertion(K:retenu(fr, n, lion)), assertion(K:retenu(fr, n, dragon)),
    assertion(\+ K:retenu(en, n, chair)).

:- end_tests(noyau_04_audit_k).

% =================================================================================================================
% Le modèle (t_modele.pl), sans moteur : § 3.3 et INC-4 (point 7) sur les cas de l'audit
% =================================================================================================================

classe(KNom, Mode, Ass, LA, T, LT, WN, C) :-
    k_module(KNom, Mode, K), classer_negation(K, Ass, type(LA, T), LT, WN, C).

:- begin_tests(noyau_04_audit_modele).

% § 3.3 : certaine / possible par lecture / possible par connaissance seulement
test(classes_des_negations_des_cas_a1_a2_a3) :-
    classe(k_aud_a1, complet, [], en, lioness, en, beast, connaissance([sens(en, n, beast, c_lionne)])),    % a1
    classe(k_aud_a2, complet, [], en, lioness, en, beast, connaissance([sens(en, n, beast, c_felin)])),     % a2
    classe(k_aud_a3, complet, [], en, lioness, en, beast, certaine).                                        % a3
% correction 7 : la classe recalculée sous les faits de connaissance de la preuve
test(a7_la_connaissance_rend_la_negation_possible_par_lecture) :-
    classe(k_aud_a7, complet, [], en, w, en, v, connaissance([sens(en, n, w, c1)])),
    classe(k_aud_a7, complet, [sens(en, n, w, c1)], en, w, en, v, lecture).
test(a8_la_connaissance_rend_la_negation_certaine) :-
    classe(k_aud_a8, complet, [], en, w, en, v, connaissance([sens(en, n, w, c1)])),
    classe(k_aud_a8, complet, [sens(en, n, w, c1), exhaustif(sens(en, n, w))], en, w, en, v, certaine),
    % contre-épreuve : le sens seul ne suffit pas, l'exhaustivité de w reste proposée
    classe(k_aud_a8, complet, [sens(en, n, w, c1)], en, w, en, v, lecture).
test(a9_un_pas_conteste_tenu_pour_certain) :-
    classe(k_aud_a9, complet, [], en, puppy, en, dog, connaissance([inclus(c_chiot, c_chien)])),
    classe(k_aud_a9, complet, [inclus(c_chiot, c_chien)], en, puppy, en, dog, certaine).
test(a7c_toute_certaine) :-
    classe(k_aud_a7c, complet, [], en, w, en, v, certaine).
% correction 8 : la négation de b est possible par lecture ; certaine sous exhaustif(w)
test(b_la_negation_devient_certaine_sous_l_exhaustivite_proposee) :-
    classe(k_aud_b, complet, [], en, w, en, v, lecture),
    classe(k_aud_b, complet, [exhaustif(sens(en, n, w))], en, w, en, v, certaine).
% correction 9 : un mot retenu n'est pas un repli exhaustif
test(bat_retenu_la_negation_n_est_que_possible_par_lecture) :-
    classe(k_aud_bat, attestees_seules, [], fr, bat, fr, bat, lecture).
% point 10 : un mot retenu qui garde un sens attesté : la négation n est pas certaine non plus (aucun exhaustif)
test(bat_retenu_avec_sens_atteste_la_negation_n_est_que_possible_par_lecture) :-
    classe(k_aud_bat_att, attestees_seules, [], fr, bat, fr, bat, lecture),
    % le sens du mot nié (c_chauve_souris) est plus étroit que le type c_mammifere : la négation de bat ne touche pas mammifere
    % (n doit atteindre s, comme c_lionne atteint c_felin au cas a2)
    classe(k_aud_bat_att, attestees_seules, [], fr, mammifere, fr, bat, aucune).
% cas 114 : coin retenu garde c7, partagé avec chair : possible par lecture ; cas 119 : b1 n a plus aucun sens, la négation ne
% touche rien en attestees_seules (aucune), et seulement possible par connaissance en complet
test(cas_114_et_119_du_point_10) :-
    classe(k_aud_114, attestees_seules, [], en, chair, en, coin, lecture),
    classe(k_aud_119, attestees_seules, [], fr, chair, fr, b1, aucune),
    classe(k_aud_119, complet, [], fr, chair, fr, b1, connaissance([sens(fr, n, b1, c6)])).
% point 13 : un mot sans sens/4 sous lexique_partiel(L) n'est pas un repli exhaustif (le modèle du banc, sans moteur) ;
% sans lexique_partiel, ou pour une autre langue, ou pour un mot qui a des sens/4 et un exhaustif certain : D20 et § 3.3 inchangés
test(point_13_lexique_partiel_la_negation_n_est_que_possible_par_lecture) :-
    classe(k_lp_en, complet, [], en, lion, en, lion, lecture),
    classe(k_lp_en, attestees_seules, [], en, lion, en, lion, lecture),
    classe(k_lp_fr, complet, [], fr, lion, fr, lion, lecture).
test(point_13_sans_lexique_partiel_ou_autre_langue_la_negation_est_certaine) :-
    classe(k_lp, complet, [], en, lion, en, lion, certaine),
    classe(k_lp_fr, complet, [], en, lion, en, lion, certaine),
    classe(k_lp_en, complet, [], fr, lion, fr, lion, certaine).
test(point_13_un_mot_a_sens_n_est_pas_touche_par_lexique_partiel) :-
    classe(k_lp_en, complet, [], en, lioness, en, lioness, certaine),          % exhaustif certain
    classe(k_lp, complet, [], en, lioness, en, lioness, certaine),
    classe(k_lp_en, complet, [], en, tigress, en, feline, lecture),            % l'atome tigress : sens sans exhaustif, c_tigresse atteint c_felin
    classe(k_lp, complet, [], en, tigress, en, feline, lecture).
test(bat_absent_de_toute_ressource_d20_inchange) :-
    classe(k_aud_sans_bat, attestees_seules, [], fr, bat, fr, bat, certaine).

% INC-4 (point 7), sur les preuves forgées de cas_0_4.pl : incompatibles pour le modèle, par la négation non établie
preuve_forgee(Mut, Cas, K, G, LT, LQ, P) :-
    t_harnais:mutation04(Mut, Cas, Alt, _), t_harnais:preparer(Cas, K, G, Q, LT, LQ, _),
    appliquer_mutation(Alt, Cas-K-G-Q-(LT-LQ), aucune, _, P, _).
test(inc4_sur_les_preuves_forgees_a7_a8_a9) :-
    forall(member(Mut-Cas, [m24-aud7_a7_negation_devient_lecture, m25-aud7_a8_negation_devient_certaine,
                            m26-aud7_a9_negation_certaine_par_pas_conteste]),
           ( preuve_forgee(Mut, Cas, K, G, LT, LQ, P),
             incompatibilites(K, G, LT, LQ, P, Vs),
             assertion(( member(inc4(non_etablie(_, _), _), Vs) )) )).
% les preuves correctes de a1 et a2 (écrites à la main, t_harnais:preuve_manuelle) ne réunissent aucune incompatibilité
test(inc4_ne_joue_pas_sans_hypothese_de_connaissance_a1_a2) :-
    forall(member(Cas, [aud7_a1_negation_sens_propose, aud7_a2_negation_sens_conteste]),
           ( t_harnais:preuve_manuelle(Cas, P), t_harnais:preparer(Cas, K, G, _, LT, LQ, _),
             incompatibilites(K, G, LT, LQ, P, Vs), assertion(Vs == []) )).
% les preuves correctes des cas du mot retenu non plus (INC-2 : le sens S0 = mot(fr, bat) n'est pas nié de façon certaine)
test(inc2_le_repli_retenu_n_est_pas_nie_de_facon_certaine) :-
    forall(member(Cas, [aud9_bat_seul_retenu, aud9_un_bat_pas_de_bat_retenu]),
           ( t_harnais:preuve_manuelle(Cas, P), t_harnais:preparer(Cas, K, G, _, LT, LQ, _),
             incompatibilites(K, G, LT, LQ, P, Vs), assertion(Vs == []) )).
% contre-épreuve : le même cas sans retenu (D20) : la preuve de « un bat » rendrait INC-2 (négation certaine du sens S0)
test(inc2_le_repli_d20_est_nie_de_facon_certaine) :-
    t_harnais:preuve_manuelle(aud9_un_bat_pas_de_bat_retenu, P),
    t_harnais:preparer(aud9_un_bat_pas_de_bat_sans_retenu, K, G, _, LT, LQ, _),
    incompatibilites(K, G, LT, LQ, P, Vs), assertion(memberchk(inc2(e1, mot(fr, bat), e2), Vs)).

:- end_tests(noyau_04_audit_modele).

% =================================================================================================================
% G5 de l'audit : le vérificateur ne dépend pas de l'ordre de chargement (verificateur:instancie/3)
%   Le défaut : `maplist([A,B]>>instancie(A,S,B), ...)` avec S globale non déclarée ; si library(yall) est chargée AVANT le
%   vérificateur (codage.pl charge satisfaction, donc yall, avant lui), le lambda est développé à la compilation avec
%   copie, S devient fraîche, et le vérificateur rejette des preuves valides (422 cas sur 2 000 au banc de l'audit).
%   Chaque test lance un processus fils où le vérificateur est chargé dans l'ordre voulu (donnees_noyau04/t_ordre_chargement.pl).
% =================================================================================================================

% les preuves valides : celles écrites à la main d'après le contrat (indépendantes des moteurs) pour les cas AVANT l'audit,
% et celles du moteur de référence pour les mêmes cas (statut etablie ou etablie_sous_hypotheses)
preuves_valides(Ps) :-
    findall(Id-P, ( t_harnais:preuve_manuelle(Id, P), \+ sub_atom(Id, 0, _, _, aud) ), Manuelles),
    findall(Id-P, ( t_harnais:cas_tranche_1(Id), \+ sub_atom(Id, 0, _, _, aud),
                    t_harnais:cas_donnees(Id, c(_, _, _, _, _, _, _, attendu(St, _))), memberchk(St, [etablie, etablie_sous_hypotheses]),
                    t_harnais:preparer(Id, K, G, Q, _, LQ, _),
                    satisfaction_reference:preuves_reference(K, G, Q, [langue_requete(LQ)], Pr), member(P, Pr) ), DuMoteur),
    append(Manuelles, DuMoteur, Ps).

lancer_fils(Ordre, Sortie, Statut, N) :-
    racine_audit(D), atomic_list_concat([D, '/donnees_noyau04/t_ordre_chargement.pl'], Script),
    preuves_valides(Ps),
    tmp_file(preuves_audit, Fichier),
    setup_call_cleanup(open(Fichier, write, Out, [encoding(utf8)]),
                       forall(member(Id-P, Ps), ( write_term(Out, p(Id, P), [quoted(true), ignore_ops(true)]), write(Out, '.\n') )),
                       close(Out)),
    current_prolog_flag(executable, Swipl),
    process_create(Swipl, [Script, Ordre, Fichier], [stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, S1), read_string(E, _, S2), close(O), close(E),
    process_wait(Pid, exit(Statut)),
    delete_file(Fichier),
    string_concat(S1, S2, Sortie),
    length(Ps, N).

fils_accepte_tout(Ordre) :-
    lancer_fils(Ordre, Sortie, Statut, N),
    assertion(N >= 20),                                              % le banc n'est pas vide
    (   Statut == 0, sub_string(Sortie, _, _, _, "ACCEPTEES") -> true
    ;   format(user_error, "ordre ~w : statut ~w~n~s~n", [Ordre, Statut, Sortie]), fail ),
    format(atom(Att), "TOTAL ~d ACCEPTEES ~d", [N, N]),
    assertion(sub_string(Sortie, _, _, _, Att)).

:- begin_tests(noyau_04_audit_ordre_de_chargement).

% satisfaction (donc library(yall)) avant verificateur : l'ordre de codage.pl en production
test(satisfaction_avant_verificateur_des_preuves_valides_sont_acceptees) :-
    fils_accepte_tout(satisfaction_puis_verificateur).
% le vérificateur seul
test(verificateur_seul_des_preuves_valides_sont_acceptees) :-
    fils_accepte_tout(verificateur_seul).
% les cas qui portent une hypothèse de négation sont dans le lot (c'est eux que le défaut faisait rejeter)
test(le_lot_contient_des_preuves_a_hypotheses_de_negation) :-
    preuves_valides(Ps),
    findall(Id, ( member(Id-preuve(_, _, _, _, _, Hs), Ps),
                  member(hyp(_, C), Hs), functor(C, F, _), memberchk(F, [negation_autre_sens, negation_non_etablie]) ), Ids0),
    sort(Ids0, Ids),
    assertion(memberchk(c17_agneau_negation_incertaine, Ids)),
    assertion(memberchk(c23_negation_incertaine_touche_positif, Ids)).

:- end_tests(noyau_04_audit_ordre_de_chargement).

% =================================================================================================================
% La garantie du mode conservateur (§ 1.4, P8, point 9)
% =================================================================================================================

% donnees(+Decalage, -Ds) : N cas tirés avec la graine déclarée + un décalage propre à la propriété (comme les propriétés
% de test_noyau_04_proprietes.pl)
donnees(Decalage, Ds) :-
    graine(S0), S is S0 + Decalage, set_random(seed(S)), nombre_cas(N),
    findall(D, ( between(1, N, _), donnee(D) ), Ds).
donnee(d(Faits, LT, LQ, Fs, Q)) :-
    k_faits_aleatoires(Faits), langues_aleatoires(LT, LQ), texte_aleatoire(LT, Fs, Es),
    requete_aleatoire(LQ, LT, Faits, Es, Q).

monter(Tag, I, d(Faits, LT, _, Fs, _), Mode, K, G) :-
    atomic_list_concat([k04audit, Tag, I, Mode], '_', K), atomic_list_concat([gen, Tag, I], '_', Nom),
    reconstruire_k(K, Nom, Mode, Faits), graphe_de(LT, Fs, G).

% le résultat d'un moteur : statut et preuves (le moteur optimisé, ou le moteur de référence)
resultat_moteur(optimise, K, G, Q, LQ, Statut, Complet, Ps) :-
    appeler_optimise(K, G, Q, LQ, resultat(Statut, Els, Complet)), preuves_de(Els, Ps).
resultat_moteur(reference, K, G, Q, LQ, Statut, complet, Ps) :-
    statut_de_reference(K, G, Q, LQ, Statut),
    satisfaction_reference:preuves_reference(K, G, Q, [langue_requete(LQ)], Ps).

% L'ORDRE DES STATUTS (pour (b2)). Le contrat (§ 3.4 ; tableau du § 4.4 de NOYAU.md) donne le tableau des statuts, pas un
% ordre total. On lit « plus fort » comme « plus certain », en trois niveaux :
%   3  une conclusion sans aucune hypothèse : etablie ; contradictoire et ecartee (qui ne reposent que sur des négations
%      certaines : c'est le défaut de l'audit, « un bat … pas de bat » rendait contradictoire en mode conservateur) ;
%   2  une conclusion vraie mais non inconditionnelle : etablie_sous_hypotheses, et non_certifiee (substitution vraie non
%      certifiable) ; le contrat ne les ordonne pas entre eux, et la connaissance supplémentaire de complet peut créer des
%      incompatibilités (INC-1 à INC-4) que le mode conservateur, sans hypothèse de connaissance, ne voit pas : un ordre
%      plus strict signalerait des écarts légitimes ;
%   0  aucune conclusion : inconnue.
% incomplet (budget) n'est comparable à rien. C'est une lecture de l'ingénieur de tests, à confirmer : voir SYNTHESE.md.
force_du_statut(etablie, 3).
force_du_statut(contradictoire, 3).
force_du_statut(ecartee, 3).
force_du_statut(etablie_sous_hypotheses, 2).
force_du_statut(non_certifiee, 2).
force_du_statut(inconnue, 0).

mauvaise_nature(N, _) :- memberchk(N, [connaissance_non_attestee, connaissance_contestee]).
mauvaise_nature(_, C) :- functor(C, F, _), memberchk(F, [connaissance, negation_non_etablie]).

% (a) en attestees_seules, aucune preuve ne porte d'hypothèse de connaissance (et K ne rend jamais hypothese/3)
pb_aucune_connaissance(Moteur, I, D, Pbs) :-
    D = d(_, _, LQ, _, Q),
    monter(a, I, D, attestees_seules, K, G),
    findall(P, ( K:fondement(F, hypothese(N, _, _)), P = fondement_hypothese_dans_k(F, N) ), P0),
    resultat_moteur(Moteur, K, G, Q, LQ, _, _, Ps),
    findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs), member(hyp(N, C), Hs), mauvaise_nature(N, C),
                 P = hypothese_de_connaissance(N, C) ), P1),
    append(P0, P1, Pbs).

% Domaine de (b2) (Q-A2 (a), 19/12 ; docs/NOYAU_0_4.md, point 10) : un texte sans négation ET un K sans alias non certain visible en `complet`.
% Les K de cette propriété sont tirés par t_gen.pl : des sens, des inclusions et des exhaustivités de mots, jamais un `alias` ni un `designe`
% (aucun individu) : le domaine est donc respecté par construction, et aucune garde n'est nécessaire. Le contre-modèle hors domaine (un alias
% proposé : INC-6 le lit en `complet`) est le cas cf3_03 de donnees_campagne_a/ksa_cas.pl. Aucun attendu ne change.
% (b2) sur un texte SANS négation, le statut en attestees_seules n'est jamais plus fort que celui en complet (point 10). Hors du
% champ : un texte avec une négation (cas 114 et 119 : légitimement plus fort, ou différent, voir cas_0_4.pl) ; un calcul incomplet.
pb_pas_plus_fort(Moteur, I, D, Pbs) :-
    D = d(_, _, LQ, Fs, Q),
    (   member(neg(_), Fs) -> Pbs = []
    ;   monter(b2, I, D, attestees_seules, Ka, G), monter(b2, I, D, complet, Kc, _),
        resultat_moteur(Moteur, Ka, G, Q, LQ, Sa, Ca, _),
        resultat_moteur(Moteur, Kc, G, Q, LQ, Sc, Cc, _),
        (   ( Ca \== complet ; Cc \== complet ; Sa == incomplet ; Sc == incomplet ) -> Pbs = []
        ;   force_du_statut(Sa, Fa), force_du_statut(Sc, Fc),
            (   Fa =< Fc -> Pbs = [] ; Pbs = [attestees_seules_plus_fort(Sa, complet(Sc))] )
        )
    ).

% (b1, première moitié) en attestees_seules, aucune négation n'est certaine à travers un mot retenu W (§ 3.3, point 10).
% Une négation certaine est un appui négatif : contradiction (contradictoire) ou réfutation (ecartee). Deux observations :
%   - des SONDES : pour chaque mot retenu W de la langue du texte et chaque mot V de cette langue, le texte « un V, pas de W »
%     avec la requête type(z, V) ne rend ni contradictoire ni ecartee (la négation de W ne touche e1 qu en possible) ;
%   - le texte tiré, dont les négations sont restreintes à celles dont le mot est retenu (les autres sont ôtées), ne rend ni
%     contradictoire ni ecartee.
statut_d_appui_negatif(S) :- memberchk(S, [contradictoire, ecartee]).

pb_negation_a_travers_retenu(Moteur, I, D, Pbs) :-
    D = d(_, LT, LQ, Fs, Q),
    monter(b1n, I, D, attestees_seules, K, _),
    findall(W, ( K:retenu(LT, n, W) ), Ws),
    (   Ws == [] -> Pbs = []
    ;   mots_de(LT, Mots),
        findall(sonde(W, V, S),
                ( member(W, Ws), member(V, Mots), sonde(Moteur, K, LT, V, W, S), statut_d_appui_negatif(S) ), P1),
        % le texte tiré, négations restreintes aux mots retenus
        findall(entite(E, Wo, _), ( member(entite(E, Wo, _), Fs), memberchk(neg(E), Fs), K:retenu(LT, n, Wo) ), Niees),
        (   Niees == [] -> P2 = []
        ;   exclude(neg_hors_retenu(K, LT, Fs), Fs, Fs2), graphe_de(LT, Fs2, G),
            resultat_moteur(Moteur, K, G, Q, LQ, S2, _, _),
            (   statut_d_appui_negatif(S2) -> P2 = [texte_tire(S2, niees(Niees))] ; P2 = [] )
        ),
        append(P1, P2, Pbs)
    ).
neg_hors_retenu(K, LT, Fs, neg(E)) :- member(entite(E, W, _), Fs), \+ K:retenu(LT, n, W).

sonde(Moteur, K, L, V, W, S) :-
    graphe_de(L, [entite(e1, V, p_1), entite(e2, W, p_2), neg(e2)], G),
    resultat_moteur(Moteur, K, G, requete(q, type(v(z), V)), L, S, _, _).

% (b1, seconde moitié) toute preuve qui emploie un mot retenu en appui positif porte sens_inventorie (§ 3.2, R1 : un retenu n a
% aucun exhaustif certain). Une preuve par lecture supposée (R2, chemin(W, ...)) porte, par la règle du § 3.2, sens_suppose(O, W, T).
pb_sens_inventorie_preuve(K, LT, Pr, Pbs) :-
    Pr = preuve(_, _, _, _, Js, Hs),
    findall(P, ( sub_term(appui(O, _, _, Lien), Js), Lien = couverture(W, _, _), K:retenu(LT, n, W),
                 \+ memberchk(hyp(inventaire_non_exhaustif, sens_inventorie(O, W)), Hs),
                 P = sans_sens_inventorie(O, W, Hs) ), P1),
    findall(P, ( sub_term(appui(O, _, _, Lien), Js), Lien = chemin(W, _), K:retenu(LT, n, W),
                 \+ ( member(hyp(lecture_sens, sens_suppose(O, W, _)), Hs) ),
                 P = sans_sens_suppose(O, W, Hs) ), P2),
    append(P1, P2, Pbs).

pb_appui_retenu(Moteur, I, D, Pbs) :-
    D = d(_, LT, LQ, _, Q),
    monter(b1p, I, D, attestees_seules, K, G),
    resultat_moteur(Moteur, K, G, Q, LQ, _, _, Ps),
    findall(P, ( member(Pr, Ps), pb_sens_inventorie_preuve(K, LT, Pr, Pbs0), member(P, Pbs0) ), Pbs).

% un cas est « couvert » quand le texte emploie un mot retenu de la langue du texte
cas_couvert(I, D) :-
    D = d(_, LT, _, Fs, _),
    monter(couv, I, D, attestees_seules, K, _),
    member(entite(_, W, _), Fs), K:retenu(LT, n, W), !.

sur_les_donnees(Nom, Decalage, Moteur, Pred) :-
    graine(S), format(user_error, "~w (~w) : graine ~w (OEDIPAMAAS_GRAINE_NOYAU04), décalage ~w~n", [Nom, Moteur, S, Decalage]),
    donnees(Decalage, Ds),
    findall(I-Pb, ( nth1(I, Ds, D), avec_exceptions(call(Pred, Moteur, I, D, Pbs), Pbs), member(Pb, Pbs) ), Tous),
    signaler(Nom, Tous),
    Tous == [].

:- begin_tests(noyau_04_audit_garantie_conservatrice).

test(a_attestees_seules_aucune_hypothese_de_connaissance_moteur_optimise) :-
    sur_les_donnees(aucune_connaissance, 101, optimise, pb_aucune_connaissance).
test(a_attestees_seules_aucune_hypothese_de_connaissance_moteur_de_reference) :-
    sur_les_donnees(aucune_connaissance, 101, reference, pb_aucune_connaissance).
test(b1_aucune_negation_certaine_a_travers_un_mot_retenu_moteur_optimise) :-
    sur_les_donnees(negation_a_travers_retenu, 202, optimise, pb_negation_a_travers_retenu).
test(b1_aucune_negation_certaine_a_travers_un_mot_retenu_moteur_de_reference) :-
    sur_les_donnees(negation_a_travers_retenu, 202, reference, pb_negation_a_travers_retenu).
test(b1_une_preuve_qui_emploie_un_mot_retenu_porte_sens_inventorie_moteur_optimise) :-
    sur_les_donnees(appui_retenu, 202, optimise, pb_appui_retenu).
test(b1_une_preuve_qui_emploie_un_mot_retenu_porte_sens_inventorie_moteur_de_reference) :-
    sur_les_donnees(appui_retenu, 202, reference, pb_appui_retenu).
test(b2_texte_sans_negation_attestees_seules_jamais_plus_fort_que_complet_moteur_optimise) :-
    sur_les_donnees(pas_plus_fort_sans_negation, 202, optimise, pb_pas_plus_fort).
test(b2_texte_sans_negation_attestees_seules_jamais_plus_fort_que_complet_moteur_de_reference) :-
    sur_les_donnees(pas_plus_fort_sans_negation, 202, reference, pb_pas_plus_fort).

% les générateurs couvrent les propriétés : des K avec un mot retenu employé par le texte, des négations à travers un mot
% retenu, des preuves qui emploient un mot retenu en appui, des textes sans négation
test(couverture_des_donnees_des_proprietes_b1_b2) :-
    donnees(202, Ds),
    findall(I, ( nth1(I, Ds, D), monter(couv0, I, D, attestees_seules, K, _), once(K:retenu(_, _, _)) ), AvecRetenu),
    findall(I, ( nth1(I, Ds, D), cas_couvert(I, D) ), Couverts),
    findall(I, ( nth1(I, Ds, d(_, _, _, Fs, _)), member(neg(_), Fs) ), AvecNegation),
    findall(I, ( nth1(I, Ds, d(_, _, _, Fs, _)), \+ member(neg(_), Fs) ), SansNegation),
    findall(I, ( nth1(I, Ds, D1), D1 = d(_, LT, _, Fs, _), monter(couv1, I, D1, attestees_seules, K, _),
                 member(entite(E, W, _), Fs), memberchk(neg(E), Fs), K:retenu(LT, n, W) ), NegRetenu0),
    sort(NegRetenu0, NegRetenu),
    length(Ds, N), length(AvecRetenu, A), length(Couverts, C), length(AvecNegation, Ng), length(SansNegation, Sn),
    length(NegRetenu, NR),
    format(user_error, "couverture : ~d cas, ~d avec un mot retenu, ~d employant un mot retenu, ~d avec négation, ~d sans négation, ~d avec une négation sur un mot retenu~n", [N, A, C, Ng, Sn, NR]),
    assertion(A >= N // 4), assertion(C >= N // 10), assertion(Ng >= N // 10), assertion(Sn >= N // 4),
    assertion(NR >= N // 30).
% les preuves rendues (par le moteur de référence : le moteur optimisé de la branche est encore celui de 0.3) emploient
% effectivement des mots retenus en appui (sinon (b1) serait vide)
test(couverture_des_preuves_qui_emploient_un_mot_retenu) :-
    donnees(202, Ds),
    findall(I, ( nth1(I, Ds, D), D = d(_, LT, LQ, _, Q), monter(couv2, I, D, attestees_seules, K, G),
                 resultat_moteur(reference, K, G, Q, LQ, _, _, Ps),
                 member(preuve(_, _, _, _, Js, _), Ps),
                 sub_term(appui(_, _, _, Lien), Js), ( Lien = couverture(W, _, _) ; Lien = chemin(W, _) ),
                 K:retenu(LT, n, W) ), Is0),
    sort(Is0, Is), length(Is, M), length(Ds, N),
    format(user_error, "couverture : ~d cas dont une preuve emploie un mot retenu en appui (sur ~d)~n", [M, N]),
    assertion(M >= 3).

% contre-épreuves : chaque détecteur sait échouer.
% (i) les sondes de (b1) : sans la retenue (D20 : le repli de bat est exhaustif), « un bat, pas de bat » rend contradictoire ;
%     le détecteur le voit (ici bat est traité comme un mot retenu pour la sonde, sur un K où il ne l est pas)
test(b1_la_sonde_voit_une_negation_certaine_optimise) :- sonde_voit_negation_certaine(optimise).
test(b1_la_sonde_voit_une_negation_certaine_reference) :- sonde_voit_negation_certaine(reference).
sonde_voit_negation_certaine(Moteur) :-
    k_module(k_aud_sans_bat, attestees_seules, K), sonde(Moteur, K, fr, bat, bat, S), assertion(statut_d_appui_negatif(S)).
% (ii) la même sonde sur un vrai mot retenu : pas d appui négatif (le cas aud9, aussi avec un sens attesté)
test(b1_la_sonde_ne_voit_rien_sur_un_mot_retenu_optimise) :- sonde_ne_voit_rien(optimise).
test(b1_la_sonde_ne_voit_rien_sur_un_mot_retenu_reference) :- sonde_ne_voit_rien(reference).
sonde_ne_voit_rien(Moteur) :-
    forall(member(Nom, [k_aud_bat, k_aud_bat_att]),
           ( k_module(Nom, attestees_seules, K), sonde(Moteur, K, fr, bat, bat, S), \+ statut_d_appui_negatif(S) )).
% (iii) le détecteur de sens_inventorie accepte les preuves écrites à la main pour les mots retenus, et rejette la même preuve
%       sans l hypothèse sens_inventorie, et sans sens_suppose pour un chemin
test(b1_le_detecteur_de_sens_inventorie_accepte_les_preuves_correctes) :-
    forall(member(Cas, [aud9_bat_seul_retenu, aud9_un_bat_pas_de_bat_retenu, aud10_bat_sens_atteste_appui,
                        aud10_bat_sens_atteste_meme_noeud, aud10_un_bat_pas_de_bat_sens_atteste]),
           ( t_harnais:preuve_manuelle(Cas, P), cas_donnees(Cas, c(_, KNom, Mode, LT, _, _, _, _)),
             k_module(KNom, Mode, K), pb_sens_inventorie_preuve(K, LT, P, Pbs), assertion(Pbs == []) )).
test(b1_le_detecteur_de_sens_inventorie_rejette_une_preuve_sans_l_hypothese) :-
    t_harnais:preuve_manuelle(aud10_bat_sens_atteste_appui, preuve(A, B, C, D, Js, _)),
    k_module(k_aud_bat_att, attestees_seules, K),
    pb_sens_inventorie_preuve(K, fr, preuve(A, B, C, D, Js, []), Pbs),
    assertion(Pbs = [sans_sens_inventorie(e1, bat, [])]).
test(b1_le_detecteur_ne_demande_rien_pour_un_mot_non_retenu) :-
    % D20 : bat absent de toute ressource, non retenu : couverture sans sens_inventorie, c est correct
    t_harnais:preuve_manuelle(aud9_bat_seul_sans_retenu, P),
    k_module(k_aud_sans_bat, attestees_seules, K), pb_sens_inventorie_preuve(K, fr, P, Pbs), assertion(Pbs == []).
test(b1_le_detecteur_voit_un_chemin_sans_sens_suppose) :-
    k_module(k_aud_bat_att, attestees_seules, K),
    P = preuve(q, [], figuration, [v(x)-e1], [j([], type(v(x), mammifere), appui(e1, e1, p_1, chemin(bat, [c_chauve_souris, c_mammifere])))], []),
    pb_sens_inventorie_preuve(K, fr, P, Pbs), assertion(Pbs = [sans_sens_suppose(e1, bat, [])]).
% (iv) (b2) : un texte sans négation, sur le cas 119 sans sa négation : attestees_seules et complet (comparables)
test(b2_cas_119_sans_la_negation_les_deux_modes_se_comparent_optimise) :- cas_119_sans_negation(optimise).
test(b2_cas_119_sans_la_negation_les_deux_modes_se_comparent_reference) :- cas_119_sans_negation(reference).
cas_119_sans_negation(Moteur) :-
    Fs = [entite(e1,b1,p_1), entite(e2,chair,p_2), entite(e3,b3,p_3), entite(e4,b1,p_4)],
    graphe_de(fr, Fs, G), Q = requete(q, type(v(z), chair)),
    k_module(k_aud_119, attestees_seules, Ka), k_module(k_aud_119, complet, Kc),
    resultat_moteur(Moteur, Ka, G, Q, fr, Sa, _, _), resultat_moteur(Moteur, Kc, G, Q, fr, Sc, _, _),
    force_du_statut(Sa, Fa), force_du_statut(Sc, Fc), assertion(Fa =< Fc).
% (v) le cas 119 AVEC sa négation est justement hors du champ de (b2) : attestees_seules y est plus fort que complet
test(b2_cas_119_avec_la_negation_est_hors_du_champ_optimise) :- cas_119_avec_negation(optimise).
test(b2_cas_119_avec_la_negation_est_hors_du_champ_reference) :- cas_119_avec_negation(reference).
cas_119_avec_negation(Moteur) :-
    Fs = [entite(e1,b1,p_1), entite(e2,chair,p_2), entite(e3,b3,p_3), entite(e4,b1,p_4), neg(e4)],
    graphe_de(fr, Fs, G), Q = requete(q, type(v(z), chair)),
    k_module(k_aud_119, attestees_seules, Ka), k_module(k_aud_119, complet, Kc),
    resultat_moteur(Moteur, Ka, G, Q, fr, Sa, _, _), resultat_moteur(Moteur, Kc, G, Q, fr, Sc, _, _),
    force_du_statut(Sa, Fa), force_du_statut(Sc, Fc), assertion(Fa > Fc).

% le comparateur (force_du_statut) reconnaît le défaut de l'audit : « un bat … pas de bat » rendait contradictoire en mode
% conservateur et etablie_sous_hypotheses en complet ; « bat » seul rendait etablie
test(comparateur_reconnait_le_defaut_de_l_audit) :-
    force_du_statut(contradictoire, A), force_du_statut(etablie_sous_hypotheses, B), A > B,
    force_du_statut(etablie, C), C > B,
    force_du_statut(inconnue, Z), Z < B,
    force_du_statut(non_certifiee, NC), NC =:= B.

:- end_tests(noyau_04_audit_garantie_conservatrice).
