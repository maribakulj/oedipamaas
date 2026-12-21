:- encoding(utf8).
/*  Tests plunit de outils/comparaisons/agreger_mesures.pl, écrits d'après MESURER_PERFORMANCES.md : comptes justifiés (statut etabli ou
    conditionnel), établis, exploitables, classes d'usage, documents interrompus exclus des médianes, lecture en flux, identité
    série/parallèle par empreinte. Un petit dossier de mesures est construit sous un répertoire temporaire.
        swipl -g run_tests -t halt outils/comparaisons/tests/test_agreger_mesures.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(readutil)).

% le fichier testé est un script : on le charge sans lancer main (drapeau agreger_mesures_sans_main)
:- create_prolog_flag(agreger_mesures_sans_main, true, [type(boolean)]).
:- prolog_load_context(directory, D), directory_file_path(D, '../agreger_mesures.pl', F), load_files(F, [if(not_loaded)]).

% --- le dossier de mesures construit -----------------------------------------------------------------------------------------------

% code(Statut, Exploitable, Classe) : une ligne de codes de la sortie du moteur
code(St, Ex, Cl, _{notation: "X", satisfaction: _{statut: St}, exploitabilite: _{exploitable: Ex}, usage: _{classe: Cl},
                   preuve: _{bavard: "ne doit pas etre garde"}}).

% la sortie du moteur : A (3 justifiés dont 1 établi, 2 exploitables), B (interrompu : exclu des médianes), C (erreur, codes null),
% D (rien de justifié : incomplet et non certifié ne sont pas des codes justifiés)
lignes([L1, L2, L3, L4]) :-
    code("etabli", true, "certifie", Ca), code("conditionnel", true, "indicatif", Cb), code("conditionnel", false, "exploratoire", Cc),
    code("incomplet", false, "exploratoire", Cd), code("non_certifie", false, "exploratoire", Ce),
    L1 = _{document: "a", erreur: null, interruption: null, codes: [Ca, Cb, Cc, Cd, Ce], couts_ms: _{x: 1}},
    L2 = _{document: "b", erreur: null, interruption: _{cause: "delai", phase: "noyau"}, codes: [Ca], couts_ms: _{x: 2}},
    L3 = _{document: "c", erreur: _{code: "delai_depasse"}, interruption: null, codes: null, couts_ms: _{x: 3}},
    L4 = _{document: "d", erreur: null, interruption: null, codes: [Cd, Ce], couts_ms: _{x: 4}}.

mesure_doc(Id, Cpu, _{type: "document", id: Id, cpu_s: Cpu, mur_s: Cpu, inferences: 10,
                      etapes: _{lecteur: _{cpu_s: 0.1, mur_s: 0.1}, noyau: _{cpu_s: Cpu, mur_s: Cpu}, selection: _{cpu_s: 0.0, mur_s: 0.0}},
                      sous_etapes: _{indexation: _{cpu_s: 0.0}, raisonnement: _{cpu_s: 0.0}, verification: _{cpu_s: 0.0}, ecriture: _{cpu_s: 0.0}},
                      hors_etapes: _{cpu_s: 0.0}}).

ecrire_jsonl(F, Ds) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(D, Ds), ( json_write_dict(S, D, [width(0)]), nl(S) )), close(S)).

% DOSSIER avec parametres.json, entree.jsonl, serie_r1/ (s.jsonl, s.mesures_etapes.jsonl, time.txt)
construire(Dossier) :-
    tmp_file(agreger_test, Dossier), make_directory(Dossier),
    directory_file_path(Dossier, 'entree.jsonl', FE),
    ecrire_jsonl(FE, [_{id: "a", langue: "fr", genre: "description", texte: "t"}, _{id: "b", langue: "fr", genre: "description", texte: "t"},
                      _{id: "c", langue: "en", genre: "description", texte: "t"}, _{id: "d", langue: "fr", genre: "description", texte: "t"}]),
    directory_file_path(Dossier, 'parametres.json', FP),
    ecrire_jsonl(FP, [_{entree: FE, repetitions: 1, machine: _{coeurs: 1}}]),
    directory_file_path(Dossier, serie_r1, Sd), make_directory(Sd),
    directory_file_path(Sd, 's.jsonl', FS), lignes(Ls), ecrire_jsonl(FS, Ls),
    directory_file_path(Sd, 's.mesures_etapes.jsonl', FM),
    mesure_doc("a", 2.0, Ma), mesure_doc("b", 100.0, Mb), mesure_doc("c", 200.0, Mc), mesure_doc("d", 4.0, Md),
    ecrire_jsonl(FM, [Ma, Mb, Mc, Md,
                      _{type: "lot_fin", mur_s: 1.0, cpu_s: 1.0, memoire_kb: _{pic: 1000}}]),
    directory_file_path(Sd, 'time.txt', FT),
    setup_call_cleanup(open(FT, write, T), format(T, "\tUser time (seconds): 5.0~n\tSystem time (seconds): 1.0~n\tElapsed (wall clock) time (h:mm:ss or m:ss): 0:07.00~n", []), close(T)).

rapport(Dossier, R) :-
    directory_file_path(Dossier, 'rapport.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, R), close(S)).

lancer_agregation(Dossier) :-
    with_output_to(string(_), agreger_mesures:main([Dossier])).

:- begin_tests(agreger_mesures).

% les comptes d'un document : justifiés = etabli + conditionnel ; établis = etabli seul ; exploitables = exploitabilite.exploitable
test(comptes_via_le_flux, [true(R == r(false, 3, 1, 2, ["certifie"-1, "indicatif"-1])), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    agreger_mesures:resumes_lignes(F, Rs, 4),
    get_assoc("a", Rs, R).

test(interrompu_par_erreur_ou_interruption, [true(Is == [false, true, true, false]), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    agreger_mesures:resumes_lignes(F, Rs, _),
    findall(I, ( member(Id, ["a", "b", "c", "d"]), get_assoc(Id, Rs, r(I, _, _, _, _)) ), Is).

test(erreur_aux_codes_nuls_compte_zero, [true(R = r(true, 0, 0, 0, [])), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    agreger_mesures:resumes_lignes(F, Rs, _), get_assoc("c", Rs, R).

test(ni_incomplet_ni_non_certifie_ne_sont_justifies, [true(R = r(false, 0, 0, 0, [])), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    agreger_mesures:resumes_lignes(F, Rs, _), get_assoc("d", Rs, R).

% le flux ne garde rien de la ligne : l'accumulateur ne contient pas les preuves
test(les_preuves_ne_sont_pas_gardees, [setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    agreger_mesures:resumes_lignes(F, Rs, _),
    format(string(T), "~q", [Rs]),
    \+ sub_string(T, _, _, _, "bavard").

test(ligne_vide_ignoree_et_compte_des_lignes, [true(N == 4), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    setup_call_cleanup(open(F, append, S), format(S, "~n   ~n", []), close(S)),
    agreger_mesures:resumes_lignes(F, _, N).

test(flux_echec_leve_une_erreur, [throws(error(echec_de_lecture(_), _)), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    directory_file_path(D, 'serie_r1/s.jsonl', F),
    agreger_mesures:flux_json(F, [_, _, _]>>fail, 0, _).

test(fichier_absent_leve_une_erreur, [throws(error(existence_error(file, _), _))]) :-
    agreger_mesures:flux_json('/nonexistent/s.jsonl', [_, A, A]>>true, 0, _).

% le rapport : les interrompus (b : interruption, c : erreur) sont comptés à part et exclus des médianes
test(interrompus_exclus_des_medianes, [setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    lancer_agregation(D), rapport(D, R),
    T = R.temps_par_document,
    T.interrompus_par_repetition == [2],
    T.documents_par_repetition == 4,
    T.cpu_s.mediane.mediane =:= 3.0,        % a (2,0) et d (4,0) : la médiane de {2, 4} ; ni 100 ni 200
    T.cpu_s.max.mediane =:= 4.0.

test(rendement_justifies_etablis_exploitables, [setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    lancer_agregation(D), rapport(D, R),
    Rd = R.rendement_et_cout,
    % documents lus : a et d ; CPU 6 s ; justifiées 3 ; exploitables 2
    abs(Rd.annotations_justifiees_par_heure_cpu.mediane - 3 / (6 / 3600)) < 1.0e-6,
    abs(Rd.annotations_exploitables_par_heure_cpu.mediane - 2 / (6 / 3600)) < 1.0e-6,
    dict_pairs(Rd.exploitables_par_classe_d_usage, _, Cl), msort(Cl, [certifie-1, indicatif-1]).

test(sans_tarif_pas_de_cout, [setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    lancer_agregation(D), rapport(D, R),
    R.rendement_et_cout.cout_par_millier_exploitables.statut == "non_mesure".

test(tableau_ecrit, [setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    lancer_agregation(D), directory_file_path(D, 'tableau.md', F), exists_file(F).

% l'agrégation seule est déterministe : deux exécutions, le même rapport
test(agregation_deterministe, [setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    lancer_agregation(D), rapport(D, R1), lancer_agregation(D), rapport(D, R2), R1 == R2.

% identité série/parallèle : par empreinte, sans couts_ms
test(empreinte_ignore_couts_ms_et_distingue_le_reste) :-
    A = _{document: "a", codes: [], couts_ms: _{x: 1}}, B = _{document: "a", codes: [], couts_ms: _{x: 99}},
    C = _{document: "a", codes: [1], couts_ms: _{x: 1}},
    agreger_mesures:empreinte(A, Ha), agreger_mesures:empreinte(B, Hb), agreger_mesures:empreinte(C, Hc),
    Ha == Hb, Ha \== Hc.

test(identite_identiques, [true(Res == identiques), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    paralleliser(D, Dr, memes),
    directory_file_path(D, 'serie_r1/s.jsonl', FRef), agreger_mesures:empreintes_fichier(FRef, Ref),
    agreger_mesures:identite(Dr, Ref, Res).

test(identite_differentes, [true(Res = differentes(Msg)), setup(construire(D)), cleanup(delete_directory_and_contents(D))]) :-
    paralleliser(D, Dr, modifie),
    directory_file_path(D, 'serie_r1/s.jsonl', FRef), agreger_mesures:empreintes_fichier(FRef, Ref),
    agreger_mesures:identite(Dr, Ref, Res),
    Res = differentes(Msg),
    sub_string(Msg, _, _, _, "lignes paralleles : 4 ; lignes de la serie : 4 ; lignes paralleles absentes de la serie : 1").

% deux processus : les lignes de la série réparties (une sur deux), couts_ms différents ; « modifie » change un code
paralleliser(D, Dr, Mode) :-
    directory_file_path(D, 'par_2/r1', Dr),
    lignes(Ls0),
    findall(L, ( member(L0, Ls0), L = L0.put(couts_ms, _{x: 777}) ), Ls1),
    (   Mode == modifie -> Ls1 = [P|R], Ls2 = [P.put(codes, [])|R] ; Ls2 = Ls1 ),
    Ls2 = [A, B, C, E],
    directory_file_path(Dr, proc_0, P0), directory_file_path(Dr, proc_1, P1), make_directory_path(P0), make_directory_path(P1),
    directory_file_path(P0, 's.jsonl', F0), directory_file_path(P1, 's.jsonl', F1),
    ecrire_jsonl(F0, [A, C]), ecrire_jsonl(F1, [B, E]).

:- end_tests(agreger_mesures).
