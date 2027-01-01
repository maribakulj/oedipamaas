/*  La construction de la table des sujets (docs/CANAL_SUJETS.md, § 3) : table_sujets.pl + table_sujets.manifeste.json.

    construire_table(+Options) : Options (liste de Cle(Valeur)) :
      sortie(Dossier)        le dossier où écrire (existant, HORS du dépôt de code : les données vont sous /home/user/donnees/)
      iconclass(Dossier)     le dépôt iconclass-data (CC0) : txt/fr/, txt/en/ (les fichiers *_keys.txt sont des clés, pas des libellés)
      commit_iconclass(C)    facultatif : le commit déclaré (sinon celui du dépôt git du dossier s'il en est la racine, sinon `null`)
      extrait_l2(Fichier)    l'extrait Wikidata figé, JSONL {qid, notation, langue, libelle, type: label|alias [, classes]} ;
                             `classes` (facultatif) : la liste des QID P31 de l'élément (§ 7 bis)
      classes_oeuvre(Fichier) facultatif (§ 7 ter, D6) : le fichier figé des classes d'œuvre (JSON, objet à clé `classes` : liste d'objets
                             dont seule la clé `qid` est lue). Sans lui : la liste intégrée de 17 QID, P31 direct. Le manifeste écrit le
                             chemin, le sha256, le nombre de classes et les comptes d'exclusion par classe.
      classes_sujet(Fichier) facultatif (§ 7 ter, D14) : le fichier figé des classes de sujet (même format que classes_oeuvre). Avec lui,
                             L2 ne garde qu'un élément dont une classe P31 est dans le fichier (un élément sans P31 est exclu) ; D6 s'applique
                             en plus. Le manifeste écrit le chemin, le sha256, le nombre et les comptes. Sans lui : aucune règle positive
                             (le manifeste le dit : `sources.wikidata.classes_sujet.origine`).
      date_extrait(D)        facultatif : la date de l'extrait (écrite dans le manifeste, `null` si elle manque ; non vide si donnée)
      requete_extrait(Fichier) facultatif (§ 7 ter, D11) : le FICHIER de la requête de l'extrait ; le manifeste en écrit le chemin absolu et le
                             sha256 hexadécimal (`null` s'il manque) ; un fichier absent est une erreur (existence_error(file, _))
      variantes_l1v(Fichier) facultatif (§ 7 ter, D18) : la ressource déclarée L1v, les variantes de nom attestées par Iconclass (TSV à
                             en-tête notation, langue, forme, libelle_source, classe, fondement, version_iconclass). Sa version_iconclass doit
                             être « iconclass/data@<commit de L1> » (commit inconnu : erreur). Fichier absent, mal formé, vide ou d'une autre
                             version : erreur. Une notation absente de L1, ou un couple (notation, langue) du registre des défauts : la
                             ligne est comptée, écrite au manifeste et ignorée. Le manifeste publie le chemin et le sha256. Sans l'option,
                             la table et son manifeste sont ceux d'avant (aucune clé, aucun fait ajouté).
      defauts(Fichier)       facultatif : le registre des défauts de ressource tiré par outils/requetes/defauts_ressource.pl
                             (BASE/defauts_ressource.pl : faits defaut_ressource(Notation, Langue, Id, Categorie)) ; sans lui, le
                             manifeste dit « aucune liste d'exclusion » (fichier null, entrées 0) ; donné, il est non vide

    L1 : les libellés Iconclass des notations des divisions 7, 8, 9 (dont 94 à 98), 11H et 11HH, en français et en anglais ;
    les modèles « (...) » (gabarits de noms) ne sont pas des libellés de sujet et sont comptés à part ; un libellé (notation, langue) du
    registre des défauts est exclu (compté). L2 : l'extrait Wikidata, dont ne sont gardées que les lignes de langue fr ou en, dans les
    divisions, d'un élément qui n'est pas une œuvre (et, avec --classes-sujet, qui a une classe de sujet : D14), et dont la notation EXISTE dans L1 (les notations de L1 avant exclusion : § 7 ter, D5 ;
    un modèle « (+…) », une casse non canonique, une notation inconnue sont donc exclus) ; les autres sont comptées dans le manifeste
    par motif (rien n'est écarté sans trace). Les personnages sont les notations 11H(NOM) et 11HH(NOM) (un saint, une sainte).
    Les associations référence -> notation viennent des libellés de L1 qui citent la référence (references.pl).

    Pas de repli silencieux : fichier manquant, ligne illisible, format inattendu, aucun fichier L1, un fichier de défauts ou de classes
    d'œuvre donné mais vide lèvent une erreur. Un ensemble vide (aucun libellé L1, aucune ligne L2 retenue) n'est pas une erreur (la table vide
    sert à X0) : il est écrit au manifeste (`avertissements`). Sortie déterministe (triée, sans date de construction). La table ne se
    construit jamais en lisant un banc ni un texte de mesure : ses seules entrées sont celles ci-dessus.

    Coût : tous les contrôles d'appartenance (notations de L1, éléments-œuvres, classes, défauts) passent par des arbres (library(assoc)) ;
    la construction est en O(n log n) (la version d'origine, par listes, était quadratique : 11 minutes pour l'extrait v2). */
:- module(canal_sujets_construction, [construire_table/1, classe_oeuvre/2, classes_oeuvre_integrees/1, divisions_de_la_table/1, est_personnage/2, notation_dans_divisions/1]).
:- encoding(utf8).
:- use_module(library(pcre)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(aggregate)).
:- use_module(library(assoc)).
:- use_module(library(json)).
:- use_module(commun).
:- use_module(references).
:- use_module(normalisation_declaree, [normaliser/2]).

% les divisions : 9 comprend 94 à 98 (la notation 9 est la mythologie et l'histoire classiques, 91 à 98)
divisions_de_la_table(['7', '8', '9', '11H', '11HH']).
langues_de_la_table([fr, en]).

notation_dans_divisions(N) :-
    divisions_de_la_table(Ds), member(D, Ds), sub_atom(N, 0, _, _, D), !.

% est_personnage(+Notation, -Cle) : 11H(JEROME) et 11HH(MARY MAGDALENE), pas le modèle 11H(...) ni une sous-notation 11H(JEROME)12
est_personnage(N, Cle) :-
    atom(N),
    re_matchsub("^11HH?\\((?<c>[^()]+)\\)$", N, D, []),
    D.c \== "...", Cle = D.c.

% --- l'entrée ---------------------------------------------------------------------------------------------------------------------

construire_table(Opts) :-
    option(sortie(Sortie), Opts), must_be(atom, Sortie),
    option(iconclass(DirIc), Opts), must_be(atom, DirIc),
    option(extrait_l2(FichL2), Opts), must_be(atom, FichL2),
    option_facultative(date_extrait, Opts, Date),
    (   option(requete_extrait(FichReq), Opts) -> must_be(atom, FichReq) ; FichReq = null ),
    (   option(classes_oeuvre(FichCl), Opts) -> must_be(atom, FichCl) ; FichCl = null ),
    (   option(classes_sujet(FichSuj), Opts) -> must_be(atom, FichSuj) ; FichSuj = null ),
    (   option(defauts(FichDef), Opts) -> must_be(atom, FichDef) ; FichDef = null ),
    (   option(variantes_l1v(FichVar), Opts) -> must_be(atom, FichVar) ; FichVar = null ),
    (   exists_directory(Sortie) -> true ; existence_error(directory, Sortie) ),
    refuser_le_depot(Sortie),
    (   exists_directory(DirIc) -> true ; existence_error(directory, DirIc) ),
    % D8 : aucune sortie n'est une entrée ; les empreintes des entrées sont calculées avant toute écriture
    directory_file_path(Sortie, 'table_sujets.pl', FichTable), directory_file_path(Sortie, 'table_sujets.manifeste.json', FichManifeste),
    entrees_de_construction([FichL2, FichDef, FichReq, FichCl, FichSuj, FichVar], Entrees),
    findall(S, ( member(F, [FichTable, FichManifeste]), sorties_de_commande(F, Ss), member(S, Ss) ), Sorties),
    refuser_sorties_sur_entrees(Entrees, Sorties),
    sha256_fichier(FichL2, ShaL2),
    (   FichDef == null -> ShaDef = null, BaseDef = null ; sha256_fichier(FichDef, ShaDef), file_base_name(FichDef, BaseDef) ),
    (   FichReq == null -> InfoReq = null
    ;   ( exists_file(FichReq) -> true ; existence_error(file, FichReq) ),
        sha256_fichier(FichReq, ShaReq), absolute_file_name(FichReq, AbsReq0, [file_type(regular)]), atom_string(AbsReq0, AbsReq),
        InfoReq = obj([chemin-AbsReq, sha256-ShaReq])
    ),
    lire_classes_oeuvre(FichCl, ClassesOeuvre, InfoClasses),
    lire_classes_sujet(FichSuj, ClassesSujet, InfoClassesSujet),
    commit_iconclass(Opts, DirIc, Commit),
    lire_defauts(FichDef, Defauts, VersionRegistre),
    lire_l1(DirIc, L1Brut, FichiersL1, Comptes1),
    findall(N, member(l1(_, _, N), L1Brut), Ns0), sort(Ns0, NotationsL1),
    exclure(L1Brut, Defauts, L1, NExclus),
    lire_variantes(FichVar, Commit, NotationsL1, Defauts, Variantes),
    lire_l2(FichL2, NotationsL1, ClassesOeuvre, ClassesSujet, L2, Comptes2),
    avertissements(L1, L2, Avertissements),
    forall(member(Av, Avertissements), format(user_error, "construire_table : avertissement : ~s~n", [Av])),
    findall(N-C, ( member(N, NotationsL1), est_personnage(N, C0), atom_string(C0x, C0), atom_string(C0x, C) ), Persos0), sort(Persos0, Persos),
    findall(r(Cle, Chap, Vers, N, La, Lib),
            ( member(l1(La, Lib, N), L1), references_citees(Lib, Refs), member(ref(Cle, Chap, Vers, _), Refs) ),
            Rs0), sort(Rs0, Refs),
    ecrire_table(Sortie, L1, L2, Persos, Refs, Variantes),
    empreinte_des_defauts(Defauts, EmpDef),
    directory_file_path(Sortie, 'table_sujets.pl', Table), sha256_fichier(Table, ShaTable),
    empreinte_du_code(Code),
    divisions_de_la_table(Ds), atomic_list_concat(Ds, ',', _),
    file_base_name(FichL2, BaseL2),
    length(L1, NL1), length(L2, NL2), length(Persos, NP), length(Refs, NR), length(Defauts, ND),
    compter_langues(L1, CL1),
    (   FichDef == null -> NoteExclusions = "aucune liste d'exclusion" ; NoteExclusions = null ),
    classes_du_manifeste(FichCl, ClassesOeuvre, ClassesManifeste),
    manifeste_des_variantes(Variantes, SourcesVar, ComptesVar),
    Manifeste = obj([ 'protocole_sujets'-"1.0",
                      type-"table_sujets",
                      "table"-obj([fichier-"table_sujets.pl", sha256-ShaTable]),
                      sources-obj([ iconclass-obj([ licence-"CC0", commit-Commit, divisions-Ds,
                                                    fichiers-FichiersL1 ]),
                                    wikidata-obj([ licence-"CC0", extrait-obj([fichier-BaseL2, sha256-ShaL2]),
                                                   date-Date, requete-InfoReq,
                                                   classes_extrait-Comptes2.classes_extrait,
                                                   classes_oeuvre-InfoClasses,
                                                   classes_sujet-InfoClassesSujet,
                                                   classes_oeuvre_exclues-ClassesManifeste ]) | SourcesVar ]),
                      exclusions-obj([ fichier-BaseDef, sha256_fichier-ShaDef, empreinte-EmpDef,
                                       version_registre-VersionRegistre, entrees-ND, note-NoteExclusions ]),
                      comptes-obj([ libelles_l1-NL1, libelles_l1_par_langue-obj(CL1),
                                    l1_exclus_par_defaut-NExclus,
                                    l1_modeles_ignores-Comptes1.modeles, l1_commentaires-Comptes1.commentaires,
                                    l1_hors_divisions-Comptes1.hors_divisions, l1_libelles_vides-Comptes1.vides, l1_doublons_ignores-Comptes1.doublons,
                                    libelles_l2-NL2,
                                    l2_lignes_lues-Comptes2.lues, l2_doublons_ignores-Comptes2.doublons,
                                    l2_rejetees-obj([ langue_hors_fr_en-Comptes2.langue,
                                                      notation_hors_divisions-Comptes2.hors_divisions,
                                                      element_oeuvre-Comptes2.lignes_oeuvres,
                                                      element_sans_classe_de_sujet-Comptes2.sans_classe_sujet,
                                                      notation_absente_de_l1-Comptes2.absente_de_l1 ]),
                                    l2_elements_oeuvres_exclus-Comptes2.elements_oeuvres,
                                    l2_elements_oeuvres_par_classe-obj(Comptes2.par_classe),
                                    l2_elements_exclus_faute_de_classe_de_sujet-Comptes2.exclus_faute_de_classe,
                                    l2_elements_exclus_sans_p31-Comptes2.exclus_sans_p31,
                                    l2_elements_sujet_et_oeuvre_exclus-Comptes2.sujet_et_oeuvre,
                                    l2_elements_gardes-Comptes2.elements_gardes,
                                    l2_elements_gardes_par_classe_de_sujet-Comptes2.gardes_par_classe_sujet,
                                    l2_elements_gardes_sans_p31-Comptes2.gardes_sans_p31,
                                    personnages-NP, references_associees-NR | ComptesVar ]),
                      avertissements-Avertissements,
                      code-obj([empreinte-Code]) ]),
    directory_file_path(Sortie, 'table_sujets.manifeste.json', FM),
    ecrire_fichier_atomique(FM, {Manifeste}/[O]>>( ecrire_json(O, Manifeste), nl(O) )).

% option_facultative(+Cle, +Options, -Valeur) : la valeur (texte non vide) ou `null` (jamais une valeur de remplacement)
option_facultative(Cle, Opts, V) :-
    T =.. [Cle, V0],
    (   memberchk(T, Opts) -> texte_non_vide(Cle, V0), V = V0 ; V = null ).

avertissements(L1, L2, As) :-
    findall(A, ( L1 == [], A = "aucun libellé L1 dans les divisions retenues" ), A1),
    findall(A, ( L2 == [], A = "aucune ligne L2 retenue" ), A2),
    append(A1, A2, As).

% La liste fermée des classes d'œuvre (§ 7 bis) : un élément instance (P31) de l'une d'elles est une œuvre, non un nom de sujet.
% SOURCE UNIQUE : le manifeste /home/user/donnees/ressources/wikidata_iconclass_2012/MANIFESTE_v2_2026-12-20.json, clé
% `classes_d_oeuvre_liste_fermee.qid` (17 QID pour 14 classes ; plusieurs QID peuvent porter la même classe). Décision de l'orchestrateur :
% cette liste est la seule référence ; toute évolution se fait d'abord au manifeste. La liste est une donnée du code, donc de son empreinte.
classe_oeuvre('Q3305213',  "peinture").            % painting
classe_oeuvre('Q93184',    "dessin").              % drawing
classe_oeuvre('Q11060274', "estampe").             % print
classe_oeuvre('Q860861',   "sculpture").           % sculpture
classe_oeuvre('Q22669139', "fresque").             % fresco (œuvre)
classe_oeuvre('Q1473346',  "vitrail").             % stained glass (vitrail)
classe_oeuvre('Q21061279', "vitrail").             % stained-glass window (verrière)
classe_oeuvre('Q184296',   "tapisserie").          % tapestry
classe_oeuvre('Q48498',    "manuscrit enluminé").  % illuminated manuscript (libellé fr de Wikidata : « enluminure »)
classe_oeuvre('Q282129',   "miniature").           % miniature (very small painting)
classe_oeuvre('Q245117',   "relief").              % relief sculpture (relief)
classe_oeuvre('Q14562306', "relief").              % bas-relief
classe_oeuvre('Q132137',   "icône").               % icon
classe_oeuvre('Q15711026', "retable").             % altarpiece (retable)
classe_oeuvre('Q3714446',  "retable").             % retable (retable)
classe_oeuvre('Q11835431', "gravure").             % engraving (œuvre produite par gravure)
classe_oeuvre('Q125191',   "photographie").        % photograph

% classes_oeuvre_integrees(-Qids) : les QID de la liste intégrée (triés, sans doublon)
classes_oeuvre_integrees(Qids) :- findall(Q, classe_oeuvre(Q, _), Qs), sort(Qs, Qids).

% lire_classes_oeuvre(+Fichier, -Qids, -Info) : Fichier = null : la liste intégrée (P31 direct : § 7 bis) ; sinon le fichier figé du § 7 ter,
% D6 : un objet JSON dont la clé `classes` est une liste non vide d'objets ; seule leur clé `qid` (chaîne « Q… ») est lue, les autres
% clés sont ignorées. Qids : atomes, triés, sans doublon. Info : l'objet écrit au manifeste (origine, chemin, sha256, nombre).
lire_classes_oeuvre(null, Qids, obj([origine-"liste intégrée, P31 direct", fichier-null, sha256-null, nombre-N])) :-
    !, classes_oeuvre_integrees(Qids), length(Qids, N).
lire_classes_oeuvre(F, Qids, Info) :- lire_fichier_de_classes(classes_oeuvre, F, Qids, Info).

% lire_classes_sujet(+Fichier, -Qids, -Info) : D14. Fichier = null : aucune règle positive (Qids = null : ni liste, ni filtre) ; sinon le même
% format que le fichier des classes d'œuvre.
lire_classes_sujet(null, null, obj([origine-"aucune règle positive : option --classes-sujet absente, L2 ne garde pas selon une classe de sujet", fichier-null, sha256-null, nombre-null])) :- !.
lire_classes_sujet(F, Qids, Info) :- lire_fichier_de_classes(classes_sujet, F, Qids, Info).

nom_de_classe_au_singulier(classes_oeuvre, classe_oeuvre).
nom_de_classe_au_singulier(classes_sujet, classe_sujet).

% lire_fichier_de_classes(+Nom, +Fichier, -Qids, -Info) : Nom = classes_oeuvre | classes_sujet (il entre dans les noms d'erreur)
lire_fichier_de_classes(Nom, F, Qids, obj([origine-"fichier figé (P31 direct, la liste du fichier clôt les sous-classes)", fichier-Abs, sha256-Sha, nombre-N])) :-
    (   exists_file(F) -> true ; existence_error(file, F) ),
    absolute_file_name(F, Abs0, [file_type(regular)]), atom_string(Abs0, Abs),
    sha256_fichier(F, Sha),
    atom_concat(Nom, '_json', NomJson),
    catch(setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, D, []), close(S)), E,
          throw(error(syntax_error(NomJson), context(construire_table/1, F-E)))),
    (   is_dict(D), get_dict(classes, D, Cs), is_list(Cs), Cs \== [] -> true
    ;   atomic_list_concat([Nom, '_objet_a_cle_classes_non_vide'], Dom),
        throw(error(domain_error(Dom, F), context(construire_table/1, 'clé `classes` : liste non vide attendue')))
    ),
    maplist(qid_de_classe(Nom, F), Cs, Qs0), sort(Qs0, Qids), length(Qids, N).

qid_de_classe(Nom, F, C, Q) :-
    (   is_dict(C), get_dict(qid, C, S), string(S), re_match("^Q[0-9]+$", S) -> atom_string(Q, S)
    ;   nom_de_classe_au_singulier(Nom, Sing), atom_concat(Sing, '_avec_qid', Dom),
        throw(error(domain_error(Dom, C), context(construire_table/1, F)))
    ).

% la liste des classes écrite au manifeste : avec l'étiquette de la liste intégrée, sans étiquette pour celles du fichier
classes_du_manifeste(null, _, Obj) :- !, findall(obj([qid-Q, etiquette_fr-Lab]), classe_oeuvre(Q, Lab), Obj).
classes_du_manifeste(_, Qids, Obj) :- findall(obj([qid-Q]), member(Q, Qids), Obj).

% entrees_de_construction(+Fichiers, -Entrees) : les fichiers donnés (ni `null`, ni absents : la sortie ne peut être aucun d'eux)
entrees_de_construction(Fs, Es) :- include([F]>>( F \== null ), Fs, Es).

texte_non_vide(Nom, T) :-
    (   ( atom(T) ; string(T) ), text_to_string(T, S), split_string(S, "", " \t\n", [S1]), S1 \== "" -> true
    ;   throw(error(domain_error(texte_non_vide, T), context(construire_table/1, Nom)))
    ).

refuser_le_depot(Sortie) :-
    absolute_file_name(Sortie, Abs, [file_type(directory)]),
    dossier_du_canal(D), file_directory_name(D, Pkg), file_directory_name(Pkg, Racine),
    atom_concat(Racine, '/', P),
    (   ( Abs == Racine ; atom_concat(P, _, Abs) )
    ->  throw(error(permission_error(ecrire, dossier, Abs),
                    context(construire_table/1, 'les données vont sous /home/user/donnees/, jamais dans le dépôt de code')))
    ;   true
    ).

% le commit déclaré, sinon celui du dépôt git du dossier SI le dossier est la racine de son propre dépôt ; sinon `null`
% (le dossier n'a pas de commit propre : un commit d'un dépôt englobant ne décrirait pas la source ; l'absence est dite, jamais remplacée)
commit_iconclass(Opts, DirIc, Commit) :-
    (   option(commit_iconclass(C0), Opts) -> texte_non_vide(commit_iconclass, C0), atom_string(C0, Commit)
    ;   racine_de_depot_git(DirIc)
    ->  catch(git_head(DirIc, Commit), E,
              throw(error(existence_error(commit_iconclass, DirIc), context(construire_table/1, E))))
    ;   Commit = null
    ).

racine_de_depot_git(Dir) :-
    absolute_file_name(Dir, Abs, [file_type(directory)]),
    directory_file_path(Abs, '.git', G),
    ( exists_directory(G) ; exists_file(G) ), !.

git_head(Dir, Commit) :-
    setup_call_cleanup(
        process_create(path(git), ['-C', Dir, 'rev-parse', 'HEAD'], [stdout(pipe(O)), stderr(null), process(Pid)]),
        ( read_string(O, _, S0), process_wait(Pid, Status) ),
        close(O)),
    Status == exit(0),
    split_string(S0, "", " \n", [Commit]),
    re_match("^[0-9a-f]{40}$", Commit).

% --- les défauts de ressource ------------------------------------------------------------------------------------------------------

% lire_defauts(+Fichier, -Defauts, -Version) : Defauts = [Notation-Langue, ...] triés sans doublon ; Fichier = null : aucune liste
% d'exclusion (Defauts = [], Version = null : l'absence est écrite au manifeste) ; un fichier donné doit être non vide
lire_defauts(null, [], null) :- !.
lire_defauts(F, Defauts, Version) :-
    (   exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S, Ts), close(S)),
    findall(N-L, member(defaut_ressource(N, L, _, _), Ts), Ds0), sort(Ds0, Defauts),
    (   Defauts == [] -> throw(error(existence_error(defauts_retenus, F), context(lire_defauts/3, 'aucun défaut de ressource : liste d''exclusion vide'))) ; true ),
    (   member(version_registre(V, _), Ts) -> atom_string(V, Version)
    ;   throw(error(existence_error(version_registre, F), context(lire_defauts/3, 'version_registre/2 absent')))
    ).

lire_termes(S, Ts) :-
    read_term(S, T, [double_quotes(string)]),
    (   T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire_termes(S, Ts1) ).

empreinte_des_defauts(Defauts, Emp) :-
    foldl([N-L, A0, A]>>format(string(A), "~s~w\t~w~n", [A0, N, L]), Defauts, "", Texte),
    sha256_texte(Texte, Emp).

exclure(L1, Defauts, Gardes, NExclus) :-
    ensemble_en_arbre(Defauts, AD),
    partition({AD}/[l1(La, _, N)]>>get_assoc(N-La, AD, _), L1, Exclus, Gardes),
    length(Exclus, NExclus).

% ensemble_en_arbre(+Elements, -Arbre) : appartenance en O(log n) (get_assoc(E, Arbre, _)) ; Elements : liste quelconque
ensemble_en_arbre(Es, A) :- sort(Es, S), findall(E-true, member(E, S), Ps), list_to_assoc(Ps, A).

% --- L1 ---------------------------------------------------------------------------------------------------------------------------

% lire_l1(+Dir, -Entrees, -Fichiers, -Comptes) : Entrees = [l1(Langue, Libelle(chaîne), Notation(atome))] triées sans doublon
lire_l1(Dir, Entrees, Fichiers, Comptes) :-
    langues_de_la_table(Ls),
    findall(F-L,
            ( member(L, Ls), atomic_list_concat([Dir, '/txt/', L], D),
              ( exists_directory(D) -> true ; existence_error(directory, D) ),
              directory_files(D, Fs0), msort(Fs0, Fs),
              member(Fn, Fs), file_name_extension(_, txt, Fn), \+ sub_atom(Fn, _, _, 0, '_keys.txt'),
              atomic_list_concat([D, '/', Fn], F) ),
            FLs),
    (   FLs == [] -> throw(error(existence_error(fichiers_l1, Dir), context(lire_l1/4, 'aucun fichier txt/<langue>/*.txt'))) ; true ),
    foldl(lire_fichier_l1(Dir), FLs, acc([], [], c{modeles: 0, commentaires: 0, hors_divisions: 0, vides: 0, doublons: 0}), acc(Es0, Fs0, Comptes0)),
    msort(Es0, Es1), sort(Es1, Entrees),
    length(Es1, N1), length(Entrees, N2), Dbl is N1 - N2,
    Comptes = Comptes0.put(doublons, Dbl),
    sort(Fs0, Fichiers).

lire_fichier_l1(Dir, F-La, acc(Es0, Fs0, C0), acc(Es, [obj([chemin-Rel, sha256-Sha])|Fs0], C)) :-
    sha256_fichier(F, Sha),
    atom_concat(Dir, '/', P), atom_concat(P, Rel0, F), atom_string(Rel0, Rel),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes_l1(S, F, 1, La, [], Es1, C0, C), close(S)),
    append(Es1, Es0, Es).

lire_lignes_l1(S, F, N, La, Es0, Es, C0, C) :-
    read_line_to_string(S, L0),
    (   L0 == end_of_file -> Es = Es0, C = C0
    ;   split_string(L0, "", "\r \t", [L]),
        N1 is N + 1,
        (   L == "" -> lire_lignes_l1(S, F, N1, La, Es0, Es, C0, C)
        ;   sub_string(L, 0, 1, _, "#") -> inc(C0, commentaires, C1), lire_lignes_l1(S, F, N1, La, Es0, Es, C1, C)
        ;   sub_string(L, Av, 1, _, "|"), Av > 0 ->
            sub_string(L, 0, Av, _, Not0), B is Av + 1, sub_string(L, B, _, 0, Lib0),
            split_string(Lib0, "", " \t", [Lib]),
            atom_string(Not, Not0),
            (   \+ re_match("^[0-9][^\\s|]*(?: [^|]*)?$", Not0) ->
                throw(error(syntax_error(notation_inattendue(Not0)), context(lire_l1/4, F:N)))
            ;   \+ notation_dans_divisions(Not) -> inc(C0, hors_divisions, C1), lire_lignes_l1(S, F, N1, La, Es0, Es, C1, C)
            ;   sub_atom(Not, _, _, _, '(...)') -> inc(C0, modeles, C1), lire_lignes_l1(S, F, N1, La, Es0, Es, C1, C)
            ;   Lib == "" -> inc(C0, vides, C1), lire_lignes_l1(S, F, N1, La, Es0, Es, C1, C)
            ;   lire_lignes_l1(S, F, N1, La, [l1(La, Lib, Not)|Es0], Es, C0, C)
            )
        ;   throw(error(syntax_error(ligne_inattendue(L)), context(lire_l1/4, F:N)))
        )
    ).

inc(C0, K, C) :- V0 = C0.K, V is V0 + 1, C = C0.put(K, V).

compter_langues(L1, Ps) :-
    langues_de_la_table(Ls),
    findall(La-N, ( member(La, Ls), aggregate_all(count, member(l1(La, _, _), L1), N) ), Ps).

% références citées par un libellé : les parties lisibles de chaque parenthèse
references_citees(Lib, Refs) :-
    findall(R, ( re_foldl(ajoute_contenu, "\\((?<c>[^()]*)\\)", Lib, [], Cs0, []), member(C, Cs0),
                 references_lisibles(C, Rs), member(R, Rs) ),
            Refs).

ajoute_contenu(M, A0, [C|A0]) :- get_dict(c, M, C).

% --- L2 ---------------------------------------------------------------------------------------------------------------------------

% lire_l2(+Fichier, +NotationsL1, +ClassesOeuvre, +ClassesSujet, -Entrees, -Comptes) : Entrees = [l2(Qid, Langue, Type, Libelle, Notation)] triées sans
% doublon. Un élément est une ŒUVRE si une de ses lignes porte `classes` (liste de QID P31) et que cette liste rencontre ClassesOeuvre
% (§ 7 bis, § 7 ter D6) : toutes ses lignes sont alors exclues. D14 : ClassesSujet \== null : un élément n'est gardé que si l'union des
% `classes` de ses lignes rencontre ClassesSujet (une classe P31 dans le fichier) ; un élément sans P31 (aucune ligne ne porte de classe, ou
% seulement des listes vides) est donc exclu ; ClassesSujet == null : aucune règle positive. Une ligne est écartée, dans cet ordre, si sa
% langue n'est ni fr ni en, si sa notation n'est pas dans les divisions, si son élément est une œuvre, si son élément n'a pas de classe de
% sujet (D14), si sa notation n'est pas dans L1 (D5) ; chaque motif est compté. Comptes : lignes lues, rejets par motif, éléments-œuvres exclus
% (dont par classe), éléments exclus faute de classe de sujet (avec P31) ou sans P31, éléments gardés par classe de sujet et gardés sans
% P31 (D16), états de `classes`. Les comptes propres à la règle positive valent `null` sans l'option (sans objet : aucune règle).
% O(n log n) : les appartenances (classes, éléments-œuvres, notations de L1) passent par des arbres.
lire_l2(F, NotationsL1, ClassesOeuvre, ClassesSujet, Entrees, Comptes) :-
    lire_jsonl(F, Lignes),
    maplist(valider_ligne_l2(F), Lignes, Rows),
    ensemble_en_arbre(ClassesOeuvre, AClasses),
    ensemble_en_arbre(NotationsL1, ANotations),
    findall(Q, ( member(r(Q, _, _, _, _, Cl), Rows), Cl \== absent, member(C, Cl), get_assoc(C, AClasses, _) ), Qs0), sort(Qs0, Oeuvres),
    ensemble_en_arbre(Oeuvres, AOeuvres),
    classes_des_elements(Rows, AClElem),
    elements_de_sujet(ClassesSujet, AClElem, ASujets),
    foldl(trier_ligne_l2(ANotations, AOeuvres, ASujets), Rows,
          acc([], c{lues: 0, langue: 0, hors_divisions: 0, lignes_oeuvres: 0, sans_classe_sujet: 0, absente_de_l1: 0}), acc(Es0, C0)),
    msort(Es0, Es1), sort(Es1, Entrees),
    length(Es1, N1), length(Entrees, N2), Dbl is N1 - N2,
    findall(Q, member(l2(Q, _, _, _, _), Entrees), Qg0), sort(Qg0, Qg), length(Qg, NGardes),
    elements_oeuvres_retenus(Rows, AOeuvres, EO),
    length(EO, NEO),
    ensemble_en_arbre(EO, AEO),
    findall(C-Q, ( member(r(Q, _, _, _, _, Cl), Rows), Cl \== absent, get_assoc(Q, AEO, _), member(C, Cl), get_assoc(C, AClasses, _) ), CQ0),
    sort(CQ0, CQ), pairs_keys(CQ, Cs), clumped(Cs, PC),
    etat_classes(Rows, Etat),
    aggregate_all(count, ( member(Q, Qg), \+ get_assoc(Q, AClElem, _) ), GardesSansP31),
    comptes_de_la_regle_de_sujet(ClassesSujet, Rows, AOeuvres, ASujets, AClElem, EO, Qg, Rc),
    Comptes = C0.put(_{doublons: Dbl, elements_gardes: NGardes, elements_oeuvres: NEO, par_classe: PC, classes_extrait: Etat,
                       gardes_sans_p31: GardesSansP31}).put(Rc).

% classes_des_elements(+Rows, -Arbre) : Qid -> la liste triée des classes P31 de l'élément (union de ses lignes) ; un élément sans aucune
% classe (`classes` absent ou vide sur toutes ses lignes) n'y figure pas : c'est un élément sans P31 (D14, D16)
classes_des_elements(Rows, A) :-
    findall(Q-C, ( member(r(Q, _, _, _, _, Cl), Rows), Cl \== absent, member(C, Cl) ), Ps0), sort(Ps0, Ps),
    group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, A).

% elements_de_sujet(+ClassesSujet, +ClassesDesElements, -Arbre) : null sans règle ; sinon les éléments dont une classe est une classe de sujet
elements_de_sujet(null, _, null) :- !.
elements_de_sujet(ClassesSujet, AClElem, A) :-
    ensemble_en_arbre(ClassesSujet, ACS),
    assoc_to_list(AClElem, Gs),
    findall(Q, ( member(Q-Cs, Gs), member(C, Cs), get_assoc(C, ACS, _) ), Qs0), sort(Qs0, Qs),
    ensemble_en_arbre(Qs, A).

% les comptes de la règle positive (D14) : un dict de clés fixes ; `null` partout sans règle (sans objet)
comptes_de_la_regle_de_sujet(null, _, _, null, _, _, _, c{exclus_faute_de_classe: null, exclus_sans_p31: null, sujet_et_oeuvre: null,
                                                         gardes_par_classe_sujet: null}) :- !.
comptes_de_la_regle_de_sujet(ClassesSujet, Rows, AOeuvres, ASujets, AClElem, EO, Qg, Rc) :-
    ensemble_en_arbre(ClassesSujet, ACS),
    % les éléments qui avaient au moins une ligne autrement retenue (fr/en, dans les divisions) et qui ne sont pas des œuvres
    findall(Q, ( member(r(Q, Not, La, _, _, _), Rows), \+ get_assoc(Q, AOeuvres, _), memberchk(La, [fr, en]), notation_dans_divisions(Not) ), Qr0),
    sort(Qr0, Qr),
    aggregate_all(count, ( member(Q, Qr), get_assoc(Q, AClElem, _), \+ get_assoc(Q, ASujets, _) ), FauteDeClasse),
    aggregate_all(count, ( member(Q, Qr), \+ get_assoc(Q, AClElem, _) ), SansP31),
    aggregate_all(count, ( member(Q, EO), get_assoc(Q, ASujets, _) ), SujetEtOeuvre),
    findall(C-Q, ( member(Q, Qg), get_assoc(Q, AClElem, Cs), member(C, Cs), get_assoc(C, ACS, _) ), CQ0),
    sort(CQ0, CQ), pairs_keys(CQ, CsK), clumped(CsK, PC),
    Rc = c{exclus_faute_de_classe: FauteDeClasse, exclus_sans_p31: SansP31, sujet_et_oeuvre: SujetEtOeuvre, gardes_par_classe_sujet: obj(PC)}.

% les éléments-œuvres qui avaient au moins une ligne autrement retenue (fr/en, dans les divisions) : ceux que le filtre a réellement écartés
elements_oeuvres_retenus(Rows, AOeuvres, EO) :-
    findall(Q, ( member(r(Q, Not, La, _, _, _), Rows), get_assoc(Q, AOeuvres, _), memberchk(La, [fr, en]), notation_dans_divisions(Not) ), Qs0),
    sort(Qs0, EO).

% etat_classes(+Rows, -Etat) : ce que l'extrait dit de `classes`, écrit au manifeste
etat_classes(Rows, obj([champ-Champ, lignes_avec_classes-NAvec, lignes_sans_classes-NSans])) :-
    aggregate_all(count, ( member(r(_, _, _, _, _, Cl), Rows), Cl \== absent ), NAvec),
    aggregate_all(count, member(r(_, _, _, _, _, absent), Rows), NSans),
    (   NAvec == 0 -> Champ = "absent : aucune ligne ne porte `classes` (aucun élément-œuvre n'a pu être exclu)"
    ;   NSans == 0 -> Champ = "présent sur toutes les lignes"
    ;   Champ = "présent sur certaines lignes seulement"
    ).

valider_ligne_l2(F, ligne(N, V), r(Qid, Not, La, Type, Lib, Classes)) :-
    (   is_dict(V), forall(member(K, [qid, notation, langue, libelle, type]), ( get_dict(K, V, X), string(X), X \== "" ))
    ->  true
    ;   throw(error(domain_error(ligne_l2, V), context(lire_l2/4, F:N)))
    ),
    (   re_match("^Q[0-9]+$", V.qid) -> true ; throw(error(domain_error(qid, V.qid), context(lire_l2/4, F:N))) ),
    (   memberchk(V.type, ["label", "alias"]) -> true ; throw(error(domain_error(type_label_ou_alias, V.type), context(lire_l2/4, F:N))) ),
    (   get_dict(classes, V, Cs0)
    ->  (   is_list(Cs0), forall(member(C, Cs0), ( string(C), re_match("^Q[0-9]+$", C) ))
        ->  maplist([S, A]>>atom_string(A, S), Cs0, Cs1), sort(Cs1, Classes)
        ;   throw(error(domain_error(classes_liste_de_qid, Cs0), context(lire_l2/4, F:N)))
        )
    ;   Classes = absent
    ),
    split_string(V.notation, "", " \t", [Not0]), atom_string(Not, Not0),
    split_string(V.libelle, "", " \t", [Lib]),
    atom_string(Qid, V.qid), atom_string(Type, V.type), atom_string(La, V.langue),
    (   Lib == "" -> throw(error(domain_error(libelle_non_vide, V), context(lire_l2/4, F:N))) ; true ).

trier_ligne_l2(ANotations, AOeuvres, ASujets, r(Qid, Not, La, Type, Lib, _), acc(Es0, C0), acc(Es, C)) :-
    inc(C0, lues, C1),
    (   \+ memberchk(La, [fr, en]) -> inc(C1, langue, C), Es = Es0
    ;   \+ notation_dans_divisions(Not) -> inc(C1, hors_divisions, C), Es = Es0
    ;   get_assoc(Qid, AOeuvres, _) -> inc(C1, lignes_oeuvres, C), Es = Es0
    ;   ASujets \== null, \+ get_assoc(Qid, ASujets, _) -> inc(C1, sans_classe_sujet, C), Es = Es0      % D14 : règle positive
    ;   \+ get_assoc(Not, ANotations, _) -> inc(C1, absente_de_l1, C), Es = Es0          % D5 : L2 ne garde que des notations de L1
    ;   C = C1, Es = [l2(Qid, La, Type, Lib, Not)|Es0]
    ).

% --- L1v (§ 7 ter, D18) ----------------------------------------------------------------------------------------------------------

entete_l1v(["notation", "langue", "forme", "libelle_source", "classe", "fondement", "version_iconclass"]).

% lire_variantes(+Fichier, +Commit, +NotationsL1, +Defauts, -Variantes) : Fichier = null : aucune (Variantes = aucune). Sinon
% Variantes = variantes(Info, Gardees, Ignorees, NLues) : Gardees = [v(Ligne, Langue, Forme, Notation)] dans l'ordre du fichier,
% Ignorees = [i(Ligne, Notation, Langue, Motif)], Motif ∈ notation_absente_de_l1 | libelle_exclu_par_defaut (dans cet ordre : une notation
% est absente de L1 si aucune langue ne la porte, avant exclusion, comme pour L2 ; l'exclusion porte sur le couple notation × langue).
% Le numéro de ligne est celui du fichier (l'en-tête est la ligne 1). Aucun repli : toute anomalie lève une erreur.
lire_variantes(null, _, _, _, aucune) :- !.
lire_variantes(F, Commit, NotationsL1, Defauts, variantes(Info, Gardees, Ignorees, NLues)) :-
    (   exists_file(F) -> true ; existence_error(file, F) ),
    (   Commit == null
    ->  throw(error(existence_error(commit_iconclass, F),
                    context(construire_table/1, 'sans commit de L1, la version de L1v ne peut pas être vérifiée : donner --commit-iconclass')))
    ;   true
    ),
    string_concat("iconclass/data@", Commit, Version),
    sha256_fichier(F, Sha),
    absolute_file_name(F, Abs0, [file_type(regular)]), atom_string(Abs0, Abs),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes_tsv(S, Lignes), close(S)),
    entete_l1v(Entete),
    (   Lignes = [Tete|Corps], split_string(Tete, "\t", "", Entete) -> true
    ;   throw(error(syntax_error(entete_l1v), context(construire_table/1, F)))
    ),
    (   Corps == [] -> throw(error(existence_error(variantes_l1v, F), context(construire_table/1, 'ressource L1v sans aucune ligne'))) ; true ),
    foldl(valider_ligne_l1v(F, Version), Corps, Rows, 2, _),
    refuser_les_doublons(F, Rows),
    ensemble_en_arbre(NotationsL1, ANotations),
    ensemble_en_arbre(Defauts, ADefauts),
    maplist(classer_variante(ANotations, ADefauts), Rows, Classees),
    findall(v(L, La, Forme, N), member(gardee(L, La, Forme, N), Classees), Gardees),
    findall(i(L, N, La, Motif), member(ignoree(L, N, La, Motif), Classees), Ignorees),
    length(Rows, NLues),
    forall(member(i(L, N, La, Motif), Ignorees),
           format(user_error, "construire_table : avertissement : L1v ligne ~d ignorée (~w) : ~w ~w~n", [L, Motif, N, La])),
    Info = obj([fichier-Abs, sha256-Sha, version_iconclass-Version]).

lire_lignes_tsv(S, Ls) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ls = [] ; Ls = [L|Ls1], lire_lignes_tsv(S, Ls1) ).

valider_ligne_l1v(F, Version, Ligne, r(N, La, Forme, Not), N, N1) :-
    N1 is N + 1,
    (   split_string(Ligne, "\t", "", Champs), Champs = [Not0, La0, Forme, _Libelle, Classe, _Fondement, Ver],
        forall(member(C, Champs), ( C \== "", split_string(C, "", " \r", [C]) ))
    ->  true
    ;   erreur_l1v(sept_champs_non_vides, Ligne, F, N)
    ),
    (   re_match("^[0-9][^\\s|]*(?: [^|]*)?$", Not0) -> atom_string(Not, Not0) ; erreur_l1v(notation_l1v, Not0, F, N) ),
    (   memberchk(La0, ["fr", "en"]) -> atom_string(La, La0) ; erreur_l1v(langue_l1v, La0, F, N) ),
    (   Classe == "V" -> true ; erreur_l1v(classe_v, Classe, F, N) ),
    (   normaliser(Forme, norm(Norm, _, _, _)), Norm \== "" -> true ; erreur_l1v(forme_non_vide_apres_normalisation, Forme, F, N) ),
    (   Ver == Version -> true ; erreur_l1v(version_iconclass_l1, Ver, F, N) ).

erreur_l1v(Domaine, Valeur, F, N) :- throw(error(domain_error(Domaine, Valeur), context(construire_table/1, F:N))).

% doublon (§ 3 quater) : même (notation, langue, forme NORMALISÉE), quels que soient la casse, l'article initial ou le libellé source
refuser_les_doublons(F, Rows) :-
    findall((Not-La-Norm)-N, ( member(r(N, La, Forme, Not), Rows), normaliser(Forme, norm(Norm, _, _, _)) ), Ps0), msort(Ps0, Ps),
    (   append(_, [K-_, K-N2|_], Ps) -> erreur_l1v(ligne_l1v_unique, K, F, N2) ; true ).

classer_variante(ANotations, ADefauts, r(L, La, Forme, N), C) :-
    (   \+ get_assoc(N, ANotations, _) -> C = ignoree(L, N, La, notation_absente_de_l1)
    ;   get_assoc(N-La, ADefauts, _) -> C = ignoree(L, N, La, libelle_exclu_par_defaut)
    ;   C = gardee(L, La, Forme, N)
    ).

% manifeste_des_variantes(+Variantes, -PairesDesSources, -PairesDesComptes) : sans L1v, aucune clé (le manifeste est inchangé)
manifeste_des_variantes(aucune, [], []).
manifeste_des_variantes(variantes(Info, Gardees, Ignorees, NLues), [variantes_l1v-Info],
                        [ variantes_l1v-NG, variantes_l1v_lignes_lues-NLues,
                          variantes_l1v_ignorees-obj([ notation_absente_de_l1-NA, libelle_exclu_par_defaut-ND ]),
                          variantes_l1v_lignes_ignorees-Liste ]) :-
    length(Gardees, NG),
    aggregate_all(count, member(i(_, _, _, notation_absente_de_l1), Ignorees), NA),
    aggregate_all(count, member(i(_, _, _, libelle_exclu_par_defaut), Ignorees), ND),
    findall(obj([ligne-L, notation-N, langue-La, motif-M]), member(i(L, N, La, M), Ignorees), Liste).

% --- l'écriture -------------------------------------------------------------------------------------------------------------------

ecrire_table(Sortie, L1, L2, Persos, Refs, Variantes) :-
    directory_file_path(Sortie, 'table_sujets.pl', F),
    ecrire_fichier_atomique(F, ecrire_faits(L1, L2, Persos, Refs, Variantes)).

ecrire_faits(L1, L2, Persos, Refs, Variantes, O) :-
    format(O, "% Table des sujets déclarés (docs/CANAL_SUJETS.md, § 3) : fichier GÉNÉRÉ par oedipamaas/sujets/construire_table.pl ; ne pas le modifier.~n", []),
    format(O, "% libelle(Langue, Chaine, Notation)                          : L1, un libellé Iconclass (CC0)~n", []),
    format(O, "% libelle_wikidata(Qid, Langue, Type, Chaine, Notation)      : L2, un libellé ou alias Wikidata (CC0), Type : label | alias~n", []),
    format(O, "% personnage(Notation, Cle)                                  : un saint ou une sainte (11H(NOM), 11HH(NOM)) et son nom Iconclass~n", []),
    format(O, "% reference_notation(Livre, Chapitre, Versets, Notation, Langue, Libelle) : le libellé de la notation cite la référence~n~n", []),
    format(O, "table_sujets_format('1').~n~n", []),
    forall(member(l1(La, Lib, N), L1), ecrire_fait(O, libelle(La, Lib, N))),
    nl(O),
    forall(member(l2(Q, La, T, Lib, N), L2), ecrire_fait(O, libelle_wikidata(Q, La, T, Lib, N))),
    nl(O),
    forall(member(N-C, Persos), ecrire_fait(O, personnage(N, C))),
    nl(O),
    forall(member(r(Cle, Chap, Vers, N, La, Lib), Refs), ecrire_fait(O, reference_notation(Cle, Chap, Vers, N, La, Lib))),
    ecrire_variantes(Variantes, O).

% sans L1v, rien n'est ajouté au fichier (même octets qu'avant D18)
ecrire_variantes(aucune, _).
ecrire_variantes(variantes(_, Gardees, _, _), O) :-
    format(O, "~n% variante_iconclass(Ligne, Langue, Forme, Notation)            : L1v (D18), une variante de nom attestée par Iconclass ; Ligne : ligne de la ressource~n", []),
    forall(member(v(L, La, Forme, N), Gardees), ecrire_fait(O, variante_iconclass(L, La, Forme, N))).

ecrire_fait(O, F) :- write_term(O, F, [quoted(true), max_depth(0), spacing(next_argument)]), write(O, '.'), nl(O).
