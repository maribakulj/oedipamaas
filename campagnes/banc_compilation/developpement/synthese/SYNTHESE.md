# Synthèse quantitative de l'adjudication du banc de compilation (développement, dix lots)

Produite par `outils/banc_compilation/synthese_adjudication.py` (mesure seule : aucune fiche, aucune décision, aucune référence n'est modifiée). Les règles de classement des causes sont dans `LISEZMOI.md`. Tableaux détaillés : les CSV du dossier.

**Deux mesures seulement** sur les cinq que la propriétaire distingue : l'accord inter-annotateurs (§ 1, rappelé, non recalculé) et la justesse des annotations (§ 3 à § 6). La qualité des connaissances lexicales, la fidélité de la compilation et la précision de l'indexation ne sont pas mesurées ici ; les seuils de 4 % et 10 % de l'indexation libre ne sont pas concernés.

## 0. Périmètre

- Unités du développement : 993. À adjuger (relevé, E-5 compris) : 472. Décidées : **470**. Non tranchées (O-18 et question du « nom d'action ») : **2**, comptées à part et hors de tous les taux : 207485a9 (11FF4322, fr, lot 05), 7195d83c (43C3963, en, lot 10).
- Unités sans désaccord, non adjugées : 521. Elles ont pour référence la fiche commune ; **leur justesse n'est pas mesurée** (un accord ne prouve pas la justesse, ERRATA E-1 ; seules les unités venues par O-4 sont rouvertes sur le point non conforme).
- Points de décision : **893** (un point par désaccord adjugé, ou par accord rouvert). Fiches adjugées : 940 (2 par unité décidée).
- Annotateurs : lettres préfixées `ann_` (l'annotateur « X » du lot 09 est `ann_X` ; les fiches anonymes sont X et Y). Levée de l'anonymat : `adjudication/correspondance_xy.tsv`.

## 1. Accord inter-annotateurs existant (rappel, non recalculé)

Source : `lots/accord/lot_NN/` et `lots/accord/combine_01_10/` (mesure faite avant l'adjudication, sur les fiches initiales). IC bootstrap sur les unités. Les annotateurs sont les deux de chaque lot ; la ligne « dix lots » les réunit.

| périmètre | unités | κ fonction (avec D8) | IC 95 % | κ fonction (sans D8) | κ représentabilité | κ ambiguïté |
|---|---|---|---|---|---|---|
| lot_01 | 100 | 0.895 | [0.838 ; 0.947] | 0.878 | 0.885 | 0.651 |
| lot_02 | 100 | 0.907 | [0.848 ; 0.959] | 0.902 | 0.968 | 0.740 |
| lot_03 | 100 | 0.937 | [0.885 ; 0.976] | 0.944 | 0.970 | 0.490 |
| lot_04 | 100 | 0.951 | [0.890 ; 1.000] | 0.942 | 0.936 | 0.556 |
| lot_05 | 100 | 0.898 | [0.853 ; 0.944] | 0.887 | 0.952 | 0.390 |
| lot_06 | 100 | 0.928 | [0.877 ; 0.974] | 0.917 | 0.964 | 0.662 |
| lot_07 | 100 | 0.921 | [0.874 ; 0.964] | 0.908 | 0.834 | 1.000 |
| lot_08 | 100 | 0.922 | [0.866 ; 0.967] | 0.925 | 0.906 | 0.740 |
| lot_09 | 100 | 0.921 | [0.874 ; 0.963] | 0.906 | 0.977 | 0.481 |
| lot_10 | 93 | 0.844 | [0.785 ; 0.907] | 0.828 | 0.967 | 0.795 |
| dix lots | 993 | 0.911 | [0.895 ; 0.926] | 0.902 | 0.938 | 0.645 |

Le κ de la fonction mesure l'accord sur les fonctions des constructions appariées ; il ne dit rien de la justesse. Le κ d'ambiguïté (0,645 sur les dix lots) est le plus bas ; il varie de 0,39 à 1,00 selon le lot.

## 2. Causes des points de décision

Quatre catégories, règle déterministe (voir `LISEZMOI.md`). Un point en cause `erreur_annotateur` n'est pas le seul qui compte pour la justesse : le classement de l'arbitre (`erreur_annotation`, `erreur_des_deux`) fixe qui est fautif, quelle que soit la cause.

| ensemble | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| tous les points | 470 | 893 | 749 (83,9 % [81,3 % ; 86,1 %]) | 184 (20,6 % [18,1 % ; 23,4 %]) | 55 (6,2 % [4,8 % ; 7,9 %]) | 0 (0,0 % [0,0 % ; 0,4 %]) | 654 (73,2 % [70,2 % ; 76,0 %]) | 51 |

Par classement de l'arbitre :

| classement | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| desaccord_de_forme | — | 135 | 0 (0,0 % [0,0 % ; 2,8 %]) | 135 (100,0 % [97,2 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 2,8 %]) | 0 (0,0 % [0,0 % ; 2,8 %]) | 0 (0,0 % [0,0 % ; 2,8 %]) | 4 |
| erreur_annotation | — | 623 | 623 (100,0 % [99,4 % ; 100,0 %]) | 38 (6,1 % [4,5 % ; 8,3 %]) | 33 (5,3 % [3,8 % ; 7,3 %]) | 0 (0,0 % [0,0 % ; 0,6 %]) | 552 (88,6 % [85,9 % ; 90,9 %]) | 34 |
| erreur_des_deux | — | 126 | 126 (100,0 % [97,0 % ; 100,0 %]) | 2 (1,6 % [0,4 % ; 5,6 %]) | 22 (17,5 % [11,8 % ; 25,0 %]) | 0 (0,0 % [0,0 % ; 3,0 %]) | 102 (81,0 % [73,2 % ; 86,9 %]) | 12 |
| intrinseque | — | 9 | 0 (0,0 % [0,0 % ; 29,9 %]) | 9 (100,0 % [70,1 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 29,9 %]) | 0 (0,0 % [0,0 % ; 29,9 %]) | 0 (0,0 % [0,0 % ; 29,9 %]) | 1 |

Par type de point :

| point | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| ambiguite | — | 20 | 14 (70,0 % [48,1 % ; 85,5 %]) | 6 (30,0 % [14,5 % ; 51,9 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 14 (70,0 % [48,1 % ; 85,5 %]) | 1 |
| cN.etendue | — | 41 | 41 (100,0 % [91,4 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 8,6 %]) | 0 (0,0 % [0,0 % ; 8,6 %]) | 0 (0,0 % [0,0 % ; 8,6 %]) | 41 (100,0 % [91,4 % ; 100,0 %]) | 2 |
| cN.fonctions | — | 43 | 19 (44,2 % [30,4 % ; 58,9 %]) | 25 (58,1 % [43,3 % ; 71,6 %]) | 1 (2,3 % [0,4 % ; 12,1 %]) | 0 (0,0 % [0,0 % ; 8,2 %]) | 17 (39,5 % [26,4 % ; 54,4 %]) | 8 |
| constructions | — | 93 | 93 (100,0 % [96,0 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 4,0 %]) | 0 (0,0 % [0,0 % ; 4,0 %]) | 0 (0,0 % [0,0 % ; 4,0 %]) | 93 (100,0 % [96,0 % ; 100,0 %]) | 9 |
| lN.phi | — | 542 | 431 (79,5 % [75,9 % ; 82,7 %]) | 135 (24,9 % [21,5 % ; 28,7 %]) | 28 (5,2 % [3,6 % ; 7,4 %]) | 0 (0,0 % [0,0 % ; 0,7 %]) | 379 (69,9 % [65,9 % ; 73,6 %]) | 29 |
| lN.representabilite | — | 26 | 25 (96,2 % [81,1 % ; 99,3 %]) | 1 (3,8 % [0,7 % ; 18,9 %]) | 25 (96,2 % [81,1 % ; 99,3 %]) | 0 (0,0 % [0,0 % ; 12,9 %]) | 0 (0,0 % [0,0 % ; 12,9 %]) | 1 |
| lectures | — | 4 | 2 (50,0 % [15,0 % ; 85,0 %]) | 2 (50,0 % [15,0 % ; 85,0 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 2 (50,0 % [15,0 % ; 85,0 %]) | 0 |
| marquage:eN | — | 124 | 124 (100,0 % [97,0 % ; 100,0 %]) | 15 (12,1 % [7,5 % ; 19,0 %]) | 1 (0,8 % [0,1 % ; 4,4 %]) | 0 (0,0 % [0,0 % ; 3,0 %]) | 108 (87,1 % [80,1 % ; 91,9 %]) | 1 |

**Causes incertaines : 51 points sur 893** (liste complète : `points_incertains.csv`). Raisons (un point peut en avoir plusieurs) : accord_rouvert_incertain 3, causes_concurrentes 1, dependance_heuristique 8, erratum_unite 29, fonction_autre 7, limite_dans_le_motif_seul 4, ressource_citee_sans_effet 1.

Dépendances à une question ouverte (points concernés ; un point peut en porter deux) :

| question | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| O-15 | — | 21 | 19 (90,5 % [71,1 % ; 97,3 %]) | 20 (95,2 % [77,3 % ; 99,2 %]) | 1 (4,8 % [0,8 % ; 22,7 %]) | 0 (0,0 % [0,0 % ; 15,5 %]) | 0 (0,0 % [0,0 % ; 15,5 %]) | 2 |
| O-17 | — | 4 | 3 (75,0 % [30,1 % ; 95,4 %]) | 4 (100,0 % [51,0 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 1 |
| implique_6 | — | 15 | 15 (100,0 % [79,6 % ; 100,0 %]) | 15 (100,0 % [79,6 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 20,4 %]) | 0 (0,0 % [0,0 % ; 20,4 %]) | 0 (0,0 % [0,0 % ; 20,4 %]) | 0 |
| sorte_nom_action | — | 5 | 5 (100,0 % [56,6 % ; 100,0 %]) | 5 (100,0 % [56,6 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 0 |

O-16 et O-18 : aucun point décidé n'en dépend (O-16 ne s'applique qu'à des accords non rouverts ; O-18 ne touche que l'unité non tranchée).

## 3. Justesse des annotations (sur les points adjugés)

**Lecture.** Le taux d'erreur est **conditionnel au désaccord** : chaque point adjugé est un désaccord entre X et Y (ou un accord rouvert), de sorte qu'au moins une fiche a tort dans la plupart des cas par construction. Ce n'est pas un taux d'erreur sur l'ensemble des annotations. « En erreur » = classement `erreur_annotation` ou `erreur_des_deux`. Les points `desaccord_de_forme` et `intrinseque` ne sont pas des erreurs.

| variante | points | en erreur | taux [IC Wilson 95 %] |
|---|---|---|---|
| tous les points | 893 | 749 | 83,9 % [81,3 % ; 86,1 %] |
| hors marquage (mineur) | 769 | 625 | 81,3 % [78,4 % ; 83,9 %] |
| décisions fondées sur le texte du guide seul (O-11) | 608 | 502 | 82,6 % [79,3 % ; 85,4 %] |
| hors accords rouverts (O-9, O-4, O-14) | 839 | 698 | 83,2 % [80,5 % ; 85,6 %] |
| hors dépendances à une question ouverte | 841 | 702 | 83,5 % [80,8 % ; 85,8 %] |

**Fiches entièrement justes après adjudication** (parmi les 940 fiches des unités décidées ; une fiche est juste si aucun point ne la désigne fautive) :

| variante de faute | fiches | entièrement justes | taux [IC Wilson 95 %] |
|---|---|---|---|
| toute faute | 940 | 379 | 40,3 % [37,2 % ; 43,5 %] |
| hors fautes de marquage | 940 | 433 | 46,1 % [42,9 % ; 49,3 %] |
| fautes fondées sur le texte du guide seul (O-11) | 940 | 554 | 58,9 % [55,8 % ; 62,0 %] |
| hors accords rouverts | 940 | 429 | 45,6 % [42,5 % ; 48,8 %] |

O-11 : la justesse au sens strict ne se mesure qu'avec les décisions fondées sur le texte du guide seul ; celles qui citent une règle du journal (R-n, ou A<n>-k du motif, O-13) mesurent l'écart à des critères nés pendant l'adjudication.

## 4. Par annotateur

Points jugés : tous les points adjugés des unités de l'annotateur (chaque point juge les deux fiches). Points fautifs : ceux dont `erreur_de` le désigne. Fiches entièrement justes : parmi les fiches de l'annotateur dans les unités décidées de son lot.

| annotateur | lot | unités | points jugés | points fautifs | taux d'erreur [IC 95 %] | dont texte seul | fiches justes | taux de fiches justes [IC 95 %] |
|---|---|---|---|---|---|---|---|---|
| ann_E | 01 | 49 | 86 | 26 | 30,2 % [21,5 % ; 40,6 %] | 14 | 35 | 71,4 % [57,6 % ; 82,2 %] |
| ann_F | 01 | 49 | 86 | 49 | 57,0 % [46,4 % ; 66,9 %] | 32 | 21 | 42,9 % [30,0 % ; 56,7 %] |
| ann_G | 02 | 47 | 100 | 49 | 49,0 % [39,4 % ; 58,7 %] | 45 | 22 | 46,8 % [33,3 % ; 60,8 %] |
| ann_H | 02 | 47 | 100 | 49 | 49,0 % [39,4 % ; 58,7 %] | 36 | 13 | 27,7 % [16,9 % ; 41,8 %] |
| ann_I | 03 | 49 | 88 | 56 | 63,6 % [53,2 % ; 72,9 %] | 40 | 15 | 30,6 % [19,5 % ; 44,5 %] |
| ann_J | 03 | 49 | 88 | 43 | 48,9 % [38,7 % ; 59,1 %] | 26 | 17 | 34,7 % [22,9 % ; 48,7 %] |
| ann_K | 04 | 42 | 72 | 37 | 51,4 % [40,1 % ; 62,6 %] | 29 | 19 | 45,2 % [31,2 % ; 60,1 %] |
| ann_M | 04 | 42 | 72 | 31 | 43,1 % [32,3 % ; 54,6 %] | 25 | 20 | 47,6 % [33,4 % ; 62,3 %] |
| ann_N | 05 | 41 | 85 | 37 | 43,5 % [33,5 % ; 54,1 %] | 29 | 18 | 43,9 % [29,9 % ; 59,0 %] |
| ann_O | 05 | 41 | 85 | 33 | 38,8 % [29,2 % ; 49,5 %] | 20 | 18 | 43,9 % [29,9 % ; 59,0 %] |
| ann_P | 06 | 52 | 94 | 45 | 47,9 % [38,1 % ; 57,9 %] | 28 | 22 | 42,3 % [29,9 % ; 55,8 %] |
| ann_Q | 06 | 52 | 94 | 42 | 44,7 % [35,0 % ; 54,7 %] | 22 | 24 | 46,2 % [33,3 % ; 59,5 %] |
| ann_R | 07 | 50 | 88 | 41 | 46,6 % [36,5 % ; 56,9 %] | 32 | 27 | 54,0 % [40,4 % ; 67,0 %] |
| ann_T | 07 | 50 | 88 | 41 | 46,6 % [36,5 % ; 56,9 %] | 25 | 20 | 40,0 % [27,6 % ; 53,8 %] |
| ann_U | 08 | 47 | 96 | 65 | 67,7 % [57,8 % ; 76,2 %] | 29 | 8 | 17,0 % [8,9 % ; 30,1 %] |
| ann_V | 08 | 47 | 96 | 44 | 45,8 % [36,2 % ; 55,8 %] | 27 | 17 | 36,2 % [24,0 % ; 50,5 %] |
| ann_W | 09 | 47 | 97 | 48 | 49,5 % [39,7 % ; 59,3 %] | 30 | 16 | 34,0 % [22,2 % ; 48,3 %] |
| ann_X | 09 | 47 | 97 | 40 | 41,2 % [32,0 % ; 51,2 %] | 31 | 17 | 36,2 % [24,0 % ; 50,5 %] |
| ann_Y | 10 | 46 | 87 | 59 | 67,8 % [57,4 % ; 76,7 %] | 30 | 9 | 19,6 % [10,7 % ; 33,2 %] |
| ann_Z | 10 | 46 | 87 | 40 | 46,0 % [35,9 % ; 56,4 %] | 22 | 21 | 45,7 % [32,2 % ; 59,8 %] |

Causes des fautes de chaque annotateur : `synthese_annotateur.csv` (colonnes `fautes_*`). Les annotateurs d'un même lot sont jugés par le même arbitre, sur les mêmes unités : l'écart entre deux annotateurs d'une paire est plus fiable que l'écart entre deux lots.

## 5. Par langue, lot, construction, famille iconographique

### Par langue

| langue | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| en | 249 | 450 | 380 (84,4 % [80,8 % ; 87,5 %]) | 92 (20,4 % [17,0 % ; 24,4 %]) | 22 (4,9 % [3,3 % ; 7,3 %]) | 0 (0,0 % [0,0 % ; 0,8 %]) | 336 (74,7 % [70,5 % ; 78,5 %]) | 20 |
| fr | 221 | 443 | 369 (83,3 % [79,5 % ; 86,5 %]) | 92 (20,8 % [17,2 % ; 24,8 %]) | 33 (7,4 % [5,4 % ; 10,3 %]) | 0 (0,0 % [0,0 % ; 0,9 %]) | 318 (71,8 % [67,4 % ; 75,8 %]) | 31 |

Langue × cause (part de la ligne) : `croise_langue_cause.csv`.

| langue | interpretation | limite_langage | erreur_ressource | erreur_annotateur |
|---|---|---|---|---|
| en | 92 / 450 (20,4 % [17,0 % ; 24,4 %]) | 22 / 450 (4,9 % [3,3 % ; 7,3 %]) | 0 / 450 (0,0 % [0,0 % ; 0,8 %]) | 336 / 450 (74,7 % [70,5 % ; 78,5 %]) |
| fr | 92 / 443 (20,8 % [17,2 % ; 24,8 %]) | 33 / 443 (7,4 % [5,4 % ; 10,3 %]) | 0 / 443 (0,0 % [0,0 % ; 0,9 %]) | 318 / 443 (71,8 % [67,4 % ; 75,8 %]) |

### Par lot

| lot | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| 01 | 49 | 86 | 63 (73,3 % [63,1 % ; 81,5 %]) | 23 (26,7 % [18,5 % ; 36,9 %]) | 5 (5,8 % [2,5 % ; 12,9 %]) | 0 (0,0 % [0,0 % ; 4,3 %]) | 58 (67,4 % [57,0 % ; 76,4 %]) | 11 |
| 02 | 47 | 100 | 88 (88,0 % [80,2 % ; 93,0 %]) | 12 (12,0 % [7,0 % ; 19,8 %]) | 5 (5,0 % [2,2 % ; 11,2 %]) | 0 (0,0 % [0,0 % ; 3,7 %]) | 83 (83,0 % [74,5 % ; 89,1 %]) | 5 |
| 03 | 49 | 88 | 75 (85,2 % [76,3 % ; 91,2 %]) | 13 (14,8 % [8,8 % ; 23,7 %]) | 7 (8,0 % [3,9 % ; 15,5 %]) | 0 (0,0 % [0,0 % ; 4,2 %]) | 68 (77,3 % [67,5 % ; 84,8 %]) | 2 |
| 04 | 42 | 72 | 59 (81,9 % [71,5 % ; 89,1 %]) | 13 (18,1 % [10,9 % ; 28,5 %]) | 4 (5,6 % [2,2 % ; 13,4 %]) | 0 (0,0 % [0,0 % ; 5,1 %]) | 55 (76,4 % [65,4 % ; 84,7 %]) | 6 |
| 05 | 41 | 85 | 60 (70,6 % [60,2 % ; 79,2 %]) | 27 (31,8 % [22,8 % ; 42,3 %]) | 6 (7,1 % [3,3 % ; 14,6 %]) | 0 (0,0 % [0,0 % ; 4,3 %]) | 52 (61,2 % [50,5 % ; 70,8 %]) | 5 |
| 06 | 52 | 94 | 75 (79,8 % [70,6 % ; 86,7 %]) | 21 (22,3 % [15,1 % ; 31,8 %]) | 4 (4,3 % [1,7 % ; 10,4 %]) | 0 (0,0 % [0,0 % ; 3,9 %]) | 69 (73,4 % [63,7 % ; 81,3 %]) | 1 |
| 07 | 50 | 88 | 77 (87,5 % [79,0 % ; 92,9 %]) | 24 (27,3 % [19,1 % ; 37,4 %]) | 9 (10,2 % [5,5 % ; 18,3 %]) | 0 (0,0 % [0,0 % ; 4,2 %]) | 55 (62,5 % [52,1 % ; 71,9 %]) | 6 |
| 08 | 47 | 96 | 87 (90,6 % [83,1 % ; 95,0 %]) | 19 (19,8 % [13,1 % ; 28,9 %]) | 8 (8,3 % [4,3 % ; 15,6 %]) | 0 (0,0 % [0,0 % ; 3,8 %]) | 69 (71,9 % [62,2 % ; 79,9 %]) | 1 |
| 09 | 47 | 97 | 83 (85,6 % [77,2 % ; 91,2 %]) | 25 (25,8 % [18,1 % ; 35,3 %]) | 2 (2,1 % [0,6 % ; 7,2 %]) | 0 (0,0 % [0,0 % ; 3,8 %]) | 70 (72,2 % [62,5 % ; 80,1 %]) | 6 |
| 10 | 46 | 87 | 82 (94,3 % [87,2 % ; 97,5 %]) | 7 (8,0 % [4,0 % ; 15,7 %]) | 5 (5,7 % [2,5 % ; 12,8 %]) | 0 (0,0 % [0,0 % ; 4,2 %]) | 75 (86,2 % [77,4 % ; 91,9 %]) | 8 |

### Par construction

Deux lectures, qui ne s'additionnent pas (un point peut porter sur plusieurs constructions, une unité en contient plusieurs).

**(a) Points qui portent sur une construction** (`constructions`, `cN.fonctions`, `cN.etendue`) : la construction est celle que le point nomme. « non_determinee » : le texte du point ne donne pas de déclencheur.

| construction | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| D1 — coordination | — | 82 | 61 (74,4 % [64,0 % ; 82,6 %]) | 22 (26,8 % [18,4 % ; 37,3 %]) | 1 (1,2 % [0,2 % ; 6,6 %]) | 0 (0,0 % [0,0 % ; 4,5 %]) | 59 (72,0 % [61,4 % ; 80,5 %]) | 11 |
| D2 — relation entre figures (verbe, participe, nom d'action) | — | 31 | 30 (96,8 % [83,8 % ; 99,4 %]) | 1 (3,2 % [0,6 % ; 16,2 %]) | 0 (0,0 % [0,0 % ; 11,0 %]) | 0 (0,0 % [0,0 % ; 11,0 %]) | 30 (96,8 % [83,8 % ; 99,4 %]) | 5 |
| D3 — « avec / with », « holding » entre une figure et une entité | — | 6 | 6 (100,0 % [61,0 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 6 (100,0 % [61,0 % ; 100,0 %]) | 0 |
| D4 — possession, parenté | — | 26 | 25 (96,2 % [81,1 % ; 99,3 %]) | 1 (3,8 % [0,7 % ; 18,9 %]) | 0 (0,0 % [0,0 % ; 12,9 %]) | 0 (0,0 % [0,0 % ; 12,9 %]) | 25 (96,2 % [81,1 % ; 99,3 %]) | 2 |
| D5 — rôle ou apparence (« as », « en », « comme ») | — | 6 | 6 (100,0 % [61,0 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 6 (100,0 % [61,0 % ; 100,0 %]) | 1 |
| D6 — référence à un texte | — | 2 | 2 (100,0 % [34,2 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 65,8 %]) | 0 (0,0 % [0,0 % ; 65,8 %]) | 0 (0,0 % [0,0 % ; 65,8 %]) | 2 (100,0 % [34,2 % ; 100,0 %]) | 0 |
| D7 — mot de genre | — | 3 | 3 (100,0 % [43,9 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 56,1 %]) | 0 (0,0 % [0,0 % ; 56,1 %]) | 0 (0,0 % [0,0 % ; 56,1 %]) | 3 (100,0 % [43,9 % ; 100,0 %]) | 0 |
| D8 — notation à nom, suffixe après la parenthèse | — | 9 | 8 (88,9 % [56,5 % ; 98,0 %]) | 1 (11,1 % [2,0 % ; 43,5 %]) | 0 (0,0 % [0,0 % ; 29,9 %]) | 0 (0,0 % [0,0 % ; 29,9 %]) | 8 (88,9 % [56,5 % ; 98,0 %]) | 0 |
| D9 — deux-points ou tilde d'aspects | — | 6 | 5 (83,3 % [43,6 % ; 97,0 %]) | 1 (16,7 % [3,0 % ; 56,4 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 0 (0,0 % [0,0 % ; 39,0 %]) | 5 (83,3 % [43,6 % ; 97,0 %]) | 0 |
| D10 — exclusion | — | 5 | 5 (100,0 % [56,6 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 5 (100,0 % [56,6 % ; 100,0 %]) | 0 |
| D11 — classe résiduelle | — | 7 | 7 (100,0 % [64,6 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 35,4 %]) | 0 (0,0 % [0,0 % ; 35,4 %]) | 0 (0,0 % [0,0 % ; 35,4 %]) | 7 (100,0 % [64,6 % ; 100,0 %]) | 0 |
| D12 — numéral | — | 5 | 4 (80,0 % [37,6 % ; 96,4 %]) | 1 (20,0 % [3,6 % ; 62,4 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 0 (0,0 % [0,0 % ; 43,4 %]) | 4 (80,0 % [37,6 % ; 96,4 %]) | 0 |
| D13 — ellipse | — | 20 | 20 (100,0 % [83,9 % ; 100,0 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 20 (100,0 % [83,9 % ; 100,0 %]) | 1 |

**(b) Exposition : tous les points des unités dont la fiche adjugée contient la construction** (unités et fiches comprises).

| construction | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| D1 — coordination | 202 | 451 | 372 (82,5 % [78,7 % ; 85,7 %]) | 92 (20,4 % [16,9 % ; 24,4 %]) | 32 (7,1 % [5,1 % ; 9,8 %]) | 0 (0,0 % [0,0 % ; 0,8 %]) | 327 (72,5 % [68,2 % ; 76,4 %]) | 32 |
| D2 — relation entre figures (verbe, participe, nom d'action) | 88 | 191 | 162 (84,8 % [79,0 % ; 89,2 %]) | 46 (24,1 % [18,6 % ; 30,6 %]) | 14 (7,3 % [4,4 % ; 11,9 %]) | 0 (0,0 % [0,0 % ; 2,0 %]) | 131 (68,6 % [61,7 % ; 74,7 %]) | 23 |
| D3 — « avec / with », « holding » entre une figure et une entité | 12 | 24 | 23 (95,8 % [79,8 % ; 99,3 %]) | 1 (4,2 % [0,7 % ; 20,2 %]) | 1 (4,2 % [0,7 % ; 20,2 %]) | 0 (0,0 % [0,0 % ; 13,8 %]) | 22 (91,7 % [74,2 % ; 97,7 %]) | 7 |
| D4 — possession, parenté | 69 | 169 | 152 (89,9 % [84,5 % ; 93,6 %]) | 26 (15,4 % [10,7 % ; 21,6 %]) | 14 (8,3 % [5,0 % ; 13,4 %]) | 0 (0,0 % [0,0 % ; 2,2 %]) | 129 (76,3 % [69,4 % ; 82,1 %]) | 15 |
| D5 — rôle ou apparence (« as », « en », « comme ») | 16 | 39 | 36 (92,3 % [79,7 % ; 97,3 %]) | 4 (10,3 % [4,1 % ; 23,6 %]) | 2 (5,1 % [1,4 % ; 16,9 %]) | 0 (0,0 % [0,0 % ; 9,0 %]) | 33 (84,6 % [70,3 % ; 92,8 %]) | 4 |
| D6 — référence à un texte | 38 | 62 | 55 (88,7 % [78,5 % ; 94,4 %]) | 13 (21,0 % [12,7 % ; 32,6 %]) | 5 (8,1 % [3,5 % ; 17,5 %]) | 0 (0,0 % [0,0 % ; 5,8 %]) | 44 (71,0 % [58,7 % ; 80,8 %]) | 5 |
| D7 — mot de genre | 13 | 25 | 19 (76,0 % [56,6 % ; 88,5 %]) | 6 (24,0 % [11,5 % ; 43,4 %]) | 0 (0,0 % [0,0 % ; 13,3 %]) | 0 (0,0 % [0,0 % ; 13,3 %]) | 19 (76,0 % [56,6 % ; 88,5 %]) | 0 |
| D8 — notation à nom, suffixe après la parenthèse | 105 | 258 | 205 (79,5 % [74,1 % ; 83,9 %]) | 59 (22,9 % [18,2 % ; 28,4 %]) | 20 (7,8 % [5,1 % ; 11,7 %]) | 0 (0,0 % [0,0 % ; 1,5 %]) | 179 (69,4 % [63,5 % ; 74,7 %]) | 21 |
| D9 — deux-points ou tilde d'aspects | 113 | 230 | 193 (83,9 % [78,6 % ; 88,1 %]) | 43 (18,7 % [14,2 % ; 24,2 %]) | 9 (3,9 % [2,1 % ; 7,3 %]) | 0 (0,0 % [0,0 % ; 1,6 %]) | 178 (77,4 % [71,6 % ; 82,3 %]) | 4 |
| D10 — exclusion | 16 | 53 | 37 (69,8 % [56,5 % ; 80,5 %]) | 16 (30,2 % [19,5 % ; 43,5 %]) | 0 (0,0 % [0,0 % ; 6,8 %]) | 0 (0,0 % [0,0 % ; 6,8 %]) | 37 (69,8 % [56,5 % ; 80,5 %]) | 0 |
| D11 — classe résiduelle | 21 | 39 | 26 (66,7 % [51,0 % ; 79,4 %]) | 13 (33,3 % [20,6 % ; 49,0 %]) | 3 (7,7 % [2,7 % ; 20,3 %]) | 0 (0,0 % [0,0 % ; 9,0 %]) | 23 (59,0 % [43,4 % ; 72,9 %]) | 0 |
| D12 — numéral | 30 | 75 | 65 (86,7 % [77,2 % ; 92,6 %]) | 14 (18,7 % [11,5 % ; 28,9 %]) | 9 (12,0 % [6,4 % ; 21,3 %]) | 0 (0,0 % [0,0 % ; 4,9 %]) | 52 (69,3 % [58,2 % ; 78,6 %]) | 2 |
| D13 — ellipse | 18 | 48 | 46 (95,8 % [86,0 % ; 98,8 %]) | 2 (4,2 % [1,2 % ; 14,0 %]) | 8 (16,7 % [8,7 % ; 29,6 %]) | 0 (0,0 % [0,0 % ; 7,4 %]) | 38 (79,2 % [65,7 % ; 88,3 %]) | 1 |
| aucune | 65 | 87 | 72 (82,8 % [73,5 % ; 89,3 %]) | 17 (19,5 % [12,6 % ; 29,1 %]) | 1 (1,1 % [0,2 % ; 6,2 %]) | 0 (0,0 % [0,0 % ; 4,2 %]) | 69 (79,3 % [69,6 % ; 86,5 %]) | 2 |

### Par famille iconographique

Division = premier chiffre de la notation Iconclass ; sous-famille = deux premiers caractères.

| division | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| 1 — Religion et Magie | 132 | 284 | 224 (78,9 % [73,8 % ; 83,2 %]) | 64 (22,5 % [18,1 % ; 27,7 %]) | 12 (4,2 % [2,4 % ; 7,2 %]) | 0 (0,0 % [0,0 % ; 1,3 %]) | 208 (73,2 % [67,8 % ; 78,1 %]) | 7 |
| 2 — Nature | 42 | 58 | 49 (84,5 % [73,1 % ; 91,6 %]) | 9 (15,5 % [8,4 % ; 26,9 %]) | 3 (5,2 % [1,8 % ; 14,1 %]) | 0 (0,0 % [0,0 % ; 6,2 %]) | 46 (79,3 % [67,2 % ; 87,7 %]) | 2 |
| 3 — L'Etre Humain, l'Homme en général | 23 | 41 | 39 (95,1 % [83,9 % ; 98,7 %]) | 7 (17,1 % [8,5 % ; 31,3 %]) | 4 (9,8 % [3,9 % ; 22,5 %]) | 0 (0,0 % [0,0 % ; 8,6 %]) | 30 (73,2 % [58,1 % ; 84,3 %]) | 3 |
| 4 — Société, Civilisation, Culture | 63 | 109 | 90 (82,6 % [74,4 % ; 88,5 %]) | 27 (24,8 % [17,6 % ; 33,6 %]) | 7 (6,4 % [3,1 % ; 12,7 %]) | 0 (0,0 % [0,0 % ; 3,4 %]) | 75 (68,8 % [59,6 % ; 76,7 %]) | 2 |
| 5 — Idées et Concepts Abstraits | 4 | 4 | 3 (75,0 % [30,1 % ; 95,4 %]) | 1 (25,0 % [4,6 % ; 69,9 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 0 (0,0 % [0,0 % ; 49,0 %]) | 3 (75,0 % [30,1 % ; 95,4 %]) | 0 |
| 7 — Bible | 106 | 211 | 188 (89,1 % [84,2 % ; 92,6 %]) | 34 (16,1 % [11,8 % ; 21,7 %]) | 15 (7,1 % [4,4 % ; 11,4 %]) | 0 (0,0 % [0,0 % ; 1,8 %]) | 162 (76,8 % [70,6 % ; 82,0 %]) | 17 |
| 8 — Littérature | 14 | 20 | 15 (75,0 % [53,1 % ; 88,8 %]) | 5 (25,0 % [11,2 % ; 46,9 %]) | 1 (5,0 % [0,9 % ; 23,6 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 14 (70,0 % [48,1 % ; 85,5 %]) | 0 |
| 9 — Mythologie et Histoire de l'Antiquité Classique | 86 | 166 | 141 (84,9 % [78,7 % ; 89,6 %]) | 37 (22,3 % [16,6 % ; 29,2 %]) | 13 (7,8 % [4,6 % ; 12,9 %]) | 0 (0,0 % [0,0 % ; 2,3 %]) | 116 (69,9 % [62,5 % ; 76,3 %]) | 20 |

Sous-familles les plus fournies (15 premières sur 34, par points ; liste complète : `synthese_sous_famille.csv`) :

| sous-famille | unités | points | en erreur (taux, IC 95 %) | interpretation | limite_langage | erreur_ressource | erreur_annotateur | cause incertaine |
|---|---|---|---|---|---|---|---|---|
| 11 — Religion chrétienne | 111 | 234 | 182 (77,8 % [72,0 % ; 82,6 %]) | 55 (23,5 % [18,5 % ; 29,3 %]) | 9 (3,8 % [2,0 % ; 7,1 %]) | 0 (0,0 % [0,0 % ; 1,6 %]) | 170 (72,6 % [66,6 % ; 78,0 %]) | 6 |
| 71 — Ancien Testament | 65 | 130 | 113 (86,9 % [80,1 % ; 91,7 %]) | 26 (20,0 % [14,0 % ; 27,7 %]) | 13 (10,0 % [5,9 % ; 16,4 %]) | 0 (0,0 % [0,0 % ; 2,9 %]) | 91 (70,0 % [61,6 % ; 77,2 %]) | 12 |
| 73 — Nouveau Testament | 41 | 81 | 75 (92,6 % [84,8 % ; 96,6 %]) | 8 (9,9 % [5,1 % ; 18,3 %]) | 2 (2,5 % [0,7 % ; 8,6 %]) | 0 (0,0 % [0,0 % ; 4,5 %]) | 71 (87,7 % [78,7 % ; 93,2 %]) | 5 |
| 98 — histoire de l'antiquité classique | 23 | 61 | 53 (86,9 % [76,2 % ; 93,2 %]) | 12 (19,7 % [11,6 % ; 31,3 %]) | 8 (13,1 % [6,8 % ; 23,8 %]) | 0 (0,0 % [0,0 % ; 5,9 %]) | 41 (67,2 % [54,7 % ; 77,7 %]) | 1 |
| 12 — religions non-chrétiennes (avec leurs institutions, coutumes et leurs antiquités) | 21 | 50 | 42 (84,0 % [71,5 % ; 91,7 %]) | 9 (18,0 % [9,8 % ; 30,8 %]) | 3 (6,0 % [2,1 % ; 16,2 %]) | 0 (0,0 % [0,0 % ; 7,1 %]) | 38 (76,0 % [62,6 % ; 85,7 %]) | 1 |
| 92 — dieux ~ mythologie de l'antiquité classique | 27 | 39 | 31 (79,5 % [64,5 % ; 89,2 %]) | 9 (23,1 % [12,6 % ; 38,3 %]) | 0 (0,0 % [0,0 % ; 9,0 %]) | 0 (0,0 % [0,0 % ; 9,0 %]) | 30 (76,9 % [61,7 % ; 87,4 %]) | 6 |
| 25 — la terre, le monde en tant que corps céleste | 27 | 35 | 31 (88,6 % [74,0 % ; 95,5 %]) | 4 (11,4 % [4,5 % ; 26,0 %]) | 2 (5,7 % [1,6 % ; 18,6 %]) | 0 (0,0 % [0,0 % ; 9,9 %]) | 29 (82,9 % [67,3 % ; 91,9 %]) | 2 |
| 31 — l'homme, dans le sens biologique du terme | 19 | 29 | 28 (96,6 % [82,8 % ; 99,4 %]) | 5 (17,2 % [7,6 % ; 34,5 %]) | 2 (6,9 % [1,9 % ; 22,0 %]) | 0 (0,0 % [0,0 % ; 11,7 %]) | 22 (75,9 % [57,9 % ; 87,8 %]) | 2 |
| 94 — les légendes héroïques de la Grèce (I) | 15 | 29 | 26 (89,7 % [73,6 % ; 96,4 %]) | 7 (24,1 % [12,2 % ; 42,1 %]) | 2 (6,9 % [1,9 % ; 22,0 %]) | 0 (0,0 % [0,0 % ; 11,7 %]) | 20 (69,0 % [50,8 % ; 82,7 %]) | 0 |
| 48 — art | 12 | 20 | 14 (70,0 % [48,1 % ; 85,5 %]) | 6 (30,0 % [14,5 % ; 51,9 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 14 (70,0 % [48,1 % ; 85,5 %]) | 1 |
| 83 — oeuvres littéraires déterminées | 14 | 20 | 15 (75,0 % [53,1 % ; 88,8 %]) | 5 (25,0 % [11,2 % ; 46,9 %]) | 1 (5,0 % [0,9 % ; 23,6 %]) | 0 (0,0 % [0,0 % ; 16,1 %]) | 14 (70,0 % [48,1 % ; 85,5 %]) | 0 |
| 47 — métiers et industrie | 8 | 16 | 14 (87,5 % [64,0 % ; 96,5 %]) | 2 (12,5 % [3,5 % ; 36,0 %]) | 5 (31,2 % [14,2 % ; 55,6 %]) | 0 (0,0 % [0,0 % ; 19,4 %]) | 9 (56,2 % [33,2 % ; 76,9 %]) | 1 |
| 95 — les légendes héroïques de la Grèce (II) | 8 | 15 | 14 (93,3 % [70,2 % ; 98,8 %]) | 1 (6,7 % [1,2 % ; 29,8 %]) | 1 (6,7 % [1,2 % ; 29,8 %]) | 0 (0,0 % [0,0 % ; 20,4 %]) | 13 (86,7 % [62,1 % ; 96,3 %]) | 13 |
| 41 — aspects matériels de la vie journalière | 9 | 14 | 11 (78,6 % [52,4 % ; 92,4 %]) | 4 (28,6 % [11,7 % ; 54,6 %]) | 1 (7,1 % [1,3 % ; 31,5 %]) | 0 (0,0 % [0,0 % ; 21,5 %]) | 9 (64,3 % [38,8 % ; 83,7 %]) | 0 |
| 23 — le temps | 9 | 13 | 10 (76,9 % [49,7 % ; 91,8 %]) | 3 (23,1 % [8,2 % ; 50,3 %]) | 1 (7,7 % [1,4 % ; 33,3 %]) | 0 (0,0 % [0,0 % ; 22,8 %]) | 9 (69,2 % [42,4 % ; 87,3 %]) | 0 |

## 6. Désaccords résiduels et sans réponse

- Points `intrinseque` (les deux lectures gardées dans la fiche adjugée) : **9**, dans 6 unités. Tous en cause « interpretation ».
- Points `desaccord_de_forme` : **135** (même lecture, écritures différentes ; cause « interpretation »).
- Unités non tranchées : 2 (voir § 0). Aucune décision, aucune fiche adjugée ; aucun défaut retenu par défaut.
- Accords de X et Y rouverts (comptés à part, O-9, O-4, O-14) : **54 points** (+ 3 points incertains, lot 01) ; accords contraires à une règle née après eux, non rouverts (O-10) : listés dans les bilans, hors des points ; le motif cite O-10 sur 7 points.
- Points de sorte (O-8) : 106. Points de marquage : 124 (désaccord mineur, compté à part).

## 7. Conservation

- `lots/annotations_initiales/SHA256SUMS.txt` : 40 fichiers vérifiés sur 40 ; anomalies : **aucune**.
- `lots/SHA256SUMS.txt` : 42 fichiers vérifiés sur 42 ; anomalies : **aucune**.
- `adjudication/SHA256SUMS.txt` : 1913 fichiers vérifiés sur 1913 ; anomalies : **aucune**.

Les annotations initiales archivées (`lots/annotations_initiales/`, 40 fichiers : fiches et difficultés des 20 annotateurs), les fiches X et Y des paquets, les lectures premières scellées, toutes les décisions (motifs et sources compris) et les fiches adjugées sont conservées telles quelles ; la synthèse ne les modifie pas.

## 8. Limites de la mesure

1. **Ancrage des arbitres.** Chaque lot est adjugé par un seul arbitre, qui a d'abord écrit sa lecture première. La décision égale cette lecture sur 75 à 89 % des points selon le lot (pointage à la main des arbitres, ci-dessous) alors que la lecture première ne s'accorde avec X que sur 31 à 52 % des points et avec Y que sur 34 à 37 % (bilans qui donnent ces comptes : lots 01, 03, 07, 10) : la justesse des références dépend fortement d'un seul jugement par unité. Le classement « erreur » est donc relatif au jugement de cet arbitre. La colonne `ancrage` de `points.csv` est mécanique (bornes) ; elle ne remplace pas ce pointage.

| lot | points | ancrage manuel (bilan) | borne basse mécanique | borne haute mécanique | indéterminés |
|---|---|---|---|---|---|
| 01 | 86 | 70 / 86 (81 %) | 73 % | 99 % | 22 |
| 02 | 100 | 82 / 100 (82 %) | 52 % | 99 % | 47 |
| 03 | 88 | 72 / 88 (82 %) | 76 % | 95 % | 17 |
| 04 | 72 | 54 / 72 (75 %) | 62 % | 96 % | 24 |
| 05 | 85 | 66 / 85 (78 %) | 64 % | 100 % | 31 |
| 06 | 94 | 75 / 94 (80 %) | 70 % | 98 % | 26 |
| 07 | 88 | 66 / 88 (75 %) | 58 % | 100 % | 37 |
| 08 | 96 | 80 / 96 (83 %) | 56 % | 91 % | 33 |
| 09 | 97 | 72 / 96 (75 %) | 61 % | 100 % | 38 |
| 10 | 87 | 77 / 87 (89 %) | 82 % | 98 % | 14 |

Ensemble (pointage manuel) : 714 / 892 (80,0 %).

2. **Contrôle par un second arbitre : en cours, non intégré.** Aucun chiffre de ce contrôle n'entre dans cette synthèse ; les taux d'erreur et de fiches justes sont ceux du seul arbitre de chaque lot. Les accords rouverts (qui retiennent presque tous la lecture première) et les erreurs fondées sur une règle sont à contrôler en priorité (DECISIONS_ORCHESTRATEUR).
3. **Dépendances non tranchées.** 44 points dépendent d'une question ouverte du guide ou du journal (O-15 rôles patient/theme : R-7 classe en erreur, R-20 en forme ; O-17 portée de R-9 ; sorte d'un nom d'action écrit comme référent : R-25 contre 5.6 ; lecture de « implique » au § 6). Ils sont classés `interpretation`. Si la v2.2 tranche autrement, ces points et la fiche fautive de certains d'entre eux changent ; 8 points supplémentaires ne le sont que par une heuristique (R-7/R-20 et patient/theme), donc incertains. Les unités 207485a9 (O-18) et 7195d83c (nom d'action « tournament ») sont hors taux.
4. **Critères nés pendant l'adjudication.** 33 % des points en erreur citent une règle du journal ou une règle A<n>-k (O-11) ; la justesse « au texte seul » est donnée à part (§ 3).
5. **Taux conditionnels.** Les taux ne couvrent pas les 521 unités sans désaccord, dont la justesse n'est pas auditée (E-1, O-9). Les taux par annotateur ne se comparent pas sans prudence : un annotateur par lot, un arbitre par lot, des unités différentes.
6. **Causes déduites du texte.** La cause est calculée par règle sur les champs de la décision ; la plupart des motifs sont du texte libre. Les points où la règle ne peut pas conclure sont listés (`points_incertains.csv`), non forcés. `erreur_ressource` est vide : aucun motif ne dit qu'un point dépend d'un défaut de ressource (les bilans disent qu'un tel défaut est sans effet sur le classement) ; les 29 points d'unités d'errata sont donc listés comme incertains. Sensibilité : si tous dépendaient du défaut, `erreur_ressource` vaudrait 29 points (3,2 %) et `erreur_annotateur` perdrait 23 points.
7. **Contrôle de la détection des accords rouverts.** Comparaison aux comptes des bilans : voir `controle_contre_bilans.csv` (lot 01 : 3 points sûrs + 3 incertains pour 4 attendus ; autres lots : égalité).
8. **Mesures défavorables gardées** : aucun point, aucun lot, aucun annotateur n'est écarté, hors les deux unités non tranchées.
