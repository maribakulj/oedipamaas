/*  Tests d'acceptation des options de substitution de outils/mesure/requete_fermee.pl (--graphes, --requetes, --sens, --ecrire-graphes ;
    version 1.0 -> 1.1). Écrits d'après la spécification seule (SPEC_OUTIL.md du chantier de substitution, 26/12), sans lire l'implémentation
    des options. Tous les prédicats portent le préfixe `rfss_`. Révisés d'après l'Amendement 1 de la même spécification (26/12), cité
    A1 à A6 dans les tests concernés.

    Les valeurs attendues viennent :
      - de la spécification et de son Amendement 1 (refus code 2 avant toute écriture, sens_restriction_vide, graphe_invalide,
        inexprimable, priorités des statuts, allers-retours, restriction de sens, aussi_terme_de_la_requete, champs, manifeste,
        non-régression) ;
      - des données du K de CI, lues directement (K:sens/4, K:sous/2 ; le groupe `premisses` les contrôle) ;
      - d'appels DIRECTS au moteur nommé par la spécification (assertions:valider/2, satisfaction:satisfaire/5,
        oedipamaas:assertions_de_figure/3), jamais des sorties de l'outil ;
      - pour la non-régression, de la version 1.0 elle-même : donnees_requete_fermee_substitution/requete_fermee_1_0.reference est la copie
        exacte de outils/mesure/requete_fermee.pl au commit b5d2d087 (sha256 contrôlé), exécutée à côté de la version courante.

    LECTURES STRICTES d'un point que la spécification laisse ouvert : marquées AMB-n dans le test concerné.
      AMB-1  --graphes : une clé en trop sur une ligne est une ligne mal formée.
      AMB-2  une ligne invalide qui ne concerne aucune paire refuse quand même tout le fichier (--graphes, --requetes).
      AMB-3  des faits à variable libre sont un refus (« non analysables »), pas un graphe_invalide.
      AMB-4  des faits analysables qui ne sont pas une liste donnent graphe_invalide (assertions:valider/2 : pas_une_liste).
      AMB-5  --requetes : un corps fait des seules constructions admises mais mal formé (requetes:bien_formee/2) est refusé (code 2).
      AMB-6  --requetes : deux lignes pour le même couple (notation, langue) refusent le fichier.
      AMB-7  --requetes : une notation absente de l'index reste refusée, même si le fichier donne sa requête.
      AMB-8  --sens : un fichier illisible ou une ligne mal formée est un refus (code 2) ; tranché par A3.
      AMB-9  --sens : « absent de K » = absent des sens K:sens/4 du mot, même si le nœud existe ailleurs dans K.
      AMB-10 --sens : un mot sans aucun sens dans K, mais listé, a une intersection vide : tranché par A3 (refus du lot).
      AMB-11 --sens : les grandeurs de l'attribution (atteignant, mots_atteignants) suivent la restriction.
      AMB-12 --sens : un sens qui est un atome ('aat:...') s'écrit en chaîne JSON.
      AMB-13 --ecrire-graphes : un fichier existant n'est pas réécrit sans --ecraser.
      AMB-14 « octet pour octet » (version 1.0) se lit hors les trois champs ajoutés à chaque ligne.
      AMB-15 une option de substitution répétée est refusée (code 2), comme les options existantes.
      AMB-16 A5 : hors du cas visé (mot restreint qui est aussi le terme d'un atome), aussi_terme_de_la_requete est absent ou false.

    LIMITE : le K de CI n'a que des sens nominaux et aucun mot n'en a dans deux catégories ; la catégorie comme partie de la clé n'est
    observée que par le refus d'une restriction (categorie v) dont les sens donnés sont ceux du nom.

    UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) est requis pour tout test qui exécute l'outil jusqu'au bout : sans lui, ces groupes sont
    sautés avec un message ; les refus n'en demandent pas. Générateurs : graine 20261226, ou RFSS_GRAINE=<entier>.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(random)).
:- use_module(library(crypto)).
:- use_module('../../oedipamaas/k/connaissances_k').
:- encoding(utf8).

:- prolog_load_context(directory, D), file_directory_name(D, D1), file_directory_name(D1, R), assertz(rfss_racine(R)).
:- dynamic rfss_racine/1, rfss_base_faite/2, rfss_k_fait/1, rfss_memo/2.

% le moteur, chargé dans le processus du test pour les appels directs
rfss_charger_moteur :-
    rfss_racine(R),
    forall(member(M, [oedipamaas, assertions, satisfaction, requetes]),
           ( atomic_list_concat([R, '/oedipamaas/socle/', M], F), use_module(F, []) )).
:- initialization(rfss_charger_moteur, now).

rfss_udpipe :-
    (   getenv('OEDIPAMAAS_UDPIPE', B), B \== '', getenv('OEDIPAMAAS_MODELES', M), M \== '' -> true
    ;   format(user_error, "test_requete_fermee_substitution : SAUTÉ (OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES requis)~n", []), fail ).

rfss_graine(G) :- ( getenv('RFSS_GRAINE', A), atom_number(A, G), integer(G) -> true ; G = 20261226 ).
rfss_semer :- rfss_graine(G), set_random(seed(G)), format(user_error, "test_requete_fermee_substitution : graine ~d (RFSS_GRAINE)~n", [G]).

% un calcul fait une seule fois par processus de test
:- meta_predicate rfss_une_fois(+, 1).
rfss_une_fois(Cle, But) :-
    (   rfss_memo(Cle, _) -> true ; call(But, V), assertz(rfss_memo(Cle, V)) ).
:- meta_predicate rfss_fait(+, 1, -).
rfss_fait(Cle, But, V) :- rfss_une_fois(Cle, But), rfss_memo(Cle, V), !.

% --- les bases et le K jetables ----------------------------------------------------------------------------------------------------
rfss_dossier_donnees(subst, 'tests/plunit/donnees_requete_fermee_substitution').
rfss_dossier_donnees(spec, 'tests/plunit/donnees_requete_fermee_spec').
rfss_dossier_donnees(impl, 'tests/plunit/donnees_requete_fermee').

rfss_base(Quoi, D) :-
    (   rfss_base_faite(Quoi, D0) -> D = D0
    ;   tmp_file(rfss_base, D), make_directory_path(D),
        rfss_racine(R), rfss_dossier_donnees(Quoi, Rel), directory_file_path(R, Rel, Src),
        forall(member(F, ['iconclass.pl', 'wordnet.pl', 'ressources.pl', 'requetes_index.pl']),
               ( directory_file_path(Src, F, A), directory_file_path(D, F, B), copy_file(A, B) )),
        process_create(path(swipl), ['-g', 'maplist(qcompile, [\'iconclass.pl\', \'wordnet.pl\', \'ressources.pl\'])', '-t', halt],
                       [cwd(D), environment(['LC_ALL'='C.UTF-8']), stderr(null), process(P)]),
        process_wait(P, exit(0)),
        assertz(rfss_base_faite(Quoi, D)) ).
rfss_base(D) :- rfss_base(subst, D).

rfss_k(D) :-
    (   rfss_k_fait(D0) -> D = D0
    ;   tmp_file(rfss_k, D), rfss_racine(R),
        process_create(path(swipl), ['oedipamaas/k/construire.pl', '--config', 'oedipamaas/k/configs/ci.pl', '--sortie', D],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(null), stderr(pipe(E)), process(Pid)]),
        read_string(E, _, Err), close(E), process_wait(Pid, St),
        (   St == exit(0) -> true ; throw(rfss_k_en_echec(St, Err)) ),
        assertz(rfss_k_fait(D)) ).
rfss_charger_k :- rfss_fait(k_charge, rfss_charger_k_, _).
rfss_charger_k_(oui) :- rfss_k(D), connaissances_k:charger(D).

% --- les fichiers d'entrée ----------------------------------------------------------------------------------------------------------
rfss_ecrire(Texte, F) :-
    tmp_file(rfss_f, F), setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]), write(S, Texte), close(S)).
rfss_ligne_json(D, S) :- with_output_to(string(S0), json_write_dict(current_output, D, [width(0), null(null)])), string_concat(S0, "\n", S).
rfss_jsonl(Dicts, F) :- maplist(rfss_ligne_json, Dicts, Ls), atomics_to_string(Ls, T), rfss_ecrire(T, F).
rfss_lignes_texte(Textes, F) :- findall(L, ( member(T, Textes), string_concat(T, "\n", L) ), Ls), atomics_to_string(Ls, C), rfss_ecrire(C, F).
rfss_paires(Paires, F) :-
    findall(L, ( member(I-N, Paires), format(string(L), "~w\t~w\n", [I, N]) ), Ls),
    atomics_to_string(["id_texte\tnotation\n"|Ls], T), rfss_ecrire(T, F).
rfss_q(T, S) :- format(string(S), "~q", [T]).

% --- l'outil ------------------------------------------------------------------------------------------------------------------------
rfss_lancer_dans(Racine, Argv, Env0, Code, Err) :- rfss_lancer_dans(Racine, [], Argv, Env0, Code, Err).
% Avant : des options de swipl placées avant le script (un crochet de test posé par -g, sans toucher à l'outil)
rfss_lancer_dans(Racine, Avant, Argv, Env0, Code, Err) :-
    ( memberchk('OEDIPAMAAS_INDEX_PERIME'=_, Env0) -> Env1 = Env0 ; Env1 = ['OEDIPAMAAS_INDEX_PERIME'=accepter|Env0] ),
    append(['--stack-limit=3g'|Avant], ['outils/mesure/requete_fermee.pl'|Argv], Args),
    process_create(path(swipl), Args,
                   [cwd(Racine), environment(['LC_ALL'='C.UTF-8'|Env1]), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).
rfss_lancer(Argv, Env, Code, Err) :- rfss_racine(R), rfss_lancer_dans(R, Argv, Env, Code, Err).

% une exécution qui doit réussir : Sortie neuve
rfss_outil_base(Quoi, Paires, Docs, Extra, Env, Sortie) :-
    rfss_outil_base(Quoi, [], Paires, Docs, Extra, Env, Sortie).
rfss_outil_base(Quoi, Avant, Paires, Docs, Extra, Env, Sortie) :-
    rfss_paires(Paires, P), rfss_jsonl(Docs, E), rfss_base(Quoi, B), rfss_k(K), tmp_file(rfss_sortie, Sortie),
    rfss_racine(R),
    rfss_lancer_dans(R, Avant, [P, E, Sortie, '--base', B, '--k', K, '--k-essai'|Extra], Env, Code, Err),
    (   Code == 0 -> true
    ;   format(user_error, "outil en échec (code ~w) :~n~s~n", [Code, Err]), throw(rfss_outil_en_echec(Code)) ).
rfss_outil(Paires, Docs, Extra, Sortie) :- rfss_outil_base(subst, Paires, Docs, Extra, [], Sortie).

rfss_texte_sortie(Sortie, T) :-
    directory_file_path(Sortie, 'requete_fermee.jsonl', F), read_file_to_string(F, T, [encoding(utf8)]).
rfss_lignes_brutes(Sortie, Ls) :- rfss_texte_sortie(Sortie, T), split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0), !.
rfss_parse(L, D) :- atom_json_dict(L, D, [null(null)]).
rfss_lignes(Sortie, Ds) :- rfss_lignes_brutes(Sortie, Ls), maplist(rfss_parse, Ls, Ds).
rfss_manifeste(Sortie, M) :-
    directory_file_path(Sortie, 'MANIFESTE_requete_fermee.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M, [null(null)]), close(S)).

rfss_ligne_de(Lignes, Id, N, L) :-
    format(string(IS), "~w", [Id]), format(string(NS), "~w", [N]),
    include({IS, NS}/[X]>>( get_dict(id_texte, X, I0), get_dict(notation, X, N0), format(string(IS), "~w", [I0]), format(string(NS), "~w", [N0]) ),
            Lignes, Trouvees),
    (   Trouvees = [L] -> true ; format(user_error, "ligne ~w ~w : ~w trouvées~n", [Id, N, Trouvees]), fail ).

% « satisfait » une requête d'un seul atome : un statut établi ; « non satisfait » : inconnue, l'atome manquant
rfss_etablie(L) :- memberchk(L.statut, ["etablie", "etablie_sous_hypotheses"]).
rfss_non_satisfaite(L) :- L.statut == "inconnue", forall(member(A, L.atomes), A.satisfait == false).

rfss_essentiel(L, v(L.id_texte, L.notation, L.statut, C, A, D)) :-
    ( get_dict(complet, L, C) -> true ; C = absent ),
    ( get_dict(atomes, L, A) -> true ; A = absent ),
    ( get_dict(detail, L, D) -> true ; D = absent ).
rfss_essentiels(Sortie, Es) :- rfss_lignes(Sortie, Ls), maplist(rfss_essentiel, Ls, Es).

% le contenu d'un dossier, récursivement : [Chemin-Sha256]
rfss_etat(Dir, Etat) :-
    findall(Rel-H,
            ( directory_member(Dir, F, [recursive(true), file_type(regular), hidden(true)]),
              directory_file_path(Dir, Rel, F), crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]) ),
            E0),
    msort(E0, Etat).

% --- les refus : code 2, rien d'écrit (ni sortie, ni fichier de --ecrire-graphes), base et K intacts --------------------------------
% le refus ne doit pas venir de l'ignorance de l'option (« arguments_inconnus ») : sinon tout refus passerait sans implémentation
rfss_refus(Paires, Docs, Extra) :- rfss_refus(Paires, Docs, Extra, sans_ecriture_de_graphes).
rfss_refus(Paires, Docs, Extra, Mode) :- rfss_refus(Paires, Docs, Extra, Mode, "").
% Motif : le nom du refus que la spécification exige sur la sortie d'erreur ("" : aucun)
rfss_refus(Paires, Docs, Extra0, Mode, Motif) :-
    rfss_paires(Paires, P), rfss_jsonl(Docs, E), rfss_base(B), rfss_k(K), tmp_file(rfss_refus, S), tmp_file(rfss_graphes_refus, G),
    ( Mode == avec_ecriture_de_graphes -> append(Extra0, ['--ecrire-graphes', G], Extra) ; Extra = Extra0 ),
    rfss_etat(B, B0), rfss_etat(K, K0),
    rfss_lancer([P, E, S, '--base', B, '--k', K, '--k-essai'|Extra], [], Code, Err),
    (   Code == 2, Err \== "", \+ sub_string(Err, _, _, _, "arguments_inconnus"), once(sub_string(Err, _, _, _, Motif)),
        \+ exists_directory(S), \+ exists_file(S), \+ exists_file(G), rfss_etat(B, B0), rfss_etat(K, K0)
    ->  true
    ;   format(user_error, "refus attendu : code=~w sortie=~w graphes_ecrits=~w options=~q~n~s~n", [Code, S, G, Extra, Err]), fail ).

% --- les documents et les graphes écrits à la main -----------------------------------------------------------------------------------
rfss_doc(a, _{id: "a", description: "Une licorne est couchée.", langue: "fr"}).
rfss_doc(b, _{id: "b", description: "Un lion est couché.", langue: "fr"}).
rfss_doc(t, _{id: "t", titre: "Une licorne", langue: "fr"}).
rfss_doc(e, _{id: "e", description: "A lion and a unicorn.", langue: "en"}).
rfss_docs(Ids, Ds) :- maplist([I, D]>>rfss_doc(I, D), Ids, Ds).

% rfss_graphe(+Langue, +Texte, +Tetes, -Faits) : une entité affirmée et représentée par tête
rfss_graphe(L, Texte, Tetes, [texte(T), doc(L, description), passage(p1, 0, N)|Fs]) :-
    atom_string(Texte, T), string_length(T, N),
    findall(F, ( nth1(I, Tetes, W), atom_concat(e, I, E),
                 member(F, [entite(E, W, p1), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), Fs).
rfss_ligne_graphe(Id, Faits, _{id: Id, faits: S}) :- rfss_q(Faits, S).
rfss_graphe_de(Id, L, Texte, Tetes, D) :- rfss_graphe(L, Texte, Tetes, Fs), rfss_ligne_graphe(Id, Fs, D).
rfss_graphes(Specs, F) :-
    findall(D, ( member(g(Id, L, T, Ts), Specs), rfss_graphe_de(Id, L, T, Ts, D) ), Ds), rfss_jsonl(Ds, F).
rfss_graphes_ab(F) :-
    rfss_graphes([g("a", fr, 'Une licorne est couchée.', [licorne]), g("b", fr, 'Un lion est couché.', [lion])], F).

rfss_s(Id, L, Mot, Cat, Sens, _{id: Id, langue: L, mot: Mot, categorie: Cat, sens: Sens}).

rfss_req(N, L, Corps, _{notation: NS, langue: LS, requete: C}) :- atom_string(N, NS), atom_string(L, LS), rfss_q(Corps, C).

% les requêtes de l'index de la base de substitution, lues comme des termes (jamais chargées comme module)
rfss_index(Quoi, N, L, Su) :-
    rfss_fait(index(Quoi), rfss_lire_index(Quoi), Ts), member(requete_compilee(N, L, _, Su, _, _, _, _), Ts).
rfss_lire_index(Quoi, Ts) :-
    rfss_racine(R), rfss_dossier_donnees(Quoi, Rel), atomic_list_concat([R, '/', Rel, '/requetes_index.pl'], F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), rfss_termes(S, Ts), close(S)).
rfss_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], rfss_termes(S, R) ).

% la requête de chaque couple (notation, langue) de l'index qui a une suffisante, comme fichier --requetes
rfss_requetes_de_l_index(F) :-
    findall(D, ( rfss_index(subst, N, L, requete(N, Corps)), rfss_req(N, L, Corps, D) ), Ds), rfss_jsonl(Ds, F).

% =================================================================================================================================
:- begin_tests(rfss_premisses).

% les requêtes miniatures sont bien formées (requetes:bien_formee/2)
test(index_miniature_bien_forme) :-
    forall(rfss_index(subst, _, _, requete(N, F)), ( requetes:bien_formee(requete(N, F), E), E == [] )), !.

% les données de K sur lesquelles reposent les tests de sens : lion (en) a deux sens, l'un animal, l'autre personne
test(les_sens_de_lion_dans_le_k_de_ci) :-
    rfss_charger_k,
    findall(S, connaissances_k:sens(en, n, lion, S), S0), sort(S0, [102129165, 110265070]),
    rfss_atteint(102129165, 100015388), \+ rfss_atteint(102129165, 100007846), rfss_atteint(102129165, 100004475),
    rfss_atteint(110265070, 100007846), \+ rfss_atteint(110265070, 100015388), rfss_atteint(110265070, 100004475),
    forall(member(T, [100015388, 100007846, 100004475, 110737964]), connaissances_k:concept(T)),
    findall(S, connaissances_k:sens(fr, n, lion, S), [102129165]),
    findall(S, connaissances_k:sens(en, n, unicorn, S), U0), sort(U0, [110737964, 'aat:300379595']),
    \+ connaissances_k:sens(fr, n, dragon, _), \+ connaissances_k:sens(en, v, lion, _), \+ connaissances_k:sens(en, n, zebulonix, _),
    findall(S, connaissances_k:sens(en, n, lion, S), Tous), \+ memberchk(999999999, Tous), \+ memberchk(100007846, Tous), !.

:- end_tests(rfss_premisses).

rfss_atteint(S, T) :- rfss_montee([S], [S], Tous), memberchk(T, Tous), !.
rfss_montee([], V, V).
rfss_montee([N|F], V, R) :-
    findall(P, ( connaissances_k:sous(N, P), \+ memberchk(P, V) ), P0), sort(P0, Ps), append(V, Ps, V1), append(F, Ps, F1),
    rfss_montee(F1, V1, R).

% =================================================================================================================================
% --graphes : « Refus avant toute écriture (code 2) : fichier illisible, ligne mal formée, identifiant répété, un texte des paires sans
% ligne (pas de repli vers le graphe lu), faits non analysables. »
:- begin_tests(rfss_refus_graphes).

test(fichier_illisible, [forall(member(Cas, [inexistant, dossier]))]) :-
    ( Cas == inexistant -> G = '/nulle/part/graphes.jsonl' ; tmp_file(rfss_dir, G), make_directory_path(G) ),
    rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).

rfss_mal_formee("pas du json").
rfss_mal_formee("[1, 2]").
rfss_mal_formee("\"a\"").
rfss_mal_formee("{\"id\": \"a\"}").
rfss_mal_formee("{\"faits\": \"[]\"}").
rfss_mal_formee("{\"id\": \"a\", \"faits\": 3}").
rfss_mal_formee("{\"id\": \"a\", \"faits\": [\"texte\"]}").
rfss_mal_formee("{\"id\": \"a\", \"faits\": null}").
rfss_mal_formee("{\"id\": \"a\", \"faits\": \"[]\"").
rfss_mal_formee("{\"id\": \"a\", \"faits\": \"[]\"} {\"id\": \"b\", \"faits\": \"[]\"}").
test(ligne_mal_formee, [forall(rfss_mal_formee(L))]) :-
    rfss_lignes_texte([L], G), rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).
% AMB-1
test(cle_en_trop) :-
    rfss_graphe_de("a", fr, 'Une licorne.', [licorne], L0), rfss_jsonl([L0.put(autre, "x")], G),
    rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).

% identifiant répété : même contenu, contenus différents, et répétition d'un texte hors des paires
test(identifiant_repete, [forall(member(Cas, [identiques, differents, hors_des_paires]))]) :-
    rfss_graphe_de("a", fr, 'Une licorne.', [licorne], A1), rfss_graphe_de("a", fr, 'Une licorne.', [lion], A2),
    rfss_graphe_de("z", fr, 'Un lion.', [lion], Z),
    ( Cas == identiques -> Ls = [A1, A1] ; Cas == differents -> Ls = [A1, A2] ; Ls = [A1, Z, Z] ),
    rfss_jsonl(Ls, G), rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).

% un texte des paires sans ligne : aucun repli vers le graphe lu
test(texte_des_paires_sans_ligne, [forall(member(Cas, [fichier_vide, autre_texte, un_sur_deux, titre_seul]))]) :-
    rfss_graphe_de("a", fr, 'Une licorne est couchée.', [licorne], A), rfss_graphe_de("z", fr, 'Un lion.', [lion], Z),
    (   Cas == fichier_vide -> Ls = [], Ids = [a], Pa = ['a'-'99A(LION)']
    ;   Cas == autre_texte -> Ls = [Z], Ids = [a], Pa = ['a'-'99A(LION)']
    ;   Cas == un_sur_deux -> Ls = [A], Ids = [a, b], Pa = ['a'-'99A(LION)', 'b'-'99A(LION)']
    ;   Ls = [A], Ids = [a, t], Pa = ['a'-'99A(LION)', 't'-'99A(LICORNE)'] ),
    rfss_jsonl(Ls, G), rfss_docs(Ids, D), rfss_refus(Pa, D, ['--graphes', G]).

% faits non analysables ; « aucune variable libre admise » (AMB-3)
rfss_non_analysable("[entite(e1, lion").
rfss_non_analysable("[] []").
rfss_non_analysable("").
rfss_non_analysable("[texte(\"a\"), ]").
rfss_non_analysable("[entite(E, lion, p1)]").
rfss_non_analysable("[texte(T), doc(fr, description)]").
rfss_non_analysable("[doc(fr, description)|_]").
rfss_non_analysable("X").
rfss_non_analysable("   ").                                                                % A4
rfss_non_analysable("\n").
rfss_non_analysable("[]. [].").
test(faits_non_analysables, [forall(rfss_non_analysable(F))]) :-
    rfss_jsonl([_{id: "a", faits: F}], G), rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).
% AMB-2
test(faits_non_analysables_d_un_texte_hors_des_paires) :-
    rfss_graphe_de("a", fr, 'Une licorne.', [licorne], A), rfss_jsonl([A, _{id: "z", faits: "[entite(e1"}], G),
    rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).

% générateur : une ligne abîmée à n'importe quelle place d'un fichier complet refuse tout
test(une_ligne_abimee_n_importe_ou_refuse_tout) :-
    rfss_semer, rfss_docs([a, b], D),
    rfss_graphe_de("a", fr, 'Une licorne est couchée.', [licorne], A), rfss_graphe_de("b", fr, 'Un lion est couché.', [lion], B),
    maplist(rfss_ligne_json, [A, B], Valides0), maplist([S0, S]>>string_concat(S, "\n", S0), Valides0, Valides),
    forall(between(1, 6, _),
           ( random_between(0, 2, I), length(Av, I), once(append(Av, Ap, Valides)),
             random_member(Mauvaise, ["x", "{\"id\": \"q\"}", "{\"id\": \"q\", \"faits\": \"[entite(\"}", "{\"id\": \"a\", \"faits\": \"[]\"}"]),
             append(Av, [Mauvaise|Ap], Ls), rfss_lignes_texte(Ls, G),
             rfss_refus(['a'-'99A(LION)', 'b'-'99A(LION)'], D, ['--graphes', G]) )).

% A6 : --ecrire-graphes avec --graphes est un refus, dans les deux ordres ; chaque option seule est acceptée (rfss_allers_retours)
test(ecrire_graphes_avec_graphes, [forall(member(Cas, [apres, avant, fichier_existant_et_ecraser]))]) :-
    rfss_graphes_ab(G), rfss_docs([a], D), Pa = ['a'-'99A(LION)'],
    (   Cas == apres -> rfss_refus(Pa, D, ['--graphes', G], avec_ecriture_de_graphes)
    ;   Cas == avant -> tmp_file(rfss_w, W), rfss_refus(Pa, D, ['--ecrire-graphes', W, '--graphes', G]), \+ exists_file(W)
    ;   rfss_ecrire("ancien\n", W), rfss_refus(Pa, D, ['--ecrire-graphes', W, '--graphes', G, '--ecraser']),
        read_file_to_string(W, T, []), T == "ancien\n" ).

% AMB-15
test(option_repetee, [forall(member(O, ['--graphes', '--requetes', '--sens', '--ecrire-graphes']))]) :-
    rfss_graphes_ab(G), rfss_requetes_de_l_index(R), rfss_ecrire("", S0), tmp_file(rfss_w, W),
    ( O == '--graphes' -> F = G ; O == '--requetes' -> F = R ; O == '--sens' -> F = S0 ; F = W ),
    rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, [O, F, O, F]).

:- end_tests(rfss_refus_graphes).

% =================================================================================================================================
% --requetes : « toute autre forme, ou un terme non clos, est refusé (code 2). Une paire dont le couple (notation, langue du texte) n'a pas
% de ligne est refusée. » Chaque refus porte aussi --ecrire-graphes : rien n'y est écrit.
:- begin_tests(rfss_refus_requetes).

rfss_refus_req(Lignes) :- rfss_refus_req(Lignes, ['a'-'99A(LION)']).
rfss_refus_req(Lignes, Paires) :-
    rfss_jsonl(Lignes, R), rfss_docs([a], D), rfss_refus(Paires, D, ['--requetes', R], avec_ecriture_de_graphes).
rfss_refus_corps(Corps) :- rfss_refus_req([_{notation: "99A(LION)", langue: "fr", requete: Corps}]).

test(fichier_illisible, [forall(member(Cas, [inexistant, dossier]))]) :-
    ( Cas == inexistant -> R = '/nulle/part/requetes.jsonl' ; tmp_file(rfss_dir, R), make_directory_path(R) ),
    rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--requetes', R], avec_ecriture_de_graphes).

rfss_req_mal_formee("pas du json").
rfss_req_mal_formee("[1]").
rfss_req_mal_formee("{\"langue\": \"fr\", \"requete\": \"type(v(x), lion)\"}").
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"requete\": \"type(v(x), lion)\"}").
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"langue\": \"fr\"}").
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"langue\": \"de\", \"requete\": \"type(v(x), lion)\"}").
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"langue\": \"fr\", \"requete\": 3}").
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"langue\": \"fr\", \"requete\": \"type(v(x), lion)\", \"inexprimable\": \"r\"}").
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"langue\": \"fr\", \"requete\": \"type(v(x), lion)\"").
% A6 : deux objets sur une ligne
rfss_req_mal_formee("{\"notation\": \"99A(LION)\", \"langue\": \"fr\", \"requete\": \"type(v(x), lion)\"} {\"notation\": \"99A(LICORNE)\", \"langue\": \"fr\", \"requete\": \"type(v(x), licorne)\"}").
test(ligne_mal_formee, [forall(rfss_req_mal_formee(L))]) :-
    rfss_lignes_texte([L], R), rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--requetes', R], avec_ecriture_de_graphes).

test(corps_non_analysable, [forall(member(C, ["type(v(x), lion", "", "   ", "\n", "type(v(x), lion) type(v(x), lion)",
                                             "type(v(x), lion). type(v(x), lion)."]))]) :-
    rfss_refus_corps(C).

test(corps_non_clos,
     [forall(member(C, ["type(v(x), X)", "type(V, lion)", "type(v(N), lion)", "X", "et([type(v(x), lion)|_])", "et([type(v(x), lion), X])",
                        "nom(v(x), [N])"]))]) :-
    rfss_refus_corps(C).

% des constructions que les requêtes compilées n'emploient pas (inventaire d'un index réel : et, ou, type, nom, propriete, evenement, role,
% relation, genre, meme, distincts)
rfss_forme_interdite("non(type(v(x), lion))").
rfss_forme_interdite("\\+ type(v(x), lion)").
rfss_forme_interdite("not(type(v(x), lion))").
rfss_forme_interdite("call(halt)").
rfss_forme_interdite("halt").
rfss_forme_interdite("findall(a, true, [a])").
rfss_forme_interdite("(type(v(x), lion), halt)").
rfss_forme_interdite("(type(v(x), lion) ; type(v(x), licorne))").
rfss_forme_interdite("requete('99A(LION)', type(v(x), lion))").
rfss_forme_interdite("et([type(v(x), lion), nombre(v(x), 0)])").
% Amendement 2 : nombre/2 admis avec un entier >= 1 (contrainte du noyau) ; un nombre nul ou non entier reste refusé
rfss_forme_interdite("et([type(v(x), lion), nombre(v(x), deux)])").
rfss_forme_interdite("sous(v(x), lion)").
rfss_forme_interdite("type(v(x), lion, fr)").
rfss_forme_interdite("type(v(x))").
rfss_forme_interdite("vrai").
rfss_forme_interdite("[type(v(x), lion)]").
rfss_forme_interdite("\"type(v(x), lion)\"").
rfss_forme_interdite("42").
rfss_forme_interdite("et([type(v(x), lion), call(halt)])").
rfss_forme_interdite("ou([type(v(x), lion), non(type(v(x), lion))])").
rfss_forme_interdite("et(type(v(x), lion))").
rfss_forme_interdite("type(x, lion)").
rfss_forme_interdite("type(v(x), f(y))").
rfss_forme_interdite("type(v(x), shell(true))").
rfss_forme_interdite("nom(v(x), [call(halt)])").
% A2 : noeud/1 reste refusé (nombre/2 seul : contrainte sans atome, mal formée) ; type/2 n'admet qu'un atome ou un entier ; rôles : les six seulement
rfss_forme_interdite("noeud(v(x))").
rfss_forme_interdite("et([type(v(x), lion), noeud(v(x))])").
rfss_forme_interdite("nombre(v(x), 2)").
rfss_forme_interdite("type(v(x), 1.5)").
rfss_forme_interdite("type(v(x), \"lion\")").
rfss_forme_interdite("et([evenement(v(e), tenir), role(v(e), possesseur, v(x))])").
test(forme_non_admise, [forall(rfss_forme_interdite(C))]) :- rfss_refus_corps(C).

% aucune exécution du texte donné
test(le_corps_n_est_jamais_execute) :-
    tmp_file(rfss_temoin, M), format(string(C), "shell('touch ~w')", [M]), rfss_refus_corps(C), \+ exists_file(M).

% AMB-5
test(forme_admise_mais_mal_formee,
     [forall(member(C, ["et([])", "ou([type(v(x), lion)])", "et([type(v(x), lion), role(v(e), inconnu, v(x))])", "distincts(v(x), v(y))",
                        "et([type(v(x), lion), distincts(v(x), v(x))])"]))]) :-
    rfss_refus_corps(C).

test(paire_sans_ligne, [forall(member(Cas, [fichier_vide, autre_notation, autre_langue, une_sur_deux, suffisante_aucune]))]) :-
    Lion = _{notation: "99A(LION)", langue: "fr", requete: "type(v(x), lion)"},
    (   Cas == fichier_vide -> Ls = [], Pa = ['a'-'99A(LION)']
    ;   Cas == autre_notation -> Ls = [Lion], Pa = ['a'-'99A(LICORNE)']
    ;   Cas == autre_langue -> Ls = [Lion.put(langue, "en")], Pa = ['a'-'99A(LION)']
    ;   Cas == une_sur_deux -> Ls = [Lion], Pa = ['a'-'99A(LION)', 'a'-'99A(LICORNE)']
    ;   Ls = [Lion], Pa = ['a'-'99A(LION)', 'a'-'99A(SANS)'] ),
    rfss_refus_req(Ls, Pa).

% AMB-6
test(couple_repete, [forall(member(C2, [_{requete: "type(v(x), lion)"}, _{requete: "type(v(x), licorne)"}, _{inexprimable: "r"}]))]) :-
    dict_pairs(C2, _, [K-V]),
    rfss_refus_req([ _{notation: "99A(LION)", langue: "fr", requete: "type(v(x), lion)"},
                     _{notation: "99A(LION)", langue: "fr"}.put(K, V) ]).
% AMB-2
test(ligne_inutilisee_a_forme_interdite) :-
    rfss_refus_req([ _{notation: "99A(LION)", langue: "fr", requete: "type(v(x), lion)"},
                     _{notation: "99A(LICORNE)", langue: "fr", requete: "call(halt)"} ]).
% AMB-7
test(notation_absente_de_l_index_meme_avec_une_requete) :-
    rfss_refus_req([_{notation: "99A(ABSENTE)", langue: "fr", requete: "type(v(x), lion)"}], ['a'-'99A(ABSENTE)']).

% générateur : une forme interdite à n'importe quelle profondeur d'un corps admis est refusée
rfss_enfouir(0, F, F) :- !.
rfss_enfouir(N, F, G) :-
    N1 is N - 1, rfss_enfouir(N1, F, F1),
    random_member(G, [et([type(v(x), lion), F1]), et([F1, type(v(x), lion)]), ou([type(v(x), licorne), F1]), ou([F1, type(v(x), licorne)])]).
test(forme_interdite_enfouie) :-
    rfss_semer,
    forall(between(1, 6, _),
           ( random_member(Bad, [non(type(v(x), lion)), call(halt), nombre(v(x), 0), sous(v(x), lion), type(v(x), lion, fr)]),
             random_between(1, 3, P), rfss_enfouir(P, Bad, Corps), rfss_q(Corps, C), rfss_refus_corps(C) )).

:- end_tests(rfss_refus_requetes).

% =================================================================================================================================
% AMB-8
:- begin_tests(rfss_refus_sens).

rfss_refus_sens(F) :- rfss_docs([e], D), rfss_refus(['e'-'99A(LION)'], D, ['--sens', F], avec_ecriture_de_graphes).

test(fichier_illisible, [forall(member(Cas, [inexistant, dossier]))]) :-
    ( Cas == inexistant -> F = '/nulle/part/sens.jsonl' ; tmp_file(rfss_dir, F), make_directory_path(F) ),
    rfss_refus_sens(F).

rfss_sens_mal_forme("pas du json").
rfss_sens_mal_forme("[1]").
rfss_sens_mal_forme("{\"langue\": \"en\", \"mot\": \"lion\", \"categorie\": \"n\", \"sens\": [102129165]}").
rfss_sens_mal_forme("{\"id\": \"e\", \"mot\": \"lion\", \"categorie\": \"n\", \"sens\": [102129165]}").
rfss_sens_mal_forme("{\"id\": \"e\", \"langue\": \"en\", \"categorie\": \"n\", \"sens\": [102129165]}").
rfss_sens_mal_forme("{\"id\": \"e\", \"langue\": \"en\", \"mot\": \"lion\", \"sens\": [102129165]}").
rfss_sens_mal_forme("{\"id\": \"e\", \"langue\": \"en\", \"mot\": \"lion\", \"categorie\": \"n\"}").
rfss_sens_mal_forme("{\"id\": \"e\", \"langue\": \"en\", \"mot\": \"lion\", \"categorie\": \"n\", \"sens\": 102129165}").
% A6 : deux objets sur une ligne
rfss_sens_mal_forme("{\"id\": \"e\", \"langue\": \"en\", \"mot\": \"lion\", \"categorie\": \"n\", \"sens\": [102129165]} {\"id\": \"e\", \"langue\": \"en\", \"mot\": \"unicorn\", \"categorie\": \"n\", \"sens\": [110737964]}").
test(ligne_mal_formee, [forall(rfss_sens_mal_forme(L))]) :- rfss_lignes_texte([L], F), rfss_refus_sens(F).

% A3 : « une restriction dont l'intersection avec K est vide (liste vide ou tous les sens absents) est un REFUS du lot (code 2,
% sens_restriction_vide), pas un repli » ; « un mot restreint ne passe jamais par le repli sans sens ». Les prémisses sur K (lion, unicorn,
% dragon sans sens en français) sont contrôlées par le groupe rfss_premisses.
rfss_refus_vide(Lignes) :-
    rfss_jsonl(Lignes, F), rfss_docs([e], D),
    rfss_refus(['e'-'99A(LION)'], D, ['--sens', F], avec_ecriture_de_graphes, "sens_restriction_vide").

rfss_vide(liste_vide,                     "en", "lion",      "n", []).
rfss_vide(un_sens_absent,                 "en", "lion",      "n", [999999999]).
rfss_vide(tous_les_sens_absents,          "en", "lion",      "n", [999999999, 888888888, "aat:000"]).
rfss_vide(noeud_de_k_hors_du_mot,         "en", "lion",      "n", [100007846]).                     % AMB-9
rfss_vide(sens_d_un_autre_mot,            "en", "lion",      "n", [110737964, "aat:300379595"]).    % AMB-9
rfss_vide(autre_categorie,                "en", "lion",      "v", [102129165]).
rfss_vide(autre_langue,                   "fr", "lion",      "n", [110265070]).
rfss_vide(mot_sans_sens_dans_k,           "fr", "dragon",    "n", [999999999]).                     % AMB-10
rfss_vide(mot_sans_sens_dans_k_liste_vide,"fr", "dragon",    "n", []).
rfss_vide(mot_inconnu,                    "en", "zebulonix", "n", [102129165]).
test(restriction_vide_refusee, [forall(rfss_vide(_, L, M, C, S))]) :-
    rfss_s("e", L, M, C, S, D), rfss_refus_vide([D]).

% le lot entier est refusé : une bonne ligne ne sauve pas la mauvaise, quelle que soit sa place
test(une_restriction_vide_parmi_des_bonnes_refuse_le_lot, [forall(member(Place, [avant, apres]))]) :-
    rfss_s("e", "en", "lion", "n", [102129165], B), rfss_s("e", "en", "unicorn", "n", [999999999], M),
    ( Place == avant -> Ls = [M, B] ; Ls = [B, M] ), rfss_refus_vide(Ls).
% AMB-2 : la ligne d'un texte hors des paires est aussi du lot
test(restriction_vide_d_un_texte_hors_des_paires) :-
    rfss_s("e", "en", "lion", "n", [102129165], B), rfss_s("z", "en", "lion", "n", [], M), rfss_refus_vide([B, M]).

% générateur : des listes faites seulement de sens absents de lion (dont des nœuds de K et des sens d'un autre mot), à toute place
test(listes_aleatoires_sans_aucun_sens_present_refusees) :-
    rfss_semer,
    Absents = [999999999, 100007846, 110737964, 100015388, "aat:300379595", "aat:000"],
    forall(between(1, 8, _),
           ( random_between(0, 4, K), length(S, K), maplist({Absents}/[X]>>random_member(X, Absents), S),
             rfss_s("e", "en", "lion", "n", S, M), rfss_s("z", "en", "unicorn", "n", [110737964], B),
             random_permutation([M, B], Ls), rfss_refus_vide(Ls) )).

% A3 : « Deux lignes pour le même (texte, langue, catégorie, mot) : refus. » Les clés voisines sont acceptées (rfss_sens).
test(deux_lignes_pour_la_meme_cle, [forall(member(Cas, [identiques, differentes, separees, hors_des_paires]))]) :-
    rfss_s("e", "en", "lion", "n", [102129165], A), rfss_s("e", "en", "lion", "n", [110265070], B),
    rfss_s("e", "en", "unicorn", "n", [110737964], U), rfss_s("z", "en", "lion", "n", [102129165], Z),
    (   Cas == identiques -> Ls = [A, A] ; Cas == differentes -> Ls = [A, B] ; Cas == separees -> Ls = [A, U, B]
    ;   Ls = [A, Z, Z] ),
    rfss_jsonl(Ls, F), rfss_refus_sens(F).

:- end_tests(rfss_refus_sens).

% =================================================================================================================================
% « le graphe donné remplace celui de lire_la_figure/5 » ; « Un graphe qui ne se valide pas n'est PAS un refus : la paire prend le statut
% graphe_invalide avec les erreurs de validation en detail, sans satisfaction. »
:- begin_tests(rfss_graphes, [condition(rfss_udpipe)]).

rfss_lot_remplace(s(Sans, Avec)) :-
    rfss_docs([a], D), Pa = ['a'-'99A(LION)', 'a'-'99A(LICORNE)'],
    rfss_outil(Pa, D, [], Sans),
    rfss_graphes([g("a", fr, 'Une licorne est couchée.', [lion])], G), rfss_outil(Pa, D, ['--graphes', G], Avec).

% positif : le texte dit « licorne », le graphe donné dit « lion » : c'est le graphe donné qui compte
test(le_graphe_donne_remplace_le_graphe_lu) :-
    rfss_fait(remplace, rfss_lot_remplace, s(_, S)), rfss_lignes(S, Ls),
    rfss_ligne_de(Ls, a, '99A(LION)', L1), rfss_ligne_de(Ls, a, '99A(LICORNE)', L2),
    rfss_etablie(L1), rfss_non_satisfaite(L2),
    forall(member(L, Ls), ( L.graphe_source == "donne", L.requete_source == "index", L.sens_restreints == [] )), !.
% négatif : sans l'option, l'inverse
test(sans_graphes_le_graphe_lu) :-
    rfss_fait(remplace, rfss_lot_remplace, s(S, _)), rfss_lignes(S, Ls),
    rfss_ligne_de(Ls, a, '99A(LION)', L1), rfss_ligne_de(Ls, a, '99A(LICORNE)', L2),
    rfss_non_satisfaite(L1), rfss_etablie(L2), !.
% limite : un graphe valide sans aucune entité n'est pas invalide : la requête est simplement inconnue
test(graphe_valide_vide_d_entites) :-
    rfss_docs([a], D), rfss_graphes([g("a", fr, 'Une licorne est couchée.', [])], G),
    rfss_outil(['a'-'99A(LICORNE)'], D, ['--graphes', G], S), rfss_lignes(S, [L]), rfss_non_satisfaite(L), L.graphe_source == "donne", !.
% limite : une ligne pour un texte qui n'a qu'un titre est acceptée (le texte est dans les paires, donc la ligne est exigée)
test(texte_sans_description_avec_une_ligne) :-
    rfss_docs([t], D), rfss_graphes([g("t", fr, 'Une licorne', [])], G),
    rfss_outil(['t'-'99A(LICORNE)'], D, ['--graphes', G], S), rfss_lignes(S, [L]), \+ rfss_etablie(L), !.

% l'attendu des erreurs : assertions:valider/2, appelé ici
rfss_invalide(sans_doc, Fs) :-
    rfss_graphe(fr, 'Une licorne est couchée.', [licorne], F0), exclude([X]>>(X = doc(_, _)), F0, Fs).
rfss_invalide(sans_polarite, Fs) :-
    rfss_graphe(fr, 'Une licorne est couchée.', [licorne], F0), exclude([X]>>(X = polarite(_, _)), F0, Fs).
rfss_invalide(role_inconnu, Fs) :-
    rfss_graphe(fr, 'Une licorne est couchée.', [licorne], F0), append(F0, [role(v9, chose, e1)], Fs).
rfss_invalide(terme_inconnu, Fs) :-
    rfss_graphe(fr, 'Une licorne est couchée.', [licorne], F0), append(F0, [licorne(e1)], Fs).
rfss_invalide(passage_hors_bornes, [texte("Un lion."), doc(fr, description), passage(p1, 0, 999)]).
rfss_invalide(liste_vide, []).
rfss_invalide(pas_une_liste, bonjour).                                                     % AMB-4

rfss_erreurs_attendues(Fs, Noms) :-
    assertions:valider(Fs, Es), Es \== [],
    findall(N, ( member(E, Es), functor(E, N, _) ), N0), sort(N0, Noms).

% positif : chaque graphe invalide donne graphe_invalide, ses erreurs en detail, sans satisfaction, sur toutes les paires du texte ; le
% texte voisin n'est pas touché ; code 0
test(graphe_invalide, [forall(rfss_invalide(Cas, Fs))]) :-
    rfss_erreurs_attendues(Fs, Noms),
    rfss_ligne_graphe("a", Fs, La), rfss_graphe_de("b", fr, 'Un lion est couché.', [lion], Lb), rfss_jsonl([La, Lb], G),
    rfss_docs([a, b], D),
    rfss_outil(['a'-'99A(LICORNE)', 'b'-'99A(LION)', 'a'-'99A(LION)'], D, ['--graphes', G], S), rfss_lignes(S, Ls),
    forall(member(N, ['99A(LICORNE)', '99A(LION)']),
           ( rfss_ligne_de(Ls, a, N, L),
             L.statut == "graphe_invalide", L.graphe_source == "donne", L.requete_source == "index",
             get_dict(detail, L, Det), rfss_q(Det, DetS),
             forall(member(Nom, Noms), ( sub_string(DetS, _, _, _, Nom) -> true ; format(user_error, "~w : ~w absent de ~s~n", [Cas, Nom, DetS]), fail )),
             ( get_dict(atomes, L, As), is_list(As) -> forall(member(A, As), ( get_dict(satisfait, A, V) -> V == null ; true )) ; true ) )),
    rfss_ligne_de(Ls, b, '99A(LION)', Lb1), rfss_etablie(Lb1), !.
% négatif : un graphe valide n'est jamais graphe_invalide
test(graphe_valide_jamais_invalide) :-
    rfss_docs([a, b], D), rfss_graphes_ab(G),
    rfss_outil(['a'-'99A(LICORNE)', 'b'-'99A(LION)'], D, ['--graphes', G], S), rfss_lignes(S, Ls),
    forall(member(L, Ls), ( L.statut \== "graphe_invalide", rfss_etablie(L) )), !.

% des faits qui nomment un but ne sont pas exécutés
test(les_faits_ne_sont_jamais_executes) :-
    tmp_file(rfss_temoin, M), format(string(F), "[shell('touch ~w'), (:- shell('touch ~w'))]", [M, M]),
    rfss_jsonl([_{id: "a", faits: F}], G), rfss_docs([a], D),
    rfss_outil(['a'-'99A(LICORNE)'], D, ['--graphes', G], S), rfss_lignes(S, [L]),
    L.statut == "graphe_invalide", \+ exists_file(M), !.

% « Le texte n'est alors ni analysé ni lu (pas d'UDPipe pour lui). » : un faux UDPipe journalise les textes reçus puis appelle le vrai
rfss_faux_udpipe(Script, Journal) :-
    tmp_file(rfss_espion, Dir), make_directory_path(Dir),
    directory_file_path(Dir, 'udpipe_espion.sh', Script), directory_file_path(Dir, 'journal', Journal),
    T = "#!/bin/bash\nfor a in \"$@\"; do if [ -f \"$a\" ] && [[ \"$a\" != *.udpipe ]]; then cat \"$a\" >> \"${ESPION_JOURNAL:?}\"; echo >> \"$ESPION_JOURNAL\"; fi; done\nexec \"${ESPION_REEL:?}\" \"$@\"\n",
    setup_call_cleanup(open(Script, write, S, [encoding(utf8)]), write(S, T), close(S)),
    process_create(path(chmod), ['+x', Script], []),
    setup_call_cleanup(open(Journal, write, S2), true, close(S2)).
rfss_journal_udpipe(Extra, Journal) :-
    rfss_faux_udpipe(Script, J), getenv('OEDIPAMAAS_UDPIPE', Reel),
    rfss_outil_base(subst, ['z'-'99A(LION)', 'b'-'99A(LION)'],
                    [_{id: "z", description: "Un lion regarde Zebulonix.", langue: "fr"},
                     _{id: "b", description: "Un lion est couché.", langue: "fr"}],
                    Extra, ['OEDIPAMAAS_UDPIPE'=Script, 'ESPION_REEL'=Reel, 'ESPION_JOURNAL'=J], _),
    read_file_to_string(J, Journal, [encoding(utf8)]).
test(graphe_invalide_pas_d_udpipe_pour_ce_texte) :-
    rfss_graphe_de("b", fr, 'Un lion est couché.', [lion], Lb), rfss_jsonl([_{id: "z", faits: "[licorne]"}, Lb], G),
    rfss_journal_udpipe(['--graphes', G], J), \+ sub_string(J, _, _, _, "Zebulonix"), !.
% contrôle de l'espion : sans --graphes, le texte passe bien par UDPipe
test(controle_de_l_espion) :-
    rfss_journal_udpipe([], J), sub_string(J, _, _, _, "Zebulonix"), !.

% « Même délai » : un graphe donné n'échappe pas au délai par texte
test(delai_applique_au_graphe_donne) :-
    rfss_docs([b], D), rfss_graphes([g("b", fr, 'Un lion est couché.', [lion])], G),
    rfss_outil(['b'-'99A(LION)'], D, ['--graphes', G, '--delai', '0.000001'], S), rfss_lignes(S, [L]),
    L.statut == "interrompu", L.graphe_source == "donne", !.

:- end_tests(rfss_graphes).

% =================================================================================================================================
% « le corps donné remplace la suffisante de requete_compilee/8 ; la requête est requete(N, Corps) » ; inexprimable
:- begin_tests(rfss_requetes, [condition(rfss_udpipe)]).

% positif : le corps donné remplace la suffisante ; négatif (même lot sans option, plus bas) ; limite : suffisante `aucune`
test(le_corps_donne_remplace_la_suffisante) :-
    rfss_docs([a], D),
    rfss_req('99A(LION)', fr, type(v(x), licorne), R1), rfss_req('99A(SANS)', fr, type(v(x), licorne), R2), rfss_jsonl([R1, R2], R),
    rfss_outil(['a'-'99A(LION)', 'a'-'99A(SANS)'], D, ['--requetes', R], S), rfss_lignes(S, Ls),
    forall(member(N, ['99A(LION)', '99A(SANS)']),
           ( rfss_ligne_de(Ls, a, N, L), rfss_etablie(L), L.requete_source == "donnee", L.graphe_source == "lu", L.sens_restreints == [],
             rfss_q(requete(N, type(v(x), licorne)), Q), L.requete == Q, L.atomes = [A], A.atome == "type(v(x),licorne)" )), !.
test(sans_requetes_la_suffisante_de_l_index) :-
    rfss_docs([a], D), rfss_outil(['a'-'99A(LION)', 'a'-'99A(SANS)'], D, [], S), rfss_lignes(S, Ls),
    rfss_ligne_de(Ls, a, '99A(LION)', L1), rfss_non_satisfaite(L1), L1.requete_source == "index",
    rfss_ligne_de(Ls, a, '99A(SANS)', L2), L2.statut == "sans_requete", !.
% limite : la ligne est choisie par le couple (notation, langue du texte) ; les lignes d'autres couples sont sans effet
test(la_ligne_est_choisie_par_notation_et_langue) :-
    rfss_docs([a, e], D),
    rfss_jsonl([ _{notation: "99A(LION)", langue: "fr", requete: "type(v(x), licorne)"},
                 _{notation: "99A(LION)", langue: "en", requete: "type(v(x), 100007846)"},
                 _{notation: "99A(DRAGON)", langue: "fr", requete: "type(v(x), lion)"} ], R),
    rfss_outil(['a'-'99A(LION)', 'e'-'99A(LION)'], D, ['--requetes', R], S), rfss_lignes(S, Ls), length(Ls, 2),
    rfss_ligne_de(Ls, a, '99A(LION)', La), La.atomes = [Aa], Aa.atome == "type(v(x),licorne)",
    rfss_ligne_de(Ls, e, '99A(LION)', Le), Le.atomes = [Ae], Ae.atome == "type(v(x),100007846)", !.

% inexprimable : positif, les autres paires inchangées, limite : toutes les paires inexprimables
rfss_inexprimable(Paires, Lignes) :-
    rfss_docs([a, b], D),
    rfss_jsonl([ _{notation: "99A(LICORNE)", langue: "fr", inexprimable: "il manque la négation"},
                 _{notation: "99A(LION)", langue: "fr", requete: "type(v(x), lion)"} ], R),
    rfss_outil(Paires, D, ['--requetes', R], S), rfss_lignes(S, Lignes).
rfss_sans_satisfaction(L) :-
    L.statut == "inexprimable", L.requete_source == "donnee",
    ( get_dict(atomes, L, As), is_list(As) -> forall(member(A, As), ( get_dict(satisfait, A, V) -> V == null ; true )) ; true ).
test(inexprimable) :-
    rfss_inexprimable(['a'-'99A(LICORNE)', 'b'-'99A(LION)'], Ls),
    rfss_ligne_de(Ls, a, '99A(LICORNE)', L1), rfss_sans_satisfaction(L1),
    rfss_ligne_de(Ls, b, '99A(LION)', L2), rfss_etablie(L2), L2.requete_source == "donnee", !.
test(inexprimable_ne_deborde_pas_sur_une_autre_notation_du_meme_texte) :-
    rfss_inexprimable(['a'-'99A(LICORNE)', 'a'-'99A(LION)'], Ls),
    rfss_ligne_de(Ls, a, '99A(LION)', L), rfss_non_satisfaite(L), !.
test(toutes_les_paires_inexprimables) :-
    rfss_inexprimable(['a'-'99A(LICORNE)', 'b'-'99A(LICORNE)'], Ls), length(Ls, 2), maplist(rfss_sans_satisfaction, Ls), !.

% chaque construction admise est acceptée et donne le statut de satisfaire/5 (le graphe est donné : rien ne dépend du lecteur)
rfss_graphe_riche(Fs) :-
    rfss_graphe(fr, 'Une femme tient une licorne près du lion sur la table.', [femme, licorne, lion, table], F0),
    append(F0, [ evenement(v1, tenir, p1), polarite(v1, pos), modalite(v1, affirme), portee(v1, represente), enonciateur(v1, auteur),
                 role(v1, agent, e1), role(v1, patient, e2),
                 propriete(a1, e1, jeune, p1), polarite(a1, pos), modalite(a1, affirme), portee(a1, represente), enonciateur(a1, auteur),
                 relation(r1, e3, sur, e4, p1), polarite(r1, pos), modalite(r1, affirme), portee(r1, represente), enonciateur(r1, auteur),
                 nom(n1, e1, 'Saint Georges', p1), polarite(n1, pos), modalite(n1, affirme), portee(n1, represente), enonciateur(n1, auteur),
                 distinct(e1, e2), role(v1, theme, e3) ], Fs).
rfss_admis(type(v(x), lion)).
rfss_admis(nom(v(x), ['Saint Georges'])).
rfss_admis(propriete(v(x), jeune)).
rfss_admis(evenement(v(e), tenir)).
rfss_admis(et([evenement(v(e), tenir), role(v(e), agent, v(x)), type(v(x), femme)])).
rfss_admis(et([type(v(x), lion), relation(v(x), sur, v(y)), type(v(y), table)])).
rfss_admis(genre(portrait)).
rfss_admis(ou([type(v(x), dragon), type(v(x), lion)])).
rfss_admis(et([type(v(x), lion), type(v(y), licorne), meme(v(x), v(y))])).
rfss_admis(et([type(v(x), lion), type(v(y), licorne), distincts(v(x), v(y))])).
% A2 : un concept de K désigné directement ; les six rôles
rfss_admis(type(v(x), 100007846)).
rfss_admis(type(v(x), 100015388)).
rfss_admis(et([evenement(v(e), tenir), role(v(e), R, v(x)), type(v(x), W)])) :-
    member(R-W, [agent-femme, patient-licorne, theme-lion, instrument-table, destinataire-femme, lieu-table]).

rfss_direct(Fs, Requete, L, St-Co) :-
    satisfaction:satisfaire(connaissances_k, Fs, Requete, [langue_requete(L)], resultat(S, _, C)), atom_string(S, St), atom_string(C, Co).
% un corps par notation 99B(NN), tous posés dans la même exécution ; une ligne manquante est un écart (jamais ignorée)
rfss_comparer(Corps, Ecarts) :-
    rfss_charger_k, rfss_graphe_riche(Fs), length(Corps, N), N >= 1, N =< 24,
    findall(Not-C, ( nth1(I, Corps, C), format(atom(Not), "99B(~|~`0t~d~2+)", [I]) ), NCs),
    findall(D, ( member(Not-C, NCs), rfss_req(Not, fr, C, D) ), Rs), rfss_jsonl(Rs, RF),
    rfss_ligne_graphe("c", Fs, G), rfss_jsonl([G], GF),
    findall("c"-Not, member(Not-_, NCs), Pa),
    rfss_outil(Pa, [_{id: "c", description: "Une femme.", langue: "fr"}], ['--graphes', GF, '--requetes', RF], S),
    rfss_lignes(S, Ls), length(Ls, N),
    findall(ecart(C, Vu, Att),
            ( member(Not-C, NCs), rfss_direct(Fs, requete(Not, C), fr, Att), rfss_vu(Ls, Not, C, Vu), Vu \== Att ),
            Ecarts).
rfss_vu(Ls, Not, C, Vu) :-
    (   rfss_ligne_de(Ls, "c", Not, L), L.requete_source == "donnee", L.graphe_source == "donne",
        rfss_q(requete(Not, C), Q), L.requete == Q
    ->  St = L.statut, Co = L.complet, Vu = St-Co
    ;   Vu = ligne_absente_ou_champs_faux ).
test(constructions_admises_statuts_de_satisfaire, [true(E == [])]) :-
    findall(C, rfss_admis(C), Cs), forall(member(C, Cs), ( requetes:bien_formee(requete(x, C), Er), Er == [] )),
    rfss_comparer(Cs, E), !.

% générateur : des corps composés des constructions admises, bien formés
rfss_atome_alea(type(v(x), W)) :- random_member(W, [lion, licorne, femme, table, dragon]).
rfss_atome_alea(propriete(v(x), W)) :- random_member(W, [jeune, rouge]).
rfss_atome_alea(nom(v(x), [N])) :- random_member(N, ['Saint Georges', 'L\'abbé \\ Pierre']).
rfss_atome_alea(genre(portrait)).
rfss_un_atome(A) :- findall(Cl, clause(rfss_atome_alea(_), Cl), Cls), length(Cls, N), random_between(1, N, I),
    findall(A0-B, clause(rfss_atome_alea(A0), B), Cs), nth1(I, Cs, A-Body), call(Body).
rfss_groupe_alea(G) :- rfss_un_atome(G).
rfss_groupe_alea(ou([A, B])) :- rfss_un_atome(A), rfss_un_atome(B).
rfss_corps_alea(Corps) :-
    random_between(1, 3, N), length(As, N),
    maplist([G]>>( random_between(0, 2, K), ( K == 0 -> random_member(W1, [lion, licorne]), random_member(W2, [femme, dragon]),
                                                G = ou([type(v(x), W1), type(v(x), W2)]) ; rfss_un_atome(G) ) ), As),
    random_member(Extra, [aucun, evenement, relation, meme, distincts]),
    rfss_extra(Extra, Xs), append(As, Xs, Tous),
    ( Tous = [U] -> Corps = U ; Corps = et(Tous) ).
rfss_extra(aucun, []).
rfss_extra(evenement, [evenement(v(e), tenir), role(v(e), agent, v(x)), type(v(x), femme)]).
rfss_extra(relation, [type(v(x), lion), relation(v(x), sur, v(y)), type(v(y), table)]).
rfss_extra(meme, [type(v(x), lion), type(v(y), licorne), meme(v(x), v(y))]).
rfss_extra(distincts, [type(v(x), lion), type(v(y), licorne), distincts(v(x), v(y))]).
test(corps_aleatoires_statuts_de_satisfaire, [true(E == [])]) :-
    rfss_semer, length(Cs0, 12), maplist(rfss_corps_alea, Cs0),
    include([C]>>( requetes:bien_formee(requete(x, C), []) ), Cs0, Cs), length(Cs, N), N >= 8,
    rfss_comparer(Cs, E), !.

:- end_tests(rfss_requetes).

% =================================================================================================================================
% A6 : « Priorités : sans_description > inexprimable > graphe_invalide > sans_requete. »
:- begin_tests(rfss_priorites, [condition(rfss_udpipe)]).

% a : graphe valide ; b : graphe invalide ; t : titre seul (sans description), graphe invalide
rfss_graphes_priorites(F) :-
    rfss_graphe_de("a", fr, 'Une licorne est couchée.', [licorne], A),
    rfss_jsonl([A, _{id: "b", faits: "[licorne]"}, _{id: "t", faits: "[licorne]"}], F).
rfss_statuts(Sortie, Paires, Statuts) :-
    rfss_lignes(Sortie, Ls),
    findall(I-N-St, ( member(I-N, Paires), rfss_ligne_de(Ls, I, N, L), St = L.statut ), Statuts).

test(sans_requetes, [true(Vus == Attendus)]) :-
    rfss_graphes_priorites(G), rfss_docs([a, b, t], D),
    Attendus = [ t-'99A(SANS)'-"sans_description", t-'99A(LICORNE)'-"sans_description",
                 b-'99A(SANS)'-"graphe_invalide", b-'99A(LICORNE)'-"graphe_invalide",
                 a-'99A(SANS)'-"sans_requete" ],
    findall(I-N, member(I-N-_, Attendus), Pa),
    rfss_outil(Pa, D, ['--graphes', G], S), rfss_statuts(S, Pa, Vus), !.

test(avec_requetes, [true(Vus == Attendus)]) :-
    rfss_graphes_priorites(G), rfss_docs([a, b, t], D),
    rfss_jsonl([ _{notation: "99A(LICORNE)", langue: "fr", inexprimable: "r"},
                 _{notation: "99A(SANS)", langue: "fr", inexprimable: "r"},
                 _{notation: "99A(LION)", langue: "fr", requete: "type(v(x), lion)"} ], R),
    Attendus = [ t-'99A(LICORNE)'-"sans_description", t-'99A(LION)'-"sans_description",
                 b-'99A(LICORNE)'-"inexprimable", b-'99A(SANS)'-"inexprimable", b-'99A(LION)'-"graphe_invalide",
                 a-'99A(SANS)'-"inexprimable", a-'99A(LION)'-"inconnue" ],
    findall(I-N, member(I-N-_, Attendus), Pa),
    rfss_outil(Pa, D, ['--graphes', G, '--requetes', R], S), rfss_statuts(S, Pa, Vus), !.

% limite : sans aucune substitution de graphe, inexprimable ne passe pas devant sans_description
test(inexprimable_sans_graphes) :-
    rfss_docs([t], D), rfss_jsonl([_{notation: "99A(LICORNE)", langue: "fr", inexprimable: "r"}], R),
    rfss_outil(['t'-'99A(LICORNE)'], D, ['--requetes', R], S), rfss_lignes(S, [L]), L.statut == "sans_description", !.

:- end_tests(rfss_priorites).

% =================================================================================================================================
% --ecrire-graphes ; « Aller-retour graphe et requête : --graphes du graphe lu et --requetes des suffisantes de l'index rendent les mêmes
% statuts et atomes que sans option. »
:- begin_tests(rfss_allers_retours, [condition(rfss_udpipe)]).

rfss_fragment("fr", "Une licorne est couchée.").
rfss_fragment("fr", "Un lion et une licorne.").
rfss_fragment("fr", "Il n'y a pas de licorne.").
rfss_fragment("fr", "Une jeune femme tient une licorne.").
rfss_fragment("fr", "Peut-être un lion couché sur une table.").
rfss_fragment("fr", "Saint Georges terrasse un dragon.").
rfss_fragment("fr", "Selon la légende, un agneau parle.").
rfss_fragment("en", "A lion and a unicorn.").
rfss_fragment("en", "There is no lion.").
rfss_fragment("en", "A woman holds a unicorn.").

rfss_doc_alea(I, _{id: Id, description: T, langue: L, genre: G, options: _{strict: Strict}}) :-
    format(string(Id), "g~d", [I]), random_member(L, ["fr", "fr", "en"]),
    findall(F, rfss_fragment(L, F), Fs), random_between(1, 2, N), length(Sel, N),
    maplist({Fs}/[X]>>random_member(X, Fs), Sel), atomics_to_string(Sel, " ", T),
    random_member(G, ["description", "notice", "inconnu"]), random_member(Strict, [false, false, true]).

% le lot : des textes aléatoires (graine), plus des cas limites (titre seul ; guillemets, apostrophe, barre oblique, saut de ligne)
rfss_lot_docs(Docs) :-
    rfss_semer, numlist(1, 8, Is), maplist(rfss_doc_alea, Is, D0),
    append(D0, [ _{id: "titre", titre: "Une licorne", langue: "fr"},
                 _{id: "cite", description: "Une femme dit \"l'été\" \\ près d'une licorne.\nUn lion dort.", langue: "fr"},
                 _{id: "12", description: "Un lion.", langue: "fr"} ], Docs).
rfss_notations("fr", ['99A(LION)', '99A(LICORNE)', '99A(ANIMAL)', '99A(DRAGON)', '99A(FORMES1)', '99A(FORMES2)']).
rfss_notations("en", ['99A(LION)', '99A(LICORNE)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)', '99A(CREATURE)']).
% trois notations par texte, toutes avec une requête dans l'index (fixées pour le texte « 12 » : un code juste et un code faux à toute graine)
rfss_lot_paires(Docs, Paires) :-
    findall(Id-N, ( member(D, Docs), atom_string(Id, D.id), rfss_choix(D, S), member(N, S) ), Paires).
rfss_choix(D, ['99A(LION)', '99A(ANIMAL)', '99A(DRAGON)']) :- D.id == "12", !.
rfss_choix(D, S) :- rfss_notations(D.langue, Ns), random_permutation(Ns, P), length(S, 3), append(S, _, P), !.

rfss_lot(lot(Docs, Paires, Sans, Graphes)) :-
    rfss_lot_docs(Docs), rfss_lot_paires(Docs, Paires), tmp_file(rfss_graphes_ecrits, Graphes),
    rfss_outil(Paires, Docs, ['--ecrire-graphes', Graphes], Sans).
rfss_lot_courant(Docs, Paires, Sans, Graphes) :- rfss_fait(lot_ar, rfss_lot, lot(Docs, Paires, Sans, Graphes)).

rfss_lignes_graphes(F, Ds) :-
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0), !, maplist(rfss_parse, Ls, Ds).

% le format écrit est celui de --graphes : une ligne {"id", "faits"} par texte, faits = une liste d'assertions close et valide
test(format_du_fichier_ecrit) :-
    rfss_lot_courant(Docs, _, _, G), rfss_lignes_graphes(G, Ds),
    findall(I, ( member(D, Docs), I = D.id ), I0), msort(I0, Ids),
    findall(I, ( member(D, Ds), format(string(I), "~w", [D.id]) ), J0), msort(J0, Ids),
    forall(member(D, Ds),
           ( dict_pairs(D, _, [faits-S, id-_]), string(S), term_string(Fs, S), is_list(Fs), ground(Fs),
             ( D.id == "titre" -> true ; assertions:valider(Fs, E), E == [] ) )), !.
% le graphe écrit est le graphe LU (celui du chemin du noyau), pour chaque texte qui a un texte de figure
test(le_graphe_ecrit_est_le_graphe_lu, [true(Ecarts == [])]) :-
    rfss_lot_courant(Docs, _, _, G), rfss_lignes_graphes(G, Ds), rfss_base(B),
    findall(Id,
            ( member(Doc, Docs), Id = Doc.id, Id \== "titre", \+ rfss_graphe_ecrit_egal(B, Doc, Ds) ),
            Ecarts), !.

rfss_graphe_ecrit_egal(B, Doc, Ds) :-
    Id = Doc.id, member(D, Ds), format(string(Id), "~w", [D.id]), !,
    term_string(Fs, D.faits), oedipamaas:assertions_de_figure(B, Doc, Att), msort(Fs, A), msort(Att, A2), A =@= A2.

% aller-retour du graphe : « relancer avec --graphes de ce fichier rend les mêmes lignes » (graphe_source seul change : lu -> donne)
rfss_sans_source(L0, L) :- del_dict(graphe_source, L0, _, L), !.
test(aller_retour_graphe, [true(B == A)]) :-
    rfss_lot_courant(Docs, Paires, Sans, G), rfss_outil(Paires, Docs, ['--graphes', G], Avec),
    rfss_lignes(Sans, L1), rfss_lignes(Avec, L2),
    forall(member(L, L1), L.graphe_source == "lu"), forall(member(L, L2), L.graphe_source == "donne"),
    maplist(rfss_sans_source, L1, A), maplist(rfss_sans_source, L2, B), !.
% le lot couvre plusieurs statuts, sinon l'égalité ne prouverait rien
test(le_lot_couvre_plusieurs_statuts) :-
    rfss_lot_courant(_, _, S, _), rfss_lignes(S, Ls), findall(St, ( member(L, Ls), St = L.statut ), S0), sort(S0, Ss),
    memberchk("inconnue", Ss), memberchk("sans_description", Ss), ( memberchk("etablie", Ss) ; memberchk("etablie_sous_hypotheses", Ss) ), !.

% aller-retour des requêtes : les suffisantes de l'index
test(aller_retour_requetes, [true(B == A)]) :-
    rfss_lot_courant(Docs, Paires, Sans, _), rfss_requetes_de_l_index(R), rfss_outil(Paires, Docs, ['--requetes', R], Avec),
    rfss_essentiels(Sans, A), rfss_essentiels(Avec, B),
    rfss_lignes(Avec, Ls), forall(member(L, Ls), ( L.requete_source == "donnee", L.graphe_source == "lu" )),
    rfss_lignes(Sans, L0), forall(member(L, L0), L.requete_source == "index"), !.
% les quatre combinaisons : la double substitution rend les mêmes statuts et atomes
test(aller_retour_graphe_et_requetes, [true(B == A)]) :-
    rfss_lot_courant(Docs, Paires, Sans, G), rfss_requetes_de_l_index(R),
    rfss_outil(Paires, Docs, ['--graphes', G, '--requetes', R], Avec),
    rfss_essentiels(Sans, A), rfss_essentiels(Avec, B),
    rfss_lignes(Avec, Ls), forall(member(L, Ls), ( L.requete_source == "donnee", L.graphe_source == "donne" )), !.

% négatif : un graphe écrit puis altéré change le résultat (l'aller-retour n'est pas un rejeu qui ignorerait le fichier)
test(un_graphe_altere_change_le_resultat) :-
    rfss_docs([b], D), tmp_file(rfss_w, G), rfss_outil(['b'-'99A(LION)'], D, ['--ecrire-graphes', G], S1),
    rfss_lignes(S1, [L1]), rfss_etablie(L1),
    rfss_graphes([g("b", fr, 'Un lion est couché.', [licorne])], G2),
    rfss_outil(['b'-'99A(LION)'], D, ['--graphes', G2], S2), rfss_lignes(S2, [L2]), rfss_non_satisfaite(L2), !.

% limite : un seul texte, deux paires : une seule ligne de graphe
test(un_texte_deux_paires_une_ligne_de_graphe) :-
    rfss_docs([a], D), tmp_file(rfss_w, G),
    rfss_outil(['a'-'99A(LION)', 'a'-'99A(LICORNE)'], D, ['--ecrire-graphes', G], _), rfss_lignes_graphes(G, [L]), L.id == "a", !.
% négatif : sans l'option, la sortie ne contient que la mesure et son manifeste
test(sans_ecrire_graphes_aucun_autre_fichier) :-
    rfss_docs([a], D), rfss_outil(['a'-'99A(LICORNE)'], D, [], S), directory_files(S, Fs0), msort(Fs0, Fs),
    Fs == ['.', '..', 'MANIFESTE_requete_fermee.json', 'requete_fermee.jsonl'], !.
% AMB-13
test(fichier_de_graphes_existant_non_reecrit) :-
    rfss_docs([a], D), rfss_ecrire("ancien\n", G),
    rfss_refus(['a'-'99A(LICORNE)'], D, ['--ecrire-graphes', G]), read_file_to_string(G, T, []), T == "ancien\n".
% « refus avant toute écriture » : un refus des paires ne crée pas le fichier de graphes
test(un_refus_ne_cree_pas_le_fichier_de_graphes) :-
    rfss_docs([a], D), rfss_requetes_de_l_index(R),
    rfss_refus(['a'-'99A(ABSENTE)'], D, ['--requetes', R], avec_ecriture_de_graphes).

:- end_tests(rfss_allers_retours).

% =================================================================================================================================
% --sens : « Pour le texte ID seulement, les sens de K pour (langue, catégorie, mot) sont restreints à la liste donnée (intersection avec
% K:sens/4 ; un sens donné absent de K est signalé sens_absent_de_k sur la ligne, jamais ajouté). Les mots non listés gardent tous leurs
% sens. » ; « un mot restreint ne passe jamais par le repli sans sens ». A3 : toute restriction du lot a ici une intersection NON VIDE (les
% intersections vides sont des refus, groupe rfss_refus_sens) ; A5 : aussi_terme_de_la_requete.
:- begin_tests(rfss_sens, [condition(rfss_udpipe)]).

rfss_docs_sens([ _{id: "anim", description: "A lion.", langue: "en"},
                 _{id: "pers", description: "A lion.", langue: "en"},
                 _{id: "mixte", description: "A lion.", langue: "en"},
                 _{id: "ajout", description: "A lion.", langue: "en"},
                 _{id: "langue", description: "A lion.", langue: "en"},
                 _{id: "libre", description: "A lion.", langue: "en"},
                 _{id: "deux", description: "A lion and a unicorn.", langue: "en"},
                 _{id: "paire", description: "A lion and a unicorn.", langue: "en"},
                 _{id: "bilingue", description: "A lion.", langue: "en"},
                 _{id: "uaat", description: "A unicorn.", langue: "en"},
                 _{id: "usyn", description: "A unicorn.", langue: "en"},
                 _{id: "frlion", description: "Un lion est couché.", langue: "fr"},
                 _{id: "dlibre", description: "Un dragon est couché.", langue: "fr"} ]).
rfss_notations_sens(Id, ['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)']) :-
    memberchk(Id, ["anim", "pers", "mixte", "ajout", "langue", "libre", "bilingue"]).
rfss_notations_sens("deux", ['99A(LICORNE)', '99A(CREATURE)', '99A(ANIMAL)']).
rfss_notations_sens("paire", ['99A(LICORNE)', '99A(CREATURE)', '99A(ANIMAL)']).
rfss_notations_sens(Id, ['99A(CREATURE)']) :- memberchk(Id, ["uaat", "usyn"]).
rfss_notations_sens("frlion", ['99A(LION)', '99A(ANIMAL)']).
rfss_notations_sens("dlibre", ['99A(DRAGON)']).

rfss_ligne_sens("anim",     "en", "lion",    [102129165]).
rfss_ligne_sens("pers",     "en", "lion",    [110265070]).
rfss_ligne_sens("mixte",    "en", "lion",    [102129165, 999999999]).
rfss_ligne_sens("ajout",    "en", "lion",    [100007846, 102129165]).
rfss_ligne_sens("langue",   "fr", "lion",    [102129165]).
rfss_ligne_sens("deux",     "en", "lion",    [110265070]).
rfss_ligne_sens("paire",    "en", "lion",    [110265070]).
rfss_ligne_sens("paire",    "en", "unicorn", [110737964]).
rfss_ligne_sens("bilingue", "en", "lion",    [110265070]).
rfss_ligne_sens("bilingue", "fr", "lion",    [102129165]).
rfss_ligne_sens("uaat",     "en", "unicorn", ["aat:300379595"]).
rfss_ligne_sens("usyn",     "en", "unicorn", [110737964]).
rfss_ligne_sens("frlion",   "fr", "lion",    [999999999, 102129165]).
rfss_lignes_sens(Ds) :- findall(D, ( rfss_ligne_sens(I, L, M, S), rfss_s(I, L, M, "n", S, D) ), Ds).

rfss_lot_sens(s(Sans, Avec, KAvant, KApres, Paires, SensF)) :-
    rfss_docs_sens(Docs),
    findall(Id-N, ( member(D, Docs), rfss_notations_sens(D.id, Ns), atom_string(Id, D.id), member(N, Ns) ), Paires),
    rfss_outil(Paires, Docs, [], Sans),
    rfss_lignes_sens(Ls), rfss_jsonl(Ls, SensF),
    rfss_k(K), rfss_etat(K, KAvant), rfss_outil(Paires, Docs, ['--sens', SensF], Avec), rfss_etat(K, KApres).
rfss_sens_courant(Sans, Avec) :- rfss_fait(lot_sens, rfss_lot_sens, s(Sans0, Avec0, _, _, _, _)), Sans = Sans0, Avec = Avec0.
rfss_avec(Id, N, L) :- rfss_sens_courant(_, S), rfss_lignes(S, Ls), rfss_ligne_de(Ls, Id, N, L).
rfss_sans(Id, N, L) :- rfss_sens_courant(S, _), rfss_lignes(S, Ls), rfss_ligne_de(Ls, Id, N, L).

% prémisse (positif) : sans --sens, les deux sens de lion satisfont
test(sans_sens_les_deux_sens_satisfont) :-
    forall(member(N, ['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)']), ( rfss_sans(anim, N, L), rfss_etablie(L) )),
    rfss_sans(frlion, '99A(ANIMAL)', Lf), rfss_etablie(Lf),
    rfss_sans(dlibre, '99A(DRAGON)', Ld), rfss_etablie(Ld),
    rfss_sans(uaat, '99A(CREATURE)', Lu), rfss_etablie(Lu), !.

% un sens exclu ne satisfait plus un atome qu'il satisfaisait ; le sens gardé satisfait toujours
test(sens_exclu_ne_satisfait_plus) :-
    rfss_avec(anim, '99A(PERSONNE)', P), rfss_non_satisfaite(P),
    rfss_avec(pers, '99A(ANIMAL)', A), rfss_non_satisfaite(A), !.
test(sens_garde_satisfait_toujours) :-
    forall(member(Id-N, [anim-'99A(ANIMAL)', anim-'99A(ORGANISME)', anim-'99A(LION)',
                         pers-'99A(PERSONNE)', pers-'99A(ORGANISME)', pers-'99A(LION)']),
           ( rfss_avec(Id, N, L), rfss_etablie(L) )), !.

% pour le texte ID seulement : le même texte sous un autre identifiant garde tous ses sens
test(un_autre_texte_garde_tous_ses_sens) :-
    forall(member(N, ['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)']),
           ( rfss_avec(libre, N, L), rfss_etablie(L), rfss_sans(libre, N, L0), rfss_essentiel(L, E), rfss_essentiel(L0, E),
             L.sens_restreints == [] )),
    rfss_avec(dlibre, '99A(DRAGON)', D), rfss_etablie(D), D.sens_restreints == [], !.

% un mot non listé, dans le même texte, est inchangé
test(un_mot_non_liste_est_inchange) :-
    forall(member(N, ['99A(LICORNE)', '99A(CREATURE)']),
           ( rfss_avec(deux, N, L), rfss_sans(deux, N, L0), rfss_etablie(L), rfss_essentiel(L, E), rfss_essentiel(L0, E) )),
    rfss_avec(deux, '99A(ANIMAL)', A), rfss_non_satisfaite(A), rfss_sans(deux, '99A(ANIMAL)', A0), rfss_etablie(A0), !.
% limite : la restriction porte sur (langue, catégorie, mot) : une restriction française de « lion » ne touche pas le texte anglais (la
% catégorie : refus, groupe rfss_refus_sens)
test(autre_langue_sans_effet) :-
    forall(member(N, ['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)']),
           ( rfss_avec(langue, N, L), rfss_etablie(L), rfss_sans(langue, N, L0), rfss_essentiel(L, E), rfss_essentiel(L0, E) )), !.
% limite : clés voisines acceptées pour un même texte (A3 ne refuse que la même clé) : même mot dans deux langues, deux mots
test(meme_mot_deux_langues_chacune_la_sienne) :-
    rfss_avec(bilingue, '99A(PERSONNE)', P), rfss_etablie(P), rfss_avec(bilingue, '99A(ANIMAL)', A), rfss_non_satisfaite(A), !.
test(deux_mots_restreints_dans_un_texte) :-
    forall(member(N, ['99A(LICORNE)', '99A(CREATURE)']), ( rfss_avec(paire, N, L), rfss_etablie(L) )),
    rfss_avec(paire, '99A(ANIMAL)', A), rfss_non_satisfaite(A), !.

% un mot sans sens et NON listé garde le repli (négatif du refus : rfss_vide(mot_sans_sens_dans_k, ...))
test(mot_sans_sens_non_liste_garde_le_repli) :-
    rfss_avec(dlibre, '99A(DRAGON)', L), rfss_etablie(L), L.sens_restreints == [], !.

% un sens absent de K est signalé sur la ligne et jamais ajouté
rfss_signale(L) :- rfss_q(L, S), sub_string(S, _, _, _, "sens_absent_de_k").
rfss_ne_signale_rien(L) :-
    ( get_dict(sens_absent_de_k, L, V) -> memberchk(V, [[], null, false]) ; \+ rfss_signale(L) ).
test(sens_absent_signale_sur_chaque_ligne_du_texte) :-
    forall(( member(Id-Ns, [mixte-['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)'],
                            frlion-['99A(LION)', '99A(ANIMAL)']]), member(N, Ns) ),
           ( rfss_avec(Id, N, L), rfss_signale(L), rfss_q(L, S), sub_string(S, _, _, _, "999999999") )), !.
test(sens_presents_rien_de_signale) :-
    forall(member(Id, [anim, pers, libre, bilingue]),
           ( rfss_avec(Id, '99A(ANIMAL)', L), ( rfss_ne_signale_rien(L) -> true ; format(user_error, "~q~n", [L]), fail ) )), !.
test(intersection_le_sens_present_reste_malgre_l_absent) :-
    rfss_avec(mixte, '99A(ANIMAL)', A), rfss_etablie(A), rfss_avec(mixte, '99A(PERSONNE)', P), rfss_non_satisfaite(P),
    forall(member(N, ['99A(LION)', '99A(ANIMAL)']), ( rfss_avec(frlion, N, L), rfss_etablie(L) )), !.
% 100007846 est un nœud de K mais pas un sens de « lion » : ajouté, il satisferait « personne » ; le sens présent de la liste reste
test(un_sens_donne_hors_du_mot_n_est_jamais_ajoute) :-
    rfss_avec(ajout, '99A(PERSONNE)', P), rfss_non_satisfaite(P),
    forall(member(N, ['99A(LION)', '99A(ANIMAL)', '99A(ORGANISME)']), ( rfss_avec(ajout, N, L), rfss_etablie(L) )), !.
% AMB-9 (ligne 99A(LION) : son atome ne contient pas 100007846)
test(un_sens_donne_hors_du_mot_est_signale) :-
    rfss_avec(ajout, '99A(LION)', L), rfss_signale(L), rfss_q(L, S), sub_string(S, _, _, _, "100007846"), !.

% A5 : « Mot restreint qui est aussi le terme d'un atome de la requête : la restriction porte des deux côtés [...] ; la ligne porte
% aussi_terme_de_la_requete: true. » L'atome type(v(x), lion) reste satisfait par le sens « personne », restreint des deux côtés.
rfss_aussi(L) :- get_dict(aussi_terme_de_la_requete, L, true).
rfss_pas_aussi(L) :- ( get_dict(aussi_terme_de_la_requete, L, V) -> V == false ; true ).
rfss_exiger(G, L) :- ( call(G, L) -> true ; format(user_error, "~w : ~q~n", [G, L]), fail ).
test(mot_restreint_aussi_terme_de_la_requete) :-
    forall(member(Id-N, [anim-'99A(LION)', pers-'99A(LION)', mixte-'99A(LION)', frlion-'99A(LION)', paire-'99A(LICORNE)']),
           ( rfss_avec(Id, N, L), rfss_exiger(rfss_aussi, L) )),
    rfss_avec(pers, '99A(LION)', P), rfss_etablie(P), !.
% négatif (AMB-16) : atome désigné par un concept, mot non listé, atome d'un autre mot
test(mot_restreint_absent_de_la_requete) :-
    forall(member(Id-N, [anim-'99A(ANIMAL)', pers-'99A(PERSONNE)', pers-'99A(ORGANISME)', usyn-'99A(CREATURE)', deux-'99A(LICORNE)',
                         libre-'99A(LION)', dlibre-'99A(DRAGON)']),
           ( rfss_avec(Id, N, L), rfss_exiger(rfss_pas_aussi, L) )),
    forall(( member(Id, [anim, libre]), rfss_sans(Id, '99A(LION)', L0) ), rfss_exiger(rfss_pas_aussi, L0)), !.
% limite (AMB-16) : la même graphie dans une autre langue n'est pas le mot restreint
test(restriction_d_une_autre_langue_pas_aussi_terme) :-
    rfss_avec(langue, '99A(LION)', L), rfss_exiger(rfss_pas_aussi, L), !.
% A5 avec une requête donnée : le mot restreint au fond d'une disjonction ; désigné par un concept, non
test(aussi_terme_avec_une_requete_donnee) :-
    rfss_docs([e], D), rfss_s("e", "en", "lion", "n", [110265070], S0), rfss_jsonl([S0], F),
    rfss_jsonl([ _{notation: "99A(LICORNE)", langue: "en", requete: "ou([type(v(x), dragon), type(v(x), lion)])"},
                 _{notation: "99A(LION)", langue: "en", requete: "type(v(x), 100007846)"} ], R),
    rfss_outil(['e'-'99A(LICORNE)', 'e'-'99A(LION)'], D, ['--requetes', R, '--sens', F], S), rfss_lignes(S, Ls),
    rfss_ligne_de(Ls, e, '99A(LICORNE)', L1), rfss_exiger(rfss_aussi, L1),
    rfss_ligne_de(Ls, e, '99A(LION)', L2), rfss_etablie(L2), rfss_exiger(rfss_pas_aussi, L2), !.
% AMB-12
test(identifiant_de_sens_qui_est_un_atome) :-
    rfss_avec(uaat, '99A(CREATURE)', L1), rfss_non_satisfaite(L1), rfss_ne_signale_rien(L1),
    rfss_avec(usyn, '99A(CREATURE)', L2), rfss_etablie(L2), !.

% le champ sens_restreints : la restriction du texte, sur chacune de ses lignes ; vide pour un texte non listé
test(champ_sens_restreints) :-
    forall(member(N, ['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)']),
           ( rfss_avec(anim, N, L), is_list(L.sens_restreints), L.sens_restreints \== [],
             rfss_q(L.sens_restreints, S), sub_string(S, _, _, _, "lion"),
             rfss_avec(libre, N, L2), L2.sens_restreints == [],
             L.graphe_source == "lu", L.requete_source == "index" )), !.

% AMB-11
test(les_grandeurs_de_l_attribution_suivent_la_restriction) :-
    rfss_sans(pers, '99A(ANIMAL)', L0), L0.atomes = [A0], A0.atteignant == 1,
    rfss_avec(pers, '99A(ANIMAL)', L), L.atomes = [A], A.atteignant == 0, A.mots_atteignants == [], !.

% la restriction ne modifie pas le K sur le disque et n'en écrit pas un autre dans la sortie
test(k_sur_le_disque_inchange) :-
    rfss_fait(lot_sens, rfss_lot_sens, s(_, S, Avant, Apres, _, _)), Avant == Apres,
    directory_files(S, Fs0), msort(Fs0, ['.', '..', 'MANIFESTE_requete_fermee.json', 'requete_fermee.jsonl']), !.

% l'ordre des textes ne change aucune ligne : aucune restriction ne déborde d'un texte sur le suivant
test(permuter_les_paires_ne_change_aucune_ligne, [true(B == A)]) :-
    rfss_fait(lot_sens, rfss_lot_sens, s(_, S1, _, _, Paires, SensF)), rfss_docs_sens(Docs),
    reverse(Paires, P2), rfss_outil(P2, Docs, ['--sens', SensF], S2),
    rfss_lignes(S1, A0), msort(A0, A), rfss_lignes(S2, B0), msort(B0, B), !.

% limite : un fichier --sens vide ne restreint rien
test(fichier_de_sens_vide) :-
    rfss_docs([e], D), rfss_ecrire("", F), Pa = ['e'-'99A(ANIMAL)', 'e'-'99A(PERSONNE)'],
    rfss_outil(Pa, D, [], S0), rfss_outil(Pa, D, ['--sens', F], S1),
    rfss_essentiels(S0, E), rfss_essentiels(S1, E), rfss_lignes(S1, Ls), forall(member(L, Ls), L.sens_restreints == []), !.

% générateur : un sous-ensemble aléatoire NON VIDE des sens de lion, mêlé à des sens absents (A3 : les tirages sans aucun sens présent sont
% des refus, rfss_refus_sens:listes_aleatoires_sans_aucun_sens_present_refusees) ; l'attendu vient de K:sous (groupe rfss_premisses)
rfss_attendu_sens('99A(ANIMAL)', S) :- memberchk(102129165, S).
rfss_attendu_sens('99A(PERSONNE)', S) :- memberchk(110265070, S).
rfss_attendu_sens('99A(ORGANISME)', S) :- once(( member(X, S), memberchk(X, [102129165, 110265070]) )).
rfss_attendu_sens('99A(LION)', S) :- rfss_attendu_sens('99A(ORGANISME)', S).
rfss_tirage(S, Absents) :-
    random_permutation([102129165, 110265070], P), random_between(1, 2, K), length(Presents, K), append(Presents, _, P),
    random_permutation([999999999, 100007846, 110737964], Q), random_between(0, 2, J), length(Absents, J), append(Absents, _, Q),
    append(Presents, Absents, S0), random_permutation(S0, S).
test(sous_ensembles_aleatoires, [true(Ecarts == [])]) :-
    rfss_semer,
    findall(Id-S-A, ( between(1, 10, I), format(string(Id), "r~d", [I]), rfss_tirage(S, A) ), Tirages),
    findall(D-L, ( member(Id-S-_, Tirages), D = _{id: Id, description: "A lion.", langue: "en"}, rfss_s(Id, "en", "lion", "n", S, L) ), DL),
    pairs_keys_values(DL, Docs, Lignes), rfss_jsonl(Lignes, F),
    Ns = ['99A(LION)', '99A(ANIMAL)', '99A(PERSONNE)', '99A(ORGANISME)'],
    findall(A-N, ( member(Id-_-_, Tirages), atom_string(A, Id), member(N, Ns) ), Paires),
    rfss_outil(Paires, Docs, ['--sens', F], Sortie), rfss_lignes(Sortie, Ls),
    length(Ls, 40),
    findall(e(Id, S, N),
            ( member(Id-S-A, Tirages), member(N, Ns),
              \+ ( rfss_ligne_de(Ls, Id, N, L), ( rfss_attendu_sens(N, S) -> rfss_etablie(L) ; rfss_non_satisfaite(L) ),
                   ( A == [] -> rfss_ne_signale_rien(L) ; rfss_signale(L) ) ) ),
            Ecarts), !.

% les trois substitutions ensemble : la restriction vaut aussi pour le graphe donné et la requête donnée
test(avec_graphe_et_requete_donnes) :-
    rfss_docs([e], D),
    rfss_graphes([g("e", en, 'A lion and a unicorn.', [lion])], G),
    rfss_jsonl([_{notation: "99A(LICORNE)", langue: "en", requete: "type(v(x), 100007846)"}], R),
    rfss_s("e", "en", "lion", "n", [102129165], L0), rfss_jsonl([L0], F),
    rfss_outil(['e'-'99A(LICORNE)'], D, ['--graphes', G, '--requetes', R], S1), rfss_lignes(S1, [A]), rfss_etablie(A),
    rfss_outil(['e'-'99A(LICORNE)'], D, ['--graphes', G, '--requetes', R, '--sens', F], S2), rfss_lignes(S2, [B]),
    rfss_non_satisfaite(B), B.graphe_source == "donne", B.requete_source == "donnee", B.sens_restreints \== [], !.

:- end_tests(rfss_sens).

% =================================================================================================================================
% « Chaque ligne gagne graphe_source, requete_source, sens_restreints » ; « Le manifeste inscrit les chemins et sha256 des fichiers donnés
% et la version 1.1. »
:- begin_tests(rfss_champs_et_manifeste, [condition(rfss_udpipe)]).

test(champs_par_defaut_sur_chaque_ligne_meme_sans_requete_ni_description) :-
    rfss_docs([a, t], D), rfss_outil(['a'-'99A(LICORNE)', 'a'-'99A(SANS)', 't'-'99A(LICORNE)'], D, [], S), rfss_lignes(S, Ls),
    length(Ls, 3),
    forall(member(L, Ls), ( L.graphe_source == "lu", L.requete_source == "index", L.sens_restreints == [] )), !.
test(champs_sur_une_ligne_interrompue) :-
    rfss_docs([a], D), rfss_outil(['a'-'99A(LICORNE)'], D, ['--delai', '0.000001'], S), rfss_lignes(S, [L]),
    L.statut == "interrompu", L.graphe_source == "lu", L.requete_source == "index", L.sens_restreints == [], !.

% un objet du manifeste qui porte à la fois ce chemin et cette empreinte
rfss_inscrit(T, Chemin, Sha) :-
    is_dict(T), dict_pairs(T, _, Ps), pairs_values(Ps, Vs),
    (   memberchk(Chemin, Vs), memberchk(Sha, Vs) -> true ; member(V, Vs), rfss_inscrit(V, Chemin, Sha) ).
rfss_inscrit(T, Chemin, Sha) :- is_list(T), member(V, T), rfss_inscrit(V, Chemin, Sha).
rfss_sha(F, S) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]), atom_string(H, S).

test(manifeste_chemins_et_sha256_des_fichiers_donnes) :-
    rfss_docs([e], D),
    rfss_graphes([g("e", en, 'A lion and a unicorn.', [lion])], G),
    rfss_jsonl([_{notation: "99A(LION)", langue: "en", requete: "type(v(x), lion)"}], R),
    rfss_s("e", "en", "lion", "n", [102129165], L0), rfss_jsonl([L0], F),
    rfss_outil(['e'-'99A(LION)'], D, ['--graphes', G, '--requetes', R, '--sens', F], S), rfss_manifeste(S, M),
    forall(member(X, [G, R, F]),
           ( atom_string(X, XS), rfss_sha(X, H),
             ( rfss_inscrit(M, XS, H) -> true ; format(user_error, "manifeste sans ~w (~w)~n", [X, H]), fail ) )),
    sub_string(M.outil.version, _, _, _, "1.1"), !.
% négatif : un fichier non donné n'est pas inscrit
test(manifeste_sans_fichier_non_donne) :-
    rfss_docs([b], D), rfss_graphes([g("b", fr, 'Un lion est couché.', [lion])], G), rfss_requetes_de_l_index(R),
    rfss_outil(['b'-'99A(LION)'], D, ['--graphes', G], S), rfss_manifeste(S, M),
    rfss_sha(G, HG), atom_string(G, GS), rfss_inscrit(M, GS, HG),
    rfss_sha(R, HR), rfss_q(M, MS), \+ sub_string(MS, _, _, _, HR), !.
% limite : sans option, la version est tout de même 1.1
test(version_1_1_sans_option) :-
    rfss_docs([a], D), rfss_outil(['a'-'99A(LICORNE)'], D, [], S), rfss_manifeste(S, M),
    sub_string(M.outil.version, _, _, _, "1.1"), !.

:- end_tests(rfss_champs_et_manifeste).

% =================================================================================================================================
% « Sans elles, l'outil se comporte exactement comme la version 1.0, octet pour octet sur requete_fermee.jsonl » (AMB-14 : les trois champs
% ajoutés à chaque ligne sont retirés avant la comparaison)
:- begin_tests(rfss_non_regression, [condition(rfss_udpipe)]).

rfss_reference_1_0(F) :-
    rfss_racine(R), directory_file_path(R, 'tests/plunit/donnees_requete_fermee_substitution/requete_fermee_1_0.reference', F).
% un dépôt miroir : la version 1.0 à la place de l'outil, le moteur du dépôt courant
rfss_miroir(T) :-
    tmp_file(rfss_miroir, T), rfss_racine(R),
    directory_file_path(T, 'outils/mesure', M), make_directory_path(M),
    directory_file_path(M, 'requete_fermee.pl', O), rfss_reference_1_0(Ref), copy_file(Ref, O),
    directory_file_path(R, 'oedipamaas', S), directory_file_path(T, oedipamaas, S2), link_file(S, S2, symbolic),
    directory_file_path(R, 'outils/noyau', N), directory_file_path(T, 'outils/noyau', N2), link_file(N, N2, symbolic).

% une ligne de la version courante, sans les trois champs ajoutés, réécrite comme l'outil écrit
rfss_reecrire(Brute, S) :-
    rfss_parse(Brute, D0),
    foldl([K, A, B]>>( del_dict(K, A, _, B) -> true ; B = A ), [graphe_source, requete_source, sens_restreints], D0, D),
    with_output_to(string(S), json_write_dict(current_output, D, [width(0), null(null)])).

rfss_comparer_versions(Quoi, Paires, Docs, Extra) :-
    rfss_comparer_versions(Quoi, [], Paires, Docs, Extra, _).
% Lignes : les lignes de la version courante (les mêmes, hors les trois champs ajoutés, que celles de la 1.0)
rfss_comparer_versions(Quoi, Avant, Paires, Docs, Extra, Lignes) :-
    rfss_outil_base(Quoi, Avant, Paires, Docs, Extra, [], S11),
    rfss_miroir(T), rfss_paires(Paires, P), rfss_jsonl(Docs, E), rfss_base(Quoi, B), rfss_k(K), tmp_file(rfss_v10, S10),
    rfss_lancer_dans(T, Avant, [P, E, S10, '--base', B, '--k', K, '--k-essai'|Extra], [], Code, Err),
    (   Code == 0 -> true ; format(user_error, "~s~n", [Err]), fail ),
    rfss_lignes_brutes(S10, L10), rfss_lignes_brutes(S11, L11),
    % la réécriture est fidèle : appliquée à la 1.0, elle rend les mêmes octets
    maplist(rfss_reecrire, L10, L10r), L10r == L10,
    maplist(rfss_reecrire, L11, L11r),
    (   L11r == L10 -> true ; format(user_error, "1.0 : ~w~n1.1 : ~w~n", [L10, L11r]), fail ),
    length(L10, N), length(Paires, N),
    maplist(rfss_parse, L11, Lignes).

% --- l'interruption, sans course ------------------------------------------------------------------------------------------------
% Un délai de 1 µs était à la portée de l'horloge : la lecture d'un texte pouvait finir avant l'alarme, et les deux processus
% rendaient alors des `etape` différentes (« lecture » dans l'un, « noyau » dans l'autre) : test instable.
% Lecture : 1e-300 s disparaît dans l'addition à l'heure du début (échéance = début) : l'échéance est passée avant toute lecture.
% Noyau : un crochet posé par -g ralentit satisfaction:satisfaire/5 quand elle reçoit temps(_) (jamais à l'échauffement, qui n'en
% passe pas) ; la lecture a 5 s, l'alarme réelle tombe pendant la satisfaction. La paire suivante du même texte trouve l'échéance
% passée. Le sommeil est borné : sans interruption, le statut serait rendu et le test échouerait.
rfss_crochet_noyau_lent(['-g', G]) :-
    G = 'use_module(library(prolog_wrap)), wrap_predicate(satisfaction:satisfaire(_,_,_,O,_), rfss_lent, W, ((memberchk(temps(_), O) -> sleep(60) ; true), W))'.

rfss_etapes(Lignes, Es) :-
    findall(I-N-St-Et,
            ( member(L, Lignes), atom_string(I, L.id_texte), atom_string(N, L.notation), atom_string(St, L.statut),
              ( get_dict(etape, L, Et0) -> atom_string(Et, Et0) ; Et = aucune ) ),
            Es).

test(la_reference_est_la_version_1_0) :-
    rfss_reference_1_0(F), crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]),
    H == '0398d7a6ccbb3b20c31da9204d554fe90b5b063c158dba12542bfe7e0326fbfc', !.

test(jeu_de_la_specification) :-
    rfss_comparer_versions(spec,
        ['a'-'25F(LICORNE)', 'b'-'25F(LION,LICORNE)', 'c'-'25F(LION)', 'a'-'25F(LION)', 'b'-'99(SANS)', 'v'-'25F(LION)', 't'-'25F(LICORNE)',
         'f'-'41D(FEMME)(JEUNE)', 'f'-'46A(TENIR)'],
        [ _{id: "a", description: "Une licorne est couchée.", langue: "fr"},
          _{id: "b", description: "Un lion et une licorne.", langue: "fr"},
          _{id: "c", description: "A lion and a unicorn.", langue: "en"},
          _{id: "v", description: "Il n'y a pas de licorne.", langue: "fr"},
          _{id: "t", titre: "Une licorne", langue: "fr"},
          _{id: "f", description: "Une jeune femme tient une licorne.", langue: "fr"} ], []), !.
test(jeu_de_l_implementeur) :-
    rfss_comparer_versions(impl, ['b'-'T1', 'a'-'T1', 'a'-'T2', 'a'-'T3', 'a'-'T4', 'r'-'T5', 'a'-'T6', 't'-'T1'],
        [ _{id: "a", description: "Une licorne est couchée.", langue: "fr"}, _{id: "b", description: "Un dragon est couché.", langue: "fr"},
          _{id: "t", titre: "Licorne", langue: "fr"}, _{id: "r", description: "Une femme tient une licorne.", langue: "fr"} ], []), !.
% limite : interruption (échéance passée avant la lecture)
test(delai_quasi_nul) :-
    rfss_docs([a, b], D),
    rfss_comparer_versions(subst, [], ['a'-'99A(LICORNE)', 'b'-'99A(LION)', 'a'-'99A(SANS)'], D, ['--delai', '1.0e-300'], Ls),
    rfss_etapes(Ls, Es),
    Es == [ a-'99A(LICORNE)'-interrompu-lecture, b-'99A(LION)'-interrompu-lecture, a-'99A(SANS)'-sans_requete-aucune ], !.
% limite : interruption dans le noyau, lecture faite (alarme pendant la satisfaction, puis échéance déjà passée pour la paire suivante)
test(delai_atteint_dans_le_noyau) :-
    rfss_docs([a, b], D), rfss_crochet_noyau_lent(C),
    rfss_comparer_versions(subst, C, ['a'-'99A(LICORNE)', 'a'-'99A(LION)', 'b'-'99A(LION)', 'a'-'99A(SANS)'], D, ['--delai', '5'], Ls),
    rfss_etapes(Ls, Es),
    Es == [ a-'99A(LICORNE)'-interrompu-noyau, a-'99A(LION)'-interrompu-noyau, b-'99A(LION)'-interrompu-noyau,
            a-'99A(SANS)'-sans_requete-aucune ], !.
% propriété (graine) : des lots aléatoires sur la base de substitution
test(lots_aleatoires) :-
    rfss_semer,
    Textes = ["Une licorne est couchée.", "Un lion et une licorne.", "Il n'y a pas de lion.", "Un dragon dort.", "Saint Georges et un lion.",
              "Une jeune femme tient une licorne sur une table."],
    findall(_{id: Id, description: Tx, langue: "fr"},
            ( between(1, 6, I), format(string(Id), "n~d", [I]), random_member(T1, Textes), random_member(T2, Textes),
              atomics_to_string([T1, T2], " ", Tx) ), Docs),
    Ns = ['99A(LION)', '99A(LICORNE)', '99A(ANIMAL)', '99A(DRAGON)', '99A(SANS)', '99A(FORMES1)', '99A(FORMES2)'],
    findall(A-N, ( member(D, Docs), atom_string(A, D.id), random_permutation(Ns, P), length(S, 3), append(S, _, P), member(N, S) ), Pa0),
    random_permutation(Pa0, Paires),
    rfss_comparer_versions(subst, Paires, Docs, []), !.

:- end_tests(rfss_non_regression).

% =================================================================================================================================
% « Rien de ces options n'est accessible depuis la commande ni depuis le K de production. »
:- begin_tests(rfss_isolation).

test(aucun_module_de_oedipamaas_ne_charge_l_outil, [true(Fautifs == [])]) :-
    rfss_racine(R), directory_file_path(R, oedipamaas, Dir),
    findall(F, ( directory_member(Dir, F, [recursive(true), extensions([pl]), file_type(regular)]),
                 read_file_to_string(F, T, [encoding(utf8)]),
                 once(( member(M, ["requete_fermee", "ecrire-graphes", "sens_restreints"]), sub_string(T, _, _, _, M) )) ),
            Fautifs).

test(la_commande_refuse_ces_options, [forall(member(O, ['--graphes', '--requetes', '--sens', '--ecrire-graphes']))]) :-
    rfss_racine(R), tmp_file(rfss_cmd, Sortie), rfss_jsonl([_{id: "a", description: "Un lion.", langue: "fr"}], E),
    rfss_base(B), rfss_ecrire("", F),
    process_create(path(swipl), ['oedipamaas/socle/commande.pl', '--base', B, '--entree', E, '--sortie', Sortie, O, F],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8', 'OEDIPAMAAS_INDEX_PERIME'=accepter]), stdout(null), stderr(pipe(Er)), process(P)]),
    read_string(Er, _, Err), close(Er), process_wait(P, exit(Code)),
    Code == 2, sub_string(Err, _, _, _, "option inconnue"), \+ exists_file(Sortie), !.

:- end_tests(rfss_isolation).

% =================================================================================================================================
% AJOUTS d'après les Amendements 2 et 3 et les points 1 à 5 de la revue de substitution (REVUE.md). Les statuts attendus viennent de
% docs/NOYAU.md, § 3 (bonne forme), § 4.1 (appuis de nombre/2) et § 4.4 (statuts) ; les noms de refus, de l'Amendement 3 (A3-1, A3-2).

% =================================================================================================================================
% Aides des autres groupes de ce fichier (chaque groupe est un module plunit_<nom>) : elles sont appelées qualifiées.
rfss_doc_en(Id, _{id: Id, description: "A lion and a unicorn.", langue: "en"}).

% =================================================================================================================================
% Amendement 2 : « nombre(V, K), contrainte du noyau (docs/NOYAU.md, § 3), est admis dans --requetes avec K entier >= 1 [...] Un K nul ou
% non entier reste refusé. » « Au sommet » est lu comme : membre de la conjonction de plus haut niveau (seule, la contrainte ne lie aucune
% variable : requête mal formée, NOYAU § 3 ; refus déjà contrôlé). § 4.1 : un membre présent a le nombre K (appui positif) ; il a un autre
% nombre (appui négatif, statut ecartee, § 4.4) ; le graphe ne dit aucun nombre (inconnue). Sous un « ou » dont l'autre branche n'est pas
% attestée, un autre nombre n'établit rien (§ 4.2).

rfss_graphe_nombre(Nombre, Fs) :-
    rfss_graphe(fr, 'Deux licornes sont couchées.', [licorne], F0),
    ( Nombre == aucun -> Fs = F0 ; append(F0, [nombre(e1, Nombre)], Fs) ).

rfss_corps_nombre(sommet, K, et([type(v(x), licorne), nombre(v(x), K)])).
rfss_corps_nombre(sous_ou, K, ou([type(v(x), dragon), et([type(v(x), licorne), nombre(v(x), K)])])).
rfss_corps_nombre(profond, K, et([type(v(x), licorne), ou([type(v(x), dragon), et([nombre(v(x), K), type(v(x), licorne)])])])).

rfss_attendu_nombre(_, K, K, etablie) :- !.
rfss_attendu_nombre(_, _, aucun, inconnue) :- !.
rfss_attendu_nombre(sommet, _, _, ecartee) :- !.
rfss_attendu_nombre(_, _, _, non_etablie).

rfss_statut_conforme(etablie, L) :- rfss_etablie(L).
rfss_statut_conforme(ecartee, L) :- L.statut == "ecartee".
rfss_statut_conforme(inconnue, L) :- L.statut == "inconnue".
rfss_statut_conforme(non_etablie, L) :- memberchk(L.statut, ["inconnue", "ecartee"]).

% Cas : cas(Forme, K demandé, nombre du graphe) ; une notation 99B(NN) et un texte nNN par cas, tous dans une exécution
rfss_lot_nombre(Cas, Ecarts) :-
    rfss_charger_k, length(Cas, N), N >= 1, N =< 24,
    findall(x(Id, Not, Corps, G, Att),
            ( nth1(I, Cas, cas(Forme, K, Dit)), format(string(Id), "n~d", [I]), format(atom(Not), "99B(~|~`0t~d~2+)", [I]),
              rfss_corps_nombre(Forme, K, Corps), rfss_graphe_nombre(Dit, G), rfss_attendu_nombre(Forme, K, Dit, Att) ),
            Xs),
    forall(member(x(_, Not, Corps, G, _), Xs),
           ( requetes:bien_formee(requete(Not, Corps), []), assertions:valider(G, []) )),
    findall(D, ( member(x(_, Not, C, _, _), Xs), rfss_req(Not, fr, C, D) ), Rs), rfss_jsonl(Rs, RF),
    findall(D, ( member(x(Id, _, _, G, _), Xs), rfss_ligne_graphe(Id, G, D) ), Gs), rfss_jsonl(Gs, GF),
    findall(_{id: Id, description: "Deux licornes sont couchées.", langue: "fr"}, member(x(Id, _, _, _, _), Xs), Docs),
    findall(IdA-Not, ( member(x(Id, Not, _, _, _), Xs), atom_string(IdA, Id) ), Paires),
    rfss_outil(Paires, Docs, ['--graphes', GF, '--requetes', RF], S), rfss_lignes(S, Ls), length(Ls, N),
    findall(ecart(Id, Corps, Att, Vu),
            ( member(x(Id, Not, Corps, G, Att), Xs),
              \+ ( rfss_ligne_de(Ls, Id, Not, L), rfss_statut_conforme(Att, L), L.requete_source == "donnee",
                   rfss_q(requete(Not, Corps), Q), L.requete == Q,
                   plunit_rfss_requetes:rfss_direct(G, requete(Not, Corps), fr, St-_), L.statut == St ),
              ( rfss_ligne_de(Ls, Id, Not, L2) -> Vu = L2.statut ; Vu = absente ) ),
            Ecarts).

:- begin_tests(rfss_amendement2, [condition(rfss_udpipe)]).

% positif (au sommet et enfoui) : la ligne est évaluée, le nombre attesté établit la requête
test(nombre_deux_admis_et_evalue, [true(E == [])]) :-
    rfss_lot_nombre([cas(sommet, 2, 2), cas(sous_ou, 2, 2), cas(profond, 2, 2)], E), !.
% négatif : un autre nombre attesté n'établit pas (au sommet : écartée) ; le nombre non dit laisse la requête inconnue
test(autre_nombre_ou_nombre_absent, [true(E == [])]) :-
    rfss_lot_nombre([cas(sommet, 2, 3), cas(sous_ou, 2, 3), cas(profond, 2, 3),
                     cas(sommet, 2, aucun), cas(sous_ou, 2, aucun), cas(profond, 2, aucun)], E), !.
% limite : K = 1 (borne) et un grand K sont admis et évalués
test(bornes_un_et_grand_entier, [true(E == [])]) :-
    rfss_lot_nombre([cas(sommet, 1, 1), cas(sous_ou, 1, 1), cas(sommet, 1, 2), cas(sommet, 1000000, 1000000),
                     cas(profond, 1000000, 999999)], E), !.
% propriété générale (graine) : statut selon la comparaison du nombre demandé et du nombre dit, à toute profondeur
test(nombres_aleatoires, [true(E == [])]) :-
    rfss_semer,
    findall(cas(F, K, D),
            ( between(1, 12, _), random_member(F, [sommet, sous_ou, profond]), random_between(1, 4, K),
              random_between(1, 4, D0), random_member(D, [D0, K, aucun]) ),
            Cas),
    rfss_lot_nombre(Cas, E), !.

:- end_tests(rfss_amendement2).

% négatif de l'Amendement 2 (aucun UDPipe nécessaire) : K nul, négatif ou non entier, contrainte sur une variable qu'aucun atome ne lie
:- begin_tests(rfss_amendement2_refus).

rfss_nombre_refuse("et([type(v(x), lion), nombre(v(x), -2)])").
rfss_nombre_refuse("et([type(v(x), lion), nombre(v(x), 2.0)])").
rfss_nombre_refuse("et([type(v(x), lion), nombre(v(x), \"2\")])").
rfss_nombre_refuse("ou([type(v(x), lion), et([type(v(x), licorne), nombre(v(x), 2.0)])])").
rfss_nombre_refuse("ou([type(v(x), lion), et([type(v(x), licorne), nombre(v(x), 0)])])").
rfss_nombre_refuse("et([type(v(x), lion), nombre(v(y), 2)])").
test(nombre_refuse, [forall(rfss_nombre_refuse(C))]) :- plunit_rfss_refus_requetes:rfss_refus_corps(C).

:- end_tests(rfss_amendement2_refus).

% =================================================================================================================================
% Dossiers protégés de --ecrire-graphes : le dossier de --k (A3-1) et la base (revue, point 4). Terrain jetable : copies du K de test et de
% la base, un dossier extérieur, un voisin au nom préfixé ; les originaux partagés ne sont jamais donnés à l'outil ici.
rfss_copier_dossier(Src, Dst) :-
    make_directory_path(Dst),
    forall(directory_member(Src, F, [recursive(true), file_type(regular), hidden(true)]),
           ( directory_file_path(Src, Rel, F), directory_file_path(Dst, Rel, G), file_directory_name(G, DG),
             make_directory_path(DG), copy_file(F, G) )).

% t(Dossier, K, Base, Protege) : Protege est la copie (du K ou de la base) que --ecrire-graphes ne doit pas toucher
rfss_terrain(Quoi, t(D, K, B, P)) :-
    rfss_k(K0), rfss_base(B0), tmp_file(rfss_terrain, D), make_directory_path(D),
    atomic_list_concat([D, '/k'], K), atomic_list_concat([D, '/base'], B),
    rfss_copier_dossier(K0, K), rfss_copier_dossier(B0, B),
    ( Quoi == k -> P = K, V = '/k_voisin' ; P = B, V = '/base_voisin' ),
    atomic_list_concat([D, V], Voisin), atomic_list_concat([D, '/dehors'], Dehors),
    make_directory_path(Voisin), make_directory_path(Dehors).

% un fichier existant du dossier protégé
rfss_fichier_protege(k, 'k.pl').
rfss_fichier_protege(base, 'requetes_index.pl').

% rfss_chemin(+Forme, +Terrain, +NomDansLeProtege, +Existe, -F, -ParLien) : F désigne le fichier Nom du dossier protégé
rfss_chemin(direct, t(_, _, _, P), Nom, _, F, non) :- directory_file_path(P, Nom, F).
rfss_chemin(point_point, t(D, _, _, P), Nom, _, F, non) :-
    file_base_name(P, Base), atomic_list_concat([D, '/dehors/../', Base, '/', Nom], F).
rfss_chemin(lien_de_dossier, t(D, _, _, P), Nom, _, F, non) :-
    atomic_list_concat([D, '/dehors/lien'], L), link_file(P, L, symbolic), directory_file_path(L, Nom, F).
rfss_chemin(protege_donne_par_un_lien, t(_, _, _, P), Nom, _, F, oui) :- directory_file_path(P, Nom, F).
rfss_chemin(lien_dur, t(D, _, _, P), Nom, oui, F, non) :-
    directory_file_path(P, Nom, A), atomic_list_concat([D, '/dehors/dur'], F), link_file(A, F, hard).
rfss_chemin(lien_vers_un_fichier, t(D, _, _, P), Nom, oui, F, non) :-
    directory_file_path(P, Nom, A), atomic_list_concat([D, '/dehors/symbolique'], F), link_file(A, F, symbolic).
rfss_chemin(lien_pendant, t(D, _, _, P), Nom, non, F, non) :-
    directory_file_path(P, Nom, A), atomic_list_concat([D, '/dehors/pendant'], F), link_file(A, F, symbolic).

rfss_motif_protege(k, "ecrire_graphes_dans_le_k").
rfss_motif_protege(base, "ecrire_graphes_dans_la_base").

rfss_argv_terrain(Quoi, t(D, K0, B0, P), ParLien, F, Extra, Argv, Sortie) :-
    (   ParLien == oui
    ->  atomic_list_concat([D, '/lien_du_protege'], L), link_file(P, L, symbolic),
        ( Quoi == k -> K = L, B = B0 ; K = K0, B = L )
    ;   K = K0, B = B0 ),
    rfss_paires(['a'-'99A(LICORNE)'], Pa), rfss_docs([a], Docs), rfss_jsonl(Docs, E), tmp_file(rfss_sortie_p, Sortie),
    append([Pa, E, Sortie, '--base', B, '--k', K, '--k-essai', '--ecrire-graphes', F], Extra, Argv).

% refus : code 2, motif, aucune sortie, K et base copiés intacts (contenu et liste des fichiers)
rfss_refus_protege(Quoi, Forme, Nom, Existe) :-
    rfss_terrain(Quoi, T), T = t(_, K, B, _), rfss_etat(K, K0), rfss_etat(B, B0),
    rfss_chemin(Forme, T, Nom, Existe, F, ParLien),
    ( Existe == oui -> Extra = ['--ecraser'] ; Extra = [] ),
    rfss_argv_terrain(Quoi, T, ParLien, F, Extra, Argv, Sortie),
    rfss_lancer(Argv, [], Code, Err),
    rfss_motif_protege(Quoi, Motif),
    (   Code == 2, sub_string(Err, _, _, _, Motif), \+ exists_directory(Sortie), \+ exists_file(Sortie),
        rfss_etat(K, K0), rfss_etat(B, B0)
    ->  true
    ;   ( rfss_etat(K, K0), rfss_etat(B, B0) -> I = oui ; I = non ),
        format(user_error, "refus ~s attendu (~w, ~w) : code=~w, K et base intacts : ~w~n~s~n", [Motif, Forme, Nom, Code, I, Err]),
        fail ).

rfss_forme_protegee(direct,                    non).
rfss_forme_protegee(direct,                    oui).
rfss_forme_protegee(point_point,               non).
rfss_forme_protegee(lien_de_dossier,           non).
rfss_forme_protegee(lien_de_dossier,           oui).
rfss_forme_protegee(protege_donne_par_un_lien, non).
rfss_forme_protegee(lien_dur,                  oui).
rfss_forme_protegee(lien_vers_un_fichier,      oui).
rfss_forme_protegee(lien_pendant,              non).

rfss_nom_protege(Quoi, oui, N) :- rfss_fichier_protege(Quoi, N).
rfss_nom_protege(_, non, 'graphes_neufs.jsonl').

% accepté : un dossier voisin dont le nom a celui du dossier protégé pour préfixe, et un fichier extérieur
rfss_accepte_hors(Quoi, Ou) :-
    rfss_terrain(Quoi, T), T = t(D, K, B, _), rfss_etat(K, K0), rfss_etat(B, B0),
    ( Ou == voisin -> ( Quoi == k -> V = '/k_voisin/g.jsonl' ; V = '/base_voisin/g.jsonl' ) ; V = '/dehors/g.jsonl' ),
    atomic_list_concat([D, V], F),
    rfss_argv_terrain(Quoi, T, non, F, [], Argv, Sortie),
    rfss_lancer(Argv, [], Code, Err),
    (   Code == 0, exists_file(F), exists_directory(Sortie), rfss_etat(K, K0), rfss_etat(B, B0) -> true
    ;   format(user_error, "accepté attendu : code=~w~n~s~n", [Code, Err]), fail ).

% générateur : un fichier quelconque du dossier protégé (ou un nom neuf, parfois dans un sous-dossier absent exclu), sous une forme quelconque
rfss_tirages_proteges(Quoi, N, Tirages) :-
    rfss_k(K0), rfss_base(B0), ( Quoi == k -> Src = K0 ; Src = B0 ),
    findall(R, ( directory_member(Src, F, [file_type(regular)]), directory_file_path(Src, R, F) ), Rs0), msort(Rs0, Rs),
    findall(t(Forme, Nom, Existe),
            ( between(1, N, I),
              findall(Fo-Ex, rfss_forme_protegee(Fo, Ex), Formes), random_member(Forme-Existe, Formes),
              ( Existe == oui -> random_member(Nom, Rs) ; format(atom(Nom), "neuf_~d.jsonl", [I]) ) ),
            Tirages).

% A3-1 : « --ecrire-graphes F est refusé (code 2, avant toute écriture) si F est dans le dossier de --k [...] : refus
% ecrire_graphes_dans_le_k(F), mêmes cas que pour la base (chemin direct, lien de dossier, lien dur, lien pendant). »
:- begin_tests(rfss_a3_k_protege).

test(ecrire_graphes_dans_le_k_refuse, [forall(rfss_forme_protegee(Forme, Existe))]) :-
    rfss_nom_protege(k, Existe, Nom), rfss_refus_protege(k, Forme, Nom, Existe).
test(chaque_fichier_du_k_protege,
     [forall(member(Nom, ['manifeste.pl', 'jugements.pl', 'violations.pl', 'rapport.txt']))]) :-
    rfss_refus_protege(k, direct, Nom, oui).
test(tirages_aleatoires_dans_le_k) :-
    rfss_semer, rfss_tirages_proteges(k, 6, Ts),
    forall(member(t(F, N, E), Ts), rfss_refus_protege(k, F, N, E)).
% négatif et limite : hors du K, même sous un nom préfixé, le fichier est écrit
test(hors_du_k_accepte, [condition(rfss_udpipe), forall(member(Ou, [voisin, dehors]))]) :- rfss_accepte_hors(k, Ou).

:- end_tests(rfss_a3_k_protege).

% revue, point 4 : « --ecrire-graphes peut écraser un fichier de la base » ; A3-2 : ecrire_graphes_dans_la_base
:- begin_tests(rfss_revue_base_protegee).

test(ecrire_graphes_dans_la_base_refuse, [forall(rfss_forme_protegee(Forme, Existe))]) :-
    rfss_nom_protege(base, Existe, Nom), rfss_refus_protege(base, Forme, Nom, Existe).
test(tirages_aleatoires_dans_la_base) :-
    rfss_semer, rfss_tirages_proteges(base, 6, Ts),
    forall(member(t(F, N, E), Ts), rfss_refus_protege(base, F, N, E)).
test(hors_de_la_base_accepte, [condition(rfss_udpipe), forall(member(Ou, [voisin, dehors]))]) :- rfss_accepte_hors(base, Ou).

:- end_tests(rfss_revue_base_protegee).

% =================================================================================================================================
% revue, point 5 : « sortie partielle si le fichier de graphes ne s'ouvre pas ». Attendu : code 2 (refus avant toute écriture), aucun
% requete_fermee.jsonl ni manifeste ; une sortie ancienne (--ecraser) reste telle quelle.
:- begin_tests(rfss_revue_sortie_partielle, [condition(rfss_udpipe)]).

rfss_inouvrable(proc, '/proc/rfss_graphes_inouvrable.jsonl').
rfss_inouvrable(nom_trop_long(N), F) :-
    tmp_file(rfss_long, D), make_directory_path(D), length(Cs, N), maplist(=(0'x), Cs), atom_codes(A, Cs),
    directory_file_path(D, A, F).

rfss_lancer_graphes(F, Sortie, Extra, Code, Err) :-
    rfss_paires(['a'-'99A(LICORNE)'], P), rfss_docs([a], Docs), rfss_jsonl(Docs, E), rfss_base(B), rfss_k(K),
    rfss_lancer([P, E, Sortie, '--base', B, '--k', K, '--k-essai', '--ecrire-graphes', F|Extra], [], Code, Err).

rfss_aucune_sortie_partielle(F) :-
    tmp_file(rfss_partielle, S), rfss_lancer_graphes(F, S, [], Code, Err),
    (   Code == 2, Err \== "", \+ exists_directory(S), \+ exists_file(S) -> true
    ;   format(user_error, "~w : code=~w sortie=~w~n~s~n", [F, Code, S, Err]), fail ).

test(fichier_de_graphes_inouvrable_aucune_sortie, [forall(member(Cas, [proc, nom_trop_long(300)]))]) :-
    rfss_inouvrable(Cas, F), rfss_aucune_sortie_partielle(F).
% limite : une sortie ancienne n'est ni effacée ni remplacée
test(sortie_ancienne_intacte, [forall(member(Cas, [proc, nom_trop_long(300)]))]) :-
    rfss_inouvrable(Cas, F), tmp_file(rfss_ancienne, S), make_directory_path(S),
    forall(member(N, ['requete_fermee.jsonl', 'MANIFESTE_requete_fermee.json', 'autre.txt']),
           ( directory_file_path(S, N, P), setup_call_cleanup(open(P, write, St), write(St, ancien), close(St)) )),
    rfss_etat(S, Avant), rfss_lancer_graphes(F, S, ['--ecraser'], 2, _), rfss_etat(S, Apres), Avant == Apres.
% générateur : des noms de fichier au-delà de la limite du système de fichiers, de longueur tirée
test(noms_trop_longs_tires) :-
    rfss_semer,
    forall(between(1, 3, _),
           ( random_between(256, 2000, N), rfss_inouvrable(nom_trop_long(N), F), rfss_aucune_sortie_partielle(F) )).
% négatif : un fichier qui s'ouvre donne les trois écritures
test(fichier_ouvrable_tout_est_ecrit) :-
    tmp_file(rfss_w, F), tmp_file(rfss_partielle, S), rfss_lancer_graphes(F, S, [], 0, _),
    exists_file(F), directory_files(S, Fs0), msort(Fs0, ['.', '..', 'MANIFESTE_requete_fermee.json', 'requete_fermee.jsonl']), !.

:- end_tests(rfss_revue_sortie_partielle).

% =================================================================================================================================
% A3-3 : « le contrôle de forme des mots restreints (sens_mot_non_normalise) ne porte que sur un texte dont le graphe est évalué. Si le
% graphe donné du texte est invalide, ses lignes sont graphe_invalide (priorités A6) et ses restrictions ne refusent pas le lot ; elles
% restent citées dans sens_restreints. Une lecture interrompue [...] ne refuse pas non plus le lot pour ce motif. »
:- begin_tests(rfss_a3_graphe_non_evalue, [condition(rfss_udpipe)]).

% des casses seulement : K:sens/4 ne rend aucun sens pour « lion » entouré de blancs (la prémisse l'a montré), ce qui relèverait aussi du
% refus d'intersection vide (A3), que A3-3 ne vise pas explicitement
rfss_variante("Lion").
rfss_variante("LION").
rfss_variante("LiOn").
rfss_variante("lioN").

% prémisse : K lit chaque variante comme le mot lion (l'intersection de la restriction n'est donc pas vide)
test(premisse_variantes_dans_k, [forall(rfss_variante(V))]) :-
    rfss_charger_k, atom_string(A, V), findall(S, connaissances_k:sens(en, n, A, S), S0), sort(S0, Ss),
    memberchk(102129165, Ss), !.

rfss_graphe_invalide(avec_la_variante(V), Fs) :-
    atom_string(W, V), rfss_graphe(en, 'A lion and a unicorn.', [W], F0), exclude([X]>>(X = polarite(_, _)), F0, Fs).
rfss_graphe_invalide(avec_le_mot_canonique, Fs) :-
    rfss_graphe(en, 'A lion and a unicorn.', [lion], F0), exclude([X]>>(X = polarite(_, _)), F0, Fs).
rfss_graphe_invalide(entite_seule, [entite(e1, 'Lion', p1)]).
rfss_graphe_invalide(liste_vide, []).

rfss_restriction_citee(L, Mot) :- L.sens_restreints \== [], rfss_q(L.sens_restreints, S), sub_string(S, _, _, _, Mot).
% un lot : un texte par cas Id-Variante-Graphe (invalide, restreint), et le texte « ok » au graphe valide restreint à la forme canonique
rfss_lot_invalide(Cas, Ls) :-
    findall(t(Id, V, Fs), member(Id-V-Fs, Cas), Ts),
    forall(member(t(_, _, Fs), Ts), ( assertions:valider(Fs, E), E \== [] )),
    rfss_graphe(en, 'A lion and a unicorn.', [lion], Valide),
    findall(D, ( member(t(Id, _, Fs), Ts), rfss_ligne_graphe(Id, Fs, D) ), Gs0), rfss_ligne_graphe("ok", Valide, Gok),
    rfss_jsonl([Gok|Gs0], GF),
    findall(D, ( member(t(Id, V, _), Ts), rfss_s(Id, "en", V, "n", [102129165], D) ), Ss0),
    rfss_s("ok", "en", "lion", "n", [102129165], Sok), rfss_jsonl([Sok|Ss0], SF),
    findall(D, ( member(t(Id, _, _), Ts), rfss_doc_en(Id, D) ), Ds0), rfss_doc_en("ok", Dok),
    findall(IdA-N, ( member(t(Id, _, _), Ts), atom_string(IdA, Id), member(N, ['99A(LION)', '99A(PERSONNE)']) ), Pa0),
    append(Pa0, [ok-'99A(PERSONNE)', ok-'99A(ANIMAL)'], Pa),
    rfss_outil(Pa, [Dok|Ds0], ['--graphes', GF, '--sens', SF], S), rfss_lignes(S, Ls).

rfss_verifier_lot_invalide(Cas) :-
    rfss_lot_invalide(Cas, Ls),
    forall(member(Id-V-_, Cas),
           forall(member(N, ['99A(LION)', '99A(PERSONNE)']),
                  ( rfss_ligne_de(Ls, Id, N, L), L.statut == "graphe_invalide", L.graphe_source == "donne",
                    rfss_restriction_citee(L, V) ))),
    rfss_ligne_de(Ls, ok, '99A(PERSONNE)', P), rfss_non_satisfaite(P),
    rfss_ligne_de(Ls, ok, '99A(ANIMAL)', A), rfss_etablie(A).

% positif : le scénario de la contre-vérification (mot non canonique dans un graphe invalide), et les graphes invalides voisins
test(graphe_invalide_restriction_non_canonique_pas_de_refus,
     [forall(member(Forme, [avec_la_variante("Lion"), avec_le_mot_canonique, entite_seule, liste_vide]))]) :-
    rfss_graphe_invalide(Forme, Fs), rfss_verifier_lot_invalide(["e"-"Lion"-Fs]), !.
% propriété générale (graine) : plusieurs textes invalides, variante et graphe tirés, dans un même lot
test(textes_invalides_aleatoires) :-
    rfss_semer,
    findall(Id-V-Fs,
            ( between(1, 5, I), format(string(Id), "i~d", [I]), findall(X, rfss_variante(X), Vs), random_member(V, Vs),
              random_member(Forme, [avec_la_variante(V), avec_le_mot_canonique, entite_seule, liste_vide]),
              rfss_graphe_invalide(Forme, Fs) ),
            Cas),
    rfss_verifier_lot_invalide(Cas), !.

% négatif : la même restriction sur un graphe valide (donc évalué) reste refusée, avec la forme attendue (A3-2)
rfss_refus_forme(Extra, Paires, Docs, Sens, Motif) :-
    rfss_jsonl(Sens, SF), rfss_refus(Paires, Docs, ['--sens', SF|Extra], sans_ecriture_de_graphes, Motif).
test(graphe_valide_reste_controle) :-
    rfss_graphes([g("e", en, 'A lion and a unicorn.', [lion])], G), rfss_docs([e], D),
    rfss_s("e", "en", "Lion", "n", [102129165], L),
    rfss_refus_forme(['--graphes', G], ['e'-'99A(PERSONNE)', 'e'-'99A(LION)'], D, [L], "sens_mot_non_normalise(\"e\"").
% limite : un texte invalide ne couvre pas un texte valide du même lot (le refus nomme le texte évalué)
test(un_texte_invalide_ne_couvre_pas_le_texte_valide) :-
    rfss_graphe_invalide(entite_seule, Fi), rfss_ligne_graphe("e", Fi, Ge),
    rfss_graphe_de("f", en, 'A lion and a unicorn.', [lion], Gf), rfss_jsonl([Ge, Gf], G),
    rfss_doc_en("e", De), rfss_doc_en("f", Df),
    rfss_s("e", "en", "Lion", "n", [102129165], Se), rfss_s("f", "en", "Lion", "n", [102129165], Sf),
    rfss_refus_forme(['--graphes', G], ['e'-'99A(LION)', 'f'-'99A(LION)'], [De, Df], [Se, Sf], "sens_mot_non_normalise(\"f\"").

% lecture interrompue (graphe lu ou graphe donné) : pas de refus pour ce motif, lignes interrompu, restriction citée
test(lecture_interrompue_pas_de_refus, [forall(member(Cas-V, [lu-"Lion", donne-"Lion", lu-"LION"]))]) :-
    rfss_docs([e], D), rfss_s("e", "en", V, "n", [102129165], Se), rfss_jsonl([Se], SF),
    (   Cas == lu -> Extra = []
    ;   rfss_graphes([g("e", en, 'A lion and a unicorn.', [lion])], G), Extra = ['--graphes', G] ),
    rfss_outil(['e'-'99A(LION)', 'e'-'99A(PERSONNE)'], D, ['--sens', SF, '--delai', '0.000001'|Extra], S),
    rfss_lignes(S, Ls), length(Ls, 2),
    forall(member(L, Ls), ( L.statut == "interrompu", rfss_restriction_citee(L, V) )), !.

:- end_tests(rfss_a3_graphe_non_evalue).

% =================================================================================================================================
% revue, point 1 : A5 pour un atome genre(T) (« Mot restreint qui est aussi le terme d'un atome de la requête » ; NOYAU § 3 : genre(T) est
% un atome) : la ligne porte aussi_terme_de_la_requete: true.
:- begin_tests(rfss_revue_genre, [condition(rfss_udpipe)]).

% le graphe de la revue : l'entité de portée « oeuvre »
rfss_graphe_oeuvre(L, Texte, Fs) :-
    rfss_graphe(L, Texte, [lion], F0),
    maplist([X, Y]>>( X = portee(E, represente) -> Y = portee(E, oeuvre) ; Y = X ), F0, Fs).

test(genre_du_mot_restreint_porte_le_champ) :-
    rfss_graphe_oeuvre(en, 'A lion and a unicorn.', Fs), assertions:valider(Fs, []),
    rfss_ligne_graphe("e", Fs, G), rfss_jsonl([G], GF), rfss_docs([e], D),
    rfss_s("e", "en", "lion", "n", [110265070], Se), rfss_jsonl([Se], SF),
    rfss_jsonl([ _{notation: "99A(LION)", langue: "en", requete: "genre(lion)"},
                 _{notation: "99A(LICORNE)", langue: "en",
                   requete: "ou([type(v(x), dragon), et([type(v(x), 100007846), genre(lion)])])"} ], RF),
    rfss_outil(['e'-'99A(LION)', 'e'-'99A(LICORNE)'], D, ['--graphes', GF, '--requetes', RF, '--sens', SF], S),
    rfss_lignes(S, Ls),
    forall(member(N, ['99A(LION)', '99A(LICORNE)']),
           ( rfss_ligne_de(Ls, e, N, L), L.statut \== "graphe_invalide", plunit_rfss_sens:rfss_exiger(rfss_aussi, L) )), !.
% négatif : genre d'un autre mot, atome désigné par un concept ; limite : genre(lion) d'un texte dont seul le « lion » français est restreint
test(genre_d_un_autre_mot_ou_d_une_autre_langue) :-
    rfss_docs([e], D), rfss_doc_en("f", Df),
    rfss_s("e", "en", "lion", "n", [110265070], Se), rfss_s("f", "fr", "lion", "n", [102129165], Sf), rfss_jsonl([Se, Sf], SF),
    rfss_jsonl([ _{notation: "99A(ANIMAL)", langue: "en", requete: "genre(portrait)"},
                 _{notation: "99A(PERSONNE)", langue: "en", requete: "type(v(x), 100007846)"},
                 _{notation: "99A(LION)", langue: "en", requete: "genre(lion)"} ], RF),
    rfss_outil(['e'-'99A(ANIMAL)', 'e'-'99A(PERSONNE)', 'f'-'99A(LION)'], [Df|D], ['--requetes', RF, '--sens', SF], S),
    rfss_lignes(S, Ls),
    forall(member(I-N, [e-'99A(ANIMAL)', e-'99A(PERSONNE)', f-'99A(LION)']),
           ( rfss_ligne_de(Ls, I, N, L), plunit_rfss_sens:rfss_exiger(rfss_pas_aussi, L) )), !.
% des corps « et » / « ou » autour d'un atome, dont les autres termes (femme, table) ne sont pas le mot restreint
rfss_envelopper(0, F, F) :- !.
rfss_envelopper(N, F, G) :-
    N1 is N - 1, rfss_envelopper(N1, F, F1),
    random_member(G, [et([type(v(x), femme), F1]), et([F1, type(v(x), femme)]), ou([type(v(x), table), F1]), ou([F1, type(v(x), table)])]).
% propriété générale (graine) : genre(lion) à toute profondeur porte le champ ; genre(portrait) à toute profondeur ne le porte pas
test(genre_a_toute_profondeur, [true(Ecarts == [])]) :-
    rfss_semer,
    findall(N-T-Corps,
            ( between(1, 8, I), format(atom(N), "99B(~|~`0t~d~2+)", [I]), random_member(T, [lion, portrait]),
              random_between(0, 3, P), rfss_envelopper(P, genre(T), Corps) ),
            Cas),
    findall(D, ( member(N-_-C, Cas), rfss_req(N, fr, C, D) ), Rs), rfss_jsonl(Rs, RF),
    rfss_s("a", "fr", "lion", "n", [102129165], Se), rfss_jsonl([Se], SF),
    rfss_docs([a], D), findall(a-N, member(N-_-_, Cas), Pa),
    rfss_outil(Pa, D, ['--requetes', RF, '--sens', SF], S), rfss_lignes(S, Ls), length(Ls, 8),
    findall(N-T-C,
            ( member(N-T-C, Cas),
              \+ ( rfss_ligne_de(Ls, a, N, L),
                   ( T == lion -> plunit_rfss_sens:rfss_aussi(L) ; plunit_rfss_sens:rfss_pas_aussi(L) ) ) ),
            Ecarts), !.

:- end_tests(rfss_revue_genre).

% =================================================================================================================================
% revue, point 2 : une restriction écrite sous une autre graphie ne filtrait rien tout en étant inscrite ; A3-2 : « sens_mot_non_normalise
% (Id, L, C, W, attendu(F)) (un mot restreint qui n'est pas la graphie que le noyau demande ou sa forme canonique) », refus du lot, code 2.
:- begin_tests(rfss_revue_restriction_sans_effet, [condition(rfss_udpipe)]).

rfss_refus_graphie(V, Paires) :-
    rfss_docs([e], D), rfss_s("e", "en", V, "n", [102129165], L), rfss_jsonl([L], F),
    rfss_refus(Paires, D, ['--sens', F], avec_ecriture_de_graphes, "attendu(lion)").

test(autre_graphie_du_mot_refusee, [forall(member(V, ["Lion", "LION", " lion", "lion "]))]) :-
    rfss_refus_graphie(V, ['e'-'99A(PERSONNE)']),
    rfss_refus_graphie(V, ['e'-'99A(ANIMAL)', 'e'-'99A(LION)']), !.
% limite : un mot canonique que le noyau ne demande pas est admis, sans effet sur les statuts
test(mot_canonique_non_demande_admis) :-
    rfss_doc_en_lion(D), Pa = ['e'-'99A(PERSONNE)', 'e'-'99A(ANIMAL)'],
    rfss_s("e", "en", "unicorn", "n", [110737964], U), rfss_jsonl([U], F),
    rfss_outil(Pa, [D], [], S0), rfss_outil(Pa, [D], ['--sens', F], S1),
    rfss_essentiels(S0, E), rfss_essentiels(S1, E), !.
rfss_doc_en_lion(_{id: "e", description: "A lion.", langue: "en"}).
% limite : la graphie que le noyau demande (« Lion » dans le graphe donné) est admise et filtre réellement
test(graphie_du_graphe_admise_et_effective, [forall(member(S-Att, [102129165-non, 110265070-oui]))]) :-
    rfss_graphes([g("e", en, 'A lion.', ['Lion'])], G), rfss_doc_en_lion(D),
    rfss_s("e", "en", "Lion", "n", [S], L0), rfss_jsonl([L0], F),
    rfss_outil(['e'-'99A(PERSONNE)'], [D], ['--graphes', G, '--sens', F], So), rfss_lignes(So, [L]),
    ( Att == oui -> rfss_etablie(L) ; rfss_non_satisfaite(L) ), !.
% propriété générale (graine) : toute casse de « lion » autre que la casse minuscule est refusée
test(casses_aleatoires_refusees) :-
    rfss_semer,
    forall(between(1, 6, _),
           ( repeat, maplist([C, D]>>( random_member(D0, [min, maj]), ( D0 == maj -> upcase_atom(C, D) ; D = C ) ), [l, i, o, n], Cs),
             atomic_list_concat(Cs, A), A \== lion, !, atom_string(A, V),
             rfss_refus_graphie(V, ['e'-'99A(PERSONNE)']) )), !.

:- end_tests(rfss_revue_restriction_sans_effet).

% =================================================================================================================================
% revue, point 3 ; A4 : « Faits ou corps vides ou non analysables (y compris [...] deux termes à la suite) : refus. » Un texte qui continue
% après « end_of_file. » est un texte à deux termes ou plus.
:- begin_tests(rfss_revue_fin_du_texte).

rfss_apres_fin("[]. end_of_file. reste ignore [").
rfss_apres_fin("[]. end_of_file.").
rfss_apres_fin("[]. end_of_file. [].").
rfss_apres_fin("[] . end_of_file . halt.").
rfss_apres_fin("[].\nend_of_file.\n[entite(e1").
rfss_apres_fin("end_of_file. []").
test(faits_apres_end_of_file, [forall(rfss_apres_fin(F))]) :-
    rfss_jsonl([_{id: "a", faits: F}], G), rfss_docs([a], D), rfss_refus(['a'-'99A(LION)'], D, ['--graphes', G]).

test(corps_apres_end_of_file,
     [forall(member(C, ["type(v(x), lion). end_of_file. reste ignore [", "type(v(x), lion). end_of_file.",
                        "type(v(x), lion). end_of_file. call(halt).", "type(v(x), lion).\nend_of_file.\n[",
                        "end_of_file. type(v(x), lion)"]))]) :-
    plunit_rfss_refus_requetes:rfss_refus_corps(C).

% générateur : « terme valide. end_of_file. reste » avec un reste tiré
test(restes_aleatoires_refuses) :-
    rfss_semer,
    forall(between(1, 6, _),
           ( random_member(R, ["", " x", " [", " ).", " halt.", " \"", " end_of_file.", " type(v(x), lion).", " /* ", " 'a"]),
             random_member(Sep, [" ", "\n", "\t", "  \n  "]),
             atomics_to_string(["type(v(x), lion).", Sep, "end_of_file.", R], C),
             plunit_rfss_refus_requetes:rfss_refus_corps(C) )), !.

% limite : end_of_file écrit À L'INTÉRIEUR du terme n'est pas une fin de texte
test(end_of_file_dans_le_terme_admis, [condition(rfss_udpipe)]) :-
    rfss_docs([a], D),
    rfss_jsonl([_{notation: "99A(LION)", langue: "fr", requete: "nom(v(x), [end_of_file])"}], R),
    rfss_outil(['a'-'99A(LION)'], D, ['--requetes', R], S), rfss_lignes(S, [L]), L.requete_source == "donnee", !.

:- end_tests(rfss_revue_fin_du_texte).
