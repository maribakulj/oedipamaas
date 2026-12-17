/*  TESTS DE SPÉCIFICATION de la suite du lot 3 : C22 (génitif d'un nom d'action), C23 (suffisante insatisfiable), L3-14 (lignes M1b) et la fusion des appositions M1.

    SPÉCIFICATIONS (copies de référence sous /home/user/donnees/etudes/compilation_A_1412/, citées par « § n »)
      C22     lot3_detecteurs/SPEC_LOT3_DETECTEURS.md § 7, avec le critère gelé lot3_mesures/genitif_nom_action_cstar/CRITERE_CSTAR.md (§ 1 à 3), son oracle cstar.pl (+ cstar_base.pl)
              et cstar_marques.tsv / relations_tetes.pl (les têtes et les marques par relation).
      C23, fusion M1   lot3_mesures/variantes_virgule/SPEC_FUSION_M1.md (v4.1) ; les parties que la v4.1 reprend de la v1 (m1 à m9, § 2.2, § 3.1, listes P, N, C, L, S) sont lues dans
              SPEC_FUSION_M1_v1.md ; oracles gelés m1/spec_fusion_v4/ (domaine_m1_v4.pl via contre_exemples/domaine_m1_v4_sans_init.pl, paires_D_M1.tsv, c23.tsv,
              contre_exemples/cm_v4.pl) et m1/spec_fusion_v4/v4_1/ (lignes_m1_statut.tsv).
      L3-14   lot3_detecteurs/DECISIONS_ORCHESTRATEUR_LOT3.md (L3-14, L3-7, L3-11, L3-12, L3-18), avec lignes_m1b_compilee_apres_lot2.tsv et paires_communes_tout_statut.tsv.
    Les attendus viennent de ces textes et de ces oracles, et de rien d'autre : ni du code testé, ni de ses sorties. Le code n'a servi qu'à lire des interfaces (compilation/8,
    corriger_lot3_suite/2, corriger_appositions/2, echecs_d_m1/9, libelles_lus:partie/7, famille/3). Aucun K Iconclass n'est chargé.

    CE QUE LE FICHIER TIENT
      prealables_index     les trois index (lot 2, lot 3, suite) existent, sont ceux qu'ils prétendent être (comptes de la spécification), l'index de la suite n'est pas plus vieux que le code.
                           UN INDEX ABSENT OU PÉRIMÉ FAIT ÉCHOUER LE TEST AVEC UN MESSAGE « EN ATTENTE DE L'INDEX » : aucun saut silencieux.
      c22_synthetique      (ressources) positifs / négatifs / cas limites de C22 ; base calculée sur les ressources (un lemme absent de cstar_base.pl) ; différentiel de tous les lemmes de l'oracle.
      c23_synthetique      C1 à C6 (v1 § 4.3, v4.1 § 4.3) et l'ordre du libellé.
      d_m1_contre_exemples D_M1 sur les formes de cm_v4.pl (a1 à a8, n1, n1b, n2 à n6) lues dans le fichier, n40, et les N synthétiques ; engin contre oracle (conditions/9).
      fusion_synthetique   P1, P2, P7 à P9, la ligne mixte (n1), N7 à N18, P-7, K-10 (erreur de D_M1), les notes et la famille.
      semantique           b3, b7, b8, S-1 à S-5, C23 au noyau (c9 à c13) : le comparateur et le noyau de test.
      generateurs          propriétés générales (graine fixée 20261217 + graine variable OEDIPAMAAS_GRAINE) : fusion (oracle écrit ici d'après v4.1 § 2.9), ordre, idempotence, invariants,
                           D_M1 contre l'oracle gelé sur des lectures aléatoires, C22 contre cstar.pl, C23 contre une fermeture écrite ici.
      index_complet        (index lot 2, lot 3, suite) invariants sur les 81 394 lignes, différentiels : C22 (1 337 lignes, par relation, par ligne), C23 (c23.tsv), D_M1 (4 404 paires),
                           L3-14 (4 177 paires communes, 193 lignes M1b), statuts des 186 lignes M1 (v4.1), fusion de référence (Q_s, notes), comptes de la spécification.
      lignes_reelles       les lignes citées par la spécification (P1, P5, P10, N1 à N6, N19 à N45, C1, C6, la ligne mixte).
      ordre_et_idempotence (lectures de la base) la fusion rejouée sur les lignes à plusieurs paires, mémes dans l'ordre inverse ; L-4.

    VARIABLES D'ENVIRONNEMENT
      OEDIPAMAAS_BASE         base (wordnet.qlf, ressources.qlf, libelles_lus) ; SANS DÉFAUT : absente ou vide, les groupes et les tests qui demandent la base, un index ou un
                              oracle sont SAUTÉS, chacun avec un message sur la sortie d'erreur (c'est le cas de la CI) ; donnée, rien n'est sauté (un index ou une ressource
                              manquant ou périmé fait ÉCHOUER le test)
      OEDIPAMAAS_INDEX_LOT2   index après lot 2 (oracle : sha256 1364772392...) ; défaut /home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl
      OEDIPAMAAS_INDEX_LOT3   index après lot 3 (« avant la suite ») ; défaut /home/user/scratch/prolog-engineer_lot3/base_apres/requetes_index.pl
      OEDIPAMAAS_INDEX_SUITE  index reconstruit avec la suite ; défaut /home/user/scratch/prolog-engineer_lot3b/base_apres/requetes_index.pl
      OEDIPAMAAS_SPEC_DIR     dossier des spécifications ; défaut /home/user/donnees/etudes/compilation_A_1412
      OEDIPAMAAS_GRAINE       graine variable des générateurs (défaut : l'horloge, écrite sur la sortie d'erreur)

    LECTURE DES RÉSULTATS. Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/fusion_apposition', []).
:- use_module(adaptation_04, []).
:- use_module(connaissances_gen, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(error)).

:- dynamic libelles_lus:partie/7.
:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic ressources_chargees/0, lectures_chargees/0, index_charge/1, ix/4, ix_statut/4, orc_charge/1, compteur_notation/1.
:- dynamic o_paires_dm1/6, o_c23/4, o_lignes_m1/9, o_paires_communes/6, o_lignes_m1b/3, o_marque/4, o_tete/4, o_liste_c20_c21/2, o_c9f/8, o_c9q/4.

% ================================================================================================================================
% Chemins, messages, graines
% ================================================================================================================================

env_ou(Var, Defaut, V) :- ( getenv(Var, V0), V0 \== '' -> V = V0 ; V = Defaut ).
% base_dir(-B) : le dossier de la base DONNÉ par l'environnement ; il n'y a pas de défaut (un défaut ferait lire une base locale sans que l'environnement la donne).
% Une variable absente ou vide = « environnement sans base » : les groupes et les tests qui demandent la base, un index ou un oracle sont SAUTÉS, avec un message
% (annoncer_sauts/0). Une variable donnée = « base donnée » : une ressource, une lecture, un index ou un oracle qui manque, ou un index périmé, fait ÉCHOUER le test.
base_dir(B) :- getenv('OEDIPAMAAS_BASE', B0), B0 \== '', B = B0.
% base_donnee : condition des groupes (begin_tests) et des tests qui demandent la base, un index ou un oracle (le dossier des spécifications). PL-Unit capte la sortie d'une
% condition et la jette quand elle échoue : le message du saut est donc écrit au chargement (annoncer_sauts/0). Les listes ci-dessous nomment ce qui est conditionné ;
% les groupes c23_synthetique et semantique, et les tests qui n'ont besoin de rien, tournent sans base.
base_donnee :- base_dir(_).
%  groupes entiers
groupe_avec_base(c22_synthetique).
groupe_avec_base(d_m1_contre_exemples).
groupe_avec_base(fusion_synthetique).
groupe_avec_base(generateurs).
groupe_avec_base(index_complet).
groupe_avec_base(index_oracles).
groupe_avec_base(lignes_reelles).
groupe_avec_base(quotient_c9_synthetique).
groupe_avec_base(ordre_et_idempotence).
groupe_avec_base(l3_23_r1_r2_r3).
%  tests isolés (le reste de leur groupe ne demande rien)
test_avec_base(prealables_index, index_lot2_est_celui_du_lot_2).
test_avec_base(prealables_index, index_lot3_est_celui_du_lot_3).
test_avec_base(prealables_index, index_suite_est_a_jour_et_porte_les_comptes_de_l_orchestrateur).
test_avec_base(prealables_index, les_trois_index_ont_les_memes_lignes).
test_avec_base(v42_index, d6_les_lignes_que_seules_les_formes_contractees_marquent_sont_2_deja_non_compilee_et_portent_la_raison).
test_avec_base(v42_index, d6_aucune_relation_du_des_d_apostrophe_a_tete_marquee_n_est_sans_raison_dans_l_index).
test_avec_base(v42_index, k10_aucune_ligne_fusionnee_ne_porte_d_erreur_d_m1_et_aucune_compilee_ne_porte_d_erreur_de_detecteur).
test_avec_base(v42_index, k10_toute_ligne_qui_porte_une_erreur_d_m1_a_la_q_s_du_lot_3).
test_avec_base(v42_index, l16_forme_stricte_aucune_raison_ne_cite_une_variable_absente_de_q_s_de_q_n_et_des_r_des_notes).
test_avec_base(v42_index, l16_forme_stricte_identifiants_d_assertion_n_e_P_I_sont_les_copies_d_une_variable_de_la_ligne).
test_avec_base(v42_index, c9f_les_lignes_qui_portent_la_raison_sont_les_deux_langues_des_448_notations_bq_div).
test_avec_base(v42_index, c9f_aucune_notation_sans_fusion_ni_sans_suffisante_dans_les_deux_langues_ne_porte_la_raison).
test_avec_base(v42_index, c9f_les_notations_a_la_raison_ont_une_note_de_fusion_sur_une_ligne_et_une_suffisante_dans_chaque_langue).
test_avec_base(v42_index, c9f_la_raison_est_bloquante_une_ligne_qui_la_porte_n_est_jamais_compilee_et_n_est_posee_qu_une_fois).
test_avec_base(v42_index, c9f_la_raison_est_placee_avant_les_notes_apres_les_autres_raisons).
test_avec_base(v42_index, c9f_1_71k421_les_deux_langues_ont_la_raison_et_sont_partielles).
test_avec_base(v42_index, c9f_2_71o14_fr_ne_recoit_pas_la_raison_groupe_a).
test_avec_base(v42_index, c9f_3_94l3322_en_recoit_la_raison).
test_avec_base(v42_index, c9f_4_71z18_en_recoit_la_raison_et_une_compilee_non_fusionnee_devient_partielle).
test_avec_base(v42_index, c9f_les_16_lignes_compilee_perdues_sont_les_12_fusionnees_de_c9q_et_les_4_jumelles_en_de_la_specification).
test_avec_base(v42_index, c9f_le_quotient_rejoue_sur_les_notations_de_l_index_ne_change_rien).
test_avec_base(l3_23_d1_cles_en_double, d1_aucune_cle_en_double_de_l_index_ne_porte_une_fusion).

:- initialization(annoncer_sauts).
annoncer_sauts :-
    (   base_dir(_) -> true
    ;   forall(groupe_avec_base(G),
               format(user_error, "test_lot3_suite_spec : groupe ~w SAUTE : OEDIPAMAAS_BASE absente (environnement sans base)~n", [G])),
        forall(test_avec_base(G, T),
               format(user_error, "test_lot3_suite_spec : test ~w:~w SAUTE : OEDIPAMAAS_BASE absente (environnement sans base)~n", [G, T])),
        format(user_error, "test_lot3_suite_spec : avec OEDIPAMAAS_BASE donnee, rien n'est saute : une ressource, un index ou un oracle manquant ou perime FAIT ECHOUER le test~n", [])
    ).
spec_dir(D) :- env_ou('OEDIPAMAAS_SPEC_DIR', '/home/user/donnees/etudes/compilation_A_1412', D).
chemin(Sous, P) :- spec_dir(D), atomic_list_concat([D, '/', Sous], P).
m1_dir(Sous, P) :- atomic_list_concat(['lot3_mesures/variantes_virgule/', Sous], S), chemin(S, P).
cstar_dir(Sous, P) :- atomic_list_concat(['lot3_mesures/genitif_nom_action_cstar/', Sous], S), chemin(S, P).

index_chemin(lot2, P) :- env_ou('OEDIPAMAAS_INDEX_LOT2', '/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', P).
index_chemin(lot3, P) :- env_ou('OEDIPAMAAS_INDEX_LOT3', '/home/user/scratch/prolog-engineer_lot3/base_apres/requetes_index.pl', P).
index_chemin(suite, P) :- env_ou('OEDIPAMAAS_INDEX_SUITE', '/home/user/scratch/prolog-engineer_lot3b/base_apres/requetes_index.pl', P).

graine_fixee(20261217).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(lot3_suite_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T) mod 100000000, nb_setval(lot3_suite_graine_tiree, S)
    ).
:- initialization(avertir).
avertir :-
    graine_fixee(F), graine_variable(V),
    format(user_error, "test_lot3_suite_spec : graine fixee ~d ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue). Un index absent ou perime FAIT ECHOUER les tests qui en dependent (jamais de saut silencieux).~n", [F, V, V]).
:- meta_predicate avec_graine(+, 0).
avec_graine(S, But) :- set_random(seed(S)), call(But).

msg(Fmt, Args) :- format(user_error, Fmt, Args).
% echec_avec_message(+Fmt, +Args) : écrit puis échoue (le test échoue : jamais de saut silencieux)
echec_avec_message(Fmt, Args) :- format(user_error, Fmt, Args), fail.
% sans_ecart(+Titre, +Ecarts) : réussit si la liste est vide ; sinon écrit le nombre et les premiers écarts et échoue
sans_ecart(Titre, Es) :-
    (   Es == [] -> true
    ;   length(Es, K), premiers(8, Es, P), format(user_error, "~w : ~d ecart(s), premiers : ~q~n", [Titre, K, P]), fail
    ).
premiers(K, Xs, Ys) :- length(Xs, N), ( N =< K -> Ys = Xs ; length(Ys, K), append(Ys, _, Xs) ).

% ================================================================================================================================
% Ressources et lectures (aucun K Iconclass : iconclass.qlf n'est jamais chargé)
% ================================================================================================================================

charger_ressources :-
    (   ressources_chargees -> true
    ;   base_dir(B),
        forall(member(F, ['wordnet.qlf', 'ressources.qlf']),
               ( atomic_list_concat([B, '/', F], P),
                 (   exists_file(P) -> load_files(P, [redefine_module(true)])
                 ;   echec_avec_message("test_lot3_suite_spec : ~w absent (OEDIPAMAAS_BASE) : EN ATTENTE DES RESSOURCES, le test ECHOUE~n", [P]) ) )),
        dossier_des_tests(Dt), atomic_list_concat([Dt, '/../../oedipamaas/socle/morphologie'], Mo), use_module(Mo, []),
        morphologie:indexer,
        (   current_predicate(iconclass:n/1) -> throw(error(iconclass_charge, context(test_lot3_suite_spec, 'K Iconclass ne doit pas etre charge'))) ; true ),
        assertz(ressources_chargees)
    ).
charger_lectures :-
    charger_ressources,
    (   lectures_chargees -> true
    ;   base_dir(B), atomic_list_concat([B, '/libelles_lus.pl'], P),
        (   exists_file(P) -> load_files(P, [])
        ;   echec_avec_message("test_lot3_suite_spec : ~w absent : EN ATTENTE DES LECTURES, le test ECHOUE~n", [P]) ),
        assertz(lectures_chargees)
    ).

% ================================================================================================================================
% Les index : présence, fraîcheur, lecture
% ================================================================================================================================

% index_perime(+Fichier, -Code) : l'index est plus ancien que l'un des fichiers de code que la suite a touchés
index_perime(P, Code) :-
    time_file(P, TI),
    member(M, [fidelite, fusion_apposition, requetes_iconclass, analyse_corrigee]),
    module_property(M, file(Code)), time_file(Code, TC), TI < TC, !.

% exiger_chemin(+Nom, +Chemin, +VerifierFraicheur)
exiger_chemin(Nom, P, Fraicheur) :-
    (   \+ exists_file(P)
    ->  echec_avec_message("test_lot3_suite_spec : EN ATTENTE DE L'INDEX (~w) : ~w n'existe pas ; ce test ne peut pas se prononcer et ECHOUE~n", [Nom, P])
    ;   Fraicheur == oui, index_perime(P, Code)
    ->  echec_avec_message("test_lot3_suite_spec : EN ATTENTE DE L'INDEX (~w) : ~w est plus ancien que ~w : l'index n'a pas ete reconstruit avec ce code ; ce test ECHOUE~n", [Nom, P, Code])
    ;   true
    ).
exiger_index(Nom) :-
    index_chemin(Nom, P),
    ( Nom == suite -> Fr = oui ; Fr = non ),
    exiger_chemin(Nom, P, Fr),
    charger_index(Nom).

charger_index(Nom) :-
    (   index_charge(Nom) -> true
    ;   index_chemin(Nom, P),
        setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_lignes(Nom, S), close(S)),
        assertz(index_charge(Nom))
    ).
lire_lignes(Nom, S) :-
    repeat,
    read_term(S, T, []),
    (   T == end_of_file -> !
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> stocker(Nom, N, L, Ty, Su, Ne, St, Rs, Fa), fail
    ;   fail
    ).
stocker(lot2, N, L, _, _, _, St, _, _) :- !, assertz(ix_statut(lot2, N, L, St)).
stocker(Nom, N, L, Ty, Su, Ne, St, Rs, Fa) :- assertz(ix(Nom, N, L, compilation(N, L, Ty, Su, Ne, St, Rs, Fa))).

statut_lot2(N, L, St) :- ix_statut(lot2, N, L, St).
ligne(Nom, N, L, C) :- ix(Nom, N, L, C).
statut_de(compilation(_, _, _, _, _, St, _, _), St).
raisons_de(compilation(_, _, _, _, _, _, Rs, _), Rs).
qs_de(compilation(_, _, _, requete(_, F), _, _, _, _), F).
nec_de(compilation(_, _, _, _, Ne, _, _, _), Ne).

nb_compilee(Nom, K) :-
    ( Nom == lot2 -> aggregate_all(count, ix_statut(lot2, _, _, compilee), K) ; aggregate_all(count, ( ix(Nom, _, _, C), statut_de(C, compilee) ), K) ).
nb_compilee(Nom, Lang, K) :- aggregate_all(count, ( ix(Nom, _, Lang, C), statut_de(C, compilee) ), K).

% ================================================================================================================================
% Les oracles en tableaux (TSV) : lus à la demande
% ================================================================================================================================

tsv_lignes(F, Rows) :-
    (   exists_file(F) -> true ; echec_avec_message("test_lot3_suite_spec : oracle ~w absent : le test ECHOUE~n", [F]) ),
    read_file_to_string(F, Str, [encoding(utf8)]),
    split_string(Str, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    (   Ls = [_|Data] -> true ; Data = [] ),
    maplist(decouper_ligne, Data, Rows).
decouper_ligne(L, R) :- split_string(L, "\t", "", R).
champ(S, A) :- atom_string(A, S).

orc_fichier(paires_dm1, F) :- m1_dir('m1/spec_fusion_v4/paires_D_M1.tsv', F).
orc_fichier(c23, F) :- m1_dir('m1/spec_fusion_v4/c23.tsv', F).
orc_fichier(lignes_m1, F) :- m1_dir('m1/spec_fusion_v4/v4_1/lignes_m1_statut.tsv', F).
orc_fichier(paires_communes, F) :- m1_dir('paires_communes_tout_statut.tsv', F).
orc_fichier(lignes_m1b, F) :- m1_dir('lignes_m1b_compilee_apres_lot2.tsv', F).
orc_fichier(marques, F) :- cstar_dir('cstar_marques.tsv', F).
orc_fichier(tetes, F) :- cstar_dir('relations_tetes.pl', F).
orc_fichier(liste_c20_c21, F) :- chemin('lot3_mesures/prepositions_lieu/lignes_compilee_lieu_instrument.tsv', F).
% lot 3 suite v4.2 : SPEC_FUSION_M1.md v4.2 § 2.10, mesures de l'oracle du quotient C9 (v4_2/c9f.out : une ligne par notation à fusion ; v4_2/c9q.out : les lignes fusionnées compilee avant le quotient)
orc_fichier(c9f, F) :- m1_dir('m1/spec_fusion_v4/v4_2/c9f.out', F).
orc_fichier(c9q, F) :- m1_dir('m1/spec_fusion_v4/v4_2/c9q.out', F).

% les oracles sont rangés en faits indexés sur la notation :
%   paires_dm1  : o_paires_dm1(N, L, Statut, X, Y, Dom)           c23 : o_c23(N, L, Statut, TemoinAtome)
%   lignes_m1   : o_lignes_m1(N, L, Partition, Domaine, PaireCommune, C20_C21, C22, C23, Final)
%   paires_communes : o_paires_communes(N, L, Statut, X, Y, Condition)    lignes_m1b : o_lignes_m1b(N, L, Classe)
%   marques : o_marque(Num, N, L, Marque)      tetes : o_tete(Num, N, L, Lemme)      liste_c20_c21 : o_liste_c20_c21(N, L)
charger_oracle(Nom) :-
    (   orc_charge(Nom) -> true
    ;   orc_fichier(Nom, F),
        lire_oracle(Nom, F),
        assertz(orc_charge(Nom))
    ).
lire_oracle(tetes, F) :- !,
    (   exists_file(F) -> true ; echec_avec_message("test_lot3_suite_spec : oracle ~w absent : le test ECHOUE~n", [F]) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_tetes(S), close(S)).
% c9q.out n'a pas de ligne d'en-tête : toutes ses lignes sont des données
lire_oracle(c9q, F) :- !,
    (   exists_file(F) -> true ; echec_avec_message("test_lot3_suite_spec : oracle ~w absent : le test ECHOUE~n", [F]) ),
    read_file_to_string(F, Str, [encoding(utf8)]),
    split_string(Str, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    forall(member(L0, Ls), ( decouper_ligne(L0, R), ligne_oracle(c9q, R, T) -> assertz(T) ; true )).
lire_oracle(Nom, F) :-
    tsv_lignes(F, Rows),
    forall(member(R, Rows), ( ligne_oracle(Nom, R, T) -> assertz(T) ; true )).
lire_tetes(S) :-
    repeat, read_term(S, T, []),
    (   T == end_of_file -> !
    ;   T = relation_tete(Num, N, L, Lem) -> assertz(o_tete(Num, N, L, Lem)), fail
    ;   fail
    ).
ligne_oracle(paires_dm1, [N0, L0, St0, X0, Y0, _, D0], o_paires_dm1(N, L, St, X, Y, D)) :- maplist(champ, [N0, L0, St0, X0, Y0, D0], [N, L, St, X, Y, D]).
ligne_oracle(c23, [N0, L0, St0, T0], o_c23(N, L, St, T)) :- maplist(champ, [N0, L0, St0], [N, L, St]), term_string(T, T0).
ligne_oracle(lignes_m1, [N0, L0, P0, D0, PC0, C20, C22, C23, F0], o_lignes_m1(N, L, P, D, PC, C20a, C22a, C23a, F)) :-
    maplist(champ, [N0, L0, P0, D0, PC0, C20, C22, C23, F0], [N, L, P, D, PC, C20a, C22a, C23a, F]).
ligne_oracle(paires_communes, [N0, L0, St0, X0, Y0, C0|_], o_paires_communes(N, L, St, X, Y, C)) :- maplist(champ, [N0, L0, St0, X0, Y0, C0], [N, L, St, X, Y, C]).
ligne_oracle(lignes_m1b, [N0, L0, _, _, Cl0|_], o_lignes_m1b(N, L, Cl)) :- maplist(champ, [N0, L0, Cl0], [N, L, Cl]).
ligne_oracle(marques, [Num0, N0, L0, M0|_], o_marque(Num, N, L, M)) :- number_string(Num, Num0), number_string(M, M0), maplist(champ, [N0, L0], [N, L]).
ligne_oracle(liste_c20_c21, [N0, L0|_], o_liste_c20_c21(N, L)) :- maplist(champ, [N0, L0], [N, L]).
% o_c9f(N, StEn, FzEn, StFr, FzFr, B, Bq, Deja) : B = comparaison de C9 telle quelle après la fusion, Bq = sur la forme quotient (div ou egale), Deja = deja_c9 si C9 d'avant la fusion divergeait déjà
ligne_oracle(c9f, [N0, E0, F0, B0, Bq0, D0], o_c9f(N, StEn, FzEn, StFr, FzFr, B, Bq, D)) :-
    maplist(champ, [N0, D0], [N, D]),
    split_string(E0, " ", "", ["en", SE, FE]), split_string(F0, " ", "", ["fr", SF, FF]),
    split_string(B0, " ", "", ["b", B1]), split_string(Bq0, " ", "", ["bq", Bq1]),
    maplist(champ, [SE, FE, SF, FF, B1, Bq1], [StEn, FzEn, StFr, FzFr, B, Bq]).
% o_c9q(N, L, Quotient, Jumelle) : les lignes fusionnées (compilee avant le quotient) et le résultat du quotient (egale ou div) ; les notations « sans_jumelle_c9 » n'ont pas de ligne
ligne_oracle(c9q, [N0, L0, _, _, Q0, J0], o_c9q(N, L, Q, J)) :-
    maplist(champ, [N0, L0, J0], [N, L, J]), split_string(Q0, " ", "", ["quotient", Q1]), champ(Q1, Q).

% ================================================================================================================================
% Formules : atomes, conjoints de tête, variables (écrits ici d'après la spécification : SPEC_FUSION_M1_v1.md § 1.1 « atome de Q_s » et § 3.1)
% ================================================================================================================================

atome_de(F, _) :- var(F), !, fail.
atome_de(et(Fs), A) :- !, member(F, Fs), atome_de(F, A).
atome_de(ou(Fs), A) :- !, member(F, Fs), atome_de(F, A).
atome_de(non(F), A) :- !, atome_de(F, A).
atome_de(A, A).
atomes_de(F, As) :- findall(A, atome_de(F, A), As).
% les conjoints de tête : atteints depuis la racine par des et seulement
tete_de(et(Fs), A) :- !, member(F, Fs), tete_de(F, A).
tete_de(ou(_), _) :- !, fail.
tete_de(non(_), _) :- !, fail.
tete_de(A, A).
variables_de(F, Vs) :- findall(V, sous_variable(F, V), Vs0), sort(Vs0, Vs).
sous_variable(F, V) :- sub_term(v(V), F), atom(V).

% la position d'une variable d'entité e_P_I (v1 § 1.2, m1) : écrite ici
position_e(V, P, I) :-
    atom(V), atomic_list_concat([e, P0, I0], '_', V), atom_number(P0, P), atom_number(I0, I), integer(P), integer(I).

% ================================================================================================================================
% Les lignes synthétiques : compilation/8, lectures posées dans libelles_lus:partie/7
% ================================================================================================================================

% notation_neuve(-N) : une notation qui n'existe pas dans la base (« ZZ... »)
notation_neuve(N) :-
    (   retract(compteur_notation(K0)) -> true ; K0 = 0 ),
    K is K0 + 1, assertz(compteur_notation(K)),
    format(atom(N), 'ZZ~d', [K]).

mot_de_lecture(m(K, F, U, H, D), mot(K, F, F, U, [], H, D, 0, 0)).
mot_de_lecture(p(K, F, U, H, D), mot(K, F, F, U, ['VerbForm'='Part'], H, D, 0, 0)).
mot_de_lecture(pl(K, F, U, H, D), mot(K, F, F, U, ['Number'='Plur'], H, D, 0, 0)).
lecture_de(Ms0, [phrase(Ms)]) :- maplist(mot_de_lecture, Ms0, Ms).
pose_lecture(N, L, Ms0) :-
    retractall(libelles_lus:partie(N, L, _, _, _, _, _)),
    lecture_de(Ms0, Ph),
    assertz(libelles_lus:partie(N, L, 1, propre, 'texte', [], Ph)).

% Q_n écrite à la main : le noyau de la spécification ne la touche jamais (v1 § 2.2)
nec_main(N, requete(N, et([type(v(e_9_9), nec), nom(v(e_9_8), ['NEC'])]))).
ligne_de(N, L, F, St, Rs, compilation(N, L, scene, requete(N, F), Ne, St, Rs, scene/1/[[meme]])) :- nec_main(N, Ne).
% une ligne avec lecture : la lecture est posée sous une notation neuve
ligne_lue(L, Ms, F0, St, Rs, C) :-
    notation_neuve(N), pose_lecture(N, L, Ms), remplacer_id(F0, N, F), ligne_de(N, L, F, St, Rs, C).
remplacer_id(F, _, F).

% les chaînes de la spécification (v1 § 2.1 ; v4.1 § 2.1) : la suite (C22, C23, L3-14), puis la fusion EN DERNIER
suite_seule([C0], C) :- fidelite:corriger_lot3_suite([C0], [C]).
fusion_seule(C0, C) :- fusion_apposition:corriger_appositions([C0], [C]).
chaine(C0, C) :- fidelite:corriger_lot3_suite([C0], [C1]), fusion_apposition:corriger_appositions([C1], [C]).
% lot 3 suite v4.2 : la chaîne complète de l'index d'après la suite, au niveau de la NOTATION (SPEC_FUSION_M1.md v4.2 § 2.10 : « dans les deux chaînes, après corriger_appositions/2 ») :
% D5 (corriger_lot3/2 : préposition introuvable), la suite (C22, C23, L3-14), la fusion, puis le quotient C9 sur les deux lignes de la notation
chaine_notation(Cs0, Cs) :-
    fidelite:corriger_lot3(Cs0, Cs1), fidelite:corriger_lot3_suite(Cs1, Cs2),
    fusion_apposition:corriger_appositions(Cs2, Cs3), fusion_apposition:corriger_divergence_apres_fusion(Cs3, Cs).
% deux compilations égales : mêmes champs, mêmes raisons modulo le préfixe d'aspect (L-16 : l'index d'après la suite renomme les variables d'aspect des raisons ; la chaîne rejouée part des lignes
% de l'index du lot 3, qui ne les renomment pas) : raisons sans variable exactes dans l'ordre, raisons à variable comme ensemble
compilations_egales_modulo_aspect(compilation(N, L, T, S, Ne, St, Rs1, Fa), compilation(N, L, T, S2, Ne2, St, Rs2, Fa2)) :-
    sans_prefixe_aspect(S, Sx), sans_prefixe_aspect(S2, S2x), Sx == S2x,
    sans_prefixe_aspect(Ne, Nex), sans_prefixe_aspect(Ne2, Ne2x), Nex == Ne2x,
    Fa == Fa2,
    separer_raisons(Rs1, F1, C1), separer_raisons(Rs2, F2, C2), F1 == F2, C1 == C2.

est_note_fusion(R) :- nonvar(R), R = apposition_fusionnee(_, _, _).
notes_fusion(Rs, Ns) :- include(est_note_fusion, Rs, Ns).
raison_nom(R, Nom) :- nonvar(R), functor(R, Nom, _).
a_raison(Rs, Nom) :- member(R, Rs), raison_nom(R, Nom), !.

% ================================================================================================================================
% La fusion de la spécification, écrite ici (SPEC_FUSION_M1.md v4.1 § 2.9 (a) et v1 § 2.2) : substitution simultanée, notes sur Q0
% ================================================================================================================================

% cote_t(+Atomes0, +X, +Y, -G, -R) : G porte les type (le côté T), R les nom (v1 § 2.2 pt 1)
cote_t(As0, X, Y, G, R) :- ( memberchk(type(v(X), _), As0) -> G = X, R = Y ; G = Y, R = X ).
% meme_de(+Pair, +Atome) : l'atome est le meme de la paire (dans un sens ou dans l'autre)
meme_de(X-Y, A) :- nonvar(A), ( A == meme(v(X), v(Y)) ; A == meme(v(Y), v(X)) ), !.
meme_d_une_paire(Ps, A) :- member(P, Ps), meme_de(P, A), !.
% les paires, dans l'ordre des atomes meme de Q0 (v4.1 § 2.9 : « les notes sont ajoutées dans l'ordre des atomes meme de P dans Q0 »)
paires_dans_l_ordre(Q0, PairesDom, Ps) :-
    atomes_de(Q0, As),
    findall(X-Y, ( member(meme(v(A), v(B)), As), ( member(A-B, PairesDom) -> X = A, Y = B ; member(B-A, PairesDom) -> X = B, Y = A ) ), Ps).

spec_fusion(Q0, PairesDom, Q, Notes) :-
    atomes_de(Q0, As0),
    paires_dans_l_ordre(Q0, PairesDom, Ps),
    findall(R-G, ( member(X-Y, Ps), cote_t(As0, X, Y, G, R) ), Sigma),
    sans_les_memes(Q0, Ps, Q1),
    substituer(Q1, Sigma, Q2),
    sans_doublon_imbrique(Q2, Q),
    findall(apposition_fusionnee(G, R, Ds),
            ( member(X-Y, Ps), cote_t(As0, X, Y, G, R),
              findall(A, ( member(A, As0), \+ meme_de(X-Y, A), sub_term(v(R), A) ), Ds) ), Notes).

sans_les_memes(et(Fs0), Ps, et(Fs)) :- !, exclude(meme_d_une_paire(Ps), Fs0, Fs1), maplist(sans_les_memes_de(Ps), Fs1, Fs).
sans_les_memes(F, _, F).
sans_les_memes_de(Ps, F0, F) :- sans_les_memes(F0, Ps, F).
substituer(T, Sigma, T2) :-
    (   T = v(V), atom(V) -> ( memberchk(V-W, Sigma) -> T2 = v(W) ; T2 = T )
    ;   compound(T) -> T =.. [Fo|As], maplist(substituer_de(Sigma), As, Bs), T2 =.. [Fo|Bs]
    ;   T2 = T ).
substituer_de(Sigma, A, B) :- substituer(A, Sigma, B).
sans_doublon_imbrique(et(As0), et(As)) :- !, maplist(sans_doublon_imbrique, As0, As1), garder_premiers(As1, As).
sans_doublon_imbrique(F, F).
garder_premiers([], []).
garder_premiers([A|As], [A|Bs]) :- exclude(==(A), As, As1), garder_premiers(As1, Bs).

% ================================================================================================================================
% C22 : l'oracle cstar.pl (chargé tel quel) et les listes de la spécification
% ================================================================================================================================

charger_cstar :-
    (   current_predicate(cstar:cstar_tete/2) -> true
    ;   cstar_dir('cstar.pl', P),
        (   exists_file(P) -> true ; echec_avec_message("test_lot3_suite_spec : oracle ~w absent : le test ECHOUE~n", [P]) ),
        load_files(P, [silent(true)])
    ).
% le lemme de la tête N d'une relation (conditions de la spécification § 7 : le lemme de la tête N) : les types de la variable de la tête
types_de(As, V, Ts) :- findall(T, member(type(v(V), T), As), Ts0), sort(Ts0, Ts).
% verdict_lemme(+Langue, +Lemme, -V) : ce que l'oracle cstar.pl peut dire d'un lemme : oui (marqué), non (non marqué), inconnu. L'oracle ne connaît, par construction (CRITERE § 1, cstar_base.pl : « 1 152 couples
% langue/lemme » calculés sur les lignes compilee après lot 2), que ces lemmes, les listes fermées et le suffixe français : un lemme hors de ce domaine reste « inconnu » (le moteur le calcule sur les ressources).
verdict_lemme(L, T, V) :-
    charger_cstar,
    (   cstar:cstar_tete(L, T) -> V = oui
    ;   downcase_atom(T, Tm), ( cstar_base:base_lemme(L, Tm, _, _, _) ; cstar:ajoute(L, Tm, _) ; cstar:exclu(_, L, Tm) ) -> V = non
    ;   V = inconnu ).
% renommer_r_en_g(+RaisonsDeLaLigne, +Attendues, -Renommees) : les notes apposition_fusionnee(G, R, _) de la ligne ; chaque variable R citée par une raison de la suite attendue devient G (K-7)
renommer_r_en_g(Rs, Atts, Rens) :-
    findall(R-G, member(apposition_fusionnee(G, R, _), Rs), Ps),
    maplist(renommer_raison(Ps), Atts, Rens).
renommer_raison(Ps, genitif_de_nom_d_action(A, B), genitif_de_nom_d_action(A1, B1)) :- !, renommer_var(Ps, A, A1), renommer_var(Ps, B, B1).
renommer_raison(_, R, R).
renommer_var(Ps, V, W) :- ( memberchk(V-G, Ps) -> W = G ; W = V ).
% genitif_attendu(+Langue, +Atomes, -Raisons, -Ignorees) : § 7 : relation(N, P, X) avec P dans {de, of, 's} et le lemme de la tête N satisfait C* (cstar.pl, sans K) ; les têtes à plusieurs types
% (la spécification est muette) et celles d'un lemme que l'oracle ne connaît pas sont ignorées : Ignorees = [N-Cause, ...]
% lot 3 suite v4.2 : D6 (DECISIONS L3-19) : C22 couvre aussi les formes contractées « du », « des » et « d' »
% lot 3 suite v4.3 (L3-23, D-2) : C22 reconnaît aussi « d’ » et « ’s » avec l'apostrophe typographique (U+2019)
prepositions_c22([de, of, '\'s', du, des, 'd\'', 'd’', '’s']).
genitif_attendu(L, As, Rs, Ignorees) :- prepositions_c22(Ps), genitif_attendu(Ps, L, As, Rs, Ignorees).
genitif_attendu(Ps, L, As, Rs, Ignorees) :-
    findall(genitif_de_nom_d_action(N, X),
            ( member(relation(v(N), P, v(X)), As), memberchk(P, Ps), types_de(As, N, [T]), atom(T), verdict_lemme(L, T, oui) ), Rs0),
    sort(Rs0, Rs),
    findall(N-Cause,
            ( member(relation(v(N), P, _), As), memberchk(P, Ps), types_de(As, N, Ts),
              (   Ts = [_, _|_] -> Cause = plusieurs_types ; Ts = [T], atom(T), verdict_lemme(L, T, inconnu) -> Cause = lemme_inconnu(T) ) ), Ig0),
    sort(Ig0, Ignorees).

% ================================================================================================================================
% C23 : l'oracle écrit ici (SPEC_FUSION_M1_v1.md § 3.1)
% ================================================================================================================================

% classes de ≡ : la fermeture réflexive, symétrique et transitive des meme de tête (par point fixe)
classes_de_tete(Q, Cs) :-
    findall(A-B, ( tete_de(Q, meme(v(A), v(B))) ), Ps),
    fermeture(Ps, [], Cs).
fermeture([], Cs, Cs).
fermeture([A-B|Ps], Cs0, Cs) :-
    ( select(C1, Cs0, R1), memberchk(A, C1) -> true ; C1 = [A], R1 = Cs0 ),
    ( select(C2, R1, R2), memberchk(B, C2), C2 \== C1 -> true ; C2 = [B], R2 = R1 ),
    union(C1, C2, C3), sort(C3, C4), sort([A, B], AB), ord_union(C4, AB, C),
    fermeture(Ps, [C|R2], Cs).
meme_classe(Cs, A, B) :- ( A == B -> true ; member(C, Cs), memberchk(A, C), memberchk(B, C) ).
% ordre du libellé : si les deux ont une position (même phrase), le plus petit rang d'abord ; sinon l'ordre des arguments
ordre_du_libelle(A, B, X, Y) :-
    (   position_e(A, P, Ia), position_e(B, P, Ib), Ia \== Ib -> ( Ia < Ib -> X = A, Y = B ; X = B, Y = A )
    ;   X = A, Y = B ).
c23_attendu(Q, Rs) :-
    classes_de_tete(Q, Cs),
    findall(suffisante_insatisfiable(X, Y),
            ( tete_de(Q, distincts(v(A), v(B))), meme_classe(Cs, A, B), ordre_du_libelle(A, B, X, Y) ), R1),
    findall(suffisante_insatisfiable(X, Y),
            ( tete_de(Q, nombre(v(A), K1)), tete_de(Q, nombre(v(B), K2)), K1 \== K2, A @=< B, meme_classe(Cs, A, B), ordre_du_libelle(A, B, X, Y) ), R2),
    append(R1, R2, R0), sort(R0, Rs).

% ================================================================================================================================
% Les tableaux de la spécification de la fusion
% ================================================================================================================================

% L_êtres (SPEC_FUSION_M1.md § 1.2 m14) : recopiée de la spécification
l_etres([ami, amie, ange, archange, archangel, 'aède', baby, batelier, bride, brother, 'bébé', captain, captive, centaure, chasseur, chef, chieftain, 'chèvre', commander,
          concubine, constable, coursier, daughter, devin, dieu, 'dieu-fleuve', dragon, empereur, emperor, enfant, ermite, eunuque, father, favori, favourite, femme, fille, fils,
          friend, 'frère', gardener, gardien, 'garçon', girl, god, gouverneur, governor, 'géant', herdsman, hermit, 'high priest', horse, 'héros', 'hétaïre', incarnation, jardinier,
          king, maidservant, minstrel, monk, mother, 'mère', 'médecin', 'nouveau-né', nurse, nymph, nymphe, oncle, philosophe, philosopher, physician, priest, prince, princess,
          princesse, prophet, 'prophète', 'prêtre', 'père', queen, reine, roi, scribe, seer, servant, servante, serviteur, shepherd, sister, soeur, soldat, soldier, son,
          'son-in-law', sow, truie, tueur, tyran, uncle, youth, 'épouse']).

% ================================================================================================================================
% Groupe : prérequis des index (présence, fraîcheur, identité)
% ================================================================================================================================

:- begin_tests(prealables_index).

test(un_index_absent_fait_echouer_avec_un_message) :-          % l'exigence elle-même : un chemin qui n'existe pas ne se saute pas
    \+ exiger_chemin(test_absent, '/nonexistent/requetes_index.pl', non).

test(un_index_perime_fait_echouer_avec_un_message) :-          % un fichier d'index daté de 1970 est plus vieux que le code
    tmp_file(index_perime, Tmp), setup_call_cleanup(( open(Tmp, write, S), close(S) ), ( set_time_file(Tmp, [], [modified(1000)]), \+ exiger_chemin(test_perime, Tmp, oui) ), delete_file(Tmp)).

test(un_index_a_jour_est_accepte) :-
    tmp_file(index_neuf, Tmp), setup_call_cleanup(( open(Tmp, write, S), close(S) ), exiger_chemin(test_neuf, Tmp, oui), delete_file(Tmp)).

test(index_lot2_est_celui_du_lot_2, [condition(base_donnee)]) :-                        % SPEC_LOT3_DETECTEURS.md § 4 : compilee 11 048 avant le lot 3
    exiger_index(lot2), nb_compilee(lot2, K), assertion(K == 11048).

test(index_lot3_est_celui_du_lot_3, [condition(base_donnee)]) :-                         % § 4 : 11 048 -> 10 725
    exiger_index(lot3), nb_compilee(lot3, K), assertion(K == 10725).

% lot 3 suite v4.2 : le quotient C9 (SPEC_FUSION_M1 v4.2 § 2.10) retire 16 lignes compilee : 9 296 -> 9 280 (en 4 858 -> 4 853, fr 4 438 -> 4 427) ; DECISIONS L3-20, L3-22
test(index_suite_est_a_jour_et_porte_les_comptes_de_l_orchestrateur, [condition(base_donnee)]) :-   % DECISIONS L3-18 : 10 725 -> 9 296 (en 4 858) ; v4.2 : 9 280
    exiger_index(suite), nb_compilee(suite, K), assertion(K == 9280),
    nb_compilee(suite, en, KEn), assertion(KEn == 4853),
    nb_compilee(suite, fr, KFr), assertion(KFr == 4427).

test(les_trois_index_ont_les_memes_lignes, [condition(base_donnee)]) :-                  % L-15 : les clés de l'index sont identiques avant et après
    exiger_index(lot2), exiger_index(lot3), exiger_index(suite),
    findall(N-L, ix_statut(lot2, N, L, _), K2), findall(N-L, ix(lot3, N, L, _), K3), findall(N-L, ix(suite, N, L, _), Ks),
    length(K3, Nb3), length(Ks, NbS), length(K2, Nb2),
    assertion(Nb2 == 81394), assertion(Nb3 == Nb2), assertion(NbS == Nb2),
    msort(K2, S2), msort(K3, S3), msort(Ks, SS), assertion(S2 == S3), assertion(S3 == SS).

:- end_tests(prealables_index).

% ================================================================================================================================
% Groupe : C22 sur des lignes écrites à la main (ressources de la base : WordNet, WOLF, morphosémantique)
% ================================================================================================================================

% une ligne à une relation : « tête --P--> X » ; la tête N = e_1_2 a le type Tete, X = e_1_5 un nom
ligne_genitive(L, P, Tete, St, C) :-
    notation_neuve(N),
    F = et([type(v(e_1_2), Tete), nom(v(e_1_5), ['ABRAHAM']), relation(v(e_1_2), P, v(e_1_5))]),
    ligne_de(N, L, F, St, [], C).
raisons_c22(C, Rs) :- raisons_de(C, Rs0), include(est_c22, Rs0, Rs).
est_c22(R) :- nonvar(R), R = genitif_de_nom_d_action(_, _).

:- begin_tests(c22_synthetique, [condition(base_donnee), setup(charger_ressources)]).

% positifs : des têtes de la liste « ajoute » (cstar.pl, § 3 du critère), du suffixe français et de WordNet ; trois prépositions de la spécification
test(positif_tete_ajoutee_fr_trois_prepositions) :-             % § 3 : prophétie (WordNet ne la relie pas) ; P dans {de, of, 's}
    forall(member(P, [de, of, '\'s']),
           ( ligne_genitive(fr, P, 'prophétie', compilee, C0), suite_seule([C0], C),
             raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]), statut_de(C, St), assertion(St == partielle) )).
% lot 3 suite v4.2 : D6 (DECISIONS L3-19) : « du », « des » et « d' » sont des formes contractées de « de » : la perte démontrée n'y doit pas rester sans signalement
test(d6_positif_formes_contractees_du_des_d_apostrophe) :-
    forall(member(P, [du, des, 'd\'']),
           ( ligne_genitive(fr, P, 'prophétie', compilee, C0), suite_seule([C0], C),
             raisons_c22(C, Rs), assertion(P-Rs == P-[genitif_de_nom_d_action(e_1_2, e_1_5)]), statut_de(C, St), assertion(St == partielle) )).
test(d6_positif_formes_contractees_sur_partielle_et_non_prise_en_charge, [forall(member(St, [partielle, non_prise_en_charge]))]) :-
    forall(member(P, [du, des, 'd\'']),
           ( ligne_genitive(fr, P, 'prophétie', St, C0), suite_seule([C0], C),
             raisons_c22(C, Rs), assertion(P-Rs == P-[genitif_de_nom_d_action(e_1_2, e_1_5)]), statut_de(C, St1), assertion(St1 == St) )).
test(d6_negatif_tete_non_marquee_avec_une_forme_contractee) :-        % l'exclusion de C* l'emporte aussi sous « du », « des », « d' »
    forall(( member(P, [du, des, 'd\'']), member(T, [symbole, maison, groupe]) ),
           ( ligne_genitive(fr, P, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(P-T-Rs == P-T-[]), statut_de(C, St), assertion(St == compilee) )).
test(d6_limite_les_autres_prepositions_restent_hors_de_l_ensemble) :-  % les formes voisines ne sont pas des génitifs : « dans », « aux », « au », « de la » n'ont pas de raison
    forall(member(P, [dans, aux, au, 'de_la', 'd']),
           ( ligne_genitive(fr, P, 'prophétie', compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(P-Rs == P-[]) )).
% lot 3 suite v4.3 : D-2 (DECISIONS L3-23) : « d’ » et « ’s » (apostrophe typographique U+2019) sont traités comme « d' » et « 's »
test(d2_positif_apostrophe_typographique_d_et_possessif_s) :-
    forall(( member(L-P-T, [fr-'d\u2019'-'prophétie', en-'\u2019s'-prophecy, fr-'\u2019s'-'prophétie', en-'d\u2019'-prophecy]) ),
           ( ligne_genitive(L, P, T, compilee, C0), suite_seule([C0], C),
             raisons_c22(C, Rs), assertion(L-P-Rs == L-P-[genitif_de_nom_d_action(e_1_2, e_1_5)]), statut_de(C, St), assertion(St == partielle) )).
test(d2_les_deux_apostrophes_donnent_la_meme_raison_et_le_meme_statut) :-
    forall(member(P-Q, ['d\''-'d\u2019', '\'s'-'\u2019s']),
           ( ligne_genitive(fr, P, 'prophétie', compilee, C1), suite_seule([C1], R1),
             ligne_genitive(fr, Q, 'prophétie', compilee, C2), suite_seule([C2], R2),
             raisons_c22(R1, Rs1), raisons_c22(R2, Rs2), assertion(P-Q-Rs1 == P-Q-Rs2), statut_de(R1, S1), statut_de(R2, S2), assertion(S1 == S2) )).
test(d2_negatif_tete_exclue_et_autres_marques_typographiques) :-
    forall(( member(P, ['d\u2019', '\u2019s']), member(T, [symbole, maison, groupe]) ),
           ( ligne_genitive(fr, P, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(P-T-Rs == P-T-[]), statut_de(C, St), assertion(St == compilee) )),
    forall(member(P, ['\u2018s', 'd\u2018', 'd`', 's']),         % une autre apostrophe n'est pas dans la liste : la spécification ne la nomme pas
           ( ligne_genitive(fr, P, 'prophétie', compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(P-Rs == P-[]) )).
test(d2_limite_l_apostrophe_typographique_sur_partielle_et_non_prise_en_charge, [forall(member(St, [partielle, non_prise_en_charge]))]) :-
    ligne_genitive(fr, 'd\u2019', 'prophétie', St, C0), suite_seule([C0], C),
    raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]), statut_de(C, St1), assertion(St1 == St).
test(positif_tete_ajoutee_en) :-
    forall(member(T, [prophecy, banquet, repentance, cult, passion, incensation]),
           ( ligne_genitive(en, of, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]) )).
test(positif_suffixe_francais) :-                              % « lemme de plus de 5 lettres terminé par ation, ... »
    forall(member(T, [adoration, destruction, enlèvement, crucifixion]),
           ( ligne_genitive(fr, de, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs-T == [genitif_de_nom_d_action(e_1_2, e_1_5)]-T) )).
test(positif_wordnet_noun_act_en) :-                           % C1b : un sens noun.act / noun.event / noun.process
    forall(member(T, [baptism, destruction, return, flight]),
           ( ligne_genitive(en, of, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs-T == [genitif_de_nom_d_action(e_1_2, e_1_5)]-T) )).
test(positif_les_deux_sens_du_statut_partielle_et_non_prise_en_charge, [forall(member(St, [partielle, non_prise_en_charge]))]) :-   % P-7 : la raison passe aussi, le statut ne change pas
    ligne_genitive(fr, de, 'prophétie', St, C0), suite_seule([C0], C),
    raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]), statut_de(C, St1), assertion(St1 == St).

% négatifs
test(negatif_preposition_hors_de_l_ensemble) :-                 % P doit être dans {de, of, 's}
    forall(member(P, [dans, sur, avec, par, à, in, on, with, by, to, for]),
           ( ligne_genitive(fr, P, 'prophétie', compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(P-Rs == P-[]) )).
test(negatif_preposition_hors_de_l_ensemble_ne_change_pas_le_statut) :-
    ligne_genitive(en, in, prophecy, compilee, C0), suite_seule([C0], C), statut_de(C, St), assertion(St == compilee).
test(negatif_tetes_exclues_par_les_listes_fermees) :-          % CRITERE § 2 : l'exclusion l'emporte sur la base et sur le suffixe
    forall(member(L-T, [fr-symbole, fr-'tête', fr-ceinture, fr-armure, fr-maison, fr-'récit', fr-groupe, fr-partie, en-symbol, en-image, en-castle, en-house, en-story, en-head, en-group, en-part, en-model]),
           ( ligne_genitive(L, de, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(L-T-Rs == L-T-[]), statut_de(C, St), assertion(St == compilee) )).
test(negatif_tete_sans_action_ni_suffixe) :-
    forall(member(L-T, [fr-roi, fr-frère, en-king, en-brother, en-prophet]),
           ( ligne_genitive(L, de, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(L-T-Rs == L-T-[]) )).
test(negatif_tete_sans_type) :-                                 % une tête sans type n'est jamais marquée (CRITERE § 1)
    notation_neuve(N), F = et([nom(v(e_1_2), ['PAUL']), nom(v(e_1_5), ['ABRAHAM']), relation(v(e_1_2), de, v(e_1_5))]),
    ligne_de(N, fr, F, compilee, [], C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == []).
test(negatif_langue_hors_fr_en) :-                              % C* ne vaut que pour le français et l'anglais
    ligne_genitive(de, de, 'prophétie', compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == []).

% cas limites
test(limite_une_raison_par_relation_marquee_seulement) :-       % relation(N, P, X) : une raison par atome dont la tête est marquée
    notation_neuve(N),
    F = et([type(v(e_1_2), 'prophétie'), type(v(e_1_4), roi), nom(v(e_1_5), ['A']), nom(v(e_1_7), ['B']),
            relation(v(e_1_2), de, v(e_1_5)), relation(v(e_1_4), de, v(e_1_7)), relation(v(e_1_2), de, v(e_1_7))]),
    ligne_de(N, fr, F, compilee, [], C0), suite_seule([C0], C), raisons_c22(C, Rs),
    sort(Rs, S), assertion(S == [genitif_de_nom_d_action(e_1_2, e_1_5), genitif_de_nom_d_action(e_1_2, e_1_7)]).
test(limite_relation_sous_un_ou_ou_une_negation) :-             % « pour chaque atome relation(N, P, X) de Q_s » : à toute profondeur
    notation_neuve(N),
    F = et([ou([relation(v(e_1_2), de, v(e_1_5)), propriete(v(e_1_5), x)]), type(v(e_1_2), 'prophétie'), nom(v(e_1_5), ['A'])]),
    ligne_de(N, fr, F, compilee, [], C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]).
test(limite_frontiere_du_suffixe_cinq_lettres_et_six_lettres) :-   % « de plus de 5 lettres » : 'ament' (5) n'est pas marqué par le suffixe ; 'zament' (6) l'est
    ligne_genitive(fr, de, ament, compilee, C5), suite_seule([C5], Out5), raisons_c22(Out5, R5), assertion(R5 == []),
    ligne_genitive(fr, de, zament, compilee, C6), suite_seule([C6], Out6), raisons_c22(Out6, R6), assertion(R6 == [genitif_de_nom_d_action(e_1_2, e_1_5)]).
test(limite_exclusion_l_emporte_sur_le_suffixe) :-              % 'ceinture' : suffixe -ure, exclu (concret) ; 'zorbature' : suffixe, non exclu
    ligne_genitive(fr, de, ceinture, compilee, Ce), suite_seule([Ce], O1), raisons_c22(O1, R1), assertion(R1 == []),
    ligne_genitive(fr, de, zorbature, compilee, Cz), suite_seule([Cz], O2), raisons_c22(O2, R2), assertion(R2 == [genitif_de_nom_d_action(e_1_2, e_1_5)]).
test(base_calculee_par_le_moteur_un_lemme_absent_de_cstar_base) :-   % § 7 : « un lemme nouveau n'y figurerait pas » : le moteur marque 'zorbation' (fr, suffixe) sans table
    charger_cstar,
    assertion(\+ cstar_base:base_lemme(fr, zorbation, _, _, _)),
    ligne_genitive(fr, de, zorbation, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]).
test(base_calculee_gerondif_anglais_absent_de_la_table) :-       % CRITERE § 1 : lemme en -ing dont le radical est un verbe de WordNet (« whistling » : radical « whistle »)
    charger_cstar,
    assertion(\+ cstar_base:base_lemme(en, whistling, _, _, _)),
    ligne_genitive(en, of, whistling, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_5)]).
test(base_calculee_negatif_en_ing_sans_verbe) :-                  % un lemme en -ing dont le radical n'est pas un verbe n'est pas marqué
    ligne_genitive(en, of, xyzzying, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), assertion(Rs == []).
test(q_s_q_n_type_famille_inchanges) :-                          % SPEC_LOT3 § 1 : les détecteurs ne modifient jamais Q_s ni Q_n
    ligne_genitive(fr, de, 'prophétie', compilee, C0), suite_seule([C0], C),
    C0 = compilation(N, L, T, S0, Ne0, _, _, Fa0), C = compilation(N, L, T1, S1, Ne1, _, _, Fa1),
    assertion(S0 == S1), assertion(Ne0 == Ne1), assertion(T == T1), assertion(Fa0 == Fa1).
test(ligne_sans_requete_inchangee) :-
    C0 = compilation('ZZ_AUCUNE', fr, rubrique, aucune, aucune, non_prise_en_charge, [type(rubrique)], rubrique-aucune),
    suite_seule([C0], C), assertion(C == C0).
test(aucune_ligne_ne_devient_compilee) :-                        % § 4 (SPEC_LOT3) : aucune ligne ne passe de partielle à compilee
    forall(member(St, [partielle, non_prise_en_charge]),
           ( ligne_genitive(fr, dans, 'prophétie', St, C0), suite_seule([C0], C), statut_de(C, St1), assertion(St1 == St) )).
test(deterministe) :-
    ligne_genitive(fr, de, 'prophétie', compilee, C0),
    findall(C, suite_seule([C0], C), Cs), assertion(length(Cs, 1)).
test(aucun_k_iconclass_charge) :- assertion(\+ current_predicate(iconclass:n/1)).

% le différentiel des 1 152 lemmes de cstar_base.pl, de la liste « ajoute » et des listes d'exclusion contre l'oracle cstar.pl
test(differentiel_de_tous_les_lemmes_de_l_oracle_contre_le_moteur) :-
    charger_cstar,
    findall(L-T, ( member(L, [fr, en]), cstar_base:base_lemme(L, T, _, _, _) ), P1),
    findall(L-T, ( member(L, [fr, en]), cstar:ajoute(L, T, _) ), P2),
    findall(L-T, ( member(L, [fr, en]), cstar:exclu(_, L, T) ), P3),
    append([P1, P2, P3], P0), sort(P0, Paires),
    findall(L-T-Att-Obt,
            ( member(L-T, Paires), ( cstar:cstar_tete(L, T) -> Att = oui ; Att = non ),
              ligne_genitive(L, de, T, compilee, C0), suite_seule([C0], C), raisons_c22(C, Rs), ( Rs == [] -> Obt = non ; Obt = oui ),
              Att \== Obt ),
            Ecarts),
    length(Paires, Nb), assertion(Nb >= 1152),
    sans_ecart(differentiel_c22_lemmes, Ecarts).

:- end_tests(c22_synthetique).

% ================================================================================================================================
% Groupe : C23 sur des suffisantes écrites à la main (v1 § 3.1, § 4.3 : C1 à C5 ; v4 § 4.3 : C6)
% ================================================================================================================================

raisons_c23(C, Rs) :- raisons_de(C, Rs0), include(est_c23, Rs0, Rs).
est_c23(R) :- nonvar(R), R = suffisante_insatisfiable(_, _).
c23_de(F, St, C) :- notation_neuve(N), ligne_de(N, fr, F, St, [], C0), fusion_seule(C0, C).

:- begin_tests(c23_synthetique).

test(c1_meme_et_distincts_sur_la_meme_paire) :-                 % 73F223352 : meme et distincts sur une même paire
    c23_de(et([type(v(e_1_4), a), type(v(e_1_6), b), meme(v(e_1_4), v(e_1_6)), distincts(v(e_1_4), v(e_1_6))]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_4, e_1_6)]), statut_de(C, St), assertion(St == partielle).
test(c2_chaine_de_meme_fermeture) :-                            % C2 : meme(a, b), meme(b, c), distincts(a, c)
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), type(v(e_1_3), t), meme(v(e_1_1), v(e_1_2)), meme(v(e_1_2), v(e_1_3)), distincts(v(e_1_1), v(e_1_3))]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_3)]).
test(c3_nombres_differents_sur_une_classe) :-                   % C3
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), meme(v(e_1_1), v(e_1_2)), nombre(v(e_1_1), 2), nombre(v(e_1_2), 3)]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_2)]).
test(c4_dans_une_seule_alternative_d_un_ou) :-                   % C4 : la raison n'est PAS posée
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), ou([et([meme(v(e_1_1), v(e_1_2)), distincts(v(e_1_1), v(e_1_2))]), propriete(v(e_1_1), x)])]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == []).
test(c5_distincts_sans_chaine) :-                                % C5
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), type(v(e_1_3), t), meme(v(e_1_1), v(e_1_2)), distincts(v(e_1_1), v(e_1_3))]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == []).
test(c6_un_ou_ailleurs_n_empeche_pas_c23) :-                     % v4 § 3.1 et § 4.3 (C6 : 12I6 en) : les conjoints de tête suffisent
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), meme(v(e_1_1), v(e_1_2)), distincts(v(e_1_1), v(e_1_2)), ou([propriete(v(e_1_1), x), propriete(v(e_1_1), y)])]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_2)]).
test(distincts_reflexif_est_retenu) :-                            % « y compris A = B » (v1 § 3.1)
    c23_de(et([type(v(e_1_1), t), distincts(v(e_1_1), v(e_1_1))]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_1)]).
test(ordre_du_libelle_si_les_deux_ont_une_position) :-            % {X, Y} = {A, B}, dans l'ordre du libellé : le plus petit rang d'abord, quel que soit l'ordre des arguments
    c23_de(et([type(v(e_1_2), t), type(v(e_1_6), t), meme(v(e_1_6), v(e_1_2)), distincts(v(e_1_6), v(e_1_2))]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_2, e_1_6)]).
test(ordre_des_arguments_sans_position) :-                        % sinon, l'ordre des arguments de distincts
    c23_de(et([type(v(a1_e_1_6), t), type(v(a1_e_1_2), t), meme(v(a1_e_1_6), v(a1_e_1_2)), distincts(v(a1_e_1_6), v(a1_e_1_2))]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(a1_e_1_6, a1_e_1_2)]).
test(c23_negatif_deux_nombres_identiques) :-
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), meme(v(e_1_1), v(e_1_2)), nombre(v(e_1_1), 2), nombre(v(e_1_2), 2)]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == []).
test(c23_negatif_nombres_differents_sans_meme) :-
    c23_de(et([type(v(e_1_1), t), type(v(e_1_2), t), nombre(v(e_1_1), 2), nombre(v(e_1_2), 3)]), compilee, C),
    raisons_c23(C, Rs), assertion(Rs == []).
test(c23_p7_partielle_et_non_prise_en_charge_gardent_leur_statut, [forall(member(St, [partielle, non_prise_en_charge]))]) :-
    c23_de(et([type(v(e_1_4), a), type(v(e_1_6), b), meme(v(e_1_4), v(e_1_6)), distincts(v(e_1_4), v(e_1_6))]), St, C),
    raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_4, e_1_6)]), statut_de(C, St1), assertion(St1 == St).
test(c23_ne_touche_ni_q_s_ni_q_n_ni_le_type) :-
    F = et([type(v(e_1_4), a), type(v(e_1_6), b), meme(v(e_1_4), v(e_1_6)), distincts(v(e_1_4), v(e_1_6))]),
    notation_neuve(N), ligne_de(N, fr, F, compilee, [], C0), fusion_seule(C0, C),
    C0 = compilation(_, _, T0, S0, Ne0, _, _, _), C = compilation(_, _, T1, S1, Ne1, _, _, _),
    assertion(S0 == S1), assertion(Ne0 == Ne1), assertion(T0 == T1).
test(c23_la_note_recuperee_est_retiree_avec_le_statut) :-         % v1 § 2.1 pt 3 : une compilee qui reçoit une raison devient partielle et perd recuperee(_)
    F = et([type(v(e_1_4), a), type(v(e_1_6), b), meme(v(e_1_4), v(e_1_6)), distincts(v(e_1_4), v(e_1_6))]),
    notation_neuve(N), ligne_de(N, fr, F, compilee, [recuperee(r1)], C0), fusion_seule(C0, C),
    raisons_de(C, Rs), assertion(\+ memberchk(recuperee(_), Rs)).

:- end_tests(c23_synthetique).

% ================================================================================================================================
% D_M1 : l'oracle gelé (domaine_m1_v4_sans_init.pl, chargé tel quel dans son propre module), cm_v4.pl lu dans le fichier, la décision d'une paire en boîte noire
% ================================================================================================================================

charger_oracle_dm1 :-
    (   current_predicate(oracle_dm1:conditions/9) -> true
    ;   m1_dir('m1/spec_fusion_v4/contre_exemples/domaine_m1_v4_sans_init.pl', P),
        (   exists_file(P) -> true ; echec_avec_message("test_lot3_suite_spec : oracle ~w absent : le test ECHOUE~n", [P]) ),
        oracle_dm1:consult(P)
    ).
% les échecs de l'oracle (conditions/9 : 9 arguments, la lecture est la liste de phrase(Mots))
echecs_oracle(Qs, Rs, L, Ph, A, B, X, Y, E) :- charger_oracle_dm1, oracle_dm1:conditions(Qs, Rs, L, Ph, A, B, X, Y, E).
echecs_moteur(Qs, Rs, L, Ph, A, B, X, Y, E) :- fusion_apposition:echecs_d_m1(Qs, Rs, L, Ph, A, B, X, Y, E).

% decision_paire(+C, +A, +B, -Decision) : dans(G, R, Note) si une note apposition_fusionnee(G, R, _) porte sur la paire, hors si identite_hors_domaine(X, Y) la nomme, rien sinon
decision_paire(C, A, B, D) :-
    raisons_de(C, Rs),
    (   member(apposition_fusionnee(G, R, Ds), Rs), msort([G, R], S), msort([A, B], S) -> D = dans(G, R, Ds)
    ;   member(identite_hors_domaine(X, Y), Rs), msort([X, Y], S), msort([A, B], S) -> D = hors
    ;   D = rien ).

% cm_v4.pl : les appels dm1(Id, Objet, L, Qs, Mots, A, B, Attendu) des clauses cas_d_m1 et cas_nouveaux ; les attendus y sont écrits AVANT l'exécution de l'oracle
cm_chemin(P) :- m1_dir('m1/spec_fusion_v4/contre_exemples/cm_v4.pl', P).
cm_cas(Cas) :-
    cm_chemin(P),
    (   exists_file(P) -> true ; echec_avec_message("test_lot3_suite_spec : oracle ~w absent : le test ECHOUE~n", [P]) ),
    setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_termes_cm(S, Ts), close(S)),
    findall(c(Id, L, Qs, Ms, A, B, Att), ( member((H :- Corps), Ts), memberchk(H, [cas_d_m1, cas_nouveaux]), appel_dm1(Corps, dm1(Id, _, L, Qs, Ms, A, B, Att)) ), Cas).
lire_termes_cm(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire_termes_cm(S, Ts1) ).
appel_dm1((A, B), X) :- !, ( appel_dm1(A, X) ; appel_dm1(B, X) ).
appel_dm1(G, G) :- compound(G), functor(G, dm1, 8).

% les cinq mots du lecteur d'une phrase : conversion m/p/pl -> mot/9 pour l'oracle (même conversion que pose_lecture)
:- begin_tests(d_m1_contre_exemples, [condition(base_donnee)]).

test(cm_v4_contient_les_dix_huit_formes_de_domaine, [setup(charger_oracle_dm1)]) :-       % a1 à a8, n1, n1b, n2 à n6 (cm_v4.pl : « les 18 vérifications » dont 3 au comparateur : 15 ici)
    cm_cas(Cas), length(Cas, K), assertion(K == 15),
    findall(Id, member(c(Id, _, _, _, _, _, _), Cas), Ids),
    assertion(Ids == [a1, a2, a3, a4, a5, a6, a7, a8, n1, n1b, n2, n3, n4, n5, n6]).
test(cm_v4_les_attendus_du_fichier_contre_la_decision_de_la_paire_en_boite_noire, [setup(charger_ressources)]) :-
    cm_cas(Cas),
    findall(Id-Att-D,
            ( member(c(Id, L, Qs, Ms, A, B, Att), Cas),
              ligne_lue(L, Ms, Qs, compilee, [], C0), fusion_seule(C0, C),
              decision_paire(C, A, B, D0), ( D0 = dans(_, _, _) -> D = dans ; D = D0 ), D \== Att ),
            Ecarts),
    sans_ecart(cm_v4_boite_noire, Ecarts).
test(cm_v4_l_engin_et_l_oracle_donnent_les_memes_conditions, [setup(charger_oracle_dm1)]) :-    % différentiel exact : la liste des conditions en échec
    cm_cas(Cas),
    findall(Id-Oracle-Moteur,
            ( member(c(Id, L, Qs, Ms, A, B, _), Cas), lecture_de(Ms, Ph),
              echecs_oracle(Qs, [], L, Ph, A, B, _, _, Oracle), echecs_moteur(Qs, [], L, Ph, A, B, _, _, Moteur), Oracle \== Moteur ),
            Ecarts),
    sans_ecart(cm_v4_conditions, Ecarts).
test(cm_v4_les_conditions_nommees_par_la_specification, [setup(charger_ressources)]) :-       % SPEC v4.1 § 4.2 : N30, N31, N32, N39, N41, N42, N43, N44
    cm_cas(Cas),
    forall(member(Id-Conds, [a1-[m12_genitif_ponctue], a4-[m14_etre], a5-[m11_nom_entre], n1-[m13_suite, m16_enumeration], n3-[m13_suite, m16_enumeration],
                             n4-[m17_frontiere], n5-[m18_complement_contigu], n6-[m17_frontiere]]),
           (   memberchk(c(Id, L, Qs, Ms, A, B, _), Cas), lecture_de(Ms, Ph), echecs_moteur(Qs, [], L, Ph, A, B, _, _, E),
               forall(member(Cd, Conds), assertion(Id-Cd-memberchk(Cd, E) == Id-Cd-memberchk(Cd, E))),
               forall(member(Cd, Conds), ( memberchk(Cd, E) -> true ; echec_avec_message("~w : condition ~w absente de ~q~n", [Id, Cd, E]) )) )).
test(n40_virgule_apres_l_ange_seule_m16_et_la_paire_roi_achaz_reste_dans, [setup(charger_ressources)]) :-       % N40 (contre_exemples/n40.out)
    Ms = [m(1,'Marie','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,'l\'','DET',4,det), m(4,ange,'NOUN',1,appos), m(5,',','PUNCT',8,punct), m(6,et,'CCONJ',8,cc),
          m(7,le,'DET',8,det), m(8,roi,'NOUN',1,conj), m(9,'Achaz','PROPN',8,appos)],
    Qs = et([nom(v(e_1_1),['MARIE']), type(v(e_1_4),ange), type(v(e_1_8),roi), nom(v(e_1_9),['ACHAZ']), meme(v(e_1_1),v(e_1_4)), meme(v(e_1_8),v(e_1_9))]),
    lecture_de(Ms, Ph),
    echecs_moteur(Qs, [], fr, Ph, e_1_1, e_1_4, _, _, E1), assertion(E1 == [m16_enumeration]),
    echecs_moteur(Qs, [], fr, Ph, e_1_8, e_1_9, _, _, E2), assertion(E2 == []),
    ligne_lue(fr, Ms, Qs, compilee, [], C0), fusion_seule(C0, C),
    decision_paire(C, e_1_1, e_1_4, D1), assertion(D1 == hors),
    decision_paire(C, e_1_8, e_1_9, D2), assertion(D2 = dans(e_1_8, e_1_9, _)).

:- end_tests(d_m1_contre_exemples).

% ================================================================================================================================
% Les formes synthétiques de la spécification (v1 § 4.1, § 4.2 : P7 à P9, N7 à N17), lectures écrites à la main
% ================================================================================================================================

% cas_synth(Id, Langue, Qs, Mots, A, B, Attendu, ConditionsNommees)
cas_synth(p7, fr,
    et([type(v(e_1_2),roi), nom(v(e_1_3),['WENCESLAS']), nom(v(e_1_5),['GERMANIE']), relation(v(e_1_3),de,v(e_1_5)), meme(v(e_1_2),v(e_1_3))]),
    [m(1,le,'DET',2,det), m(2,roi,'NOUN',0,root), m(3,'Wenceslas','PROPN',2,appos), m(4,de,'ADP',5,case), m(5,'Germanie','PROPN',3,nmod)],
    e_1_2, e_1_3, dans, []).                                       % P7 : « le roi Wenceslas de Germanie » : un nmod génitif de J est admis par m8
cas_synth(p8, fr,
    et([nom(v(e_1_1),['LADON']), type(v(e_1_4),dragon), type(v(e_1_8),arbre), evenement(v(v_1_6),garder), role(v(v_1_6),agent,v(e_1_4)), role(v(v_1_6),patient,v(e_1_8)), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Ladon','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,dragon,'NOUN',1,appos), m(5,qui,'PRON',6,nsubj), m(6,gardait,'VERB',4,'acl:relcl'),
     m(7,'l\'','DET',8,det), m(8,arbre,'NOUN',6,obj)],
    e_1_1, e_1_4, dans, []).                                       % P8 : « Ladon, le dragon qui gardait l'arbre » : une relative sur J est admise
cas_synth(n7, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),corde), type(v(e_1_6),cou), relation(v(e_1_4),au,v(e_1_6)), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,une,'DET',4,det), m(4,corde,'NOUN',1,appos), m(5,au,'ADP',6,case), m(6,cou,'NOUN',4,compound)],
    e_1_1, e_1_4, hors, [m8_second_terme]).                        % N7 : « une corde au cou » : cou en compound de corde, avec au en case (CE-4)
cas_synth(n8, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),corde), type(v(e_1_7),cou), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,une,'DET',4,det), m(4,corde,'NOUN',1,appos), m(5,autour,'ADV',7,case), m(6,du,'ADP',7,case), m(7,cou,'NOUN',4,compound)],
    e_1_1, e_1_4, hors, [m8_second_terme]).                        % N8 : « autour du cou »
cas_synth(n9, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),main), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,les,'DET',4,det), m(4,mains,'NOUN',1,appos), p(5,liées,'ADJ',4,amod)],
    e_1_1, e_1_4, hors, [m8_second_terme]).                        % N9 : « Pierre, les mains liées » : un participe en amod
cas_synth(n10a, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_3),saint), meme(v(e_1_1),v(e_1_3))]),
    [m(1,'Pierre','PROPN',0,root), m(2,'(','PUNCT',3,punct), m(3,saint,'NOUN',1,appos), m(4,')','PUNCT',3,punct)],
    e_1_1, e_1_3, hors, [m7_entre]).                               % N10 : « ( » entre les termes (m7 (b))
cas_synth(n10b, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),saint), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',1,punct), m(3,le,'DET',2,det), m(4,saint,'NOUN',1,appos)],
    e_1_1, e_1_4, hors, [m7_entre]).                               % N10 : un mot qui dépend d'une « , » placée entre les termes (m7 (c))
cas_synth(n11, fr,
    et([nom(v(e_1_1),['PIERRE']), nom(v(e_1_3),['CHRIST']), type(v(e_1_5),saint), relation(v(e_1_1),de,v(e_1_3)), meme(v(e_1_1),v(e_1_5))]),
    [m(1,'Pierre','PROPN',0,root), m(2,du,'DET',3,det), m(3,'Christ','PROPN',1,nmod), m(4,',','PUNCT',5,punct), m(5,saint,'NOUN',1,appos)],
    e_1_1, e_1_5, hors, [m7_entre]).                               % N11 : un mot de la liste génitive (« du ») entre les termes (m7 (d))
cas_synth(n12, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),saint), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',4,nsubj), m(2,est,'AUX',4,cop), m(3,un,'DET',4,det), m(4,saint,'NOUN',0,root)],
    e_1_1, e_1_4, hors, [m6_apposition]).                          % N12 : la copule (« Pierre est un saint »), le nom propre dans le rôle du sujet
cas_synth(n13, fr,
    et([nom(v(a1_e_1_1),['PIERRE']), type(v(a1_e_1_4),saint), meme(v(a1_e_1_1),v(a1_e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos)],
    a1_e_1_1, a1_e_1_4, hors, [m1_positions]).                     % N13 : variables d'aspect (a1_e_1_2) : X et Y dans l'ordre des arguments
cas_synth(n14, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),saint), type(v(e_1_7),apôtre), meme(v(e_1_1),v(e_1_4)), meme(v(e_1_4),v(e_1_7))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos), m(5,',','PUNCT',7,punct), m(6,le,'DET',7,det), m(7,apôtre,'NOUN',4,appos)],
    e_1_1, e_1_4, hors, [m2_unicite]).                             % N14 : une chaîne meme(a, b), meme(b, c)
cas_synth(n15, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),saint), meme(v(e_1_1),v(e_1_4)), ou([propriete(v(e_1_1),x), propriete(v(e_1_1),y)])]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos)],
    e_1_1, e_1_4, hors, [m3_conjonctive]).                         % N15 : un ou dans Q_s
cas_synth(n16, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_1),apôtre), type(v(e_1_4),saint), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos)],
    e_1_1, e_1_4, hors, [m4_sortes]).                              % N16 : le côté N porte aussi un type
cas_synth(n17, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),saint), relation(v(e_1_4),de,v(e_1_1)), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos)],
    e_1_1, e_1_4, hors, [m5_compatibles]).                         % N17 : relation(X, de, Y) en plus du meme
cas_synth(n29, fr,
    et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),roi), meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,roi,'NOUN',1,appos)],
    e_1_1, e_1_4, dans, []).                                       % (témoin de N29 : sans gerondif_reecrit la paire est dans le domaine)

% ---- P1 (71K421 fr) : la Q_s, la note, la Nec et la famille exactes de v1 § 2.3
q_p1_avant(et([type(v(e_1_2),roi), nom(v(e_1_3),['SALMANASAR']), nom(v(e_1_5),['SAMARIE']), evenement(v(v_1_4),assiéger),
               role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_5)), meme(v(e_1_2),v(e_1_3)), distincts(v(e_1_3),v(e_1_5))])).
q_p1_apres(et([type(v(e_1_2),roi), nom(v(e_1_2),['SALMANASAR']), nom(v(e_1_5),['SAMARIE']), evenement(v(v_1_4),assiéger),
               role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_5)), distincts(v(e_1_2),v(e_1_5))])).
mots_p1([m(1,le,'DET',2,det), m(2,roi,'NOUN',4,nsubj), m(3,'Salmanasar','PROPN',2,appos), m(4,assiège,'VERB',0,root), m(5,'Samarie','PROPN',4,obj)]).
nec_p1(requete('ZZP1', et([type(v(e_1_2),roi), nom(v(e_1_3),['SALMANASAR']), nom(v(e_1_5),['SAMARIE'])]))).
ligne_p1(St, Rs, C) :-
    notation_neuve(N), mots_p1(Ms), pose_lecture(N, fr, Ms), q_p1_avant(F), nec_p1(requete(_, Fn)),
    C = compilation(N, fr, scene, requete(N, F), requete(N, Fn), St, Rs, scene/1/[[distincts,evenement,meme,nom,role,type]]).


:- begin_tests(fusion_synthetique, [condition(base_donnee), setup(charger_ressources)]).

% ---- les formes synthétiques : dans / hors, l'engin contre l'oracle, les conditions nommées par la spécification, Q_s et Q_n
test(les_formes_synthetiques_decision_en_boite_noire) :-
    findall(Id-Att-D,
            ( cas_synth(Id, L, Qs, Ms, A, B, Att, _), ligne_lue(L, Ms, Qs, compilee, [], C0), fusion_seule(C0, C),
              decision_paire(C, A, B, D0), ( D0 = dans(_, _, _) -> D = dans ; D = D0 ), D \== Att ),
            Ecarts),
    sans_ecart(formes_synthetiques, Ecarts).
test(les_formes_synthetiques_l_engin_egale_l_oracle, [setup(charger_oracle_dm1)]) :-
    findall(Id-Oracle-Moteur,
            ( cas_synth(Id, L, Qs, Ms, A, B, _, _), lecture_de(Ms, Ph),
              echecs_oracle(Qs, [], L, Ph, A, B, _, _, Oracle), echecs_moteur(Qs, [], L, Ph, A, B, _, _, Moteur), Oracle \== Moteur ),
            Ecarts),
    sans_ecart(formes_synthetiques_conditions, Ecarts).
test(les_formes_synthetiques_les_conditions_nommees_par_la_specification) :-
    findall(Id-Cd-E,
            ( cas_synth(Id, L, Qs, Ms, A, B, _, Conds), lecture_de(Ms, Ph), echecs_moteur(Qs, [], L, Ph, A, B, _, _, E), member(Cd, Conds), \+ memberchk(Cd, E) ),
            Ecarts),
    sans_ecart(formes_synthetiques_conditions_nommees, Ecarts).
test(les_formes_dans_le_domaine_ont_une_liste_d_echecs_vide) :-
    findall(Id-E, ( cas_synth(Id, L, Qs, Ms, A, B, dans, _), lecture_de(Ms, Ph), echecs_moteur(Qs, [], L, Ph, A, B, _, _, E), E \== [] ), Ecarts),
    sans_ecart(formes_dans, Ecarts).
test(les_negatifs_gardent_q_s_et_q_n_sans_note_et_la_raison_nomme_la_paire) :-       % § 4.2 : Q_s et Nec identiques, aucune note, identite_hors_domaine(X, Y), la ligne devient partielle
    findall(Id-Pb,
            ( cas_synth(Id, L, Qs, Ms, A, B, hors, _), ligne_lue(L, Ms, Qs, compilee, [], C0), fusion_seule(C0, C),
              C0 = compilation(_, _, _, S0, Ne0, _, _, _), C = compilation(_, _, _, S1, Ne1, St1, Rs1, _),
              (   S0 \== S1 -> Pb = q_s_changee
              ;   Ne0 \== Ne1 -> Pb = q_n_changee
              ;   notes_fusion(Rs1, [_|_]) -> Pb = note_posee
              ;   St1 \== partielle -> Pb = statut(St1)
              ;   decision_paire(C, A, B, D), D \== hors -> Pb = raison_absente(D)
              ) ),
            Ecarts),
    sans_ecart(negatifs_synthetiques, Ecarts).
test(n18_les_statuts_partielle_et_non_prise_en_charge_recoivent_la_raison_sans_changer_de_statut) :-       % P-7
    cas_synth(n9, L, Qs, Ms, A, B, hors, _),
    forall(member(St, [partielle, non_prise_en_charge]),
           ( ligne_lue(L, Ms, Qs, St, [], C0), fusion_seule(C0, C), statut_de(C, St1), assertion(St1 == St),
             decision_paire(C, A, B, D), assertion(D == hors),
             C0 = compilation(_, _, _, S0, _, _, _, _), C = compilation(_, _, _, S1, _, _, _, _), assertion(S0 == S1) )).
test(n29_une_ligne_qui_porte_gerondif_reecrit_est_hors_du_domaine) :-       % m0
    cas_synth(n29, L, Qs, Ms, A, B, dans, _),
    ligne_lue(L, Ms, Qs, compilee, [gerondif_reecrit(x, y)], C0), fusion_seule(C0, C),
    decision_paire(C, A, B, D), assertion(D == hors),
    raisons_de(C, Rs), assertion(notes_fusion(Rs, [])).
test(m9_une_langue_hors_fr_en_est_hors_du_domaine) :-
    cas_synth(n29, _, Qs, Ms, A, B, dans, _),
    ligne_lue(de, Ms, Qs, compilee, [], C0), fusion_seule(C0, C), decision_paire(C, A, B, D), assertion(D == hors).
test(la_lecture_absente_est_hors_du_domaine) :-                          % « une condition qui ne peut pas s'établir est fausse »
    cas_synth(n29, L, Qs, _, A, B, dans, _),
    notation_neuve(N), ligne_de(N, L, Qs, compilee, [], C0), fusion_seule(C0, C),
    decision_paire(C, A, B, D), assertion(D == hors), statut_de(C, St), assertion(St == partielle).

test(p1_71k421_la_q_s_la_note_la_nec_la_famille_et_le_statut) :-
    ligne_p1(compilee, [], C0), fusion_seule(C0, C),
    C = compilation(_, _, T, requete(_, F), requete(_, Fn), St, Rs, Fa),
    q_p1_apres(Att), assertion(F == Att),
    nec_p1(requete(_, FnAtt)), assertion(Fn == FnAtt),
    assertion(Rs == [apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['SALMANASAR']), distincts(v(e_1_3),v(e_1_5))])]),
    assertion(St == compilee),                                           % la note ne rend jamais la ligne partielle
    assertion(T == scene), assertion(Fa == scene/1/[[distincts,evenement,nom,role,type]]).
test(p1_une_note_n_est_pas_une_raison_les_raisons_nouvelles_en_sont) :-    % v1 § 2.4
    assertion(analyse_corrigee:note(apposition_fusionnee(a, b, []))),
    forall(member(R, [identite_hors_domaine(a, b), suffisante_insatisfiable(a, b), genitif_de_nom_d_action(a, b), renforcement_non_inscrit(variantes_virgule)]),
           assertion(\+ analyse_corrigee:note(R))).
test(p1_statuts_partielle_et_non_prise_en_charge_sont_fusionnes_sans_changer_de_statut, [forall(member(St, [partielle, non_prise_en_charge]))]) :-       % § 2.1 pt 4 : « quel que soit le statut »
    ligne_p1(St, [aspect_non_lie_a_la_personne], C0), fusion_seule(C0, C),
    C = compilation(_, _, _, requete(_, F), _, St1, Rs, _), q_p1_apres(Att), assertion(F == Att), assertion(St1 == St),
    assertion(Rs = [aspect_non_lie_a_la_personne, apposition_fusionnee(e_1_2, e_1_3, _)]).
test(p1_q_n_type_ne_changent_pas_et_la_fusion_ne_retire_aucune_raison_d_avant) :-
    ligne_p1(partielle, [divergence_des_langues, non_lie([v(e_1_3)])], C0), fusion_seule(C0, C),
    C0 = compilation(N, L, T, _, Ne, _, Rs0, _), C = compilation(N, L, T1, _, Ne1, _, Rs1, _),
    assertion(T == T1), assertion(Ne == Ne1), assertion(append(Rs0, [_], Rs1)).
test(p1_la_fusion_est_idempotente) :-                                  % L-4
    ligne_p1(compilee, [], C0), fusion_seule(C0, C1), fusion_seule(C1, C2), assertion(C1 == C2).
test(p1_recuperee_retiree_seulement_si_une_raison_bloquante_arrive) :-     % v1 § 2.1 pt 3
    ligne_p1(compilee, [recuperee(r1)], C0), fusion_seule(C0, C), raisons_de(C, Rs), assertion(memberchk(recuperee(r1), Rs)), statut_de(C, St), assertion(St == compilee).

% ---- P2 (73F21461 en) : « Rhoda, the maidservant, recognizes Peter » : un role et un distincts reportés
test(p2_73f21461_la_q_s_et_la_note_exactes) :-
    Ms = [m(1,'Rhoda','PROPN',6,nsubj), m(2,',','PUNCT',4,punct), m(3,the,'DET',4,det), m(4,maidservant,'NOUN',1,appos), m(5,',','PUNCT',4,punct), m(6,recognizes,'VERB',0,root), m(7,'Peter','PROPN',6,obj)],
    Avant = et([type(v(e_1_4),maidservant), nom(v(e_1_1),['RHODA']), nom(v(e_1_7),['PETER']), evenement(v(v_1_6),recognize), role(v(v_1_6),agent,v(e_1_1)),
                role(v(v_1_6),patient,v(e_1_7)), meme(v(e_1_1),v(e_1_4)), distincts(v(e_1_1),v(e_1_7))]),
    Apres = et([type(v(e_1_4),maidservant), nom(v(e_1_4),['RHODA']), nom(v(e_1_7),['PETER']), evenement(v(v_1_6),recognize), role(v(v_1_6),agent,v(e_1_4)),
                role(v(v_1_6),patient,v(e_1_7)), distincts(v(e_1_4),v(e_1_7))]),
    ligne_lue(en, Ms, Avant, compilee, [], C0), fusion_seule(C0, C),
    C = compilation(_, _, _, requete(_, F), _, St, Rs, _),
    assertion(F == Apres), assertion(St == compilee),
    assertion(Rs == [apposition_fusionnee(e_1_4, e_1_1, [nom(v(e_1_1),['RHODA']), role(v(v_1_6),agent,v(e_1_1)), distincts(v(e_1_1),v(e_1_7))])]).

% ---- P9 : deux paires disjointes : deux notes ; la même Q_s quel que soit l'ordre des meme ; les notes lisent Q0 (v4.1 § 2.9 (a))
mots_deux_paires([m(1,le,'DET',2,det), m(2,roi,'NOUN',4,nsubj), m(3,'David','PROPN',2,appos), m(4,voit,'VERB',0,root), m(5,la,'DET',6,det), m(6,reine,'NOUN',4,obj), m(7,'Esther','PROPN',6,appos)]).
q_deux_paires(Ordre, Q) :-
    Base = [type(v(e_1_2),roi), nom(v(e_1_3),['DAVID']), evenement(v(v_1_4),voir), type(v(e_1_6),reine), nom(v(e_1_7),['ESTHER']),
            role(v(v_1_4),agent,v(e_1_3)), role(v(v_1_4),patient,v(e_1_7)), distincts(v(e_1_3),v(e_1_7))],
    ( Ordre == direct -> Ms = [meme(v(e_1_2),v(e_1_3)), meme(v(e_1_6),v(e_1_7))] ; Ms = [meme(v(e_1_6),v(e_1_7)), meme(v(e_1_2),v(e_1_3))] ),
    append(Base, Ms, As), Q = et(As).
test(p9_deux_paires_disjointes_deux_notes_et_q_s_independante_de_l_ordre) :-
    mots_deux_paires(Ms),
    q_deux_paires(direct, Qd), q_deux_paires(inverse, Qi),
    ligne_lue(fr, Ms, Qd, compilee, [], Cd0), fusion_seule(Cd0, Cd),
    ligne_lue(fr, Ms, Qi, compilee, [], Ci0), fusion_seule(Ci0, Ci),
    Cd = compilation(_, _, _, requete(_, Fd), _, Std, Rd, _), Ci = compilation(_, _, _, requete(_, Fi), _, _, Ri, _),
    Att = et([type(v(e_1_2),roi), nom(v(e_1_2),['DAVID']), evenement(v(v_1_4),voir), type(v(e_1_6),reine), nom(v(e_1_6),['ESTHER']),
              role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_6)), distincts(v(e_1_2),v(e_1_6))]),
    assertion(Fd == Att), assertion(Fi == Att), assertion(Std == compilee),
    % les notes : sur Q0, dans l'ordre des meme de Q0 ; indépendantes de l'ordre en tant qu'ensemble (v4.1 § 2.9 (a))
    N1 = apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['DAVID']), role(v(v_1_4),agent,v(e_1_3)), distincts(v(e_1_3),v(e_1_7))]),
    N2 = apposition_fusionnee(e_1_6, e_1_7, [nom(v(e_1_7),['ESTHER']), role(v(v_1_4),patient,v(e_1_7)), distincts(v(e_1_3),v(e_1_7))]),
    assertion(Rd == [N1, N2]), assertion(Ri == [N2, N1]),
    msort(Rd, Sd), msort(Ri, Si), assertion(Sd == Si).
test(p9_la_fusion_d_une_ligne_a_deux_paires_est_idempotente) :-
    mots_deux_paires(Ms), q_deux_paires(direct, Qd), ligne_lue(fr, Ms, Qd, compilee, [], C0), fusion_seule(C0, C1), fusion_seule(C1, C2), assertion(C1 == C2).
test(la_fusion_dedoublonne_un_conjoint_identique_du_meme_et) :-          % v1 § 2.2 pt 5 : A ∧ A ≡ A, le premier est gardé
    Ms = [m(1,le,'DET',2,det), m(2,roi,'NOUN',4,nsubj), m(3,'David','PROPN',2,appos), m(4,voit,'VERB',0,root), m(5,'Esther','PROPN',4,obj)],
    Q = et([type(v(e_1_2),roi), nom(v(e_1_3),['DAVID']), nom(v(e_1_5),['ESTHER']), evenement(v(v_1_4),voir), role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),agent,v(e_1_3)),
            role(v(v_1_4),patient,v(e_1_5)), meme(v(e_1_2),v(e_1_3))]),
    ligne_lue(fr, Ms, Q, compilee, [], C0), fusion_seule(C0, C),
    C = compilation(_, _, _, requete(_, F), _, _, _, _),
    assertion(F == et([type(v(e_1_2),roi), nom(v(e_1_2),['DAVID']), nom(v(e_1_5),['ESTHER']), evenement(v(v_1_4),voir), role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_5))])).
test(la_fusion_conserve_l_imbrication_des_et) :-                        % v1 § 2.2 pt 6 : 417 lignes ont des et imbriqués
    Ms = [m(1,le,'DET',2,det), m(2,roi,'NOUN',4,nsubj), m(3,'David','PROPN',2,appos), m(4,voit,'VERB',0,root), m(5,'Esther','PROPN',4,obj)],
    Q = et([type(v(e_1_2),roi), et([nom(v(e_1_3),['DAVID']), nom(v(e_1_3),['DAVID']), propriete(v(e_1_3),sage)]), nom(v(e_1_5),['ESTHER']), evenement(v(v_1_4),voir),
            role(v(v_1_4),agent,v(e_1_3)), meme(v(e_1_2),v(e_1_3))]),
    ligne_lue(fr, Ms, Q, compilee, [], C0), fusion_seule(C0, C), C = compilation(_, _, _, requete(_, F), _, _, _, _),
    assertion(F == et([type(v(e_1_2),roi), et([nom(v(e_1_2),['DAVID']), propriete(v(e_1_2),sage)]), nom(v(e_1_5),['ESTHER']), evenement(v(v_1_4),voir), role(v(v_1_4),agent,v(e_1_2))])).
test(n1_ligne_mixte_une_paire_fusionnee_une_paire_hors_du_domaine) :-         % v4.1 § 2.9 (b) : paire par paire ; la ligne est partielle
    cm_cas(Cas), memberchk(c(n1, L, Qs, Ms, _, _, _), Cas),
    ligne_lue(L, Ms, Qs, compilee, [], C0), fusion_seule(C0, C),
    decision_paire(C, e_1_1, e_1_4, D1), assertion(D1 == hors),
    decision_paire(C, e_1_7, e_1_8, D2), assertion(D2 = dans(e_1_7, e_1_8, _)),
    statut_de(C, St), assertion(St == partielle),
    qs_de(C, F), F \== Qs, atomes_de(F, As), assertion(memberchk(meme(v(e_1_1), v(e_1_4)), As)),     % la paire hors garde son meme
    assertion(\+ memberchk(meme(v(e_1_7), v(e_1_8)), As)).
test(k10_une_erreur_de_d_m1_rend_la_ligne_partielle_sans_fusion_et_q_s_inchangee) :-    % v4.1 § 2.1 : detecteur_en_erreur(d_m1, _) ; un rang non entier dans la lecture fait lever D_M1
    cas_synth(p7, L, Qs, Ms0, _, _, _, _),
    notation_neuve(N), lecture_de(Ms0, [phrase(Mots0)]), Mots0 = [Premier|Reste], Premier = mot(_, F1, Lm, U, Tr, H, D, Db, Fi),
    Mots = [mot(un_rang_faux, F1, Lm, U, Tr, H, D, Db, Fi)|Reste],
    retractall(libelles_lus:partie(N, L, _, _, _, _, _)), assertz(libelles_lus:partie(N, L, 1, propre, 'texte', [], [phrase(Mots)])),
    ligne_de(N, L, Qs, compilee, [], C0), fusion_seule(C0, C),
    C = compilation(_, _, _, requete(_, F), _, St, Rs, _), assertion(F == Qs), assertion(St == partielle),
    assertion(notes_fusion(Rs, [])),
    assertion(( member(R, Rs), nonvar(R), ( R = detecteur_en_erreur(d_m1, _) ; R = detecteur_en_echec(d_m1) ) )).
test(k10_rejouer_la_fusion_sur_une_ligne_en_erreur_de_d_m1_ne_change_rien) :-       % L-4 (K-10) : l'idempotence au niveau de la compilation, sur la ligne qui porte l'erreur
    cas_synth(p7, L, Qs, Ms0, _, _, _, _),
    notation_neuve(N), lecture_de(Ms0, [phrase(Mots0)]), Mots0 = [mot(_, F1, Lm, U, Tr, H, D, Db, Fi)|Reste],
    retractall(libelles_lus:partie(N, L, _, _, _, _, _)),
    assertz(libelles_lus:partie(N, L, 1, propre, 'texte', [], [phrase([mot(un_rang_faux, F1, Lm, U, Tr, H, D, Db, Fi)|Reste])])),
    ligne_de(N, L, Qs, compilee, [], C0), fusion_seule(C0, C1), fusion_seule(C1, C2), assertion(C1 == C2),
    qs_de(C2, F), assertion(F == Qs).

% lot 3 suite v4.2 : K-10 (DECISIONS L3-21 pt 1) : la règle vaut quel que soit le statut : aucune fusion sur une ligne qui porte déjà une erreur detecteur_en_*(d_m1). L'état « compilee + erreur
% de détecteur » est incohérent : le moteur le refuse (exception) ou rend une ligne qui n'est plus compilee ; il ne fusionne jamais.
erreur_d_m1(detecteur_en_echec(d_m1)).
erreur_d_m1(detecteur_en_erreur(d_m1, erreur_d_essai)).
fusion_refusee_ou_sans_fusion(C0, Issue) :-
    (   catch(fusion_seule(C0, C), error(_, _), fail) -> Issue = rendue(C) ; Issue = refus_par_exception ).
test(k10_aucune_fusion_sur_une_ligne_qui_porte_deja_une_erreur_de_d_m1_quel_que_soit_le_statut) :-
    forall(( member(St, [compilee, partielle, non_prise_en_charge]), erreur_d_m1(E) ),
           ( ligne_p1(St, [E], C0), fusion_refusee_ou_sans_fusion(C0, Issue),
             ( Issue = rendue(Cx) -> Cx = compilation(_, _, _, _, _, Sx, _, _), msg("K-10 : ~w + ~w : ligne rendue, statut ~w~n", [St, E, Sx]) ; msg("K-10 : ~w + ~w : refus par exception~n", [St, E]) ),
             (   Issue = rendue(C)
             ->  C = compilation(_, _, _, requete(_, F), _, St1, Rs, _), q_p1_avant(Av),
                 assertion(St-E-F == St-E-Av), assertion(notes_fusion(Rs, [])), assertion(memberchk(E, Rs)),
                 (   St == compilee -> assertion(St1 \== compilee), assertion(St1 == partielle) ; assertion(St1 == St) )
             ;   true ),
             % lot 3 suite v4.3 : L3-24 pt 4 : l'exception n'est plus acceptée ; le comportement est « non fusionnée, partielle, comptée »
             assertion(Issue = rendue(_)) )).
test(k10_v43_une_compilee_en_erreur_d_m1_est_non_fusionnee_partielle_et_comptee) :-       % DECISIONS L3-24 pt 4, L3-23 R2
    forall(erreur_d_m1(E),
           ( ligne_p1(compilee, [E], C0), q_p1_avant(Av),
             fusion_apposition:retrogradees_a_l_entree([C0], Rg), C0 = compilation(N0, L0, _, _, _, _, _, _), assertion(Rg == [N0-L0]),          % comptée
             avec_stderr(fusion_seule(C0, C), Err),                                                                                           % dite sur la sortie d'erreur
             C = compilation(_, _, _, requete(_, F), _, St, Rs, _),
             assertion(F == Av), assertion(St == partielle), assertion(notes_fusion(Rs, [])), assertion(memberchk(E, Rs)),
             assertion(sub_string(Err, _, _, _, "1 ligne(s)")), assertion(sub_string(Err, _, _, _, "K-10")) )).
test(k10_v43_partielle_et_non_prise_en_charge_en_erreur_d_m1_ne_sont_pas_comptees) :-
    forall(( member(St0, [partielle, non_prise_en_charge]), erreur_d_m1(E) ),
           ( ligne_p1(St0, [E], C0), fusion_apposition:retrogradees_a_l_entree([C0], Rg), assertion(Rg == []),
             avec_stderr(fusion_seule(C0, C), Err), assertion(Err == ""), C = compilation(_, _, _, _, _, St, _, _), assertion(St == St0) )).

% lot 3 suite v4.3 : R1 (DECISIONS L3-23) : « une ligne compilee ne porte que des notes ». À l'entrée de la fusion, une compilee qui porte toute autre raison devient partielle, et la rétrogradation
% est comptée (R2) et dite sur la sortie d'erreur, jamais en silence.
% les notes : lemme_corrige/3, gerondif_non_reecrit/1, limite_necessaire/1, recuperee/1, apposition_fusionnee/3 (ne sont pas des raisons)
note_de_test(limite_necessaire(alternative_de_portee_incertaine)).
note_de_test(recuperee(l11s)).
note_de_test(gerondif_non_reecrit(perte([in]))).
raison_non_note(detecteur_en_erreur(c22, essai)).
raison_non_note(detecteur_en_echec(c23)).
raison_non_note(genitif_de_nom_d_action(e_1_2, e_1_5)).
raison_non_note(relation_generalisee(in, lieu)).
raison_non_note(divergence_des_langues_apres_fusion).
raison_non_note(non_lie([v(e_1_2)])).
raison_non_note(preposition_introuvable(lieu)).
test(r1_positif_une_compilee_qui_ne_porte_que_des_notes_reste_compilee_et_n_est_pas_comptee) :-
    forall(note_de_test(Nt),
           ( ligne_p1(compilee, [Nt], C0), fusion_apposition:retrogradees_a_l_entree([C0], Rg), assertion(Rg == []),
             avec_stderr(fusion_seule(C0, C), Err), assertion(Err == ""),
             C = compilation(_, _, _, _, _, St, Rs, _), assertion(Nt-St == Nt-compilee), assertion(memberchk(Nt, Rs)) )).
test(r1_negatif_une_compilee_qui_porte_une_autre_raison_devient_partielle_et_la_raison_reste) :-
    forall(raison_non_note(R),
           ( ligne_p1(compilee, [R], C0), C0 = compilation(N0, L0, _, _, _, _, _, _),
             fusion_apposition:retrogradees_a_l_entree([C0], Rg), assertion(R-Rg == R-[N0-L0]),
             avec_stderr(fusion_seule(C0, C), Err), assertion(sub_string(Err, _, _, _, "retrograd")),
             C = compilation(_, _, _, _, _, St, Rs, _), assertion(R-St == R-partielle), assertion(memberchk(R, Rs)) )).
test(r1_limite_une_note_et_une_raison_ensemble_la_ligne_devient_partielle_sans_la_note_recuperee) :-
    ligne_p1(compilee, [recuperee(l11s), relation_generalisee(in, lieu)], C0), fusion_seule(C0, C), C = compilation(_, _, _, _, _, St, Rs, _),
    assertion(St == partielle), assertion(memberchk(relation_generalisee(in, lieu), Rs)), assertion(\+ memberchk(recuperee(_), Rs)).
test(r1_les_statuts_partielle_et_non_prise_en_charge_gardent_leurs_raisons_sans_retrogradation, [forall(member(St0, [partielle, non_prise_en_charge]))]) :-
    forall(raison_non_note(R),
           ( ligne_p1(St0, [R], C0), fusion_apposition:retrogradees_a_l_entree([C0], Rg), assertion(Rg == []),
             fusion_seule(C0, C), C = compilation(_, _, _, _, _, St, Rs, _), assertion(R-St == R-St0), assertion(memberchk(R, Rs)) )).
test(r2_le_compte_est_celui_des_lignes_compilee_en_cause_et_le_message_le_dit) :-
    ligne_p1(compilee, [relation_generalisee(in, lieu)], A), ligne_p1(compilee, [], B), ligne_p1(compilee, [detecteur_en_echec(c22)], D), ligne_p1(partielle, [detecteur_en_echec(c22)], E),
    fusion_apposition:retrogradees_a_l_entree([A, B, D, E], Rg), assertion(length(Rg, 2)),
    avec_stderr(fusion_apposition:corriger_appositions([A, B, D, E], _), Err), assertion(sub_string(Err, _, _, _, "2 ligne(s)")).
test(r2_aucune_retrogradation_aucun_message) :-
    ligne_p1(compilee, [], B), ligne_p1(partielle, [relation_generalisee(in, lieu)], E),
    fusion_apposition:retrogradees_a_l_entree([B, E], Rg), assertion(Rg == []),
    avec_stderr(fusion_apposition:corriger_appositions([B, E], _), Err), assertion(Err == "").
test(k10_une_ligne_compilee_sans_erreur_de_detecteur_est_encore_fusionnee) :-       % témoin : la garde ne bloque pas la fusion hors erreur
    ligne_p1(compilee, [], C0), fusion_seule(C0, C), C = compilation(_, _, _, requete(_, F), _, _, Rs, _), q_p1_apres(Ap), assertion(F == Ap),
    assertion(notes_fusion(Rs, [_])), assertion(\+ ( member(R, Rs), nonvar(R), ( R = detecteur_en_echec(_) ; R = detecteur_en_erreur(_, _) ) )).
test(k10_limite_une_erreur_d_un_autre_detecteur_n_est_pas_la_regle_k10) :-          % K-10 vise d_m1 : la ligne qui porte l'erreur d'un autre détecteur n'est pas jugée ici (la spécification est muette sur la fusion)
    ligne_p1(partielle, [detecteur_en_echec(c22)], C0), catch(fusion_seule(C0, C), error(_, _), C = refus),
    (   C == refus -> true ; C = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(memberchk(detecteur_en_echec(c22), Rs)) ).

% ---- C23 et la fusion : les raisons dans la chaîne de la spécification (suite, puis fusion en dernier)
test(la_chaine_suite_puis_fusion_ne_pose_pas_deux_fois_la_meme_raison_c23) :-       % § 2.1 pt 1 : « sans doublon avec celles que corriger_lot3_suite a déjà posées »
    F = et([type(v(e_1_4), a), nom(v(e_1_6), ['B']), meme(v(e_1_4), v(e_1_6)), distincts(v(e_1_4), v(e_1_6))]),
    notation_neuve(N), ligne_de(N, fr, F, compilee, [], C0), chaine(C0, C), raisons_c23(C, Rs), assertion(Rs == [suffisante_insatisfiable(e_1_4, e_1_6)]).

:- end_tests(fusion_synthetique).

% ================================================================================================================================
% Groupe : la sémantique (le noyau et le comparateur, sur le K de test) : b3, b7, b8, S-1 à S-5, C23 au noyau (c9 à c13)
% Les attendus sont ceux de contre_exemples/cm_v4.pl (écrits avant l'exécution) et de SPEC_FUSION_M1_v1.md § 4.5, SPEC_FUSION_M1.md § 4.5.
% ================================================================================================================================

% un graphe de test : le graphe/2 de tests/plunit/test_noyau.pl (qualificatifs par défaut : positive, affirmée, représentée, de l'auteur)
gr_(Fs, G) :-
    findall(A, ( member(F, Fs), ident_(F, A) ), As),
    findall(Q, ( member(A, As), member(Q, [polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs), ident_(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0), sort(Ps0, Ps),
    append([[texte("x"), doc(fr, inconnu)], Fs, Qs, Ps], G).
ident_(entite(A, _, _), A).
ident_(nom(A, _, _, _), A).
ident_(propriete(A, _, _, _), A).
ident_(evenement(A, _, _), A).
ident_(relation(A, _, _, _, _), A).
statut_sat(G, F, St) :- catch(once(adaptation_04:satisfaire(connaissances_gen, G, requete(q, F), resultat(St, _, _))), E, St = erreur(E)).
certifiee(G, F, R) :- statut_sat(G, F, St), ( memberchk(St, [etablie, etablie_sous_hypotheses]) -> R = certifiee ; R = non_certifiee(St) ).
compare_(Q1, Q2, V) :-
    forall(member(Q, [Q1, Q2]), ( requetes:bien_formee(requete(x, Q), Es), Es == [] )),
    catch(once(adaptation_04:comparer(connaissances_gen, aucune, requete(a, Q1), requete(b, Q2), V0)), E, V0 = erreur(E)),
    ( V0 = incomparables(_, _) -> V = incomparables ; V = V0 ).

:- begin_tests(semantique).

test(s1_le_comparateur_q_s_face_a_f) :-
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]), F = et([type(v(x),roi), nom(v(x),['S'])]),
    compare_(Qs, F, V1), assertion(V1 == incluse),                                       % b1 : Q_s plus forte que F
    compare_(F, et([nom(v(v),['S']), type(v(v),roi)]), V2), assertion(V2 == equivalentes).   % b2 : F ≡ Φ_app (une variable)
test(s1_f_face_a_q_s_le_jumeau) :-                                                        % « F ⊆ Q_s : non(jumeau(_, _)) »
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]), F = et([type(v(x),roi), nom(v(x),['S'])]),
    once(adaptation_04:inclusion(connaissances_gen, aucune, requete(a, F), requete(b, Qs), R)), assertion(R = non(jumeau(_, _))),
    once(adaptation_04:inclusion(connaissances_gen, aucune, requete(a, Qs), requete(b, F), R2)), assertion(R2 \= non(_)).
test(b3_f_face_a_phi_le_nom_sur_le_vrai_porteur_incomparables) :-                          % b3 (inchangé en v4)
    Fm = et([type(v(m),mere), type(v(r),roi), nom(v(r),['B']), relation(v(m),de,v(r))]),
    Phim = et([type(v(m),mere), nom(v(m),['B']), type(v(r),roi), relation(v(m),de,v(r))]),
    compare_(Fm, Phim, V), assertion(V == incomparables).
test(b4_q_s_avant_la_fusion_face_au_meme_phi_incomparables) :-
    Phim = et([type(v(m),mere), nom(v(m),['B']), type(v(r),roi), relation(v(m),de,v(r))]),
    compare_(et([type(v(m),mere), type(v(r),roi), nom(v(b),['B']), relation(v(m),de,v(r)), meme(v(r),v(b))]), Phim, V), assertion(V == incomparables).
test(b5_71r321_f_face_a_phi_renforcement_sans_note) :-
    compare_(et([type(v(n),nuit), nom(v(n),['N']), evenement(v(e),inspecter), role(v(e),agent,v(n))]),
             et([type(v(t),nuit), nom(v(p),['N']), evenement(v(e),inspecter), role(v(e),agent,v(p))]), V), assertion(V == incluse).
test(b6_a5_phi_contient_f_une_perte) :-
    compare_(et([nom(v(h),['H']), nom(v(p),['P']), type(v(h),fils), distincts(v(h),v(p))]),
             et([nom(v(h),['H']), nom(v(p),['P']), type(v(h),fils), type(v(p),fils), distincts(v(h),v(p))]), V), assertion(V == contient).
test(b7_n1_f_face_a_phi_enumeration_sans_distincts_incluse) :-
    Fe = et([nom(v(m),['M']), type(v(m),ange), type(v(r),roi), nom(v(r),['A'])]),
    compare_(Fe, et([nom(v(m),['M']), type(v(a),ange), type(v(r),roi), nom(v(r),['A'])]), V), assertion(V == incluse).
test(b8_n1_f_face_a_phi_enumeration_avec_distincts_incomparables) :-
    Fe = et([nom(v(m),['M']), type(v(m),ange), type(v(r),roi), nom(v(r),['A'])]),
    compare_(Fe, et([nom(v(m),['M']), type(v(a),ange), type(v(r),roi), nom(v(r),['A']), distincts(v(m),v(a))]), V), assertion(V == incomparables).
test(s2_un_jumeau_q_s_contradictoire_f_etablie) :-
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]), F = et([type(v(x),roi), nom(v(x),['S'])]),
    gr_([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, s, p_3), coref(e1, e2), distinct(e1, e2)], G),
    statut_sat(G, Qs, S1), assertion(S1 == contradictoire), statut_sat(G, F, S2), assertion(S2 == etablie).
test(s2_bis_deux_noms_documentes_comme_deux_individus) :-
    Qx = et([type(v(x),roi), nom(v(y),['X']), meme(v(x),v(y))]), Fx = et([type(v(x),roi), nom(v(x),['X'])]),
    gr_([entite(e1, roi, p_1), nom(n1, e1, x, p_2), entite(e2, homme, p_3), nom(n2, e2, z, p_4), coref(e1, e2)], G),
    statut_sat(G, Qx, S1), assertion(S1 == contradictoire), statut_sat(G, Fx, S2), assertion(S2 == etablie).
test(s3_sans_distinction_memes_conclusions) :-
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]), F = et([type(v(x),roi), nom(v(x),['S'])]),
    gr_([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, s, p_3), coref(e1, e2)], G),
    statut_sat(G, Qs, S1), assertion(S1 == etablie), statut_sat(G, F, S2), assertion(S2 == etablie).
test(s4_deux_classes_distinguees_q_s_ecartee_f_inconnue) :-                                 % la perte d'une réfutation locale est attendue et déclarée
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]), F = et([type(v(x),roi), nom(v(x),['S'])]),
    gr_([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, s, p_3), distinct(e1, e2)], G),
    statut_sat(G, Qs, S1), assertion(S1 == ecartee), statut_sat(G, F, S2), assertion(S2 == inconnue).
test(s5_sur_une_ligne_fusionnee_nec_s_evalue_seule_sans_la_variable_retiree) :-             % 71K421 fr : Nec cite e_1_3, absente de la Q_s fusionnée
    q_p1_apres(Qs), variables_de(Qs, Vs), assertion(\+ memberchk(e_1_3, Vs)),
    nec_p1(requete(_, Nec)), variables_de(Nec, Vn), assertion(memberchk(e_1_3, Vn)),
    gr_([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, salmanasar, p_3), entite(e3, ville, p_4), nom(n2, e3, samarie, p_5)], G),
    statut_sat(G, Nec, St), assertion(St == etablie).
% c9 à c13 : cm_v4.pl annonce `contradictoire` / `inconnue` pour ces cas_noyau, mais le fichier ne les exécute pas (cas_noyau n'est pas appelé par main) et le
% noyau rend `ecartee`. La spécification (§ 3.2) ne dit que « jamais certifiable » : les assertions sont donc `non_certifiee(_)`, jamais plus faibles (écart signalé au rapport).
test(c23_au_noyau_distincts_chaine_coreferente_avec_distinction_interne) :-                  % c9
    Q23 = et([type(v(a),t), type(v(b),t), type(v(c),t), meme(v(a),v(b)), meme(v(b),v(c)), distincts(v(a),v(c))]),
    gr_([entite(e1, t, p_1), entite(e2, t, p_2), entite(e3, t, p_3), coref(e1, e2), coref(e2, e3), distinct(e1, e3)], G),
    certifiee(G, Q23, R), assertion(R = non_certifiee(_)).
test(c23_au_noyau_une_seule_classe_sans_distinction) :-                                      % c10
    Q23 = et([type(v(a),t), type(v(b),t), type(v(c),t), meme(v(a),v(b)), meme(v(b),v(c)), distincts(v(a),v(c))]),
    gr_([entite(e1, t, p_1), entite(e2, t, p_2), entite(e3, t, p_3), coref(e1, e2), coref(e2, e3)], G),
    certifiee(G, Q23, R), assertion(R = non_certifiee(_)).
test(c23_au_noyau_trois_classes) :-                                                          % c11
    Q23 = et([type(v(a),t), type(v(b),t), type(v(c),t), meme(v(a),v(b)), meme(v(b),v(c)), distincts(v(a),v(c))]),
    gr_([entite(e1, t, p_1), entite(e2, t, p_2), entite(e3, t, p_3), distinct(e1, e3)], G),
    certifiee(G, Q23, R), assertion(R = non_certifiee(_)).
test(c23_au_noyau_nombre_deux_nombres_dans_la_classe) :-                                     % c12
    Qn = et([type(v(a),t), type(v(b),t), meme(v(a),v(b)), nombre(v(a),2), nombre(v(b),3)]),
    gr_([entite(e1, t, p_1), entite(e2, t, p_2), coref(e1, e2), nombre(e1, 2), nombre(e2, 3)], G),
    certifiee(G, Qn, R), assertion(R = non_certifiee(_)).
test(c23_au_noyau_nombre_deux_classes) :-                                                    % c13
    Qn = et([type(v(a),t), type(v(b),t), meme(v(a),v(b)), nombre(v(a),2), nombre(v(b),3)]),
    gr_([entite(e1, t, p_1), entite(e2, t, p_2), nombre(e1, 2), nombre(e2, 3)], G),
    certifiee(G, Qn, R), assertion(R = non_certifiee(_)).

:- end_tests(semantique).

% ================================================================================================================================
% Les générateurs (graine fixée 20261217 ; graine variable : OEDIPAMAAS_GRAINE, écrite sur la sortie d'erreur)
% ================================================================================================================================

noms_pool(['SALMANASAR', 'RHODA', 'PETER', 'DAVID', 'JOAB', 'ESTHER', 'NAAMAN', 'ELIE', 'MOISE', 'GEDEON']).
verbe_pool(fr, [voit, aide, suit], [voir, aider, suivre]).
verbe_pool(en, [sees, helps, follows], [see, help, follow]).
det_pool(fr, le, la).
det_pool(en, the, the).
tire(L, X) :- random_member(X, L).

% un cas de fusion : cas(Langue, Mots, Q0, PairesDansLOrdreDuLibelle) ; les lectures sont celles de « le T N V O » (contiguë) et « le T1 N1 V le T2 N2 » (deux paires)
gen_fusion(Cas) :- tire([1, 2], K), tire([fr, en], Lg), ( K == 1 -> gen_k1(Lg, Cas) ; gen_k2(Lg, Cas) ).
gen_k1(Lg, cas(Lg, Ms, et(As), [e_1_2-e_1_3])) :-
    l_etres(Ts), tire(Ts, T), noms_pool(Nms), tire(Nms, Nm), tire(Nms, Ob), verbe_pool(Lg, Fs, Ls), nth1(I, Fs, Vf), nth1(I, Ls, Vl), tire(Fs, Vf0), ( Vf0 = Vf -> true ; true ),
    det_pool(Lg, D1, _),
    Ms = [m(1,D1,'DET',2,det), m(2,T,'NOUN',4,nsubj), m(3,Nm,'PROPN',2,appos), m(4,Vf,'VERB',0,root), m(5,Ob,'PROPN',4,obj)],
    tire([e_1_2, e_1_3, les_deux], Ag),
    ( Ag == les_deux -> Roles = [role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),agent,v(e_1_3))] ; Roles = [role(v(v_1_4),agent,v(Ag))] ),
    tire([aucun, g, r], Ds),
    ( Ds == aucun -> Dis = [] ; Ds == g -> Dis = [distincts(v(e_1_2),v(e_1_5))] ; Dis = [distincts(v(e_1_3),v(e_1_5))] ),
    tire([aucune, sur_g, sur_r], Pr),
    ( Pr == aucune -> Props = [] ; Pr == sur_g -> Props = [propriete(v(e_1_2),sage)] ; Props = [propriete(v(e_1_3),sage)] ),
    tire([meme(v(e_1_2),v(e_1_3)), meme(v(e_1_3),v(e_1_2))], Mm),
    append([[type(v(e_1_2),T), nom(v(e_1_3),[Nm]), nom(v(e_1_5),[Ob]), evenement(v(v_1_4),Vl), role(v(v_1_4),patient,v(e_1_5))], Roles, Dis, Props, [Mm]], As0),
    random_permutation(As0, As).
gen_k2(Lg, cas(Lg, Ms, et(As), [e_1_2-e_1_3, e_1_6-e_1_7])) :-
    l_etres(Ts), tire(Ts, T1), tire(Ts, T2), noms_pool(Nms), tire(Nms, N1), tire(Nms, N2), verbe_pool(Lg, Fs, Ls), nth1(I, Fs, Vf), nth1(I, Ls, Vl),
    det_pool(Lg, D1, D2),
    Ms = [m(1,D1,'DET',2,det), m(2,T1,'NOUN',4,nsubj), m(3,N1,'PROPN',2,appos), m(4,Vf,'VERB',0,root), m(5,D2,'DET',6,det), m(6,T2,'NOUN',4,obj), m(7,N2,'PROPN',6,appos)],
    tire([e_1_2, e_1_3], Ag), tire([e_1_6, e_1_7], Pa),
    tire([aucun, gg, rr, gr, rg], Ds),
    ( Ds == aucun -> Dis = [] ; Ds == gg -> Dis = [distincts(v(e_1_2),v(e_1_6))] ; Ds == rr -> Dis = [distincts(v(e_1_3),v(e_1_7))]
    ; Ds == gr -> Dis = [distincts(v(e_1_2),v(e_1_7))] ; Dis = [distincts(v(e_1_3),v(e_1_6))] ),
    tire([meme(v(e_1_2),v(e_1_3)), meme(v(e_1_3),v(e_1_2))], M1), tire([meme(v(e_1_6),v(e_1_7)), meme(v(e_1_7),v(e_1_6))], M2),
    append([[type(v(e_1_2),T1), nom(v(e_1_3),[N1]), type(v(e_1_6),T2), nom(v(e_1_7),[N2]), evenement(v(v_1_4),Vl), role(v(v_1_4),agent,v(Ag)), role(v(v_1_4),patient,v(Pa))], Dis, [M1, M2]], As0),
    random_permutation(As0, As).

est_meme_atome(A) :- nonvar(A), A = meme(_, _).
inverser_memes(et(As0), et(As)) :- include(est_meme_atome, As0, Ms), reverse(Ms, Rs), remplacer_memes(As0, Rs, As).
remplacer_memes([], _, []).
remplacer_memes([A|As], Rs, [B|Bs]) :- ( est_meme_atome(A) -> Rs = [B|Rs1] ; B = A, Rs1 = Rs ), remplacer_memes(As, Rs1, Bs).

% les propriétés de la fusion, chacune écrite d'après la spécification (v1 § 2.2, v4.1 § 2.9, § 4.4) ; Pb = un atome qui nomme la propriété violée
probleme_fusion(cas(Lg, Ms, Q0, Pairs), St, Pb) :-
    ligne_lue(Lg, Ms, Q0, St, [], C0), fusion_seule(C0, C),
    spec_fusion(Q0, Pairs, QSpec, NSpec),
    C0 = compilation(_, _, T0, _, Ne0, _, _, _), C = compilation(_, _, T, requete(_, F), Ne, St1, Rs, Fa),
    (   F \== QSpec -> Pb = q_s_differe_de_la_fusion_de_reference
    ;   Rs \== NSpec -> Pb = notes_differentes_de_la_reference
    ;   Ne \== Ne0 -> Pb = q_n_modifiee
    ;   T \== T0 -> Pb = type_modifie
    ;   St1 \== St -> Pb = statut_modifie(St, St1)
    ;   \+ ( requetes_iconclass:famille(T, F, Fa0), Fa0 == Fa ) -> Pb = famille_non_recalculee
    ;   atomes_de(F, As), member(meme(_, _), As) -> Pb = meme_restant
    ;   member(X-Y, Pairs), cote_t_des(Q0, X, Y, _, R), variables_de(F, Vs), memberchk(R, Vs) -> Pb = variable_retiree_encore_presente
    ;   variables_de(Q0, V0), variables_de(F, V1), length(V0, N0), length(V1, N1), length(Pairs, NP), N1 =\= N0 - NP -> Pb = nombre_de_variables(N0, N1, NP)
    ;   fusion_seule(C, C2), C2 \== C -> Pb = non_idempotente
    ;   inverser_memes(Q0, Q1), Pairs \== [_], ligne_lue(Lg, Ms, Q1, St, [], Ci0), fusion_seule(Ci0, Ci),
        Ci = compilation(_, _, _, requete(_, Fi), _, _, Ri, _), spec_fusion(Q1, Pairs, _, Ni),
        (   Fi \== F -> Pb = q_s_depend_de_l_ordre
        ;   Ri \== Ni -> Pb = notes_inverses_differentes_de_la_reference
        ;   msort(Ri, S1), msort(Rs, S2), S1 \== S2 -> Pb = ensemble_des_notes_depend_de_l_ordre
        )
    ).
cote_t_des(Q0, X, Y, G, R) :- atomes_de(Q0, As), cote_t(As, X, Y, G, R).

essais_fusion(K) :-
    findall(Cas-St-Pb,
            ( between(1, K, _), gen_fusion(Cas), tire([compilee, partielle, non_prise_en_charge], St),
              (   Cas = cas(Lg, Ms, Q0, Pairs), lecture_de(Ms, Ph),
                  member(X-Y, Pairs), echecs_oracle(Q0, [], Lg, Ph, X, Y, _, _, E), E \== []
              ->  Pb = generateur_invalide(X-Y, E)
              ;   probleme_fusion(Cas, St, Pb) ) ),
            Vs),
    sans_ecart(generateur_fusion, Vs).

% ---- D_M1 contre l'oracle gelé sur des lectures aléatoires : des gabarits « dans », mutés, et des arbres aléatoires
% un mot : w(Forme, Pos, Tete, Rel, Traits)
gabarit(contigue, [w(le,'DET',2,det,[]), w(roi,'NOUN',4,nsubj,[]), w('David','PROPN',2,appos,[]), w(voit,'VERB',0,root,[]), w('Esther','PROPN',4,obj,[])], 2, 3).
gabarit(ponctuee, [w('David','PROPN',6,nsubj,[]), w(',','PUNCT',4,punct,[]), w(le,'DET',4,det,[]), w(roi,'NOUN',1,appos,[]), w(',','PUNCT',4,punct,[]), w(voit,'VERB',0,root,[]), w('Esther','PROPN',6,obj,[])], 1, 4).
gabarit(complement, [w(le,'DET',2,det,[]), w(fils,'NOUN',0,root,[]), w(du,'ADP',5,case,[]), w(roi,'NOUN',2,nmod,[]), w('David','PROPN',4,appos,[])], 4, 5).

formes_possibles([',', ':', '(', ')', '.', de, du, des, 'd\'', of, '\'s', le, la, un, roi, mère, 'Marie', 'Pierre', voit, et, and, qui]).
pos_possibles(['NOUN', 'PROPN', 'VERB', 'AUX', 'ADP', 'DET', 'PUNCT', 'ADJ', 'CCONJ', 'PRON', 'NUM', 'PART']).
rel_possibles([det, punct, nummod, flat, 'flat:name', compound, amod, nmod, 'nmod:poss', case, 'acl:relcl', conj, cc, nsubj, obj, obl, appos, dep, cop]).

% sous-arbre : K est dans le sous-arbre de R (chaîne des têtes), sur la liste de mots (rangs 1..N)
dans_sous_arbre(Ws, R, K) :- ( K == R -> true ; nth1(K, Ws, w(_, _, H, _, _)), H > 0, H \== K, dans_sous_arbre(Ws, R, H) ).
muter(Ws0, I0, J0, Ws, I, J) :-
    length(Ws0, N), tire([forme, pos, rel, tete, inserer, pluriel, participe, supprimer_ponct, point_apres_j], Op),
    muter_op(Op, N, Ws0, I0, J0, Ws, I, J).
muter_op(forme, N, Ws0, I, J, Ws, I, J) :- random_between(1, N, K), formes_possibles(Fs), tire(Fs, F), changer(Ws0, K, [w(_, P, H, R, T), w(F, P, H, R, T)], Ws).
muter_op(pos, N, Ws0, I, J, Ws, I, J) :- random_between(1, N, K), pos_possibles(Ps), tire(Ps, P), changer(Ws0, K, [w(F, _, H, R, T), w(F, P, H, R, T)], Ws).
muter_op(rel, N, Ws0, I, J, Ws, I, J) :- random_between(1, N, K), rel_possibles(Rs), tire(Rs, R), nth1(K, Ws0, w(_, _, H, R0, _)), ( H == 0 -> Ws = Ws0 ; R0 \== R -> changer(Ws0, K, [w(F, P, H1, _, T), w(F, P, H1, R, T)], Ws) ; Ws = Ws0 ).
muter_op(tete, N, Ws0, I, J, Ws, I, J) :-
    random_between(1, N, K), random_between(1, N, H), nth1(K, Ws0, w(_, _, H0, _, _)),
    (   H0 \== 0, H \== K, \+ dans_sous_arbre(Ws0, K, H) -> changer(Ws0, K, [w(F, P, _, R, T), w(F, P, H, R, T)], Ws) ; Ws = Ws0 ).
muter_op(inserer, N, Ws0, I0, J0, Ws, I, J) :-
    N1 is N + 1, random_between(1, N1, Pos), pos_possibles(Ps), tire(Ps, P), formes_possibles(Fs), tire(Fs, F), rel_possibles(Rs), tire(Rs, R),
    random_between(1, N, H0), ( H0 >= Pos -> H is H0 + 1 ; H = H0 ),
    decaler(Ws0, Pos, Ws1), Nouveau = w(F, P, H, R, []), insere_a(Ws1, Pos, Nouveau, Ws),
    ( I0 >= Pos -> I is I0 + 1 ; I = I0 ), ( J0 >= Pos -> J is J0 + 1 ; J = J0 ).
muter_op(pluriel, _, Ws0, I, J, Ws, I, J) :- tire([I, J], K), changer(Ws0, K, [w(F, P, H, R, _), w(F, P, H, R, ['Number'='Plur'])], Ws).
muter_op(participe, N, Ws0, I, J, Ws, I, J) :- random_between(1, N, K), changer(Ws0, K, [w(F, P, H, R, _), w(F, P, H, R, ['VerbForm'='Part'])], Ws).
muter_op(supprimer_ponct, _, Ws0, I, J, Ws0, I, J).      % (sans effet : conservé pour l'équilibre des opérations)
muter_op(point_apres_j, N, Ws0, I, J, Ws, I, J) :-
    ( J < N -> J1 is J + 1, changer(Ws0, J1, [w(_, P, H, R, T), w('.', P, H, R, T)], Ws) ; Ws = Ws0 ).
changer(Ws0, K, [Avant, Apres], Ws) :- nth1(K, Ws0, Avant), nth1(K, Ws0, _, Reste), nth1(K, Ws, Apres, Reste).
% decaler : les têtes >= Pos sont incrémentées (un mot est inséré à Pos)
decaler(Ws0, Pos, Ws) :- maplist(decaler_mot(Pos), Ws0, Ws).
decaler_mot(Pos, w(F, P, H, R, T), w(F, P, H1, R, T)) :- ( H >= Pos -> H1 is H + 1 ; H1 = H ).
insere_a(Ws1, Pos, Nouveau, Ws) :- Pos0 is Pos - 1, length(Av, Pos0), append(Av, Ap, Ws1), append(Av, [Nouveau|Ap], Ws).
% un arbre entièrement aléatoire
arbre_aleatoire(Ws, I, J) :-
    random_between(4, 8, N), numlist(1, N, Rs), random_permutation(Rs, [Racine|Autres]),
    construire_arbre([Racine], Autres, Pere), pos_possibles(Ps), rel_possibles(Rl), formes_possibles(Fs),
    findall(w(F, P, H, R, []),
            ( between(1, N, K), ( K == Racine -> H = 0, R = root ; memberchk(K-H, Pere), tire(Rl, R) ), tire(Ps, P), tire(Fs, F) ), Ws0),
    random_between(1, N, A), random_between(1, N, B), ( A =:= B -> ( A < N -> I = A, J is A + 1 ; I is A - 1, J = A ) ; I is min(A, B), J is max(A, B) ),
    (   \+ dans_sous_arbre(Ws0, J, I), nth1(J, Ws0, w(F, P, _, _, T)) -> changer(Ws0, J, [w(F, P, _, _, T), w(F, P, I, appos, T)], Ws1) ; Ws1 = Ws0 ),
    Ws = Ws1.
construire_arbre(_, [], []) :- !.
construire_arbre(Places, [K|Ks], [K-H|Pere]) :- tire(Places, H), construire_arbre([K|Places], Ks, Pere).

% un cas aléatoire de D_M1 : la lecture (Ms), Q_s, la paire (A, B)
gen_cas_dm1(cas_dm1(Lg, Ms, Qs, A, B, Rs)) :-
    tire([fr, en], Lg), tire([muté, muté, muté, aleatoire], Mode),
    (   Mode == aleatoire -> arbre_aleatoire(Ws, I, J)
    ;   tire([contigue, ponctuee, complement], G), gabarit(G, Ws0, I0, J0), random_between(0, 3, NM), muter_n(NM, Ws0, I0, J0, Ws, I, J) ),
    maplist(mot_depuis_w, Ws, Ms0), enumerate_mots(Ms0, 1, Ms),
    l_etres(Etres), tire([a, a, a, b], Cote), tire([oui, oui, oui, non], Etre),
    ( Etre == oui -> tire(Etres, T) ; T = maison ),
    atomic_list_concat([e, 1, I], '_', X), atomic_list_concat([e, 1, J], '_', Y),
    ( Cote == a -> Typ = type(v(X), T), Nm = nom(v(Y), ['NOM']) ; Typ = type(v(Y), T), Nm = nom(v(X), ['NOM']) ),
    tire([rien, rien, rien, rien, nombre, relation, distincts, ou, deuxieme_type, deuxieme_meme, type_gouverneur], Ex),
    extra_dm1(Ex, X, Y, I, J, Ws, Extra),
    ( Ex == deuxieme_meme -> Mm = [meme(v(X), v(Y)), meme(v(Y), v(X))] ; Mm = [meme(v(X), v(Y))] ),
    tire([[], [], [], [gerondif_reecrit(a, b)]], Rs),
    append([[Typ, Nm], Extra, Mm], As), Qs = et(As), A = X, B = Y.
muter_n(0, Ws, I, J, Ws, I, J) :- !.
muter_n(N, Ws0, I0, J0, Ws, I, J) :- N1 is N - 1, muter(Ws0, I0, J0, Ws1, I1, J1), muter_n(N1, Ws1, I1, J1, Ws, I, J).
mot_depuis_w(w(F, P, H, R, T), mot(0, F, F, P, T, H, R, 0, 0)).
enumerate_mots([], _, []).
enumerate_mots([mot(_, F, L, P, T, H, R, D, E)|Ms], K, [mot(K, F, L, P, T, H, R, D, E)|Ms1]) :- K1 is K + 1, enumerate_mots(Ms, K1, Ms1).
extra_dm1(rien, _, _, _, _, _, []).
extra_dm1(nombre, X, _, _, _, _, [nombre(v(X), 2)]).
extra_dm1(relation, X, Y, _, _, _, [relation(v(X), de, v(Y))]).
extra_dm1(distincts, X, Y, _, _, _, [distincts(v(Y), v(X))]).
extra_dm1(ou, X, _, _, _, _, [ou([propriete(v(X), a), propriete(v(X), b)])]).
extra_dm1(deuxieme_type, X, Y, _, _, _, [type(v(Y), roi), type(v(X), roi)]).
extra_dm1(deuxieme_meme, _, _, _, _, _, []).
extra_dm1(type_gouverneur, _, _, I, _, Ws, [type(v(G), T)]) :-
    nth1(I, Ws, w(_, _, H, _, _)), H > 0, atomic_list_concat([e, 1, H], '_', G), tire([roi, maison, prophète, tête], T).
extra_dm1(type_gouverneur, _, _, _, _, _, []).

% la décision du moteur (boîte noire) contre l'oracle : la ligne, avec la lecture posée, dans le domaine si et seulement si l'oracle ne donne aucun échec
violations_dm1(cas_dm1(Lg, Ms0, Qs, A, B, Rs), Pb) :-
    maplist(mot_de_w, Ms0, Ms1), Ph = [phrase(Ms1)],
    echecs_oracle(Qs, Rs, Lg, Ph, A, B, Xo, Yo, Eo), echecs_moteur(Qs, Rs, Lg, Ph, A, B, Xm, Ym, Em),
    (   Eo \== Em -> Pb = echecs(Eo, Em)
    ;   Xo-Yo \== Xm-Ym -> Pb = ordre_du_libelle(Xo-Yo, Xm-Ym)
    ;   member(Lg2, [Lg]), lecture_boite_noire(Lg2, Ms1, Qs, Rs, C),
        decision_paire(C, A, B, D),
        (   Eo == [], D \= dans(_, _, _) -> Pb = oracle_dans_moteur(D)
        ;   Eo \== [], D \== hors -> Pb = oracle_hors_moteur(D)
        )
    ).
mot_de_w(mot(K, F, L, P, T, H, R, D, E), mot(K, F, L, P, T, H, R, D, E)).
lecture_boite_noire(Lg, Ms1, Qs, Rs, C) :-
    notation_neuve(N), retractall(libelles_lus:partie(N, Lg, _, _, _, _, _)), assertz(libelles_lus:partie(N, Lg, 1, propre, 'texte', [], [phrase(Ms1)])),
    ligne_de(N, Lg, Qs, compilee, Rs, C0), fusion_seule(C0, C).
essais_dm1(K) :-
    findall(Cas-Pb, ( between(1, K, _), gen_cas_dm1(Cas), violations_dm1(Cas, Pb) ), Vs),
    sans_ecart(generateur_d_m1, Vs).
nb_dans_dm1(K, NbDans) :-
    aggregate_all(count, ( between(1, K, _), gen_cas_dm1(cas_dm1(Lg, Ms0, Qs, A, B, Rs)), maplist(mot_de_w, Ms0, Ms1), echecs_oracle(Qs, Rs, Lg, [phrase(Ms1)], A, B, _, _, []) ), NbDans).

% ---- C23 : des suffisantes aléatoires contre la fermeture écrite ici
gen_q_c23(Q) :-
    tire([2, 3, 4], NV), findall(V, ( between(1, NV, I), atomic_list_concat([e, 1, I], '_', V) ), Vs),
    random_between(0, 4, NM), random_between(0, 3, ND), random_between(0, 3, NN),
    findall(meme(v(A), v(B)), ( between(1, NM, _), tire(Vs, A), tire(Vs, B), A \== B ), Ms),
    findall(distincts(v(A), v(B)), ( between(1, ND, _), tire(Vs, A), tire(Vs, B) ), Ds),
    findall(nombre(v(A), K), ( between(1, NN, _), tire(Vs, A), tire([1, 2, 3], K) ), Ns),
    findall(type(v(V), t), member(V, Vs), Ts),
    append([Ts, Ms, Ds, Ns], As0),
    random_permutation(As0, As1),
    (   tire([plat, plat, ou, et_imbrique], Mode), Mode == ou, As1 = [P|Reste], Reste = [S|_] -> Q = et([ou([P, S]), et(Reste)])
    ;   Mode == et_imbrique, As1 = [P|Reste] -> Q = et([et([P]), et(Reste)])
    ;   Q = et(As1) ).
essais_c23(K) :-
    findall(Q-Obtenu-Attendu,
            ( between(1, K, _), gen_q_c23(Q), notation_neuve(N), ligne_de(N, fr, Q, partielle, [], C0), fusion_seule(C0, C), raisons_c23(C, R0), sort(R0, Obtenu),
              c23_attendu(Q, Attendu), Obtenu \== Attendu ),
            Vs),
    sans_ecart(generateur_c23, Vs).

% ---- C22 : des relations aléatoires, des têtes tirées de l'oracle, contre cstar.pl
gen_q_c22(Lg, Q) :-
    charger_cstar,
    findall(T, cstar_base:base_lemme(Lg, T, _, _, _), Base), findall(T, cstar:exclu(_, Lg, T), Excl), findall(T, cstar:ajoute(Lg, T, _), Ajout),
    append([Base, Excl, Ajout, [roi, zorbation, zament, ament, xyzzying, prophétie]], Pool),   % pas de lemme hors table que seule WordNet ferait marquer : l'oracle cstar.pl ne les connaît pas
    random_between(1, 4, NV), findall(V, ( between(1, NV, I), atomic_list_concat([e, 1, I], '_', V) ), Vs),
    findall(type(v(V), T), ( member(V, Vs), tire(Pool, T) ), Ts0),
    ( tire([non, non, oui], Dbl), Dbl == oui, Vs = [V1|_], tire(Pool, T2) -> Ts = [type(v(V1), T2)|Ts0] ; Ts = Ts0 ),
    random_between(1, 5, NR), findall(relation(v(A), P, v(B)), ( between(1, NR, _), tire(Vs, A), tire(Vs, B), tire([de, of, '\'s', du, des, 'd\'', 'd’', '’s', dans, à, sur, with, by, to], P) ), Rels),
    append(Ts, Rels, As0), random_permutation(As0, As), Q = et(As).
essais_c22(K) :-
    findall(Lg-Q-Obtenu-Attendu,
            ( between(1, K, _), tire([fr, en], Lg), gen_q_c22(Lg, Q), notation_neuve(N), ligne_de(N, Lg, Q, compilee, [], C0), suite_seule([C0], C), raisons_c22(C, R0), sort(R0, Obtenu0),
              atomes_de(Q, As), genitif_attendu(Lg, As, Attendu, Ignorees),
              exclude(raison_sur_tete(Ignorees), Obtenu0, Obtenu), Obtenu \== Attendu ),
            Vs),
    sans_ecart(generateur_c22, Vs).
raison_sur_tete(Ignorees, genitif_de_nom_d_action(N, _)) :- memberchk(N-_, Ignorees).

:- begin_tests(generateurs, [condition(base_donnee), setup(( charger_ressources, charger_oracle_dm1 ))]).

test(g1_fusion_contre_la_reference_graine_fixee) :- graine_fixee(S), avec_graine(S, essais_fusion(150)).
test(g1_fusion_contre_la_reference_graine_variable) :- graine_variable(S), avec_graine(S, essais_fusion(150)).
test(g2_d_m1_contre_l_oracle_gele_graine_fixee) :-
    graine_fixee(S), avec_graine(S, essais_dm1(600)),
    avec_graine(S, nb_dans_dm1(600, K)), msg("test_lot3_suite_spec : g2, graine ~d : ~d cas dans D_M1 sur 600~n", [S, K]), assertion(K >= 20).    % le générateur n'est pas vide : des cas du domaine existent
test(g2_d_m1_contre_l_oracle_gele_graine_variable) :- graine_variable(S), avec_graine(S, essais_dm1(600)).
test(g3_c23_contre_la_fermeture_graine_fixee) :- graine_fixee(S), avec_graine(S, essais_c23(300)).
test(g3_c23_contre_la_fermeture_graine_variable) :- graine_variable(S), avec_graine(S, essais_c23(300)).
test(g4_c22_contre_cstar_graine_fixee) :- graine_fixee(S), avec_graine(S, essais_c22(300)).
test(g4_c22_contre_cstar_graine_variable) :- graine_variable(S), avec_graine(S, essais_c22(300)).

:- end_tests(generateurs).

% ================================================================================================================================
% L'index complet : invariants et différentiels (index lot 2, lot 3, suite ; les oracles de la spécification)
% ================================================================================================================================

% lot 3 suite v4.2 : comparaison modulo le préfixe d'aspect (L-16)
sans_prefixe_aspect(T0, T) :-
    (   var(T0) -> T = T0
    ;   atom(T0), atomic_list_concat([P1|Rest], '_', T0), Rest = [E|_], memberchk(E, [e, v]), atom_concat(a, Ds, P1), atom_number(Ds, _) -> atomic_list_concat(Rest, '_', T)
    ;   is_list(T0) -> maplist(sans_prefixe_aspect, T0, T)
    ;   compound(T0) -> T0 =.. [F|As], maplist(sans_prefixe_aspect, As, Bs), T =.. [F|Bs]
    ;   T = T0 ).
variable_citee(A) :-
    atom(A), atomic_list_concat(Ps0, '_', A),
    (   Ps0 = [P1|Ps1], atom_concat(a, Ds, P1), atom_number(Ds, _) -> true ; Ps1 = Ps0 ),
    (   Ps1 = [n|Ps2] -> true ; Ps2 = Ps1 ),
    Ps2 = [E|Ds2], memberchk(E, [e, v]), Ds2 \== [], forall(member(D, Ds2), atom_number(D, _)).
cite_une_variable(R) :- sub_term(T, R), ( T = v(_) ; variable_citee(T) ), !.
separer_raisons(Rs, Fixes, Cites) :-
    partition(cite_une_variable, Rs, Cs0, Fixes), maplist(sans_prefixe_aspect, Cs0, Cs1), sort(Cs1, Cites).
% preposition_introuvable(Role) (D5) : la spécification (SPEC_LOT3_DETECTEURS § 2, amendée le 17/12) n'en fixe pas la place parmi les raisons ; le moteur la pose après les raisons de son détecteur, donc
% avant celles du détecteur suivant : elle est mise de côté de la comparaison d'ordre et comptée parmi les nouvelles
est_introuvable(R) :- nonvar(R), R = preposition_introuvable(_).
raisons_d_avant_gardees(Rs0, Rs1, Ajoutees) :-
    exclude(est_introuvable, Rs0, Rs0b), partition(est_introuvable, Rs1, Intro, Rs1b),
    separer_raisons(Rs0b, F0, C0), separer_raisons(Rs1b, F1, C1),
    append(F0, FA, F1), subtract(C0, C1, []), subtract(C1, C0, CA), append([FA, CA, Intro], Ajoutees).

% lot 3 suite v4.3 : la sortie d'erreur d'un but, lue (R2 : la rétrogradation est dite, jamais en silence)
avec_stderr(Goal, Texte) :-
    stream_property(Old, alias(user_error)),
    tmp_file_stream(text, Fichier, Out), set_stream(Out, alias(user_error)),
    setup_call_cleanup(true, once(Goal), ( set_stream(Old, alias(user_error)), close(Out) )),
    read_file_to_string(Fichier, Texte, []), delete_file(Fichier).

est_recuperee(R) :- nonvar(R), R = recuperee(_).
est_nouvelle_connue(R) :- nonvar(R), functor(R, Nom, Ar), memberchk(Nom/Ar, [genitif_de_nom_d_action/2, suffisante_insatisfiable/2, identite_hors_domaine/2, renforcement_non_inscrit/1, apposition_fusionnee/3,
                                                                                preposition_introuvable/1, divergence_des_langues_apres_fusion/0]).     % lot 3 suite v4.2 : D5 (L3-19), quotient C9 (L3-22)
est_detecteur_en_defaut(R) :- nonvar(R), ( R = detecteur_en_echec(_) ; R = detecteur_en_erreur(_, _) ).
est_variable_nommee(T) :-
    atom(T), atomic_list_concat(Ps, '_', T),
    (   Ps = [P, Ph, I] -> true ; Ps = [A, P, Ph, I], atom_concat(a, Nb, A), atom_number(Nb, _) ),
    memberchk(P, [e, v]), atom_number(Ph, _), atom_number(I, _).
lignes_dans(Set) :- charger_oracle(paires_dm1), setof(N-L, X^Y^S^o_paires_dm1(N, L, S, X, Y, dans), Set).
paires_dans_de(N, L, Ps) :- findall(X-Y, o_paires_dm1(N, L, _, X, Y, dans), Ps).
exiger_les_trois :- exiger_index(lot2), exiger_index(lot3), exiger_index(suite).
% lot 3 suite v4.2 : l'oracle gelé lignes_m1_statut.tsv (v4.1) ne bouge pas. Le statut final v4.2 s'écrit d'après SPEC_FUSION_M1.md v4.2 § 2.10 : les 12 lignes fusionnées dont la forme quotient diverge
% (c9q.out, « quotient div ») passent de compilee(fusionnee) à partielle ; les 37 lignes compilee fusionnées deviennent 25 (fr 16, en 9) (§ 0 et § 2.10).
statut_final_v42(N, L, St) :-
    o_lignes_m1(N, L, _, _, _, _, _, _, F),
    (   F == 'compilee(fusionnee)', \+ o_c9q(N, L, div, _) -> St = compilee ; St = partielle ).
paire_fr(_-fr).
exiger_les_oracles :- forall(member(O, [paires_dm1, c23, lignes_m1, paires_communes, lignes_m1b, marques, tetes, liste_c20_c21, c9f, c9q]), charger_oracle(O)).

% Q_s d'une compilation, ou aucune
qs_ou_aucune(C, F) :- C = compilation(_, _, _, S, _, _, _, _), ( S = requete(_, F0) -> F = F0 ; F = aucune ).

:- begin_tests(index_complet, [condition(base_donnee)]).

% ---- les invariants de la spécification (SPEC_LOT3 § 4 ; SPEC_FUSION_M1 v1 § 4.4, v4 § 4.4)
test(aucune_ligne_ne_passe_de_partielle_a_compilee) :-
    exiger_les_trois,
    findall(N-L-S2-S3-Ss,
            ( ix(suite, N, L, CS), statut_de(CS, Ss), Ss == compilee, ix(lot3, N, L, C3), statut_de(C3, S3), ix_statut(lot2, N, L, S2), ( S3 \== compilee ; S2 \== compilee ) ),
            Vs),
    sans_ecart(partielle_vers_compilee, Vs).
test(la_seule_transition_de_statut_est_compilee_vers_partielle) :-             % P-7 : une partielle ou une non_prise_en_charge garde son statut
    exiger_les_trois,
    findall(N-L-S3-Ss, ( ix(suite, N, L, CS), statut_de(CS, Ss), ix(lot3, N, L, C3), statut_de(C3, S3), Ss \== S3, \+ ( S3 == compilee, Ss == partielle ) ), Vs),
    sans_ecart(transitions_inattendues, Vs).
test(les_types_sont_identiques_et_q_n_est_intacte_sur_toutes_les_lignes) :-       % L-2 : Nec identique avant et après, ligne à ligne, sur toutes les lignes
    exiger_les_trois,
    findall(N-L-Pb, ( ix(suite, N, L, CS), ( ix(lot3, N, L, C3) -> type_et_nec_differents(CS, C3, Pb) ; Pb = ligne_absente_du_lot3 ) ), Vs),
    sans_ecart(q_n_et_type, Vs).
type_et_nec_differents(compilation(_, _, T, _, Ne, _, _, _), compilation(_, _, T3, _, Ne3, _, _, _), Pb) :-
    ( T \== T3 -> Pb = type_modifie ; Ne \== Ne3 -> Pb = q_n_modifiee ).
test(les_lignes_sans_requete_sont_inchangees) :-
    exiger_les_trois,
    findall(N-L, ( ix(lot3, N, L, C3), qs_ou_aucune(C3, aucune), ix(suite, N, L, CS), CS \== C3 ), Vs),
    sans_ecart(lignes_sans_requete_modifiees, Vs).
test(la_fusion_ne_touche_que_d_m1_q_s_change_exactement_sur_les_lignes_dans_le_domaine) :-
    exiger_les_trois, exiger_les_oracles, lignes_dans(Dans),
    findall(N-L-Pb,
            ( ix(suite, N, L, CS), ix(lot3, N, L, C3), qs_ou_aucune(CS, F1), qs_ou_aucune(C3, F0),
              (   memberchk(N-L, Dans)
              ->  ( F0 == aucune -> Pb = ligne_du_domaine_sans_requete ; F1 == F0 -> Pb = ligne_du_domaine_non_fusionnee )
              ;   F1 \== F0, Pb = q_s_changee_hors_du_domaine ) ),
            Vs),
    sans_ecart(q_s_changee, Vs).
test(la_fusion_de_reference_ecrite_ici_egale_q_s_et_les_notes_sur_toutes_les_lignes_fusionnees) :-    % L-1 ; v4.1 § 2.9 (a) : simultanée, notes sur Q0
    exiger_les_trois, exiger_les_oracles, lignes_dans(Dans),
    findall(N-L-Pb,
            ( member(N-L, Dans), ix(lot3, N, L, C3), ix(suite, N, L, CS), qs_ou_aucune(C3, F0), F0 \== aucune, qs_ou_aucune(CS, F1), raisons_de(CS, Rs),
              paires_dans_de(N, L, Ps), spec_fusion(F0, Ps, Att, Notes),
              (   F1 \== Att -> Pb = q_s
              ;   append(_, Notes, Rs) -> fail
              ;   Pb = notes ) ),
            Vs),
    sans_ecart(fusion_de_reference, Vs).
test(les_notes_sont_les_dernieres_raisons_dans_l_ordre_des_meme_de_q0_et_il_y_en_a_une_par_paire) :-
    exiger_les_trois, exiger_les_oracles, lignes_dans(Dans),
    findall(N-L-Pb,
            ( member(N-L, Dans), ix(suite, N, L, CS), raisons_de(CS, Rs), notes_fusion(Rs, Ns), paires_dans_de(N, L, Ps), length(Ps, KP), length(Ns, KN),
              (   KP \== KN -> Pb = nombre_de_notes(KP, KN)
              ;   append(Av, Fin, Rs), Fin == Ns, \+ ( member(R, Av), est_note_fusion(R) ) -> fail
              ;   Pb = notes_pas_a_la_fin ) ),
            Vs),
    sans_ecart(notes_a_la_fin, Vs).
% lot 3 suite v4.2 : L-16 (SPEC_FUSION_M1.md v4.2 § 4.4, K-8 ; L3-22) renomme les variables d'aspect dans les raisons (préfixe a<k>_) : l'ordre et le dédoublonnage des raisons qui citent une variable
% changent sur environ 1 600 lignes, et D5 (SPEC_LOT3 § 2, 17/12) glisse preposition_introuvable(Role) après les raisons de perte de chaque détecteur. Les raisons d'avant sont donc gardées ainsi : celles qui
% ne citent aucune variable, exactement et dans l'ordre (en tête) ; celles qui en citent une, modulo le préfixe d'aspect, comme ensemble. Les nouvelles sont de noms connus et sans doublon.
test(les_raisons_d_avant_sont_gardees_les_nouvelles_sont_a_la_fin_sans_doublon_et_de_noms_connus) :-
    exiger_les_trois,
    findall(N-L-Pb,
            ( ix(suite, N, L, CS), ix(lot3, N, L, C3), raisons_de(CS, Rs1), raisons_de(C3, Rs0), statut_de(C3, S0), statut_de(CS, S1),
              ( S0 == compilee, S1 == partielle -> exclude(est_recuperee, Rs0, Base) ; Base = Rs0 ),
              (   raisons_d_avant_gardees(Base, Rs1, Nouv)
              ->  (   member(R, Nouv), \+ est_nouvelle_connue(R) -> Pb = nouvelle_raison_inconnue(R)
                  ;   maplist(sans_prefixe_aspect, Nouv, NouvS), sort(NouvS, SN), length(NouvS, K1), length(SN, K2), K1 \== K2 -> Pb = doublon_dans_les_nouvelles
                  ;   fail )
              ;   Pb = raisons_d_avant_perdues_ou_reordonnees ) ),
            Vs),
    sans_ecart(raisons_d_avant, Vs).
test(aucun_detecteur_en_defaut_sur_l_index) :-
    exiger_index(suite),
    findall(N-L-R, ( ix(suite, N, L, CS), raisons_de(CS, Rs), member(R, Rs), est_detecteur_en_defaut(R) ), Vs),
    sans_ecart(detecteur_en_defaut, Vs).
test(toute_ligne_qui_porte_une_raison_nouvelle_bloquante_n_est_pas_compilee) :-            % SPEC_LOT3 § 1 : une ligne qui porte une raison n'est pas compilee
    exiger_index(suite),
    findall(N-L-R, ( ix(suite, N, L, CS), statut_de(CS, compilee), raisons_de(CS, Rs), member(R, Rs), est_nouvelle_connue(R), \+ est_note_fusion(R) ), Vs),
    sans_ecart(compilee_avec_raison_bloquante, Vs).
test(l5_aucune_ligne_compilee_n_a_d_atome_meme_ni_de_note_renforcee) :-                       % L-5 (F-28 R1) : après L3-14 et cette étape
    exiger_index(suite),
    findall(N-L, ( ix(suite, N, L, CS), statut_de(CS, compilee), qs_ou_aucune(CS, F), F \== aucune, atomes_de(F, As), member(meme(_, _), As) ), Vs),
    sans_ecart(compilee_avec_meme, Vs),
    findall(N-L, ( ix(suite, N, L, CS), statut_de(CS, compilee), raisons_de(CS, Rs), member(renforcee(_), Rs) ), Vs2),
    sans_ecart(compilee_avec_note_renforcee, Vs2).
test(l6_aucune_ligne_compilee_n_a_de_distincts_entre_deux_variables_reliees_par_une_chaine_de_meme_de_tete) :-
    exiger_index(suite),
    findall(N-L-R, ( ix(suite, N, L, CS), statut_de(CS, compilee), qs_ou_aucune(CS, F), F \== aucune, c23_attendu(F, Rs), member(R, Rs) ), Vs),
    sans_ecart(compilee_insatisfiable, Vs).
test(l12_la_famille_de_chaque_ligne_est_celle_de_sa_suffisante_finale) :-
    exiger_index(suite),
    findall(N-L, ( ix(suite, N, L, compilation(N, L, T, requete(_, F), _, _, _, Fa)), \+ ( requetes_iconclass:famille(T, F, Fa0), Fa0 == Fa ) ), Vs),
    sans_ecart(famille, Vs).
% L-16 (K-8) : « toute variable citée par une raison est dans Q_s, ou elle est le R d'une note ». La lecture littérale échoue sur 20 625 lignes AVANT toute fusion : la raison non_lie([v(e_1_6), ...])
% du lot 2 cite e_1_6 là où Q_s porte a1_e_1_6 (variable d'aspect). L'énoncé est donc borné à ce que la fusion peut changer : une variable qui était dans Q_s avant la suite, qui n'y est plus après,
% et qu'une raison cite, est le R d'une note de la ligne.
test(l16_toute_variable_citee_qui_a_quitte_q_s_est_le_r_d_une_note) :-
    exiger_les_trois,
    findall(N-L-V,
            ( ix(suite, N, L, CS), ix(lot3, N, L, C3), qs_ou_aucune(CS, F1), qs_ou_aucune(C3, F0), F1 \== aucune, F0 \== aucune,
              variables_de(F0, V0), variables_de(F1, V1), raisons_de(CS, Rs),
              findall(R, member(apposition_fusionnee(_, R, _), Rs), Rn),
              member(V, V0), \+ memberchk(V, V1),
              member(Raison, Rs), \+ est_note_fusion(Raison), sub_term(V2, Raison), V2 == V, \+ memberchk(V, Rn) ),
            Vs),
    sans_ecart(variable_citee_absente, Vs).
test(l16_les_variables_retirees_sont_exactement_les_r_des_notes) :-
    exiger_les_trois,
    findall(N-L-Pb,
            ( ix(suite, N, L, CS), ix(lot3, N, L, C3), qs_ou_aucune(CS, F1), qs_ou_aucune(C3, F0), F1 \== aucune, F0 \== aucune,
              variables_de(F0, V0), variables_de(F1, V1), raisons_de(CS, Rs), findall(R, member(apposition_fusionnee(_, R, _), Rs), Rn0), sort(Rn0, Rn),
              findall(V, ( member(V, V0), \+ memberchk(V, V1) ), Perdues0), sort(Perdues0, Perdues),
              Perdues \== Rn, Pb = perdues(Perdues)-notes(Rn) ),
            Vs),
    sans_ecart(variables_perdues, Vs).
test(les_atomes_de_q_s_de_toute_ligne_fusionnee_restent_bien_formes) :-
    exiger_index(suite), lignes_dans(Dans),
    findall(N-L-Es, ( member(N-L, Dans), ix(suite, N, L, compilation(_, _, _, requete(Id, F), _, _, _, _)), requetes:bien_formee(requete(Id, F), Es), Es \== [] ), Vs),
    sans_ecart(bien_formee, Vs).

% ---- les comptes de la spécification
test(les_comptes_de_c22_1337_lignes_fr_753_en_584) :-               % SPEC_LOT3 § 7 : sur les lignes compilee après lot 2, comptées avant C20 et C21
    exiger_index(lot2), exiger_index(suite),
    findall(N-L, ( ix_statut(lot2, N, L, compilee), ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, genitif_de_nom_d_action) ), Ls0), sort(Ls0, Ls),
    length(Ls, K), assertion(K == 1337),
    findall(N, member(N-fr, Ls), Fr), length(Fr, KFr), assertion(KFr == 753),
    findall(N, member(N-en, Ls), En), length(En, KEn), assertion(KEn == 584).
test(les_comptes_de_c23_15_compilee_341_partielle_8_non_prise_en_charge) :-          % SPEC_FUSION_M1 § 3.3 (statuts de l'index après lot 2)
    exiger_index(lot2), exiger_index(suite),
    findall(N-L-S2, ( ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, suffisante_insatisfiable), ix_statut(lot2, N, L, S2) ), Ls0), sort(Ls0, Ls),
    length(Ls, K), assertion(K == 364),
    findall(x, member(_-_-compilee, Ls), C), length(C, KC), assertion(KC == 15),
    findall(x, member(_-_-partielle, Ls), P), length(P, KP), assertion(KP == 341),
    findall(x, member(_-_-non_prise_en_charge, Ls), U), length(U, KU), assertion(KU == 8),
    findall(x, member(_-fr-compilee, Ls), Cf), length(Cf, KCf), assertion(KCf == 5),
    findall(x, member(_-en-compilee, Ls), Ce), length(Ce, KCe), assertion(KCe == 10).
test(les_comptes_de_la_fusion_1024_lignes_57_compilee_894_partielle_73_non_prise_en_charge) :-      % SPEC_FUSION_M1 § 0 (v4)
    exiger_index(lot2), exiger_index(suite),
    findall(N-L-S2, ( ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, apposition_fusionnee), ix_statut(lot2, N, L, S2) ), Ls0), sort(Ls0, Ls),
    length(Ls, K), assertion(K == 1024),
    findall(x, member(_-_-compilee, Ls), C), length(C, KC), assertion(KC == 57),
    findall(x, member(_-_-partielle, Ls), P), length(P, KP), assertion(KP == 894),
    findall(x, member(_-_-non_prise_en_charge, Ls), U), length(U, KU), assertion(KU == 73).
test(les_lignes_a_plusieurs_paires_54_dont_52_a_deux_paires_et_2_a_trois) :-                 % v4.1 § 2.9 (a)
    exiger_index(suite),
    findall(K, ( ix(suite, _, _, CS), raisons_de(CS, Rs), notes_fusion(Rs, Ns), Ns \== [], length(Ns, K) ), Ks),
    include(<(1), Ks, Multi), length(Multi, NM), assertion(NM == 54),
    include(==(2), Multi, D2), length(D2, N2), assertion(N2 == 52),
    include(==(3), Multi, D3), length(D3, N3), assertion(N3 == 2).
test(l8_la_compilee_finale_est_celle_de_la_difference_des_oracles) :-            % différentiel d'ensembles : la compilee après lot 2 moins les lignes que chaque oracle écarte
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    findall(N-L, ix_statut(lot2, N, L, compilee), C2), sort(C2, S2),
    findall(N-L, o_liste_c20_c21(N, L), A1), findall(N-L, o_marque(_, N, L, 1), A2), findall(N-L, o_c23(N, L, compilee, _), A3),
    findall(N-L, ( o_lignes_m1b(N, L, Cl), memberchk(Cl, [dans_d, hors_d]) ), A4),
    findall(N-L, ( o_lignes_m1(N, L, _, _, _, _, _, _, F), F \== 'compilee(fusionnee)' ), A5),
    % lot 3 suite v4.2 : le quotient C9 (SPEC_FUSION_M1.md v4.2 § 2.10) écarte les deux lignes de toute notation dont la forme quotient diverge (c9f.out, colonne bq)
    findall(N-L, ( o_c9f(N, _, _, _, _, _, div, _), member(L, [en, fr]) ), A6),
    append([A1, A2, A3, A4, A5, A6], Ecartees0), sort(Ecartees0, Ecartees),
    ord_subtract(S2, Ecartees, Attendu),
    findall(N-L, ( ix(suite, N, L, CS), statut_de(CS, compilee) ), Obt0), sort(Obt0, Obtenu),
    ord_subtract(Attendu, Obtenu, Manquantes), ord_subtract(Obtenu, Attendu, EnPlus),
    length(Attendu, KA), length(Obtenu, KO), msg("test_lot3_suite_spec : compilee attendue ~d, obtenue ~d~n", [KA, KO]),
    (   Manquantes == [], EnPlus == [] -> true
    ;   premiers(8, Manquantes, M8), premiers(8, EnPlus, E8), msg("compilee : manquantes ~q ; en trop ~q~n", [M8, E8]), fail ),
    true.

:- end_tests(index_complet).

% ================================================================================================================================
% L'index complet : les différentiels contre chaque oracle
% ================================================================================================================================

% les paires d'une raison identite_hors_domaine(X, Y) ou d'une note, de la ligne de l'index de la suite
identites_de(Rs, Ps) :- findall(X-Y, member(identite_hors_domaine(X, Y), Rs), Ps0), sort(Ps0, Ps).
paire_nl(A-B, S) :- msort([A, B], S).

:- begin_tests(index_oracles, [condition(base_donnee)]).

% ---- D_M1 : paires_D_M1.tsv (4 404 paires, tout statut), gelé (v4) : une paire est fusionnée ssi « dans », sinon elle porte identite_hors_domaine(X, Y) dans l'ordre du libellé
test(d_m1_les_paires_de_l_oracle_leurs_lignes_sont_celles_de_l_index_lot2) :-
    exiger_index(lot2), exiger_les_oracles,
    aggregate_all(count, o_paires_dm1(_, _, _, _, _, _), K), assertion(K > 4000),
    findall(N-L-S-S2, ( o_paires_dm1(N, L, S, _, _, _), ( ix_statut(lot2, N, L, S2) -> true ; S2 = absente ), S \== S2 ), Vs),
    sans_ecart(statuts_de_l_oracle_contre_l_index_lot2, Vs).
test(d_m1_chaque_paire_dans_est_fusionnee_et_chaque_paire_hors_porte_identite_hors_domaine) :-
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-X-Y-Dom-D,
            ( o_paires_dm1(N, L, _, X, Y, Dom), ix(suite, N, L, CS), raisons_de(CS, Rs),
              (   Dom == dans -> ( member(apposition_fusionnee(G, R, _), Rs), paire_nl(G-R, S), paire_nl(X-Y, S) -> fail ; D = pas_de_note )
              ;   ( memberchk(identite_hors_domaine(X, Y), Rs) -> fail ; D = pas_d_identite )
              ) ),
            Vs),
    sans_ecart(d_m1_paires, Vs).
test(d_m1_aucune_note_ni_identite_en_dehors_des_paires_de_l_oracle) :-
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-R,
            ( ix(suite, N, L, CS), raisons_de(CS, Rs), member(R, Rs), nonvar(R),
              (   R = apposition_fusionnee(G, Rr, _), \+ ( o_paires_dm1(N, L, _, X, Y, dans), paire_nl(X-Y, S), paire_nl(G-Rr, S) ) -> true
              ;   R = identite_hors_domaine(X, Y), \+ o_paires_dm1(N, L, _, X, Y, hors), \+ o_paires_communes(N, L, _, X, Y, _) -> true ) ),
            Vs),
    sans_ecart(raisons_hors_oracle, Vs).
test(d_m1_g_porte_les_type_et_r_les_nom_dans_la_note) :-             % v1 § 2.2 pt 1 : G = côté T, R = côté N
    exiger_index(lot3), exiger_index(suite), exiger_les_oracles,
    findall(N-L-G-R,
            ( ix(suite, N, L, CS), ix(lot3, N, L, C3), raisons_de(CS, Rs), member(apposition_fusionnee(G, R, _), Rs), qs_ou_aucune(C3, F0), atomes_de(F0, As0),
              \+ ( memberchk(type(v(G), _), As0), memberchk(nom(v(R), _), As0), \+ memberchk(nom(v(G), _), As0), \+ memberchk(type(v(R), _), As0) ) ),
            Vs),
    sans_ecart(cotes_t_et_n, Vs).

% ---- C23 : c23.tsv (364 lignes, 427 témoins), gelé
test(c23_les_lignes_et_les_paires_de_l_index_sont_celles_de_l_oracle) :-
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    aggregate_all(count, o_c23(_, _, _, _), K), assertion(K == 427),
    setof(N-L, S^T^o_c23(N, L, S, T), Orc),
    findall(N-L, ( ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, suffisante_insatisfiable) ), Ix0), sort(Ix0, Ix),
    ord_subtract(Orc, Ix, Manq), ord_subtract(Ix, Orc, Plus),
    (   Manq == [], Plus == [] -> true ; premiers(8, Manq, M), premiers(8, Plus, P), msg("c23 : manquantes ~q, en trop ~q~n", [M, P]), fail ),
    findall(N-L-Pb,
            ( member(N-L, Orc),
              findall(S, ( o_c23(N, L, _, T), T =.. [_, A, B], paire_nl(A-B, S) ), Ts0), sort(Ts0, Ts),
              ix(suite, N, L, CS), raisons_de(CS, Rs), findall(S, ( member(suffisante_insatisfiable(X, Y), Rs), paire_nl(X-Y, S) ), Rr0), sort(Rr0, Rr),
              Ts \== Rr, Pb = temoins(Ts)-raisons(Rr) ),
            Vs),
    sans_ecart(c23_temoins, Vs).
test(c23_le_statut_de_chaque_ligne_est_celui_de_l_oracle_d_apres_lot2) :-
    exiger_index(lot2), exiger_les_oracles,
    findall(N-L-S-S2, ( o_c23(N, L, S, _), ( ix_statut(lot2, N, L, S2) -> true ; S2 = absente ), S \== S2 ), Vs),
    sans_ecart(c23_statuts, Vs).

% ---- C22 : cstar_marques.tsv (2 955 relations) et relations_tetes.pl, gelés ; cstar.pl en oracle de lemme
test(c22_les_lignes_marquees_de_l_oracle_sont_celles_de_l_index_lot2_compilee) :-
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    aggregate_all(count, o_marque(_, _, _, _), K), assertion(K == 2955),
    aggregate_all(count, o_marque(_, _, _, 1), K1), assertion(K1 == 1416),
    findall(N-L, o_marque(_, N, L, 1), O0), sort(O0, Orc), length(Orc, KL), assertion(KL == 1337),
    findall(N-L, ( ix_statut(lot2, N, L, compilee), ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, genitif_de_nom_d_action) ), Ix0), sort(Ix0, Ix),
    ord_subtract(Orc, Ix, Manq), ord_subtract(Ix, Orc, Plus),
    (   Manq == [], Plus == [] -> true ; premiers(8, Manq, M), premiers(8, Plus, P), msg("c22 : manquantes ~q, en trop ~q~n", [M, P]), fail ).
test(c22_par_relation_le_nombre_de_raisons_d_une_ligne_est_celui_des_relations_marquees) :-
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-Pb,
            ( setof(N-L, Num^M^o_marque(Num, N, L, M), Ls0), member(N-L, Ls0),
              aggregate_all(count, o_marque(_, N, L, 1), KO),
              ix(suite, N, L, CS), raisons_de(CS, Rs), findall(R, ( member(R, Rs), nonvar(R), R = genitif_de_nom_d_action(_, _) ), Cs), length(Cs, KE), KO \== KE, Pb = oracle(KO)-moteur(KE) ),
            Vs0),
    sort(Vs0, Vs),
    sans_ecart(c22_relations, Vs).
test(c22_toute_ligne_de_l_index_lot3_selon_cstar_pl_sur_sa_q_s_toutes_les_langues_tous_les_statuts) :-      % P-7 : la raison passe aussi sur partielle et non_prise_en_charge
    exiger_index(lot2), exiger_index(lot3), exiger_index(suite), charger_cstar,
    findall(N-L-Pb,
            ( ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As), genitif_attendu(L, As, Att, Ig),
              ix(suite, N, L, CS), raisons_de(CS, Rs),
              findall(R, ( member(R, Rs), nonvar(R), R = genitif_de_nom_d_action(Nn, _), \+ memberchk(Nn-_, Ig) ), Obt0), sort(Obt0, Obt),
              renommer_r_en_g(Rs, Att, AttK), sort(AttK, AttS),          % lot 3 suite v4.2 : K-7 (D3) : une raison de la suite ne cite pas la variable R retirée par la fusion : elle cite G
              (   Obt \== AttS -> Pb = attendu(AttS)-obtenu(Obt)
              ;   Ig \== [], ix_statut(lot2, N, L, compilee) -> Pb = lemme_hors_oracle_sur_une_ligne_compilee(Ig) ) ),
            Vs0),
    sort(Vs0, Vs),
    aggregate_all(count, ( ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As), genitif_attendu(L, As, _, [_|_]) ), KIg),
    msg("test_lot3_suite_spec : c22 par ligne : ~d ligne(s) ont une tete que l'oracle ne peut pas juger (lemme hors de son domaine ou plusieurs types), ignorees~n", [KIg]),
    sans_ecart(c22_par_ligne, Vs).
test(c22_aucune_tete_a_plusieurs_types_dans_l_index) :-             % la spécification est muette sur ce cas : on vérifie qu'il n'a pas à être tranché
    exiger_index(lot3),
    findall(N-L-V, ( ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As), member(relation(v(V), P, _), As), prepositions_c22(Ps), memberchk(P, Ps), types_de(As, V, [_, _|_]) ), Vs0),
    sort(Vs0, Vs), sans_ecart(tetes_a_plusieurs_types, Vs).
test(c22_les_tetes_de_l_oracle_relations_tetes_sont_les_lemmes_des_types_de_l_index_lot2) :-
    exiger_index(lot3), exiger_les_oracles,
    findall(Num-N-L-Lem, ( o_tete(Num, N, L, Lem), Lem \== '', ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As), \+ ( member(type(v(_), T), As), T == Lem ) ), Vs0),
    sort(Vs0, Vs), sans_ecart(tetes_de_l_oracle_absentes_de_q_s, Vs).

% ---- L3-14 : lignes_m1b_compilee_apres_lot2.tsv (193 lignes) et paires_communes_tout_statut.tsv (4 177 paires, 147 dans D)
test(l3_14_les_comptes_193_lignes_116_dans_d_75_hors_d_2_hors_f34_nom_et_4177_paires_147_dans_d) :-
    exiger_les_oracles,
    aggregate_all(count, o_lignes_m1b(_, _, _), K), assertion(K == 193),
    aggregate_all(count, o_lignes_m1b(_, _, dans_d), Kd), assertion(Kd == 116),
    aggregate_all(count, o_lignes_m1b(_, _, hors_d), Kh), assertion(Kh == 75),
    aggregate_all(count, o_lignes_m1b(_, _, hors_f34_nom), Kn), assertion(Kn == 2),
    aggregate_all(count, o_paires_communes(_, _, _, _, _, _), Kp), assertion(Kp == 4177),
    aggregate_all(count, o_paires_communes(_, _, _, _, _, dans_d), Kpd), assertion(Kpd == 147).
test(l3_14_lignes_dans_d_renforcement_non_inscrit_et_partielle) :-          % DECISIONS L3-14 : les lignes de D, avec renforcement_non_inscrit(variantes_virgule)
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    findall(N-L-Pb,
            ( o_lignes_m1b(N, L, dans_d), ix(suite, N, L, CS), raisons_de(CS, Rs), statut_de(CS, St),
              (   St \== partielle -> Pb = statut(St)
              ;   \+ memberchk(renforcement_non_inscrit(variantes_virgule), Rs) -> Pb = renforcement_absent ) ),
            Vs),
    sans_ecart(l3_14_dans_d, Vs).
test(l3_14_lignes_hors_d_identite_hors_domaine_pour_chaque_paire_hors_et_partielle) :-    % les lignes hors de D, avec identite_hors_domaine(X, Y)
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-Pb,
            ( o_lignes_m1b(N, L, hors_d), ix(suite, N, L, CS), raisons_de(CS, Rs), statut_de(CS, St),
              (   St \== partielle -> Pb = statut(St)
              ;   o_paires_communes(N, L, _, X, Y, Cond), Cond \== dans_d, \+ memberchk(identite_hors_domaine(X, Y), Rs) -> Pb = identite_absente(X-Y) ) ),
            Vs),
    sans_ecart(l3_14_hors_d, Vs).
test(l3_14_toute_paire_commune_hors_de_d_porte_identite_hors_domaine_sur_tout_statut) :-       % L3-7 : « cette raison est émise partout, comme le veut P-7 »
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-X-Y, ( o_paires_communes(N, L, _, X, Y, Cond), Cond \== dans_d, ix(suite, N, L, CS), raisons_de(CS, Rs), \+ memberchk(identite_hors_domaine(X, Y), Rs) ), Vs),
    sans_ecart(l3_14_paires_communes_hors_d, Vs).
test(l3_14_renforcement_non_inscrit_seulement_sur_les_lignes_qui_ont_une_paire_dans_d) :-
    exiger_index(suite), exiger_les_oracles,
    findall(N-L, ( ix(suite, N, L, CS), raisons_de(CS, Rs), memberchk(renforcement_non_inscrit(_), Rs), \+ o_paires_communes(N, L, _, _, _, dans_d) ), Vs),
    sans_ecart(renforcement_sans_paire_dans_d, Vs),
    findall(N-L, ( ix(suite, N, L, CS), raisons_de(CS, Rs), memberchk(renforcement_non_inscrit(R), Rs), R \== variantes_virgule ), Vs2),
    sans_ecart(renforcement_autre_nom, Vs2).
test(l3_14_les_paires_communes_dans_d_ne_recoivent_pas_identite_hors_domaine) :-
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-X-Y, ( o_paires_communes(N, L, _, X, Y, dans_d), ix(suite, N, L, CS), raisons_de(CS, Rs), memberchk(identite_hors_domaine(X, Y), Rs) ), Vs),
    sans_ecart(identite_sur_paire_dans_d, Vs).
test(l3_14_les_lignes_m1b_hors_f34_nom_ne_recoivent_pas_de_raison_l3_14) :-       % « inchangée : paire à nom propre (M1), hors F-34 »
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-R, ( o_lignes_m1b(N, L, hors_f34_nom), ix(suite, N, L, CS), raisons_de(CS, Rs), member(R, Rs), nonvar(R), R = renforcement_non_inscrit(_) ), Vs),
    sans_ecart(m1b_nom_propre, Vs).

% ---- v4.1 : lignes_m1_statut.tsv (les 186 lignes compilee après lot 2 qui ont une paire M1)
test(m1_les_186_lignes_leur_statut_final_et_les_comptes_37_compilee_fr_27_en_10) :-    % v4.1 : 37 (fr 27, en 10) ; v4.2 : 25 (fr 16, en 9)
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    aggregate_all(count, o_lignes_m1(_, _, _, _, _, _, _, _, _), K), assertion(K == 186),
    findall(N-L-Pb,
            ( o_lignes_m1(N, L, _, _, _, _, _, _, _), statut_final_v42(N, L, Attendu), ( ix_statut(lot2, N, L, S2) -> true ; S2 = absente ),
              ix(suite, N, L, CS), statut_de(CS, S),
              (   S2 \== compilee -> Pb = pas_compilee_apres_lot2(S2)
              ;   Attendu == compilee, S \== compilee -> Pb = attendue_compilee(S)
              ;   Attendu \== compilee, S == compilee -> Pb = attendue_partielle ) ),
            Vs),
    sans_ecart(m1_statuts, Vs),
    aggregate_all(count, ( statut_final_v42(N, L, compilee), ix(suite, N, L, CS), statut_de(CS, compilee) ), Kc), assertion(Kc == 25),
    aggregate_all(count, ( statut_final_v42(N, fr, compilee), ix(suite, N, fr, CS), statut_de(CS, compilee) ), Kfr), assertion(Kfr == 16),
    aggregate_all(count, ( statut_final_v42(N, en, compilee), ix(suite, N, en, CS), statut_de(CS, compilee) ), Ken), assertion(Ken == 9),
    % les 12 écarts avec l'oracle gelé v4.1 sont exactement les 12 lignes fusionnées perdues par le quotient (c9q.out), et chacune est fr (11) ou en (1)
    findall(N-L, ( o_lignes_m1(N, L, _, _, _, _, _, _, 'compilee(fusionnee)'), \+ statut_final_v42(N, L, compilee) ), Ecarts0), sort(Ecarts0, Ecarts),
    findall(N-L, o_c9q(N, L, div, _), Div0), sort(Div0, Div),
    assertion(Ecarts == Div), length(Ecarts, KE), assertion(KE == 12),
    include(paire_fr, Ecarts, EF), length(EF, KEF), assertion(KEF == 11),
    assertion(memberchk('94L3322'-en, Ecarts)),
    % les 12 sont des lignes fusionnées compilee de l'oracle v4.1, et aucune ligne hors de l'oracle n'est signalée par c9q
    forall(member(N-L, Ecarts), ( o_lignes_m1(N, L, _, _, _, _, _, _, F0), assertion(F0 == 'compilee(fusionnee)') )).
test(m1_les_causes_de_chaque_ligne_selon_les_colonnes_de_l_oracle) :-
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-Pb,
            ( o_lignes_m1(N, L, _, Dom, PC, C2021, C22, C23, _), ix(suite, N, L, CS), raisons_de(CS, Rs),
              (   C2021 \== '', \+ a_raison(Rs, relation_generalisee) -> Pb = c20_c21_absente
              ;   C2021 == '', a_raison(Rs, relation_generalisee) -> Pb = c20_c21_en_trop
              ;   C22 == oui, \+ a_raison(Rs, genitif_de_nom_d_action) -> Pb = c22_absente
              ;   C22 \== oui, a_raison(Rs, genitif_de_nom_d_action) -> Pb = c22_en_trop
              ;   C23 == oui, \+ a_raison(Rs, suffisante_insatisfiable) -> Pb = c23_absente
              ;   C23 \== oui, a_raison(Rs, suffisante_insatisfiable) -> Pb = c23_en_trop
              ;   Dom == dans, notes_fusion(Rs, []) -> Pb = note_absente
              ;   Dom == dans, memberchk(identite_hors_domaine(X, Y), Rs), o_paires_dm1(N, L, _, X, Y, _) -> Pb = identite_sur_ligne_dans
              ;   Dom == hors, \+ ( member(identite_hors_domaine(X, Y), Rs), o_paires_dm1(N, L, _, X, Y, hors) ) -> Pb = identite_absente
              ;   Dom == mixte, ( notes_fusion(Rs, []) ; \+ ( member(identite_hors_domaine(X, Y), Rs), o_paires_dm1(N, L, _, X, Y, hors) ) ) -> Pb = mixte_incomplete
              ;   PC == non, member(R, Rs), nonvar(R), ( R = renforcement_non_inscrit(_) ; R = identite_hors_domaine(X, Y), o_paires_communes(N, L, _, X, Y, _) ) -> Pb = l3_14_en_trop
              ;   PC == oui, \+ o_lignes_m1b(N, L, hors_f34_nom), \+ ( member(R, Rs), nonvar(R), ( R = renforcement_non_inscrit(_) ; R = identite_hors_domaine(X, Y), o_paires_communes(N, L, _, X, Y, _) ) ) -> Pb = l3_14_absente ) ),
            Vs),
    sans_ecart(m1_causes, Vs).
test(m1_les_61_lignes_partielles_par_identite_hors_domaine_seule_fr_34_en_27) :-         % SPEC_FUSION_M1 § 0 : la seule cause de la sortie de compilee est identite_hors_domaine
    exiger_index(suite), exiger_les_oracles,
    findall(L, ( o_lignes_m1(N, L, _, hors, non, '', '', '', _), ix(suite, N, L, CS), statut_de(CS, partielle) ), Ls),
    length(Ls, K), assertion(K == 61),
    include(==(fr), Ls, Fr), length(Fr, KFr), assertion(KFr == 34),
    include(==(en), Ls, En), length(En, KEn), assertion(KEn == 27).
test(m1_la_ligne_mixte_barlaam_et_josaphat_une_paire_fusionnee_une_paire_hors) :-         % v4.1 § 2.9 (b)
    exiger_index(suite), exiger_les_oracles,
    findall(N1, ( o_lignes_m1(N1, en, _, mixte, _, _, _, _, _) ), Ns), assertion(Ns == ['11H(BARLAAM & JOSAPHAT)31']),
    Ns = [Nm], ix(suite, Nm, en, CS), raisons_de(CS, Rs), statut_de(CS, St), assertion(St == partielle),
    notes_fusion(Rs, Notes), assertion(length(Notes, 1)),
    findall(X-Y, member(identite_hors_domaine(X, Y), Rs), Is), assertion(Is \== []),
    findall(X-Y, o_paires_dm1(Nm, en, _, X, Y, dans), PD), assertion(length(PD, 1)),
    findall(X-Y, o_paires_dm1(Nm, en, _, X, Y, hors), PH), assertion(length(PH, 1)),
    assertion(a_raison(Rs, genitif_de_nom_d_action)).

:- end_tests(index_oracles).

% ================================================================================================================================
% Les lignes réelles citées par la spécification (index de la suite ; l'index du lot 3 est l'état d'avant)
% ================================================================================================================================

ligne_reelle(N, L, C3, CS) :- ix(lot3, N, L, C3), ix(suite, N, L, CS), !.
nec_formule(compilation(_, _, _, _, requete(_, F), _, _, _), F).
statut_final_oracle(N, L, St) :- statut_final_v42(N, L, St).        % lot 3 suite v4.2 : le statut final de v4.1 (TSV gelé) corrigé du quotient C9 (SPEC_FUSION_M1.md v4.2 § 2.10)

% les lignes N de la spécification : « hors de D_M1 » (SPEC_FUSION_M1.md § 4.2) ; Variables = X, Y quand la spécification les donne
ligne_hors('71R31', en, e_1_3-e_1_7).            % N1
ligne_hors('73F2236', en, e_1_2-e_1_8).          % N2
ligne_hors('94R21', fr, e_1_2-e_1_7).            % N3
ligne_hors('92N63', en, e_1_1-e_1_3).            % N4
ligne_hors('92B421', en, e_1_3-e_1_7).           % N5
ligne_hors('73F223352', fr, e_1_4-e_1_6).        % N6
ligne_hors('11I62(AARON)2', fr, _).              % N4bis
ligne_hors('94L421', fr, _).                     % N19
ligne_hors('71C1291', fr, _).                    % N20
ligne_hors('71R321', fr, _).                     % N21
ligne_hors('11H(ANTONY OF PADUA)51', en, _).     % N22
ligne_hors('73E376', en, _).                     % N23
ligne_hors('73F28611', fr, _).                   % N24
ligne_hors('71F832', fr, _).                     % N25
ligne_hors('97I2', fr, _).                       % N26
ligne_hors('73B531', en, _).                     % N27
ligne_hors('71E1313', fr, _).                    % N28
ligne_hors('92L32(CORYCIA)', en, _).             % N35
ligne_hors('92L32(AMALTHEA)', en, _).            % N36
ligne_hors('94R21', en, _).                      % N37
ligne_hors('73E22', fr, _).                      % N38
ligne_hors('46C2891', fr, _).                    % N38
ligne_hors('96B62', fr, _).                      % N45

:- begin_tests(lignes_reelles, [condition(base_donnee)]).

test(p1_71k421_fr_la_q_s_la_note_la_nec_la_famille_exactes_de_la_specification) :-
    exiger_index(lot3), exiger_index(suite),
    ligne_reelle('71K421', fr, C3, CS),
    qs_ou_aucune(C3, F0), q_p1_avant(Av), assertion(F0 == Av),                         % l'état d'avant porte le meme
    CS = compilation(_, _, T, requete(_, F), Ne, St, Rs, Fa), q_p1_apres(Ap), assertion(F == Ap),
    nec_p1(requete(_, Fn)), Ne = requete(_, Fn1), assertion(Fn1 == Fn),
    % lot 3 suite v4.2 : C9F-1 (SPEC_FUSION_M1.md v4.2 § 2.10) : 71K421 fr reçoit divergence_des_langues_apres_fusion, placée avant la note, et passe partielle (jumelle en : un référent de plus)
    assertion(Rs == [divergence_des_langues_apres_fusion, apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['SALMANASAR']), distincts(v(e_1_3),v(e_1_5))])]),
    assertion(St == partielle), assertion(T == scene), assertion(Fa == scene/1/[[distincts,evenement,nom,role,type]]).
test(p2_73f21461_en_la_q_s_et_la_note) :-
    exiger_index(lot3), exiger_index(suite), exiger_les_oracles,
    ligne_reelle('73F21461', en, _, CS), qs_ou_aucune(CS, F), raisons_de(CS, Rs),
    Apres = et([type(v(e_1_4),maidservant), nom(v(e_1_4),['RHODA']), nom(v(e_1_7),['PETER']), evenement(v(v_1_6),recognize), role(v(v_1_6),agent,v(e_1_4)),
                role(v(v_1_6),patient,v(e_1_7)), distincts(v(e_1_4),v(e_1_7))]),
    assertion(F == Apres),
    assertion(memberchk(apposition_fusionnee(e_1_4, e_1_1, [nom(v(e_1_1),['RHODA']), role(v(v_1_6),agent,v(e_1_1)), distincts(v(e_1_1),v(e_1_7))]), Rs)),
    statut_de(CS, St), ( statut_final_oracle('73F21461', en, Att) -> assertion(St == Att) ; assertion(memberchk(St, [compilee, partielle])) ).
test(p5_98b_marcus_aurelius_51_fr_fusionnee_et_partielle_par_c22) :-
    exiger_index(lot3), exiger_index(suite),
    ligne_reelle('98B(MARCUS AURELIUS)51', fr, C3, CS), raisons_de(CS, Rs), raisons_de(C3, Rs3), statut_de(CS, St),
    assertion(St == partielle), assertion(notes_fusion(Rs, [_|_])), assertion(a_raison(Rs, genitif_de_nom_d_action)),
    assertion(\+ a_raison(Rs3, genitif_de_nom_d_action)).                                % la raison C22 est inchangée par la fusion : posée par la suite, avant elle
test(p10_71z32_fr_et_98b_abdalonymus_51_fr_apposition_fermee_par_une_ponctuation_fusionnee) :-
    exiger_index(suite), exiger_les_oracles,
    forall(member(N, ['71Z32', '98B(ABDALONYMUS)51']),
           (   ix(suite, N, fr, CS), raisons_de(CS, Rs),
               ( notes_fusion(Rs, [_|_]) -> true ; echec_avec_message("~w fr : aucune note de fusion~n", [N]) ) )).
test(les_negatifs_reels_hors_de_d_m1_raison_nommee_q_s_et_q_n_inchangees_ligne_non_compilee) :-
    exiger_index(lot2), exiger_index(lot3), exiger_index(suite),
    findall(N-L-Pb,
            ( ligne_hors(N, L, XY), (   ligne_reelle(N, L, C3, CS) -> true ; Pb = ligne_absente ),
              (   nonvar(Pb) -> true
              ;   raisons_de(CS, Rs), statut_de(CS, St), qs_ou_aucune(CS, F1), qs_ou_aucune(C3, F0), nec_formule(CS, Nc1), nec_formule(C3, Nc0),
                  (   \+ memberchk(identite_hors_domaine(_, _), Rs) -> Pb = pas_d_identite_hors_domaine
                  ;   nonvar(XY), XY = X-Y, \+ memberchk(identite_hors_domaine(X, Y), Rs) -> Pb = identite_attendue(X-Y)
                  ;   Nc1 \== Nc0 -> Pb = q_n_modifiee
                  ;   notes_fusion(Rs, []), F1 \== F0 -> Pb = q_s_changee_sans_note
                  ;   ix_statut(lot2, N, L, compilee), St \== partielle -> Pb = statut(St)
                  ;   fail ) ) ),
            Vs),
    sans_ecart(negatifs_reels, Vs).
test(n6_73f223352_fr_hors_de_d_m1_et_suffisante_insatisfiable) :-
    exiger_index(suite),
    ix(suite, '73F223352', fr, CS), raisons_de(CS, Rs),
    assertion(memberchk(identite_hors_domaine(e_1_4, e_1_6), Rs)), assertion(memberchk(suffisante_insatisfiable(e_1_4, e_1_6), Rs)).
test(c1_73f223352_en_et_fr_et_73f2233_en_la_raison_c23) :-
    exiger_index(suite),
    forall(member(N-L, ['73F223352'-en, '73F223352'-fr, '73F2233'-en]),
           ( ix(suite, N, L, CS), raisons_de(CS, Rs), statut_de(CS, St), assertion(a_raison(Rs, suffisante_insatisfiable)), assertion(St == partielle) )).
test(c6_12i6_en_un_ou_ailleurs_n_empeche_pas_c23) :-
    exiger_index(suite), ix(suite, '12I6', en, CS), raisons_de(CS, Rs), assertion(a_raison(Rs, suffisante_insatisfiable)).
test(c23_lignes_non_compilee_gardent_leur_statut_et_recoivent_la_raison) :-            % P-7 : 341 partielle et 8 non_prise_en_charge
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    findall(N-L-S2-St, ( o_c23(N, L, S2, _), S2 \== compilee, ix(suite, N, L, CS), statut_de(CS, St), St \== S2 ), Vs0), sort(Vs0, Vs),
    sans_ecart(c23_statut_change, Vs).
test(c22_p7_lignes_partielle_et_non_prise_en_charge_recoivent_la_raison_sans_changer_de_statut) :-
    exiger_index(lot2), exiger_index(suite),
    aggregate_all(count, ( ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, genitif_de_nom_d_action), ix_statut(lot2, N, L, partielle) ), KP), assertion(KP > 0),
    aggregate_all(count, ( ix(suite, N, L, CS), raisons_de(CS, Rs), a_raison(Rs, genitif_de_nom_d_action), ix_statut(lot2, N, L, non_prise_en_charge) ), KU), assertion(KU > 0).
test(les_lignes_hors_f34_nom_de_l_oracle_sont_traitees_par_la_fusion_ou_hors_domaine) :-         % lignes_m1b : « inchangée : paire à nom propre (M1), hors F-34 »
    exiger_index(suite), exiger_les_oracles,
    findall(N-L-Pb, ( o_lignes_m1b(N, L, hors_f34_nom), ix(suite, N, L, CS), raisons_de(CS, Rs), \+ ( notes_fusion(Rs, [_|_]) ; memberchk(identite_hors_domaine(_, _), Rs) ), Pb = ni_note_ni_identite ), Vs),
    sans_ecart(hors_f34_nom, Vs).

:- end_tests(lignes_reelles).

% ================================================================================================================================
% La fusion rejouée sur les lectures réelles (OEDIPAMAAS_BASE : libelles_lus) : D_M1 sur la lecture corrigée, ordre, idempotence, index à jour
% ================================================================================================================================

% rejouer(+N, +L, -C0, -C) : la ligne de l'index du lot 3 passe par la fusion seule (la suite ayant posé ses raisons avant, la fusion est EN DERNIER)
rejouer_fusion(N, L, C0, C) :- ix(lot3, N, L, C0), fusion_seule(C0, C).
lignes_de_l_oracle(Ls) :- setof(N-L, S^X^Y^D^o_paires_dm1(N, L, S, X, Y, D), Ls).

% ================================================================================================================================
% lot 3 suite v4.2 : le quotient C9 (SPEC_FUSION_M1.md v4.2 § 2.10, DECISIONS L3-20 et L3-22) : lignes synthétiques
% ================================================================================================================================
%
% La règle : sur toute notation qui a une suffisante dans les deux langues (compilee ou partielle) et dont une ligne porte apposition_fusionnee(_, _, _), on compare les signatures quotient
% (genre, nombre de classes du graphe des meme sur les variables de Q_s, présence d'un relation ou d'un role). Si elles diffèrent, les deux lignes reçoivent divergence_des_langues_apres_fusion,
% placée avant les notes ; une compilee devient partielle. Rejouer la règle ne change rien (C9F-5). Les cas de la spécification sont C9F-1 à C9F-7.

% une notation à deux lignes : la ligne française fusionnée (la ligne P1 de la spécification : e_1_3 retiré, remplacé par e_1_2) et la ligne anglaise donnée
q_p1_en_avec_meme(F) :- q_p1_avant(F).                            % même structure qu'avant la fusion, avec un meme non fusionné : 3 classes de variables
q_p1_en_sans_meme(et([type(v(e_1_2),roi), nom(v(e_1_3),['SALMANASAR']), nom(v(e_1_5),['SAMARIE']), evenement(v(v_1_4),assiéger),
                      role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_5)), distincts(v(e_1_3),v(e_1_5))])).        % le même texte sans meme : 4 classes, un référent de plus que la fusion
notation_p1_fusionnee(StFr, StEn, FEn, [Cen, Cfr]) :-
    ligne_p1(compilee, [], C0), fusion_seule(C0, C1),
    C1 = compilation(N, fr, T, S, Ne, _, Rs, Fa), Cfr = compilation(N, fr, T, S, Ne, StFr, Rs, Fa),
    nec_p1(requete(_, Fn)),
    Cen = compilation(N, en, scene, requete(N, FEn), requete(N, Fn), StEn, [], scene/1/[[distincts,evenement,meme,nom,role,type]]).
quotient(Cs0, Cs) :- fusion_apposition:corriger_divergence_apres_fusion(Cs0, Cs).
a_la_raison_c9(C) :- raisons_de(C, Rs), memberchk(divergence_des_langues_apres_fusion, Rs).

:- begin_tests(quotient_c9_synthetique, [condition(base_donnee), setup(charger_ressources)]).

test(c9f_1_une_jumelle_a_un_referent_de_plus_les_deux_lignes_recoivent_la_raison_et_la_compilee_devient_partielle) :-    % groupe B : C9F-1, C9F-4
    notation_p1_fusionnee(compilee, compilee, FEn, Cs0), q_p1_en_sans_meme(FEn), quotient(Cs0, [Cen, Cfr]),
    forall(member(C, [Cen, Cfr]), ( assertion(a_la_raison_c9(C)), statut_de(C, St), assertion(St == partielle) )).
test(c9f_1_la_raison_est_posee_avant_la_note_et_la_note_reste_la_derniere) :-       % L3-22 pt 2 : « les notes restent les dernières raisons »
    notation_p1_fusionnee(compilee, compilee, FEn, Cs0), q_p1_en_sans_meme(FEn), quotient(Cs0, [_, Cfr]), raisons_de(Cfr, Rs),
    assertion(Rs = [divergence_des_langues_apres_fusion, apposition_fusionnee(_, _, _)]).
test(c9f_1_q_s_q_n_type_et_famille_ne_changent_pas) :-
    notation_p1_fusionnee(compilee, compilee, FEn, Cs0), q_p1_en_sans_meme(FEn), quotient(Cs0, Cs),
    forall(( member(C0, Cs0), member(C, Cs), C0 = compilation(_, L, T, S, Ne, _, _, Fa), C = compilation(_, L, T1, S1, Ne1, _, _, Fa1) ),
           assertion(T-S-Ne-Fa == T1-S1-Ne1-Fa1)).
test(c9f_2_groupe_a_la_jumelle_a_le_meme_nombre_de_referents_avec_un_meme_non_fusionne_pas_de_raison) :-         % C9F-2 / C9F-7 (71O14 fr)
    notation_p1_fusionnee(compilee, compilee, FEn, Cs0), q_p1_en_avec_meme(FEn), quotient(Cs0, Cs),
    assertion(Cs == Cs0),
    forall(member(C, Cs), ( \+ a_la_raison_c9(C), statut_de(C, St), assertion(St == compilee) )).
test(c9f_3_deux_langues_fusionnees_dont_les_formes_quotient_different_les_deux_recoivent_la_raison) :-         % 94L3322 en : les deux langues fusionnées ; seule la forme quotient voit la divergence
    notation_p1_fusionnee(compilee, compilee, _, [Cen0, Cfr]), q_p1_en_sans_meme(FEn),
    Cen0 = compilation(N, en, T, requete(Id, _), Ne, St, _, Fa),
    Cen = compilation(N, en, T, requete(Id, FEn), Ne, St, [apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3), ['SALMANASAR'])])], Fa),
    quotient([Cen, Cfr], Cs), forall(member(C, Cs), ( assertion(a_la_raison_c9(C)), statut_de(C, S1), assertion(S1 == partielle) )).
test(c9f_5_rejouer_la_regle_ne_change_rien) :-
    notation_p1_fusionnee(compilee, compilee, FEn, Cs0), q_p1_en_sans_meme(FEn), quotient(Cs0, Cs1), quotient(Cs1, Cs2), assertion(Cs1 == Cs2),
    forall(member(C, Cs2), ( raisons_de(C, Rs), include(==(divergence_des_langues_apres_fusion), Rs, Ds), assertion(length(Ds, 1)) )).
test(c9f_6_sur_une_notation_sans_fusion_aucune_raison_meme_si_les_signatures_different) :-
    notation_p1_fusionnee(compilee, compilee, FEn, [Cen, Cfr0]), q_p1_en_sans_meme(FEn),
    Cfr0 = compilation(N, fr, T, requete(Id, _), Ne, St, _, Fa), q_p1_avant(Av),
    Cfr = compilation(N, fr, T, requete(Id, Av), Ne, St, [], Fa),                    % ni note ni fusion : 3 classes en fr, 4 en en
    quotient([Cen, Cfr], Cs), assertion(Cs == [Cen, Cfr]).
test(c9f_6_une_langue_sans_suffisante_pas_de_raison) :-         % la règle demande une suffisante (compilee ou partielle) dans LES DEUX langues
    notation_p1_fusionnee(compilee, non_prise_en_charge, FEn, [Cen, Cfr]), q_p1_en_sans_meme(FEn),
    quotient([Cen, Cfr], Cs), assertion(Cs == [Cen, Cfr]).
test(c9f_une_partielle_recoit_la_raison_sans_changer_de_statut_et_une_compilee_devient_partielle) :-          % P-7 : la raison passe aussi sur partielle
    notation_p1_fusionnee(partielle, compilee, FEn, Cs0), q_p1_en_sans_meme(FEn), quotient(Cs0, [Cen, Cfr]),
    assertion(a_la_raison_c9(Cfr)), statut_de(Cfr, SF), assertion(SF == partielle),
    assertion(a_la_raison_c9(Cen)), statut_de(Cen, SE), assertion(SE == partielle).
test(c9f_deux_partielles_la_raison_est_posee_sans_autre_changement_de_statut) :-
    notation_p1_fusionnee(partielle, partielle, FEn, Cs0), q_p1_en_sans_meme(FEn), quotient(Cs0, Cs),
    forall(member(C, Cs), ( assertion(a_la_raison_c9(C)), statut_de(C, St), assertion(St == partielle) )).
test(c9f_la_note_recuperee_d_une_compilee_devenue_partielle_est_retiree) :-       % P-7 : une compilee qui reçoit une raison bloquante perd la note recuperee(_)
    notation_p1_fusionnee(compilee, compilee, FEn, [Cen0, Cfr]), q_p1_en_sans_meme(FEn),
    Cen0 = compilation(N, en, T, S, Ne, St, _, Fa), Cen1 = compilation(N, en, T, S, Ne, St, [recuperee(test)], Fa),
    quotient([Cen1, Cfr], [Cen, _]), raisons_de(Cen, Rs), assertion(\+ memberchk(recuperee(_), Rs)), assertion(memberchk(divergence_des_langues_apres_fusion, Rs)).
test(c9f_les_genres_ou_et_et_opposes_divergent) :-            % divergence/2 : « genres ou/et opposés »
    notation_p1_fusionnee(compilee, compilee, _, [Cen0, Cfr]), q_p1_avant(et(As)),
    Cen0 = compilation(N, en, T, requete(Id, _), Ne, St, _, Fa), Cen = compilation(N, en, T, requete(Id, ou(As)), Ne, St, [], Fa),
    quotient([Cen, Cfr], Cs), forall(member(C, Cs), assertion(a_la_raison_c9(C))).
test(c9f_la_presence_d_une_relation_ou_d_un_role_differe) :-       % divergence/2 : « présence différente »
    notation_p1_fusionnee(compilee, compilee, _, [Cen0, Cfr]),
    Cen0 = compilation(N, en, T, requete(Id, _), Ne, St, _, Fa),
    Cen = compilation(N, en, T, requete(Id, et([type(v(e_1_2),roi), nom(v(e_1_2),['SALMANASAR']), nom(v(e_1_5),['SAMARIE']), evenement(v(v_1_4),assiéger)])), Ne, St, [], Fa),
    quotient([Cen, Cfr], Cs), forall(member(C, Cs), assertion(a_la_raison_c9(C))).

% lot 3 suite v4.3 : D-1 sur le quotient C9 (DECISIONS L3-23)
test(d1_quotient_une_divergence_sur_une_ligne_d_une_cle_en_double_suffit_dans_tous_les_ordres) :-
    notation_p1_fusionnee(compilee, compilee, _, [Cen0, Cfr]), q_p1_en_avec_meme(Fav), q_p1_en_sans_meme(Fsans),
    Cen0 = compilation(N, en, T, requete(Id, _), Ne, St, _, Fa),
    Cen1 = compilation(N, en, T, requete(Id, Fav), Ne, St, [], Fa), Cen2 = compilation(N, en, T, requete(Id, Fsans), Ne, St, [], Fa),
    resultats_de_tous_les_ordres(quotient_rs, [Cen1, Cen2, Cfr], Rs), sort(Rs, Distincts), assertion(length(Distincts, 1)),
    Distincts = [R], assertion(length(R, 3)),
    forall(member(compilation(_, _, _, _, _, S, Raisons, _), R), ( assertion(memberchk(divergence_des_langues_apres_fusion, Raisons)), assertion(S == partielle) )).
test(d1_quotient_la_ligne_fusionnee_en_double_dont_une_copie_diverge_de_la_jumelle) :-
    notation_p1_fusionnee(compilee, compilee, _, [Cen0, Cfr1]), q_p1_en_avec_meme(Fav), q_p1_en_sans_meme(Fsans),
    Cen0 = compilation(N, en, T, requete(Id, _), Ne, St, _, Fa), Cen = compilation(N, en, T, requete(Id, Fav), Ne, St, [], Fa),
    Cfr1 = compilation(N, fr, Tf, requete(Idf, _), Nef, Stf, _, Faf), Cfr2 = compilation(N, fr, Tf, requete(Idf, Fsans), Nef, Stf, [], Faf),
    resultats_de_tous_les_ordres(quotient_rs, [Cen, Cfr1, Cfr2], Rs), sort(Rs, [R]),
    forall(member(compilation(_, _, _, _, _, _, Raisons, _), R), assertion(memberchk(divergence_des_langues_apres_fusion, Raisons))).
test(d1_quotient_negatif_aucune_copie_ne_diverge_aucune_raison_dans_tous_les_ordres) :-
    notation_p1_fusionnee(compilee, compilee, _, [Cen0, Cfr]), q_p1_en_avec_meme(Fav),
    Cen0 = compilation(N, en, T, requete(Id, _), Ne, St, _, Fa),
    Cen1 = compilation(N, en, T, requete(Id, Fav), Ne, St, [], Fa), Cen2 = compilation(N, en, T, requete(Id, Fav), Ne, St, [], Fa),
    resultats_de_tous_les_ordres(quotient_rs, [Cen1, Cen2, Cfr], Rs), sort(Rs, [R]),
    msort([Cen1, Cen2, Cfr], Att), assertion(R == Att).
:- end_tests(quotient_c9_synthetique).

:- begin_tests(ordre_et_idempotence, [condition(base_donnee), setup(( charger_lectures, charger_oracle_dm1 ))]).

test(d_m1_sur_les_lectures_reelles_la_decision_du_moteur_egale_l_oracle_gele_paire_par_paire) :-
    exiger_index(lot3), exiger_les_oracles, lignes_de_l_oracle(Ls),
    findall(N-L-X-Y-Dom-Pb,
            ( member(N-L, Ls), rejouer_fusion(N, L, _, C), o_paires_dm1(N, L, _, X, Y, Dom), decision_paire(C, X, Y, D0), ( D0 = dans(_, _, _) -> D = dans ; D = D0 ),
              D \== Dom, Pb = moteur(D) ),
            Vs0), sort(Vs0, Vs),
    sans_ecart(d_m1_lectures_reelles, Vs).
test(la_lecture_brute_et_la_lecture_corrigee_donnent_la_meme_decision_sur_les_lignes_ou_elles_different) :-    % L-13 : l'oracle (lecture brute) contre le moteur (lecture corrigée)
    exiger_index(lot3), exiger_les_oracles, lignes_de_l_oracle(Ls),
    findall(N-L-X-Y-Pb,
            ( member(N-L, Ls), ix(lot3, N, L, C3), qs_ou_aucune(C3, F), F \== aucune, raisons_de(C3, Rs3),
              libelles_lus:partie(N, L, 1, _, _, _, Brute), requetes_iconclass:lecture_corrigee(N, L, Corrigee), Brute \== Corrigee,
              o_paires_dm1(N, L, _, X, Y, Dom),
              echecs_oracle(F, Rs3, L, Brute, X, Y, _, _, E), ( E == [] -> Dr = dans ; Dr = hors ), Dr \== Dom, Pb = brute(Dr)-attendu(Dom) ),
            Vs0), sort(Vs0, Vs),
    sans_ecart(brute_contre_corrigee, Vs).
test(la_fusion_rejouee_sur_les_lignes_a_plusieurs_paires_q_s_et_notes_de_la_reference_et_independante_de_l_ordre) :-
    exiger_index(lot3), exiger_les_oracles, lignes_de_l_oracle(Ls),
    findall(N-L-Pb,
            ( member(N-L, Ls), paires_dans_de(N, L, Ps), Ps = [_, _|_], ix(lot3, N, L, C3), C3 = compilation(_, _, _, requete(Id, F0), _, _, _, _),
              rejouer_fusion(N, L, _, compilation(_, _, _, requete(_, F), _, _, Rs, _)), spec_fusion(F0, Ps, Att, NotesAtt),
              inverser_memes(F0, F0i), C3i = C3, C3i = compilation(N, L, T, _, Ne, St, Rs0, Fa),
              fusion_seule(compilation(N, L, T, requete(Id, F0i), Ne, St, Rs0, Fa), compilation(_, _, _, requete(_, Fi), _, _, Ri, _)), spec_fusion(F0i, Ps, _, NotesInv),
              append(_, Nots, Rs), notes_fusion(Rs, Nots),
              (   F \== Att -> Pb = q_s
              ;   notes_fusion(Rs, Ns), Ns \== NotesAtt -> Pb = notes_q0
              ;   Fi \== F -> Pb = q_s_depend_de_l_ordre
              ;   notes_fusion(Ri, Ni), Ni \== NotesInv -> Pb = notes_inverses
              ;   msort(NotesAtt, S1), msort(NotesInv, S2), S1 \== S2 -> Pb = ensemble_des_notes_depend_de_l_ordre
              ;   fail ) ),
            Vs0), sort(Vs0, Vs),
    sans_ecart(plusieurs_paires, Vs),
    aggregate_all(count, ( member(N-L, Ls), paires_dans_de(N, L, [_, _|_]) ), K), assertion(K == 54).
test(l4_la_fusion_rejouee_sur_sa_propre_sortie_rend_la_meme_compilation_sur_toutes_les_lignes_de_l_oracle) :-
    exiger_index(lot3), exiger_les_oracles, lignes_de_l_oracle(Ls),
    findall(N-L, ( member(N-L, Ls), rejouer_fusion(N, L, _, C), fusion_seule(C, C2), C2 \== C ), Vs0), sort(Vs0, Vs),
    sans_ecart(non_idempotente, Vs).
test(la_chaine_complete_rejouee_sur_un_echantillon_egale_la_ligne_de_l_index_de_la_suite) :-        % l'index est celui de ce code (graine fixée) ; sinon : EN ATTENTE DE L'INDEX
    exiger_index(lot3), exiger_index(suite), lignes_dans(Dans),
    graine_fixee(S), set_random(seed(S)),
    findall(N-L, ix(lot3, N, L, _), Tous0), sort(Tous0, Tous), random_permutation(Tous, Perm), length(Echantillon, 1500), append(Echantillon, _, Perm),
    append(Dans, Echantillon, Cles0), sort(Cles0, Cles),
    % lot 3 suite v4.2 : la chaîne part de la notation entière (les deux langues) : D5, la suite, la fusion, puis le quotient C9 (qui compare les deux langues)
    findall(N, member(N-_, Cles), Ns0), sort(Ns0, Ns),
    findall(N-L, ( member(N, Ns), findall(C0, ( member(L0, [en, fr]), ix(lot3, N, L0, C0), C0 = compilation(_, _, _, S0, _, _, _, _), S0 \== aucune ), Cs0), Cs0 \== [],
                   chaine_notation(Cs0, Cs), member(C, Cs), C = compilation(_, L, _, _, _, _, _, _),
                   \+ ( ix(suite, N, L, Ci), compilations_egales_modulo_aspect(Ci, C) ) ), Vs),
    (   Vs == [] -> true
    ;   premiers(8, Vs, V8), msg("test_lot3_suite_spec : EN ATTENTE DE L'INDEX (suite) : ~d ligne(s) rejouees par le code different de l'index (premieres : ~q) : index peut-etre perime~n", [8, V8]), fail ).

:- end_tests(ordre_et_idempotence).

% ================================================================================================================================
% lot 3 suite v4.2 : l'index d'après la suite : D6, K-10, L-16 (forme stricte), quotient C9 (c9f.out, c9q.out)
% ================================================================================================================================

% variables citées par une raison : toute variable nommée e_P_I, v_P_I ou a<k>_e_P_I qui est un atome de la raison ou un argument v(_)
% (un identifiant d'assertion n_e_P_I, cité par construction_negative(A), n'est pas une variable de la requête : il est traité à part, par le test l16_..._identifiants_d_assertion)
variables_citees_par(R, Vs) :- findall(V, ( sub_term(V, R), atom(V), variable_citee(V), \+ sub_atom(V, 0, _, _, n_) ), Vs0), sort(Vs0, Vs).
variables_de_qs_ou_qn(C, Vs) :-
    C = compilation(_, _, _, S, Ne, _, _, _),
    findall(V, ( member(Q, [S, Ne]), nonvar(Q), Q = requete(_, F), sous_variable(F, V) ), Vs0), sort(Vs0, Vs).

:- begin_tests(v42_index).

% ---- D6 (DECISIONS L3-19 : C22 couvre « du », « des », « d' » ; L3-22 : +2 lignes, déjà partielle)
test(d6_les_lignes_que_seules_les_formes_contractees_marquent_sont_2_deja_non_compilee_et_portent_la_raison, [condition(base_donnee)]) :-
    % L3-22 : « D6 ajoute 2 lignes, déjà partielle ». Les lignes dont une raison C22 repose sur une paire (tête, X) reliée seulement par « du », « des » ou « d' » (aucune relation de, of ou 's sur la même paire)
    exiger_index(lot3), exiger_index(suite), charger_cstar,
    findall(N-L,
            ( ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As),
              member(relation(v(H), P, v(X)), As), memberchk(P, [du, des, 'd\'']),
              \+ ( member(relation(v(H), P1, v(X)), As), memberchk(P1, [de, of, '\'s']) ),
              ix(suite, N, L, CS), raisons_de(CS, Rs), renommer_r_en_g(Rs, [genitif_de_nom_d_action(H, X)], [Att]), memberchk(Att, Rs) ),
            Ls0), sort(Ls0, Ls),
    length(Ls, K), assertion(K == 2),
    forall(member(N-L, Ls), ( ix(lot3, N, L, C3), statut_de(C3, S3), assertion(S3 \== compilee), ix(suite, N, L, CS), statut_de(CS, S1), assertion(S1 == S3) )),
    % l'oracle de C* (cstar.pl), là où il sait juger la tête, ne trouve que des lignes de cet ensemble
    findall(N-L,
            ( ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As),
              genitif_attendu([de, of, '\'s'], L, As, Sans, _), genitif_attendu([de, of, '\'s', du, des, 'd\''], L, As, Avec, _), Sans \== Avec ),
            Os0), sort(Os0, Os), ord_subtract(Os, Ls, Hors), assertion(Hors == []).
test(d6_aucune_relation_du_des_d_apostrophe_a_tete_marquee_n_est_sans_raison_dans_l_index, [condition(base_donnee)]) :-
    exiger_index(lot3), exiger_index(suite), charger_cstar,
    findall(N-L-H,
            ( ix(lot3, N, L, C3), qs_ou_aucune(C3, F0), F0 \== aucune, atomes_de(F0, As),
              member(relation(v(H), P, v(X)), As), memberchk(P, [du, des, 'd\'']), types_de(As, H, [T]), atom(T), verdict_lemme(L, T, oui),
              ix(suite, N, L, CS), raisons_de(CS, Rs), \+ memberchk(genitif_de_nom_d_action(H, X), Rs),
              \+ ( member(apposition_fusionnee(G, H, _), Rs), memberchk(genitif_de_nom_d_action(G, X), Rs) ) ),         % K-7 : la raison cite alors G, la variable gardée
            Vs),
    sans_ecart(d6_raison_manquante, Vs).

% ---- K-10 (DECISIONS L3-21 pt 1)
test(k10_aucune_ligne_fusionnee_ne_porte_d_erreur_d_m1_et_aucune_compilee_ne_porte_d_erreur_de_detecteur, [condition(base_donnee)]) :-
    exiger_index(suite),
    findall(N-L-R, ( ix(suite, N, L, CS), raisons_de(CS, Rs), notes_fusion(Rs, [_|_]), member(R, Rs), nonvar(R), ( R = detecteur_en_echec(d_m1) ; R = detecteur_en_erreur(d_m1, _) ) ), V1),
    sans_ecart(fusionnee_avec_erreur_d_m1, V1),
    findall(N-L-R, ( ix(suite, N, L, CS), statut_de(CS, compilee), raisons_de(CS, Rs), member(R, Rs), est_detecteur_en_defaut(R) ), V2),
    sans_ecart(compilee_avec_erreur_de_detecteur, V2).
test(k10_toute_ligne_qui_porte_une_erreur_d_m1_a_la_q_s_du_lot_3, [condition(base_donnee)]) :-          % pas de fusion : Q_s est celle d'avant la suite (la suite ne change pas Q_s)
    exiger_index(lot3), exiger_index(suite),
    findall(N-L, ( ix(suite, N, L, CS), raisons_de(CS, Rs), member(R, Rs), nonvar(R), ( R = detecteur_en_echec(d_m1) ; R = detecteur_en_erreur(d_m1, _) ),
                   ix(lot3, N, L, C3), qs_ou_aucune(CS, F1), qs_ou_aucune(C3, F0), sans_prefixe_aspect(F1, F1s), sans_prefixe_aspect(F0, F0s), F1s \== F0s ), Vs),
    sans_ecart(q_s_changee_sur_erreur_d_m1, Vs).

% ---- L-16 sous sa forme stricte (SPEC_FUSION_M1.md v4.2 § 4.4, K-8 ; L3-22 : « il n'en reste aucune ») : toute variable citée par une raison est dans Q_s, dans Q_n, ou est le R d'une note
% variables_citees_absentes(+Compilation, -Vs) : les variables citées par une raison qui ne sont ni dans Q_s, ni dans Q_n, ni le R d'une note de la ligne
variables_citees_absentes(CS, Vs) :-
    raisons_de(CS, Rs), variables_de_qs_ou_qn(CS, Vq),
    findall(R, member(apposition_fusionnee(_, R, _), Rs), Rn),
    findall(V, ( member(Raison, Rs), variables_citees_par(Raison, Vc), member(V, Vc), \+ memberchk(V, Vq), \+ memberchk(V, Rn) ), Vs0),
    sort(Vs0, Vs).
test(l16_forme_stricte_aucune_raison_ne_cite_une_variable_absente_de_q_s_de_q_n_et_des_r_des_notes, [condition(base_donnee)]) :-
    exiger_index(suite),
    findall(N-L-Vs, ( ix(suite, N, L, CS), variables_citees_absentes(CS, Vs), Vs \== [] ), Vs1),
    sans_ecart(variable_citee_absente_forme_stricte, Vs1).
test(l16_forme_stricte_identifiants_d_assertion_n_e_P_I_sont_les_copies_d_une_variable_de_la_ligne, [condition(base_donnee)]) :-       % construction_negative(n_e_1_7) : l'identifiant d'assertion de la variable e_1_7
    exiger_index(suite),
    findall(N-L-A,
            ( ix(suite, N, L, CS), raisons_de(CS, Rs), variables_de_qs_ou_qn(CS, Vq), findall(R, member(apposition_fusionnee(_, R, _), Rs), Rn),
              member(Raison, Rs), sub_term(A, Raison), atom(A), sub_atom(A, 0, _, _, n_), variable_citee(A), sub_atom(A, 2, _, 0, V),
              \+ memberchk(V, Vq), \+ memberchk(V, Rn) ),
            Vs0), sort(Vs0, Vs),
    sans_ecart(identifiant_d_assertion_sans_variable, Vs).
test(l16_forme_stricte_temoin_negatif_la_variable_nue_d_un_aspect_est_signalee) :-       % le contrôle sait voir le défaut d'avant la correction : non_lie([v(e_1_6)]) alors que Q_s porte a1_e_1_6
    F = et([type(v(a1_e_1_6), roi), nom(v(a1_e_1_6), ['X'])]),
    C = compilation('ZZ1', fr, scene, requete('ZZ1', F), requete('ZZ1', et([])), partielle, [non_lie([v(e_1_6)])], scene/1/[[nom, type]]),
    variables_citees_absentes(C, Vs), assertion(Vs == [e_1_6]).
test(l16_forme_stricte_temoin_positif_la_variable_d_aspect_telle_que_q_s_la_porte_est_acceptee) :-
    F = et([type(v(a1_e_1_6), roi), nom(v(a1_e_1_6), ['X'])]),
    C = compilation('ZZ1', fr, scene, requete('ZZ1', F), requete('ZZ1', et([])), partielle, [non_lie([v(a1_e_1_6)])], scene/1/[[nom, type]]),
    variables_citees_absentes(C, Vs), assertion(Vs == []).
test(l16_forme_stricte_limite_le_r_d_une_note_est_accepte_et_une_autre_variable_retiree_ne_l_est_pas) :-
    F = et([type(v(e_1_2), roi), nom(v(e_1_2), ['X'])]),
    Note = apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3), ['X'])]),
    C1 = compilation('ZZ1', fr, scene, requete('ZZ1', F), requete('ZZ1', et([])), partielle, [non_lie([v(e_1_3)]), Note], scene/1/[[nom, type]]),
    variables_citees_absentes(C1, Vs1), assertion(Vs1 == []),
    C2 = compilation('ZZ1', fr, scene, requete('ZZ1', F), requete('ZZ1', et([])), partielle, [non_lie([v(e_1_4)]), Note], scene/1/[[nom, type]]),
    variables_citees_absentes(C2, Vs2), assertion(Vs2 == [e_1_4]).

% ---- le quotient C9 (SPEC_FUSION_M1.md v4.2 § 2.10) sur l'index
test(c9f_les_lignes_qui_portent_la_raison_sont_les_deux_langues_des_448_notations_bq_div, [condition(base_donnee)]) :-
    exiger_index(suite), exiger_les_oracles,
    aggregate_all(count, o_c9f(_, _, _, _, _, _, _, _), KT), assertion(KT == 734),
    findall(N, o_c9f(N, _, _, _, _, _, div, _), Ns0), sort(Ns0, Ns), length(Ns, KN), assertion(KN == 448),
    findall(N-L, ( member(N, Ns), member(L, [en, fr]) ), Att0), sort(Att0, Att), length(Att, KA), assertion(KA == 896),
    findall(N-L, ( ix(suite, N, L, CS), a_la_raison_c9(CS) ), Obt0), sort(Obt0, Obt),
    ord_subtract(Att, Obt, Manq), ord_subtract(Obt, Att, Plus),
    (   Manq == [], Plus == [] -> true ; premiers(8, Manq, M), premiers(8, Plus, P), msg("c9f : manquantes ~q ; en trop ~q~n", [M, P]), fail ).
test(c9f_aucune_notation_sans_fusion_ni_sans_suffisante_dans_les_deux_langues_ne_porte_la_raison, [condition(base_donnee)]) :-       % C9F-6 : la règle vise les notations à fusion avec une suffisante dans les deux langues
    exiger_index(suite), exiger_les_oracles,
    findall(N-L, ( ix(suite, N, L, CS), a_la_raison_c9(CS), \+ o_c9f(N, _, _, _, _, _, _, _) ), Vs),
    sans_ecart(raison_hors_des_notations_a_fusion, Vs).
test(c9f_les_notations_a_la_raison_ont_une_note_de_fusion_sur_une_ligne_et_une_suffisante_dans_chaque_langue, [condition(base_donnee)]) :-
    exiger_index(suite),
    findall(N-Pb,
            ( ix(suite, N, _, CS0), a_la_raison_c9(CS0),
              (   \+ ( member(L, [en, fr]), ix(suite, N, L, C1), raisons_de(C1, Rs1), notes_fusion(Rs1, [_|_]) ) -> Pb = aucune_note
              ;   member(L, [en, fr]), \+ ( ix(suite, N, L, C2), statut_de(C2, St), memberchk(St, [compilee, partielle]) ) -> Pb = pas_de_suffisante(L) ) ),
            V1), sort(V1, V1s), sans_ecart(notation_a_la_raison_mal_formee, V1s).
test(c9f_la_raison_est_bloquante_une_ligne_qui_la_porte_n_est_jamais_compilee_et_n_est_posee_qu_une_fois, [condition(base_donnee)]) :-
    exiger_index(suite),
    findall(N-L, ( ix(suite, N, L, CS), a_la_raison_c9(CS), statut_de(CS, compilee) ), V1), sans_ecart(compilee_avec_la_raison, V1),
    findall(N-L, ( ix(suite, N, L, CS), raisons_de(CS, Rs), include(==(divergence_des_langues_apres_fusion), Rs, Ds), Ds = [_, _|_] ), V2), sans_ecart(raison_en_double, V2).
test(c9f_la_raison_est_placee_avant_les_notes_apres_les_autres_raisons, [condition(base_donnee)]) :-       % L3-22 pt 2 : les notes restent les dernières raisons
    exiger_index(suite),
    findall(N-L,
            ( ix(suite, N, L, CS), raisons_de(CS, Rs), nth0(I, Rs, divergence_des_langues_apres_fusion), notes_fusion(Rs, [_|_]),
              nth0(J, Rs, R), est_note_fusion(R), J < I ),
            Vs0), sort(Vs0, Vs),
    sans_ecart(raison_apres_une_note, Vs),
    aggregate_all(count, ( ix(suite, N, L, CS), raisons_de(CS, Rs), memberchk(divergence_des_langues_apres_fusion, Rs), notes_fusion(Rs, [_|_]) ), K),
    assertion(K > 100).                                                       % non vacuité : des lignes fusionnées portent la raison
test(c9f_1_71k421_les_deux_langues_ont_la_raison_et_sont_partielles, [condition(base_donnee)]) :-
    exiger_index(suite),
    forall(member(L, [fr, en]), ( ix(suite, '71K421', L, CS), assertion(a_la_raison_c9(CS)), statut_de(CS, St), assertion(St == partielle) )).
test(c9f_2_71o14_fr_ne_recoit_pas_la_raison_groupe_a, [condition(base_donnee)]) :-
    exiger_index(suite), forall(member(N, ['71O14', '92B321', '92H1212', '92N291', '94S21']), ( ix(suite, N, fr, CS), assertion(\+ a_la_raison_c9(CS)) )).
test(c9f_3_94l3322_en_recoit_la_raison, [condition(base_donnee)]) :-
    exiger_index(suite), ix(suite, '94L3322', en, CS), assertion(a_la_raison_c9(CS)), statut_de(CS, St), assertion(St == partielle).
test(c9f_4_71z18_en_recoit_la_raison_et_une_compilee_non_fusionnee_devient_partielle, [condition(base_donnee)]) :-
    exiger_index(lot3), exiger_index(suite),
    ix(lot3, '71Z18', en, C3), !, statut_de(C3, S3), assertion(S3 == compilee),
    ix(suite, '71Z18', en, CS), !, assertion(a_la_raison_c9(CS)), statut_de(CS, S1), assertion(S1 == partielle),
    raisons_de(CS, Rs), assertion(notes_fusion(Rs, [])).
test(c9f_les_16_lignes_compilee_perdues_sont_les_12_fusionnees_de_c9q_et_les_4_jumelles_en_de_la_specification, [condition(base_donnee)]) :-
    exiger_index(lot2), exiger_index(suite), exiger_les_oracles,
    findall(N-L, ix_statut(lot2, N, L, compilee), C2), sort(C2, S2),
    findall(N-L, o_liste_c20_c21(N, L), A1), findall(N-L, o_marque(_, N, L, 1), A2), findall(N-L, o_c23(N, L, compilee, _), A3),
    findall(N-L, ( o_lignes_m1b(N, L, Cl), memberchk(Cl, [dans_d, hors_d]) ), A4),
    findall(N-L, ( o_lignes_m1(N, L, _, _, _, _, _, _, F), F \== 'compilee(fusionnee)' ), A5),
    append([A1, A2, A3, A4, A5], E0), sort(E0, E),
    ord_subtract(S2, E, Avant),                                              % la compilee finale de la v4.1 (sans le quotient)
    findall(N-L, ( o_c9f(N, _, _, _, _, _, div, _), member(L, [en, fr]) ), Q0), sort(Q0, Q),
    ord_intersection(Avant, Q, Perdues),
    findall(N-L, o_c9q(N, L, div, _), F12), sort(F12, Fusionnees),
    Jumelles = ['71Q34'-en, '73B751'-en, '71Z18'-en, '94L423'-en],           % § 2.10 : 71Q34, 73B751 (scellées), 71Z18, 94L423 (développement)
    append(Fusionnees, Jumelles, T0), sort(T0, Attendues),
    length(Perdues, KP), assertion(KP == 16), length(Attendues, KT), assertion(KT == 16),
    assertion(Perdues == Attendues),
    include(paire_fr, Perdues, Fr), length(Fr, KF), assertion(KF == 11),
    forall(member(N-L, Perdues), ( ix(suite, N, L, CS), statut_de(CS, St), assertion(St \== compilee), assertion(a_la_raison_c9(CS)) )),
    findall(N-L, ( ix(suite, N, L, CS), statut_de(CS, compilee) ), Obt0), sort(Obt0, Obt),
    ord_subtract(Avant, Perdues, Apres), assertion(Apres == Obt), length(Apres, KA), assertion(KA == 9279).
test(c9f_le_quotient_rejoue_sur_les_notations_de_l_index_ne_change_rien, [condition(base_donnee)]) :-      % C9F-5 sur l'index entier : la règle est idempotente
    exiger_index(suite), exiger_les_oracles,
    findall(N, o_c9f(N, _, _, _, _, _, _, _), Ns),
    findall(N, ( member(N, Ns), findall(C, ( member(L, [en, fr]), ix(suite, N, L, C) ), Cs0), Cs0 \== [], quotient(Cs0, Cs1), Cs1 \== Cs0 ), Vs),
    sans_ecart(quotient_non_idempotent, Vs).

:- end_tests(v42_index).

% ================================================================================================================================
% lot 3 suite v4.3 : corrections L3-23 (DECISIONS_ORCHESTRATEUR_LOT3.md, L3-23 à L3-25) : D-1, R1 et R2 sur l'index, R3
% ================================================================================================================================

% D-1 : C9 (fidelite:corriger_voisinage/2) et le quotient C9 portent sur TOUTES les lignes d'une clé (N, L) en double ; une divergence sur n'importe laquelle suffit ; le résultat ne dépend pas de l'ordre
fq_egale(et([type(v(e_1_1), roi), nom(v(e_1_2), ['A']), relation(v(e_1_1), de, v(e_1_2))])).        % 2 variables, une relation
fq_diverge(et([type(v(e_1_1), roi)])).                                                              % 1 variable, aucune relation : diverge de fq_egale
ligne_c9(N, L, F, St, C) :- ligne_de(N, L, F, St, [], C).
tous_les_ordres(Cs, Perms) :- findall(P, permutation(Cs, P), Perms).
resultats_de_tous_les_ordres(Pred, Cs, Rs) :- tous_les_ordres(Cs, Perms), findall(R, ( member(P, Perms), call(Pred, P, R0), msort(R0, R) ), Rs).
% C8 (collision de sœurs) lit l'arbre d'Iconclass (K), jamais chargé ici : pour juger C9 seule, arbre:parent/2 est neutralisé le temps du but (aucune sœur) ; C9 ne lit pas l'arbre
c9(Cs0, Cs) :-
    setup_call_cleanup(prolog_wrap:wrap_predicate(arbre:parent(_N, _P), sans_arbre_k, _W, fail),
                       fidelite:corriger_voisinage(Cs0, Cs),
                       prolog_wrap:unwrap_predicate(arbre:parent/2, sans_arbre_k)).

quotient_rs(Cs0, Cs) :- fusion_apposition:corriger_divergence_apres_fusion(Cs0, Cs).

:- begin_tests(l3_23_d1_cles_en_double).

test(d1_c9_chaque_ordre_donne_le_meme_ensemble_et_toutes_les_lignes_de_la_cle_recoivent_la_raison) :-
    fq_egale(Fe), fq_diverge(Fd), N = 'ZZD1',
    ligne_c9(N, en, Fe, compilee, Cen), ligne_c9(N, fr, Fe, compilee, Cfr1), ligne_c9(N, fr, Fd, partielle, Cfr2),
    resultats_de_tous_les_ordres(c9, [Cen, Cfr1, Cfr2], Rs), sort(Rs, Distincts), assertion(length(Distincts, 1)),
    Distincts = [R], assertion(length(R, 3)),
    forall(member(compilation(_, L, _, _, _, St, Raisons, _), R),
           ( ( memberchk(divergence_des_langues, Raisons) -> Ok = oui ; Ok = non ), assertion(L-Ok == L-oui), assertion(St == partielle) )).
test(d1_c9_la_divergence_peut_etre_sur_la_langue_en) :-
    fq_egale(Fe), fq_diverge(Fd), N = 'ZZD2',
    ligne_c9(N, en, Fe, compilee, Cen1), ligne_c9(N, en, Fd, compilee, Cen2), ligne_c9(N, fr, Fe, compilee, Cfr),
    resultats_de_tous_les_ordres(c9, [Cen1, Cen2, Cfr], Rs), sort(Rs, [R]),
    forall(member(compilation(_, _, _, _, _, St, Raisons, _), R), ( assertion(memberchk(divergence_des_langues, Raisons)), assertion(St == partielle) )).
test(d1_c9_negatif_aucune_divergence_sur_aucune_ligne_aucune_raison_dans_tous_les_ordres) :-
    fq_egale(Fe), N = 'ZZD3',
    ligne_c9(N, en, Fe, compilee, Cen), ligne_c9(N, fr, Fe, compilee, Cfr1), ligne_c9(N, fr, Fe, partielle, Cfr2),
    resultats_de_tous_les_ordres(c9, [Cen, Cfr1, Cfr2], Rs), sort(Rs, [R]),
    forall(member(compilation(_, _, _, _, _, _, Raisons, _), R), assertion(\+ memberchk(divergence_des_langues, Raisons))),
    msort([Cen, Cfr1, Cfr2], Att), assertion(R == Att).
test(d1_c9_limite_une_ligne_sans_suffisante_ne_prend_pas_part_a_c9) :-         % non_prise_en_charge : aucune suffisante, ignorée quelle que soit sa place
    fq_egale(Fe), fq_diverge(Fd), N = 'ZZD4',
    ligne_c9(N, en, Fe, compilee, Cen), ligne_c9(N, fr, Fe, compilee, Cfr1), ligne_c9(N, fr, Fd, non_prise_en_charge, Cfr2),
    resultats_de_tous_les_ordres(c9, [Cen, Cfr1, Cfr2], Rs), sort(Rs, [R]),
    forall(member(compilation(_, _, _, _, _, _, Raisons, _), R), assertion(\+ memberchk(divergence_des_langues, Raisons))).
test(d1_c9_une_cle_en_double_sans_jumelle_dans_l_autre_langue_ne_diverge_pas) :-
    fq_egale(Fe), fq_diverge(Fd), N = 'ZZD5',
    ligne_c9(N, fr, Fe, compilee, C1), ligne_c9(N, fr, Fd, compilee, C2),
    resultats_de_tous_les_ordres(c9, [C1, C2], Rs), sort(Rs, [R]),
    forall(member(compilation(_, _, _, _, _, St, Raisons, _), R), ( assertion(\+ memberchk(divergence_des_langues, Raisons)), assertion(St == compilee) )).

test(d1_aucune_cle_en_double_de_l_index_ne_porte_une_fusion, [condition(base_donnee)]) :-            % L3-23 : « aucun effet attendu aujourd'hui, car aucune clé en double ne porte de fusion » ; L3-21 pt 7 : quatre clés en double (fr)
    exiger_index(suite),
    findall(N-L, ix(suite, N, L, _), Ks), msort(Ks, Ms), clumped(Ms, Cl),
    findall(K, member(K-C, Cl), _), findall(N-L, ( member((N-L)-C, Cl), C > 1 ), Dups), length(Dups, KD), assertion(KD == 4),
    forall(member(N-L, Dups), assertion(L == fr)),
    findall(N-L-R, ( member(N-L, Dups), member(L2, [en, fr]), ix(suite, N, L2, CS), raisons_de(CS, Rs), member(R, Rs),
                     ( est_note_fusion(R) ; R == divergence_des_langues_apres_fusion ) ), Vs),
    sans_ecart(cle_en_double_avec_fusion_ou_quotient, Vs).

:- end_tests(l3_23_d1_cles_en_double).

% R1, R2 sur l'index ; R3 : le contrôle d'invariants de compiler_tout.pl
:- begin_tests(l3_23_r1_r2_r3, [condition(base_donnee), setup(charger_lectures)]).

test(r1_toute_ligne_compilee_de_l_index_ne_porte_que_des_notes) :-
    exiger_index(suite),
    findall(N-L-R, ( ix(suite, N, L, CS), statut_de(CS, compilee), raisons_de(CS, Rs), member(R, Rs), \+ ( nonvar(R), analyse_corrigee:note(R) ) ), Vs),
    sans_ecart(compilee_avec_une_raison_qui_n_est_pas_une_note, Vs).
test(r2_le_compte_des_retrogradations_a_l_entree_de_la_fusion_vaut_0_sur_l_index_reel) :-
    % l'entrée de la fusion = l'état après D5 (corriger_lot3) et la suite (corriger_lot3_suite), calculé ici à partir des lignes compilee de l'index du lot 3 (la fusion ne reçoit une compilee que de celles-là)
    exiger_index(lot3), exiger_index(suite),
    findall(C, ( ix(lot3, _, _, C), statut_de(C, compilee) ), Cs0),
    fidelite:corriger_lot3(Cs0, Cs1), fidelite:corriger_lot3_suite(Cs1, Cs2),
    fusion_apposition:retrogradees_a_l_entree(Cs2, Rg), length(Rg, K), msg("test_lot3_suite_spec : R2 : ~d rétrogradation(s) à l'entrée de la fusion sur ~d lignes compilee~n", [K, 10725]),
    assertion(Rg == []), assertion(K == 0),
    length(Cs0, K0), assertion(K0 >= 10725).
test(r2_negatif_le_compte_n_est_pas_vide_sur_une_entree_qui_porte_une_raison_sur_une_compilee) :-            % le contrôle sait compter : une entrée artificielle
    ligne_de('ZZR2', fr, et([type(v(e_1_1), roi)]), compilee, [relation_generalisee(in, lieu)], C),
    fusion_apposition:retrogradees_a_l_entree([C], Rg), assertion(Rg == ['ZZR2'-fr]).

% R3 (DECISIONS L3-23) : « K-10 est contrôlé avant l'écriture de l'index et de son empreinte » ; une violation de K-10 ou de R1 lève une erreur. controler_invariants_k10/2 (compiler_tout.pl, chargé sans
% rien exécuter : le programme ne lance main que comme script) reçoit l'entrée de la fusion et l'état final.
% compiler_tout.pl déclare initialization(main, main) : le charger dans CE processus change son statut de sortie et laisse main s'exécuter ; le contrôle se rejoue donc dans un processus fils
% qui charge le fichier, appelle controler_invariants_k10/2 et sort par halt(0) avant main. Le fils n'ouvre aucune base et n'écrit aucun fichier. (L'écriture de l'index elle-même ne se teste pas de bout
% en bout : compiler_tout.pl charge d'abord la base, donc le K Iconclass, qui ne doit pas être chargé ici ; voir le rapport.)
controle_k10_externe(Entree, Final, Res, Err) :-
    dossier_des_tests(Dt),
    atomic_list_concat([Dt, '/../../outils/requetes/compiler_tout.pl'], P0), absolute_file_name(P0, P),
    atomic_list_concat([Dt, '/../../oedipamaas/socle/fusion_apposition'], F0), absolute_file_name(F0, F),
    format(atom(G), "load_files(~q, []), use_module(~q), catch(( user:controler_invariants_k10(~q, ~q) -> R = ok ; R = echec ), error(Er, _), R = erreur(Er)), print(R), nl, halt(0)", [P, F, Entree, Final]),
    process_create(path(swipl), ['-q', '-g', G], [stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E), process_wait(Pid, _),
    split_string(Out, "\n", " \r", Ls), exclude(==(""), Ls, Ls1), last(Ls1, Der), Res = Der.
violation_k10(compilation(n, fr, scene, aucune, aucune, compilee, [detecteur_en_echec(d_m1)], f)).
violation_k10(compilation(n, fr, scene, aucune, aucune, compilee, [detecteur_en_erreur(c22, x)], f)).
violation_k10(compilation(n, fr, scene, aucune, aucune, compilee, [relation_generalisee(in, lieu)], f)).
violation_k10(compilation(n, fr, scene, aucune, aucune, compilee, [recuperee(l11s), divergence_des_langues_apres_fusion], f)).
test(r3_une_violation_de_k10_ou_de_r1_dans_l_etat_final_leve_une_erreur_avant_toute_ecriture) :-
    forall(violation_k10(C),
           ( controle_k10_externe([C], [C], Res, _), assertion(sub_string(Res, 0, _, _, "erreur(")), assertion(\+ sub_string(Res, _, _, _, "existence_error")) )).
test(r3_l_etat_final_coherent_passe_et_dit_le_compte) :-
    Cs = [compilation(n, fr, scene, aucune, aucune, compilee, [limite_necessaire(alternative_de_portee_incertaine), recuperee(l11s)], f),
          compilation(n, en, scene, aucune, aucune, partielle, [detecteur_en_echec(c22), relation_generalisee(in, lieu)], f),
          compilation(m, en, scene, aucune, aucune, non_prise_en_charge, [detecteur_en_erreur(c23, x)], f)],
    controle_k10_externe(Cs, Cs, Res, Err), assertion(Res == "ok"), assertion(sub_string(Err, _, _, _, "0")).
test(r3_le_compte_de_r2_est_dit_quand_l_entree_a_des_retrogradations_et_l_etat_final_est_coherent) :-
    Entree = [compilation(n, fr, scene, aucune, aucune, compilee, [relation_generalisee(in, lieu)], f)],
    Final = [compilation(n, fr, scene, aucune, aucune, partielle, [relation_generalisee(in, lieu)], f)],
    controle_k10_externe(Entree, Final, Res, Err), assertion(Res == "ok"), assertion(sub_string(Err, _, _, _, "1")).

:- end_tests(l3_23_r1_r2_r3).
