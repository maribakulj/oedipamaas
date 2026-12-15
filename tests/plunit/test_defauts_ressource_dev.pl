/*  TESTS MINIMAUX DE DÉVELOPPEMENT de C14 (défaut de la ressource ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8), écrits par
    l'ingénieur qui l'a implémentée, sur un registre SYNTHÉTIQUE (tests/plunit/donnees_defauts/). Ils ne remplacent pas les tests de
    spécification, écrits par un autre ingénieur. Sans base ni ressource : le générateur (outils/requetes/defauts_ressource.pl) et
    fidelite:corriger_defauts/2.  */
:- use_module('../../oedipamaas/socle/fidelite').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module('../../oedipamaas/socle/empreinte_code').
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

generer(Registre, Base, Exit, Err) :-
    racine(R), directory_file_path(R, 'outils/requetes/defauts_ressource.pl', Prog),
    setup_call_cleanup(
        process_create(path(swipl), [Prog, Registre, Base], [stdout(null), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, S) ), close(E)),
    ( S = exit(Exit) -> true ; Exit = S ).

synthetique(Reg) :- dossier_des_tests(D), directory_file_path(D, 'donnees_defauts/registre_synthetique.jsonl', Reg).

:- begin_tests(c14_sans_registre).

test(sans_registre_charge_c_est_une_erreur) :-
    \+ fidelite:registre_des_defauts_charge,
    catch(corriger_defauts([], _), error(E, _), true), assertion(E = existence_error(ressource, registre_des_defauts)).

test(la_base_sans_fichier_et_sans_declaration_est_une_erreur) :-
    tmp_file(base_c14, B), make_directory(B),
    catch(fidelite:charger_registre_de_la_base(B), error(E, _), true), assertion(E = existence_error(file, _)),
    assertion(\+ fidelite:registre_absent_declare).

test(la_base_qui_declare_sans_registre_le_pose) :-
    tmp_file(base_c14, B), make_directory(B), directory_file_path(B, 'requetes_index.code.empreinte', F),
    setup_call_cleanup(open(F, write, O), format(O, "~q.~n", [code_produit(2, requetes_index, a, b, [], [], [sans_registre])]), close(O)),
    fidelite:charger_registre_de_la_base(B), assertion(fidelite:registre_absent_declare),
    retractall(fidelite:registre_absent_declare).

:- end_tests(c14_sans_registre).

:- begin_tests(c14_generateur).

test(retient_les_trois_categories_et_les_langues_du_libelle, [setup(( tmp_file(base_c14, B), make_directory(B) ))]) :-
    synthetique(Reg), generer_et_lire(Reg, B, Fs),
    assertion(Fs == [ defaut_ressource('T1', fr, 'RES-9001', erreur_confirmee),
                      defaut_ressource('T2', de, 'RES-9002', erreur_de_langue),
                      defaut_ressource('T2', fr, 'RES-9002', erreur_de_langue),
                      defaut_ressource('T3', en, 'RES-9003', erreur_de_traduction),
                      defaut_ressource('T3', en, 'RES-9004', erreur_confirmee),
                      defaut_ressource('T7', fr, 'RES-9008', erreur_confirmee) ]).    % le doublon contradictoire est retenu (D1)

test(ecarte_les_doublons_et_les_mots_cles, [setup(( tmp_file(base_c14, B), make_directory(B) ))]) :-
    synthetique(Reg), generer(Reg, B, 0, _),
    directory_file_path(B, 'defauts_ressource.pl', F), read_file_to_terms(F, Ts, [encoding(utf8)]),
    findall(I-M, member(defaut_ecarte(I, _, _, M), Ts), Es),
    msort(Es, Tri),
    assertion(Tri == ['RES-9009'-doublon_identique, 'RES-9010'-mot_cle_seulement]).

test(compte_les_exclusions, [setup(( tmp_file(base_c14, B), make_directory(B) ))]) :-
    synthetique(Reg), generer(Reg, B, 0, _),
    directory_file_path(B, 'defauts_ressource.pl', F), read_file_to_terms(F, Ts, [encoding(utf8)]),
    memberchk(bilan_registre(bilan(10, _, Ex, _)), Ts),
    assertion(Ex == [ambiguite_du_referentiel-1, anomalie_suspectee-1, divergence_semantique-1]),
    memberchk(version_registre(V, Sha), Ts), assertion(V == '0.0.1'), assertion(atom_length(Sha, 64)).

test(registre_sans_defaut_etabli_est_une_erreur, [setup(( tmp_file(base_c14, B), make_directory(B), tmp_file(reg, R0), atom_concat(R0, '.jsonl', R) ))]) :-
    synthetique(Reg), read_file_to_string(Reg, S, []), split_string(S, "\n", "", Ls),
    include([L]>>sub_string(L, _, _, _, "anomalie_suspectee"), Ls, Sus),
    setup_call_cleanup(open(R, write, O, [encoding(utf8)]), forall(member(L, Sus), format(O, "~s~n", [L])), close(O)),
    generer(R, B, Exit, _), assertion(Exit \== 0).

test(des_octets_apres_l_objet_json_sont_refuses, [setup(( tmp_file(base_c14, B), make_directory(B), registre_modifie("}x", R) ))]) :-
    generer(R, B, Exit, _), assertion(Exit \== 0).

test(une_langue_hors_du_schema_est_refusee, [setup(( tmp_file(base_c14, B), make_directory(B), registre_modifie_langue("FR", R) ))]) :-
    generer(R, B, Exit, _), assertion(Exit \== 0).

test(un_mot_cle_de_la_meme_langue_ne_rend_pas_l_entree_indecidable, [setup(( tmp_file(base_c14, B), make_directory(B), registre_avec_kw(R) ))]) :-
    generer_et_lire(R, B, Fs), assertion(Fs == [defaut_ressource('K1', fr, 'RES-9101', erreur_confirmee)]).

:- end_tests(c14_generateur).

% un registre d'une entrée : la première du synthétique (RES-9001), avec l'accolade finale remplacée (octets après l'objet)
registre_modifie(Suffixe, R) :-
    synthetique(Reg), read_file_to_string(Reg, S, []), split_string(S, "\n", "", [L1|_]),
    sub_string(L1, 0, _, 1, Sans), string_concat(Sans, Suffixe, L), ecrire_registre([L], R).
registre_modifie_langue(Code, R) :-
    format(string(L), "{\"id\":\"RES-9102\",\"notation\":\"K2\",\"langues\":[\"~s\"],\"categorie\":\"erreur_confirmee\",\"textes_originaux\":[{\"langue\":\"fr\",\"notation\":\"K2\",\"texte\":\"x\",\"fichier\":\"ressources/iconclass/txt/fr/txt_fr_9.txt\",\"ligne\":1,\"role\":\"concerne\"}]}", [Code]),
    ecrire_registre([L], R).
registre_avec_kw(R) :-
    Texte = "{\"id\":\"RES-9101\",\"notation\":\"K1\",\"langues\":[\"fr\"],\"categorie\":\"erreur_confirmee\",\"textes_originaux\":[{\"langue\":\"fr\",\"notation\":\"K1\",\"texte\":\"x\",\"fichier\":\"ressources/iconclass/txt/fr/txt_fr_9.txt\",\"ligne\":1,\"role\":\"concerne\"},{\"langue\":\"fr\",\"notation\":\"K1\",\"texte\":\"y\",\"fichier\":\"ressources/iconclass/kw/fr/kw_fr_9.txt\",\"ligne\":1,\"role\":\"concerne\"}]}",
    ecrire_registre([Texte], R).
ecrire_registre(Ls, R) :-
    tmp_file(reg, R0), tmp_file(regdir, D), make_directory(D), directory_file_path(D, 'registre.jsonl', R), atom_concat(R0, '', _),
    directory_file_path(D, 'VERSION', V), setup_call_cleanup(open(V, write, O0), format(O0, "0.0.1~n", []), close(O0)),
    setup_call_cleanup(open(R, write, O, [encoding(utf8)]), forall(member(L, Ls), format(O, "~s~n", [L])), close(O)).

generer_et_lire(Reg, B, Fs) :-
    generer(Reg, B, 0, _),
    directory_file_path(B, 'defauts_ressource.pl', F), read_file_to_terms(F, Ts, [encoding(utf8)]),
    findall(D, ( member(D, Ts), D = defaut_ressource(_, _, _, _) ), Fs).

:- begin_tests(c14_regle, [setup(preparer)]).

c(N, L, St, Rs, compilation(N, L, scene, requete(N, vrai), requete(N, vrai), St, Rs, scene-et)).

preparer :-
    tmp_file(base_c14, B), make_directory(B), synthetique(Reg), generer(Reg, B, 0, _),
    directory_file_path(B, 'defauts_ressource.pl', F), load_files(F, [silent(true)]).

test(compilee_devient_partielle_avec_une_raison_par_entree) :-
    c('T3', en, compilee, [], C0), c('T3', fr, compilee, [], Autre),
    corriger_defauts([C0, Autre], [C1, C2]),
    assertion(C1 = compilation('T3', en, scene, requete('T3', vrai), requete('T3', vrai), partielle,
                               [defaut_de_ressource('RES-9003'), defaut_de_ressource('RES-9004')], scene-et)),
    assertion(C2 == Autre).      % l'autre langue, pas de défaut : inchangée

test(les_autres_statuts_sont_inchanges) :-
    forall(member(St, [partielle, non_prise_en_charge, invalide]),
           ( c('T1', fr, St, [r], C), corriger_defauts([C], [C1]), assertion(C1 == C) )).

test(une_ligne_sans_defaut_est_inchangee) :-
    c('T1', en, compilee, [], C), corriger_defauts([C], [C1]), assertion(C1 == C).

:- end_tests(c14_regle).


% ------------------------------------------------------------------------------------------------------------------------------
% A1 : un registre corrompu n'est pas accepté ; point 4 : le chargement remplace l'état ; point 3 : registre_ajoute sans le paramètre
% ------------------------------------------------------------------------------------------------------------------------------

base_avec_registre(Reg, B) :-
    tmp_file(base_c14, B), make_directory(B), generer(Reg, B, 0, _).

:- begin_tests(c14_robustesse).

test(un_point_final_perdu_est_une_erreur, [setup(( synthetique(Reg), base_avec_registre(Reg, B) ))]) :-
    directory_file_path(B, 'defauts_ressource.pl', F), read_file_to_string(F, S, []),
    sub_string(S, Av, _, Ap, "'RES-9001', erreur_confirmee)."), !,
    sub_string(S, 0, Av, _, Debut), sub_string(S, _, Ap, 0, Fin),
    string_concat(Debut, "'RES-9001', erreur_confirmee)", Tronque0), string_concat(Tronque0, Fin, Tronque),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), format(O, "~s", [Tronque]), close(O)),
    catch(fidelite:charger_registre_fichier(F), error(E, _), true), assertion(E = registre_corrompu(_)).

test(un_nombre_de_clauses_different_du_bilan_est_une_erreur, [setup(( synthetique(Reg), base_avec_registre(Reg, B) ))]) :-
    directory_file_path(B, 'defauts_ressource.pl', F), read_file_to_string(F, S, []),
    split_string(S, "\n", "", Ls), exclude([L]>>sub_string(L, 0, _, _, "defaut_ressource('T3', en, 'RES-9004'"), Ls, Ls1),
    atomic_list_concat(Ls1, '\n', T),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), format(O, "~w", [T]), close(O)),
    catch(fidelite:charger_registre_fichier(F), error(E, _), true), assertion(E = registre_corrompu(clauses(_, _))).

test(le_chargement_remplace_l_etat_precedent, [setup(( synthetique(Reg), base_avec_registre(Reg, B1), base_avec_registre(Reg, B2),
                                                       tmp_file(base_c14, B3), make_directory(B3), tmp_file(base_c14, B4), make_directory(B4) ))]) :-
    % registre de B1, puis registre de B2 (un autre fichier, même module) : aucune erreur de redéfinition, le registre est celui de B2
    fidelite:charger_registre_de_la_base(B1), assertion(fidelite:registre_des_defauts_charge),
    fidelite:charger_registre_de_la_base(B2), assertion(fidelite:registre_des_defauts_charge),
    directory_file_path(B2, 'defauts_ressource.pl', F2), module_property(defauts_ressource, file(F2c)), assertion(F2c == F2),
    % B3 déclare l'absence : plus de registre chargé, absence déclarée
    directory_file_path(B3, 'requetes_index.code.empreinte', E3),
    setup_call_cleanup(open(E3, write, O), format(O, "~q.~n", [code_produit(2, requetes_index, a, b, [], [], [sans_registre])]), close(O)),
    fidelite:charger_registre_de_la_base(B3),
    assertion(\+ fidelite:registre_des_defauts_charge), assertion(fidelite:registre_absent_declare),
    % B4 n'a ni l'un ni l'autre : erreur, et aucun état ne subsiste (ni registre, ni absence déclarée)
    catch(fidelite:charger_registre_de_la_base(B4), error(E4, _), true), assertion(E4 = existence_error(file, _)),
    assertion(\+ fidelite:registre_des_defauts_charge), assertion(\+ fidelite:registre_absent_declare).

test(registre_present_et_absent_des_entrees_de_l_index_perime_sans_le_parametre_sans_registre) :-
    racine(R), tmp_file(base_c14, B), make_directory(B),
    directory_file_path(B, 'requetes_index.pl', Src), setup_call_cleanup(open(Src, write, O), format(O, ":- module(requetes_index, []).~n", []), close(O)),
    Rel = 'oedipamaas/socle/fidelite.pl', directory_file_path(R, Rel, Fid), sha256_fichier(Fid, H),
    ecrire_empreinte_produit(B, requetes_index, R, [Rel-H], [], []),             % aucun paramètre sans_registre
    controler_produit(B, R, requetes_index, V0), assertion(V0 == ok),
    directory_file_path(B, 'defauts_ressource.pl', Reg), setup_call_cleanup(open(Reg, write, O2), format(O2, ":- module(defauts_ressource, []).~n", []), close(O2)),
    controler_produit(B, R, requetes_index, V1), assertion(V1 == perime(registre_ajoute)),
    sha256_fichier(Reg, HR),                                                       % l'index qui a lu le registre l'a dans ses entrées : à jour
    ecrire_empreinte_produit(B, requetes_index, R, [Rel-H], ['defauts_ressource.pl'-HR], []),
    controler_produit(B, R, requetes_index, V2), assertion(V2 == ok).

:- end_tests(c14_robustesse).

% ------------------------------------------------------------------------------------------------------------------------------
% S1 : la jumelle d'une ligne désignée qui a importé le nom du libellé défectueux (95B(HELEN) en, « Hypsipylé » du libellé fr)
% ------------------------------------------------------------------------------------------------------------------------------

base_disponible_dev :-
    getenv('OEDIPAMAAS_BASE', B), forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( directory_file_path(B, F, P), exists_file(P) )),
    directory_file_path(B, 'defauts_ressource.pl', R), exists_file(R).

:- begin_tests(c14_cles_importees, [condition(base_disponible_dev)]).

test(la_jumelle_de_95B_HELEN_importe_le_nom_du_libelle_fautif_et_une_jumelle_saine_ne_change_pas) :-
    getenv('OEDIPAMAAS_BASE', Base), racine(R), dossier_des_tests(D), directory_file_path(D, 'donnees_defauts/helen_dev.pl', Prog),
    setup_call_cleanup(
        process_create(path(swipl), [Prog, R, Base, '95B(HELEN)', '11H(PETER)'], [stdout(pipe(Out)), stderr(null), process(Pid), environment(['LANG'='C.UTF-8'])]),
        ( read_string(Out, _, Texte), process_wait(Pid, Sta) ), close(Out)),
    assertion(Sta == exit(0)),
    split_string(Texte, "\n", "", Ls), findall(T, ( member(L, Ls), L \== "", term_string(T, L) ), Ts),
    assertion(memberchk(ligne('95B(HELEN)', fr, partielle, [defaut_de_ressource(_)]), Ts)),
    assertion(memberchk(ligne('95B(HELEN)', en, partielle, [defaut_de_ressource_importe('RES-0031')]), Ts)),
    assertion(memberchk(ligne('11H(PETER)', en, compilee, []), Ts)),
    assertion(memberchk(ligne('11H(PETER)', fr, compilee, []), Ts)).

:- end_tests(c14_cles_importees).
