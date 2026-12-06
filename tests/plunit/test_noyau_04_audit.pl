:- encoding(utf8).
/*  Les tests de NOYAU 0.4 issus de l'audit de sûreté, écrits d'après docs/NOYAU_0_4.md (section « Corrections de
    l'orchestrateur après l'audit de sûreté », points 7, 8 et 9, avec § 1.4 et § 2 à 3.3) et non d'après l'implémentation.

    Les cas d'acceptation (aud7_*, aud8_*, aud9_*) et leurs mutations (m21 à m32) sont dans
    donnees_noyau04/cas_0_4.pl ; ils sont exécutés par test_noyau_04.pl (les deux moteurs, le vérificateur, les mutations)
    et par test_verificateur_04.pl (les mutations contre le vérificateur). Ce fichier ajoute :
      - noyau_04_audit_k            les K de test des nouveaux cas respectent les invariants, et exportent K:retenu/3 ;
      - noyau_04_audit_modele       sans aucun moteur : la classe des négations (§ 3.3) et INC-4 (point 7) du modèle de test ;
      - noyau_04_audit_ordre_de_chargement   G5 de l'audit (verificateur:instancie/3) : le vérificateur accepte des preuves
                                    valides, quel que soit l'ordre de chargement (deux processus fils) ;
      - noyau_04_audit_garantie_conservatrice   (a) en attestees_seules aucune preuve ne porte d'hypothèse de connaissance ;
                                    (b) sur un K où un mot est retenu, le statut en attestees_seules n'est jamais plus fort
                                    que celui en complet (ordre des statuts : force_du_statut/2 ci-dessous). Propriétés
                                    générées (chacune avec le moteur optimisé et le moteur de référence) :
        OEDIPAMAAS_GRAINE_NOYAU04   la graine (entier ; défaut 20261206), affichée ;
        OEDIPAMAAS_CAS_NOYAU04      le nombre de cas par propriété (défaut 120).
    Les interfaces supposées sont listées en tête de donnees_noyau04/t_harnais.pl.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module(donnees_noyau04/t_modele).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).

:- prolog_load_context(directory, D), asserta(racine_audit(D)).

nouveaux_k([k_aud_a1, k_aud_a2, k_aud_a3, k_aud_a7, k_aud_a7c, k_aud_a8, k_aud_a9, k_aud_b, k_aud_bat, k_aud_sans_bat]).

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
    k_module(k_aud_bat, attestees_seules, K),
    assertion(K:retenu(fr, n, bat)), assertion(\+ K:sens(fr, n, bat, _)),
    assertion(\+ K:retenu(en, n, bat)),                                   % la retenue est par langue (E1)
    k_module(k_aud_sans_bat, attestees_seules, K2),
    assertion(K2:retenu(fr, n, lion)), assertion(\+ K2:retenu(fr, n, bat)),
    assertion(K2:sens(fr, n, chat, c_chat)), assertion(\+ K2:retenu(fr, n, chat)).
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

% L'ORDRE DES STATUTS. Le contrat (§ 3.4 ; tableau du § 4.4 de NOYAU.md) donne le tableau des statuts, pas un ordre
% total. On lit « plus fort » comme « plus certain », en trois niveaux :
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

% (b) sur un K où un mot est retenu, le statut en attestees_seules n'est jamais plus fort que celui en complet
pb_pas_plus_fort(Moteur, I, D, Pbs) :-
    D = d(_, _, LQ, _, Q),
    monter(b, I, D, attestees_seules, Ka, G),
    (   \+ Ka:retenu(_, _, _) -> Pbs = []                      % hors du champ de la propriété : aucun mot retenu
    ;   monter(b, I, D, complet, Kc, _),
        resultat_moteur(Moteur, Ka, G, Q, LQ, Sa, Ca, _),
        resultat_moteur(Moteur, Kc, G, Q, LQ, Sc, Cc, _),
        (   ( Ca \== complet ; Cc \== complet ; Sa == incomplet ; Sc == incomplet ) -> Pbs = []
        ;   force_du_statut(Sa, Fa), force_du_statut(Sc, Fc),
            (   Fa =< Fc -> Pbs = [] ; Pbs = [attestees_seules_plus_fort(Sa, complet(Sc))] )
        )
    ).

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
test(b_attestees_seules_jamais_plus_fort_que_complet_moteur_optimise) :-
    sur_les_donnees(pas_plus_fort, 202, optimise, pb_pas_plus_fort).
test(b_attestees_seules_jamais_plus_fort_que_complet_moteur_de_reference) :-
    sur_les_donnees(pas_plus_fort, 202, reference, pb_pas_plus_fort).

% les générateurs couvrent la propriété : des K avec un mot retenu, employé par le texte, et des négations
test(couverture_des_donnees_de_la_propriete_b) :-
    donnees(202, Ds),
    findall(I, ( nth1(I, Ds, D), monter(couv0, I, D, attestees_seules, K, _), K:retenu(_, _, _) ), AvecRetenu),
    findall(I, ( nth1(I, Ds, D), cas_couvert(I, D) ), Couverts),
    findall(I, ( nth1(I, Ds, d(_, _, _, Fs, _)), member(neg(_), Fs) ), AvecNegation),
    length(Ds, N), length(AvecRetenu, A), length(Couverts, C), length(AvecNegation, Ng),
    format(user_error, "couverture : ~d cas, ~d avec un mot retenu, ~d employant un mot retenu, ~d avec négation~n", [N, A, C, Ng]),
    assertion(A >= N // 4), assertion(C >= N // 10), assertion(Ng >= N // 10).
% le comparateur (force_du_statut) reconnaît le défaut de l'audit : « un bat … pas de bat » rendait contradictoire en mode
% conservateur et etablie_sous_hypotheses en complet ; « bat » seul rendait etablie
test(comparateur_reconnait_le_defaut_de_l_audit) :-
    force_du_statut(contradictoire, A), force_du_statut(etablie_sous_hypotheses, B), A > B,
    force_du_statut(etablie, C), C > B,
    force_du_statut(inconnue, Z), Z < B,
    force_du_statut(non_certifiee, NC), NC =:= B.

:- end_tests(noyau_04_audit_garantie_conservatrice).
