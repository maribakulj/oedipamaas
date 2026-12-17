/*  La construction du dossier d'archive d'une campagne (docs/ARCHIVAGE_CAMPAGNES.md, § 2 à § 6). Le script est
    outils/archives/archiver_campagne.pl ; ce module en porte la logique, sans rien lancer.

        archiver_campagne(+Description, +Racine, +Sortie, +Options)

    Description : un fichier de termes Prolog (un terme par clause, terminé par un point ; des listes de termes sont admises et
    aplaties). Les termes :

        identifiant(Id)                  l'identifiant (lettres, chiffres, _ - . ; pas de point initial) ; une fois
        date(AAAA-MM-JJ)                 la date de la campagne ; une fois
        objet(Texte)                     l'objet de la campagne ; une fois
        protocole(Chemin, Commit)        le protocole : chemin dans le dépôt, commit (40 chiffres hexadécimaux) ; une fois, ou
                                         sans_objet(protocole, Raison) pour une campagne antérieure au 16/12 sans protocole écrit
                                         (le rôle consignes doit alors avoir des fichiers, § 3)
        moteur(Commit, Variables)        le commit du moteur (40 chiffres hexadécimaux) et les variables d'environnement qui
        moteur(Commit, Variables, Branche)   changent la sortie, en liste Nom=Valeur ; au plus une fois (rôle moteur)
        ressource(Nom, Version, Empreinte, Licence, Archivee)
                                         une ressource (§ 3) ; Archivee : true, ou false(Recette) (la recette de régénération)
        fichier(Chemin, Role, Licence)   un fichier source : Chemin relatif à Racine, ou absolu sous Racine
        fichier(Chemin, Role, Licence, Options)   Options : [sha256(Hex)], le SHA-256 déclaré, contrôlé à la lecture
        sans_objet(Role, Raison)         le rôle n'a pas d'objet dans cette campagne (§ 2), avec sa raison
        exclu(Chemin, Motif, Recette)    un fichier source qui ne part pas (§ 4) : son empreinte, son motif et la recette pour
        exclu(Chemin, Motif, Recette, Options)   le retrouver vont dans le manifeste ; Options comme pour fichier/4
        date_archivage(AAAA-MM-JJ)       la date de la vérification inscrite au manifeste (défaut : la date de la campagne ;
                                         jamais l'heure courante, pour que deux exécutions donnent les mêmes octets)

    Rôles : population, echantillon, consignes, annotations, adjudications, resultats_bruts, mesures, scripts, ressources, moteur.
    Chaque rôle a des fichiers ou un sans_objet ; moteur est tenu par moteur/2 (ou /3), ressources par ressource/5.

    Racine : le dossier des sources. Sortie : le dossier à créer (absent, ou présent et vide), par exemple campagnes/<identifiant> d'un
    worktree de la branche de données ; ses parents manquants sont créés. Le dossier se construit à côté sous un nom temporaire et se
    renomme à la fin : un refus ne laisse rien d'écrit.

    Le résultat :
        Sortie/CAMPAGNE.json             le manifeste (§ 3), JSON trié par clés, listes triées par chemin
        Sortie/<role>/<chemin>           un fichier de 2 Mo au plus, en clair
        Sortie/<role>.tar.xz             les fichiers de plus de 2 Mo du rôle, en tar.xz déterministe (tar --sort=name --mtime=@0
                                         --owner=0 --group=0 --numeric-owner, xz -9 -T1) ; découpés en <role>-01.tar.xz, -02, ... quand
                                         leur taille dépasse 90 Mo (les membres sont placés dans l'ordre des chemins) ; les membres
                                         s'appellent <role>/<chemin>, comme les fichiers en clair
    Le manifeste porte, en plus des champs de § 3, « sans_objet » (liste {role, raison}) ; « cloisonnement » porte « controle »
    (« chemin », ou « chemin+empreintes » avec la liste d'empreintes interdites).

    Options : interdites(Hex) : la liste d'empreintes interdites (§ 5), déjà chargée ; max_archive(Octets) : la taille de découpe
    des archives (défaut 90 Mo ; réservé aux tests, la ligne de commande ne l'offre pas).

    Les refus (exception archivage_refuse(Detail), message en français par print_message) : role_exige_absent, role_contradictoire,
    role_inconnu, protocole_sans_consignes, chemin_cloisonne, chemin_invalide, chemin_hors_racine, lien_symbolique, licence_absente,
    licence_tiers_non_verifiee, source_absente, sha256_different, doublon, commit_invalide, empreinte_interdite, sortie_non_vide,
    sortie_invalide, racine_absente, archive_trop_grosse, description_*, auto_verification_echouee. Le dossier construit est
    vérifié (archives_verification) avant d'être renommé.  */
:- module(archives_construction, [archiver_campagne/4]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(archives_commun).
:- use_module(archives_verification).

refuser(D) :- throw(archivage_refuse(D)).

% ---------------------------------------------------------------------------------------------------------------------
% le fichier de description
% ---------------------------------------------------------------------------------------------------------------------

lire_description(F, Ts) :-
    (   exists_file(F) -> true ; refuser(description_absente(F)) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S, F, Ts0), close(S)),
    aplatir(Ts0, Ts).

lire_termes(S, F, Ts) :-
    catch(read_term(S, T, [double_quotes(string), syntax_errors(error)]), E, refuser(description_syntaxe(F, E))),
    (   T == end_of_file -> Ts = []
    ;   Ts = [T|Ts1], lire_termes(S, F, Ts1) ).

aplatir([], []).
aplatir([T|Ts], Fs) :-
    (   is_list(T) -> aplatir(T, F1) ; F1 = [T] ),
    aplatir(Ts, F2), append(F1, F2, Fs).

invalide(Fmt, Args) :- format(string(M), Fmt, Args), refuser(description_invalide(M)).

% description(+Termes, -D) : D = desc(Id, Date, Objet, Proto, Moteur, Ressources, Fichiers, SansObjet, Exclus, DateArch)
analyser(Ts, desc(Id, Date, Objet, Proto, Moteur, Ressources, Fichiers, SansObjet, Exclus, DateArch)) :-
    forall(member(T, Ts), ( ground(T) -> true ; invalide("le terme ~q n'est pas clos.", [T]) )),
    forall(member(T, Ts), ( terme_connu(T) -> true ; invalide("terme inconnu ou mal formé : ~q.", [T]) )),
    un(Ts, identifiant(Id0)), un(Ts, date(Date0)), un(Ts, objet(Objet0)),
    au_plus_un(Ts, protocole(_, _), Ps),
    au_plus_un(Ts, moteur_terme, Ms), au_plus_un(Ts, date_archivage(_), DAs),
    normaliser_texte(Id0, Id), normaliser_texte(Date0, Date), normaliser_texte(Objet0, Objet),
    (   identifiant_valide(Id) -> true ; invalide("identifiant « ~w » invalide (lettres, chiffres, _ - .).", [Id]) ),
    (   date_valide(Date) -> true ; invalide("la date « ~w » n'est pas AAAA-MM-JJ.", [Date]) ),
    (   Objet \== "" -> true ; invalide("l'objet est vide.", []) ),
    (   Ps = [protocole(Pc0, Pk0)]
    ->  normaliser_texte(Pc0, Pc), normaliser_texte(Pk0, Pk),
        (   Pc \== "" -> true ; invalide("le chemin du protocole est vide.", []) ),
        (   commit_valide(Pk) -> true ; refuser(commit_invalide(protocole, Pk)) ),
        Proto = [Pc, Pk]
    ;   Proto = aucun ),
    (   Ms = [] -> Moteur = aucun
    ;   Ms = [M], moteur_normalise(M, Moteur) ),
    (   DAs = [date_archivage(DA0)]
    ->  normaliser_texte(DA0, DateArch),
        (   date_valide(DateArch) -> true ; invalide("date_archivage « ~w » n'est pas AAAA-MM-JJ.", [DateArch]) )
    ;   DateArch = Date ),
    findall(R, ( member(ressource(N, V, E, L, A), Ts), ressource_normalisee(N, V, E, L, A, R) ), Ressources),
    findall(F, ( member(T, Ts), fichier_terme(T, F) ), Fichiers),
    findall(S, ( member(sans_objet(R1, Ra), Ts), sans_objet_normalise(R1, Ra, S) ), SansObjet),
    findall(X, ( member(T, Ts), exclu_terme(T, X) ), Exclus).

terme_connu(identifiant(_)).
terme_connu(date(_)).
terme_connu(objet(_)).
terme_connu(protocole(_, _)).
terme_connu(moteur(_, _)).
terme_connu(moteur(_, _, _)).
terme_connu(ressource(_, _, _, _, _)).
terme_connu(fichier(_, _)).
terme_connu(fichier(_, _, _)).
terme_connu(fichier(_, _, _, _)).
terme_connu(sans_objet(_, _)).
terme_connu(exclu(_, _, _)).
terme_connu(exclu(_, _, _, _)).
terme_connu(date_archivage(_)).

un(Ts, Modele) :-
    functor(Modele, N, A),
    findall(T, ( member(T, Ts), functor(T, N, A) ), L),
    (   L = [Modele0] -> Modele = Modele0
    ;   L == [] -> invalide("le terme ~w/~d manque.", [N, A])
    ;   invalide("le terme ~w/~d est donné plusieurs fois.", [N, A]) ).

au_plus_un(Ts, moteur_terme, Ms) :- !,
    findall(T, ( member(T, Ts), ( T = moteur(_, _) ; T = moteur(_, _, _) ) ), Ms),
    length(Ms, N), ( N =< 1 -> true ; invalide("le terme moteur est donné plusieurs fois.", []) ).
au_plus_un(Ts, Modele, L) :-
    functor(Modele, N, A),
    findall(T, ( member(T, Ts), functor(T, N, A) ), L),
    length(L, K), ( K =< 1 -> true ; invalide("le terme ~w/~d est donné plusieurs fois.", [N, A]) ).

moteur_normalise(moteur(C, Vs), M) :- !, moteur_normalise(moteur(C, Vs, ""), M).
moteur_normalise(moteur(C0, Vs, B0), moteur(C, Vars, Branche)) :-
    normaliser_texte(C0, C),
    (   commit_valide(C) -> true ; refuser(commit_invalide(moteur, C)) ),
    (   is_list(Vs) -> true ; invalide("les variables du moteur ne sont pas une liste Nom=Valeur.", []) ),
    findall(K-V, ( member(X, Vs), ( X = (K0 = V0) -> true ; invalide("variable du moteur mal formée : ~q.", [X]) ),
                   format(string(K), "~w", [K0]), format(string(V), "~w", [V0]) ), Vars),
    pairs_keys(Vars, Ks), sort(Ks, KsU), length(Ks, N1), length(KsU, N2),
    (   N1 =:= N2 -> true ; invalide("une variable du moteur est donnée plusieurs fois.", []) ),
    normaliser_texte(B0, Branche).

ressource_normalisee(N0, V0, E0, L0, A0, ressource(N, V, E, L, A)) :-
    maplist(normaliser_texte, [N0, V0, E0, L0], [N, V, E, L]),
    forall(member(X-Q, [nom-N, version-V, empreinte-E, licence-L]),
           ( Q \== "" -> true ; invalide("ressource ~w : le champ ~w est vide.", [N, X]) )),
    (   A0 == true -> A = true
    ;   A0 = false(R0) -> normaliser_texte(R0, R),
        (   R \== "" -> A = false(R) ; invalide("ressource ~w : la recette de régénération est vide.", [N]) )
    ;   invalide("ressource ~w : Archivee vaut true ou false(Recette), pas ~q.", [N, A0]) ),
    (   A == true, licence_est_tiers_non_verifiee(L) -> refuser(licence_tiers_non_verifiee(N)) ; true ).

fichier_terme(fichier(C, R), fic(C, R, '', none)).
fichier_terme(fichier(C, R, L), fic(C, R, L, none)).
fichier_terme(fichier(C, R, L, Os), fic(C, R, L, Sha)) :- options_sha(Os, Sha).

exclu_terme(exclu(C, M, R), exc(C, M, R, none)).
exclu_terme(exclu(C, M, R, Os), exc(C, M, R, Sha)) :- options_sha(Os, Sha).

options_sha(Os, Sha) :-
    (   is_list(Os) -> true ; invalide("les options ~q ne sont pas une liste.", [Os]) ),
    (   Os = [] -> Sha = none
    ;   Os = [sha256(H0)] -> normaliser_texte(H0, H1),
        (   sha256_hex(H1, H) -> Sha = H ; invalide("sha256(~w) n'est pas 64 chiffres hexadécimaux.", [H1]) )
    ;   invalide("options inconnues : ~q (seul sha256(Hex) existe).", [Os]) ).

sans_objet_normalise(R0, Ra0, sans_objet(R, Ra)) :-
    normaliser_texte(R0, RS), atom_string(R, RS),
    normaliser_texte(Ra0, Ra),
    (   Ra \== "" -> true ; invalide("sans_objet(~w, Raison) : la raison est vide.", [R]) ),
    roles_exiges(Roles),
    (   memberchk(R, [protocole|Roles]) -> true ; refuser(role_inconnu(R)) ).

% ---------------------------------------------------------------------------------------------------------------------
% les contrôles statiques (aucun fichier n'est lu)
% ---------------------------------------------------------------------------------------------------------------------

% chemin_rel(+Racine, +Chemin, -Rel) : le chemin relatif sous Racine ; refus cloisonné, hors racine, invalide
chemin_rel(Racine, Chemin0, Rel) :-
    normaliser_texte(Chemin0, S),
    (   chemin_cloisonne(S, F) -> refuser(chemin_cloisonne(S, F)) ; true ),
    (   sub_string(S, 0, 1, _, "/")
    ->  string_concat(Racine, "/", Pre),
        (   string_concat(Pre, Rel, S) -> true ; refuser(chemin_hors_racine(S, Racine)) )
    ;   Rel = S ),
    (   chemin_relatif_sur(Rel) -> true ; refuser(chemin_invalide(S)) ),
    string_concat(Racine, "/", Pre2), string_concat(Pre2, Rel, Absolu),
    (   chemin_cloisonne(Absolu, F2) -> refuser(chemin_cloisonne(Absolu, F2)) ; true ).

% licence_texte(+Licence, -Texte) : la chaîne, ou "" quand la licence est absente
licence_texte(L0, L) :-
    (   ( atom(L0) ; string(L0) ) -> text_to_string(L0, S0), normalize_space(string(S), S0)
    ;   invalide("la licence ~q n'est pas un texte.", [L0]) ),
    (   string_lower(S, Bas), memberchk(Bas, ["", "aucune", "none"]) -> L = "" ; L = S ).

% valider_fichier(+Racine, +Int, +Entree, -f(Role, Rel, Dest, Licence, Sha))
valider_fichier(Racine, fic(C, R0, L0, Sha), f(R, Rel, Dest, L, Sha)) :-
    normaliser_texte(R0, RS), atom_string(R, RS),
    roles_exiges(Roles),
    (   memberchk(R, Roles) -> true ; refuser(role_inconnu(R)) ),
    chemin_rel(Racine, C, Rel),
    format(string(Dest), "~w/~w", [R, Rel]),
    licence_texte(L0, L),
    (   L == "" -> refuser(licence_absente(Rel)) ; true ),
    (   licence_est_tiers_non_verifiee(L) -> refuser(licence_tiers_non_verifiee(Rel)) ; true ).

valider_exclu(Racine, exc(C, M0, R0, Sha), x(Rel, M, R, Sha)) :-
    chemin_rel(Racine, C, Rel),
    normaliser_texte(M0, M), normaliser_texte(R0, R),
    (   M \== "" -> true ; invalide("exclu(~w, ...) : le motif est vide.", [Rel]) ),
    (   R \== "" -> true ; invalide("exclu(~w, ...) : la recette est vide.", [Rel]) ).

sans_doublon(Cles, Quoi) :-
    msort(Cles, Tri),
    (   append(_, [X, Y|_], Tri), X == Y -> refuser(doublon(Quoi-X)) ; true ).

% roles_couverts(+Desc, +Fichiers) : chaque rôle exigé a du contenu ou un sans_objet, jamais les deux
roles_couverts(Proto, Moteur, Ressources, Fichiers, SansObjet) :-
    roles_exiges(Roles),
    findall(R, member(sans_objet(R, _), SansObjet), Rs), sans_doublon(Rs, sans_objet),
    % le protocole est exigé ; il se déclare sans_objet, et le rôle consignes doit alors avoir des fichiers (§ 3)
    (   Proto \== aucun, memberchk(protocole, Rs) -> refuser(role_contradictoire(protocole))
    ;   Proto == aucun, \+ memberchk(protocole, Rs) -> invalide("le terme protocole/2 manque (ou sans_objet(protocole, Raison)).", [])
    ;   Proto == aucun, \+ member(f(consignes, _, _, _, _), Fichiers) -> refuser(protocole_sans_consignes)
    ;   true ),
    forall(member(R, Roles),
           (   (   member(f(R, _, _, _, _), Fichiers) -> Avec = true
               ;   R == moteur, Moteur \== aucun -> Avec = true
               ;   R == ressources, Ressources \== [] -> Avec = true
               ;   Avec = false ),
               (   memberchk(R, Rs) -> Sans = true ; Sans = false ),
               (   Avec == true, Sans == true -> refuser(role_contradictoire(R))
               ;   Avec == false, Sans == false -> refuser(role_exige_absent(R))
               ;   true ) )).

% ---------------------------------------------------------------------------------------------------------------------
% la construction
% ---------------------------------------------------------------------------------------------------------------------

archiver_campagne(Description, Racine0, Sortie0, Opts) :-
    option(interdites(Int), Opts, []),
    taille_max_archive(MaxDefaut), option(max_archive(Max), Opts, MaxDefaut),
    (   exists_directory(Racine0) -> true ; refuser(racine_absente(Racine0)) ),
    absolute_file_name(Racine0, Racine1), retirer_barre(Racine1, Racine),
    lire_description(Description, Ts),
    analyser(Ts, desc(Id, Date, Objet, Proto, Moteur, Ressources, Fichiers0, SansObjet, Exclus0, DateArch)),
    maplist(valider_fichier(Racine), Fichiers0, Fichiers),
    maplist(valider_exclu(Racine), Exclus0, Exclus),
    findall(Dest, member(f(_, _, Dest, _, _), Fichiers), Dests), sans_doublon(Dests, fichier),
    findall(Rel, member(x(Rel, _, _, _), Exclus), Rels), sans_doublon(Rels, exclu),
    forall(( member(x(Rel, _, _, _), Exclus), member(f(_, Rel, _, _, _), Fichiers) ), refuser(doublon(exclu_et_fichier-Rel))),
    roles_couverts(Proto, Moteur, Ressources, Fichiers, SansObjet),
    preparer_sortie(Sortie0, Sortie, Parent, Manquants),
    setup_call_cleanup(
        creer_travail(Parent, Manquants, W),
        construire(W, Racine, Sortie, Int, Max,
                   manifeste(Id, Date, Objet, Proto, Moteur, Ressources, Fichiers, SansObjet, Exclus, DateArch)),
        nettoyer(W, Manquants, Sortie)).

retirer_barre(S0, S) :-
    text_to_string(S0, S1),
    (   S1 \== "/", string_concat(S2, "/", S1) -> retirer_barre(S2, S) ; S = S1 ).

preparer_sortie(Sortie0, Sortie, Parent, Manquants) :-
    absolute_file_name(Sortie0, S1), retirer_barre(S1, S2), atom_string(Sortie, S2),
    (   exists_file(Sortie) -> refuser(sortie_invalide(Sortie))
    ;   exists_directory(Sortie)
    ->  directory_files(Sortie, Es), subtract(Es, ['.', '..'], Reste),
        (   Reste == [] -> true ; refuser(sortie_non_vide(Sortie)) )
    ;   true ),
    file_directory_name(Sortie, Parent),
    parents_manquants(Parent, [], Manquants).

% parents_manquants(+Dossier, +Acc, -Manquants) : les ancêtres à créer, le plus haut d'abord
parents_manquants(D, Acc, Acc) :- exists_directory(D), !.
parents_manquants(D, Acc, Ms) :-
    (   exists_file(D) -> refuser(sortie_invalide(D)) ; true ),
    file_directory_name(D, P),
    (   P == D -> Ms = Acc ; parents_manquants(P, [D|Acc], Ms) ).

creer_travail(Parent, Manquants, W) :-
    forall(member(D, Manquants), make_directory(D)),
    current_prolog_flag(pid, Pid),
    travail_libre(Parent, Pid, 0, W),
    make_directory(W).

travail_libre(Parent, Pid, N, W) :-
    format(atom(Nom), ".archivage-campagne.~d.~d.tmp", [Pid, N]),
    directory_file_path(Parent, Nom, W0),
    (   exists_directory(W0) -> N1 is N + 1, travail_libre(Parent, Pid, N1, W)
    ;   W = W0 ).

nettoyer(W, Manquants, Sortie) :-
    (   exists_directory(W) -> delete_directory_and_contents(W) ; true ),
    (   exists_directory(Sortie) -> true
    ;   reverse(Manquants, Inv),
        forall(member(D, Inv), ( exists_directory(D) -> delete_directory(D) ; true )) ).

construire(W, Racine, Sortie, Int, Max, manifeste(Id, Date, Objet, Proto, Moteur, Ressources, Fichiers, SansObjet, Exclus, DateArch)) :-
    directory_file_path(W, out, Out), directory_file_path(W, stage, Stage),
    make_directory(Out), make_directory(Stage),
    msort(Fichiers, FichiersTries),
    maplist(preparer_fichier(Racine, Stage, Int), FichiersTries, Recs0),
    sort(1, @<, Recs0, Recs),                                   % r(Dest, ...) trié par chemin
    maplist(preparer_exclu(Racine, Int), Exclus, Xs0),
    sort(1, @<, Xs0, Xs),
    seuil_clair(Seuil),
    findall(Dest, ( member(r(Dest, _, T, _, _), Recs), T =< Seuil ), Clairs),
    forall(member(Dest, Clairs), deplacer(Stage, Out, Dest)),
    findall(Role-(Dest-T), ( member(r(Dest, Role, T, _, _), Recs), T > Seuil ), Gros0),
    construire_archives(W, Stage, Out, Max, Gros0, Formes),
    maplist(forme_de(Formes), Recs, FRecs),
    manifeste_json(Id, Date, Objet, Proto, Moteur, Ressources, FRecs, SansObjet, Xs, DateArch, Int, J),
    directory_file_path(Out, 'CAMPAGNE.json', M),
    setup_call_cleanup(open(M, write, S, [encoding(utf8)]), json_ecrire(S, J), close(S)),
    verifier_dossier(Out, [interdites(Int)], Es),
    (   Es == [] -> true ; refuser(auto_verification_echouee(Es)) ),
    sortie_finale(Out, Sortie).

sortie_finale(Out, Sortie) :-
    rename_file(Out, Sortie).

% preparer_fichier(+Racine, +Stage, +Int, +f(Role, Rel, Dest, Licence, ShaDeclare), -r(Dest, Role, Taille, Sha, Licence))
preparer_fichier(Racine, Stage, Int, f(Role, Rel, Dest, Licence, Declare), r(Dest, Role, Taille, Sha, Licence)) :-
    source_lisible(Racine, Rel, Src),
    directory_file_path(Stage, Dest, Cible),
    file_directory_name(Cible, CD), make_directory_path(CD),
    copy_file(Src, Cible),
    sha256_fichier(Cible, Sha),
    controler_empreinte(Rel, Sha, Declare, Int),
    size_file(Cible, Taille).

preparer_exclu(Racine, Int, x(Rel, Motif, Recette, Declare), x(Rel, Sha, Motif, Recette)) :-
    source_lisible(Racine, Rel, Src),
    sha256_fichier(Src, Sha),
    controler_empreinte(Rel, Sha, Declare, Int).

source_lisible(Racine, Rel, Src) :-
    (   chemin_sans_lien(Racine, Rel) -> true ; refuser(lien_symbolique(Rel)) ),
    directory_file_path(Racine, Rel, Src),
    (   exists_file(Src) -> true ; refuser(source_absente(Rel)) ).

controler_empreinte(Rel, Sha, Declare, Int) :-
    (   Declare == none -> true
    ;   Declare == Sha -> true
    ;   refuser(sha256_different(Rel, Declare, Sha)) ),
    (   memberchk(Sha, Int) -> refuser(empreinte_interdite(Rel, Sha)) ; true ).

deplacer(Stage, Out, Dest) :-
    directory_file_path(Stage, Dest, De), directory_file_path(Out, Dest, Vers),
    file_directory_name(Vers, VD), make_directory_path(VD),
    rename_file(De, Vers).

% ---------------------------------------------------------------------------------------------------------------------
% les archives tar.xz
% ---------------------------------------------------------------------------------------------------------------------

% construire_archives(+W, +Stage, +Out, +Gros, -Formes) : Gros = Role-(Dest-Taille) ; Formes = Dest-"archive:Nom"
construire_archives(W, Stage, Out, Max, Gros, Formes) :-
    roles_exiges(Roles),
    findall(Dest-Forme,
            ( member(Role, Roles),
              findall(Dest-T, member(Role-(Dest-T), Gros), Items0), msort(Items0, Items),
              Items \== [],
              partitionner(Items, Max, Parts),
              length(Parts, NParts),
              nth1(K, Parts, Part),
              nom_archive(Role, NParts, K, Nom),
              construire_archive(W, Stage, Out, Max, Nom, Part),
              format(string(Forme), "archive:~w", [Nom]),
              member(Dest-_, Part) ),
            Formes).

nom_archive(Role, 1, _, Nom) :- !, format(string(Nom), "~w.tar.xz", [Role]).
nom_archive(Role, _, K, Nom) :- format(string(Num), "~`0t~d~2|", [K]), format(string(Nom), "~w-~w.tar.xz", [Role, Num]).

% partitionner(+Items, +Max, -Parts) : par ordre des chemins, une partie ne dépasse Max octets non compressés, sauf si elle
% n'a qu'un fichier
partitionner([], _, []) :- !.
partitionner(Items, Max, [Part|Parts]) :-
    Items = [I0|Reste0],
    I0 = _-T0,
    prendre(Reste0, Max, T0, Reste, Suite),
    Part = [I0|Suite],
    partitionner(Reste, Max, Parts).

prendre([I|Is], Max, Acc, Reste, [I|Suite]) :-
    I = _-T, Acc1 is Acc + T, Acc1 =< Max, !,
    prendre(Is, Max, Acc1, Reste, Suite).
prendre(Reste, _, _, Reste, []).

construire_archive(W, Stage, Out, Max, Nom, Part) :-
    directory_file_path(W, listes, LD), make_directory_path(LD),
    directory_file_path(W, tars, TD), make_directory_path(TD),
    atom_concat(Nom, '.lst', Ln), directory_file_path(LD, Ln, Liste),
    atom_concat(Nom, '.tmp', Tn), directory_file_path(TD, Tn, Tar),
    directory_file_path(Out, Nom, Archive),
    setup_call_cleanup(open(Liste, write, S, [encoding(utf8)]),
                       forall(member(Dest-_, Part), format(S, "~w~n", [Dest])), close(S)),
    executer(tar, ['--format=gnu', '--sort=name', '--mtime=@0', '--owner=0', '--group=0', '--numeric-owner',
                   '--mode=u=rw,go=r', '--no-recursion', '--verbatim-files-from', '-C', Stage, '-T', Liste, '-cf', Tar]),
    executer_vers_fichier(xz, ['-9', '-T1', '-c', Tar], Archive),
    delete_file(Tar),
    size_file(Archive, Taille),
    (   Taille =< Max -> true ; refuser(archive_trop_grosse(Nom, Taille)) ).

forme_de(Formes, r(Dest, Role, T, Sha, L), r(Dest, Role, T, Sha, L, Forme)) :-
    (   memberchk(Dest-F, Formes) -> Forme = F ; Forme = "clair" ).

% ---------------------------------------------------------------------------------------------------------------------
% le manifeste (§ 3)
% ---------------------------------------------------------------------------------------------------------------------

manifeste_json(Id, Date, Objet, Proto, Moteur, Ressources, Recs, SansObjet, Xs, DateArch, Int,
               obj([ "identifiant"-Id, "date"-Date, "objet"-Objet,
                     "protocole"-PJ,
                     "moteur"-MJ,
                     "ressources"-RJ,
                     "fichiers"-FJ,
                     "exclus"-XJ,
                     "sans_objet"-SJ,
                     "cloisonnement"-obj(["scelle"-false, "lu"-[], "controle"-Controle]),
                     "verification"-obj(["date"-DateArch, "resultat"-"ok"]) ])) :-
    (   Proto == aucun -> PJ = null ; Proto = [Pc, Pk], PJ = obj(["chemin"-Pc, "commit"-Pk]) ),
    (   Int == [] -> Controle = "chemin" ; Controle = "chemin+empreintes" ),
    (   Moteur == aucun -> MJ = null
    ;   Moteur = moteur(C, Vars, B),
        pairs_to_obj(Vars, VJ),
        (   B == "" -> MPs = ["commit"-C, "variables"-VJ] ; MPs = ["commit"-C, "variables"-VJ, "branche"-B] ),
        MJ = obj(MPs) ),
    msort(Ressources, RsT),
    maplist(ressource_json, RsT, RJ),
    msort(Recs, RecsT),
    maplist(fichier_json, RecsT, FJ),
    msort(Xs, XsT),
    maplist([x(Rel, Sha, Mo, Re), obj(["chemin"-Rel, "sha256"-Sha, "motif"-Mo, "recette"-Re])]>>true, XsT, XJ),
    msort(SansObjet, SoT),
    maplist([sans_objet(R, Ra), obj(["role"-RS, "raison"-Ra])]>>atom_string(R, RS), SoT, SJ).

pairs_to_obj(Ps, obj(Ps)).

ressource_json(ressource(N, V, E, L, true), obj(["nom"-N, "version"-V, "empreinte"-E, "licence"-L, "archivee"-true])).
ressource_json(ressource(N, V, E, L, false(R)),
               obj(["nom"-N, "version"-V, "empreinte"-E, "licence"-L, "archivee"-false, "recette"-R])).

fichier_json(r(Dest, Role, T, Sha, L, Forme),
             obj(["chemin"-Dest, "role"-RS, "taille"-T, "sha256"-Sha, "licence"-L, "forme"-Forme])) :-
    atom_string(Role, RS).
