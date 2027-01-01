/*  La commande publique (cahier des charges, § 10, livrable 2 ; docs/INTEGRATION_NOYAU.md, § 2 étape 2 et § 3 ;
    docs/NOYAU_0_4.md, § 7), en Prolog seul : ni Python, ni Janus.

    swipl oedipamaas/socle/commande.pl --base BASE --entree ENTREE.jsonl --sortie SORTIE.jsonl
    swipl oedipamaas/socle/commande.pl --base BASE --texte "Saint Jérôme dans son étude." --langue fr
    swipl oedipamaas/socle/commande.pl --aide

    Par défaut : le lecteur C7, puis codage.pl et le noyau 0.4 (le vérificateur certifie chaque preuve), sortie « noyau-0.4 »,
    qui se dit non qualifiée pour la production. Avec --raisonneur historique-t1t2 : l'ancien chemin (T1/T2), une baseline
    historique dont la sortie d'origine est gardée telle quelle dans le champ « historique ». Les deux chemins écrivent le
    protocole 1.4 (protocole.pl ; la 1.0 de noyau-0.3, la 1.1, la 1.2 et la 1.3 restent valides pour le validateur ; docs/USAGES_SORTIE.md pour
    les usages ; docs/INTEGRATION_NOYAU.md, « Protocole 1.3 », pour la complétude décisionnelle et diagnostique, F-27, et « Protocole 1.4 »
    pour le titre comme déclaration, F-37) ; chaque ligne écrite est contrôlée par son validateur avant d'être donnée.

    Le K du noyau : --k historique (par défaut : l'adaptateur du K historique, WordNet et WOLF, sans aucune convention ; la
    convention D30 de la comparaison avec 0.3 n'est active qu'avec --k-convention d30, et versions.k_mode la dit) ou
    --k DOSSIER (un K compilé, chargé par connaissances_k:charger/1, qui refuse un K non chargeable). Un K dont le manifeste
    porte usage(tests) est refusé (erreur k_d_essai_refuse, code 2) sauf avec --k-essai ; versions.k_mode dit alors
    « usage: tests », et aucun code n'est exploitable : les jugements d'essai restent distingués des jugements validés.

    ENTREE.jsonl : un document par ligne, {"id", "texte" | "titre" et "description", "langue", "genre", "options"} (§ 3) ;
    options : budget, delai_ms, diagnostic, usages (la liste des classes d'usage écrites ; usages_filtres le dit).
    SORTIE.jsonl : une ligne par document, dans l'ordre de l'entrée ; plus SORTIE.manifeste.json (comptes, versions, coûts
    par phase). Une ligne fautive donne une ligne « erreur » pour ce document, sans arrêter le lot. Chaque ligne est écrite et vidée
    dès que son document est traité (dans SORTIE.jsonl.partiel, renommé en SORTIE.jsonl à la fin normale du lot) : la mémoire ne
    grossit pas avec le nombre de documents (hors les analyses de la langue et les coûts mesurés, quelques nombres par document).
    Réglages : OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES (socle/udpipe.pl) ; Stanza : OEDIPAMAAS_ANALYSEUR=stanza et son
    dossier de modèles, --stanza DOSSIER ou OEDIPAMAAS_STANZA (aucun chemin par défaut) ; OEDIPAMAAS_REFONTE,
    OEDIPAMAAS_SURETE (le lecteur). BASE : le dossier de la base compilée (iconclass.qlf, wordnet.qlf, ressources.qlf,
    requetes_index.pl, que charger_requetes/2 charge par un requetes_index.qlf du même dossier : régénéré s'il est périmé).
    L'index doit avoir été compilé par le code chargé (requetes_index.code.empreinte, outils/requetes/compiler_tout.pl) : sinon la
    commande le refuse (index_perime, code 2), sauf OEDIPAMAAS_INDEX_PERIME=accepter (une expérience : chaque résultat porte alors
    versions.reglages.index_perime ; docs/INSTALLATION.md).
    La politique de préférence entre preuves admissibles : --preference historique (par défaut : le rangement d'avant, inchangé) ou
    rang_traduction_cumule (docs/POLITIQUE_PREFERENCE.md ; elle demande BASE/rangs_sens.pl, contrôlé comme l'index des requêtes :
    index_perime, code 2). Un réglage du lot entier ; versions.preference la dit, avec l'index.
    Le genre et le mode strict (protocole 1.5 ; docs/INTEGRATION_NOYAU.md, « Protocole 1.5 » ; docs/CHANTIER_R.md, § 4.1) : --strict (lot et
    --texte) ou l'option de document `options.strict` (booléen, qui l'emporte) ; par défaut, non strict. Le genre `description` est ancré par
    construction ; `cartel`, `notice`, `savant` demandent l'ancrage dans l'image (une assertion n'y garde la portée `represente` que si le
    texte la rattache à l'image) ; `inconnu` est lu comme une description, et, en mode strict, comme un genre non descriptif. Chaque ligne du
    noyau qui a un texte de figure écrit `lecture` {genre, ancrage, strict, marqueurs_sans_portee} (ce dernier : les occurrences d'un marqueur de la liste M qui n'ont ouvert
    aucune portée). Le récit rapporté (marqueurs_recit.pl) est actif pour tous les genres.
    La coordination des classes (docs/preuves/COORDINATION_DE_CLASSE.md) : --coordination-classes, DÉSACTIVÉE par défaut. Elle active la
    règle et son entrée au registre de renforcement (coordination_classes.pl) et n'accepte qu'une base dont les définitions et les
    requêtes ont été construites avec la même option (sinon index_perime) ; sans elle, rien ne change.
    Ce que le texte figure ou mentionne (docs/FIGURATION_ET_MENTION.md) : --figuration f1,f2,f3,f4,f5 (un sous-ensemble ; le noyau seulement ;
    DÉSACTIVÉE par défaut : sans elle, la sortie ne change pas). versions.reglages.figuration la dit ; avec --diagnostic (ou l'option de
    document `diagnostic`), lecture.figuration donne la trace des requalifications.
    (ce module est aussi une bibliothèque : analyser_documents/3 est l'ancien chemin T1/T2, inchangé ; commande.pl n'est
    que le point d'entrée)
*/
:- module(oedipamaas, [ analyser_documents/3,  % +Base, +Documents (dicts), -Resultats (dicts)
                        texte_et_titre/3,      % +Document, -Texte analysé, -Fin du titre (0 sans titre) : CHEMIN HISTORIQUE et outils, jamais le noyau
                        texte_de_figure/2,     % +Document, -Texte de figure (le chemin du noyau ; échoue s'il n'y en a pas) : F-37
                        declaration_de_titre/2, % +Document, -Déclaration de titre rendue telle quelle (échoue s'il n'y en a pas) : F-37
                        declaration_titre_texte/2, % +Document, -Le texte de genre titre, s'il y a aussi un champ titre et qu'il en diffère : F-37, A1 V3
                        assertions_de_figure/3, % +Base, +Document, -Assertions : les assertions que le chemin du noyau passe au codage (D0-b, D-r) ; voir sa description
                        main/1,                % +Argv : la commande (socle/commande.pl)
                        charger_requetes/2,    % +Base, -Statut : requetes_index par son .qlf (valide, ou régénéré)
                        controler_index_requetes/1,  % +Base : l'index a été produit par le code chargé, ou refus (index_perime)
                        code_de_sortie/2       % +Lignes, -Code : 1 si un document est en erreur_interne ou sortie_non_conforme
                      ]).
:- encoding(utf8).
:- use_module(library(main)).
:- use_module(library(json)).
:- use_module(json_fixe).     % toute écriture JSON comparée : la mise en forme ne dépend pas de la version de SWI-Prolog
:- use_module(library(optparse)).
:- use_module(library(crypto)).
:- use_module(library(memfile)).
:- use_module(udpipe).
:- use_module(interpretation).
:- use_module(alias_refutes, []).
:- use_module(marqueurs_recit).
:- use_module(assertions).
:- use_module(library(time)).
:- use_module(library(prolog_wrap)).
:- use_module(library(yall)).
% les bibliothèques que le lecteur, le noyau et la commande autochargeraient : chargées d'avance, pour qu'un délai ne
% interrompe jamais un chargement de bibliothèque (une exception en plein autochargement laisse la bibliothèque à demi
% chargée : « yall:must_be/2 inconnu » au document suivant)
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(assoc)).
:- use_module(library(option)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(modules)).
:- use_module(library(solution_sequences)).
:- use_module(protocole).
:- use_module(sortie_noyau).
:- use_module(empreinte_code).
:- use_module(coordination_classes, []).
:- use_module(autochargement, [resoudre_autochargements/0]).     % après yall : empreinte_code le charge
:- use_module(preference, [preparer_politique/3, texte_du_refus_d_en_tete/2, controler_registre/0]).
:- use_module('../k/cles', [variantes_fr_actives/0]).


version_moteur('1.0.0-j1').

% charger_base(+Base) : tout ce que les outils attendent : les ressources (charger_ressources), puis ce que seul
% T1/T2 demande (morphologie, index des libellés de raisonnement:preparer, couche de sens de la refonte).
% La séparation est sans changement de comportement : même ordre, mêmes gardes.
charger_base(Base) :-
    (   current_predicate(iconclass:n/1) -> true
    ;   charger_ressources(Base),
        charger_morphologie
    ),
    preparer_t1t2.

% charger_ressources(+Base) : ce que le lecteur et le noyau demandent de la base : Iconclass, WordNet et, s'il y est, le
% lexique des noms joints. Ni la
% morphologie, ni l'index de T1/T2, ni la couche de sens n'y sont : ils ne sont pas chargés, et le module
% raisonnement n'est pas nécessaire (docs/INTEGRATION_NOYAU.md, § 2, étape 1).
% Le lexique d'abord (ses faits ne dépendent ni d'Iconclass ni de WordNet) : un lexique refusé laisse iconclass:n/1
% indéfini, et charger_base/1, qui s'y fie pour ne pas recharger, lève la même erreur quand on le répète. Si Iconclass ou
% WordNet échoue ensuite, le lexique que cet appel a chargé est oublié (une autre base ne garde pas ses noms) ; un lexique
% présent avant l'appel est gardé.
charger_ressources(Base) :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> Avant = present ; Avant = absent ),
    charger_noms_joints(Base),
    (   catch(charger_iconclass_et_wordnet(Base), E, ( oublier_le_lexique_de_l_appel(Avant, Base), throw(E) )) -> true
    ;   oublier_le_lexique_de_l_appel(Avant, Base), fail
    ).

charger_iconclass_et_wordnet(Base) :-
    (   current_predicate(iconclass:n/1) -> true
    ;   forall(member(F, ['iconclass.qlf', 'wordnet.qlf']),
               ( directory_file_path(Base, F, C), load_files(C, [redefine_module(true)]) ))
    ).

oublier_le_lexique_de_l_appel(present, _).
oublier_le_lexique_de_l_appel(absent, Base) :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined)
    ->  directory_file_path(Base, 'noms_joints_index.pl', F), absolute_file_name(F, Source), oublier_lexique(Source)
    ;   true
    ).

% le lexique des noms joints par une particule (R-J, interpretation.pl) et des noms relationnels (R-P3) : chargé s'il est
% dans la base ; un lexique de la base sans les noms relationnels ou sans leurs nombres (§ 7.5), produit par un code
% antérieur, ou sans les noms joints (fichier tronqué), est refusé. Tout ce qui est levé est un error/2, les interruptions
% (échéance, abandon) exceptées, qui remontent telles quelles. Un lexique refusé, ou dont le chargement échoue (erreur levée, ou seulement écrite par
% load_files/2 : syntaxe, directive), est oublié avant que l'erreur remonte : le même appel lève la même erreur, et un
% lexique complet peut être chargé ensuite. Absent, rien n'est mis à sa place : le lecteur lève son erreur au premier texte
% qui le demande (interpretation:nom_joint_atteste/1) ; la commande l'exige au chargement (exiger_noms_joints/1 ;
% docs/CAMPAGNE_B_D1C.md, § 7). Un module noms_joints_index déjà présent (un test qui le fournit) est gardé.
charger_noms_joints(Base) :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> true
    ;   directory_file_path(Base, 'noms_joints_index.pl', F),
        (   exists_file(F) -> charger_lexique_de_la_base(F) ; true )
    ).

% oublié sur erreur ou échec seulement
charger_lexique_de_la_base(F) :-
    absolute_file_name(F, Source),
    (   catch(once(( charger_sans_erreur(Source), controler_lexique(F) )), E, ( oublier_lexique(Source), relever(E, F) )) -> true
    ;   oublier_lexique(Source), fail
    ).

% une erreur de chargement qui n'est pas un error/2 est enveloppée, avec le fichier et ce qui a été levé ou écrit
relever(E, F) :-
    (   ( E = error(_, _) ; E == '$aborted' ; interruption_de_ressource(E) )
    ->  throw(E)
    ;   throw(error(erreur_de_chargement(F, E),
                    context(charger_noms_joints/1, 'lexique des noms joints illisible : swipl outils/base/reconstruire_chaine.pl BASE')))
    ).

% la première erreur que load_files/2 écrit sans la lever est levée à son tour ; un export sans clause (fichier tronqué)
% est laissé à controler_lexique/1, qui nomme ce qui manque
:- thread_local erreur_de_chargement/1.
charger_sans_erreur(Source) :-
    retractall(erreur_de_chargement(_)),
    setup_call_cleanup(
        asserta((user:thread_message_hook(M, error, _) :-
                     \+ oedipamaas:export_sans_clause(M), assertz(oedipamaas:erreur_de_chargement(M)), fail), Ref),
        load_files(Source, [redefine_module(true)]),
        erase(Ref)),
    (   erreur_de_chargement(E) -> throw(E) ; true ).

export_sans_clause(undefined_export(noms_joints_index, P)) :-
    memberchk(P, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]).

controler_lexique(F) :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> true
    ;   throw(error(existence_error(noms_joints, F),
                    context(charger_noms_joints/1, 'lexique sans noms joints (R-J), fichier tronqué : swipl outils/base/reconstruire_chaine.pl BASE')))
    ),
    (   predicate_property(noms_joints_index:nom_relationnel(_), defined) -> true
    ;   throw(error(existence_error(noms_relationnels, F),
                    context(charger_noms_joints/1, 'lexique sans noms relationnels (R-P3), produit par un code antérieur : swipl outils/base/reconstruire_chaine.pl BASE')))
    ),
    (   predicate_property(noms_joints_index:nombre_relationnel(_, _), defined) -> true
    ;   throw(error(existence_error(nombres_des_noms_relationnels, F),
                    context(charger_noms_joints/1, 'lexique sans les nombres des noms relationnels (R-P, § 7.5), produit par un code antérieur : swipl outils/base/reconstruire_chaine.pl BASE')))
    ).

% unload_file/1 retire les clauses, mais un prédicat déclaré dynamique (liste vide) reste défini : il est aboli
oublier_lexique(Source) :-
    unload_file(Source),
    forall(member(P, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]), abolish(noms_joints_index:P)).

% la commande : le lexique est demandé au chargement, avant tout document
exiger_noms_joints(Base) :-
    charger_noms_joints(Base),
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> true
    ;   directory_file_path(Base, 'noms_joints_index.pl', F),
        throw(error(existence_error(file, F),
                    context(exiger_noms_joints/1, 'lexique des noms joints absent de la base : swipl outils/base/reconstruire_chaine.pl BASE (docs/INSTALLATION.md)')))
    ).

% la morphologie (T1/T2 et outils de compilation) : après WordNet, son index se construit au chargement
charger_morphologie :-
    module_property(oedipamaas, file(Ici)), file_directory_name(Ici, Dir),
    directory_file_path(Dir, 'morphologie.pl', Morpho),
    use_module(Morpho),
    morphologie:indexer.

% t1t2(+But) : un but de raisonnement.pl, par un appel dynamique : le code du chemin du noyau ne cite pas ce module (un module
% seulement cité existe pour current_module/1), et il n'est chargé que par charger_raisonnement/0
t1t2(But) :- Module = raisonnement, call(Module:But).

% raisonnement.pl (T1/T2) n'est chargé que par le chemin historique : le chemin du noyau ne le charge pas
charger_raisonnement :-
    (   module_property(raisonnement, file(_)) -> true      % (current_module/1 est vrai d'un module seulement cité)
    ;   module_property(oedipamaas, file(Ici)), file_directory_name(Ici, Dir),
        directory_file_path(Dir, 'raisonnement.pl', R), use_module(R)
    ).

% ce que seul T1/T2 demande : l'index des libellés, et la couche de sens de la refonte
preparer_t1t2 :-
    charger_raisonnement,
    t1t2(preparer),
    (   \+ getenv('OEDIPAMAAS_REFONTE', '1') -> true    % prototype de la refonte (banc d'essai) seulement
    ;   getenv('OEDIPAMAAS_SANS_SENS', _) -> true      % pour mesurer l'apport de la couche de sens
    ;   current_predicate(sens:aligne/3), sens:aligne(_, _, _) -> true
    ;   module_property(oedipamaas, file(Ici2)), file_directory_name(Ici2, Dir2),
        directory_file_path(Dir2, 'sens.pl', Sens), use_module(Sens), sens:aligner(_)
    ).

% ======================================================================================================================
% La commande : options, lot, protocole 1.0
% ======================================================================================================================

usage(Texte) :-
    Texte = "usage : swipl oedipamaas/socle/commande.pl --base BASE (--texte T [--langue fr|en] | --entree E.jsonl --sortie S.jsonl)
         [--genre G] [--raisonneur noyau|historique-t1t2] [--k historique|DOSSIER [--k-convention d30] [--k-essai]]
         [--budget N] [--delai-ms N] [--diagnostic] [--strict] [--experience passe_narratif] [--figuration f1,f2,f3,f4,f5] [--stanza DOSSIER] [--preference historique|rang_traduction_cumule]
         [--coordination-classes]
       swipl oedipamaas/socle/commande.pl --aide | --version
  --base BASE          le dossier de la base compilée (obligatoire)
  --texte T            un seul document ; sa ligne de sortie va sur la sortie standard (--langue fr par défaut)
  --entree, --sortie   un lot : un document JSON par ligne ; SORTIE.jsonl et SORTIE.manifeste.json
  --genre G            le genre des documents sans genre : titre, cartel, notice, description, savant, inconnu (par défaut)
                       (noyau : avec le genre titre, le texte est le titre de l'œuvre, rendu tel quel dans `declarations`, jamais lu)
  --raisonneur R       noyau (par défaut : le noyau 0.4, non qualifié pour la production) ou historique-t1t2 (la baseline)
  --k K                le K du noyau : historique (par défaut : WordNet et WOLF par l'adaptateur du K historique, sans aucune
                       convention) ou le dossier d'un K compilé (construire.pl), refusé s'il n'est pas chargeable
  --k-convention d30   avec le K historique : les conventions D30 de la comparaison avec 0.3 (chaque inventaire non vide déclaré
                       exhaustif, les sens de WOLF fondés par postulat) ; versions.k_mode les affiche, qualification.postulats
                       nomme celles que chaque code emploie
  --k-essai            accepte un K dont le manifeste porte usage(tests) (refusé sinon : k_d_essai_refuse, code 2) ; versions.k_mode
                       dit alors « usage: tests » et aucun code n'est exploitable (jugements d'essai, non validés)
  --budget N           le budget du noyau, en appuis examinés par requête (défaut : 300000)
  --delai-ms N         le délai par document, en millisecondes (défaut : 30000). Passé ce délai, le noyau rend ce qu'il a
                       calculé : le document est incomplet (complet: false, interruption), ses codes gardent leur complet.
                       La garde dure vaut 2 * délai + 5000 ms : au-delà, le document est en erreur delai_depasse, sans code.
                       Sur la baseline historique, le délai est une interruption dure (erreur delai_depasse).
  --preference P       la politique de préférence entre preuves admissibles, pour tout le lot : historique (par défaut : l'ordre
                       d'avant, inchangé) ou rang_traduction_cumule (à coût égal, le sens témoin de plus petit rang WordNet de la
                       traduction ; docs/POLITIQUE_PREFERENCE.md). En calcul complet et sous budget seul, ni l'une ni l'autre ne
                       change un statut ni une classe ; ce que le vérificateur accepte et l'exploitabilité non plus, sous réserve
                       que le vérificateur accepte toute combinaison compatible (observé, test T6, non démontré). SOUS DÉLAI (--delai-ms : la commande en a
                       toujours un, 30 s par défaut) rien n'est garanti : une politique change le moment où l'échéance tombe, donc
                       un code peut passer entre complet et incomplet (§ 6.3 du document). Elle demande l'index BASE/rangs_sens.pl (refus index_perime, code 2, s'il manque
                       ou s'il n'est pas celui du code chargé). Le noyau seulement. versions.preference la dit
  --diagnostic         ajoute au document la liste des notations sans condition suffisante (sans_suffisante)
  --strict             le mode strict, pour tout le lot (le noyau seulement) : un document de genre `inconnu` est lu comme un genre non descriptif
                       (l'ancrage dans l'image est requis), sans refus ; l'option de document `options.strict` (booléen) l'emporte. La ligne dit
                       le genre effectif, l'ancrage et le mode (`lecture`)
  --experience E       une expérience du lecteur, DÉSACTIVÉE par défaut (le noyau seulement) ; la seule : passe_narratif (étude E2 : avec l'ancrage par
                       construction, une proposition au passé fini non rattachée à l'image est `non_ancre` ; règle exacte en tête de la section « Le passé
                       narratif » de interpretation.pl). Sans effet, avec mention (lecture.experience.appliquee: false), sur un document au genre qui
                       requiert déjà l'ancrage (cartel, notice, savant, inconnu strict). Quand elle est demandée, chaque ligne dit `lecture.experience` et
                       versions.reglages.experience. Sans l'option, la sortie ne change pas
  --figuration REGLES  les règles de docs/FIGURATION_ET_MENTION.md, séparées par des virgules, parmi f1 à f5 ; DÉSACTIVÉE par défaut (le noyau
                       seulement). Elle retire l'appui de ce que le texte ne pose pas comme figuré, par trois réécritures seulement : portee
                       represente en source, portee represente en non_ancre, modalite affirme en non_affirme ; une assertion niée
                       (polarite neg) n'est pas réécrite. Quand elle est demandée, chaque ligne dit versions.reglages.figuration, et,
                       avec le diagnostic, lecture.figuration (la trace). Sans l'option, la sortie ne change pas
  --coordination-classes  la coordination des classes (un « et » d'un libellé de classe ou de genre exige ses termes ;
                       docs/preuves/COORDINATION_DE_CLASSE.md) ; DÉSACTIVÉE par défaut (le noyau seulement). Ses critères de mesure ne sont
                       pas tenus (docs/mesures/COORDINATION_DE_CLASSE_2612.md). La base doit avoir été construite avec la même option
                       (outils/base/reconstruire_chaine.pl BASE --coordination-classes), sinon refus index_perime. Sans l'option, la sortie ne
                       change pas
  --stanza DOSSIER     le dossier des modèles de Stanza (OEDIPAMAAS_ANALYSEUR=stanza ; aussi OEDIPAMAAS_STANZA)
  --aide, --version    cette aide ; les versions
  OEDIPAMAAS_SURETE    (environnement) les options de sûreté du lecteur, DÉSACTIVÉES par défaut ; discours et recit_passe
                       (docs/DISCOURS_SUR_L_OEUVRE.md : ce qu'une notice dit de l'œuvre sans le montrer est non_ancre) ne valent que sur le
                       noyau, quand l'ancrage est acquis par construction ; etiquettes (docs/ETIQUETTE_APPUI.md), de même : sans rien
                       retirer, un code dit de quoi parle son appui (perimetre_appui : oeuvre, mention ou indetermine ; le témoin,
                       perimetre) ; un code sans ce champ n'est pas pour autant appuyé par le contenu ; identites et oeuvre_sujet
                       (docs/PORTEE_NEGATION_MODALITE.md) ne valent que sur le noyau : avec historique-t1t2, elles sont sans effet
  OEDIPAMAAS_VARIANTES_FR
                       (environnement) 1 : un mot français qui n'a AUCUN sens dans un K compilé est cherché aussi sous ses
                       variantes d'orthographe (« soeur » sous « sœur », « sécheresse » sous « sècheresse ») ; DÉSACTIVÉE par
                       défaut ; toute autre valeur est une erreur. Sans effet avec --k historique et historique-t1t2.
                       versions.reglages.variantes_fr la dit. Sans elle, la sortie ne change pas
  code de sortie : 0 ; 1 si un document est en erreur_interne ou sortie_non_conforme ; 2 pour une erreur d'usage\n".

options_avec_valeur([base, entree, sortie, texte, langue, genre, raisonneur, budget, 'delai-ms', stanza, k, 'k-convention', preference, experience,
                     figuration]).
regle_de_figuration(R) :- memberchk(R, [f1, f2, f3, f4, f5]).
options_booleennes([diagnostic, strict, aide, version, 'k-essai', 'coordination-classes']).

% analyser_argv(+Argv, -Opts) : un dict ; une option inconnue, sans valeur ou invalide lève usage(format(Fmt, Args))
analyser_argv(Argv, Opts) :-
    argv_paires(Argv, Ps),
    catch(dict_pairs(O0, o, Ps), error(duplicate_key(K), _), throw(usage(format("option répétée : ~w", [K])))),
    valider_options(O0),
    Opts = O0.

argv_paires([], []).
argv_paires([A|R], Ps) :-
    (   atom_concat('--', Corps, A), Corps \== ''
    ->  (   sub_atom(Corps, Av, _, Ap, '='), Ap >= 0
        ->  sub_atom(Corps, 0, Av, _, Nom), sub_atom(Corps, _, Ap, 0, Val0), Valeur = vu(Val0), Reste = R
        ;   Nom = Corps, Valeur = rien, Reste = R
        ),
        argv_option(Nom, Valeur, Reste, Reste1, P),
        Ps = [P|Ps1], argv_paires(Reste1, Ps1)
    ;   throw(usage(format("argument inattendu : ~w", [A])))
    ).

argv_option(Nom, Valeur, Reste, Reste1, P) :-
    options_avec_valeur(Vs), options_booleennes(Bs),
    (   memberchk(Nom, Vs)
    ->  (   Valeur = vu(V) -> Reste1 = Reste
        ;   Reste = [V|Reste1], \+ atom_concat('--', _, V) -> true
        ;   throw(usage(format("l'option --~w demande une valeur", [Nom])))
        ),
        nom_cle(Nom, K), P = K-V
    ;   memberchk(Nom, Bs)
    ->  (   Valeur == rien -> true ; throw(usage(format("l'option --~w n'a pas de valeur", [Nom]))) ),
        Reste1 = Reste, P = Nom-true
    ;   throw(usage(format("option inconnue : --~w", [Nom])))
    ).
nom_cle('delai-ms', delai_ms) :- !.
nom_cle('k-convention', k_convention) :- !.
nom_cle(N, N).
nom_option(delai_ms, 'delai-ms') :- !.
nom_option(N, N).

valider_options(O) :-
    ( get_dict(raisonneur, O, R), \+ memberchk(R, [noyau, 'noyau-0.4', 'historique-t1t2'])
    -> throw(usage(format("--raisonneur : noyau ou historique-t1t2 (reçu : ~w)", [R]))) ; true ),
    forall(member(K, [budget, delai_ms]),
           (   get_dict(K, O, V), \+ ( atom_number(V, N), integer(N), N >= 1 )
           ->  nom_option(K, Nom), throw(usage(format("--~w : un entier >= 1 est attendu (reçu : ~w)", [Nom, V])))
           ;   true )),
    ( get_dict(langue, O, L), \+ memberchk(L, [fr, en]) -> throw(usage(format("--langue : fr ou en (reçu : ~w)", [L]))) ; true ),
    ( get_dict(genre, O, G), genres(Gs), \+ memberchk(G, Gs)
    -> throw(usage(format("--genre : ~w (reçu : ~w)", [Gs, G]))) ; true ),
    valider_options_preference(O),
    valider_options_strict(O),
    valider_options_experience(O),
    valider_options_figuration(O),
    valider_options_coordination(O),
    valider_options_k(O).

% --strict : le noyau seulement (la baseline lit sans genre ni ancrage : aucune option sans effet)
valider_options_strict(O) :-
    (   get_dict(strict, O, true), get_dict(raisonneur, O, 'historique-t1t2')
    ->  throw(usage(format("--strict ne vaut que pour le noyau : la baseline n'a pas de lecture par genre", [])))
    ;   true
    ).

% --experience : une expérience connue (passe_narratif), le noyau seulement (la baseline n'a pas de lecture par genre : aucune option sans effet)
valider_options_experience(O) :-
    (   get_dict(experience, O, E)
    ->  (   E == passe_narratif -> true
        ;   throw(usage(format("--experience : passe_narratif est la seule expérience (reçu : ~w)", [E])))
        ),
        (   get_dict(raisonneur, O, 'historique-t1t2')
        ->  throw(usage(format("--experience ne vaut que pour le noyau : la baseline n'a pas de lecture par genre", [])))
        ;   true
        )
    ;   true
    ).

% --coordination-classes : le noyau seulement (aucune option sans effet)
valider_options_coordination(O) :-
    (   get_dict('coordination-classes', O, true), get_dict(raisonneur, O, 'historique-t1t2')
    ->  throw(usage(format("--coordination-classes ne vaut que pour le noyau : la baseline n'emploie pas l'index des requêtes", [])))
    ;   true
    ).

% --figuration : des règles connues, sans répétition, le noyau seulement
valider_options_figuration(O) :-
    (   get_dict(figuration, O, V)
    ->  regles_de_l_option(V, Rs),
        (   Rs \== [], forall(member(R, Rs), regle_de_figuration(R)), sort(Rs, Ss), same_length(Rs, Ss) -> true
        ;   throw(usage(format("--figuration : des règles parmi f1, f2, f3, f4, f5, séparées par des virgules, sans répétition (reçu : ~w)", [V])))
        ),
        (   get_dict(raisonneur, O, 'historique-t1t2')
        ->  throw(usage(format("--figuration ne vaut que pour le noyau : la baseline n'a pas de lecture par genre", [])))
        ;   true
        )
    ;   true
    ).
regles_de_l_option(V, Rs) :- atomic_list_concat(Rs, ',', V).

% la politique de préférence : une politique enregistrée (preference.pl) ; le noyau seulement (la baseline n'a pas de préférence)
valider_options_preference(O) :-
    (   get_dict(preference, O, P)
    ->  (   preference:politique_connue(P) -> true
        ;   findall(N, preference:politique(N, _, _), Ns0), sort(Ns0, Ns),
            throw(usage(format("--preference : ~w (reçu : ~w)", [Ns, P])))
        ),
        (   get_dict(raisonneur, O, 'historique-t1t2')
        ->  throw(usage(format("--preference ne vaut que pour le noyau : la baseline n'a pas de préférence entre preuves", [])))
        ;   true
        )
    ;   true
    ).

% le K : historique, ou un dossier existant ; la convention D30 et l'essai se disent avec le bon K (aucune option sans effet)
valider_options_k(O) :-
    ( get_dict(k, O, K) -> true ; K = historique ),
    (   K \== historique, \+ exists_directory(K)
    ->  throw(usage(format("--k : historique ou le dossier d'un K compilé (reçu : ~w)", [K])))
    ;   true ),
    (   get_dict(k_convention, O, C)
    ->  (   C \== d30 -> throw(usage(format("--k-convention : d30 est la seule convention (reçu : ~w)", [C])))
        ;   K \== historique -> throw(usage(format("--k-convention ne vaut que pour le K historique (--k historique)", [])))
        ;   true )
    ;   true ),
    (   get_dict('k-essai', O, true), K == historique
    ->  throw(usage(format("--k-essai ne vaut que pour un K compilé (--k DOSSIER) dont le manifeste porte usage(tests)", [])))
    ;   true ),
    (   get_dict(raisonneur, O, 'historique-t1t2'), ( get_dict(k, O, _) ; get_dict(k_convention, O, _) ; get_dict('k-essai', O, _) )
    ->  throw(usage(format("--k, --k-convention et --k-essai ne valent que pour le noyau : la baseline n'a pas de K", [])))
    ;   true ).

% main(+Argv) : la commande. Le code de sortie : 0 ; 1 si un document est en erreur_interne ou sortie_non_conforme
% (code_de_sortie/2) ; 2 pour une erreur d'usage
main(Argv) :-
    set_stream(user_output, encoding(utf8)), set_stream(user_error, encoding(utf8)),
    catch(analyser_argv(Argv, Opts), usage(format(Fmt, Args)), echec_d_usage(Fmt, Args)),
    (   get_dict(aide, Opts, true) -> usage(U), format("~s", [U])
    ;   get_dict(version, Opts, true) -> afficher_version
    ;   \+ get_dict(base, Opts, _) -> echec_d_usage("--base est requis", [])
    ;   get_dict(base, Opts, B), \+ exists_directory(B) -> echec_d_usage("--base : dossier introuvable : ~w", [B])
    ;   executer(Opts, Code), ( Code =:= 0 -> true ; halt(Code) )
    ).

echec_d_usage(Fmt, Args) :-
    usage(U),
    format(user_error, "oedipamaas : ", []), format(user_error, Fmt, Args), format(user_error, "~n~s", [U]),
    halt(2).

% une erreur de K nommée par son code (k_non_chargeable, k_d_essai_refuse) : code de sortie 2, sans le texte d'usage
echec_nomme(Code, Fmt, Args) :-
    format(user_error, "oedipamaas : ~w : ", [Code]), format(user_error, Fmt, Args), nl(user_error),
    halt(2).

afficher_version :-
    version_moteur(Vm), version_protocole(Vp), satisfaction:version_noyau(Vn),
    format("oedipamaas ~w ; protocole ~s ; ~w~n", [Vm, Vp, Vn]).

% code_de_sortie(+Lignes, -Code) : 1 dès qu'un document est en erreur_interne ou en sortie_non_conforme, 0 sinon ; Lignes :
% les dicts de sortie (ou leur relecture JSON), en mode --texte comme en lot
code_de_sortie(Lignes, Code) :-
    (   member(L, Lignes), is_dict(L), get_dict(erreur, L, E), is_dict(E), get_dict(code, E, C),
        memberchk(C, ["erreur_interne", sortie_non_conforme, erreur_interne, "sortie_non_conforme"])
    ->  Code = 1
    ;   Code = 0
    ).

executer(Opts, Code) :-
    get_dict(base, Opts, Base),
    % avant tout chargement : le contrôle de la chaîne de la base compare les empreintes à ce réglage
    ( get_dict('coordination-classes', Opts, true) -> coordination_classes:activer_coordination_classes ; true ),
    ( get_dict(stanza, Opts, Sd) -> setenv('OEDIPAMAAS_STANZA', Sd) ; true ),
    ( get_dict(raisonneur, Opts, R0), R0 == 'historique-t1t2' -> Raisonneur = historique ; Raisonneur = noyau ),
    ( get_dict(genre, Opts, G) -> true ; G = inconnu ),
    ( get_dict(budget, Opts, Bn) -> atom_number(Bn, Budget) ; satisfaction:budget(Budget) ),
    ( get_dict(delai_ms, Opts, Dn) -> atom_number(Dn, Delai) ; delai_par_defaut(Delai) ),
    ( get_dict(diagnostic, Opts, true) -> Diag = true ; Diag = false ),
    ( get_dict(strict, Opts, true) -> Strict = true ; Strict = false ),
    ( get_dict(experience, Opts, Xp) -> true ; Xp = aucune ),
    ( get_dict(figuration, Opts, Fg0) -> regles_de_l_option(Fg0, Fg1), sort(Fg1, Fg) ; Fg = aucune ),
    ( get_dict(texte, Opts, Texte), Texte \== '' -> Mode = texte(Texte)
    ; get_dict(entree, Opts, E), get_dict(sortie, Opts, S) -> Mode = lot(E, S)
    ; echec_d_usage("--texte, ou --entree et --sortie, est requis", [])
    ),
    ( get_dict(langue, Opts, L) -> true ; L = fr ),
    % OEDIPAMAAS_VARIANTES_FR : lue ici, une fois, avant tout document ; une valeur inconnue est une erreur
    ( variantes_fr_actives -> true ; true ),
    % le K du noyau, choisi et chargé d'abord : un K refusé (non chargeable, ou d'essai sans --k-essai) est une erreur d'usage
    % (code 2), avant tout document
    ( Raisonneur == noyau -> choisir_k(Opts, KInfo) ; KInfo = aucun ),
    ( get_dict(preference, Opts, Pref) -> true ; Pref = historique ),
    catch(catch(( preparer_la_preference(Raisonneur, Pref, Base, PrefDesc),
                  Ctx = ctx{base: Base, raisonneur: Raisonneur, genre: G, budget: Budget, delai: Delai, diagnostic: Diag, strict: Strict, experience: Xp, figuration: Fg, k: KInfo,
                            preference: Pref, preference_desc: PrefDesc},
                  lancer(Mode, L, Ctx, Code) ),
                error(existence_error(reglage, Nom), _),
                echec_d_usage("le réglage ~w est requis (--stanza DOSSIER)", [Nom])),
          error(index_perime(_, TexteRefus), _),
          echec_nomme(index_perime, "~s", [TexteRefus])).

% la politique de préférence, préparée une fois, avant le premier document et hors délai (docs/POLITIQUE_PREFERENCE.md, §§ 4.3 et 7.7) :
% historique ne lit rien ; une politique à index charge et contrôle le sien (refus index_perime, code 2 : jamais un repli). La baseline
% n'a pas de politique (aucune description). Une dérogation acceptée (OEDIPAMAAS_INDEX_PERIME=accepter) marque aussi
% versions.reglages.index_perime (reglages/2), comme pour la chaîne des requêtes.
preparer_la_preference(historique, _, _, aucune) :- !.          % la baseline : aucune politique
preparer_la_preference(noyau, Pref, Base, Desc) :-
    nb_setval(index_rangs_perime, aucun),
    catch(controler_registre, error(Er, _), echec_nomme(registre_de_politiques_modifie, "~q", [Er])),
    catch(preparer_politique(Pref, Base, Desc), Err,
          (   Err = error(E, _), texte_du_refus_d_en_tete(E, Texte)
          ->  echec_nomme(index_rangs_refuse, "~s", [Texte])
          ;   throw(Err)
          )),
    (   is_dict(Desc.index), get_dict(perime, Desc.index, Marque) -> nb_setval(index_rangs_perime, Marque) ; true ).

% --- Le K du noyau -------------------------------------------------------------------------------------------------------------
%
% choisir_k(+Opts, -KInfo) : KInfo : k{module, version, mode, options, usage}, le K que le noyau interroge (K:sens/4, K:fondement/2…) :
%   --k historique (défaut) : l'adaptateur du K historique (k/adaptateur_historique.pl), sans convention, sauf --k-convention d30 ;
%   --k DOSSIER : un K compilé, que connaissances_k:charger/1 charge ou refuse (code k_non_chargeable) ; usage(tests) refusé
%   (code k_d_essai_refuse) sauf avec --k-essai. Aucun repli : un K qui ne se charge pas n'est jamais remplacé par un autre.

choisir_k(Opts, KInfo) :-
    ( get_dict(k, Opts, K0) -> true ; K0 = historique ),
    module_property(oedipamaas, file(Ici)), file_directory_name(Ici, Socle), file_directory_name(Socle, Racine),
    directory_file_path(Racine, k, DirK),
    (   K0 == historique -> charger_adaptateur(Opts, DirK, KInfo)
    ;   charger_k_compile(K0, Opts, DirK, KInfo)
    ).

charger_adaptateur(Opts, DirK, k{module: adaptateur_historique, version: Version, mode: "historique", options: Os, usage: "normal"}) :-
    directory_file_path(DirK, 'adaptateur_historique.pl', F), use_module(F, []),
    % les conventions sont explicites : sans --k-convention, aucune (même si OEDIPAMAAS_ADAPTATEUR_OPTIONS en demande)
    (   get_dict(k_convention, Opts, d30) -> Conv = [exhaustivite(convention_d30), wolf(convention_d30)] ; Conv = [] ),
    adaptateur_historique:definir_options(Conv),
    adaptateur_historique:options_actives(Actives),
    maplist([O, S]>>format(string(S), "~q", [O]), Actives, Os),
    adaptateur_historique:version(V0), format(string(Version), "~w", [V0]).

charger_k_compile(Dossier, Opts, DirK, k{module: connaissances_k, version: Version, mode: Mode, options: [], usage: Usage}) :-
    directory_file_path(DirK, 'connaissances_k.pl', F), use_module(F, []),
    catch(connaissances_k:charger(Dossier), error(E, _),
          ( message_texte(error(E, _), Msg), echec_nomme(k_non_chargeable, "le K ~w est refusé : ~s", [Dossier, Msg]) )),
    connaissances_k:usage(U), connaissances_k:mode(M), connaissances_k:version(V0),
    atom_string(U, Usage), atom_string(M, Mode), format(string(Version), "~w", [V0]),
    (   Usage == "tests", \+ get_dict('k-essai', Opts, true)
    ->  echec_nomme(k_d_essai_refuse, "le manifeste du K ~w porte usage(tests) (jugements d'essai, non validés) ; --k-essai l'accepte, et la sortie le dit (versions.k_mode.usage) sans jamais rendre un code exploitable", [Dossier])
    ;   true
    ).

% --- Le lot ------------------------------------------------------------------------------------------------------------------

% A2, C1 restreint au noyau : le chemin historique (gelé) garde en mode --texte l'item de 16e54e6, sans passer par lire_entree/3 (un texte
% blanc donne alors erreur_historique, code 0). Le noyau n'accepte que ce que lire_entree/3 accepte.
lancer(texte(T), L, Ctx, Code) :-
    atom_string(T, S),
    (   Ctx.raisonneur == historique
    ->  Item = item(1, ok(_{id: "texte", texte: S, langue: L, genre: Ctx.genre, options: _{}})), Refus = non
    ;   atom_string(L, LS), atom_string(Ctx.genre, GS),
        % A1, C1 : le mode --texte du noyau n'accepte que ce que lire_entree/3 accepte (le même refus que le lot : texte_absent pour un texte blanc)
        lire_entree(_{id: "texte", texte: S, langue: LS, genre: GS}, R, Ctx.genre),
        (   R = ok(Doc) -> Item = item(1, ok(Doc)), Refus = non
        ;   R = erreur(Cd, Ch, Msg), Item = item(1, erreur("texte", Cd, Ch, Msg)), Refus = oui
        )
    ),
    preparer(Ctx, [Item], Vs, _, Prep),
    ligne_gardee(Prep, Ctx, Vs, Item, Ligne-_),
    ecrire_ligne(current_output, Ligne),
    code_de_sortie([Ligne], Code0),
    % une entrée refusée en mode --texte du noyau est un échec de la commande : code 1 (comme avant le lot D0, où le texte blanc faisait échouer main)
    (   Refus == oui -> Code is max(1, Code0) ; Code = Code0 ).
lancer(lot(E, S), _, Ctx, Code) :-
    get_time(T0),
    (   catch(lire_entree_jsonl(E, Ctx, Items, Vides), error(existence_error(source_sink, _), _), fail)
    ->  true
    ;   echec_d_usage("--entree : fichier illisible : ~w", [E])
    ),
    preparer(Ctx, Items, Vs, Chargement, Prep),
    % chaque ligne est écrite puis vidée dès qu'elle est établie (flux) : rien de ce qui grossit avec le nombre de documents ne garde
    % les lignes ; le manifeste se calcule sur les comptes cumulés (compte_initial/1, compter_ligne/4)
    % les lignes vont dans S.partiel (même dossier que S : le renommage est atomique), un fichier écrasé au démarrage ; S n'est remplacé
    % qu'à la fin normale du lot. Sur une exception en plein lot, ou un lot à deux politiques (R3), S et le manifeste d'un lancement
    % précédent restent intacts et cohérents entre eux (comme avant le flux), et S.partiel reste sur le disque pour le diagnostic
    compte_initial(C0),
    atom_concat(S, '.partiel', Partiel),
    setup_call_cleanup(open(Partiel, write, Out, [encoding(utf8)]),
                       parcourir(Ctx, Vs, Prep, Items, ecrire_et_compter(Out), C0, Compte),
                       close(Out)),
    verifier_politique_du_lot(Vs, Compte),          % R3 : avant le renommage, un lot refusé ne remplace pas S
    rename_file(Partiel, S),
    get_time(T1), Duree is T1 - T0,
    manifeste_du_lot(Ctx, Vs, E, S, Compte, Vides, Chargement, Duree, M),
    file_name_extension(Racine, _, S), atom_concat(Racine, '.manifeste.json', FM),
    verifier_manifeste(M, Compte.politiques),
    setup_call_cleanup(open(FM, write, Mo, [encoding(utf8)]), json_fixe_ecrire(Mo, M, [width(80)]), close(Mo)),
    N = Compte.documents, Ne = Compte.erreurs,
    % A1, C3 : la durée par document ne compte pas les documents sans description (rien n'y a été analysé)
    NAnalyses is N - Compte.sans_description,
    (   NAnalyses =:= 0 -> Ms = 0 ; Ms is round(1000 * Duree / NAnalyses) ),
    json_fixe_ecrire(current_output, _{documents: N, erreurs: Ne, incomplets: M.incomplets, ms_par_document: Ms,
                                       chargement_ms: M.couts_ms.chargement}, [width(0)]), nl,
    Code = Compte.code.

% ecrire_et_compter(+Out, +Ligne-Mesures, +Compte0, -Compte) : la ligne est écrite et vidée, puis comptée (elle n'est pas gardée)
ecrire_et_compter(Out, Ligne-Mes, C0, C) :-
    ecrire_ligne(Out, Ligne), flush_output(Out),
    compter_ligne(Ligne, Mes, C0, C).

% Le compte du lot (les seules choses que le manifeste et le résumé lisent des lignes) : documents, erreurs, incomplets, sans_description (A1, C3), codes par
% statut, couts (par phase, la liste des valeurs mesurées : les agrégats de phase en ont besoin, médiane comprise : un petit nombre par
% document, jamais une ligne), langues des documents, code de sortie, sans_appui (les codes écrits d'usage appui_lexical_direct sans appui
% lexical, protocole 1.2), omis (la liste des classe-somme des omis par classe, des documents qui ont l'option usages ; omis_de_ligne/3),
% politiques (les versions.politique distinctes des lignes, pour le contrôle du lot ; protocole:politique_portee/2), categories (les codes
% écrits par catégorie, protocole 1.10).
compte_initial(compte{documents: 0, erreurs: 0, incomplets: 0, incomplets_diag: 0, sans_description: 0, ancrage: [], statuts: [], couts: Cs, langues: [], code: 0, sans_appui: 0, omis: [], politiques: [], categories: []}) :-
    findall(P-[], ( phases_couts(Phs), member(P, Phs) ), Cs).

compter_ligne(L, Mes, C0, C) :-
    N is C0.documents + 1,
    (   get_dict(erreur, L, E), E \== null -> Ne is C0.erreurs + 1 ; Ne = C0.erreurs ),
    % incomplet : tout document interrompu, par le budget ou par le délai (la garde dure y compte, parmi les erreurs aussi)
    (   get_dict(interruption, L, I), I \== null -> Ni is C0.incomplets + 1 ; Ni = C0.incomplets ),
    % incomplet au seul sens diagnostique (F-27) : complet au sens décisionnel, sans erreur, et une nécessaire interrompue
    (   get_dict(erreur, L, null), get_dict(interruption, L, null), get_dict(complet_diagnostic, L, false)
    ->  Nd is C0.incomplets_diag + 1 ; Nd = C0.incomplets_diag ),
    findall(S, ( get_dict(codes, L, Cs), is_list(Cs), member(Co, Cs), S0 = Co.satisfaction.statut, atom_string(S, S0) ), Ss),
    foldl(ajouter_statut, Ss, C0.statuts, Sts),
    maplist(ajouter_couts(L, Mes), C0.couts, Couts),
    (   get_dict(versions, L, Vl), get_dict(langues, Vl, Lg), is_dict(Lg), get_dict(texte, Lg, La)
    ->  sort([La|C0.langues], Las) ; Las = C0.langues ),
    code_de_sortie([L], Cd), Code is max(C0.code, Cd),
    aggregate_all(count, ( get_dict(codes, L, Cs2), is_list(Cs2), member(C2, Cs2), get_dict(usage, C2, U2), usage_sans_appui_lexical(U2) ), Sa1),
    Sa is C0.sans_appui + Sa1,
    omis_de_ligne(L, C0.omis, Omis),
    (   get_dict(figure, L, "sans_description") -> Nsd is C0.sans_description + 1 ; Nsd = C0.sans_description ),
    (   get_dict(lecture, L, Lec), get_dict(ancrage, Lec, An0), atom_string(An, An0) -> ajouter_statut(An, C0.ancrage, Anc) ; Anc = C0.ancrage ),
    politique_portee(L, Politique), sort([Politique|C0.politiques], Politiques),
    findall(Cat, ( get_dict(codes, L, Cs3), is_list(Cs3), member(Co3, Cs3), atom_string(Cat, Co3.categorie.classe) ), Cats),
    foldl(ajouter_statut, Cats, C0.categories, Categories),
    C = C0.put(_{documents: N, erreurs: Ne, incomplets: Ni, incomplets_diag: Nd, sans_description: Nsd, ancrage: Anc, statuts: Sts, couts: Couts, langues: Las, code: Code, sans_appui: Sa, omis: Omis, politiques: Politiques, categories: Categories}).

ajouter_statut(S, Ps0, Ps) :-
    (   select(S-N0, Ps0, Ps1) -> N is N0 + 1, Ps = [S-N|Ps1] ; Ps = [S-1|Ps0] ).

% les valeurs de la phase des documents mesurés (les documents sans erreur)
ajouter_couts(L, Mes, P-Vs0, P-Vs) :-
    % A1, C3 : un document sans description (rien n'a été analysé) n'entre pas dans les agrégats de coûts : il est compté à part
    (   Mes = m(Couts, _), get_dict(erreur, L, null), \+ get_dict(figure, L, _), get_dict(P, Couts, V), number(V) -> Vs = [V|Vs0] ; Vs = Vs0 ).

% verifier_politique_du_lot(+Versions, +Compte) (R3) : toutes les lignes écrites portent la versions.politique que le manifeste portera
% (celle de Versions)
verifier_politique_du_lot(Vs, Compte) :-
    valider_politique_du_lot(Compte.politiques, _{documents: Compte.documents, versions: Vs}, Es),
    (   Es == [] -> true ; throw(error(manifeste_non_conforme(Es), _)) ).

% le manifeste, puis le lot (R3, de nouveau, sur le manifeste construit) : les lignes écrites et lui portent la même versions.politique
verifier_manifeste(M, Politiques) :-
    atom_json_dict_ecrit(M, M1), valider_manifeste(M1, Es0),
    valider_politique_du_lot(Politiques, M, Es1),
    append(Es0, Es1, Es),
    (   Es == [] -> true ; throw(error(manifeste_non_conforme(Es), _)) ).

% lire_entree_jsonl(+Fichier, +Ctx, -Items, -LignesVides) : Items [item(N, ok(Doc)) | item(N, erreur(Id, Code, Champ, Msg))],
% dans l'ordre ; une ligne vide ou d'espaces n'est pas un document : elle ne donne aucun item, et se compte
lire_entree_jsonl(F, Ctx, Items, Vides) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes(S, 1, 0, Ctx, Items, Vides), close(S)).
lire_lignes(S, N, V0, Ctx, Items, V) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Items = [], V = V0
    ;   split_string(L, "", " \t\r", [""]) -> N1 is N + 1, V1 is V0 + 1, lire_lignes(S, N1, V1, Ctx, Items, V)
    ;   Items = [I|R], item_de_ligne(N, L, Ctx, I), N1 is N + 1, lire_lignes(S, N1, V0, Ctx, R, V)
    ).
item_de_ligne(N, L, Ctx, item(N, R)) :-
    (   catch(atom_json_dict(L, D, []), error(syntax_error(_), _), D = ligne_illisible("JSON invalide"))
    ->  true
    ;   D = ligne_illisible("JSON invalide")
    ),
    (   D = ligne_illisible(M0)
    ->  format(string(Msg), "ligne ~d : ~s", [N, M0]), R = erreur(null, ligne_illisible, '', Msg)
    ;   lire_entree(D, R0, Ctx.genre),
        (   R0 = erreur(Code, Champ, Msg0)
        ->  ( is_dict(D), get_dict(id, D, Id), id_connu(Id) -> true ; Id = null ),
            format(string(Msg), "ligne ~d : ~s", [N, Msg0]), R = erreur(Id, Code, Champ, Msg)
        ;   R = R0
        )
    ).
id_connu(Id) :- ( integer(Id) ; string(Id), Id \== "" ).

message_texte(E, M) :- message_to_codes(E, M).

% --- Le traitement des documents ---------------------------------------------------------------------------------------

% preparer(+Ctx, +Items, -Versions, -ChargementMs, -Prep) : charge le chemin (base, K, politique), puis fait ce qui se fait une fois pour
% tout le lot (l'analyse de chaque langue) ; Prep sert à parcourir/7. Avant le premier document, les autochargements du code du dépôt sont
% résolus (docs/AUTOCHARGEMENT_DELAI.md) : aucun ne doit avoir lieu sous le délai d'un document
preparer(Ctx, Items, Vs, ChargementMs, Prep) :-
    findall(Doc, member(item(_, ok(Doc)), Items), Valides),
    findall(L, ( member(D, Valides), get_dict(langue, D, L) ), Ls0), sort(Ls0, Langues),
    (   Valides == [] -> ChargementMs = 0.0
    ;   mesure_mur(charger_chemin(Ctx, Langues), ChargementMs)
    ),
    versions_du_chemin(Ctx, Vs, V0),
    (   Ctx.raisonneur == noyau -> preparer_noyau(Items, Prep)
    ;   preparer_historique(Items, V0, Prep)
    ),
    resoudre_autochargements.

% parcourir(+Ctx, +Vs, +Prep, +Items, +Pour, +E0, -E) : la ligne de chaque item, dans l'ordre, est donnée à Pour au moment où elle est établie :
% call(Pour, Ligne-Mesures, E0, E1), en fil d'état ; aucune liste de lignes n'est construite. Un item en erreur donne sa ligne comme les autres.
parcourir(_, _, _, [], _, E, E).
parcourir(Ctx, Vs, Prep, [Item|Items], Pour, E0, E) :-
    ligne_gardee(Prep, Ctx, Vs, Item, Ligne-Mes),
    call(Pour, Ligne-Mes, E0, E1),
    parcourir(Ctx, Vs, Prep, Items, Pour, E1, E).

% ligne_gardee(+Prep, +Ctx, +Vs, +Item, -Ligne-Mesures) : une_ligne/5 gardée par document (docs/AUTOCHARGEMENT_DELAI.md, « La garde par
% document »). La série (parcourir/7, --texte) et les fils du lot parallèle (lot_parallele.pl) passent par ici.
ligne_gardee(Prep, Ctx, Vs, Item, Ligne) :-
    garder_la_ligne(Ctx, Vs, Item, une_ligne(Prep, Ctx, Vs, Item), Ligne).

% garder_la_ligne(+Ctx, +Vs, +Item, :Etablir, -Ligne-Mesures) : la garde d'un document autour de call(Etablir, Ligne-Mesures). La ligne
% établie est rendue telle quelle. Une exception levée hors du calcul du document (le recompte des marqueurs, la déclaration, les usages,
% la ligne…), ou un échec, ne perd pas le lot : le document est en erreur_interne, visible (code de sortie 1, compté au manifeste), et le
% lot continue. L'arrêt demandé (unwind(_), '$aborted') n'est pas retenu.
:- meta_predicate garder_la_ligne(+, +, +, 1, -).
garder_la_ligne(Ctx, Vs, Item, Etablir, Ligne) :-
    (   catch(call(Etablir, L0), E, true)
    ->  (   var(E) -> Ligne = L0
        ;   arret_demande(E) -> throw(E)
        ;   ( E = error(resource_error(_), _) -> garbage_collect ; true ),
            message_de_la_garde(E, Texte),
            string_concat("exception hors du calcul du document : ", Texte, Msg),
            ligne_de_remplacement(Ctx, Vs, Item, Msg, Ligne)
        )
    ;   ligne_de_remplacement(Ctx, Vs, Item, "la ligne du document n'a pas pu être établie (échec sans exception)", Ligne)
    ).

arret_demande(E) :- ( E = unwind(_) -> true ; E == '$aborted' ).

% le message d'une exception retenue par la garde : les variables d'une copie du terme sont numérotées (A, B…) avant l'écriture, aucune
% n'est nommée par son adresse, et la même faute donne le même message à l'octet
message_de_la_garde(E, Texte) :-
    copy_term_nat(E, Copie),
    numbervars(Copie, 0, _),
    message_texte(Copie, Texte).

% l'état du document est remis, puis sa ligne en erreur, contrôlée comme les autres
ligne_de_remplacement(Ctx, Vs, item(_, Lu), Msg, Ligne-m(erreur)) :-
    nb_setval(delai_actif, false), nb_setval(verification_limite, aucune),
    id_du_document_lu(Lu, Id),
    print_message(error, format("document ~q : ~s", [Id, Msg])),
    erreur_interne_du_document(Ctx, Vs, Lu, Msg, L0),
    valider_ligne(Ctx, Vs, L0, Ligne).

id_du_document_lu(ok(Doc), Doc.id).
id_du_document_lu(erreur(Id, _, _, _), Id).

% erreur_interne_du_document(+Ctx, +Versions, +Lu, +Message, -Ligne) : la ligne erreur_interne d'un document établie hors de son calcul
% (la garde ; le document abandonné du lot parallèle). Lu : ok(Doc) ou erreur(Id, …). Comme les autres erreur_interne (A1, C8) : sur le
% chemin du noyau, les langues du document et la déclaration de son titre. La déclaration est établie sous sa propre garde : si elle ne
% peut pas l'être, elle est absente et le message le dit.
erreur_interne_du_document(Ctx, Vs0, ok(Doc), Msg0, L) :-
    Ctx.raisonneur == noyau, !,
    versions_du_document(Vs0, Doc, Vs),
    declaration_gardee(Doc, Champs, Suite),
    string_concat(Msg0, Suite, Msg),
    ligne_en_erreur(Ctx, Vs, Doc.id, erreur_interne, null, Msg, L0),
    L = L0.put(Champs).
erreur_interne_du_document(Ctx, Vs, Lu, Msg, L) :-
    id_du_document_lu(Lu, Id),
    ligne_en_erreur(Ctx, Vs, Id, erreur_interne, null, Msg, L).

% declaration_gardee(+Doc, -Champs, -Suite) : Champs est le champ `declarations` du document (vide sans titre) et Suite la chaîne vide ; ou
% Champs vide et Suite ce que le message doit dire
declaration_gardee(Doc, Champs, Suite) :-
    (   catch(avec_declaration(Doc, _{}, Champs0), E, true)
    ->  (   var(E) -> Champs = Champs0, Suite = ""
        ;   arret_demande(E) -> throw(E)
        ;   message_de_la_garde(E, Texte),
            Champs = _{},
            format(string(Suite), " ; la déclaration du titre n'a pas pu être établie : ~s", [Texte])
        )
    ;   Champs = _{},
        Suite = " ; la déclaration du titre n'a pas pu être établie (échec sans exception)"
    ).

% (la préparation en premier argument : l'indexation rend l'appel déterministe, aucun point de choix ne retient les piles d'un document)
une_ligne(noyau(Analyses), Ctx, Vs, Item, L) :- ligne_noyau(Ctx, Vs, Analyses, Item, L).
une_ligne(historique(Vold, ParLangue, Tr), Ctx, Vs, Item, L) :- ligne_historique(Ctx, Vs, Vold, ParLangue, Tr, Item, L).

% le lexique des noms joints est exigé après le chargement : la péremption de l'index des requêtes est dite d'abord
charger_chemin(Ctx, Langues) :-
    (   Ctx.raisonneur == noyau -> charger_noyau(Ctx.base, Langues, Ctx.k)
    ;   charger_base(Ctx.base), echauffer_historique(Langues)
    ),
    exiger_noms_joints(Ctx.base).

mesure_mur(Goal, Ms) :- get_time(T0), once(Goal), get_time(T1), Ms is round((T1 - T0) * 1000000) / 1000.0.

% la base du noyau : ce que le lecteur et le noyau demandent (charger_ressources), la morphologie (le lecteur juge les noms
% communs : la fin du nom d'un possesseur, docs/CAMPAGNE_B_RP.md, § 7.3 ; charger_ressources ne la charge pas), le lexique du
% français, l'index des requêtes compilées ; puis le noyau (une fois par processus : l'index de codage.pl, les mesures par
% phase). Ni l'index de T1/T2, ni la couche de sens, ni raisonnement.pl : le raisonneur historique n'est pas préparé.
charger_noyau(Base) :- charger_noyau(Base, [], aucun).
charger_noyau(Base, Langues) :- charger_noyau(Base, Langues, aucun).
charger_noyau(Base, Langues, KInfo) :-
    controler_index_requetes(Base),
    charger_ressources(Base),
    charger_morphologie_du_noyau,
    (   current_predicate(requetes_index:requete_compilee/8) -> true
    ;   directory_file_path(Base, 'ressources.qlf', R), load_files(R, [redefine_module(true)]),
        charger_requetes(Base, _)
    ),
    module_property(oedipamaas, file(Ici)), file_directory_name(Ici, Dir),
    directory_file_path(Dir, codage, Codage), use_module(Codage),
    charger_registre_si_familles(Base, Dir),
    codage:indexer,
    installer_mesures,
    echauffer_noyau(Langues, KInfo).

% la morphologie du chemin du noyau et de l'accès public au lecteur, indexée une fois (un index vide ne compte pas :
% sujets:morphologie_exigee/0)
charger_morphologie_du_noyau :-
    (   predicate_property(morphologie:forme_connue(_, _), number_of_clauses(K)), K > 0 -> true
    ;   charger_morphologie
    ).

% Le registre des défauts de la base (versions_libelle.pl, amendement A7) : chargé dès que la politique des familles n'est pas vide (un code
% peut alors devenir établi : un défaut établi contredit la version), par le chargeur de fidelite.pl et sa règle pour une base sans registre.
% Politique vide : rien n'est chargé. Une politique posée après ce chargement ne le déclenche pas : codage.pl refuse alors d'examiner un
% « etabli » (exiger_etat_du_registre/0).
charger_registre_si_familles(Base, Dir) :-
    codage:familles_de_la_politique(Familles),
    (   Familles == [] -> true
    ;   directory_file_path(Dir, fidelite, Fidelite), use_module(Fidelite, []),
        fidelite:charger_registre_de_la_base(Base)
    ).

% --- La chaîne de la base a été produite par le code chargé -----------------------------------------------------------------------
%
% Le point d'entrée unique du chargement de l'index pour la commande et le codage est charger_noyau/3 ; il appelle d'abord
% controler_index_requetes/1 (la commande lance charger_noyau/3 pour tout lot qui a un document valide ; codage.pl et
% sortie_noyau.pl ne chargent rien, ils lisent requetes_index:requete_compilee/8 que charger_noyau/3 a chargé). Trois fichiers de la
% base sont produits, en chaîne, par du code du dépôt : libelles_lus.pl -> definitions_index.pl -> requetes_index.pl ; chacun porte
% l'empreinte du code qui l'a produit et de ses entrées (PRODUIT.code.empreinte, écrit par son programme : empreinte_code.pl). Si
% un maillon présent dans la base diffère du code du dépôt chargé ou de ses entrées, ou n'a pas d'empreinte (un produit antérieur au
% contrôle), la chaîne est REFUSÉE : l'exception error(index_perime(Maillons, Texte), _) (la commande : code de sortie 2,
% « index_perime ») nomme les maillons, les fichiers qui diffèrent et la commande de reconstruction. Aucun repli. requetes_index.pl
% doit exister (il est chargé) ; les deux autres maillons sont contrôlés s'ils sont dans la base (une base qui ne garde que l'index les
% a perdus : ses entrées, que l'index enregistre, le disent alors « absent » et le refusent).
%
% Dérogation, pour une expérience : OEDIPAMAAS_INDEX_PERIME=accepter. La chaîne est alors servie, un avertissement est écrit sur la
% sortie d'erreur, et chaque résultat de la commande porte versions.reglages.index_perime (protocole 1.1 : champ facultatif ; docs/
% NOYAU_0_4.md, § 7). Toute autre valeur non vide de la variable est une erreur (domain_error). Une chaîne à jour n'est jamais marquée,
% même si la variable est posée.

:- multifile prolog:message//1.
prolog:message(error(index_perime(_, Texte), _)) --> [ 'index_perime : ~s'-[Texte] ].

controler_index_requetes(Base) :-
    must_be(atom, Base),
    nb_setval(index_perime, aucun),
    index_perime_accepte(Accepte),
    directory_file_path(Base, 'requetes_index.pl', Src),
    (   exists_file(Src) -> true ; throw(error(existence_error(file, Src), context(controler_index_requetes/1, 'requetes_index.pl de la base'))) ),
    racine_du_depot(Racine),
    controler_chaine(Base, Racine, Maillons),
    (   Maillons == [] -> true
    ;   texte_du_refus(Base, Maillons, Texte),
        (   Accepte == true
        ->  maillons_en_chaine(Maillons, Chaine),
            format(string(Marque), "accepté malgré : ~w", [Chaine]),
            nb_setval(index_perime, Marque),
            format(user_error, "avertissement : OEDIPAMAAS_INDEX_PERIME=accepter : ~s~n", [Texte])
        ;   throw(error(index_perime(Maillons, Texte), context(controler_index_requetes/1, Texte)))
        )
    ).

% la variable d'environnement : absente ou vide = refuser ; « accepter » = passer outre ; toute autre valeur est une erreur
index_perime_accepte(Accepte) :-
    (   getenv('OEDIPAMAAS_INDEX_PERIME', V), V \== ''
    ->  (   V == accepter -> Accepte = true
        ;   domain_error('OEDIPAMAAS_INDEX_PERIME : « accepter » (ou absente)', V)
        )
    ;   Accepte = false
    ).

% --- requetes_index par son .qlf -------------------------------------------------------------------------------------------------
%
% requetes_index.pl (la base : 81 394 faits, 33 Mo) se charge en 5 à 7 s ; son .qlf, placé dans le dossier de la base (jamais dans
% le dépôt), en moins d'une seconde. Un .qlf n'est utilisé que s'il est établi qu'il est celui de la source :
%   - il existe, et son empreinte (requetes_index.qlf.empreinte) aussi, lisible ;
%   - il n'est plus ancien ni que la source ni que la base (iconclass.qlf, wordnet.qlf, ressources.qlf et les manifestes) ;
%   - le sha1 des octets de la source est celui que l'empreinte a enregistré à la création (toujours calculé : pas de contrôle
%     par la taille ni par la date, qu'une source modifiée peut laisser intactes) ; le .qlf a la taille et la date de la création
%     (un .qlf illisible ou altéré est de toute façon refusé par SWI-Prolog, et régénéré) ;
%   - la version de SWI-Prolog est celle de la création.
% Sinon il est régénéré (source chargée, .qlf écrit à côté sous un nom temporaire puis renommé : deux processus qui régénèrent
% ensemble ne se corrompent pas), et la raison est dite sur la sortie d'erreur. Un dossier en lecture seule ne permet pas de
% régénérer : le chargement se fait alors depuis la source, avec un avertissement (jamais un .qlf périmé en silence).
% Le contrôle de la source coûte le calcul de son sha1 (33 Mo : environ 0,5 s, mesuré), payé à chaque lancement ; il n'existe pas
% de contrôle plus rapide qui soit sûr. L'empreinte porte aussi le sha256 de la source (pour versions.regles, sans le recalculer)
% et celui du .qlf, que seule l'option empreintes(complet) de charger_requetes/3 vérifie (les tests).
%
% Statut : qlf | regenere(Raison) | source(Raison)  (Raison : un terme court, dit sur la sortie d'erreur)

charger_requetes(Base, Statut) :- charger_requetes(Base, Statut, []).

% charger_requetes/3 : le chargement contrôlé ; en cas de succès par le .qlf ou après régénération, le sha256 de la source (celui de
% l'empreinte, que le sha1 vient de confirmer) est gardé pour empreinte_requetes/2
charger_requetes(Base, Statut, Opts) :-
    charger_requetes_(Base, Statut, Opts),
    (   ( Statut == qlf ; Statut = regenere(_) )
    ->  directory_file_path(Base, 'requetes_index.qlf.empreinte', Emp),
        read_term_from_file(Emp, qlf_requetes(2, _, Sha256, _, _, _, _)),
        nb_setval(requetes_sha256, Base-Sha256)
    ;   nb_setval(requetes_sha256, aucun)
    ).

charger_requetes_(Base, Statut, Opts) :-
    directory_file_path(Base, 'requetes_index.pl', Src),
    (   exists_file(Src) -> true ; throw(error(existence_error(file, Src), context(charger_requetes/3, 'requetes_index.pl de la base'))) ),
    directory_file_path(Base, 'requetes_index.qlf', Qlf),
    directory_file_path(Base, 'requetes_index.qlf.empreinte', Emp),
    (   qlf_perime(Base, Src, Qlf, Emp, Opts, Raison0)
    ->  Perime = oui(Raison0)
    ;   Perime = non
    ),
    (   Perime == non
    ->  catch(( load_files(Qlf, [redefine_module(true)]) -> R = ok ; R = illisible ), error(E, _), R = illisible(E)),
        (   R == ok
        ->  Statut = qlf
        ;   % un .qlf valide d'après son empreinte mais que SWI-Prolog refuse (altéré) : régénéré, jamais ignoré
            regenerer_requetes(Src, Qlf, Emp, R, Statut)
        )
    ;   Perime = oui(Raison),
        regenerer_requetes(Src, Qlf, Emp, Raison, Statut)
    ).

% qlf_perime(+Base, +Src, +Qlf, +Emp, +Opts, -Raison) : réussit, avec la raison, si le .qlf n'est pas utilisable
qlf_perime(Base, Src, Qlf, Emp, Opts, Raison) :-
    (   \+ exists_file(Qlf) -> Raison = qlf_absent
    ;   \+ exists_file(Emp) -> Raison = empreinte_absente
    ;   catch(read_term_from_file(Emp, T), _, fail), nonvar(T),
        T = qlf_requetes(2, Sha1Src, _, TailleQlf, DateQlf, ShaQlf, Swi)
    ->  time_file(Qlf, MQ),
        (   current_prolog_flag(version, V), Swi \== V -> Raison = version_de_swipl(Swi, V)
        ;   time_file(Src, MS), MQ < MS -> Raison = plus_ancien_que_la_source
        ;   fichier_plus_recent_de_la_base(Base, MQ, F) -> Raison = plus_ancien_que_la_base(F)
        ;   sha1_octets(Src, H1), H1 \== Sha1Src -> Raison = source_modifiee(sha1)
        ;   size_file(Qlf, Tq), Tq =\= TailleQlf -> Raison = qlf_altere(taille)
        ;   time_file(Qlf, Dq), abs(Dq - DateQlf) > 1.0e-3 -> Raison = qlf_altere(date)
        ;   memberchk(empreintes(complet), Opts), sha256_octets(Qlf, H2), H2 \== ShaQlf -> Raison = qlf_altere(sha256)
        )
    ;   Raison = empreinte_illisible
    ).

fichier_plus_recent_de_la_base(Base, MQ, F) :-
    member(N, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'manifeste-iconclass.json', 'manifeste-wordnet.json',
               'manifeste-ressources.json']),
    directory_file_path(Base, N, F), exists_file(F), time_file(F, M), M > MQ, !.

read_term_from_file(F, T) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)).

sha1_octets(F, H) :- crypto_file_hash(F, H, [algorithm(sha1), encoding(octet)]).
sha256_octets(F, H) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]).

% regenerer_requetes(+Src, +Qlf, +Emp, +Raison, -Statut) : la source est chargée, son .qlf est écrit sous un nom temporaire (option
% '$qlf'/1 de load_files/2, celle de qcompile/2) puis renommé, et l'empreinte écrite
regenerer_requetes(Src, Qlf, Emp, Raison, Statut) :-
    format(user_error, "oedipamaas : requetes_index.qlf périmé ou absent (~w) : régénéré~n", [Raison]),
    current_prolog_flag(pid, Pid),
    format(atom(Tmp), "~w.~w.tmp", [Qlf, Pid]), format(atom(TmpE), "~w.~w.tmp", [Emp, Pid]),
    catch(( regenerer_(Src, Qlf, Emp, Tmp, TmpE) -> E = ok ; E = echec ), error(Err, _), E = Err),
    (   E == ok
    ->  Statut = regenere(Raison)
    ;   % le .qlf n'a pas pu être écrit (dossier en lecture seule…) : la source fait foi, et on le dit
        ignore(catch(delete_file(Tmp), _, true)), ignore(catch(delete_file(TmpE), _, true)),
        format(user_error, "avertissement : requetes_index.qlf non écrit (~w) : chargé depuis la source~n", [E]),
        load_files(Src, [redefine_module(true)]),
        Statut = source(E)
    ).

regenerer_(Src, Qlf, Emp, Tmp, TmpE) :-
    load_files(Src, ['$qlf'(Tmp), redefine_module(true)]),
    ecrire_empreinte(Src, Tmp, TmpE),
    rename_file(Tmp, Qlf), rename_file(TmpE, Emp).

ecrire_empreinte(Src, Tmp, TmpE) :-
    sha1_octets(Src, H1), sha256_octets(Src, Hs),
    size_file(Tmp, Tq), time_file(Tmp, Dq), sha256_octets(Tmp, Hq), current_prolog_flag(version, V),
    setup_call_cleanup(open(TmpE, write, S, [encoding(utf8)]),
                       format(S, "~q.~n", [qlf_requetes(2, H1, Hs, Tq, Dq, Hq, V)]), close(S)).

% l'empreinte sha256 de requetes_index.pl, pour versions.regles : celle que l'empreinte du .qlf a enregistrée, quand le chargement
% vient de confirmer (sha1) que la source est celle qu'elle décrit, sinon calculée
empreinte_requetes(Base, Hash) :-
    directory_file_path(Base, 'requetes_index.pl', Src),
    (   nb_current(requetes_sha256, B-H), B == Base -> Hash = H
    ;   sha256_octets(Src, Hash)
    ).

% L'échauffement : un texte minimal par langue passe par tout le chemin (analyseur, lecteur, noyau, vérificateur, traduction),
% hors délai, avant le premier document. Les prédicats et les bibliothèques que ce chemin lie à leur premier appel (autochargement,
% imports différés) le sont alors : un délai ne peut plus interrompre un tel appel et laisser une bibliothèque à demi liée (sur un
% délai de 1 ms, « yall:must_be/2 inconnu » au document suivant). Un échec de l'échauffement n'est pas un résultat : il est dit
% sur la sortie d'erreur, et les documents en tireront leurs propres erreurs.
echauffer_noyau(Langues, KInfo) :-
    forall(( member(L-T, [fr-"Un lion couché.", en-"A lion lies down."]), memberchk(L, Langues) ),
           catch(echauffer_langue(L, T, KInfo), Ex,
                 ( message_texte(Ex, M), format(user_error, "avertissement : échauffement (~w) impossible : ~s~n", [L, M]) ))).

% le même échauffement pour la baseline : un document minimal par T1/T2 (le délai de la baseline est une interruption dure)
echauffer_historique(Langues) :-
    forall(( member(L-T, [fr-"Un lion couché.", en-"A lion lies down."]), memberchk(L, Langues) ),
           catch(( atom_string(L, LS), Dold = _{id: 0, texte: T, langue: LS, genre: "inconnu"},
                   analyses_langue([Dold], L, An), resultat(_{}, [L-An], Dold, _) ),
                 Ex,
                 ( message_texte(Ex, M), format(user_error, "avertissement : échauffement (~w) impossible : ~s~n", [L, M]) ))).
echauffer_langue(L, T, KInfo) :-
    ( KInfo == aucun -> domain_error(k_du_noyau, aucun) ; true ),
    udpipe:analyser_lot([T], L, [Phrases]),
    interpretation:interpreter(T, L, inconnu, 0, Phrases, Fs0, [ancrage(par_construction), recit_rapporte(true)]),
    assertions:valider(Fs0, []),
    codage:coder(L, Fs0, indexe, [budget(100), k(KInfo.module)], Codes),
    kctx_de(KInfo.module, KInfo.usage, KCtx),
    codes_vers_json(L, reglage(100, 1, []), Codes, KCtx, _).

% --- Les mesures par phase et le délai ------------------------------------------------------------------------------------
%
% Les coûts : le temps de mur de chaque appel de enrichir/3 et candidates/5 (indexation), satisfaire_lot/5 (raisonnement),
% verifier/5 (verification), requete_compilee/8 (compilation : la lecture des requêtes compilées), cumulé par document.
% Ce sont des enveloppes autour des prédicats du noyau, sans toucher à leurs règles.
%
% Le délai (4e précision). Le délai doux est transmis au noyau : calcul_noyau_/6 passe l'échéance absolue du document
% (le début du document + delai_ms) à codage:coder/5 par l'option echeance(T), que satisfaire_lot/5 contrôle aux points où
% il consomme le budget et au début de chaque requête (satisfaction.pl). Échéance passée, une requête rend
% resultat(incomplet, [temps_depasse], incomplet), et codage:coder/5 en tire des codes « incomplet » (complet: faux) : le
% document garde ce qu'il a calculé. Il n'y a plus d'enveloppe sur satisfaction:resoudre_une/5 (jusqu'à la version qui
% déclarait delai_doux: enveloppe_resoudre_une). La commande observe seulement les résultats de satisfaire_lot/5
% (noter_retards/2) pour dire, dans la sortie, quelles notations ont été interrompues par le délai plutôt que par le
% budget. Avant la satisfaction (enrichir, candidates) et pendant la lecture, le délai interrompt la phase : le document est
% incomplet, sans code. La vérification des preuves trouvées n'est pas interrompue par le délai : elle est bornée par la garde
% dure (2 * délai + 5000 ms), qui entoure le lecteur et le noyau.

installer_mesures :-
    forall(member(M:H-Phase,
                  [ normalisation:enrichir(_, _, _)-indexation,
                    codage:candidates(_, _, _, _, _)-indexation,
                    satisfaction:satisfaire_lot(_, _, _, _, _)-raisonnement,
                    verificateur:verifier(_, _, _, _, _, _)-verification,
                    requetes_index:requete_compilee(_, _, _, _, _, _, _, _)-compilation ]),
           ( atom_concat(mesure_, Phase, Id),
             phase_du_cout(Phase, PhaseCour),
             wrap_predicate(M:H, Id, W, oedipamaas:mesure_phase(Phase, PhaseCour, W)) )),
    wrap_predicate(satisfaction:satisfaire_lot(_, _, _, _, Rs), retards_requetes, W2, oedipamaas:noter_retards(Rs, W2)),
    installer_verdicts.

% Le verdict du vérificateur par preuve (5e précision). codage.pl appelle verifier(K, G, Q, LQ, P, accepte) sur chaque preuve d'un
% code et s'arrête à la première qui échoue : réussite = accepte, échec = rejete ; une preuve jamais examinée n'a pas de verdict
% (non_verifie dans la sortie). Le verdict n'est noté que d'après l'appel : rien n'est déduit du statut du code.
%
% La vérification bornée (décision de l'orchestrateur, d'après l'investigation de performance : la vérification n'étant pas
% interrompue, un document de 2 000 ou 5 000 caractères rendait delai_depasse, sans aucun code). Une fois l'échéance passée
% (verification_limite), on ne COMMENCE plus de vérification : l'appel échoue sans que le vérificateur soit appelé, la preuve est
% notée « non_verifie » (C+ faux, donc jamais exploitable) et verification_sautee le dit au document, qui est incomplet et garde ses
% codes (sortie_noyau.pl : reclasser/3). Un appel du vérificateur déjà commencé n'est JAMAIS interrompu (NOYAU 0.4, § 3.4 (d)).
% installer_verdicts : l'enveloppe qui note le verdict de chaque appel de verificateur:verifier/6 (et saute la vérification passée l'échéance)
installer_verdicts :-
    wrap_predicate(verificateur:verifier(K, G, Q, LQ, P, V), verdict_preuve, W, oedipamaas:noter_verdict(K, G, Q, LQ, P, V, W)).
% retirer_verdicts : l'inverse (les tests de la vérification bornée)
retirer_verdicts :- unwrap_predicate(verificateur:verifier/6, verdict_preuve).

:- dynamic verdict_preuve/2.
:- dynamic verdict_preuve_moins/2.     % verdict_preuve_moins(Empreinte, accepte | rejete(Raisons) | non_verifie) : le verdict sous K⁻ (garde C_E)

% noter_verdict/7 : l'enveloppe du vérificateur. Le verdict sous K est noté comme avant (noter_verdict/3). Quand le vérificateur accepte
% une preuve sans hypothèse sous K et que K a des alias réfutés (alias_refutes.pl), elle appelle aussi verificateur:verifier/6 sous
% K⁻ et note son verdict (SPEC_CE, § 5). Cet appel ne repasse pas par l'enveloppe (le drapeau verdict_moins_en_cours) : il n'écrase
% pas le verdict sous K. L'échéance : passée, on ne le commence pas (non_verifie) ; un appel commencé n'est jamais interrompu.
noter_verdict(K, G, Q, LQ, P, V, Goal) :-
    (   nb_current(verdict_moins_en_cours, true)
    ->  call(Goal)
    ;   noter_verdict(P, V, Goal),
        (   V == accepte -> noter_verdict_moins(K, G, Q, LQ, P) ; true )
    ).

% noter_verdict_moins(+K, +G, +Q, +LQ, +P) : seulement pour une preuve sans hypothèse (lot 1 : SPEC_CE, § 3 ; le lot 2 n'entre pas dans la
% sortie) et un K qui a des alias réfutés ; sinon sans effet. Un verdict déjà noté (accepte, rejete) n'est pas recalculé.
noter_verdict_moins(K, G, Q, LQ, P) :-
    P = preuve(_, _, _, _, _, []),
    alias_refutes:alias_refutes(K, [_|_]),
    !,
    variant_sha1(P, H),
    (   verdict_preuve_moins(H, V0), V0 \== non_verifie -> true
    ;   verification_non_commencee -> noter_verdict_moins_(H, non_verifie)
    ;   catch(verdict_sous_k_moins(K, G, Q, LQ, P, Vm), error(Formel, Ctx),
              (   message_k_moins_impossible(Formel, Ctx), Vm = non_verifie )),
        noter_verdict_moins_(H, Vm)
    ).
noter_verdict_moins(_, _, _, _, _).

% verdict_sous_k_moins(+K, +G, +Q, +LQ, +P, -V) : K⁻ construit (ou retrouvé), puis le vérificateur sous K⁻, hors de l'enveloppe. Toute exception
% error(_, _) sort d'ici et est rattrapée par noter_verdict_moins/5 (K⁻ non constructible, erreur de ressource, vérificateur en échec) : le verdict
% K⁻ est alors non_verifie, la qualification « vérification sans les alias réfutés incomplète » (SPEC_CE, § 3, cas 5), et un avertissement est
% émis. Ni soft(_), ni time_limit_exceeded, ni aucun autre terme n'est rattrapé : le délai doux et la garde dure traversent.
verdict_sous_k_moins(K, G, Q, LQ, P, Vm) :-
    (   alias_refutes:k_sans_alias_refutes(K, Kmoins) -> true
    ;   throw(error(k_sans_alias_refutes_non_construit(K), _))
    ),
    setup_call_cleanup(nb_setval(verdict_moins_en_cours, true),
                       (   verificateur:verifier(Kmoins, G, Q, LQ, P, Vm) -> true
                       ;   throw(error(verificateur_en_echec(sous_k_sans_alias_refutes), _))
                       ),
                       nb_setval(verdict_moins_en_cours, false)).

message_k_moins_impossible(Formel, Ctx) :-
    print_message(warning, format("garde des alias réfutés : vérification sous K sans les alias réfutés impossible (~q ; ~q) : verdict non_verifie", [Formel, Ctx])).
noter_verdict_moins_(H, V) :-
    retractall(verdict_preuve_moins(H, _)), assertz(verdict_preuve_moins(H, V)).

noter_verdict(P, V, Goal) :-
    (   verification_non_commencee
    ->  variant_sha1(P, H),
        (   verdict_preuve(H, "accepte") -> V = accepte        % déjà établi par le vérificateur pour cette preuve
        ;   verdict_preuve(H, "rejete") -> fail
        ;   nb_setval(verification_sautee, true), noter_verdict_(P, "non_verifie"), fail
        )
    ;   call(Goal)
    ->  ( V == accepte -> Verdict = "accepte" ; Verdict = "rejete" ), noter_verdict_(P, Verdict)
    ;   noter_verdict_(P, "rejete"), fail
    ).
noter_verdict_(P, Verdict) :-
    variant_sha1(P, H),
    retractall(verdict_preuve(H, _)), assertz(verdict_preuve(H, Verdict)).

% l'échéance de la vérification est passée : verification_limite est un instant de get_time/1 (l'échéance du document, sans
% exception) ; « aucune » hors d'un document
verification_non_commencee :-
    nb_current(verification_limite, L), number(L), get_time(N), N >= L.

% la phase d'interruption de chaque phase de coût : l'indexation relève de « compilation » (les requêtes à satisfaire)
phase_du_cout(indexation, compilation).
phase_du_cout(raisonnement, satisfaction).
phase_du_cout(verification, verification).
phase_du_cout(compilation, aucune).

% mesure_phase(+Cout, +Phase, :Goal) : Goal est appelé tel quel (même réussite, mêmes liaisons) ; on ajoute son temps de mur
% à Cout. Le temps est compté entre l'appel (ou la reprise) et la sortie. Avant la satisfaction, le délai du document
% s'applique à la phase (compilation) : passé ce délai, l'exception soft(compilation) interrompt le document.
mesure_phase(Cout, Phase, Goal) :-
    S = t(0.0), get_time(T0), nb_setarg(1, S, T0),
    ( Phase == aucune -> true ; nb_setval(phase_courante, Phase) ),
    % une exception (le délai, la garde) compte aussi le temps passé dans la phase, puis est relancée telle quelle
    catch(call_cleanup(appel_borne(Phase, Goal), Det = vrai), Ex,
          ( get_time(Te), arg(1, S, Tse), ajouter_cout(Cout, Te - Tse), throw(Ex) )),
    get_time(T1), arg(1, S, Ts), ajouter_cout(Cout, T1 - Ts),
    (   Det == vrai -> !
    ;   true
    ;   get_time(T2), nb_setarg(1, S, T2), fail
    ).

appel_borne(compilation, Goal) :- delai_actif, !, soft_appel(compilation, Goal).
appel_borne(_, Goal) :- call(Goal).

delai_actif :- nb_current(delai_actif, true).
soft_restant(R) :- nb_getval(delai_echeance, E), get_time(N), R is E - N.

% soft_appel(+Phase, :Goal) : Goal sous le délai restant du document ; épuisé, soft(Phase) est levée
soft_appel(Phase, Goal) :-
    (   \+ delai_actif -> call(Goal)
    ;   soft_restant(R),
        (   R =< 0 -> throw(soft(Phase))
        ;   catch(call_with_time_limit(R, Goal, delai), time_limit_exceeded(delai), throw(soft(Phase)))
        )
    ).

% Les requêtes que le délai du document a interrompues (noter_retards/2) : celles dont le noyau a rendu resultat(incomplet, [temps_depasse],
% incomplet) (le budget épuisé ne rend jamais [temps_depasse]). Seul le résultat de l'appel est lu ; rien n'est déduit d'ailleurs.
% F-27 : deux listes. ids_en_retard : les requêtes décisionnelles (les suffisantes, et celles de la passe des dérivations) ; elles seules
% donnent la cause et la phase de l'interruption du document. ids_en_retard_necessaires : les requêtes du lot des nécessaires (un calcul
% diagnostique : INV-NEC) ; elles ne donnent que la cause de interruption_diagnostique. codage:lot_en_cours/1 dit à quel lot le résultat
% appartient (la marque est celle de codage.pl, posée autour du seul lot des nécessaires).
noter_retards(Rs, Goal) :-
    call(Goal),
    codage:lot_en_cours(Lot),
    ( Lot == diagnostique -> Cle = ids_en_retard_necessaires ; Cle = ids_en_retard ),
    forall(( is_list(Rs), member(Id-resultat(incomplet, [temps_depasse], incomplet), Rs) ),
           ( nb_current(Cle, L) -> nb_setval(Cle, [Id|L]) ; nb_setval(Cle, [Id]) )).

cout_cle(Phase, Cle) :- atom_concat(cout_, Phase, Cle).
ajouter_cout(Phase, E) :- cout_cle(Phase, K), ( nb_current(K, V) -> true ; V = 0.0 ), V1 is V + E, nb_setval(K, V1).
remettre_couts :-
    phases_couts(Ps0), append(Ps0, [lecture_propre, coder_total], Ps),
    forall(member(P, Ps), ( cout_cle(P, K), nb_setval(K, 0.0) )),
    retractall(verdict_preuve(_, _)), retractall(verdict_preuve_moins(_, _)), nb_setval(verdict_moins_en_cours, false),
    nb_setval(ids_en_retard, []), nb_setval(ids_en_retard_necessaires, []), nb_setval(phase_courante, lecture), nb_setval(delai_actif, false),
    nb_setval(verification_limite, aucune), nb_setval(verification_sautee, false), nb_setval(marqueurs_sans_portee, aucun),
    nb_setval(trace_de_figuration, aucune).
lire_cout(Phase, S) :- cout_cle(Phase, K), ( nb_current(K, S) -> true ; S = 0.0 ).
en_ms(S, Ms) :- Ms is round(S * 1000000) / 1000.0.

% --- Les versions et les réglages --------------------------------------------------------------------------------------

versions_du_chemin(Ctx, Vs, V0) :-
    versions(Ctx.base, V0),
    reglages(Ctx, Rg),
    (   Ctx.raisonneur == noyau
    ->  satisfaction:version_noyau(Vn0), atom_string(Vn0, Vn),
        KI = Ctx.k,
        regles_noyau(Ctx.base, Rn),
        marqueurs_recit:descripteur_m(Mr),       % protocole 1.5 : la liste M du récit rapporté (version, empreinte du contenu)
        format(string(Bn), "~s ; requetes ~s", [V0.base, Rn.requetes]),
        k_rangs(KI.module, KRangs),              % protocole 1.7 : "publies" ou "absents" (K définit-il rang_relation/2 ?)
        second_rang(KI.module, SecondRang),      % protocole 1.8 : le mode, lu dans le manifeste du K chargé (règle du pivot, rang 2)
        % protocole 1.1 : k (la version de K, empreinte comprise), k_mode (le mode, ses options, son usage), langues (par document :
        % ici null, la langue du texte et celle des requêtes sont dites par chaque document, traiter_un_noyau/6)
        % protocole 1.1 : preference (facultatif ; docs/POLITIQUE_PREFERENCE.md, § 5) : la politique, sa version et son index
        % protocole 1.9 (I-3) : politique, l'identité et l'empreinte de la politique d'approbation des familles (codage.pl, chargé ici
        % aussi quand aucun document n'est valide : la politique ne dépend pas du lot)
        module_property(oedipamaas, file(Ici)), file_directory_name(Ici, Dir),
        directory_file_path(Dir, codage, Codage), use_module(Codage, []),
        politique_du_noyau(Politique),
        Vs = _{politique: Politique, moteur: V0.moteur, noyau: Vn, regles: Rn.regles, base: Bn, k: KI.version,
               k_mode: _{mode: KI.mode, options: KI.options, usage: KI.usage}, k_rangs: KRangs, second_rang: SecondRang, langues: null,
               analyseur: V0.analyseur, reglages: Rg, preference: Ctx.preference_desc, marqueurs_recit: Mr}
    ;   Vs = _{politique: null, moteur: V0.moteur, noyau: null, regles: V0.regles, base: V0.base, k: null, k_mode: null, k_rangs: null,
               second_rang: "sans_objet", langues: null, analyseur: V0.analyseur, reglages: Rg}      % 1.8 : la baseline n'a pas de K
    ).

% tout réglage qui change la sortie (E10) : OEDIPAMAAS_REFONTE, OEDIPAMAAS_SURETE, OEDIPAMAAS_ANCRAGE (noyau : v2, la comparaison ; baseline : v1),
% OEDIPAMAAS_SANS_SENS (sans la couche de sens, T1/T2), OEDIPAMAAS_SENS_EN (premier : un seul sens de WordNet, mesure),
% OEDIPAMAAS_VARIANTES_FR (le repli des variantes d'orthographe françaises dans K ; champ présent seulement s'il est actif),
% le genre par défaut, le budget, le délai et la garde dure
reglages(Ctx, Reglages) :-
    R0 = _{refonte: Refonte, genre_par_defaut: G, surete: Surete, budget: B, delai_ms: D, garde_ms: Garde,
           delai_doux: DelaiDoux, ancrage: Ancrage, sans_sens: SansSens, sens_en: SensEn},
    % le délai doux est transmis au noyau (l'option echeance(T) de satisfaire_lot/5) ; la baseline n'a pas de délai doux
    ( get_dict(raisonneur, Ctx, noyau) -> DelaiDoux = "noyau" ; DelaiDoux = "aucun" ),
    % le noyau : la v1 est le défaut (amendement du 19/12), la v2 est déclarée si elle est demandée ; la baseline : OEDIPAMAAS_ANCRAGE=v1 comme avant
    (   get_dict(raisonneur, Ctx, noyau)
    ->  ( getenv('OEDIPAMAAS_ANCRAGE', v2) -> Ancrage = "v2" ; Ancrage = "defaut" )
    ;   ( getenv('OEDIPAMAAS_ANCRAGE', v1) -> Ancrage = "v1" ; Ancrage = "defaut" )
    ),
    ( getenv('OEDIPAMAAS_SANS_SENS', _) -> SansSens = true ; SansSens = false ),
    ( getenv('OEDIPAMAAS_SENS_EN', premier) -> SensEn = "premier" ; SensEn = "tous" ),
    ( getenv('OEDIPAMAAS_REFONTE', '1') -> Refonte = true ; Refonte = false ),
    get_dict(genre, Ctx, G0), atom_string(G0, G), get_dict(budget, Ctx, B), get_dict(delai, Ctx, D),
    garde_ms(D, Garde),
    (   getenv('OEDIPAMAAS_SURETE', V), V \== ''
    ->  atomic_list_concat(As, ',', V), maplist([A, S]>>atom_string(A, S), As, Surete)
    ;   Surete = []
    ),
    % l'index accepté par dérogation (OEDIPAMAAS_INDEX_PERIME=accepter) marque chaque résultat ; absent sinon (champ facultatif) :
    % la chaîne des requêtes et l'index des rangs (la politique de préférence), réunis
    findall(M, ( member(Cle, [index_perime, index_rangs_perime]), nb_current(Cle, M), M \== aucun ), Marques),
    (   Marques == [] -> Reglages1 = R0
    ;   atomic_list_concat(Marques, ' ; ', Marque0), atom_string(Marque0, Marque), Reglages1 = R0.put(index_perime, Marque)
    ),
    % l'expérience du lecteur (--experience), déclarée seulement quand elle est demandée (champ facultatif)
    (   experience_demandee(Ctx, Xp) -> atom_string(Xp, XpS), Reglages2 = Reglages1.put(experience, XpS) ; Reglages2 = Reglages1 ),
    % les règles de figuration (--figuration), de même
    (   figuration_demandee(Ctx, Fg) -> maplist(atom_string, Fg, FgS), Reglages3 = Reglages2.put(figuration, FgS) ; Reglages3 = Reglages2 ),
    % les variantes d'orthographe françaises (OEDIPAMAAS_VARIANTES_FR=1), de même
    (   variantes_fr_actives -> Reglages = Reglages3.put(variantes_fr, true) ; Reglages = Reglages3 ).

% les règles du chemin du noyau : l'empreinte des sources du lecteur, du noyau, du vérificateur et de la commande, et celle
% de l'index des requêtes compilées de la base (qui n'a pas de manifeste)
% Les sources du compilateur de l'index (requetes_iconclass.pl, definitions.pl, libelles_iconclass.pl, arbre.pl, compiler_tout.pl…)
% n'y sont pas : la commande ne les exécute pas, elle lit l'index qu'elles ont produit (identifié par `requetes`). Le lien entre l'index et
% ce code est contrôlé au chargement (controler_index_requetes/1 : requetes_index.code.empreinte), non par cette empreinte.
regles_noyau(Base, _{regles: Regles, requetes: Req}) :-
    module_property(oedipamaas, file(F)), file_directory_name(F, Dir),
    file_directory_name(Dir, Racine), directory_file_path(Racine, k, DirK),
    findall(C, ( ( member(X, [assertions, conllu, interpretation, noms_propres, udpipe, mondes, oedipamaas, protocole,
                              sortie_noyau, codage, satisfaction, verificateur, requetes, normalisation, marqueurs_recit,
                              ressources_designation, connaissances_commun, connaissances_en, connaissances_fr, figuration, discours, etiquettes,
                              signature_famille, versions_libelle, renforcement, alias_refutes,
                              identite_famille, categories, noms_relationnels, noms_joints, sujets]), Dx = Dir   % les trois derniers : lus par le lecteur (R-P)
                 ; member(X, [adaptateur_historique, connaissances_k, figuration_lexique, etiquette_lexique, lecture_lexique]), Dx = DirK ),
                 atom_concat(X, '.pl', Fx), directory_file_path(Dx, Fx, Px), read_file_to_string(Px, C, []) ), Cs),
    atomic_list_concat(Cs, Tout), crypto_data_hash(Tout, H, [algorithm(sha256)]),
    directory_file_path(Base, 'requetes_index.pl', Rq),
    (   exists_file(Rq) -> empreinte_requetes(Base, Hr) ; throw(error(existence_error(file, Rq), _)) ),
    string_concat("sha256:", H, Regles), string_concat("sha256:", Hr, Req).

% --- Le chemin du noyau ------------------------------------------------------------------------------------------------

preparer_noyau(Items, noyau(Analyses)) :-
    lecture_par_langue(Items, Analyses).

% l'analyseur, une fois par langue pour tout le lot : N-analyse(Phrases, MsParDocument) ou N-erreur(Message)
lecture_par_langue(Items, Analyses) :-
    findall(L, ( member(item(_, ok(D)), Items), get_dict(langue, D, L) ), Ls0), sort(Ls0, Ls),
    findall(A, ( member(L, Ls), analyse_de_langue(Items, L, As), member(A, As) ), Analyses0),
    list_to_assoc(Analyses0, Analyses).

analyse_de_langue(Items, L, As) :-
    % F-37 : seul le texte de figure est lu (texte_de_figure/2) ; un titre n'est jamais analysé. Un document sans texte de figure (titre
    % seul, ou texte de genre titre) n'est pas envoyé à l'analyseur : son entrée est N-sans_description (R5)
    findall(N-T, ( member(item(N, ok(D)), Items), get_dict(langue, D, L), texte_de_figure(D, T) ), Paires),
    findall(N-sans_description, ( member(item(N, ok(D)), Items), get_dict(langue, D, L), \+ texte_de_figure(D, _) ), Sans),
    pairs_keys_values(Paires, Ns, Ts), length(Ns, Nb),
    (   Ts == []
    ->  As = Sans                                    % aucun texte à lire dans cette langue : l'analyseur n'est pas appelé
    ;   get_time(T0),
        (   catch(udpipe:analyser_lot(Ts, L, Ps), Err, ( message_texte(Err, Msg), Ps = erreur(Msg) ))
        ->  true
        ;   Ps = erreur("l'analyseur a échoué")
        ),
        get_time(T1), Part is (T1 - T0) / max(1, Nb),
        (   Ps = erreur(Msg1) -> findall(N-erreur(Msg1), member(N, Ns), As0)
        ;   findall(N-analyse(P, Part), ( nth1(I, Ns, N), nth1(I, Ps, P) ), As0)
        ),
        append(As0, Sans, As)
    ).

ligne_noyau(Ctx, Vs, _, item(_, erreur(Id, Code, Champ, Msg)), Ligne-m(erreur)) :- !,
    ligne_en_erreur(Ctx, Vs, Id, Code, Champ, Msg, L0), valider_ligne(Ctx, Vs, L0, Ligne).
ligne_noyau(Ctx, Vs, Analyses, item(N, ok(Doc)), Ligne-Mes) :-
    get_assoc(N, Analyses, A),
    traiter_un_noyau(Ctx, Vs, Doc, A, L0, Mes),
    valider_ligne(Ctx, Vs, L0, Ligne).

traiter_un_noyau(Ctx, Vs0, Doc, A, L, Mes) :-
    versions_du_document(Vs0, Doc, Vs),
    traiter_un_noyau_(Ctx, Vs, Doc, A, L0, Mes),
    avec_declaration(Doc, L0, L1),
    avec_lecture(Ctx, Doc, A, L1, L).

% la langue du texte et celle des requêtes du document (le noyau lit les requêtes compilées dans la langue du document)
versions_du_document(Vs0, Doc, Vs) :-
    atom_string(Doc.langue, LS), Vs = Vs0.put(langues, _{texte: LS, requete: LS}).

% protocole 1.5 : le champ `lecture` {genre, ancrage, strict, marqueurs_sans_portee} de toute ligne sans erreur qui a un texte de figure (pas celle d'un document
% sans description, ni une ligne en erreur : rien n'y a été conclu)
avec_lecture(Ctx, Doc, A, L0, L) :-
    (   get_dict(erreur, L0, null), \+ get_dict(figure, L0, _)
    ->  lecture_du_document(Ctx, Doc, A, Lec), L = L0.put(lecture, Lec)
    ;   L = L0
    ).

% F-37 : la déclaration de titre du document, rendue telle quelle (sans analyse), dans le champ additif `declarations` ({titre, titre_texte?}) ;
% absente (aucun champ) quand le document n'a pas de titre : la sortie d'un document sans titre ne change pas d'un octet
avec_declaration(Doc, L0, L) :-
    (   declaration_de_titre(Doc, T)
    ->  (   declaration_titre_texte(Doc, Tt) -> Decl = _{titre: T, titre_texte: Tt} ; Decl = _{titre: T} ),
        L = L0.put(declarations, Decl)
    ;   L = L0
    ).

traiter_un_noyau_(Ctx, Vs, Doc, erreur(Msg), L, m(erreur)) :- !,
    ligne_en_erreur(Ctx, Vs, Doc.id, analyse_impossible, langue, Msg, L).
% R5 (F-37) : un document sans texte de figure (titre seul, ou texte de genre titre sans description) : ni lecteur ni noyau, aucun code,
% rien d'interrompu ; la sortie dit « figure : sans_description »
traiter_un_noyau_(Ctx, Vs, Doc, sans_description, L, m(Couts, 0.0)) :- !,
    diagnostic_du_document(Ctx, Doc, Diag),
    mapmap_ms([lecture-0.0, compilation-0.0, indexation-0.0, raisonnement-0.0, verification-0.0], Couts),
    document_du_calcul(Ctx, Vs, Doc, sans_description, 0, lecture, Couts, Diag, L).
traiter_un_noyau_(Ctx, Vs, Doc, analyse(Phrases, Part), L, Mes) :-
    remettre_couts,
    delai_du_document(Ctx, Doc, Delai), budget_du_document(Ctx, Doc, Budget),
    diagnostic_du_document(Ctx, Doc, Diag),
    garde_ms(Delai, GardeMs), GardeS is GardeMs / 1000.0,
    get_time(T0), Echeance is T0 + Delai / 1000.0,
    nb_setval(delai_echeance, Echeance), nb_setval(delai_actif, true),
    % passé l'échéance, on ne COMMENCE plus de vérification (noter_verdict/3) ; la vérification d'un appel en cours n'est jamais
    % interrompue
    nb_setval(verification_limite, Echeance),
    % les versions que la ligne cite, auxquelles les strates qualifiées sont comparées (1.10, B.3)
    CtxS = Ctx.put(versions_des_strates, versions(Vs.k, Vs.base, Vs.regles)),
    catch(call_with_time_limit(GardeS, calcul_noyau(CtxS, Doc, Phrases, Budget, Delai, Diag, Res), garde),
          Ex, Res = exception(Ex)),
    nb_setval(delai_actif, false), nb_setval(verification_limite, aucune),
    get_time(T1), Total is T1 - T0,
    nb_getval(phase_courante, PhaseCourante),
    lire_cout(indexation, CI), lire_cout(raisonnement, CR), lire_cout(verification, CV), lire_cout(compilation, CC),
    lire_cout(lecture_propre, CL),
    Lecture is CL + Part,
    mapmap_ms([lecture-Lecture, compilation-CC, indexation-CI, raisonnement-CR, verification-CV], Couts),
    Mes = m(Couts, Total),
    document_du_calcul(Ctx, Vs, Doc, Res, Delai, PhaseCourante, Couts, Diag, L).

delai_du_document(Ctx, Doc, D) :- ( get_dict(delai_ms, Doc.options, D0) -> D = D0 ; D = Ctx.delai ).
budget_du_document(Ctx, Doc, B) :- ( get_dict(budget, Doc.options, B0) -> B = B0 ; B = Ctx.budget ).
diagnostic_du_document(Ctx, Doc, D) :- ( get_dict(diagnostic, Doc.options, D0) -> D = D0 ; D = Ctx.diagnostic ).

mapmap_ms(Ps, Dict) :- findall(K-V, ( member(K-S, Ps), en_ms(S, V) ), Vs), dict_pairs(Dict, couts, Vs).

% la ligne d'un document d'après le résultat du calcul
document_du_calcul(_, Vs, Doc, ok(Codes0, Ecartes, SansSuff, Complet, Cause, Phase, Avant, CompletDiag, IntDiag), _, _, Couts, Diag, L) :- !,
    qualification_du_noyau(Q),
    % un document interrompu (au sens DÉCISIONNEL : la suffisante, sa vérification) n'a pas pu calculer toutes ses listes : ecartes et
    % diagnostic.sans_suffisante valent null, et non [] (5e précision) ; ses codes sont ceux qu'il a calculés, chacun avec son complet.
    % Un document seulement incomplet au sens diagnostique (une condition nécessaire interrompue) a toutes ses listes (F-27)
    (   Complet == true -> Int = null, Ec = Ecartes, Ss = SansSuff
    ;   Int = _{cause: Cause, phase: Phase},
        Ec = null,                              % une liste que le calcul interrompu n'a pas finie n'est pas rendue partielle
        Ss = null
    ),
    diagnostic_de_sortie(Diag, Ss, Avant, Dg),
    usages_du_document(Doc, Codes0, Codes, Filtres),
    enveloppe(Doc.id, "noyau-0.4", Q, Vs,
              _{complet: Complet, complet_diagnostic: CompletDiag, interruption: Int, interruption_diagnostique: IntDiag,
                codes: Codes, ecartes: Ec, diagnostic: Dg, couts_ms: Couts, erreur: null}.put(Filtres), L).
document_du_calcul(_, Vs, Doc, sans_description, _, _, Couts, Diag, L) :- !,
    qualification_du_noyau(Q),
    diagnostic_de_sortie(Diag, [], [], Dg),
    usages_du_document(Doc, [], Codes, Filtres),
    enveloppe(Doc.id, "noyau-0.4", Q, Vs,
              _{complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
                codes: Codes, ecartes: [], diagnostic: Dg, couts_ms: Couts, erreur: null, figure: "sans_description"}.put(Filtres), L).
document_du_calcul(_, Vs, Doc, interrompu(Phase), _, _, Couts, Diag, L) :- !,
    qualification_du_noyau(Q),
    atom_string(Phase, PhaseS),
    % ce que le document n'a pas pu calculer est null, et non [] (5e précision) ; aucune preuve n'a pu être trouvée avant : []
    diagnostic_de_sortie(Diag, null, [], Diagnostic),
    usages_du_document(Doc, [], Codes, Filtres),
    enveloppe(Doc.id, "noyau-0.4", Q, Vs,
              _{complet: false, complet_diagnostic: false, interruption: _{cause: "delai", phase: PhaseS},
                interruption_diagnostique: _{cause: "delai", necessaires_interrompues: 0},      % aucune nécessaire calculée : aucun code
                codes: Codes, ecartes: null, diagnostic: Diagnostic, couts_ms: Couts, erreur: null}.put(Filtres), L).
document_du_calcul(Ctx, Vs, Doc, Res, Delai, PhaseCourante, _, _, L) :-
    erreur_du_calcul(Res, Delai, PhaseCourante, Code, Champ, Msg, Int),
    ligne_en_erreur(Ctx, Vs, Doc.id, Code, Champ, Msg, Int, L).

% les usages (protocole 1.2 ; docs/USAGES_SORTIE.md, § 4) : l'option `usages` du document est la liste des classes écrites ; les codes d'une
% autre classe ne sont pas écrits, et le document le dit (usages_filtres : {retenus, omis : {classe: n}}), présent dès que l'option est
% donnée : aucun filtrage silencieux. L'ordre des codes écrits est celui des codes calculés. Sans l'option, tous les codes sont écrits et
% aucun champ n'est ajouté. Le filtre ne touche ni le noyau, ni le vérificateur, ni K : il ne lit que `usage.classe` des codes déjà
% traduits (une classe inconnue d'un code est une erreur, jamais un repli).
usages_du_document(Doc, Codes, Ecrits, Filtres) :-
    (   get_dict(options, Doc, Opts), get_dict(usages, Opts, Us)
    ->  usages_de_sortie(Tous),
        maplist(classe_d_usage_du_code(Tous), Codes, Classes),
        findall(C, ( nth1(I, Codes, C), nth1(I, Classes, A), memberchk(A, Us) ), Ecrits),
        findall(A-N, ( member(A, Tous), \+ memberchk(A, Us), aggregate_all(count, member(A, Classes), N) ), Omis),
        dict_pairs(OmisD, omis, Omis),
        maplist(classe_en_chaine, Us, Retenus),
        Filtres = _{usages_filtres: _{retenus: Retenus, omis: OmisD}}
    ;   Ecrits = Codes, Filtres = _{}
    ).
classe_en_chaine(A, S) :- atom_string(A, S).
classe_d_usage_du_code(Tous, Code, Classe) :-
    get_dict(usage, Code, U), get_dict(classe, U, S), atom_string(Classe, S),
    (   memberchk(Classe, Tous) -> true ; domain_error(usage_du_code, Classe) ).

% diagnostic (protocole 1.1) : {sans_suffisante, preuves_avant_interruption}. sans_suffisante : la liste, ou null (document
% interrompu : non calculée) ; preuves_avant_interruption (NOYAU 0.4, Q3) : [] pour un document complet, ou sans preuve trouvée avant
% l'interruption ; sinon la liste, code par code, vérifiée, avec la mention
% « calcul incomplet ». Le diagnostic n'est écrit que si l'option le demande, ou s'il porte des preuves avant interruption
% (des résultats conditionnels que le calcul interrompu a trouvés : ils ne se perdent pas, sans jamais entrer dans codes).
diagnostic_de_sortie(Diag, SansSuff, Avant, Dg) :-
    (   Diag == true -> Dg = _{sans_suffisante: SansSuff, preuves_avant_interruption: Avant}
    ;   Avant = [_|_] -> Dg = _{sans_suffisante: SansSuff, preuves_avant_interruption: Avant}
    ;   Dg = null
    ).

% la garde dure : erreur delai_depasse (le champ est nul), sans codes ; le document est incomplet, avec sa phase
erreur_du_calcul(echec(Code, Msg), _, _, Code, Champ, Msg, null) :- !, Champ = null.
erreur_du_calcul(exception(time_limit_exceeded(garde)), Delai, Phase, delai_depasse, null, Msg,
                 _{cause: "delai", phase: PhaseS}) :- !,
    phase_d_interruption(Phase, PhaseS),
    garde_ms(Delai, G),
    format(string(Msg), "garde de ~w ms (2 * delai_ms + 5000) atteinte pendant la phase ~w : rien d'exploitable n'est sûr", [G, PhaseS]).
erreur_du_calcul(exception(E), _, _, erreur_interne, null, Msg, null) :- message_texte(E, Msg).

phase_d_interruption(P, S) :- ( phases_interruption(Ps), memberchk(P, Ps) -> atom_string(P, S) ; S = "traduction" ).

% le calcul d'un document : le lecteur, puis le noyau (codage.pl), qui certifie chaque preuve par le vérificateur.
% Res : ok(Codes, Ecartes, SansSuffisante, Complet, Cause, Phase, PreuvesAvantInterruption, CompletDiagnostique, InterruptionDiagnostique)
%      | interrompu(Phase) | echec(Code, Msg)
% Complet, Cause et Phase sont DÉCISIONNELS (la suffisante et la vérification : les requêtes de ids_en_retard, verification_sautee) ;
% CompletDiagnostique et InterruptionDiagnostique (null, ou {cause, necessaires_interrompues}) disent le calcul des nécessaires (F-27)
calcul_noyau(Ctx, Doc, Phrases, Budget, Delai, Diag, Res) :-
    catch(calcul_noyau_(Ctx, Doc, Phrases, Budget, Delai, Diag, Res), soft(Phase), Res = interrompu(Phase)).
calcul_noyau_(Ctx, Doc, Phrases, Budget, Delai, _, Res) :-
    % F-37 : le processus de figure ne reçoit que le texte de figure (texte_de_figure/2) ; le titre n'y est jamais : FinTitre vaut 0 et
    % dit_par_le_titre/3 n'est plus appelé (aucune assertion de modalité titre)
    get_dict(langue, Doc, L),
    nb_setval(phase_courante, lecture),
    get_time(T0),
    (   soft_appel(lecture, oedipamaas:lire_la_figure(Ctx, Doc, Phrases, Fs, MarqSansPortee))
    ->  nb_setval(marqueurs_sans_portee, document(Doc.id, MarqSansPortee)),
        assertions:valider(Fs, Err)
    ;   Err = lecteur_en_echec, Fs = []
    ),
    get_time(T1), ajouter_cout(lecture_propre, T1 - T0),
    (   Err == lecteur_en_echec -> Res = echec(analyse_impossible, "le lecteur n'a pas pu interpréter le texte")
    ;   Err \== [] -> term_string(Err, ES), Res = echec(assertions_invalides, ES)
    ;   nb_getval(delai_echeance, Echeance),           % le délai doux : l'échéance absolue du document, transmise au noyau
        K = Ctx.k,
        (   codage:coder(L, Fs, indexe, [budget(Budget), echeance(Echeance), k(K.module), preference(Ctx.preference)], Codes) -> true
        ;   throw(error(echec_du_noyau, _))
        ),
        nb_setval(phase_courante, traduction),
        nb_setval(delai_actif, false),
        kctx_de(K.module, K.usage, KCtx),
        nb_getval(ids_en_retard, EnRetard),                    % les suffisantes seules (F-27)
        nb_getval(ids_en_retard_necessaires, EnRetardN),
        % la vérification des codes est-elle sautée ? lu avant la vérification des preuves de Q3, qui peut l'être aussi sans que la
        % cause ni la phase du document en changent
        nb_getval(verification_sautee, Sautee),
        % NOYAU 0.4, Q3 : les preuves que le calcul interrompu a trouvées, vérifiées (hors de codes, de tout statut)
        preuves_avant_interruption(K.module, L, Codes, Echeance, Avant0),
        findall(H-V, verdict_preuve(H, V), Verdicts),
        findall(H-V, verdict_preuve_moins(H, V), VerdictsMoins),                       % garde C_E : [] si K n'a aucun alias réfuté
        % la source des témoins (protocole 1.9) : le graphe que le noyau a lu (normalisation:enrichir/3, comme codage.pl) et le champ
        % du document d'où vient le texte analysé (texte_de_figure/2)
        source_des_temoins(Doc, L, Fs, Source0),
        source_etiquetee(Doc, Source0, Source),
        codes_vers_json(L, reglage(Budget, Delai, EnRetard, Verdicts, VerdictsMoins), Codes, KCtx, Source,
                        Ctx.versions_des_strates, sortie(Js, Ecartes, SansSuff, Complet)),
        preuves_avant_interruption_json(K.module, Verdicts, Avant0, Source, Avant),
        (   ( EnRetard \== [] ; Sautee == true ) -> Cause = "delai" ; Cause = "budget" ),
        ( Sautee == true -> Phase = "verification" ; Phase = "satisfaction" ),
        interruption_diagnostique(Codes, EnRetardN, CompletDiag, IntDiag),
        Res = ok(Js, Ecartes, SansSuff, Complet, Cause, Phase, Avant, CompletDiag, IntDiag)
    ).

% source_des_temoins(+Doc, +Langue, +Assertions, -Source) : source(Graphe, Champ, TexteDuChamp), ou sans_source sans texte de figure
% (aucune preuve n'est alors possible). Champ : "description" si le texte de figure en vient, sinon "texte"
source_des_temoins(Doc, L, Fs, Source) :-
    (   texte_de_figure(Doc, _)
    ->  normalisation:enrichir(L, Fs, G),
        ( champ(Doc, description, _) -> K = description ; K = texte ),
        atom_string(K, Champ), get_dict(K, Doc, Brut),
        Source = source(G, Champ, Brut)
    ;   Source = sans_source
    ).

% source_etiquetee(+Doc, +Source0, -Source) : sous l'option de sûreté etiquettes, la source porte les étiquettes de la lecture du document
source_etiquetee(Doc, source(G, Champ, Brut), source(G, Champ, Brut, Etiquettes)) :-
    interpretation:option_surete(etiquettes), !,
    (   nb_current(etiquettes_de_l_appui, document(Id, Etiquettes0)), Id == Doc.id -> Etiquettes = Etiquettes0
    ;   throw(error(lecture_sans_etiquettes(Doc.id), _))
    ).
source_etiquetee(_, Source, Source).

% La lecture de la figure (D0-b, D-r) : le texte de figure du document, lu avec le genre effectif (genre_de_lecture/3), l'ancrage que ce genre et
% le mode strict décident (interpretation:ancrage_du_genre/3), et le récit rapporté. C'est le seul endroit où le chemin du noyau appelle le
% lecteur pour un document : calcul_noyau_/7 et assertions_de_figure/3 y passent tous deux. Échoue sans texte de figure.
lire_la_figure(Ctx, Doc, Phrases, Fs) :- lire_la_figure(Ctx, Doc, Phrases, Fs, _).

% MarqSansPortee : le nombre d'occurrences d'un marqueur de la liste M qui n'ont ouvert aucune portée (lecture.marqueurs_sans_portee ; amendement 3 du 19/12)
lire_la_figure(Ctx, Doc, Phrases, Fs, MarqSansPortee) :-
    texte_de_figure(Doc, Texte), get_dict(langue, Doc, L),
    options_de_lecture(Ctx, Doc, G, Os0),
    options_des_etiquettes(Doc, Os0, Os),
    (   memberchk(figuration(_), Os)
    ->  interpretation:interpreter(Texte, L, G, 0, Phrases, Fs, [figuration_trace(Trace)|Os], MarqSansPortee),
        nb_setval(trace_de_figuration, document(Doc.id, Trace))
    ;   interpretation:interpreter(Texte, L, G, 0, Phrases, Fs, Os, MarqSansPortee)
    ),
    (   memberchk(etiquettes(Etiquettes), Os) -> nb_setval(etiquettes_de_l_appui, document(Doc.id, Etiquettes)) ; true ).

% sous l'option de sûreté etiquettes (docs/ETIQUETTE_APPUI.md) : les étiquettes sortent par une variable, et le titre déclaré (S4) est
% passé au lecteur, qui ne l'analyse pas ; sans elle, les options sont inchangées
options_des_etiquettes(Doc, Os0, Os) :-
    (   interpretation:option_surete(etiquettes)
    ->  titres_declares(Doc, Titres),
        Os = [etiquettes(_), titre_declare(Titres)|Os0]
    ;   Os = Os0
    ).
% la déclaration de titre, et le texte de genre titre qui en diffère (F-37) : des mots à comparer, jamais une preuve
titres_declares(Doc, Titres) :-
    findall(T, ( declaration_de_titre(Doc, T) ; declaration_titre_texte(Doc, T) ), Titres).

% options_de_lecture(+Ctx, +Doc, -GenreEffectif, -Options) : le genre de lecture et les options du lecteur
% L'ancrage requis est la v1 (amendement du 19/12) ; OEDIPAMAAS_ANCRAGE=v2 demande la v2 (mondes.pl), réglage de comparaison, déclaré dans
% versions.reglages.ancrage ; l'environnement n'est lu qu'ici et ne décide ni du genre ni du mode strict.
options_de_lecture(Ctx, Doc, G, Os) :-
    get_dict(genre, Doc, G0), genre_de_lecture(Ctx, G0, G),
    mode_strict(Ctx, Doc, Strict),
    interpretation:ancrage_du_genre(G, Strict, A),
    (   getenv('OEDIPAMAAS_ANCRAGE', v2)
    ->  Os0 = [ancrage(A), recit_rapporte(true), noms_relationnels(true), designation_relationnelle(true), variante_ancrage(v2)]
    ;   Os0 = [ancrage(A), recit_rapporte(true), noms_relationnels(true), designation_relationnelle(true)]
    ),
    (   experience_demandee(Ctx, Xp) -> append(Os0, [experience(Xp)], Os1) ; Os1 = Os0 ),
    (   figuration_demandee(Ctx, Fg) -> append(Os1, [figuration(Fg)], Os) ; Os = Os1 ).

% l'expérience du lecteur demandée par la commande (--experience) ; échoue sans elle (le contexte d'un appel sans commande n'en a pas)
experience_demandee(Ctx, Xp) :- get_dict(experience, Ctx, Xp), Xp \== aucune.
% les règles de figuration demandées (--figuration) ; échoue sans elles
figuration_demandee(Ctx, Fg) :- get_dict(figuration, Ctx, Fg), Fg \== aucune.

% le mode strict du document : son option `strict` l'emporte sur celle de la commande (--strict) ; non strict par défaut
mode_strict(Ctx, Doc, Strict) :-
    (   get_dict(options, Doc, O), is_dict(O), get_dict(strict, O, S), memberchk(S, [true, false]) -> Strict = S
    ;   get_dict(strict, Ctx, S), memberchk(S, [true, false]) -> Strict = S
    ;   Strict = false
    ).

% lecture (protocole 1.5) : {genre, ancrage, strict, marqueurs_sans_portee} de la ligne d'un document du noyau qui a un texte de figure
% marqueurs_sans_portee : compté par la lecture du document (calcul_noyau_/7). Si cette lecture n'a pas abouti (interrompue par le délai pendant la phase de lecture :
% la ligne n'a aucun code), le compte est refait ici, sur la même analyse, sans délai : une lecture est déterministe, et la ligne ne dit jamais 0 faute de savoir.
% experience (facultatif, seulement si --experience est demandée) : {nom, appliquee} ; appliquee est faux quand l'ancrage est déjà requis (l'expérience est ignorée)
lecture_du_document(Ctx, Doc, A, Lec) :-
    options_de_lecture(Ctx, Doc, G, Os), memberchk(ancrage(An), Os),
    mode_strict(Ctx, Doc, Strict),
    atom_string(G, GS), atom_string(An, AS),
    marqueurs_sans_portee_du_document(Ctx, Doc, A, N),
    Lec0 = _{genre: GS, ancrage: AS, strict: Strict, marqueurs_sans_portee: N},
    (   memberchk(experience(Xp), Os)
    ->  atom_string(Xp, XpS), ( An == par_construction -> Appl = true ; Appl = false ),
        Lec1 = Lec0.put(experience, _{nom: XpS, appliquee: Appl})
    ;   Lec1 = Lec0
    ),
    (   memberchk(figuration(_), Os), diagnostic_du_document(Ctx, Doc, true)
    ->  trace_du_document(Ctx, Doc, A, Trace), maplist(trace_en_json, Trace, Js),
        Lec = Lec1.put(figuration, Js)
    ;   Lec = Lec1
    ).

% la trace de la lecture du document ; si elle n'a pas abouti (délai), elle est refaite, comme le compte des marqueurs
trace_du_document(Ctx, Doc, A, Trace) :-
    (   nb_current(trace_de_figuration, document(Id, Trace0)), Id == Doc.id -> Trace = Trace0
    ;   A = analyse(Phrases, _), lire_la_figure(Ctx, Doc, Phrases, _, _),
        nb_current(trace_de_figuration, document(Id2, Trace1)), Id2 == Doc.id -> Trace = Trace1
    ;   throw(error(lecture_sans_trace_de_figuration(Doc.id), _))
    ).
trace_en_json(figuration(A, R, Av, Ap), _{assertion: AS, regle: RS, avant: AvS, apres: ApS}) :-
    atom_string(A, AS), atom_string(R, RS), atom_string(Av, AvS), atom_string(Ap, ApS).

marqueurs_sans_portee_du_document(Ctx, Doc, A, N) :-
    (   nb_current(marqueurs_sans_portee, document(Id, N0)), Id == Doc.id -> N = N0
    ;   A = analyse(Phrases, _), compter_les_marqueurs(Ctx, Doc, Phrases, N) -> true
    ;   throw(error(lecture_sans_compte_de_marqueurs(Doc.id), _))
    ).
% le compte seul, sous les options de lire_la_figure/5 moins les traits de la désignation relationnelle : ce sont des faits en plus, sans
% effet sur les marqueurs, et ils demandent WordNet et WOLF
compter_les_marqueurs(Ctx, Doc, Phrases, N) :-
    texte_de_figure(Doc, Texte), get_dict(langue, Doc, L),
    options_de_lecture(Ctx, Doc, G, Os0),
    exclude(==(designation_relationnelle(true)), Os0, Os),
    interpretation:interpreter(Texte, L, G, 0, Phrases, _, Os, N).

%   assertions_de_figure(+Base, +Document, -Assertions) : les assertions (liste de termes validée par assertions:valider/2) que le chemin du noyau
%     passe au codage pour ce document : l'analyse du texte de figure (UDPipe, OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES), puis le lecteur, avec
%     l'ancrage du genre et du mode, et les portées du récit rapporté. Document : un dict comme une ligne du lot (id, texte ou description, langue,
%     genre, options dont `strict`) ; il passe par lire_entree/3 (genre par défaut : inconnu ; non strict sans options.strict : --strict n'existe pas
%     ici). Base : le dossier de la base, d'où sont chargées les ressources du lecteur (charger_ressources_du_lecteur/1, qui charge aussi la
%     morphologie). ÉCHOUE pour un document sans texte de figure (titre seul, ou texte de genre titre : F-37, aucun code) ;
%     LÈVE error(entree_invalide(Code, Champ, Message), _) pour une entrée que la commande refuserait, et error(assertions_invalides(Erreurs), _) si le
%     lecteur rend des assertions invalides (la commande en fait l'erreur `assertions_invalides`).
assertions_de_figure(Base, Doc0, Fs) :-
    must_be(atomic, Base), must_be(dict, Doc0),
    dict_pairs(Doc0, T, Ps0), maplist(valeur_d_entree, Ps0, Ps), dict_pairs(Doc1, T, Ps),
    lire_entree(Doc1, R, inconnu),
    (   R = ok(Doc) -> true
    ;   R = erreur(Code, Champ, Msg) -> throw(error(entree_invalide(Code, Champ, Msg), _))
    ),
    texte_de_figure(Doc, _),
    atom_string(BaseA, Base),
    % le lexique (R-J), WordNet et WOLF : les titres de personne (D-R7) et oeuvre_sujet (docs/PORTEE_NEGATION_MODALITE.md, III),
    % discours et recit_passe (docs/DISCOURS_SUR_L_OEUVRE.md) ; la morphologie : la fin d'un nom et le nombre d'une tête
    % (docs/CAMPAGNE_B_RP.md, §§ 7.3 et 7.5)
    charger_ressources_du_lecteur(BaseA),
    Ctx = ctx{genre: inconnu, strict: false},
    texte_de_figure(Doc, Texte), get_dict(langue, Doc, Langue),
    udpipe:analyser_lot([Texte], Langue, [Phrases]),
    (   lire_la_figure(Ctx, Doc, Phrases, Fs) -> true ; throw(error(lecteur_en_echec, _)) ),
    assertions:valider(Fs, Err),
    (   Err == [] -> true ; throw(error(assertions_invalides(Err), _)) ).

% ce que le lecteur consulte sous les options de la commande : le lexique des noms joints, WordNet et WOLF pour les titres de
% personne de la désignation relationnelle, et la morphologie (indexée après WordNet) pour les noms communs et le nombre
% (docs/CAMPAGNE_B_RP.md, §§ 7.3 et 7.5). Une ressource absente de la base est une erreur (aucun repli).
charger_ressources_du_lecteur(Base) :-
    charger_ressources(Base),
    charger_morphologie_du_noyau,
    (   predicate_property(ressources:wolf(_, _), number_of_clauses(N)), N > 0 -> true     % un wolf/2 déclaré sans clause n'est pas un WOLF chargé
    ;   directory_file_path(Base, 'ressources.qlf', R), load_files(R, [redefine_module(true)])
    ).

% les valeurs textuelles d'une entrée données en atomes (langue, genre, id, textes) sont des chaînes, comme dans le JSON d'un lot ; les autres valeurs ne changent pas
valeur_d_entree(K-V0, K-V) :-
    (   memberchk(K, [id, langue, genre, texte, titre, description]), atom(V0), V0 \== null, \+ memberchk(V0, [true, false]) -> atom_string(V0, V)
    ;   V = V0
    ).

% interruption_diagnostique(+Codes, +EnRetardN, -CompletDiag, -Int) : la complétude diagnostique du document (les codes du noyau,
% sans_suffisante compris : sortie_noyau:diagnostic_des_codes/3) ; Int : null si elle est complète, sinon {cause, necessaires_interrompues}.
% La cause est « delai » si une requête nécessaire a été interrompue par l'échéance du document (ids_en_retard_necessaires), sinon « budget ».
interruption_diagnostique(Codes, EnRetardN, CompletDiag, Int) :-
    diagnostic_des_codes(Codes, CompletDiag, N),
    (   CompletDiag == true -> Int = null
    ;   EnRetardN \== [] -> Int = _{cause: "delai", necessaires_interrompues: N}
    ;   Int = _{cause: "budget", necessaires_interrompues: N}
    ).

% --- Les preuves trouvées avant une interruption (NOYAU 0.4, Q3) -----------------------------------------------------------------
%
% Le moteur les expose par codage:preuves_avant_interruption(-Liste) : Liste = [interrompue(Notation, G, Requete, Preuves)], pour
% chaque requête que l'interruption (échéance ou budget) a arrêtée après avoir certifié des solutions sous hypothèses : leurs
% preuves complètes (jamais partielles), non vérifiées, G le graphe et Requete la requête compilée sur lesquels elles sont écrites.
% La commande vérifie chaque preuve (verificateur:verifier/6, noté comme les autres) tant que l'échéance du document n'est pas
% passée ; passée l'échéance, aucune vérification ne commence, sans exception : les preuves non examinées sont « non_verifie ».
% Rend [] (aucune : le document est complet, ou sans preuve trouvée) ou [pi(Notation, Preuves)]. Un moteur qui n'exposerait
% pas le prédicat lèverait une erreur d'existence : jamais un null qui masquerait le manque.
preuves_avant_interruption(K, LQ, Codes, Echeance, Avant) :-
    (   \+ forall(member(code(_, _, _, annexe(Co, _)), Codes), Co == complet)
    ->  codage:preuves_avant_interruption(Liste),
        nb_setval(verification_limite, Echeance),
        findall(pi(N, Ps),
                ( member(interrompue(N, G, Q, Ps), Liste), Ps = [_|_],
                  forall(member(P, Ps), ignore(verificateur:verifier(K, G, Q, LQ, P, accepte))) ),
                Avant)
    ;   Avant = []
    ).

% --- Le chemin historique (T1/T2) : l'ancien algorithme, appelé tel quel ---------------------------------------------------

% Les documents passent par les mêmes prédicats que analyser_documents/3 (analyses_langue/3, resultat/4) : la sortie
% d'origine est celle de l'ancienne commande, gardée telle quelle dans le champ « historique ». Les documents sont
% numérotés (un id répété n'est plus confondu avec un autre), et l'id d'origine est remis dans le résultat.
% La baseline ne rend rien de partiel : delai_ms est une interruption dure (erreur delai_depasse, sans code).
preparer_historique(Items, Vold, historique(Vold, ParLangue, Tr)) :-
    findall(N-Doc, member(item(N, ok(Doc)), Items), Valides),
    findall(L, ( member(_-D, Valides), get_dict(langue, D, L) ), Ls0), sort(Ls0, Ls),
    findall(Dold, ( member(N-D, Valides), doc_ancien(N, D, Dold) ), Dolds),
    findall(L-Analyses-Part,
            ( member(L, Ls), get_time(T0), analyses_langue(Dolds, L, Analyses), get_time(T1),
              aggregate_all(count, ( member(_-D, Valides), get_dict(langue, D, L) ), Nb),
              Part is (T1 - T0) / max(1, Nb) ),
            Tr),
    findall(L-Analyses, member(L-Analyses-_, Tr), ParLangue),
    installer_mesure_historique.

doc_ancien(N, D, Dold) :-
    atom_string(D.langue, L), atom_string(D.genre, G),
    findall(K-V, ( member(K, [texte, titre, description]), get_dict(K, D, V) ), Ts),
    dict_pairs(Dold, o, [id-N, langue-L, genre-G|Ts]).

installer_mesure_historique :-
    Module = raisonnement,
    wrap_predicate(Module:coder(_, _), mesure_raisonnement, W, oedipamaas:mesure_historique(W)).
mesure_historique(Goal) :-
    nb_setval(phase_courante, satisfaction),
    mesure_phase(raisonnement, aucune, Goal).

% la qualification de la baseline (E9) : « baseline historique », puis ses limites déclarées. T1/T2 est figé : le défaut n'est pas
% corrigé, il est dit
qualification_baseline("baseline historique ; delai_ms : interruption dure, contrôlée aussi après coup par la commande, car raisonnement:nom_de_lieu/1 (catch(_, _, fail)) avale l'interruption ; la sortie dépend du lot (défaut connu et figé)").

ligne_historique(Ctx, Vs, _, _, _, item(_, erreur(Id, Code, Champ, Msg)), Ligne-m(erreur)) :- !,
    ligne_en_erreur(Ctx, Vs, Id, Code, Champ, Msg, L0), valider_ligne(Ctx, Vs, L0, Ligne).
ligne_historique(Ctx, Vs, Vold, ParLangue, Tr, item(N, ok(Doc)), Ligne-Mes) :-
    doc_ancien(N, Doc, Dold),
    member(L-_-Part, Tr), get_dict(langue, Doc, L0), L == L0, !,
    remettre_couts, nb_setval(phase_courante, lecture),
    delai_du_document(Ctx, Doc, Delai),
    get_time(T0),
    DelaiS is Delai / 1000.0,
    catch(call_with_time_limit(DelaiS, resultat(Vold, ParLangue, Dold, R0), historique),
          time_limit_exceeded(historique), R0 = delai),
    get_time(T1), Total is T1 - T0,
    lire_cout(raisonnement, CR),
    Lecture is max(0.0, Total - CR) + Part,
    Id = Doc.id,
    % le délai se contrôle aussi après coup (5e précision) : la baseline figée avale l'interruption à un endroit localisé,
    % raisonnement:nom_de_lieu/1 (catch(_, _, fail), raisonnement.pl) ; si le temps écoulé dépasse delai_ms, le document est
    % delai_depasse, quel que soit le résultat rendu
    (   ( R0 == delai ; Total * 1000.0 > Delai )
    ->  nb_getval(phase_courante, Ph), phase_d_interruption(Ph, PhS),
        format(string(Msg), "delai_ms de ~w ms atteint (la baseline ne rend rien de partiel) pendant la phase ~w", [Delai, PhS]),
        ligne_en_erreur(Ctx, Vs, Id, delai_depasse, null, Msg, _{cause: "delai", phase: PhS}, L1), Mes = m(erreur)
    ;   Old = R0.put(document, Id),
        mapmap_ms([lecture-Lecture, raisonnement-CR], Mesures0),
        Couts = Mesures0.put(_{compilation: null, indexation: null, verification: null}),
        Mes = m(Couts, Total),
        (   get_dict(erreur, Old, EMsg)
        ->  ligne_en_erreur(Ctx, Vs, Id, erreur_historique, null, EMsg, L1a), L1 = L1a.put(historique, Old)
        ;   qualification_baseline(QB),
            usages_du_document(Doc, [], CodesB, FiltresB),
            enveloppe(Id, "historique-t1t2", QB, Vs,
                      _{complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
                        codes: CodesB, ecartes: [], diagnostic: null, couts_ms: Couts,
                        erreur: null, historique: Old}.put(FiltresB), L1)
        )
    ),
    valider_ligne(Ctx, Vs, L1, Ligne).

% --- Les lignes ----------------------------------------------------------------------------------------------------------

enveloppe(Id, Raisonneur, Qualification, Vs, Reste, L) :-
    version_protocole(P),
    L = Reste.put(_{protocole: P, document: Id, raisonneur: Raisonneur, qualification: Qualification, versions: Vs}).

% un document en erreur : complet faux, et ni codes, ni réfutations, ni diagnostic, ni coûts
ligne_en_erreur(Ctx, Vs, Id, Code, Champ, Msg, L) :- ligne_en_erreur(Ctx, Vs, Id, Code, Champ, Msg, null, L).
ligne_en_erreur(Ctx, Vs, Id, Code, Champ, Msg, Int, L) :-
    atom_string(Code, CodeS),
    ( Champ == '' -> Ch = null ; Champ == null -> Ch = null ; atom_string(Champ, Ch) ),
    ( Ctx.raisonneur == noyau -> ( qualification_du_noyau(Q), R = "noyau-0.4" ) ; ( qualification_baseline(Q), R = "historique-t1t2" ) ),
    enveloppe(Id, R, Q, Vs,
              _{complet: false, complet_diagnostic: false, interruption: Int, interruption_diagnostique: null,
                codes: null, ecartes: null, diagnostic: null, couts_ms: null,
                erreur: _{code: CodeS, champ: Ch, message: Msg}}, L).

% la ligne est contrôlée par le validateur sur son texte JSON relu ; une sortie non conforme n'est jamais écrite :
% elle est remplacée par une erreur « sortie_non_conforme » qui nomme le champ en cause
% Une validation qui épuise la mémoire (error(resource_error(_), _) : la ligne est trop grande pour être relue) ne perd ni le lot ni le
% document : la ligne devient une erreur_interne qui le dit (code de sortie 1, comptée au manifeste), et le lot continue.
valider_ligne(Ctx, Vs, L0, Ligne) :-
    catch(valider_ligne_(Ctx, Vs, L0, Ligne), error(resource_error(R), _), ligne_trop_grande(Ctx, Vs, L0, R, Ligne)).

ligne_trop_grande(Ctx, Vs, L0, R, Ligne) :-
    garbage_collect,
    ( get_dict(document, L0, Id) -> true ; Id = null ),
    format(string(M), "ressources épuisées (~q) pendant la validation de la sortie du document : la ligne n'est pas écrite", [R]),
    print_message(error, format("~s", [M])),
    ligne_en_erreur(Ctx, Vs, Id, erreur_interne, null, M, Ligne1),
    valider_ligne_(Ctx, Vs, Ligne1, Ligne).

% Les déchets sont ramassés deux fois, parce qu'une allocation sans ramassage préalable peut épuiser la pile alors que la place est
% prise par des données déjà mortes (docs/MEMOIRE_COMMANDE.md, § 5) : avant le contrôle, ceux du calcul du document (la relecture alloue
% beaucoup) ; après lui, la copie relue pour la validation, avant que la ligne ne soit écrite (l'écriture est hors de la garde de
% valider_ligne/4 : en série, un épuisement là perd le lot). La ligne rendue est L0, ou sa remplaçante : le ramassage ne la change pas.
% La garde de valider_ligne/4 reste pour une ligne qui ne tient pas même après ramassage.
valider_ligne_(Ctx, Vs, L0, Ligne) :-
    garbage_collect,
    controler_ligne(Ctx, Vs, L0, Ligne),
    garbage_collect.

% controler_ligne(+Ctx, +Vs, +L0, -Ligne) : la copie relue n'est atteignable que d'ici : morte au retour, le ramassage la reprend
controler_ligne(Ctx, Vs, L0, Ligne) :-
    atom_json_dict_ecrit(L0, L1), valider_sortie(L1, Es),
    (   Es == [] -> Ligne = L0
    ;   Es = [erreur(Champ, Msg)|_], length(Es, N),
        format(string(M), "sortie non conforme au protocole (~d erreur(s)) : ~w : ~s", [N, Champ, Msg]),
        print_message(error, format("~s", [M])),
        ( get_dict(document, L0, Id) -> true ; Id = null ),
        ligne_en_erreur(Ctx, Vs, Id, sortie_non_conforme, Champ, M, Ligne1),
        % A1, C8 : la ligne d'un document qui a un titre garde sa déclaration, si la ligne ainsi complétée est elle-même conforme
        (   get_dict(declarations, L0, Decl), Ligne2 = Ligne1.put(declarations, Decl),
            atom_json_dict_ecrit(Ligne2, Ligne2J), valider_sortie(Ligne2J, [])
        ->  Ligne = Ligne2
        ;   Ligne = Ligne1
        )
    ).

% le dict tel que le relira un client : écrit en JSON puis relu. Le texte JSON passe par un fichier en mémoire (hors des piles de
% Prolog) et non par une chaîne : une ligne de 100 Mo ne tient plus deux fois sur la pile (docs/MEMOIRE_COMMANDE.md). Le dict relu
% est le même qu'avec atom_json_dict/3 (mêmes options : json_read_dict/3 par défaut).
atom_json_dict_ecrit(D, D1) :-
    setup_call_cleanup(new_memory_file(MF),
        ( setup_call_cleanup(open_memory_file(MF, write, O, [encoding(utf8)]), json_write_dict(O, D, [width(0)]), close(O)),
          setup_call_cleanup(open_memory_file(MF, read, I, [encoding(utf8)]), json_read_dict(I, D1, []), close(I)) ),
        free_memory_file(MF)).

ecrire_ligne(Out, L) :- json_fixe_ecrire(Out, L, [width(0)]), nl(Out).

% --- Le manifeste du lot -----------------------------------------------------------------------------------------------

% manifeste_du_lot(+Ctx, +Vs, +Entree, +Sortie, +Compte, +Vides, +ChargementMs, +Duree, -M) : Compte est le compte cumulé des lignes écrites
% (compte_initial/1, compter_ligne/4) ; la somme de contrôle est celle des octets du fichier de sortie, lu par blocs
manifeste_du_lot(Ctx, Vs, Entree, Sortie, Compte, Vides, ChargementMs, Duree, M) :-
    N = Compte.documents, Ne = Compte.erreurs, Ni = Compte.incomplets, Nd = Compte.incomplets_diag,
    msort(Compte.statuts, Ss2),
    dict_pairs(Comptes, codes, Ss2),
    findall(P-Agg, ( phases_couts(Phs), member(P, Phs), memberchk(P-Vals, Compte.couts), agregat_phase(Vals, Agg) ), Aggs),
    % protocole 1.2 : les codes écrits d'usage appui_lexical_direct dont aucune preuve acceptée n'a d'appui lexical (la raison de leur usage
    % le dit) ; et la somme de leurs omis par classe (codes_omis_par_usage : {} si aucun document du lot n'a l'option usages) : l'un et l'autre
    % sont cumulés ligne par ligne (compter_ligne/4), jamais relus sur une liste de lignes
    SansAppui = Compte.sans_appui,
    omis_en_dict(Compte.omis, OmisLot),
    dict_pairs(Couts0, couts, Aggs), Couts = Couts0.put(chargement, ChargementMs),
    sha256_du_fichier(Sortie, H),
    version_protocole(P0),
    ( Ctx.raisonneur == noyau -> Rn = "noyau-0.4" ; Rn = "historique-t1t2" ),
    atom_string(Entree, ES),
    % protocole 1.1 : les langues des documents du lot (texte, requêtes) ; la baseline n'en a pas (null)
    (   Ctx.raisonneur == noyau
    ->  Las = Compte.langues, Vm = Vs.put(langues, _{texte: Las, requete: Las})
    ;   Vm = Vs
    ),
    % protocole 1.5 : les documents du lot par valeur d'ancrage (lecture.ancrage) ; les deux valeurs sont toujours écrites (0 pour la baseline, qui n'a pas de lecture)
    findall(A-Nb, ( member(A, [requis, par_construction]), ( memberchk(A-Nb0, Compte.ancrage) -> Nb = Nb0 ; Nb = 0 ) ), ParA),
    dict_pairs(ParAncrage, ancrages, ParA),
    % protocole 1.10 : les codes écrits du lot par catégorie, les quatre clés toujours présentes
    classes_de_categorie(Classes),
    findall(Cl-Nc, ( member(Cl, Classes), ( memberchk(Cl-Nc0, Compte.categories) -> Nc = Nc0 ; Nc = 0 ) ), ParC),
    dict_pairs(ParCategorie, categories, ParC),
    M = _{protocole: P0, raisonneur: Rn, versions: Vm, entree: ES, documents: N, erreurs: Ne, incomplets: Ni,
          incomplets_diagnostiques: Nd, lignes_vides: Vides, codes: Comptes, duree_s: Duree, couts_ms: Couts, sha256_sortie: H,
          codes_appui_lexical_direct_sans_appui_lexical: SansAppui, documents_sans_description: Compte.sans_description,
          documents_par_ancrage: ParAncrage, codes_par_categorie: ParCategorie}.put(OmisLot).

% omis_du_lot(+Lignes, -Dict) : _{codes_omis_par_usage: {classe: n}}, toujours écrit : la somme des `omis` des documents du lot, une clé par
% classe non retenue dans au moins un document (sa valeur peut être 0), dans l'ordre de présentation ; {} si aucun document du lot n'a
% l'option usages (USAGES_SORTIE § 4, précisé le 14/12). Le lot en flux cumule ligne par ligne (omis_de_ligne/3) : cette forme sur une liste
% de lignes est la même somme, pour les tests et les petites listes ; le manifeste lit le cumul (omis_en_dict/2).
omis_du_lot(Ls, Dict) :- foldl(omis_de_ligne, Ls, [], Acc), omis_en_dict(Acc, Dict).

% omis_de_ligne(+Ligne, +Acc0, -Acc) : Acc est une liste classe-somme (les classes de usages_de_sortie/1 dont au moins un document a une valeur) ;
% la ligne qui n'a pas usages_filtres.omis ne change rien
omis_de_ligne(L, Acc0, Acc) :-
    (   get_dict(usages_filtres, L, F), get_dict(omis, F, O)
    ->  usages_de_sortie(Tous), foldl(omis_de_classe(O), Tous, Acc0, Acc)
    ;   Acc = Acc0
    ).
omis_de_classe(O, A, Acc0, Acc) :-
    (   get_dict(A, O, V)
    ->  (   select(A-N0, Acc0, Acc1) -> N is N0 + V, Acc = [A-N|Acc1] ; Acc = [A-V|Acc0] )
    ;   Acc = Acc0
    ).
omis_en_dict(Acc, _{codes_omis_par_usage: Somme}) :-
    usages_de_sortie(Tous),
    findall(A-N, ( member(A, Tous), memberchk(A-N, Acc) ), Ps),
    dict_pairs(Somme, omis, Ps).

% le sha256 des octets du fichier, lu par blocs (la sortie d'un lot ne tient pas en mémoire) ; le même que celui de crypto_file_hash/3.
% crypto_file_hash/3 n'est pas employé : il lit le fichier en Prolog, en listes de codes sur la pile, et l'épuise dès qu'une part de la
% limite est occupée par des données vivantes. Ici chaque bloc de 64 Kio est lu en chaîne (un octet par caractère) et la boucle est
% terminale. La lecture alloue, et une allocation sans ramassage préalable peut lever resource_error alors que la place est prise par
% des données mortes : les déchets du lot sont donc ramassés avant. Les blocs déjà hachés restent sur la pile, et le ramassage automatique ne passe pas toujours à temps quand le
% fichier dépasse la place libre et que de grandes données sont vivantes : ils sont ramassés tous les 16 Mio lus, comme dans k/flux.pl
% (docs/MEMOIRE_COMMANDE.md, § 5)
sha256_du_fichier(Fichier, H) :-
    garbage_collect,
    crypto_context_new(C0, [algorithm(sha256), encoding(octet)]),
    setup_call_cleanup(open(Fichier, read, In, [type(binary)]), hacher_blocs(In, C0, C, 0), close(In)),
    crypto_context_hash(C, H).

% hacher_blocs(+In, +C0, -C, +N0) : N0 est le nombre d'octets déjà lus
hacher_blocs(In, C0, C, N0) :-
    read_string(In, 65536, Bloc),
    (   Bloc == "" -> C = C0
    ;   string_length(Bloc, L), N1 is N0 + L, crypto_data_context(Bloc, C0, C1),
        ( N1 // 16777216 =\= N0 // 16777216 -> garbage_collect ; true ),
        hacher_blocs(In, C1, C, N1)
    ).

% les agrégats d'une phase sur les valeurs des documents mesurés (les documents sans erreur) : somme, moyenne, médiane, max
agregat_phase(Vs0, Agg) :-
    (   Vs0 == [] -> Agg = null
    ;   msort(Vs0, Vs), sum_list(Vs, Somme), length(Vs, N), Moy is Somme / N,
        mediane(Vs, N, Med), last(Vs, Max),
        arrondi(Somme, S1), arrondi(Moy, M1), arrondi(Med, Md1), arrondi(Max, Mx1),
        Agg = _{somme: S1, moyenne: M1, mediane: Md1, max: Mx1, documents: N}
    ).
mediane(Vs, N, M) :-
    (   N mod 2 =:= 1 -> I is N // 2 + 1, nth1(I, Vs, M)
    ;   I is N // 2, J is I + 1, nth1(I, Vs, A), nth1(J, Vs, B), M is (A + B) / 2
    ).
arrondi(X, Y) :- Y is round(X * 1000) / 1000.0.


% analyser_documents(+Base, +Docs, -Resultats) : un lot ; UDPipe une fois par langue ; chaque document isolé
analyser_documents(Base, Docs, Rs) :-
    charger_base(Base),
    charger_raisonnement,
    versions(Base, Vs),
    findall(L, ( member(D, Docs), langue_doc(D, L) ), Ls0), sort(Ls0, Ls),
    findall(L-Analyses, ( member(L, Ls), analyses_langue(Docs, L, Analyses) ), ParLangue),
    maplist(resultat(Vs, ParLangue), Docs, Rs).

langue_doc(D, L) :- ( get_dict(langue, D, L0) -> atom_string(L, L0) ; L = fr ).

analyses_langue(Docs, L, Analyses) :-
    findall(Id-T, ( member(D, Docs), langue_doc(D, L), texte_doc(D, T), Id = D.id ), Paires),
    pairs_values(Paires, Textes),
    (   Textes == [] -> Analyses = []
    ;   catch(udpipe:analyser_lot(Textes, L, Ps), Err, ( print_message(error, Err), fail ))
    ->  pairs_keys(Paires, Ids), pairs_keys_values(Analyses, Ids, Ps)
    ;   Analyses = []
    ).

% le texte analysé : la description (champ « description », ou « texte »), précédée du titre s'il y en a un ; le titre
% seul est accepté mais ne donne aucun code établi (décision D15 : un titre est un indice, jamais une preuve)
texte_doc(D, T) :- texte_et_titre(D, T, _).
texte_et_titre(D, T, FinTitre) :-
    champ(D, titre, Ti), ( champ(D, description, De) -> true ; champ(D, texte, De) -> true ; De = "" ),
    !,
    string_length(Ti, FinTitre),
    (   De == "" -> T = Ti ; atomic_list_concat([Ti, '. ', De], A), atom_string(A, T) ).
texte_et_titre(D, T, 0) :- ( champ(D, description, T) -> true ; champ(D, texte, T) ).
% A1, V2 : le genre `titre` qualifie le champ `texte` ; il ne gouverne jamais la lecture d'une description. Une description d'un document
% de genre titre est lue avec le genre que le document aurait sans ce genre : le genre par défaut de la commande (--genre), ou inconnu si
% ce défaut est lui-même titre. Les autres genres passent tels quels.
genre_de_lecture(Ctx, G0, G) :-
    (   G0 == titre -> ( Ctx.genre == titre -> G = inconnu ; G = Ctx.genre ) ; G = G0 ).

% F-37 (décision de la propriétaire, Q-R1 (a)) : un titre est une déclaration rendue telle quelle ; il n'entre pas dans le processus de figure.
%   texte_de_figure(+Doc, -T) : le texte que le lecteur et le noyau reçoivent : « description » s'il est présent et non vide ; sinon « texte »,
%     sauf si le genre effectif du document est titre (le texte est alors le titre). Jamais le champ « titre ». Échoue s'il n'y en a pas.
%   declaration_de_titre(+Doc, -T) : « titre » s'il est présent et non vide ; sinon « texte » si le genre effectif est titre. Si les deux
%     existent, la déclaration est le champ « titre », et le texte de genre titre (qui n'est pas une description) est rendu à part
%     (declaration_titre_texte/2 ; docs/INTEGRATION_NOYAU.md).
%   Le genre effectif est celui du document (lire_entree/3 y a déjà mis le genre par défaut quand il n'en a pas).
texte_de_figure(D, T) :-
    (   champ(D, description, T0) -> T = T0
    ;   \+ genre_titre(D), champ(D, texte, T0) -> T = T0
    ).
declaration_de_titre(D, T) :-
    (   champ(D, titre, T0) -> T = T0
    ;   genre_titre(D), champ(D, texte, T0) -> T = T0
    ).
%   declaration_titre_texte(+Doc, -T) : A1, V3 : quand le document a le champ « titre » ET un « texte » de genre titre, ce texte, s'il diffère
%     du champ après le retrait des espaces de bord ; il est rendu dans declarations.titre_texte. Échoue sinon.
declaration_titre_texte(D, T) :-
    champ(D, titre, Ti), genre_titre(D), champ(D, texte, T), T \== Ti.
genre_titre(D) :- get_dict(genre, D, G), ( G == titre ; G == "titre" ), !.
champ(D, K, V) :- get_dict(K, D, V0), string(V0), split_string(V0, "", " \t\n", [V]), V \== "".

resultat(Vs, ParLangue, D, R) :-
    Id = D.get(id, ""),
    (   \+ texte_doc(D, _)
    ->  R0 = _{erreur: "texte absent ou vide"}
    ;   catch(resultat_(Vs, ParLangue, D, R0), Err,
              (   interruption_de_ressource(Err) -> throw(Err)      % jamais avalée : le délai du document (garde)
              ;   message_to_codes(Err, Msg), R0 = _{erreur: Msg} ))
    ->  true
    ;   R0 = _{erreur: "analyse impossible"}
    ),
    R = R0.put(document, Id).

interruption_de_ressource(time_limit_exceeded).
interruption_de_ressource(time_limit_exceeded(_)).

message_to_codes(Err, Msg) :- message_to_codes(Err, [], Cs) -> string_codes(Msg, Cs) ; term_string(Err, Msg).
message_to_codes(E, _, Cs) :- catch(( message_to_codes_(E, Cs) ), _, fail).
message_to_codes_(E, Cs) :- format(codes(Cs), "~q", [E]).

resultat_(Vs, ParLangue, D, R) :-
    texte_et_titre(D, Texte, FinTitre), langue_doc(D, L),
    ( get_dict(genre, D, G0) -> atom_string(G, G0) ; G = inconnu ),
    memberchk(L-Analyses, ParLangue), memberchk(D.id-Phrases, Analyses),
    interpretation:interpreter(Texte, L, G, FinTitre, Phrases, Fs0),
    dit_par_le_titre(FinTitre, Fs0, Fs),
    assertions:valider(Fs, Err),
    (   Err \== [] -> term_string(Err, ES), R = _{erreur: ES}
    ;   t1t2(coder(Fs, C)),
        objets(Fs, Os), incompris(Fs, Is),
        crypto_data_hash(Texte, H, [algorithm(sha256)]),
        R = _{versions: Vs.put(entree, H), etablis: C.etablis, candidats: C.candidats,
              contredits: C.contredits, objets: Os, incompris: Is}
    ).

% ce qui n'est dit que dans le titre (passage entièrement dans le titre) : modalité « titre », un indice qui ne fonde
% aucun code établi ; ce que la description dit aussi reste porté par sa propre assertion
dit_par_le_titre(0, Fs, Fs) :- !.
dit_par_le_titre(Fin, Fs0, Fs) :-
    findall(A, ( member(F, Fs0), assertion_passage(F, A, P), memberchk(passage(P, _, F2), Fs0), F2 =< Fin ), As0),
    sort(As0, As),
    maplist(requalifier(As), Fs0, Fs).
assertion_passage(entite(E, _, P), E, P).
assertion_passage(nom(A, _, _, P), A, P).
assertion_passage(propriete(A, _, _, P), A, P).
assertion_passage(evenement(V, _, P), V, P).
assertion_passage(relation(A, _, _, _, P), A, P).
requalifier(As, modalite(A, M0), modalite(A, M)) :- !, ( memberchk(A, As), M0 == affirme -> M = titre ; M = M0 ).
requalifier(_, F, F).

objets(Fs, Os) :-
    findall(O, ( member(entite(E, Tete, P), Fs), memberchk(passage(P, D, F), Fs), texte_de(Fs, D, F, T),
                 ( memberchk(nom(_, E, Nom, _), Fs) -> true ; Nom = null ),
                 O = _{id: E, tete: Tete, nom: Nom, passage: [D, F], texte: T} ), Os).
incompris(Fs, Is) :-
    findall(_{passage: [D, F], texte: T, raison: R},
            ( member(incompris(P, R), Fs), memberchk(passage(P, D, F), Fs), texte_de(Fs, D, F, T) ), Is).
texte_de(Fs, D, F, T) :- memberchk(texte(Tx), Fs), L is F - D, sub_string(Tx, D, L, _, T).

% versions : moteur, base (manifeste d'Iconclass), analyseur et modèles, règles (empreinte des fichiers du moteur)
versions(Base, _{moteur: Vm, base: Vb, analyseur: Va, regles: Vr}) :-
    version_moteur(Vm),
    directory_file_path(Base, 'manifeste-iconclass.json', MI),
    (   exists_file(MI) -> setup_call_cleanup(open(MI, read, S), json_read_dict(S, J), close(S)),
        ( get_dict(commit, J, Cm) -> true ; Cm = inconnu ), format(string(Vb), "iconclass ~w ; wordnet 3.0", [Cm])
    ;   Vb = "inconnue"
    ),
    (   getenv('OEDIPAMAAS_ANALYSEUR', stanza)                 % D20
    ->  ( getenv('OEDIPAMAAS_STANZA', Ds) -> true
        ;   throw(error(existence_error(reglage, 'OEDIPAMAAS_STANZA'),
                        context(versions/2, 'le dossier des modèles de Stanza : --stanza DOSSIER ou OEDIPAMAAS_STANZA')))
        ),
        format(string(Va), "stanza 1.10.1 (modèles ~w)", [Ds])
    ;   catch(udpipe:configuration(Cf), _, fail)
    ->  dict_pairs(Cf.modeles, _, Ms), findall(M, ( member(_-X, Ms), format(string(M), "~w ~w", [X.fichier, X.sha256]) ), Mss),
        atomic_list_concat(['udpipe'|Mss], ' ; ', Va0), atom_string(Va0, Va)
    ;   Va = "non configuré"
    ),
    module_property(oedipamaas, file(F)), file_directory_name(F, Dir),
    file_directory_name(Dir, Racine), directory_file_path(Racine, k, DirK),
    findall(C, ( ( member(X, [assertions, conllu, interpretation, raisonnement, noms_propres, udpipe, oedipamaas, arbre, notation, mondes]), Dx = Dir
                 ; member(X, [lecture_lexique]), Dx = DirK ),         % les mots que le lecteur consulte (LEXIQUE_LECTURE.md, § 3)
                 atom_concat(X, '.pl', Fx), directory_file_path(Dx, Fx, Px), read_file_to_string(Px, C, []) ), Cs),
    atomic_list_concat(Cs, Tout), crypto_data_hash(Tout, H, [algorithm(sha256)]),
    string_concat("sha256:", H, Vr).
