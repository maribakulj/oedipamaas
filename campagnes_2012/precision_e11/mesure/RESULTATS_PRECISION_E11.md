# Précision du codage libre, commande E11, P-comp

**Provenance des jugements : annotation par agents à l'aveugle, adjugée ; jugement de modèle, sans validation humaine.** Toutes les valeurs de précision, de justes et de coût par juste ci-dessous en dépendent.

Portée : les codes au statut `conditionnel` rendus par la commande E11 (commit db3cf034) sur 395 textes retenus des 400 de P-comp (les textes de la baseline du 14/12 ; retenus : fr 295, en 100), soit 75 846 couples (texte, notation). Les codes `non_certifie` (fr 603, en 11) sont hors de la population. P-réel n'est pas couvert. En anglais, P-comp ne contient que la strate « indéterminé ».

« Ensemble » est la réunion des deux populations de couples, pondérée par leur volume (fr : 92,9 % des couples). Ce n'est pas une moyenne des langues, et le plan ne lui fixait pas d'objectif de largeur.

## 1. Précision, en %

Précision = justes / (justes + fausses), estimateur de Horvitz-Thompson ; les indécidables sont hors du rapport. Seul l'intervalle garanti vaut comme intervalle à 95 % ; les autres colonnes sont indicatives.

|  | couples | jugés tirés : justes / fausses / indécidables | estimation | **garanti (principal)** | garanti, forme littérale | Korn-Graubard (indicatif) | bootstrap par texte (contrôle) |
|---|---|---|---|---|---|---|---|
| fr | 70 438 | 84 / 1363 / 3 | 2,81 | **[0,93 ; 6,54]** | [1,05 ; 6,23] | [2,02 ; 3,79] | [2,03 ; 3,67] |
| en | 5 408 | 127 / 937 / 4 | 7,06 | **[4,01 ; 11,35]** | [4,33 ; 10,90] | [5,59 ; 8,77] | [5,69 ; 8,55] |
| ensemble | 75 846 | 211 / 2300 / 7 | 3,11 | **[1,10 ; 7,05]** | [1,23 ; 6,73] | [2,40 ; 3,95] | [2,38 ; 3,93] |

- Garanti : Clopper-Pearson simultané par strate (Bonferroni), étendu aux indécidables ; la forme littérale (Σ W_h L_h, Σ W_h U_h) ne couvre J/(J+F) que si les indécidables se répartissent comme les jugés.
- Korn-Graubard est approché. Couverture simulée minimale sur les effectifs de ce plan (sans indécidables) : fr 95,35 %, en 96,05 % ; non simulée pour l'ensemble, pour S1/S2, ni pour les justes et le coût. Le bootstrap n'est pas simulé.
- Estimation hors de l'intervalle garanti : aucune.

## 2. Codes justes

|  | textes | justes estimés (population) | garanti | Korn-Graubard (indicatif) | justes par texte [garanti] | justes pour 1 000 descriptions [garanti] |
|---|---|---|---|---|---|---|
| fr | 295 | 1 974 | [744 ; 4 379] | [1 420 ; 2 668] | 6,69 [2,52 ; 14,84] | 6 693 [2 523 ; 14 843] |
| en | 100 | 381 | [242 ; 582] | [302 ; 473] | 3,81 [2,42 ; 5,82] | 3 805 [2 419 ; 5 819] |
| ensemble | 395 | 2 355 | [945 ; 5 084] | [1 819 ; 2 995] | 5,96 [2,39 ; 12,87] | 5 962 [2 392 ; 12 871] |

Une description est un texte retenu. L'intervalle des justes compte les indécidables comme non justes. « Ensemble » suit le mélange de P-comp (295 fr, 100 en).

## 3. Coût de production

Temps processeur de la commande, passe 1, somme des temps mesurés par document. Il exclut le chargement de K et l'analyse syntaxique externe (32,6 s pour les 400 textes). L'intervalle du coût est celui des justes, inversé ; le temps mesuré est tenu fixe (une passe).

|  | périmètre | textes | CPU total (s) | CPU médian par texte (s) | CPU s par code juste [garanti] | heures CPU pour 1 000 justes [garanti] | idem, Korn-Graubard (indicatif) |
|---|---|---|---|---|---|---|---|
| fr | textes retenus | 295 | 2 882,6 | 5,58 | 1,46 [0,66 ; 3,87] | 0,41 [0,18 ; 1,08] | [0,30 ; 0,56] |
| en | textes retenus | 100 | 91,5 | 0,81 | 0,24 [0,16 ; 0,38] | 0,07 [0,04 ; 0,11] | [0,05 ; 0,08] |
| ensemble | textes retenus | 395 | 2 974,1 | 4,14 | 1,26 [0,58 ; 3,15] | 0,35 [0,16 ; 0,87] | [0,28 ; 0,45] |
| fr | tous les textes, écartés compris | 300 | 4 369,7 | 5,63 | 2,21 [1,00 ; 5,87] | 0,61 [0,28 ; 1,63] | [0,45 ; 0,85] |
| en | tous les textes, écartés compris | 100 | 91,5 | 0,81 | 0,24 [0,16 ; 0,38] | 0,07 [0,04 ; 0,11] | [0,05 ; 0,08] |
| ensemble | tous les textes, écartés compris | 400 | 4 461,2 | 4,25 | 1,89 [0,88 ; 4,72] | 0,53 [0,24 ; 1,31] | [0,41 ; 0,68] |

La seconde moitié du tableau impute aux mêmes justes le temps des 5 textes écartés (interrompus au délai de 300 s dans au moins une passe), dont les codes ne sont pas dans la population : c'est la mesure la moins favorable. Tous processus, chargement compris, les 400 textes ont coûté 5 528,1 s de CPU (non ventilable par langue). Machine : Intel(R) Xeon(R) Processor @ 2.10GHz, 4 cœurs, 3 processus parallèles.

## 4. S1 contre S2

S1 et S2 sont les attributs des strates du 19/12, non recalculés sur E11. Chaque intervalle vaut 95 % pour sa ligne seule ; aucun test de la différence n'est fait.

|  | classe | couples | tirés : justes / fausses / indécidables | précision | garanti | Korn-Graubard (indicatif) | justes estimés [garanti] |
|---|---|---|---|---|---|---|---|
| fr | S1 | 2 262 | 58 / 172 / 2 | 28,75 | [14,15 ; 47,81] | [21,86 ; 36,45] | 645 [342 ; 1 037] |
| fr | S2 | 68 147 | 25 / 1163 / 1 | 1,95 | [0,62 ; 4,82] | [1,23 ; 2,92] | 1 328 [472 ; 3 092] |
| fr | hors S1/S2 | 29 | 1 / 28 / 0 | 3,45 | [3,45 ; 3,45] | [0,09 ; 17,76] | 1 [1 ; 1] |
| en | S1 | 555 | 90 / 173 / 2 | 35,14 | [24,64 ; 47,21] | [29,38 ; 41,24] | 193 [149 ; 250] |
| en | S2 | 4 853 | 37 / 764 / 2 | 3,87 | [1,99 ; 6,73] | [2,64 ; 5,45] | 187 [105 ; 309] |
| ensemble | S1 | 2 817 | 148 / 345 / 4 | 30,01 | [15,66 ; 48,59] | [24,36 ; 36,14] | 838 [475 ; 1 310] |
| ensemble | S2 | 73 000 | 62 / 1927 / 3 | 2,08 | [0,67 ; 5,08] | [1,40 ; 2,97] | 1 515 [545 ; 3 506] |
| ensemble | hors S1/S2 | 29 | 1 / 28 / 0 | 3,45 | [3,45 ; 3,45] | [0,09 ; 17,76] | 1 [1 ; 1] |

« Hors S1/S2 » : la strate fr des couples apparus avec E11 (`nouveau_E11`), recensée, donc connue sans erreur d'échantillonnage. Son Korn-Graubard est sans objet : à variance nulle, mesurer_v2 prend n_eff = n par convention.

## 5. Adéquation

La référence ne porte pas l'adéquation (`adequate` contre `trop_generale`) : elle ne garde que la réponse. Aucune précision selon la spécificité n'est donc publiée.

## 6. Accord de la contre-annotation avec la référence

Sous-échantillon aléatoire simple de 15 % des couples tirés de chaque langue, contre-annoté à l'aveugle par un autre modèle. Ce n'est pas une validation humaine. Accord et kappa sont calculés sur le sous-échantillon, sans pondération, sur trois réponses.

|  | n | accords | taux d'accord (%) | kappa de Cohen |
|---|---|---|---|---|
| fr | 218 | 214 | 98,2 | 0,810 |
| en | 160 | 158 | 98,8 | 0,933 |
| les deux (mis en commun) | 378 | 372 | 98,4 | 0,883 |

| langue | référence \ contre-annotation | juste | fausse | indecidable |
|---|---|---|---|---|
| fr | juste | 9 | 1 | 0 |
| fr | fausse | 0 | 205 | 3 |
| fr | indecidable | 0 | 0 | 0 |
| en | juste | 15 | 0 | 1 |
| en | fausse | 0 | 143 | 1 |
| en | indecidable | 0 | 0 | 0 |

Les réponses `juste` sont rares dans le sous-échantillon (référence : fr 10, en 16) : le kappa repose sur peu de cas.

**Exploratoire** (sans intervalle) : précision sur le sous-échantillon avec chacune des deux sources, en % ; pondération par le plan, (N_h/n_h) × (n tirés / n du sous-échantillon) par langue.

|  | référence : J / F / I | précision (référence) | contre-annotation : J / F / I | précision (contre-annotation) | proportions brutes, non pondérées (réf. / contre) |
|---|---|---|---|---|---|
| fr | 10 / 208 / 0 | 2,60 | 9 / 206 / 3 | 1,91 | 4,59 / 4,19 |
| en | 16 / 144 / 0 | 5,07 | 15 / 143 / 2 | 4,59 | 10,00 / 9,49 |
| ensemble | 26 / 352 / 0 | 2,78 | 24 / 349 / 5 | 2,10 | 6,88 / 6,43 |

## 7. Méthode, dépendance entre couples et limites

- Dans chaque strate, n_h couples sont tirés au hasard, sans remise, parmi les N_h (probabilité d'inclusion n_h/N_h). L'aléa est celui du tirage : la population et les jugements sont tenus fixes. L'estimation et l'intervalle garanti ne supposent donc pas l'indépendance des couples d'un même texte. La garantie porte sur cette population de couples, pas sur d'autres textes.
- Contrôle : bootstrap qui ré-échantillonne avec remise les textes à l'intérieur de chaque strate (10 000 réplicats, graine 20261223), sans correction de population finie. Il est indicatif, jamais cité comme intervalle à 95 %.
- Couverture simulée minimale de l'intervalle garanti sur les effectifs de ce plan : fr 100,0 %, en 100,0 %. La présence de l'estimation ponctuelle dans l'intervalle (§ 5) est vérifiée sur les données, non par ces simulations.
- L'erreur de jugement n'entre dans aucun intervalle.
- Non couvert ici : ventilations par famille de notations et par nature d'appui (§ 9), adéquation, P-réel, rappel.
- Contrôles du § 8 applicables (effectifs, estimateur unique, bootstrap, strates) : tous passés.

## 8. Par strate

Clopper-Pearson à 95 % par strate, non simultané, en % (strate recensée : valeur exacte).

| strate | N_h | n_h | justes | fausses | indéc. | précision | Clopper-Pearson |
|---|---|---|---|---|---|---|---|
| en · commun · S1 · 11111111 · pr0 | 33 | 28 | 7 | 21 | 0 | 25,00 | [10,69 ; 44,87] |
| en · commun · S1 · 11111111 · pr1 | 455 | 188 | 68 | 118 | 2 | 36,56 | [29,63 ; 43,92] |
| en · commun · S2 · 11111111 · pr0 | 3803 | 567 | 10 | 555 | 2 | 1,77 | [0,85 ; 3,23] |
| en · commun · S2 · 11111111 · pr1 | 1050 | 236 | 27 | 209 | 0 | 11,44 | [7,68 ; 16,21] |
| en · gagne · S1 · 01111111 | 67 | 49 | 15 | 34 | 0 | 30,61 | [18,25 ; 45,42] |
| fr · commun · S1 · 11111111 · pr0lx0 | 298 | 26 | 8 | 18 | 0 | 30,77 | [14,33 ; 51,79] |
| fr · commun · S1 · 11111111 · pr0lx1 | 31 | 18 | 4 | 14 | 0 | 22,22 | [6,41 ; 47,64] |
| fr · commun · S1 · 11111111 · pr1lx0 | 1644 | 94 | 27 | 66 | 1 | 29,03 | [20,08 ; 39,36] |
| fr · commun · S1 · 11111111 · pr1lx1 | 104 | 18 | 7 | 11 | 0 | 38,89 | [17,30 ; 64,25] |
| fr · commun · S2 · 11111111 · pr0lx0 | 51002 | 702 | 10 | 692 | 0 | 1,42 | [0,69 ; 2,60] |
| fr · commun · S2 · 11111111 · pr0lx1 | 1133 | 55 | 2 | 53 | 0 | 3,64 | [0,44 ; 12,53] |
| fr · commun · S2 · 11111111 · pr1lx0 | 13795 | 288 | 11 | 276 | 1 | 3,83 | [1,93 ; 6,75] |
| fr · commun · S2 · 11111111 · pr1lx1 | 1731 | 74 | 1 | 73 | 0 | 1,35 | [0,03 ; 7,30] |
| fr · gagne · S1 · 00000011 | 17 | 17 | 4 | 13 | 0 | 23,53 | [23,53 ; 23,53] |
| fr · gagne · S1 · 01111111 | 144 | 35 | 7 | 28 | 0 | 20,00 | [8,44 ; 36,94] |
| fr · gagne · S2 · 00000011 | 359 | 35 | 1 | 34 | 0 | 2,86 | [0,07 ; 14,92] |
| fr · nouveau_E11 | 29 | 29 | 1 | 28 | 0 | 3,45 | [3,45 ; 3,45] |
| fr · perdu · S1 · 11111100 | 24 | 24 | 1 | 22 | 1 | 4,35 | [4,35 ; 4,35] |
| fr · perdu · S2 · 11111100 | 127 | 35 | 0 | 35 | 0 | 0,00 | [0,00 ; 10,00] |

## Reproduction

    python3 -I -B mesure/scripts/estimer_precision_e11.py      # depuis le dossier precision_e11 ; numpy requis

Détail et empreintes des entrées : `resultats.json`. Contrôle : `sha256sum -c SHA256SUMS` (depuis `mesure/`).
