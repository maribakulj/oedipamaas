# Les principes d'interprétation linguistique (spécification 1.0, 24/12)

**Pour qui.** La propriétaire, et les fils qui lisent les libellés et les textes. **Statut.** Spécification de
référence pour la lecture (libellés et textes). Elle ne modifie ni le noyau (`satisfaction.pl`, `verificateur.pl`,
`mondes.pl`, `inclusion.pl`) ni le langage des requêtes, sauf là où elle le dit (§ 7, P3). Elle répond à la priorité 1
de la propriétaire du 24/12 (§ 1, 4 et 9 de son message) : formaliser des principes généraux, représenter plusieurs
interprétations sans trancher trop tôt, et attribuer les rôles par un mécanisme commun aux constructions active,
passive, participiale, nominalisée et elliptique.

**Ce qu'elle reprend sans le refaire.** Les points d'ambiguïté, les contraintes et la supervaluation de
`docs/INTERPRETATIONS_ADMISSIBLES.md` (§ 3) ; les types disjoints de `docs/FONDEMENTS.md` (§ 2) ; la canonisation de
`docs/FONDEMENTS_SEMANTIQUES.md` (§ 3) ; l'état de l'art de `docs/ETAT_DE_L_ART_SEMANTIQUE.md` (§ 3, MRS et
sous-spécification). Elle en fait une représentation unique et des règles applicables.

**Ce qu'elle remplace.** Les corrections au cas par cas qui décident du sens d'une construction par une liste de mots
pleins ou un seuil réglé. Elles restent en place tant que le principe qui les remplace n'est pas mesuré ; un détecteur
de perte (C1 à C24) peut rester comme filet de sécurité, mais le sens ne se décide plus chez lui.

## 1. Quatre couches, et la règle de frontière

| Couche | Contient | Ne contient jamais |
| --- | --- | --- |
| **Noyau logique** | projection, quatre valeurs, preuves, vérificateur, inclusion des requêtes | une langue, un vocabulaire |
| **Moteur linguistique** | la grammaire générale du français et de l'anglais : classes fermées (déterminants, prépositions, auxiliaires, négation, modalité), table de diathèse (§ 4), lectures factorisées et contraintes (§ 2, § 3) | un mot plein, un nom propre, un code d'Iconclass |
| **Ressources lexicales** | des faits sur des mots, chacun avec sa provenance : sens et sortes (WordNet, WOLF), cadres verbaux et restrictions de sélection, formes irrégulières, expressions figées, abréviations et titres, noms propres et leurs variantes | une règle sur une construction |
| **Adaptateur de vocabulaire** | la manière d'écrire d'un vocabulaire (Iconclass, demain Garnier ou AAT) : types de libellés, « ~ », « - », gabarits, parenthèses, « (other) », exclusions, sens de la hiérarchie par branche, conventions de coordination mesurées | ce que les images montrent |

**La règle de frontière, en cinq questions**, posée à toute règle avant de l'écrire :

1. Nomme-t-elle un mot plein ? Alors c'est un fait de ressource, pas une règle du moteur.
2. Dit-elle comment une langue construit un sens (voix, coordination, portée, accord) ? Moteur.
3. Dit-elle comment un vocabulaire écrit ses libellés ? Adaptateur.
4. Dépend-elle d'un seuil réglé sur des exemples ? Elle est refusée, ou réécrite comme une contrainte attestée.
5. Changerait-elle si l'on passait d'Iconclass à AAT ? Si oui, elle n'a pas sa place dans le moteur.

Une liste de mots grammaticaux (une classe fermée) relève du moteur : elle est finie par nature. Une liste de mots
pleins (noms « appositifs », parties du corps, noms non agentifs) relève d'une ressource, et elle n'est admise que si
une ressource existante ne la donne pas déjà (WordNet range déjà les parties du corps sous `noun.body`).

## 2. La représentation des lectures concurrentes

Une lecture n'est pas un graphe unique. C'est un ensemble de faits **contextualisés**, à la manière des structures
factorisées de Maxwell et Kaplan (1991), que le fil de la lecture des libellés a adoptée le 24/12. Module : `lectures`
(`oedipamaas/socle/lectures.pl`), général, sans rien d'Iconclass.

- **Site.** `site(Partie, Phrase, Rang)` : le mot qui porte l'ambiguïté, avec le même identifiant stable que celui
  transmis à l'étape du sens des mots.
- **Choix.** `choix(Site, Dimension, Valeurs)`. Les dimensions : `structure` (rattachement), `coordination` (portée,
  distribution, fonction du coordinateur), `portee` (négation, modalité, quantificateur), `voix`, `argument`
  (quel argument profond un dépendant réalise), `relation` (sens d'une préposition ou d'une construction),
  `antecedent`, `designe` (quel individu un nom désigne), `sens`. Le domaine contient `bot` quand la ressource ne
  déclare pas son inventaire complet : sous `bot`, aucun lien et aucune exclusion.
- **Fait contextualisé.** `fait_en(Contexte, Fait)`. `Contexte` est une liste triée de `Site=Valeur` ; `[]` veut dire
  « dans toutes les lectures ». Un même mot donne la même variable dans tous les contextes.
- **Exclusion.** `exclu(Contexte, justif(Principe, Source, Provenance))`. `Principe` nomme la contrainte (§ 3) ;
  `Source` la ressource (`wordnet(lexfile)`, `wordnet(cadres)`, `verbnet`, `arbre(Notation)`, `autre_langue(L)`,
  `texte`) ; `Provenance` l'entrée exacte. Une exclusion est une prémisse inspectable, comme une assertion.
- **Lecture admissible.** Une affectation d'une valeur à chaque site, qui ne contient aucun contexte exclu.
  `lectures_admissibles(+Faits, -Affectations)` et `faits_de_la_lecture(+Faits, +Affectation, -Liste)` ne servent
  qu'au diagnostic et aux tests : en production, on ne développe pas les lectures (elles peuvent être des milliards).

**Trois invariants.**

- **Aucune contrainte relâchée en silence.** Si les exclusions vident le domaine d'un site, le résultat est
  `aucune_lecture_admissible(Site)`, jamais un retour à la lecture d'avant.
- **Une exclusion ne vient que d'une contrainte dure (§ 3).** Une préférence (fréquence, proximité, rang d'un sens,
  score de Lesk) ordonne les lectures, mais n'en retire aucune et ne rend aucune conclusion certaine.
- **Déterminisme.** Les faits et les exclusions ne dépendent ni de l'ordre de lecture ni d'une variable
  d'environnement. Les interrupteurs actuels du lecteur (`OEDIPAMAAS_SURETE`, `OEDIPAMAAS_REFONTE`…) n'entrent pas dans
  cette représentation : une expérience passe par une option déclarée, pas par l'environnement.

## 3. L'élimination des lectures

### 3.1 Les contraintes dures

Ce sont celles de `docs/INTERPRETATIONS_ADMISSIBLES.md`, § 3.3, avec trois sortes propres aux définitions.

| Principe | Ce qu'il exclut | Source |
| --- | --- | --- |
| `categorie` | un sens d'une autre catégorie que l'analyse | analyse, WordNet |
| `accord` | un antécédent d'un autre genre ou d'un autre nombre (« his » exclut une femme, « their » un singulier) | grammaire |
| `cadre` | une voix ou une projection d'arguments que le verbe n'admet pas (§ 4.3) | cadres verbaux |
| `selection` | une combinaison (argument, sens) dont l'incompatibilité est attestée (§ 3.2) | restrictions de sélection, sortes |
| `arbre` (P5) | une lecture d'un libellé incompatible avec la requête de son parent, quand l'adaptateur déclare la branche « est un » | arbre du vocabulaire |
| `autre_langue` (P6) | une lecture qui n'a aucun correspondant dans les lectures de l'autre libellé de la même notation | libellé de l'autre langue, alignement attesté |
| `identite_dite` | une identité ou une distinction contraire à ce que dit le texte | texte |

**P2, la coordination de semblables, n'est pas une contrainte dure.** La loi de Sag et al. (1985) porte sur les
catégories syntaxiques, non sur les sortes : une union de classes de sortes différentes est souvent la bonne lecture
(« horse and rider », animal et personne). P2 est donc une **préférence** (`docs/INTERPRETATIONS_ADMISSIBLES.md`,
§ 4.1 à 4.3) et un diagnostic : elle ordonne, elle n'exclut jamais. La version 1.0 de ce document en faisait une
exclusion ; c'est corrigé après la revue formelle du fil de la lecture des libellés (24/12).

### 3.2 L'attestation d'une exclusion

Une exclusion fautive est dangereuse : si elle écarte la bonne lecture, la seule qui reste est fausse, et la conclusion
fausse peut être certifiée. Garder une lecture de trop ne l'est pas : elle ne fait que retirer des conclusions. D'où
la règle, conséquence directe de la décision de la propriétaire sur l'attestation par deux ressources (24/12) :

- **La disjonction de deux sortes est une hypothèse déclarée, pas un acquis (H-SORTES).** FONDEMENTS v2 (§ 2)
  tenait les fichiers lexicographiques de WordNet pour disjoints. Le plan de la v3 retire cette disjonction
  (`docs/PLAN_V1.md`, C2.1) : ce sont des regroupements lexicographiques, pas des axiomes, et un centaure, une statue
  de saint, l'Agneau ou la Mort personnifiée les traversent. Il la remplace par une liste explicite et courte
  d'axiomes de disjonction entre sens, chacun motivé, valable dans un même contexte et pour un même référent, et retiré
  s'il produit une fausse contradiction (D22). Cette liste n'est pas écrite à ce jour, et le noyau n'emploie aucune
  disjonction de types. Donc une exclusion qui suppose deux sortes disjointes (`selection`, `identite_dite`) ne
  s'applique qu'à une paire couverte par un axiome déclaré ; un écart de fichiers lexicographiques seul n'est qu'un
  indice, enregistré comme `exclusion_non_attestee`. Le choix de cette liste engage une garantie : il revient à la
  propriétaire.
- **La restriction de sélection d'un verbe** est un fait lexical : elle n'exclut que si deux ressources indépendantes
  l'attestent. Deux ressources dont l'une dérive de l'autre ne comptent qu'une fois (WOLF dérive de WordNet). La revue
  de la PR 111 l'applique à VerbNet : ses restrictions de sélection déclarent WordNet par précaution, car VerbNet ne
  documente pas l'origine de sa hiérarchie de traits (lignée `restrictions_verbnet`). « Somebody ----s » de WordNet
  et `+animate` de VerbNet ne font donc qu'un témoin : la sorte du sujet n'exclut rien aujourd'hui. La **valence**
  (cadre transitif ou non) et les rôles thématiques de VerbNet restent indépendants des cadres de WordNet : la
  contrainte `cadre` (voix, projection des arguments) a bien deux témoins.
- **Chaque pas d'une exclusion est attesté deux fois, ou l'exclusion n'a pas lieu.** Aucun pas n'est admis comme
  prémisse. La contrainte `cadre` se décide donc **par lemme**, non par sens : le passif d'un lemme n'est exclu que si
  aucun sens WordNet du lemme n'a de cadre transitif **et** si aucune classe VerbNet dont le lemme est membre n'en a.
  C'est le quantificateur du § 3.3 (il suffit d'un sens qui l'admette), et il évite le rattachement des sens WordNet aux
  classes VerbNet, qui n'a qu'un témoin et dont la lignée contient WordNet. L'appartenance d'un lemme à une classe est
  une donnée propre de VerbNet, lue par `vn_appartenance/3` (lignée [verbnet, levin], PR 111) ; les lemmes des deux
  ressources se comparent par la même normalisation, `cle_lemme/2`. Un lemme absent de VerbNet n'a pas de second
  témoin : rien ne s'exclut pour lui.
- **Une exclusion à une seule attestation** est enregistrée comme `exclusion_non_attestee(Contexte, Justification)`.
  Elle sert au diagnostic, et n'est pas appliquée.

### 3.3 Les quantificateurs

- **Une lecture survit s'il existe un sens compatible** avec chacune de ses contraintes. Exiger que tous les sens le
  soient est une faute : « king », « mother », « man » ont des sens qui ne sont pas des personnes (pièce d'échecs,
  substance, pièce de jeu) ; la v0.8 du passif réduit l'a montré en perdant ces agents (§ 6).
- **On ne conclut que ce qui est vrai dans toutes les lectures survivantes.** Pour les définitions compilées, la forme
  retenue par le fil de la lecture des libellés est plus stricte et donc sûre : le témoin commun (une même
  substitution dans toutes les lectures, ∃x ∀r), contre la supervaluation simple (∀r ∃x) de
  `docs/INTERPRETATIONS_ADMISSIBLES.md`, § 3.5.
- **Une rencontre se calcule, elle ne se choisit pas.** Si les options restantes d'un site sont totalement ordonnées
  par implication, la plus forte implique toutes les autres : c'est la rencontre A3 (F-6). Elle est sûre, mais plus
  stricte que la lecture la plus faible : c'est une suffisante renforcée (F-28, note `renforcee`, plafond
  `etablissable`), dont l'usage en `compilee` attend la décision de la propriétaire. L'équivalence de deux options ne
  se juge pas par `inclusion.pl` entre formules closes : deux formules où agent et patient sont échangés y sont
  équivalentes, alors que leur conjonction à variables partagées est strictement plus forte (revue formelle du fil de
  la lecture des libellés). Il faut un témoin admissible commun et des sous-arbres identiques. Sinon le site reste en
  désaccord (`lectures_en_desaccord(Site)`), et la ligne s'abstient.

## 4. L'attribution des rôles : un mécanisme en deux étages

Le lecteur actuel passe directement de la fonction syntaxique au rôle (`interpretation.pl`, `role_syntaxique/6`) :
le sujet est agent, l'objet patient, avec des exceptions locales pour le passif. Chaque construction nouvelle a donc
demandé sa correction (passif réduit, gérondif, nominalisation). Le principe commun est connu depuis la grammaire
relationnelle et la théorie du liage de LFG : la syntaxe réalise des **arguments profonds**, et c'est le **lexique du
prédicat** qui dit quel rôle porte chaque argument. La syntaxe profonde du corpus Sequoia (Candito et al. 2014) en
donne une version opérationnelle pour le français ; les rôles schématiques suivent Dowty (1991).

### 4.1 Étage 1 (moteur) : la table de diathèse

Une table finie dit, pour chaque construction, quel dépendant réalise quel argument profond `a1` (l'argument externe),
`a2` (l'interne), `a3` (le second interne). Elle ne nomme aucun mot plein. Le fait produit est `arg(E, Ai, X)`.

| Construction | Reconnue par (UD) | Réalisation |
| --- | --- | --- |
| actif fini | verbe fini, `nsubj`, `obj`, `iobj` | `nsubj` → a1 ; `obj` → a2 ; `iobj` → a3 |
| passif périphrastique | `aux:pass`, `nsubj:pass` | `nsubj:pass` → a2 ; `obl:agent`, ou « by » / « par » en lecture agentive (§ 4.2) → a1 |
| passif réduit | participe passé `acl`, `amod` ou apposé, sans auxiliaire | le nom modifié → a2 si le verbe n'a que des cadres transitifs ; → a1 s'il n'a que des cadres intransitifs ; un choix `argument` s'il a les deux (« fallen angel » : « fall » a aussi des cadres transitifs dans WordNet, 8, 10 et 11, donc le choix reste, et la sélection ou l'autre langue, « ange déchu », tranchent) |
| participe présent, gérondif à sujet | `acl` ou `advcl` en -ing, participe présent | le nom modifié ou le sujet partagé → a1 ; `obj` → a2 |
| composé à tête verbale | nom en -ing, modifieur en `compound` (« hermit reading », « witch burning ») | un choix `argument` {a1, a2} pour le modifieur ; les deux lectures sont canonisées vers l'événement |
| nominalisation | nom relié à un verbe par un lien morphosémantique de type événement | génitif (« of », « de ») → choix {a1, a2} ; déterminant possessif → choix {a1, a2} ; « by » / « par » → a1 ; le nom devient l'événement du verbe (canonisation) |
| coordination de prédicats (ellipse) | `conj` entre verbes ou participes | un a1 absent d'un conjoint est celui du premier ; un a2 absent du premier, partagé à droite, est celui du dernier ; la polarité et la modalité ne se partagent que si leur portée couvre la coordination (choix `portee`) |
| relative | `acl:relcl` | le pronom relatif réalise l'argument de sa fonction, et le nom antécédent le reprend |

Les deux langues partagent la table. Le français y ajoute un fait de grammaire, non une exception : « de » peut
introduire l'agent d'un participe passé (« aimé de tous », « couronné d'épines » n'en est pas un) ; c'est un choix
`relation` {a1, relation(de)} comme pour « by » ci-dessous.

### 4.2 Les ambiguïtés de forme deviennent des choix

- **La voix d'une forme en -ed** (prétérit ou participe passé : « set », « crowned ») est un choix `voix`
  {actif, passif}. Le cadre l'élimine : un objet direct exclut le passif si le verbe n'a aucun cadre à deux objets ;
  un verbe sans cadre transitif n'a pas de passif.
- **« by » et « par »** ont toujours deux lectures, `argument` (a1) et `relation(by)` ; la préposition n'est jamais
  réduite à `lieu` (P3, décision F-33). La lecture a1 n'existe qu'avec un passif ou un participe passé ; elle est
  éliminée par la sélection (§ 3.2) ou par une expression figée de la ressource (« by night », « par terre »).
- **Le rattachement** d'un complément prépositionnel ou d'un participe à un nom ou à un autre est un choix
  `structure`, borné par la projectivité de l'arbre.

### 4.3 Étage 2 (ressource) : des arguments aux rôles

Le rôle d'un argument se lit dans l'entrée du verbe, par sens : `role_de_l_argument(Verbe, Sens, Ai, Role)`. Les
cadres de WordNet (35 phrases-types, données par WordNet lui-même) donnent la valence et la sorte attendue du sujet
(« Somebody » ou « Something ») ; VerbNet, une fois intégré (D17), donne les rôles et les restrictions.
Sans entrée : a1 → `agent`, a2 → `patient`, a3 → `destinataire`. C'est le comportement actuel, mais il devient la
valeur par défaut d'une ressource, et non une règle du moteur. Un verbe dont la ressource dit qu'il n'a pas d'agent
(un inaccusatif, comme « tomber » dans son sens intransitif) projette son a1 en `patient`.

**Prérequis.** Les cadres verbaux de WordNet ne sont pas dans la base du moteur (`analyse_corrigee.pl`, l. 41, le
dit). Ils sont dans la distribution Prolog de WordNet 3.0 (`wn_fr.pl`, 21 649 faits) et s'importent comme une
ressource, avec sa mesure, sous D17. VerbNet est le second témoin de la valence ; il ne l'est pas des restrictions de sélection (§ 3.2).
L'import des deux (cadres de WordNet et de VerbNet, avec leur provenance par lignée) est proposé par la PR 111
(`docs/CADRES_VERBAUX.md`) ; la correspondance de VerbNet vers les sens de WordNet dépend des deux ressources et ne
compte que pour un témoin.

## 5. Désignation et noms propres (pour la PR 107)

Reconnaître un nom propre composé et identifier l'individu qu'il désigne sont deux opérations distinctes.

- **La reconnaissance** est un fait de lecture : `fait_en([], nom(X, Forme))`, avec la forme reconstituée (titre,
  particule, nom). Les titres et les particules (« St », « Ste », « de », « van ») sont des faits de ressource, avec
  leur provenance.
- **L'identification** est un choix `designe` dont le domaine est l'ensemble des individus de K qui portent ce nom,
  plus `bot` (un individu que K ne connaît pas). Qu'une forme existe dans Iconclass ne réduit pas le domaine à son
  individu : cela le fait seulement entrer dans le domaine.
- **Certifier une désignation** demande que le domaine, après les contraintes (identité dite, distinction
  documentaire, contexte de l'arbre), n'ait plus qu'une valeur, et que `bot` en soit exclu par un inventaire déclaré
  complet. Sinon la désignation reste ambiguë, représentée comme telle, et rien ne se certifie sur elle.

## 6. Cas d'étude : le passif réduit de la PR 95

La v0.7 (qualifiée, suspendue) contient des règles justes mais écrites comme des cas. Chacune devient un cas d'un
principe, ou un fait de ressource. Les cadres cités sont ceux de `wn_fr.pl`.

| Règle de la v0.7 | Principe ou fait | Où |
| --- | --- | --- |
| « Philyra beloved by Saturn » : le sujet est patient, « by » agent | passif réduit, table § 4.1 : le nom → a2 (« love » a les cadres 8 et 9, transitifs) ; « by » → a1 | moteur |
| abstention si objet direct | choix `voix` ; l'objet exclut le passif par le `cadre`, sauf verbe à deux objets (cadre 14) | moteur et cadres |
| formes ambiguës (« set », « come ») passives seulement avec « by » | choix `voix` ; le `cadre` élimine le passif d'un verbe sans cadre transitif. « come » a des cadres transitifs (8, 11) dans WordNet : le choix reste ouvert et la ligne s'abstient, ce qui est plus prudent que la v0.7 | moteur et cadres |
| liste de noms non agentifs après « by » | `selection`, avec il existe un sens : « king », « mother », « man » ont un sens `noun.person` et restent agents | moteur et ressource |
| « by » de manière ou de temps (« by night », « by sea ») | expression figée de la ressource ; sans elle, la lecture a1 et la lecture relation(by) restent, et la ligne s'abstient | ressource |
| sujet hérité des verbes coordonnés, jamais sous une négation | coordination de prédicats (§ 4.1) ; la négation est un choix `portee`, jamais un partage implicite | moteur |
| patient ambigu « N of N » | choix `structure` sur le rattachement | moteur |
| titre en tête (« st Ambrose ») | fait de ressource (titres et abréviations), puis reconnaissance du nom (§ 5) | ressource |
| exception « -ed » | formes irrégulières de WordNet (`exc/3`, déjà lu par `morphologie.pl`) | ressource |
| « caused by ship », « driven by water » perdaient leur agent | « cause » a le cadre 11 et « drive » les cadres 10 et 11, à sujet « Something » : la sélection n'exclut rien, a1 est gardé | moteur et cadres |

**Ce que montre le cas.** La v0.8 échouait pour deux raisons, toutes deux corrigées ici : elle quantifiait sur tous les
sens au lieu d'un seul (§ 3.3), et elle cherchait dans le moteur ce qui appartient aux ressources (titres, locutions,
formes irrégulières). Aucune des quatre listes de la v0.7 ne reste dans le moteur.

**Ce qui reste à mesurer.** L'élimination par la sélection demande deux attestations (§ 3.2) ; la sorte du sujet n'en
a qu'une (WordNet et VerbNet ne sont pas indépendants sur ce point). « by » garde donc ses deux lectures, sauf quand le
cadre ou une expression figée tranche, et la ligne s'abstient alors. On perd du rappel par rapport
à la v0.7, sans perdre de justesse. La requalification se fait avec les critères de la v0.5, sur des cas neufs.

## 7. Ce qui reste hors d'atteinte

- **La bonne lecture absente.** L'analyseur (Stanza pour les libellés, UDPipe pour les textes) est statistique. Si la
  bonne structure n'est pas parmi les choix qu'on en tire, aucune contrainte ne la retrouve.
- **Les ressources ont des erreurs.** Un cadre manquant fait garder une lecture de trop (sûr) ; un cadre faux, attesté
  par une seule ressource, n'exclut rien (§ 3.2). Deux ressources fausses de la même façon restent possibles.
- **L'ambiguïté réelle demeure.** Quand rien ne tranche, la ligne s'abstient. C'est voulu, et le rappel en dépend.
- **P3 demande une extension du langage des requêtes.** Garder la préposition ne demande rien (`relation(_, by, _)`
  existe) ; représenter la négation d'un atome ou une hiérarchie des relations demande une décision et une revue du
  noyau. Ce n'est pas un prérequis de cette spécification.

## 8. Mise en œuvre et répartition

- **Fil « Lire les libellés Iconclass par principes ».** Écrit `lectures.pl` (§ 2), puis la coordination et l'arbre
  (sa spécification de l'étape 1), puis la table de diathèse (§ 4) comme second incrément, avec le passif réduit pour
  cas d'essai (§ 6). Mesure d'arrêt : celle de sa spécification.
- **Fil « Fixer le sens des mots des libellés ».** Le sens est un site `sens` de la même représentation ; la sélection
  côté texte élimine les sens incompatibles avec un rôle établi. Lesk étendu reste une préférence : il classe, il
  n'élimine rien.
- **Ressources à importer, une à une, avec leur mesure (D17).** Les cadres verbaux de WordNet ; VerbNet ; les
  expressions figées et les titres, avec leur provenance (fil « Attester les connaissances par deux ressources »).
- **Ordre.** Une règle n'entre que si elle passe la règle de frontière (§ 1), qu'elle cite son principe, et que
  `inclusion.pl` montre, ligne à ligne, qu'aucune condition suffisante compilée n'est affaiblie.

## Références

- Candito, M., Perrier, G., Guillaume, B., Ribeyre, C., Fort, K., Seddah, D. et de la Clergerie, É. (2014). Deep syntax
  annotation of the Sequoia French treebank. *LREC 2014*.
- Clark, H. H. (1975). Bridging. *Theoretical Issues in Natural Language Processing*.
- Dowty, D. (1991). Thematic proto-roles and argument selection. *Language* 67(3).
- Kipper Schuler, K. (2005). *VerbNet: A broad-coverage, comprehensive verb lexicon*. Thèse, University of Pennsylvania.
- Maxwell, J. T. et Kaplan, R. M. (1991). A method for disjunctive constraint satisfaction. Dans M. Tomita (dir.),
  *Current Issues in Parsing Technology*. Kluwer.
- Sag, I. A., Gazdar, G., Wasow, T. et Weisler, S. (1985). Coordination and how to distinguish categories. *Natural
  Language and Linguistic Theory* 3.
- Les références de la supervaluation et de la MRS sont dans `docs/INTERPRETATIONS_ADMISSIBLES.md` et
  `docs/ETAT_DE_L_ART_SEMANTIQUE.md`.
