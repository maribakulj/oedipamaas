# Accord entre annotateurs Y et Z, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 93 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,844 [0,785 ; 0,907] ; sans D8 : 0,828 [0,761 ; 0,900] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 147 | 85,7 % | 0,844 | [0,785 ; 0,907] | oui | oui |
| sans D8 | 127 | 84,3 % | 0,828 | [0,761 ; 0,900] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | Y | Z |
|---|---|---|
| constructions | 144 | 134 |
| appariées | 131 | 131 |
| non appariées | 13 | 3 |

Parmi les 131 appariées, 123 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 147 | 85,7 % | 0,844 | [0,785 ; 0,907] |
| avec D8 | recouvrement non vide | 147 | 85,7 % | 0,844 | [0,785 ; 0,907] |
| sans D8 | ensembles égaux | 127 | 84,3 % | 0,828 | [0,761 ; 0,900] |
| sans D8 | recouvrement non vide | 127 | 84,3 % | 0,828 | [0,761 ; 0,900] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées Y | non appariées Z | accords de fonction |
|---|---|---|---|---|---|
| D1 | 51 | 46 | 5 | 0 | 41 |
| D2 | 10 | 7 | 2 | 1 | 7 |
| D2+D3 | 1 | 0 | 1 | 0 | 0 |
| D3 | 7 | 6 | 0 | 1 | 6 |
| D4 | 13 | 13 | 0 | 0 | 13 |
| D5 | 10 | 6 | 4 | 0 | 6 |
| D6 | 12 | 12 | 0 | 0 | 12 |
| D7 | 2 | 2 | 0 | 0 | 2 |
| D8 | 20 | 19 | 1 | 0 | 19 |
| D9 | 14 | 14 | 0 | 0 | 14 |
| D10 | 2 | 2 | 0 | 0 | 2 |
| D12 | 3 | 3 | 0 | 0 | 3 |
| D13 | 2 | 1 | 0 | 1 | 1 |

Matrice de confusion de la fonction, avec D8 (lignes Y, colonnes Z) ; `+` joint les fonctions d'un `choix` :

| Y \ Z | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  | 1 |  |  |  |  |  |  |  | 1 |  | 1 |  |  |  |
| 2 autre | 3 | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 composition_scene |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites |  |  |  | 7 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 14 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration | 2 |  |  |  |  |  | 17 |  |  |  |  |  |  |  |  |  |  |  | 1 |
| 8 epithetes_coordonnees |  |  |  |  |  |  | 1 | 4 |  |  |  |  |  |  |  |  |  |  |  |
| 9 exclusion |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |
| 10 genre |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |
| 11 numeral |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |
| 12 possession_parente |  |  |  |  |  |  |  |  |  |  |  | 13 |  |  |  |  |  |  |  |
| 13 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  | 12 |  |  |  |  |  |  |
| 14 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  |  | 6 |  |  |  |  |  |
| 15 relation_personnage_objet+relation_personnages | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 16 relation_personnages | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 7 |  |  |  |
| 17 role_apparence | 4 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 6 |  |  |
| 18 subdivision | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 19 |  |
| 19 variante_alternative |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  | 11 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. Y | non app. Z | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 131 | 13 | 3 | 0,844 | 0,828 |
| sans_mots_vides | 131 | 13 | 3 | 0,844 | 0,828 |
| seuil_jaccard_0.5 | 130 | 14 | 4 | 0,831 | 0,812 |
| etendue_seule_(alignement_v1) | 133 | 11 | 1 | 0,857 | 0,842 |

Précisions (paires de même fonction dont un côté porte une précision) : 77 paires, accord brut 98,7 %, κ 0,985.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 93 | 98,9 % | 0,967 | [0,888 ; 1,000] |
| multiensemble des classes égal | 93 | 97,8 % | 0,942 | [0,853 ; 1,000] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 16 | 1 |  |
| representable_equivalente |  | 74 |  |
| representable_seulement_plus_forte |  |  | 2 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,795 ; accord brut = 98,9 % (93 unités). Matrice (lignes Y, colonnes Z) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 90 |  |
| intrinseque | 1 | 2 |

Unités en désaccord : `73C882|fr` (Y intrinseque, 2 lect. ; Z aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 58 / 93 | 62,4 % | 0 | 62,4 % |
| avec marque difference/non_distinctif | 51 / 93 | 54,8 % | 0 | 54,8 % |
| nom : ensemble trié de toutes les clés | 58 / 93 | 62,4 % | 0 | 62,4 % |
| témoin : sans conversion E7 (normalisation v1) | 30 / 93 | 32,3 % |  | n.d. |

## 5. Confiance (lignes Y, colonnes Z)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 30 | 3 |  |
| moyenne | 17 | 32 | 2 |
| basse |  | 7 | 2 |

Accord brut 68,8 % ; κ 0,452 ; Y plus confiant : 5 ; Z plus confiant : 24.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 4 | 1/1 | 4/4 | 4/4 | 4/4 | 3/4 | 4/4 | 0 |
| S1 | 7 | 14/15 | 6/7 | 6/7 | 7/7 | 5/7 | 2/7 | 2 |
| S2 | 7 | 5/5 | 7/7 | 7/7 | 7/7 | 6/7 | 5/7 | 0 |
| S3 | 4 | 9/9 | 4/4 | 4/4 | 4/4 | 4/4 | 4/4 | 0 |
| S4 | 2 | 7/8 | 1/2 | 2/2 | 2/2 | 1/2 | 0/2 | 1 |
| S5 | 5 | 16/22 | 2/5 | 5/5 | 5/5 | 2/5 | 5/5 | 6 |
| S6 | 6 | 12/15 | 4/6 | 6/6 | 5/6 | 2/6 | 4/6 | 5 |
| S7 | 4 | 7/8 | 3/4 | 4/4 | 4/4 | 3/4 | 3/4 | 1 |
| S8 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S9 | 8 | 10/13 | 5/8 | 8/8 | 8/8 | 5/8 | 3/8 | 3 |
| S10 | 5 | 6/6 | 5/5 | 5/5 | 5/5 | 3/5 | 4/5 | 0 |
| S11 | 4 | 8/11 | 1/4 | 4/4 | 4/4 | 1/4 | 4/4 | 3 |
| S12 | 1 | 2/2 | 1/1 | 1/1 | 1/1 | 0/1 | 1/1 | 0 |
| S13 | 2 | 3/4 | 1/2 | 2/2 | 2/2 | 1/2 | 0/2 | 1 |
| S14 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S15 | 1 | 3/3 | 1/1 | 1/1 | 1/1 | 0/1 | 1/1 | 0 |
| S16 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S17 | 8 | 2/2 | 8/8 | 8/8 | 8/8 | 5/8 | 5/8 | 0 |
| S18 | 5 | 1/1 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 0 |
| S19 | 3 | 5/6 | 2/3 | 3/3 | 3/3 | 2/3 | 2/3 | 1 |
| S20 | 3 | 5/5 | 3/3 | 3/3 | 3/3 | 3/3 | 1/3 | 0 |
| S21 | 3 | 2/3 | 2/3 | 3/3 | 3/3 | 2/3 | 1/3 | 1 |
| S22 | 3 | 0/0 | 3/3 | 3/3 | 3/3 | 1/3 | 2/3 | 0 |
| S23 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 1/3 | 3/3 | 0 |

Désaccords (total 24) par strate : S5 (6), S6 (5), S11 (3), S9 (3), S1 (2), S13 (1), S19 (1), S21 (1), S4 (1), S7 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11G25|fr` (strate S9)

Commentaire Y : Doute : le « en » déclenche D5 (2.1), mais le sens est une activité, non une apparence (3.9). Précision autre_entite : le parent et les sœur…

Commentaire Z : Pas de D5 : « en adoration » est un état, non « X en Y » d'une figure nommée (doute : la liste fermée cite « en »). L'état s'écrit en relati…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D5) | c1 [role_apparence] « ange(s) en adoration » | absente |

### `11H(ANSELM)2|en` (strate S1)

Commentaire Y : D8 nom_repete. Apposition (« archbishop of Canterbury ») : pas de D1 ; « of Canterbury » est un lieu : relation lex:of (3.7). « of male sain…

Commentaire Z : D8 seul. « early life » : un mot (jeunesse) en français : un seul type ; je l'écris comme événement (nom d'état) avec Anselme en patient, no…

| dimension | valeur Y | valeur Z |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `11H(ATHANASIUS)83|fr` (strate S5)

Commentaire Y : D8 et D1 (synonymes par les mots-clés, « apparition »). Dans l'union, « actions posthumes » est un seul type composé (5.2). « du saint » = g…

Commentaire Z : D8 + D1. « le Grand » : surnom, pas de clé. « du saint » : générique de X, pas de D4 ; « saint » non distinctif (parent, sœurs). Doute sur l…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (D1) | c2 [variante_alternative] « actions posthumes, apparitions » | c2 [enumeration] « actions posthumes, apparitions » |

### `11H(FRANCIS)|fr` (strate S2)

Commentaire Y : D1 « ou » : synonymes par la source 3 (« ou ») ; Φ : le nom de l'ordre à deux clés. « d'Assise » : lieu, relation lex:de. « fondateur de l'o…

Commentaire Z : D1 « ou » : alternative explicite entre deux noms de l'ordre ; Φ : union de types sur un référent. « d'Assise » : origine (relation vers un…

| dimension | valeur Y | valeur Z |
|---|---|---|
| precision (variante_alternative) | variante_alternative=synonymes | variante_alternative=alternative_explicite |

### `11HH(GENEVIEVE)81|en` (strate S19)

Commentaire Y : D8 nom_repete, D9 aspect (un seul « ~ »), D1 enumeration (« finding, transportation »). « of relics of female saint » : « of » + générique q…

Commentaire Z : Lettres doublées mais un seul parent dans la feuille (11HH(GENEVIEVE)8). D8 (nom, suffixe 81), D9 (« ~ », même theme que le parent), D1 « fi…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (D1) | c3 [enumeration] « finding, transportation » | c3 [variante_alternative] « finding, transportation » |

### `11I62(ADAM)5|en` (strate S11)

Commentaire Y : Même structure que 11I62 et 11I72 : D8, D10 (repris du parent : non distinctif), D1 « / » lu comme une alternative ; « légendaire et histori…

Commentaire Z : D8 nom_repete ; D10 repris du parent (non distinctif) ; D1 « / » entre deux adjectifs : énumération. « addition to life-story » = mot de rub…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I72(MALEFACTORS)5|en` (strate S11)

Commentaire Y : D8, D10 (non distinctif, repris du parent), D1 pour « / » : je lis « légendaire ou historique » (alternative, union de propriétés) ; « légen…

Commentaire Z : Même structure que 11I62(ADAM)5. Groupe nommé par la notation : un référent entite, clé de la notation (5.3). « male persons from the New Te…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `12U(THEOSOPHY)10|en` (strate S1)

Commentaire Y : Le groupe « religions, cults and doctrines » est écrit deux fois (gabarit) : deux D1 aux étendues distinctes, mais un seul référent (5.13).…

Commentaire Z : La catégorie est reprise après le tiret (« miscellaneous religions, cults and doctrines » deux fois) : un seul D1 relevé (même étendue, 2.2)…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D1) | c4 [enumeration] « religions, cults and doctrines » | absente |

### `43C715|fr` (strate S11)

Commentaire Y : D1 énumération : « jeux de doigts » et « jeux de poings » ; « jeux » est commun : pas d'ellipse (D13) car aucune tête n'est élidée. L'enfant…

Commentaire Z : D1 énumération (le complément commun « jeux » est hors de l'étendue) et D13 tête élidée (comme « armes à manche et d'hast »). Termes de plus…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Y ; D13) | absente | c2 [ellipse] « de poings » |

### `48C5255|fr` (strate S9)

Commentaire Y : Doute : le « en » de « en perspective » déclenche D5 par la lettre du § 2.1, mais c'est une manière (dessin en perspective = perspective dra…

Commentaire Z : Pas de construction : j'ai jugé que « en perspective » n'est pas un D5 (« en » de manière, aucune figure « X en Y »), mais la liste fermée (…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D5) | c1 [role_apparence] « un dessin en perspective » | absente |

### `71E335|en` (strate S5)

Commentaire Y : Beaucoup de déclencheurs : D2 (verbe « places »), D5 (« as successor », même figure), deux D4 (« his hands », « Joshua's head »), D1 (coprés…

Commentaire Z : Pas de D2 : « chosen » n'a qu'une figure ; « places … on Joshua's head » n'a qu'une figure participante (la tête n'en est pas une) ; Éléazar…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D2) | c1 [relation_personnages] « Joshua is chosen as successor to Moses, who places his hands… » | absente |

### `71K422|fr` (strate S9)

Commentaire Y : Numéral « dix » : aucune source n'exclut l'ensemble connu (mot-clé « Tribus du Nord ») ni la cardinalité (mot-clé « dix ») : deux lectures (…

Commentaire Z : Aucune source ne tranche entre cardinalité figurée et ensemble connu (4.6). Je n'ai pas relevé de D5 pour « en exil » ni « en Assyrie » : «…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D5) | c2 [role_apparence] « les dix tribus sont emmenées en exil » | absente |

### `71N1342|fr` (strate S5)

Commentaire Y : Libellé très chargé ; doutes : « sa maison et de sa terre » et « restitution… » : la demande est un discours rapporté (5.6), son contenu est…

Commentaire Z : Libellé long : huit déclencheurs. Doutes : « en conversation » est un D5 possible (non relevé, « en » d'état) ; « avec Élisée » est co_agent…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D5) | c5 [role_apparence] « roi d'Israël, qu'elle trouve en conversation » | absente |
| fonction (construction sans correspondante chez Z ; D1) | c9 [autre] « va avec son fils auprès du roi d'Israël, qu'elle trouve en c… » | absente |
| fonction (construction sans correspondante chez Z ; D1) | c10 [autre] « à son retour la Shounamite va avec son fils auprès du roi d'… » | absente |
| fonction (construction sans correspondante chez Y ; D2) | absente | c5 [relation_personnages] « conversation avec Élisée » |

### `73C882|fr` (strate S6)

Commentaire Y : « avec » après « priant dans le temple » : compagnon non régi (D3) ou participant de « prier avec » (D2, co_agent) ; aucune source ne tranch…

Commentaire Z : D3 (compagnon d'une figure) et non D2 avec co_agent : l'anglais coordonne les deux personnages et ne fait prier que le Pharisien. Le D3 vise…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D2+D3) | c1 [relation_personnage_objet+relation_personnages] « le Pharisien priant dans le temple avec le collecteur d'impô… » | absente |
| fonction (construction sans correspondante chez Y ; D3) | absente | c1 [relation_personnage_objet] « le Pharisien priant dans le temple avec le collecteur d'impô… » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_seulement_plus_forte | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `73G412|en` (strate S4)

Commentaire Y : Beaucoup de déclencheurs. Doutes : (1) le « ; » entre deux propositions est relevé comme D1 `autre` (le guide ne dit pas si deux proposition…

Commentaire Z : La réciprocité de « fight against » n'est pas écrite (agents d'un côté, patients de l'autre) : doute avec 3.5 (réciproque : L5). Pas de D2 p…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D1) | c7 [autre] « Michael and his angels fighting against the dragon and his f… » | absente |

### `92E55|en` (strate S21)

Commentaire Y : Doute : le « ; » entre « Aeolus, guardian of the winds » et « 'Eolo' » est relevé comme D1 (deux désignations du même dieu) ; par le départa…

Commentaire Z : « (story of) » : préfixe, ni construction ni élément. « 'Eolo' » : variante de nom citée par Ripa, deuxième clé ; « (Ripa) » : renvoi, hors…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D1) | c1 [enumeration] « Aeolus, guardian of the winds; 'Eolo' » | absente |

### `94M25|fr` (strate S7)

Commentaire Y : D2 : « amoureux de » est un état à deux figures ; je l'écris en relation lex:amoureux_de (participe + préposition, 5.2), non en événement av…

Commentaire Z : Doute : « amoureux de » est un adjectif, non un verbe ni un participe : pas de D2 selon la lettre de la liste, bien que deux figures s'y rel…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D2) | c1 [relation_personnages] « Thésée amoureux de Phèdre » | absente |

### `98B(ALEXANDER THE GREAT)5133|en` (strate S6)

Commentaire Y : D8 et D3 : « with » entre deux figures sans verbe : compagnon, relation lex:with (3.6). Doute de portée : « in the temple » situe Alexandre…

Commentaire Z : D3 (compagnon, 3.6) : relation lex:with et distincts, aucun rôle. « in the temple » est rattaché à Alexandre ; le compagnon l'accompagne, ma…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (construction sans correspondante chez Z ; D8) [D8] | c1 [subdivision] « Alexander with Jaddus in the temple of Jerusalem » | absente |

### `98C(SULPICIA)8|en` (strate S13)

Commentaire Y : Doute : la virgule entre deux adjectifs n'est pas un cas du guide (3.12 vise des noms de qualité d'une figure) ; j'ai pris epithetes_coordon…

Commentaire Z : Gabarit 4.9 : « person from classical history » reprend Sulpicia (type de plus, pas de second référent). « - … extensions ~ … » : un seul th…

| dimension | valeur Y | valeur Z |
|---|---|---|
| fonction (D1) | c2 [epithetes_coordonnees] « fabulous, clearly legendary » | c2 [enumeration] « fabulous, clearly legendary » |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | Y | Z | formes différentes |
|---|---|---|---|---|
| 11G25\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11H(ANSELM)2\|en | S1 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(BLAISE)8\|en | S5 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(FRANCIS)\|fr | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11HH(GENEVIEVE)81\|en | S19 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11I62(ADAM)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11I72(MALEFACTORS)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11P372\|en | S0 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11Q7326\|fr | S16 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12A943\|en | S15 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 12C5\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 12U(THEOSOPHY)10\|en | S1 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 23R32\|en | S16 | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | non |
| 25FF91\|en | S22 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 41C382\|fr | S12 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 43C3963\|en | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 43C715\|fr | S11 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 46C1595\|fr | S21 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48C5255\|fr | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 49H1\|en | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 49N3\|en | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 54EE1\|en | S22 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71C3184\|en | S6 | schema_controle ; 1 lecture(s) ; 24 éléments/atomes | schema_controle ; 1 lecture(s) ; 22 éléments/atomes | non |
| 71E133\|fr | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71E335\|en | S5 | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | schema_controle ; 1 lecture(s) ; 24 éléments/atomes | non |
| 71E531\|en | S10 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71K422\|fr | S9 | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+7 éléments/atomes | non |
| 71N1342\|fr | S5 | schema_controle ; 1 lecture(s) ; 32 éléments/atomes | schema_controle ; 1 lecture(s) ; 38 éléments/atomes | non |
| 71Z41\|en | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73C463\|en | S6 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73C882\|fr | S6 | schema_controle ; 2 lecture(s) ; 9+10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73D682\|fr | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 73D82(REED)\|fr | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73G412\|en | S4 | schema_controle ; 1 lecture(s) ; 22 éléments/atomes | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | non |
| 98C(SULPICIA)8\|en | S13 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne Y -> colonne Z) |
|---|---|---|
| absente / role_apparence | 4 | role_apparence -> absente : 4 |
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| absente / autre | 3 | autre -> absente : 3 |
| absente / relation_personnages | 3 | absente -> relation_personnages : 1; relation_personnages -> absente : 2 |
| absente / enumeration | 2 | enumeration -> absente : 2 |
| absente / ellipse | 1 | absente -> ellipse : 1 |
| absente / relation_personnage_objet | 1 | absente -> relation_personnage_objet : 1 |
| absente / relation_personnage_objet+relation_personnages | 1 | relation_personnage_objet+relation_personnages -> absente : 1 |
| absente / subdivision | 1 | subdivision -> absente : 1 |
| enumeration / epithetes_coordonnees | 1 | epithetes_coordonnees -> enumeration : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne Y -> colonne Z) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| enumeration / epithetes_coordonnees | 1 | epithetes_coordonnees -> enumeration : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne Y -> colonne Z) |
|---|---|---|
| absente / role_apparence | 4 | role_apparence -> absente : 4 |
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| absente / autre | 3 | autre -> absente : 3 |
| absente / relation_personnages | 3 | absente -> relation_personnages : 1; relation_personnages -> absente : 2 |
| absente / enumeration | 2 | enumeration -> absente : 2 |
| absente / ellipse | 1 | absente -> ellipse : 1 |
| absente / relation_personnage_objet | 1 | absente -> relation_personnage_objet : 1 |
| absente / relation_personnage_objet+relation_personnages | 1 | relation_personnage_objet+relation_personnages -> absente : 1 |
| enumeration / epithetes_coordonnees | 1 | epithetes_coordonnees -> enumeration : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne Y -> colonne Z) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 1; variante_alternative -> enumeration : 3 |
| enumeration / epithetes_coordonnees | 1 | epithetes_coordonnees -> enumeration : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 58 | 58 | 93 |
| avec marque | 51 | 51 | 93 |

Unités concernées par la clé de notation : 1. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 98B(PAULUS, L.A.)69\|en | PAULUS, L.A. | oui | oui | Y : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] ; Z : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] | Y : [["PAULUS L.A."]] ; Z : [["PAULUS L.A."]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

Aucune.

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. Y / Z | appariées | non app. Y / Z | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 3 | 4 / 4 | 3 | 1 / 1 | 0,444 | [0,143 ; 1,000] | 0,444 | [0,143 ; 1,000] | n.d. | 0,000 | 1 / 3 | 1 / 3 |
| strate | 90 | 140 / 130 | 128 | 12 / 2 | 0,854 | [0,794 ; 0,914] | 0,838 | [0,772 ; 0,905] | 0,967 | 1,000 | 57 / 90 | 57 / 90 |

Accord brut de la fonction, avec D8 : F11 : 60,0 % ; strate : 86,6 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. Y / Z | appariées | non app. Y / Z | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 47 | 77 / 72 | 72 | 5 / 0 | 0,872 | [0,812 ; 0,931] | 0,864 | [0,793 ; 0,933] | 0,939 | 1,000 | 25 / 47 | 25 / 47 |
| fr | 46 | 67 / 62 | 59 | 8 / 3 | 0,813 | [0,715 ; 0,921] | 0,788 | [0,684 ; 0,908] | 1,000 | 0,657 | 33 / 46 | 33 / 46 |

Accord brut de la fonction, avec D8 : en : 88,3 % ; fr : 82,9 %.

