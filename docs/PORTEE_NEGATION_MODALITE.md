# La portée de la négation et de la modalité (spécification 0.2, 26/12, projet)

## 1. Le principe

La négation et la modalité sont des **opérateurs** : un mot ou une construction les déclenche, et elles portent sur un
domaine de l'arbre de dépendances. Le lecteur calcule ce domaine par la grammaire. Le mot déclencheur vient de la
ressource (`docs/LEXIQUE_LECTURE.md`). Chaque assertion du domaine reçoit le qualificatif de l'opérateur, `polarite neg`
ou `modalite M` (`docs/ASSERTIONS.md`). Hors du domaine, rien ne change. Aucun terme nouveau n'est introduit, et le
noyau ne change pas.

**Dans le doute, la modalité et non la négation.** Une assertion niée réfute un code. Une assertion `non_affirme`
n'appuie aucun code établi et reste disponible pour les candidats. Quand le domaine est incertain, le lecteur pose
donc `modalite non_affirme`, jamais `polarite neg` : il propose sans certifier, et ne réfute rien à tort.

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

- 0.2 (26/12) : identité niée, discours rapporté, œuvre ou figure (principes I à III), avant toute implémentation et avant la reproduction des cas de l'audit.
- 0.1 (26/12) : projet, avant toute implémentation.
