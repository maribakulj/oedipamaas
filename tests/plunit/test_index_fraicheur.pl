/*  La fraîcheur de l'index des requêtes compilées : l'index porte l'empreinte du code qui l'a compilé, la commande la compare au
    code chargé (oedipamaas/socle/empreinte_code.pl ; oedipamaas.pl, controler_index_requetes/1 ; docs/INSTALLATION.md).

    SPÉCIFICATION (la tâche « fraîcheur de l'index » du noyau 0.4) :
      1. à la production, l'empreinte enregistre le sha256 de chaque fichier source du dépôt que le programme de compilation a
         chargé (source_file/1, sans liste écrite à la main), triés par chemin relatif au dépôt, et une empreinte globale ;
      2. au chargement, l'empreinte du code compilateur de l'index est comparée à celle du code chargé ; si elle diffère, ou si l'index
         n'en porte pas, refus, avec une erreur explicite qui nomme les fichiers différents et la commande de reconstruction ;
         OEDIPAMAAS_INDEX_PERIME=accepter permet de passer outre pour une expérience, et marque alors chaque résultat
         (versions.reglages.index_perime, protocole 1.1, champ facultatif) ;
      5. un index produit par le code courant est accepté ; un index dont un fichier du compilateur a changé est refusé, les
         fichiers nommés ; un index sans empreinte de code est refusé ; la dérogation accepte et marque la sortie.
    Le déterminisme (deux calculs, la même liste, le même ordre) et les comptes (les fichiers nommés sont exactement ceux qui
    diffèrent) sont vérifiés. Les tests de la commande de bout en bout sur une base réelle demandent OEDIPAMAAS_BASE (et
    OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES pour la dérogation) ; sans eux, ils sont sautés. Les autres tournent sur une base synthétique.  */
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/empreinte_code').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(error)).
:- use_module(library(json)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

% trois fichiers du programme de compilation : leur sha256 vient du disque
fichiers_du_compilateur(Racine, Fs) :-
    findall(R-H, ( member(R, ['oedipamaas/socle/definitions.pl', 'oedipamaas/socle/requetes_iconclass.pl', 'outils/requetes/compiler_tout.pl']),
                   directory_file_path(Racine, R, F), sha256_fichier(F, H) ), Fs0),
    msort(Fs0, Fs).

% une base synthétique : un index de 3 faits, sans aucune empreinte
base_synthetique(Base) :-
    tmp_file(base_fraicheur, Base), make_directory(Base), ecrire_index(Base, a).

ecrire_index(Base, Marque) :-
    directory_file_path(Base, 'requetes_index.pl', Src),
    setup_call_cleanup(open(Src, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n:- dynamic requete_compilee/8.~n", []),
          forall(between(1, 3, I), format(S, "requete_compilee('n~w', fr, ~w, 'é', c, compilee, [], f).~n", [I, Marque])) ),
        close(S)).

sha_index(Base, Sha) :- directory_file_path(Base, 'requetes_index.pl', Src), sha256_fichier(Src, Sha).

% un index « produit par le code courant » : l'empreinte des fichiers du compilateur, tels que le disque les a
index_du_code_courant(Base) :-
    base_synthetique(Base), racine(R), fichiers_du_compilateur(R, Fs), ecrire_empreinte_code(Base, R, Fs).

% une copie des fichiers du compilateur dans une racine à part (le brouillon du test), pour en changer un
copie_du_code(RacineCopie) :-
    racine(R), fichiers_du_compilateur(R, Fs), copie_des_fichiers(R, Fs, RacineCopie).

copie_des_fichiers(R, Fs, RacineCopie) :-
    tmp_file(code_copie, RacineCopie), make_directory(RacineCopie),
    forall(member(Rel-_, Fs),
           ( directory_file_path(R, Rel, Src), directory_file_path(RacineCopie, Rel, Dst),
             file_directory_name(Dst, Dir), make_directory_path(Dir), copy_file(Src, Dst) )).

ajouter_un_commentaire(Racine, Rel) :-
    directory_file_path(Racine, Rel, F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~n% un commentaire~n", []), close(S)).

:- begin_tests(empreinte_du_code).

test(les_fichiers_sont_ceux_que_le_processus_a_charges_tries_relatifs_et_avec_sha256) :-
    racine(R), fichiers_du_code(R, Fs),
    assertion(Fs \== []),
    pairs_keys_values(Fs, Rels, Shas),
    assertion(sort(Rels, Rels)),                                                  % triés, sans doublon
    assertion(forall(member(Rel, Rels), ( \+ sub_atom(Rel, 0, _, _, '/'), sub_atom(Rel, _, _, 0, '.pl') ))),
    assertion(forall(member(S, Shas), ( atom_length(S, 64) ))),
    assertion(memberchk('oedipamaas/socle/empreinte_code.pl'-_, Fs)),
    assertion(memberchk('oedipamaas/socle/oedipamaas.pl'-_, Fs)).

test(deux_calculs_donnent_la_meme_liste_et_la_meme_empreinte_globale) :-
    racine(R), fichiers_du_code(R, F1), fichiers_du_code(R, F2),
    empreinte_globale(F1, G1), empreinte_globale(F2, G2),
    assertion(F1 == F2), assertion(G1 == G2), assertion(atom_length(G1, 64)).

test(l_empreinte_globale_depend_de_chaque_fichier) :-
    Fs = ['a.pl'-'1111', 'b.pl'-'2222'],
    empreinte_globale(Fs, G), empreinte_globale(['a.pl'-'1111', 'b.pl'-'2223'], G2), empreinte_globale(['a.pl'-'1111'], G3),
    assertion(G \== G2), assertion(G \== G3).

test(aucun_fichier_charge_sous_la_racine_est_une_erreur, [throws(error(existence_error(fichiers_du_code, _), _))]) :-
    tmp_file(racine_vide, R), make_directory(R), fichiers_du_code(R, _).

test(une_racine_qui_n_est_pas_un_atome_est_refusee, [throws(error(type_error(atom, 1), _))]) :-
    fichiers_du_code(1, _).

test(ecrire_une_liste_vide_est_refuse, [throws(error(domain_error(liste_non_vide, []), _))]) :-
    base_synthetique(B), racine(R), ecrire_empreinte_code(B, R, []).

test(ecrire_sans_index_est_une_erreur, [throws(error(existence_error(file, _), _))]) :-
    tmp_file(base_vide, B), make_directory(B), racine(R), ecrire_empreinte_code(B, R, ['a.pl'-'11']).

:- end_tests(empreinte_du_code).

:- begin_tests(controle_du_code).

test(un_index_produit_par_le_code_courant_est_accepte) :-
    index_du_code_courant(B), racine(R), sha_index(B, Sha),
    controler_code_index(B, R, Sha, V), assertion(V == ok).

test(un_index_produit_avec_les_fichiers_charges_est_accepte) :-         % l'écriture réelle : source_file/1
    base_synthetique(B), racine(R), fichiers_du_code(R, Fs), ecrire_empreinte_code(B, R, Fs), sha_index(B, Sha),
    controler_code_index(B, R, Sha, V), assertion(V == ok).

test(un_fichier_du_compilateur_change_est_refuse_et_nomme) :-
    index_du_code_courant(B), copie_du_code(RC), sha_index(B, Sha),
    % l'index a été produit par le code du dépôt ; le code chargé (la copie) a un commentaire de plus dans definitions.pl
    ajouter_un_commentaire(RC, 'oedipamaas/socle/definitions.pl'),
    controler_code_index(B, RC, Sha, V),
    assertion(V == perime(fichiers_differents(['oedipamaas/socle/definitions.pl'-modifie]))).

test(les_fichiers_nommes_sont_exactement_ceux_qui_different) :-
    index_du_code_courant(B), copie_du_code(RC), sha_index(B, Sha),
    ajouter_un_commentaire(RC, 'oedipamaas/socle/requetes_iconclass.pl'),
    ajouter_un_commentaire(RC, 'outils/requetes/compiler_tout.pl'),
    controler_code_index(B, RC, Sha, V),
    assertion(V == perime(fichiers_differents(['oedipamaas/socle/requetes_iconclass.pl'-modifie,
                                               'outils/requetes/compiler_tout.pl'-modifie]))).

test(un_fichier_du_compilateur_absent_est_nomme) :-
    index_du_code_courant(B), copie_du_code(RC), sha_index(B, Sha),
    directory_file_path(RC, 'oedipamaas/socle/definitions.pl', F), delete_file(F),
    controler_code_index(B, RC, Sha, V),
    assertion(V == perime(fichiers_differents(['oedipamaas/socle/definitions.pl'-absent]))).

test(une_empreinte_alteree_est_refusee) :-                                % un sha modifié, l'empreinte globale non recalculée
    index_du_code_courant(B), racine(R), sha_index(B, Sha), fichier_empreinte_code(B, F),
    read_file_to_terms(F, [code_requetes(V, S, G, [fichier(R1, _)|Fs])], [encoding(utf8)]),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       format(O, "~q.~n", [code_requetes(V, S, G, [fichier(R1, '0000')|Fs])]), close(O)),
    controler_code_index(B, R, Sha, Vd), assertion(Vd == perime(empreinte_incoherente)).

test(une_empreinte_de_code_recalculee_sur_un_autre_code_nomme_le_fichier) :-   % l'attaque cohérente : le sha et le global changés
    index_du_code_courant(B), racine(R), sha_index(B, Sha), fichiers_du_compilateur(R, Fs0),
    Fs0 = [Rel-_|Reste], Fs = [Rel-'0000'|Reste],
    ecrire_empreinte_code(B, R, Fs),
    controler_code_index(B, R, Sha, V), assertion(V == perime(fichiers_differents([Rel-modifie]))).

test(un_index_sans_empreinte_de_code_est_refuse) :-
    base_synthetique(B), racine(R), sha_index(B, Sha),
    controler_code_index(B, R, Sha, V), assertion(V == perime(sans_empreinte_de_code)).

test(une_empreinte_illisible_est_refusee) :-
    index_du_code_courant(B), racine(R), sha_index(B, Sha), fichier_empreinte_code(B, F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), format(O, "n'importe quoi.~n", []), close(O)),
    controler_code_index(B, R, Sha, V), assertion(V == perime(empreinte_illisible)).

test(un_index_remplace_est_refuse) :-                                      % l'empreinte est celle d'un autre index
    index_du_code_courant(B), racine(R), ecrire_index(B, b), sha_index(B, Sha),
    controler_code_index(B, R, Sha, V), assertion(V == perime(index_remplace)).

test(le_texte_du_refus_nomme_les_fichiers_et_la_commande_de_reconstruction) :-
    texte_du_refus('/ma/base', fichiers_differents(['oedipamaas/socle/definitions.pl'-modifie, 'x/y.pl'-absent]), T),
    assertion(sub_string(T, _, _, _, "oedipamaas/socle/definitions.pl (modifie)")),
    assertion(sub_string(T, _, _, _, "x/y.pl (absent)")),
    assertion(sub_string(T, _, _, _, "swipl outils/requetes/compiler_tout.pl /ma/base")),
    assertion(sub_string(T, _, _, _, "OEDIPAMAAS_INDEX_PERIME=accepter")).

:- end_tests(controle_du_code).

% ------------------------------------------------------------------------------------------------------------------
% controler_index_requetes/1 : le refus (l'exception), la dérogation et sa marque. Le code chargé est celui du dépôt : l'empreinte
% écrite avec fichiers_du_code/2 (ceux de ce processus) est celle du code courant ; une empreinte altérée figure l'autre code.

sans_derogation(Goal) :-
    setup_call_cleanup(( ( getenv('OEDIPAMAAS_INDEX_PERIME', V) -> true ; V = '' ), unsetenv('OEDIPAMAAS_INDEX_PERIME') ),
                       Goal,
                       ( V == '' -> true ; setenv('OEDIPAMAAS_INDEX_PERIME', V) )).

avec_derogation(Valeur, Goal) :-
    setup_call_cleanup(( ( getenv('OEDIPAMAAS_INDEX_PERIME', V) -> true ; V = '' ), setenv('OEDIPAMAAS_INDEX_PERIME', Valeur) ),
                       Goal,
                       ( V == '' -> unsetenv('OEDIPAMAAS_INDEX_PERIME') ; setenv('OEDIPAMAAS_INDEX_PERIME', V) )).

% un index dont l'empreinte dit que definitions.pl avait un autre contenu : un autre code l'a compilé
index_d_un_autre_code(Base) :-
    base_synthetique(Base), racine(R), fichiers_du_compilateur(R, Fs0),
    selectchk('oedipamaas/socle/definitions.pl'-_, Fs0, Fs1), msort(['oedipamaas/socle/definitions.pl'-'0000'|Fs1], Fs),
    ecrire_empreinte_code(Base, R, Fs).

% le réglage tel que la commande le met dans la sortie
reglages_du_noyau(R) :-
    oedipamaas:reglages(_{raisonneur: noyau, genre: inconnu, budget: 1000, delai: 30000}, R).

:- begin_tests(controle_a_la_commande).

test(index_a_jour_passe_sans_marque) :-
    sans_derogation(( index_du_code_courant(B), controler_index_requetes(B),
                      assertion(nb_getval(index_perime, aucun)), reglages_du_noyau(R), assertion(\+ get_dict(index_perime, R, _)) )).

test(index_a_jour_n_est_pas_marque_meme_avec_la_derogation) :-
    avec_derogation(accepter, ( index_du_code_courant(B), controler_index_requetes(B),
                                assertion(nb_getval(index_perime, aucun)), reglages_du_noyau(R), assertion(\+ get_dict(index_perime, R, _)) )).

test(index_d_un_autre_code_est_refuse_avec_les_fichiers_nommes) :-
    sans_derogation(( index_d_un_autre_code(B),
                      catch(controler_index_requetes(B), error(index_perime(Raison, Texte), _), true),
                      assertion(nonvar(Raison)),
                      assertion(Raison == fichiers_differents(['oedipamaas/socle/definitions.pl'-modifie])),
                      assertion(sub_string(Texte, _, _, _, "oedipamaas/socle/definitions.pl")),
                      assertion(sub_string(Texte, _, _, _, "outils/requetes/compiler_tout.pl")) )).

test(index_sans_empreinte_de_code_est_refuse) :-
    sans_derogation(( base_synthetique(B),
                      catch(controler_index_requetes(B), error(index_perime(Raison, Texte), _), true),
                      assertion(Raison == sans_empreinte_de_code),
                      assertion(sub_string(Texte, _, _, _, "swipl outils/requetes/compiler_tout.pl")) )).

test(le_refus_est_repete_a_chaque_appel) :-                            % pas de mémoire du refus qui laisse passer le second appel
    sans_derogation(( base_synthetique(B),
                      forall(between(1, 2, _), catch(controler_index_requetes(B), error(index_perime(sans_empreinte_de_code, _), _), true)),
                      \+ catch(( controler_index_requetes(B), fail ), error(index_perime(_, _), _), fail) )).

test(la_derogation_accepte_et_marque) :-
    avec_derogation(accepter, ( base_synthetique(B), controler_index_requetes(B),
                                nb_getval(index_perime, M), assertion(string(M)),
                                assertion(M == "accepté malgré : sans_empreinte_de_code"),
                                reglages_du_noyau(R), get_dict(index_perime, R, M2), assertion(M2 == M) )).

test(la_derogation_marque_les_fichiers_differents) :-
    avec_derogation(accepter, ( index_d_un_autre_code(B), controler_index_requetes(B),
                                reglages_du_noyau(R), get_dict(index_perime, R, M),
                                assertion(sub_string(M, _, _, _, "oedipamaas/socle/definitions.pl (modifie)")) )).

test(la_marque_disparait_a_un_controle_suivant_d_un_index_a_jour) :-
    avec_derogation(accepter, ( base_synthetique(B1), controler_index_requetes(B1),
                                index_du_code_courant(B2), controler_index_requetes(B2),
                                reglages_du_noyau(R), assertion(\+ get_dict(index_perime, R, _)) )).

test(une_valeur_inconnue_de_la_variable_est_une_erreur, [throws(error(domain_error(_, oui), _))]) :-
    avec_derogation(oui, ( base_synthetique(B), controler_index_requetes(B) )).

test(la_variable_vide_vaut_absente, [throws(error(index_perime(sans_empreinte_de_code, _), _))]) :-
    avec_derogation('', ( base_synthetique(B), controler_index_requetes(B) )).

test(un_dossier_sans_index_est_une_erreur_d_existence, [throws(error(existence_error(file, _), _))]) :-
    tmp_file(base_sans_index, B), make_directory(B), controler_index_requetes(B).

:- end_tests(controle_a_la_commande).

% ------------------------------------------------------------------------------------------------------------------
% la commande, comme processus : le refus (code 2, avant de charger quoi que ce soit : une base synthétique suffit), la dérogation

commande(Args, Env, Exit, Out, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'|Env])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

:- begin_tests(commande_refuse).

test(la_commande_refuse_un_index_sans_empreinte_de_code) :-
    base_synthetique(B),
    commande(['--base', B, '--texte', 'Un lion couché.', '--langue', 'fr'], [], Exit, Out, Err),
    assertion(Exit == 2), assertion(Out == ""),                       % aucun document n'est écrit
    assertion(sub_string(Err, _, _, _, "index_perime")),
    assertion(sub_string(Err, _, _, _, "requetes_index.code.empreinte")),
    assertion(sub_string(Err, _, _, _, "swipl outils/requetes/compiler_tout.pl")),
    assertion(\+ sub_string(Err, _, _, _, "Unhandled")), assertion(\+ sub_string(Err, _, _, _, "raised exception")).

test(la_commande_refuse_un_index_d_un_autre_code_en_lot_et_nomme_les_fichiers) :-
    index_d_un_autre_code(B), tmp_file(lot_index, T), atom_concat(T, '.jsonl', E), atom_concat(T, '.sortie.jsonl', S),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
                       format(O, "{\"id\": \"a\", \"texte\": \"Un lion.\", \"langue\": \"fr\"}~n", []), close(O)),
    commande(['--base', B, '--entree', E, '--sortie', S], [], Exit, _, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "oedipamaas/socle/definitions.pl (modifie)")),
    assertion(\+ exists_file(S)).

test(une_valeur_inconnue_de_la_derogation_n_est_pas_une_derogation) :-
    base_synthetique(B),
    commande(['--base', B, '--texte', 'Un lion.'], ['OEDIPAMAAS_INDEX_PERIME'=oui], Exit, _, Err),
    assertion(Exit \== 0), assertion(sub_string(Err, _, _, _, "OEDIPAMAAS_INDEX_PERIME")).

:- end_tests(commande_refuse).

% ------------------------------------------------------------------------------------------------------------------
% de bout en bout, sur la base réelle : compiler_tout.pl (les 30 premières notations) produit l'index et son empreinte ; la
% commande l'accepte ; l'empreinte du code est celle du code courant. Demande OEDIPAMAAS_BASE (iconclass.qlf, ressources.qlf…).

base_reelle(B) :-
    getenv('OEDIPAMAAS_BASE', B), forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.qlf', 'definitions_index.pl']),
                                          ( directory_file_path(B, F, P), exists_file(P) )).
udpipe_configure :- getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _).

% un dossier de liens vers la base réelle, sans index (compiler_tout.pl y écrit le sien)
base_liee_sans_index(Dir) :-
    base_reelle(B), tmp_file(base_liee, Dir), make_directory(Dir),
    directory_files(B, Ns),
    forall(( member(N, Ns), \+ memberchk(N, ['.', '..']), \+ sub_atom(N, 0, _, _, requetes_index) ),
           ( directory_file_path(B, N, Src), directory_file_path(Dir, N, Lien), link_file(Src, Lien, symbolic) )).

compiler_un_peu(Base, Exit, Err) :-
    racine(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd, Base, '30'], [stdout(null), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, S) ), close(E)),
    ( S = exit(Exit) -> true ; Exit = S ).

:- begin_tests(compilation_reelle, [condition(base_reelle(_))]).

test(compiler_tout_ecrit_l_empreinte_du_code_et_la_commande_l_accepte) :-
    base_liee_sans_index(B), compiler_un_peu(B, Exit, Err), assertion(Exit == 0),
    assertion(sub_string(Err, _, _, _, "empreinte du code :")),
    fichier_empreinte_code(B, F), assertion(exists_file(F)),
    read_file_to_terms(F, [code_requetes(1, ShaSource, Global, Fs)], [encoding(utf8)]),
    sha_index(B, Sha), assertion(ShaSource == Sha),
    pairs_de_fichiers(Fs, Ps), pairs_keys_values(Ps, Rels, _), assertion(sort(Rels, Rels)),
    % l'ensemble est déterminé par source_file/1 : le compilateur et ses modules y sont, la commande aussi (elle charge la base)
    forall(member(Rel, ['outils/requetes/compiler_tout.pl', 'oedipamaas/socle/requetes_iconclass.pl', 'oedipamaas/socle/definitions.pl',
                        'oedipamaas/socle/libelles_iconclass.pl', 'oedipamaas/socle/arbre.pl', 'oedipamaas/socle/empreinte_code.pl']),
           assertion(memberchk(Rel-_, Ps))),
    empreinte_globale(Ps, G), assertion(G == Global),
    racine(R), controler_code_index(B, R, Sha, V), assertion(V == ok),
    sans_derogation(( controler_index_requetes(B), assertion(nb_getval(index_perime, aucun)) )),
    % un fichier du compilateur modifié (copie du code) : refusé, nommé
    racine(R2), pairs_de_fichiers(Fs, Ps2), copie_des_fichiers(R2, Ps2, RC),
    ajouter_un_commentaire(RC, 'oedipamaas/socle/requetes_iconclass.pl'),
    controler_code_index(B, RC, Sha, V0), assertion(V0 == perime(fichiers_differents(['oedipamaas/socle/requetes_iconclass.pl'-modifie]))),
    % la même copie, sans le commentaire : acceptée (le contrôle compare le contenu, pas la date)
    directory_file_path(R2, 'oedipamaas/socle/requetes_iconclass.pl', Orig), directory_file_path(RC, 'oedipamaas/socle/requetes_iconclass.pl', Cp),
    copy_file(Orig, Cp), controler_code_index(B, RC, Sha, V2),
    assertion(V2 == ok).

pairs_de_fichiers(Fs, Ps) :- maplist([fichier(R, H), R-H]>>true, Fs, Ps).

:- end_tests(compilation_reelle).

:- begin_tests(commande_reelle, [condition(( base_reelle(_), udpipe_configure ))]).

reglages_de_sortie(Out, Reglages) :-
    split_string(Out, "\n", "", Ls), member(L, Ls), L \== "",
    atom_json_dict(L, D, []), get_dict(versions, D, V), get_dict(reglages, V, Reglages), !.

env_udpipe(['OEDIPAMAAS_UDPIPE'=U, 'OEDIPAMAAS_MODELES'=M]) :- getenv('OEDIPAMAAS_UDPIPE', U), getenv('OEDIPAMAAS_MODELES', M).

test(un_index_a_jour_est_servi_sans_marque_et_un_index_perime_seulement_par_derogation_avec_marque) :-
    base_liee_sans_index(B), compiler_un_peu(B, Exit, _), assertion(Exit == 0), env_udpipe(Env),
    Args = ['--base', B, '--texte', 'Un lion couché.', '--langue', 'fr'],
    % à jour : accepté, aucune marque, même avec la variable
    commande(Args, Env, E1, O1, _), assertion(E1 == 0), reglages_de_sortie(O1, R1), assertion(\+ get_dict(index_perime, R1, _)),
    commande(Args, ['OEDIPAMAAS_INDEX_PERIME'=accepter|Env], E1b, O1b, _), assertion(E1b == 0),
    reglages_de_sortie(O1b, R1b), assertion(\+ get_dict(index_perime, R1b, _)),
    % l'index perd son empreinte de code : refusé (code 2), rien d'écrit
    fichier_empreinte_code(B, F), delete_file(F),
    commande(Args, Env, E2, O2, Err2), assertion(E2 == 2), assertion(O2 == ""), assertion(sub_string(Err2, _, _, _, "index_perime")),
    % la dérogation : accepté, et la sortie est marquée (la sortie est validée par la commande : un champ non conforme serait une erreur)
    commande(Args, ['OEDIPAMAAS_INDEX_PERIME'=accepter|Env], E3, O3, Err3), assertion(E3 == 0),
    reglages_de_sortie(O3, R3), assertion(get_dict(index_perime, R3, "accepté malgré : sans_empreinte_de_code")),
    assertion(sub_string(Err3, _, _, _, "avertissement : OEDIPAMAAS_INDEX_PERIME=accepter")),
    assertion(\+ sub_string(O3, _, _, _, "sortie_non_conforme")).

:- end_tests(commande_reelle).
