/*  Les définitions communes aux outils d'archivage des campagnes (docs/ARCHIVAGE_CAMPAGNES.md) : les rôles exigés (§ 2), les
    seuils de forme (§ 6), le cloisonnement (§ 5), les licences (§ 4), l'empreinte SHA-256 (library(crypto), en flux), les
    processus tar et xz, l'écriture de JSON déterministe, les messages des refus.

    Ce module ne lance rien : les scripts outils/archives/archiver_campagne.pl et verifier_campagne.pl l'utilisent, par
    archives_construction.pl et archives_verification.pl.

    Les refus de l'archivage sont l'exception archivage_refuse(Detail) ; Detail est l'un des termes de message//1 ci-dessous
    (son nom est le nom du refus). Aucun refus n'est remplacé par un repli.  */
:- module(archives_commun,
          [ roles_exiges/1, seuil_clair/1, taille_max_archive/1, fragment_cloisonne/1,
            chemin_cloisonne/2, chemin_relatif_sur/1, chemin_sans_lien/2,
            sha256_fichier/2, sha256_hex/2, commit_valide/1, identifiant_valide/1, date_valide/1,
            licence_est_tiers_non_verifiee/1, normaliser_texte/2,
            executer/2, executer_vers_fichier/3, sortie_de/3,
            json_ecrire/2, charger_empreintes_interdites/2
          ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(crypto)).
:- use_module(library(filesex)).

:- multifile prolog:message//1.

%!  roles_exiges(-Roles)
%   Les dix rôles de § 2 : chacun a des fichiers ou une déclaration sans_objet. Pour moteur, la déclaration du commit tient lieu
%   de contenu ; pour ressources, une entrée de la liste « ressources » du manifeste (§ 3) y tient lieu.
roles_exiges([population, echantillon, consignes, annotations, adjudications, resultats_bruts, mesures, scripts,
              ressources, moteur]).

%!  seuil_clair(-Octets)       au plus 2 Mo en clair (2 097 152 octets), au-delà en tar.xz (§ 6)
seuil_clair(2097152).
%!  taille_max_archive(-Octets) une archive est découpée au-delà de 90 Mo (90 * 1024 * 1024 octets)
taille_max_archive(94371840).

%!  fragment_cloisonne(?Fragment)   les sous-chaînes d'un chemin cloisonné (§ 5)
fragment_cloisonne(banc_scelle).
fragment_cloisonne(reference_autorisee).
fragment_cloisonne(qualification_independante).
fragment_cloisonne(banc_qualif).
fragment_cloisonne('oedipamaas-qualif-wt').

%!  chemin_cloisonne(+Chemin, -Fragment)
%   Réussit si le chemin contient un fragment cloisonné (sans égard à la casse : un refus de plus vaut mieux qu'une fuite).
chemin_cloisonne(Chemin, Fragment) :-
    text_to_string(Chemin, S), string_lower(S, L),
    fragment_cloisonne(Fragment),
    sub_string(L, _, _, _, Fragment), !.

%!  chemin_relatif_sur(+Chemin)
%   Un chemin relatif propre : non vide, sans « / » initial, sans composante vide, « . » ou « .. », sans caractère de contrôle
%   ni « \ ».
chemin_relatif_sur(Texte) :-
    text_to_string(Texte, S), S \== "",
    \+ sub_string(S, 0, 1, _, "/"),
    split_string(S, "/", "", Parts),
    \+ ( member(P, Parts), memberchk(P, ["", ".", ".."]) ),
    string_codes(S, Cs),
    \+ ( member(C, Cs), ( C < 32 ; C =:= 127 ; C =:= 0'\\ ) ).

%!  chemin_sans_lien(+Base, +Rel)
%   Aucune composante de Rel, sous Base, n'est un lien symbolique (un lien pourrait mener hors de la racine ou dans un dossier
%   cloisonné).
chemin_sans_lien(Base, Rel) :-
    split_string(Rel, "/", "", Parts),
    sans_lien_(Parts, Base).

sans_lien_([], _).
sans_lien_([P|Ps], Dir) :-
    directory_file_path(Dir, P, F),
    \+ read_link(F, _, _),
    sans_lien_(Ps, F).

%!  sha256_fichier(+Fichier, -Hex)
%   Hex : la chaîne (minuscules) du SHA-256 des octets du fichier, lu en flux (library(crypto)).
sha256_fichier(Fichier, Hex) :-
    crypto_file_hash(Fichier, H, [algorithm(sha256), encoding(octet)]),
    atom_string(H, Hex).

%!  sha256_hex(+Texte, -Hex)
%   Texte est une empreinte SHA-256 en hexadécimal (64 chiffres, majuscules acceptées) ; Hex : sa forme en minuscules.
sha256_hex(Texte, Hex) :-
    ( string(Texte) ; atom(Texte) ), !,
    text_to_string(Texte, S), string_lower(S, Hex),
    string_length(Hex, 64),
    string_codes(Hex, Cs), maplist(chiffre_hex, Cs).

chiffre_hex(C) :- ( between(0'0, 0'9, C) ; between(0'a, 0'f, C) ), !.

%!  commit_valide(+Texte)   40 chiffres hexadécimaux en minuscules
commit_valide(Texte) :-
    ( string(Texte) ; atom(Texte) ), !,
    text_to_string(Texte, S), string_length(S, 40),
    string_codes(S, Cs), maplist(chiffre_hex, Cs).

%!  identifiant_valide(+Texte)   lettres, chiffres, « _ », « - » et « . » ; ne commence pas par « . »
identifiant_valide(Texte) :-
    ( string(Texte) ; atom(Texte) ), !,
    text_to_string(Texte, S), S \== "",
    string_codes(S, [C0|Cs]), C0 =\= 0'.,
    maplist(car_identifiant, [C0|Cs]).

car_identifiant(C) :-
    (   between(0'a, 0'z, C) ; between(0'A, 0'Z, C) ; between(0'0, 0'9, C) ; memberchk(C, `_-.`) ), !.

%!  date_valide(+Texte)   AAAA-MM-JJ, un jour qui existe
date_valide(Texte) :-
    ( string(Texte) ; atom(Texte) ), !,
    text_to_string(Texte, S),
    split_string(S, "-", "", [Ys, Ms, Ds]),
    string_length(Ys, 4), string_length(Ms, 2), string_length(Ds, 2),
    maplist([T, N]>>( string_codes(T, Cs), Cs \== [], maplist([C]>>between(0'0, 0'9, C), Cs), number_string(N, T) ),
            [Ys, Ms, Ds], [Y, M, D]),
    M >= 1, M =< 12, D >= 1,
    date_time_stamp(date(Y, M, D, 0, 0, 0, 0, -, -), St),
    stamp_date_time(St, date(Y, M, D, _, _, _, _, _, _), 0).

%!  licence_est_tiers_non_verifiee(+Licence)
licence_est_tiers_non_verifiee(L) :-
    ( atom(L) ; string(L) ), !,
    text_to_string(L, S), string_lower(S, "tiers_non_verifiee").

%!  normaliser_texte(+Texte, -Chaine)   un atome ou une chaîne devient une chaîne ; tout autre terme est une erreur de type
normaliser_texte(T, S) :-
    (   ( atom(T) ; string(T) ) -> atom_string(T, S)
    ;   must_be(text, T) ).

% ---------------------------------------------------------------------------------------------------------------------
% processus (tar, xz)
% ---------------------------------------------------------------------------------------------------------------------

%!  executer(+Programme, +Arguments)
%   Lance le programme (trouvé par PATH, environnement LC_ALL=C) ; échoue par une exception si son code de sortie n'est pas 0.
executer(Prog, Args) :-
    sortie_de(Prog, Args, _).

%!  sortie_de(+Programme, +Arguments, -Texte)
%   Idem ; Texte : ce que le programme écrit sur sa sortie standard (chaîne UTF-8).
sortie_de(Prog, Args, Texte) :-
    setup_call_cleanup(
        process_create(path(Prog), Args,
                       [ stdout(pipe(Out, [encoding(utf8)])), stderr(pipe(Err, [encoding(utf8)])), process(Pid),
                         environment(['LC_ALL'='C']) ]),
        ( read_string(Out, _, Texte), read_string(Err, _, Msg) ),
        ( close(Out), close(Err) ) ),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true
    ;   throw(error(echec_processus(Prog, Statut, Msg), _)) ).

%!  executer_vers_fichier(+Programme, +Arguments, +Fichier)
%   La sortie standard (binaire) du programme est écrite dans Fichier.
executer_vers_fichier(Prog, Args, Fichier) :-
    setup_call_cleanup(
        process_create(path(Prog), Args,
                       [ stdout(pipe(Out, [type(binary)])), stderr(pipe(Err, [encoding(utf8)])), process(Pid),
                         environment(['LC_ALL'='C']) ]),
        setup_call_cleanup(open(Fichier, write, F, [type(binary)]),
                           copy_stream_data(Out, F), close(F)),
        close(Out) ),
    read_string(Err, _, Msg), close(Err),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true
    ;   throw(error(echec_processus(Prog, Statut, Msg), _)) ).

% ---------------------------------------------------------------------------------------------------------------------
% JSON déterministe
% ---------------------------------------------------------------------------------------------------------------------

%!  json_ecrire(+Flux, +Valeur)
%   Écrit Valeur en JSON, indenté de deux espaces, clés triées, fin de ligne finale ; mêmes octets à chaque appel. Valeur :
%   obj(Paires) (Paires : liste Cle-Valeur, clés en chaînes, sans doublon), liste, chaîne, entier, true, false ou null.
%   Le flux doit être en UTF-8.
json_ecrire(S, V) :- json_val(S, V, 0), nl(S).

json_val(S, V, _) :- string(V), !, json_chaine(S, V).
json_val(S, V, _) :- integer(V), !, write(S, V).
json_val(S, V, _) :- memberchk(V, [true, false, null]), !, write(S, V).
json_val(S, [], _) :- !, write(S, '[]').
json_val(S, L, N) :-
    is_list(L), !,
    N1 is N + 2,
    write(S, '[\n'),
    json_elements(L, S, N1),
    nl(S), json_indent(S, N), write(S, ']').
json_val(S, obj([]), _) :- !, write(S, '{}').
json_val(S, obj(Ps), N) :- !,
    must_be(list, Ps),
    forall(member(P, Ps), ( P = _-_ -> true ; type_error(paire, P) )),
    msort(Ps, Tri),
    pairs_keys(Tri, Ks),
    (   sort(Ks, KsU), length(Ks, Nk), length(KsU, Nk) -> true
    ;   domain_error(cles_json_distinctes, Ks) ),
    N1 is N + 2,
    write(S, '{\n'),
    json_membres(Tri, S, N1),
    nl(S), json_indent(S, N), write(S, '}').
json_val(_, V, _) :- type_error(valeur_json, V).

json_elements([X], S, N) :- !, json_indent(S, N), json_val(S, X, N).
json_elements([X|Xs], S, N) :- json_indent(S, N), json_val(S, X, N), write(S, ',\n'), json_elements(Xs, S, N).

json_membres([K-V], S, N) :- !, json_membre(S, K, V, N).
json_membres([K-V|Ps], S, N) :- json_membre(S, K, V, N), write(S, ',\n'), json_membres(Ps, S, N).

json_membre(S, K, V, N) :-
    must_be(string, K),
    json_indent(S, N), json_chaine(S, K), write(S, ': '), json_val(S, V, N).

json_indent(S, N) :- forall(between(1, N, _), put_char(S, ' ')).

json_chaine(S, Str) :-
    string_codes(Str, Cs),
    put_char(S, '"'),
    forall(member(C, Cs), json_car(S, C)),
    put_char(S, '"').

json_car(S, 0'") :- !, write(S, '\\"').
json_car(S, 0'\\) :- !, write(S, '\\\\').
json_car(S, 0'\n) :- !, write(S, '\\n').
json_car(S, 0'\r) :- !, write(S, '\\r').
json_car(S, 0'\t) :- !, write(S, '\\t').
json_car(S, C) :- ( C < 32 ; C =:= 127 ), !, format(atom(H), '~`0t~16r~4|', [C]), write(S, '\\u'), write(S, H).
json_car(S, C) :- put_code(S, C).

% ---------------------------------------------------------------------------------------------------------------------
% la liste d'empreintes interdites (§ 5)
% ---------------------------------------------------------------------------------------------------------------------

%!  charger_empreintes_interdites(+Fichier, -Empreintes)
%   Fichier : une empreinte SHA-256 par ligne (lignes vides et commentaires « # » ignorés). Empreintes : liste triée, en
%   minuscules. Une ligne mal formée est un refus (empreintes_interdites_invalides), une liste sans aucune empreinte aussi
%   (empreintes_interdites_vides : elle ferait croire à un contrôle par empreintes qui n'a pas eu lieu).
charger_empreintes_interdites(Fichier, Hs) :-
    (   exists_file(Fichier) -> true
    ;   throw(archivage_refuse(empreintes_interdites_absentes(Fichier))) ),
    read_file_to_string(Fichier, Texte, [encoding(utf8)]),
    split_string(Texte, "\n", " \t\r", Lignes),
    findall(H, ( member(L, Lignes), L \== "", \+ sub_string(L, 0, 1, _, "#"),
                 (   sha256_hex(L, H) -> true
                 ;   throw(archivage_refuse(empreintes_interdites_invalides(Fichier, L))) ) ), Hs0),
    (   Hs0 == [] -> throw(archivage_refuse(empreintes_interdites_vides(Fichier))) ; true ),
    sort(Hs0, Hs).

% ---------------------------------------------------------------------------------------------------------------------
% les refus
% ---------------------------------------------------------------------------------------------------------------------

prolog:message(archivage_refuse(D)) --> { nonvar(D), D =.. [Nom|_] }, [ 'Refus d''archivage [~w] : '-[Nom] ], refus(D).

refus(description_absente(F)) --> [ 'le fichier de description ~w n''existe pas.'-[F] ].
refus(description_syntaxe(F, E)) --> [ 'la description ~w est illisible : ~q.'-[F, E] ].
refus(description_invalide(Msg)) --> [ 'la description est invalide : ~w'-[Msg] ].
refus(racine_absente(R)) --> [ 'la racine source ~w n''est pas un dossier.'-[R] ].
refus(role_exige_absent(R)) -->
    [ 'le rôle exigé « ~w » n''a ni fichier ni déclaration sans_objet(~w, Raison) (docs/ARCHIVAGE_CAMPAGNES.md, § 2).'-[R, R] ].
refus(protocole_sans_consignes) -->
    [ 'le protocole est déclaré sans_objet : le rôle consignes doit alors avoir des fichiers (docs/ARCHIVAGE_CAMPAGNES.md, § 3).'-[] ].
refus(role_contradictoire(R)) --> [ 'le rôle « ~w » a des fichiers et une déclaration sans_objet.'-[R] ].
refus(role_inconnu(R)) --> [ 'le rôle « ~w » n''est pas un des rôles de § 2.'-[R] ].
refus(chemin_cloisonne(C, F)) -->
    [ 'le chemin ~w contient « ~w » : chemin cloisonné, jamais archivé par une session de développement (§ 5).'-[C, F] ].
refus(chemin_invalide(C)) -->
    [ 'le chemin ~w n''est pas un chemin relatif propre (ni « .. », ni composante vide, ni caractère de contrôle).'-[C] ].
refus(chemin_hors_racine(C, R)) --> [ 'le chemin ~w n''est pas sous la racine source ~w.'-[C, R] ].
refus(lien_symbolique(C)) --> [ 'le chemin ~w passe par un lien symbolique : refusé.'-[C] ].
refus(licence_absente(C)) --> [ 'le fichier ~w n''a pas de licence (§ 4).'-[C] ].
refus(licence_tiers_non_verifiee(C)) -->
    [ 'le fichier ~w a la licence tiers_non_verifiee : ni en clair ni en archive ; à déclarer exclu(Chemin, Motif, Recette) (§ 4).'-[C] ].
refus(source_absente(C)) --> [ 'le fichier source ~w est absent (ou n''est pas un fichier).'-[C] ].
refus(sha256_different(C, Declare, Calcule)) -->
    [ 'le SHA-256 déclaré de ~w (~w) n''est pas celui du fichier (~w).'-[C, Declare, Calcule] ].
refus(doublon(Q-C)) --> [ '~w est déclaré plusieurs fois (~w).'-[C, Q] ].
refus(commit_invalide(Ou, C)) --> [ 'le commit ~w (~w) n''a pas 40 chiffres hexadécimaux en minuscules.'-[C, Ou] ].
refus(sortie_non_vide(D)) --> [ 'le dossier de sortie ~w existe et n''est pas vide : une archive n''est jamais réécrite.'-[D] ].
refus(sortie_invalide(D)) --> [ 'le dossier de sortie ~w existe et n''est pas un dossier.'-[D] ].
refus(archive_trop_grosse(A, T)) --> [ 'l''archive ~w pèse ~d octets, plus que la limite de 90 Mo (un fichier seul ne se découpe pas).'-[A, T] ].
refus(auto_verification_echouee(Es)) -->
    [ 'le dossier construit ne passe pas la vérification (rien n''est écrit) :'-[] ], ecarts_msg(Es).
refus(empreintes_interdites_absentes(F)) --> [ 'la liste d''empreintes interdites ~w n''existe pas.'-[F] ].
refus(empreintes_interdites_vides(F)) -->
    [ 'la liste d''empreintes interdites ~w est vide : elle ferait croire à un contrôle par empreintes qui n''a pas eu lieu.'-[F] ].
refus(empreintes_interdites_invalides(F, L)) --> [ 'la liste d''empreintes interdites ~w : ligne mal formée « ~w ».'-[F, L] ].
refus(empreinte_interdite(C, H)) -->
    [ 'le fichier ~w a l''empreinte ~w, qui est celle d''un fichier d''un dossier cloisonné (§ 5).'-[C, H] ].
refus(usage(Msg)) --> [ '~w'-[Msg] ].

ecarts_msg([]) --> [].
ecarts_msg([ecart(C, M)|Es]) --> [ nl, '  [~w] ~w'-[C, M] ], ecarts_msg(Es).
