/*  Le vérificateur de typage (docs/ETAPE2_SENS_LIBELLES.md, § 6.3, avec les §§ 2, 4, 4.6, 4.7, 5.4, 6.2 et 7.1). Module
    indépendant du calcul : il relit la ressource par son propre lecteur, lit les données de la base (WordNet, WOLF,
    Iconclass, analyse des libellés, analyses des parenthèses), la table des sortes, la configuration et, s'il est donné,
    le fichier d'attestation, et refait chaque contrôle par ses propres prédicats. Il n'importe aucun module de
    oedipamaas/typage/ ni de oedipamaas/k/. Seul le contrôle de fraîcheur (socle/empreinte_code.pl) est partagé avec les
    autres produits de la base. Il ne vérifie pas l'analyse des libellés ni celle des parenthèses (§ 3.3, deuxième
    précision) : il lit ce qu'elles ont enregistré, et contrôle seulement qu'aucun texte n'en est absent.

    Le rectificatif § 4.7 l'emporte : aucune paire de sortes n'exclut (la liste d'axiomes est vide) ; chaque exclusion de
    C-trad cite les liens sens(Langue, Mot, Synset) de ses arêtes, avec leur statut ; une arête n'est vitale que dans le
    graphe de tous les mots pleins du libellé ; P_pref ne vaut que pour la recopie stricte ; meme_point/3 ne fusionne
    jamais deux points d'une même notation dans une même langue (INV-Δ7) ; une suspension vaut aussi pour le point
    identifié par C-trad dans l'autre langue.

    Arbitrages de la deuxième série et suivants (§ 4.7) : un mot plein qu'aucun atome n'emploie (mot d'une clé sans sens
    dans K, NUM, mot d'un second libellé) est un sommet du graphe d'appariement, pas un point, et ne porte ni n'entraîne
    d'exclusion ; une arête est vitale dans le graphe des seuls points ET dans le graphe complet de chaque libellé ; des
    libellés d'une langue dont les clés diffèrent ne donnent aucun point de clé pour cette langue ; un fichier
    d'attestation sans assertion, même vide, est lu. Le « mot d'un second libellé » est lu sans dépendre de l'ordre des
    libellés : un mot qui n'est pas à la même place, sous la même forme, dans chaque libellé de la langue n'est pas un point.

    Arbitrage après la revue ciblée (§ 4.7) : le mot d'un point ne masque jamais un jeton. Les sommets sont reconstruits
    depuis l'analyse du libellé ; chaque sommet porte l'union des sens de sa forme, de son lemme et du mot retenu pour le
    point ; un composé ne couvre ses jetons que s'il a au moins un sens dans K. Un jeton n'est compté que dans un sommet :
    une ancre a une seule écriture (§ 6.2, « canonique ») et deux points qui ont un sens ne se partagent aucun jeton.
    Les analyses des libellés et des parenthèses sont des entrées : elles ne sont pas refaites (limite déclarée).

    Arbitrages après la contre-vérification (§ 4.7) : un composé ne couvre que des jetons contigus ; le mot retenu d'un
    point est recalculé ici (forme ou lemme de chaque jeton et, en anglais, formes de base de la morphologie de WordNet,
    réécrite ci-dessous d'après ses règles de détachement et ses listes d'exceptions *.exc) ; l'inventaire d'un mot est
    clos sans tenir compte de la casse. La spécification donne un ensemble de mots admis, pas un choix unique : la
    ressource garde le choix à l'intérieur de cet ensemble (limite déclarée).

    verifier_base(+Base, +Options, -Rapport)
        Options : config(F) (défaut : oedipamaas/typage/config_defaut.pl), table(F) (défaut :
          oedipamaas/k/sortes_wordnet30.pl), attestation(F) (le provenance_lexicale.pl de outils/k/attester_accord.pl ; sans
          elle, aucun lien français n'est accepté comme attesté), empreinte(exiger|ignorer) (défaut exiger ; ignorer n'est
          prévu que pour les mondes d'essai de tests/typage/mutants/, et le rapport le dit),
          morphologie(Dossier) (le dict/ de WordNet : noun.exc, verb.exc, adj.exc ; défaut : la variable d'environnement
          WORDNET_DICT ; ni l'un ni l'autre est une erreur).
        Rapport = rapport(Verdicts, Violations, Constats, Comptes) :
          Verdicts    verdict(P, V, Contrainte, acceptee | refusee(Raison)), une par exclusion, dans l'ordre de la ressource ;
          Violations  liste triée : ce qui refuse la ressource hors d'une exclusion (fraîcheur, INV-Δ2, Δ3, Δ4, Δ7, témoin,
                      contradictions, domaines, points, identifications, parenthèses) ;
          Constats    liste triée : informations qui ne refusent rien (limites du contrôle) ;
          Comptes     liste Cle-N.
        verifier_ressource/4 fait de même sur une liste de faits donnée (les mutants), avec le même monde.
    charger_monde(+Base, +Options)   charge les données une fois ; les appels suivants les réemploient.
    lire_ressource(+Fichier, -Faits) lecture contrôlée de typage_libelles.pl : jamais consulté.
    ecrire_rapport(+Flux, +Rapport)
*/
:- module(verificateur_typage, [ verifier_base/3, verifier_ressource/4, charger_monde/2, lire_ressource/2, ecrire_rapport/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(option)).
:- use_module(library(error)).
:- use_module(library(filesex)).
:- use_module(library(ugraphs)).
:- use_module(library(aggregate)).
:- use_module(library(unicode)).
:- use_module('../socle/empreinte_code', [racine_du_depot/1, controler_produit/4, sha256_fichier/2]).

% le monde : chargé une fois
:- dynamic monde_charge/1, sorte_concept/2, lex_sorte/2, paire_table/3, version_table_lue/1,
           config_fondement/2, config_cloture/3, config_inconnue/1, config_version/1, config_borne/1, memo_sous/2, memo_sens/4,
           table_violation/1, par/6, attestee_par/2, regle_attestation/1, sha_attestation/1, lemme_bas/4, exc_wn/3.
% la ressource en cours de vérification
:- dynamic pt/6, di/3, ex/5, dm/3, meme/3, app/4, tem/2, prem/2, contra/3, susp/3, version_res/1,
           rep/2, contrainte/3, app_valide/2, memo_premisse/2, violation/1, constat/1, anomalie_point/2,
           memo_restreint/2, memo_graphe/3.

predicats_ressource([ version_typage/1, point/6, domaine_initial/3, exclusion/4, domaine/3, meme_point/3, appariement/4,
                      temoin/2, premisse/2, contradiction/3, suspension/3 ]).

% les marques dont le texte est analysé (§ 6.2, « Parenthèses »)
marque_analysee(M) :- memberchk(M, [facultatif, exclusion, exemple, alternative, qualificatif, type, variante, nom]).

% =====================================================================================================================
% La lecture contrôlée de la ressource
% =====================================================================================================================

lire_ressource(Fichier, Faits) :-
    must_be(atom, Fichier),
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_flux(S, Faits), close(S)),
    (   Faits == [] -> domain_error(ressource_non_vide, Fichier) ; true ).

lire_flux(S, Faits) :-
    read_term(S, T, [syntax_errors(error)]),
    predicats_ressource(Preds),
    (   T = (:- module(typage_libelles, Exports)), msort(Exports, E1), msort(Preds, E1) -> true
    ;   domain_error(en_tete_de_typage_libelles, T)
    ),
    lire_corps(S, Preds, Faits).

lire_corps(S, Preds, Faits) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> Faits = []
    ;   T == (:- encoding(utf8)) -> lire_corps(S, Preds, Faits)
    ;   nonvar(T), T = (:- dynamic PI), memberchk(PI, Preds) -> lire_corps(S, Preds, Faits)
    ;   ground(T), functor(T, N, A), memberchk(N/A, Preds) -> Faits = [T|Fs], lire_corps(S, Preds, Fs)
    ;   domain_error(fait_de_typage_libelles, T)
    ).

% =====================================================================================================================
% Le monde : données de la base, parenthèses, table des sortes, configuration, attestation
% =====================================================================================================================

charger_monde(Base, Options) :-
    once(charger_monde_(Base, Options)).
charger_monde_(Base, Options) :-
    must_be(atom, Base), must_be(list, Options),
    racine_du_depot(R),
    directory_file_path(R, 'oedipamaas/typage/config_defaut.pl', ConfigDefaut),
    directory_file_path(R, 'oedipamaas/k/sortes_wordnet30.pl', TableDefaut),
    option(config(Config), Options, ConfigDefaut),
    option(table(Table), Options, TableDefaut),
    option(attestation(Attest), Options, aucune),
    dossier_de_morphologie(Options, Morpho),
    Cle = monde(Base, Config, Table, Attest, Morpho),
    (   monde_charge(Cle) -> true
    ;   retractall(monde_charge(_)),
        maplist(charger_donnees(Base), [wordnet, ressources, iconclass, libelles_lus]),
        indexer_inventaires,
        lire_exceptions(Morpho),
        lire_parentheses(Base),
        lire_config(Config),
        lire_table(Table),
        lire_attestation(Attest),
        assertz(monde_charge(Cle))
    ).

charger_donnees(Base, Nom) :-
    atom_concat(Nom, '.pl', Fn), directory_file_path(Base, Fn, F),
    (   exists_file(F) -> true ; existence_error(file, F) ),
    (   module_property(Nom, file(Ancien)), Ancien \== F -> unload_file(Ancien) ; true ),
    load_files(F, [silent(true), if(not_loaded), imports([])]).

% l'inventaire sans casse (§ 4.7) : chaque lemme de WordNet et de WOLF, indexé par sa forme en minuscules
indexer_inventaires :-
    retractall(lemme_bas(_, _, _, _)),
    forall(wordnet:s(S, _, W, P, _, _), ( downcase_atom(W, D), assertz(lemme_bas(D, en, P, S)) )),
    forall(ressources:wolf(S, W), ( downcase_atom(W, D), Pre is S // 100000000, assertz(lemme_bas(D, fr, Pre, S)) )),
    forall(member(L, [en, fr]), ( lemme_bas(_, L, _, _) -> true ; existence_error(inventaire_des_sens, L) )).

dossier_de_morphologie(Options, D) :-
    (   option(morphologie(D0), Options) -> true
    ;   getenv('WORDNET_DICT', D0), D0 \== '' -> true
    ;   existence_error(dossier_de_morphologie, 'morphologie(Dossier) ou WORDNET_DICT')
    ),
    must_be(atom, D0),
    ( exists_directory(D0) -> D = D0 ; existence_error(directory, D0) ).

% les listes d'exceptions de WordNet : « forme base1 base2... », un mot composé s'écrit avec des traits de soulignement
lire_exceptions(Dossier) :-
    retractall(exc_wn(_, _, _)),
    maplist(lire_exc(Dossier), [n-'noun.exc', v-'verb.exc', a-'adj.exc']).
lire_exc(Dossier, Cat-Nom) :-
    directory_file_path(Dossier, Nom, F),
    ( exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    split_string(Texte, "\n", "\r", Lignes0), exclude(==(""), Lignes0, Lignes),
    ( Lignes == [] -> domain_error(liste_d_exceptions_non_vide, F) ; true ),
    maplist(ranger_exc(F, Cat), Lignes).
ranger_exc(F, Cat, Ligne) :-
    split_string(Ligne, " ", "", Champs0), exclude(==(""), Champs0, Champs),
    (   Champs = [Forme0, B1|Bs] -> true ; domain_error(ligne_d_exception(F), Ligne) ),
    atom_string(Forme, Forme0),
    forall(member(B0, [B1|Bs]), ( atom_string(B, B0), assertz(exc_wn(Cat, Forme, B)) )).

% les analyses des parenthèses (§ 6.2), lues par read_term, jamais consultées
lire_parentheses(Base) :-
    retractall(par(_, _, _, _, _, _)),
    directory_file_path(Base, 'typage_parentheses.pl', F),
    ( exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_par(S), close(S)).
lire_par(S) :-
    read_term(S, T, [syntax_errors(error)]),
    ( T = (:- module(typage_parentheses, [parenthese/6])) -> lire_par_corps(S)
    ; domain_error(en_tete_de_typage_parentheses, T) ).
lire_par_corps(S) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> true
    ;   ( T == (:- encoding(utf8)) ; T == (:- dynamic parenthese/6) ) -> lire_par_corps(S)
    ;   ground(T), T = parenthese(N, L, R, K, Tx, Phs), atom(N), atom(L), integer(R), integer(K), string(Tx), is_list(Phs)
    ->  assertz(par(N, L, R, K, Tx, Phs)), lire_par_corps(S)
    ;   domain_error(fait_de_typage_parentheses, T)
    ).

lire_termes(Fichier, Termes) :-
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_tous(S, Termes), close(S)),
    (   Termes == [] -> domain_error(fichier_non_vide, Fichier) ; true ).
lire_tous(S, Ts) :-
    read_term(S, T, [syntax_errors(error)]),
    ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_tous(S, R) ).

lire_config(Fichier) :-
    lire_termes(Fichier, Ts),
    retractall(config_fondement(_, _)), retractall(config_cloture(_, _, _)), retractall(config_inconnue(_)),
    retractall(config_version(_)), retractall(config_borne(_)),
    maplist(ranger_config, Ts),
    forall(member(K, [p_cls, p_pref, p_trad, paires]),
           ( config_fondement(K, _) -> true ; existence_error(fondement_de_configuration, K) )),
    ( config_version(_) -> true ; existence_error(terme_de_configuration, version_ressource) ),
    ( config_borne(_) -> true ; existence_error(terme_de_configuration, borne_cas) ).
ranger_config(fondement(K, F)) :- !, assertz(config_fondement(K, F)).
ranger_config(cloture(L, C, F)) :- !, assertz(config_cloture(L, C, F)).
ranger_config(version_ressource(V)) :- !, assertz(config_version(V)).
ranger_config(borne_cas(B)) :- !, assertz(config_borne(B)).
ranger_config(T) :- assertz(config_inconnue(T)).

% la table (une donnée) : sortes, correspondances lexfile, paires déclarées. § 4.7 : aucune paire n'est un axiome ; INV-S1
% (sur toutes les paires déclarées) et INV-S2 (les sortes elles-mêmes) restent contrôlés ; noun.object sans sorte (§ 4.6)
lire_table(Fichier) :-
    lire_termes(Fichier, Ts),
    retractall(sorte_concept(_, _)), retractall(lex_sorte(_, _)), retractall(paire_table(_, _, _)),
    retractall(version_table_lue(_)), retractall(memo_sous(_, _)),
    retractall(memo_sens(_, _, _, _)), retractall(table_violation(_)),
    forall(member(sorte(N, C), Ts), assertz(sorte_concept(N, C))),
    forall(member(lexfile_sorte(L, N), Ts), assertz(lex_sorte(L, N))),
    forall(member(paire_declaree(A, B, St), Ts), ( ordonner(A, B, A1, B1), assertz(paire_table(A1, B1, St)) )),
    ( paire_table(_, _, _) -> true ; existence_error(terme_de_table, paire_declaree) ),
    forall(member(version_table(V), Ts), assertz(version_table_lue(V))),
    ( version_table_lue(_) -> true ; existence_error(terme_de_table, version_table) ),
    forall(paire_table(A, B, axiome), assertz(table_violation(axiome_declare_dans_la_table(A, B)))),
    forall(( lex_sorte('noun.object', So) ), assertz(table_violation(noun_object_rattache(So)))),
    forall(sorte_concept(N, C), ( coherent(C) -> true ; assertz(table_violation(inv_s2_sorte_incoherente(N, C))) )),
    findall(N-D, ( sorte_concept(N, C), descendants(C, D) ), NDs), list_to_assoc(NDs, DA),
    forall(paire_table(A, B, _), inv_s1(DA, A, B)).

ordonner(A, B, A, B) :- A @< B, !.
ordonner(A, B, B, A).

inv_s1(DA, A, B) :-
    (   get_assoc(A, DA, SA), get_assoc(B, DA, SB)
    ->  ord_intersection(SA, SB, I),
        ( I == [] -> true ; I = [E|_], assertz(table_violation(inv_s1(A, B, concept_commun(E)))) )
    ;   assertz(table_violation(paire_de_sorte_non_declaree(A, B)))
    ).

% les descendants d'un concept (et lui-même), par les pas hyp et ins
descendants(C, D) :-
    setup_call_cleanup(true, ( desc_([C]), findall(X, vu_desc(X), L), sort(L, D) ), retractall(vu_desc(_))).
:- dynamic vu_desc/1.
desc_([]).
desc_([X|F]) :-
    (   vu_desc(X) -> desc_(F)
    ;   assertz(vu_desc(X)),
        findall(Y, ( wordnet:hyp(Y, X) ; wordnet:ins(Y, X) ), Ys),
        append(Ys, F, F1), desc_(F1)
    ).

% l'attestation (§ 4.7, § 6.2) : la règle d'accord et les assertions validées indépendamment, avec leurs témoins
lire_attestation(Attest) :-
    retractall(attestee_par(_, _)), retractall(regle_attestation(_)), retractall(sha_attestation(_)),
    (   Attest == aucune -> true
    ;   must_be(atom, Attest),
        ( exists_file(Attest) -> true ; existence_error(file, Attest) ),
        setup_call_cleanup(open(Attest, read, S, [encoding(utf8)]), lire_att(S), close(S)),
        % un fichier sans assertion, même vide, est lu (§ 4.7) ; la règle d'accord n'est exigée que si un lien est validé
        ( attestee_par(_, _), \+ regle_attestation(_) -> existence_error(terme_d_attestation, version) ; true ),
        sha256_fichier(Attest, H), assertz(sha_attestation(H))
    ).
lire_att(S) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> true
    ;   ground(T), T = version(V), \+ regle_attestation(_) -> assertz(regle_attestation(V)), lire_att(S)
    ;   ground(T), T = assertion(L, Cle, C, Statut, _, Temoins), is_list(Temoins)
    ->  ( Statut == validee_independamment -> assertz(attestee_par(L-Cle-C, Temoins)) ; true ),
        lire_att(S)
    ;   ground(T), ( T = divergence(_, _, _) ; T = relations_k(_, _, _, _) ) -> lire_att(S)
    ;   domain_error(terme_d_attestation, T)
    ).

% --- WordNet et WOLF (K de la base : mêmes conventions de graphie que l'adaptateur) -----------------------------------

pas_inclusion(S, P) :- wordnet:hyp(S, P).
pas_inclusion(S, P) :- wordnet:ins(S, P), \+ wordnet:hyp(S, P).

sens_k(L, Cat, Mot, Sens) :-
    (   memo_sens(L, Cat, Mot, S0) -> Sens = S0
    ;   findall(S, sens_un(L, Cat, Mot, S), Ss0), sort(Ss0, Sens), assertz(memo_sens(L, Cat, Mot, Sens))
    ).
sens_un(L, Cat, Mot, S) :- graphies(Mot, Gs), member(W, Gs), sens_graphie(L, Cat, W, S).
graphies(W, [W|Gs]) :-
    findall(G, ( member(De-Vers, ['-'-' ', ' '-'-']), sub_atom(W, _, _, _, De), atomic_list_concat(Ps, De, W),
                 atomic_list_concat(Ps, Vers, G) ), Gs).
sens_graphie(en, Cat, W, S) :- downcase_atom(W, D), pos_wn(Cat, P), lemme_bas(D, en, P, S).
sens_graphie(fr, Cat, W, S) :- downcase_atom(W, D), prefixe_cat(Cat, Pre), lemme_bas(D, fr, Pre, S).
pos_wn(n, n). pos_wn(v, v). pos_wn(a, a). pos_wn(a, s). pos_wn(r, r).
prefixe_cat(n, 1). prefixe_cat(v, 2). prefixe_cat(a, 3). prefixe_cat(r, 4).

% l'ensemble des ancêtres stricts et de soi
ancetres_wn(S, As) :-
    (   memo_sous(S, A0) -> As = A0
    ;   anc_([S], [S], As), assertz(memo_sous(S, As))
    ).
anc_([], V, V).
anc_([X|F], V0, V) :-
    findall(P, pas_inclusion(X, P), Ps0), sort(Ps0, Ps),
    ord_subtract(Ps, V0, N), ord_union(V0, N, V1), append(N, F, F1),
    anc_(F1, V1, V).

sous_sorte_wn(S, Sorte) :- sorte_concept(Sorte, C), ancetres_wn(S, As), ord_memberchk(C, As).

% INV-S2 : la sorte de la lexfile, quand elle en a une, est parmi les sortes que donne l'hyperonymie
coherent(S) :-
    forall(( wordnet:lexfile(S, Lf), lex_sorte(Lf, A) ), sous_sorte_wn(S, A)).

% =====================================================================================================================
% La vérification
% =====================================================================================================================

verifier_base(Base, Options, Rapport) :-
    must_be(atom, Base),
    option(empreinte(E), Options, exiger),
    must_be(oneof([exiger, ignorer]), E),
    charger_monde(Base, Options),
    directory_file_path(Base, 'typage_libelles.pl', F),
    lire_ressource(F, Faits),
    once(verifier_(Faits, fraicheur(Base, E), Rapport)).

% sur une liste de faits (mutants) : même monde, déjà chargé par charger_monde/2 ; la fraîcheur n'est pas un fait de ces données
verifier_ressource(Base, Faits, Options, Rapport) :-
    charger_monde(Base, Options),
    once(verifier_(Faits, sans_fraicheur, Rapport)).

verifier_(Faits, Fraicheur, rapport(Verdicts, Violations, Constats, Comptes)) :-
    ranger(Faits),
    controler_version_declaree,
    forall(table_violation(V), violer(table(V))),
    forall(config_inconnue(K), constater(cle_de_configuration_ignoree(K))),
    controler_fraicheur(Fraicheur),
    controler_parentheses,
    controler_points,
    controler_jetons_partages,
    controler_inv_delta7,
    classes_de_points,
    controler_domaines_initiaux,
    contraintes_declarees,
    controler_suspensions,
    controler_premisses_enregistrees,
    point_fixe_global(Dstar),
    findall(verdict(P, V, C, R), ( ex(_, P, V, C, Pr), verdict_exclusion(P, V, C, Pr, Dstar, R) ), Verdicts),
    controler_inv_delta2,
    controler_restants(Dstar),
    controler_etats,
    controler_bot(Verdicts),
    controler_temoins,
    controler_contradictions(Dstar),
    constats_globaux(Dstar),
    findall(V, violation(V), Vs0), sort(Vs0, Violations),
    findall(C, constat(C), Cs0), sort(Cs0, Constats),
    comptes(Verdicts, Violations, Comptes).

ranger(Faits) :-
    retractall(pt(_, _, _, _, _, _)), retractall(di(_, _, _)), retractall(ex(_, _, _, _, _)), retractall(dm(_, _, _)),
    retractall(meme(_, _, _)), retractall(app(_, _, _, _)), retractall(tem(_, _)), retractall(prem(_, _)),
    retractall(contra(_, _, _)), retractall(susp(_, _, _)), retractall(version_res(_)), retractall(rep(_, _)),
    retractall(contrainte(_, _, _)), retractall(app_valide(_, _)), retractall(memo_graphe(_, _, _)),
    retractall(memo_premisse(_, _)), retractall(violation(_)), retractall(constat(_)),
    retractall(anomalie_point(_, _)), retractall(memo_restreint(_, _)),
    ranger_(Faits, 0),
    (   pt(_, _, _, _, _, _) -> true ; violer(ressource_sans_point) ),
    ( version_res(_) -> true ; violer(ressource_sans_version) ).

ranger_([], _).
ranger_([F|Fs], N) :- ranger_un(F, N, N1), ranger_(Fs, N1).
ranger_un(version_typage(V), N, N) :- !, assertz(version_res(V)).
ranger_un(point(P, No, L, A, C, W), N, N) :- !,
    ( P == p(No, L, A) -> true ; violer(point_mal_nomme(P)) ),
    ( pt(P, _, _, _, _, _) -> violer(point_en_double(P)) ; assertz(pt(P, No, L, A, C, W)) ).
ranger_un(domaine_initial(P, Vs, I), N, N) :- !, ( di(P, _, _) -> violer(domaine_initial_en_double(P)) ; assertz(di(P, Vs, I)) ).
ranger_un(domaine(P, R, E), N, N) :- !, ( dm(P, _, _) -> violer(domaine_en_double(P)) ; assertz(dm(P, R, E)) ).
ranger_un(exclusion(P, V, C, Pr), N, N1) :- !, N1 is N + 1, assertz(ex(N1, P, V, C, Pr)).
ranger_un(meme_point(A, B, M), N, N) :- !, assertz(meme(A, B, M)).
ranger_un(appariement(No, A, B, V), N, N) :- !, assertz(app(No, A, B, V)).
ranger_un(temoin(C, A), N, N) :- !, assertz(tem(C, A)).
ranger_un(premisse(Pr, F), N, N) :- !, assertz(prem(Pr, F)).
ranger_un(contradiction(C, Cs, Pr), N, N) :- !, assertz(contra(C, Cs, Pr)).
ranger_un(suspension(P, C, Vs), N, N) :- !, assertz(susp(P, C, Vs)).
ranger_un(T, _, _) :- domain_error(fait_de_typage_libelles, T).

violer(V) :- ( violation(V) -> true ; assertz(violation(V)) ).
constater(C) :- ( constat(C) -> true ; assertz(constat(C)) ).

% la version de la ressource et la borne de cas sont celles de la configuration (B = 64, § 4.6)
controler_version_declaree :-
    (   version_res(v(V, _, borne_cas(B)))
    ->  ( config_version(V) -> true ; violer(version_de_ressource(V)) ),
        ( config_borne(B) -> true ; violer(borne_des_cas(B)) )
    ;   true
    ).

% toute prémisse enregistrée est fondée, même non citée
controler_premisses_enregistrees :-
    findall(Pr, prem(Pr, _), Ps0), sort(Ps0, Ps),
    forall(( member(Pr, Ps), premisse_ok(Pr, D), D \== ok ), violer(premisse_enregistree_non_fondee(D))).

% --- la fraîcheur et les versions nommées (§ 6.2, § 6.3) -------------------------------------------------------------

controler_fraicheur(sans_fraicheur) :- constater(fraicheur_non_controlee).
controler_fraicheur(fraicheur(_, ignorer)) :- constater(fraicheur_non_controlee).
controler_fraicheur(fraicheur(Base, exiger)) :-
    racine_du_depot(R),
    controler_produit(Base, R, typage_libelles, Verdict),
    ( Verdict == ok -> true ; violer(ressource_perimee(Verdict)) ),
    controler_versions(Base, R),
    controler_attestation_de_l_empreinte(Base).

controler_versions(Base, R) :-
    (   version_res(v(_, empreintes(Es), _)) -> true ; Es = [] ),
    directory_file_path(R, 'oedipamaas/k/sortes_wordnet30.pl', Table),
    forall(member(Nom-Fichier, [iconclass-base('iconclass.pl'), wordnet-base('wordnet.pl'),
                                definitions_index-base('definitions_index.pl'), sortes-abs(Table)]),
           ( chemin_de(Base, Fichier, F), sha256_fichier(F, H),
             ( member(Nom-H0, Es) -> ( H0 == H -> true ; violer(version_differente(Nom)) ) ; violer(version_absente(Nom)) ) )),
    constater(empreintes_k_et_code_non_recalculees).
chemin_de(B, base(N), F) :- directory_file_path(B, N, F).
chemin_de(_, abs(F), F).

% le fichier d'attestation donné est celui qui entre dans l'empreinte du calcul (§ 6.2)
controler_attestation_de_l_empreinte(Base) :-
    (   sha_attestation(H)
    ->  directory_file_path(Base, 'typage_libelles.code.empreinte', F),
        (   exists_file(F), lire_termes(F, Ts), member(code_produit(_, typage_libelles, _, _, Fs, _, _), Ts),
            member(fichier(_, H0), Fs), H0 == H
        ->  true
        ;   violer(attestation_absente_de_l_empreinte)
        )
    ;   true
    ).

% --- les occurrences des libellés (§ 6.2, « Ancres ») --------------------------------------------------------------------
% t(R, K, S, I) : partie R, K = 0 pour le texte de la partie, K >= 1 pour sa K-ième marque ; phrase S, mot I

occurrence(N, L, t(R, K, S, I), F, Lm, Pos, D, E) :-
    phrases(N, L, R, K, Phs),
    nth1(S, Phs, phrase(Ms)),
    member(mot(I, F, Lm, Pos, _, _, _, D, E), Ms).
phrases(N, L, R, 0, Phs) :- libelles_lus:partie(N, L, R, _, _, _, Phs).
phrases(N, L, R, K, Phs) :- par(N, L, R, K, _, Phs).
texte_de(N, L, R, 0, T) :- libelles_lus:partie(N, L, R, _, T, _, _), !.
texte_de(N, L, R, K, T) :- K > 0, par(N, L, R, K, T0, _), !, atom_string(T, T0).

% les libellés d'une langue, chacun avec ses parties : l'analyse les enregistre à la suite, chacun à partir de la partie 1
variantes(N, L, Vs) :-
    findall(p(R, Ms, Phs), libelles_lus:partie(N, L, R, _, _, Ms, Phs), Ps),
    decouper(Ps, Vs).
decouper([], []).
decouper([P|Ps], [[P|Q]|Vs]) :- suite_du_libelle(Ps, Q, Reste), decouper(Reste, Vs).
suite_du_libelle([P|Ps], [P|Q], Reste) :- P = p(R, _, _), R \== 1, !, suite_du_libelle(Ps, Q, Reste).
suite_du_libelle(Reste, [], Reste).

% les phrases d'un libellé : le texte d'une partie (K = 0) ou de sa K-ième marque
phrases_de_variante(N, L, Variante, R, K, Phs) :-
    member(p(R, Ms, Phs0), Variante),
    (   K = 0, Phs = Phs0
    ;   nth1(K, Ms, M), compound(M), arg(1, M, Tx), string(Tx), par(N, L, R, K, Tx, Phs)
    ).
mot_de_variante(N, L, Variante, t(R, K, S, I), F, Lm, Pos) :-
    phrases_de_variante(N, L, Variante, R, K, Phs),
    nth1(S, Phs, phrase(Ms)),
    member(mot(I, F, Lm, Pos, _, _, _, _, _), Ms).

% l'ancre : p_S_I (partie 1), rR_S_I (partie R >= 2), mR_K_S_I (K-ième marque de la partie R)
ancre_occ(A, t(R, K, S, I)) :-
    atom(A), atomic_list_concat([Pre|Nums], '_', A), maplist(entier, Nums, Is),
    ancre_(Pre, Is, R, K, S, I).
ancre_(p, [S, I], 1, 0, S, I) :- !.
ancre_(Pre, [S, I], R, 0, S, I) :- atom_concat(r, A, Pre), !, entier(A, R), R >= 2.
ancre_(Pre, [K, S, I], R, K, S, I) :- atom_concat(m, A, Pre), entier(A, R), R >= 1, K >= 1.
entier(A, N) :- atom_codes(A, Cs), Cs \== [], forall(member(C, Cs), code_type(C, digit)), number_codes(N, Cs).

% § 6.2, « P = p(N, L, Ancre), canonique » : une occurrence n'a qu'une écriture, et la liste d'un composé a au moins deux
% ancres distinctes dans l'ordre du texte. Sans cela, un même jeton donnerait deux points, donc deux sommets.
ancre_canonique(A) :-
    (   is_list(A) -> A = [_, _|_], maplist(occurrence_canonique, A, Os), sort(0, @<, Os, Os)
    ;   occurrence_canonique(A, _)
    ).
occurrence_canonique(A, t(R, K, S, I)) :-
    ancre_occ(A, t(R, K, S, I)), !,
    (   K =:= 0, R =:= 1 -> atomic_list_concat([p, S, I], '_', A)
    ;   K =:= 0 -> atom_concat(r, R, Pre), atomic_list_concat([Pre, S, I], '_', A)
    ;   atom_concat(m, R, Pre), atomic_list_concat([Pre, K, S, I], '_', A)
    ).

% le token de l'ancre : t(Forme, Lemme, Pos, Debut, Fin, occ(R, K, S, I))
token_de(N, L, A, t(F, Lm, Pos, D, E, Oc)) :-
    ancre_occ(A, Oc), Oc = t(R, K, S, I), occurrence(N, L, t(R, K, S, I), F, Lm, Pos, D, E), !.

cat_pos(n, 'NOUN'). cat_pos(n, 'PROPN'). cat_pos(v, 'VERB'). cat_pos(a, 'ADJ'). cat_pos(a, 'VERB').

% --- les parenthèses : aucun texte ne manque au graphe (§ 4.7 « parenthèses comprises », § 6.2) --------------------------

notations_des_points(NLs) :- findall(N-L, pt(_, N, L, _, _, _), NL0), sort(NL0, NLs).

controler_parentheses :-
    notations_des_points(NLs),
    % les notations des points et leurs ancêtres (les verbes de suspension se lisent aussi chez eux)
    findall(M-L, ( member(N-L, NLs), lignee(N, Ns), member(M, Ns) ), ML0), sort(ML0, MLs),
    forall(member(M-L, MLs), controler_marques(M, L)),
    forall(par(N, L, R, K, Tx, _),
           ( marque_de(N, L, R, K, Tx) -> true ; violer(parenthese_sans_marque(N, L, R, K)) )),
    findall(N-L-R-K, par(N, L, R, K, _, _), Cles), msort(Cles, C1),
    forall(( append(_, [C, C|_], C1) ), violer(parenthese_en_double(C))),
    forall(member(N-L, NLs), controler_variantes(N, L)),
    forall(member(N-L, NLs), controler_textes(N, L)).
% autant de libellés reconstruits dans l'analyse que de libellés dans Iconclass
controler_variantes(N, L) :-
    variantes(N, L, Vs), length(Vs, A), aggregate_all(count, iconclass:libelle(N, L, _), B),
    ( A == B -> true ; violer(libelles_et_analyses_differents(N, L, A, B)) ).
marque_de(N, L, R, K, Tx) :-
    libelles_lus:partie(N, L, R, _, _, Ms, _), nth1(K, Ms, M), compound(M), functor(M, F, 1), marque_analysee(F),
    arg(1, M, Tx), !.
controler_marques(N, L) :-
    forall(( libelles_lus:partie(N, L, R, _, _, Ms, _), nth1(K, Ms, M), compound(M), functor(M, F, 1), arg(1, M, Tx),
             string(Tx) ),
           (   marque_analysee(F)
           ->  (   par(N, L, R, K, Tx2, _) -> ( Tx2 == Tx -> true ; violer(parenthese_differente(N, L, R, K)) )
               ;   violer(parenthese_non_analysee(N, L, R, K)) )
           ;   notation_avec_points(N, L) -> constater(marque_a_texte_hors_de_la_liste_du_6_2(N, L, F))
           ;   true
           )).
notation_avec_points(N, L) :- pt(_, N, L, _, _, _), !.

% les lettres de chaque texte sont couvertes par des tokens ; chaque mot de chaque libellé est dans une partie ou une parenthèse
controler_textes(N, L) :-
    forall(( libelles_lus:partie(N, L, R, _, T, _, Phs), \+ texte_couvert(T, Phs) ),
           violer(texte_non_couvert_par_l_analyse(N, L, R, 0))),
    forall(( par(N, L, R, K, Tx, Phs), atom_string(T, Tx), \+ texte_couvert(T, Phs) ),
           violer(texte_non_couvert_par_l_analyse(N, L, R, K))),
    findall(W, ( ( libelles_lus:partie(N, L, _, _, T, _, _) ; par(N, L, _, _, T, _) ), mots_de(T, Xs), member(W, Xs) ), Vs0),
    sort(Vs0, Vs),
    forall(( iconclass:libelle(N, L, Lib), mots_de(Lib, Ws), ord_subtract(Ws, Vs, Manq), Manq \== [] ),
           violer(mots_du_libelle_hors_du_graphe(N, L, Manq))).
phrases_de(N, L, R, K, Phs) :-
    ( libelles_lus:partie(N, L, R, _, _, _, Phs), K = 0 ; par(N, L, R, K, _, Phs) ).
texte_couvert(T, Phs) :-
    atom_codes(T, Cs),
    findall(D-E, ( member(phrase(Ms), Phs), member(mot(_, _, _, _, _, _, _, D, E), Ms) ), Is),
    forall(( nth0(P, Cs, C), code_type(C, alpha) ), ( member(D-E, Is), integer(D), D =< P, P < E -> true ; fail )).
mots_de(T, Ws) :-
    atom_codes(T, Cs), mots_codes(Cs, W0), maplist([C, A]>>(atom_codes(A0, C), downcase_atom(A0, A)), W0, W1), sort(W1, Ws).
mots_codes([], []).
mots_codes([C|Cs], Ws) :-
    ( code_type(C, alpha) -> mot_codes([C|Cs], W, R), Ws = [W|Ws1], mots_codes(R, Ws1) ; mots_codes(Cs, Ws) ).
mot_codes([C|Cs], [C|W], R) :- code_type(C, alpha), !, mot_codes(Cs, W, R).
mot_codes(R, [], R).

% --- les points : l'occurrence existe dans l'analyse enregistrée, avec ce mot et cette catégorie --------------------------

controler_points :-
    forall(pt(P, N, L, A, C, W),
           (   defaut_de_point(N, L, A, C, W, D) -> assertz(anomalie_point(P, D)), violer(point_non_conforme(P, D)) ; true )).

defaut_de_point(_, L, _, _, _, langue_inconnue(L)) :- \+ memberchk(L, [en, fr]), !.
defaut_de_point(N, L, _, _, _, libelle_absent) :- \+ iconclass:libelle(N, L, _), !.
defaut_de_point(N, L, cle(K), C, W, D) :- !,
    (   \+ ( C == n, cle_de_la_notation(N, K), mot_de_cle(N, L, K, W) ) -> D = cle_non_conforme
    ;   cles_divergentes(N, L) -> D = cles_divergentes
    ).
defaut_de_point(_, _, A, _, _, ancre_non_canonique) :- \+ ancre_canonique(A), !.
defaut_de_point(N, L, A, _, _, ancre_sans_token) :-
    anc_liste(A, As), \+ maplist(token_de(N, L), As, _), !.
defaut_de_point(N, L, A, C, _, categorie_non_conforme) :-
    anc_liste(A, As),
    % l'occurrence partagée avec le parent (préfixe hérité) : la catégorie est celle de l'une des deux analyses
    \+ ( notation_de_l_occurrence(N, L, A, M), maplist(token_de(M, L), As, Ts),
          member(t(_, _, Pos, _, _, _), Ts), cat_pos(C, Pos) ), !.
defaut_de_point(_, _, A, _, _, compose_non_contigu) :- is_list(A), \+ ancres_contigues(A), !.
defaut_de_point(N, L, A, C, W, mot_non_conforme) :-
    anc_liste(A, As), maplist(token_de(N, L), As, Ts), \+ mot_conforme(L, C, Ts, W), !.
% § 4.7 : les mots qu'aucun atome n'emploie ne sont pas des points
defaut_de_point(N, L, A, _, _, mot_d_un_second_libelle) :-
    anc_liste(A, As), member(X, As), absent_d_un_libelle(N, L, X), !.
defaut_de_point(N, L, A, _, _, D) :-
    anc_liste(A, As), member(X, As), ancre_occ(X, O), mot_de_cle_de_gabarit(N, L, O),
    (   cles_divergentes(N, L) -> D = mot_d_une_cle_divergente
    ;   cle_sans_sens(N, L) -> D = mot_d_une_cle_sans_sens
    ), !.

absent_d_un_libelle(N, L, X) :-
    token_de(N, L, X, t(F, _, _, _, _, Occ)),
    variantes(N, L, Vs), member(V, Vs), \+ mot_de_variante(N, L, V, Occ, F, _, _).

% la clé d'un libellé : ce qui suit les deux-points dans chacun de ses segments (séparés par « - »), ou le nom de « (with X) »
cles_du_libelle(T, Ks) :-
    atomic_list_concat(Segments, ' - ', T),
    findall(Y, ( member(Seg, Segments), sub_atom(Seg, _, _, _, ':'), partie_y(Seg, Y) ), Ys),
    (   Ys \== [] -> Ks = Ys
    ;   ( sub_atom(T, _, _, _, ' (with ') ; sub_atom(T, _, _, _, ' (avec ') ), partie_y(T, Y1) -> Ks = [Y1]
    ;   Ks = []
    ).
cles_divergentes(N, L) :-
    cle_de_la_notation(N, _),
    findall(Ks, ( iconclass:libelle(N, L, T), cles_du_libelle(T, Ks) ), Kss0),
    sort(Kss0, [_, _|_]).

% un mot placé après les deux-points d'une notation dont la clé anglaise est celle du gabarit
mot_de_cle_de_gabarit(N, L, t(R, 0, S, I)) :-
    cle_de_la_notation(N, K), normaliser(K, NK),
    once(( iconclass:libelle(N, en, T), cles_du_libelle(T, Ys), member(Y, Ys), normaliser(Y, NK) )),
    libelles_lus:partie(N, L, R, _, _, _, Phs), nth1(S, Phs, phrase(Ms)),
    member(mot(J, ':', _, _, _, _, _, _, _), Ms), I > J.
cle_sans_sens(N, L) :-
    (   pt(_, N, L, cle(_), C, W) -> sens_k(L, C, W, [])
    ;   forall(( iconclass:libelle(N, L, T), cles_du_libelle(T, Ys), member(Y, Ys) ),
               ( downcase_atom(Y, W1), sens_k(L, n, W1, []) ))
    ).

% un point que rien ne refuse : seul lui compte comme point dans le graphe d'appariement
point_valide(P, N, L, A, C, W) :- pt(P, N, L, A, C, W), \+ anomalie_point(P, _).

anc_liste(A, As) :- ( is_list(A) -> As = A ; As = [A] ).
notation_de_l_occurrence(N, _, _, N).
notation_de_l_occurrence(N, L, A, M) :- meme(p(N, L, A), p(M, L, A), prefixe_herite(M)), ancetre_direct(M, N).

% § 4.7 : un composé ne couvre que des jetons contigus : même texte, même phrase, mots de rangs consécutifs
ancres_contigues(As) :- maplist([A, O]>>ancre_occ(A, O), As, Os), occurrences_contigues(Os).
occurrences_contigues([_]) :- !.
occurrences_contigues([t(R, K, S, I), t(R, K, S, J)|Os]) :- J =:= I + 1, occurrences_contigues([t(R, K, S, J)|Os]).
jetons_contigus(Js) :- maplist([t(_, _, _, _, _, O), O]>>true, Js, Os), occurrences_contigues(Os).

% § 4.7, le mot retenu : chaque jeton y contribue sa forme, son lemme ou, en anglais, une forme de base de WordNet pour sa
% forme ; deux jetons collés dans le texte le restent, les autres sont séparés. Le mot composé entier a aussi ses formes de
% base (morphologie de WordNet sur la collocation). La comparaison ignore la casse (inventaire sans casse) et confond
% l'espace et le trait d'union (graphies/2 les confond pour les sens). Aucune autre transformation.
mot_conforme(L, C, Js, W) :- cle_de_mot(W, NW), mot_admis(L, C, Js, NW), !.
mot_admis(L, C, Js, NW) :- suite_admise(Js, L, C, NW).
mot_admis(en, C, [J|Js], NW) :-
    Js \== [], ecrire_suite([J|Js], Forme, _), forme_de_base(C, Forme, B), cle_de_mot(B, NW).
suite_admise([t(F, Lm, _, _, E, O)|Ts], L, C, NW) :-
    mot_admis_du_jeton(L, C, F, Lm, V), cle_de_mot(V, NV), atom_concat(NV, Reste, NW),
    suite_admise_(Ts, E, O, L, C, Reste).
suite_admise_([], _, _, _, _, '').
suite_admise_([J|Ts], E0, O0, L, C, Reste) :-
    J = t(_, _, _, D, _, O),
    ( colle(E0, O0, D, O) -> Suite = Reste ; atom_concat(' ', Suite, Reste) ),
    suite_admise([J|Ts], L, C, Suite).
colle(E, t(R, K, S, I0), D, t(R, K, S, I)) :- I =:= I0 + 1, D == E.
mot_admis_du_jeton(_, _, F, _, F).
mot_admis_du_jeton(_, _, _, Lm, Lm).
mot_admis_du_jeton(en, C, F, _, B) :- forme_de_base(C, F, B).
cle_de_mot(A, N) :- downcase_atom(A, D), atomic_list_concat(P, '-', D), atomic_list_concat(P, ' ', N).

% la morphologie de WordNet (morphy(7WN)) : la liste d'exceptions de la catégorie, si elle connaît la forme ; sinon la
% PREMIÈRE règle de détachement, dans l'ordre de WordNet, qui donne un mot de WordNet de la catégorie. Comme dans WordNet,
% un nom en « ss » ou d'au plus deux lettres n'est pas détaché, et « -ful » est remis après le détachement.
forme_de_base(C, Forme, B) :-
    downcase_atom(Forme, F), atomic_list_concat(P, ' ', F), atomic_list_concat(P, '_', Fu),
    (   exc_wn(C, Fu, _)
    ->  exc_wn(C, Fu, Bu), atomic_list_concat(Q, '_', Bu), atomic_list_concat(Q, ' ', B)
    ;   detachement(C, F, B)
    ).
detachement(C, F, B) :-
    (   C == n, atom_concat(Tronc, ful, F), Tronc \== '' -> Mot = Tronc, Fin = ful
    ;   C == n, ( atom_concat(_, ss, F) ; atom_length(F, Len), Len =< 2 ) -> fail
    ;   Mot = F, Fin = ''
    ),
    once(( regle_de_detachement(C, Suffixe, Ajout), atom_concat(Racine, Suffixe, Mot), Racine \== '',
           atom_concat(Racine, Ajout, B0), sens_k(en, C, B0, [_|_]) )),
    atom_concat(B0, Fin, B).
regle_de_detachement(n, s, '').
regle_de_detachement(n, ses, s).
regle_de_detachement(n, xes, x).
regle_de_detachement(n, zes, z).
regle_de_detachement(n, ches, ch).
regle_de_detachement(n, shes, sh).
regle_de_detachement(n, men, man).
regle_de_detachement(n, ies, y).
regle_de_detachement(v, s, '').
regle_de_detachement(v, ies, y).
regle_de_detachement(v, es, e).
regle_de_detachement(v, es, '').
regle_de_detachement(v, ed, e).
regle_de_detachement(v, ed, '').
regle_de_detachement(v, ing, e).
regle_de_detachement(v, ing, '').
regle_de_detachement(a, er, '').
regle_de_detachement(a, est, '').
regle_de_detachement(a, er, e).
regle_de_detachement(a, est, e).

% la comparaison des clés de gabarit : sans casse, espaces ni traits d'union
normaliser(A, N) :- downcase_atom(A, D), atomic_list_concat(P1, ' ', D), atomic_list_concat(P1, '', A1),
    atomic_list_concat(P2, '-', A1), atomic_list_concat(P2, '', N).

% la clé d'une notation : la dernière parenthèse
cle_de_la_notation(N, K) :-
    sub_atom(N, B, _, 0, Reste), sub_atom(Reste, 0, 1, _, '('), !,
    Debut is B + 1, sub_atom(N, Debut, Len, 1, K), Len > 0.

% le mot d'une clé : des jetons contigus du libellé écrivent le texte de la clé (la clé de la notation, en anglais, ou la
% partie après les deux-points), et le mot retenu est un mot admis pour ces jetons
mot_de_cle(N, L, K, W) :-
    variantes(N, L, Vs), member(Variante, Vs),
    (   L == en, B = K ; iconclass:libelle(N, L, T), partie_y(T, B) ),
    lettres(B, LB),
    suite_de_cle(N, L, Variante, Js),
    ecrire_suite(Js, Forme, _), lettres(Forme, LB),
    mot_conforme(L, n, Js, W), !.
% les lettres et les chiffres d'un texte, en minuscules : sert seulement à situer la clé parmi les jetons
lettres(A, Cs) :- downcase_atom(A, D), atom_codes(D, Cs0), include([C]>>code_type(C, alnum), Cs0, Cs).
suite_de_cle(N, L, Variante, Js) :-
    candidats_de_cle(N, L, Variante, Cands), append(_, Fin, Cands), append(Js, _, Fin), Js \== [], jetons_contigus(Js).
partie_y(T, Y) :- sub_atom(T, B, 1, _, ':'), !, S is B + 1, sub_atom(T, S, _, 0, Y0), rogner(Y0, Y).
partie_y(T, Y) :- sub_atom(T, _, _, 1, I), sub_atom(I, B, 1, _, '('), !, S is B + 1, sub_atom(I, S, _, 0, Y0),
    ( atom_concat('with ', Y1, Y0) -> true ; atom_concat('avec ', Y1, Y0) -> true ; Y1 = Y0 ), rogner(Y1, Y).
rogner(A, B) :- atom_string(A, S0), split_string(S0, "", " .", [S]), atom_string(B, S).

% --- les points identifiés (C-sœurs : préfixe hérité strict, §§ 4.4 et 4.7) et INV-Δ7 --------------------------------------

meme_valide(P1, P2, Par, Raison) :-
    (   \+ pt(P1, _, _, _, _, _) -> Raison = point_inconnu(P1)
    ;   \+ pt(P2, _, _, _, _, _) -> Raison = point_inconnu(P2)
    ;   anomalie_point(P1, _) -> Raison = point_non_conforme(P1)
    ;   anomalie_point(P2, _) -> Raison = point_non_conforme(P2)
    ;   pt(P1, N1, L, A, C, W), pt(P2, N2, L2, A2, C2, W2),
        (   \+ (L == L2, A == A2, C == C2, W == W2) -> Raison = points_differents
        ;   N2 \== Par -> Raison = parent_different
        ;   defaut_prefixe(N1, Par, L, D) -> Raison = D
        ;   A \= cle(_), anc_liste(A, As), member(X, As), \+ ancre_heritee(N1, Par, L, X) -> Raison = ancre_hors_prefixe
        ;   Raison = ok
        )
    ).

% la forme stricte (§ 4.7) : le libellé du parent, recopié caractère pour caractère, suivi de « : » et d'une clé, rien d'autre
defaut_prefixe(N, P, L, D) :-
    (   \+ ancetre_direct(P, N) -> D = pas_le_parent
    ;   \+ iconclass:libelle(N, L, _) -> D = libelle_absent
    ;   \+ iconclass:libelle(P, L, _) -> D = libelle_du_parent_absent
    ;   iconclass:libelle(N, L, T), iconclass:libelle(P, L, TP),
        (   atom_concat(TP, Suite, T)
        ->  ( suite_stricte(Suite) -> fail ; D = prefixe_non_strict )
        ;   D = prefixe_different
        )
    ).
suite_stricte(Suite) :-
    (   atom_concat(' :', R0, Suite) -> true ; atom_concat(':', R0, Suite) ),
    ( atom_concat(' ', K, R0) -> true ; K = R0 ),
    K \== '',
    \+ ( member(M, [':', '(', ')', '~', ' - ']), sub_atom(K, _, _, _, M) ).

% l'occurrence de l'enfant est dans le texte recopié : la partie (ou la marque) du parent en est un préfixe, et le mot y tient
ancre_heritee(N, P, L, A) :-
    token_de(N, L, A, t(F, _, _, _, E, t(R, K, S, I))),
    texte_de(P, L, R, K, TP), texte_de(N, L, R, K, T), atom_concat(TP, _, T), !,
    atom_length(TP, LP), E =< LP,
    ( occurrence(P, L, t(R, K, S, I), FP, _, _, _, _) -> FP == F ; true ).

% parent direct, en traversant les nœuds « (...) »
ancetre_direct(P, N) :-
    iconclass:enfant(Q, N, _),
    ( Q == P -> true ; sub_atom(Q, _, _, 0, '(...)') -> ancetre_direct(P, Q) ; fail ), !.

classes_de_points :-
    findall(P, pt(P, _, _, _, _, _), Ps0), sort(Ps0, Ps),
    findall(A-B, ( meme(A, B, prefixe_herite(Par)), meme_valide(A, B, Par, R),
                   ( R == ok -> true ; violer(identification_non_fondee(A, B, R)), fail ) ), Aretes),
    composantes(Ps, Aretes, Comps),
    forall(member(Comp, Comps), ( Comp = [Rep|_], forall(member(P, Comp), assertz(rep(P, Rep))) )).

% INV-Δ7, sur tous les faits meme_point/3 (fondés ou non) : aucune classe ne réunit deux points d'une notation et d'une langue
controler_inv_delta7 :-
    findall(A-B, meme(A, B, _), Aretes),
    findall(X, ( member(X-_, Aretes) ; member(_-X, Aretes) ), S0), sort(S0, Sommets),
    composantes(Sommets, Aretes, Comps),
    forall(( member(Comp, Comps),
             findall((N-L)-P, ( member(P, Comp), P = p(N, L, _) ), K0), msort(K0, K1),
             group_pairs_by_key(K1, G), member((N-L)-Ms, G), Ms = [_, _|_] ),
           violer(inv_delta7(N, L, Ms))).

composantes(Sommets, Aretes, Comps) :-
    findall(B-A, member(A-B, Aretes), Inv), append(Aretes, Inv, Sym),
    vertices_edges_to_ugraph(Sommets, Sym, G),
    list_to_assoc(G, GA),
    comps_(Sommets, GA, [], Comps).
comps_([], _, _, []).
comps_([S|Ss], G, Vus, Comps) :-
    (   ord_memberchk(S, Vus) -> comps_(Ss, G, Vus, Comps)
    ;   parcours([S], G, [S], C), ord_union(Vus, C, Vus1), Comps = [C|Cs], comps_(Ss, G, Vus1, Cs)
    ).
parcours([], _, V, V).
parcours([X|F], G, V0, V) :-
    get_assoc(X, G, Ns), ord_subtract(Ns, V0, N), ord_union(V0, N, V1), append(N, F, F1),
    parcours(F1, G, V1, V).

classe(P, C) :- ( rep(P, C0) -> C = C0 ; C = P ).

% --- les domaines initiaux (D2) : recalculés par K et les clôtures DÉCLARÉES, jamais lus de la ressource -----------------

clos(L, C, W) :- config_cloture(L, C, _), sens_k(L, C, W, S), S \== [].
inventaire(P, Vs) :- pt(P, _, L, _, C, W), sens_k(L, C, W, Vs).
domaine_recalcule(P, D, Inv) :-
    pt(P, _, L, _, C, W), sens_k(L, C, W, S),
    ( clos(L, C, W) -> config_cloture(L, C, F), D = S, Inv = clos(F) ; ord_union(S, [bot], D), Inv = ouvert ), !.

controler_domaines_initiaux :-
    forall(pt(P, _, _, _, _, _),
           (   \+ di(P, _, _) -> violer(point_sans_domaine_initial(P))
           ;   di(P, V, I), domaine_recalcule(P, V1, I1),
               ( msort(V, V1) -> true ; violer(domaine_initial_different(P, attendu(V1), trouve(V))) ),
               ( I =@= I1 -> true ; I = clos(_), I1 == ouvert -> violer(inventaire_non_declare_clos(P))
               ; violer(cloture_differente(P, I, I1)) )
           )),
    forall(( pt(P, _, _, _, _, _), \+ dm(P, _, _) ), violer(point_sans_domaine(P))),
    forall(( di(P, _, _), \+ pt(P, _, _, _, _, _) ), violer(domaine_initial_sans_point(P))),
    forall(( dm(P, _, _), \+ pt(P, _, _, _, _, _) ), violer(domaine_sans_point(P))).

% --- les prémisses (§ 6.3 : existent dans les versions nommées, avec le fondement écrit) ----------------------------

premisse_ok(Pr, R) :-
    (   memo_premisse(Pr, R0) -> R = R0
    ;   % un contrôle qui échouerait sans conclure ne vaut pas acceptation
        ( premisse_(Pr, R1) -> R0 = R1 ; R0 = controle_sans_conclusion(Pr) ),
        assertz(memo_premisse(Pr, R0)), R = R0
    ).

premisse_(Pr, R) :-
    (   findall(F, prem(Pr, F), [F]) -> premisse_fait(Pr, F, R)
    ;   prem(Pr, _) -> R = premisse_a_plusieurs_fondements(Pr)
    ;   R = premisse_inconnue(Pr)
    ).

fondement_ok(F, G, Pr, R) :- ( F =@= G -> R = ok ; R = fondement_different(Pr, F) ).

premisse_fait(sens(L, C, W, S), F, R) :- !,
    Pr = sens(L, C, W, S),
    (   sens_k(L, C, W, Ss), ord_memberchk(S, Ss)
    ->  fondement_sens(L, G), fondement_ok(F, G, Pr, R)
    ;   R = premisse_fausse(Pr)
    ).
% les liens cités par C-trad (§ 4.7) : sens(Langue, Mot, Synset), avec le statut que donne l'attestation
premisse_fait(sens(L, W, S), F, R) :- !,
    Pr = sens(L, W, S),
    (   memberchk(L, [en, fr]), integer(S), S // 100000000 >= 1, prefixe_cat(C, P), P =:= S // 100000000,
        sens_k(L, C, W, Ss), ord_memberchk(S, Ss)
    ->  fondement_lien(L, C, W, S, G),
        (   F =@= G -> R = ok
        ;   F = atteste(_, _) -> R = lien_presente_comme_atteste(Pr)
        ;   R = fondement_different(Pr, F)
        )
    ;   R = premisse_fausse(Pr)
    ).
premisse_fait(inclus(A, B), F, R) :- !,
    (   wordnet:hyp(A, B) -> fondement_ok(F, attestee(prov(wordnet30, hyp)), inclus(A, B), R)
    ;   wordnet:ins(A, B)
    ->  fondement_ok(F, postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins)), inclus(A, B), R)
    ;   R = premisse_fausse(inclus(A, B))
    ).
premisse_fait(lexfile(S, Lf), F, R) :- !,
    (   wordnet:lexfile(S, Lf) -> fondement_ok(F, attestee(prov(wordnet30, lexfile)), lexfile(S, Lf), R)
    ;   R = premisse_fausse(lexfile(S, Lf))
    ).
% § 4.7 : la liste d'axiomes est vide : aucune paire ne fonde quoi que ce soit
premisse_fait(paire_disjointe(A, B), _, R) :- !,
    ordonner(A, B, A1, B1),
    ( paire_table(A1, B1, _) -> R = paire_non_axiome(A, B) ; R = paire_non_declaree(A, B) ).
premisse_fait(non_vacuite, F, R) :- !,
    version_table_lue(V),
    fondement_ok(F, postulat('sortes:non_vacuite_des_concepts', prov(table_sortes, V)), non_vacuite, R).
premisse_fait(exhaustif(sens(L, C, W)), F, R) :- !,
    Pr = exhaustif(sens(L, C, W)),
    (   config_cloture(L, C, G), clos(L, C, W) -> fondement_ok(F, G, Pr, R)
    ;   R = inventaire_non_declare_clos(Pr)
    ).
premisse_fait(prefixe_herite(N, P), F, R) :- !,
    Pr = prefixe_herite(N, P),
    findall(L, ( meme(P1, _, prefixe_herite(P)), pt(P1, N, L, _, _, _) ), Ls0), sort(Ls0, Ls),
    (   Ls == [] -> R = identification_absente(Pr)
    ;   member(L, Ls), defaut_prefixe(N, P, L, D) -> R = prefixe_non_fonde(Pr, D)
    ;   config_fondement(p_pref, G), fondement_ok(F, G, Pr, R)
    ).
premisse_fait(appariement(N, A, B), F, R) :- !,
    Pr = appariement(N, A, B),
    (   \+ app(N, A, B, _) -> R = appariement_non_enregistre(Pr)
    ;   app(N, A, B, vitale(Ar)), defaut_appariement(N, A, B, Ar, D) -> R = D
    ;   config_fondement(p_trad, G), fondement_ok(F, G, Pr, R)
    ).
premisse_fait(classement(N, Y, X, libelle(L, T)), F, R) :- !,
    Pr = classement(N, Y, X, libelle(L, T)),
    (   defaut_classement(N, Y, X, L, T, D) -> R = D
    ;   config_fondement(p_cls, G), fondement_ok(F, G, Pr, R)
    ).
premisse_fait(Pr, _, premisse_de_forme_inconnue(Pr)).

fondement_sens(en, attestee(prov(wordnet30, synset))).
fondement_sens(fr, hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))).

% le statut d'un lien cité (§ 6.2) : K pour l'anglais ; l'accord pour le français validé ; sinon une hypothèse
fondement_lien(en, _, _, _, attestee(prov(wordnet30, synset))).
fondement_lien(fr, _, W, S, G) :-
    (   concept_attestation(S, C), cle_attestation(W, Cle), attestee_par(fr-Cle-C, Temoins), regle_attestation(Regle)
    ->  G = atteste(Regle, Temoins)
    ;   G = hypothese(lien_non_atteste, prov(wolf, omw_1_4), [])
    ).
concept_attestation(S, C) :-
    P is S // 100000000, prefixe_tag(P, T), O is S mod 100000000,
    format(atom(C), "wn30:~|~`0t~d~8+-~w", [O, T]).
prefixe_tag(1, n). prefixe_tag(2, v). prefixe_tag(3, a). prefixe_tag(4, r).
% la clé de recherche de K (SPECIFICATION_K, § 4), réécrite ici : NFC, pliage de casse complet, NFC
cle_attestation(W, K) :- unicode_nfc(W, N1), unicode_map(N1, K, [casefold, compose, stable]).

% --- l'appariement : le graphe A_N de tous les mots pleins (§§ 4.2 et 4.7) et l'arête vitale ----------------------------
% deux graphes : celui des seuls points, et, pour chaque couple de libellés (un anglais, un français), le graphe complet, dont
% les sommets sont reconstruits depuis l'analyse : chaque mot plein d'une partie ou d'une parenthèse est un sommet, sauf s'il
% est couvert par un point qui a un sens. Un sommet porte l'union des sens de sa forme, de son lemme et, s'il est un point, du
% mot retenu pour lui : le mot écrit par la ressource ne retire jamais rien à l'analyse. Un composé (liste d'ancres, ou clé)
% sans aucun sens n'est pas un sommet et ne couvre rien : ses jetons restent. Arête entre un sommet anglais et un sommet
% français qui ont un sens commun dans K (le synset porte sa catégorie). Une clé (cle(K)) qui a un sens est une seule
% occurrence (D1). L'arête (u, v) est vitale si la retirer fait baisser la taille du couplage maximum ; elle doit l'être dans
% tous ces graphes. L'arête d'un appariement demande de plus un sens commun aux mots retenus des deux points (les liens
% qu'elle cite) : une arête qui n'existe que par la forme ou le lemme compte comme concurrente, mais n'apparie pas (choix
% le plus prudent ; la spécification ne le dit pas).

defaut_appariement(N, A, B, Declarees, R) :-
    (   \+ pt(A, N, en, _, _, _) -> R = appariement_hors_notation(A)
    ;   \+ pt(B, N, fr, _, _, _) -> R = appariement_hors_notation(B)
    ;   ( anomalie_point(A, _) ; anomalie_point(B, _) ) -> R = arete_sur_un_point_non_conforme(N, A, B)
    ;   \+ arete_points(A, B) -> R = arete_sans_sens_commun(N, A, B)
    ;   graphe(points, N, GP), msort(Declarees, D1), D1 \== GP -> R = graphe_different(N)
    ;   graphe(points, N, GP2), \+ vitale(GP2, A-B) -> R = arete_non_vitale(N, A, B)
    ;   non_vitale_dans_un_libelle(N, A-B) -> R = arete_non_vitale_avec_tous_les_mots(N, A, B)
    ;   fail
    ).
arete_points(A, B) :- inventaire(A, SA), inventaire(B, SB), ord_intersect(SA, SB).

non_vitale_dans_un_libelle(N, Arete) :-
    variantes(N, en, Ve), variantes(N, fr, Vf),
    nth1(I, Ve, _), nth1(J, Vf, _),
    graphe(complet(I-J), N, G), \+ vitale(G, Arete), !.

graphe(Mode, N, G) :-
    (   memo_graphe(Mode, N, G0) -> G = G0
    ;   findall(S, sommet(Mode, N, en, S), En), findall(S, sommet(Mode, N, fr, S), Fr),
        findall(A-B, ( member(s(A, SA), En), member(s(B, SB), Fr), ord_intersect(SA, SB) ), G1), sort(G1, G),
        assertz(memo_graphe(Mode, N, G))
    ).

sommet(points, N, L, s(P, S)) :-
    point_valide(P, N, L, A, C, W), variantes(N, L, Vs),
    findall(Js, ( member(V, Vs), suite_du_point(N, L, V, A, W, Js) ), Suites),
    sens_du_point(L, C, W, points, Suites, S), S \== [].
sommet(complet(I-J), N, L, Sommet) :-
    ( L == en -> Rang = I ; Rang = J ),
    variantes(N, L, Vs), nth1(Rang, Vs, Variante),
    sommets_de_points(N, L, Variante, Points),
    (   member(P-S-_, Points), Sommet = s(P, S)
    ;   findall(O, ( member(_-_-Os, Points), member(O, Os) ), C0), sort(C0, Couverts),
        findall(Occ-T, ( jeton_de_variante(N, L, Variante, T), T = t(_, _, _, _, _, Occ) ), J0), sort(J0, Jetons),
        member(Occ-T, Jetons),
        T = t(_, Lm, Pos, _, _, _), contenu(Pos, Cats), mot_plein(Lm), \+ ord_memberchk(Occ, Couverts),
        sens_de_la_suite(L, Cats, [T], S), S \== [],
        Sommet = s(tok(L, Occ), S)
    ).

% les points qui sont des sommets dans un libellé (leur occurrence y est, et ils ont un sens), avec les jetons qu'ils couvrent
sommets_de_points(N, L, Variante, Points) :-
    findall(P-S-Occs,
            ( point_valide(P, N, L, A, C, W),
              findall(Js, suite_du_point(N, L, Variante, A, W, Js), Suites), Suites \== [],
              sens_du_point(L, C, W, complet, Suites, S), S \== [],
              findall(O, ( member(Js1, Suites), member(t(_, _, _, _, _, O), Js1) ), O0), sort(O0, Occs) ),
            Points).

% les suites de jetons d'un point dans un libellé : ses ancres ; pour une clé, chaque suite de jetons qui écrit son mot
suite_du_point(N, L, Variante, cle(_), W, Js) :- !,
    suite_de_cle(N, L, Variante, Js), mot_conforme(L, n, Js, W).
suite_du_point(N, L, Variante, A, _, Js) :-
    anc_liste(A, As), maplist(jeton_de_l_ancre(N, L, Variante), As, Js).
jeton_de_l_ancre(N, L, Variante, A, T) :-
    ancre_occ(A, Occ), T = t(_, _, _, _, _, Occ), jeton_de_variante(N, L, Variante, T), !.
jeton_de_variante(N, L, Variante, t(F, Lm, Pos, D, E, t(R, K, S, I))) :-
    phrases_de_variante(N, L, Variante, R, K, Phs), nth1(S, Phs, phrase(Ms)),
    member(mot(I, F, Lm, Pos, _, _, _, D, E), Ms).

% les sens d'un point : le mot retenu (dans la catégorie du point), et la forme et le lemme de chacune de ses suites. Dans le
% graphe complet, un jeton seul garde aussi les catégories de son étiquette : le point ne lui retire aucun sens
sens_du_point(L, C, W, Mode, Suites, Sens) :-
    sens_des_mots(L, [C], [W], SW),
    findall(S, ( member(Js, Suites), categories_de_la_suite(Mode, C, Js, Cats), sens_de_la_suite(L, Cats, Js, S) ), Ss),
    ord_union([SW|Ss], Sens).
categories_de_la_suite(complet, C, [t(_, _, Pos, _, _, _)], Cats) :- contenu(Pos, Cs), !, sort([C|Cs], Cats).
categories_de_la_suite(_, C, _, [C]).
sens_de_la_suite(L, Cats, Js, Sens) :-
    ecrire_suite(Js, Forme, Lemme), sens_des_mots(L, Cats, [Forme, Lemme], Sens).
sens_des_mots(L, Cats, Mots, Sens) :-
    findall(X, ( member(M, Mots), member(C, Cats), sens_k(L, C, M, Ss), member(X, Ss) ), X0),
    sort(X0, Sens).
% la forme et le lemme d'une suite : les jetons collés dans le texte le restent, les autres sont séparés par une espace
% (graphies/2 essaie aussi le trait d'union)
ecrire_suite([t(F, Lm, _, _, E, O)|Ts], Forme, Lemme) :- ecrire_suite_(Ts, E, O, F, Lm, Forme, Lemme).
ecrire_suite_([], _, _, F, Lm, F, Lm).
ecrire_suite_([t(F, Lm, _, D, E, O)|Ts], E0, O0, F0, Lm0, Forme, Lemme) :-
    O0 = t(R, K, S, I0), ( O = t(R, K, S, I), I =:= I0 + 1, D == E0 -> Sep = '' ; Sep = ' ' ),
    atomic_list_concat([F0, F], Sep, F1), atomic_list_concat([Lm0, Lm], Sep, Lm1),
    ecrire_suite_(Ts, E, O, F1, Lm1, Forme, Lemme).
contenu('NOUN', [n]). contenu('PROPN', [n]). contenu('VERB', [v, a]). contenu('ADJ', [a]). contenu('NUM', [n, a]).
% § 4.7 : catégories NOUN, PROPN, VERB, ADJ, NUM (contenu/2), hors « other » et « autre »
mot_plein(Lm) :- downcase_atom(Lm, W), \+ memberchk(W, [other, others, autre, autres]).

% aucun jeton n'est compté deux fois : deux points qui sont des sommets d'un libellé ne se partagent aucun jeton
controler_jetons_partages :-
    notations_des_points(NLs),
    forall(( member(N-L, NLs), variantes(N, L, Vs), member(Variante, Vs),
             sommets_de_points(N, L, Variante, Points),
             select(P-_-O1, Points, Autres), member(Q-_-O2, Autres), P @< Q, ord_intersect(O1, O2) ),
           violer(jeton_dans_deux_points(N, L, P, Q))).
% les mots d'une phrase (sans ponctuation), après ses deux-points ; sans deux-points nulle part dans le libellé, toute phrase
candidats_de_cle(N, L, Variante, Cands) :-
    ( libelle_a_deux_points(N, L) -> Exige = oui ; Exige = non ),
    phrases_de_variante(N, L, Variante, R, K, Phs), nth1(S, Phs, phrase(Ms)),
    (   Exige == oui -> member(mot(J0, ':', _, _, _, _, _, _, _), Ms) ; J0 = 0 ),
    findall(t(F, Lm, Pos, D, E, t(R, K, S, I)),
            ( member(mot(I, F, Lm, Pos, _, _, _, D, E), Ms), I > J0, Pos \== 'PUNCT' ), Cands).
libelle_a_deux_points(N, L) :- iconclass:libelle(N, L, T), sub_atom(T, _, _, _, ':'), !.

vitale(G, U-V) :-
    memberchk(U-V, G),
    taille_couplage(G, K), selectchk(U-V, G, G1), !, taille_couplage(G1, K1), K1 < K.

taille_couplage(G, K) :-
    findall(U, member(U-_, G), Us0), sort(Us0, Us),
    foldl(augmenter(G), Us, [], M), length(M, K).
augmenter(G, U, M0, M) :- ( chemin_augmentant(G, U, M0, [], _, M1) -> M = M1 ; M = M0 ).
% chemin augmentant depuis U ; M : liste V-U
chemin_augmentant(G, U, M0, Vus0, Vus, M) :-
    findall(V, member(U-V, G), Vs),
    essayer(Vs, G, U, M0, Vus0, Vus, M).
essayer([V|Vs], G, U, M0, Vus0, Vus, M) :-
    (   memberchk(V, Vus0) -> essayer(Vs, G, U, M0, Vus0, Vus, M)
    ;   selectchk(V-U1, M0, M1)
    ->  (   chemin_augmentant(G, U1, M1, [V|Vus0], Vus, M2)
        ->  M = [V-U|M2]
        ;   essayer(Vs, G, U, M0, [V|Vus0], Vus, M)
        )
    ;   Vus = [V|Vus0], M = [V-U|M0]
    ).

% --- le classement « X : Y » (P_cls, § 4.3 et § 4.6) : il n'exclut plus rien ; il sert à contrôler les prémisses citées et
% les suspensions ----------------------------------------------------------------------------------------------------------

defaut_classement(N, Y, X, L, T, R) :-
    (   \+ pt(Y, N, L, _, n, _) -> R = classement_point_inconnu(Y)
    ;   \+ pt(X, N, L, _, n, _) -> R = classement_point_inconnu(X)
    ;   \+ iconclass:libelle(N, L, T) -> R = libelle_different(N, L)
    ;   \+ libelles_lus:type(N, classe) -> R = type_non_classe(N)
    ;   \+ forme_classement(N, L, T, _, _) -> R = forme_du_libelle(N, L)
    ;   coordination(N, L, W) -> R = coordination(N, L, W)
    ;   forme_classement(N, L, T, Coupe, _), pt(X, _, _, AX, _, _), \+ avant(N, L, AX, Coupe) -> R = tete_hors_du_classifieur(X)
    ;   forme_classement(N, L, T, Coupe, _), pt(Y, _, _, AY, _, _), \+ apres(N, L, AY, Coupe) -> R = cle_hors_du_classe(Y)
    ;   forme_classement(N, L, T, Coupe, _), modificateur(N, L, Coupe, M) -> R = classifieur_modifie(N, L, M)
    ;   suspension(L, N, V) -> R = axiome_suspendu(N, L, V)
    ;   fail
    ).

% la forme « X : Y » (ou « X (with / avec NAME) ») d'un libellé en UNE partie ; Coupe : la position, dans le texte de la partie,
% qui sépare le classifieur (avant) de la clé (après)
forme_classement(N, L, T, Coupe, Genre) :-
    findall(Ms-Txt, libelles_lus:partie(N, L, _, _, Txt, _, [phrase(Ms)]), [Ms-Txt]),
    findall(1, libelles_lus:partie(N, L, _, _, _, _, _), [_]),
    (   findall(D, member(mot(_, ':', _, _, _, _, _, D, _), Ms), [Coupe]) -> Genre = deux_points,
        sub_atom(T, _, _, _, ':')
    ;   \+ sub_atom(T, _, _, _, ':'), ( L == en -> M = ' (with ' ; M = ' (avec ' ), sub_atom(T, _, _, _, M),
        cle_de_la_notation(N, _) -> atom_length(Txt, Len), Coupe is Len + 1, Genre = avec
    ).

coordination(N, L, W) :-
    phrases(N, L, _, 0, Phs), member(phrase(Ms), Phs), member(mot(_, F, _, _, _, _, _, _, _), Ms),
    downcase_atom(F, W), memberchk(W, [and, et]), !.

avant(N, L, A, Coupe) :- A \= cle(_), anc_liste(A, As), forall(member(X, As), ( token_de(N, L, X, t(_, _, _, _, F, _)), F =< Coupe )).
apres(N, _, cle(K), _) :- !, cle_de_la_notation(N, K).
apres(N, L, A, Coupe) :- anc_liste(A, As), forall(member(X, As), ( token_de(N, L, X, t(_, _, _, D, _, _)), D >= Coupe )).

% un mot de contenu du classifieur qu'aucune tête ne couvre (« other », « autre » sont grammaticaux) : Q-D, strict
modificateur(N, L, Coupe, M) :-
    libelles_lus:partie(N, L, _, _, _, _, [phrase(Ms)|_]),
    member(mot(J, F, _, Pos, _, _, _, _, E), Ms), E =< Coupe, memberchk(Pos, ['NOUN', 'PROPN', 'ADJ', 'VERB', 'NUM']),
    downcase_atom(F, M), \+ memberchk(M, [other, others, autre, autres]),
    atomic_list_concat([p, 1, J], '_', A),
    \+ ( tete_point(N, L, Coupe, P), pt(P, _, _, Anc, _, _), anc_liste(Anc, As), memberchk(A, As) ), !.

% une tête du classifieur : un point nominal avant la coupe, dont l'occurrence est la racine de la partie, ou coordonnée
% ou apposée à elle
tete_point(N, L, Coupe, P) :-
    pt(P, N, L, A, n, _), A \= cle(_), avant(N, L, A, Coupe),
    anc_liste(A, As), member(X, As), ancre_occ(X, t(1, 0, _, J)),
    libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_]), tete_syntaxique(Ms, J, 10), !.
tete_syntaxique(Ms, J, K) :-
    K > 0, member(mot(J, _, _, _, _, H, Rel, _, _), Ms), !,
    ( H =:= 0 -> true ; memberchk(Rel, [conj, appos, list, parataxis]), K1 is K - 1, tete_syntaxique(Ms, H, K1) ).

% --- la suspension d'un axiome par changement d'état (§§ 4.6 et 4.7) ----------------------------------------------------------
% un verbe (étiqueté VERB) du libellé de N ou d'un ancêtre, dans la langue, ou de ses parenthèses, dont un sens (K) est classé
% verb.change dans WordNet ; une suspension vaut aussi pour les points identifiés par C-trad, dans l'autre langue

verbe_du_libelle(M, L, W) :-
    phrases_de(M, L, _, _, Phs), member(phrase(Ms), Phs), member(mot(_, _, Lm, 'VERB', _, _, _, _, _), Ms),
    downcase_atom(Lm, W).
suspension(L, N, Verbe) :-
    lignee(N, Ns), member(M, Ns), verbe_du_libelle(M, L, Verbe), sens_de_changement(L, Verbe, _), !.
sens_de_changement(L, Verbe, S) :- sens_k(L, v, Verbe, Ss), member(S, Ss), wordnet:lexfile(S, 'verb.change').
% N et tous ses ancêtres (une notation peut avoir plusieurs parents)
lignee(N, Ns) :- lignee_([N], [N], Ns).
lignee_([], V, V).
lignee_([X|F], V0, V) :-
    findall(P, iconclass:enfant(P, X, _), Ps0), sort(Ps0, Ps), ord_subtract(Ps, V0, Nv), ord_union(V0, Nv, V1),
    append(Nv, F, F1), lignee_(F1, V1, V).

% les suspensions consignées (§ 4.6 : « consignée dans la ressource ») sont fondées : point, contrainte, verbes
controler_suspensions :-
    % « un fait par point de la contrainte » (§ 6.2) : chaque point nommé par une suspension a la sienne, en retour
    forall(( susp(P, cls(Q), _), cibles(Q, Qs), member(X, Qs), \+ ( susp(X, cls(Q2), _), cibles(Q2, Q2s), memberchk(P, Q2s) ) ),
           violer(suspension_partielle(P, X))),
    forall(susp(P, C, Vs),
           (   defaut_suspension(P, C, Vs, D) -> violer(suspension_non_fondee(P, D)) ; true )).
defaut_suspension(P, C, Vs, D) :-
    (   \+ pt(P, _, _, _, _, _) -> D = point_inconnu
    ;   C \= cls(_) -> D = contrainte_inattendue(C)
    ;   C = cls(Q), cibles(Q, Qs), member(X, Qs), \+ pt(X, _, _, _, _, _) -> D = point_inconnu_de_la_contrainte(X)
    ;   Vs == [] -> D = sans_verbe
    ;   pt(P, N, L, _, _, _), C = cls(Q), cibles(Q, Qs), member(V, Vs), \+ verbe_fonde(N, L, [P|Qs], V) -> D = verbe_non_fonde(V)
    ;   fail
    ).
cibles(Q, Qs) :- ( is_list(Q) -> Qs = Q ; Qs = [Q] ).
% dans la langue du point : la lignée de sa notation ; dans l'autre : par référent, la lignée d'un point identifié par C-trad
% à l'un des points de la contrainte
verbe_fonde(N, L, Ps, verbe_de_changement(M, L2, W, S)) :-
    (   L2 == L
    ->  verbe_de_la_lignee(N, L, verbe_de_changement(M, L, W, S))
    ;   member(X, Ps), partenaire(X, Y), pt(Y, NY, L2, _, _, _),
        verbe_de_la_lignee(NY, L2, verbe_de_changement(M, L2, W, S))
    ), !.
partenaire(X, Y) :-
    classe(X, CX),
    ( app_valide(A, Y), classe(A, CX) ; app_valide(Y, B), classe(B, CX) ).
verbe_de_la_lignee(N, L, verbe_de_changement(M, L, W, S)) :-
    lignee(N, Ns), memberchk(M, Ns),
    verbe_du_libelle(M, L, W), sens_de_changement(L, W, S), !.

% --- les contraintes déclarées par la ressource et légitimes : les seules identités des deux langues (§ 4.7) ---------------

contraintes_declarees :-
    findall(A-B, ( app(N, A, B, vitale(Ar)),
                   ( defaut_appariement(N, A, B, Ar, D) -> violer(appariement_refuse(D)), fail ; true ) ), Is),
    forall(member(A-B, Is), ( assertz(app_valide(A, B)), classe(A, CA), classe(B, CB), ajouter_contrainte(id, [CA, CB], id(CA, CB)) )).

ajouter_contrainte(G, Vs, C) :- ( contrainte(G, Vs, C) -> true ; assertz(contrainte(G, Vs, C)) ).

% --- le point fixe (§ 3.6 ; D4) : par composante, révision jusqu'à stabilité --------------------------------------------
% la sémantique : une identité admet (s, s), (s, bot) si s hors de l'inventaire de l'autre, (bot, bot)

ok_id(P, Q, S, T) :-
    (   S == bot, T == bot -> true
    ;   S == bot -> inventaire(P, I), \+ ord_memberchk(T, I)
    ;   T == bot -> inventaire(Q, I), \+ ord_memberchk(S, I)
    ;   S == T
    ).

reviser(id(A, B), D0, D) :-
    get_assoc(A, D0, DA), get_assoc(B, D0, DB),
    transferer(A, B, DA, DB, DA1),
    put_assoc(A, D0, DA1, D1),
    transferer(B, A, DB, DA1, DB1),
    put_assoc(B, D1, DB1, D).
% le domaine de P sous l'identité avec Q (§ 4.2) : consistance d'arc ; si Q n'a plus de bot (théorème T2), le bot de P n'a
% plus d'instance que les concepts de Q hors de l'inventaire de P, qui sont alors écrits
transferer(P, Q, DP, DQ, D) :-
    (   memberchk(bot, DQ)
    ->  include(soutenu_par(P, Q, DQ), DP, D)
    ;   exclude(==(bot), DP, CP), include(dans(DQ), CP, Communs),
        (   memberchk(bot, DP) -> inventaire(P, VP), ord_subtract(DQ, VP, Neufs) ; Neufs = [] ),
        ord_union(Communs, Neufs, D)
    ).
soutenu_par(P, Q, DQ, S) :- member(T, DQ), ok_id(P, Q, S, T), !.
dans(L, X) :- memberchk(X, L).

fixer(Cs, D0, D) :-
    foldl(reviser, Cs, D0, D1),
    ( D1 == D0 -> D = D0 ; assoc_to_list(D1, L1), assoc_to_list(D0, L0), L1 == L0 -> D = D1 ; fixer(Cs, D1, D) ).

% le domaine initial d'une classe (le même mot pour tous ses points)
domaine_classe(C, D) :- domaine_recalcule(C, D, _).

composantes_contraintes(Classes, Contraintes, Comps) :-
    findall(A-B, ( member(id(A, B), Contraintes) ), Aretes),
    composantes(Classes, Aretes, Cs),
    index_contraintes(Contraintes, Idx),
    maplist(contraintes_de_la_composante(Idx), Cs, Comps).
contraintes_de_la_composante(Idx, Vars, comp(Vars, Cts)) :-
    findall(Ct, ( member(V, Vars), get_assoc(V, Idx, L), member(Ct, L) ), Cts0), sort(Cts0, Cts).
index_contraintes(Cs, Idx) :-
    findall(V-id(V, W), member(id(V, W), Cs), Ps0), msort(Ps0, Ps1), group_pairs_by_key(Ps1, G),
    list_to_assoc(G, Idx).

% Dstar : assoc classe -> domaine après point fixe de sa composante ; composante vidée si un domaine l'est (§ 4.6)
point_fixe_global(Dstar-Infos) :-
    findall(C, ( rep(_, C) ), Cl0), sort(Cl0, Classes),
    findall(C, contrainte(_, _, C), Cts0), sort(Cts0, Cts),
    composantes_contraintes(Classes, Cts, Comps),
    empty_assoc(E),
    foldl(point_fixe_composante, Comps, E-[], Dstar-Infos).

point_fixe_composante(comp(Vars, Cts), D0-I0, D-[info(Vars, Cts, Vide)|I0]) :-
    maplist(paire_domaine, Vars, Ps),
    list_to_assoc(Ps, Di),
    fixer(Cts, Di, Df),
    ( ( member(V, Vars), get_assoc(V, Df, []) ) -> Vide = oui ; Vide = non ),
    foldl(reporter_domaine(Vide, Df), Vars, D0, D).
paire_domaine(V, V-Dom) :- domaine_classe(V, Dom).
reporter_domaine(oui, _, V, A0, A) :- put_assoc(V, A0, [], A).
reporter_domaine(non, Df, V, A0, A) :- get_assoc(V, Df, X), put_assoc(V, A0, X, A).

composante_de(Infos, Classe, info(Vars, Cts, Vide)) :- member(info(Vars, Cts, Vide), Infos), memberchk(Classe, Vars), !.

% --- le verdict d'une exclusion ------------------------------------------------------------------------------------------------

verdict_exclusion(P, V, C, Pr, Dstar, R) :-
    ( raison_de_refus(P, V, C, Pr, Dstar, Raison) -> R = refusee(Raison) ; R = acceptee ).

raison_de_refus(P, _, _, _, _, point_inconnu(P)) :- \+ pt(P, _, _, _, _, _), !.
raison_de_refus(P, V, _, _, _, valeur_hors_domaine_initial) :- \+ ( di(P, Vs, _), memberchk(V, Vs) ), !.
raison_de_refus(P, V, _, _, _, valeur_dans_le_domaine_restant) :- dm(P, R, _), memberchk(V, R), !.
raison_de_refus(P, _, _, _, _, point_non_conforme(D)) :- anomalie_point(P, D), !.
raison_de_refus(_, bot, C, _, _, bot_exclu_par_compatibilite) :- compatibilite_seule(C), !.
% § 4.7 : les sortes n'excluent rien
raison_de_refus(_, _, C, Pr, _, exclusion_par_les_sortes) :- par_les_sortes(C, Pr), !.
raison_de_refus(_, _, _, [], _, sans_premisse) :- !.
raison_de_refus(_, _, _, Pr, _, D) :- member(X, Pr), premisse_ok(X, D), D \== ok, !.
raison_de_refus(P, V, cat, _, _, categorie_compatible) :- !,
    pt(P, _, _, _, Cat, _), ( V == bot -> true ; prefixe_cat(Cat, Pre), V // 100000000 =:= Pre ).
raison_de_refus(P, _, C, _, Dstar, D) :- contrainte_inapplicable(C, P, Dstar, D), !.
raison_de_refus(P, V, _, _, Dstar-_, valeur_avec_support(V)) :-
    classe(P, CP), \+ ( get_assoc(CP, Dstar, D), \+ memberchk(V, D) ), !.
% § 4.7 : les liens dont dépend chaque arête citée
raison_de_refus(_, _, _, Pr, _, liens_non_cites(M)) :- liens_manquants(Pr, M), M \== [], !.
raison_de_refus(P, V, C, Pr, _, premisses_insuffisantes(C)) :- \+ exclue_par_les_citees(P, V, Pr), !.

compatibilite_seule(cls(_)).
compatibilite_seule(cat).
compatibilite_seule(ac(_, S)) :- \+ memberchk(sans_temoin, S), \+ memberchk(trad(_), S).

par_les_sortes(cls(_), _) :- !.
par_les_sortes(ac(_, S), _) :- member(cls(_), S), !.
par_les_sortes(_, Pr) :- member(paire_disjointe(_, _), Pr), !.

% chaque appariement cité cite les liens sens(L, Mot, Synset) des deux côtés, pour tous les synsets communs
liens_manquants(Pr, Manquants) :-
    findall(sens(L, W, S),
            ( member(appariement(_, A, B), Pr), pt(A, _, en, _, _, WA), pt(B, _, fr, _, _, WB),
              inventaire(A, SA), inventaire(B, SB), ord_intersection(SA, SB, Com), member(S, Com),
              member(L-W, [en-WA, fr-WB]), \+ memberchk(sens(L, W, S), Pr) ),
            M0),
    sort(M0, Manquants).

% la contrainte nommée par l'exclusion doit correspondre à une contrainte déclarée légitime qui porte sur la classe
contrainte_inapplicable(trad(Q), P, _, D) :- !,
    classe(P, CP), classe(Q, CQ),
    \+ ( contrainte(id, _, id(CP, CQ)) ; contrainte(id, _, id(CQ, CP)) ),
    D = pas_d_appariement(P, Q).
contrainte_inapplicable(ac(comp(C), Supports), P, _-Infos, D) :- !,
    classe(P, CP),
    (   \+ composante_de(Infos, CP, _) -> D = composante_inconnue
    ;   composante_de(Infos, CP, info(Vars, Cts, Vide)),
        (   classe(C, CC), \+ memberchk(CC, Vars) -> D = composante_differente(C)
        ;   member(S, Supports), \+ support_fonde(S, Vars, Cts, Vide) -> D = support_inapplicable(S)
        ;   fail
        )
    ).
contrainte_inapplicable(C, _, _, contrainte_de_forme_inconnue(C)).

support_fonde(sans_temoin, _, _, oui).
support_fonde(trad(Q), _, Cts, _) :- classe(Q, CQ), ( memberchk(id(CQ, _), Cts) ; memberchk(id(_, CQ), Cts) ), !.

% --- la suffisance : les seules prémisses citées doivent retirer la valeur (le certificat du § 5.3) -----------------------

exclue_par_les_citees(P, V, Pr) :-
    sort(Pr, Cle),
    (   memo_restreint(Cle, W) -> true ; monde_restreint(Cle, W), assertz(memo_restreint(Cle, W)) ),
    W = w(Rep, D),
    classe_r(Rep, P, CP),
    ( get_assoc(CP, D, X) -> \+ memberchk(V, X) ; domaine_restreint(Cle, CP, X), \+ memberchk(V, X) ).

classe_r(Rep, P, C) :- ( get_assoc(P, Rep, C0) -> C = C0 ; C = P ).

monde_restreint(Pr, w(Rep, D)) :-
    % identifications : seuls les préfixes hérités cités
    findall(N, member(prefixe_herite(N, _), Pr), Ns0), sort(Ns0, Ns),
    findall(A-B, ( meme(A, B, prefixe_herite(Par)), pt(A, N, _, _, _, _), memberchk(N, Ns),
                   memberchk(prefixe_herite(N, Par), Pr) ), Aretes),
    findall(X, ( member(X-_, Aretes) ; member(_-X, Aretes) ), S0), sort(S0, Sommets),
    composantes(Sommets, Aretes, Cps),
    findall(M-R, ( member([R|Ms], Cps), member(M, [R|Ms]) ), Ps0), sort(Ps0, Ps), list_to_assoc(Ps, Rep),
    % contraintes citées : les seuls appariements
    findall(id(CA, CB), ( member(appariement(_, A, B), Pr), classe_r(Rep, A, CA), classe_r(Rep, B, CB) ), Cts0),
    sort(Cts0, Cts),
    findall(C, ( member(id(X1, X2), Cts), member(C, [X1, X2]) ), Va0), sort(Va0, Vars),
    maplist(paire_restreinte(Pr), Vars, DPs), list_to_assoc(DPs, D0),
    fixer(Cts, D0, D1),
    % une composante vidée : toute la composante (§ 4.6)
    composantes_contraintes(Vars, Cts, Comps),
    foldl(vider_composante(D1), Comps, D1, D).
paire_restreinte(Pr, C, C-Dom) :- domaine_restreint(Pr, C, Dom).
vider_composante(D1, comp(Vs, _), A0, A) :-
    (   member(V0, Vs), get_assoc(V0, D1, []) -> foldl(vider_variable, Vs, A0, A) ; A = A0 ).
vider_variable(V, A0, A) :- put_assoc(V, A0, [], A).

domaine_restreint(Pr, C, D) :-
    pt(C, _, L, _, Cat, W), sens_k(L, Cat, W, S),
    ( memberchk(exhaustif(sens(L, Cat, W)), Pr) -> D = S ; ord_union(S, [bot], D) ), !.

% =====================================================================================================================
% Les invariants (§ 7.1)
% =====================================================================================================================

controler_inv_delta2 :-
    forall(( di(P, I, _), dm(P, R, _) ),
           ( msort(I, IS), msort(R, RS),
             ord_subtract(IS, RS, Retirees),
             findall(V, ex(_, P, V, _, _), Es0), sort(Es0, Es),
             ord_subtract(Retirees, Es, SansCit), ord_subtract(Es, Retirees, Exclues_presentes),
             ( SansCit == [] -> true ; violer(inv_delta2_retrait_sans_exclusion(P, SansCit)) ),
             ( Exclues_presentes == [] -> true ; violer(inv_delta2_valeur_exclue_presente(P, Exclues_presentes)) ) )),
    forall(( ex(_, P, _, _, _), \+ pt(P, _, _, _, _, _) ), violer(exclusion_sans_point(P))),
    % les points identifiés ont le même domaine restant
    forall(( rep(P, C), P \== C, dm(P, R1, _), dm(C, R2, _), msort(R1, S1), msort(R2, S2), S1 \== S2 ),
           violer(domaines_differents_de_points_identifies(P, C))).

% le domaine restant contre le point fixe : toute valeur soutenue y est (une valeur écrite par le transfert n'est pas
% dans le domaine initial : sans elle au restant, elle serait retirée sans exclusion) ; aucune valeur hors du domaine
% initial n'y figure sans support
controler_restants(Dstar-_) :-
    forall(( pt(P, _, _, _, _, _), dm(P, R, _), di(P, I, _), classe(P, C), get_assoc(C, Dstar, D) ),
           ( msort(R, RS), msort(I, IS),
             ord_subtract(D, RS, Manquantes), ord_subtract(Manquantes, IS, Transferees),
             ( Transferees == [] -> true ; violer(valeur_transferee_absente_du_restant(P, Transferees)) ),
             ord_subtract(RS, IS, Extra), ord_subtract(Extra, D, SansSupport),
             ( SansSupport == [] -> true ; violer(restant_hors_initial_sans_support(P, SansSupport)) ) )).

controler_etats :-
    forall(( dm(P, R, E), di(P, I, _) ),
           ( etat_attendu(R, I, E1), ( E1 == E -> true ; violer(etat_different(P, E, attendu(E1))) ) )).
% ordre : vide, fixe, inchangé, ouvert (§ 4.6)
etat_attendu(R, I, E) :-
    (   R == [] -> E = vide
    ;   R = [X], X \== bot -> E = fixe
    ;   msort(R, S), msort(I, S) -> E = inchange
    ;   E = ouvert
    ).

controler_bot(Verdicts) :-
    forall(( member(verdict(P, bot, C, _), Verdicts), compatibilite_seule(C) ), violer(inv_delta4_bot(P, C))).

% INV-Δ3 : un domaine non vide a une valeur dans un témoin, qui satisfait toutes les contraintes légitimes
controler_temoins :-
    findall(P-V, ( tem(_, A), member(P-V, A) ), Aff0), sort(Aff0, Aff1),
    group_pairs_by_key(Aff1, G),
    forall(member(P-Vs, G), ( Vs = [_] -> true ; violer(temoin_contradictoire(P, Vs)) )),
    forall(member(P-_, Aff1), ( pt(P, _, _, _, _, _) -> true ; violer(temoin_sur_un_point_inconnu(P)) )),
    findall(P-V, member(P-[V|_], G), Aff), list_to_assoc(Aff, AA),
    forall(( dm(P, R, E), E \== vide, R \== [] ),
           (   get_assoc(P, AA, V)
           ->  ( memberchk(V, R) -> true ; violer(temoin_hors_domaine(P, V)) )
           ;   violer(inv_delta3_sans_temoin(P))
           )),
    forall(( rep(P, C), get_assoc(P, AA, V1), get_assoc(C, AA, V2), V1 \== V2 ), violer(temoin_non_identifie(P, C))),
    forall(contrainte(id, _, id(A, B)),
           ( get_assoc(A, AA, S), get_assoc(B, AA, T), \+ ok_id(A, B, S, T) -> violer(temoin_faux(id(A, B), S, T)) ; true )).

% § 5.4 : un domaine vide a une contradiction de sa composante ; la contradiction est refaite
controler_contradictions(Dstar-Infos) :-
    findall(CR, ( contra(comp(R), _, _), classe(R, CR) ), Rs),
    forall(( dm(P, _, vide) ),
           (   classe(P, CP), composante_de(Infos, CP, info(Vars, _, Vide)), member(R, Rs), memberchk(R, Vars)
           ->  ( Vide == oui -> true
               ; get_assoc(CP, Dstar, D), violer(contradiction_non_confirmee(P, D)) )
           ;   violer(inv_delta3_vide_sans_contradiction(P))
           )),
    forall(contra(comp(R), Cs, Pr), controler_contradiction(R, Cs, Pr, Infos)),
    forall(( member(info(Vars, _, oui), Infos), member(V, Vars), rep(P, V), dm(P, _, E), E \== vide ),
           violer(composante_contradictoire_non_fermee(P))).

controler_contradiction(R, Cs, Pr, Infos) :-
    classe(R, CR),
    (   \+ composante_de(Infos, CR, _) -> violer(contradiction_sur_un_point_inconnu(R))
    ;   composante_de(Infos, CR, info(Vars, Cts, Vide)),
        (   Vide == oui -> true
        ;   sans_solution(Vars, Cts) -> true
        ;   violer(contradiction_non_confirmee(R, composante_satisfiable))
        ),
        forall(( member(P, Pr), premisse_ok(P, D), D \== ok ), violer(premisse_de_contradiction(R, D))),
        forall(( member(C, Cs), \+ support_fonde(C, Vars, Cts, oui) ), violer(contrainte_de_contradiction(R, C))),
        ( sort(Pr, Cle), monde_restreint(Cle, w(Rep, DR)), classe_r(Rep, R, RC), get_assoc(RC, DR, []) -> true
        ; violer(contradiction_premisses_insuffisantes(R)) ),
        forall(( member(V, Vars), rep(P, V), dm(P, X, E), ( X \== [] ; E \== vide ) ),
               violer(contradiction_point_non_vide(P)))
    ).

% recherche complète d'une affectation, seulement pour confirmer une contradiction que le filtrage ne voit pas
sans_solution(Vars, Cts) :-
    maplist(paire_domaine, Vars, Ps), list_to_assoc(Ps, D0),
    \+ solution(Vars, Cts, D0).
solution([], _, _).
solution([V|Vs], Cts, D0) :-
    get_assoc(V, D0, Dom), member(X, Dom),
    put_assoc(V, D0, [X], D1),
    fixer(Cts, D1, D2),
    \+ ( member(W, [V|Vs]), get_assoc(W, D2, []) ),
    solution(Vs, Cts, D2).

% --- constats : ce que le contrôle ne garantit pas, et ce qui est resté sans exclusion ------------------------------------------
constats_globaux(Dstar-_) :-
    aggregate_all(count, ( rep(P, C), dm(P, R, _), di(P, I, _), get_assoc(C, Dstar, D), sous_exclusion(R, I, D) ), N1),
    ( N1 > 0 -> constater(domaines_plus_larges_que_le_point_fixe(N1)) ; true ),
    suspensions_derivees_non_consignees,
    suspensions_par_referent_non_consignees,
    aggregate_all(count, ( pt(P, _, _, _, _, _), \+ rep(P, _) ), N2), ( N2 > 0 -> violer(points_hors_classe(N2)) ; true ),
    constater(analyses_des_libelles_et_des_parentheses_non_verifiees).
sous_exclusion(R, I, D) :- msort(R, RS), msort(I, IS), ord_intersection(RS, IS, RI), ord_subtract(RI, D, X), X \== [].

% les classements reconstruits d'après la forme dont le libellé porte un verbe de changement, sans suspension consignée
suspensions_derivees_non_consignees :-
    findall(N-L, ( pt(Y, N, L, cle(_), n, _), classement_derive(N, L), suspension(L, N, _), \+ susp(Y, _, _) ), S0),
    sort(S0, S), length(S, K),
    ( K > 0 -> constater(suspensions_derivees_non_consignees(K, S)) ; true ).
classement_derive(N, L) :-
    libelles_lus:type(N, classe), iconclass:libelle(N, L, T),
    forme_classement(N, L, T, Coupe, _), \+ coordination(N, L, _), \+ modificateur(N, L, Coupe, _),
    once(tete_point(N, L, Coupe, _)).
% § 4.7 : la suspension vaut aussi pour les points identifiés par C-trad (sans effet : aucune paire n'exclut)
suspensions_par_referent_non_consignees :-
    findall(Y, ( susp(P, _, Vs), pt(P, _, L, _, _, _), memberchk(verbe_de_changement(_, L, _, _), Vs),
                 partenaire(P, Y), pt(Y, N, L2, cle(_), _, _), L2 \== L, classement_derive(N, L2), \+ susp(Y, _, _) ), Y0),
    sort(Y0, Ys), length(Ys, K),
    ( K > 0 -> constater(suspensions_par_referent_non_consignees(K, Ys)) ; true ).

% =====================================================================================================================
% Les comptes et le rapport
% =====================================================================================================================

comptes(Verdicts, Violations,
        [exclusions-N, acceptees-Na, refusees-Nr, violations-Nv, points-Np, contraintes-Nc, liens_en_attestes-LA,
         liens_fr_attestes-LF, liens_fr_hypotheses-LH, exclusions_dont_tous_les_liens_sont_attestes-XL,
         exclusions_dont_toutes_les_premisses_sont_certaines-XC]) :-
    length(Verdicts, N),
    include(acceptee, Verdicts, A), length(A, Na), Nr is N - Na,
    length(Violations, Nv),
    aggregate_all(count, pt(_, _, _, _, _, _), Np),
    aggregate_all(count, contrainte(_, _, _), Nc),
    findall(sens(L, W, S), ( ex(_, _, _, _, Pr), member(sens(L, W, S), Pr) ), Ls0), sort(Ls0, Ls),
    aggregate_all(count, ( member(sens(en, W, S), Ls), prem(sens(en, W, S), attestee(_)) ), LA),
    aggregate_all(count, ( member(sens(fr, W, S), Ls), prem(sens(fr, W, S), atteste(_, _)) ), LF),
    aggregate_all(count, ( member(sens(fr, W, S), Ls), prem(sens(fr, W, S), hypothese(_, _, _)) ), LH),
    aggregate_all(count, ( ex(_, _, _, _, Pr), tous_liens_attestes(Pr) ), XL),
    aggregate_all(count, ( ex(_, _, _, _, Pr), Pr \== [], forall(member(X, Pr), certaine(X)) ), XC).

acceptee(verdict(_, _, _, acceptee)).
tous_liens_attestes(Pr) :-
    memberchk(sens(_, _, _), Pr),
    forall(member(sens(L, W, S), Pr), ( prem(sens(L, W, S), F), F \= hypothese(_, _, _) )).
certaine(Pr) :- prem(Pr, F), F \= hypothese(_, _, _).

ecrire_rapport(S, rapport(Verdicts, Violations, Constats, Comptes)) :-
    format(S, "Vérification du typage (docs/ETAPE2_SENS_LIBELLES.md, §§ 4.7 et 6.3)~n~n== Comptes~n", []),
    forall(member(K-V, Comptes), format(S, "  ~w : ~w~n", [K, V])),
    format(S, "~n== Refus par raison (foncteur), puis par contrainte~n", []),
    findall(F-G, ( member(verdict(_, _, C, refusee(R)), Verdicts), functor(R, F, _), genre(C, G) ), FGs),
    resumer(S, FGs),
    format(S, "~n== Violations hors des exclusions, par foncteur~n", []),
    findall(F-'-', ( member(Vi, Violations), functor(Vi, F, _) ), VFs), resumer(S, VFs),
    format(S, "~n== Constats (ne refusent rien)~n", []),
    forall(member(C, Constats), format(S, "  ~q.~n", [C])),
    format(S, "~n== Violations (détail)~n", []),
    forall(member(Vi, Violations), format(S, "violation(~q).~n", [Vi])),
    format(S, "~n== Verdicts (un par exclusion)~n", []),
    forall(member(Ve, Verdicts), format(S, "~q.~n", [Ve])).

resumer(S, L) :-
    msort(L, M), clumped(M, Cs),
    ( Cs == [] -> format(S, "  aucun~n", []) ; forall(member((F-G)-N, Cs), format(S, "  ~w ~w : ~d~n", [F, G, N])) ).

genre(cat, cat).
genre(trad(_), trad).
genre(cls(_), cls).
genre(ac(_, S), G) :- ( memberchk(sans_temoin, S) -> G = sans_temoin ; memberchk(cls(_), S) -> G = ac_cls
                      ; memberchk(trad(_), S) -> G = ac_trad ; G = ac_autre ).
