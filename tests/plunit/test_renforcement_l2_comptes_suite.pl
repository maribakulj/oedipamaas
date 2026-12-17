/*  F-28, L2 DURCI (décision L3-27 B), PARTIE PROPRE À LA SUITE DU LOT 3 : les transitions de comptes_du_lot3_suite/5 (outils/requetes/compiler_tout.pl de la suite).

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md § 5 ter, L2 et § 2 R7 ; DECISIONS_ORCHESTRATEUR_LOT3.md, L3-27 B : « les transitions (avant -> après) restent des transitions mais
    affichent la part renforcée ». Les attendus viennent de ces textes, jamais des sorties du code testé.

    Ce fichier ne contient que ce qui est propre à la suite ; le détecteur, la liste fermée des transitions et le témoin sont ceux de test_renforcement_l2_comptes.pl (chargé ici
    s'il ne l'est pas déjà). Sur la suite, le témoin de ce fichier-là prouve déjà que « lot 3 suite : ~d lignes compilee (apres C20 et C21) passent a partielle » et
    « INVARIANT lignes partielle -> compilee » sont acceptés SANS liste : ils disent la part renforcée dans le même format (texte_part_renforcee/2, qui passe par
    renforcement:comptes_de_compilee/2). Ici, les mutants SUR LE TEXTE RÉEL de la suite : retirer la part d'une transition, ou vider texte_part_renforcee/2 de son appel à
    comptes_de_compilee/2, doit faire signaler la transition.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- prolog_load_context(directory, D), asserta(l2cs_dossier(D)).

:- if(\+ current_predicate(l2c_violations/2)).
:- l2cs_dossier(D), directory_file_path(D, 'test_renforcement_l2_comptes.pl', F), load_files(F, [if(not_loaded)]).
:- endif.

:- begin_tests(l2_suite).

test(temoin_les_transitions_de_la_suite_disent_la_part_renforcee_et_ne_sont_pas_des_violations) :-
    l2c_racine_du_depot(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', F), l2c_termes_du_fichier(F, Ts), l2c_violations(Ts, Vs),
    \+ ( member(affichage(NA, T), Vs), NA = comptes_du_lot3_suite/_, sub_string(T, _, _, _, "lot 3 suite") ),
    read_file_to_string(F, S, [encoding(utf8)]),
    assertion(sub_string(S, _, _, _, "lot 3 suite : ~d lignes compilee (apres C20 et C21) passent a partielle")),
    assertion(sub_string(S, _, _, _, "lot 3 suite : INVARIANT lignes partielle -> compilee")),
    assertion(sub_string(S, _, _, _, "texte_part_renforcee(")),
    assertion(sub_string(S, _, _, _, "renforcement:comptes_de_compilee(Lignes, comptes(")), !.
test(mutant_la_transition_compilee_vers_partielle_sans_sa_part_est_signalee) :-
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl', "[NTr, Tr, PartTr]", "[NTr, Tr, aucune]", Vs),
    assertion(( member(affichage(comptes_du_lot3_suite/5, T), Vs), sub_string(T, _, _, _, "passent a partielle") )), !.
test(mutant_l_invariant_partielle_vers_compilee_sans_sa_part_est_signale) :-
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl', "[PC, PartPC]", "[PC, aucune]", Vs),
    assertion(( member(affichage(comptes_du_lot3_suite/5, T), Vs), sub_string(T, _, _, _, "INVARIANT lignes partielle -> compilee") )), !.
test(mutant_texte_part_renforcee_ne_passe_plus_par_comptes_de_compilee_les_deux_transitions_sont_signalees) :-
    % la part « dite » doit venir de L2 : un texte de part calculé à la main (sans comptes_de_compilee/2) n'est pas un prédicat de texte de part
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl',
        "renforcement:comptes_de_compilee(Lignes, comptes(Equivalentes, Renforcees, _))",
        "Equivalentes = [], Renforcees = [], length(Lignes, _)",
        Vs),
    assertion(( member(affichage(comptes_du_lot3_suite/5, T1), Vs), sub_string(T1, _, _, _, "passent a partielle") )),
    assertion(( member(affichage(comptes_du_lot3_suite/5, T2), Vs), sub_string(T2, _, _, _, "INVARIANT lignes partielle -> compilee") )), !.
test(mutant_le_compte_de_la_transition_est_calcule_a_la_main_sans_texte_de_part_le_format_est_signale) :-
    % le compte « passent a partielle » garde sa part (PartTr) mais celle-ci est posée en dur : plus aucune sortie d'appel à un prédicat de part
    l2c_viole_apres_remplacement('outils/requetes/compiler_tout.pl', "texte_part_renforcee(AvantPartielle, PartTr)", "PartTr = \"compilee : ?\"", Vs),
    assertion(( member(affichage(comptes_du_lot3_suite/5, T), Vs), sub_string(T, _, _, _, "passent a partielle") )), !.

:- end_tests(l2_suite).
