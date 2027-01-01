/*  Lot D0, partie titre (décision F-37 = Q-R1, option a) : un titre est une DÉCLARATION, hors du processus de figure du noyau.

    SPÉCIFICATION (fait foi) : /home/user/scratch/orchestrateur_d0/SPEC_D0_TITRE.md, notée « SPEC » ci-dessous : R1 (texte de figure), R2
    (déclaration de titre), R3 (aucune analyse du titre : ni lecture, ni assertion, ni requalification), R4 (la déclaration, rendue telle
    quelle dans un champ ADDITIF, absent sans titre), R5 (document sans texte de figure), R6 (équivalence de la sortie de figure avec et
    sans titre, en calcul complet et sous budget ; R3 sous délai), R7 (empreintes d'entrée), les invariants (sortie d'un document sans
    titre inchangée octet pour octet) et le hors-périmètre (chemin historique, autres genres non descriptifs : leur comportement ne change
    pas) ; l'AMENDEMENT A1 (V1 protocole 1.4, V2 genre de lecture, V3 titre_texte, C1 à C10). Les valeurs attendues viennent de ce texte et du protocole (docs/INTEGRATION_NOYAU.md, § 3), jamais de la sortie du moteur. Ce
    que le fichier lit du code : les noms et les formats (la commande, ses options, les clés de la sortie, oedipamaas:texte_et_titre/3,
    assertions:valider/2, protocole:valider_sortie/2). Le prédicat exporté oedipamaas:texte_et_titre/3 n'est PAS testé directement : il sert aussi
    la baseline historique, que la SPEC laisse inchangée (hors périmètre) ; ce qui est dit du texte de figure (R1) est observé par ce qui atteint
    le lecteur (journal d'UDPipe) et par la sortie.

    CE QUI DÉPEND DU NOM DU CHAMP DE DÉCLARATION (SPEC R4, R5 : la forme est laissée à l'implémenteur) est isolé dans la section
    « LA DÉCLARATION » plus bas (forme fixée par A1 : declarations.titre, declarations.titre_texte, figure == "sans_description", et le compteur du manifeste,
    dont le nom n'est pas fixé). Un champ ADDITIF est tout champ de premier niveau d'une ligne de sortie qui n'était pas dans la sortie d'avant
    (cles_d_avant/1). Les comparaisons de la déclaration sont des égalités exactes (revue C6).

    PRÉREQUIS (comme tests/plunit/test_inv_nec_chaine_ci.pl et tests/test_chaine_ci.py). Les groupes qui lancent la commande demandent la base
    de la CI (OEDIPAMAAS_CI_BASE : outils/ci/construire_base_ci.sh, sur extraits), UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) et swipl.
    OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un ÉCHEC. Sans elle, les groupes sont SAUTÉS, avec un message sur la sortie d'erreur
    (jamais en silence). Une base périmée (index_perime : le code a changé depuis sa
    construction) est refusée par la commande, code 2, sauf OEDIPAMAAS_INDEX_PERIME=accepter dans l'environnement (une expérience locale :
    ce fichier ne la pose jamais lui-même ; elle ajoute versions.reglages.index_perime, exclu des comparaisons figées).

    GRAINES (propriété générale R6 sur des documents tirés) : graine fixée 20261218 ; graine variable : OEDIPAMAAS_GRAINE_D0=<entier>
    (le test « graine variable » ne tourne que si la variable est posée ; la graine employée est écrite sur la sortie d'erreur, pour
    rejouer un échec). Nombre de paires tirées : OEDIPAMAAS_CAS_D0 (6 par défaut).

    SORTIE FIGÉE (invariant « sans titre, sortie inchangée »). donnees_d0_titre/sans_titre.entree.jsonl (30 documents sans titre : les dix
    descriptions de tests/donnees_ci/textes, des genres cartel, notice, inconnu, savant, un texte sans genre, le champ description,
    des espaces de bord, des champs titre vides, une option diagnostic, des budgets 5, 20, 40, et quatre entrées en erreur) ;
    donnees_d0_titre/sans_titre.attendu_16e54e6.pl : empreintes de leur sortie, CALCULÉES SUR LA BASE 16e54e6 (origin/main avant ce lot, à
    la date du 18/12/2026) avec une base de CI construite par le script de cette même base, deux fois (identiques hors couts_ms). La
    référence garde, par document, l'empreinte sha256 de chaque champ de premier niveau (et de chaque sous-champ de `versions`), en forme
    canonique (clés triées) : un écart dit quel champ a changé. Elle est régénérable seulement sur 16e54e6 : figer/2 (bas de ce fichier).
    CE GROUPE EST UN TEST D'ACCEPTATION DU LOT (A1, revue C4), non un invariant permanent : il ne tourne que si OEDIPAMAAS_D0_ACCEPTATION=1 (sans
    elle, il le dit sur la sortie d'erreur). La CI permanente a le test différentiel (groupe sans_titre_differentiel), qui ne dépend d'aucune empreinte figée.
    CHAMPS EXCLUS de la comparaison, et pourquoi : `couts_ms` (durées en ms, varient d'une exécution à l'autre : mesuré, c'est le seul champ
    qui varie) ; `protocole` (1.3 -> 1.5 : la référence date de la 1.3) ; `lecture` et `versions.marqueurs_recit` (champs de la 1.5) ; `versions.regles` (empreinte des sources du moteur : elle change avec tout changement de code, dont celui de ce lot) ;
    `versions.reglages.index_perime` (présent seulement si la base a été acceptée périmée par OEDIPAMAAS_INDEX_PERIME). Le reste, `versions`
    comprise, doit être inchangé.

    OBSERVER LA LECTURE ET LES ASSERTIONS (R3). Deux espions, posés par l'environnement du processus de la commande, sans toucher au code :
      - un faux UDPipe (script écrit dans un dossier temporaire par ce fichier) qui journalise le contenu des fichiers que le lecteur lui
        passe, puis exécute le vrai UDPipe : aucun texte de titre ne doit s'y trouver ;
      - donnees_d0_titre/espion_commande.pl : la commande, avec une enveloppe sur assertions:valider/2 (chaque liste d'assertions du
        noyau passe par elle) qui journalise sa taille et la présence d'une modalité `titre`, et, si ces prédicats existent, sur
        oedipamaas:texte_et_titre/3 et oedipamaas:dit_par_le_titre/3 (la fin du titre doit rester 0).
    Contrôles négatifs de ces espions : ils voient bien les descriptions (le journal d'UDPipe les contient ; assertions:valider/2 est
    appelé sur le lot de descriptions).

    OBSERVATION DU CONSTAT DE DÉPART (E1/O1) : avec la base de la CI (extraits, petite), « Le Sacrifice d'Isaac par Abraham » ne donne aucun
    code même avant ce lot (aucun nom d'Abraham dans l'extrait) ; les titres qui séparent le comportement d'avant de la SPEC sont d'autres
    titres, choisis pour cela (« Saint Jérôme et le lion », « Saint Georges et le dragon », ...). Le titre de la SPEC reste testé aussi.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(crypto)).
:- use_module(library(yall)).
:- encoding(utf8).

:- set_test_options([output(always)]).        % les messages de saut et la graine tirée sont écrits sur la sortie d'erreur, même si les tests réussissent

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
donnees(F, P) :- dossier_des_tests(D), directory_file_path(D, 'donnees_d0_titre', DD), directory_file_path(DD, F, P).
commande_pl(P) :- racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', P).

% ------------------------------------------------------------------------------------------------------------------
% LA DÉCLARATION : tout ce qui dépend de la forme du champ additif (SPEC R4, R5). C'est le seul endroit à ajuster.

% les clés de premier niveau d'une sortie d'AVANT ce lot (protocole 1.3, base 16e54e6, toutes lignes confondues, erreurs comprises)
cles_d_avant([codes, complet, complet_diagnostic, couts_ms, diagnostic, document, ecartes, erreur, interruption,
              interruption_diagnostique, protocole, qualification, raisonneur, versions, usages_filtres, historique]).

% champs_additifs(+Sortie, -Cles) : les clés de premier niveau de la ligne qui n'existaient pas avant, hors `lecture` (protocole 1.5, D0-b : le genre et le mode
% de la lecture, un champ de tout document du noyau qui a un texte de figure, qui ne dépend pas du titre)
champs_additifs(Sortie, Cles) :-
    dict_pairs(Sortie, _, Ps), pairs_keys(Ps, Ks), cles_d_avant(Av), subtract(Ks, [lecture|Av], Cles).

% valeurs_additives(+Sortie, -Valeurs) : les valeurs de ces champs
valeurs_additives(Sortie, Vs) :- champs_additifs(Sortie, Cs), findall(V, ( member(C, Cs), get_dict(C, Sortie, V) ), Vs).

% feuilles_texte(+Valeur, -Chaines) : toutes les chaînes d'une valeur JSON (dict, liste, chaîne)
feuilles_texte(V, [V]) :- string(V), !.
feuilles_texte(V, Ss) :- is_dict(V), !, dict_pairs(V, _, Ps), pairs_values(Ps, Vs), maplist(feuilles_texte, Vs, Sss), append(Sss, Ss).
feuilles_texte(V, Ss) :- is_list(V), !, maplist(feuilles_texte, V, Sss), append(Sss, Ss).
feuilles_texte(_, []).

% LA FORME FIXÉE PAR L'AMENDEMENT A1 (V3, R4, R5 ; docs/INTEGRATION_NOYAU.md, « Protocole 1.4 ») : `declarations: {titre: T}` (T : le champ `titre`, ou
% le `texte` de genre `titre`, espaces de bord retirés), plus `titre_texte` quand le champ `titre` ET un `texte` de genre `titre` existent et diffèrent après
% le retrait des espaces de bord ; `figure: "sans_description"` quand le document n'a pas de texte de figure. Les comparaisons sont des ÉGALITÉS EXACTES
% (revue C6 : plus de sous-chaîne).

declarations_de(Sortie, Decl) :- get_dict(declarations, Sortie, Decl), is_dict(Decl).

% declaration_titre(+Sortie, +Titre) : declarations.titre est exactement Titre
declaration_titre(Sortie, Titre) :- declarations_de(Sortie, D), get_dict(titre, D, V), V == Titre.
% declaration_titre_texte(+Sortie, +Texte) : declarations.titre_texte est exactement Texte
declaration_titre_texte(Sortie, Texte) :- declarations_de(Sortie, D), get_dict(titre_texte, D, V), V == Texte.
% sans_titre_texte(+Sortie) : declarations est présent et n'a pas titre_texte
sans_titre_texte(Sortie) :- declarations_de(Sortie, D), \+ get_dict(titre_texte, D, _).
% declarations_fermees(+Sortie) : declarations n'a que les clés titre et titre_texte
declarations_fermees(Sortie) :- declarations_de(Sortie, D), dict_pairs(D, _, Ps), pairs_keys(Ps, Ks), subtract(Ks, [titre, titre_texte], []).
% figure_sans_description(+Sortie) : figure vaut exactement "sans_description"
figure_sans_description(Sortie) :- get_dict(figure, Sortie, V), V == "sans_description".

% les noms ci-dessous gardent leur rôle de la première version du fichier ; ils sont maintenant exacts
declaration_contient(Sortie, Titre) :- declaration_titre(Sortie, Titre).
declaration_exacte(Sortie, Titre) :- declaration_titre(Sortie, Titre).

% les clés du manifeste d'AVANT ce lot (1.3) ; un compteur de documents sans description y est une clé de plus (C3 : « un compteur nommé »)
cles_manifeste_d_avant([codes, codes_appui_lexical_direct_sans_appui_lexical, codes_omis_par_usage, couts_ms, documents, duree_s, entree, erreurs,
                        incomplets, incomplets_diagnostiques, lignes_vides, protocole, raisonneur, sha256_sortie, versions,
                        documents_par_ancrage,        % le compteur de la 1.5 (D0-b), qui n'est pas celui des documents sans description
                        codes_par_categorie]).        % les comptes de la 1.10 (docs/INTEGRATION_NOYAU.md, « Protocole 1.10 »), non plus
% compteur_sans_description(+Manifeste, -N) : la valeur entière de la clé ajoutée au manifeste (le nom n'est pas fixé par l'amendement)
compteur_sans_description(M, N) :-
    dict_pairs(M, _, Ps), pairs_keys(Ps, Ks), cles_manifeste_d_avant(Av), subtract(Ks, Av, [K]), get_dict(K, M, N), integer(N).

% sans_additifs(+Sortie, -Reste) : la sortie privée de ses champs additifs ; sortie_de_figure/2 y retire aussi ce qui varie (coûts) ou n'est pas de figure
sans_additifs(Sortie, Reste) :- champs_additifs(Sortie, Cs), foldl([C, D0, D1]>>del(C, D0, D1), Cs, Sortie, Reste).

del(K, D0, D1) :- ( del_dict(K, D0, _, D1) -> true ; D1 = D0 ).

% ------------------------------------------------------------------------------------------------------------------
% la sortie de figure, ses comparaisons

% sortie_de_figure(+Sortie, -Figure) : la ligne sans champ additif, sans l'identifiant du document (deux documents comparés ont deux id) ni les durées
sortie_de_figure(Sortie, Figure) :-
    sans_additifs(Sortie, S1), del(document, S1, S2), del(couts_ms, S2, Figure).

% sortie_sans_id(+Sortie, -Reste) : pour {texte X, genre titre} contre {titre X}, tout est comparé, déclaration comprise
sortie_sans_id(Sortie, Reste) :- del(document, Sortie, S1), del(couts_ms, S1, Reste).

% sans_champ_du_temoin(+Attendu, +L0, -L) : protocole 1.9, `temoins[].champ` nomme le champ d'entrée d'où vient le texte analysé ("description" ou
% "texte" ; null pour une contrainte, sans passage). Deux écritures équivalentes d'un même document diffèrent donc là, et là seulement : la valeur est
% contrôlée (une autre que Attendu est un échec) puis retirée avant la comparaison.
sans_champ_du_temoin(Attendu, L0, L) :-
    (   get_dict(codes, L0, Cs0), is_list(Cs0) -> maplist(code_sans_champ(Attendu), Cs0, Cs), L1 = L0.put(codes, Cs) ; L1 = L0 ),
    (   get_dict(diagnostic, L1, D0), is_dict(D0), get_dict(preuves_avant_interruption, D0, Es0)       % les preuves d'un calcul interrompu
    ->  maplist(entree_sans_champ(Attendu), Es0, Es), L = L1.put(diagnostic, D0.put(preuves_avant_interruption, Es))
    ;   L = L1
    ).
entree_sans_champ(Attendu, E0, E) :-
    get_dict(preuves, E0, Ps0), maplist(preuve_sans_champ(Attendu), Ps0, Ps), E = E0.put(preuves, Ps).
code_sans_champ(Attendu, C0, C) :-
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_champ(Attendu), Ps0, Ps),
    C = C0.put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_champ(Attendu, P0, P) :-
    get_dict(temoins, P0, Ts0), Ts0 \== [], maplist(temoin_sans_champ(Attendu), Ts0, Ts),
    get_dict(meme_sens_suppose, P0, Ms0), maplist(meme_sens_sans_champ(Attendu), Ms0, Ms),       % la 1.11 reprend le champ du témoin
    P = P0.put(temoins, Ts).put(meme_sens_suppose, Ms).
meme_sens_sans_champ(Attendu, M0, M) :-
    get_dict(texte, M0, X0), get_dict(champ, X0, C), C == Attendu, del(champ, X0, X), M = M0.put(texte, X).
temoin_sans_champ(Attendu, T0, T) :-
    get_dict(champ, T0, C), ( C == Attendu -> true ; C == null, get_dict(type_appui, T0, "contrainte") ), del(champ, T0, T).

% cles_ecart(+A, +B, -Cles) : les clés de premier niveau dont les valeurs diffèrent (pour dire où est l'écart)
cles_ecart(A, B, Cles) :-
    dict_pairs(A, _, PA), dict_pairs(B, _, PB), pairs_keys(PA, KA), pairs_keys(PB, KB), union(KA, KB, Ks),
    include(cle_differe(A, B), Ks, Cles).
cle_differe(A, B, K) :- \+ ( get_dict(K, A, V), get_dict(K, B, W), V == W ).

% ------------------------------------------------------------------------------------------------------------------
% les prérequis, l'exécution de la commande

chaine_voulue :- getenv('OEDIPAMAAS_CI_CHAINE', '1').

prerequis_manquants(Manques) :-
    findall(M, manque(M), Manques).
manque('swipl absent') :- \+ absolute_file_name(path(swipl), _, [access(execute), file_errors(fail)]).
manque('OEDIPAMAAS_CI_BASE absente ou sans requetes_index.pl') :-
    \+ ( getenv('OEDIPAMAAS_CI_BASE', B), directory_file_path(B, 'requetes_index.pl', F), exists_file(F) ).
manque('OEDIPAMAAS_UDPIPE absent ou non exécutable') :-
    \+ ( getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute) ).
manque('OEDIPAMAAS_MODELES absent') :- \+ ( getenv('OEDIPAMAAS_MODELES', M), exists_directory(M) ).

% la condition des groupes : prérequis réunis, ou chaîne voulue (alors l'absence est un échec, à la première exécution de la commande),
% ou un saut avec un message
chaine_ou_saut(Groupe) :-
    prerequis_manquants(Ms),
    (   Ms == [] -> true
    ;   chaine_voulue -> true
    ;   format(user_error, "test_d0_titre (~w) : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Groupe, Ms]), fail
    ).

base_ci(B) :-
    prerequis_manquants(Ms),
    (   Ms == [] -> getenv('OEDIPAMAAS_CI_BASE', B)
    ;   throw(error(existence_error(prerequis, Ms), _))      % OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec
    ).

% lancer(+Script, +Args, +EnvSup, -Exit, -Out, -Err) : swipl Script Args, depuis la racine du dépôt
lancer(Script, Args, EnvSup, Exit, Out, Err) :-
    racine(R), append(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'], EnvSup, Env),
    setup_call_cleanup(
        process_create(path(swipl), [Script|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(Env)]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

dossier_neuf(D) :- tmp_file(d0_titre, D), make_directory_path(D).

ecrire_entree(Fichier, Docs) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       forall(member(D, Docs), ( json_write_dict(S, D, [width(0)]), nl(S) )),
                       close(S)).

lire_sorties(Fichier, Sorties) :-
    read_file_to_string(Fichier, Texte, [encoding(utf8)]),
    split_string(Texte, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>atom_json_dict(L, D, []), Ls, Sorties).

% lot_fichier_exit(+Entree, +ArgsSup, +Script, +EnvSup, -Exit, -Sorties, -Manifeste) : la commande sur un lot, sans exiger le code de sortie ; Manifeste est le dict
% de SORTIE.manifeste.json (ou `aucun`)
lot_fichier_exit(Entree, ArgsSup, Script, EnvSup, Exit, Sorties, Manifeste) :-
    base_ci(Base), dossier_neuf(Dir), directory_file_path(Dir, 'sortie.jsonl', Sortie), directory_file_path(Dir, 'sortie.manifeste.json', FM),
    append(['--base', Base, '--entree', Entree, '--sortie', Sortie], ArgsSup, Args),
    lancer(Script, Args, EnvSup, Exit, _, Err),
    (   exists_file(Sortie) -> lire_sorties(Sortie, Sorties) ; Sorties = [], format(user_error, "  la commande n'a pas écrit de sortie (code ~w) :~n~s~n", [Exit, Err]) ),
    (   exists_file(FM) -> setup_call_cleanup(open(FM, read, S, [encoding(utf8)]), json_read_dict(S, Manifeste), close(S)) ; Manifeste = aucun ).

% lot_fichier(+Entree, +ArgsSup, +Script, +EnvSup, -Sorties) : la commande sur un lot ; code de sortie 0 exigé (1 : une sortie non conforme au validateur)
lot_fichier(Entree, ArgsSup, Script, EnvSup, Sorties) :-
    lot_fichier_exit(Entree, ArgsSup, Script, EnvSup, Exit, Sorties, _),
    (   Exit == 0 -> true
    ;   throw(error(commande_en_echec(Exit), _))
    ).

:- dynamic lot_memo/2.

% lot(+Nom, +Docs, +ArgsSup, -Sorties) : un lot lancé une fois par nom (un processus de la commande par lot)
lot(Nom, _, _, Sorties) :- lot_memo(Nom, Sorties), !.
lot(Nom, Docs, ArgsSup, Sorties) :-
    dossier_neuf(Dir), directory_file_path(Dir, 'entree.jsonl', E), ecrire_entree(E, Docs),
    commande_pl(Cmd), lot_fichier(E, ArgsSup, Cmd, [], Sorties),
    assertz(lot_memo(Nom, Sorties)).

% par_id(+Sorties, +Id, -Sortie)
par_id(Sorties, Id, S) :- member(S, Sorties), get_dict(document, S, Id), !.

rapporter(Problemes) :-
    forall(member(P, Problemes), format(user_error, "  écart : ~p~n", [P])).

% ok(+But, +Contexte) : comme assertion/1, mais un échec ne reproduit pas les arguments (des sorties de plusieurs ko) : il nomme le but et le document
ok(But, Contexte) :-
    (   call(But) -> true
    ;   (   is_dict(Contexte), get_dict(document, Contexte, Id) -> true ; Id = Contexte ),
        But =.. [F|_], format(user_error, "  échec : ~w sur ~w~n", [F, Id]), fail
    ).

% ------------------------------------------------------------------------------------------------------------------
% des textes inventés pour ce test (descriptions : celles de tests/donnees_ci/textes, ou voisines ; titres choisis pour que la base de la CI
% leur donne des codes avant ce lot)

% paire(Id, Langue, Titre, Description) : Langue est celle de la description (le document)
paire(isaac_fr, fr, "Le Sacrifice d'Isaac par Abraham",       % la personne du titre est absente de la description
      "Un vieil homme tient un couteau au-dessus d'un enfant couché sur un autel.").
paire(isaac_en, en, "The Sacrifice of Isaac by Abraham",
      "An old man holds a knife above a child lying on an altar.").
paire(georges_fr, fr, "Saint Georges et le dragon",         % le titre nomme un saint et un animal absents de la description
      "Un berger porte un agneau sur ses épaules, entouré de moutons.").
paire(georges_en, en, "Saint George and the dragon",
      "A shepherd carries a lamb on his shoulders among the sheep beneath a tree.").
paire(contredit_lion_fr, fr, "Saint Jérôme sans son lion",   % le titre contredit la description (le lion y est)
      "Saint Jérôme dans son étude, un lion couché à ses pieds et un crâne sur la table.").
paire(contredit_lion_en, en, "Saint Jerome without his lion",
      "Saint Jerome in his study, with a lion lying at his feet and an open book on the desk.").
paire(contredit_objet_fr, fr, "Un aigle et un serpent",       % le titre parle d'autre chose que la description
      "Une jeune femme tient une licorne sur ses genoux dans un jardin clos.").
paire(contredit_objet_en, en, "An eagle and a serpent",
      "A young woman holds a unicorn in her lap in a walled garden.").
% des titres permutés entre documents (même langue)
paire(permute_fr_1, fr, "Saint Georges et le dragon",
      "Saint Jérôme dans son étude, un lion couché à ses pieds et un crâne sur la table.").
paire(permute_fr_2, fr, "Saint Jérôme et le lion",
      "Un berger porte un agneau sur ses épaules, entouré de moutons.").
paire(permute_en_1, en, "Saint Jerome and the lion",
      "A shepherd carries a lamb on his shoulders among the sheep beneath a tree.").
paire(permute_en_2, en, "Saint George and the dragon",
      "Saint Jerome in his study, with a lion lying at his feet and an open book on the desk.").
% un titre d'une AUTRE langue que la description
paire(langue_titre_en_desc_fr, fr, "Saint George and the dragon",
      "Un berger porte un agneau sur ses épaules, entouré de moutons.").
paire(langue_titre_fr_desc_en, en, "Saint Georges et le dragon",
      "A shepherd carries a lamb on his shoulders among the sheep beneath a tree.").

% des titres seuls (fr, en) : ils donnent des codes avant ce lot, quand on les analyse
titre_seul(fr, "Saint Jérôme et le lion").
titre_seul(fr, "Saint Georges et le dragon").
titre_seul(en, "Saint Jerome and the lion").
titre_seul(en, "Saint George and the dragon").

description_exemple(fr, "Un berger porte un agneau sur ses épaules, entouré de moutons.").
description_exemple(en, "A shepherd carries a lamb on his shoulders among the sheep beneath a tree.").

% les descriptions de tests/donnees_ci/textes/descriptions.jsonl
donnees_ci_descriptions(Ds) :-
    racine(R), directory_file_path(R, 'tests/donnees_ci/textes/descriptions.jsonl', F),
    read_file_to_string(F, Texte, [encoding(utf8)]), split_string(Texte, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    findall(d(L, T), ( member(Ln, Ls), atom_json_dict(Ln, J, []), atom_string(L, J.langue), T = J.texte ), Ds).


% empreintes_de_graphe(+TexteDeSortie, -Empreintes) : les empreintes sha1 des termes `graphe(...)` des preuves, entre guillemets (`graphe('0a1b…')`) ou non : un
% atome qui commence par une lettre s'écrit sans guillemets (revue C5 : un sha1 sur 16 commence par une lettre, soit 6 sur 16)
empreintes_de_graphe(Texte, Hs) :-
    findall(H, ( sub_string(Texte, B, _, _, "graphe("), B1 is B + 7, empreinte_apres(Texte, B1, H) ), Hs0), sort(Hs0, Hs).

empreinte_apres(Texte, B, H) :-
    (   sub_string(Texte, B, 1, _, "'") -> B2 is B + 1 ; B2 = B ),
    sub_string(Texte, B2, 40, _, H), string_codes(H, Cs), forall(member(C, Cs), code_type(C, xdigit(_))).

% graphes_non_lus(+Texte, -N) : le nombre d'occurrences de `graphe(` dont l'empreinte n'est pas lue (doit être 0)
graphes_non_lus(Texte, N) :-
    findall(B, ( sub_string(Texte, B, _, _, "graphe("), B1 is B + 7, \+ empreinte_apres(Texte, B1, _) ), Bs), length(Bs, N).

% ------------------------------------------------------------------------------------------------------------------
% les mots d'un texte (pour chercher ce qui n'est que dans un titre) : minuscules, sans accents, au moins quatre lettres

plier(Texte, Plie) :-
    string_lower(Texte, Bas), string_codes(Bas, Cs), maplist(plier_code, Cs, Ps), string_codes(Plie, Ps).
plier_code(C, P) :- char_code(Ch, C), plie(Ch, Pe), !, char_code(Pe, P).
plier_code(C, C).
plie(Ch, Pe) :- member(Pe-Chs, [a-"àâäáãå", e-"éèêë", i-"îïíì", o-"ôöóòõ", u-"ùûüú", c-"ç", n-"ñ"]), sub_atom(Chs, _, 1, _, Ch), !.
plie(Ch, Pe) :- member(Ch-Pe, ['œ'-o]).

mots(Texte, Mots) :-
    plier(Texte, P), string_codes(P, Cs),
    maplist([C, D]>>( code_type(C, alpha) -> D = C ; D = 32 ), Cs, Ds), string_codes(S, Ds),
    split_string(S, " ", "", Ms0), include([M]>>( string_length(M, L), L >= 4 ), Ms0, Ms1), sort(Ms1, Mots).

sortie_texte(Dict, Texte) :- with_output_to(string(Texte), json_write_dict(current_output, Dict, [width(0)])).

% mots_distinctifs(+Titre, +Description, +TexteDeSortieSansTitre, -Mots) : les mots du titre qui ne sont ni dans la description ni dans ce que
% la description seule fait écrire (un mot qui s'y trouve de toute façon, dans un libellé ou une clé, ne prouve rien)
mots_distinctifs(Titre, Description, SortieSeule, Mots) :-
    mots(Titre, MT), plier(Description, PD), plier(SortieSeule, PS),
    exclude(mot_present(PD, PS), MT, Mots).
mot_present(PD, PS, M) :- ( sub_string(PD, _, _, _, M) ; sub_string(PS, _, _, _, M) ), !.

% ------------------------------------------------------------------------------------------------------------------
% les documents des lots

chaine(X, S) :- ( string(X) -> S = X ; atom_string(X, S) ).

% doc_paire(+Id, +Langue, +Titre|aucun, +Description, +Options, -Doc)
doc_paire(Id, Langue, Titre, Description, Opts, Doc) :-
    chaine(Id, IdS), chaine(Langue, LS),
    D0 = _{id: IdS, description: Description, langue: LS},
    (   Titre == aucun -> D1 = D0 ; D1 = D0.put(titre, Titre) ),
    (   dict_pairs(Opts, _, []) -> Doc = D1 ; Doc = D1.put(options, Opts) ).

options_budget(aucun, _{diagnostic: true}) :- !.
options_budget(B, _{diagnostic: true, budget: B}).

id_equiv(P, Mode, B, Id) :- format(string(Id), "~w|~w|~w", [P, Mode, B]).

% les documents d'équivalence : pour chaque paire, {description} et {titre, description}, en calcul complet (aucun budget), budget 5 et budget 20
docs_equivalence(Paires, Budgets, Docs) :-
    findall(Doc, ( member(p(P, L, T, D), Paires), member(B, Budgets), member(Mode, [seule, titree]),
                   id_equiv(P, Mode, B, Id), options_budget(B, Opts),
                   ( Mode == seule -> Ti = aucun ; Ti = T ),
                   doc_paire(Id, L, Ti, D, Opts, Doc) ), Docs).

paires_fixes(Ps) :- findall(p(P, L, T, D), paire(P, L, T, D), Ps).

% controler_paire(+Sorties, +p(...), +Budget, -Problemes) : R4, R6 pour une paire et un budget
controler_paire(Sorties, p(P, _, T, D), B, Problemes) :-
    id_equiv(P, seule, B, I1), id_equiv(P, titree, B, I2),
    par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
    findall(Pb, pb_paire(S1, S2, T, D, P-B, Pb), Problemes).
pb_paire(S1, _, _, _, Id, erreur_sans_titre(Id)) :- get_dict(erreur, S1, E), E \== null.
pb_paire(_, S2, _, _, Id, erreur_avec_titre(Id)) :- get_dict(erreur, S2, E), E \== null.
pb_paire(S1, _, _, _, Id, champ_additif_sans_titre(Id, Cs)) :- champs_additifs(S1, Cs), Cs \== [].          % R4 : absent sans titre
pb_paire(_, S2, T, _, Id, declaration_absente(Id)) :- \+ declaration_contient(S2, T).                      % R4 : présent avec titre
pb_paire(S1, S2, _, _, Id, figure_differente(Id, Cles)) :-                                                  % R6
    sortie_de_figure(S1, F1), sortie_de_figure(S2, F2), F1 \== F2, cles_ecart(F1, F2, Cles).

% ------------------------------------------------------------------------------------------------------------------
% R3 (E1), R5 : un titre est une déclaration : aucun code, aucune erreur, document complet, déclaration rendue, motif écrit

docs_declaration(Docs) :-
    findall(D, doc_declaration(_, D), Docs).

% doc_declaration(?Nom, ?Doc)
doc_declaration(texte_titre_spec_fr, _{id: "texte_titre_spec_fr", texte: "Le Sacrifice d'Isaac par Abraham", genre: "titre", langue: "fr"}).
doc_declaration(texte_titre_spec_en, _{id: "texte_titre_spec_en", texte: "The Sacrifice of Isaac by Abraham", genre: "titre", langue: "en"}).
doc_declaration(texte_titre_fr_1, _{id: "texte_titre_fr_1", texte: "Saint Jérôme et le lion", genre: "titre", langue: "fr"}).
doc_declaration(texte_titre_fr_2, _{id: "texte_titre_fr_2", texte: "Saint Georges et le dragon", genre: "titre", langue: "fr"}).
doc_declaration(texte_titre_en_1, _{id: "texte_titre_en_1", texte: "Saint Jerome and the lion", genre: "titre", langue: "en"}).
doc_declaration(texte_titre_en_2, _{id: "texte_titre_en_2", texte: "Saint George and the dragon", genre: "titre", langue: "en"}).
doc_declaration(champ_titre_fr, _{id: "champ_titre_fr", titre: "Saint Jérôme et le lion", langue: "fr"}).
doc_declaration(champ_titre_en, _{id: "champ_titre_en", titre: "Saint Jerome and the lion", langue: "en"}).
doc_declaration(champ_titre_espaces, _{id: "champ_titre_espaces", titre: "  Saint Georges et le dragon \n", langue: "fr"}).
% R2 : le champ titre ET un texte de genre titre, sans description : pas d'erreur, aucun code (le texte de genre titre n'est pas une description)
doc_declaration(deux_titres, _{id: "deux_titres", titre: "Saint Jérôme et le lion", texte: "Un aigle et un serpent", genre: "titre", langue: "fr"}).
% V3 : champ titre et texte de genre titre ÉGAUX après retrait des espaces de bord : titre_texte est absent ; avec une description : analysée, figure absente
doc_declaration(titres_egaux, _{id: "titres_egaux", titre: "Saint Jérôme et le lion", texte: " Saint Jérôme et le lion \n", genre: "titre", langue: "fr"}).
doc_declaration(deux_titres_et_description, _{id: "deux_titres_et_description", titre: "Saint Jérôme et le lion", texte: "Un aigle et un serpent", genre: "titre",
                                              description: "Un berger porte un agneau sur ses épaules, entouré de moutons.", langue: "fr"}).
% une entrée en erreur d'entrée qui a un titre (genre inconnu) et une sans texte : aucune déclaration (C2) ; et un document d'erreur pour C2 (figure/erreur)
doc_declaration(erreur_entree_avec_titre, _{id: "erreur_entree_avec_titre", titre: "Saint Jérôme et le lion", genre: "peinture", langue: "fr"}).
doc_declaration(erreur_entree_sans_texte, _{id: "erreur_entree_sans_texte", langue: "fr"}).
% de quoi comparer le motif de R5 : le même titre, avec une description
doc_declaration(titre_et_description_fr, _{id: "titre_et_description_fr", titre: "Saint Jérôme et le lion",
                                           description: "Un berger porte un agneau sur ses épaules, entouré de moutons.", langue: "fr"}).
% négatifs : un texte de genre autre que titre, ou sans genre, est une description : analysé, aucun champ additif
doc_declaration(texte_sans_genre, _{id: "texte_sans_genre", texte: "Saint Jérôme et le lion", langue: "fr"}).
doc_declaration(texte_cartel, _{id: "texte_cartel", texte: "On y voit saint Jérôme et le lion.", genre: "cartel", langue: "fr"}).      % D0-b : un cartel garde des codes si le texte rattache ses éléments à l'image (ancrage requis)
doc_declaration(texte_description, _{id: "texte_description", texte: "Saint Jerome and the lion", genre: "description", langue: "en"}).

lot_declaration(Sorties) :- docs_declaration(Docs), lot(declaration, Docs, [], Sorties).

sortie_decl(Nom, S) :- lot_declaration(Sorties), doc_declaration(Nom, D), get_dict(id, D, Id), par_id(Sorties, Id, S).

chaine_titre(Nom, Titre) :-             % le titre déclaré d'un document de doc_declaration/2, espaces de bord retirés (R2)
    doc_declaration(Nom, D),
    (   get_dict(titre, D, T) -> true ; get_dict(texte, D, T) ),
    split_string(T, "", " \t\n", [Titre]).

controle_declaration(Nom, Problemes) :-
    sortie_decl(Nom, S), chaine_titre(Nom, T),
    findall(P, pb_declaration(S, T, P), Problemes).
pb_declaration(S, _, erreur(E)) :- get_dict(erreur, S, E), E \== null.
pb_declaration(S, _, codes_rendus(Ns)) :- get_dict(codes, S, Cs), Cs \== [], Cs \== null, findall(N, ( member(C, Cs), get_dict(notation, C, N) ), Ns).
pb_declaration(S, _, pas_complet) :- get_dict(complet, S, C), C \== true.
pb_declaration(S, _, interruption(I)) :- get_dict(interruption, S, I), I \== null.
pb_declaration(S, T, declaration_absente(T)) :- \+ declaration_contient(S, T).
pb_declaration(S, _, declarations_pas_fermees) :- \+ declarations_fermees(S).
pb_declaration(S, _, figure_absente_ou_autre) :- \+ figure_sans_description(S).                  % R5 : le motif exact

:- begin_tests(titre_declaration, [condition(chaine_ou_saut(titre_declaration))]).

% R3/E1, R5 : {texte, genre: titre} : aucun code, déclaration rendue (français et anglais, dont le titre de la SPEC)
test(texte_de_genre_titre_ne_donne_aucun_code) :-
    findall(N-P, ( member(N, [texte_titre_spec_fr, texte_titre_spec_en, texte_titre_fr_1, texte_titre_fr_2, texte_titre_en_1, texte_titre_en_2]),
                   controle_declaration(N, Ps), member(P, Ps) ), Problemes),
    rapporter(Problemes), assertion(Problemes == []).

% R5 : un titre seul (champ titre) : aucun code, complet, sans erreur, déclaration rendue
test(titre_seul_ne_donne_aucun_code_et_est_complet) :-
    findall(N-P, ( member(N, [champ_titre_fr, champ_titre_en, champ_titre_espaces]), controle_declaration(N, Ps), member(P, Ps) ), Problemes),
    rapporter(Problemes), assertion(Problemes == []).

% R2 + V3 : champ titre ET texte de genre titre : sans erreur, aucun code, le champ titre est la déclaration et le texte est rendu dans declarations.titre_texte
test(champ_titre_et_texte_de_genre_titre) :-
    controle_declaration(deux_titres, Ps), rapporter(Ps), assertion(Ps == []),
    sortie_decl(deux_titres, S),
    ok(declaration_titre_texte(S, "Un aigle et un serpent"), S), ok(declaration_titre(S, "Saint Jérôme et le lion"), S).

% V3 : égaux après retrait des espaces de bord : titre_texte absent (négatif du précédent) ; titre seul ou texte de genre titre seul : titre_texte absent aussi
test(titre_texte_est_absent_quand_les_deux_chaines_sont_egales_ou_qu_il_n_y_en_a_qu_une) :-
    controle_declaration(titres_egaux, Ps), rapporter(Ps), assertion(Ps == []),
    forall(member(N, [titres_egaux, champ_titre_fr, texte_titre_fr_1, texte_titre_en_2, champ_titre_espaces]),
           ( sortie_decl(N, S), ok(sans_titre_texte(S), S) )).

% V3 avec une description : la description est analysée (figure absente), les deux chaînes sont rendues
test(deux_titres_et_une_description) :-
    sortie_decl(deux_titres_et_description, S),
    ok(get_dict(erreur, S, null), S), get_dict(codes, S, Cs), ok(Cs \== [], S),
    ok(\+ get_dict(figure, S, _), S),
    ok(declaration_titre(S, "Saint Jérôme et le lion"), S), ok(declaration_titre_texte(S, "Un aigle et un serpent"), S), ok(declarations_fermees(S), S).

% R4 : « rendue telle quelle, espaces de bord retirés »
test(la_declaration_est_rendue_telle_quelle_sans_espaces_de_bord) :-
    sortie_decl(champ_titre_espaces, S), chaine_titre(champ_titre_espaces, T),
    assertion(T == "Saint Georges et le dragon"), ok(declaration_exacte(S, T), S).

% R5 (C6) : « pas de repli silencieux : le motif est écrit » : le document sans texte de figure a exactement figure == "sans_description" ; le même
% titre accompagné d'une description n'a pas de champ figure
test(le_motif_de_l_absence_de_description_est_ecrit) :-
    forall(member(N, [champ_titre_fr, champ_titre_en, texte_titre_fr_1, texte_titre_en_1, deux_titres]),
           ( sortie_decl(N, S), ok(figure_sans_description(S), S) )),
    sortie_decl(titre_et_description_fr, Avec), ok(\+ get_dict(figure, Avec, _), Avec).

% R4 négatif : sans titre, ni declarations ni figure (un document analysé)
test(un_document_analyse_n_a_pas_de_figure) :-
    forall(member(N, [texte_sans_genre, texte_cartel, texte_description, titre_et_description_fr]),
           ( sortie_decl(N, S), ok(\+ get_dict(figure, S, _), S) )).

% C2, entrées en erreur : aucune déclaration, aucune figure (ni sur l'erreur d'une entrée avec un titre, ni sur celle d'une entrée sans texte)
test(une_ligne_en_erreur_d_entree_n_a_ni_declarations_ni_figure) :-
    forall(member(N-Code, [erreur_entree_avec_titre-"champ_invalide", erreur_entree_sans_texte-"texte_absent"]),
           ( sortie_decl(N, S), get_dict(erreur, S, E), ok(get_dict(code, E, Code), S),
             ok(\+ get_dict(declarations, S, _), S), ok(\+ get_dict(figure, S, _), S) )).

% R4 négatif : un texte sans genre, de genre cartel ou description est une description : analysé (des codes), sans champ additif
test(un_texte_de_genre_autre_que_titre_est_analyse_sans_declaration) :-
    forall(member(N, [texte_sans_genre, texte_cartel, texte_description]),
           ( sortie_decl(N, S),
             ok(get_dict(erreur, S, null), S),
             get_dict(codes, S, Cs), ok(Cs \== [], S),
             champs_additifs(S, Cas), assertion(Cas == []) )).

% R6 (cas particulier) : {texte: X, genre: titre} équivaut à {titre: X}, déclaration comprise : tout est identique hors l'identifiant et les durées
titres_equivalence([fr-"Saint Jérôme et le lion", fr-"Saint Georges et le dragon", en-"Saint Jerome and the lion",
                    en-"Saint George and the dragon", fr-"Le Sacrifice d'Isaac par Abraham", en-"The Sacrifice of Isaac by Abraham"]).

docs_titres_equivalence(Docs) :-
    titres_equivalence(Ts),
    findall(Doc, ( nth1(N, Ts, L-X), chaine(L, LS),
                   ( format(string(I), "tt|~w", [N]), Doc = _{id: I, texte: X, genre: "titre", langue: LS}
                   ; format(string(I), "ct|~w", [N]), Doc = _{id: I, titre: X, langue: LS} ) ), Docs).

test(texte_de_genre_titre_equivaut_a_titre) :-
    docs_titres_equivalence(Docs), lot(titres_equivalence, Docs, [], Sorties), titres_equivalence(Ts),
    findall(N-Cles, ( nth1(N, Ts, _),
                      format(string(I1), "tt|~w", [N]), format(string(I2), "ct|~w", [N]),
                      par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
                      sortie_sans_id(S1, F1), sortie_sans_id(S2, F2), F1 \== F2, cles_ecart(F1, F2, Cles) ), Ecarts),
    rapporter(Ecarts), assertion(Ecarts == []).

% R6 : {titre: T, texte: D} équivaut à {titre: T, description: D} (le texte, de genre non titre, est la description : R1).
% V2 (A1) : {texte: T, genre: "titre", description: D} équivaut aussi à {titre: T, description: D} : le genre `titre` qualifie le champ texte, jamais la
% lecture de la description ; même graphe (le graphe porte doc(L, Genre)), donc tout est identique hors l'identifiant et les durées, déclaration comprise
% (depuis la 1.9, hors aussi le nom du champ source de chaque témoin : sans_champ_du_temoin/3).
docs_titre_description(Docs) :-
    findall(Doc, ( member(L, [fr, en]), titre_seul(L, T), description_exemple(L, D), chaine(L, LS),
                   ( format(string(I), "tgd|~w", [L]), Doc = _{id: I, texte: T, genre: "titre", description: D, langue: LS}
                   ; format(string(I), "td|~w", [L]), Doc = _{id: I, titre: T, description: D, langue: LS}
                   ; format(string(I), "tx|~w", [L]), Doc = _{id: I, titre: T, texte: D, langue: LS} ) ), Docs).

test(titre_et_texte_equivaut_a_titre_et_description) :-
    docs_titre_description(Docs), lot(titre_description, Docs, [], Sorties),
    findall(L-Cles,
            ( member(L, [fr, en]),
              format(string(I2), "td|~w", [L]), format(string(I3), "tx|~w", [L]),
              par_id(Sorties, I2, S2), par_id(Sorties, I3, S3),
              sortie_sans_id(S2, E2), sortie_sans_id(S3, E3),
              sans_champ_du_temoin("description", E2, F2), sans_champ_du_temoin("texte", E3, F3), F3 \== F2, cles_ecart(F3, F2, Cles) ),
            Ecarts),
    rapporter(Ecarts), assertion(Ecarts == []),
    % cas limite : ces documents ont bien des codes (la description est analysée) et portent la déclaration
    forall(member(L, [fr, en]),
           ( format(string(I2), "td|~w", [L]), par_id(Sorties, I2, S2), get_dict(codes, S2, Cs), ok(Cs \== [], S2),
             titre_seul(L, T), ok(declaration_contient(S2, T), S2) )).

% V2 : {texte: T, genre: titre, description: D} équivaut à {titre: T, description: D}, empreinte de graphe comprise (calcul complet) ; voir aussi le groupe genre_de_lecture
test(texte_de_genre_titre_avec_description_equivaut_a_titre_et_description) :-
    docs_titre_description(Docs), lot(titre_description, Docs, [], Sorties),
    findall(L-Cles,
            ( member(L, [fr, en]),
              format(string(I1), "tgd|~w", [L]), format(string(I2), "td|~w", [L]),
              par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
              sortie_sans_id(S1, F1), sortie_sans_id(S2, F2), F1 \== F2, cles_ecart(F1, F2, Cles) ),
            Ecarts),
    rapporter(Ecarts), assertion(Ecarts == []),
    forall(member(L, [fr, en]),
           ( format(string(I1), "tgd|~w", [L]), par_id(Sorties, I1, S1),
             ok(get_dict(erreur, S1, null), S1), get_dict(codes, S1, Cs), ok(Cs \== [], S1),
             titre_seul(L, T), ok(declaration_contient(S1, T), S1) )).

% toutes les sorties de ce lot sont conformes au validateur du protocole (le schéma est fermé : un champ nouveau doit y être admis)
test(les_sorties_sont_conformes_au_validateur) :-
    lot_declaration(Sorties),
    findall(Id-Es, ( member(S, Sorties), protocole:valider_sortie(S, Es), Es \== [], get_dict(document, S, Id) ), Mauvaises),
    rapporter(Mauvaises), assertion(Mauvaises == []).

:- end_tests(titre_declaration).

% ------------------------------------------------------------------------------------------------------------------
% R6 : l'équivalence de la sortie de figure, avec et sans titre : calcul complet, budget 5 et budget 20

lot_equivalence(Sorties) :-
    paires_fixes(Ps), docs_equivalence(Ps, [aucun, 5, 20], Docs), lot(equivalence, Docs, [], Sorties).

:- begin_tests(equivalence_figure, [condition(chaine_ou_saut(equivalence_figure))]).

% R6, calcul complet : pour chaque paire (titre qui nomme une personne absente, titre qui contredit, titres permutés, titre d'une autre langue)
test(titre_et_description_equivaut_a_description_calcul_complet) :-
    lot_equivalence(Sorties), paires_fixes(Ps),
    findall(Pb, ( member(P, Ps), controler_paire(Sorties, P, aucun, Pbs), member(Pb, Pbs) ), Problemes),
    rapporter(Problemes), assertion(Problemes == []).

% R6, sous budget (borne d'inférences, déterministe)
test(titre_et_description_equivaut_a_description_sous_budget_5) :-
    lot_equivalence(Sorties), paires_fixes(Ps),
    findall(Pb, ( member(P, Ps), controler_paire(Sorties, P, 5, Pbs), member(Pb, Pbs) ), Problemes),
    rapporter(Problemes), assertion(Problemes == []).

test(titre_et_description_equivaut_a_description_sous_budget_20) :-
    lot_equivalence(Sorties), paires_fixes(Ps),
    findall(Pb, ( member(P, Ps), controler_paire(Sorties, P, 20, Pbs), member(Pb, Pbs) ), Problemes),
    rapporter(Problemes), assertion(Problemes == []).

% ces contrôles ne sont pas vides : les descriptions donnent des codes, et les budgets 5 et 20 interrompent bien le calcul (« sous budget » est actif)
test(les_paires_ne_sont_pas_vides_et_le_budget_interrompt) :-
    lot_equivalence(Sorties), paires_fixes(Ps),
    forall(member(p(P, _, _, _), Ps),
           ( id_equiv(P, seule, aucun, I0), par_id(Sorties, I0, S0), get_dict(codes, S0, Cs0), ok(Cs0 \== [], S0),
             ok(get_dict(complet, S0, true), S0),
             forall(member(B, [5, 20]),
                    ( B == 5 -> id_equiv(P, seule, B, IB), par_id(Sorties, IB, SB),
                      ok(get_dict(complet, SB, false), SB),
                      get_dict(interruption, SB, Int), ok(get_dict(cause, Int, "budget"), SB)
                    ; true ) ) )),
    % le budget 20 interrompt encore la plupart des paires (« sous budget » est actif aux deux valeurs)
    findall(P, ( member(p(P, _, _, _), Ps), id_equiv(P, seule, 20, I20), par_id(Sorties, I20, S20), get_dict(complet, S20, false) ), Interrompues),
    length(Interrompues, NI), length(Ps, NP), assertion(NI * 2 >= NP).

% négatif : le comparateur distingue deux sorties de figure différentes (deux descriptions différentes ne sont pas équivalentes)
test(le_comparateur_distingue_deux_descriptions_differentes) :-
    lot_equivalence(Sorties),
    id_equiv(georges_fr, seule, aucun, I1), id_equiv(isaac_fr, seule, aucun, I2),
    par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
    sortie_de_figure(S1, F1), sortie_de_figure(S2, F2), ok(F1 \== F2, S1).

% négatif : sans titre, aucun champ additif (R4 : le champ est ABSENT quand il n'y a pas de titre)
test(sans_titre_aucun_champ_additif) :-
    lot_equivalence(Sorties),
    findall(Id-Cs, ( member(S, Sorties), get_dict(document, S, Id), sub_string(Id, _, _, _, "|seule|"), champs_additifs(S, Cs), Cs \== [] ), Pbs),
    assertion(Pbs == []).

% R4 positif : avec titre (et description), un champ additif contient le titre, débarrassé de ses espaces de bord
test(avec_titre_un_champ_additif_porte_le_titre) :-
    lot_equivalence(Sorties), paires_fixes(Ps),
    findall(Id, ( member(p(P, _, T, _), Ps), id_equiv(P, titree, aucun, Id), par_id(Sorties, Id, S), \+ declaration_exacte(S, T) ), Pbs),
    assertion(Pbs == []).

test(les_sorties_sont_conformes_au_validateur) :-
    lot_equivalence(Sorties),
    findall(Id-Es, ( member(S, Sorties), protocole:valider_sortie(S, Es), Es \== [], get_dict(document, S, Id) ), Mauvaises),
    rapporter(Mauvaises), assertion(Mauvaises == []).

% la propriété générale R6 sur des paires tirées : graine fixée, puis graine variable reproductible
test(equivalence_sur_des_paires_tirees_graine_fixee) :-
    equivalence_tiree(20261218).

test(equivalence_sur_des_paires_tirees_graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_D0', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_D0', A), atom_number(A, Graine), equivalence_tiree(Graine).

% equivalence_tiree(+Graine) : N paires (titre, description) tirées d'après la graine : langues du titre et de la description indépendantes,
% descriptions de tests/donnees_ci/textes et leurs voisines ; vérifie R4 et R6 en calcul complet et sous budget 20
equivalence_tiree(Graine) :-
    format(user_error, "test_d0_titre : paires tirées, graine ~w (OEDIPAMAAS_GRAINE_D0=~w la rejoue)~n", [Graine, Graine]),
    ( getenv('OEDIPAMAAS_CAS_D0', N0) -> atom_number(N0, N) ; N = 6 ),
    set_random(seed(Graine)),
    pools(TitresFr, TitresEn, DescFr, DescEn),
    findall(p(Id, L, T, D),
            ( between(1, N, I), random_member(L, [fr, en]), random_member(LT, [fr, en]),
              ( LT == fr -> random_member(T, TitresFr) ; random_member(T, TitresEn) ),
              ( L == fr -> random_member(D, DescFr) ; random_member(D, DescEn) ),
              format(string(Id), "tire~w_~w", [Graine, I]) ),
            Paires),
    docs_equivalence(Paires, [aucun, 20], Docs),
    format(atom(Nom), "tire~w_~w", [Graine, N]),
    lot(Nom, Docs, [], Sorties),
    findall(Pb, ( member(P, Paires), member(B, [aucun, 20]), controler_paire(Sorties, P, B, Pbs), member(Pb, Pbs) ), Problemes),
    format(user_error, "  paires : ~p~n", [Paires]),
    rapporter(Problemes), assertion(Problemes == []).

pools(TitresFr, TitresEn, DescFr, DescEn) :-
    findall(T, titre_seul(fr, T), T1), TitresFr = ["Le Sacrifice d'Isaac par Abraham", "La licorne", "Un lion couché", "L'aigle et le serpent",
                                                   "Le crâne et le livre", "Le bon berger et l'agneau"|T1],
    findall(T, titre_seul(en, T), T2), TitresEn = ["The Sacrifice of Isaac by Abraham", "The unicorn", "A sleeping lion", "The eagle and the serpent",
                                                   "The skull and the book", "The good shepherd and the lamb"|T2],
    donnees_ci_descriptions(Ds),
    findall(D, ( member(d(fr, D), Ds) ), DescFr0), findall(D, ( member(d(en, D), Ds) ), DescEn0),
    DescFr = ["Un berger porte un agneau sur ses épaules, entouré de moutons."|DescFr0],
    DescEn = ["A shepherd carries a lamb on his shoulders among the sheep beneath a tree."|DescEn0].

:- end_tests(equivalence_figure).

% ------------------------------------------------------------------------------------------------------------------
% Invariant : la sortie d'un document sans titre et de genre autre que titre est inchangée, octet pour octet (hors les champs exclus, voir l'en-tête)

% empreintes_de(+Sortie, -ref(Id, NCodes, Empreintes)) : l'empreinte de chaque champ de premier niveau (et sous-champ de versions), forme canonique
empreintes_de(Sortie, ref(Id, N, Es)) :-
    get_dict(document, Sortie, Id),
    normaliser_figee(Sortie, S),
    ( get_dict(codes, Sortie, Cs), is_list(Cs) -> length(Cs, N) ; N = aucun ),
    dict_pairs(S, _, Ps),
    findall(Chemin-H, ( member(K-V, Ps), chemin_valeur(K, V, Chemin, W), canon(W, Txt), empreinte(Txt, H) ), Es).

chemin_valeur(versions, V, versions/SK, W) :- is_dict(V), !, dict_pairs(V, _, Ps), member(SK-W, Ps).
chemin_valeur(K, V, K, V).

% CHAMPS EXCLUS (voir l'en-tête) : couts_ms ; protocole (1.3 -> 1.5) ; lecture (1.5) ; versions.regles ; versions.marqueurs_recit (1.5) ; versions.reglages.index_perime
normaliser_figee(Sortie, Figee) :-
    del(couts_ms, Sortie, S00), del(lecture, S00, S0), del(protocole, S0, S1),
    (   get_dict(versions, S1, V), is_dict(V)
    ->  del(regles, V, V0), del(marqueurs_recit, V0, V1),
        (   get_dict(reglages, V1, Rg), is_dict(Rg) -> del(index_perime, Rg, Rg1), V2 = V1.put(reglages, Rg1) ; V2 = V1 ),
        Figee = S1.put(versions, V2)
    ;   Figee = S1
    ).

empreinte(Txt, H) :- crypto_data_hash(Txt, H, [algorithm(sha256)]).

% canon(+Valeur, -Texte) : la forme canonique d'une valeur JSON (clés triées ; chaîne et atome distincts)
canon(V, T) :- is_dict(V), !, dict_pairs(V, _, Ps), maplist([K-W, S]>>( canon(W, CW), format(string(S), "~q:~w", [K, CW]) ), Ps, Ss),
    atomic_list_concat(Ss, ',', A), format(string(T), "{~w}", [A]).
canon(V, T) :- is_list(V), !, maplist(canon, V, Ss), atomic_list_concat(Ss, ',', A), format(string(T), "[~w]", [A]).
canon(V, T) :- format(string(T), "~q", [V]).

reference_figee(Refs) :-
    donnees('sans_titre.attendu_16e54e6.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_refs(S, Refs), close(S)).
lire_refs(S, Refs) :- read_term(S, T, []), ( T == end_of_file -> Refs = [] ; Refs = [T|R], lire_refs(S, R) ).

lot_sans_titre(Sorties) :-
    (   lot_memo(sans_titre, Sorties) -> true
    ;   donnees('sans_titre.entree.jsonl', E), commande_pl(Cmd), lot_fichier(E, [], Cmd, [], Sorties),
        assertz(lot_memo(sans_titre, Sorties))
    ).

% C4 (revue) : la sortie figée sur 16e54e6 est un TEST D'ACCEPTATION DU LOT, pas un invariant permanent : la sortie changera légitimement plus tard, et l'on ne
% régénère pas une attente d'après les sorties du moteur. Il ne tourne que si OEDIPAMAAS_D0_ACCEPTATION=1 ; sans elle, il l'écrit sur la sortie d'erreur
% (ce n'est pas un saut silencieux). Le test différentiel du groupe sans_titre_differentiel, lui, tourne toujours.
acceptation_voulue :-
    (   getenv('OEDIPAMAAS_D0_ACCEPTATION', '1') -> chaine_ou_saut(sans_titre_inchange)
    ;   format(user_error, "test_d0_titre (sans_titre_inchange) : NON EXÉCUTÉ : test d'acceptation du lot D0, sortie figée sur 16e54e6 ; OEDIPAMAAS_D0_ACCEPTATION=1 le lance~n", []),
        fail
    ).

:- begin_tests(sans_titre_inchange, [condition(acceptation_voulue)]).

% la sortie de chaque document sans titre est celle de 16e54e6 : mêmes empreintes champ par champ
test(la_sortie_sans_titre_est_inchangee) :-
    lot_sans_titre(Sorties), reference_figee(Refs),
    assertion(length(Sorties, 30)), assertion(length(Refs, 30)),
    findall(Id-Ecart,
            ( member(S, Sorties), empreintes_de(S, ref(Id, N, Es)),
              (   memberchk(ref(Id, N0, Es00), Refs)
              ->  exclude(entree_protocole, Es00, Es0),                  % la référence date de la 1.3 : son champ protocole est exclu (A1, V1)
                   (   N0 == N, Es0 == Es -> fail
                  ;   findall(C, ( member(C-H, Es), \+ memberchk(C-H, Es0) ), Cs1),
                      findall(C, ( member(C-_, Es0), \+ memberchk(C-_, Es) ), Cs2),
                      Ecart = ecart(codes(N0, N), differents(Cs1), disparus(Cs2)) )
              ;   Ecart = sans_reference ) ),
            Ecarts),
    rapporter(Ecarts), assertion(Ecarts == []).

entree_protocole(protocole-_).

% les mêmes documents, dans le même ordre, avec les mêmes identifiants
test(les_documents_sont_les_memes_et_dans_le_meme_ordre) :-
    lot_sans_titre(Sorties), reference_figee(Refs),
    maplist([S, Id]>>get_dict(document, S, Id), Sorties, Ids), maplist([ref(Id, _, _), Id]>>true, Refs, IdsRef),
    assertion(Ids == IdsRef).

% négatif : aucun champ additif sans titre (le champ de déclaration est absent), erreurs comprises
test(aucun_champ_additif_sans_titre) :-
    lot_sans_titre(Sorties),
    findall(Id-Cs, ( member(S, Sorties), get_dict(document, S, Id), champs_additifs(S, Cs), Cs \== [] ), Pbs),
    assertion(Pbs == []).

% cas limite : un champ titre vide ou fait d'espaces n'est pas un titre : même sortie qu'une description seule, sans champ additif
test(un_champ_titre_vide_n_est_pas_un_titre) :-
    lot_sans_titre(Sorties),
    forall(member(Id, ["titre-vide-fr", "titre-vide-texte-en"]),
           ( par_id(Sorties, Id, S), ok(get_dict(erreur, S, null), S), champs_additifs(S, Cs), assertion(Cs == []) )).

% la comparaison figée est sensible : une modification de la sortie change son empreinte ; les couts_ms n'en font pas partie
test(la_comparaison_est_sensible_et_ignore_les_durees) :-
    lot_sans_titre([S|_]), empreintes_de(S, R0),
    empreintes_de(S.put(qualification, "autre"), R1), assertion(R0 \== R1),
    S2 = S.put(couts_ms, _{lecture: 0, compilation: 0, indexation: 0, raisonnement: 0, verification: 0}),
    empreintes_de(S2, R2), assertion(R0 == R2),
    reference_figee(Refs), R0 = ref(Id, _, _), assertion(memberchk(ref(Id, _, _), Refs)).

test(les_sorties_sont_conformes_au_validateur) :-
    lot_sans_titre(Sorties),
    findall(Id-Es, ( member(S, Sorties), protocole:valider_sortie(S, Es), Es \== [], get_dict(document, S, Id) ), Mauvaises),
    rapporter(Mauvaises), assertion(Mauvaises == []).

:- end_tests(sans_titre_inchange).

% ------------------------------------------------------------------------------------------------------------------
% R3 : sous délai (temps réel), aucune preuve ne s'appuie sur le titre. L'égalité exacte n'est pas exigée.

delais([1, 30, 150, 500, 2000]).
paires_delai([georges_fr, permute_fr_1, georges_en, isaac_fr]).

id_delai(P, Mode, Dl, Id) :- format(string(Id), "~w|~w|~w", [P, Mode, Dl]).

docs_delai(Docs) :-
    delais(Ds), paires_delai(Ps),
    findall(Doc, ( member(P, Ps), paire(P, L, T, D), member(Dl, Ds), member(Mode, [seule, titree]),
                   id_delai(P, Mode, Dl, Id), ( Mode == seule -> Ti = aucun ; Ti = T ),
                   doc_paire(Id, L, Ti, D, _{diagnostic: true, delai_ms: Dl}, Doc) ), Docs).

:- begin_tests(sous_delai, [condition(chaine_ou_saut(sous_delai))]).

% pour chaque document avec titre : (1) aucun mot propre au titre (absent de la description et de ce qu'elle fait écrire) ne figure dans la sortie
% hors déclaration (codes, preuves, preuves avant interruption, diagnostic) ; (2) toute preuve s'appuie sur le graphe de la DESCRIPTION seule : l'empreinte
% de graphe `graphe('...')` d'un terme de preuve est celle d'un terme de preuve de la description seule (calcul complet ou même délai). Le graphe
% est déterministe pour un texte donné ; si le titre y entrait, son empreinte changerait.
test(aucune_preuve_ne_s_appuie_sur_le_titre_sous_delai) :-
    docs_delai(Docs), lot(delai, Docs, [], Sorties), lot_equivalence(Equiv), delais(Ds), paires_delai(Ps),
    findall(Pb,
            ( member(P, Ps), paire(P, _, T, D), member(Dl, Ds),
              id_delai(P, seule, Dl, I1), id_delai(P, titree, Dl, I2), par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
              sans_additifs(S1, R1), sans_additifs(S2, R2), sortie_texte(R1, T1), sortie_texte(R2, T2),
              mots_distinctifs(T, D, T1, Mots), plier(T2, PT2),
              member(M, Mots), sub_string(PT2, _, _, _, M), Pb = mot_du_titre(P, Dl, M) ),
            Problemes1),
    findall(Pb,
            ( member(P, Ps), member(Dl, Ds),
              id_delai(P, seule, Dl, I1), id_delai(P, titree, Dl, I2), par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
              id_equiv(P, seule, aucun, IE), par_id(Equiv, IE, SE),
              sortie_texte(S1, T1), sortie_texte(S2, T2), sortie_texte(SE, TE),
              empreintes_de_graphe(T1, H1), empreintes_de_graphe(TE, HE), union(H1, HE, Permises),
              empreintes_de_graphe(T2, H2), member(H, H2), \+ memberchk(H, Permises), Pb = graphe_etranger(P, Dl, H) ),
            Problemes2),
    append(Problemes1, Problemes2, Problemes),
    rapporter(Problemes), assertion(Problemes == []).

% le test a des dents : les mots distinctifs ne sont pas vides, au moins un document est vraiment interrompu par le délai, et des empreintes de graphe sont lues
test(le_controle_a_des_mots_a_chercher_et_un_delai_interrompt) :-
    docs_delai(Docs), lot(delai, Docs, [], Sorties), paires_delai(Ps),
    forall(member(P, Ps),
           ( paire(P, _, T, D), id_delai(P, seule, 2000, I1), par_id(Sorties, I1, S1), sortie_texte(S1, T1),
             mots_distinctifs(T, D, T1, Mots), assertion(Mots \== []) )),
    findall(Id, ( member(S, Sorties), get_dict(document, S, Id), get_dict(interruption, S, I), I \== null ), Interrompus),
    assertion(Interrompus \== []),
    id_delai(georges_fr, titree, 2000, IT), par_id(Sorties, IT, ST), sortie_texte(ST, TT), empreintes_de_graphe(TT, HT), assertion(HT \== []).

% sous délai, le champ additif est rendu quand même (la déclaration ne dépend pas du calcul) et les sorties sont conformes
test(la_declaration_est_rendue_meme_sous_delai) :-
    docs_delai(Docs), lot(delai, Docs, [], Sorties), delais(Ds), paires_delai(Ps),
    findall(Id, ( member(P, Ps), paire(P, _, T, _), member(Dl, Ds), id_delai(P, titree, Dl, Id), par_id(Sorties, Id, S),
                  get_dict(erreur, S, null), \+ declaration_contient(S, T) ), Pbs),
    assertion(Pbs == []),
    findall(Id-Es, ( member(S, Sorties), protocole:valider_sortie(S, Es), Es \== [], get_dict(document, S, Id) ), Mauvaises),
    assertion(Mauvaises == []).

% C5, contrôle de sensibilité : les deux écritures sont lues (sur un texte écrit à la main), et aucune occurrence de `graphe(` des sorties réelles n'échappe
test(les_empreintes_de_graphe_sont_lues_avec_et_sans_guillemets) :-
    Q = "0123456789abcdef0123456789abcdef01234567", N = "dd44ed00dd44ed00dd44ed00dd44ed00dd44ed00",
    format(string(T), "preuve(x,[noyau(n),graphe('~s'),langues(fr,fr)]) preuve(y,[graphe(~s),langues(fr,fr)]) graphe(zz) graphe('court')", [Q, N]),
    empreintes_de_graphe(T, Hs), msort(Hs, Tries), msort([Q, N], Attendues), assertion(Tries == Attendues),
    graphes_non_lus(T, NonLus), assertion(NonLus == 2),
    empreintes_de_graphe("graphe('~s')", V), assertion(V == []).

test(aucune_empreinte_de_graphe_des_sorties_n_echappe_et_les_deux_formes_existent) :-
    docs_delai(Docs), lot(delai, Docs, [], Sorties), lot_equivalence(Equiv), append(Sorties, Equiv, Toutes),
    findall(NL, ( member(S, Toutes), sortie_texte(S, T), graphes_non_lus(T, NL), NL > 0 ), Echappes), assertion(Echappes == []),
    findall(x, ( member(S, Toutes), sortie_texte(S, T), sub_string(T, _, _, _, "graphe('") ), Avec),
    findall(x, ( member(S, Toutes), sortie_texte(S, T), sub_string(T, B, _, _, "graphe("), B1 is B + 7, \+ sub_string(T, B1, 1, _, "'") ), Sans),
    assertion(Avec \== []), assertion(Sans \== []).

:- end_tests(sous_delai).

% ------------------------------------------------------------------------------------------------------------------
% R3 : aucune lecture, aucune assertion, aucune requalification du titre : les espions

:- dynamic journal_espion/2.

% faux_udpipe(-Chemin, -Journal) : un script qui journalise les fichiers de texte qu'on lui passe, puis exécute le vrai UDPipe
faux_udpipe(Script, Journal) :-
    dossier_neuf(D), directory_file_path(D, 'udpipe_espion.sh', Script), directory_file_path(D, 'udpipe.journal', Journal),
    Texte = "#!/bin/bash\nJ=\"${ESPION_JOURNAL:?}\"\nprintf 'APPEL %s\\n' \"$*\" >> \"$J\"\nfor a in \"$@\"; do if [ -f \"$a\" ] && [[ \"$a\" != *.udpipe ]]; then printf 'ENTREE<<<\\n' >> \"$J\"; cat \"$a\" >> \"$J\"; printf '\\n>>>\\n' >> \"$J\"; fi; done\nexec \"$ESPION_REEL\" \"$@\"\n",
    setup_call_cleanup(open(Script, write, S, [encoding(utf8)]), write(S, Texte), close(S)),
    process_create(path(chmod), ['+x', Script], []),
    setup_call_cleanup(open(Journal, write, S2), true, close(S2)).

% lot_espion(+Nom, +Docs, -Sorties, -JournalUdpipe, -EvenementsValider)
lot_espion(Nom, _, Sorties, JU, Ev) :- journal_espion(Nom, r(Sorties, JU, Ev)), !.
lot_espion(Nom, Docs, Sorties, JU, Ev) :-
    getenv('OEDIPAMAAS_UDPIPE', Reel),
    faux_udpipe(Faux, JournalU), dossier_neuf(D2), directory_file_path(D2, 'evenements.pl', JournalE),
    directory_file_path(D2, 'entree.jsonl', E), ecrire_entree(E, Docs),
    donnees('espion_commande.pl', Espion),
    lot_fichier(E, [], Espion, ['OEDIPAMAAS_UDPIPE'=Faux, 'ESPION_REEL'=Reel, 'ESPION_JOURNAL'=JournalU, 'D0_ESPION_JOURNAL'=JournalE], Sorties),
    read_file_to_string(JournalU, JU, [encoding(utf8)]),
    (   exists_file(JournalE) -> setup_call_cleanup(open(JournalE, read, S, [encoding(utf8)]), lire_refs(S, Ev), close(S)) ; Ev = [] ),
    assertz(journal_espion(Nom, r(Sorties, JU, Ev))).

% les documents où le titre est seul : le lecteur ne reçoit rien d'eux, le noyau n'a aucune assertion à traiter
docs_titres_seuls(Docs) :-
    findall(D, ( member(N, [texte_titre_fr_1, texte_titre_fr_2, texte_titre_en_1, texte_titre_en_2, champ_titre_fr, champ_titre_en, deux_titres]),
                 doc_declaration(N, D) ), Docs).

% un lot mêlé : des titres avec description (dont un qui nomme une personne absente, un qui contredit, un d'une autre langue), des textes de genre
% titre avec et sans description
docs_melanges(Docs) :-
    findall(Doc, ( member(P, [georges_fr, georges_en, contredit_lion_fr, contredit_lion_en, isaac_fr, langue_titre_en_desc_fr]),
                   paire(P, L, T, D), format(string(Id), "mel|~w", [P]), doc_paire(Id, L, T, D, _{}, Doc) ), Docs0),
    Docs1 = [_{id: "mel|texte_titre_et_description", texte: "Saint Jérôme et le lion", genre: "titre",
               description: "Un berger porte un agneau sur ses épaules, entouré de moutons.", langue: "fr"},
             _{id: "mel|texte_genre_titre_seul", texte: "Saint Georges et le dragon", genre: "titre", langue: "fr"}],
    append(Docs0, Docs1, Docs).

% les textes que le lecteur ne doit pas recevoir : les titres, chaînes entières et mots propres
titres_du_lot_melange(Titres) :-
    findall(T, ( member(P, [georges_fr, georges_en, contredit_lion_fr, contredit_lion_en, isaac_fr, langue_titre_en_desc_fr]), paire(P, _, T, _) ), T1),
    append(T1, ["Saint Jérôme et le lion", "Saint Georges et le dragon"], Titres).

:- begin_tests(espions_lecture_et_assertions, [condition(chaine_ou_saut(espions_lecture_et_assertions))]).

% R3 (lecture) : aucun titre n'est donné au lecteur (UDPipe), ni en chaîne entière ni par ses mots propres, y compris dans l'analyse par lot ;
% contrôle négatif : le lecteur reçoit bien les descriptions
test(le_lecteur_ne_recoit_aucun_titre) :-
    docs_melanges(Docs), lot_espion(melange, Docs, _, JU, _),
    titres_du_lot_melange(Titres),
    findall(T, ( member(T, Titres), sub_string(JU, _, _, _, T) ), Recus),
    assertion(Recus == []),
    % ce qui est propre aux titres (absent de toutes les descriptions du lot) n'est pas non plus dans le journal
    findall(D, ( member(Doc, Docs), get_dict(description, Doc, D) ), Ds), atomic_list_concat(Ds, ' ', DescAll),
    findall(M, ( member(T, Titres), mots(T, Ms), member(M, Ms) ), Ms0), sort(Ms0, Mots),
    plier(DescAll, PD), plier(JU, PJ),
    findall(M, ( member(M, Mots), \+ sub_string(PD, _, _, _, M), sub_string(PJ, _, _, _, M) ), MotsRecus),
    assertion(MotsRecus == []),
    % le contrôle : les descriptions, elles, sont lues
    forall(member(D, Ds), ok(sub_string(JU, _, _, _, D), description_absente_du_journal_du_lecteur(D))).

% R3 (lecture), R5 : un lot de titres seuls (champ titre, texte de genre titre) : le lecteur ne reçoit aucun texte de document
test(un_lot_de_titres_seuls_n_envoie_rien_au_lecteur) :-
    docs_titres_seuls(Docs), lot_espion(titres_seuls, Docs, Sorties, JU, _),
    forall(( member(D, Docs), ( get_dict(titre, D, T) ; get_dict(texte, D, T) ) ), ok(\+ sub_string(JU, _, _, _, T), titre_lu_par_le_lecteur(T))),
    forall(member(S, Sorties), ( get_dict(codes, S, Cs), ok(Cs == [], S), ok(get_dict(erreur, S, null), S) )).

% R3 (assertions) : aucune assertion de modalité `titre` n'est jamais produite sur le chemin du noyau ; la fin du titre reste 0 (dit_par_le_titre
% n'est plus appelé, ou seulement avec la fin 0, qui n'y change rien). Contrôle négatif : le noyau a bien reçu des assertions (le lot de descriptions)
test(aucune_assertion_de_modalite_titre) :-
    docs_melanges(Docs), lot_espion(melange, Docs, _, _, Ev),
    findall(E, ( member(E, Ev), E = valider(_, oui) ), AvecTitre), assertion(AvecTitre == []),
    findall(Fin, member(texte_et_titre(Fin), Ev), Fins), assertion(\+ ( member(F, Fins), F \== 0 )),
    findall(Fin, member(dit_par_le_titre(Fin), Ev), Appels), assertion(\+ ( member(F, Appels), F \== 0 )),
    findall(N, ( member(valider(N, _), Ev), integer(N), N > 0 ), Ns), assertion(Ns \== []).

% R3, R5 : un lot de titres seuls ne produit aucune assertion pour le noyau. La commande en fait passer quelques-unes quand le lot a un document à lire
% (des sondes du lecteur, une série par langue du lot, que nul document n'a produites : mêmes événements pour un lot d'un titre français et d'un
% titre anglais et pour un lot de sept titres) : l'écart d'événements entre ces deux lots serait celui des titres, et il doit être nul. Contrôle
% négatif : une description ajoutée au lot de référence, elle, en ajoute.
test(un_lot_de_titres_seuls_ne_produit_aucune_assertion) :-
    docs_titres_seuls(Docs), doc_declaration(texte_titre_fr_1, Fr), doc_declaration(texte_titre_en_1, En), Ref = [Fr, En],
    lot_espion(titres_seuls, Docs, _, _, Ev7), lot_espion(deux_titres_seuls, Ref, _, _, Ev1),
    findall(valider(N, M), member(valider(N, M), Ev7), V7), findall(valider(N, M), member(valider(N, M), Ev1), V1),
    assertion(V7 == V1),
    assertion(\+ memberchk(valider(_, oui), V7)),
    description_exemple(fr, D), lot_espion(deux_titres_une_description, [Fr, En, _{id: "d", description: D, langue: "fr"}], _, _, Ev2),
    findall(valider(N, M), member(valider(N, M), Ev2), V2),
    length(V1, L1), length(V2, L2), assertion(L2 > L1).

:- end_tests(espions_lecture_et_assertions).

% ------------------------------------------------------------------------------------------------------------------
% R1 : le genre par défaut (--genre) fait d'un texte sans genre un titre ; un genre explicite l'emporte. La commande en mode --texte.

docs_genre_defaut([ _{id: "gd|sans_genre", texte: "Saint Jérôme et le lion", langue: "fr"},
                    _{id: "gd|genre_description", texte: "Saint Jérôme et le lion", genre: "description", langue: "fr"},
                    _{id: "gd|genre_titre", texte: "Saint Georges et le dragon", genre: "titre", langue: "fr"} ]).

:- begin_tests(genre_par_defaut_et_ligne_de_commande, [condition(chaine_ou_saut(genre_par_defaut_et_ligne_de_commande))]).

% --genre titre : un texte sans genre est une déclaration (aucun code, déclaration rendue) ; un genre explicite `description` est analysé
test(genre_par_defaut_titre_fait_du_texte_sans_genre_un_titre) :-
    docs_genre_defaut(Docs), lot(genre_titre, Docs, ['--genre', titre], Sorties),
    par_id(Sorties, "gd|sans_genre", S1), par_id(Sorties, "gd|genre_description", S2), par_id(Sorties, "gd|genre_titre", S3),
    ok(get_dict(codes, S1, []), S1), ok(declaration_contient(S1, "Saint Jérôme et le lion"), S1),
    get_dict(codes, S2, Cs2), ok(Cs2 \== [], S2), champs_additifs(S2, A2), assertion(A2 == []),
    ok(get_dict(codes, S3, []), S3), ok(declaration_contient(S3, "Saint Georges et le dragon"), S3).

% négatif : sans --genre titre, le même texte sans genre est analysé, sans déclaration
test(sans_genre_par_defaut_titre_le_texte_est_analyse) :-
    docs_genre_defaut(Docs), lot(genre_defaut, Docs, [], Sorties),
    par_id(Sorties, "gd|sans_genre", S1),
    get_dict(codes, S1, Cs1), ok(Cs1 \== [], S1), champs_additifs(S1, A1), assertion(A1 == []).

% un genre explicite `titre` est une déclaration, avec ou sans --genre
test(genre_titre_explicite_est_une_declaration_quel_que_soit_le_defaut) :-
    docs_genre_defaut(Docs), lot(genre_defaut, Docs, [], Sorties), par_id(Sorties, "gd|genre_titre", S3),
    ok(get_dict(codes, S3, []), S3), ok(declaration_contient(S3, "Saint Georges et le dragon"), S3).

% --texte avec --genre titre : une déclaration, aucun code (la ligne est sur la sortie standard) ; sans --genre : analysé
test(mode_texte_genre_titre) :-
    base_ci(B),
    commande_pl(Cmd),
    lancer(Cmd, ['--base', B, '--texte', 'Saint Jérôme et le lion', '--genre', titre, '--langue', fr], [], Exit, Out, Err),
    assertion(Exit == 0), ( Exit == 0 -> true ; format(user_error, "~s~n", [Err]) ),
    derniere_ligne_json(Out, S), ok(get_dict(codes, S, []), S), ok(get_dict(erreur, S, null), S),
    ok(declaration_contient(S, "Saint Jérôme et le lion"), S),
    lancer(Cmd, ['--base', B, '--texte', 'Saint Jérôme et le lion', '--langue', fr], [], Exit2, Out2, _),
    assertion(Exit2 == 0), derniere_ligne_json(Out2, S2),
    get_dict(codes, S2, Cs2), ok(Cs2 \== [], S2), champs_additifs(S2, A2), assertion(A2 == []).

derniere_ligne_json(Out, D) :-
    split_string(Out, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls), last(Ls, L), atom_json_dict(L, D, []).

:- end_tests(genre_par_defaut_et_ligne_de_commande).

% ------------------------------------------------------------------------------------------------------------------
% A1 (C4, côté CI) : test DIFFÉRENTIEL, sans empreinte figée. Pour des documents sans titre, plusieurs écritures équivalentes d'après la doc (R1 : le texte d'un
% genre autre que titre est la description ; le genre par défaut est `inconnu`) ont la même sortie, aucun champ additif, et le protocole est la 1.9
% (hors le nom du champ source de chaque témoin, contrôlé variante par variante).

docs_differentiel(Docs) :-
    donnees_ci_descriptions(Ds), findall(T, member(d(fr, T), Ds), TFr), findall(T, member(d(en, T), Ds), TEn),
    TFr = [F1, _, F3|_], TEn = [E1, E2|_],
    Cas = [fr-F1, fr-F3, en-E1, en-E2],
    findall(Doc, ( nth1(N, Cas, L-D), member(B, [aucun, 5]), member(V, [a, b, c, d, e]), chaine(L, LS),
                   format(string(Id), "diff|~w|~w|~w", [N, V, B]), options_budget(B, Opts),
                   variante_sans_titre(V, Id, LS, D, Opts, Doc) ), Docs).

variante_sans_titre(a, Id, L, D, O, _{id: Id, description: D, langue: L, options: O}).
variante_sans_titre(b, Id, L, D, O, _{id: Id, texte: D, langue: L, options: O}).
variante_sans_titre(c, Id, L, D, O, _{id: Id, description: D, genre: "inconnu", langue: L, options: O}).
variante_sans_titre(d, Id, L, D, O, _{id: Id, texte: D, genre: "inconnu", langue: L, options: O}).
variante_sans_titre(e, Id, L, D, O, _{id: Id, titre: "   ", description: D, langue: L, options: O}).      % un champ titre blanc n'est pas un titre

champ_de_la_variante(a, "description").
champ_de_la_variante(b, "texte").
champ_de_la_variante(c, "description").
champ_de_la_variante(d, "texte").
champ_de_la_variante(e, "description").

:- begin_tests(sans_titre_differentiel, [condition(chaine_ou_saut(sans_titre_differentiel))]).

test(des_ecritures_equivalentes_sans_titre_ont_la_meme_sortie_sans_champ_additif) :-
    docs_differentiel(Docs), lot(differentiel, Docs, [], Sorties),
    findall(Pb,
            ( member(N, [1, 2, 3, 4]), member(B, [aucun, 5]),
              format(string(Ia), "diff|~w|a|~w", [N, B]), par_id(Sorties, Ia, Sa), sortie_sans_id(Sa, Ea), sans_champ_du_temoin("description", Ea, Fa),
              member(V, [a, b, c, d, e]), format(string(Iv), "diff|~w|~w|~w", [N, V, B]), par_id(Sorties, Iv, Sv), champ_de_la_variante(V, Champ),
              (   get_dict(erreur, Sv, E), E \== null -> Pb = erreur(Iv)
              ;   champs_additifs(Sv, Cs), Cs \== [] -> Pb = champ_additif(Iv, Cs)
              ;   get_dict(protocole, Sv, P), P \== "1.11" -> Pb = protocole(Iv, P)
              ;   sortie_sans_id(Sv, Ev), \+ sans_champ_du_temoin(Champ, Ev, _) -> Pb = champ_du_temoin(Iv, Champ)
              ;   sortie_sans_id(Sv, Ev), sans_champ_du_temoin(Champ, Ev, Fv), Fv \== Fa -> cles_ecart(Fv, Fa, Cles), Pb = difference(Iv, Cles) ) ),
            Problemes),
    rapporter(Problemes), assertion(Problemes == []).

% contrôle : ces documents sont bien analysés (des codes) et le budget 5 interrompt (le différentiel couvre le calcul complet et le calcul sous budget)
test(le_differentiel_n_est_pas_vide) :-
    docs_differentiel(Docs), lot(differentiel, Docs, [], Sorties),
    forall(member(N, [1, 2, 3, 4]),
           ( format(string(I0), "diff|~w|a|aucun", [N]), par_id(Sorties, I0, S0), get_dict(codes, S0, Cs), ok(Cs \== [], S0), ok(get_dict(complet, S0, true), S0),
             format(string(I5), "diff|~w|a|5", [N]), par_id(Sorties, I5, S5), ok(get_dict(complet, S5, false), S5) )).

:- end_tests(sans_titre_differentiel).

% ------------------------------------------------------------------------------------------------------------------
% V1 : le protocole est la 1.4 ; le validateur refuse declarations et figure dans les versions 1.0 à 1.3, accepte la 1.3 (et ses formes 1.2 et 1.1 déduites) sans eux.
% C2 : figure exige declarations, une ligne sans erreur, des coûts nuls ; declarations est refusé sur une ligne d'erreur d'entrée.

% la 1.3 se déduit de la 1.4 en retirant ses champs additifs ; la 1.2 en retirant en plus les champs de la 1.3 (docs/INTEGRATION_NOYAU.md, « Protocole 1.3 ») ;
% la 1.1 en retirant en plus ceux de la 1.2 (usage par code, appui_lexical par preuve)
en_version(L14, "1.3", L) :-                % `lecture` est un champ de la 1.5 ; versions.k_rangs, usage.rang et le rang des preuves, de la 1.7 ; versions.second_rang, de la 1.8
    sans_champs_1_10(L14, L110),            % codes[].categorie et preuves[].identites, de la 1.10
    sans_champs_1_9(L110, L19),             % versions.politique, temoins, type_preuve, sans_lien_lexical (preuve et usage), de la 1.9
    sans_additifs(L19, L00), del(lecture, L00, L01), sans_champs_1_7(L01, L0), L = L0.put(protocole, "1.3").
en_version(L14, "1.2", L) :-
    en_version(L14, "1.3", L0), del(complet_diagnostic, L0, L1), del(interruption_diagnostique, L1, L2),
    sur_codes(retirer_1_3, L2, L3), L = L3.put(protocole, "1.2").
en_version(L14, "1.1", L) :-
    en_version(L14, "1.2", L0), sur_codes(retirer_1_2, L0, L1), L = L1.put(protocole, "1.1").

% sans_champs_1_10(+L0, -L) : la ligne sans ce que la 1.10 ajoute aux codes (versions.politique est retiré avec la 1.9) ; chaque champ
% est exigé présent avant d'être retiré
sans_champs_1_10(L0, L) :- sur_codes(sans_categorie_1_10, L0, L).
sans_categorie_1_10(C0, C) :-
    get_dict(categorie, C0, _), del(categorie, C0, Ca), get_dict(versions_libelle, Ca, _), del(versions_libelle, Ca, C1),
    get_dict(satisfaction, C1, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_identites_1_10, Ps0, Ps),
    C = C1.put(satisfaction, S0.put(preuves, Ps)).
% la 1.11 ajoute meme_sens_suppose, exigé présent de même
preuve_sans_identites_1_10(P0, P) :-
    get_dict(identites, P0, _), del(identites, P0, P1), get_dict(meme_sens_suppose, P1, _), del(meme_sens_suppose, P1, P).

% sans_champs_1_9(+L0, -L) : la ligne sans ce que la 1.9 ajoute ; chaque champ est exigé présent avant d'être retiré
sans_champs_1_9(L0, L) :-
    get_dict(versions, L0, V0), get_dict(politique, V0, _), del(politique, V0, V),
    sur_codes(sans_temoins_1_9, L0.put(versions, V), L).
sans_temoins_1_9(C0, C) :-
    get_dict(usage, C0, U0), get_dict(sans_lien_lexical, U0, _), del(sans_lien_lexical, U0, U),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_temoins_1_9, Ps0, Ps),
    C = C0.put(usage, U).put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_temoins_1_9(P0, P) :-
    get_dict(temoins, P0, _), get_dict(type_preuve, P0, _), get_dict(sans_lien_lexical, P0, _),
    del(temoins, P0, P1), del(type_preuve, P1, P2), del(sans_lien_lexical, P2, P).

% sans_champs_1_7(+L0, -L) : la ligne sans ce que la 1.7 et la 1.8 ajoutent (le rang vaut 1 ici : ces K ne publient aucun second rang)
sans_champs_1_7(L0, L) :-
    (   get_dict(versions, L0, V0) -> del(k_rangs, V0, Va), del(second_rang, Va, V), L1 = L0.put(versions, V) ; L1 = L0 ),
    sur_codes(sans_rang_1_7, L1, L).
sans_rang_1_7(C0, C) :-
    (   get_dict(usage, C0, U0), get_dict(rang, U0, R) -> assertion(R == 1), del(rang, U0, U), C1 = C0.put(usage, U) ; C1 = C0 ),
    (   get_dict(satisfaction, C1, S0), get_dict(preuves, S0, Ps0), is_list(Ps0)
    ->  maplist(preuve_sans_rang_1_7, Ps0, Ps), C = C1.put(satisfaction, S0.put(preuves, Ps))
    ;   C = C1
    ).
preuve_sans_rang_1_7(P0, P) :- ( get_dict(rang, P0, R) -> assertion(R == 1) ; true ), del(rang, P0, P).
sur_codes(Goal, L0, L) :-
    (   get_dict(codes, L0, Cs), is_list(Cs) -> maplist(Goal, Cs, Cs1), L = L0.put(codes, Cs1) ; L = L0 ).
retirer_1_3(C0, C) :-
    del(complet_diagnostic, C0, C1),
    (   get_dict(satisfaction, C1, Sat) -> del(necessaire_etat, Sat, Sat1), C = C1.put(satisfaction, Sat1) ; C = C1 ).
retirer_1_2(C0, C) :-
    del(usage, C0, C1),
    (   get_dict(satisfaction, C1, Sat), get_dict(preuves, Sat, Ps), is_list(Ps)
    ->  maplist([P0, P]>>del(appui_lexical, P0, P), Ps, Ps1), C = C1.put(satisfaction, Sat.put(preuves, Ps1))
    ;   C = C1 ).

erreurs_de(L, Es) :- protocole:valider_sortie(L, Es).

sortie_hors_mesures(J, K) :- del(couts_ms, J, K).

derniere_json_a2(Out, D) :-
    split_string(Out, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls), last(Ls, L), atom_json_dict(L, D, []).

% A2 (A1-1) : les défauts d'une ligne sans_description, et leur mutation d'une vraie ligne (sortie_decl(champ_titre_fr))
defaut_figure(codes_non_vides).
defaut_figure(sans_suffisante_non_vide).
defaut_figure(necessaire_interrompue).
defaut_figure(omis_non_nuls).
defaut_figure(complet_faux).
mutation_figure(codes_non_vides, L0, L) :-
    sortie_decl(texte_cartel, Lc), get_dict(codes, Lc, Cs), Cs = [C|_], L = L0.put(codes, [C]).
mutation_figure(sans_suffisante_non_vide, L0, L) :-
    L = L0.put(diagnostic, _{sans_suffisante: ["11H"], preuves_avant_interruption: []}).
mutation_figure(necessaire_interrompue, L0, L) :-
    L = L0.put(_{complet_diagnostic: false, interruption_diagnostique: _{cause: "budget", necessaires_interrompues: 1}}).
mutation_figure(omis_non_nuls, L0, L) :-
    L = L0.put(usages_filtres, _{retenus: ["certifie", "appui_lexical_direct", "exploratoire"], omis: _{hors_usage: 3}}).
mutation_figure(complet_faux, L0, L) :-
    L = L0.put(_{complet: false, interruption: _{cause: "budget", phase: "lecture"}, ecartes: null}).      % un document interrompu : ecartes null (5e précision)
mentionne(Es, Champ) :- member(erreur(Champ, _), Es), !.

:- begin_tests(protocole_1_4, [condition(chaine_ou_saut(protocole_1_4))]).

% V1 : toute ligne de sortie, d'un document analysé, sans description, en erreur, porte la 1.11 (version écrite depuis l'hypothèse de même sens)
test(toute_ligne_porte_le_protocole_1_11) :-
    lot_declaration(S1), lot_equivalence(S2), docs_differentiel(_), append(S1, S2, Toutes),
    findall(Id-P, ( member(S, Toutes), get_dict(protocole, S, P), P \== "1.11", get_dict(document, S, Id) ), Pbs),
    rapporter(Pbs), assertion(Pbs == []),
    assertion(Toutes \== []).

% V1 : une ligne 1.4 de chaque sorte est conforme (contrôle positif de ce qui suit)
test(les_lignes_1_4_sont_conformes) :-
    forall(member(N, [champ_titre_fr, deux_titres, titre_et_description_fr, texte_cartel, erreur_entree_sans_texte, erreur_entree_avec_titre]),
           ( sortie_decl(N, S), erreurs_de(S, Es), ok(Es == [], S) )).

% V1 : declarations et figure sont refusés dans les documents 1.0 à 1.3 (schéma fermé)
test(declarations_et_figure_sont_refuses_hors_1_4) :-
    sortie_decl(champ_titre_fr, L), ok(get_dict(figure, L, _), L), ok(get_dict(declarations, L, _), L),
    forall(member(V, ["1.0", "1.1", "1.2", "1.3"]),
           ( L1 = L.put(protocole, V), erreurs_de(L1, Es),
             ok(mentionne(Es, declarations), v(V, declarations)), ok(mentionne(Es, figure), v(V, figure)) )),
    sortie_decl(titre_et_description_fr, L2),
    forall(member(V, ["1.0", "1.1", "1.2", "1.3"]),
           ( L3 = L2.put(protocole, V), erreurs_de(L3, Es3), ok(mentionne(Es3, declarations), v(V, declarations_avec_description)) )).

% V1 : le validateur accepte les formes 1.3, 1.2 et 1.1 d'une même ligne sans ces champs (déduites de la 1.4 : voir en_version/3 ; la 1.0 a sa forme propre,
% couverte par tests/plunit/test_protocole.pl)
test(les_formes_1_1_a_1_3_sans_ces_champs_sont_acceptees) :-
    forall(( member(N, [texte_cartel, texte_sans_genre]), member(V, ["1.3", "1.2", "1.1"]) ),
           ( sortie_decl(N, L14), en_version(L14, V, L), erreurs_de(L, Es), ( Es == [] -> true ; format(user_error, "  ~w ~w : ~p~n", [N, V, Es]), fail ) )).

% C2 : figure sans declarations est refusé
test(figure_sans_declarations_est_refuse) :-
    sortie_decl(champ_titre_fr, L), del(declarations, L, L1), erreurs_de(L1, Es), ok(Es \== [], L1).

% C2 : figure sur une ligne en erreur est refusé (contrôle : la ligne d'erreur seule est conforme)
test(figure_sur_une_ligne_en_erreur_est_refuse) :-
    sortie_decl(erreur_entree_sans_texte, L), erreurs_de(L, E0), ok(E0 == [], L),
    L1 = L.put(figure, "sans_description"), erreurs_de(L1, Es), ok(Es \== [], L1),
    L2 = L1.put(declarations, _{titre: "Saint Jérôme et le lion"}), erreurs_de(L2, Es2), ok(Es2 \== [], L2).

% C2 : figure avec des coûts non nuls est refusé (contrôle : les coûts nuls, eux, sont acceptés)
test(figure_avec_des_couts_non_nuls_est_refuse) :-
    sortie_decl(champ_titre_fr, L), get_dict(couts_ms, L, C0), assertion(is_dict(C0)),
    dict_pairs(C0, _, Ps), forall(member(_-V, Ps), assertion(V =:= 0)),
    L1 = L.put(couts_ms, _{lecture: 300.0, compilation: 1.0, indexation: 2.0, raisonnement: 100.0, verification: 40.0}),
    erreurs_de(L1, Es), ok(Es \== [], L1).

% C2 : declarations sur une ligne d'erreur d'entrée est refusé
test(declarations_sur_une_ligne_d_erreur_d_entree_est_refuse) :-
    forall(member(N, [erreur_entree_avec_titre, erreur_entree_sans_texte]),
           ( sortie_decl(N, L), L1 = L.put(declarations, _{titre: "Saint Jérôme et le lion"}), erreurs_de(L1, Es), ok(Es \== [], L1) )).

% A2 (A1-1) : une ligne figure: "sans_description" n'affirme aucun code calculé. Défauts refusés : des codes, sans_suffisante non vide, une nécessaire interrompue,
% des omis non nuls, complet faux. Chaque défaut est écrit une fois comme mutation d'une vraie ligne sans_description ; contrôle de sensibilité : la même mutation,
% sans figure ni declarations (un document analysé ordinaire), est conforme : le refus vient donc bien du motif, non d'une mutation mal formée.
test(figure_avec_un_defaut_de_codes_calcules_est_refusee, [forall(defaut_figure(Nom))]) :-
    sortie_decl(champ_titre_fr, L0), erreurs_de(L0, E0), ok(E0 == [], L0),                                       % la ligne de départ est conforme
    mutation_figure(Nom, L0, L1),
    erreurs_de(L1, Es), ok(Es \== [], Nom-L1),                                                                   % refusée avec figure
    del(figure, L1, L2), del(declarations, L2, L2b),
    L3 = L2b.put(lecture, _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0}),       % un document analysé ordinaire porte `lecture` en 1.5 (D0-b)
    erreurs_de(L3, Es3),
    ( Es3 == [] -> true ; format(user_error, "  contrôle ~w : mutation mal formée sans figure : ~p~n", [Nom, Es3]), fail ).

% A2 (A1-1), positif : la forme correcte (toutes les listes vides, aucune interruption, omis nuls) est acceptée
test(figure_avec_des_listes_vides_et_des_omis_nuls_est_acceptee) :-
    sortie_decl(champ_titre_fr, L0),
    forall(member(Maj, [_{}, _{diagnostic: _{sans_suffisante: [], preuves_avant_interruption: []}},
                        _{usages_filtres: _{retenus: ["certifie", "appui_lexical_direct", "exploratoire"], omis: _{hors_usage: 0}}}]),
           ( L1 = L0.put(Maj), erreurs_de(L1, Es), ok(Es == [], Maj-L1) )).

:- end_tests(protocole_1_4).

% ------------------------------------------------------------------------------------------------------------------
% V2 : le genre `titre` qualifie le champ texte, jamais la lecture d'une description. {texte: X, genre: "titre", description: D} a la même sortie de figure que
% {titre: X, description: D}, empreinte de graphe comprise (le graphe porte doc(L, Genre)), en calcul complet et sous budget ; avec --genre titre par défaut,
% la description est lue avec le genre `inconnu`.

paires_v2([georges_fr, contredit_lion_en, isaac_fr, georges_en]).

docs_v2(Docs) :-
    paires_v2(Ps),
    findall(Doc, ( member(P, Ps), paire(P, L, T, D), chaine(L, LS), member(B, [aucun, 5, 20]), options_budget(B, O),
                   (   format(string(I), "v2|~w|tgd|~w", [P, B]), Doc = _{id: I, texte: T, genre: "titre", description: D, langue: LS, options: O}
                   ;   format(string(I), "v2|~w|td|~w", [P, B]), Doc = _{id: I, titre: T, description: D, langue: LS, options: O} ) ), Docs).

% les documents du genre par défaut : la description seule, avec un titre, avec un texte de genre titre
docs_v2_defaut(Docs) :-
    findall(Doc, ( member(P, [georges_fr, georges_en]), paire(P, L, T, D), chaine(L, LS),
                   (   format(string(I), "def|~w|d", [P]), Doc = _{id: I, description: D, langue: LS}
                   ;   format(string(I), "def|~w|td", [P]), Doc = _{id: I, titre: T, description: D, langue: LS}
                   ;   format(string(I), "def|~w|tgd", [P]), Doc = _{id: I, texte: T, genre: "titre", description: D, langue: LS} ) ), Docs).

% sans_defaut(+Sortie, -Reste) : la sortie de figure sans le réglage `genre_par_defaut` de versions.reglages, seule chose que --genre titre change dans `versions`
sans_defaut(S, R) :-
    sortie_de_figure(S, F0),
    (   get_dict(versions, F0, V), get_dict(reglages, V, Rg)
    ->  del(genre_par_defaut, Rg, Rg1), V1 = V.put(reglages, Rg1), R = F0.put(versions, V1)
    ;   R = F0
    ).

:- begin_tests(genre_de_lecture, [condition(chaine_ou_saut(genre_de_lecture))]).

test(texte_de_genre_titre_et_description_equivaut_a_titre_et_description_complet_et_sous_budget) :-
    docs_v2(Docs), lot(v2, Docs, [], Sorties), paires_v2(Ps),
    findall(P-B-Cles, ( member(P, Ps), member(B, [aucun, 5, 20]),
                        format(string(I1), "v2|~w|tgd|~w", [P, B]), format(string(I2), "v2|~w|td|~w", [P, B]),
                        par_id(Sorties, I1, S1), par_id(Sorties, I2, S2),
                        sortie_sans_id(S1, F1), sortie_sans_id(S2, F2), F1 \== F2, cles_ecart(F1, F2, Cles) ),
            Ecarts),
    rapporter(Ecarts), assertion(Ecarts == []).

% contrôles : les documents sont analysés ; le budget 5 interrompt ; les empreintes de graphe existent (l'égalité les couvre)
test(les_documents_v2_sont_analyses_et_portent_des_empreintes_de_graphe) :-
    docs_v2(Docs), lot(v2, Docs, [], Sorties), paires_v2(Ps),
    forall(member(P, Ps),
           ( format(string(I1), "v2|~w|tgd|aucun", [P]), par_id(Sorties, I1, S1), get_dict(codes, S1, Cs), ok(Cs \== [], S1),
             sortie_texte(S1, T1), empreintes_de_graphe(T1, H), ok(H \== [], S1),
             format(string(I5), "v2|~w|tgd|5", [P]), par_id(Sorties, I5, S5), ok(get_dict(complet, S5, false), S5) )).

% défaut --genre titre : la description est lue avec le genre `inconnu` : la sortie de figure est celle du lot sans --genre
test(avec_genre_titre_par_defaut_la_description_est_lue_avec_le_genre_inconnu) :-
    docs_v2_defaut(Docs), lot(defaut_inconnu, Docs, [], Sans), lot(defaut_titre, Docs, ['--genre', titre], Avec),
    findall(Id-Cles, ( member(S, Docs), get_dict(id, S, Id), par_id(Sans, Id, A), par_id(Avec, Id, B),
                       sans_defaut(A, FA), sans_defaut(B, FB), FA \== FB, cles_ecart(FA, FB, Cles) ), Ecarts),
    rapporter(Ecarts), assertion(Ecarts == []),
    % et les trois écritures ont, avec --genre titre, la même sortie de figure
    forall(member(P, [georges_fr, georges_en]),
           ( format(string(I0), "def|~w|d", [P]), format(string(I1), "def|~w|td", [P]), format(string(I2), "def|~w|tgd", [P]),
             par_id(Avec, I0, S0), par_id(Avec, I1, S1), par_id(Avec, I2, S2),
             sortie_de_figure(S0, F0), sortie_de_figure(S1, F1), sortie_de_figure(S2, F2),
             ok(F0 == F1, S1), ok(F1 == F2, S2), get_dict(codes, S0, Cs), ok(Cs \== [], S0) )).

:- end_tests(genre_de_lecture).

% ------------------------------------------------------------------------------------------------------------------
% C3 : le manifeste compte à part les documents sans description et les exclut des agrégats par phase.
% Lot mixte : 2 documents sans description, 3 descriptions, 1 erreur d'entrée. Les agrégats de chaque phase portent sur les 3 documents analysés : le nombre de
% documents est 3 et la médiane (impaire) est la valeur du milieu des trois durées lues dans les lignes de sortie (arrondies à 0,001 : tolérance de 0,0015).

docs_manifeste(Docs) :-
    donnees_ci_descriptions(Ds), findall(T, member(d(fr, T), Ds), [F1, F2|_]), findall(T, member(d(en, T), Ds), [E1|_]),
    Docs = [ _{id: "m|sans1", titre: "Saint Jérôme et le lion", langue: "fr"},
             _{id: "m|d1", description: F1, langue: "fr"},
             _{id: "m|erreur", langue: "fr"},
             _{id: "m|sans2", texte: "Saint George and the dragon", genre: "titre", langue: "en"},
             _{id: "m|d2", description: F2, langue: "fr"},
             _{id: "m|d3", description: E1, langue: "en"} ].

mediane3(Xs, M) :- msort(Xs, [_, M, _]).

:- begin_tests(manifeste_sans_description, [condition(chaine_ou_saut(manifeste_sans_description))]).

test(le_manifeste_compte_a_part_les_documents_sans_description_et_les_exclut_des_agregats) :-
    docs_manifeste(Docs), dossier_neuf(Dir), directory_file_path(Dir, 'entree.jsonl', E), ecrire_entree(E, Docs),
    commande_pl(Cmd), lot_fichier_exit(E, [], Cmd, [], Exit, Sorties, M),
    assertion(Exit == 0), assertion(is_dict(M)),
    get_dict(documents, M, ND), get_dict(erreurs, M, NE), assertion(ND == 6), assertion(NE == 1),
    ok(compteur_sans_description(M, 2), M),
    get_dict(couts_ms, M, CM),
    forall(member(Ph, [lecture, compilation, indexation, raisonnement, verification]),
           ( get_dict(Ph, CM, A), assertion(is_dict(A)),
             get_dict(documents, A, Nd), ok(Nd == 3, Ph),
             findall(V, ( member(Id, ["m|d1", "m|d2", "m|d3"]), par_id(Sorties, Id, S), get_dict(couts_ms, S, C), get_dict(Ph, C, V) ), Vs),
             length(Vs, 3), mediane3(Vs, Med), sum_list(Vs, Somme), Moy is Somme / 3, max_list(Vs, Max),
             get_dict(mediane, A, MM), get_dict(somme, A, MS), get_dict(moyenne, A, MY), get_dict(max, A, MX),
             ok(abs(MM - Med) < 0.0015, mediane(Ph, MM, Med)), ok(abs(MS - Somme) < 0.005, somme(Ph, MS, Somme)),
             ok(abs(MY - Moy) < 0.002, moyenne(Ph, MY, Moy)), ok(abs(MX - Max) < 0.0015, max(Ph, MX, Max)) )).

% négatif : un lot sans document sans description n'a pas de compteur non nul (la clé, si elle est écrite, vaut 0) ; ses agrégats portent sur tous ses documents sans erreur
test(un_lot_sans_document_sans_description_a_un_compteur_nul_ou_absent) :-
    docs_manifeste(Docs), include([D]>>get_dict(description, D, _), Docs, Ds0), Ds0 = [_|_],
    dossier_neuf(Dir), directory_file_path(Dir, 'entree.jsonl', E), ecrire_entree(E, Ds0),
    commande_pl(Cmd), lot_fichier_exit(E, [], Cmd, [], Exit, _, M), assertion(Exit == 0),
    (   compteur_sans_description(M, N) -> assertion(N == 0) ; true ),
    get_dict(couts_ms, M, CM), get_dict(lecture, CM, A), get_dict(documents, A, Nd), assertion(Nd == 3).

% A2 (A1-1) : le manifeste borne documents_sans_description par documents - erreurs (un document en erreur d'entrée n'est jamais sans description).
% Lot mixte : documents 6, erreurs 1, sans description 2. Positif : le manifeste réel est conforme ; la borne (5) l'est aussi. Négatif : 6 (= documents, déjà
% au-dessus de documents - erreurs) et 7 sont refusés. Limite : 0 est accepté.
test(le_compteur_du_manifeste_est_borne_par_documents_moins_erreurs) :-
    docs_manifeste(Docs), dossier_neuf(Dir), directory_file_path(Dir, 'entree.jsonl', E), ecrire_entree(E, Docs),
    commande_pl(Cmd), lot_fichier_exit(E, [], Cmd, [], Exit, _, M), assertion(Exit == 0),
    protocole:valider_manifeste(M, E0), ok(E0 == [], M),
    forall(member(N, [0, 2, 5]), ( M1 = M.put(documents_sans_description, N), protocole:valider_manifeste(M1, Es1), ok(Es1 == [], N-Es1) )),
    forall(member(N, [6, 7]), ( M2 = M.put(documents_sans_description, N), protocole:valider_manifeste(M2, Es2), ok(Es2 \== [], N-M2) )).

:- end_tests(manifeste_sans_description).

% ------------------------------------------------------------------------------------------------------------------
% C1, C10 : la ligne de commande. C8 : une ligne sortie_non_conforme garde la déclaration.

:- begin_tests(commande_a1, [condition(chaine_ou_saut(commande_a1))]).

% C1 : --texte avec un texte blanc : le refus du lot (texte_absent), code de sortie non nul, sans ligne « sans_description » ; --texte "" (option vide : la commande
% la lit comme absente, erreur d'usage) : code non nul aussi ; contrôle : un vrai texte passe
test(texte_blanc_en_mode_texte_est_refuse) :-
    base_ci(B), commande_pl(Cmd),
    forall(member(T, ["   ", " \t "]),
           ( lancer(Cmd, ['--base', B, '--texte', T, '--langue', fr], [], Exit, Out, Err),
             ok(Exit \== 0, texte_blanc(T, Exit)),
             string_concat(Out, Err, Sortie), ok(sub_string(Sortie, _, _, _, "texte_absent"), texte_blanc_sans_code(T)),
             ok(\+ sub_string(Out, _, _, _, "sans_description"), texte_blanc_sans_description(T)) )),
    lancer(Cmd, ['--base', B, '--texte', "", '--langue', fr], [], Exit1, _, _), assertion(Exit1 \== 0),
    lancer(Cmd, ['--base', B, '--texte', 'Saint Jérôme et le lion', '--genre', titre, '--langue', fr], [], Exit2, _, _),
    assertion(Exit2 == 0).

% A2 (A1-4, C10 annulé) : --raisonneur noyau-0.4 est l'alias documenté de noyau (comme en 16e54e6) : accepté, même sortie que noyau (hors durées) ;
% toute autre valeur (noyau-9, autre) est une erreur d'usage (code 2, rien sur la sortie standard, le message nomme l'option)
test(raisonneur_noyau_0_4_est_un_alias_de_noyau_et_une_autre_valeur_est_une_erreur_d_usage) :-
    base_ci(B), commande_pl(Cmd), T = 'Saint Jérôme et le lion',
    Base = ['--base', B, '--texte', T, '--genre', titre, '--langue', fr],
    append(Base, ['--raisonneur', noyau], A1), append(Base, ['--raisonneur', 'noyau-0.4'], A2),
    lancer(Cmd, A1, [], Exit1, Out1, _), lancer(Cmd, A2, [], Exit2, Out2, _),
    assertion(Exit1 == 0), assertion(Exit2 == 0),
    derniere_json_a2(Out1, J1), derniere_json_a2(Out2, J2),
    ok(sortie_hors_mesures(J1, K1), J1), ok(sortie_hors_mesures(J2, K2), J2), ok(K1 == K2, J1-J2),
    forall(member(V, ['noyau-9', autre, 'noyau-0.5']),
           ( append(Base, ['--raisonneur', V], A3), lancer(Cmd, A3, [], Exit3, Out3, Err3),
             ok(Exit3 == 2, V-Exit3), ok(Out3 == "", V-Out3), ok(sub_string(Err3, _, _, _, "raisonneur"), V-Err3) )).

% A2 (C1 restreint au noyau) : --texte "   " : avec le noyau, texte_absent et code 1 ; avec --raisonneur historique-t1t2, le chemin historique est gelé : la sortie de 16e54e6
% (une ligne erreur_historique avec son champ historique, code 0), sans texte_absent
test(texte_blanc_garde_le_comportement_historique_avec_le_raisonneur_historique) :-
    base_ci(B), commande_pl(Cmd),
    lancer(Cmd, ['--base', B, '--texte', "   ", '--langue', fr, '--raisonneur', 'historique-t1t2'], [], Exit, Out, Err),
    ok(Exit == 0, hist(Exit, Out, Err)),
    derniere_json_a2(Out, J), get_dict(erreur, J, Er), ok(is_dict(Er), J),
    get_dict(code, Er, Code), ok(Code == "erreur_historique", Er),
    ok(get_dict(historique, J, _), J),
    ok(\+ sub_string(Out, _, _, _, "texte_absent"), Out),
    lancer(Cmd, ['--base', B, '--texte', "   ", '--langue', fr, '--raisonneur', noyau], [], ExitN, OutN, _),
    ok(ExitN == 1, noyau(ExitN)), derniere_json_a2(OutN, JN), get_dict(erreur, JN, ErN), get_dict(code, ErN, CodeN), ok(CodeN == "texte_absent", ErN).

% C8 : une ligne sortie_non_conforme d'un document qui a un titre garde sa déclaration. La non-conformité est provoquée de l'extérieur : l'espion remplace le
% verdict du validateur pour le document nommé par D0_ESPION_REFUSER (aucun crochet dans le code de production).
test(une_ligne_sortie_non_conforme_garde_la_declaration) :-
    description_exemple(fr, D), T = "Saint Jérôme et le lion",
    Docs = [ _{id: "refuse", titre: T, description: D, langue: "fr"}, _{id: "temoin", titre: T, description: D, langue: "fr"} ],
    dossier_neuf(Dir), directory_file_path(Dir, 'entree.jsonl', E), ecrire_entree(E, Docs), donnees('espion_commande.pl', Espion),
    lot_fichier_exit(E, [], Espion, ['D0_ESPION_REFUSER'='refuse'], Exit, Sorties, _),
    assertion(Exit == 1),
    par_id(Sorties, "refuse", R), get_dict(erreur, R, Er), ok(get_dict(code, Er, "sortie_non_conforme"), R),
    ok(declaration_titre(R, T), R),
    par_id(Sorties, "temoin", Te), ok(get_dict(erreur, Te, null), Te), ok(declaration_titre(Te, T), Te),
    erreurs_de(R, Es), ok(Es == [], R).

:- end_tests(commande_a1).

% ------------------------------------------------------------------------------------------------------------------
% figer(+SortieJsonl, +Fichier) : écrit la référence figée à partir d'une sortie de la commande. À N'UTILISER QUE SUR LA BASE 16e54e6 (origin/main
% avant ce lot) : swipl -l tests/plunit/test_d0_titre.pl -g "figer('sortie.jsonl','sans_titre.attendu_16e54e6.pl')" -t halt

figer(Sortie, Fichier) :-
    lire_sorties(Sortie, Sorties),
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       ( format(S, "% Empreintes de la sortie de 16e54e6 sur sans_titre.entree.jsonl (voir l'en-tête de test_d0_titre.pl).~n", []),
                         forall(member(X, Sorties), ( empreintes_de(X, R), format(S, "~q.~n", [R]) )) ),
                       close(S)).
