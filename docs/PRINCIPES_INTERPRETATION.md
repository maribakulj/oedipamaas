# Les principes d'interprétation linguistique (spécification 1.2, 25/12)

**Pour qui.** La propriétaire, et les fils qui lisent les libellés et les textes. **Statut.** Spécification de
référence pour la lecture (libellés et textes). Elle ne modifie ni le noyau (`satisfaction.pl`, `verificateur.pl`,
`mondes.pl`, `inclusion.pl`) ni le langage des requêtes, sauf là où elle le dit (§ 7, P3). Elle répond à la priorité 1
de la propriétaire du 24/12 (§ 1, 4 et 9 de son message) : formaliser des principes généraux, représenter plusieurs
interprétations sans trancher trop tôt, et attribuer les rôles par un mécanisme commun aux constructions active,
passive, participiale, nominalisée et elliptique.

**Ce qu'elle reprend sans le refaire.** Les points d'ambiguïté, les contraintes et la supervaluation de
`docs/INTERPRETATIONS_ADMISSIBLES.md` (§ 3) ; les types de `docs/FONDEMENTS.md` (§ 2), sans leur disjonction (§ 3.2) ; la canonisation de
`docs/FONDEMENTS_SEMANTIQUES.md` (§ 3) ; l'état de l'art de `docs/ETAT_DE_L_ART_SEMANTIQUE.md` (§ 3, MRS et
sous-spécification). Elle en fait une représentation unique et des règles applicables.

**Ce qu'elle remplace.** Les corrections au cas par cas qui décident du sens d'une construction par une liste de mots
pleins ou un seuil réglé. Elles restent en place tant que le principe qui les remplace n'est pas mesuré ; un détecteur
de perte (C1 à C24) peut rester comme filet de sécurité, mais le sens ne se décide plus chez lui.

**Révision 1.1 (24/12).** Les œuvres d'art montrent ce que le monde n'admet pas : un renard parle, la Nuit enlève,
un saint est déguisé en femme. La version 1.1 sépare donc ce qui peut exclure une lecture (la forme du texte, la
logique, ce que le texte dit) de ce qui ne peut que la faire préférer (les connaissances sur le monde, même attestées
deux fois) : § 3.1 et 3.2. Le projet de liste D22 (disjonctions entre sortes) n'est pas adopté.

**Révision 1.2 (25/12).** Les ressources grammaticales elles-mêmes sont incomplètes : qu'un cadre, un genre ou un
sens manque dans WordNet ou VerbNet ne prouve pas que la construction est impossible (arbitrage de la propriétaire
du 25/12, § 1). La version 1.2 pose qu'**une absence dans une ressource n'exclut rien**, sauf dans un périmètre où
l'inventaire est déclaré clos avec sa justification (§ 3.3). Elle applique aussi les arbitrages Q-A et Q-C du même
jour aux contraintes `arbre` et `autre_langue`.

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

### 3.1 Ce qui peut exclure : la forme, la logique, le texte

**Le critère.** Une contrainte dure ne dépend que de la forme du texte (sa grammaire), de la logique, ou de ce que le
texte dit lui-même. Elle ne dépend jamais de ce qui est habituel ou possible dans le monde : une œuvre d'art peut
toujours montrer l'exception (§ 3.2). Une contrainte qui porte sur le référent d'un mot (son sexe, sa sorte, ce qu'il
peut faire) est une connaissance sur le monde, même quand elle se dit en termes de grammaire.

| Principe | Ce qu'il exclut | Pourquoi c'est de la forme ou de la logique | Source |
| --- | --- | --- | --- |
| `categorie` | un sens d'une autre catégorie que l'analyse | la partie du discours est une propriété de la forme ; si la ressource n'a aucun sens de la catégorie analysée, il reste `bot`, jamais une lecture vide | analyse, WordNet |
| `accord` | un rattachement contraire à l'accord morphologique **à l'intérieur du syntagme** : déterminant, adjectif ou participe avec son nom, verbe fini avec son sujet (« robe et manteau noire » : « noire » ne se rattache pas à « manteau ») | la flexion est une propriété des formes, non des référents ; seulement entre des traits **attestés** des deux formes, et seulement si l'inventaire de leurs analyses morphologiques est clos (§ 3.3) : un nom dont le lexique ne donne qu'un genre peut en avoir deux (« un » ou « une après-midi ») | grammaire, morphologie |
| `cadre` | une voix ou une projection d'arguments que le verbe n'admet pas (§ 4.3) | la valence est une propriété grammaticale du mot, mais l'exclusion repose sur l'absence d'un cadre : elle ne vaut que dans un périmètre déclaré clos (§ 3.3). Aucun ne l'est aujourd'hui : le cadre ne fait que préférer | cadres verbaux |
| `arbre` (P5) | une lecture d'un libellé incompatible avec la requête de son parent, quand l'adaptateur déclare la branche « est un » | inclusion logique entre requêtes ; « est un » est une convention sémantique d'Iconclass, donc une hypothèse tant que sa validité n'est pas établie pour la branche (Q-A, option C, 25/12) : jusque-là, une préférence | arbre du vocabulaire |
| `autre_langue` (P6) | rien : une préférence | la correspondance entre traductions n'est pas une identité conceptuelle (Q-A, option C, 25/12) ; une divergence entre les deux libellés reste représentable, chaque version est une source avec sa provenance | libellé de l'autre langue |
| `identite_dite` | une identité ou une distinction contraire à ce que dit le texte | ce que dit le texte l'emporte | texte |

**L'accord d'un pronom avec son antécédent n'est pas une contrainte dure.** En anglais, « his », « her » et « their »
s'accordent avec le référent, non avec un mot : c'est une connaissance sur le monde. Un libellé d'Iconclass le
montre : « St. Adrian in prison is visited by his wife Natalia; she may be disguised as a boy ». La Mort, la Nuit, une
vertu personnifiée reçoivent « her » ; une sainte travestie (Marine, Eugénie) est un moine pour les autres
personnages ; « their » renvoie à un singulier (« singular they ») et un collectif singulier reprend « their ». En
français, le possessif s'accorde avec le possédé (« sa barbe » vaut pour un homme) et ne dit rien de l'antécédent ; le
pronom personnel s'accorde avec le genre du nom antécédent (« la sentinelle… elle »), mais l'accord selon le sens
(syllepse) est admis par la grammaire. L'accord de l'antécédent est donc une **préférence** (§ 3.2) : il ordonne les
choix `antecedent`, il n'en retire aucun. La version 1.0 en faisait une exclusion.

**P2, la coordination de semblables, n'est pas une contrainte dure.** La loi de Sag et al. (1985) porte sur les
catégories syntaxiques, non sur les sortes : une union de classes de sortes différentes est souvent la bonne lecture
(« horse and rider », animal et personne). P2 est donc une **préférence** (`docs/INTERPRETATIONS_ADMISSIBLES.md`,
§ 4.1 à 4.3) et un diagnostic : elle ordonne, elle n'exclut jamais. La version 1.0 de ce document en faisait une
exclusion ; c'est corrigé après la revue formelle du fil de la lecture des libellés (24/12).

### 3.2 Ce qui ne fait que préférer : les connaissances sur le monde

Une connaissance sur le monde dit ce qui est habituel, non ce qui est impossible. Elle **n'exclut jamais une
lecture**, quel que soit le nombre de ressources qui l'attestent. Deux attestations indépendantes en font une
préférence forte, jamais une interdiction ni une certitude. Ce que dit le texte l'emporte toujours sur elle.

- **Les sortes.** Qu'un nom désigne une personne, un animal ou une plante (fichiers lexicographiques de WordNet) est un
  indice de classement. FONDEMENTS v2 (§ 2) tenait ces fichiers pour disjoints ; le plan de la v3 retire cette
  disjonction (`docs/PLAN_V1.md`, C2.1) : un centaure, une statue de saint, l'Agneau, la Mort personnifiée, Daphné
  changée en laurier les traversent. Le projet de liste D22 (trois disjonctions : personne et animal, personne et
  plante, animal et plante) n'est **pas adopté** : chaque paire a son contre-exemple dans les œuvres (sirène, centaure,
  dryade, métamorphose), et une condition « même contexte, même référent » ne l'écarte pas, car c'est le même référent
  qui est l'un et l'autre. Aucune exclusion ne suppose deux sortes disjointes.
- **Les restrictions de sélection.** Que « love » demande un sujet animé, que « speak » demande une personne, est un
  fait d'usage courant : dans une fable, le renard parle ; dans un emblème, la Fortune distribue ses dons. Une
  restriction de sélection est une préférence, même attestée par deux ressources indépendantes. (Aujourd'hui elle n'en
  a qu'une : les restrictions de VerbNet déclarent WordNet, lignée `restrictions_verbnet`, PR 111.)
- **Les expressions figées.** Qu'une suite soit habituellement figée (« by night », « by sea », « par terre ») est un
  fait de ressource sur l'usage. La lecture littérale reste admissible : « Endymion visited by Night » peut avoir la
  Nuit personnifiée pour agent. L'expression figée fait préférer sa lecture, elle n'écarte pas l'autre.
- **L'accord de l'antécédent** (§ 3.1) et **la coordination de semblables** (P2).

**Ce qu'en fait le moteur.** Une préférence s'enregistre comme `prefere(Contexte, justif(Principe, Source,
Provenance))`, avec ses attestations. Elle ordonne les lectures dans les sorties qui proposent (propositions,
diagnostic), et sert à la sélection des sens (Lesk étendu, fil « Fixer le sens des mots des libellés »). Elle n'entre
jamais dans le calcul de ce qui est certifié : une conclusion certifiée est vraie dans toutes les lectures que la
forme, la logique et le texte laissent (§ 3.4). Si une seule lecture préférée porte une conclusion, elle est proposée,
pas certifiée. C'est le prix de la sûreté : une exclusion par le monde qui se trompe sur une œuvre ferait certifier
une fausse conclusion, ce qu'une préférence ne peut pas faire.

### 3.3 Une absence dans une ressource n'est pas une impossibilité

Une exclusion fautive est dangereuse : si elle écarte la bonne lecture, la seule qui reste est fausse, et la conclusion
fausse peut être certifiée. Garder une lecture de trop ne l'est pas : elle ne fait que retirer des conclusions.

- **Une ressource atteste ce qu'elle contient, pas ce qu'elle omet.** Un cadre transitif de « love » dans WordNet
  atteste que « love » peut être transitif ; l'absence d'un cadre intransitif n'atteste pas qu'il ne peut pas l'être.
  WordNet et VerbNet sont incomplets, et l'usage étend la valence (« he sneezed the napkin off the table »). Une
  attestation positive peut créer ou appuyer une lecture ; seule une absence pourrait en exclure une, et une absence
  ne prouve rien.
- **Une exclusion par absence demande un inventaire clos.** Elle ne s'applique que dans un périmètre où l'inventaire de
  la ressource est déclaré complet, avec sa justification et sa mesure, comme `bot` au § 2 (arbitrage Q-C du 25/12 :
  la clôture d'un inventaire se justifie dans un périmètre explicite). L'accord de deux ressources sur une absence ne
  suffit pas : il ne prouve ni leur indépendance ni leur exhaustivité (WOLF et DBnary). Aucun périmètre clos n'est
  déclaré aujourd'hui, ni pour les cadres, ni pour les genres, ni pour les sens.
- **Sans clôture, l'absence est une préférence.** Une exclusion qui reposerait sur une absence s'enregistre comme
  `exclusion_non_attestee(Contexte, Justification)` et comme `prefere/2` pour l'autre lecture ; elle sert au
  diagnostic et à l'ordre des propositions, jamais au calcul de ce qui est certifié.
- **La valence se lit par lemme, non par sens,** quand elle sert de préférence ou, plus tard, dans un périmètre clos :
  un lemme admet le passif dès qu'un de ses sens WordNet **ou** une classe VerbNet dont il est membre a un cadre
  transitif (quantificateur du § 3.4). L'appartenance d'un lemme à une classe est une donnée propre de VerbNet, lue par
  `vn_appartenance/3` (lignée [verbnet, levin], PR 111) ; les lemmes se comparent par `cle_lemme/2`. Deux ressources
  dont l'une dérive de l'autre ne comptent qu'une fois (WOLF dérive de WordNet).
- **Ce qui exclut sans ressource.** Restent dures sans condition les contraintes que le moteur tire de ses classes
  fermées (auxiliaires, déterminants, prépositions, finies par nature : § 1), la projectivité de l'arbre, la logique
  et ce que dit le texte (`identite_dite`). Une construction absente de la table de diathèse (§ 4.1) n'est pas exclue :
  elle n'est pas lue, et la ligne s'abstient sur ce qu'elle porterait.

### 3.4 Les quantificateurs

- **Une lecture survit s'il existe un sens compatible** avec chacune de ses contraintes, et une préférence vaut
  pour une lecture s'il existe un sens qui la satisfait. Exiger que tous les sens le soient est une faute : « king »,
  « mother », « man » ont des sens qui ne sont pas des personnes (pièce d'échecs, substance, pièce de jeu) ; la v0.8
  du passif réduit l'a montré en perdant ces agents (§ 6).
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
| passif réduit | participe passé `acl`, `amod` ou apposé, sans auxiliaire | un choix `argument` {a1, a2} pour le nom modifié ; un cadre transitif attesté fait préférer a2, un cadre intransitif attesté fait préférer a1 ; aucune absence de cadre n'en retire un (§ 3.3). « fallen angel » : « fall » a des cadres des deux sortes (8, 10 et 11 sont transitifs) ; « ange déchu » et la sélection ne font que préférer |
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
  {actif, passif}. Les cadres attestés ordonnent ce choix ; aucun ne l'élimine par son absence (§ 3.3) : un objet
  direct fait préférer l'actif, sauf cadre à deux objets attesté, et un verbe sans cadre transitif connu garde son
  passif possible.
- **« by » et « par »** ont toujours deux lectures, `argument` (a1) et `relation(by)` ; la préposition n'est jamais
  réduite à `lieu` (P3, décision F-33). La lecture a1 n'existe qu'avec un passif ou un participe passé : c'est la
  forme qui le dit. Le cadre, la sélection et les expressions figées de la ressource (« by night », « par terre ») ne
  font que préférer l'une des deux (§ 3.2, § 3.3).
- **Le rattachement** d'un complément prépositionnel ou d'un participe à un nom ou à un autre est un choix
  `structure`, borné par la projectivité de l'arbre.

### 4.3 Étage 2 (ressource) : des arguments aux rôles

Le rôle d'un argument se lit dans l'entrée du verbe, par sens : `role_de_l_argument(Verbe, Sens, Ai, Role)`. Les
cadres de WordNet (35 phrases-types, données par WordNet lui-même) donnent la valence et la sorte attendue du sujet
(« Somebody » ou « Something », une préférence) ; VerbNet, une fois intégré (D17), donne les rôles et les restrictions.
Sans entrée : a1 → `agent`, a2 → `patient`, a3 → `destinataire`. C'est le comportement actuel, mais il devient la
valeur par défaut d'une ressource, et non une règle du moteur. Un verbe dont la ressource dit qu'il n'a pas d'agent
(un inaccusatif, comme « tomber » dans son sens intransitif) projette son a1 en `patient`. Un verbe sans entrée, ou
dont l'entrée ne prévoit pas la construction lue, garde la lecture que la forme donne : la ressource ajoute des rôles,
elle n'en retire pas.

**Prérequis.** Les cadres verbaux de WordNet ne sont pas dans la base du moteur (`analyse_corrigee.pl`, l. 41, le
dit). Ils sont dans la distribution Prolog de WordNet 3.0 (`wn_fr.pl`, 21 649 faits) et s'importent comme une
ressource, avec sa mesure, sous D17. VerbNet est un second témoin positif de la valence (il atteste des cadres, son silence n'exclut rien, § 3.3) ; ses restrictions de sélection ne sont qu'un indice (§ 3.2).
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
| « Philyra beloved by Saturn » : le sujet est patient, « by » agent | passif réduit, table § 4.1 : choix {a1, a2} pour le nom, a2 préféré (« love » a les cadres 8 et 9, transitifs) ; « by » → choix {a1, relation(by)}, a1 préféré | moteur |
| abstention si objet direct | choix `voix` ; l'objet fait préférer l'actif, sauf verbe à deux objets attesté (cadre 14) ; rien n'est exclu | moteur et cadres |
| formes ambiguës (« set », « come ») passives seulement avec « by » | choix `voix`, toujours ouvert ; le `cadre` attesté l'ordonne. « come » a des cadres transitifs (8, 11) dans WordNet ; la ligne s'abstient, ce qui est plus prudent que la v0.7 | moteur et cadres |
| liste de noms non agentifs après « by » | préférence `selection` (§ 3.2), avec il existe un sens : elle n'exclut rien ; « king », « mother », « man » ont un sens `noun.person` et sont préférés comme agents | ressource |
| « by » de manière ou de temps (« by night », « by sea ») | expression figée de la ressource, qui fait préférer relation(by) ; la lecture a1 reste (la Nuit personnifiée), et la ligne ne certifie que ce qui est vrai dans les deux | ressource |
| sujet hérité des verbes coordonnés, jamais sous une négation | coordination de prédicats (§ 4.1) ; la négation est un choix `portee`, jamais un partage implicite | moteur |
| patient ambigu « N of N » | choix `structure` sur le rattachement | moteur |
| titre en tête (« st Ambrose ») | fait de ressource (titres et abréviations), puis reconnaissance du nom (§ 5) | ressource |
| exception « -ed » | formes irrégulières de WordNet (`exc/3`, déjà lu par `morphologie.pl`) | ressource |
| « caused by ship », « driven by water » perdaient leur agent | « cause » a le cadre 11 et « drive » les cadres 10 et 11, à sujet « Something » : la sélection n'exclut rien, a1 est gardé | moteur et cadres |

**Ce que montre le cas.** La v0.8 échouait pour deux raisons, toutes deux corrigées ici : elle quantifiait sur tous les
sens au lieu d'un seul (§ 3.4), et elle cherchait dans le moteur ce qui appartient aux ressources (titres, locutions,
formes irrégulières). Aucune des quatre listes de la v0.7 ne reste dans le moteur.

**Ce qui reste à mesurer.** La sélection et les expressions figées ne font que préférer (§ 3.2). « by » garde donc
ses deux lectures, et le passif réduit garde le choix {a1, a2} : la ligne ne certifie ni l'agent ni le patient, et la
lecture préférée est proposée.
On perd du rappel certifié par rapport à la v0.7, sans perdre de justesse. La requalification se fait avec les critères de la v0.5, sur des cas neufs.

## 7. Ce qui reste hors d'atteinte

- **La bonne lecture absente.** L'analyseur (Stanza pour les libellés, UDPipe pour les textes) est statistique. Si la
  bonne structure n'est pas parmi les choix qu'on en tire, aucune contrainte ne la retrouve.
- **Les ressources ont des erreurs et des lacunes.** Un cadre manquant n'exclut rien (§ 3.3) ; un cadre faux ne fait
  que préférer à tort. Une clôture déclarée à tort ferait exclure : c'est pourquoi chaque périmètre clos porte sa
  justification et sa mesure.
- **L'ambiguïté réelle demeure.** Quand rien ne tranche, la ligne s'abstient. C'est voulu, et le rappel en dépend.
- **Ce que coûte la révision 1.1.** Les restrictions de sélection et les disjonctions de sortes n'excluaient déjà rien
  en 1.0 (un seul témoin, liste D22 non écrite), et P2 était déjà une préférence : rien ne change pour elles. Les
  pertes de conclusions certifiées viennent de deux contraintes. L'accord de l'antécédent : 2 454 des 40 577 libellés
  anglais d'Iconclass contiennent « his » ou « her », dont au moins 225 nomment deux personnes ou plus (compte par une
  liste de noms de personnes, borne basse) ; quand deux antécédents restent, les faits qui passent par le pronom ne
  se certifient plus. Les expressions figées : 10 libellés anglais contiennent « by night », « by day », « by sea »,
  « by land », « by water », « by moonlight » ou « by candlelight ». Les 1 120 libellés anglais où un participe est
  suivi de « by » gardaient déjà leurs deux lectures en 1.0, sauf par le cadre. Ces lignes s'abstiennent ou passent en
  propositions ; aucune conclusion fausse ne s'y ajoute.
- **Ce que coûte la révision 1.2.** Aucun cadre n'est encore branché dans le lecteur (la diathèse est le second
  incrément du fil de la lecture des libellés) : aucune conclusion produite aujourd'hui ne change. Le coût porte sur ce
  que la diathèse aurait certifié : le rôle du nom dans un passif réduit, la voix d'une forme en -ed ambiguë, l'agent
  de « by ». Ces lignes donnent des propositions ordonnées, non des codes certifiés, tant que le texte, une classe
  fermée ou la logique ne tranchent pas, ou qu'un périmètre clos n'est pas déclaré et mesuré. Les 1 120 libellés
  anglais où un participe est suivi de « by » en font partie.
- **P3 demande une extension du langage des requêtes.** Garder la préposition ne demande rien entre deux entités
  (`relation(_, by, _)` existe) ; entre un événement et une entité, il faut l'atome `complement(E, L, X)` (ajouté le
  25/12, spécification P3 v0.2 ; NOYAU § 3). Représenter la négation d'un atome ou une hiérarchie des relations
  demande toujours une décision et une revue du noyau. Ce n'est pas un prérequis de cette spécification.

## 8. Mise en œuvre et répartition

- **Fil « Lire les libellés Iconclass par principes ».** Écrit `lectures.pl` (§ 2), puis la coordination et l'arbre
  (sa spécification de l'étape 1), puis la table de diathèse (§ 4) comme second incrément, avec le passif réduit pour
  cas d'essai (§ 6). Mesure d'arrêt : celle de sa spécification.
- **Fil « Fixer le sens des mots des libellés ».** Le sens est un site `sens` de la même représentation ; la sélection
  côté texte ordonne les sens selon un rôle établi, sans en éliminer : les restrictions de sélection sont des
  connaissances sur le monde (§ 3.2). Lesk étendu reste aussi une préférence : il classe, il n'élimine rien.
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
