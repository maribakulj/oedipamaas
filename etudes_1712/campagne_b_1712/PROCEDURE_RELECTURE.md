# Campagne B : procédure de relecture humaine des désignations (préparation, 17/12/2026)

> **LA RELECTURE N'EST PAS RÉALISÉE.** Aucun relecteur n'est désigné, aucune fiche n'est remplie, aucune clôture n'est attestée. Ce document prépare la décision de la propriétaire (F-1, 17/12) : il dit ce qu'il faudrait faire, avec quelles compétences, en combien d'heures et ce que chaque résultat permettrait d'affirmer. Rien n'y est mesuré : les durées sont des hypothèses (§ 8). **Aucune exhaustivité réelle ne se déduit de la seule présence d'individus dans K ; aucune clôture par postulat n'est une attestation empirique.**

Liens : `CLES_PRIORITAIRES.md` (les 48 clés, 29 familles) ; `sources/` (données, scripts, références). Modèle de protocole : `docs/CONTRE_ANNOTATION_HUMAINE.md` (même structure : périmètre, dispositifs, journal, charge, ce qui reste à décider). Spécifications lues : `docs/REGISTRE_DECISIONS.md` (F-1, version du 17/12), `docs/SPECIFICATION_K.md` (§ 2.5, § 3, § 4), `docs/NOYAU_0_4.md` (§ 6, INV-X1, INV-X2), `oedipamaas/k/README.md` (point 4 : relation `exhaustivite_designation`).

## 0. Résumé pour décider

| question de la propriétaire | réponse de ce dossier |
|---|---|
| Quoi relire ? | 48 clés du moteur (couples langue, clé) réparties en 29 familles : 21 familles de personnes, 8 groupes dénombrés. Un lot 1 de 8 familles (20 clés), un lot 2 de 20 familles (36 clés), le lot complet de 29 (48 clés). |
| Quelles compétences ? | Deux profils, une personne polyvalente pouvant les réunir : (1) histoire de l'art et iconographie chrétienne, avec études bibliques et lecture du latin ; (2) mythologie et littérature classiques (F17 Minerve, F18 Pâris, G05 à G07). Bilingue français-anglais. Pratique des bases d'autorité. Détail : § 5. |
| Combien d'heures ? | Un relecteur seul (R1), scénario central : **38 h** (lot 1), **73 h** (lot 2), **109 h** (29 familles). Avec un second lecteur ciblé (R2) : 49 h, 91 h, 134 h. Avec deux relecteurs indépendants (R3) : 82 h, 159 h, 236 h. Fourchettes **très larges** (lot complet en R1 : 44 h à 308 h) car tous les paramètres sont des hypothèses non mesurées ; un pilote de deux familles les remplacerait. Détail : § 8. |
| Qu'obtient-on ? | Pour chaque famille close, une clôture **de l'un des trois régimes** du § 2, jamais une clôture absolue : « close relativement à ce périmètre, sous ces sources, à cette date ». |
| Qu'est-ce que cela ne donne pas ? | Ni l'exhaustivité du K entier (les 48 clés touchent 8,3 % des notations qui demandent un nom ; 322 clés pour 50 %, 3 153 pour 100 %), ni la justesse du moteur, ni la fiabilité d'une donnée d'entraînement. |

## 1. Objet et périmètre

**Ce qui est relu.** Pour chaque famille de `CLES_PRIORITAIRES.md` : l'ensemble des **individus** que désignent, dans un **périmètre déclaré**, les clés (L, Cle) de la famille ; leurs alias (avec certitude ou incertitude) ; leurs distinctions avec les autres individus de même nom ; et la clôture de chaque désignation selon l'un des régimes du § 2.

**Ce qui n'est pas relu.**
- Les lieux, objets, techniques (ANVERS, BIBLE, FRESCO…) : écartés (`CLES_PRIORITAIRES.md`, § 4.1), à valider.
- Le moteur, ses sorties, les bancs de qualification, les références scellées : **le relecteur n'y a pas accès** (§ 7.3).
- Les clés hors de ce lot : elles restent sans source de clôture (F-1 (a), postulat affiché).
- La compilation Iconclass (clés parasites, appariements manqués, notations 11HH non compilées) : constats remontés à l'orchestrateur, non traités ici.

**Le périmètre d'une clôture est un objet de la fiche, pas un détail.** « Tous les individus nommés Jean » n'a aucune source qui le clôt : les Jean du monde ne forment pas un ensemble fermé. Ce qu'une source ou un relecteur peut clore est « tous les individus nommés Jean **dans** » un corpus nommé et daté : le canon biblique (la Nova Vulgata, R31), un martyrologe, un lexique d'iconographie des saints (R33), une liste de mythographe. Une clôture est donc toujours **relative à un périmètre** P = (corpus, édition, date, types d'individus, langues). Le fait que le K nommé déclare un domaine (`perimetre(iconographie_fr)`) n'est pas ce périmètre : voir § 9, point 1.

## 2. Trois régimes de clôture, et ce qui n'est pas une clôture

| régime | ce que la fiche affirme | preuve exigée | fondement dans K (décrit par `SPECIFICATION_K.md`, § 2.5 et § 3 ; `NOYAU_0_4.md`, § 6) | ce qu'on ne peut pas en dire |
|---|---|---|---|---|
| **S. Clôture attestée par source** | Une source nommée **énonce elle-même** que l'ensemble des individus est tel (liste fermée de la source : « les sept dormants », « les neuf Muses ») | citation du passage, édition, date, URL ou cote ; vérification de la transcription par le relecteur (qui **n'atteste pas** l'exhaustivité) ; critères E1 à E3 et E6 à E8 du § 3 | relation `exhaustivite_designation [L, Cle, Individus]` d'origine `ressource_externe`, jugée comme toute relation, source de type `ressource(…)` ; jamais importée automatiquement d'une ressource | que la liste soit celle d'une autre source (les trois listes de R05 diffèrent) ; qu'un individu hors source n'existe pas |
| **R. Clôture attestée par relecteur** | Un relecteur **nommé** a construit la liste par la méthode du § 3 (au moins trois sources indépendantes, saturation, rappel) et **en répond**, pour un périmètre P | fiche complète, critères E1 à E8 ; signature (§ 7) | même relation, jugement de source `personne(…)` ; INV-X1 : chaque individu de la liste est lui-même attesté | que la liste soit complète au sens absolu ; que le relecteur ait lu tout ce qui existe ; elle vaut ce que valent sa méthode et ses sources |
| **P. Clôture postulée** | Un postulat de référence déclare la liste complète pour une raison de modélisation | énoncé, justification, version de la sémantique, cas, **au moins un contre-exemple** testé (`SPECIFICATION_K.md`, § 2.5) | origine `postulat_reference`, fait certain affiché dans `qualification.postulats` (F-1 (a)) ; pas `attestee` | **elle n'est jamais une attestation empirique** et ne suffit jamais, seule, à qualifier une donnée d'entraînement comme fiable (F-1, réserves) |
| **O. Non close** | rien : la désignation reste `designation_supposee` | — | état actuel de tous les K livrés | — |

**Variante : clôture par comptage (C).** Une source donne l'effectif sans les noms (G03, les sept frères Maccabées, R19). Elle atteste un cardinal, non une liste d'individus nommés ; elle ne satisfait pas INV-X2 (la liste déclarée doit égaler les individus de K) tant que les sept individus ne sont pas modélisés. À traiter comme R ou P selon la décision de modélisation (§ 9, point 3).

**Ce qui n'est jamais une clôture, quel que soit l'habillage :**
1. la présence des individus dans K, dans Iconclass ou dans une base d'autorité (F-1, 17/12) ;
2. le silence d'une recherche (aucun résultat) sans méthode de saturation ;
3. un accord avec le banc de développement : le banc a été écrit pour tester le moteur, non pour borner les individus ;
4. une clôture de l'une des langues transportée sur l'autre : chaque langue a ses clés (`exhaustif(designe(L, Cle))` est par langue) ; l'alias entre langues est une autre relation.

**Une clôture S ou R n'abolit pas le saut de périmètre.** Même attestée, elle est vraie pour P. Pour que le moteur la traite comme `exhaustif(designe(L, Cle))` (qui ne porte aucun périmètre), il faut aussi poser, pour le domaine du K, un **postulat de périmètre** : « les individus hors de P ne sont pas pertinents pour ce domaine ». Ce postulat est affiché et reste P. C'est une décision conceptuelle remontée à l'orchestrateur (§ 9, point 1) ; la procédure ci-dessous produit les fiches quelle que soit cette décision.

## 3. Critères d'exhaustivité (ce qui permet de dire qu'une liste est close pour une clé, sous quelle source)

Une famille est dite **close** sous un régime seulement si les critères exigés pour ce régime sont tous remplis **et écrits sur la fiche**, chacun avec sa preuve. Un critère non rempli est écrit « non rempli » et la famille reste O.

| id | critère | preuve sur la fiche | S | R | P |
|---|---|---|---|---|---|
| E1 | **Périmètre déclaré** : corpus, édition, date, types d'individus (personnes, figures, lieux, groupes), langues | tuple P, en tête de fiche | exigé | exigé | exigé (énoncé) |
| E2 | **Sources nommées** : auteur, titre, édition, année, lieu, URL ou cote, licence, date de consultation ; état de vérification | tableau de sources, une ligne par source | exigé (≥ 1) | exigé (≥ 3 indépendantes) | non |
| E3 | **Règle d'énumération reproductible** : la requête, la recherche en texte, le sommaire parcouru, avec le nombre de résultats | requêtes consignées, extrait conservé (si la licence le permet) | exigé | exigé | non |
| E4 | **Saturation** : deux sources supplémentaires consécutives, indépendantes des précédentes, n'ajoutent aucun individu ; « indépendantes » = pas de dépendance de copie documentée | colonnes « nouveaux individus » par source | non | exigé | non |
| E5 | **Alias et distinctions** : pour chaque individu, ses noms par langue (certains, incertains), les clés du moteur qu'ils produisent ; pour chaque couple d'individus de même clé, l'élément qui les distingue, avec sa source | tableaux alias et distinctions | exigé | exigé | exigé (par les cas) |
| E6 | **Identification des individus** : chacun a un identifiant interne stable et au moins un identifiant externe relevé dans la base elle-même (notation Iconclass, enregistrement d'autorité) ; aucun identifiant n'est donné de mémoire | colonne identifiants avec URL | exigé | exigé | non |
| E7 | **Contrôle de rappel** : un tirage seedé de n individus dans une source **non utilisée** pour construire la liste (§ 3.1) ; tout manquant ouvre une version suivante | tirage, résultat, graine | facultatif | exigé | non |
| E8 | **Signature et version** : code relecteur, date, version de la fiche, empreinte ; seconde lecture selon le dispositif | bloc de traçabilité | exigé | exigé | non |
| E9 | **Contre-exemple** (postulat seulement) : un cas où le postulat ne doit pas s'appliquer, testé | cas et test | non | non | exigé |

### 3.1 Le contrôle de rappel (E7), et ce qu'il vaut

On tire au sort n individus portant la clé dans une source tierce (une base d'autorité, un autre dictionnaire) ; on vérifie qu'ils figurent sur la liste de la fiche (ou qu'ils sont écartés avec raison : hors périmètre). Un échantillon de n individus **tous présents** borne, au niveau de confiance 95 % (Clopper-Pearson, zéro manquant), la part d'individus **de cette source** absents de la liste à : n = 10 : 25,9 % ; n = 20 : 13,9 % ; n = 30 : 9,5 % ; n = 50 : 5,8 % (formule 1 − 0,05^(1/n), calculée le 17/12). Ces chiffres bornent le rappel **par rapport à la source tierce**, non l'exhaustivité du monde ; ils ne transforment jamais R en « complète ». Pour une famille à moins de n individus, le contrôle est total.

### 3.2 Critères propres aux groupes dénombrés

Pour G01 à G08 : la liste S est celle **d'une source**. Si les sources donnent des listes différentes (G01 : trois listes, R05 ; G02 : variantes régionales, R24 ; G05 : Platon, Diogène Laërce, Plutarque, R25), la fiche garde **chaque liste séparément**, avec sa source, et ne les fusionne pas. La clôture est alors « close pour la liste de la source X » ; le choix de la liste que K retient est une décision (§ 9, point 4). L'identité d'un nom d'une liste à l'autre (Maximianus et Maximillian ?) est un alias **incertain** à déclarer comme tel.

## 4. Fiche de relecture

Une fiche par **famille** ; un fichier par fiche, nommé `<famille>_v<n>.md`, sous un dossier créé pour la campagne (§ 7). Champs :

**A. Identification.** Famille ; clés (L, Cle) couvertes ; version de la fiche ; code du relecteur (H1, H2…) ; date de début, date de fin ; durée consignée (minutes, par phase) ; version de la procédure et empreinte de ce document.

**B. Périmètre (E1).** Tuple P en une ligne ; raisons du choix ; ce qui est hors périmètre et pourquoi.

**C. Sources consultées (E2, E3).** Une ligne par source : identifiant, référence complète, URL, licence, date de consultation, état (ouverte et lue / index seulement / non ouverte), requête ou parcours, nombre de résultats, individus **nouveaux** apportés, extrait (droit de conservation).

**D. Individus.** Une ligne par individu :

| champ | contenu |
|---|---|
| id interne | `famille-nn` (stable : une correction ne le change pas) |
| nom principal | forme d'usage, langue |
| noms par langue | fr, en, latin, autres ; chacun avec statut **certain** ou **incertain** et sa source |
| clés du moteur produites | liste (L, Cle), calculée par `normaliser_nom` (script fourni, § 7.2) ; une clé produite par un nom incertain est marquée |
| nature | personne, figure sacrée, divinité, groupe, lieu, autre |
| éléments de distinction | dates, fonction, rôle narratif, attribut iconographique, source |
| identifiants externes | notation(s) Iconclass (avec libellé lu), identifiant d'autorité **relevé dans la base** (URL) ; jamais de mémoire |
| source(s) du fait | renvoi à la ligne du tableau C |
| incertitude | libre, mais jamais vide : « aucune » doit être justifiée |

**E. Alias et distinctions (E5).** Tableau des alias entre individus ou entre formes (certain, incertain) ; tableau des distinctions (couple d'individus, élément, source, certain ou incertain). Une paire d'individus ne peut pas être à la fois alias certain et distincte certaine (INV-K5).

**F. Critères E1 à E9.** Une ligne par critère : rempli / non rempli / sans objet, avec la preuve.

**G. Décision de clôture, par clé (L, Cle).** Régime : S, R, P, C ou O ; périmètre ; énoncé en une phrase ; **ce que la clôture n'affirme pas** (obligatoire) ; raisons d'un O ; points à soumettre à l'orchestrateur.

**H. Remarques.** Doutes sur la consigne, sur la source, sur la compilation Iconclass (clés parasites, appariements manqués) : consignés, **jamais corrigés d'office**.

**I. Traçabilité et signature.** Voir § 7.

**Exemple d'amorce, sans valeur d'attestation** (G01, d'après R05 seulement ; montre la granularité) :

| champ | valeur |
|---|---|
| famille | G01, Sept Dormants d'Éphèse ; clé en:SEVEN SLEEPERS |
| périmètre (E1) | listes de noms de R05 ; aucun autre corpus consulté |
| sources (E2) | R05 lue ; R32 index seulement |
| individus | liste du Martyrologe romain (R05) : Maximianus, Malchus, Martinianus, Dionysius, Joannes, Serapion, Constantinus ; liste de Syméon Métaphraste : 7 noms ; liste de Grégoire de Tours : 7 noms (R05) |
| alias | Maximianus (Martyrologe) et Maximillian (Syméon) : **incertain** ; non tranché |
| E4, E7 | non remplis |
| décision | O (aucune clôture) ; S possible **pour la liste du Martyrologe** si le passage du Martyrologe est ouvert (non fait) |

## 5. Compétences requises

| profil | pour quoi | niveau |
|---|---|---|
| **P1. Histoire de l'art et iconographie chrétienne** | familles F01 à F16, F19 à F21, G01 à G04, G08 : identifier des personnages, connaître les attributs, lire le vocabulaire d'Iconclass (`11H(…)`, `11HH(…)`), distinguer des saints homonymes | formation universitaire ou pratique professionnelle (conservation, catalogage, documentation iconographique) |
| **P1 bis. Études bibliques et hagiographie** | canon et variantes des noms (Vulgate, traductions françaises et anglaises), martyrologes, légendier ; lecture du **latin** (Nova Vulgata, Martyrologe, Légende dorée) | lecture courante du latin ecclésiastique |
| **P2. Mythologie et littérature classiques** | F17, F18 (Pâris), G05 à G07 : sources antiques, variantes de listes (Sept Sages, Muses), graphies | lecture du grec ou de traductions annotées |
| **P3. Documentation** | bases d'autorité (Iconclass, ULAN, VIAF, Wikidata, notices de bibliothèque), citation exacte, licences | pratique courante |
| **P4. Rigueur de traçabilité** | écrire « non trouvé » sans combler, versionner, ne jamais corriger d'après les sorties du moteur | indispensable |
| **Langues** | français et anglais (clés fr et en) ; lecture de l'italien et de l'allemand utile (libellés d'Iconclass, Lexikon der christlichen Ikonographie R33) | |

Un relecteur couvrant P1, P1 bis, P3 et P4 peut traiter les 24 familles bibliques, hagiographiques et de groupes sacrés ; un second profil P2 ou un relecteur polyvalent traite les cinq familles classiques. Aucun profil n'est désigné ni proposé nominativement ici.

## 6. Déroulement

1. **Préparation (par script, sans relecteur).** Une fiche vide par famille, pré-remplie de ses clés, de ses notations ancres, des candidats **tirés d'Iconclass** (libellés lus), des mesures de `CLES_PRIORITAIRES.md` **sans** les sorties du moteur (le relecteur ne les reçoit pas, § 7.3).
2. **Prise en main** (consignée, mesurée) : lecture de ce document, de la consigne gelée de la campagne, prise en main de la base Iconclass fournie.
3. **Pilote** sur deux familles **prises hors du lot 1** : une de personnes, une de groupe (par exemple F20 Isaac et G07 Dioscures, simples ; elles reviennent ensuite dans le lot 2, refaites sur une version neuve). Il sert à mesurer les durées (§ 8) et à repérer les défauts de la fiche. Ses fiches ne sont pas gardées pour la clôture. La fiche et les critères ne sont **pas** corrigés d'après les erreurs trouvées : on les revoit sur d'autres familles (règle de `CONTRE_ANNOTATION_HUMAINE.md`, § 3.5).
4. **Relecture par lots** : lot 1 (8 familles les mieux classées : F01, F02, F03, F18, F04, F05, F06, F07), puis lot 2 (12 familles de plus), puis le reste. Séances de 90 minutes au plus, heures de début et de fin consignées.
5. **Seconde lecture** selon le dispositif (§ 8.2).
6. **Décision de clôture** par famille, **signée** : régime S, R, P, C ou O.
7. **Contrôle de couverture du banc, après la signature** : un script (hors du dossier du relecteur) compare la liste signée aux noms lus par le moteur dans le banc de développement, et publie les manques (un nom du banc sans individu dans la fiche). Le résultat, y compris défavorable, est gardé ; il ne modifie pas la fiche signée (une correction est une nouvelle version).
8. **Export vers K** (hors procédure humaine, par script) : individus (`individu(Id, Source, Noms)`), alias, distinctions, `exhaustivite_designation [L, Cle, Liste]` avec son jugement ; contrôle INV-X1 et INV-X2 par le valideur de K. Langage : Prolog par défaut, la transformation de connaissances étant un composant du moteur (docs/ARCHITECTURE_LANGAGES.md, § 5) ; non écrit ici.

## 7. Traçabilité

### 7.1 Dossier et journal

- Un dossier de campagne neuf sous `/home/user/donnees/`, séparé des sorties du moteur et des bancs ; un fichier par version de fiche ; **aucune fiche n'est jamais modifiée sur place** : une correction est une nouvelle version (`_v2`), l'ancienne reste.
- Un **journal en ajout seul** (jamais réécrit), avec une chaîne d'empreintes comme l'historique des jugements de K (`ajout(Numero, EmpreinteEtatPrecedent, Ajouts, Empreinte)`, `oedipamaas/k/format_k.pl`) : date, code du relecteur, famille, version, durée, action (ouverture, signature, seconde lecture, désaccord, retrait), empreinte SHA-256 de la fiche.
- Les extraits de sources ne sont conservés que si leur **licence** le permet (R30 : droits réservés ; R01 : CC0 ; Wikidata : CC0, R04) ; sinon on garde la référence, l'URL, le passage cité en une ligne et l'empreinte de ce qui a été lu.
- Les identifiants externes sont relevés **dans la base** consultée, avec URL et date ; un identifiant « de mémoire » rend la ligne invalide (un identifiant ULAN essayé au hasard s'est révélé être celui d'un autre artiste le 17/12).

### 7.2 Outils fournis

Les scripts de `sources/outils/` : pré-remplissage des notations et libellés (`libelles_iconclass.py`, `candidats_iconclass.py`) ; calcul des clés du moteur à partir d'un nom (`normaliser_nom` de `frequences_banc.py`, même table d'accents que le moteur). Aucun script ne remplit une fiche à la place du relecteur.

### 7.3 Aveugle et séparation

- Le relecteur ne voit **ni le moteur, ni ses sorties, ni les textes du banc, ni les statuts** : il construit la liste d'après les sources. Sinon la liste se règle sur ce que le moteur lit, et la clôture perd son sens (règle : on ne modifie ni l'oracle, ni les références, ni les critères d'acceptation d'après les sorties du moteur).
- Les cas du banc que ce dossier cite (`sources/donnees/exemples_banc.tsv`) n'entrent pas dans les fiches.
- Aucune référence scellée, aucun jeu indépendant, aucun script de qualification n'est ouvert, ni ne doit l'être, dans toute la campagne.

### 7.4 Identité du relecteur

F-1 demande un relecteur « nommé ». `CONTRE_ANNOTATION_HUMAINE.md` utilise des codes sans nom. Le K lit `personne(N)` ; si N est un code, l'attestation « nommée » repose sur une table code-personne gardée **hors du K et hors du dépôt**. Choix à la propriétaire (§ 9, point 6).

### 7.5 Conservation des désaccords

Si deux lectures divergent (R2, R3), les **deux lectures sont gardées** ; la référence est la lecture première du troisième lecteur à l'aveugle, ou « non tranché » (jamais attribuée d'office). On ne réécrit pas une fiche d'après un désaccord : on ouvre une version.

## 8. Estimation de charge

### 8.1 Hypothèses (explicites ; aucune n'est mesurée)

Fichier : `sources/entrees_manuelles/hypotheses_charge.tsv` ; calcul : `sources/outils/charge.py` ; résultat : `sources/donnees/charge.tsv`. Scénarios bas, central, haut : **les trois bornes sont prises ensemble** (le scénario bas est optimiste partout, le haut pessimiste partout), ce qui élargit la fourchette au-delà du réel.

| paramètre | bas | **central** | haut | unité |
|---|---|---|---|---|
| ouverture d'une famille (lire les notations ancres, la fiche) | 10 | **20** | 40 | min |
| par source consultée | 10 | **15** | 30 | min |
| par individu candidat, famille de personnes | 6 | **12** | 25 | min |
| par individu candidat, groupe | 4 | **8** | 15 | min |
| par clé (L, Cle) : alias et ambiguïtés | 8 | **15** | 25 | min |
| décision de clôture et relecture de la fiche, par famille | 10 | **20** | 40 | min |
| majoration (pauses, navigation, interruptions) | 10 % | **20 %** | 30 % | |
| coût fixe par relecteur (prise en main et pilote) | 5 | **8** | 14 | h |
| part des familles relues par un second lecteur (R2) | 25 % | **33 %** | 50 % | |
| coût de relecture d'une fiche par rapport à sa construction | 0,4 | **0,6** | 0,8 | |
| discussion d'un désaccord (R3), par famille et par personne | 10 | **15** | 30 | min |
| coût fixe du second lecteur | 3 | **5** | 9 | h |

Nombres de sources et de candidats par famille : `sources/entrees_manuelles/familles.tsv` (bas, central, haut ; `n_min_verifie` = minimum **établi dans ce dossier**, sinon « à établir »). Total des candidats, scénario central : **174** (21 familles de personnes : 89 ; 8 groupes : 85 membres, noms et variantes de listes), bas 104 et haut 264 ; un minimum de **104** est établi **au niveau d'un titre d'article, d'un libellé Iconclass ou d'une liste lue**, donc non relu (colonne `n_min_verifie`). Ces effectifs sont des estimations du rédacteur.

### 8.2 Dispositifs (même logique que `CONTRE_ANNOTATION_HUMAINE.md`, § 3.2)

| dispositif | principe |
|---|---|
| **R1, un relecteur** | H1 construit toutes les fiches ; sa lecture est la référence ; aucune mesure de sa fiabilité. À réserver à un premier passage. |
| **R2, un relecteur et un second lecteur ciblé** | H1 construit ; H2, à l'aveugle de H1, vérifie un tiers des familles (tirage seedé) et **toutes** les familles où H1 déclare un régime R. Le modèle de charge ne compte que le tiers (33 %) : si toutes les familles R sont relues, le coût de R2 se rapproche de celui de R3 pour ces familles. |
| **R3, deux relecteurs indépendants** | H1 et H2 construisent chacun toutes les fiches ; leurs désaccords sont discutés ; les deux lectures sont gardées. |

### 8.3 Heures (scénario central ; entre parenthèses, bas à haut)

| lot | familles | clés | candidats (central) | construction | **R1** | **R2** | **R3** |
|---|---|---|---|---|---|---|---|
| lot 1 | 8 | 20 | 45 | 30,4 h | **38,4 h** (16,6 à 110,1) | **49,4 h** (20,7 à 157,5) | **81,6 h** (36,0 à 230,6) |
| lot 2 (lot 1 compris) | 20 | 36 | 86 | 65,4 h | **73,4 h** (30,3 à 213,8) | **91,4 h** (35,9 à 302,7) | **158,9 h** (68,0 à 453,5) |
| complet | 29 | 48 | 174 | 101,1 h | **109,1 h** (44,3 à 308,4) | **134,1 h** (51,2 à 435,2) | **235,5 h** (99,2 à 654,6) |

(« construction » = heures de relecture sans coûts fixes ; R1 = construction + coût fixe.) Les heures sont des **heures de relecteur** ; on ne les convertit ni en jours calendaires ni en coût.

**Ordre de grandeur pour étendre** (illustratif, **hypothèse de coût constant par clé, probablement fausse dans les deux sens** : les clés obscures coûtent plus, les clés triviales moins) : 101 h pour 48 clés donnent environ 2,1 h par clé, soit ≈ 680 h pour les 322 clés du recouvrement à 50 % des notations à nom, et ≈ 6 600 h pour 3 153 clés à 100 %. La clôture complète du K par un relecteur humain n'est pas une option réaliste ; c'est la raison de retenir une liste prioritaire, et de garder le postulat (F-1 (a)) pour le reste.

### 8.4 Ce que ces chiffres ne disent pas

Le temps réel dépendra du relecteur, des sources disponibles, de l'accès aux ouvrages sous droits (R33, R34), et du pilote. Les durées de lecture de ressources très volumineuses (Bibliotheca Sanctorum) ne sont pas modélisées. Une fois le pilote fait, on **remplace les hypothèses par les durées mesurées** et on réécrit le tableau sans effacer celui-ci.

## 9. Ce qui reste à décider (par la propriétaire ou l'orchestrateur)

**À l'orchestrateur (décision conceptuelle) :**
1. **Périmètre d'une clôture.** `exhaustif(designe(L, Cle))` n'a pas de périmètre ; une clôture attestée l'est pour un périmètre P. Faut-il un postulat de périmètre déclaré pour le domaine du K (donc une part postulée dans toute clôture), ou un périmètre porté par la relation ? Sans réponse, les fiches S et R sont écrites avec P et ne sont pas exportées.
2. **Clés parasites dans les listes de noms compilées** (11H(JOSEPH) contient CHRIST ; 11H(JOACHIM) contient MARY ; 11H(DENIS) contient PARIS ; 25 noms alternatifs pour les Quatorze auxiliaires) et **appariements manqués** (JEAN-BAPTISTE, MARIE-MADELEINE, ANGEL RAPHAEL) : mesure faite, correction hors campagne B.
3. **Individus anonymes** (G03, sept Maccabées) : K peut-il porter des individus sans nom ?
4. **Groupes dénombrés** : un groupe est-il un individu, une classe ou un ensemble d'individus ? Quelle liste retenir quand les sources divergent (G01, G02, G05) ?
5. **Notations 11HH non compilées** (saintes) : tant que la compilation les ignore, la relecture des clés de saintes (F12, F16, F21) n'a pas d'effet sur le codage ; ordre des priorités à revoir.

**À la propriétaire :**
6. **Qui relit.** Un relecteur désigné, avec ou sans nom, et si « nommé » veut dire nommé dans le K ou seulement dans une table gardée à part (§ 7.4). Un second profil (P2) pour cinq familles classiques ?
7. **Dispositif** R1, R2 ou R3, et **lot** (8, 20 ou 29 familles).
8. **Lieux et objets** : inclus ou exclus (`CLES_PRIORITAIRES.md`, § 4.1).
9. **Accès aux ouvrages sous droits** (R33, R34) et conservation des extraits.
10. **Sens de « clé »** (clés du moteur, retenues ici, ou clés `(+…)` d'Iconclass : `CLES_PRIORITAIRES.md`, § 1).
11. **Rémunération et statut** du relecteur : hors de ce dossier.

## 10. Limites et doutes

- Aucune durée ni aucun effectif d'individus n'est mesuré ; seuls sont **établis** : les clés, leurs fréquences dans le banc et leur surface Iconclass (scripts rejouables), les libellés Iconclass, les listes de R05, R14, R16, R21, R24, R25.
- Beaucoup de références ne sont vérifiées qu'au niveau du titre d'article ou de l'index (`sources/references_verifiees.tsv`, colonne `statut`) ; R29, R31, R32, R33, R34, R35, R36 sont partielles ou non vérifiées. Les faits « de connaissance générale du rédacteur » sont marqués comme tels dans `CLES_PRIORITAIRES.md` et sont à vérifier.
- Le banc est un banc de test écrit par des agents ; la fréquence n'y est pas celle d'un catalogue réel. Si le moteur doit servir sur des descriptions réelles, la liste prioritaire doit être recalculée sur un échantillon de ces descriptions (le script est prêt).
- La base de requêtes compilées date du 15/12 et est périmée par rapport à `main`.
- Rien ici ne décide pour la propriétaire.
