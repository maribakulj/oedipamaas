# Évaluation des variantes de classement des alignements nominaux (chantier B : K0, O1, O2, O3-A, O3-A+)

Évaluateur : `outils/mesure/evaluer_alignements.py` (Python, indépendant du classement Prolog ; SHA-256 de l'évaluateur : `100c10f9deb27668df932ac8c06ef368c3de2d5bba057bdac880a31f999929d9`). Spécification : `SPEC_PROTOTYPES.md` (SHA-256 `8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8`, vérifié) et `ETUDE_O3_copie.md`, § 4.2 à 4.5. Lecture : « faux » = P1 = non ; intervalles de la forme `[bas ; haut]` : Wilson sur taille efficace, variance linéarisée **par grappes sur le lemme** ; `†` : repli sur l'effectif non pondéré du domaine (variance nulle). Les moitiés sont séparées par le lemme [SPEC § 3 point 2].

## 0. Entrées, références prises, unités à part

- sorties du classement : `/home/user/donnees/etudes/chantier_B_prototypes_1612/sorties` ; SHA-256 appuis.tsv `111b6afae327e5e51d168f35921b089fb7ebc4da4e7a4b42928295a22095b41f`, couples.tsv `7525eb01416b4aaafff556e52665a15c87722ea4abd3cfca84d995a097de39ef`, MANIFESTE.json `fd0682033fc527f3cfb032dc1aabdcfdd1b389b025d3796dc43c1894f7b79ec5`
- MANIFESTE.json (clés) : code, comptes_par_classe, comptes_par_variante, date, entrees, extraction_des_synsets_de_k, lectures, population, seuils, sorties, specification, version_regle
- références prises : P1 : `campagne/p1_gel/p1_final.json` (915 couples : accord de A et B, sinon adjudication à l'aveugle) ; P2b : `campagne_p2b/p2b_gel/p2b_final.json` (613 unités posées) ; strates et poids : `cle/cle_ids.json` ; 152 éléments : `resultats/elements_fr_x71_avec_traits_K.json` (champ e1 = accord ou décision adjugée) recoupé avec les annotations A, B et `decisions_x71.json` ; appuis : `diagnostic_x71_dev/cle/cle_x71.json`
- empreintes au moment du calcul : calcul : 2026-12-16 10:12:32 UTC ; évaluateur `100c10f9deb27668df932ac8c06ef368c3de2d5bba057bdac880a31f999929d9` ; `oedipamaas/k/alignement_sens.pl` `0b2be48cf3cd2bb8ad86b7b883010a0e6ee49e4d68ba9594fd403a1019141a38` ; `oedipamaas/k/cles.pl` `8c33f259c2f17071db020e9dbb730282cab853a0d721c761dbfc7371f356c7de` ; `oedipamaas/k/commun_k.pl` `72d6509e7d0784f796566de9de6f225b26eaba26a2353c398834ab556072d48f` ; `oedipamaas/k/flux.pl` `8828e5fc3a7da7dd543976e71badb226309dbb2b583cee357e70e04b2209eb3d` ; `oedipamaas/k/format_k.pl` `fb9c9338219e5551f617267f5247adfca047cc329350c07c7b6c97eb002d2416` ; `oedipamaas/k/importer_wordnet.pl` `264955192b0136d4f4d53759501af7d01772acb07a1079f4e41a79b08b3ff234` ; `oedipamaas/k/lire_k.pl` `4d685c49217c03f76377a3e886606b723b9e121f22b79348fa8770d547dd24be` ; `oedipamaas/socle/protocole.pl` `37d6775d3da6534ee916ffd524b8cbed168c365db78331361e3db1c17745d606` ; `outils/k/classer_alignements.pl` `1ea985e10797efce7489bd7bb75e8fc96d5c81304c3eb8524236fc165f374a89`
- bilan K0 retrouvé : oui : K entier 56.6 % ; D seul 81.6 % ; W seul 49.5 % ; DW 28.3 % ; pivot à un synset (D|n1) 36.6 %

**Unités à part (jamais en silence).**

- couples P1 hors périmètre nominal (verbes, adjectifs WOLF) : 186 (strates W|v, W|a)
- couples P1 nominaux absents de couples.tsv (hors K0 des sorties) : 0 []
- couples P1 indécidables : 1 (hors dénominateur des parts de faux)
- unités P2b absentes de appuis.tsv : 0 []
- unités P2b rattachées à casse repliée seulement : 0
- unités P2b non posées (P2a != oui) : 88
- éléments dont E1 diffère entre le fichier de traits et la règle de 11_analyse : 0 []

## 1 — moitié `evaluation`

### M1 + M2 + M3 ensemble : courbe précision/couverture [O3 § 4.2, lecture obligatoire]

| variante | couples retenus (K0 nominal, exact) | couverture P1 pondérée | M1 : faux parmi retenus | M2 : lemmes sans sens retenu | M3 : vrais perdus (pondéré) |
|---|---|---|---|---|---|
| K0 | 37024 / 37024 (100,0 %) | 100,0 % [98,9 ; 100,0]† | 63,5 % [58,0 ; 68,8] | 0,0 % [0,0 ; 0,0] (0/9271) | 0,0 % [0,0 ; 2,3]† |
| O1 | 37024 / 37024 (100,0 %) | 100,0 % [98,9 ; 100,0]† | 63,5 % [58,0 ; 68,8] | 0,0 % [0,0 ; 0,0] (0/9271) | 0,0 % [0,0 ; 2,3]† |
| O3-A-R1 | 37024 / 37024 (100,0 %) | 100,0 % [98,9 ; 100,0]† | 63,5 % [58,0 ; 68,8] | 0,0 % [0,0 ; 0,0] (0/9271) | 0,0 % [0,0 ; 2,3]† |
| O3-A+-R1 | 37024 / 37024 (100,0 %) | 100,0 % [98,9 ; 100,0]† | 63,5 % [58,0 ; 68,8] | 0,0 % [0,0 ; 0,0] (0/9271) | 0,0 % [0,0 ; 2,3]† |
| O3-A-R2 | 36591 / 37024 (98,8 %) | 98,7 % [98,1 ; 99,1] | 63,1 % [57,4 ; 68,3] | 0,0 % [0,0 ; 0,1] (4/9271) | 0,0 % [0,0 ; 2,3]† |
| O3-A+-R2 | 36591 / 37024 (98,8 %) | 98,7 % [98,1 ; 99,1] | 63,1 % [57,4 ; 68,3] | 0,0 % [0,0 ; 0,1] (4/9271) | 0,0 % [0,0 ; 2,3]† |
| O2-e | 19731 / 37024 (53,3 %) | 50,7 % [46,1 ; 55,3] | 43,8 % [37,0 ; 50,9] | 4,4 % [4,0 ; 4,9] (411/9271) | 21,9 % [14,8 ; 31,0] |
| O2-r | 19726 / 37024 (53,3 %) | 50,8 % [46,2 ; 55,4] | 43,9 % [37,1 ; 50,9] | 4,4 % [4,0 ; 4,8] (407/9271) | 21,9 % [14,8 ; 31,0] |
| O1[rang<=3] | 17075 / 37024 (46,1 %) | 40,6 % [35,4 ; 45,9] | 40,2 % [32,6 ; 48,3] | (≥ 1 sens par lemme) | 33,4 % [25,3 ; 42,7] |
| O3-A-R1[rang<=3] | 17075 / 37024 (46,1 %) | 40,3 % [35,1 ; 45,6] | 39,7 % [32,1 ; 47,8] | (≥ 1 sens par lemme) | 33,4 % [25,3 ; 42,7] |
| O3-A+-R1[rang<=3] | 17075 / 37024 (46,1 %) | 40,3 % [35,1 ; 45,6] | 39,7 % [32,1 ; 47,8] | (≥ 1 sens par lemme) | 33,4 % [25,3 ; 42,7] |
| O1[rang<=2] | 13824 / 37024 (37,3 %) | 34,3 % [29,5 ; 39,6] | 39,8 % [31,5 ; 48,8] | (≥ 1 sens par lemme) | 43,3 % [34,8 ; 52,3] |
| O3-A-R1[rang<=2] | 13824 / 37024 (37,3 %) | 34,4 % [29,5 ; 39,6] | 39,8 % [31,5 ; 48,7] | (≥ 1 sens par lemme) | 43,2 % [34,6 ; 52,2] |
| O3-A+-R1[rang<=2] | 13824 / 37024 (37,3 %) | 34,6 % [29,7 ; 39,8] | 39,6 % [31,3 ; 48,4] | (≥ 1 sens par lemme) | 42,7 % [34,1 ; 51,7] |
| O1[rang<=1] | 9271 / 37024 (25,0 %) | 24,9 % [20,9 ; 29,5] | 37,3 % [28,0 ; 47,5] | (≥ 1 sens par lemme) | 57,1 % [48,6 ; 65,2] |
| O3-A-R1[rang<=1] | 9271 / 37024 (25,0 %) | 25,0 % [21,0 ; 29,5] | 37,2 % [28,0 ; 47,4] | (≥ 1 sens par lemme) | 56,9 % [48,5 ; 65,0] |
| O3-A+-R1[rang<=1] | 9271 / 37024 (25,0 %) | 25,0 % [21,0 ; 29,5] | 37,2 % [28,0 ; 47,4] | (≥ 1 sens par lemme) | 56,9 % [48,5 ; 65,0] |
| O3-A-R3 | 1533 / 37024 (4,1 %) | 3,7 % [2,3 ; 5,7] | 13,1 % [3,7 ; 37,1] | 87,4 % [86,8 ; 88,1] (8107/9271) | 91,2 % [86,0 ; 94,6] |
| O3-A+-R3 | 1412 / 37024 (3,8 %) | 3,0 % [1,8 ; 5,0] | 15,8 % [4,5 ; 42,8] | 88,3 % [87,6 ; 89,0] (8188/9271) | 93,0 % [88,1 ; 95,9] |

### M1 par strate et par source, par variante (faux, pondéré, grappes)

| variante | D | DW | W |
|---|---|---|---|
| K0 | 81,9 % [74,0 ; 87,8] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O1 | 81,9 % [74,0 ; 87,8] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O2-r | 41,0 % [27,7 ; 55,7] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O2-e | 39,0 % [25,9 ; 54,0] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O3-A-R1 | 81,9 % [74,0 ; 87,8] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O3-A-R2 | 81,4 % [73,3 ; 87,5] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O3-A-R3 | 0,0 % [0,0 ; 56,1]† | 13,7 % [3,9 ; 38,5] | — |
| O3-A+-R1 | 81,9 % [74,0 ; 87,8] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O3-A+-R2 | 81,4 % [73,3 ; 87,5] | 31,7 % [24,5 ; 39,9] | 63,3 % [49,2 ; 75,4] |
| O3-A+-R3 | 0,0 % [0,0 ; 56,1]† | 16,7 % [4,7 ; 44,6] | — |

| variante | DW|casse_repliee | DW|n1 | DW|n2-3 | DW|n4+ | D|casse_repliee | D|n1 | D|n2-3 | D|n4+ | W|n |
|---|---|---|---|---|---|---|---|---|---|
| K0 | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [85,1 ; 100,0]† | 39,0 % [25,9 ; 54,0] | 64,8 % [51,5 ; 76,2] | 89,6 % [77,7 ; 95,5] | 63,3 % [49,2 ; 75,4] |
| O1 | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [85,1 ; 100,0]† | 39,0 % [25,9 ; 54,0] | 64,8 % [51,5 ; 76,2] | 89,6 % [77,7 ; 95,5] | 63,3 % [49,2 ; 75,4] |
| O2-r | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [20,7 ; 100,0]† | 39,0 % [25,9 ; 54,0] | — | — | 63,3 % [49,2 ; 75,4] |
| O2-e | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | — | 39,0 % [25,9 ; 54,0] | — | — | 63,3 % [49,2 ; 75,4] |
| O3-A-R1 | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [85,1 ; 100,0]† | 39,0 % [25,9 ; 54,0] | 64,8 % [51,5 ; 76,2] | 89,6 % [77,7 ; 95,5] | 63,3 % [49,2 ; 75,4] |
| O3-A-R2 | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [51,0 ; 100,0]† | 39,0 % [25,9 ; 54,0] | 64,8 % [51,5 ; 76,2] | 89,6 % [77,7 ; 95,5] | 63,3 % [49,2 ; 75,4] |
| O3-A-R3 | — | 0,0 % [0,0 ; 49,0]† | 11,1 % [2,0 ; 43,5] | 33,3 % [6,1 ; 79,2] | — | 0,0 % [0,0 ; 56,1]† | — | — | — |
| O3-A+-R1 | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [85,1 ; 100,0]† | 39,0 % [25,9 ; 54,0] | 64,8 % [51,5 ; 76,2] | 89,6 % [77,7 ; 95,5] | 63,3 % [49,2 ; 75,4] |
| O3-A+-R2 | 84,2 % [63,0 ; 94,4] | 16,2 % [7,7 ; 31,1] | 18,6 % [9,7 ; 32,7] | 46,9 % [33,5 ; 60,9] | 100,0 % [51,0 ; 100,0]† | 39,0 % [25,9 ; 54,0] | 64,8 % [51,5 ; 76,2] | 89,6 % [77,7 ; 95,5] | 63,3 % [49,2 ; 75,4] |
| O3-A+-R3 | — | 0,0 % [0,0 ; 56,1]† | 14,3 % [2,6 ; 51,3] | 33,3 % [6,1 ; 79,2] | — | 0,0 % [0,0 ; 56,1]† | — | — | — |

### Comparaisons appariées K0 contre chaque variante [O3 § 4.5]

| variante | c : faux écartés | b : vrais perdus | McNemar exact (p) | c / b pondérés | Δ part de faux (variante − K0), grappes |
|---|---|---|---|---|---|
| K0 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O1 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O2-r | 99 | 24 | 5.2e-12 | 15542 / 3004 | -19.6 pt [-25.1 ; -14.2] |
| O2-e | 100 | 24 | 3.2e-12 | 15569 / 3004 | -19.7 pt [-25.1 ; -14.3] |
| O3-A-R1 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O3-A-R2 | 18 | 0 | 7.6e-06 | 492 / 0 | -0.5 pt [-0.7 ; -0.3] |
| O3-A-R3 | 198 | 145 | 0.0049 | 23755 / 12535 | -50.5 pt [-67.5 ; -33.4] |
| O3-A+-R1 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O3-A+-R2 | 18 | 0 | 7.6e-06 | 492 / 0 | -0.5 pt [-0.7 ; -0.3] |
| O3-A+-R3 | 198 | 148 | 0.0083 | 23755 / 12772 | -47.8 pt [-67.8 ; -27.7] |

McNemar : unités = couples P1 jugeables de la moitié, non pondérés, sans correction de grappe (un lemme porte plusieurs couples : p optimiste) ; K0 « juste » si P1 = oui, variante « juste » si (retenu et oui) ou (non retenu et non). b = K0 juste et variante fausse ; c = inverse.

### O1 : précision du premier sens et des deux premiers sens par lemme (part de oui, P1, pondérée)

| ordre | premier sens | deux premiers sens |
|---|---|---|
| K0 (offset croissant) | 51,9 % [40,2 ; 63,5] | 51,4 % [42,0 ; 60,8] |
| O1 | 62,7 % [52,5 ; 72,0] | 60,2 % [51,2 ; 68,5] |
| O3-A (classe puis rang O1) | 62,8 % [52,6 ; 72,0] | 60,2 % [51,3 ; 68,5] |
| O3-A+ (classe puis rang O1) | 62,8 % [52,6 ; 72,0] | 60,4 % [51,6 ; 68,7] |
| K0 (ordre aléatoire, espérance) | 51,9 % | 51,4 % |

L'ordre d'apparition des couples dans couples.tsv est identique à l'ordre O1 pour tous les lemmes : il n'est donc pas un ordre K0 indépendant et sa ligne est omise.

Lecture : P1 étiquette les couples tirés, non les sens d'un lemme ; la précision du rang ≤ r est la part de oui parmi les couples P1 jugeables dont le rang dans leur lemme est ≤ r (estimateur pondéré). **L'ordre K0 n'est pas défini par la spécification** : trois lectures sont données (ordre du fichier couples.tsv, offset croissant, ordre aléatoire en espérance) ; à trancher.

### M2 : lemmes sans sens retenu (types ; tous les lemmes nominaux de couples.tsv de la moitié)

| variante | lemmes sans sens | couples retenus |
|---|---|---|
| K0 | 0,0 % [0,0 ; 0,0] (0/9271) | 37024 / 37024 |
| O1 | 0,0 % [0,0 ; 0,0] (0/9271) | 37024 / 37024 |
| O2-r | 4,4 % [4,0 ; 4,8] (407/9271) | 19726 / 37024 |
| O2-e | 4,4 % [4,0 ; 4,9] (411/9271) | 19731 / 37024 |
| O3-A-R1 | 0,0 % [0,0 ; 0,0] (0/9271) | 37024 / 37024 |
| O3-A-R2 | 0,0 % [0,0 ; 0,1] (4/9271) | 36591 / 37024 |
| O3-A-R3 | 87,4 % [86,8 ; 88,1] (8107/9271) | 1533 / 37024 |
| O3-A+-R1 | 0,0 % [0,0 ; 0,0] (0/9271) | 37024 / 37024 |
| O3-A+-R2 | 0,0 % [0,0 ; 0,1] (4/9271) | 36591 / 37024 |
| O3-A+-R3 | 88,3 % [87,6 ; 89,0] (8188/9271) | 1412 / 37024 |

### M3 et M4 : les 152 éléments (E1) et les appuis X7.1

Éléments de la moitié : 88 ; non nominaux (hors portée, comptés à part) : 3 ; nominaux absents de couples.tsv : 0 .

| variante | E1≠oui écartés (éléments) | E1≠oui écartés ou rétrogradés | **M3** E1=oui perdus | E1=oui en tête | appuis E1≠oui écartés | appuis E1≠oui écartés ou rétrogradés | appuis E1=oui perdus | appuis `ok` en tête |
|---|---|---|---|---|---|---|---|---|
| K0 | 0 / 57 | 0 / 57 | 0 / 28 | 28 / 28 | 0 / 29 | 0 / 29 | 0 / 13 | 2 / 2 |
| O1 | 0 / 57 | 57 / 57 | 0 / 28 | 6 / 28 | 0 / 29 | 29 / 29 | 0 / 13 | 1 / 2 |
| O2-r | 34 / 57 | 34 / 57 | 3 / 28 | 25 / 28 | 14 / 29 | 14 / 29 | 1 / 13 | 2 / 2 |
| O2-e | 34 / 57 | 34 / 57 | 3 / 28 | 25 / 28 | 14 / 29 | 14 / 29 | 1 / 13 | 2 / 2 |
| O3-A-R1 | 0 / 57 | 57 / 57 | 0 / 28 | 2 / 28 | 0 / 29 | 29 / 29 | 0 / 13 | 0 / 2 |
| O3-A-R2 | 0 / 57 | 57 / 57 | 0 / 28 | 2 / 28 | 0 / 29 | 29 / 29 | 0 / 13 | 0 / 2 |
| O3-A-R3 | 57 / 57 | 57 / 57 | 26 / 28 | 2 / 28 | 29 / 29 | 29 / 29 | 12 / 13 | 0 / 2 |
| O3-A+-R1 | 0 / 57 | 57 / 57 | 0 / 28 | 1 / 28 | 0 / 29 | 29 / 29 | 0 / 13 | 0 / 2 |
| O3-A+-R2 | 0 / 57 | 57 / 57 | 0 / 28 | 1 / 28 | 0 / 29 | 29 / 29 | 0 / 13 | 0 / 2 |
| O3-A+-R3 | 57 / 57 | 57 / 57 | 27 / 28 | 1 / 28 | 29 / 29 | 29 / 29 | 13 / 13 | 0 / 2 |

Appuis X7.1 de la moitié : 105 au total ; chacun est apparié à son propre couple (lemme, sn) ; **hors dénominateur** et comptés à part : 0 sans jugement E1 (couple (lemme, sn) absent des 152 éléments), 3 hors périmètre nominal, 60 hors K0 (absents de couples.tsv) ; les appuis `ok` sont mesurés sur leur propre couple (2).

M2 sur le vocabulaire des éléments (lemmes nominaux sans aucun sens retenu ; occurrences = éléments, appuis) :

| variante | types | éléments | appuis |
|---|---|---|---|
| K0 | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O1 | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O2-r | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O2-e | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O3-A-R1 | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O3-A-R2 | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O3-A-R3 | 62,3 % [48,8 ; 74,1] (33/53) | 56,5 % [45,9 ; 66,5] (48/85) | 58,8 % [49,1 ; 67,9] (60/102) |
| O3-A+-R1 | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O3-A+-R2 | 0,0 % [0,0 ; 6,8] (0/53) | 0,0 % [0,0 ; 4,3] (0/85) | 0,0 % [0,0 ; 3,6] (0/102) |
| O3-A+-R3 | 66,0 % [52,6 ; 77,3] (35/53) | 60,0 % [49,4 ; 69,8] (51/85) | 61,8 % [52,1 ; 70,6] (63/102) |

« En tête » : couple_corrobore (O3) ou rang 1 dans le lemme (O1) ; K0, O2 : retenu. « Rétrogradé » : retenu mais pas en tête, **défini autrement selon la famille** (O3 : classe autre que couple_corrobore ; O1 : rang > 1 ; K0, O2 : jamais) : les colonnes « écartés ou rétrogradés » ne se comparent pas entre familles de variantes, seules les colonnes « écartés » et « perdus » le font. Éléments non nominaux exclus des comptes.

### M1b : classes × étiquettes

Classe de couple O3-A × P1 (nominal, jugé) :

| classe de couple | oui | non | indécidable | part de oui pondérée |
|---|---|---|---|---|
| couple_corrobore | 17 | 2 | 0 | 86,9 % [62,9 ; 96,3] |
| couple_incertain | 145 | 180 | 1 | 35,0 % [29,6 ; 40,8] |
| couple_non_soutenu | 0 | 18 | 0 | 0,0 % [0,0 ; 17,6]† |

Classe de couple O3-A+ × P1 (nominal, jugé) :

| classe de couple | oui | non | indécidable | part de oui pondérée |
|---|---|---|---|---|
| couple_corrobore | 14 | 2 | 0 | 84,2 % [57,2 ; 95,5] |
| couple_incertain | 148 | 180 | 1 | 35,4 % [30,1 ; 41,2] |
| couple_non_soutenu | 0 | 18 | 0 | 0,0 % [0,0 ; 17,6]† |

Classe d'appui O3-A × P2b (unités posées de la moitié ; Wilson non pondéré ; `non` = P2b non, dont sens_voisin ; précision de `refute` = part de non) :

| classe(raison) | n | P2b oui | P2b non (précision de refute) | non hors sens_voisin | motifs des non |
|---|---|---|---|---|---|
| corrobore | 36 | 88,9 % [74,7 ; 95,6] (32/36) | 11,1 % [4,4 ; 25,3] (4/36) | 0,0 % [0,0 ; 9,6] (0/36) | {'sens_voisin': 4} |
| incertain(ambigu) | 61 | 63,9 % [51,4 ; 74,8] (39/61) | 36,1 % [25,2 ; 48,6] (22/61) | 13,1 % [6,8 ; 23,8] (8/61) | {'sens_voisin': 14, 'autre_sens_du_mot_anglais': 8} |
| incertain(casse_seule) | 5 | 0,0 % [0,0 ; 43,4] (0/5) | 100,0 % [56,6 ; 100,0] (5/5) | 80,0 % [37,6 ; 96,4] (4/5) | {'autre_casse': 4, 'sens_voisin': 1} |
| incertain(deux_signaux_non_independants) | 34 | 88,2 % [73,4 ; 95,3] (30/34) | 11,8 % [4,7 ; 26,6] (4/34) | 2,9 % [0,5 ; 14,9] (1/34) | {'sens_voisin': 3, 'autre_sens_du_mot_anglais': 1} |
| incertain(sans_signal) | 79 | 35,4 % [25,8 ; 46,4] (28/79) | 64,6 % [53,6 ; 74,2] (51/79) | 29,1 % [20,3 ; 39,9] (23/79) | {'sens_voisin': 28, 'autre_sens_du_mot_anglais': 23} |
| incertain(sens_source_inconnu) | 3 | 100,0 % [43,9 ; 100,0] (3/3) | 0,0 % [0,0 ; 56,1] (0/3) | 0,0 % [0,0 ; 56,1] (0/3) | {} |
| incertain(signal_unique) | 41 | 85,4 % [71,6 ; 93,1] (35/41) | 14,6 % [6,9 ; 28,4] (6/41) | 12,2 % [5,3 ; 25,5] (5/41) | {'autre_sens_du_mot_anglais': 5, 'sens_voisin': 1} |
| mixte | 2 | 100,0 % [34,2 ; 100,0] (2/2) | 0,0 % [0,0 ; 65,8] (0/2) | 0,0 % [0,0 ; 65,8] (0/2) | {} |
| refute(casse) | 33 | 6,1 % [1,7 ; 19,6] (2/33) | 93,9 % [80,4 ; 98,3] (31/33) | 93,9 % [80,4 ; 98,3] (31/33) | {'autre_casse': 31} |

Classe d'appui O3-A+ × P2b (unités posées de la moitié ; Wilson non pondéré ; `non` = P2b non, dont sens_voisin ; précision de `refute` = part de non) :

| classe(raison) | n | P2b oui | P2b non (précision de refute) | non hors sens_voisin | motifs des non |
|---|---|---|---|---|---|
| corrobore | 28 | 89,3 % [72,8 ; 96,3] (25/28) | 10,7 % [3,7 ; 27,2] (3/28) | 0,0 % [0,0 ; 12,1] (0/28) | {'sens_voisin': 3} |
| incertain(ambigu) | 65 | 66,2 % [54,0 ; 76,5] (43/65) | 33,8 % [23,5 ; 46,0] (22/65) | 12,3 % [6,4 ; 22,5] (8/65) | {'sens_voisin': 14, 'autre_sens_du_mot_anglais': 8} |
| incertain(casse_seule) | 5 | 0,0 % [0,0 ; 43,4] (0/5) | 100,0 % [56,6 ; 100,0] (5/5) | 80,0 % [37,6 ; 96,4] (4/5) | {'autre_casse': 4, 'sens_voisin': 1} |
| incertain(deux_signaux_non_independants) | 35 | 88,6 % [74,0 ; 95,5] (31/35) | 11,4 % [4,5 ; 26,0] (4/35) | 2,9 % [0,5 ; 14,5] (1/35) | {'sens_voisin': 3, 'autre_sens_du_mot_anglais': 1} |
| incertain(sans_signal) | 79 | 35,4 % [25,8 ; 46,4] (28/79) | 64,6 % [53,6 ; 74,2] (51/79) | 29,1 % [20,3 ; 39,9] (23/79) | {'sens_voisin': 28, 'autre_sens_du_mot_anglais': 23} |
| incertain(sens_source_inconnu) | 3 | 100,0 % [43,9 ; 100,0] (3/3) | 0,0 % [0,0 ; 56,1] (0/3) | 0,0 % [0,0 ; 56,1] (0/3) | {} |
| incertain(signal_unique) | 41 | 85,4 % [71,6 ; 93,1] (35/41) | 14,6 % [6,9 ; 28,4] (6/41) | 12,2 % [5,3 ; 25,5] (5/41) | {'autre_sens_du_mot_anglais': 5, 'sens_voisin': 1} |
| mixte | 4 | 100,0 % [51,0 ; 100,0] (4/4) | 0,0 % [0,0 ; 49,0] (0/4) | 0,0 % [0,0 ; 49,0] (0/4) | {} |
| refute(casse) | 33 | 6,1 % [1,7 ; 19,6] (2/33) | 93,9 % [80,4 ; 98,3] (31/33) | 93,9 % [80,4 ; 98,3] (31/33) | {'autre_casse': 31} |
| refute(sens_source_autre) | 1 | 0,0 % [0,0 ; 79,3] (0/1) | 100,0 % [20,7 ; 100,0] (1/1) | 0,0 % [0,0 ; 79,3] (0/1) | {'sens_voisin': 1} |

## 2 — moitié `calibrage`

### M1 + M2 + M3 ensemble : courbe précision/couverture [O3 § 4.2, lecture obligatoire]

| variante | couples retenus (K0 nominal, exact) | couverture P1 pondérée | M1 : faux parmi retenus | M2 : lemmes sans sens retenu | M3 : vrais perdus (pondéré) |
|---|---|---|---|---|---|
| K0 | 36989 / 36989 (100,0 %) | 100,0 % [99,0 ; 100,0]† | 56,3 % [50,7 ; 61,7] | 0,0 % [0,0 ; 0,0] (0/9239) | 0,0 % [0,0 ; 1,9]† |
| O1 | 36989 / 36989 (100,0 %) | 100,0 % [99,0 ; 100,0]† | 56,3 % [50,7 ; 61,7] | 0,0 % [0,0 ; 0,0] (0/9239) | 0,0 % [0,0 ; 1,9]† |
| O3-A-R1 | 36989 / 36989 (100,0 %) | 100,0 % [99,0 ; 100,0]† | 56,3 % [50,7 ; 61,7] | 0,0 % [0,0 ; 0,0] (0/9239) | 0,0 % [0,0 ; 1,9]† |
| O3-A+-R1 | 36989 / 36989 (100,0 %) | 100,0 % [99,0 ; 100,0]† | 56,3 % [50,7 ; 61,7] | 0,0 % [0,0 ; 0,0] (0/9239) | 0,0 % [0,0 ; 1,9]† |
| O3-A-R2 | 36536 / 36989 (98,8 %) | 98,7 % [98,1 ; 99,1] | 55,8 % [50,2 ; 61,3] | 0,0 % [0,0 ; 0,1] (3/9239) | 0,2 % [0,0 ; 1,0] |
| O3-A+-R2 | 36536 / 36989 (98,8 %) | 98,7 % [98,1 ; 99,1] | 55,8 % [50,2 ; 61,3] | 0,0 % [0,0 ; 0,1] (3/9239) | 0,2 % [0,0 ; 1,0] |
| O2-e | 19463 / 36989 (52,6 %) | 54,9 % [49,9 ; 59,8] | 33,2 % [27,1 ; 40,0] | 3,9 % [3,5 ; 4,3] (360/9239) | 16,2 % [10,8 ; 23,5] |
| O2-r | 19429 / 36989 (52,5 %) | 54,9 % [49,9 ; 59,8] | 33,2 % [27,1 ; 40,0] | 3,9 % [3,6 ; 4,4] (364/9239) | 16,2 % [10,8 ; 23,5] |
| O1[rang<=3] | 16879 / 36989 (45,6 %) | 49,1 % [43,5 ; 54,8] | 35,7 % [28,5 ; 43,6] | (≥ 1 sens par lemme) | 27,7 % [21,0 ; 35,7] |
| O3-A-R1[rang<=3] | 16879 / 36989 (45,6 %) | 49,0 % [43,4 ; 54,7] | 35,6 % [28,4 ; 43,5] | (≥ 1 sens par lemme) | 27,7 % [21,0 ; 35,7] |
| O3-A+-R1[rang<=3] | 16879 / 36989 (45,6 %) | 49,0 % [43,4 ; 54,7] | 35,6 % [28,4 ; 43,5] | (≥ 1 sens par lemme) | 27,7 % [21,0 ; 35,7] |
| O1[rang<=2] | 13730 / 36989 (37,1 %) | 41,9 % [36,7 ; 47,3] | 32,9 % [25,4 ; 41,3] | (≥ 1 sens par lemme) | 35,7 % [28,5 ; 43,5] |
| O3-A-R1[rang<=2] | 13730 / 36989 (37,1 %) | 41,7 % [36,5 ; 47,1] | 32,4 % [25,0 ; 40,9] | (≥ 1 sens par lemme) | 35,5 % [28,4 ; 43,4] |
| O3-A+-R1[rang<=2] | 13730 / 36989 (37,1 %) | 41,7 % [36,5 ; 47,1] | 32,4 % [25,0 ; 40,9] | (≥ 1 sens par lemme) | 35,5 % [28,4 ; 43,4] |
| O1[rang<=1] | 9239 / 36989 (25,0 %) | 27,7 % [23,2 ; 32,6] | 30,5 % [21,4 ; 41,3] | (≥ 1 sens par lemme) | 56,0 % [48,6 ; 63,1] |
| O3-A-R1[rang<=1] | 9239 / 36989 (25,0 %) | 28,0 % [23,5 ; 32,9] | 30,3 % [21,4 ; 41,0] | (≥ 1 sens par lemme) | 55,4 % [48,0 ; 62,5] |
| O3-A+-R1[rang<=1] | 9239 / 36989 (25,0 %) | 28,0 % [23,5 ; 32,9] | 30,5 % [21,6 ; 41,2] | (≥ 1 sens par lemme) | 55,5 % [48,1 ; 62,7] |
| O3-A-R3 | 1466 / 36989 (4,0 %) | 3,2 % [2,1 ; 5,0] | 12,7 % [4,7 ; 30,1] | 87,8 % [87,2 ; 88,5] (8115/9239) | 93,5 % [89,7 ; 96,0] |
| O3-A+-R3 | 1356 / 36989 (3,7 %) | 3,2 % [2,0 ; 4,9] | 12,9 % [4,8 ; 30,6] | 88,5 % [87,9 ; 89,2] (8180/9239) | 93,7 % [89,8 ; 96,1] |

### M1 par strate et par source, par variante (faux, pondéré, grappes)

| variante | D | DW | W |
|---|---|---|---|
| K0 | 81,3 % [73,9 ; 87,0] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O1 | 81,3 % [73,9 ; 87,0] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O2-r | 34,6 % [23,3 ; 47,9] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O2-e | 34,6 % [23,3 ; 47,9] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O3-A-R1 | 81,3 % [73,9 ; 87,0] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O3-A-R2 | 81,0 % [73,3 ; 86,8] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O3-A-R3 | 36,4 % [15,4 ; 64,1] | 7,1 % [1,3 ; 31,4] | — |
| O3-A+-R1 | 81,3 % [73,9 ; 87,0] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O3-A+-R2 | 81,0 % [73,3 ; 86,8] | 25,3 % [19,2 ; 32,7] | 48,8 % [34,6 ; 63,3] |
| O3-A+-R3 | 40,0 % [17,1 ; 68,3] | 7,1 % [1,3 ; 31,4] | — |

| variante | DW|casse_repliee | DW|n1 | DW|n2-3 | DW|n4+ | D|casse_repliee | D|n1 | D|n2-3 | D|n4+ | W|n |
|---|---|---|---|---|---|---|---|---|---|
| K0 | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | 94,1 % [72,8 ; 99,0] | 34,6 % [23,3 ; 47,9] | 48,7 % [33,5 ; 64,2] | 93,3 % [82,1 ; 97,7] | 48,8 % [34,6 ; 63,3] |
| O1 | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | 94,1 % [72,8 ; 99,0] | 34,6 % [23,3 ; 47,9] | 48,7 % [33,5 ; 64,2] | 93,3 % [82,1 ; 97,7] | 48,8 % [34,6 ; 63,3] |
| O2-r | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | — | 34,6 % [23,3 ; 47,9] | — | — | 48,8 % [34,6 ; 63,3] |
| O2-e | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | — | 34,6 % [23,3 ; 47,9] | — | — | 48,8 % [34,6 ; 63,3] |
| O3-A-R1 | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | 94,1 % [72,8 ; 99,0] | 34,6 % [23,3 ; 47,9] | 48,7 % [33,5 ; 64,2] | 93,3 % [82,1 ; 97,7] | 48,8 % [34,6 ; 63,3] |
| O3-A-R2 | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | — | 34,6 % [23,3 ; 47,9] | 48,7 % [33,5 ; 64,2] | 93,3 % [82,1 ; 97,7] | 48,8 % [34,6 ; 63,3] |
| O3-A-R3 | — | 11,1 % [2,0 ; 43,4] | 0,0 % [0,0 ; 49,0]† | — | — | 36,4 % [15,4 ; 64,1] | — | — | — |
| O3-A+-R1 | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | 94,1 % [72,8 ; 99,0] | 34,6 % [23,3 ; 47,9] | 48,7 % [33,5 ; 64,2] | 93,3 % [82,1 ; 97,7] | 48,8 % [34,6 ; 63,3] |
| O3-A+-R2 | 75,0 % [53,6 ; 88,6] | 12,5 % [6,4 ; 23,1] | 20,0 % [11,2 ; 33,1] | 38,6 % [25,4 ; 53,8] | — | 34,6 % [23,3 ; 47,9] | 48,7 % [33,5 ; 64,2] | 93,3 % [82,1 ; 97,7] | 48,8 % [34,6 ; 63,3] |
| O3-A+-R3 | — | 11,1 % [2,0 ; 43,4] | 0,0 % [0,0 ; 49,0]† | — | — | 40,0 % [17,1 ; 68,3] | — | — | — |

### Comparaisons appariées K0 contre chaque variante [O3 § 4.5]

| variante | c : faux écartés | b : vrais perdus | McNemar exact (p) | c / b pondérés | Δ part de faux (variante − K0), grappes |
|---|---|---|---|---|---|
| K0 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O1 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O2-r | 77 | 24 | 1.2e-07 | 13771 / 2558 | -23.1 pt [-28.2 ; -17.9] |
| O2-e | 77 | 24 | 1.2e-07 | 13771 / 2558 | -23.1 pt [-28.2 ; -17.9] |
| O3-A-R1 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O3-A-R2 | 16 | 1 | 0.0003 | 438 / 27 | -0.5 pt [-0.8 ; -0.2] |
| O3-A-R3 | 160 | 182 | 0.2561 | 20222 / 14801 | -43.6 pt [-56.9 ; -30.2] |
| O3-A+-R1 | 0 | 0 | 1.0000 | 0 / 0 | +0.0 pt [+0.0 ; +0.0] |
| O3-A+-R2 | 16 | 1 | 0.0003 | 438 / 27 | -0.5 pt [-0.8 ; -0.2] |
| O3-A+-R3 | 160 | 183 | 0.2348 | 20222 / 14821 | -43.3 pt [-56.9 ; -29.8] |

McNemar : unités = couples P1 jugeables de la moitié, non pondérés, sans correction de grappe (un lemme porte plusieurs couples : p optimiste) ; K0 « juste » si P1 = oui, variante « juste » si (retenu et oui) ou (non retenu et non). b = K0 juste et variante fausse ; c = inverse.

### O1 : précision du premier sens et des deux premiers sens par lemme (part de oui, P1, pondérée)

| ordre | premier sens | deux premiers sens |
|---|---|---|
| K0 (offset croissant) | 64,1 % [52,4 ; 74,3] | 57,2 % [47,7 ; 66,2] |
| O1 | 69,5 % [58,7 ; 78,6] | 67,1 % [58,7 ; 74,6] |
| O3-A (classe puis rang O1) | 69,7 % [59,0 ; 78,6] | 67,6 % [59,1 ; 75,0] |
| O3-A+ (classe puis rang O1) | 69,5 % [58,8 ; 78,4] | 67,6 % [59,1 ; 75,0] |
| K0 (ordre aléatoire, espérance) | 60,4 % | 58,5 % |

L'ordre d'apparition des couples dans couples.tsv est identique à l'ordre O1 pour tous les lemmes : il n'est donc pas un ordre K0 indépendant et sa ligne est omise.

Lecture : P1 étiquette les couples tirés, non les sens d'un lemme ; la précision du rang ≤ r est la part de oui parmi les couples P1 jugeables dont le rang dans leur lemme est ≤ r (estimateur pondéré). **L'ordre K0 n'est pas défini par la spécification** : trois lectures sont données (ordre du fichier couples.tsv, offset croissant, ordre aléatoire en espérance) ; à trancher.

### M2 : lemmes sans sens retenu (types ; tous les lemmes nominaux de couples.tsv de la moitié)

| variante | lemmes sans sens | couples retenus |
|---|---|---|
| K0 | 0,0 % [0,0 ; 0,0] (0/9239) | 36989 / 36989 |
| O1 | 0,0 % [0,0 ; 0,0] (0/9239) | 36989 / 36989 |
| O2-r | 3,9 % [3,6 ; 4,4] (364/9239) | 19429 / 36989 |
| O2-e | 3,9 % [3,5 ; 4,3] (360/9239) | 19463 / 36989 |
| O3-A-R1 | 0,0 % [0,0 ; 0,0] (0/9239) | 36989 / 36989 |
| O3-A-R2 | 0,0 % [0,0 ; 0,1] (3/9239) | 36536 / 36989 |
| O3-A-R3 | 87,8 % [87,2 ; 88,5] (8115/9239) | 1466 / 36989 |
| O3-A+-R1 | 0,0 % [0,0 ; 0,0] (0/9239) | 36989 / 36989 |
| O3-A+-R2 | 0,0 % [0,0 ; 0,1] (3/9239) | 36536 / 36989 |
| O3-A+-R3 | 88,5 % [87,9 ; 89,2] (8180/9239) | 1356 / 36989 |

### M3 et M4 : les 152 éléments (E1) et les appuis X7.1

Éléments de la moitié : 64 ; non nominaux (hors portée, comptés à part) : 2 ; nominaux absents de couples.tsv : 0 .

| variante | E1≠oui écartés (éléments) | E1≠oui écartés ou rétrogradés | **M3** E1=oui perdus | E1=oui en tête | appuis E1≠oui écartés | appuis E1≠oui écartés ou rétrogradés | appuis E1=oui perdus | appuis `ok` en tête |
|---|---|---|---|---|---|---|---|---|
| K0 | 0 / 44 | 0 / 44 | 0 / 18 | 18 / 18 | 0 / 33 | 0 / 33 | 0 / 11 | 4 / 4 |
| O1 | 0 / 44 | 43 / 44 | 0 / 18 | 5 / 18 | 0 / 33 | 33 / 33 | 0 / 11 | 4 / 4 |
| O2-r | 25 / 44 | 25 / 44 | 2 / 18 | 16 / 18 | 11 / 33 | 11 / 33 | 0 / 11 | 4 / 4 |
| O2-e | 25 / 44 | 25 / 44 | 2 / 18 | 16 / 18 | 11 / 33 | 11 / 33 | 0 / 11 | 4 / 4 |
| O3-A-R1 | 0 / 44 | 44 / 44 | 0 / 18 | 1 / 18 | 0 / 33 | 33 / 33 | 0 / 11 | 0 / 4 |
| O3-A-R2 | 0 / 44 | 44 / 44 | 0 / 18 | 1 / 18 | 0 / 33 | 33 / 33 | 0 / 11 | 0 / 4 |
| O3-A-R3 | 44 / 44 | 44 / 44 | 17 / 18 | 1 / 18 | 33 / 33 | 33 / 33 | 11 / 11 | 0 / 4 |
| O3-A+-R1 | 0 / 44 | 44 / 44 | 0 / 18 | 0 / 18 | 0 / 33 | 33 / 33 | 0 / 11 | 0 / 4 |
| O3-A+-R2 | 0 / 44 | 44 / 44 | 0 / 18 | 0 / 18 | 0 / 33 | 33 / 33 | 0 / 11 | 0 / 4 |
| O3-A+-R3 | 44 / 44 | 44 / 44 | 18 / 18 | 0 / 18 | 33 / 33 | 33 / 33 | 11 / 11 | 0 / 4 |

Appuis X7.1 de la moitié : 78 au total ; chacun est apparié à son propre couple (lemme, sn) ; **hors dénominateur** et comptés à part : 0 sans jugement E1 (couple (lemme, sn) absent des 152 éléments), 2 hors périmètre nominal, 32 hors K0 (absents de couples.tsv) ; les appuis `ok` sont mesurés sur leur propre couple (4).

M2 sur le vocabulaire des éléments (lemmes nominaux sans aucun sens retenu ; occurrences = éléments, appuis) :

| variante | types | éléments | appuis |
|---|---|---|---|
| K0 | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O1 | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O2-r | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O2-e | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O3-A-R1 | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O3-A-R2 | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O3-A-R3 | 68,8 % [54,7 ; 80,1] (33/48) | 69,4 % [57,0 ; 79,4] (43/62) | 68,4 % [57,3 ; 77,8] (52/76) |
| O3-A+-R1 | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O3-A+-R2 | 0,0 % [0,0 ; 7,4] (0/48) | 0,0 % [0,0 ; 5,8] (0/62) | 0,0 % [0,0 ; 4,8] (0/76) |
| O3-A+-R3 | 75,0 % [61,2 ; 85,1] (36/48) | 77,4 % [65,6 ; 86,0] (48/62) | 76,3 % [65,6 ; 84,5] (58/76) |

« En tête » : couple_corrobore (O3) ou rang 1 dans le lemme (O1) ; K0, O2 : retenu. « Rétrogradé » : retenu mais pas en tête, **défini autrement selon la famille** (O3 : classe autre que couple_corrobore ; O1 : rang > 1 ; K0, O2 : jamais) : les colonnes « écartés ou rétrogradés » ne se comparent pas entre familles de variantes, seules les colonnes « écartés » et « perdus » le font. Éléments non nominaux exclus des comptes.

### M1b : classes × étiquettes

Classe de couple O3-A × P1 (nominal, jugé) :

| classe de couple | oui | non | indécidable | part de oui pondérée |
|---|---|---|---|---|
| couple_corrobore | 19 | 5 | 0 | 87,3 % [69,9 ; 95,3] |
| couple_incertain | 181 | 144 | 0 | 42,7 % [37,2 ; 48,5] |
| couple_non_soutenu | 1 | 16 | 0 | 5,9 % [1,0 ; 27,2] |

Classe de couple O3-A+ × P1 (nominal, jugé) :

| classe de couple | oui | non | indécidable | part de oui pondérée |
|---|---|---|---|---|
| couple_corrobore | 18 | 5 | 0 | 87,1 % [69,4 ; 95,2] |
| couple_incertain | 182 | 144 | 0 | 42,8 % [37,2 ; 48,5] |
| couple_non_soutenu | 1 | 16 | 0 | 5,9 % [1,0 ; 27,2] |

Classe d'appui O3-A × P2b (unités posées de la moitié ; Wilson non pondéré ; `non` = P2b non, dont sens_voisin ; précision de `refute` = part de non) :

| classe(raison) | n | P2b oui | P2b non (précision de refute) | non hors sens_voisin | motifs des non |
|---|---|---|---|---|---|
| corrobore | 42 | 88,1 % [75,0 ; 94,8] (37/42) | 11,9 % [5,2 ; 25,0] (5/42) | 0,0 % [0,0 ; 8,4] (0/42) | {'sens_voisin': 5} |
| incertain(ambigu) | 72 | 68,1 % [56,6 ; 77,7] (49/72) | 31,9 % [22,3 ; 43,4] (23/72) | 15,3 % [8,8 ; 25,3] (11/72) | {'autre_sens_du_mot_anglais': 11, 'sens_voisin': 12} |
| incertain(casse_seule) | 6 | 16,7 % [3,0 ; 56,4] (1/6) | 83,3 % [43,6 ; 97,0] (5/6) | 83,3 % [43,6 ; 97,0] (5/6) | {'autre_casse': 5} |
| incertain(deux_signaux_non_independants) | 46 | 97,8 % [88,7 ; 99,6] (45/46) | 2,2 % [0,4 ; 11,3] (1/46) | 2,2 % [0,4 ; 11,3] (1/46) | {'autre_sens_du_mot_anglais': 1} |
| incertain(sans_signal) | 63 | 30,2 % [20,2 ; 42,4] (19/63) | 69,8 % [57,6 ; 79,8] (44/63) | 49,2 % [37,3 ; 61,2] (31/63) | {'sens_voisin': 13, 'autre_sens_du_mot_anglais': 31} |
| incertain(sens_source_inconnu) | 7 | 71,4 % [35,9 ; 91,8] (5/7) | 28,6 % [8,2 ; 64,1] (2/7) | 0,0 % [0,0 ; 35,4] (0/7) | {'sens_voisin': 2} |
| incertain(signal_unique) | 56 | 71,4 % [58,5 ; 81,6] (40/56) | 28,6 % [18,4 ; 41,5] (16/56) | 7,1 % [2,8 ; 17,0] (4/56) | {'autre_sens_du_mot_anglais': 4, 'sens_voisin': 12} |
| refute(casse) | 27 | 0,0 % [0,0 ; 12,5] (0/27) | 100,0 % [87,5 ; 100,0] (27/27) | 100,0 % [87,5 ; 100,0] (27/27) | {'autre_casse': 25, 'autre_sens_du_mot_anglais': 2} |

Classe d'appui O3-A+ × P2b (unités posées de la moitié ; Wilson non pondéré ; `non` = P2b non, dont sens_voisin ; précision de `refute` = part de non) :

| classe(raison) | n | P2b oui | P2b non (précision de refute) | non hors sens_voisin | motifs des non |
|---|---|---|---|---|---|
| corrobore | 34 | 88,2 % [73,4 ; 95,3] (30/34) | 11,8 % [4,7 ; 26,6] (4/34) | 0,0 % [0,0 ; 10,2] (0/34) | {'sens_voisin': 4} |
| incertain(ambigu) | 72 | 68,1 % [56,6 ; 77,7] (49/72) | 31,9 % [22,3 ; 43,4] (23/72) | 15,3 % [8,8 ; 25,3] (11/72) | {'autre_sens_du_mot_anglais': 11, 'sens_voisin': 12} |
| incertain(casse_seule) | 6 | 16,7 % [3,0 ; 56,4] (1/6) | 83,3 % [43,6 ; 97,0] (5/6) | 83,3 % [43,6 ; 97,0] (5/6) | {'autre_casse': 5} |
| incertain(deux_signaux_non_independants) | 46 | 97,8 % [88,7 ; 99,6] (45/46) | 2,2 % [0,4 ; 11,3] (1/46) | 2,2 % [0,4 ; 11,3] (1/46) | {'autre_sens_du_mot_anglais': 1} |
| incertain(sans_signal) | 64 | 31,2 % [21,2 ; 43,4] (20/64) | 68,8 % [56,6 ; 78,8] (44/64) | 48,4 % [36,6 ; 60,4] (31/64) | {'sens_voisin': 13, 'autre_sens_du_mot_anglais': 31} |
| incertain(sens_source_inconnu) | 7 | 71,4 % [35,9 ; 91,8] (5/7) | 28,6 % [8,2 ; 64,1] (2/7) | 0,0 % [0,0 ; 35,4] (0/7) | {'sens_voisin': 2} |
| incertain(signal_unique) | 56 | 71,4 % [58,5 ; 81,6] (40/56) | 28,6 % [18,4 ; 41,5] (16/56) | 7,1 % [2,8 ; 17,0] (4/56) | {'autre_sens_du_mot_anglais': 4, 'sens_voisin': 12} |
| mixte | 7 | 85,7 % [48,7 ; 97,4] (6/7) | 14,3 % [2,6 ; 51,3] (1/7) | 0,0 % [0,0 ; 35,4] (0/7) | {'sens_voisin': 1} |
| refute(casse) | 27 | 0,0 % [0,0 ; 12,5] (0/27) | 100,0 % [87,5 ; 100,0] (27/27) | 100,0 % [87,5 ; 100,0] (27/27) | {'autre_casse': 25, 'autre_sens_du_mot_anglais': 2} |

### Indépendance des familles T (S2) et W (S7), unités P2b de la moitié `calibrage` [SPEC § 2]

Unités P2b posées de la moitié rattachées aux appuis : 319. Rapport = (part des erreurs de A reprises par B) / (part des corrects de A repris par B) ; au-dessus de 0,5 : familles non indépendantes [SPEC § 2].

| série | A → B | erreurs de A reprises par B | corrects de A repris par B | rapport | IC 95 % (bootstrap par lemme) | familles non indépendantes ? |
|---|---|---|---|---|---|---|
| T_moteur -> W_bancs | T_moteur -> W_bancs | 4 / 7 | 25 / 49 | 1.12 | [0.00 ; 2.42] | oui (> 0,5) |
| T_moteur -> W_bancs | W_bancs -> T_moteur | 4 / 50 | 25 / 128 | 0.41 | [0.00 ; 1.17] | non |
| T_recompte -> W_bancs | T_recompte -> W_bancs | 4 / 7 | 25 / 49 | 1.12 | [0.00 ; 2.42] | oui (> 0,5) |
| T_recompte -> W_bancs | W_bancs -> T_recompte | 4 / 50 | 25 / 128 | 0.41 | [0.00 ; 1.17] | non |
| T_moteur -> W_moteur | T_moteur -> W_moteur | 4 / 7 | 25 / 49 | 1.12 | [0.00 ; 2.42] | oui (> 0,5) |
| T_moteur -> W_moteur | W_moteur -> T_moteur | 4 / 33 | 25 / 127 | 0.62 | [0.00 ; 1.73] | oui (> 0,5) |

## 3. Divergences, contrôles de cohérence, limites

- colonnes reconnues : {"entete": ["lemme_fr", "cle", "synset", "classe_preuve_o1", "rang_o1", "source", "n_synsets_cle_repliee", "n_synsets_casse_exacte", "rang_wordnet", "casse", "n_convergentes", "n_familles", "k0_retenu", "k0_classe", "o2_r_retenu", "o2_r_classe", "o2_e_retenu", "o2_e_classe", "o3_a_r1_retenu", "o3_a_r1_classe", "o3_a_r2_retenu", "o3_a_r2_classe", "o3_a_r3_retenu", "o3_a_r3_classe", "o3_a_plus_r1_retenu", "o3_a_plus_r1_classe", "o3_a_plus_r2_retenu", "o3_a_plus_r2_classe", "o3_a_plus_r3_retenu", "o3_a_plus_r3_classe"], "retenu": {"K0": "k0_retenu", "O2-r": "o2_r_retenu", "O2-e": "o2_e_retenu", "O3-A-R1": "o3_a_r1_retenu", "O3-A-R2": "o3_a_r2_retenu", "O3-A-R3": "o3_a_r3_retenu", "O3-A+-R1": "o3_a_plus_r1_retenu", "O3-A+-R2": "o3_a_plus_r2_retenu", "O3-A+-R3": "o3_a_plus_r3_retenu"}, "classe": {"K0": "k0_classe", "O2-r": "o2_r_classe", "O2-e": "o2_e_classe", "O3-A-R1": "o3_a_r1_classe", "O3-A-R2": "o3_a_r2_classe", "O3-A-R3": "o3_a_r3_classe", "O3-A+-R1": "o3_a_plus_r1_classe", "O3-A+-R2": "o3_a_plus_r2_classe", "O3-A+-R3": "o3_a_plus_r3_classe"}}
- divergences colonne « retenu » du fichier contre rétention déduite de la classe [O3 § 3.7] : aucune 
- appuis O3-A `corrobore` (source D) sans n2 >= 2 : au recomptage ; selon la colonne n2 du classement : 0 ; 0 sur 7877
- lignes de appuis.tsv dont la clé du fichier diffère de cle_recherche(lemme) : 0
- lignes de couples.tsv dont la clé du fichier diffère de cle_recherche(lemme) : 0
- lemmes dont rang_o1 n'est pas une permutation de 1..m : 0 []
- couples P1 dont la source (D, W, DW) de couples.tsv diffère de celle des bancs : 0 []
- couples retenus par variante : recompte de l'évaluateur contre MANIFESTE.json : identiques (K0 74013, O1 74013, O2-r 39155, O2-e 39194, O3-A-R1 74013, O3-A-R2 73127, O3-A-R3 2999, O3-A+-R1 74013, O3-A+-R2 73127, O3-A+-R3 2768)
- O1 : colonne « retenu » : absente de couples.tsv si non listée ci-dessus (colonnes reconnues) ; O1 retient tout [SPEC § 2, ordre seul]
- recoupement n2 du classement (casse exacte) et recomptage (casse pliée) : {"appuis_corrobore_D": 7877, "sans_n2_2": 0, "sans_n2_2_moteur": 0, "n2_moteur_superieur_au_recompte": 0, "n2_moteur_inferieur_au_recompte": 2673, "n2_moteur_lt2_recompte_ge2": 329, "exemples": []}

- M5 (codage libre c5) : seconde étape, non faite [SPEC § 4]. M2 par catégorie et par lot de familles A/B, couverture du sens utile, occurrences : non disponibles (pas de vocabulaire de mesure avec fréquences dans ce périmètre).
- P1 est un échantillon de 915 couples, 729 nominaux ; les demi-échantillons ont une soixantaine à une centaine de couples par strate au plus : intervalles larges. Un écart inférieur à la largeur des intervalles ne conclut pas.
- Les références sont des jugements d'agents du même modèle (bilan D-6) : la précision mesurée n'est pas la justesse. `sens_voisin` est rangé en « non » (P1, P2b).
- Aucune référence n'est modifiée d'après ces sorties ; les mesures défavorables sont conservées.
