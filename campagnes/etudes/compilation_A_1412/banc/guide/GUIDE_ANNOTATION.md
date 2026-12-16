# Le guide d'annotation du banc indépendant des définitions Iconclass (version 1, 15/12)

**Journal des versions.**
- **Version 1 (15/12).** Première version, écrite avant toute annotation, d'après le protocole du banc et la
  typologie de l'étude. Elle intègre, toujours avant toute annotation, les décisions de l'orchestrateur du 15/12 (dont
  la fonction `paire_lexicalisee`, 4.7), consignées dans un document qui n'est pas pour les annotateurs. Ces deux documents ne sont pas pour les annotateurs : ce guide, le schéma de la fiche
  (`fiche.schema.json`) et les fiches exemplaires (`exemples/`) suffisent, et vous ne lisez rien d'autre.

**La règle de révision.** Ce guide ne se révise que d'après la partition de **développement** : un accord trop bas, une
lacune constatée par les annotateurs ou par l'arbitre. Chaque révision change le numéro de version, et chaque fiche
porte le numéro du guide qu'elle applique (`version_guide`). Rien de ce qui vient de la partition scellée ne sert à
réviser le guide.

**Ce qu'on juge :** ce que dit le libellé d'une notation Iconclass, dans une langue, pour un lecteur compétent qui le
lit avec sa hiérarchie. C'est la **lecture fidèle** Φ du libellé : ce qu'une image doit montrer pour que le libellé
s'y applique.

**Ce qu'on ne juge pas :**
- ce qu'un programme ferait de ce libellé ;
- ce qu'une ressource lexicale (WordNet, un dictionnaire) permettrait de démontrer ;
- si la notation est bien choisie, ou bien faite.

---

## 1. Ce que vous voyez, ce que vous ne consultez pas

**Votre feuille.** Pour chaque unité (une notation dans une langue, `en` ou `fr`), elle donne :
- la notation et la langue de l'unité ;
- le **libellé** de l'unité ;
- le libellé de l'**autre langue** (ou son absence) ;
- le **parent** : sa notation, ses libellés dans les deux langues ;
- les **sœurs** (les autres enfants du même parent) et les **enfants**, avec leurs libellés dans les deux langues ;
- les **mots-clés** d'Iconclass de la notation, dans les deux langues ;
- les **notes** d'Iconclass, s'il y en a.

**Vous consultez seulement :** votre feuille, ce guide, le schéma de la fiche, les fiches exemplaires, et vos propres
fiches déjà écrites.

**Vous ne consultez pas :**
- le code du projet, ses index, ses bases, ses fichiers de mesure, ni aucun autre fichier ;
- une ressource lexicale, un dictionnaire, une encyclopédie, un moteur de recherche ;
- la hiérarchie au-delà de votre feuille (les grands-parents, les cousins) ;
- les fiches d'un autre annotateur, ni celles de l'arbitre.

Vous ne voyez rien d'autre que la feuille : aucune requête produite par un programme, aucun résultat, aucun classement
de l'unité. Ne cherchez pas à les deviner.

**Ce que vous savez :** la langue (l'anglais, le français), le sens ordinaire des mots et des constructions, les
inclusions et les incompatibilités analytiques (« une moniale est une religieuse », « un parrain n'est pas une
marraine »). Un savoir encyclopédique ou iconographique (qui est Scylla, ce que montre d'ordinaire une scène) peut vous
suggérer une lecture ; il ne suffit jamais à en **exclure** une (§ 8).

---

## 2. La démarche, unité par unité

1. Lisez toute la feuille avant d'écrire.
2. **Repérez les constructions** du libellé : chaque coordination, et chaque construction voisine (§ 3, § 4). Donnez
   à chacune sa fonction et son étendue.
3. **Envisagez les lectures** : pour chaque construction dont la fonction n'est pas évidente, les fonctions plausibles
   a priori ; pour chaque portée ou rattachement douteux, les valeurs plausibles.
4. **Écartez** chaque lecture qu'une source de la feuille exclut, en citant la source (§ 8).
5. **Écrivez Φ** pour chaque lecture qui reste (§ 5), et **marquez** chaque élément `difference` ou `non_distinctif`
   (§ 6).
6. **Jugez la représentabilité** de chaque lecture dans le langage des requêtes (§ 7).
7. Donnez l'**ambiguïté**, la **confiance** et un **commentaire** court (§ 8, § 9).
8. Contrôlez la fiche avec le schéma (§ 10).

Une unité qui n'a aucune construction (une classe simple, « lion » ; une scène simple, « David beheads Goliath ») a une
liste de constructions vide ; Φ s'écrit quand même.

---

## 3. Les onze fonctions de la coordination

Pour chacune : le sens, les critères de reconnaissance, les contre-indices (ce qui doit vous faire douter ou
choisir une autre fonction), et la façon de l'écrire dans Φ. Les identifiants entre parenthèses sont les valeurs du
champ `fonctions`.

Une construction a **une** fonction. Elle en a plusieurs seulement quand l'unité est intrinsèquement ambiguë sur ce
point (§ 8) : on donne alors toutes les fonctions admissibles, et chaque lecture dit la sienne dans `choix`.

### 3.1 Énumération taxonomique (`enumeration`)

- **Sens.** Chaque terme est une espèce que la notation couvre. Une figure qui relève d'un seul terme suffit.
  « monks and nuns », « hearth and stove », « beasts of prey: lion ».
- **Reconnaissance.**
  - Chaque terme est un groupe nominal nu : ni possessif, ni « as », ni verbe, ni « with », ni « of » entre les termes.
  - Les têtes sont des espèces d'un même genre proche, ou du genre que nomme le parent.
  - Les enfants reprennent les termes un à un (11P3152 : 11P31521 « monk(s), friar(s) », 11P31522 « nun(s) »).
  - Les mots-clés listent les termes séparément.
  - L'autre langue énumère aussi.
- **Contre-indices.**
  - L'autre langue n'a qu'un mot (41B111 « flint and steel », en français « briquet » : un seul objet).
  - Une paire lexicalisée, qui nomme un seul objet ou un seul ensemble (« cup and saucer », « flint and steel ») :
    voir 4.7.
  - Des noms propres de deux individus (voir 3.3).
  - Un terme est un nom d'action ou de notion, l'autre un personnage (voir 3.8).
  - Un possessif, une préposition ou un verbe lie les termes (voir 3.5 à 3.7).
  - Le parent est une scène ou une cérémonie où les termes figurent d'ordinaire ensemble : c'est un indice de paire,
    pas une exclusion (11Q73213 « godfather and godmother », fiche exemplaire).
- **Dans Φ.** Un seul référent, dont le type est l'**union** des termes : `{"union": ["lex:monk", "lex:nun"]}`. Le
  pluriel ne compte pas (§ 5.5).

### 3.2 Variantes et alternatives (`variante_alternative`)

- **Sens.** Plusieurs noms d'une même chose, ou une alternative dite. « courtesan, hetaera » ; « religieuses
  (moniales) » ; « or », « and/or », « ou », « et/ou », « alternatively », « (or standing beside) ».
- **Reconnaissance.**
  - Des synonymes juxtaposés (une virgule, une parenthèse) : précision `synonymes`.
  - « or », « ou », « and/or » entre des constituants **de même niveau** : précision `alternative_explicite`.
- **Contre-indices.**
  - « or » coordonne des numéraux ou des modificateurs, non les têtes : « human figure with four or six wings ». La
    portée est le numéral (voir 4.6) ; la figure n'est pas en alternative avec les ailes.
  - Les termes ne sont pas synonymes mais des espèces distinctes : c'est une énumération (3.1).
  - « or » introduit une explication (« i.e. », « that is ») : ce n'est pas une alternative.
- **Dans Φ.** Synonymes : l'union des termes sur un même référent. Alternative entre deux structures (« Madonna (or
  Mary alone) ») : une disjonction de groupes d'éléments (`disjonctions`, § 5.12).

### 3.3 Coordination d'entités, coprésence (`coordination_entites`)

- **Sens.** Deux figures ou plus doivent être présentes ensemble, sans autre relation dite. « Scylla and Charybdis »,
  « Adam and Eve » au sens générique.
- **Reconnaissance.**
  - Des noms propres d'individus distincts, ou des groupes nominaux qui désignent des individus.
  - Aucun prédicat ne les lie.
  - Le parent n'est ni une histoire ni un épisode : précision `copresence`.
- **Contre-indices.**
  - Le parent est une histoire (« story of X ») et le couple en désigne un épisode : gardez la fonction, avec la
    précision `designation_d_episode`, et dites-le dans le commentaire. Φ reste ce que dit le libellé.
  - Des noms communs nus, espèces d'un même genre : voir 3.1.
  - Un possessif (« X and his Y ») : voir 3.7.
  - Un verbe, « between » : voir 3.5.
- **Dans Φ.** Un référent par terme, et `distincts` entre eux, deux à deux. Rien n'est distinct par défaut : sans
  `distincts`, un seul référent pourrait tout satisfaire.

### 3.4 Composition de scène (`composition_scene`)

- **Sens.** Plusieurs figures ou groupes dans une même image, avec un complément commun. « Christ and his apostles on
  the Mount of Olives ».
- **Reconnaissance.**
  - Une coordination suivie d'un complément qui porte sur tous ses termes : un lieu, « with », « in the background ».
  - Les possessifs renvoient au premier terme.
- **Contre-indices.**
  - Le complément ne porte que sur le dernier terme (« Christ and a man on a ladder » : seul l'homme est sur
    l'échelle). C'est une question de portée (§ 8).
  - Pas de complément commun : voir 3.3.
- **Dans Φ.** Une conjonction : les référents, une relation de lieu (`lex:on`, `lex:in`…) pour **chaque** terme que le
  complément gouverne, les relations des possessifs, `distincts` entre les participants. Un repère du plan de l'image
  (« in the background », « on the left ») s'écrit comme élément `position_image` (limite L7, § 7).

### 3.5 Relation entre personnages (`relation_personnages`)

- **Sens.** Un événement ou une relation dits entre des figures. « dispute between St. Barbara and her father » ;
  « Christ and the woman of Samaria: sitting at Jacob's well he asks her for a drink ».
- **Reconnaissance.** Un verbe, ou un nom d'action avec ses participants ; « between X and Y » ; des pronoms qui
  reprennent les figures.
- **Contre-indices.**
  - Un participe qui décrit un état de la figure (« seated », « crowned ») : c'est une propriété, non un événement
    entre personnages.
  - Un nom d'action sans participant nommé (« prayer ») coordonné à un personnage : voir 3.8.
  - Le second participant est un objet : voir 3.6.
- **Dans Φ.** Un événement (`lex:` + le verbe), un rôle par participant (`agent`, `patient`, `theme`, `instrument`,
  `destinataire`, `lieu` ; `porteur` pour un état, `co_agent`), `distincts` entre les participants. Une relation
  réciproque (« X and Y embracing », « dispute between ») : les deux sont agents, et la réciprocité est un élément
  `autre` (limite L5, § 7).

### 3.6 Relation personnage–objet (`relation_personnage_objet`)

- **Sens.** Une figure avec un objet, un animal ou un attribut qu'elle tient ou qui l'accompagne. « woman with a
  child », « Christ with craftsman's tools », « St. X holding a book ».
- **Reconnaissance.** « with », « avec », « holding », « tenant », un verbe de tenue, entre une figure et ce qu'elle a ;
  un génitif saxon d'objet (« craftsman's tools »).
- **Contre-indices.**
  - « with » porte sur toute une coordination : voir 3.4.
  - Le second terme est une figure qui agit : voir 3.5.
  - Un possessif lie l'objet à la figure (« his sword ») : la relation est une possession (3.7), et l'objet reste
    figuré.
- **Dans Φ.** `relation` de la figure vers l'objet (`lex:with`, `lex:avec`), ou un événement de tenue (`lex:hold`)
  avec l'agent et le patient. Le génitif saxon : `relation` du possédé vers le possesseur, type `lex:'s`.

### 3.7 Possession, parenté, appartenance (`possession_parente`)

- **Sens.** Un possessif ou un génitif lie le possédé au possesseur. « Mercury and his children », « Christ showing
  his wounds », « St. Barbara and her father », « daughters of Lot ».
- **Reconnaissance.** Un déterminant possessif (his, her, its, their ; son, sa, ses, leur, leurs) dont l'antécédent
  est un terme précédent ; « of » ou « de » suivi d'un nom de personne ; « 's » ; un nom de parenté (father, daughter,
  children).
- **Contre-indices.**
  - « of » ou « de » de matière, de contenu ou d'apposition (« a cup of wine », « the city of Thebes ») : ce n'est pas
    une possession ; écrivez la relation que dit le libellé, ou un seul référent pour l'apposition.
  - Le possessif n'a pas d'antécédent dans le libellé : l'antécédent vient du parent ; il est **hérité** (§ 5.11).
  - Le nom de parenté est pris dans un sens que le libellé marque (« his children ('Planetenkinder') ») : la relation
    reste une possession, mais le type est un concept déclaré (§ 5.4).
- **Dans Φ.** Le possesseur, le possédé, et une `relation` **du possédé vers le possesseur** (`lex:of` en anglais,
  `lex:de` en français, `lex:'s` pour le génitif saxon) ; `distincts` entre eux. Jamais deux types sans lien, jamais une
  union.

### 3.8 Rubrique thématique (`rubrique_thematique`)

- **Sens.** « X et [un nom d'action ou de notion] » : X considéré sous l'aspect Y. « Christ and prayer », « Christ and
  meals ». L'image traite de X et de Y ; elle ne montre pas forcément X en train de faire Y.
- **Reconnaissance.**
  - Le second terme est un nom d'action, de pensée ou de parole, sans déterminant.
  - Les enfants déclinent le thème, et pas seulement en une scène (73C9 : « Christ praying », « Christ's conditions
    for prayer », « the Lord's prayer »).
  - L'autre langue emploie « ~ ».
- **Contre-indices.**
  - Le second terme est concret (un objet, une personne) : voir 3.1, 3.3 ou 3.7.
  - Le libellé a un verbe (« Christ praying ») : voir 3.5.
  - Aucun enfant, et rien dans la feuille ne dit que la notation est plus large que la scène « X fait Y » : les deux
    lectures restent admissibles (§ 8).
- **Dans Φ.** Le référent X, le référent Y (sorte `concept`), et un élément `theme` (sujets X, aspect Y). Limite L1
  (§ 7).

### 3.9 Rôle ou apparence, « X as Y » (`role_apparence`)

- **Sens.** Une figure X représentée sous l'apparence ou dans le rôle de Y. « Christ as woman », « Mary as child »,
  « Trinity as three persons », « the Soul as bride of Christ ».
- **Reconnaissance.** « as », « en », « comme », « sous la forme de », « represented as » ; X est un nom propre ou
  désigne un individu.
- **Contre-indices.**
  - « such as », « as well as », « as » de temps ou de cause : pas de construction.
  - « X as symbol of Y », « comme symbole de » : un élément `symbole` (limite L9), non une apparence.
  - Y est au pluriel, ou est un groupe, une autre entité (« Trinity as three persons ») : précision `autre_entite`.
- **Dans Φ.**
  - Précision `meme_figure` (accord au singulier, Y une apparence de X) : **un seul référent**, qui porte le nom X et
    le type Y. 11D3281 : `nom(?x) = CHRIST`, `type(?x) = lex:woman`.
  - Précision `autre_entite` : deux référents, une `relation` de type `lex:as` (`lex:en`, `lex:comme`), et le nombre
    s'il est dit.

### 3.10 Référence textuelle (`reference_texte`)

- **Sens.** Le libellé **est** une référence à un texte : « Judges 6-12 », « Revelation 1-3 ». Ce qu'il désigne, ce
  sont les scènes de ce passage.
- **Reconnaissance.** Un nom de livre (la Bible, Ovide…) suivi de numéros (`6-12`, `3:1`) ; le parent est une
  rubrique de livre ou de période ; les sœurs ont le même gabarit.
- **Contre-indices.**
  - La référence est entre parenthèses, après un intitulé (« the Sermon on the Mount (Matthew 5-7) ») : c'est un
    renvoi. Précision `renvoi_entre_parentheses` ; le renvoi n'entre pas dans Φ.
  - Le nom du livre se lit comme un nom commun (« Judges », « Kings », « Revelation ») : c'est la lecture à écarter
    quand des numéros le suivent (71F2, fiche exemplaire).
- **Dans Φ.** Précision `libelle_entier` : un élément `source_texte`, avec la référence. Limite L2 (§ 7).

### 3.11 Construction elliptique (`ellipse`)

- **Sens.** Une partie élidée se reprend d'un segment voisin. « old men and women » (des femmes âgées aussi, si
  l'adjectif porte sur les deux termes) ; « father and child(ren), man and child(ren) » (deux paires) ; « Christ and
  Mary as bridegroom and bride » (respectivement).
- **Reconnaissance.** Un segment réduit à sa tête (`tete_seule`) ; un parallélisme, deux « and » séparés par une
  virgule (`parallelisme`) ; « respectively », « respectivement », ou « as A and B » après « X and Y »
  (`respectivement`).
- **Contre-indices.** Le segment est complet par lui-même : la reprise n'est qu'une lecture possible, et c'est un
  point de portée (§ 8). « (s) », « (ren) » marquent le nombre, pas une ellipse.
- **Dans Φ.** Notez la construction elliptique (étendue : les mots où porte l'élision), avec la **restitution** du
  libellé (`restitution`). Les autres constructions (la coordination, « as ») gardent leur propre fonction. Φ est la
  lecture restituée.

---

## 4. Les constructions voisines

### 4.1 Genre ou mode de représentation (`genre`)

- **Reconnaissance.** Un mot qui dit ce qu'est l'œuvre, non ce qu'elle montre : landscape(s), portrait, view of,
  representation(s), still life ; paysage, nature morte, vue de, représentation.
- **Précisions.** `genre_pur` : le libellé ne dit que le genre (« landscapes »). `genre_et_sujet` : il dit aussi de
  quoi (« 'portraits' of Christ », « landscapes in the temperate zone »).
- **Contre-indices.** Le mot désigne un objet figuré (« a portrait hanging on a wall ») : c'est un référent. Des
  guillemets (« 'portraits' ») marquent un sens non littéral : cherchez-le dans les enfants (§ 5.4).
- **Dans Φ.** Un élément `genre` ; avec un sujet, un élément `sujet_oeuvre` qui relie l'œuvre à ses sujets (limite L3,
  § 7). Les autres mots (« temperate zone ») sont des conditions de ce qui est figuré.

### 4.2 Subdivision d'une notation à nom (`subdivision`)

- **Reconnaissance.** La notation a la forme Racine(NOM)Suffixe : un nom en majuscules entre parenthèses, puis un
  suffixe (« 95A(CADMUS)21 »). Le libellé de la subdivision dit ce qui la distingue de ses sœurs.
- **Précisions.** `nom_repete` : le libellé nomme la personne. `nom_herite` : il ne la nomme pas (« death », « his
  attributes ») ; la personne vient de la notation et du parent.
- **Contre-indices.**
  - La notation à nom elle-même, sans suffixe après la parenthèse : ce n'est pas une subdivision.
  - Des lettres doublées (« 11HH ») sans nom entre parenthèses : ce n'est pas une notation à nom.
  - Un nom entre parenthèses dans le **libellé**, et non dans la notation : ce n'est pas cette construction (voir 3.2
    ou 4.8).
- **Dans Φ.** La personne (élément hérité si le nom n'est pas répété, § 5.11), et **tout** ce que dit le libellé
  propre de la subdivision, selon ses propres constructions.

### 4.3 Deux-points et tilde d'aspects ou de catégorie (`deux_points_aspects`)

- **Reconnaissance.** Un « : » ou un « ~ » partage le libellé en une tête et une suite.
- **Précisions.**
  - `categorie` : ce qui suit est une espèce de ce qui précède (« beasts of prey: lion »). La catégorie est impliquée
    par l'espèce ; elle entre dans Φ, marquée `non_distinctif` si le parent ou les sœurs la portent.
  - `contexte_restrictif` : ce qui précède est un contexte que la suite ne contient pas (« Christ and his twelve
    apostles: calling, mission and Transfiguration »). Le contexte est exigé : il entre dans Φ.
  - `aspect` : « X ~ Y », X sous l'aspect Y (« miracles of Christ ~ water ») ; écrivez Y comme condition de X si le
    libellé le permet, sinon un élément `theme` (limite L1).
- **Contre-indices.** Le « : » d'une référence (« 3:1 ») : voir 3.10. « e.g.: », « p.ex. : » : une liste d'exemples,
  facultative (§ 5.9).

### 4.4 Exclusion (`exclusion`)

- **Reconnaissance.** « not », « without », « except », « (not in biblical context) », « sans », « sauf », « non
  accompagné de ».
- **Précisions.** `negation` (une figure, un objet nié) ; `hors_contexte` (« not in biblical context ») ; `sauf` (une
  exception à une classe).
- **Contre-indices.**
  - « not only … but also », « non seulement » : pas de négation.
  - « without » qui décrit un état figuré qu'un mot positif dit exactement (« without clothes » : nu) : écrivez la
    propriété positive, si le sens des mots l'impose ; sinon, c'est une exclusion.
  - Une négation qui n'est que dans un titre cité, ou dans les paroles d'un personnage (« A voice says: … ») : elle ne
    porte pas sur l'image.
- **Dans Φ.** Un élément `exclusion`, avec sa portée (les éléments niés ensemble) et une description. Limite L4.

### 4.5 Classe résiduelle (`residuel`)

- **Reconnaissance.** « (other) », « other X », « autres », « en général », « (in general) ».
- **Précisions.**
  - `autres` : la notation couvre ce que ses sœurs ne couvrent pas. Φ contient un élément `residu` (la classe, et
    « sauf » les cas des sœurs, nommés par leurs notations). Limite L4.
  - `en_general` : **règle de la version 1** : « (in general) » et « en général » marquent la classe générale ; Φ est
    la classe elle-même, sans élément `residu`. La lecture résiduelle (la classe, sauf les cas des sœurs ou des
    enfants) ne s'écrit que si une source de la feuille la suggère ; elle remplace la lecture générale seulement si une
    source exclut celle-ci (§ 8).
- **Contre-indices.** « other » au sens de « l'autre » (« the other side ») : pas de construction.

### 4.6 Numéral (`numeral`)

- **Reconnaissance.** Un nombre en chiffres ou en lettres (two … twelve ; deux … douze), « both », « les deux ».
- **Précisions.**
  - `cardinalite_figuree` : l'image doit montrer ce nombre (« held up by the four symbols », « a person with three
    heads »). Φ : un référent de sorte `collection` et un élément `nombre`.
  - `epithete_d_un_ensemble` : le numéral nomme un ensemble connu (« the three Musketeers », pris comme
    le nom du groupe) sans exiger que tous soient figurés. Pas d'élément `nombre` ; dites-le dans le commentaire. Si la
    feuille ne permet pas de choisir entre les deux, c'est un point de portée (§ 8).
  - `numeral_de_portee` : un « or » ou un « and » coordonne des numéraux (« four or six wings ») : une disjonction de
    deux éléments `nombre`.
- **Contre-indices.**
  - Les numéros d'une référence (« 6-12 », « 3:1 ») : voir 3.10.
  - Un numéral qui fait partie d'un nom (« Pius II ») ou d'un ordinal de rang (« the second », « le premier ») : pas
    de construction de nombre ; un ordinal est un modificateur.
  - « one » pronom (« the one who ») : pas de numéral.
- **Dans Φ.** « au moins k » s'écrit aussi par k référents distincts deux à deux ; « seul », « tous », « only » sont
  des quantifications (limite L8).

### 4.7 Paire lexicalisée (`paire_lexicalisee`)

- **Sens.** Deux noms coordonnés qui, ensemble, nomment **un seul** objet ou un seul ensemble d'usage. « flint and
  steel » (le briquet à silex), « cup and saucer ». Une image qui montre l'un des deux termes seul ne relève pas de la
  notation ; la paire n'est pas non plus deux figures quelconques présentes ensemble.
- **Reconnaissance.** Il faut **au moins une source** de la feuille, citée dans `indices` (le schéma l'exige) :
  - l'autre langue nomme la chose d'un seul mot (41B111 : « briquet ») ;
  - les sœurs sont des objets uniques d'un même usage, dont la paire est un exemplaire (41B111 : « tinder-box »,
    « match ») ;
  - les mots-clés nomment le tout, et non chaque terme comme une espèce.
- **Contre-indices.**
  - L'autre langue coordonne aussi deux noms, et aucune autre source ne désigne un objet unique : n'en faites pas une
    paire ; voyez 3.1 ou 3.3.
  - Les enfants reprennent les termes un à un, comme des espèces : c'est une énumération (3.1).
  - Les termes désignent des personnes ou des figures : jamais une paire lexicalisée (3.3).
  - Le seul indice est que les deux choses vont « d'ordinaire » ensemble : ce n'est pas une source (§ 8.2).
- **Dans Φ.** Un seul référent, dont le type est le composé entier : `lex:flint_and_steel` (les mots du libellé,
  reliés par des soulignés). Le sens reste ouvert comme pour tout `lex:`.

### 4.8 Autre (`autre`)

Toute construction que rien ci-dessus ne décrit. Le champ `description` est obligatoire. Exemples : un titre cité en
tête qui n'est qu'un autre nom de la notion ; une glose de sens entre parenthèses (24C216, fiche exemplaire). Une construction `autre` fréquente est à signaler dans le commentaire :
elle peut demander une révision du guide.

---

## 5. Écrire Φ

### 5.1 Ce que Φ contient, et ce qu'il ne contient pas

Φ contient :
- **tout ce que dit le libellé** de l'unité, dans sa langue : chaque référent, type, nom, événement, rôle, relation,
  modificateur restrictif, nombre, exclusion, portée ;
- **les référents que le libellé suppose sans les nommer** : l'antécédent d'un possessif absent du libellé, la personne
  d'une subdivision qui ne répète pas son nom. Ils viennent du parent ou de la notation, et sont marqués hérités
  (§ 5.11).

Φ ne contient pas, et la fiche les garde à part :
- **les conditions des ancêtres que le libellé ne reprend pas** : la période, le cadre, « (alone) », « ~ Roman Catholic
  church » du parent. Elles vont dans `contexte_ancetres` (la notation du parent, les mots, une description). Vous ne
  connaissez que le parent : ne remontez pas plus haut ;
- **les parties facultatives ou données en exemple** : elles vont dans `elements_facultatifs` (§ 5.9) ;
- **les renvois entre parenthèses** à un texte (3.10).

### 5.2 Les types et les prédicats : `lex:` et `oc:`

- **`lex:<lemme>`** : le mot du libellé, au lemme (singulier, infinitif), en minuscules, dans la langue de l'unité.
  Un nom composé s'écrit avec des soulignés (`lex:still_life`, `lex:nature_morte`). Le sens du mot reste **ouvert** :
  n'en choisissez pas un. La polysémie d'un mot n'est pas une lecture (§ 8).
- **`oc:<identifiant>`** : un sens que le libellé **marque** et qu'aucun lemme ne donne (§ 5.4). Il se déclare dans
  `concepts`.
- **Une union** `{"union": [T1, T2]}` : un type disjonctif sur un même référent (énumération, synonymes). **Une
  conjonction** `{"conjonction": [T1, T2]}` : deux types d'un même référent (« a holy bishop »).
- Les relations prennent le mot du libellé : `lex:of`, `lex:with`, `lex:on`, `lex:as`, `lex:de`, `lex:avec`, `lex:en`,
  `lex:'s`.

### 5.3 Les noms propres

- Un individu nommé s'écrit avec un **nom** (`nom`), pas avec un type.
- **La clé** : si la notation porte un nom entre parenthèses (« 95A(CADMUS)21 »), c'est cette clé. Sinon, le nom tel
  que le libellé l'écrit, en majuscules, sans accents, les mots séparés par des espaces (`CHRIST`, `MERCURY`,
  `MOUNT OF OLIVES` ; en français `JESUS-CHRIST`, `MERCURE`).
- Un titre (« St. », « saint ») ne fait pas partie de la clé : c'est un type (`lex:saint`), en plus du nom.
- Un nom commun à majuscule (« the Seven Deadly Sins », « the Archangels ») est un **type**.
- Un nom propre d'objet ou de type iconographique entre guillemets (« 'Vera Icon' ») est un nom.

### 5.4 Un sens marqué par le libellé

Quand le libellé marque lui-même un sens non littéral (des guillemets, un terme technique entre parenthèses, une glose,
un numéral qui fixe le sens), déclarez un concept :
- `id` : `oc:` suivi d'un identifiant en minuscules ;
- `glose` : le sens, en une phrase ;
- `mots` : les mots du libellé qui le portent ;
- `appuis` : les sources de la feuille qui le marquent (au moins une).

Exemple : 24C216 « Mercury and his children ('Planetenkinder') » : `oc:enfant_de_planete`. Le langage accepte un
concept comme type : un sens marqué ne rend pas la lecture non représentable. Un sens que rien ne marque reste
`lex:`.

### 5.5 Le pluriel et le nombre

- Le **pluriel nu** ne compte pas : « monks » demande au moins un moine. Pas d'élément `nombre`.
- « (s) », « (ren) » : de même.
- Un numéral : voir 4.6.

### 5.6 Les événements et les rôles

- Un verbe conjugué ou un participe qui a des participants : un **événement** (`lex:` + l'infinitif), et un **rôle**
  par participant : `agent`, `patient`, `theme`, `instrument`, `destinataire`, `lieu`, `porteur` (le porteur d'un
  état), `co_agent`.
- Un participe qui décrit un état de la figure, sans autre participant (« seated », « crowned ») : une `propriete`.
- En forme `nr1`, un événement est une variable de sorte `processus` (ou `changement`, `etat` si c'est évident) avec un
  atome `type` ; la sorte d'un événement n'entre pas dans les comparaisons.

### 5.7 Les relations

Une relation va **de** la tête **vers** le complément : du possédé vers le possesseur (« his children » : des enfants
vers Mercure), de la figure vers l'objet (« woman with a child » : de la femme vers l'enfant), de la figure vers le lieu
(« on the Mount of Olives »).

### 5.8 La distinction des référents

Écrivez `distincts` (forme schéma) ou `distinct` (forme `nr1`) entre deux référents que le libellé présente comme deux
figures : les termes d'une coprésence, un possesseur et un possédé, l'agent et le patient d'un verbe non réfléchi.
Jamais entre une figure et sa propre apparence (3.9).

### 5.9 Le facultatif et les exemples

« sometimes », « usually », « often », « e.g. », « for instance », « p.ex. », « parfois », « souvent » : la partie
qu'ils introduisent n'est pas exigée. Elle va dans `elements_facultatifs` (les mots, le marqueur), hors de Φ.

### 5.10 Les conditions des ancêtres

Voir 5.1. Une condition du parent que le libellé **répète** est dans Φ (marquée `non_distinctif`) ; une condition qu'il
ne répète pas va dans `contexte_ancetres`.

### 5.11 L'héritage

Un référent que le libellé suppose sans le nommer (5.1) porte `"herite": true`, est marqué `non_distinctif`, et n'a
pas de `mots` (ou les mots du pronom qui le reprend). Citez sa source dans les `indices` de la construction.

### 5.12 Les deux formes d'écriture

Les deux formes sont acceptées, et se convertissent l'une dans l'autre. Choisissez la plus simple pour la lecture.

**La forme `schema_controle`** (la plus courante) : une liste d'**éléments**, conjoints, et des `disjonctions`
facultatives.

| nature | champs | équivalent `nr1` |
|---|---|---|
| `referent` | `sorte`, `type` et/ou `nom` | `type(?x) : T`, `nom(?x) = K` |
| `evenement` | `predicat` | une variable d'événement et son `type` |
| `role` | `evenement`, `role`, `participant` | `role(?e, ?x) = R` |
| `relation` | `de`, `relation`, `vers` | `relation(?x, ?y) : T` |
| `propriete` | `porte_sur`, `propriete` | `propriete(?x) : T` |
| `nombre` | `porte_sur`, `valeur` | `nombre(?x) = n` |
| `quantification` | `quant` (au_moins, exactement, aucun, tous, seul), `n`, `porte_sur` | `compte` |
| `distincts`, `meme` | `entre` (deux éléments) | `distinct`, `meme` |
| `genre` | `genre` | — (hors du langage de référence, dans le langage des requêtes) |
| `sujet_oeuvre` | `sujets` | — (L3) |
| `theme` | `sujets`, `aspect` | — (L1) |
| `source_texte` | `reference` | — (L2) |
| `exclusion` | `portee`, `description` | `non` |
| `residu` | `classe`, `sauf` | — (L4) |
| `position_image` | `porte_sur`, `repere` | — (L7) |
| `symbole` | `symbole`, `symbolise` | — (L9) |
| `autre` | `description`, `porte_sur` | — |

Chaque élément a un identifiant (`e1`, `e2`…), une `nature`, une `marque` (§ 6), et, sauf hérité, ses `mots` (une
sous-chaîne exacte du libellé). Les éléments cités dans une `disjonction` ou dans la portée d'une `exclusion` ne sont
pas conjoints au reste : ils ne valent que là.

**La forme `nr1`** : la syntaxe JSON du langage de référence (`nr-1`), pour la formule seule, avec les variables
déclarées et leur sorte (`[["m", "individu"], ["y", "entite"]]`). Le schéma de la fiche en donne la forme exacte
(`$defs/formule`, `$defs/atome`) ; vous n'avez pas besoin d'autre document.
- Un terme est une variable : `"?x"`.
- Un atome : `{"pred": …, "args": […], "type": T}` pour `type`, `propriete` et `relation` ; `{"pred": …, "args": […],
  "valeur": v}` pour `nom` (la clé), `role` (le rôle), `nombre` (l'entier) ; `{"pred": "distinct" | "meme", "args":
  [x, y]}`.
- Les formules : `{"et": […]}`, `{"ou": […]}`, `{"non": F}`, `{"existe": {"variables": […], "corps": F}}`,
  `{"compte": {"quant", "n", "variable", "restriction", "portee"}}`. Pas de `selon` : quand la lecture dépend d'un
  point, écrivez deux lectures.
- Trois clés d'annotation s'ajoutent à chaque atome : `marque` (obligatoire), `mots`, `herite`. Un `non` et un `compte`
  portent aussi une `marque`. La conversion retire ces clés.

Exemple (24C216) :

```json
{"forme": "nr1", "variables": [["m", "individu"], ["y", "entite"]],
 "formule": {"et": [
   {"pred": "nom", "args": ["?m"], "valeur": "MERCURY", "marque": "difference", "mots": "Mercury"},
   {"pred": "type", "args": ["?y"], "type": "oc:enfant_de_planete", "marque": "non_distinctif", "mots": "children ('Planetenkinder')"},
   {"pred": "relation", "args": ["?y", "?m"], "type": "lex:of", "marque": "non_distinctif", "mots": "his"},
   {"pred": "distinct", "args": ["?m", "?y"], "marque": "non_distinctif", "mots": "and"}]}}
```

---

## 6. Le marquage : `difference` ou `non_distinctif`

Chaque élément de Φ (chaque atome en forme `nr1`) est marqué.

**La règle.** Un élément est `non_distinctif` si :
- le libellé du **parent** l'implique ; ou
- **toutes** les sœurs (il y en a au moins une) le contiennent ou l'impliquent ; ou
- il est hérité.

Sinon, il est une `difference` : ce qui distingue la notation de ses sœurs. Une notation sans parent ni sœur n'a que des
différences.

La règle vaut pour les contraintes (`distincts`, `nombre`) et les relations, prises avec leurs termes.

**Exemples.**
- 24C216 « Mercury and his children ('Planetenkinder') » : toutes les sœurs disent « X and his (her) children
  ('Planetenkinder') ». Le nom de Mercure est la seule `difference` ; les enfants, la relation, la distinction sont
  `non_distinctif`.
- 11D3281 « Christ as woman » : le Christ est dans le parent et dans toutes les sœurs : `non_distinctif`. L'apparence
  de femme : `difference`.

---

## 7. La représentabilité dans le langage des requêtes

Pour **chaque** lecture retenue, jugez si Φ s'écrit dans le langage des requêtes du noyau. Il est reproduit
ci-dessous en entier : vous n'avez pas à consulter d'autre document.

### 7.1 Le langage des requêtes

```
F ::= et([F, …]) | ou([F, …]) | Atome | Contrainte
Atome ::= type(X, T) | nom(X, [Cle, …]) | propriete(X, P) | evenement(E, P)
        | role(E, R, X)        R ∈ {agent, patient, theme, instrument, destinataire, lieu}
        | relation(X, R, Y) | genre(T)
Contrainte ::= meme(X, Y) | distincts(X, Y) | nombre(X, K)
```

- Les variables s'écrivent `v(x)`. Elles sont **existentielles**, de portée la requête entière ; une variable de deux
  branches d'un `ou` est la même.
- **Aucune distinction implicite** : deux variables peuvent désigner le même référent, sauf `distincts`.
- Une contrainte ne lie aucune variable : chacune de ses variables doit être dans un atome de la même branche.
- Un `ou` a au moins deux branches ; aucune contrainte sur une variable d'événement.
- `genre(T)` porte sur l'œuvre : il n'a pas de variable, et ne dit pas de quoi l'œuvre est le genre.
- **Il n'y a ni négation, ni « tous », ni « seul », ni lien entre l'œuvre et ce qu'elle traite.**
- Les termes : le lemme sans le préfixe `lex:` (`type(v(x), monk)`) ; un concept déclaré, entre apostrophes
  (`type(v(y), 'oc:enfant_de_planete')`) ; une clé de nom, entre apostrophes dans une liste (`nom(v(x), ['CHRIST'])`).

### 7.2 Les trois classes

- **`representable_equivalente`** : une requête Q dit **exactement** Φ : pour toute image et pour tout sens des mots,
  Q est satisfaite si et seulement si Φ l'est. Écrivez-la dans `q_ref`.
- **`representable_seulement_plus_forte`** : aucune requête ne dit exactement Φ, mais vous pouvez en écrire une, Q,
  qui est satisfiable, qui implique Φ, et qui exprime chaque élément de Φ **sur les mêmes référents**, exactement ou par
  une condition plus précise. Q n'ajoute ni référent, ni événement, ni sujet que le libellé ne dit pas. Écrivez Q dans
  `q_ref`, ce qu'elle exige de plus dans `ajout`, et l'élément qui n'a pas d'expression exacte dans
  `elements_hors_langage`, avec sa limite. Exemple : une réciprocité (« X and Y embracing ») exprimée par un même
  événement où chacun est agent et patient de l'autre, si vous jugez que cela implique la réciprocité.
- **`non_representable`** : sinon. Nommez, dans `elements_hors_langage`, l'élément (ou les éléments) sans expression,
  et la limite. **Règle fixe** : un élément `theme`, `source_texte`, `sujet_oeuvre`, `exclusion`, `residu`,
  `position_image` ou `symbole` rend la lecture `non_representable`. Une scène plus précise (par exemple, celle d'un
  enfant de la notation) n'est pas une expression plus précise de cet élément : c'est un autre sujet.

Φ seul compte : les `contexte_ancetres` et les `elements_facultatifs` n'entrent ni dans Φ ni dans Q.

### 7.3 Les limites

| limite | ce qui manque au langage | exemples |
|---|---|---|
| **L1** rapport thématique | un lien « au sujet de » entre l'image et ce dont elle traite | « Christ and prayer », « X ~ meals » |
| **L2** source textuelle | un lien entre une scène et le texte qui la raconte | « Judges 6-12 », « Revelation 1-3 » |
| **L3** sujet d'un genre | un lien entre l'œuvre et ce qu'elle représente | « 'portraits' of X », « view of X » |
| **L4** négation et défaut | la négation ; « ce que ne couvrent pas les sœurs » | « (not in biblical context) », « without », « (other) » |
| **L5** réciprocité, rôles absents | « l'un l'autre » ; les rôles comitatif, expérient, bénéficiaire ; `porteur` et `co_agent` | « X and Y embracing », « dispute between » |
| **L6** sens marqué | **rien dans le langage** : un concept déclaré s'écrit comme type (§ 5.4). Ne citez pas L6 pour une lecture dont le seul écart est un sens marqué | « 'Planetenkinder' » |
| **L7** repères du plan de l'image | des positions dans l'image | « in the background », « on the left » |
| **L8** quantification universelle ou exclusive | « tous », « seul » (« au moins k » s'écrit par k variables distinctes ; le nombre dit par `nombre`) | « alone », « all », « only » |
| **L9** symbole, allégorie | un lien de symbolisation | « X as symbol of Y », une personnification |
| **autre** | à décrire (`description` obligatoire) | |

---

## 8. L'ambiguïté et les lectures écartées

### 8.1 Les points de lecture

Une **lecture** est un choix de valeur pour chaque **point structurel** du libellé :
- `fonction` : la fonction d'une construction (3.1 à 4.8) ;
- `rattachement` : à quoi se rattache un complément, ou quel référent un mot désigne (la même figure ou une autre) ;
- `portee` : jusqu'où vont un « or », un numéral, un modificateur, une négation, un contexte avant « : » ;
- `ellipse` : ce qui est élidé, et où ;
- `forme_du_libelle` : le libellé est une référence, un titre, une liste d'exemples, une rubrique.

**Le sens d'un mot n'est pas un point de lecture** : il reste ouvert (`lex:`). Un sens que le libellé marque se déclare
(§ 5.4) ; il ne fait pas deux lectures.

### 8.2 Écarter une lecture

Pour chaque lecture plausible a priori, cherchez une source de la feuille qui l'**exclut**. Les sources admises sont
sept, et seulement sept :

| source | ce qu'elle apporte | exemple |
|---|---|---|
| `libelle` | la grammaire et le sens des mots du libellé : possessifs, prépositions, accord, numéraux, guillemets, parenthèses | « his » lie les enfants à Mercure (24C216) |
| `autre_langue` | le libellé de l'autre langue | « briquet » : un seul objet (41B111) |
| `parent` | le libellé du parent | « (alone) » : une seule figure (11D3281) |
| `soeurs` | un gabarit commun aux sœurs | « Christ as angel » (11D3281) |
| `enfants` | ce que couvrent les enfants : une image qui relève d'un enfant relève de la notation | 11P31521 « monk(s) » : la notation n'exige pas de moniale |
| `mots_cles` | les mots-clés | « Judges 06-12 » (71F2) |
| `notes` | les notes d'Iconclass | |

**Une source exclut** une lecture quand le fait cité la rend fausse ou incompatible avec la feuille. L'argument le plus
sûr vient des enfants : si une image qui relève d'un enfant ne satisfait pas la lecture, la lecture est trop étroite
(73C9 : « Christ's conditions for prayer » n'est pas le Christ priant).

**Ce qui n'exclut pas :** une préférence, une fréquence, un « d'ordinaire », un indice compatible avec les deux
lectures, votre savoir hors de la feuille. Un tel fait va dans les `indices` de la construction, pas dans les sources
d'une lecture écartée.

Chaque lecture écartée a : un identifiant (`x1`…), une paraphrase, son point structurel, le `choix` des fonctions s'il
s'agit d'une fonction, et **au moins une source**, avec la citation exacte (et la notation, pour le parent, une sœur ou
un enfant).

### 8.3 L'ambiguïté intrinsèque

- Si une seule lecture reste : `"ambiguite": "aucune"`, une seule lecture dans `lectures`.
- Si plusieurs restent, parce qu'**aucune source** n'exclut les autres : `"ambiguite": "intrinseque"`, et **toutes** les
  lectures admissibles dans `lectures`, chacune avec son Φ complet, son marquage et sa représentabilité. Ne forcez pas
  un choix : une ambiguïté vraie se garde (11Q73213, fiche exemplaire). Dites, dans le commentaire, pourquoi aucune
  source ne tranche.

---

## 9. La confiance et le commentaire

- **`haute`** : les sources tranchent, et Φ s'écrit sans hésitation.
- **`moyenne`** : une décision repose sur un seul indice, ou l'écriture de Φ a demandé un choix que ce guide ne règle
  pas.
- **`basse`** : vous doutez de la fonction, d'une exclusion ou de Φ.

**Le commentaire** (600 signes au plus) dit ce qui fonde un choix difficile, et toute lacune du guide. Un doute
s'écrit ; il ne se lisse pas.

---

## 10. La fiche

Une fiche JSON par unité, nommée `<notation>_<langue>.json`, dans votre dossier. Elle suit `fiche.schema.json`
(JSON Schema 2020-12).

| champ | contenu |
|---|---|
| `version_schema` | `fiche-banc-definitions/1` |
| `version_guide` | `1` |
| `unite` | `notation`, `langue` |
| `annotateur` | votre pseudonyme |
| `constructions` | `id` (`c1`…), `fonctions`, `etendue` (sous-chaîne exacte du libellé), `precisions`, `restitution` (ellipse), `description` (autre), `indices`, `contre_indices` |
| `concepts` | les sens marqués (§ 5.4), s'il y en a |
| `contexte_ancetres` | § 5.1 (liste vide s'il n'y en a pas) |
| `lectures` | `id` (`l1`…), `paraphrase`, `choix`, `phi`, `elements_facultatifs`, `representabilite` |
| `lectures_ecartees` | § 8.2 (liste vide s'il n'y en a pas) |
| `ambiguite` | `aucune` ou `intrinseque` |
| `confiance` | `haute`, `moyenne` ou `basse` |
| `commentaire` | § 9 |

**Les contrôles.** Le schéma vérifie les listes fermées et les champs obligatoires. Un script vérifie en plus :
- chaque `etendue` et chaque `mots` (non hérité) est une sous-chaîne exacte du libellé ;
- les identifiants sont uniques, et chaque référence à un élément ou à une construction existe ;
- chaque construction à plusieurs fonctions a son `choix` dans chaque lecture, et ce choix est l'une de ses fonctions ;
- en forme `nr1`, chaque variable est déclarée et employée ;
- chaque concept `oc:` employé est déclaré ;
- `q_ref` est une requête bien formée du langage (§ 7.1).

Une fiche qui échoue à un contrôle se corrige avant d'être rendue.

**Les fiches exemplaires** (`exemples/`) :

| fiche | ce qu'elle montre |
|---|---|
| `11P3152_en.json` « monks and nuns » | une énumération ; une lecture écartée par les enfants |
| `24C216_en.json` « Mercury and his children ('Planetenkinder') » | une possession ; un sens marqué ; la forme `nr1` |
| `11D3281_en.json` « Christ as woman » | « X as Y », même figure ; le contexte du parent hors de Φ |
| `11Q73213_en.json` « godfather and godmother » | une ambiguïté intrinsèque : énumération ou paire |
| `73C9_en.json` « Christ and prayer » | une rubrique thématique, non représentable (L1) |
| `71F2_en.json` « Judges 6-12 » | une référence textuelle, non représentable (L2) ; une lecture écartée par le parent et les enfants |
