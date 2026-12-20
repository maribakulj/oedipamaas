:- encoding(utf8).
/*  Campagne A, lot A2 : le script d'export, de couverture et d'exécution (SPEC_CAMPAGNE_A.md, § 4.3, § 3.1).

    swipl -g main -t halt tests/plunit/campagne_a/ksa_cli.pl -- COMMANDE [options]

      exporter  --sortie DIR [--ksa1] [--generes] [--n N] [--graines g1,g2,g3] [--familles f1,f2,…]
                  écrit sous DIR (jamais dans le dépôt) :
                    ksa1/instances.jsonl         les instances des 77 cas ciblés (une ligne JSON par instance)
                    generes/<famille>_<graine>.jsonl   les cas générés, dans chacun des deux modes
                    couverture.json              la couverture par famille et par graine (ksa_couverture.pl)
                    manifeste.json               versions, graines, empreintes des cas, SHA-256 de chaque fichier
                  --n N : le nombre de cas générés par famille et par graine (défaut : l'effectif de la spécification, ksa_effectif/2)
      couverture [--n N] [--graines …] [--familles …]     écrit la couverture sur la sortie standard, et échoue si une famille a un
                  mécanisme visé sous 5 %, un cas hors des bornes, ou (hors f10) un K invalide
      verifier  --sortie DIR      relit les fichiers exportés sous DIR : chaque ligne est du JSON, l'instance reconstruite se réécrit à l'identique
                  (octet pour octet), et le SHA-256 de chaque fichier est celui du manifeste ; échoue au premier écart
      executer  [--ksa1] [--generes] [--n N] [--graines …] [--familles …]    exécute les instances (harnais) et écrit le résumé

    Les données générées vont sous /home/user/donnees/campagne_a/KSA-2/ (--sortie est obligatoire : aucun défaut ne peut écrire dans le
    dépôt, et un chemin dans le dépôt est refusé). Aucun repli : une option inconnue, un nombre invalide ou une famille inconnue est une erreur.  */
:- module(ksa_cli, [ main/0, controler_sortie/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(sha)).
:- use_module(library(json)).
:- use_module(ksa_k).
:- use_module(ksa_gen).
:- use_module(ksa_struct).
:- use_module(ksa_couverture).
:- use_module(ksa_instances).
:- use_module(ksa_export).
:- use_module(ksa_harnais).

:- prolog_load_context(directory, D), asserta(ici(D)).
:- dynamic ici/1.

main :-
    current_prolog_flag(argv, Argv),
    (   Argv = [Cmd|Opts0] -> true ; throw(error(usage_ksa_cli, _)) ),
    options(Opts0, Opts),
    commande(Cmd, Opts).

% --- les options -----------------------------------------------------------------------------------------------------------
options([], []).
options(['--ksa1'|T], [ksa1|O]) :- !, options(T, O).
options(['--generes'|T], [generes|O]) :- !, options(T, O).
options(['--ksa4'|T], [ksa4|O]) :- !, options(T, O).
options(['--sortie', D|T], [sortie(D)|O]) :- !, options(T, O).
options(['--n', A|T], [n(N)|O]) :- !, ( atom_number(A, N), integer(N), N > 0 -> true ; domain_error(entier_positif, A) ), options(T, O).
options(['--graines', A|T], [graines(Gs)|O]) :- !,
    atomic_list_concat(Parts, ',', A), maplist([P, G]>>( atom_number(P, G), integer(G) ), Parts, Gs), options(T, O).
options(['--familles', A|T], [familles(Fs)|O]) :- !, atomic_list_concat(Fs, ',', A),
    ksa_familles_ksa4(Tous), ( forall(member(F, Fs), memberchk(F, Tous)) -> true ; domain_error(familles_de_ksa, A) ), options(T, O).
options([X|_], _) :- domain_error(option_de_ksa_cli, X).

opt(Opts, Cle, Val, Defaut) :- T =.. [Cle, Val0], ( memberchk(T, Opts) -> Val = Val0 ; Val = Defaut ).

graines_de(Opts, Gs) :- ksa_graines(G0), opt(Opts, graines, Gs, G0).
% KSA-3 par défaut (f1 à f10) ; `--ksa4` : KSA-4 = KSA-3 + f8i (amendement du 20/12, § 3.3) ; `--familles` : la liste donnée (f8i admise)
familles_de(Opts, Fs) :-
    (   memberchk(familles(Fs0), Opts) -> Fs = Fs0
    ;   memberchk(ksa4, Opts) -> ksa_familles_ksa4(Fs)
    ;   ksa_familles(Fs) ).
n_de(Opts, F, N) :- ( memberchk(n(N0), Opts) -> N = N0 ; ksa_effectif(F, N) ).

% --- les commandes ---------------------------------------------------------------------------------------------------------
commande(exporter, Opts) :- !, exporter(Opts).
commande(couverture, Opts) :- !, couverture(Opts).
commande(executer, Opts) :- !, executer(Opts).
commande(verifier, Opts) :- !, verifier(Opts).
commande(C, _) :- domain_error(commande_de_ksa_cli, C).

veut_ksa1(Opts) :- ( memberchk(ksa1, Opts) ; \+ memberchk(generes, Opts) ), !.
veut_generes(Opts) :- ( memberchk(generes, Opts) ; \+ memberchk(ksa1, Opts) ), !.

exporter(Opts) :-
    (   memberchk(sortie(D0), Opts) -> true ; throw(error(option_manquante('--sortie'), _)) ),
    absolute_file_name(D0, D),
    controler_sortie(D),
    make_directory_path(D),
    exporter_ksa1(D, Opts, Fichiers1),
    exporter_generes(D, Opts, Fichiers2, Empreintes),
    (   veut_generes(Opts)
    ->  couverture_json(Opts, CouvJson), directory_file_path(D, 'couverture.json', FC), ecrire_texte(FC, CouvJson)
    ;   true ),
    append(Fichiers1, Fichiers2, Fichiers),
    manifeste(D, Opts, Fichiers, Empreintes).

% aucune donnée générée dans le dépôt
controler_sortie(D) :-
    ici(Ici), absolute_file_name('../../..', Racine, [relative_to(Ici), file_type(directory)]),
    atom_concat(Racine, '/', RacineSl),
    absolute_file_name(D, DA),
    (   ( DA == Racine ; sub_atom(DA, 0, _, _, RacineSl) )
    ->  throw(error(sortie_dans_le_depot(DA), context(ksa_cli, 'les données générées ne vont jamais dans le dépôt')))
    ;   true ).

exporter_ksa1(D, Opts, Fichiers) :-
    (   veut_ksa1(Opts)
    ->  directory_file_path(D, ksa1, Dk), make_directory_path(Dk),
        directory_file_path(Dk, 'instances.jsonl', F),
        ksa_instances_ksa1(Insts), ksa_ecrire_instances(F, Insts),
        length(Insts, N), format(user_error, "ksa1 : ~d instances -> ~w~n", [N, F]),
        Fichiers = [fichier('ksa1/instances.jsonl', F, N)]
    ;   Fichiers = [] ).

exporter_generes(D, Opts, Fichiers, Empreintes) :-
    (   veut_generes(Opts)
    ->  directory_file_path(D, generes, Dg), make_directory_path(Dg),
        graines_de(Opts, Gs), familles_de(Opts, Fs),
        findall(f(Rel, F, N, Fam, G, Emp),
                ( member(Fam, Fs), member(G, Gs), n_de(Opts, Fam, NC),
                  format(atom(Rel), "generes/~w_~d.jsonl", [Fam, G]), directory_file_path(D, Rel, F),
                  ecrire_famille(F, Fam, G, NC, N, Emp),
                  format(user_error, "~w graine ~d : ~d cas, ~d instances -> ~w~n", [Fam, G, NC, N, F]) ),
                Rs),
        findall(fichier(Rel, F, N), member(f(Rel, F, N, _, _, _), Rs), Fichiers),
        findall(e(Fam, G, Emp), member(f(_, _, _, Fam, G, Emp), Rs), Empreintes)
    ;   Fichiers = [], Empreintes = [] ).

% écrit les NC cas de (Fam, G) dans les deux modes ; rend le nombre d'instances et l'empreinte de la famille et de la graine :
% le SHA-256 de la suite des empreintes de chaque cas
ecrire_famille(F, Fam, G, NC, N, Emp) :-
    ksa_modes(Modes),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( findall(H, ( between(1, NC, I1), I is I1 - 1,
                       ksa_gen:ksa_gen_cas(Fam, G, I, Cas), ksa_gen:ksa_empreinte_cas(Cas, H),
                       forall(member(M, Modes),
                              ( ksa_instance_generee(Fam, G, I, M, Inst), ksa_export_instance(Inst, J), json_ecrire(S, J), nl(S) )) ),
                  Hs),
          atomic_list_concat(Hs, ',', T), sha_hash(T, Hash, [algorithm(sha256)]), hash_atom(Hash, Emp),
          length(Modes, NM), N is NC * NM ),
        close(S)).

% --- la couverture ---------------------------------------------------------------------------------------------------------
couverture_json(Opts, Texte) :-
    graines_de(Opts, Gs), familles_de(Opts, Fs),
    findall(Famille,
            ( member(Fam, Fs), member(G, Gs), n_de(Opts, Fam, N),
              ksa_couverture(Fam, G, N, Couv), couv_json(Couv, Famille) ),
            Items),
    ksa_seuil_couverture(Seuil), format(string(SeuilS), "~w", [Seuil]),
    ksa_jeu_de_familles(Fs, Jeu), atom_string(Jeu, JeuS),
    with_output_to(string(Texte), json_ecrire(current_output, obj([jeu-JeuS, seuil-SeuilS, couvertures-Items]))).

couv_json(couv(Fam, G, N, Valides, Invalides, Flags, SousSeuil, Bornes),
          obj([famille-FamS, graine-G, n-N, valides-Valides, invalides-Invalides, depassent_les_bornes-Bornes,
               mecanismes-Ms, mecanismes_vises_sous_le_seuil-SS])) :-
    atom_string(Fam, FamS),
    findall(obj([mecanisme-MS, cas-C, part_pour_mille-PM]), ( member(M-C, Flags), atom_string(M, MS), PM is (C * 1000) // N ), Ms),
    findall(MS, ( member(M-_, SousSeuil), atom_string(M, MS) ), SS).

couverture(Opts) :-
    graines_de(Opts, Gs), familles_de(Opts, Fs),
    findall(Probleme,
            ( member(Fam, Fs), member(G, Gs), n_de(Opts, Fam, N),
              ksa_couverture(Fam, G, N, couv(_, _, _, Valides, Invalides, Flags, SousSeuil, Bornes)),
              format("~w graine ~d n=~d valides=~d invalides=~d bornes_depassees=~d~n  ~q~n", [Fam, G, N, Valides, Invalides, Bornes, Flags]),
              (   SousSeuil \== [] -> Probleme = sous_le_seuil(Fam, G, SousSeuil)
              ;   Bornes > 0 -> Probleme = bornes(Fam, G, Bornes)
              ;   Fam \== f10, Invalides > 0 -> Probleme = k_invalide(Fam, G, Invalides)
              ;   Fam == f10, Valides > 0 -> Probleme = k_valide_en_f10(G, Valides) ) ),
            Pbs),
    (   Pbs == [] -> format("couverture : aucun problème~n")
    ;   format(user_error, "couverture : problèmes ~q~n", [Pbs]), halt(1) ).

% --- la vérification des fichiers exportés ---------------------------------------------------------------------------------------
verifier(Opts) :-
    ksa_charger_cas,
    (   memberchk(sortie(D0), Opts) -> true ; throw(error(option_manquante('--sortie'), _)) ),
    absolute_file_name(D0, D),
    directory_file_path(D, 'manifeste.json', FM),
    setup_call_cleanup(open(FM, read, S, [encoding(utf8)]), json_read_dict(S, Man), close(S)),
    get_dict(fichiers_exportes, Man, Fichiers),
    findall(Pb, ( member(Fi, Fichiers), get_dict(chemin, Fi, Rel), directory_file_path(D, Rel, F),
                  verifier_fichier(F, Fi, Pb) ), Pbs),
    length(Fichiers, N),
    (   Pbs == [] -> format("verifier : ~d fichiers, aucun écart~n", [N])
    ;   format(user_error, "verifier : écarts ~q~n", [Pbs]), halt(1) ).

verifier_fichier(F, Fi, Pb) :-
    get_dict(sha256, Fi, Attendu0), atom_string(Attendu, Attendu0), ksa_sha256_fichier(F, Hex),
    get_dict(instances, Fi, NAttendu),
    (   Hex \== Attendu -> Pb = sha256_different(F)
    ;   setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lignes(S, Ls), close(S)),
        length(Ls, N),
        (   N =\= NAttendu -> Pb = nombre_de_lignes(F, N, NAttendu)
        ;   member(L, Ls), \+ ligne_aller_retour(L) -> Pb = ligne_non_relue_a_l_identique(F, L) ) ).

lignes(S, Ls) :- read_line_to_string(S, L), ( L == end_of_file -> Ls = [] ; Ls = [L|T], lignes(S, T) ).
ligne_aller_retour(L) :-
    open_string(L, Si), json_read_dict(Si, O), close(Si),
    ksa_instance_de_json(O, I), ksa_export_instance(I, J),
    with_output_to(string(L2), json_ecrire(current_output, J)), L2 == L.

% --- l'exécution -----------------------------------------------------------------------------------------------------------
executer(Opts) :-
    graines_de(Opts, Gs), familles_de(Opts, Fs),
    (   veut_ksa1(Opts)
    ->  ksa_instances_ksa1(Is), ksa_executer_tout(Is, Rs), ksa_resume(Rs, R), format("ksa1 : ~q~n", [R]),
        signaler(Rs)
    ;   true ),
    (   veut_generes(Opts)
    ->  ksa_modes(Modes),
        forall(( member(Fam, Fs), member(G, Gs) ),
               ( n_de(Opts, Fam, N),
                 findall(R1, ( between(1, N, I1), I is I1 - 1, member(M, Modes), ksa_instance_generee(Fam, G, I, M, Inst),
                               ksa_executer(Inst, R1) ), Rs1),
                 ksa_resume(Rs1, Re), format("~w graine ~d : ~q~n", [Fam, G, Re]), signaler(Rs1) ))
    ;   true ).
signaler(Rs) :-
    forall(( member(R, Rs), get_dict(bilan, R, B), B = erreur(_, _) ), ( get_dict(id, R, Id), format("  ERREUR ~w ~q~n", [Id, B]) )),
    forall(( member(R, Rs), get_dict(anomalies, R, A), A \== [] ), ( get_dict(id, R, Id), format("  CONSTAT ~w ~q~n", [Id, A]) )).

% --- le manifeste ----------------------------------------------------------------------------------------------------------
manifeste(D, Opts, Fichiers, Empreintes) :-
    graines_de(Opts, Gs), familles_de(Opts, Fs),
    findall(obj([chemin-RelS, instances-N, sha256-HS]),
            ( member(fichier(Rel, F, N), Fichiers), ksa_sha256_fichier(F, H), atom_string(Rel, RelS), atom_string(H, HS) ), FJ),
    findall(obj([famille-FamS, graine-G, empreinte-ES]), ( member(e(Fam, G, E), Empreintes), atom_string(Fam, FamS), atom_string(E, ES) ), EJ),
    fichiers_du_code(Codes),
    findall(obj([chemin-RelS, sha256-HS]), ( member(Rel-F, Codes), ksa_sha256_fichier(F, H), atom_string(Rel, RelS), atom_string(H, HS) ), CJ),
    ksa_format_export(Fmt), atom_string(Fmt, FmtS),
    current_prolog_flag(version, V), format(string(VS), "~w", [V]),
    ( git_head(Head) -> true ; Head = "indisponible" ),
    findall(FS, ( member(Fam, Fs), atom_string(Fam, FS) ), FamS),
    ksa_jeu_de_familles(Fs, Jeu), atom_string(Jeu, JeuS), jeu_anterieur_json(Jeu, Anterieur),
    findall(N, ( member(F2, Fs), n_de(Opts, F2, N) ), Ns),
    with_output_to(string(T),
        json_ecrire(current_output,
                    obj([jeu-JeuS, jeu_anterieur-Anterieur, format_export-FmtS, swi_prolog-VS, depot_head-Head, graines-Gs, familles-FamS, cas_par_famille_et_graine-Ns,
                         fichiers_exportes-FJ, empreintes_des_cas-EJ, fichiers_du_code-CJ]))),
    directory_file_path(D, 'manifeste.json', FM), ecrire_texte(FM, T),
    format(user_error, "manifeste -> ~w~n", [FM]).

% la chaîne des jeux antérieurs du manifeste : KSA-3 (inchangé) ; KSA-4 y ajoute KSA-3 en tête (les empreintes de KSA-3 sont celles de ses fichiers de cas, non changés)
jeu_anterieur_json('KSA-3', obj([jeu-"KSA-2", date-"2026-12-17", sha256_ksa_cas-"ec035818d097de8055a957a963c4e6df725f5066fbaccaae30dd197cd6a6084e",
                                 jeu_anterieur-obj([jeu-"KSA-1", date-"2026-12-17", sha256_ksa_cas-"654005bd12a51b2fc9e9549f44db41d14e7fee38d7cba66909eb14cfed8fdca9"])])).
jeu_anterieur_json('KSA-4', obj([jeu-"KSA-3", date-"2026-12-19", jeu_anterieur-Anterieur])) :- jeu_anterieur_json('KSA-3', Anterieur).

fichiers_du_code(Codes) :-
    ici(Ici), directory_files(Ici, Fs0), include([F]>>( file_name_extension(_, pl, F) ), Fs0, Fs1), msort(Fs1, Fs),
    ksa_instances:ksa_fichier_cas(Cas),
    findall(Rel-Abs, ( member(F, Fs), directory_file_path(Ici, F, Abs), atom_concat('tests/plunit/campagne_a/', F, Rel) ), Codes0),
    Codes = ['tests/plunit/donnees_campagne_a/ksa_cas.pl'-Cas|Codes0].

git_head(Head) :-
    ici(Ici),
    catch(( process_create(path(git), ['-C', Ici, 'rev-parse', 'HEAD'], [stdout(pipe(O)), stderr(null), process(P)]),
            read_line_to_string(O, Head), close(O), process_wait(P, exit(0)) ), _, fail), Head \== "".

ecrire_texte(F, T) :- setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ( write(S, T), nl(S) ), close(S)).
