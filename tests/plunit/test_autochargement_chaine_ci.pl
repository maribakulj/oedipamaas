/*  Aucun autochargement sous le délai d'un document, sur la chaîne complète (spécification « aucun autochargement sous délai, garde
    par document » du 27/12, notée SPEC : S1 et critère A1). Avec la base de la CI.

    SPEC, A1 : sur la base de CI, la commande sur `descriptions_ci`, `entree_avec_fautes` et le lot `docs_delai` de test_d0_titre.pl :
    zéro autochargement pendant un délai actif (témoin externe et compteur interne), code 0, aucun document en erreur.
    S1 : l'appel se fait pour `--entree` comme pour `--texte`.
    « Aucun document en erreur » se lit, pour `entree_avec_fautes`, des documents dont l'entrée est valide : les lignes fautives de cette
    entrée donnent par construction une erreur d'entrée ; aucune ligne n'est erreur_interne ni sortie_non_conforme.

    AMENDEMENT 2, A1' (remplace A1) : « Après la résolution, AUCUN autochargement réel pendant tout le lot (toutes phases, délai actif
    ou non, baseline comprise), mesuré par le témoin externe, sur les entrées de A1, en série et en parallèle si le lot parallèle est
    disponible dans la CI. Le compteur interne reste limité aux appels sous délai (A-1). » Le témoin note la fin de la résolution
    (`resolution_faite`) : tout autochargement noté après est une faute, sous délai ou non. La propriété s'ajoute à celle de A1, qui
    reste exigée telle quelle.

    LOT PARALLÈLE DANS LA CI : disponible. Le job « chaîne complète sur extraits » tourne sous Linux (fork) avec la base de la CI et
    lance ce fichier ; la commande est `swipl oedipamaas/socle/commande_parallele.pl --base B --entree E --sortie S --fils N`
    (docs/LOT_PARALLELE.md). Le lot parallèle refuse `--texte` et la baseline : ces deux voies ne sont mesurées qu'en série.

    La commande est lancée dans un sous-processus par temoin_autochargement_delai.pl (voir son en-tête). Les lots viennent des fichiers de
    la CI et des prédicats docs_delai/1 et ecrire_entree/2 de test_d0_titre.pl (chargé dans un autre sous-processus) : rien n'est recopié.

    PRÉREQUIS (comme test_d0_titre.pl) : OEDIPAMAAS_CI_BASE (outils/ci/construire_base_ci.sh), OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES.
    OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un ÉCHEC ; sans elle, le groupe est sauté, avec un message. Le nom du fichier
    contient « chaine_ci » : le job « chaîne complète sur extraits » le lance déjà.

    GÉNÉRATEUR (propriété générale : quel que soit le lot) : graine fixée 20261227 ; graine variable :
    OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=<entier> (le test ne tourne que si elle est posée).  */
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- set_test_options([output(always)]).        % les messages de saut et les listes d'autochargements sont écrits sur la sortie d'erreur

:- prolog_load_context(directory, D), asserta(dossier_chaine(D)).
:- dynamic dossier_chaine/1, memo/2.

racine(R) :- dossier_chaine(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

manque('OEDIPAMAAS_CI_BASE absente ou sans requetes_index.pl') :-
    \+ ( getenv('OEDIPAMAAS_CI_BASE', B), directory_file_path(B, 'requetes_index.pl', F), exists_file(F) ).
manque('OEDIPAMAAS_UDPIPE absent ou non exécutable') :- \+ ( getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute) ).
manque('OEDIPAMAAS_MODELES absent') :- \+ ( getenv('OEDIPAMAAS_MODELES', M), exists_directory(M) ).

chaine_ou_saut :-
    findall(M, manque(M), Ms),
    (   Ms == [] -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_autochargement_chaine_ci : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Ms]), fail
    ).

base(B) :-
    findall(M, manque(M), Ms),
    ( Ms == [] -> getenv('OEDIPAMAAS_CI_BASE', B) ; throw(error(existence_error(prerequis, Ms), _)) ).

dossier_neuf(D) :- tmp_file(autochargement_ci, D), make_directory(D).

% --- la commande sous le témoin --------------------------------------------------------------------------------------------

% executer(+Args, +EnvSup, -r(Code, Stdout, Stderr, Journal)) : la commande (--base ajoutée), depuis la racine du dépôt
executer(Args0, EnvSup, r(Code, Out, Err, Journal)) :-
    base(B), racine(R), dossier_chaine(DT), directory_file_path(DT, 'temoin_autochargement_delai.pl', Temoin),
    dossier_neuf(Dir), directory_file_path(Dir, journal, J), directory_file_path(Dir, stderr, FE),
    setup_call_cleanup(
        open(FE, write, ES),
        ( process_create(path(swipl), [Temoin, '--base', B|Args0],
                         [ stdout(pipe(O)), stderr(stream(ES)), process(Pid), cwd(R),
                           environment(['ARBRE'=R, 'JOURNAL'=J, 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'|EnvSup]) ]),
          set_stream(O, encoding(utf8)), read_string(O, _, Out), close(O), process_wait(Pid, Statut) ),
        close(ES)),
    ( Statut = exit(Code) -> true ; Code = Statut ),
    read_file_to_string(FE, Err, [encoding(utf8)]),
    ( exists_file(J) -> read_file_to_terms(J, Journal, [encoding(utf8)]) ; Journal = [] ),
    delete_directory_and_contents(Dir).

% lot(+Nom, +Entree, +EnvSup, -r(Code, Lignes, Journal, Stderr, NbDocuments)) : un lot, lancé une fois par nom
lot(Nom, Entree, EnvSup, R) :- lot(Nom, Entree, [], EnvSup, R).
lot(Nom, _, _, _, R) :- memo(Nom, R), !.
lot(Nom, Entree, Args, EnvSup, R) :-
    dossier_neuf(Dir), directory_file_path(Dir, 's.jsonl', S),
    executer(['--entree', Entree, '--sortie', S|Args], EnvSup, r(Code, _, Err, Journal)),
    (   exists_file(S) -> lire_jsonl(S, Lignes) ; Lignes = [] ),
    racine(Racine), absolute_file_name(Entree, Abs, [relative_to(Racine)]),
    lignes_non_blanches(Abs, Ls), length(Ls, N),
    R = r(Code, Lignes, Journal, Err, N),
    assertz(memo(Nom, R)),
    delete_directory_and_contents(Dir).

lignes_non_blanches(F, Ls) :-
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", " \t\r", Ls0), exclude(==(""), Ls0, Ls).
lire_jsonl(F, Ds) :- lignes_non_blanches(F, Ls), maplist([L, D]>>atom_json_dict(L, D, []), Ls, Ds).

% le lot docs_delai de test_d0_titre.pl, écrit par ses propres prédicats
entree_docs_delai(E) :- memo(entree_docs_delai, E), !.
entree_docs_delai(E) :-
    racine(R), directory_file_path(R, 'tests/plunit/test_d0_titre.pl', T),
    dossier_neuf(Dir), directory_file_path(Dir, 'docs_delai.jsonl', E),
    format(atom(But), "load_files(user:~q, []), docs_delai(Docs), ecrire_entree(~q, Docs)", [T, E]),
    process_create(path(swipl), ['-q', '-g', But, '-t', halt],
                   [ stdout(null), stderr(null), process(Pid), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']) ]),
    process_wait(Pid, Statut),
    assertion(Statut == exit(0)), assertion(exists_file(E)),
    assertz(memo(entree_docs_delai, E)).

% --- ce que le journal dit -----------------------------------------------------------------------------------------------

% le témoin externe de A1 est celui du rapport d'enquête : les autochargements (verbose_autoload voit aussi les importations paresseuses
% des bibliothèques). Les appels à un prédicat non défini (user:exception) sont relevés à part, pour dire ce que compte le moteur : un
% sondage `predicate_property(M:But, defined)` d'un prédicat absent y passe sans être un autochargement.
sous_delai(Journal, PIs) :- findall(PI, member(auto(sous_delai, PI), Journal), PIs0), sort(PIs0, PIs).
non_definis_sous_delai(Journal, PIs) :- findall(PI, member(inconnu(sous_delai, PI), Journal), PIs0), sort(PIs0, PIs).
compteur(Journal, N) :- ( member(compteur(N0), Journal) -> N = N0 ; N = journal_sans_compteur ).

% la propriété de A1 sur un lancement : témoin externe et compteur interne
aucun_autochargement_sous_delai(Nom, Journal) :-
    sous_delai(Journal, PIs),
    ( PIs == [] -> true ; format(user_error, "~w : autochargements sous délai : ~q~n", [Nom, PIs]) ),
    compteur(Journal, N),
    non_definis_sous_delai(Journal, Inconnus),
    ( Inconnus == [] -> true
    ; format(user_error, "~w : prédicats non définis appelés ou sondés sous délai (compteur interne : ~w) : ~q~n", [Nom, N, Inconnus]) ),
    assertion(PIs == []),
    assertion(N == 0).

% la propriété de A1' sur un lancement : la résolution a eu lieu, le témoin a vu le lot jusqu'au bout, et aucun autochargement réel ne
% suit la résolution, quels que soient le délai, la phase et le processus. Le compteur interne de chaque processus qui écrit une ligne
% (les fils du lot parallèle compris) reste à zéro
aucun_autochargement_apres_la_resolution(Nom, Journal) :-
    (   append(_, [resolution_faite|Apres], Journal) -> true
    ;   format(user_error, "~w : la résolution des autochargements n'a pas été vue~n", [Nom]), Apres = []
    ),
    assertion(memberchk(resolution_faite, Journal)),
    assertion(memberchk(fin_du_lot(_), Apres)),
    findall(Ou-PI, member(auto(Ou, PI), Apres), As0), sort(As0, As),
    ( As == [] -> true ; format(user_error, "~w : autochargements après la résolution : ~q~n", [Nom, As]) ),
    assertion(As == []),
    findall(N, member(ligne_ecrite(_, N), Journal), Ns0), sort(Ns0, Ns),
    assertion(Ns == [0]).

sans_erreur_interne(Nom, Lignes) :-
    findall(Id-C-M, ( member(L, Lignes), is_dict(L.erreur), C = L.erreur.code, memberchk(C, ["erreur_interne", "sortie_non_conforme"]),
                      Id = L.document, M = L.erreur.message ), Es),
    ( Es == [] -> true ; format(user_error, "~w : documents en erreur interne : ~q~n", [Nom, Es]) ),
    assertion(Es == []).

verifier_lot(Nom, r(Code, Lignes, Journal, Err, N)) :-
    ( Code == 0 -> true ; format(user_error, "~w : code ~w~n~s~n", [Nom, Code, Err]) ),
    assertion(Code == 0),
    length(Lignes, NL), assertion(NL == N),
    sans_erreur_interne(Nom, Lignes),
    aucun_autochargement_sous_delai(Nom, Journal),
    aucun_autochargement_apres_la_resolution(Nom, Journal).

% le lot parallèle a bien réparti le travail : la ligne de compte du pilote est là, et des lignes sont écrites par des processus autres
% que le pilote (sans quoi on aurait mesuré deux fois la série)
vraiment_parallele(r(_, _, Journal, Err, N)) :-
    assertion(sub_string(Err, _, _, _, "{\"lot_parallele\"")),
    assertion(memberchk(fin_du_lot(_), Journal)),
    ( memberchk(fin_du_lot(Pilote), Journal) -> true ; Pilote = aucun ),
    findall(P, ( member(ligne_ecrite(P, _), Journal), P \== Pilote ), Ps),
    length(Ps, NbDesFils),
    assertion(NbDesFils == N).

parallele(Nom, Entree, R) :- lot(Nom, Entree, ['--fils', '3'], ['MODE'=parallele], R).
baseline(Nom, Entree, R) :- lot(Nom, Entree, ['--raisonneur', 'historique-t1t2'], [], R).

erreurs_d_entree_seulement_la_ou_prevu(Lignes) :-
    forall(( member(L, Lignes), memberchk(L.document, ["ok-1", "ok-2", "fr-1"]) ), assertion(L.erreur == null)).

% --- le générateur -----------------------------------------------------------------------------------------------------------

phrase_(fr, "Saint Jérôme dans son étude, un lion couché à ses pieds et un crâne sur la table.").
phrase_(fr, "Un vieil homme tient un couteau au-dessus d'un enfant couché sur un autel.").
phrase_(fr, "Une jeune femme tient une licorne sur ses genoux dans un jardin clos.").
phrase_(fr, "Deux bergers ne portent pas d'agneau ; peut-être un ange les regarde-t-il.").
phrase_(fr, "Selon la légende, le roi David joue de la harpe devant Saül, entouré de trois soldats.").
phrase_(fr, "Portrait de Marie de Médicis en Minerve, avec un hibou et un bouclier.").
phrase_(en, "A shepherd carries a lamb on his shoulders among the sheep beneath a tree.").
phrase_(en, "Saint Jerome in his study, with a lion lying at his feet and an open book on the desk.").
phrase_(en, "No angel is seen; the two women may be holding a basket of fruit and a serpent.").
phrase_(en, "According to the story, Judith holds the head of Holofernes beside her maid.").

delai_tire(D) :- random_member(D, [1, 2, 5, 15, 30, 60, 150, 500, 2000, 30000]).

document_tire(I, Doc) :-
    random_member(L, [fr, en]), findall(P, phrase_(L, P), Ps), random_member(T1, Ps), random_member(T2, Ps),
    ( random_between(1, 3, 1) -> format(string(T), "~s ~s", [T1, T2]) ; T = T1 ),
    delai_tire(Dl), random_member(Diag, [true, false]), atom_string(L, LS), format(string(Id), "tire-~d", [I]),
    random_member(Variante, [simple, titree, cartel, strict, usages, budget, champs]),
    O0 = _{delai_ms: Dl, diagnostic: Diag},
    variante(Variante, Id, LS, T, O0, Doc).

variante(simple, Id, L, T, O, _{id: Id, langue: L, texte: T, genre: "description", options: O}).
variante(titree, Id, L, T, O, _{id: Id, langue: L, titre: "Saint Georges et le dragon", description: T, options: O}).
variante(cartel, Id, L, T, O, _{id: Id, langue: L, texte: T, genre: G, options: O}) :- random_member(G, ["cartel", "notice", "savant", "inconnu"]).
variante(strict, Id, L, T, O, _{id: Id, langue: L, texte: T, genre: "description", options: O.put(strict, true)}).
variante(usages, Id, L, T, O, _{id: Id, langue: L, description: T, options: O.put(usages, ["appui_lexical_direct"])}).
variante(budget, Id, L, T, O, _{id: Id, langue: L, description: T, options: O.put(budget, B)}) :- random_member(B, [1, 20, 500, 100000]).
variante(champs, Id, L, T, O, _{id: Id, langue: L, description: T, options: O}).

lot_tire(Graine) :- lot_tire(Graine, serie).
lot_tire(Graine, Mode) :-
    set_random(seed(Graine)),
    findall(D, ( between(1, 30, I), document_tire(I, D) ), Docs),
    dossier_neuf(Dir), directory_file_path(Dir, 'tire.jsonl', E),
    setup_call_cleanup(open(E, write, S, [encoding(utf8)]),
                       forall(member(D, Docs), ( json_write_dict(S, D, [width(0)]), nl(S) )), close(S)),
    atomic_list_concat([tire, Mode, Graine], '_', Nom),
    ( Mode == serie -> lot(Nom, E, [], R) ; parallele(Nom, E, R), vraiment_parallele(R) ),
    R = r(_, Lignes, _, _, _),
    findall(Id-C, ( member(L, Lignes), is_dict(L.erreur), Id = L.document, C = L.erreur.code ), Erreurs),
    assertion(Erreurs == []),
    verifier_lot(Nom, R),
    delete_directory_and_contents(Dir).

% --- les tests -------------------------------------------------------------------------------------------------------------

:- begin_tests(autochargement_chaine_ci, [condition(user:chaine_ou_saut), timeout(900)]).

% A1 : le lot docs_delai de test_d0_titre.pl (délais de 1 à 2000 ms, avec et sans titre)
test(docs_delai) :-
    entree_docs_delai(E), lot(docs_delai, E, [], R), verifier_lot(docs_delai, R),
    R = r(_, Lignes, _, _, _),
    forall(member(L, Lignes), assertion(L.erreur == null)).

% A1 : les descriptions de la CI
test(descriptions_ci) :-
    lot(descriptions_ci, 'tests/donnees_ci/textes/descriptions.jsonl', [], R), verifier_lot(descriptions_ci, R),
    R = r(_, Lignes, _, _, _),
    forall(member(L, Lignes), assertion(L.erreur == null)).

% A1 : l'entrée avec fautes (erreurs d'entrée attendues, aucune erreur interne)
test(entree_avec_fautes) :-
    lot(avec_fautes, 'tests/donnees_flux/entree_avec_fautes.jsonl', [], R), verifier_lot(avec_fautes, R),
    R = r(_, Lignes, _, _, _),
    erreurs_d_entree_seulement_la_ou_prevu(Lignes).

% S1 : « pour --entree comme pour --texte »
test(mode_texte) :-
    executer(['--texte', 'A hermit prays beside a sleeping lion.', '--langue', en], [], r(Code, Out, _, Journal)),
    assertion(Code == 0),
    atom_json_dict(Out, L, []), assertion(L.erreur == null),
    aucun_autochargement_sous_delai(mode_texte, Journal),
    aucun_autochargement_apres_la_resolution(mode_texte, Journal).

% cas limite : un seul document, premier du processus, à 1 ms de délai
test(un_document_a_1_ms) :-
    dossier_neuf(Dir), directory_file_path(Dir, 'un.jsonl', E),
    setup_call_cleanup(open(E, write, S, [encoding(utf8)]),
                       ( json_write_dict(S, _{id: "un", langue: "fr", texte: "Un berger porte un agneau sur ses épaules.",
                                              genre: "description", options: _{delai_ms: 1}}, [width(0)]), nl(S) ), close(S)),
    lot(un_document, E, [], R), verifier_lot(un_document, R),
    delete_directory_and_contents(Dir).

% propriété générale, graine fixée : documents tirés (langues, genres, mode strict, options, délais)
test(lot_tire_graine_fixee) :-
    lot_tire(20261227).

test(lot_tire_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', A), atom_number(A, Graine),
    format(user_error, "test_autochargement_chaine_ci : graine ~w (OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=~w la rejoue)~n", [Graine, Graine]),
    lot_tire(Graine).

% contrôle négatif : le témoin voit les autochargements (hors délai, il y en a : sans quoi une liste vide sous délai ne prouverait rien)
test(le_temoin_voit_les_autochargements_hors_delai) :-
    lot(descriptions_ci, 'tests/donnees_ci/textes/descriptions.jsonl', [], r(_, _, Journal, _, _)),
    findall(PI, member(auto(hors_delai, PI), Journal), Hors),
    assertion(Hors \== []).

% contrôle de sensibilité : un appel non importé fait sous délai est vu par le témoin externe
test(un_appel_non_importe_sous_delai_est_vu) :-
    lot(sonde, 'tests/donnees_ci/textes/descriptions.jsonl', ['SONDE'='1'], r(_, _, Journal, _, _)),
    sous_delai(Journal, PIs),
    assertion(memberchk(temoin_sonde:empty_heap/1, PIs)).

% ... et par le compteur interne du moteur (S1, point 6), qui avertit en nommant le prédicat
test(un_appel_non_importe_sous_delai_est_compte_par_le_moteur) :-
    lot(sonde, 'tests/donnees_ci/textes/descriptions.jsonl', ['SONDE'='1'], r(_, _, Journal, Err, _)),
    compteur(Journal, N),
    assertion((integer(N), N >= 1)),
    assertion(sub_string(Err, _, _, _, "empty_heap")).

% --- A1' : le lot parallèle ---

test(parallele_docs_delai) :-
    entree_docs_delai(E), parallele(par_docs_delai, E, R), vraiment_parallele(R), verifier_lot(par_docs_delai, R),
    R = r(_, Lignes, _, _, _),
    forall(member(L, Lignes), assertion(L.erreur == null)).

test(parallele_descriptions_ci) :-
    parallele(par_descriptions, 'tests/donnees_ci/textes/descriptions.jsonl', R), vraiment_parallele(R),
    verifier_lot(par_descriptions, R),
    R = r(_, Lignes, _, _, _),
    forall(member(L, Lignes), assertion(L.erreur == null)).

test(parallele_entree_avec_fautes) :-
    parallele(par_avec_fautes, 'tests/donnees_flux/entree_avec_fautes.jsonl', R), vraiment_parallele(R),
    verifier_lot(par_avec_fautes, R),
    R = r(_, Lignes, _, _, _),
    erreurs_d_entree_seulement_la_ou_prevu(Lignes).

test(parallele_lot_tire_graine_fixee) :-
    lot_tire(20261227, parallele).

test(parallele_lot_tire_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', A), atom_number(A, Graine),
    format(user_error, "test_autochargement_chaine_ci : graine ~w (OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=~w la rejoue)~n", [Graine, Graine]),
    lot_tire(Graine, parallele).

% --- A1' : la baseline (en série ; le lot parallèle la refuse) ---
% « code 0 » et aucune erreur interne ; les autres erreurs propres à la baseline sous un délai de 1 ms ne sont pas l'objet de A1'

test(baseline_docs_delai) :-
    entree_docs_delai(E), baseline(base_docs_delai, E, R), verifier_lot(base_docs_delai, R).

test(baseline_descriptions_ci) :-
    baseline(base_descriptions, 'tests/donnees_ci/textes/descriptions.jsonl', R), verifier_lot(base_descriptions, R).

test(baseline_entree_avec_fautes) :-
    baseline(base_avec_fautes, 'tests/donnees_flux/entree_avec_fautes.jsonl', R), verifier_lot(base_avec_fautes, R).

test(baseline_mode_texte) :-
    executer(['--texte', 'A hermit prays beside a sleeping lion.', '--langue', en, '--raisonneur', 'historique-t1t2'], [],
             r(Code, Out, _, Journal)),
    assertion(Code == 0),
    atom_json_dict(Out, L, []), assertion(L.raisonneur == "historique-t1t2"),
    aucun_autochargement_sous_delai(base_texte, Journal),
    aucun_autochargement_apres_la_resolution(base_texte, Journal).

% --- A1' : contrôles de sensibilité ---
% un appel non importé fait APRÈS la résolution et HORS délai est vu (sans quoi « aucun autochargement après » ne prouverait rien)

test(un_appel_non_importe_apres_la_resolution_hors_delai_est_vu, [forall(member(Mode, [serie, parallele]))]) :-
    E = 'tests/donnees_ci/textes/descriptions.jsonl',
    ( Mode == serie -> Env = ['SONDE'=apres], Args = [] ; Env = ['SONDE'=apres, 'MODE'=parallele], Args = ['--fils', '2'] ),
    atom_concat(sonde_apres_, Mode, Nom),
    lot(Nom, E, Args, Env, r(Code, _, Journal, _, _)),
    assertion(Code == 0),
    assertion(append(_, [resolution_faite|_], Journal)),
    ( append(_, [resolution_faite|Apres], Journal) -> true ; Apres = [] ),
    assertion(memberchk(auto(hors_delai, temoin_sonde_apres:empty_heap/1), Apres)).

:- end_tests(autochargement_chaine_ci).

% --- le journal du témoin lui-même --------------------------------------------------------------------------------------------
% Non-régression : une échéance tombée pendant l'écriture d'une entrée laissait un début de ligne collé à la suivante (journal
% illisible, « Syntax error: Operator expected »). Propriété : quelle que soit l'échéance, chaque entrée est entière et aucune ne se
% perd. Sans base ni prérequis. Les délais sont des fractions de la durée mesurée d'une écriture : l'injection ne dépend pas de la
% vitesse de la machine. Générateur : graine fixée 20261227, variable OEDIPAMAAS_GRAINE_AUTOCHARGEMENT.

:- include(journal_temoin).

% avec_journal(+But) : But avec JOURNAL sur un fichier neuf, l'environnement rétabli ; call(But, Fichier)
avec_journal(But) :-
    dossier_neuf(Dir), directory_file_path(Dir, journal, J),
    ( getenv('JOURNAL', Avant) -> true ; Avant = aucun ),
    setup_call_cleanup(setenv('JOURNAL', J), call(But, J),
                       ( ( Avant == aucun -> unsetenv('JOURNAL') ; setenv('JOURNAL', Avant) ), delete_directory_and_contents(Dir) )).

% l'entrée `gros(L)`, assez longue pour que l'échéance tombe dedans, sous un délai de D secondes, puis une entrée `suivante`
entree_sous_delai(L, D, Issue, J) :-
    catch(( call_with_time_limit(D, noter(gros(L))), Issue = fini ), time_limit_exceeded, Issue = echeance),
    noter(suivante),
    read_file_to_terms(J, Termes, [encoding(utf8)]),          % lecture stricte : une ligne coupée est une erreur de syntaxe
    once(append(Gros, [suivante], Termes)),
    length(Gros, N),
    assertion(memberchk(N, [1, 2])),                          % deux fois : échéance entre l'écriture et le retour
    ( Issue == fini -> assertion(N == 1) ; true ),
    forall(member(T, Gros), assertion(T == gros(L))).

% la plus courte de trois écritures : la première d'un processus est plus lente (agrandissement des piles), et une mesure trop longue
% ferait tomber l'échéance après la fin
duree_d_une_ecriture(L, T, _) :-
    findall(D, ( between(1, 3, _), statistics(walltime, [A, _]), noter(gros(L)), statistics(walltime, [B, _]), D is (B - A) / 1000 ), Ds),
    min_list(Ds, T).

% tirer(+N, +Fraction, -Issue) : une entrée de N entiers, échéance à cette fraction de sa durée d'écriture (au moins 5 ms)
tirer(N, Fraction, Issue) :-
    numlist(1, N, L), avec_journal(duree_d_une_ecriture(L, T)),
    D is max(0.005, Fraction * T),
    avec_journal(entree_sous_delai(L, D, Issue)).

tirages_sous_delai(Graine) :-
    set_random(seed(Graine)),
    findall(N-F, ( between(1, 8, _), random_between(200000, 600000, N), random_between(5, 95, P), F is P / 100 ), Cas),
    maplist([N-F, I]>>tirer(N, F, I), Cas, Issues),
    assertion(memberchk(echeance, Issues)).                  % l'injection a agi

:- begin_tests(journal_des_temoins).

% positif : l'échéance tombe pendant l'écriture
test(echeance_pendant_l_ecriture, [forall(member(F, [0.1, 0.25, 0.5]))]) :-
    tirer(500000, F, Issue), assertion(Issue == echeance).

% négatif : sans échéance, l'entrée est écrite une seule fois
test(sans_echeance) :-
    numlist(1, 1000, L), avec_journal(entree_sous_delai(L, 60, Issue)), assertion(Issue == fini).

% cas limite : échéance au voisinage de la fin de l'écriture (avant, pendant ou après)
test(echeance_vers_la_fin_de_l_ecriture, [forall(member(F, [0.95, 1.0, 1.05]))]) :-
    tirer(500000, F, _).

test(echeances_tirees_graine_fixee) :-
    tirages_sous_delai(20261227).

test(echeances_tirees_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', A), atom_number(A, Graine),
    format(user_error, "journal_des_temoins : graine ~w (OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=~w la rejoue)~n", [Graine, Graine]),
    tirages_sous_delai(Graine).

:- end_tests(journal_des_temoins).
