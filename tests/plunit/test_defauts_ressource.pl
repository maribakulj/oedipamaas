/*  TESTS DE SPÉCIFICATION de C14 (défaut de la ressource, `defaut_de_ressource(Id)`), écrits d'après
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 1 (invariant commun) et § 8, avec les décisions de l'orchestrateur du 15/12 (clés
    en double à textes contradictoires RETENUES ; seuls les doublons à texte identique sont écartés et listés ; le lecteur refuse des
    octets après l'objet JSON d'une ligne et un code de langue hors de l'énumération du schéma ; une entrée qui a des textes txt/ et kw/ dans
    la même langue ne retient que les txt/ ; compiler_avec_voisins/3 sans fichier de défauts lève une erreur sauf si l'index déclare
    sans_registre ; --sans-registre est refusé si la base contient le fichier de défauts ; un index sans_registre devient périmé si le fichier
    de défauts apparaît ensuite). Les attendus viennent de cette spécification et du schéma du registre
    (/home/user/donnees/registre_ressources/schema.json), jamais du code testé ni de ses sorties. Le test_defauts_ressource_dev.pl de
    l'implémenteur n'est pas repris.

    LA PROPRIÉTÉ (§ 1, § 8). Une compilation `compilee` pour une ligne (notation, langue) désignée par le registre devient `partielle`, avec
    une raison defaut_de_ressource(Id) par entrée ; aucune autre ligne ne change (ni la jumelle d'une autre langue, ni une sœur, même quand
    C8 et C9 sont en jeu) ; aucune requête ne change ; une ligne déjà non `compilee` est inchangée ; jamais de transition vers `compilee`.

    GROUPES.
      c14_lecteur            le programme outils/requetes/defauts_ressource.pl (un processus swipl par appel) sur des registres synthétiques
                             construits ici : cas valides, chaque cas d'erreur, catégories exclues, doublons, mots clés, déterminisme,
                             permutation, empreinte du registre. Un MODÈLE écrit ici d'après la spécification (modele_*) décide, pour
                             tout registre, de ce qui doit être retenu / écarté / exclu : le test compare le fichier produit à ce modèle.
      c14_lecteur_reel       le même modèle sur le registre réel (registre.jsonl, lecture seule) ; sauté, avec un message, s'il manque.
      c14_regle              fidelite:corriger_defauts/2 sur des compilations construites (mini-base : un module iconclass factice pour C8).
      c14_proprietes         générateur à graine (OEDIPAMAAS_GRAINE, défaut 20261215, écrite sur la sortie d'erreur) : invariants et
                             propriétés métamorphiques (ajout d'une entrée, permutation du registre, non-désignation).
      c14_sans_registre      corriger_defauts/2 sans registre chargé : erreur explicite (aucun repli).
      c14_compiler_tout      (demande OEDIPAMAAS_BASE) compiler_tout.pl sur une copie de la base : erreur sans fichier de défauts, option
                             --sans-registre, empreinte, péremption ; sauté, avec un message, sans base.
      c14_base_registre      (demande OEDIPAMAAS_BASE et le registre réel : OEDIPAMAAS_REGISTRE, ou le registre par défaut si la base a un
                             defauts_ressource.pl) les lignes désignées calculées avec et sans registre (la liste vient du registre).
      c14_index_complet      (demande OEDIPAMAAS_INDEX_C14 et OEDIPAMAAS_INDEX_SANS_C14 : deux requetes_index.pl compilés avec et sans
                             registre) l'invariant sur toutes les lignes de l'index.
    La partie sans base dure quelques secondes (budget : 30 s).  */
:- use_module('../../oedipamaas/socle/fidelite').
:- use_module('../../oedipamaas/socle/arbre', []).
:- use_module('../../oedipamaas/socle/empreinte_code', [controler_chaine/3, controler_produit/4, sha256_fichier/2]).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(error)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% la mini-base de C8 : un module iconclass factice (parents et enfants), sans libellés (les libellés non synonymes par défaut)
:- dynamic iconclass:enfant/3, iconclass:n/1, iconclass:libelle/3, iconclass:mot_cle/3, libelles_lus:partie/7.
% S1 : les clés PROPRES d'une ligne viennent de son seul libellé (nom de la notation, premier segment, variantes, mots clés de sa langue). Ici
% chaque libellé est vide (une phrase sans mot) : les clés propres d'une ligne sont donc celles du nom de la notation (« HELEN » pour
% 95B(HELEN)), et rien d'autre ; l'oracle de S1 du test le sait (nom_notation/2).
mini_libelles :-
    forall(( member(N, ['95B(HELEN)', '95B(INO)', '95B(PHAEDRA)', '95B(BOTH)', '98B(AUGUSTUS)9', '11A1', '11A2', '11A3', '22B1', '22B2', '33C', '44C']),
             member(L, [en, fr]) ),
           assertz(libelles_lus:partie(N, L, 1, gabarit, net, [], [phrase([])]))).
:- initialization(mini_libelles).
mini_base :-
    forall(member(P-Es, ['11A'-['11A1', '11A2', '11A3'], '22B'-['22B1', '22B2']]),
           ( assertz(iconclass:n(P)),
             forall(member(E, Es), ( assertz(iconclass:enfant(P, E, x)), assertz(iconclass:n(E)) )) )).
:- mini_base.

% ================================================================================================================================
% Utilitaires
% ================================================================================================================================

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
programme(Rel, P) :- racine(R), directory_file_path(R, Rel, P).

graine(S) :- ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20261215 ).
:- initialization(( graine(S), format(user_error, "test_defauts_ressource : graine ~d (OEDIPAMAAS_GRAINE)~n", [S]) )).

nouveau_dossier(D) :- tmp_file(c14, D), make_directory(D).

% lance un processus ; rend le code de sortie (exit(N) -> N), la sortie standard et la sortie d'erreur
lancer(Prog, Args, Cwd, Exit, Out, Err) :-
    setup_call_cleanup(
        process_create(path(swipl), [Prog|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(Cwd), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

generer(Registre, Base, Args, Exit, Err) :-
    programme('outils/requetes/defauts_ressource.pl', Prog), racine(R),
    lancer(Prog, [Registre, Base|Args], R, Exit, _, Err).

lancer_goal(Fichier, Goal, Cwd, Exit, Out, Err) :-
    setup_call_cleanup(
        process_create(path(swipl), ['-q', '-g', Goal, Fichier],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(Cwd), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ), ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

fichier_defauts(Base, F) :- directory_file_path(Base, 'defauts_ressource.pl', F).

lire_termes(F, Ts) :- read_file_to_terms(F, Ts, [encoding(utf8)]).

% ---- construction de registres synthétiques --------------------------------------------------------------------------------

fichier_txt(L, F) :- format(atom(F), "ressources/iconclass/txt/~w/txt_~w_9.txt", [L, L]).
fichier_kw(L, F) :- format(atom(F), "ressources/iconclass/kw/~w/kw_~w_9.txt", [L, L]).
fichier_autre(L, F) :- format(atom(F), "ressources/iconclass/autre/~w/x_~w.txt", [L, L]).

% t(Langue, Notation, Texte, Fichier, Role)
texte_dict(t(L, N, Tx, F, R), _{langue: L, notation: N, texte: Tx, fichier: F, ligne: 1, role: R}).

entree_dict(Id, N, Langues, Cat, Textes, D) :-
    maplist(texte_dict, Textes, Ts),
    D = _{id: Id, notation: N, langues: Langues, categorie: Cat, textes_originaux: Ts, constat: "synthétique"}.

% une entrée simple : un seul texte défectueux dans le libellé de la langue
simple(Id, N, L, Cat, D) :-
    fichier_txt(L, F), entree_dict(Id, N, [L], Cat, [t(L, N, 'texte défectueux', F, concerne), t(L, N, 'un contexte', F, contexte)], D).

ligne_json(D, S) :- with_output_to(string(S), json_write_dict(current_output, D, [width(0)])).

ecrire_lignes(F, Lignes) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(member(L, Lignes), format(O, "~s~n", [L])), close(O)).

% un dossier de registre : registre.jsonl et VERSION (si Version \== aucune) ; rend le chemin du registre
registre_dossier(Entrees, Version, Dossier, Reg) :-
    nouveau_dossier(Dossier),
    directory_file_path(Dossier, 'registre.jsonl', Reg),
    maplist(ligne_json, Entrees, Ls), ecrire_lignes(Reg, Ls),
    (   Version == aucune -> true
    ;   directory_file_path(Dossier, 'VERSION', V), setup_call_cleanup(open(V, write, O), format(O, "~w~n", [Version]), close(O)) ).

generer_entrees(Entrees, Base, Faits, Ecartes, Ts) :-
    registre_dossier(Entrees, '0.0.1', _, Reg), nouveau_dossier(Base),
    generer(Reg, Base, [], Exit, Err), ( Exit == 0 -> true ; throw(generation_en_erreur(Exit, Err)) ),
    fichier_defauts(Base, F), lire_termes(F, Ts),
    findall(N-L-I-C, member(defaut_ressource(N, L, I, C), Ts), Fs0), sort(Fs0, Faits),
    findall(I-N-L-M, member(defaut_ecarte(I, N, L, M), Ts), Es0), sort(Es0, Ecartes).

% ================================================================================================================================
% Le MODÈLE de la spécification (§ 8, « Entrée », et les décisions du 15/12). Il ne lit rien du code testé.
%   retenues : erreur_confirmee, erreur_de_langue, erreur_de_traduction ; les autres catégories sont exclues et comptées ;
%   pour chaque langue de `langues` : les textes de rôle « concerne », de cette langue et de la notation de l'entrée ; ceux du dossier txt/ sont
%   les libellés, ceux de kw/ des mots clés ; s'il y a des txt/ (même avec des kw/), seuls les txt/ comptent ; un seul libellé (ou plusieurs
%   textes différents : clé en double à textes contradictoires) -> retenue ; plusieurs textes identiques -> écartée (doublon_identique) ;
%   seulement des kw/ -> mot_cle_seulement ; aucun texte -> texte_absent ; un fichier ni txt/ ni kw/ -> fichier_inconnu.
% ================================================================================================================================

etablie(erreur_confirmee).
etablie(erreur_de_langue).
etablie(erreur_de_traduction).

en_atome(X, A) :- text_to_string(X, S), atom_string(A, S).

nature_fichier(F, N) :-
    text_to_string(F, S),
    (   sub_string(S, _, _, _, "/txt/") -> N = libelle
    ;   sub_string(S, _, _, _, "/kw/") -> N = mot_cle
    ;   N = inconnu ).

% modele_entree(+Dict, -Resultats) : retenu(N, L, Id, Cat) | ecarte(Id, N, L, Motif) | exclu(Cat)
modele_entree(E, [exclu(Cat)]) :-
    en_atome(E.categorie, Cat), \+ etablie(Cat), !.
modele_entree(E, Rs) :-
    en_atome(E.categorie, Cat), en_atome(E.id, Id), en_atome(E.notation, N),
    findall(R, ( member(LS, E.langues), en_atome(LS, L), modele_langue(E, Id, N, L, Cat, R) ), Rs).

modele_langue(E, Id, N, L, Cat, R) :-
    findall(Nat-Tx, ( member(T, E.textes_originaux), en_atome(T.role, concerne), en_atome(T.langue, L), en_atome(T.notation, N),
                      nature_fichier(T.fichier, Nat), text_to_string(T.texte, Tx) ), Ts),
    findall(Tx, member(libelle-Tx, Ts), Libelles),
    (   Ts == [] -> R = ecarte(Id, N, L, texte_absent)
    ;   Libelles \== []
    ->  sort(Libelles, Distincts),
        (   Libelles = [_] -> R = retenu(N, L, Id, Cat)
        ;   Distincts = [_] -> R = ecarte(Id, N, L, doublon_identique)
        ;   R = retenu(N, L, Id, Cat) )
    ;   memberchk(mot_cle-_, Ts), \+ memberchk(inconnu-_, Ts) -> R = ecarte(Id, N, L, mot_cle_seulement)
    ;   R = ecarte(Id, N, L, fichier_inconnu) ).

% modele(+Entrees, -Retenus, -Ecartes, -Exclus) : Retenus N-L-Id-Cat triés, Ecartes Id-N-L-Motif triés, Exclus [Cat-Nombre]
modele(Entrees, Retenus, Ecartes, Exclus) :-
    findall(R, ( member(E, Entrees), modele_entree(E, Rs), member(R, Rs) ), Tous),
    findall(N-L-I-C, member(retenu(N, L, I, C), Tous), Rs0), sort(Rs0, Retenus),
    findall(I-N-L-M, member(ecarte(I, N, L, M), Tous), Es0), sort(Es0, Ecartes),
    findall(C, member(exclu(C), Tous), Cs0), msort(Cs0, Cs1), clumped(Cs1, Exclus).

% ================================================================================================================================
% Le lecteur : cas valides
% ================================================================================================================================

:- begin_tests(c14_lecteur).

test(trois_categories_retenues_pour_les_langues_du_libelle) :-
    fichier_txt(fr, Ffr), fichier_txt(de, Fde), fichier_txt(en, Fen),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'x', Ffr, concerne), t(en, 'T1', 'y', Fen, reference)], E1),
    entree_dict('RES-0002', 'T2', [fr, de], erreur_de_langue, [t(fr, 'T2', 'a', Ffr, concerne), t(de, 'T2', 'b', Fde, concerne)], E2),
    entree_dict('RES-0003', 'T3', [en], erreur_de_traduction, [t(en, 'T3', 'c', Fen, concerne)], E3),
    generer_entrees([E1, E2, E3], _, Faits, Ecartes, _),
    assertion(Faits == [ 'T1'-fr-'RES-0001'-erreur_confirmee,
                         'T2'-de-'RES-0002'-erreur_de_langue,
                         'T2'-fr-'RES-0002'-erreur_de_langue,
                         'T3'-en-'RES-0003'-erreur_de_traduction ]),
    assertion(Ecartes == []).

test(cas_limite_une_seule_entree_sans_retour_a_la_ligne_final) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), ligne_json(E, S),
    nouveau_dossier(Dir), directory_file_path(Dir, 'registre.jsonl', Reg),
    setup_call_cleanup(open(Reg, write, O, [encoding(utf8)]), format(O, "~s", [S]), close(O)),
    nouveau_dossier(Base), generer(Reg, Base, ['--version=1.2.3'], Exit, Err),
    assertion(Exit == 0), assertion(Err \== ""),
    fichier_defauts(Base, F), lire_termes(F, Ts),
    assertion(memberchk(defaut_ressource('T1', fr, 'RES-0001', erreur_confirmee), Ts)),
    assertion(memberchk(version_registre('1.2.3', _), Ts)).

test(cas_limite_notation_et_texte_a_caracteres_speciaux) :-
    fichier_txt(fr, F),
    N = 'Z(a \'b\' \\ "c" & é, 1)',
    entree_dict('RES-0001', N, [fr], erreur_confirmee, [t(fr, N, 'é\'"\\ ü', F, concerne)], E),
    generer_entrees([E], _, Faits, _, _),
    assertion(Faits == [N-fr-'RES-0001'-erreur_confirmee]).

test(plusieurs_entrees_sur_la_meme_ligne_sont_toutes_retenues) :-
    simple('RES-0002', 'T1', fr, erreur_confirmee, A), simple('RES-0001', 'T1', fr, erreur_de_traduction, B),
    generer_entrees([A, B], _, Faits, _, _),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_de_traduction, 'T1'-fr-'RES-0002'-erreur_confirmee]).

test(les_champs_inconnus_sont_tolerees_et_l_ordre_des_champs_est_sans_effet) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E0), E = E0.put(_{extra: [1, 2], autre: _{a: "b"}}),
    generer_entrees([E], _, Faits, _, _),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_confirmee]).

:- end_tests(c14_lecteur).

% ================================================================================================================================
% Le lecteur : exclusions, doublons, mots clés
% ================================================================================================================================

:- begin_tests(c14_lecteur_decisions).

test(les_categories_non_etablies_sont_exclues_et_comptees) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E1),
    simple('RES-0002', 'T2', fr, anomalie_suspectee, E2),
    simple('RES-0003', 'T3', fr, ambiguite_du_referentiel, E3),
    simple('RES-0004', 'T4', fr, divergence_semantique, E4),
    simple('RES-0005', 'T5', fr, anomalie_suspectee, E5),
    generer_entrees([E1, E2, E3, E4, E5], _, Faits, Ecartes, Ts),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_confirmee]),
    assertion(Ecartes == []),                                  % exclues : ni retenues ni listées comme écartées
    memberchk(bilan_registre(bilan(NE, NR, Ex, _)), Ts),
    assertion(NE == 5), assertion(NR == 1),
    msort(Ex, ExTrie), assertion(ExTrie == [ambiguite_du_referentiel-1, anomalie_suspectee-2, divergence_semantique-1]).

test(un_doublon_a_texte_identique_est_ecarte_et_liste) :-
    fichier_txt(fr, F),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'même', F, concerne), t(fr, 'T1', 'même', F, concerne)], E),
    simple('RES-0002', 'T2', fr, erreur_confirmee, E2),
    generer_entrees([E, E2], _, Faits, Ecartes, _),
    assertion(Faits == ['T2'-fr-'RES-0002'-erreur_confirmee]),
    assertion(Ecartes == ['RES-0001'-'T1'-fr-doublon_identique]).

test(un_doublon_a_textes_contradictoires_est_retenu) :-
    fichier_txt(fr, F),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'un', F, concerne), t(fr, 'T1', 'deux', F, concerne)], E),
    generer_entrees([E], _, Faits, Ecartes, _),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_confirmee]),
    assertion(Ecartes == []).

test(un_mot_cle_seul_est_ecarte_et_liste) :-
    fichier_kw(fr, Fk),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'mot', Fk, concerne)], E),
    simple('RES-0002', 'T2', fr, erreur_confirmee, E2),
    generer_entrees([E, E2], _, Faits, Ecartes, _),
    assertion(Faits == ['T2'-fr-'RES-0002'-erreur_confirmee]),
    assertion(Ecartes == ['RES-0001'-'T1'-fr-mot_cle_seulement]).

test(avec_des_txt_et_des_kw_dans_la_meme_langue_seuls_les_txt_comptent) :-
    fichier_txt(fr, Ft), fichier_kw(fr, Fk),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'libellé', Ft, concerne), t(fr, 'T1', 'mot', Fk, concerne)], E),
    generer_entrees([E], _, Faits, Ecartes, _),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_confirmee]),
    assertion(Ecartes == []).

test(avec_deux_txt_identiques_et_un_kw_le_doublon_identique_reste_ecarte) :-
    fichier_txt(fr, Ft), fichier_kw(fr, Fk),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee,
                [t(fr, 'T1', 'l', Ft, concerne), t(fr, 'T1', 'l', Ft, concerne), t(fr, 'T1', 'mot', Fk, concerne)], E),
    simple('RES-0002', 'T2', fr, erreur_confirmee, E2),
    generer_entrees([E, E2], _, Faits, Ecartes, _),
    assertion(Faits == ['T2'-fr-'RES-0002'-erreur_confirmee]), assertion(Ecartes == ['RES-0001'-'T1'-fr-doublon_identique]).

test(un_texte_absent_est_ecarte_et_liste) :-
    % le seul texte de la langue est une référence, ou une autre notation, ou une autre langue : il ne désigne pas la ligne
    fichier_txt(fr, F), fichier_txt(en, Fe),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'ref', F, reference), t(fr, 'T1', 'ctx', F, contexte)], E1),
    entree_dict('RES-0002', 'T2', [fr], erreur_confirmee, [t(fr, 'AUTRE', 'x', F, concerne)], E2),
    entree_dict('RES-0003', 'T3', [fr], erreur_confirmee, [t(en, 'T3', 'x', Fe, concerne)], E3),
    simple('RES-0004', 'T4', fr, erreur_confirmee, E4),
    generer_entrees([E1, E2, E3, E4], _, Faits, Ecartes, _),
    assertion(Faits == ['T4'-fr-'RES-0004'-erreur_confirmee]),
    assertion(Ecartes == [ 'RES-0001'-'T1'-fr-texte_absent, 'RES-0002'-'T2'-fr-texte_absent, 'RES-0003'-'T3'-fr-texte_absent ]).

test(un_fichier_ni_txt_ni_kw_est_ecarte_et_liste) :-
    fichier_autre(fr, Fa),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'x', Fa, concerne)], E),
    simple('RES-0002', 'T2', fr, erreur_confirmee, E2),
    generer_entrees([E, E2], _, Faits, Ecartes, _),
    assertion(Faits == ['T2'-fr-'RES-0002'-erreur_confirmee]),
    assertion(Ecartes == ['RES-0001'-'T1'-fr-fichier_inconnu]).

test(la_decision_est_prise_par_langue_une_entree_peut_etre_retenue_et_ecartee) :-
    fichier_txt(fr, Ft), fichier_kw(en, Fk),
    entree_dict('RES-0001', 'T1', [fr, en], erreur_de_langue, [t(fr, 'T1', 'x', Ft, concerne), t(en, 'T1', 'mot', Fk, concerne)], E),
    generer_entrees([E], _, Faits, Ecartes, _),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_de_langue]),
    assertion(Ecartes == ['RES-0001'-'T1'-en-mot_cle_seulement]).

test(un_texte_defectueux_dans_une_langue_qui_n_est_pas_dans_langues_ne_designe_pas_cette_langue) :-
    fichier_txt(fr, Ff), fichier_txt(en, Fe),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'x', Ff, concerne), t(en, 'T1', 'y', Fe, concerne)], E),
    generer_entrees([E], _, Faits, _, _),
    assertion(Faits == ['T1'-fr-'RES-0001'-erreur_confirmee]).

:- end_tests(c14_lecteur_decisions).

% ================================================================================================================================
% Le lecteur : erreurs (aucun repli silencieux : code de sortie non nul, message, aucun fichier produit)
% ================================================================================================================================

% erreur(+Nom, -Lignes) : les lignes (chaînes) d'un registre qui doit être refusé ; une ligne valide sert de base
ligne_valide(S) :- simple('RES-0001', 'T1', fr, erreur_confirmee, E), ligne_json(E, S).
autre_valide(S) :- simple('RES-0002', 'T2', fr, erreur_confirmee, E), ligne_json(E, S).

sans_champ(Cle, S) :- simple('RES-0001', 'T1', fr, erreur_confirmee, E), del_dict(Cle, E, _, E1), autre_valide(V), ligne_json(E1, S0), S = [V, S0].
sans_champ_texte(Cle, Lignes) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), get_dict(textes_originaux, E, Ts0),
    maplist(sans_cle(Cle), Ts0, Ts), put_dict(textes_originaux, E, Ts, E1),
    ligne_json(E1, S), autre_valide(V), Lignes = [V, S].
sans_cle(Cle, T, T1) :- del_dict(Cle, T, _, T1).

erreur_registre(registre_vide, []).
erreur_registre(registre_de_lignes_blanches, ["", "   ", ""]).
erreur_registre(ligne_illisible_au_milieu, [A, "{\"id\": \"RES-0003\", ", B]) :- ligne_valide(A), autre_valide(B).
erreur_registre(ligne_illisible_pas_du_json, [A, "ceci n'est pas du JSON"]) :- ligne_valide(A).
erreur_registre(ligne_illisible_tronquee, [A, B1]) :- ligne_valide(A), autre_valide(B), sub_string(B, 0, 40, _, B1).
erreur_registre(octets_apres_l_objet, [A]) :- ligne_valide(A0), string_concat(A0, " x", A).
erreur_registre(deux_objets_sur_une_ligne, [A]) :- ligne_valide(A0), string_concat(A0, A0, A).
erreur_registre(ligne_qui_n_est_pas_un_objet, [A, "[1, 2]"]) :- ligne_valide(A).
erreur_registre(identifiant_en_double, [A, A2]) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E1), simple('RES-0001', 'T2', fr, erreur_confirmee, E2),
    ligne_json(E1, A), ligne_json(E2, A2).
erreur_registre(identifiant_en_double_identique, [A, A]) :- ligne_valide(A).
erreur_registre(Nom, Ls) :- member(C, [id, notation, langues, categorie, textes_originaux]), format(atom(Nom), "champ_manquant_~w", [C]), sans_champ(C, Ls).
erreur_registre(Nom, Ls) :- member(C, [langue, notation, texte, fichier, ligne, role]), format(atom(Nom), "champ_de_texte_manquant_~w", [C]), sans_champ_texte(C, Ls).
erreur_registre(langue_hors_de_l_enumeration, [A, B]) :-
    autre_valide(A), fichier_txt(fr, F),
    entree_dict('RES-0001', 'T1', [xx], erreur_confirmee, [t(xx, 'T1', 'x', F, concerne)], E), ligne_json(E, B).
erreur_registre(langue_de_l_entree_hors_de_l_enumeration_seule, [A, B]) :-
    autre_valide(A), fichier_txt(fr, F),
    entree_dict('RES-0001', 'T1', [fr, 'klingon'], erreur_confirmee, [t(fr, 'T1', 'x', F, concerne)], E), ligne_json(E, B).
erreur_registre(langue_d_un_texte_hors_de_l_enumeration, [A, B]) :-
    autre_valide(A), fichier_txt(fr, F),
    entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'x', F, concerne), t(zz, 'T1', 'y', F, reference)], E), ligne_json(E, B).
erreur_registre(aucun_defaut_etabli_que_des_categories_exclues, [A, B]) :-
    simple('RES-0001', 'T1', fr, anomalie_suspectee, E1), simple('RES-0002', 'T2', fr, divergence_semantique, E2),
    ligne_json(E1, A), ligne_json(E2, B).
erreur_registre(aucun_defaut_etabli_que_des_ecartes, [A]) :-
    fichier_kw(fr, Fk), entree_dict('RES-0001', 'T1', [fr], erreur_confirmee, [t(fr, 'T1', 'mot', Fk, concerne)], E), ligne_json(E, A).

:- begin_tests(c14_lecteur_erreurs).

test(chaque_registre_invalide_est_une_erreur_sans_fichier_produit, [forall(erreur_registre(Nom, Lignes))]) :-
    nouveau_dossier(Dir), directory_file_path(Dir, 'registre.jsonl', Reg), ecrire_lignes(Reg, Lignes),
    directory_file_path(Dir, 'VERSION', V), setup_call_cleanup(open(V, write, O), format(O, "0.0.1~n", []), close(O)),
    nouveau_dossier(Base), generer(Reg, Base, [], Exit, Err),
    fichier_defauts(Base, F),
    (   Exit \== 0, Err \== "", \+ exists_file(F) -> true
    ;   ( exists_file(F) -> Ex = oui ; Ex = non ),
        format(user_error, "cas ~w : sortie ~w, fichier produit ~w, erreur ~s~n", [Nom, Exit, Ex, Err]), fail ).

test(un_registre_valide_de_la_meme_famille_est_accepte_temoin_des_cas_d_erreur) :-
    ligne_valide(A), autre_valide(B), nouveau_dossier(Dir),
    directory_file_path(Dir, 'registre.jsonl', Reg), ecrire_lignes(Reg, [A, B]),
    nouveau_dossier(Base), generer(Reg, Base, ['--version=0.0.1'], Exit, _), assertion(Exit == 0).

test(un_registre_inexistant_est_une_erreur) :-
    nouveau_dossier(Base), nouveau_dossier(Dir), directory_file_path(Dir, 'absent.jsonl', Reg),
    generer(Reg, Base, ['--version=0.0.1'], Exit, Err), assertion(Exit \== 0), assertion(Err \== ""),
    ( fichier_defauts(Base, FD), assertion(\+ exists_file(FD)) ).

test(une_base_inexistante_est_une_erreur) :-
    ligne_valide(A), nouveau_dossier(Dir), directory_file_path(Dir, 'registre.jsonl', Reg), ecrire_lignes(Reg, [A]),
    directory_file_path(Dir, 'base_absente', Base),
    generer(Reg, Base, ['--version=0.0.1'], Exit, Err), assertion(Exit \== 0), assertion(Err \== "").

test(sans_version_ni_fichier_VERSION_est_une_erreur) :-
    ligne_valide(A), nouveau_dossier(Dir), directory_file_path(Dir, 'registre.jsonl', Reg), ecrire_lignes(Reg, [A]),
    nouveau_dossier(Base), generer(Reg, Base, [], Exit, Err),
    assertion(Exit \== 0), assertion(Err \== ""), ( fichier_defauts(Base, FD), assertion(\+ exists_file(FD)) ).

test(le_registre_n_est_jamais_modifie) :-
    ligne_valide(A), nouveau_dossier(Dir), directory_file_path(Dir, 'registre.jsonl', Reg), ecrire_lignes(Reg, [A]),
    sha256_fichier(Reg, H0), nouveau_dossier(Base), generer(Reg, Base, ['--version=0.0.1'], 0, _),
    sha256_fichier(Reg, H1), assertion(H0 == H1).

:- end_tests(c14_lecteur_erreurs).

% ================================================================================================================================
% Le lecteur : version, empreinte du registre, déterminisme, permutation
% ================================================================================================================================

sha_systeme(F, H) :-
    setup_call_cleanup(process_create(path(sha256sum), [F], [stdout(pipe(O))]), read_string(O, _, S), close(O)),
    split_string(S, " ", "", [H0|_]), atom_string(H, H0).

:- begin_tests(c14_lecteur_sortie).

test(la_version_vient_de_l_option_sinon_du_fichier_VERSION) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E),
    registre_dossier([E], '3.4.5', _, Reg), nouveau_dossier(B1), generer(Reg, B1, [], 0, _),
    fichier_defauts(B1, F1), lire_termes(F1, T1), assertion(memberchk(version_registre('3.4.5', _), T1)),
    nouveau_dossier(B2), generer(Reg, B2, ['--version=9.9.9'], 0, _),
    fichier_defauts(B2, F2), lire_termes(F2, T2), assertion(memberchk(version_registre('9.9.9', _), T2)).

test(l_empreinte_du_registre_est_le_sha256_de_ses_octets) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), simple('RES-0002', 'T2', fr, erreur_de_langue, E2),
    registre_dossier([E, E2], '0.0.1', _, Reg), nouveau_dossier(B), generer(Reg, B, [], 0, _),
    fichier_defauts(B, F), lire_termes(F, Ts), memberchk(version_registre(_, Sha), Ts),
    sha_systeme(Reg, H), assertion(atom_string(Sha, _)), assertion(Sha == H).

test(deux_executions_donnent_le_meme_fichier_octet_pour_octet_sans_date) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), simple('RES-0002', 'T2', en, erreur_de_langue, E2),
    registre_dossier([E, E2], '0.0.1', _, Reg), nouveau_dossier(B1), nouveau_dossier(B2),
    generer(Reg, B1, [], 0, _), sleep(1.1), generer(Reg, B2, [], 0, _),
    fichier_defauts(B1, F1), fichier_defauts(B2, F2), read_file_to_string(F1, S1, []), read_file_to_string(F2, S2, []),
    assertion(S1 == S2).

test(les_faits_sont_tries_et_independants_de_l_ordre_du_registre) :-
    findall(E, ( between(1, 6, I), format(atom(Id), "RES-~|~`0t~d~4+", [I]), atom_concat('T', I, N),
                 simple(Id, N, fr, erreur_confirmee, E) ), Es0),
    simple('RES-0007', 'T1', en, erreur_de_traduction, E7), simple('RES-0008', 'T1', fr, erreur_de_langue, E8),
    append(Es0, [E7, E8], Es),
    reverse(Es, Inv), rotation(3, Es, Rot),
    generer_entrees(Es, _, Faits1, Ec1, Ts1), generer_entrees(Inv, _, Faits2, Ec2, Ts2), generer_entrees(Rot, _, Faits3, Ec3, _),
    assertion(Faits1 == Faits2), assertion(Faits1 == Faits3), assertion(Ec1 == Ec2), assertion(Ec1 == Ec3),
    % l'ordre du fichier lui-même : les faits sont écrits triés (ordre standard sur notation, langue, identifiant, catégorie)
    findall(N-L-I-C, member(defaut_ressource(N, L, I, C), Ts1), EnFichier1), assertion(EnFichier1 == Faits1),
    findall(N-L-I-C, member(defaut_ressource(N, L, I, C), Ts2), EnFichier2), assertion(EnFichier2 == Faits1).

rotation(K, L, R) :- length(P, K), append(P, S, L), append(S, P, R).

test(le_fichier_produit_se_charge_sans_aucun_message_avec_ou_sans_entree_ecartee) :-
    % un fichier produit ne doit émettre ni erreur ni avertissement au chargement (ici : aucune entrée écartée, puis une)
    simple('RES-0001', 'T1', fr, erreur_confirmee, E),
    fichier_txt(fr, F), entree_dict('RES-0002', 'T2', [fr], erreur_confirmee, [t(fr, 'T2', 'm', F, concerne), t(fr, 'T2', 'm', F, concerne)], Ed),
    forall(member(Es, [[E], [E, Ed]]),
           (   generer_entrees(Es, B, _, _, _), fichier_defauts(B, Fd), racine(R),
               lancer_goal(Fd, "halt", R, Exit, _, Err),
               assertion(Exit == 0),
               (   Err == "" -> true ; format(user_error, "chargement de ~w : ~s", [Fd, Err]), fail ) )).

test(le_fichier_produit_se_charge_comme_un_module_defauts_ressource) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), generer_entrees([E], B, _, _, Ts),
    fichier_defauts(B, F), assertion(memberchk((:- module(defauts_ressource, _)), Ts)),
    assertion(exists_file(F)),
    assertion(memberchk(bilan_registre(_), Ts)).

:- end_tests(c14_lecteur_sortie).

% ================================================================================================================================
% Le lecteur : propriété générale, générateur à graine (le fichier produit égale le modèle de la spécification)
% ================================================================================================================================

notations_pool(['11A1', '11A2', '11A3', '22B1', '22B2', '33C', 'Z(a b)', '95B(HERO & LEANDER)']).

% un registre aléatoire ; Id commence à Depart
entrees_aleatoires(Depart, Nombre, Es) :-
    notations_pool(Pool),
    findall(E, ( between(1, Nombre, K), I is Depart + K - 1, entree_aleatoire(I, Pool, E) ), Es).

entree_aleatoire(I, Pool, E) :-
    format(atom(Id), "RES-~|~`0t~d~4+", [I]),
    random_member(N, Pool),
    random_member(Cat, [erreur_confirmee, erreur_confirmee, erreur_de_langue, erreur_de_traduction, anomalie_suspectee,
                        ambiguite_du_referentiel, divergence_semantique]),
    random_member(Ls, [[fr], [fr], [en], [fr, en], [fr, de], [en, de, fr]]),
    findall(T, ( member(L, Ls), motif_texte(L, N, T0), member(T, T0) ), Ts1),
    findall(T, ( member(L, [fr, en, de]), random(X), X < 0.5, motif_distracteur(L, N, T) ), Ts2),
    append(Ts1, Ts2, Ts), entree_dict(Id, N, Ls, Cat, Ts, E).

% les textes « concerne » d'une langue, selon un motif
motif_texte(L, N, Ts) :-
    fichier_txt(L, Ft), fichier_kw(L, Fk), fichier_autre(L, Fa),
    random_member(M, [aucun, un_txt, un_txt, un_txt, un_kw, doublon_identique, doublon_contradictoire, autre_notation, reference_seule,
                      fichier_inconnu, txt_et_kw]),
    (   M == aucun -> Ts = []
    ;   M == un_txt -> Ts = [t(L, N, 'texte un', Ft, concerne)]
    ;   M == un_kw -> Ts = [t(L, N, 'mot', Fk, concerne)]
    ;   M == doublon_identique -> Ts = [t(L, N, 'même', Ft, concerne), t(L, N, 'même', Ft, concerne)]
    ;   M == doublon_contradictoire -> Ts = [t(L, N, 'a', Ft, concerne), t(L, N, 'b', Ft, concerne)]
    ;   M == autre_notation -> Ts = [t(L, 'AUTRE', 'x', Ft, concerne)]
    ;   M == reference_seule -> Ts = [t(L, N, 'x', Ft, reference)]
    ;   M == fichier_inconnu -> Ts = [t(L, N, 'x', Fa, concerne)]
    ;   Ts = [t(L, N, 'libellé', Ft, concerne), t(L, N, 'mot', Fk, concerne)] ).

motif_distracteur(L, N, t(L, N, 'appui', F, Role)) :- fichier_txt(L, F), random_member(Role, [reference, contexte]).

repetitions(R) :- ( getenv('OEDIPAMAAS_REPETITIONS', A), atom_number(A, R0), integer(R0), R0 > 0 -> R = R0 ; R = 25 ).

:- begin_tests(c14_lecteur_proprietes).

test(le_fichier_produit_egale_le_modele_sur_des_registres_aleatoires) :-
    graine(G), set_random(seed(G)), repetitions(R),
    forall(between(1, R, _),
           (   Nb is 1 + random(7), entrees_aleatoires(1, Nb, Es0),
               random_permutation(Es0, Es),
               modele(Es, Retenus, Ecartes, _),
               registre_dossier(Es, '0.0.1', _, Reg), nouveau_dossier(Base), generer(Reg, Base, [], Exit, Err),
               (   Retenus == []
               ->  (   fichier_defauts(Base, FD), Exit \== 0, \+ exists_file(FD) -> true
                   ;   format(user_error, "registre sans défaut établi accepté (graine ~d) : ~w~n", [G, Es]), fail )
               ;   Exit == 0, fichier_defauts(Base, F), lire_termes(F, Ts),
                   findall(N-L-I-C, member(defaut_ressource(N, L, I, C), Ts), F0), sort(F0, Faits),
                   findall(I-N-L-M, member(defaut_ecarte(I, N, L, M), Ts), E0), sort(E0, Ec),
                   (   Faits == Retenus, Ec == Ecartes -> true
                   ;   format(user_error, "écart au modèle (graine ~d) :~n  attendu ~q ~q~n  obtenu  ~q ~q~n  registre ~q~n  erreur ~s~n",
                              [G, Retenus, Ecartes, Faits, Ec, Es, Err]), fail )
               ) )).

:- end_tests(c14_lecteur_proprietes).

% ================================================================================================================================
% Le registre réel (lecture seule)
% ================================================================================================================================

registre_reel(P) :-
    (   getenv('OEDIPAMAAS_REGISTRE', P0), P0 \== '' -> P = P0
    ;   P = '/home/user/donnees/registre_ressources/registre.jsonl' ),
    exists_file(P).

:- (   registre_reel(_) -> true
   ;   format(user_error, "SAUTÉ (groupe c14_lecteur_reel) : le registre réel n'existe pas (OEDIPAMAAS_REGISTRE ou /home/user/donnees/registre_ressources/registre.jsonl)~n", []) ).

lire_registre_dicts(P, Es) :-
    setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_dicts(S, Es), close(S)).
lire_dicts(S, Es) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Es = []
    ;   split_string(L, "", " \t\r", [T]),
        (   T == "" -> lire_dicts(S, Es)
        ;   open_string(T, SL), json_read_dict(SL, E, []), close(SL), Es = [E|Es1], lire_dicts(S, Es1) ) ).

:- begin_tests(c14_lecteur_reel, [condition(registre_reel(_))]).

test(le_registre_reel_donne_ce_que_dit_le_modele_et_les_comptes_de_la_specification) :-
    registre_reel(P), lire_registre_dicts(P, Es), modele(Es, Retenus, Ecartes, Exclus),
    file_directory_name(P, Dir), nouveau_dossier(Base), generer(P, Base, [], Exit, Err),
    assertion(Exit == 0), ( Exit == 0 -> true ; format(user_error, "~s", [Err]) ),
    fichier_defauts(Base, F), lire_termes(F, Ts),
    findall(N-L-I-C, member(defaut_ressource(N, L, I, C), Ts), F0), sort(F0, Faits),
    findall(I-N-L-M, member(defaut_ecarte(I, N, L, M), Ts), E0), sort(E0, Ec),
    assertion(Faits == Retenus), assertion(Ec == Ecartes),
    % les comptes de la spécification (§ 8, version 1.1.0 ; décisions du 15/12, ajout du 26/12) : 157 entrées, 17 + 3 + 1 exclues,
    % 135 retenues (fr 133, de 1, en 1), 2 écartées : RES-0121 et RES-0122 (doublons à texte identique)
    length(Es, NE), assertion(NE == 157),
    assertion(Exclus == [ambiguite_du_referentiel-3, anomalie_suspectee-17, divergence_semantique-1]),
    length(Faits, NR), assertion(NR == 135),
    aggregate_all(count, member(_-fr-_-_, Faits), NFr), assertion(NFr == 133),
    aggregate_all(count, member(_-de-_-_, Faits), NDe), assertion(NDe == 1),
    aggregate_all(count, member(_-en-_-_, Faits), NEn), assertion(NEn == 1),
    assertion(Ecartes == ['RES-0121'-'49G359'-fr-doublon_identique, 'RES-0122'-'49G359(...)'-fr-doublon_identique]),
    % ce que RES-0119, RES-0120, RES-0125 désignent
    assertion(memberchk('25G3(ORANGE-TREE)'-fr-'RES-0119'-erreur_confirmee, Faits)),
    assertion(memberchk('48A7211'-fr-'RES-0120'-erreur_confirmee, Faits)),
    assertion(memberchk('83(SHAKESPEARE, Othello, Act 4, scene 1)'-en-'RES-0125'-erreur_confirmee, Faits)),
    % la famille F-PROETUS-PROTEE-FR (1.1.0) : « Protée » pour Proetus, erreur de traduction en fr
    assertion(memberchk('94S21'-fr-'RES-0155'-erreur_de_traduction, Faits)),
    assertion(memberchk('95A(MELAMPUS)53'-fr-'RES-0157'-erreur_de_traduction, Faits)),
    memberchk(bilan_registre(bilan(BE, BR, _, _)), Ts), assertion(BE == 157), assertion(BR == 135),
    assertion(atom(Dir)).

test(le_registre_reel_deux_executions_donnent_le_meme_fichier) :-
    registre_reel(P), nouveau_dossier(B1), nouveau_dossier(B2),
    generer(P, B1, [], 0, _), generer(P, B2, [], 0, _),
    fichier_defauts(B1, F1), fichier_defauts(B2, F2), read_file_to_string(F1, S1, []), read_file_to_string(F2, S2, []),
    assertion(S1 == S2).

test(les_anomalies_suspectees_du_registre_reel_ne_designent_aucune_ligne) :-
    registre_reel(P), lire_registre_dicts(P, Es),
    findall(N-L, ( member(E, Es), en_atome(E.categorie, Cat), \+ etablie(Cat), en_atome(E.notation, N), member(LS, E.langues), en_atome(LS, L) ), Exclues0),
    sort(Exclues0, Exclues),
    findall(N-L, ( member(E, Es), en_atome(E.categorie, Cat), etablie(Cat), en_atome(E.notation, N), member(LS, E.langues), en_atome(LS, L) ), Etablies0),
    sort(Etablies0, Etablies),
    nouveau_dossier(Base), generer(P, Base, [], 0, _), fichier_defauts(Base, F), lire_termes(F, Ts),
    findall(N-L, member(defaut_ressource(N, L, _, _), Ts), Designees0), sort(Designees0, Designees),
    % une ligne désignée seulement par une catégorie exclue n'est pas désignée (95B(THEONOE) en et 95B(TYRO) en, par exemple)
    forall(( member(X, Exclues), \+ memberchk(X, Etablies) ), assertion(\+ memberchk(X, Designees))).

:- end_tests(c14_lecteur_reel).

% ================================================================================================================================
% La règle : fidelite:corriger_defauts/2 sur des compilations construites
% ================================================================================================================================

% une compilation construite : compilation(N, L, Type, Suffisante, Necessaire, Statut, Raisons, Famille)
cmp(N, L, St, Rs, F, C) :- cmpt(N, L, scene, St, Rs, F, C).
% avec le type
cmpt(N, L, T, St, Rs, F, compilation(N, L, T, S, Ne, St, Rs, T-et)) :-
    (   memberchk(St, [compilee, partielle]) -> S = requete(N, F), Ne = requete(N, et([type(v(n), objet)]))
    ;   S = aucune, Ne = aucune ).
cmp(N, L, St, Rs, C) :- cmp(N, L, St, Rs, et([type(v(a), chat)]), C).

formule(1, et([type(v(a), chat)])).
formule(2, et([type(v(a), chien)])).
formule(3, ou([type(v(a), chat), type(v(a), chien)])).
formule(4, et([type(v(a), chat), type(v(b), os)])).

% le registre de la règle : (les notations sont celles de la mini-base : parents 11A et 22B)
registre_de_la_regle(Es) :-
    fichier_txt(fr, Ft), fichier_kw(fr, Fk), fichier_txt(en, Fe), fichier_txt(de, Fd),
    entree_dict('RES-7001', '11A1', [fr], erreur_confirmee, [t(fr, '11A1', 'x', Ft, concerne)], E1),
    entree_dict('RES-7002', '22B1', [en], erreur_de_traduction, [t(en, '22B1', 'x', Fe, concerne)], E2),
    entree_dict('RES-7003', '22B1', [en], erreur_confirmee, [t(en, '22B1', 'y', Fe, concerne)], E3),
    entree_dict('RES-7004', '22B2', [fr, de], erreur_de_langue, [t(fr, '22B2', 'x', Ft, concerne), t(de, '22B2', 'y', Fd, concerne)], E4),
    simple('RES-7005', '33C', fr, anomalie_suspectee, E5),
    simple('RES-7006', '33D', fr, divergence_semantique, E6),
    simple('RES-7007', '33E', fr, ambiguite_du_referentiel, E7),
    entree_dict('RES-7008', '44A', [fr], erreur_confirmee, [t(fr, '44A', 'mot', Fk, concerne)], E8),
    entree_dict('RES-7009', '44B', [fr], erreur_confirmee, [t(fr, '44B', 'm', Ft, concerne), t(fr, '44B', 'm', Ft, concerne)], E9),
    entree_dict('RES-7010', '44C', [fr], erreur_confirmee, [t(fr, '44C', 'a', Ft, concerne), t(fr, '44C', 'b', Ft, concerne)], E10),
    entree_dict('RES-7011', '44D', [fr], erreur_confirmee, [t(fr, '44D', 'ref', Ft, reference)], E11),
    entree_dict('RES-7012', '11A3', [fr], erreur_confirmee, [t(fr, '11A3', 'l', Ft, concerne), t(fr, '11A3', 'mot', Fk, concerne)], E12),
    Es = [E1, E2, E3, E4, E5, E6, E7, E8, E9, E10, E11, E12].

% (re)charge le fichier de défauts produit pour ces entrées dans le module defauts_ressource de ce processus (même chemin à chaque fois)
:- dynamic base_des_defauts/1.
charger_defauts(Entrees) :-
    (   base_des_defauts(B) -> true ; nouveau_dossier(B), assertz(base_des_defauts(B)) ),
    registre_dossier(Entrees, '0.0.1', _, Reg),
    generer(Reg, B, [], Exit, Err), ( Exit == 0 -> true ; throw(generation_en_erreur(Exit, Err)) ),
    fichier_defauts(B, F), fidelite:charger_registre_fichier(F).

preparer_regle :- registre_de_la_regle(Es), charger_defauts(Es).

pipeline(Cs0, Cs) :- corriger_voisinage(Cs0, Cs1), corriger_defauts(Cs1, Cs).

raisons_defaut(Rs, Ids) :- findall(I, member(defaut_de_ressource(I), Rs), Ids0), msort(Ids0, Ids).

:- begin_tests(c14_regle, [setup(preparer_regle)]).

test(une_compilee_designee_devient_partielle_avec_une_raison_et_rien_d_autre_ne_change) :-
    cmp('11A1', fr, compilee, [], C0), C0 = compilation(N, L, T, S, Ne, _, _, Fa),
    corriger_defauts([C0], [C1]),
    assertion(C1 = compilation(N, L, T, S, Ne, partielle, [defaut_de_ressource('RES-7001')], Fa)).

test(les_raisons_existantes_d_une_compilee_sont_conservees) :-
    cmp('11A1', fr, compilee, [note(x)], C0), corriger_defauts([C0], [compilation(_, _, _, _, _, St, Rs, _)]),
    assertion(St == partielle), assertion(msort(Rs, [defaut_de_ressource('RES-7001'), note(x)])).

test(une_raison_par_entree_pour_plusieurs_entrees_sur_la_meme_ligne) :-
    cmp('22B1', en, compilee, [], C0), corriger_defauts([C0], [compilation(_, _, _, _, _, St, Rs, _)]),
    assertion(St == partielle), raisons_defaut(Rs, Ids), assertion(Ids == ['RES-7002', 'RES-7003']),
    assertion(length(Rs, 2)).

test(une_entree_a_deux_langues_donne_une_raison_a_chaque_ligne_desinee) :-
    cmp('22B2', fr, compilee, [], C1), cmp('22B2', de, compilee, [], C2), cmp('22B2', en, compilee, [], C3),
    corriger_defauts([C1, C2, C3], [R1, R2, R3]),
    assertion(R1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-7004')], _)),
    assertion(R2 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-7004')], _)),
    assertion(R3 == C3).

test(un_doublon_a_textes_contradictoires_designe_la_ligne) :-
    cmp('44C', fr, compilee, [], C0), corriger_defauts([C0], [compilation(_, _, _, _, _, St, Rs, _)]),
    assertion(St == partielle), assertion(Rs == [defaut_de_ressource('RES-7010')]).

test(une_entree_avec_des_txt_et_des_kw_designe_la_ligne_par_son_txt) :-
    cmp('11A3', fr, compilee, [], C0), corriger_defauts([C0], [compilation(_, _, _, _, _, St, Rs, _)]),
    assertion(St == partielle), assertion(Rs == [defaut_de_ressource('RES-7012')]).

test(les_lignes_deja_non_compilee_sont_inchangees, [forall(( member(St, [partielle, non_prise_en_charge, invalide]),
                                                            member(N-L, ['11A1'-fr, '22B1'-en, '22B2'-fr, '22B2'-de, '44C'-fr, '11A3'-fr]) ))]) :-
    cmp(N, L, St, [r1, defaut_de_ressource('RES-9999')], C), corriger_defauts([C], [C1]),
    assertion(C1 == C),
    cmp(N, L, St, [], C0), corriger_defauts([C0], [C2]), assertion(C2 == C0).

test(les_lignes_non_designees_sont_inchangees_meme_compilee, [forall(member(N-L, ['11A1'-en, '11A1'-de, '22B1'-fr, '22B2'-en, '11A2'-fr, '11A2'-en, '99Z'-fr]))]) :-
    cmp(N, L, compilee, [], C), corriger_defauts([C], [C1]), assertion(C1 == C).

test(les_categories_exclues_les_ecartes_et_les_textes_non_designants_ne_designent_rien,
     [forall(member(N, ['33C', '33D', '33E', '44A', '44B', '44D']))]) :-
    cmp(N, fr, compilee, [], C), corriger_defauts([C], [C1]), assertion(C1 == C).

test(la_jumelle_d_une_autre_langue_et_la_soeur_ne_changent_pas) :-
    cmp('11A1', fr, compilee, [], A), cmp('11A1', en, compilee, [], Jumelle), cmp('11A2', fr, compilee, [], Soeur),
    corriger_defauts([Jumelle, A, Soeur], [J1, A1, S1]),
    assertion(J1 == Jumelle), assertion(S1 == Soeur),
    assertion(A1 = compilation(_, _, _, _, _, partielle, _, _)).

test(l_ordre_la_longueur_et_les_lignes_en_double_sont_conserves) :-
    cmp('11A1', fr, compilee, [], A), cmp('11A2', fr, compilee, [], B), cmp('11A1', fr, partielle, [x], D),
    corriger_defauts([A, B, A, D, B, A], Out),
    assertion(length(Out, 6)),
    Out = [O1, O2, O3, O4, O5, O6],
    assertion(O1 = compilation('11A1', fr, _, _, _, partielle, [defaut_de_ressource(_)], _)), assertion(O3 == O1), assertion(O6 == O1),
    assertion(O2 == B), assertion(O5 == B), assertion(O4 == D).

test(la_liste_vide_donne_la_liste_vide) :-
    corriger_defauts([], R), assertion(R == []).

test(la_correction_est_idempotente) :-
    cmp('11A1', fr, compilee, [], A), cmp('22B1', en, compilee, [], B), cmp('11A2', fr, compilee, [], C),
    corriger_defauts([A, B, C], R1), corriger_defauts(R1, R2), assertion(R1 == R2).

test(aucune_requete_ne_change_et_aucune_transition_vers_compilee) :-
    findall(C, ( member(N-L, ['11A1'-fr, '22B1'-en, '22B2'-fr, '22B2'-de, '44C'-fr, '11A3'-fr, '11A2'-fr, '33C'-fr]),
                 member(St, [compilee, partielle, non_prise_en_charge, invalide]), cmp(N, L, St, [], C) ), Cs),
    corriger_defauts(Cs, Out),
    forall(( nth1(I, Cs, compilation(_, _, T, S, Ne, St0, _, Fa)), nth1(I, Out, compilation(_, _, T1, S1, Ne1, St1, _, Fa1)) ),
           (   T == T1, S == S1, Ne == Ne1, Fa == Fa1, ( St1 == compilee -> St0 == compilee ; true ) -> true
           ;   format(user_error, "ligne ~d : changement interdit~n", [I]), fail )).

% ---- C8 et C9 en jeu : la décision de C14 se prend APRÈS et ne touche aucune autre ligne ----

test(c9_hors_jeu_seule_la_ligne_designee_change_la_jumelle_reste_compilee) :-
    cmp('11A1', fr, compilee, [], A), cmp('11A1', en, compilee, [], B),
    pipeline([A, B], [A1, B1]),
    assertion(A1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-7001')], _)),
    assertion(B1 == B).

test(c9_en_jeu_la_ligne_designee_deja_partielle_par_la_divergence_n_a_pas_la_raison_c14) :-
    formule(3, Fou), formule(1, Fet),
    cmp('11A1', en, compilee, [], Fou, B), cmp('11A1', fr, compilee, [], Fet, A),
    corriger_voisinage([B, A], V), pipeline([B, A], P),
    assertion(P == V),                                         % C14 n'ajoute rien : les deux lignes sont déjà partielles pour C9
    V = [compilation(_, _, _, _, _, StB, RsB, _), compilation(_, _, _, _, _, StA, RsA, _)],
    assertion(StB == partielle), assertion(StA == partielle),
    assertion(memberchk(divergence_des_langues, RsA)), assertion(\+ memberchk(defaut_de_ressource(_), RsA)),
    assertion(\+ memberchk(defaut_de_ressource(_), RsB)).

test(c9_en_jeu_et_ligne_designee_non_concernee_par_la_divergence_ne_change_pas_la_jumelle) :-
    % la désignée est '22B1' en (jumelle fr compilee) : les suffisantes ne divergent pas ; la jumelle fr reste compilee
    cmp('22B1', en, compilee, [], A), cmp('22B1', fr, compilee, [], B),
    pipeline([A, B], [A1, B1]),
    assertion(A1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-7002'), defaut_de_ressource('RES-7003')], _)),
    assertion(B1 == B).

test(c8_en_jeu_la_soeur_ne_change_que_par_c8) :-
    formule(1, F),
    cmp('11A1', fr, compilee, [], F, A), cmp('11A2', fr, compilee, [], F, B),     % sœurs aux suffisantes identiques : collision
    corriger_voisinage([A, B], V), pipeline([A, B], P),
    assertion(P == V),
    V = [compilation(_, _, _, _, _, StA, RsA, _), compilation(_, _, _, _, _, StB, RsB, _)],
    assertion(StA == partielle), assertion(StB == partielle),
    assertion(memberchk(collision_de_soeurs('11A2'), RsA)), assertion(memberchk(collision_de_soeurs('11A1'), RsB)),
    assertion(\+ memberchk(defaut_de_ressource(_), RsA)).

test(c8_hors_jeu_la_soeur_reste_compilee_sans_raison_nouvelle) :-
    formule(1, F1), formule(2, F2),
    cmp('11A1', fr, compilee, [], F1, A), cmp('11A2', fr, compilee, [], F2, B),
    pipeline([A, B], [A1, B1]),
    assertion(A1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-7001')], _)),
    assertion(B1 == B).

test(c8_la_designee_deja_non_compilee_ne_declenche_pas_de_collision_nouvelle_pour_la_soeur) :-
    % la désignée est partielle AVANT C14 (par une autre cause) ; la sœur compilee, de suffisante identique : C8 s'applique comme sans C14
    formule(1, F),
    cmp('11A1', fr, partielle, [p], F, A), cmp('11A2', fr, compilee, [], F, B),
    corriger_voisinage([A, B], V), pipeline([A, B], P), assertion(P == V).

:- end_tests(c14_regle).

% ================================================================================================================================
% Propriétés générales de la règle (générateur à graine) : invariants et métamorphiques
% ================================================================================================================================

lignes_pool(['11A1', '11A2', '11A3', '22B1', '22B2', '33C', '95B(HELEN)', '95B(INO)', '95B(PHAEDRA)']).
cles_pool(['HELEN', 'HYPSIPYLE', 'INO', 'PHAEDRA']).

% des compilations aléatoires, une seule ligne par (notation, langue) (l'oracle de S1 ne dit rien de deux lignes différentes de même clé) ;
% seules les lignes compilee en/fr ont des atomes nom/2 (une partielle n'en a pas : la spécification ne dit pas si ses clés comptent),
% et leur type est tiré parmi individu, recit, scene, gabarit ; un tiers des lignes est écrit deux fois (lignes en double de l'index)
compilations_aleatoires(Cs) :-
    lignes_pool(Pool), cles_pool(Ks),
    findall(N-L, ( member(N, Pool), member(L, [fr, en, de]), random(X), X < 0.55 ), Cles0), random_permutation(Cles0, Cles),
    findall(C, ( member(N-L, Cles),
                 random_member(St, [compilee, compilee, compilee, partielle, non_prise_en_charge, invalide]),
                 random_member(Rs, [[], [], [note(1)], [divergence_des_langues, note(2)]]),
                 random_member(T, [individu, recit, recit, scene, gabarit]),
                 (   St == compilee, L \== de, random(Y), Y < 0.8
                 ->  random_member(K1, Ks), random_member(K2, Ks),
                     random_member(F, [et([nom(v(p), [K1])]), et([nom(v(p), [K1, K2])]), et([nom(v(p), [K1]), type(v(a), chat)]), ou([nom(v(p), [K1]), nom(v(q), [K2])])])
                 ;   random_member(Kf, [1, 2, 3, 4]), formule(Kf, F) ),
                 cmpt(N, L, T, St, Rs, F, C) ), Cs0),
    findall(C, ( member(C, Cs0), ( C = C ; random(Z), Z < 0.2 ) ), Cs).

% registre aléatoire pour les propriétés : entrées d'identifiants Depart.., avec au moins une désignation
registre_de_regle_aleatoire(Depart, Es) :-
    lignes_pool(Pool), Nb is 1 + random(5),
    findall(E, ( between(1, Nb, K), I is Depart + K - 1, entree_aleatoire_simple(I, Pool, E) ), Es).

entree_aleatoire_simple(I, Pool, E) :-
    format(atom(Id), "RES-~|~`0t~d~4+", [I]),
    random_member(N, Pool),
    random_member(Cat, [erreur_confirmee, erreur_confirmee, erreur_de_langue, erreur_de_traduction, anomalie_suspectee, divergence_semantique]),
    random_member(Ls, [[fr], [fr], [en], [fr, en], [fr, de]]),
    findall(T, ( member(L, Ls), fichier_txt(L, F), T = t(L, N, 'x', F, concerne) ), Ts),
    entree_dict(Id, N, Ls, Cat, Ts, E).

% l'ancre : toujours une désignation de 95B(HELEN) (fr ou en), pour que S1 soit souvent en jeu
avec_ancre(Es, [A|Es]) :-
    random_member(L, [fr, fr, en]), simple('RES-9000', '95B(HELEN)', L, erreur_confirmee, A).

% ---- L'ORACLE de C14 et de S1 (clés importées), écrit d'après la spécification (§ 8) ----------------------------------------------
%   Retenus : N-L-Id-Cat (modele/4). Rows : les compilations (compilation/8) de l'état d'avant C14.
%   1. une compilee désignée devient partielle, une raison defaut_de_ressource(Id) par entrée ;
%   2. S1 : une compilee de type individu ou recit, NON désignée, d'une langue en ou fr, dont la jumelle (même notation, l'autre langue) est
%      désignée et dont la suffisante a un atome nom/2 avec une clé IMPORTÉE devient partielle, une raison defaut_de_ressource_importe(Id)
%      par entrée de la jumelle. Une clé est importée si elle est dans la suffisante de la jumelle désignée et n'est pas une clé PROPRE de la ligne
%      (tirée de son seul libellé).
%   3. toute autre ligne est inchangée ; requête, type et famille ne changent jamais.
%   Mode exact : les clés propres sont CELLES DU NOM DE LA NOTATION seules (le cas des libellés vides de la mini-base) ;
%   Mode prudent (base réelle, où les clés propres viennent des libellés lus, que le test ne recalcule pas) : une clé commune qui n'est
%   pas le nom de la notation peut être importée ou propre : les deux issues sont acceptées ; une ligne dont les clés communes sont toutes
%   le nom de la notation (ou qui n'en a pas) est inchangée.

cles_de(F, Ks) :- findall(K, ( sub_term(nom(_, L), F), is_list(L), member(K, L) ), Ks0), sort(Ks0, Ks).

nom_notation(N, Ks) :-
    (   sub_atom(N, B, 1, _, '('), B1 is B + 1, sub_atom(N, B1, _, 0, R), sub_atom(R, E, 1, _, ')'), E > 0
    ->  sub_atom(R, 0, E, _, K), Ks = [K]
    ;   Ks = [] ).

ids_de(Retenus, N, L, Ids) :- findall(Id, member(N-L-Id-_, Retenus), Ids0), sort(Ids0, Ids).

% cles_designees(+Retenus, +Rows, -Assoc) : (N-L) -> les clés nom de la suffisante des lignes désignées de Rows
cles_designees(Retenus, Rows, Assoc) :-
    findall((N-L)-K, ( member(compilation(N, L, _, requete(_, F), _, _, _, _), Rows), member(N-L-_-_, Retenus), cles_de(F, Ks), member(K, Ks) ), Ps0),
    sort(Ps0, Ps), group_pairs_by_key(Ps, G), list_to_assoc(G, Assoc).

autre_langue_de(en, fr).
autre_langue_de(fr, en).

% candidate(+Retenus, +Cles, +Ligne, -Ids, -Communes, -NomsNotation)
candidate(Retenus, Cles, compilation(N, L, T, requete(_, F), _, compilee, _, _), Ids, Communes) :-
    memberchk(T, [individu, recit]), autre_langue_de(L, L2),
    ids_de(Retenus, N, L2, Ids), Ids \== [],
    get_assoc(N-L2, Cles, Kd), cles_de(F, Kr), ord_intersection(Kr, Kd, Communes).

% verifier_ligne(+Mode, +Retenus, +Cles, +Avant, +Apres)
verifier_ligne(Mode, Retenus, Cles, A, B) :-
    A = compilation(N, L, T, S, Ne, St, Rs, Fa),
    ids_de(Retenus, N, L, Ids),
    (   Ids \== []
    ->  (   St == compilee
        ->  B = compilation(N, L, T, S, Ne, partielle, Rs1, Fa),
            findall(defaut_de_ressource(I), member(I, Ids), Nv), append(Rs, Nv, At), msort(At, A1), msort(Rs1, A2), A1 == A2
        ;   B == A )
    ;   candidate(Retenus, Cles, A, IdsJ, Communes), nom_notation(N, NK), subtract(Communes, NK, Etrangeres), Etrangeres \== []
    ->  Change = ( B = compilation(N, L, T, S, Ne, partielle, Rs1, Fa),
                   findall(defaut_de_ressource_importe(I), member(I, IdsJ), Nv), append(Rs, Nv, At), msort(At, A1), msort(Rs1, A2), A1 == A2 ),
        (   Mode == exact -> call(Change) ; ( B == A ; call(Change) ) )
    ;   B == A ).

% verifier_regle(+Mode, +Retenus, +Entree, +Sortie) : l'oracle sur toute une liste, ligne à ligne ; échoue avec un message sinon
verifier_regle(Mode, Retenus, V, Out) :-
    length(V, K), length(Out, K2),
    (   K == K2 -> true ; format(user_error, "longueur ~d -> ~d~n", [K, K2]), fail ),
    cles_designees(Retenus, V, Cles),
    forall(( nth1(I, V, C0), nth1(I, Out, C1) ),
           (   verifier_ligne(Mode, Retenus, Cles, C0, C1) -> true
           ;   format(user_error, "ligne ~d :~n  avant ~q~n  après ~q~n  registre ~q~n", [I, C0, C1, Retenus]), fail )).
verifier_regle(Retenus, V, Out) :- verifier_regle(exact, Retenus, V, Out).

statut_de(compilation(_, _, _, _, _, St, _, _), St).

designe_helen(E) :- get_dict(notation, E, N), en_atome(N, '95B(HELEN)').

:- begin_tests(c14_proprietes).

test(invariants_du_paragraphe_1_et_s1_sur_des_compilations_et_des_registres_aleatoires) :-
    graine(G), set_random(seed(G)), repetitions(R),
    forall(between(1, R, _),
           (   registre_de_regle_aleatoire(1, Es0), avec_ancre(Es0, Es), modele(Es, Retenus, _, _),
               charger_defauts(Es), compilations_aleatoires(Cs),
               corriger_defauts(Cs, Out1),
               (   verifier_regle(Retenus, Cs, Out1) -> true ; format(user_error, "(corriger_defauts seul, graine ~d)~n", [G]), fail ),
               pipeline(Cs, Out2), corriger_voisinage(Cs, V),
               (   verifier_regle(Retenus, V, Out2) -> true ; format(user_error, "(après C8 et C9, graine ~d)~n", [G]), fail ) )).

test(metamorphique_ajouter_une_entree_ne_fait_jamais_passer_vers_compilee_et_ne_change_que_les_lignes_designees_ou_importees) :-
    graine(G), set_random(seed(G)), repetitions(R),
    forall(between(1, R, _),
           (   registre_de_regle_aleatoire(1, Es0), avec_ancre(Es0, Es),
               registre_de_regle_aleatoire(101, Extra), append(Es, Extra, Es2),
               compilations_aleatoires(Cs),
               charger_defauts(Es), pipeline(Cs, R1),
               charger_defauts(Es2), pipeline(Cs, R2),
               modele(Extra, RetExtra, _, _), modele(Es2, Ret2, _, _),
               corriger_voisinage(Cs, V),
               (   verifier_regle(Ret2, V, R2) -> true ; format(user_error, "(registre étendu, graine ~d)~n", [G]), fail ),
               forall(( nth1(I, R1, A), nth1(I, R2, B), nth1(I, Cs, compilation(N, _, _, _, _, _, _, _)) ),
                      (   ( statut_de(B, compilee) -> statut_de(A, compilee) ; true ),
                          % une ligne ne change que si elle est désignée par une entrée ajoutée, ou si sa jumelle (l'autre langue) l'est
                          ( A == B -> true ; memberchk(N-_-_-_, RetExtra) )
                      ->  true
                      ;   format(user_error, "ligne ~d (graine ~d) : ~q -> ~q ; ajoutées ~q~n", [I, G, A, B, RetExtra]), fail ) ) )).

test(metamorphique_retirer_les_entrees_d_une_notation_rend_ses_deux_lignes_a_leur_etat_et_ne_change_rien_d_autre) :-
    % le registre sans aucune entrée sur 95B(HELEN) : les lignes de 95B(HELEN) (la désignée ET sa jumelle importée) sont celles que donnent C8 et C9
    % seules, et toute autre ligne est identique à ce qu'elle était avec ces entrées
    graine(G), set_random(seed(G)), repetitions(R),
    forall(between(1, R, _),
           (   registre_de_regle_aleatoire(1, Es0), avec_ancre(Es0, Es),
               exclude(designe_helen, Es, EsSans), modele(EsSans, RetSans, _, _),
               (   RetSans == [] -> true
               ;   compilations_aleatoires(Cs), corriger_voisinage(Cs, V),
                   charger_defauts(Es), pipeline(Cs, Avec),
                   charger_defauts(EsSans), pipeline(Cs, Sans),
                   forall(( nth1(I, Avec, A), nth1(I, Sans, B), nth1(I, V, C), nth1(I, Cs, compilation(N, _, _, _, _, _, _, _)) ),
                          (   ( N == '95B(HELEN)' -> B == C ; A == B )
                          ->  true
                          ;   format(user_error, "graine ~d, ligne ~d : avec ~q ; sans ~q ; voisinage seul ~q~n", [G, I, A, B, C]), fail )) ) )).


test(metamorphique_permuter_les_lignes_du_registre_ne_change_rien) :-
    graine(G), set_random(seed(G)), repetitions(R),
    forall(between(1, R, _),
           (   registre_de_regle_aleatoire(1, Es0), avec_ancre(Es0, Es), random_permutation(Es, Perm),
               compilations_aleatoires(Cs),
               charger_defauts(Es), pipeline(Cs, R1), charger_defauts(Perm), pipeline(Cs, R2),
               (   R1 == R2 -> true ; format(user_error, "permutation (graine ~d) : ~q~n  ~q~n", [G, R1, R2]), fail ) )).

test(un_registre_dont_aucune_ligne_n_est_dans_les_compilations_redonne_l_index_sans_c14) :-
    graine(G), set_random(seed(G)), repetitions(R),
    fichier_txt(fr, F),
    forall(between(1, R, _),
           (   Nb is 1 + random(4),
               findall(E, ( between(1, Nb, K), format(atom(Id), "RES-~|~`0t~d~4+", [K]), format(atom(N), "ABSENT~d", [K]),
                            entree_dict(Id, N, [fr, en], erreur_confirmee, [t(fr, N, 'x', F, concerne), t(en, N, 'y', F, concerne)], E) ), Es),
               charger_defauts(Es), compilations_aleatoires(Cs),
               corriger_voisinage(Cs, Sans), pipeline(Cs, Avec),
               ( Sans == Avec -> true ; format(user_error, "graine ~d : ~q ≠ ~q~n", [G, Sans, Avec]), fail ) )).

:- end_tests(c14_proprietes).

% ================================================================================================================================
% S1 : les clés importées du libellé d'une ligne désignée, sur des compilations construites (mini-base : libellés vides, donc les clés propres
% d'une ligne sont celles du nom de sa notation)
% ================================================================================================================================

registre_de_s1(Es) :-
    simple('RES-8001', '95B(HELEN)', fr, erreur_confirmee, E1),
    simple('RES-8002', '95B(INO)', fr, erreur_confirmee, E2),
    simple('RES-8003', '95B(INO)', fr, erreur_de_traduction, E3),
    simple('RES-8004', '98B(AUGUSTUS)9', fr, erreur_confirmee, E4),
    simple('RES-8005', '95B(PHAEDRA)', en, erreur_confirmee, E5),
    simple('RES-8006', '95B(BOTH)', fr, erreur_confirmee, E6),
    simple('RES-8007', '95B(BOTH)', en, erreur_confirmee, E7),
    Es = [E1, E2, E3, E4, E5, E6, E7].

preparer_s1 :- registre_de_s1(Es), charger_defauts(Es).

% le libellé fr désigné de 95B(HELEN) : « Hypsipylé » ; la jumelle en : nom(v(p), ['HELEN', 'HYPSIPYLE']) (exemple de la spécification)
helen_fr(C) :- cmpt('95B(HELEN)', fr, recit, compilee, [], et([nom(v(p), ['HYPSIPYLE'])]), C).
helen_en(T, C) :- cmpt('95B(HELEN)', en, T, compilee, [], et([nom(v(p), ['HELEN', 'HYPSIPYLE'])]), C).

:- begin_tests(c14_importees, [setup(preparer_s1)]).

test(une_cle_importee_du_libelle_designe_rend_la_jumelle_partielle_avec_la_raison_importe) :-
    helen_fr(Fr), helen_en(recit, En), En = compilation(N, L, T, S, Ne, _, _, Fa),
    corriger_defauts([Fr, En], [Fr1, En1]),
    assertion(Fr1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-8001')], _)),
    assertion(En1 == compilation(N, L, T, S, Ne, partielle, [defaut_de_ressource_importe('RES-8001')], Fa)).

test(le_type_individu_est_couvert_comme_le_type_recit) :-
    helen_fr(Fr), helen_en(individu, En), corriger_defauts([Fr, En], [_, compilation(_, _, _, _, _, St, Rs, _)]),
    assertion(St == partielle), assertion(Rs == [defaut_de_ressource_importe('RES-8001')]).

test(une_cle_propre_seule_laisse_la_jumelle_compilee,
     [forall(member(K, [['HELEN'], ['HELEN', 'HELEN']]))]) :-
    helen_fr(Fr), cmpt('95B(HELEN)', en, recit, compilee, [], et([nom(v(p), K)]), En),
    corriger_defauts([Fr, En], [_, En1]), assertion(En1 == En).

test(les_types_hors_individu_et_recit_ne_sont_pas_couverts, [forall(member(T, [gabarit, scene, classe, genre]))]) :-
    helen_fr(Fr), helen_en(T, En), corriger_defauts([Fr, En], [_, En1]), assertion(En1 == En).

test(une_jumelle_non_compilee_est_inchangee, [forall(member(St, [partielle, non_prise_en_charge, invalide]))]) :-
    helen_fr(Fr), cmpt('95B(HELEN)', en, recit, St, [r], et([nom(v(p), ['HELEN', 'HYPSIPYLE'])]), En),
    corriger_defauts([Fr, En], [_, En1]), assertion(En1 == En).

test(sans_ligne_designee_dans_la_liste_ou_sans_designation_rien_ne_change) :-
    helen_en(recit, En), corriger_defauts([En], [En1]), assertion(En1 == En),            % la ligne désignée n'est pas dans la liste
    cmpt('11A1', fr, recit, compilee, [], et([nom(v(p), ['X'])]), A), cmpt('11A1', en, recit, compilee, [], et([nom(v(p), ['X', 'Y'])]), B),
    corriger_defauts([A, B], [A1, B1]), assertion(A1 == A), assertion(B1 == B).        % aucune des deux n'est désignée

test(une_designee_sans_cle_nom_n_importe_rien) :-
    cmpt('95B(HELEN)', fr, recit, compilee, [], et([type(v(a), chat)]), Fr), helen_en(recit, En),
    corriger_defauts([Fr, En], [_, En1]), assertion(En1 == En).

test(une_raison_importe_par_entree_de_la_ligne_designee) :-
    cmpt('95B(INO)', fr, recit, compilee, [], et([nom(v(p), ['AUTRE'])]), Fr),
    cmpt('95B(INO)', en, recit, compilee, [], et([nom(v(p), ['INO', 'AUTRE'])]), En),
    corriger_defauts([Fr, En], [Fr1, En1]),
    assertion(Fr1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-8002'), defaut_de_ressource('RES-8003')], _)),
    En1 = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle),
    msort(Rs, RsT), assertion(RsT == [defaut_de_ressource_importe('RES-8002'), defaut_de_ressource_importe('RES-8003')]).

test(la_regle_vaut_dans_les_deux_sens_la_designee_peut_etre_en) :-
    cmpt('95B(PHAEDRA)', en, recit, compilee, [], et([nom(v(p), ['AUTRE'])]), En),
    cmpt('95B(PHAEDRA)', fr, recit, compilee, [], et([nom(v(p), ['PHAEDRA', 'AUTRE'])]), Fr),
    corriger_defauts([En, Fr], [En1, Fr1]),
    assertion(En1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-8005')], _)),
    assertion(Fr1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource_importe('RES-8005')], _)).

test(les_quatre_individus_dont_la_seule_cle_est_le_nom_de_la_notation_restent_compilees) :-
    cmpt('98B(AUGUSTUS)9', fr, individu, compilee, [], et([nom(v(p), ['AUGUSTUS'])]), Fr),
    cmpt('98B(AUGUSTUS)9', en, individu, compilee, [], et([nom(v(p), ['AUGUSTUS'])]), En),
    corriger_defauts([Fr, En], [_, En1]), assertion(En1 == En).

test(deux_lignes_designees_ne_recoivent_que_la_raison_defaut_de_ressource) :-
    cmpt('95B(BOTH)', fr, recit, compilee, [], et([nom(v(p), ['A', 'B'])]), Fr), cmpt('95B(BOTH)', en, recit, compilee, [], et([nom(v(p), ['BOTH', 'B'])]), En),
    corriger_defauts([Fr, En], [Fr1, En1]),
    assertion(Fr1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-8006')], _)),
    assertion(En1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource('RES-8007')], _)).

test(la_requete_le_type_et_la_famille_ne_changent_pas_et_aucune_cle_n_est_retiree) :-
    helen_fr(Fr), helen_en(recit, En), corriger_defauts([Fr, En], [_, En1]),
    En = compilation(_, _, T, S, Ne, _, _, Fa), En1 = compilation(_, _, T1, S1, Ne1, _, _, Fa1),
    assertion(T1 == T), assertion(S1 == S), assertion(Ne1 == Ne), assertion(Fa1 == Fa),
    S1 = requete(_, F1), cles_de(F1, Ks), assertion(Ks == ['HELEN', 'HYPSIPYLE']).

test(la_jumelle_reste_telle_quelle_si_c9_l_a_deja_rendue_partielle) :-
    % C9 (une union d'un côté, une conjonction de l'autre) : les deux lignes sont partielles avant C14 ; S1 n'ajoute rien
    cmpt('95B(HELEN)', fr, recit, compilee, [], ou([nom(v(a), ['HYPSIPYLE']), nom(v(b), ['X'])]), Fr), helen_en(recit, En),
    corriger_voisinage([Fr, En], V), pipeline([Fr, En], P),
    assertion(P == V),
    V = [_, compilation(_, _, _, _, _, St, Rs, _)], assertion(St == partielle), assertion(\+ memberchk(defaut_de_ressource_importe(_), Rs)).

test(s1_s_applique_apres_c8_et_c9_et_ne_touche_pas_une_soeur) :-
    helen_fr(Fr), helen_en(recit, En), cmpt('95B(INO)', en, recit, compilee, [], et([nom(v(p), ['INO'])]), Soeur),
    pipeline([Fr, En, Soeur], [_, En1, S1]),
    assertion(En1 = compilation(_, _, _, _, _, partielle, [defaut_de_ressource_importe('RES-8001')], _)),
    assertion(S1 == Soeur).

test(la_correction_est_idempotente) :-
    helen_fr(Fr), helen_en(recit, En), corriger_defauts([Fr, En], R1), corriger_defauts(R1, R2), assertion(R1 == R2).

test(metamorphique_retirer_l_entree_designee_rend_aussi_la_jumelle_a_son_etat) :-
    helen_fr(Fr), helen_en(recit, En),
    corriger_defauts([Fr, En], [_, En1]), assertion(En1 = compilation(_, _, _, _, _, partielle, _, _)),
    registre_de_s1(Es), exclude(designe_helen, Es, EsSans),
    setup_call_cleanup(charger_defauts(EsSans),
                       ( corriger_defauts([Fr, En], [Fr2, En2]), assertion(Fr2 == Fr), assertion(En2 == En) ),
                       charger_defauts(Es)),
    corriger_defauts([Fr, En], [_, En3]), assertion(En3 == En1).

:- end_tests(c14_importees).

% ================================================================================================================================
% Le chargement du registre : registre corrompu, remplacement de l'état précédent
% ================================================================================================================================

% un fichier de défauts produit (non chargé) pour des entrées
fichier_de_defauts_produit(Entrees, F) :-
    registre_dossier(Entrees, '0.0.1', _, Reg), nouveau_dossier(B),
    generer(Reg, B, [], Exit, Err), ( Exit == 0 -> true ; throw(generation_en_erreur(Exit, Err)) ),
    fichier_defauts(B, F).

% une copie du fichier dont le texte est transformé
fichier_modifie(F, Transformation, F2) :-
    read_file_to_string(F, S, [encoding(utf8)]), call(Transformation, S, S2),
    nouveau_dossier(D), directory_file_path(D, 'defauts_ressource.pl', F2),
    setup_call_cleanup(open(F2, write, O, [encoding(utf8)]), format(O, "~s", [S2]), close(O)).

sans_le_point_de_la_premiere_clause(S, S2) :-
    sub_string(S, B, _, _, "erreur_confirmee).\n"), !, B1 is B + 17, B2 is B1 + 1,          % la clause perd son point final
    sub_string(S, 0, B1, _, Av), sub_string(S, B2, _, 0, Ap), string_concat(Av, Ap, S2).
sans_la_premiere_clause(S, S2) :-
    sub_string(S, B, _, _, "defaut_ressource("), !, sub_string(S, B, _, 0, Reste), sub_string(Reste, E, _, _, ").\n"), !,
    E1 is E + 3, sub_string(S, 0, B, _, Av), sub_string(Reste, E1, _, 0, Ap), string_concat(Av, Ap, S2).
avec_une_clause_en_trop(S, S2) :- string_concat(S, "defaut_ressource('ZZ', fr, 'RES-9999', erreur_confirmee).\n", S2).
avec_un_avertissement(S, S2) :- string_concat(S, "\ndefaut_inutile(X, Y) :- true.\n", S2).

:- begin_tests(c14_registre).

test(un_registre_produit_se_charge_avec_ou_sans_entree_ecartee) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), fichier_txt(fr, Ft),
    entree_dict('RES-0002', 'T2', [fr], erreur_confirmee, [t(fr, 'T2', 'm', Ft, concerne), t(fr, 'T2', 'm', Ft, concerne)], Ed),
    forall(member(Es, [[E], [E, Ed]]),
           (   fichier_de_defauts_produit(Es, F), fidelite:charger_registre_fichier(F),
               assertion(fidelite:registre_des_defauts_charge) )).

test(une_clause_cassee_leve_registre_corrompu) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), fichier_de_defauts_produit([E], F),
    fichier_modifie(F, sans_le_point_de_la_premiere_clause, F2),
    catch(fidelite:charger_registre_fichier(F2), error(Err, _), true),
    assertion(nonvar(Err)), assertion(Err = registre_corrompu(_)),
    fidelite:charger_registre_fichier(F).

test(un_nombre_de_clauses_different_du_bilan_leve_registre_corrompu,
     [forall(member(Transf, [sans_la_premiere_clause, avec_une_clause_en_trop]))]) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), simple('RES-0002', 'T2', fr, erreur_confirmee, E2),
    fichier_de_defauts_produit([E, E2], F), fichier_modifie(F, Transf, F2),
    catch(fidelite:charger_registre_fichier(F2), error(Err, _), true),
    assertion(nonvar(Err)), assertion(Err = registre_corrompu(_)),
    fidelite:charger_registre_fichier(F).

test(un_avertissement_au_chargement_leve_registre_corrompu) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), fichier_de_defauts_produit([E], F),
    fichier_modifie(F, avec_un_avertissement, F2),
    catch(fidelite:charger_registre_fichier(F2), error(Err, _), true),
    assertion(nonvar(Err)), assertion(Err = registre_corrompu(_)),
    fidelite:charger_registre_fichier(F).

test(charger_un_registre_remplace_le_precedent) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E1), simple('RES-0002', 'T2', fr, erreur_confirmee, E2),
    fichier_de_defauts_produit([E1], FA), fichier_de_defauts_produit([E2], FB),
    cmp('T1', fr, compilee, [], A), cmp('T2', fr, compilee, [], B),
    fidelite:charger_registre_fichier(FA), corriger_defauts([A, B], [A1, B1]),
    assertion(A1 = compilation(_, _, _, _, _, partielle, _, _)), assertion(B1 == B),
    fidelite:charger_registre_fichier(FB), corriger_defauts([A, B], [A2, B2]),
    assertion(A2 == A), assertion(B2 = compilation(_, _, _, _, _, partielle, _, _)).

test(declarer_l_absence_puis_charger_un_registre_efface_l_absence_declaree_et_inversement) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), fichier_de_defauts_produit([E], F),
    nouveau_dossier(Base), directory_file_path(Base, 'requetes_index.code.empreinte', Em),
    setup_call_cleanup(open(Em, write, O, [encoding(utf8)]),
                       format(O, "code_produit(2, requetes_index, 'a', 'b', [], [], [sans_registre]).~n", []), close(O)),
    fidelite:charger_registre_fichier(F),
    fidelite:charger_registre_de_la_base(Base),                     % l'absence est déclarée : le registre chargé est remplacé
    assertion(fidelite:registre_absent_declare), assertion(\+ fidelite:registre_des_defauts_charge),
    cmp('T1', fr, compilee, [], C),
    catch(( corriger_defauts([C], _), Resultat = repli ), error(Err, _), Resultat = erreur(Err)),
    assertion(Resultat == erreur(existence_error(ressource, registre_des_defauts))),
    fidelite:charger_registre_fichier(F),                           % un registre chargé efface l'absence déclarée
    assertion(\+ fidelite:registre_absent_declare), assertion(fidelite:registre_des_defauts_charge),
    corriger_defauts([C], [C1]), assertion(C1 = compilation(_, _, _, _, _, partielle, _, _)).

test(une_base_avec_son_fichier_de_defauts_le_charge_et_une_base_sans_fichier_ni_declaration_est_une_erreur) :-
    simple('RES-0001', 'T1', fr, erreur_confirmee, E), registre_dossier([E], '0.0.1', _, Reg), nouveau_dossier(Base),
    generer(Reg, Base, [], 0, _), fidelite:charger_registre_de_la_base(Base), assertion(fidelite:registre_des_defauts_charge),
    nouveau_dossier(Vide),
    catch(( fidelite:charger_registre_de_la_base(Vide), Resultat = repli ), error(Err, _), Resultat = erreur(Err)),
    assertion(Resultat = erreur(existence_error(file, _))).

:- end_tests(c14_registre).

% ================================================================================================================================
% Sans registre chargé : erreur explicite (aucun repli silencieux), dans un processus propre
% ================================================================================================================================

:- begin_tests(c14_sans_registre).

test(corriger_defauts_sans_registre_charge_leve_existence_error_ressource) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/fidelite.pl', Fid),
    Goal = "catch(( fidelite:corriger_defauts([compilation(a,fr,t,aucune,aucune,compilee,[],f)], X), print(repli(X)) ), error(E, _), print(E)), nl, halt",
    lancer_goal(Fid, Goal, R, Exit, Out, _),
    assertion(Exit == 0), assertion(sub_string(Out, _, _, _, "existence_error(ressource,registre_des_defauts)")),
    assertion(\+ sub_string(Out, _, _, _, "repli")).

:- end_tests(c14_sans_registre).

% ================================================================================================================================
% Niveau base : compiler_tout.pl, l'empreinte, la péremption (copie de la base ; OEDIPAMAAS_BASE)
% ================================================================================================================================
% Aucune base n'est modifiée : le test travaille sur une COPIE de liens symboliques (les fichiers lourds ne sont pas copiés ; requetes_index*
% et defauts_ressource.pl sont écrits dans la copie). Les exécutions de compiler_tout.pl sont limitées aux 30 premières notations.
% Le chargement de la base prend de l'ordre de 30 s par exécution.

base_valide(Base) :-
    getenv('OEDIPAMAAS_BASE', Base), Base \== '', exists_directory(Base),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( directory_file_path(Base, F, P), exists_file(P) )),
    forall(member(F, [libelles_lus, definitions_index]),
           (   atom_concat(F, '.pl', Pl), atom_concat(F, '.qlf', Ql),
               (   directory_file_path(Base, Pl, P1), exists_file(P1) ; directory_file_path(Base, Ql, P2), exists_file(P2) ), ! )).

base_disponible :- base_valide(_).

% le registre réel pour le niveau base : OEDIPAMAAS_REGISTRE, ou le registre par défaut si la base a un defauts_ressource.pl
registre_du_niveau_base(Reg) :-
    base_valide(Base),
    (   getenv('OEDIPAMAAS_REGISTRE', R0), R0 \== '' -> Reg = R0
    ;   directory_file_path(Base, 'defauts_ressource.pl', F), exists_file(F), Reg = '/home/user/donnees/registre_ressources/registre.jsonl' ),
    exists_file(Reg).

base_et_registre :- registre_du_niveau_base(_).

:- (   base_disponible -> true
   ;   format(user_error, "SAUTÉ (groupe c14_compiler_tout) : OEDIPAMAAS_BASE n'est pas défini ou n'est pas une base compilée~n", []) ).
:- (   base_et_registre -> true
   ;   format(user_error, "SAUTÉ (groupe c14_base_registre) : demande OEDIPAMAAS_BASE et le registre réel (OEDIPAMAAS_REGISTRE, ou un defauts_ressource.pl dans la base et le registre par défaut)~n", []) ).
:- (   getenv('OEDIPAMAAS_INDEX_C14', _), getenv('OEDIPAMAAS_INDEX_SANS_C14', _) -> true
   ;   format(user_error, "SAUTÉ (groupe c14_index_complet) : demande OEDIPAMAAS_INDEX_C14 et OEDIPAMAAS_INDEX_SANS_C14 (deux requetes_index.pl, avec et sans registre) et le registre réel~n", []) ).

% copie_de_la_base(+Base, -Copie) : des liens vers chaque fichier de la base, sauf requetes_index*, defauts_ressource.pl et les dossiers
copie_de_la_base(Base, Copie) :-
    nouveau_dossier(Copie), absolute_file_name(Base, BaseAbs),
    directory_files(BaseAbs, Fs),
    forall(( member(F, Fs), F \== '.', F \== '..', \+ sub_atom(F, 0, _, _, requetes_index), F \== 'defauts_ressource.pl',
             directory_file_path(BaseAbs, F, Src), exists_file(Src) ),
           ( directory_file_path(Copie, F, Dst), link_file(Src, Dst, symbolic) )).

lancer_tout(Copie, Args, Exit, Err) :-
    programme('outils/requetes/compiler_tout.pl', Prog), racine(R),
    lancer(Prog, [Copie|Args], R, Exit, _, Err).


% le registre réel ou, à défaut, un registre synthétique (sans ligne dans l'index) : le fichier de défauts qui va dans CopieAvec
registre_pour_la_copie(Reg, Version) :-
    (   registre_du_niveau_base(R)
    ->  Reg = R, Version = '1.1.0'                     % la version du registre réel (§ 8 : version 1.1.0)
    ;   simple('RES-0001', 'ABSENT-DE-LA-BASE', fr, erreur_confirmee, E), registre_dossier([E], '0.0.1', _, Reg), Version = '0.0.1' ).

:- dynamic etat/2.

% assure_copies : construit une fois les copies et lance les compilations ; les résultats sont dans etat/2
assure_copies :-
    (   etat(pret, oui) -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        copie_de_la_base(Base, CopieSans), copie_de_la_base(Base, CopieAvec),
        registre_pour_la_copie(Reg, Version), atom_concat('--version=', Version, OptVersion),
        generer(Reg, CopieAvec, [OptVersion], Gen, GErr),
        ( Gen == 0 -> true ; throw(generation_en_erreur(Gen, GErr)) ),
        % R1 : sans fichier de défauts et sans option : erreur, aucun index
        lancer_tout(CopieSans, ['30'], E1, Err1), assertz(etat(r1, E1-Err1)),
        directory_file_path(CopieSans, 'requetes_index.pl', I1), directory_file_path(CopieSans, 'requetes_index.code.empreinte', P1),
        ( exists_file(I1) -> Ix1 = oui ; Ix1 = non ), ( exists_file(P1) -> Em1 = oui ; Em1 = non ), assertz(etat(r1_fichiers, Ix1-Em1)),
        % R2 : --sans-registre déclaré
        lancer_tout(CopieSans, ['30', '--sans-registre'], E2, Err2), assertz(etat(r2, E2-Err2)),
        % R4 : --sans-registre alors que la base contient le fichier de défauts : refusé
        lancer_tout(CopieAvec, ['30', '--sans-registre'], E4, Err4), assertz(etat(r4, E4-Err4)),
        directory_file_path(CopieAvec, 'requetes_index.pl', I4), ( exists_file(I4) -> Ix4 = oui ; Ix4 = non ), assertz(etat(r4_fichiers, Ix4)),
        % R3 : avec le fichier de défauts
        lancer_tout(CopieAvec, ['30'], E3, Err3), assertz(etat(r3, E3-Err3)),
        assertz(etat(sans, CopieSans)), assertz(etat(avec, CopieAvec)), assertz(etat(registre, Reg)),
        assertz(etat(pret, oui)) ).

% les paramètres et les entrées de requetes_index.code.empreinte d'une copie
empreinte_de(Copie, Es, Ps) :-
    directory_file_path(Copie, 'requetes_index.code.empreinte', F), lire_termes(F, Ts),
    memberchk(code_produit(_, requetes_index, _, _, _, Es, Ps), Ts).

index_de(Copie, Rows) :-
    directory_file_path(Copie, 'requetes_index.pl', F), lire_termes(F, Ts),
    findall(T, ( member(T, Ts), T = requete_compilee(_, _, _, _, _, _, _, _) ), Rows).

% les lignes d'index sont des requete_compilee/8 : mêmes arguments que compilation/8, dans le même ordre
vers_cmp(R, C) :- R =.. [_|As], C =.. [compilation|As].

% comparer_index(+Retenus, +RowsSans, +RowsAvec, -Violations, -Designees, -Importees) : l'oracle (mode prudent) sur deux index de même longueur ;
% Designees : nombre de lignes désignées passées de compilee à partielle ; Importees : les lignes non désignées passées à partielle (N-L)
comparer_index(Retenus, RS, RA, Viol, Des, Imp) :-
    maplist(vers_cmp, RS, CS), maplist(vers_cmp, RA, CA),
    length(CS, K), length(CA, K2),
    (   K == K2 -> true ; format(user_error, "index de longueurs différentes : ~d, ~d~n", [K, K2]), fail ),
    cles_designees(Retenus, CS, Cles),
    comparer_paires(CS, CA, Retenus, Cles, 0, Viol, 0, Des, [], Imp).

comparer_paires([], [], _, _, V, V, D, D, I, I).
comparer_paires([A|As], [B|Bs], Retenus, Cles, V0, V, D0, D, I0, I) :-
    A = compilation(N, L, _, _, _, St, _, _),
    (   verifier_ligne(prudent, Retenus, Cles, A, B) -> V1 = V0
    ;   format(user_error, "violation : ~q -> ~q~n", [A, B]), V1 is V0 + 1 ),
    (   St == compilee, B = compilation(_, _, _, _, _, partielle, _, _), A \== B
    ->  (   ids_de(Retenus, N, L, [_|_]) -> D1 is D0 + 1, I1 = I0 ; D1 = D0, I1 = [N-L|I0] )
    ;   D1 = D0, I1 = I0 ),
    comparer_paires(As, Bs, Retenus, Cles, V1, V, D1, D, I1, I).

re_replace_tout(T, De, Vers, R) :- atomic_list_concat(Ps, De, T) -> atomic_list_concat(Ps, Vers, R0), atom_string(R0, R) ; R = T.
ecrire_texte(F, T) :- setup_call_cleanup(open(F, write, O, [encoding(utf8)]), format(O, "~s", [T]), close(O)).
ajouter_au_fichier(F, Texte) :- setup_call_cleanup(open(F, append, O, [encoding(utf8)]), format(O, "~s", [Texte]), close(O)).

:- begin_tests(c14_compiler_tout, [condition(base_disponible), setup(assure_copies)]).

test(sans_fichier_de_defauts_ni_option_compiler_tout_s_arrete_et_n_ecrit_aucun_index) :-
    etat(r1, E-Err), assertion(E \== 0),
    assertion(sub_string(Err, _, _, _, "defauts_ressource.pl")),
    assertion(( sub_string(Err, _, _, _, "existence_error") ; sub_string(Err, _, _, _, "does not exist") )),   % le message de l'erreur existence_error
    etat(r1_fichiers, Ix-Em), assertion(Ix == non), assertion(Em == non).

test(l_option_sans_registre_compile_l_index_et_le_declare_dans_l_empreinte) :-
    etat(r2, E-Err), ( E == 0 -> true ; format(user_error, "~s", [Err]) ), assertion(E == 0),
    etat(sans, Copie), empreinte_de(Copie, Es, Ps),
    assertion(memberchk(sans_registre, Ps)),
    assertion(\+ memberchk(entree('defauts_ressource.pl', _), Es)),
    directory_file_path(Copie, 'requetes_index.pl', I), assertion(exists_file(I)).

test(sans_registre_est_refuse_si_la_base_contient_le_fichier_de_defauts) :-
    etat(r4, E-Err), assertion(E \== 0), assertion(Err \== ""), etat(r4_fichiers, Ix), assertion(Ix == non).

test(avec_le_fichier_de_defauts_il_est_une_entree_de_l_index_et_sans_registre_n_est_pas_declare) :-
    etat(r3, E-Err), ( E == 0 -> true ; format(user_error, "~s", [Err]) ), assertion(E == 0),
    etat(avec, Copie), empreinte_de(Copie, Es, Ps),
    directory_file_path(Copie, 'defauts_ressource.pl', D), sha256_fichier(D, Sha),
    assertion(memberchk(entree('defauts_ressource.pl', Sha), Es)),
    assertion(\+ memberchk(sans_registre, Ps)).

test(metamorphique_l_index_avec_registre_ne_differe_de_l_index_sans_registre_que_par_les_lignes_designees_ou_importees) :-
    etat(sans, CS), etat(avec, CA), etat(registre, Reg),
    index_de(CS, Rs), index_de(CA, Ra), assertion(Rs \== []),
    lire_registre_dicts(Reg, Es), modele(Es, Retenus, _, _),
    comparer_index(Retenus, Rs, Ra, Viol, _, _), assertion(Viol == 0).

test(l_index_sans_registre_devient_perime_si_le_fichier_de_defauts_apparait_ensuite) :-
    etat(sans, Copie), racine(R),
    controler_chaine(Copie, R, M0), assertion(\+ memberchk(requetes_index-_, M0)),
    controler_produit(Copie, R, requetes_index, V0), assertion(V0 == ok),
    etat(avec, CopieAvec), directory_file_path(CopieAvec, 'defauts_ressource.pl', Src), directory_file_path(Copie, 'defauts_ressource.pl', Dst),
    copy_file(Src, Dst),
    setup_call_cleanup(true,
        ( controler_chaine(Copie, R, M1), assertion(memberchk(requetes_index-_, M1)),
          controler_produit(Copie, R, requetes_index, V1), assertion(V1 == perime(registre_ajoute)) ),
        delete_file(Dst)),
    controler_chaine(Copie, R, M2), assertion(\+ memberchk(requetes_index-_, M2)).

test(registre_ajoute_meme_sans_le_parametre_sans_registre_dans_l_empreinte_de_l_index) :-
    % un index d'avant C14, ou dont le paramètre a été retiré à la main : dès que le registre est dans la base et pas parmi les entrées de l'index
    etat(sans, Copie), racine(R), directory_file_path(Copie, 'requetes_index.code.empreinte', Em),
    etat(avec, CopieAvec), directory_file_path(CopieAvec, 'defauts_ressource.pl', Src), directory_file_path(Copie, 'defauts_ressource.pl', Dst),
    read_file_to_string(Em, Original, [encoding(utf8)]), assertion(sub_string(Original, _, _, _, "sans_registre")),
    split_string(Original, "", "", [T0]), re_replace_tout(T0, "sans_registre", "autre_parametre", T1),
    setup_call_cleanup(( copy_file(Src, Dst), ecrire_texte(Em, T1) ),
        ( controler_produit(Copie, R, requetes_index, V), assertion(V == perime(registre_ajoute)),
          controler_chaine(Copie, R, M), assertion(memberchk(requetes_index-_, M)) ),
        ( delete_file(Dst), ecrire_texte(Em, Original) )),
    controler_produit(Copie, R, requetes_index, V2), assertion(V2 == ok).

test(modifier_le_fichier_de_defauts_rend_l_index_perime_le_supprimer_aussi) :-
    etat(avec, Copie), racine(R), directory_file_path(Copie, 'defauts_ressource.pl', F),
    controler_chaine(Copie, R, M0), assertion(\+ memberchk(requetes_index-_, M0)),
    read_file_to_string(F, Original, []),
    setup_call_cleanup(true,
        (   ajouter_au_fichier(F, "\n% modifié par le test\n"),
            controler_chaine(Copie, R, M1),
            assertion(memberchk(requetes_index-differences(['base:defauts_ressource.pl'-modifie]), M1)),
            delete_file(F),
            controler_chaine(Copie, R, M2),
            assertion(memberchk(requetes_index-differences(['base:defauts_ressource.pl'-absent]), M2)) ),
        setup_call_cleanup(open(F, write, O, [encoding(utf8)]), format(O, "~s", [Original]), close(O))),
    controler_chaine(Copie, R, M3), assertion(\+ memberchk(requetes_index-_, M3)).

:- end_tests(c14_compiler_tout).

% ================================================================================================================================
% Niveau base avec le registre réel : les lignes désignées, calculées avec et sans registre (la liste vient du registre)
% ================================================================================================================================

cibles_du_registre(Retenus, Cibles) :-
    findall(N-L, ( member(N-L-_-_, Retenus), memberchk(L, [en, fr]) ), Cs0), sort(Cs0, Cibles).

lancer_sonde(Copie, Cibles, Sortie, Exit, Err) :-
    programme('tests/plunit/donnees_defauts/sonde_base_c14.pl', Prog), racine(R),
    nouveau_dossier(D), directory_file_path(D, 'cibles.pl', Cf), directory_file_path(D, 'sortie.pl', Sortie),
    setup_call_cleanup(open(Cf, write, O, [encoding(utf8)]), forall(member(N-L, Cibles), format(O, "~q.~n", [cible(N, L)])), close(O)),
    nouveau_dossier(Vide),
    lancer(Prog, [R, Copie, Cf, Sortie, Vide], R, Exit, _, Err).

:- dynamic sonde/3.

preparer_sondes :-
    (   sonde(pret, _, _) -> true
    ;   assure_copies, etat(sans, CS), etat(avec, CA), etat(registre, Reg),
        lire_registre_dicts(Reg, Es), modele(Es, Retenus, _, _), cibles_du_registre(Retenus, Cibles),
        lancer_sonde(CS, Cibles, SortieSans, E1, Err1), ( E1 == 0 -> true ; throw(sonde_sans_en_erreur(E1, Err1)) ),
        lancer_sonde(CA, Cibles, SortieAvec, E2, Err2), ( E2 == 0 -> true ; throw(sonde_avec_en_erreur(E2, Err2)) ),
        lire_termes(SortieSans, TsS), lire_termes(SortieAvec, TsA),
        assertz(sonde(sans, Retenus, TsS)), assertz(sonde(avec, Retenus, TsA)), assertz(sonde(pret, oui, oui)) ).

est_dans(Liste, X) :- memberchk(X, Liste).

% la ligne N-L de la sonde
ligne_sonde(Ts, N, L, C) :- member(ligne(_, N, L, C), Ts), !.

% Adjudication de l'orchestrateur du 20/12 (C24, § 12 de docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md). Le détecteur C24 est évalué après
% C14 (corriger_lot3) : la ligne 25F72(SQUID) fr (« + apothéose, déification »), désignée par RES-0001, est compilee à l'étape de C14, qui la
% rend partielle (defaut_de_ressource), puis C24 lui ajoute parenthese_non_lue ; sans registre elle n'est partielle que par C24. Elle n'est donc
% plus un passage compilee -> partielle imputable à C14 seule (la sonde « sans » la compte déjà partielle), mais elle garde ses raisons et
% reçoit en plus celle de C14. Cette exception est l'UNIQUE ligne de ce cas : ses raisons sans registre sont exactement [parenthese_non_lue(_)],
% son statut est partielle des deux côtés, tout le reste est identique, et ses raisons avec registre sont celles de sans plus une raison
% defaut_de_ressource(Id) par entrée qui la désigne.
ligne_c24_puis_c14('25F72(SQUID)', fr).

ligne_partielle_par_c24_puis_c14(Retenus,
                                 compilation(N, L, T, S, Ne, partielle, Rs0, Fa),
                                 compilation(N, L, T, S, Ne, partielle, Rs1, Fa)) :-
    ligne_c24_puis_c14(N, L), ids_de(Retenus, N, L, Ids), Ids \== [],
    Rs0 = [parenthese_non_lue(_)],
    findall(defaut_de_ressource(I), member(I, Ids), Nv), append(Rs0, Nv, At), msort(At, A1), msort(Rs1, A2), A1 == A2.

% l'ensemble des passages de l'ancienne chaîne (sans C24) : les passages d'aujourd'hui et la ligne que C24 sort de l'ensemble
ancien_ensemble_avant_c24(Passages, Ligne, Ancien) :- sort([Ligne|Passages], Ancien).

:- begin_tests(c14_base_registre, [condition(base_et_registre), setup(preparer_sondes)]).

test(le_registre_de_la_base_est_charge_ou_son_absence_declaree_sinon_erreur) :-
    % la base de l'index sans registre déclare son absence ; la base avec registre a le fichier ; un dossier sans l'un ni l'autre : erreur
    sonde(sans, _, TsS), sonde(avec, _, TsA),
    assertion(memberchk(chargement(_, ok), TsS)), assertion(memberchk(chargement(_, ok), TsA)),
    assertion(memberchk(chargement_vide(erreur(error(existence_error(_, _), _))), TsS)),
    assertion(memberchk(chargement_vide(erreur(error(existence_error(_, _), _))), TsA)).

test(aucune_erreur_dans_les_compilations_avec_et_sans_registre) :-
    sonde(sans, _, TsS), sonde(avec, _, TsA),
    findall(E, member(erreur(_, _, _, E), TsS), Es1), findall(E, member(erreur(_, _, _, E), TsA), Es2),
    assertion(Es1 == []), assertion(Es2 == []).

test(chaque_ligne_suit_la_regle_c14_et_s1_seules_les_designees_et_les_importees_changent) :-
    sonde(sans, Retenus, TsS), sonde(avec, _, TsA),
    findall(C, member(ligne(_, _, _, C), TsS), Rows), cles_designees(Retenus, Rows, Cles),
    forall(member(ligne(_, N, L, C0), TsS),
           (   ligne_sonde(TsA, N, L, C1)
           ->  (   verifier_ligne(prudent, Retenus, Cles, C0, C1) -> true
               ;   ligne_partielle_par_c24_puis_c14(Retenus, C0, C1) -> true
               ;   format(user_error, "ligne ~w ~w :~n  sans ~q~n  avec ~q~n", [N, L, C0, C1]), fail )
           ;   format(user_error, "ligne ~w ~w absente de la sonde avec registre~n", [N, L]), fail )).

test(les_lignes_qui_passent_de_compilee_a_partielle_sont_celles_de_la_specification) :-
    sonde(sans, Retenus, TsS), sonde(avec, _, TsA), etat(registre, Reg),
    findall(N-L, ( member(ligne(cible, N, L, compilation(_, _, _, _, _, compilee, _, _)), TsS),
                   ligne_sonde(TsA, N, L, compilation(_, _, _, _, _, partielle, _, _)) ), Passages0), sort(Passages0, Passages),
    lire_registre_dicts(Reg, Es),
    % l'ancien ensemble (§ 8, mesure) : les racines 95B(NOM) du registre (famille F-DECALAGE-95B-RACINES, fr) et 25F72(SQUID)
    findall(N-fr, ( member(E, Es), get_dict(famille, E, Fam), Fam \== null, en_atome(Fam, 'F-DECALAGE-95B-RACINES'),
                    en_atome(E.categorie, erreur_confirmee), en_atome(E.notation, N), member(N-fr-_-_, Retenus) ), Racines0),
    sort(['25F72(SQUID)'-fr|Racines0], Anciennes),
    partition(est_dans(Anciennes), Passages, Anciens, Autres), length(Anciens, NAnc), length(Passages, NP),
    % § 8 : 40 lignes fr (39 racines 95B(NOM) et 25F72(SQUID)) ; décision du 15/12 : « 42 lignes » avec les deux lignes 25G3(ORANGE-TREE) fr
    % de l'index : une même ligne (25G3(ORANGE-TREE), fr) écrite deux fois dans l'index, soit 41 lignes DISTINCTES (la sonde en compte une par ligne).
    % Adjudication du 20/12 (C24) : le passage C14 se définit sur les lignes compilee SANS registre dans la chaîne complète, C24 comprise. La ligne
    % 25F72(SQUID) fr (« + apothéose, déification ») porte parenthese_non_lue par C24 même sans registre : elle n'est plus compilee sans registre,
    % donc plus un passage imputable à C14 seule. L'ancien compte (41 passages, dont 40 de l'ancien ensemble) devient 40 (dont 39) ; la différence
    % est cette seule ligne, vérifiée ci-dessous (et non seulement par le nombre).
    (   NAnc == 39, NP == 40 -> true
    ;   format(user_error, "passages (~d, dont ~d de l'ancien ensemble) : ~q~n", [NP, NAnc, Passages]) ),
    assertion(NAnc == 39), assertion(NP == 40),
    % la différence avec l'ancien compte (40 / 41) est EXACTEMENT 25F72(SQUID) fr : partielle sans registre pour la seule raison C24, partielle avec
    % registre, avec ses raisons plus celles de C14 ; c'est la seule ligne déjà non compilee sans registre dont les raisons changent avec le registre
    ligne_c24_puis_c14(NS, LS),
    ligne_sonde(TsS, NS, LS, CS0), ligne_sonde(TsA, NS, LS, CS1),
    assertion(ligne_partielle_par_c24_puis_c14(Retenus, CS0, CS1)),
    assertion(\+ memberchk(NS-LS, Passages)),
    ancien_ensemble_avant_c24(Passages, NS-LS, AncienPassages), length(AncienPassages, NPAncien),
    assertion(NPAncien == 41),
    partition(est_dans(Anciennes), AncienPassages, AnciensAvantC24, _), length(AnciensAvantC24, NAncAvant), assertion(NAncAvant == 40),
    findall(N1-L1, ( member(ligne(_, N1, L1, compilation(_, _, _, _, _, St0, Rs0b, _)), TsS), St0 \== compilee,
                     ligne_sonde(TsA, N1, L1, compilation(_, _, _, _, _, _, Rs1b, _)), Rs0b \== Rs1b ), Changees0),
    sort(Changees0, Changees), assertion(Changees == [NS-LS]),
    forall(member(_-L, Anciens), assertion(L == fr)),
    forall(member(N-L, Autres),
           (   member(N-L-Id-_, Retenus), memberchk(Id, ['RES-0119', 'RES-0120', 'RES-0125']) -> true
           ;   format(user_error, "passage inattendu : ~w ~w~n", [N, L]), fail )),
    forall(member(N-L, Passages),
           (   ligne_sonde(TsS, N, L, compilation(_, _, _, _, _, _, Rs0, _)), ligne_sonde(TsA, N, L, compilation(_, _, _, _, _, _, Rs1, _)),
               append(Rs0, Nouvelles, Rs1), assertion(Nouvelles = [defaut_de_ressource(_)]) )).

test(une_ligne_non_designee_dont_la_jumelle_n_est_pas_designee_ne_change_pas_meme_avec_c8_et_c9) :-
    % les sœurs et les jumelles sans désignation : inchangées (S1 ne concerne que la jumelle d'une ligne désignée)
    sonde(sans, Retenus, TsS), sonde(avec, _, TsA),
    forall(( member(ligne(Role, N, L, C0), TsS), \+ ids_de(Retenus, N, L, [_|_]),
             ( autre_langue_de(L, L2) -> ids_de(Retenus, N, L2, []) ; true ) ),
           (   ligne_sonde(TsA, N, L, C1), C1 == C0 -> true
           ;   format(user_error, "~w ~w ~w a changé : ~q -> ~q~n", [Role, N, L, C0, C1]), fail )).

test(s1_les_lignes_importees_sont_des_jumelles_compilees_de_type_individu_ou_recit_d_une_ligne_designee) :-
    sonde(sans, Retenus, TsS), sonde(avec, _, TsA),
    findall(N-L-T, ( member(ligne(_, N, L, compilation(_, _, T, _, _, compilee, _, _)), TsS), \+ ids_de(Retenus, N, L, [_|_]),
                     ligne_sonde(TsA, N, L, compilation(_, _, _, _, _, partielle, Rs, _)), member(defaut_de_ressource_importe(_), Rs) ), Is0),
    sort(Is0, Is), length(Is, NI),
    format(user_error, "S1 : ~d lignes non désignées passées à partielle (valeur mesurée du § 8 : 39, toutes en, recit, 95B(NOM))~n", [NI]),
    assertion(NI >= 1),
    forall(member(N-L-T, Is),
           (   memberchk(T, [individu, recit]), autre_langue_de(L, L2), ids_de(Retenus, N, L2, [_|_]) -> true
           ;   format(user_error, "importée hors périmètre : ~w ~w ~w~n", [N, L, T]), fail )).

test(s1_95B_HELEN_en_importe_la_cle_du_libelle_fr_designe) :-
    sonde(sans, Retenus, TsS), sonde(avec, _, TsA),
    ligne_sonde(TsS, '95B(HELEN)', en, C0), ligne_sonde(TsA, '95B(HELEN)', en, C1),
    C0 = compilation(N, L, T, S, Ne, St0, Rs0, Fa),
    assertion(St0 == compilee), assertion(T == recit),
    S = requete(_, F), cles_de(F, Ks), assertion(Ks == ['HELEN', 'HYPSIPYLE']),       % l'exemple de la spécification : nom(v(p), ['HELEN', 'HYPSIPYLE'])
    ids_de(Retenus, '95B(HELEN)', fr, Ids), assertion(Ids \== []),
    C1 = compilation(N, L, T, S, Ne, St1, Rs1, Fa),
    assertion(St1 == partielle),
    findall(defaut_de_ressource_importe(I), member(I, Ids), Nv), append(Rs0, Nv, At), msort(At, A1), msort(Rs1, A2), assertion(A1 == A2).

test(s1_les_quatre_individus_dont_la_suffisante_n_importe_aucune_cle_restent_compilee,
     [forall(member(N, ['98B(AUGUSTUS)9', '98B(CAESAR)9', '98B(VESPASIAN)9', '98C(LIVIA)9']))]) :-
    sonde(sans, _, TsS), sonde(avec, _, TsA),
    ligne_sonde(TsS, N, en, C0), ligne_sonde(TsA, N, en, C1),
    C0 = compilation(_, _, T, _, _, St, _, _), assertion(T == individu), assertion(St == compilee),
    assertion(C1 == C0).

test(les_lignes_deja_partielles_pour_le_seul_voisinage_n_ont_pas_la_raison_c14,
     [forall(member(N-L, ['92L7213'-fr, '92L7214'-fr, '92L7224'-fr, '96A1913'-fr]))]) :-
    sonde(sans, _, TsS), sonde(avec, _, TsA),
    ligne_sonde(TsS, N, L, C0), ligne_sonde(TsA, N, L, C1),
    assertion(C1 == C0), C1 = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle),
    assertion(\+ memberchk(defaut_de_ressource(_), Rs)).

:- end_tests(c14_base_registre).

% ================================================================================================================================
% Index complet : deux requetes_index.pl compilés, avec et sans registre (OEDIPAMAAS_INDEX_C14, OEDIPAMAAS_INDEX_SANS_C14)
% ================================================================================================================================

index_complet_disponible :-
    getenv('OEDIPAMAAS_INDEX_C14', A), getenv('OEDIPAMAAS_INDEX_SANS_C14', B), exists_file(A), exists_file(B),
    registre_reel(_).

:- begin_tests(c14_index_complet, [condition(index_complet_disponible)]).

test(l_index_avec_registre_ne_differe_de_l_index_sans_registre_que_par_les_designees_et_les_importees) :-
    getenv('OEDIPAMAAS_INDEX_C14', Fa), getenv('OEDIPAMAAS_INDEX_SANS_C14', Fs), registre_reel(Reg),
    lire_registre_dicts(Reg, Es), modele(Es, Retenus, _, _),
    lire_index(Fs, Rs), lire_index(Fa, Ra), length(Rs, Lignes),
    comparer_index(Retenus, Rs, Ra, Viol, Des, Imp), length(Imp, NImp),
    format(user_error, "index complet : ~d lignes, ~d désignées compilee -> partielle, ~d importées (S1), ~d violations~n", [Lignes, Des, NImp, Viol]),
    assertion(Viol == 0), assertion(Lignes > 0),
    assertion(Des == 42),                           % § 8 : 42 lignes d'index (41 notations : 25G3(ORANGE-TREE) fr y est deux fois)
    assertion(NImp >= 1),                           % S1 : valeur mesurée du § 8 : 39 (rapportée sur la sortie d'erreur, non utilisée comme oracle)
    forall(member(N-L, Imp), ( autre_langue_de(L, L2), ids_de(Retenus, N, L2, [_|_]) -> true ; format(user_error, "importée hors périmètre : ~w ~w~n", [N, L]), fail )).

lire_index(F, Rows) :-
    lire_termes(F, Ts), findall(T, ( member(T, Ts), T = requete_compilee(_, _, _, _, _, _, _, _) ), Rows).

:- end_tests(c14_index_complet).
