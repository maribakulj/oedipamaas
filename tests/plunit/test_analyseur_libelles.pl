/*  La garde de l'analyseur des libellés (outils/definitions/analyseur_libelles.pl, lire_libelles.pl, outils/base/reconstruire_chaine.pl).
    Aucune donnée réelle : une base synthétique de deux notations, un faux python3 qui joue stanza_conllu.py (version et modèles
    choisis par le test), le faux UDPipe de faux_udpipe.pl.

    SPÉCIFICATION (le contrat de la base de référence lue par Stanza ; D18 bis) :
      (a) l'analyseur des libellés est inscrit dans le manifeste de la base et dans libelles_lus : « stanza » avec sa version et ses
          modèles, ou « udpipe1 » ; quand --analyses réemploie un fichier, l'analyseur inscrit est celui de ce fichier, vérifié ;
      (b) --analyses refuse un fichier dont l'analyseur diffère de celui qui lirait les textes nouveaux (erreur explicite) ; un fichier
          dont l'analyseur n'est pas établi n'est pas supposé ;
      (c) --udpipe exige un second drapeau explicite, --base-ci, et le message le dit ; aucun repli silencieux ;
      (d) une version de Stanza autre que celle de D18 bis (1.10.1) est refusée, le message cite D18 bis ; une expérience la lève par un
          accord nommé (--stanza-hors-d18bis, OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS), inscrit au manifeste ;
      (e) le refus de (b) et de (d) précède toute suppression, en mode par défaut, avec --tout et avec --depuis=libelles_lus.
    Les faux Stanza de version 9.9.x ne sont pas celui de D18 bis : leurs lectures sont des expériences et le déclarent.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(aggregate)).
:- use_module('../../outils/definitions/analyseur_libelles', []).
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
                                 'OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS'-'', 'OEDIPAMAAS_STANZA'-'', 'OEDIPAMAAS_ANALYSEUR'-'']),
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

experience('OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS'='1').
% les accords qu'il faut pour lire avec un faux Stanza de cette version
accords('1.10.1', []) :- !.
accords(_, [E]) :- experience(E).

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
    Faux = faux(_, Mods, _), accords(Version, Accords),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods|Accords], 0, _),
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
    Env = ['OEDIPAMAAS_STANZA'=Mods], accords(Version, Accords),
    append(Env, Accords, EnvLecture),
    lire(Base, Faux, EnvLecture, 0, _).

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
    experience(E), lire(B, Faux, [E|Env], 0, _),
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
    experience(E), lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods, 'OEDIPAMAAS_LIBELLES_ANALYSES'=F, E], Code, Err),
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
    (   memberchk('OEDIPAMAAS_LIBELLES_UDPIPE'='1', Env) -> Drapeaux = ['--udpipe', '--base-ci'], Accords = []
    ;   Drapeaux = ['--stanza-hors-d18bis'], experience(X), Accords = [X]
    ),
    subtract(Env, ['OEDIPAMAAS_LIBELLES_UDPIPE'='1', 'OEDIPAMAAS_LIBELLES_BASE_CI'='1'], Env1),
    chaine([B, '--depuis=libelles_lus', Opt, '--sans-registre'|Drapeaux], Faux, Env1, Code, Err),
    assertion(Code \== 0),
    forall(member(M, Morceaux), assertion(sub_string(Err, _, _, _, M))),
    etat(B, Apres), assertion(Avant == Apres),
    % de même pour l'outil appelé directement : rien n'est écrit
    deux_notations(Ns), base_synthetique(Ns, B2),
    append(Accords, Env, Env2),
    lire(B2, Faux, ['OEDIPAMAAS_LIBELLES_ANALYSES'=F|Env2], Code2, Err2),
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
    chaine([B, '--depuis=libelles_lus', O, '--stanza-hors-d18bis', '--sans-registre'], Faux, Env, _, Err),
    assertion(sub_string(Err, _, _, _, "libelles_lus : fait en")),
    inscrit(B, A), assertion(A == A0),
    textes_lus(Faux, N), assertion(N == N0),                      % aucun texte relu
    manifeste(B, D), assertion(D.comptes.en.reemployees == 2), assertion(D.comptes.fr.textes_analyses == 0).

:- end_tests(la_chaine_transmet_la_lecture).

% ------------------------------------------------------------------------------------------------------------------------
% les trois façons de lancer une reconstruction qui relit les libellés ; en mode par défaut, le maillon est rendu périmé
mode(defaut, []).
mode(tout, ['--tout']).
mode(depuis, ['--depuis=libelles_lus']).

perimer(B) :-
    dans(B, 'libelles_lus.pl', F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "% modifié~n", []), close(S)).

% une base de libelles_lus lue par le faux Stanza de la version donnée, avec tous les dérivés qu'une reconstruction supprimerait
base_a_relire(Version, Mode, B, Faux, Env) :-
    base_lue(Version, B, Faux, Env),
    forall(member(N, ['libelles_lus.qlf', 'libelles_lus.qlf.empreinte']), ( dans(B, N, F), ecrire(F, "dérivé") )),
    (   Mode == defaut -> perimer(B) ; true ).

% un fichier d'analyses que la lecture par Stanza 1.10.1 doit refuser, et ce que le refus dit
source_refusee(analyseur_udpipe, F, "mélange refusé") :- ancien(udpipe1, true, F).
source_refusee(autres_modeles, F, "mélange refusé") :- anterieur('1.10.1', poids_anciens, F, _).
source_refusee(sans_inscription_ni_empreinte, F, "n'est pas supposé") :- ancien(udpipe1, false, F).
source_refusee(stanza_sans_version, F, "ni la version ni les modèles") :- ancien(stanza, true, F).

cas_de_refus(Mode, Voie, Source) :-
    member(Mode, [defaut, tout, depuis]), member(Voie, [option, variable]),
    member(Source, [analyseur_udpipe, autres_modeles, sans_inscription_ni_empreinte, stanza_sans_version]).

% la voie par laquelle le fichier d'analyses est donné à la chaîne
donner(option, F, [O], []) :- format(atom(O), '--analyses=~w', [F]).
donner(variable, F, [], ['OEDIPAMAAS_LIBELLES_ANALYSES'=F]).

:- begin_tests(refus_avant_toute_suppression).

test(les_cas_sont_comptes) :-
    aggregate_all(count, cas_de_refus(_, _, _), N), assertion(N == 24).

test(analyses_refusees_et_base_intacte, [forall(cas_de_refus(Mode, Voie, Source)), nondet]) :-
    base_a_relire('1.10.1', Mode, B, Faux, Env), etat(B, Avant),
    once(source_refusee(Source, F, Message)),
    mode(Mode, Args), donner(Voie, F, Options, Variables), append(Env, Variables, Env1),
    append([B|Args], ['--sans-registre'|Options], Argv),
    chaine(Argv, Faux, Env1, Code, Err),
    assertion(Code \== 0),
    assertion(sub_string(Err, _, _, _, Message)),
    etat(B, Apres), assertion(Avant == Apres).

% témoin : sans fichier d'analyses, chacun de ces modes relit bien les libellés (les refus ci-dessus ne sont pas sans objet)
test(sans_analyses_chaque_mode_relit_les_libelles, [forall(member(Mode, [defaut, tout, depuis])), nondet]) :-
    base_a_relire('1.10.1', Mode, B, Faux, Env), textes_lus(Faux, N0),
    mode(Mode, Args), append([B|Args], ['--sans-registre'], Argv),
    chaine(Argv, Faux, Env, _, Err),
    assertion(sub_string(Err, _, _, _, "libelles_lus : fait en")),
    textes_lus(Faux, N), assertion(N =:= N0 + 4),
    manifeste(B, D), assertion(\+ get_dict(stanza_hors_d18bis, D, _)).

:- end_tests(refus_avant_toute_suppression).

message_d18bis(Err, Version) :-
    forall(member(M, ["D18 bis", "1.10.1", Version, "--stanza-hors-d18bis"]), assertion(sub_string(Err, _, _, _, M))).

:- begin_tests(version_de_stanza_d18bis).

test(la_version_exigee_est_celle_qu_epingle_pyproject) :-
    du_depot('pyproject.toml', F), read_file_to_string(F, S, [encoding(utf8)]),
    split_string(S, "\n", "", Ls),
    findall(L, ( member(L, Ls), sub_string(L, 0, _, _, "lecture = ") ), [Ligne]),
    analyseur_libelles:version_de_stanza_d18bis(V), assertion(V == '1.10.1'),
    format(string(E), "lecture = [\"stanza==~w\"]", [V]), assertion(Ligne == E).

test(la_version_de_d18bis_ne_demande_aucun_accord_et_le_manifeste_ne_dit_pas_d_experience, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), faux_stanza('1.10.1', poids, Faux), Faux = faux(_, Mods, _),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods], Code, Err),
    assertion(Code == 0), assertion(\+ sub_string(Err, _, _, _, "EXPÉRIENCE")),
    manifeste(B, D), assertion(D.analyseur.version == "1.10.1"), assertion(\+ get_dict(stanza_hors_d18bis, D, _)).

test(une_autre_version_est_refusee_et_rien_n_est_ecrit,
     [forall(member(Version-Texte, ['1.10.0'-"1.10.0", '1.11.0'-"1.11.0", '9.9.1'-"9.9.1"])), nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), faux_stanza(Version, poids, Faux), Faux = faux(_, Mods, _),
    etat(B, Avant),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods], Code, Err),
    assertion(Code \== 0), message_d18bis(Err, Texte),
    etat(B, Apres), assertion(Avant == Apres),
    textes_lus(Faux, N), assertion(N == 0).

test(la_chaine_refuse_une_autre_version_avant_toute_suppression, [forall(member(Mode, [defaut, tout, depuis])), nondet]) :-
    base_a_relire('9.9.1', Mode, B, Faux, Env), etat(B, Avant), textes_lus(Faux, N0),
    mode(Mode, Args), append([B|Args], ['--sans-registre'], Argv),
    chaine(Argv, Faux, Env, Code, Err),
    assertion(Code \== 0), message_d18bis(Err, "9.9.1"),
    etat(B, Apres), assertion(Avant == Apres),
    textes_lus(Faux, N), assertion(N == N0).

test(l_accord_d_experience_est_inscrit_au_manifeste_et_dit, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), faux_stanza('9.9.1', poids, Faux), Faux = faux(_, Mods, _),
    experience(E), lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods, E], Code, Err),
    assertion(Code == 0), assertion(sub_string(Err, _, _, _, "EXPÉRIENCE (stanza_hors_d18bis)")),
    manifeste(B, D), assertion(D.stanza_hors_d18bis == true), assertion(D.analyseur.version == "9.9.1").

test(la_chaine_transmet_le_drapeau_qui_est_inscrit_au_manifeste, [forall(member(Mode, [defaut, tout, depuis])), nondet]) :-
    base_a_relire('9.9.1', Mode, B, Faux, Env), dans(B, 'manifeste-libelles.json', M), delete_file(M),
    mode(Mode, Args), append([B|Args], ['--stanza-hors-d18bis', '--sans-registre'], Argv),
    chaine(Argv, Faux, Env, _, Err),
    assertion(sub_string(Err, _, _, _, "libelles_lus : fait en")),
    manifeste(B, D), assertion(D.stanza_hors_d18bis == true).

test(la_variable_heritee_sans_le_drapeau_est_refusee, [nondet]) :-
    base_a_relire('9.9.1', depuis, B, Faux, Env), etat(B, Avant), experience(E),
    chaine([B, '--tout', '--sans-registre'], Faux, [E|Env], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "retirer")),
    assertion(sub_string(Err, _, _, _, "--stanza-hors-d18bis")),
    etat(B, Apres), assertion(Avant == Apres).

test(le_drapeau_avec_udpipe_est_refuse, [nondet]) :-
    base_lue('9.9.1', B, Faux, Env), etat(B, Avant),
    chaine([B, '--tout', '--udpipe', '--base-ci', '--stanza-hors-d18bis', '--sans-registre'], Faux, Env, Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "pas de sens avec --udpipe")),
    etat(B, Apres), assertion(Avant == Apres).

test(la_variable_avec_udpipe_est_refusee_par_l_outil, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), sans_stanza(Faux), udpipe_ci(U), experience(E),
    lire(B, Faux, [E|U], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "pas de sens avec UDPipe 1")),
    dans(B, 'libelles_lus.pl', L), assertion(\+ exists_file(L)).

test(une_valeur_inconnue_de_la_variable_est_une_erreur, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), faux_stanza('1.10.1', poids, Faux), Faux = faux(_, Mods, _),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods, 'OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS'=oui], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "oedipamaas_libelles_stanza_hors_d18bis")),
    dans(B, 'libelles_lus.pl', L), assertion(\+ exists_file(L)).

:- end_tests(version_de_stanza_d18bis).

% un Stanza qui écrit toute sa sortie puis sort en échec
en_panne(faux(Bin, _, _)) :-
    dans(Bin, python3, Py),
    setup_call_cleanup(open(Py, append, S, [encoding(utf8)]), format(S, "exit 3~n", []), close(S)).

:- begin_tests(panne_et_controle).

test(un_code_de_sortie_non_nul_de_stanza_est_une_erreur, [nondet]) :-
    deux_notations(Ns), base_synthetique(Ns, B), faux_stanza('1.10.1', poids, Faux), Faux = faux(_, Mods, _),
    en_panne(Faux),
    lire(B, Faux, ['OEDIPAMAAS_STANZA'=Mods], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "exit(3)")),
    dans(B, 'libelles_lus.pl', L), assertion(\+ exists_file(L)).

test(une_reconstruction_en_echec_ne_laisse_ni_manifeste_ni_empreinte_de_l_ancienne, [nondet]) :-
    base_lue('1.10.1', B, Faux, Env), en_panne(Faux),
    dans(B, 'manifeste-libelles.json', M), assertion(exists_file(M)),
    chaine([B, '--depuis=libelles_lus', '--sans-registre'], Faux, Env, Code, _),
    assertion(Code \== 0),
    assertion(\+ exists_file(M)),
    dans(B, 'libelles_lus.code.empreinte', E), assertion(\+ exists_file(E)).

test(controle_ne_lit_pas_la_variable_d_analyses, [nondet]) :-
    base_lue('1.10.1', B, Faux, Env), etat(B, Avant),
    chaine([B, '--controle'], Faux, ['OEDIPAMAAS_LIBELLES_ANALYSES'='/inexistant/libelles_lus.pl'|Env], Code, Err),
    assertion(Code == 1), assertion(sub_string(Err, _, _, _, "chaîne à refaire à partir de definitions_index")),
    assertion(\+ sub_string(Err, _, _, _, "/inexistant")),
    etat(B, Apres), assertion(Avant == Apres).

test(un_fichier_d_analyses_absent_reste_une_erreur_quand_il_est_demande_ou_servirait,
     [forall(member(Args-Vars, [ ['--controle', '--analyses=/inexistant/libelles_lus.pl']-[],
                                 ['--tout', '--sans-registre']-['OEDIPAMAAS_LIBELLES_ANALYSES'='/inexistant/libelles_lus.pl'] ])),
      nondet]) :-
    base_lue('1.10.1', B, Faux, Env), etat(B, Avant), append(Env, Vars, Env1),
    chaine([B|Args], Faux, Env1, Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "/inexistant/libelles_lus.pl")),
    etat(B, Apres), assertion(Avant == Apres).

:- end_tests(panne_et_controle).

% decrire() de stanza_conllu.py, avec un paquet stanza minimal (les faux python3 des tests ci-dessus remplacent tout le script)
faux_paquet_stanza(Dossier) :-
    tmp_file(faux_paquet, Dossier), make_directory(Dossier), dans(Dossier, 'stanza.py', F),
    ecrire(F, "import os\n__version__ = '0.0.essai'\n\nclass _P:\n    def __init__(self, config):\n        self.config = config\n\nclass Pipeline:\n    def __init__(self, langue, dir, processors, **autres):\n        self.processors = {p: _P({'model_path': os.path.join(dir, langue, p + '.pt'), 'pretrain_path': os.path.join(dir, 'commun.pt'), 'autre': 1}) for p in processors.split(',')}\n").

decrire(Modeles, Code, Sortie, Err) :-
    faux_paquet_stanza(P), du_depot('outils/definitions/stanza_conllu.py', Script),
    process_create(path(python3), [Script, '--description', Modeles],
                   [environment(['PYTHONPATH'=P, 'PYTHONDONTWRITEBYTECODE'='1']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Sortie), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).

:- begin_tests(description_de_stanza).

test(la_version_et_les_fichiers_charges_tries_et_sans_doublon, [nondet]) :-
    tmp_file(modeles, M), make_directory(M), dans(M, en, En), make_directory(En), dans(M, fr, Fr), make_directory(Fr),
    forall(member(N, ['commun.pt', 'inutile.pt', 'en/tokenize.pt', 'en/pos.pt', 'en/lemma.pt', 'en/depparse.pt',
                      'fr/tokenize.pt', 'fr/mwt.pt', 'fr/pos.pt', 'fr/lemma.pt', 'fr/depparse.pt']),
           ( dans(M, N, F), ecrire(F, N) )),
    decrire(M, Code, Sortie, Err),
    assertion(Code-Err = 0-_),
    atom_json_dict(Sortie, D, []),
    assertion(D.version == "0.0.essai"),
    assertion(D.fichiers == ["commun.pt", "en/depparse.pt", "en/lemma.pt", "en/pos.pt", "en/tokenize.pt",
                             "fr/depparse.pt", "fr/lemma.pt", "fr/mwt.pt", "fr/pos.pt", "fr/tokenize.pt"]).

test(aucun_fichier_de_modele_est_une_erreur, [nondet]) :-
    tmp_file(modeles, M), make_directory(M),
    decrire(M, Code, Sortie, Err),
    assertion(Code \== 0), assertion(Sortie == ""), assertion(sub_string(Err, _, _, _, "aucun fichier de modèle")).

:- end_tests(description_de_stanza).
