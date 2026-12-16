# Accord entre annotateurs, lots 01 et 02 réunis, banc de compilation, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule : aucune adjudication, aucune fiche modifiée. Annotateur 1 = E (lot_01) ou G (lot_02) ; annotateur 2 = F (lot_01) ou H (lot_02) ; 200 unités (unite.id), les deux annotateurs d'un lot ayant les mêmes unités. Les κ sont calculés sur la réunion des constructions des deux lots, non comme une moyenne. La liste des désaccords, par unité, est dans les rapports de `lot_01` et `lot_02` (E, F ; G, H). Script : `scripts/accord_lots_v21.py`, graine 1412, 2000 tirages bootstrap sur les unités. Aucune exclusion par défaut.

**Chiffres.** κ de la fonction, avec D8 : 0,901 [0,862 ; 0,939] ; sans D8 : 0,889 [0,845 ; 0,931] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 286 | 90,9 % | 0,901 | [0,862 ; 0,939] | oui | oui |
| sans D8 | 247 | 89,9 % | 0,889 | [0,845 ; 0,931] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | E+G | F+H |
|---|---|---|
| constructions | 280 | 274 |
| appariées | 268 | 268 |
| non appariées | 12 | 6 |

Parmi les 268 appariées, 250 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 286 | 90,9 % | 0,901 | [0,862 ; 0,939] |
| avec D8 | recouvrement non vide | 286 | 91,6 % | 0,908 | [0,870 ; 0,944] |
| sans D8 | ensembles égaux | 247 | 89,9 % | 0,889 | [0,845 ; 0,931] |
| sans D8 | recouvrement non vide | 247 | 90,7 % | 0,898 | [0,854 ; 0,937] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées E+G | non appariées F+H | accords de fonction |
|---|---|---|---|---|---|
| D1 | 94 | 92 | 2 | 0 | 84 |
| D2 | 36 | 28 | 5 | 3 | 28 |
| D3 | 6 | 6 | 0 | 0 | 6 |
| D4 | 23 | 21 | 2 | 0 | 21 |
| D5 | 9 | 9 | 0 | 0 | 9 |
| D6 | 13 | 13 | 0 | 0 | 13 |
| D7 | 8 | 8 | 0 | 0 | 8 |
| D8 | 39 | 38 | 0 | 1 | 38 |
| D9 | 35 | 34 | 0 | 1 | 34 |
| D10 | 5 | 5 | 0 | 0 | 5 |
| D11 | 3 | 2 | 1 | 0 | 2 |
| D12 | 9 | 9 | 0 | 0 | 9 |
| D13 | 6 | 3 | 2 | 1 | 3 |

Matrice de confusion de la fonction, avec D8 (lignes E+G, colonnes F+H) ; `+` joint les fonctions d'un `choix` :

| E+G \ F+H | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  | 1 | 1 |  |  |  |  |  |  |  |  |  | 3 |  |  | 1 |  |
| 2 autre | 1 | 5 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  | 1 | 21 | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites+enumeration |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 34 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse | 2 |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration |  |  |  |  |  |  | 29 |  |  |  |  |  |  |  |  |  |  |  |  | 1 |
| 8 enumeration+epithetes_coordonnees |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |
| 9 epithetes_coordonnees | 1 |  |  |  |  |  |  |  | 16 |  |  |  |  |  |  |  |  |  |  |  |
| 10 exclusion |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |  |  |  |  |  |
| 11 genre |  |  |  |  |  |  |  |  |  |  | 8 |  |  |  |  |  |  |  |  |  |
| 12 numeral |  |  |  |  |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |  |  |
| 13 possession_parente | 2 |  |  |  |  |  |  |  |  |  |  |  | 21 |  |  |  |  |  |  |  |
| 14 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  |  | 13 |  |  |  |  |  |  |
| 15 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 6 |  |  |  |  |  |
| 16 relation_personnages | 5 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 28 |  |  |  |  |
| 17 residuel | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |
| 18 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 9 |  |  |
| 19 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 38 |  |
| 20 variante_alternative |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |  |  |  |  |  | 13 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. E+G | non app. F+H | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 268 | 12 | 6 | 0,901 | 0,889 |
| sans_mots_vides | 268 | 12 | 6 | 0,901 | 0,889 |
| seuil_jaccard_0.5 | 266 | 14 | 8 | 0,887 | 0,873 |
| etendue_seule_(alignement_v1) | 270 | 10 | 4 | 0,896 | 0,884 |

Précisions (paires de même fonction dont un côté porte une précision) : 155 paires, accord brut 98,1 %, κ 0,978.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 200 | 97,5 % | 0,924 | [0,850 ; 0,983] |
| multiensemble des classes égal | 200 | 95,0 % | 0,872 | [0,789 ; 0,939] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 34 | 2 |  |
| representable_equivalente | 3 | 157 |  |
| representable_seulement_plus_forte |  |  | 4 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,693 ; accord brut = 97,5 % (200 unités). Matrice (lignes E+G, colonnes F+H) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 189 | 1 |
| intrinseque | 4 | 6 |

Unités en désaccord : `12F2123(SUOVETAURILIA)|en` (E+G aucune, 1 lect. ; F+H intrinseque, 2 lect.); `31A2363|fr` (E+G intrinseque, 2 lect. ; F+H aucune, 1 lect.); `71C3183|fr` (E+G intrinseque, 2 lect. ; F+H aucune, 1 lect.); `71E222|fr` (E+G intrinseque, 2 lect. ; F+H aucune, 1 lect.); `73G3261|fr` (E+G intrinseque, 4 lect. ; F+H aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 121 / 200 | 60,5 % | 0 | 60,5 % |
| avec marque difference/non_distinctif | 110 / 200 | 55,0 % | 0 | 55,0 % |
| nom : ensemble trié de toutes les clés | 121 / 200 | 60,5 % | 0 | 60,5 % |
| témoin : sans conversion E7 (normalisation v1) | 95 / 200 | 47,5 % |  | n.d. |

## 5. Confiance (lignes E+G, colonnes F+H)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 58 | 18 |  |
| moyenne | 9 | 90 | 5 |
| basse |  | 11 | 9 |

Accord brut 78,5 % ; κ 0,614 ; E+G plus confiant : 23 ; F+H plus confiant : 20.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 15 | 16/21 | 11/15 | 15/15 | 13/15 | 7/15 | 12/15 | 9 |
| S1 | 14 | 19/21 | 13/14 | 13/14 | 14/14 | 11/14 | 9/14 | 3 |
| S2 | 11 | 19/21 | 9/11 | 11/11 | 11/11 | 6/11 | 7/11 | 2 |
| S3 | 11 | 20/22 | 10/11 | 11/11 | 11/11 | 7/11 | 10/11 | 2 |
| S4 | 9 | 16/16 | 9/9 | 7/9 | 9/9 | 5/9 | 7/9 | 2 |
| S5 | 7 | 17/18 | 6/7 | 7/7 | 6/7 | 2/7 | 7/7 | 3 |
| S6 | 8 | 12/12 | 8/8 | 8/8 | 8/8 | 7/8 | 7/8 | 0 |
| S7 | 13 | 11/13 | 11/13 | 12/13 | 13/13 | 8/13 | 8/13 | 3 |
| S8 | 7 | 20/25 | 4/7 | 6/7 | 7/7 | 3/7 | 5/7 | 6 |
| S9 | 6 | 9/10 | 5/6 | 6/6 | 6/6 | 2/6 | 6/6 | 1 |
| S10 | 9 | 13/14 | 8/9 | 9/9 | 9/9 | 7/9 | 7/9 | 1 |
| S11 | 3 | 8/11 | 0/3 | 3/3 | 3/3 | 0/3 | 3/3 | 3 |
| S12 | 9 | 14/14 | 9/9 | 9/9 | 9/9 | 8/9 | 7/9 | 0 |
| S13 | 5 | 6/6 | 5/5 | 5/5 | 5/5 | 5/5 | 4/5 | 0 |
| S14 | 15 | 20/20 | 15/15 | 15/15 | 15/15 | 3/15 | 13/15 | 0 |
| S15 | 4 | 4/4 | 4/4 | 4/4 | 4/4 | 1/4 | 3/4 | 0 |
| S16 | 3 | 7/7 | 3/3 | 3/3 | 2/3 | 1/3 | 1/3 | 2 |
| S17 | 10 | 1/1 | 10/10 | 10/10 | 10/10 | 9/10 | 9/10 | 0 |
| S18 | 13 | 5/5 | 13/13 | 13/13 | 13/13 | 12/13 | 9/13 | 0 |
| S19 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S21 | 13 | 5/6 | 12/13 | 13/13 | 13/13 | 12/13 | 10/13 | 1 |
| S22 | 3 | 2/2 | 3/3 | 3/3 | 3/3 | 1/3 | 3/3 | 0 |
| S23 | 10 | 14/15 | 9/10 | 10/10 | 9/10 | 3/10 | 9/10 | 3 |

Désaccords (total 41) par strate : S0 (9), S8 (6), S1 (3), S11 (3), S23 (3), S5 (3), S7 (3), S16 (2), S2 (2), S3 (2), S4 (2), S10 (1), S21 (1), S9 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(CHRISTOPHER)2|en` (strate S7)

Commentaire E+G : D8 seul ; « early life of St. Christopher » : nom d'état et un seul participant (patient, 5.6), pas de D4. « St. » : un type, non distinctif…

Commentaire F+H : « early life » : « life » est un mot de rubrique (4.9, « vie »), d'où un `theme` (L1) et pas de D4 sur « of St. Christopher » ; le guide n'a…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `11H(GERVASE & PROTASE)36|en` (strate S3)

Commentaire E+G : Clé de notation « GERVASE & PROTASE » : le « & » est refusé par le schéma ; deux référents, clés GERVASE et PROTASE. Le générique « male sai…

Commentaire F+H : D8 et D1 (« & », coprésence). Doutes : la clé de la notation « GERVASE & PROTASE » (avec « & ») est refusée par le schéma : deux référents,…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D2) | c3 [relation_personnages] « devotion of St. Gervase & Protase » | absente |
| fonction (construction sans correspondante chez F+H ; D2) | c4 [relation_personnages] « penitence of male saint » | absente |

### `11H(JOSEPH)|en` (strate S2)

Commentaire E+G : Trois termes coordonnés par des virgules, dont le nom propre au milieu : D1 en épithètes (3.12), avec deux D4 (noms de parenté + figure). Le…

Commentaire F+H : Deux D4 (noms de parenté + figure). Pas de D1 : les virgules séparent des appositions autour du nom, non des termes coordonnés (2.1). Le pos…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D1) | c1 [epithetes_coordonnees] « the foster-father of Christ, Joseph of Nazareth, husband of… » | absente |

### `11H(SIMEON)4|fr` (strate S1)

Commentaire E+G : D9 (aspect), D1 (énumération) et D13 (tête seule : « activités » sans son adjectif). « ~ saint » : le générique X (4.9), donc le saint est l…

Commentaire F+H : D8, D9 (« ~ » : theme, sujets = terme de gauche, règle 4.3 appliquée mécaniquement), D1 (énumération). « saint » reprend X (4.9) : type de p…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D13) | c3 [ellipse] « activités » | absente |
| fonction (construction sans correspondante chez E+G ; D8) [D8] | absente | c1 [subdivision] « Siméon Christophore (le Juste, le Vieillard); attribut possi… » |

### `11HH(CECILIA)0|fr` (strate S1)

Commentaire E+G : D8 et D1 (épithètes). « groupe de saintes » : le guide ne dit pas si « groupe » est un mot de rubrique ; je l'écris en theme (L1), « saintes…

Commentaire F+H : D8 et D1 d'épithètes (3.12). « groupe de saintes » : le générique reprend X (4.9), donc un seul référent pour la sainte ; le groupe est un s…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `11I62(ISH-BOSHETH)5|en` (strate S11)

Commentaire E+G : D8, D10 (même exclusion que le parent : non distinctive), D1. « addition to life-story » : mots de rubrique, donc `theme` (4.9) ; le génériq…

Commentaire F+H : Gabarit (4.9) : « male persons from the Old Testament » reprend Ish-bosheth (un référent) ; « addition to life-story » est un mot de rubriqu…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I62(ISH-BOSHETH)5|fr` (strate S11)

Commentaire E+G : Deux D10 sur deux étendues distinctes (la marque est écrite deux fois : première occurrence liée à « Ishbaal », seconde aux « adjonctions »)…

Commentaire F+H : Deux marques « (hors du contexte biblique) » : la première répète le parent (non distinctive), la seconde, après « adjonctions », porte sur…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c4 [variante_alternative] « légendaires/historiques » | c4 [enumeration] « légendaires/historiques » |

### `11I62(JESUS SIRACH)5|fr` (strate S11)

Commentaire E+G : D8, deux D10 (la parenthèse, répétée), D1 (« / » : alternative). « adjonctions … à la vie de personnages … » : mots de rubrique (4.9), theme…

Commentaire F+H : Deux D10 (mêmes mots, étendues distinguées par le groupe nominal modifié), D8, D1 (« / » énumératif). « adjonctions … à la vie » : mots de r…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « légendaires/historiques » | c3 [enumeration] « légendaires/historiques » |

### `11Q611|en` (strate S2)

Commentaire E+G : Deux D1 : la virgule (énumération par le départage de 3.2 : aucune source ne montre des synonymes) et « or » (alternative explicite). Ellips…

Commentaire F+H : Deux D1 imbriqués : la virgule (terme, définition), le « or ». Union à trois types, « votive » étant distribué sur l'objet (le français le m…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D13) | c3 [ellipse] « object » | absente |

### `12F2123(SUOVETAURILIA)|en` (strate S23)

Commentaire E+G : D1 (coprésence : articles indéfinis), D2 (nom d'action et animaux), D9. Le nom entre guillemets est un nom (5.3) ; il est apposé à « offerin…

Commentaire F+H : Même structure que 11Q73213 : énumération (un des trois animaux) ou coprésence (les trois). Aucune source ne tranche : le rite unique « Taur…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c1 [coordination_entites] « a boar, a ram and a bull » | c1 [enumeration+coordination_entites] « a boar, a ram and a bull » |
| representabilite (multiensemble seulement) | non_representable | non_representable\|non_representable |
| ambiguite | aucune | intrinseque |

### `31A2363|fr` (strate S0)

Commentaire E+G : Aucune source n'exclut la lecture conjonctive ni la lecture disjonctive : les sœurs ne reprennent pas « étendu », l'enfant (lettres doublées…

Commentaire F+H : La figure est héritée du parent « figure couchée » (5.11). D1 : deux états coordonnés d'une même figure, lus comme `epithetes_coordonnees` f…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c1 [enumeration+epithetes_coordonnees] « couché sur un flanc, étendu » | c1 [epithetes_coordonnees] « couché sur un flanc, étendu » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `33C9|fr` (strate S8)

Commentaire E+G : Trois déclencheurs : D9 `categorie`, D1 (énumération : Frau Minne ou autres), D11 « autres ». Le « autres » est relatif à Frau Minne, non au…

Commentaire F+H : Plusieurs lacunes. « 'Frau Minne' et autres allégories » : 3.1 demande énumération et ellipse ; « autres » n'est pas lu comme D11 (il ne s'o…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D11) | c3 [residuel] « autres allégories » | absente |
| fonction (construction sans correspondante chez E+G ; D13) | absente | c3 [ellipse] « autres allégories » |
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `71C3146|fr` (strate S3)

Commentaire E+G : D1 (deux figures nommées, le parent est un épisode : designation_d_episode, même Φ que copresence) et D2 (nom d'action, deux participants).…

Commentaire F+H : D2 (nom d'action, deux figures) et D1 en coprésence. Réciprocité du mariage notée en élément autre (L5), comme « X and Y embracing » : c'est…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| precision (coordination_entites) | coordination_entites=designation_d_episode | coordination_entites=copresence |

### `71C3183|fr` (strate S5)

Commentaire E+G : Beaucoup de déclencheurs : D1 (deux), D2 (deux), D4 (quatre). Seule la portée de « pendant que » fait deux lectures : aucune source ne dit s…

Commentaire F+H : Huit déclencheurs. Doutes : le point-virgule entre propositions comme D1 (fonction « autre ») ; « pendant que » écrit en relation entre évén…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c2 [coordination_entites] « Jacob et ses femmes préparent le départ; Rachel vole les ido… » | c6 [autre] « Jacob et ses femmes préparent le départ; Rachel vole les ido… » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71E222|fr` (strate S0)

Commentaire E+G : Aucun déclencheur : une seule figure (Dieu), le feu et les offrandes sont des choses : pas de D2. Le rattachement de « sur l'autel » (aux of…

Commentaire F+H : Aucun déclencheur : une seule figure (Dieu) ; le feu et les offrandes sont des choses. Doute de rattachement : « sur l'autel » peut se rappo…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71G|en` (strate S7)

Commentaire E+G : « of » + figure après « story » : D4 par la lettre du guide, Φ à la possession. Mais « story » est un mot de rubrique (4.9) et une lecture t…

Commentaire F+H : Doute de gabarit : « story of » n'est pas entre parenthèses ici, mais joue le rôle du préfixe « (story of) » (4.9), commun à « story of Davi…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D4) | c1 [possession_parente] « story of Saul » | absente |

### `71I232|fr` (strate S0)

Commentaire E+G : Aucun déclencheur : « ordonne d'abattre Joab » est une parole rapportée (5.6) ; Joab n'est pas participant de « ordonner », son nom reste da…

Commentaire F+H : « ordonne d'abattre » ressemble au discours rapporté (5.6, « dit de prendre garde »), qui laisserait Joab hors de Φ ; le parent « Salomon et…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez E+G ; D2) | absente | c1 [relation_personnages] « Salomon ordonne d'abattre Joab » |

### `71Q|fr` (strate S7)

Commentaire E+G : Même doute que pour 71G : « histoire d'Esther » déclenche D4 par la lettre du guide (« de » + figure, tête non action), Φ à la possession ;…

Commentaire F+H : Même doute que pour 71G : « histoire d' » est sans parenthèses ici mais joue le rôle du préfixe « (histoire de) » (4.9) ; je n'ai relevé ni…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D4) | c1 [possession_parente] « histoire d'Esther » | absente |

### `73C7423|fr` (strate S10)

Commentaire E+G : Discours rapporté : l'événement de parole, son agent, le contenu en concept de rôle theme ; ni son événement ni ses participants (5.6). Les…

Commentaire F+H : D9 : le « : » de discours rapporté ne tient dans aucune des trois valeurs ; j'ai pris contexte_restrictif (le contexte « partage d'héritage…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez E+G ; D9) | absente | c1 [deux_points_aspects] « Jésus-Christ, à propos d'un partage d'héritage, dit : '... g… » |

### `73F2148|en` (strate S0)

Commentaire E+G : Quatre déclencheurs : « ; » et « and » (deux D1 `autre` : séquence d'événements, aucune fonction de la liste ne convient), deux D2. « he » r…

Commentaire F+H : « he » reprend Herod (rattachement par l'accord et la proximité). D1 `autre` unique pour la suite des trois verbes. Le parent (Pierre perséc…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D1) | c2 [autre] « is smitten by an angel and dies » | absente |
| fonction (construction sans correspondante chez F+H ; D2) | c4 [relation_personnages] « he is smitten by an angel » | absente |

### `73F26121|fr` (strate S0)

Commentaire E+G : Aucune fonction de la liste ne décrit une coordination de deux verbes à sujet commun : `autre`. Le second D2 n'a qu'un participant nommé dan…

Commentaire F+H : D1 entre deux groupes verbaux : aucune des fonctions listées ne le décrit, d'où `autre`. Lu comme conjonction des deux événements ; l'altern…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D2) | c3 [relation_personnages] « guérit des malades » | absente |

### `73F2911|fr` (strate S9)

Commentaire E+G : « en mission » et « en Inde » ne sont pas pris pour des D5 : « en » y est locatif ou de but, non « comme » (3.9 : X est un individu et Y une…

Commentaire F+H : « en mission », « en Inde » : le « en » est ici une destination, non une apparence : pas de D5, bien que le guide liste « en » (point noté).…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez F+H ; D2) | c2 [relation_personnages] « Jésus-Christ apparaît à Thomas » | absente |

### `73G3261|fr` (strate S16)

Commentaire E+G : Aucune source ne tranche le sens des deux numéraux (l'aspect « ~ » n'exige pas Y comme figuré, mais le guide n'en tire pas de règle) : quatr…

Commentaire F+H : Deux numéraux pris comme noms d'un ensemble connu d'après le parent (le septuple) ; ils n'ont donc pas d'élément nombre. « troupe de cavalie…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| representabilite (multiensemble seulement) | non_representable\|non_representable\|non_representable\|non_representable | non_representable |
| ambiguite | intrinseque | aucune |

### `92L16|en` (strate S21)

Commentaire E+G : « Bacchus (Dionysus), Liber » : aucune des trois sources du 3.2 ne fait des synonymes, donc `enumeration` (même Φ : les désignations sont le…

Commentaire F+H : Les trois noms sont ceux d'un dieu : `synonymes` d'après le sens de 3.2 et les sœurs ; la règle de départage (autre langue, mots-clés, « or…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c1 [enumeration] « Bacchus (Dionysus), Liber » | c1 [variante_alternative] « Bacchus (Dionysus), Liber » |

### `95B(HERO & LEANDER)3|fr` (strate S8)

Commentaire E+G : D8 et D1 (désignation d'épisode : le parent est une histoire). Le parent français (« Ino ») contredit l'anglais : je suis l'anglais, cohéren…

Commentaire F+H : Le libellé fr du parent (« Ino ») est inattendu ; j'ai suivi le libellé en (« story of Hero and Leander ») pour `designation_d_episode`. « e…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (construction sans correspondante chez E+G ; D2) | absente | c3 [relation_personnages] « Héro et Léandre - exploits majeurs » |

### `95B(HERO & LEANDER)79|en` (strate S8)

Commentaire E+G : D8, D1 (épisode : le parent est une histoire), D1 synonymes (règle 2 appliquée à la lettre ; « honoured by » est tronqué : rien n'est restit…

Commentaire F+H : « honoured by » est tronqué (aucun agent) : écrit comme événement « honour » dont les deux figures sont patients. Nom d'action « veneration…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « veneration, honoured by » | c3 [enumeration] « veneration, honoured by » |
| fonction (construction sans correspondante chez E+G ; D2) | absente | c4 [relation_personnages] « Hero and Leander - veneration, honoured by » |

### `98B(JASON)1|en` (strate S4)

Commentaire E+G : D8 et D1. « (story of) » n'est rien (4.9) ; le générique « person from classical history » reprend Jason : un référent. Il est marqué différ…

Commentaire F+H : Même lecture que 98B(TULLUS HOSTILIUS)1 pour les aspects (mot de rubrique « life », thème, L1 : doute noté). Le générique « person from clas…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `98B(TULLUS HOSTILIUS)1|en` (strate S4)

Commentaire E+G : D8 et D1, comme 98B(JASON)1. Ici toutes les sœurs portent le générique « person from classical history » : non distinctif. Le nom est dans l…

Commentaire F+H : Les trois termes de l'aspect : « life » est un mot de rubrique (4.9, « vie »), d'où un `theme` (L1) ; infancy et upbringing seraient des nom…

| dimension | valeur E+G | valeur F+H |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | E+G | F+H | formes différentes |
|---|---|---|---|---|
| 11D511\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(ALOYSIUS GONZAGA)33\|fr | S19 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(BONIFACE)\|en | S5 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(BONIFACE)\|fr | S5 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(CHRISTOPHER)2\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(FIDELIS)\|fr | S7 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(JOSEPH)\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11H(LAMBERT)\|fr | S4 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(SIMEON)4\|fr | S1 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(VINCENT DE PAUL)\|en | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(WILLIBRORD)\|fr | S7 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11HH(CECILIA)0\|fr | S1 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11HH(JUSTA & RUFINA)84\|fr | S5 | schema_controle ; 2 lecture(s) ; 14+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 15+14 éléments/atomes | non |
| 11HH(LUCY)34\|en | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11I62(ISH-BOSHETH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11I62(ISH-BOSHETH)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11I62(JESUS SIRACH)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11Q7441\|fr | S2 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 12A43492\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12A751\|en | S23 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 12F2123(SUOVETAURILIA)\|en | S23 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 2 lecture(s) ; 7+14 éléments/atomes | non |
| 12H13(VAMANA)11\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 23G2\|en | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25F29(KANGAROO)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 25F711(BUTTERFLY)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F72(SQUID)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25FF24(WINGED HORSE)\|en | S14 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25G21(FIG)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G21(GOURD)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G21(ORANGE)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(AVOCADO)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G31(BUCKTHORN)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G41(ORCHID)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25KK13\|en | S12 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 31A22232\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31A2363\|fr | S0 | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31A262321\|en | S15 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 33C9\|fr | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 41A3914\|fr | S1 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 42A23\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 42AA511\|en | S22 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 43C716\|en | S5 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 45B13\|en | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 45B621\|en | S17 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 46C57\|fr | S15 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 47I15(SCYTHE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 48C3535\|en | S23 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48CC7523\|fr | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 57AA61\|en | S22 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71C3146\|fr | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71C3183\|fr | S5 | schema_controle ; 2 lecture(s) ; 26+27 éléments/atomes | schema_controle ; 1 lecture(s) ; 27 éléments/atomes | non |
| 71E1134\|en | S6 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71E127\|en | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71E222\|fr | S0 | schema_controle ; 2 lecture(s) ; 11+11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71F21882\|en | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71F271\|en | S4 | schema_controle ; 2 lecture(s) ; 18+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 16+13 éléments/atomes | non |
| 71G\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71I232\|fr | S0 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71Q\|fr | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71W64(Job 41)\|fr | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71Z18\|en | S10 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 73D82(REED)\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73F25214\|en | S16 | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | non |
| 73F26121\|fr | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 73F2911\|fr | S9 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 73G325\|en | S14 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 18 éléments/atomes | non |
| 73G3261\|fr | S16 | schema_controle ; 4 lecture(s) ; 10+9+9+8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 83(OVID, Metamorphoses III:165-205)\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 83(OVID, Metamorphoses III:253-272)\|en | S0 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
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

| fonctions confondues | n | détail (ligne E+G -> colonne F+H) |
|---|---|---|
| absente / relation_personnages | 8 | absente -> relation_personnages : 3; relation_personnages -> absente : 5 |
| enumeration / variante_alternative | 5 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 4 |
| absente / ellipse | 3 | absente -> ellipse : 1; ellipse -> absente : 2 |
| absente / possession_parente | 2 | possession_parente -> absente : 2 |
| absente / autre | 1 | autre -> absente : 1 |
| absente / deux_points_aspects | 1 | absente -> deux_points_aspects : 1 |
| absente / epithetes_coordonnees | 1 | epithetes_coordonnees -> absente : 1 |
| absente / residuel | 1 | residuel -> absente : 1 |
| absente / subdivision | 1 | absente -> subdivision : 1 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne E+G -> colonne F+H) |
|---|---|---|
| enumeration / variante_alternative | 5 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 4 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne E+G -> colonne F+H) |
|---|---|---|
| absente / relation_personnages | 8 | absente -> relation_personnages : 3; relation_personnages -> absente : 5 |
| enumeration / variante_alternative | 5 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 4 |
| absente / ellipse | 3 | absente -> ellipse : 1; ellipse -> absente : 2 |
| absente / possession_parente | 2 | possession_parente -> absente : 2 |
| absente / autre | 1 | autre -> absente : 1 |
| absente / deux_points_aspects | 1 | absente -> deux_points_aspects : 1 |
| absente / epithetes_coordonnees | 1 | epithetes_coordonnees -> absente : 1 |
| absente / residuel | 1 | residuel -> absente : 1 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne E+G -> colonne F+H) |
|---|---|---|
| enumeration / variante_alternative | 5 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 4 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| coordination_entites / coordination_entites+enumeration | 1 | coordination_entites -> coordination_entites+enumeration : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 121 | 122 | 200 |
| avec marque | 110 | 111 | 200 |

Unités concernées par la clé de notation : 8. Écart de clé dû au schéma (E-3) : 1 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 95B(HERO & LEANDER)3\|fr | HERO & LEANDER | non | oui | E+G : [[["HERO"], ["LEANDRE"]]] ; F+H : [[["HERO"], ["LEANDER", "LEANDRE"]]] | E+G : [["HERO"]] ; F+H : [["HERO", "LEANDER"]] |

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11H(GERVASE & PROTASE)36\|en | GERVASE & PROTASE | oui | oui | E+G : [[["GERVASE"], ["PROTASE"]]] ; F+H : [[["GERVASE"], ["PROTASE"]]] | E+G : [["GERVASE", "PROTASE"]] ; F+H : [["GERVASE", "PROTASE"]] |
| 11HH(JUSTINA & CYPRIAN)81\|en | JUSTINA & CYPRIAN | oui | oui | E+G : [[["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]], [["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]]] ; F+H : [[["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]], [["JUSTINA"], ["CYPRIAN", "CYPRIANUS"], ["NICOMEDIA", "ANTIOCH"]]] | E+G : [["JUSTINA", "CYPRIAN"], ["JUSTINA", "CYPRIAN"]] ; F+H : [["JUSTINA", "CYPRIAN"], ["JUSTINA", "CYPRIAN"]] |
| 98B(AQUILIUS, M'.)1\|en | AQUILIUS, M'. | oui | oui | E+G : [[["AQUILIUS M'.", "MANIUS AQUILIUS"]]] ; F+H : [[["AQUILIUS M'.", "MANIUS AQUILIUS"]]] | E+G : [["AQUILIUS M'."]] ; F+H : [["AQUILIUS M'."]] |
| 98B(AQUILIUS, M'.)4\|en | AQUILIUS, M'. | oui | oui | E+G : [[["MANIUS AQUILIUS"]]] ; F+H : [[["MANIUS AQUILIUS"]]] | E+G : [[]] ; F+H : [[]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11HH(JUSTA & RUFINA)84\|fr | JUSTA & RUFINA | non | non | E+G : [[["JUSTE"], ["RUFINE"], ["SEVILLE"]], [["JUSTE"], ["RUFINE"], ["SEVILLE"]]] ; F+H : [[["JUSTA", "JUSTE"], ["RUFINA", "RUFINE"], ["SEVILLE"]], [["JUSTA", "JUSTE"], ["RUFINA", "RUFINE"], ["SEVILLE"]]] | E+G : [[], []] ; F+H : [["JUSTA", "RUFINA"], ["JUSTA", "RUFINA"]] |
| 95B(HERO & LEANDER)79\|en | HERO & LEANDER | non | non | E+G : [[["HERO"], ["LEANDER"]]] ; F+H : [[["HERO"], ["LEANDER"]]] | E+G : [["HERO", "LEANDER"]] ; F+H : [["HERO", "LEANDER"]] |
| 95B(HERO & LEANDER)7\|fr | HERO & LEANDER | non | non | E+G : [[["HERO"], ["LEANDRE"]]] ; F+H : [[["HERO"], ["LEANDER", "LEANDRE"]]] | E+G : [["HERO"]] ; F+H : [["HERO", "LEANDER"]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. E+G / F+H | appariées | non app. E+G / F+H | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 9 | 8 / 7 | 7 | 1 / 0 | 0,714 | [0,391 ; 1,000] | 0,667 | [0,308 ; 1,000] | 0,625 | 0,000 | 4 / 9 | 4 / 9 |
| strate | 191 | 272 / 267 | 261 | 11 / 6 | 0,906 | [0,865 ; 0,943] | 0,895 | [0,851 ; 0,936] | 0,937 | 0,739 | 117 / 191 | 118 / 191 |

Accord brut de la fonction, avec D8 : F11 : 75,0 % ; strate : 91,4 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. E+G / F+H | appariées | non app. E+G / F+H | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 98 | 144 / 138 | 137 | 7 / 1 | 0,909 | [0,851 ; 0,962] | 0,894 | [0,824 ; 0,955] | 0,914 | 0,852 | 56 / 98 | 56 / 98 |
| fr | 102 | 136 / 136 | 131 | 5 / 5 | 0,892 | [0,836 ; 0,944] | 0,883 | [0,825 ; 0,938] | 0,936 | 0,583 | 65 / 102 | 66 / 102 |

Accord brut de la fonction, avec D8 : en : 91,7 % ; fr : 90,1 %.

