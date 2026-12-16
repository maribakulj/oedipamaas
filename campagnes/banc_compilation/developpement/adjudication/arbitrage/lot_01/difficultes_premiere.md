# Lecture première, lot 01 (développement) : difficultés et critères adoptés

Arbitre `A1`, premier temps seulement (GUIDE_ADJUDICATION.md § 3). Ces notes ont été écrites d'après les feuilles de
phase 1, le guide d'annotation v2.1, le schéma, les fiches exemplaires et l'errata. Je n'ai rien vu d'autre. Ce ne sont
pas des règles : je n'ai rien écrit dans `journal_regles_dev.md`.

- 49 fiches, dans `premiere/<id>.json`, `annotateur` : `A1-premiere`.
- Chaque fiche passe le schéma 2.1 (Draft 2020-12, `python3 -I`) et les contrôles croisés du § 10, plus le contrôle R-F1
  et la règle fixe du § 7.2.
- Le script de contrôle est dans mon brouillon (`valide.py`). Ses contre-épreuves sont toutes rejetées : un mot hors du
  libellé, un D8 partiel ou absent, R-F1, une q_ref mal formée, un type posé sur un événement, une clé avec « & ».

## 1. Les critères généraux que le guide ne donne pas

| # | critère adopté | unités | paragraphe du guide |
|---|---|---|---|
| K1 | **Notation qui nomme deux personnes** : X est le couple. Chaque personne est un référent, avec `distincts` entre elles. Le générique du gabarit et les rôles s'appliquent à chacune. **Clés** (E-3) : la clé de la notation est partagée au « & », chaque figure prend sa part (JUSTA / RUFINA, HERO / LEANDER), puis vient la forme du libellé. | c464c93d, 9f0a500b, c52968b2, 61e1918e | 4.9, 5.3, E-3 |
| K2 | **Un D2 exige une même action** partagée par les figures. Un nom d'action au pluriel distributif (« the deaths of P and P ») ne fait pas de D2 : un événement par figure. Une seule action avec plusieurs figures en patient (« offering of a boar, a ram and a bull ») fait un D2. | d4525625, 31b99c28 | 2.1 (D2), 3.5 |
| K3 | **« and », « et » ou « ; » entre deux groupes verbaux ou deux propositions** qui ont le même sujet : je relève un D1 de fonction `autre`, avec une description fixe, et Φ est la conjonction. Ce cas revient souvent : le guide devrait peut-être lui donner une fonction. | 13bd446c, d75019c5 (deux D1), 9609632f, 39721c31 | 2.1 (D1), 4.8 |
| K4 | **Des noms et des titres d'une même figure séparés par des virgules** (« Cybèle, Rhéa Cybèle, Grande Déesse, Mère des Dieux » ; « Bacchus (Dionysus), Liber ») sont des appositions, sans D1 : les noms deviennent des clés, les titres des types. | a7057432, d072781f | 2.1, 5.3 |
| K5 | **« De même nature » se lit strictement.** Un nom et un participe (« veneration, honoured by ») ne font pas de D1. Dans « aspects…, aspects…, en tant que protecteur de », le D1 ne couvre que les deux noms. Un gérondif et un groupe nominal (« learning to walk, the first steps ») sont tous deux nominaux : ils font un D1. | 9f0a500b, c52968b2, 16cf738b | 2.1 (D1) |
| K6 | **Le « en » de lieu ou de manière** (« en Inde », « en mission », « en plein air ») n'est pas un D5. Seul le « en » qui veut dire « en tant que » en fait un. | 13bd446c, 25082dfd | 2.1 (D5), 3.9 |
| K7 | **Un participe d'état** devient une `propriete` au lemme du participe (lex:bent, lex:couché), comme lex:doté_de. **Un participe qui a des participants** devient un événement à l'infinitif. | 2b8695e9, bd616288, 080c0b53 | 5.2, 5.6 |
| K8 | **Un ordre ou un encouragement suivi d'une infinitive** se traite comme un discours rapporté : le contenu est un concept, au rôle theme, et il n'est pas figuré. Joab n'est donc pas un participant, et il n'y a pas de D2. | 3e88ceea, 13bd446c | 5.6 |
| K9 | **Le nom d'une scène suivi d'une apposition descriptive** ('Suovetaurilia', offering of…) donne deux événements, sans lien entre eux, sur le modèle de la Dormition. Le schéma n'a pas d'élément `type` pour un événement, et Q interdit les contraintes sur un événement. | 31b99c28 | 4.3, 5.13 |
| K10 | **Les mots qui ne s'emploient qu'au pluriel** dans ce sens (toilettes, cabinets, matines) gardent la forme plurielle comme lemme : le singulier serait un autre mot. | 09e564f7, e26fa5fe | 5.2 |
| K11 | **« early life », « infancy », « upbringing », « exploits »** ne sont pas dans la liste des mots de rubrique : ce sont des noms d'action ou d'état, donc un événement. « vie », « life-story », « aspects », « addition », « adjonctions » sont des rubriques, donc un theme. Si « early life » se lisait comme « vie », la lecture deviendrait non représentable. | a5a40281, 725bc7f2, 12b8e4bf, 61e1918e | 4.9 |
| K12 | **Une institution** (une congrégation) n'est pas une figure : « of » suivi d'une institution donne une relation, sans D4. | 422f0595 | 3.7 |
| K13 | **« de » de composition** (« troupe de cavaliers ») ne fait pas de D4, même si le complément est une figure : c'est le contre-indice « de contenu » du 3.7. | 7f077dd1 | 3.7 |
| K14 | **Le partitif « the fifth of the seven angels »** fait un D4 (appartenance) et un D13 (`tete_elidee`). Un ordinal (« fifth », « 5th ») est une propriété, au lemme écrit. | 080c0b53, c217dd8f | 3.7, 3.11, 4.6 |
| K15 | **« incarnation of X »** fait un D4, mais sans `distincts` : une incarnation est une forme du dieu, par analogie avec l'apparence du 5.8. | c217dd8f | 3.7, 5.8 |
| K16 | **Un mot de genre avec son adjectif** (« ideal landscapes ») forme un seul type de genre, parce que genre(T) n'a pas de variable à laquelle attacher l'adjectif. | 69f27e80 | 4.1, 5.2 |
| K17 | **Le sujet implicite d'une posture**, quand ni le libellé ni le parent ne le nomment (« standing on one leg… »), ne peut pas devenir un référent : un référent exige un type ou un nom. J'écris un événement sans rôle, et une relation qui part de l'événement (« la scène », 5.6). | 2b8695e9 | 5.1, 5.6 |
| K18 | **Le libellé du parent est fautif dans la langue de l'unité** (E-4 : « (histoire d') Ino ») : je prends l'autre langue du parent pour le marquage et pour les indices. | c52968b2, 61e1918e | § 6, E-4 |
| K19 | **« Le parent l'implique » couvre l'inclusion lexicale** : une marche est un déplacement, Israël désigne les Israélites, « incendier » implique un incendie allumé. À l'inverse, **un parent qui énumère des personnages** (« Ajax, Ulysses, Polyxena… ») n'en implique aucun. | a335ca51, 685d0db9, df117a4f, d4525625, 39721c31 | § 6 |
| K20 | **Une même marque répétée** dans le libellé, avec une étendue identique (« (hors du contexte biblique) » deux fois) : je relève un seul D10 et j'écris un seul élément exclusion. | 068fbe36 | 2.1, 2.2 |
| K21 | **Un enfant qu'aucune lecture du libellé ne couvre** (une apothéose sous « suffering, misfortune » ; les sauterelles sous la cinquième trompette) relève de la hiérarchie. Je ne m'en sers pas pour exclure une lecture. | d072781f, 080c0b53 | 8.2 |
| K22 | **L'expérient** (« vision of », « sees ») n'existe pas dans le schéma : j'écris `agent`. | bfe56341, 39721c31 | 5.6, L5 |
| K23 | **Une épithète d'ensemble ou une cardinalité dans l'aspect d'un « ~ »** : l'aspect n'est pas figuré, ce qui exclut `cardinalite_figuree`. Hors d'un aspect, sans source, les deux restent (4.6). | 7f077dd1, 080c0b53 | 4.3, 4.6 |

## 2. Les unités en difficulté

**Confiance basse**
- **28dfa2c2** « l'Amour : 'Frau Minne' et autres allégories ».
  - La précision du « : » est incertaine. L'enfant « château d'Amour » m'a fait écarter `categorie` au profit de `contexte_restrictif` et d'un symbole (L9).
  - Le D11 « autres » donne un résidu logiquement absorbé (A ou (B sauf A) = A ou B), que la règle fixe rend pourtant non représentable.
- **422f0595** Vincent de Paul. Je n'ai pas de fonction exacte pour un D1 entre deux institutions. Les congrégations, référents de Φ, deviennent exigées dans l'image.
- **c52968b2** Héro et Léandre, aspects. La liste a trois termes et le troisième n'est pas de même nature. Les enfants imposent une union : j'ai écrit une disjonction (theme | type protecteur).
- **a7057432** Cybèle. Le D1 est écarté au profit d'appositions (K4). « Mère des Dieux » fait un D4 qui exige les dieux dans l'image, ce qui est fort pour une épithète.
- **fcef9c32** « (mother-love) ». C'est une glose sans déclencheur. Je l'écris comme un état sans rôle ; la lier à la mère (porteur, L5) ou en faire un theme (L1) changerait la classe.
- **2f3282c9** « year divided into two seasons ». Les enfants excluent `cardinalite_figuree`, et `epithete_d_un_ensemble` laisse « two » hors de Φ. Φ ne se distingue plus de 23G3 : c'est une lacune du guide pour un numéral qui compte les parties d'une division.
- **080c0b53** La cinquième trompette. J'ai déclaré une ambiguïté intrinsèque entre cardinalité et épithète d'ensemble (4.6), avec un D4 et un D13 sur « the fifth ».

**Notation à deux personnes** (K1 et E-3)
- **c464c93d** Juste et Rufine, **9f0a500b** et **61e1918e** Héro et Léandre. Le guide ne dit pas comment écrire une telle notation.
- Le gabarit au singulier (« la sainte ») est appliqué aux deux personnes.
- Le motif `cle_nom` refuse « & » : la clé de la notation est partagée entre les deux figures.

**Ambiguïté déclarée**
- **69988e27** « centaures (en général) ». La sœur 92L72 suggère la lecture résiduelle, et aucune source n'exclut l'une ou l'autre. Deux lectures sont gardées (règle v1 du 4.5).

**Autres doutes**
- **2b8695e9** : le sujet de la posture est implicite (K17). La fonction est `autre` plutôt que `epithetes_coordonnees`, parce que la jambe n'est pas une figure.
- **d4525625** : pas de D2 pour « deaths » (K2). Pas de `source_texte` : la référence à Ovide est dans la notation, non dans le libellé.
- **31b99c28** : le nom du rite reste sans lien avec l'offrande (K9). Le D2 porte sur trois animaux.
- **a5a40281, 725bc7f2, 12b8e4bf** : « early life » est-il un événement ou une rubrique (K11) ? La classe de représentabilité en dépend.
- **13bd446c, 3e88ceea** : discours rapporté par analogie (K8).
- **685d0db9, a335ca51** : le marquage non distinctif des Israélites repose sur « Israël » dans le parent (K19). « come to war » est pris comme locution verbale ; l'adversaire est une relation lex:against.
- **7f077dd1** : « de » de composition (K13) ; les numéraux sont dans l'aspect (K23).
- **69f27e80** : le genre est composé (K16), et tout est non distinctif (deux parents).
- **09e564f7, e26fa5fe** : lemmes au pluriel (K10). Les offices sont écrits comme des événements ; un référent serait défendable.
- **bace1f9b** : « Ker(es) » donne un nom à deux clés. La sorte `entite` est incertaine, car « (es) » marque aussi le nombre.
- **c217dd8f** : D4 sans `distincts` pour « incarnation of Vishnu » (K15).
- **d072781f** : l'enfant 92L169 (apothéose) n'est couvert par aucune lecture (K21).

## 3. Escalades

- Aucune escalade bloquante : chaque feuille est complète et lisible, et le guide a toujours permis une fiche valide.
- Les feuilles disent toutes « Notes : non disponibles dans la base » : aucune note n'a pu servir de source.
- J'ai suivi les errata :
  - E-3 : les clés « & » sont partagées (K1) ;
  - E-4 : le parent de 95B(HERO & LEANDER) est pris en anglais (K18).
