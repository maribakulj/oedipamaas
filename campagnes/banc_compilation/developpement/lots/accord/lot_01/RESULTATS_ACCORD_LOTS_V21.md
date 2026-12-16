# Accord entre annotateurs E et F, lot 01 du banc de compilation, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule : aucune adjudication, aucune fiche modifiée. 100 unités (unite.id), mêmes unités pour les deux annotateurs. Script : `scripts/accord_lots_v21.py` (importe `accord_pilote_v2.py` et `accord_pilote.py` sans modification), graine 1412, 2000 tirages bootstrap sur les unités. Aucune exclusion par défaut. La clé `cle_lots.tsv` ne sert qu'aux tableaux par strate, quota et langue. Empreintes des entrées : `resultats_accord_lots_v21.json`.

**Chiffres.** κ de la fonction, avec D8 : 0,895 [0,838 ; 0,947] ; sans D8 : 0,878 [0,811 ; 0,938] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 156 | 90,4 % | 0,895 | [0,838 ; 0,947] | oui | oui |
| sans D8 | 135 | 88,9 % | 0,878 | [0,811 ; 0,938] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | E | F |
|---|---|---|
| constructions | 152 | 151 |
| appariées | 147 | 147 |
| non appariées | 5 | 4 |

Parmi les 147 appariées, 136 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 156 | 90,4 % | 0,895 | [0,838 ; 0,947] |
| avec D8 | recouvrement non vide | 156 | 91,7 % | 0,909 | [0,853 ; 0,960] |
| sans D8 | ensembles égaux | 135 | 88,9 % | 0,878 | [0,811 ; 0,938] |
| sans D8 | recouvrement non vide | 135 | 90,4 % | 0,894 | [0,830 ; 0,952] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées E | non appariées F | accords de fonction |
|---|---|---|---|---|---|
| D1 | 58 | 57 | 1 | 0 | 51 |
| D2 | 20 | 14 | 3 | 3 | 14 |
| D3 | 2 | 2 | 0 | 0 | 2 |
| D4 | 9 | 9 | 0 | 0 | 9 |
| D5 | 5 | 5 | 0 | 0 | 5 |
| D6 | 6 | 6 | 0 | 0 | 6 |
| D7 | 5 | 5 | 0 | 0 | 5 |
| D8 | 21 | 21 | 0 | 0 | 21 |
| D9 | 18 | 18 | 0 | 0 | 18 |
| D10 | 3 | 3 | 0 | 0 | 3 |
| D11 | 2 | 1 | 1 | 0 | 1 |
| D12 | 4 | 4 | 0 | 0 | 4 |
| D13 | 3 | 2 | 0 | 1 | 2 |

Matrice de confusion de la fonction, avec D8 (lignes E, colonnes F) ; `+` joint les fonctions d'un `choix` :

| E \ F | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |
| 2 autre | 1 | 5 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  |  | 13 | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites+enumeration |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 18 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration |  |  |  |  |  |  | 17 |  |  |  |  |  |  |  |  |  |  |  |  | 1 |
| 8 enumeration+epithetes_coordonnees |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |
| 9 epithetes_coordonnees |  |  |  |  |  |  |  |  | 6 |  |  |  |  |  |  |  |  |  |  |  |
| 10 exclusion |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |
| 11 genre |  |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |  |  |  |  |
| 12 numeral |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |  |
| 13 possession_parente |  |  |  |  |  |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |  |
| 14 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  |  | 6 |  |  |  |  |  |  |
| 15 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |
| 16 relation_personnages | 3 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 14 |  |  |  |  |
| 17 residuel | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 1 |  |  |  |
| 18 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 5 |  |  |
| 19 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 21 |  |
| 20 variante_alternative |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  |  | 10 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. E | non app. F | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 147 | 5 | 4 | 0,895 | 0,878 |
| sans_mots_vides | 147 | 5 | 4 | 0,895 | 0,878 |
| seuil_jaccard_0.5 | 145 | 7 | 6 | 0,869 | 0,848 |
| etendue_seule_(alignement_v1) | 148 | 4 | 3 | 0,894 | 0,877 |

Précisions (paires de même fonction dont un côté porte une précision) : 88 paires, accord brut 97,7 %, κ 0,975.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 96,0 % | 0,885 | [0,760 ; 0,975] |
| multiensemble des classes égal | 100 | 93,0 % | 0,827 | [0,689 ; 0,933] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 19 | 1 |  |
| representable_equivalente | 3 | 76 |  |
| representable_seulement_plus_forte |  |  | 1 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,651 ; accord brut = 97,0 % (100 unités). Matrice (lignes E, colonnes F) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 94 | 1 |
| intrinseque | 2 | 3 |

Unités en désaccord : `12F2123(SUOVETAURILIA)|en` (E aucune, 1 lect. ; F intrinseque, 2 lect.); `31A2363|fr` (E intrinseque, 2 lect. ; F aucune, 1 lect.); `73G3261|fr` (E intrinseque, 4 lect. ; F aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 56 / 100 | 56,0 % | 0 | 56,0 % |
| avec marque difference/non_distinctif | 53 / 100 | 53,0 % | 0 | 53,0 % |
| nom : ensemble trié de toutes les clés | 56 / 100 | 56,0 % | 0 | 56,0 % |
| témoin : sans conversion E7 (normalisation v1) | 30 / 100 | 30,0 % |  | n.d. |

## 5. Confiance (lignes E, colonnes F)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 33 | 14 |  |
| moyenne | 5 | 37 | 2 |
| basse |  | 5 | 4 |

Accord brut 74,0 % ; κ 0,544 ; E plus confiant : 16 ; F plus confiant : 10.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 9 | 12/17 | 5/9 | 9/9 | 8/9 | 4/9 | 8/9 | 7 |
| S1 | 6 | 8/8 | 6/6 | 6/6 | 6/6 | 5/6 | 5/6 | 0 |
| S2 | 6 | 13/13 | 6/6 | 6/6 | 6/6 | 2/6 | 3/6 | 0 |
| S3 | 6 | 12/12 | 6/6 | 6/6 | 6/6 | 3/6 | 5/6 | 0 |
| S4 | 5 | 7/7 | 5/5 | 3/5 | 5/5 | 3/5 | 3/5 | 2 |
| S5 | 2 | 7/7 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S6 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 0 |
| S7 | 5 | 6/6 | 5/5 | 4/5 | 5/5 | 4/5 | 2/5 | 1 |
| S8 | 6 | 17/22 | 3/6 | 5/6 | 6/6 | 2/6 | 4/6 | 6 |
| S9 | 4 | 4/5 | 3/4 | 4/4 | 4/4 | 1/4 | 4/4 | 1 |
| S10 | 5 | 6/6 | 5/5 | 5/5 | 5/5 | 4/5 | 5/5 | 0 |
| S11 | 2 | 5/7 | 0/2 | 2/2 | 2/2 | 0/2 | 2/2 | 2 |
| S12 | 5 | 9/9 | 5/5 | 5/5 | 5/5 | 4/5 | 3/5 | 0 |
| S13 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 2/3 | 0 |
| S14 | 5 | 7/7 | 5/5 | 5/5 | 5/5 | 1/5 | 4/5 | 0 |
| S15 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 0/3 | 2/3 | 0 |
| S16 | 1 | 4/4 | 1/1 | 1/1 | 0/1 | 0/1 | 0/1 | 2 |
| S17 | 3 | 0/0 | 3/3 | 3/3 | 3/3 | 2/3 | 2/3 | 0 |
| S18 | 6 | 3/3 | 6/6 | 6/6 | 6/6 | 6/6 | 3/6 | 0 |
| S21 | 6 | 1/2 | 5/6 | 6/6 | 6/6 | 5/6 | 4/6 | 1 |
| S22 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S23 | 7 | 9/10 | 6/7 | 7/7 | 6/7 | 3/7 | 6/7 | 3 |

Désaccords (total 25) par strate : S0 (7), S8 (6), S23 (3), S11 (2), S16 (2), S4 (2), S21 (1), S7 (1), S9 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(CHRISTOPHER)2|en` (strate S7)

Commentaire E : D8 seul ; « early life of St. Christopher » : nom d'état et un seul participant (patient, 5.6), pas de D4. « St. » : un type, non distinctif…

Commentaire F : « early life » : « life » est un mot de rubrique (4.9, « vie »), d'où un `theme` (L1) et pas de D4 sur « of St. Christopher » ; le guide n'a…

| dimension | valeur E | valeur F |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `11I62(ISH-BOSHETH)5|en` (strate S11)

Commentaire E : D8, D10 (même exclusion que le parent : non distinctive), D1. « addition to life-story » : mots de rubrique, donc `theme` (4.9) ; le génériq…

Commentaire F : Gabarit (4.9) : « male persons from the Old Testament » reprend Ish-bosheth (un référent) ; « addition to life-story » est un mot de rubriqu…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I62(ISH-BOSHETH)5|fr` (strate S11)

Commentaire E : Deux D10 sur deux étendues distinctes (la marque est écrite deux fois : première occurrence liée à « Ishbaal », seconde aux « adjonctions »)…

Commentaire F : Deux marques « (hors du contexte biblique) » : la première répète le parent (non distinctive), la seconde, après « adjonctions », porte sur…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (D1) | c4 [variante_alternative] « légendaires/historiques » | c4 [enumeration] « légendaires/historiques » |

### `12F2123(SUOVETAURILIA)|en` (strate S23)

Commentaire E : D1 (coprésence : articles indéfinis), D2 (nom d'action et animaux), D9. Le nom entre guillemets est un nom (5.3) ; il est apposé à « offerin…

Commentaire F : Même structure que 11Q73213 : énumération (un des trois animaux) ou coprésence (les trois). Aucune source ne tranche : le rite unique « Taur…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (D1) | c1 [coordination_entites] « a boar, a ram and a bull » | c1 [enumeration+coordination_entites] « a boar, a ram and a bull » |
| representabilite (multiensemble seulement) | non_representable | non_representable\|non_representable |
| ambiguite | aucune | intrinseque |

### `31A2363|fr` (strate S0)

Commentaire E : Aucune source n'exclut la lecture conjonctive ni la lecture disjonctive : les sœurs ne reprennent pas « étendu », l'enfant (lettres doublées…

Commentaire F : La figure est héritée du parent « figure couchée » (5.11). D1 : deux états coordonnés d'une même figure, lus comme `epithetes_coordonnees` f…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (D1) | c1 [enumeration+epithetes_coordonnees] « couché sur un flanc, étendu » | c1 [epithetes_coordonnees] « couché sur un flanc, étendu » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `33C9|fr` (strate S8)

Commentaire E : Trois déclencheurs : D9 `categorie`, D1 (énumération : Frau Minne ou autres), D11 « autres ». Le « autres » est relatif à Frau Minne, non au…

Commentaire F : Plusieurs lacunes. « 'Frau Minne' et autres allégories » : 3.1 demande énumération et ellipse ; « autres » n'est pas lu comme D11 (il ne s'o…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (construction sans correspondante chez F ; D11) | c3 [residuel] « autres allégories » | absente |
| fonction (construction sans correspondante chez E ; D13) | absente | c3 [ellipse] « autres allégories » |
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `71I232|fr` (strate S0)

Commentaire E : Aucun déclencheur : « ordonne d'abattre Joab » est une parole rapportée (5.6) ; Joab n'est pas participant de « ordonner », son nom reste da…

Commentaire F : « ordonne d'abattre » ressemble au discours rapporté (5.6, « dit de prendre garde »), qui laisserait Joab hors de Φ ; le parent « Salomon et…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (construction sans correspondante chez E ; D2) | absente | c1 [relation_personnages] « Salomon ordonne d'abattre Joab » |

### `73F2148|en` (strate S0)

Commentaire E : Quatre déclencheurs : « ; » et « and » (deux D1 `autre` : séquence d'événements, aucune fonction de la liste ne convient), deux D2. « he » r…

Commentaire F : « he » reprend Herod (rattachement par l'accord et la proximité). D1 `autre` unique pour la suite des trois verbes. Le parent (Pierre perséc…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (construction sans correspondante chez F ; D1) | c2 [autre] « is smitten by an angel and dies » | absente |
| fonction (construction sans correspondante chez F ; D2) | c4 [relation_personnages] « he is smitten by an angel » | absente |

### `73F26121|fr` (strate S0)

Commentaire E : Aucune fonction de la liste ne décrit une coordination de deux verbes à sujet commun : `autre`. Le second D2 n'a qu'un participant nommé dan…

Commentaire F : D1 entre deux groupes verbaux : aucune des fonctions listées ne le décrit, d'où `autre`. Lu comme conjonction des deux événements ; l'altern…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (construction sans correspondante chez F ; D2) | c3 [relation_personnages] « guérit des malades » | absente |

### `73F2911|fr` (strate S9)

Commentaire E : « en mission » et « en Inde » ne sont pas pris pour des D5 : « en » y est locatif ou de but, non « comme » (3.9 : X est un individu et Y une…

Commentaire F : « en mission », « en Inde » : le « en » est ici une destination, non une apparence : pas de D5, bien que le guide liste « en » (point noté).…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (construction sans correspondante chez F ; D2) | c2 [relation_personnages] « Jésus-Christ apparaît à Thomas » | absente |

### `73G3261|fr` (strate S16)

Commentaire E : Aucune source ne tranche le sens des deux numéraux (l'aspect « ~ » n'exige pas Y comme figuré, mais le guide n'en tire pas de règle) : quatr…

Commentaire F : Deux numéraux pris comme noms d'un ensemble connu d'après le parent (le septuple) ; ils n'ont donc pas d'élément nombre. « troupe de cavalie…

| dimension | valeur E | valeur F |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| representabilite (multiensemble seulement) | non_representable\|non_representable\|non_representable\|non_representable | non_representable |
| ambiguite | intrinseque | aucune |

### `92L16|en` (strate S21)

Commentaire E : « Bacchus (Dionysus), Liber » : aucune des trois sources du 3.2 ne fait des synonymes, donc `enumeration` (même Φ : les désignations sont le…

Commentaire F : Les trois noms sont ceux d'un dieu : `synonymes` d'après le sens de 3.2 et les sœurs ; la règle de départage (autre langue, mots-clés, « or…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (D1) | c1 [enumeration] « Bacchus (Dionysus), Liber » | c1 [variante_alternative] « Bacchus (Dionysus), Liber » |

### `95B(HERO & LEANDER)3|fr` (strate S8)

Commentaire E : D8 et D1 (désignation d'épisode : le parent est une histoire). Le parent français (« Ino ») contredit l'anglais : je suis l'anglais, cohéren…

Commentaire F : Le libellé fr du parent (« Ino ») est inattendu ; j'ai suivi le libellé en (« story of Hero and Leander ») pour `designation_d_episode`. « e…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (construction sans correspondante chez E ; D2) | absente | c3 [relation_personnages] « Héro et Léandre - exploits majeurs » |

### `95B(HERO & LEANDER)79|en` (strate S8)

Commentaire E : D8, D1 (épisode : le parent est une histoire), D1 synonymes (règle 2 appliquée à la lettre ; « honoured by » est tronqué : rien n'est restit…

Commentaire F : « honoured by » est tronqué (aucun agent) : écrit comme événement « honour » dont les deux figures sont patients. Nom d'action « veneration…

| dimension | valeur E | valeur F |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « veneration, honoured by » | c3 [enumeration] « veneration, honoured by » |
| fonction (construction sans correspondante chez E ; D2) | absente | c4 [relation_personnages] « Hero and Leander - veneration, honoured by » |

### `98B(JASON)1|en` (strate S4)

Commentaire E : D8 et D1. « (story of) » n'est rien (4.9) ; le générique « person from classical history » reprend Jason : un référent. Il est marqué différ…

Commentaire F : Même lecture que 98B(TULLUS HOSTILIUS)1 pour les aspects (mot de rubrique « life », thème, L1 : doute noté). Le générique « person from clas…

| dimension | valeur E | valeur F |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `98B(TULLUS HOSTILIUS)1|en` (strate S4)

Commentaire E : D8 et D1, comme 98B(JASON)1. Ici toutes les sœurs portent le générique « person from classical history » : non distinctif. Le nom est dans l…

Commentaire F : Les trois termes de l'aspect : « life » est un mot de rubrique (4.9, « vie »), d'où un `theme` (L1) ; infancy et upbringing seraient des nom…

| dimension | valeur E | valeur F |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | E | F | formes différentes |
|---|---|---|---|---|
| 11D511\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(CHRISTOPHER)2\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(VINCENT DE PAUL)\|en | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11HH(JUSTA & RUFINA)84\|fr | S5 | schema_controle ; 2 lecture(s) ; 14+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 15+14 éléments/atomes | non |
| 11HH(LUCY)34\|en | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11I62(ISH-BOSHETH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11I62(ISH-BOSHETH)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11Q7441\|fr | S2 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 12A43492\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12A751\|en | S23 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 12F2123(SUOVETAURILIA)\|en | S23 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 2 lecture(s) ; 7+14 éléments/atomes | non |
| 12H13(VAMANA)11\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 23G2\|en | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25G21(FIG)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(AVOCADO)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G41(ORCHID)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25KK13\|en | S12 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 31A2363\|fr | S0 | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31A262321\|en | S15 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 33C9\|fr | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 41A3914\|fr | S1 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 42AA511\|en | S22 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 45B13\|en | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 45B621\|en | S17 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 46C57\|fr | S15 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 48CC7523\|fr | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 57AA61\|en | S22 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71E127\|en | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71I232\|fr | S0 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73F26121\|fr | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 73F2911\|fr | S9 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 73G325\|en | S14 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 18 éléments/atomes | non |
| 73G3261\|fr | S16 | schema_controle ; 4 lecture(s) ; 10+9+9+8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 83(OVID, Metamorphoses III:165-205)\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 83(OVID, Metamorphoses XIII:429-480)\|en | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 92L211\|fr | S3 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 92L71\|fr | S15 | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | non |
| 92N4\|en | S21 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 95B(HERO & LEANDER)3\|fr | S8 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 95B(HERO & LEANDER)79\|en | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 95B(HERO & LEANDER)7\|fr | S8 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 96B431\|fr | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 98B(JASON)1\|en | S4 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 98B(TULLUS HOSTILIUS)1\|en | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne E -> colonne F) |
|---|---|---|
| absente / relation_personnages | 6 | absente -> relation_personnages : 3; relation_personnages -> absente : 3 |
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| absente / autre | 1 | autre -> absente : 1 |
| absente / ellipse | 1 | absente -> ellipse : 1 |
| absente / residuel | 1 | residuel -> absente : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne E -> colonne F) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne E -> colonne F) |
|---|---|---|
| absente / relation_personnages | 6 | absente -> relation_personnages : 3; relation_personnages -> absente : 3 |
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| absente / autre | 1 | autre -> absente : 1 |
| absente / ellipse | 1 | absente -> ellipse : 1 |
| absente / residuel | 1 | residuel -> absente : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne E -> colonne F) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 56 | 57 | 100 |
| avec marque | 53 | 54 | 100 |

Unités concernées par la clé de notation : 6. Écart de clé dû au schéma (E-3) : 1 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 95B(HERO & LEANDER)3\|fr | HERO & LEANDER | non | oui | E : [[["HERO"], ["LEANDRE"]]] ; F : [[["HERO"], ["LEANDER", "LEANDRE"]]] | E : [["HERO"]] ; F : [["HERO", "LEANDER"]] |

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11HH(JUSTINA & CYPRIAN)81\|en | JUSTINA & CYPRIAN | oui | oui | E : [[["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]], [["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]]] ; F : [[["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]], [["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]]] | E : [["JUSTINA", "CYPRIAN"], ["JUSTINA", "CYPRIAN"]] ; F : [["JUSTINA", "CYPRIAN"], ["JUSTINA", "CYPRIAN"]] |
| 98B(AQUILIUS, M'.)4\|en | AQUILIUS, M'. | oui | oui | E : [[["MANIUS AQUILIUS"]]] ; F : [[["MANIUS AQUILIUS"]]] | E : [[]] ; F : [[]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11HH(JUSTA & RUFINA)84\|fr | JUSTA & RUFINA | non | non | E : [[["JUSTE"], ["RUFINE"], ["SEVILLE"]], [["JUSTE"], ["RUFINE"], ["SEVILLE"]]] ; F : [[["JUSTA", "JUSTE"], ["RUFINA", "RUFINE"], ["SEVILLE"]], [["JUSTA", "JUSTE"], ["RUFINA", "RUFINE"], ["SEVILLE"]]] | E : [[], []] ; F : [["JUSTA", "RUFINA"], ["JUSTA", "RUFINA"]] |
| 95B(HERO & LEANDER)79\|en | HERO & LEANDER | non | non | E : [[["HERO"], ["LEANDER"]]] ; F : [[["HERO"], ["LEANDER"]]] | E : [["HERO", "LEANDER"]] ; F : [["HERO", "LEANDER"]] |
| 95B(HERO & LEANDER)7\|fr | HERO & LEANDER | non | non | E : [[["HERO"], ["LEANDRE"]]] ; F : [[["HERO"], ["LEANDER", "LEANDRE"]]] | E : [["HERO"]] ; F : [["HERO", "LEANDER"]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. E / F | appariées | non app. E / F | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 4 | 2 / 2 | 2 | 0 / 0 | 0,333 | [0,000 ; 0,400] | 0,000 | [0,000 ; 0,000] | 0,000 | 0,000 | 1 / 4 | 1 / 4 |
| strate | 96 | 150 / 149 | 145 | 5 / 4 | 0,901 | [0,845 ; 0,949] | 0,885 | [0,820 ; 0,942] | 0,911 | 0,739 | 55 / 96 | 56 / 96 |

Accord brut de la fonction, avec D8 : F11 : 50,0 % ; strate : 90,9 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. E / F | appariées | non app. E / F | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 48 | 79 / 78 | 77 | 2 / 1 | 0,903 | [0,816 ; 0,973] | 0,885 | [0,782 ; 0,968] | 0,843 | 0,657 | 26 / 48 | 26 / 48 |
| fr | 52 | 73 / 73 | 70 | 3 / 3 | 0,886 | [0,806 ; 0,957] | 0,870 | [0,779 ; 0,950] | 0,936 | 0,649 | 30 / 52 | 31 / 52 |

Accord brut de la fonction, avec D8 : en : 91,2 % ; fr : 89,5 %.

