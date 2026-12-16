# Accord entre annotateurs K et M, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,951 [0,890 ; 1,000] ; sans D8 : 0,942 [0,870 ; 1,000] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 112 | 95,5 % | 0,951 | [0,890 ; 1,000] | oui | oui |
| sans D8 | 96 | 94,8 % | 0,942 | [0,870 ; 1,000] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | K | M |
|---|---|---|
| constructions | 110 | 112 |
| appariées | 110 | 110 |
| non appariées | 0 | 2 |

Parmi les 110 appariées, 100 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 112 | 95,5 % | 0,951 | [0,890 ; 1,000] |
| avec D8 | recouvrement non vide | 112 | 95,5 % | 0,951 | [0,890 ; 1,000] |
| sans D8 | ensembles égaux | 96 | 94,8 % | 0,942 | [0,870 ; 1,000] |
| sans D8 | recouvrement non vide | 96 | 94,8 % | 0,942 | [0,870 ; 1,000] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées K | non appariées M | accords de fonction |
|---|---|---|---|---|---|
| D1 | 31 | 31 | 0 | 0 | 28 |
| D2 | 15 | 15 | 0 | 0 | 15 |
| D3 | 3 | 3 | 0 | 0 | 3 |
| D4 | 9 | 9 | 0 | 0 | 9 |
| D5 | 3 | 3 | 0 | 0 | 3 |
| D6 | 8 | 8 | 0 | 0 | 8 |
| D7 | 2 | 2 | 0 | 0 | 2 |
| D8 | 16 | 16 | 0 | 0 | 16 |
| D9 | 15 | 15 | 0 | 0 | 15 |
| D11 | 3 | 3 | 0 | 0 | 3 |
| D12 | 5 | 5 | 0 | 0 | 5 |
| D13 | 2 | 0 | 0 | 2 | 0 |

Matrice de confusion de la fonction, avec D8 (lignes K, colonnes M) ; `+` joint les fonctions d'un `choix` :

| K \ M | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |
| 2 autre |  | 4 |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 autre+enumeration |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration |  | 1 |  |  |  |  | 10 |  |  |  |  |  |  |  |  |  |  |  |
| 8 epithetes_coordonnees |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |  |  |  |  |
| 9 genre |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |
| 10 numeral |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |  |  |  |
| 11 possession_parente |  |  |  |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |  |
| 12 reference_texte |  |  |  |  |  |  |  |  |  |  |  | 8 |  |  |  |  |  |  |
| 13 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |
| 14 relation_personnages |  |  |  |  |  |  |  |  |  |  |  |  |  | 15 |  |  |  |  |
| 15 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |
| 16 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |
| 17 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 16 |  |
| 18 variante_alternative |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 4 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. K | non app. M | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 110 | 0 | 2 | 0,951 | 0,942 |
| sans_mots_vides | 110 | 0 | 2 | 0,951 | 0,942 |
| seuil_jaccard_0.5 | 110 | 0 | 2 | 0,951 | 0,942 |
| etendue_seule_(alignement_v1) | 110 | 0 | 2 | 0,951 | 0,942 |

Précisions (paires de même fonction dont un côté porte une précision) : 57 paires, accord brut 94,7 %, κ 0,939.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 98,0 % | 0,936 | [0,828 ; 1,000] |
| multiensemble des classes égal | 100 | 95,0 % | 0,854 | [0,730 ; 0,967] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 17 |  |  |
| representable_equivalente | 2 | 80 |  |
| representable_seulement_plus_forte |  |  | 1 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,556 ; accord brut = 97,0 % (100 unités). Matrice (lignes K, colonnes M) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 95 | 2 |
| intrinseque | 1 | 2 |

Unités en désaccord : `12L13(THOR)|fr` (K intrinseque, 2 lect. ; M aucune, 1 lect.); `23H321|en` (K aucune, 1 lect. ; M intrinseque, 2 lect.); `73B3|en` (K aucune, 1 lect. ; M intrinseque, 2 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 62 / 100 | 62,0 % | 0 | 62,0 % |
| avec marque difference/non_distinctif | 59 / 100 | 59,0 % | 0 | 59,0 % |
| nom : ensemble trié de toutes les clés | 62 / 100 | 62,0 % | 0 | 62,0 % |
| témoin : sans conversion E7 (normalisation v1) | 62 / 100 | 62,0 % |  | n.d. |

## 5. Confiance (lignes K, colonnes M)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 45 | 12 |  |
| moyenne | 2 | 33 | 3 |
| basse |  |  | 5 |

Accord brut 83,0 % ; κ 0,695 ; K plus confiant : 15 ; M plus confiant : 2.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 8 | 4/8 | 6/8 | 8/8 | 7/8 | 2/8 | 5/8 | 6 |
| S1 | 3 | 4/4 | 3/3 | 3/3 | 3/3 | 3/3 | 2/3 | 0 |
| S2 | 6 | 8/8 | 6/6 | 6/6 | 6/6 | 4/6 | 5/6 | 0 |
| S3 | 4 | 5/5 | 4/4 | 4/4 | 4/4 | 3/4 | 4/4 | 0 |
| S4 | 5 | 5/5 | 5/5 | 4/5 | 5/5 | 4/5 | 5/5 | 1 |
| S5 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 2/3 | 3/3 | 0 |
| S6 | 7 | 13/13 | 7/7 | 7/7 | 7/7 | 5/7 | 6/7 | 0 |
| S7 | 7 | 10/10 | 7/7 | 7/7 | 6/7 | 4/7 | 5/7 | 2 |
| S8 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S9 | 6 | 5/5 | 6/6 | 6/6 | 6/6 | 2/6 | 4/6 | 0 |
| S10 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 2/3 | 2/3 | 0 |
| S12 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S14 | 7 | 8/8 | 7/7 | 7/7 | 7/7 | 3/7 | 7/7 | 0 |
| S15 | 3 | 4/4 | 3/3 | 3/3 | 2/3 | 0/3 | 2/3 | 2 |
| S16 | 2 | 5/6 | 1/2 | 1/2 | 2/2 | 0/2 | 2/2 | 2 |
| S17 | 4 | 0/0 | 4/4 | 4/4 | 4/4 | 4/4 | 4/4 | 0 |
| S18 | 7 | 3/3 | 7/7 | 7/7 | 7/7 | 5/7 | 5/7 | 0 |
| S19 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S20 | 4 | 5/5 | 4/4 | 4/4 | 4/4 | 4/4 | 4/4 | 0 |
| S21 | 9 | 6/6 | 9/9 | 9/9 | 9/9 | 7/9 | 8/9 | 0 |
| S22 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S23 | 5 | 8/8 | 5/5 | 5/5 | 5/5 | 2/5 | 3/5 | 0 |

Désaccords (total 13) par strate : S0 (6), S15 (2), S16 (2), S7 (2), S4 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(BERNARDINO)33|fr` (strate S4)

Commentaire K : D8 + D1 (deux aspects, dont le premier est une forme verbale : terme de plusieurs mots, un seul type dans l'union, 5.2). Attributs facultati…

Commentaire M : Les attributs après « attributs possibles : » sont facultatifs (5.9) : ni D1, ni D3, ni D12. Doute : « renonçant aux biens terrestres, vie a…

| dimension | valeur K | valeur M |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `11Q21|fr` (strate S9)

Commentaire K : « en prière » relevé en D5 (liste fermée), meme_figure ; mais Φ écrit un événement « prière » dont la personne est agent (comme « praying »…

Commentaire M : Le « en » + nom est un D5 lexical, mais « en prière » est un état (« praying ») : je lis `autre_entite` (une relation lex:en vers un concept…

| dimension | valeur K | valeur M |
|---|---|---|
| precision (role_apparence) | role_apparence=meme_figure | role_apparence=autre_entite |

### `12L13(THOR)|fr` (strate S0)

Commentaire K : Aucune source n'exclut l'une des lectures : les mots-clés séparés et le même libellé en anglais sont des indices d'énumération (union), comp…

Commentaire M : D1 d'épithètes coordonnées (3.12) avec une tête élidée (D13, `tete_elidee`, sur le modèle de 45C14) : Φ est la lecture restituée, chaque ter…

| dimension | valeur K | valeur M |
|---|---|---|
| fonction (D1) | c1 [enumeration+autre] « la guerre et du tonnerre » | c1 [epithetes_coordonnees] « dieu de la guerre et du tonnerre » |
| fonction (construction sans correspondante chez K ; D13) | absente | c2 [ellipse] « du tonnerre » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `23H321|en` (strate S15)

Commentaire K : Doutes : (1) « other concepts » : D11 relevé, mais les sœurs ne sont pas des cas exclus ; `sauf` renvoie à une série absente de la feuille.…

Commentaire M : D9, D11 et D12 en une seule unité : « other concepts » est marque de résiduel, mais les sœurs ont la même formule, donc ce qui est exclu (la…

| dimension | valeur K | valeur M |
|---|---|---|
| precision (numeral) | numeral=epithete_d_un_ensemble | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} |
| representabilite (multiensemble seulement) | non_representable | non_representable\|non_representable |
| ambiguite | aucune | intrinseque |

### `47F|fr` (strate S0)

Commentaire K : Aucun référent n'est nommé pour « avant et après la production » : j'écris un référent de sorte concept dont le type est l'union des deux te…

Commentaire M : Aucune fonction ne décrit exactement ce D1 de deux prépositions : `autre`. Ellipse (D13) sur « avant », précision `autre`. Φ : choix non rég…

| dimension | valeur K | valeur M |
|---|---|---|
| fonction (D1) | c1 [enumeration] « avant et après » | c1 [autre] « avant et après la production » |
| fonction (construction sans correspondante chez K ; D13) | absente | c2 [ellipse] « avant » |

### `71P133|fr` (strate S16)

Commentaire K : Doutes : (1) « trois Hébreux » : cardinalité ou ensemble connu (4.6) ; le parent nomme l'ensemble, la sœur 71P135 les trois noms : aucune so…

Commentaire M : Aucune source ne tranche « trois Hébreux » : nombre figuré ou nom du groupe (parent : « histoire des trois Hébreux »). « sept fois » : un D1…

| dimension | valeur K | valeur M |
|---|---|---|
| precision (numeral) | numeral=epithete_d_un_ensemble | (aucune) |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `73B3|en` (strate S7)

Commentaire K : D2 (nom d'action à deux figures) et D6 (renvoi, hors de Φ). « Christ-child » écrit comme un nom (désigne un individu). « in the temple » : c…

Commentaire M : D2 (nom d'action, deux figures) et D6 (renvoi). Rattachement de « in the temple » au prêtre ou à la circoncision : aucune source de la feuil…

| dimension | valeur K | valeur M |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `73DD652|en` (strate S16)

Commentaire K : Doutes : (1) le « ; » (D1) rangé en `autre`. (2) « only » : quantification (`seul`, L8). (3) « the three crosses » : cardinalité ou ensemble…

Commentaire M : Lettres doublées, deux parents : tout est non distinctif (4.10, § 6). Doutes : (1) le « ; » est lu comme un D1 de coprésence ; (2) « only »…

| dimension | valeur K | valeur M |
|---|---|---|
| fonction (D1) | c1 [autre] « Christ on the cross; only scenes following the crucifixion a… » | c1 [coordination_entites] « Christ on the cross; only scenes following the crucifixion a… » |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | K | M | formes différentes |
|---|---|---|---|---|
| 11H(BENEDICT)\|en | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(BERNARDINO)33\|fr | S4 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11H(PETER NOLASCO)\|en | S2 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11HH(BRIDGET)6\|en | S5 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11HH(GERTRUDE OF NIVELLES)51\|fr | S7 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11Q21\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 12A755\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12L13(THOR)\|fr | S0 | schema_controle ; 2 lecture(s) ; 4+6 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 23H321\|en | S15 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+7 éléments/atomes | non |
| 31A140\|fr | S12 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 31A26252\|fr | S15 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 41AA196\|fr | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 41C27(SKIMMER)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 45C8\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 46C5131\|fr | S18 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 47F\|fr | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 47I15(HOE)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 48CC75611\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 49E3951\|fr | S14 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 71C11822\|fr | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71C2151\|en | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71C2151\|fr | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71E5284\|en | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71F311\|fr | S7 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 71P133\|fr | S16 | schema_controle ; 2 lecture(s) ; 16+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 16+15 éléments/atomes | non |
| 71S412\|en | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71W64(Job 41)\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73B3\|en | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | non |
| 73DD652\|en | S16 | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | schema_controle ; 2 lecture(s) ; 12+11 éléments/atomes | non |
| 73F2632\|en | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 83(OVID, Metamorphoses V:200-249)\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 92D19219\|fr | S3 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 92L314\|fr | S15 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 92L72168\|fr | S6 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | non |
| 93A111\|en | S21 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 96B71\|fr | S21 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 97A\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 97D\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne K -> colonne M) |
|---|---|---|
| absente / ellipse | 2 | absente -> ellipse : 2 |
| autre / coordination_entites | 1 | autre -> coordination_entites : 1 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| autre+enumeration / epithetes_coordonnees | 1 | autre+enumeration -> epithetes_coordonnees : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne K -> colonne M) |
|---|---|---|
| autre / coordination_entites | 1 | autre -> coordination_entites : 1 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| autre+enumeration / epithetes_coordonnees | 1 | autre+enumeration -> epithetes_coordonnees : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne K -> colonne M) |
|---|---|---|
| absente / ellipse | 2 | absente -> ellipse : 2 |
| autre / coordination_entites | 1 | autre -> coordination_entites : 1 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| autre+enumeration / epithetes_coordonnees | 1 | autre+enumeration -> epithetes_coordonnees : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne K -> colonne M) |
|---|---|---|
| autre / coordination_entites | 1 | autre -> coordination_entites : 1 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| autre+enumeration / epithetes_coordonnees | 1 | autre+enumeration -> epithetes_coordonnees : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 62 | 62 | 100 |
| avec marque | 59 | 59 | 100 |

Unités concernées par la clé de notation : 0. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

Aucune.

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

Aucune.

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. K / M | appariées | non app. K / M | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 6 | 8 / 8 | 8 | 0 / 0 | 1,000 | [1,000 ; 1,000] | 1,000 | [1,000 ; 1,000] | n.d. | 0,000 | 5 / 6 | 5 / 6 |
| strate | 94 | 102 / 104 | 102 | 0 / 2 | 0,947 | [0,879 ; 1,000] | 0,938 | [0,860 ; 1,000] | 0,935 | 0,656 | 57 / 94 | 57 / 94 |

Accord brut de la fonction, avec D8 : F11 : 100,0 % ; strate : 95,2 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. K / M | appariées | non app. K / M | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 46 | 53 / 53 | 53 | 0 / 0 | 0,979 | [0,933 ; 1,000] | 0,976 | [0,924 ; 1,000] | 1,000 | 0,483 | 31 / 46 | 31 / 46 |
| fr | 54 | 57 / 59 | 57 | 0 / 2 | 0,925 | [0,812 ; 1,000] | 0,909 | [0,772 ; 1,000] | 0,880 | 0,658 | 31 / 54 | 31 / 54 |

Accord brut de la fonction, avec D8 : en : 98,1 % ; fr : 93,2 %.

