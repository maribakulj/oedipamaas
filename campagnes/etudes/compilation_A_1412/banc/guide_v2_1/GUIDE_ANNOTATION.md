# Le guide d'annotation du banc indépendant des définitions Iconclass (version 2.1, 15/12)

**Journal des versions.**
- **Version 1 (15/12).** Première version, écrite avant toute annotation.
- **Version 2 (15/12).** Révisée d'après le pilote, sur la partition de développement seulement : les désaccords
  mesurés et les difficultés relevées par les deux annotateurs. Ce qui change : la liste fermée des **déclencheurs**
  (§ 2.1 : quand relever une construction, et quand ne pas le faire) ; les libellés de gabarit (§ 4.9) ; les épithètes
  coordonnées (§ 3.12) ; « of » suivi d'une chose ou d'un lieu (§ 3.7) ; le « ~ » (§ 4.3) ; les lettres doublées et
  les deux parents (§ 4.10, § 6) ; les clés de nom (§ 5.3) ; l'écriture comparable de Φ (§ 5.13) ; le schéma (`id` de la
  feuille, `choix` d'une précision, plusieurs précisions, l'élément `type`, une liste de clés de nom, la fonction
  `epithetes_coordonnees`). Les fondements ne changent pas : Φ est la lecture du libellé,
  seules les sept sources excluent une lecture, et le savoir encyclopédique n'en exclut aucune.
- **Version 2.1 (15/12).** Clarifications seulement, d'après le second pilote : ni fonction nouvelle, ni changement de
  fondement. « en » de résultat (§ 2.1, 3.9, 5.6) ; le mot de genre (4.1) ; le départage synonymes / énumération (3.2) ;
  la tête élidée (3.11, précision `tete_elidee`) ; les termes de plusieurs mots dans une union (§ 5.2) ; la catégorie
  d'un titre d'œuvre et la forme de la `reference` (3.10) ; `co_agent` (3.5) ; « of » + générique (3.7) ; les groupes
  nommés (5.3) ; `lex:non_christian` (4.4) ; les compagnons et la possession non dite (3.6, 5.8) ; le rôle impliqué
  par deux parents (§ 6) ; le verbe commun (3.4) ; l'étendue d'une marque entre parenthèses (§ 2.2) ; un participe à
  préposition (§ 5.2).

Vous lisez ce guide, le schéma de la fiche (`fiche.schema.json`) et les fiches exemplaires (`exemples/`), et rien
d'autre. Les autres documents du dossier ne sont pas pour les annotateurs.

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
- un identifiant (`id`), à recopier dans la fiche (`unite.id`) ;
- le **parent** : sa notation, ses libellés dans les deux langues. Une notation à **lettres doublées** a souvent
  **deux** parents ; la feuille les donne tous les deux (§ 4.10) ;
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
2. **Repérez les constructions** du libellé, avec la liste fermée des déclencheurs (§ 2.1), et seulement elle. Donnez
   à chacune sa fonction (§ 3, § 4) et son étendue (§ 2.2).
3. **Envisagez les lectures** : pour chaque construction dont la fonction n'est pas évidente, les fonctions plausibles
   a priori ; pour chaque portée ou rattachement douteux, les valeurs plausibles.
4. **Écartez** chaque lecture qu'une source de la feuille exclut, en citant la source (§ 8).
5. **Écrivez Φ** pour chaque lecture qui reste (§ 5), et **marquez** chaque élément `difference` ou `non_distinctif`
   (§ 6).
6. **Jugez la représentabilité** de chaque lecture dans le langage des requêtes (§ 7).
7. Donnez l'**ambiguïté**, la **confiance** et un **commentaire** court (§ 8, § 9).
8. Contrôlez la fiche avec le schéma (§ 10).

Une unité sans déclencheur (une classe simple, « tipi » ; une scène à une seule figure, « a woman bathing ») a une liste
de constructions vide ; Φ s'écrit quand même, entièrement.

### 2.1 Quand relever une construction : la liste fermée des déclencheurs

Une construction se relève **si et seulement si** le libellé contient l'un des déclencheurs ci-dessous, hors des
parties exclues (plus bas). Un déclencheur donne **une** construction ; une même étendue n'est jamais relevée deux fois
pour le même déclencheur. Tout ce qui n'est pas un déclencheur s'écrit **dans Φ**, sans construction.

| # | déclencheur | fonctions possibles | exemple |
|---|---|---|---|
| D1 | une **coordination** : and, et, &, or, ou, and/or, et/ou, nor, ni, « / » entre deux mots, ou une virgule ou un point-virgule entre deux termes ou plus **de même nature** (deux noms, deux verbes, deux adjectifs) | `enumeration`, `variante_alternative`, `coordination_entites`, `composition_scene`, `rubrique_thematique`, `paire_lexicalisee`, `epithetes_coordonnees`, `autre` | « canapé, divan, sofa » ; « Laius and Jocasta » ; « vierge et martyre » |
| D2 | un **verbe**, un participe à complément ou un **nom d'action** dont **au moins deux participants sont des figures** (personnes, êtres divins, animaux, personnifications) nommées dans le libellé ou héritées par le § 4.9 ; « between X and Y », « entre X et Y » | `relation_personnages` | « Moses gives the legislation to the priests » ; « l'enfant Cyrus est allaité par une chienne » |
| D3 | « with », « avec », « holding », « tenant », « carrying », « portant », **non régi par un verbe**, entre une figure et une autre entité (objet, animal, figure qui l'accompagne) | `relation_personnage_objet` | « Abimélek avec une armée » |
| D4 | un **possessif** (his, her, its, their ; son, sa, ses, leur, leurs) ; « 's » ; « of », « de » suivi d'une **figure** quand la tête n'est pas un nom d'action ; un nom de parenté avec son complément | `possession_parente` | « Joab and his army » (« his army ») ; « the paw of a lion » |
| D5 | « as », « en », « comme », « sous la forme de », « en tant que », « represented as » suivi d'un nom, sauf le « en » ou le « into » de résultat (après un nom ou un verbe de transformation) | `role_apparence` | « as patron of » |
| D6 | une **référence à un texte** : un livre suivi de numéros ; un livre ou un auteur entre parenthèses (« (Luke 18:2-5) », « (Ripa) ») ; le **titre d'une œuvre** (conte, récit) qui est le nom de la notation | `reference_texte` | « (Nombres 32-36) » ; « La Belle et la Bête » |
| D7 | un **mot de genre** (§ 4.1) employé pour dire ce qu'est l'œuvre | `genre` | « représentations auxquelles on peut apposer le NOM » |
| D8 | la **notation** a la forme Racine(NOM)Suffixe, avec un suffixe après la parenthèse | `subdivision` | 98B(HYPERIDES)68 |
| D9 | un « : » ou un « ~ » (hors des références, de « e.g.: » et de « possible attributes: ») | `deux_points_aspects` (**une seule** construction par libellé) | « tools, aids, implements ~ crafts and industries: plane » |
| D10 | une marque d'**exclusion** (§ 4.4) | `exclusion` | « (not in biblical context) » |
| D11 | une marque de **classe résiduelle** (§ 4.5) | `residuel` | « other holy places » |
| D12 | un **numéral** (§ 4.6) | `numeral` | « twenty-two thousand Israelites » |
| D13 | une **ellipse** (§ 3.11) | `ellipse` | « armes à manche et d'hast » ; « and variants » |

**Ce qui n'est jamais un déclencheur** (on l'écrit dans Φ selon le § 5, sans construction) :
- une **apposition** ou une épithète seule : « Hypéride, l'orateur », « Phaon, the ferry-man », « the martyr Thomas
  Becket, archbishop of Canterbury » (des types sur le même référent) ;
- « of », « de » suivi d'une **chose** ou d'un **lieu** : partie et tout (« parts of fruit »), siège ou origine
  (« of Rheims », « d'Égypte », « of Canterbury »), apposition (« la ville de Harân ») (§ 3.7) ;
- un nom d'action suivi de « of », « de » et d'**un seul** participant : « mort d'un personnage », « creation of the
  earth » (un événement dans Φ, § 5.6) ;
- un verbe qui n'a qu'**une** figure : « Bathsheba bathing », « Gamaliel dit de prendre garde » ;
- les **variantes d'un nom** entre parenthèses et les surnoms : « Remigius (Rémi) », « Mithra(s) », « (le Grand) »,
  « Our (Ur) », « (Centimani) » (des clés de nom, § 5.3) ;
- un **nom commun ou une glose entre parenthèses** sans « or » ni « ou » : un synonyme (« religieuses (moniales) »,
  une union sur le même référent, 3.2) ou un terme qui marque un sens (« ('Planetenkinder') », un concept, § 5.4) ;
- le préfixe « (story of) », « (histoire de) », le tiret d'un libellé de notation à nom, « (with NAME) », « (avec
  NOM) », et la marque « - XX - » des lettres doublées (§ 4.9, § 4.10) ;
- un **titre d'œuvre** pris comme nom : sa coordination interne ne compte pas (« La Belle et la Bête » ne fait pas de
  D1) ;
- un **nom composé** sans coordination, ou un nom à complément qui nomme un seul objet : « seau à rafraîchir le vin »
  (un seul type, § 5.2) ;
- un cadre de lieu sans verbe (« à l'extérieur »), une préposition de temps (« avant », « before »), le préfixe
  « non- » (« non-Christian »), le discours rapporté (§ 5.6) ;
- le « en », « into », « in » qui donne le **résultat** d'une transformation, après un nom ou un verbe de
  transformation (métamorphose, transformation, changé en, transformé en, turned into, changed into) : « métamorphoses
  en îles » (le résultat s'écrit dans Φ, § 5.6) ;
- un « of », « de » suivi du **générique qui reprend X** (« of male persons », « d'un personnage de l'antiquité
  classique », « du saint ») : ce n'est pas un D4 (3.7, § 4.9) ;
- tout ce qui est dans une **partie exclue** : une partie facultative ou d'exemples (§ 5.9, dont « possible attributes »,
  « attributs possibles », « il se peut que ») et un renvoi entre parenthèses (hors de son propre D6).

**`autre`** n'est jamais une construction de plus : c'est la fonction d'un déclencheur D1 qu'aucune fonction de la liste
ne décrit. Un phénomène qui n'est pas dans la liste des déclencheurs ne se relève pas, même s'il vous semble remarquable ;
il s'écrit dans Φ, et vous pouvez le signaler dans le commentaire.

### 2.2 L'étendue

L'étendue est une sous-chaîne exacte du libellé, fixée ainsi :

| déclencheur | étendue |
|---|---|
| D1 | du premier mot du premier terme au dernier mot du dernier terme ; chaque terme avec ses déterminants et ses adjectifs, **sans** un complément commun à tous : « Joab and his army » |
| D2 | du premier participant nommé au dernier, verbe compris : « Moses gives the legislation to the priests » |
| D3 | de la figure à l'entité : « Abimélek avec une armée » |
| D4 | le possédé avec la marque et, s'il suit, le possesseur : « his army », « the paw of a lion », « craftsman's tools » |
| D5 | « X as Y » si X est dans le libellé, sinon « as Y » |
| D6 | la référence, parenthèses comprises, ou le titre |
| D7 | le mot de genre et son complément |
| D8 | **le libellé entier** |
| D9 | **le libellé entier** ; les marques sont dans `precisions`, dans l'ordre du libellé |
| D10, D11 | la marque et le groupe nominal qu'elle modifie, quand elle en fait partie : « other holy places » ; une marque entre parenthèses, seule : « (not in biblical context) », « (in general) » |
| D12 | le numéral et son nom : « twenty-two thousand Israelites » |
| D13 | le terme **où manque** le matériau élidé : « d'hast » dans « armes à manche et d'hast » ; « variants » dans « hey cockalorum and variants » |

Deux constructions de déclencheurs différents peuvent se recouvrir (D8 couvre tout le libellé) ; deux constructions
du même déclencheur, jamais sur la même étendue. Une coordination de **numéraux** (« four or six wings ») n'est pas un
D1 : c'est un D12, précision `numeral_de_portee`.

---

## 3. Les fonctions de la coordination (les onze, et les épithètes coordonnées)

Pour chacune : le sens, les critères de reconnaissance, les contre-indices (ce qui doit vous faire douter ou
choisir une autre fonction), et la façon de l'écrire dans Φ. Les identifiants entre parenthèses sont les valeurs du
champ `fonctions`.

Une construction a **une** fonction. Elle en a plusieurs seulement quand l'unité est intrinsèquement ambiguë sur ce
point (§ 8) : on donne alors toutes les fonctions admissibles, et chaque lecture dit la sienne dans `choix`.

**Deux fonctions qui donnent le même Φ ne font pas deux lectures.** Une ambiguïté porte sur Φ, non sur le nom de la
fonction. Synonymes (3.2) et énumération (3.1) donnent le même Φ (une union sur un même référent) : choisissez une seule
fonction par la règle du 3.2, et n'écrivez qu'une lecture (« canapé, divan, sofa » ; « ugly old woman, hag »).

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
- **« X and variants », « X et variantes », « and similar », « and others ».** Une énumération (D1), plus une ellipse
  (D13) sur « variants », restituée en « variants of X » : « hey cockalorum and variants » donne l'union du jeu et de ses
  variantes, avec la relation `lex:of` de la variante vers le jeu.

### 3.2 Variantes et alternatives (`variante_alternative`)

- **Sens.** Plusieurs noms d'une même chose, ou une alternative dite. « courtesan, hetaera » ; « or », « and/or »,
  « ou », « et/ou », « alternatively », « (or standing beside) ».
- **Reconnaissance.**
  - Des synonymes juxtaposés par une virgule ou un point-virgule (D1) : précision `synonymes`.
  - Un synonyme **entre parenthèses** sans « or » ni « ou » (« religieuses (moniales) ») n'est **pas** un déclencheur
    (§ 2.1) : pas de construction ; Φ donne au même référent l'union des deux termes, comme pour des synonymes.
  - « or », « ou », « and/or » entre des constituants **de même niveau** : précision `alternative_explicite`.
- **Synonymes ou énumération : la règle de départage.** C'est `synonymes` si **l'une** de ces sources le montre, et
  `enumeration` sinon :
  1. l'autre langue rend les termes par **un seul** mot, ou par moins de termes ;
  2. les mots-clés de l'unité, dans sa langue, contiennent **un seul** des termes coordonnés, tel quel ou au lemme
     près, et aucun autre. Un mot-clé qui n'est qu'un mot d'un terme (« ugly » pour « ugly old woman ») ou un mot
     dérivé (« allegory » pour « allegorical aspects ») ne compte pas ;
  3. le libellé relie les termes par « i.e. », « or », « ou ».
  Une source suffit ; l'autre langue qui garde tous les termes ne la contredit pas. Votre jugement sur le sens des
  mots n'entre pas. « canapé, divan, sofa » : mots-clés « divan » seul : synonymes. « apotheosis, deification »
  (98B(CATILINE)69, mots-clés « apotheosis » seul) : synonymes. « ugly old woman, hag » (mot-clé « ugly ») :
  énumération. « specific aspects, allegorical aspects » (96A347, mots-clés « allegory », « patron ») : énumération.
  Le Φ est le même dans les deux cas (§ 3, préambule).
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
  - Le couple désigne un épisode ou un récit : gardez la fonction, avec la précision `designation_d_episode`. C'est le
    cas, et seulement le cas, où le parent est une histoire (« (story of) X », « love-affairs of X »), un recueil de
    paraboles ou de récits, ou bien où le libellé porte un renvoi au passage qui le raconte. « Laius and Jocasta » sous
    « love-affairs of Laius » ; « the unjust judge and the persevering widow (Luke 18:2-5) » sous « other parables… ».
    Φ reste ce que dit le libellé : les figures, distinctes.
  - Des noms communs nus, espèces d'un même genre : voir 3.1.
  - Un possessif (« Joab and his army ») ne change pas la fonction de la coordination : elle reste une coprésence de
    deux référents distincts, et le possessif fait son propre D4 (3.7).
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
  - Un **verbe** commun (« Joab and his army marching to battle ») n'est pas un complément commun : il fait un D2
    (3.5), et le D1 est une coprésence (`coordination_entites`, 3.3). `composition_scene` ne vaut que pour un lieu, un
    « with », un repère de l'image.
- **Dans Φ.** Une conjonction : les référents, une relation de lieu (`lex:on`, `lex:in`…) pour **chaque** terme que le
  complément gouverne, les relations des possessifs, `distincts` entre les participants. Un repère du plan de l'image
  (« in the background », « on the left ») s'écrit comme élément `position_image` (limite L7, § 7).

### 3.5 Relation entre personnages (`relation_personnages`)

- **Sens.** Un événement ou une relation dits entre des figures. « dispute between St. Barbara and her father » ;
  « Christ and the woman of Samaria: sitting at Jacob's well he asks her for a drink ».
- **Reconnaissance.** Le déclencheur D2 : un verbe, un participe à complément ou un nom d'action, avec **au moins
  deux figures** qui en sont les participants ; « between X and Y ». Un « with » **régi par le verbe** (« communicating
  with », « fight with », « parler avec ») introduit un participant : c'est ici, non en 3.6 (« Jacob communicating with
  God » : deux figures, D2).
- **Contre-indices.**
  - Un participe qui décrit un état de la figure (« seated », « crowned ») : c'est une propriété, non un événement
    entre personnages.
  - Un nom d'action sans participant nommé (« prayer ») coordonné à un personnage : voir 3.8.
  - Le second participant est un objet : pas de D2 ; l'événement s'écrit dans Φ (et 3.6 s'il y a « with »,
    « holding »).
  - Une seule figure : pas de D2 (« Bathsheba bathing », « St. Jerome pulling a thorn » : le lion n'est participant
    que par « of », D4).
  - Un compagnon introduit par un « with » qui n'est pas régi par le verbe (« Abimélek avec une armée se met en
    embuscade ») : ce n'est pas un participant ; c'est un D3, et le compagnon n'est pas agent.
- **Dans Φ.** Un événement (`lex:` + le verbe), un rôle par participant (`agent`, `patient`, `theme`, `instrument`,
  `destinataire`, `lieu` ; `porteur` pour un état, `co_agent`), `distincts` entre les participants. Un participant
  introduit par un « with » régi par le verbe (« communicating with God », « fight with ») est `co_agent`. La lecture
  est alors `representable_seulement_plus_forte` : Q écrit ce participant en `agent` du même événement (`ajout` :
  « X agent de l'événement, et non seulement co-agent »), et l'élément `co_agent` va dans `elements_hors_langage`, limite
  L5 (71C317). Les autres éléments restent exacts. Une relation
  réciproque (« X and Y embracing », « dispute between ») : les deux sont agents, et la réciprocité est un élément
  `autre` (limite L5, § 7).

### 3.6 Relation personnage–objet (`relation_personnage_objet`)

- **Sens.** Une figure avec un objet, un animal ou un attribut qu'elle tient ou qui l'accompagne. « woman with a
  child », « Christ with craftsman's tools », « St. X holding a book ».
- **Reconnaissance.** Le déclencheur D3 : « with », « avec », « holding », « tenant », « carrying », « portant », non
  régi par un verbe, entre une figure et ce qu'elle a ou ce qui l'accompagne, objet, animal ou figure. Le compagnon
  d'un déplacement est de ce type : « Térah va avec Abraham, Sara et Lot » (D3 « Térah va avec Abraham, Sara et Lot »,
  plus le D1 « Abraham, Sara et Lot »).
- **Contre-indices.**
  - « with » porte sur toute une coordination : voir 3.4.
  - Le second terme est une figure qui agit : voir 3.5.
  - Un possessif lie l'objet à la figure (« his sword ») : la relation est une possession (3.7), et l'objet reste
    figuré.
- **Dans Φ.** `relation` de la figure vers l'objet ou le compagnon (`lex:with`, `lex:avec`), ou un événement de tenue
  (`lex:hold`) avec l'agent et le patient. Le compagnon n'est **jamais** écrit comme un second agent. Le génitif saxon
  d'un objet relève du D4 (3.7).
- **Les compagnons, en détail** (71F21865, 71C1112) :
  - une relation `lex:avec` (`lex:with`) **par compagnon**, de la figure vers lui, même s'ils sont coordonnés (« avec
    Abraham, Sara et Lot » : trois relations) ;
  - `distincts` entre la figure et **chaque** compagnon qui est une figure ou un groupe de figures (« Abimélek avec une
    armée » : Abimélek et l'armée), et, par le D1, entre les compagnons coordonnés ; pas de `distincts` avec un objet ;
  - la figure est l'agent du verbe ; le compagnon n'a aucun rôle ;
  - l'origine, le but et le lieu du déplacement (« d'Our », « à la ville de Harân », « devant Sichem ») sont des
    relations **de la figure** (non de l'événement) vers un référent de lieu, nommé par ses clés (5.3).

### 3.7 Possession, parenté, appartenance (`possession_parente`)

- **Sens.** Un possessif ou un génitif lie le possédé au possesseur. « Mercury and his children », « Christ showing
  his wounds », « St. Barbara and her father », « daughters of Lot ».
- **Reconnaissance.** Le déclencheur D4 : un déterminant possessif (his, her, its, their ; son, sa, ses, leur, leurs)
  ; « 's » ; « of » ou « de » suivi d'une **figure** (personne, être divin, animal, personnification) quand la tête
  n'est pas un nom d'action (« daughters of Lot », « the paw of a lion ») ; un nom de parenté avec son complément.
- **« of » ou « de » : la règle complète.**
  - suivi d'une **figure**, après un nom qui n'est pas un nom d'action : D4, possession ;
  - suivi d'une **chose** (partie et tout : « parts of fruit », « parties intérieures d'une église ») ou d'un **lieu**
    (siège, origine : « of Rheims », « d'Égypte », « archbishop of Canterbury ») : **pas de construction** ; dans Φ,
    les deux référents et une `relation` `lex:of` (`lex:de`) de la tête vers le complément ;
  - une apposition (« la ville de Harân », « the city of Thebes ») : **un seul** référent, pas de construction ;
  - après un **nom d'action** (« mort d'un personnage », « creation of the earth », « apotheosis … of person ») : pas
    de possession ; un événement et le rôle du complément (§ 5.6). Il y a D2 seulement si l'événement a deux figures ;
  - suivi du **générique qui reprend X** (§ 4.9), après un mot de rubrique ou dans un gabarit (« life-story of male
    persons from the Old Testament », 11I62(JESUS SIRACH)5 ; « le NOM d'un personnage de l'antiquité classique »,
    98C(MESSALINA)3) : **pas de D4**. Le générique est X ; ce qui le relie au reste est dit par le `theme` du mot de
    rubrique (sujets : X) ou par le `sujet_oeuvre` du gabarit.
- **Contre-indices.**
  - « of » ou « de » de matière, de contenu, de lieu ou d'apposition (« a cup of wine », « the city of Thebes ») : ce
    n'est pas une possession (règle ci-dessus).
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
  - « en », « into » après un nom ou un verbe de transformation (« métamorphoses en îles », « turned into a tree ») :
    c'est le résultat de la transformation, non une apparence ; pas de D5 (§ 2.1, § 5.6).
  - « X as symbol of Y », « comme symbole de » : un élément `symbole` (limite L9), non une apparence.
  - Y est au pluriel, ou est un groupe, une autre entité (« Trinity as three persons ») : précision `autre_entite`.
- **Dans Φ.**
  - Précision `meme_figure` (accord au singulier, Y une apparence de X) : **un seul référent**, qui porte le nom X et
    le type Y (le nom dans le référent, Y dans un élément `type` qui porte sur lui, § 5.13). 11D3281 :
    `nom(?x) = CHRIST`, `type(?x) = lex:woman`.
  - Précision `autre_entite` : deux référents, une `relation` de type `lex:as` (`lex:en`, `lex:comme`), et le nombre
    s'il est dit.
  - Un complément tronqué (« as patron of », sans objet) : écrivez ce qui est dit (le type `lex:patron` sur la figure),
    rien de plus ; ne restituez pas l'objet.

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
- **Le titre d'une œuvre** (précision `titre_d_oeuvre`). Quand la notation porte entre parenthèses le titre d'un conte,
  d'un récit ou d'une œuvre (« 84(PUSS IN BOOTS) », « contes et contes de fées : Le Chat botté »), le libellé désigne
  les scènes de cette œuvre : un élément `source_texte` dont la référence est le titre (L2). Le titre n'est pas un nom de
  figure, et sa coordination interne ne fait pas de D1 (« La Belle et la Bête »). **La catégorie** dont le titre est
  l'espèce (« contes et contes de fées : Le Chat botté ») garde ses constructions (le D1, le D9 `categorie`), mais
  n'est pas un référent : le conte n'est pas figuré. Elle entre dans la `reference` du `source_texte`.
- **La `reference` d'un `source_texte`** reprend **telle quelle** la partie du libellé qui désigne le texte, catégorie
  comprise, sans paraphrase : « Judges 6-12 » ; « contes et contes de fées : Le Chat botté » ; « avant la traversée du
  Jourdain ». Ses `mots` sont les mêmes.
- **Une partie d'un récit désignée par le temps** (« avant la traversée du Jourdain », « after the Flood ») : un élément
  `source_texte`, de référence la partie du libellé (« avant la traversée du Jourdain »), L2. L'événement de repère
  n'est pas figuré : ce n'est pas un référent. Pas de construction pour « avant » ; le renvoi « (Nombres 32-36) » fait
  son D6.
- **Un auteur entre parenthèses** après un nom cité (« 'Crapula' (Ripa) ») est un renvoi : D6, précision
  `renvoi_entre_parentheses`, hors de Φ.

### 3.11 Construction elliptique (`ellipse`)

- **Sens.** Une partie élidée se reprend d'un segment voisin. « old men and women » (des femmes âgées aussi, si
  l'adjectif porte sur les deux termes) ; « father and child(ren), man and child(ren) » (deux paires) ; « Christ and
  Mary as bridegroom and bride » (respectivement).
- **Reconnaissance.** Un segment réduit à sa tête, dont un modificateur est élidé (`tete_seule` : « old men and
  women », « women » pour « old women ») ; un segment dont la **tête** est élidée, et qui n'a gardé que son
  modificateur (`tete_elidee` : « armes à manche et d'hast », « d'hast » pour « armes d'hast ») ; un parallélisme,
  deux « and » séparés par une virgule (`parallelisme`) ; « respectively », « respectivement », ou « as A and B » après
  « X and Y » (`respectivement`). `autre` seulement si aucune de ces quatre ne convient.
- **Contre-indices.** Le segment est complet par lui-même : la reprise n'est qu'une lecture possible, et c'est un
  point de portée (§ 8). « (s) », « (ren) » marquent le nombre, pas une ellipse.
- **Dans Φ.** Notez la construction elliptique (étendue : le terme **où manque** le matériau élidé, § 2.2), avec la
  **restitution** du libellé (`restitution`). « armes à manche et d'hast » : D1 sur tout le groupe (énumération), D13
  sur « d'hast », précision `tete_elidee`, restitution « armes à manche et armes d'hast ». Les autres constructions (la
  coordination, « as ») gardent leur propre fonction. Φ est la lecture restituée : pour 45C14(LANCE), un référent de
  type `{"union": ["lex:arme_à_manche", "lex:arme_d_hast"]}` (les termes de plusieurs mots dans une union, § 5.2) et
  la catégorie « lance » en élément `type`.

### 3.12 Épithètes coordonnées d'un même individu (`epithetes_coordonnees`)

- **Sens.** Deux qualités ou plus, coordonnées, d'**une seule** figure : « Pétronille, vierge et martyre » ; « martyr /
  archbishop ».
- **Reconnaissance.** Un D1 dont les termes sont des noms de qualité, de fonction ou d'état (vierge, martyr, évêque,
  ermite, roi), en apposition à un nom de figure ou prédiqués d'elle.
- **Contre-indices.**
  - Les termes désignent des figures différentes (« the bishop and the martyr ») : voir 3.3.
  - Une seule qualité, sans coordination (« the martyr Thomas Becket, archbishop of Canterbury » : deux épithètes,
    mais aucune coordination) : pas de construction ; des types sur le même référent.
  - Les termes sont des espèces d'un genre que la notation couvre une à une : voir 3.1.
- **Dans Φ.** Un seul référent, et un élément `type` (§ 5.13) dont le type est la **conjonction** des termes :
  `{"conjonction": ["lex:vierge", "lex:martyre"]}`. C'est le seul cas où une conjonction de types s'écrit en un seul
  élément.

---

## 4. Les constructions voisines

### 4.1 Genre ou mode de représentation (`genre`)

- **Reconnaissance.** Un mot qui dit ce qu'est l'œuvre, non ce qu'elle montre : landscape(s), portrait, view of,
  representation(s), still life ; paysage, nature morte, vue de, représentation.
- **Précisions.** `genre_pur` : le libellé ne dit que le genre (« landscapes »). `genre_et_sujet` : il dit aussi de
  quoi (« 'portraits' of Christ », « landscapes in the temperate zone »).
- **Le déclencheur est lexical, avec un contre-indice qui se prouve par la feuille.** Un mot de la liste fait un D7,
  sauf si une source de la feuille (le libellé, l'autre langue, le parent, les sœurs, les enfants, les mots-clés)
  montre qu'il désigne ici autre chose qu'un genre de l'œuvre : alors pas de D7, et le mot est un type (`lex:`) dans
  Φ. 44B51 « popular representation ~ government » : le parent « law-giving power » et les enfants « Upper House,
  Senate », « Lower House, Parliament, Chamber » font de « representation » une représentation politique : pas de
  D7. Sans une telle source, le D7 se relève. Le choix ne se fait pas sur votre sens du mot, mais sur la source citée
  (dans le commentaire).
- **Contre-indices.** Le mot désigne un objet figuré (« a portrait hanging on a wall ») : c'est un référent. Des
  guillemets (« 'portraits' ») marquent un sens non littéral : cherchez-le dans les enfants (§ 5.4).
- **Dans Φ.** Un élément `genre` ; avec un sujet, un élément `sujet_oeuvre` qui relie l'œuvre à ses sujets (limite L3,
  § 7). Les autres mots (« temperate zone ») sont des conditions de ce qui est figuré.
- **Le gabarit « représentations auxquelles on peut apposer le NOM de X »** (« representations to which the NAME of …
  may be attached ») : un D7, précision `genre_et_sujet`, dont le sujet est la figure X de la notation (§ 4.9). La
  modalité « on peut », « may » fait partie du gabarit : ce n'est pas un facultatif. Φ : le genre `lex:représentation`
  (`lex:representation`), la figure, et `sujet_oeuvre` (L3).

### 4.2 Subdivision d'une notation à nom (`subdivision`)

- **Reconnaissance.** Le déclencheur D8, lu sur la **notation** seule : la forme Racine(NOM)Suffixe, un nom en
  majuscules entre parenthèses puis un suffixe (« 95A(CADMUS)21 », « 98B(HYPERIDES)68 », « 11H(JEROME)51 »). Une seule
  construction par unité, d'étendue **le libellé entier**. Le libellé de la subdivision dit ce qui la distingue de ses
  sœurs ; ses propres déclencheurs font leurs propres constructions.
- **Précisions.** `nom_repete` : le libellé nomme la personne. `nom_herite` : il ne la nomme pas (« death », « his
  attributes ») ; la personne vient de la notation et du parent.
- **Contre-indices.**
  - La notation à nom elle-même, sans suffixe après la parenthèse (« 11H(REMIGIUS) », « 25G3(PEAR-TREE) »,
    « 47D8(PLANE) ») : pas de D8. Si son libellé ne fait que répéter le gabarit du parent (« trees (with NAME) »), Φ
    est le gabarit rempli par le nom de la notation (§ 4.9).
  - Des lettres doublées (« 11HH ») sans nom entre parenthèses : ce n'est pas une notation à nom.
  - Un nom entre parenthèses dans le **libellé**, et non dans la notation : ce n'est pas cette construction (voir 3.2
    ou 4.8).
- **Dans Φ.** La personne (élément hérité si le nom n'est pas répété, § 5.11), et **tout** ce que dit le libellé
  propre de la subdivision, selon ses propres constructions.

### 4.3 Deux-points et tilde d'aspects ou de catégorie (`deux_points_aspects`)

- **Reconnaissance.** Le déclencheur D9 : un « : » ou un « ~ » partage le libellé. **Une seule construction par
  libellé**, d'étendue le libellé entier, même s'il a plusieurs marques ; `precisions` donne une valeur par marque,
  dans l'ordre du libellé. « tools, aids, implements ~ crafts and industries: plane » : `["aspect", "categorie"]`.
- **Précisions.**
  - `categorie` : ce qui suit est une espèce de ce qui précède (« beasts of prey: lion », « trees: yew »,
    « parties intérieures d'une église: dôme »). La catégorie entre dans Φ comme un **type de plus sur le même
    référent** (un élément `type`, § 5.13), jamais comme un second référent relié par `meme`. Un **nom de scène** suivi de « : »
    et d'une description (« la Dormition : Marie sur son lit de mort… ») est aussi une `categorie` : le nom de scène
    s'écrit comme un événement (`lex:dormition`), sans rôle que le libellé ne dit pas, et la description entièrement.
  - `contexte_restrictif` : ce qui précède est un contexte que la suite ne contient pas (« Christ and his twelve
    apostles: calling, mission and Transfiguration »). Le contexte est exigé : il entre dans Φ.
  - `aspect` : « X ~ Y ». **Règle de la version 2 : un « ~ » s'écrit toujours par un élément `theme`** (sujets : les
    référents de X ; aspect : les éléments de Y), limite L1. Y n'est pas exigé comme figuré : ses éléments ne valent
    que dans l'aspect (§ 5.12). Cela vaut quand Y est un domaine (« ~ classical mythology », « ~ religion juive »,
    « ~ government ») comme quand Y est une scène (« Joab and his army marching … ~ Bathsheba bathing »). Le marquage
    suit le § 6 : un « ~ Y » que portent le parent ou toutes les sœurs est `non_distinctif`, et la lecture reste
    `non_representable` (la règle fixe du § 7.2 ne dépend pas du marquage).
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
- **Dans Φ.** Un élément `exclusion`, avec sa portée (les éléments niés ensemble) et une description. Limite L4. Une
  exclusion que le libellé répète du parent (« Jesus Sirach (not in biblical context) - … ») est un D10, marqué
  `non_distinctif`.
- **Le préfixe « non- »** d'un adjectif (« non-Christian religions », « représentations non narratives ») n'est pas une
  exclusion : c'est un mot, normalisé par le § 5.2 (`lex:non_christian`, `lex:non_narratif`), sans construction.

### 4.5 Classe résiduelle (`residuel`)

- **Reconnaissance.** « (other) », « other X », « autres », « en général », « (in general) ».
- **Précisions.**
  - `autres` : la notation couvre ce que ses sœurs ne couvrent pas. Φ contient un élément `residu` (la classe, et
    « sauf » les cas des sœurs, nommés par leurs notations). Limite L4.
  - `en_general` : **règle de la version 1** : « (in general) » et « en général » marquent la classe générale ; Φ est
    la classe elle-même, sans élément `residu`. La lecture résiduelle (la classe, sauf les cas des sœurs ou des
    enfants) ne s'écrit que si une source de la feuille la suggère ; elle remplace la lecture générale seulement si une
    source exclut celle-ci (§ 8).
- **Contre-indices.** « other » au sens de « l'autre » (« the other side », « l'autre jambe ») : pas de construction.
- **Exemple.** « other holy places ~ non-Christian religions » : un D11 « other holy places » (`autres`), un D9 (`aspect`).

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
- **L'ambiguïté entre deux précisions.** Quand aucune source ne tranche entre `cardinalite_figuree` et
  `epithete_d_un_ensemble` (« the Benjamites kill twenty-two thousand Israelites » ; « les Hécatonchires (Centimani),
  dotés de cent mains »), la construction donne les deux valeurs dans `precisions_en_alternative`, et chaque lecture dit
  la sienne dans `choix` (`{"fonction": "numeral", "precision": "cardinalite_figuree"}`). Ce sont deux lectures, car Φ
  diffère (avec ou sans `nombre`).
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
- **Un nom composé sans coordination** (« seau à rafraîchir le vin », en anglais « wine-cooler ») n'est pas une paire
  lexicalisée et n'est pas une construction : c'est un seul type (§ 5.2).

### 4.8 Autre (`autre`)

La fonction d'un déclencheur D1 qu'aucune fonction des § 3 et 4 ne décrit. Le champ `description` est obligatoire.
`autre` ne crée jamais une construction qu'aucun déclencheur ne donne (§ 2.1) : une glose de sens entre parenthèses, un
titre cité, une modalité, un tiret ne sont pas des constructions. Une construction `autre` fréquente est à signaler dans
le commentaire : elle peut demander une révision du guide.

### 4.9 Les libellés de gabarit et des notations à nom

Beaucoup de libellés sont faits d'un **gabarit** commun à toute une fratrie. Leurs parties fixes suivent ces règles.

- **« (story of) X », « (histoire de) X ».** Le préfixe entre parenthèses n'est ni une construction ni un élément : X
  est la figure de la notation (un référent, avec son nom).
- **Le tiret « X - aspect ».** Il sépare la figure de l'aspect ; ce n'est pas une construction. L'aspect se lit avec X
  pour participant :
  - un nom d'action ou d'état (« death », « suffering, misfortune », « apotheosis, deification », « béatification,
    canonisation ») : un **événement**, dont X tient le rôle du § 5.6 ; une coordination d'aspects est un D1 ;
  - un **mot de rubrique** (aspect(s), specific aspects, addition, life-story, story, histoire, vie, scenes, scènes,
    episodes, cycle) : un élément `theme` (sujets : X), limite L1. « legendary/historical addition to life-story of male
    persons from the Old Testament » ; « specific aspects, allegorical aspects, as patron of ».
- **Le générique qui reprend X** (« person from classical history », « un personnage de l'antiquité classique »,
  « male saint », « du saint », « de la sainte », « male persons from the Old Testament »). Dans le libellé d'une
  notation à nom, c'est la place du nom dans le gabarit : il désigne X. Écrivez **un seul** référent (le nom de X, et le
  générique comme type de plus, dans un élément `type`), jamais un second référent, ni `meme`. Les compléments du
  générique (« de l'antiquité classique », « from the Old Testament ») suivent les règles ordinaires (3.7, § 5.2). La source est le gabarit commun au parent et aux
  sœurs ; citez-la dans les `indices` de la construction D8 (ou dans le commentaire s'il n'y a pas de D8). Ce n'est pas
  un point d'ambiguïté. « Hypéride, l'orateur - mort d'un personnage de l'antiquité classique » : un référent (clés
  HYPERIDES, HYPERIDE ; types orateur et personnage), patient de la mort (fiche exemplaire).
- **« (with NAME) », « (avec NOM) ».** Un texte de gabarit : ni élément, ni construction. Quand la notation à nom
  n'a pour libellé que ce gabarit (« 25G3(PEAR-TREE) » : « trees (with NAME) »), le nom de la notation remplit le
  gabarit : un nom commun devient un type (`lex:pear_tree`), un nom propre un nom. Cet élément est **hérité de la
  notation** (`"herite": true`) et c'est la **différence** (§ 6).
- **« possible attributes: … », « attributs possibles : … ».** La liste qui suit, jusqu'au prochain tiret ou à la fin,
  est **facultative** (§ 5.9) : elle va dans `elements_facultatifs` (marqueur « possible attributes »), hors de Φ, et
  ne donne aucune construction, pas même son « : ».
- **« le saint », « la sainte » repris après un nom** (« béatification, canonisation du saint ») : c'est X, par la règle
  du générique.

### 4.10 Les lettres doublées et les deux parents

- **Ce que sont les lettres doublées.** Une notation à lettres doublées (11HH, 25GG, 31AA, 41CC, 44GG) croise une
  notation de base avec une qualification. Son libellé a souvent la forme « libellé de base - XX - qualification »
  (« brigandage - GG - femme »), ou fond les deux (« parts of fruit of fabulous plant »). Le **sens des lettres** n'est
  rien d'autre que la qualification écrite après le second tiret ; ne lui en donnez pas d'autre.
- **Les deux parents.** La feuille donne en général deux parents : la notation de base (« 44G522 brigandage ») et la
  notation qualifiée (« 44GG52 bandit - GG - femme »). Les deux sont des sources `parent` ; citez chacun par sa
  notation.
- **Pas de construction** pour « - XX - ». Φ est la conjonction de ce que dit la partie de base et de ce que dit la
  qualification, rattachée au référent que fixe le parent qualifié. « brigandage - GG - femme » : le parent 44GG52
  « bandit - GG - femme » fait de la femme la brigande ; c'est une source, et la lecture où la femme n'est pas l'auteur
  du brigandage est écartée par elle.
- **Le marquage** avec deux parents : § 6.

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

- **`lex:<lemme>`** : le mot du libellé, au lemme, dans la langue de l'unité. **La normalisation est fixe :**
  - minuscules ; les accents gardés (`lex:prêtre`) ;
  - les noms au singulier, les verbes à l'infinitif, un nom d'action tel quel (`lex:mort`, `lex:creation`), sans le
    remplacer par son verbe ;
  - les espaces, les apostrophes et les traits d'union deviennent un souligné : `lex:still_life`, `lex:arme_d_hast`,
    `lex:pear_tree`, `lex:faire_l_aumône` ;
  - une locution verbale garde ses mots (« faire l'aumône » : `lex:faire_l_aumône`) ; un participe suivi de sa
    préposition, qui porte une relation, aussi (« dotés de » : `lex:doté_de`).

  Le sens du mot reste **ouvert** : n'en choisissez pas un. La polysémie d'un mot n'est pas une lecture (§ 8).
- **Dans une union** (énumération, synonymes, et la restitution d'une ellipse) : chaque terme est **un seul** type,
  composé s'il a plusieurs mots, sans autre condition (« ugly old woman, hag » : `{"union": ["lex:ugly_old_woman",
  "lex:hag"]}` ; « contes et contes de fées » : `{"union": ["lex:conte", "lex:conte_de_fées"]}`). Ne décomposez pas un
  terme d'union en type et propriétés : le référent unique ne pourrait plus porter l'union, et deux référents sans
  `disjonctions` exigeraient les deux termes à la fois.
- **Un mot ou plusieurs ?** Hors d'une union, un groupe de mots s'écrit en **un seul** type composé si une source le montre : l'autre
  langue le dit d'un seul mot (« seau à rafraîchir le vin », « wine-cooler »), ou les mots-clés le donnent entier, ou
  c'est un mot de genre du § 4.1 (« still life », « nature morte »). Sinon, il se décompose : la tête comme type, les
  adjectifs comme `propriete`, les compléments comme `relation`.
- **`oc:<identifiant>`** : un sens que le libellé **marque** et qu'aucun lemme ne donne (§ 5.4). Il se déclare dans
  `concepts`.
- **Une union** `{"union": [T1, T2]}` : un type disjonctif sur un même référent (énumération, synonymes). **Une
  conjonction** `{"conjonction": [T1, T2]}` : seulement pour des épithètes coordonnées (3.12, « vierge et martyre ») ;
  les autres types d'un même référent sont des éléments `type` distincts (§ 5.13).
- Les relations prennent le mot du libellé : `lex:of`, `lex:with`, `lex:on`, `lex:as`, `lex:de`, `lex:avec`, `lex:en`,
  `lex:'s` ; un participe et sa préposition, ensemble (`lex:doté_de`, `lex:armed_with`).

### 5.3 Les noms propres

- Un individu nommé s'écrit avec un **nom** (`nom`), pas avec un type. Un nom peut avoir **plusieurs clés** : une
  liste, dans l'ordre qui suit.
- **Les clés, dans l'ordre :**
  1. si la notation porte un nom entre parenthèses et que la figure est celle de la notation, cette clé d'abord, telle
     quelle, dans les deux langues (« 11H(MACARIUS)84 » en français : `MACARIUS` d'abord) ;
  2. puis le nom tel que le libellé l'écrit, en majuscules, sans accents, les mots séparés par des espaces
     (`MACAIRE`) ; un trait d'union est gardé (`JESUS-CHRIST`) ;
  3. puis chaque **variante** que le libellé donne : entre parenthèses (« Remigius (Rémi) » : `REMIGIUS`, `REMI` ;
     « Our (Ur) » : `OUR`, `UR` ; « (Machaire) » : `MACHAIRE`), ou par des lettres entre parenthèses (« Mithra(s) » :
     `MITHRA`, `MITHRAS`).
  Une clé n'apparaît qu'une fois. Un seul nom s'écrit en chaîne (`"CHRIST"`), plusieurs en liste
  (`["HYPERIDES", "HYPERIDE"]`) ; la première clé est la clé du nom, les suivantes ses variantes.
- **Un surnom** (« (le Grand) », « the Great », « the Elder ») ne fait pas de clé à part et n'est pas un élément : il
  appartient à la désignation, que la clé de la notation porte déjà. Une **origine** (« d'Égypte », « of Rheims ») n'est
  pas une clé : c'est une relation vers un lieu (3.7).
- **Un groupe nommé** par la notation (« 11H(MARTYRS OF MAROC) ») : un seul référent de sorte `entite`, avec la clé de
  la notation.
- Un titre (« St. », « saint ») ne fait pas partie de la clé : c'est un type (`lex:saint`), en plus du nom.
- Un nom commun à majuscule (« the Seven Deadly Sins », « the Archangels ») est un **type**.
- **Un groupe de figures : nom ou type ?** C'est un **nom** (des clés, référent de sorte `entite`) si la notation le
  porte entre parenthèses (« 11H(MARTYRS OF MAROC) »), ou si le libellé et l'autre langue l'écrivent tous deux avec une
  majuscule et sans article indéfini (« les Hécatonchires (Centimani) », « the Centimani (Hecatoncheires) » : clés
  `HECATONCHIRES`, `CENTIMANI`). Sinon, c'est un **type** : l'autre langue l'écrit en minuscule (« the Archangels »,
  « les archanges ») ou le traduit par un nom commun. Le 2.1 et ce paragraphe disent la même chose : une variante
  entre parenthèses d'un nom de groupe est une clé.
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
- **Un nom d'action** (« mort », « creation », « apotheosis », « béatification ») : un événement de prédicat le nom
  (§ 5.2). Le complément en « of », « de » prend le rôle que lui donnerait le verbe correspondant : **patient** si le
  verbe est transitif et que le complément en est l'objet (« creation of the earth », « apotheosis of X »,
  « canonisation du saint »), ou si le verbe est intransitif et que le complément subit l'état ou le changement
  (« death of X », « suffering of X ») ; **agent** si le verbe est intransitif et que le complément accomplit l'action
  (« the dance of Salome », « la prière de X »).
- **Le passif** : le complément d'agent (« par une chienne ») est l'agent ; le sujet (« l'enfant Cyrus ») est le
  patient.
- **Le résultat d'une transformation** (« métamorphoses en îles », « turned into a tree ») n'a pas de rôle dans le
  langage. Pas de construction (le « en » de résultat n'est pas un D5). Φ : l'événement (`lex:métamorphose`), le
  résultat comme référent (`lex:île`), et un élément `autre` de description « résultat de la transformation », qui
  porte sur l'événement et le résultat, `mots` : la préposition (« en », « into ») ; limite L5. Ne le mettez pas en
  `theme`. Les êtres transformés, que le libellé ne dit pas, ne sont pas dans Φ.
- **Le compagnon** d'une action (« avec une armée ») n'a pas de rôle : une `relation` `lex:avec` de la figure vers lui
  (3.6). Jamais un second agent.
- **Le discours rapporté** (« Gamaliel dit de prendre garde », « A voice says: … ») : l'événement de parole, son agent,
  et son contenu comme **un référent de sorte `concept`**, rôle `theme`, de type le contenu (`lex:prendre_garde`). Le
  contenu n'est pas figuré : n'écrivez ni son événement ni ses participants.
- **Un cadre de lieu sans verbe** (« à l'extérieur », « out of doors ») : une `relation` (`lex:à`, `lex:out_of`) de la
  figure ou de la scène qu'il situe vers un référent de lieu (`lex:extérieur`).
- En forme `nr1`, un événement est une variable de sorte `processus` (ou `changement`, `etat` si c'est évident) avec un
  atome `type` ; la sorte d'un événement n'entre pas dans les comparaisons.

### 5.7 Les relations

Une relation va **de** la tête **vers** le complément : du possédé vers le possesseur (« his children » : des enfants
vers Mercure), de la figure vers l'objet (« woman with a child » : de la femme vers l'enfant), de la figure vers le lieu
(« on the Mount of Olives »).

### 5.8 La distinction des référents

Écrivez `distincts` (forme schéma) ou `distinct` (forme `nr1`) entre deux référents que le libellé présente comme deux
figures : les termes d'une coprésence, un possesseur et un possédé, l'agent et le patient d'un verbe non réfléchi, une
figure et son compagnon (3.6). Jamais entre une figure et sa propre apparence (3.9).

**« l'autre », « the other »** (« debout sur une jambe, l'autre jambe à l'avant ») : un second référent du même type,
et `distincts` entre les deux ; pas de propriété `lex:autre`.

**Une appartenance que le libellé ne dit pas** ne s'écrit pas. « debout sur une jambe, l'autre jambe à l'avant - AA -
figure féminine » (31AA2623) : les jambes ne sont reliées à la figure par aucune relation de possession ou de partie ;
Φ dit seulement ce que dit le libellé (la figure, debout `lex:sur` une jambe, l'autre jambe `lex:à` l'avant).

### 5.9 Le facultatif et les exemples

« sometimes », « usually », « often », « e.g. », « for instance », « may be shown », « possible attributes »,
« p.ex. », « parfois », « souvent », « il se peut que », « attributs possibles » : la partie qu'ils introduisent n'est
pas exigée. Elle va dans `elements_facultatifs` (les mots, le marqueur), hors de Φ, et elle ne donne **aucune
construction**. « la Dormition : Marie … (il se peut que Jean l'Évangéliste soit représenté dormant ou songeur) » : la
parenthèse entière est facultative.

### 5.10 Les conditions des ancêtres

Voir 5.1. Une condition du parent que le libellé **répète** est dans Φ (marquée `non_distinctif`) ; une condition qu'il
ne répète pas va dans `contexte_ancetres`.

### 5.11 L'héritage

Un référent que le libellé suppose sans le nommer (5.1) porte `"herite": true` et n'a pas de `mots` (ou les mots du
pronom qui le reprend). Citez sa source dans les `indices` d'une construction, ou dans le commentaire.
- Hérité **du parent** (l'antécédent d'un pronom, la figure d'une subdivision) : `non_distinctif`.
- Hérité **de la notation** seule, parce que le libellé n'est que le gabarit du parent (« 25G3(PEAR-TREE) » : « trees
  (with NAME) ») : c'est la `difference` (§ 4.9, § 6).

### 5.12 Les deux formes d'écriture

**La forme par défaut est `schema_controle`.** N'employez `nr1` que si la lecture demande une négation ou une
quantification à variables locales qu'on ne peut pas écrire en éléments. Deux fiches qui écrivent la même lecture
dans deux formes différentes ne se comparent pas mécaniquement.

Les deux formes sont acceptées par le schéma, et se convertissent l'une dans l'autre ; le choix entre elles suit la
règle ci-dessus, non une préférence.

**La forme `schema_controle`** (la plus courante) : une liste d'**éléments**, conjoints, et des `disjonctions`
facultatives.

| nature | champs | équivalent `nr1` |
|---|---|---|
| `referent` | `sorte`, `type` et/ou `nom` | `type(?x) : T`, `nom(?x) = K` |
| `evenement` | `predicat` | une variable d'événement et son `type` |
| `role` | `evenement`, `role`, `participant` | `role(?e, ?x) = R` |
| `relation` | `de`, `relation`, `vers` | `relation(?x, ?y) : T` |
| `type` | `porte_sur`, `type` | `type(?x) : T` (un type de plus sur un référent déjà posé, § 5.13) |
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
pas conjoints au reste : ils ne valent que là. De même pour les éléments cités dans l'`aspect` d'un `theme` (4.3).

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

Illustration de la syntaxe (24C216 ; la fiche exemplaire, elle, est écrite en `schema_controle`) :

```json
{"forme": "nr1", "variables": [["m", "individu"], ["y", "entite"]],
 "formule": {"et": [
   {"pred": "nom", "args": ["?m"], "valeur": "MERCURY", "marque": "difference", "mots": "Mercury"},
   {"pred": "type", "args": ["?y"], "type": "oc:enfant_de_planete", "marque": "non_distinctif", "mots": "children ('Planetenkinder')"},
   {"pred": "relation", "args": ["?y", "?m"], "type": "lex:of", "marque": "non_distinctif", "mots": "his"},
   {"pred": "distinct", "args": ["?m", "?y"], "marque": "non_distinctif", "mots": "and"}]}}
```

### 5.13 Pour que deux écritures d'une même lecture se ressemblent

- **Une figure, un référent.** Deux mentions d'une même figure dans le libellé (le nom et une apposition, le nom et le
  générique du gabarit, une catégorie et son espèce, X et son apparence Y) font **un seul** référent, avec plusieurs
  types. N'écrivez `meme` que si deux référents distincts du libellé doivent se rejoindre et qu'aucune autre écriture
  n'est possible.
- **Où va chaque type.** L'élément `referent` porte le **nom** s'il y en a un, et alors aucun type ; sans nom, il porte
  le **premier type** dans l'ordre du libellé (une union, pour une énumération ou des synonymes). Chaque autre type de
  la même figure est un élément **`type`** qui porte sur le référent, avec sa propre marque et ses propres `mots`.
  11D3281 : `e1` référent, nom `CHRIST` ; `e2` type `lex:woman`, porte sur `e1`. Un titre (« St. ») et un générique
  sont des éléments `type`.
- **La sorte d'un référent** : `individu` pour une figure ou une chose nommée au singulier ; `entite` pour un pluriel, un
  nom collectif (« army », « armée ») ou un groupe nommé ; `collection` seulement avec un `nombre` (4.6) ; `concept` pour
  ce qui n'est pas figuré (l'aspect d'un thème, le contenu d'une parole).
- **Pas d'élément pour la ponctuation ni les gabarits** : « : », « ~ », « - », « (story of) », « (with NAME) » n'ont
  pas de `mots` d'élément, sauf le `theme` d'un « ~ » (mots : `~`).
- **Les `mots`** d'un élément sont les mots du libellé qui le disent le plus directement : le nom pour un référent, le
  verbe ou le nom d'action pour un événement, la préposition pour une relation, le possessif pour une possession.

---

## 6. Le marquage : `difference` ou `non_distinctif`

Chaque élément de Φ (chaque atome en forme `nr1`) est marqué.

**La règle.** Un élément est `non_distinctif` si :
- le libellé d'**un** parent l'implique (s'il y a deux parents, il suffit de l'un des deux) ; ou
- **toutes** les sœurs de la feuille le contiennent ou l'impliquent, quand il y a au moins une sœur ; ou
- il est hérité du parent (§ 5.11).

Sinon, il est une `difference` : ce qui distingue la notation de ses sœurs.

**Les cas limites.**
- **Une seule sœur** : « toutes les sœurs » est cette sœur. « St Hommebon fait l'aumône aux pauvres », sœur unique
  « St Hommebon habille les pauvres » : les pauvres sont `non_distinctif`, l'aumône est la `difference`.
- **Aucune sœur** : seul le parent compte.
- **Aucun parent ni sœur** : tout est `difference`.
- **Deux parents** (lettres doublées, § 4.10) : la notation est souvent l'intersection de ses deux parents. Il est
  permis, et fréquent, qu'**aucun** élément ne soit une différence (« parts of fruit of fabulous plant » sous « parts of
  a fruit » et « fruits of fabulous plants »). Un élément qui relie ce que dit un parent à ce que dit l'autre (un rôle,
  une relation) est `non_distinctif` quand le **parent qualifié** fixe ce rattachement (§ 4.10) : « brigandage - GG -
  femme » (44GG522) : le brigandage vient de 44G522, la femme de 44GG52, et le rôle `agent` de la femme est
  `non_distinctif`, parce que 44GG52 « bandit - GG - femme » fait de la femme l'auteur.
- **Un élément hérité de la notation** seule (« trees (with NAME) » pour 25G3(PEAR-TREE)) : `difference`.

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
| **L5** réciprocité, rôles absents | « l'un l'autre » ; les rôles expérient, bénéficiaire, **résultat** ; `porteur` et `co_agent` (le compagnon s'écrit par une relation `lex:with`, 3.6 : ce n'est pas une limite) | « X and Y embracing », « dispute between », « métamorphoses en îles » |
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

**Deux lectures qui ont le même Φ n'en font qu'une** (§ 3, préambule) : ne les listez pas deux fois, et ne marquez
pas l'unité ambiguë pour un simple choix de nom de fonction.

**Les règles de gabarit du § 4.9** (le générique qui reprend X, le tiret, « (story of) ») et des lettres doublées
(§ 4.10) s'appuient sur des sources de la feuille (le parent, les sœurs) : elles ne font pas de point d'ambiguïté.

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
| `version_schema` | `fiche-banc-definitions/2.1` |
| `version_guide` | `2.1` |
| `unite` | `id` (celui de la feuille), `notation`, `langue` |
| `annotateur` | votre pseudonyme |
| `constructions` | `id` (`c1`…), `fonctions`, `etendue` (§ 2.2), `precisions` (pour chaque fonction, une **liste** de valeurs (une seule, sauf pour `deux_points_aspects`, une par marque) : `{"deux_points_aspects": ["aspect", "categorie"]}`), `precisions_en_alternative` (pour une ambiguïté entre précisions, au moins deux valeurs : 4.6), `restitution` (ellipse), `description` (autre), `indices`, `contre_indices` |
| `concepts` | les sens marqués (§ 5.4), s'il y en a |
| `contexte_ancetres` | § 5.1 (liste vide s'il n'y en a pas) |
| `lectures` | `id` (`l1`…), `paraphrase`, `choix` (pour chaque construction concernée : `{"fonction": …, "precision": …}`), `phi`, `elements_facultatifs`, `representabilite` |
| `lectures_ecartees` | § 8.2 (liste vide s'il n'y en a pas) |
| `ambiguite` | `aucune` ou `intrinseque` |
| `confiance` | `haute`, `moyenne` ou `basse` |
| `commentaire` | § 9 |

**Les contrôles.** Le schéma vérifie les listes fermées et les champs obligatoires. Un script vérifie en plus :
- chaque `etendue` et chaque `mots` (non hérité) est une sous-chaîne exacte du libellé ;
- les identifiants sont uniques, et chaque référence à un élément ou à une construction existe ;
- chaque construction à plusieurs fonctions, ou à précisions en alternative, a son `choix` dans chaque lecture, et ce
  choix est l'une de ses fonctions, avec l'une de ses précisions en alternative ;
- l'étendue d'une construction D8 ou D9 est le libellé entier, et une construction D9 a autant de précisions que de
  marques « : » et « ~ » ;
- un élément `type` porte sur un référent ; un référent qui a un nom ne porte pas de type (§ 5.13) ;
- en forme `nr1`, chaque variable est déclarée et employée ;
- chaque concept `oc:` employé est déclaré ;
- `q_ref` est une requête bien formée du langage (§ 7.1).

Une fiche qui échoue à un contrôle se corrige avant d'être rendue.

**Les fiches exemplaires** (`exemples/`) :

| fiche | ce qu'elle montre |
|---|---|
| `11P3152_en.json` « monks and nuns » | une énumération (sorte `entite` pour un pluriel) ; une lecture écartée par les enfants |
| `24C216_en.json` « Mercury and his children ('Planetenkinder') » | deux déclencheurs, D1 (coprésence) et D4 (possession) ; une glose qui n'est pas une construction ; un sens marqué |
| `11D3281_en.json` « Christ as woman » | « X as Y », même figure : un référent et un élément `type` ; le contexte du parent hors de Φ ; un `choix` avec précision dans une lecture écartée |
| `11Q73213_en.json` « godfather and godmother » | une ambiguïté intrinsèque : énumération ou coprésence, et le `choix` de chaque lecture |
| `73C9_en.json` « Christ and prayer » | une rubrique thématique, non représentable (L1) |
| `71F2_en.json` « Judges 6-12 » | une référence textuelle, non représentable (L2) ; une lecture écartée par le parent et les enfants |
| `98B(HYPERIDES)68_fr.json` « Hypéride, l'orateur - mort d'un personnage de l'antiquité classique » | une subdivision (D8) ; le tiret et le générique du gabarit : un seul référent, sans `meme` ; les clés de nom ; un groupe de mots décomposé |
| `47D8(PLANE)_en.json` « tools, aids, implements ~ crafts and industries: plane » | une notation à nom sans D8 ; deux D1 ; un D9 à deux précisions ; un « ~ » non distinctif qui reste non représentable |
| `45C14(LANCE)_fr.json` « armes à manche et d'hast : lance » | une tête élidée (D13, `tete_elidee`) ; des termes de plusieurs mots dans une union ; la catégorie en élément `type` |
| `97I_fr.json` « métamorphoses en îles » | aucun déclencheur : le « en » de résultat ; le résultat en élément `autre` (L5) |
