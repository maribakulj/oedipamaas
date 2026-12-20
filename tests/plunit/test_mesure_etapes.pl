/*  La mesure facultative du coût par étape (oedipamaas/socle/mesure_etapes.pl ; docs/MESURE_ETAPES.md ; § 4.8 du protocole du banc
    comparatif). Les attendus viennent de la spécification, jamais de la sortie du moteur :
      1. une enveloppe appelle le but tel quel (mêmes solutions dans le même ordre, même échec, même exception), cumule son temps
         processeur et ses inférences, ne compte qu'une fois une étape qui s'appelle elle-même ;
      2. l'option : absente, aucune enveloppe n'est posée ; active, les enveloppes du lot, puis celles des étapes (onze, aucune
         introuvable avec le noyau chargé) ; désactivée, il n'en reste aucune ;
      3. les lectures du système (mémoire, CPU des processus enfants) ;
      4. NON-INTERFÉRENCE, de bout en bout (base, K et UDPipe ; sauté sinon) : sur quatorze documents (douze textes courts, un titre
         seul, un texte vide), la commande avec et sans OEDIPAMAAS_MESURE_ETAPES écrit les mêmes lignes (ensemble des codes, statuts,
         preuves, versions, comptes), à leurs champs couts_ms près (des temps de mur), et le texte de chaque ligne est le même
         octet pour octet une fois ce champ retiré ; sans l'option, aucun fichier de mesure ; avec elle, un enregistrement par
         document, des comptes d'appels fixés par la structure du chemin (lecteur 1, noyau 2, indexation 2, raisonnement 2, sélection 4) ;
      4b. NON-INTERFÉRENCE sur les documents INTERROMPUS et les autres chemins (même condition de données) : un document interrompu par le
         délai (delai_ms 1 : lecture, compilation) ou par le budget (1, 2 et 3 appuis, avec diagnostic : les preuves trouvées avant
         l'interruption sont vérifiées sous l'enveloppe), puis le raisonneur historique-t1t2 (en lot et en mode --texte, où les mesures
         vont sur la sortie d'erreur) : mêmes lignes hors couts_ms, et le temps jusqu'à l'interruption est compté (appels de l'étape
         interrompue) ;
      5. avec OEDIPAMAAS_CODE_ORIGINE (un dossier du dépôt tel qu'avant l'instrumentation, par exemple un `git archive` de main) : la sortie
         sans option est celle du code d'origine (mêmes lignes, versions.regles comprise).
    Données du test de bout en bout : OEDIPAMAAS_BASE (un dossier de base complet : iconclass.qlf, wordnet.qlf, ressources.qlf,
    requetes_index.pl), OEDIPAMAAS_K (le dossier d'un K compilé), OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES ; OEDIPAMAAS_INDEX_PERIME est
    transmise telle quelle à la commande. Le coût est de l'ordre de dix minutes (trois lots, chacun chargeant K).  */
:- use_module('../../oedipamaas/socle/mesure_etapes').
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(library(plunit)).
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).
:- use_module(library(yall)).
:- use_module(library(time)).
:- encoding(utf8).

:- prolog_load_context(directory, D), directory_file_path(D, '../../oedipamaas/socle/commande.pl', C0),
   absolute_file_name(C0, C), asserta(commande_pl(C)).
:- dynamic commande_pl/1.

% --- 1. les enveloppes d'étape -------------------------------------------------------------------------------------------------

:- dynamic cible_me:choix/1.
cible_me:choix(1).  cible_me:choix(2).  cible_me:choix(3).
cible_me:rien(_) :- fail.
cible_me:choix_puis_echec(1).
cible_me:choix_puis_echec(2).
cible_me:choix_puis_echec(_) :- fail.      % un point de choix reste après la dernière solution, qui échoue à la reprise
cible_me:sans_fin :- between(1, inf, _), fail.
cible_me:boucle(0) :- !.
cible_me:boucle(N) :- N1 is N - 1, cible_me:boucle(N1).
cible_me:lent(N) :- cible_me:boucle(N).
cible_me:bombe(_) :- throw(erreur_de_test).
cible_me:occupe(N, S) :- numlist(1, N, L), sum_list(L, S).
cible_me:imbrique(N, S) :- cible_me:occupe(N, S0), S is S0 + 1.

:- dynamic posee/2.
% pose une enveloppe d'étape sur un prédicat de cible_me (nom unique), la retire à la fin
enveloppe_de_test(Etape, Tete) :-
    functor(Tete, F, A), format(atom(Nom), "te_~w_~w", [Etape, F]),
    wrap_predicate(cible_me:Tete, Nom, W, mesure_etapes:etape(Etape, W)),
    assertz(posee(Nom, F/A)).
retirer_enveloppes :- forall(retract(posee(Nom, PI)), unwrap_predicate(cible_me:PI, Nom)).

cumul_de(Etape, e(C, I, M, A, P)) :-
    mesure_etapes:cle_etape(Etape, K), nb_getval(me_acc, Acc), arg(K, Acc, e(C, I, M, A, P)).

:- begin_tests(enveloppes_d_etape, [setup(mesure_etapes:remettre_cumul), cleanup(retirer_enveloppes)]).

test(non_deterministe_memes_solutions_meme_ordre) :-
    findall(X, cible_me:choix(X), Avant),
    enveloppe_de_test(noyau, choix(_)),
    findall(X, cible_me:choix(X), Apres),
    retirer_enveloppes,
    assertion(Avant == [1, 2, 3]), assertion(Apres == Avant).

test(echec_conserve_et_compte) :-
    mesure_etapes:remettre_cumul,
    \+ cible_me:rien(a),
    enveloppe_de_test(noyau, rien(_)),
    \+ cible_me:rien(a),
    retirer_enveloppes,
    cumul_de(noyau, e(_, _, _, Appels, Prof)),
    assertion(Appels == 1), assertion(Prof == 0).

test(exception_conservee_et_comptee) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(lecteur, bombe(_)),
    catch(cible_me:bombe(a), E, true),
    retirer_enveloppes,
    assertion(E == erreur_de_test),
    cumul_de(lecteur, e(_, _, _, Appels, Prof)),
    assertion(Appels == 1),                       % l'exception est comptée
    assertion(Prof == 0).                         % et la profondeur est revenue à zéro

test(deterministe_cumule_cpu_inferences_et_appels) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(raisonnement, occupe(_, _)),
    cible_me:occupe(300000, S),
    cible_me:occupe(300000, S),
    retirer_enveloppes,
    assertion(S =:= 300000 * 300001 // 2),
    cumul_de(raisonnement, e(Cpu, Inf, Mur, Appels, Prof)),
    assertion(Appels == 2), assertion(Prof == 0),
    assertion(Cpu > 0.0), assertion(Mur > 0.0),
    assertion(Inf >= 2 * 300000 * 0.9),          % numlist/3 et sum_list/2 : au moins une inférence par élément
    % les autres étapes n'ont rien reçu
    forall(member(Autre, [lecteur, noyau, selection, indexation, verification, ecriture]),
           ( cumul_de(Autre, e(C2, I2, _, A2, _)), assertion(A2 == 0), assertion(C2 =:= 0.0), assertion(I2 =:= 0) )).

test(etape_imbriquee_comptee_une_fois) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(noyau, occupe(_, _)),
    enveloppe_de_test(noyau, imbrique(_, _)),
    cible_me:imbrique(100000, _),
    retirer_enveloppes,
    cumul_de(noyau, e(_, Inf, _, Appels, Prof)),
    assertion(Appels == 1),                      % seul l'appel le plus extérieur
    assertion(Prof == 0),
    assertion(Inf >= 100000).

% R1 de la revue : la profondeur revient TOUJOURS à 0 (un but qui échoue après une dernière solution laissant un point de choix,
% une coupure, une exception de la suite, une alarme), et rien n'est perdu ensuite : l'appel suivant est compté
test(point_de_choix_ouvert_puis_echec_profondeur_revenue) :-
    mesure_etapes:remettre_cumul,
    findall(X, cible_me:choix_puis_echec(X), Avant),
    enveloppe_de_test(noyau, choix_puis_echec(_)),
    findall(X, cible_me:choix_puis_echec(X), Apres),
    cumul_de(noyau, e(_, _, _, A1, P1)),
    assertion(Avant == [1, 2]), assertion(Apres == Avant),
    assertion(P1 == 0),
    assertion(A1 == 3),                          % deux sorties, puis l'échec de la reprise
    once(cible_me:choix_puis_echec(_)),          % l'appel suivant est chronométré et compté
    cumul_de(noyau, e(_, _, _, A2, P2)),
    retirer_enveloppes,
    assertion(P2 == 0), assertion(A2 == 4).

test(coupure_avec_point_de_choix_ouvert_profondeur_revenue) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(noyau, choix(_)),
    once(cible_me:choix(_)),
    retirer_enveloppes,
    cumul_de(noyau, e(_, _, _, A, P)),
    assertion(P == 0), assertion(A == 1).

test(exception_de_la_suite_apres_sortie_non_deterministe_profondeur_revenue) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(noyau, choix(_)),
    catch(( cible_me:choix(_), throw(de_la_suite) ), E, true),
    retirer_enveloppes,
    cumul_de(noyau, e(_, _, _, A, P)),
    assertion(E == de_la_suite), assertion(P == 0), assertion(A == 1).

test(alarme_dans_une_etape_profondeur_revenue_et_temps_compte) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(lecteur, sans_fin),
    catch(call_with_time_limit(0.05, cible_me:sans_fin), E, true),
    retirer_enveloppes,
    assertion(E == time_limit_exceeded),
    cumul_de(lecteur, e(Cpu, _, Mur, A, P)),
    assertion(P == 0), assertion(A == 1),
    assertion(Cpu > 0.0), assertion(Mur >= 0.04).

% des alarmes à des instants variés (avant l'entrée, entre l'entrée et le but, à la sortie) : la profondeur revient à 0 chaque fois
test(alarmes_en_rafale_profondeur_revenue) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(lecteur, lent(_)),
    findall(R, ( between(1, 300, I), T is 0.00002 * I,
                 catch(call_with_time_limit(T, rafale), time_limit_exceeded, R = interrompu),
                 ( var(R) -> R = termine ; true ) ), Issues),
    retirer_enveloppes,
    cumul_de(lecteur, e(_, _, _, _, P)),
    assertion(P == 0),
    assertion(memberchk(interrompu, Issues)),    % le contrôle porte sur des interruptions réelles
    assertion(memberchk(termine, Issues)).

rafale :- between(1, 200, _), cible_me:lent(50), fail.
rafale.

test(etapes_distinctes_sont_des_termes_distincts) :-
    mesure_etapes:remettre_cumul,
    enveloppe_de_test(lecteur, occupe(_, _)),
    cible_me:occupe(1000, _),
    retirer_enveloppes,
    cumul_de(lecteur, e(_, _, _, 1, _)),
    cumul_de(noyau, e(_, _, _, 0, _)),
    cumul_de(selection, e(_, _, _, 0, _)).

:- end_tests(enveloppes_d_etape).

% --- 2. l'option et ses enveloppes -----------------------------------------------------------------------------------------------

noms_me(Noms) :-
    findall(N, ( member(M:H, [ oedipamaas:lancer(_, _, _, _), oedipamaas:charger_chemin(_, _), oedipamaas:choisir_k(_, _),
                               udpipe:analyser_lot(_, _, _, _), oedipamaas:une_ligne(_, _, _, _, _),
                               oedipamaas:lire_la_figure(_, _, _, _, _), codage:coder(_, _, _, _, _),
                               oedipamaas:ecrire_ligne(_, _), sortie_noyau:codes_vers_json(_, _, _, _, _) ] ),
                   current_predicate_wrapper(M:H, N, _, _), ( sub_atom(N, 0, _, _, mesure_etapes_) ; sub_atom(N, 0, _, _, me_) ) ),
            Noms).

:- begin_tests(option, [cleanup(mesure_etapes:desactiver)]).

test(sans_option_aucune_enveloppe) :-
    noms_me(Noms), assertion(Noms == []).

test(demandee_selon_la_variable_d_environnement) :-
    unsetenv('OEDIPAMAAS_MESURE_ETAPES'),
    assertion(\+ demandee),
    forall(member(V, ['', '0', non, false]), ( setenv('OEDIPAMAAS_MESURE_ETAPES', V), assertion(\+ demandee) )),
    forall(member(V, ['1', oui, true, '/tmp/x.jsonl']), ( setenv('OEDIPAMAAS_MESURE_ETAPES', V), assertion(demandee) )),
    unsetenv('OEDIPAMAAS_MESURE_ETAPES').

test(valeurs_reconnues_de_l_option) :-
    forall(member(V, ['1', oui, yes, true, 'TRUE', 'Yes', on, vrai, y, ' true ']),
           ( mesure_etapes:valeur_option(V, S), assertion(S == sans_chemin) )),
    forall(member(V, ['', '0', non, no, false, 'FALSE', 'No', off, faux, n, ' 0 ']),
           ( mesure_etapes:valeur_option(V, S), assertion(S == desactivee) )),
    forall(member(V, ['/tmp/x.jsonl', 'mesures.jsonl', 'sortie/Mesures.jsonl']),
           ( mesure_etapes:valeur_option(V, S), assertion(S == chemin(V)) )),
    % « yes » et « TRUE » ne sont pas des chemins de fichier : destination par défaut
    forall(member(V, [yes, 'TRUE', on]),
           ( setenv('OEDIPAMAAS_MESURE_ETAPES', V), mesure_etapes:destination(D), assertion(D == defaut), assertion(demandee) )),
    setenv('OEDIPAMAAS_MESURE_ETAPES', '/tmp/x.jsonl'),
    mesure_etapes:destination(D2), assertion(D2 == fichier('/tmp/x.jsonl')),
    forall(member(V, [no, 'FALSE', off]),
           ( setenv('OEDIPAMAAS_MESURE_ETAPES', V), assertion(\+ demandee) )),
    unsetenv('OEDIPAMAAS_MESURE_ETAPES'),
    catch(mesure_etapes:valeur_option(f(x), _), error(type_error(atomic, f(x)), _), true).

% commande.pl charge le fichier pour « no » (sa liste est plus courte) : activer/0 ne pose alors rien, sans repli silencieux ailleurs
test(valeur_desactivee_reconnue_activer_ne_pose_rien) :-
    setenv('OEDIPAMAAS_MESURE_ETAPES', no),
    activer,
    unsetenv('OEDIPAMAAS_MESURE_ETAPES'),
    noms_me(Noms), assertion(Noms == []).

% un fichier de mesure qui existe est refusé avant le lot, avec un message qui dit quoi faire
test(fichier_de_mesure_existant_refuse_avec_message) :-
    tmp_file(me_refus, F), setup_call_cleanup(open(F, write, S), close(S), true),
    catch(mesure_etapes:ouvrir_flux(texte(x), fichier(F), _, _), error(permission_error(create, file, F), context(_, Msg)), true),
    delete_file(F),
    assertion(nonvar(Msg)), assertion(sub_atom(Msg, _, _, _, 'supprimez-le')).

test(demandee_selon_le_drapeau) :-
    unsetenv('OEDIPAMAAS_MESURE_ETAPES'),
    set_prolog_flag(oedipamaas_mesure_etapes, true),
    ( demandee -> R = oui ; R = non ),
    set_prolog_flag(oedipamaas_mesure_etapes, false),
    assertion(R == oui), assertion(\+ demandee).

test(activer_pose_les_enveloppes_du_lot_et_desactiver_les_retire) :-
    activer, activer,                              % idempotent
    noms_me(Noms),
    sort(Noms, Tri),
    assertion(Tri == [me_analyseur, me_charger, me_charger_k, me_document, me_lancer]),
    length(Noms, N), assertion(N == 5),
    desactiver,
    noms_me(Apres), assertion(Apres == []).

test(les_onze_etapes_sont_posees_noyau_charge_et_aucune_n_est_absente) :-
    activer,
    mesure_etapes:installer_etapes,
    etapes_installees(L), length(L, N),
    assertion(N == 11),
    assertion(\+ mesure_etapes:absente(_, _)),
    forall(member(E, [lecteur, noyau, selection, indexation, raisonnement, verification, ecriture]),
           assertion(memberchk(E-_, L))),
    desactiver,
    noms_me(Apres), assertion(Apres == []),
    assertion(etapes_installees([])).

:- end_tests(option).

% --- 3. les lectures du système ---------------------------------------------------------------------------------------------------

:- begin_tests(systeme).

test(memoire_en_ko) :-
    mesure_etapes:memoire(Rss, Hwm),
    assertion(integer(Rss)), assertion(Rss > 1000), assertion(Hwm >= Rss).

test(cpu_des_enfants_compte_apres_attente) :-
    mesure_etapes:enfants_s(A),
    process_create(path(sh), ['-c', 'i=0; while [ $i -lt 600000 ]; do i=$((i+1)); done'], []),
    mesure_etapes:enfants_s(B),
    assertion(B > A).

:- end_tests(systeme).


% --- 4 et 5. la non-interférence, de bout en bout ---------------------------------------------------------------------------------

configure :-
    getenv('OEDIPAMAAS_BASE', B), getenv('OEDIPAMAAS_K', K), getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _),
    exists_directory(K),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'requetes_index.pl']),
           ( directory_file_path(B, F, P), exists_file(P) )).

avec_code_d_origine :- configure, getenv('OEDIPAMAAS_CODE_ORIGINE', O), exists_directory(O).

% douze textes courts (ceux du test de bout en bout), un titre seul (aucun texte de figure), un texte vide (entrée refusée)
textes([ _{id: "cartel_fr", texte: "Saint Jérôme dans son étude, avec un lion et un crâne.", langue: "fr", genre: "cartel"},
         _{id: "titre_fr", texte: "Saint Jérôme pénitent, sans son lion.", langue: "fr", genre: "titre"},
         _{id: "cartel_en", texte: "Saint Jerome in his study with a lion and a skull.", langue: "en", genre: "cartel"},
         _{id: "negation_en", texte: "Saint Jerome without his lion.", langue: "en", genre: "titre"},
         _{id: "modalite_en", texte: "The scene may represent the Annunciation.", langue: "en"},
         _{id: "alternative_en", texte: "Saint Peter or Saint Paul.", langue: "en"},
         _{id: "ambigu_fr", texte: "Saint Jean.", langue: "fr"},
         _{id: "paysage_fr", texte: "Un chien et un cheval dans un paysage.", langue: "fr"},
         _{id: "ville_fr", texte: "Vue de Paris.", langue: "fr"},
         _{id: "lieu_fr", texte: "Saint Jean à Patmos.", langue: "fr"},
         _{id: "egypte_fr", texte: "La Fuite en Égypte.", langue: "fr"},
         _{id: "ordre_en", texte: "John.", langue: "en"},
         _{id: "titre_seul", titre: "Saint Jérôme", langue: "fr"},
         _{id: "vide", texte: "", langue: "fr"} ]).

:- dynamic run/3.         % run(Nom, Dossier, _) : un lot lancé, sa sortie dans Dossier/s.jsonl

dossier_temporaire(D) :-
    tmp_file(mesure_etapes, D0), make_directory_path(D0), D = D0.

ecrire_entree(F) :-
    textes(Ts),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(T, Ts), ( json_write_dict(S, T, [width(0)]), nl(S) )), close(S)).

% lance la commande (le fichier commande.pl donné) ; Env : variables d'environnement ajoutées ; la sortie est D/s.jsonl
lancer_commande(Commande, Env, D) :-
    getenv('OEDIPAMAAS_BASE', B), getenv('OEDIPAMAAS_K', K),
    directory_file_path(D, 'e.jsonl', E), directory_file_path(D, 's.jsonl', S),
    ecrire_entree(E),
    process_create(path(swipl), [Commande, '--base', B, '--k', K, '--entree', E, '--sortie', S],
                   [stdout(null), stderr(pipe(Err)), process(Pid), environment(['LANG'='C.UTF-8'|Env])]),
    read_string(Err, _, Msg), close(Err),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(commande_en_echec(Statut, Msg), _)) ).

lire_lignes(F, Ls) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes_(S, Ls), close(S)).
lire_lignes_(S, Ls) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ls = []
    ;   Ls = [L|R], lire_lignes_(S, R)
    ).

preparer :-
    retractall(run(_, _, _)),
    commande_pl(C),
    dossier_temporaire(Doff), dossier_temporaire(Don),
    unsetenv('OEDIPAMAAS_MESURE_ETAPES'),
    lancer_commande(C, [], Doff), assertz(run(sans, Doff, _)),
    lancer_commande(C, ['OEDIPAMAAS_MESURE_ETAPES'='1'], Don), assertz(run(avec, Don, _)),
    (   getenv('OEDIPAMAAS_CODE_ORIGINE', Orig), exists_directory(Orig)
    ->  directory_file_path(Orig, 'oedipamaas/socle/commande.pl', Co),
        dossier_temporaire(Dor), lancer_commande(Co, [], Dor), assertz(run(origine, Dor, _))
    ;   true
    ).
nettoyer :- forall(retract(run(_, D, _)), delete_directory_and_contents(D)).

sortie_de(Nom, Lignes) :- run(Nom, D, _), directory_file_path(D, 's.jsonl', F), lire_lignes(F, Lignes).

% la ligne sans son champ couts_ms (des temps de mur) : le texte, octet pour octet, puis le dict
sans_couts_texte(L0, L) :-
    Cle = "\"couts_ms\":",
    (   sub_string(L0, Av, Lc, _, Cle)
    ->  Deb is Av + Lc, sub_string(L0, Deb, _, 0, Reste0),
        (   sub_string(Reste0, 0, 1, _, " ") -> sub_string(Reste0, 1, _, 0, Reste1) ; Reste1 = Reste0 ),
        (   sub_string(Reste1, 0, 1, _, "{")
        ->  once(sub_string(Reste1, Fin0, 1, _, "}")), Fin is Fin0 + 1
        ;   sub_string(Reste1, 0, 4, _, "null"), Fin = 4
        ),
        sub_string(Reste1, Fin, _, 0, Suite),
        sub_string(L0, 0, Av, _, Tete),
        string_concat(Tete, "\"couts_ms\":X", T1), string_concat(T1, Suite, L)
    ;   throw(error(champ_couts_ms_absent(L0), _))
    ).
sans_couts_dict(L0, D) :-
    atom_json_dict(L0, D0, []), del_dict(couts_ms, D0, _, D).

% la projection des codes : la notation, le statut, les preuves, la complétude
projection_codes(L0, P) :-
    atom_json_dict(L0, D, []),
    (   is_list(D.codes)
    ->  findall(N-S-Ps-Co, ( member(C, D.codes), N = C.notation, S = C.satisfaction.statut, Ps = C.satisfaction.preuves,
                             Co = C.complet ), P)
    ;   P = D.codes
    ).

mesures(Recs) :-
    run(avec, D, _), directory_file_path(D, 's.mesures_etapes.jsonl', F),
    lire_lignes(F, Ls), maplist([L, R]>>atom_json_dict(L, R, []), Ls, Recs).

% les documents lus par le lecteur : ni refusés à l'entrée, ni sans texte de figure (titre seul, texte de genre titre)
documents_lus(Ids) :-
    sortie_de(avec, Ls),
    findall(Id, ( member(L, Ls), atom_json_dict(L, D, []), D.erreur == null, \+ get_dict(figure, D, _), Id = D.document ), Ids).

:- begin_tests(non_interference, [condition(configure), setup(preparer), cleanup(nettoyer)]).

test(quatorze_documents_par_lot) :-
    forall(member(N, [sans, avec]), ( sortie_de(N, Ls), length(Ls, Nb), assertion(Nb == 14) )).

test(ensemble_des_codes_statuts_et_preuves_identiques) :-
    sortie_de(sans, A), sortie_de(avec, B),
    maplist(projection_codes, A, Pa), maplist(projection_codes, B, Pb),
    assertion(Pa == Pb),
    % le contrôle porte sur quelque chose : au moins un code, avec au moins une preuve
    findall(x, ( member(P, Pa), is_list(P), member(_-_-Ps-_, P), is_list(Ps), Ps \== [] ), Preuves),
    assertion(Preuves \== []).

test(lignes_identiques_hors_couts_ms) :-
    sortie_de(sans, A), sortie_de(avec, B),
    maplist(sans_couts_dict, A, Da), maplist(sans_couts_dict, B, Db),
    assertion(Da == Db).

test(texte_de_chaque_ligne_identique_octet_pour_octet_hors_couts_ms) :-
    sortie_de(sans, A), sortie_de(avec, B),
    maplist(sans_couts_texte, A, Ta), maplist(sans_couts_texte, B, Tb),
    assertion(Ta == Tb).

test(sans_option_aucun_fichier_de_mesure) :-
    run(sans, D, _), directory_files(D, Fs),
    assertion(\+ ( member(F, Fs), sub_atom(F, _, _, _, mesures_etapes) )).

test(avec_option_un_fichier_a_cote_de_la_sortie) :-
    run(avec, D, _), directory_file_path(D, 's.mesures_etapes.jsonl', F),
    assertion(exists_file(F)).

test(structure_du_fichier_de_mesure) :-
    mesures(Rs),
    findall(T, ( member(R, Rs), T = R.type ), Ts),
    assertion(Ts = ["lot_debut", "chargement_k"|_]),
    assertion(memberchk("chargement", Ts)),
    last(Ts, Dernier), assertion(Dernier == "lot_fin"),
    aggregate_all(count, member("document", Ts), Nd), assertion(Nd == 14),
    findall(T, ( member(T, Ts),
                 \+ memberchk(T, ["lot_debut", "chargement_k", "chargement", "analyseur", "document", "lot_fin"]) ), Inconnus),
    assertion(Inconnus == []).

test(un_enregistrement_par_document_dans_l_ordre_de_l_entree) :-
    mesures(Rs), textes(Ts),
    findall(Id, ( member(R, Rs), R.type == "document", Id = R.id ), Ids),
    findall(Id, ( member(T, Ts), Id = T.id ), Attendus),
    assertion(Ids == Attendus).

test(chargement_sans_etape_absente) :-
    mesures(Rs), member(R, Rs), R.type == "chargement", !,
    assertion(R.etapes_absentes == []), assertion(R.cpu_s > 0), assertion(R.inferences > 0),
    assertion(R.memoire_kb.rss_au_repos > 0).

test(un_analyseur_par_langue_pour_les_documents_lus) :-
    mesures(Rs), documents_lus(Lus), textes(Ts),
    forall(member(La, ["fr", "en"]),
           (   aggregate_all(count, ( member(T, Ts), T.langue == La, memberchk(T.id, Lus) ), Attendu),
               findall(N, ( member(R, Rs), R.type == "analyseur", R.phase == "lot", R.langue == La, N = R.textes ), Ns),
               assertion(Ns == [Attendu])
           )).

test(comptes_d_appels_fixes_par_la_structure_du_chemin) :-
    mesures(Rs), documents_lus(Lus),
    assertion(Lus \== []),
    forall(( member(R, Rs), R.type == "document", memberchk(R.id, Lus) ),
           (   assertion(R.etapes.lecteur.appels == 1),
               assertion(R.etapes.noyau.appels == 2),             % coder/5 et preuves_avant_interruption/5
               assertion(R.sous_etapes.indexation.appels == 2),   % enrichir/3 et candidates/5
               assertion(R.sous_etapes.raisonnement.appels == 2), % le lot des suffisantes, puis celui des nécessaires (F-27)
               assertion(R.etapes.selection.appels == 4),         % codes_vers_json, usages_du_document, valider_ligne, ecrire_ligne
               assertion(R.sous_etapes.ecriture.appels == 1)
           )),
    % un document sans lecture ni noyau (refusé, titre seul, genre titre) : ces étapes ne sont pas appelées
    forall(( member(R, Rs), R.type == "document", \+ memberchk(R.id, Lus) ),
           (   assertion(R.etapes.lecteur.appels == 0), assertion(R.etapes.noyau.appels == 0) )).

test(coherence_des_temps_et_des_inferences) :-
    mesures(Rs),
    forall(( member(R, Rs), R.type == "document" ),
           (   E = R.etapes, S = R.sous_etapes,
               Somme is E.lecteur.cpu_s + E.noyau.cpu_s + E.selection.cpu_s,
               assertion(R.cpu_s + 0.001 >= Somme),
               SommeI is E.lecteur.inferences + E.noyau.inferences + E.selection.inferences,
               assertion(R.inferences >= SommeI),
               assertion(R.hors_etapes.inferences >= 0),
               assertion(R.hors_etapes.cpu_s >= -0.001),
               % les sous-étapes sont dans le noyau (l'écriture, dans la sélection)
               SousI is S.indexation.inferences + S.raisonnement.inferences + S.verification.inferences,
               assertion(SousI =< E.noyau.inferences),
               assertion(S.ecriture.inferences =< E.selection.inferences),
               assertion(R.mur_s >= 0), assertion(E.noyau.mur_s >= 0)
           )),
    % le noyau est l'étape coûteuse d'un document lu
    findall(I, ( member(R, Rs), R.type == "document", I = R.etapes.noyau.inferences ), Is),
    max_list(Is, Max), assertion(Max > 0).

test(fin_du_lot_avec_memoire_de_crete) :-
    mesures(Rs), last(Rs, F),
    assertion(F.type == "lot_fin"), assertion(F.issue == "ok"),
    assertion(F.memoire_kb.pic >= F.memoire_kb.rss), assertion(F.cpu_s > 0), assertion(F.cpu_enfants_s >= 0).

test(sortie_sans_option_identique_a_celle_du_code_d_origine, [condition(avec_code_d_origine)]) :-
    sortie_de(sans, A), sortie_de(origine, O),
    length(A, N), assertion(N == 14),
    maplist(sans_couts_texte, A, Ta), maplist(sans_couts_texte, O, To),
    assertion(Ta == To).

:- end_tests(non_interference).

% --- 4b. la non-interférence sur les documents interrompus et sur le raisonneur historique-t1t2 ---------------------------------------

% quatre documents du noyau, interrompus ou non : le délai de 1 ms (lecture, puis compilation), le budget de 1, 2 et 3 appuis (avec
% diagnostic : les preuves trouvées avant l'interruption sont vérifiées, sous l'enveloppe), et un document normal. Les causes attendues
% viennent de la spécification des options (délai, budget), non de la sortie.
textes_interrompus([ _{id: "delai_fr", texte: "Saint Jérôme dans son étude, avec un lion et un crâne.", langue: "fr", options: _{delai_ms: 1}},
                     _{id: "delai_en", texte: "Saint Jerome in his study with a lion and a skull.", langue: "en", options: _{delai_ms: 1}},
                     _{id: "budget_1", texte: "Saint Jérôme dans son étude, avec un lion et un crâne.", langue: "fr",
                       options: _{budget: 1, diagnostic: true}},
                     _{id: "budget_2", texte: "Saint Jérôme dans son étude, avec un lion et un crâne.", langue: "fr",
                       options: _{budget: 2, diagnostic: true}},
                     _{id: "budget_3", texte: "Saint Jérôme dans son étude, avec un lion et un crâne.", langue: "fr",
                       options: _{budget: 3, diagnostic: true}},
                     _{id: "normal_fr", texte: "Un chien et un cheval dans un paysage.", langue: "fr"} ]).

sans_delai(L) :- \+ du_delai(L).
du_delai(L) :- atom_json_dict(L, D, []), sub_string(D.document, 0, _, _, "delai_").
% la ligne sans couts_ms ni les champs qui nomment la phase de l'interruption
sans_couts_et_phase(L0, D) :-
    sans_couts_dict(L0, D0), del_dict(interruption, D0, I, D1), del_dict(interruption_diagnostique, D1, _, D),
    assertion(I.cause == "delai").

% deux documents pour le raisonneur historique-t1t2
textes_historique([ _{id: "hist_fr", texte: "Saint Jérôme dans son étude, avec un lion et un crâne.", langue: "fr"},
                    _{id: "hist_en", texte: "Saint Jerome in his study with a lion and a skull.", langue: "en"} ]).

ecrire_textes(Ts, F) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(T, Ts), ( json_write_dict(S, T, [width(0)]), nl(S) )), close(S)).

% lancer_libre(+Args, +Env, +D) : la commande avec ces arguments, la sortie standard dans D/stdout.txt, la sortie d'erreur dans
% D/stderr.txt ; un code de sortie non nul est une erreur
lancer_libre(Args, Env, D) :-
    commande_pl(C),
    process_create(path(sh), ['-c', 'exec swipl "$@" > "$0/stdout.txt" 2> "$0/stderr.txt"', D, C | Args],
                   [process(Pid), environment(['LANG'='C.UTF-8'|Env])]),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true
    ;   directory_file_path(D, 'stderr.txt', Fe), read_file_to_string(Fe, Msg, []),
        throw(error(commande_en_echec(Statut, Msg), _))
    ).

lancer_lot(Nom, Textes, Extra, Env) :-
    getenv('OEDIPAMAAS_BASE', B),
    dossier_temporaire(D), assertz(run(Nom, D, _)),
    directory_file_path(D, 'e.jsonl', E), directory_file_path(D, 's.jsonl', S),
    ecrire_textes(Textes, E),
    append([ '--base', B, '--entree', E, '--sortie', S ], Extra, Args),
    lancer_libre(Args, Env, D).

lancer_lot_noyau(Nom, Textes, Env) :-
    getenv('OEDIPAMAAS_K', K), lancer_lot(Nom, Textes, ['--k', K], Env).

lancer_texte_historique(Nom, Env) :-
    getenv('OEDIPAMAAS_BASE', B),
    dossier_temporaire(D), assertz(run(Nom, D, _)),
    lancer_libre(['--base', B, '--raisonneur', 'historique-t1t2', '--langue', 'en', '--texte',
                  'Saint Jerome in his study with a lion and a skull.'], Env, D).

preparer_interruptions :-
    retractall(run(_, _, _)),
    unsetenv('OEDIPAMAAS_MESURE_ETAPES'),
    textes_interrompus(Ti), textes_historique(Th),
    lancer_lot_noyau(int_sans, Ti, []),
    lancer_lot_noyau(int_avec, Ti, ['OEDIPAMAAS_MESURE_ETAPES'='1']),
    lancer_lot(hist_sans, Th, ['--raisonneur', 'historique-t1t2'], []),
    lancer_lot(hist_avec, Th, ['--raisonneur', 'historique-t1t2'], ['OEDIPAMAAS_MESURE_ETAPES'='1']),
    lancer_texte_historique(texte_sans, []),
    lancer_texte_historique(texte_avec, ['OEDIPAMAAS_MESURE_ETAPES'='1']).

fichier_de(Nom, Base, F) :- run(Nom, D, _), directory_file_path(D, Base, F).
mesures_de(Nom, Recs) :-
    fichier_de(Nom, 's.mesures_etapes.jsonl', F), lire_lignes(F, Ls), maplist([L, R]>>atom_json_dict(L, R, []), Ls, Recs).
ligne_de_document(Nom, Id, D) :-
    sortie_de(Nom, Ls), member(L, Ls), atom_json_dict(L, D, []), D.document == Id, !.
mesure_de_document(Nom, Id, R) :- mesures_de(Nom, Rs), member(R, Rs), R.type == "document", R.id == Id, !.

:- begin_tests(non_interference_interruptions, [condition(configure), setup(preparer_interruptions), cleanup(nettoyer)]).

% Les documents interrompus par le BUDGET (déterministe : un compte d'appuis) et le document normal : les lignes sont identiques hors couts_ms,
% en dict et octet pour octet. Les documents interrompus par le DÉLAI de 1 ms dépendent de l'horloge (l'échéance est déjà passée, la phase
% où elle est constatée, lecture ou compilation, varie d'une exécution à l'autre, avec ou sans l'option : MESURE_ETAPES.md, § 2) : on
% compare tout hors couts_ms et hors les deux champs qui nomment la phase, et on contrôle la cause et que la phase est l'une des deux.
test(documents_interrompus_par_le_budget_et_normal_lignes_identiques_hors_couts_ms) :-
    sortie_de(int_sans, A), sortie_de(int_avec, B),
    length(A, Na), length(B, Nb), assertion(Na == 6), assertion(Nb == 6),
    include(sans_delai, A, A1), include(sans_delai, B, B1), length(A1, 4), length(B1, 4),
    maplist(sans_couts_dict, A1, Da), maplist(sans_couts_dict, B1, Db), assertion(Da == Db),
    maplist(sans_couts_texte, A1, Ta), maplist(sans_couts_texte, B1, Tb), assertion(Ta == Tb).

test(documents_interrompus_par_le_delai_memes_lignes_hors_phase_et_couts_ms) :-
    sortie_de(int_sans, A), sortie_de(int_avec, B),
    include(du_delai, A, A1), include(du_delai, B, B1), length(A1, 2), length(B1, 2),
    maplist(sans_couts_et_phase, A1, Da), maplist(sans_couts_et_phase, B1, Db), assertion(Da == Db),
    forall(( member(L, A1) ; member(L, B1) ),
           (   atom_json_dict(L, D, []), assertion(D.complet == false), assertion(D.codes == []), assertion(D.erreur == null),
               assertion(memberchk(D.interruption.phase, ["lecture", "compilation"])) )).

test(les_documents_sont_bien_interrompus_comme_les_options_le_demandent) :-
    forall(member(Id, ["delai_fr", "delai_en"]),
           ( ligne_de_document(int_avec, Id, D), assertion(D.complet == false), assertion(D.interruption.cause == "delai") )),
    forall(member(Id, ["budget_1", "budget_2", "budget_3"]),
           ( ligne_de_document(int_avec, Id, D), assertion(D.complet == false), assertion(D.interruption.cause == "budget") )),
    ligne_de_document(int_avec, "normal_fr", N), assertion(N.complet == true), assertion(N.interruption == null).

test(sans_option_aucun_fichier_de_mesure_documents_interrompus) :-
    run(int_sans, D, _), directory_files(D, Fs),
    assertion(\+ ( member(F, Fs), sub_atom(F, _, _, _, mesures_etapes) )).

% le temps jusqu'à l'interruption est compté : l'étape interrompue a été appelée (profondeur revenue à 0 pour les appels suivants)
% (la phase où l'échéance est constatée dépend de l'horloge : l'attendu se déduit de la phase que la ligne elle-même déclare)
test(delai_le_temps_jusqu_a_l_interruption_est_compte) :-
    forall(member(Id, ["delai_fr", "delai_en"]),
           (   ligne_de_document(int_avec, Id, L), mesure_de_document(int_avec, Id, M),
               assertion(M.etapes.lecteur.appels >= 1), assertion(M.etapes.lecteur.mur_s > 0),   % lue, ou interrompue : appelée
               (   L.interruption.phase == "lecture"
               ->  assertion(M.etapes.noyau.appels == 0)                                           % le noyau n'a pas commencé
               ;   assertion(M.etapes.noyau.appels >= 1), assertion(M.etapes.noyau.mur_s > 0)      % la compilation du noyau est interrompue
               ),
               % le document est écrit : la sélection est comptée après l'interruption
               assertion(M.etapes.selection.appels >= 1)
           )).

% budget de 1 à 3 : le noyau est appelé deux fois (coder/5 puis la vérification des preuves trouvées avant l'interruption) ; chaque
% preuve vérifiée passe sous l'enveloppe de vérification
test(budget_les_preuves_avant_interruption_sont_verifiees_sous_l_enveloppe) :-
    forall(member(Id, ["budget_1", "budget_2", "budget_3"]),
           (   mesure_de_document(int_avec, Id, R),
               assertion(R.etapes.noyau.appels == 2),
               assertion(R.sous_etapes.verification.appels >= 1),
               assertion(R.sous_etapes.verification.inferences > 0)
           )).

test(documents_interrompus_un_enregistrement_par_document_dans_l_ordre) :-
    mesures_de(int_avec, Rs), textes_interrompus(Ts),
    findall(Id, ( member(R, Rs), R.type == "document", Id = R.id ), Ids),
    findall(Id, ( member(T, Ts), Id = T.id ), Attendus),
    assertion(Ids == Attendus),
    last(Rs, F), assertion(F.type == "lot_fin"), assertion(F.issue == "ok").

test(historique_lot_lignes_identiques_hors_couts_ms) :-
    sortie_de(hist_sans, A), sortie_de(hist_avec, B),
    length(A, Na), length(B, Nb), assertion(Na == 2), assertion(Nb == 2),
    maplist(sans_couts_dict, A, Da), maplist(sans_couts_dict, B, Db), assertion(Da == Db),
    maplist(sans_couts_texte, A, Ta), maplist(sans_couts_texte, B, Tb), assertion(Ta == Tb).

% le raisonneur historique n'a pas les prédicats du noyau : ils sont nommés (jamais ignorés en silence), les documents n'ont que leur
% total et la sélection
test(historique_etapes_absentes_nommees_et_documents_mesures) :-
    fichier_de(hist_sans, 's.mesures_etapes.jsonl', F0), assertion(\+ exists_file(F0)),
    mesures_de(hist_avec, Rs),
    member(Ch, Rs), Ch.type == "chargement", !,
    assertion(Ch.etapes_absentes \== []),
    assertion(memberchk("codage:coder/5", Ch.etapes_absentes)),
    findall(R, ( member(R, Rs), R.type == "document" ), Docs),
    length(Docs, Nd), assertion(Nd == 2),
    forall(member(R, Docs),
           ( assertion(R.etapes.noyau.appels == 0), assertion(R.etapes.lecteur.appels == 0),
             assertion(R.etapes.selection.appels >= 1), assertion(R.mur_s > 0) )),
    last(Rs, Fin), assertion(Fin.type == "lot_fin").

% --texte : la ligne sur la sortie standard est la même hors couts_ms ; les mesures vont sur la sortie d'erreur, jamais sur la sortie
% standard, et sans l'option la sortie d'erreur n'en contient aucune
test(texte_historique_sortie_standard_identique_hors_couts_ms) :-
    fichier_de(texte_sans, 'stdout.txt', Fa), fichier_de(texte_avec, 'stdout.txt', Fb),
    lire_lignes(Fa, [A]), lire_lignes(Fb, [B]),
    sans_couts_dict(A, Da), sans_couts_dict(B, Db), assertion(Da == Db),
    sans_couts_texte(A, Ta), sans_couts_texte(B, Tb), assertion(Ta == Tb),
    assertion(\+ sub_string(B, _, _, _, "\"type\":\"lot_fin\"")).

test(texte_historique_les_mesures_vont_sur_la_sortie_d_erreur) :-
    fichier_de(texte_avec, 'stderr.txt', Fe), read_file_to_string(Fe, Err, []),
    assertion(sub_string(Err, _, _, _, "\"type\":\"lot_debut\"")),
    assertion(sub_string(Err, _, _, _, "\"type\":\"document\"")),
    assertion(sub_string(Err, _, _, _, "\"type\":\"lot_fin\"")),
    fichier_de(texte_sans, 'stderr.txt', Fs), read_file_to_string(Fs, ErrS, []),
    assertion(\+ sub_string(ErrS, _, _, _, "\"type\":\"lot_fin\"")),
    assertion(\+ sub_string(ErrS, _, _, _, "mesures_etapes")).

:- end_tests(non_interference_interruptions).
