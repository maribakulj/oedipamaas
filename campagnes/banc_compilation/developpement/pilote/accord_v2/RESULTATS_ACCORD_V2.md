# Accord entre annotateurs C et D, pilote du banc de compilation, guide v2 (PROTOCOLE_BANC.md, § 5)

Mesure seule : aucune adjudication, aucune fiche modifiée. 46 unités (unite.id). Script : `scripts/accord_pilote_v2.py`, graine 1412, 2000 tirages bootstrap sur les unités. Unités exclues : aucune présente. Empreintes des entrées : `resultats_accord_v2.json`.

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 68 | 97,1 % | 0,967 | [0,918 ; 1,000] | oui | oui |
| sans D8 | 58 | 96,6 % | 0,961 | [0,900 ; 1,000] | oui | oui |

## Comparaison v1 / v2 sur les 46 unités communes

**Annotateurs différents (v1 : A, B ; v2 : C, D) et guide différent (v1 / v2) : les deux mesures ne sont pas appariées, leur différence n'est pas l'effet isolé du guide. Les intervalles bootstrap portent sur les unités communes.**

| fonction | éléments | accord brut | κ | IC 95 % |
|---|---|---|---|---|
| v1_alignement_etendue_seule_(A,B) | 114 | 65,8 % | 0,619 | [0,520 ; 0,717] |
| v1_recouvrement_non_vide_(A,B) | 114 | 66,7 % | 0,628 | [0,530 ; 0,725] |
| v1_alignement_declencheur_etendue_avec_D8_(A,B)_indicatif | 120 | 65,0 % | 0,608 | [0,508 ; 0,713] |
| v1_alignement_declencheur_etendue_sans_D8_(A,B)_indicatif | 110 | 64,5 % | 0,599 | [0,482 ; 0,717] |
| v2_avec_D8_(C,D) | 68 | 97,1 % | 0,967 | [0,918 ; 1,000] |
| v2_sans_D8_(C,D) | 58 | 96,6 % | 0,961 | [0,900 ; 1,000] |
| v2_recouvrement_non_vide_avec_D8_(C,D) | 68 | 97,1 % | 0,967 | [0,918 ; 1,000] |

| dimension | v1 (A, B) | v2 (C, D) |
|---|---|---|
| représentabilité, κ (1re lecture) | 0,894 | 1,000 |
| ambiguïté, κ | 0,643 | 1,000 |
| ambiguïté, accord brut | 95,7 % | 100,0 % |
| Φ identique (normalisation propre à chaque version) | 14 / 46 | 32 / 46 |
| confiance, accord brut | 67,4 % | 89,1 % |
| désaccords fonction/représentabilité/ambiguïté (nombre) | 45 | 2 |

Contrôle : le κ v1 recalculé sur les 48 unités par le script v1 vaut 0,628 (valeur publiée : 0,628 ; identiques).

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | C | D |
|---|---|---|
| constructions | 68 | 68 |
| appariées | 68 | 68 |
| non appariées | 0 | 0 |

Parmi les 68 appariées, 67 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 68 | 97,1 % | 0,967 | [0,918 ; 1,000] |
| avec D8 | recouvrement non vide | 68 | 97,1 % | 0,967 | [0,918 ; 1,000] |
| sans D8 | ensembles égaux | 58 | 96,6 % | 0,961 | [0,900 ; 1,000] |
| sans D8 | recouvrement non vide | 58 | 96,6 % | 0,961 | [0,900 ; 1,000] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées C | non appariées D | accords de fonction |
|---|---|---|---|---|---|
| D1 | 19 | 19 | 0 | 0 | 17 |
| D2 | 7 | 7 | 0 | 0 | 7 |
| D3 | 2 | 2 | 0 | 0 | 2 |
| D4 | 4 | 4 | 0 | 0 | 4 |
| D5 | 2 | 2 | 0 | 0 | 2 |
| D6 | 5 | 5 | 0 | 0 | 5 |
| D7 | 1 | 1 | 0 | 0 | 1 |
| D8 | 10 | 10 | 0 | 0 | 10 |
| D9 | 11 | 11 | 0 | 0 | 11 |
| D10 | 1 | 1 | 0 | 0 | 1 |
| D11 | 2 | 2 | 0 | 0 | 2 |
| D12 | 2 | 2 | 0 | 0 | 2 |
| D13 | 2 | 2 | 0 | 0 | 2 |

Matrice de confusion de la fonction, avec D8 (lignes C, colonnes D) ; `+` joint les fonctions d'un `choix` :

| C \ D | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 composition_scene |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 2 coordination_entites | 1 | 3 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 deux_points_aspects |  |  | 11 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 ellipse |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 enumeration |  |  |  |  | 11 |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 epithetes_coordonnees |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |
| 7 exclusion |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |
| 8 genre |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |
| 9 numeral |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |
| 10 possession_parente |  |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |  |  |
| 11 reference_texte |  |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |  |
| 12 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |
| 13 relation_personnages |  |  |  |  |  |  |  |  |  |  |  |  | 7 |  |  |  |  |
| 14 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |  |
| 15 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 |  |  |
| 16 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 10 |  |
| 17 variante_alternative |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  | 2 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. C | non app. D | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 68 | 0 | 0 | 0,967 | 0,961 |
| sans_mots_vides | 68 | 0 | 0 | 0,967 | 0,961 |
| seuil_jaccard_0.5 | 67 | 1 | 1 | 0,935 | 0,924 |
| etendue_seule_(alignement_v1) | 68 | 0 | 0 | 0,934 | 0,960 |

Précisions (paires de même fonction dont un côté porte une précision) : 41 paires, accord brut 100,0 %, κ 1,000.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 46 | 100,0 % | 1,000 | [1,000 ; 1,000] |
| multiensemble des classes égal | 46 | 100,0 % | 1,000 | [1,000 ; 1,000] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 12 |  |  |
| representable_equivalente |  | 33 |  |
| representable_seulement_plus_forte |  |  | 1 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 1,000 ; accord brut = 100,0 % (46 unités). Matrice (lignes C, colonnes D) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 44 |  |
| intrinseque |  | 2 |

Unités en désaccord : aucune.

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 32 / 46 | 69,6 % | 0 | 69,6 % |
| avec marque difference/non_distinctif | 31 / 46 | 67,4 % | 0 | 67,4 % |
| nom : ensemble trié de toutes les clés | 32 / 46 | 69,6 % | 0 | 69,6 % |
| témoin : sans conversion E7 (normalisation v1) | 32 / 46 | 69,6 % |  | n.d. |

## 5. Confiance (lignes C, colonnes D)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 25 | 3 |  |
| moyenne | 2 | 16 |  |
| basse |  |  |  |

Accord brut 89,1 % ; κ 0,774 ; C plus confiant : 3 ; D plus confiant : 2.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S1 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S2 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 0 |
| S3 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S4 | 2 | 5/6 | 1/2 | 2/2 | 2/2 | 1/2 | 2/2 | 1 |
| S5 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S6 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S7 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S8 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S9 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S10 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S11 | 2 | 6/6 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S12 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S13 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S14 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S15 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S16 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S17 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S18 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S19 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S20 | 1 | 1/2 | 0/1 | 1/1 | 1/1 | 1/1 | 0/1 | 1 |
| S21 | 2 | 1/1 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S22 | 2 | 0/0 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S23 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |

Désaccords (total 2) par strate : S20 (1), S4 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `71H711|en` (strate S4)

Commentaire C : Quatre déclencheurs (D1, D4, D2, D9). Doutes : D1 en coprésence plutôt qu'en composition de scène (le complément commun est un participe) ;…

Commentaire D : Plusieurs choix que le guide ne règle pas : (1) D1 en composition_scene (complément commun) plutôt que coordination_entites ; Φ serait le mê…

| dimension | valeur C | valeur D |
|---|---|---|
| fonction (D1) | c1 [coordination_entites] « Joab and his army » | c1 [composition_scene] « Joab and his army » |

### `98B(CATILINE)69|en` (strate S20)

Commentaire C : Tiret et générique : gabarit (4.9), un seul référent. Départage D1 : les mots-clés ne gardent que « apotheosis » (synonymes, 3.2), alors que…

Commentaire D : Même schéma que l'exemplaire Hypéride : un seul référent, le générique en type de plus. « classical history » se décompose. Doute léger sur…

| dimension | valeur C | valeur D |
|---|---|---|
| fonction (D1) | c2 [variante_alternative] « apotheosis, deification » | c2 [enumeration] « apotheosis, deification » |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | C | D | formes différentes |
|---|---|---|---|---|
| 11H(JEROME)51\|en | S19 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11HH(PETRONILLA)84\|fr | S8 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11I62(JESUS SIRACH)5\|en | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | non |
| 12B64\|en | S15 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 31AA2623\|fr | S15 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 45C14(LANCE)\|fr | S11 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 48A7\|en | S0 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 71E431\|en | S18 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71F21865\|fr | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71H711\|en | S4 | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | schema_controle ; 1 lecture(s) ; 17 éléments/atomes | non |
| 84(PUSS IN BOOTS)\|fr | S5 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 84(THE BEAUTY AND THE BEAST)\|fr | S3 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 91B3\|fr | S16 | schema_controle ; 2 lecture(s) ; 4+3 éléments/atomes | schema_controle ; 2 lecture(s) ; 4+3 éléments/atomes | non |
| 97I\|fr | S9 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |

