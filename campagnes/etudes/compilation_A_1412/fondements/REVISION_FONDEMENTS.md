# Révision ciblée de FONDEMENTS.md, § 3 : la coordination et ce que garantit une compilation (proposition du 14/12)

Rôle : architecte formel. Texte proposé, non appliqué. Base : `docs/FONDEMENTS.md` de main (545b12c), § 3.2 (ligne
« classe »), § 3.3, § 3.4, § 3.5. Les justifications et les exemples sont dans `TYPOLOGIE.md` (même dossier).

Chaque changement porte une marque :
- **[CONSERVATRICE]** : une correction qui ne fait que **retirer** des conclusions, en signalant `partielle` ou
  `non_prise_en_charge` une compilation dont la perte est démontrée. Elle applique la décision de la propriétaire du
  14/12 (« jamais une condition suffisante artificiellement affaiblie ») et le principe « sûr d'abord » du 24/11. Elle
  ne demande pas de nouvel arbitrage. Seule la vérification de la démonstration de chaque perte est requise.
- **[ARBITRAGE Ax]** : un changement des fondements, du sens des statuts ou des critères de certification, ou une règle
  qui **ajoute** des conclusions. La décision revient à la propriétaire ; les options sont en fin de document.

---

## 1. La contradiction à résoudre d'abord

- FONDEMENTS § 3.2, ligne « classe » : « , » et « and » font une union de classes.
- `definitions.pl` (en-tête de `definition/3`), décision de la propriétaire du 24/11 : « La définition est sûre
  d'abord […]. Une erreur de lecture rend une définition trop forte (un code manqué), jamais trop faible (un code
  faux). »
- `segments_complets/3` : « lus de la façon la plus exigeante quand la coordination est ambiguë (sûr d'abord) ».

L'union est la lecture **la plus faible** d'une coordination. Appliquée à une coordination dont la fonction n'est pas
reconnue, elle viole le principe du 24/11.

**Résolution proposée [CONSERVATRICE]** : le principe du 24/11 l'emporte. L'union devient une lecture parmi d'autres,
licite seulement quand la fonction « énumération » ou « alternative » est reconnue. Le défaut n'est pas la conjonction :
c'est l'abstention signalée (`coordination_non_resolue`).

---

## 2. Texte proposé

### 2.1 § 3.2, tableau des types de libellés : la ligne « classe » (remplace la ligne actuelle)

> | **classe** | un groupe nominal (« lion », « dead bird », « woman with a child ») ; « : » après une catégorie dont
> le terme défini est un hyponyme (« beasts of prey: lion ») | un référent figuré dont le type est sous la tête, avec
> ses modificateurs et ses compléments exigés. Le nombre grammatical est neutre ; un numéral ne l'est pas (§ 3.6). Une
> coordination se lit **selon sa fonction** (§ 3.6) : elle ne fait une union de classes que si elle est une
> énumération ou une alternative reconnue. Une coordination dont la fonction n'est pas reconnue n'est ni une union ni
> une conjonction : la définition est partielle. |

Les marques de cette ligne :
- « selon sa fonction », et la restriction de l'union : **[CONSERVATRICE]** ;
- le renvoi au § 3.6 pour les lectures positives autres que l'union : **[ARBITRAGE A1]**.

### 2.2 § 3.2 : les lignes voisines

**Ligne « rubrique »** (ajout en fin de la colonne « Reconnu par ») :

> … ; les intitulés **thématiques** « X and [nom d'action ou de notion] » dont les enfants détaillent le rapport
> (« Christ and prayer » : 73C91 à 73C93) ; les intitulés **textuels** dont la tête est une référence (« Judges 6-12 »,
> « Revelation 1-3 »)

Marques :
- reconnaître ces deux formes et les compiler `non_prise_en_charge` : **[CONSERVATRICE]** ;
- « atteinte par ses descendants », c'est-à-dire la clôture au codage : **[ARBITRAGE A5]**. Elle n'est pas implémentée
  aujourd'hui.

**Ligne « genre ou mode »** (remplace la colonne « Sémantique ») :

> un prédicat sur l'œuvre (classement, § 4.3), jamais un référent figuré. **Seuls les mots de genre** deviennent des
> prédicats ; les autres mots du libellé restent des conditions de figuration, exigées. Le **sujet** d'un genre
> (« 'portraits' of Christ », « representations of the Trinity ») est un lien entre l'œuvre et un référent, que le
> langage des requêtes n'exprime pas : une telle définition est partielle.

Marque : **[CONSERVATRICE]**.

**Ligne « individu »** (ajout) :

> Une **subdivision** d'une notation à nom (95A(CADMUS)21 « Cadmus and Harmonia ») a pour différence son libellé
> propre (§ 4.2). Ce libellé se lit selon son type ; une définition qui ne le lit pas est partielle.

Marque : **[CONSERVATRICE]**. Cette ligne doit être appliquée avant, ou avec, toute correction qui lirait le nom propre
de la subdivision comme un `nom` au lieu d'un `type` (`TYPOLOGIE.md` § 7, risque masqué).

### 2.3 § 3.3, tableau des parenthèses et connecteurs : les lignes modifiées

> | alternative | « or », « alternatively », « (or standing beside) », « and/or » | ensemble de graphes alternatifs,
> **entre constituants de même niveau** : « four or six wings » coordonne deux numéraux, non deux référents |

Marque : **[CONSERVATRICE]** (la portée de « or », vérifiée ; sinon la définition est partielle).

> | exclusion | « (not in biblical context) », « (except the earth) » | condition négative (§ 4.4). Tant que le défaut
> n'est pas implémenté comme hypothèse nommée, la définition est **partielle** : l'exclusion n'est jamais omise en
> silence |

> | classe résiduelle | « (other) … » | défaut en monde fermé (§ 4.4) ; même règle que l'exclusion |

Marque des deux lignes : **[CONSERVATRICE]**.

> | renvoi, numéro | « (Ripa) », « (Exodus 20:3-17) », « (11) » | hors définition **quand il est entre
> parenthèses** ; une référence qui est la tête du libellé en fait une rubrique textuelle (§ 3.2) |

Marque : **[CONSERVATRICE]**.

> | facultatif marqué | « sometimes », « usually », « possibly », « e.g. », « (or Mary alone) » | ni exigé ni
> ignoré : la condition **suffisante** peut l'exiger (un renforcement, sûr) ; la condition **nécessaire** ne l'exige
> jamais |

Marques :
- la règle sur la condition nécessaire : **[CONSERVATRICE]** (elle retire des réfutations) ;
- compiler une nécessaire distincte de la suffisante : **[ARBITRAGE A7]**, si la nécessaire sert un jour à réfuter.

**Ligne ajoutée** :

> | « : » d'aspects | « Christ and his twelve apostles: calling, mission and Transfiguration » | le terme après « : »
> n'est pas un hyponyme de la tête d'avant (dans K) : ce qui précède est un **contexte exigé**, non une catégorie
> impliquée ; non lu, la définition est partielle |

Marque : **[CONSERVATRICE]**.

### 2.4 § 3.4, l'héritage est typé (ajout d'un alinéa)

> Le parent, les sœurs et les enfants sont aussi des **sources de la lecture** du libellé (les contraintes C_Δ,
> `INTERPRETATIONS_ADMISSIBLES.md` § 5.1) :
> - le parent fixe le sens d'un mot (24C21 : « 'children', so-called 'Planetenkinder' ») ;
> - les sœurs fixent la fonction d'un gabarit de libellé ;
> - les enfants fixent le caractère thématique d'un intitulé.
>
> Deux sœurs dont les libellés ne sont pas synonymes ne peuvent pas avoir des conditions suffisantes équivalentes. Une
> telle collision montre que l'une au moins a perdu sa différence : leurs définitions sont partielles.

Marques :
- les sources de lecture : **[ARBITRAGE A6]** (c'est une proposition des Interprétations admissibles, à adopter) ;
- la collision de sœurs comme motif de `partielle` : **[CONSERVATRICE]**.

### 2.5 § 3.5, une définition par langue (ajout)

> Les deux libellés sont deux lectures de la même notation, et chacun est une source de la lecture de l'autre. Une
> divergence de **structure** entre les deux conditions suffisantes compilées prouve que l'une au moins est infidèle.
> Ces divergences sont : une union d'un côté et une conjonction de l'autre ; une relation présente d'un seul côté ; des
> nombres de référents différents. Les deux définitions sont alors **à adjuger** et ne fondent aucun code établi.

Marque : **[CONSERVATRICE]** (on retire ; on n'ajoute rien).

### 2.6 Nouveau § 3.6 : la coordination et les constructions voisines se classent

> Une coordination (« , », « ; », « and », « et ») et les constructions voisines n'ont pas une sémantique uniforme. Leur
> fonction se reconnaît par la grammaire du libellé, l'autre langue, la hiérarchie et les mots-clés. Chaque fonction a
> sa lecture :
>
> | fonction | exemple | lecture |
> |---|---|---|
> | énumération taxonomique | « hearth and stove », « beasts of prey: lion, tiger » | union de classes |
> | variante, alternative | « courtesan, hetaera », « or » | union |
> | coordination d'entités | « Scylla and Charybdis » (coprésence) | conjonction, avec distinction des référents |
> | composition de scène | « Christ and his apostles on the Mount of Olives » | conjonction des sous-graphes, référents partagés, complément commun distribué |
> | relation entre personnages | « X and Y embracing », « dispute between X and Y » | un événement et ses rôles |
> | relation personnage–objet | « woman with a child » | une relation ou un événement |
> | possession, parenté, appartenance | « Mercury and his children », « Christ showing his wounds » | le possédé **rattaché** au possesseur ; ni union, ni conjonction de types indépendants |
> | personnage et événement (thématique) | « Christ and prayer » | une rubrique (§ 3.2) |
> | rôle ou apparence | « Christ as woman », « Trinity as three persons » | la même figure, sous l'apparence ; ou une relation à un groupe |
> | référence textuelle | « Judges 6-12 » | une rubrique (§ 3.2) ; entre parenthèses, un renvoi |
> | ellipse | « miraculous activities and events », « Christ and Mary as bridegroom and bride » | la lecture reconstruite, selon sa fonction |
>
> Une fonction non reconnue, ou une lecture que le langage des requêtes n'exprime pas, rend la définition
> **partielle** (ou non prise en charge). Si plusieurs fonctions restent admissibles après les sources (le libellé,
> l'autre langue, la hiérarchie, les mots-clés, les notes), le libellé est **ambigu** ; la condition suffisante doit
> alors impliquer chacune des lectures admissibles.

Marques :
- le principe (fonction reconnue, sinon partielle) : **[CONSERVATRICE]** ;
- les lectures positives autres que l'union, avec leurs formes de requête (`TYPOLOGIE.md` § 3) : **[ARBITRAGE A1]** ;
- la règle de l'ambiguïté, c'est-à-dire la rencontre des lectures : **[ARBITRAGE A3]**.

### 2.7 Nouveau § 3.7 : ce que garantit une compilation

> Une condition suffisante compilée est **légitime** si elle implique la lecture fidèle du libellé, sous toute
> interprétation admissible et pour chacune de ses lectures. Elle l'est aussi si elle implique un affaiblissement de
> cette lecture que fonde une règle déclarée : la désignation (§ 4.2), ou une redondance attestée dans K. La direction
> inverse n'est jamais suffisante : une requête que la définition implique, sans l'impliquer elle-même, établit la
> notation sur un graphe où seule une partie de la définition est présente.
>
> Une compilation a cinq niveaux, qui ne se confondent pas :
> 1. la réussite syntaxique ;
> 2. la fidélité (l'équivalence à la lecture) ;
> 3. la conservation des contraintes ;
> 4. la validité comme condition suffisante ;
> 5. la qualification empirique.
>
> Seul un code dont la compilation atteint les niveaux 4 et 5 peut être établi. La qualification porte sur une
> **construction** et sa règle, non sur la forme de la requête.

Marques :
- la première phrase (le critère de légitimité) : **[CONSERVATRICE]**. C'est la condition de sûreté déjà impliquée
  par T21 (`LANGAGE_REFERENCE.md` § 3.11) ;
- les cinq niveaux comme statuts : **[ARBITRAGE A2]** ;
- la justification par construction plutôt que par forme : **[ARBITRAGE A2]**. Elle touche l'invariant I3 et les
  critères de certification ;
- la sorte « suffisante par règle » admise à la certification : **[ARBITRAGE A4]**.

---

## 3. Les corrections conservatrices, liste fermée (à implémenter d'abord ; spécification pour l'implémenteur)

Chacune rend `partielle` (ou `non_prise_en_charge`) une compilation aujourd'hui `compilee`, avec une raison nommée. Elle
n'ajoute **aucune** conclusion. Le test de chacune est un cas minimal de `PROTOCOLE_BANC.md` § 9.

| # | correction | raison à émettre | pertes visées |
|---|---|---|---|
| C1 | une coordination d'une classe (branche `classe`) ne fait une union que si la fonction énumération ou alternative est reconnue par des critères écrits (co-hyponymie dans K, mots-clés, autre langue, absence de possessif, de « as », de verbe, de nom propre d'individu) ; sinon la compilation est partielle | `coordination_non_resolue(Termes)` | P1, P12 |
| C2 | la couverture compte **tout mot alphabétique** hors classes fermées et métalangage, quelle que soit son étiquette (PROPN, NUM, INTJ, X, ADV comprises) ; un mot non couvert rend la compilation partielle, sauf s'il est dans un segment « e.g. » | `non_couvert(W)` | P4, P5, P7, P8, P10 |
| C3 | la branche `genre` : seuls les mots de genre (`genre/1`, `genre_mode/1`) deviennent des `genre(W)` ; tout autre mot plein rend la compilation partielle | `sujet_du_genre_non_representable` | P13 |
| C4 | la branche `gabarit` ne s'applique qu'à une notation dont la parenthèse **termine** le code ; une subdivision (suffixe après « ) ») dont le libellé propre n'est pas lu est partielle | `difference_non_lue` | P14 |
| C5 | le contexte avant le dernier « : » n'est abandonné que si le terme défini est un hyponyme (K) de sa tête ; sinon, non lu, la compilation est partielle | `contexte_coupe` | P9 |
| C6 | les marques `exclusion(_)` et `residuel` de `pretraiter/3` rendent la compilation partielle | `exclusion_non_representee`, `residuel_non_represente` | P17 |
| C7 | une tête de libellé qui est une référence textuelle (un livre d'une liste fermée suivi de numéros) est non prise en charge | `reference_textuelle` | P11 |
| C8 | une collision de sœurs (requêtes suffisantes équivalentes au comparateur, libellés non synonymes) rend les deux partielles | `collision_de_soeurs(N2)` | P14, P1 |
| C9 | une divergence de structure entre en et fr (forme `ou`/`et`, relation, nombre de variables) rend les deux « à adjuger » : partielle jusqu'à l'adjudication | `divergence_des_langues` | toutes |

**Ordre imposé** : C4 avant toute correction de P15 (lecture d'un nom de subdivision comme `nom`).

**Effet attendu** : moins de `compilee`, aucun code de plus. Les cas minimaux passent ; le rappel baisse. Les deux effets
sont à mesurer avant fusion, et l'ancienne mesure est gardée.

---

## 4. Les arbitrages pour la propriétaire

**A1 : les lectures positives des fonctions de coordination.** Faut-il compiler les fonctions reconnues selon les
formes de `TYPOLOGIE.md` § 3 ? Ces formes sont : la conjonction avec `distincts` ; `relation(y, of, x)` pour la
possession ; la même variable pour « X as Y » ; `nombre(x, K)` pour les numéraux.
- (a) Oui, fonction par fonction, chacune avec sa preuve Q ≡ Φ et ses critères de reconnaissance, puis qualifiée au
  banc. Effet : on regagne une partie du rappel perdu par C1 à C9.
- (b) Seulement les fonctions dont la forme fidèle n'emploie que les atomes déjà produits (énumération, alternative,
  relation personnage–objet, « X as Y »). Les autres restent partielles.
- (c) Rien avant les mesures de C1 à C9.
Recommandation : (b), puis (a) fonction par fonction.

**A2 : les statuts à cinq niveaux, et la justification par construction.** L'invariant I3 (« établi ⇒ famille
justifiée ») est gardé, mais la famille devient (construction, règle, langue).
- (a) L'adopter. Il faut changer `famille/3` et le protocole de sortie (le champ `famille_justifiee` reste booléen ;
  sa clé change).
- (b) Garder les familles par forme, mais interdire de justifier une famille qui contient deux constructions
  différentes. C'est équivalent en pratique, et moins lisible.
- (c) Statu quo. Déconseillé : c'est le risque décrit dans `TYPOLOGIE.md` § 7.

**A3 : les libellés intrinsèquement ambigus.**
- (a) La rencontre des lectures (S4), si chacune est représentable. C'est sûr, et cela renforce.
- (b) L'abstention : partielle dès que le libellé est ambigu.
Différence : (a) garde des codes pour les ambiguïtés « emboîtées » (paire ⊑ énumération) ; (b) est plus simple à
vérifier.

**A4 : la sorte « suffisante par règle » (désignation) admise à `etabli`.**
- (a) Oui, après qualification de la règle sur le banc. Elle est déjà dans FONDEMENTS § 4.2, mais n'a jamais été
  qualifiée comme règle de compilation.
- (b) Non : `etablissable` au plus.

**A5 : rubriques thématiques et textuelles.**
- (a) Non prises en charge (c'est C7 et sa généralisation).
- (b) La clôture « atteinte par les descendants » au codage : un enfant établi établit le parent si le lien est
  « espèce » ou « épisode » (§ 3.4). C'est une règle nouvelle du codage, en Prolog. Elle ne touche ni le noyau ni le
  vérificateur, mais la sortie (la preuve du parent cite celle de l'enfant).
- (c) La branche renforcée tirée d'un enfant (sorte (a)), compilée comme condition du parent.

**A6 : les sources de la lecture** (C_Δ : l'autre langue, la hiérarchie, les mots-clés, les notes). Faut-il les
adopter comme sources admises des exclusions de lecture, avec citation ? C'est une proposition des Interprétations
admissibles (§ 5.1), non encore décidée. Sans A6, C1 doit se contenter des indices du libellé seul et rendra plus de
`partielle`.

**A7 : la condition nécessaire compilée à part.** La règle actuelle prend les types et les noms de la suffisante.
- (a) La compiler à part, prouvée plus faible que la lecture, avant tout usage en réfutation.
- (b) Interdire tout usage de Q_n pour réfuter N tant que (a) n'est pas fait. C'est l'état de fait actuel ; il faudrait
  l'écrire comme invariant.

**A8 : Q1 et l'ordre des chantiers.** Faut-il confirmer l'option (d) de Q1 (corriger d'abord) et geler toute
justification de famille d'ici là ? C'est recommandé (`TYPOLOGIE.md` § 7).
