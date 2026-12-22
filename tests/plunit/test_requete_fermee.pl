/*  Les tests de l'implémenteur de outils/mesure/requete_fermee.pl (la requête fermée d'une notation sur un texte ;
    PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3) : refus avant toute écriture, sorties, comptes, déterminisme, délai.

    Sans K réel ni base réelle : une base minimale factice (tests/plunit/donnees_requete_fermee/, ses .qlf compilés dans un dossier
    temporaire) et le K de CI, construit depuis les extraits redistribuables (oedipamaas/k/configs/ci.pl, usage(tests)). L'outil se lance comme
    en production, en sous-processus. Les tests qui lisent un texte demandent UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) : sans
    ces variables, ils sont sautés avec un message ; les refus n'en demandent pas.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- encoding(utf8).

:- prolog_load_context(directory, D), file_directory_name(D, D1), file_directory_name(D1, R), assertz(racine_depot(R)).
:- dynamic racine_depot/1, base_construite/1, k_construit/1.

udpipe_present :-
    (   getenv('OEDIPAMAAS_UDPIPE', B), B \== '', getenv('OEDIPAMAAS_MODELES', M), M \== '' -> true
    ;   format(user_error, "test_requete_fermee : SAUTÉ (OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES requis)~n", []), fail ).

% --- la base et le K de test ----------------------------------------------------------------------------------------------
dossier_base(D) :-
    (   base_construite(D0) -> D = D0
    ;   tmp_file(requete_fermee_base, D), make_directory_path(D),
        racine_depot(R), directory_file_path(R, 'tests/plunit/donnees_requete_fermee', Src),
        forall(member(F, ['iconclass.pl', 'wordnet.pl', 'ressources.pl', 'requetes_index.pl']),
               ( directory_file_path(Src, F, A), directory_file_path(D, F, B), copy_file(A, B) )),
        process_create(path(swipl), ['-g', 'maplist(qcompile, [\'iconclass.pl\', \'wordnet.pl\', \'ressources.pl\'])', '-t', halt],
                       [cwd(D), environment(['LC_ALL'='C.UTF-8']), process(P)]),
        process_wait(P, exit(0)),
        assertz(base_construite(D)) ).

dossier_k(D) :-
    (   k_construit(D0) -> D = D0
    ;   tmp_file(requete_fermee_k, D), racine_depot(R),
        process_create(path(swipl), ['oedipamaas/k/construire.pl', '--config', 'oedipamaas/k/configs/ci.pl', '--sortie', D],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut),
        (   Statut == exit(0) -> true ; throw(construction_de_k_echouee(Statut, Err)) ),
        assertz(k_construit(D)) ).

% un dossier qui n'est pas un K : suffit aux refus qui précèdent le chargement de K
faux_k(D) :- tmp_file(faux_k, D), make_directory_path(D).

% --- les fichiers d'entrée et l'outil ----------------------------------------------------------------------------------------
fichier(Texte, F) :- tmp_file(requete_fermee_entree, F), setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

paires(Lignes, F) :-
    findall(L, ( member(I-N, Lignes), format(string(L), "~w\t~w\n", [I, N]) ), Ls),
    atomics_to_string(["id_texte\tnotation\n"|Ls], T), fichier(T, F).

entrees(Docs, F) :-
    findall(L, ( member(D, Docs), with_output_to(string(S), json_write_dict(current_output, D, [width(0)])), string_concat(S, "\n", L) ), Ls),
    atomics_to_string(Ls, T), fichier(T, F).

documents([_{id: "a", description: "Une licorne est couchée.", langue: "fr"},
           _{id: "b", description: "Un dragon est couché.", langue: "fr"},
           _{id: "t", titre: "Licorne", langue: "fr"},
           _{id: "r", description: "Une femme tient une licorne.", langue: "fr"}]).

lancer(Paires, Entrees, Sortie, Extra, Perime, Code, Err) :-
    racine_depot(R),
    process_create(path(swipl), ['outils/mesure/requete_fermee.pl', Paires, Entrees, Sortie|Extra],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8', 'OEDIPAMAAS_INDEX_PERIME'=Perime]), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).

% un refus : code 2, le terme nommé sur la sortie d'erreur, aucun dossier créé
refuse(PairesL, Docs, Extra, Perime, Attendu) :-
    paires(PairesL, P), entrees(Docs, E), refuse_fichiers(P, E, Extra, Perime, Attendu).
refuse_fichiers(P, E, Extra, Perime, Attendu) :-
    tmp_file(requete_fermee_sortie, S),
    lancer(P, E, S, Extra, Perime, Code, Err),
    assertion(Code == 2),
    ( sub_string(Err, _, _, _, Attendu) -> true ; format(user_error, "~s~n", [Err]), fail ),
    \+ exists_directory(S).

options(Opts) :- dossier_base(B), faux_k(K), Opts = ['--base', B, '--k', K].

executer(PairesL, Extra, Sortie) :-
    documents(Docs), paires(PairesL, P), entrees(Docs, E), dossier_base(B), dossier_k(K),
    ( nonvar(Sortie) -> true ; tmp_file(requete_fermee_sortie, Sortie) ),
    lancer(P, E, Sortie, ['--base', B, '--k', K, '--k-essai'|Extra], accepter, Code, Err),
    (   Code =:= 0 -> true ; throw(outil_en_echec(Code, Err)) ).

lignes(Sortie, Ls) :-
    directory_file_path(Sortie, 'requete_fermee.jsonl', F),
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", Ps0), once(append(Ps, [""], Ps0)),
    maplist([S, D]>>( atom_json_dict(S, D, []) ), Ps, Ls).
manifeste(Sortie, M) :-
    directory_file_path(Sortie, 'MANIFESTE_requete_fermee.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)).
octets(Sortie, O) :- directory_file_path(Sortie, 'requete_fermee.jsonl', F), read_file_to_string(F, O, []).

:- begin_tests(requete_fermee_refus).

test(entete_inattendu) :-
    options(O), documents(D), fichier("id\tnotation\na\tT1\n", P), entrees(D, E), refuse_fichiers(P, E, O, accepter, "paires_entete_inattendu").
test(ligne_mal_formee) :-
    options(O), documents(D), fichier("id_texte\tnotation\na\tT1\textra\n", P), entrees(D, E), refuse_fichiers(P, E, O, accepter, "paire_mal_formee").
test(sans_paire) :-
    options(O), documents(D), refuse([], D, O, accepter, "paires_sans_paire").
test(paire_repetee) :-
    options(O), documents(D), refuse(['a'-'T1', 'a'-'T1'], D, O, accepter, "paire_repetee").
test(texte_absent) :-
    options(O), documents(D), refuse(['a'-'T1', 'z'-'T1'], D, O, accepter, "texte_absent_des_entrees").
test(notation_absente) :-
    options(O), documents(D), refuse(['a'-'T9'], D, O, accepter, "notation_absente_de_la_base").
test(notation_absente_dans_la_langue_du_texte) :-
    options(O), refuse(['a'-'T1'], [_{id: "a", description: "A unicorn.", langue: "en"}], O, accepter, "notation_absente_de_la_base").
test(entree_refusee_par_la_commande) :-
    options(O), refuse(['a'-'T1'], [_{id: "a", description: "Un lion.", langue: "de"}], O, accepter, "entree_refusee").
test(identifiant_repete) :-
    options(O), refuse(['a'-'T1'], [_{id: "a", description: "Un lion."}, _{id: "a", description: "Un ours."}], O, accepter, "identifiant_repete").
test(index_perime_sans_derogation) :-
    options(O), documents(D), refuse(['a'-'T1'], D, O, '', "index_perime").
test(base_incomplete) :-
    faux_k(K), faux_k(B), documents(D), refuse(['a'-'T1'], D, ['--base', B, '--k', K], accepter, "base_incomplete").
test(k_historique) :-
    dossier_base(B), documents(D), refuse(['a'-'T1'], D, ['--base', B, '--k', historique], accepter, "historique").
test(sans_k) :-
    dossier_base(B), documents(D), refuse(['a'-'T1'], D, ['--base', B], accepter, "--k").
test(k_non_chargeable) :-
    options(O), documents(D), refuse(['a'-'T1'], D, O, accepter, "k_non_chargeable").
test(k_d_essai_refuse) :-
    dossier_base(B), dossier_k(K), documents(D), refuse(['a'-'T1'], D, ['--base', B, '--k', K], accepter, "k_d_essai_refuse").
test(base_invalide, [forall(member(Fichier-Ajout, ['requetes_index.pl'-"requete_compilee('X', fr, classe, aucune aucune, x, [], y).\n",
                                                   'requetes_index.pl'-"requete_compilee('X', fr, classe, requete('X', type(v(x), lion\n"]))]) :-
    nouvelle_base_abimee(Fichier, Ajout, B), dossier_k(K), documents(D),
    refuse(['a'-'T1'], D, ['--base', B, '--k', K, '--k-essai'], accepter, "base_invalide").
test(option_d_entree_refusee, [forall(member(Opt, [budget, delai_ms]))]) :-
    options(O), dict_pairs(Os, o, [Opt-1000]),
    refuse(['a'-'T1'], [_{id: "a", description: "Un lion.", langue: "fr", options: Os}], O, accepter, "option_d_entree_non_appliquee").
test(delai_non_fini, [forall(member(V, ['inf', '1.0Inf', '1.5NaN', abc]))]) :-
    options(O0), append(O0, ['--delai', V], O), documents(D), refuse(['a'-'T1'], D, O, accepter, "delai_non_").
% sous --ecraser, un refus ne touche pas à la mesure existante
test(refus_sous_ecraser) :-
    options(O0), append(O0, ['--ecraser'], O), documents(D), paires(['a'-'T9'], P), entrees(D, E), faux_k(S),
    directory_file_path(S, 'requete_fermee.jsonl', F),
    setup_call_cleanup(open(F, write, W), write(W, ancienne), close(W)),
    lancer(P, E, S, O, accepter, Code, Err),
    assertion(Code == 2), assertion(sub_string(Err, _, _, _, "notation_absente_de_la_base")),
    read_file_to_string(F, T, []), assertion(T == "ancienne"), directory_member_count(S, 1).
test(delai_non_positif) :-
    options(O0), append(O0, ['--delai', '0'], O), documents(D), refuse(['a'-'T1'], D, O, accepter, "delai_non_positif").
test(sortie_existante) :-
    options(O), documents(D), paires(['a'-'T1'], P), entrees(D, E), faux_k(S),
    lancer(P, E, S, O, accepter, Code, Err),
    assertion(Code == 2), assertion(sub_string(Err, _, _, _, "permission_error")),
    directory_member_count(S, 0).

:- end_tests(requete_fermee_refus).

% les règles de la marque candidats_plus_stricts_que_le_noyau, sur des graphes écrits à la main (dont une source citée, que les textes des
% tests ne produisent pas) : l'outil est chargé par le but de -g, qui s'arrête avant son main
:- begin_tests(requete_fermee_marque).

test(regles_de_la_marque) :-
    racine_depot(R),
    Cite = "[enonciateur(e1, cite(v)), portee(e1, represente), polarite(e1, pos), modalite(e1, affirme)]",
    Recit = "[enonciateur(e1, cite(v)), portee(e1, source), polarite(e1, pos), modalite(e1, affirme)]",
    format(string(G), "use_module('outils/mesure/requete_fermee.pl', []), P = requete_fermee:candidats_plus_stricts, \c
        ( call(P, [], type(x, lion), true, 0), \\+ call(P, [], type(x, lion), false, 0), \\+ call(P, [], type(x, lion), null, 0), \c
          \\+ call(P, [], type(x, lion), true, 1), \\+ call(P, [], nom(x, []), null, 0), \c
          call(P, [], role(e, agent, x), false, 1), call(P, [], evenement(e, tenir), null, 1), \c
          call(P, ~s, type(x, lion), false, 1), call(P, ~s, propriete(x, jeune), null, 0), call(P, ~s, relation(x, sur, y), false, 0), \c
          \\+ call(P, ~s, nom(x, []), false, 1), \\+ call(P, ~s, type(x, lion), false, 1) -> halt(0) ; halt(1) )",
           [Cite, Cite, Cite, Cite, Recit]),
    process_create(path(swipl), ['-g', G, '-t', 'halt(3)'], [cwd(R), environment(['LC_ALL'='C.UTF-8']), process(Pid)]),
    process_wait(Pid, Statut), assertion(Statut == exit(0)).

:- end_tests(requete_fermee_marque).

nouvelle_base_abimee(Fichier, Ajout, B) :-
    dossier_base(B0), tmp_file(requete_fermee_base_abimee, B), copy_directory(B0, B),
    directory_file_path(B, Fichier, F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), write(S, Ajout), close(S)).

directory_member_count(D, N) :- findall(F, directory_member(D, F, []), Fs), length(Fs, N).

:- begin_tests(requete_fermee_sorties, [condition(udpipe_present)]).

% une ligne par paire, dans l'ordre des paires (les textes s'entrecroisent) ; les statuts attendus : « licorne » est dans le texte a (mot égal au
% type), « dragon » ne l'est pas ; T2 n'a pas de requête ; le document t n'a qu'un titre (aucun texte de figure)
% « licorne » a un sens dans le K de CI, qui est en mode attestees_seules (aucun inventaire exhaustif) : l'appui est conditionnel, donc
% etablie_sous_hypotheses (hypothèse inventaire_non_exhaustif), jamais etablie
test(lignes_dans_l_ordre_des_paires_et_statuts) :-
    executer(['b'-'T1', 'a'-'T1', 'a'-'T2', 'b'-'T2', 'a'-'T3', 't'-'T1'], [], S), lignes(S, Ls),
    findall(I-N-St, ( member(L, Ls), I = L.id_texte, N = L.notation, St = L.statut ), Rs),
    Rs = ["b"-"T1"-St1, "a"-"T1"-St2, "a"-"T2"-"sans_requete", "b"-"T2"-"sans_requete", "a"-"T3"-"inconnue", "t"-"T1"-"sans_description"],
    assertion(St1 == "inconnue"),
    assertion(St2 == "etablie_sous_hypotheses").

test(atomes_manquants_et_satisfaits) :-
    executer(['a'-'T3'], [], S), lignes(S, [L]),
    assertion(L.statut_compilation == "partielle"),
    L.atomes = [M, Sat],
    assertion(M.satisfait == false), assertion(M.atome == "type(v(y),dragon)"), assertion(M.sorte == "lexical"),
    assertion(M.candidats == 1), assertion(M.mots == ["licorne"]), assertion(M.atteignant == 0), assertion(M.mots_atteignants == []),
    assertion(Sat.satisfait == true), assertion(Sat.atome == "type(v(x),licorne)"), assertion(Sat.atteignant == 1).

test(comptes_et_manifeste) :-
    executer(['a'-'T1', 'a'-'T2', 'b'-'T1'], [], S), lignes(S, Ls), manifeste(S, M),
    length(Ls, 3),
    assertion(M.comptes.paires == 3), assertion(M.comptes.textes == 2), assertion(M.test == true),
    assertion(M.comptes.statuts.sans_requete == 1), assertion(M.comptes.statuts.inconnue == 1),
    assertion(M.sorties.requete_fermee_jsonl.lignes == 3),
    assertion(M.k.usage == "tests"), assertion(string(M.k.empreinte_k)), assertion(string(M.base.sha256)),
    assertion(string(M.entrees.paires_tsv.sha256)), assertion(string(M.code.commit)),
    Marque = M.reglages.index_perime,
    assertion(sub_string(Marque, 0, _, _, "accepté malgré : requetes_index")),
    forall(member(L, Ls), assertion(L.index_perime == Marque)),
    forall(member(L, Ls), assertion(L.definition_candidats == "complement_04")).

test(atome_genre_sans_candidats_calcules) :-
    executer(['a'-'T4'], [], S), lignes(S, [L]), L.atomes = [A],
    assertion(A.sorte == "genre"), assertion(A.candidats == null), assertion(A.candidats_calcules == false),
    assertion(string(A.raison)), assertion(A.satisfait == false),
    assertion(\+ get_dict(candidats_plus_stricts_que_le_noyau, A, _)).

test(atomes_role_evenement_et_nom_et_leurs_marques) :-
    executer(['r'-'T5', 'a'-'T6'], [], S), lignes(S, [L1, L2]),
    findall(At-So-Marque,
            ( member(A, L1.atomes), At = A.atome, So = A.sorte,
              ( get_dict(candidats_plus_stricts_que_le_noyau, A, Marque) -> true ; Marque = absente ) ),
            Vus0),
    msort(Vus0, Vus),
    assertion(Vus == [ "evenement(v(e),tenir)"-"lexical"-true, "role(v(e),agent,v(x))"-"role"-true,
                       "type(v(x),femme)"-"lexical"-absente ]),
    once(( member(Ro, L1.atomes), Ro.sorte == "role" )), assertion(Ro.candidats == 1),
    L2.atomes = [N], assertion(N.sorte == "nom"), assertion(N.candidats == 0), assertion(N.satisfait == false),
    assertion(\+ get_dict(candidats_plus_stricts_que_le_noyau, N, _)).

test(deterministe_et_ecraser) :-
    Paires = ['a'-'T1', 'a'-'T3', 'b'-'T3'],
    executer(Paires, [], S1), executer(Paires, [], S2), octets(S1, O1), octets(S2, O2), assertion(O1 == O2),
    executer(Paires, ['--ecraser'], S1), octets(S1, O3), assertion(O3 == O1).

test(delai_depasse_est_un_statut_explicite) :-
    executer(['a'-'T1', 'a'-'T2'], ['--delai', '0.000001'], S), lignes(S, [L1, L2]), manifeste(S, M),
    assertion(L1.statut == "interrompu"), assertion(L1.etape == "lecture"), assertion(L1.atomes == null),
    assertion(L2.statut == "sans_requete"),
    assertion(M.comptes.statuts.interrompu == 1).

:- end_tests(requete_fermee_sorties).
