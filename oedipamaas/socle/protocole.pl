/*  Le protocole JSON/JSONL, versions 1.0 à 1.11 (docs/INTEGRATION_NOYAU.md, § 3, « Protocole 1.3 », « Protocole 1.4 » et « Protocole 1.5 » ; docs/NOYAU_0_4.md, § 7 ; docs/USAGES_SORTIE.md) : l'entrée d'un
    document, et le validateur de schéma de la sortie. Le module ne dépend ni du lecteur ni du noyau : il ne lit que des dicts
    (json_read_dict).

    Douze versions. La 1.11 est celle que la commande écrit (raisonneur « noyau-0.4 », ou « historique-t1t2 »). La 1.11 (l'hypothèse de
    même sens ; docs/HYPOTHESE_MEME_SENS.md) est la 1.10 plus, par preuve (celles du diagnostic comprises), `meme_sens_suppose`,
    obligatoire et de schéma fermé : [{mot, langue, texte : {referent, champ, debut, fin, forme}, libelle : {notation, atome}, enonce}] ;
    elle contrôle : un élément par témoin `mot_egal`, dans l'ordre de `temoins`, égal à son témoin sur referent, champ, debut, fin, forme
    (le `mot` du témoin) et atome ; langue = versions.langues.requete ; libelle.notation = la notation du code (ou de l'entrée du
    diagnostic) ; mot = le mot de l'atome ; enonce recalculé (enonce_meme_sens/4). La 1.10 (l'identité des
    entités et les trois catégories de codes ; docs/INTEGRATION_NOYAU.md, « Protocole 1.10 ») est la 1.9 plus
    `versions.politique.familles[].regime_identite`, `versions.politique.strates`, `versions.politique.versions_attestees`, par preuve
    `identites`, par code `categorie` et `versions_libelle` et, au manifeste, `codes_par_categorie` ; elle contrôle : etabli => certifie ;
    conditionnel_qualifie => statut conditionnel et strate de `versions.politique.strates` ; hors_categorie <=> hors_usage ;
    versions_libelle nul <=> famille non justifiée. La 1.9 (la politique
    d'approbation et les témoins ; docs/INTEGRATION_NOYAU.md, « Protocole 1.9 ») est la 1.8 plus `versions.politique` (obligatoire :
    {identifiant, empreinte, familles : [{signature, langue, empreinte}]} ; null pour la baseline), par preuve `temoins`,
    `type_preuve` et `sans_lien_lexical`, et par code `usage.sans_lien_lexical`. La 1.8 (les deux modes,
    26/12 ; docs/USAGES_SORTIE.md, § 3 bis) est la 1.7 plus `versions.second_rang`, obligatoire : « non_calcule » (K à la règle
    du pivot 0.2 et au pivot_rang_2 cache ou absent), « passage_unique » (règle 0.2 et visible_marque), « sans_objet » (autre
    règle, pas de terme de règle au manifeste, ou pas de K), « calcule » (document fusionné avec une passe 2 qui a reçu son rang 2), « interrompu »
    (même fusion, document resté sans rang 2) ; elle contrôle : « calcule » ou « interrompu » si et seulement si
    `versions.rangs.passe_2` est non nulle ; `versions.rangs` à passe_2 nulle vaut « non_calcule » ; « non_calcule »,
    « sans_objet » ou « interrompu » : aucun code ni aucune preuve de rang 2 ; « calcule » : ni erreur, ni interruption, ni
    `complet` faux (un tel document fusionné dit « interrompu »). Les règles de la 1.7 valent aussi pour elle. La 1.7 (les propositions en
    deux rangs ; docs/USAGES_SORTIE.md, §§ 3 et 4) ajoute par preuve `rang` (1 ou 2), par code `usage.rang` (1 ou 2), et
    `versions.k_rangs` (« publies » ou « absents » ; null pour la baseline) et, facultatif, `versions.rangs` {passe_1, passe_2,
    necessaires_interrompues_rang_2 (obligatoire, entier >= 0)} (écrit par
    outils/sortie/fusion_rangs.pl seulement) ; elle contrôle : un code de rang 2 est `exploratoire` ou `hors_usage` ; sans preuve
    acceptée, il est `hors_usage` (un code que seule la passe 2 rend : fusion) ; avec des preuves acceptées, elles sont toutes de
    rang 2 ; un code de rang 1 a une preuve acceptée de rang 1 ou aucune preuve acceptée. Les règles de la 1.6 valent aussi pour elle. La 1.6 (étape 0 de la V1,
    24/12 ; docs/USAGES_SORTIE.md, § 4) a la forme de la 1.5, sans champ ajouté, et change une règle de cohérence : un code
    `appui_lexical_direct` a `compilation.statut` « compilee ». Les documents des versions précédentes restent contrôlés selon leur
    version, sans cette règle. La 1.5, la 1.2, la 1.1
    et la 1.0 (raisonneur « noyau-0.3 », ou « historique-t1t2 ») restent valides, contrôlées selon leur version, inchangées : un
    document dit sa version par `protocole`, et il est contrôlé selon elle. Ce que la 1.3 ajoute (F-27 : le découplage de la condition
    nécessaire et de la complétude décisionnelle ; version mineure : des champs ajoutés, schéma toujours fermé, et le SENS de `complet`
    précisé, ce qui est la raison d'une nouvelle version) : par code, `complet_diagnostic`, `satisfaction.necessaire_etat` (« absente »,
    « calculee », « interrompue », « mal_formee ») ; pour le document, `complet_diagnostic` et `interruption_diagnostique` (null, ou
    {cause, necessaires_interrompues}) ; au manifeste, `incomplets_diagnostiques`. En 1.3, `complet` (code, document) est la complétude
    DÉCISIONNELLE (la suffisante et la vérification de ses preuves) ; la nécessaire interrompue ne la touche pas, se lit dans
    `complet_diagnostic` et n'ajoute aucune raison de non-établissement. Ce que la 1.2 ajoute (version mineure : champs ajoutés, schéma toujours fermé ; docs/USAGES_SORTIE.md) :
    par code, `usage` {classe, appui_lexical, raison, nature} ; par preuve, `appui_lexical` ; l'option d'entrée `usages` ; le champ
    facultatif `usages_filtres` {retenus, omis} du document ; les règles de cohérence des usages (un classement de présentation :
    il ne change aucun champ existant). Ce que la 1.1 ajoute (version mineure : champs ajoutés, vocabulaire étendu) : versions.k_mode et
    versions.langues ; versions.reglages.index_perime (facultatif : l'index servi n'est pas celui que le code chargé compile,
    par dérogation) ; des hypothèses {nature, contenu} dont celles de connaissance portent aussi fait, provenance,
    conditions ; la liste fermée de six natures ; qualification.connaissances_non_attestees et connaissances_contestees en
    listes (null reste réservé à noyau-0.3) ; qualification.postulats ; diagnostic.preuves_avant_interruption (Q3).

    Ce que la 1.5 ajoute (D0-b et D-r, chantier R ; docs/CHANTIER_R.md, §§ 4.1 et 4.2 ; version mineure, schéma toujours fermé) : par document du noyau
    sans erreur qui a un texte de figure, `lecture` {genre, ancrage, strict, marqueurs_sans_portee} (obligatoire ; le genre effectif de la lecture, l'ancrage dans l'image
    « requis » ou « par_construction », le mode strict, le nombre d'occurrences d'un marqueur de la liste M qui n'ont ouvert aucune portée (entier >= 0 : amendement 3
    du 19/12) ; la table genre/ancrage/strict est contrôlée) ; `versions.marqueurs_recit` {version, empreinte}
    (la liste M du récit rapporté ; obligatoire pour le noyau en 1.5, absente de la baseline ; facultative, et contrôlée si elle est là, dans les lignes du noyau 1.1 à 1.4 : un champ additif) ; au manifeste, `documents_par_ancrage` {requis, par_construction}
    (obligatoire) ; l'option d'entrée `options.strict` (booléen). Additifs facultatifs de la 1.5 (étude E2, option expérimentale `--experience passe_narratif`, désactivée par défaut ;
    docs/INTEGRATION_NOYAU.md, « L'expérience du lecteur ») : `lecture.experience` {nom, appliquee} (nom : « passe_narratif » ; appliquee : faux quand le genre requiert déjà l'ancrage,
    l'expérience étant alors ignorée avec mention) et `versions.reglages.experience` (« passe_narratif »), présents seulement quand la commande a reçu `--experience`, et ensemble (sur une ligne qui a une lecture : l'un sans l'autre est refusé ; `appliquee` vrai avec `ancrage` « requis » aussi). Une sortie produite
    avec cette option n'est pas la lecture par défaut et ne doit pas servir à l'entraînement de figure sans décision.
    Additifs facultatifs de même nature (docs/FIGURATION_ET_MENTION.md ; `--figuration`, désactivée par défaut) : `versions.reglages.figuration`
    (les règles, parmi f1 à f5, présentes seulement quand la commande a reçu l'option) et `lecture.figuration` (avec le diagnostic seulement : la
    liste des requalifications {assertion, regle, avant, apres} ; exige `versions.reglages.figuration`).
    Additifs facultatifs de la 1.9 (docs/ETIQUETTE_APPUI.md ; `OEDIPAMAAS_SURETE=etiquettes`, désactivée par défaut) : par code, `perimetre_appui`
    {etiquette, regles, version} ; par témoin, `perimetre`. Absents de tout ce qui n'a pas d'étiquette.
    Additif facultatif de même nature (mots français sans sens ; OEDIPAMAAS_VARIANTES_FR=1, désactivée par défaut) :
    `versions.reglages.variantes_fr` (vrai), présent seulement quand l'option est active.

    Ce que la 1.4 ajoute (F-37, A1 : le titre est une déclaration, hors du processus de figure ; version mineure, schéma toujours fermé) :
    par document, `declarations` {titre, titre_texte?} (la déclaration de titre, rendue telle quelle ; `titre_texte` : le texte de genre titre
    quand le document a aussi un champ titre qui en diffère ; absent sans titre) et `figure` (« sans_description » : le document n'a pas
    de texte de figure ; aucun code ; exige `declarations`), tous deux facultatifs ; au manifeste, `documents_sans_description` (obligatoire).

    lire_entree(+Dict, -Resultat, +GenreParDefaut)
        Resultat : ok(Doc) (Doc : _{id, texte|titre|description, langue, genre, options}, langue et genre en atomes,
                   les options en dict avec budget, delai_ms, diagnostic, usages éventuels)
                   erreur(Code, Champ, Message) pour une ligne fautive (l'entrée est refusée, le lot continue)
        Les six codes d'entrée (liste fermée) : ligne_illisible, protocole_inconnu, id_manquant, id_invalide, texte_absent,
        champ_invalide. Une langue, un genre ou une option invalide est champ_invalide, de champ « langue », « genre » ou
        « options.CLE » ; un id vide est id_invalide. Les champs inconnus de l'entrée sont ignorés (semver : un champ ajouté
        ne casse pas un lecteur 1.0) ; les options inconnues sont refusées. `protocole`, facultatif : « 1.0 » à « 1.11 ». L'option `usages` (1.2) : une liste non vide de classes d'usage ; une classe inconnue
        est champ_invalide (options.usages).

    valider_sortie(+Dict, -Erreurs)
        Erreurs : [] si le document est conforme, sinon la liste complète des erreur(Champ, Message). Champ est le chemin
        du champ en cause, séparé par « / », les éléments d'une liste numérotés à partir de 1 : 'codes/1/satisfaction/statut'.
        Le document est le JSON relu (chaînes en chaînes, true, false et null en atomes). Le schéma est fermé : tout champ
        hors de la forme est refusé, à chaque niveau.
    valider_manifeste(+Dict, -Erreurs)   le manifeste d'un lot (même forme d'erreurs)
    valider_politique_du_lot(+Politiques, +Manifeste, -Erreurs)   un lot : toutes les lignes (leurs politique_portee/2) et le manifeste
                                         portent la même versions.politique (même forme d'erreurs)

    Le validateur contrôle la présence et le type de chaque champ, les vocabulaires (dont les deux listes fermées de codes
    d'erreur), et les règles de cohérence du § 3 : statut et preuves, hypothèses (celles de chaque preuve, et leur réunion au
    niveau du code), exploitabilité, complétude et interruption, raisons de non-établissement, réfutations, historique.
    Une règle de plus (F-28, R5 ; docs/RENFORCEMENT_SUFFISANTE.md) : un code établi n'a aucune raison de compilation renforcee(...) (coherence_renforcement/4).
*/
:- module(protocole, [ version_protocole/1,
                       lire_entree/3,
                       valider_sortie/2,
                       valider_manifeste/2,
                       identite_de_politique/4,
                       identite_de_politique/5,
                       identite_de_politique/6,
                       entree_de_version/2,
                       classes_de_categorie/1,
                       natures_de_strate/1,
                       regimes_d_identite/1,
                       politique_portee/2,
                       valider_politique_du_lot/3,
                       statuts_noyau/1,
                       statuts_compilation/1,
                       raisonneurs/1,
                       raisons_fournies/1,
                       raisons_t1t2/1,
                       natures_hypotheses/1,
                       natures_hypotheses_1_1/1,
                       versions_protocole/1,
                       usages_de_sortie/1,
                       classes_d_appui_lexical/1,
                       mention_calcul_incomplet/1,
                       enonce_meme_sens/4,
                       phases_couts/1,
                       phases_interruption/1,
                       causes_interruption/1,
                       codes_d_erreur_d_entree/1,
                       codes_d_erreur_de_traitement/1,
                       genres/1,
                       langues/1,
                       delai_par_defaut/1,
                       garde_ms/2
                     ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(crypto)).

% la version que la commande écrit ; les versions antérieures restent valides pour le validateur
version_protocole("1.11").
versions_protocole(["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).

% les usages de la sortie (protocole 1.2, USAGES_SORTIE § 4), dans l'ordre de présentation ; les classes d'un appui lexical, de la meilleure
% à la pire
usages_de_sortie([certifie, appui_lexical_direct, exploratoire, hors_usage]).
classes_d_appui_lexical([mot_egal_type, direct, inclusion]).

% la mention de chaque entrée de diagnostic.preuves_avant_interruption (NOYAU 0.4, Q3)
mention_calcul_incomplet("calcul incomplet : d'autres solutions, peut-être sans hypothèse, n'ont pas été cherchées").

% enonce_meme_sens(+Mot, +Langue, +Notation, -Enonce) (1.11, docs/HYPOTHESE_MEME_SENS.md, M5) : la phrase d'un élément de
% meme_sens_suppose ; la sortie l'écrit, le validateur la recalcule
enonce_meme_sens(Mot, Langue, Notation, Enonce) :-
    format(string(Enonce), "supposé, non prouvé : « ~w » (~w) a le même sens dans le texte et dans la définition tirée du libellé de ~w ; distinct de l'hypothèse d'inventaire",
           [Mot, Langue, Notation]).

% les réglages par défaut (4e précision) : aucune valeur par défaut n'est « sans borne » ; la garde dure vaut le double du
% délai plus 5 000 ms
delai_par_defaut(30000).
garde_ms(Delai, Garde) :- Garde is 2 * Delai + 5000.

% --- Les vocabulaires --------------------------------------------------------------------------------------------------

statuts_noyau([etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation, contradictoire, non_certifie,
               suffisante_ecartee, incomplet, rejete_par_le_verificateur, sans_suffisante, suffisante_mal_formee]).
statuts_compilation([compilee, partielle, non_prise_en_charge]).
raisonneurs(["noyau-0.3", "noyau-0.4", "historique-t1t2"]).
% le raisonneur admis selon la version du protocole : la 1.0 est celle de noyau-0.3, la 1.1 celle de noyau-0.4 ; la baseline va avec les deux
raisonneurs_de("1.0", ["noyau-0.3", "historique-t1t2"]).
raisonneurs_de("1.1", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.2", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.3", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.4", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.5", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.6", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.7", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.8", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.9", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.10", ["noyau-0.4", "historique-t1t2"]).
raisonneurs_de("1.11", ["noyau-0.4", "historique-t1t2"]).
% les raisons que le noyau fournit, dans l'ordre où la sortie les donne ; celles que T1/T2 donnait et que le noyau ne
% fournit pas
raisons_fournies([sans_suffisante, appui_manquant, hypothese_requise, contradiction, non_certifiable, refutation_locale,
                  budget_interrompu, compilation_partielle, version_non_etablie]).
raisons_t1t2([modalite, alternative, portee, ambigu]).
% protocole 1.0 (noyau 0.3) : le foncteur de l'hypothèse ; protocole 1.1 (noyau 0.4, NOYAU_0_4 § 2 et § 7) : la liste fermée de six natures
natures_hypotheses([distinction_supposee, sens_suppose, negation_autre_sens]).
natures_hypotheses_1_1([lecture_sens, inventaire_non_exhaustif, connaissance_non_attestee, connaissance_contestee, identite,
                        designation]).
phases_couts([lecture, compilation, indexation, raisonnement, verification]).
phases_interruption([lecture, compilation, satisfaction, verification, traduction]).
causes_interruption([delai, budget]).
genres([titre, cartel, notice, description, savant, inconnu]).
langues([fr, en]).

% les deux listes fermées de codes d'erreur (4e précision)
codes_d_erreur_d_entree([id_manquant, id_invalide, texte_absent, champ_invalide, protocole_inconnu, ligne_illisible]).
codes_d_erreur_de_traitement([analyse_impossible, assertions_invalides, delai_depasse, erreur_historique, erreur_interne,
                              sortie_non_conforme]).
codes_d_erreur(Cs) :-
    codes_d_erreur_d_entree(A), codes_d_erreur_de_traitement(B), append(A, B, Cs).

statuts_avec_preuves([etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation,
                      rejete_par_le_verificateur]).
belnap(["N", "V", "F", "B"]).

% --- L'entrée ----------------------------------------------------------------------------------------------------------

lire_entree(D, R, GenreDefaut) :-
    (   is_dict(D) -> ( entree_(D, GenreDefaut, R0) -> R = R0 ; R = erreur(champ_invalide, '', "entrée non lisible") )
    ;   R = erreur(ligne_illisible, '', "la ligne n'est pas un objet JSON")
    ).

entree_(D, GenreDefaut, R) :-
    (   get_dict(protocole, D, P), P \== null, \+ ( versions_protocole(Vp), memberchk(P, Vp) )
    ->  R = erreur(protocole_inconnu, protocole, "version du protocole inconnue (attendu : \"1.0\", \"1.1\", \"1.2\", \"1.3\", \"1.4\", \"1.5\", \"1.6\", \"1.7\", \"1.8\", \"1.9\", \"1.10\" ou \"1.11\")")
    ;   \+ ( get_dict(id, D, Id0), Id0 \== null )
    ->  R = erreur(id_manquant, id, "id absent ou nul")
    ;   get_dict(id, D, Id), \+ id_valide(Id)
    ->  R = erreur(id_invalide, id, "id : une chaîne non vide ou un entier est attendu")
    ;   champ_texte_invalide(D, Ch)
    ->  R = erreur(champ_invalide, Ch, "chaîne attendue")
    ;   \+ texte_present(D)
    ->  R = erreur(texte_absent, texte, "aucun texte : texte, ou titre et description")
    ;   get_dict(langue, D, L0), L0 \== null, \+ ( string(L0), atom_string(L, L0), langues(Ls), memberchk(L, Ls) )
    ->  R = erreur(champ_invalide, langue, "langue inconnue (fr ou en)")
    ;   get_dict(genre, D, G0), G0 \== null, \+ ( string(G0), atom_string(G, G0), genres(Gs), memberchk(G, Gs) )
    ->  R = erreur(champ_invalide, genre, "genre inconnu (titre, cartel, notice, description, savant, inconnu)")
    ;   options_(D, Os, Ch, Msg), Os == erreur
    ->  R = erreur(champ_invalide, Ch, Msg)
    ;   get_dict(id, D, Id),
        ( get_dict(langue, D, Ls0), Ls0 \== null -> atom_string(La, Ls0) ; La = fr ),
        ( get_dict(genre, D, Gs0), Gs0 \== null -> atom_string(Ge, Gs0) ; Ge = GenreDefaut ),
        options_(D, Os, _, _),
        findall(K-V, ( member(K, [texte, titre, description]), get_dict(K, D, V), V \== null ), Ts),
        dict_pairs(Textes, t, Ts),
        R = ok(Textes.put(_{id: Id, langue: La, genre: Ge, options: Os}))
    ).

id_valide(Id) :- integer(Id), !.
id_valide(Id) :- string(Id), Id \== "".

champ_texte_invalide(D, Ch) :- member(Ch, [texte, titre, description]), get_dict(Ch, D, V), V \== null, \+ string(V), !.

texte_present(D) :-
    member(K, [texte, titre, description]), get_dict(K, D, V), string(V), split_string(V, "", " \t\r\n", [S]), S \== "", !.

% les options : un dict (budget, delai_ms entiers >= 1, diagnostic booléen) ; une option inconnue est refusée, avec le
% champ « options.CLE »
options_(D, Os, Ch, Msg) :-
    (   get_dict(options, D, O), O \== null
    ->  (   \+ is_dict(O) -> Os = erreur, Ch = options, Msg = "objet attendu"
        ;   get_dict(K, O, _), \+ memberchk(K, [budget, delai_ms, diagnostic, usages, strict])
        ->  Os = erreur, atom_concat('options.', K, Ch), Msg = "option inconnue (budget, delai_ms, diagnostic, usages, strict)"
        ;   member(K, [budget, delai_ms]), get_dict(K, O, V), V \== null, \+ ( integer(V), V >= 1 )
        ->  Os = erreur, atom_concat('options.', K, Ch), Msg = "entier >= 1 attendu"
        ;   get_dict(diagnostic, O, B), B \== null, \+ memberchk(B, [true, false])
        ->  Os = erreur, Ch = 'options.diagnostic', Msg = "booléen attendu"
        ;   get_dict(strict, O, B2), \+ memberchk(B2, [true, false])      % null n'est pas un booléen : un mode ne se déduit pas d'une valeur absente
        ->  Os = erreur, Ch = 'options.strict', Msg = "booléen attendu"
        ;   get_dict(usages, O, U), U \== null, \+ usages_valides(U, _)
        ->  Os = erreur, Ch = 'options.usages', Msg = "liste non vide de classes, chacune une fois, attendue (certifie, appui_lexical_direct, exploratoire, hors_usage)"
        ;   findall(K-V, ( member(K, [budget, delai_ms, diagnostic, strict]), get_dict(K, O, V), V \== null ), Ps0),
            (   get_dict(usages, O, U), U \== null -> usages_valides(U, Us), Ps = [usages-Us|Ps0] ; Ps = Ps0 ),
            dict_pairs(Os, o, Ps)
        )
    ;   dict_pairs(Os, o, [])
    ), !.

% l'option usages : une liste non vide de classes (chaînes), sans classe répétée (amendement du 14/12 : pas de dédoublonnage implicite) ;
% les classes retenues, dans l'ordre fixe de présentation (atomes)
usages_valides(U, Us) :-
    is_list(U), U \== [],
    usages_de_sortie(Vs),
    forall(member(X, U), ( string(X), atom_string(A, X), memberchk(A, Vs) )),
    msort(U, Tri), sort(U, Sans), length(Tri, N), length(Sans, N),            % aucune classe répétée
    findall(A, ( member(A, Vs), atom_string(A, S), memberchk(S, U) ), Us).

% --- Le validateur : des contrôles qui engendrent chacun leurs erreurs ---------------------------------------------------

valider_sortie(D, Es) :-
    findall(E, racine(D, E), Es0), dedoublonner(Es0, Es).
valider_manifeste(D, Es) :-
    findall(E, manifeste(D, E), Es0), dedoublonner(Es0, Es).

% Le contrôle d'un lot (I-3 ; spécification v0.3, R3) : une sortie n'a qu'une politique d'approbation.
% politique_portee(+Dict, -Politique) : la versions.politique d'une ligne ou d'un manifeste sous une forme comparable (chaque objet en
% paires triées, quel que soit son dictionnaire) ; absente sans ce champ (protocoles avant la 1.9).
politique_portee(D, P) :-
    must_be(dict, D),
    (   get_dict(versions, D, V), is_dict(V), get_dict(politique, V, P0) -> forme_comparable(P0, P) ; P = absente ).
forme_comparable(X, Y) :-
    (   is_dict(X) -> dict_pairs(X, _, Ps0), maplist(paire_comparable, Ps0, Ps), Y = objet(Ps)
    ;   is_list(X) -> maplist(forme_comparable, X, Y)
    ;   Y = X
    ).
paire_comparable(K-X, K-Y) :- forme_comparable(X, Y).

% valider_politique_du_lot(+Politiques, +Manifeste, -Erreurs) : Politiques, la politique_portee/2 de chaque ligne du lot (ou la liste de
% leurs valeurs distinctes : la commande n'en garde que celles-là). Une erreur par valeur différente de celle du manifeste, et une
% erreur si le manifeste dit des documents et qu'aucune politique de ligne n'est donnée (rien n'aurait été contrôlé).
valider_politique_du_lot(Politiques, Manifeste, Es) :-
    must_be(list, Politiques),
    politique_portee(Manifeste, DuManifeste),
    sort(Politiques, Distinctes),
    findall(E, ecart_de_politique(Distinctes, DuManifeste, Manifeste, E), Es).
ecart_de_politique(Distinctes, DuManifeste, _, E) :-
    member(P, Distinctes), P \== DuManifeste,
    nom_de_politique(P, N), nom_de_politique(DuManifeste, Nm),
    format(string(M), "une ligne du lot porte la politique « ~w », le manifeste « ~w » : un lot n'a qu'une versions.politique", [N, Nm]),
    err('versions/politique', M, E).
ecart_de_politique([], _, Manifeste, E) :-
    get_dict(documents, Manifeste, N), integer(N), N > 0,
    format(string(M), "~d document(s) au manifeste et aucune politique de ligne à contrôler", [N]),
    err('versions/politique', M, E).
nom_de_politique(objet(Ps), Id) :- memberchk(identifiant-Id, Ps), !.
nom_de_politique(P, P).

dedoublonner([], []).
dedoublonner([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Zs), dedoublonner(Zs, Ys).

% le chemin d'un enfant
sous('', K, K) :- !.
sous(Ch, K, C) :- atomic_list_concat([Ch, '/', K], C).

err(Ch, Msg, erreur(Ch, Msg)).

% objet(Ch, V, Obligatoires, Facultatifs, E) : V est un objet fermé : ses clés sont celles-ci, et rien d'autre
objet(Ch, V, Obl, Fac, E) :-
    (   \+ is_dict(V) -> err(Ch, "objet attendu", E)
    ;   member(K, Obl), \+ get_dict(K, V, _), sous(Ch, K, C), err(C, "champ obligatoire absent", E)
    ;   get_dict(K, V, _), \+ memberchk(K, Obl), \+ memberchk(K, Fac), sous(Ch, K, C), err(C, "champ hors de la forme", E)
    ).

% enfant(Ch, V, K, Pred, E) : le contrôle Pred(Chemin, Valeur, E) du champ K de V, s'il est présent
enfant(Ch, V, K, Pred, E) :-
    is_dict(V), get_dict(K, V, X), sous(Ch, K, C), call(Pred, C, X, E).

% --- Les types ---------------------------------------------------------------------------------------------------------

t_chaine(Ch, X, E) :- \+ ( string(X), X \== "" ), err(Ch, "chaîne non vide attendue", E).
t_chaine_ou_vide(Ch, X, E) :- \+ string(X), err(Ch, "chaîne attendue", E).
t_chaine_ou_nul(Ch, X, E) :- X \== null, \+ ( string(X), X \== "" ), err(Ch, "chaîne non vide ou null attendue", E).
t_bool(Ch, X, E) :- \+ memberchk(X, [true, false]), err(Ch, "booléen attendu", E).
t_entier_pos(Ch, X, E) :- \+ ( integer(X), X >= 1 ), err(Ch, "entier >= 1 attendu", E).
t_nombre(Ch, X, E) :- \+ ( number(X), X >= 0 ), err(Ch, "nombre >= 0 attendu", E).
t_nombre_ou_nul(Ch, X, E) :- X \== null, \+ ( number(X), X >= 0 ), err(Ch, "nombre >= 0 ou null attendu", E).
t_liste(Pred, Ch, X, E) :-
    (   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   nth1(I, X, Xi), sous(Ch, I, C), call(Pred, C, Xi, E)
    ).
t_liste_chaines(Ch, X, E) :- t_liste(t_chaine_ou_vide, Ch, X, E).
t_liste_chaines_non_vide(Ch, X, E) :-
    (   X == [] -> err(Ch, "liste non vide attendue", E) ; t_liste_chaines(Ch, X, E) ).
nul_ou(Pred, Ch, X, E) :- X \== null, call(Pred, Ch, X, E).
% null n'est admis que dans une ligne d'erreur : un document sans erreur a ce champ
sauf_erreur(D, Pred, Ch, X, E) :-
    (   get_dict(erreur, D, null) -> call(Pred, Ch, X, E)
    ;   X == null -> fail
    ;   call(Pred, Ch, X, E)
    ).
t_vocabulaire(Voc, Ch, X, E) :-
    \+ ( string(X), atom_string(A, X), memberchk(A, Voc) ), err(Ch, "valeur hors vocabulaire", E).
t_vocabulaire_chaines(Voc, Ch, X, E) :-
    \+ memberchk(X, Voc), err(Ch, "valeur hors vocabulaire", E).

% --- Le document -------------------------------------------------------------------------------------------------------

champs_du_document(D, Tous) :-
    Base = [protocole, document, raisonneur, qualification, versions, complet, interruption, codes, ecartes,
            diagnostic, couts_ms, erreur, historique],
    (   depuis_1_2(D) -> append(Base, [usages_filtres], Tous1) ; Tous1 = Base ),
    (   depuis_1_3(D) -> append(Tous1, [complet_diagnostic, interruption_diagnostique], Tous2) ; Tous2 = Tous1 ),
    % F-37, A1 (1.4) : `declarations` et `figure`, facultatifs
    (   depuis_1_4(D) -> append(Tous2, [declarations, figure], Tous3) ; Tous3 = Tous2 ),
    % D0-b (1.5) : `lecture` {genre, ancrage, strict}, obligatoire sur une ligne du noyau sans erreur qui a un texte de figure (racine/2)
    (   depuis_1_5(D) -> append(Tous3, [lecture], Tous) ; Tous = Tous3 ).

racine(D, E) :- \+ is_dict(D), err('', "objet attendu", E).
racine(D, E) :-
    is_dict(D),
    (   get_dict(erreur, D, Er), Er \== null
    ->  Obl = [protocole, document, erreur]            % une ligne d'erreur : le reste est absent ou nul
    ;   Obl0 = [protocole, document, raisonneur, qualification, versions, complet, interruption, codes, ecartes, diagnostic,
                couts_ms, erreur],
        (   depuis_1_3(D) -> append(Obl0, [complet_diagnostic, interruption_diagnostique], Obl) ; Obl = Obl0 )
    ),
    champs_du_document(D, Tous), subtract(Tous, Obl, Fac),
    objet('', D, Obl, Fac, E).
racine(D, E) :- is_dict(D), enfant('', D, protocole, c_protocole, E).
racine(D, E) :- is_dict(D), enfant('', D, document, c_document(D), E).
racine(D, E) :-
    is_dict(D),
    enfant('', D, raisonneur, sauf_erreur(D, c_raisonneur(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, qualification, sauf_erreur(D, c_qualification(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, versions, sauf_erreur(D, c_versions(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, complet, c_complet(D), E).
racine(D, E) :- is_dict(D), enfant('', D, interruption, nul_ou(c_interruption), E).
racine(D, E) :- is_dict(D), depuis_1_3(D), enfant('', D, complet_diagnostic, c_complet_diagnostic(D), E).
racine(D, E) :- is_dict(D), depuis_1_3(D), enfant('', D, interruption_diagnostique, nul_ou(c_interruption_diagnostique), E).
racine(D, E) :- is_dict(D), enfant('', D, erreur, c_erreur, E).
racine(D, E) :- is_dict(D), enfant('', D, codes, sauf_erreur(D, c_codes(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, ecartes, sauf_erreur(D, c_ecartes(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, diagnostic, c_diagnostic(D), E).
racine(D, E) :- is_dict(D), enfant('', D, couts_ms, sauf_erreur(D, c_couts(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, historique, c_historique(D), E).
racine(D, E) :- is_dict(D), enfant('', D, usages_filtres, c_usages_filtres(D), E).
racine(D, E) :- is_dict(D), depuis_1_4(D), enfant('', D, declarations, c_declarations(D), E).
racine(D, E) :- is_dict(D), depuis_1_4(D), enfant('', D, figure, c_figure(D), E).
racine(D, E) :- is_dict(D), depuis_1_5(D), enfant('', D, lecture, c_lecture(D), E).
racine(D, E) :-
    is_dict(D), noyau_1_5(D), noeud(D, erreur, null), \+ noeud(D, figure, _), \+ noeud(D, lecture, _),
    err(lecture, "champ obligatoire absent : une ligne du noyau qui a un texte de figure dit son genre effectif, son ancrage et son mode (1.5)", E).
racine(D, E) :- is_dict(D), \+ get_dict(historique, D, _), absence_d_historique(D, E).
racine(D, E) :- is_dict(D), coherence_document(D, E).

absence_d_historique(D, E) :-
    get_dict(erreur, D, null), get_dict(raisonneur, D, "historique-t1t2"),
    err(historique, "champ obligatoire absent (raisonneur historique)", E).

c_protocole(Ch, X, E) :- \+ ( versions_protocole(Vs), memberchk(X, Vs) ), err(Ch, "version du protocole : \"1.0\", \"1.1\", \"1.2\", \"1.3\", \"1.4\", \"1.5\", \"1.6\", \"1.7\", \"1.8\", \"1.9\", \"1.10\" ou \"1.11\" attendue", E).

% la version du protocole d'un document (ou du manifeste) ; « 1.0 » si elle est absente ou illisible (l'erreur est donnée ailleurs)
version_du(D, V) :- ( is_dict(D), get_dict(protocole, D, V0), string(V0), versions_protocole(Vs), memberchk(V0, Vs) -> V = V0 ; V = "1.0" ).
% les ajouts de la 1.1 valent aussi pour la 1.2 et la 1.3 (version mineure) ; ceux de la 1.2 (les usages) valent aussi pour la 1.3
depuis_1_1(D) :- version_du(D, V), memberchk(V, ["1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
depuis_1_2(D) :- version_du(D, V), memberchk(V, ["1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
% ceux de la 1.3 (la complétude décisionnelle et diagnostique : F-27) valent aussi pour la 1.4
depuis_1_3(D) :- version_du(D, V), memberchk(V, ["1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
% ceux de la 1.4 (le titre comme déclaration : F-37) valent aussi pour la 1.5 et la 1.6
depuis_1_4(D) :- version_du(D, V), memberchk(V, ["1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
% ceux de la 1.5 (le genre et le mode strict de la lecture, la liste M du récit rapporté : D0-b, D-r) valent aussi pour la 1.6, la 1.7 et la 1.8
depuis_1_5(D) :- version_du(D, V), memberchk(V, ["1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
% celui de la 1.6 (étape 0 de la V1 : la règle de cohérence sur appui_lexical_direct) vaut aussi pour la 1.7 et la 1.8
depuis_1_6(D) :- version_du(D, V), memberchk(V, ["1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
% ceux de la 1.7 (les propositions en deux rangs) valent aussi pour la 1.8
depuis_1_7(D) :- version_du(D, V), memberchk(V, ["1.7", "1.8", "1.9", "1.10", "1.11"]).
% celui de la 1.8 (les deux modes : versions.second_rang) vaut aussi pour la 1.9
depuis_1_8(D) :- version_du(D, V), memberchk(V, ["1.8", "1.9", "1.10", "1.11"]).
% ceux de la 1.9 (versions.politique, les témoins) valent aussi pour la 1.10 et la 1.11
depuis_1_9(D) :- version_du(D, V), memberchk(V, ["1.9", "1.10", "1.11"]).
% ceux de la 1.10 (le régime d'identité, les strates, preuves[].identites, codes[].categorie, le compte par catégorie) valent aussi
% pour la 1.11
depuis_1_10(D) :- version_du(D, V), memberchk(V, ["1.10", "1.11"]).
% celui de la 1.11 (preuves[].meme_sens_suppose)
depuis_1_11(D) :- version_du(D, "1.11").
% un document ou un manifeste du noyau (noyau-0.4) en 1.5 et suivantes
noyau_1_5(D) :- depuis_1_5(D), is_dict(D), get_dict(raisonneur, D, "noyau-0.4").
% le raisonneur : celui de la version du protocole (noyau-0.3 en 1.0, noyau-0.4 en 1.1 ; la baseline va avec les deux)
c_raisonneur(D, Ch, X, E) :-
    version_du(D, P), raisonneurs_de(P, Rs),
    \+ memberchk(X, Rs),
    format(string(M), "valeur hors vocabulaire du protocole ~s (~w)", [P, Rs]), err(Ch, M, E).
% un raisonneur du noyau (par opposition à la baseline)
raisonneur_noyau(D) :- is_dict(D), get_dict(raisonneur, D, R), memberchk(R, ["noyau-0.3", "noyau-0.4"]).

% document : l'id de l'entrée ; null seulement avec une erreur (une ligne illisible n'a pas d'id)
c_document(D, Ch, X, E) :-
    (   X == null -> ( get_dict(erreur, D, Err), Err \== null -> fail ; err(Ch, "null sans erreur", E) )
    ;   \+ ( integer(X) ; string(X), X \== "" ), err(Ch, "chaîne ou entier attendu", E)
    ).

% un document sans erreur a complet, qualification et raisonneur non nuls ; un document en erreur n'est jamais complet
c_complet(D, Ch, X, E) :-
    (   get_dict(erreur, D, null) -> t_bool(Ch, X, E)
    ;   X == null -> fail
    ;   X == true -> err(Ch, "un document en erreur n'est pas complet", E)
    ;   t_bool(Ch, X, E)
    ).

% 1.3 : la complétude diagnostique du document (les conditions nécessaires de tous ses codes, sans_suffisante compris) ; comme `complet`,
% un document en erreur ne l'est pas
c_complet_diagnostic(D, Ch, X, E) :-
    (   get_dict(erreur, D, null) -> t_bool(Ch, X, E)
    ;   X == null -> fail
    ;   X == true -> err(Ch, "un document en erreur n'est pas complet (diagnostic)", E)
    ;   t_bool(Ch, X, E)
    ).

c_qualification(D, Ch, X, E) :-
    (   \+ ( string(X), X \== "" ) -> err(Ch, "chaîne non vide attendue (E9)", E)
    ;   get_dict(raisonneur, D, "historique-t1t2"), \+ sub_string(X, 0, _, _, "baseline historique")
    ->  err(Ch, "le chemin historique porte « baseline historique », puis ses limites déclarées", E)
    ;   raisonneur_noyau(D), \+ sub_string(X, _, _, _, "non qualifié pour la production")
    ->  err(Ch, "le noyau se dit « non qualifié pour la production »", E)
    ).

% 1.1 : versions.k_mode et versions.langues s'ajoutent (le K choisi et son mode ; la langue du texte et celle des requêtes)
c_versions(D, Ch, V, E) :-
    ( depuis_1_9(D) -> Rangs = [k_rangs, second_rang, politique] ; depuis_1_8(D) -> Rangs = [k_rangs, second_rang]
    ; depuis_1_7(D) -> Rangs = [k_rangs] ; Rangs = [] ),
    ( depuis_1_7(D) -> Fusion = [rangs] ; Fusion = [] ),
    (   noyau_1_5(D)
    ->  objet(Ch, V, [moteur, noyau, regles, base, k, analyseur, reglages, k_mode, langues, marqueurs_recit|Rangs], [preference|Fusion], E)
    ;   depuis_1_1(D), noeud(D, raisonneur, "noyau-0.4")
    ->  objet(Ch, V, [moteur, noyau, regles, base, k, analyseur, reglages, k_mode, langues], [preference, marqueurs_recit], E)   % 1.1 à 1.4 : marqueurs_recit toléré (additif)
    ;   depuis_1_1(D)
    ->  objet(Ch, V, [moteur, noyau, regles, base, k, analyseur, reglages, k_mode, langues|Rangs], [preference], E)
    ;   objet(Ch, V, [moteur, noyau, regles, base, k, analyseur, reglages], [], E)
    ).
% 1.5 (D-r) : versions.marqueurs_recit : la liste M du récit rapporté {version, empreinte} ; la baseline n'en a pas (elle ne lit aucun marqueur)
c_versions(D, Ch, V, E) :- depuis_1_1(D), noeud(D, raisonneur, "noyau-0.4"), enfant(Ch, V, marqueurs_recit, c_marqueurs_recit, E).
c_versions(D, Ch, V, E) :- depuis_1_1(D), enfant(Ch, V, k_mode, c_k_mode(D), E).
c_versions(D, Ch, V, E) :- depuis_1_7(D), enfant(Ch, V, k_rangs, c_k_rangs(D), E).
c_versions(D, Ch, V, E) :- depuis_1_7(D), noyau_1_5(D), enfant(Ch, V, rangs, c_rangs_fusionnes, E).
c_versions(D, Ch, V, E) :- depuis_1_8(D), enfant(Ch, V, second_rang, c_second_rang, E).
c_versions(D, Ch, V, E) :- depuis_1_8(D), coherence_second_rang(Ch, V, E).
c_versions(D, Ch, V, E) :- depuis_1_9(D), enfant(Ch, V, politique, c_politique(D), E).
c_versions(D, Ch, V, E) :- depuis_1_1(D), enfant(Ch, V, langues, c_langues(D), E).
% depuis 1.1 (1.1 et 1.2) : versions.preference (facultatif ; docs/POLITIQUE_PREFERENCE.md, § 5) : la politique de préférence entre preuves admissibles du lot
% (le noyau ; absent de la baseline et d'une ligne qui ne la dit pas), sa version, et son index (null sans index)
c_versions(D, Ch, V, E) :- depuis_1_1(D), enfant(Ch, V, preference, c_preference, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, moteur, t_chaine, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, regles, t_chaine, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, base, t_chaine, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, analyseur, t_chaine, E).
c_versions(D, Ch, V, E) :- member(K, [noyau, k]), enfant(Ch, V, K, versions_noyau(D), E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, reglages, c_reglages, E).

% k_mode : null avec la baseline (elle n'a pas de K) ; avec noyau-0.4, le mode du K et ses options. Un K compilé n'a pas
% d'option (compilation faite par K) ; l'adaptateur historique a celles de la comparaison avec 0.3 ; l'usage « tests » dit que les
% jugements du K sont d'essai (NOYAU_0_4, § 7 ; la commande exige alors --k-essai)
c_k_mode(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> X \== null, err(Ch, "la baseline n'a pas de K : null attendu", E)
    ;   X == null -> ( get_dict(erreur, D, Er), Er \== null -> fail ; err(Ch, "objet attendu", E) )
    ;   objet(Ch, X, [mode, options, usage], [], E)
    ;   enfant(Ch, X, mode, t_vocabulaire_chaines(["attestees_seules", "complet", "historique"]), E)
    ;   enfant(Ch, X, options, t_liste(t_chaine), E)
    ;   enfant(Ch, X, usage, t_vocabulaire_chaines(["normal", "tests"]), E)
    ;   noeud(X, mode, M), memberchk(M, ["attestees_seules", "complet"]), noeud(X, options, Os), Os \== [],
        sous(Ch, options, C), err(C, "un K compilé n'a pas d'option : seul le K historique en a", E)
    ;   noeud(X, mode, "historique"), noeud(X, usage, "tests"),
        sous(Ch, usage, C), err(C, "le K historique n'est pas un K d'essai", E)
    ).

% 1.7 : versions.k_rangs : K définit-il rang_relation/2 ? « publies » ou « absents » ; null avec la baseline (elle n'a pas de K)
c_k_rangs(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> X \== null, err(Ch, "la baseline n'a pas de K : null attendu", E)
    ;   X == null -> ( get_dict(erreur, D, Er), Er \== null -> fail ; err(Ch, "\"publies\" ou \"absents\" attendu", E) )
    ;   t_vocabulaire_chaines(["publies", "absents"], Ch, X, E)
    ).

% 1.8 : versions.second_rang : le second rang a-t-il été calculé ? Obligatoire, liste fermée, jamais null (la baseline et les
% lignes en erreur le disent aussi)
c_second_rang(Ch, X, E) :-
    t_vocabulaire_chaines(["non_calcule", "passage_unique", "sans_objet", "calcule", "interrompu"], Ch, X, E).
% 1.8 : « calcule » ou « interrompu » si et seulement si versions.rangs.passe_2 est non nulle ; une fusion sans passe 2
% (passe_2 null) dit « non_calcule » : ni « passage_unique » ni « sans_objet » ne vont avec versions.rangs
coherence_second_rang(Ch, V, E) :-
    noeud(V, second_rang, S),
    (   memberchk(S, ["calcule", "interrompu"]), \+ ( noeud(V, rangs, R), noeud(R, passe_2, P2), P2 \== null )
    ->  Motif = "second_rang « calcule » ou « interrompu » exige versions.rangs avec passe_2 non nulle (un document fusionné avec une passe 2)"
    ;   \+ memberchk(S, ["calcule", "interrompu"]), noeud(V, rangs, R), noeud(R, passe_2, P2), P2 \== null
    ->  Motif = "un document fusionné avec une passe 2 (versions.rangs.passe_2) a second_rang « calcule » ou « interrompu »"
    ;   memberchk(S, ["passage_unique", "sans_objet"]), noeud(V, rangs, _)
    ->  Motif = "un document fusionné sans passe 2 a second_rang « non_calcule »"
    ),
    sous(Ch, second_rang, P), err(P, Motif, E).

% identite_de_politique(+Entrees, -Identifiant, -Empreinte, -EmpreintesDesFamilles) (I-3, 1.9) : Entrees, la liste triée et sans doublon
% des famille_justifiee(Signature, Langue) (Signature chaîne, Langue atome). Empreinte : « sha256: » de la forme écrite par
% write_canonical de cette liste (la liste vide comprise) ; celle d'une famille, de la forme écrite par write_canonical du couple
% (Signature, Langue), qu'un tiers peut recalculer (spécification v0.2.1). Identifiant : « aucune » pour la liste vide, sinon
% « familles- » et les douze premiers chiffres de l'empreinte. La commande (sortie_noyau) et le validateur emploient ce prédicat.
identite_de_politique(Entrees, Identifiant, Empreinte, Empreintes) :-
    must_be(list, Entrees),
    must_be(ground, Entrees),
    empreinte_ecrite(Entrees, Empreinte),
    maplist(empreinte_de_famille, Entrees, Empreintes),
    identifiant_de_politique(Entrees, Empreinte, Identifiant).
empreinte_de_famille(famille_justifiee(Sig, LQ), H) :- empreinte_ecrite((Sig, LQ), H).
empreinte_de_famille(famille_justifiee(Sig, LQ, Regime), H) :- empreinte_ecrite((Sig, LQ, Regime), H).
empreinte_ecrite(Terme, Empreinte) :-
    with_output_to(string(S), write_canonical(Terme)),
    crypto_data_hash(S, H, [algorithm(sha256), encoding(utf8)]),
    string_concat("sha256:", H, Empreinte).
identifiant_de_politique([], _, "aucune") :- !.
identifiant_de_politique([_|_], H, Id) :-
    sub_string(H, 7, 12, _, Court),
    string_concat("familles-", Court, Id).

% identite_de_politique(+Entrees, +Strates, -Identifiant, -Empreinte, -EmpreintesDesFamilles) (1.10) : l'empreinte couvre aussi le régime
% d'identité (une entrée famille_justifiee/3 l'écrit) et les strates qualifiées (Strates : strate(Id, LQ, Sig, Natures, Niveau, Mesure,
% versions(K, Base, Regles)), triées par Id, chaînes et natures en atomes : categories:strates_de_la_politique/1). Sans strate, l'empreinte
% et l'identifiant sont ceux de identite_de_politique/4 ; avec, l'empreinte est celle de politique(Entrees, Strates), et l'identifiant
% « politique- » et ses douze premiers chiffres.
identite_de_politique(Entrees, [], Identifiant, Empreinte, Empreintes) :- !,
    identite_de_politique(Entrees, Identifiant, Empreinte, Empreintes).
identite_de_politique(Entrees, Strates, Identifiant, Empreinte, Empreintes) :-
    must_be(list, Entrees), must_be(list, Strates),
    must_be(ground, Entrees-Strates),
    empreinte_ecrite(politique(Entrees, Strates), Empreinte),
    maplist(empreinte_de_famille, Entrees, Empreintes),
    sub_string(Empreinte, 7, 12, _, Court),
    string_concat("politique-", Court, Identifiant).

% identite_de_politique(+Entrees, +Strates, +Versions, -Identifiant, -Empreinte, -EmpreintesDesFamilles) (1.10) : l'empreinte couvre aussi
% les attestations et exclusions de la politique des versions (I-3 ; Versions : la forme d'entree_de_version/2, triée). Liste vide :
% l'identifiant et l'empreinte de identite_de_politique/5 ; sinon l'empreinte est celle de politique(Entrees, Strates, Versions), et
% l'identifiant « politique- » et ses douze premiers chiffres.
identite_de_politique(Entrees, Strates, [], Identifiant, Empreinte, Empreintes) :- !,
    identite_de_politique(Entrees, Strates, Identifiant, Empreinte, Empreintes).
identite_de_politique(Entrees, Strates, Versions, Identifiant, Empreinte, Empreintes) :-
    must_be(list, Entrees), must_be(list, Strates), must_be(list, Versions),
    must_be(ground, Entrees-Strates-Versions),
    empreinte_ecrite(politique(Entrees, Strates, Versions), Empreinte),
    maplist(empreinte_de_famille, Entrees, Empreintes),
    sub_string(Empreinte, 7, 12, _, Court),
    string_concat("politique-", Court, Identifiant).

% entree_de_version(+Entree, -Normalisee) : une entrée de versions_libelle:politique_des_versions/1 sous la forme que la sortie écrit et que
% le validateur relit : les mêmes foncteurs, tous les arguments en chaînes (un terme composé : sa forme écrite). La population d'une
% attestation reste une liste notations(Ns), retriée dans l'ordre standard des chaînes (msort : un doublon n'est pas effacé, le
% validateur le refuse). La commande trie les entrées normalisées.
entree_de_version(version_attestee(Sig, L, notations(Ns), qualification(Id, Date, Ref)),
                  version_attestee(SigS, LS, notations(NsS), qualification(IdS, DateS, RefS))) :- !,
    maplist(texte_d_entree, [Sig, L, Id, Date, Ref], [SigS, LS, IdS, DateS, RefS]),
    must_be(list, Ns), maplist(texte_d_entree, Ns, Ns0), msort(Ns0, NsS).
entree_de_version(version_exclue(N, L, Source), version_exclue(NS, LS, SourceS)) :- !,
    maplist(texte_d_entree, [N, L, Source], [NS, LS, SourceS]).
entree_de_version(E, _) :- domain_error(entree_de_la_politique_des_versions, E).

texte_d_entree(T, S) :-
    must_be(ground, T),
    ( string(T) -> S = T ; atom(T) -> atom_string(T, S) ; format(string(S), "~q", [T]) ).

% les listes fermées de la 1.10
regimes_d_identite(["sans_objet", "classes_distinctes", "coreference_comprise"]).
classes_de_categorie([etabli, conditionnel_qualifie, exploratoire_non_qualifie, hors_categorie]).
natures_de_strate([inventaire_mot_egal, designation, lien_non_atteste_mot_partage]).
etats_de_version(["absente", "contredite", "non_formalisee", "formalisee"]).

% 1.9 (I-3) : versions.politique : la politique d'approbation des familles : {identifiant, empreinte, familles} ; null avec la baseline
% (elle n'a pas de familles). Obligatoire pour le noyau, ligne en erreur comprise. L'identifiant et les empreintes sont recalculés à
% partir de la liste : une politique dont ils ne dérivent pas est refusée. 1.10 : chaque famille porte regime_identite, et la politique
% porte `strates` et `versions_attestees` ; l'empreinte les couvre tous.
c_politique(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> X \== null, err(Ch, "la baseline n'a pas de politique : null attendu", E)
    ;   champs_de_la_politique(D, Champs), objet(Ch, X, Champs, [], E)
    ;   enfant(Ch, X, identifiant, t_chaine, E)
    ;   enfant(Ch, X, empreinte, t_sha256, E)
    ;   enfant(Ch, X, familles, t_liste(c_famille(D)), E)
    ;   depuis_1_10(D), enfant(Ch, X, strates, t_liste(c_strate), E)
    ;   depuis_1_10(D), enfant(Ch, X, versions_attestees, t_liste(c_entree_de_version), E)
    ;   identite_de_la_politique_lue(D, Ch, X, E)
    ).
champs_de_la_politique(D, Champs) :-
    ( depuis_1_10(D) -> Champs = [identifiant, empreinte, familles, strates, versions_attestees]
    ; Champs = [identifiant, empreinte, familles] ).
% une famille ou une strate mal formée (déjà dite ci-dessus) interdit le recalcul : l'erreur de forme suffit à refuser le document
identite_de_la_politique_lue(D, Ch, X, E) :-
    noeud(X, familles, Fs), is_list(Fs), maplist(entree_de_famille_lue(D), Fs, Es),
    (   depuis_1_10(D)
    ->  noeud(X, strates, Ss0), is_list(Ss0), maplist(strate_lue, Ss0, Ss),
        noeud(X, versions_attestees, Vs0), is_list(Vs0), maplist(entree_de_version_lue, Vs0, Vs)
    ;   Ss = [], Vs = []
    ),
    identite_de_politique(Es, Ss, Vs, Id, H, Hs),
    (   sort(Es, Triees), Triees \== Es,
        sous(Ch, familles, C), err(C, "familles dans l'ordre standard des termes et sans doublon attendues : la liste que l'empreinte décrit", E)
    ;   findall(I, member(strate(I, _, _, _, _, _, _), Ss), Ids), sort(Ids, IdsTries), IdsTries \== Ids,
        sous(Ch, strates, C), err(C, "strates triées par identifiant et sans doublon attendues", E)
    ;   sort(Vs, VsTriees), VsTriees \== Vs,
        sous(Ch, versions_attestees, C),
        err(C, "entrées dans l'ordre standard des termes et sans doublon attendues : la liste que l'empreinte décrit", E)
    ;   noeud(X, identifiant, Id0), Id0 \== Id,
        sous(Ch, identifiant, C), format(string(M), "identifiant ~s attendu d'après la liste des familles", [Id]), err(C, M, E)
    ;   noeud(X, empreinte, H0), H0 \== H,
        sous(Ch, empreinte, C), format(string(M), "empreinte ~s attendue d'après la liste des familles", [H]), err(C, M, E)
    ;   nth1(N, Fs, F), nth1(N, Hs, HF), noeud(F, empreinte, HF0), HF0 \== HF,
        sous(Ch, familles, C0), sous(C0, N, C1), sous(C1, empreinte, C),
        format(string(M), "empreinte ~s attendue d'après la signature et la langue", [HF]), err(C, M, E)
    ).
entree_de_famille_lue(D, F, Entree) :-
    noeud(F, signature, Sig), string(Sig), noeud(F, langue, L), string(L), atom_string(LQ, L),
    (   depuis_1_10(D)
    ->  noeud(F, regime_identite, R), string(R), regimes_d_identite(Rs), memberchk(R, Rs), atom_string(Regime, R),
        ( Regime == sans_objet -> Entree = famille_justifiee(Sig, LQ) ; Entree = famille_justifiee(Sig, LQ, Regime) )
    ;   Entree = famille_justifiee(Sig, LQ)
    ).
% 1.10 : une entrée de versions.politique.versions_attestees : une attestation {signature, langue, notations, qualification} ou une
% exclusion {notation, langue, source}
entree_de_version_lue(X, Entree) :-
    (   noeud(X, signature, Sig)
    ->  noeud(X, langue, L), noeud(X, notations, Ns), noeud(X, qualification, Q),
        noeud(Q, id, Id), noeud(Q, date, Date), noeud(Q, reference, Ref),
        maplist(string, [Sig, L, Id, Date, Ref]), is_list(Ns), maplist(string, Ns),
        Entree = version_attestee(Sig, L, notations(Ns), qualification(Id, Date, Ref))
    ;   noeud(X, notation, N), noeud(X, langue, L), noeud(X, source, S), maplist(string, [N, L, S]),
        Entree = version_exclue(N, L, S)
    ).
c_entree_de_version(Ch, X, E) :-
    (   is_dict(X), get_dict(signature, X, _)
    ->  (   objet(Ch, X, [signature, langue, notations, qualification], [], E)
        ;   member(K, [signature, langue]), enfant(Ch, X, K, t_chaine, E)
        ;   enfant(Ch, X, notations, c_population_de_version, E)
        ;   enfant(Ch, X, qualification, c_qualification_de_version, E)
        )
    ;   (   objet(Ch, X, [notation, langue, source], [], E)
        ;   member(K, [notation, langue, source]), enfant(Ch, X, K, t_chaine, E)
        )
    ).
% la population d'une attestation : liste non vide de chaînes non vides, strictement croissante
c_population_de_version(Ch, X, E) :-
    (   X == [] -> err(Ch, "liste non vide attendue", E)
    ;   t_liste(t_chaine, Ch, X, E)
    ;   is_list(X), sort(X, Tries), Tries \== X, err(Ch, "notations triées et sans doublon attendues", E)
    ).
c_qualification_de_version(Ch, X, E) :-
    (   objet(Ch, X, [id, date, reference], [], E)
    ;   member(K, [id, date, reference]), enfant(Ch, X, K, t_chaine, E)
    ).
c_famille(D, Ch, X, E) :-
    ( depuis_1_10(D) -> Champs = [signature, langue, empreinte, regime_identite] ; Champs = [signature, langue, empreinte] ),
    (   objet(Ch, X, Champs, [], E)
    ;   enfant(Ch, X, signature, t_chaine, E)
    ;   enfant(Ch, X, langue, t_chaine, E)
    ;   enfant(Ch, X, empreinte, t_sha256, E)
    ;   depuis_1_10(D), regimes_d_identite(Rs), enfant(Ch, X, regime_identite, t_vocabulaire_chaines(Rs), E)
    ).
strate_lue(S, strate(Id, Lq, Sig, Natures, Niveau, Mesure, versions(K, B, R))) :-
    maplist(noeud(S), [id, langue, signature, natures, niveau, mesure, versions], [Id, Lq, Sig, Ns, Niveau, Mesure, V]),
    maplist(string, [Id, Lq, Sig, Niveau, Mesure]),
    is_list(Ns), maplist(string, Ns), maplist(atom_string, Natures, Ns),
    maplist(noeud(V), [k, base, regles], [K, B, R]), maplist(string, [K, B, R]).
c_strate(Ch, X, E) :-
    (   objet(Ch, X, [id, langue, signature, natures, niveau, mesure, versions], [], E)
    ;   member(K, [id, langue, signature, mesure]), enfant(Ch, X, K, t_chaine, E)
    ;   enfant(Ch, X, niveau, t_vocabulaire_chaines(["A", "B"]), E)
    ;   enfant(Ch, X, natures, c_natures_de_strate, E)
    ;   enfant(Ch, X, versions, c_versions_de_strate, E)
    ).
c_natures_de_strate(Ch, X, E) :-
    natures_de_strate(Ns), maplist(atom_string, Ns, Vs),
    (   X == [] -> err(Ch, "liste non vide attendue", E)
    ;   t_liste(t_vocabulaire_chaines(Vs), Ch, X, E)
    ;   is_list(X), sort(X, Tries), Tries \== X, err(Ch, "natures triées et sans doublon attendues", E)
    ).
c_versions_de_strate(Ch, X, E) :-
    (   objet(Ch, X, [k, base, regles], [], E)
    ;   member(K, [k, base, regles]), enfant(Ch, X, K, t_chaine, E)
    ).
t_sha256(Ch, X, E) :-
    \+ ( string(X), string_concat("sha256:", H, X), string_length(H, 64), string_codes(H, Cs),
          forall(member(C, Cs), code_type(C, xdigit(_))) ),
    err(Ch, "empreinte « sha256:HEX » attendue (64 chiffres)", E).

% 1.7 : versions.rangs (la fusion des deux passes) : {passe_1, passe_2, necessaires_interrompues_rang_2} : la version de K de chaque
% passe (passe_2 null sans passe 2), et le second compte des nécessaires interrompues (obligatoire : F5)
c_rangs_fusionnes(Ch, X, E) :-
    (   objet(Ch, X, [passe_1, passe_2, necessaires_interrompues_rang_2], [], E)
    ;   enfant(Ch, X, passe_1, t_chaine, E)
    ;   enfant(Ch, X, passe_2, t_chaine_ou_nul, E)
    ;   enfant(Ch, X, necessaires_interrompues_rang_2, entier_positif_ou_nul, E)
    ).
% le second compte des nécessaires interrompues : 0 pour un document non fusionné (il n'en a qu'un). Dans un document fusionné, celui
% qu'il écrit ; absent ou mal typé, pas de valeur : le prédicat échoue (c_rangs_fusionnes refuse le document).
necessaires_du_rang_2(D, N) :-
    (   noeud(D, versions, V), noeud(V, rangs, R)
    ->  noeud(R, necessaires_interrompues_rang_2, N), integer(N), N >= 0
    ;   N = 0
    ).

% langues : null avec la baseline ; {texte, requete} avec noyau-0.4 (deux chaînes dans un document, deux listes dans le manifeste) ;
% une ligne en erreur peut l'ignorer (null)
c_langues(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> X \== null, err(Ch, "la baseline n'a pas de langue de requête : null attendu", E)
    ;   X == null -> ( get_dict(erreur, D, Er), Er \== null -> fail ; err(Ch, "objet attendu", E) )
    ;   objet(Ch, X, [texte, requete], [], E)
    ;   member(K, [texte, requete]), enfant(Ch, X, K, c_langue_ou_liste(D), E)
    ).
c_langue_ou_liste(D, Ch, X, E) :-
    langues(Ls), findall(S, ( member(L, Ls), atom_string(L, S) ), Vs),
    (   get_dict(entree, D, _)                 % le manifeste : la liste des langues des documents
    ->  t_liste(t_vocabulaire_chaines(Vs), Ch, X, E)
    ;   t_vocabulaire_chaines(Vs, Ch, X, E)
    ).

% versions.preference : {politique, version, index} ; index : null (historique), ou l'index lu (fichier, sha256, définition, code, convention,
% ressources, paramètres ; perime : présent seulement si la dérogation OEDIPAMAAS_INDEX_PERIME=accepter l'a servi)
c_preference(Ch, X, E) :-
    (   objet(Ch, X, [politique, version, index], [], E)
    ;   enfant(Ch, X, politique, t_chaine, E)
    ;   enfant(Ch, X, version, t_entier_pos, E)
    ;   enfant(Ch, X, index, c_index_rangs, E)
    ;   is_dict(X), get_dict(politique, X, P), get_dict(index, X, I), index_incoherent(P, I, Msg), err(Ch, Msg, E)
    ).
% la politique `historique` n'a pas d'index ; toute autre en a un (une politique à données). La cohérence est contrôlée ici.
index_incoherent("historique", I, "la politique historique n'a pas d'index : null attendu") :- I \== null.
index_incoherent(P, null, "une politique autre que historique porte son index : objet attendu") :- P \== "historique".

c_index_rangs(Ch, X, E) :-
    (   X == null -> fail
    ;   objet(Ch, X, [fichier, sha256, definition, code, convention_noeuds, ressources, parametres], [perime], E)
    ;   enfant(Ch, X, fichier, t_chaine, E)
    ;   enfant(Ch, X, sha256, t_chaine, E)
    ;   enfant(Ch, X, definition, t_entier_pos, E)
    ;   enfant(Ch, X, code, t_chaine_ou_nul, E)
    ;   enfant(Ch, X, convention_noeuds, t_chaine, E)
    ;   enfant(Ch, X, ressources, t_liste(c_ressource_rangs), E)
    ;   enfant(Ch, X, parametres, c_objet_libre, E)
    ;   enfant(Ch, X, perime, t_chaine, E)
    ).
c_ressource_rangs(Ch, X, E) :-
    (   objet(Ch, X, [nom, version, sha256, fichiers], [], E)
    ;   enfant(Ch, X, nom, t_chaine, E)
    ;   enfant(Ch, X, version, t_chaine, E)
    ;   enfant(Ch, X, sha256, t_chaine, E)
    ;   enfant(Ch, X, fichiers, t_liste(c_fichier_rangs), E)
    ).
c_fichier_rangs(Ch, X, E) :-
    (   objet(Ch, X, [nom, sha256], [], E)
    ;   enfant(Ch, X, nom, t_chaine, E)
    ;   enfant(Ch, X, sha256, t_chaine, E)
    ).
% les paramètres de construction de l'index : un objet dont la forme est celle de la définition de l'index (en-tête de rangs_sens.pl)
c_objet_libre(Ch, X, E) :- \+ is_dict(X), err(Ch, "objet attendu", E).

versions_noyau(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> t_chaine_ou_nul(Ch, X, E)
    ;   t_chaine(Ch, X, E)
    ).

% les réglages : le délai, le budget et la garde sont toujours donnés ; la garde vaut 2 * delai_ms + 5000 (4e précision) ;
% les autres réglages qui changent la sortie (E10) sont facultatifs
c_reglages(Ch, R, E) :-
    objet(Ch, R, [refonte, genre_par_defaut, surete, budget, delai_ms, garde_ms, delai_doux], [ancrage, sans_sens, sens_en, index_perime, experience, figuration, variantes_fr], E).
c_reglages(Ch, R, E) :- enfant(Ch, R, delai_doux, c_delai_doux, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, refonte, t_bool, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, genre_par_defaut, genre_ch, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, surete, t_liste_chaines, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, budget, t_entier_pos, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, delai_ms, t_entier_pos, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, garde_ms, t_entier_pos, E).
c_reglages(Ch, R, E) :-
    is_dict(R), get_dict(delai_ms, R, Dl), integer(Dl), Dl >= 1, get_dict(garde_ms, R, G), integer(G),
    garde_ms(Dl, Attendue), G =\= Attendue, sous(Ch, garde_ms, C),
    format(string(M), "la garde vaut 2 * delai_ms + 5000 (~w attendu)", [Attendue]), err(C, M, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, ancrage, t_chaine, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, sans_sens, t_bool, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, sens_en, t_chaine, E).
% index_perime : présent seulement si la commande a servi un index que le code chargé n'a pas compilé (OEDIPAMAAS_INDEX_PERIME=accepter) ;
% la chaîne dit pourquoi (oedipamaas.pl, controler_index_requetes/1)
c_reglages(Ch, R, E) :- enfant(Ch, R, index_perime, t_chaine, E).
% experience : présent seulement si la commande a reçu --experience (expérience du lecteur, désactivée par défaut) ; le nom de l'expérience
c_reglages(Ch, R, E) :- enfant(Ch, R, experience, t_vocabulaire_chaines(["passe_narratif"]), E).
% figuration : présent seulement si la commande a reçu --figuration ; les règles demandées, sans doublon
c_reglages(Ch, R, E) :- enfant(Ch, R, figuration, c_regles_figuration, E).
% variantes_fr : présent seulement si OEDIPAMAAS_VARIANTES_FR=1 (le repli des variantes d'orthographe françaises, désactivé par défaut)
c_reglages(Ch, R, E) :- enfant(Ch, R, variantes_fr, t_bool, E).
c_regles_figuration(Ch, X, E) :-
    (   X == [] -> err(Ch, "liste non vide attendue", E)
    ;   t_liste_chaines_distinctes(Ch, X, E)
    ;   t_liste(t_vocabulaire_chaines(["f1", "f2", "f3", "f4", "f5"]), Ch, X, E)
    ).
genre_ch(Ch, X, E) :- genres(Gs), t_vocabulaire(Gs, Ch, X, E).
% le délai doux : transmis au noyau (échéance de satisfaire_lot/5), ou aucun (la baseline : interruption dure)
c_delai_doux(Ch, X, E) :- t_vocabulaire_chaines(["noyau", "aucun"], Ch, X, E).

c_interruption(Ch, X, E) :-
    (   objet(Ch, X, [cause, phase], [], E)
    ;   enfant(Ch, X, cause, c_cause, E)
    ;   enfant(Ch, X, phase, c_phase, E)
    ).
c_cause(Ch, X, E) :- causes_interruption(Cs), t_vocabulaire(Cs, Ch, X, E).

% 1.3 : l'interruption diagnostique : {cause, necessaires_interrompues} : le nombre de codes (sans_suffisante compris) dont la condition
% nécessaire est interrompue ; elle ne dit rien de la complétude décisionnelle
c_interruption_diagnostique(Ch, X, E) :-
    (   objet(Ch, X, [cause, necessaires_interrompues], [], E)
    ;   enfant(Ch, X, cause, c_cause, E)
    ;   enfant(Ch, X, necessaires_interrompues, entier_positif_ou_nul, E)
    ).
c_phase(Ch, X, E) :- phases_interruption(Ps), t_vocabulaire(Ps, Ch, X, E).

c_erreur(Ch, X, E) :-
    X \== null,
    (   objet(Ch, X, [code, champ, message], [], E)
    ;   enfant(Ch, X, code, c_code_erreur, E)
    ;   enfant(Ch, X, champ, t_chaine_ou_nul, E)
    ;   enfant(Ch, X, message, t_chaine, E)
    ;   noeud(X, code, "delai_depasse"), noeud(X, champ, Cp), Cp \== null,
        sous(Ch, champ, Cc), err(Cc, "pour delai_depasse, le champ de l'erreur est nul", E)
    ).
c_code_erreur(Ch, X, E) :- codes_d_erreur(Cs), t_vocabulaire(Cs, Ch, X, E).

c_diagnostic(D, Ch, X, E) :-
    X \== null,
    (   depuis_1_1(D)
    ->  (   objet(Ch, X, [sans_suffisante, preuves_avant_interruption], [], E)
        ;   enfant(Ch, X, sans_suffisante, sans_suffisante_ou_nul(D), E)
        ;   enfant(Ch, X, preuves_avant_interruption, c_preuves_avant_interruption(D), E)
        )
    ;   objet(Ch, X, [sans_suffisante], [], E)
    ;   enfant(Ch, X, sans_suffisante, sans_suffisante_ou_nul(D), E)
    ).
% NOYAU 0.4, Q3 : les preuves conditionnelles trouvées avant une interruption, code par code, vérifiées, avec la mention « calcul
% incomplet », hors de `codes`, de tout statut et de toute mesure. null : indisponible (le moteur ne les expose pas) ; [] : aucune
% (un document complet n'a rien interrompu : toujours [])
c_preuves_avant_interruption(D, Ch, X, E) :-
    (   X == null -> ( \+ interrompu(D) -> err(Ch, "null seulement dans un document interrompu : un document complet n'a rien interrompu ([])", E) ; fail )
    ;   \+ is_list(X) -> err(Ch, "liste ou null attendus", E)
    ;   X \== [], \+ interrompu(D) -> err(Ch, "un document complet n'a aucune preuve avant interruption", E)
    ;   nth1(I, X, Ent), sous(Ch, I, Ci), c_entree_avant_interruption(D, Ci, Ent, E)
    ).
c_entree_avant_interruption(D, Ch, X, E) :-
    (   objet(Ch, X, [notation, mention, preuves], [], E)
    ;   enfant(Ch, X, notation, t_chaine, E)
    ;   enfant(Ch, X, mention, c_mention, E)
    ;   enfant(Ch, X, preuves, c_preuves_interrompues(D), E)
    ;   depuis_1_11(D), noeud(X, notation, N), noeud(X, preuves, Ps), is_list(Ps), sous(Ch, preuves, C),
        coherence_notation_du_meme_sens(N, C, Ps, E)
    ).
c_mention(Ch, X, E) :- mention_calcul_incomplet(M), X \== M, err(Ch, "la mention « calcul incomplet » est exigée, telle quelle", E).
c_preuves_interrompues(D, Ch, X, E) :-
    (   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   X == [] -> err(Ch, "au moins une preuve", E)
    ;   t_liste(c_preuve(D), Ch, X, E)
    ).
% ce qu'un document interrompu n'a pas pu calculer est null, et non [] (5e précision)
sans_suffisante_ou_nul(D, Ch, X, E) :-
    (   X == null -> ( \+ interrompu(D) -> err(Ch, "null seulement dans un document interrompu", E) ; fail )
    ;   X == [], interrompu(D) -> err(Ch, "un document interrompu n'a pas pu calculer sans_suffisante : null, et non [] (5e précision)", E)
    ;   t_liste_chaines(Ch, X, E)
    ).
interrompu(D) :- noeud(D, interruption, I), I \== null.

c_couts(D, Ch, X, E) :-
    phases_couts(Ps),
    (   objet(Ch, X, Ps, [autres], E)
    ;   member(P, [autres|Ps]), enfant(Ch, X, P, cout_phase(D), E)
    ).
% un coût est un nombre en millisecondes ; null seulement pour une phase que le chemin historique n'a pas
cout_phase(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> t_nombre_ou_nul(Ch, X, E) ; t_nombre(Ch, X, E) ).

% la baseline : ses trois listes, telles que l'ancienne commande les écrivait (ou son erreur)
c_historique(D, Ch, X, E) :-
    (   raisonneur_noyau(D) -> err(Ch, "champ réservé au raisonneur historique", E)
    ;   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(erreur, X, _) -> fail
    ;   member(K, [etablis, candidats, contredits]),
        (   \+ get_dict(K, X, _) -> sous(Ch, K, C), err(C, "champ obligatoire absent", E)
        ;   get_dict(K, X, L), \+ is_list(L) -> sous(Ch, K, C), err(C, "liste attendue", E)
        )
    ).

% --- Les codes ---------------------------------------------------------------------------------------------------------

% un document en erreur n'a aucun code : codes absent, null ou vide
c_codes(D, Ch, X, E) :-
    (   X == null -> fail
    ;   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   get_dict(erreur, D, Er), Er \== null, X \== [] -> err(Ch, "un document en erreur n'a aucun code", E)
    ;   get_dict(raisonneur, D, "historique-t1t2"), X \== [] -> err(Ch, "le chemin historique laisse codes vide", E)
    ;   nth1(I, X, C), sous(Ch, I, Ci), un_code(D, Ci, C, E)
    ;   nth1(I, X, C), noeud(C, notation, N), nth1(J, X, C2), J < I, noeud(C2, notation, N),
        sous(Ch, I, Ci), sous(Ci, notation, Cn), err(Cn, "un code apparaît une seule fois par document (E6)", E)
    ).

un_code(D, Ch, C, E) :-
    ( depuis_1_9(D) -> Perimetre = [perimetre_appui] ; Perimetre = [] ),
    (   depuis_1_10(D)
    ->  objet(Ch, C, [notation, satisfaction, compilation, qualification, exploitabilite, hypotheses, complet,
                      raisons_non_etablissement, usage, complet_diagnostic, categorie, versions_libelle], Perimetre, E)
    ;   depuis_1_3(D)
    ->  objet(Ch, C, [notation, satisfaction, compilation, qualification, exploitabilite, hypotheses, complet,
                      raisons_non_etablissement, usage, complet_diagnostic], Perimetre, E)
    ;   depuis_1_2(D)
    ->  objet(Ch, C, [notation, satisfaction, compilation, qualification, exploitabilite, hypotheses, complet,
                      raisons_non_etablissement, usage], [], E)
    ;   objet(Ch, C, [notation, satisfaction, compilation, qualification, exploitabilite, hypotheses, complet,
                      raisons_non_etablissement], [], E)
    ).
un_code(D, Ch, C, E) :- depuis_1_2(D), enfant(Ch, C, usage, c_usage(D), E).
un_code(D, Ch, C, E) :- depuis_1_10(D), enfant(Ch, C, categorie, c_categorie, E).
un_code(D, Ch, C, E) :- depuis_1_10(D), enfant(Ch, C, versions_libelle, nul_ou(t_liste(c_etat_de_version)), E).
un_code(_, Ch, C, E) :- enfant(Ch, C, notation, t_chaine, E).
un_code(D, Ch, C, E) :- enfant(Ch, C, satisfaction, c_satisfaction(D), E).
un_code(_, Ch, C, E) :- enfant(Ch, C, compilation, c_compilation, E).
un_code(D, Ch, C, E) :- enfant(Ch, C, qualification, c_qualification_code(D), E).
un_code(_, Ch, C, E) :- enfant(Ch, C, exploitabilite, c_exploitabilite, E).
un_code(D, Ch, C, E) :- enfant(Ch, C, hypotheses, t_liste(c_hypothese(D)), E).
un_code(_, Ch, C, E) :- enfant(Ch, C, complet, t_bool, E).
un_code(D, Ch, C, E) :- depuis_1_3(D), enfant(Ch, C, complet_diagnostic, t_bool, E).
un_code(_, Ch, C, E) :- enfant(Ch, C, raisons_non_etablissement, t_liste(c_raison), E).
un_code(D, Ch, C, E) :- depuis_1_9(D), enfant(Ch, C, perimetre_appui, c_perimetre_appui, E).
un_code(D, Ch, C, E) :- depuis_1_9(D), coherence_perimetre_du_code(D, Ch, C, E).
un_code(D, Ch, C, E) :-
    depuis_1_11(D), noeud(C, notation, N), preuves_du(C, Ps), sous(Ch, satisfaction, Cs), sous(Cs, preuves, Cp),
    coherence_notation_du_meme_sens(N, Cp, Ps, E).
un_code(D, Ch, C, E) :- coherence_code(D, Ch, C, E).

c_satisfaction(D, Ch, S, E) :-
    (   depuis_1_3(D) -> objet(Ch, S, [statut, necessaire, necessaire_etat, preuves], [], E)
    ;   objet(Ch, S, [statut, necessaire, preuves], [], E)
    ).
c_satisfaction(_, Ch, S, E) :- enfant(Ch, S, statut, c_statut, E).
% la condition nécessaire : booléen, ou null quand la requête n'en a pas (sans objet) ; 1.3 : ou dont le calcul est interrompu sans
% conclusion, ou qui est mal formée (necessaire_etat les distingue)
c_satisfaction(_, Ch, S, E) :- enfant(Ch, S, necessaire, nul_ou(t_bool), E).
c_satisfaction(D, Ch, S, E) :- depuis_1_3(D), enfant(Ch, S, necessaire_etat, c_necessaire_etat, E).
c_satisfaction(D, Ch, S, E) :- enfant(Ch, S, preuves, t_liste(c_preuve(D)), E).
% 1.3 : l'état de la condition nécessaire d'un code : absente (aucune requête nécessaire), calculee (calcul complet), interrompue (calcul
% arrêté avant la fin, quelle que soit la valeur), mal_formee (non calculée : pas une interruption)
etats_de_la_necessaire(["absente", "calculee", "interrompue", "mal_formee"]).
c_necessaire_etat(Ch, X, E) :- etats_de_la_necessaire(Vs), t_vocabulaire_chaines(Vs, Ch, X, E).
c_statut(Ch, X, E) :- statuts_noyau(Ss), t_vocabulaire(Ss, Ch, X, E).

c_preuve(D, Ch, P, E) :-
    (   depuis_1_11(D)
    ->  objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme, appui_lexical, rang,
                      temoins, type_preuve, sans_lien_lexical, identites, meme_sens_suppose], [], E)
    ;   depuis_1_10(D)
    ->  objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme, appui_lexical, rang,
                      temoins, type_preuve, sans_lien_lexical, identites], [], E)
    ;   depuis_1_9(D)
    ->  objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme, appui_lexical, rang,
                      temoins, type_preuve, sans_lien_lexical], [], E)
    ;   depuis_1_7(D)
    ->  objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme, appui_lexical, rang], [], E)
    ;   depuis_1_2(D)
    ->  objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme, appui_lexical], [], E)
    ;   objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme], [], E)
    ).
c_preuve(D, Ch, P, E) :- depuis_1_2(D), enfant(Ch, P, appui_lexical, c_classe_de_preuve, E).
c_preuve(D, Ch, P, E) :- depuis_1_7(D), enfant(Ch, P, rang, c_rang, E).
c_preuve(D, Ch, P, E) :- depuis_1_9(D), enfant(Ch, P, temoins, t_liste(c_temoin), E).
c_preuve(D, Ch, P, E) :- depuis_1_9(D), enfant(Ch, P, type_preuve, nul_ou(c_type_de_preuve), E).
c_preuve(D, Ch, P, E) :- depuis_1_9(D), enfant(Ch, P, sans_lien_lexical, t_bool, E).
c_preuve(D, Ch, P, E) :- depuis_1_9(D), coherence_temoins(Ch, P, E).
c_preuve(D, Ch, P, E) :- depuis_1_9(D), perimetre_sans_option(D, Ch, P, E).
c_preuve(D, Ch, P, E) :- depuis_1_10(D), enfant(Ch, P, identites, t_liste(c_identite), E).
c_preuve(D, Ch, P, E) :- depuis_1_11(D), enfant(Ch, P, meme_sens_suppose, t_liste(c_meme_sens), E).
c_preuve(D, Ch, P, E) :- depuis_1_11(D), coherence_meme_sens(D, Ch, P, E).
c_preuve(_, Ch, P, E) :- enfant(Ch, P, verificateur, c_verdict, E).
c_preuve(_, Ch, P, E) :- enfant(Ch, P, referents, c_referents, E).
c_preuve(_, Ch, P, E) :- enfant(Ch, P, belnap, c_belnap, E).
c_preuve(_, Ch, P, E) :- enfant(Ch, P, derivation, c_signes, E).
c_preuve(_, Ch, P, E) :- enfant(Ch, P, certification, c_signes, E).
c_preuve(D, Ch, P, E) :- enfant(Ch, P, hypotheses, t_liste(c_hypothese(D)), E).
c_preuve(_, Ch, P, E) :- enfant(Ch, P, terme, t_chaine, E).
% une certification positive vraie suppose une dérivation positive vraie et la valeur V
c_preuve(_, Ch, P, E) :-
    noeud(P, certification, Ce), noeud(Ce, positive, true),
    (   noeud(P, derivation, De), noeud(De, positive, Dp), Dp \== true
    ->  Motif = "une certification positive vraie suppose une dérivation positive vraie"
    ;   noeud(P, belnap, B), B \== "V"
    ->  Motif = "une certification positive vraie suppose la valeur de Belnap V"
    ),
    sous(Ch, 'certification/positive', C), err(C, Motif, E).
% le verdict du vérificateur de la preuve (5e précision) : certification.positive vrai exige « accepte » ; une preuve rejetée
% a C+ faux ; une preuve de code n'est jamais une réfutation (C- vrai : L6)
c_preuve(_, Ch, P, E) :-
    noeud(P, certification, Ce), noeud(Ce, positive, true), noeud(P, verificateur, V), V \== "accepte",
    sous(Ch, 'certification/positive', C), err(C, "une certification positive vraie exige verificateur: accepte", E).
c_preuve(_, Ch, P, E) :-
    noeud(P, certification, Ce), noeud(Ce, negative, true),
    sous(Ch, 'certification/negative', C),
    err(C, "une réfutation va dans ecartes, jamais dans les preuves d'un code (L6)", E).
% 1.11 (docs/HYPOTHESE_MEME_SENS.md, § 2) : un élément de meme_sens_suppose, schéma fermé
c_meme_sens(Ch, X, E) :-
    langues(Ls),
    (   objet(Ch, X, [mot, langue, texte, libelle, enonce], [], E)
    ;   member(K, [mot, enonce]), enfant(Ch, X, K, t_chaine, E)
    ;   enfant(Ch, X, langue, t_vocabulaire(Ls), E)
    ;   enfant(Ch, X, texte, c_texte_du_meme_sens, E)
    ;   enfant(Ch, X, libelle, c_libelle_du_meme_sens, E)
    ).
c_texte_du_meme_sens(Ch, X, E) :-
    (   objet(Ch, X, [referent, champ, debut, fin, forme], [], E)
    ;   enfant(Ch, X, referent, t_chaine, E)
    ;   enfant(Ch, X, champ, nul_ou(t_vocabulaire_chaines(["description", "texte"])), E)
    ;   member(K, [debut, fin]), enfant(Ch, X, K, nul_ou(entier_positif_ou_nul), E)
    ;   enfant(Ch, X, forme, nul_ou(t_chaine), E)
    ).
c_libelle_du_meme_sens(Ch, X, E) :-
    (   objet(Ch, X, [notation, atome], [], E)
    ;   member(K, [notation, atome]), enfant(Ch, X, K, t_chaine, E)
    ).
% 1.11 (§ 3) : un élément par témoin mot_egal, dans le même ordre, chacun égal à son témoin ; la langue est celle de la requête ;
% l'énoncé est recalculé. La notation est contrôlée avec le code ou l'entrée du diagnostic (coherence_notation_du_meme_sens/4).
% L'égalité avec le témoin porte la nullité commune de champ, debut, fin et forme (coherence_temoin/3)
coherence_meme_sens(_, Ch, P, E) :-
    noeud(P, temoins, Ts), is_list(Ts), noeud(P, meme_sens_suppose, Ms), is_list(Ms), sous(Ch, meme_sens_suppose, C),
    include(temoin_mot_egal, Ts, Egaux),
    (   \+ same_length(Egaux, Ms)
    ->  err(C, "un élément par témoin mot_egal, dans l'ordre de temoins, et aucun autre", E)
    ;   nth1(I, Egaux, T), nth1(I, Ms, M), sous(C, I, Ci), ecart_au_temoin(Ci, M, T, E)
    ).
coherence_meme_sens(D, Ch, P, E) :-
    noeud(P, meme_sens_suppose, Ms), is_list(Ms), nth1(I, Ms, M), sous(Ch, meme_sens_suppose, C), sous(C, I, Ci),
    (   noeud(M, langue, L), \+ ( noeud(D, versions, V), noeud(V, langues, Ls), noeud(Ls, requete, L) )
    ->  sous(Ci, langue, Cl), err(Cl, "la langue de la requête (versions.langues.requete) est attendue", E)
    ;   noeud(M, mot, Mot), string(Mot), noeud(M, langue, L), string(L), noeud(M, libelle, Lib), noeud(Lib, notation, N), string(N),
        noeud(M, enonce, En), enonce_meme_sens(Mot, L, N, Attendu), En \== Attendu,
        sous(Ci, enonce, Ce), err(Ce, "l'énoncé de l'hypothèse de même sens est exigé, tel quel (mot, langue, notation)", E)
    ;   noeud(M, mot, Mot), string(Mot), noeud(M, libelle, Lib), noeud(Lib, atome, A), string(A), \+ mot_de_l_atome(A, Mot),
        sous(Ci, mot, Cm), err(Cm, "le mot de l'atome du libellé est attendu", E)
    ).
% mot_de_l_atome(+Texte, -Mot) : le mot d'un atome lexical écrit (libelle.atome) ; échoue si le texte ne se lit pas comme un tel atome
mot_de_l_atome(Texte, Mot) :-
    catch(term_string(A, Texte), error(syntax_error(_), _), fail),
    nonvar(A), mot_d_un_atome(A, W), atom(W), atom_string(W, Mot).
mot_d_un_atome(type(_, W), W).
mot_d_un_atome(genre(W), W).
mot_d_un_atome(propriete(_, W), W).
mot_d_un_atome(evenement(_, W), W).
mot_d_un_atome(relation(_, W, _), W).
temoin_mot_egal(T) :- noeud(T, type_appui, "mot_egal").
% les champs d'un élément repris du témoin : (partie de l'élément, champ de la partie, champ du témoin)
champ_repris_du_temoin(texte, referent, referent).
champ_repris_du_temoin(texte, champ, champ).
champ_repris_du_temoin(texte, debut, debut).
champ_repris_du_temoin(texte, fin, fin).
champ_repris_du_temoin(texte, forme, mot).
champ_repris_du_temoin(libelle, atome, atome).
ecart_au_temoin(Ch, M, T, E) :-
    champ_repris_du_temoin(Partie, K, Kt), noeud(M, Partie, X), noeud(X, K, V), noeud(T, Kt, Vt), V \== Vt,
    sous(Ch, Partie, C0), sous(C0, K, C), err(C, "égal au témoin mot_egal de même rang", E).
coherence_notation_du_meme_sens(N, Ch, Ps, E) :-
    nth1(I, Ps, P), noeud(P, meme_sens_suppose, Ms), is_list(Ms), nth1(J, Ms, M), noeud(M, libelle, Lib),
    noeud(Lib, notation, N2), N2 \== N,
    sous(Ch, I, C0), sous(C0, meme_sens_suppose, C1), sous(C1, J, C2), sous(C2, 'libelle/notation', C),
    err(C, "la notation du code (ou de l'entrée du diagnostic) est attendue", E).
% 1.9 : un témoin : ce que la preuve cite, ou null avec sa raison ; champ, debut, fin et mot vont ensemble (raison si et seulement s'ils
% sont null) ; raison_type si et seulement si type_appui est null
types_d_appui(["mot_egal", "chemin_de_sens", "couverture", "designation", "alias", "egalite"]).
% « contrainte » est un type d'appui d'un témoin, jamais un type de preuve
types_d_appui_d_un_temoin(["contrainte"|Ts]) :- types_d_appui(Ts).
c_type_de_preuve(Ch, X, E) :- types_d_appui(Ts), t_vocabulaire_chaines(["mixte"|Ts], Ch, X, E).
c_temoin(Ch, X, E) :-
    (   objet(Ch, X, [atome, referent, assertion, champ, debut, fin, mot, portee, type_appui, raison, raison_type], [perimetre], E)
    ;   enfant(Ch, X, perimetre, c_valeur_de_perimetre, E)
    ;   enfant(Ch, X, atome, t_chaine, E)
    ;   member(K, [referent, assertion, mot, raison, raison_type]), enfant(Ch, X, K, nul_ou(t_chaine), E)
    ;   enfant(Ch, X, champ, nul_ou(t_vocabulaire_chaines(["description", "texte"])), E)
    ;   member(K, [debut, fin]), enfant(Ch, X, K, nul_ou(entier_positif_ou_nul), E)
    ;   enfant(Ch, X, portee, nul_ou(c_portee_du_temoin), E)
    ;   types_d_appui_d_un_temoin(Ts), enfant(Ch, X, type_appui, nul_ou(t_vocabulaire_chaines(Ts)), E)
    ;   coherence_temoin(Ch, X, E)
    ).
coherence_temoin(Ch, X, E) :-
    is_dict(X), get_dict(champ, X, C), get_dict(debut, X, D), get_dict(fin, X, F), get_dict(mot, X, M), get_dict(raison, X, R),
    get_dict(type_appui, X, T), get_dict(raison_type, X, RT),
    (   \+ ( C == null, D == null, F == null, M == null ; C \== null, D \== null, F \== null, M \== null )
    ->  Motif = "champ, debut, fin et mot sont tous null ou aucun"
    ;   C == null, R == null -> Motif = "des décalages null portent leur raison"
    ;   C \== null, R \== null -> Motif = "raison : seulement quand les décalages sont null"
    ;   integer(D), integer(F), D >= F -> Motif = "debut < fin attendu"
    ;   T == null, RT == null -> Motif = "un type d'appui null porte sa raison (raison_type)"
    ;   T \== null, RT \== null -> Motif = "raison_type : seulement quand type_appui est null"
    ;   T == "contrainte", C \== null -> Motif = "une contrainte n'a pas de passage : décalages null"
    ),
    err(Ch, Motif, E).
% additifs facultatifs de la 1.9 (docs/ETIQUETTE_APPUI.md ; OEDIPAMAAS_SURETE=etiquettes) : de quoi parle l'appui
c_valeur_de_perimetre(Ch, X, E) :- t_vocabulaire_chaines(["oeuvre", "mention", "indetermine"], Ch, X, E).
regles_de_perimetre(["D2", "D3-a", "D3-b", "D3-c", "D3-d", "D4", "E-complement", "E-coref", "E-pluriel", "E-reprise", "E-sens",
                     "E-sujet"]).
c_perimetre_appui(Ch, X, E) :-
    (   objet(Ch, X, [etiquette, regles, version], [], E)
    ;   enfant(Ch, X, etiquette, c_valeur_de_perimetre, E)
    ;   enfant(Ch, X, regles, c_regles_de_perimetre, E)
    ;   enfant(Ch, X, version, t_vocabulaire_chaines(["1.3"]), E)
    ).
% les deux champs n'existent que sous l'option : versions.reglages.surete la dit
reglage_etiquettes(D) :- noeud(D, versions, V), noeud(V, reglages, R), noeud(R, surete, S), is_list(S), memberchk("etiquettes", S).
perimetre_sans_option(D, Ch, P, E) :-
    \+ reglage_etiquettes(D),
    noeud(P, temoins, Ts), is_list(Ts), nth1(I, Ts, T), noeud(T, perimetre, _),
    sous(Ch, temoins, C0), sous(C0, I, C1), sous(C1, perimetre, C),
    err(C, "temoins.perimetre sans etiquettes dans versions.reglages.surete", E).
% l'étiquette d'un code : sous l'option ; oeuvre ou mention, aucun témoin étiqueté d'une preuve acceptée ne dit autre chose
coherence_perimetre_du_code(D, Ch, C, E) :-
    noeud(C, perimetre_appui, P),
    (   \+ reglage_etiquettes(D) -> Msg = "perimetre_appui sans etiquettes dans versions.reglages.surete"
    ;   noeud(P, etiquette, V), memberchk(V, ["oeuvre", "mention"]),
        preuves_du(C, Ps), member(Pr, Ps), noeud(Pr, verificateur, "accepte"),
        noeud(Pr, temoins, Ts), is_list(Ts), member(T, Ts), noeud(T, perimetre, Vt), Vt \== V
    ->  Msg = "l'étiquette d'un code oeuvre ou mention est celle de tous ses témoins étiquetés"
    ),
    sous(Ch, perimetre_appui, Cp), err(Cp, Msg, E).
c_regles_de_perimetre(Ch, X, E) :-
    (   X == [] -> err(Ch, "liste non vide attendue", E)
    ;   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   regles_de_perimetre(Vs), t_liste(t_vocabulaire_chaines(Vs), Ch, X, E)
    ;   sort(X, Triee), Triee \== X, err(Ch, "liste triée sans doublon attendue", E)
    ).
c_portee_du_temoin(Ch, X, E) :-
    (   objet(Ch, X, [negation, modalite, citation, mention], [], E)
    ;   enfant(Ch, X, negation, nul_ou(t_bool), E)
    ;   member(K, [modalite, citation, mention]), enfant(Ch, X, K, nul_ou(t_chaine), E)
    ).
% type_preuve et sans_lien_lexical se lisent dans les témoins : le type commun des appuis qui ne sont pas des contraintes, sinon « mixte »
% (null sans un tel appui) ; sans lien lexical si aucun témoin n'est mot_egal, chemin_de_sens ou couverture (les seuls types d'un chemin
% ou d'une couverture)
coherence_temoins(Ch, P, E) :-
    noeud(P, temoins, Ts), is_list(Ts), findall(T, ( member(Tm, Ts), noeud(Tm, type_appui, T) ), T0), same_length(Ts, T0),
    sort(T0, Types), exclude(==("contrainte"), Types, Appuis),
    (   noeud(P, type_preuve, TP), \+ type_de_preuve_coherent(Appuis, TP)
    ->  sous(Ch, type_preuve, C), Motif = "type_preuve : le type commun des témoins hors contraintes, sinon « mixte »"
    ;   noeud(P, sans_lien_lexical, S),
        ( member(L, Types), memberchk(L, ["mot_egal", "chemin_de_sens", "couverture"]) -> S \== false ; S \== true ),
        sous(Ch, sans_lien_lexical, C), Motif = "sans_lien_lexical : vrai si et seulement si aucun témoin n'a de lien lexical"
    ),
    err(C, Motif, E).
type_de_preuve_coherent([], null) :- !.
type_de_preuve_coherent([T], T) :- !.
type_de_preuve_coherent([_, _|_], "mixte").

c_classe_de_preuve(Ch, X, E) :- classes_d_appui_lexical(Vs), t_vocabulaire(Vs, Ch, X, E).
c_verdict(Ch, X, E) :- t_vocabulaire_chaines(["accepte", "rejete", "non_verifie"], Ch, X, E).
c_belnap(Ch, X, E) :- belnap(Bs), t_vocabulaire_chaines(Bs, Ch, X, E).
c_signes(Ch, X, E) :-
    (   objet(Ch, X, [positive, negative], [], E)
    ;   enfant(Ch, X, positive, t_bool, E)
    ;   enfant(Ch, X, negative, t_bool, E)
    ).
c_referents(Ch, X, E) :-
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(K, X, V), \+ string(V), sous(Ch, K, C), err(C, "chaîne attendue", E)
    ).

c_compilation(Ch, C, E) :- objet(Ch, C, [statut, raisons], [], E).
c_compilation(Ch, C, E) :- enfant(Ch, C, statut, c_statut_compilation, E).
c_compilation(Ch, C, E) :- enfant(Ch, C, raisons, t_liste_chaines, E).
c_statut_compilation(Ch, X, E) :- statuts_compilation(Ss), t_vocabulaire(Ss, Ch, X, E).

% 1.0 : ce que le noyau 0.3 ne sait pas dire est « null » (indisponible), et non une liste vide : une liste vide dirait « rien de
% non attesté ».
% 1.1 (NOYAU 0.4, § 7) : listes (les faits des hypothèses de connaissance des preuves du code) ; null est réservé à noyau-0.3, une
% liste vide dit qu'aucun fait non attesté ni contesté n'est employé ; postulats : les postulats que les preuves emploient
c_qualification_code(D, Ch, Q, E) :-
    (   depuis_1_1(D)
    ->  objet(Ch, Q, [k, famille_justifiee, connaissances_non_attestees, connaissances_contestees, postulats], [], E)
    ;   objet(Ch, Q, [k, famille_justifiee, connaissances_non_attestees, connaissances_contestees], [], E)
    ).
c_qualification_code(_, Ch, Q, E) :- enfant(Ch, Q, k, t_chaine, E).
c_qualification_code(_, Ch, Q, E) :- enfant(Ch, Q, famille_justifiee, t_bool, E).
c_qualification_code(D, Ch, Q, E) :-
    (   depuis_1_1(D) -> K = t_liste_chaines_distinctes ; K = nul_ou(t_liste_chaines_non_vide) ),
    member(F, [connaissances_non_attestees, connaissances_contestees]), enfant(Ch, Q, F, K, E).
c_qualification_code(D, Ch, Q, E) :- depuis_1_1(D), enfant(Ch, Q, postulats, t_liste_chaines_distinctes, E).
% des chaînes non vides, sans doublon
t_liste_chaines_distinctes(Ch, X, E) :-
    (   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   nth1(I, X, Xi), sous(Ch, I, C), t_chaine(C, Xi, E)
    ;   nth1(I, X, Xi), nth1(J, X, Xj), J < I, Xi == Xj, sous(Ch, I, C), err(C, "doublon", E)
    ).

c_exploitabilite(Ch, X, E) :- objet(Ch, X, [exploitable, raison], [], E).
c_exploitabilite(Ch, X, E) :- enfant(Ch, X, exploitable, t_bool, E).
c_exploitabilite(Ch, X, E) :- enfant(Ch, X, raison, t_chaine, E).

% une hypothèse : {nature, contenu} ; 1.1 : une hypothèse de connaissance porte aussi fait, provenance, conditions (les trois ensemble)
c_hypothese(D, Ch, H, E) :-
    (   depuis_1_1(D)
    ->  objet(Ch, H, [nature, contenu], [fait, provenance, conditions], E)
    ;   objet(Ch, H, [nature, contenu], [], E)
    ).
c_hypothese(D, Ch, H, E) :- enfant(Ch, H, nature, c_nature(D), E).
c_hypothese(_, Ch, H, E) :- enfant(Ch, H, contenu, t_chaine, E).
c_hypothese(D, Ch, H, E) :-
    depuis_1_1(D), is_dict(H),
    (   member(K, [fait, provenance, conditions]), enfant(Ch, H, K, t_chaine, E)
    ;   member(K, [fait, provenance, conditions]), \+ get_dict(K, H, _), member(K2, [fait, provenance, conditions]), get_dict(K2, H, _),
        sous(Ch, K, C), err(C, "fait, provenance et conditions vont ensemble", E)
    ;   get_dict(fait, H, _), get_dict(nature, H, N), \+ memberchk(N, ["connaissance_non_attestee", "connaissance_contestee"]),
        sous(Ch, fait, C), err(C, "fait, provenance et conditions ne se disent que d'une hypothèse de connaissance", E)
    ).
c_nature(D, Ch, X, E) :-
    (   depuis_1_1(D) -> natures_hypotheses_1_1(Ns) ; natures_hypotheses(Ns) ),
    t_vocabulaire(Ns, Ch, X, E).

c_raison(Ch, R, E) :- objet(Ch, R, [code, disponible, detail], [], E).
c_raison(Ch, R, E) :- enfant(Ch, R, code, c_code_raison, E).
c_raison(Ch, R, E) :- enfant(Ch, R, disponible, t_bool, E).
c_raison(Ch, R, E) :-
    is_dict(R), get_dict(code, R, Co), get_dict(disponible, R, Disp), get_dict(detail, R, Det),
    sous(Ch, detail, Cd), c_detail(Co, Disp, Det, Cd, E).
c_raison(Ch, R, E) :-       % une raison de T1/T2 n'est jamais disponible
    is_dict(R), get_dict(code, R, Co), string(Co), atom_string(A, Co), raisons_t1t2(Ts), memberchk(A, Ts),
    get_dict(disponible, R, Disp), Disp \== false, sous(Ch, disponible, Cd),
    err(Cd, "une raison de T1/T2 que le noyau ne fournit pas a disponible: false", E).
c_code_raison(Ch, X, E) :-
    raisons_fournies(F), raisons_t1t2(T), append(F, T, Vs), t_vocabulaire(Vs, Ch, X, E).

% disponible: vrai, un detail (un objet ou un texte non vide) ; faux, une explication
c_detail(_, true, Det, Ch, E) :-
    (   Det == null ; Det == "" ; is_dict(Det), dict_pairs(Det, _, []) ; is_list(Det), Det == [] ),
    err(Ch, "une raison disponible a un detail", E).
c_detail(_, false, Det, Ch, E) :- \+ ( string(Det), Det \== "" ), err(Ch, "une raison non disponible s'explique par un texte", E).

% --- Les usages (1.2 ; docs/USAGES_SORTIE.md, § 4) ---------------------------------------------------------------------------------
% usage : {classe, appui_lexical, raison, nature} ; la classe est dans la liste fermée, l'appui lexical est une classe ou null, la raison
% est un texte non vide, la nature vaut toujours « presentation »
c_usage(D, Ch, U, E) :-
    ( depuis_1_9(D) -> Rang = [rang, sans_lien_lexical] ; depuis_1_7(D) -> Rang = [rang] ; Rang = [] ),
    (   objet(Ch, U, [classe, appui_lexical, raison, nature|Rang], [], E)
    ;   depuis_1_9(D), enfant(Ch, U, sans_lien_lexical, nul_ou(t_bool), E)
    ;   depuis_1_7(D), enfant(Ch, U, rang, c_rang, E)
    ;   enfant(Ch, U, classe, c_classe_d_usage, E)
    ;   enfant(Ch, U, appui_lexical, nul_ou(c_classe_de_preuve), E)
    ;   enfant(Ch, U, raison, t_chaine, E)
    ;   enfant(Ch, U, nature, t_vocabulaire_chaines(["presentation"]), E)
    ).
c_classe_d_usage(Ch, X, E) :- usages_de_sortie(Vs), t_vocabulaire(Vs, Ch, X, E).
% 1.7 : un rang, l'entier 1 ou 2 (usage.rang et preuves[].rang)
c_rang(Ch, X, E) :- \+ memberchk(X, [1, 2]), err(Ch, "rang : l'entier 1 ou 2 attendu", E).

% F-37, A1 (1.4) : declarations : {titre, titre_texte?} : la déclaration de titre du document, rendue telle quelle (chaînes non vides) ; titre_texte :
% le texte de genre titre d'un document qui a aussi un champ titre, seulement s'il en diffère (il n'a pas de sens sans titre). Absent sans titre.
% Une ligne d'erreur d'entrée (sans document : document null, ou erreur d'un code d'entrée) n'a pas de déclaration.
c_declarations(D, Ch, X, E) :-
    (   X == null -> err(Ch, "objet attendu", E)
    ;   objet(Ch, X, [titre], [titre_texte], E)
    ;   enfant(Ch, X, titre, t_chaine, E)
    ;   enfant(Ch, X, titre_texte, t_chaine, E)
    ;   noeud(X, titre, T), noeud(X, titre_texte, Tt), T == Tt, sous(Ch, titre_texte, C),
        err(C, "titre_texte n'est rendu que s'il diffère de titre", E)
    ;   ligne_d_erreur_d_entree(D), err(Ch, "une ligne d'erreur d'entrée n'a pas de déclaration (aucun document)", E)
    ).
ligne_d_erreur_d_entree(D) :-
    (   noeud(D, document, null)
    ;   noeud(D, erreur, Er), is_dict(Er), noeud(Er, code, C), string(C), atom_string(A, C), codes_d_erreur_d_entree(Es), memberchk(A, Es)
    ), !.
% figure : « sans_description » seulement (liste fermée) : le document n'a pas de texte de figure (titre seul), rien n'a été lu ni raisonné :
% déclaration présente, ligne sans erreur, aucun code, aucun écart, complet, sans interruption, coûts nuls
c_figure(D, Ch, X, E) :-
    (   \+ X == "sans_description" -> err(Ch, "valeur hors vocabulaire (sans_description)", E)
    ;   \+ noeud(D, declarations, _) -> err(declarations, "un document sans description porte la déclaration de son titre", E)
    ;   \+ noeud(D, erreur, null) -> err(figure, "une ligne en erreur n'a pas de figure : rien n'a été dit du texte", E)
    ;   \+ noeud(D, codes, []) -> err(codes, "un document sans description n'a aucun code", E)
    ;   \+ noeud(D, ecartes, []) -> err(ecartes, "un document sans description n'a aucun écart", E)
    ;   \+ noeud(D, complet, true) -> err(complet, "un document sans description est complet (rien n'a été interrompu)", E)
    ;   \+ noeud(D, interruption, null) -> err(interruption, "un document sans description n'a pas d'interruption", E)
    ;   noeud(D, couts_ms, Cs), is_dict(Cs), get_dict(K, Cs, V), number(V), V =\= 0, sous(couts_ms, K, C),
        err(C, "un document sans description n'a aucun coût (rien n'a été lu ni calculé)", E)
    % A2, A1-1 : aucun code calculé, nulle part : aucune nécessaire interrompue, rien de omis, rien de sans suffisante ni d'avant interruption
    ;   depuis_1_3(D), \+ noeud(D, complet_diagnostic, true) -> err(complet_diagnostic, "un document sans description n'a aucune nécessaire interrompue (complet_diagnostic vrai)", E)
    ;   depuis_1_3(D), \+ noeud(D, interruption_diagnostique, null) -> err(interruption_diagnostique, "un document sans description n'a pas d'interruption diagnostique", E)
    ;   noeud(D, diagnostic, Dg), Dg \== null,
        (   \+ is_dict(Dg) -> err(diagnostic, "diagnostic : objet ou null attendu", E)
        ;   \+ noeud(Dg, sans_suffisante, []) -> err('diagnostic/sans_suffisante', "un document sans description n'a aucun code sans suffisante", E)
        ;   \+ noeud(Dg, preuves_avant_interruption, []) -> err('diagnostic/preuves_avant_interruption', "un document sans description n'a aucune preuve avant interruption", E)
        )
    ;   noeud(D, usages_filtres, F), is_dict(F), noeud(F, omis, Om), is_dict(Om), get_dict(K, Om, V), V \== 0, sous('usages_filtres/omis', K, C),
        err(C, "un document sans description n'a aucun code omis", E)
    ).

% usages_filtres : {retenus, omis} ; retenus, une liste non vide de classes sans doublon ; omis, un entier >= 0 pour chaque classe non
% retenue (et seulement elles)
c_usages_filtres(D, Ch, X, E) :-
    (   X == null -> err(Ch, "objet attendu", E)
    ;   objet(Ch, X, [retenus, omis], [], E)
    ;   enfant(Ch, X, retenus, c_retenus, E)
    ;   enfant(Ch, X, omis, c_omis(X), E)
    ;   noeud(X, retenus, Rs), is_list(Rs), usages_de_sortie(Vs), forall(member(R, Rs), ( string(R), atom_string(A, R), memberchk(A, Vs) )),
        noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C), noeud(C, usage, U), noeud(U, classe, Cl), string(Cl), \+ memberchk(Cl, Rs),
        atomic_list_concat([codes, I, 'usage/classe'], '/', P),
        err(P, "un code d'une classe non retenue n'est pas écrit (usages_filtres.retenus)", E)
    ).
c_retenus(Ch, X, E) :-
    (   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   X == [] -> err(Ch, "liste non vide attendue", E)
    ;   usages_de_sortie(Vs), nth1(I, X, R), sous(Ch, I, Ci), t_vocabulaire(Vs, Ci, R, E)
    ;   nth1(I, X, R), nth1(J, X, R2), J < I, R2 == R, sous(Ch, I, Ci), err(Ci, "doublon", E)
    ).
c_omis(Dc, Ch, X, E) :-
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   usages_de_sortie(Vs), noeud(Dc, retenus, Rs), is_list(Rs),
        (   get_dict(K, X, V), sous(Ch, K, C),
            (   \+ ( atom_string(K, KS), memberchk(KS, ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]) ) -> err(C, "classe d'usage inconnue", E)
            ;   atom_string(K, KS), memberchk(KS, Rs) -> err(C, "une classe retenue n'a pas de code omis", E)
            ;   \+ ( integer(V), V >= 0 ) -> err(C, "entier >= 0 attendu", E)
            )
        ;   member(A, Vs), atom_string(A, S), \+ memberchk(S, Rs), \+ get_dict(A, X, _), sous(Ch, A, C),
            err(C, "chaque classe non retenue a son nombre de codes omis", E)
        )
    ).

% --- Les réfutations -----------------------------------------------------------------------------------------------------

c_ecartes(D, Ch, X, E) :-
    (   X == null -> ( get_dict(erreur, D, null), \+ interrompu(D) -> err(Ch, "null seulement dans un document interrompu", E) ; fail )
    ;   X == [], interrompu(D), get_dict(erreur, D, null) -> err(Ch, "un document interrompu n'a pas pu calculer ecartes : null, et non [] (5e précision)", E)
    ;   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   get_dict(erreur, D, Er), Er \== null, X \== [] -> err(Ch, "un document en erreur n'a aucune réfutation", E)
    ;   get_dict(raisonneur, D, "historique-t1t2"), X \== [] -> err(Ch, "le chemin historique n'a pas de réfutation", E)
    ;   nth1(I, X, Ec), sous(Ch, I, Ci), un_ecarte(Ci, Ec, E)
    ).
un_ecarte(Ch, X, E) :- objet(Ch, X, [notation, portee, referents, fondements], [], E).
un_ecarte(Ch, X, E) :- enfant(Ch, X, notation, t_chaine, E).
un_ecarte(Ch, X, E) :- enfant(Ch, X, portee, c_portee, E).          % la portée n'est jamais vide (D31)
un_ecarte(Ch, X, E) :- enfant(Ch, X, referents, c_referents, E).
un_ecarte(Ch, X, E) :- enfant(Ch, X, fondements, t_liste_chaines_non_vide, E).   % chaque réfutation a ses fondements

% avec le noyau 0.3, la portée d'une réfutation est la substitution : il n'a pas de réfutation de la notation (D31)
c_portee(Ch, X, E) :- X \== "substitution", err(Ch, "la portée d'une réfutation vaut « substitution » avec le noyau 0.3", E).

% --- La cohérence ------------------------------------------------------------------------------------------------------------

noeud(D, K, V) :- is_dict(D), get_dict(K, D, V).
statut_du_code(C, S) :- noeud(C, satisfaction, Sa), noeud(Sa, statut, S0), string(S0), atom_string(S, S0).
liste_de(C, K, L) :- ( noeud(C, K, L0), is_list(L0) -> L = L0 ; L = [] ).
preuves_du(C, Ps) :- ( noeud(C, satisfaction, Sa), noeud(Sa, preuves, Ps0), is_list(Ps0) -> Ps = Ps0 ; Ps = [] ).
raisons_du(C, Rs) :-
    findall(A-Disp, ( liste_de(C, raisons_non_etablissement, L), member(R, L), noeud(R, code, S), string(S), atom_string(A, S),
                      ( noeud(R, disponible, Disp) -> true ; Disp = absent ) ), Rs).
compilation_du(C, S) :- ( noeud(C, compilation, Co), noeud(Co, statut, S0), string(S0) -> atom_string(S, S0) ; S = inconnue ).
% la réunion des hypothèses des preuves
hypotheses_des_preuves(C, Hs) :-
    preuves_du(C, Ps),
    findall(N-Ct, ( member(P, Ps), noeud(P, hypotheses, L), is_list(L), member(H, L), noeud(H, nature, N), noeud(H, contenu, Ct) ),
            Hs0), sort(Hs0, Hs).

coherence_code(D, Ch, C, E) :-
    statut_du_code(C, S),
    (   coherence_etabli(Ch, C, S, E)
    ;   coherence_renforcement(Ch, C, S, E)
    ;   coherence_statut(Ch, C, S, E)
    ;   coherence_hypotheses(Ch, C, E)
    ;   coherence_exploitabilite(Ch, C, S, E)
    ;   coherence_raisons(Ch, C, S, E)
    ;   depuis_1_1(D), coherence_connaissances(Ch, C, E)
    ;   depuis_1_1(D), coherence_k_d_essai(D, Ch, C, E)
    ;   depuis_1_2(D), coherence_usage(D, Ch, C, S, E)
    ;   depuis_1_3(D), coherence_necessaire(Ch, C, E)
    ;   depuis_1_7(D), coherence_rang(D, Ch, C, E)
    ;   depuis_1_10(D), coherence_categorie(D, Ch, C, S, E)
    ;   depuis_1_10(D), coherence_versions_libelle(Ch, C, E)
    ).

% 1.10 : la catégorie d'un code : {classe, raison, strate} ; une identité d'une preuve : {variables, nature, classes}
c_categorie(Ch, X, E) :-
    classes_de_categorie(Cs),
    (   objet(Ch, X, [classe, raison, strate], [], E)
    ;   enfant(Ch, X, classe, t_vocabulaire(Cs), E)
    ;   enfant(Ch, X, raison, t_chaine, E)
    ;   enfant(Ch, X, strate, nul_ou(t_chaine), E)
    ).
c_etat_de_version(Ch, X, E) :-
    etats_de_version(Vs),
    (   objet(Ch, X, [langue, etat, raison], [], E)
    ;   enfant(Ch, X, langue, t_chaine, E)
    ;   enfant(Ch, X, etat, t_vocabulaire_chaines(Vs), E)
    ;   enfant(Ch, X, raison, nul_ou(t_chaine), E)
    ).
c_identite(Ch, X, E) :-
    (   objet(Ch, X, [variables, nature, classes], [], E)
    ;   enfant(Ch, X, variables, c_variables_d_identite, E)
    ;   enfant(Ch, X, nature, t_vocabulaire_chaines(["simple", "coargumentale"]), E)
    ;   enfant(Ch, X, classes, t_vocabulaire_chaines(["meme", "differentes"]), E)
    ).
c_variables_d_identite(Ch, X, E) :-
    \+ ( X = [A, B], string(A), string(B), A \== "", B \== "", A \== B ),
    err(Ch, "deux noms de variables différents attendus", E).

% 1.10 (B) : etabli => certifie ; conditionnel_qualifie => statut conditionnel et strate de versions.politique.strates ; hors_categorie <=>
% hors_usage ; une strate non nulle n'est portée que par un conditionnel_qualifie
coherence_categorie(D, Ch, C, S, E) :-
    noeud(C, categorie, K), is_dict(K), noeud(K, classe, Cl), string(Cl), noeud(C, usage, U), is_dict(U), noeud(U, classe, Cu),
    noeud(K, strate, St),
    (   Cl == "etabli", Cu \== "certifie"
    ->  Motif = "un code de catégorie etabli est certifie", Champ = 'categorie/classe'
    ;   Cl == "conditionnel_qualifie", S \== conditionnel
    ->  Motif = "un code conditionnel_qualifie a le statut conditionnel", Champ = 'categorie/classe'
    ;   Cl == "conditionnel_qualifie", \+ strate_de_la_politique(D, St)
    ->  Motif = "un code conditionnel_qualifie nomme une strate de versions.politique.strates", Champ = 'categorie/strate'
    ;   Cl \== "conditionnel_qualifie", St \== null
    ->  Motif = "seul un code conditionnel_qualifie nomme une strate", Champ = 'categorie/strate'
    ;   ( Cl == "hors_categorie" -> Cu \== "hors_usage" ; Cu == "hors_usage" )
    ->  Motif = "un code est hors_categorie si et seulement si son usage est hors_usage", Champ = 'categorie/classe'
    ),
    sous(Ch, Champ, P), err(P, Motif, E).
% 1.10 (VER-26) : versions_libelle est nul si et seulement si la famille du code n'est pas justifiée ; sinon une version par langue, dans
% l'ordre des langues
coherence_versions_libelle(Ch, C, E) :-
    noeud(C, qualification, Q), noeud(Q, famille_justifiee, FJ), noeud(C, versions_libelle, Vs),
    (   FJ == false, Vs \== null
    ->  Motif = "null attendu : la famille du code n'est pas justifiée"
    ;   FJ == true, Vs == null
    ->  Motif = "l'état des versions est attendu : la famille du code est justifiée"
    ;   is_list(Vs), findall(L, ( member(V, Vs), noeud(V, langue, L) ), Ls), sort(Ls, Triees), Triees \== Ls
    ->  Motif = "une version par langue, triées par langue"
    ),
    sous(Ch, versions_libelle, P), err(P, Motif, E).
strate_de_la_politique(D, St) :-
    string(St), noeud(D, versions, V), noeud(V, politique, P), noeud(P, strates, Ss), is_list(Ss),
    member(S, Ss), noeud(S, id, St), !.

% 1.7 (les propositions en deux rangs) : un code de rang 2 est exploratoire ou hors_usage (ni certifie, ni appui_lexical_direct) ; sans
% preuve acceptée, il est hors_usage ; avec des preuves acceptées, elles sont toutes de rang 2 ; un code de rang 1 a au moins une preuve
% acceptée de rang 1 ou aucune preuve acceptée. Hors d'un document fusionné (versions.rangs absent : passage unique, A2), un code sans
% preuve acceptée est de rang 1 ; dans un document fusionné, le rang est celui de la passe (Révision 2)
coherence_rang(D, Ch, C, E) :-
    noeud(C, usage, U), is_dict(U), noeud(U, rang, Rg), memberchk(Rg, [1, 2]),
    preuves_du(C, Ps), findall(R, ( member(Pr, Ps), noeud(Pr, verificateur, "accepte"), noeud(Pr, rang, R) ), Rs),
    (   Rg == 2, noeud(U, classe, Cl), \+ memberchk(Cl, ["exploratoire", "hors_usage"])
    ->  Motif = "un code de rang 2 est exploratoire ou hors_usage", Champ = 'usage/classe'
    ;   Rg == 2, Rs == [], noeud(U, classe, Cl), Cl \== "hors_usage"
    ->  Motif = "un code de rang 2 sans preuve acceptée est hors_usage", Champ = 'usage/classe'
    ;   Rg == 2, Rs == [], \+ ( noeud(D, versions, V), noeud(V, rangs, _) )
    ->  Motif = "hors d'un document fusionné (versions.rangs), un code sans preuve acceptée est de rang 1", Champ = 'usage/rang'
    ;   Rg == 2, memberchk(1, Rs)
    ->  Motif = "les preuves acceptées d'un code de rang 2 sont toutes de rang 2", Champ = 'usage/rang'
    ;   Rg == 1, Rs \== [], \+ memberchk(1, Rs)
    ->  Motif = "un code de rang 1 a au moins une preuve acceptée de rang 1, ou aucune preuve acceptée", Champ = 'usage/rang'
    ),
    sous(Ch, Champ, P), err(P, Motif, E).

% 1.3 (F-27, invariant I-F27-4) : necessaire_etat « absente » ou « mal_formee » : necessaire null ; « calculee » : necessaire true ou false ;
% « interrompue » : jamais false (D32 : un calcul interrompu ne conclut jamais négativement) ; complet_diagnostic faux <=> « interrompue ».
% La complétude décisionnelle d'un code (complet) est indépendante de l'état de sa nécessaire : un code complet peut avoir une nécessaire
% interrompue ; un code qui porte la raison budget_interrompu n'est pas complet (l'interruption de la nécessaire n'ajoute aucune raison).
coherence_necessaire(Ch, C, E) :-
    noeud(C, satisfaction, Sa), is_dict(Sa), noeud(Sa, necessaire, Ne), noeud(Sa, necessaire_etat, Et), noeud(C, complet_diagnostic, Cd),
    (   Et == "interrompue", Ne == false
    ->  Motif = "une nécessaire interrompue n'est jamais false (D32)", Champ = 'satisfaction/necessaire'
    ;   memberchk(Et, ["absente", "mal_formee"]), Ne \== null
    ->  Motif = "une nécessaire absente ou mal formée a necessaire: null", Champ = 'satisfaction/necessaire'
    ;   Et == "calculee", \+ memberchk(Ne, [true, false])
    ->  Motif = "une nécessaire calculée a necessaire: true ou false", Champ = 'satisfaction/necessaire'
    ;   memberchk(Cd, [true, false]), ( Cd == false -> Et \== "interrompue" ; Et == "interrompue" )
    ->  Motif = "complet_diagnostic: false si et seulement si necessaire_etat vaut « interrompue »", Champ = complet_diagnostic
    ),
    sous(Ch, Champ, P), err(P, Motif, E).
coherence_necessaire(Ch, C, E) :-
    noeud(C, complet, true), liste_de(C, raisons_non_etablissement, Rs), member(R, Rs), noeud(R, code, "budget_interrompu"),
    sous(Ch, raisons_non_etablissement, P),
    err(P, "la raison budget_interrompu ne vient que de l'interruption décisionnelle : un code complet ne la porte pas (1.3)", E).

% 1.2 (USAGES_SORTIE § 4) : certifie <=> exploitable ; appui_lexical_direct => statut etabli ou conditionnel, complet, classe mot_egal_type ; la
% classe lexicale d'un code est la meilleure de ses preuves acceptées (null sans preuve acceptée). 1.6 : appui_lexical_direct => compilation
% « compilee » (étape 0 de la V1) ; un statut de compilation absent est signalé par le schéma, pas une seconde fois ici
coherence_usage(D, Ch, C, S, E) :-
    noeud(C, usage, U), is_dict(U), noeud(U, classe, Cl), string(Cl), noeud(U, appui_lexical, Lex),
    (   noeud(C, exploitabilite, X), noeud(X, exploitable, Ex), memberchk(Ex, [true, false]),
        (   Cl == "certifie", Ex \== true
        ->  Motif = "un code certifie est exploitable"
        ;   Cl \== "certifie", Ex == true
        ->  Motif = "un code exploitable est certifie"
        ),
        sous(Ch, 'usage/classe', P), err(P, Motif, E)
    ;   Cl == "appui_lexical_direct",
        (   \+ memberchk(S, [etabli, conditionnel]) -> Motif = "un code appui_lexical_direct est établi ou conditionnel"
        ;   noeud(C, complet, B), B \== true -> Motif = "un code appui_lexical_direct est complet"
        ;   Lex \== "mot_egal_type" -> Motif = "un code appui_lexical_direct a l'appui lexical mot_egal_type"
        ;   depuis_1_6(D), compilation_du(C, Cs), Cs \== compilee, Cs \== inconnue
        ->  Motif = "un code appui_lexical_direct a une compilation « compilee » (1.6)"
        ),
        sous(Ch, 'usage/classe', P), err(P, Motif, E)
    ;   preuves_du(C, Ps), findall(L, ( member(Pr, Ps), noeud(Pr, verificateur, "accepte"), noeud(Pr, appui_lexical, L), string(L) ), Ls),
        meilleure_classe(Ls, Attendue), Lex \== Attendue,
        sous(Ch, 'usage/appui_lexical', P),
        err(P, "l'appui lexical d'un code est la meilleure classe de ses preuves acceptées (null sans preuve acceptée)", E)
    ).
% la meilleure classe d'une liste de classes d'appui lexical (chaînes) ; null si elle est vide
meilleure_classe([], null) :- !.
meilleure_classe(Ls, C) :-
    member(C, ["mot_egal_type", "direct", "inclusion"]), memberchk(C, Ls), !.

% 1.1 : les connaissances que le code dit employer sont celles de ses hypothèses : le fait de chaque hypothèse de connaissance
% figure dans la liste de sa nature ; chaque entrée des listes est le fait d'une hypothèse du code, ou un fait cité par une
% négation non établie (dont le contenu le nomme)
coherence_connaissances(Ch, C, E) :-
    noeud(C, qualification, Q), is_dict(Q),
    findall(N-F, ( hypotheses_du_code(C, H), noeud(H, nature, N), noeud(H, fait, F) ), Faits),
    findall(Ct, ( hypotheses_du_code(C, H), noeud(H, nature, N), memberchk(N, ["connaissance_non_attestee", "connaissance_contestee"]),
                  \+ noeud(H, fait, _), noeud(H, contenu, Ct) ), Negations),
    liste_qualification(Q, connaissances_non_attestees, Na), liste_qualification(Q, connaissances_contestees, Co),
    (   member(N-F, Faits), liste_de_nature(N, Na, Co, L), \+ memberchk(F, L)
    ->  sous(Ch, qualification, P),
        format(string(M), "le fait ~s d'une hypothèse de nature ~s figure dans la liste de sa nature", [F, N]), err(P, M, E)
    ;   member(K, [connaissances_non_attestees, connaissances_contestees]), liste_qualification(Q, K, L), member(F, L),
        \+ memberchk(_-F, Faits), \+ ( member(Ct, Negations), sub_string(Ct, _, _, _, F) )
    ->  sous(Ch, qualification, P0), sous(P0, K, P),
        format(string(M), "~s n'est le fait d'aucune hypothèse de connaissance du code", [F]), err(P, M, E)
    ).
hypotheses_du_code(C, H) :- preuves_du(C, Ps), member(Pr, Ps), liste_de(Pr, hypotheses, Hs), member(H, Hs).
liste_qualification(Q, K, L) :- ( noeud(Q, K, L0), is_list(L0) -> L = L0 ; L = [] ).
liste_de_nature("connaissance_non_attestee", Na, _, Na).
liste_de_nature("connaissance_contestee", _, Co, Co).

% 1.1 : un K d'essai (versions.k_mode.usage = "tests") fonde des jugements d'essai, jamais validés : aucun de ses codes n'est exploitable
coherence_k_d_essai(D, Ch, C, E) :-
    noeud(D, versions, V), noeud(V, k_mode, Km), is_dict(Km), noeud(Km, usage, "tests"),
    noeud(C, exploitabilite, X), noeud(X, exploitable, true),
    sous(Ch, 'exploitabilite/exploitable', P),
    err(P, "un K d'essai (usage tests) ne rend aucun code exploitable : ses jugements sont d'essai", E).

% un code établi : une preuve à certification positive vraie, aucune hypothèse, une famille justifiée (I3 : établi ⇒ famille
% justifiée), une compilation « compilee » ; sinon l'erreur nomme le statut
coherence_etabli(Ch, C, etabli, E) :-
    preuves_du(C, Ps), liste_de(C, hypotheses, Hs), compilation_du(C, Cs),
    (   \+ ( member(P, Ps), noeud(P, certification, Ce), noeud(Ce, positive, true) )
    ->  Motif = "un code établi a au moins une preuve à certification positive vraie"
    ;   Hs \== [] -> Motif = "un code établi n'a aucune hypothèse"
    ;   \+ ( noeud(C, qualification, Q), noeud(Q, famille_justifiee, true) )
    ->  Motif = "un code établi a une famille justifiée (I3)"
    ;   Cs \== compilee, Cs \== inconnue -> Motif = "un code établi a une compilation « compilee »"
    ),
    sous(Ch, 'satisfaction/statut', P1), err(P1, Motif, E).

% F-28, R5 (docs/RENFORCEMENT_SUFFISANTE.md) : un code établi dont les raisons de compilation portent une note renforcee(...) est une
% erreur : une suffisante renforcée est au plus établissable (R4, codage.pl) ; c'est une seconde barrière, indépendante de R4. Les
% raisons sont des chaînes (« ~q » des termes de l'index, sortie_noyau.pl) : la note est une chaîne qui commence par « renforcee( ».
% Le module ne dépend pas du noyau : le motif de la note est écrit ici, comme dans renforcement:note_de_renforcement/1.
coherence_renforcement(Ch, C, etabli, E) :-
    noeud(C, compilation, Co), noeud(Co, raisons, Rs), is_list(Rs),
    member(R, Rs), string(R), sub_string(R, 0, _, _, "renforcee("),
    sous(Ch, 'compilation/raisons', P),
    err(P, "un code établi n'a aucune note renforcee(...) dans ses raisons de compilation (une suffisante renforcée est au plus établissable)", E).

% les statuts qui portent des preuves en ont ; un conditionnel a des hypothèses et aucune certification positive vraie ;
% un code incomplet n'est pas complet
coherence_statut(Ch, C, S, E) :-
    preuves_du(C, Ps), liste_de(C, hypotheses, Hs), statuts_avec_preuves(Sp),
    (   S \== etabli, memberchk(S, Sp), Ps == []
    ->  sous(Ch, 'satisfaction/preuves', P), err(P, "un code de ce statut a au moins une preuve", E)
    ;   S == rejete_par_le_verificateur,
        \+ ( member(Pr, Ps), noeud(Pr, verificateur, V), V \== "accepte" )
    ->  sous(Ch, 'satisfaction/statut', P),
        err(P, "un code rejeté par le vérificateur a une preuve dont le verdict n'est pas « accepte »", E)
    ;   memberchk(S, [conditionnel, conditionnel_par_derivation]), Hs == []
    ->  sous(Ch, 'satisfaction/statut', P), err(P, "un code conditionnel a des hypothèses", E)
    ;   memberchk(S, [conditionnel, conditionnel_par_derivation]),
        nth1(I, Ps, Pr), noeud(Pr, certification, Ce), noeud(Ce, positive, true)
    ->  atomic_list_concat([Ch, 'satisfaction/preuves', I, 'certification/positive'], '/', P),
        err(P, "un conditionnel n'a aucune certification positive vraie", E)
    ;   S == incomplet, noeud(C, complet, B), B \== false
    ->  sous(Ch, complet, P), err(P, "un code incomplet a complet: false", E)
    ).

% chaque preuve garde ses hypothèses, et le code porte leur réunion
coherence_hypotheses(Ch, C, E) :-
    preuves_du(C, Ps), Ps \== [],
    findall(N-Ct, ( liste_de(C, hypotheses, L), member(H, L), noeud(H, nature, N), noeud(H, contenu, Ct) ), Hs0), sort(Hs0, Hs),
    hypotheses_des_preuves(C, Hp),
    Hs \== Hp,
    sous(Ch, hypotheses, P),
    err(P, "les hypothèses du code sont la réunion de celles de ses preuves", E).

% l'exploitabilité : il faut un code établi, complet, de compilation « compilee » ; un conditionnel ne l'est jamais
coherence_exploitabilite(Ch, C, S, E) :-
    noeud(C, exploitabilite, X), noeud(X, exploitable, true),
    liste_de(C, hypotheses, Hs), compilation_du(C, Cs), noeud(C, complet, B),
    (   S \== etabli -> Motif = "seul un code établi est exploitable (un conditionnel, un établissable ne le sont jamais)"
    ;   B \== true -> Motif = "un code incomplet n'est pas exploitable"
    ;   memberchk(Cs, [partielle, non_prise_en_charge]) -> Motif = "une compilation partielle n'est pas exploitable"
    ;   Hs \== [] -> Motif = "un code sous hypothèse n'est pas exploitable"
    ),
    sous(Ch, 'exploitabilite/exploitable', P), err(P, Motif, E).

% les raisons de non-établissement : les quatre raisons de T1/T2, non disponibles, sur tout code non établi ; un code
% incomplet porte budget_interrompu, un conditionnel hypothese_requise
coherence_raisons(Ch, C, S, E) :-
    raisons_du(C, Rs), sous(Ch, raisons_non_etablissement, P), raisons_t1t2(T1),
    (   S \== etabli, member(R, T1), \+ memberchk(R-false, Rs)
    ->  format(string(M), "la raison ~w (T1/T2) figure sur tout code non établi, non disponible", [R]), err(P, M, E)
    ;   S == etabli, member(R, T1), memberchk(R-_, Rs)
    ->  format(string(M), "un code établi n'a pas la raison ~w", [R]), err(P, M, E)
    ;   noeud(C, complet, false), \+ memberchk(budget_interrompu-true, Rs)
    ->  err(P, "un code complet: false porte la raison budget_interrompu", E)
    ;   memberchk(S, [conditionnel, conditionnel_par_derivation]), \+ memberchk(hypothese_requise-true, Rs)
    ->  err(P, "un code conditionnel porte la raison hypothese_requise", E)
    ;   select(R-_, Rs, Reste), memberchk(R-_, Reste)
    ->  format(string(M), "la raison ~w figure deux fois", [R]), err(P, M, E)
    ).
coherence_raisons(Ch, C, _, E) :-       % une raison que le noyau fournit a toujours disponible: true quand elle figure
    raisons_fournies(Fs), liste_de(C, raisons_non_etablissement, L), nth1(I, L, R),
    noeud(R, code, S), string(S), atom_string(A, S), memberchk(A, Fs), noeud(R, disponible, Disp), Disp \== true,
    atomic_list_concat([Ch, raisons_non_etablissement, I, disponible], '/', P),
    format(string(M), "la raison ~w que fournit le noyau a disponible: true", [A]), err(P, M, E).

% la cohérence d'ensemble : un document en erreur ou qui contient un code incomplet n'est pas complet ; un document
% incomplet dit pourquoi (interruption) et n'a aucun code exploitable ; une interruption pendant la lecture n'a pas de code
coherence_document(D, E) :-
    noeud(D, complet, true),
    (   noeud(D, erreur, Err), Err \== null
    ->  E = erreur(complet, "un document en erreur n'est pas complet")
    ;   noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C), noeud(C, complet, false)
    ->  atomic_list_concat([codes, I, complet], '/', P), err(P, "un code incomplet rend le document incomplet", E)
    ;   noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C),
        liste_de(C, raisons_non_etablissement, Rs), member(R, Rs), noeud(R, code, "budget_interrompu")
    ->  atomic_list_concat([codes, I, raisons_non_etablissement], '/', P),
        err(P, "une raison budget_interrompu rend le document incomplet", E)
    ;   noeud(D, interruption, I0), I0 \== null
    ->  err(interruption, "un document complet n'a pas d'interruption", E)
    ).
% 1.3 : la complétude diagnostique du document. Hors erreur : complet_diagnostic vrai <=> interruption_diagnostique null ; un document
% complet_diagnostic n'a aucun code écrit dont la nécessaire est interrompue ; necessaires_interrompues compte au moins ces codes (les codes
% non écrits : usages_filtres, sans_suffisante, s'y ajoutent), et au moins un si le document est décisionnellement complet (sa seule
% incomplétude est alors diagnostique). Dans un document fusionné (1.7), ces nombres sont la somme de necessaires_interrompues (la passe 1)
% et de versions.rangs.necessaires_interrompues_rang_2 (les codes ajoutés ; necessaires_du_rang_2/2). Un document en erreur n'a pas d'interruption diagnostique.
coherence_document(D, E) :-
    depuis_1_3(D), noeud(D, erreur, null), noeud(D, complet_diagnostic, Cd), noeud(D, interruption_diagnostique, Id),
    (   Cd == true, Id \== null
    ->  E = erreur(interruption_diagnostique, "un document complet_diagnostic n'a pas d'interruption_diagnostique")
    ;   Cd == false, Id == null
    ->  E = erreur(interruption_diagnostique, "un document complet_diagnostic: false dit pourquoi : interruption_diagnostique {cause, necessaires_interrompues}")
    ;   Cd == true, noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C), noeud(C, complet_diagnostic, false)
    ->  atomic_list_concat([codes, I, complet_diagnostic], '/', P),
        err(P, "un code dont la nécessaire est interrompue rend le document incomplet au sens diagnostique", E)
    ;   Cd == false, is_dict(Id), noeud(Id, necessaires_interrompues, N), integer(N), noeud(D, codes, Cs), is_list(Cs),
        findall(x, ( member(C, Cs), noeud(C, complet_diagnostic, false) ), Xs), length(Xs, Nc),
        necessaires_du_rang_2(D, N2), N + N2 < Nc
    ->  E = erreur('interruption_diagnostique/necessaires_interrompues', "au moins autant que les codes écrits dont la nécessaire est interrompue")
    ;   Cd == false, is_dict(Id), noeud(Id, necessaires_interrompues, 0), necessaires_du_rang_2(D, 0), noeud(D, interruption, null)
    ->  E = erreur('interruption_diagnostique/necessaires_interrompues', "un document complet (décisionnel) incomplet au sens diagnostique a au moins une nécessaire interrompue")
    ).
% 1.8 : « non_calcule », « sans_objet » ou « interrompu » : la ligne n'a pas de second rang calculé, aucun de ses codes ni aucune
% de ses preuves (codes et preuves d'avant interruption) n'est de rang 2
coherence_document(D, E) :-
    depuis_1_8(D), noeud(D, versions, V), noeud(V, second_rang, S), memberchk(S, ["non_calcule", "sans_objet", "interrompu"]),
    element_de_rang_2(D, Ch),
    err(Ch, "avec second_rang « non_calcule », « sans_objet » ou « interrompu », aucun code ni aucune preuve n'est de rang 2", E).
% 1.8 : « calcule » : le document a reçu son rang 2 ; en erreur, interrompu ou incomplet, la fusion dit « interrompu »
coherence_document(D, E) :-
    depuis_1_8(D), noeud(D, versions, V), noeud(V, second_rang, "calcule"),
    (   noeud(D, erreur, Er), Er \== null -> true ; interrompu(D) -> true ; noeud(D, complet, false) ),
    err('versions/second_rang', "un document en erreur, interrompu ou incomplet n'a pas second_rang « calcule » : « interrompu »", E).
% le second compte est celui des codes de rang 2 écrits dont la nécessaire est interrompue (la fusion les écrit tous)
coherence_document(D, E) :-
    depuis_1_7(D), noeud(D, erreur, null), noeud(D, versions, V), noeud(V, rangs, R), is_dict(R),
    noeud(D, codes, Cs), is_list(Cs),
    findall(x, ( member(C, Cs), noeud(C, usage, U), noeud(U, rang, 2), noeud(C, complet_diagnostic, false) ), Xs), length(Xs, Nc),
    necessaires_du_rang_2(D, N2), N2 =\= Nc,
    E = erreur('versions/rangs/necessaires_interrompues_rang_2', "le nombre des codes de rang 2 écrits dont la nécessaire est interrompue").
coherence_document(D, E) :-
    depuis_1_3(D), noeud(D, erreur, Er), Er \== null, noeud(D, interruption_diagnostique, Id), Id \== null,
    E = erreur(interruption_diagnostique, "un document en erreur n'a pas d'interruption diagnostique").
coherence_document(D, E) :-
    noeud(D, complet, false), noeud(D, erreur, null), noeud(D, interruption, null),
    err(interruption, "un document incomplet dit pourquoi : interruption {cause, phase}", E).
coherence_document(D, E) :-
    noeud(D, complet, false), noeud(D, codes, Cs), is_list(Cs),
    nth1(I, Cs, C), noeud(C, exploitabilite, X), noeud(X, exploitable, true),
    atomic_list_concat([codes, I, 'exploitabilite/exploitable'], '/', P),
    err(P, "un document incomplet n'a aucun code exploitable", E).

% element_de_rang_2(+Ligne, -Chemin) : les codes et les preuves de rang 2 d'une ligne
element_de_rang_2(D, Ch) :-
    noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C),
    (   noeud(C, usage, U), noeud(U, rang, 2), atomic_list_concat([codes, I, 'usage/rang'], '/', Ch)
    ;   preuves_du(C, Ps), nth1(J, Ps, P), noeud(P, rang, 2),
        atomic_list_concat([codes, I, 'satisfaction/preuves', J, rang], '/', Ch)
    ).
element_de_rang_2(D, Ch) :-
    noeud(D, diagnostic, Dg), noeud(Dg, preuves_avant_interruption, Es), is_list(Es),
    nth1(I, Es, Entree), liste_de(Entree, preuves, Ps), nth1(J, Ps, P), noeud(P, rang, 2),
    atomic_list_concat(['diagnostic/preuves_avant_interruption', I, preuves, J, rang], '/', Ch).

c_marqueurs_recit(Ch, X, E) :-
    (   objet(Ch, X, [version, empreinte], [], E)
    ;   enfant(Ch, X, version, t_entier_pos, E)
    ;   enfant(Ch, X, empreinte, c_empreinte_sha256, E)
    ).
c_empreinte_sha256(Ch, X, E) :-
    (   string(X), string_concat("sha256:", Hex, X), string_length(Hex, 64), string_codes(Hex, Cs), forall(member(C, Cs), code_type(C, xdigit(_))) -> fail
    ;   err(Ch, "« sha256: » suivi de 64 chiffres hexadécimaux attendu", E)
    ).

% 1.5 (D0-b, Q-R2 (b)) : lecture : {genre, ancrage, strict, marqueurs_sans_portee} : le genre EFFECTIF de la lecture (jamais `titre` : un titre n'est pas lu), l'ancrage dans
% l'image (requis | par_construction) et le mode strict. La table est celle de interpretation:ancrage_du_genre/3 : description : par_construction ;
% cartel, notice, savant : requis ; inconnu : par_construction hors mode strict, requis en mode strict. Le noyau seulement ; une ligne en
% erreur, ou sans description (figure), n'en a pas. marqueurs_sans_portee (amendement 3 du 19/12, D-r) : le nombre d'occurrences d'un marqueur de la liste M qui n'ont ouvert
% aucune portée (marqueur rattaché à un nom, parataxe, incise non fermée) : entier >= 0, obligatoire ; un usage d'entraînement exclut les documents où il n'est pas nul.
c_lecture(D, Ch, X, E) :-
    (   X == null -> err(Ch, "objet attendu", E)
    ;   noeud(D, raisonneur, "historique-t1t2") -> err(Ch, "la baseline n'a pas de lecture par genre", E)
    ;   \+ noeud(D, erreur, null) -> err(Ch, "une ligne en erreur n'a pas de lecture : rien n'y a été conclu", E)
    ;   noeud(D, figure, _) -> err(Ch, "un document sans description n'a pas de lecture : rien n'a été lu", E)
    ;   objet(Ch, X, [genre, ancrage, strict, marqueurs_sans_portee], [experience, figuration], E)
    ;   enfant(Ch, X, figuration, t_liste(c_requalification), E)
    ;   is_dict(X), noeud(X, figuration, _), \+ reglage_figuration(D),
        sous(Ch, figuration, C), err(C, "lecture.figuration sans versions.reglages.figuration", E)
    ;   enfant(Ch, X, genre, t_vocabulaire_chaines(["cartel", "notice", "description", "savant", "inconnu"]), E)
    ;   enfant(Ch, X, ancrage, t_vocabulaire_chaines(["requis", "par_construction"]), E)
    ;   enfant(Ch, X, strict, t_bool, E)
    ;   enfant(Ch, X, marqueurs_sans_portee, entier_positif_ou_nul, E)
    ;   enfant(Ch, X, experience, c_lecture_experience, E)
    ;   is_dict(X), noeud(X, genre, G), noeud(X, ancrage, A), noeud(X, strict, S),
        lecture_incoherente(G, A, S, Msg), err(Ch, Msg, E)
    % l'expérience du lecteur : appliquée si et seulement si l'ancrage est par construction (l'ancrage requis l'ignore, avec mention : appliquee faux) ;
    % lecture.experience et versions.reglages.experience sont présents ensemble ou absents ensemble (la commande écrit l'un et l'autre ou ni l'un ni l'autre)
    ;   is_dict(X), noeud(X, ancrage, "requis"), noeud(X, experience, Ex), is_dict(Ex), noeud(Ex, appliquee, true),
        sous(Ch, experience, C), err(C, "l'expérience n'est pas appliquée quand l'ancrage est requis (appliquee faux attendu)", E)
    ;   is_dict(X), noeud(X, ancrage, "par_construction"), noeud(X, experience, Ex), is_dict(Ex), noeud(Ex, appliquee, false),
        sous(Ch, experience, C), err(C, "l'expérience est appliquée quand l'ancrage est par construction (appliquee vrai attendu)", E)
    ;   is_dict(X), noeud(X, experience, _), \+ reglage_experience(D),
        sous(Ch, experience, C), err(C, "lecture.experience sans versions.reglages.experience : les deux sont présents ensemble ou absents ensemble", E)
    ;   is_dict(X), \+ noeud(X, experience, _), reglage_experience(D),
        sous(Ch, experience, C), err(C, "champ obligatoire absent : versions.reglages.experience est présent, lecture.experience l'est avec lui", E)
    ).
% versions.reglages.figuration est présent (la commande a reçu --figuration)
reglage_figuration(D) :- noeud(D, versions, V), noeud(V, reglages, R), noeud(R, figuration, _).
% une requalification de la trace de figuration
c_requalification(Ch, X, E) :-
    (   objet(Ch, X, [assertion, regle, avant, apres], [], E)
    ;   enfant(Ch, X, assertion, t_chaine, E)
    ;   enfant(Ch, X, regle, t_vocabulaire_chaines(["f1", "f2", "f3", "f4", "f5"]), E)
    ;   enfant(Ch, X, avant, t_chaine, E)
    ;   enfant(Ch, X, apres, t_vocabulaire_chaines(["oeuvre", "mentionne", "nie_ou_cache", "suppose"]), E)
    ).
% versions.reglages.experience est présent (la commande a reçu --experience)
reglage_experience(D) :- noeud(D, versions, V), noeud(V, reglages, R), noeud(R, experience, _).
% experience (facultatif ; seulement si la commande a reçu --experience) : {nom, appliquee} ; appliquee est faux quand l'ancrage est déjà requis (expérience ignorée)
c_lecture_experience(Ch, X, E) :-
    (   objet(Ch, X, [nom, appliquee], [], E)
    ;   enfant(Ch, X, nom, t_vocabulaire_chaines(["passe_narratif"]), E)
    ;   enfant(Ch, X, appliquee, t_bool, E)
    ).
lecture_incoherente("description", A, _, "le genre description est ancré par construction") :- A \== "par_construction".
lecture_incoherente(G, A, _, "les genres cartel, notice et savant demandent l'ancrage") :- memberchk(G, ["cartel", "notice", "savant"]), A \== "requis".
lecture_incoherente("inconnu", A, true, "le genre inconnu en mode strict demande l'ancrage") :- A \== "requis".
lecture_incoherente("inconnu", A, false, "le genre inconnu hors mode strict est lu comme une description") :- A \== "par_construction".

% --- Le manifeste ------------------------------------------------------------------------------------------------------------

manifeste(D, E) :-
    Base = [protocole, raisonneur, versions, entree, documents, erreurs, incomplets, lignes_vides, codes, duree_s,
            couts_ms, sha256_sortie],
    % 1.2 (amendement du 14/12) : le nombre de codes écrits appui_lexical_direct sans appui lexical, et la somme des omis par classe des
    % documents du lot (codes_omis_par_usage, {} si aucun document n'a l'option usages) : toujours écrits
    (   depuis_1_2(D)
    ->  append(Base, [codes_appui_lexical_direct_sans_appui_lexical, codes_omis_par_usage], Obl1), Fac = []
    ;   Obl1 = Base, Fac = []
    ),
    % 1.3 : les documents incomplets au seul sens diagnostique (`incomplets` compte ceux qui le sont au sens décisionnel)
    (   depuis_1_3(D) -> append(Obl1, [incomplets_diagnostiques], Obl2) ; Obl2 = Obl1 ),
    % 1.4 (F-37, A1, C3) : le nombre de documents sans description, comptés à part et exclus des agrégats de coûts
    (   depuis_1_4(D) -> append(Obl2, [documents_sans_description], Obl3) ; Obl3 = Obl2 ),
    % 1.5 (D0-b) : les documents du lot par valeur d'ancrage de la lecture
    (   depuis_1_5(D) -> append(Obl3, [documents_par_ancrage], Obl4) ; Obl4 = Obl3 ),
    % 1.10 : les codes écrits du lot par catégorie (les quatre clés toujours présentes)
    (   depuis_1_10(D) -> append(Obl4, [codes_par_categorie], Obl) ; Obl = Obl4 ),
    objet('', D, Obl, Fac, E).
manifeste(D, E) :- depuis_1_10(D), enfant('', D, codes_par_categorie, c_codes_par_categorie, E).
manifeste(D, E) :- depuis_1_2(D), enfant('', D, codes_appui_lexical_direct_sans_appui_lexical, entier_positif_ou_nul, E).
manifeste(D, E) :- depuis_1_2(D), enfant('', D, codes_omis_par_usage, c_omis_du_lot, E).
manifeste(D, E) :- depuis_1_3(D), enfant('', D, incomplets_diagnostiques, entier_positif_ou_nul, E).
manifeste(D, E) :- depuis_1_4(D), enfant('', D, documents_sans_description, entier_positif_ou_nul, E).
manifeste(D, E) :-
    depuis_1_4(D), noeud(D, documents, N), noeud(D, erreurs, Ne), noeud(D, documents_sans_description, Ns),
    integer(N), integer(Ne), integer(Ns), Ns > N - Ne,
    err(documents_sans_description, "il ne peut y avoir plus de documents sans description que de documents sans erreur (documents - erreurs)", E).
manifeste(D, E) :- depuis_1_5(D), enfant('', D, documents_par_ancrage, c_documents_par_ancrage(D), E).
manifeste(D, E) :- enfant('', D, protocole, c_protocole, E).
manifeste(D, E) :- enfant('', D, raisonneur, c_raisonneur(D), E).
manifeste(D, E) :- enfant('', D, versions, c_versions(D), E).
manifeste(D, E) :- enfant('', D, entree, t_chaine, E).
manifeste(D, E) :- member(K, [documents, erreurs, incomplets, lignes_vides]), enfant('', D, K, entier_positif_ou_nul, E).
manifeste(D, E) :- enfant('', D, codes, c_comptes, E).
manifeste(D, E) :- enfant('', D, duree_s, t_nombre, E).
manifeste(D, E) :- enfant('', D, sha256_sortie, t_chaine, E).
manifeste(D, E) :- enfant('', D, couts_ms, c_couts_manifeste, E).
manifeste(D, E) :-
    noeud(D, documents, N), noeud(D, erreurs, Ne), integer(N), integer(Ne), Ne > N,
    err(erreurs, "plus d'erreurs que de documents", E).
manifeste(D, E) :-
    noeud(D, documents, N), noeud(D, incomplets, Ni), integer(N), integer(Ni), Ni > N,
    err(incomplets, "plus d'incomplets que de documents", E).
manifeste(D, E) :-
    depuis_1_3(D), noeud(D, documents, N), noeud(D, incomplets, Ni), noeud(D, incomplets_diagnostiques, Nd),
    integer(N), integer(Ni), integer(Nd), Ni + Nd > N,
    err(incomplets_diagnostiques, "plus d'incomplets (décisionnels et diagnostiques) que de documents : un document n'est compté que d'un côté", E).
c_documents_par_ancrage(D, Ch, X, E) :-
    (   objet(Ch, X, [requis, par_construction], [], E)
    ;   enfant(Ch, X, requis, entier_positif_ou_nul, E)
    ;   enfant(Ch, X, par_construction, entier_positif_ou_nul, E)
    ;   noeud(D, raisonneur, "historique-t1t2"), is_dict(X), get_dict(K, X, V), V \== 0, sous(Ch, K, C),
        err(C, "la baseline n'a pas de lecture : 0 attendu", E)
    ).
entier_positif_ou_nul(Ch, X, E) :- \+ ( integer(X), X >= 0 ), err(Ch, "entier >= 0 attendu", E).
c_codes_par_categorie(Ch, X, E) :-
    classes_de_categorie(Cs),
    (   objet(Ch, X, Cs, [], E)
    ;   member(C, Cs), enfant(Ch, X, C, entier_positif_ou_nul, E)
    ).
c_comptes(Ch, X, E) :-
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(K, X, V), sous(Ch, K, C),
        (   \+ ( statuts_noyau(Ss), atom_string(A, K), memberchk(A, Ss) ) -> err(C, "statut inconnu du noyau", E)
        ;   entier_positif_ou_nul(C, V, E)
        )
    ).
% codes_omis_par_usage : un entier >= 0 par classe d'usage non retenue dans au moins un document du lot (la somme de leurs omis) ; {} si aucun
c_omis_du_lot(Ch, X, E) :-
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(K, X, V), sous(Ch, K, C),
        (   \+ ( atom_string(K, KS), memberchk(KS, ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]) ) -> err(C, "classe d'usage inconnue", E)
        ;   entier_positif_ou_nul(C, V, E)
        )
    ).
c_couts_manifeste(Ch, X, E) :-
    phases_couts(Ps),
    (   objet(Ch, X, [chargement|Ps], [], E)
    ;   enfant(Ch, X, chargement, t_nombre, E)
    ;   member(P, Ps), enfant(Ch, X, P, c_agregat, E)
    ).
c_agregat(Ch, X, E) :-
    X \== null,
    (   objet(Ch, X, [somme, moyenne, mediane, max], [documents], E)
    ;   member(K, [somme, moyenne, mediane, max]), enfant(Ch, X, K, t_nombre, E)
    ).
