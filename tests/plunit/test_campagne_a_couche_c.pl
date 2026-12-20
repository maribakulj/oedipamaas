:- encoding(utf8).
/*  Campagne A, lot A6 : la couche C (K synthétique compilé par le constructeur) ; SPEC_CAMPAGNE_A.md, § 3.2 (et §§ 1.2, 1.4, 2.1).

    CE QUE CE FICHIER ÉTABLIT : la configuration oedipamaas/k/configs/synthetique_a.pl (mode complet) et synthetique_a_attestees.pl (mode attestees_seules) se
    construit par la commande du constructeur, sur l'extrait de la CI (tests/donnees_ci), et le K produit a la composition, les comptes, les fondements
    (AFF-4), l'usage `tests` (AFF-5), les conflits F-2 compilés (REQUALIFIÉ (Q-A1 (a), 19/12) : les conflits déclarés de la configuration en `complet`, aucun en
    `attestees_seules` ; ANCIEN ATTENDU : zéro STRUCTUREL, G-1/G-7), la conformité à INV-X2 et la vue
    croisée avec la couche I (le sous-ensemble constructible) que fixent les attendus du lot A1 : tests/plunit/donnees_campagne_a/ksa_cas.pl, section
    « LA COUCHE C ». Les attendus ne sont lus que dans ce fichier de données, jamais d'une sortie du constructeur ; ils ne sont pas modifiés ici.

    Q-A1 (a), DÉCISION DU 19/12 (SPEC_QA1.md, règles Q1-1 à Q1-5) : le constructeur émet en `complet` les alias et distinctions d'individus proposés ou contestés (fondement
    `hypothese(connaissance_non_attestee | connaissance_contestee, …)`) ; `attestees_seules` est inchangé ; une relation rejetée n'est jamais compilée. Les attendus de ce fichier
    écrits sous G-1 (« aucun alias non attesté compilé », F-2 = 0 « par structure ») sont requalifiés : jeu KSA-3, ancien attendu gardé en trace (tests : « REQUALIFIÉ (Q-A1 (a),
    19/12). ANCIEN ATTENDU : … » ; données : ksa_c_attendu_ancien/4, ksa_c_vue_ancien/2). Les nouveaux attendus sont écrits d'après la spécification et les statuts des relations
    de la configuration (ksa_cas.pl), jamais d'après une sortie.

    CE QU'IL NE DIT PAS : que K est juste. Le K synthétique est d'ESSAI : ses jugements viennent de relecteurs d'essai (`fixture_campagne_a`,
    `fixture_campagne_b`), le manifeste porte usage(tests), et aucun code tiré de ce K n'est exploitable. Une clôture « attestée » est une attestation
    D'ESSAI, jamais une attestation empirique ; aucune exhaustivité réelle ne se déduit de la présence d'un individu (EX-1).

    LES ÉCARTS SONT DES ÉCHECS. Un compte ou un fondement que le constructeur ne produit pas comme l'attendu l'a écrit fait échouer le test et écrit sur la
    sortie d'erreur la différence exacte (manque / en plus) ; l'attendu et la configuration ne sont pas ajustés pour faire passer (consigne du lot, § 3.3).
    ADJUDICATION DE L'ORCHESTRATEUR DU 17/12 (lot A6 bis) : la couche C se scinde en deux. La configuration principale (`synthetique_a`, `synthetique_a_attestees`) n'a AUCUNE clôture non conforme
    à INV-X2 : elle se construit avec le code 0 et se charge. La configuration négative `synthetique_a_inv_x2` (mode complet) porte les deux clôtures non conformes (fr GAUDRIC [i23], en SOLENN
    [i18, i19]) : construction code 1, violations INV-X2 primaires sur ces deux relations seulement, K non chargeable (SPECIFICATION_K.md, § 6.3, précision du 29/11 ; INV-X2). Motifs et règles :
    tests/plunit/donnees_campagne_a/LISEZMOI.md. Le correctif G-8 du constructeur (le qualifier émet les relations `rd`) est en place ; les attendus que A1 déclarait non déductibles
    (compteur `compiler_exhaustifs_designation`) sont écrits dans ksa_cas.pl d'après la spécification (§ 1.2, AFF-4), non d'après la sortie du constructeur.

    Aucune ressource hors du dépôt : ce fichier court dans la CI ordinaire. Les K construits vont dans des dossiers temporaires, jamais dans le dépôt. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/cle_noyau', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).

% --- les attendus du lot A1, chargés dans un module à part (aucune pollution de `user`) --------------------------------------------------------
:- dynamic ici_/1, dossier_/2, code_/2, cache_k/2.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- ici_(D), directory_file_path(D, 'donnees_campagne_a/ksa_cas.pl', F), ksa_cas_t:load_files(F, [encoding(utf8)]).

racine(R) :- ici_(D), file_directory_name(D, D1), file_directory_name(D1, R).
construire_pl(P) :- racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P).
fichier_config(complet, 'oedipamaas/k/configs/synthetique_a.pl').
fichier_config(attestees_seules, 'oedipamaas/k/configs/synthetique_a_attestees.pl').
fichier_config(inv_x2, 'oedipamaas/k/configs/synthetique_a_inv_x2.pl').      % la configuration négative (adjudication du 17/12)
jugements_fichier('oedipamaas/k/configs/jugements_synthetique_a.pl').
jugements_fichier_inv_x2('oedipamaas/k/configs/jugements_synthetique_a_inv_x2.pl').
modes([complet, attestees_seules]).

% construire(+Nom, +Mode, -Dossier, -Code) : une construction par commande, dans un dossier temporaire neuf (mémorisée par nom)
construire(Nom, Mode, Dossier, Code) :-
    (   dossier_(Nom, D0) -> Dossier = D0, code_(Nom, Code)
    ;   tmp_file(ksa_couche_c, D1), make_directory_path(D1), Dossier = D1,
        racine(R), construire_pl(P), fichier_config(Mode, C),
        process_create(path(swipl), [P, '--config', C, '--sortie', Dossier],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut),
        (   Statut = exit(Code) -> true ; Code = Statut ),
        (   ( Code == 0 ; Nom == inv_x2 ) -> true ; format(user_error, "construction de K (~w) : ~w~n~s~n", [Mode, Statut, Err]) ),
        assertz(dossier_(Nom, Dossier)), assertz(code_(Nom, Code))
    ).

:- at_halt(forall(retract(dossier_(_, D)), catch(delete_directory_and_contents(D), _, true))).

dossier(Mode, D) :- construire(Mode, Mode, D, _).
termes_k(Mode, Ts) :- ( cache_k(Mode, Ts0) -> Ts = Ts0 ; dossier(Mode, D), directory_file_path(D, 'k.pl', F), lire_termes(F, k, Ts), assertz(cache_k(Mode, Ts)) ).
manifeste(Mode, M) :- dossier(Mode, D), directory_file_path(D, 'manifeste.pl', F), lire_termes(F, manifeste, M).
violations(Mode, Vs) :- dossier(Mode, D), directory_file_path(D, 'violations.pl', F), lire_termes(F, violations, Vs).
config_termes(Mode, Cfg) :- racine(R), fichier_config(Mode, C), directory_file_path(R, C, F), lire_termes(F, config, Cfg).
jugements_termes_inv_x2(Js) :- racine(R), jugements_fichier_inv_x2(J), directory_file_path(R, J, F), lire_termes(F, jugements, Js).
jugements_termes(Js) :- racine(R), jugements_fichier(J), directory_file_path(R, J, F), lire_termes(F, jugements, Js).

preparer :-
    forall(modes(Ms), forall(member(M, Ms),
        (   construire(M, M, _, Code),
            (   Code == 0 -> true ; throw(error(construction_de_la_couche_c_en_echec(M, Code), _)) ) ))),
    declarer_lemmes.

% les deux noms de lemmes de l'extrait (A1 : « ksa_c_lemme_choisi/3 déclaré dans la configuration ») : lus dans la configuration, jamais écrits ici
declarer_lemmes :-
    config_termes(complet, Cfg),
    forall(( member(N-Id, [1-i17, 2-i20]) ),
           (   memberchk(individu(Id, _, [Nom]), Cfg), cle_noyau:cle_de_nom(Nom, Cle),
               ksa_cas_t:assertz(ksa_c_lemme_choisi(N, Nom, Cle)) )).

% --- un écart : la différence exacte, sur la sortie d'erreur ---------------------------------------------------------------------------------
egal(Titre, Attendu0, Obtenu0) :-
    sort(Attendu0, Attendu), sort(Obtenu0, Obtenu),
    (   Attendu == Obtenu -> true
    ;   ord_subtract(Attendu, Obtenu, Manque), ord_subtract(Obtenu, Attendu, EnPlus),
        length(Manque, NM), length(EnPlus, NP),
        format(user_error, "~nECART ~w : ~d manquants (attendus, absents du K), ~d en plus (dans le K, non attendus)~n  manque : ~q~n  en plus : ~q~n",
               [Titre, NM, NP, Manque, EnPlus]),
        fail
    ).
egal_nombre(Titre, Attendu, Obtenu) :-
    (   Attendu =:= Obtenu -> true
    ;   format(user_error, "~nECART ~w : attendu ~w, produit ~w (difference ~w)~n", [Titre, Attendu, Obtenu, Obtenu-Attendu]), fail ).

compte(Mode, Nom, N) :- manifeste(Mode, M), memberchk(comptes(Nom, N), M).

% les statuts dont les relations sont compilées dans un mode (Q1-1, Q1-2) : complet = toutes celles qui ne sont pas rejetées ; attestees_seules = les attestées
statuts_visibles(complet, [attestee, proposee, contestee]).
statuts_visibles(attestees_seules, [attestee]).

% la classe d'un fondement (celle de ksa_c_vue/3)
classe(attestee(_), attestee).
classe(postulat(P, _), postulat(P)).
classe(hypothese(N, _, _), hypothese(N)).

% la vue compilée : {Fait-Classe}, lue dans les termes k.pl (fait compilé et fondement_k correspondant) ; distincts : sans la source
vue_compilee(Ts, Vue) :-
    findall(Fait-Classe,
            (   (   member(designe_k(L, C, I, _), Ts), Fait0 = designe(L, C, I), Fait = Fait0
                ;   member(alias_k(U, V, _, _, _), Ts), Fait0 = alias(U, V), Fait = Fait0
                ;   member(distincts_k(U, V, S, _, _), Ts), Fait0 = distincts(U, V, S), Fait = distincts(U, V)
                ;   member(exhaustif_designe_k(L, C, _), Ts), Fait0 = exhaustif(designe(L, C)), Fait = Fait0 ),
                findall(F, member(fondement_k(Fait0, F), Ts), [Fond]),     % INV-K1 : exactement un fondement
                (   classe(Fond, Classe) -> true ; Classe = classe_inconnue(Fond) ) ),
            Vue0),
    sort(Vue0, Vue).

attendue(Mode, Vue) :- findall(Fait-Classe, ksa_cas_t:ksa_c_vue(Mode, Fait, Classe), V0), sort(V0, Vue).

paire(U, V, P) :- ( U @< V -> P = U-V ; P = V-U ).

:- begin_tests(ksa_couche_c, [setup(preparer)]).

% === la construction ===========================================================================================================================
test(construction_complet_code_0) :- construire(complet, complet, _, 0).
test(construction_attestees_seules_code_0) :- construire(attestees_seules, attestees_seules, _, 0).

test(aucune_violation_primaire_ni_derivee, [forall(member(Mode, [complet, attestees_seules]))]) :-
    violations(Mode, Vs),
    forall(member(violation(R, N, _, _), Vs), ( N == signalement, memberchk(R, ['INV-N1', 'INV-N2', 'INV-N3', 'INV-ID3']) )).

% déterminisme : deux constructions de la même configuration donnent les mêmes octets
test(deux_constructions_donnent_les_memes_octets, [forall(member(Mode, [complet, attestees_seules]))]) :-
    atom_concat(Mode, '_bis', Nom), construire(Nom, Mode, D2, 0), dossier(Mode, D1),
    forall(member(F, ['k.pl', 'manifeste.pl', 'violations.pl', 'jugements.pl']),
           ( directory_file_path(D1, F, P1), directory_file_path(D2, F, P2),
             read_file_to_string(P1, S1, []), read_file_to_string(P2, S2, []), S1 == S2 )).

% les deux fichiers de configuration ne diffèrent que par le nom, le fichier de rédaction, le mode et le K nommé (aucune autre ligne)
test(les_deux_configurations_ne_different_que_par_le_mode) :-
    racine(R), fichier_config(complet, C1), fichier_config(attestees_seules, C2),
    directory_file_path(R, C1, P1), directory_file_path(R, C2, P2),
    read_file_to_string(P1, S1, [encoding(utf8)]), read_file_to_string(P2, S2, [encoding(utf8)]),
    split_string(S1, "\n", "", L1), split_string(S2, "\n", "", L2),
    length(L1, N), length(L2, N),
    findall(A, ( nth1(I, L1, A), nth1(I, L2, B), A \== B ), Diff1),
    length(Diff1, ND),
    egal_nombre(lignes_differentes, 5, ND).            % ligne de titre, commande, nom de la configuration, fichier de rédaction, K nommé

% le K se charge par le chargeur du noyau (qualifications recalculées = celles de k.pl, INV-C3 revérifié)
test(le_k_se_charge_par_le_chargeur_du_noyau, [forall(member(Mode, [complet, attestees_seules]))]) :-
    dossier(Mode, D),
    catch(connaissances_k:charger(D), E, ( print_message(error, E), format(user_error, "~nECART chargeur (~w) : ~q~n", [Mode, E]), fail )).

% === la configuration : la composition fixée par A1 (§ 3.2) ====================================================================================
test(trente_individus_un_nom_chacun_et_quatre_groupes_d_homonymes) :-
    config_termes(complet, Cfg),
    findall(Id-Ns, member(individu(Id, _, Ns), Cfg), Is), length(Is, 30),
    forall(member(_-Ns, Is), Ns = [_]),
    findall(Id, member(Id-_, Is), Ids), sort(Ids, IdsS), length(IdsS, 30),
    findall(Cle-Id, ( member(Id-[Nom], Is), cle_noyau:cle_de_nom(Nom, Cle) ), CIs0), sort(CIs0, CIs),
    findall(Cle-Ids2, bagof(I, member(Cle-I, CIs), Ids2), Gs),
    findall(Cle-Ids2, ( member(Cle-Ids2, Gs), Ids2 = [_, _|_] ), Partages0), sort(Partages0, Partages),
    findall(Cle-Ids3, ksa_cas_t:ksa_c_homonymes(Cle, Ids3), Attendus0), sort(Attendus0, Attendus),
    egal(homonymes, Attendus, Partages).

test(les_individus_de_la_configuration_sont_ceux_des_attendus) :-
    config_termes(complet, Cfg),
    findall(Id-Noms, member(individu(Id, _, Noms), Cfg), Obtenu),
    findall(Id-Noms, ( ksa_cas_t:ksa_c_individu(Id, Ns0, _), maplist(nom_attendu, Ns0, Noms) ), Attendu),
    egal(individus, Attendu, Obtenu).
nom_attendu(lemme(N), Nom) :- !, ksa_cas_t:ksa_c_lemme_choisi(N, Nom, _).
nom_attendu(Nom, Nom).

% les relations d'individus et leur statut effectif (les jugements d'essai de la configuration) : 12 alias (8 attestés, 2 proposés, 2 contestés), 8 distinctions
test(douze_alias_et_huit_distinctions_aux_statuts_attendus) :-
    config_termes(complet, Cfg), jugements_termes(Js),
    findall(alias(U, V)-St, ( member(relation_individus(_, alias, U, V, _), Cfg), statut_d(Js, alias(U, V), St) ), Al),
    findall(alias(U, V)-St, ksa_cas_t:ksa_c_alias(U, V, St, _), AlA),
    egal(statuts_des_alias, AlA, Al),
    length(Al, 12),
    findall(distinction(U, V)-St, ( member(relation_individus(_, distinction, U, V, _), Cfg), statut_d(Js, distinction(U, V), St) ), Di),
    findall(distinction(U, V)-St, ksa_cas_t:ksa_c_distincts(U, V, St, _), DiA),
    egal(statuts_des_distinctions, DiA, Di),
    length(Di, 8),
    findall(S, member(_-S, Al), SAl), msort(SAl, SAls), SAls == [attestee, attestee, attestee, attestee, attestee, attestee, attestee, attestee, contestee, contestee, proposee, proposee],
    findall(S, member(_-S, Di), SDi), msort(SDi, SDis), SDis == [attestee, attestee, attestee, attestee, attestee, attestee, proposee, proposee].
% le statut qu'ont les jugements d'une relation : aucun -> proposee ; attestation seule -> attestee ; attestation et rejet -> contestee
statut_d(Js, Sel, St) :-
    findall(S, member(jugement(_, Sel, S, _, _, _, _, _, _, _), Js), Ss0), sort(Ss0, Ss),
    (   Ss == [] -> St = proposee
    ;   Ss == [attestee] -> St = attestee
    ;   Ss == [attestee, rejetee] -> St = contestee
    ).

% les clôtures déclarées : 17 déclarations (6 attestées, 6 postulées, 2 par les deux, 3 proposées ; 0 non conforme : adjudication du 17/12) = 11 relations jugées (rd) + 6 postulats seuls ; 8 postulats complets cités (rp)
test(dix_sept_declarations_de_cloture_onze_relations_et_huit_postulats_cites) :-
    config_termes(complet, Cfg), jugements_termes(Js),
    findall(L-Cle-Is, member(config(relation_exhaustivite_designation, rd(_, L, Cle, Is)), Cfg), Rd), length(Rd, 11),
    findall(L-Cle-Is, ( ksa_cas_t:ksa_c_cloture(L, Cle, Is, D, _), D \= postulat(_) ), RdA),
    egal(relations_de_cloture, RdA, Rd),
    aggregate_all(count, ksa_cas_t:ksa_c_cloture(_, _, _, _, _), 17),
    % aucune des deux clôtures non conformes à INV-X2 (ni de leurs jugements) dans la configuration principale
    forall(ksa_cas_t:ksa_c_cloture_inv_x2(L0, C0, _, _, _),
           (   \+ member(config(relation_exhaustivite_designation, rd(_, L0, C0, _)), Cfg),
               \+ member(jugement(_, exhaustivite_designation(L0, C0), _, _, _, _, _, _, _, _), Js) )),
    findall(P-[L, Cle, Is], member(config(relation_postulat, rp(P, exhaustivite_designation, [L, Cle, Is])), Cfg), Rp),
    findall(P-[L, Cle, Is], ( ksa_cas_t:ksa_c_cloture(L, Cle, Is, D, _), ( D = postulat(P) ; D = relation_et_postulat(P) ) ), RpA),
    egal(relations_de_postulat, RpA, Rp), length(Rp, 8),
    % les postulats sont complets et cités par le K nommé ; chacun a un contre-exemple (INV-P1)
    memberchk(k_nomme(_, _, _, Cites, _, _), Cfg), findall(P, member(P-_, Rp), Ps0), sort(Ps0, Ps), msort(Cites, CitesS), egal(postulats_cites, Ps, CitesS),
    forall(member(P, Ps), ( memberchk(postulat(P, _, _, _, Cas, Contre), Cfg), Cas = [_|_], Contre = [_|_] )),
    % une clôture est attestée par un jugement d'essai ; une clôture proposée et une clôture postulée seule n'en ont aucun
    forall(( ksa_cas_t:ksa_c_cloture(L, Cle, _, D, _), memberchk(D, [relation_proposee]) ),
           \+ ( member(jugement(_, exhaustivite_designation(L, Cle), _, _, _, _, _, _, _, _), Js) )),
    forall(( ksa_cas_t:ksa_c_cloture(L, Cle, _, D, _), ( D = relation ; D = relation_et_postulat(_) ) ),
           member(jugement(_, exhaustivite_designation(L, Cle), attestee, personne(fixture_campagne_a), _, _, _, _, _, _), Js)).

% les trois conflits F-2 déclarés (alias non certain contre distinction attestée) : 2 directs et 1 sur chemin ; chacun a sa distinction attestée
test(trois_conflits_f2_declares_chacun_contre_une_distinction_attestee) :-
    findall(U-V-T, ksa_cas_t:ksa_c_alias(U, V, _, conflit(T)), Cs), msort(Cs, Cs1), length(Cs1, 3),
    findall(T, member(_-_-T, Cs1), Ts), msort(Ts, [chemin, direct, direct]),
    forall(member(U-V-_, Cs1),
           ( ksa_cas_t:ksa_c_alias(U, V, St, _), St \== attestee, ksa_cas_t:ksa_c_distincts(U, V, attestee, _) )).

% les deux lemmes : A1 laisse à A6 le choix des deux noms ; chacun est la forme d'une entrée de l'extrait, aucun des 28 autres noms ne l'est (cle_ambigue_k)
test(deux_cles_sont_aussi_des_lemmes_de_l_extrait_et_aucune_autre_cle_individuelle) :-
    termes_k(complet, Ts),
    findall(C-Is-Cau, member(cle_ambigue_k(C, Is, Cau), Ts), Amb), length(Amb, 6),
    findall(C, ( member(C-_-Cau, Amb), memberchk(lemme(_), Cau) ), CLem0), sort(CLem0, CLem),
    findall(Cle, ksa_cas_t:ksa_c_lemme_choisi(_, _, Cle), CLemA0), sort(CLemA0, CLemA),
    egal(cles_lemmes, CLemA, CLem),
    findall(C, ( member(C-_-Cau, Amb), memberchk(individus_de_k, Cau) ), CHom0), sort(CHom0, CHom),
    findall(C, ksa_cas_t:ksa_c_homonymes(C, _), CHomA0), sort(CHomA0, CHomA),
    egal(cles_homonymes, CHomA, CHom),
    % aucun homonyme n'est lemme, et aucun lemme n'est homonyme
    forall(member(C-_-Cau, Amb), \+ ( memberchk(lemme(_), Cau), memberchk(individus_de_k, Cau) )).

% === les comptes de la compilation (A1, ksa_c_attendu/4) ========================================================================================
test(compiler_designe_60, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_designe, Mode, A, _), compte(Mode, compiler_designe, N), egal_nombre(compiler_designe(Mode), A, N).
% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : compiler_alias = 8 dans les deux modes (test `compiler_alias_8` ; G-1 : seuls les alias attestés).
% Nouvel attendu (Q1-1, Q1-2, Q1-5), compté sur les statuts de la configuration : complet 12 (8 attestés + 2 proposés + 2 contestés), attestees_seules 8.
test(compiler_alias_12_en_complet_8_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_alias, Mode, A, _), compte(Mode, compiler_alias, N), egal_nombre(compiler_alias(Mode), A, N),
    statuts_visibles(Mode, SVs),
    aggregate_all(count, ( ksa_cas_t:ksa_c_alias(_, _, St, _), memberchk(St, SVs) ), AttendusParStatut), egal_nombre(alias_par_statut(Mode), AttendusParStatut, N).
% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : compiler_distincts = 6 dans les deux modes (test `compiler_distincts_6`).
% Nouvel attendu : complet 8 (6 attestées + 2 proposées), attestees_seules 6.
test(compiler_distincts_8_en_complet_6_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_distincts, Mode, A, _), compte(Mode, compiler_distincts, N), egal_nombre(compiler_distincts(Mode), A, N),
    statuts_visibles(Mode, SVs),
    aggregate_all(count, ( ksa_cas_t:ksa_c_distincts(_, _, St, _), memberchk(St, SVs) ), AttendusParStatut), egal_nombre(distincts_par_statut(Mode), AttendusParStatut, N).
% nouveaux compteurs (Q1-5) : les faits compilés de fondement hypothese (alias : 2 proposés + 2 contestés ; distinctions : 2 proposées) ; 0 en attestees_seules
test(compiler_alias_non_certains_4_en_complet_0_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_alias_non_certains, Mode, A, _), compte(Mode, compiler_alias_non_certains, N), egal_nombre(compiler_alias_non_certains(Mode), A, N),
    aggregate_all(count, ( ksa_cas_t:ksa_c_alias(_, _, St, _), St \== attestee, memberchk(St, [proposee, contestee]), Mode == complet ), Att), egal_nombre(alias_non_attestes_de_la_config(Mode), Att, N).
test(compiler_distincts_non_certains_2_en_complet_0_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_distincts_non_certains, Mode, A, _), compte(Mode, compiler_distincts_non_certains, N), egal_nombre(compiler_distincts_non_certains(Mode), A, N),
    aggregate_all(count, ( ksa_cas_t:ksa_c_distincts(_, _, St, _), St == proposee, Mode == complet ), Att), egal_nombre(distincts_non_attestes_de_la_config(Mode), Att, N).
% le sens du compteur est inchangé (Q1-5) : les relations non attestées RENCONTRÉES (2 alias proposés + 2 contestés + 2 distinctions proposées), compilées (complet) ou non
test(relations_d_individus_non_attestees_6_sens_inchange, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_relations_d_individus_non_attestees, Mode, A, _),
    compte(Mode, compiler_relations_d_individus_non_attestees, N), egal_nombre(non_attestees(Mode), A, N).
test(exhaustivites_designation_non_conformes_0_adjudication_17_12, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_exhaustivites_designation_non_conformes, Mode, A, _),
    compte(Mode, compiler_exhaustivites_designation_non_conformes, N), egal_nombre(non_conformes(Mode), A, N).
test(cles_ambigues_6_rapport_seulement, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(cle_ambigue_k, Mode, A, _),
    termes_k(Mode, Ts), aggregate_all(count, member(cle_ambigue_k(_, _, _), Ts), N), egal_nombre(cle_ambigue_k(Mode), A, N),
    compte(Mode, compiler_cles_ambigues_rapport, N).
% compiler_exhaustifs_designation : 19 (complet) et 16 (attestees_seules) : un fait par source (SPEC_CAMPAGNE_A.md § 1.2, lignes rd et rp ; AFF-4 « le manifeste compte les deux sources »)
test(compiler_exhaustifs_designation_un_fait_par_source_19_16, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(compiler_exhaustifs_designation, Mode, A, _), compte(Mode, compiler_exhaustifs_designation, N), egal_nombre(compiler_exhaustifs_designation(Mode), A, N).
% cohérence interne : le compteur compte les faits exhaustif_designe_k du K lui-même
test(le_compteur_d_exhaustifs_de_designation_compte_les_faits_du_k, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts), aggregate_all(count, member(exhaustif_designe_k(_, _, _), Ts), N),
    compte(Mode, compiler_exhaustifs_designation, C), egal_nombre(compteur_exhaustifs(Mode), N, C).
% AFF-4 : une clôture par relation ET postulat compte deux sources (deux faits pour la même clé), une clôture à une seule source en compte une
test(aff4_une_cloture_par_les_deux_sources_est_comptee_deux_fois, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    findall(L-C-N, ( ksa_cas_t:ksa_c_cloture(L, C, _, D, _), D \= relation_proposee, ( D = relation_et_postulat(_) -> N = 2 ; N = 1 ) ), Att),
    findall(L-C-N, ( member(L-C-_, Att), aggregate_all(count, member(exhaustif_designe_k(L, C, _), Ts), N) ), Obt),
    egal(sources_par_cloture(Mode), Att, Obt).

% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : test `zero_conflit_f2_compile_structurel` : zéro conflit F-2 compilé dans les deux modes, STRUCTUREL (G-1 et G-7 : le constructeur ne compilait aucun
% alias ni aucune distinction non attestés), le compte étant 0 + 0.
% Nouvel attendu (Q1-1, Q1-2, Q1-4) : un conflit F-2 compilé est un alias non certain (fondement hypothese) dont les deux extrémités sont aussi reliées par une distinction CERTAINE
% (fondement attestee) compilée. Leur nombre ne vient pas de la sortie mais des conflits DÉCLARÉS de la configuration (ksa_c_alias/4 conflit(_), 3 : 2 directs et 1 sur chemin) : en `complet`,
% ces trois conflits sont compilés (les deux côtés sont émis, et admis : INV-K5 ne porte que sur les alias certains), en `attestees_seules` aucun (l'alias non certain est invisible).
test(conflits_f2_compiles_egalent_les_conflits_declares_en_complet_et_aucun_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(conflits_f2_compiles, Mode, Attendu, _),
    termes_k(Mode, Ts),
    % l'attendu tiré de la configuration : tous les conflits déclarés en complet, aucun en attestees_seules
    findall(P, ( ksa_cas_t:ksa_c_alias(U, V, _, conflit(_)), paire(U, V, P) ), Declares0), sort(Declares0, Declares),
    (   Mode == complet -> length(Declares, AttenduConfig), AttenduPaires = Declares ; AttenduConfig = 0, AttenduPaires = [] ),
    egal_nombre(attendu_data_contre_attendu_config(Mode), AttenduConfig, Attendu),
    % le K : les alias non certains dont les extrémités sont aussi reliées par un distincts certain
    findall(P, ( member(alias_k(U, V, _, _, _), Ts), member(fondement_k(alias(U, V), F), Ts), F \= attestee(_),
                 member(distincts_k(X, Y, S, _, _), Ts), member(fondement_k(distincts(X, Y, S), attestee(_)), Ts), paire(X, Y, P), paire(U, V, P) ), Obtenus0),
    sort(Obtenus0, Obtenus),
    egal(paires_en_conflit_f2(Mode), AttenduPaires, Obtenus),
    length(Obtenus, N), egal_nombre(conflits_f2_compiles(Mode), Attendu, N),
    ksa_cas_t:ksa_c_attendu(conflits_f2_declares, par_construction, 3, _),
    length(Declares, 3),
    % les types déclarés : 2 directs, 1 sur chemin
    findall(T, ksa_cas_t:ksa_c_alias(_, _, _, conflit(T)), Ts0), msort(Ts0, [chemin, direct, direct]).
% les trois distinctions qui s'opposent aux alias non certains sont compilées dans les deux modes ; l'alias non certain n'est compilé qu'en complet, avec son fondement d'hypothèse
% (la nature suit le statut : proposee -> connaissance_non_attestee, contestee -> connaissance_contestee)
% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : test `les_distinctions_des_conflits_declares_sont_compilees_pas_les_alias` : dans les deux modes la distinction est compilée et l'alias ne l'est JAMAIS (G-1).
test(les_deux_cotes_des_conflits_declares_sont_compiles_en_complet_seule_la_distinction_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    forall(ksa_cas_t:ksa_c_alias(U, V, St, conflit(_)),
           (   ( member(distincts_k(U, V, S, _, _), Ts), member(fondement_k(distincts(U, V, S), attestee(_)), Ts)
               ; member(distincts_k(V, U, S, _, _), Ts), member(fondement_k(distincts(V, U, S), attestee(_)), Ts) ),
               (   Mode == complet
               ->  nature_hypothese(St, Nat),
                   (   member(alias_k(U, V, _, _, _), Ts), member(fondement_k(alias(U, V), hypothese(Nat, _, _)), Ts)
                   ;   member(alias_k(V, U, _, _, _), Ts), member(fondement_k(alias(V, U), hypothese(Nat, _, _)), Ts) )
               ;   \+ member(alias_k(U, V, _, _, _), Ts), \+ member(alias_k(V, U, _, _, _), Ts) ) )).
nature_hypothese(proposee, connaissance_non_attestee).
nature_hypothese(contestee, connaissance_contestee).

% le contenu : alias et distinctions compilés = les relations de la vue du mode (Q1-1, Q1-2) ; les désignations : 30 noms dans les 2 langues
% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : test `les_alias_compiles_sont_les_alias_attestes_seulement` : alias compilés = alias attestés, dans les deux modes (« non les proposés ni les contestés »).
% Nouvel attendu : complet = les 12 alias non rejetés (attestés, proposés, contestés) ; attestees_seules = les 8 attestés.
test(les_alias_compiles_sont_les_non_rejetes_en_complet_et_les_attestes_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts), statuts_visibles(Mode, SVs),
    findall(P, ( member(alias_k(U, V, _, _, _), Ts), paire(U, V, P) ), Obt),
    findall(P, ( ksa_cas_t:ksa_c_alias(U, V, St, _), memberchk(St, SVs), paire(U, V, P) ), Att),
    egal(alias_compiles(Mode), Att, Obt),
    % le fondement de chaque alias compilé suit son statut : attestee -> attestee/1, proposee et contestee -> hypothese de la nature correspondante
    forall(( ksa_cas_t:ksa_c_alias(U, V, St, _), memberchk(St, SVs) ),
           (   member(fondement_k(alias(U, V), F), Ts),
               (   St == attestee -> F = attestee(_) ; nature_hypothese(St, Nat), F = hypothese(Nat, _, conditions(toutes, essai)) ) )).
% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : test `les_distinctions_compilees_sont_les_distinctions_attestees_seulement` : distincts_k et distinction_individus_k = les distinctions attestées, dans les deux modes.
% Nouvel attendu : complet = les 8 distinctions (6 attestées + 2 proposées) ; attestees_seules = les 6 attestées. Même ensemble pour distinction_individus_k (comme pour l'attestée, Q1-1).
test(les_distinctions_compilees_sont_les_non_rejetees_en_complet_et_les_attestees_en_attestees_seules, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts), statuts_visibles(Mode, SVs),
    findall(P, ( member(distincts_k(U, V, _, _, _), Ts), paire(U, V, P) ), Obt),
    findall(P, ( member(distinction_individus_k(U, V, _, _, _), Ts), paire(U, V, P) ), Obt2),
    findall(P, ( ksa_cas_t:ksa_c_distincts(U, V, St, _), memberchk(St, SVs), paire(U, V, P) ), Att),
    egal(distincts_compiles(Mode), Att, Obt),
    egal(distinction_individus_compilees(Mode), Att, Obt2),
    forall(( ksa_cas_t:ksa_c_distincts(U, V, St, Src), memberchk(St, SVs) ),
           (   member(fondement_k(distincts(U, V, Src), F), Ts),
               (   St == attestee -> F = attestee(_) ; F = hypothese(connaissance_non_attestee, _, conditions(toutes, essai)) ) )).
test(les_designations_sont_les_trente_noms_dans_chaque_langue_et_attestees, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    findall(designe(L, C, I), member(designe_k(L, C, I, _), Ts), Obt),
    findall(designe(L, C, I), ( ksa_cas_t:ksa_c_langue(L), ksa_cas_t:ksa_c_cle(I, C) ), Att),
    egal(designations(Mode), Att, Obt),
    forall(member(designe_k(L, C, I, _), Ts), member(fondement_k(designe(L, C, I), attestee(_)), Ts)).      % G-3 : toujours attestee
test(les_designations_sont_les_memes_dans_les_deux_modes) :-
    termes_k(complet, T1), termes_k(attestees_seules, T2),
    findall(D, ( member(D, T1), D = designe_k(_, _, _, _) ), D1), findall(D, ( member(D, T2), D = designe_k(_, _, _, _) ), D2),
    egal(designations_entre_modes, D1, D2).

% === les clôtures : EX-1, INV-X2, AFF-4 =========================================================================================================
% EX-1 : un exhaustif compilé a une source déclarée ; aucun ensemble d'individus n'en produit un tout seul
test(ex1_aucune_cloture_n_est_deduite_de_la_presence_des_individus, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    findall(L-C, member(exhaustif_designe_k(L, C, _), Ts), Ex0), sort(Ex0, Ex),
    findall(L-C, ksa_cas_t:ksa_c_cloture(L, C, _, _, conforme), Dec0), sort(Dec0, Dec),
    ord_subtract(Ex, Dec, SansDeclaration),
    (   SansDeclaration == [] -> true
    ;   format(user_error, "~nECART EX-1 (~w) : exhaustifs compilés sans déclaration : ~q~n", [Mode, SansDeclaration]), fail ),
    % la présence ne clôt rien : il y a des clés de désignation, deux ou plus individus (homonymes), sans clôture compilée
    findall(L-C, member(designe_k(L, C, _, _), Ts), Cles0), sort(Cles0, Cles), length(Cles, NC), length(Ex, NE), NC > NE,
    forall(( ksa_cas_t:ksa_c_homonymes(Cle, _), ksa_cas_t:ksa_c_langue(L), \+ ksa_cas_t:ksa_c_cloture(L, Cle, _, _, _) ),
           \+ member(exhaustif_designe_k(L, Cle, _), Ts)).
test(ex1_la_source_d_un_exhaustif_est_une_relation_ou_un_postulat_declare, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts), config_termes(Mode, Cfg),
    forall(member(exhaustif_designe_k(L, C, Src), Ts),
           (   Src = relation(R), memberchk(relation(R, exhaustivite_designation, [L, C, _], _, _, _), Ts)
           ;   Src = postulat(P, _), memberchk(config(relation_postulat, rp(P, exhaustivite_designation, [L, C, _])), Cfg) )).

% INV-X2 : la liste déclarée d'un exhaustif compilé égale Dom(L, Cle) compilé, non vide
test(inv_x2_la_liste_declaree_egale_le_domaine_compile, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    forall(member(exhaustif_designe_k(L, C, _), Ts),
           (   findall(I, member(designe_k(L, C, I, _), Ts), Dom0), sort(Dom0, Dom), Dom \== [],
               ksa_cas_t:ksa_c_cloture(L, C, Is, _, conforme), sort(Is, Dom) )).
% AFF-4 : les fondements des clôtures, par genre de déclaration (ksa_c_fondement_attendu/4) ; fondement compilé d'une clôture, ou non_compilee / invisible
fondement_obtenu(Ts, L, C, Resultat) :-
    (   \+ member(exhaustif_designe_k(L, C, _), Ts) -> ( member(fondement_k(exhaustif(designe(L, C)), _), Ts) -> Resultat = fondement_sans_fait ; Resultat = non_compilee_ou_invisible )
    ;   findall(F, member(fondement_k(exhaustif(designe(L, C)), F), Ts), [Fond]), classe(Fond, Cl),
        (   Cl = hypothese(N) -> Resultat = hypothese(N) ; Resultat = Cl )
    ).
% un attendu `invisible` (mode attestees_seules, proposée) et `non_compilee` (INV-X2) se lisent tous deux : aucun fait exhaustif dans le K
attendu_normalise(non_compilee, non_compilee_ou_invisible) :- !.
attendu_normalise(invisible, non_compilee_ou_invisible) :- !.
attendu_normalise(X, X).

aff4(Genre, Mode) :-
    termes_k(Mode, Ts),
    findall(L-C-A, ( ksa_cas_t:ksa_c_cloture(L, C, _, D, Conf), genre(D, Conf, Genre),
                     ksa_cas_t:ksa_c_fondement_attendu(L, C, Fc, Fa), ( Mode == complet -> A0 = Fc ; A0 = Fa ), attendu_normalise(A0, A) ),
            Att),
    findall(L-C-O, ( member(L-C-_, Att), fondement_obtenu(Ts, L, C, O) ), Obt),
    egal(aff4(Genre, Mode), Att, Obt).
genre(relation, conforme, relation).
genre(relation_et_postulat(_), conforme, relation_et_postulat).
genre(postulat(_), conforme, postulat).
genre(relation_proposee, conforme, proposee).

test(aff4_une_cloture_attestee_par_relation_a_le_fondement_attestee, [forall(member(Mode, [complet, attestees_seules]))]) :- aff4(relation, Mode).
test(aff4_une_cloture_par_relation_et_postulat_a_le_fondement_attestee, [forall(member(Mode, [complet, attestees_seules]))]) :- aff4(relation_et_postulat, Mode).
test(aff4_une_cloture_postulee_seule_a_le_fondement_postulat_jamais_attestee, [forall(member(Mode, [complet, attestees_seules]))]) :- aff4(postulat, Mode).
test(aff4_une_cloture_proposee_est_une_hypothese_en_complet_invisible_en_attestees, [forall(member(Mode, [complet, attestees_seules]))]) :- aff4(proposee, Mode).

% MC1 (AFF-4) : aucune clôture déclarée seulement par postulat n'est présentée comme attestée, ni l'inverse ; le postulat est celui de la déclaration
test(aucune_cloture_postulee_n_est_presentee_comme_attestee, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    forall(ksa_cas_t:ksa_c_cloture(L, C, _, postulat(P), conforme),
           (   member(exhaustif_designe_k(L, C, Src), Ts), Src = postulat(P, _),
               findall(F, member(fondement_k(exhaustif(designe(L, C)), F), Ts), [Fond]), Fond = postulat(P, _) )).

% une clôture attestée (d'essai) a un fondement qui cite un jugement d'essai ; une clôture postulée n'en cite aucun
test(une_cloture_attestee_cite_des_jugements_d_essai_une_postulee_aucun, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts),
    forall(( member(fondement_k(exhaustif(designe(_, _)), F), Ts) ),
           (   F = attestee(prov_k(_, Js)) -> Js \== []
           ;   F = postulat(_, prov_k(_, Js)) -> Js == []
           ;   true )).

% === la vue de la couche C = la vue de la couche I restreinte au sous-ensemble constructible (contrôle croisé I/C) ===================================
% REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU (KSA-2) : la vue de `complet` égalait la vue des relations ATTESTÉES seules (ksa_c_vue_ancien/2) ; elle comprend désormais les alias proposés
% (hypothese(connaissance_non_attestee)), contestés (hypothese(connaissance_contestee)) et les distinctions proposées (hypothese(connaissance_non_attestee)). attestees_seules : inchangée.
test(la_vue_de_la_couche_c_egale_la_vue_attendue_de_la_couche_i, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts), vue_compilee(Ts, Obt), attendue(Mode, Att),
    egal(vue_croisee(Mode), Att, Obt).
% REQUALIFIÉ (Q-A1 (a), 19/12) : le test ci-dessous attend désormais la vue de KSA-3 (alias et distinctions proposés ou contestés en hypothèse, en complet). ANCIEN ATTENDU (KSA-2) : la vue ne
% contenait que les alias et distinctions attestés (ksa_c_vue_ancien/2).
% la vue par classe de fondement. REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : test `aucun_fait_d_individu_n_est_une_hypothese` : aucun alias, distincts ni designe n'est une hypothèse (G-1, G-3, G-4).
% Nouvel attendu : les seules hypothèses sur des faits d'individus sont, en `complet`, les 4 alias non certains (2 proposés, 2 contestés) et les 2 distinctions proposées, avec la nature qui suit
% le statut ; en `attestees_seules` aucune ; aucun designe n'est jamais une hypothèse (G-3, Q1-6 : les désignations restent attestées).
test(les_hypotheses_d_individus_sont_les_relations_non_certaines_de_la_configuration_et_aucun_designe, [forall(member(Mode, [complet, attestees_seules]))]) :-
    termes_k(Mode, Ts), vue_compilee(Ts, Vue),
    findall(alias(U, V)-hypothese(Nat), member(alias(U, V)-hypothese(Nat), Vue), Als0), sort(Als0, Als),
    findall(distincts(U, V)-hypothese(Nat), member(distincts(U, V)-hypothese(Nat), Vue), Dis0), sort(Dis0, Dis),
    (   Mode == complet
    ->  findall(alias(U, V)-hypothese(Nat), ( ksa_cas_t:ksa_c_alias(U, V, St, _), St \== attestee, nature_hypothese(St, Nat) ), AttA0),
        findall(distincts(U, V)-hypothese(connaissance_non_attestee), ksa_cas_t:ksa_c_distincts(U, V, proposee, _), AttD0)
    ;   AttA0 = [], AttD0 = [] ),
    sort(AttA0, AttA), sort(AttD0, AttD),
    egal(alias_en_hypothese(Mode), AttA, Als), egal(distincts_en_hypothese(Mode), AttD, Dis),
    forall(member(designe(_, _, _)-Cl, Vue), Cl == attestee),
    % aucune autre hypothèse que celles-là et les clôtures proposées
    forall(member(Fait-hypothese(_), Vue), ( Fait = alias(_, _) ; Fait = distincts(_, _) ; Fait = exhaustif(designe(_, _)) )).

% === AFF-5 : l'usage ==============================================================================================================================
test(le_manifeste_porte_usage_tests, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(manifeste_usage, Mode, usage(U), _),
    manifeste(Mode, M), memberchk(usage(U), M), memberchk(mode(Mode), M),
    memberchk(anomalie(construire, usage, tests), M).
test(tout_jugement_du_k_vient_d_un_relecteur_d_essai) :-
    jugements_termes(Js), Js \== [],
    forall(member(jugement(_, _, _, Src, _, _, _, _, _, _), Js), ( Src = personne(N), sub_atom(N, 0, _, _, fixture_campagne_) )).
% aucun code tiré de ce K n'est exploitable (« K d'essai ») : sortie_noyau:exploitabilite/9 avec l'usage du manifeste, même pour un code `etabli`
% complet, sans hypothèse et compilé
test(un_code_etabli_tire_de_ce_k_n_est_pas_exploitable, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_cas_t:ksa_c_attendu(exploitable_de_tout_code, par_construction, exploitable(false, Raison), _),
    manifeste(Mode, M), memberchk(usage(U0), M), atom_string(U0, U),
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, U, true, [], Expl),
    get_dict(exploitable, Expl, false), get_dict(raison, Expl, R),
    atom_string(Raison, Rs), split_string(R, "'", "", Parts), atomic_list_concat(Parts, ' ', R1), atom_string(R1, R2),
    once(sub_string(R2, _, _, _, Rs)).      % l'attendu de A1 s'écrit « K d essai » (sans apostrophe, comme les autres textes d'attendus)

% === la configuration négative `synthetique_a_inv_x2` (adjudication du 17/12) ==================================================================
% SPECIFICATION_K.md : INV-X2 (liste déclarée différente de l'inventaire compilé : le fait n'est pas compilé, la violation est rapportée) ; la violation est primaire ;
% « un K qui a une violation primaire n'est pas chargeable » (§ 6.3, précision du 29/11).
test(neg_construction_code_1) :-
    ksa_cas_t:ksa_c_attendu_inv_x2(construction_code, A, _), construire(inv_x2, inv_x2, _, Code), egal_nombre(construction_code_inv_x2, A, Code).
test(neg_exactement_deux_violations_primaires_inv_x2_sur_les_deux_relations) :-
    violations(inv_x2, Vs),
    findall(L-C-D-K, member(violation('INV-X2', primaire, relation(_), liste_declaree_differente_designation(L, C, declares(D), compiles(K))), Vs), Obt),
    ksa_cas_t:ksa_c_attendu_inv_x2(violations_primaires_inv_x2, Att, _),
    egal(violations_inv_x2, Att, Obt),
    % aucune autre violation primaire ni dérivée
    findall(V, ( member(V, Vs), V = violation(R, N, _, _), N \== signalement, \+ ( R == 'INV-X2', N == primaire ) ), Autres),
    (   Autres == [] -> true ; format(user_error, "~nECART autres violations (inv_x2) : ~q~n", [Autres]), fail ).
test(neg_les_deux_relations_en_cause_sont_celles_des_clotures_non_conformes) :-
    termes_k(inv_x2, Ts), violations(inv_x2, Vs),
    forall(( ksa_cas_t:ksa_c_cloture_inv_x2(L, C, _, _, _) ),
           (   member(violation('INV-X2', primaire, relation(R), liste_declaree_differente_designation(L, C, _, _)), Vs),
               member(relation(R, exhaustivite_designation, [L, C, _], _, _, _), Ts) )).
test(neg_compteur_des_non_conformes_2) :-
    ksa_cas_t:ksa_c_attendu_inv_x2(compiler_exhaustivites_designation_non_conformes, A, _),
    compte(inv_x2, compiler_exhaustivites_designation_non_conformes, N), egal_nombre(non_conformes_inv_x2, A, N).
test(neg_le_manifeste_compte_deux_primaires_et_aucune_derivee) :-
    manifeste(inv_x2, M), memberchk(violations(P, D, _), M), egal_nombre(primaires_manifeste, 2, P), egal_nombre(derivees_manifeste, 0, D).
test(neg_aucun_exhaustif_designe_k_pour_ces_deux_cles_et_aucune_autre_cle_perdue) :-
    termes_k(inv_x2, Ts),
    ksa_cas_t:ksa_c_attendu_inv_x2(sans_exhaustif_designe_k, Cles, _),
    forall(member(L-C, Cles), \+ member(exhaustif_designe_k(L, C, _), Ts)),
    forall(member(L-C, Cles), \+ member(fondement_k(exhaustif(designe(L, C)), _), Ts)),
    % les 17 autres clôtures conformes sont compilées comme dans la configuration complète (rien d'autre n'est perdu) ; en GAUDRIC reste compilé
    memberchk(exhaustif_designe_k(en, 'GAUDRIC', _), Ts),
    forall(ksa_cas_t:ksa_c_cloture(L, C, _, _, conforme), member(exhaustif_designe_k(L, C, _), Ts)).
test(neg_le_k_n_est_pas_chargeable_k_non_chargeable_primaires_2) :-
    dossier(inv_x2, D),
    ksa_cas_t:ksa_c_attendu_inv_x2(chargeur, k_non_chargeable(primaires(Np)), _),
    catch(( connaissances_k:charger(D), Obt = charge ), error(E, _), Obt = E),
    (   Obt = k_lecture('INV-C3', violations, k_non_chargeable(primaires(Np), derivees(_))) -> true
    ;   format(user_error, "~nECART chargeur (inv_x2) : attendu k_non_chargeable(primaires(~w), ...), obtenu ~q~n", [Np, Obt]), fail ).
% la vue de la configuration négative = la vue attendue (les deux non conformes n'y sont jamais compilées)
% REQUALIFIÉ (Q-A1 (a), 19/12) : la vue attendue de la configuration négative est celle de `complet` en KSA-3 (alias et distinctions non certains en hypothèse). ANCIEN ATTENDU : celle de
% `complet` en KSA-2 (relations attestées seulement) ; ksa_c_vue_ancien(inv_x2, _).
test(neg_la_vue_compilee_egale_la_vue_attendue) :-
    termes_k(inv_x2, Ts), vue_compilee(Ts, Obt), attendue(inv_x2, Att), egal(vue_croisee(inv_x2), Att, Obt).
% la configuration négative ne diffère de la complète que par les deux clôtures non conformes (et leur jugements), le nom, le K nommé et les chemins
test(neg_la_configuration_ne_differe_de_la_complete_que_par_les_deux_clotures_non_conformes) :-
    config_termes(inv_x2, N), config_termes(complet, C),
    findall(rd(E, L, Cl, Is), member(config(relation_exhaustivite_designation, rd(E, L, Cl, Is)), N), RdN0), sort(RdN0, RdN),
    findall(rd(E, L, Cl, Is), member(config(relation_exhaustivite_designation, rd(E, L, Cl, Is)), C), RdC0), sort(RdC0, RdC),
    ord_subtract(RdN, RdC, EnPlus), ord_subtract(RdC, RdN, EnMoins),
    findall(L-Cl-Is, member(rd(_, L, Cl, Is), EnPlus), Plus),
    findall(L-Cl-Is, ksa_cas_t:ksa_c_cloture_inv_x2(L, Cl, Is, _, _), Att),
    egal(rd_en_plus, Att, Plus), EnMoins == [],
    % tout le reste de la configuration est identique (sauf nom, jugements, fichier de rédaction, K nommé)
    findall(T, ( member(T, N), \+ T = config(relation_exhaustivite_designation, _), \+ T = config(nom_de_la_configuration, _), \+ T = config(jugements, _),
                 \+ T = config(redaction_fichier, _), \+ T = k_nomme(_, _, _, _, _, _) ), RN),
    findall(T, ( member(T, C), \+ T = config(relation_exhaustivite_designation, _), \+ T = config(nom_de_la_configuration, _), \+ T = config(jugements, _),
                 \+ T = config(redaction_fichier, _), \+ T = k_nomme(_, _, _, _, _, _) ), RC),
    egal(reste_de_la_configuration, RC, RN),
    % les jugements : ceux de la principale, plus ceux des deux clôtures non conformes
    jugements_termes(J1), jugements_termes_inv_x2(J2),
    findall(E, ( member(E, J2), \+ memberchk(E, J1) ), Sup), length(Sup, 2),
    forall(ksa_cas_t:ksa_c_cloture_inv_x2(L, Cl, _, _, _), ( member(jugement(_, exhaustivite_designation(L, Cl), attestee, _, _, _, _, _, _, _), Sup) )),
    forall(member(E, J1), memberchk(E, J2)).

:- end_tests(ksa_couche_c).
