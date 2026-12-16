/*  La vérification d'un dossier de campagne (docs/ARCHIVAGE_CAMPAGNES.md, § 3 à § 6) : relit CAMPAGNE.json et contrôle les champs,
    les rôles, les licences, le cloisonnement, et chaque empreinte : celles des fichiers en clair, et celles des membres des
    archives tar.xz, après extraction dans un dossier temporaire supprimé ensuite.

        verifier_dossier(+Dossier, +Options, -Ecarts)
            Ecarts : la liste complète (dans l'ordre des contrôles) des ecart(Code, Message) ; vide si le dossier est conforme.
            Options : interdites(Hex) : les empreintes interdites (§ 5), listes triées en minuscules (défaut : aucune ;
            le contrôle par chemin seul est alors celui que déclare le manifeste).

    Les codes d'écart : dossier_absent, manifeste_absent, manifeste_illisible, champ_absent, champ_invalide, identifiant_invalide,
    date_invalide, commit_invalide, role_inconnu, role_exige_absent, role_contradictoire, chemin_invalide, chemin_hors_role,
    chemin_cloisonne, chemin_duplique, licence_absente, licence_tiers_non_verifiee, sha256_invalide, empreinte_interdite,
    forme_invalide, clair_trop_gros, fichier_absent, taille_differente, sha256_different, lien_symbolique, archive_nom_invalide,
    archive_absente, archive_illisible, membre_non_declare, membre_absent, membre_non_regulier, fichier_non_declare,
    exclu_present_dans_archive, protocole_sans_consignes, cloisonnement_scelle_declare, cloisonnement_invalide, verification_non_ok, doublon.

    Aucune exception n'est avalée : une erreur imprévue (disque, processus) sort de verifier_dossier/3.  */
:- module(archives_verification, [verifier_dossier/3]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(pairs)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(archives_commun).

:- thread_local ecart_/2.

ecart(Code, Fmt, Args) :-
    format(string(M), Fmt, Args),
    assertz(ecart_(Code, M)).

verifier_dossier(Dossier, Opts, Ecarts) :-
    retractall(ecart_(_, _)),
    absolute_file_name(Dossier, D),
    option(interdites(Int), Opts, []),
    (   \+ exists_directory(D)
    ->  ecart(dossier_absent, "Le dossier ~w n'existe pas.", [D])
    ;   directory_file_path(D, 'CAMPAGNE.json', M),
        (   \+ exists_file(M)
        ->  ecart(manifeste_absent, "Le manifeste CAMPAGNE.json est absent de ~w.", [D])
        ;   lire_manifeste(M, Dict)
        ->  verifier_manifeste(D, Dict, Int)
        ;   true
        )
    ),
    findall(ecart(C, Msg), ecart_(C, Msg), Ecarts),
    retractall(ecart_(_, _)).

lire_manifeste(Fichier, Dict) :-
    catch(setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]),
                             json_read_dict(S, Dict0, []),
                             close(S)),
          E, ( message_to_codes_(E, Txt),
               ecart(manifeste_illisible, "CAMPAGNE.json n'est pas un JSON lisible : ~w", [Txt]), fail )),
    (   is_dict(Dict0) -> Dict = Dict0
    ;   ecart(manifeste_illisible, "CAMPAGNE.json n'est pas un objet JSON.", []), fail ).

message_to_codes_(E, Txt) :- format(string(Txt), "~q", [E]).

verifier_manifeste(D, M, Int) :-
    verifier_identite(M),
    verifier_protocole(M, ProtocolePresent),
    verifier_moteur(M, MoteurPresent),
    verifier_ressources(M, NRessources),
    verifier_fichiers(D, M, Int, Fs),
    verifier_exclus(M, Int, Fs),
    verifier_sans_objet(M, SansObjet),
    verifier_roles(Fs, ProtocolePresent, MoteurPresent, NRessources, SansObjet),
    verifier_cloisonnement(M),
    verifier_verification(M),
    verifier_non_declares(D, Fs).

% ---------------------------------------------------------------------------------------------------------------------
% accès aux champs
% ---------------------------------------------------------------------------------------------------------------------

% exiger(+Dict, +Cle, +Type, +Contexte, -Valeur) : échoue, après avoir noté l'écart, si le champ manque ou n'a pas le type
exiger(D, K, T, Ctx, V) :-
    (   is_dict(D), get_dict(K, D, V0)
    ->  (   type_ok(T, V0) -> V = V0
        ;   ecart(champ_invalide, "~w : le champ « ~w » n'est pas de type ~w.", [Ctx, K, T]), fail )
    ;   ecart(champ_absent, "~w : le champ « ~w » est absent.", [Ctx, K]), fail ).

type_ok(texte, V) :- string(V), V \== "".
type_ok(booleen, V) :- memberchk(V, [true, false]).
type_ok(liste, V) :- is_list(V).
type_ok(objet, V) :- is_dict(V).
type_ok(entier, V) :- integer(V), V >= 0.

% ---------------------------------------------------------------------------------------------------------------------
% identité, protocole, moteur, ressources
% ---------------------------------------------------------------------------------------------------------------------

verifier_identite(M) :-
    (   exiger(M, identifiant, texte, manifeste, Id)
    ->  (   identifiant_valide(Id) -> true
        ;   ecart(identifiant_invalide, "L'identifiant « ~w » n'est pas valide (lettres, chiffres, _ - .).", [Id]) )
    ;   true ),
    (   exiger(M, date, texte, manifeste, Dt)
    ->  (   date_valide(Dt) -> true ; ecart(date_invalide, "La date « ~w » n'est pas une date AAAA-MM-JJ.", [Dt]) )
    ;   true ),
    (   exiger(M, objet, texte, manifeste, _) -> true ; true ).

% protocole : un objet {chemin, commit}, ou null (le protocole est alors déclaré sans_objet)
verifier_protocole(M, Present) :-
    (   is_dict(M), get_dict(protocole, M, null) -> Present = false
    ;   exiger(M, protocole, objet, manifeste, P)
    ->  Present = true,
        (   exiger(P, chemin, texte, protocole, _) -> true ; true ),
        (   exiger(P, commit, texte, protocole, C)
        ->  (   commit_valide(C) -> true
            ;   ecart(commit_invalide, "protocole : le commit « ~w » n'a pas 40 chiffres hexadécimaux.", [C]) )
        ;   true )
    ;   Present = false ).

% moteur : null (le rôle est alors déclaré sans_objet) ou {commit, variables, [branche]}
verifier_moteur(M, Present) :-
    (   is_dict(M), get_dict(moteur, M, V)
    ->  (   V == null -> Present = false
        ;   is_dict(V)
        ->  Present = true,
            (   exiger(V, commit, texte, moteur, C)
            ->  (   commit_valide(C) -> true
                ;   ecart(commit_invalide, "moteur : le commit « ~w » n'a pas 40 chiffres hexadécimaux.", [C]) )
            ;   true ),
            (   exiger(V, variables, objet, moteur, Vs)
            ->  forall(( get_dict(K, Vs, X), \+ string(X) ),
                       ecart(champ_invalide, "moteur : la variable « ~w » n'est pas une chaîne.", [K]))
            ;   true ),
            (   get_dict(branche, V, B), \+ string(B)
            ->  ecart(champ_invalide, "moteur : la branche n'est pas une chaîne.", [])
            ;   true )
        ;   ecart(champ_invalide, "manifeste : le champ « moteur » n'est ni null ni un objet.", []), Present = false
        )
    ;   ecart(champ_absent, "manifeste : le champ « moteur » est absent.", []), Present = false ).

verifier_ressources(M, N) :-
    (   exiger(M, ressources, liste, manifeste, Rs)
    ->  length(Rs, N),
        forall(nth1(I, Rs, R), verifier_ressource(I, R))
    ;   N = 0 ).

verifier_ressource(I, R) :-
    format(string(Ctx), "ressources[~d]", [I]),
    (   is_dict(R) -> true
    ;   ecart(champ_invalide, "~w n'est pas un objet.", [Ctx]), fail ),
    forall(member(K, [nom, version, empreinte]), ( exiger(R, K, texte, Ctx, _) -> true ; true )),
    (   exiger(R, licence, texte, Ctx, L) -> true ; L = '' ),
    (   exiger(R, archivee, booleen, Ctx, A)
    ->  (   A == false -> ( exiger(R, recette, texte, Ctx, _) -> true ; true )
        ;   licence_est_tiers_non_verifiee(L)
        ->  ecart(licence_tiers_non_verifiee, "~w est archivée avec la licence tiers_non_verifiee.", [Ctx])
        ;   true )
    ;   true ).

% ---------------------------------------------------------------------------------------------------------------------
% les fichiers
% ---------------------------------------------------------------------------------------------------------------------

% verifier_fichiers(+D, +M, +Int, -Fs) : Fs = les entrées lisibles, f(Chemin, Role, Taille, Sha, Licence, Forme)
verifier_fichiers(D, M, Int, Fs) :-
    (   exiger(M, fichiers, liste, manifeste, Es)
    ->  findall(F, ( nth1(I, Es, E), entree_fichier(I, E, F) ), Fs),
        controles_fichiers(D, Fs, Int)
    ;   Fs = [] ).

% entree_fichier(+I, +E, -f(Chemin, Role, Taille, Sha, Licence, Forme)) : échoue si un champ manque (écart noté)
entree_fichier(I, E, f(C, R, T, Sha, L, Fo)) :-
    format(string(Ctx), "fichiers[~d]", [I]),
    (   is_dict(E) -> true ; ecart(champ_invalide, "~w n'est pas un objet.", [Ctx]), fail ),
    (   exiger(E, chemin, texte, Ctx, C) -> true ; fail ),
    format(string(Ctx2), "fichier ~w", [C]),
    (   exiger(E, role, texte, Ctx2, R) -> true ; R = "" ),
    (   exiger(E, taille, entier, Ctx2, T) -> true ; T = -1 ),
    (   exiger(E, sha256, texte, Ctx2, Sha) -> true ; Sha = "" ),
    (   get_dict(licence, E, L0), string(L0), L0 \== ""
    ->  L = L0
    ;   ecart(licence_absente, "Le fichier ~w n'a pas de licence.", [C]), L = "" ),
    (   exiger(E, forme, texte, Ctx2, Fo) -> true ; Fo = "" ),
    ( R \== "", T >= 0, Sha \== "", Fo \== "" -> true ; fail ).

controles_fichiers(D, Fs, Int) :-
    forall(member(F, Fs), controle_statique(F, Int)),
    % les chemins doivent être distincts
    findall(C, member(f(C, _, _, _, _, _), Fs), Cs),
    msort(Cs, Tri),
    forall(( append(_, [X, Y|_], Tri), X == Y ), ecart(chemin_duplique, "Le chemin ~w est déclaré plusieurs fois.", [X])),
    % clair
    forall(( member(f(C, _, T, Sha, _, "clair"), Fs), controle_sur(C, Sha) ),
           verifier_clair(D, C, T, Sha)),
    % archives
    findall(Nom-f(C, T, Sha), ( member(f(C, _, T, Sha, _, Fo), Fs), forme_archive(Fo, Nom), controle_sur(C, Sha) ), Ps0),
    msort(Ps0, Ps), group_pairs_by_key(Ps, Groupes),
    % verifier_archive échoue après avoir noté son écart : les autres archives se vérifient quand même
    forall(member(Nom-Entrees, Groupes), ( verifier_archive(D, Nom, Entrees) -> true ; true )).

forme_archive(Fo, Nom) :- sub_string(Fo, 0, _, _, "archive:"), sub_string(Fo, 8, _, 0, Nom).

% controle_sur(+Chemin, +Sha) : le chemin et l'empreinte sont assez sains pour lire le fichier
controle_sur(C, Sha) :- chemin_relatif_sur(C), sha256_hex(Sha, _), \+ chemin_cloisonne(C, _).

controle_statique(f(C, R, T, Sha, L, Fo), Int) :-
    roles_exiges(Roles),
    (   atom_string(RA, R), memberchk(RA, Roles) -> true
    ;   ecart(role_inconnu, "Le fichier ~w a un rôle inconnu : ~w.", [C, R]) ),
    (   chemin_relatif_sur(C) -> true
    ;   ecart(chemin_invalide, "Le chemin ~w n'est pas un chemin relatif propre.", [C]) ),
    (   string_concat(R, "/", Pre), sub_string(C, 0, _, _, Pre) -> true
    ;   ecart(chemin_hors_role, "Le chemin ~w n'est pas sous le dossier de son rôle (~w/).", [C, R]) ),
    (   chemin_cloisonne(C, Fr)
    ->  ecart(chemin_cloisonne, "Le chemin ~w contient « ~w » : cloisonné (§ 5).", [C, Fr])
    ;   true ),
    (   L \== "", licence_est_tiers_non_verifiee(L)
    ->  ecart(licence_tiers_non_verifiee, "Le fichier ~w a la licence tiers_non_verifiee, en clair ou en archive.", [C])
    ;   true ),
    (   sha256_hex(Sha, H)
    ->  (   memberchk(H, Int) -> ecart(empreinte_interdite, "Le fichier ~w a une empreinte interdite (~w).", [C, H]) ; true )
    ;   ecart(sha256_invalide, "Le SHA-256 déclaré de ~w n'est pas 64 chiffres hexadécimaux.", [C]) ),
    (   Fo == "clair"
    ->  (   seuil_clair(Seuil), T > Seuil
        ->  ecart(clair_trop_gros, "Le fichier ~w pèse ~d octets : plus de ~d, il ne va pas en clair.", [C, T, Seuil])
        ;   true )
    ;   forme_archive(Fo, _) -> true
    ;   ecart(forme_invalide, "La forme « ~w » de ~w n'est ni clair ni archive:<fichier>.", [Fo, C]) ).

verifier_clair(D, C, T, Sha) :-
    sha256_hex(Sha, H),
    (   \+ chemin_sans_lien(D, C)
    ->  ecart(lien_symbolique, "Le chemin ~w passe par un lien symbolique.", [C])
    ;   directory_file_path(D, C, F),
        (   exists_file(F) -> controle_octets(F, C, T, H)
        ;   ecart(fichier_absent, "Le fichier en clair ~w est absent.", [C]) ) ).

controle_octets(F, Nom, T, H) :-
    size_file(F, T1),
    (   T1 =:= T -> true
    ;   ecart(taille_differente, "~w : taille ~d, déclarée ~d.", [Nom, T1, T]) ),
    sha256_fichier(F, H1),
    (   H1 == H -> true
    ;   ecart(sha256_different, "~w : SHA-256 ~w, déclaré ~w.", [Nom, H1, H]) ).

% ---------------------------------------------------------------------------------------------------------------------
% les archives
% ---------------------------------------------------------------------------------------------------------------------

verifier_archive(D, Nom, Entrees) :-
    length(Entrees, NE),
    (   archive_nom_valide(Nom) -> true
    ;   ecart(archive_nom_invalide, "Le nom d'archive « ~w » n'est pas un nom de fichier .tar.xz sûr.", [Nom]), fail ),
    directory_file_path(D, Nom, A),
    (   read_link(A, _, _)
    ->  ecart(lien_symbolique, "L'archive ~w est un lien symbolique.", [Nom]), fail
    ;   exists_file(A) -> true
    ;   ecart(archive_absente, "L'archive ~w est absente (~d fichier(s) en dépendent).", [Nom, NE]), fail ),
    (   catch(( sortie_de(tar, ['-tvJf', A], TV), sortie_de(tar, ['-tJf', A], TN) ), error(echec_processus(_, _, Msg), _),
              ( ecart(archive_illisible, "L'archive ~w est illisible : ~w", [Nom, Msg]), fail ))
    ->  true
    ;   fail ),
    split_string(TV, "\n", "", LV0), exclude(==(""), LV0, LV),
    split_string(TN, "\n", "", LN0), exclude(==(""), LN0, Membres),
    (   forall(member(L, LV), sub_string(L, 0, 1, _, "-")) -> Reguliers = true
    ;   Reguliers = false,
        ecart(membre_non_regulier, "L'archive ~w contient des membres qui ne sont pas des fichiers ordinaires.", [Nom]) ),
    findall(C, member(f(C, _, _), Entrees), Declares),
    forall(( member(Mb, Membres), \+ memberchk(Mb, Declares) ),
           ecart(membre_non_declare, "L'archive ~w contient ~w, que le manifeste ne déclare pas.", [Nom, Mb])),
    forall(( member(C, Declares), \+ memberchk(C, Membres) ),
           ecart(membre_absent, "L'archive ~w ne contient pas ~w.", [Nom, C])),
    (   Reguliers == true
    ->  setup_call_cleanup(
            ( tmp_file(archive_verification, Tmp), make_directory(Tmp) ),
            controle_membres(A, Nom, Tmp, Entrees, Membres),
            delete_directory_and_contents(Tmp) )
    ;   true ).

controle_membres(A, Nom, Tmp, Entrees, Membres) :-
    (   catch(executer(tar, ['-xJf', A, '-C', Tmp, '--no-same-owner', '--no-same-permissions']),
              error(echec_processus(_, _, Msg), _),
              ( ecart(archive_illisible, "L'archive ~w ne s'extrait pas : ~w", [Nom, Msg]), fail ))
    ->  forall(( member(f(C, T, Sha), Entrees), memberchk(C, Membres) ),
               (   sha256_hex(Sha, H),
                   directory_file_path(Tmp, C, F),
                   (   exists_file(F) -> format(string(Etiq), "~w (dans ~w)", [C, Nom]), controle_octets(F, Etiq, T, H)
                   ;   ecart(membre_absent, "~w n'est pas extrait de ~w.", [C, Nom]) ) ))
    ;   true ).

archive_nom_valide(Nom) :-
    chemin_relatif_sur(Nom),
    \+ sub_string(Nom, _, _, _, "/"),
    sub_string(Nom, _, _, 0, ".tar.xz"),
    \+ chemin_cloisonne(Nom, _).

% ---------------------------------------------------------------------------------------------------------------------
% les fichiers présents mais non déclarés
% ---------------------------------------------------------------------------------------------------------------------

verifier_non_declares(D, Fs) :-
    findall(X, ( X = "CAMPAGNE.json"
               ; member(f(X, _, _, _, _, "clair"), Fs)
               ; member(f(_, _, _, _, _, Fo), Fs), forme_archive(Fo, X) ), Autorises),
    parcourir(D, "", Presents),
    forall(member(Pr, Presents),
           (   Pr = lien(Rel) -> ecart(lien_symbolique, "Le dossier contient un lien symbolique : ~w.", [Rel])
           ;   Pr = fichier(Rel), \+ memberchk(Rel, Autorises)
           ->  ecart(fichier_non_declare, "Le fichier ~w est dans le dossier, mais le manifeste ne le déclare pas.", [Rel])
           ;   true )).

parcourir(D, Prefixe, Entrees) :-
    (   Prefixe == "" -> Dir = D ; directory_file_path(D, Prefixe, Dir) ),
    directory_files(Dir, Noms0),
    exclude([N]>>memberchk(N, ['.', '..']), Noms0, Noms1), msort(Noms1, Noms),
    findall(E, ( member(N, Noms),
                 (   Prefixe == "" -> Rel0 = N ; format(string(Rel0), "~w/~w", [Prefixe, N]) ),
                 atom_string(Rel0, Rel),
                 directory_file_path(Dir, N, Chemin),
                 (   read_link(Chemin, _, _) -> E = [lien(Rel)]
                 ;   exists_directory(Chemin) -> parcourir(D, Rel, E)
                 ;   E = [fichier(Rel)] ) ), Ess),
    append(Ess, Entrees).

% ---------------------------------------------------------------------------------------------------------------------
% les exclus, les rôles, le cloisonnement, la vérification
% ---------------------------------------------------------------------------------------------------------------------

verifier_exclus(M, Int, Fs) :-
    (   exiger(M, exclus, liste, manifeste, Es)
    ->  forall(nth1(I, Es, E), verifier_exclu(I, E, Int)),
        % un exclu ne doit pas se retrouver, sous un autre nom, parmi les fichiers
        findall(H, ( member(E, Es), is_dict(E), get_dict(sha256, E, S), sha256_hex(S, H) ), HsEx),
        findall(C-H, ( member(f(C, _, _, S, _, _), Fs), sha256_hex(S, H) ), CsHs),
        forall(( member(C-H, CsHs), memberchk(H, HsEx) ),
               ecart(exclu_present_dans_archive, "Le fichier ~w a l'empreinte d'un fichier exclu (~w).", [C, H]))
    ;   true ).

verifier_exclu(I, E, Int) :-
    format(string(Ctx), "exclus[~d]", [I]),
    (   is_dict(E) -> true ; ecart(champ_invalide, "~w n'est pas un objet.", [Ctx]), fail ),
    (   exiger(E, chemin, texte, Ctx, C)
    ->  (   chemin_cloisonne(C, Fr)
        ->  ecart(chemin_cloisonne, "Le chemin d'origine ~w d'un exclu contient « ~w » : cloisonné (§ 5).", [C, Fr])
        ;   true )
    ;   true ),
    (   exiger(E, sha256, texte, Ctx, S)
    ->  (   sha256_hex(S, H)
        ->  (   memberchk(H, Int) -> ecart(empreinte_interdite, "L'exclu ~w a une empreinte interdite (~w).", [Ctx, H]) ; true )
        ;   ecart(sha256_invalide, "~w : le SHA-256 n'est pas 64 chiffres hexadécimaux.", [Ctx]) )
    ;   true ),
    (   exiger(E, motif, texte, Ctx, _) -> true ; true ),
    (   exiger(E, recette, texte, Ctx, _) -> true ; true ).

verifier_sans_objet(M, Roles) :-
    (   exiger(M, sans_objet, liste, manifeste, Es)
    ->  findall(R, ( nth1(I, Es, E), verifier_sans_objet_un(I, E, R) ), Roles0),
        msort(Roles0, Tri),
        forall(( append(_, [X, Y|_], Tri), X == Y ), ecart(doublon, "Le rôle ~w est déclaré sans_objet plusieurs fois.", [X])),
        sort(Roles0, Roles)
    ;   Roles = [] ).

verifier_sans_objet_un(I, E, RA) :-
    format(string(Ctx), "sans_objet[~d]", [I]),
    (   is_dict(E) -> true ; ecart(champ_invalide, "~w n'est pas un objet.", [Ctx]), fail ),
    (   exiger(E, raison, texte, Ctx, _) -> true ; true ),
    exiger(E, role, texte, Ctx, R),
    atom_string(RA, R),
    roles_exiges(Roles),
    (   memberchk(RA, [protocole|Roles]) -> true
    ;   ecart(role_inconnu, "~w : le rôle « ~w » est inconnu.", [Ctx, R]), fail ).

verifier_roles(Fs, ProtocolePresent, MoteurPresent, NRessources, SansObjet) :-
    roles_exiges(Roles),
    % le protocole est exigé : un objet, ou null avec sans_objet(protocole) et des fichiers consignes (§ 3)
    (   ProtocolePresent == true
    ->  (   memberchk(protocole, SansObjet)
        ->  ecart(role_contradictoire, "Le protocole est fourni et déclaré sans_objet.", [])
        ;   true )
    ;   memberchk(protocole, SansObjet)
    ->  (   member(f(_, "consignes", _, _, _, _), Fs) -> true
        ;   ecart(protocole_sans_consignes, "Le protocole est sans_objet : le rôle consignes doit avoir des fichiers (§ 3).", []) )
    ;   ecart(role_exige_absent, "Le protocole est absent et n'est pas déclaré sans_objet (§ 3).", []) ),
    forall(member(R, Roles),
           (   (   member(f(_, RS, _, _, _, _), Fs), atom_string(R, RS) -> Avec = true
               ;   R == moteur, MoteurPresent == true -> Avec = true
               ;   R == ressources, NRessources > 0 -> Avec = true
               ;   Avec = false ),
               (   memberchk(R, SansObjet) -> Sans = true ; Sans = false ),
               (   Avec == true, Sans == true
               ->  ecart(role_contradictoire, "Le rôle ~w a du contenu et une déclaration sans_objet.", [R])
               ;   Avec == false, Sans == false
               ->  ecart(role_exige_absent, "Le rôle exigé ~w n'a ni contenu ni déclaration sans_objet (§ 2).", [R])
               ;   true ) )).

verifier_cloisonnement(M) :-
    (   exiger(M, cloisonnement, objet, manifeste, C)
    ->  (   get_dict(scelle, C, false) -> true
        ;   ecart(cloisonnement_scelle_declare,
                  "cloisonnement.scelle n'est pas false : une session de développement n'archive pas un jeu scellé (§ 5).", []) ),
        (   get_dict(lu, C, []) -> true
        ;   ecart(cloisonnement_invalide, "cloisonnement.lu n'est pas la liste vide.", []) ),
        (   get_dict(controle, C, Ct), memberchk(Ct, ["chemin", "chemin+empreintes"]) -> true
        ;   ecart(cloisonnement_invalide,
                  "cloisonnement.controle doit déclarer le contrôle fait : « chemin » ou « chemin+empreintes » (§ 5).", []) )
    ;   true ).

verifier_verification(M) :-
    (   exiger(M, verification, objet, manifeste, V)
    ->  (   exiger(V, date, texte, verification, Dt)
        ->  (   date_valide(Dt) -> true
            ;   ecart(date_invalide, "verification.date « ~w » n'est pas une date AAAA-MM-JJ.", [Dt]) )
        ;   true ),
        (   exiger(V, resultat, texte, verification, R)
        ->  (   R == "ok" -> true
            ;   ecart(verification_non_ok, "verification.resultat est « ~w », pas « ok ».", [R]) )
        ;   true )
    ;   true ).
