/*  Le lot parallèle par fork (socle/lot_parallele.pl, docs/LOT_PARALLELE.md).

    Sans base ni K :
      - la file de travail (distribuer/10) avec un travail factice : ordre de sortie, comptes, entrée vide, un seul document,
        fils tué, fils mort deux fois, mémoire épuisée, sortie anormale, codage qui échoue, alarmes inopérantes ;
      - la recopie d'une ligne de 100 Mo sous une pile de 32 Mo, et la fusion des comptes comparée à compter_ligne/4 ;
      - le pilote entier contre la commande, sur un lot de lignes refusées à l'entrée (ni base ni analyseur ne sont alors
        chargés) : mêmes lignes, même manifeste hors durées, mêmes refus d'usage ; SORTIE.pertes.json ; une commande remaniée qui
        n'emprunte plus la distribution fait échouer le pilote ; SIGHUP, SIGINT et SIGTERM au pilote.
    Avec la base (OEDIPAMAAS_BASE, qui doit avoir requetes_index.pl ; OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES ; OEDIPAMAAS_K facultatif) : série et parallèle sur
    quelques phrases, et un fils tué en plein codage ; sautés sinon, comme les autres tests de bout en bout. */
:- use_module('../../oedipamaas/socle/lot_parallele').
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(crypto)).
:- use_module(library(unix)).
:- encoding(utf8).

ici(D) :- source_file(ici(_), F), file_directory_name(F, D).

socle(P, F) :- ici(D), format(atom(F), '~w/../../oedipamaas/socle/~w', [D, P]).

% --- un travail factice -------------------------------------------------------------------------------------------------
% la tâche t(Nom, Attente) : attend, puis écrit « Nom » ; le compte est n(1, 0)
coder_factice(t(Nom, S), F, n(1, 0)) :- sleep(S), ecrire(F, Nom).
abandonner_factice(t(Nom, _), Causes, F, n(0, 1)) :-
    format(string(T), "abandon ~w ~q", [Nom, Causes]), ecrire(F, T).
livrer_factice(F, n(A, B), e(Ls, A0, B0), e([L|Ls], A1, B1)) :-
    read_file_to_string(F, L0, [encoding(utf8)]), split_string(L0, "", "\n", [L]),
    A1 is A0 + A, B1 is B0 + B.
identifiant_factice(t(Nom, _), Nom).

ecrire(F, T) :- setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w~n", [T]), close(S)).

% Coder : le but du codage (par défaut coder_factice)
lancer_factice(Taches, N, Lignes, Comptes, Bilan) :- lancer_factice(Taches, N, coder_factice, Lignes, Comptes, Bilan).
lancer_factice(Taches, N, Coder, Lignes, A-B, Bilan) :-
    tmp_file(parties, Dossier), make_directory(Dossier),
    distribuer(Taches, N, Dossier, Coder, abandonner_factice, livrer_factice, identifiant_factice, e([], 0, 0), e(Rs, A, B), Bilan),
    reverse(Rs, Lignes),
    directory_files(Dossier, Fs0), subtract(Fs0, ['.', '..'], Restes), assertion(Restes == []),
    delete_directory(Dossier),
    % aucun fils ne reste (ni vivant ni zombie)
    assertion(aucun_fils_restant).

aucun_fils_restant :-
    current_prolog_flag(pid, Moi),
    format(atom(F), '/proc/~w/task/~w/children', [Moi, Moi]),
    read_file_to_string(F, S, []), split_string(S, " \n", " \n", [""]).

% quatre tâches dont les premières sont les plus lentes : l'ordre de fin n'est pas l'ordre d'entrée
taches([t("t1", 0.3), t("t2", 0.2), t("t3", 0.05), t("t4", 0.0), t("t5", 0.1), t("t6", 0.0)]).
noms(["t1", "t2", "t3", "t4", "t5", "t6"]).

% le point d'essai : à la tentative T du document Nom, faire But
avec_essai(Clauses, But) :-
    setup_call_cleanup(maplist([(Nom-T)-B]>>assertz((lot_parallele:avant_document(Nom, T) :- B)), Clauses),
                       But,
                       retractall(lot_parallele:avant_document(_, _))).

tuer :- current_prolog_flag(pid, P), kill(P, kill), sleep(5).
sortir_anormalement :- exec(sh('-c', 'exit 7')).
epuiser_la_memoire :- set_prolog_flag(stack_limit, 8388608), grossir([x]).
grossir(L) :- append(L, L, L2), grossir(L2).

% timeout(0) : plunit borne chaque test par call_with_time_limit/2, qui lance le fil d'alarmes dans le processus des tests ; les fils
% créés ensuite par fork auraient des alarmes muettes, et la file de travail le refuse (test alarmes_inoperantes_refusees)
:- begin_tests(file_de_travail, [timeout(0)]).

test(ordre_et_comptes, [forall(member(N-NF, [1-1, 2-2, 3-3, 8-6])), true(R == ok)]) :-
    taches(Ts), noms(Attendu),
    lancer_factice(Ts, N, Lignes, Comptes, B),
    assertion(Lignes == Attendu), assertion(Comptes == 6-0),
    assertion(B == bilan{lus: 6, ecrits: 6, relances: 0, abandonnes: 0, pertes: 0, fils_crees: NF}),
    R = ok.

test(entree_vide, [true(B == bilan{lus: 0, ecrits: 0, relances: 0, abandonnes: 0, pertes: 0, fils_crees: 0})]) :-
    lancer_factice([], 3, Lignes, _, B), assertion(Lignes == []).

test(un_seul_document, [true(B == bilan{lus: 1, ecrits: 1, relances: 0, abandonnes: 0, pertes: 0, fils_crees: 1})]) :-
    lancer_factice([t("seul", 0)], 3, Lignes, _, B), assertion(Lignes == ["seul"]).

test(fils_tue_puis_relance, [forall(member(N, [1, 2, 3])), true(Lignes == Attendu)]) :-
    taches(Ts), noms(Attendu),
    avec_essai([("t2"-1)-tuer], lancer_factice(Ts, N, Lignes, Comptes, B)),
    assertion(Comptes == 6-0),
    assertion(B.pertes == 1), assertion(B.relances == 1), assertion(B.abandonnes == 0), assertion(B.ecrits == 6).

% un fils occupé à un document lent ne retient pas les autres : « le suivant dès qu'un fils a fini ». Le fils qui a rendu t1 reçoit
% la tâche lente ; pendant ce temps l'autre (ou les deux autres) doit faire TOUTES les tâches suivantes
test(un_document_lent_ne_retient_pas_la_file, [forall(member(N, [2, 3]))]) :-
    findall(t(Nom, 0.02), ( between(5, 14, I), format(string(Nom), "t~d", [I]) ), Rapides),
    % t1 rapide, les autres premières tâches plus lentes que lui : la tâche « lente » (la N+1e) va au fils de t1
    ( N == 2 -> Tete = [t("t1", 0.0), t("t2", 0.5), t("lente", 3.0)]
    ; Tete = [t("t1", 0.0), t("t2", 0.5), t("t3", 0.5), t("lente", 3.0)] ),
    append(Tete, Rapides, Taches),
    lancer_factice(Taches, N, coder_avec_pid, Lignes, _, _),
    maplist([L, Nom-P]>>( split_string(L, " ", "", [Nom, P]) ), Lignes, Paires),
    memberchk("lente"-Lent, Paires),
    findall(Nom, ( member(Nom-Lent, Paires) ), DuFilsLent),
    assertion(DuFilsLent == ["t1", "lente"]).

% mort deux fois sur le même document : sa ligne est celle de l'abandon (avec les deux causes), le lot continue
test(deux_pertes_abandon, [forall(member(N, [1, 2, 3]))]) :-
    taches(Ts),
    avec_essai([("t2"-1)-tuer, ("t2"-2)-tuer], lancer_factice(Ts, N, Lignes, Comptes, B)),
    Lignes = [L1, L2, L3, L4, L5, L6],
    assertion([L1, L3, L4, L5, L6] == ["t1", "t3", "t4", "t5", "t6"]),
    assertion(sub_string(L2, _, _, _, "abandon t2")),
    assertion(aggregate_all(count, sub_string(L2, _, _, _, "signal 9 (SIGKILL)"), 2)),
    assertion(Comptes == 5-1),
    assertion(B.pertes == 2), assertion(B.relances == 1), assertion(B.abandonnes == 1), assertion(B.ecrits == 6).

test(dernier_document_abandonne_et_premier) :-
    taches(Ts),
    avec_essai([("t1"-1)-tuer, ("t1"-2)-tuer, ("t6"-1)-tuer, ("t6"-2)-tuer], lancer_factice(Ts, 2, Lignes, Comptes, B)),
    assertion(length(Lignes, 6)), assertion(Comptes == 4-2), assertion(B.pertes == 4), assertion(B.abandonnes == 2).

test(memoire_epuisee_puis_relance) :-
    taches(Ts), noms(Attendu),
    avec_essai([("t3"-1)-epuiser_la_memoire], lancer_factice(Ts, 2, Lignes, _, B)),
    assertion(Lignes == Attendu), assertion(B.pertes == 1).

test(memoire_epuisee_deux_fois_cause_dite) :-
    avec_essai([("t"-_)-epuiser_la_memoire], lancer_factice([t("t", 0)], 2, [L], _, _)),
    assertion(sub_string(L, _, _, _, "ressources épuisées")).

test(sortie_anormale_cause_dite) :-
    avec_essai([("t"-_)-sortir_anormalement], lancer_factice([t("t", 0), t("u", 0)], 2, [L, U], _, B)),
    assertion(sub_string(L, _, _, _, "code de sortie 7")), assertion(U == "u"), assertion(B.abandonnes == 1).

test(codage_qui_echoue) :-
    lancer_factice([t("a", 0), t("b", 0)], 1, coder_qui_echoue_sur("a"), [A, B0], _, B),
    assertion(sub_string(A, _, _, _, "sans exception")), assertion(B0 == "b"), assertion(B.abandonnes == 1).

test(codage_qui_leve) :-
    lancer_factice([t("a", 0), t("b", 0)], 2, coder_qui_leve_sur("a"), [A, B0], _, _),
    assertion(sub_string(A, _, _, _, "exception dans le fils")), assertion(B0 == "b").

% halt/1 dans un fils : il hérite du setup_call_cleanup du pilote ; son frère, créé avant lui et encore au travail, n'est pas tué
test(halt_dans_un_fils_ne_tue_pas_les_autres) :-
    avec_essai([("halteur"-1)-halt(0)],
               lancer_factice([t("halteur", 0), t("innocent", 1.0)], 2, Lignes, Comptes, B)),
    assertion(Lignes == ["halteur", "innocent"]), assertion(Comptes == 2-0),
    assertion(B.pertes == 1), assertion(B.relances == 1), assertion(B.abandonnes == 0).

% aucun fils ne garde la liste des fils du pilote (ses frères créés avant lui), ni les pertes déjà vues
test(le_fils_oublie_l_etat_du_pilote) :-
    avec_essai([("a"-1)-tuer],
               lancer_factice([t("a", 0), t("b", 0.2), t("c", 0.2), t("d", 0.2)], 3, coder_avec_etat, Lignes, _, B)),
    assertion(Lignes == ["a 0 0", "b 0 0", "c 0 0", "d 0 0"]), assertion(B.pertes == 1).

% une erreur du pilote arrête ses fils
test(erreur_du_pilote_arrete_les_fils) :-
    tmp_file(parties, Dossier), make_directory(Dossier),
    catch(distribuer([t("a", 0), t("b", 20)], 2, Dossier, coder_factice, abandonner_factice, livrer_qui_leve,
                     identifiant_factice, e([], 0, 0), _, _), panne, true),
    delete_directory_and_contents(Dossier),
    assertion(aucun_fils_restant).

% un fil d'alarmes existant dans le pilote rendrait les délais muets dans les fils : tout le lot échoue, explicitement
% (dans un processus à part : ce fil resterait dans celui des tests)
test(alarmes_inoperantes_refusees) :-
    socle('lot_parallele.pl', M),
    format(string(G), "use_module('~w'), use_module(library(time)), call_with_time_limit(1, true), tmp_file(p, D), make_directory(D), catch(distribuer([a], 1, D, [_,_,_]>>true, [_,_,_,_]>>true, [_,_,_,_]>>true, [_,X]>>(X=\"a\"), 0, _, _), error(E, _), true), print(E), nl", [M]),
    lancer_swipl(['-g', G, '-t', halt], [], Code, Sortie, _),
    assertion(Code == 0), assertion(sub_string(Sortie, _, _, _, "alarmes_inoperantes")).

:- end_tests(file_de_travail).

coder_avec_pid(t(Nom, S), F, n(1, 0)) :-
    sleep(S), current_prolog_flag(pid, P), format(string(L), "~w ~d", [Nom, P]), ecrire(F, L).

coder_avec_etat(t(Nom, S), F, n(1, 0)) :-
    sleep(S), aggregate_all(count, lot_parallele:vivant_(_), V), aggregate_all(count, lot_parallele:perte_(_, _, _), P),
    format(string(L), "~w ~d ~d", [Nom, V, P]), ecrire(F, L).

coder_qui_echoue_sur(N, t(M, S), F, D) :- M \== N, coder_factice(t(M, S), F, D).
coder_qui_leve_sur(N, t(M, S), F, D) :- ( M == N -> throw(panne_du_codage) ; coder_factice(t(M, S), F, D) ).
livrer_qui_leve(_, _, _, _) :- throw(panne).

% --- la recopie et les comptes -------------------------------------------------------------------------------------------

:- begin_tests(lot_parallele_comptes, [timeout(0)]).

% une ligne de 100 Mo (avec des caractères non ASCII) recopiée octet pour octet dans un fil limité à 32 Mo de pile : le pilote ne la
% tient jamais en mémoire
test(ligne_de_100_mo_recopiee_sans_la_charger) :-
    tmp_file(ligne, F), tmp_file(sortie, S),
    length(Cs, 65536), maplist(=(0'é), Cs), atom_codes(Bloc, Cs),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(between(1, 800, _), write(O, Bloc)), close(O)),
    size_file(F, Taille), assertion(Taille > 100_000_000),
    oedipamaas:compte_initial(C0),
    thread_create(( setup_call_cleanup(open(S, write, Out, [encoding(utf8)]),
                                       lot_parallele:livrer_ligne(Out, F, C0, C0, _), close(Out)) ),
                  Id, [stack_limit(33554432)]),
    thread_join(Id, Etat),
    crypto_file_hash(F, H1, [algorithm(sha256), encoding(octet)]),
    crypto_file_hash(S, H2, [algorithm(sha256), encoding(octet)]),
    delete_file(F), delete_file(S),
    assertion(Etat == true), assertion(H1 == H2).

% la somme des comptes d'une ligne = le compte cumulé de la commande (oedipamaas:compter_ligne/4), champ par champ
test(fusion_egale_au_cumul_de_la_commande, [forall(member(Ordre, [directe, inverse]))]) :-
    lignes_essai(Ls0), ( Ordre == directe -> Ls = Ls0 ; reverse(Ls0, Ls) ),
    oedipamaas:compte_initial(Zero),
    foldl(cumuler_comme_la_commande, Ls, Zero, Serie),
    foldl(cumuler_par_le_pilote, Ls, Zero, Lot),
    forme(Serie, FS), forme(Lot, FL),
    assertion(FS == FL),
    assertion(Serie.documents == 4), assertion(Serie.erreurs == 1), assertion(Serie.incomplets == 1).

test(champ_inconnu_refuse, [error(lot_parallele(champ_de_compte_inconnu(nouveau)), _)]) :-
    oedipamaas:compte_initial(C0), C1 = C0.put(nouveau, 0),
    lot_parallele:fusionner_comptes(C1, C1, _).

test(champs_differents_refuses, [error(lot_parallele(comptes_differents(_, _)), _)]) :-
    oedipamaas:compte_initial(C0), C1 = C0.put(nouveau, 0),
    lot_parallele:fusionner_comptes(C1, C0, _).

% tout champ de compte_initial/1 a une règle de fusion
test(tous_les_champs_ont_une_regle) :-
    oedipamaas:compte_initial(C0), dict_pairs(C0, _, Ps),
    forall(member(K-_, Ps), assertion(lot_parallele:regle_de_fusion(K, _))).

:- end_tests(lot_parallele_comptes).

cumuler_comme_la_commande(L-M, A0, A) :- oedipamaas:compter_ligne(L, M, A0, A).
cumuler_par_le_pilote(L-M, A0, A) :-
    oedipamaas:compte_initial(Zero), oedipamaas:compter_ligne(L, M, Zero, D), lot_parallele:fusionner_comptes(D, A0, A).

% l'ordre des listes du compte est sans effet (le manifeste les trie) : comparaison des formes triées
forme(C, F) :-
    dict_pairs(C, _, Ps),
    maplist([K-V0, K-V]>>( K == couts -> maplist([P-Vs0, P-Vs]>>msort(Vs0, Vs), V0, V) ; is_list(V0) -> msort(V0, V) ; V = V0 ), Ps, F).

lignes_essai([
    _{erreur: null, interruption: null, complet_diagnostic: true,
      codes: [_{satisfaction: _{statut: "conditionnel"}, usage: _{classe: "a", raison: "r"},
                categorie: _{classe: "exploratoire_non_qualifie", raison: "r", strate: null}},      % 1.10 : un code écrit a sa catégorie
              _{satisfaction: _{statut: "etabli"}, usage: _{classe: "a", raison: "r"},
                categorie: _{classe: "etabli", raison: "r", strate: null}}],
      versions: _{langues: _{texte: "fr"}}, lecture: _{ancrage: "requis"}} - m(couts{lecture: 1.5, raisonnement: 3.0}, 4.0),
    _{erreur: null, interruption: _{cause: "delai"}, complet_diagnostic: false, codes: [],
      versions: _{langues: _{texte: "en"}}, lecture: _{ancrage: "par_construction"},
      usages_filtres: _{omis: omis{exploitable: 2, conditionnel: 1}}} - m(couts{lecture: 2.5}, 3.0),
    _{erreur: null, interruption: null, complet_diagnostic: false, codes: [], figure: "sans_description",
      versions: _{langues: _{texte: "fr"}}} - m(couts{lecture: 0.0}, 0.0),
    _{erreur: _{code: "erreur_interne"}, interruption: null, codes: null, versions: _{langues: null}} - m(erreur)
]).

% --- le pilote entier, sans base (lot de lignes refusées à l'entrée) ------------------------------------------------------

lancer_swipl(Args, Env, Code, Sortie, Erreurs) :-
    process_create(path(swipl), Args,
                   [stdout(pipe(O)), stderr(pipe(E)), process(P), environment(['LANG'='C.UTF-8'|Env])]),
    set_stream(O, encoding(utf8)), set_stream(E, encoding(utf8)),
    read_string(O, _, Sortie), read_string(E, _, Erreurs), close(O), close(E),
    process_wait(P, exit(Code)).

% une base factice : seul requetes_index.pl (vide) est lu par les versions d'un lot sans document valide
base_factice(B) :-
    tmp_file(base, B), make_directory(B),
    directory_file_path(B, 'requetes_index.pl', R), ecrire(R, "% vide").

entree_refusee(F) :-
    tmp_file(entree, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(L, ["{\"id\": \"a\"}", "pas du json é", "", "{\"id\": \"b\", \"texte\": \"\"}",
                                         "   ", "{\"id\": 3, \"texte\": \"x\", \"langue\": \"de\"}", "{\"texte\": 4}",
                                         "{\"id\": \"c\", \"texte\": \"x\", \"genre\": \"faux\"}"]),
                              format(S, "~s~n", [L])),
                       close(S)).

manifeste(S, M) :-
    file_name_extension(R, _, S), atom_concat(R, '.manifeste.json', F),
    setup_call_cleanup(open(F, read, I, [encoding(utf8)]), json_read_dict(I, M0), close(I)),
    dict_pairs(M0, T, Ps0), exclude([K-_]>>memberchk(K, [duree_s, couts_ms]), Ps0, Ps), dict_pairs(M, T, Ps).

deux_voies(Base, Entree, NF, Serie-MS-CodeS-OS, Par-MP-CodeP-OP, ErrP) :-
    socle('commande.pl', C), socle('commande_parallele.pl', P),
    tmp_file(serie, FS0), atom_concat(FS0, '.jsonl', FS), tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP),
    atom_number(AN, NF),
    lancer_swipl([C, '--base', Base, '--entree', Entree, '--sortie', FS], [], CodeS, OS0, _),
    lancer_swipl([P, '--base', Base, '--entree', Entree, '--sortie', FP, '--fils', AN], [], CodeP, OP0, ErrP),
    read_file_to_string(FS, Serie, [encoding(utf8)]), read_file_to_string(FP, Par, [encoding(utf8)]),
    manifeste(FS, MS), manifeste(FP, MP),
    resume(OS0, OS), resume(OP0, OP),
    atom_concat(FP, '.partiel', Partiel), assertion(\+ exists_file(Partiel)),
    file_directory_name(FP, DP), directory_files(DP, Fs),
    assertion(\+ ( member(X, Fs), atom_concat(Partiel0, _, X), file_base_name(Partiel, Partiel0) )).

% le résumé de la commande (sortie standard) sans ses durées
resume("", vide) :- !.
resume(S, R) :- atom_json_dict(S, D0, []), del_dict(ms_par_document, D0, _, D1), del_dict(chargement_ms, D1, _, R).

compte_du_pilote(Err, C) :-
    split_string(Err, "\n", "", Ls), member(L, Ls), sub_string(L, 0, _, _, "{\"lot_parallele\""), !,
    atom_json_dict(L, J, []), C = J.lot_parallele.

:- begin_tests(lot_parallele_commande, [timeout(0)]).

test(identite_serie_parallele_lignes_refusees, [forall(member(NF, [1, 2, 3]))]) :-
    base_factice(B), entree_refusee(E),
    deux_voies(B, E, NF, S-MS-CS-OS, P-MP-CP-OP, Err),
    assertion(P == S), assertion(MP =@= MS), assertion(CP == CS), assertion(OP =@= OS),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls), length(Ls, Nl), assertion(Nl == 6),
    compte_du_pilote(Err, C),
    assertion(C.documents_lus == 6), assertion(C.documents_ecrits == 6), assertion(C.documents_en_erreur == 6),
    assertion(C.fils_perdus == 0), assertion(C.fils == NF).

test(entree_vide) :-
    base_factice(B), tmp_file(vide, E), setup_call_cleanup(open(E, write, S0), true, close(S0)),
    deux_voies(B, E, 3, S-MS-CS-OS, P-MP-CP-OP, Err),
    assertion(S == ""), assertion(P == S), assertion(MP =@= MS), assertion(CP == CS), assertion(OP =@= OS),
    compte_du_pilote(Err, C), assertion(C.documents_lus == 0), assertion(C.fils_crees == 0).

% le pilote entier, un fils tué une fois sur le 2e document et deux fois sur le 4e : les lignes en série, sauf celle du 4e, qui est une
% erreur_interne du même document ; le code de sortie passe à 1
test(pertes_dans_le_pilote) :-
    base_factice(B), entree_refusee(E),
    socle('lot_parallele.pl', M), socle('commande.pl', C),
    tmp_file(chargeur, Ch0), atom_concat(Ch0, '.pl', Ch),
    format(string(Src), ":- use_module('~w').~n:- use_module(library(unix)).~ntuer :- current_prolog_flag(pid, P), kill(P, kill), sleep(5).~nlot_parallele:avant_document(Nom, 1) :- sub_string(Nom, _, _, _, \"(ligne 2 \"), user:tuer.~nlot_parallele:avant_document(Nom, _) :- sub_string(Nom, _, _, _, \"(ligne 6 \"), user:tuer.~n:- initialization(main, main).~nmain :- current_prolog_flag(argv, A), lot_parallele:main(A).~n", [M]),
    ecrire(Ch, Src),
    tmp_file(serie, FS0), atom_concat(FS0, '.jsonl', FS), tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP),
    lancer_swipl([C, '--base', B, '--entree', E, '--sortie', FS], [], _, _, _),
    lancer_swipl([Ch, '--base', B, '--entree', E, '--sortie', FP, '--fils', '2'], [], Code, _, Err),
    assertion(Code == 1),
    lignes_json(FS, LS), lignes_json(FP, LP),
    LS = [S1, S2, S3, S4, S5, S6], LP = [P1, P2, P3, P4, P5, P6],
    assertion([P1, P2, P3, P5, P6] =@= [S1, S2, S3, S5, S6]),
    assertion(P4.document == S4.document), assertion(P4.erreur.code == "erreur_interne"),
    assertion(sub_string(P4.erreur.message, _, _, _, "2 tentatives")),
    assertion(sub_string(P4.erreur.message, _, _, _, "SIGKILL")),
    oedipamaas:valider_sortie(P4, Es), assertion(Es == []),
    assertion(sub_string(Err, _, _, _, "relancé dans un fils neuf")),
    compte_du_pilote(Err, K),
    assertion(K.documents_ecrits == 6), assertion(K.documents_relances == 2), assertion(K.documents_abandonnes == 1),
    assertion(K.fils_perdus == 3),
    manifeste(FP, MP), assertion(MP.documents == 6), assertion(MP.erreurs == 6),
    % les trois pertes, dans l'ordre des lignes puis des tentatives ; la ligne 2 a été relancée avec succès, la ligne 6 abandonnée
    pertes(FP, Ps),
    assertion(length(Ps, 3)), Ps = [Q1, Q2, Q3],
    assertion([Q1.ligne, Q1.tentative, Q1.issue] == [2, 1, "relance_reussie"]),
    assertion([Q2.ligne, Q2.tentative, Q2.issue] == [6, 1, "erreur_interne"]),
    assertion([Q3.ligne, Q3.tentative, Q3.issue] == [6, 2, "erreur_interne"]),
    assertion(Q2.document == P4.document), assertion(Q3.document == P4.document),
    assertion(Q1.document == P2.document),
    forall(member(Q, Ps), assertion(sub_string(Q.cause, _, _, _, "signal 9 (SIGKILL)"))).

% sans perte, le fichier est écrit avec une liste vide et remplace celui d'un lancement précédent ; aucun fichier provisoire ne reste
test(pertes_vides_toujours_ecrites) :-
    base_factice(B), entree_refusee(E),
    socle('commande_parallele.pl', P),
    tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP), atom_concat(FP, '.pertes.json', FPe),
    ecrire(FPe, "{\"pertes\": [{\"ligne\": 1}]}"),
    forall(member(_, [premier, second]),
           ( lancer_swipl([P, '--base', B, '--entree', E, '--sortie', FP, '--fils', '2'], [], Code, _, _),
             assertion(Code == 0), pertes(FP, Ps), assertion(Ps == []) )),
    atom_concat(FPe, '.partiel', Provisoire), assertion(\+ exists_file(Provisoire)).

% un fils tué par SIGTERM (et non le pilote) est une perte comme une autre : le lot continue
test(sigterm_a_un_fils) :-
    base_factice(B), entree_refusee(E),
    chargeur_avec_essai("lot_parallele:avant_document(Nom, 1) :- sub_string(Nom, _, _, _, \"(ligne 2 \"), current_prolog_flag(pid, P), kill(P, term), sleep(5).", Ch),
    tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP),
    lancer_swipl([Ch, '--base', B, '--entree', E, '--sortie', FP, '--fils', '2'], [], Code, _, Err),
    assertion(Code == 0),
    compte_du_pilote(Err, K), assertion(K.documents_ecrits == 6), assertion(K.fils_perdus == 1),
    pertes(FP, Ps), assertion(length(Ps, 1)), Ps = [Q],
    assertion(sub_string(Q.cause, _, _, _, "signal 15 (SIGTERM)")), assertion(Q.issue == "relance_reussie").

% SIGHUP, SIGINT, SIGTERM au pilote pendant que ses fils travaillent : fils arrêtés, dossier des parties supprimé, ni sortie, ni
% manifeste, ni pertes ; code 128 + numéro du signal
test(signal_au_pilote, [forall(member(Signal-Attendu, [hup-129, int-130, term-143]))]) :-
    base_factice(B), entree_refusee(E),
    tmp_file(marques, D), make_directory(D),
    format(string(Essai), "lot_parallele:avant_document(_, _) :- current_prolog_flag(pid, P), format(atom(F), '~w/~~d', [P]), open(F, write, S), close(S), sleep(60).", [D]),
    chargeur_avec_essai(Essai, Ch),
    tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP),
    process_create(path(swipl), [Ch, '--base', B, '--entree', E, '--sortie', FP, '--fils', '2'],
                   [stdout(null), stderr(pipe(Se)), process(Pilote), environment(['LANG'='C.UTF-8'])]),
    set_stream(Se, encoding(utf8)),
    attendre_les_fils(D, 2, 600, Fils),
    atom_concat(FP, '.partiel', Partiel), atom_concat(Partiel, '.parties.', Prefixe0),
    format(atom(Dossier), "~w~d", [Prefixe0, Pilote]),
    assertion(exists_directory(Dossier)),
    process_kill(Pilote, Signal),
    process_wait(Pilote, Fin),
    assertion(Fin == exit(Attendu)),
    % avant de lire la sortie d'erreur : un fils resté vivant tiendrait le tube ouvert
    include(vivant, Fils, Vivants), assertion(Vivants == []),
    forall(member(V, Vivants), kill(V, kill)),
    read_string(Se, _, Err), close(Se),
    assertion(sub_string(Err, _, _, _, "signal")),
    assertion(\+ exists_directory(Dossier)),
    assertion(\+ exists_file(FP)),
    atom_concat(FP, '.pertes.json', Pe), assertion(\+ exists_file(Pe)),
    atom_concat(FP0, '.manifeste.json', Ma), assertion(\+ exists_file(Ma)),
    delete_directory_and_contents(D).

% une commande remaniée qui ne passe plus par parcourir/7 (la boucle en série écrite dans lancer/4) : le pilote échoue, erreur nommée.
% « intacte » : la copie non modifiée réussit (le refus vient du remaniement, non de la copie). « manifeste » : le remaniement
% contourne aussi manifeste_du_lot/9, et c'est le contrôle après executer/2 qui refuse.
test(commande_remaniee_refusee, [forall(member(Variante, [intacte, parcourir, manifeste]))]) :-
    base_factice(B), entree_refusee(E),
    commande_remaniee(Variante, Dir),
    atom_concat(Dir, '/socle/commande_parallele.pl', P),
    tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP),
    lancer_swipl([P, '--base', B, '--entree', E, '--sortie', FP, '--fils', '2'], [], Code, _, Err),
    atom_concat(FP0, '.manifeste.json', Ma), atom_concat(FP, '.pertes.json', Pe),
    (   Variante == intacte
    ->  assertion(Code == 0), assertion(exists_file(Ma)), assertion(exists_file(Pe))
    ;   assertion(Code \== 0),
        assertion(sub_string(Err, _, _, _, "chemin_parallele_non_emprunte")),
        assertion(\+ exists_file(Pe)),
        ( Variante == parcourir -> assertion(\+ exists_file(Ma)) ; true )
    ),
    delete_directory_and_contents(Dir).

test(refus, [forall(member(Args-Env-Mot,
                           [ ['--texte', 'Un lion.']-[]-"--texte",
                             ['--entree', 'e', '--sortie', 's', '--fils', '0']-[]-"--fils",
                             ['--entree', 'e', '--sortie', 's', '--fils', 'x']-[]-"--fils",
                             ['--entree', 'e', '--sortie', 's', '--fils']-[]-"--fils",
                             ['--fils', '2', '--fils=3']-[]-"répétée",
                             ['--entree', 'e', '--sortie', 's']-['OEDIPAMAAS_MESURE_ETAPES'='1']-"MESURE_ETAPES",
                             ['--entree', 'e', '--sortie', 's', '--inconnue']-[]-"option inconnue",
                             ['--fils', '2']-[]-"--entree et --sortie",
                             ['--entree', 'e', '--sortie', 's', '--raisonneur', 'historique-t1t2']-[]-"dépend du lot" ]))]) :-
    base_factice(B), socle('commande_parallele.pl', P),
    lancer_swipl([P, '--base', B|Args], Env, Code, _, Err),
    assertion(Code == 2), assertion(sub_string(Err, _, _, _, Mot)).

:- end_tests(lot_parallele_commande).

pertes(Sortie, Ps) :-
    atom_concat(Sortie, '.pertes.json', F),
    setup_call_cleanup(open(F, read, I, [encoding(utf8)]), json_read_dict(I, M), close(I)),
    Ps = M.pertes.

% un point d'entrée du pilote avec une clause du point d'essai
chargeur_avec_essai(Essai, Ch) :-
    socle('lot_parallele.pl', M),
    tmp_file(chargeur, Ch0), atom_concat(Ch0, '.pl', Ch),
    format(string(Src), ":- use_module('~w').~n:- use_module(library(unix)).~n~s~n:- initialization(main, main).~nmain :- current_prolog_flag(argv, A), lot_parallele:main(A).~n", [M, Essai]),
    ecrire(Ch, Src).

% les fils qui ont posé leur marque (un fichier nommé par leur PID) ; au plus Essais dixièmes de seconde
attendre_les_fils(D, N, Essais, Pids) :-
    directory_files(D, Fs0), subtract(Fs0, ['.', '..'], Fs),
    length(Fs, L),
    (   L >= N -> maplist(atom_number, Fs, Pids)
    ;   Essais > 0 -> sleep(0.1), E1 is Essais - 1, attendre_les_fils(D, N, E1, Pids)
    ;   throw(error(essai(fils_jamais_au_travail(L, N)), _))
    ).

vivant(Pid) :-
    format(atom(F), '/proc/~d/stat', [Pid]),
    exists_file(F),
    read_file_to_string(F, S, []),
    \+ sub_string(S, _, _, _, ") Z ").

% une copie du moteur où lancer/4 est remanié
commande_remaniee(Variante, Dir) :-
    ici(Ici), atom_concat(Ici, '/../../oedipamaas', Source),
    tmp_file(remanie, Dir), copy_directory(Source, Dir),
    atom_concat(Dir, '/socle/oedipamaas.pl', F),
    read_file_to_string(F, T0, [encoding(utf8)]),
    remanier(Variante, T0, T),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, T), close(S)).

remanier(intacte, T, T).
remanier(parcourir, T0, T) :-
    remplacer_une_fois(T0, "parcourir(Ctx, Vs, Prep, Items, ecrire_et_compter(Out), C0, Compte),",
                       "foldl(serie_remaniee(Prep, Ctx, Vs, Out), Items, C0, Compte),", T1),
    string_concat(T1, "\nserie_remaniee(Prep, Ctx, Vs, Out, Item, C0, C) :- une_ligne(Prep, Ctx, Vs, Item, Ligne-Mes), ecrire_ligne(Out, Ligne), compter_ligne(Ligne, Mes, C0, C).\n", T).
remanier(manifeste, T0, T) :-
    remanier(parcourir, T0, T1),
    remplacer_une_fois(T1, "manifeste_du_lot(Ctx, Vs, E, S, Compte, Vides, Chargement, Duree, M),",
                       "manifeste_remanie(Ctx, Vs, E, S, Compte, Vides, Chargement, Duree, M),", T2),
    remplacer_une_fois(T2, "\nmanifeste_du_lot(Ctx, Vs, Entree, Sortie, Compte, Vides, ChargementMs, Duree, M) :-",
                       "\nmanifeste_remanie(Ctx, Vs, Entree, Sortie, Compte, Vides, ChargementMs, Duree, M) :-", T3),
    string_concat(T3, "manifeste_du_lot(_, _, _, _, _, _, _, _, _).\n", T).

% la ligne visée doit exister une fois et une seule : sinon le test ne simule plus rien et échoue
remplacer_une_fois(T0, Avant, Apres, T) :-
    findall(B-A, sub_string(T0, B, _, A, Avant), Os),
    (   Os = [B-A] -> true ; throw(error(essai(ligne_introuvable_ou_repetee(Avant, Os)), _)) ),
    sub_string(T0, 0, B, _, Debut), sub_string(T0, _, A, 0, Fin),
    atomics_to_string([Debut, Apres, Fin], T).

lignes_json(F, Ls) :-
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", L0), exclude(==(""), L0, L1),
    maplist([S, D]>>atom_json_dict(S, D, []), L1, Ls).

% --- avec la base --------------------------------------------------------------------------------------------------------

% la base réelle : celle qui a l'index des requêtes (comme test_commande_04.pl)
avec_base :-
    getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', S), exists_file(S),
    getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _).

entree_phrases(F) :-
    tmp_file(entree, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(Id-L-T, ["d1"-"fr"-"Un lion couché devant une porte.",
                                              "d2"-"en"-"A woman holds a child in a garden.",
                                              "d3"-"fr"-"Saint Jérôme dans son étude, un livre ouvert.",
                                              "d4"-"en"-"Two men fight with swords."]),
                              ( json_write_dict(S, _{id: Id, langue: L, texte: T}, [width(0)]), nl(S) )),
                       close(S)).

arguments_base(['--base', Base, '--delai-ms', '600000'|K]) :-
    getenv('OEDIPAMAAS_BASE', Base),
    ( getenv('OEDIPAMAAS_K', D) -> K = ['--k', D] ; K = [] ).

sans_couts(D0, D) :- ( del_dict(couts_ms, D0, _, D) -> true ; D = D0 ).

:- begin_tests(lot_parallele_base, [condition(avec_base), timeout(0)]).

% la série, puis le parallèle avec 2 fils, dont celui du 2e document est tué PENDANT son codage (une fois) : toutes les lignes sont
% celles de la série, hors durées
test(serie_et_parallele_avec_un_fils_tue) :-
    arguments_base(A), entree_phrases(E),
    socle('lot_parallele.pl', M), socle('commande.pl', C),
    tmp_file(chargeur, Ch0), atom_concat(Ch0, '.pl', Ch),
    format(string(Src), ":- use_module('~w').~n:- use_module(library(process)).~nlot_parallele:avant_document(Nom, 1) :- sub_string(Nom, _, _, _, \"d2\"), current_prolog_flag(pid, P), format(atom(Cmd), 'sleep 0.3; kill -9 ~~w', [P]), process_create(path(sh), ['-c', Cmd], [detached(true)]).~n:- initialization(main, main).~nmain :- current_prolog_flag(argv, A), lot_parallele:main(A).~n", [M]),
    ecrire(Ch, Src),
    tmp_file(serie, FS0), atom_concat(FS0, '.jsonl', FS), tmp_file(par, FP0), atom_concat(FP0, '.jsonl', FP),
    append([C|A], ['--entree', E, '--sortie', FS], AS),
    lancer_swipl(AS, [], CodeS, _, ErrS),
    assertion(CodeS == 0), ( CodeS == 0 -> true ; format(user_error, "~s~n", [ErrS]) ),
    append([Ch|A], ['--entree', E, '--sortie', FP, '--fils', '2'], AP),
    lancer_swipl(AP, [], CodeP, _, ErrP),
    assertion(CodeP == 0), ( CodeP == 0 -> true ; format(user_error, "~s~n", [ErrP]) ),
    lignes_json(FS, LS0), lignes_json(FP, LP0), maplist(sans_couts, LS0, LS), maplist(sans_couts, LP0, LP),
    assertion(length(LS, 4)), assertion(LP =@= LS),
    compte_du_pilote(ErrP, K), assertion(K.fils_perdus == 1), assertion(K.documents_relances == 1),
    assertion(K.documents_ecrits == 4), assertion(K.documents_en_erreur == 0),
    assertion(sub_string(ErrP, _, _, _, "SIGKILL")),
    % le kill a atteint d2, et non un document suivant confié au même fils
    assertion(sub_string(ErrP, _, _, _, "sur le document \"d2\"")),
    pertes(FP, Ps), assertion(length(Ps, 1)), Ps = [Q],
    assertion([Q.document, Q.ligne, Q.tentative, Q.issue] == ["d2", 2, 1, "relance_reussie"]).

:- end_tests(lot_parallele_base).
