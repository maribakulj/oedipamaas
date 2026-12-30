/*  L'identité de l'analyseur des libellés (D18, D18 bis : Stanza par la frontière CoNLL-U ; UDPipe 1 pour la seule base de la CI et
    les essais), employée par lire_libelles.pl et par outils/base/reconstruire_chaine.pl.

    Un analyseur est l'un de :
        udpipe1
        stanza(Version, [modele(Chemin, Sha256), ...])   la version de Stanza et les fichiers de modèles que ses chaînes de traitement
                                                        (en et fr) chargent, chemins relatifs au dossier des modèles, triés.
    Il est inscrit dans libelles_lus.pl (analyseur_des_libelles/1), dans BASE/manifeste-libelles.json et, par son nom seul, dans
    libelles_lus.code.empreinte.

    Les analyses d'un libelles_lus.pl antérieur ne sont réemployées que si son analyseur est CONNU (lu dans le fichier, ou dans son
    empreinte quand elle porte bien sur ce fichier) et ÉGAL à celui qui lirait les textes nouveaux. Rien n'est supposé : un fichier
    Stanza qui n'inscrit ni version ni modèles (antérieur à ce contrôle) est refusé. Aucun repli d'un analyseur vers l'autre.

    D18 bis nomme Stanza 1.10.1 : une autre version est refusée (ce ne serait pas une base de référence), sauf pour une expérience,
    déclarée par un second accord (OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS ; reconstruire_chaine.pl : --stanza-hors-d18bis) et alors
    inscrite dans manifeste-libelles.json (stanza_hors_d18bis).

    Variables d'environnement (posées par reconstruire_chaine.pl, ou à la main pour lire_libelles.pl) :
        OEDIPAMAAS_LIBELLES_UDPIPE    « 1 » : UDPipe 1 ; absente, vide ou « 0 » : Stanza ; toute autre valeur est une erreur ;
        OEDIPAMAAS_LIBELLES_BASE_CI   « 1 » : second accord exigé avec UDPipe 1 (ce n'est pas une base de référence) ;
        OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS
                                      « 1 » : expérience, une version de Stanza autre que celle de D18 bis est admise ; absente, vide
                                      ou « 0 » : refusée ; toute autre valeur est une erreur ; sans objet (refusée) avec UDPipe 1 ;
        OEDIPAMAAS_STANZA             le dossier des modèles de Stanza (défaut : celui de stanza_conllu.py).  */
:- module(analyseur_libelles, [ analyseur_demande/1,          % -(stanza | udpipe), d'après l'environnement
                                analyseur_courant/3,          % +(stanza | udpipe), +HorsD18bis, -Analyseur
                                stanza_hors_d18bis/1,         % -(true | false), d'après l'environnement
                                version_de_stanza_d18bis/1,   % -Version
                                analyseur_du_fichier/2,       % +LibellesLus, -Analyseur
                                exiger_meme_analyseur/2,      % +LibellesLus, +Analyseur
                                nom_de_l_analyseur/2,         % +Analyseur, -(stanza | udpipe1)
                                arguments_de_stanza/1,        % -[Dossier] | [] : le dossier des modèles, s'il est réglé
                                analyseur_en_dict/2           % +Analyseur, -Dict (manifeste)
                              ]).
:- encoding(utf8).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(crypto)).
:- use_module('../../oedipamaas/socle/empreinte_code', [sha256_fichier/2]).

:- prolog_load_context(directory, D),
   atom_concat(D, '/stanza_conllu.py', S),
   assertz(script_de_stanza(S)).

% la version que nomme D18 bis (DECISIONS.md) ; pyproject.toml l'épingle dans l'extra « lecture »
version_de_stanza_d18bis('1.10.1').

%!  stanza_hors_d18bis(-Experience) : l'environnement déclare-t-il une expérience sur une autre version de Stanza ?
stanza_hors_d18bis(Experience) :-
    (   getenv('OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS', V), V \== '', V \== '0'
    ->  (   V == '1' -> Experience = true ; domain_error(oedipamaas_libelles_stanza_hors_d18bis, V) )
    ;   Experience = false
    ).

%!  analyseur_demande(-Choix) : udpipe seulement si les deux accords sont donnés.
analyseur_demande(Choix) :-
    (   getenv('OEDIPAMAAS_LIBELLES_UDPIPE', V), V \== '', V \== '0'
    ->  (   V == '1' -> true ; domain_error(oedipamaas_libelles_udpipe, V) ),
        (   getenv('OEDIPAMAAS_LIBELLES_BASE_CI', '1')
        ->  (   stanza_hors_d18bis(false) -> Choix = udpipe
            ;   refuser(lire, libelles_avec_udpipe, 'OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS',
                        "OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS porte sur la version de Stanza : elle n'a pas de sens avec UDPipe 1", [])
            )
        ;   refuser(lire, libelles_avec_udpipe, 'OEDIPAMAAS_LIBELLES_UDPIPE',
                    "UDPipe 1 n'est pas l'analyseur des libellés (D18 bis : Stanza) ; ce n'est pas une base de référence. Réservé à la base de la CI et aux essais : poser aussi OEDIPAMAAS_LIBELLES_BASE_CI=1 (reconstruire_chaine.pl : --udpipe --base-ci)", [])
        )
    ;   Choix = stanza
    ).

%!  analyseur_courant(+Choix, +HorsD18bis, -Analyseur) : ce qui lirait un texte nouveau. Pour Stanza, stanza_conllu.py
%   --description charge les chaînes de traitement : une installation ou des modèles manquants sont une erreur, comme une version
%   autre que celle de D18 bis quand HorsD18bis est false. HorsD18bis est sans objet pour UDPipe 1.
analyseur_courant(Choix, HorsD18bis, Analyseur) :-
    must_be(oneof([stanza, udpipe]), Choix),
    must_be(boolean, HorsD18bis),
    (   Choix == udpipe -> Analyseur = udpipe1
    ;   decrire_stanza(Analyseur),
        exiger_version_de_d18bis(Analyseur, HorsD18bis)
    ).

exiger_version_de_d18bis(_, true) :- !.
exiger_version_de_d18bis(stanza(V, _), false) :-
    version_de_stanza_d18bis(Attendue),
    (   V == Attendue -> true
    ;   refuser(lire, libelles_avec_stanza, V,
                "Stanza ~w est installé, D18 bis nomme Stanza ~w (pyproject.toml, extra « lecture ») : ce ne serait pas une base de référence. Pour une expérience seulement, inscrite au manifeste : reconstruire_chaine.pl --stanza-hors-d18bis (lire_libelles.pl : OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS=1)", [V, Attendue])
    ).

arguments_de_stanza(Args) :-
    (   getenv('OEDIPAMAAS_STANZA', D), D \== '' -> Args = [D] ; Args = [] ).

decrire_stanza(stanza(Version, Modeles)) :-
    script_de_stanza(Script),
    arguments_de_stanza(Dossier),
    setup_call_cleanup(
        process_create(path(python3), [Script, '--description'|Dossier], [stdout(pipe(O)), process(P)]),
        ( set_stream(O, encoding(utf8)), read_string(O, _, Texte) ),
        ( close(O), process_wait(P, Statut) )),
    (   Statut == exit(0) -> true
    ;   refuser(lire, libelles_avec_stanza, Statut,
                "Stanza n'est pas utilisable (stanza_conllu.py --description : ~w) : installer stanza (pyproject.toml, extra « lecture ») et ses modèles (OEDIPAMAAS_STANZA). Aucun repli vers UDPipe", [Statut])
    ),
    atom_json_dict(Texte, D, []),
    atom_string(Version, D.version),
    Noms = D.fichiers,
    (   Noms == [] -> existence_error(modeles_stanza, D.dossier) ; true ),
    maplist(modele_hache(D.dossier), Noms, Modeles0),
    sort(Modeles0, Modeles).

modele_hache(Dossier, Nom0, modele(Nom, Sha)) :-
    atom_string(Nom, Nom0),
    directory_file_path(Dossier, Nom, F),
    sha256_fichier(F, Sha).

nom_de_l_analyseur(udpipe1, udpipe1).
nom_de_l_analyseur(stanza(_, _), stanza).

analyseur_en_dict(udpipe1, _{nom: udpipe1}).
analyseur_en_dict(stanza(V, Ms), _{nom: stanza, version: V, modeles: Ds}) :-
    maplist(modele_en_dict, Ms, Ds).
modele_en_dict(modele(F, S), _{fichier: F, sha256: S}).

% ------------------------------------------------------------------------------------------------------------------------
% L'analyseur d'un libelles_lus.pl existant : ce que le fichier inscrit ; à défaut (fichier antérieur), ce que dit son empreinte,
% et seulement si elle porte sur ces octets. Les deux doivent concorder.

%!  analyseur_du_fichier(+Fichier, -Analyseur) : erreur si l'analyseur n'est pas établi.
analyseur_du_fichier(F, Analyseur) :-
    must_be(atom, F),
    (   exists_file(F) -> true ; existence_error(file, F) ),
    inscrits(F, Inscrits),
    nom_selon_l_empreinte(F, NomEmpreinte),
    analyseur_etabli(F, Inscrits, NomEmpreinte, Analyseur).

analyseur_etabli(F, [A], NomEmpreinte, A) :- !,
    (   bien_forme(A) -> true ; domain_error(analyseur_des_libelles, A) ),
    nom_de_l_analyseur(A, Nom),
    (   ( NomEmpreinte == aucun ; NomEmpreinte == Nom ) -> true
    ;   refuser(reemployer, analyses, F, "~w inscrit l'analyseur ~w et son empreinte (.code.empreinte) dit ~w", [F, Nom, NomEmpreinte])
    ).
analyseur_etabli(_, [], udpipe1, udpipe1) :- !.
analyseur_etabli(F, [], stanza, _) :- !,
    refuser(reemployer, analyses, F,
            "~w est lu par Stanza (son empreinte le dit) mais n'inscrit ni la version ni les modèles : son analyseur ne peut pas être comparé à celui qui lirait les textes nouveaux. Relire les libellés sans --analyses", [F]).
analyseur_etabli(F, [], aucun, _) :- !,
    refuser(reemployer, analyses, F,
            "~w n'inscrit pas son analyseur et aucune empreinte (.code.empreinte) portant sur ce fichier ne le dit : il n'est pas supposé", [F]).
analyseur_etabli(F, As, _, _) :-
    refuser(reemployer, analyses, F, "~w inscrit plusieurs analyseurs : ~q", [F, As]).

bien_forme(udpipe1).
bien_forme(stanza(V, Ms)) :- atom(V), is_list(Ms), Ms \== [], forall(member(M, Ms), ( M = modele(F, S), atom(F), atom(S) )).

% les faits analyseur_des_libelles/1 écrits en tête du fichier (avant la première partie/7)
inscrits(F, As) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), inscrits_du_flux(S, As), close(S)).
inscrits_du_flux(S, As) :-
    read_term(S, T, [syntax_errors(error)]),
    (   ( T == end_of_file ; nonvar(T), T = partie(_, _, _, _, _, _, _) ) -> As = []
    ;   nonvar(T), T = analyseur_des_libelles(A) -> As = [A|R], inscrits_du_flux(S, R)
    ;   inscrits_du_flux(S, As)
    ).

% stanza | udpipe1 d'après le fichier .code.empreinte voisin, si son sha256 du produit est celui de Fichier ; sinon aucun
nom_selon_l_empreinte(F, Nom) :-
    file_name_extension(Sans, pl, F), !,
    file_name_extension(Sans, 'code.empreinte', E),
    (   exists_file(E),
        setup_call_cleanup(open(E, read, S, [encoding(utf8)]), read_term(S, T, [syntax_errors(error)]), close(S)),
        nonvar(T), T = code_produit(2, libelles_lus, Enregistre, _, _, _, Params),
        sha256_fichier(F, Sha), Sha == Enregistre,
        is_list(Params), memberchk(analyseur(N), Params), memberchk(N, [stanza, udpipe1])
    ->  Nom = N
    ;   Nom = aucun
    ).
nom_selon_l_empreinte(_, aucun).

%!  exiger_meme_analyseur(+Fichier, +Courant)
exiger_meme_analyseur(F, Courant) :-
    analyseur_du_fichier(F, A),
    (   A == Courant -> true
    ;   en_texte(A, TA), en_texte(Courant, TC),
        refuser(reemployer, analyses, F,
                "les analyses de ~w sont de ~s, les textes nouveaux seraient lus par ~s : mélange refusé. Relire sans --analyses, ou avec l'analyseur du fichier", [F, TA, TC])
    ).

en_texte(udpipe1, "udpipe1").
en_texte(stanza(V, Ms), T) :-
    % l'empreinte de la liste des modèles : deux listes différentes se voient dans le message
    format(string(L), "~q", [Ms]), crypto_data_hash(L, H, [algorithm(sha256), encoding(utf8)]),
    sub_atom(H, 0, 12, _, Court), length(Ms, N),
    format(string(T), "stanza ~w (~d fichiers de modèles, liste ~w)", [V, N, Court]).

refuser(Action, Type, Objet, Format, Args) :-
    format(string(M), Format, Args),
    throw(error(permission_error(Action, Type, Objet), context(analyseur_libelles, M))).
