# La portée de la négation et de la modalité (spécification 0.15, 26/12, projet ; I et III implémentés sur branche, en revue)

## 1. Le principe

La négation et la modalité sont des **opérateurs** : un mot ou une construction les déclenche, et elles portent sur un
domaine de l'arbre de dépendances. Le lecteur calcule ce domaine par la grammaire. Le mot déclencheur vient de la
ressource (`docs/LEXIQUE_LECTURE.md`). Chaque assertion du domaine reçoit le qualificatif de l'opérateur, `polarite neg`
ou `modalite M` (`docs/ASSERTIONS.md`). Hors du domaine, rien ne change. Aucun terme nouveau n'est introduit, et le
noyau ne change pas.

**Dans le doute, la modalité et non la négation.** Une assertion niée réfute un code. Une assertion `non_affirme`
n'appuie aucun code établi. Quand le domaine est incertain, le lecteur pose donc `modalite non_affirme`, jamais
`polarite neg` : il ne certifie rien et ne réfute rien à tort. (La 0.1 ajoutait que le référent « reste disponible
pour les candidats » : ce n'est pas le cas en sortie, où le code disparaît, `docs/FIGURATION_ET_MENTION.md` 1.7, § 1.)

**L'absence n'est pas une négation.** Seul ce que le texte nie est nié. Un référent que le texte ne mentionne pas ne
reçoit rien.

## 2. Les constructions

Chaque cas indique ce que la grammaire décide (le domaine) et ce que la ressource apporte (le déclencheur). Les cas
marqués « existant » sont déjà lus ; les autres manquent.

| | Construction | Domaine | Qualificatif |
|---|---|---|---|
| N1 | verbe nié (existant, D8) | l'événement ; l'objet seulement par « pas de », « no », « any » | `neg` ; sinon l'objet est `non_affirme` |
| N2 | **copule niée** : « the dog is not black », « il n'est pas un saint » | la propriété ou l'identité prédiquée | `neg` |
| N3 | **pronom ou quantifieur négatif** : « nothing », « nobody », « none », « rien », « personne », « aucun » pronom | le groupe lui-même ; les exceptions (« sauf », « but », « except ») restent affirmées | `neg` |
| N4 | **coordination négative** : « ni … ni », « neither … nor », « not X but Y », « sans X ni Y » | chaque conjoint nié ; le conjoint introduit par « but », « mais » reste affirmé | `neg` |
| N5 | « sans », « without » + groupe nominal (existant) ; **« sans que » + proposition** | le groupe et ses conjoints ; l'événement de la proposition | `neg` |
| M1 | adverbe ou verbe modal (existant) | l'assertion qu'il modifie et ses compléments | `possible`, `probable`, `traditionnel`, `ancien` |
| M2 | **conditionnel et « si », « if »** (trait `Mood=Cnd`, `mark` si/if) | la proposition conditionnelle et sa principale | `non_affirme` |
| M3 | **verbe d'attitude** : « croire », « supposer », « sembler », « believe », « think », « be said to », « identify as » | sa complétive ou son attribut ; le sujet du verbe reste affirmé | `non_affirme` |
| M4 | **formule de notice** : « présumé », « supposé », « dit » (« portrait dit de X »), « (?) » après un nom | le groupe qualifié | `non_affirme` |
| M5 | « attribué à », « attributed to » | l'attribution, qui porte sur l'histoire de l'œuvre et non sur la scène | `portee histoire` (existant pour certains cas) |

- **Les déclencheurs ouverts** (verbes d'attitude, adjectifs comme « présumé ») sont des classes de la ressource. Elles
  sont tirées de WordNet (par exemple le fichier `verb.cognition` pour M3), avec la règle « tous les sens » : un verbe
  qui a un seul sens hors de la classe ne déclenche rien.
- **Les déclencheurs grammaticaux** (« ni », « nothing », « sans que », le trait `Mood=Cnd`, le point d'interrogation)
  sont des classes grammaticales de la ressource, non closes (`docs/LEXIQUE_LECTURE.md`, § 2).
- **Coréférence.** Un référent affirmé ailleurs dans le texte garde, dans cette autre mention, son affirmation : seule
  l'assertion qui est dans le domaine change.

## 2 bis. Trois principes généraux (0.2)

Les trois principes suivants viennent de cas signalés par un audit externe : « Ce personnage n'est pas saint Georges »
propose 11H(GEORGE) au premier rang, et « Le tableau représente un autre tableau » peut tirer son appui de l'œuvre
décrite. Le fil qui vérifie l'audit les reproduit. Ce qui suit ne dépend pas de ces cas : ce sont des principes de
langue, et ces cas n'en sont que des exemples. Aucune règle n'est écrite avant leur reproduction.

### I. L'identité niée

- **Le principe.** Un groupe nominal en position d'attribut, sous une copule (UD : tête nominale avec un dépendant
  `cop`), ne pose aucun référent nouveau. Il prédique une identité ou une sorte du sujet. La phrase « ce personnage est
  saint Georges » pose l'identité `identique(x, georges)`, et Georges est présent par x. Si la copule est niée (N2),
  l'assertion d'identité reçoit `polarite neg`. Le nom propre n'a alors **aucune mention affirmée** dans cette phrase : il
  n'apporte ni présence ni désignation. Le sujet garde sa figuration : seul l'attribut est dans le domaine.
- **Ce que la grammaire décide.** Le domaine est l'attribut et ses conjoints. « Ce n'est pas saint Georges mais saint
  Michel » suit N4 : Georges est nié, Michel est affirmé. Les particules de focalisation (« pas seulement », « not
  only », « pas uniquement ») inversent la lecture : l'attribut reste affirmé. Elles forment une classe grammaticale
  de la ressource, non close. Une identité seulement supposée (« pris pour saint Georges », « thought to be ») relève de
  M3 : `non_affirme`, sans réfutation.
- **Une identité affirmée n'est pas perdue.** Seule l'assertion qui est dans le domaine change (§ 2, coréférence).
  Dans « saint Georges, qui n'est pas armé, terrasse le dragon », la négation porte sur la propriété, et l'identité de
  Georges reste affirmée. Dans « le saint n'est pas Georges ; Georges est à gauche », la seconde mention affirme
  Georges. Dans le doute sur le rattachement de la négation, l'identité devient `non_affirme`, ni niée ni perdue en
  silence : la sortie la propose sans la certifier.
- **Tests prescrits.** Il faut des paires opposées : affirmée contre niée, niée contre « pas seulement », niée suivie
  d'une seconde mention affirmée, propriété niée de l'individu identifié, et identité supposée. Chaque paire existe en
  français et en anglais. Le code de l'individu doit être établi dans le cas affirmé, absent du premier rang dans le
  cas nié, et proposé sans certification dans le cas supposé.

### II. Le discours rapporté

- **Le principe.** Le contenu d'un acte de dire ou d'écrire relève de la portée `source` : complétive d'un verbe de
  parole, citation entre guillemets, « selon … », « d'après … », « according to ». Le locuteur et le support du texte
  (une banderole, un livre ouvert, une inscription) restent figurés, car on les voit. Seul ce qu'ils disent n'est pas
  posé dans la scène. C'est le statut « mentionné » de `docs/FIGURATION_ET_MENTION.md`, généralisé à toute
  construction de parole, et non à la seule légende.
- **Ce qui le distingue des cas voisins.** Une attitude (« croire », « supposer ») donne `non_affirme`, par M3. Un
  verbe de perception ou de monstration dont le sujet est l'œuvre ou un spectateur figuré (« on voit que », « le
  tableau montre que », « shows that ») garde l'affirmation, parce que c'est une figuration. Une négation dans le
  contenu rapporté (« l'inscription dit qu'il n'est pas roi ») reste dans la portée `source`, et ne réfute rien dans la
  scène.
- **La ressource.** Les verbes de parole et d'écriture forment une classe ouverte, tirée de WordNet
  (`verb.communication`) avec la règle « tous les sens ». Les marques de citation et les prépositions de source sont
  des classes grammaticales.

### III. L'œuvre ou la figure

- **Le principe.** La relation de représentation est récursive. L'œuvre décrite (portée `oeuvre`) représente des
  référents (portée `represente`). L'un d'eux peut être lui-même une œuvre : « un autre tableau », un livre, une
  statue dans la scène. Un atome de contenu ne tire son appui que d'un référent figuré. L'atome `genre` ne le tire que
  de l'œuvre décrite. Une œuvre figurée est un objet de la scène, et jamais l'œuvre décrite.
- **Ce que la grammaire décide.** « Autre », « another », « second » et les déterminants de distinction posent un
  référent **distinct** de son antécédent : il ne peut être coréférent avec l'œuvre décrite. Un groupe nominal objet ou
  sujet de « représente », « montre », « depicts » est figuré, même quand son nom est un nom d'œuvre. Un nom d'œuvre
  sujet de ces verbes, ou en tête de notice, désigne l'œuvre décrite. Dans le doute sur la coréférence, le référent est
  figuré et `non_affirme`, sans appui ni pour le genre ni pour le contenu.
- **Ce que représente l'œuvre figurée.** Ce que montre le tableau figuré est visible dans l'image, mais à un second
  degré. Faut-il écrire ce contenu avec la portée `represente` ou avec une portée imbriquée ? La question touche le
  langage des assertions, et elle reste ouverte. Elle sera formulée avec ses options si un cas mesuré l'exige. En
  attendant, ce contenu n'appuie aucun code établi.
- **Lien avec la 1.6 de la figuration.** Les règles F1 et F3 reconnaissent l'œuvre et ne font que retirer. Le
  principe III porte sur l'autre sens : il interdit que l'œuvre décrite fournisse l'appui d'un atome de contenu, et
  qu'un objet figuré fournisse celui du genre. Le noyau sépare déjà ces deux appuis (`satisfaction.pl`, `appui_core`).
  Si le cas de l'audit se reproduit, le défaut est dans la lecture (coréférence ou portée) ou dans la définition
  compilée, et non dans le noyau. La reproduction le dira.

### Mise en œuvre de I et III (0.5, d'après le diagnostic et deux relectures du 26/12)

**Ce paragraphe remplace**, pour I et III, les phrases et les tests des principes I et III ci-dessus qui le
contredisent : `polarite neg` de l'identité, proposition sans certification, identité supposée. L'identité supposée
(M3) n'est pas mise en œuvre, et aucun test n'attend une proposition sans certification, que le moteur ne produit pas pour une assertion `non_affirme`. Ne sont pas non plus mis en œuvre : l'œuvre désignée par un nom en tête de notice, et le doute de coréférence entre l'œuvre et un objet figuré.

**Constat.** Les cas de l'audit sont reproduits sur main b5d2d08 (`/mnt/project-files/verif_audit_astra_2612/`). Le
diagnostic établit que la cause n'est pas dans le noyau. En description, l'entité de Georges reçoit `pos`, `affirme` et
`represente`, et la négation ne l'atteint jamais. Le sujet « the painting » de « depicts » reçoit la portée par défaut
`represente`. Les arbres réels ne suivent pas la forme attendue : « n'est pas saint Georges » donne saint en VERB, est
en `aux:pass` et Georges en `xcomp`, et « is not Saint George » donne Saint en ADJ et George en `obj`. Un défaut
antérieur apparaît aussi : la règle `coref` de la copule ignore `case`, et relie le dragon à Georges dans « The dragon
is behind Saint George ».

**Activation.** Deux options de sûreté du lecteur, désactivées par défaut : `OEDIPAMAAS_SURETE=identites` et
`OEDIPAMAAS_SURETE=oeuvre_sujet`. Elles figurent dans `versions.reglages`, et aucune trace n'est ajoutée. L'activation
par défaut se décide après la mesure, dans une PR à part. Les règles qui retirent (I-b, III, I-e) relèvent des
conditions de la figuration 1.7 (I-RETRAIT, I-REFUTATION avec les hypothèses de doute). **I-a et I-c ajoutent des
appuis** : I-RETRAIT ne s'applique pas à elles, et la mesure compte leurs ajouts.

**Les ressources** (`docs/LEXIQUE_LECTURE.md` 1.4). Les classes grammaticales `copule` (être, be), `focalisation`
(seulement, uniquement, only, just, merely) et `correction` (mais, but), ainsi que `negation_composee` (longer, dans « no longer ») et `adverbe_de_lieu` (derrière, devant, près, loin, behind, beside, near, far), entrent dans `k/lecture_lexique.pl`. Elles ne
sont pas déclarées closes. Une classe qui sert à ajouter un appui (`copule`) n'en ajoute que dans la construction
définie ici, et la mesure compte ces ajouts. Le test d'inventaire exact du lexique est étendu à ces mots, et à eux
seuls. `titre/1` et `verbe_de_figuration/1` restent dans le moteur à cette étape. C'est déclaré : leur déplacement
suivra, comme à l'étape A.

**I. L'identité (option `identites`).**
- **Le groupe de désignation.** C'est la grappe d'un nom propre (`dans_grappe/2`), augmentée de tout titre
  (`titre/1`), quelle que soit la catégorie que l'analyseur lui donne, et de tout nom commun (`NOUN`), qui la gouverne
  ou qu'elle gouverne par `flat`, `flat:name`, `appos`, `obj` ou `xcomp`. Par `compound` et `amod`, le lien n'entre dans
  le groupe que si le nom propre est la tête. Le nom propre épithète d'un nom commun (« not a Saint George statue »,
  « not a Rubens painting ») est hors de I. Un nom propre seul est un groupe (« This is
  not George »). Un nom commun sans nom propre n'en est pas un : I-d s'applique. P est le jeton du groupe dont la tête
  est hors du groupe.
- **L'attribut.** Le groupe est attribut si P a un `nsubj` ou un `nsubj:pass`, et l'une de ces deux marques : un
  `cop` de la classe `copule`, ou, **seulement si P est un titre ou un nom commun du groupe**, un `aux`, `aux:pass` ou
  `aux:tense` de la classe `copule`. Cette seconde condition écarte le vrai passif (« est représenté »). Le groupe
  **n'est pas** attribut si P a un dépendant `case` (« est derrière saint Georges », « n'est pas avec saint Georges »,
  « is not by Saint Luke ») ou un `advmod` de la classe `adverbe_de_lieu`. Les autres `advmod` ne l'empêchent pas d'être attribut : ils comptent dans les conditions de I-a, et non pour I-b.
- **Le sujet et les conjoints.** Le sujet est l'entité du `nsubj` ou du `nsubj:pass` de P. Un relatif est résolu par
  `referent/4`. Si le sujet n'a pas d'entité, ce qui est le cas d'un pronom, aucune coréférence n'est émise, mais I-b
  s'applique quand même. Les conjoints sont les `conj` de P ou d'un jeton du groupe **qui n'ont ni `nsubj` ni `nsubj:pass` propres,
  ni `cop` propre** (0.12). Un `conj` qui a son propre sujet ou sa propre copule est une proposition coordonnée
  (« …, son compagnon est saint Michel », « and the woman is Saint Margaret ») : il n'appartient pas au groupe, I-b ne
  le touche pas, et il est lu comme un prédicat à part, avec son propre sujet, selon I-a, I-b ou la lecture actuelle.
  Un `conj` qui a sa propre copule mais pas de sujet partage celui de P (« is not Saint George and is not Saint
  Michael », « n'est pas saint Georges mais est saint Michel ») : il est lu de même comme un prédicat à part, avec le
  sujet de P (0.13). Un membre du groupe qui porte sa propre négation (« saint Georges, pas saint Michel ») ne reçoit
  aucune coréférence, ni de I-a ni de la règle existante de l'apposition, et ses entités sont `non_affirme` (0.13).
  Limites déclarées : un sujet pronominal à complément (« Aucun des personnages ») et une négation analysée en `cc`
  hors de la classe `negation_cc` ne sont pas couverts.
  **Héritage et conjoints non affirmés (0.14, d'après la seconde revue du code).** (1) Un prédicat coordonné qui
  partage le sujet hérite des marques non affirmatives de P : un `aux` modal, un `mark`, un trait `Mood=Cnd` ou
  `Mood=Sub` de P ou de sa copule, ou une modalité autre que `affirme` déjà posée sur P, empêchent I-a pour le prédicat
  coordonné comme pour P (« This figure may not be Saint George but be Saint Michael », « If it is not Saint George but
  is Saint Michael » : aucune coréférence). Les conditions de I-a se vérifient donc sur P **et** sur le prédicat
  coordonné. (2) Un conjoint du groupe qui porte lui-même un `advmod` de la classe `modal_adv`, ou une marque
  non affirmative propre (« and perhaps Saint Michael »), n'est pas un groupe affirmé : il ne reçoit aucune
  coréférence, ne compte pas parmi les groupes affirmés coordonnés, et ses entités reçoivent `modalite non_affirme`
  (jamais `polarite neg`). P garde la coréférence si rien d'autre ne l'en empêche. (3) Un nom (`NOUN` ou `PROPN`)
  rattaché à un jeton du groupe par `acl`, `appos` ou `conj`, et qui porte lui-même un `advmod` de la classe
  `negation_adv` sans particule de `focalisation` (« C'est saint Georges, pas saint Michel », analysé en `acl`), est un
  membre nié du groupe : aucune coréférence, entités `non_affirme`. La règle (3) vaut pour tout groupe de
  désignation, attribut ou non (« Le tableau représente saint Georges, pas saint Michel » : aucune coréférence entre
  Georges et Michel, Michel `non_affirme`) (0.15). (4) Un groupe dont un conjoint est introduit par un mot de la classe
  `alternative_cc` (« saint Georges ou peut-être saint Michel », « Saint George or Saint Michael ») ne pose aucune
  identité : aucune coréférence pour aucun de ses membres (0.15). Les règles ne valent que sous l'option. Limites
  déclarées : une négation rattachée en `advcl` (« Cette figure…, pas saint Michel »), un modal dans une apposition
  (« , perhaps Saint Michael »), « Saint Georges, pas saint Michel » sans copule et « not Saint Michael » analysé en `cc`, une disjonction entre prédicats (« ou est saint Michel », « or it is Saint Michael ») et « et non saint Michel » ; « plus », membre de `negation_adv`, est lu comme négation dans un comparatif (« plus martyr que
  soldat ») ; un membre nié rattaché en `obl` (« jamais saint Michel ») reste affirmé, comme sur main ; la règle (4)
  retire aussi la coréférence interne d'un membre (« le roi David ou Salomon »), perte acceptée par prudence.
  Un conjoint qui porte lui-même un mot de négation de I-b (« but not Saint Michael either ») est nié comme le groupe,
  même s'il est introduit par un mot de `correction`. La coréférence ne vise jamais
  qu'un seul groupe. Elle n'est pas émise si le sujet est pluriel ou coordonné, ni si plusieurs groupes affirmés sont
  coordonnés.
- **I-a, l'attribut affirmé.** Le lecteur émet `coref(sujet, groupe)` dans les deux langues, à six conditions. Le sujet n'a lui-même aucun `det` de la classe `negation_det` (« Aucun personnage n'est saint
  Georges ») : dans ce cas, aucune coréférence n'est émise et I-b s'applique au groupe (0.12). P n'a aucun `advmod` hors « ne », `focalisation`, et un mot de négation que I-b n'a pas retenu parce qu'une particule de focalisation l'accompagne (« pas seulement »). Il n'a aucun `cc` ni `det` de négation. Ni P ni sa copule n'ont d'`aux`
  modal, de `mark` ou de trait `Mood=Cnd` ou `Mood=Sub`. Aucune modalité autre que `affirme` n'est déjà posée. La
  phrase n'est pas interrogative. Le groupe n'est pas dans le domaine d'une négation (I-b). Dans tous les autres cas
  (« serait saint Georges », « no longer », « ni … ni »), I-a ne s'applique pas, et la lecture actuelle reste, sauf si
  I-b s'applique.
- **I-b, l'attribut nié.** P, ou sa copule, a un `advmod` de la classe `negation_adv`, un `cc` de `negation_cc`, un `det` de `negation_det`, ou la tournure « no longer » (un `advmod` de la classe `negation_composee` qui a « no » pour dépendant). Ce prédicat est propre à I, et `nie_jeton/4` n'est pas modifié. Un autre adverbe à côté de la négation (« pas vraiment », « not actually », « certainly not », « pas forcément ») ne l'empêche pas. Aucun jeton de la classe `focalisation` ne précède ni ne suit immédiatement le mot de
  négation. Dans ce cas, toutes les entités des jetons du groupe (« le roi David » en a deux), leurs noms et leurs propriétés reçoivent `modalite non_affirme`, et non `polarite neg`. I-b n'écrit que la modalité et ne change aucune polarité : une assertion déjà niée le reste. Le texte dit que la figure n'est pas Georges, pas que Georges est absent de l'image : nier l'entité
  réfuterait à tort un code appuyé ailleurs. Aucune modalité déjà posée autre que `affirme` n'est écrasée. Aucune
  coréférence n'est émise, y compris par la règle existante de la copule. Le conjoint introduit par un mot de la classe
  `correction` (« mais saint Michel », « but Saint Michael »), et qui ne porte pas de négation propre, est affirmé, et c'est lui qui reçoit la coréférence. Pour lui, les conditions 1, 2 et 6 de I-a, qui portent sur la négation de P, ne s'appliquent pas ; les conditions 3, 4 et 5, et celles du sujet, restent. Les autres conjoints suivent le groupe nié.
- **I-c, le sujet d'une copule.** Quand le groupe est attribut, le sujet garde ses qualificatifs : une copule n'est
  pas un verbe nié au sens d'`argument_d_un_verbe_nie/2`. Cela ne vaut que pour la copule ainsi définie. Le passif nié
  d'un vrai verbe ne change pas : « saint Georges n'est pas peint ici » reste `non_affirme`, et « saint Georges n'est pas
  armé » aussi. Cette dernière phrase est une perte déclarée, hors de I.
- **I-d, la sorte.** « n'est pas un saint » ne change pas : le `coref` reste, l'entité prédicative est niée, et le noyau
  lit la négation prédicative (`predicative/2`). Si l'on retirait le `coref`, l'entité niée resterait seule dans sa
  classe, et cela voudrait dire « aucun saint ».
- **I-e, le titre.** Quand le groupe est attribut, le titre ne produit ni propriété, ni événement, ni rôle sur aucune
  entité (« saint » lu `propriete(personnage, saint)` ou `evenement(saindre)`).
- **Hors de I.** La propriété adjectivale niée (« this lion is not black », N2), « il ne s'agit pas de saint Georges »,
  « cannot be identified as », le passif nié d'un vrai verbe, et l'identité supposée (M3).
- **La défaillance de la coréférence existante avec `case`.** Sous l'option, aucune coréférence n'est émise pour un
  prédicat dont un jeton du groupe a un `case` ou un `advmod` de la classe `adverbe_de_lieu` (0.9). Les deux marquent
  un lieu, et non une identité. L'analyseur lit parfois « derrière » comme un adverbe, et c'est le même défaut. Un `case` intérieur au nom propre ne
  compte pas (0.10). C'est celui d'un jeton de nom propre (`PROPN`) que la grappe rattache par `nmod` à un autre jeton de nom
  propre de la grappe, comme « de » dans « Antoine de Padoue » : il fait partie du nom, et non du lien entre le groupe
  et la phrase (0.11). Un nom commun à une extrémité suffit à garder l'effet du `case` : dans « le saint derrière
  Georges », « saint » est un nom commun, et la phrase situe, sans identifier. Limite déclarée : un `nmod` de lieu
  entre deux noms propres mal découpés par l'analyseur serait pris pour une particule du nom. La même
  règle vaut pour la condition « P a un `case` » de « L'attribut ». Sans l'option, le défaut reste, et il est signalé à part.

**III. L'œuvre sujet (option `oeuvre_sujet`).**
- **La règle.** Elle vaut dans tous les genres, après l'ancrage. Elle porte sur le sujet actif (`nsubj`, pas
  `nsubj:pass`, et chacun de ses `conj` : « la gravure et le dessin représentent un lion », 0.12) d'un verbe de `verbe_de_figuration/1` qui a un objet, sans condition de destinataire (0.7, ci-dessous). L'objet est ici un `obj`, un `xcomp` nominal (« représente à droite un lion »), ou, sous un verbe nié,
  un `obl:arg` introduit par un mot de la classe `partitif` (« de », « d' », 0.12). Si la tête du sujet a un sens dans la classe `support_ou_representation` du K
  (celle de F1), n'est pas une personne nommée et **n'a aucun sens de personne** (`noun.person`, ce qui exclut
  « figure » et « model »), alors l'entité du sujet, son nom et ses propriétés non niées passent de `represente` à
  `non_ancre`. La règle s'applique que le verbe soit nié ou non. En français, WOLF ne donne à « figure » aucun sens de personne : « une figure montre un livre » passe donc à `non_ancre`, perte déclarée. La garde ne couvre pas non plus « image », « relief », « poster » ; « estampe », « vitrail », « planche », « miniature », « affiche », « œuvre » et « work » ne sont pas dans la classe, et la règle ne les voit pas. Elle ne réécrit aucune assertion niée, hors du partitif ci-dessous, et elle n'écrit
  jamais `oeuvre` : le genre ne vient que de ce que pose le lecteur de base (figuration 1.5).
- **Le partitif nié.** Sous l'option seulement, `presence_niee/2` lit l'`obl:arg` introduit par « de » sous un verbe
  nié comme l'objet nié (N1), et ne nie plus le sujet. C'est une **correction de la lecture de base**, non une règle de retrait : le texte ne dit pas qu'il n'y a pas de tableau. Elle n'est permise que si III s'applique à ce sujet, qui passe alors de nié à `non_ancre`, sans aucun appui. Sinon, la lecture actuelle reste : aucun sujet ne passe d'une assertion niée à un appui positif. Pour ce seul sujet, I-REFUTATION ne s'applique pas : la réfutation tirée de sa négation disparaît (48C514 cesse d'être contredit dans « le tableau ne représente pas de lion ») sans qu'aucun appui apparaisse, et la mesure compte ces disparitions (décision de l'orchestrateur du 26/12, sur la seconde relecture).
- **Hors de III.** Les sujets relatifs (« la gravure, qui représente un lion ») et les participes (« Gravure
  représentant un lion ») gardent leur appui. C'est une perte déclarée, à traiter ensuite. Une œuvre figurée sujet
  (« the painting on the wall shows a ship ») perd son appui de contenu. Le contenu qu'elle montre garde le sien. La
  mesure compte cette perte.
- **La distinction.** Aucune règle nouvelle : un test fixe qu'aucun `coref` ne relie le sujet et l'objet de « depicts
  another painting » / « représente un autre tableau ».

**Décisions de l'implémentation (0.6, 26/12, sur les escalades de l'implémenteur et du testeur).**
- **Les marques de l'attribut se cherchent sur tout le groupe.** Le `nsubj`, la copule et la négation peuvent porter
  sur n'importe quel jeton du groupe, et pas seulement sur P. Dans « n'est pas vraiment saint Georges », UDPipe prend
  Georges pour racine et rattache le sujet, la copule et « pas » à « saint », son `amod`. Le groupe est l'unité
  prédicative, et c'est sur lui que se lit la construction.
- **Destinataire, pour III seulement (0.7).** III ne tient plus compte du destinataire. Sa condition sert à écarter une
  figure qui agit (« elle lui montre le livre »). Or, pour III, ce sont la classe du K et la garde de personne qui
  écartent les figures. L'analyseur donne parfois `obl:arg` à « à droite » ou « à l'arrière-plan », et le prendre pour
  un destinataire bloquait III à tort. `sujet_d_une_figuration/2` ne change pas pour ses autres appelants.
- **Les exclusions et les conditions de I-a se lisent aussi sur tout le groupe** (0.7) : `case`, adverbe de lieu,
  `advmod`, modalité, `mark`. Sur P seul, « n'est pas derrière saint Georges » retirait Georges.
- **I-b ne touche aucune assertion de `polarite neg`.** Le noyau ne réfute que par une assertion `affirme` : écrire
  `non_affirme` sur une assertion niée retirerait une réfutation. Une assertion déjà niée garde donc sa modalité. C'est
  la règle de la figuration 1.5.
- **I-e ne touche pas une assertion niée (0.8).** La propriété ou l'événement tiré du titre disparaît quand il est
  affirmé. Nié (« saint » nié sur le personnage), il reste, comme toute assertion niée sous I-b. La 0.6 l'exemptait
  d'I-REFUTATION sans le soumettre à personne. Cette exemption est retirée (contre-vérification de la PR #154), et la
  propriété d'inclusion des réfutations vaut donc pour I-e.
- **Les classes grammaticales n'ont pas de provenance par entrée** (`mot_grammatical/3`). Leur déclaration
  (`classe_grammaticale/3`) suffit, et un commentaire du module renvoie à la présente spécification.
- **Le chemin historique (0.7).** Les deux options ne valent que sur le chemin du noyau. Sur le chemin historique, elles
  sont sans effet. `versions.reglages.surete` reporte la valeur d'`OEDIPAMAAS_SURETE` comme aujourd'hui, et le
  protocole ne change pas : aucun champ nouveau, et `protocole.pl` n'est pas touché. La présente spécification et
  l'aide de la commande le disent.
- **Les tests.** Le test du partitif s'écrit sur ce qui se voit : le tableau n'est pas nié, et 48C514 est absent. Un
  cas dont la précondition ne tient pas (le code ne sort pas déjà sans l'option, comme « neither … nor ») est
  déclaré « sans objet » et ne compte pas comme réussi. Une attente prescrite ne se modifie pas d'après une sortie observée (0.8). « … but Saint Michael » garde l'attente
  prescrite, qui veut Michel présent. L'échec en anglais, dû à l'analyse, est une **limite déclarée**. Les tests de ce cas, assertions et codes, restent,
  marqués « échec connu » (`fixme` de plunit), et leur but échoue vraiment quand l'attente n'est pas tenue : il est visible dans le compte rendu et ne fige pas la lecture actuelle.
  « Saint Georges n'est pas armé » est hors de I, et aucun test ne fige sa lecture.

**La notice (question du coordinateur).** En notice, « Ce personnage est saint Georges » ne donne rien. C'est l'effet
de l'ancrage v1 en vigueur. La décision Q-R2 (b) de la propriétaire, du 19/12, pose « portée `non_ancre` par défaut,
avec traitement progressif des assertions selon leur portée ». La liste des ancres en vigueur (un verbe de
représentation, un cadre, « visible »…) vient de la lecture que l'orchestrateur a faite de cette décision
(`docs/REGISTRE_DECISIONS.md`, glose), et non de la décision elle-même. Un démonstratif ne figure pas dans cette liste.
La question de l'ancrage déictique (« ce personnage », « this figure ») n'a jamais été posée : elle reste ouverte. Y
répondre demanderait une règle d'ancrage nouvelle. Celle-ci changerait la précision et le rappel des notices, et il
faudrait dire quels noms sont déictiques (« cet artiste » ne l'est pas). Elle relève donc d'un arbitrage, et elle n'est
pas implémentée ici. Les options à soumettre à la propriétaire sont les suivantes.
- (a) Garder l'ancrage v1. Un démonstratif n'ancre rien.
- (b) Ancrer un groupe démonstratif dont la tête est un nom de figure, tiré d'une classe de la ressource : « ce
  personnage », « this figure », mais pas « cet artiste ». La mesure, faite sur des notices, compterait les codes
  ajoutés et leur justesse.
- (c) Ne pas trancher avant la mesure de (b) sous une option désactivée.

L'orchestrateur recommande (c). En revanche, l'asymétrie de « Le personnage représenté est saint Georges », proposé en anglais
mais pas en français, est une perte, et I-a la corrige.

**Tests prescrits.** Ils sont écrits par un autre agent que l'implémenteur, sur des phrases construites, en français et
en anglais, avec et sans l'option.
- **I, témoins positifs.**
  - « Ce personnage est saint Georges » et « This figure is Saint George », en description : 11H(GEORGE) au premier
    rang, avec et sans l'option.
  - « Le personnage représenté est saint Georges », en notice : Georges proposé avec l'option, dans les deux langues
    (I-a).
  - « n'est pas seulement saint Georges » et « not only Saint George » : Georges présent.
  - « … n'est pas saint Georges mais saint Michel » : Michel présent.
  - La négative suivie de « saint Georges est à gauche » : Georges présent, sans réfutation.
- **I, cas niés.**
  - « Ce personnage n'est pas saint Georges », « This figure is not Saint George », « This is not George » et « Ce
    personnage n'est pas le roi David », avec l'option : le code de l'individu est absent du premier rang.
  - « n'est ni saint Georges ni saint Michel » : les deux sont absents.
- **I, cas laissés à la lecture actuelle.**
  - « serait saint Georges » : aucun `coref` ajouté par I-a.
- **I, négation avec un autre adverbe.** « This figure is no longer Saint George », « n'est pas vraiment saint
  Georges », « is not actually Saint George » : le code est absent avec l'option.
- **I, prépositions.** « Le dragon est derrière saint Georges », « Le dragon n'est pas avec saint Georges », « The lion
  is not with Saint Jerome » : avec l'option, aucun `coref` entre le sujet et le saint, et le saint reste affirmé.
- **I, sorte.** « n'est pas un saint » : sortie inchangée (I-d).
- **I, titre.** Sous l'option, aucune propriété ni aucun événement tiré du titre quand le groupe est attribut (I-e).
- **III, œuvre.**
  - « The painting depicts another painting » : aucune preuve de 48C514 ne cite le jeton de l'œuvre, mais 48C514 reste
    appuyé par l'objet. Aucun `coref` ne relie les deux.
  - « The painting does not depict a lion » : plus aucun 48C514.
  - « Le tableau ne représente pas de lion » : aucun 48C514, et le tableau n'est ni nié ni appuyant.
  - « Le tableau représente à droite un lion » : le tableau n'est cité dans aucune preuve.
- **III, figures.** « The figure on the left shows a book » : la figure garde son appui. En français, la perte est déclarée, et un test la fixe.
- **Non-régression.** Sans les options, les sorties sont identiques à main hors `versions`.
- **Conditions des tests.** Les tests sur les codes emploient le K de production, passe 1. « Au premier rang » veut
  dire `usage.rang` 1. Chaque cas nié vérifie d'abord que la phrase propose le code sans l'option, pour ne pas passer à
  vide. Les règles sont aussi testées sur les assertions (`coref`, `modalite`), qui ne dépendent pas du K.
- **Propriétés.** On prend les deux options ensemble. Les appuis d'après, regroupés par classe de coréférence, sont
  inclus dans la réunion de ceux d'avant et des **ajouts attendus** de I-a et de I-c, que le test écrit phrase par
  phrase. Sur les phrases où ni I-a ni I-c ne s'applique, l'inclusion est stricte. Les réfutations et les hypothèses de
  doute d'avant sont incluses dans celles d'après, sauf celles que porte le sujet d'un partitif nié corrigé.

### Mesure de ces principes

On les mesure sur la série commune de cas opposés du chantier « chemin complet » : rôles inversés, négation, œuvre ou
figure. On ajoute un lot de notices neuves de la réserve, tirées par un repère de surface (copule niée, verbe de
parole, nom d'œuvre objet de « représente »). Le critère est fixé avant la mesure, sur le modèle de C1 à C6.

## 3. Ce qui reste hors de cette version

- La portée d'une négation sur plusieurs propositions coordonnées qui partagent un argument (« he neither eats nor
  drinks the wine ») au-delà de N4.
- Les quantifieurs qui ne sont pas négatifs (« few », « peu de ») et la négation de second ordre (« not without »).
- Si un de ces cas se révèle fréquent, il pourrait demander d'étendre le noyau, par exemple avec une portée sur un
  ensemble d'assertions. On le dira alors avec ses options.

## 4. Mesure

**Depuis le 31/12**, toute nouvelle mesure de ces règles suit les conventions et le critère de
`docs/PERIMETRES_INDEXATION.md`. La mesure du 30/12 garde le sien.

On ne mesure une construction que lorsqu'une règle l'implémente. Pour chacune :
- un lot ciblé de notices de développement neuves, tirées du corpus de la campagne B hors des textes déjà mesurés, et
  sélectionnées par un repère de surface ;
- les codes qui changent, jugés à l'aveugle (jugements par modèle) ;
- un critère fixé avant la mesure, sur le modèle de `docs/FIGURATION_ET_MENTION.md`, § 5 : justes perdus, faux
  retirés, codes ajoutés, avec un seuil par langue.

Les repères comptés grossièrement le 26/12 sur les 4 000 textes de la campagne B, pour fixer l'ordre de travail :
- en anglais : « probably » ou « perhaps » dans 16 % des textes, « not » ou « no » dans 16 %, « if », « would », « may »
  dans 21 % (avec des faux positifs : le mois de mai, le numéro) ;
- en français : « sans » dans 6 %, « ? » dans 4 %, « ne … pas » dans 3 %, « attribué » dans 2 %.

## Historique

- 0.15 (28/12) : règle (3) pour tout groupe de désignation ; groupe disjonctif sans coréférence ; limites déclarées.
- 0.14 (27/12) : héritage des marques non affirmatives par le prédicat coordonné ; conjoint modal non affirmé ; membre nié en `acl`, `appos` ou `conj` ; points de la seconde revue levés.
- 0.13 (27/12) : prédicat coordonné sans sujet propre lu avec le sujet de P ; membre du groupe nié sans coréférence ; limites déclarées.
- 0.12 (27/12, revue du code) : une proposition coordonnée (avec son sujet ou sa copule) n'est pas un conjoint de l'attribut ; conjoint nié après « mais » nié ; sujet à déterminant négatif sans coréférence ; III étendu aux conjoints du sujet ; classes `partitif` et `auxiliaire_du_temps`.
- 0.11 (27/12) : la particule intérieure exige deux jetons de nom propre (« le saint derrière Georges » sans coréférence).
- 0.10 (27/12) : `case` intérieur au nom propre (« Antoine de Padoue ») sans effet ; « but Saint Michael » : échec connu aux deux niveaux, assertions et codes.
- 0.9 (27/12) : sous `identites`, la coréférence existante est aussi supprimée devant un adverbe de lieu.
- 0.8 (26/12, contre-vérification de la PR #154) : exemption de I-e retirée ; « but Saint Michael » garde l'attente prescrite (échec connu, déclaré) ; renvoi au destinataire aligné.
- 0.7 (26/12, implémentation) : III sans condition de destinataire ; exclusions et conditions de I-a lues sur tout le groupe ; aucun champ de protocole nouveau pour le chemin historique.
- 0.6 (26/12, implémentation) : marques de l'attribut sur tout le groupe ; destinataire limité à `obl:arg` pour III ; I-b ne touche pas les assertions niées ; I-e correction de la lecture de base ; classes sans provenance par entrée ; options sans effet sur le chemin historique ; tests sans objet déclarés.
- 0.5 (26/12, seconde relecture) : I-b défini par ses classes (« no longer » compris), adverbes autres que de lieu admis ; entités multiples du groupe ; polarité jamais changée ; conjoint de « mais » ; partitif nié déclaré correction de la lecture de base, sans I-REFUTATION pour ce sujet ; « figure » en français, perte déclarée ; propriétés avec ajouts attendus ; K de production pour les tests.
- 0.4 (26/12, relecture indépendante) : groupe de désignation défini, `case` et compléments exclus, I-a restreint à l'affirmative simple, I-b sur toute négation lue, I-c limité à la copule, I-e (titre), III étendu au `xcomp` et au partitif sous condition, garde des noms de personne ; classes `copule`, `focalisation`, `correction` ; contradictions avec 0.2 levées.
- 0.3 (26/12) : mise en œuvre de I et III d'après le diagnostic ; options de sûreté `identites` et `oeuvre_sujet` ; `non_affirme` et non `neg` pour l'identité niée ; notice : effet de l'ancrage v1 (Q-R2 et sa glose), ancrage déictique laissé à un arbitrage.
- 0.2 (26/12) : identité niée, discours rapporté, œuvre ou figure (principes I à III), avant toute implémentation et avant la reproduction des cas de l'audit.
- 0.1 (26/12) : projet, avant toute implémentation.
