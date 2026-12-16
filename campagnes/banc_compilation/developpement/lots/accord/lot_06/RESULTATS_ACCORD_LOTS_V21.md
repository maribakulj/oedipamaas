# Accord entre annotateurs P et Q, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule. 100 unités.

**Chiffres.** κ de la fonction, avec D8 : 0,928 [0,877 ; 0,974] ; sans D8 : 0,917 [0,860 ; 0,970] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 121 | 93,4 % | 0,928 | [0,877 ; 0,974] | oui | oui |
| sans D8 | 106 | 92,5 % | 0,917 | [0,860 ; 0,970] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | P | Q |
|---|---|---|
| constructions | 120 | 116 |
| appariées | 115 | 115 |
| non appariées | 5 | 1 |

Parmi les 115 appariées, 108 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 121 | 93,4 % | 0,928 | [0,877 ; 0,974] |
| avec D8 | recouvrement non vide | 121 | 93,4 % | 0,928 | [0,877 ; 0,974] |
| sans D8 | ensembles égaux | 106 | 92,5 % | 0,917 | [0,860 ; 0,970] |
| sans D8 | recouvrement non vide | 106 | 92,5 % | 0,917 | [0,860 ; 0,970] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées P | non appariées Q | accords de fonction |
|---|---|---|---|---|---|
| D1 | 34 | 33 | 1 | 0 | 31 |
| D2 | 13 | 13 | 0 | 0 | 13 |
| D3 | 5 | 5 | 0 | 0 | 5 |
| D4 | 16 | 12 | 3 | 1 | 12 |
| D5 | 3 | 3 | 0 | 0 | 3 |
| D6 | 9 | 9 | 0 | 0 | 9 |
| D7 | 2 | 2 | 0 | 0 | 2 |
| D8 | 15 | 15 | 0 | 0 | 15 |
| D9 | 17 | 17 | 0 | 0 | 17 |
| D11 | 4 | 4 | 0 | 0 | 4 |
| D12 | 2 | 2 | 0 | 0 | 2 |
| D13 | 1 | 0 | 1 | 0 | 0 |

Matrice de confusion de la fonction, avec D8 (lignes P, colonnes Q) ; `+` joint les fonctions d'un `choix` :

| P \ Q | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  |  |  |  |  |  |  | 1 |  |  |  |  |  |  |  |
| 2 autre |  | 2 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  | 1 | 8 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 deux_points_aspects |  |  |  | 17 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 ellipse | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 enumeration |  |  |  |  |  | 8 |  |  |  |  |  |  |  |  |  |  | 1 |
| 7 epithetes_coordonnees |  |  |  |  |  |  | 5 |  |  |  |  |  |  |  |  |  |  |
| 8 genre |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |
| 9 numeral |  |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |
| 10 possession_parente | 3 |  |  |  |  |  |  |  |  | 12 |  |  |  |  |  |  |  |
| 11 reference_texte |  |  |  |  |  |  |  |  |  |  | 9 |  |  |  |  |  |  |
| 12 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |
| 13 relation_personnages |  |  |  |  |  |  |  |  |  |  |  |  | 13 |  |  |  |  |
| 14 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |  |
| 15 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 3 |  |  |
| 16 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 15 |  |
| 17 variante_alternative | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 8 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. P | non app. Q | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 115 | 5 | 1 | 0,928 | 0,917 |
| sans_mots_vides | 115 | 5 | 1 | 0,928 | 0,917 |
| seuil_jaccard_0.5 | 114 | 6 | 2 | 0,910 | 0,897 |
| etendue_seule_(alignement_v1) | 115 | 5 | 1 | 0,928 | 0,917 |

Précisions (paires de même fonction dont un côté porte une précision) : 68 paires, accord brut 94,1 %, κ 0,933.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 99,0 % | 0,964 | [0,872 ; 1,000] |
| multiensemble des classes égal | 100 | 98,0 % | 0,934 | [0,822 ; 1,000] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 15 | 1 |  |
| representable_equivalente |  | 83 |  |
| representable_seulement_plus_forte |  |  | 1 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,662 ; accord brut = 99,0 % (100 unités). Matrice (lignes P, colonnes Q) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 98 | 1 |
| intrinseque |  | 1 |

Unités en désaccord : `71D1833|en` (P aucune, 1 lect. ; Q intrinseque, 2 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 54 / 100 | 54,0 % | 0 | 54,0 % |
| avec marque difference/non_distinctif | 52 / 100 | 52,0 % | 0 | 52,0 % |
| nom : ensemble trié de toutes les clés | 54 / 100 | 54,0 % | 0 | 54,0 % |
| témoin : sans conversion E7 (normalisation v1) | 54 / 100 | 54,0 % |  | n.d. |

## 5. Confiance (lignes P, colonnes Q)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 31 | 23 |  |
| moyenne | 4 | 32 | 8 |
| basse |  |  | 2 |

Accord brut 65,0 % ; κ 0,383 ; P plus confiant : 31 ; Q plus confiant : 4.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 7 | 5/5 | 7/7 | 7/7 | 7/7 | 4/7 | 5/7 | 0 |
| S1 | 4 | 4/4 | 4/4 | 4/4 | 4/4 | 2/4 | 2/4 | 0 |
| S2 | 7 | 8/9 | 6/7 | 7/7 | 7/7 | 5/7 | 5/7 | 1 |
| S3 | 4 | 5/5 | 4/4 | 4/4 | 4/4 | 3/4 | 2/4 | 0 |
| S4 | 4 | 3/3 | 4/4 | 4/4 | 4/4 | 1/4 | 4/4 | 0 |
| S5 | 6 | 20/22 | 4/6 | 5/6 | 6/6 | 2/6 | 3/6 | 3 |
| S6 | 5 | 7/8 | 4/5 | 5/5 | 5/5 | 4/5 | 3/5 | 1 |
| S7 | 13 | 9/11 | 11/13 | 13/13 | 12/13 | 7/13 | 8/13 | 4 |
| S9 | 5 | 6/6 | 5/5 | 5/5 | 5/5 | 1/5 | 4/5 | 0 |
| S10 | 6 | 6/6 | 6/6 | 6/6 | 6/6 | 3/6 | 4/6 | 0 |
| S11 | 1 | 2/2 | 1/1 | 1/1 | 1/1 | 0/1 | 0/1 | 0 |
| S12 | 2 | 4/4 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S13 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 0 |
| S14 | 8 | 8/8 | 8/8 | 8/8 | 8/8 | 2/8 | 5/8 | 0 |
| S15 | 3 | 5/7 | 2/3 | 3/3 | 3/3 | 0/3 | 1/3 | 2 |
| S16 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 0/2 | 2/2 | 0 |
| S17 | 6 | 1/1 | 6/6 | 6/6 | 6/6 | 5/6 | 6/6 | 0 |
| S18 | 4 | 1/1 | 4/4 | 4/4 | 4/4 | 3/4 | 1/4 | 0 |
| S19 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S20 | 1 | 2/2 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S21 | 4 | 2/2 | 4/4 | 4/4 | 4/4 | 4/4 | 2/4 | 0 |
| S22 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S23 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |

Désaccords (total 11) par strate : S7 (4), S5 (3), S15 (2), S2 (1), S6 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `33CC333|fr` (strate S5)

Commentaire P : Deux parents (33C333 : choix entre richesse et jeunesse ; 33CC33 : femme faisant son choix) : tout non distinctif. D2 relevé par le déclench…

Commentaire Q : Deux parents (4.10) : 33C333 donne le choix et ses deux options, 33CC33 la femme qui choisit : tout non distinctif. Doute : D2 relevé par «…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (D1) | c2 [coordination_entites] « richesse et jeunesse » | c2 [autre] « richesse et jeunesse » |

### `45B433|fr` (strate S15)

Commentaire P : Doute : « autres » se lit d'abord par rapport aux termes cités (medals and other marks) ; je suis le 4.5 (precision autres, residu sauf les…

Commentaire Q : Doute : le « autres » du libellé se rapporte à « décorations, médailles » (liste), mais le guide fixe l'élément residu par rapport aux sœurs…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (D1) | c2 [enumeration] « décorations, médailles et autres marques d'honneur militaire » | c1 [variante_alternative] « décorations, médailles et autres marques d'honneur militaire » |
| fonction (construction sans correspondante chez Q ; D1) | c1 [variante_alternative] « décorations, médailles » | absente |

### `71D1833|en` (strate S7)

Commentaire P : « preparations for the feast » : nom d'action + for + chose : événement et relation « for » (aucun rôle). Aucun participant figuré autre que…

Commentaire Q : Rattachement de « at Joseph's house » : au banquet (« the feast at … ») ou aux préparatifs. Rien dans la feuille n'exclut l'un : l'autre lan…

| dimension | valeur P | valeur Q |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente | representable_equivalente\|representable_equivalente |
| ambiguite | aucune | intrinseque |

### `71L122|en` (strate S7)

Commentaire P : Doute : « 's » est lexicalement un D4 (2.1), même après un nom d'action (la restriction du 3.7 ne vise que « of », « de ») : D4 relevé, rela…

Commentaire Q : « 's » après un nom d'action : traité comme « of » + nom d'action (3.7) : pas de D4, un événement avec rôles. Ce cas n'est pas réglé par le…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (construction sans correspondante chez Q ; D4) | c2 [possession_parente] « Abijah's war » | absente |

### `73D322|fr` (strate S4)

Commentaire P : « éventuellement » n'est pas dans la liste du 5.9, mais a le même sens que « possibly » : Hanne en facultatif ; « ainsi que » n'est pas un d…

Commentaire Q : Hanne (« éventuellement ») et le soldat (« il se peut que ») sont facultatifs (5.9) : hors de Φ et hors constructions. « devant » n'est pas…

| dimension | valeur P | valeur Q |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `73F2147|en` (strate S7)

Commentaire P : « after … » : préposition de temps, pas une construction (2.1) ; Φ : relation « after » de la condamnation vers la découverte. « Peter's esc…

Commentaire Q : « Peter's escape » : « 's » devant un nom d'action : événement, pas de D4 (même choix que 71L122). « after » : préposition de temps, relatio…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (construction sans correspondante chez Q ; D4) | c2 [possession_parente] « Peter's escape » | absente |

### `83(OVID, Metamorphoses II:508-530)|en` (strate S5)

Commentaire P : Le D1 est une coprésence (3.3), le verbe fait le D2. Le parent ne nomme ni Junon, ni Téthys, ni Océanus : différences. La notation désigne u…

Commentaire Q : Le passage « II:508-530 » est dans la notation, non dans le libellé : pas de D6 ni de D8. Précision designation_d_episode : le parent est un…

| dimension | valeur P | valeur Q |
|---|---|---|
| precision (coordination_entites) | coordination_entites=copresence | coordination_entites=designation_d_episode |

### `83(OVID, Metamorphoses V:385-424)|en` (strate S5)

Commentaire P : Doute : « Calliope sings: » peut aussi se lire comme discours rapporté (contenu non figuré, 5.6) ; aucune source de la feuille ne l'exclut,…

Commentaire Q : Doute sur le « : » : catégorie (scène + description, tout figuré) retenue ; une lecture « chant, contenu non figuré » (5.6) est possible, no…

| dimension | valeur P | valeur Q |
|---|---|---|
| precision (deux_points_aspects) | deux_points_aspects=contexte_restrictif | deux_points_aspects=categorie |

### `92C35|fr` (strate S2)

Commentaire P : Portée des adjectifs postposés (ellipse tete_seule, 3.11) : aucune source n'exclut la lecture « sur relations seulement » ; la sœur 92C34 au…

Commentaire Q : Portée des adjectifs (postposés en français) : sur « activités et relations » ensemble, ou sur « relations » seulement. L'anglais les place…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (construction sans correspondante chez Q ; D13) | c3 [ellipse] « activités » | absente |

### `94L4116|en` (strate S6)

Commentaire P : « fight with » : « with » régi par le nom d'action : co_agent (3.5) ; lecture plus forte. « Hercules' » : le génitif saxon, D4 par le lexica…

Commentaire Q : « 's » devant un nom d'action : pas de D4 (même choix que 71L122). « fight with » : participant en co_agent (3.5), donc plus forte. Hercule…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (construction sans correspondante chez Q ; D4) | c2 [possession_parente] « Hercules' fight » | absente |

### `98B(JUBELLIUS TAUREA, T.)68|fr` (strate S5)

Commentaire P : Libellé narratif long. Écrit : événements, rôles, possessions, discours-contenu en concept (5.6). Choix non réglés par le guide : « Sénat »…

Commentaire Q : Clé de la notation écrite « JUBELLIUS TAUREA T. » (virgule refusée par cle_nom). Unité très chargée : « pour montrer qu'il préfère… » est éc…

| dimension | valeur P | valeur Q |
|---|---|---|
| fonction (construction sans correspondante chez P ; D4) | absente | c9 [possession_parente] « la clémence du Sénat » |
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `98C(CORNELIA)51|en` (strate S5)

Commentaire P : Doute sur le numéral : les deux fils nommés sont deux référents distincts, ce qui écrit « two » sans élément nombre ; je ne tranche pas entr…

Commentaire Q : Les deux fils sont écrits comme deux référents nommés, distincts (« au moins k » = k référents, 4.6), sans collection ni élément nombre. « T…

| dimension | valeur P | valeur Q |
|---|---|---|
| precision (numeral) | numeral=epithete_d_un_ensemble | numeral=cardinalite_figuree |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | P | Q | formes différentes |
|---|---|---|---|---|
| 11H(BONAVENTURA)\|en | S3 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 11H(GILES)1\|fr | S2 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(GREGORY)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 11H(HOMOBONUS)13\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(JUDOC)\|fr | S1 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(LAMBERT)\|en | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(PHILIP BENIZZI)\|fr | S4 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11H(SIMON STOCK)81\|en | S19 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 11S711\|en | S16 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 12A52111\|fr | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25F37(TROCHILUS)\|fr | S1 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F38(BUSTARD)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25FF24(BISON)\|en | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 25FF26(WOMBAT)\|fr | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 25G31(JUNIPER)\|fr | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25II155\|fr | S16 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 26F22\|en | S17 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 31A26212\|fr | S15 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 33CC333\|fr | S5 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 41AA193\|en | S14 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 43C941\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 44G171\|en | S2 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 45B433\|fr | S15 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 48AA98312\|fr | S22 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 48CC73513\|fr | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 71D1833\|en | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 2 lecture(s) ; 8+8 éléments/atomes | non |
| 71E1112\|fr | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71E126\|fr | S10 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71F21882\|fr | S0 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 71L122\|en | S7 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71M54\|en | S0 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 73A2354\|en | S7 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 73C7477\|fr | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 73D322\|fr | S4 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 73F2147\|en | S7 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | non |
| 73F2236\|en | S10 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73F223812\|fr | S7 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 83(OVID, Metamorphoses V:385-424)\|en | S5 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 92I7117\|en | S9 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 92LL7141\|en | S15 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 94L3322\|fr | S0 | schema_controle ; 1 lecture(s) ; 15 éléments/atomes | schema_controle ; 1 lecture(s) ; 14 éléments/atomes | non |
| 94L4116\|en | S6 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 97O8\|fr | S11 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 98B(ALEXANDER THE GREAT)5341\|en | S7 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 98B(JUBELLIUS TAUREA, T.)68\|fr | S5 | schema_controle ; 1 lecture(s) ; 30 éléments/atomes | schema_controle ; 1 lecture(s) ; 28 éléments/atomes | non |
| 98C(CORNELIA)51\|en | S5 | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | schema_controle ; 1 lecture(s) ; 26 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne P -> colonne Q) |
|---|---|---|
| absente / possession_parente | 4 | absente -> possession_parente : 1; possession_parente -> absente : 3 |
| absente / ellipse | 1 | ellipse -> absente : 1 |
| absente / variante_alternative | 1 | variante_alternative -> absente : 1 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | enumeration -> variante_alternative : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne P -> colonne Q) |
|---|---|---|
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | enumeration -> variante_alternative : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne P -> colonne Q) |
|---|---|---|
| absente / possession_parente | 4 | absente -> possession_parente : 1; possession_parente -> absente : 3 |
| absente / ellipse | 1 | ellipse -> absente : 1 |
| absente / variante_alternative | 1 | variante_alternative -> absente : 1 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | enumeration -> variante_alternative : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne P -> colonne Q) |
|---|---|---|
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | enumeration -> variante_alternative : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 54 | 54 | 100 |
| avec marque | 52 | 52 | 100 |

Unités concernées par la clé de notation : 2. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 98B(TORQUATUS, T.M.)2\|fr | TORQUATUS, T.M. | oui | oui | P : [[["TORQUATUS T.M.", "TITUS MANLIUS TORQUATUS"]]] ; Q : [[["TORQUATUS T.M.", "TITUS MANLIUS TORQUATUS"]]] | P : [["TORQUATUS T.M."]] ; Q : [["TORQUATUS T.M."]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 98B(JUBELLIUS TAUREA, T.)68\|fr | JUBELLIUS TAUREA, T. | non | non | P : [[["JUBELLIUS TAUREA T.", "T. JUBELLIUS TAUREA"], ["FULVIUS FLACCUS"]]] ; Q : [[["JUBELLIUS TAUREA T.", "T. JUBELLIUS TAUREA"], ["FULVIUS FLACCUS"]]] | P : [["JUBELLIUS TAUREA T."]] ; Q : [["JUBELLIUS TAUREA T."]] |

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. P / Q | appariées | non app. P / Q | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 6 | 6 / 6 | 6 | 0 / 0 | 1,000 | [1,000 ; 1,000] | 1,000 | [1,000 ; 1,000] | 1,000 | n.d. | 4 / 6 | 4 / 6 |
| strate | 94 | 114 / 110 | 109 | 5 / 1 | 0,924 | [0,870 ; 0,970] | 0,914 | [0,854 ; 0,966] | 0,962 | 0,662 | 50 / 94 | 50 / 94 |

Accord brut de la fonction, avec D8 : F11 : 100,0 % ; strate : 93,0 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. P / Q | appariées | non app. P / Q | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 56 | 64 / 61 | 61 | 3 / 0 | 0,948 | [0,883 ; 1,000] | 0,938 | [0,861 ; 1,000] | 1,000 | 0,000 | 36 / 56 | 36 / 56 |
| fr | 44 | 56 / 55 | 54 | 2 / 1 | 0,903 | [0,816 ; 0,978] | 0,892 | [0,799 ; 0,975] | 0,920 | 1,000 | 18 / 44 | 18 / 44 |

Accord brut de la fonction, avec D8 : en : 95,3 % ; fr : 91,2 %.

