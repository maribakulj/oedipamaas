/*  Outils communs de test_d0b_genres.pl et test_d_r_recit.pl (chantier R, docs/CHANTIER_R.md, § 4.1 et § 4.2) : lire une liste d'assertions
    (docs/ASSERTIONS.md) par lemme, par passage et par portée ; appeler la commande ; les prérequis. Aucune valeur attendue ici : seulement des
    accesseurs sur les termes du langage d'assertions et sur les lignes JSON de la sortie.  */
:- module(aide_r, [ racine/1, commande_pl/1, base/1, prerequis_manquants/1, chaine_voulue/0, chaine_ou_saut/2, commande_ou_saut/2, base_pour_commande/1,
                    lancer/6, dossier_neuf/1, ecrire_entree/2, lire_sorties/2, lot_fichier_exit/8,
                    doc_de_figure/6,
                    lemme_ids/3, portee_de/3, enonciateur_de/3, passage_de/4, sous_chaine_span/3, ids_dans_portee/4,
                    ids_de_toutes_les_assertions/2, texte_des_assertions/2,
                    empreinte_fichier/2, canon_sha/2, ecart_champs/3,
                    lire_attendu_fichier/2, comparer_sortie/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(crypto)).
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/protocole', []).

:- prolog_load_context(directory, D), asserta(dossier_aide(D)).
racine(R) :- dossier_aide(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
commande_pl(P) :- racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', P).

% ------------------------------------------------------------------------------------------------------------------
% les prérequis (comme test_d0_titre.pl : un prérequis absent est un saut déclaré, ou un échec avec OEDIPAMAAS_CI_CHAINE=1)

chaine_voulue :- getenv('OEDIPAMAAS_CI_CHAINE', '1').

base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== '', exists_directory(B).

prerequis_manquants(Ms) :- findall(M, manque(M), Ms).
manque('swipl absent') :- \+ absolute_file_name(path(swipl), _, [access(execute), file_errors(fail)]).
manque('OEDIPAMAAS_BASE absente (dossier de la base compilée)') :- \+ base(_).
manque('OEDIPAMAAS_UDPIPE absent ou non exécutable') :- \+ ( getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute) ).
manque('OEDIPAMAAS_MODELES absent') :- \+ ( getenv('OEDIPAMAAS_MODELES', M), exists_directory(M) ).

% Le second argument est la clé d'un prérequis (lecteur, commande), pas un groupe plunit : le message le dit, et ne l'écrit pas entre
% parenthèses, forme que outils/ci/liste_sauts.py lit comme « fichier (groupe) : SAUTÉ ».
chaine_ou_saut(Nom, Groupe) :-
    prerequis_manquants(Ms),
    (   Ms == [] -> true
    ;   chaine_voulue -> true
    ;   format(user_error, "~w : prérequis ~w : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Nom, Groupe, Ms]), fail
    ).

% commande_ou_saut(+Nom, +Groupe) : comme chaine_ou_saut/2, et la base porte la chaîne complète (requetes_index.pl), sans laquelle la commande ne tourne pas
commande_ou_saut(Nom, Groupe) :-
    (   chaine_ou_saut(Nom, Groupe) -> true ; fail ),
    (   prerequis_manquants([]) -> true ; chaine_voulue ),      % les prérequis manquants avec CI_CHAINE=1 : la commande échouera, bruyamment
    (   ( prerequis_manquants([]), base(B), directory_file_path(B, 'requetes_index.pl', F), \+ exists_file(F) )
    ->  (   chaine_voulue -> true
        ;   format(user_error, "~w : prérequis ~w : SAUTÉ (la base ~w ne porte pas requetes_index.pl : la commande ne peut pas tourner ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Nom, Groupe, B]), fail )
    ;   true ).

% base_pour_commande(-B) : la base de OEDIPAMAAS_BASE, qui doit porter la chaîne complète (requetes_index.pl) pour que la COMMANDE tourne ; sinon une
% erreur dit ce qui manque (le test échoue, il n'est pas sauté : la commande est exigée par les critères). Un index périmé est refusé par la commande
% (code 2), sauf OEDIPAMAAS_INDEX_PERIME=accepter dans l'environnement : ces fichiers ne la posent jamais eux-mêmes.
base_pour_commande(B) :-
    (   prerequis_manquants([]) -> true ; throw(error(existence_error(prerequis, _), _)) ),
    base(B),
    (   directory_file_path(B, 'requetes_index.pl', F), exists_file(F) -> true
    ;   throw(error(existence_error(requetes_index, B), context(base_pour_commande/1, 'la base ne porte pas requetes_index.pl : la commande ne peut pas tourner')))
    ).

% ------------------------------------------------------------------------------------------------------------------
% la commande

lancer(Script, Args, EnvSup, Exit, Out, Err) :-
    racine(R), append(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'], EnvSup, Env),
    setup_call_cleanup(
        process_create(path(swipl), [Script|Args], [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(Env)]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

dossier_neuf(D) :- tmp_file(chantier_r, D), make_directory_path(D).

ecrire_entree(Fichier, Docs) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       forall(member(D, Docs), ( json_write_dict(S, D, [width(0)]), nl(S) )),
                       close(S)).

lire_sorties(Fichier, Sorties) :-
    read_file_to_string(Fichier, Texte, [encoding(utf8)]),
    split_string(Texte, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    maplist(json_ligne, Ls, Sorties).
json_ligne(L, D) :- atom_json_dict(L, D, []).

% lot_fichier_exit(+Docs, +ArgsSup, +EnvSup, -Exit, -Sorties, -Manifeste, -Stderr, -Dossier) : la commande sur un lot de documents (dicts JSON)
lot_fichier_exit(Docs, ArgsSup, EnvSup, Exit, Sorties, Manifeste, Err, Dir) :-
    base_pour_commande(Base), dossier_neuf(Dir),
    directory_file_path(Dir, 'entree.jsonl', Entree), ecrire_entree(Entree, Docs),
    directory_file_path(Dir, 'sortie.jsonl', Sortie), directory_file_path(Dir, 'sortie.manifeste.json', FM),
    commande_pl(Cmd),
    append(['--base', Base, '--entree', Entree, '--sortie', Sortie], ArgsSup, Args),
    lancer(Cmd, Args, EnvSup, Exit, _, Err),
    (   exists_file(Sortie) -> lire_sorties(Sortie, Sorties) ; Sorties = [] ),
    (   exists_file(FM) -> setup_call_cleanup(open(FM, read, S, [encoding(utf8)]), json_read_dict(S, Manifeste), close(S)) ; Manifeste = aucun ).

% ------------------------------------------------------------------------------------------------------------------
% le document passé à oedipamaas:assertions_de_figure/3 : celui que lire_entree/3 rend pour une ligne d'entrée (langue et genre en atomes)

% doc_de_figure(+Id, +Langue, +Genre, +Texte, +Strict, -Doc) : Strict : true | false | aucun (option absente)
doc_de_figure(Id, Langue, Genre, Texte, Strict, Doc) :-
    atom_string(Id, IdS), atom_string(Langue, LangueS), atom_string(Genre, GenreS),
    D0 = _{id: IdS, texte: Texte, langue: LangueS, genre: GenreS},
    (   Strict == aucun -> D1 = D0 ; D1 = D0.put(options, _{strict: Strict}) ),
    (   Genre == aucun -> del_dict(genre, D1, _, D2) ; D2 = D1 ),
    protocole:lire_entree(D2, R, inconnu),
    (   R = ok(Doc) -> true
    ;   throw(error(entree_refusee(R), context(doc_de_figure/6, 'lire_entree/3 a refusé le document de test')))
    ).

% ------------------------------------------------------------------------------------------------------------------
% lire des assertions (docs/ASSERTIONS.md)

minuscule(X, M) :- ( string(X) -> atom_string(A, X) ; A = X ), downcase_atom(A, M).

% lemme_ids(+Fs, +Variantes, -Ids) : les identifiants d'assertion (entité, événement, nom propre, propriété) dont le lemme est l'une des variantes :
% la tête d'une entité (entite/3), le prédicat d'un événement (evenement/3), le texte d'un nom propre (nom/4 : l'identifiant du nom ET de son entité),
% une propriété (propriete/4)
lemme_ids(Fs, Variantes, Ids) :-
    maplist(minuscule, Variantes, Vs),
    findall(Id, ( member(F, Fs), lemme_de(F, L, Ids0), minuscule(L, Lm), memberchk(Lm, Vs), member(Id, Ids0) ), Ids0s),
    sort(Ids0s, Ids).
lemme_de(entite(E, T, _), T, [E]).
lemme_de(evenement(V, P, _), P, [V]).
lemme_de(nom(A, E, N, _), N, [A, E]).
lemme_de(propriete(A, _, P, _), P, [A]).

portee_de(Fs, Id, P) :- memberchk(portee(Id, P), Fs).
enonciateur_de(Fs, Id, E) :- memberchk(enonciateur(Id, E), Fs).

% passage_de(+Fs, +Id, -Debut, -Fin) : le passage de l'assertion Id (entité, événement, nom, propriété, relation)
passage_de(Fs, Id, D, F) :-
    (   memberchk(entite(Id, _, P), Fs) ; memberchk(evenement(Id, _, P), Fs) ; memberchk(nom(Id, _, _, P), Fs)
    ;   memberchk(propriete(Id, _, _, P), Fs) ; memberchk(relation(Id, _, _, _, P), Fs) ), !,
    memberchk(passage(P, D, F), Fs).

% ids_de_toutes_les_assertions(+Fs, -Ids) : entités, événements, noms, propriétés, relations (les termes qui portent une portée)
ids_de_toutes_les_assertions(Fs, Ids) :-
    findall(Id, ( member(F, Fs), ( F = entite(Id, _, _) ; F = evenement(Id, _, _) ; F = nom(Id, _, _, _) ; F = propriete(Id, _, _, _) ; F = relation(Id, _, _, _, _) ) ), L),
    sort(L, Ids).

texte_des_assertions(Fs, T) :- memberchk(texte(T), Fs).

% sous_chaine_span(+Texte, +Sous, -Debut-Fin) : la première occurrence de Sous dans Texte (positions en caractères, comme passage/3)
sous_chaine_span(Texte, Sous, D-F) :- sub_string(Texte, D, L, _, Sous), !, F is D + L.

% ids_dans_portee(+Fs, +Spans, -Ids, -Hors) : les assertions dont le passage est contenu dans l'un des spans ; Hors : les autres
ids_dans_portee(Fs, Spans, Dedans, Hors) :-
    ids_de_toutes_les_assertions(Fs, Tous),
    partition(dans_un_span(Fs, Spans), Tous, Dedans, Hors).
dans_un_span(Fs, Spans, Id) :- passage_de(Fs, Id, D, F), member(B-E, Spans), D >= B, F =< E, !.

% ------------------------------------------------------------------------------------------------------------------
% empreintes : sha256 d'un fichier ; d'un terme JSON en forme canonique (clés triées)

empreinte_fichier(F, H) :- read_file_to_codes(F, Cs, [encoding(octet)]), crypto_data_hash(Cs, H, [algorithm(sha256), encoding(octet)]).

canon_sha(V, H) :- canon(V, C), crypto_data_hash(C, H, [algorithm(sha256), encoding(utf8)]).
canon(V, S) :- is_dict(V), !, dict_pairs(V, _, Ps), msort(Ps, Ps1), maplist(canon_paire, Ps1, Ks),
    atomic_list_concat(Ks, ',', A), format(string(S), "{~w}", [A]).
canon(V, S) :- is_list(V), !, maplist(canon, V, Ss), atomic_list_concat(Ss, ',', A), format(string(S), "[~w]", [A]).
canon(V, S) :- format(string(S), "~q", [V]).
canon_paire(K-X, KS) :- canon(X, XS), format(string(KS), "~q:~w", [K, XS]).

% ecart_champs(+DictA, +DictB, -Cles) : les clés dont les valeurs diffèrent
ecart_champs(A, B, Cles) :-
    dict_pairs(A, _, PA), dict_pairs(B, _, PB), pairs_keys(PA, KA), pairs_keys(PB, KB), union(KA, KB, Ks),
    include(cle_differe(A, B), Ks, Cles).
cle_differe(A, B, K) :- \+ ( get_dict(K, A, V), get_dict(K, B, W), V == W ).

% ------------------------------------------------------------------------------------------------------------------
% la comparaison à une référence figée (donnees_*/…attendu_e0935dc.pl : ligne(Id), champ(Id, Chemin, Sha), produits par figer_references.pl)

lire_attendu_fichier(F, Faits) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_attendu_(S, Faits), close(S)).
lire_attendu_(S, Faits) :-
    read_term(S, T, []),
    (   T == end_of_file -> Faits = []
    ;   ( T = ligne(_) ; T = champ(_, _, _) ) -> Faits = [T|R], lire_attendu_(S, R)
    ;   lire_attendu_(S, Faits) ).

% comparer_sortie(+Sortie, +Attendu, +Mode, -Probleme) : Mode : noyau (le champ `lecture`, et des sous-champs additifs de `versions`, sont tolérés : le second est
% affiché ; voir le rapport sur la tension entre A1 et D-r point 4) | historique (aucun champ ni sous-champ additif : A2, « à l'octet près »).
% Champs exclus (docs/CHANTIER_R.md, § 4.1 A1, A2) : protocole, couts_ms, versions.regles, versions.reglages.index_perime ; document sert de clé.
% Echoue sans problème quand la ligne est conforme.
comparer_sortie(Sortie, Attendu, Mode, Pb) :-
    get_dict(document, Sortie, Id),
    (   \+ memberchk(ligne(Id), Attendu) -> Pb = ligne_inconnue(Id)
    ;   member(champ(Id, Chemin, Sha), Attendu), valeur_de(Sortie, Chemin, V),
        (   V == absent -> Pb = champ_absent(Id, Chemin)
        ;   canon_sha(V, H), H \== Sha, Pb = champ_different(Id, Chemin)
        )
    ;   get_dict(K, Sortie, _), \+ memberchk(K, [protocole, couts_ms, document, versions]),
        \+ memberchk(champ(Id, K, _), Attendu),
        \+ ( Mode == noyau, K == lecture ),
        Pb = champ_additif(Id, K)
    ;   get_dict(versions, Sortie, Vs), is_dict(Vs), get_dict(Sub, Vs, _), Sub \== regles,
        atom_concat('versions/', Sub, Chemin), \+ memberchk(champ(Id, Chemin, _), Attendu),
        (   Mode == noyau -> format(user_error, "  note : ~w : sous-champ additif versions.~w (toléré hors A2)~n", [Id, Sub]), fail
        ;   Pb = versions_additive(Id, Sub) )
    ).

valeur_de(Sortie, Chemin, V) :-
    (   sub_atom(Chemin, 0, _, _, 'versions/')
    ->  sub_atom(Chemin, 9, _, 0, Sub),
        (   get_dict(versions, Sortie, Vs), is_dict(Vs), get_dict(Sub, Vs, X0) -> sans_index_perime(Sub, X0, V) ; V = absent )
    ;   (   get_dict(Chemin, Sortie, V0) -> sans_regles_historiques(Chemin, V0, V) ; V = absent )
    ).
% Arbitrage du 19/12 (orchestrateur ; docs/CHANTIER_R.md, § 4.1, A2) : `historique.versions.regles` est l'empreinte du code, comme
% `versions.regles`, déjà exclu ; elle change avec toute modification d'un fichier source empreinté. Le reste du champ est comparé.
sans_regles_historiques(historique, V0, V) :-
    is_dict(V0), get_dict(versions, V0, Vs0), is_dict(Vs0), del_dict(regles, Vs0, _, Vs), !, V = V0.put(versions, Vs).
sans_regles_historiques(_, V, V).
sans_index_perime(reglages, X, X1) :- is_dict(X), del_dict(index_perime, X, _, X0), !, X1 = X0.
sans_index_perime(_, X, X).
