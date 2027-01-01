/*  Les tests de l'outil d'extraction des candidats de K du jeu SEL (outils/sel/candidats_k.pl), d'après sa spécification
    (sel_jeu/SPEC_OUTIL_CANDIDATS_K.md, §§ 3 à 5 ; PROTOCOLE_SEL.md, § 4.3 : les candidats sont exactement les sens que K rend, sens ouverts et AAT compris ;
    décisions SEL.Q3 : aucune restriction ni exclusion, l'absence d'un sens n'est jamais sa négation).

    Les K de test sont construits depuis les EXTRAITS REDISTRIBUABLES de tests/donnees_ci/ (oedipamaas/k/configs/ci.pl), jamais depuis les ressources intégrales, et
    jamais sous /home/user/donnees : trois K jetables, dans un dossier temporaire :
      - attestees : la configuration ci.pl telle quelle (mode attestees_seules, périmètre restreint : lexique partiel, mots retenus) ;
      - complet   : la même configuration, mode complet (sens ouverts, hypothèses), écrite en temporaire (le seul changement : le mode du K nommé) ;
      - sans_lp   : mode complet, périmètre NON restreint (aucun lexique partiel : un mot sans sens y est un mot inconnu).
    Ils portent usage(tests) (jugements d'essai `fixture_*`) : l'outil ne les accepte qu'avec --k-essai (refus testé), et son manifeste le dit (`test`).
    Aucune ressource externe n'est lue ; le K de E7 (trop lourd : pic de 6,6 Go) n'est pas chargé ici : il l'est par la commande du pilote.

    L'outil se lance comme en production : `swipl outils/sel/candidats_k.pl MOTS.tsv SORTIE --k DOSSIER --k-essai`, en sous-processus.  */
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- encoding(utf8).

:- prolog_load_context(directory, D), file_directory_name(D, D1), file_directory_name(D1, R), assertz(racine_depot(R)).
:- dynamic racine_depot/1, k_construit/2, nb_sortie/1.

% --- les K de test -----------------------------------------------------------------------------------------------------------
% remplacer(+Texte, +Ancien, +Nouveau, -Texte1) : exactement une occurrence de Ancien (sinon le test s'arrête : la configuration a changé)
remplacer(T, A, N, T1) :-
    (   sub_string(T, Av, _, Ap, A), \+ ( sub_string(T, Av2, _, _, A), Av2 > Av ) -> true ; throw(configuration_ci_changee(A)) ),
    sub_string(T, 0, Av, _, Avant), sub_string(T, _, Ap, 0, Apres), string_concat(Avant, N, X), string_concat(X, Apres, T1).

dossier_k(Nom, D) :-
    (   k_construit(Nom, D0) -> D = D0
    ;   tmp_file(candidats_k, T), make_directory_path(T), construire_k(Nom, T, D), assertz(k_construit(Nom, D)) ).

construire_k(Nom, Tmp, Sortie) :-
    racine_depot(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    directory_file_path(R, 'oedipamaas/k/configs/ci.pl', Ci), directory_file_path(R, 'oedipamaas/k/configs/jugements_ci.pl', Jug),
    directory_file_path(Tmp, k, Sortie),
    (   Nom == attestees -> Config = 'oedipamaas/k/configs/ci.pl'
    ;   directory_file_path(Tmp, cfg, Cfg), make_directory_path(Cfg),
        directory_file_path(Cfg, 'ci.pl', CfgCi),       % le nom `ci.pl` : l'identifiant de la rédaction (INV-C1) le porte
        read_file_to_string(Ci, T0, [encoding(utf8)]),
        remplacer(T0, "], iconographie_fr, attestees_seules).", "], iconographie_fr, complet).", T1),
        (   Nom == sans_lp -> remplacer(T1, "config(perimetre_restreint, true).", "config(perimetre_restreint, false).", T2) ; T2 = T1 ),
        setup_call_cleanup(open(CfgCi, write, S, [encoding(utf8)]), write(S, T2), close(S)),
        directory_file_path(Cfg, 'jugements_ci.pl', JugC), copy_file(Jug, JugC),
        Config = CfgCi ),
    process_create(path(swipl), [P, '--config', Config, '--sortie', Sortie],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(construction_de_k_echouee(Nom, Statut, Err)) ).

% --- l'outil, en sous-processus -----------------------------------------------------------------------------------------------
ecrire_mots(Triplets, F) :-
    tmp_file(mots, T), atom_concat(T, '.tsv', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]),
                       ( format(S, "langue\tcat\tlemme~n", []), forall(member(L-C-W, Triplets), format(S, "~w\t~w\t~w~n", [L, C, W])) ), close(S)).

sortie_neuve(D) :- tmp_file(sortie_candidats, T), D = T.

% lancer(+Mots, +NomK, +Extra, -Code, -Sortie, -Err) ; Mots : liste de Langue-Cat-Lemme ou le nom d'un fichier
lancer(Mots, NomK, Extra, Code, Sortie, Err) :-
    (   is_list(Mots) -> ecrire_mots(Mots, MF) ; MF = Mots ),
    sortie_neuve(Sortie), dossier_k(NomK, DK),
    lancer_args(MF, Sortie, ['--k', DK|Extra], Code, Err).
lancer_args(MF, Sortie, Args, Code, Err) :-
    racine_depot(R), directory_file_path(R, 'outils/sel/candidats_k.pl', Outil),
    process_create(path(swipl), [Outil, MF, Sortie|Args],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).

executer(Mots, NomK, Sortie) :-
    lancer(Mots, NomK, ['--k-essai'], Code, Sortie, Err),
    (   Code =:= 0 -> true ; throw(outil_en_echec(Code, Err)) ).

% le TSV d'une sortie : liste de lignes, chacune la liste de ses champs (l'en-tête comprise)
lire_tsv(Sortie, Nom, Lignes) :-
    directory_file_path(Sortie, Nom, F), read_file_to_string(F, T, [encoding(utf8)]),
    split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0),
    maplist([L, Cs]>>split_string(L, "\t", "", Cs), Ls, Lignes).
candidats(Sortie, Lignes) :- lire_tsv(Sortie, 'candidats_k.tsv', [_|Lignes]).
mots_k(Sortie, Lignes) :- lire_tsv(Sortie, 'mots_k.tsv', [_|Lignes]).
manifeste(Sortie, M) :-
    directory_file_path(Sortie, 'MANIFESTE_candidats.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)).
octets(Sortie, Nom, Octets) :-
    directory_file_path(Sortie, Nom, F), setup_call_cleanup(open(F, read, S, [type(binary)]), read_string(S, _, Octets), close(S)).

% les lignes d'un triplet : liste des Cs de candidats_k.tsv pour (L, C, W)
du_triplet(Lignes, L, C, W, Rs) :-
    atom_string(L, LS), atom_string(C, CS), atom_string(W, WS),
    include({LS, CS, WS}/[[L1, C1, W1|_]]>>( L1 == LS, C1 == CS, W1 == WS ), Lignes, Rs).
colonne(N, Ligne, V) :- nth1(N, Ligne, V).      % 4 noeud, 5 nature, 6 identifiant, 7 fondement, 8 ressources, 9 appuis

% sens/4 en-processus sur un K donné, formé comme la colonne noeud (write_canonical), triées
sens_directs(L, C, W, Strs) :-
    findall(N, connaissances_k:sens(L, C, W, N), Ns0), sort(Ns0, Ns),
    maplist([N, S]>>with_output_to(string(S), write_canonical(N)), Ns, Strs).

:- begin_tests(candidats_k, [setup(true)]).

% --- un mot à plusieurs sens, avec AAT ----------------------------------------------------------------------------------------------
test(mot_a_plusieurs_sens_wordnet_et_aat, [true(Ns == ["wordnet", "wordnet", "wordnet", "aat", "ouvert_wordnet"])]) :-
    % en/n/dragon sous le K complet : trois synsets attestés, l'AAT (aat:300375726) et un sens ouvert WordNet ; aucun n'est filtré (SEL.Q3)
    executer([en-n-dragon], complet, S), candidats(S, Ls), du_triplet(Ls, en, n, dragon, Rs), maplist(colonne(5), Rs, Ns), !.

% --- les sens ouverts : WordNet, DBnary ; leur fondement et leur ressource ------------------------------------------------------------
test(sens_ouvert_dbnary_est_un_candidat_avec_son_fondement_et_sa_ressource) :-
    executer([fr-n-licorne], complet, S), candidats(S, Ls),
    include([R]>>( nth1(5, R, "ouvert_dbnary") ), Ls, Os), Os \== [],
    forall(member(R, Os),
           (   nth1(4, R, Noeud), sub_string(Noeud, 0, _, _, "ouvert('http://kaiko.getalp.org/dbnary/fra/__ws_"),
               nth1(6, R, Id), sub_string(Noeud, _, _, _, Id),
               nth1(7, R, "hypothese:connaissance_non_attestee"), nth1(8, R, "dbnary_fr") )), !.
test(sens_ouvert_wordnet_identifiant_et_nature) :-
    executer([fr-n-lion], complet, S), candidats(S, Ls),
    include([R]>>( nth1(5, R, "ouvert_wordnet") ), Ls, Os), Os \== [],
    forall(member(R, Os), ( nth1(4, R, Noeud), nth1(6, R, Id), format(string(Att), "ouvert('~w')", [Id]), Noeud == Att, nth1(8, R, Re),
                            sub_string(Id, 0, _, _, "wn30:"), memberchk(Re, ["wordnet30", "wolf"]) )), !.

% --- l'identifiant de ressource d'un nœud entier : wn30:, 8 chiffres, -, n|v|a|r (l'inverse de noeud_wn/2) ------------------------------
test(identifiant_wordnet_d_un_entier) :-
    executer([en-n-lion], complet, S), candidats(S, Ls), du_triplet(Ls, en, n, lion, Rs),
    member(R, Rs), nth1(4, R, "102129165"), nth1(5, R, "wordnet"), nth1(6, R, "wn30:02129165-n"), nth1(7, R, "attestee"), !, !.
test(identifiant_des_noeuds_entiers_bien_formes) :-
    executer([en-n-dragon, fr-n-lion, fr-n-licorne, en-n-lion], complet, S), candidats(S, Ls),
    forall(( member(R, Ls), nth1(5, R, "wordnet") ),
           (   nth1(4, R, NS), nth1(6, R, Id), number_string(N, NS), Off is N mod 100000000, P is N // 100000000,
               nth1(P, ["n", "v", "a", "r"], Pos), format(string(Att), "wn30:~|~`0t~d~8+-~w", [Off, Pos]), Id == Att )), !.
test(noeud_aat_est_un_atome_cite_et_son_identifiant) :-
    executer([en-n-dragon], complet, S), candidats(S, Ls), du_triplet(Ls, en, n, dragon, Rs),
    member(R, Rs), nth1(4, R, "'aat:300375726'"), !, nth1(5, R, "aat"), nth1(6, R, "aat:300375726"), nth1(7, R, "attestee"), !.

% --- le fondement : attestee, postulat, hypothese:<nature> ; une solution exactement ---------------------------------------------------
test(fondement_rendu_par_K_pour_chaque_candidat) :-
    executer([fr-n-lion, en-n-dragon, fr-n-dragon], complet, S), candidats(S, Ls), dossier_k(complet, DK),
    connaissances_k:charger(DK),
    forall(member(R, Ls),
           (   nth1(1, R, LS), nth1(2, R, CS), nth1(3, R, WS), nth1(4, R, NS),
               atom_string(L, LS), atom_string(C, CS), atom_string(W, WS), term_string(N, NS),
               findall(F, connaissances_k:fondement(sens(L, C, W, N), F), [F1]),
               nth1(7, R, Fo),
               (   F1 = attestee(_) -> Fo == "attestee"
               ;   F1 = postulat(_, _) -> Fo == "postulat"
               ;   F1 = hypothese(Nat, _, _), format(string(Att), "hypothese:~w", [Nat]), Fo == Att ) )), !.

% --- fidélité : aucun candidat perdu ni ajouté par rapport à K:sens/4 sur un échantillon de mots ----------------------------------------
% l'échantillon : tous les (langue, catégorie, clé) du K de test complet, relus par l'interface (la clé est un mot que K sait rendre) ; chaque mot est
% demandé tel quel, plus ses variantes de casse et de séparateur (K calcule la clé)
echantillon(DK, Mots) :-
    connaissances_k:charger(DK),
    findall(L-C-W, connaissances_k:n_sens(L, C, W, _), Ts0), sort(Ts0, Ts1),
    include([_-_-W]>>( \+ sub_atom(W, _, _, _, '\t'), W \== '' ), Ts1, Ts),
    Ts = [_,_|_], Mots = Ts.
test(aucun_candidat_perdu_sur_tous_les_mots_du_K_de_test, [true(Perdus == [])]) :-
    dossier_k(complet, DK), echantillon(DK, Mots),
    length(Mots, NM), NM > 200,
    executer(Mots, complet, S), candidats(S, Ls),
    findall(L-C-W, ( member(L-C-W, Mots), du_triplet(Ls, L, C, W, Rs), maplist(colonne(4), Rs, Vus),
                     sens_directs(L, C, W, Att), Vus \== Att ), Perdus), !.
test(aucun_candidat_perdu_non_plus_en_mode_attestees, [true(Perdus == [])]) :-
    dossier_k(attestees, DK), echantillon(DK, Mots), Mots = [_,_|_],
    executer(Mots, attestees, S), candidats(S, Ls),
    findall(L-C-W, ( member(L-C-W, Mots), du_triplet(Ls, L, C, W, Rs), maplist(colonne(4), Rs, Vus),
                     sens_directs(L, C, W, Att), Vus \== Att ), Perdus), !.

% --- n_sens : mots_k.tsv, pour chaque triplet demandé, y compris 0 ----------------------------------------------------------------------
test(mots_k_a_une_ligne_par_triplet_et_n_sens_est_le_nombre_de_lignes) :-
    Mots = [fr-n-lion, en-n-dragon, fr-n-xyzzy, en-v-inconnu_total],
    executer(Mots, complet, S), candidats(S, Ls), mots_k(S, Ms), length(Ms, 4),
    forall(member([L, C, W, N|_], Ms), ( du_triplet(Ls, L, C, W, Rs), length(Rs, K), number_string(K, N) )),
    forall(member(T, Mots), ( T = L-C-W, atom_string(L, LS), atom_string(C, CS), atom_string(W, WS), memberchk([LS, CS, WS|_], Ms) )),
    memberchk(["fr", "n", "xyzzy", "0"|_], Ms), memberchk(["en", "v", "inconnu_total", "0"|_], Ms),
    manifeste(S, M), M.comptes.triplets == 4, M.comptes.triplets_a_0_sens == 2, length(Ls, NL), M.comptes.lignes_candidats == NL, !.

% --- lexique partiel, mot retenu, mot inconnu : trois choses distinctes, aucune n'est un sens -----------------------------------------------
test(lexique_partiel_est_distingue_du_mot_inconnu) :-
    executer([fr-n-xyzzy], complet, S1), mots_k(S1, [[_, _, _, "0", "non", "oui", "lexique_partiel"]]),
    candidats(S1, []),
    executer([fr-n-xyzzy], sans_lp, S2), mots_k(S2, [[_, _, _, "0", "non", "non", "inconnu"]]),
    candidats(S2, []), !.
test(mot_retenu_du_mode_attestees_n_a_aucun_candidat_et_est_dit_retenu) :-
    % ci.pl, attestees_seules : « dragon » (fr) est retenu sans aucun sens attesté ; retenu/3 le dit, sens/4 ne rend rien, l'outil n'invente aucun candidat
    dossier_k(attestees, DK), connaissances_k:charger(DK),
    connaissances_k:retenu(fr, n, dragon), \+ connaissances_k:sens(fr, n, dragon, _),
    executer([fr-n-dragon, fr-n-lion], attestees, S), mots_k(S, Ms), candidats(S, Ls),
    memberchk(["fr", "n", "dragon", "0", "oui", "oui", "retenu"], Ms),
    du_triplet(Ls, fr, n, dragon, []),
    % « lion » (fr) : retenu mais garde un sens attesté : retenu et n_sens > 0 coexistent
    memberchk(["fr", "n", "lion", "1", "oui", "oui", "avec_sens"], Ms), !.
test(retenu_est_vide_en_mode_complet) :-
    executer([fr-n-dragon], complet, S), mots_k(S, [[_, _, _, N, "non", "oui", "avec_sens"]]), number_string(K, N), K > 5, !.

% --- les mots limites : trait d'union, apostrophe, casse, accents, mot inconnu --------------------------------------------------------
test(mots_limites_coherents_avec_n_sens_et_sens4, [true(Ecarts == [])]) :-
    Mots = [en-n-'sea-monster', en-n-sea_monster, en-n-'Sea Monster', fr-n-'Lion', fr-n-'LION', fr-n-'aujourd\'hui', fr-n-'c\'est-à-dire', fr-n-'éléphant', fr-n-'ÉLÉPHANT',
            fr-n-'inconnu-du-tout', en-a-'x\'y', fr-n-'', fr-n-' lion', fr-n-'lion '],
    exclude([_-_-W]>>( W == '' ), Mots, Mots1),
    executer(Mots1, complet, S), candidats(S, Ls), mots_k(S, Ms), dossier_k(complet, DK), connaissances_k:charger(DK),
    findall(L-C-W, ( member(L-C-W, Mots1), du_triplet(Ls, L, C, W, Rs), maplist(colonne(4), Rs, Vus), sens_directs(L, C, W, Att),
                     atom_string(L, LS), atom_string(C, CS), atom_string(W, WS), memberchk([LS, CS, WS, N|_], Ms), length(Rs, K), number_string(K1, N),
                     ( Vus == Att, K == K1 -> fail ; true ) ), Ecarts0),
    findall(L-C-W, ( member(L-C-W, Mots1), \+ ( atom_string(L, LS), atom_string(C, CS), atom_string(W, WS), memberchk([LS, CS, WS|_], Ms) ) ), Absents),
    append(Ecarts0, Absents, Ecarts),
    % la casse et les séparateurs sont lus par K, pas par l'outil : « Lion » et « LION » rendent les sens de « lion », « sea-monster » et « sea monster » les mêmes
    du_triplet(Ls, fr, n, 'Lion', R1), du_triplet(Ls, fr, n, 'LION', R2), maplist(colonne(4), R1, N1), maplist(colonne(4), R2, N2), N1 == N2, N1 \== [],
    du_triplet(Ls, en, n, 'sea-monster', R3), du_triplet(Ls, en, n, 'Sea Monster', R4), maplist(colonne(4), R3, N3), maplist(colonne(4), R4, N4), N3 == N4, N3 \== [], !.

% --- aucun filtrage : les ouverts, l'AAT, les sens qui partagent un identifiant sont tous rendus ---------------------------------------------
test(un_meme_synset_sous_un_entier_et_sous_ouvert_n_est_pas_dedoublonne_par_l_outil) :-
    % le dédoublonnage des fiches est fait par le consommateur : ici le nombre de lignes est celui de sens/4, jamais moindre
    executer([en-n-lion, en-n-dragon, fr-n-lion, fr-n-dragon], complet, S), candidats(S, Ls), dossier_k(complet, DK), connaissances_k:charger(DK),
    forall(member(L-C-W, [en-n-lion, en-n-dragon, fr-n-lion, fr-n-dragon]),
           ( du_triplet(Ls, L, C, W, Rs), length(Rs, K), sens_directs(L, C, W, Att), length(Att, K) )), !.

% --- déterminisme et ordre ------------------------------------------------------------------------------------------------------------------
test(deux_executions_donnent_les_memes_octets) :-
    Mots = [fr-n-lion, en-n-dragon, fr-n-licorne, fr-n-xyzzy, en-n-lion],
    ecrire_mots(Mots, MF), executer(MF, complet, S1), executer(MF, complet, S2),
    forall(member(Nom, ['candidats_k.tsv', 'mots_k.tsv']), ( octets(S1, Nom, O1), octets(S2, Nom, O2), O1 == O2 )),
    manifeste(S1, M1), manifeste(S2, M2), del_dict(execution, M1, _, N1), del_dict(execution, M2, _, N2), N1 == N2, !.
test(l_ordre_des_triplets_en_entree_ne_change_rien) :-
    Mots = [fr-n-lion, en-n-dragon, fr-n-licorne, fr-n-xyzzy, en-n-lion],
    reverse(Mots, Inv),
    executer(Mots, complet, S1), executer(Inv, complet, S2),
    forall(member(Nom, ['candidats_k.tsv', 'mots_k.tsv']), ( octets(S1, Nom, O1), octets(S2, Nom, O2), O1 == O2 )), !.
test(non_regression_de_l_ordre_langue_cat_lemme_puis_ordre_standard_du_noeud) :-
    % triées par (langue, cat, lemme, ordre standard des termes du nœud) : entier < atome < ouvert(…) ; entiers croissants
    Mots = [fr-n-licorne, en-n-lion, en-n-dragon, fr-n-dragon, en-a-lion, fr-n-lion],
    executer(Mots, complet, S), candidats(S, Ls),
    maplist([R, T]>>( R = [L, C, W, NS|_], atom_string(La, L), atom_string(Ca, C), atom_string(Wa, W), term_string(N, NS), T = t(La, Ca, Wa)-N ), Ls, Cles),
    msort(Cles, Tri), Cles == Tri,
    % les triplets rendus dans l'ordre standard, et mots_k.tsv dans le même ordre
    mots_k(S, Ms), maplist([[L, C, W|_], t(La, Ca, Wa)]>>( atom_string(La, L), atom_string(Ca, C), atom_string(Wa, W) ), Ms, Ts), msort(Ts, Ts1), Ts == Ts1,
    % un nœud entier précède un atome, qui précède ouvert(…) : par triplet
    du_triplet(Ls, en, n, dragon, Rs), maplist(colonne(5), Rs, Natures),
    nth1(Ip, Natures, "aat"), forall(nth1(I, Natures, "wordnet"), I < Ip), forall(nth1(I, Natures, "ouvert_wordnet"), I > Ip), !.

% --- le manifeste -----------------------------------------------------------------------------------------------------------------------------------
test(manifeste_empreintes_comptes_et_execution_isolee) :-
    dossier_k(complet, DK), executer([fr-n-lion, en-n-dragon], complet, S), manifeste(S, M), candidats(S, Ls),
    M.test == true, M.k.usage == "tests", M.k.mode == "complet",
    directory_file_path(DK, 'manifeste.pl', FM), read_file_to_string(FM, Txt, [encoding(utf8)]),
    sub_string(Txt, _, _, _, "empreinte_k("), term_string_clauses(Txt, Cls), memberchk(empreinte_k(H), Cls), atom_string(H, HS), M.k.empreinte_k == HS,
    length(Ls, NL), M.comptes.lignes_candidats == NL, M.comptes.triplets == 2,
    directory_file_path(S, 'candidats_k.tsv', FC), sha_fichier(FC, ShaCS), M.sorties.candidats_k_tsv.sha256 == ShaCS,
    directory_file_path(S, 'mots_k.tsv', FMk), sha_fichier(FMk, ShaMS), M.sorties.mots_k_tsv.sha256 == ShaMS,
    get_dict(execution, M, Ex), get_dict(date, Ex, _), get_dict(duree_s, Ex, _), get_dict(pic_memoire_ko, Ex, _),
    get_dict(commit, M.code, _), get_dict(sha256_candidats_k_pl, M.code, _),
    sub_string(M.colonne_ressources, 0, _, _, "NA"), !.
% l'empreinte attendue vient de sha256sum (indépendante de la bibliothèque crypto)
sha_fichier(F, Hex) :-
    process_create(path(sha256sum), [F], [stdout(pipe(O))]), read_string(O, _, T), close(O), split_string(T, " ", "", [Hex|_]).
term_string_clauses(Txt, Cls) :-
    open_string(Txt, S), read_all_terms(S, Cls), close(S).
read_all_terms(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], read_all_terms(S, Ts1) ).

% --- la base facultative ---------------------------------------------------------------------------------------------------------------------------
test(empreinte_de_la_base_si_elle_est_donnee) :-
    racine_depot(R), directory_file_path(R, 'tests/donnees_ci/wolf', Base),
    lancer([fr-n-lion], complet, ['--k-essai', '--base', Base], 0, S, _),
    manifeste(S, M), M.base.lue_par_l_outil == false, M.base.fichiers >= 1, string_length(M.base.sha256, 64), !.

% --- le contrôle de cohérence avec alternatives.jsonl (§ 5.3) ---------------------------------------------------------------------------------------
test(controle_alternatives_rapporte_une_absence_sans_la_corriger) :-
    tmp_file(alt, T), atom_concat(T, '.jsonl', F),
    setup_call_cleanup(open(F, write, Out, [encoding(utf8)]),
        ( format(Out, "{\"alts\": [{\"s0\": \"102129165\"}, {\"s0\": \"999\"}, {\"s0\": \"mot(fr,lion)\"}], \"cat\": \"n\", \"id\": 0, \"lq\": \"fr\", \"lt\": \"fr\", \"t\": \"x\", \"w\": \"lion\"}~n", []),
          format(Out, "{\"alts\": [{\"s0\": \"aat:300375726\"}, {\"s0\": \"ouvert(wn30:09269717-n)\"}], \"cat\": \"n\", \"id\": 1, \"lq\": \"en\", \"lt\": \"en\", \"t\": \"x\", \"w\": \"dragon\"}~n", []),
          format(Out, "{\"alts\": [{\"s0\": \"1\"}], \"cat\": \"n\", \"id\": 2, \"lq\": \"en\", \"lt\": \"en\", \"t\": \"x\", \"w\": \"hors_du_jeu\"}~n", [])
        ), close(Out)),
    lancer([fr-n-lion, en-n-dragon], complet, ['--k-essai', '--alternatives', F], 0, S, _),
    directory_file_path(S, 'controle_alternatives.json', FA),
    setup_call_cleanup(open(FA, read, In, [encoding(utf8)]), json_read_dict(In, C), close(In)),
    C.enregistrements_du_jeu == 2, C.s0_verifies == 4, C.repli_d20_ignores == 1, C.absences_n == 1,
    C.absences = [A], A.lemme == "lion", A.s0 == "999",
    % l'absence n'a rien changé aux candidats
    candidats(S, Ls), du_triplet(Ls, fr, n, lion, Rs), \+ ( member(R, Rs), nth1(4, R, "999") ), !.

% --- les refus : code 2, aucune sortie -----------------------------------------------------------------------------------------------------------------
test(dossier_de_sortie_existant_est_refuse, [true(Code == 2)]) :-
    executer([fr-n-lion], complet, S1), ecrire_mots([fr-n-lion], MF), dossier_k(complet, DK),
    lancer_args(MF, S1, ['--k', DK, '--k-essai'], Code, _),
    octets(S1, 'mots_k.tsv', O), string_length(O, N), N > 0, !.
test(ecraser_accepte_un_dossier_existant, [true(Code == 0)]) :-
    executer([fr-n-lion], complet, S1), ecrire_mots([fr-n-lion], MF), dossier_k(complet, DK),
    lancer_args(MF, S1, ['--k', DK, '--k-essai', '--ecraser'], Code, _), !.
test(triplet_mal_forme_arrete_sans_sortie, [forall(member(Ligne, ["de\tn\tx", "fr\tz\tx", "fr\tn\t", "fr\tn", "fr\tn\tx\ty"]))]) :-
    tmp_file(mal, T), atom_concat(T, '.tsv', F),
    setup_call_cleanup(open(F, write, S0, [encoding(utf8), newline(posix)]), format(S0, "langue\tcat\tlemme~nfr\tn\tlion~n~s~n", [Ligne]), close(S0)),
    sortie_neuve(S), dossier_k(complet, DK),
    lancer_args(F, S, ['--k', DK, '--k-essai'], Code, Err), Code == 2, \+ exists_directory(S), sub_string(Err, _, _, _, "triplet_mal_forme"), !.
test(triplet_repete_ou_en_tete_absent_arrete_sans_sortie) :-
    tmp_file(mal, T), atom_concat(T, '.tsv', F), dossier_k(complet, DK), sortie_neuve(S),
    setup_call_cleanup(open(F, write, S0, [encoding(utf8), newline(posix)]), format(S0, "langue\tcat\tlemme~nfr\tn\tlion~nfr\tn\tlion~n", []), close(S0)),
    lancer_args(F, S, ['--k', DK, '--k-essai'], Code, _), Code == 2, \+ exists_directory(S),
    setup_call_cleanup(open(F, write, S1, [encoding(utf8), newline(posix)]), format(S1, "fr\tn\tlion~n", []), close(S1)),
    lancer_args(F, S, ['--k', DK, '--k-essai'], Code2, _), Code2 == 2, \+ exists_directory(S), !.
test(k_d_essai_sans_k_essai_est_refuse_sans_sortie) :-
    ecrire_mots([fr-n-lion], MF), sortie_neuve(S), dossier_k(complet, DK),
    lancer_args(MF, S, ['--k', DK], Code, Err), Code == 2, \+ exists_directory(S), sub_string(Err, _, _, _, "k_d_essai_refuse"), !.
test(k_non_chargeable_est_refuse_sans_repli_ni_sortie) :-
    ecrire_mots([fr-n-lion], MF), sortie_neuve(S), tmp_file(k_vide, Vide), make_directory_path(Vide),
    lancer_args(MF, S, ['--k', Vide, '--k-essai'], Code, Err), Code == 2, \+ exists_directory(S), sub_string(Err, _, _, _, "k_non_chargeable"), !.
test(k_obligatoire_et_pas_de_repli_historique) :-
    ecrire_mots([fr-n-lion], MF), sortie_neuve(S),
    lancer_args(MF, S, [], C1, _), C1 == 2, \+ exists_directory(S),
    lancer_args(MF, S, ['--k', historique], C2, _), C2 == 2, \+ exists_directory(S), !.

:- end_tests(candidats_k).
