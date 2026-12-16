# Accord entre annotateurs W et X, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 993 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,911 [0,895 ; 0,926] ; sans D8 : 0,902 [0,884 ; 0,920] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 1386 | 91,8 % | 0,911 | [0,895 ; 0,926] | oui | oui |
| sans D8 | 1186 | 91,1 % | 0,902 | [0,884 ; 0,920] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | W | X |
|---|---|---|
| constructions | 1355 | 1335 |
| appariées | 1304 | 1304 |
| non appariées | 51 | 31 |

Parmi les 1304 appariées, 1213 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 1386 | 91,8 % | 0,911 | [0,895 ; 0,926] |
| avec D8 | recouvrement non vide | 1386 | 92,1 % | 0,914 | [0,898 ; 0,930] |
| sans D8 | ensembles égaux | 1186 | 91,1 % | 0,902 | [0,884 ; 0,920] |
| sans D8 | recouvrement non vide | 1186 | 91,4 % | 0,906 | [0,887 ; 0,923] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées W | non appariées X | accords de fonction |
|---|---|---|---|---|---|
| D1 | 418 | 406 | 10 | 2 | 375 |
| D2 | 159 | 141 | 13 | 5 | 141 |
| D2+D3 | 1 | 0 | 1 | 0 | 0 |
| D3 | 40 | 34 | 4 | 2 | 34 |
| D4 | 131 | 118 | 9 | 4 | 118 |
| D5 | 43 | 39 | 4 | 0 | 39 |
| D6 | 88 | 88 | 0 | 0 | 88 |
| D7 | 30 | 29 | 1 | 0 | 29 |
| D8 | 200 | 193 | 2 | 5 | 193 |
| D9 | 165 | 164 | 0 | 1 | 164 |
| D10 | 20 | 20 | 0 | 0 | 20 |
| D11 | 23 | 22 | 1 | 0 | 22 |
| D12 | 41 | 41 | 0 | 0 | 41 |
| D13 | 27 | 9 | 6 | 12 | 9 |

Matrice de confusion de la fonction, avec D8 (lignes W, colonnes X) ; `+` joint les fonctions d'un `choix` :

| W \ X | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  |  |  | 1 | 12 | 2 |  |  |  |  |  | 4 |  | 2 |  | 5 |  |  | 5 |  |
| 2 autre | 5 | 23 |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 autre+enumeration |  |  |  |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 composition_scene |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 coordination_entites |  | 2 |  | 1 | 68 | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 coordination_entites+enumeration |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 coordination_entites+variante_alternative |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 8 deux_points_aspects |  |  |  |  |  |  |  | 164 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 9 ellipse | 6 |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 10 enumeration | 3 | 2 |  |  |  | 1 |  |  |  | 139 |  |  |  |  |  |  |  |  |  |  |  |  |  | 7 |
| 11 enumeration+epithetes_coordonnees |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |
| 12 epithetes_coordonnees | 1 | 1 |  |  |  |  |  |  |  | 1 |  | 72 |  |  |  |  |  |  |  |  |  |  |  |  |
| 13 exclusion |  |  |  |  |  |  |  |  |  |  |  |  | 20 |  |  |  |  |  |  |  |  |  |  |  |
| 14 genre | 1 |  |  |  |  |  |  |  |  |  |  |  |  | 29 |  |  |  |  |  |  |  |  |  |  |
| 15 numeral |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 41 |  |  |  |  |  |  |  |  |  |
| 16 possession_parente | 9 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 118 |  |  |  |  |  |  |  |  |
| 17 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 88 |  |  |  |  |  |  |  |
| 18 relation_personnage_objet | 4 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 34 |  |  |  |  |  |  |
| 19 relation_personnage_objet+relation_personnages | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 20 relation_personnages | 13 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 141 |  |  |  |  |
| 21 residuel | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 22 |  |  |  |
| 22 role_apparence | 4 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 39 |  |  |
| 23 subdivision | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 193 |  |
| 24 variante_alternative | 1 |  |  |  |  |  |  |  |  | 11 |  |  |  |  |  |  |  |  |  |  |  |  |  | 71 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. W | non app. X | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 1304 | 51 | 31 | 0,911 | 0,902 |
| sans_mots_vides | 1304 | 51 | 31 | 0,911 | 0,902 |
| seuil_jaccard_0.5 | 1293 | 62 | 42 | 0,895 | 0,883 |
| etendue_seule_(alignement_v1) | 1309 | 46 | 26 | 0,906 | 0,898 |

Précisions (paires de même fonction dont un côté porte une précision) : 745 paires, accord brut 97,2 %, κ 0,968.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 993 | 97,9 % | 0,938 | [0,911 ; 0,963] |
| multiensemble des classes égal | 993 | 95,9 % | 0,891 | [0,859 ; 0,921] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 181 | 6 |  |
| representable_equivalente | 15 | 773 |  |
| representable_seulement_plus_forte |  |  | 18 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,645 ; accord brut = 97,9 % (993 unités). Matrice (lignes W, colonnes X) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 952 | 8 |
| intrinseque | 13 | 20 |

Unités en désaccord : `11FF4322|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `11H(FOURTEEN HOLY HELPERS)13|en` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `11H(LIVINUS)119|en` (W intrinseque, 3 lect. ; X aucune, 1 lect.); `12F2123(SUOVETAURILIA)|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `12H13(RAMA)61|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `12L13(THOR)|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `12L13(THOR)|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `23H321|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `31A2363|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `31AA2363|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `71C3183|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `71D1833|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `71E222|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `71E31211|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `73B3|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `73C882|fr` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `73F2721|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `73F2921|en` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `73G3261|fr` (W intrinseque, 4 lect. ; X aucune, 1 lect.); `83(OVID, Metamorphoses III:638-691)|en` (W intrinseque, 2 lect. ; X aucune, 1 lect.); `95A(ANCHISES)4|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 591 / 993 | 59,5 % | 0 | 59,5 % |
| avec marque difference/non_distinctif | 549 / 993 | 55,3 % | 0 | 55,3 % |
| nom : ensemble trié de toutes les clés | 591 / 993 | 59,5 % | 0 | 59,5 % |
| témoin : sans conversion E7 (normalisation v1) | 505 / 993 | 50,9 % |  | n.d. |

## 5. Confiance (lignes W, colonnes X)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 327 | 92 |  |
| moyenne | 93 | 375 | 32 |
| basse |  | 43 | 31 |

Accord brut 73,8 % ; κ 0,531 ; W plus confiant : 124 ; X plus confiant : 136.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 61 | 46/64 | 48/61 | 61/61 | 57/61 | 30/61 | 43/61 | 26 |
| S1 | 61 | 86/93 | 56/61 | 59/61 | 60/61 | 45/61 | 40/61 | 11 |
| S2 | 60 | 83/89 | 55/60 | 60/60 | 60/60 | 40/60 | 43/60 | 6 |
| S3 | 43 | 92/96 | 40/43 | 43/43 | 42/43 | 28/43 | 37/43 | 6 |
| S4 | 39 | 65/68 | 36/39 | 36/39 | 39/39 | 19/39 | 26/39 | 6 |
| S5 | 45 | 84/94 | 38/45 | 44/45 | 43/45 | 23/45 | 37/45 | 15 |
| S6 | 60 | 103/113 | 52/60 | 58/60 | 57/60 | 35/60 | 45/60 | 18 |
| S7 | 74 | 94/101 | 67/74 | 71/74 | 71/74 | 46/74 | 49/74 | 15 |
| S8 | 23 | 54/62 | 17/23 | 19/23 | 23/23 | 12/23 | 17/23 | 12 |
| S9 | 46 | 60/66 | 40/46 | 46/46 | 46/46 | 22/46 | 31/46 | 6 |
| S10 | 47 | 61/63 | 45/47 | 46/47 | 47/47 | 31/47 | 38/47 | 3 |
| S11 | 21 | 48/61 | 8/21 | 20/21 | 21/21 | 5/21 | 17/21 | 14 |
| S12 | 22 | 39/40 | 21/22 | 22/22 | 22/22 | 17/22 | 18/22 | 1 |
| S13 | 22 | 34/36 | 20/22 | 22/22 | 21/22 | 15/22 | 14/22 | 4 |
| S14 | 58 | 66/66 | 58/58 | 58/58 | 58/58 | 27/58 | 51/58 | 0 |
| S15 | 21 | 30/32 | 20/21 | 21/21 | 20/21 | 2/21 | 13/21 | 4 |
| S16 | 23 | 45/47 | 21/23 | 22/23 | 21/23 | 7/23 | 16/23 | 7 |
| S17 | 58 | 7/8 | 57/58 | 58/58 | 58/58 | 50/58 | 45/58 | 1 |
| S18 | 58 | 26/26 | 58/58 | 57/58 | 58/58 | 44/58 | 41/58 | 1 |
| S19 | 27 | 42/47 | 22/27 | 26/27 | 27/27 | 13/27 | 20/27 | 6 |
| S20 | 18 | 31/31 | 18/18 | 18/18 | 18/18 | 14/18 | 13/18 | 0 |
| S21 | 58 | 24/28 | 54/58 | 57/58 | 57/58 | 48/58 | 43/58 | 7 |
| S22 | 18 | 9/10 | 17/18 | 18/18 | 17/18 | 9/18 | 13/18 | 3 |
| S23 | 30 | 44/45 | 29/30 | 30/30 | 29/30 | 9/30 | 23/30 | 3 |

Désaccords (total 175) par strate : S0 (26), S6 (18), S5 (15), S7 (15), S11 (14), S8 (12), S1 (11), S16 (7), S21 (7), S19 (6), S2 (6), S3 (6), S4 (6), S9 (6), S13 (4), S15 (4), S10 (3), S22 (3), S23 (3), S12 (1), S17 (1), S18 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11FF4322|fr` (strate S6)

Commentaire W : Lettres doublées (4.10) : pas de construction pour « - FF - ». Le libellé dit « à la gauche de Marie » (base) puis « à la droite de Marie »…

Commentaire X : Deux parents (4.10) ; tout est non distinctif. Doute grave : le libellé dit « à la gauche de Marie » (base) et « à la droite de Marie » (apr…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `11G25|fr` (strate S9)

Commentaire W : Doute : le « en » déclenche D5 (2.1), mais le sens est une activité, non une apparence (3.9). Précision autre_entite : le parent et les sœur…

Commentaire X : Pas de D5 : « en adoration » est un état, non « X en Y » d'une figure nommée (doute : la liste fermée cite « en »). L'état s'écrit en relati…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D5) | c1 [role_apparence] « ange(s) en adoration » | absente |

### `11H(ALL SAINTS)69|fr` (strate S19)

Commentaire W : Doutes : (1) « Tous Saints, tous les saints … » : apposition d'un nom et de sa glose (comme « Hypéride, l'orateur »), non D1. (2) « etc. » :…

Commentaire X : D8, D1 (martyrs, confesseurs, ermites). « etc. » : aucune fonction du guide (omis de Φ, signalé). « tous » : quantification (L8). « corps du…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « etc. » | absente |

### `11H(ANSELM)2|en` (strate S1)

Commentaire W : D8 nom_repete. Apposition (« archbishop of Canterbury ») : pas de D1 ; « of Canterbury » est un lieu : relation lex:of (3.7). « of male sain…

Commentaire X : D8 seul. « early life » : un mot (jeunesse) en français : un seul type ; je l'écris comme événement (nom d'état) avec Anselme en patient, no…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `11H(ANTONY OF PADUA)342|fr` (strate S2)

Commentaire W : Quatre déclencheurs : D8, trois D2 (les trois verbes, avec Antoine ou l'enfant), un D1 alternatif. « l'enfant » reprend « l'enfant Jésus » :…

Commentaire X : Une figure, un référent : « l'enfant Jésus » et « l'enfant ». Le nom de la notation contient « of Padua » : clé de la notation et clé du lib…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c3 [relation_personnages] « St Antoine de Padoue, qui embrasse l'enfant » | absente |

### `11H(ATHANASIUS)83|fr` (strate S5)

Commentaire W : D8 et D1 (synonymes par les mots-clés, « apparition »). Dans l'union, « actions posthumes » est un seul type composé (5.2). « du saint » = g…

Commentaire X : D8 + D1. « le Grand » : surnom, pas de clé. « du saint » : générique de X, pas de D4 ; « saint » non distinctif (parent, sœurs). Doute sur l…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c2 [variante_alternative] « actions posthumes, apparitions » | c2 [enumeration] « actions posthumes, apparitions » |

### `11H(BARLAAM & JOSAPHAT)8|en` (strate S19)

Commentaire W : La notation porte « BARLAAM & JOSAPHAT » : « & » est refusé par cle_nom ; je n'écris pas de clé pour le couple, seulement JOSAPHAT et BARLAA…

Commentaire X : Doutes : la clé de la notation « BARLAAM & JOSAPHAT » est refusée par le schéma (« & ») ; je n'écris que les noms du libellé, un par figure.…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (subdivision) [D8] | subdivision=nom_herite | subdivision=nom_repete |

### `11H(BARNABAS)61|en` (strate S19)

Commentaire W : Aucun déclencheur : une seule figure nommée (les lapidateurs ne le sont pas), donc pas de D2. Passif sans complément d'agent : seul le patie…

Commentaire X : D8 seul : une seule figure, donc pas de D2 (passif sans agent). Nom et titre sont dans le parent (non distinctifs) ; la lapidation distingue…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D8) [D8] | absente | c1 [subdivision] « St. Barnabas is stoned » |

### `11H(BENEDICT)531|fr` (strate S19)

Commentaire W : Seule une figure : pas de D2. Le « ; » entre deux propositions est un D1 que j'écris `autre` (aucune fonction de la liste). « la coupe » rep…

Commentaire X : Doute : le « ; » entre deux propositions est relevé comme D1 `autre` (« deux verbes » ; aucune des onze fonctions ne le décrit) : à signaler…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D8) [D8] | absente | c1 [subdivision] « St Benoît bénit une coupe contenant du vin empoisonné; la co… » |

### `11H(BERNARDINO)33|fr` (strate S4)

Commentaire W : D8 + D1 (deux aspects, dont le premier est une forme verbale : terme de plusieurs mots, un seul type dans l'union, 5.2). Attributs facultati…

Commentaire X : Les attributs après « attributs possibles : » sont facultatifs (5.9) : ni D1, ni D3, ni D12. Doute : « renonçant aux biens terrestres, vie a…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `11H(CHRISTOPHER)2|en` (strate S7)

Commentaire W : D8 seul ; « early life of St. Christopher » : nom d'état et un seul participant (patient, 5.6), pas de D4. « St. » : un type, non distinctif…

Commentaire X : « early life » : « life » est un mot de rubrique (4.9, « vie »), d'où un `theme` (L1) et pas de D4 sur « of St. Christopher » ; le guide n'a…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `11H(FOURTEEN HOLY HELPERS)13|en` (strate S3)

Commentaire W : Aucune source ne tranche entre cardinalité figurée et ensemble connu (4.6) ; les quatorze noms exigent déjà quatorze figures. « male saint a…

Commentaire X : Doutes (basse) : le gabarit « male saint as founder of Order » reprend X, ici le groupe : un seul référent, selon 4.9 ; les quatorze noms so…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| fonction (construction sans correspondante chez W ; D4) | absente | c4 [possession_parente] « group of fourteen auxiliary saints » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `11H(FRANCIS)|fr` (strate S2)

Commentaire W : D1 « ou » : synonymes par la source 3 (« ou ») ; Φ : le nom de l'ordre à deux clés. « d'Assise » : lieu, relation lex:de. « fondateur de l'o…

Commentaire X : D1 « ou » : alternative explicite entre deux noms de l'ordre ; Φ : union de types sur un référent. « d'Assise » : origine (relation vers un…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (variante_alternative) | variante_alternative=synonymes | variante_alternative=alternative_explicite |

### `11H(GEORGE)66|fr` (strate S6)

Commentaire W : D3 relevé (« avec » + objet, 3.5 renvoie à 3.6) mais Φ écrit l'instrument comme rôle (le langage l'a), non comme relation lex:avec : le guid…

Commentaire X : Une seule figure : pas de D2 ; « avec des onglets » introduit l'instrument du verbe : pas de D3 (« avec » régi par l'événement) : le guide n…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D3) | c2 [relation_personnage_objet] « St Georges est déchiré avec des onglets de fer » | absente |

### `11H(GERVASE & PROTASE)36|en` (strate S3)

Commentaire W : Clé de notation « GERVASE & PROTASE » : le « & » est refusé par le schéma ; deux référents, clés GERVASE et PROTASE. Le générique « male sai…

Commentaire X : D8 et D1 (« & », coprésence). Doutes : la clé de la notation « GERVASE & PROTASE » (avec « & ») est refusée par le schéma : deux référents,…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c3 [relation_personnages] « devotion of St. Gervase & Protase » | absente |
| fonction (construction sans correspondante chez X ; D2) | c4 [relation_personnages] « penitence of male saint » | absente |

### `11H(JOSEPH)|en` (strate S2)

Commentaire W : Trois termes coordonnés par des virgules, dont le nom propre au milieu : D1 en épithètes (3.12), avec deux D4 (noms de parenté + figure). Le…

Commentaire X : Deux D4 (noms de parenté + figure). Pas de D1 : les virgules séparent des appositions autour du nom, non des termes coordonnés (2.1). Le pos…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c1 [epithetes_coordonnees] « the foster-father of Christ, Joseph of Nazareth, husband of… » | absente |

### `11H(LIVINUS)119|en` (strate S6)

Commentaire W : Le rattachement de « with cloak » (instrument du verbe, objet du saint, ou des fidèles) n'est exclu par aucune source : trois lectures. 'Sch…

Commentaire X : Doutes : « with cloak » attaché au verbe (instrument) ; un attachement aux fidèles (D3) donnerait un autre Φ, sans source qui l'exclue. « 'S…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D3) | c3 [relation_personnage_objet] « devotees with cloak » | absente |
| fonction (construction sans correspondante chez W ; D1) | absente | c3 [enumeration] « cloak, 'Schutzmantel' » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `11H(PETER CANISIUS)13|en` (strate S9)

Commentaire W : Le « ~ » de « specific aspects ~ X » est écrit par un theme (sujet : le saint ; aspect : le concept « specific aspects »), non distinctif ca…

Commentaire X : D5 meme_figure : « male saint » reprend X (4.9), un seul référent ; « St. » et « male saint » donnent le même type saint (un seul élément, d…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D8) [D8] | absente | c1 [subdivision] « specific aspects ~ St. Peter Canisius - male saint as founde… » |

### `11H(PETER)131|fr` (strate S19)

Commentaire W : Deux « ~ » = deux theme. Les termes de l'énumération sont des noms d'action à complément : j'écris une disjonction de deux groupes (événemen…

Commentaire X : Deux « ~ » : un D9 à deux précisions (4.3). Écriture littérale : le premier lie les aspects à la personne (comme le parent) ; le second lie…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D8) [D8] | absente | c1 [subdivision] « aspects spécifiques ~ St Pierre - saint ~ consécration d'un… » |

### `11H(PHILIP BENIZZI)|en` (strate S4)

Commentaire W : Aucun déclencheur : apposition d'un titre au nom; « of » + chose (l'ordre) ou lieu : relations `lex:of` sans construction (3.7). « the Servi…

Commentaire X : Pas de D8. « of Florence » : origine, relation vers un lieu nommé, sans construction. « prior general of the Order » : « of » + chose (l'ord…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D4) | absente | c1 [possession_parente] « the Order of the Servites » |

### `11H(RAYMUND)|en` (strate S7)

Commentaire W : Doute : « of the Mercedarians » (un ordre) n'est ni une chose ni un lieu ; je le traite comme une relation lex:of sans D4, le complément n'é…

Commentaire X : D1 épithètes coordonnées (conjonction de types sur un référent) et D4 (« founder of the Mercedarians »). « Dominican » propriété ; « of Penn…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D4) | absente | c2 [possession_parente] « founder of the Mercedarians » |

### `11H(SIMEON)4|fr` (strate S1)

Commentaire W : D9 (aspect), D1 (énumération) et D13 (tête seule : « activités » sans son adjectif). « ~ saint » : le générique X (4.9), donc le saint est l…

Commentaire X : D8, D9 (« ~ » : theme, sujets = terme de gauche, règle 4.3 appliquée mécaniquement), D1 (énumération). « saint » reprend X (4.9) : type de p…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « activités » | absente |
| fonction (construction sans correspondante chez W ; D8) [D8] | absente | c1 [subdivision] « Siméon Christophore (le Juste, le Vieillard); attribut possi… » |

### `11HH(CECILIA)0|fr` (strate S1)

Commentaire W : D8 et D1 (épithètes). « groupe de saintes » : le guide ne dit pas si « groupe » est un mot de rubrique ; je l'écris en theme (L1), « saintes…

Commentaire X : D8 et D1 d'épithètes (3.12). « groupe de saintes » : le générique reprend X (4.9), donc un seul référent pour la sainte ; le groupe est un s…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `11HH(GENEVIEVE)81|en` (strate S19)

Commentaire W : D8 nom_repete, D9 aspect (un seul « ~ »), D1 enumeration (« finding, transportation »). « of relics of female saint » : « of » + générique q…

Commentaire X : Lettres doublées mais un seul parent dans la feuille (11HH(GENEVIEVE)8). D8 (nom, suffixe 81), D9 (« ~ », même theme que le parent), D1 « fi…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [enumeration] « finding, transportation » | c3 [variante_alternative] « finding, transportation » |

### `11HH(MARY MAGDALENE)41|en` (strate S2)

Commentaire W : Doutes : (0) la clé « MARY MAGDALENE » de la notation et celle du libellé coïncident; (1) le D2 est relevé au sens littéral (plusieurs figur…

Commentaire X : Nombreux choix non réglés : « other companions » n'est pas un D11 (pas de classe résiduelle de sœurs) ; « are set » n'a qu'un patient collec…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [coordination_entites] « Mary Magdalene, Martha and Lazarus » | c2 [composition_scene] « Mary Magdalene, Martha and Lazarus » |
| fonction (construction sans correspondante chez X ; D2) | c3 [relation_personnages] « Mary Magdalene, Martha and Lazarus, with other companions, a… » | absente |

### `11HH(MYRRHOPHORES)82|fr` (strate S19)

Commentaire W : Deux lectures : « trois » comme cardinalité figurée ou comme épithète d'un ensemble connu (4.6); « représentées ensemble » et « (parfois qua…

Commentaire X : Aucune source ne tranche entre trois figures et le groupe nommé : « (parfois quatre) » et le nom de groupe de la notation vont dans le sens…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `11HH(PETRONILLA)81|en` (strate S8)

Commentaire W : Un D8, un D1 d'épithètes, un D1 d'aspects (noms d'action : un événement en union, 4.9). « of relics of female saint » : le générique reprend…

Commentaire X : Règle mécanique du 3.2 : « synonymes » (un seul mot-clé exact), bien que le sens soit une énumération : Φ identique. « of relics of female s…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [enumeration] « finding, transportation » | c3 [variante_alternative] « finding, transportation » |

### `11I62(ADAM)5|en` (strate S11)

Commentaire W : Même structure que 11I62 et 11I72 : D8, D10 (repris du parent : non distinctif), D1 « / » lu comme une alternative ; « légendaire et histori…

Commentaire X : D8 nom_repete ; D10 repris du parent (non distinctif) ; D1 « / » entre deux adjectifs : énumération. « addition to life-story » = mot de rub…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I62(GOG & MAGOG)5|en` (strate S3)

Commentaire W : Doutes : (1) la notation porte « GOG & MAGOG » (groupe nommé, 5.3 ?) : je lis deux individus (le libellé les coordonne, « persons » est au p…

Commentaire X : Comme 11I62(JOSEPH)5, avec deux noms : D1 coprésence en plus. Le motif cle_nom refuse « GOG & MAGOG » (« & ») : écrit GOG et MAGOG sur deux…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c4 [variante_alternative] « legendary/historical » | c4 [enumeration] « legendary/historical » |

### `11I62(ISH-BOSHETH)5|en` (strate S11)

Commentaire W : D8, D10 (même exclusion que le parent : non distinctive), D1. « addition to life-story » : mots de rubrique, donc `theme` (4.9) ; le génériq…

Commentaire X : Gabarit (4.9) : « male persons from the Old Testament » reprend Ish-bosheth (un référent) ; « addition to life-story » est un mot de rubriqu…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I62(ISH-BOSHETH)5|fr` (strate S11)

Commentaire W : Deux D10 sur deux étendues distinctes (la marque est écrite deux fois : première occurrence liée à « Ishbaal », seconde aux « adjonctions »)…

Commentaire X : Deux marques « (hors du contexte biblique) » : la première répète le parent (non distinctive), la seconde, après « adjonctions », porte sur…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c4 [variante_alternative] « légendaires/historiques » | c4 [enumeration] « légendaires/historiques » |

### `11I62(JABAL)5|en` (strate S11)

Commentaire W : Gabarit de rubrique (4.9, exemple du guide) : theme de sujet Jabal, dont l'aspect est l'adjonction à la vie ; le générique (« male persons f…

Commentaire X : Pas de D4 : « male persons » reprend X (3.7, 4.9). Le « / » : un « or » entre adjectifs (propriété en union). Le « (not in biblical context)…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [enumeration] « legendary/historical » | c3 [variante_alternative] « legendary/historical » |

### `11I62(JABAL)5|fr` (strate S11)

Commentaire W : Deux marques « (hors du contexte biblique) » : la première répète le parent (non distinctive), la seconde modifie « adjonctions … » et n'est…

Commentaire X : La marque « (hors du contexte biblique) » apparaît deux fois en français (une fois en anglais) : deux D10, d'étendues distinctes par le grou…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c4 [enumeration] « légendaires/historiques » | c4 [variante_alternative] « légendaires/historiques » |

### `11I62(JESUS SIRACH)5|fr` (strate S11)

Commentaire W : D8, deux D10 (la parenthèse, répétée), D1 (« / » : alternative). « adjonctions … à la vie de personnages … » : mots de rubrique (4.9), theme…

Commentaire X : Deux D10 (mêmes mots, étendues distinguées par le groupe nominal modifié), D8, D1 (« / » énumératif). « adjonctions … à la vie » : mots de r…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « légendaires/historiques » | c3 [enumeration] « légendaires/historiques » |

### `11I62(JOSEPH)5|en` (strate S11)

Commentaire W : « addition », « life-story » : mots de rubrique (4.9), donc un theme (L1). « legendary/historical » : « / » lu comme et/ou, une disjonction.…

Commentaire X : D8, D10 (hors_contexte, non distinctif car répété du parent), D1 « legendary/historical » (énumération). « addition to life-story » : mots d…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I63(EVE)3|fr` (strate S13)

Commentaire W : Gabarit de rubrique : theme de sujet Ève ; « (autres) » : residu (4.5), avec « sauf » les six sœurs. La marque « hors du contexte biblique »…

Commentaire X : Doutes : le « ~ » écrit selon la règle (sujets : X, aspect : Y) bien qu'ici Y soit la figure (Eve) ; « aspects » n'est pas ici un mot de rub…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D8) [D8] | c1 [subdivision] « (autres) aspects particuliers ~ Eve » | absente |

### `11I63(EVE)5|en` (strate S11)

Commentaire W : Même gabarit que 11I62(JABAL)5 : theme de sujet Ève, adjonction à la vie en aspect, exclusion répétée du parent (non distinctive). Le généri…

Commentaire X : Même gabarit que 11I62(JABAL)5. Pas de D4 : « female persons » reprend X (3.7, 4.9). Le « (not in biblical context) » est répété du parent :…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [enumeration] « legendary/historical » | c3 [variante_alternative] « legendary/historical » |

### `11I72(JUDAS ISCARIOT)5|fr` (strate S11)

Commentaire W : « adjonctions », « vie » : mots de rubrique (4.9), donc un theme (L1). « / » lu comme et/ou : disjonction. Exclusion reprise du parent. Clés…

Commentaire X : Même structure que 11I62(JOSEPH)5 : D8, D10 (hors_contexte, non distinctif car répété du parent), D1 énumération. « adjonctions … à la vie »…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « légendaires/historiques » | c3 [enumeration] « légendaires/historiques » |

### `11I72(MALEFACTORS)5|en` (strate S11)

Commentaire W : D8, D10 (non distinctif, repris du parent), D1 pour « / » : je lis « légendaire ou historique » (alternative, union de propriétés) ; « légen…

Commentaire X : Même structure que 11I62(ADAM)5. Groupe nommé par la notation : un référent entite, clé de la notation (5.3). « male persons from the New Te…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11Q21|fr` (strate S9)

Commentaire W : « en prière » relevé en D5 (liste fermée), meme_figure ; mais Φ écrit un événement « prière » dont la personne est agent (comme « praying »…

Commentaire X : Le « en » + nom est un D5 lexical, mais « en prière » est un état (« praying ») : je lis `autre_entite` (une relation lex:en vers un concept…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (role_apparence) | role_apparence=meme_figure | role_apparence=autre_entite |

### `11Q611|en` (strate S2)

Commentaire W : Deux D1 : la virgule (énumération par le départage de 3.2 : aucune source ne montre des synonymes) et « or » (alternative explicite). Ellips…

Commentaire X : Deux D1 imbriqués : la virgule (terme, définition), le « or ». Union à trois types, « votive » étant distribué sur l'objet (le français le m…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « object » | absente |

### `12F2123(SUOVETAURILIA)|en` (strate S23)

Commentaire W : D1 (coprésence : articles indéfinis), D2 (nom d'action et animaux), D9. Le nom entre guillemets est un nom (5.3) ; il est apposé à « offerin…

Commentaire X : Même structure que 11Q73213 : énumération (un des trois animaux) ou coprésence (les trois). Aucune source ne tranche : le rite unique « Taur…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [coordination_entites] « a boar, a ram and a bull » | c1 [enumeration+coordination_entites] « a boar, a ram and a bull » |
| representabilite (multiensemble seulement) | non_representable | non_representable\|non_representable |
| ambiguite | aucune | intrinseque |

### `12H13(RAMA)61|en` (strate S13)

Commentaire W : Doute de rattachement : « in the forest » peut porter sur Rama ou sur l'exil ; les mots-clés ne tranchent pas. J'attache les deux complément…

Commentaire X : D8 seul : « in exile », « in the forest » : cadres sans verbe (relations). Rattachement de « in the forest » : à Rama, ou à l'exil ; aucune…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `12H13(VISHNU)1|fr` (strate S8)

Commentaire W : Générique du gabarit (4.9) : « une divinité non-chrétienne » est Visnu, un seul référent, sans D4. Synonymes par la règle 2 du 3.2 (mot-clé…

Commentaire X : Règle de départage (3.2, deuxième source) : « petite enfance » est le seul terme gardé par les mots-clés : synonymes ; Φ est le même qu'en é…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `12H13(VISHNU)9|fr` (strate S8)

Commentaire W : « de divinités non-chrétiennes » est le générique du gabarit : pas de D4 (4.9). Le lien des descendants à Visnu est écrit par `lex:de`, bien…

Commentaire X : « de divinités non-chrétiennes » reprend X (4.9) : un seul référent, pas de D4. Les noms « descendants, compagnons, suite » : je les prends…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `12L13(THOR)|en` (strate S0)

Commentaire W : « of » suivi d'une notion : pas de D4, une relation lex:of (3.7). Énumération (les deux mots-clés sont séparés) : un seul domaine suffit ; u…

Commentaire X : « god of war and thunder » : deux notions coordonnées sous un même « of ». Les mots-clés séparés suggèrent l'énumération (union) ; le sens c…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration] « war and thunder » | c1 [enumeration+coordination_entites] « war and thunder » |
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `12L13(THOR)|fr` (strate S0)

Commentaire W : Aucune source n'exclut l'une des lectures : les mots-clés séparés et le même libellé en anglais sont des indices d'énumération (union), comp…

Commentaire X : D1 d'épithètes coordonnées (3.12) avec une tête élidée (D13, `tete_elidee`, sur le modèle de 45C14) : Φ est la lecture restituée, chaque ter…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration+autre] « la guerre et du tonnerre » | c1 [epithetes_coordonnees] « dieu de la guerre et du tonnerre » |
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « du tonnerre » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `12U(THEOSOPHY)10|en` (strate S1)

Commentaire W : Le groupe « religions, cults and doctrines » est écrit deux fois (gabarit) : deux D1 aux étendues distinctes, mais un seul référent (5.13).…

Commentaire X : La catégorie est reprise après le tiret (« miscellaneous religions, cults and doctrines » deux fois) : un seul D1 relevé (même étendue, 2.2)…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c4 [enumeration] « religions, cults and doctrines » | absente |

### `23H321|en` (strate S15)

Commentaire W : Doutes : (1) « other concepts » : D11 relevé, mais les sœurs ne sont pas des cas exclus ; `sauf` renvoie à une série absente de la feuille.…

Commentaire X : D9, D11 et D12 en une seule unité : « other concepts » est marque de résiduel, mais les sœurs ont la même formule, donc ce qui est exclu (la…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (numeral) | numeral=epithete_d_un_ensemble | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} |
| representabilite (multiensemble seulement) | non_representable | non_representable\|non_representable |
| ambiguite | aucune | intrinseque |

### `25FF62|fr` (strate S11)

Commentaire W : Lettres doublées (4.10), deux parents : pas de construction pour « FF ». Deux D1 : « cheval marin, hippocampe » (synonymes par les mots-clés…

Commentaire X : Deux parents (25F62 poissons osseux ; 25FF6 animaux fabuleux ~ poissons). Doutes : la fonction du « / » (autre, faute d'une fonction listée…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c2 [epithetes_coordonnees] « cheval/poisson » | c2 [autre] « cheval/poisson » |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `25KK1|en` (strate S12)

Commentaire W : Lettres doublées (4.10) : pas de construction pour « - KK - ». Deux mots de genre (D7) : « landscapes » (avec sujet) et « ideal landscapes »…

Commentaire X : Deux parents (4.10) : tout est non distinctif. Deux D7 (landscapes ; ideal landscapes) : la qualification est un genre de plus, écrit comme…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c4 [ellipse] « tropical » |

### `26C6|en` (strate S9)

Commentaire W : Le vent est ici une personnification : je le tiens pour une figure (D3). Le « with » de « blowing with rounded cheeks » est de manière; rele…

Commentaire X : « with rounded cheeks » est régi par « blowing » : pas de D3 (3.6) ; j'écris une relation lex:with vers les joues. « human » porte sur le vi…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D3) | c2 [relation_personnage_objet] « wind as a human face, blowing with rounded cheeks » | absente |

### `29|fr` (strate S1)

Commentaire W : Doute net. La liste mêle une chose (« surréalités »), un genre (« représentations surréalistes ») et un adjectif (« fantastiques »). Fonctio…

Commentaire X : Pas de D7 : les enfants (29A-29D : animaux ou objets agissant comme des humains, formes naturelles interprétées) montrent que « représentati…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D7) | c2 [genre] « représentations surréalistes » | absente |
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « fantastiques » |

### `31A2363|fr` (strate S0)

Commentaire W : Aucune source n'exclut la lecture conjonctive ni la lecture disjonctive : les sœurs ne reprennent pas « étendu », l'enfant (lettres doublées…

Commentaire X : La figure est héritée du parent « figure couchée » (5.11). D1 : deux états coordonnés d'une même figure, lus comme `epithetes_coordonnees` f…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration+epithetes_coordonnees] « couché sur un flanc, étendu » | c1 [epithetes_coordonnees] « couché sur un flanc, étendu » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `31A4413|fr` (strate S18)

Commentaire W : « n'ayant qu'un seul » : je lis « seul » comme l'intensif du numéral (nombre exact 1), non comme une quantification L8 : doute, le guide cla…

Commentaire X : Doutes : « un seul » traité comme un numéral (D12, « un » n'est pas dans la liste du 4.6) ; « n'…que » n'est pas une marque D10, il donne un…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `31AA2363|fr` (strate S22)

Commentaire W : Deux états coordonnés d'une figure : qualités conjointes (3.12) ou postures alternatives (3.1) ? Aucune source n'exclut l'une : pas d'enfant…

Commentaire X : Lettres doublées : pas de construction pour « - AA - » (4.10). Deux parents : 31A2363 (la posture) et 31AA236 (figure féminine couchée) : to…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [epithetes_coordonnees+enumeration] « couché sur un flanc, étendu » | c1 [epithetes_coordonnees] « couché sur un flanc, étendu » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `33C3211|fr` (strate S5)

Commentaire W : Doutes : (1) synonymes par le mot-clé « andouille » seul ; « pantalon » (qui n'est pas un terme) fait hésiter sur « aucun autre ». (2) D2 do…

Commentaire X : Trois termes séparés par « ; » : synonymes (mot-clé « andouille » seul). Chaque terme est un seul type composé (5.2) : « entre femmes … pour…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c2 [relation_personnages] « rivalité entre femmes pour l'amour d'un homme » | absente |

### `33C9|fr` (strate S8)

Commentaire W : Trois déclencheurs : D9 `categorie`, D1 (énumération : Frau Minne ou autres), D11 « autres ». Le « autres » est relatif à Frau Minne, non au…

Commentaire X : Plusieurs lacunes. « 'Frau Minne' et autres allégories » : 3.1 demande énumération et ellipse ; « autres » n'est pas lu comme D11 (il ne s'o…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D11) | c3 [residuel] « autres allégories » | absente |
| fonction (construction sans correspondante chez W ; D13) | absente | c3 [ellipse] « autres allégories » |
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `33CC333|fr` (strate S5)

Commentaire W : Deux parents (33C333 : choix entre richesse et jeunesse ; 33CC33 : femme faisant son choix) : tout non distinctif. D2 relevé par le déclench…

Commentaire X : Deux parents (4.10) : 33C333 donne le choix et ses deux options, 33CC33 la femme qui choisit : tout non distinctif. Doute : D2 relevé par «…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c2 [coordination_entites] « richesse et jeunesse » | c2 [autre] « richesse et jeunesse » |

### `41C6122|fr` (strate S0)

Commentaire W : D1 énumération (aucune source de synonymie). Doute : « etc. » n'est pas un déclencheur de la liste (ni D1 ni ellipse décrite) : il n'est pas…

Commentaire X : Même doute que 43C21 : « etc. » n'est pas dans le guide ; D1 + D13 `autre` par analogie avec « and others ». Type restitué inventé (pâte_sem…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « etc. » |

### `42D119|fr` (strate S0)

Commentaire W : Doute : la virgule sépare deux descriptions de même issue mais de forme différente (verbe / nom + participe) : D1 retenu, énumération (aucun…

Commentaire X : Doute de déclencheur : la virgule sépare un groupe verbal et un groupe nominal (natures différentes) : pas de D1. Aucune figure n'est nommée…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c1 [enumeration] « essuyer un refus, la proposition rejetée » | absente |

### `43C21|fr` (strate S0)

Commentaire W : Aucun déclencheur retenu : « , etc. » n'est ni un D1 (pas deux termes de même nature) ni une ellipse listée ; l'ouverture de la liste n'est…

Commentaire X : Le guide ne traite pas « etc. » : je le relève comme D1 + D13 (par analogie avec « and variants », 3.1), précision `autre` ; le type restitu…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D1) | absente | c1 [enumeration] « sports, etc. » |
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « etc. » |

### `43C715|fr` (strate S11)

Commentaire W : D1 énumération : « jeux de doigts » et « jeux de poings » ; « jeux » est commun : pas d'ellipse (D13) car aucune tête n'est élidée. L'enfant…

Commentaire X : D1 énumération (le complément commun « jeux » est hors de l'étendue) et D13 tête élidée (comme « armes à manche et d'hast »). Termes de plus…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « de poings » |

### `45B433|fr` (strate S15)

Commentaire W : Doute : « autres » se lit d'abord par rapport aux termes cités (medals and other marks) ; je suis le 4.5 (precision autres, residu sauf les…

Commentaire X : Doute : le « autres » du libellé se rapporte à « décorations, médailles » (liste), mais le guide fixe l'élément residu par rapport aux sœurs…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c2 [enumeration] « décorations, médailles et autres marques d'honneur militaire » | c1 [variante_alternative] « décorations, médailles et autres marques d'honneur militaire » |
| fonction (construction sans correspondante chez X ; D1) | c1 [variante_alternative] « décorations, médailles » | absente |

### `45C17|fr` (strate S0)

Commentaire W : « etc. » n'est pas dans la liste fermée des déclencheurs : pas de construction ; je l'écris dans Φ par un élément autre. La requête (union d…

Commentaire X : « etc. » : D13, précision autre (aucune des quatre ne convient), restitution libre. Φ : l'union des termes cités et un élément autre pour l'…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « etc. » |

### `46B51|fr` (strate S17)

Commentaire W : Portée de « monétaire » : l'autre langue (un seul terme « dealing in money ») la fait porter sur les deux termes ; D13 tete_seule restitué.…

Commentaire X : D1 « , » : synonymes, par l'autre langue (« dealing in money » : un seul terme). Même Φ qu'une énumération : une union sur un référent (chaq…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c2 [ellipse] « transaction » | absente |

### `46C5134|fr` (strate S11)

Commentaire W : « un/des » : le « / » est un D1 au sens littéral; fonction `autre` (nombre), sans effet sur Φ. Synonymes par l'autre langue (« robber(s) »).…

Commentaire X : Passif : l'agresseur est l'agent. « un/des » (barre oblique entre déterminants) et « (s) » : marques du nombre, pas de construction. « bandi…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c3 [autre] « un/des » | absente |

### `47C5|en` (strate S1)

Commentaire W : « etc. » : liste ouverte, non relevé (pas dans la liste des déclencheurs ; le D13 « and others » du 3.1 n'est pas décrit pour « etc. »). « (…

Commentaire X : « (industrial processes) » : glose en nom commun, sans « or » : pas de construction ; propriété de l'événement, non distinctive (parent « in…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « etc. » |

### `47F|fr` (strate S0)

Commentaire W : Aucun référent n'est nommé pour « avant et après la production » : j'écris un référent de sorte concept dont le type est l'union des deux te…

Commentaire X : Aucune fonction ne décrit exactement ce D1 de deux prépositions : `autre`. Ellipse (D13) sur « avant », précision `autre`. Φ : choix non rég…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration] « avant et après » | c1 [autre] « avant et après la production » |
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « avant » |

### `48A96|en` (strate S0)

Commentaire W : Énumération : les mots-clés donnent les deux termes entiers (« psychotic art », « psychiatric art »), donc deux types composés dans l'union…

Commentaire X : Le premier terme n'a gardé que son modificateur : D13 tete_elidee, comme « armes à manche et d'hast ». Termes de plusieurs mots dans une uni…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « psychotic » |

### `48C5255|fr` (strate S9)

Commentaire W : Doute : le « en » de « en perspective » déclenche D5 par la lettre du § 2.1, mais c'est une manière (dessin en perspective = perspective dra…

Commentaire X : Pas de construction : j'ai jugé que « en perspective » n'est pas un D5 (« en » de manière, aucune figure « X en Y »), mais la liste fermée (…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D5) | c1 [role_apparence] « un dessin en perspective » | absente |

### `71B23|en` (strate S7)

Commentaire W : Doute : « story of X » sans parenthèses relève du D4 (« of » + figure) alors que « (story of) » entre parenthèses n'est pas une construction…

Commentaire X : Doute : « story of » sans parenthèses, mot de rubrique (4.9) : theme (L1), non D4. Si l'on lisait comme « (story of) X », Φ ne serait que le…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c1 [possession_parente] « story of Mahalaleel » | absente |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `71C11443|en` (strate S6)

Commentaire W : Doutes : (1) « ordered to leave Egypt with Sarah » traité comme discours rapporté (5.6) : contenu en concept, donc Sarah n'est pas figurée n…

Commentaire X : « ordered to leave Egypt with Sarah » traité comme discours rapporté (5.6) : le contenu est un concept, sans Sara ni l'Égypte figurées ; l'a…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D3) | absente | c3 [relation_personnage_objet] « Abraham is summoned before Pharaoh, and is ordered to leave… » |

### `71C3146|fr` (strate S3)

Commentaire W : D1 (deux figures nommées, le parent est un épisode : designation_d_episode, même Φ que copresence) et D2 (nom d'action, deux participants).…

Commentaire X : D2 (nom d'action, deux figures) et D1 en coprésence. Réciprocité du mariage notée en élément autre (L5), comme « X and Y embracing » : c'est…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=designation_d_episode | coordination_entites=copresence |

### `71C3183|fr` (strate S5)

Commentaire W : Beaucoup de déclencheurs : D1 (deux), D2 (deux), D4 (quatre). Seule la portée de « pendant que » fait deux lectures : aucune source ne dit s…

Commentaire X : Huit déclencheurs. Doutes : le point-virgule entre propositions comme D1 (fonction « autre ») ; « pendant que » écrit en relation entre évén…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c2 [coordination_entites] « Jacob et ses femmes préparent le départ; Rachel vole les ido… » | c6 [autre] « Jacob et ses femmes préparent le départ; Rachel vole les ido… » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71D1833|en` (strate S7)

Commentaire W : « preparations for the feast » : nom d'action + for + chose : événement et relation « for » (aucun rôle). Aucun participant figuré autre que…

Commentaire X : Rattachement de « at Joseph's house » : au banquet (« the feast at … ») ou aux préparatifs. Rien dans la feuille n'exclut l'un : l'autre lan…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `71E13852|fr` (strate S10)

Commentaire W : D4 (« la gloire du Seigneur ») et renvoi D6 hors Φ. Pas de D2 : nuée et tabernacle ne sont pas des figures. La parenthèse « (quand la nuée s…

Commentaire X : Pas de D2 : les participants des verbes n'ont qu'une figure (les Israélites). « alors » n'est pas écrit. « Seigneur » en type (une seule lan…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `71E222|fr` (strate S0)

Commentaire W : Aucun déclencheur : une seule figure (Dieu), le feu et les offrandes sont des choses : pas de D2. Le rattachement de « sur l'autel » (aux of…

Commentaire X : Aucun déclencheur : une seule figure (Dieu) ; le feu et les offrandes sont des choses. Doute de rattachement : « sur l'autel » peut se rappo…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71E31211|fr` (strate S16)

Commentaire W : Aucune source n'exclut une précision du numéral (4.6). « et » entre deux participes : D1 `autre`. Le « ~ le livre des Nombres » est dans le…

Commentaire X : Pas de D2 (une seule figure : le peuple). « faites et utilisées » : D1 `autre` (deux événements). « ~ le livre des Nombres » est dans le par…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=cardinalite_figuree |
| representabilite (multiensemble seulement) | non_representable\|non_representable | non_representable |
| ambiguite | intrinseque | aucune |

### `71E335|en` (strate S5)

Commentaire W : Beaucoup de déclencheurs : D2 (verbe « places »), D5 (« as successor », même figure), deux D4 (« his hands », « Joshua's head »), D1 (coprés…

Commentaire X : Pas de D2 : « chosen » n'a qu'une figure ; « places … on Joshua's head » n'a qu'une figure participante (la tête n'en est pas une) ; Éléazar…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c1 [relation_personnages] « Joshua is chosen as successor to Moses, who places his hands… » | absente |

### `71G|en` (strate S7)

Commentaire W : « of » + figure après « story » : D4 par la lettre du guide, Φ à la possession. Mais « story » est un mot de rubrique (4.9) et une lecture t…

Commentaire X : Doute de gabarit : « story of » n'est pas entre parenthèses ici, mais joue le rôle du préfixe « (story of) » (4.9), commun à « story of Davi…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c1 [possession_parente] « story of Saul » | absente |

### `71I232|fr` (strate S0)

Commentaire W : Aucun déclencheur : « ordonne d'abattre Joab » est une parole rapportée (5.6) ; Joab n'est pas participant de « ordonner », son nom reste da…

Commentaire X : « ordonne d'abattre » ressemble au discours rapporté (5.6, « dit de prendre garde »), qui laisserait Joab hors de Φ ; le parent « Salomon et…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D2) | absente | c1 [relation_personnages] « Salomon ordonne d'abattre Joab » |

### `71K422|fr` (strate S9)

Commentaire W : Numéral « dix » : aucune source n'exclut l'ensemble connu (mot-clé « Tribus du Nord ») ni la cardinalité (mot-clé « dix ») : deux lectures (…

Commentaire X : Aucune source ne tranche entre cardinalité figurée et ensemble connu (4.6). Je n'ai pas relevé de D5 pour « en exil » ni « en Assyrie » : «…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D5) | c2 [role_apparence] « les dix tribus sont emmenées en exil » | absente |

### `71L122|en` (strate S7)

Commentaire W : Doute : « 's » est lexicalement un D4 (2.1), même après un nom d'action (la restriction du 3.7 ne vise que « of », « de ») : D4 relevé, rela…

Commentaire X : « 's » après un nom d'action : traité comme « of » + nom d'action (3.7) : pas de D4, un événement avec rôles. Ce cas n'est pas réglé par le…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c2 [possession_parente] « Abijah's war » | absente |

### `71L3234|fr` (strate S4)

Commentaire W : Doutes : (1) « torturés et mis à mort » : un D1 d'une fonction qu'aucune de la liste ne décrit (conjonction d'événements) : autre ; à signal…

Commentaire X : D1 (coprésence en désignation d'épisode : parent = histoire), D1 `autre` (trois participes), D2 (« amenés devant Nabuchodonosor »). « toutes…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `71N1342|fr` (strate S5)

Commentaire W : Libellé très chargé ; doutes : « sa maison et de sa terre » et « restitution… » : la demande est un discours rapporté (5.6), son contenu est…

Commentaire X : Libellé long : huit déclencheurs. Doutes : « en conversation » est un D5 possible (non relevé, « en » d'état) ; « avec Élisée » est co_agent…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D5) | c5 [role_apparence] « roi d'Israël, qu'elle trouve en conversation » | absente |
| fonction (construction sans correspondante chez X ; D1) | c9 [autre] « va avec son fils auprès du roi d'Israël, qu'elle trouve en c… » | absente |
| fonction (construction sans correspondante chez X ; D1) | c10 [autre] « à son retour la Shounamite va avec son fils auprès du roi d'… » | absente |
| fonction (construction sans correspondante chez W ; D2) | absente | c5 [relation_personnages] « conversation avec Élisée » |

### `71P133|fr` (strate S16)

Commentaire W : Doutes : (1) « trois Hébreux » : cardinalité ou ensemble connu (4.6) ; le parent nomme l'ensemble, la sœur 71P135 les trois noms : aucune so…

Commentaire X : Aucune source ne tranche « trois Hébreux » : nombre figuré ou nom du groupe (parent : « histoire des trois Hébreux »). « sept fois » : un D1…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (numeral) | numeral=epithete_d_un_ensemble | (aucune) |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `71P34|fr` (strate S4)

Commentaire W : D1 (synonymes par les mots-clés, mécaniquement : l'union est le même Φ qu'une énumération), D9 [categorie, aspect]. Le nom de scène s'écrit…

Commentaire X : « : » = catégorie (nom de scène + description) ; « ~ » = aspect ; l'ordre des marques est « : » puis « ~ ». Énumération confirmée par les en…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [variante_alternative] « le châtiment et la libération » | c1 [enumeration] « le châtiment et la libération » |

### `71Q|fr` (strate S7)

Commentaire W : Même doute que pour 71G : « histoire d'Esther » déclenche D4 par la lettre du guide (« de » + figure, tête non action), Φ à la possession ;…

Commentaire X : Même doute que pour 71G : « histoire d' » est sans parenthèses ici mais joue le rôle du préfixe « (histoire de) » (4.9) ; je n'ai relevé ni…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c1 [possession_parente] « histoire d'Esther » | absente |

### `71R14231|fr` (strate S0)

Commentaire W : Identités non dites : « le roi » et « Darius » sont lus comme un seul référent ; « la sienne » comme la tête d'Apamene (parallélisme avec «…

Commentaire X : Une figure, un référent : « Darius », « le roi », « du roi » sont le même référent. « la sienne » (pronom possessif, non listé) : la tête d'…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c3 [possession_parente] « la sienne » | absente |
| fonction (construction sans correspondante chez X ; D2) | c4 [relation_personnages] « Apamene, la concubine du roi Darius, enlève la couronne de l… » | absente |

### `71T|fr` (strate S7)

Commentaire W : Titre d'une œuvre (3.10) : le libellé désigne les scènes du livre; pas de D4 pour « de Tobit », interne au titre. Aucun numéro, mais le pare…

Commentaire X : « livre » se lit ici comme le livre biblique : le parent (Ancien Testament) et les enfants (scènes du livre) écartent l'objet. Un titre pris…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (reference_texte) | reference_texte=titre_d_oeuvre | reference_texte=libelle_entier |

### `71Y2(Eccles. 1:4)|en` (strate S16)

Commentaire W : Doutes : le « and » entre deux propositions est un D1 `autre` ; le verset cité est écrit comme événements (le libellé le cite, la notation d…

Commentaire X : Pas de D8 (notation sans suffixe). Le libellé est une citation : ses deux propositions sont un D1 `autre`. Le numéral (« three ») : aucune s…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c4 [possession_parente] « three ages of man » | absente |

### `73B3|en` (strate S7)

Commentaire W : D2 (nom d'action à deux figures) et D6 (renvoi, hors de Φ). « Christ-child » écrit comme un nom (désigne un individu). « in the temple » : c…

Commentaire X : D2 (nom d'action, deux figures) et D6 (renvoi). Rattachement de « in the temple » au prêtre ou à la circoncision : aucune source de la feuil…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `73C7423|fr` (strate S10)

Commentaire W : Discours rapporté : l'événement de parole, son agent, le contenu en concept de rôle theme ; ni son événement ni ses participants (5.6). Les…

Commentaire X : D9 : le « : » de discours rapporté ne tient dans aucune des trois valeurs ; j'ai pris contexte_restrictif (le contexte « partage d'héritage…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D9) | absente | c1 [deux_points_aspects] « Jésus-Christ, à propos d'un partage d'héritage, dit : '... g… » |

### `73C882|fr` (strate S6)

Commentaire W : « avec » après « priant dans le temple » : compagnon non régi (D3) ou participant de « prier avec » (D2, co_agent) ; aucune source ne tranch…

Commentaire X : D3 (compagnon d'une figure) et non D2 avec co_agent : l'anglais coordonne les deux personnages et ne fait prier que le Pharisien. Le D3 vise…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2+D3) | c1 [relation_personnage_objet+relation_personnages] « le Pharisien priant dans le temple avec le collecteur d'impô… » | absente |
| fonction (construction sans correspondante chez W ; D3) | absente | c1 [relation_personnage_objet] « le Pharisien priant dans le temple avec le collecteur d'impô… » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_seulement_plus_forte | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `73D322|fr` (strate S4)

Commentaire W : « éventuellement » n'est pas dans la liste du 5.9, mais a le même sens que « possibly » : Hanne en facultatif ; « ainsi que » n'est pas un d…

Commentaire X : Hanne (« éventuellement ») et le soldat (« il se peut que ») sont facultatifs (5.9) : hors de Φ et hors constructions. « devant » n'est pas…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `73D351|en` (strate S10)

Commentaire W : « Christ usually tied to a column » est facultatif (« usually », 5.9) : hors de Φ, sans D3. La victime n'est donc pas nommée dans Φ : je n'h…

Commentaire X : D2 sur « flagellation by soldiers, Christ » : le Christ, nommé dans le libellé, est le patient (parent « tortures of Christ »). « usually ti…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D2) | absente | c1 [relation_personnages] « flagellation by soldiers, Christ » |

### `73DD652|en` (strate S16)

Commentaire W : Doutes : (1) le « ; » (D1) rangé en `autre`. (2) « only » : quantification (`seul`, L8). (3) « the three crosses » : cardinalité ou ensemble…

Commentaire X : Lettres doublées, deux parents : tout est non distinctif (4.10, § 6). Doutes : (1) le « ; » est lu comme un D1 de coprésence ; (2) « only »…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [autre] « Christ on the cross; only scenes following the crucifixion a… » | c1 [coordination_entites] « Christ on the cross; only scenes following the crucifixion a… » |

### `73F2147|en` (strate S7)

Commentaire W : « after … » : préposition de temps, pas une construction (2.1) ; Φ : relation « after » de la condamnation vers la découverte. « Peter's esc…

Commentaire X : « Peter's escape » : « 's » devant un nom d'action : événement, pas de D4 (même choix que 71L122). « after » : préposition de temps, relatio…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c2 [possession_parente] « Peter's escape » | absente |

### `73F2148|en` (strate S0)

Commentaire W : Quatre déclencheurs : « ; » et « and » (deux D1 `autre` : séquence d'événements, aucune fonction de la liste ne convient), deux D2. « he » r…

Commentaire X : « he » reprend Herod (rattachement par l'accord et la proximité). D1 `autre` unique pour la suite des trois verbes. Le parent (Pierre perséc…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c2 [autre] « is smitten by an angel and dies » | absente |
| fonction (construction sans correspondante chez X ; D2) | c4 [relation_personnages] « he is smitten by an angel » | absente |

### `73F26121|fr` (strate S0)

Commentaire W : Aucune fonction de la liste ne décrit une coordination de deux verbes à sujet commun : `autre`. Le second D2 n'a qu'un participant nommé dan…

Commentaire X : D1 entre deux groupes verbaux : aucune des fonctions listées ne le décrit, d'où `autre`. Lu comme conjonction des deux événements ; l'altern…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c3 [relation_personnages] « guérit des malades » | absente |

### `73F2721|en` (strate S21)

Commentaire W : Doute : « preaching (and baptizing) » peut être lu (a) comme une énumération (l'un ou l'autre suffit), (b) comme les deux ensemble, (c) comm…

Commentaire X : Deux actions d'une même figure : la parenthèse « (and baptizing) » peut marquer le facultatif (non listé au 5.9) ou une conjonction ; aucune…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration] « preaching (and baptizing) » | c1 [autre] « preaching (and baptizing) » |
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `73F2911|fr` (strate S9)

Commentaire W : « en mission » et « en Inde » ne sont pas pris pour des D5 : « en » y est locatif ou de but, non « comme » (3.9 : X est un individu et Y une…

Commentaire X : « en mission », « en Inde » : le « en » est ici une destination, non une apparence : pas de D5, bien que le guide liste « en » (point noté).…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c2 [relation_personnages] « Jésus-Christ apparaît à Thomas » | absente |

### `73F2921|en` (strate S7)

Commentaire W : « in Andrapolis » se rattache au mariage ou à la fille : aucune source n'exclut l'un (les enfants répètent le libellé ; les mots-clés ne dis…

Commentaire X : D4 (« 's »). « story » est un mot de rubrique (4.9) : theme (L1). « wedding of » + une seule figure : pas de D2. Rôle de la fille : patient…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |
| ambiguite | intrinseque | aucune |

### `73G3261|fr` (strate S16)

Commentaire W : Aucune source ne tranche le sens des deux numéraux (l'aspect « ~ » n'exige pas Y comme figuré, mais le guide n'en tire pas de règle) : quatr…

Commentaire X : Deux numéraux pris comme noms d'un ensemble connu d'après le parent (le septuple) ; ils n'ont donc pas d'élément nombre. « troupe de cavalie…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| representabilite (multiensemble seulement) | non_representable\|non_representable\|non_representable\|non_representable | non_representable |
| ambiguite | intrinseque | aucune |

### `73G412|en` (strate S4)

Commentaire W : Beaucoup de déclencheurs. Doutes : (1) le « ; » entre deux propositions est relevé comme D1 `autre` (le guide ne dit pas si deux proposition…

Commentaire X : La réciprocité de « fight against » n'est pas écrite (agents d'un côté, patients de l'autre) : doute avec 3.5 (réciproque : L5). Pas de D2 p…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c7 [autre] « Michael and his angels fighting against the dragon and his f… » | absente |

### `83(OVID, Metamorphoses II:508-530)|en` (strate S5)

Commentaire W : Le D1 est une coprésence (3.3), le verbe fait le D2. Le parent ne nomme ni Junon, ni Téthys, ni Océanus : différences. La notation désigne u…

Commentaire X : Le passage « II:508-530 » est dans la notation, non dans le libellé : pas de D6 ni de D8. Précision designation_d_episode : le parent est un…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `83(OVID, Metamorphoses III:638-691)|en` (strate S5)

Commentaire W : Portée du génitif « Acoetes’s » : sur « ship » seul, ou sur « ship and crew ». Aucune source de la feuille ne tranche (sœurs et parent sans…

Commentaire X : Doute de portée du possessif : les deux langues placent le génitif à des endroits différents ; chacune exclut une lecture étroite et leur in…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `83(OVID, Metamorphoses V:107-148)|en` (strate S3)

Commentaire W : Doutes : (1) « The fight: » nom de scène sans rôle que le libellé ne dit pas : les figures ne sont pas liées à l'événement. (2) « others » :…

Commentaire X : D9 (catégorie : nom de scène + description), D1 (coprésence, désignation d'épisode : parent = recueil), D13 « others » (tête élidée, restitu…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |
| precision (ellipse) | ellipse=autre | ellipse=tete_elidee |

### `83(OVID, Metamorphoses V:294-331)|en` (strate S3)

Commentaire W : La référence est dans la notation, non dans le libellé : pas de D6 ni de source_texte (Φ ne lit que le libellé). Noms de groupes (majuscules…

Commentaire X : Le texte source (Ovide, V:294-331) est dans la notation, non dans le libellé : pas de D6. Groupes nommés : majuscule dans les deux langues s…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=designation_d_episode | coordination_entites=copresence |

### `83(OVID, Metamorphoses V:385-424)|en` (strate S5)

Commentaire W : Doute : « Calliope sings: » peut aussi se lire comme discours rapporté (contenu non figuré, 5.6) ; aucune source de la feuille ne l'exclut,…

Commentaire X : Doute sur le « : » : catégorie (scène + description, tout figuré) retenue ; une lecture « chant, contenu non figuré » (5.6) est possible, no…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (deux_points_aspects) | deux_points_aspects=contexte_restrictif | deux_points_aspects=categorie |

### `91B1119|fr` (strate S21)

Commentaire W : « (histoire de) » : gabarit. Le lien entre la progéniture et Saturne n'est pas dit (pas de « de Saturne » ici, contrairement à 91B1329) : no…

Commentaire X : Doutes : (1) « progéniture, compagnon(s), suite » lu comme mot de rubrique (theme), faute de relation dite (5.8) ; (2) « etc. » relevé comme…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D13) | absente | c2 [ellipse] « etc. » |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `91E12|en` (strate S6)

Commentaire W : « with a clod of earth » : relation lex:with (3.6), non un rôle instrument : le guide ne dit pas lequel quand le « with » donne la matière;…

Commentaire X : « with » est régi par le verbe (moyen, instrument) : un seul D2, pas de D3 (3.5, 3.6). « clod of earth » : deux choses, relation lex:of (3.7…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D3) | c2 [relation_personnage_objet] « Cura making man with a clod of earth » | absente |

### `92C35|fr` (strate S2)

Commentaire W : Portée des adjectifs postposés (ellipse tete_seule, 3.11) : aucune source n'exclut la lecture « sur relations seulement » ; la sœur 92C34 au…

Commentaire X : Portée des adjectifs (postposés en français) : sur « activités et relations » ensemble, ou sur « relations » seulement. L'anglais les place…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « activités » | absente |

### `92E55|en` (strate S21)

Commentaire W : Doute : le « ; » entre « Aeolus, guardian of the winds » et « 'Eolo' » est relevé comme D1 (deux désignations du même dieu) ; par le départa…

Commentaire X : « (story of) » : préfixe, ni construction ni élément. « 'Eolo' » : variante de nom citée par Ripa, deuxième clé ; « (Ripa) » : renvoi, hors…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D1) | c1 [enumeration] « Aeolus, guardian of the winds; 'Eolo' » | absente |

### `92L16|en` (strate S21)

Commentaire W : « Bacchus (Dionysus), Liber » : aucune des trois sources du 3.2 ne fait des synonymes, donc `enumeration` (même Φ : les désignations sont le…

Commentaire X : Les trois noms sont ceux d'un dieu : `synonymes` d'après le sens de 3.2 et les sœurs ; la règle de départage (autre langue, mots-clés, « or…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration] « Bacchus (Dionysus), Liber » | c1 [variante_alternative] « Bacchus (Dionysus), Liber » |

### `92L71|en` (strate S15)

Commentaire W : Règle du 4.5 : la lecture résiduelle s'écrit si une source la suggère (la sœur « single named centaurs »), et ne remplace la générale que si…

Commentaire X : Règle v1 : « (in general) » = classe générale. La lecture résiduelle (sauf 92L72, centaures nommés) est suggérée par la sœur, mais aucune so…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (residuel) | residuel~alt{autres,en_general} | residuel=en_general ; residuel~alt{autres,en_general} |

### `92L7213|fr` (strate S1)

Commentaire W : L'anglais de la feuille (« most important deeds ») ne correspond pas au français (feuille incohérente) : je lis le français. Portée des adje…

Commentaire X : D1 « activités et relations » (énumération) et D1 « non-agressives, amicales ou neutres » (alternative). Les mots « activités », « relations…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « activités » | absente |

### `94A11|fr` (strate S6)

Commentaire W : Le « en » du gérondif « en portant » n'est pas un D5 (suivi d'un verbe, non d'un nom). Sa valeur de simultanéité est écrite par un élément `…

Commentaire X : « en route vers » : « en » + « route » est une locution de déplacement, non une apparence : pas de D5 (doute : le déclencheur est lexical).…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `94I84|fr` (strate S5)

Commentaire W : Doutes : (1) le « ; » sépare une proposition (« Minerve intervient ») et un groupe nominal : pas de même nature, donc pas de D1 (2.1) ; Φ le…

Commentaire X : « ; » sépare une proposition verbale et un nom d'action : pas de même nature, donc pas de D1 (doute). D1 « et » : coordination_entites, dési…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `94L4116|en` (strate S6)

Commentaire W : « fight with » : « with » régi par le nom d'action : co_agent (3.5) ; lecture plus forte. « Hercules' » : le génitif saxon, D4 par le lexica…

Commentaire X : « 's » devant un nom d'action : pas de D4 (même choix que 71L122). « fight with » : participant en co_agent (3.5), donc plus forte. Hercule…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c2 [possession_parente] « Hercules' fight » | absente |

### `94M25|fr` (strate S7)

Commentaire W : D2 : « amoureux de » est un état à deux figures ; je l'écris en relation lex:amoureux_de (participe + préposition, 5.2), non en événement av…

Commentaire X : Doute : « amoureux de » est un adjectif, non un verbe ni un participe : pas de D2 selon la lettre de la liste, bien que deux figures s'y rel…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c1 [relation_personnages] « Thésée amoureux de Phèdre » | absente |

### `95A(ANCHISES)4|en` (strate S1)

Commentaire W : Ellipse tete_seule (comme « old men and women ») : les adjectifs portent sur les deux noms (écartée la portée étroite par la sœur 5). « acti…

Commentaire X : Portée des adjectifs (D13 tete_seule, 3.11) : sur « activities » seulement, ou sur les deux noms. Aucune source n'exclut la seconde (la sœur…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `95B(HERO & LEANDER)1|en` (strate S8)

Commentaire W : Même doute que 95B(HERO & LEANDER)6 : le D2 est relevé au sens littéral (2.1). Clé « HERO & LEANDER » refusée par cle_nom (« & ») : HERO et…

Commentaire X : La clé de notation « HERO & LEANDER » est refusée par le motif cle_nom (& interdit) : j'écris HERO et LEANDER, un nom par référent. « early…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c3 [relation_personnages] « Hero and Leander - early life, prime youth » | absente |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `95B(HERO & LEANDER)3|fr` (strate S8)

Commentaire W : D8 et D1 (désignation d'épisode : le parent est une histoire). Le parent français (« Ino ») contredit l'anglais : je suis l'anglais, cohéren…

Commentaire X : Le libellé fr du parent (« Ino ») est inattendu ; j'ai suivi le libellé en (« story of Hero and Leander ») pour `designation_d_episode`. « e…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D2) | absente | c3 [relation_personnages] « Héro et Léandre - exploits majeurs » |

### `95B(HERO & LEANDER)6|en` (strate S8)

Commentaire W : Doute : le D2 (nom d'action à deux participants figures, 4.9) est relevé au sens littéral, bien que les deux figures soient co-patients et n…

Commentaire X : La clé de notation « HERO & LEANDER » est refusée par le motif cle_nom : HERO et LEANDER, un nom par référent. Les deux personnages sont pat…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c3 [relation_personnages] « Hero and Leander - suffering, misfortune » | absente |

### `95B(HERO & LEANDER)79|en` (strate S8)

Commentaire W : D8, D1 (épisode : le parent est une histoire), D1 synonymes (règle 2 appliquée à la lettre ; « honoured by » est tronqué : rien n'est restit…

Commentaire X : « honoured by » est tronqué (aucun agent) : écrit comme événement « honour » dont les deux figures sont patients. Nom d'action « veneration…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « veneration, honoured by » | c3 [enumeration] « veneration, honoured by » |
| fonction (construction sans correspondante chez W ; D2) | absente | c4 [relation_personnages] « Hero and Leander - veneration, honoured by » |

### `98B(ALEXANDER THE GREAT)5133|en` (strate S6)

Commentaire W : D8 et D3 : « with » entre deux figures sans verbe : compagnon, relation lex:with (3.6). Doute de portée : « in the temple » situe Alexandre…

Commentaire X : D3 (compagnon, 3.6) : relation lex:with et distincts, aucun rôle. « in the temple » est rattaché à Alexandre ; le compagnon l'accompagne, ma…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D8) [D8] | c1 [subdivision] « Alexander with Jaddus in the temple of Jerusalem » | absente |

### `98B(JASON)1|en` (strate S4)

Commentaire W : D8 et D1. « (story of) » n'est rien (4.9) ; le générique « person from classical history » reprend Jason : un référent. Il est marqué différ…

Commentaire X : Même lecture que 98B(TULLUS HOSTILIUS)1 pour les aspects (mot de rubrique « life », thème, L1 : doute noté). Le générique « person from clas…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `98B(JUBELLIUS TAUREA, T.)68|fr` (strate S5)

Commentaire W : Libellé narratif long. Écrit : événements, rôles, possessions, discours-contenu en concept (5.6). Choix non réglés par le guide : « Sénat »…

Commentaire X : Clé de la notation écrite « JUBELLIUS TAUREA T. » (virgule refusée par cle_nom). Unité très chargée : « pour montrer qu'il préfère… » est éc…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D4) | absente | c9 [possession_parente] « la clémence du Sénat » |
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `98B(SABINUS, J.)61|fr` (strate S6)

Commentaire W : Clé « SABINUS, J. » refusée par le motif (virgule, point) : seule la forme du libellé est écrite. Beaucoup de choix : « ; » en D1 `autre` ;…

Commentaire X : Clé « SABINUS, J. » écrite « SABINUS J. » (virgule refusée). « ; » : D1 `autre` (doute, comme 11H(BENEDICT)531). « la pitié de l'empereur »…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D4) | c6 [possession_parente] « la pitié de l'empereur » | absente |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `98B(TULLUS HOSTILIUS)1|en` (strate S4)

Commentaire W : D8 et D1, comme 98B(JASON)1. Ici toutes les sœurs portent le générique « person from classical history » : non distinctif. Le nom est dans l…

Commentaire X : Les trois termes de l'aspect : « life » est un mot de rubrique (4.9, « vie »), d'où un `theme` (L1) ; infancy et upbringing seraient des nom…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `98C(CORNELIA)51|en` (strate S5)

Commentaire W : Doute sur le numéral : les deux fils nommés sont deux référents distincts, ce qui écrit « two » sans élément nombre ; je ne tranche pas entr…

Commentaire X : Les deux fils sont écrits comme deux référents nommés, distincts (« au moins k » = k référents, 4.6), sans collection ni élément nombre. « T…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (numeral) | numeral=epithete_d_un_ensemble | numeral=cardinalite_figuree |

### `98C(SULPICIA)8|en` (strate S13)

Commentaire W : Doute : la virgule entre deux adjectifs n'est pas un cas du guide (3.12 vise des noms de qualité d'une figure) ; j'ai pris epithetes_coordon…

Commentaire X : Gabarit 4.9 : « person from classical history » reprend Sulpicia (type de plus, pas de second référent). « - … extensions ~ … » : un seul th…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c2 [epithetes_coordonnees] « fabulous, clearly legendary » | c2 [enumeration] « fabulous, clearly legendary » |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | W | X | formes différentes |
|---|---|---|---|---|
| 11C14\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11D511\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11FF4322\|fr | S6 | schema_controle ; 2 lecture(s) ; 21+17 éléments/atomes | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | non |
| 11G25\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11H(ALEXIS)9\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(ALL SAINTS)69\|fr | S19 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(ALOYSIUS GONZAGA)33\|fr | S19 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(ANDREW)35\|en | S19 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(ANSELM)2\|en | S1 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(ANTONY OF PADUA)342\|fr | S2 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11H(ANTONY OF PADUA)81\|fr | S5 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(BARLAAM & JOSAPHAT)8\|en | S19 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11H(BENEDICT)531\|fr | S19 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11H(BENEDICT)\|en | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(BERNARD)\|en | S4 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11H(BERNARDINO)33\|fr | S4 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11H(BLAISE)1\|fr | S4 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(BLAISE)8\|en | S5 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(BONAVENTURA)\|en | S3 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(BONIFACE)\|en | S5 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(BONIFACE)\|fr | S5 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(CHARLEMAGNE)59\|en | S19 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(CHRISTOPHER)2\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(COSMAS & DAMIAN)35\|en | S3 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11H(FIDELIS)\|fr | S7 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(FOURTEEN HOLY HELPERS)13\|en | S3 | schema_controle ; 2 lecture(s) ; 114+113 éléments/atomes | schema_controle ; 1 lecture(s) ; 114 éléments/atomes | non |
| 11H(FRANCIS)\|en | S1 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(FRANCIS)\|fr | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(GEORGE)66\|fr | S6 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(GILES)1\|fr | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(GREGORY)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 11H(HIPPOLYTUS)84\|en | S8 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(HOMOBONUS)13\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(IGNATIUS)\|en | S4 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(IGNATIUS)\|fr | S5 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(JOHN GUALBERTO)\|fr | S2 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(JOHN OF CAPESTRANO)9\|en | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(JOHN THE BAPTIST)1\|fr | S19 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(JOHN)1\|en | S19 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(JOSEPH)\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11H(JUDOC)\|fr | S1 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(LAMBERT)\|en | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(LAMBERT)\|fr | S4 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(LAZARUS)35\|en | S3 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 20 éléments/atomes | non |
| 11H(LEO THE GREAT)1\|fr | S19 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(LIVINUS)119\|en | S6 | schema_controle ; 3 lecture(s) ; 15+15+15 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11H(LUKE)52\|fr | S6 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(MARTIAL)59\|fr | S1 | schema_controle ; 2 lecture(s) ; 7+8 éléments/atomes | schema_controle ; 2 lecture(s) ; 7+6 éléments/atomes | non |
| 11H(NORBERT)\|fr | S5 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(PETER CANISIUS)13\|en | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(PETER CANISIUS)36\|en | S1 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(PETER NOLASCO)\|en | S2 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(PETER)131\|fr | S19 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11H(PHILIP BENIZZI)\|en | S4 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(PHILIP BENIZZI)\|fr | S4 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(RAYMUND)\|en | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(SERVATIUS)12\|en | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(SIMEON STYLITES)13\|en | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(SIMEON)4\|fr | S1 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(SIMON STOCK)81\|en | S19 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(VINCENT DE PAUL)\|en | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(WILLIBRORD)\|fr | S7 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(ZENO)32\|en | S2 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11HH(BRIDGET)6\|en | S5 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11HH(CECILIA)0\|fr | S1 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11HH(GENEVIEVE)81\|en | S19 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11HH(GERTRUDE OF NIVELLES)51\|fr | S7 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11HH(JUSTA & RUFINA)84\|fr | S5 | schema_controle ; 2 lecture(s) ; 14+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 15+14 éléments/atomes | non |
| 11HH(LUCY)34\|en | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11HH(MARY MAGDALENE)41\|en | S2 | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | schema_controle ; 1 lecture(s) ; 27 éléments/atomes | non |
| 11HH(MYRRHOPHORES)82\|fr | S19 | schema_controle ; 2 lecture(s) ; 11+10 éléments/atomes | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | non |
| 11HH(MYRRHOPHORES)83\|en | S19 | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+7 éléments/atomes | non |
| 11HH(PERPETUA & FELICITAS)61\|en | S4 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11HH(PETRONILLA)13\|en | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11HH(PETRONILLA)81\|en | S8 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11HH(PETRONILLA)82\|en | S8 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11I62(ADAM)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11I62(GIDEON)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11I62(GOG & MAGOG)5\|en | S3 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | non |
| 11I62(ISH-BOSHETH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11I62(ISH-BOSHETH)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11I62(JABAL)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11I62(JABAL)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11I62(JESUS SIRACH)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11I62(JOSEPH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11I63(EVE)3\|fr | S13 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11I63(EVE)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11I72(JUDAS ISCARIOT)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11I72(JUDAS ISCARIOT)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11I72(MALEFACTORS)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11I72(MALEFACTORS)7\|fr | S20 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11P32\|fr | S3 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11P341\|fr | S15 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11P372\|en | S0 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11Q21\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11Q7326\|fr | S16 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11Q7441\|fr | S2 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 11QQ140\|en | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11S711\|en | S16 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11S714\|en | S16 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12A43492\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12A52111\|fr | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 12A52112\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12A751\|en | S23 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 12A755\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12A913\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12A943\|en | S15 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 12C5\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 12F2123(SUOVETAURILIA)\|en | S23 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 2 lecture(s) ; 7+14 éléments/atomes | non |
| 12F2123(TAUROBOLIA)\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12F92(SAECULARES LUDI)\|en | S3 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12H13(RAMA)61\|en | S13 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | non |
| 12H13(VAMANA)11\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 12H13(VISHNU)1\|fr | S8 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12H13(VISHNU)9\|fr | S8 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12L13(THOR)\|en | S0 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 2 lecture(s) ; 4+7 éléments/atomes | non |
| 12L13(THOR)\|fr | S0 | schema_controle ; 2 lecture(s) ; 4+6 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 12S72\|en | S11 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 12U(THEOSOPHY)10\|en | S1 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 22E34\|en | S15 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 23F\|fr | S12 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 23G2\|en | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 23G5\|fr | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 23H321\|en | S15 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+7 éléments/atomes | non |
| 23R31\|en | S16 | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | non |
| 23R32\|en | S16 | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | non |
| 23R\|en | S1 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 23T22\|en | S21 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F29(KANGAROO)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 25F37(TROCHILUS)\|fr | S1 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F38(BUSTARD)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F711(BUTTERFLY)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F72(SQUID)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25FF24(BISON)\|en | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 25FF24(MUSK-DEER)\|fr | S20 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 25FF24(WINGED HORSE)\|en | S14 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25FF26(WOMBAT)\|fr | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 25FF39(WRYNECK)\|en | S14 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 25FF62\|fr | S11 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 25FF91\|en | S22 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 25G21(FIG)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G21(GOURD)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G21(ORANGE)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(APPLE-TREE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(AVOCADO)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(DATE-PALM)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(INDIAN BANYAN)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 25G3(PINE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(POPLAR)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G31(BUCKTHORN)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G31(JUNIPER)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G41(ORCHID)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25II155\|fr | S16 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25KK13\|en | S12 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 25KK1\|en | S12 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 26C114\|en | S16 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 26F22\|en | S17 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 29\|fr | S1 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 31A140\|fr | S12 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 31A22232\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31A2363\|fr | S0 | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31A251611\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 31A26212\|fr | S15 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 31A262321\|en | S15 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 31A26252\|fr | S15 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 31A32\|en | S16 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 31A35\|en | S16 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 31A4413\|fr | S18 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31A4629(ERGOTISM)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 31AA2363\|fr | S22 | schema_controle ; 2 lecture(s) ; 6+6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 31AA25433\|fr | S2 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 31AA3332\|fr | S22 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31AA4512\|en | S22 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 31E23331\|fr | S0 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 32A11\|fr | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 33C3211\|fr | S5 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 33C9\|fr | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 33CC333\|fr | S5 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 41A3914\|fr | S1 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 41AA193\|en | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 41AA196\|fr | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 41B123\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 41B123\|fr | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 41C27(SKIMMER)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 41C382\|fr | S12 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 41C6122\|fr | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 41C642\|fr | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 42A23\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 42AA511\|en | S22 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 42D119\|fr | S0 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 43C1144\|en | S18 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 43C21\|fr | S0 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 43C3963\|en | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 43C715\|fr | S11 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 43C716\|en | S5 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 43C751\|en | S7 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 43C941\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 44B23\|fr | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 44BB16511\|en | S22 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 44BB195\|fr | S21 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 44G171\|en | S2 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 44G3191\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 45B13\|en | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 45B433\|fr | S15 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 45B621\|en | S17 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 45C17\|fr | S0 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 45C8\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 46B51\|fr | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 46C1595\|fr | S21 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 46C5131\|fr | S18 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 46C57\|fr | S15 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 46E61\|fr | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 47B1823\|fr | S15 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 47C5\|en | S1 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 47D8(GRINDSTONE)\|fr | S4 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 47F\|fr | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 47I15(HOE)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 47I15(SCYTHE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 48A9823\|en | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 48AA98312\|fr | S22 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48C3535\|en | S23 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48C5255\|fr | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 48C8543\|en | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 48C8548\|fr | S15 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 48CC73512\|en | S1 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 48CC73513\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48CC7523\|fr | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 48CC75611\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 49E3951\|fr | S14 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 49H1\|en | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 49N3\|en | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 54EE1\|en | S22 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 57AA61\|en | S22 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71B23\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 71C11443\|en | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71C11822\|fr | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71C1321\|fr | S6 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71C2151\|en | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71C2151\|fr | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71C3146\|fr | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71C3183\|fr | S5 | schema_controle ; 2 lecture(s) ; 26+27 éléments/atomes | schema_controle ; 1 lecture(s) ; 27 éléments/atomes | non |
| 71C3184\|en | S6 | schema_controle ; 1 lecture(s) ; 24 éléments/atomes | schema_controle ; 1 lecture(s) ; 22 éléments/atomes | non |
| 71D1833\|en | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | non |
| 71E1112\|fr | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71E1134\|en | S6 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71E126\|fr | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71E127\|en | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71E133\|fr | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71E13852\|fr | S10 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 18 éléments/atomes | non |
| 71E222\|fr | S0 | schema_controle ; 2 lecture(s) ; 11+11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71E31211\|fr | S16 | schema_controle ; 2 lecture(s) ; 16+15 éléments/atomes | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | non |
| 71E325\|fr | S9 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71E335\|en | S5 | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | schema_controle ; 1 lecture(s) ; 24 éléments/atomes | non |
| 71E522\|en | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 71E5284\|en | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71E531\|en | S10 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71F215\|fr | S7 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71F21865\|en | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71F21882\|en | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71F21882\|fr | S0 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 71F271\|en | S4 | schema_controle ; 2 lecture(s) ; 18+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 16+13 éléments/atomes | non |
| 71F311\|fr | S7 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 71G\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71H15211\|fr | S6 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71H1531\|fr | S0 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | non |
| 71H26662\|fr | S14 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 71H751\|en | S6 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71H9242\|en | S18 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71I232\|fr | S0 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71K422\|fr | S9 | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+7 éléments/atomes | non |
| 71L122\|en | S7 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71L2113\|fr | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 71L232\|fr | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71L3234\|fr | S4 | schema_controle ; 1 lecture(s) ; 20 éléments/atomes | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | non |
| 71M54\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71N1342\|fr | S5 | schema_controle ; 1 lecture(s) ; 32 éléments/atomes | schema_controle ; 1 lecture(s) ; 38 éléments/atomes | non |
| 71O952\|en | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 71P133\|fr | S16 | schema_controle ; 2 lecture(s) ; 16+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 16+15 éléments/atomes | non |
| 71P34\|fr | S4 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71Q\|fr | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71R14231\|fr | S0 | schema_controle ; 1 lecture(s) ; 28 éléments/atomes | schema_controle ; 1 lecture(s) ; 28 éléments/atomes | non |
| 71S412\|en | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71S412\|fr | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71U432\|fr | S6 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 71W64(Job 38:7)\|en | S23 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71W64(Job 41)\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71W64(Job 41)\|fr | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71Y2(Eccles. 12:11)\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71Y2(Eccles. 1:4)\|en | S16 | schema_controle ; 2 lecture(s) ; 12+11 éléments/atomes | schema_controle ; 2 lecture(s) ; 12+11 éléments/atomes | non |
| 71Z16\|en | S10 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 71Z18\|en | S10 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71Z21\|en | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71Z41\|en | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73A2354\|en | S7 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 73B3\|en | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | non |
| 73B691\|fr | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73C463\|en | S6 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73C7476\|en | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 73C7477\|fr | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73C815\|fr | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73C882\|fr | S6 | schema_controle ; 2 lecture(s) ; 9+10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73D322\|fr | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73D351\|en | S10 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73D351\|fr | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 73D431\|fr | S16 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 73D682\|en | S5 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73D682\|fr | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 73D733\|fr | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 73D82(COCK ON COLUMN)\|en | S23 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 73D82(FOOTPRINTS OF CHRIST)\|en | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73D82(NAILS)\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73D82(REED)\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73D82(REED)\|fr | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73DD652\|en | S16 | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | schema_controle ; 2 lecture(s) ; 12+11 éléments/atomes | non |
| 73F2147\|en | S7 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 73F2236\|en | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73F223812\|fr | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73F25214\|en | S16 | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | non |
| 73F26121\|fr | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 73F2632\|en | S0 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 73F2721\|en | S21 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+3 éléments/atomes | non |
| 73F2911\|fr | S9 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 73F2921\|en | S7 | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 73F29221\|fr | S4 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | non |
| 73F3564\|fr | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 73G325\|en | S14 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 18 éléments/atomes | non |
| 73G3261\|fr | S16 | schema_controle ; 4 lecture(s) ; 10+9+9+8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73G412\|en | S4 | schema_controle ; 1 lecture(s) ; 22 éléments/atomes | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | non |
| 83(OVID, Metamorphoses II:496-507)\|en | S5 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 83(OVID, Metamorphoses II:90-110)\|en | S0 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 83(OVID, Metamorphoses III:165-205)\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 83(OVID, Metamorphoses III:253-272)\|en | S0 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 83(OVID, Metamorphoses III:638-691)\|en | S5 | schema_controle ; 2 lecture(s) ; 11+9 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 83(OVID, Metamorphoses V:200-249)\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 83(OVID, Metamorphoses V:294-331)\|en | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 83(OVID, Metamorphoses V:385-424)\|en | S5 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 83(OVID, Metamorphoses XIII:1-122)\|fr | S14 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 83(OVID, Metamorphoses XIII:429-480)\|en | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 91B1119\|fr | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 91E12\|en | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 92B1121\|en | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 92B29121\|fr | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 92C5911\|fr | S18 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 92D19219\|fr | S3 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 92G47\|en | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 92I7117\|en | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 92L211\|fr | S3 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 92L314\|fr | S15 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 92L71\|en | S15 | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | non |
| 92L71\|fr | S15 | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | non |
| 92L7213\|fr | S1 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 92L72168\|fr | S6 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | non |
| 92LL714112\|en | S15 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 92LL7141\|en | S15 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 92M136\|fr | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 92N4\|en | S21 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 92N7\|en | S15 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 93A111\|en | S21 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 94A11\|fr | S6 | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 94B155\|en | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 94B161\|en | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 94D211\|en | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 94G6\|en | S5 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 94I84\|fr | S5 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 94L3322\|fr | S0 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 94L4114\|fr | S2 | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | non |
| 94L4116\|en | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 94L5\|en | S2 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 94P34\|en | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 95A(ANCHISES)4\|en | S1 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 2 lecture(s) ; 4+6 éléments/atomes | non |
| 95B(COMAETHO)7\|fr | S13 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 95B(HERO & LEANDER)1\|en | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 95B(HERO & LEANDER)3\|fr | S8 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 95B(HERO & LEANDER)79\|en | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 95B(HERO & LEANDER)7\|fr | S8 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 95B(POLYXENA)7\|en | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 96B431\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 96B431\|fr | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 96B71\|fr | S21 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 97A\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 97D3\|en | S15 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 97D\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 97F\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 97I4\|en | S15 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 97O8\|fr | S11 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 98B(ALEXANDER THE GREAT)514\|fr | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 98B(ALEXANDER THE GREAT)5341\|en | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 98B(AQUILIUS, M'.)8\|fr | S13 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 98B(BRUTUS, L.J.)68\|fr | S4 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 98B(CROESUS)51\|en | S6 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 98B(JASON)1\|en | S4 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 98B(JUBELLIUS TAUREA, T.)68\|fr | S5 | schema_controle ; 1 lecture(s) ; 30 éléments/atomes | schema_controle ; 1 lecture(s) ; 28 éléments/atomes | non |
| 98B(PAETUS)8\|en | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 98B(PYTHAGORAS)8\|en | S13 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 98B(SABINUS, J.)61\|fr | S6 | schema_controle ; 1 lecture(s) ; 31 éléments/atomes | schema_controle ; 1 lecture(s) ; 30 éléments/atomes | non |
| 98B(SOCRATES)7\|fr | S20 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 98B(TULLUS HOSTILIUS)1\|en | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 98B(VESPASIAN)7\|fr | S20 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 98C(CAMMA)7\|en | S13 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 98C(CORNELIA)51\|en | S5 | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | non |
| 98C(SPARTAN WOMEN)4\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 98C(SULPICIA)8\|en | S13 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| absente / ellipse | 18 | absente -> ellipse : 12; ellipse -> absente : 6 |
| absente / relation_personnages | 18 | absente -> relation_personnages : 5; relation_personnages -> absente : 13 |
| enumeration / variante_alternative | 18 | enumeration -> variante_alternative : 7; variante_alternative -> enumeration : 11 |
| absente / possession_parente | 13 | absente -> possession_parente : 4; possession_parente -> absente : 9 |
| absente / subdivision | 7 | absente -> subdivision : 5; subdivision -> absente : 2 |
| absente / relation_personnage_objet | 6 | absente -> relation_personnage_objet : 2; relation_personnage_objet -> absente : 4 |
| absente / autre | 5 | autre -> absente : 5 |
| absente / enumeration | 5 | absente -> enumeration : 2; enumeration -> absente : 3 |
| absente / role_apparence | 4 | role_apparence -> absente : 4 |
| autre / coordination_entites | 3 | autre -> coordination_entites : 1; coordination_entites -> autre : 2 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| enumeration / variante_alternative | 18 | enumeration -> variante_alternative : 7; variante_alternative -> enumeration : 11 |
| autre / coordination_entites | 3 | autre -> coordination_entites : 1; coordination_entites -> autre : 2 |
| autre / enumeration | 2 | enumeration -> autre : 2 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 2 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 2 |
| autre / epithetes_coordonnees | 1 | epithetes_coordonnees -> autre : 1 |
| autre+enumeration / epithetes_coordonnees | 1 | autre+enumeration -> epithetes_coordonnees : 1 |
| composition_scene / coordination_entites | 1 | coordination_entites -> composition_scene : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| coordination_entites+enumeration / enumeration | 1 | enumeration -> coordination_entites+enumeration : 1 |
| enumeration / epithetes_coordonnees | 1 | epithetes_coordonnees -> enumeration : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| absente / ellipse | 18 | absente -> ellipse : 12; ellipse -> absente : 6 |
| absente / relation_personnages | 18 | absente -> relation_personnages : 5; relation_personnages -> absente : 13 |
| enumeration / variante_alternative | 18 | enumeration -> variante_alternative : 7; variante_alternative -> enumeration : 11 |
| absente / possession_parente | 13 | absente -> possession_parente : 4; possession_parente -> absente : 9 |
| absente / relation_personnage_objet | 6 | absente -> relation_personnage_objet : 2; relation_personnage_objet -> absente : 4 |
| absente / autre | 5 | autre -> absente : 5 |
| absente / enumeration | 5 | absente -> enumeration : 2; enumeration -> absente : 3 |
| absente / role_apparence | 4 | role_apparence -> absente : 4 |
| autre / coordination_entites | 3 | autre -> coordination_entites : 1; coordination_entites -> autre : 2 |
| autre / enumeration | 2 | enumeration -> autre : 2 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| enumeration / variante_alternative | 18 | enumeration -> variante_alternative : 7; variante_alternative -> enumeration : 11 |
| autre / coordination_entites | 3 | autre -> coordination_entites : 1; coordination_entites -> autre : 2 |
| autre / enumeration | 2 | enumeration -> autre : 2 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 2 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 2 |
| autre / epithetes_coordonnees | 1 | epithetes_coordonnees -> autre : 1 |
| autre+enumeration / epithetes_coordonnees | 1 | autre+enumeration -> epithetes_coordonnees : 1 |
| composition_scene / coordination_entites | 1 | coordination_entites -> composition_scene : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| coordination_entites+enumeration / enumeration | 1 | enumeration -> coordination_entites+enumeration : 1 |
| enumeration / epithetes_coordonnees | 1 | epithetes_coordonnees -> enumeration : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 591 | 592 | 993 |
| avec marque | 549 | 550 | 993 |

Unités concernées par la clé de notation : 23. Écart de clé dû au schéma (E-3) : 1 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 95B(HERO & LEANDER)3\|fr | HERO & LEANDER | non | oui | W : [[["HERO"], ["LEANDRE"]]] ; X : [[["HERO"], ["LEANDER", "LEANDRE"]]] | W : [["HERO"]] ; X : [["HERO", "LEANDER"]] |

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11H(GERVASE & PROTASE)36\|en | GERVASE & PROTASE | oui | oui | W : [[["GERVASE"], ["PROTASE"]]] ; X : [[["GERVASE"], ["PROTASE"]]] | W : [["GERVASE", "PROTASE"]] ; X : [["GERVASE", "PROTASE"]] |
| 11HH(JUSTINA & CYPRIAN)81\|en | JUSTINA & CYPRIAN | oui | oui | W : [[["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]], [["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]]] ; X : [[["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]], [["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]]] | W : [["JUSTINA", "CYPRIAN"], ["JUSTINA", "CYPRIAN"]] ; X : [["JUSTINA", "CYPRIAN"], ["JUSTINA", "CYPRIAN"]] |
| 95B(HERO & LEANDER)6\|en | HERO & LEANDER | oui | oui | W : [[["HERO"], ["LEANDER"]]] ; X : [[["HERO"], ["LEANDER"]]] | W : [["HERO", "LEANDER"]] ; X : [["HERO", "LEANDER"]] |
| 98B(AQUILIUS, M'.)1\|en | AQUILIUS, M'. | oui | oui | W : [[["AQUILIUS M'.", "MANIUS AQUILIUS"]]] ; X : [[["AQUILIUS M'.", "MANIUS AQUILIUS"]]] | W : [["AQUILIUS M'."]] ; X : [["AQUILIUS M'."]] |
| 98B(AQUILIUS, M'.)4\|en | AQUILIUS, M'. | oui | oui | W : [[["MANIUS AQUILIUS"]]] ; X : [[["MANIUS AQUILIUS"]]] | W : [[]] ; X : [[]] |
| 98B(GRACCHUS, TIB. S.)3\|en | GRACCHUS, TIB. S. | oui | oui | W : [[["GRACCHUS TIB. S.", "TIBERIUS SEMPRONIUS GRACCHUS"]]] ; X : [[["GRACCHUS TIB. S.", "TIBERIUS SEMPRONIUS GRACCHUS"]]] | W : [["GRACCHUS TIB. S."]] ; X : [["GRACCHUS TIB. S."]] |
| 98B(PAULUS, L.A.)68\|en | PAULUS, L.A. | oui | oui | W : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] ; X : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] | W : [["PAULUS L.A."]] ; X : [["PAULUS L.A."]] |
| 98B(PAULUS, L.A.)69\|en | PAULUS, L.A. | oui | oui | W : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] ; X : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] | W : [["PAULUS L.A."]] ; X : [["PAULUS L.A."]] |
| 98B(SERTORIUS, Q.)5\|fr | SERTORIUS, Q. | oui | oui | W : [[["SERTORIUS Q.", "QUINTUS SERTORIUS"]]] ; X : [[["SERTORIUS Q.", "QUINTUS SERTORIUS"]]] | W : [["SERTORIUS Q."]] ; X : [["SERTORIUS Q."]] |
| 98B(TORQUATUS, T.M.)2\|fr | TORQUATUS, T.M. | oui | oui | W : [[["TORQUATUS T.M.", "TITUS MANLIUS TORQUATUS"]]] ; X : [[["TORQUATUS T.M.", "TITUS MANLIUS TORQUATUS"]]] | W : [["TORQUATUS T.M."]] ; X : [["TORQUATUS T.M."]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11H(BARLAAM & JOSAPHAT)8\|en | BARLAAM & JOSAPHAT | non | non | W : [[["JOSAPHAT"], ["BARLAAM"]]] ; X : [[["JOSAPHAT"], ["BARLAAM"]]] | W : [["JOSAPHAT", "BARLAAM"]] ; X : [["JOSAPHAT", "BARLAAM"]] |
| 11H(COSMAS & DAMIAN)35\|en | COSMAS & DAMIAN | non | non | W : [[["COSMAS"], ["DAMIAN", "DAMIANUS"]]] ; X : [[["COSMAS"], ["DAMIAN", "DAMIANUS"]]] | W : [["COSMAS", "DAMIAN"]] ; X : [["COSMAS", "DAMIAN"]] |
| 11HH(JUSTA & RUFINA)84\|fr | JUSTA & RUFINA | non | non | W : [[["JUSTE"], ["RUFINE"], ["SEVILLE"]], [["JUSTE"], ["RUFINE"], ["SEVILLE"]]] ; X : [[["JUSTA", "JUSTE"], ["RUFINA", "RUFINE"], ["SEVILLE"]], [["JUSTA", "JUSTE"], ["RUFINA", "RUFINE"], ["SEVILLE"]]] | W : [[], []] ; X : [["JUSTA", "RUFINA"], ["JUSTA", "RUFINA"]] |
| 11HH(PERPETUA & FELICITAS)61\|en | PERPETUA & FELICITAS | non | non | W : [[["PERPETUA"], ["FELICITAS"]]] ; X : [[["PERPETUA"], ["FELICITAS"]]] | W : [["PERPETUA", "FELICITAS"]] ; X : [["PERPETUA", "FELICITAS"]] |
| 11I62(GOG & MAGOG)5\|en | GOG & MAGOG | non | non | W : [[["GOG"], ["MAGOG"]]] ; X : [[["GOG"], ["MAGOG"]]] | W : [["GOG", "MAGOG"]] ; X : [["GOG", "MAGOG"]] |
| 95B(HERO & LEANDER)1\|en | HERO & LEANDER | non | non | W : [[["HERO"], ["LEANDER"]]] ; X : [[["HERO"], ["LEANDER"]]] | W : [["HERO", "LEANDER"]] ; X : [["HERO", "LEANDER"]] |
| 95B(HERO & LEANDER)79\|en | HERO & LEANDER | non | non | W : [[["HERO"], ["LEANDER"]]] ; X : [[["HERO"], ["LEANDER"]]] | W : [["HERO", "LEANDER"]] ; X : [["HERO", "LEANDER"]] |
| 95B(HERO & LEANDER)7\|fr | HERO & LEANDER | non | non | W : [[["HERO"], ["LEANDRE"]]] ; X : [[["HERO"], ["LEANDER", "LEANDRE"]]] | W : [["HERO"]] ; X : [["HERO", "LEANDER"]] |
| 98B(AQUILIUS, M'.)8\|fr | AQUILIUS, M'. | non | non | W : [[["AQUILIUS", "MOENIUS AQUILIUS"]]] ; X : [[["AQUILIUS M'.", "MOENIUS AQUILIUS"]]] | W : [["AQUILIUS"]] ; X : [["AQUILIUS M'."]] |
| 98B(BRUTUS, L.J.)68\|fr | BRUTUS, L.J. | non | non | W : [[["BRUTUS L.J.", "BRUTUS"], ["ARRUNS"]]] ; X : [[["BRUTUS L.J.", "BRUTUS"], ["ARRUNS"]]] | W : [["BRUTUS L.J.", "BRUTUS"]] ; X : [["BRUTUS L.J.", "BRUTUS"]] |
| 98B(JUBELLIUS TAUREA, T.)68\|fr | JUBELLIUS TAUREA, T. | non | non | W : [[["JUBELLIUS TAUREA T.", "T. JUBELLIUS TAUREA"], ["FULVIUS FLACCUS"]]] ; X : [[["JUBELLIUS TAUREA T.", "T. JUBELLIUS TAUREA"], ["FULVIUS FLACCUS"]]] | W : [["JUBELLIUS TAUREA T."]] ; X : [["JUBELLIUS TAUREA T."]] |
| 98B(SABINUS, J.)61\|fr | SABINUS, J. | non | non | W : [[["JULIUS SABINUS"], ["VESPASIEN"], ["EPONINE"]]] ; X : [[["SABINUS J.", "JULIUS SABINUS"], ["VESPASIEN"], ["EPONINE"]]] | W : [[]] ; X : [["SABINUS J."]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. W / X | appariées | non app. W / X | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 42 | 44 / 46 | 41 | 3 / 5 | 0,791 | [0,668 ; 0,910] | 0,742 | [0,591 ; 0,884] | 0,848 | -0,033 | 22 / 42 | 22 / 42 |
| strate | 951 | 1311 / 1289 | 1263 | 48 / 26 | 0,915 | [0,898 ; 0,931] | 0,907 | [0,889 ; 0,925] | 0,939 | 0,680 | 569 / 951 | 570 / 951 |

Accord brut de la fonction, avec D8 : F11 : 81,6 % ; strate : 92,2 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. W / X | appariées | non app. W / X | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 502 | 708 / 697 | 685 | 23 / 12 | 0,921 | [0,901 ; 0,942] | 0,912 | [0,889 ; 0,935] | 0,960 | 0,613 | 292 / 502 | 292 / 502 |
| fr | 491 | 647 / 638 | 619 | 28 / 19 | 0,900 | [0,874 ; 0,926] | 0,891 | [0,862 ; 0,919] | 0,914 | 0,681 | 299 / 491 | 300 / 491 |

Accord brut de la fonction, avec D8 : en : 92,8 % ; fr : 90,8 %.

