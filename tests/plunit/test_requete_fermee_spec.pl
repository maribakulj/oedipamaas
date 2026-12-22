/*  Tests de spécification de outils/mesure/requete_fermee.pl (la requête fermée d'une vraie notation sur un texte, pour l'attribution des
    omissions). Indépendants de tests/plunit/test_requete_fermee.pl (implémenteur) ; tous les prédicats portent le préfixe `rfs_`.

    Les valeurs attendues viennent :
      - du contrat écrit avant l'implémentation et de l'en-tête de l'outil (commande, refus code 2 avant toute écriture, une ligne par paire dans
        l'ordre, champs, manifeste, rejeu identique) ;
      - de docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3 (les causes : lexicalisation, connaissances, lecteur, noyau) ;
      - de docs/NOYAU_0_4.md, § 3.1 (Sens, Noeuds, chemins par K:sous) et docs/NOYAU.md, § 4.4 (le partiel : les atomes qui ont un appui positif) ;
      - d'appels DIRECTS au moteur dans le processus du test (oedipamaas:assertions_de_figure/3, satisfaction:satisfaire/5, K:sens/4, K:sous/2),
        jamais des sorties de l'outil.

    Données : une base jetable écrite à la main (tests/plunit/donnees_requete_fermee_spec/, notations de forme Iconclass) et le K de CI construit
    depuis les extraits redistribuables (oedipamaas/k/configs/ci.pl, usage(tests) : --k-essai). UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) est
    requis pour tout test qui lit un texte : sans lui, ces tests sont sautés avec un message.

    Les textes aléatoires : graine fixée (20261222), et une graine variable reproductible par RFS_GRAINE=<entier>.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(random)).
:- use_module('../../oedipamaas/k/connaissances_k').
:- encoding(utf8).

:- prolog_load_context(directory, D), file_directory_name(D, D1), file_directory_name(D1, R), assertz(rfs_racine(R)).
:- dynamic rfs_racine/1, rfs_base_faite/1, rfs_k_fait/1, rfs_lot_fait/4, rfs_graphe_fait/2.

% le moteur, chargé dans le processus du test pour les appels directs
rfs_charger_moteur :-
    rfs_racine(R),
    forall(member(M, [oedipamaas, assertions, satisfaction, requetes, udpipe]),
           ( atomic_list_concat([R, '/oedipamaas/socle/', M], F), use_module(F, []) )).
:- initialization(rfs_charger_moteur, now).

rfs_udpipe :-
    (   getenv('OEDIPAMAAS_UDPIPE', B), B \== '', getenv('OEDIPAMAAS_MODELES', M), M \== '' -> true
    ;   format(user_error, "test_requete_fermee_spec : SAUTÉ (OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES requis)~n", []), fail ).

% --- la base et le K jetables -------------------------------------------------------------------------------------------------------
rfs_fichiers_base(['iconclass.pl', 'wordnet.pl', 'ressources.pl', 'requetes_index.pl']).

rfs_base(D) :-
    (   rfs_base_faite(D0) -> D = D0
    ;   rfs_nouvelle_base(D), assertz(rfs_base_faite(D)) ).
% une copie neuve de la base (pour les tests qui la modifient)
rfs_nouvelle_base(D) :-
    tmp_file(rfs_base, D), make_directory_path(D),
    rfs_racine(R), directory_file_path(R, 'tests/plunit/donnees_requete_fermee_spec', Src),
    rfs_fichiers_base(Fs),
    forall(member(F, Fs), ( directory_file_path(Src, F, A), directory_file_path(D, F, B), copy_file(A, B) )),
    process_create(path(swipl), ['-g', 'maplist(qcompile, [\'iconclass.pl\', \'wordnet.pl\', \'ressources.pl\'])', '-t', halt],
                   [cwd(D), environment(['LC_ALL'='C.UTF-8']), stderr(null), process(P)]),
    process_wait(P, exit(0)).

rfs_k(D) :-
    (   rfs_k_fait(D0) -> D = D0
    ;   tmp_file(rfs_k, D), rfs_racine(R),
        process_create(path(swipl), ['oedipamaas/k/construire.pl', '--config', 'oedipamaas/k/configs/ci.pl', '--sortie', D],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(null), stderr(pipe(E)), process(Pid)]),
        read_string(E, _, Err), close(E), process_wait(Pid, St),
        (   St == exit(0) -> true ; throw(rfs_k_en_echec(St, Err)) ),
        assertz(rfs_k_fait(D)) ).

rfs_charger_k :- rfs_k(D), connaissances_k:charger(D).

% --- les fichiers d'entrée et l'outil ----------------------------------------------------------------------------------------------
rfs_ecrire(Texte, F) :-
    tmp_file(rfs_f, F), setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]), write(S, Texte), close(S)).
rfs_paires(Paires, F) :-
    findall(L, ( member(I-N, Paires), format(string(L), "~w\t~w\n", [I, N]) ), Ls),
    atomics_to_string(["id_texte\tnotation\n"|Ls], T), rfs_ecrire(T, F).
rfs_ligne_json(D, S) :- with_output_to(string(S0), json_write_dict(current_output, D, [width(0)])), string_concat(S0, "\n", S).
rfs_entrees(Docs, F) :- maplist(rfs_ligne_json, Docs, Ls), atomics_to_string(Ls, T), rfs_ecrire(T, F).

rfs_lancer(Argv, Env0, Code, Err) :-
    rfs_racine(R), directory_file_path(R, 'outils/mesure/requete_fermee.pl', Outil),
    append(['LC_ALL'='C.UTF-8'|Env0], [], Env1),
    ( memberchk('OEDIPAMAAS_INDEX_PERIME'=_, Env1) -> Env = Env1 ; Env = ['OEDIPAMAAS_INDEX_PERIME'=accepter|Env1] ),
    process_create(path(swipl), ['--stack-limit=3g', Outil|Argv],
                   [cwd(R), environment(Env), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).

% le lancement ordinaire : base et K jetables ; Extra s'ajoute aux options
rfs_outil(Paires, Entrees, Sortie, Extra, Code, Err) :-
    rfs_base(B), rfs_k(K),
    rfs_lancer([Paires, Entrees, Sortie, '--base', B, '--k', K, '--k-essai'|Extra], [], Code, Err).

rfs_jsonl(Sortie, Lignes) :-
    directory_file_path(Sortie, 'requete_fermee.jsonl', F), read_file_to_string(F, T, [encoding(utf8)]),
    split_string(T, "\n", "", Ls0), append(Ls, [""], Ls0),
    maplist([L, D]>>( atom_json_dict(L, D, [null(null)]) ), Ls, Lignes).
rfs_manifeste(Sortie, M) :-
    directory_file_path(Sortie, 'MANIFESTE_requete_fermee.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M, [null(null)]), close(S)).
rfs_octets(F, T) :- read_file_to_string(F, T, [encoding(octet)]).
rfs_sha(F, Hex) :-
    process_create(path(sha256sum), [F], [stdout(pipe(O))]), read_string(O, _, T), close(O), split_string(T, " ", "", [Hex|_]).

% l'état d'un dossier : [Nom-Contenu] (pour vérifier que rien n'y est écrit)
rfs_etat(Dir, Etat) :-
    (   exists_directory(Dir)
    ->  directory_files(Dir, Fs0), exclude([F]>>memberchk(F, ['.', '..']), Fs0, Fs1), msort(Fs1, Fs),
        findall(F-T, ( member(F, Fs), directory_file_path(Dir, F, P), exists_file(P), rfs_octets(P, T) ), Etat)
    ;   Etat = absent ).

% un refus : code 2, rien d'écrit (le dossier de sortie n'existe pas), la base intacte, un message
rfs_refus(Argv0, Env, Sortie, Base) :-
    rfs_etat(Base, E0),
    rfs_lancer(Argv0, Env, Code, Err),
    (   Code == 2, \+ exists_directory(Sortie), \+ exists_file(Sortie), rfs_etat(Base, E1), E1 == E0, Err \== "" -> true
    ;   format(user_error, "refus attendu : code=~w sortie_existe=~w~n~s~n", [Code, Sortie, Err]), fail ).

rfs_refus_paires(TextePaires) :-
    rfs_ecrire(TextePaires, P), rfs_docs_base(Docs), rfs_entrees(Docs, E), tmp_file(rfs_s, S), rfs_base(B), rfs_k(K),
    rfs_refus([P, E, S, '--base', B, '--k', K, '--k-essai'], [], S, B).

rfs_docs_base([ _{id: "a", description: "Une licorne est couchée.", langue: "fr"},
                _{id: "b", description: "Un lion et une licorne.", langue: "fr"},
                _{id: "c", description: "A lion and a unicorn.", langue: "en"} ]).
rfs_paires_base(['a'-'25F(LICORNE)', 'b'-'25F(LION,LICORNE)', 'c'-'25F(LION)', 'a'-'25F(LION)']).

% --- les appels directs au moteur -------------------------------------------------------------------------------------------------
% la requête de la base, lue comme un terme (jamais chargée comme module)
rfs_requete(Notation, Langue, Su) :-
    rfs_racine(R), directory_file_path(R, 'tests/plunit/donnees_requete_fermee_spec/requetes_index.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), rfs_termes(S, Ts), close(S)),
    member(requete_compilee(Notation, Langue, _, Su, _, _, _, _), Ts), !.
rfs_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], rfs_termes(S, R) ).

rfs_graphe(Doc, Fs) :-
    (   rfs_graphe_fait(Doc, Fs0) -> Fs = Fs0
    ;   rfs_base(B), oedipamaas:assertions_de_figure(B, Doc, Fs), assertz(rfs_graphe_fait(Doc, Fs)) ).

rfs_q(T, S) :- format(string(S), "~q", [T]).

% les atomes de la formule (les contraintes exclues) avec leur satisfaction selon le noyau : true | false pour inconnue et incomplet, null sinon
rfs_atomes_noyau(Doc, requete(Id, F), Statut, Complet, Paires) :-
    rfs_graphe(Doc, Fs), atom_string(L, Doc.langue),
    satisfaction:satisfaire(connaissances_k, Fs, requete(Id, F), [langue_requete(L)], resultat(Statut, Els, Complet)),
    (   memberchk(Statut, [inconnue, incomplet])
    ->  Els = [partiel(Sat, Manq)],
        findall(S-true, ( member(_-A, Sat), rfs_q(A, S) ), P1), findall(S-false, ( member(_-A, Manq), rfs_q(A, S) ), P2),
        append(P1, P2, P0)
    ;   requetes:atomes(F, As), findall(S-null, ( member(_-A, As), requetes:atome(A), rfs_q(A, S) ), P0) ),
    msort(P0, Paires).

% l'attendu des grandeurs d'un atome lexical, calculé ici (NOYAU 0.4, § 3.1 ; l'en-tête de l'outil pour l'admissibilité)
rfs_mot_atome(type(_, T), n, T).
rfs_mot_atome(propriete(_, T), a, T).
rfs_mot_atome(evenement(_, T), v, T).
rfs_mot_atome(relation(_, T, _), r, T).
rfs_candidat(Fs, type(_, _), W) :- member(entite(E, W, _), Fs), W \== nom_propre, assertions:admissible(Fs, E).
rfs_candidat(Fs, evenement(_, _), W) :- member(evenement(V, W, _), Fs), assertions:admissible(Fs, V).
rfs_candidat(Fs, propriete(_, _), W) :- member(propriete(A, _, W, _), Fs), assertions:admissible(Fs, A).
rfs_candidat(Fs, relation(_, _, _), W) :- member(relation(A, _, W, _, _), Fs), assertions:admissible(Fs, A).

rfs_noeuds(L, Cat, T, Ns) :-
    (   predicate_property(connaissances_k:concept(_), defined), connaissances_k:concept(T) -> Ns = [T]
    ;   findall(N, connaissances_k:sens(L, Cat, T, N), Ns0), sort(Ns0, Ns1), ( Ns1 == [] -> Ns = [mot(L, T)] ; Ns = Ns1 ) ).
rfs_ferme([], Vus, Vus).
rfs_ferme([N|F], Vus, R) :-
    findall(P, ( connaissances_k:sous(N, P), \+ memberchk(P, Vus) ), Ps0), sort(Ps0, Ps), append(Vus, Ps, V1), append(F, Ps, F1),
    rfs_ferme(F1, V1, R).
rfs_sens_atteint(L, Cat, W, T) :-
    findall(S, connaissances_k:sens(L, Cat, W, S), Ss0), sort(Ss0, Ss), Ss \== [],
    rfs_ferme(Ss, Ss, Tous), rfs_noeuds(L, Cat, T, Ns), member(N, Ns), memberchk(N, Tous), !.

% attendu(sorte, candidats, mots_candidats, sans_sens, atteignant, mots_atteignants)
rfs_attendu(L, Fs, At, attendu("lexical", NC, NU, NS, NA, Att)) :-
    rfs_mot_atome(At, Cat, T), !,
    findall(W, rfs_candidat(Fs, At, W), Ws), length(Ws, NC), sort(Ws, Wu), length(Wu, NU),
    include({L, Cat}/[W]>>(\+ connaissances_k:sens(L, Cat, W, _)), Wu, Sans), length(Sans, NS),
    include({L, Cat, T}/[W]>>rfs_sens_atteint(L, Cat, W, T), Wu, A0), length(A0, NA), maplist([W, S]>>format(string(S), "~w", [W]), A0, Att).
rfs_attendu(_, Fs, role(_, R, _), attendu("role", N, -, -, -, -)) :- !, aggregate_all(count, member(role(_, R, _), Fs), N).
rfs_attendu(_, Fs, nom(_, _), attendu("nom", N, -, -, -, -)) :- !, aggregate_all(count, member(nom(_, _, _, _), Fs), N).

rfs_rendu(A, rendu(S, NC, NU, NS, NA, Att)) :-
    S = A.sorte, NC = A.candidats,
    ( get_dict(mots_candidats, A, NU) -> NS = A.sans_sens, NA = A.atteignant, Att = A.mots_atteignants ; NU = (-), NS = (-), NA = (-), Att = (-) ).

% --- le générateur de textes : des fragments, avec négation, modalité, deux entités, récit, genre, mode strict --------------------
rfs_fragment(fr, "Une licorne est couchée.").
rfs_fragment(fr, "Un lion et une licorne.").
rfs_fragment(fr, "Une jeune femme tient une licorne.").
rfs_fragment(fr, "Il n'y a pas de licorne.").
rfs_fragment(fr, "Peut-être un lion couché.").
rfs_fragment(fr, "Un chien et un lion dorment.").
rfs_fragment(fr, "Un lion est couché sur une table.").
rfs_fragment(fr, "Saint Georges terrasse un dragon.").
rfs_fragment(fr, "Une femme regarde un arbre.").
rfs_fragment(fr, "Le roi porte une couronne.").
rfs_fragment(fr, "Selon la légende, un agneau parle.").

% graine fixée, et variable reproductible par RFS_GRAINE
rfs_graine(G) :- ( getenv('RFS_GRAINE', A), atom_number(A, G), integer(G) -> true ; G = 20261222 ).

rfs_doc_aleatoire(I, Doc) :-
    random_between(1, 2, N), length(Fs, N),
    maplist([F]>>( findall(X, rfs_fragment(fr, X), Xs), random_member(F, Xs) ), Fs),
    atomics_to_string(Fs, " ", T), format(string(Id), "g~d", [I]),
    random_member(Genre, ["description", "description", "notice", "inconnu"]),
    random_member(Strict, [false, false, true]),
    Doc = _{id: Id, description: T, langue: "fr", genre: Genre, options: _{strict: Strict}}.

rfs_notations_fr(['25F(LION)', '25F(LICORNE)', '25F(LION,LICORNE)', '41D(FEMME)(JEUNE)', '46A(TENIR)', '25G(SUR)', '71(+1)', '71', '11(NOM)',
                  '99(SANS)', '25F23(DRAGON)']).

% le lot aléatoire : 14 textes, des paires mélangées (déterministe pour la graine) ; lancé une seule fois
rfs_lot_aleatoire(Docs, Paires, Sortie) :-
    (   rfs_lot_fait(aleatoire, Docs, Paires, Sortie) -> true
    ;   rfs_graine(G), set_random(seed(G)), format(user_error, "test_requete_fermee_spec : graine ~d (RFS_GRAINE)~n", [G]),
        numlist(1, 14, Is), maplist(rfs_doc_aleatoire, Is, Docs), rfs_notations_fr(Ns),
        findall(Id-N, ( member(D, Docs), atom_string(Id, D.id), random_permutation(Ns, P), length(Sel, 4), append(Sel, _, P), member(N, Sel) ), P0),
        random_permutation(P0, Paires),
        rfs_paires(Paires, PF), rfs_entrees(Docs, EF), tmp_file(rfs_alea, Sortie),
        rfs_outil(PF, EF, Sortie, [], Code, Err),
        (   Code == 0 -> true ; throw(rfs_outil_en_echec(Code, Err)) ),
        assertz(rfs_lot_fait(aleatoire, Docs, Paires, Sortie)) ).

% un lot dirigé (causes du § 10.3, langues, notations particulières)
rfs_docs_causes([ _{id: "licorne", description: "Une licorne est couchée.", langue: "fr"},
                  _{id: "deux", description: "Un lion et une licorne.", langue: "fr"},
                  _{id: "chien", description: "Un chien et un lion dorment.", langue: "fr"},
                  _{id: "dragon", description: "Saint Georges terrasse un dragon.", langue: "fr"},
                  _{id: "double", description: "Un dragon dort et un dragon vole.", langue: "fr"},
                  _{id: "vide", description: "Il n'y a pas de licorne.", langue: "fr"},
                  _{id: "en", description: "A lion and a unicorn.", langue: "en"},
                  _{id: 12, description: "Une jeune femme tient une licorne.", langue: "fr"},
                  _{id: "titre", titre: "Une licorne", langue: "fr"},
                  _{id: "gtitre", texte: "Une licorne.", genre: "titre", langue: "fr"} ]).
rfs_paires_causes([ 'licorne'-'25F(LICORNE)', 'deux'-'25F(LION,LICORNE)', 'chien'-'25F(LION,LICORNE)', 'dragon'-'25F(LION)', 'licorne'-'25F(LION)',
                    'vide'-'25F(LION)', 'en'-'25F(LION)', 'en'-'25F(LICORNE)', 'double'-'25F(LION)', '12'-'46A(TENIR)', '12'-'41D(FEMME)(JEUNE)', 'deux'-'99(SANS)',
                    'licorne'-'25F23(DRAGON)', 'titre'-'25F(LICORNE)', 'gtitre'-'25F(LICORNE)', 'deux'-'71', 'en'-'71(+1)' ]).
% '71(+1)' n'a pas de requête anglaise dans la base de base : la base des causes l'ajoute, avec un type concept de K (entier)
rfs_base_causes(B) :-
    (   rfs_lot_fait(base_causes, B, _, _) -> true
    ;   rfs_nouvelle_base(B), directory_file_path(B, 'requetes_index.pl', F),
        setup_call_cleanup(open(F, append, S, [encoding(utf8)]),
            format(S, "requete_compilee('71(+1)', en, classe, requete('71(+1)', type(v(x), animal)), aucune, compilee, [], animaux).~nrequete_compilee('71(ENT)', en, classe, requete('71(ENT)', type(v(x), 100015388)), aucune, compilee, [], animaux).~n", []),
            close(S)),
        assertz(rfs_lot_fait(base_causes, B, -, -)) ).
rfs_lot_causes(Docs, Paires, Sortie) :-
    (   rfs_lot_fait(causes, Docs, Paires, Sortie) -> true
    ;   rfs_docs_causes(Docs), rfs_paires_causes(P0), append(P0, ['en'-'71(ENT)'], Paires),
        rfs_paires(Paires, PF), rfs_entrees(Docs, EF), tmp_file(rfs_causes, Sortie), rfs_base_causes(B), rfs_k(K),
        rfs_lancer([PF, EF, Sortie, '--base', B, '--k', K, '--k-essai'], [], Code, Err),
        (   Code == 0 -> true ; throw(rfs_outil_en_echec(Code, Err)) ),
        assertz(rfs_lot_fait(causes, Docs, Paires, Sortie)) ).

rfs_ligne_de(Lignes, Id, N, L) :-
    atom_string(Id, IdS), atom_string(N, NS), include(rfs_est_la_paire(IdS, NS), Lignes, [L]).
rfs_est_la_paire(IdS, NS, X) :-
    get_dict(id_texte, X, I0), get_dict(notation, X, N0), format(string(IdS1), "~w", [I0]), format(string(NS1), "~w", [N0]), IdS1 == IdS, NS1 == NS.
rfs_causes(Id, N, L) :- rfs_lot_causes(_, _, S), rfs_jsonl(S, Ls), rfs_ligne_de(Ls, Id, N, L).

rfs_statuts_noyau(["etablie", "etablie_sous_hypotheses", "contradictoire", "non_certifiee", "ecartee", "inconnue", "incomplet"]).

% =================================================================================================================================
:- begin_tests(requete_fermee_spec_sorties, [condition(rfs_udpipe)]).

% --- une ligne par paire, dans l'ordre des paires (contrat) --------------------------------------------------------------------
test(une_ligne_par_paire_dans_l_ordre, [true(Vues == Attendues)]) :-
    rfs_lot_aleatoire(_, Paires, S), rfs_jsonl(S, Ls),
    findall(I-N, ( member(L, Ls), atom_string(I, L.id_texte), atom_string(N, L.notation) ), Vues), Attendues = Paires, !.
% cas limite : une seule paire
test(une_seule_paire_une_seule_ligne) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_outil(P, E, S, [], 0, _),
    rfs_jsonl(S, [L]), L.id_texte == "a", L.notation == "25F(LICORNE)", !.
% négatif : une paire absente de PAIRES ne donne pas de ligne (les textes du JSONL non demandés ne sont pas évalués)
test(un_texte_sans_paire_ne_donne_aucune_ligne, [true(Ids == ["a"])]) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_outil(P, E, S, [], 0, _),
    rfs_jsonl(S, Ls), findall(I, ( member(L, Ls), I = L.id_texte ), Is), sort(Is, Ids), !.
% propriété : l'ordre des paires ne change le contenu d'aucune ligne (graine)
test(permuter_les_paires_ne_change_aucune_ligne, [true(B == A)]) :-
    rfs_lot_aleatoire(Docs, Paires, S1), rfs_jsonl(S1, A0), msort(A0, A),
    reverse(Paires, P2), rfs_paires(P2, PF), rfs_entrees(Docs, EF), tmp_file(rfs_perm, S2), rfs_outil(PF, EF, S2, [], 0, _),
    rfs_jsonl(S2, B0), msort(B0, B), !.

% --- le statut et les atomes sont ceux de satisfaire/5 (contrat) ---------------------------------------------------------------
test(statut_et_atomes_egaux_a_satisfaire_5, [true(Ecarts == [])]) :-
    rfs_lot_aleatoire(_, Ps, _), include([_-N0]>>rfs_requete(N0, fr, requete(_, _)), Ps, Avec), length(Avec, NAvec), NAvec > 20,
    rfs_charger_k, rfs_lot_aleatoire(Docs, Paires, S), rfs_jsonl(S, Ls),
    findall(Id-N-Vu-Att,
            ( nth1(I, Paires, Id-N), nth1(I, Ls, L), rfs_requete(N, fr, Su), Su \== aucune,
              atom_string(Id, IdS), member(Doc, Docs), Doc.id == IdS,
              rfs_atomes_noyau(Doc, Su, St, Co, Ats), atom_string(St, StS), atom_string(Co, CoS),
              findall(A-Sa, ( member(At, L.atomes), A = At.atome, ( At.satisfait == null -> Sa = null ; At.satisfait == true -> Sa = true ; At.satisfait == "true" -> Sa = true ; Sa = false ) ), Vus0),
              msort(Vus0, Vus),
              Vu = v(L.statut, L.complet, Vus), Att = v(StS, CoS, Ats) ),
            Comparaisons),
    length(Comparaisons, NC), NC == NAvec,
    include([_-_-V0-A0]>>(V0 \== A0), Comparaisons, Ecarts), !.
% le générateur couvre bien plusieurs statuts : sinon l'égalité ci-dessus ne prouverait rien
test(le_lot_aleatoire_couvre_plusieurs_statuts) :-
    rfs_lot_aleatoire(_, _, S), rfs_jsonl(S, Ls), findall(St, ( member(L, Ls), St = L.statut ), S0), sort(S0, Ss),
    memberchk("inconnue", Ss), memberchk("sans_requete", Ss), length(Ss, N), N >= 3, !.
test(les_lignes_du_lot_dirige_egalent_aussi_satisfaire_5, [true(Ecarts == [])]) :-
    rfs_charger_k, rfs_docs_causes(Docs),
    findall(Id-N-StL-StS,
            ( member(Id-N, ['deux'-'25F(LION,LICORNE)', 'chien'-'25F(LION,LICORNE)', 'vide'-'25F(LION)', 'en'-'25F(LION)', '12'-'46A(TENIR)', '12'-'41D(FEMME)(JEUNE)']),
              rfs_causes(Id, N, L), atom_string(Lg, L.langue), rfs_requete(N, Lg, Su),
              atom_string(Id, IdS), member(D, Docs), format(string(DI), "~w", [D.id]), DI == IdS,
              rfs_atomes_noyau(D.put(id, IdS), Su, St, _, _), atom_string(St, StS), StL = L.statut ),
            Comparaisons),
    length(Comparaisons, 6), include([_-_-V0-A0]>>(V0 \== A0), Comparaisons, Ecarts), !.

% --- les grandeurs de l'attribution (§ 10.3 ; NOYAU 0.4, § 3.1) ----------------------------------------------------------------
test(grandeurs_des_atomes_egales_au_calcul_independant, [true(Ecarts == [])]) :-
    rfs_charger_k, rfs_lot_aleatoire(Docs, Paires, S), rfs_jsonl(S, Ls),
    findall(Id-N-As-Vu-Att,
            ( nth1(I, Paires, Id-N), nth1(I, Ls, L), rfs_requete(N, fr, requete(_, F)), atom_string(Id, IdS), member(D, Docs), D.id == IdS,
              rfs_graphe(D, Fs), requetes:atomes(F, Cs), member(_-At, Cs), requetes:atome(At), rfs_q(At, As),
              member(J, L.atomes), J.atome == As,
              ( rfs_attendu(fr, Fs, At, attendu(So, NC, NU, NSn, NA, AttM)) -> true ; So = genre, NC = 0, NU = (-), NSn = (-), NA = (-), AttM = (-) ),
              rfs_rendu(J, rendu(So1, NC1, NU1, NS1, NA1, Att1)),
              ( AttM == (-) -> AttS = (-), Att1S = Att1 ; msort(AttM, AttS), msort(Att1, Att1S) ),
              Vu = v(So1, NC1, NU1, NS1, NA1, Att1S), Att = v(So, NC, NU, NSn, NA, AttS) ),
            Comparaisons),
    length(Comparaisons, NComp), NComp > 30,
    include([_-_-_-V0-A0]>>(V0 \== A0), Comparaisons, Ecarts), !.
% coherence : atteignant + sans_sens <= mots_candidats <= candidats
test(les_comptes_sont_coherents) :-
    rfs_lot_aleatoire(_, _, S), rfs_jsonl(S, Ls),
    forall(( member(L, Ls), is_list(L.atomes), member(A, L.atomes), get_dict(mots_candidats, A, NU) ),
           ( A.atteignant + A.sans_sens =< NU, NU =< A.candidats, length(A.mots, NU), length(A.mots_atteignants, K1), K1 == A.atteignant,
             length(A.mots_sans_sens, K2), K2 == A.sans_sens )), !.

% --- les causes du § 10.3 sont lisibles --------------------------------------------------------------------------------------
% cause « K, lexicalisation » : le mot candidat de la bonne sorte (dragon) n'a aucun sens dans le K de CI (positif) ; lion en a un (négatif)
test(cause_lexicalisation_le_mot_candidat_n_a_aucun_sens) :-
    rfs_charger_k, rfs_causes(dragon, '25F(LION)', L), L.statut == "inconnue", L.atomes = [A],
    A.satisfait == false, A.sorte == "lexical", memberchk("dragon", A.mots_sans_sens), A.atteignant == 0,
    \+ connaissances_k:sens(fr, n, dragon, _),
    rfs_causes(licorne, '25F(LION)', L2), L2.atomes = [B], \+ memberchk("licorne", B.mots_sans_sens), !.
% limite : un mot candidat porté par deux assertions : deux candidats, un seul mot candidat, un seul mot sans sens
test(mot_repete_deux_candidats_un_mot_un_sans_sens) :-
    rfs_causes(double, '25F(LION)', L), L.atomes = [A],
    A.candidats == 2, A.mots_candidats == 1, A.sans_sens == 1, A.mots == ["dragon"], A.mots_sans_sens == ["dragon"], !.
% cause « K, connaissances » : les mots ont des sens, aucun n'atteint le type requis (lecture littérale et stricte : aucun sans sens)
test(cause_connaissances_sens_presents_aucun_n_atteint_le_type) :-
    rfs_causes(licorne, '25F(LION)', L), L.statut == "inconnue", L.atomes = [A],
    A.satisfait == false, A.mots == ["licorne"], A.sans_sens == 0, A.atteignant == 0, A.candidats == 1, !.
% cause « lecteur » : aucune assertion candidate de la bonne sorte dans le graphe (ici une négation : la licorne niée n'est pas admissible)
test(cause_lecteur_aucune_assertion_candidate) :-
    rfs_causes(vide, '25F(LION)', L), L.statut == "inconnue", L.atomes = [A], A.satisfait == false, A.candidats == 0, A.mots == [], !.
% cause « noyau » : tous les atomes sont satisfaits un à un, la requête fermée n'est pas établie (ici : deux entités, une variable)
test(cause_noyau_identite_tous_les_atomes_satisfaits_un_a_un) :-
    rfs_causes(deux, '25F(LION,LICORNE)', L), L.statut == "inconnue", length(L.atomes, 2),
    forall(member(A, L.atomes), A.satisfait == true), !.
test(cause_noyau_negatif_un_atome_manquant_n_est_pas_du_noyau) :-
    rfs_causes(chien, '25F(LION,LICORNE)', L), L.statut == "inconnue",
    findall(At-Sa, ( member(A, L.atomes), At = A.atome, Sa = A.satisfait ), P0), msort(P0, P),
    P == ["type(v(x),licorne)"-false, "type(v(x),lion)"-true], !.
% requête établie : aucun atome ne porte « manquant »
test(requete_etablie_aucun_atome_manquant) :-
    rfs_causes(licorne, '25F(LICORNE)', L), memberchk(L.statut, ["etablie", "etablie_sous_hypotheses"]),
    forall(member(A, L.atomes), A.satisfait \== false), !.
% hypéronymie (anglais) : le sens de lion atteint le type « animal » ; unicorn (créature imaginaire) non ; le concept entier, idem
test(sens_atteignant_le_type_par_hyperonymie) :-
    rfs_charger_k, rfs_causes(en, '71(+1)', L), L.atomes = [A], A.mots_atteignants == ["lion"], A.atteignant == 1,
    rfs_causes(en, '71(ENT)', L2), L2.atomes = [B], B.mots_atteignants == ["lion"], B.type == 100015388, !.

% --- la compilation est lue dans l'index, pas refaite (contrat) ---------------------------------------------------------------
test(statut_de_compilation_raisons_famille_et_requete_lus_dans_l_index) :-
    rfs_causes(licorne, '25F23(DRAGON)', L),
    L.statut_compilation == "statut_ecrit_dans_l_index", L.raisons == ["raison_ecrite_dans_l_index"], L.famille == "famille_du_test",
    L.type == "classe", L.requete == "requete('25F23(DRAGON)',type(v(x),lion))",
    L.atomes = [A], A.atome == "type(v(x),lion)", !.
test(requete_absente_rendue_aucune_sans_statut_du_noyau) :-
    rfs_causes(deux, '99(SANS)', L), L.requete == "aucune", L.statut_compilation == "non_prise_en_charge",
    L.raisons == ["lettres_doublees"], L.atomes == [], rfs_statuts_noyau(Ss), \+ memberchk(L.statut, Ss), !.
test(statut_partiel_de_compilation_la_requete_est_quand_meme_posee) :-
    rfs_causes(deux, '25F(LION,LICORNE)', L), L.statut_compilation == "partielle", L.requete \== "aucune",
    rfs_statuts_noyau(Ss), memberchk(L.statut, Ss), !.
% F-37 : le titre n'est jamais analysé ; un document sans texte de figure n'est jamais une conclusion du noyau
test(titre_seul_et_genre_titre_ne_concluent_rien) :-
    forall(member(Id, [titre, gtitre]),
           ( rfs_causes(Id, '25F(LICORNE)', L), rfs_statuts_noyau(Ss), \+ memberchk(L.statut, Ss), L.atomes == [] )), !.
% identifiant entier dans le JSONL, notation faite de chiffres, langue anglaise dans le même lot
test(identifiant_entier_notation_numerique_et_deux_langues) :-
    rfs_causes('12', '46A(TENIR)', L1), L1.langue == "fr",
    rfs_causes(deux, '71', L2), L2.notation == "71", L2.statut \== "sans_requete",
    rfs_causes(en, '25F(LION)', L3), L3.langue == "en", L3.langue_requete == "en",
    rfs_causes(en, '25F(LICORNE)', L4), L4.requete == "requete('25F(LICORNE)',type(v(x),unicorn))", !.

:- end_tests(requete_fermee_spec_sorties).

% =================================================================================================================================
:- begin_tests(requete_fermee_spec_delai, [condition(rfs_udpipe)]).

rfs_long(T) :-
    length(L, 100), maplist(=("Saint Georges terrasse un dragon sous le regard d'une princesse, un lion couché tient une licorne sur une table."), L),
    atomics_to_string(L, " ", T).

% texte trop long : statut « interrompu » explicite, le délai est par texte (le texte court qui suit est évalué), atomes non évalués
test(texte_trop_long_interrompu_le_texte_court_suivant_ne_l_est_pas) :-
    rfs_long(T), rfs_entrees([_{id: "long", description: T, langue: "fr"}, _{id: "court", description: "Un lion.", langue: "fr"}], E),
    rfs_paires(['long'-'25F(LION)', 'court'-'25F(LION)', 'long'-'25F(LICORNE)', 'long'-'99(SANS)'], P), tmp_file(rfs_del, S),
    rfs_outil(P, E, S, ['--delai', '2'], 0, _), rfs_jsonl(S, [L1, L2, L3, L4]),
    L1.statut == "interrompu", L1.atomes == null, L1.statut_compilation == "compilee",
    L3.statut == "interrompu", L3.atomes == null,
    L2.statut \== "interrompu", rfs_statuts_noyau(Ss), memberchk(L2.statut, Ss),
    L4.statut_compilation == "non_prise_en_charge", L4.requete == "aucune",
    rfs_manifeste(S, M), M.comptes.statuts.interrompu == 2, M.reglages.delai_par_texte_s == 2, !.
% négatif : sans dépassement, aucun « interrompu »
test(delai_large_aucune_interruption) :-
    rfs_docs_base(D), rfs_entrees(D, E), rfs_paires_base(Pa), rfs_paires(Pa, P), tmp_file(rfs_del, S),
    rfs_outil(P, E, S, ['--delai', '600'], 0, _), rfs_jsonl(S, Ls), forall(member(L, Ls), L.statut \== "interrompu"), !.
% limite : un délai quasi nul interrompt tout texte, jamais « inconnue » ni une liste d'atomes vide
test(delai_quasi_nul_tout_est_interrompu_explicitement) :-
    rfs_docs_base(D), rfs_entrees(D, E), rfs_paires_base(Pa), rfs_paires(Pa, P), tmp_file(rfs_del, S),
    rfs_outil(P, E, S, ['--delai', '0.000001'], 0, _), rfs_jsonl(S, Ls), length(Ls, 4),
    forall(member(L, Ls), ( L.statut == "interrompu", L.atomes == null, L.requete \== "aucune" )), !.

:- end_tests(requete_fermee_spec_delai).

% =================================================================================================================================
% « refus, code 2, avant toute écriture » (contrat) ; ces tests n'ont pas besoin d'UDPipe : le refus précède l'analyse
:- begin_tests(requete_fermee_spec_refus).

test(refus_paires_en_tete_absent_ou_faux, [forall(member(T, ["a\t25F(LICORNE)\n", "id\tnotation\na\t25F(LICORNE)\n", "notation\tid_texte\n25F(LICORNE)\ta\n", ""]))]) :-
    rfs_refus_paires(T).
test(refus_ligne_de_paire_mal_formee,
     [forall(member(L, ["a 25F(LICORNE)", "a\t25F(LICORNE)\textra", "\t25F(LICORNE)", "a\t", "a", "", "a\t25F(LICORNE)\r", "a\t25F(\x0\LICORNE)", "a\t25F(\xFFFD\LICORNE)"]))]) :-
    format(string(T), "id_texte\tnotation\nb\t25F(LION)\n~s\nc\t25F(LION)\n", [L]), rfs_refus_paires(T).
test(refus_fin_de_ligne_finale_absente) :- rfs_refus_paires("id_texte\tnotation\na\t25F(LICORNE)").
test(refus_en_tete_seul) :- rfs_refus_paires("id_texte\tnotation\n").
test(refus_paire_repetee) :- rfs_refus_paires("id_texte\tnotation\na\t25F(LICORNE)\nb\t25F(LION)\na\t25F(LICORNE)\n").
% propriété (graine) : toute ligne mal formée, à toute position d'un fichier valide, refuse tout le fichier
test(refus_une_ligne_abimee_n_importe_ou_refuse_tout) :-
    rfs_graine(G), set_random(seed(G)),
    Valides = ["a\t25F(LICORNE)", "b\t25F(LION,LICORNE)", "c\t25F(LION)", "a\t25F(LION)"],
    forall(between(1, 6, _),
           ( random_between(0, 4, I), length(Av, I), append(Av, Ap, Valides),
             random_member(Bad, ["x", "x\ty\tz", "\t", "a\t25F(LICORNE) ", "a  25F(LICORNE)", "z\t25F(ABSENTE)", "absent\t25F(LION)"]),
             append(Av, [Bad|Ap], Ls), atomics_to_string(Ls, "\n", Corps), format(string(T), "id_texte\tnotation\n~s\n", [Corps]),
             rfs_refus_paires(T) )).

test(refus_notation_absente_de_la_base) :- rfs_refus_paires("id_texte\tnotation\na\t25F(LICORNE)\na\t25F(ABSENTE)\n").
% la notation existe en français, pas en anglais : absente pour la langue du texte
test(refus_notation_absente_pour_la_langue_du_texte) :- rfs_refus_paires("id_texte\tnotation\nc\t46A(TENIR)\n").
test(refus_texte_absent_des_entrees) :- rfs_refus_paires("id_texte\tnotation\nzz\t25F(LICORNE)\n").

test(refus_entrees_invalides,
     [forall(member(Extra, ["pas du json\n",
                            "{\"id\": \"a\", \"description\": \"Une licorne.\", \"langue\": \"fr\"}\n",
                            "{\"id\": \"d\", \"langue\": \"fr\"}\n",
                            "{\"id\": \"d\", \"description\": \"Une licorne.\", \"langue\": \"de\"}\n"]))]) :-
    rfs_docs_base(D), maplist(rfs_ligne_json, D, Ls), atomics_to_string(Ls, T0), string_concat(T0, Extra, T), rfs_ecrire(T, E),
    rfs_paires(['a'-'25F(LICORNE)'], P), tmp_file(rfs_s, S), rfs_base(B), rfs_k(K),
    rfs_refus([P, E, S, '--base', B, '--k', K, '--k-essai'], [], S, B).
test(refus_fichiers_d_entree_introuvables_ou_vides) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), rfs_ecrire("", Vide), tmp_file(rfs_s, S), rfs_base(B), rfs_k(K),
    forall(member(PE, [P-Vide, P-'/nulle/part.jsonl', '/nulle/part.tsv'-E]),
           ( PE = P1-E1, rfs_refus([P1, E1, S, '--base', B, '--k', K, '--k-essai'], [], S, B) )).

% base invalide
test(refus_base_introuvable_ou_vide) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_k(K),
    tmp_file(rfs_vide, V), make_directory_path(V),
    forall(member(B, ['/nulle/part', V, P]), rfs_refus([P, E, S, '--base', B, '--k', K, '--k-essai'], [], S, B)).
test(refus_base_a_laquelle_manque_un_fichier, [forall(member(F, ['requetes_index.pl', 'iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']))]) :-
    rfs_refus_base_abimee([delete(F)]).
test(refus_base_au_qlf_corrompu, [forall(member(F, ['iconclass.qlf', 'ressources.qlf']))]) :- rfs_refus_base_abimee([corrompre(F, "pas un qlf\n")]).
test(refus_base_dont_l_index_est_d_un_autre_module) :-
    rfs_refus_base_abimee([corrompre('requetes_index.pl', ":- module(autre, []).\n")]).
% un fichier de la base illisible est un refus : ni chargement partiel ni sortie (contrat : base invalide ; en-tête : « base incomplète » -> code 2)
test(refus_index_avec_une_erreur_de_syntaxe_apres_des_clauses_valides) :-
    rfs_refus_base_abimee([ajouter('requetes_index.pl', "requete_compilee('X', fr, classe, aucune aucune, x, [], y).\n")]).
test(refus_index_tronque_au_milieu_d_une_clause) :-
    rfs_refus_base_abimee([ajouter('requetes_index.pl', "requete_compilee('X', fr, classe, requete('X', type(v(x), lion\n")]).
% la règle de la commande : un index sans empreinte de code est périmé (index_perime) sauf dérogation explicite
test(refus_index_perime_sans_derogation) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_base(B), rfs_k(K),
    rfs_refus([P, E, S, '--base', B, '--k', K, '--k-essai'], ['OEDIPAMAAS_INDEX_PERIME'=''], S, B).

rfs_refus_base_abimee(Ops) :-
    rfs_nouvelle_base(B), maplist(rfs_abimer(B), Ops),
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_k(K),
    rfs_refus([P, E, S, '--base', B, '--k', K, '--k-essai'], [], S, B).
rfs_abimer(B, delete(F)) :- directory_file_path(B, F, P), delete_file(P).
rfs_abimer(B, corrompre(F, T)) :- directory_file_path(B, F, P), setup_call_cleanup(open(P, write, S), write(S, T), close(S)).
rfs_abimer(B, ajouter(F, T)) :- directory_file_path(B, F, P), setup_call_cleanup(open(P, append, S, [encoding(utf8)]), write(S, T), close(S)).

% K invalide
test(refus_k_introuvable_vide_historique_ou_corrompu) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_base(B),
    tmp_file(rfs_kvide, V), make_directory_path(V),
    rfs_k(K), tmp_file(rfs_kbad, Kb), copy_directory(K, Kb), directory_file_path(Kb, 'k.pl', KP),
    setup_call_cleanup(open(KP, append, So), write(So, "ceci ( n'est pas du Prolog\n"), close(So)),
    forall(member(Kx, ['/nulle/part', V, historique, Kb]), rfs_refus([P, E, S, '--base', B, '--k', Kx, '--k-essai'], [], S, B)).
test(refus_k_d_essai_sans_k_essai) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_base(B), rfs_k(K),
    rfs_refus([P, E, S, '--base', B, '--k', K], [], S, B).
test(refus_usage, [forall(member(Cas, [sans_k, sans_base, inconnue, repetee_delai, delai_zero, delai_negatif, delai_texte, peu_d_arguments]))]) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_base(B), rfs_k(K),
    rfs_argv(Cas, P, E, S, B, K, Argv), rfs_refus(Argv, [], S, B).
rfs_argv(sans_k, P, E, S, B, _, [P, E, S, '--base', B]).
rfs_argv(sans_base, P, E, S, _, K, [P, E, S, '--k', K, '--k-essai']).
rfs_argv(inconnue, P, E, S, B, K, [P, E, S, '--base', B, '--k', K, '--k-essai', '--inventee', '1']).
rfs_argv(repetee_delai, P, E, S, B, K, [P, E, S, '--base', B, '--k', K, '--k-essai', '--delai', '3', '--delai', '4']).
rfs_argv(delai_zero, P, E, S, B, K, [P, E, S, '--base', B, '--k', K, '--k-essai', '--delai', '0']).
rfs_argv(delai_negatif, P, E, S, B, K, [P, E, S, '--base', B, '--k', K, '--k-essai', '--delai', '-5']).
rfs_argv(delai_texte, P, E, S, B, K, [P, E, S, '--base', B, '--k', K, '--k-essai', '--delai', 'abc']).
rfs_argv(peu_d_arguments, P, E, _, _, _, [P, E]).

% sortie existante sans --ecraser : refus, contenu intact (même un dossier vide) ; un fichier à la place du dossier aussi, même avec --ecraser
test(refus_sortie_existante_sans_ecraser) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), rfs_base(B), rfs_k(K),
    tmp_file(rfs_existante, S1), make_directory_path(S1),
    directory_file_path(S1, 'requete_fermee.jsonl', F), setup_call_cleanup(open(F, write, So), write(So, "ancienne mesure\n"), close(So)),
    tmp_file(rfs_existante_vide, S2), make_directory_path(S2),
    forall(member(S, [S1, S2]),
           ( rfs_etat(S, A), rfs_lancer([P, E, S, '--base', B, '--k', K, '--k-essai'], [], 2, Err), Err \== "", rfs_etat(S, A) )).
test(refus_sortie_qui_est_un_fichier) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), rfs_base(B), rfs_k(K), rfs_ecrire("garde\n", F),
    forall(member(X, [[], ['--ecraser']]),
           ( rfs_lancer([P, E, F, '--base', B, '--k', K, '--k-essai'|X], [], 2, _), rfs_octets(F, "garde\n") )).
% un refus sous --ecraser ne détruit pas la mesure existante
test(un_refus_sous_ecraser_laisse_la_sortie_existante_intacte) :-
    rfs_paires(['a'-'25F(ABSENTE)'], P), rfs_docs_base(D), rfs_entrees(D, E), rfs_base(B), rfs_k(K),
    tmp_file(rfs_anc, S), make_directory_path(S), directory_file_path(S, 'requete_fermee.jsonl', F),
    setup_call_cleanup(open(F, write, So), write(So, "ancienne mesure\n"), close(So)),
    rfs_etat(S, A), rfs_lancer([P, E, S, '--base', B, '--k', K, '--k-essai', '--ecraser'], [], 2, _), rfs_etat(S, A).

:- end_tests(requete_fermee_spec_refus).

% =================================================================================================================================
:- begin_tests(requete_fermee_spec_erreurs, [condition(rfs_udpipe)]).

% en-tête : « toute autre erreur arrête l'outil (code 1), sans sortie » : une requête mal formée dans l'index, après des paires valides
test(erreur_du_noyau_code_1_sans_sortie_partielle) :-
    rfs_nouvelle_base(B), directory_file_path(B, 'requetes_index.pl', F),
    setup_call_cleanup(open(F, append, So, [encoding(utf8)]),
                       write(So, "requete_compilee('99(MAL)', fr, classe, requete('99(MAL)', type(v(x), f(y))), aucune, compilee, [], essai).\n"), close(So)),
    rfs_paires(['a'-'25F(LICORNE)', 'a'-'99(MAL)'], P), rfs_docs_base(D), rfs_entrees(D, E), tmp_file(rfs_s, S), rfs_k(K),
    rfs_lancer([P, E, S, '--base', B, '--k', K, '--k-essai'], [], Code, _), Code == 1, \+ exists_directory(S).

:- end_tests(requete_fermee_spec_erreurs).

% =================================================================================================================================
:- begin_tests(requete_fermee_spec_manifeste, [condition(rfs_udpipe)]).

rfs_manifeste_base(S, M) :-
    rfs_paires_base(Pa), rfs_docs_base(D), rfs_paires(Pa, P), rfs_entrees(D, E), tmp_file(rfs_man, S),
    rfs_outil(P, E, S, [], 0, _), rfs_manifeste(S, M0), M = M0.put(rfs, _{paires: P, entrees: E}).

test(empreintes_du_code_de_k_et_des_entrees) :-
    rfs_manifeste_base(S, M), rfs_charger_k, connaissances_k:manifeste(Mk), memberchk(empreinte_k(H0), Mk), atom_string(H0, H),
    M.k.empreinte_k == H,
    rfs_k(K), directory_file_path(K, 'k.pl', KP), rfs_sha(KP, ShaK), M.k.empreinte_k_pl == ShaK,
    rfs_racine(R), directory_file_path(R, 'outils/mesure/requete_fermee.pl', Outil), rfs_sha(Outil, ShaO), M.code.sha256_requete_fermee_pl == ShaO,
    string(M.code.commit), string_length(M.code.commit, 40),
    atom_string(PF, M.rfs.paires), atom_string(EF, M.rfs.entrees), rfs_sha(PF, ShaP), rfs_sha(EF, ShaE),
    M.entrees.paires_tsv.sha256 == ShaP, M.entrees.entrees_jsonl.sha256 == ShaE,
    directory_file_path(S, 'requete_fermee.jsonl', J), rfs_sha(J, ShaJ), M.sorties.requete_fermee_jsonl.sha256 == ShaJ,
    M.sorties.requete_fermee_jsonl.lignes == 4, !.
% le manifeste dit la dérogation à la péremption de l'index et que le K est d'essai
test(la_derogation_et_le_k_d_essai_sont_inscrits) :-
    rfs_manifeste_base(_, M), M.reglages.index_perime \== null, M.k.usage == "tests", M.test == true, !.
% la base : une autre copie identique a la même empreinte ; un fichier modifié la change
test(empreinte_de_la_base_sensible_au_contenu_et_non_au_chemin) :-
    rfs_paires(['a'-'25F(LICORNE)'], P), rfs_docs_base(D), rfs_entrees(D, E), rfs_k(K),
    rfs_nouvelle_base(B1), rfs_nouvelle_base(B2),
    directory_file_path(B2, 'iconclass.qlf', Q1), directory_file_path(B1, 'iconclass.qlf', Q0), delete_file(Q1), copy_file(Q0, Q1),
    directory_file_path(B2, 'wordnet.qlf', W1), directory_file_path(B1, 'wordnet.qlf', W0), delete_file(W1), copy_file(W0, W1),
    directory_file_path(B2, 'ressources.qlf', R1), directory_file_path(B1, 'ressources.qlf', R0), delete_file(R1), copy_file(R0, R1),
    rfs_sha_base(P, E, K, B1, H1), rfs_sha_base(P, E, K, B2, H2), H1 == H2,
    directory_file_path(B2, 'ressources.pl', Src), setup_call_cleanup(open(Src, append, So), write(So, "% modifié\n"), close(So)),
    rfs_sha_base(P, E, K, B2, H3), H3 \== H1, !.
rfs_sha_base(P, E, K, B, H) :-
    tmp_file(rfs_hb, S), rfs_lancer([P, E, S, '--base', B, '--k', K, '--k-essai'], [], 0, _), rfs_manifeste(S, M), H = M.base.sha256.

% rejeu identique : mêmes octets pour les lignes ; même manifeste hors la section d'exécution ; --ecraser réécrit à l'identique
test(rejeu_identique_et_ecraser) :-
    rfs_manifeste_base(S, M1), directory_file_path(S, 'requete_fermee.jsonl', J), rfs_octets(J, A),
    atom_string(P, M1.rfs.paires), atom_string(E, M1.rfs.entrees),
    rfs_base(B), rfs_etat(B, EB),
    rfs_outil(P, E, S, ['--ecraser'], 0, _), rfs_octets(J, A2), A == A2, rfs_etat(B, EB),
    rfs_manifeste(S, M2), M2.execution.ecraser == true,
    del_dict(execution, M1, _, N1), del_dict(rfs, N1, _, C1), del_dict(execution, M2, _, C2), C1 == C2, !.

:- end_tests(requete_fermee_spec_manifeste).
