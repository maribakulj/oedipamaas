# Accord entre annotateurs annotateur_I et J, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,937 [0,885 ; 0,976] ; sans D8 : 0,944 [0,889 ; 0,989] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 141 | 94,3 % | 0,937 | [0,885 ; 0,976] | oui | oui |
| sans D8 | 121 | 95,0 % | 0,944 | [0,889 ; 0,989] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | annotateur_I | J |
|---|---|---|
| constructions | 136 | 139 |
| appariées | 134 | 134 |
| non appariées | 2 | 5 |

Parmi les 134 appariées, 125 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 141 | 94,3 % | 0,937 | [0,885 ; 0,976] |
| avec D8 | recouvrement non vide | 141 | 95,0 % | 0,945 | [0,896 ; 0,983] |
| sans D8 | ensembles égaux | 121 | 95,0 % | 0,944 | [0,889 ; 0,989] |
| sans D8 | recouvrement non vide | 121 | 95,9 % | 0,954 | [0,901 ; 0,991] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées annotateur_I | non appariées J | accords de fonction |
|---|---|---|---|---|---|
| D1 | 40 | 40 | 0 | 0 | 39 |
| D2 | 19 | 19 | 0 | 0 | 19 |
| D3 | 6 | 5 | 1 | 0 | 5 |
| D4 | 15 | 15 | 0 | 0 | 15 |
| D5 | 2 | 2 | 0 | 0 | 2 |
| D6 | 7 | 7 | 0 | 0 | 7 |
| D7 | 2 | 1 | 1 | 0 | 1 |
| D8 | 20 | 18 | 0 | 2 | 18 |
| D9 | 19 | 19 | 0 | 0 | 19 |
| D10 | 1 | 1 | 0 | 0 | 1 |
| D11 | 3 | 3 | 0 | 0 | 3 |
| D12 | 2 | 2 | 0 | 0 | 2 |
| D13 | 5 | 2 | 0 | 3 | 2 |

Matrice de confusion de la fonction, avec D8 (lignes annotateur_I, colonnes J) ; `+` joint les fonctions d'un `choix` :

| annotateur_I \ J | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |
| 2 autre |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  |  | 4 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 deux_points_aspects |  |  |  | 19 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 ellipse |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 enumeration |  |  |  |  |  | 20 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration+epithetes_coordonnees |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |
| 8 epithetes_coordonnees |  |  |  |  |  |  |  | 6 |  |  |  |  |  |  |  |  |  |  |  |
| 9 exclusion |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |
| 10 genre | 1 |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |
| 11 numeral |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |
| 12 possession_parente |  |  |  |  |  |  |  |  |  |  |  | 15 |  |  |  |  |  |  |  |
| 13 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  | 7 |  |  |  |  |  |  |
| 14 relation_personnage_objet | 1 |  |  |  |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |
| 15 relation_personnages |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 19 |  |  |  |  |
| 16 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |
| 17 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |
| 18 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 18 |  |
| 19 variante_alternative |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 8 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. annotateur_I | non app. J | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 134 | 2 | 5 | 0,937 | 0,944 |
| sans_mots_vides | 134 | 2 | 5 | 0,937 | 0,944 |
| seuil_jaccard_0.5 | 133 | 3 | 6 | 0,922 | 0,927 |
| etendue_seule_(alignement_v1) | 134 | 2 | 5 | 0,921 | 0,926 |

Précisions (paires de même fonction dont un côté porte une précision) : 67 paires, accord brut 98,5 %, κ 0,983.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 99,0 % | 0,970 | [0,891 ; 1,000] |
| multiensemble des classes égal | 100 | 97,0 % | 0,917 | [0,810 ; 1,000] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 19 |  |  |
| representable_equivalente | 1 | 79 |  |
| representable_seulement_plus_forte |  |  | 1 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,490 ; accord brut = 98,0 % (100 unités). Matrice (lignes annotateur_I, colonnes J) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 97 | 1 |
| intrinseque | 1 | 1 |

Unités en désaccord : `31AA2363|fr` (annotateur_I intrinseque, 2 lect. ; J aucune, 1 lect.); `95A(ANCHISES)4|en` (annotateur_I aucune, 1 lect. ; J intrinseque, 2 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 57 / 100 | 57,0 % | 0 | 57,0 % |
| avec marque difference/non_distinctif | 53 / 100 | 53,0 % | 0 | 53,0 % |
| nom : ensemble trié de toutes les clés | 57 / 100 | 57,0 % | 0 | 57,0 % |
| témoin : sans conversion E7 (normalisation v1) | 57 / 100 | 57,0 % |  | n.d. |

## 5. Confiance (lignes annotateur_I, colonnes J)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 33 | 2 |  |
| moyenne | 31 | 25 | 3 |
| basse |  | 4 | 2 |

Accord brut 60,0 % ; κ 0,322 ; annotateur_I plus confiant : 5 ; J plus confiant : 35.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 8 | 6/6 | 8/8 | 8/8 | 8/8 | 5/8 | 4/8 | 0 |
| S1 | 9 | 17/20 | 7/9 | 9/9 | 8/9 | 5/9 | 6/9 | 5 |
| S2 | 4 | 4/4 | 4/4 | 4/4 | 4/4 | 3/4 | 2/4 | 0 |
| S3 | 4 | 11/11 | 4/4 | 4/4 | 4/4 | 3/4 | 2/4 | 0 |
| S4 | 4 | 7/7 | 4/4 | 4/4 | 4/4 | 0/4 | 1/4 | 0 |
| S5 | 6 | 5/5 | 6/6 | 6/6 | 6/6 | 4/6 | 5/6 | 0 |
| S6 | 9 | 11/12 | 8/9 | 9/9 | 9/9 | 7/9 | 6/9 | 1 |
| S7 | 8 | 15/15 | 8/8 | 8/8 | 8/8 | 4/8 | 3/8 | 0 |
| S8 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S9 | 5 | 6/7 | 4/5 | 5/5 | 5/5 | 1/5 | 5/5 | 1 |
| S11 | 1 | 3/3 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S12 | 1 | 2/2 | 1/1 | 1/1 | 1/1 | 1/1 | 0/1 | 0 |
| S13 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S14 | 6 | 9/9 | 6/6 | 6/6 | 6/6 | 5/6 | 5/6 | 0 |
| S15 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 0/2 | 1/2 | 0 |
| S16 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 0/2 | 1/2 | 0 |
| S17 | 5 | 1/1 | 5/5 | 5/5 | 5/5 | 4/5 | 3/5 | 0 |
| S18 | 5 | 4/4 | 5/5 | 5/5 | 5/5 | 3/5 | 3/5 | 0 |
| S19 | 3 | 7/8 | 2/3 | 3/3 | 3/3 | 1/3 | 2/3 | 1 |
| S20 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 2/2 | 0/2 | 0 |
| S21 | 7 | 3/4 | 6/7 | 6/7 | 7/7 | 4/7 | 5/7 | 2 |
| S22 | 4 | 1/2 | 3/4 | 4/4 | 3/4 | 3/4 | 2/4 | 3 |
| S23 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 0/1 | 0/1 | 0 |

Désaccords (total 13) par strate : S1 (5), S22 (3), S21 (2), S19 (1), S6 (1), S9 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(GEORGE)66|fr` (strate S6)

Commentaire annotateur_I : D3 relevé (« avec » + objet, 3.5 renvoie à 3.6) mais Φ écrit l'instrument comme rôle (le langage l'a), non comme relation lex:avec : le guid…

Commentaire J : Une seule figure : pas de D2 ; « avec des onglets » introduit l'instrument du verbe : pas de D3 (« avec » régi par l'événement) : le guide n…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (construction sans correspondante chez J ; D3) | c2 [relation_personnage_objet] « St Georges est déchiré avec des onglets de fer » | absente |

### `11H(PETER CANISIUS)13|en` (strate S9)

Commentaire annotateur_I : Le « ~ » de « specific aspects ~ X » est écrit par un theme (sujet : le saint ; aspect : le concept « specific aspects »), non distinctif ca…

Commentaire J : D5 meme_figure : « male saint » reprend X (4.9), un seul référent ; « St. » et « male saint » donnent le même type saint (un seul élément, d…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_I ; D8) [D8] | absente | c1 [subdivision] « specific aspects ~ St. Peter Canisius - male saint as founde… » |

### `11H(PETER)131|fr` (strate S19)

Commentaire annotateur_I : Deux « ~ » = deux theme. Les termes de l'énumération sont des noms d'action à complément : j'écris une disjonction de deux groupes (événemen…

Commentaire J : Deux « ~ » : un D9 à deux précisions (4.3). Écriture littérale : le premier lie les aspects à la personne (comme le parent) ; le second lie…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_I ; D8) [D8] | absente | c1 [subdivision] « aspects spécifiques ~ St Pierre - saint ~ consécration d'un… » |

### `29|fr` (strate S1)

Commentaire annotateur_I : Doute net. La liste mêle une chose (« surréalités »), un genre (« représentations surréalistes ») et un adjectif (« fantastiques »). Fonctio…

Commentaire J : Pas de D7 : les enfants (29A-29D : animaux ou objets agissant comme des humains, formes naturelles interprétées) montrent que « représentati…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (construction sans correspondante chez J ; D7) | c2 [genre] « représentations surréalistes » | absente |
| fonction (construction sans correspondante chez annotateur_I ; D13) | absente | c2 [ellipse] « fantastiques » |

### `31AA2363|fr` (strate S22)

Commentaire annotateur_I : Deux états coordonnés d'une figure : qualités conjointes (3.12) ou postures alternatives (3.1) ? Aucune source n'exclut l'une : pas d'enfant…

Commentaire J : Lettres doublées : pas de construction pour « - AA - » (4.10). Deux parents : 31A2363 (la posture) et 31AA236 (figure féminine couchée) : to…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (D1) | c1 [epithetes_coordonnees+enumeration] « couché sur un flanc, étendu » | c1 [epithetes_coordonnees] « couché sur un flanc, étendu » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `47C5|en` (strate S1)

Commentaire annotateur_I : « etc. » : liste ouverte, non relevé (pas dans la liste des déclencheurs ; le D13 « and others » du 3.1 n'est pas décrit pour « etc. »). « (…

Commentaire J : « (industrial processes) » : glose en nom commun, sans « or » : pas de construction ; propriété de l'événement, non distinctive (parent « in…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_I ; D13) | absente | c2 [ellipse] « etc. » |

### `91B1119|fr` (strate S21)

Commentaire annotateur_I : « (histoire de) » : gabarit. Le lien entre la progéniture et Saturne n'est pas dit (pas de « de Saturne » ici, contrairement à 91B1329) : no…

Commentaire J : Doutes : (1) « progéniture, compagnon(s), suite » lu comme mot de rubrique (theme), faute de relation dite (5.8) ; (2) « etc. » relevé comme…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_I ; D13) | absente | c2 [ellipse] « etc. » |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `92L71|en` (strate S15)

Commentaire annotateur_I : Règle du 4.5 : la lecture résiduelle s'écrit si une source la suggère (la sœur « single named centaurs »), et ne remplace la générale que si…

Commentaire J : Règle v1 : « (in general) » = classe générale. La lecture résiduelle (sauf 92L72, centaures nommés) est suggérée par la sœur, mais aucune so…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| precision (residuel) | residuel~alt{autres,en_general} | residuel=en_general ; residuel~alt{autres,en_general} |

### `95A(ANCHISES)4|en` (strate S1)

Commentaire annotateur_I : Ellipse tete_seule (comme « old men and women ») : les adjectifs portent sur les deux noms (écartée la portée étroite par la sœur 5). « acti…

Commentaire J : Portée des adjectifs (D13 tete_seule, 3.11) : sur « activities » seulement, ou sur les deux noms. Aucune source n'exclut la seconde (la sœur…

| dimension | valeur annotateur_I | valeur J |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | annotateur_I | J | formes différentes |
|---|---|---|---|---|
| 11C14\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(BERNARD)\|en | S4 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 11H(BLAISE)1\|fr | S4 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(GEORGE)66\|fr | S6 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(IGNATIUS)\|en | S4 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(LEO THE GREAT)1\|fr | S19 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(PETER CANISIUS)13\|en | S9 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(PETER)131\|fr | S19 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11H(ZENO)32\|en | S2 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11HH(PETRONILLA)82\|en | S8 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11P32\|fr | S3 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 23T22\|en | S21 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25FF39(WRYNECK)\|en | S14 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 26C114\|en | S16 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 29\|fr | S1 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 31AA2363\|fr | S22 | schema_controle ; 2 lecture(s) ; 6+6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 32A11\|fr | S17 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 41C642\|fr | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 44G3191\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 46E61\|fr | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 47C5\|en | S1 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 48C8543\|en | S0 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 48CC73512\|en | S1 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 71E325\|fr | S9 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71F215\|fr | S7 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 71F21865\|en | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71H1531\|fr | S0 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | non |
| 73D431\|fr | S16 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 73D682\|en | S5 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73D82(COCK ON COLUMN)\|en | S23 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 73F29221\|fr | S4 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | non |
| 83(OVID, Metamorphoses II:496-507)\|en | S5 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 91B1119\|fr | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 92B1121\|en | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 92C5911\|fr | S18 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 92L71\|en | S15 | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | schema_controle ; 2 lecture(s) ; 1+2 éléments/atomes | non |
| 92LL714112\|en | S15 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 94B161\|en | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 95A(ANCHISES)4\|en | S1 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 2 lecture(s) ; 4+6 éléments/atomes | non |
| 97F\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 98B(ALEXANDER THE GREAT)514\|fr | S7 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 98B(PYTHAGORAS)8\|en | S13 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 98C(CAMMA)7\|en | S13 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_I -> colonne J) |
|---|---|---|
| absente / ellipse | 3 | absente -> ellipse : 3 |
| absente / subdivision | 2 | absente -> subdivision : 2 |
| absente / genre | 1 | genre -> absente : 1 |
| absente / relation_personnage_objet | 1 | relation_personnage_objet -> absente : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_I -> colonne J) |
|---|---|---|
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_I -> colonne J) |
|---|---|---|
| absente / ellipse | 3 | absente -> ellipse : 3 |
| absente / genre | 1 | genre -> absente : 1 |
| absente / relation_personnage_objet | 1 | relation_personnage_objet -> absente : 1 |
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_I -> colonne J) |
|---|---|---|
| enumeration+epithetes_coordonnees / epithetes_coordonnees | 1 | enumeration+epithetes_coordonnees -> epithetes_coordonnees : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 57 | 57 | 100 |
| avec marque | 53 | 53 | 100 |

Unités concernées par la clé de notation : 1. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 98B(GRACCHUS, TIB. S.)3\|en | GRACCHUS, TIB. S. | oui | oui | annotateur_I : [[["GRACCHUS TIB. S.", "TIBERIUS SEMPRONIUS GRACCHUS"]]] ; J : [[["GRACCHUS TIB. S.", "TIBERIUS SEMPRONIUS GRACCHUS"]]] | annotateur_I : [["GRACCHUS TIB. S."]] ; J : [["GRACCHUS TIB. S."]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

Aucune.

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. annotateur_I / J | appariées | non app. annotateur_I / J | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 4 | 4 / 4 | 4 | 0 / 0 | 1,000 | [1,000 ; 1,000] | 1,000 | [1,000 ; 1,000] | n.d. | n.d. | 2 / 4 | 2 / 4 |
| strate | 96 | 132 / 135 | 130 | 2 / 5 | 0,935 | [0,886 ; 0,976] | 0,943 | [0,887 ; 0,990] | 0,969 | 0,489 | 55 / 96 | 55 / 96 |

Accord brut de la fonction, avec D8 : F11 : 100,0 % ; strate : 94,2 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. annotateur_I / J | appariées | non app. annotateur_I / J | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 50 | 69 / 71 | 69 | 0 / 2 | 0,969 | [0,923 ; 1,000] | 0,981 | [0,936 ; 1,000] | 1,000 | 0,658 | 27 / 50 | 27 / 50 |
| fr | 50 | 67 / 68 | 65 | 2 / 3 | 0,904 | [0,820 ; 0,981] | 0,907 | [0,813 ; 0,983] | 0,923 | 0,000 | 30 / 50 | 30 / 50 |

Accord brut de la fonction, avec D8 : en : 97,2 % ; fr : 91,4 %.

