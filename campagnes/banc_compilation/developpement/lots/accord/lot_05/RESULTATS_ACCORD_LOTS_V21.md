# Accord entre annotateurs annotateur_N et O, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,898 [0,853 ; 0,944] ; sans D8 : 0,887 [0,835 ; 0,941] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 160 | 90,6 % | 0,898 | [0,853 ; 0,944] | oui | oui |
| sans D8 | 136 | 89,7 % | 0,887 | [0,835 ; 0,941] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | annotateur_N | O |
|---|---|---|
| constructions | 155 | 155 |
| appariées | 150 | 150 |
| non appariées | 5 | 5 |

Parmi les 150 appariées, 138 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 160 | 90,6 % | 0,898 | [0,853 ; 0,944] |
| avec D8 | recouvrement non vide | 160 | 90,6 % | 0,898 | [0,853 ; 0,944] |
| sans D8 | ensembles égaux | 136 | 89,7 % | 0,887 | [0,835 ; 0,941] |
| sans D8 | recouvrement non vide | 136 | 89,7 % | 0,887 | [0,835 ; 0,941] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées annotateur_N | non appariées O | accords de fonction |
|---|---|---|---|---|---|
| D1 | 41 | 40 | 0 | 1 | 35 |
| D2 | 19 | 17 | 2 | 0 | 17 |
| D3 | 2 | 1 | 1 | 0 | 1 |
| D4 | 16 | 14 | 1 | 1 | 14 |
| D5 | 5 | 5 | 0 | 0 | 5 |
| D6 | 14 | 14 | 0 | 0 | 14 |
| D7 | 6 | 6 | 0 | 0 | 6 |
| D8 | 24 | 23 | 1 | 0 | 23 |
| D9 | 17 | 17 | 0 | 0 | 17 |
| D10 | 4 | 4 | 0 | 0 | 4 |
| D11 | 3 | 3 | 0 | 0 | 3 |
| D12 | 6 | 6 | 0 | 0 | 6 |
| D13 | 3 | 0 | 0 | 3 | 0 |

Matrice de confusion de la fonction, avec D8 (lignes annotateur_N, colonnes O) ; `+` joint les fonctions d'un `choix` :

| annotateur_N \ O | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  | 3 | 1 |  |  |  |  | 1 |  |  |  |  |  |  |  |
| 2 autre |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 coordination_entites+variante_alternative |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 deux_points_aspects |  |  |  |  | 17 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 ellipse |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 enumeration |  |  |  |  |  |  | 14 |  |  |  |  |  |  |  |  |  |  |  | 4 |
| 8 epithetes_coordonnees |  | 1 |  |  |  |  |  | 8 |  |  |  |  |  |  |  |  |  |  |  |
| 9 exclusion |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |  |  |  |
| 10 genre |  |  |  |  |  |  |  |  |  | 6 |  |  |  |  |  |  |  |  |  |
| 11 numeral |  |  |  |  |  |  |  |  |  |  | 6 |  |  |  |  |  |  |  |  |
| 12 possession_parente | 1 |  |  |  |  |  |  |  |  |  |  | 14 |  |  |  |  |  |  |  |
| 13 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  | 14 |  |  |  |  |  |  |
| 14 relation_personnage_objet | 1 |  |  |  |  |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |
| 15 relation_personnages | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  | 17 |  |  |  |  |
| 16 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |
| 17 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 5 |  |  |
| 18 subdivision | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 23 |  |
| 19 variante_alternative |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 7 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. annotateur_N | non app. O | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 150 | 5 | 5 | 0,898 | 0,887 |
| sans_mots_vides | 150 | 5 | 5 | 0,898 | 0,887 |
| seuil_jaccard_0.5 | 149 | 6 | 6 | 0,885 | 0,872 |
| etendue_seule_(alignement_v1) | 151 | 4 | 4 | 0,897 | 0,886 |

Précisions (paires de même fonction dont un côté porte une précision) : 89 paires, accord brut 96,6 %, κ 0,962.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 98,0 % | 0,952 | [0,874 ; 1,000] |
| multiensemble des classes égal | 100 | 95,0 % | 0,889 | [0,787 ; 0,977] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 21 |  |  |
| representable_equivalente | 2 | 72 |  |
| representable_seulement_plus_forte |  |  | 5 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,390 ; accord brut = 97,0 % (100 unités). Matrice (lignes annotateur_N, colonnes O) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 96 |  |
| intrinseque | 3 | 1 |

Unités en désaccord : `11FF4322|fr` (annotateur_N intrinseque, 2 lect. ; O aucune, 1 lect.); `11H(FOURTEEN HOLY HELPERS)13|en` (annotateur_N intrinseque, 2 lect. ; O aucune, 1 lect.); `11H(LIVINUS)119|en` (annotateur_N intrinseque, 3 lect. ; O aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 62 / 100 | 62,0 % | 0 | 62,0 % |
| avec marque difference/non_distinctif | 61 / 100 | 61,0 % | 0 | 61,0 % |
| nom : ensemble trié de toutes les clés | 62 / 100 | 62,0 % | 0 | 62,0 % |
| témoin : sans conversion E7 (normalisation v1) | 62 / 100 | 62,0 % |  | n.d. |

## 5. Confiance (lignes annotateur_N, colonnes O)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 34 | 20 |  |
| moyenne | 2 | 33 | 5 |
| basse |  | 3 | 3 |

Accord brut 70,0 % ; κ 0,480 ; annotateur_N plus confiant : 25 ; O plus confiant : 5.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 4 | 7/11 | 1/4 | 4/4 | 4/4 | 2/4 | 4/4 | 4 |
| S1 | 7 | 10/10 | 7/7 | 7/7 | 7/7 | 6/7 | 5/7 | 0 |
| S2 | 8 | 15/16 | 7/8 | 8/8 | 8/8 | 5/8 | 5/8 | 1 |
| S3 | 3 | 10/11 | 2/3 | 3/3 | 2/3 | 0/3 | 3/3 | 3 |
| S4 | 4 | 9/9 | 4/4 | 4/4 | 4/4 | 3/4 | 2/4 | 0 |
| S5 | 3 | 2/2 | 3/3 | 3/3 | 3/3 | 2/3 | 1/3 | 0 |
| S6 | 5 | 10/12 | 4/5 | 5/5 | 3/5 | 2/5 | 3/5 | 6 |
| S7 | 10 | 13/13 | 10/10 | 10/10 | 10/10 | 8/10 | 8/10 | 0 |
| S8 | 2 | 3/4 | 1/2 | 2/2 | 2/2 | 1/2 | 1/2 | 1 |
| S9 | 4 | 5/5 | 4/4 | 4/4 | 4/4 | 3/4 | 0/4 | 0 |
| S10 | 8 | 12/12 | 8/8 | 8/8 | 8/8 | 5/8 | 7/8 | 0 |
| S11 | 4 | 8/12 | 0/4 | 3/4 | 4/4 | 0/4 | 3/4 | 5 |
| S12 | 2 | 5/6 | 1/2 | 2/2 | 2/2 | 1/2 | 1/2 | 1 |
| S13 | 2 | 5/6 | 1/2 | 2/2 | 2/2 | 0/2 | 1/2 | 1 |
| S14 | 3 | 3/3 | 3/3 | 3/3 | 3/3 | 2/3 | 3/3 | 0 |
| S15 | 1 | 3/3 | 1/1 | 1/1 | 1/1 | 0/1 | 1/1 | 0 |
| S16 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 0 |
| S17 | 2 | 0/0 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 0 |
| S18 | 8 | 3/3 | 8/8 | 7/8 | 8/8 | 5/8 | 7/8 | 1 |
| S19 | 5 | 9/9 | 5/5 | 5/5 | 5/5 | 3/5 | 3/5 | 0 |
| S20 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S21 | 8 | 2/2 | 8/8 | 8/8 | 8/8 | 8/8 | 7/8 | 0 |
| S22 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S23 | 1 | 3/3 | 1/1 | 1/1 | 1/1 | 0/1 | 0/1 | 0 |

Désaccords (total 23) par strate : S6 (6), S11 (5), S0 (4), S3 (3), S12 (1), S13 (1), S18 (1), S2 (1), S8 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11FF4322|fr` (strate S6)

Commentaire annotateur_N : Lettres doublées (4.10) : pas de construction pour « - FF - ». Le libellé dit « à la gauche de Marie » (base) puis « à la droite de Marie »…

Commentaire O : Deux parents (4.10) ; tout est non distinctif. Doute grave : le libellé dit « à la gauche de Marie » (base) et « à la droite de Marie » (apr…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `11H(ANTONY OF PADUA)342|fr` (strate S2)

Commentaire annotateur_N : Quatre déclencheurs : D8, trois D2 (les trois verbes, avec Antoine ou l'enfant), un D1 alternatif. « l'enfant » reprend « l'enfant Jésus » :…

Commentaire O : Une figure, un référent : « l'enfant Jésus » et « l'enfant ». Le nom de la notation contient « of Padua » : clé de la notation et clé du lib…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez O ; D2) | c3 [relation_personnages] « St Antoine de Padoue, qui embrasse l'enfant » | absente |

### `11H(BARLAAM & JOSAPHAT)8|en` (strate S19)

Commentaire annotateur_N : La notation porte « BARLAAM & JOSAPHAT » : « & » est refusé par cle_nom ; je n'écris pas de clé pour le couple, seulement JOSAPHAT et BARLAA…

Commentaire O : Doutes : la clé de la notation « BARLAAM & JOSAPHAT » est refusée par le schéma (« & ») ; je n'écris que les noms du libellé, un par figure.…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| precision (subdivision) [D8] | subdivision=nom_herite | subdivision=nom_repete |

### `11H(FOURTEEN HOLY HELPERS)13|en` (strate S3)

Commentaire annotateur_N : Aucune source ne tranche entre cardinalité figurée et ensemble connu (4.6) ; les quatorze noms exigent déjà quatorze figures. « male saint a…

Commentaire O : Doutes (basse) : le gabarit « male saint as founder of Order » reprend X, ici le groupe : un seul référent, selon 4.9 ; les quatorze noms so…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| precision (numeral) | numeral~alt{cardinalite_figuree,epithete_d_un_ensemble} | numeral=epithete_d_un_ensemble |
| fonction (construction sans correspondante chez annotateur_N ; D4) | absente | c4 [possession_parente] « group of fourteen auxiliary saints » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `11H(LIVINUS)119|en` (strate S6)

Commentaire annotateur_N : Le rattachement de « with cloak » (instrument du verbe, objet du saint, ou des fidèles) n'est exclu par aucune source : trois lectures. 'Sch…

Commentaire O : Doutes : « with cloak » attaché au verbe (instrument) ; un attachement aux fidèles (D3) donnerait un autre Φ, sans source qui l'exclue. « 'S…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez O ; D3) | c3 [relation_personnage_objet] « devotees with cloak » | absente |
| fonction (construction sans correspondante chez annotateur_N ; D1) | absente | c3 [enumeration] « cloak, 'Schutzmantel' » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `11HH(PETRONILLA)81|en` (strate S8)

Commentaire annotateur_N : Un D8, un D1 d'épithètes, un D1 d'aspects (noms d'action : un événement en union, 4.9). « of relics of female saint » : le générique reprend…

Commentaire O : Règle mécanique du 3.2 : « synonymes » (un seul mot-clé exact), bien que le sens soit une énumération : Φ identique. « of relics of female s…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (D1) | c3 [enumeration] « finding, transportation » | c3 [variante_alternative] « finding, transportation » |

### `11I62(JABAL)5|en` (strate S11)

Commentaire annotateur_N : Gabarit de rubrique (4.9, exemple du guide) : theme de sujet Jabal, dont l'aspect est l'adjonction à la vie ; le générique (« male persons f…

Commentaire O : Pas de D4 : « male persons » reprend X (3.7, 4.9). Le « / » : un « or » entre adjectifs (propriété en union). Le « (not in biblical context)…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (D1) | c3 [enumeration] « legendary/historical » | c3 [variante_alternative] « legendary/historical » |

### `11I62(JABAL)5|fr` (strate S11)

Commentaire annotateur_N : Deux marques « (hors du contexte biblique) » : la première répète le parent (non distinctive), la seconde modifie « adjonctions … » et n'est…

Commentaire O : La marque « (hors du contexte biblique) » apparaît deux fois en français (une fois en anglais) : deux D10, d'étendues distinctes par le grou…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (D1) | c4 [enumeration] « légendaires/historiques » | c4 [variante_alternative] « légendaires/historiques » |

### `11I63(EVE)3|fr` (strate S13)

Commentaire annotateur_N : Gabarit de rubrique : theme de sujet Ève ; « (autres) » : residu (4.5), avec « sauf » les six sœurs. La marque « hors du contexte biblique »…

Commentaire O : Doutes : le « ~ » écrit selon la règle (sujets : X, aspect : Y) bien qu'ici Y soit la figure (Eve) ; « aspects » n'est pas ici un mot de rub…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez O ; D8) [D8] | c1 [subdivision] « (autres) aspects particuliers ~ Eve » | absente |

### `11I63(EVE)5|en` (strate S11)

Commentaire annotateur_N : Même gabarit que 11I62(JABAL)5 : theme de sujet Ève, adjonction à la vie en aspect, exclusion répétée du parent (non distinctive). Le généri…

Commentaire O : Même gabarit que 11I62(JABAL)5. Pas de D4 : « female persons » reprend X (3.7, 4.9). Le « (not in biblical context) » est répété du parent :…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (D1) | c3 [enumeration] « legendary/historical » | c3 [variante_alternative] « legendary/historical » |

### `25FF62|fr` (strate S11)

Commentaire annotateur_N : Lettres doublées (4.10), deux parents : pas de construction pour « FF ». Deux D1 : « cheval marin, hippocampe » (synonymes par les mots-clés…

Commentaire O : Deux parents (25F62 poissons osseux ; 25FF6 animaux fabuleux ~ poissons). Doutes : la fonction du « / » (autre, faute d'une fonction listée…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (D1) | c2 [epithetes_coordonnees] « cheval/poisson » | c2 [autre] « cheval/poisson » |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `25KK1|en` (strate S12)

Commentaire annotateur_N : Lettres doublées (4.10) : pas de construction pour « - KK - ». Deux mots de genre (D7) : « landscapes » (avec sujet) et « ideal landscapes »…

Commentaire O : Deux parents (4.10) : tout est non distinctif. Deux D7 (landscapes ; ideal landscapes) : la qualification est un genre de plus, écrit comme…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_N ; D13) | absente | c4 [ellipse] « tropical » |

### `31A4413|fr` (strate S18)

Commentaire annotateur_N : « n'ayant qu'un seul » : je lis « seul » comme l'intensif du numéral (nombre exact 1), non comme une quantification L8 : doute, le guide cla…

Commentaire O : Doutes : « un seul » traité comme un numéral (D12, « un » n'est pas dans la liste du 4.6) ; « n'…que » n'est pas une marque D10, il donne un…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `45C17|fr` (strate S0)

Commentaire annotateur_N : « etc. » n'est pas dans la liste fermée des déclencheurs : pas de construction ; je l'écris dans Φ par un élément autre. La requête (union d…

Commentaire O : « etc. » : D13, précision autre (aucune des quatre ne convient), restitution libre. Φ : l'union des termes cités et un élément autre pour l'…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_N ; D13) | absente | c2 [ellipse] « etc. » |

### `48A96|en` (strate S0)

Commentaire annotateur_N : Énumération : les mots-clés donnent les deux termes entiers (« psychotic art », « psychiatric art »), donc deux types composés dans l'union…

Commentaire O : Le premier terme n'a gardé que son modificateur : D13 tete_elidee, comme « armes à manche et d'hast ». Termes de plusieurs mots dans une uni…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez annotateur_N ; D13) | absente | c2 [ellipse] « psychotic » |

### `71R14231|fr` (strate S0)

Commentaire annotateur_N : Identités non dites : « le roi » et « Darius » sont lus comme un seul référent ; « la sienne » comme la tête d'Apamene (parallélisme avec «…

Commentaire O : Une figure, un référent : « Darius », « le roi », « du roi » sont le même référent. « la sienne » (pronom possessif, non listé) : la tête d'…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| fonction (construction sans correspondante chez O ; D4) | c3 [possession_parente] « la sienne » | absente |
| fonction (construction sans correspondante chez O ; D2) | c4 [relation_personnages] « Apamene, la concubine du roi Darius, enlève la couronne de l… » | absente |

### `83(OVID, Metamorphoses V:294-331)|en` (strate S3)

Commentaire annotateur_N : La référence est dans la notation, non dans le libellé : pas de D6 ni de source_texte (Φ ne lit que le libellé). Noms de groupes (majuscules…

Commentaire O : Le texte source (Ovide, V:294-331) est dans la notation, non dans le libellé : pas de D6. Groupes nommés : majuscule dans les deux langues s…

| dimension | valeur annotateur_N | valeur O |
|---|---|---|
| precision (coordination_entites) | coordination_entites=designation_d_episode | coordination_entites=copresence |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | annotateur_N | O | formes différentes |
|---|---|---|---|---|
| 11FF4322\|fr | S6 | schema_controle ; 2 lecture(s) ; 21+17 éléments/atomes | schema_controle ; 1 lecture(s) ; 21 éléments/atomes | non |
| 11H(ALEXIS)9\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(ANTONY OF PADUA)342\|fr | S2 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11H(BARLAAM & JOSAPHAT)8\|en | S19 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 11H(FOURTEEN HOLY HELPERS)13\|en | S3 | schema_controle ; 2 lecture(s) ; 114+113 éléments/atomes | schema_controle ; 1 lecture(s) ; 114 éléments/atomes | non |
| 11H(IGNATIUS)\|fr | S5 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(JOHN OF CAPESTRANO)9\|en | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(JOHN THE BAPTIST)1\|fr | S19 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(LIVINUS)119\|en | S6 | schema_controle ; 3 lecture(s) ; 15+15+15 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11H(PETER CANISIUS)36\|en | S1 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(SERVATIUS)12\|en | S3 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11HH(PETRONILLA)81\|en | S8 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11I62(JABAL)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11I62(JABAL)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 11I63(EVE)3\|fr | S13 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11I63(EVE)5\|en | S11 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 11P341\|fr | S15 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 23G5\|fr | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 25FF62\|fr | S11 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 25KK1\|en | S12 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 31A4413\|fr | S18 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 43C1144\|en | S18 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 44BB16511\|en | S22 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 45C17\|fr | S0 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 48A9823\|en | S23 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71H26662\|fr | S14 | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 71L2113\|fr | S6 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 71R14231\|fr | S0 | schema_controle ; 1 lecture(s) ; 28 éléments/atomes | schema_controle ; 1 lecture(s) ; 28 éléments/atomes | non |
| 71Z16\|en | S10 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 71Z21\|en | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73C7476\|en | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 73C815\|fr | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 73D351\|fr | S10 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 73D733\|fr | S9 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 83(OVID, Metamorphoses V:294-331)\|en | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 94B155\|en | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 95B(COMAETHO)7\|fr | S13 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 98B(SOCRATES)7\|fr | S20 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_N -> colonne O) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 4 |
| absente / ellipse | 3 | absente -> ellipse : 3 |
| absente / possession_parente | 2 | absente -> possession_parente : 1; possession_parente -> absente : 1 |
| absente / relation_personnages | 2 | relation_personnages -> absente : 2 |
| absente / enumeration | 1 | absente -> enumeration : 1 |
| absente / relation_personnage_objet | 1 | relation_personnage_objet -> absente : 1 |
| absente / subdivision | 1 | subdivision -> absente : 1 |
| autre / epithetes_coordonnees | 1 | epithetes_coordonnees -> autre : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_N -> colonne O) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 4 |
| autre / epithetes_coordonnees | 1 | epithetes_coordonnees -> autre : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_N -> colonne O) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 4 |
| absente / ellipse | 3 | absente -> ellipse : 3 |
| absente / possession_parente | 2 | absente -> possession_parente : 1; possession_parente -> absente : 1 |
| absente / relation_personnages | 2 | relation_personnages -> absente : 2 |
| absente / enumeration | 1 | absente -> enumeration : 1 |
| absente / relation_personnage_objet | 1 | relation_personnage_objet -> absente : 1 |
| autre / epithetes_coordonnees | 1 | epithetes_coordonnees -> autre : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne annotateur_N -> colonne O) |
|---|---|---|
| enumeration / variante_alternative | 4 | enumeration -> variante_alternative : 4 |
| autre / epithetes_coordonnees | 1 | epithetes_coordonnees -> autre : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 62 | 62 | 100 |
| avec marque | 61 | 61 | 100 |

Unités concernées par la clé de notation : 3. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 98B(PAULUS, L.A.)68\|en | PAULUS, L.A. | oui | oui | annotateur_N : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] ; O : [[["PAULUS L.A.", "LUCIUS AEMILIUS PAULUS", "LUCIUS AEMILIUS PAULLUS"]]] | annotateur_N : [["PAULUS L.A."]] ; O : [["PAULUS L.A."]] |
| 98B(SERTORIUS, Q.)5\|fr | SERTORIUS, Q. | oui | oui | annotateur_N : [[["SERTORIUS Q.", "QUINTUS SERTORIUS"]]] ; O : [[["SERTORIUS Q.", "QUINTUS SERTORIUS"]]] | annotateur_N : [["SERTORIUS Q."]] ; O : [["SERTORIUS Q."]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11H(BARLAAM & JOSAPHAT)8\|en | BARLAAM & JOSAPHAT | non | non | annotateur_N : [[["JOSAPHAT"], ["BARLAAM"]]] ; O : [[["JOSAPHAT"], ["BARLAAM"]]] | annotateur_N : [["JOSAPHAT", "BARLAAM"]] ; O : [["JOSAPHAT", "BARLAAM"]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. annotateur_N / O | appariées | non app. annotateur_N / O | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 4 | 3 / 4 | 3 | 0 / 1 | 0,636 | [0,333 ; 1,000] | 0,636 | [0,333 ; 1,000] | 1,000 | n.d. | 2 / 4 | 2 / 4 |
| strate | 96 | 152 / 151 | 147 | 5 / 4 | 0,902 | [0,857 ; 0,949] | 0,892 | [0,839 ; 0,946] | 0,950 | 0,390 | 60 / 96 | 60 / 96 |

Accord brut de la fonction, avec D8 : F11 : 75,0 % ; strate : 91,0 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. annotateur_N / O | appariées | non app. annotateur_N / O | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 47 | 76 / 79 | 75 | 1 / 4 | 0,890 | [0,820 ; 0,952] | 0,867 | [0,780 ; 0,942] | 1,000 | 0,484 | 28 / 47 | 28 / 47 |
| fr | 53 | 79 / 76 | 75 | 4 / 1 | 0,903 | [0,838 ; 0,967] | 0,904 | [0,830 ; 0,975] | 0,913 | 0,000 | 34 / 53 | 34 / 53 |

Accord brut de la fonction, avec D8 : en : 90,0 % ; fr : 91,2 %.

