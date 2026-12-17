/*  F-28 R1 DANS LA FUSION DES APPOSITIONS (décision L3-27 A) : une note renforcee(R) n'est pas une raison de statut pour fusion_apposition.pl.

    SPÉCIFICATION.
      - docs/RENFORCEMENT_SUFFISANTE.md, § 2 R1 : « renforcee(Regle) est une note au sens de requetes_iconclass : elle ne rend pas la compilation partielle » ; R6 : « une raison
        bloquante n'en est pas une » (renforcee(x) est une note, une raison bloquante n'est pas une note).
      - DECISIONS_ORCHESTRATEUR_LOT3.md, L3-27 A (et L3-25, doute R1) : F-28 R1 (décision de la propriétaire) prime sur la lettre de K-10 ; « une note » s'entend au sens de
        renforcement:note_de_compilation/1 (analyse_corrigee:note/1 et renforcee(_)) ; une raison qui n'est PAS une note, posée sur une compilee, rétrograde la ligne (L3-23 R1, L3-25) ;
        pour l'ordre des raisons après la divergence (est_une_note/1), seules apposition_fusionnee/3 et renforcee(_) vont en queue (écart accepté : les autres notes d'analyse_corrigee
        gardent leur place, l'ordre des raisons de l'index ne change pas).
      - SPEC_FUSION_M1.md (v4.1/v4.2) § 2.1 étape 4 : les notes restent les dernières raisons ; la raison divergence_des_langues_apres_fusion se place AVANT les notes.
    Les attendus viennent de ces textes ; le code n'a servi qu'à lire des interfaces (corriger_appositions/2, retrogradees_a_l_entree/2, detecteurs_coherents/1,
    corriger_divergence_apres_fusion/2, compilation/8, controler_compilations/1).

    CE QUE LE FICHIER TIENT
      f28_r1_positifs     une ligne compilee qui porte une note renforcee(R) (R au registre d'essai) n'est pas rétrogradée : retrogradees_a_l_entree/2 est vide, detecteurs_coherents/1 réussit,
                          corriger_appositions/2 rend la ligne telle quelle ; avec des notes d'analyse_corrigee ; plusieurs renforcee.
      f28_r1_negatifs     une ligne compilee qui porte une vraie raison (blocante) est rétrogradée, aussi quand elle porte en plus renforcee(R) ; la renforcee ne couvre pas une autre raison ;
                          une partielle et une non_prise_en_charge ne sont pas concernées.
      f28_r1_limites      liste vide ; renforcee hors registre : la fusion ne la masque pas (R3 final la lève) ; deux notes renforcee.
      f28_r1_ordre        l'ordre des raisons après la divergence : renforcee(_) et apposition_fusionnee/3 en queue, les autres notes d'analyse_corrigee AVANT la raison ; idempotence.
      f28_r1_propriete    propriété à graine (OEDIPAMAAS_GRAINE_F28, défaut 20261217, écrite sur la sortie d'erreur) : sur des listes de raisons tirées d'un jeu de notes et de vraies raisons,
                          une compilee reste compilee SSI toutes ses raisons sont des notes (oracle écrit ici d'après la spécification), aucune renforcee n'est perdue.

    MUTANTS (sur une COPIE du dossier socle, sous OEDIPAMAAS_SOCLE_F28 ; le dépôt n'est pas touché) : voir le rapport. Sans la variable, le test lit le dépôt.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(filesex)).

% le dossier socle : celui du dépôt, ou la copie mutée donnée par OEDIPAMAAS_SOCLE_F28
:- prolog_load_context(directory, D),
   directory_file_path(D, '../../oedipamaas/socle', S0), absolute_file_name(S0, SDepot),
   (   getenv('OEDIPAMAAS_SOCLE_F28', SEnv), SEnv \== '' -> S = SEnv ; S = SDepot ),
   directory_file_path(S, fusion_apposition, FA), directory_file_path(S, renforcement, RF),
   use_module(FA, []), use_module(RF, []).

:- dynamic f28_regle_inscrite/1.

% le registre d'essai (§ 5 bis : le registre est dynamique) : deux règles inscrites, retirées ensuite
f28_avec_registre(But) :-
    setup_call_cleanup(
        ( assertz(renforcement:regle_de_renforcement(r_essai_a, 'docs/RENFORCEMENT_SUFFISANTE.md', 'revue d essai')),
          assertz(renforcement:regle_de_renforcement(r_essai_b, 'docs/RENFORCEMENT_SUFFISANTE.md', 'revue d essai')) ),
        call(But),
        ( retractall(renforcement:regle_de_renforcement(r_essai_a, _, _)), retractall(renforcement:regle_de_renforcement(r_essai_b, _, _)) )).

% une ligne d'essai : la formule est une requête sans paire M1 et sans insatisfiabilité (aucune raison nouvelle n'est attendue de la fusion)
f28_ligne(N, L, St, Rs, compilation(N, L, t, requete(N, et([type(v(e_1_2), roi)])), aucune, St, Rs, fam)).

f28_une_vraie_raison(negation_de_modificateur(x)).
f28_une_vraie_raison(non_lie([v(e_1_2)])).
f28_une_vraie_raison(non_couvert(a)).
f28_une_vraie_raison(detecteur_en_erreur(c22, x)).
f28_une_vraie_raison(detecteur_en_echec(c23)).
f28_une_vraie_raison(nouvelle(z)).
f28_une_vraie_raison(exception(e)).
f28_une_vraie_raison(divergence_des_langues_apres_fusion).

% les notes d'analyse_corrigee, écrites ici d'après la spécification (analyse_corrigee.pl, en-tête : lemme_corrige/3, gerondif_non_reecrit/1, limite_necessaire/1, recuperee/1)
f28_une_note_d_analyse(lemme_corrige(a, b, c)).
f28_une_note_d_analyse(gerondif_non_reecrit(patient_possible)).
f28_une_note_d_analyse(limite_necessaire(p)).
f28_une_note_d_analyse(recuperee(r1)).

% ================================================================================================================================
:- begin_tests(f28_r1_positifs).

test(une_compilee_qui_porte_renforcee_n_est_pas_retrogradee_a_l_entree) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a)], C),
    f28_avec_registre(( fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == []) )).
test(l_invariant_k10_accepte_une_compilee_qui_porte_renforcee) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a)], C),
    f28_avec_registre(( assertion(fusion_apposition:detecteurs_coherents([C])), fusion_apposition:detecteurs_incoherents([C], Ls), assertion(Ls == []) )).
test(corriger_appositions_laisse_la_ligne_compilee_avec_sa_note) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a)], C),
    f28_avec_registre(( fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]) )).
test(avec_des_notes_d_analyse_corrigee_la_ligne_reste_compilee) :-
    f28_ligne('X1', fr, compilee, [limite_necessaire(p), renforcee(r_essai_a), recuperee(r1), lemme_corrige(a, b, c)], C),
    f28_avec_registre(( fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == []),
                        fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]) )).
test(plusieurs_notes_renforcee_ne_retrogradent_pas) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a), renforcee(r_essai_b)], C),
    f28_avec_registre(( fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]), assertion(fusion_apposition:detecteurs_coherents(Cs)) )).
test(deux_lignes_dont_une_renforcee_la_renforcee_reste_compilee_l_autre_aussi) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a)], C1), f28_ligne('X2', fr, compilee, [], C2),
    f28_avec_registre(( fusion_apposition:corriger_appositions([C1, C2], Cs), assertion(Cs == [C1, C2]) )).

:- end_tests(f28_r1_positifs).

% ================================================================================================================================
:- begin_tests(f28_r1_negatifs).

test(une_compilee_qui_porte_une_vraie_raison_est_retrogradee_a_l_entree, [forall(f28_une_vraie_raison(R))]) :-
    f28_ligne('X1', en, compilee, [R], C),
    fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == ['X1'-en]).
test(l_invariant_k10_refuse_une_compilee_qui_porte_une_vraie_raison, [forall(f28_une_vraie_raison(R))]) :-
    f28_ligne('X1', en, compilee, [R], C),
    assertion(\+ fusion_apposition:detecteurs_coherents([C])).
test(corriger_appositions_rend_partielle_une_compilee_qui_porte_une_vraie_raison, [forall(f28_une_vraie_raison(R))]) :-
    f28_ligne('X1', en, compilee, [R], C),
    fusion_apposition:corriger_appositions([C], [compilation(_, _, _, _, _, St, Rs, _)]),
    assertion(St == partielle), assertion(memberchk(R, Rs)).
test(la_note_renforcee_ne_couvre_pas_une_vraie_raison_qui_l_accompagne) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a), negation_de_modificateur(x)], C),
    f28_avec_registre(( fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == ['X1'-en]),
                        assertion(\+ fusion_apposition:detecteurs_coherents([C])),
                        fusion_apposition:corriger_appositions([C], [compilation(_, _, _, _, _, St, Rs, _)]),
                        assertion(St == partielle), assertion(memberchk(renforcee(r_essai_a), Rs)) )).
test(une_seule_ligne_fautive_est_nommee_parmi_plusieurs) :-
    f28_ligne('X1', en, compilee, [renforcee(r_essai_a)], C1), f28_ligne('X2', fr, compilee, [non_couvert(a)], C2), f28_ligne('X3', en, compilee, [], C3),
    f28_avec_registre(( fusion_apposition:retrogradees_a_l_entree([C1, C2, C3], Rg), assertion(Rg == ['X2'-fr]) )).
test(une_partielle_qui_porte_une_vraie_raison_n_est_pas_comptee_comme_retrogradee) :-
    f28_ligne('X1', en, partielle, [non_couvert(a)], C),
    fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == []),
    fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]).
test(une_partielle_qui_porte_renforcee_reste_partielle) :-
    f28_ligne('X1', en, partielle, [renforcee(r_essai_a), non_couvert(a)], C),
    f28_avec_registre(( fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]) )).
test(une_non_prise_en_charge_n_est_pas_concernee) :-
    f28_ligne('X1', en, non_prise_en_charge, [construction_negative(x)], C),
    fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == []),
    fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]).

:- end_tests(f28_r1_negatifs).

% ================================================================================================================================
:- begin_tests(f28_r1_limites).

test(liste_vide) :-
    fusion_apposition:retrogradees_a_l_entree([], Rg), assertion(Rg == []),
    assertion(fusion_apposition:detecteurs_coherents([])),
    fusion_apposition:corriger_appositions([], Cs), assertion(Cs == []).
test(une_compilee_sans_raison_reste_compilee) :-
    f28_ligne('X1', en, compilee, [], C), fusion_apposition:corriger_appositions([C], Cs), assertion(Cs == [C]).
test(une_renforcee_hors_registre_n_est_pas_masquee_par_la_fusion_le_controle_R3_la_leve) :-
    % R3 : une note renforcee(R) hors registre est une erreur nommée, jamais un repli. La fusion ne doit pas la faire disparaître : après elle, le contrôle final la lève.
    f28_ligne('X1', en, compilee, [renforcee(r_hors_registre)], C),
    \+ renforcement:regle_de_renforcement(r_hors_registre, _, _),
    fusion_apposition:corriger_appositions([C], Cs),
    catch(renforcement:controler_compilations(Cs), E, true),
    assertion(nonvar(E)), assertion(E = error(renforcement(regle_hors_registre(r_hors_registre)), _)).
test(la_note_renforcee_est_une_note_de_compilation_au_sens_de_R1) :-
    % l'interface sur laquelle repose la décision L3-27 A
    assertion(renforcement:note_de_compilation(renforcee(x))),
    assertion(renforcement:note_de_compilation(limite_necessaire(x))),
    assertion(\+ renforcement:note_de_compilation(negation_de_modificateur(x))).

:- end_tests(f28_r1_limites).

% ================================================================================================================================
% L'ordre des raisons après la divergence des langues (corriger_divergence_apres_fusion/2 ; est_une_note/1)
% ================================================================================================================================
% deux lignes d'une même notation N : la ligne fr porte les notes, la ligne en une suffisante en « ou » : les genres ou/et opposés divergent (SPEC_FUSION_M1.md § 2.10 : divergent/2)
f28_note_fusion(apposition_fusionnee(e_1_2, e_1_3, [])).
f28_paire_divergente(RsFr, RsEn, Cf, Ce) :-
    Cf = compilation('Q1', fr, t, requete('Q1', et([type(v(e_1_2), roi)])), aucune, compilee, RsFr, fam),
    Ce = compilation('Q1', en, t, requete('Q1', ou([et([type(v(e_1_2), roi)]), et([type(v(e_1_3), roi)])])), aucune, compilee, RsEn, fam).
f28_raisons_de(compilation(_, _, _, _, _, _, Rs, _), Rs).
f28_statut_de(compilation(_, _, _, _, _, St, _, _), St).

:- begin_tests(f28_r1_ordre).

test(renforcee_et_apposition_fusionnee_restent_les_dernieres_raisons_apres_la_divergence) :-
    f28_note_fusion(Nt), f28_paire_divergente([limite_necessaire(p), renforcee(r_essai_a), Nt], [renforcee(r_essai_b)], Cf, Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    f28_raisons_de(Df, R1), f28_raisons_de(De, R2),
    assertion(R1 == [limite_necessaire(p), divergence_des_langues_apres_fusion, renforcee(r_essai_a), Nt]),
    assertion(R2 == [divergence_des_langues_apres_fusion, renforcee(r_essai_b)]),
    f28_statut_de(Df, S1), f28_statut_de(De, S2), assertion(S1 == partielle), assertion(S2 == partielle).
test(l_ordre_des_notes_en_queue_est_celui_d_entree) :-
    f28_note_fusion(Nt), f28_paire_divergente([Nt, renforcee(r_essai_a)], [], Cf, Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, _]),
    f28_raisons_de(Df, R1), assertion(R1 == [divergence_des_langues_apres_fusion, Nt, renforcee(r_essai_a)]).
test(les_notes_d_analyse_corrigee_gardent_leur_place_avant_la_raison) :-
    % l'écart accepté de L3-27 A : toute note d'analyse_corrigee n'est PAS en queue (l'ordre des raisons de l'index ne change pas)
    f28_note_fusion(Nt), f28_paire_divergente([lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), limite_necessaire(p), Nt],
                                             [limite_necessaire(q), lemme_corrige(d, e, f)], Cf, Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    f28_raisons_de(Df, R1), f28_raisons_de(De, R2),
    assertion(R1 == [lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), limite_necessaire(p), divergence_des_langues_apres_fusion, Nt]),
    assertion(R2 == [limite_necessaire(q), lemme_corrige(d, e, f), divergence_des_langues_apres_fusion]).
test(une_vraie_raison_garde_sa_place_avant_la_raison_de_divergence) :-
    f28_note_fusion(Nt), f28_paire_divergente([non_couvert(a), renforcee(r_essai_a), Nt], [non_lie([v(e_1_2)])], Cf, Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    f28_raisons_de(Df, R1), f28_raisons_de(De, R2),
    assertion(R1 == [non_couvert(a), divergence_des_langues_apres_fusion, renforcee(r_essai_a), Nt]),
    assertion(R2 == [non_lie([v(e_1_2)]), divergence_des_langues_apres_fusion]).
test(la_note_recuperee_est_retiree_d_une_compilee_qui_devient_partielle_la_renforcee_reste) :-
    f28_note_fusion(Nt), f28_paire_divergente([recuperee(x), renforcee(r_essai_a), Nt], [recuperee(y)], Cf, Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    f28_raisons_de(Df, R1), f28_raisons_de(De, R2),
    assertion(R1 == [divergence_des_langues_apres_fusion, renforcee(r_essai_a), Nt]), assertion(R2 == [divergence_des_langues_apres_fusion]).
test(la_correction_est_idempotente_avec_une_renforcee) :-
    f28_note_fusion(Nt), f28_paire_divergente([limite_necessaire(p), renforcee(r_essai_a), Nt], [renforcee(r_essai_b)], Cf, Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], Cs1), fusion_apposition:corriger_divergence_apres_fusion(Cs1, Cs2),
    assertion(Cs1 == Cs2).
test(sans_divergence_rien_ne_change_meme_avec_une_renforcee) :-
    f28_note_fusion(Nt),
    Cf = compilation('Q1', fr, t, requete('Q1', et([type(v(e_1_2), roi)])), aucune, compilee, [renforcee(r_essai_a), Nt], fam),
    Ce = compilation('Q1', en, t, requete('Q1', et([type(v(e_1_2), roi)])), aucune, compilee, [renforcee(r_essai_b)], fam),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], Cs), assertion(Cs == [Cf, Ce]).

:- end_tests(f28_r1_ordre).

% ================================================================================================================================
% La propriété à graine
% ================================================================================================================================
f28_graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_F28', T), T \== '', catch(atom_number(T, G0), _, fail) -> G = G0 ; G = 20261217 ).

f28_tirage_de_raisons(Rs) :-
    random_between(0, 5, N), length(Rs, N), maplist(f28_une_raison_au_hasard, Rs).
f28_une_raison_au_hasard(R) :-
    random_between(0, 2, K),
    (   K =:= 0 -> random_member(R0, [renforcee(r_essai_a), renforcee(r_essai_b)]), R = R0
    ;   K =:= 1 -> findall(X, f28_une_note_d_analyse(X), Ns), random_member(R, Ns)
    ;   findall(X, f28_une_vraie_raison(X), Vs0), exclude(==(divergence_des_langues_apres_fusion), Vs0, Vs), random_member(R, Vs)
    ).

% l'oracle écrit ici d'après R1 : une note est une note d'analyse_corrigee (liste ci-dessus) ou renforcee(_)
f28_est_une_note(R) :- ( f28_une_note_d_analyse(R) ; R = renforcee(_) ), !.

:- begin_tests(f28_r1_propriete).

test(une_compilee_reste_compilee_si_et_seulement_si_toutes_ses_raisons_sont_des_notes, [forall(member(St, [compilee, partielle, non_prise_en_charge]))]) :-
    f28_graine(G), set_random(seed(G)), format(user_error, "f28_r1_propriete : graine ~w, statut ~w~n", [G, St]),
    f28_avec_registre(
        forall(between(1, 150, I),
               (   f28_tirage_de_raisons(Rs), f28_ligne('X1', en, St, Rs, C),
                   (   St == compilee -> ( forall(member(R, Rs), f28_est_une_note(R)) -> Attendu = compilee ; Attendu = partielle ) ; Attendu = St ),
                   (   St == compilee, Attendu == partielle -> Rg0 = ['X1'-en] ; Rg0 = [] ),
                   fusion_apposition:retrogradees_a_l_entree([C], Rg),
                   fusion_apposition:corriger_appositions([C], [compilation(_, _, _, _, _, St1, Rs1, _)]),
                   (   Rg == Rg0, St1 == Attendu, forall(member(R, Rs), ( R = renforcee(_) -> memberchk(R, Rs1) ; true ))
                   ->  true
                   ;   format(user_error, "ECHEC tirage ~d (graine ~w) : ~q ~w ; attendu ~w ~q, obtenu ~w ~q ~q~n", [I, G, Rs, St, Attendu, Rg0, St1, Rg, Rs1]), fail ) ))).

:- end_tests(f28_r1_propriete).
