:- encoding(utf8).
/*  Les propriétés générées de NOYAU 0.4, tranche 1 (docs/NOYAU_0_4.md, § 8), écrites d'après le contrat seul, avant
    l'implémentation. Par génération aléatoire à graine fixe et déclarée :
        OEDIPAMAAS_GRAINE_NOYAU04   la graine (entier ; défaut 20261206), affichée au début ;
        OEDIPAMAAS_CAS_NOYAU04      le nombre de cas par propriété (défaut 120).
    Propriétés :
      (i)   K tout certain, exhaustif, une langue : la vue 0.4 égale la vue 0.3 hors INC-3 (contre l'adaptateur historique et
            `convention_d30` ; DÉPEND de oedipamaas/k/adaptateur_historique.pl : voir adapter_historique/2) ;
      (ii)  G1 et G2 : aucune hypothèse de connaissance => seuls des faits certains ; tout fait non certain d'un lien cité
            a son hypothèse, et aucune n'est en trop ; sens_suppose / sens_inventorie exactement quand R2 / R1 sans
            exhaustivité (§ 3.2) ;
      (iii) G3 : toute substitution fausse sous K l'est encore sous K privé de ses faits non certains ;
      (iv)  attestees_seules : aucune hypothèse de connaissance ;
      (v)   les deux moteurs rendent la même vue (et le même statut) ;
      INC   aucune preuve ne réunit des hypothèses incompatibles (INC-1 à INC-4, recalculées par t_modele.pl) ;
      homographes : une homographie interlinguistique ne crée jamais de sens_suppose.
    Le modèle t_modele.pl est lui-même éprouvé sur les cas du contrat, sans moteur (groupe noyau_04_modele).
    Les interfaces supposées sont listées en tête de donnees_noyau04/t_harnais.pl.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module(donnees_noyau04/t_modele).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module('../../oedipamaas/socle/requetes', []).

% =================================================================================================================
% Les données tirées
% =================================================================================================================

% donnees(+Decalage, -Ds) : N cas, tirés avec la graine déclarée + un décalage propre à la propriété
donnees(Decalage, Ds) :-
    graine(S0), S is S0 + Decalage, set_random(seed(S)), nombre_cas(N),
    findall(D, ( between(1, N, _), donnee(D) ), Ds).
donnee(d(Faits, LT, LQ, Fs, Q)) :-
    k_faits_aleatoires(Faits), langues_aleatoires(LT, LQ), texte_aleatoire(LT, Fs, Es),
    requete_aleatoire(LQ, LT, Faits, Es, Q).

% monter(+Tag, +I, +D, +Mode, -K, -G) : le module de K du mode, et le graphe
monter(Tag, I, d(Faits, LT, _, Fs, _), Mode, K, G) :-
    atomic_list_concat([k04g, Tag, I, Mode], '_', K), atomic_list_concat([gen, Tag, I], '_', Nom),
    reconstruire_k(K, Nom, Mode, Faits), graphe_de(LT, Fs, G).

% pour chaque donnée (avec son indice), les problèmes d'un prédicat ; une exception d'appel est un problème nommé
sur_les_donnees(Nom, Decalage, Pred) :-
    graine(S), format(user_error, "~w : graine ~w (OEDIPAMAAS_GRAINE_NOYAU04), décalage ~w~n", [Nom, S, Decalage]),
    donnees(Decalage, Ds),
    findall(I-Pb, ( nth1(I, Ds, D), avec_exceptions(call(Pred, Nom, I, D, Pbs), Pbs), member(Pb, Pbs) ), Tous),
    signaler(Nom, Tous),
    Tous == [].

% =================================================================================================================
% (v) les deux moteurs : même vue, même statut
% =================================================================================================================

pb_vues(Nom, I, D, Pbs) :-
    D = d(_, _, LQ, _, Q),
    findall(P, ( member(Mode, [complet, attestees_seules]), monter(Nom, I, D, Mode, K, G),
                 vue_optimisee(K, G, Q, LQ, V1), vue_de_reference(K, G, Q, LQ, V2),
                 (   V1 == V2 -> fail ; P = vues_differentes(Mode, optimise(V1), reference(V2)) ) ), P1),
    findall(P, ( member(Mode, [complet, attestees_seules]), monter(Nom, I, D, Mode, K, G),
                 appeler_optimise(K, G, Q, LQ, resultat(S1, _, Complet)), Complet == complet,
                 statut_de_reference(K, G, Q, LQ, S2), S1 \== S2, P = statuts_differents(Mode, S1, S2) ), P2),
    append(P1, P2, Pbs).

% =================================================================================================================
% (ii) G1, G2, et les liens (§ 3.2)
% =================================================================================================================

pb_g1_g2(Nom, I, D, Pbs) :-
    D = d(_, LT, LQ, _, Q),
    monter(Nom, I, D, complet, K, G),
    appeler_optimise(K, G, Q, LQ, resultat(S, Els, _)), preuves_de(Els, Ps),
    findall(P, ( member(Pr, Ps), pb_preuve_g(K, G, LT, LQ, Pr, P) ), P1),
    findall(P, pb_statut(S, Ps, P), P2),
    append(P1, P2, Pbs).

% le tableau des statuts (§ 3.4, § 4.4) : etablie = une preuve sans aucune hypothèse ; sous hypothèses = toutes en ont
pb_statut(etablie, Ps, P) :- ( Ps == [] -> P = statut_etablie_sans_preuve ; \+ ( member(Pr, Ps), hyps_de(Pr, []) ), P = etablie_sans_preuve_nue ).
pb_statut(etablie_sous_hypotheses, Ps, P) :-
    ( Ps == [] -> P = statut_sous_hypotheses_sans_preuve ; member(Pr, Ps), hyps_de(Pr, []), P = sous_hypotheses_avec_preuve_nue ).

pb_preuve_g(K, _, LT, LQ, preuve(_, _, _, _, Js, Hs), P) :-
    findall(j(O, W, T, Lien), ( member(j(_, type(_, T), appui(O, _, _, Lien)), Js), lien_lexical(Lien, W) ), Ls),
    (   % G2 : tout fait non certain d'un lien cité a son hypothèse
        member(j(_, _, T, Lien), Ls), faits_non_certains_de_lien(K, LT, LQ, T, Lien, NC),
        hyps_connaissance_pour(K, NC, Need), member(H, Need), \+ memberchk(H, Hs),
        P = g2_hypothese_manquante(H)
    ;   % G2 : aucune hypothèse de connaissance en trop
        member(hyp(N, connaissance(F, Pv, C)), Hs),
        \+ ( member(j(_, _, T, Lien), Ls), faits_de_lien(K, LT, LQ, T, Lien, Fs), memberchk(F, Fs) ),
        P = g2_hypothese_en_trop(hyp(N, connaissance(F, Pv, C)))
    ;   % G1 : sans hypothèse de connaissance, seuls des faits certains
        \+ ( member(hyp(N, _), Hs), memberchk(N, [connaissance_non_attestee, connaissance_contestee]) ),
        member(j(_, _, T, Lien), Ls), faits_de_lien(K, LT, LQ, T, Lien, Fs), member(F, Fs),
        \+ fait_certain(K, [], F), P = g1_fait_non_certain_sans_hypothese(F)
    ;   % R2 <=> sens_suppose ; R1 sans exhaustivité déclarée <=> sens_inventorie
        member(j(O, W, T, Lien), Ls), Lien = chemin(_, _), \+ memberchk(hyp(lecture_sens, sens_suppose(O, W, T)), Hs),
        P = r2_sans_sens_suppose(O, W, T)
    ;   member(hyp(lecture_sens, sens_suppose(O, W, T)), Hs),
        \+ ( member(j(O, W, T, Lien), Ls), Lien = chemin(_, _) ), P = sens_suppose_sans_r2(O, W, T)
    ;   member(j(O, W, _, couverture(_, _, _)), Ls), inventaire_non_clos(K, LT, W),
        \+ memberchk(hyp(inventaire_non_exhaustif, sens_inventorie(O, W)), Hs), P = r1_sans_sens_inventorie(O, W)
    ;   member(hyp(inventaire_non_exhaustif, sens_inventorie(O, W)), Hs),
        \+ ( member(j(O, W, _, couverture(_, _, _)), Ls), inventaire_non_clos(K, LT, W) ),
        P = sens_inventorie_en_trop(O, W)
    ;   % R1 / R2 : couverture si chaque sens a un chemin (recalculé), exactement un chemin par sens, dont un qui part de S0
        member(j(O, W, T, Lien), Ls), pb_lien(K, LT, LQ, W, T, Lien, Pb), P = lien(O, Pb)
    ).

% R1 sans exhaustivité certaine déclarée : un mot qui a des sens sans exhaustif, ou un mot RETENU (§ 1.4, correction 9 :
% son repli mot(L, W) n'est pas exhaustif), ou un mot sans sens/4 sous lexique_partiel(LT) (correction 13)
inventaire_non_clos(K, LT, W) :-
    \+ K:exhaustif(sens(LT, n, W)),
    ( K:sens(LT, n, W, _) ; K:retenu(LT, n, W) ; \+ K:sens(LT, n, W, _), t_modele:lexique_partiel_k(K, LT) ), !.

lien_lexical(couverture(W, _, _), W).
lien_lexical(chemin(W, _), W).

pb_lien(K, LT, LQ, W, T, Lien, Pb) :-
    sens_mot(K, LT, W, Ss), noeuds_type(K, LQ, T, Cibles),
    findall(S, ( member(S, Ss), \+ atteint_sous(K, S, Cibles) ), Sans),
    (   Lien = couverture(_, S0, Chs)
    ->  (   Sans \== [] -> Pb = couverture_alors_que_des_sens_sans_chemin(Sans)
        ;   findall(C, member([C|_], Chs), Debuts0), msort(Debuts0, Debuts), msort(Ss, Ss1), Debuts \== Ss1
        ->  Pb = pas_un_chemin_par_sens(Debuts, Ss1)
        ;   \+ memberchk([S0|_], Chs) -> Pb = aucun_chemin_ne_part_de_s0
        ;   member(Ch, Chs), \+ chemin_valide(K, Cibles, Ch) -> Pb = chemin_invalide(Ch)
        )
    ;   Lien = chemin(_, Ch)
    ->  (   Sans == [] -> Pb = chemin_alors_que_chaque_sens_atteint
        ;   \+ chemin_valide(K, Cibles, Ch), Pb = chemin_invalide(Ch)
        )
    ).
chemin_valide(K, Cibles, Ch) :-
    Ch = [_|_], last(Ch, Sn), memberchk(Sn, Cibles), is_set(Ch),
    forall(append(_, [A, B|_], Ch), K:sous(A, B)).

% =================================================================================================================
% (iii) G3 : une substitution fausse sous K l'est encore sous K privé de ses faits non certains
% =================================================================================================================

pb_g3(Nom, I, D, Pbs) :-
    D = d(Faits, LT, LQ, Fs, Q),
    monter(Nom, I, D, complet, K, _),
    certains(Faits, Priv), atomic_list_concat([k04g, Nom, I, prive], '_', KP),
    atomic_list_concat([gen, Nom, I, prive], '_', NomP), reconstruire_k(KP, NomP, complet, Priv),
    graphe_de(LT, Fs, G),
    vue_optimisee(K, G, Q, LQ, vue(_, _, _, F1)),
    vue_optimisee(KP, G, Q, LQ, vue(_, _, _, F2)),
    findall(g3(S), ( member(S, F1), \+ ( member(S2, F2), subset(S2, S) ) ), Pbs).

% =================================================================================================================
% (iv) attestees_seules : aucune hypothèse de connaissance
% =================================================================================================================

pb_attestees(Nom, I, D, Pbs) :-
    D = d(_, _, LQ, _, Q),
    monter(Nom, I, D, attestees_seules, K, G),
    findall(P, ( K:fondement(F, hypothese(N, _, _)), P = fondement_hypothese_dans_k(F, N) ), P0),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps),
    findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs), member(hyp(N, C), Hs), mauvaise_nature(N, C), P = hypothese_de_connaissance(N, C) ), P1),
    findall(P, ( member(Pr, Ps), verifier_preuve(K, G, Q, LQ, Pr, V), V \== accepte, P = non_acceptee(V) ), P2),
    append([P0, P1, P2], Pbs).
mauvaise_nature(N, _) :- memberchk(N, [connaissance_non_attestee, connaissance_contestee]).
mauvaise_nature(_, C) :- functor(C, F, _), memberchk(F, [connaissance, negation_non_etablie]).

% =================================================================================================================
% INC-1 à INC-4 : aucune preuve ne réunit des hypothèses incompatibles
% =================================================================================================================

pb_incompatibilites(Nom, I, D, Pbs) :-
    D = d(_, LT, LQ, _, Q),
    findall(P, ( member(Mode, [complet, attestees_seules]), monter(Nom, I, D, Mode, K, G),
                 appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps), member(Pr, Ps),
                 incompatibilites(K, G, LT, LQ, Pr, Vs), member(V, Vs), P = incompatibilite(Mode, V) ), Pbs).

% =================================================================================================================
% (i) régression : K tout certain, exhaustif, une langue => la vue 0.4 égale la vue 0.3, hors INC-3
%     DÉPEND de oedipamaas/k/adaptateur_historique.pl (nouveau, § 1.4) : l'interface supposée est dans adapter_historique/2.
%     Les cas et leurs vues 0.3 sont des DONNÉES (donnees_noyau04/t_vues_03.pl, calculées par le moteur 0.3 dans un arbre
%     0.3 : t_generer_vues_03.pl) ; ils ne dépendent donc pas de la graine variable.
% =================================================================================================================

:- load_files('donnees_noyau04/t_vues_03.pl', [encoding(utf8), silent(true)]).
:- use_module(donnees_noyau04/t_gen03).

% INTERFACE SUPPOSÉE (le contrat ne la donne pas) : adaptateur_historique:adapter(+ModuleK03, +Options, -ModuleK04) ;
% Options : langue(L) | exhaustivite(convention_d30) | wolf(convention_d30) ; le K 0.4 rendu est un nom de module
adapter_historique(K03, K04) :-
    racine_des_tests(D), atomic_list_concat([D, '/../../oedipamaas/k/adaptateur_historique'], F), use_module(F),
    adaptateur_historique:adapter(K03, [langue(en), exhaustivite(convention_d30), wolf(convention_d30)], K04).

:- prolog_load_context(directory, D), asserta(racine_des_tests(D)).

pb_regression_03(I, Pbs) :-
    cas03(I, Faits03, Fs, Q, V3),
    atom_concat(k03_reg_, I, M03), t_gen03:k03_module(M03, essai_03, Faits03),
    adapter_historique(M03, K), graphe_de(en, Fs, G),
    vue_optimisee(K, G, Q, en, V4),
    comparer_vues_03_04(K, G, V3, V4, Pbs).

comparer_vues_03_04(K, G, vue(C3, Cs3, NC3, F3), vue(C4, Cs4, NC4, F4), Pbs) :-
    maplist(normaliser_cert_04, C4, C4n), maplist(normaliser_cert_03, C3, C3n),
    sort(C4n, C4s), sort(C3n, C3s),
    negations_du_graphe(G, Negs),
    findall(P, ( member(C, C4s), \+ memberchk(C, C3s), P = solution_nouvelle_en_04(C) ), P1),
    findall(P, ( member(C, C3s), \+ memberchk(C, C4s), \+ excusee_inc3(K, Negs, C), P = solution_perdue_hors_inc3(C) ), P2),
    findall(P, ( Cs4 \== Cs3, P = contradictoires_differentes(Cs3, Cs4) ), P3),
    findall(P, ( F4 \== F3, P = fausses_differentes(F3, F4) ), P4),
    findall(P, ( member(S, NC3), \+ memberchk(S, NC4), P = non_certifiee_perdue(S) ), P5),
    append([P1, P2, P3, P4, P5], Pbs).

normaliser_cert_03(cert(Cl, S, Sel), cert(Cl1, S, Sel)) :-
    (   Cl = sous_hypotheses(Hs) -> sort(Hs, Hs1), Cl1 = sous_hypotheses(Hs1) ; Cl1 = Cl ).
normaliser_cert_04(cert(Cl, S, Sel), cert(Cl1, S, Sel)) :-
    (   Cl = sous_hypotheses(Hs) -> maplist(contenu_04, Hs, Cs), sort(Cs, Cs1), Cl1 = sous_hypotheses(Cs1) ; Cl1 = Cl ).
% la forme des hypothèses : hyp(Nature, Contenu) ; negation_autre_sens(L, A) en 0.4 pour negation_autre_sens(A) en 0.3
contenu_04(hyp(_, negation_autre_sens(_, A)), negation_autre_sens(A)) :- !.
contenu_04(hyp(_, C), C).

% INC-3 (le contrat, § 2 ; recalculé par t_modele) excuse la perte d'une solution dont les hypothèses de 0.3 contiennent
% deux negation_autre_sens
excusee_inc3(K, Negs, cert(sous_hypotheses(Hs3), _, _)) :-
    findall(hyp(lecture_sens, negation_autre_sens(en, A)), member(negation_autre_sens(A), Hs3), Hs4),
    Hs4 = [_, _|_], inc3(K, Negs, en, Hs4, [_|_]).

% la logique de comparaison, éprouvée sans moteur : la vue 0.3 elle-même, rhabillée à la forme 0.4, ne donne aucun écart
rhabiller_vue_03(vue(C, A, B, F), vue(C1, A, B, F)) :- maplist(rhabiller_cert, C, C1).
rhabiller_cert(cert(Cl, S, Sel), cert(Cl1, S, Sel)) :-
    (   Cl = sous_hypotheses(Hs) -> maplist(rhabiller_hyp, Hs, Hs1), sort(Hs1, Hs2), Cl1 = sous_hypotheses(Hs2) ; Cl1 = Cl ).
rhabiller_hyp(negation_autre_sens(A), hyp(lecture_sens, negation_autre_sens(en, A))) :- !.
rhabiller_hyp(sens_suppose(O, W, T), hyp(lecture_sens, sens_suppose(O, W, T))).

pb_toutes_regressions(Pbs) :-
    findall(I-Pb, ( cas03(I, _, _, _, _), avec_exceptions(pb_regression_03(I, Pbs0), Pbs0), member(Pb, Pbs0) ), Pbs).

% =================================================================================================================
% Les homographies : le sens_suppose ne vient que des sens de la langue du texte (E1, P4)
% =================================================================================================================

pb_homographes(Nom, I, D, Pbs) :-
    D = d(_, LT, LQ, _, Q),
    monter(Nom, I, D, complet, K, G),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps),
    findall(P, ( member(preuve(_, _, _, _, Js, Hs), Ps),
                 member(hyp(lecture_sens, sens_suppose(O, W, T)), Hs),
                 \+ temoin_local(K, LT, LQ, Js, O, W, T), P = sens_suppose_sans_sens_local_sans_chemin(O, W, T) ), Pbs).
% un sens de W dans LT (et non d'une autre langue) n'atteint pas T
temoin_local(K, LT, LQ, Js, O, W, T) :-
    member(j(_, type(_, T), appui(O, _, _, chemin(W, _))), Js),
    sens_mot(K, LT, W, Ss), noeuds_type(K, LQ, T, Cibles),
    member(S, Ss), \+ atteint_sous(K, S, Cibles), !.

:- begin_tests(noyau_04_proprietes).

test(v_vues_identiques_des_deux_moteurs) :- sur_les_donnees(vues, 11, pb_vues).
test(ii_g1_g2_hypotheses_exactes_et_liens) :- sur_les_donnees(g1g2, 22, pb_g1_g2).
test(iii_g3_une_substitution_fausse_reste_fausse_sans_faits_non_certains) :- sur_les_donnees(g3, 33, pb_g3).
test(iv_attestees_seules_aucune_hypothese_de_connaissance) :- sur_les_donnees(attestees, 44, pb_attestees).
test(inc_aucune_preuve_ne_reunit_des_hypotheses_incompatibles) :- sur_les_donnees(inc, 55, pb_incompatibilites).
test(homographes_aucun_sens_suppose_sans_temoin_local) :- sur_les_donnees(homographes, 66, pb_homographes).

test(i_logique_de_comparaison_sur_la_vue_03_rhabillee) :-       % sans moteur ni adaptateur : le comparateur lui-même
    k_module(k1, complet, K),
    findall(I-Pb, ( cas03(I, _, Fs, _, V3), graphe_de(en, Fs, G), rhabiller_vue_03(V3, V4),
                    comparer_vues_03_04(K, G, V3, V4, Pbs), member(Pb, Pbs) ), Mal),
    signaler(comparateur_03_04, Mal), Mal == [].
test(i_regression_vue_04_egale_vue_03_hors_inc3) :-       % DÉPEND de l'adaptateur historique
    pb_toutes_regressions(Pbs), signaler(regression_03, Pbs), Pbs == [].

:- end_tests(noyau_04_proprietes).

% =================================================================================================================
% Les homographes du K de test (chair, coin, pain ; fr <-> en), exhaustivement : pour chaque type de K, aucune
% hypothèse sens_suppose ni negation_autre_sens ne vient d'un sens d'une autre langue
% =================================================================================================================

types_de_k(K, Ts) :-
    findall(T, K:concept(T), Cs),
    findall(W, K:sens(_, n, W, _), Ws),
    append([Cs, Ws, [zzz]], Ts0), sort(Ts0, Ts).

pb_homographe_k1(LT, LQ, W, T, P) :-
    k_module(k1, complet, K), Q = requete(q, type(v(x), T)),
    graphe_de(LT, [entite(e1, W, p_1)], G),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps),
    member(preuve(_, _, _, _, Js, Hs), Ps),
    (   member(hyp(lecture_sens, sens_suppose(O, W, T)), Hs),
        \+ temoin_local(K, LT, LQ, Js, O, W, T), P = sens_suppose_sans_temoin_local(LT, LQ, W, T)
    ;   member(hyp(_, negation_autre_sens(_, A)), Hs), P = negation_autre_sens_sans_negation(A)
    ).

:- begin_tests(noyau_04_homographes_k1).

test(chair_coin_pain_sur_tous_les_types_de_k1) :-
    avec_exceptions(( k_module(k1, complet, K), types_de_k(K, Ts),
                      findall(LT-LQ-W-T-P, ( member(LT, [fr, en]), member(LQ, [fr, en]), member(W, [chair, coin, pain]),
                                             member(T, Ts), pb_homographe_k1(LT, LQ, W, T, P) ), Tous),
                      Pbs = Tous ), Pbs),
    signaler(homographes_k1, Pbs),
    Pbs == [].

:- end_tests(noyau_04_homographes_k1).

% =================================================================================================================
% Le modèle (t_modele.pl) éprouvé sur les cas du contrat : AUCUN moteur n'intervient
% =================================================================================================================

classe(KNom, Mode, LA, T, LT, WN, C) :-
    k_module(KNom, Mode, K), classer_negation(K, [], type(LA, T), LT, WN, C).

:- begin_tests(noyau_04_modele).

test(classes_de_negation_des_cas_du_contrat) :-
    classe(k1, complet, en, c_lionne, en, lioness, certaine),                  % c29
    classe(k1, complet, en, c_tigresse, en, tigress, lecture),                 % c30
    classe(k1, complet, en, c_wyvern, en, monster, connaissance([inclus(c_wyvern, c_dragon_monstre)])),   % c22
    classe(k1, complet, en, wyvern, en, monster, connaissance([inclus(c_wyvern, c_dragon_monstre)])),     % c23
    classe(k1, complet, en, loaf, en, pain, aucune),                           % c11
    classe(k1, complet, fr, agnelet, fr, agneau, lecture),                     % c17
    classe(k1_agneau_clos, complet, fr, agnelet, fr, agneau, certaine).        % c18

test(classes_de_negation_sans_la_connaissance_supposee) :-
    k_module(k1, complet, K),
    % en tenant le pas proposé pour certain, la négation de c23 devient « possible par lecture » : INC-4
    classer_negation(K, [inclus(c_wyvern, c_dragon_monstre)], type(en, wyvern), en, dragon, certaine),
    classer_negation(K, [], type(en, wyvern), en, dragon, connaissance([inclus(c_wyvern, c_dragon_monstre)])).

% une preuve forgée d'après mutation04 (cas_0_4.pl) : la base n'est pas nécessaire
preuve_forgee(Mut, Cas, K, G, LT, LQ, P) :-
    t_harnais:mutation04(Mut, Cas, Alt, _), t_harnais:preparer(Cas, K, G, Q, LT, LQ, _),
    appliquer_mutation(Alt, Cas-K-G-Q-(LT-LQ), aucune, _, P, _).

test(inc3_reconnue_sur_m12_c25) :-
    preuve_forgee(m12, c25_deux_negations_autre_sens_incompatibles, K, G, LT, LQ, P),
    incompatibilites(K, G, LT, LQ, P, Vs), memberchk(inc3(_, _, e3), Vs).
test(inc1_reconnue_sur_m15_c27) :-
    preuve_forgee(m15, c27_agneau_deux_lectures, K, G, LT, LQ, P),
    incompatibilites(K, G, LT, LQ, P, Vs), memberchk(inc1(e1, _, _), Vs).
test(inc4_reconnue_sur_m16_c24) :-
    preuve_forgee(m16, c24_connaissance_supposee_qui_nie_sa_premisse, K, G, LT, LQ, P),
    incompatibilites(K, G, LT, LQ, P, Vs), memberchk(inc4(mot(e1, wyvern), e2), Vs).
test(inc3_absente_si_l_inventaire_n_est_pas_exhaustif_c26) :-       % même preuve que m12, K à l'inventaire de bat ouvert
    preuve_forgee(m12, c25_deux_negations_autre_sens_incompatibles, _, _, _, _, P),
    k_module(k1_bat_ouvert, complet, K), t_harnais:cas_donnees(c26_deux_negations_autre_sens_compatibles, c(_, _, _, LT, LQ, Faits, _, _)),
    graphe_de(LT, Faits, G), incompatibilites(K, G, LT, LQ, P, Vs), Vs == [].
test(aucune_incompatibilite_sur_les_preuves_manuelles_des_cas) :-
    findall(Cas-Vs, ( t_harnais:preuve_manuelle(Cas, P), t_harnais:preparer(Cas, K, G, _, LT, LQ, _),
                      incompatibilites(K, G, LT, LQ, P, Vs), Vs \== [] ), Mal),
    Mal == [].
test(g1_g2_et_liens_sur_les_preuves_manuelles) :-       % la propriété (ii) elle-même, sur des preuves écrites à la main : aucun moteur
    findall(Cas-P, ( t_harnais:preuve_manuelle(Cas, Pr), t_harnais:preparer(Cas, K, G, _, LT, LQ, _),
                     pb_preuve_g(K, G, LT, LQ, Pr, P) ), Mal),
    signaler(g1_g2_manuelles, Mal), Mal == [].

% les générateurs eux-mêmes (sans moteur) : K tirés respectant INV-K1, K2, K3, X1, requêtes bien formées, couverture
test(generateurs_invariants_de_k_et_requetes_bien_formees) :-
    donnees(77, Ds),
    findall(I-Pb, ( nth1(I, Ds, D), D = d(Faits, _, _, _, Q),
                    (   member(Mode, [complet, attestees_seules]), monter(gen, I, D, Mode, K, _),
                        problemes_invariants_k(K, Pbs), member(Pb, Pbs)
                    ;   Q = requete(_, F), \+ requetes:bien_formee(requete(q, F), []), Pb = requete_mal_formee(F)
                    ;   Faits == [], Pb = k_vide ) ), Mal),
    signaler(generateurs, Mal), Mal == [].
test(generateurs_couverture) :-
    donnees(88, Ds),
    findall(x, ( member(d(Fa, _, _, Fs, _), Ds), member(E, Fa), E = prop(_), member(neg(_), Fs) ), A), A = [_|_],
    findall(x, ( member(d(_, _, LQ, Fs, requete(_, F)), Ds), member(entite(_, W, _), Fs), memberchk(W, [chair, coin, pain]),
                 LQ \== none, F \== none ), H), H = [_|_],
    findall(x, ( member(d(Fa, _, _, _, _), Ds), member(att(exhaustif(_)), Fa) ), X), X = [_|_],
    findall(x, ( member(d(Fa, _, _, _, _), Ds), member(cont(_), Fa) ), C), C = [_|_].

:- end_tests(noyau_04_modele).
