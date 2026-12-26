/*  La requête fermée de la VRAIE notation Iconclass sur un texte, avec son statut et ses atomes manquants, pour l'attribution des omissions
    (docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3). Il remplace, pour cet usage, le script de mesure hors dépôt complement.pl de la mesure NOYAU 0.4.

        swipl --stack-limit=3g outils/mesure/requete_fermee.pl PAIRES.tsv ENTREES.jsonl SORTIE_DOSSIER --base BASE --k DOSSIER_K
                                                             [--delai SECONDES] [--k-essai] [--ecraser]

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

    Ce que l'outil fait, sans refaire aucune règle :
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
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- use_module(library(time)).
:- use_module('../noyau/choix_k').
:- encoding(utf8).

version_outil("requete_fermee 1.0").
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
    ;   throw(error(usage_incorrect('swipl outils/mesure/requete_fermee.pl PAIRES.tsv ENTREES.jsonl SORTIE_DOSSIER --base BASE --k K [--delai S] [--k-essai] [--ecraser]'), _))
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
    empreinte_dossier(Base, BaseEmp),
    controler_index(Base),
    charger_index(Base),
    requetes_des_paires(PaireDocs, Requetes),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K), k_mode_json(KInfo, Km),
    % --- le moteur --------------------------------------------------------------------------------------------------------
    charger_moteur(Base),
    analyser_textes(Requetes, Analyses),
    echauffer(K, Requetes),
    get_time(T1),
    evaluer_textes(K, Delai, Requetes, Analyses, Lignes),
    get_time(T2),
    ecrire_sorties(Sortie, Paires0, Entrees0, Opts, Base, BaseEmp, K, Km, KInfo, Delai, Lignes, t(T0, T1, T2)),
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

% les textes dans l'ordre de leur première paire ; les lignes dans l'ordre des paires
evaluer_textes(K, Delai, Requetes, Analyses, Lignes) :-
    findall(Id, member(pd(Id, _, _, _, _, _, _, _, _), Requetes), Ids0),
    list_to_set(Ids0, Ids),
    length(Ids, NT),
    foldl(evaluer_texte(K, Delai, Requetes, Analyses, NT), Ids, Parts, 1, _),
    append(Parts, Lignes0),
    list_to_assoc(Lignes0, A),
    maplist(ligne_de_la_paire(A), Requetes, Lignes).
ligne_de_la_paire(A, pd(Id, N, _, _, _, _, _, _, _), Ligne) :- get_assoc(Id-N, A, Ligne).

% le délai est celui du texte : une échéance commune à sa lecture et à toutes ses requêtes
evaluer_texte(K, Delai, Requetes, Analyses, NT, Id, Lignes, I, I1) :-
    I1 is I + 1,
    findall(R, ( member(R, Requetes), R = pd(Id, _, _, _, _, _, _, _, _) ), Rs),
    Rs = [pd(Id, _, Doc, _, _, _, _, _, _)|_],
    get_assoc(Id, Analyses, A),
    get_time(T0), Echeance is T0 + Delai,
    (   A == sans_description -> Graphe = sans_description
    ;   A = analyse(Ph),
        sous_echeance(Echeance, lire_graphe(Doc, Ph, Fs), Issue),
        ( Issue == fait -> Graphe = graphe(Fs) ; Graphe = interrompu )
    ),
    maplist(evaluer_paire(K, Echeance, Graphe), Rs, Lignes),
    (   I mod 20 =:= 0 -> format(user_error, "textes ~d/~d~n", [I, NT]) ; true ).

% sous_echeance(+Echeance, :But, -Issue) : fait | interrompu ; toute autre erreur passe
:- meta_predicate sous_echeance(+, 0, -).
sous_echeance(Echeance, But, Issue) :-
    get_time(T), Reste is Echeance - T,
    (   Reste =< 0 -> Issue = interrompu
    ;   catch(call_with_time_limit(Reste, But), time_limit_exceeded, Issue0 = interrompu)
    ->  ( nonvar(Issue0) -> Issue = Issue0 ; Issue = fait )
    ;   throw(error(erreur_interne(but_echoue(But)), _))
    ).

evaluer_paire(K, Echeance, Graphe, pd(Id, N, _, L, Ty, Su, St, Rs, Fa), (Id-N)-Ligne) :-
    maplist(q, Rs, RsS), q(Ty, TyS), q(Fa, FaS), q(Su, SuS),
    Base = _{id_texte: Id, notation: N, langue: L, langue_requete: L, statut_compilation: St, raisons: RsS,
             type: TyS, famille: FaS, requete: SuS, definition_candidats: "complement_04"},
    resultat(K, Echeance, Graphe, L, Su, Res),
    marque_index_perime(Base.put(Res), Ligne).

% la marque de la commande (controler_index_requetes/1), sur chaque ligne ; aucune marque quand l'index est à jour
marque_index_perime(L0, L) :-
    (   nb_current(index_perime, M), M \== aucun -> L = L0.put(index_perime, M) ; L = L0 ).

resultat(_, _, sans_description, _, _, _{statut: sans_description, atomes: []}) :- !.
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
ecrire_sorties(Sortie, PairesF, EntreesF, Opts, Base, BaseEmp, K, Km, KInfo, Delai, Lignes, t(T0, T1, T2)) :-
    % tout ce qui peut échouer est calculé avant la première écriture
    crypto_file_hash(PairesF, ShaP, [algorithm(sha256), encoding(octet)]),
    crypto_file_hash(EntreesF, ShaE, [algorithm(sha256), encoding(octet)]),
    code_du_repo(Code),
    manifeste_k(K, Mk),
    oedipamaas:versions(Base, V0),            % le moteur et l'analyseur, dits comme par la commande
    reglages(Delai, Reglages),
    comptes(Lignes, Comptes),
    directory_file_path(Sortie, 'requete_fermee.jsonl', FL),
    directory_file_path(Sortie, 'MANIFESTE_requete_fermee.json', FM),
    ( exists_directory(Sortie) -> true ; make_directory_path(Sortie) ),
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
    Manifeste = _{ test: Test,
                   outil: _{nom: "requete_fermee", version: Vo, specification: "docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3"},
                   code: Code,
                   k: _{chemin: Kdir, empreinte_k: Mk.empreinte_k, empreinte_k_pl: Mk.empreinte_k_pl, version: Km.version, mode: Km.mode,
                        usage: Km.usage, module: Km.module},
                   base: BaseEmp.put(chemin, BaseS),
                   entrees: _{paires_tsv: _{chemin: PairesS, sha256: ShaP}, entrees_jsonl: _{chemin: EntreesS, sha256: ShaE}},
                   sorties: _{requete_fermee_jsonl: _{sha256: ShaL, lignes: NL}},
                   comptes: Comptes,
                   moteur: V0.moteur,
                   analyseur: V0.analyseur,
                   reglages: Reglages,
                   execution: _{ecraser: Ecr, date: Date, duree_s: Duree, duree_preparation_s: DChg, duree_evaluation_s: DEval, pic_memoire_ko: Pic} },
    setup_call_cleanup(open(FM, write, S3, [encoding(utf8), newline(posix)]),
                       ( json_write_dict(S3, Manifeste, [width(0), null(null)]), nl(S3) ), close(S3)).

comptes(Lignes, _{paires: NP, textes: NT, statuts: Sts, statuts_compilation: Stc}) :-
    length(Lignes, NP),
    findall(I, ( member(L, Lignes), get_dict(id_texte, L, I) ), Is0), sort(Is0, Is), length(Is, NT),
    findall(S, ( member(L, Lignes), get_dict(statut, L, S) ), Ss), compter(Ss, Sts),
    findall(S, ( member(L, Lignes), get_dict(statut_compilation, L, S) ), Cs), compter(Cs, Stc).
compter(Xs, D) :- msort(Xs, Ys), clumped(Ys, Ps), dict_pairs(D, c, Ps).

reglages(Delai, _{delai_par_texte_s: Delai, budget_noyau: B, noyau: Vn, environnement: Env, index_perime: Perime}) :-
    satisfaction:budget(B), satisfaction:version_noyau(Vn0), atom_string(Vn0, Vn),
    findall(Nom-V, ( member(Nom, ['OEDIPAMAAS_ANALYSEUR', 'OEDIPAMAAS_ANCRAGE', 'OEDIPAMAAS_REFONTE', 'OEDIPAMAAS_SURETE',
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
