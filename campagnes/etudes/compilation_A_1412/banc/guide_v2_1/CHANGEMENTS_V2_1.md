# Les changements de la version 2.1 du guide d'annotation (15/12)

**Ce document n'est pas pour les annotateurs.** Il est pour l'orchestrateur, l'arbitre et la revue.

**Les entrées**, toutes de la partition de développement :
- `banc_compilation/developpement/pilote/accord_v2/RESULTATS_ACCORD_V2.md` : κ de la fonction 0,967 [0,92 ; 1,00] ;
- les points que C et D ont relevés, tels que l'orchestrateur les transmet ;
- les fiches de C et D (`annotations_v2/{C,D}/fiches.json`), lues pour les seules unités citées.

La v2 (`../guide_v2/`) n'est pas modifiée. `CHANGEMENTS_V2.md`, copié de la v2, reste comme l'historique de la v2.

**La nature de la révision.** Ce sont des clarifications seulement : aucune fonction nouvelle, aucun changement de
fondement. Le seul ajout au schéma de la fiche est une **valeur de précision**, `tete_elidee`, pour la fonction
`ellipse`. Ce n'est pas une fonction.

**La limite de la mesure.** Le κ du second pilote est optimiste : la v2 a été écrite en connaissant les désaccords de
ces mêmes unités. La v2.1 l'est davantage encore pour les unités citées ci-dessous. L'accord se remesure sur des
unités neuves.

---

## 1. Les onze points

| # | point | ce que C et D ont fait | la règle de la v2.1 | où |
|---|---|---|---|---|
| 1 | 97I « métamorphoses en îles » : D5 ou résultat ? | tous deux : D5 `autre_entite`, et Φ selon le 5.6 (élément `autre`, L5) | **Pas de D5** pour le « en » ou le « into » de résultat, après un nom ou un verbe de transformation. Φ : l'événement, le résultat comme référent, et un élément `autre` (« résultat de la transformation », `mots` : la préposition), L5. Les êtres transformés, non dits, sont hors de Φ. | § 2.1 (D5 et non-déclencheurs), 3.9, 5.6 ; fiche `97I_fr.json` |
| 2 | 44B51 « popular representation » : D7 lexical ou sémantique ? | tous deux : pas de D7, par le parent et les enfants | **Lexical, avec un contre-indice prouvé par la feuille.** Un mot de la liste fait un D7, sauf si une source de la feuille montre qu'il ne désigne pas un genre de l'œuvre. Le sens que l'annotateur prête au mot ne suffit pas. Sans source, le D7 se relève. | § 2.1 (D7), 4.1 |
| 3 | Synonymes ou énumération : la règle contre l'exemple | C : synonymes (mot-clé seul) ; D : énumération (exemple du guide) | La règle est gardée, et précisée. Une source suffit : (1) l'autre langue a moins de termes ; (2) les mots-clés contiennent **un seul des termes entiers**, au lemme près, et aucun autre ; (3) « i.e. », « or ». **L'exemple est corrigé** : « apotheosis, deification » est un cas de synonymes (98B(CATILINE)69 ; C avait raison). « specific aspects, allegorical aspects » (96A347) est une énumération : « allegory » n'est pas un terme. | 3.2 |
| 4 | 45C14(LANCE) : précision de la tête élidée | tous deux : `autre` | Nouvelle **valeur** de précision `tete_elidee` (schéma 2.1). `tete_seule` est désormais défini (un modificateur élidé). `autre` n'est permis que si aucune des quatre ne convient. Φ : l'union des types composés, et « lance » en élément `type`. | 3.11 ; schéma ; fiche `45C14(LANCE)_fr.json` |
| 5 | Types composés ; catégorie d'un titre | « contes de fées » en un type (tous deux) ; la catégorie en référent (C : `concept`, D : `entite`) | (a) **Dans une union**, chaque terme est un seul type, composé s'il a plusieurs mots, sans autre condition. Hors d'une union, la règle du § 5.2 reste. (b) La catégorie dont un titre est l'espèce garde ses constructions (D1, D9), mais **n'est pas un référent**. Elle entre dans la `reference` du `source_texte`. (c) La `reference` reprend **telle quelle** la partie du libellé qui désigne le texte, catégorie comprise (aucune paraphrase). La fiche 71F2 est corrigée en conséquence (« Judges 6-12 »). | § 5.2, 3.10, 3.11 |
| 6 | 71C317, `co_agent` | tous deux : `representable_seulement_plus_forte`, L5 | **Confirmé**. Q écrit le participant en `agent` du même événement. `ajout` : « agent, et non seulement co-agent ». L'élément `co_agent` va dans `elements_hors_langage` (L5). | 3.5 |
| 7 | « of » + figure après un mot de rubrique ou un gabarit | tous deux : pas de D4 | **Pas de D4** quand le complément est le générique qui reprend X. Le lien est donné par le `theme` du mot de rubrique ou par le `sujet_oeuvre` du gabarit. | § 2.1 (non-déclencheurs), 3.7 |
| 8 | Groupe mythique : nom ou type ? | tous deux : nom (HECATONCHIRES, CENTIMANI ; MARTYRS OF MAROC) | C'est un **nom** si la notation le porte, ou si le libellé et l'autre langue l'écrivent tous deux avec une majuscule, sans article indéfini. Sinon, c'est un **type** (« the Archangels », « les archanges »). Le § 2.1 et le § 5.3 sont mis d'accord. | 5.3 |
| 9 | `lex:non_christian` ou `lex:non-christian` | tous deux : `lex:non_christian` | Le § 5.2 l'emporte. Le § 4.4 est corrigé (`lex:non_christian`, `lex:non_narratif`). | 4.4 |
| 10 | Possession non dite ; compagnons du D3 | 31AA2623 : tous deux sans possession ; C ajoute une propriété `lex:autre`, D non. 71F21865 : D met `distincts` entre la figure et l'armée, C non. 71C1112 : tous deux mettent les `distincts` et une relation par compagnon. | **Une appartenance non dite ne s'écrit pas.** « l'autre » : un second référent du même type et `distincts`, **sans** propriété `lex:autre` (D a raison). Compagnons : une relation `lex:avec` par compagnon ; `distincts` entre la figure et **chaque** compagnon qui est une figure ou un groupe de figures (D a raison) ; la figure est l'agent ; l'origine, le but et le lieu sont des relations **de la figure** vers un référent de lieu. | 3.6, 5.8 |
| 11 | 44GG522 : un rôle impliqué par l'intersection des deux parents | tous deux : `non_distinctif` | **Confirmé et écrit.** Un élément qui relie ce que dit un parent à ce que dit l'autre est `non_distinctif` quand le parent qualifié fixe ce rattachement. | § 6 |

## 2. Trois clarifications hors de la liste, tirées des désaccords mesurés

| point | constat | règle |
|---|---|---|
| 71H711 « Joab and his army marching… » | C : `coordination_entites` ; D : `composition_scene` (le seul désaccord de fonction restant, avec le point 3) | Un **verbe** commun n'est pas un complément commun : il fait un D2, et le D1 est une coprésence. `composition_scene` ne vaut que pour un lieu, un « with » ou un repère de l'image (3.4). |
| 71C317 « (in general) » | étendue : le libellé entier (C), la marque seule (D) | Une marque entre parenthèses a pour étendue **elle seule**. Une marque qui fait partie du groupe nominal (« other holy places ») s'étend à ce groupe (§ 2.2). |
| 91B3 « dotés de » | `lex:de` (C), `lex:doté_de` (D) : Φ différent | Un participe et sa préposition forment ensemble le type de la relation (`lex:doté_de`), comme une locution verbale (§ 5.2). |

## 3. Le schéma et les versions

- `fiche.schema.json` passe en `fiche-banc-definitions/2.1` (`version_guide` `2.1`). Le seul changement est la valeur
  `tete_elidee` de la précision `ellipse`, dans `precisions`, dans `precisions_en_alternative` et dans
  `valeur_precision`.
- `decision_arbitre.schema.json` passe en `decision-arbitre/2`, pour une seule raison : `version_guide` accepte
  désormais un numéro à deux niveaux (`^[1-9][0-9]*(\.[0-9]+)?$`). Rien d'autre ne change. L'exemple de décision suit.
- `GUIDE_ADJUDICATION.md` reçoit une ligne au journal des versions et le nouveau numéro de version ; son fond ne
  change pas.

## 4. Les fiches exemplaires

- Les 8 fiches de la v2 passent en version 2.1. Dans 71F2, la `reference` devient « Judges 6-12 » (point 5c).
- Deux fiches nouvelles, du pilote (partition de développement) :
  - `45C14(LANCE)_fr.json` : `tete_elidee`, une union de types composés, une catégorie ;
  - `97I_fr.json` : une unité sans déclencheur, le résultat en élément `autre`.

## 5. Ce qui ne change pas

La typologie et ses fonctions, Φ, les sept sources, la lecture stricte du savoir encyclopédique, les trois classes et
la règle fixe, les limites, le principe du marquage, l'adjudication, les décisions de la v1 et de la v2 (y compris les
points E1 à E9 de `CHANGEMENTS_V2.md`, qui restent ouverts tels quels).

## 6. Les points qui demandent l'avis de l'orchestrateur

- **F1. Un Φ identique peut être faux** (31D172 « ugly old woman, hag »). C et D ont écrit tous deux une énumération
  comme **deux référents conjoints**, sans union ni `disjonctions`. Ce Φ exige les deux figures, alors que le 3.1 dit
  qu'une seule suffit. L'accord est parfait, et la lecture est fausse. La règle (a) du point 5 rend désormais l'écriture
  correcte évidente : `{"union": ["lex:ugly_old_woman", "lex:hag"]}`. Mais la mesure d'accord ne vérifie pas la
  conformité au guide. **Je recommande un contrôle structurel** au script de contrôle de la fiche : une construction
  `enumeration` ou `variante_alternative` doit produire une union ou une disjonction. Je recommande aussi une revue des
  fiches du second pilote sur ce point.
- **F2. Les termes de plusieurs mots dans une union** (point 5a). L'avantage est une écriture simple et stable.
  L'inconvénient est un lemme composé (`lex:ugly_old_woman`) qu'un lexique ne connaît pas tel quel. L'autre option
  serait une décomposition par `disjonctions` de groupes d'éléments : elle est fidèle et transparente, mais plus
  complexe, et l'accord y est moins sûr. J'ai retenu la première, sous réserve.
- **F3. La catégorie d'un titre hors des référents** (point 5b). L'autre option serait un référent de sorte `concept`
  à côté du `source_texte`, comme C l'avait écrit. Elle donnerait une condition de plus à Φ, alors que le conte n'est
  pas figuré. La lecture est non représentable dans les deux cas (L2).
- **F4. Le départage par les mots-clés** (point 3). Il est mécanique, mais il dépend de l'indexation d'Iconclass,
  dont la complétude n'est pas garantie. L'autre option, qui écarterait le critère des mots-clés, ferait de « canapé,
  divan, sofa » une énumération. Φ est le même dans les deux options. Seul le κ en dépend.
- **F5. Des écarts restants, sans règle nouvelle.** Le Φ non identique de quelques unités tient à des points que le
  guide règle déjà : la sorte d'un référent non figuré (`concept`, § 5.13 : 12B64 « religions », 11I62(JESUS SIRACH)5
  « Old Testament ») ; le marquage d'éléments impliqués par un parent au sens large (Sichem, 71F21865). Je n'ai rien
  ajouté sur ces points.

## 7. Les contrôles

- Les 10 fiches exemplaires passent le schéma 2.1 et les contrôles croisés.
- Les contre-épreuves de fiche (34) et de décision (5) sont toutes rejetées ; les 3 témoins positifs sont acceptés.
- La recherche des termes du compilateur ne trouve rien dans les guides, les schémas et les exemples.
- `NOTATIONS_CITEES.txt` et `GROUPES_EXCLUS_SCELLE.txt` sont recalculés de la même façon qu'en v2 : 143 notations au
  lieu de 135, 134 parents au lieu de 127, 1081 notations dans les groupes au lieu de 1043. Ils comprennent les
  libellés cités du parent et des enfants de 44B51, et des correspondances exactes de mots isolés (« Old Testament »
  donne 71). Le point E9 de la v2 vaut aussi pour ces ajouts. Enfin,
  `SHA256SUMS.txt` couvre tous les fichiers du dossier, sauf lui-même.
