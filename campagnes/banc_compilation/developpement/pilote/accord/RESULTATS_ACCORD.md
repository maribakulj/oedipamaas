# Accord entre annotateurs A et B, pilote du banc de compilation (PROTOCOLE_BANC.md, § 5)

Mesure seule : aucune adjudication, aucune fiche modifiée. 48 unités (notation × langue). Script : `scripts/accord_pilote.py`, graine 1412, 2000 tirages bootstrap sur les unités. Empreintes des entrées : voir `resultats_accord.json`.

## Seuil du protocole (κ ≥ 0,70 sur la fonction)

- κ de la fonction (ensembles de fonctions égaux) = **0,628**, IC 95 % bootstrap [0,528 ; 0,724]. Seuil 0,700 : estimation ponctuelle NON atteinte ; borne basse de l'IC sous le seuil.

## 1. Fonction

Alignement des constructions par leur étendue (appariement un-à-un, recouvrement maximal de mots ; détail dans le JSON). Les constructions sans correspondante comptent comme désaccord contre « absente ».

|  | A | B |
|---|---|---|
| constructions | 109 | 105 |
| appariées | 94 | 94 |
| non appariées | 15 | 11 |

Parmi les 94 appariées : 70 ont des étendues identiques à la casse près ; pour 1, les seuls mots communs sont des mots vides.

| variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| ensembles de fonctions égaux (principal) | 120 | 66,7 % | 0,628 | [0,528 ; 0,724] |
| recouvrement non vide | 120 | 67,5 % | 0,637 | [0,539 ; 0,731] |
| appariées seulement (info, sans IC) | 94 | 85,1 % | 0,832 |  |

Matrice de confusion (lignes A, colonnes B), ensembles égaux ; un `+` joint les fonctions d'un `choix` :

| A \ B | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  | 5 |  |  |  | 2 | 1 | 1 |  |  |  |  |  | 1 |  |  | 1 |  |  |
| 2 autre | 4 | 15 |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  | 1 |  |
| 3 autre+enumeration |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |
| 4 composition_scene |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 coordination_entites |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 deux_points_aspects |  |  |  |  |  | 12 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 ellipse |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |
| 8 enumeration |  |  |  |  |  | 1 | 1 | 11 |  |  |  |  |  |  |  |  |  |  |  |
| 9 exclusion |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |
| 10 genre |  |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |
| 11 numeral |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |
| 12 possession_parente | 3 | 2 |  |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |
| 13 reference_texte |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |
| 14 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |
| 15 relation_personnages | 4 | 2 |  | 1 |  |  |  |  |  |  |  |  |  |  | 8 |  |  |  |  |
| 16 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |
| 17 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 18 subdivision | 4 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 7 |  |
| 19 variante_alternative |  | 2 |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  | 9 |

Sensibilité à l'alignement (κ sans IC ; principal = première ligne) :

| alignement | appariées | non app. A | non app. B | κ strict | κ recouvrement non vide |
|---|---|---|---|---|---|
| principal | 94 | 15 | 11 | 0,628 | 0,637 |
| objectif_jaccard | 94 | 15 | 11 | 0,628 | 0,637 |
| sans_mots_vides | 93 | 16 | 12 | 0,631 | 0,640 |
| departage_par_fonction_(borne_optimiste) | 94 | 15 | 11 | 0,647 | 0,656 |
| seuil_jaccard_0.3 | 84 | 25 | 21 | 0,499 | 0,507 |
| seuil_jaccard_0.5 | 81 | 28 | 24 | 0,449 | 0,457 |

Limites de l'alignement : un-à-un (une étendue large de B ne peut pas couvrir deux constructions de A) ; quand plusieurs constructions ont des étendues identiques, l'appariement est indifférent au contenu et suit l'ordre des indices (la ligne « départage par fonction » donne la borne optimiste) ; les seuils de Jaccard montrent la sensibilité aux étendues de tailles différentes.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 48 | 95,8 % | 0,900 | [0,742 ; 1,000] |
| multiensemble des classes égal | 48 | 91,7 % | 0,834 | [0,663 ; 0,962] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 10 |  |  |
| representable_equivalente | 1 | 34 | 1 |
| representable_seulement_plus_forte |  |  | 2 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,644 ; accord brut = 95,8 % (48 unités). Matrice (A lignes, B colonnes) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 44 | 1 |
| intrinseque | 1 | 2 |

Unités en désaccord : `44GG522|fr` (A aucune, 1 lect. ; B intrinseque, 2 lect.); `48A7|en` (A intrinseque, 3 lect. ; B aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

`inclusion.pl` n'est pas branché pour le pilote. Normalisation : renommage canonique des variables/identifiants par empreintes itérées, tri des atomes ; `mots`, `herite`, `id` ignorés. Φ d'une unité = toutes ses lectures. Limite : raffinement non prouvé complet.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 15 / 48 | 31,2 % | 6 | 35,7 % |
| avec marque difference/non_distinctif | 15 / 48 | 31,2 % | 6 | 35,7 % |

Première lecture seule, sans marque : 15 / 48 (31,2 %).

## 5. Confiance (A lignes, B colonnes)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 8 | 4 |  |
| moyenne | 5 | 23 | 2 |
| basse |  | 4 | 2 |

Accord brut 68,8 % ; κ 0,397 ; A plus confiant que B : 6 ; B plus confiant que A : 9.

## 6. Ventilation par strate de tirage (accord brut ; 2 unités par strate, pas de κ)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 2 | 1/4 | 0/2 | 2/2 | 1/2 | 0/2 | 1/2 | 5 |
| S1 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S2 | 2 | 5/8 | 1/2 | 2/2 | 2/2 | 1/2 | 2/2 | 3 |
| S3 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S4 | 2 | 5/8 | 0/2 | 2/2 | 2/2 | 1/2 | 2/2 | 3 |
| S5 | 2 | 5/7 | 0/2 | 2/2 | 2/2 | 0/2 | 1/2 | 2 |
| S6 | 2 | 3/4 | 1/2 | 2/2 | 2/2 | 1/2 | 0/2 | 1 |
| S7 | 2 | 4/10 | 0/2 | 2/2 | 2/2 | 0/2 | 2/2 | 6 |
| S8 | 2 | 4/6 | 0/2 | 1/2 | 2/2 | 1/2 | 2/2 | 3 |
| S9 | 2 | 2/5 | 0/2 | 2/2 | 2/2 | 0/2 | 2/2 | 3 |
| S10 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S11 | 2 | 5/8 | 0/2 | 2/2 | 2/2 | 0/2 | 1/2 | 3 |
| S12 | 2 | 4/5 | 1/2 | 2/2 | 2/2 | 0/2 | 2/2 | 1 |
| S13 | 2 | 3/6 | 0/2 | 1/2 | 2/2 | 1/2 | 2/2 | 4 |
| S14 | 2 | 2/3 | 1/2 | 2/2 | 2/2 | 1/2 | 1/2 | 1 |
| S15 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S16 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 0/2 | 0/2 | 0 |
| S17 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S18 | 2 | 1/2 | 1/2 | 2/2 | 2/2 | 1/2 | 2/2 | 1 |
| S19 | 2 | 2/5 | 0/2 | 2/2 | 2/2 | 0/2 | 2/2 | 3 |
| S20 | 2 | 3/6 | 0/2 | 2/2 | 2/2 | 2/2 | 2/2 | 3 |
| S21 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 0/2 | 1/2 | 0 |
| S22 | 2 | 1/2 | 1/2 | 2/2 | 1/2 | 1/2 | 1/2 | 3 |
| S23 | 2 | 3/4 | 1/2 | 2/2 | 2/2 | 1/2 | 0/2 | 1 |

Désaccords (fonction, représentabilité, ambiguïté ; total 46) par strate, du plus au moins concentré : S7 (6), S0 (5), S13 (4), S11 (3), S19 (3), S2 (3), S20 (3), S22 (3), S4 (3), S8 (3), S9 (3), S5 (2), S12 (1), S14 (1), S18 (1), S23 (1), S6 (1).

## 7. Liste des désaccords (fonction, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). Φ et confiance : voir plus haut et ci-dessous.

### `11H(HOMOBONUS)411|fr` (strate S19)

Commentaire A : Les pauvres sont dans l'unique sœur (« habille les pauvres ») : non_distinctif, car toutes les sœurs les contiennent. « faire l'aumône » : u…

Commentaire B : « les pauvres » est dans la seule sœur : non_distinctif ; l'événement les distingue. Le prédicat est la locution « faire l'aumône », lemmati…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [subdivision] « Hommebon » | absente |

### `11H(JEROME)51|en` (strate S19)

Commentaire A : Le lion est dans la sœur 11H(JEROME)52 mais pas dans 11H(JEROME)59 : donc difference. Le miracle vient du parent : contexte. « pull … out of…

Commentaire B : Saint Jérôme est dans le parent : non_distinctif. « of a lion » (partie-tout) : aucune construction du guide ; relation « of ». Le verbe à p…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [subdivision] « Jerome » | absente |
| fonction (construction sans correspondante chez B) | c3 [possession_parente] « the paw of a lion » | absente |

### `11H(MACARIUS)84|fr` (strate S7)

Commentaire A : « attributs possibles » assimilé aux facultatifs ; « (le Grand) » traité comme variante du nom (pas d'élément propre). Identité « le saint »…

Commentaire B : « le saint » lu comme Macaire (identité par l'article défini). « (le Grand) » et « d'Égypte » rendus par des propriétés. Attributs possibles…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c3 [autre] « d'Égypte » | c1 [subdivision] « Macaire (Machaire) (le Grand) d'Égypte, ermite; attributs po… » |
| fonction | c4 [enumeration] « tau, tête de mort » | c4 [deux_points_aspects] « attributs possibles : tau, tête de mort » |
| fonction | c6 [possession_parente] « béatification, canonisation du saint » | c6 [autre] « - béatification, canonisation du saint » |
| fonction (construction sans correspondante chez B) | c1 [subdivision] « Macaire » | absente |
| fonction (construction sans correspondante chez A) | absente | c3 [autre] « (le Grand) » |

### `11H(MARTYRS OF MAROC)|en` (strate S2)

Commentaire A : Nom pris comme clé de la notation (5.3). Lecture descriptive possible (des martyrs, de Maroc) : aucune source de la feuille ne l'exclut form…

Commentaire B : Même difficulté que 11H(REMIGIUS) : « possible attributes: » classé catégorie mais hors Φ, comme un « e.g.: ». Le nom est celui d'un groupe,…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c2 [variante_alternative] « sword or sabre » | c3 [autre] « (sword or sabre) » |
| fonction (construction sans correspondante chez A) | absente | c1 [deux_points_aspects] « possible attributes: scimitar (sword or sabre) in skull, spl… » |
| fonction (construction sans correspondante chez A) | absente | c4 [relation_personnage_objet] « sword in hand » |

### `11H(REMIGIUS)|en` (strate S5)

Commentaire A : « possible attributes » est traité comme facultatif (§ 5.9 ne cite pas « possible »). « of Rheims » : of + lieu, non couvert par 3.7 (autre)…

Commentaire B : « possible attributes: » : le guide range « e.g.: » dans les listes facultatives (4.3) ; j'ai lu « possible » de même, donc hors Φ. Le « : »…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c2 [autre] « bishop Remigius (Rémi) of Rheims » | c2 [deux_points_aspects] « possible attributes: dove with a phial of oil in its beak, (… » |

### `11H(THOMAS BECKET)|en` (strate S7)

Commentaire A : « possible attributes » facultatif (guide muet sur « possible »). Épithètes « martyr » et « archbishop » : conjonction de types (une seule p…

Commentaire B : Titres coordonnés d'un même individu : pas de fonction dans le guide (construction autre). « possible attributes: » classé catégorie mais ho…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez A) | absente | c2 [deux_points_aspects] « possible attributes: (red) chasuble, sword in skull » |

### `11HH(PETRONILLA)84|fr` (strate S8)

Commentaire A : Pas de fonction du guide pour deux épithètes coordonnées d'un nom propre : autre ; la conjonction de types est écrite en conjonction. Béatif…

Commentaire B : « vierge et martyre » : le guide n'a pas de fonction pour des épithètes coordonnées d'un même individu ; j'emploie « autre » et la conjoncti…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c4 [possession_parente] « béatification, canonisation de la sainte » | c4 [autre] « - béatification, canonisation de la sainte » |

### `11I62(JESUS SIRACH)5|en` (strate S11)

Commentaire A : Le français répète la parenthèse après « adjonctions » : la portée y est plus large ; l'anglais ne la place qu'après le nom. Identité Sirach…

Commentaire B : Doutes : (1) « male persons from the Old Testament » est lu comme Jesus Sirach (identité non dite, meme) ; (2) la barre « legendary/historic…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez A) | absente | c5 [autre] « - legendary/historical addition » |

### `11Q7131(DOME)|fr` (strate S14)

Commentaire A : Le guide ne dit pas où classer « parties … de » (partie-tout, non-personne) : possession_parente par défaut, « autre » possible. Le nom du d…

Commentaire B : Catégorie du parent et des sœurs (non_distinctif) ; seule l'espèce « dôme » distingue. Le nom entre parenthèses (DOME) est une notation à no…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c2 [possession_parente] « parties intérieures d'une église » | absente |

### `25GG211|en` (strate S22)

Commentaire A : Le libellé est l'intersection des deux parents (25G211 « parts of a fruit », 25GG21 « fruits of fabulous plants ») : tout est non_distinctif…

Commentaire B : Deux parents (« parts of a fruit », « fruits of fabulous plants ») : tout est non_distinctif, la notation est leur intersection. Les « of »…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [possession_parente] « parts of fruit of fabulous plant » | absente |

### `41C317|fr` (strate S18)

Commentaire A : Hors guide (ni paire, ni coordination) : autre. Je lis le groupe comme un composé lexical (type unique), car l'anglais, les mots-clés et les…

Commentaire B : Périphrase lexicalisée (« wine-cooler », un seul mot en anglais, mots-clés fr « seau à rafraîchir ») : j'ai écrit un seul type composé. Une…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [autre] « seau à rafraîchir le vin » | absente |

### `43C7123|en` (strate S8)

Commentaire A : Le lien « variants of it » n'est dit qu'en français (« de ce jeu ») : en Φ anglais, « variant » reste nu, ce qui est plus large. Que le jeu…

Commentaire B : « and variants » : fonction proche de l'énumération avec ellipse de « of hey cockalorum » (restitution). Aucune fonction du guide ne couvre…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez A) | absente | c2 [ellipse] « variants » |
| representabilite (1re lecture) | representable_equivalente | representable_seulement_plus_forte |

### `44GG522|fr` (strate S22)

Commentaire A : Le libellé ne dit pas le rôle de « femme » : c'est le parent 44GG52 (« bandit - GG - femme ») qui le fixe (agent). Le libellé est l'intersec…

Commentaire B : Deux parents (« brigandage » et « bandit - GG - femme ») : tout est non_distinctif. Le libellé ne lie pas « femme » au brigandage ; le paren…

| dimension | valeur A | valeur B |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `45C14(LANCE)|fr` (strate S11)

Commentaire A : Ellipse de « armes » : restituée, puis union des deux termes. Lemme « arme_d_hast » (apostrophe remplacée par un souligné). La lecture conjo…

Commentaire B : « armes à manche et d'hast » : énumération avec ellipse de « armes » (restitution). L'anglais, « helved weapons, polearms », fait deux terme…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c1 [ellipse] « armes à manche et d'hast » | c2 [enumeration] « armes à manche et d'hast » |
| fonction | c2 [enumeration] « armes à manche et d'hast » | c3 [ellipse] « armes à manche et d'hast » |

### `48A7|en` (strate S0)

Commentaire A : Trois lectures du « ; » (liste d'alternatives, précision exigée, exemples) : aucune source ne tranche (enfants et autre langue compatibles).…

Commentaire B : Liste de gérondifs : le guide ne décrit que des groupes nominaux nus (3.1). Aucun agent n'est dit, je n'en ajoute pas. L'écartement de la po…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c1 [enumeration+autre] « presenting a work of art to the public; performing, interpre… » | c1 [enumeration] « presenting a work of art to the public; performing, interpre… » |
| fonction (construction sans correspondante chez B) | c3 [relation_personnages] « presenting a work of art to the public » | absente |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71C1112|fr` (strate S4)

Commentaire A : La fonction de « avec + liste » entre relation_personnages et coordination_entites : le guide les cumule sans règle. Clés propres : celles d…

Commentaire B : « Our (Ur) » : deux noms du même lieu (clé OUR en français). Le rôle comitatif « avec » n'a pas de rôle dans le langage : Q met les compagno…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c4 [autre] « la ville de Harân » | absente |

### `71F21865|fr` (strate S6)

Commentaire A : Sichem : le parent parle des « gens de Sichem », sans reprendre la ville : marqué difference par prudence. « avec une armée » : relation per…

Commentaire B : « avec » rattaché à Abimélek (figure + son armée) ; le rôle comitatif n'existe pas dans le langage, d'où la relation « avec ». « devant Sich…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c2 [relation_personnages] « Abimélek avec une armée se met en embuscade devant Sichem » | absente |

### `71H711|en` (strate S4)

Commentaire A : Lecture « ~ = aspect » imposée par 4.3. Une autre lecture (les deux scènes sont figurées ensemble) n'est excluable par aucune source ; je ne…

Commentaire B : Le tilde relie deux scènes : je suis le guide (aspect, theme, L1), bien qu'une coprésence des deux scènes reste concevable (aucune source ne…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c2 [relation_personnages] « Joab and his army marching to battle against the Ammonites » | c1 [composition_scene] « Joab and his army marching to battle against the Ammonites » |
| fonction (construction sans correspondante chez B) | c3 [relation_personnages] « Bathsheba bathing » | absente |

### `73F212331|fr` (strate S0)

Commentaire A : Discours rapporté : j'ai écrit un événement « prendre garde » comme theme de « dire ». Le guide ne dit pas si un événement peut remplir un r…

Commentaire B : Discours rapporté : le guide ne prévoit pas de fonction. J'ai écrit le contenu (prendre garde) comme un référent concept thème de l'événemen…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [relation_personnages] « Gamaliel dit de prendre garde » | absente |

### `84(PUSS IN BOOTS)|fr` (strate S5)

Commentaire A : Titre pris comme nom, clé de la notation (PUSS IN BOOTS) ; le libellé français écrit « Le Chat botté ». Le genre est implicite par le parent…

Commentaire B : Le conte comme référent (sorte concept) : le guide ne dit pas comment figurer un titre d'œuvre. La catégorie « contes et contes de fées » (p…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez A) | absente | c3 [autre] « Le Chat botté » |

### `91A21|en` (strate S23)

Commentaire A : Nom d'action avec objet non personne : le guide n'a pas de fonction (3.5 suppose des figures) : autre. « ~ classical mythology » est écrit e…

Commentaire B : « ~ classical mythology » est dans le parent et toutes les sœurs : l'aspect est non_distinctif, mais l'élément theme lie une création différ…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [autre] « creation of the earth » | absente |

### `95A(PHAON)6|en` (strate S13)

Commentaire A : Le libellé ne dit pas à qui revient la souffrance : le rattachement à Phaon vient de « (story of) Phaon - … » (hypothèse du cadre). « (story…

Commentaire B : Le tiret et « (story of) » n'ont pas de fonction dans le guide : construction autre. Rubrique d'aspect lue comme thème (L1), car les enfants…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c3 [variante_alternative] « suffering, misfortune » | c3 [autre] « - suffering, misfortune » |
| fonction (construction sans correspondante chez A) | absente | c4 [enumeration] « suffering, misfortune » |
| representabilite (1re lecture) | representable_equivalente | non_representable |

### `96A347|en` (strate S9)

Commentaire A : Mal formé pour le guide : « aspects » est une rubrique, non une figure ; j'ai écrit un theme. « as patron of » est tronqué (complément manqu…

Commentaire B : Doutes : la forme « Mithra(s) » (clé MITHRA ; « (s) » marque la variante de nom) ; « as patron of » sans complément (rôle seul) ; la liste m…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez A) | absente | c2 [autre] « - specific aspects » |
| fonction (construction sans correspondante chez A) | absente | c4 [role_apparence] « as patron of » |

### `97I|fr` (strate S9)

Commentaire A : Pas de rôle « résultat » dans le langage : relation de l'événement vers l'île avec lex:en. Le libellé ne dit pas « de personnes » (les sœurs…

Commentaire B : Le langage n'a pas de rôle « résultat » : j'ai utilisé « theme » pour l'île (limite non listée). Aucune personne n'est nommée dans le libell…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [autre] « en îles » | absente |

### `98B(CATILINE)69|en` (strate S20)

Commentaire A : Le préfixe « (story of) » n'a pas de place dans Φ (guide muet). L'identité Catilina = « person » n'est pas dite : posée par rattachement (él…

Commentaire B : Même doute que 98B(HYPERIDES)68 : le « person » est lu comme le personnage nommé (identité non dite). L'apothéose est fille de « suffering,…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c3 [variante_alternative] « apotheosis, deification » | c3 [enumeration] « apotheosis, deification » |
| fonction | c4 [relation_personnages] « apotheosis, deification of person from classical history » | c4 [autre] « - apotheosis, deification of person from classical history » |

### `98B(CYRUS)12|fr` (strate S13)

Commentaire A : Le passif inverse les rôles : celui qui allaite (la chienne) est agent. « enfant » est impliqué par le parent (« petite enfance, enfance »)…

Commentaire B : Cyrus enfant est dans le parent (petite enfance) : non_distinctif ; l'allaitement par une chienne distingue des sœurs.

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez B) | c1 [subdivision] « Cyrus » | absente |

### `98B(HYPERIDES)68|fr` (strate S20)

Commentaire A : Identité nom = « personnage » non dite : élément meme. Noms d'action + « de » + personne : relation_personnages (3.5) ou possession_parente…

Commentaire B : Doute : le libellé ne dit pas que le « personnage » est Hypéride (identité non dite). Je le lis ainsi (glose générique du gabarit, repris pa…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction | c2 [relation_personnages] « mort d'un personnage de l'antiquité classique » | c2 [autre] « - mort d'un personnage de l'antiquité classique » |

### `98C(MESSALINA)3|fr` (strate S12)

Commentaire A : Libellé du schéma : « représentations auxquelles on peut apposer le NOM » ne dit pas que l'image montre Messaline ; sujet_oeuvre est une lec…

Commentaire B : Doutes : (1) « on peut apposer le NOM » : une possibilité d'étiquetage, que je note en élément autre ; (2) « personnage » lu comme Messaline…

| dimension | valeur A | valeur B |
|---|---|---|
| fonction (construction sans correspondante chez A) | absente | c3 [autre] « - représentations » |

### Φ non identique (forme normale, sans marque)

| unité | strate | A | B | formes différentes |
|---|---|---|---|---|
| 11H(HOMOBONUS)411\|fr | S19 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(JEROME)51\|en | S19 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 11H(MACARIUS)84\|fr | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(REMIGIUS)\|en | S5 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 11H(THOMAS BECKET)\|en | S7 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 11I62(JESUS SIRACH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | non |
| 12B64\|en | S15 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 25G3(PEAR-TREE)\|en | S21 | nr1 ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | oui |
| 25G3(YEW)\|en | S14 | nr1 ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | oui |
| 31AA2623\|fr | S15 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 31D172\|en | S17 | nr1 ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | oui |
| 41CC520\|fr | S21 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 43C7123\|en | S8 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 44B51\|en | S12 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 44GG522\|fr | S22 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 2 lecture(s) ; 2+3 éléments/atomes | non |
| 45C14(LANCE)\|fr | S11 | nr1 ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | oui |
| 47D8(PLANE)\|en | S1 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 48A7\|en | S0 | schema_controle ; 3 lecture(s) ; 8+5+5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71E337\|fr | S10 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 71E431\|en | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71F21865\|fr | S6 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71F53221\|en | S16 | schema_controle ; 2 lecture(s) ; 7+6 éléments/atomes | schema_controle ; 2 lecture(s) ; 7+6 éléments/atomes | non |
| 71H711\|en | S4 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | non |
| 73E74\|fr | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | non |
| 73F212331\|fr | S0 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 84(PUSS IN BOOTS)\|fr | S5 | nr1 ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | oui |
| 84(THE BEAUTY AND THE BEAST)\|fr | S3 | nr1 ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | oui |
| 91A21\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 91B3\|fr | S16 | schema_controle ; 2 lecture(s) ; 4+3 éléments/atomes | schema_controle ; 2 lecture(s) ; 4+3 éléments/atomes | non |
| 95A(PHAON)6\|en | S13 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 96A347\|en | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 97I\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 98C(MESSALINA)3\|fr | S12 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |

