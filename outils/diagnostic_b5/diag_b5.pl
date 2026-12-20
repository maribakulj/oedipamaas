:- encoding(utf8).
/*  QB5-2 : la commande de mesure C_E / C_X / C_C (SPEC_CE.md, § 6). Hors production, aucun changement du noyau.

        swipl -g main -t halt outils/diagnostic_b5/diag_b5.pl -- COMMANDE [options]

      temoins                          les dix témoins de l'étude B5 / F2-L1 (temoins.pl), K construit en mémoire
      ksa  [--ksa1] [--generes] [--n N] [--graines g1,g2,…] [--familles f1,f2,…] [--mode complet|attestees_seules]
                                       le K de la campagne A (KSA-3, mode complet par défaut) et son jeu : les 77 cas ciblés (ksa1) et les
                                       cas générés (sans option : les deux ; --n : cas générés par famille et par graine)
      instances FICHIER.jsonl [--mode M]
                                       un export de la campagne A (ksa_cli.pl exporter) : le K de chaque instance, du mode demandé
      k DOSSIER_K --documents FICHIER  un K compilé (oedipamaas/k/construire.pl) chargé par connaissances_k:charger/1, et des documents :
                                       FICHIER.jsonl (export de la campagne A : seuls la langue du texte, la langue de la requête, le graphe et la
                                       requête sont lus, jamais les marques) ou FICHIER.pl (des termes document(Id, LT, LQ, Graphe, Requete),
                                       Graphe et Requete au format de ksa_cas.pl). Les textes ne sont pas analysés : l'outil prend des graphes.

      options communes : --sortie DIR       (défaut /home/user/donnees/etudes/qb5_2 ; refusé dans le dépôt)
                         --nom NOM          le nom des fichiers NOM.tsv et NOM.resume.txt (défaut : la commande)
                         --limite S         durée maximale du lot, en secondes (défaut 3600) : passée, l'outil s'arrête, le dit et sort avec le code 3
                         --delai-critere S  durée maximale du critère sur une preuve (défaut 20) : passée, la valeur est delai_depasse

    Codes de sortie : 0 ; 1 une erreur imprévue sur au moins une conclusion (la ligne est écrite) ; 2 une option ou une entrée invalide ;
    3 la limite de durée est atteinte (le TSV est partiel : le résumé le dit).  Un lot vide est une erreur (code 2).  */
:- module(diag_b5, [ main/0, executer/6 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(error)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).
:- use_module(library(modules)).
:- use_module('../../tests/plunit/campagne_a/ksa_k').
:- use_module('../../tests/plunit/campagne_a/ksa_gen', [ ksa_familles/1, ksa_graines/1, ksa_effectif/2 ]).
:- use_module('../../tests/plunit/campagne_a/ksa_instances').
:- use_module('../../tests/plunit/campagne_a/ksa_export', [ ksa_lire_instances/2, ksa_instance_de_json/2 ]).
:- use_module('../../tests/plunit/campagne_a/ksa_harnais', [ ksa_graphe_de/3 ]).
:- use_module(critere_b5, []).
:- use_module(temoins).
:- use_module(diagnostic_b5).

:- prolog_load_context(directory, D), asserta(ici(D)).
:- dynamic ici/1.

sortie_par_defaut('/home/user/donnees/etudes/qb5_2').

% =====================================================================================================================
% La ligne de commande
% =====================================================================================================================

main :-
    current_prolog_flag(argv, Argv),
    catch(( main_(Argv, Code) ),
          error(Formal, Ctx),
          ( print_message(error, error(Formal, Ctx)), format(user_error, "diag_b5 : entrée ou option invalide~n", []), Code = 2 )),
    halt(Code).

main_(Argv, Code) :-
    (   Argv = [Cmd|Rest] -> true ; throw(error(usage_diag_b5, context(main/0, 'voir l''en-tête de diag_b5.pl'))) ),
    options(Cmd, Rest, Positionnels, Opts),
    commande(Cmd, Positionnels, Opts, Code).

options(_, [], [], []).
options(C, ['--ksa1'|T], P, [ksa1|O]) :- !, options(C, T, P, O).
options(C, ['--generes'|T], P, [generes|O]) :- !, options(C, T, P, O).
options(C, ['--sortie', D|T], P, [sortie(D)|O]) :- !, options(C, T, P, O).
options(C, ['--nom', N|T], P, [nom(N)|O]) :- !, options(C, T, P, O).
options(C, ['--documents', F|T], P, [documents(F)|O]) :- !, options(C, T, P, O).
options(C, ['--mode', M|T], P, [mode(M)|O]) :- !,
    ( memberchk(M, [complet, attestees_seules]) -> true ; domain_error(mode_de_k, M) ), options(C, T, P, O).
options(C, ['--n', A|T], P, [n(N)|O]) :- !, entier_positif(A, N), options(C, T, P, O).
options(C, ['--limite', A|T], P, [limite(N)|O]) :- !, nombre_positif(A, N), options(C, T, P, O).
options(C, ['--delai-critere', A|T], P, [delai_critere(N)|O]) :- !, nombre_positif(A, N), options(C, T, P, O).
options(C, ['--graines', A|T], P, [graines(Gs)|O]) :- !,
    atomic_list_concat(Parts, ',', A), maplist([X, G]>>( atom_number(X, G), integer(G) ), Parts, Gs), options(C, T, P, O).
options(C, ['--familles', A|T], P, [familles(Fs)|O]) :- !, atomic_list_concat(Fs, ',', A),
    ksa_familles(Tous), ( forall(member(F, Fs), memberchk(F, Tous)) -> true ; domain_error(familles_de_ksa, A) ), options(C, T, P, O).
options(_, [X|_], _, _) :- sub_atom(X, 0, _, _, '--'), !, domain_error(option_de_diag_b5, X).
options(C, [X|T], [X|P], O) :- options(C, T, P, O).

entier_positif(A, N) :- ( atom_number(A, N), integer(N), N > 0 -> true ; domain_error(entier_positif, A) ).
nombre_positif(A, N) :- ( atom_number(A, N), number(N), N > 0 -> true ; domain_error(nombre_positif, A) ).

opt(Opts, Cle, Val, Defaut) :- T =.. [Cle, Val0], ( memberchk(T, Opts) -> Val = Val0 ; Val = Defaut ).

% --- les commandes : chacune donne un nom, des informations, une source et un traitement (des fermetures qualifiées) --------
commande(temoins, [], Opts, Code) :- !,
    noms_des_temoins(Ns),
    executer(temoins, Opts, info('les dix témoins de l\'étude B5/F2-L1', ['K'-'construit en mémoire (ksa_k.pl), mode complet']),
             diag_b5:source_liste(Ns), diag_b5:traiter_temoin(Opts), Code).
commande(ksa, [], Opts, Code) :- !,
    opt(Opts, mode, Mode, complet),
    executer(ksa_3, Opts, info('K KSA-3 de la campagne A et son jeu', ['K'-'KSA-3', mode-Mode, jeu-'ksa1 et/ou cas générés']),
             diag_b5:source_ksa(Opts), diag_b5:traiter_instance(Mode, Opts), Code).
commande(instances, [F], Opts, Code) :- !,
    opt(Opts, mode, Mode, complet),
    ( exists_file(F) -> true ; existence_error(file, F) ),
    file_base_name(F, B),
    executer(B, Opts, info('export de la campagne A', ['K'-'celui de chaque instance', mode-Mode, fichier-F]),
             diag_b5:source_jsonl(F), diag_b5:traiter_instance(Mode, Opts), Code).
commande(k, [Dossier], Opts, Code) :- !,
    ( memberchk(documents(Docs), Opts) -> true ; throw(error(option_manquante('--documents'), _)) ),
    ( exists_file(Docs) -> true ; existence_error(file, Docs) ),
    ici(Ici), absolute_file_name('../../oedipamaas/k/connaissances_k', CK, [relative_to(Ici), file_type(prolog)]),
    use_module(CK, []),
    connaissances_k:charger(Dossier),
    critere_b5:oublier_cache,
    file_base_name(Docs, B),
    executer(B, Opts, info('K compilé et documents', ['K'-Dossier, documents-Docs]),
             diag_b5:source_documents(Docs), diag_b5:traiter_document(connaissances_k, Opts), Code).
commande(C, _, _, _) :- domain_error(commande_de_diag_b5, C).

% =====================================================================================================================
% L'exécution d'un lot
% =====================================================================================================================

%!  executer(+Nom, +Options, +Info, +Source, +Traiter, -Code)    Source(Cb) appelle Cb(Item) ; Traiter(Item, Ligne ou ecarte(Raison))
executer(Nom, Opts, Info, Source, Traiter, Code) :-
    ( memberchk(sortie(Dir1), Opts) -> true ; sortie_par_defaut(Dir1) ),
    controler_sortie(Dir1), make_directory_path(Dir1),
    opt(Opts, nom, Nom1, Nom), atom_concat(Nom1, '.tsv', FT), atom_concat(Nom1, '.resume.txt', FR),
    directory_file_path(Dir1, FT, Tsv), directory_file_path(Dir1, FR, Resume),
    opt(Opts, limite, Lim, 3600),
    ecrire_lot(Tsv, Source, [traiter(Traiter), limite(Lim)], Lignes, Stats, []),
    Stats = stats(N, _, Arret, _),
    (   N =:= 0 -> throw(error(lot_vide(Nom1), context(diag_b5:executer/6, 'aucune conclusion traitée : un ensemble attendu est vide'))) ; true ),
    Info = info(Titre, Infos),
    resume_texte(Lignes, info(Titre, Infos, Stats), Texte),
    setup_call_cleanup(open(Resume, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)),
    format("~w", [Texte]),
    format("fichiers : ~w ; ~w~n", [Tsv, Resume]),
    (   Arret == limite_atteinte -> format(user_error, "diag_b5 : limite de durée atteinte, résultat partiel~n", []), Code = 3
    ;   aggregate_all(count, ( member(L, Lignes), get_dict('statut_K', L, erreur(erreur_imprevue)) ), NE), NE > 0
    ->  format(user_error, "diag_b5 : ~d conclusions en erreur imprévue (voir le TSV)~n", [NE]), Code = 1
    ;   Code = 0 ).

% les données ne vont jamais dans le dépôt
controler_sortie(D) :-
    ici(Ici), absolute_file_name('../..', Racine, [relative_to(Ici), file_type(directory)]),
    atom_concat(Racine, '/', RacineSl),
    absolute_file_name(D, DA),
    (   ( DA == Racine ; sub_atom(DA, 0, _, _, RacineSl) )
    ->  throw(error(sortie_dans_le_depot(DA), context(diag_b5, 'les sorties vont sous /home/user/donnees/, jamais dans le dépôt')))
    ;   true ).

% =====================================================================================================================
% Les sources et les traitements
% =====================================================================================================================

source_liste(L, Cb) :- forall(member(X, L), call(Cb, X)).

% --- les témoins ------------------------------------------------------------------------------------------------------------
traiter_temoin(Opts, Nom, Ligne) :-
    temoin(Nom, Fs, GF, Req0, _),
    Q = requete(q, Req0),
    ksa_graphe_de(en, GF, G),
    Doc = doc(Nom, Nom, temoin, en, en, G, Q, false),
    avec_k_de_marques(Nom, complet, Fs, [], Doc, Opts, Ligne).

% --- les instances de la campagne A ---------------------------------------------------------------------------------------------
source_ksa(Opts, Cb) :-
    ksa_charger_cas,
    opt(Opts, mode, Mode, complet),
    (   veut_ksa1(Opts) -> ksa_instances_ksa1(Is), forall(member(I, Is), call(Cb, I)) ; true ),
    (   veut_generes(Opts)
    ->  ksa_graines(G0), opt(Opts, graines, Gs, G0), ksa_familles(F0), opt(Opts, familles, Fs, F0),
        forall(( member(Fam, Fs), member(G, Gs) ),
               (   ( memberchk(n(N), Opts) -> true ; ksa_effectif(Fam, N) ),
                   forall(( between(1, N, I1), I is I1 - 1 ),
                          (   ksa_instance_generee(Fam, G, I, Mode, Inst), call(Cb, Inst) ))
               ))
    ;   true ).
veut_ksa1(Opts) :- ( memberchk(ksa1, Opts) ; \+ memberchk(generes, Opts) ), !.
veut_generes(Opts) :- ( memberchk(generes, Opts) ; \+ memberchk(ksa1, Opts) ), !.

source_jsonl(F, Cb) :-
    ksa_charger_cas,
    ksa_lire_instances(F, Objets),
    forall(member(O, Objets), ( ksa_instance_de_json(O, Inst), call(Cb, Inst) )).

traiter_instance(Mode, Opts, Inst, R) :-
    (   get_dict(mode, Inst, Mode0), Mode0 \== Mode -> R = ecarte(mode)
    ;   get_dict(inc, Inst, Inc), Inc \== none -> R = ecarte(inc6_d_oracle)
    ;   get_dict(politique, Inst, Pol), Pol \== historique -> R = ecarte(politique)
    ;   instance_vers_document(Inst, Opts, Doc, Marques),
        Doc = doc(Id, _, _, _, _, _, _, _),
        get_dict(source, Inst, Source),
        (   Source == ksa1 -> KOpts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)] ; KOpts = [] ),
        progression,
        avec_k_de_marques(Id, Mode, Marques, KOpts, Doc, Opts, R)
    ).

% le K d'une instance n'existe que le temps de la conclusion ; une construction de K invalide est une ligne d'erreur, jamais omise
avec_k_de_marques(Id, Mode, Marques, KOpts, Doc, Opts, Ligne) :-
    (   catch(ksa_k_temporaire(Id, Mode, Marques, KOpts, diag_b5:corps(Doc, Opts, Ligne)), E, ( construction_en_erreur(Doc, E, Ligne) ))
    ->  true
    ;   construction_en_erreur(Doc, echec_de_la_construction_de_k, Ligne) ).

corps(Doc, Opts, Ligne, K) :-
    critere_b5:oublier_cache,
    diagnostiquer(K, Doc, Opts, Ligne0),
    Ligne = Ligne0.

construction_en_erreur(doc(Id, Cas, Fam, _, _, _, _, Prevue), E, Ligne) :-
    ( Prevue == true -> Genre = erreur_prevue ; Genre = erreur_imprevue ),
    ( E = error(F, _) -> T = F ; T = E ), format(string(Txt), "construction de K : ~q", [T]),
    Ligne = l{ id: Id, cas: Cas, famille: Fam, lot: '-', statut_K: erreur(Genre), statut_Kmoins: '-', aretes_refutees: '-', nb_preuves: 0,
               v_K: '-', v_Kmoins: '-', 'C_E': '-', 'C_X': '-', 'C_C': '-', ce_verificateur: '-', accord_ce: '-', qualification: '-',
               'INC6_arete': '-', inc6_composante_contaminee: '-', temoins: '-', diag_lot2: '-', remarque: Txt, ms: 0 }.

progression :-
    (   nb_current(diag_n, N), integer(N), N > 0, N mod 2000 =:= 0 -> format(user_error, "diag_b5 : ~d conclusions~n", [N]) ; true ).

% --- les documents d'un K compilé -----------------------------------------------------------------------------------------------
source_documents(F, Cb) :-
    (   file_name_extension(_, jsonl, F)
    ->  ksa_charger_cas, ksa_lire_instances(F, Objets),
        forall(member(O, Objets), ( ksa_instance_de_json(O, Inst), call(Cb, Inst) ))
    ;   file_name_extension(_, pl, F)
    ->  setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_documents(S, Cb), close(S))
    ;   domain_error(documents_jsonl_ou_pl, F) ).
lire_documents(S, Cb) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = document(Id, LT, LQ, G, Q) -> call(Cb, doc(Id, LT, LQ, G, Q)), lire_documents(S, Cb)
    ;   domain_error(terme_document, T) ).

traiter_document(K, Opts, Item, Ligne) :-
    (   Item = doc(Id, LT, LQ, G0, Q) -> Fam = '-', Prevue = false
    ;   is_dict(Item), get_dict(id, Item, Id), get_dict(lt, Item, LT), get_dict(lq, Item, LQ), get_dict(graphe, Item, G0),
        get_dict(requete, Item, Q), Fam = '-', Prevue = false
    ),
    ksa_graphe_de(LT, G0, G),
    diagnostiquer(K, doc(Id, Id, Fam, LT, LQ, G, Q, Prevue), Opts, Ligne).
