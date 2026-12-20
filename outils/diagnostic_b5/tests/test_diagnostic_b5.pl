:- encoding(utf8).
/*  Tests de l'outil de mesure QB5-2 (outils/diagnostic_b5/).
        swipl -g run_tests -t halt outils/diagnostic_b5/tests/test_diagnostic_b5.pl

    Les attendus des témoins sont ceux de l'étude B5 / F2-L1 : sorties_limites.txt du prototype de l'architecte formel (19/12) et le tableau du § 3 de
    docs/mesures/ETUDE_B5_F2L1_1912.md ; ils ont été écrits avant l'outil et ne se modifient pas d'après sa sortie.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(filesex)).
:- use_module('../diag_b5', []).
:- use_module('../diagnostic_b5').
:- use_module('../critere_b5', []).
:- use_module('../k_moins').
:- use_module('../temoins').
:- use_module('../../../tests/plunit/campagne_a/ksa_k').
:- use_module('../../../tests/plunit/campagne_a/ksa_harnais', [ ksa_graphe_de/3 ]).
:- use_module('../../../tests/plunit/campagne_a/ksa_instances').

% attendu(Nom, StatutK, StatutKmoins, VerdictsSousKmoins, C_E, C_X, C_C) : sorties_limites.txt ; « - » : pas de preuve, pas de critère
attendu(f2_l1,                etablie,        non_certifiee, 'rejete(incompatibilites)', depend,      depend,      contamine).
attendu(l1_trois,             etablie,        non_certifiee, 'rejete(incompatibilites)', depend,      depend,      contamine).
attendu(direct_isole,         non_certifiee,  non_certifiee, '-',                        '-',         '-',         '-').
attendu(chemin_sans_arete,    etablie,        etablie,       accepte,                    independant, depend,      contamine).
attendu(inc6_direct,          etablie,        non_certifiee, 'rejete(incompatibilites)', depend,      independant, sain).
attendu(inc6_chemin,          etablie,        non_certifiee, 'rejete(incompatibilites)', depend,      independant, sain).
attendu(inc6_direct_non_vide, etablie,        non_certifiee, 'rejete(incompatibilites)', depend,      independant, sain).
attendu(cc_sur_approx,        etablie,        etablie,       accepte,                    independant, independant, contamine).
attendu(temoin_neutre,        etablie,        etablie,       accepte,                    independant, independant, sain).
attendu(temoin_amnon,         non_certifiee,  etablie,       '-',                        '-',         '-',         '-').

:- dynamic ici_test/1.
:- prolog_load_context(directory, D), assertz(ici_test(D)).

ligne_temoin(Nom, L) :- diag_b5:traiter_temoin([], Nom, L).

sans_ms(L, L1) :- del_dict(ms, L, _, L1).

tsv_temporaire(Dir) :-
    tmp_file(diag_b5_test, D0), make_directory_path(D0), Dir = D0.

:- begin_tests(temoins).

test(les_dix_temoins_sont_connus, [true(Ns == [f2_l1, l1_trois, direct_isole, chemin_sans_arete, inc6_direct, inc6_chemin,
                                              inc6_direct_non_vide, cc_sur_approx, temoin_neutre, temoin_amnon])]) :-
    noms_des_temoins(Ns).

test(verdicts_du_prototype, [forall(attendu(Nom, St, StM, VM, CE, CX, CC))]) :-
    ligne_temoin(Nom, L),
    assertion(L.statut_K == St), assertion(L.statut_Kmoins == StM), assertion(L.v_Kmoins == VM),
    assertion(L.'C_E' == CE), assertion(L.'C_X' == CX), assertion(L.'C_C' == CC).

test(lot_et_nombre_de_preuves) :-
    forall(( attendu(Nom, etablie, _, _, _, _, _) ), ( ligne_temoin(Nom, L), assertion(L.lot == 1), assertion(L.nb_preuves == 1) )),
    forall(( attendu(Nom, non_certifiee, _, _, _, _, _) ), ( ligne_temoin(Nom, L), assertion(L.lot == '-'), assertion(L.nb_preuves == 0) )).

% le vérificateur (C_E selon SPEC_CE.md, § 2) et le critère s'accordent sur les dix témoins ; la qualification du code (§ 3)
test(accord_et_qualification) :-
    forall(( attendu(Nom, etablie, _, _, CE, _, _) ),
           (   ligne_temoin(Nom, L),
               assertion(L.accord_ce == oui),
               (   CE == depend -> assertion(L.ce_verificateur == oui), assertion(L.qualification == depend(1))
               ;   assertion(L.ce_verificateur == non), assertion(L.qualification == aucun) ) )).

test(inc6_par_arete) :-
    forall(member(N, [inc6_direct, inc6_chemin, inc6_direct_non_vide]), ( ligne_temoin(N, L), assertion(L.'INC6_arete' == viole) )),
    forall(member(N, [f2_l1, l1_trois, chemin_sans_arete, cc_sur_approx, temoin_neutre]),
           ( ligne_temoin(N, L), assertion(L.'INC6_arete' == ne_viole_pas) )).

test(aucun_effet_sur_les_temoins_neutres) :-
    forall(member(N, [direct_isole, temoin_neutre, temoin_amnon, chemin_sans_arete]),
           ( ligne_temoin(N, L), assertion(L.qualification \== depend(1)) )).

test(determinisme) :-
    noms_des_temoins(Ns),
    maplist([N, L]>>( ligne_temoin(N, L0), sans_ms(L0, L) ), Ns, A),
    maplist([N, L]>>( ligne_temoin(N, L0), sans_ms(L0, L) ), Ns, B),
    assertion(A == B).

test(aretes_refutees_des_temoins) :-
    ligne_temoin(f2_l1, L1), assertion(L1.aretes_refutees == [i_i-i_j]),
    ligne_temoin(inc6_chemin, L2), assertion(L2.aretes_refutees == [i_m-i_n]),
    ligne_temoin(temoin_neutre, L3), assertion(L3.aretes_refutees == []),
    ligne_temoin(chemin_sans_arete, L4), assertion(L4.aretes_refutees == []).

:- end_tests(temoins).

:- begin_tests(k_moins).

k_temoin(Nom, Corps) :-
    temoin(Nom, Fs, _, _, _),
    ksa_k_temporaire(Nom, complet, Fs, [], Corps).

verifie_k_moins(K) :-
    critere_b5:aretes_refutees(K, Rs), assertion(Rs == [i_i-i_j]),
    avec_k_moins(K, Rs, controle(K, Rs)).
controle(K, Rs, Km) :-
    assertion(Km \== K),
    findall(A-B, K:alias(A, B), As), findall(A-B, Km:alias(A, B), AsM),
    msort(As, S), msort(AsM, SM), subtract(S, Rs, Attendu),
    assertion(SM == Attendu),
    % le reste de l'interface est celui de K
    forall(member(N/A, [designe/3, distincts/3, exhaustif/1, fondement/2, version/1, mode/1, perimetre/1, concept/1, sous/2, sens/4,
                        inclus/2, retenu/3, lexique_partiel/1]),
           (   functor(H, N, A),
               findall(H, catch(K:H, _, fail), Hs), findall(H, catch(Km:H, _, fail), HsM),
               assertion(Hs == HsM),
               ( predicate_property(K:H, defined) -> X = defini ; X = indefini ),
               ( predicate_property(Km:H, defined) -> Y = defini ; Y = indefini ),
               assertion(X == Y) )),
    % les fondements des alias retirés restent visibles (même fondement que K : seule la lecture de alias/2 change)
    assertion(K:fondement(alias(i_i, i_j), _)), assertion(Km:fondement(alias(i_i, i_j), _)).

test(alias_filtres_reste_identique) :- k_temoin(f2_l1, verifie_k_moins).

test(sans_alias_refute_aucun_module) :-
    k_temoin(temoin_neutre, sans_refute).
sans_refute(K) :-
    critere_b5:aretes_refutees(K, Rs), assertion(Rs == []),
    avec_k_moins(K, Rs, meme_module(K)).
meme_module(K, Km) :- assertion(Km == K).

test(aretes_invalides, [throws(error(domain_error(liste_d_aretes, _), _))]) :-
    k_temoin(f2_l1, [K]>>( avec_k_moins(K, [pas_une_arete], [_]>>true ) )).

:- end_tests(k_moins).

:- begin_tests(qualification).

test(cas_1_aucun) :- qualification_code([], [accepte], 1, Q), assertion(Q == aucun).
test(cas_2_independante) :- qualification_code([a-b], [rejete([incompatibilites]), accepte], 2, Q), assertion(Q == independante_observee).
test(cas_3_depend) :- qualification_code([a-b], [rejete([incompatibilites]), rejete([incompatibilites])], 2, Q), assertion(Q == depend(2)).
test(cas_4_autre_motif) :- qualification_code([a-b], [rejete([incompatibilites]), rejete([fondements, incompatibilites])], 2, Q), assertion(Q == autre_motif).
test(cas_5_incomplet) :- qualification_code([a-b], [], 1, Q), assertion(Q == incomplet(0, 1)).
test(cas_5_non_verifie, [true(Q == incomplet(1, 2))]) :- qualification_code([a-b], [rejete([incompatibilites]), non_verifie], 2, Q).

test(agreger_une_valeur) :- agreger([depend, depend], V), assertion(V == depend).
test(agreger_vide) :- agreger([], V), assertion(V == '-').
test(agreger_mixte) :- agreger([depend, independant, depend], V), assertion(V == 'mixte(depend=2;independant=1)').

:- end_tests(qualification).

:- begin_tests(tsv).

test(entete_et_lignes_ont_le_meme_nombre_de_colonnes) :-
    entete_tsv(H), atomic_list_concat(Hs, '\t', H), length(Hs, N),
    colonnes(Cs), length(Cs, N),
    noms_des_temoins(Ns),
    forall(member(Nom, Ns), ( ligne_temoin(Nom, L), ligne_tsv(L, T), atomic_list_concat(Ts, '\t', T), assertion(length(Ts, N)) )).

test(les_valeurs_n_ont_ni_tabulation_ni_saut_de_ligne) :-
    L = l{ id: 'a\tb', cas: x, famille: f, lot: 1, statut_K: etablie, statut_Kmoins: etablie, aretes_refutees: [], nb_preuves: 0, v_K: '-', v_Kmoins: '-',
           'C_E': '-', 'C_X': '-', 'C_C': '-', ce_verificateur: '-', accord_ce: '-', qualification: '-', 'INC6_arete': '-', inc6_composante_contaminee: '-', temoins: '-',
           diag_lot2: '-', remarque: "ligne1\nligne2", ms: 1 },
    ligne_tsv(L, T), atomic_list_concat(Ts, '\t', T), colonnes(Cs), length(Cs, N),
    assertion(length(Ts, N)), assertion(\+ sub_atom(T, _, _, _, '\n')).

:- end_tests(tsv).

% --- inc6_composante_contaminee (QB5-2, option (b) de l'escalade E-1 : diagnostic seulement) --------------------------------------------
% Attendus écrits d'après la définition (une composante d'alias QUELCONQUES, arêtes réfutées comprises, d'un candidat d'un appui de nom contient deux
% identifiants certainement distincts) et d'après la revue sémantique du 20/12 (X1 : vérité vide sous O2, aucun instrument ne la voyait ; X2), jamais
% d'après la sortie de l'outil.
:- begin_tests(contamination).

cl(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).
g_abel([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)]).
q_abel(et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))])).
g_david([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
q_david(et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])).

% X1 : INC-6 levée par un chemin réfuté sans arête réfutée (p ~ m ~ q, distincts(p, q)) : K = K⁻, aucune arête réfutée
x(x1, Fs, G, Q) :-
    g_abel(G), q_abel(Q), cl(en, 'ABEL', [i_a, i_p], A), cl(en, 'CAIN', [i_a, i_q], B), cl(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_m)), prop(alias(i_m, i_q)), att(distincts(i_p, i_q, src))]], Fs).
% X2 : F2-L1 (arête réfutée (i, j)) + un chemin réfuté sans arête réfutée en parallèle (x ~ m ~ n ~ y, distincts(x, n)) : K ≠ K⁻
x(x2, Fs, G, Q) :-
    g_david(G), q_david(Q), cl(en, 'DAVID', [i_x], A), cl(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i)), prop(alias(i_j, i_y)), att(distincts(i_i, i_j, src)), prop(alias(i_i, i_j)),
                   prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src2))]], Fs).
% contrôle : X1 sans le chemin (non certifiée) et un alias certain sans conflit (composante saine)
x(x1_sans_chemin, Fs, G, Q) :-
    g_abel(G), q_abel(Q), cl(en, 'ABEL', [i_a, i_p], A), cl(en, 'CAIN', [i_a, i_q], B), cl(en, 'SETH', [i_a], C),
    append([A, B, C, [att(distincts(i_p, i_q, src))]], Fs).

ligne_x(Nom, L) :-
    x(Nom, Fs, GF, R), ksa_graphe_de(en, GF, G),
    Doc = doc(Nom, Nom, temoin, en, en, G, requete(q, R), false),
    diag_b5:avec_k_de_marques(Nom, complet, Fs, [], Doc, [], L).

test(x1_est_vue_alors_que_les_autres_instruments_ne_la_voient_pas) :-
    ligne_x(x1, L),
    assertion(L.statut_K == etablie), assertion(L.lot == 1),
    assertion(L.aretes_refutees == []),                                       % K = K⁻ : aucune arête réfutée
    assertion(L.'C_E' == independant), assertion(L.'C_C' == sain), assertion(L.'INC6_arete' == ne_viole_pas),
    assertion(L.qualification == aucun),                                      % la garde de production ne la couvre pas (déclaré)
    assertion(L.inc6_composante_contaminee == vrai).
test(x2_est_vue) :-
    ligne_x(x2, L),
    assertion(L.statut_K == etablie), assertion(L.lot == 1),
    assertion(L.qualification == independante_observee),                     % la garde de production y lit une preuve indépendante (déclaré)
    assertion(L.inc6_composante_contaminee == vrai).
test(x1_sans_chemin_non_certifiee_colonne_vide) :-
    ligne_x(x1_sans_chemin, L),
    assertion(L.statut_K == non_certifiee), assertion(L.inc6_composante_contaminee == '-').

% les dix témoins de l'étude : une composante contenant deux identifiants certainement distincts (calculée à la main sur les faits de chaque témoin)
test(les_dix_temoins, [forall(member(N-V, [f2_l1-vrai, l1_trois-vrai, direct_isole-'-', chemin_sans_arete-vrai, inc6_direct-vrai, inc6_chemin-vrai,
                                          inc6_direct_non_vide-vrai, cc_sur_approx-vrai, temoin_neutre-faux, temoin_amnon-'-']))]) :-
    ligne_temoin(N, L), assertion(L.inc6_composante_contaminee == V).

% une conclusion sous hypothèses (lot 2) : une désignation seulement proposée (hypothèse de connaissance) rend `etablie_sous_hypotheses` ; pas de garantie étendue (E3) : la colonne le dit
x(lot2, Fs, G, Q) :-
    g_david(G), q_david(Q), cl(en, 'GOLIATH', [i_y], B),
    append([[prop(designe(en, 'DAVID', i_x))], B, [att(alias(i_x, i_y))]], Fs).
test(lot_deux_hors_lot1) :-
    ligne_x(lot2, L),
    assertion(L.lot == 2), assertion(L.inc6_composante_contaminee == hors_lot1).
test(colonne_dans_le_tsv) :-
    colonnes(Cs), assertion(memberchk(inc6_composante_contaminee, Cs)),
    ligne_x(x1, L), ligne_tsv(L, T), atomic_list_concat(Ts, '\t', T), length(Ts, N), length(Cs, N),
    once(nth1(I, Cs, inc6_composante_contaminee)), nth1(I, Ts, V), !, assertion(V == vrai).

:- end_tests(contamination).

:- begin_tests(lot).

test(lot_vide_est_une_erreur, [throws(error(lot_vide(_), _))]) :-
    tsv_temporaire(Dir),
    diag_b5:executer(vide, [sortie(Dir)], info(vide, []), diag_b5:source_liste([]), diag_b5:traiter_temoin([]), _).

test(sortie_dans_le_depot_refusee, [throws(error(sortie_dans_le_depot(_), _))]) :-
    ici_test(Ici), directory_file_path(Ici, '../sortie', Rel),             % relatif au fichier de test : le dépôt peut être extrait n'importe où
    diag_b5:controler_sortie(Rel).

test(temoins_de_bout_en_bout, [true(Code == 0)]) :-
    tsv_temporaire(Dir), noms_des_temoins(Ns),
    with_output_to(string(_), diag_b5:executer(temoins, [sortie(Dir)], info(t, []), diag_b5:source_liste(Ns), diag_b5:traiter_temoin([]), Code)),
    directory_file_path(Dir, 'temoins.tsv', F), read_file_to_string(F, S, []),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls), length(Ls, N), assertion(N == 11),
    directory_file_path(Dir, 'temoins.resume.txt', FR), assertion(exists_file(FR)).

test(limite_de_duree_atteinte_est_dite, [true(Code == 3)]) :-
    tsv_temporaire(Dir),
    findall(N, between(1, 400, N), Ns),
    with_output_to(string(_), diag_b5:executer(limite, [sortie(Dir), limite(0.05)], info(t, []),
                                               diag_b5:source_liste(Ns), user:traiter_lent, Code)).

:- end_tests(lot).

% une conclusion lente factice : la limite de durée coupe le lot
:- begin_tests(ksa).

% le K KSA-3, mode complet, les 77 cas ciblés : aucune erreur imprévue, aucun cas 4 (rejet sous K⁻ pour un autre motif que incompatibilites), accord critère / vérificateur
test(ksa1_complet_aucune_erreur_imprevue_et_accord, [true(Pb == [])]) :-
    tsv_temporaire(Dir), ksa_charger_cas,
    Opts = [ksa1, sortie(Dir)],
    ecrire_lot_ksa(Opts, Dir, Lignes),
    findall(Id-Q, ( member(L, Lignes), ( get_dict(statut_K, L, erreur(erreur_imprevue)), Q = erreur_imprevue
                                     ; get_dict(lot, L, 1), get_dict(accord_ce, L, non), Q = desaccord
                                     ; get_dict(lot, L, 1), get_dict(qualification, L, autre_motif), Q = autre_motif ),
                    get_dict(id, L, Id) ), Pb).

test(ksa1_complet_les_comptes_sont_ceux_des_lignes) :-
    tsv_temporaire(Dir), ksa_charger_cas,
    ecrire_lot_ksa([ksa1, sortie(Dir)], Dir, Lignes),
    assertion(Lignes \== []),
    comptes(Lignes, lot, Ps), sumlist_n(Ps, N), length(Lignes, N).

test(f8_echantillon_accord_complet_et_determinisme) :-
    tsv_temporaire(D1), tsv_temporaire(D2), ksa_charger_cas,
    Opts = [generes, familles([f8]), graines([17120001]), n(60)],
    ecrire_lot_ksa(Opts, D1, A0), ecrire_lot_ksa(Opts, D2, B0),
    maplist(sans_ms, A0, A), maplist(sans_ms, B0, B),
    assertion(A == B),
    length(A, 60),
    forall(member(L, A), assertion(L.accord_ce \== non)),
    forall(( member(L, A), L.lot == 1 ), assertion(L.qualification \== autre_motif)).

:- end_tests(ksa).

sumlist_n(Ps, N) :- foldl([_-C, A0, A]>>( A is A0 + C ), Ps, 0, N).

ecrire_lot_ksa(Opts, Dir, Lignes) :-
    directory_file_path(Dir, 'essai.tsv', F),
    ( memberchk(mode(M), Opts) -> true ; M = complet ),
    ecrire_lot(F, diag_b5:source_ksa(Opts), [traiter(diag_b5:traiter_instance(M, [])), limite(inf)], Lignes, _, []).

traiter_lent(_, L) :- sleep(0.01), diag_b5:traiter_temoin([], temoin_neutre, L).
