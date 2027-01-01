/*  Compléments aux tests de l'outil d'extraction des candidats de K du jeu SEL (outils/sel/candidats_k.pl) et de son compteur (outils/sel/compter_candidats.pl).
    Les valeurs attendues viennent de la spécification (sel_jeu/SPEC_OUTIL_CANDIDATS_K.md, §§ 3 à 5) et de la décision SEL.Q3 (aucune restriction ni exclusion de sens ;
    l'absence d'un sens n'est jamais sa négation ; un lexique partiel n'est pas un mot inconnu), jamais des sorties de l'outil. Ce fichier complète
    tests/plunit/test_candidats_k.pl (qu'il ne modifie pas) ; tous ses prédicats portent le préfixe `cx_` : les deux fichiers peuvent être chargés dans le même processus.

    Ce qu'il ajoute :
      - l'inversion des identifiants de nœuds entiers pour v, a (satellite compris) et r ;
      - des assertions ligne par ligne sur les colonnes appuis, ressources, ouvert_autre et postulat ;
      - les refus (code 2, aucune sortie) : CR, NUL, U+FFFD ou UTF-8 invalide dans un lemme ; --base vide ou invalide ;
      - l'empreinte de MOTS.tsv au manifeste (SHA-256 des octets) ;
      - un triplet à plus de 100 sens, sans plafond silencieux (jusqu'au compteur) ;
      - compter_candidats.pl : comptes sur un petit cas calculé à la main, refus d'une ligne trop courte, lemmes numériques gardés comme lemmes.

    Les K de test sont jetables, construits dans un dossier temporaire depuis les extraits redistribuables de tests/donnees_ci/ (oedipamaas/k/configs/ci.pl) :
      - complet : ci.pl en mode complet ;
      - multi   : comme complet, plus des fichiers WordNet des verbes et des adjectifs ÉCRITS PAR CE FICHIER (config `wordnet_autres_fichiers`) : des offsets connus,
                  un satellite d'adjectif, un verbe à 105 synsets.
    Ils portent usage(tests) : l'outil se lance avec --k-essai.

    Deux tests (marqués) appellent des prédicats internes de l'outil (nature_et_id/3, fondement_texte/3, ressources_et_appuis/3) dans un sous-processus : K ne rend aucun
    nœud entier de catégorie r (WordNet des adverbes non lu) ni aucun sens de fondement postulat (un postulat ne soutient que des inclusions), donc ces deux cas
    de la spécification (§ 4 : `r`, `postulat`) ne peuvent pas être provoqués par un K sain.  */
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- encoding(utf8).

:- prolog_load_context(directory, D), file_directory_name(D, D1), file_directory_name(D1, R), assertz(cx_racine(R)).
:- dynamic cx_racine/1, cx_k/2.

% --- les K de test ----------------------------------------------------------------------------------------------------------------------
cx_remplacer(T, A, N, T1) :-
    (   sub_string(T, Av, _, Ap, A), \+ ( sub_string(T, Av2, _, _, A), Av2 > Av ) -> true ; throw(configuration_ci_changee(A)) ),
    sub_string(T, 0, Av, _, Avant), sub_string(T, _, Ap, 0, Apres), string_concat(Avant, N, X), string_concat(X, Apres, T1).

cx_dossier_k(Nom, D) :-
    (   cx_k(Nom, D0) -> D = D0
    ;   tmp_file(cx_candidats_k, T), make_directory_path(T), cx_construire_k(Nom, T, D), assertz(cx_k(Nom, D)) ).

cx_construire_k(Nom, Tmp, Sortie) :-
    cx_racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    directory_file_path(R, 'oedipamaas/k/configs/ci.pl', Ci), directory_file_path(R, 'oedipamaas/k/configs/jugements_ci.pl', Jug),
    directory_file_path(Tmp, k, Sortie),
    directory_file_path(Tmp, cfg, Cfg), make_directory_path(Cfg),
    directory_file_path(Cfg, 'ci.pl', CfgCi),                 % le nom `ci.pl` : l'identifiant de la rédaction (INV-C1) le porte
    read_file_to_string(Ci, T0, [encoding(utf8)]),
    cx_remplacer(T0, "], iconographie_fr, attestees_seules).", "], iconographie_fr, complet).", T1),
    (   Nom == multi
    ->  % WordNet de test : une copie de l'extrait nominal du dépôt (même empreinte) à côté des fichiers de test, dans un dossier qui est la ressource déclarée
        directory_file_path(Tmp, wn, Wn), directory_file_path(Wn, dict, Dict), make_directory_path(Dict),
        directory_file_path(R, 'tests/donnees_ci/wordnet/dict/data.noun', Noun), directory_file_path(Dict, 'data.noun', NounC), copy_file(Noun, NounC),
        directory_file_path(Dict, 'data.verb', FV), directory_file_path(Dict, 'data.adj', FA),
        cx_ecrire_wordnet(FV, FA),
        atom_string(Wn, WnS),
        cx_remplacer_tout(T1, "tests/donnees_ci/wordnet", WnS, T1b),
        format(string(Ajout), "~nconfig(wordnet_autres_fichiers, [f(v, ~q), f(a, ~q)]).~n", [FV, FA]),
        string_concat(T1b, Ajout, T2)
    ;   T2 = T1 ),
    setup_call_cleanup(open(CfgCi, write, S, [encoding(utf8)]), write(S, T2), close(S)),
    directory_file_path(Cfg, 'jugements_ci.pl', JugC), copy_file(Jug, JugC),
    process_create(path(swipl), [P, '--config', CfgCi, '--sortie', Sortie],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(construction_de_k_echouee(Nom, Statut, Err)) ).

cx_remplacer_tout(T, A, N, T1) :- atomic_list_concat(Parts, A, T), atomic_list_concat(Parts, N, T1a), atom_string(T1a, T1).

% les fichiers WordNet de test (format de dict/data.verb et dict/data.adj de WordNet 3.0), des offsets connus :
%   verbes : lamb (offsets 42 et 12345678), testverb (12345678 et 99999999), multisens (105 synsets, offsets 20001 à 20105) ;
%   adjectifs : beau (offset 7, tête `a`, et offset 8, SATELLITE `s`), joli(p) (offset 7), fort(ip) (offset 1234567).
cx_ecrire_wordnet(FV, FA) :-
    findall(Off-Ligne, ( member(Off-Corps, [ 42-"01 lamb 0", 12345678-"02 lamb 1 testverb 0", 99999999-"01 testverb 1" ]),
                         format(string(Ligne), "~|~`0t~d~8+ 29 v ~s 000 00 | glose du verbe ~d", [Off, Corps, Off]) ), Ls1),
    findall(Off-Ligne, ( between(1, 105, I), Off is 20000 + I,
                         format(string(Ligne), "~|~`0t~d~8+ 29 v 01 multisens 0 000 00 | sens ~d de multisens", [Off, I]) ), Ls2),
    append(Ls1, Ls2, Ls), keysort(Ls, Tri), pairs_values(Tri, Lignes),
    cx_ecrire_lignes(FV, Lignes),
    cx_ecrire_lignes(FA, [ "00000007 00 a 02 beau 0 joli(p) 0 000 | glose de la tête beau",
                           "00000008 00 s 02 beau 1 mignon 0 000 | glose du satellite",
                           "01234567 00 a 01 fort(ip) 0 000 | glose de fort" ]).
cx_ecrire_lignes(F, Lignes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]), forall(member(L, Lignes), format(S, "~s~n", [L])), close(S)).

% --- l'outil, en sous-processus ---------------------------------------------------------------------------------------------------------
cx_ecrire_mots(Triplets, F) :-
    tmp_file(cx_mots, T), atom_concat(T, '.tsv', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]),
                       ( format(S, "langue\tcat\tlemme~n", []), forall(member(L-C-W, Triplets), format(S, "~w\t~w\t~w~n", [L, C, W])) ), close(S)).
% des octets exacts (CR, NUL, UTF-8 invalide) : une liste d'octets
cx_ecrire_octets(Octets, F) :-
    tmp_file(cx_mots_bin, T), atom_concat(T, '.tsv', F),
    setup_call_cleanup(open(F, write, S, [type(binary)]), forall(member(B, Octets), put_byte(S, B)), close(S)).
cx_octets_texte(Texte, Octets) :- string_codes(Texte, Cs), phrase(cx_utf8(Cs), Octets).
cx_utf8([]) --> [].
cx_utf8([C|Cs]) --> { C < 0x80 }, !, [C], cx_utf8(Cs).
cx_utf8([C|Cs]) --> { C < 0x800 }, !, { B1 is 0xC0 \/ (C >> 6), B2 is 0x80 \/ (C /\ 0x3F) }, [B1, B2], cx_utf8(Cs).
cx_utf8([C|Cs]) --> { B1 is 0xE0 \/ (C >> 12), B2 is 0x80 \/ ((C >> 6) /\ 0x3F), B3 is 0x80 \/ (C /\ 0x3F) }, [B1, B2, B3], cx_utf8(Cs).

cx_sortie_neuve(D) :- tmp_file(cx_sortie_candidats, D).

cx_lancer_args(MF, Sortie, Args, Code, Out, Err) :-
    cx_racine(R), directory_file_path(R, 'outils/sel/candidats_k.pl', Outil),
    process_create(path(swipl), [Outil, MF, Sortie|Args],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).
cx_lancer(Mots, NomK, Extra, Code, Sortie, Out, Err) :-
    (   is_list(Mots) -> cx_ecrire_mots(Mots, MF) ; MF = Mots ),
    cx_sortie_neuve(Sortie), cx_dossier_k(NomK, DK),
    cx_lancer_args(MF, Sortie, ['--k', DK|Extra], Code, Out, Err).
cx_executer(Mots, NomK, Sortie) :-
    cx_lancer(Mots, NomK, ['--k-essai'], Code, Sortie, _, Err),
    (   Code =:= 0 -> true ; throw(outil_en_echec(Code, Err)) ).

cx_lire_tsv(Sortie, Nom, Lignes) :-
    directory_file_path(Sortie, Nom, F), read_file_to_string(F, T, [encoding(utf8)]),
    split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0),
    maplist([L, Cs]>>split_string(L, "\t", "", Cs), Ls, Lignes).
cx_candidats(Sortie, Lignes) :- cx_lire_tsv(Sortie, 'candidats_k.tsv', [_|Lignes]).
cx_mots_k(Sortie, Lignes) :- cx_lire_tsv(Sortie, 'mots_k.tsv', [_|Lignes]).
cx_manifeste(Sortie, M) :-
    directory_file_path(Sortie, 'MANIFESTE_candidats.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)).

cx_du_triplet(Lignes, L, C, W, Rs) :-
    atom_string(L, LS), atom_string(C, CS), atom_string(W, WS),
    include({LS, CS, WS}/[[L1, C1, W1|_]]>>( L1 == LS, C1 == CS, W1 == WS ), Lignes, Rs).
cx_col(N, Ligne, V) :- nth1(N, Ligne, V).       % 4 noeud, 5 nature, 6 identifiant, 7 fondement, 8 ressources, 9 appuis

% sens/4 en-processus sur le K chargé, sous la forme de la colonne noeud (write_canonical)
cx_ecrit(T, S) :- with_output_to(string(S), write_canonical(T)).
cx_sens_directs(L, C, W, Strs) :-
    findall(N, connaissances_k:sens(L, C, W, N), Ns0), sort(Ns0, Ns), maplist(cx_ecrit, Ns, Strs).

% l'empreinte de référence : sha256sum, indépendante de la bibliothèque crypto
cx_sha(F, Hex) :-
    process_create(path(sha256sum), [F], [stdout(pipe(O))]), read_string(O, _, T), close(O), split_string(T, " ", "", [Hex|_]).

% une sortie refusée : code 2, rien d'écrit (ni dossier, ni fichier), un message sur la sortie d'erreur, rien sur la sortie standard
cx_refus_sans_sortie(MF, Extra, Err) :-
    cx_sortie_neuve(S), cx_dossier_k(complet, DK),
    cx_lancer_args(MF, S, ['--k', DK, '--k-essai'|Extra], Code, Out, Err),
    Code == 2, \+ exists_directory(S), \+ exists_file(S), Err \== "", \+ sub_string(Out, _, _, _, " triplets, ").

% les valeurs d'un dictionnaire JSON à toutes profondeurs (pour retrouver une empreinte au manifeste sans supposer le nom de la clé)
cx_valeur_dans(V, D) :- is_dict(D), !, get_dict(_, D, X), cx_valeur_dans(V, X).
cx_valeur_dans(V, L) :- is_list(L), !, member(X, L), cx_valeur_dans(V, X).
cx_valeur_dans(V, X) :- X == V.

:- begin_tests(candidats_k_complements, [setup(true)]).

% === L'inversion des identifiants de nœuds entiers : v, a (satellite compris) ===========================================================
% noeud_wn/2 : 2·10^8 + décalage pour v, 3·10^8 + décalage pour a et s ; l'identifiant est wn30:<8 chiffres>-<v|a> (le satellite s est rendu a).
test(inversion_verbes_identifiants_et_noeuds) :-
    cx_executer([en-v-lamb, en-v-testverb], multi, S), cx_candidats(S, Ls),
    cx_du_triplet(Ls, en, v, lamb, Rs1), maplist(cx_col(4), Rs1, N1), N1 == ["200000042", "212345678"],
    maplist(cx_col(6), Rs1, I1), I1 == ["wn30:00000042-v", "wn30:12345678-v"],
    cx_du_triplet(Ls, en, v, testverb, Rs2), maplist(cx_col(4), Rs2, N2), N2 == ["212345678", "299999999"],
    maplist(cx_col(6), Rs2, I2), I2 == ["wn30:12345678-v", "wn30:99999999-v"],
    forall(member(R, Ls), ( cx_col(5, R, "wordnet"), cx_col(7, R, "attestee") )), !.
test(inversion_adjectifs_et_satellite_rendu_a) :-
    cx_executer([en-a-beau, en-a-joli, en-a-fort, en-a-mignon], multi, S), cx_candidats(S, Ls),
    cx_du_triplet(Ls, en, a, beau, Rs), maplist(cx_col(4), Rs, N), N == ["300000007", "300000008"],
    maplist(cx_col(6), Rs, I), I == ["wn30:00000007-a", "wn30:00000008-a"],        % le satellite (ss_type s, offset 8) est rendu -a
    cx_du_triplet(Ls, en, a, joli, Rj), maplist(cx_col(6), Rj, ["wn30:00000007-a"]),     % le marqueur (p) n'est pas dans le lemme
    cx_du_triplet(Ls, en, a, fort, Rf), maplist(cx_col(6), Rf, ["wn30:01234567-a"]),
    cx_du_triplet(Ls, en, a, mignon, Rm), maplist(cx_col(6), Rm, ["wn30:00000008-a"]),
    forall(member(R, Ls), ( cx_col(6, R, Id), \+ sub_string(Id, _, _, 0, "-s"), cx_col(5, R, "wordnet") )), !.
test(un_verbe_ou_un_adjectif_n_est_jamais_melange_au_nom_de_meme_lemme) :-
    % lamb existe comme nom (CI), comme verbe (fichier de test) : les groupes sont distincts par catégorie
    cx_executer([en-n-lamb, en-v-lamb, en-a-lamb], multi, S), cx_candidats(S, Ls), cx_mots_k(S, Ms),
    cx_du_triplet(Ls, en, n, lamb, Rn), Rn \== [],
    forall(member(R, Rn), ( cx_col(6, R, Id), ( sub_string(Id, _, _, 0, "-n") ; sub_string(Id, 0, _, _, "aat:") ) )),
    cx_du_triplet(Ls, en, v, lamb, Rv), length(Rv, 2),
    forall(member(R, Rv), ( cx_col(6, R, Id), sub_string(Id, _, _, 0, "-v") )),
    memberchk(["en", "a", "lamb", "0"|_], Ms), cx_du_triplet(Ls, en, a, lamb, []), !.
test(inversion_concorde_avec_K_sens_4_dans_le_processus_du_test, [true(Ecarts == [])]) :-
    cx_executer([en-v-lamb, en-v-testverb, en-a-beau, en-a-fort, en-v-multisens], multi, S), cx_candidats(S, Ls), cx_dossier_k(multi, DK),
    connaissances_k:charger(DK),
    findall(L-C-W, ( member(L-C-W, [en-v-lamb, en-v-testverb, en-a-beau, en-a-fort, en-v-multisens]),
                     cx_du_triplet(Ls, L, C, W, Rs), maplist(cx_col(4), Rs, Vus), cx_sens_directs(L, C, W, Att), Vus \== Att ), Ecarts), !.
test(inversion_aucun_noeud_entier_de_n_ne_porte_un_autre_suffixe) :-
    % cas limite : tous les entiers dont le chiffre de tête est 1 sont des noms
    cx_executer([en-n-dragon, en-n-lion], multi, S), cx_candidats(S, Ls),
    forall(( member(R, Ls), cx_col(5, R, "wordnet") ),
           ( cx_col(4, R, NS), sub_string(NS, 0, 1, _, "1"), cx_col(6, R, Id), sub_string(Id, _, _, 0, "-n") )), !.
% r : K ne rend aucun entier de catégorie r (les adverbes de WordNet ne sont pas lus : importer_wordnet.pl) ; la correspondance du § 4 est donc vérifiée sur le
% prédicat de l'outil lui-même, dans un sous-processus (4·10^8 + décalage ↔ wn30:<8 chiffres>-r), avec un cas négatif (chiffre de tête hors 1 à 4 : refus, jamais
% un identifiant inventé).
test(inversion_adverbe_r_et_refus_hors_convention) :-
    cx_harnais("forall(member(N, [400000007, 400000000, 499999999, 100000001, 200000042, 300000008]), ( user:nature_et_id(N, Nat, Id), format('~w ~w ~w~n', [N, Nat, Id]) )),
                forall(member(N, [500000001, 99999999, 0]), ( catch(( user:nature_et_id(N, _, Id), format('~w ~w~n', [N, Id]) ), error(E, _), format('~w refus ~q~n', [N, E])) ))", Sortie),
    split_string(Sortie, "\n", "", Ls),
    memberchk("400000007 wordnet wn30:00000007-r", Ls),
    memberchk("400000000 wordnet wn30:00000000-r", Ls),
    memberchk("499999999 wordnet wn30:99999999-r", Ls),
    memberchk("100000001 wordnet wn30:00000001-n", Ls),
    memberchk("200000042 wordnet wn30:00000042-v", Ls),
    memberchk("300000008 wordnet wn30:00000008-a", Ls),
    forall(member(N, ["500000001", "99999999", "0"]), ( string_concat(N, " refus ", Pref), member(L, Ls), string_concat(Pref, _, L) )),
    \+ ( member(L, Ls), ( sub_string(L, 0, _, _, "500000001 wn30") ; sub_string(L, 0, _, _, "99999999 wn30") ; sub_string(L, 0, _, _, "0 wn30") ) ), !.

% === Les colonnes appuis, ressources, ouvert_autre, fondement : ligne par ligne ============================================================
% appuis : la provenance rendue par K:fondement/2 (les éléments de prov_k/2), en write_canonical ; ressources : les ressources des sens ouverts cités, triées,
% séparées par +, sinon NA (spécification, § 4 : « NA » quand l'interface de K ne l'expose pas).
cx_mots_ouverts([ en-n-lamb, en-n-serpent, fr-n-corne, fr-n-cornet, fr-n-aigle, en-n-lion, fr-n-licorne, en-n-dragon, fr-n-lion ]).

cx_provenance(L, C, W, N, Items) :-
    findall(F, connaissances_k:fondement(sens(L, C, W, N), F), [F0]),         % une solution exactement (INV-K1)
    (   F0 = attestee(P) -> true ; F0 = postulat(_, P) -> true ; F0 = hypothese(_, P, _) ),
    P = prov_k(Items, _).

test(appuis_et_ressources_ligne_par_ligne_d_apres_K_fondement) :-
    cx_mots_ouverts(Mots), cx_executer(Mots, complet, S), cx_candidats(S, Ls), cx_dossier_k(complet, DK), connaissances_k:charger(DK),
    length(Ls, NL), NL > 20,
    forall(member(R, Ls),
           (   R = [LS, CS, WS, NS, _Nat, _Id, _Fo, Ress, Appuis], atom_string(L, LS), atom_string(C, CS), atom_string(W, WS), term_string(N, NS),
               cx_provenance(L, C, W, N, Items),
               cx_ecrit(Items, Attendu), Appuis == Attendu,
               (   Items \== [], forall(member(I, Items), I = ouvert(_, _))
               ->  findall(Re, member(ouvert(Re, _), Items), Rs0), sort(Rs0, Rs), atomic_list_concat(Rs, '+', RessA), atom_string(RessA, Ress)
               ;   Ress == "NA" ) )), !.
test(appuis_d_un_noeud_lexicalise_cite_des_relations_et_ressources_est_NA) :-
    cx_executer([en-n-lion], complet, S), cx_candidats(S, Ls), cx_du_triplet(Ls, en, n, lion, Rs),
    member(R, Rs), cx_col(7, R, "attestee"), !,
    cx_col(8, R, "NA"), cx_col(9, R, Appuis), sub_string(Appuis, 0, _, _, "[rel('rel:"), sub_string(Appuis, _, _, 0, ")]"), !.
test(noeud_ouvert_a_la_ressource_du_sens_ouvert_et_son_appui) :-
    % licorne (fr) : sens DBnary ouverts ; l'appui est ouvert(dbnary_fr, <identifiant>) et la ressource dbnary_fr
    cx_executer([fr-n-licorne], complet, S), cx_candidats(S, Ls),
    include([R]>>cx_col(5, R, "ouvert_dbnary"), Ls, Os), Os \== [],
    forall(member(R, Os), ( cx_col(6, R, Id), cx_col(8, R, "dbnary_fr"), cx_col(9, R, Appuis), format(string(Att), "[ouvert(dbnary_fr,'~w')]", [Id]), Appuis == Att )), !.

% ouvert_autre : un nœud ouvert(Id) dont l'identifiant n'est ni wn30: ni DBnary (ici les concepts de l'AAT hors du sous-arbre extrait)
test(ouvert_autre_aat_ligne_par_ligne) :-
    cx_executer([en-n-lamb], complet, S), cx_candidats(S, Ls), cx_du_triplet(Ls, en, n, lamb, Rs),
    include([R]>>cx_col(5, R, "ouvert_autre"), Rs, Os), Os = [_|_],
    forall(member(R, Os),
           (   R = [_, _, _, Noeud, _, Id, Fond, Ress, Appuis],
               sub_string(Id, 0, _, _, "aat:"),
               format(string(NoeudAtt), "ouvert('~w')", [Id]), Noeud == NoeudAtt,
               Fond == "hypothese:connaissance_non_attestee",
               Ress == "aat",
               format(string(AppuisAtt), "[ouvert(aat,'~w')]", [Id]), Appuis == AppuisAtt )), !.
test(ouvert_autre_est_exactement_les_ouverts_ni_wordnet_ni_dbnary, [true(Ecarts == [])]) :-
    cx_mots_ouverts(Mots), cx_executer(Mots, complet, S), cx_candidats(S, Ls), cx_dossier_k(complet, DK), connaissances_k:charger(DK),
    findall(L-C-W-N, ( member(R, Ls), R = [LS, CS, WS, NS, Nat|_], atom_string(L, LS), atom_string(C, CS), atom_string(W, WS), term_string(N, NS),
                       (   N = ouvert(Id)
                       ->  (   sub_atom(Id, 0, _, _, 'wn30:') -> Att = "ouvert_wordnet"
                           ;   sub_atom(Id, 0, _, _, 'http://kaiko.getalp.org/dbnary/') -> Att = "ouvert_dbnary"
                           ;   Att = "ouvert_autre" )
                       ;   integer(N) -> Att = "wordnet" ; Att = "aat" ),
                       Nat \== Att ), Ecarts),
    % le garde-fou : l'échantillon contient bien chaque nature
    forall(member(Nat, ["wordnet", "aat", "ouvert_wordnet", "ouvert_dbnary", "ouvert_autre"]), ( member(R, Ls), cx_col(5, R, Nat) )), !.
test(ouvert_autre_n_est_jamais_filtre_ni_dedoublonne_deux_sens_aat_pour_corne) :-
    % cas limite : fr/n/corne a deux concepts de l'AAT ouverts (identifiants distincts) : deux lignes, aucun filtrage (SEL.Q3)
    cx_executer([fr-n-corne], complet, S), cx_candidats(S, Ls), cx_dossier_k(complet, DK), connaissances_k:charger(DK),
    cx_du_triplet(Ls, fr, n, corne, Rs), include([R]>>cx_col(5, R, "ouvert_autre"), Rs, Os), length(Os, N), N >= 2,
    maplist(cx_col(4), Rs, Vus), cx_sens_directs(fr, n, corne, Att), Vus == Att, !.

% le fondement : une des trois formes de la spécification, jamais autre chose ; `postulat` n'est pas provoquable par un K sain (un postulat soutient une inclusion)
test(fondement_est_attestee_postulat_ou_hypothese_nature, [true(Hors == [])]) :-
    cx_mots_ouverts(Mots), cx_executer(Mots, complet, S), cx_candidats(S, Ls),
    findall(Fo, ( member(R, Ls), cx_col(7, R, Fo), \+ memberchk(Fo, ["attestee", "postulat"]), \+ sub_string(Fo, 0, _, _, "hypothese:") ), Hors), !.
test(fondement_postulat_et_formes_du_fondement_sur_le_predicat_de_l_outil) :-
    cx_harnais("forall(member(F, [attestee(prov_k([rel(a)], [])), postulat(p1, prov_k([rel(b)], [])), hypothese(connaissance_non_attestee, prov_k([], []), c),
                                   hypothese(connaissance_contestee, prov_k([rel(d)], []), c)]),
                       ( user:fondement_texte(F, Texte, Prov), format('~w ~q~n', [Texte, Prov]) )),
                catch(( user:fondement_texte(inconnu(x), T, _), format('inattendu ~w~n', [T]) ), error(E, _), format('refus ~q~n', [E]))", Sortie),
    split_string(Sortie, "\n", "", Ls),
    memberchk("attestee prov_k([rel(a)],[])", Ls), memberchk("postulat prov_k([rel(b)],[])", Ls),
    memberchk("hypothese:connaissance_non_attestee prov_k([],[])", Ls), memberchk("hypothese:connaissance_contestee prov_k([rel(d)],[])", Ls),
    \+ ( member(L, Ls), sub_string(L, 0, _, _, "inattendu") ),
    ( member(L, Ls), sub_string(L, 0, _, _, "refus ") -> true ), !.
test(ressources_sur_le_predicat_de_l_outil_triees_jointes_par_plus_sinon_NA) :-
    cx_harnais("forall(member(P, [prov_k([ouvert(wolf, x), ouvert(dbnary_fr, y), ouvert(wolf, z)], []), prov_k([ouvert(aat, 'aat:1')], []), prov_k([rel(a), rel(b)], []), prov_k([], [])]),
                       ( user:ressources_et_appuis(P, Ress, Appuis), format('~w ~w~n', [Ress, Appuis]) ))", Sortie),
    split_string(Sortie, "\n", "", Ls),
    memberchk("dbnary_fr+wolf [ouvert(wolf,x),ouvert(dbnary_fr,y),ouvert(wolf,z)]", Ls),
    memberchk("aat [ouvert(aat,'aat:1')]", Ls),
    memberchk("NA [rel(a),rel(b)]", Ls), memberchk("NA []", Ls), !.

% un sous-processus qui charge K (pour k_commun) et l'outil sans l'exécuter, et évalue un but ; la sortie standard est rendue
cx_harnais(But, Sortie) :-
    cx_racine(R), format(atom(G), "use_module('oedipamaas/k/connaissances_k'), consult('outils/sel/candidats_k.pl'), ~s", [But]),
    process_create(path(swipl), ['-g', G, '-t', halt],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Sortie), read_string(E, _, _), close(O), close(E), process_wait(Pid, _).

% === Les refus : code 2, aucune sortie ====================================================================================================
test(refus_lemme_avec_CR) :-
    cx_octets_texte("langue\tcat\tlemme\nfr\tn\tlion\nfr\tn\tli\ron\n", Os), cx_ecrire_octets(Os, MF), cx_refus_sans_sortie(MF, [], _), !.
test(refus_fin_de_ligne_CRLF) :-
    cx_octets_texte("langue\tcat\tlemme\r\nfr\tn\tlion\r\n", Os), cx_ecrire_octets(Os, MF), cx_refus_sans_sortie(MF, [], _), !.
test(refus_lemme_avec_CR_en_fin_de_ligne_seulement) :-
    cx_octets_texte("langue\tcat\tlemme\nfr\tn\tlion\nfr\tn\tchat\r\n", Os), cx_ecrire_octets(Os, MF), cx_refus_sans_sortie(MF, [], _), !.
test(refus_lemme_avec_NUL) :-
    cx_octets_texte("langue\tcat\tlemme\nfr\tn\tlion\nfr\tn\tli", A), cx_octets_texte("on\n", B), append([A, [0], B], Os),
    cx_ecrire_octets(Os, MF), cx_refus_sans_sortie(MF, [], _), !.
test(refus_lemme_avec_U_FFFD) :-
    cx_octets_texte("langue\tcat\tlemme\nfr\tn\tlion\nfr\tn\tli", A), cx_octets_texte("on\n", B), append([A, [0xEF, 0xBF, 0xBD], B], Os),   % U+FFFD en UTF-8
    cx_ecrire_octets(Os, MF), cx_refus_sans_sortie(MF, [], _), !.
test(refus_utf8_invalide) :-
    cx_octets_texte("langue\tcat\tlemme\nfr\tn\tlion\nfr\tn\tli", A), cx_octets_texte("on\n", B), append([A, [0xFF, 0xFE], B], Os),
    cx_ecrire_octets(Os, MF), cx_refus_sans_sortie(MF, [], _), !.
test(refus_en_tete_vide_ou_fichier_vide) :-
    cx_ecrire_octets([], MF1), cx_refus_sans_sortie(MF1, [], _),
    cx_octets_texte("langue\tcat\tlemme\n", Os), cx_ecrire_octets(Os, MF2), cx_refus_sans_sortie(MF2, [], _), !.
% témoin : les caractères voisins (accents, apostrophe, tiret, espace) ne sont pas refusés ; un lemme n'est refusé que pour CR, NUL, U+FFFD
test(temoin_accents_apostrophe_tiret_sont_acceptes) :-
    cx_lancer([fr-n-'éléphant', fr-n-'l\'eau', fr-n-'arc-en-ciel', fr-n-'ÉLÉPHANT'], complet, ['--k-essai'], Code, S, _, _),
    Code == 0, cx_mots_k(S, Ms), length(Ms, 4), !.

% --base : facultative ; vide ou invalide, elle arrête l'outil (code 2) sans rien écrire
test(base_vide_est_refusee_sans_sortie) :-
    tmp_file(cx_base_vide, B), make_directory_path(B), cx_ecrire_mots([fr-n-lion], MF), cx_refus_sans_sortie(MF, ['--base', B], _), !.
test(base_inexistante_est_refusee_sans_sortie) :-
    tmp_file(cx_base_absente, B), \+ exists_directory(B), cx_ecrire_mots([fr-n-lion], MF), cx_refus_sans_sortie(MF, ['--base', B], _), !.
test(base_qui_est_un_fichier_est_refusee_sans_sortie) :-
    tmp_file(cx_base_fichier, B), setup_call_cleanup(open(B, write, S, []), format(S, "x~n", []), close(S)),
    cx_ecrire_mots([fr-n-lion], MF), cx_refus_sans_sortie(MF, ['--base', B], _), !.
test(base_sans_valeur_est_refusee_sans_sortie) :-
    cx_ecrire_mots([fr-n-lion], MF), cx_refus_sans_sortie(MF, ['--base'], _), !.
test(base_sans_fichier_regulier_mais_avec_un_sous_dossier_vide_est_refusee) :-
    tmp_file(cx_base_sous_vide, B), directory_file_path(B, sous, Sous), make_directory_path(Sous),
    cx_ecrire_mots([fr-n-lion], MF), cx_refus_sans_sortie(MF, ['--base', B], _), !.
test(base_non_vide_est_acceptee_et_ses_fichiers_comptes) :-
    tmp_file(cx_base_ok, B), make_directory_path(B), directory_file_path(B, 'a.txt', Fa), directory_file_path(B, 'b.txt', Fb),
    forall(member(F, [Fa, Fb]), setup_call_cleanup(open(F, write, S, []), format(S, "contenu ~w~n", [F]), close(S))),
    cx_lancer([fr-n-lion], complet, ['--k-essai', '--base', B], Code, Sortie, _, _), Code == 0,
    cx_manifeste(Sortie, M), M.base.fichiers == 2, string_length(M.base.sha256, 64), !.

% === L'empreinte de MOTS.tsv au manifeste ===================================================================================================
test(empreinte_de_mots_tsv_est_le_sha256_des_octets) :-
    % des lemmes non ASCII : l'empreinte est celle des octets UTF-8 du fichier, non d'une relecture
    cx_ecrire_mots([fr-n-'éléphant', fr-n-lion, en-n-dragon, fr-n-'ÉLÉPHANT'], MF), cx_sha(MF, Sha),
    cx_lancer(MF, complet, ['--k-essai'], 0, S, _, _), cx_manifeste(S, M),
    cx_valeur_dans(Sha, M), !.
test(empreinte_de_mots_tsv_suit_les_octets_pas_l_ensemble_des_triplets) :-
    % le même ensemble de triplets, deux ordres : deux fichiers, deux empreintes, chacune celle de son fichier ; les sorties candidats sont identiques
    Mots = [fr-n-lion, en-n-dragon, fr-n-licorne], reverse(Mots, Inv),
    cx_ecrire_mots(Mots, MF1), cx_ecrire_mots(Inv, MF2), cx_sha(MF1, Sha1), cx_sha(MF2, Sha2), Sha1 \== Sha2,
    cx_lancer(MF1, complet, ['--k-essai'], 0, S1, _, _), cx_lancer(MF2, complet, ['--k-essai'], 0, S2, _, _),
    cx_manifeste(S1, M1), cx_manifeste(S2, M2),
    cx_valeur_dans(Sha1, M1), \+ cx_valeur_dans(Sha2, M1), cx_valeur_dans(Sha2, M2), \+ cx_valeur_dans(Sha1, M2),
    directory_file_path(S1, 'candidats_k.tsv', F1), directory_file_path(S2, 'candidats_k.tsv', F2), cx_sha(F1, H1), cx_sha(F2, H2), H1 == H2, !.
test(manifeste_empreinte_de_mots_tsv_cle_entrees) :-
    % le nom de la clé n'est pas dans la spécification : celui que l'outil écrit (entrees.mots_tsv.sha256) est pris comme contrat observé
    cx_ecrire_mots([fr-n-lion], MF), cx_sha(MF, Sha), cx_lancer(MF, complet, ['--k-essai'], 0, S, _, _), cx_manifeste(S, M),
    M.entrees.mots_tsv.sha256 == Sha, !.

% === Un triplet à 100 sens ou plus : aucun plafond silencieux ===============================================================================
test(triplet_a_105_sens_rendu_en_entier) :-
    cx_executer([en-v-multisens, en-v-lamb], multi, S), cx_candidats(S, Ls), cx_mots_k(S, Ms),
    cx_du_triplet(Ls, en, v, multisens, Rs), length(Rs, 105),
    findall(NS, ( between(1, 105, I), N is 200000000 + 20000 + I, number_string(N, NS) ), Attendus),
    maplist(cx_col(4), Rs, Vus), Vus == Attendus,                                      % tous, distincts, dans l'ordre croissant des entiers
    findall(IdA, ( between(1, 105, I), Off is 20000 + I, format(string(IdA), "wn30:~|~`0t~d~8+-v", [Off]) ), IdsAttendus),
    maplist(cx_col(6), Rs, Ids), Ids == IdsAttendus,
    memberchk(["en", "v", "multisens", "105", "non", _, "avec_sens"], Ms),
    memberchk(["en", "v", "lamb", "2"|_], Ms),
    length(Ls, NL), NL =:= 107, cx_manifeste(S, M), M.comptes.lignes_candidats == 107, M.comptes.triplets == 2, !.
test(triplet_a_105_sens_egale_K_sens_4_du_processus_du_test) :-
    cx_executer([en-v-multisens], multi, S), cx_candidats(S, Ls), cx_dossier_k(multi, DK), connaissances_k:charger(DK),
    findall(N, connaissances_k:sens(en, v, multisens, N), Ns), length(Ns, K), K >= 100,
    maplist(cx_col(4), Ls, Vus), cx_sens_directs(en, v, multisens, Att), Vus == Att, !.
test(triplet_a_105_sens_traverse_le_compteur_sans_plafond_applique) :-
    cx_executer([en-v-multisens, en-v-lamb], multi, S),
    tmp_file(cx_occ105, T), atom_concat(T, '.tsv', Occ), tmp_file(cx_cc105, T2), atom_concat(T2, '.json', Json),
    cx_ecrire_tsv(Occ, [[occurrence, texte, langue, cat, lemme], [o1, t1, en, v, multisens], [o2, t1, en, v, lamb]]),
    cx_lancer_compter(Occ, S, Json, [], Code, Out, _), Code == 0, sub_string(Out, _, _, _, "2 occurrences"),
    cx_json(Json, J), cx_strate(J, toutes, toutes, St),
    St.occurrences == 2, St.a_2_et_plus == 2,                                         % rien n'est écarté au-dessus du plafond de 30
    St.plafond.occurrences_au_dessus_identifiants == 1, St.plafond.occurrences_au_dessus_noeuds == 1,
    cx_dist(St.distribution_identifiants, Dist), Dist == ['2'-1, '105'-1],
    cx_dist(St.distribution_noeuds, DistN), DistN == ['2'-1, '105'-1], !.

% === compter_candidats.pl ====================================================================================================================
% Un petit cas calculé à la main (voir cx_cas_a/3). Occurrences (identifiants distincts, nœuds) :
%   o1 fr n alpha (0, 0, statut lexique_partiel) ; o2 fr n beta (1, 1) ; o3 et o4 en n gamma (2, 3 : un synset sous un entier et sous ouvert(Id), plus un concept AAT) ;
%   o5 en v delta (6, 6) ; o6 fr n « 1 » (1, 1) ; o7 fr n « 01 » (2, 2) ; o8 fr n « 0x1 » (3, 3).
test(compteur_comptes_justes_sur_un_cas_calcule_a_la_main) :-
    cx_cas_a(Occ, Dossier, _), tmp_file(cx_cc_a, T), atom_concat(T, '.json', Json),
    cx_lancer_compter(Occ, Dossier, Json, [], 0, Out, _), sub_string(Out, _, _, _, "8 occurrences"),
    cx_json(Json, J), J.occurrences == 8, J.plafond == 30,
    cx_strate(J, toutes, toutes, St),
    St.occurrences == 8, St.a_0 == 1, St.a_1 == 2, St.a_2_et_plus == 5, St.a_2_et_plus_noeuds == 5,
    cx_dist(St.distribution_identifiants, DI), DI == ['0'-1, '1'-2, '2'-3, '3'-1, '6'-1],
    cx_dist(St.distribution_noeuds, DN), DN == ['0'-1, '1'-2, '2'-1, '3'-3, '6'-1],
    cx_dist(St.statuts_des_occurrences_a_0, SZ), SZ == [lexique_partiel-1],
    St.plafond.valeur == 30, St.plafond.occurrences_au_dessus_identifiants == 0,
    St.resume_identifiants.maximum == 6, St.resume_identifiants.min == 0, St.resume_noeuds.maximum == 6, !.
test(compteur_comptes_par_langue_et_categorie) :-
    cx_cas_a(Occ, Dossier, _), tmp_file(cx_cc_a2, T), atom_concat(T, '.json', Json),
    cx_lancer_compter(Occ, Dossier, Json, [], 0, _, _), cx_json(Json, J),
    cx_strate(J, en, n, EN), EN.occurrences == 2, EN.a_2_et_plus == 2,
    cx_dist(EN.distribution_identifiants, DI), DI == ['2'-2],                        % 3 nœuds mais 2 identifiants : le dédoublonnage L2
    cx_dist(EN.distribution_noeuds, DN), DN == ['3'-2],
    cx_strate(J, en, v, EV), EV.occurrences == 1, EV.a_2_et_plus == 1, cx_dist(EV.distribution_identifiants, DV), DV == ['6'-1],
    cx_strate(J, fr, n, FN), FN.occurrences == 5, FN.a_0 == 1, FN.a_1 == 2, FN.a_2_et_plus == 2,
    cx_strate(J, fr, toutes, F), F.occurrences == 5, cx_strate(J, en, toutes, E), E.occurrences == 3,
    cx_strate(J, toutes, v, V), V.occurrences == 1, cx_strate(J, toutes, n, N), N.occurrences == 7, !.
test(compteur_plafond_mesure_jamais_applique) :-
    cx_cas_a(Occ, Dossier, _), tmp_file(cx_cc_p30, T1), atom_concat(T1, '.json', J30), tmp_file(cx_cc_p4, T2), atom_concat(T2, '.json', J4),
    cx_lancer_compter(Occ, Dossier, J30, [], 0, _, _), cx_lancer_compter(Occ, Dossier, J4, ['--plafond', '4'], 0, _, _),
    cx_json(J30, A), cx_json(J4, B), cx_strate(A, toutes, toutes, S30), cx_strate(B, toutes, toutes, S4),
    B.plafond == 4, B.occurrences == 8,
    % les comptes d'occurrences ne changent pas avec le plafond : rien n'est exclu
    S4.occurrences == S30.occurrences, S4.a_0 == S30.a_0, S4.a_1 == S30.a_1, S4.a_2_et_plus == S30.a_2_et_plus,
    cx_dist(S4.distribution_identifiants, D4), cx_dist(S30.distribution_identifiants, D30), D4 == D30,
    % ce que le plafond écarterait : o5 (6 > 4) seulement ; éligibles 2 à 4 : o3, o4, o7, o8
    S4.plafond.occurrences_au_dessus_identifiants == 1, S4.plafond.occurrences_au_dessus_noeuds == 1,
    S4.plafond.eligibles_2_a_plafond_identifiants == 4,
    abs(S4.plafond.part_des_occurrences - 0.125) < 1.0e-9, abs(S4.plafond.part_des_occurrences_a_2_et_plus - 0.2) < 1.0e-9,
    cx_dist(S4.natures_des_candidats_des_occurrences_au_dessus_du_plafond, Nat), Nat == [wordnet-6], !.
test(compteur_lemmes_numeriques_restent_des_lemmes) :-
    % « 1 », « 01 » et « 0x1 » sont trois lemmes distincts, non le même nombre : chacun garde ses propres candidats
    cx_cas_a(Occ, Dossier, _), tmp_file(cx_cc_num, T), atom_concat(T, '.json', Json),
    cx_lancer_compter(Occ, Dossier, Json, [], 0, _, _), cx_json(Json, J),
    cx_strate(J, fr, n, FN),
    cx_dist(FN.distribution_identifiants, DI), DI == ['0'-1, '1'-2, '2'-1, '3'-1],      % alpha 0 ; beta, « 1 » : 1 ; « 01 » : 2 ; « 0x1 » : 3
    !.
test(compteur_lemmes_numeriques_seuls) :-
    tmp_file(cx_num, Base), make_directory_path(Base),
    cx_ecrire_tsv_dossier(Base, [ [fr, n, '1', 100000001, wordnet, 'wn30:00000001-n'],
                                  [fr, n, '01', 100000002, wordnet, 'wn30:00000002-n'], [fr, n, '01', 100000003, wordnet, 'wn30:00000003-n'],
                                  [fr, n, '0x1', 100000004, wordnet, 'wn30:00000004-n'], [fr, n, '0x1', 100000005, wordnet, 'wn30:00000005-n'],
                                  [fr, n, '0x1', 100000006, wordnet, 'wn30:00000006-n'],
                                  [fr, n, '1.0', 100000007, wordnet, 'wn30:00000007-n'], [fr, n, '1.0', 100000008, wordnet, 'wn30:00000008-n'],
                                  [fr, n, '1.0', 100000009, wordnet, 'wn30:00000009-n'], [fr, n, '1.0', 100000010, wordnet, 'wn30:00000010-n'] ],
                         [ [fr, n, '1', 1], [fr, n, '01', 2], [fr, n, '0x1', 3], [fr, n, '1.0', 4] ]),
    tmp_file(cx_num_occ, T1), atom_concat(T1, '.tsv', Occ),
    cx_ecrire_tsv(Occ, [[occurrence, texte, langue, cat, lemme], [o1, t, fr, n, '1'], [o2, t, fr, n, '01'], [o3, t, fr, n, '0x1'], [o4, t, fr, n, '1.0']]),
    tmp_file(cx_num_json, T2), atom_concat(T2, '.json', Json),
    cx_lancer_compter(Occ, Base, Json, [], Code, _, _), Code == 0,
    cx_json(Json, J), cx_strate(J, toutes, toutes, St), St.occurrences == 4,
    cx_dist(St.distribution_identifiants, DI), DI == ['1'-1, '2'-1, '3'-1, '4'-1],
    St.a_1 == 1, St.a_2_et_plus == 3, !.
test(compteur_un_lemme_non_numerique_inconnu_de_mots_k_est_refuse_sans_sortie) :-
    cx_cas_a(_, Dossier, _), tmp_file(cx_occ_inc, T), atom_concat(T, '.tsv', Occ),
    cx_ecrire_tsv(Occ, [[occurrence, texte, langue, cat, lemme], [o1, t, fr, n, beta], [o2, t, fr, n, 'absent_de_mots_k']]),
    tmp_file(cx_cc_inc, T2), atom_concat(T2, '.json', Json),
    cx_lancer_compter(Occ, Dossier, Json, [], Code, Out, Err), Code == 2, \+ exists_file(Json), Err \== "", \+ sub_string(Out, _, _, _, "occurrences :"), !.

% refus d'une ligne trop courte : code 2, aucun JSON écrit ; la ligne n'est ni omise ni complétée
test(compteur_ligne_trop_courte_des_occurrences_est_refusee, [forall(member(N, [1, 2, 4]))]) :-
    cx_cas_a_variante(occurrences(N), Occ, Dossier), cx_refus_compteur(Occ, Dossier), !.
test(compteur_ligne_trop_courte_de_candidats_k_est_refusee, [forall(member(N, [1, 3, 5]))]) :-
    cx_cas_a_variante(candidats(N), Occ, Dossier), cx_refus_compteur(Occ, Dossier), !.
test(compteur_ligne_trop_courte_de_mots_k_est_refusee, [forall(member(N, [1, 4, 6]))]) :-
    cx_cas_a_variante(mots(N), Occ, Dossier), cx_refus_compteur(Occ, Dossier), !.
test(compteur_temoin_les_memes_fichiers_sans_ligne_courte_passent) :-
    cx_cas_a_variante(aucune, Occ, Dossier), tmp_file(cx_cc_t, T), atom_concat(T, '.json', Json),
    cx_lancer_compter(Occ, Dossier, Json, [], 0, Out, _), sub_string(Out, _, _, _, "8 occurrences"), !.
test(compteur_sortie_existante_est_refusee) :-
    cx_cas_a(Occ, Dossier, _), tmp_file(cx_cc_ex, T), atom_concat(T, '.json', Json),
    setup_call_cleanup(open(Json, write, S, []), format(S, "ancien~n", []), close(S)),
    cx_lancer_compter(Occ, Dossier, Json, [], Code, _, _), Code == 2,
    read_file_to_string(Json, Txt, []), Txt == "ancien\n", !.

:- end_tests(candidats_k_complements).

% --- le cas calculé à la main du compteur -------------------------------------------------------------------------------------------------------
cx_ecrire_tsv(F, Lignes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]),
                       forall(member(L, Lignes), ( atomic_list_concat(L, '\t', T), format(S, "~w~n", [T]) )), close(S)).
% candidats_k.tsv (9 colonnes de la spécification et de l'outil) et mots_k.tsv (7 colonnes) d'un dossier
cx_ecrire_tsv_dossier(Dossier, Cands, Mots) :-
    findall([L, C, W, N, Nat, Id, attestee, 'NA', '[]'], member([L, C, W, N, Nat, Id], Cands), Cs),
    directory_file_path(Dossier, 'candidats_k.tsv', FC),
    cx_ecrire_tsv(FC, [[langue, cat, lemme, noeud, nature, identifiant, fondement, ressources, appuis]|Cs]),
    findall([L, C, W, N, non, oui, St], ( member([L, C, W, N], Mots), ( N > 0 -> St = avec_sens ; St = lexique_partiel ) ), Ms),
    directory_file_path(Dossier, 'mots_k.tsv', FM),
    cx_ecrire_tsv(FM, [[langue, cat, lemme, n_sens, retenu, lexique_partiel, statut]|Ms]).

cx_cas_a_lignes(Occs, Cands, Mots) :-
    Occs = [ [o1, t1, fr, n, alpha], [o2, t1, fr, n, beta], [o3, t2, en, n, gamma], [o4, t2, en, n, gamma], [o5, t3, en, v, delta],
             [o6, t4, fr, n, '1'], [o7, t4, fr, n, '01'], [o8, t4, fr, n, '0x1'] ],
    Cands = [ [fr, n, beta, 100000002, wordnet, 'wn30:00000002-n'],
              [en, n, gamma, 100000001, wordnet, 'wn30:00000001-n'],
              [en, n, gamma, 'ouvert(\'wn30:00000001-n\')', ouvert_wordnet, 'wn30:00000001-n'],
              [en, n, gamma, '\'aat:300000001\'', aat, 'aat:300000001'],
              [en, v, delta, 200000011, wordnet, 'wn30:00000011-v'], [en, v, delta, 200000012, wordnet, 'wn30:00000012-v'],
              [en, v, delta, 200000013, wordnet, 'wn30:00000013-v'], [en, v, delta, 200000014, wordnet, 'wn30:00000014-v'],
              [en, v, delta, 200000015, wordnet, 'wn30:00000015-v'], [en, v, delta, 200000016, wordnet, 'wn30:00000016-v'],
              [fr, n, '1', 100000021, wordnet, 'wn30:00000021-n'],
              [fr, n, '01', 100000022, wordnet, 'wn30:00000022-n'], [fr, n, '01', 100000023, wordnet, 'wn30:00000023-n'],
              [fr, n, '0x1', 100000024, wordnet, 'wn30:00000024-n'], [fr, n, '0x1', 100000025, wordnet, 'wn30:00000025-n'],
              [fr, n, '0x1', 100000026, wordnet, 'wn30:00000026-n'] ],
    Mots = [ [fr, n, alpha, 0], [fr, n, beta, 1], [en, n, gamma, 3], [en, v, delta, 6], [fr, n, '1', 1], [fr, n, '01', 2], [fr, n, '0x1', 3] ].

cx_cas_a(Occ, Dossier, Dossier) :-
    cx_cas_a_lignes(Occs, Cands, Mots),
    tmp_file(cx_cas_a, Dossier), make_directory_path(Dossier), atom_concat(Dossier, '/occurrences_candidates.tsv', Occ),
    cx_ecrire_tsv(Occ, [[occurrence, texte, langue, cat, lemme]|Occs]),
    cx_ecrire_tsv_dossier(Dossier, Cands, Mots).

% le même cas, avec une ligne tronquée : occurrences(N) : la ligne N (1 = première ligne de données) réduite à N colonnes ; candidats(N), mots(N) : idem
cx_cas_a_variante(aucune, Occ, Dossier) :- !, cx_cas_a(Occ, Dossier, _).
cx_cas_a_variante(occurrences(NC), Occ, Dossier) :- !,
    cx_cas_a_lignes(Occs, Cands, Mots), tmp_file(cx_cas_v, Dossier), make_directory_path(Dossier), atom_concat(Dossier, '/occurrences_candidates.tsv', Occ),
    cx_tronquer(Occs, 3, NC, Occs1), cx_ecrire_tsv(Occ, [[occurrence, texte, langue, cat, lemme]|Occs1]),
    cx_ecrire_tsv_dossier(Dossier, Cands, Mots).
cx_cas_a_variante(candidats(NC), Occ, Dossier) :- !,
    cx_cas_a(Occ, Dossier, _),
    directory_file_path(Dossier, 'candidats_k.tsv', FC), read_file_to_string(FC, T, [encoding(utf8)]), split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0),
    cx_tronquer_chaines(Ls, 5, NC, Ls1), cx_ecrire_chaines(FC, Ls1).
cx_cas_a_variante(mots(NC), Occ, Dossier) :-
    cx_cas_a(Occ, Dossier, _),
    directory_file_path(Dossier, 'mots_k.tsv', FM), read_file_to_string(FM, T, [encoding(utf8)]), split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0),
    cx_tronquer_chaines(Ls, 4, NC, Ls1), cx_ecrire_chaines(FM, Ls1).
% la ligne de données d'indice I (1 = première, l'en-tête exclue) réduite à NC colonnes
cx_tronquer(Lignes, I, NC, Res) :- nth1(I, Lignes, L, Reste), length(Court, NC), append(Court, _, L), nth1(I, Res, Court, Reste).
cx_tronquer_chaines([Entete|Lignes], I, NC, [Entete|Res]) :-
    nth1(I, Lignes, L, Reste), split_string(L, "\t", "", Cs), length(Court, NC), append(Court, _, Cs), atomic_list_concat(Court, '\t', LC),
    nth1(I, Res, LC, Reste).
cx_ecrire_chaines(F, Lignes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]), forall(member(L, Lignes), format(S, "~w~n", [L])), close(S)).

cx_lancer_compter(Occ, Dossier, Json, Extra, Code, Out, Err) :-
    cx_racine(R), directory_file_path(R, 'outils/sel/compter_candidats.pl', Outil),
    atom_string(Dossier, DS), atom_string(Occ, OS), atom_string(Json, JS),
    process_create(path(swipl), [Outil, OS, DS, JS|Extra],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).
cx_refus_compteur(Occ, Dossier) :-
    tmp_file(cx_cc_refus, T), atom_concat(T, '.json', Json),
    cx_lancer_compter(Occ, Dossier, Json, [], Code, Out, Err),
    Code == 2, \+ exists_file(Json), Err \== "", \+ sub_string(Out, _, _, _, "occurrences :").

cx_json(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).
% la strate (langue, cat) du JSON du compteur ; `toutes` : toutes les langues ou toutes les catégories
cx_strate(J, L, C, St) :-
    atom_string(L, LS), atom_string(C, CS),
    member(St, J.strates), St.langue == LS, St.cat == CS, !.
% un dictionnaire de comptes, en liste triée de Clé-Valeur (clés rendues en atomes : les clés numériques du JSON peuvent être lues en entiers)
cx_dist(D, Ps) :-
    dict_pairs(D, _, Ps0), findall(KA-V, ( member(K-V, Ps0), format(atom(KA), "~w", [K]) ), Ps1), msort(Ps1, Ps2), cx_tri_numerique(Ps2, Ps).
cx_tri_numerique(Ps0, Ps) :-
    findall(Cle-(KA-V), ( member(KA-V, Ps0), ( atom_number(KA, N) -> Cle = n(N) ; Cle = s(KA) ) ), Cs), msort(Cs, Tri), pairs_values(Tri, Ps).
