# Accord entre annotateurs U et V, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,922 [0,866 ; 0,967] ; sans D8 : 0,925 [0,866 ; 0,972] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 141 | 92,9 % | 0,922 | [0,866 ; 0,967] | oui | oui |
| sans D8 | 117 | 93,2 % | 0,925 | [0,866 ; 0,972] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | U | V |
|---|---|---|
| constructions | 136 | 137 |
| appariées | 132 | 132 |
| non appariées | 4 | 5 |

Parmi les 132 appariées, 125 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 141 | 92,9 % | 0,922 | [0,866 ; 0,967] |
| avec D8 | recouvrement non vide | 141 | 92,9 % | 0,922 | [0,866 ; 0,967] |
| sans D8 | ensembles égaux | 117 | 93,2 % | 0,925 | [0,866 ; 0,972] |
| sans D8 | recouvrement non vide | 117 | 93,2 % | 0,925 | [0,866 ; 0,972] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées U | non appariées V | accords de fonction |
|---|---|---|---|---|---|
| D1 | 42 | 40 | 1 | 1 | 39 |
| D2 | 13 | 13 | 0 | 0 | 13 |
| D3 | 2 | 2 | 0 | 0 | 2 |
| D4 | 20 | 17 | 3 | 0 | 17 |
| D5 | 3 | 3 | 0 | 0 | 3 |
| D6 | 9 | 9 | 0 | 0 | 9 |
| D7 | 2 | 2 | 0 | 0 | 2 |
| D8 | 24 | 22 | 0 | 2 | 22 |
| D9 | 14 | 14 | 0 | 0 | 14 |
| D11 | 1 | 1 | 0 | 0 | 1 |
| D12 | 8 | 8 | 0 | 0 | 8 |
| D13 | 3 | 1 | 0 | 2 | 1 |

Matrice de confusion de la fonction, avec D8 (lignes U, colonnes V) ; `+` joint les fonctions d'un `choix` :

| U \ V | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  | 2 | 1 |  |  |  |  |  |  |  |  |  | 2 |  |
| 2 autre |  | 5 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  |  | 9 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 deux_points_aspects |  |  |  | 14 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 ellipse |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 enumeration | 1 |  |  |  |  | 11 |  |  |  |  |  |  |  |  |  |  |  |
| 7 epithetes_coordonnees |  |  |  |  |  |  | 7 |  |  |  |  |  |  |  |  |  |  |
| 8 genre |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |
| 9 numeral |  |  |  |  |  |  |  |  | 8 |  |  |  |  |  |  |  |  |
| 10 possession_parente | 3 |  |  |  |  |  |  |  |  | 17 |  |  |  |  |  |  |  |
| 11 reference_texte |  |  |  |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |
| 12 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |
| 13 relation_personnages |  |  |  |  |  |  |  |  |  |  |  |  | 13 |  |  |  |  |
| 14 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  | 1 |  |  |  |
| 15 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |
| 16 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 22 |  |
| 17 variante_alternative |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  | 7 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. U | non app. V | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 132 | 4 | 5 | 0,922 | 0,925 |
| sans_mots_vides | 132 | 4 | 5 | 0,922 | 0,925 |
| seuil_jaccard_0.5 | 132 | 4 | 5 | 0,922 | 0,925 |
| etendue_seule_(alignement_v1) | 132 | 4 | 5 | 0,906 | 0,906 |

Précisions (paires de même fonction dont un côté porte une précision) : 76 paires, accord brut 98,7 %, κ 0,985.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 97,0 % | 0,906 | [0,778 ; 1,000] |
| multiensemble des classes égal | 100 | 95,0 % | 0,862 | [0,735 ; 0,969] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 17 |  |  |
| representable_equivalente | 3 | 79 |  |
| representable_seulement_plus_forte |  |  | 1 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,740 ; accord brut = 98,0 % (100 unités). Matrice (lignes U, colonnes V) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 95 |  |
| intrinseque | 2 | 3 |

Unités en désaccord : `71E31211|fr` (U intrinseque, 2 lect. ; V aucune, 1 lect.); `83(OVID, Metamorphoses III:638-691)|en` (U intrinseque, 2 lect. ; V aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 57 / 100 | 57,0 % | 0 | 57,0 % |
| avec marque difference/non_distinctif | 56 / 100 | 56,0 % | 0 | 56,0 % |
| nom : ensemble trié de toutes les clés | 57 / 100 | 57,0 % | 0 | 57,0 % |
| témoin : sans conversion E7 (normalisation v1) | 26 / 100 | 26,0 % |  | n.d. |

## 5. Confiance (lignes U, colonnes V)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 35 | 6 |  |
| moyenne | 3 | 41 | 3 |
| basse |  | 8 | 4 |

Accord brut 80,0 % ; κ 0,654 ; U plus confiant : 9 ; V plus confiant : 11.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 6 | 3/7 | 3/6 | 6/6 | 6/6 | 1/6 | 3/6 | 4 |
| S1 | 7 | 6/6 | 7/7 | 7/7 | 7/7 | 7/7 | 7/7 | 0 |
| S2 | 7 | 8/8 | 7/7 | 7/7 | 7/7 | 4/7 | 5/7 | 0 |
| S3 | 5 | 16/16 | 5/5 | 5/5 | 5/5 | 3/5 | 4/5 | 0 |
| S4 | 4 | 5/6 | 3/4 | 4/4 | 4/4 | 2/4 | 4/4 | 1 |
| S5 | 6 | 8/8 | 6/6 | 6/6 | 5/6 | 4/6 | 6/6 | 2 |
| S6 | 8 | 17/18 | 7/8 | 7/8 | 8/8 | 3/8 | 5/8 | 2 |
| S7 | 10 | 19/20 | 9/10 | 9/10 | 10/10 | 5/10 | 8/10 | 2 |
| S9 | 3 | 4/4 | 3/3 | 3/3 | 3/3 | 2/3 | 3/3 | 0 |
| S10 | 6 | 8/8 | 6/6 | 5/6 | 6/6 | 4/6 | 6/6 | 1 |
| S12 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S13 | 4 | 7/7 | 4/4 | 4/4 | 4/4 | 3/4 | 1/4 | 0 |
| S14 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 0/1 | 1/1 | 0 |
| S15 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 0/1 | 1/1 | 0 |
| S16 | 5 | 11/12 | 4/5 | 5/5 | 4/5 | 2/5 | 4/5 | 3 |
| S17 | 5 | 0/0 | 5/5 | 5/5 | 5/5 | 5/5 | 4/5 | 0 |
| S18 | 6 | 3/3 | 6/6 | 6/6 | 6/6 | 4/6 | 4/6 | 0 |
| S19 | 5 | 6/8 | 3/5 | 5/5 | 5/5 | 1/5 | 4/5 | 2 |
| S20 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 2/3 | 3/3 | 0 |
| S21 | 4 | 0/0 | 4/4 | 4/4 | 4/4 | 3/4 | 4/4 | 0 |
| S23 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 0/2 | 1/2 | 0 |

Désaccords (total 17) par strate : S0 (4), S16 (3), S19 (2), S5 (2), S6 (2), S7 (2), S10 (1), S4 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(BARNABAS)61|en` (strate S19)

Commentaire U : Aucun déclencheur : une seule figure nommée (les lapidateurs ne le sont pas), donc pas de D2. Passif sans complément d'agent : seul le patie…

Commentaire V : D8 seul : une seule figure, donc pas de D2 (passif sans agent). Nom et titre sont dans le parent (non distinctifs) ; la lapidation distingue…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez U ; D8) [D8] | absente | c1 [subdivision] « St. Barnabas is stoned » |

### `11H(BENEDICT)531|fr` (strate S19)

Commentaire U : Seule une figure : pas de D2. Le « ; » entre deux propositions est un D1 que j'écris `autre` (aucune fonction de la liste). « la coupe » rep…

Commentaire V : Doute : le « ; » entre deux propositions est relevé comme D1 `autre` (« deux verbes » ; aucune des onze fonctions ne le décrit) : à signaler…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez U ; D8) [D8] | absente | c1 [subdivision] « St Benoît bénit une coupe contenant du vin empoisonné; la co… » |

### `41C6122|fr` (strate S0)

Commentaire U : D1 énumération (aucune source de synonymie). Doute : « etc. » n'est pas un déclencheur de la liste (ni D1 ni ellipse décrite) : il n'est pas…

Commentaire V : Même doute que 43C21 : « etc. » n'est pas dans le guide ; D1 + D13 `autre` par analogie avec « and others ». Type restitué inventé (pâte_sem…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez U ; D13) | absente | c2 [ellipse] « etc. » |

### `42D119|fr` (strate S0)

Commentaire U : Doute : la virgule sépare deux descriptions de même issue mais de forme différente (verbe / nom + participe) : D1 retenu, énumération (aucun…

Commentaire V : Doute de déclencheur : la virgule sépare un groupe verbal et un groupe nominal (natures différentes) : pas de D1. Aucune figure n'est nommée…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez V ; D1) | c1 [enumeration] « essuyer un refus, la proposition rejetée » | absente |

### `43C21|fr` (strate S0)

Commentaire U : Aucun déclencheur retenu : « , etc. » n'est ni un D1 (pas deux termes de même nature) ni une ellipse listée ; l'ouverture de la liste n'est…

Commentaire V : Le guide ne traite pas « etc. » : je le relève comme D1 + D13 (par analogie avec « and variants », 3.1), précision `autre` ; le type restitu…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez U ; D1) | absente | c1 [enumeration] « sports, etc. » |
| fonction (construction sans correspondante chez U ; D13) | absente | c2 [ellipse] « etc. » |

### `71B23|en` (strate S7)

Commentaire U : Doute : « story of X » sans parenthèses relève du D4 (« of » + figure) alors que « (story of) » entre parenthèses n'est pas une construction…

Commentaire V : Doute : « story of » sans parenthèses, mot de rubrique (4.9) : theme (L1), non D4. Si l'on lisait comme « (story of) X », Φ ne serait que le…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez V ; D4) | c1 [possession_parente] « story of Mahalaleel » | absente |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `71E13852|fr` (strate S10)

Commentaire U : D4 (« la gloire du Seigneur ») et renvoi D6 hors Φ. Pas de D2 : nuée et tabernacle ne sont pas des figures. La parenthèse « (quand la nuée s…

Commentaire V : Pas de D2 : les participants des verbes n'ont qu'une figure (les Israélites). « alors » n'est pas écrit. « Seigneur » en type (une seule lan…

| dimension | valeur U | valeur V |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `71E31211|fr` (strate S16)

Commentaire U : Aucune source n'exclut une précision du numéral (4.6). « et » entre deux participes : D1 `autre`. Le « ~ le livre des Nombres » est dans le…

Commentaire V : Pas de D2 (une seule figure : le peuple). « faites et utilisées » : D1 `autre` (deux événements). « ~ le livre des Nombres » est dans le par…

| dimension | valeur U | valeur V |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=cardinalite_figuree |
| representabilite (multiensemble seulement) | non_representable\|non_representable | non_representable |
| ambiguite | intrinseque | aucune |

### `71P34|fr` (strate S4)

Commentaire U : D1 (synonymes par les mots-clés, mécaniquement : l'union est le même Φ qu'une énumération), D9 [categorie, aspect]. Le nom de scène s'écrit…

Commentaire V : « : » = catégorie (nom de scène + description) ; « ~ » = aspect ; l'ordre des marques est « : » puis « ~ ». Énumération confirmée par les en…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (D1) | c1 [variante_alternative] « le châtiment et la libération » | c1 [enumeration] « le châtiment et la libération » |

### `71Y2(Eccles. 1:4)|en` (strate S16)

Commentaire U : Doutes : le « and » entre deux propositions est un D1 `autre` ; le verset cité est écrit comme événements (le libellé le cite, la notation d…

Commentaire V : Pas de D8 (notation sans suffixe). Le libellé est une citation : ses deux propositions sont un D1 `autre`. Le numéral (« three ») : aucune s…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez V ; D4) | c4 [possession_parente] « three ages of man » | absente |

### `83(OVID, Metamorphoses III:638-691)|en` (strate S5)

Commentaire U : Portée du génitif « Acoetes’s » : sur « ship » seul, ou sur « ship and crew ». Aucune source de la feuille ne tranche (sœurs et parent sans…

Commentaire V : Doute de portée du possessif : les deux langues placent le génitif à des endroits différents ; chacune exclut une lecture étroite et leur in…

| dimension | valeur U | valeur V |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `98B(SABINUS, J.)61|fr` (strate S6)

Commentaire U : Clé « SABINUS, J. » refusée par le motif (virgule, point) : seule la forme du libellé est écrite. Beaucoup de choix : « ; » en D1 `autre` ;…

Commentaire V : Clé « SABINUS, J. » écrite « SABINUS J. » (virgule refusée). « ; » : D1 `autre` (doute, comme 11H(BENEDICT)531). « la pitié de l'empereur »…

| dimension | valeur U | valeur V |
|---|---|---|
| fonction (construction sans correspondante chez V ; D4) | c6 [possession_parente] « la pitié de l'empereur » | absente |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | U | V | formes différentes |
|---|---|---|---|---|
| 11H(ANDREW)35\|en | S19 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(ANTONY OF PADUA)81\|fr | S5 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(BENEDICT)531\|fr | S19 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11H(CHARLEMAGNE)59\|en | S19 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(COSMAS & DAMIAN)35\|en | S3 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11H(JOHN GUALBERTO)\|fr | S2 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(LAZARUS)35\|en | S3 | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | schema_controle ; 1 lecture(s) ; 20 éléments/atomes | non |
| 11HH(MYRRHOPHORES)83\|en | S19 | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+7 éléments/atomes | non |
| 11HH(PERPETUA & FELICITAS)61\|en | S4 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 12A913\|fr | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 25FF24(MUSK-DEER)\|fr | S20 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 25G3(POPLAR)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 31A35\|en | S16 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 31AA25433\|fr | S2 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 41B123\|fr | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 41C6122\|fr | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 42D119\|fr | S0 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 43C21\|fr | S0 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 43C751\|en | S7 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 44BB195\|fr | S21 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 71B23\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 71C1321\|fr | S6 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71E13852\|fr | S10 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 18 éléments/atomes | non |
| 71E31211\|fr | S16 | schema_controle ; 2 lecture(s) ; 16+15 éléments/atomes | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | non |
| 71H751\|en | S6 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71O952\|en | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 71P34\|fr | S4 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71U432\|fr | S6 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 71Y2(Eccles. 1:4)\|en | S16 | schema_controle ; 2 lecture(s) ; 12+11 éléments/atomes | schema_controle ; 2 lecture(s) ; 12+11 éléments/atomes | non |
| 73B691\|fr | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73D82(FOOTPRINTS OF CHRIST)\|en | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73D82(NAILS)\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 83(OVID, Metamorphoses II:90-110)\|en | S0 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 83(OVID, Metamorphoses III:638-691)\|en | S5 | schema_controle ; 2 lecture(s) ; 11+9 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 92B29121\|fr | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 92M136\|fr | S2 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 96B431\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 97D3\|en | S15 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 98B(AQUILIUS, M'.)8\|fr | S13 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 98B(CROESUS)51\|en | S6 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 98B(PAETUS)8\|en | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 98B(SABINUS, J.)61\|fr | S6 | schema_controle ; 1 lecture(s) ; 31 éléments/atomes | schema_controle ; 1 lecture(s) ; 30 éléments/atomes | non |
| 98C(SPARTAN WOMEN)4\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne U -> colonne V) |
|---|---|---|
| absente / possession_parente | 3 | possession_parente -> absente : 3 |
| absente / ellipse | 2 | absente -> ellipse : 2 |
| absente / enumeration | 2 | absente -> enumeration : 1; enumeration -> absente : 1 |
| absente / subdivision | 2 | absente -> subdivision : 2 |
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne U -> colonne V) |
|---|---|---|
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne U -> colonne V) |
|---|---|---|
| absente / possession_parente | 3 | possession_parente -> absente : 3 |
| absente / ellipse | 2 | absente -> ellipse : 2 |
| absente / enumeration | 2 | absente -> enumeration : 1; enumeration -> absente : 1 |
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne U -> colonne V) |
|---|---|---|
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 57 | 57 | 100 |
| avec marque | 56 | 56 | 100 |

Unités concernées par la clé de notation : 4. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

Aucune.

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11H(COSMAS & DAMIAN)35\|en | COSMAS & DAMIAN | non | non | U : [[["COSMAS"], ["DAMIAN", "DAMIANUS"]]] ; V : [[["COSMAS"], ["DAMIAN", "DAMIANUS"]]] | U : [["COSMAS", "DAMIAN"]] ; V : [["COSMAS", "DAMIAN"]] |
| 11HH(PERPETUA & FELICITAS)61\|en | PERPETUA & FELICITAS | non | non | U : [[["PERPETUA"], ["FELICITAS"]]] ; V : [[["PERPETUA"], ["FELICITAS"]]] | U : [["PERPETUA", "FELICITAS"]] ; V : [["PERPETUA", "FELICITAS"]] |
| 98B(AQUILIUS, M'.)8\|fr | AQUILIUS, M'. | non | non | U : [[["AQUILIUS", "MOENIUS AQUILIUS"]]] ; V : [[["AQUILIUS M'.", "MOENIUS AQUILIUS"]]] | U : [["AQUILIUS"]] ; V : [["AQUILIUS M'."]] |
| 98B(SABINUS, J.)61\|fr | SABINUS, J. | non | non | U : [[["JULIUS SABINUS"], ["VESPASIEN"], ["EPONINE"]]] ; V : [[["SABINUS J.", "JULIUS SABINUS"], ["VESPASIEN"], ["EPONINE"]]] | U : [[]] ; V : [["SABINUS J."]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. U / V | appariées | non app. U / V | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 4 | 3 / 6 | 3 | 0 / 3 | 0,438 | [0,125 ; 1,000] | 0,318 | [0,000 ; 0,636] | n.d. | n.d. | 1 / 4 | 1 / 4 |
| strate | 96 | 133 / 131 | 129 | 4 / 2 | 0,943 | [0,901 ; 0,978] | 0,951 | [0,909 ; 0,989] | 0,905 | 0,740 | 56 / 96 | 56 / 96 |

Accord brut de la fonction, avec D8 : F11 : 50,0 % ; strate : 94,8 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. U / V | appariées | non app. U / V | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 57 | 83 / 82 | 81 | 2 / 1 | 0,961 | [0,912 ; 1,000] | 0,969 | [0,923 ; 1,000] | 0,942 | 0,791 | 35 / 57 | 35 / 57 |
| fr | 43 | 53 / 55 | 51 | 2 / 4 | 0,865 | [0,745 ; 0,956] | 0,857 | [0,720 ; 0,966] | 0,863 | 0,656 | 22 / 43 | 22 / 43 |

Accord brut de la fonction, avec D8 : en : 96,4 % ; fr : 87,7 %.

