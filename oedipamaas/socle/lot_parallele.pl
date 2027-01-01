/*  Le lot de la commande sur plusieurs processus : un fork après le chargement, avec une file de travail (docs/LOT_PARALLELE.md ;
    piste P4 de docs/mesures/OPTIMISATION_PISTES_2212.md). Décision de la propriétaire du 22/12 : « privilégier le parallélisme par
    fork avec une file de travail plutôt que les threads partagés ».

    swipl oedipamaas/socle/commande_parallele.pl --base BASE --entree E.jsonl --sortie S.jsonl [--fils N] [options de la commande]

    La commande (oedipamaas.pl) n'est ni modifiée ni recopiée : le pilote appelle oedipamaas:main/1 (mêmes options, mêmes contrôles,
    mêmes refus, même chargement, même manifeste) après avoir remplacé, dans CE processus seulement, la boucle des documents
    (oedipamaas:parcourir/7) par la distribution aux fils. Chaque fils code un document à la fois par les prédicats de la commande
    (ligne_gardee/5, la même garde par document que la série ; ecrire_ligne/2, compter_ligne/4) ; le pilote recopie les lignes, par
    blocs, dans l'ordre de l'entrée, et cumule les comptes. Aucun état n'est partagé entre les fils : seulement la mémoire du pilote,
    copiée par fork.

    La perte d'un fils (signal, mémoire épuisée, sortie anormale) n'emporte pas le lot : elle est dite sur la sortie d'erreur avec
    l'identifiant du document et la cause observée ; le document est relancé une fois dans un fils neuf ; s'il échoue de nouveau, sa
    ligne est une erreur_interne qui le dit. Aucun document ne disparaît sans ligne. Chaque perte est aussi consignée dans
    SORTIE.pertes.json, écrit à chaque lot terminé (liste vide sans perte) ; le manifeste de la commande n'est pas changé.

    Le pilote échoue explicitement si la commande n'a pas emprunté la distribution (une commande remaniée ne travaille pas en série
    sans le dire). La baseline historique-t1t2, dont la sortie dépend du lot, est refusée. SIGHUP, SIGINT et SIGTERM reçus par le
    pilote pendant la distribution arrêtent les fils et suppriment le dossier des parties (code 128 + numéro du signal).

    Linux (fork/1) : sur un système sans fork, le pilote refuse (code 2) ; jamais de repli sur la série.
*/
:- module(lot_parallele, [ main/1,              % +Argv : la commande parallèle (commande_parallele.pl)
                           distribuer/10        % +Taches, +NbFils, +Dossier, :Coder, :Abandonner, :Livrer, :Identifiant, +E0, -E, -Bilan
                         ]).
:- encoding(utf8).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(time)).
:- use_module(library(prolog_wrap)).
:- use_module(oedipamaas, []).          % ses prédicats sont appelés qualifiés ; main/1 est ici celle du pilote

:- meta_predicate distribuer(+, +, +, 3, 4, 4, 2, +, -, -).

% --- Les points d'essai (tests seulement) -------------------------------------------------------------------------------
%
% avant_document(+Id, +Tentative) : appelé dans le fils juste avant le codage d'un document ; aucune clause dans le moteur. Les tests
% de robustesse s'en servent pour perdre un fils à un moment choisi (signal, mémoire épuisée, sortie anormale).
:- multifile avant_document/2.
:- dynamic avant_document/2.
% L'état du pilote (un fils l'oublie à sa naissance : oublier_le_pilote/0)
:- dynamic vivant_/1,                  % les fils vivants, pour les arrêter si le pilote échoue
           perte_/3,                   % perte_(Tache, Tentative, Cause) : les pertes du lot en cours
           dossier_des_parties_/1,     % à supprimer si le pilote reçoit un signal
           chemin_emprunte_/0,         % la commande a confié ses documents à la distribution
           pertes_a_publier_/2.        % pertes_a_publier_(Provisoire, Final) : écrit, pas encore publié

usage_parallele("usage : swipl oedipamaas/socle/commande_parallele.pl --base BASE --entree E.jsonl --sortie S.jsonl [--fils N] [options]
  --fils N   le nombre de fils (entier >= 1 ; défaut : le nombre de processeurs moins un, au moins 1)
  les autres options sont celles de la commande (swipl oedipamaas/socle/commande.pl --aide) ; --texte n'est pas pris
  (un seul document : la commande), ni --raisonneur historique-t1t2 (sa sortie dépend du lot) ; OEDIPAMAAS_MESURE_ETAPES
  n'est pas prise. Les fils perdus sont consignés dans SORTIE.pertes.json. Linux (fork) seulement.\n").

% --- La commande --------------------------------------------------------------------------------------------------------

main(Argv0) :-
    must_be(list(atom), Argv0),
    set_stream(user_output, encoding(utf8)), set_stream(user_error, encoding(utf8)),
    catch(extraire_fils(Argv0, Argv, Demande), usage_fils(Fmt, Args), refuser(Fmt, Args)),
    (   memberchk('--aide', Argv)
    ->  usage_parallele(U), format("~s", [U])
    ;   exiger_fork,
        refuser_la_mesure,
        refuser_le_texte(Argv),
        refuser_la_baseline(Argv),
        ( Demande = nombre(N) -> true ; fils_par_defaut(N) ),
        installer(N),
        oedipamaas:main(Argv)
    ).

refuser(Fmt, Args) :-
    usage_parallele(U),
    format(user_error, "lot_parallele : ", []), format(user_error, Fmt, Args), format(user_error, "~n~s", [U]),
    halt(2).

% --fils N ou --fils=N, au plus une fois ; le reste de la ligne de commande va à la commande, inchangé
extraire_fils(Argv0, Argv, Demande) :-
    extraire_fils_(Argv0, Argv, Vs),
    (   Vs == [] -> Demande = defaut
    ;   Vs = [V]
    ->  (   atom_number(V, N), integer(N), N >= 1 -> Demande = nombre(N)
        ;   throw(usage_fils("--fils : un entier >= 1 est attendu (reçu : ~w)", [V]))
        )
    ;   throw(usage_fils("option répétée : fils", []))
    ).
extraire_fils_([], [], []).
extraire_fils_(['--fils'|R0], R, [V|Vs]) :- !,
    (   R0 = [V|R1], \+ atom_concat('--', _, V) -> extraire_fils_(R1, R, Vs)
    ;   throw(usage_fils("l'option --fils demande une valeur", []))
    ).
extraire_fils_([A|R0], R, [V|Vs]) :-
    atom_concat('--fils=', V, A), !,
    extraire_fils_(R0, R, Vs).
extraire_fils_([A|R0], [A|R], Vs) :- extraire_fils_(R0, R, Vs).

fils_par_defaut(N) :- current_prolog_flag(cpu_count, C), must_be(positive_integer, C), N is max(1, C - 1).

% fork/1 : library(unix) n'existe que sur les systèmes qui l'ont
exiger_fork :-
    (   \+ current_prolog_flag(windows, true),
        exists_source(library(unix)),
        use_module(library(unix)),
        current_predicate(unix:fork/1)
    ->  true
    ;   refuser("fork_indisponible : ce système n'a pas fork/1 ; la commande en série est oedipamaas/socle/commande.pl", [])
    ).

% la mesure par étape (commande.pl) écrit un fichier par processus : elle n'est pas prise ici, et n'est pas ignorée en silence
refuser_la_mesure :-
    (   getenv('OEDIPAMAAS_MESURE_ETAPES', V0), downcase_atom(V0, V),
        \+ memberchk(V, ['', '0', non, no, false, off, faux, n])
    ->  refuser("OEDIPAMAAS_MESURE_ETAPES n'est pas prise par le pilote parallèle (commande.pl)", [])
    ;   true
    ).

% un argument invalide est laissé à la commande, qui le refuse avec ses messages
refuser_le_texte(Argv) :-
    (   catch(oedipamaas:analyser_argv(Argv, Opts), usage(_), fail), get_dict(texte, Opts, _)
    ->  refuser("--texte n'est pas pris par le pilote parallèle : --entree et --sortie (un seul document : commande.pl)", [])
    ;   true
    ).

% la baseline déclare elle-même « la sortie dépend du lot » (docs/INTEGRATION_NOYAU.md, défaut connu et figé) : répartie entre des
% fils, elle ne rendrait pas la sortie de la série
refuser_la_baseline(Argv) :-
    (   catch(oedipamaas:analyser_argv(Argv, Opts), usage(_), fail), get_dict(raisonneur, Opts, 'historique-t1t2')
    ->  refuser("--raisonneur historique-t1t2 n'est pas pris par le pilote parallèle : sa sortie dépend du lot (commande.pl)", [])
    ;   true
    ).

% installer(+N) : dans ce processus, la boucle des documents de la commande devient la distribution à N fils. Les prédicats
% remplacés doivent exister (une commande remaniée ne doit pas laisser le pilote travailler en série sans le dire) ; et la boucle
% série (ecrire_et_compter/4) lève une erreur si elle est atteinte. L'existence ne dit pas que la commande les appelle encore : après
% la boucle, manifeste_du_lot/9 (avant d'écrire le manifeste) et executer/2 (quoi qu'il en soit) exigent que la distribution ait eu lieu.
installer(N) :-
    forall(member(PI, [parcourir/7, ecrire_et_compter/4, ligne_gardee/5, garder_la_ligne/5, ecrire_ligne/2, compte_initial/1,
                       compter_ligne/4, erreur_interne_du_document/5, valider_ligne/4, analyser_argv/2, manifeste_du_lot/9,
                       executer/2]),
           exiger_predicat(PI)),
    retractall(chemin_emprunte_),
    retractall(pertes_a_publier_(_, _)),
    % la sortie vient d'être renommée : les pertes sont publiées aussitôt
    wrap_predicate(oedipamaas:manifeste_du_lot(_, _, _, _, _, _, _, _, _), lot_parallele, Manifeste,
                   ( lot_parallele:exiger_chemin_parallele, lot_parallele:publier_les_pertes, Manifeste )),
    wrap_predicate(oedipamaas:executer(_, _), lot_parallele, Executer,
                   ( Executer, lot_parallele:exiger_lot_complet )),
    wrap_predicate(oedipamaas:parcourir(Ctx, Vs, Prep, Items, Pour, E0, E), lot_parallele, _,
                   lot_parallele:parcourir_en_parallele(N, Ctx, Vs, Prep, Items, Pour, E0, E)),
    wrap_predicate(oedipamaas:ecrire_et_compter(_, _, _, _), lot_parallele, _,
                   throw(error(lot_parallele(chemin_serie_atteint), _))).

exiger_chemin_parallele :-
    (   chemin_emprunte_ -> true ; throw(error(lot_parallele(chemin_parallele_non_emprunte), _)) ).

exiger_lot_complet :-
    exiger_chemin_parallele,
    (   pertes_a_publier_(_, F) -> throw(error(lot_parallele(pertes_non_publiees(F)), _)) ; true ).

exiger_predicat(Nom/A) :-
    functor(H, Nom, A),
    (   predicate_property(oedipamaas:H, defined) -> true
    ;   throw(error(existence_error(procedure, oedipamaas:Nom/A), context(lot_parallele:installer/1, _)))
    ).

% parcourir_en_parallele(+N, +Ctx, +Versions, +Prep, +Items, +Pour, +Compte0, -Compte) : à la place d'oedipamaas:parcourir/7.
% Pour est ecrire_et_compter(Sortie) : les lignes y sont recopiées (octets) dans l'ordre de l'entrée, les comptes cumulés.
parcourir_en_parallele(N, Ctx, Vs, Prep, Items, Pour, C0, C) :-
    (   strip_module(Pour, _, ecrire_et_compter(Out)) -> true
    ;   throw(error(lot_parallele(pour_inattendu(Pour)), _))
    ),
    assertz(chemin_emprunte_),
    stream_property(Out, file_name(Partiel)),
    (   atom_concat(Sortie, '.partiel', Partiel) -> true
    ;   throw(error(lot_parallele(sortie_partielle_inattendue(Partiel)), _))
    ),
    current_prolog_flag(pid, Pid),
    format(atom(Dossier), "~w.parties.~d", [Partiel, Pid]),
    avec_les_signaux(Dossier, distribuer_le_lot(N, Ctx, Vs, Prep, Items, Out, Dossier, C0, C, Bilan)),
    preparer_les_pertes(Items, Sortie),
    Erreurs is C.erreurs - C0.erreurs,
    json_write_dict(user_error, _{lot_parallele: _{fils: N, documents_lus: Bilan.lus, documents_ecrits: Bilan.ecrits,
                                                   documents_en_erreur: Erreurs, documents_relances: Bilan.relances,
                                                   documents_abandonnes: Bilan.abandonnes, fils_perdus: Bilan.pertes,
                                                   fils_crees: Bilan.fils_crees}},
                    [width(0)]),
    nl(user_error), flush_output(user_error).

distribuer_le_lot(N, Ctx, Vs, Prep, Items, Out, Dossier, C0, C, Bilan) :-
    make_directory(Dossier),
    % la mémoire copiée par fork : ce que le chargement a laissé à ramasser n'a pas à l'être une fois par fils
    garbage_collect, garbage_collect_clauses, garbage_collect_atoms, trim_stacks,
    distribuer(Items, N, Dossier,
               coder_document(Ctx, Vs, Prep),
               abandonner_document(Ctx, Vs),
               livrer_ligne(Out),
               identifiant_du_document,
               C0, C, Bilan),
    delete_directory(Dossier).

% --- Les pertes du lot (SORTIE.pertes.json) -----------------------------------------------------------------------------
%
% Le fichier est écrit à côté, avant que la commande ne renomme la sortie (un disque plein arrête donc le lot sans la remplacer), et
% celui d'un lancement précédent est alors supprimé ; il est renommé aussitôt après la sortie. Un SORTIE.pertes.json présent ne
% décrit ainsi jamais une autre sortie de ce pilote.
preparer_les_pertes(Items, Sortie) :-
    atom_concat(Sortie, '.pertes.json', Final),
    atom_concat(Final, '.partiel', Provisoire),
    pertes_du_lot(Items, Pertes),
    setup_call_cleanup(open(Provisoire, write, O, [encoding(utf8)]),
                       ( json_write_dict(O, _{pertes: Pertes}, [width(80)]), nl(O) ),
                       close(O)),
    (   exists_file(Final) -> delete_file(Final) ; true ),
    assertz(pertes_a_publier_(Provisoire, Final)).

publier_les_pertes :-
    (   retract(pertes_a_publier_(Provisoire, Final)) -> rename_file(Provisoire, Final)
    ;   throw(error(lot_parallele(pertes_non_preparees), _))
    ).

% une entrée par perte, dans l'ordre des lignes de l'entrée puis des tentatives ; l'issue est celle du document
pertes_du_lot(Items, Pertes) :-
    findall(I-T-C, perte_(I, T, C), Ps0),
    msort(Ps0, Ps),
    maplist(perte_en_dict(Items), Ps, Pertes).

perte_en_dict(Items, I-T-Cause, _{document: Id, ligne: N, cause: Cause, tentative: T, issue: Issue}) :-
    nth1(I, Items, item(N, R)),
    id_de_l_item(R, Id),
    (   perte_(I, 2, _) -> Issue = "erreur_interne" ; Issue = "relance_reussie" ).

id_de_l_item(ok(Doc), Doc.id).
id_de_l_item(erreur(Id, _, _, _), Id).

% --- Les signaux au pilote ----------------------------------------------------------------------------------------------
%
% Pendant la distribution seulement (hors d'elle il n'y a ni fils ni dossier). Le gestionnaire nettoie lui-même puis arrête le
% processus : aucun « attrape-tout » du code appelé ne peut ainsi avaler le signal. S.partiel reste, comme pour toute interruption.
signal_du_pilote(hup, 1).
signal_du_pilote(int, 2).
signal_du_pilote(term, 15).

:- meta_predicate avec_les_signaux(+, 0).
avec_les_signaux(Dossier, But) :-
    setup_call_cleanup(
        ( assertz(dossier_des_parties_(Dossier)),
          findall(S-Ancien, ( signal_du_pilote(S, _), on_signal(S, Ancien, lot_parallele:interrompre_le_pilote) ), Anciens) ),
        once(But),
        ( forall(member(S-Ancien, Anciens), on_signal(S, _, Ancien)),
          retractall(dossier_des_parties_(_)) )).

interrompre_le_pilote(Signal) :-
    signal_du_pilote(Signal, Numero),
    format(user_error, "lot_parallele : signal ~w reçu : les fils sont arrêtés, le dossier des parties est supprimé, la sortie n'est pas remplacée~n",
           [Signal]),
    flush_output(user_error),
    arreter_les_fils,
    forall(( retract(dossier_des_parties_(D)), exists_directory(D) ), delete_directory_and_contents(D)),
    Code is 128 + Numero,
    halt(Code).

% dans le fils : la ligne du document, exactement comme la commande, dans Fichier ; Delta est le compte de cette seule ligne
coder_document(Ctx, Vs, Prep, Item, Fichier, Delta) :-
    oedipamaas:ligne_gardee(Prep, Ctx, Vs, Item, Ligne-Mes),
    ecrire_la_ligne(Fichier, Ligne),
    compte_de_la_ligne(Ligne, Mes, Delta).

ecrire_la_ligne(Fichier, Ligne) :-
    setup_call_cleanup(open(Fichier, write, O, [encoding(utf8)]), oedipamaas:ecrire_ligne(O, Ligne), close(O)).

compte_de_la_ligne(Ligne, Mes, Delta) :-
    oedipamaas:compte_initial(Zero),
    oedipamaas:compter_ligne(Ligne, Mes, Zero, Delta).

% dans le pilote : un document dont les deux fils ont été perdus ; sa ligne est une erreur_interne conforme qui nomme les causes. Elle est
% établie sous la garde du document : une exception là ne perd pas le lot.
abandonner_document(Ctx, Vs0, Item, Causes, Fichier, Delta) :-
    Item = item(_, R),
    findall(S, ( nth1(T, Causes, C), format(string(S), "tentative ~d : ~s", [T, C]) ), Ss),
    atomics_to_string(Ss, " ; ", Detail),
    length(Causes, NT),
    format(string(Msg), "fils perdu pendant le codage de ce document (~d tentatives, document non codé) : ~s", [NT, Detail]),
    % qualifié : un appel oedipamaas:… évalue sa fermeture dans oedipamaas
    oedipamaas:garder_la_ligne(Ctx, Vs0, Item, lot_parallele:ligne_abandonnee_validee(Ctx, Vs0, R, Msg), Ligne-Mes),
    ecrire_la_ligne(Fichier, Ligne),
    compte_de_la_ligne(Ligne, Mes, Delta).

ligne_abandonnee_validee(Ctx, Vs, R, Msg, Ligne-m(erreur)) :-
    ligne_abandonnee(Ctx, Vs, R, Msg, L0),
    oedipamaas:valider_ligne(Ctx, Vs, L0, Ligne).

% comme les erreur_interne de la commande sur le chemin du noyau : les langues du document, et la déclaration de son titre
ligne_abandonnee(Ctx, Vs, R, Msg, L) :-
    oedipamaas:erreur_interne_du_document(Ctx, Vs, R, Msg, L).

identifiant_du_document(item(N, R), Texte) :-
    id_de_l_item(R, Id),
    format(string(Texte), "~q (ligne ~d de l'entrée)", [Id, N]).

% dans le pilote : la ligne d'un fils est recopiée par blocs, octet pour octet (le pilote ne la tient jamais en mémoire, quelle que
% soit sa taille), puis son compte est ajouté à celui du lot
livrer_ligne(Out, Fichier, Delta, C0, C) :-
    setup_call_cleanup(
        open(Fichier, read, In, [type(binary)]),
        setup_call_cleanup(set_stream(Out, encoding(octet)), copy_stream_data(In, Out), set_stream(Out, encoding(utf8))),
        close(In)),
    flush_output(Out),
    fusionner_comptes(Delta, C0, C).

% fusionner_comptes(+Delta, +Compte0, -Compte) : le compte du lot plus celui d'une ligne (oedipamaas:compter_ligne/4 sur un compte
% vide). Chaque champ a sa règle ; un champ inconnu (compte_initial/1 changé) est une erreur, jamais ignoré.
fusionner_comptes(Delta, C0, C) :-
    must_be(dict, Delta), must_be(dict, C0),
    dict_pairs(C0, Tag, Ps0), dict_pairs(Delta, _, Pd),
    pairs_cles(Ps0, K0), pairs_cles(Pd, Kd),
    (   K0 == Kd -> true ; throw(error(lot_parallele(comptes_differents(K0, Kd)), _)) ),
    maplist(fusionner_champ, Ps0, Pd, Ps),
    dict_pairs(C, Tag, Ps).

pairs_cles(Ps, Ks) :- maplist([K-_, K]>>true, Ps, Ks).

fusionner_champ(K-V0, K-Vd, K-V) :-
    (   regle_de_fusion(K, Regle) -> fusionner_valeur(Regle, V0, Vd, V)
    ;   throw(error(lot_parallele(champ_de_compte_inconnu(K)), _))
    ).

regle_de_fusion(documents, somme).
regle_de_fusion(erreurs, somme).
regle_de_fusion(incomplets, somme).
regle_de_fusion(incomplets_diag, somme).
regle_de_fusion(sans_description, somme).
regle_de_fusion(sans_appui, somme).
regle_de_fusion(code, maximum).
regle_de_fusion(langues, union).
regle_de_fusion(politiques, union).
regle_de_fusion(statuts, sommes_par_cle).
regle_de_fusion(ancrage, sommes_par_cle).
regle_de_fusion(omis, sommes_par_cle).
regle_de_fusion(categories, sommes_par_cle).
regle_de_fusion(couts, listes_par_phase).

fusionner_valeur(somme, A, B, C) :- C is A + B.
fusionner_valeur(maximum, A, B, C) :- C is max(A, B).
fusionner_valeur(union, A, B, C) :- sort(A, As), sort(B, Bs), ord_union(As, Bs, C).
fusionner_valeur(sommes_par_cle, A, B, C) :- foldl(ajouter_par_cle, B, A, C).
fusionner_valeur(listes_par_phase, A, B, C) :- maplist([P-V0, P-Vd, P-V]>>append(Vd, V0, V), A, B, C).

ajouter_par_cle(K-N, Ps0, Ps) :-
    (   select(K-N0, Ps0, Ps1) -> S is N0 + N, Ps = [K-S|Ps1] ; Ps = [K-N|Ps0] ).

% --- La file de travail -------------------------------------------------------------------------------------------------
%
% distribuer(+Taches, +NbFils, +Dossier, :Coder, :Abandonner, :Livrer, :Identifiant, +E0, -E, -Bilan) : au plus NbFils fils vivants ;
% chacun reçoit une tâche à la fois, la suivante dès qu'il a rendu la précédente.
%   call(Coder, Tache, Fichier, Delta)             dans un fils : écrit la sortie de la tâche dans Fichier ;
%   call(Abandonner, Tache, Causes, Fichier, Delta)  dans le pilote : la sortie d'une tâche perdue deux fois ;
%   call(Livrer, Fichier, Delta, E0, E1)           dans le pilote, une fois par tâche, dans l'ordre des tâches ; vide ses tampons
%                                                  (un fils créé ensuite ne doit hériter d'aucune écriture en attente) ;
%   call(Identifiant, Tache, Texte)                le nom de la tâche dans les messages.
% Bilan : bilan{lus, ecrits, relances, abandonnes, pertes, fils_crees}.
% Le pilote ne doit avoir ni fil d'exécution ni alarme armée : un fils vérifie ses alarmes avant tout travail (le délai par document
% de la commande en dépend) et, sinon, tout le lot échoue.
distribuer(Taches, N, Dossier, Coder, Abandonner, Livrer, Identifiant, E0, E, Bilan) :-
    must_be(list, Taches), must_be(positive_integer, N), must_be(atom, Dossier),
    use_module(library(unix)),
    length(Taches, M),
    T =.. [taches|Taches],
    Env = env(T, M, Dossier, Coder, Abandonner, Livrer, Identifiant),
    retractall(perte_(_, _, _)),
    findall(I, between(1, M, I), File),
    empty_assoc(Vide),
    setup_call_cleanup(
        true,
        ( NF is min(N, M), creer_les_fils(NF, Env, [], Fils),
          B0 = bilan{lus: M, ecrits: 0, relances: 0, abandonnes: 0, pertes: 0, fils_crees: NF},
          boucle(Env, etat(Fils, File, Vide, Vide, 1, E0, B0), etat(Restants, _, _, _, _, E, Bilan)),
          maplist(congedier, Restants) ),
        arreter_les_fils),
    (   Bilan.ecrits =:= M -> true ; throw(error(lot_parallele(documents_non_ecrits(M, Bilan.ecrits)), _)) ).

creer_les_fils(0, _, Fils, Fils) :- !.
creer_les_fils(K, Env, Fils0, Fils) :-
    creer_fils(Env, Fils0, F),
    K1 is K - 1,
    creer_les_fils(K1, Env, [F|Fils0], Fils).

% creer_fils(+Env, +Autres, -Fils) : Fils = fils(Pid, Commandes, Reponses, libre). Le fils ferme les tubes des autres fils : sinon la
% mort d'un autre ne donnerait pas de fin de fichier au pilote.
creer_fils(Env, Autres, fils(Pid, CmdE, RepL, libre)) :-
    pipe(CmdL, CmdE), pipe(RepL, RepE),
    maplist([S]>>set_stream(S, encoding(utf8)), [CmdL, CmdE, RepL, RepE]),
    flush_output(user_output), flush_output(user_error),
    fork(P),
    (   P == child
    ->  findall(S, ( member(fils(_, C, R, _), Autres), member(S, [C, R]) ), Ss),
        fils_au_travail(Env, CmdL, RepE, [CmdE, RepL|Ss])
    ;   Pid = P,
        assertz(vivant_(Pid)),
        close(CmdL), close(RepE)
    ).

% le corps d'un fils : il ne revient JAMAIS dans le code du pilote. Il sort par exec(true) : ni les traitements de fin de Prolog
% (qui supprimeraient les fichiers temporaires du pilote, hérités), ni les tampons hérités du pilote ne sont exécutés.
% halt/1 dans un fils lève unwind(halt(_)), et l'arrêt complet (nettoyages hérités du pilote, fichiers temporaires) suivrait le
% rattrapage : le fils le dit, puis sort lui aussi par exec(true), depuis le rattrapage même.
% (la garde extérieure : même le compte rendu d'une exception qui échoue à son tour ne doit pas faire remonter dans le pilote)
fils_au_travail(Env, Commandes, Reponses, AFermer) :-
    catch(( catch(travail_du_fils(Env, Commandes, Reponses, AFermer), Ex,
                  ( signaler_exception(Reponses, Ex), quitter_le_fils )) -> true ; true ),
          _, true),
    quitter_le_fils.

quitter_le_fils :-
    catch(( flush_output(user_output), flush_output(user_error) ), _, true),      % ce que le fils a écrit (avertissements)
    catch(exec(true), _, true),
    halt(abort).

travail_du_fils(Env, Commandes, Reponses, AFermer) :-
    oublier_le_pilote,
    maplist([S]>>close(S, [force(true)]), AFermer),
    (   alarmes_operantes
    ->  boucle_du_fils(Env, Commandes, Reponses)
    ;   envoyer(Reponses, alarmes_inoperantes)
    ).

% Le fils hérite de l'état du pilote et de ses gestionnaires de signaux : il les oublie avant tout travail. Sans quoi un halt/1 dans
% un fils exécuterait le nettoyage hérité (arreter_les_fils/0) et tuerait les autres fils, et un signal reçu par un fils le ferait
% agir en pilote au lieu de mourir.
oublier_le_pilote :-
    retractall(vivant_(_)),
    retractall(perte_(_, _, _)),
    retractall(dossier_des_parties_(_)),
    retractall(chemin_emprunte_),
    retractall(pertes_a_publier_(_, _)),
    forall(signal_du_pilote(S, _), on_signal(S, _, default)).

% library(time) lance un fil d'alarmes à la première alarme ; il n'est pas copié par fork : si le pilote en avait lancé un, aucune
% alarme ne sonnerait dans le fils et le délai des documents serait sans effet, sans le dire
alarmes_operantes :-
    catch(( call_with_time_limit(0.02, sleep(1)), fail ), time_limit_exceeded, true).

boucle_du_fils(Env, Commandes, Reponses) :-
    recevoir(Commandes, Msg),
    (   ( Msg == fin ; Msg == end_of_file )
    ->  true
    ;   Msg = tache(I, Tentative),
        Env = env(T, _, Dossier, Coder, _, _, Identifiant),
        arg(I, T, Tache),
        fichier_de_la_tache(Dossier, I, Fichier),
        essai_avant(Identifiant, Tache, Tentative),
        (   call(Coder, Tache, Fichier, Delta)
        ->  envoyer(Reponses, fait(I, Delta)),
            boucle_du_fils(Env, Commandes, Reponses)
        ;   envoyer(Reponses, echec(I, "le codage du document a échoué (sans exception) dans le fils"))
        )
    ).

essai_avant(Identifiant, Tache, Tentative) :-
    (   predicate_property(lot_parallele:avant_document(_, _), number_of_clauses(C)), C > 0
    ->  call(Identifiant, Tache, Nom), ignore(avant_document(Nom, Tentative))
    ;   true
    ).

% une exception sort du codage : le fils la dit et s'arrête (le document sera relancé dans un fils neuf)
signaler_exception(Reponses, Ex) :-
    (   nonvar(Ex), Ex = error(resource_error(R), _)
    ->  format(string(M), "ressources épuisées (~q) dans le fils", [R])
    ;   format(string(M), "exception dans le fils : ~W", [Ex, [quoted(true), max_depth(8)]])
    ),
    envoyer(Reponses, echec(exception, M)).

% un message = une ligne, lue en entier par recevoir/2. (Pas read_term/3 : il laisserait la fin de ligne dans le tampon du flux,
% wait_for_input/3 donnerait alors ce fils pour prêt sans qu'il ait rien dit, et le pilote attendrait le seul fils qu'il vient de
% servir pendant que les autres restent sans tâche.)
envoyer(S, Msg) :-
    write_term(S, Msg, [quoted(true), ignore_ops(true), nl(true)]),
    flush_output(S).

% end_of_file : le tube est fermé, ou la ligne est tronquée (l'écrivain est mort en l'écrivant)
recevoir(S, Msg) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Msg = end_of_file
    ;   catch(term_string(Msg, L), error(syntax_error(_), _), Msg = end_of_file)
    ).

fichier_de_la_tache(Dossier, I, F) :- format(atom(F), "~w/~d.sortie", [Dossier, I]).

% la boucle du pilote. Etat : etat(Fils, File des tâches jamais confiées, Faites (I -> Fichier-Delta), Pertes (I -> cause de la
% première), Suivante à livrer, E, Bilan)
boucle(Env, Etat0, Etat) :-
    livrer_les_pretes(Env, Etat0, Etat1),
    Env = env(_, M, _, _, _, _, _),
    Etat1 = etat(_, _, _, _, Suivante, _, _),
    (   Suivante > M
    ->  Etat = Etat1
    ;   confier_la_file(Etat1, Etat2),
        attendre_les_reponses(Env, Etat2, Etat3),
        boucle(Env, Etat3, Etat)
    ).

livrer_les_pretes(Env, etat(Fils, File, Faites0, Pertes, Suivante, E0, B0), Etat) :-
    (   del_assoc(Suivante, Faites0, Fichier-Delta, Faites)
    ->  Env = env(_, _, _, _, _, Livrer, _),
        (   call(Livrer, Fichier, Delta, E0, E1) -> true
        ;   throw(error(lot_parallele(livraison_echouee(Fichier)), _))
        ),
        delete_file(Fichier),
        Ecrits is B0.ecrits + 1, B1 = B0.put(ecrits, Ecrits),
        S1 is Suivante + 1,
        livrer_les_pretes(Env, etat(Fils, File, Faites, Pertes, S1, E1, B1), Etat)
    ;   Etat = etat(Fils, File, Faites0, Pertes, Suivante, E0, B0)
    ).

% chaque fils libre reçoit la tâche suivante ; un fils libre quand la file est vide est congédié (sa mémoire est rendue)
confier_la_file(etat(Fils0, File0, Faites, Pertes, S, E, B), etat(Fils, File, Faites, Pertes, S, E, B)) :-
    confier_(Fils0, File0, Fils, File).

confier_([], File, [], File).
confier_([F|Fs], File0, Fils, File) :-
    F = fils(_, _, _, Etat),
    (   Etat \== libre -> Fils = [F|Fs1], confier_(Fs, File0, Fs1, File)
    ;   File0 = [I|File1] -> confier(F, I, 1, F1), Fils = [F1|Fs1], confier_(Fs, File1, Fs1, File)
    ;   congedier(F), confier_(Fs, File0, Fils, File)
    ).

% un fils mort avant de recevoir sa tâche : l'écriture échoue (tube rompu) et la fin de fichier le signale ensuite comme perdu
confier(fils(Pid, C, R, libre), I, Tentative, fils(Pid, C, R, tache(I, Tentative))) :-
    catch(envoyer(C, tache(I, Tentative)), error(io_error(_, _), _), true).

attendre_les_reponses(Env, Etat0, Etat) :-
    Etat0 = etat(Fils, _, _, _, _, _, _),
    findall(R, member(fils(_, _, R, tache(_, _)), Fils), Rs),
    (   Rs == [] -> throw(error(lot_parallele(aucun_fils_au_travail), _)) ; true ),
    wait_for_input(Rs, Prets, infinite),
    foldl(traiter_reponse(Env), Prets, Etat0, Etat).

traiter_reponse(Env, Flux, etat(Fils0, File, Faites0, Pertes, S, E, B), Etat) :-
    selectchk(fils(Pid, C, Flux, tache(I, Tentative)), Fils0, Fils1),
    recevoir(Flux, Msg),
    (   Msg = fait(I, Delta)
    ->  Env = env(_, _, Dossier, _, _, _, _),
        fichier_de_la_tache(Dossier, I, Fichier),
        put_assoc(I, Faites0, Fichier-Delta, Faites),
        Etat = etat([fils(Pid, C, Flux, libre)|Fils1], File, Faites, Pertes, S, E, B)
    ;   Msg == alarmes_inoperantes
    ->  throw(error(lot_parallele(alarmes_inoperantes), _))
    ;   ( Msg = echec(_, Cause0) -> true ; Msg == end_of_file )
    ->  enterrer(fils(Pid, C, Flux, _), Statut),
        ( nonvar(Cause0) -> Cause = Cause0 ; cause_du_statut(Statut, Cause) ),
        perdre(Env, Pid, I, Tentative, Cause, etat(Fils1, File, Faites0, Pertes, S, E, B), Etat)
    ;   throw(error(lot_parallele(reponse_inattendue(Msg, tache(I, Tentative))), _))
    ).

% la perte d'un fils sur la tâche I : dite, puis relancée dans un fils neuf (première fois) ou abandonnée (seconde)
perdre(Env, Pid, I, Tentative, Cause, etat(Fils0, File, Faites0, Pertes0, S, E, B0), etat(Fils, File, Faites, Pertes, S, E, B)) :-
    Env = env(T, _, Dossier, _, Abandonner, _, Identifiant),
    arg(I, T, Tache),
    call(Identifiant, Tache, Nom),
    ( Tentative =:= 1 -> Suite = "relancé dans un fils neuf" ; Suite = "abandonné : sa ligne est une erreur" ),
    format(user_error, "lot_parallele : fils ~d perdu sur le document ~s (tentative ~d sur 2) : ~s ; ~s~n",
           [Pid, Nom, Tentative, Cause, Suite]),
    flush_output(user_error),
    NPertes is B0.pertes + 1,
    assertz(perte_(I, Tentative, Cause)),
    (   Tentative =:= 1
    ->  put_assoc(I, Pertes0, Cause, Pertes), Faites = Faites0,
        creer_fils(Env, Fils0, Neuf0), confier(Neuf0, I, 2, Neuf), Fils = [Neuf|Fils0],
        NR is B0.relances + 1, NC is B0.fils_crees + 1,
        B = B0.put(_{pertes: NPertes, relances: NR, fils_crees: NC})
    ;   get_assoc(I, Pertes0, Cause1), Pertes = Pertes0,
        fichier_de_la_tache(Dossier, I, Fichier),
        (   call(Abandonner, Tache, [Cause1, Cause], Fichier, Delta) -> true
        ;   throw(error(lot_parallele(abandon_echoue(Nom)), _))
        ),
        put_assoc(I, Faites0, Fichier-Delta, Faites),
        NA is B0.abandonnes + 1,
        % le fils perdu est remplacé s'il reste des tâches à confier
        (   File == []
        ->  Fils = Fils0, B = B0.put(_{pertes: NPertes, abandonnes: NA})
        ;   creer_fils(Env, Fils0, Neuf), Fils = [Neuf|Fils0],
            NC is B0.fils_crees + 1,
            B = B0.put(_{pertes: NPertes, abandonnes: NA, fils_crees: NC})
        )
    ).

cause_du_statut(exited(Code), Cause) :- !,
    format(string(Cause), "fils terminé (code de sortie ~w) sans rendre le document", [Code]).
cause_du_statut(signaled(Sig), Cause) :- !,
    ( nom_du_signal(Sig, Nom) -> format(string(Cause), "fils tué par le signal ~w (~w)", [Sig, Nom])
    ; format(string(Cause), "fils tué par le signal ~w", [Sig]) ).
cause_du_statut(Statut, Cause) :- format(string(Cause), "fils arrêté : ~w", [Statut]).

nom_du_signal(1, 'SIGHUP').
nom_du_signal(2, 'SIGINT').
nom_du_signal(4, 'SIGILL').
nom_du_signal(6, 'SIGABRT').
nom_du_signal(7, 'SIGBUS').
nom_du_signal(8, 'SIGFPE').
nom_du_signal(9, 'SIGKILL').
nom_du_signal(11, 'SIGSEGV').
nom_du_signal(15, 'SIGTERM').

enterrer(fils(Pid, C, R, _), Statut) :-
    close(C, [force(true)]), close(R, [force(true)]),
    wait(Pid, Statut),
    retractall(vivant_(Pid)).

% un fils qui n'a plus rien à faire : ses lignes sont déjà rendues ; une fin anormale ici ne perd aucun document, mais elle est dite
congedier(F) :-
    F = fils(Pid, C, _, _),
    catch(envoyer(C, fin), error(io_error(_, _), _), true),
    enterrer(F, Statut),
    (   Statut == exited(0) -> true
    ;   cause_du_statut(Statut, Cause),
        format(user_error, "lot_parallele : fils ~d congédié, fin anormale : ~s (aucun document en cours)~n", [Pid, Cause])
    ).

% sur une erreur du pilote : les fils encore vivants (les siens seulement) sont arrêtés
arreter_les_fils :-
    forall(retract(vivant_(Pid)),
           ( catch(kill(Pid, kill), _, true), catch(wait(Pid, _), _, true) )).

% --- Les erreurs du pilote ----------------------------------------------------------------------------------------------

:- multifile prolog:error_message//1.
prolog:error_message(lot_parallele(alarmes_inoperantes)) -->
    [ 'lot_parallele : les alarmes ne sonnent pas dans un fils (un fil d\'alarmes existait avant le fork) : le delai par document serait sans effet' ].
prolog:error_message(lot_parallele(chemin_parallele_non_emprunte)) -->
    [ 'lot_parallele : chemin_parallele_non_emprunte : la commande n\'a pas confie ses documents a la distribution (commande remaniee ?) ; si une sortie a ete ecrite, elle l\'a ete en serie, sans le pilote' ].
prolog:error_message(lot_parallele(E)) --> { E \== chemin_parallele_non_emprunte }, [ 'lot_parallele : ~q'-[E] ].
