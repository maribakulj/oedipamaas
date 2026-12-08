/*  La fraîcheur de la chaîne de la base : libelles_lus.pl -> definitions_index.pl -> requetes_index.pl. Chaque maillon porte
    l'empreinte du code qui l'a produit et celle de ses entrées (oedipamaas/socle/empreinte_code.pl) ; la commande les compare au code
    chargé et aux fichiers de la base (oedipamaas.pl, controler_index_requetes/1 ; docs/INSTALLATION.md, « La chaîne de la base »).

    SPÉCIFICATION (la tâche « fraîcheur de l'index », puis son extension à toute la chaîne) :
      1. à la production, l'empreinte enregistre le sha256 de chaque fichier source du dépôt que le programme producteur a chargé
         (source_file/1, sans liste écrite à la main), triés par chemin relatif au dépôt, le sha256 de chaque fichier de la base qu'il a lu
         (ses entrées, dont les produits amont), et une empreinte globale ;
      2. au chargement, l'empreinte de chaque maillon est comparée à celle du code chargé et des fichiers de la base ; si elle diffère, ou
         si le maillon n'en porte pas, refus, avec une erreur explicite qui nomme les maillons, les fichiers différents et la commande
         de reconstruction ; OEDIPAMAAS_INDEX_PERIME=accepter permet de passer outre pour une expérience, et marque alors chaque résultat
         (versions.reglages.index_perime, protocole 1.1, champ facultatif) ;
      3. un maillon d'entrée périmé est refusé ; une chaîne produite par le code courant est acceptée ; la dérogation accepte et marque.
    Le déterminisme (deux calculs, la même liste, le même ordre) et les comptes (les fichiers nommés sont exactement ceux qui
    diffèrent) sont vérifiés. Les tests de bout en bout sur une base réelle demandent OEDIPAMAAS_BASE (et OEDIPAMAAS_UDPIPE,
    OEDIPAMAAS_MODELES pour la commande qui répond) ; sans eux, ils sont sautés. Les autres tournent sur une base synthétique.  */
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
:- use_module(library(yall)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

% les fichiers du programme producteur de chaque maillon dans les bases synthétiques : un fichier du dépôt chacun (deux pour le dernier),
% de sorte qu'un changement de code ne périme que son maillon
code_du_maillon(libelles_lus, ['oedipamaas/socle/libelles_iconclass.pl']).
code_du_maillon(definitions_index, ['oedipamaas/socle/definitions.pl']).
code_du_maillon(requetes_index, ['oedipamaas/socle/requetes_iconclass.pl', 'outils/requetes/compiler_tout.pl']).
% leurs entrées dans la base
entrees_du_maillon(libelles_lus, ['iconclass.pl', 'wordnet.pl']).
entrees_du_maillon(definitions_index, ['libelles_lus.pl', 'ressources.pl', 'iconclass.pl', 'wordnet.pl']).
entrees_du_maillon(requetes_index, ['definitions_index.pl', 'libelles_lus.pl', 'ressources.pl', 'iconclass.pl', 'wordnet.pl']).

fichiers_du_compilateur(Racine, Rels, Fs) :-
    findall(R-H, ( member(R, Rels), directory_file_path(Racine, R, F), sha256_fichier(F, H) ), Fs0), msort(Fs0, Fs).

ecrire_fichier(Base, Nom, Texte) :-
    directory_file_path(Base, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)).

% une base synthétique : les entrées (Iconclass, WordNet, ressources) et les trois produits, sans aucune empreinte de code
base_synthetique(Base) :-
    tmp_file(base_fraicheur, Base), make_directory(Base),
    forall(member(N, ['iconclass.pl', 'wordnet.pl', 'ressources.pl']),
           ( file_name_extension(M, _, N), format(string(T), ":- module(essai_~w, [f/1]).~nf(1).~n", [M]), ecrire_fichier(Base, N, T) )),
    ecrire_fichier(Base, 'libelles_lus.pl', ":- module(libelles_lus, [partie/7]).\n:- dynamic partie/7.\n"),
    ecrire_fichier(Base, 'definitions_index.pl', ":- module(definitions_index, [definition/3]).\n:- dynamic definition/3.\n"),
    ecrire_index(Base, a).

ecrire_index(Base, Marque) :-
    directory_file_path(Base, 'requetes_index.pl', Src),
    setup_call_cleanup(open(Src, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n:- dynamic requete_compilee/8.~n", []),
          forall(between(1, 3, I), format(S, "requete_compilee('n~w', fr, ~w, 'é', c, compilee, [], f).~n", [I, Marque])) ),
        close(S)).

% l'empreinte d'un maillon, telle que son programme l'écrirait : le code (disque) et les entrées (la base, telle qu'elle est)
empreinte_du_maillon(Base, P) :-
    racine(R), code_du_maillon(P, Rels), fichiers_du_compilateur(R, Rels, Fs),
    entrees_du_maillon(P, Ns),
    findall(N-H, ( member(N, Ns), directory_file_path(Base, N, F), sha256_fichier(F, H) ), Es0), msort(Es0, Es),
    ecrire_empreinte_produit(Base, P, R, Fs, Es, [essai(oui)]).

% une chaîne « produite par le code courant », dans l'ordre
chaine_du_code_courant(Base) :-
    base_synthetique(Base), chaine_de_la_base(C), forall(member(P, C), empreinte_du_maillon(Base, P)).

% une copie des fichiers donnés (chemins relatifs) dans une racine à part, pour en changer un
copie_des_fichiers(R, Rels, RacineCopie) :-
    tmp_file(code_copie, RacineCopie), make_directory(RacineCopie),
    forall(member(Rel, Rels),
           ( directory_file_path(R, Rel, Src), directory_file_path(RacineCopie, Rel, Dst),
             file_directory_name(Dst, Dir), make_directory_path(Dir), copy_file(Src, Dst) )).

% une copie du code de tous les maillons synthétiques
copie_du_code(RacineCopie) :-
    racine(R), findall(Rel, ( code_du_maillon(_, Rs), member(Rel, Rs) ), Rels0), sort(Rels0, Rels),
    copie_des_fichiers(R, Rels, RacineCopie).

ajouter_un_commentaire(Racine, Rel) :-
    directory_file_path(Racine, Rel, F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~n% un commentaire~n", []), close(S)).

ajouter_au_fichier_de_base(Base, Nom) :-
    directory_file_path(Base, Nom, F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~n% modifié~n", []), close(S)).

:- begin_tests(empreinte_du_code).

test(les_fichiers_sont_ceux_que_le_processus_a_charges_tries_relatifs_et_avec_sha256) :-
    racine(R), fichiers_du_code(R, [], Fs),
    assertion(Fs \== []),
    pairs_keys_values(Fs, Rels, Shas),
    assertion(sort(Rels, Rels)),                                                  % triés, sans doublon
    assertion(forall(member(Rel, Rels), ( \+ sub_atom(Rel, 0, _, _, '/'), sub_atom(Rel, _, _, 0, '.pl') ))),
    assertion(forall(member(S, Shas), ( atom_length(S, 64) ))),
    assertion(memberchk('oedipamaas/socle/empreinte_code.pl'-_, Fs)),
    assertion(memberchk('oedipamaas/socle/oedipamaas.pl'-_, Fs)).

test(les_extras_non_prolog_sont_empreints_et_tries) :-
    racine(R), fichiers_du_code(R, ['outils/definitions/stanza_conllu.py'], Fs),
    directory_file_path(R, 'outils/definitions/stanza_conllu.py', F), sha256_fichier(F, H),
    assertion(memberchk('outils/definitions/stanza_conllu.py'-H, Fs)),
    pairs_keys_values(Fs, Rels, _), assertion(sort(Rels, Rels)).

test(deux_calculs_donnent_la_meme_liste_et_la_meme_empreinte_globale) :-
    racine(R), fichiers_du_code(R, [], F1), fichiers_du_code(R, [], F2),
    empreinte_globale(F1, G1), empreinte_globale(F2, G2),
    assertion(F1 == F2), assertion(G1 == G2), assertion(atom_length(G1, 64)).

test(l_empreinte_globale_depend_de_chaque_fichier) :-
    Fs = ['a.pl'-'1111', 'b.pl'-'2222'],
    empreinte_globale(Fs, G), empreinte_globale(['a.pl'-'1111', 'b.pl'-'2223'], G2), empreinte_globale(['a.pl'-'1111'], G3),
    assertion(G \== G2), assertion(G \== G3).

test(aucun_fichier_charge_sous_la_racine_est_une_erreur, [throws(error(existence_error(fichiers_du_code, _), _))]) :-
    tmp_file(racine_vide, R), make_directory(R), fichiers_du_code(R, [], _).

test(une_racine_qui_n_est_pas_un_atome_est_refusee, [throws(error(type_error(atom, 1), _))]) :-
    fichiers_du_code(1, [], _).

test(les_entrees_sont_les_fichiers_de_la_base_que_le_processus_a_charges) :-
    tmp_file(base_entrees, B), make_directory(B),
    ecrire_fichier(B, 'amont_essai.pl', ":- module(amont_essai, [f/1]).\nf(1).\n"),
    ecrire_fichier(B, 'jamais_charge.pl', "f(2).\n"),
    directory_file_path(B, 'amont_essai.pl', F), load_files(F, [redefine_module(true)]),
    entrees_de_base(B, Es), sha256_fichier(F, H),
    assertion(Es == ['amont_essai.pl'-H]),                                         % le fichier non chargé n'est pas une entrée
    entrees_de_base(B, Es2), assertion(Es2 == Es).

test(ecrire_une_liste_vide_est_refuse, [throws(error(domain_error(liste_non_vide, []), _))]) :-
    base_synthetique(B), racine(R), ecrire_empreinte_produit(B, requetes_index, R, [], [], []).

test(ecrire_sans_produit_est_une_erreur, [throws(error(existence_error(file, _), _))]) :-
    tmp_file(base_vide, B), make_directory(B), racine(R), ecrire_empreinte_produit(B, requetes_index, R, ['a.pl'-'11'], [], []).

test(un_produit_inconnu_est_refuse, [throws(error(type_error(oneof(_), autre), _))]) :-
    base_synthetique(B), fichier_empreinte_produit(B, autre, _).

test(ecrire_empreinte_du_programme_empreint_le_code_charge_et_les_entrees_chargees) :-
    base_synthetique(B), racine(R),
    forall(member(N, ['libelles_lus.pl', 'iconclass.pl']),
           ( directory_file_path(B, N, F), load_files(F, [redefine_module(true)]) )),
    ecrire_empreinte_du_programme(B, requetes_index, [], [limite(30)]),
    fichier_empreinte_produit(B, requetes_index, E),
    read_file_to_terms(E, [code_produit(2, requetes_index, Sha, Global, Fs, Es, Ps)], [encoding(utf8)]),
    directory_file_path(B, 'requetes_index.pl', Src), sha256_fichier(Src, Sha0),
    assertion(Sha == Sha0), assertion(Ps == [limite(30)]), assertion(atom_length(Global, 64)),
    assertion(memberchk(fichier('oedipamaas/socle/empreinte_code.pl', _), Fs)),
    assertion(memberchk(entree('libelles_lus.pl', _), Es)), assertion(memberchk(entree('iconclass.pl', _), Es)),
    assertion(\+ memberchk(entree('requetes_index.pl', _), Es)),                    % le produit lui-même n'est pas une entrée
    controler_produit(B, R, requetes_index, V), assertion(V == ok).

:- end_tests(empreinte_du_code).

:- begin_tests(controle_de_la_chaine).

test(une_chaine_produite_par_le_code_courant_est_acceptee) :-
    chaine_du_code_courant(B), racine(R),
    controler_chaine(B, R, M), assertion(M == []),
    forall(member(P, [libelles_lus, definitions_index, requetes_index]), ( controler_produit(B, R, P, V), assertion(V == ok) )).

test(un_fichier_du_compilateur_change_refuse_son_maillon_et_le_nomme) :-
    chaine_du_code_courant(B), copie_du_code(RC),
    ajouter_un_commentaire(RC, 'oedipamaas/socle/definitions.pl'),
    controler_chaine(B, RC, M),
    assertion(M == [definitions_index-differences(['oedipamaas/socle/definitions.pl'-modifie])]).

test(les_fichiers_nommes_sont_exactement_ceux_qui_different) :-
    chaine_du_code_courant(B), copie_du_code(RC),
    ajouter_un_commentaire(RC, 'oedipamaas/socle/requetes_iconclass.pl'),
    ajouter_un_commentaire(RC, 'outils/requetes/compiler_tout.pl'),
    ajouter_un_commentaire(RC, 'oedipamaas/socle/libelles_iconclass.pl'),
    controler_chaine(B, RC, M),
    assertion(M == [libelles_lus-differences(['oedipamaas/socle/libelles_iconclass.pl'-modifie]),
                    requetes_index-differences(['oedipamaas/socle/requetes_iconclass.pl'-modifie, 'outils/requetes/compiler_tout.pl'-modifie])]).

test(un_fichier_du_compilateur_absent_est_nomme) :-
    chaine_du_code_courant(B), copie_du_code(RC),
    directory_file_path(RC, 'oedipamaas/socle/definitions.pl', F), delete_file(F),
    controler_chaine(B, RC, M), assertion(M == [definitions_index-differences(['oedipamaas/socle/definitions.pl'-absent])]).

test(un_maillon_d_entree_perime_est_refuse_avec_tous_ses_avals) :-
    % libelles_lus.pl est remplacé (sans refaire la chaîne) : le maillon lui-même (produit remplacé) et les deux qui l'ont lu
    chaine_du_code_courant(B), racine(R), ajouter_au_fichier_de_base(B, 'libelles_lus.pl'),
    controler_chaine(B, R, M),
    assertion(M == [libelles_lus-produit_remplace,
                    definitions_index-differences(['base:libelles_lus.pl'-modifie]),
                    requetes_index-differences(['base:libelles_lus.pl'-modifie])]).

test(un_maillon_amont_reconstruit_sans_son_aval_refuse_l_aval) :-
    % libelles_lus.pl refait avec sa propre empreinte à jour : lui est accepté, mais les deux maillons qui l'ont lu sont périmés
    chaine_du_code_courant(B), racine(R), ajouter_au_fichier_de_base(B, 'libelles_lus.pl'), empreinte_du_maillon(B, libelles_lus),
    controler_chaine(B, R, M),
    assertion(M == [definitions_index-differences(['base:libelles_lus.pl'-modifie]),
                    requetes_index-differences(['base:libelles_lus.pl'-modifie])]).

test(la_chaine_reconstruite_dans_l_ordre_est_acceptee) :-
    chaine_du_code_courant(B), racine(R), ajouter_au_fichier_de_base(B, 'libelles_lus.pl'),
    forall(member(P, [libelles_lus, definitions_index, requetes_index]), empreinte_du_maillon(B, P)),
    controler_chaine(B, R, M), assertion(M == []).

test(une_entree_de_la_base_modifiee_refuse_les_maillons_qui_l_ont_lue) :-
    chaine_du_code_courant(B), racine(R), ajouter_au_fichier_de_base(B, 'iconclass.pl'),
    controler_chaine(B, R, M),
    assertion(M == [libelles_lus-differences(['base:iconclass.pl'-modifie]),
                    definitions_index-differences(['base:iconclass.pl'-modifie]),
                    requetes_index-differences(['base:iconclass.pl'-modifie])]).

test(une_entree_absente_est_nommee) :-
    chaine_du_code_courant(B), racine(R), directory_file_path(B, 'ressources.pl', F), delete_file(F),
    controler_chaine(B, R, M),
    assertion(M == [definitions_index-differences(['base:ressources.pl'-absent]), requetes_index-differences(['base:ressources.pl'-absent])]).

test(un_maillon_sans_empreinte_de_code_est_refuse) :-
    chaine_du_code_courant(B), racine(R), fichier_empreinte_produit(B, libelles_lus, F), delete_file(F),
    controler_chaine(B, R, M), assertion(M == [libelles_lus-sans_empreinte_de_code]).

test(une_base_sans_aucune_empreinte_refuse_les_trois_maillons) :-
    base_synthetique(B), racine(R), controler_chaine(B, R, M),
    assertion(M == [libelles_lus-sans_empreinte_de_code, definitions_index-sans_empreinte_de_code, requetes_index-sans_empreinte_de_code]).

test(un_maillon_absent_de_la_base_n_est_pas_charge_mais_son_aval_le_dit) :-
    chaine_du_code_courant(B), racine(R), directory_file_path(B, 'definitions_index.pl', F), delete_file(F),
    controler_chaine(B, R, M),
    assertion(M == [requetes_index-differences(['base:definitions_index.pl'-absent])]).

test(une_empreinte_alteree_est_refusee) :-                                % un sha modifié, l'empreinte globale non recalculée
    chaine_du_code_courant(B), racine(R), fichier_empreinte_produit(B, requetes_index, F),
    read_file_to_terms(F, [code_produit(V, P, S, G, [fichier(R1, _)|Fs], Es, Ps)], [encoding(utf8)]),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       format(O, "~q.~n", [code_produit(V, P, S, G, [fichier(R1, '0000')|Fs], Es, Ps)]), close(O)),
    controler_produit(B, R, requetes_index, Vd), assertion(Vd == perime(empreinte_incoherente)).

test(une_empreinte_recalculee_sur_un_autre_code_nomme_le_fichier) :-    % l'attaque cohérente : le sha et le global changés
    chaine_du_code_courant(B), racine(R), code_du_maillon(requetes_index, Rels), fichiers_du_compilateur(R, Rels, Fs0),
    Fs0 = [Rel-_|Reste], Fs = [Rel-'0000'|Reste],
    entrees_du_maillon(requetes_index, Ns),
    findall(N-H, ( member(N, Ns), directory_file_path(B, N, F), sha256_fichier(F, H) ), Es),
    ecrire_empreinte_produit(B, requetes_index, R, Fs, Es, []),
    controler_produit(B, R, requetes_index, V), assertion(V == perime(differences([Rel-modifie]))).

test(une_empreinte_illisible_ou_d_une_ancienne_version_est_refusee,
     [forall(member(T, ["n'importe quoi.", "code_requetes(1, a, b, []).", "code_produit(2, libelles_lus, a, b, [], [], [])."]))]) :-
    chaine_du_code_courant(B), racine(R), fichier_empreinte_produit(B, requetes_index, F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), format(O, "~s~n", [T]), close(O)),
    controler_produit(B, R, requetes_index, V), assertion(V == perime(empreinte_illisible)).

test(un_produit_remplace_est_refuse) :-                                    % l'empreinte est celle d'un autre index
    chaine_du_code_courant(B), racine(R), ecrire_index(B, b),
    controler_produit(B, R, requetes_index, V), assertion(V == perime(produit_remplace)).

test(le_texte_du_refus_nomme_les_maillons_les_fichiers_et_la_commande_de_reconstruction) :-
    texte_du_refus('/ma/base', [definitions_index-differences(['oedipamaas/socle/definitions.pl'-modifie, 'base:libelles_lus.pl'-absent]),
                                requetes_index-sans_empreinte_de_code], T),
    assertion(sub_string(T, _, _, _, "definitions_index.pl")),
    assertion(sub_string(T, _, _, _, "oedipamaas/socle/definitions.pl (modifie)")),
    assertion(sub_string(T, _, _, _, "base:libelles_lus.pl (absent)")),
    assertion(sub_string(T, _, _, _, "requetes_index.code.empreinte")),
    assertion(sub_string(T, _, _, _, "swipl outils/base/reconstruire_chaine.pl /ma/base")),
    assertion(sub_string(T, _, _, _, "OEDIPAMAAS_INDEX_PERIME=accepter")).

:- end_tests(controle_de_la_chaine).

% ------------------------------------------------------------------------------------------------------------------
% controler_index_requetes/1 : le refus (l'exception), la dérogation et sa marque. L'empreinte écrite par chaine_du_code_courant/1 est
% celle du code du disque, qui est celui que ce processus charge ; un fichier de la base changé figure l'autre cas.

sans_derogation(Goal) :-
    setup_call_cleanup(( ( getenv('OEDIPAMAAS_INDEX_PERIME', V) -> true ; V = '' ), unsetenv('OEDIPAMAAS_INDEX_PERIME') ),
                       Goal,
                       ( V == '' -> true ; setenv('OEDIPAMAAS_INDEX_PERIME', V) )).

avec_derogation(Valeur, Goal) :-
    setup_call_cleanup(( ( getenv('OEDIPAMAAS_INDEX_PERIME', V) -> true ; V = '' ), setenv('OEDIPAMAAS_INDEX_PERIME', Valeur) ),
                       Goal,
                       ( V == '' -> unsetenv('OEDIPAMAAS_INDEX_PERIME') ; setenv('OEDIPAMAAS_INDEX_PERIME', V) )).

% une chaîne dont libelles_lus.pl a changé depuis qu'elle a été produite (les trois maillons sont périmés)
chaine_dont_les_libelles_ont_change(Base) :- chaine_du_code_courant(Base), ajouter_au_fichier_de_base(Base, 'libelles_lus.pl').

% le réglage tel que la commande le met dans la sortie
reglages_du_noyau(R) :-
    oedipamaas:reglages(_{raisonneur: noyau, genre: inconnu, budget: 1000, delai: 30000}, R).

:- begin_tests(controle_a_la_commande).

test(chaine_a_jour_passe_sans_marque) :-
    sans_derogation(( chaine_du_code_courant(B), controler_index_requetes(B),
                      assertion(nb_getval(index_perime, aucun)), reglages_du_noyau(R), assertion(\+ get_dict(index_perime, R, _)) )).

test(chaine_a_jour_n_est_pas_marquee_meme_avec_la_derogation) :-
    avec_derogation(accepter, ( chaine_du_code_courant(B), controler_index_requetes(B),
                                assertion(nb_getval(index_perime, aucun)), reglages_du_noyau(R), assertion(\+ get_dict(index_perime, R, _)) )).

test(un_maillon_d_entree_perime_est_refuse_avec_les_fichiers_nommes) :-
    sans_derogation(( chaine_dont_les_libelles_ont_change(B),
                      catch(controler_index_requetes(B), error(index_perime(Maillons, Texte), _), true),
                      assertion(nonvar(Maillons)),
                      assertion(Maillons = [libelles_lus-produit_remplace, definitions_index-_, requetes_index-_]),
                      assertion(sub_string(Texte, _, _, _, "base:libelles_lus.pl (modifie)")),
                      assertion(sub_string(Texte, _, _, _, "swipl outils/base/reconstruire_chaine.pl")) )).

test(chaine_sans_empreinte_est_refusee) :-
    sans_derogation(( base_synthetique(B),
                      catch(controler_index_requetes(B), error(index_perime(Maillons, Texte), _), true),
                      assertion(Maillons = [libelles_lus-sans_empreinte_de_code|_]),
                      assertion(sub_string(Texte, _, _, _, "requetes_index.code.empreinte")) )).

test(le_refus_est_repete_a_chaque_appel) :-                            % pas de mémoire du refus qui laisse passer le second appel
    sans_derogation(( base_synthetique(B),
                      forall(between(1, 2, _), catch(controler_index_requetes(B), error(index_perime(_, _), _), true)),
                      \+ catch(( controler_index_requetes(B), fail ), error(index_perime(_, _), _), fail) )).

test(la_derogation_accepte_et_marque) :-
    avec_derogation(accepter, ( base_synthetique(B), controler_index_requetes(B),
                                nb_getval(index_perime, M), assertion(string(M)),
                                assertion(sub_string(M, 0, _, _, "accepté malgré : libelles_lus : sans_empreinte_de_code ; definitions_index : sans_empreinte_de_code ; requetes_index : sans_empreinte_de_code")),
                                reglages_du_noyau(R), get_dict(index_perime, R, M2), assertion(M2 == M) )).

test(la_derogation_marque_les_fichiers_differents) :-
    avec_derogation(accepter, ( chaine_dont_les_libelles_ont_change(B), controler_index_requetes(B),
                                reglages_du_noyau(R), get_dict(index_perime, R, M),
                                assertion(sub_string(M, _, _, _, "definitions_index : base:libelles_lus.pl (modifie)")) )).

test(la_marque_disparait_a_un_controle_suivant_d_une_chaine_a_jour) :-
    avec_derogation(accepter, ( base_synthetique(B1), controler_index_requetes(B1),
                                chaine_du_code_courant(B2), controler_index_requetes(B2),
                                reglages_du_noyau(R), assertion(\+ get_dict(index_perime, R, _)) )).

test(une_valeur_inconnue_de_la_variable_est_une_erreur, [throws(error(domain_error(_, oui), _))]) :-
    avec_derogation(oui, ( base_synthetique(B), controler_index_requetes(B) )).

test(la_variable_vide_vaut_absente, [throws(error(index_perime(_, _), _))]) :-
    avec_derogation('', ( base_synthetique(B), controler_index_requetes(B) )).

test(un_dossier_sans_index_est_une_erreur_d_existence, [throws(error(existence_error(file, _), _))]) :-
    tmp_file(base_sans_index, B), make_directory(B), controler_index_requetes(B).

:- end_tests(controle_a_la_commande).

% ------------------------------------------------------------------------------------------------------------------
% la commande, comme processus : le refus (code 2, avant de charger quoi que ce soit : une base synthétique suffit)

commande(Args, Env, Exit, Out, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'|Env])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

:- begin_tests(commande_refuse).

test(la_commande_refuse_une_chaine_sans_empreinte_de_code) :-
    base_synthetique(B),
    commande(['--base', B, '--texte', 'Un lion couché.', '--langue', 'fr'], [], Exit, Out, Err),
    assertion(Exit == 2), assertion(Out == ""),                       % aucun document n'est écrit
    assertion(sub_string(Err, _, _, _, "index_perime")),
    assertion(sub_string(Err, _, _, _, "requetes_index.code.empreinte")),
    assertion(sub_string(Err, _, _, _, "swipl outils/base/reconstruire_chaine.pl")),
    assertion(\+ sub_string(Err, _, _, _, "Unhandled")), assertion(\+ sub_string(Err, _, _, _, "raised exception")).

test(la_commande_refuse_un_maillon_d_entree_perime_en_lot_et_nomme_les_fichiers) :-
    chaine_dont_les_libelles_ont_change(B), tmp_file(lot_index, T), atom_concat(T, '.jsonl', E), atom_concat(T, '.sortie.jsonl', S),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
                       format(O, "{\"id\": \"a\", \"texte\": \"Un lion.\", \"langue\": \"fr\"}~n", []), close(O)),
    commande(['--base', B, '--entree', E, '--sortie', S], [], Exit, _, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "base:libelles_lus.pl (modifie)")),
    assertion(sub_string(Err, _, _, _, "libelles_lus.pl : son empreinte du code est celle d'un autre fichier")),
    assertion(\+ exists_file(S)).

test(une_valeur_inconnue_de_la_derogation_n_est_pas_une_derogation) :-
    base_synthetique(B),
    commande(['--base', B, '--texte', 'Un lion.'], ['OEDIPAMAAS_INDEX_PERIME'=oui], Exit, _, Err),
    assertion(Exit \== 0), assertion(sub_string(Err, _, _, _, "OEDIPAMAAS_INDEX_PERIME")).

:- end_tests(commande_refuse).

% ------------------------------------------------------------------------------------------------------------------
% le script de reconstruction : ses modes qui ne lancent aucun programme lourd, sur une base synthétique

reconstruire(Args, Exit, Err) :-
    racine(R), directory_file_path(R, 'outils/base/reconstruire_chaine.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args], [stdout(null), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, S) ), close(E)),
    ( S = exit(Exit) -> true ; Exit = S ).

% la base synthétique du script : Iconclass, WordNet et ressources en .qlf (les entrées qu'il exige)
base_du_script(B) :-
    base_synthetique(B),
    forall(member(N, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ecrire_fichier(B, N, "x")).

:- begin_tests(script_de_reconstruction).

test(controle_d_une_chaine_perimee_sort_en_1_et_dit_le_maillon) :-
    base_du_script(B), reconstruire([B, '--controle'], Exit, Err),
    assertion(Exit == 1), assertion(sub_string(Err, _, _, _, "libelles_lus")), assertion(sub_string(Err, _, _, _, "aucune empreinte du code")).

test(controle_d_une_chaine_a_jour_sort_en_0) :-
    base_du_script(B), chaine_de_la_base(C), forall(member(P, C), empreinte_du_maillon(B, P)),
    reconstruire([B, '--controle'], Exit, Err),
    assertion(Exit == 0), assertion(sub_string(Err, _, _, _, "chaîne à jour")).

test(sans_option_une_chaine_a_jour_n_est_pas_reconstruite) :-
    base_du_script(B), chaine_de_la_base(C), forall(member(P, C), empreinte_du_maillon(B, P)),
    directory_file_path(B, 'requetes_index.pl', Src), sha256_fichier(Src, Avant),
    reconstruire([B], Exit, Err), sha256_fichier(Src, Apres),
    assertion(Exit == 0), assertion(Avant == Apres), assertion(sub_string(Err, _, _, _, "rien à reconstruire")).

test(une_base_sans_les_entrees_est_refusee_explicitement) :-
    tmp_file(base_sans_entrees, B), make_directory(B),
    reconstruire([B], Exit, Err), assertion(Exit \== 0), assertion(sub_string(Err, _, _, _, "iconclass.qlf")).

test(un_maillon_inconnu_est_refuse) :-
    base_du_script(B), reconstruire([B, '--depuis=autre'], Exit, _), assertion(Exit \== 0).

:- end_tests(script_de_reconstruction).

% ------------------------------------------------------------------------------------------------------------------
% de bout en bout, sur la base réelle : compiler_tout.pl (les 30 premières notations) produit l'index et son empreinte (le code
% chargé, les entrées lues) ; la commande l'accepte une fois les maillons amont déclarés (ici par la fixture : leur reconstruction
% complète est faite par outils/base/reconstruire_chaine.pl, hors de cette suite). Demande OEDIPAMAAS_BASE (iconclass.qlf,
% ressources.qlf, libelles_lus.pl, definitions_index.pl…).

base_reelle(B) :-
    getenv('OEDIPAMAAS_BASE', B), forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
                                          ( directory_file_path(B, F, P), exists_file(P) )).
udpipe_configure :- getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _).

% un dossier de liens vers la base réelle, sans index (compiler_tout.pl y écrit le sien) ni empreinte
base_liee_sans_index(Dir) :-
    base_reelle(B), tmp_file(base_liee, Dir), make_directory(Dir),
    directory_files(B, Ns),
    forall(( member(N, Ns), \+ memberchk(N, ['.', '..']), \+ sub_atom(N, 0, _, _, requetes_index),
             \+ sub_atom(N, 0, _, _, libelles_lus), \+ sub_atom(N, 0, _, _, definitions_index) ),
           ( directory_file_path(B, N, Src), directory_file_path(Dir, N, Lien), link_file(Src, Lien, symbolic) )),
    % les deux maillons amont : leurs .pl seulement (liens), sans empreinte ni .qlf dérivé
    forall(member(N, ['libelles_lus.pl', 'definitions_index.pl']),
           ( directory_file_path(B, N, Src), directory_file_path(Dir, N, Lien), link_file(Src, Lien, symbolic) )).

% les deux maillons amont d'une base liée, déclarés à jour (la fixture : leurs entrées, telles qu'elles sont)
amont_declare_a_jour(Base) :-
    racine(R),
    forall(member(P, [libelles_lus, definitions_index]),
           ( code_du_maillon(P, Rels), fichiers_du_compilateur(R, Rels, Fs),
             entrees_du_maillon(P, Ns),
             findall(N-H, ( member(N, Ns), directory_file_path(Base, N, F), exists_file(F), sha256_fichier(F, H) ), Es0), msort(Es0, Es),
             ecrire_empreinte_produit(Base, P, R, Fs, Es, [fixture(oui)]) )).

compiler_un_peu(Base, Exit, Err) :-
    racine(R), directory_file_path(R, 'outils/requetes/compiler_tout.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd, Base, '30'], [stdout(null), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, S) ), close(E)),
    ( S = exit(Exit) -> true ; Exit = S ).

pairs_de_fichiers(Fs, Ps) :- maplist([fichier(R, H), R-H]>>true, Fs, Ps).

:- begin_tests(compilation_reelle, [condition(base_reelle(_))]).

test(compiler_tout_ecrit_l_empreinte_du_code_et_des_entrees_et_la_commande_l_accepte) :-
    base_liee_sans_index(B), compiler_un_peu(B, Exit, Err), assertion(Exit == 0),
    assertion(sub_string(Err, _, _, _, "empreinte du code de requetes_index :")),
    fichier_empreinte_produit(B, requetes_index, F), assertion(exists_file(F)),
    read_file_to_terms(F, [code_produit(2, requetes_index, ShaSource, Global, Fs, Es, Ps)], [encoding(utf8)]),
    directory_file_path(B, 'requetes_index.pl', Src), sha256_fichier(Src, Sha), assertion(ShaSource == Sha),
    assertion(Ps == [limite('30')]),
    pairs_de_fichiers(Fs, FPs), pairs_keys_values(FPs, Rels, _), assertion(sort(Rels, Rels)),
    % l'ensemble est déterminé par source_file/1 : le compilateur et ses modules y sont, la commande aussi (elle charge la base)
    forall(member(Rel, ['outils/requetes/compiler_tout.pl', 'oedipamaas/socle/requetes_iconclass.pl', 'oedipamaas/socle/definitions.pl',
                        'oedipamaas/socle/libelles_iconclass.pl', 'oedipamaas/socle/arbre.pl', 'oedipamaas/socle/empreinte_code.pl']),
           assertion(memberchk(Rel-_, FPs))),
    % les entrées : les fichiers de la base que le compilateur a lus, dont les deux maillons amont
    findall(N, member(entree(N, _), Es), Ns),
    forall(member(N, ['libelles_lus.pl', 'definitions_index.pl', 'ressources.pl', 'iconclass.pl', 'wordnet.pl']), assertion(memberchk(N, Ns))),
    assertion(\+ memberchk('requetes_index.pl', Ns)),
    assertion(atom_length(Global, 64)),
    racine(R), controler_produit(B, R, requetes_index, V), assertion(V == ok),
    % les maillons amont, d'une base d'avant ce contrôle, n'ont pas d'empreinte : refusés, et eux seuls
    controler_chaine(B, R, M), assertion(M == [libelles_lus-sans_empreinte_de_code, definitions_index-sans_empreinte_de_code]),
    amont_declare_a_jour(B), controler_chaine(B, R, M2), assertion(M2 == []),
    sans_derogation(( controler_index_requetes(B), assertion(nb_getval(index_perime, aucun)) )),
    % un fichier du compilateur modifié (copie du code) : refusé, nommé
    pairs_keys_values(FPs, Rels2, _), copie_des_fichiers(R, Rels2, RC),
    ajouter_un_commentaire(RC, 'oedipamaas/socle/requetes_iconclass.pl'),
    controler_produit(B, RC, requetes_index, V0),
    assertion(V0 == perime(differences(['oedipamaas/socle/requetes_iconclass.pl'-modifie]))),
    % la même copie, sans le commentaire : acceptée (le contrôle compare le contenu, pas la date)
    directory_file_path(R, 'oedipamaas/socle/requetes_iconclass.pl', Orig), directory_file_path(RC, 'oedipamaas/socle/requetes_iconclass.pl', Cp),
    copy_file(Orig, Cp), controler_produit(B, RC, requetes_index, V2), assertion(V2 == ok).

:- end_tests(compilation_reelle).

:- begin_tests(commande_reelle, [condition(( base_reelle(_), udpipe_configure ))]).

reglages_de_sortie(Out, Reglages) :-
    split_string(Out, "\n", "", Ls), member(L, Ls), L \== "",
    atom_json_dict(L, D, []), get_dict(versions, D, V), get_dict(reglages, V, Reglages), !.

env_udpipe(['OEDIPAMAAS_UDPIPE'=U, 'OEDIPAMAAS_MODELES'=M]) :- getenv('OEDIPAMAAS_UDPIPE', U), getenv('OEDIPAMAAS_MODELES', M).

test(une_chaine_a_jour_est_servie_sans_marque_et_une_chaine_perimee_seulement_par_derogation_avec_marque) :-
    base_liee_sans_index(B), compiler_un_peu(B, Exit, _), assertion(Exit == 0), amont_declare_a_jour(B), env_udpipe(Env),
    Args = ['--base', B, '--texte', 'Un lion couché.', '--langue', 'fr'],
    % à jour : acceptée, aucune marque, même avec la variable
    commande(Args, Env, E1, O1, _), assertion(E1 == 0), reglages_de_sortie(O1, R1), assertion(\+ get_dict(index_perime, R1, _)),
    commande(Args, ['OEDIPAMAAS_INDEX_PERIME'=accepter|Env], E1b, O1b, _), assertion(E1b == 0),
    reglages_de_sortie(O1b, R1b), assertion(\+ get_dict(index_perime, R1b, _)),
    % un maillon amont perd son empreinte de code : refusé (code 2), rien d'écrit
    fichier_empreinte_produit(B, definitions_index, F), delete_file(F),
    commande(Args, Env, E2, O2, Err2), assertion(E2 == 2), assertion(O2 == ""), assertion(sub_string(Err2, _, _, _, "index_perime")),
    assertion(sub_string(Err2, _, _, _, "definitions_index.pl")),
    % la dérogation : acceptée, et la sortie est marquée (la sortie est validée par la commande : un champ non conforme serait une erreur)
    commande(Args, ['OEDIPAMAAS_INDEX_PERIME'=accepter|Env], E3, O3, Err3), assertion(E3 == 0),
    reglages_de_sortie(O3, R3), assertion(get_dict(index_perime, R3, "accepté malgré : definitions_index : sans_empreinte_de_code")),
    assertion(sub_string(Err3, _, _, _, "avertissement : OEDIPAMAAS_INDEX_PERIME=accepter")),
    assertion(\+ sub_string(O3, _, _, _, "sortie_non_conforme")).

:- end_tests(commande_reelle).
