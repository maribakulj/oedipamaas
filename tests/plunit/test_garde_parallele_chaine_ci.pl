/*  La garde par document en série ET dans le lot parallèle, sur des documents réellement analysés (spécification « aucun
    autochargement sous délai, garde par document » du 27/12, notée SPEC : S2, A2 et amendement 2, S2.1 et S2.2). Avec la base de la CI.

    SPEC, S2.1 : « Le lot parallèle (commande_parallele.pl, lot_parallele) passe par la même garde : coder_document/6 appelle
    ligne_gardee/5 ; le pilote garde aussi la construction de ligne_abandonnee/5 (dont avec_declaration/3) : une exception là donne une
    ligne erreur_interne du document, jamais la perte du lot. Pour une même faute injectée, la ligne d'un document est la même en série
    et en parallèle (hors champs déjà propres au mode, à dire s'il y en a). »
    SPEC, S2 et A2 : toutes les lignes présentes, celle du document en faute en erreur_interne avec son id, conforme au schéma, les
    autres inchangées ; le lot continue ; code 1 ; Msg commence par « exception hors du calcul du document : » ou, pour un échec, vaut
    « la ligne du document n'a pas pu être établie (échec sans exception) ».
    SPEC, S2.2 : versions.langues rempli comme pour le document, declarations présent si le document a un titre ; si ce calcul échoue,
    absent et le message le dit.

    CHAMPS PROPRES AU MODE : aucun pour la ligne d'un document en erreur (couts_ms y est nul) : elle est comparée octet pour octet.
    Pour les autres lignes, seul couts_ms (des durées) est écarté, comme dans test_lot_parallele.pl.

    Les fautes sont injectées par injection_garde_lot.pl (voir son en-tête) ; chaque lancement note les fautes réellement déclenchées :
    un test dont la faute n'a pas agi échoue.

    PRÉREQUIS et sauts : comme test_autochargement_chaine_ci.pl (OEDIPAMAAS_CI_BASE, OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES ;
    OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec). Lot parallèle : Linux (fork).

    GÉNÉRATEUR : graine fixée 20261227 ; graine variable : OEDIPAMAAS_GRAINE_GARDE=<entier> (le test ne tourne que si elle est posée ;
    la graine est écrite sur la sortie d'erreur).  */
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- set_test_options([output(always)]).

:- prolog_load_context(directory, D), asserta(dossier_lot(D)).
:- dynamic dossier_lot/1, memo/2.

racine(R) :- dossier_lot(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

manque('OEDIPAMAAS_CI_BASE absente ou sans requetes_index.pl') :-
    \+ ( getenv('OEDIPAMAAS_CI_BASE', B), directory_file_path(B, 'requetes_index.pl', F), exists_file(F) ).
manque('OEDIPAMAAS_UDPIPE absent ou non exécutable') :- \+ ( getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute) ).
manque('OEDIPAMAAS_MODELES absent') :- \+ ( getenv('OEDIPAMAAS_MODELES', M), exists_directory(M) ).

chaine_ou_saut :-
    findall(M, manque(M), Ms),
    (   Ms == [] -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_garde_parallele_chaine_ci : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Ms]), fail
    ).

base(B) :-
    findall(M, manque(M), Ms),
    ( Ms == [] -> getenv('OEDIPAMAAS_CI_BASE', B) ; throw(error(existence_error(prerequis, Ms), _)) ).

% --- les lots --------------------------------------------------------------------------------------------------------------

% les quatre premières descriptions de la CI : le lot du contre-exemple de la revue (cx/lancer_injection.sh)
docs(revue, Docs) :-
    racine(R), directory_file_path(R, 'tests/donnees_ci/textes/descriptions.jsonl', F),
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    length(Tete, 4), append(Tete, _, Ls),
    maplist([L, D]>>atom_json_dict(L, D, []), Tete, Docs).
% des documents avec et sans titre, deux langues
docs(titres,
     [ _{id: "t1", langue: "fr", titre: "Saint Jérôme et le lion", description: "Un vieil homme dans son étude, un lion couché à ses pieds."},
       _{id: "t2", langue: "en", texte: "A young woman holds a unicorn in her lap in a walled garden.", genre: "description"},
       _{id: "t3", langue: "en", titre: "Saint George and the dragon", description: "A knight on horseback spears a dragon."},
       _{id: "t4", langue: "fr", texte: "Un berger porte un agneau sur ses épaules.", genre: "description"},
       _{id: "t5", langue: "fr", titre: "Le Berger" },
       _{id: "t6", langue: "en", texte: "Two men fight with swords.", genre: "description"} ]).

% --- un lancement -----------------------------------------------------------------------------------------------------------

% lancer(+Docs, +Mode, +Fautes, -r(Code, TextesDesLignes, Lignes, Injections, Pilote, Stderr)) ; Mode : serie | parallele(Fils)
lancer(Docs, Mode, Fautes, R) :-
    K = k(Docs, Mode, Fautes),
    (   memo(K, R) -> true ; lancer_(Docs, Mode, Fautes, R), assertz(memo(K, R)) ).

lancer_(Docs, Mode, Fautes, r(Code, Textes, Lignes, Injections, Pilote, Err)) :-
    base(B), racine(Racine), dossier_lot(DT), directory_file_path(DT, 'injection_garde_lot.pl', Lanceur),
    tmp_file(garde_lot_ci, Dir), make_directory(Dir),
    directory_file_path(Dir, 'e.jsonl', E), directory_file_path(Dir, 's.jsonl', S),
    directory_file_path(Dir, journal, J), directory_file_path(Dir, stderr, FE),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
                       forall(member(D, Docs), ( json_write_dict(O, D, [width(0)]), nl(O) )), close(O)),
    ( Mode = parallele(N) -> M = parallele, atom_number(AN, N), Args = ['--fils', AN] ; M = serie, Args = [] ),
    term_to_atom(Fautes, TF),
    setup_call_cleanup(
        open(FE, write, ES),
        ( process_create(path(swipl), [Lanceur, '--base', B, '--entree', E, '--sortie', S, '--delai-ms', '600000'|Args],
                         [ stdout(null), stderr(stream(ES)), process(Pid), cwd(Racine),
                           environment(['ARBRE'=Racine, 'JOURNAL'=J, 'MODE'=M, 'FAUTES'=TF, 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']) ]),
          process_wait(Pid, Statut) ),
        close(ES)),
    ( Statut = exit(Code) -> true ; Code = Statut ),
    read_file_to_string(FE, Err, [encoding(utf8)]),
    (   exists_file(S)
    ->  read_file_to_string(S, TS, [encoding(utf8)]), split_string(TS, "\n", "", L0), exclude(==(""), L0, Textes)
    ;   Textes = []
    ),
    maplist([T, D]>>atom_json_dict(T, D, []), Textes, Lignes),
    ( exists_file(J) -> read_file_to_terms(J, Journal, [encoding(utf8)]) ; Journal = [] ),
    ( member(pilote(Pilote), Journal) -> true ; Pilote = aucun ),
    findall(I, ( member(I, Journal), I = injecte(_, _, _) ), Injections),
    delete_directory_and_contents(Dir).

% --- les propriétés ---------------------------------------------------------------------------------------------------------

sans_couts(D0, D) :- ( del_dict(couts_ms, D0, _, D) -> true ; D = D0 ).

% le lot est complet : une ligne par document, dans l'ordre de l'entrée, et le code attendu
lot_complet(Nom, Docs, Code, r(C, _, Lignes, _, _, Err)) :-
    ( C == Code -> true ; format(user_error, "~w : code ~w (attendu ~w)~n~s~n", [Nom, C, Code, Err]) ),
    assertion(C == Code),
    maplist(id_du_document, Docs, Ids),
    maplist(id_de_la_ligne, Lignes, Vus),
    assertion(Vus == Ids).

id_du_document(D, Id) :- get_dict(id, D, Id).
id_de_la_ligne(L, Id) :- get_dict(document, L, Id).

% la faute a agi (sans quoi le test ne prouverait rien)
fautes_declenchees(Fautes, r(_, _, _, Injections, _, _)) :-
    forall(member(faute(P, Id, _), Fautes), assertion(memberchk(injecte(P, Id, _), Injections))).

ligne_de(Lignes, Id, L) :- member(L, Lignes), get_dict(document, L, Id), !.
presente(Id, Lignes) :- ligne_de(Lignes, Id, _).
% une ligne saine d'un autre lancement du même lot se retrouve inchangée (durées écartées)
inchangee(A, Lignes) :-
    get_dict(document, A, Id),
    assertion(presente(Id, Lignes)),
    ( ligne_de(Lignes, Id, B) -> sans_couts(A, A1), sans_couts(B, B1), assertion(B1 =@= A1) ; true ).

conforme(L) :-
    assertion(( oedipamaas_valide(L, Es), Es == [] )).
% le validateur du protocole, dans le processus des tests (chargé à la demande)
oedipamaas_valide(L, Es) :-
    racine(R), atom_concat(R, '/oedipamaas/socle/oedipamaas', F), use_module(F, []),
    oedipamaas:valider_sortie(L, Es).

message_attendu(lever, M) :- assertion(sub_string(M, 0, _, _, "exception hors du calcul du document : ")),
    assertion(sub_string(M, _, _, _, "injection_lot")).
message_attendu(echouer, M) :- assertion(sub_string(M, 0, _, _, "la ligne du document n'a pas pu être établie (échec sans exception)")).

% la ligne d'un document en faute : erreur_interne, son id, conforme, message de la garde, langues du document (S2.2)
ligne_en_faute(Docs, Lignes, Id, Action) :-
    member(D, Docs), D.id == Id, !,
    ligne_de(Lignes, Id, L),
    assertion(is_dict(L.erreur)),
    ( is_dict(L.erreur) -> assertion(L.erreur.code == "erreur_interne"), message_attendu(Action, L.erreur.message) ; true ),
    assertion(L.codes == null), assertion(L.complet == false),
    langues_du_document(D, L),
    conforme(L).

% S2.2 : versions.langues rempli comme pour le document
langues_du_document(D, L) :-
    get_dict(langue, D, Langue), get_dict(versions, L, Vs),
    ( get_dict(langues, Vs, Lg) -> true ; Lg = absent ),
    ( is_dict(Lg), get_dict(texte, Lg, T), get_dict(requete, Lg, Q) -> Vu = T-Q ; Vu = Lg ),
    assertion(Vu == Langue-Langue).

declarations_attendues(Docs, Lignes, Id) :-
    member(D, Docs), D.id == Id, !,
    ligne_de(Lignes, Id, L),
    (   get_dict(titre, D, T)
    ->  ( get_dict(declarations, L, Decl) -> true ; Decl = absentes ),
        assertion(Decl = _{titre: T})
    ;   assertion(\+ get_dict(declarations, L, _))
    ).

% S2.1 : la même faute, en série et en parallèle : mêmes lignes (celle en faute octet pour octet), même code
memes_lignes(Nom, Fautifs, r(CS, TS, LS, _, _, _), r(CP, TP, LP, _, _, _)) :-
    assertion(CP == CS),
    length(LS, NS), length(LP, NP), assertion(NP == NS),
    (   NP =:= NS
    ->  maplist({Nom, Fautifs}/[A, B, TA, TB]>>meme_ligne(Nom, Fautifs, A, B, TA, TB), LS, LP, TS, TP)
    ;   true
    ).

meme_ligne(Nom, Fautifs, A, B, TA, TB) :-
    sans_couts(A, A1), sans_couts(B, B1),
    (   A1 =@= B1 -> true
    ;   dict_pairs(A1, _, PA), dict_pairs(B1, _, PB),
        findall(K, ( ( member(K-V, PA), \+ ( member(K-W, PB), W =@= V ) ) ; ( member(K-_, PB), \+ memberchk(K-_, PA) ) ), Ks0),
        sort(Ks0, Ks),
        format(user_error, "~w : ~w : champs différents entre série et parallèle : ~w~n  série     ~s~n  parallèle ~s~n",
               [Nom, A.document, Ks, TA, TB])
    ),
    assertion(A1 =@= B1),
    ( memberchk(A.document, Fautifs) -> assertion(TA == TB) ; true ).

% la propriété entière pour un jeu de fautes sur des documents désignés
garde_serie_et_parallele(Nom, Docs, Fautes, Fils) :-
    lancer(Docs, serie, [], Sain), lot_complet(sain-Nom, Docs, 0, Sain),
    lancer(Docs, serie, Fautes, S), lot_complet(serie-Nom, Docs, 1, S), fautes_declenchees(Fautes, S),
    lancer(Docs, parallele(Fils), Fautes, P), lot_complet(parallele-Nom, Docs, 1, P), fautes_declenchees(Fautes, P),
    % la voie parallèle a bien été prise : les fautes ont agi dans des fils
    P = r(_, _, LP, InjP, Pilote, ErrP),
    assertion(sub_string(ErrP, _, _, _, "{\"lot_parallele\"")),
    assertion(( member(injecte(_, _, Pid), InjP), Pid \== Pilote )),
    S = r(_, _, LS, _, _, _), Sain = r(_, _, L0, _, _, _),
    findall(Id, member(faute(_, Id, _), Fautes), Ids0), sort(Ids0, Fautifs),
    forall(member(faute(_, Id, Action), Fautes), ( ligne_en_faute(Docs, LS, Id, Action), ligne_en_faute(Docs, LP, Id, Action) )),
    forall(( member(A, L0), \+ memberchk(A.document, Fautifs) ),
           inchangee(A, LS) ),
    memes_lignes(Nom, Fautifs, S, P).

% --- les tests -------------------------------------------------------------------------------------------------------------

:- begin_tests(garde_parallele_chaine_ci, [condition(user:chaine_ou_saut), timeout(900)]).

% négatif : sans faute, série et parallèle donnent les mêmes lignes, code 0, aucune erreur
test(sans_faute_les_deux_modes_sont_identiques) :-
    docs(titres, Docs),
    lancer(Docs, serie, [], S), lot_complet(serie, Docs, 0, S),
    lancer(Docs, parallele(2), [], P), lot_complet(parallele, Docs, 0, P),
    memes_lignes(sans_faute, [], S, P),
    S = r(_, _, Ls, _, _, _), forall(member(L, Ls), assertion(L.erreur == null)).

% S2.1, contre-exemple de la revue : usages_du_document/4 lève pour en-02
test(faute_dans_les_usages) :-
    docs(revue, Docs),
    garde_serie_et_parallele(usages, Docs, [faute(usages, "en-02", lever)], 2).

% S2.1, contre-exemple de la revue : avec_declaration/3 lève pour en-02 (aujourd'hui : lot parallèle perdu, code 2)
test(faute_dans_la_declaration) :-
    docs(revue, Docs),
    garde_serie_et_parallele(declaration, Docs, [faute(declaration, "en-02", lever)], 2).

% S2.1 et S2.2 : document à titre : la ligne de remplacement porte declarations et langues, dans les deux modes
test(faute_sur_un_document_a_titre) :-
    docs(titres, Docs), F = [faute(usages, "t3", lever)],
    garde_serie_et_parallele(titre, Docs, F, 2),
    lancer(Docs, serie, F, r(_, _, LS, _, _, _)), declarations_attendues(Docs, LS, "t3"),
    lancer(Docs, parallele(2), F, r(_, _, LP, _, _, _)), declarations_attendues(Docs, LP, "t3").

% S2.2, cas limite : le calcul de la déclaration échoue lui-même : declarations absent et le message le dit ; les deux modes d'accord
test(le_calcul_de_la_declaration_echoue) :-
    docs(titres, Docs), F = [faute(titre, "t1", lever)],
    garde_serie_et_parallele(calcul_du_titre, Docs, F, 2),
    forall(member(Mode, [serie, parallele(2)]),
           ( lancer(Docs, Mode, F, r(_, _, Ls, _, _, _)),
             ( ligne_de(Ls, "t1", L) -> true ; L = absente ),
             assertion(is_dict(L)),
             (   is_dict(L), is_dict(L.erreur)
             ->  assertion(\+ get_dict(declarations, L, _)),
                 assertion(sub_string(L.erreur.message, _, _, _, "claration"))
             ;   assertion(L == ligne_en_erreur)
             ) )).

% S2.1, cas limite : les autres points de D2 et l'échec sans exception, chacun sur un document différent du même lot, premier et
% dernier compris
test(plusieurs_points_dans_un_lot) :-
    docs(titres, Docs),
    garde_serie_et_parallele(points, Docs,
                             [faute(lecture, "t1", lever), faute(validation, "t2", lever), faute(document, "t4", lever),
                              faute(usages, "t6", echouer)], 3).

% S2.1, pilote : le document est abandonné (ses deux fils tués) : la ligne abandonnée est établie (témoin : sans autre faute, le lot
% est complet et la ligne du document à titre porte sa déclaration)
test(abandon_sans_autre_faute) :-
    docs(titres, Docs), F = [faute(fils, "t3", lever)],
    lancer(Docs, parallele(2), F, R), lot_complet(abandon, Docs, 1, R), fautes_declenchees(F, R),
    R = r(_, _, Ls, _, _, _),
    ( ligne_de(Ls, "t3", L) -> true ; L = absente ),
    assertion(is_dict(L)),
    ( is_dict(L) -> assertion(L.erreur.code == "erreur_interne"), declarations_attendues(Docs, Ls, "t3"), conforme(L) ; true ).

% S2.1 : « le pilote garde aussi la construction de ligne_abandonnee/5 (dont avec_declaration/3) : une exception là donne une ligne
% erreur_interne du document, jamais la perte du lot »
% La faute de `declaration` peut être absorbée par la garde propre à la déclaration : ce test ne prouve pas à lui seul la garde de la
% construction entière, prouvée par le suivant.
test(abandon_et_faute_dans_le_pilote, [forall(member(Id, ["t3", "t1", "t6"]))]) :-
    docs(titres, Docs), F = [faute(fils, Id, lever), faute(declaration, Id, lever)],
    lancer(Docs, parallele(2), F, R), lot_complet(abandon_et_faute, Docs, 1, R),
    R = r(_, _, Ls, Injections, Pilote, _),
    assertion(memberchk(injecte(fils, Id, _), Injections)),
    lancer(Docs, serie, [], r(_, _, L0, _, _, _)),
    (   ligne_de(Ls, Id, L)
    ->  assertion(L.erreur.code == "erreur_interne"), assertion(L.codes == null), conforme(L),
        forall(( member(A, L0), \+ get_dict(document, A, Id) ), inchangee(A, Ls) ),
        % pour un document à titre, la construction de la ligne abandonnée passe par la déclaration : la faute a agi dans le pilote
        ( memberchk(Id, ["t1", "t3"]) -> assertion(memberchk(injecte(declaration, Id, Pilote), Injections)) ; true )
    ;   assertion(presente(Id, Ls))
    ).

% S2.1 (point K1 de la revue de contrôle) : la faute est propre au document, perd ses fils et fait aussi lever, ou échouer, la
% validation de sa ligne abandonnée dans le pilote : ligne erreur_interne du document, lot complet, code 1. La faute de `validation`
% n'agit qu'une fois par processus : les fils sont tués avant de coder, elle agit dans le pilote, et la ligne de remplacement passe.
% Hors propriété : une faute qui casse aussi la ligne de remplacement (perte visible, code 2). Cas limites : premier document (t1),
% dernier (t6, sans titre), document du milieu (t3, à titre).
test(abandon_et_validation_dans_le_pilote,
     [forall(( member(Id, ["t3", "t1", "t6"]), member(Action, [lever, echouer]) ))]) :-
    docs(titres, Docs), F = [faute(fils, Id, lever), faute(validation, Id, Action)],
    lancer(Docs, parallele(2), F, R), lot_complet(abandon_et_validation-Id-Action, Docs, 1, R),
    R = r(_, _, Ls, Injections, Pilote, _),
    assertion(memberchk(injecte(fils, Id, _), Injections)),
    assertion(memberchk(injecte(validation, Id, Pilote), Injections)),
    (   ligne_de(Ls, Id, _)
    ->  ligne_en_faute(Docs, Ls, Id, Action),
        declarations_attendues(Docs, Ls, Id),
        lancer(Docs, serie, [], r(_, _, L0, _, _, _)),
        forall(( member(A, L0), \+ get_dict(document, A, Id) ), inchangee(A, Ls))
    ;   assertion(presente(Id, Ls))
    ).

% propriété générale, graine fixée : un document, un point, une action et un nombre de fils tirés
test(fautes_tirees_graine_fixee) :-
    fautes_tirees(20261227, 3).

test(fautes_tirees_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_GARDE', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_GARDE', A), atom_number(A, Graine),
    format(user_error, "test_garde_parallele_chaine_ci : graine ~w (OEDIPAMAAS_GRAINE_GARDE=~w la rejoue)~n", [Graine, Graine]),
    fautes_tirees(Graine, 3).

:- end_tests(garde_parallele_chaine_ci).

% --- le générateur -----------------------------------------------------------------------------------------------------------

% la lecture n'a lieu que pour un document dont le calcul a réussi et qui a un texte de figure : t5 (titre seul) n'en a pas
cas_tire(Action, c(Id, P, Action, Fils)) :-
    docs(titres, Docs), maplist(id_du_document, Docs, Ids),
    random_member(Id, Ids),
    ( Id == "t5" -> Points = [usages, declaration, document, validation] ; Points = [usages, declaration, document, validation, lecture] ),
    random_member(P, Points),
    random_between(1, 3, Fils).

% les deux actions sont toujours représentées (tirage stratifié) ; la troisième et les suivantes sont tirées
actions_tirees(N, Actions) :-
    Reste is N - 2,
    findall(A, ( between(1, Reste, _), random_member(A, [lever, echouer]) ), As),
    random_permutation([lever, echouer|As], Actions).

fautes_tirees(Graine, N) :-
    set_random(seed(Graine)),
    actions_tirees(N, Actions),
    maplist(cas_tire, Actions, Cas),
    docs(titres, Docs),
    forall(member(c(Id, P, A, F), Cas),
           ( format(user_error, "cas tiré : graine ~w : faute(~w, ~w, ~w), ~w fils~n", [Graine, P, Id, A, F]),
             garde_serie_et_parallele(tire(Graine, P, Id, A), Docs, [faute(P, Id, A)], F) )).
