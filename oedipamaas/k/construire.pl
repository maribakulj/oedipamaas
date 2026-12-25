:- encoding(utf8).
/*  La commande de construction de K (docs/SPECIFICATION_K.md, § 6.3, § 7) :

        swipl oedipamaas/k/construire.pl --config CONFIG.pl --sortie DOSSIER [--diffusion interne|publique]

    Enchaîne les cinq opérations de K (K1 importer, K2 transformer, K3 valider avec qualifier, K4 compiler) et écrit, dans
    le dossier de sortie : `k.pl` (les faits), `manifeste.pl`, `violations.pl` et `rapport.txt`. Les trois premiers sont des
    termes Prolog écrits avec quotation ; chaque écriture est atomique (fichier temporaire, relu et vérifié, renommé).

    Codes de sortie (§ 6.3) :
      0  succès : aucune violation primaire ni dérivée (les signalements de données INV-N1, N2, N3 et ID3 ne comptent pas :
         ils sont toujours rapportés et comptés, dans le rapport et dans le manifeste) ;
      1  des violations d'invariants, primaires ou dérivées, rapportées. Le K est écrit pour le diagnostic, avec le compte de
         ses violations dans le manifeste ; il n'est pas chargeable par connaissances_k (§ 6.3) ;
      2  une entrée illisible ou mal formée (erreur de lecture, de syntaxe, d'encodage, configuration mal typée, historique
         illisible) ;
      3  une erreur interne, ou une construction concurrente déjà en cours dans le même dossier de sortie (verrou).

    Un verrou par dossier de sortie (`.verrou`) : une seconde construction concurrente échoue proprement (code 3 et un message
    qui nomme le processus). Ni la source ni la configuration ne sont modifiées. Les données produites vont sous
    /home/user/donnees/, jamais dans le dépôt.

    L'historique des jugements (INV-J1) vit dans un fichier propre, `jugements.pl` (les jugements résolus, en ajout seul), avec son
    empreinte au manifeste : une migration du format de k.pl ne le perd pas. Il est relu avec la lecture sûre, avec le k.pl
    précédent, et comparé aux empreintes du manifeste précédent ; une différence est une violation INV-J1. Un k.pl illisible est une
    erreur de lecture (code 2), mis de côté (.refuse), sauf si `jugements.pl` est là, intact : l'historique est alors celui de
    `jugements.pl`. Un jugement qui disparaît de la configuration est une violation INV-J1 ; il est reporté dans le nouveau k.pl et
    le nouveau jugements.pl : l'historique ne perd jamais un jugement.

    Diffusion publique (INV-L1) : si une ressource ne permet pas de diffuser ce qui en dérive, rien n'est écrit sous le nom
    final ; les sorties du diagnostic sont écrites avec le suffixe `.rejete`.  */
:- module(construire, [ construire/4, main/0, empreintes_courantes/4, importer_tout/4, charger_config/5 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(flux).
:- use_module(format_k).
:- use_module(lire_k).
:- use_module(commun_k).
:- use_module(importer_wordnet).
:- use_module(importer_wolf).
:- use_module(importer_dbnary).
:- use_module(importer_aat).
:- use_module(perimetre_graines).
:- use_module(transformer).
:- use_module(qualifier).
:- use_module(valider).
:- use_module(compiler).
:- use_module(cles).
:- use_module(historique).

:- if(( current_prolog_flag(os_argv, OA), member(A, OA), atom(A), file_base_name(A, 'construire.pl') )).
:- initialization(main, main).        % seulement comme script : `swipl construire.pl --config ... --sortie ...`
:- endif.
:- dynamic perf/4, verifier_actif/0.

version_specification('0.2').
version_constructeur('construire 0.2 (verticale)').

main :-
    set_stream(user_error, encoding(utf8)), set_stream(user_output, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    (   option_cli(Argv, '--verifier', SortieV)
    ->  (   option_cli(Argv, '--config', ConfigV) -> true
        ;   format(user_error, 'usage : swipl construire.pl --verifier SORTIE --config CONFIG.pl [--diffusion interne|publique]~n', []), halt(2) ),
        ( option_cli(Argv, '--diffusion', DV) -> true ; DV = interne ),
        (   catch(verifier_sortie(ConfigV, SortieV, [diffusion(DV)], CodeV), EV, true)
        ->  (   var(EV) -> halt(CodeV) ; sortie_erreur(EV) )
        ;   sortie_erreur(verification_a_echoue)
        )
    ;   main_construire(Argv)
    ).

main_construire(Argv) :-
    (   options_cli(Argv, Config, Sortie, D) -> true
    ;   format(user_error, 'usage : swipl construire.pl --config CONFIG.pl --sortie DOSSIER [--diffusion interne|publique] [--initialiser-historique] [--reserver-pile]~n', []),
        halt(2)
    ),
    ( memberchk('--initialiser-historique', Argv) -> Init = true ; Init = false ),
    ( memberchk('--reserver-pile', Argv) -> reserver_pile_globale ; true ),
    (   catch(construire(Config, Sortie, [diffusion(D), initialiser_historique(Init)], Code), E, true)
    ->  (   var(E) -> halt(Code) ; sortie_erreur(E) )
    ;   sortie_erreur(construire_a_echoue)
    ).

%!  reserver_pile_globale
%   Porte la pile globale à sa taille de travail dès le début (`--reserver-pile`, pour les ressources entières : K complet). La pile
%   globale double quand elle manque de place, et le doublement demande l'ancienne et la nouvelle ensemble ; tard dans la
%   construction, quand le tas des atomes et des faits est grand, ce doublement dépasse la mémoire permise alors que les données
%   utiles y tiennent. La pile est portée, tant que le tas est petit, à la plus grande puissance de deux qui tient dans les deux
%   tiers de `stack_limit` (2 Go pour `--stack-limit=3g`), puis jamais rendue (aucun trim_stacks ensuite : le ramasse-miettes ne
%   réduit pas la pile). Sans effet sur le contenu de K.
reserver_pile_globale :-
    current_prolog_flag(stack_limit, Limite),
    Cible0 is Limite * 2 // 3, Cible is 2 ** floor(log(Cible0) / log(2)),
    N is Cible // 2 // 24 + 100000,
    (   length(_, N), fail ; true ),
    garbage_collect.

% --option VALEUR ou --option=VALEUR
options_cli(Argv, Config, Sortie, Diff) :-
    option_cli(Argv, '--config', Config), option_cli(Argv, '--sortie', Sortie),
    ( option_cli(Argv, '--diffusion', Diff) -> memberchk(Diff, [interne, publique]) ; Diff = interne ).
option_cli(Argv, Nom, V) :-
    (   append(_, [Nom, V0|_], Argv) -> atom(V0)
    ;   member(A, Argv), atom_concat(Nom, '=', P), atom_concat(P, V0, A)
    ), V = V0.

sortie_erreur(error(k_lecture(Regle, Objet, Detail), _)) :- !,
    format(user_error, 'ERREUR ~w : ~q : ~q~n', [Regle, Objet, Detail]), halt(2).
sortie_erreur(error(k_verrou(Dossier, Pid), _)) :- !,
    format(user_error, 'ERREUR sortie_verrouillee : une construction est déjà en cours dans ~w (processus ~w)~n', [Dossier, Pid]),
    halt(3).
sortie_erreur(E) :- format(user_error, 'ERREUR INTERNE : ~q~n', [E]), halt(3).

%!  verifier_sortie(+Config, +Sortie, +Options, -Code)   `construire.pl --verifier SORTIE --config CONFIG`
%   Reconstruit depuis les ressources, dans un dossier temporaire (sans toucher à l'historique), et compare `k.pl` à l'octet. Les
%   faits d'entrée de `k.pl` (entrées, alignements, sens ouverts, pivot, familles, individus) ne sont protégés au chargement que par la
%   cohérence des empreintes : une altération aux empreintes recalculées ne se voit qu'ici. Code 0 : identique ; 1 : différent.
verifier_sortie(Config, Sortie, Opts, Code) :-
    absolute_file_name(Sortie, SortieAbs), directory_file_path(SortieAbs, 'k.pl', KAttendu),
    (   exists_file(KAttendu) -> true ; throw(error(k_lecture('INV-R2', fichier(KAttendu), absent), _)) ),
    tmp_file(k_verifier, Tmp), make_directory_path(Tmp),
    setup_call_cleanup(assertz(verifier_actif),
                       catch(construire(Config, Tmp, Opts, CodeB), Err, true),
                       retractall(verifier_actif)),
    (   var(Err)
    ->  directory_file_path(Tmp, 'k.pl', KNouveau),
        (   exists_file(KNouveau) -> true ; throw(error(k_lecture('INV-R2', fichier(KNouveau), reconstruction_sans_k_pl), _)) ),
        read_file_to_string(KAttendu, A, [encoding(utf8)]), read_file_to_string(KNouveau, B, [encoding(utf8)]),
        (   A == B
        ->  format('VERIFICATION : k.pl identique a la reconstruction (code de la reconstruction ~w)~n', [CodeB]), Code = 0
        ;   split_string(A, "\n", "", LA), split_string(B, "\n", "", LB),
            premiere_difference(LA, LB, 1, N, XA, XB),
            format('VERIFICATION : k.pl DIFFERE de la reconstruction, des la ligne ~w~n  sortie         : ~s~n  reconstruction : ~s~n', [N, XA, XB]),
            Code = 1
        ),
        catch(delete_directory_and_contents(Tmp), _, true)
    ;   catch(delete_directory_and_contents(Tmp), _, true), throw(Err)
    ).

premiere_difference([], [], _, 0, "", "") :- !.
premiere_difference([X|Xs], [Y|Ys], N, D, XA, XB) :-
    (   X == Y -> N1 is N + 1, premiere_difference(Xs, Ys, N1, D, XA, XB)
    ;   D = N, cut_chaine(X, XA), cut_chaine(Y, XB) ).
premiere_difference([X|_], [], N, N, XA, "(fin)") :- !, cut_chaine(X, XA).
premiere_difference([], [Y|_], N, N, "(fin)", XB) :- cut_chaine(Y, XB).
cut_chaine(S, C) :- ( string_length(S, L), L > 300 -> sub_string(S, 0, 300, _, C) ; C = S ).

%!  construire(+Config, +Sortie, +Options, -Code)  Code : 0 ou 1 (2 et 3 par exception, traduits par main/0)
construire(Config, Sortie, Opts, Code) :-
    raz_comptes, oublier_fichiers_lus, retractall(perf(_, _, _, _)),
    absolute_file_name(Config, ConfigAbs), file_directory_name(ConfigAbs, DirConfig),
    absolute_file_name(Sortie, SortieAbs),
    option_(diffusion(Diff), Opts, interne),
    % --- la configuration, les jugements (lus par le flux durci) ---------------------------------------------------------
    charger_config(ConfigAbs, DirConfig, CfgJ, JugAbs, JugT),
    make_directory_path(SortieAbs),
    setup_call_cleanup(verrouiller(SortieAbs),
                       construire_(CfgJ, ConfigAbs, JugAbs, JugT, SortieAbs, Diff, Opts, Code),
                       deverrouiller(SortieAbs)).

construire_(CfgJ, ConfigAbs, JugAbs, JugT, SortieAbs, Diff, Opts, Code) :-
    directory_file_path(SortieAbs, intermediaires, Interm), make_directory_path(Interm),
    % --- l'historique des jugements d'une construction antérieure (INV-J1) ----------------------------------------------
    historique(CfgJ, SortieAbs, Opts, Historique, AnomaliesH0, VioHist, InfoH),
    % --- K1 : importer ---------------------------------------------------------------------------------------------------
    importer_tout(CfgJ, Interm, TermesImportes, Annexes),
    % --- K2 : transformer ----------------------------------------------------------------------------------------------
    ressources_licences(CfgJ, RessT, LicT),
    append(RessT, TermesImportes, EntreeT),
    operation(k2_transformer, transformer(CfgJ, EntreeT, Trans)),
    % --- qualifier -------------------------------------------------------------------------------------------------------
    cfg_termes(CfgJ, k_nomme/6, KNommes), cfg_termes(CfgJ, regle_statut/3, RStat), cfg_termes(CfgJ, regle_passage/7, RPassP),
    cfg_termes(CfgJ, regle_exhaustivite/7, RExh), append(RPassP, RExh, RPass),
    append([EntreeT, Trans, KNommes, RStat, RPass], PourQualifier),
    operation(k3_qualifier, qualifier(CfgJ, PourQualifier, Qual0)),
    partition(est_violation, Qual0, VioQual, Qual),
    % --- les termes de K, hors de ce que le compilateur en déduit ----------------------------------------------------------------
    registre_fichiers(CfgJ, ConfigAbs, JugAbs, FichiersT),
    cfg_valeur(CfgJ, pivot, Pivot), cfg_valeur(CfgJ, familles_editoriales, Editoriales),
    findall(relation_individus_k(N, E, I1, I2, Src), member(relation_individus(N, E, I1, I2, Src), CfgJ), RelIndK),
    cfg_typee(CfgJ, perimetre_restreint, boolean, Restreint),
    append([[pivot_k(Pivot), familles_editoriales_k(Editoriales), perimetre_restreint_k(Restreint)], RelIndK], Extra),
    termes_de_k(RessT, LicT, FichiersT, TermesImportes, Trans, Qual, [], KNommes, RStat, RPass, Extra, KSans),
    % --- K4 : compiler, sur ces seuls termes : le chargeur du noyau refait le même calcul sur k.pl, avec le même code (§ 6.3, INV-C3)
    operation(k4_compiler, compiler([config(pivot, Pivot), config(perimetre_restreint, Restreint)|KNommes], KSans, Compile)),
    ordonner_termes_k([KSans, Compile], KTermes0),
    % --- K3 : valider --------------------------------------------------------------------------------------------------------
    findall(IdF-Sha, ( member(config(empreinte_declaree, d(Chemin, Sha)), CfgJ),
                       (   id_declare(FichiersT, Chemin, IdF) -> true
                       ;   throw(error(k_lecture('INV-R2', fichier(Chemin), empreinte_declaree_pour_un_fichier_non_lu), _))
                       ) ),
            Declarees),
    operation(k3_valider, valider(KTermes0, [historique(Historique), declarees(Declarees), diffusion(Diff)], VioTermes)),
    include(est_violation, Annexes, VioImport),
    violations_notees(VioFlux),
    append([VioTermes, VioImport, VioQual, VioFlux, VioHist], Vio0), sort(Vio0, Violations),
    % INV-J1 : un jugement disparu est reporté dans le nouveau k.pl (l'historique ne perd rien)
    reporter_jugements_disparus(Historique, KTermes0, KTermes),
    % --- l'écriture atomique -----------------------------------------------------------------------------------------------
    % diffusion publique non permise (INV-L1) : rien n'est écrit sous le nom final ; les sorties du diagnostic ont le suffixe
    % .rejete, et les violations sont dites sur la sortie d'erreur. (Un historique des jugements incohérent, INV-J1, n'est pas
    % rejeté : le K est écrit avec les jugements disparus reportés, et sa violation primaire le rend non chargeable.)
    (   memberchk(violation('INV-L1', _, _, _), Violations)
    ->  Suffixe = '.rejete',
        forall(( member(violation(R, N, O, De), Violations), R == 'INV-L1' ),
               format(user_error, 'VIOLATION ~w (~w) : ~q : ~q~n', [R, N, O, De]))
    ;   Suffixe = ''
    ),
    operation(k4_ecrire, ecrire_sorties(CfgJ, SortieAbs, KTermes, Annexes, AnomaliesH0, Violations, FichiersT, JugT, Suffixe, InfoH)),
    nombre_de_violations(Violations, P, D, _),
    (   P + D =:= 0 -> Code = 0 ; Code = 1 ).

option_(Opt, Opts, Defaut) :- ( memberchk(Opt, Opts) -> true ; Opt =.. [_, Defaut] ).

est_terme_k(T) :- functor(T, N, A), schema(k, N/A, _).
est_violation(violation(_, _, _, _)).

nombre_de_violations(Vs, P, D, S) :-
    aggregate_all(count, member(violation(_, primaire, _, _), Vs), P),
    aggregate_all(count, ( member(violation(_, N, _, _), Vs), N = derivee(_, _) ), D),
    aggregate_all(count, member(violation(_, signalement, _, _), Vs), S).

reporter_jugements_disparus(Historique, KTermes0, KTermes) :-
    findall(J, ( member(J, Historique), \+ memberchk(J, KTermes0) ), Perdus),
    (   Perdus == [] -> KTermes = KTermes0
    ;   length(Perdus, N), compter(construire_jugements_reportes, N),
        ordonner_termes_k([KTermes0, Perdus], KTermes)
    ).

charger_config(ConfigAbs, DirConfig, CfgJ, JugAbs, JugT) :-
    lire_fichier_k(ConfigAbs, config, CfgT),
    cfg_typee(CfgT, jugements, atom, JugRel),
    % NOYAU_0_4.md, point 13 : la configuration dit si le périmètre de son K nommé est restreint ; aucune valeur par défaut (clé absente : code 2)
    cfg_typee(CfgT, perimetre_restreint, boolean, _),
    % la règle du pivot de DBnary et le sort du rang 2 (docs/PIVOT_SENS_A_SENS.md, § 3 bis et § 4) : refusés dès la
    % configuration, avant les lectures (code 2)
    pivot_rang_2_config(CfgT, _),
    directory_file_path(DirConfig, JugRel, JugAbs),
    lire_fichier_k(JugAbs, jugements, JugT),
    append([config(redaction_chemin, ConfigAbs), config(jugements_chemin, JugAbs)|CfgT], JugT, CfgJ).

% la configuration effective (§ 6.3) : tout ce qui est utilisé et qui n'est pas un jugement (les jugements ont leur empreinte) :
% les ressources, les licences, le K nommé, la règle du statut effectif, les règles de passage, les postulats, les individus,
% les options ; sans les chemins du poste de travail qui n'y changent rien
configuration_effective(CfgJ, Eff) :-
    exclude([T]>>( T = jugement(_, _, _, _, _, _, _, _, _, _) ; T = config(redaction_chemin, _) ; T = config(jugements_chemin, _) ),
            CfgJ, Eff).

%!  empreintes_courantes(+Config, -HConfiguration, -HJugements, -HCode)
%   Les empreintes que le manifeste d'une construction de cette configuration doit porter (le test de bout en bout s'en sert
%   pour savoir si une sortie existante correspond à la configuration et au code courants).
empreintes_courantes(Config, HCfg, HJug, HCode) :-
    absolute_file_name(Config, ConfigAbs), file_directory_name(ConfigAbs, DirConfig),
    charger_config(ConfigAbs, DirConfig, CfgJ, _, JugT),
    configuration_effective(CfgJ, Eff),
    empreinte_terme(Eff, HCfg), empreinte_terme(JugT, HJug), empreinte_code(HCode).

%!  importer_tout(+Cfg, +Interm, -TermesImportes, -Annexes)  K1 : les quatre lecteurs, en flux
importer_tout(CfgJ0, Interm, TermesImportes, Annexes) :-
    % l'extraction par graines de lemmes (`config(graines_fichier, F)`, perimetre_graines.pl) : la sélection de WordNet et de l'AAT est calculée
    % d'abord, puis lue par leurs importeurs (`wordnet_extraction` et `aat_extraction` valent `selection`) ; sans cette option, rien ne change
    (   cfg_option(CfgJ0, graines_fichier, aucun, GF), GF \== aucun
    ->  operation(k1_perimetre_graines, selection_par_graines(CfgJ0, Interm, selection(SelWn, SelAat))),
        CfgJ = [config(selection_wordnet, SelWn), config(selection_aat, SelAat)|CfgJ0]
    ;   CfgJ = CfgJ0
    ),
    operation(k1_wordnet, importer_wordnet(CfgJ, TWn, Concepts)),
    operation(k1_wolf, importer_wolf(CfgJ, Concepts, TWolf)),
    operation(k1_aat, importer_aat(CfgJ, Interm, TAat)),
    % l'ensemble des clés de l'extrait : les clés de recherche de toutes ses entrées (lemmes de WordNet, formes de WOLF,
    % libellés de l'AAT). Il est gardé trié et il est le seul index que gardent les passages sur les ressources entières.
    findall(K, ( member(T, [TWn, TWolf, TAat]), member(E, T), E = entree(_, _, _, _, _, _), cle_de_l_entree(E, K) ), Ks0),
    sort(Ks0, Ks),
    operation(k1_dbnary, importer_dbnary(CfgJ, Ks, Interm, TDb)),
    % l'inventaire se calcule sur les ressources lues en entier (§ 7.1, règle 2) : un passage de plus sur chacune
    operation(k1_wordnet_sens_ouverts, sens_ouverts_wordnet(CfgJ, Ks, Concepts, OWn)),
    operation(k1_wolf_sens_ouverts, sens_ouverts_wolf(CfgJ, Ks, Concepts, OWolf)),
    operation(k1_aat_sens_ouverts, sens_ouverts_aat(CfgJ, Ks, OAat)),
    length(Ks, NKs), compter(construire_cles_de_l_extrait, NKs),
    append([TWn, TWolf, TDb, TAat, OWn, OWolf, OAat], Importes),
    partition(est_terme_k, Importes, TermesImportes, Annexes).

% --- le verrou d'un dossier de sortie ------------------------------------------------------------------------------------
verrouiller(Dossier) :-
    directory_file_path(Dossier, '.verrou', L), directory_file_path(L, pid, FP),
    current_prolog_flag(pid, Moi),
    (   catch(make_directory(L), _, fail)
    ->  ecrire_pid(FP, Moi)
    ;   pid_du_verrou(FP, Pid),
        (   Pid \== inconnu, processus_vivant(Pid), Pid =\= Moi
        ->  throw(error(k_verrou(Dossier, Pid), _))
        ;   % un verrou d'un processus mort : repris, et rapporté (anomalie du manifeste, rapport, sortie d'erreur)
            compter(construire_verrou_perime_repris),
            format(user_error, 'AVERTISSEMENT : verrou perime repris (processus ~w disparu)~n', [Pid]),
            catch(delete_file(FP), _, true), catch(delete_directory(L), _, true),
            (   catch(make_directory(L), _, fail) -> ecrire_pid(FP, Moi)
            ;   throw(error(k_verrou(Dossier, inconnu), _))
            )
        )
    ).
deverrouiller(Dossier) :-
    directory_file_path(Dossier, '.verrou', L), directory_file_path(L, pid, FP),
    catch(delete_file(FP), _, true), catch(delete_directory(L), _, true).
ecrire_pid(F, Pid) :- setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, '~w~n', [Pid]), close(S)).
pid_du_verrou(F, Pid) :-
    (   catch(read_file_to_string(F, Str, []), _, fail), split_string(Str, "\n", " \t", [P0|_]), number_string(Pid0, P0)
    ->  Pid = Pid0 ; Pid = inconnu ).
processus_vivant(Pid) :- format(atom(D), '/proc/~w', [Pid]), exists_directory(D).

% --- le temps et la mémoire de chaque opération ---------------------------------------------------------------------------
operation(Nom, Goal) :-
    garbage_collect,      % la pile propre au départ : le ramasse-miettes automatique ne passe pas toujours avant un dépassement
    (   getenv('OEDIPAMAAS_K_SUIVI', _)
    ->  statistics(globalused, GU0), format(user_error, 'SUIVI debut ~w : pile utile ~D Ko~n', [Nom, GU0 // 1024])
    ;   true
    ),
    statistics(walltime, [W0, _]), statistics(cputime, C0),
    (   call(Goal) -> true ; throw(error(k_lecture('INTERNE', operation(Nom), l_operation_a_echoue), _)) ),
    statistics(walltime, [W1, _]), statistics(cputime, C1),
    W is (W1 - W0) / 1000.0, C is C1 - C0,
    pic_memoire_ko(Pic),
    assertz(perf(Nom, W, C, Pic)),
    % le ramasse-miettes après chaque opération, la pile n'étant PAS rendue (trim_stacks) : la pile globale ne se réduit plus d'elle-même,
    % et rendue, elle devrait redoubler plus tard, quand le tas est grand (voir reserver_pile_globale/0)
    garbage_collect,
    rendre_le_tas,
    (   getenv('OEDIPAMAAS_K_SUIVI', _)      % le suivi de la construction (longue sur les ressources entières), sur la sortie d'erreur
    ->  statistics(globalused, GU), statistics(global, GA), taille_virtuelle_ko(VS),
        format(user_error, 'SUIVI ~w : ~1f s mur, ~1f s cpu, pic ~D Ko, virtuelle ~D Ko, pile utile ~D Ko / ~D Ko~n', [Nom, W, C, Pic, VS, GU // 1024, GA // 1024])
    ;   true
    ).

%!  rendre_le_tas
%   Les atomes morts sont collectés et la mémoire libre du tas rendue au système (trim_heap/0) à la fin de chaque opération : les importations laissent un tas
%   fragmenté, et la borne de la construction est sur la taille VIRTUELLE du processus. Sans effet sur le contenu de K.
rendre_le_tas :-
    garbage_collect_atoms,
    trim_heap.

taille_virtuelle_ko(VS) :-
    catch(( read_file_to_string('/proc/self/status', S, []), split_string(S, "\n", "", Ls),
            member(L, Ls), string_concat("VmSize:", Rest, L), split_string(Rest, " ", " \tkB", Ps), exclude(==(""), Ps, [N|_]),
            number_string(VS, N) ), _, VS = 0), !.
taille_virtuelle_ko(0).

pic_memoire_ko(Pic) :-
    catch(( read_file_to_string('/proc/self/status', S, []), split_string(S, "\n", "", Ls),
            member(L, Ls), string_concat("VmHWM:", Rest, L), split_string(Rest, " ", " \tkB", Ps), exclude(==(""), Ps, [N|_]),
            number_string(Pic, N) ), _, Pic = 0), !.
pic_memoire_ko(0).

% --- les ressources déclarées, leurs fichiers ---------------------------------------------------------------------------------
ressources_licences(Cfg, Ress, Lics) :-
    cfg_termes(Cfg, ressource/6, Ress),
    cfg_termes(Cfg, licence/5, Lics).

% les fichiers lus (par le flux durci, empreinte sur les octets lus) et les deux fichiers de rédaction
registre_fichiers(Cfg, ConfigAbs, JugAbs, Fichiers) :-
    fichiers_lus(Lus),
    forall(( member(fichier_lu(Nom, _, _), Lus), \+ ressource_du_fichier(Cfg, ConfigAbs, JugAbs, Nom, _) ),
           throw(error(k_lecture('INV-R1', fichier(Nom), fichier_sans_ressource_declaree), _))),
    findall(fichier(IdF, Ress, Base, Sha, N),
            ( member(fichier_lu(Nom, Sha, N), Lus), ressource_du_fichier(Cfg, ConfigAbs, JugAbs, Nom, Ress),
              id_fichier(Ress, Nom, IdF), file_base_name(Nom, Base) ),
            Fs0),
    sort(Fs0, Fichiers),
    exiger_non_vide('INV-E1', fichiers_lus, 1).

ressource_du_fichier(_, ConfigAbs, _, Nom, redaction) :- Nom == ConfigAbs, !.
ressource_du_fichier(_, _, JugAbs, Nom, redaction) :- Nom == JugAbs, !.
ressource_du_fichier(Cfg, _, _, Nom, Ress) :-
    member(config(chemins_ressource, r(Ress, Prefixe)), Cfg), sub_atom(Nom, 0, _, _, Prefixe), !.

id_declare(Fichiers, Chemin, IdF) :-
    file_base_name(Chemin, B), member(fichier(IdF, _, B, _, _), Fichiers), !.
id_declare(Fichiers, Chemin, IdF) :-
    member(fichier(IdF, _, Base, _, _), Fichiers), sub_atom(Chemin, _, _, 0, Base), !.

% --- l'historique ------------------------------------------------------------------------------------------------------------
% Le k.pl précédent est relu avec la lecture sûre ; son empreinte est comparée à celle que donne le manifeste précédent
% (F3, F4 de la revue de code) : une troncature sur une frontière de terme efface sinon l'historique sans erreur. Sans manifeste
% précédent, l'historique ne peut pas être comparé : il est accepté, et l'anomalie est rapportée.
historique(Cfg, Dossier, Opts, Jugements, Anomalies, Violations, Info) :-
    historique_(Cfg, Dossier, Opts, Jugements, Anomalies, Vio0, Info),
    % une déclaration « aucun » sans raison, où qu'elle soit dans la configuration, est une violation (§ 6.3 : « avec la raison »)
    (   memberchk(historique(aucun, ''), Cfg)
    ->  Violations = [violation('INV-J1', primaire, configuration, historique_aucun_sans_raison)|Vio0]
    ;   Violations = Vio0 ).

historique_(Cfg, Dossier, Opts, Jugements, Anomalies, Violations, Info) :-
    (   memberchk(config(historique_jugements, F0), Cfg)
    ->  absolute_file_name(F0, Fichier),
        option_(initialiser_historique(Init), Opts, false),
        findall(ancre(NA, EA), member(historique_ancre(NA, EA), Cfg), Ancre),
        historique_chaine(Fichier, Dossier, Init, Ancre, Jugements, Anomalies, Violations, Info)
    ;   member(historique(aucun, Raison), Cfg), Raison \== '', !
    ->  historique_dans_la_sortie(Dossier, Jugements, Anomalies, Violations), Info = dans_la_sortie(Raison)
    ;   % toute configuration déclare son historique, ou déclare qu'elle n'en a pas, avec la raison (§ 6.3) : sinon INV-J1
        historique_dans_la_sortie(Dossier, Jugements, Anomalies, Vio0), Info = dans_la_sortie(non_declare),
        Violations = [violation('INV-J1', primaire, configuration, historique_ni_declare_ni_ecarte)|Vio0]
    ).

% --- l'historique déclaré par la configuration : un fichier hors de la sortie, en ajout seul, avec une chaîne d'empreintes (INV-J1) ---
% Un historique déclaré mais absent est une violation primaire INV-J1 ; il n'est créé que par --initialiser-historique.
historique_chaine(Fichier, Dossier, Init, Ancre, Jugements, Anomalies, Violations, Info) :-
    (   exists_file(Fichier)
    ->  catch(( lire_historique(Fichier, Blocs, V0), manifeste_precedent(Dossier, Man) ), E, ( mettre_de_cote(Dossier), throw(E) )),
        (   V0 == [] -> controler_etat_precedent(Fichier, Blocs, Man, V1, Anomalies) ; V1 = [], Anomalies = [] ),
        controler_ancre(Fichier, Blocs, Ancre, V2),
        append([V0, V1, V2], Violations),
        jugements_de_l_historique(Blocs, Jugements),
        Info = chaine(Fichier, Blocs, existant)
    ;   Init == true
    ->  Blocs = [], Jugements = [], Violations = [],
        Anomalies = [anomalie(construire, historique_initialise, 'le fichier d historique n existait pas : il est cree avec les jugements de cette configuration (--initialiser-historique)')],
        Info = chaine(Fichier, Blocs, a_creer)
    ;   Blocs = [], Jugements = [], Anomalies = [],
        Violations = [violation('INV-J1', primaire, historique(Fichier), historique_declare_absent)],
        Info = chaine(Fichier, Blocs, absent)
    ).

manifeste_precedent(Dossier, Man) :-
    directory_file_path(Dossier, 'manifeste.pl', FM),
    (   exists_file(FM) -> lire_fichier_k(FM, manifeste, Man), retirer_fichier_lu(FM) ; Man = aucun ).

% --- l'historique laissé dans la sortie (configuration sans historique déclaré) ------------------------------------------------------
historique_dans_la_sortie(Dossier, Jugements, Anomalies, Violations) :-
    directory_file_path(Dossier, 'k.pl', FK), directory_file_path(Dossier, 'jugements.pl', FJ),
    directory_file_path(Dossier, 'manifeste.pl', FM),
    (   ( exists_file(FK) ; exists_file(FJ) )
    ->  catch(historique_(FK, FJ, FM, Jugements, Anomalies, Violations), E, ( mettre_de_cote(Dossier), throw(E) ))
    ;   Jugements = [], Anomalies = [], Violations = []
    ).

% L'historique est la réunion des jugements de jugements.pl et de ceux du k.pl précédent. Chacun des deux fichiers est comparé à
% l'empreinte que donne le manifeste précédent : une différence est une violation INV-J1 (§ 6.3). Sans manifeste précédent, ils
% ne peuvent pas être comparés : ils sont acceptés, et l'anomalie est rapportée.
historique_(FK, FJ, FM, Jugements, Anomalies, Violations) :-
    (   exists_file(FM) -> lire_fichier_k(FM, manifeste, Man), retirer_fichier_lu(FM) ; Man = aucun ),
    % jugements.pl : l'historique propre
    (   exists_file(FJ)
    ->  lire_fichier_k(FJ, historique, Jj), fichiers_lus(L1), memberchk(fichier_lu(FJ, ShaJ, _), L1), retirer_fichier_lu(FJ),
        controle_empreinte(Man, 'jugements.pl', ShaJ, VJ, AJ)
    ;   Jj = [], VJ = [], AJ = []
    ),
    % k.pl : lu aussi ; illisible, il est mis de côté si jugements.pl est intact, sinon c'est une erreur (code 2)
    (   exists_file(FK)
    ->  (   catch(( lire_fichier_k(FK, k, Ts), fichiers_lus(L2), memberchk(fichier_lu(FK, ShaK, _), L2) ), Err,
                  ( exists_file(FJ), VJ == [], Err = error(k_lecture(_, _, _), _) -> mettre_de_cote_k(FK), Ts = [], ShaK = aucune ; throw(Err) )),
            retirer_fichier_lu(FK)
        ->  true ; true ),
        (   ShaK == aucune
        ->  Jk = [], VK = [], AK = [anomalie(construire, k_pl_precedent_illisible_mis_de_cote, 'l historique est celui de jugements.pl')]
        ;   include([T]>>( T = jugement(_, _, _, _, _, _, _, _, _, _) ), Ts, Jk),
            controle_empreinte(Man, 'k.pl', ShaK, VK, AK)
        )
    ;   Jk = [], VK = [], AK = []
    ),
    (   exists_file(FK), \+ exists_file(FJ)
    ->  AM = [anomalie(construire, historique_dans_k_pl_seulement, 'pas de jugements.pl : migration de l historique vers jugements.pl')]
    ;   AM = []
    ),
    append(Jj, Jk, J0), list_to_set(J0, Jugements),
    append([AJ, AK, AM], Anomalies), append(VJ, VK, Violations).

mettre_de_cote_k(FK) :- atom_concat(FK, '.refuse', R), rename_file(FK, R).

% l'empreinte lue d'un fichier de l'historique contre celle du manifeste précédent
controle_empreinte(aucun, Nom, _, [], [anomalie(construire, historique_sans_manifeste, Detail)]) :- !,
    format(atom(Detail), '~w precedent present sans manifeste : historique non verifie', [Nom]).
controle_empreinte(Man, Nom, Sha, Violations, Anomalies) :-
    (   memberchk(sortie(Nom, ShaM, _), Man)
    ->  (   Sha == ShaM -> Violations = []
        ;   Violations = [violation('INV-J1', primaire, historique(Nom), empreinte_differente_de_celle_du_manifeste(ShaM, Sha))]
        ),
        Anomalies = []
    ;   Nom == 'jugements.pl'
    ->  Violations = [], Anomalies = [anomalie(construire, historique_sans_empreinte_au_manifeste, 'jugements.pl precedent absent du manifeste precedent')]
    ;   Violations = [violation('INV-J1', primaire, historique(Nom), manifeste_precedent_sans_empreinte)], Anomalies = []
    ).

% une sortie précédente que la lecture sûre refuse ne reste pas sous son nom final : elle est mise de côté (.refuse), avec
% son manifeste, pour examen ; la construction s'arrête (code 2)
mettre_de_cote(Dossier) :-
    forall(member(N, ['k.pl', 'manifeste.pl', 'violations.pl', 'jugements.pl']),
           (   directory_file_path(Dossier, N, F), exists_file(F)
           ->  atom_concat(F, '.refuse', R), rename_file(F, R)
           ;   true )).

% --- l'assemblage -------------------------------------------------------------------------------------------------------------
% les termes qui s'unifient au motif, dans l'ordre (include/3 avec une lambda yall copie la lambda à chaque terme : sur quelques
% millions de termes, c'est le coût dominant de l'assemblage)
a_le_foncteur(F/A, T) :- functor(T, F, A).
est_relation_concept_ou_sens_ouvert(T) :-
    (   a_le_foncteur(relation/6, T) ; a_le_foncteur(concept/5, T) ; a_le_foncteur(sens_ouvert_k/6, T) ), !.

termes_de_k(RessT, LicT, FichiersT, Importes, Trans, Qual, Compile, KNommes, RStat, RPass, Extra, KTermes) :-
    % de ce que les importeurs ont lu, seuls les relations, les concepts et les sens ouverts (les entrées sont celles que le
    % transformer a marquées, dans Trans) ; de Trans et de Qual, tout ; puis l'ordre d'écriture
    include(est_relation_concept_ou_sens_ouvert, Importes, DesImporteurs),
    ordonner_termes_k([RessT, LicT, FichiersT, DesImporteurs, Trans, Qual, Compile, KNommes, RStat, RPass, Extra], KTermes).
% --- les sorties ----------------------------------------------------------------------------------------------------------------
ecrire_sorties(Cfg, Dossier, KTermes, Annexes, AnomaliesH, Violations, Fichiers, JugT, Suffixe, InfoH) :-
    nom_sortie('k.pl', Suffixe, NK), nom_sortie('violations.pl', Suffixe, NV), nom_sortie('manifeste.pl', Suffixe, NM),
    include(a_le_foncteur(jugement/10), KTermes, JugAll),
    ecrire_atomique(Dossier, NK, k, KTermes),
    ecrire_atomique(Dossier, NV, violations, Violations),
    directory_file_path(Dossier, NK, KPl), empreinte_fichier(KPl, ShaK), size_file(KPl, OctK),
    directory_file_path(Dossier, NV, VPl), empreinte_fichier(VPl, ShaV), size_file(VPl, OctV),
    % l'historique des jugements : hors de la sortie s'il est déclaré (ajout seul, chaîne d'empreintes), sinon jugements.pl dans la sortie
    historique_apres(InfoH, Dossier, Suffixe, JugAll, Violations, Cfg, Hist, AnomaliesHA),
    append(AnomaliesH, AnomaliesHA, AnomaliesH1),
    nombre_de_violations(Violations, P, D, S),
    manifeste(Cfg, KTermes, Annexes, AnomaliesH1, Fichiers, JugT, Violations, sortie_k(ShaK, OctK), sortie_v(ShaV, OctV), Hist, v(P, D, S), Manifeste),
    ecrire_atomique(Dossier, NM, manifeste, Manifeste),
    rapport(Dossier, Suffixe, Cfg, KTermes, Annexes, AnomaliesH1, Violations, Manifeste).

% historique_apres(+Info, +Dossier, +Suffixe, +JugementsDeK, +Violations, +Cfg, -TermesDuManifeste, -Anomalies)
historique_apres(dans_la_sortie(Raison), Dossier, Suffixe, JugAll, _, _, [historique_aucun(Raison), sortie('jugements.pl', ShaJ, OctJ)], []) :-
    Raison \== non_declare, !,
    nom_sortie('jugements.pl', Suffixe, NJ),
    ecrire_atomique(Dossier, NJ, historique, JugAll),
    directory_file_path(Dossier, NJ, JPl), empreinte_fichier(JPl, ShaJ), size_file(JPl, OctJ).
historique_apres(dans_la_sortie(non_declare), Dossier, Suffixe, JugAll, _, _, [sortie('jugements.pl', ShaJ, OctJ)], []) :- !,
    nom_sortie('jugements.pl', Suffixe, NJ),
    ecrire_atomique(Dossier, NJ, historique, JugAll),
    directory_file_path(Dossier, NJ, JPl), empreinte_fichier(JPl, ShaJ), size_file(JPl, OctJ).
historique_apres(chaine(Fichier, Blocs, Etat), _, Suffixe, JugAll, Violations, Cfg, [historique(Fichier, H, N)], An) :-
    % la chaîne n'est prolongée que si l'historique lu est sain, qu'aucune violation INV-J1 n'existe et que la sortie n'est pas rejetée
    (   Suffixe == '', \+ verifier_actif, \+ memberchk(violation('INV-J1', _, _, _), Violations), Etat \== absent
    ->  jugements_de_l_historique(Blocs, Anciens),
        findall(J, ( member(J, JugAll), J = jugement(Id, _, _, _, _, _, _, _, _, _),
                     \+ ( member(A, Anciens), A = jugement(Id, _, _, _, _, _, _, _, _, _) ) ),
                Nouveaux),
        (   Etat == a_creer
        ->  creer_l_historique(Fichier, JugAll), empreinte_ajout(origine, JugAll, H1), Blocs1 = [ajout(1, origine, JugAll, H1)],
            length(JugAll, NJ), compter(construire_jugements_ajoutes_a_l_historique, NJ)
        ;   ajouter_a_l_historique(Fichier, Blocs, Nouveaux),
            etat_de_l_historique(Blocs, Prec, N0),
            (   Nouveaux == [] -> Blocs1 = Blocs
            ;   N1 is N0 + 1, empreinte_ajout(Prec, Nouveaux, H1), append(Blocs, [ajout(N1, Prec, Nouveaux, H1)], Blocs1),
                length(Nouveaux, NN), compter(construire_jugements_ajoutes_a_l_historique, NN)
            )
        ),
        etat_de_l_historique(Blocs1, H, N), anomalie_ancre(Cfg, N, H, An)
    ;   etat_de_l_historique(Blocs, H, N),
        An = [anomalie(construire, historique_non_prolonge, 'une violation INV-J1, une sortie rejetee ou un historique absent : la chaine n est pas prolongee')]
    ).

% la tête de la chaîne après cette construction ; si elle n'est pas l'ancre de la configuration, la construction la rapporte, pour
% qu'un commit la reporte dans `historique_ancre/2` (§ 6.3)
anomalie_ancre(Cfg, N, H, An) :-
    (   memberchk(historique_ancre(N, H), Cfg) -> An = []
    ;   format(atom(D), 'historique_ancre(~w, ~q) : la tete de la chaine, a reporter dans la configuration', [N, H]),
        format(user_error, 'ANCRE A METTRE A JOUR : historique_ancre(~w, ~q).~n', [N, H]),
        An = [anomalie(construire, historique_ancre_a_reporter, D)]
    ).

nom_sortie(Nom, Suffixe, N) :- atom_concat(Nom, Suffixe, N).

manifeste(Cfg, KTermes, Annexes, AnomaliesH, Fichiers, JugT, Violations, sortie_k(ShaK, OctK), sortie_v(ShaV, OctV), TermesH, v(P, D, S), Manifeste) :-
    version_specification(VS), version_constructeur(VC),
    cfg_termes(Cfg, k_nomme/6, KNommes), KNommes = [k_nomme(_, _, _, _, _, Mode)|_],
    include([T]>>( T = ressource(_, _, _, _, _, _) ), KTermes, Ress),
    include([T]>>( T = licence(_, _, _, _, _) ), KTermes, Lics),
    include([T]>>( T = regle_statut(_, _, _) ), KTermes, RStat),
    include([T]>>( T = regle_passage(_, _, _, _, _, _, _) ; T = regle_exhaustivite(_, _, _, _, _, _, _) ), KTermes, RPass),
    findall(index(N, V, Sh, L), member(index(N, V, Sh, L), Annexes), Index),
    findall(hors_extraction(R, M, Ra, N), member(hors_extraction(R, M, Ra, N), Annexes), Hors),
    findall(anomalie(R, N, De), member(anomalie(R, N, De), Annexes), An0),
    anomalies_du_compilateur(AnC),
    % un K qui repose sur des jugements de relecteurs d'essai ne sert qu'aux tests : l'usage est dit, et rapporté comme avertissement
    (   member(jugement(_, _, _, Src0, _, _, _, _, _, _), JugT), source_d_essai(Src0)
    ->  AnU = [anomalie(construire, usage, tests)] ; AnU = [] ),
    append([An0, AnomaliesH, AnC, AnU], An),
    findall(obligation(R, Ob), ( member(licence(R, _, At, Pa, _), Lics), ( At == oui, Ob = attribution ; Pa == oui, Ob = partage_a_l_identique ) ), Obl),
    comptes(Cs), findall(comptes(K, N), ( member(C-N, Cs), format(atom(K), '~q', [C]) ), CsT),
    configuration_effective(Cfg, Eff),
    empreinte_terme(Eff, HCfg),
    empreinte_terme(JugT, HJug),
    empreinte_code(HCode),
    regle_pivot_config(Cfg, ReglePivot),
    pivot_rang_2_config(Cfg, Rang2),
    (   member(jugement(_, _, _, Src, _, _, _, _, _, _), JugT), source_d_essai(Src) -> Usage = tests ; Usage = normal ),
    signalements_par_regle(Violations, Sig),
    append([[version_specification(VS), version_constructeur(VC), mode(Mode), usage(Usage)], KNommes, Ress, Lics, Fichiers,
            Index, RStat, RPass,
            [regle_pivot_dbnary(ReglePivot), pivot_rang_2(Rang2),
             empreinte_jugements(HJug), empreinte_configuration(HCfg), empreinte_code(HCode),
             sortie('k.pl', ShaK, OctK), sortie('violations.pl', ShaV, OctV)],
            TermesH,
            [violations(P, D, S)],
            Sig, CsT, Hors, An, Obl],
           Avant),
    empreinte_terme(Avant, HK),
    append(Avant, [empreinte_k(HK)], Manifeste).

% le compte des signalements par règle : INV-N1, N2, N3 : leur nombre ; INV-ID3 : les occurrences au-delà de la première
signalements_par_regle(Violations, Sig) :-
    findall(R, member(violation(R, signalement, _, _), Violations), Rs0), sort(Rs0, Rs),
    findall(signalement(R, N),
            ( member(R, Rs),
              (   R == 'INV-ID3'
              ->  findall(X, ( member(violation(R, signalement, _, doublons(X)), Violations) ), Xs), sum_list(Xs, N)
              ;   aggregate_all(count, member(violation(R, signalement, _, _), Violations), N)
              ) ),
            Sig).

% les avertissements du compilateur : une règle de passage attestée qui ne s'applique à aucune relation est rapportée
anomalies_du_compilateur(An) :-
    findall(anomalie(construire, verrou_perime_repris, 'le verrou d un processus qui n existe plus a ete repris'),
            ( compte(construire_verrou_perime_repris, NV), NV > 0 ), AnV),
    findall(anomalie(compiler, regle_de_passage_sans_application, Detail),
            ( compte(compiler_regle_sans_application, N), N > 0,
              format(atom(Detail), 'une regle de passage attestee ne s applique a aucune relation (~w)', [N]) ),
            AnR),
    append(AnV, AnR, An).

empreinte_code(H) :- code_dir(D), empreinte_code_dir(D, H).
code_dir(D) :- source_file(construire:main, F), file_directory_name(F, D).
% le code du constructeur, la clé historique du noyau qu'il emploie (noms_propres.pl) et la liste des langues traitées (protocole.pl)
empreinte_code_dir(D, H) :-
    directory_files(D, Fs0), include([F]>>file_name_extension(_, pl, F), Fs0, Fs1), msort(Fs1, Fs),
    findall(F-Sha, ( member(F, Fs), directory_file_path(D, F, P), empreinte_fichier(P, Sha) ), Ps0),
    directory_file_path(D, '../socle/noms_propres.pl', NP), empreinte_fichier(NP, ShaNP),
    directory_file_path(D, '../socle/protocole.pl', Pr), empreinte_fichier(Pr, ShaPr),
    append(Ps0, ['socle/noms_propres.pl'-ShaNP, 'socle/protocole.pl'-ShaPr], Ps),
    empreinte_terme(Ps, H).

% --- le rapport ---------------------------------------------------------------------------------------------------------------------
rapport(Dossier, Suffixe, Cfg, KTermes, Annexes, AnomaliesH, Violations, Manifeste) :-
    nom_sortie('rapport.txt', Suffixe, NR),
    directory_file_path(Dossier, NR, Final), atom_concat(Final, '.tmp', Tmp),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]),
                       ecrire_rapport(S, Cfg, KTermes, Annexes, AnomaliesH, Violations, Manifeste),
                       close(S)),
    rename_file(Tmp, Final).

ecrire_rapport(S, Cfg, KTermes, Annexes, AnomaliesH, Violations, Manifeste) :-
    memberchk(empreinte_k(HK), Manifeste),
    version_specification(VS), version_constructeur(VC),
    format(S, 'Rapport de construction de K (spécification ~w ; ~w)~n~n', [VS, VC]),
    format(S, 'Empreinte de K : ~w~n', [HK]),
    (   memberchk(mode(M), Manifeste)
    ->  format(S, 'Mode : ~w (NOYAU_0_4.md, § 1.4 ; attestees_seules : seuls les faits certains ; un (langue, catégorie, clé) dont un sens n est pas certain est retenu et ne garde que ses sens certains (point 10) ; complet : toutes les relations non rejetées, avec leur fondement, et les sens ouverts ouvert(Id))~n', [M])
    ;   true ),
    (   memberchk(usage(U), Manifeste)
    ->  format(S, 'Usage : ~w~n', [U]),
        ( U == tests -> format(S, '  (un jugement vient d un relecteur d essai : ce K ne sert qu aux tests)~n', []) ; true )
    ;   true ),
    ( memberchk(config(nom_de_la_configuration, N0), Cfg) -> format(S, 'Configuration : ~w~n', [N0]) ; true ),
    (   memberchk(perimetre_restreint_k(Rs), KTermes)
    ->  findall(LP, member(lexique_partiel_k(LP), KTermes), LPs),
        format(S, 'Périmètre restreint : ~w ; lexique partiel (NOYAU_0_4.md, point 13 : un mot sans sens/4 peut avoir des sens hors du périmètre), langues traitées déclarées : ~w~n', [Rs, LPs])
    ;   true ),
    format(S, '~nComptes des termes de K~n', []),
    findall(F/A-N, ( member(T, KTermes), functor(T, F, A) ), Fs0), msort(Fs0, Fs), pairs_keys_values_comptes(Fs, Cs),
    forall(member(F/A-N, Cs), format(S, '  ~w/~w : ~d~n', [F, A, N])),
    format(S, '~nComptes de la construction~n', []),
    forall(member(comptes(K, N), Manifeste), format(S, '  ~w : ~w~n', [K, N])),
    compte(compiler_mots_retenus, Retenus), compte(compiler_e1_langue_cle_liberes, Liberes), compte(compiler_sens_ouverts_visibles, OuvVis),
    aggregate_all(count, member(cle_ambigue_k(_, _, _), KTermes), NAmbigues),
    aggregate_all(count, ( member(cle_ambigue_k(_, _, Cau), KTermes), memberchk(lemme(_), Cau) ), NAmbiguesLemme),
    format(S, '~nInventaires de sens (NOYAU_0_4.md, E1 : par langue)~n', []),
    format(S, '  (langue, clé) retenus (mode attestees_seules ; inventaire de sens non attesté ; seuls les sens certains restent visibles) : ~d~n', [Retenus]),
    forall(( member(L1, [en, fr]), compte(compiler_mots_retenus_langue(L1), NRL) ), format(S, '    langue ~w : ~d retenus~n', [L1, NRL])),
    format(S, '  (langue, clé) libérés par E1 (inventaire tout certain dans sa langue, non certain dans une autre de la même clé) : ~d~n', [Liberes]),
    forall(( member(L1, [en, fr]), compte(compiler_e1_liberes(L1), NLL) ), format(S, '    langue ~w : ~d libérés~n', [L1, NLL])),
    compte(compiler_sens_ouverts, SensOuverts), compte(compiler_postulats_retenus, PostRet),
    format(S, '  sens ouverts, non attestés (hors de l extrait, ou entrées et sens de DBnary sans lexicalisation non rejetée) : ~d (visibles : ~d)~n', [SensOuverts, OuvVis]),
    format(S, '  postulats retenus avec une clé retenue : ~d~n', [PostRet]),
    compte(compiler_exhaustifs, NExh), compte(compiler_exhaustivites_non_conformes, NExhNC),
    format(S, '  exhaustifs compilés : ~d (déclarations non conformes à l inventaire, INV-X2 : ~d)~n', [NExh, NExhNC]),
    compte(compiler_exhaustifs_designation, NExhD), compte(compiler_exhaustivites_designation_non_conformes, NExhDNC),
    format(S, '  exhaustifs de désignation compilés (source déclarée seulement, NOYAU_0_4.md, § 6) : ~d (déclarations non conformes à Dom(L, Cle), INV-X2 : ~d)~n', [NExhD, NExhDNC]),
    findall(Fo, member(fondement_k(_, Fo), KTermes), Fos),
    forall(member(Cl, [attestee, postulat, connaissance_non_attestee, connaissance_contestee]),
           ( aggregate_all(count, ( member(Fo, Fos), fondement_classe(Fo, Cl) ), NFo), format(S, '  fondements ~w : ~d~n', [Cl, NFo]) )),
    (   findall(L1-Ck, member(lexicalisation_k(_, _, Ck, _, L1, _, _), KTermes), Ls1), sort(Ls1, Ls), length(Ls, NV)
    ->  format(S, '  (langue, clé) visibles du noyau : ~d~n', [NV])
    ;   true ),
    format(S, '  clés ambiguës, rapport seulement (NOYAU_0_4.md, § 6 : plus aucun alias ni distinction n est filtré par elles) : ~d (dont ~d aussi lemme d une ressource importée)~n',
           [NAmbigues, NAmbiguesLemme]),
    (   memberchk(historique(HF, HE, HN), Manifeste)
    ->  compte(construire_jugements_ajoutes_a_l_historique, JA),
        format(S, '~nHistorique des jugements (INV-J1, hors de la sortie)~n  fichier : ~w~n  état : ~w (~d ajouts de blocs) ; jugements ajoutés par cette construction : ~d~n', [HF, HE, HN, JA])
    ;   true ),
    format(S, '~nHors de l extraction (nœuds anonymes, § 6.3)~n', []),
    forall(member(hors_extraction(R, Mo, Ra, N), Manifeste), format(S, '  ~w : ~w : ~d~n    raison : ~w~n', [R, Mo, N, Ra])),
    format(S, '~nAnomalies et avertissements, rapportés et gardés tels quels~n', []),
    forall(( member(anomalie(R, Na, D), Manifeste) ), format(S, '  ~w : ~w : ~w~n', [R, Na, D])),
    forall(( member(anomalie(R, Na, D), Annexes) ; member(anomalie(R, Na, D), AnomaliesH) ),
           ( memberchk(anomalie(R, Na, D), Manifeste) -> true ; format(S, '  ~w : ~w : ~w~n', [R, Na, D]) )),
    format(S, '~nLimite déclarée : pour l archive zip (AAT), l empreinte d un membre est celle de ses octets décompressés tels que lus ; celle de l archive est calculée à part, avant puis après toutes les lectures, et comparée.~n', []),
    format(S, '~nTemps et mémoire par opération (pic de mémoire résidente cumulé du processus, en Ko)~n', []),
    forall(perf(Nom, W, C, P), format(S, '  ~w : ~2f s réel, ~2f s CPU, pic ~d Ko~n', [Nom, W, C, P])),
    nombre_de_violations(Violations, NP, ND, NS),
    format(S, '~nViolations primaires : ~d ; dérivées : ~d~n', [NP, ND]),
    format(S, 'Signalements de données (INV-N1, N2, N3, ID3 : toujours rapportés, ne donnent pas le code 1) : ~d~n', [NS]),
    findall(Re-Na, member(violation(Re, Na, _, _), Violations), Pv0), pairs_regles(Pv0, Pv),
    forall(member(Re-(Pr/De/Si), Pv), format(S, '  ~w : ~d primaires, ~d dérivées, ~d signalements~n', [Re, Pr, De, Si])),
    format(S, '~nLe détail de chaque violation est dans violations.pl.~n', []).

fondement_classe(attestee(_), attestee).
fondement_classe(postulat(_, _), postulat).
fondement_classe(hypothese(N, _, _), N).

pairs_keys_values_comptes(Fs, Cs) :- msort(Fs, Ss), group_pairs_by_key_(Ss, Cs).
group_pairs_by_key_([], []).
group_pairs_by_key_([K-_|T], [K-N|R]) :- take_same(K, T, 1, N, T1), group_pairs_by_key_(T1, R).
take_same(K, [K1-_|T], N0, N, R) :- K1 == K, !, N1 is N0 + 1, take_same(K, T, N1, N, R).
take_same(_, T, N, N, T).

pairs_regles(Ps0, Ps) :-
    findall(R, member(R-_, Ps0), Rs0), sort(Rs0, Rs),
    findall(R-(Pr/De/Si), ( member(R, Rs), aggregate_all(count, member(R-primaire, Ps0), Pr),
                            aggregate_all(count, ( member(R-N, Ps0), N = derivee(_, _) ), De),
                            aggregate_all(count, member(R-signalement, Ps0), Si) ), Ps).
