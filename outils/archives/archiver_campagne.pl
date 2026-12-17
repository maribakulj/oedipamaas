/*  Construit le dossier d'archive d'une campagne (docs/ARCHIVAGE_CAMPAGNES.md, § 6) : copie en clair (2 Mo au plus) ou tar.xz
    déterministe (au-delà), empreintes SHA-256, CAMPAGNE.json ; refuse un rôle exigé sans fichier ni sans_objet, un chemin cloisonné,
    un fichier sans licence ou de licence tiers_non_verifiee, un fichier source absent, un SHA-256 déclaré faux.

        swipl outils/archives/archiver_campagne.pl -- DESCRIPTION.pl RACINE_SOURCE DOSSIER_SORTIE [--empreintes-interdites FICHIER]

    DESCRIPTION.pl : le fichier de description (le format est dans archives_construction.pl ; un exemple dans
    outils/archives/exemple_description.pl). RACINE_SOURCE : le dossier des sources. DOSSIER_SORTIE : le dossier à créer (absent, ou
    vide), par exemple campagnes/<identifiant> d'un worktree de la branche de données. --empreintes-interdites : un fichier d'empreintes
    SHA-256 (une par ligne) de fichiers cloisonnés, tenu hors des sessions de développement (§ 5) ; sans lui, le contrôle par chemin
    seul est déclaré dans le manifeste.

    Sortie : une ligne de bilan sur la sortie standard, avec l'empreinte du manifeste (celle que les documents citent, § 1).
    Code de sortie : 0 réussi ; 1 refus (message en français sur la sortie d'erreur, rien n'est écrit) ; 2 usage ou erreur imprévue.  */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(archives_commun).
:- use_module(archives_construction).

main :-
    current_prolog_flag(argv, Argv),
    catch(lancer(Argv), E, sortie_erreur(E, Code)),
    ( var(Code) -> Code = 0 ; true ),
    halt(Code).

lancer(Argv) :-
    (   arguments(Argv, Desc, Racine, Sortie, Interdites) -> true
    ;   throw(archivage_refuse(usage('Usage : swipl outils/archives/archiver_campagne.pl -- DESCRIPTION.pl RACINE_SOURCE DOSSIER_SORTIE [--empreintes-interdites FICHIER]'))) ),
    (   Interdites == aucune -> Int = []
    ;   charger_empreintes_interdites(Interdites, Int) ),
    archiver_campagne(Desc, Racine, Sortie, [interdites(Int)]),
    absolute_file_name(Sortie, S),
    atom_concat(S, '/CAMPAGNE.json', M),
    sha256_fichier(M, Sha),
    format("Archive écrite : ~w~nSHA-256 du manifeste : ~w~n", [S, Sha]).

arguments([D, R, S], D, R, S, aucune) :- \+ sub_atom(D, 0, _, _, '--'), !.
arguments([D, R, S, '--empreintes-interdites', F], D, R, S, F) :- !.
arguments(['--empreintes-interdites', F, D, R, S], D, R, S, F).

sortie_erreur(archivage_refuse(usage(M)), 2) :- !, format(user_error, "~w~n", [M]).
sortie_erreur(E, 1) :- E = archivage_refuse(_), !, print_message(error, E).
sortie_erreur(E, 2) :- print_message(error, E).
