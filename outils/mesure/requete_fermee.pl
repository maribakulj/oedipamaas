/*  La requête fermée de la VRAIE notation Iconclass sur un texte, avec son statut et ses atomes manquants, pour l'attribution des omissions
    (docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3). Il remplace, pour cet usage, le script de mesure hors dépôt complement.pl de la mesure NOYAU 0.4.

        swipl --stack-limit=3g outils/mesure/requete_fermee.pl PAIRES.tsv ENTREES.jsonl SORTIE_DOSSIER --base BASE --k DOSSIER_K
                                                             [--delai SECONDES] [--k-essai] [--ecraser]
                                                             [--graphes G.jsonl] [--requetes R.jsonl] [--sens S.jsonl]
                                                             [--ecrire-graphes F.jsonl]

    PAIRES.tsv     en-tête `id_texte<TAB>notation`, UTF-8, fin de ligne finale, une paire distincte par ligne.
    ENTREES.jsonl  le format de la commande (oedipamaas:lire_entree_jsonl/4) : {"id", "texte" | "titre" et "description", "langue", "genre", "options"} ;
                   une ligne que la commande refuserait, ou un identifiant répété, refuse tout le fichier ; les lignes vides sont ignorées.
    --k DOSSIER_K  obligatoire (un K compilé, chargé par outils/noyau/choix_k.pl) : aucun repli vers l'adaptateur historique ni vers un autre K ;
                   --k-essai accepte un K d'usage d'essai (usage(tests)), comme candidats_k.pl.
    --delai        secondes par TEXTE (lecture et toutes ses requêtes ; défaut 300) ; au-delà, le texte ou la paire a le statut `interrompu`.
                   L'analyse syntaxique, faite une fois par langue pour tout le lot (comme la commande), n'est pas comptée.
    SORTIE_DOSSIER neuf (sauf --ecraser) ; il reçoit requete_fermee.jsonl (une ligne par paire, dans l'ordre des paires) et
                   MANIFESTE_requete_fermee.json.

    Refus (code 2, avant toute écriture) : usage (--delai : un nombre fini > 0), paire mal formée ou répétée, entrée refusée, entrée qui porte
    options.budget ou options.delai_ms (l'outil ne les appliquerait pas : budget du noyau et --delai sont ceux du lot), texte absent, notation
    absente de l'index de la base pour la langue du texte, base incomplète, invalide (base_invalide : un fichier dont le chargement lève ou
    signale une erreur, par exemple de syntaxe) ou périmée (index_perime : la règle de la commande, dérogation
    OEDIPAMAAS_INDEX_PERIME=accepter, inscrite au manifeste et sur chaque ligne, champ index_perime), K refusé, sortie existante. Toute autre
    erreur arrête l'outil (code 1), sans sortie.
    Sont aussi des refus du lot (code 2), propres aux options de substitution ci-dessous (Amendement 3, A3-2) :
    sens_mot_non_normalise(Id, L, C, W, attendu(F)) (un mot restreint qui n'est pas la graphie que le noyau demande ou sa forme
    canonique) ; ecrire_graphes_sur_un_autre_fichier_du_lot, ecrire_graphes_dans_la_base, ecrire_graphes_dans_le_k,
    ecrire_graphes_est_un_dossier, ecrire_graphes_dossier_absent. Un fichier de --ecrire-graphes existant sans --ecraser est une
    erreur de permission (code 2 aussi).

    OPTIONS DE SUBSTITUTION (version 1.1 ; diagnostic seulement, toutes facultatives ; aucune n'est accessible depuis la commande ni
    depuis le K de production). Chaque ligne de requete_fermee.jsonl porte, même sans option, graphe_source (lu | donne), requete_source
    (index | donnee) et sens_restreints (liste, vide sans --sens) ; sans option, le reste de la ligne est celui de la version 1.0.
    Les fichiers sont des JSONL en UTF-8, un objet par ligne avec EXACTEMENT les champs dits (lignes vides ignorées ; une ligne mal
    formée, deux objets sur une ligne ou une clé répétée refusent le lot, code 2). Un terme Prolog est lu par term_string/2 sur un terme
    UNIQUE et CLOS (un texte vide, un texte qui contient autre chose après le terme, y compris « end_of_file. », une variable ou une
    quasi-citation : refus ; blancs et commentaires sont admis ; rien n'est exécuté).
    Priorité des statuts : sans_description > inexprimable > graphe_invalide > sans_requete.
    --graphes G      {"id": ID_TEXTE, "faits": "LISTE PROLOG D'ASSERTIONS"} : ce graphe remplace celui de lire_la_figure/5. Un texte des
                     paires sans ligne : refus (pas de repli vers le graphe lu) ; les lignes d'autres textes sont sans effet. Le graphe
                     est validé par assertions:valider/2 ; invalide, la paire a le statut graphe_invalide (erreurs en detail). Aucun texte
                     des paires n'est analysé (seul l'échauffement emploie UDPipe). Un texte sans description garde le statut
                     sans_description : sa ligne est exigée, son graphe est sans effet (dit sur la sortie d'erreur s'il n'est pas "[]").
    --requetes R     {"notation": N, "langue": "fr"|"en", "requete": "CORPS"} ou {"notation", "langue", "inexprimable": "RAISON"} : le corps
                     remplace la suffisante de l'index (la requête est requete(N, Corps)) ; une paire sans ligne pour (notation, langue du
                     texte) : refus. La notation reste exigée dans l'index (statut_compilation, type, raisons, famille en viennent).
                     inexprimable : statut inexprimable, RAISON en detail, sans satisfaction.
                     CONSTRUCTIONS ADMISES : et/1 et ou/1 (de listes) ; type/2 (variable, atome ou entier : un concept de K désigné
                     directement) ; propriete/2, evenement/2 (variable, atome) ; nom/2 (variable, liste non vide d'atomes) ; role/3
                     (variable, rôle, variable), les rôles de requetes:roles/1 ; relation/3 (variable, atome, variable) ; genre/1
                     (atome) ; meme/2 et distincts/2 (variables) ; nombre/2 (variable, entier >= 1 ; Amendement 2) ; variables v(atome).
                     Tout le reste est refusé (entre autres noeud/1), de même qu'un corps que requetes:bien_formee/2 refuse.
    --sens S         {"id": ID_TEXTE, "langue": "fr"|"en", "mot": M, "categorie": "n"|"a"|"v"|"r", "sens": [N, ...]} : pour ce texte seul, les
                     sens de K pour (langue, catégorie, mot) sont l'intersection de K:sens/4 et de la liste (N : un entier, ou la chaîne
                     qui écrit le sens). Un sens donné absent de K est signalé sur la ligne (sens_absent_de_k), jamais ajouté.
                     Une intersection VIDE (liste vide, ou aucun sens donné présent dans K) refuse le lot (sens_restriction_vide), pour
                     toute ligne du fichier, y compris d'un texte hors des paires : un mot restreint ne passe jamais par le repli sans
                     sens mot(L, W) de satisfaction.pl. Un fichier sans ligne ne restreint rien (dit sur la sortie d'erreur).
                     FORME DU MOT (refus sens_mot_non_normalise, avec la forme attendue) : M doit être exactement l'atome que le noyau
                     demande à K:sens/4, c'est-à-dire un mot des assertions du graphe (dans sa langue) ou le terme d'un atome d'une requête
                     du texte. K cherche un mot sous des clés normalisées (NFC, casse pliée, blancs réduits, « _ » et trait d'union lus
                     comme des espaces) alors que la restriction ne filtre que l'atome exact : une ligne est donc refusée quand le noyau
                     demande, pour ce texte, une autre graphie de mêmes clés qu'aucune ligne ne restreint (« Lion » pour « lion » ; si le
                     noyau demande les deux graphies, chacune a sa ligne). Un mot que le noyau ne demande pas pour le texte (absent, autre
                     langue, texte hors des paires) doit être canonique (NFC, casse pliée, ni « _ » ni blanc irrégulier ; le trait
                     d'union est gardé) ; il est alors admis, ne filtre rien, et le manifeste le dit (restrictions_sans_mot, ou
                     identifiants_hors_des_paires). Ce contrôle suit la lecture du texte : il précède toute écriture.
                     Il ne porte pas sur un texte dont le graphe donné est invalide (ses lignes sont graphe_invalide, priorités
                     ci-dessus) ni sur un texte dont la lecture est interrompue (règle des lignes interrompues) : leurs restrictions
                     ne refusent pas le lot pour ce motif et restent citées dans sens_restreints. Le refus d'une intersection vide, lui,
                     ne dépend pas du graphe (sens_restriction_vide, ou sens_mot_non_normalise quand la forme canonique du mot a
                     un des sens donnés).
                     Réalisation : un module dérivé de K par texte, qui délègue toute l'interface de K et ne filtre que sens/4 ; le module
                     K n'est pas modifié, rien n'est écrit. LIMITES :
                       - la restriction porte sur K:sens/4, qui sert aussi au TYPE d'un atome de la requête : si le mot restreint est aussi
                         le terme d'un atome de même catégorie (dans la langue du texte ; genre(T) est de catégorie n), les nœuds de ce type sont
                         restreints aussi, et l'atome reste satisfait par identité de sens. La ligne le dit : aussi_terme_de_la_requete: true (sur la ligne,
                         champ absent sinon, et sur le mot concerné dans sens_restreints) ;
                       - exhaustif/1, fondement/2 et les autres prédicats de K sont inchangés (un inventaire déclaré exhaustif le reste) ;
                       - une ligne (à intersection non vide) pour un texte hors des paires est sans effet, dite sur la sortie d'erreur et au
                         manifeste ;
                       - les tables du noyau sont par module : un texte restreint les recalcule (dans son délai).
    --ecrire-graphes F   le graphe lu de chaque texte, au format de --graphes (refusé avec --graphes ; fichier existant : --ecraser).
                     Refusés, même avec --ecraser : un chemin dans le dossier de la base ou dans celui de --k (chemin direct, lien de
                     dossier, lien dur, lien pendant), un fichier d'entrée (paires, entrées, --requetes, --sens) ou de sortie du lot,
                     liens symboliques suivis, un dossier, un chemin dont le dossier n'existe pas. Un fichier qui ne s'ouvre pas refuse le lot
                     (ecrire_graphes_non_ouvrable) avant toute autre écriture.
                     Un texte sans description : faits "[]" ; un texte dont la lecture est interrompue n'a pas de graphe, donc pas de
                     ligne (dit sur la sortie d'erreur et au manifeste).

    Ce que l'outil fait, sans refaire aucune règle (hors substitution demandée) :
      - la requête est la suffisante de requete_compilee/8 (BASE/requetes_index.pl), lue telle quelle, jamais recompilée ;
      - le graphe est celui que le chemin du noyau de la commande lit (oedipamaas:lire_la_figure/5 : texte de figure, genre, ancrage, récit
        rapporté, options.strict ; --strict et --experience de la commande n'ont pas d'équivalent ici), validé par assertions:valider/2 ;
      - le statut est celui de satisfaction:satisfaire/5 avec [langue_requete(L), temps(Reste du délai)] ; la requête et le texte ont la même langue.

    Correspondance avec complement.pl (champs de mêmes noms, mêmes valeurs) :
      statut, complet, detail, et, par atome, atome, sorte (lexical | role | nom | foncteur), categorie, type, candidats, mots_candidats,
      sans_sens, atteignant, mots, mots_atteignants, satisfait. Différences :
      - `satisfait` est écrit sur chaque atome (complement.pl ne le posait que sur les satisfaits) : true ou false quand le noyau rend
        partiel(Satisfaits, Manquants) (inconnue, incomplet), null sinon (etablie, etablie_sous_hypotheses, contradictoire, non_certifiee,
        ecartee : le noyau ne dit pas quels atomes le sont) ; un « manquant » est satisfait = false ;
      - `mots_sans_sens` (la liste que sans_sens compte) est ajouté ;
      - ne sont pas repris : premiere_preuve, natures, nb_preuves, occurrences, couverture_requete (hors de l'attribution de la requête fermée) ;
      - chaque ligne porte definition_candidats: "complement_04" ; un atome genre(T), dont les candidats ne sont calculés nulle part, porte
        candidats: null, candidats_calcules: false et la raison (complement.pl écrivait candidats: 0) : l'attribution ne peut pas en tirer
        la cause « lecteur ».
    DEUX CALCULS viennent de complement.pl et non du moteur : les candidats d'un atome (candidats_de_l_atome/3 : les mots des assertions de la
    bonne sorte, admissibles par assertions:admissible/2 ; pour un rôle ou un nom, le nombre d'assertions, admissibles ou non) et
    l'accessibilité d'un type par K:sous/2 depuis un sens d'un mot (atteint_type/6, docs/NOYAU_0_4.md, § 3.1). Ils servent seulement à
    l'attribution ; le statut est celui du noyau. Le noyau choisit lui aussi des candidats, AUTREMENT (satisfaction.pl, qualifie/5 et
    appui_core/8 : tout énonciateur ; les participants d'un événement ne sont pas exigés). La définition de complement.pl est gardée pour la
    comparabilité avec la mesure NOYAU 0.4. Un atome porte candidats_plus_stricts_que_le_noyau: true (champ absent sinon) quand cette
    définition peut écarter ce que le noyau retient ; la mesure ne l'attribue alors jamais au lecteur :
      - il est satisfait avec 0 candidat ;
      - c'est un atome role ou evenement (participants d'un événement) ;
      - c'est un atome type, propriete ou relation et le graphe a une assertion positive, affirmée, de portée « représenté » dont
        l'énonciateur n'est pas l'auteur.
    LECTURE DES CHAMPS : satisfait: null ne veut PAS dire « tous satisfaits » (le noyau ne le dit pas pour ce statut) ; atteignant: 0 sur un
    atome satisfait vient du repli sans sens (le noyau satisfait alors l'atome sans chemin depuis un sens de K, seul compté par atteignant).
    satisfait: true se lit atome par atome : une ligne inconnue peut avoir tous ses atomes satisfaits pris isolément, quand ils ne le
    sont pas ensemble (variables partagées : même référent, même événement) ; la liste des manquants ne nomme pas alors l'échec conjoint.
    Le champ atomes ne liste pas les contraintes (meme, distincts, nombre) : une ligne inconnue dont tous les atomes sont satisfaits
    peut venir d'une contrainte comme d'un échec conjoint.
    Lancer avec LC_ALL=C.UTF-8 ; le K de E7 demande environ 6,6 Go au chargement (ulimit -v 9000000).  */
:- module(requete_fermee, []).
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas), []).
:- use_module(socle(assertions), []).
:- use_module(socle(satisfaction), []).
:- use_module(socle(requetes), []).
:- use_module(socle(udpipe), []).
:- use_module(library(json)).
:- use_module(library(crypto)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- use_module(library(time)).
:- use_module(library(gensym)).
:- use_module('../noyau/choix_k').
:- use_module('../../oedipamaas/k/cles', [cle_recherche/2, cles_du_lemme/2, variantes_fr_actives/0]).  % les clés sous lesquelles K cherche un mot
:- encoding(utf8).

version_outil("requete_fermee 1.1").
delai_par_defaut(300).

main :-
    set_stream(user_output, encoding(utf8)), set_stream(user_error, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    catch_with_backtrace(executer(Argv), error(E, Ctx), echec(E, Ctx)).

echec(E, Ctx) :-
    format(user_error, "requete_fermee : erreur : ~q~n", [E]),
    ( nonvar(Ctx), Ctx = context(_, Msg), nonvar(Msg) -> format(user_error, "  ~w~n", [Msg]) ; true ),
    (   refus_avant_ecriture(E) -> halt(2)
    ;   print_message(error, error(E, Ctx)), halt(1) ).            % une erreur qui n'est pas un refus : sa pile d'appel

% les erreurs qui sont des refus : levées avant la première écriture
refus_avant_ecriture(E) :- nonvar(E), functor(E, F, _), memberchk(F, [usage_incorrect, refus, index_perime, permission_error]).

refus(Terme) :- throw(error(refus(Terme), _)).

executer(Argv) :-
    get_time(T0),
    (   Argv = [Paires0, Entrees0, Sortie|Args] -> true
    ;   throw(error(usage_incorrect('swipl outils/mesure/requete_fermee.pl PAIRES.tsv ENTREES.jsonl SORTIE_DOSSIER --base BASE --k K [--delai S] [--k-essai] [--ecraser] [--graphes G] [--requetes R] [--sens S] [--ecrire-graphes F]'), _))
    ),
    options_k(Args, Opts, Rest),
    options_propres(Rest, Propres),
    verifier_options(Opts, Propres, Base0, Delai),
    sortie_dossier_neuve(Sortie, Opts),
    % --- tout ce qui peut être refusé, avant la première écriture ----------------------------------------------------------
    lire_paires(Paires0, Paires),
    lire_entrees(Entrees0, Docs),
    documents_des_paires(Paires, Docs, PaireDocs),
    verifier_base(Base0, Base),
    verifier_ecriture_graphes(Propres, Opts, Sortie, Base, [Paires0, Entrees0]),
    empreinte_dossier(Base, BaseEmp),
    controler_index(Base),
    charger_index(Base),
    requetes_des_paires(PaireDocs, Requetes0),
    lire_graphes_donnes(Propres, PaireDocs, Graphes),
    lire_requetes_donnees(Propres, Requetes0, Requetes),
    lire_sens_donnes(Propres, PaireDocs, SensLignes, SensHors),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K), k_mode_json(KInfo, Km),
    restrictions_de_k(K, SensLignes, Sens),
    forall(( member(Hors, SensHors), get_assoc(Hors, Sens, RsHors) ), controler_formes(Hors, [], RsHors)),
    % --- le moteur --------------------------------------------------------------------------------------------------------
    charger_moteur(Base),
    ( Graphes == aucun -> analyser_textes(Requetes, Analyses) ; empty_assoc(Analyses) ),
    echauffer(K, Requetes),
    get_time(T1),
    substitutions(Propres, Graphes, Sens, SensHors, Subst),
    evaluer_textes(K, Delai, Subst, Requetes, Analyses, Lignes, GraphesLus),
    get_time(T2),
    restrictions_sans_mot(Sens, Requetes, GraphesLus, SansMot),
    ecrire_sorties(Sortie, Paires0, Entrees0, Opts, Base, BaseEmp, K, Km, KInfo, Delai, Subst, SansMot, GraphesLus, Lignes, t(T0, T1, T2)),
    length(Lignes, N),
    format("~d paires : ~w~n", [N, Sortie]).

% --- les options -----------------------------------------------------------------------------------------------------------
options_propres(Rest, Dict) :- options_propres_(Rest, [], Ps), dict_pairs(Dict, o, Ps).
options_propres_([], Ps, Ps).
options_propres_([O, V|R], Ps0, Ps) :-
    nom_option(O, K), !,
    (   memberchk(K-_, Ps0) -> throw(error(usage_incorrect(option_repetee(O)), _)) ; true ),
    options_propres_(R, [K-V|Ps0], Ps).
options_propres_(R, _, _) :- throw(error(usage_incorrect(arguments_inconnus(R)), _)).
nom_option('--base', base).
nom_option('--delai', delai).
nom_option('--graphes', graphes).
nom_option('--requetes', requetes).
nom_option('--sens', sens).
nom_option('--ecrire-graphes', ecrire_graphes).

verifier_options(Opts, Propres, Base, Delai) :-
    (   get_dict(k, Opts, K) -> true ; throw(error(usage_incorrect('--k DOSSIER_K est obligatoire : aucun repli vers un autre K'), _)) ),
    (   K == historique -> throw(error(usage_incorrect('--k historique : refusé (aucun repli vers l\'adaptateur historique)'), _)) ; true ),
    (   exists_directory(K) -> true ; refus(k_introuvable(K)) ),
    (   get_dict(k_convention, Opts, _) -> throw(error(usage_incorrect('--k-convention : sans objet pour un K compilé'), _)) ; true ),
    (   get_dict(base, Propres, Base) -> true ; throw(error(usage_incorrect('--base BASE est obligatoire'), _)) ),
    (   get_dict(delai, Propres, D0)
    ->  (   atom_number(D0, Delai), Delai > 0 -> true ; throw(error(usage_incorrect(delai_non_positif(D0)), _)) ),
        (   Delai < inf -> true ; throw(error(usage_incorrect(delai_non_fini(D0)), _)) )
    ;   delai_par_defaut(Delai)
    ).

sortie_dossier_neuve(Sortie, Opts) :-
    (   exists_file(Sortie) -> refus(sortie_est_un_fichier(Sortie)) ; true ),
    (   exists_directory(Sortie), \+ get_dict(ecraser, Opts, true)
    ->  throw(error(permission_error(ecraser, dossier_de_sortie, Sortie), context(_, 'le dossier existe : une sortie ancienne ne se réécrit pas ; choisir un nouveau dossier, ou --ecraser')))
    ;   true ).

% --- les paires et les entrées ----------------------------------------------------------------------------------------------
lire_paires(Fichier, Paires) :-
    (   exists_file(Fichier) -> true ; refus(paires_introuvable(Fichier)) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    split_string(Texte, "\n", "", Ls0),
    (   append(Ls1, [""], Ls0) -> true ; refus(paires_sans_fin_de_ligne(Fichier)) ),
    (   Ls1 = [Entete|Ls] -> true ; refus(paires_vide(Fichier)) ),
    (   Entete == "id_texte\tnotation" -> true ; refus(paires_entete_inattendu(Entete)) ),
    (   Ls == [] -> refus(paires_sans_paire(Fichier)) ; true ),
    paires_lignes(Ls, 2, Paires),
    msort(Paires, Tri), sort(Paires, Uniques),
    (   length(Tri, N), length(Uniques, N) -> true
    ;   once(append(_, [P, P|_], Tri)), refus(paire_repetee(P)) ).

paires_lignes([], _, []).
paires_lignes([L|Ls], N, [p(Id, Notation)|Ps]) :-
    split_string(L, "\t", "", Cs),
    (   Cs = [Id, NotS], Id \== "", NotS \== "", string_codes(L, Codes), \+ memberchk(0'\r, Codes), \+ memberchk(0, Codes), \+ memberchk(0xFFFD, Codes)
    ->  true
    ;   refus(paire_mal_formee(ligne(N), L)) ),
    atom_string(Notation, NotS),
    N1 is N + 1, paires_lignes(Ls, N1, Ps).

% Docs : assoc Id (chaîne) -> document de la commande (oedipamaas:lire_entree_jsonl/4 : les lignes vides sont ignorées)
lire_entrees(Fichier, Docs) :-
    (   exists_file(Fichier) -> true ; refus(entrees_introuvable(Fichier)) ),
    oedipamaas:lire_entree_jsonl(Fichier, ctx{genre: inconnu}, Items, _),
    (   Items == [] -> refus(entrees_vides(Fichier)) ; true ),
    (   member(item(N, erreur(_, Code, Champ, Msg)), Items) -> refus(entree_refusee(ligne(N), Code, Champ, Msg)) ; true ),
    (   member(item(NO, ok(D)), Items), member(O, [budget, delai_ms]), get_dict(O, D.options, _)
    ->  refus(option_d_entree_non_appliquee(ligne(NO), O))
    ;   true ),
    findall(Id-Doc, ( member(item(_, ok(Doc)), Items), format(string(Id), "~w", [Doc.id]) ), Ps),
    pairs_keys(Ps, Ids), msort(Ids, Tri), sort(Ids, Uniques),
    (   length(Tri, NT), length(Uniques, NT) -> true
    ;   once(append(_, [I, I|_], Tri)), refus(identifiant_repete(I)) ),
    list_to_assoc(Ps, Docs).

documents_des_paires(Paires, Docs, PaireDocs) :-
    maplist(document_de_la_paire(Docs), Paires, PaireDocs).
document_de_la_paire(Docs, p(Id, N), pd(Id, N, Doc)) :-
    (   get_assoc(Id, Docs, Doc) -> true ; refus(texte_absent_des_entrees(Id)) ).

% --- les fichiers de substitution : tout refus est levé ici, avant la première écriture ----------------------------------------
verifier_ecriture_graphes(Propres, Opts, Sortie, Base, Entrees) :-
    (   get_dict(ecrire_graphes, Propres, F0)
    ->  (   get_dict(graphes, Propres, _)
        ->  throw(error(usage_incorrect('--ecrire-graphes écrit le graphe LU : refusé avec --graphes'), _))
        ;   true ),
        absolute_file_name(F0, F), absolute_file_name(Sortie, S),
        findall(E, ( ( member(E0, Entrees) ; member(O, [requetes, sens]), get_dict(O, Propres, E0) ), absolute_file_name(E0, E) ), Es),
        findall(R, ( member(N, ['requete_fermee.jsonl', 'MANIFESTE_requete_fermee.json']), directory_file_path(S, N, R) ), Rs),
        (   ( F == S ; ( member(A, Es) ; member(A, Rs) ), meme_fichier(F, A) )
        ->  refus(ecrire_graphes_sur_un_autre_fichier_du_lot(F))
        ;   true ),
        (   dans_le_dossier(F, Base) -> refus(ecrire_graphes_dans_la_base(F)) ; true ),
        get_dict(k, Opts, K0), absolute_file_name(K0, K),
        (   dans_le_dossier(F, K) -> refus(ecrire_graphes_dans_le_k(F)) ; true ),
        (   exists_directory(F) -> refus(ecrire_graphes_est_un_dossier(F)) ; true ),
        file_directory_name(F, D),
        (   ( exists_directory(D) ; D == S ) -> true ; refus(ecrire_graphes_dossier_absent(D)) ),
        (   exists_file(F), \+ get_dict(ecraser, Opts, true)
        ->  throw(error(permission_error(ecraser, fichier_de_graphes, F), context(_, 'le fichier existe : choisir un nouveau fichier, ou --ecraser')))
        ;   true )
    ;   true ).

% le chemin sans « . », « .. » ni lien symbolique, à aucun niveau (les composants absents sont gardés tels quels)
chemin_reel(F, R) :-
    absolute_file_name(F, A),
    atomic_list_concat(Cs, '/', A),
    foldl(composant_reel, Cs, '', R).
composant_reel('', R, R) :- !.
composant_reel(C, R0, R) :-
    atomic_list_concat([R0, C], '/', P),
    (   read_link(P, _, Cible) -> chemin_reel(Cible, R) ; R = P ).

meme_fichier(A, B) :-
    (   chemin_reel(A, R), chemin_reel(B, R) -> true
    ;   exists_file(A), exists_file(B), same_file(A, B) ).          % un lien physique

dans_le_dossier(F, Dossier) :-
    chemin_reel(F, RF), chemin_reel(Dossier, RD), atom_concat(RD, '/', Prefixe),
    (   sub_atom(RF, 0, _, _, Prefixe) -> true
    ;   exists_file(F),
        directory_member(Dossier, G, [recursive(true), file_type(regular), hidden(true)]), same_file(F, G)
    ->  true ).

% les objets d'un fichier JSONL, chacun avec son numéro de ligne (liste vide pour un fichier sans objet : à l'appelant d'en juger)
lire_jsonl(Fichier, Genre, Objets) :-
    (   exists_file(Fichier) -> true ; refus(fichier_illisible(Genre, Fichier)) ),
    catch(setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
          error(E, _), refus(fichier_illisible(Genre, E))),
    (   sub_string(Texte, _, _, _, "\xFFFD\") -> refus(fichier_illisible(Genre, caractere_de_remplacement)) ; true ),
    split_string(Texte, "\n", "", Ls),
    findall(N-L, ( nth1(N, Ls, L), split_string(L, "", " \t\r", [L1]), L1 \== "" ), NLs),
    maplist(objet_de_ligne(Genre), NLs, Objets).

objet_de_ligne(Genre, N-L, N-D) :-
    (   catch(setup_call_cleanup(open_string(L, S),
                                 ( json_read_dict(S, D, [end_of_file(fin)]), read_string(S, _, Reste) ),
                                 close(S)),
              error(_, _), fail),
        is_dict(D), split_string(Reste, "", " \t\r", [""])
    ->  true
    ;   ligne_refusee(Genre, N, pas_un_objet_json) ).

ligne_refusee(Genre, N, Pourquoi) :- refus(ligne_mal_formee(Genre, ligne(N), Pourquoi)).

champs(D, Champs) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Cs0), msort(Cs0, Cs), msort(Champs, Cs).

identifiant_texte(V, Id) :- ( string(V), V \== "" -> Id = V ; integer(V), format(string(Id), "~d", [V]) ).

langue_donnee("fr", fr).
langue_donnee("en", en).

% un terme Prolog unique et clos (term_string/2 ignore en silence ce qui suit un point final : le reste du texte est donc vérifié ici).
% Une borne est ajoutée après le texte : elle doit être le terme qui suit le premier ET épuiser le flux. La fin du flux ne sert pas de
% témoin : l'atome end_of_file écrit dans le texte ne s'en distingue pas.
terme_unique(Texte, T) :-
    string(Texte),
    member(Suffixe, ["", "\n."]),
    atomics_to_string([Texte, Suffixe, "\n'$fin_du_texte'."], Complet),
    catch(setup_call_cleanup(open_string(Complet, S),
                             ( read_term(S, T0, [quasi_quotations(Q)]), read_term(S, Borne, [quasi_quotations(_)]), peek_code(S, C) ),
                             close(S)),
          error(_, _), fail),
    Borne == '$fin_du_texte', C == -1, !,
    T0 \== end_of_file, Q == [], ground(T0),
    term_string(T, Texte), T == T0.

repetee([K|Ks], D) :- msort([K|Ks], T), append(_, [D, D2|_], T), D == D2, !.

% Graphes : aucun | assoc Id -> liste de faits (pour chaque texte des paires)
lire_graphes_donnes(Propres, PaireDocs, Graphes) :-
    (   get_dict(graphes, Propres, F)
    ->  lire_jsonl(F, graphes, Os),
        (   Os == [] -> refus(fichier_sans_ligne(graphes, F)) ; true ),
        maplist(graphe_de_ligne, Os, Ps),
        pairs_keys(Ps, Ids),
        (   repetee(Ids, Id2) -> refus(identifiant_repete(graphes, Id2)) ; true ),
        list_to_assoc(Ps, Graphes),
        findall(Id-Doc, member(pd(Id, _, Doc), PaireDocs), IdDocs0), sort(1, @<, IdDocs0, IdDocs),
        forall(member(Id-Doc, IdDocs), controler_graphe_du_texte(Graphes, Id, Doc))
    ;   Graphes = aucun ).

graphe_de_ligne(N-D, Id-Fs) :-
    (   champs(D, [id, faits]), identifiant_texte(D.id, Id) -> true ; ligne_refusee(graphes, N, champs_attendus([id, faits])) ),
    (   terme_unique(D.faits, Fs) -> true ; ligne_refusee(graphes, N, faits_non_analysables) ).

controler_graphe_du_texte(Graphes, Id, Doc) :-
    (   get_assoc(Id, Graphes, Fs) -> true ; refus(texte_sans_graphe(Id)) ),
    (   \+ oedipamaas:texte_de_figure(Doc, _), Fs \== []
    ->  format(user_error, "requete_fermee : --graphes : texte sans description, graphe sans effet : ~q~n", [Id])
    ;   true ).

% la suffisante de chaque paire remplacée par la requête donnée, ou par inexprimable(Raison)
lire_requetes_donnees(Propres, Requetes0, Requetes) :-
    (   get_dict(requetes, Propres, F)
    ->  lire_jsonl(F, requetes, Os),
        (   Os == [] -> refus(fichier_sans_ligne(requetes, F)) ; true ),
        maplist(requete_de_ligne, Os, Ps),
        pairs_keys(Ps, Cles),
        (   repetee(Cles, C) -> refus(cle_repetee(requetes, C)) ; true ),
        list_to_assoc(Ps, A),
        maplist(substituer_requete(A), Requetes0, Requetes)
    ;   Requetes = Requetes0 ).

requete_de_ligne(N-D, (Notation-L)-Su) :-
    (   ( champs(D, [notation, langue, requete]) ; champs(D, [notation, langue, inexprimable]) ),
        string(D.notation), D.notation \== "", langue_donnee(D.langue, L)
    ->  atom_string(Notation, D.notation)
    ;   ligne_refusee(requetes, N, champs_attendus([notation, langue, 'requete | inexprimable'])) ),
    (   get_dict(inexprimable, D, R)
    ->  ( string(R), R \== "" -> Su = inexprimable(R) ; ligne_refusee(requetes, N, raison_vide) )
    ;   (   terme_unique(D.requete, Corps) -> true ; ligne_refusee(requetes, N, requete_non_analysable_ou_non_close) ),
        (   formule_admise(Corps) -> true ; ligne_refusee(requetes, N, construction_non_admise) ),
        requetes:bien_formee(requete(Notation, Corps), Es),
        (   Es == [] -> Su = requete(Notation, Corps) ; ligne_refusee(requetes, N, requete_mal_formee(Es)) )
    ).

% les constructions admises (en-tête)
formule_admise(et(Fs)) :- !, is_list(Fs), maplist(formule_admise, Fs).
formule_admise(ou(Fs)) :- !, is_list(Fs), maplist(formule_admise, Fs).
formule_admise(type(V, T)) :- variable_admise(V), ( atom(T) -> true ; integer(T) ).
formule_admise(propriete(V, T)) :- variable_admise(V), atom(T).
formule_admise(evenement(V, T)) :- variable_admise(V), atom(T).
formule_admise(nom(V, Ks)) :- variable_admise(V), is_list(Ks), Ks \== [], maplist(atom, Ks).
formule_admise(role(V, R, W)) :- variable_admise(V), role_admis(R), variable_admise(W).
formule_admise(relation(V, R, W)) :- variable_admise(V), atom(R), variable_admise(W).
formule_admise(genre(T)) :- atom(T).
formule_admise(meme(V, W)) :- variable_admise(V), variable_admise(W).
formule_admise(distincts(V, W)) :- variable_admise(V), variable_admise(W).
formule_admise(nombre(V, K)) :- variable_admise(V), integer(K), K >= 1.   % Amendement 2 : la contrainte du noyau (docs/NOYAU.md, § 3), nécessaire à une condition fidèle
variable_admise(v(N)) :- atom(N).
role_admis(R) :- requetes:roles(Rs), memberchk(R, Rs).

substituer_requete(A, pd(Id, N, Doc, L, Ty, _, St, Rs, Fa), pd(Id, N, Doc, L, Ty, Su, St, Rs, Fa)) :-
    (   get_assoc(N-L, A, Su) -> true ; refus(paire_sans_requete_donnee(N, L)) ).

% Lignes : s(Id, Langue, Categorie, Mot, SensDonnes), toutes les lignes du fichier ; Hors : les identifiants hors des paires
lire_sens_donnes(Propres, PaireDocs, Lignes, Hors) :-
    (   get_dict(sens, Propres, F)
    ->  lire_jsonl(F, sens, Os),
        (   Os == [] -> format(user_error, "requete_fermee : --sens : fichier sans ligne, aucune restriction~n", []) ; true ),
        maplist(sens_de_ligne, Os, Lignes),
        findall(c(I, L, C, W), member(s(I, L, C, W, _), Lignes), Cles),
        (   repetee(Cles, C2) -> refus(cle_repetee(sens, C2)) ; true ),
        findall(I, member(pd(I, _, _), PaireDocs), Ids0), sort(Ids0, Ids),
        findall(I, ( member(s(I, _, _, _, _), Lignes), \+ memberchk(I, Ids) ), Hors0), sort(Hors0, Hors),
        (   Hors == [] -> true ; format(user_error, "requete_fermee : --sens : lignes sans effet (textes hors des paires) : ~q~n", [Hors]) )
    ;   Lignes = [], Hors = [] ).

sens_de_ligne(N-D, s(Id, L, Cat, Mot, Sens)) :-
    (   champs(D, [id, langue, mot, categorie, sens]), identifiant_texte(D.id, Id), langue_donnee(D.langue, L),
        string(D.mot), D.mot \== "", categorie_donnee(D.categorie, Cat), is_list(D.sens),
        maplist([X]>>( integer(X) -> true ; string(X), X \== "" ), D.sens)
    ->  atom_string(Mot, D.mot), Sens = D.sens
    ;   ligne_refusee(sens, N, champs_attendus([id, langue, mot, categorie, sens])) ).
categorie_donnee("n", n).
categorie_donnee("a", a).
categorie_donnee("v", v).
categorie_donnee("r", r).

% --- la restriction de sens (K chargé) ---------------------------------------------------------------------------------------
% Sens : assoc Id -> [r(Langue, Categorie, Mot, Retenus, Absents)] ; une intersection vide est un refus, pour toute ligne (en-tête).
% Une ligne d'un texte hors des paires reste dans l'assoc : aucun texte évalué ne la demande.
restrictions_de_k(K, Lignes, Sens) :-
    maplist(restriction_de_k(K), Lignes, Ps0),
    keysort(Ps0, Ps1), group_pairs_by_key(Ps1, Gs0),
    maplist([I-Rs0, I-Rs]>>sort(Rs0, Rs), Gs0, Gs),
    list_to_assoc(Gs, Sens).
restriction_de_k(K, s(Id, L, Cat, W, Donnes), Id-r(L, Cat, W, Retenus, Absents)) :-
    findall(N, K:sens(L, Cat, W, N), Ns0), sort(Ns0, Ns),
    findall(N, ( member(N, Ns), once(( member(D, Donnes), sens_ecrit(N, D) )) ), Retenus),
    findall(D, ( member(D, Donnes), \+ ( member(N, Ns), sens_ecrit(N, D) ) ), Absents),
    (   Retenus \== [] -> true
    ;   forme_canonique(W, F), F \== W, K:sens(L, Cat, F, M), member(D, Donnes), sens_ecrit(M, D)
    ->  refus(sens_mot_non_normalise(Id, L, Cat, W, attendu(F)))             % la forme canonique, elle, se restreindrait
    ;   refus(sens_restriction_vide(Id, L, Cat, W, absents(Absents))) ).
sens_ecrit(N, D) :-
    (   integer(D) -> N == D
    ;   format(string(D1), "~w", [N]), ( D1 == D -> true ; format(string(D2), "~q", [N]), D2 == D ) ),
    !.

% un module dérivé de K : toute son interface déléguée, seul sens/4 filtré ; K n'est pas modifié
module_restreint(K, Restrictions, D) :-
    gensym(requete_fermee_k_sens_, D),
    module_property(K, exports(Es)),
    forall(( member(Nom/A, Es), Nom/A \== sens/4, functor(H, Nom, A), predicate_property(K:H, defined) ),
           assertz(D:(H :- K:H))),
    forall(member(r(L, C, W, Ok, _), Restrictions), assertz(D:sens_admis(L, C, W, Ok))),
    assertz(D:(sens(L, C, W, N) :- K:sens(L, C, W, N), ( sens_admis(L, C, W, Ok) -> memberchk(N, Ok) ; true ))).

% --- la forme du mot restreint (en-tête) --------------------------------------------------------------------------------------
% les mots que le noyau demande à K:sens/4 pour un texte : d(Langue, Categorie, Mot), ceux des assertions de son graphe (dans la langue
% du graphe) et les termes des atomes de ses requêtes (dans la langue du texte)
mots_demandes(Graphe, Requetes, Demandes) :-
    findall(D, ( Graphe = graphe(Fs), mot_du_graphe(Fs, D) ; member(R, Requetes), mot_de_requete(R, D) ), Ds),
    sort(Ds, Demandes).
mot_du_graphe(Fs, d(L, C, W)) :- memberchk(doc(L, _), Fs), mot_d_assertion(Fs, C, W).
mot_d_assertion(Fs, n, W) :- member(entite(_, W, _), Fs), W \== nom_propre.
mot_d_assertion(Fs, a, W) :- member(propriete(_, _, W, _), Fs).
mot_d_assertion(Fs, v, W) :- member(evenement(_, W, _), Fs).
mot_d_assertion(Fs, r, W) :- member(relation(_, _, W, _, _), Fs).
mot_de_requete(pd(_, _, _, L, _, requete(_, F), _, _, _), d(L, C, T)) :-
    requetes:atomes(F, As), member(_-At, As), terme_de_atome(At, C, T), atom(T).

% Amendement 3 (A3-3) : un graphe donné invalide ou une lecture interrompue ne sont pas évalués, leurs restrictions ne refusent pas le lot
graphe_sans_controle_de_forme(invalide(_)).
graphe_sans_controle_de_forme(interrompu).

controler_formes(Id, Demandes, Restrictions) :-
    forall(member(r(L, C, W, _, _), Restrictions),
           (   forme_non_filtree(Demandes, Restrictions, L, C, W, Attendu)
           ->  refus(sens_mot_non_normalise(Id, L, C, W, attendu(Attendu)))
           ;   true )).

% une autre graphie de W (mêmes clés dans K) que le noyau demande et qu'aucune ligne ne restreint échapperait à la restriction
forme_non_filtree(Demandes, Restrictions, L, C, W, V) :-
    member(d(L, C, V), Demandes), V \== W, memes_cles(L, C, V, W), \+ memberchk(r(L, C, V, _, _), Restrictions), !.
% un mot que le noyau ne demande pas : canonique
forme_non_filtree(Demandes, _, L, C, W, F) :-
    \+ memberchk(d(L, C, W), Demandes), forme_canonique(W, F), F \== W.

memes_cles(L, C, A, B) :- cles_lues(L, C, A, As), cles_lues(L, C, B, Bs), ord_intersect(As, Bs).
% avec OEDIPAMAAS_VARIANTES_FR=1, « soeur » se lit sous la clé de « sœur » : les clés sont celles que K lit
cles_lues(L, C, W, Cles) :-
    (   variantes_fr_actives, current_predicate(connaissances_k:cles_de_recherche/4), connaissances_k:dossier_charge(_)
    ->  connaissances_k:cles_de_recherche(L, C, W, Cles)
    ;   cles_du_lemme(W, Cles)
    ).

% la clé de recherche de K, « _ » lu comme une espace, sans blanc au bord
forme_canonique(W, F) :-
    atomic_list_concat(Ps, '_', W), atomic_list_concat(Ps, ' ', W1),
    cle_recherche(W1, Cle), atom_string(Cle, S0), split_string(S0, "", " ", [S]), atom_string(F, S).

% les restrictions admises qui ne filtrent rien : le noyau ne demande pas ce mot pour ce texte (graphe connu)
restrictions_sans_mot(Sens, Requetes, GraphesLus, SansMot) :-
    findall(s(Id, L, C, W),
            ( member(Id-graphe(Fs), GraphesLus), get_assoc(Id, Sens, Restrictions),
              findall(R, ( member(R, Requetes), R = pd(Id, _, _, _, _, _, _, _, _) ), Rs),
              mots_demandes(graphe(Fs), Rs, Demandes),
              member(r(L, C, W, _, _), Restrictions), \+ memberchk(d(L, C, W), Demandes) ),
            Ecartees),
    (   Ecartees == [] -> true
    ;   format(user_error, "requete_fermee : --sens : restrictions sans effet (mot que le noyau ne demande pas pour le texte) : ~q~n", [Ecartees]) ),
    maplist([s(I, L, C, W), _{id: I, langue: L, categorie: C, mot: W}]>>true, Ecartees, SansMot).

substitutions(Propres, Graphes, Sens, SensHors, s(Graphes, GSource, QSource, Sens, SensHors, Propres)) :-
    ( Graphes == aucun -> GSource = "lu" ; GSource = "donne" ),
    ( get_dict(requetes, Propres, _) -> QSource = "donnee" ; QSource = "index" ).

% --- la base ---------------------------------------------------------------------------------------------------------------
verifier_base(Base0, Base) :-
    (   exists_directory(Base0) -> true ; refus(base_introuvable(Base0)) ),
    absolute_file_name(Base0, Base, [file_type(directory)]),
    forall(member(F, ['requetes_index.pl', 'iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(Base, F, P), ( exists_file(P) -> true ; refus(base_incomplete(F)) ) )).

% la règle de la commande : un index produit par un autre code est refusé (index_perime), sauf dérogation explicite
controler_index(Base) :-
    oedipamaas:controler_index_requetes(Base).

% l'index est chargé depuis sa source (la commande le charge par un .qlf qu'elle écrit dans la base : rien n'est écrit dans la base ici)
charger_index(Base) :-
    directory_file_path(Base, 'requetes_index.pl', F),
    charger_de_la_base(load_files(F, [redefine_module(true)])),
    (   current_predicate(requetes_index:requete_compilee/8) -> true ; refus(base_invalide(index_sans_requete_compilee)) ).

% un fichier de la base illisible est une base invalide (refus, code 2), jamais un chargement partiel accepté : une erreur de syntaxe ne
% lève rien (load_files/2 la signale et continue), elle est donc comptée
:- meta_predicate charger_de_la_base(0).
charger_de_la_base(But) :-
    statistics(errors, E0),
    (   catch(But, error(E, C), refus(base_invalide(error(E, C)))) -> true ; refus(base_invalide(chargement_en_echec)) ),
    statistics(errors, E1),
    (   E1 =:= E0 -> true ; N is E1 - E0, refus(base_invalide(erreurs_de_chargement(N))) ).

% Requetes : pd(Id, Notation, Doc, Langue, Type, Suffisante, Statut, Raisons, Famille) : la compilation lue dans l'index, jamais refaite
requetes_des_paires(PaireDocs, Requetes) :-
    maplist(requete_de_la_paire, PaireDocs, Requetes).
requete_de_la_paire(pd(Id, N, Doc), pd(Id, N, Doc, L, Ty, Su, St, Rs, Fa)) :-
    get_dict(langue, Doc, L),
    findall(c(Ty0, Su0, St0, Rs0, Fa0), requetes_index:requete_compilee(N, L, Ty0, Su0, _, St0, Rs0, Fa0), Cs),
    (   Cs = [c(Ty, Su, St, Rs, Fa)] -> true
    ;   Cs == [] -> refus(notation_absente_de_la_base(N, L))
    ;   refus(notation_en_double_dans_la_base(N, L)) ).

charger_moteur(Base) :-
    directory_file_path(Base, 'ressources.qlf', R),
    charger_de_la_base(( oedipamaas:charger_ressources(Base), load_files(R, [redefine_module(true)]) )).

% --- le moteur : analyse, lecture, noyau -----------------------------------------------------------------------------------
% un appel d'analyseur par langue pour tout le lot (comme la commande) ; Analyses : assoc Id -> analyse(Phrases) | sans_description
analyser_textes(Requetes, Analyses) :-
    findall(Id-Doc, member(pd(Id, _, Doc, _, _, _, _, _, _), Requetes), P0),
    sort(1, @<, P0, Textes),
    findall(Id-sans_description, ( member(Id-Doc, Textes), \+ oedipamaas:texte_de_figure(Doc, _) ), Sans),
    findall(L, ( member(_-Doc, Textes), get_dict(langue, Doc, L) ), Ls0), sort(Ls0, Ls),
    maplist(analyser_langue(Textes), Ls, Parts),
    append([Sans|Parts], Paires),
    list_to_assoc(Paires, Analyses),
    length(Textes, NT), length(Paires, NP),
    (   NT =:= NP -> true ; throw(error(erreur_interne(textes_perdus(NT, NP)), _)) ).
analyser_langue(Textes, L, Paires) :-
    findall(Id-T, ( member(Id-Doc, Textes), get_dict(langue, Doc, L), oedipamaas:texte_de_figure(Doc, T) ), IdTs),
    pairs_keys_values(IdTs, Ids, Ts),
    (   Ts == [] -> Paires = []
    ;   length(Ts, N), format(user_error, "~w : ~d textes à analyser~n", [L, N]),
        udpipe:analyser_lot(Ts, L, Phs),
        maplist([Id, Ph, Id-analyse(Ph)]>>true, Ids, Phs, Paires)
    ).

% un texte et une requête minimaux par langue passent par le lecteur et le noyau avant toute mesure du délai : les prédicats liés à leur
% premier appel (autochargement, imports différés) le sont alors, et une interruption ne laisse rien à demi chargé (comme l'échauffement de
% la commande)
echauffer(K, Requetes) :-
    findall(L, member(pd(_, _, _, L, _, _, _, _, _), Requetes), Ls0), sort(Ls0, Ls),
    forall(member(L, Ls), echauffer_langue(K, L)).
echauffer_langue(K, L) :-
    echauffement(L, T, W),
    Doc = d{id: "echauffement", texte: T, langue: L, genre: inconnu, options: o{}},
    udpipe:analyser_lot([T], L, [Ph]),
    lire_graphe(Doc, Ph, Fs),
    satisfaction:satisfaire(K, Fs, requete(echauffement, type(v(x), W)), [langue_requete(L)], _).
echauffement(fr, "Un lion couché.", lion).
echauffement(en, "A lion lies down.", lion).

% le graphe du chemin du noyau (oedipamaas:lire_la_figure/5, contexte sans --strict ni --experience), validé comme la commande le valide
lire_graphe(Doc, Phrases, Fs) :-
    (   oedipamaas:lire_la_figure(ctx{genre: inconnu, strict: false}, Doc, Phrases, Fs) -> true
    ;   throw(error(lecteur_en_echec(Doc.id), _)) ),
    assertions:valider(Fs, Err),
    (   Err == [] -> true ; throw(error(assertions_invalides(Doc.id, Err), _)) ).

% les textes dans l'ordre de leur première paire ; les lignes dans l'ordre des paires ; GraphesLus : Id-graphe(Fs) | sans_description | …
evaluer_textes(K, Delai, Subst, Requetes, Analyses, Lignes, GraphesLus) :-
    findall(Id, member(pd(Id, _, _, _, _, _, _, _, _), Requetes), Ids0),
    list_to_set(Ids0, Ids),
    length(Ids, NT),
    foldl(evaluer_texte(K, Delai, Subst, Requetes, Analyses, NT), Ids, Parts, 1, _),
    pairs_keys_values(Parts, Parts1, Graphes),
    pairs_keys_values(GraphesLus, Ids, Graphes),
    append(Parts1, Lignes0),
    list_to_assoc(Lignes0, A),
    maplist(ligne_de_la_paire(A), Requetes, Lignes).
ligne_de_la_paire(A, pd(Id, N, _, _, _, _, _, _, _), Ligne) :- get_assoc(Id-N, A, Ligne).

% le délai est celui du texte : une échéance commune à sa lecture (ou à la validation du graphe donné) et à toutes ses requêtes
evaluer_texte(K, Delai, Subst, Requetes, Analyses, NT, Id, Lignes-Graphe, I, I1) :-
    I1 is I + 1,
    findall(R, ( member(R, Requetes), R = pd(Id, _, _, _, _, _, _, _, _) ), Rs),
    Rs = [pd(Id, _, Doc, _, _, _, _, _, _)|_],
    Subst = s(Graphes, _, _, Sens, _, _),
    ( get_assoc(Id, Sens, Restrictions) -> true ; Restrictions = [] ),
    (   Restrictions == [] -> Kt = K
    ;   module_restreint(K, Restrictions, Kt), satisfaction:ouvrir_session(Kt) ),
    get_time(T0), Echeance is T0 + Delai,
    graphe_du_texte(Graphes, Analyses, Id, Doc, Echeance, Graphe),
    (   ( Restrictions == [] ; graphe_sans_controle_de_forme(Graphe) ) -> true
    ;   mots_demandes(Graphe, Rs, Demandes), controler_formes(Id, Demandes, Restrictions) ),
    maplist(evaluer_paire(Kt, Echeance, Graphe, Subst, Restrictions), Rs, Lignes),
    (   I mod 20 =:= 0 -> format(user_error, "textes ~d/~d~n", [I, NT]) ; true ).

graphe_du_texte(aucun, Analyses, Id, Doc, Echeance, Graphe) :- !,
    get_assoc(Id, Analyses, A),
    (   A == sans_description -> Graphe = sans_description
    ;   A = analyse(Ph),
        sous_echeance(Echeance, lire_graphe(Doc, Ph, Fs), Issue),
        ( Issue == fait -> Graphe = graphe(Fs) ; Graphe = interrompu )
    ).
graphe_du_texte(Donnes, _, Id, Doc, Echeance, Graphe) :-
    (   \+ oedipamaas:texte_de_figure(Doc, _) -> Graphe = sans_description
    ;   get_assoc(Id, Donnes, Fs),
        sous_echeance(Echeance, assertions:valider(Fs, Err), Issue),
        (   Issue \== fait -> Graphe = interrompu
        ;   Err == [] -> Graphe = graphe(Fs)
        ;   Graphe = invalide(Err) )
    ).

% sous_echeance(+Echeance, :But, -Issue) : fait | interrompu ; toute autre erreur passe
:- meta_predicate sous_echeance(+, 0, -).
sous_echeance(Echeance, But, Issue) :-
    get_time(T), Reste is Echeance - T,
    (   Reste =< 0 -> Issue = interrompu
    ;   catch(call_with_time_limit(Reste, But), time_limit_exceeded, Issue0 = interrompu)
    ->  ( nonvar(Issue0) -> Issue = Issue0 ; Issue = fait )
    ;   throw(error(erreur_interne(but_echoue(But)), _))
    ).

evaluer_paire(K, Echeance, Graphe, Subst, Restrictions, pd(Id, N, _, L, Ty, Su, St, Rs, Fa), (Id-N)-Ligne) :-
    maplist(q, Rs, RsS), q(Ty, TyS), q(Fa, FaS), ( Su = inexprimable(_) -> q(aucune, SuS) ; q(Su, SuS) ),
    Base = _{id_texte: Id, notation: N, langue: L, langue_requete: L, statut_compilation: St, raisons: RsS,
             type: TyS, famille: FaS, requete: SuS, definition_candidats: "complement_04"},
    resultat(K, Echeance, Graphe, L, Su, Res),
    marque_substitution(Subst, L, Su, Restrictions, Base.put(Res), L1),
    marque_index_perime(L1, Ligne).

% les champs de source, sur chaque ligne ; aussi_terme_de_la_requete et sens_absent_de_k seulement quand ils s'appliquent
marque_substitution(s(_, GS, QS, _, _, _), Langue, Su, Restrictions, L0, L) :-
    findall(_{langue: RL, categorie: C, mot: W, sens: Ns, aussi_terme_de_la_requete: T},
            ( member(r(RL, C, W, Ok, _), Restrictions), maplist(sens_json, Ok, Ns),
              ( RL == Langue, terme_de_la_requete(Su, C, W) -> T = true ; T = false ) ),
            Restreints),
    Sources = L0.put(_{graphe_source: GS, requete_source: QS, sens_restreints: Restreints}),
    (   member(R, Restreints), get_dict(aussi_terme_de_la_requete, R, true)
    ->  L1 = Sources.put(aussi_terme_de_la_requete, true)
    ;   L1 = Sources ),
    findall(_{langue: RL, categorie: C, mot: W, sens: Absents},
            ( member(r(RL, C, W, _, Absents), Restrictions), Absents \== [] ),
            Manquants),
    ( Manquants == [] -> L = L1 ; L = L1.put(sens_absent_de_k, Manquants) ).
sens_json(N, J) :- ( integer(N) -> J = N ; atom(N) -> atom_string(N, J) ; q(N, J) ).
terme_de_la_requete(requete(_, F), Cat, W) :-
    requetes:atomes(F, As), member(_-At, As), terme_de_atome(At, Cat, T), T == W, !.

% le terme qu'un atome fait chercher dans K, avec sa catégorie : ceux de mot_de_atome/3, et genre(T) (catégorie n). genre(T) reste hors de
% mot_de_atome/3, dont dépendent les champs d'un atome dans la sortie
terme_de_atome(genre(T), n, T) :- !.
terme_de_atome(At, Cat, T) :- mot_de_atome(At, Cat, T).

% la marque de la commande (controler_index_requetes/1), sur chaque ligne ; aucune marque quand l'index est à jour
marque_index_perime(L0, L) :-
    (   nb_current(index_perime, M), M \== aucun -> L = L0.put(index_perime, M) ; L = L0 ).

% l'ordre des clauses est la priorité des statuts : sans_description > inexprimable > graphe_invalide > sans_requete > interrompu
resultat(_, _, sans_description, _, _, _{statut: sans_description, atomes: []}) :- !.
resultat(_, _, _, _, inexprimable(R), _{statut: inexprimable, detail: R, atomes: []}) :- !.
resultat(_, _, invalide(Err), _, _, _{statut: graphe_invalide, detail: D, atomes: []}) :- !, q(Err, D).
resultat(_, _, _, _, aucune, _{statut: sans_requete, atomes: []}) :- !.
resultat(_, _, interrompu, _, _, _{statut: interrompu, etape: lecture, atomes: null}) :- !.
resultat(K, Echeance, graphe(Fs), L, Su, Res) :-
    get_time(T), Reste is Echeance - T,
    (   Reste =< 0 -> Res = _{statut: interrompu, etape: noyau, atomes: null}
    ;   sous_echeance(Echeance, noyau(K, Fs, L, Su, Reste, Res0), Issue),
        ( Issue == fait -> Res = Res0 ; Res = _{statut: interrompu, etape: noyau, atomes: null} )
    ).

noyau(K, Fs, L, Su, Reste, Res) :-
    satisfaction:satisfaire(K, Fs, Su, [langue_requete(L), temps(Reste)], resultat(St, Els, Complet)),
    (   Els == [temps_depasse]
    ->  Res = _{statut: interrompu, etape: noyau, atomes: null}
    ;   atomes_du_resultat(K, L, Fs, Su, St, Els, As),
        Res0 = _{statut: St, complet: Complet, atomes: As},
        (   memberchk(St, [etablie, etablie_sous_hypotheses, inconnue]) -> Res = Res0
        ;   q(Els, D), Res = Res0.put(detail, D)
        )
    ).

% le noyau rend partiel(Satisfaits, Manquants) pour inconnue et incomplet : les manquants d'abord, puis les satisfaits (l'ordre de
% complement.pl) ; sinon les atomes de la formule, sans dire lesquels sont satisfaits
atomes_du_resultat(K, L, Fs, requete(_, F), St, [partiel(Sat, Manq)], As) :- memberchk(St, [inconnue, incomplet]), !,
    findall(A, ( member(C-At, Manq), atome_json(K, L, Fs, At, false, A0), marque_branche(F, C, A0, A) ), As0),
    findall(A, ( member(C-At, Sat), atome_json(K, L, Fs, At, true, A0), marque_branche(F, C, A0, A) ), As1),
    append(As0, As1, As).
atomes_du_resultat(_, _, _, _, St, Els, _) :- memberchk(St, [inconnue, incomplet]), !,
    throw(error(erreur_interne(partiel_attendu(St, Els)), _)).
atomes_du_resultat(K, L, Fs, requete(_, F), _, _, As) :-
    requetes:atomes(F, Cs),
    findall(A, ( member(C-At, Cs), requetes:atome(At), atome_json(K, L, Fs, At, null, A0), marque_branche(F, C, A0, A) ), As).

% un atome d'une branche relationnelle (relationnelle(P, R, X, Atomes), requetes.pl) est marqué : « relationnelle » : true. Ses
% appuis positifs sont restreints (satisfaction.pl) : « atteignant » et « candidats » ne disent pas ces restrictions.
marque_branche(F, C, J0, J) :-
    (   append(Pre, _, C), requetes:sous_formule(F, Pre, G), G = relationnelle(_, _, _, _) -> J = J0.put(relationnelle, true) ; J = J0 ).

q(T, S) :- format(string(S), "~q", [T]).

% --- un atome : sa sorte et les grandeurs de l'attribution (repris de complement.pl) ----------------------------------------
mot_de_atome(type(_, T), n, T).
mot_de_atome(propriete(_, T), a, T).
mot_de_atome(evenement(_, T), v, T).
mot_de_atome(relation(_, T, _), r, T).

% LT = LQ = La (la langue du texte et celle de la requête, ici la même)
atome_json(K, La, Fs, At, Satisfait, J) :-
    q(At, S0),
    (   mot_de_atome(At, Cat, T)
    ->  candidats_de_l_atome(Fs, At, Ws),
        length(Ws, NC),
        findall(W, ( member(W, Ws), \+ once(K:sens(La, Cat, W, _)) ), Sans0), sort(Sans0, Sans),
        sort(Ws, Wu),
        findall(W, ( member(W, Wu), once(K:sens(La, Cat, W, _)), atteint_type(K, La, La, Cat, W, T) ), Att0), sort(Att0, Att),
        findall(W, ( member(W, Wu), member(W, Sans) ), SansU),
        length(Wu, NU), length(SansU, NS), length(Att, NA),
        maplist(mot_texte, Wu, CandS), maplist(mot_texte, Att, AttS), maplist(mot_texte, SansU, SansS),
        J0 = _{atome: S0, sorte: lexical, categorie: Cat, type: T, candidats: NC, mots_candidats: NU, sans_sens: NS,
               atteignant: NA, mots: CandS, mots_atteignants: AttS, mots_sans_sens: SansS, satisfait: Satisfait},
        marque_candidats(Fs, At, Satisfait, NC, J0, J)
    ;   At = role(_, R, _) -> aggregate_all(count, member(role(_, R, _), Fs), NR),
        marque_candidats(Fs, At, Satisfait, NR, _{atome: S0, sorte: role, candidats: NR, satisfait: Satisfait}, J)
    ;   At = nom(_, _) -> aggregate_all(count, member(nom(_, _, _, _), Fs), NR),
        marque_candidats(Fs, At, Satisfait, NR, _{atome: S0, sorte: nom, candidats: NR, satisfait: Satisfait}, J)
    ;   At = genre(_)
    ->  J = _{atome: S0, sorte: genre, candidats: null, candidats_calcules: false,
              raison: "candidats d'un atome genre(T) non calculés (portée « oeuvre » ; ni complement.pl ni cet outil)",
              satisfait: Satisfait}
    ;   throw(error(erreur_interne(atome_inconnu(At)), _))
    ).

marque_candidats(Fs, At, Satisfait, N, J0, J) :-
    (   candidats_plus_stricts(Fs, At, Satisfait, N) -> J = J0.put(candidats_plus_stricts_que_le_noyau, true) ; J = J0 ).

% la définition « complement_04 » peut écarter ce que le noyau retient (en-tête)
candidats_plus_stricts(_, _, true, 0) :- !.
candidats_plus_stricts(_, role(_, _, _), _, _) :- !.
candidats_plus_stricts(_, evenement(_, _), _, _) :- !.
candidats_plus_stricts(Fs, At, _, _) :-
    mot_de_atome(At, _, _),
    member(enonciateur(A, Q), Fs), Q \== auteur,
    memberchk(portee(A, represente), Fs), memberchk(polarite(A, pos), Fs), memberchk(modalite(A, affirme), Fs), !.
mot_texte(W, S) :- format(string(S), "~w", [W]).

% les assertions de la bonne sorte, admissibles (assertions:admissible/2) ; leur mot
candidats_de_l_atome(Fs, type(_, _), Ws) :-
    findall(W, ( member(entite(E, W, _), Fs), W \== nom_propre, assertions:admissible(Fs, E) ), Ws).
candidats_de_l_atome(Fs, evenement(_, _), Ws) :- findall(W, ( member(evenement(V, W, _), Fs), assertions:admissible(Fs, V) ), Ws).
candidats_de_l_atome(Fs, propriete(_, _), Ws) :- findall(W, ( member(propriete(A, _, W, _), Fs), assertions:admissible(Fs, A) ), Ws).
candidats_de_l_atome(Fs, relation(_, _, _), Ws) :- findall(W, ( member(relation(A, _, W, _, _), Fs), assertions:admissible(Fs, A) ), Ws).

% NOYAU 0.4, § 3.1 : Noeuds(LQ, Cat, T) = {T} si K:concept(T), sinon Sens(LQ, Cat, T) (le repli mot(LQ, T) si vide) ; un chemin part d'un
% sens de W (langue La) et suit K:sous/2 sans répétition. Les sens de W sont non vides ici (le cas contraire est une lexicalisation).
atteint_type(K, La, Lq, Cat, W, T) :-
    (   predicate_property(K:concept(_), defined), K:concept(T) -> Cibles = [T]
    ;   findall(N, K:sens(Lq, Cat, T, N), Cibles0), sort(Cibles0, Cibles0s),
        ( Cibles0s == [] -> Cibles = [mot(Lq, T)] ; Cibles = Cibles0s )
    ),
    findall(S0, K:sens(La, Cat, W, S0), Ss0), sort(Ss0, Ss),
    member(S, Ss), accessible(K, [S], [S], Cibles), !.

accessible(K, [N|Fr], Vus, Cibles) :-
    (   memberchk(N, Cibles) -> true
    ;   findall(P, ( K:sous(N, P), \+ memberchk(P, Vus) ), Ps0), sort(Ps0, Ps),
        append(Vus, Ps, Vus1), append(Fr, Ps, Fr1),
        accessible(K, Fr1, Vus1, Cibles)
    ).

% --- les sorties -----------------------------------------------------------------------------------------------------------
ecrire_sorties(Sortie, PairesF, EntreesF, Opts, Base, BaseEmp, K, Km, KInfo, Delai, Subst, SansMot, GraphesLus, Lignes, t(T0, T1, T2)) :-
    % tout ce qui peut échouer est calculé avant la première écriture
    crypto_file_hash(PairesF, ShaP, [algorithm(sha256), encoding(octet)]),
    crypto_file_hash(EntreesF, ShaE, [algorithm(sha256), encoding(octet)]),
    code_du_repo(Code),
    manifeste_k(K, Mk),
    oedipamaas:versions(Base, V0),            % le moteur et l'analyseur, dits comme par la commande
    reglages(Delai, Reglages),
    comptes(Lignes, Comptes),
    Subst = s(_, _, _, _, SensHors, Propres),
    fichiers_donnes(Propres, SensHors, SansMot, Donnes),
    graphes_a_ecrire(Propres, GraphesLus, AEcrire),
    directory_file_path(Sortie, 'requete_fermee.jsonl', FL),
    directory_file_path(Sortie, 'MANIFESTE_requete_fermee.json', FM),
    ( exists_directory(Sortie) -> Creee = false ; make_directory_path(Sortie), Creee = true ),
    ecrire_graphes(AEcrire, Sortie, Creee, Ecrits),        % en premier : un fichier qui ne s'ouvre pas refuse avant toute autre écriture
    forall(member(F0, [FL, FM]), ( exists_file(F0) -> delete_file(F0) ; true )),
    setup_call_cleanup(open(FL, write, S1, [encoding(utf8), newline(posix)]),
                       forall(member(Li, Lignes), ( json_write_dict(S1, Li, [width(0), null(null)]), nl(S1) )), close(S1)),
    crypto_file_hash(FL, ShaL, [algorithm(sha256), encoding(octet)]),
    length(Lignes, NL),
    get_time(T3), format_time(string(Date), '%FT%T%:z', T3),
    pic_memoire(Pic),
    Duree is T3 - T0, DChg is T1 - T0, DEval is T2 - T1,
    ( get_dict(ecraser, Opts, true) -> Ecr = true ; Ecr = false ),
    get_dict(k, Opts, Kdir0), absolute_file_name(Kdir0, KdirA), atom_string(KdirA, Kdir),
    absolute_file_name(PairesF, PairesA), atom_string(PairesA, PairesS),
    absolute_file_name(EntreesF, EntreesA), atom_string(EntreesA, EntreesS),
    atom_string(Base, BaseS),
    get_dict(usage, KInfo, Usage), ( Usage == "tests" -> Test = true ; Test = false ),
    version_outil(Vo),
    Entrees = _{paires_tsv: _{chemin: PairesS, sha256: ShaP}, entrees_jsonl: _{chemin: EntreesS, sha256: ShaE}}.put(Donnes),
    Sorties = _{requete_fermee_jsonl: _{sha256: ShaL, lignes: NL}}.put(Ecrits),
    Manifeste = _{ test: Test,
                   outil: _{nom: "requete_fermee", version: Vo, specification: "docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3"},
                   code: Code,
                   k: _{chemin: Kdir, empreinte_k: Mk.empreinte_k, empreinte_k_pl: Mk.empreinte_k_pl, version: Km.version, mode: Km.mode,
                        usage: Km.usage, module: Km.module},
                   base: BaseEmp.put(chemin, BaseS),
                   entrees: Entrees,
                   sorties: Sorties,
                   comptes: Comptes,
                   moteur: V0.moteur,
                   analyseur: V0.analyseur,
                   reglages: Reglages,
                   execution: _{ecraser: Ecr, date: Date, duree_s: Duree, duree_preparation_s: DChg, duree_evaluation_s: DEval, pic_memoire_ko: Pic} },
    setup_call_cleanup(open(FM, write, S3, [encoding(utf8), newline(posix)]),
                       ( json_write_dict(S3, Manifeste, [width(0), null(null)]), nl(S3) ), close(S3)).

% les fichiers de substitution donnés : chemin et sha256 (dict vide sans eux)
fichiers_donnes(Propres, SensHors, SansMot, Dict) :-
    findall(C-V, ( member(C-V, [identifiants_hors_des_paires-SensHors, restrictions_sans_mot-SansMot]), V \== [] ), Ecarts),
    findall(Cle-Info,
            ( member(O-Cle, [graphes-graphes_jsonl, requetes-requetes_jsonl, sens-sens_jsonl]), get_dict(O, Propres, F),
              absolute_file_name(F, A), atom_string(A, AS), crypto_file_hash(A, H, [algorithm(sha256), encoding(octet)]),
              ( O == sens -> dict_pairs(Plus, i, Ecarts) ; Plus = i{} ),
              Info = _{chemin: AS, sha256: H}.put(Plus) ),
            Ps),
    dict_pairs(Dict, d, Ps).

% les lignes de --ecrire-graphes, préparées avant toute écriture : chaque graphe est relu et comparé (l'aller-retour est exact)
graphes_a_ecrire(Propres, GraphesLus, AEcrire) :-
    (   get_dict(ecrire_graphes, Propres, F0)
    ->  absolute_file_name(F0, F),
        findall(Id-Fs, ( member(Id-G, GraphesLus), ( G = graphe(Fs) -> true ; G == sans_description, Fs = [] ) ), Ps),
        maplist(ligne_de_graphe, Ps, Ls),
        findall(Id, member(Id-interrompu, GraphesLus), Sans),
        (   Sans == [] -> true ; format(user_error, "requete_fermee : --ecrire-graphes : lecture interrompue, aucune ligne pour ~q~n", [Sans]) ),
        AEcrire = ecrire(F, Ls, Sans)
    ;   AEcrire = rien ).
ligne_de_graphe(Id-Fs, _{id: Id, faits: T}) :-
    with_output_to(string(T), write_term(Fs, [quoted(true)])),
    (   terme_unique(T, Fs2), Fs2 == Fs -> true ; throw(error(erreur_interne(graphe_non_relisible(Id)), _)) ).

% le dossier de sortie créé pour ce lot est retiré (il est vide) si le fichier de graphes ne s'ouvre pas
ecrire_graphes(rien, _, _, d{}).
ecrire_graphes(ecrire(F, Ls, Sans), Sortie, Creee, _{graphes_ecrits: _{chemin: FS, sha256: H, lignes: N, textes_sans_graphe: Sans}}) :-
    setup_call_cleanup(catch(open(F, write, S, [encoding(utf8), newline(posix)]), error(E, _),
                             ( ( Creee == true -> delete_directory(Sortie) ; true ), refus(ecrire_graphes_non_ouvrable(F, E)) )),
                       forall(member(L, Ls), ( json_write_dict(S, L, [width(0)]), nl(S) )), close(S)),
    crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]),
    length(Ls, N), atom_string(F, FS).

comptes(Lignes, _{paires: NP, textes: NT, statuts: Sts, statuts_compilation: Stc}) :-
    length(Lignes, NP),
    findall(I, ( member(L, Lignes), get_dict(id_texte, L, I) ), Is0), sort(Is0, Is), length(Is, NT),
    findall(S, ( member(L, Lignes), get_dict(statut, L, S) ), Ss), compter(Ss, Sts),
    findall(S, ( member(L, Lignes), get_dict(statut_compilation, L, S) ), Cs), compter(Cs, Stc).
compter(Xs, D) :- msort(Xs, Ys), clumped(Ys, Ps), dict_pairs(D, c, Ps).

reglages(Delai, _{delai_par_texte_s: Delai, budget_noyau: B, noyau: Vn, environnement: Env, index_perime: Perime}) :-
    satisfaction:budget(B), satisfaction:version_noyau(Vn0), atom_string(Vn0, Vn),
    findall(Nom-V, ( member(Nom, ['OEDIPAMAAS_ANALYSEUR', 'OEDIPAMAAS_ANCRAGE', 'OEDIPAMAAS_REFONTE', 'OEDIPAMAAS_SURETE', 'OEDIPAMAAS_VARIANTES_FR',
                                  'OEDIPAMAAS_SENS_EN', 'OEDIPAMAAS_SANS_SENS', 'OEDIPAMAAS_INDEX_PERIME']),
                     getenv(Nom, V) ), Ps),
    dict_pairs(Env, env, Ps),
    ( nb_current(index_perime, M), M \== aucun -> Perime = M ; Perime = null ).

manifeste_k(K, _{empreinte_k: H, empreinte_k_pl: Hk}) :-
    K:manifeste(M),
    (   memberchk(empreinte_k(H0), M) -> atom_string(H0, H) ; throw(error(manifeste_de_k_sans_empreinte, _)) ),
    (   memberchk(sortie('k.pl', Hk0, _), M) -> atom_string(Hk0, Hk) ; Hk = "NA" ).

% le commit, l'état du moteur et de l'outil (modifiés ou non depuis ce commit), l'empreinte de l'outil ; git indisponible : dit, jamais « non modifié »
code_du_repo(_{commit: Commit, outil_modifie_depuis_le_commit: Mod, moteur_modifie_depuis_le_commit: ModM, sha256_requete_fermee_pl: Sha}) :-
    module_property(requete_fermee, file(F)), file_directory_name(F, Dir),
    crypto_file_hash(F, Sha, [algorithm(sha256), encoding(octet)]),
    (   git(Dir, ['rev-parse', 'HEAD'], C0)
    ->  atom_string(C0, Commit),
        modifie(Dir, F, Mod),
        directory_file_path(Dir, '../../oedipamaas', Moteur), modifie(Dir, Moteur, ModM)
    ;   Commit = "git_indisponible", Mod = null, ModM = null,
        format(user_error, "requete_fermee : avertissement : git indisponible, commit du code non renseigné au manifeste~n", []) ).
modifie(Dir, Chemin, M) :-
    (   git(Dir, ['status', '--porcelain', '--', Chemin], St) -> ( St == '' -> M = false ; M = true ) ; M = null ).

git(Dir, Args, Out) :-
    catch(( process_create(path(git), ['-C', Dir|Args], [stdout(pipe(O)), stderr(null), process(Pid)]),
            read_string(O, _, S0), close(O), process_wait(Pid, exit(0)),
            split_string(S0, "", " \n", [S1]), atom_string(Out, S1) ),
          error(_, _), fail), !.

% la base : SHA-256 des SHA-256 (chemin relatif, empreinte) de ses fichiers triés (comme candidats_k.pl)
empreinte_dossier(Dossier, _{fichiers: N, sha256: H}) :-
    atom_concat(Dossier, '/', Pref), atom_length(Pref, LP),
    findall(Rel-Sha, ( directory_member(Dossier, F, [recursive(true), file_type(regular)]),
                       sub_atom(F, LP, _, 0, Rel), crypto_file_hash(F, Sha, [algorithm(sha256), encoding(octet)]) ), Ps0),
    msort(Ps0, Ps), length(Ps, N),
    (   N > 0 -> true ; refus(base_vide(Dossier)) ),
    findall(Ligne, ( member(R-S, Ps), format(string(Ligne), "~w\t~w\n", [R, S]) ), Ls), atomic_list_concat(Ls, Txt),
    crypto_data_hash(Txt, H, [algorithm(sha256), encoding(utf8)]).

pic_memoire(Ko) :-
    (   exists_file('/proc/self/status'),
        setup_call_cleanup(open('/proc/self/status', read, S), read_string(S, _, T), close(S)),
        split_string(T, "\n", "", Ls), member(L, Ls), string_concat("VmHWM:", Rest, L),
        split_string(Rest, " ", " \t", Ps), member(P, Ps), number_string(Ko, P)
    ->  true
    ;   Ko = null ).
