/*  L'empreinte du code qui produit les fichiers de la base dépendants du code du dépôt, et le contrôle qui la compare au code chargé.

    Pourquoi. Trois fichiers de la base sont le produit d'un programme du dépôt, en chaîne : libelles_lus.pl (outils/definitions/
    lire_libelles.pl) -> definitions_index.pl (outils/definitions/compiler_definitions.pl) -> requetes_index.pl (outils/requetes/
    compiler_tout.pl). La sortie de chacun dépend du code qui le produit et de ses entrées ; ni l'empreinte du .qlf (oedipamaas.pl,
    charger_requetes/3) ni versions.regles ne le disaient : un index compilé par un code plus ancien, ou à partir de libellés lus par un
    code plus ancien, était servi en silence. Ici, chaque produit porte l'empreinte du code qui l'a produit et celle de ses entrées,
    et la commande compare le tout à ce qu'elle charge (docs/INSTALLATION.md, « La chaîne de la base »).

    Le fichier BASE/PRODUIT.code.empreinte (un terme, écrit par le programme producteur une fois le produit écrit) :
        code_produit(2, Produit, ShaProduit, Global, [fichier(Rel, Sha256), ...], [entree(Nom, Sha256), ...], [Param, ...])
      Produit     libelles_lus | definitions_index | requetes_index ;
      ShaProduit  le sha256 des octets de BASE/PRODUIT.pl que ce code a produit (lie l'empreinte à CE produit : un produit remplacé
                  par un autre est refusé) ;
      fichier/2   le sha256 de chaque fichier source du dépôt chargé par le programme producteur (source_file/1 à la fin du programme,
                  restreint au dépôt : aucune liste écrite à la main), plus les fichiers non Prolog que ce programme exécute et qu'il
                  déclare (le script de Stanza) ; Rel : le chemin relatif au dépôt ; triés par Rel ;
      entree/2    le sha256 de chaque fichier de la base que ce programme a chargé (source_file/1, restreint à la base : Nom relatif
                  à la base ; le .pl, ou à défaut le .qlf) : ses entrées, dont les produits amont de la chaîne ;
      Param       les paramètres qui changent la sortie sans changer le code (analyseur(stanza | udpipe1)) : à titre d'information ;
      Global      le sha256 du texte « produit, fichiers, entrées » de ce qui précède, dans l'ordre.

    Le contrôle ne recalcule pas l'ensemble des fichiers : il compare, un à un, les fichiers et les entrées enregistrés au dépôt et à la
    base courants. Un fichier ajouté au programme producteur l'est par une directive d'un fichier déjà dans la liste, que ce changement
    modifie aussi : détecté. Aucune erreur n'est avalée : un fichier illisible lève l'erreur, un fichier absent est dit « absent ».
    Les entrées des produits aval comprennent les produits amont : un produit amont reconstruit sans son aval est détecté (entrée
    modifiée), et le contrôle des trois maillons à chaque lancement vérifie ainsi la chaîne entière.

    Un produit annexe, noms_joints_index.pl (le lexique des noms joints, outils/noms_joints/construire_noms_joints.pl), porte la même
    empreinte : il ne dépend d'aucun maillon, mais definitions_index et requetes_index le lisent (il est dans leurs entrées : le changer
    les périme), et controler_chaine/3 le contrôle quand il est dans la base.

    controler_produit(+Base, +Racine, +Produit, -Verdict)
        Verdict : ok | perime(Raison), avec Raison :
          sans_empreinte_de_code           le produit n'en porte pas (un produit antérieur à ce contrôle) ;
          empreinte_illisible              le fichier ne se lit pas comme code_produit/7 de version 2 (ou est celui d'un autre produit) ;
          empreinte_incoherente            Global ne correspond pas à son contenu (empreinte altérée) ;
          produit_remplace                 ShaProduit n'est pas celui de PRODUIT.pl ;
          registre_ajoute                  la base a un registre des défauts (BASE/defauts_ressource.pl) que l'index (requetes_index) n'a pas lu
                                           (il n'est pas dans ses entrées : compilé sans registre, ou avant C14) : il faut recompiler (C14 ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8) ;
          differences(Liste)               Liste : [Nom-Etat], Etat : modifie | absent ; Nom : « Rel » d'un fichier du dépôt, ou
                                           « base:Nom » d'une entrée ; triée.
    controler_chaine(+Base, +Racine, -Maillons)
        Maillons : [Produit-Raison] des produits périmés, l'annexe puis les maillons dans l'ordre de la chaîne ([] : tout est à jour).
        Un produit absent de la base n'est pas un maillon périmé : il n'est pas chargé, et la chaîne s'arrête à lui. Un fichier commun à
        plusieurs produits (le code, les produits, les entrées de la base) n'est haché qu'une fois par contrôle ; les empreintes ainsi
        retenues ne vivent que le temps de ce contrôle (aucune n'est gardée d'un appel à l'autre : un fichier modifié est vu au contrôle
        suivant).  */
:- module(empreinte_code, [ racine_du_depot/1,           % -Racine : le dossier du dépôt (celui qui contient oedipamaas/socle)
                            chaine_de_la_base/1,          % -[Produit] : les maillons, dans l'ordre de production
                            fichiers_du_code/3,           % +Racine, +Extras, -[Rel-Sha256] : les fichiers du dépôt chargés (source_file/1)
                            entrees_de_base/2,            % +Base, -[Nom-Sha256] : les fichiers de la base chargés (source_file/1)
                            empreinte_globale/2,          % +[Cle-Sha256], -Global
                            ecrire_empreinte_produit/6,   % +Base, +Produit, +Racine, +Fichiers, +Entrees, +Params
                            ecrire_empreinte_du_programme/4, % +Base, +Produit, +Extras, +Params : ce que fait chaque programme producteur
                            controler_produit/4,          % +Base, +Racine, +Produit, -Verdict
                            controler_chaine/3,           % +Base, +Racine, -[Produit-Raison]
                            fichier_empreinte_produit/3,  % +Base, +Produit, -Chemin
                            sha256_fichier/2,             % +Fichier, -Sha256 (les octets)
                            texte_du_refus/3,             % +Base, +[Produit-Raison], -Texte
                            maillons_en_chaine/2,         % +[Produit-Raison], -Chaine (courte : la marque des résultats)
                            paliers_de_l_environnement/1,  % -[Palier] : OEDIPAMAAS_NECESSAIRE_PALIERS validée (necessaire_separee.pl)
                            controler_coordination_du_produit/2 % +Base, +Produit : le produit a été construit avec le réglage de ce processus
                          ]).
:- encoding(utf8).
:- use_module(library(crypto)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(yall)).
:- use_module(option_fermee).

% les maillons de la chaîne, dans l'ordre : chacun a pour entrées celles des précédents
chaine_de_la_base([libelles_lus, definitions_index, requetes_index]).

% typage_libelles (la ressource des domaines des mots des libellés, outils/typage/calculer_typage.pl ;
% docs/ETAPE2_SENS_LIBELLES.md, § 6.2) porte la même empreinte ; il n'est pas encore un maillon de la chaîne contrôlée à
% chaque lancement (rien ne le lit : le branchement attend l'étape 1), il est contrôlé par son lecteur (typage_ressource)
% rangs_sens (l'index des rangs de sens, outils/preference/construire_rangs.pl ; docs/POLITIQUE_PREFERENCE.md, § 7.7) porte la même
% empreinte, mais il n'est PAS un maillon de la chaîne : il n'est contrôlé que par la politique qui le demande (preference.pl), jamais
% par controler_chaine/3
fichier_empreinte_produit(Base, Produit, F) :-
    parmi([libelles_lus, definitions_index, requetes_index, rangs_sens, noms_joints_index, typage_libelles], Produit),
    atom_concat(Produit, '.code.empreinte', N), directory_file_path(Base, N, F).

fichier_du_produit(Base, Produit, F) :- atom_concat(Produit, '.pl', N), directory_file_path(Base, N, F).

% la racine du dépôt : deux dossiers au-dessus de ce fichier (oedipamaas/socle/empreinte_code.pl)
racine_du_depot(Racine) :-
    module_property(empreinte_code, file(F)),
    file_directory_name(F, Socle), file_directory_name(Socle, Pkg), file_directory_name(Pkg, Racine).

sha256_fichier(F, H) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]).

% fichiers_du_code(+Racine, +Extras, -Fichiers) : chaque fichier source chargé dans ce processus, sous Racine, avec son sha256, plus les
% Extras (chemins relatifs de fichiers non Prolog que le programme exécute) ; trié par chemin relatif. Une liste vide est une erreur :
% l'empreinte d'un code qui n'a rien chargé ne protège de rien.
fichiers_du_code(Racine, Extras, Fichiers) :-
    must_be(atom, Racine), must_be(list(atom), Extras),
    atom_concat(Racine, '/', Prefixe),
    findall(Rel-H,
            ( source_file(F), atom_concat(Prefixe, Rel, F), file_name_extension(_, pl, Rel), sha256_fichier(F, H) ),
            Ps0),
    findall(Rel-H, ( member(Rel, Extras), directory_file_path(Racine, Rel, F), sha256_fichier(F, H) ), Es),
    append(Ps0, Es, Ps1), sort(Ps1, Fichiers),
    (   Fichiers == []
    ->  throw(error(existence_error(fichiers_du_code, Racine),
                    context(fichiers_du_code/3, 'aucun fichier source du dépôt n''est chargé : rien à empreindre')))
    ;   true
    ).

% entrees_de_base(+Base, -Entrees) : chaque fichier source chargé dans ce processus sous la base, par son nom relatif : le .pl s'il existe
% (les .qlf en sont dérivés), sinon le .qlf ; trié. Les entrées sont les fichiers que le programme a lus, pas ceux qu'il a écrits.
entrees_de_base(Base, Entrees) :-
    must_be(atom, Base),
    absolute_file_name(Base, BaseAbs, [file_type(directory)]),
    atom_concat(BaseAbs, '/', Prefixe),
    findall(Nom-H,
            ( source_file(F), atom_concat(Prefixe, Nom, F), \+ sub_atom(Nom, _, _, _, '/'),
              entree_hachee(F, H) ),
            Es0),
    sort(Es0, Entrees).

entree_hachee(F, H) :-
    (   exists_file(F) -> sha256_fichier(F, H)
    ;   file_name_extension(Racine, pl, F), file_name_extension(Racine, qlf, Q), exists_file(Q), sha256_fichier(Q, H)
    ).

empreinte_globale(Paires, Global) :-
    must_be(list, Paires),
    foldl([R-H, A0, A]>>format(string(A), "~s~w\t~w~n", [A0, R, H]), Paires, "", Texte),
    crypto_data_hash(Texte, Global, [algorithm(sha256), encoding(utf8)]).

% ce que Global couvre : le produit, les fichiers du code, les entrées
global_du_produit(ShaProduit, Fichiers, Entrees, Global) :-
    findall(K-H, ( member(N-H, Entrees), atom_concat('base:', N, K) ), Es),
    append([[produit-ShaProduit], Fichiers, Es], Paires),
    empreinte_globale(Paires, Global).

% ecrire_empreinte_produit(+Base, +Produit, +Racine, +Fichiers, +Entrees, +Params) : après l'écriture de BASE/PRODUIT.pl ; écrit sous un
% nom temporaire puis renomme
ecrire_empreinte_produit(Base, Produit, Racine, Fichiers, Entrees, Params) :-
    must_be(atom, Base), must_be(atom, Racine), must_be(list, Fichiers), must_be(list, Entrees), must_be(list, Params),
    ( Fichiers \== [] -> true ; domain_error(liste_non_vide, Fichiers) ),
    fichier_du_produit(Base, Produit, Src),
    (   exists_file(Src) -> true
    ;   throw(error(existence_error(file, Src), context(ecrire_empreinte_produit/6, 'écrire le produit avant son empreinte')))
    ),
    sha256_fichier(Src, ShaProduit),
    global_du_produit(ShaProduit, Fichiers, Entrees, Global),
    maplist([R-H, fichier(R, H)]>>true, Fichiers, Fs),
    maplist([N-H, entree(N, H)]>>true, Entrees, Es),
    fichier_empreinte_produit(Base, Produit, F),
    current_prolog_flag(pid, Pid), format(atom(Tmp), "~w.~w.tmp", [F, Pid]),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]),
                       format(S, "~q.~n", [code_produit(2, Produit, ShaProduit, Global, Fs, Es, Params)]), close(S)),
    rename_file(Tmp, F).

% ecrire_empreinte_du_programme(+Base, +Produit, +Extras, +Params) : à la fin d'un programme producteur, une fois BASE/PRODUIT.pl écrit :
% les fichiers du dépôt qu'il a chargés (et les Extras, non Prolog, qu'il exécute), les fichiers de la base qu'il a lus (sauf son propre
% produit), l'empreinte écrite ; le nombre de fichiers et l'empreinte globale sur la sortie d'erreur
ecrire_empreinte_du_programme(Base, Produit, Extras, Params) :-
    racine_du_depot(Racine),
    fichiers_du_code(Racine, Extras, Fichiers),
    entrees_de_base(Base, Entrees0), atom_concat(Produit, '.pl', Propre),
    exclude(entree_de_nom(Propre), Entrees0, Entrees),
    ecrire_empreinte_produit(Base, Produit, Racine, Fichiers, Entrees, Params),
    length(Fichiers, NF), length(Entrees, NE), fichier_du_produit(Base, Produit, Src), sha256_fichier(Src, Sha),
    format(user_error, "empreinte du code de ~w : ~d fichiers, ~d entrées de la base ; produit ~w~n", [Produit, NF, NE, Sha]).
entree_de_nom(Nom, N-_) :- N == Nom.

controler_produit(Base, Racine, Produit, Verdict) :-
    empty_assoc(H0),
    controler_produit_retenu(Base, Racine, Produit, V, H0, _),
    Verdict = V.

% Hs0, Hs : les empreintes (Fichier -> Sha256) déjà calculées pendant le contrôle en cours
controler_produit_retenu(Base, Racine, Produit, Verdict, Hs0, Hs) :-
    must_be(atom, Base), must_be(atom, Racine),
    fichier_empreinte_produit(Base, Produit, F),
    fichier_du_produit(Base, Produit, Src),
    (   \+ exists_file(F) -> Verdict = perime(sans_empreinte_de_code), Hs = Hs0
    ;   catch(lire_terme(F, T), error(syntax_error(_), _), T = illisible), nonvar(T),
        T = code_produit(2, Produit, ShaEnr, Global, Fs, Es, Ps),
        atom(ShaEnr), atom(Global), is_list(Ps), is_list(Fs), maplist(fichier_bien_forme, Fs), is_list(Es), maplist(entree_bien_formee, Es)
    ->  pairs_fichiers(Fs, FPs), pairs_entrees(Es, EPs),
        (   global_du_produit(ShaEnr, FPs, EPs, G1), G1 \== Global -> Verdict = perime(empreinte_incoherente), Hs = Hs0
        ;   sha256_une_fois(Src, Sha, Hs0, Hs1),
            (   Sha \== ShaEnr -> Verdict = perime(produit_remplace), Hs = Hs1
            ;   foldl(fichier_different(Racine), FPs, Ls1, Hs1, Hs2),
                foldl(entree_differente(Base), EPs, Ls2, Hs2, Hs),
                append(Ls1, Ds1), append(Ls2, Ds2),
                append(Ds1, Ds2, Ds0), sort(Ds0, Ds),
                (   Ds \== [] -> Verdict = perime(differences(Ds))
                ;   parametre_perime(Produit, Ps, P) -> Verdict = perime(parametre(P))
                ;   Produit == requetes_index, registre_present(Base), \+ memberchk('defauts_ressource.pl'-_, EPs) -> Verdict = perime(registre_ajoute)
                ;   Verdict = ok
                )
            )
        )
    ;   Verdict = perime(empreinte_illisible), Hs = Hs0
    ).

% controler_chaine(+Base, +Racine, -Maillons) : les produits présents dans la base et périmés : le lexique des noms joints, puis les
% maillons dans l'ordre de la chaîne
controler_chaine(Base, Racine, Maillons) :-
    chaine_de_la_base(Chaine),
    empty_assoc(Hs0),                                           % les empreintes de ce contrôle, et de lui seul
    foldl(controler_maillon(Base, Racine), [noms_joints_index|Chaine], Ls, Hs0, _),
    append(Ls, Maillons).

% [Produit-Raison] si le maillon est présent et périmé, [] sinon
controler_maillon(Base, Racine, P, Ls, Hs0, Hs) :-
    fichier_du_produit(Base, P, Src),
    (   exists_file(Src)
    ->  controler_produit_retenu(Base, Racine, P, Verdict, Hs0, Hs),
        ( Verdict = perime(R) -> Ls = [P-R] ; Ls = [] )
    ;   Ls = [], Hs = Hs0
    ).

sha256_une_fois(F, Sha, Hs0, Hs) :-
    (   get_assoc(F, Hs0, Sha0) -> Sha = Sha0, Hs = Hs0
    ;   sha256_fichier(F, Sha), put_assoc(F, Hs0, Sha, Hs)
    ).

registre_present(Base) :- directory_file_path(Base, 'defauts_ressource.pl', F), exists_file(F).

lire_terme(F, T) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)).
fichier_bien_forme(fichier(R, H)) :- atom(R), atom(H).
entree_bien_formee(entree(N, H)) :- atom(N), atom(H).
pairs_fichiers(Fs, Ps) :- maplist([fichier(R, H), R-H]>>true, Fs, Ps).
pairs_entrees(Es, Ps) :- maplist([entree(N, H), N-H]>>true, Es, Ps).

% [Rel-Etat] si le fichier du dépôt diffère de l'empreinte enregistrée, [] sinon
fichier_different(Racine, Rel-Sha, Ds, Hs0, Hs) :-
    directory_file_path(Racine, Rel, F),
    (   \+ exists_file(F) -> Ds = [Rel-absent], Hs = Hs0
    ;   sha256_une_fois(F, H, Hs0, Hs), difference(H, Sha, Rel, Ds)
    ).

% de même pour une entrée de la base, nommée « base:Nom »
entree_differente(Base, Nom-Sha, Ds, Hs0, Hs) :-
    directory_file_path(Base, Nom, F),
    atom_concat('base:', Nom, N),
    (   exists_file(F) -> sha256_une_fois(F, H, Hs0, Hs), difference(H, Sha, N, Ds)
    ;   file_name_extension(R0, pl, F), file_name_extension(R0, qlf, Q), exists_file(Q)
    ->  sha256_une_fois(Q, H, Hs0, Hs), difference(H, Sha, N, Ds)
    ;   Ds = [N-absent], Hs = Hs0
    ).

difference(H, Sha, Nom, Ds) :- ( H == Sha -> Ds = [] ; Ds = [Nom-modifie] ).

% texte_du_refus(+Base, +Maillons, -Texte) : le message d'un refus, avec les maillons, les fichiers nommés et la commande de reconstruction
texte_du_refus(Base, Maillons, Texte) :-
    must_be(list, Maillons),
    findall(L, ( member(P-R, Maillons), raison_en_texte(P, R, T), format(string(L), "~w.pl : ~s", [P, T]) ), Ls),
    atomic_list_concat(Ls, " ; ", Liste),
    ( coordination_demandee -> Option = ' --coordination-classes' ; Option = '' ),
    format(string(Texte),
           "la chaîne de la base (~w) n'a pas été produite par le code chargé : ~w. La reconstruire : swipl outils/base/reconstruire_chaine.pl ~w~w (docs/INSTALLATION.md ; quelques minutes, davantage si les libellés sont à relire ; ajouter --sans-registre pour une base sans registre des défauts, C14). Pour une expérience seulement, OEDIPAMAAS_INDEX_PERIME=accepter la laisse servir ; la sortie porte alors versions.reglages.index_perime.",
           [Base, Liste, Base, Option]).

raison_en_texte(P, sans_empreinte_de_code, T) :-
    format(string(T), "il ne porte aucune empreinte du code qui l'a produit (~w.code.empreinte absent : un produit antérieur à ce contrôle)", [P]).
raison_en_texte(P, empreinte_illisible, T) :- format(string(T), "son empreinte du code (~w.code.empreinte) est illisible", [P]).
raison_en_texte(P, empreinte_incoherente, T) :- format(string(T), "son empreinte du code (~w.code.empreinte) est incohérente (altérée)", [P]).
raison_en_texte(P, absent_de_la_base, T) :- format(string(T), "~w.pl est absent de la base", [P]).
raison_en_texte(_, produit_remplace, "son empreinte du code est celle d'un autre fichier (le produit a été remplacé depuis sa production)").
raison_en_texte(_, parametre(coordination_classes(Attendu)), T) :- !,
    texte_de_coordination(Attendu, T).
raison_en_texte(_, parametre(P), T) :-
    format(string(T), "il a été produit avec un autre réglage que celui du code chargé (~w ; OEDIPAMAAS_NECESSAIRE_PALIERS)", [P]).
raison_en_texte(P, registre_ajoute, T) :-
    format(string(T), "~w.pl n'a pas lu le registre des défauts de la ressource (defauts_ressource.pl n'est pas dans ses entrées : compilé sans registre, ou avant C14) et la base l'a maintenant", [P]).
raison_en_texte(_, differences(Ds), Texte) :-
    findall(L, ( member(R-E, Ds), format(string(L), "~w (~w)", [R, E]) ), Ls),
    atomic_list_concat(Ls, ', ', Liste),
    format(string(Texte), "le code ou les entrées ont changé depuis sa production : ~w", [Liste]).

% maillons_en_chaine(+Maillons, -Chaine) : la forme courte, sans phrase : « libelles_lus : sans_empreinte_de_code ; definitions_index :
% a.pl (modifie), base:b.pl (absent) » (la marque versions.reglages.index_perime des résultats obtenus par dérogation)
maillons_en_chaine(Maillons, Chaine) :-
    must_be(list, Maillons),
    findall(L, ( member(P-R, Maillons), raison_courte(R, T), format(string(L), "~w : ~w", [P, T]) ), Ls),
    atomic_list_concat(Ls, ' ; ', Chaine0), atom_string(Chaine0, Chaine).

raison_courte(differences(Ds), T) :- !,
    findall(L, ( member(R-E, Ds), format(string(L), "~w (~w)", [R, E]) ), Ls), atomic_list_concat(Ls, ', ', T).
raison_courte(R, R).

% --- Les paramètres de production que le code chargé attend (compilation séparée de la nécessaire, SPEC_F5A) ------------------------
%
% Le palier de la compilation séparée de la condition nécessaire change requetes_index.pl sans changer un seul fichier source : il est écrit
% dans les paramètres de l'empreinte (compiler_tout.pl) et un index produit avec un autre palier est périmé (perime(parametre(P))).

% L'option --coordination-classes (coordination_classes.pl), désactivée par défaut, change definitions_index.pl et requetes_index.pl sans
% changer un fichier source : compiler_definitions.pl et compiler_tout.pl écrivent le paramètre coordination_classes quand elle est active.
% Un produit construit avec l'option est périmé sans elle, et l'inverse : parametre(coordination_classes(Attendu)).
parametre_perime(Produit, Ps, coordination_classes(Attendu)) :-
    memberchk(Produit, [definitions_index, requetes_index]),
    ( coordination_demandee -> Attendu = true ; Attendu = false ),
    ( memberchk(coordination_classes, Ps) -> Trouve = true ; Trouve = false ),
    Trouve \== Attendu, !.
% compiler_tout.pl n'écrit paliers(Ps) que si le palier n'est pas le défaut [p1] : un paramètre absent vaut [p1].
parametre_perime(requetes_index, Ps, paliers(Attendus)) :- !,
    paliers_de_l_environnement_ou_drapeau(Attendus),
    (   memberchk(paliers(Trouves), Ps) -> true ; Trouves = [p1] ),
    Trouves \== Attendus.

% le drapeau posé par coordination_classes.pl (absent si ce module n'est pas chargé). Lu ici sans dépendre de ce module : le noyau charge
% empreinte_code.pl (preference.pl) et ne doit charger ni le registre de renforcement ni l'analyse corrigée (docs/NOYAU.md, indépendance).
coordination_demandee :- current_prolog_flag(oedipamaas_coordination_classes, true).

paliers_de_l_environnement_ou_drapeau(Ps) :-
    (   current_prolog_flag(necessaire_paliers, Ps0) -> Ps = Ps0 ; paliers_de_l_environnement(Ps) ).

% paliers_de_l_environnement(-Paliers) : OEDIPAMAAS_NECESSAIRE_PALIERS : absente = [p1] ; vide = [] (règle désactivée) ; « p1 » ; toute
% autre valeur lève domain_error(necessaire_paliers, Valeur) (jamais une règle coupée en silence)
paliers_de_l_environnement(Ps) :-
    (   getenv('OEDIPAMAAS_NECESSAIRE_PALIERS', V)
    ->  split_string(V, ", ", " ", Ps0), exclude(==(""), Ps0, Ps1), findall(A, ( member(S, Ps1), atom_string(A, S) ), Ps),
        (   forall(member(A, Ps), memberchk(A, [p1])) -> true ; domain_error(necessaire_paliers, V) )
    ;   Ps = [p1]
    ).

texte_de_coordination(true, "il a été produit sans l'option --coordination-classes, qui est demandée (le reconstruire avec l'option, ou retirer l'option)").
texte_de_coordination(false, "il a été produit avec l'option --coordination-classes, qui n'est pas demandée (le reconstruire sans elle, ou la demander)").

% controler_coordination_du_produit(+Base, +Produit) : pour un programme qui lit un produit sans contrôler la chaîne (calculer_typage.pl) :
% le paramètre coordination_classes de son empreinte doit être celui du processus. Sans empreinte : accepté sans l'option (comme avant),
% refusé avec elle (rien ne dit alors que le produit a été construit avec). Une empreinte illisible est une erreur.
controler_coordination_du_produit(Base, Produit) :-
    must_be(atom, Base), parmi([definitions_index, requetes_index], Produit),
    fichier_empreinte_produit(Base, Produit, F),
    (   exists_file(F)
    ->  lire_terme(F, T),
        (   nonvar(T), T = code_produit(2, Produit, _, _, _, _, Ps), is_list(Ps) -> true ; domain_error(empreinte_de_code, F) )
    ;   Ps = []
    ),
    (   parametre_perime(Produit, Ps, coordination_classes(Attendu))
    ->  texte_de_coordination(Attendu, Texte),
        throw(error(domain_error(coordination_classes_du_produit(Produit), Base), context(controler_coordination_du_produit/2, Texte)))
    ;   true
    ).
