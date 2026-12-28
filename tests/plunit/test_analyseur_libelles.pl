/*  La garde de l'analyseur des libellés (outils/definitions/analyseur_libelles.pl, lire_libelles.pl, outils/base/reconstruire_chaine.pl).
    Aucune donnée réelle : une base synthétique de deux notations, un faux python3 qui joue stanza_conllu.py (version et modèles
    choisis par le test), le faux UDPipe de faux_udpipe.pl.

    SPÉCIFICATION (le contrat de la base de référence lue par Stanza ; D18 bis) :
      (a) l'analyseur des libellés est inscrit dans le manifeste de la base et dans libelles_lus : « stanza » avec sa version et ses
          modèles, ou « udpipe1 » ; quand --analyses réemploie un fichier, l'analyseur inscrit est celui de ce fichier, vérifié ;
      (b) --analyses refuse un fichier dont l'analyseur diffère de celui qui lirait les textes nouveaux (erreur explicite) ; un fichier
          dont l'analyseur n'est pas établi n'est pas supposé ;
      (c) --udpipe exige un second drapeau explicite, --base-ci, et le message le dit ; aucun repli silencieux.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module('../../oedipamaas/socle/empreinte_code', [sha256_fichier/2]).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
du_depot(Rel, F) :- racine(R), directory_file_path(R, Rel, F).

ecrire(F, Texte) :- setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)).
dans(Dossier, Nom, F) :- directory_file_path(Dossier, Nom, F).
lire_octets(F, C) :- setup_call_cleanup(open(F, read, S, [type(binary)]), read_string(S, _, C), close(S)).

% la base synthétique : Iconclass (les notations données, libellé en et fr) et WordNet, compilés ; un ressources.qlf vide
base_synthetique(Notations, Base) :-
    tmp_file(base_analyseur, Base), make_directory(Base),
    findall(L, ( member(N-En-Fr, Notations),
                 format(string(L), "n('~w').~nlibelle('~w', en, '~w').~nlibelle('~w', fr, '~w').~n", [N, N, En, N, Fr]) ), Ls),
    atomics_to_string(Ls, Faits),
    format(string(I), ":- module(iconclass, []).~n:- dynamic n/1, libelle/3, mot_cle/3, enfant/3, famille_cle/2, suffixe_cle/3.~n:- discontiguous n/1, libelle/3.~n~s", [Faits]),
    dans(Base, 'iconclass.pl', FI), ecrire(FI, I),
    dans(Base, 'wordnet.pl', FW),
    ecrire(FW, ":- module(wordnet, []).\n:- dynamic s/6, exc/3, lexfile/2, hyp/2, ins/2, der/4, per/4, mm/2, ms/2, mp/2, sim/2.\n"),
    dans(Base, 'ressources.pl', FR), ecrire(FR, ":- module(ressources, []).\n"),
    process_create(path(swipl), ['-g', "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')", '-t', halt],
                   [cwd(Base), process(P)]),
    process_wait(P, exit(0)).

deux_notations(['11H'-'saints'-'saints', '25F'-'animals'-'animaux']).
trois_notations(['11H'-'saints'-'saints', '25F'-'animals'-'animaux', '41A'-'house'-'maison']).

% un faux Stanza : dossier D avec bin/python3 (joue stanza_conllu.py), modeles/m.pt et journal des textes lus
faux_stanza(Version, Modele, F) :-
    tmp_file(faux_stanza, D), make_directory(D),
    dans(D, bin, Bin), make_directory(Bin), dans(D, modeles, Mods), make_directory(Mods),
    dans(Mods, 'm.pt', M), ecrire(M, Modele),
    dans(D, journal, J), ecrire(J, ""),
    dans(Bin, python3, Py),
    format(string(S),
           "#!/usr/bin/env bash~nshift~nif [ \"$1\" = \"--description\" ]; then~n  echo '{\"version\": \"~w\", \"dossier\": \"~w\", \"fichiers\": [\"m.pt\"]}'~n  exit 0~nfi~nwhile IFS= read -r ligne; do~n  echo \"$ligne\" >> '~w'~n  printf '%s\\n' '{\"k\": 1, \"conllu\": \"1\\tx\\tx\\tNOUN\\t_\\t_\\t0\\troot\\t_\\tTokenRange=0:1\\n\\n\"}'~ndone < \"$2\" > \"$3\"~n",
           [Version, Mods, J]),
    ecrire(Py, S), chmod(Py, +x),
    F = faux(Bin, Mods, J).

% un python3 sans Stanza : il échoue
sans_stanza(faux(Bin, aucun, J)) :-
    tmp_file(sans_stanza, D), make_directory(D), dans(D, bin, Bin), make_directory(Bin),
    dans(D, journal, J), ecrire(J, ""),
    dans(Bin, python3, Py), ecrire(Py, "#!/usr/bin/env bash\necho \"ModuleNotFoundError: No module named 'stanza'\" >&2\nexit 1\n"),
    chmod(Py, +x).

% l'environnement d'un programme : le faux python3 en tête du PATH, le faux UDPipe, aucune variable héritée de la lecture
environnement(faux(Bin, _, _), En_plus, Env) :-
    getenv('PATH', P0), atomic_list_concat([Bin, P0], ':', Path),
    tmp_file(faux_udpipe, U), make_directory(U),
    dans(U, udpipe, Exe), du_depot('tests/plunit/faux_udpipe.pl', Faux),
    format(string(S), "#!/usr/bin/env bash~nexec swipl ~w -- \"$@\"~n", [Faux]), ecrire(Exe, S), chmod(Exe, +x),
    forall(member(M, ['french-gsd-ud-2.5-191206.udpipe', 'english-ewt-ud-2.5-191206.udpipe']),
           ( dans(U, M, FM), ecrire(FM, "") )),
    findall(K=V, ( member(K=V, En_plus) ), Plus),
    findall(K=V, ( member(K-V, ['PATH'-Path, 'LANG'-'C.UTF-8', 'LC_ALL'-'C.UTF-8', 'OEDIPAMAAS_UDPIPE'-Exe, 'OEDIPAMAAS_MODELES'-U,
                                 'OEDIPAMAAS_LIBELLES_UDPIPE'-'', 'OEDIPAMAAS_LIBELLES_BASE_CI'-'', 'OEDIPAMAAS_LIBELLES_ANALYSES'-'',
                                 'OEDIPAMAAS_STANZA'-'', 'OEDIPAMAAS_ANALYSEUR'-'']),
                     \+ memberchk(K=_, Plus) ),
            Base),
    append(Base, Plus, Env).

lancer(Rel, Args, Faux, En_plus, Code, Err) :-
    du_depot(Rel, Prog), racine(R),
    environnement(Faux, En_plus, Env),
    process_create(path(swipl), [Prog|Args], [cwd(R), environment(Env), stdout(null), stderr(pipe(E)), process(P)]),
    set_stream(E, encoding(utf8)), read_string(E, _, Err), close(E),
    process_wait(P, exit(Code)).

lire(Base, Faux, En_plus, Code, Err) :- lancer('outils/definitions/lire_libelles.pl', [Base], Faux, En_plus, Code, Err).
chaine(Args, Faux, En_plus, Code, Err) :- lancer('outils/base/reconstruire_chaine.pl', Args, Faux, En_plus, Code, Err).

udpipe_ci(['OEDIPAMAAS_LIBELLES_UDPIPE'='1', 'OEDIPAMAAS_LIBELLES_BASE_CI'='1']).

% l'analyseur inscrit dans libelles_lus.pl (exactement un)
inscrit(Base, A) :-
    dans(Base, 'libelles_lus.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), termes(S, Ts), close(S)),
    findall(X, member(analyseur_des_libelles(X), Ts), [A]).
termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], termes(S, R) ).

manifeste(Base, D) :-
    dans(Base, 'manifeste-libelles.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, D), close(S)).

params(Base, Ps) :-
    dans(Base, 'libelles_lus.code.empreinte', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, code_produit(_, _, _, _, _, _, Ps), []), close(S)).

textes_lus(faux(_, _, J), N) :- read_file_to_string(J, S, []), split_string(S, "\n", "", Ls), exclude(==(""), Ls, L), length(L, N).

% un libelles_lus.pl lu par le faux Stanza de version donnée, copié hors de la base (avec son empreinte)
anterieur(Version, Modele, Fichier, Faux) :-
    deux_notations(Ns), base_synthetique(Ns, B), faux_stanza(Version, Modele, Faux),
    Faux = faux(_, Mods, _),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods], 0, _),
    dans(B, 'libelles_lus.pl', Fichier).

% un fichier antérieur à la garde : sans analyseur_des_libelles/1, avec (ou sans) une empreinte qui dit Nom
ancien(Nom, AvecEmpreinte, F) :-
    tmp_file(ancien, D), make_directory(D),
    dans(D, 'libelles_lus.pl', F),
    ecrire(F, ":- module(libelles_lus, [partie/7, type/2, aspect/3]).\n:- encoding(utf8).\npartie('11H', en, 1, propre, saints, [], [phrase([mot(1, saints, saint, 'NOUN', [], 0, root, 0, 6)])]).\n"),
    (   AvecEmpreinte == true
    ->  sha256_fichier(F, H), dans(D, 'libelles_lus.code.empreinte', E),
        format(string(T), "code_produit(2, libelles_lus, '~w', g, [], [], [analyseur(~w)]).~n", [H, Nom]), ecrire(E, T)
    ;   true
    ).

% l'état des fichiers d'une base (nom et contenu) : un refus ne doit rien avoir touché
etat(Base, Etat) :-
    directory_files(Base, Fs0), exclude([F]>>memberchk(F, ['.', '..']), Fs0, Fs1), msort(Fs1, Fs),
    findall(F-H, ( member(F, Fs), dans(Base, F, P), sha256_fichier(P, H) ), Etat).

% une base dont le maillon libelles_lus existe déjà, lue par le faux Stanza
base_lue(Version, Base, Faux, Env) :-
    deux_notations(Ns), base_synthetique(Ns, Base), faux_stanza(Version, poids, Faux), Faux = faux(_, Mods, _),
    Env = ['OEDIPAMAAS_STANZA'=Mods],
    lire(Base, Faux, Env, 0, _).

:- begin_tests(analyseur_inscrit).

test(stanza_version_et_modeles_dans_libelles_lus_le_manifeste_et_l_empreinte, [nondet]) :-
    base_lue('9.9.1', B, faux(_, Mods, J), _),
    dans(Mods, 'm.pt', M), sha256_fichier(M, Sha),
    inscrit(B, A), assertion(A == stanza('9.9.1', [modele('m.pt', Sha)])),
    manifeste(B, D),
    atom_string(Sha, ShaS),
    assertion(D.analyseur.nom == "stanza"), assertion(D.analyseur.version == "9.9.1"),
    assertion(D.analyseur.modeles = [_{fichier: "m.pt", sha256: ShaS}]),
    assertion(D.analyses_reemployees_de == null),
    assertion(D.comptes.en.parties == 2), assertion(D.comptes.en.textes_analyses == 2), assertion(D.comptes.en.reemployees == 0),
    assertion(D.comptes.fr.parties == 2),
    dans(B, 'libelles_lus.pl', L), sha256_fichier(L, ShaL), atom_string(ShaL, ShaLS), assertion(D.produit_sha256 == ShaLS),
    params(B, Ps), assertion(Ps == [analyseur(stanza)]),
    textes_lus(faux(_, _, J), N), assertion(N == 4).

test(deux_lectures_donnent_les_memes_octets, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env),
    dans(B, 'libelles_lus.pl', L), lire_octets(L, C1), dans(B, 'manifeste-libelles.json', M), lire_octets(M, M1),
    lire(B, Faux, Env, 0, _),
    lire_octets(L, C2), lire_octets(M, M2), assertion(C1 == C2), assertion(M1 == M2).

test(udpipe_avec_les_deux_accords_est_inscrit_udpipe1, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), sans_stanza(Faux), udpipe_ci(Env),
    lire(B, Faux, Env, Code, Err),
    assertion(Code-Err = 0-_),
    inscrit(B, A), assertion(A == udpipe1),
    manifeste(B, D), assertion(D.analyseur = _{nom: "udpipe1"}),
    params(B, Ps), assertion(Ps == [analyseur(udpipe1)]).

test(le_reemploi_inscrit_l_analyseur_du_fichier_et_ne_lit_que_les_textes_nouveaux, [nondet]) :-
    anterieur('9.9.1', poids, F, _),
    trois_notations(Ns), base_synthetique(Ns, B), faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods, 'OEDIPAMAAS_LIBELLES_ANALYSES'=F], Code, Err),
    assertion(Code-Err = 0-_),
    textes_lus(Faux, N), assertion(N == 2),                       % « house » et « maison »
    dans(Mods, 'm.pt', M), sha256_fichier(M, Sha),
    inscrit(B, A), assertion(A == stanza('9.9.1', [modele('m.pt', Sha)])),
    manifeste(B, D), sha256_fichier(F, HF), atom_string(HF, HFS),
    assertion(D.analyses_reemployees_de == HFS),
    assertion(D.comptes.en.reemployees == 2), assertion(D.comptes.en.textes_analyses == 1),
    assertion(D.comptes.fr.reemployees == 2), assertion(D.comptes.fr.textes_analyses == 1),
    params(B, Ps), assertion(Ps == [analyseur(stanza), analyses_reemployees(HF)]).

test(un_fichier_udpipe_anterieur_dont_l_empreinte_porte_sur_lui_est_reemployable_par_udpipe, [nondet]) :-
    ancien(udpipe1, true, F), deux_notations(Ns), base_synthetique(Ns, B), sans_stanza(Faux), udpipe_ci(Env0),
    lire(B, Faux, ['OEDIPAMAAS_LIBELLES_ANALYSES'=F|Env0], Code, Err),
    assertion(Code-Err = 0-_),
    inscrit(B, A), assertion(A == udpipe1).

:- end_tests(analyseur_inscrit).

:- begin_tests(analyses_d_un_autre_analyseur).

% refus(+Fichier, +Faux, +Env, +Morceaux) : la chaîne refuse de réemployer Fichier, le dit, et ne touche à rien
refus(F, Faux, Env, Morceaux) :-
    base_lue('9.9.1', B, _, _), etat(B, Avant),
    format(atom(Opt), '--analyses=~w', [F]),
    findall(A, ( memberchk('OEDIPAMAAS_LIBELLES_UDPIPE'='1', Env), member(A, ['--udpipe', '--base-ci']) ), Drapeaux),
    subtract(Env, ['OEDIPAMAAS_LIBELLES_UDPIPE'='1', 'OEDIPAMAAS_LIBELLES_BASE_CI'='1'], Env1),
    chaine([B, '--depuis=libelles_lus', Opt, '--sans-registre'|Drapeaux], Faux, Env1, Code, Err),
    assertion(Code \== 0),
    forall(member(M, Morceaux), assertion(sub_string(Err, _, _, _, M))),
    etat(B, Apres), assertion(Avant == Apres),
    % de même pour l'outil appelé directement : rien n'est écrit
    deux_notations(Ns), base_synthetique(Ns, B2),
    lire(B2, Faux, ['OEDIPAMAAS_LIBELLES_ANALYSES'=F|Env], Code2, Err2),
    assertion(Code2 \== 0),
    forall(member(M, Morceaux), assertion(sub_string(Err2, _, _, _, M))),
    dans(B2, 'libelles_lus.pl', L2), assertion(\+ exists_file(L2)).

test(une_autre_version_de_stanza, [nondet]) :-
    anterieur('9.9.0', poids, F, _), faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    refus(F, Faux, ['OEDIPAMAAS_STANZA'=Mods], ["9.9.0", "9.9.1", "mélange refusé"]),
    textes_lus(Faux, N), assertion(N == 0).

test(d_autres_modeles_de_stanza, [nondet]) :-
    anterieur('9.9.1', poids_anciens, F, _), faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    refus(F, Faux, ['OEDIPAMAAS_STANZA'=Mods], ["mélange refusé"]).

test(des_analyses_udpipe_pour_une_lecture_stanza, [nondet]) :-
    ancien(udpipe1, true, F), faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    refus(F, Faux, ['OEDIPAMAAS_STANZA'=Mods], ["udpipe1", "stanza 9.9.1", "mélange refusé"]).

test(des_analyses_stanza_pour_une_lecture_udpipe, [nondet]) :-
    anterieur('9.9.1', poids, F, _), sans_stanza(Faux), udpipe_ci(Env),
    refus(F, Faux, Env, ["udpipe1", "stanza 9.9.1", "mélange refusé"]).

test(un_fichier_stanza_sans_version_ni_modeles, [nondet]) :-
    ancien(stanza, true, F), faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    refus(F, Faux, ['OEDIPAMAAS_STANZA'=Mods], ["ni la version ni les modèles"]).

test(un_fichier_sans_inscription_ni_empreinte, [nondet]) :-
    ancien(udpipe1, false, F), sans_stanza(Faux), udpipe_ci(Env),
    refus(F, Faux, Env, ["n'est pas supposé"]).

test(un_fichier_dont_l_empreinte_ne_porte_plus_sur_lui, [nondet]) :-
    ancien(udpipe1, true, F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "% modifié~n", []), close(S)),
    sans_stanza(Faux), udpipe_ci(Env),
    refus(F, Faux, Env, ["n'est pas supposé"]).

test(un_fichier_dont_l_inscription_contredit_l_empreinte, [nondet]) :-
    anterieur('9.9.1', poids, F, _), file_directory_name(F, D), dans(D, 'libelles_lus.code.empreinte', E),
    sha256_fichier(F, H),
    format(string(T), "code_produit(2, libelles_lus, '~w', g, [], [], [analyseur(udpipe1)]).~n", [H]), ecrire(E, T),
    faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    refus(F, Faux, ['OEDIPAMAAS_STANZA'=Mods], ["son empreinte"]).

test(sans_stanza_aucun_repli_et_rien_de_supprime, [nondet]) :-
    base_lue('9.9.1', B, _, _), etat(B, Avant), sans_stanza(Faux),
    chaine([B, '--depuis=libelles_lus', '--sans-registre'], Faux, [], Code, Err),
    assertion(Code \== 0),
    assertion(sub_string(Err, _, _, _, "Aucun repli vers UDPipe")),
    etat(B, Apres), assertion(Avant == Apres),
    deux_notations(Ns), base_synthetique(Ns, B2), lire(B2, Faux, [], Code2, _),
    assertion(Code2 \== 0), dans(B2, 'libelles_lus.pl', L2), assertion(\+ exists_file(L2)).

:- end_tests(analyses_d_un_autre_analyseur).

:- begin_tests(udpipe_demande_un_second_accord).

test(udpipe_sans_base_ci_est_refuse_le_message_le_dit_et_rien_n_est_touche, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env), etat(B, Avant),
    chaine([B, '--tout', '--udpipe', '--sans-registre'], Faux, Env, Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "--base-ci")),
    etat(B, Apres), assertion(Avant == Apres).

test(base_ci_sans_udpipe_est_refuse, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env),
    chaine([B, '--base-ci', '--controle'], Faux, Env, Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "--udpipe")).

test(la_variable_udpipe_heritee_sans_le_drapeau_est_refusee, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env), etat(B, Avant),
    udpipe_ci(U), append(Env, U, Env1),
    chaine([B, '--tout', '--sans-registre'], Faux, Env1, Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "--udpipe --base-ci")),
    etat(B, Apres), assertion(Avant == Apres).

test(l_outil_appele_directement_exige_aussi_le_second_accord, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), sans_stanza(Faux),
    lire(B, Faux, ['OEDIPAMAAS_LIBELLES_UDPIPE'='1'], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "OEDIPAMAAS_LIBELLES_BASE_CI=1")),
    dans(B, 'libelles_lus.pl', L), assertion(\+ exists_file(L)).

test(une_valeur_inconnue_de_la_variable_est_une_erreur, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), sans_stanza(Faux),
    lire(B, Faux, ['OEDIPAMAAS_LIBELLES_UDPIPE'=oui], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "oedipamaas_libelles_udpipe")).

test(la_base_de_la_ci_donne_les_deux_drapeaux) :-
    du_depot('outils/ci/construire_base_ci.sh', F), read_file_to_string(F, S, [encoding(utf8)]),
    split_string(S, "\n", "", Ls),
    findall(L, ( member(L, Ls), sub_string(L, 0, _, _, "swipl outils/base/reconstruire_chaine.pl"), sub_string(L, _, _, _, "--tout") ),
            [Commande]),
    assertion(sub_string(Commande, _, _, _, "--udpipe --base-ci")).

:- end_tests(udpipe_demande_un_second_accord).

% le chemin accepté, par la chaîne : la base synthétique ne porte pas les ressources des définitions, la chaîne s'arrête donc au
% maillon suivant ; le maillon libelles_lus, lui, est écrit avec ce que la chaîne lui a transmis
:- begin_tests(la_chaine_transmet_la_lecture).

test(les_deux_accords_et_l_empreinte_du_fichier_anterieur, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env), ancien(udpipe1, true, F), format(atom(O), '--analyses=~w', [F]),
    chaine([B, '--depuis=libelles_lus', '--udpipe', '--base-ci', O, '--sans-registre'], Faux, Env, _, Err),
    assertion(sub_string(Err, _, _, _, "libelles_lus : fait en")),
    inscrit(B, A), assertion(A == udpipe1),
    manifeste(B, D), assertion(D.analyseur = _{nom: "udpipe1"}), assertion(D.comptes.en.reemployees == 1).

test(le_reemploi_stanza_depuis_la_base_elle_meme, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env), dans(B, 'libelles_lus.pl', F), inscrit(B, A0), textes_lus(Faux, N0),
    format(atom(O), '--analyses=~w', [F]),
    chaine([B, '--depuis=libelles_lus', O, '--sans-registre'], Faux, Env, _, Err),
    assertion(sub_string(Err, _, _, _, "libelles_lus : fait en")),
    inscrit(B, A), assertion(A == A0),
    textes_lus(Faux, N), assertion(N == N0),                      % aucun texte relu
    manifeste(B, D), assertion(D.comptes.en.reemployees == 2), assertion(D.comptes.fr.textes_analyses == 0).

:- end_tests(la_chaine_transmet_la_lecture).
