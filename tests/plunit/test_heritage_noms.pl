/*  Acceptation de « l'héritage d'une personne n'élargit pas un nom aux autres individus » (SPEC_HERITAGE_NOMS v0.1, 26/12 ;
    constat : p3_preposition_2412/ANALYSE_303.md, § 4).

    CE QUE LA SPÉCIFICATION DIT.
      H-1  l'héritage H1 n'ajoute à nom(X, [K]) que les clés de l'ancêtre qui désignent le même individu que K (variantes
           déclarées par les listes de noms des notations d'individu), ou K lui-même ;
      H-2  sans variante déclarée, nom(X, [K]) reste tel quel ;
      H-3  la forme H3 (v(personne)) et la raison personne_heritee_non_liee ne changent pas ;
      invariants : retrait seulement (nouvelle liste incluse dans l'ancienne, donc nouvelle suffisante => ancienne) ; aucune
      ligne ne gagne « compilee ».

    CE QU'ELLE NE DÉCIDE PAS (les tests bornent alors, sans choisir : aucune clé n'est ni exigée ni interdite).
      (A) des noms du même individu qui ne figurent ensemble dans AUCUNE liste d'une notation d'individu (JUPITER / ZEUS,
          HERCULE / HERCULES / HERACLES, APOLLO / PHOEBUS, HARPAGE / HARPAGUS) : synonymes/1 ci-dessous ;
      (B) des clés qu'une liste d'individu réunit sans qu'elles désignent un même individu (DOMINICAN, MAROC ; les membres
          de COSMAS & DAMIAN) : polluant/1 et membres_distincts/2 ci-dessous.
    Ces deux listes sont des TOLÉRANCES de test (elles élargissent l'intervalle admis), jamais des exigences, et elles
    n'ont aucune raison de se retrouver dans le code testé (la spécification interdit les listes de mots).
    La spécification ne dit rien de la nécessaire : les tests exigent seulement qu'elle reste un retrait et qu'elle soit
    impliquée par la suffisante.

    LES ATTENDUS des cas fixes viennent du libellé (quel mot porte la variable : e_P_I est le mot de rang I) et de la
    ressource (le test « attendus_coherents_avec_la_ressource » le contrôle), jamais d'une sortie du code testé. L'AVANT
    (suffisante, nécessaire, statut, raisons) est lu dans l'index de référence base_ref_2612b, produit par l'ancien
    comportement ; il est aussi le mutant « union de tout » : le contrôle doit le refuser.

    Cas tirés : 40 lignes à héritage H1 (suffisante avec nom(v(V), L), V \== personne, |L| >= 2 ; 5158 lignes) de l'index
    de référence : liste triée des N-L, set_random(seed(20261226)), random_permutation/2, les 40 premières (l'une d'elles,
    71H1451 en, est rangée avec les lignes nommées).

    BASE. OEDIPAMAAS_BASE (copie de base_ref_2612b/base) ; l'index d'avant est BASE/requetes_index.pl, ou le fichier de
    OEDIPAMAAS_HERITAGE_AVANT quand la base a été reconstruite avec le nouveau code. Sans base : groupes SAUTÉS, avec un
    avertissement. OEDIPAMAAS_INDEX_APRES (requetes_index.pl reconstruit avec le nouveau code) active le contrôle sur
    l'index complet ; sans elle il est sauté, avec un avertissement.
    GÉNÉRATIF. Graine 20261226, ou OEDIPAMAAS_GRAINE_HERITAGE ; taille 150, ou OEDIPAMAAS_TAILLE_HERITAGE ; un échec
    écrit la graine, la ligne et les violations.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(assoc)).
:- use_module('../../oedipamaas/socle/noms_propres', [normaliser_nom/2]).
:- use_module(connaissances_essai).
:- use_module(adaptation_04, []).

:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S),
   asserta(user:file_search_path(socle_heritage, S)).

:- dynamic avant/3, indiv/2, charge/0.

% ===================================================================================================================
% La base
% ===================================================================================================================

fichier_base(F, C) :- getenv('OEDIPAMAAS_BASE', B), B \== '', atomic_list_concat([B, '/', F], C).

chemin_avant(P) :- ( getenv('OEDIPAMAAS_HERITAGE_AVANT', P0), P0 \== '' -> P = P0 ; fichier_base('requetes_index.pl', P) ).

base_disponible :-
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
           ( fichier_base(F, C), exists_file(C) )),
    chemin_avant(P), exists_file(P).

index_apres(P) :- getenv('OEDIPAMAAS_INDEX_APRES', P), P \== ''.
apres_disponible :- base_disponible, index_apres(P), exists_file(P).

:- (   base_disponible -> true
   ;   format(user_error, "test_heritage_noms : ATTENTION : OEDIPAMAAS_BASE absente ou incomplète (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl, definitions_index.pl, et l'index d'avant requetes_index.pl ou OEDIPAMAAS_HERITAGE_AVANT) : les groupes heritage_noms_reel sont SAUTÉS~n", [])
   ).
:- (   index_apres(P0) -> ( exists_file(P0) -> true ; throw(error(existence_error(file, P0), 'OEDIPAMAAS_INDEX_APRES')) )
   ;   format(user_error, "test_heritage_noms : OEDIPAMAAS_INDEX_APRES non définie : le groupe heritage_noms_index_complet est SAUTÉ~n", [])
   ).

charger :- charge, !.
charger :-
    use_module(socle_heritage(oedipamaas), []),
    fichier_base('.', Base0), absolute_file_name(Base0, Base, [file_type(directory)]),
    oedipamaas:charger_base(Base),
    forall(member(F, ['ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
           ( fichier_base(F, C), load_files(C, [if(not_loaded)]) )),
    use_module(socle_heritage(requetes_iconclass), []),
    use_module(socle_heritage(arbre), []),
    charger_avant, charger_ressource_des_noms,
    assertz(charge).

lire_lignes(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_(S, Lignes), close(S)).
lire_(S, Ls) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ls = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, _) -> Ls = [(N-L)-l(Ty, Su, Ne, St, Rs)|Ls1], lire_(S, Ls1)
    ;   lire_(S, Ls)
    ).

% L'index d'avant doit bien être un index d'AVANT : sinon tout « retrait » serait vide de sens. Erreur, pas de repli.
charger_avant :-
    chemin_avant(P), lire_lignes(P, Ls),
    forall(member((N-L)-R, Ls), ( avant(N, L, _) -> true ; assertz(avant(N, L, R)) )),
    (   avant('71H1451', en, l(_, requete(_, F), _, _, _)), paire_de(F, _-Ks), msort(Ks, ['DAVID', 'GOLIATH']) -> true
    ;   throw(error(domain_error(index_d_avant_l_heritage_corrige, P),
                    'l\'index d\'avant doit porter nom(_, [\'DAVID\',\'GOLIATH\']) sur 71H1451 en ; donner OEDIPAMAAS_HERITAGE_AVANT'))
    ).

% la ressource des noms d'individus : les listes de noms des notations d'INDIVIDU (deux langues)
charger_ressource_des_noms :-
    forall(( definitions_index:definition(_, _, def(individu, Ex, _, _, _)), member(un_de([[nom(Ks)]]), Ex), is_list(Ks),
             member(K, Ks), member(K2, Ks), K \== K2 ),
           ( indiv(K, K2) -> true ; assertz(indiv(K, K2)) )).

% ===================================================================================================================
% Les tolérances (ce que la spécification ne décide pas)
% ===================================================================================================================

% (B) clés des listes d'individu qui ne sont pas un nom de l'individu : ni exigées ni interdites
polluant(K) :-
    memberchk(K, ['STS', 'DOMINICAN', 'BENEDICTINE', 'CARMELITE', 'CARTHUSIAN', 'FRANCISCAN', 'FRANCISCAINS', 'LAZARIST',
                  'VINCENTIAN CONGREGATION', 'ANTIOCH', 'CANTERBERY', 'CANTERBURY', 'VILLANUEVA', 'MAROC', 'MARTYRS',
                  'GRAAL', 'ROMAN', 'ISH', 'SPARTA', 'SPARTE', 'SPARTAN WOMEN', 'NOAH\'S SONS', 'DONATIEN']).
% (B) individus distincts réunis par la liste d'une notation de groupe (11H(COSMAS & DAMIAN) …), ou attribution douteuse
membres_distincts(A, B) :- ( membres_(A, B) ; membres_(B, A) ).
membres_(A, B) :-
    member(G1-G2, [ ['COSMAS', 'COME']-['DAMIAN', 'DAMIEN'], ['CRISPIN', 'CREPIN']-['CRISPINIAN', 'CREPINIEN'],
                    ['GERVASE', 'GERVAIS']-['PROTASE', 'PROTAIS'], ['CYR', 'CYRICUS']-['JULITTA', 'JULITTE'],
                    ['GIOVANNI', 'JEAN', 'JOHN']-['PAOLO', 'PAUL'], ['AUGUSTINE']-['NICHOLAS OF TOLENTINO', 'NICOLAS DE TOLENTINO'],
                    ['HARMODIUS']-['ARISTOGITON'] ]),
    memberchk(A, G1), memberchk(B, G2).

doit_garder(K, K2) :- indiv(K, K2), \+ polluant(K2), \+ polluant(K), \+ membres_distincts(K, K2), \+ groupe(K), \+ groupe(K2).
groupe(K) :- sub_atom(K, _, _, _, ' & ').

% (A) même individu, sous des noms qu'aucune liste d'individu ne réunit : tolérés
peut_garder(K, K2) :- indiv(K, K2).
peut_garder(K, K2) :- synonymes(G), memberchk(K, G), member(K2, G), K2 \== K.

synonymes(G) :- member(G,
   [ ['ACHILLE','ACHILLES'], ['ADMETE','ADMETUS'], ['AEACUS','EAQUE'], ['AEGEUS','EGEE'],
     ['AEMILIUS PAPINIANUS','PAPINIANUS','PAPINIEN'], ['AEOLUS','EOLE'], ['AESCHYLUS','ESCHYLE'],
     ['AESCULAPIUS','ASCLEPIUS','ESCULAPE'], ['ALBINIUS, L.','LUCCIUS ALBINUS','LUCIUS ALBINIUS'], ['AMAZONES','AMAZONS'],
     ['ANCHISE','ANCHISES'], ['ANCUS MARTIUS','KING ANCUS MARTIUS','MARCIUS'], ['ANDROCLES','ANDROCLUS'],
     ['ANDROMACHE','ANDROMAQUE'], ['ANTIOCHUS I','SOTER'], ['ANTOINE','MARK ANTONY'], ['APHRODITE','VENUS'],
     ['APOLLO','APOLLON','PHEBUS','PHOEBUS'], ['APPIUS CLAUDIUS CAECUS','CLAUDIUS, A.'],
     ['AQUILIUS, M\'.','MANIUS AQUILIUS','MOENIUS AQUILIUS'], ['AQUILO','BOREAS','BOREE'], ['ARES','MARS'],
     ['ARIADNE','ARIANE'], ['ARISTAEUS','ARISTEE'], ['ARISTOMENE','ARISTOMENES'], ['ARTEMIS','DIANA','DIANE'],
     ['ARTEMISE','ARTEMISIA'], ['ASCAGNE','ASCANIUS','IULE','JULUS'], ['ASTRAEA','ASTREE','DICE','DIKE'],
     ['ATREE','ATREUS'], ['ATTIS','ATYS'], ['ATTIUS NAVIUS','NAVIUS'], ['AURELIAN','AURELIEN'], ['AURORA','AURORE','EOS'],
     ['BACCHUS','DIONYSOS','DIONYSUS','DIONYSOS-ZAGREUS','ZAGREUS'], ['BAPTIST','JOHN'], ['BERECYNTIA','CYBELE'],
     ['BRUTUS, M.J.','MARCUS JUNIUS BRUTUS'], ['C','C FABIUS DORSUO','DORSO','FABIUS DORSUO, C.'],
     ['C','C FURIUS CRESSINUS','FURIUS CRESSINUS, C.'], ['C','C POPILIUS LAENAS','LAENAS, C.P.'],
     ['CAIUS DUILIUS','DUILIUS, C.','GAIUS DUILIUS'], ['CAIUS FABRICIUS','FABRICIUS, C.'],
     ['CAIUS MUTIUS SCAEVOLA','GAIUS MUCIUS SCAEVOLA','SCAEVOLA, C.M.'],
     ['CAIUS SEMPRONIUS GRACCHUS','GAIUS SEMPRONIUS GRACCHUS','GRACCHUS, C.S.'], ['CAMILLA','CAMILLE'],
     ['CANACE','CANACHE'], ['CASSIUS, SP.','SPURIUS CASSIUS'],
     ['CATILINE','LUCIUS SERGIUS CATALINA','LUCIUS SERGIUS CATILINA'],
     ['CATO THE ELDER','MARCUS PORCIUS CATO','MARCUS PORCIUS CATO THE ELDER'],
     ['CATO THE YOUNGER','MARCUS PORCIUS CATO','MARCUS PORCIUS CATO THE YOUNGER'], ['CEPHALE','CEPHALUS'],
     ['CERES','DEMETER'], ['CICERO','CICERON'], ['CIMBRIAN','CIMBRIAN WOMEN'], ['CIMON','CIMON THE ATHENIAN'],
     ['CIVILIS','JULIUS CLAUDIUS CIVILIS'], ['CLAUDE','CLAUDIUS','CLAUDIUS THE ROMAN'],
     ['CLAUDIUS','CLODIUS PULCHER, P.','PUBLIUS CLODIUS PULCHER'], ['CLEOPATRA','CLEOPATRE'],
     ['CNEIUS POMPEIUS MAGNUS','GNAEUS POMPEIUS MAGNUS','POMPEY'], ['COMMODE','COMMODUS','COMMODUS THE ROMAN'],
     ['CORIOLAN','CORIOLANUS'], ['CORNELIA','CORNELIE'], ['CRASSUS, M.L.','M','M LICINIUS CRASSUS'],
     ['CRESUS','CROESUS'], ['CRONOS','CRONUS','SATURN','SATURNE'], ['CUPID','CUPIDON','EROS'],
     ['CURTIUS, M.','MARCUS CURTIUS'], ['DAEDALUS','DEDALE'], ['DANAIDES','DANAIDS'], ['DARIUS','DARIUS I'],
     ['DEMOCRITE','DEMOCRITUS'], ['DEMOSTHENE','DEMOSTHENES'], ['DENTATUS, M\'.C.','MANIUS CURIUS DENTATUS'],
     ['DIDO','DIDON'], ['DIOGENE','DIOGENES'], ['DIOSCURES','DIOSCURI'], ['EMPEDOCLE','EMPEDOCLES'],
     ['EVANDER','EVANDRE'], ['FABIUS MAXIMUS, Q.','QUINTUS FABIUS MAXIMUS CUNCTATOR'], ['FAVONIUS','ZEPHYR','ZEPHYRUS'],
     ['FLORA','FLORE'], ['GAIA CAECILIA','TANAQUIL'], ['GALATEA','GALATEE'], ['HADES','PLUTO','PLUTON'],
     ['HANNO','HANNON DE CARTHAGE'], ['HARMONIA','HARMONIE'], ['HARPAGE','HARPAGUS'], ['HEBE','JEUNESSE','JUVENTAS'],
     ['HEPHAESTUS','HEPHAISTOS','VULCAIN','VULCAN'], ['HERA','JUNO','JUNON'], ['HERACLES','HERCULE','HERCULES'],
     ['HERACLITE','HERACLITUS'], ['HERMAPHRODITE','HERMAPHRODITUS'], ['HERMES','MERCURE','MERCURY'],
     ['HERSILIA','HERSILIE'], ['HESTIA','VESTA'], ['HIPPOCLIDES','HIPPOCLIDES DE CORINTHE','HIPPOCLIDES OF CORINTH'],
     ['HIPPOCRATE','HIPPOCRATES'], ['HYMEN','HYMENEE'], ['HYPNOS','SLEEP','SOMNUS'], ['JULIA','JULIE'],
     ['JULIUS SABINUS','SABINUS, J.'], ['JUPITER','ZEUS'], ['JUBELLIUS TAUREA, T.','T JUBELLIUS TAUREA'],
     ['LEONIDAS','LEONIDAS I'], ['LEPIDE','LEPIDUS, M.A.','MARCUS AEMILIUS LEPIDUS'], ['LEUCIPPE','LEUCIPPUS'],
     ['LEUCOTHEA','LEUCOTHOE'], ['LIVIA','LIVIE'], ['LUCIUS AELIUS SEJANUS','SEJAN','SEJANUS, L.A.'],
     ['LUCIUS AEMILIUS PAUL','PAUL EMILE','PAULUS, L.A.'], ['LUCIUS CAECILIUS METELLUS','METELLUS, L.C.'],
     ['LUCIUS SICCIUS','SICCIUS, L.'], ['LUCRECE','LUCRETIA'], ['LYCURGUE DE SPARTE','LYCURGUS'],
     ['LYSIMACHUS','LYSIMAQUE'], ['MAELIUS, SP.','SPURIUS MAELIUS'], ['MANLIUS, M.','MARCUS MANLIUS CAPITOLINUS'],
     ['MARC AURELE','MARCUS AURELIUS'], ['MARCUS ATILIUS REGULUS','REGULUS, M.A.'], ['MARCUS OPPIUS','OPPIUS, M.'],
     ['MELEAGER','MELEAGRE'], ['METIUS SUFFETIUS','METTIUS FUFETIUS'], ['MILON','MILON DE CROTONE','MILON OF CROTON'],
     ['MINERVA','MINERVE'], ['MINOTAUR','MINOTAURE'], ['MOABITE','RUTH'], ['NEANTHES','NEANTHUS'],
     ['NEOPTOLEME','NEOPTOLEMUS'], ['NEPTUNE','POSEIDON'], ['OCEAN','OCEANUS'], ['OCYRHOE','OCYROE'],
     ['OEDIPE','OEDIPUS'], ['ORESTE','ORESTES'], ['ORPHEE','ORPHEUS'], ['OTHRIADES','OTHRYADES'], ['OVID','OVIDE'],
     ['P CORNELIUS SCIPIO AFRICANUS','P CORNELIUS SCIPIO AFRICANUS MAJOR','SCIPIO AFRICANUS MAJOR'],
     ['P CORNELIUS SCIPIO AFRICANUS MINOR','PCORNELIUS SCIPIO AFRICANUS MINOR','SCIPIO AFRICANUS MINOR'],
     ['P CORNELIUS SCIPIO NASICA','P CORNELIUS SCIPION NASICA','SCIPIO NASICA, P.C.'], ['P QUINTILIUS VARUS','VARUS, P.Q.'],
     ['PALAEMON','PALEMON'], ['PANDORA','PANDORE'], ['PANTHEA','PANTHEE'], ['PELEE','PELEUS'], ['PELIAS','PELIAS & NELEUS'],
     ['PENEE','PENEUS'], ['PENTHEE','PENTHEUS'], ['PERILLE','PERILLUS'], ['PERSEE','PERSEUS'], ['PHEBUS','PHOEBUS'],
     ['PHILIP','PHILIP OF MACEDON','PHILIPPE DE MACEDOINE'], ['PHINEE','PHINEUS'], ['PINDAR','PINDARE'],
     ['POLYCRATE','POLYCRATES'], ['POMPEIUS, S.','SEXTUS POMPEIUS'], ['PRIAPE','PRIAPUS'], ['PROMETHEE','PROMETHEUS'],
     ['PROSERPINA','PROSERPINE'], ['PTOLEMEE II PHILADELPHE','PTOLEMY II','PTOLEMY PHILADELPHUS'],
     ['QUINTUS SERTORIUS','SERTORIUS, Q.'], ['SABINE','SABINE WOMEN','SABINES'], ['SALMONEE','SALMONEUS'],
     ['SARDANAPALE','SARDANAPALUS'], ['SENECA','SENEQUE'], ['SEPTIME SEVERE','SEPTIMIUS SEVERUS','SEVERUS, L.S.'],
     ['SILENE','SILENUS'], ['SOCRATE','SOCRATES'], ['TANTALE','TANTALUS'],
     ['TARQUIN','TARQUIN THE ELDER','TARQUINIUS PRISCUS','TARQUINIUS SUPERBUS'], ['TELEMACHUS','TELEMAQUE'],
     ['THEMISTOCLE','THEMISTOCLES'], ['THERAMENE','THERAMENES'], ['THESEE','THESEUS'],
     ['TIMON','TIMON D\'ATHENES','TIMON OF ATHENS'], ['TRIPTOLEME','TRIPTOLEMUS'], ['ULYSSE','ULYSSES'],
     ['VALERIAN','VALERIEN'], ['VERTUMNE','VERTUMNUS'], ['VESPASIAN','VESPASIEN'], ['VIRGINIA','VIRGINIE'],
     ['ZENOBIA','ZENOBIE','ZENOBIA SEPTIMIA'] ]).

% ===================================================================================================================
% Les cas fixes
% ===================================================================================================================
% cas(Notation, Langue, Origine, Attendus) ; Attendus : V-Borne, une par variable qui porte un atome nom ;
%   ex(K, Ks)           la liste nouvelle est exactement Ks (K : le mot du libellé)
%   entre(K, Min, Max)  Min ⊆ liste ⊆ Max (la spécification ne décide pas entre les deux)
%   h3(Ks)              forme H3 (v(personne)) : liste inchangée

% lignes nommées (ANALYSE_303, § 4)
cas('71H1451', en, nomme, [e_1_1-ex('DAVID', ['DAVID']), e_1_3-ex('GOLIATH', ['GOLIATH']), e_1_7-ex('SAUL', ['SAUL'])]).
cas('71H1451', fr, nomme, [e_1_1-ex('DAVID', ['DAVID']), e_1_6-ex('GOLIATH', ['GOLIATH']), e_1_8-ex('SAUL', ['SAUL'])]).
cas('73A23321', en, nomme, [e_1_6-ex('JOACHIM', ['JOACHIM'])]).
cas('71C33261', fr, nomme, [e_1_4-ex('TAMAR', ['TAMAR']), e_1_8-ex('JUDA', ['JUDA']), e_1_10-ex('TIMNA', ['TIMNA'])]).
cas('96B324', en, nomme, [e_1_1-ex('IARBAS', ['IARBAS']), e_1_4-ex('JUPITER', ['JUPITER']), e_1_8-ex('MERCURY', ['MERCURY']),
                          e_1_10-ex('AENEAS', ['AENEAS'])]).
% H1 et H3 dans la même ligne, ou H3 seul (cas choisis)
cas('73A231', en, choisi, [e_1_3-ex('ANNA', ['ANNA']), e_1_7-ex('EMERENTIA', ['EMERENTIA']), e_1_9-ex('STOL', ['STOL']),
                           personne-h3(['ANNA', 'JOACHIM'])]).
cas('71F3781', en, choisi, [e_1_3-ex('SAMSON', ['SAMSON']), e_1_5-ex('GAZA', ['GAZA']), personne-h3(['DELILAH', 'SAMSON'])]).
cas('71F3781', fr, choisi, [e_1_2-ex('GAZA', ['GAZA']), e_1_4-ex('SAMSON', ['SAMSON']), personne-h3(['DALILA', 'SAMSON'])]).
cas('71A814', fr, choisi, [e_1_1-ex('ABEL', ['ABEL'])]).
cas('71A814', en, choisi, [personne-h3(['ABEL', 'CAIN'])]).
cas('71H141', en, choisi, [personne-h3(['DAVID', 'GOLIATH']), a1_e_1_3-ex('DAVID', ['DAVID']), a1_e_1_5-ex('GOLIATH', ['GOLIATH']),
                           e_1_17-ex('ELAH', ['ELAH']), e_1_5-ex('ISRAELITES', ['ISRAELITES']), e_1_8-ex('PHILISTINES', ['PHILISTINES'])]).
cas('96D(ANNA)1', en, choisi, [e_1_3-ex('DIDO', ['DIDO']), personne-h3(['ANNA', 'ANNE'])]).
cas('11A2', en, choisi, [e_1_2-ex('DIVINE NATURE', ['DIVINE NATURE'])]).

% tirage à graine fixe (20261226)
cas('11H(JEROME)35', fr, tirage, [e_1_1-ex('JEROME', ['HIERONYMUS', 'JEROME'])]).
cas('96B12', en, tirage, [e_1_13-ex('POLYDORUS', ['POLYDORUS']), e_1_20-ex('POLYDORUS', ['POLYDORUS']), e_1_22-ex('AENEAS', ['AENEAS'])]).
cas('11H(FRANCIS OF SALES)7', fr, tirage, [e_1_1-ex('FRANCOIS DE SALES', ['FRANCIS OF SALES', 'FRANCOIS DE SALES']),
                                           e_1_7-ex('GENEVE', ['GENEVE']), e_1_9-ex('DOCTEUR', ['DOCTEUR'])]).
cas('11H(IGNATIUS)82', fr, tirage, [e_1_19-ex('IGNACE DE LOYOLA', ['IGNACE DE LOYOLA', 'IGNATIUS'])]).
cas('11H(PETER NOLASCO)35', fr, tirage, [e_1_5-ex('PIERRE NOLASQUE', ['PETER NOLASCO', 'PIERRE NOLASQUE'])]).
cas('11H(CHARLES BORROMEO)411', en, tirage, [e_1_1-ex('CHARLES BORROMEO', ['CHARLES BORROMEE', 'CHARLES BORROMEO'])]).
cas('92I212131', en, tirage, [e_1_6-entre('PELEUS', ['PELEUS'], ['PELEE', 'PELEUS']), e_1_8-ex('THETIS', ['THETIS']), e_1_12-ex('CHIRON', ['CHIRON'])]).
cas('92B312', en, tirage, [e_1_7-entre('APOLLO', ['APOLLO'], ['APOLLO', 'APOLLON', 'PHEBUS', 'PHOEBUS']),
                           personne-h3(['APOLLO', 'APOLLON', 'PHEBUS', 'PHOEBUS'])]).
cas('11H(ANDREW CORSINI)35', en, tirage, [e_1_4-ex('ANDREW CORSINI', ['ANDRE CORSINI', 'ANDREW CORSINI'])]).
cas('94L2', fr, tirage, [e_1_4-entre('HERCULE', ['HERCULE'], ['HERACLES', 'HERCULE', 'HERCULES'])]).
cas('11H(PETER NOLASCO)0', fr, tirage, [e_1_1-ex('PIERRE NOLASQUE', ['PETER NOLASCO', 'PIERRE NOLASQUE'])]).
cas('71K2821', en, tirage, [e_1_1-ex('AHAZIAH', ['AHAZIAH'])]).
cas('71L185', fr, tirage, [e_1_3-ex('JOAS', ['JOAS'])]).
cas('11H(RAYMUND)6', fr, tirage, [e_1_1-entre('RAYMOND', ['RAIMOND', 'RAYMOND', 'RAYMOND DE PEÑAFORT', 'RAYMUND'],
                                              ['DOMINICAN', 'RAIMOND', 'RAYMOND', 'RAYMOND DE PEÑAFORT', 'RAYMUND']),
                                  e_1_3-ex('PEÑAFORT', ['PEÑAFORT']), e_1_13-ex('NOTRE-DAME-DE-LA-MERCI', ['NOTRE-DAME-DE-LA-MERCI'])]).
cas('98B(CORVUS, M.V.)41', fr, tirage, [e_1_1-ex('MARCUS VALERIUS CORVUS', ['CORVINUS', 'CORVUS, M.V.', 'MARCUS VALERIUS CORVUS']),
                                        e_1_28-ex('GAULOIS', ['GAULOIS'])]).
cas('71L1312', en, tirage, [e_1_1-ex('ASA', ['ASA']), e_1_5-ex('GOD', ['GOD'])]).
cas('71L2323', fr, tirage, [e_1_24-ex('JUDA', ['JUDA']), a1_e_1_4-ex('ACHAZ', ['ACHAZ']), a1_e_1_7-ex('SYRIE', ['SYRIE']),
                            a1_e_1_9-ex('ISRAEL', ['ISRAEL'])]).
cas('98B(HARPAGUS)6', fr, tirage, [e_1_5-entre('HARPAGE', ['HARPAGE'], ['HARPAGE', 'HARPAGUS'])]).
cas('98B(CURTIUS, M.)6', fr, tirage, [e_1_5-entre('MARCUS CURTIUS', ['MARCUS CURTIUS'], ['CURTIUS, M.', 'MARCUS CURTIUS'])]).
cas('11H(LAURENCE)34', en, tirage, [e_1_4-ex('LAURENCE', ['LAURENCE', 'LAURENT', 'LAURENT DE ROME'])]).
cas('98B(AUGUSTUS)9', fr, tirage, [e_1_3-ex('AUGUSTUS', ['AUGUSTE', 'AUGUSTUS'])]).
cas('94L327', en, tirage, [e_1_2-ex('CRETAN', ['CRETAN']), e_1_7-entre('HERCULES', ['HERCULES'], ['HERACLES', 'HERCULE', 'HERCULES'])]).
cas('11H(PETER MARTYR)69', en, tirage, [e_1_9-ex('PETER MARTYR', ['PETER MARTYR', 'PETER MARTYR OF VERONA', 'PIERRE MARTYR', 'PIERRE MARTYR DE VERONE'])]).
cas('92D1523', fr, tirage, [e_1_1-entre('CUPIDON', ['CUPIDON'], ['CUPID', 'CUPIDON', 'EROS'])]).
cas('94L5121', fr, tirage, [e_1_1-entre('HERCULE', ['HERCULE'], ['HERACLES', 'HERCULE', 'HERCULES']), e_1_3-ex('ALCESTE', ['ALCESTE'])]).
cas('98B(POMPEIUS, S.)5', fr, tirage, [e_1_5-entre('SEXTUS POMPEIUS', ['SEXTUS POMPEIUS'], ['POMPEIUS, S.', 'SEXTUS POMPEIUS'])]).
cas('98B(AURELIAN)51', en, tirage, [e_1_4-entre('AURELIAN', ['AURELIAN'], ['AURELIAN', 'AURELIEN']), e_1_7-ex('ROMAN', ['ROMAN']),
                                    e_1_12-ex('ZENOBIA', ['ZENOBIA']), e_1_16-ex('PALMYRA', ['PALMYRA']), e_1_19-ex('TETRICUS', ['TETRICUS'])]).
cas('92F29', fr, tirage, [e_1_8-entre('ESCULAPE', ['ESCULAPE'], ['AESCULAPIUS', 'ASCLEPIUS', 'ESCULAPE'])]).
cas('11H(JEROME)52', fr, tirage, [e_1_8-ex('JEROME', ['HIERONYMUS', 'JEROME'])]).
cas('94L241', fr, tirage, [e_1_1-entre('HERCULE', ['HERCULE'], ['HERACLES', 'HERCULE', 'HERCULES']), e_1_16-ex('PAN', ['PAN']),
                           e_1_21-ex('OMPHALE', ['OMPHALE'])]).
cas('92H19', fr, tirage, [e_1_8-entre('NEPTUNE', ['NEPTUNE'], ['NEPTUNE', 'POSEIDON'])]).
cas('11H(MARTYRS OF MAROC)68', fr, tirage, [e_1_10-ex('STS MARTYRS', ['STS MARTYRS']), e_1_14-entre('MAROC', ['MAROC'], ['MAROC', 'MARTYRS', 'MARTYRS OF MAROC'])]).
cas('91B11279', en, tirage, [e_1_7-entre('OCEANUS', ['OCEANUS'], ['OCEAN', 'OCEANUS']), personne-h3(['OCEAN', 'OCEANUS'])]).
cas('92B1226', fr, tirage, [e_1_1-entre('JUPITER', ['JUPITER'], ['JUPITER', 'ZEUS'])]).
cas('95A(NEOPTOLEMUS)79', en, tirage, [e_1_1-entre('NEOPTOLEMUS', ['NEOPTOLEMUS'], ['NEOPTOLEME', 'NEOPTOLEMUS'])]).
cas('94M68', fr, tirage, [e_1_3-ex('THESEE', ['THESEE']), e_1_5-ex('LYCOMEDE', ['LYCOMEDE']), e_1_9-ex('SCYROS', ['SCYROS']),
                          e_1_12-entre('THESEE', ['THESEE'], ['THESEE', 'THESEUS'])]).
cas('11H(ELOI)3', en, tirage, [e_1_4-ex('ELOI', ['ELIGIUS', 'ELOI'])]).
cas('71L2745', en, tirage, [e_1_1-ex('JOSIAH', ['JOSIAH']), e_1_12-ex('JERUSALEM', ['JERUSALEM'])]).
cas('11H(DONATUS)68', fr, tirage, [e_1_1-entre('DONAT', ['DONAT', 'DONAT D\'AREZZO', 'DONATUS', 'DONATUS OF AREZZO'],
                                              ['DONAT', 'DONAT D\'AREZZO', 'DONATIEN', 'DONATUS', 'DONATUS OF AREZZO'])]).

% ===================================================================================================================
% Le contrôle (pur : une ligne d'avant, une ligne d'après)
% ===================================================================================================================

% les paires Variable-ListeDeNoms d'une formule (les doublons sont gardés)
paire_de(T, V-Ks) :- sous_terme(nom(v(V), Ks), T).
sous_terme(T, T).
sous_terme(S, T) :- compound(T), T \= v(_), T =.. [_|As], member(A, As), sous_terme(S, A).

paires(requete(_, F), Ps) :- !, findall(V-Ks, ( paire_de(F, V-Ks0), sort(Ks0, Ks) ), Ps).
paires(aucune, []).

% N implique O par pur retrait de clés (formules sans négation : une liste de noms plus courte est plus forte)
implique(requete(Id, N), requete(Id, O)) :- !, implique_(N, O).
implique(aucune, aucune) :- !.
implique_(nom(V, L1), nom(V, L0)) :- !, L1 \== [], sort(L1, S1), sort(L0, S0), ord_subset(S1, S0).
implique_(ou(Ns), ou(Os)) :- !, forall(member(N, Ns), ( member(O, Os), implique_(N, O) -> true )).
implique_(ou(Ns), O) :- !, forall(member(N, Ns), implique_(N, O)).
implique_(N, ou(Os)) :- !, member(O, Os), implique_(N, O), !.
implique_(et(Ns), et(Os)) :- !,
    forall(member(O, Os), ( member(N, Ns), implique_(N, O) -> true )),
    forall(member(N, Ns), ( member(O, Os), implique_(N, O) -> true )).
implique_(X, X).

% les raisons posées par les étapes d'ensemble de compiler_tout.pl : compiler/3, seul, ne les rend pas
raison_d_ensemble(R) :-
    functor(R, F, _),
    memberchk(F, [collision_de_soeurs, divergence_des_langues, defaut_de_ressource, defaut_de_ressource_importe,
                  negation_de_modificateur, genitif_lu_comme_identite, absolue_lue_comme_apposition, repere_temporel_perdu,
                  adversaire_mal_rattache, relation_generalisee, recuperee]).

% les notes de compilation ne rendent pas une ligne partielle (requetes_iconclass.pl, en-tête)
note(R) :- functor(R, F, _), memberchk(F, [lemme_corrige, gerondif_non_reecrit, limite_necessaire, recuperee, renforcee]).

porte_heritage(Rs) :- memberchk(personne_heritee_non_liee, Rs).

% violation(+Borne..., +Avant, +Apres, -X) : les invariants, pour toute ligne ; Ensemble = oui si Apres a passé les étapes
% d'ensemble (index complet), non si elle sort de compiler/3
violation(_, l(T, _, _, _, _), l(T2, _, _, _, _), type_change(T, T2)) :- T \== T2.
violation(_, l(_, S0, _, _, _), l(_, S1, _, _, _), suffisante_pas_un_retrait(S1)) :- \+ implique(S1, S0).
violation(_, l(_, _, N0, _, _), l(_, _, N1, _, _), necessaire_pas_un_retrait(N1)) :- \+ implique(N1, N0).
violation(_, _, l(_, S1, N1, _, _), necessaire_non_impliquee_par_la_suffisante(V, Ks)) :-
    paires(N1, PN), paires(S1, PS), member(V-Kn, PN), \+ ( member(V-Ks0, PS), ord_subset(Ks0, Kn) ),
    member(V-Ks, PS), !.
violation(_, l(_, S0, _, _, _), l(_, S1, _, _, _), h3_change(P0, P1)) :-
    paires(S0, A), paires(S1, B),
    findall(K, member(personne-K, A), P00), sort(P00, P0), findall(K, member(personne-K, B), P10), sort(P10, P1), P0 \== P1.
violation(_, l(_, _, _, _, R0), l(_, _, _, _, R1), raison_personne_heritee_non_liee(avant(A), apres(B))) :-
    ( porte_heritage(R0) -> A = presente ; A = absente ), ( porte_heritage(R1) -> B = presente ; B = absente ), A \== B.
violation(oui, l(_, _, _, St0, _), l(_, _, _, compilee, _), gagne_compilee(St0)) :- St0 \== compilee.
violation(non, l(_, _, _, St0, R0), l(_, _, _, compilee, _), gagne_compilee(St0, Bloquantes)) :-
    St0 \== compilee, exclude(raison_d_ensemble, R0, Rs1), exclude(note, Rs1, Bloquantes), Bloquantes \== [].

% le contrôle des bornes d'un cas fixe
violation_bornes(Att, l(_, S1, _, _, _), X) :-
    paires(S1, P),
    (   member(V-B, Att), \+ memberchk(V-_, P), X = variable_disparue(V, B)
    ;   member(V-Ks, P), \+ memberchk(V-_, Att), X = variable_inattendue(V, Ks)
    ;   member(V-Ks, P), memberchk(V-B, Att), bornes(B, Min, Max),
        \+ ( ord_subset(Min, Ks), ord_subset(Ks, Max) ), X = hors_bornes(V, Ks, min(Min), max(Max))
    ).
bornes(ex(_, Ks0), Ks, Ks) :- sort(Ks0, Ks).
bornes(h3(Ks0), Ks, Ks) :- sort(Ks0, Ks).
bornes(entre(_, A0, B0), A, B) :- sort(A0, A), sort(B0, B).

violations_fixes(Att, Avant, Apres, Vs) :-
    findall(X, ( violation(non, Avant, Apres, X) ; violation_bornes(Att, Apres, X) ), Vs0), sort(Vs0, Vs).

% le contrôle d'une ligne QUELCONQUE à héritage (générateur et index complet) : pour chaque liste élargie, il existe un
% nom K de la nouvelle liste, écrit dans le libellé, tel que la liste soit entre le « doit garder » et le « peut garder » de K
violation_generale(N, L, l(_, S0, _, _, _), l(_, S1, _, _, _), X) :-
    paires(S0, A), paires(S1, B),
    member(V-Vieux, A), V \== personne, Vieux = [_, _|_],
    \+ ( member(V-Neuf, B), liste_admise(N, L, Vieux, Neuf) ),
    findall(Nf, member(V-Nf, B), Neufs), X = liste_non_admise(V, avant(Vieux), apres(Neufs)).

liste_admise(N, L, Vieux, Neuf) :-
    ord_subset(Neuf, Vieux),
    libelle_normalise(N, L, Lib),
    member(K, Neuf), sub_atom(Lib, _, _, _, K),
    forall(( member(K2, Vieux), doit_garder(K, K2) ), ord_memberchk(K2, Neuf)),
    forall(( member(K2, Neuf), K2 \== K ), peut_garder(K, K2)), !.

libelle_normalise(N, L, Lib) :-
    findall(Net, libelles_lus:partie(N, L, _, _, Net, _, _), Nets), atomic_list_concat(Nets, ' ', T),
    normaliser_nom(T, Lib).

% ===================================================================================================================
% Compilation
% ===================================================================================================================

apres(N, L, l(T, Su, Ne, St, Rs)) :-
    once(requetes_iconclass:compiler(N, L, compilation(N, L, T, Su, Ne, St, Rs, _))).

ligne_avant(N, L, R) :- ( avant(N, L, R0) -> R = R0 ; throw(error(existence_error(ligne_d_avant, N-L), _)) ).

verifier_cas(N, L) :-
    cas(N, L, _, Att), !,
    ligne_avant(N, L, A), apres(N, L, B),
    violations_fixes(Att, A, B, Vs),
    (   Vs == [] -> true
    ;   format(user_error, "~n~w ~w~n", [N, L]), forall(member(V, Vs), format(user_error, "    ~q~n", [V])), fail
    ).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_HERITAGE', A), A \== '' -> atom_number(A, G) ; G = 20261226 ).
taille(T) :- ( getenv('OEDIPAMAAS_TAILLE_HERITAGE', A), A \== '' -> atom_number(A, T) ; T = 150 ).

a_heritage_h1(l(Ty, requete(_, F), _, _, _)) :- memberchk(Ty, [scene, classe]),
    once(( paire_de(F, V-Ks), V \== personne, Ks = [_, _|_] )).
a_heritage_h3(l(Ty, requete(_, F), _, _, _)) :- memberchk(Ty, [scene, classe]),
    once(( paire_de(F, personne-Ks), Ks = [_, _|_] )).

tirage(Filtre, Graine, Taille, E) :-
    findall(N-L, ( avant(N, L, R), call(Filtre, R) ), P0), sort(P0, P),
    set_random(seed(Graine)), random_permutation(P, Q),
    length(Q, Lq), Lg is min(Taille, Lq), length(E, Lg), append(E, _, Q).

% les lignes en échec d'une propriété, avec la graine ; la première est montrée en entier
sans_echec(Nom, Graine, Echecs) :-
    (   Echecs == [] -> true
    ;   length(Echecs, NE), format(user_error, "~n~w : ~d ligne(s) en échec (graine ~d)~n", [Nom, NE, Graine]),
        forall(( nth1(I, Echecs, E), I =< 5 ), format(user_error, "    ~q~n", [E])), fail
    ).

% ===================================================================================================================
% Le contrôle lui-même, sur des formules écrites ici (sans base)
% ===================================================================================================================

:- begin_tests(heritage_noms_controle).

test(implique_retrait_positif) :-
    implique(requete(a, et([nom(v(x), ['DAVID']), type(v(y), tete)])),
             requete(a, et([nom(v(x), ['DAVID', 'GOLIATH']), type(v(y), tete)]))).
test(implique_ajout_negatif, [fail]) :-
    implique(requete(a, nom(v(x), ['DAVID', 'SAUL'])), requete(a, nom(v(x), ['DAVID', 'GOLIATH']))).
test(implique_conjonction_perdue_negatif, [fail]) :-
    implique(requete(a, nom(v(x), ['DAVID'])), requete(a, et([nom(v(x), ['DAVID']), type(v(y), tete)]))).
test(implique_conjonction_ajoutee_negatif, [fail]) :-
    implique(requete(a, et([nom(v(x), ['DAVID']), nom(v(personne), ['DAVID'])])), requete(a, nom(v(x), ['DAVID']))).
test(implique_liste_vide_limite, [fail]) :- implique(requete(a, nom(v(x), [])), requete(a, nom(v(x), ['DAVID']))).
test(implique_alternatives_confondues_limite) :-
    implique(requete(a, nom(v(x), ['ABEL'])),
             requete(a, ou([nom(v(x), ['ABEL', 'CAIN']), nom(v(x), ['CAIN', 'SETH'])]))).

test(gagne_compilee_positif, [nondet]) :-
    violation(non, l(scene, aucune, aucune, partielle, [non_lie([a, b])]), l(scene, aucune, aucune, compilee, []),
              gagne_compilee(_, _)).
test(statut_des_etapes_d_ensemble_limite, [fail]) :-     % compiler/3 rend compilee ce que l'index dégrade ensuite
    violation(non, l(scene, aucune, aucune, partielle, [collision_de_soeurs(x)]), l(scene, aucune, aucune, compilee, []), _).
test(notes_de_compilation_limite, [fail]) :-             % partielle dans l'index par une étape d'ensemble, plus une note
    violation(non, l(scene, aucune, aucune, partielle, [limite_necessaire(x), divergence_des_langues]),
              l(scene, aucune, aucune, compilee, [limite_necessaire(x)]), _).
test(gagne_compilee_index_complet, [nondet]) :-
    violation(oui, l(scene, aucune, aucune, partielle, [collision_de_soeurs(x)]), l(scene, aucune, aucune, compilee, []),
              gagne_compilee(_)).
test(raison_heritee_perdue, [nondet]) :-
    violation(non, l(scene, aucune, aucune, partielle, [personne_heritee_non_liee]), l(scene, aucune, aucune, partielle, []),
              raison_personne_heritee_non_liee(_, _)).
test(raison_heritee_gagnee, [nondet]) :-
    violation(non, l(scene, aucune, aucune, partielle, []), l(scene, aucune, aucune, partielle, [personne_heritee_non_liee]),
              raison_personne_heritee_non_liee(_, _)).

:- end_tests(heritage_noms_controle).

% ===================================================================================================================
% Sur la base réelle
% ===================================================================================================================

:- begin_tests(heritage_noms_reel, [condition(base_disponible), setup(charger)]).

% les attendus des cas fixes viennent de la ressource : toute clé EXIGÉE à côté de K est déclarée avec K par une notation
% d'individu ; toute clé retirée (hors de l'intervalle) ne l'est pas, ou est une tolérance (B)
test(attendus_coherents_avec_la_ressource) :-
    findall(N-L-V-Pb,
            ( cas(N, L, _, Att), member(V-B, Att), B \= h3(_), B =.. [_, K|_], bornes(B, Min, Max),
              (   member(K2, Min), K2 \== K, \+ indiv(K, K2), Pb = exigee_non_declaree(K, K2)
              ;   ligne_avant(N, L, l(_, S0, _, _, _)), paires(S0, P), member(V-Vieux, P), member(K2, Vieux),
                  \+ ord_memberchk(K2, Max), doit_garder(K, K2), Pb = retiree_mais_declaree(K, K2)
              ;   \+ ord_memberchk(K, Min), Pb = k_absent(K)
              ) ),
            Pbs),
    ( Pbs == [] -> true ; format(user_error, "~n~q~n", [Pbs]), fail ).

% H-1, négatif : les autres individus ne sont pas ajoutés (lignes nommées)
test(david_n_est_pas_goliath_en) :- verifier_cas('71H1451', en).
test(david_n_est_pas_goliath_fr) :- verifier_cas('71H1451', fr).
test(joachim_n_est_pas_anna) :- verifier_cas('73A23321', en).
test(tamar_n_est_pas_juda_fr) :- verifier_cas('71C33261', fr).
test(enee_n_est_pas_l_italie) :- verifier_cas('96B324', en).

% H-1, positif : les variantes d'un même individu restent ajoutées
test(jerome_hieronymus_restent_et_la_ligne_reste_compilee) :-
    verifier_cas('11H(JEROME)35', fr),
    apres('11H(JEROME)35', fr, l(_, _, _, compilee, _)).
test(jerome_hieronymus_partielle) :- verifier_cas('11H(JEROME)52', fr).

% limite : K n'est pas le premier de la liste héritée ; un nom de LIEU élargi à des rois ; H1 et H3 dans la même ligne
test(limite_lieu_elargi_aux_rois) :- verifier_cas('71L2323', fr).
test(limite_h1_et_h3_dans_la_meme_ligne) :- verifier_cas('73A231', en).
test(limite_compilee_le_reste) :-
    verifier_cas('71L1312', en), apres('71L1312', en, l(_, _, _, compilee, _)).
test(limite_ligne_sans_heritage) :- verifier_cas('11A2', en), ligne_avant('11A2', en, l(_, S, N, St, _)),
    apres('11A2', en, l(_, S1, N1, St1, _)), S1 == S, N1 == N, St1 == St.

% H-3 : la forme v(personne) ne change pas
test(h3_inchange_david_et_goliath) :- verifier_cas('71H141', en).
test(h3_inchange_nom_d_un_autre_dans_le_libelle) :- verifier_cas('96D(ANNA)1', en).

% tous les cas fixes (un échec par ligne, toutes les violations écrites)
test(cas_fixe, [ forall(cas(N, L, _, _)) ]) :- verifier_cas(N, L).

% déterminisme : deux passes, dont une en ordre inverse, rendent la même compilation
test(deterministe) :-
    findall(N-L, cas(N, L, _, _), Cles), reverse(Cles, Inv),
    findall((N-L)-R, ( member(N-L, Cles), apres(N, L, R) ), A0), msort(A0, A),
    findall((N-L)-R, ( member(N-L, Inv), apres(N, L, R) ), B0), msort(B0, B),
    A =@= B.
test(deterministe_une_seule_compilation_par_ligne) :-
    forall(cas(N, L, _, _),
           ( findall(C, requetes_iconclass:compiler(N, L, C), Cs0), sort(Cs0, Cs), length(Cs, 1) )).

% la nouvelle suffisante implique l'ancienne au sens de l'inclusion du noyau (inclusion.pl) : jamais de contre-exemple.
% « indetermine » n'est pas une preuve : il est compté et écrit ; la preuve structurelle (implique/2) reste exigée.
test(inclusion_noyau_sans_contre_exemple) :-
    findall(N-L-R,
            ( cas(N, L, _, _), ligne_avant(N, L, l(_, requete(_, F0), _, _, _)), apres(N, L, l(_, requete(_, F1), _, _, _)),
              F0 \== F1,
              adaptation_04:inclusion(connaissances_essai, aucune, requete(n, F1), requete(a, F0), R) ),
            Rs),
    findall(N-L, ( member(N-L-non(_), Rs) ), Non),
    findall(x, member(_-_-oui, Rs), Oui), length(Oui, NO), length(Rs, NR),
    format(user_error, "inclusion du noyau sur les lignes changées : ~d « oui » sur ~d~n", [NO, NR]),
    ( Non == [] -> true ; format(user_error, "contre-exemples : ~q~n", [Non]), fail ).

% propriété générale, lignes à héritage H1 tirées (graine fixe ou OEDIPAMAAS_GRAINE_HERITAGE) : listes admises
test(generatif_h1_listes_admises) :-
    graine(G), taille(T), tirage(a_heritage_h1, G, T, E),
    findall(N-L-Vs,
            ( member(N-L, E), ligne_avant(N, L, A), apres(N, L, B),
              findall(X, violation_generale(N, L, A, B, X), Vs), Vs \== [] ),
            Ko),
    sans_echec(generatif_h1_listes_admises, G, Ko).

% même tirage : retrait seulement, H3, raison héritée, aucun gain de compilee
test(generatif_h1_invariants) :-
    graine(G), taille(T), tirage(a_heritage_h1, G, T, E),
    findall(N-L-Vs,
            ( member(N-L, E), ligne_avant(N, L, A), apres(N, L, B),
              findall(X, violation(non, A, B, X), Vs), Vs \== [] ),
            Ko),
    sans_echec(generatif_h1_invariants, G, Ko).

% lignes à héritage H3 tirées : suffisante, nécessaire et raison inchangées pour v(personne)
test(generatif_h3_inchange) :-
    graine(G), taille(T), tirage(a_heritage_h3, G, T, E),
    findall(N-L-Vs,
            ( member(N-L, E), ligne_avant(N, L, A), apres(N, L, B),
              findall(X, violation(non, A, B, X), Vs), Vs \== [] ),
            Ko),
    sans_echec(generatif_h3_inchange, G, Ko).

% --- Mutations : le contrôle doit refuser chacun de ces comportements ------------------------------------------------

% l'ancien comportement (l'union de tout) : la ligne d'avant elle-même
test(mutant_union_de_tout_refuse_sur_les_lignes_nommees) :-
    forall(member(N-L, ['71H1451'-en, '71H1451'-fr, '73A23321'-en, '71C33261'-fr, '96B324'-en, '71L2323'-fr, '73A231'-en]),
           ( cas(N, L, _, Att), ligne_avant(N, L, A), violations_fixes(Att, A, A, Vs), memberchk(hors_bornes(_, _, _, _), Vs) )).
test(mutant_union_de_tout_refuse_par_le_controle_general) :-
    forall(member(N-L, ['71H1451'-en, '96B324'-en, '71L1312'-en]),
           ( ligne_avant(N, L, A), once(violation_generale(N, L, A, A, _)) )).

% aucune variante gardée : nom(X, [K]) seul
test(mutant_sans_variantes_refuse) :-
    cas('11H(JEROME)35', fr, _, Att), ligne_avant('11H(JEROME)35', fr, A),
    muter_noms(e_1_1, ['JEROME'], A, B),
    violations_fixes(Att, A, B, Vs), memberchk(hors_bornes(e_1_1, _, _, _), Vs),
    once(violation_generale('11H(JEROME)35', fr, A, B, _)).
% le nom du libellé remplacé par l'autre individu
test(mutant_mauvais_individu_refuse) :-
    once(cas('71H1451', en, _, Att)), ligne_avant('71H1451', en, A),
    muter_noms(e_1_1, ['GOLIATH'], A, B),
    violations_fixes(Att, A, B, Vs), once(memberchk(hors_bornes(e_1_1, _, _, _), Vs)).
% H3 restreint aussi
test(mutant_h3_restreint_refuse) :-
    ligne_avant('71H141', en, A), muter_noms(personne, ['DAVID'], A, B),
    once(violation(non, A, B, h3_change(_, _))).
% la raison héritée retirée
test(mutant_raison_retiree_refuse) :-
    ligne_avant('71H1451', en, A), A = l(T, S, N, St, Rs), delete(Rs, personne_heritee_non_liee, Rs1),
    once(violation(non, A, l(T, S, N, St, Rs1), raison_personne_heritee_non_liee(_, _))).
% une clé ajoutée
test(mutant_cle_ajoutee_refuse) :-
    ligne_avant('71H1451', en, A), muter_noms(e_1_3, ['DAVID', 'GOLIATH'], A, B),
    once(violation(non, A, B, suffisante_pas_un_retrait(_))).

:- end_tests(heritage_noms_reel).

% remplace la liste de noms de la variable V, dans la suffisante et la nécessaire
muter_noms(V, Ks, l(T, S0, N0, St, Rs), l(T, S, N, St, Rs)) :- muter_(V, Ks, S0, S), muter_(V, Ks, N0, N).
muter_(V, Ks, nom(v(V), _), nom(v(V), Ks)) :- !.
muter_(V, Ks, T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(muter_(V, Ks), As0, As), T =.. [F|As].
muter_(_, _, T, T).

% ===================================================================================================================
% L'index complet reconstruit (OEDIPAMAAS_INDEX_APRES)
% ===================================================================================================================

lignes_par_cle(Ls, A) :- msort(Ls, S), group_pairs_by_key(S, G), list_to_assoc(G, A).

:- begin_tests(heritage_noms_index_complet, [condition(apres_disponible), setup(charger)]).

test(memes_lignes_et_invariants) :-
    chemin_avant(P0), lire_lignes(P0, L0), index_apres(P1), lire_lignes(P1, L1),
    lignes_par_cle(L0, A0), lignes_par_cle(L1, A1),
    assoc_to_keys(A0, C0), assoc_to_keys(A1, C1), C0 == C1,
    findall(K-X,
            ( member(K, C0), get_assoc(K, A0, V0), get_assoc(K, A1, V1),
              (   length(V0, Nb), length(V1, Nb) -> nth1(I, V0, R0), nth1(I, V1, R1), violation(oui, R0, R1, X)
              ;   X = nombre_de_lignes_change ) ),
            Ko),
    sans_echec(index_complet_invariants, 0, Ko).

% les lignes sans héritage H1 gardent leur suffisante et leur nécessaire ; les autres ont des listes admises
test(changements_bornes_a_l_heritage) :-
    chemin_avant(P0), lire_lignes(P0, L0), index_apres(P1), lire_lignes(P1, L1),
    lignes_par_cle(L0, A0), lignes_par_cle(L1, A1),
    findall(K-X,
            ( gen_assoc(K, A0, [R0|_]), get_assoc(K, A1, [R1|_]), K = N-L,
              (   a_heritage_h1(R0) -> violation_generale(N, L, R0, R1, X)
              ;   R0 = l(_, S0, N0, _, _), R1 = l(_, S1, N1, _, _), S0-N0 \== S1-N1, X = changee_sans_heritage_h1 ) ),
            Ko),
    sans_echec(index_complet_changements, 0, Ko).

:- end_tests(heritage_noms_index_complet).
