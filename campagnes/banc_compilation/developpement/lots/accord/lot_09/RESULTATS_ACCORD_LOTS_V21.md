# Accord entre annotateurs W et X, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,921 [0,874 ; 0,963] ; sans D8 : 0,906 [0,849 ; 0,955] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 139 | 92,8 % | 0,921 | [0,874 ; 0,963] | oui | oui |
| sans D8 | 117 | 91,5 % | 0,906 | [0,849 ; 0,955] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | W | X |
|---|---|---|
| constructions | 138 | 135 |
| appariées | 134 | 134 |
| non appariées | 4 | 1 |

Parmi les 134 appariées, 126 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 139 | 92,8 % | 0,921 | [0,874 ; 0,963] |
| avec D8 | recouvrement non vide | 139 | 93,5 % | 0,929 | [0,885 ; 0,969] |
| sans D8 | ensembles égaux | 117 | 91,5 % | 0,906 | [0,849 ; 0,955] |
| sans D8 | recouvrement non vide | 117 | 92,3 % | 0,915 | [0,862 ; 0,963] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées W | non appariées X | accords de fonction |
|---|---|---|---|---|---|
| D1 | 42 | 42 | 0 | 0 | 37 |
| D2 | 15 | 14 | 1 | 0 | 14 |
| D3 | 2 | 2 | 0 | 0 | 2 |
| D4 | 9 | 8 | 0 | 1 | 8 |
| D5 | 4 | 4 | 0 | 0 | 4 |
| D6 | 8 | 8 | 0 | 0 | 8 |
| D7 | 5 | 5 | 0 | 0 | 5 |
| D8 | 22 | 22 | 0 | 0 | 22 |
| D9 | 19 | 19 | 0 | 0 | 19 |
| D10 | 4 | 4 | 0 | 0 | 4 |
| D11 | 2 | 2 | 0 | 0 | 2 |
| D12 | 3 | 3 | 0 | 0 | 3 |
| D13 | 4 | 1 | 3 | 0 | 1 |

Matrice de confusion de la fonction, avec D8 (lignes W, colonnes X) ; `+` joint les fonctions d'un `choix` :

| W \ X | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |
| 2 autre |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  |  | 10 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites+enumeration |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 19 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse | 3 |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration |  | 1 |  | 1 |  |  | 13 |  |  |  |  |  |  |  |  |  |  |  |  |
| 8 epithetes_coordonnees |  |  |  |  |  |  |  | 7 |  |  |  |  |  |  |  |  |  |  |  |
| 9 exclusion |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |  |  |  |
| 10 genre |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |  |  |  |  |
| 11 numeral |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |
| 12 possession_parente |  |  |  |  |  |  |  |  |  |  |  | 8 |  |  |  |  |  |  |  |
| 13 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  | 8 |  |  |  |  |  |  |
| 14 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |
| 15 relation_personnages | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  | 14 |  |  |  |  |
| 16 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |
| 17 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |
| 18 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 22 |  |
| 19 variante_alternative |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  | 5 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. W | non app. X | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 134 | 4 | 1 | 0,921 | 0,906 |
| sans_mots_vides | 134 | 4 | 1 | 0,921 | 0,906 |
| seuil_jaccard_0.5 | 132 | 6 | 3 | 0,891 | 0,871 |
| etendue_seule_(alignement_v1) | 134 | 4 | 1 | 0,921 | 0,906 |

Précisions (paires de même fonction dont un côté porte une précision) : 83 paires, accord brut 95,2 %, κ 0,945.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 99,0 % | 0,977 | [0,921 ; 1,000] |
| multiensemble des classes égal | 100 | 96,0 % | 0,916 | [0,829 ; 0,980] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 26 |  |  |
| representable_equivalente | 1 | 70 |  |
| representable_seulement_plus_forte |  |  | 3 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,481 ; accord brut = 96,0 % (100 unités). Matrice (lignes W, colonnes X) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 94 | 3 |
| intrinseque | 1 | 2 |

Unités en désaccord : `12H13(RAMA)61|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `12L13(THOR)|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `73F2721|en` (W aucune, 1 lect. ; X intrinseque, 2 lect.); `73F2921|en` (W intrinseque, 2 lect. ; X aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 60 / 100 | 60,0 % | 0 | 60,0 % |
| avec marque difference/non_distinctif | 54 / 100 | 54,0 % | 0 | 54,0 % |
| nom : ensemble trié de toutes les clés | 60 / 100 | 60,0 % | 0 | 60,0 % |
| témoin : sans conversion E7 (normalisation v1) | 59 / 100 | 59,0 % |  | n.d. |

## 5. Confiance (lignes W, colonnes X)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 28 | 6 |  |
| moyenne | 9 | 46 | 1 |
| basse |  | 10 |  |

Accord brut 74,0 % ; κ 0,506 ; W plus confiant : 7 ; X plus confiant : 19.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 6 | 2/3 | 5/6 | 6/6 | 5/6 | 3/6 | 3/6 | 3 |
| S1 | 4 | 5/6 | 3/4 | 4/4 | 4/4 | 1/4 | 3/4 | 1 |
| S2 | 2 | 6/6 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S3 | 5 | 10/11 | 4/5 | 5/5 | 5/5 | 3/5 | 5/5 | 1 |
| S4 | 3 | 10/10 | 3/3 | 3/3 | 3/3 | 1/3 | 1/3 | 0 |
| S5 | 6 | 10/11 | 5/6 | 6/6 | 6/6 | 2/6 | 4/6 | 1 |
| S6 | 4 | 8/8 | 4/4 | 4/4 | 4/4 | 3/4 | 3/4 | 0 |
| S7 | 5 | 6/7 | 4/5 | 4/5 | 4/5 | 3/5 | 3/5 | 3 |
| S8 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S9 | 7 | 11/11 | 7/7 | 7/7 | 7/7 | 4/7 | 5/7 | 0 |
| S10 | 4 | 6/6 | 4/4 | 4/4 | 4/4 | 3/4 | 3/4 | 0 |
| S11 | 4 | 8/10 | 2/4 | 4/4 | 4/4 | 1/4 | 3/4 | 2 |
| S12 | 3 | 6/6 | 3/3 | 3/3 | 3/3 | 2/3 | 3/3 | 0 |
| S13 | 2 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 2/2 | 2 |
| S14 | 9 | 9/9 | 9/9 | 9/9 | 9/9 | 9/9 | 9/9 | 0 |
| S15 | 3 | 4/4 | 3/3 | 3/3 | 3/3 | 1/3 | 3/3 | 0 |
| S16 | 3 | 4/4 | 3/3 | 3/3 | 3/3 | 1/3 | 2/3 | 0 |
| S17 | 9 | 2/3 | 8/9 | 9/9 | 9/9 | 8/9 | 8/9 | 1 |
| S18 | 4 | 3/3 | 4/4 | 4/4 | 4/4 | 4/4 | 2/4 | 0 |
| S19 | 3 | 5/6 | 2/3 | 3/3 | 3/3 | 1/3 | 2/3 | 1 |
| S20 | 1 | 2/2 | 1/1 | 1/1 | 1/1 | 0/1 | 0/1 | 0 |
| S21 | 7 | 3/4 | 6/7 | 7/7 | 6/7 | 5/7 | 3/7 | 3 |
| S22 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S23 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |

Désaccords (total 18) par strate : S0 (3), S21 (3), S7 (3), S11 (2), S13 (2), S1 (1), S17 (1), S19 (1), S3 (1), S5 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(ALL SAINTS)69|fr` (strate S19)

Commentaire W : Doutes : (1) « Tous Saints, tous les saints … » : apposition d'un nom et de sa glose (comme « Hypéride, l'orateur »), non D1. (2) « etc. » :…

Commentaire X : D8, D1 (martyrs, confesseurs, ermites). « etc. » : aucune fonction du guide (omis de Φ, signalé). « tous » : quantification (L8). « corps du…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « etc. » | absente |

### `11H(RAYMUND)|en` (strate S7)

Commentaire W : Doute : « of the Mercedarians » (un ordre) n'est ni une chose ni un lieu ; je le traite comme une relation lex:of sans D4, le complément n'é…

Commentaire X : D1 épithètes coordonnées (conjonction de types sur un référent) et D4 (« founder of the Mercedarians »). « Dominican » propriété ; « of Penn…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez W ; D4) | absente | c2 [possession_parente] « founder of the Mercedarians » |

### `11I62(GOG & MAGOG)5|en` (strate S3)

Commentaire W : Doutes : (1) la notation porte « GOG & MAGOG » (groupe nommé, 5.3 ?) : je lis deux individus (le libellé les coordonne, « persons » est au p…

Commentaire X : Comme 11I62(JOSEPH)5, avec deux noms : D1 coprésence en plus. Le motif cle_nom refuse « GOG & MAGOG » (« & ») : écrit GOG et MAGOG sur deux…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c4 [variante_alternative] « legendary/historical » | c4 [enumeration] « legendary/historical » |

### `11I62(JOSEPH)5|en` (strate S11)

Commentaire W : « addition », « life-story » : mots de rubrique (4.9), donc un theme (L1). « legendary/historical » : « / » lu comme et/ou, une disjonction.…

Commentaire X : D8, D10 (hors_contexte, non distinctif car répété du parent), D1 « legendary/historical » (énumération). « addition to life-story » : mots d…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « legendary/historical » | c3 [enumeration] « legendary/historical » |

### `11I72(JUDAS ISCARIOT)5|fr` (strate S11)

Commentaire W : « adjonctions », « vie » : mots de rubrique (4.9), donc un theme (L1). « / » lu comme et/ou : disjonction. Exclusion reprise du parent. Clés…

Commentaire X : Même structure que 11I62(JOSEPH)5 : D8, D10 (hors_contexte, non distinctif car répété du parent), D1 énumération. « adjonctions … à la vie »…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « légendaires/historiques » | c3 [enumeration] « légendaires/historiques » |

### `12H13(RAMA)61|en` (strate S13)

Commentaire W : Doute de rattachement : « in the forest » peut porter sur Rama ou sur l'exil ; les mots-clés ne tranchent pas. J'attache les deux complément…

Commentaire X : D8 seul : « in exile », « in the forest » : cadres sans verbe (relations). Rattachement de « in the forest » : à Rama, ou à l'exil ; aucune…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `12L13(THOR)|en` (strate S0)

Commentaire W : « of » suivi d'une notion : pas de D4, une relation lex:of (3.7). Énumération (les deux mots-clés sont séparés) : un seul domaine suffit ; u…

Commentaire X : « god of war and thunder » : deux notions coordonnées sous un même « of ». Les mots-clés séparés suggèrent l'énumération (union) ; le sens c…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration] « war and thunder » | c1 [enumeration+coordination_entites] « war and thunder » |
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `33C3211|fr` (strate S5)

Commentaire W : Doutes : (1) synonymes par le mot-clé « andouille » seul ; « pantalon » (qui n'est pas un terme) fait hésiter sur « aucun autre ». (2) D2 do…

Commentaire X : Trois termes séparés par « ; » : synonymes (mot-clé « andouille » seul). Chaque terme est un seul type composé (5.2) : « entre femmes … pour…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D2) | c2 [relation_personnages] « rivalité entre femmes pour l'amour d'un homme » | absente |

### `46B51|fr` (strate S17)

Commentaire W : Portée de « monétaire » : l'autre langue (un seul terme « dealing in money ») la fait porter sur les deux termes ; D13 tete_seule restitué.…

Commentaire X : D1 « , » : synonymes, par l'autre langue (« dealing in money » : un seul terme). Même Φ qu'une énumération : une union sur un référent (chaq…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c2 [ellipse] « transaction » | absente |

### `71L3234|fr` (strate S4)

Commentaire W : Doutes : (1) « torturés et mis à mort » : un D1 d'une fonction qu'aucune de la liste ne décrit (conjonction d'événements) : autre ; à signal…

Commentaire X : D1 (coprésence en désignation d'épisode : parent = histoire), D1 `autre` (trois participes), D2 (« amenés devant Nabuchodonosor »). « toutes…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `73F2721|en` (strate S21)

Commentaire W : Doute : « preaching (and baptizing) » peut être lu (a) comme une énumération (l'un ou l'autre suffit), (b) comme les deux ensemble, (c) comm…

Commentaire X : Deux actions d'une même figure : la parenthèse « (and baptizing) » peut marquer le facultatif (non listé au 5.9) ou une conjonction ; aucune…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (D1) | c1 [enumeration] « preaching (and baptizing) » | c1 [autre] « preaching (and baptizing) » |
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `73F2921|en` (strate S7)

Commentaire W : « in Andrapolis » se rattache au mariage ou à la fille : aucune source n'exclut l'un (les enfants répètent le libellé ; les mots-clés ne dis…

Commentaire X : D4 (« 's »). « story » est un mot de rubrique (4.9) : theme (L1). « wedding of » + une seule figure : pas de D2. Rôle de la fille : patient…

| dimension | valeur W | valeur X |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |
| ambiguite | intrinseque | aucune |

### `83(OVID, Metamorphoses V:107-148)|en` (strate S3)

Commentaire W : Doutes : (1) « The fight: » nom de scène sans rôle que le libellé ne dit pas : les figures ne sont pas liées à l'événement. (2) « others » :…

Commentaire X : D9 (catégorie : nom de scène + description), D1 (coprésence, désignation d'épisode : parent = recueil), D13 « others » (tête élidée, restitu…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |
| precision (ellipse) | ellipse=autre | ellipse=tete_elidee |

### `92L7213|fr` (strate S1)

Commentaire W : L'anglais de la feuille (« most important deeds ») ne correspond pas au français (feuille incohérente) : je lis le français. Portée des adje…

Commentaire X : D1 « activités et relations » (énumération) et D1 « non-agressives, amicales ou neutres » (alternative). Les mots « activités », « relations…

| dimension | valeur W | valeur X |
|---|---|---|
| fonction (construction sans correspondante chez X ; D13) | c3 [ellipse] « activités » | absente |

### `94I84|fr` (strate S5)

Commentaire W : Doutes : (1) le « ; » sépare une proposition (« Minerve intervient ») et un groupe nominal : pas de même nature, donc pas de D1 (2.1) ; Φ le…

Commentaire X : « ; » sépare une proposition verbale et un nom d'action : pas de même nature, donc pas de D1 (doute). D1 « et » : coordination_entites, dési…

| dimension | valeur W | valeur X |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | W | X | formes différentes |
|---|---|---|---|---|
| 11H(ALL SAINTS)69\|fr | S19 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(FRANCIS)\|en | S1 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(JOHN)1\|en | S19 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(MARTIAL)59\|fr | S1 | schema_controle ; 2 lecture(s) ; 7+8 éléments/atomes | schema_controle ; 2 lecture(s) ; 7+6 éléments/atomes | non |
| 11H(NORBERT)\|fr | S5 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(RAYMUND)\|en | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(SIMEON STYLITES)13\|en | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11I62(GOG & MAGOG)5\|en | S3 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 19 éléments/atomes | non |
| 11I62(JOSEPH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11I72(JUDAS ISCARIOT)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11QQ140\|en | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 12F2123(TAUROBOLIA)\|en | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 12F92(SAECULARES LUDI)\|en | S3 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 12H13(RAMA)61\|en | S13 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+5 éléments/atomes | non |
| 12L13(THOR)\|en | S0 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 2 lecture(s) ; 4+7 éléments/atomes | non |
| 12S72\|en | S11 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 23F\|fr | S12 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 23R31\|en | S16 | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+4 éléments/atomes | non |
| 31A32\|en | S16 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 31AA3332\|fr | S22 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 31AA4512\|en | S22 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 31E23331\|fr | S0 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 33C3211\|fr | S5 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 46B51\|fr | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 47B1823\|fr | S15 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48C8548\|fr | S15 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 71H15211\|fr | S6 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71L3234\|fr | S4 | schema_controle ; 1 lecture(s) ; 20 éléments/atomes | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | non |
| 71S412\|fr | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 73F2721\|en | S21 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 2 lecture(s) ; 5+3 éléments/atomes | non |
| 73F2921\|en | S7 | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 92G47\|en | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 92L7213\|fr | S1 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 94D211\|en | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 94G6\|en | S5 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 94I84\|fr | S5 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 94L4114\|fr | S2 | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | non |
| 95B(POLYXENA)7\|en | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 98B(BRUTUS, L.J.)68\|fr | S4 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 98B(VESPASIAN)7\|fr | S20 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| absente / ellipse | 3 | ellipse -> absente : 3 |
| enumeration / variante_alternative | 3 | variante_alternative -> enumeration : 3 |
| absente / possession_parente | 1 | absente -> possession_parente : 1 |
| absente / relation_personnages | 1 | relation_personnages -> absente : 1 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| coordination_entites+enumeration / enumeration | 1 | enumeration -> coordination_entites+enumeration : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| enumeration / variante_alternative | 3 | variante_alternative -> enumeration : 3 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| coordination_entites+enumeration / enumeration | 1 | enumeration -> coordination_entites+enumeration : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| absente / ellipse | 3 | ellipse -> absente : 3 |
| enumeration / variante_alternative | 3 | variante_alternative -> enumeration : 3 |
| absente / possession_parente | 1 | absente -> possession_parente : 1 |
| absente / relation_personnages | 1 | relation_personnages -> absente : 1 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| coordination_entites+enumeration / enumeration | 1 | enumeration -> coordination_entites+enumeration : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne W -> colonne X) |
|---|---|---|
| enumeration / variante_alternative | 3 | variante_alternative -> enumeration : 3 |
| autre / enumeration | 1 | enumeration -> autre : 1 |
| coordination_entites+enumeration / enumeration | 1 | enumeration -> coordination_entites+enumeration : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 60 | 60 | 100 |
| avec marque | 54 | 54 | 100 |

Unités concernées par la clé de notation : 2. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

Aucune.

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11I62(GOG & MAGOG)5\|en | GOG & MAGOG | non | non | W : [[["GOG"], ["MAGOG"]]] ; X : [[["GOG"], ["MAGOG"]]] | W : [["GOG", "MAGOG"]] ; X : [["GOG", "MAGOG"]] |
| 98B(BRUTUS, L.J.)68\|fr | BRUTUS, L.J. | non | non | W : [[["BRUTUS L.J.", "BRUTUS"], ["ARRUNS"]]] ; X : [[["BRUTUS L.J.", "BRUTUS"], ["ARRUNS"]]] | W : [["BRUTUS L.J.", "BRUTUS"]] ; X : [["BRUTUS L.J.", "BRUTUS"]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. W / X | appariées | non app. W / X | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 4 | 5 / 4 | 4 | 1 / 0 | 0,737 | [0,571 ; 1,000] | 0,737 | [0,571 ; 1,000] | n.d. | n.d. | 2 / 4 | 2 / 4 |
| strate | 96 | 133 / 131 | 130 | 3 / 1 | 0,926 | [0,881 ; 0,966] | 0,912 | [0,857 ; 0,959] | 0,976 | 0,480 | 58 / 96 | 58 / 96 |

Accord brut de la fonction, avec D8 : F11 : 80,0 % ; strate : 93,3 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. W / X | appariées | non app. W / X | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 47 | 68 / 69 | 68 | 0 / 1 | 0,920 | [0,848 ; 0,983] | 0,903 | [0,819 ; 0,979] | 0,947 | 0,293 | 26 / 47 | 26 / 47 |
| fr | 53 | 70 / 66 | 66 | 4 / 0 | 0,922 | [0,851 ; 0,982] | 0,908 | [0,827 ; 0,978] | 1,000 | 1,000 | 34 / 53 | 34 / 53 |

Accord brut de la fonction, avec D8 : en : 92,8 % ; fr : 92,9 %.

