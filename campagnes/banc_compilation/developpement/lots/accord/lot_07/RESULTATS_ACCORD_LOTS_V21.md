# Accord entre annotateurs R et T, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,921 [0,874 ; 0,964] ; sans D8 : 0,908 [0,854 ; 0,957] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 139 | 92,8 % | 0,921 | [0,874 ; 0,964] | oui | oui |
| sans D8 | 119 | 91,6 % | 0,908 | [0,854 ; 0,957] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | R | T |
|---|---|---|
| constructions | 136 | 133 |
| appariées | 130 | 130 |
| non appariées | 6 | 3 |

Parmi les 130 appariées, 118 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 139 | 92,8 % | 0,921 | [0,874 ; 0,964] |
| avec D8 | recouvrement non vide | 139 | 92,8 % | 0,921 | [0,874 ; 0,964] |
| sans D8 | ensembles égaux | 119 | 91,6 % | 0,908 | [0,854 ; 0,957] |
| sans D8 | recouvrement non vide | 119 | 91,6 % | 0,908 | [0,854 ; 0,957] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées R | non appariées T | accords de fonction |
|---|---|---|---|---|---|
| D1 | 43 | 42 | 1 | 0 | 41 |
| D2 | 19 | 15 | 3 | 1 | 15 |
| D3 | 7 | 4 | 2 | 1 | 4 |
| D4 | 10 | 9 | 0 | 1 | 9 |
| D5 | 4 | 4 | 0 | 0 | 4 |
| D6 | 8 | 8 | 0 | 0 | 8 |
| D7 | 1 | 1 | 0 | 0 | 1 |
| D8 | 20 | 20 | 0 | 0 | 20 |
| D9 | 15 | 15 | 0 | 0 | 15 |
| D10 | 4 | 4 | 0 | 0 | 4 |
| D11 | 4 | 4 | 0 | 0 | 4 |
| D12 | 3 | 3 | 0 | 0 | 3 |
| D13 | 1 | 1 | 0 | 0 | 1 |

Matrice de confusion de la fonction, avec D8 (lignes R, colonnes T) ; `+` joint les fonctions d'un `choix` :

| R \ T | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  |  |  |  |  |  |  | 1 |  | 1 | 1 |  |  |  |  |
| 2 autre | 1 | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 composition_scene |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites |  |  | 1 | 5 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration |  |  |  |  |  |  | 17 |  |  |  |  |  |  |  |  |  |  |  |  |
| 8 epithetes_coordonnees |  |  |  |  |  |  |  | 10 |  |  |  |  |  |  |  |  |  |  |  |
| 9 exclusion |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |  |  |  |
| 10 genre |  |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |
| 11 numeral |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |
| 12 possession_parente |  |  |  |  |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |  |
| 13 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  | 8 |  |  |  |  |  |  |
| 14 relation_personnage_objet | 2 |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |
| 15 relation_personnages | 3 |  |  |  |  |  |  |  |  |  |  |  |  |  | 15 |  |  |  |  |
| 16 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |  |
| 17 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |
| 18 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 20 |  |
| 19 variante_alternative |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 8 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. R | non app. T | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 130 | 6 | 3 | 0,921 | 0,908 |
| sans_mots_vides | 130 | 6 | 3 | 0,921 | 0,908 |
| seuil_jaccard_0.5 | 127 | 9 | 6 | 0,877 | 0,856 |
| etendue_seule_(alignement_v1) | 130 | 6 | 3 | 0,898 | 0,898 |

Précisions (paires de même fonction dont un côté porte une précision) : 73 paires, accord brut 98,6 %, κ 0,984.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 95,0 % | 0,834 | [0,668 ; 0,960] |
| multiensemble des classes égal | 100 | 95,0 % | 0,847 | [0,703 ; 0,962] |

| A \ B | non_representable | representable_equivalente |
|---|---|---|
| non_representable | 16 | 2 |
| representable_equivalente | 3 | 79 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 1,000 ; accord brut = 100,0 % (100 unités). Matrice (lignes R, colonnes T) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 98 |  |
| intrinseque |  | 2 |

Unités en désaccord : aucune.

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 60 / 100 | 60,0 % | 0 | 60,0 % |
| avec marque difference/non_distinctif | 53 / 100 | 53,0 % | 0 | 53,0 % |
| nom : ensemble trié de toutes les clés | 60 / 100 | 60,0 % | 0 | 60,0 % |
| témoin : sans conversion E7 (normalisation v1) | 60 / 100 | 60,0 % |  | n.d. |

## 5. Confiance (lignes R, colonnes T)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 33 | 2 |  |
| moyenne | 16 | 43 | 2 |
| basse |  |  | 4 |

Accord brut 80,0 % ; κ 0,637 ; R plus confiant : 4 ; T plus confiant : 16.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 3 | 2/2 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 0 |
| S1 | 6 | 7/7 | 6/6 | 6/6 | 6/6 | 5/6 | 4/6 | 0 |
| S2 | 8 | 10/12 | 7/8 | 8/8 | 8/8 | 6/8 | 8/8 | 2 |
| S3 | 3 | 6/6 | 3/3 | 3/3 | 3/3 | 2/3 | 3/3 | 0 |
| S4 | 4 | 3/4 | 3/4 | 4/4 | 4/4 | 2/4 | 2/4 | 1 |
| S5 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 0 |
| S6 | 8 | 13/15 | 6/8 | 7/8 | 8/8 | 2/8 | 8/8 | 3 |
| S7 | 4 | 4/4 | 4/4 | 4/4 | 4/4 | 4/4 | 3/4 | 0 |
| S8 | 7 | 19/21 | 5/7 | 4/7 | 7/7 | 2/7 | 5/7 | 5 |
| S9 | 2 | 4/5 | 1/2 | 2/2 | 2/2 | 2/2 | 1/2 | 1 |
| S10 | 6 | 7/8 | 5/6 | 6/6 | 6/6 | 4/6 | 5/6 | 1 |
| S11 | 4 | 11/12 | 3/4 | 4/4 | 4/4 | 2/4 | 3/4 | 1 |
| S13 | 3 | 4/4 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 0 |
| S14 | 7 | 7/7 | 7/7 | 7/7 | 7/7 | 1/7 | 6/7 | 0 |
| S15 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 0/3 | 0/3 | 0 |
| S16 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S17 | 9 | 0/0 | 9/9 | 9/9 | 9/9 | 8/9 | 5/9 | 0 |
| S18 | 6 | 3/3 | 6/6 | 6/6 | 6/6 | 3/6 | 5/6 | 0 |
| S19 | 2 | 3/3 | 2/2 | 1/2 | 2/2 | 1/2 | 2/2 | 1 |
| S20 | 2 | 6/6 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S21 | 3 | 1/1 | 3/3 | 3/3 | 3/3 | 3/3 | 3/3 | 0 |
| S22 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S23 | 4 | 8/8 | 4/4 | 4/4 | 4/4 | 1/4 | 4/4 | 0 |

Désaccords (total 15) par strate : S8 (5), S6 (3), S2 (2), S10 (1), S11 (1), S19 (1), S4 (1), S9 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(PHILIP BENIZZI)|en` (strate S4)

Commentaire R : Aucun déclencheur : apposition d'un titre au nom; « of » + chose (l'ordre) ou lieu : relations `lex:of` sans construction (3.7). « the Servi…

Commentaire T : Pas de D8. « of Florence » : origine, relation vers un lieu nommé, sans construction. « prior general of the Order » : « of » + chose (l'ord…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez R ; D4) | absente | c1 [possession_parente] « the Order of the Servites » |

### `11HH(MARY MAGDALENE)41|en` (strate S2)

Commentaire R : Doutes : (0) la clé « MARY MAGDALENE » de la notation et celle du libellé coïncident; (1) le D2 est relevé au sens littéral (plusieurs figur…

Commentaire T : Nombreux choix non réglés : « other companions » n'est pas un D11 (pas de classe résiduelle de sœurs) ; « are set » n'a qu'un patient collec…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (D1) | c1 [coordination_entites] « Mary Magdalene, Martha and Lazarus » | c2 [composition_scene] « Mary Magdalene, Martha and Lazarus » |
| fonction (construction sans correspondante chez T ; D2) | c3 [relation_personnages] « Mary Magdalene, Martha and Lazarus, with other companions, a… » | absente |

### `11HH(MYRRHOPHORES)82|fr` (strate S19)

Commentaire R : Deux lectures : « trois » comme cardinalité figurée ou comme épithète d'un ensemble connu (4.6); « représentées ensemble » et « (parfois qua…

Commentaire T : Aucune source ne tranche entre trois figures et le groupe nommé : « (parfois quatre) » et le nom de groupe de la notation vont dans le sens…

| dimension | valeur R | valeur T |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `12H13(VISHNU)1|fr` (strate S8)

Commentaire R : Générique du gabarit (4.9) : « une divinité non-chrétienne » est Visnu, un seul référent, sans D4. Synonymes par la règle 2 du 3.2 (mot-clé…

Commentaire T : Règle de départage (3.2, deuxième source) : « petite enfance » est le seul terme gardé par les mots-clés : synonymes ; Φ est le même qu'en é…

| dimension | valeur R | valeur T |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `12H13(VISHNU)9|fr` (strate S8)

Commentaire R : « de divinités non-chrétiennes » est le générique du gabarit : pas de D4 (4.9). Le lien des descendants à Visnu est écrit par `lex:de`, bien…

Commentaire T : « de divinités non-chrétiennes » reprend X (4.9) : un seul référent, pas de D4. Les noms « descendants, compagnons, suite » : je les prends…

| dimension | valeur R | valeur T |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `26C6|en` (strate S9)

Commentaire R : Le vent est ici une personnification : je le tiens pour une figure (D3). Le « with » de « blowing with rounded cheeks » est de manière; rele…

Commentaire T : « with rounded cheeks » est régi par « blowing » : pas de D3 (3.6) ; j'écris une relation lex:with vers les joues. « human » porte sur le vi…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez T ; D3) | c2 [relation_personnage_objet] « wind as a human face, blowing with rounded cheeks » | absente |

### `46C5134|fr` (strate S11)

Commentaire R : « un/des » : le « / » est un D1 au sens littéral; fonction `autre` (nombre), sans effet sur Φ. Synonymes par l'autre langue (« robber(s) »).…

Commentaire T : Passif : l'agresseur est l'agent. « un/des » (barre oblique entre déterminants) et « (s) » : marques du nombre, pas de construction. « bandi…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez T ; D1) | c3 [autre] « un/des » | absente |

### `71C11443|en` (strate S6)

Commentaire R : Doutes : (1) « ordered to leave Egypt with Sarah » traité comme discours rapporté (5.6) : contenu en concept, donc Sarah n'est pas figurée n…

Commentaire T : « ordered to leave Egypt with Sarah » traité comme discours rapporté (5.6) : le contenu est un concept, sans Sara ni l'Égypte figurées ; l'a…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez R ; D3) | absente | c3 [relation_personnage_objet] « Abraham is summoned before Pharaoh, and is ordered to leave… » |

### `71T|fr` (strate S7)

Commentaire R : Titre d'une œuvre (3.10) : le libellé désigne les scènes du livre; pas de D4 pour « de Tobit », interne au titre. Aucun numéro, mais le pare…

Commentaire T : « livre » se lit ici comme le livre biblique : le parent (Ancien Testament) et les enfants (scènes du livre) écartent l'objet. Un titre pris…

| dimension | valeur R | valeur T |
|---|---|---|
| precision (reference_texte) | reference_texte=titre_d_oeuvre | reference_texte=libelle_entier |

### `73D351|en` (strate S10)

Commentaire R : « Christ usually tied to a column » est facultatif (« usually », 5.9) : hors de Φ, sans D3. La victime n'est donc pas nommée dans Φ : je n'h…

Commentaire T : D2 sur « flagellation by soldiers, Christ » : le Christ, nommé dans le libellé, est le patient (parent « tortures of Christ »). « usually ti…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez R ; D2) | absente | c1 [relation_personnages] « flagellation by soldiers, Christ » |

### `91E12|en` (strate S6)

Commentaire R : « with a clod of earth » : relation lex:with (3.6), non un rôle instrument : le guide ne dit pas lequel quand le « with » donne la matière;…

Commentaire T : « with » est régi par le verbe (moyen, instrument) : un seul D2, pas de D3 (3.5, 3.6). « clod of earth » : deux choses, relation lex:of (3.7…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez T ; D3) | c2 [relation_personnage_objet] « Cura making man with a clod of earth » | absente |

### `94A11|fr` (strate S6)

Commentaire R : Le « en » du gérondif « en portant » n'est pas un D5 (suivi d'un verbe, non d'un nom). Sa valeur de simultanéité est écrite par un élément `…

Commentaire T : « en route vers » : « en » + « route » est une locution de déplacement, non une apparence : pas de D5 (doute : le déclencheur est lexical).…

| dimension | valeur R | valeur T |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `95B(HERO & LEANDER)1|en` (strate S8)

Commentaire R : Même doute que 95B(HERO & LEANDER)6 : le D2 est relevé au sens littéral (2.1). Clé « HERO & LEANDER » refusée par cle_nom (« & ») : HERO et…

Commentaire T : La clé de notation « HERO & LEANDER » est refusée par le motif cle_nom (& interdit) : j'écris HERO et LEANDER, un nom par référent. « early…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez T ; D2) | c3 [relation_personnages] « Hero and Leander - early life, prime youth » | absente |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `95B(HERO & LEANDER)6|en` (strate S8)

Commentaire R : Doute : le D2 (nom d'action à deux participants figures, 4.9) est relevé au sens littéral, bien que les deux figures soient co-patients et n…

Commentaire T : La clé de notation « HERO & LEANDER » est refusée par le motif cle_nom : HERO et LEANDER, un nom par référent. Les deux personnages sont pat…

| dimension | valeur R | valeur T |
|---|---|---|
| fonction (construction sans correspondante chez T ; D2) | c3 [relation_personnages] « Hero and Leander - suffering, misfortune » | absente |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | R | T | formes différentes |
|---|---|---|---|---|
| 11H(HIPPOLYTUS)84\|en | S8 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(LUKE)52\|fr | S6 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(PHILIP BENIZZI)\|en | S4 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11HH(MARY MAGDALENE)41\|en | S2 | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | schema_controle ; 1 lecture(s) ; 27 éléments/atomes | non |
| 11HH(MYRRHOPHORES)82\|fr | S19 | schema_controle ; 2 lecture(s) ; 11+10 éléments/atomes | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | non |
| 11HH(PETRONILLA)13\|en | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11I62(GIDEON)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11I72(JUDAS ISCARIOT)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 11I72(MALEFACTORS)7\|fr | S20 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11S714\|en | S16 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12A52112\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12H13(VISHNU)1\|fr | S8 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12H13(VISHNU)9\|fr | S8 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 22E34\|en | S15 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 23R\|en | S1 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 25G3(APPLE-TREE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(DATE-PALM)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G3(INDIAN BANYAN)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 25G3(PINE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 31A251611\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 31A4629(ERGOTISM)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 41B123\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 44B23\|fr | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 47D8(GRINDSTONE)\|fr | S4 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 71C11443\|en | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71E522\|en | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 71H9242\|en | S18 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71L232\|fr | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71W64(Job 38:7)\|en | S23 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71Y2(Eccles. 12:11)\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73D351\|en | S10 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73F3564\|fr | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 83(OVID, Metamorphoses XIII:1-122)\|fr | S14 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 91E12\|en | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 92N7\|en | S15 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 94A11\|fr | S6 | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 94L5\|en | S2 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 94P34\|en | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 95B(HERO & LEANDER)1\|en | S8 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 97I4\|en | S15 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne R -> colonne T) |
|---|---|---|
| absente / relation_personnages | 4 | absente -> relation_personnages : 1; relation_personnages -> absente : 3 |
| absente / relation_personnage_objet | 3 | absente -> relation_personnage_objet : 1; relation_personnage_objet -> absente : 2 |
| absente / autre | 1 | autre -> absente : 1 |
| absente / possession_parente | 1 | absente -> possession_parente : 1 |
| composition_scene / coordination_entites | 1 | coordination_entites -> composition_scene : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne R -> colonne T) |
|---|---|---|
| composition_scene / coordination_entites | 1 | coordination_entites -> composition_scene : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne R -> colonne T) |
|---|---|---|
| absente / relation_personnages | 4 | absente -> relation_personnages : 1; relation_personnages -> absente : 3 |
| absente / relation_personnage_objet | 3 | absente -> relation_personnage_objet : 1; relation_personnage_objet -> absente : 2 |
| absente / autre | 1 | autre -> absente : 1 |
| absente / possession_parente | 1 | absente -> possession_parente : 1 |
| composition_scene / coordination_entites | 1 | coordination_entites -> composition_scene : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne R -> colonne T) |
|---|---|---|
| composition_scene / coordination_entites | 1 | coordination_entites -> composition_scene : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 60 | 60 | 100 |
| avec marque | 53 | 53 | 100 |

Unités concernées par la clé de notation : 2. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 95B(HERO & LEANDER)6\|en | HERO & LEANDER | oui | oui | R : [[["HERO"], ["LEANDER"]]] ; T : [[["HERO"], ["LEANDER"]]] | R : [["HERO", "LEANDER"]] ; T : [["HERO", "LEANDER"]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 95B(HERO & LEANDER)1\|en | HERO & LEANDER | non | non | R : [[["HERO"], ["LEANDER"]]] ; T : [[["HERO"], ["LEANDER"]]] | R : [["HERO", "LEANDER"]] ; T : [["HERO", "LEANDER"]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. R / T | appariées | non app. R / T | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 2 | 3 / 3 | 3 | 0 / 0 | 1,000 | [1,000 ; 1,000] | 1,000 | [1,000 ; 1,000] | n.d. | n.d. | 1 / 2 | 1 / 2 |
| strate | 98 | 133 / 130 | 127 | 6 / 3 | 0,920 | [0,871 ; 0,964] | 0,906 | [0,851 ; 0,958] | 0,833 | 1,000 | 59 / 98 | 59 / 98 |

Accord brut de la fonction, avec D8 : F11 : 100,0 % ; strate : 92,6 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. R / T | appariées | non app. R / T | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 54 | 74 / 72 | 69 | 5 / 3 | 0,872 | [0,798 ; 0,943] | 0,848 | [0,762 ; 0,931] | 0,945 | n.d. | 28 / 54 | 28 / 54 |
| fr | 46 | 62 / 61 | 61 | 1 / 0 | 0,982 | [0,943 ; 1,000] | 0,979 | [0,936 ; 1,000] | 0,663 | 1,000 | 32 / 46 | 32 / 46 |

Accord brut de la fonction, avec D8 : en : 88,3 % ; fr : 98,4 %.

