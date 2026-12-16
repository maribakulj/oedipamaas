# Relevé des désaccords pour l'adjudication des lots de développement (guide v2.1)

Calculé par `outil/preparer_adjudication.py` (mesure seule : aucune fiche n'est jugée ni modifiée). Règles : `GUIDE_ADJUDICATION.md` § 2 ; motif « conformité » : `ERRATA_GUIDE_V2_1.md` E-5. Détail par unité : `releve/releve_lot_NN.json`. Les définitions sont dans `outil/LISEZMOI.md`.

Aucun lot ignoré.

## Unités à adjuger, par lot

| lot | unités | à adjuger avant le comparateur | à adjuger | sorties par inclusion | dont à adjuger par le seul motif sorte | dont à adjuger par le seul motif écart `q_ref`/Φ | avec désaccord (1 à 5) | dont majeur (1 à 4, sorte, écart) | mineur seul (marquage) | conformité seule | conformité aussi, avec désaccord |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 01 | 100 | 49 | 49 | 0 | 7 | 0 | 49 | 46 | 3 | 0 | 2 |
| 02 | 100 | 48 | 47 | 1 | 7 | 0 | 44 | 37 | 7 | 3 | 1 |
| 03 | 100 | 49 | 49 | 0 | 3 | 0 | 47 | 43 | 4 | 2 | 1 |
| 04 | 100 | 42 | 42 | 0 | 3 | 0 | 41 | 38 | 3 | 1 | 2 |
| 05 | 100 | 42 | 42 | 0 | 0 | 0 | 41 | 39 | 2 | 1 | 0 |
| 06 | 100 | 52 | 52 | 0 | 5 | 0 | 50 | 47 | 3 | 2 | 3 |
| 07 | 100 | 50 | 50 | 0 | 8 | 0 | 50 | 43 | 7 | 0 | 2 |
| 08 | 100 | 47 | 47 | 0 | 3 | 0 | 46 | 44 | 2 | 1 | 2 |
| 09 | 100 | 47 | 47 | 0 | 2 | 0 | 46 | 40 | 6 | 1 | 2 |
| 10 | 93 | 47 | 47 | 0 | 4 | 0 | 44 | 39 | 5 | 3 | 6 |
| total | 993 | 473 | 472 | 1 | 42 | 0 | 458 | 416 | 42 | 14 | 21 |

« À adjuger » = unités avec au moins un désaccord (points 1 à 5 du § 2) + unités sans désaccord dont une fiche est `non_conforme` ou `indetermine` (motif « conformité seule », ERRATA E-5). « Conformité aussi » compte les unités déjà en désaccord dont une fiche est aussi `non_conforme` ou `indetermine` (information).

## Désaccords par motif (nombre d'unités ; une unité peut compter pour plusieurs motifs)

| lot | 1. constructions | dont sans correspondante | dont fonctions différentes | 2. ambiguïté | 3. lectures | 4. représentabilité | sorte des référents | écart `q_ref`/Φ | 5. marquage (mineur) | conformité (toutes) |
|---|---|---|---|---|---|---|---|---|---|---|
| 01 | 12 | 7 | 6 | 3 | 37 | 0 | 7 | 0 | 3 | 2 |
| 02 | 9 | 7 | 2 | 2 | 25 | 0 | 8 | 1 | 8 | 4 |
| 03 | 7 | 6 | 1 | 2 | 39 | 0 | 4 | 0 | 4 | 3 |
| 04 | 3 | 2 | 3 | 3 | 35 | 0 | 3 | 0 | 3 | 3 |
| 05 | 13 | 8 | 5 | 3 | 38 | 0 | 0 | 0 | 2 | 1 |
| 06 | 7 | 6 | 2 | 1 | 41 | 0 | 5 | 0 | 3 | 5 |
| 07 | 9 | 9 | 1 | 0 | 32 | 0 | 8 | 0 | 7 | 2 |
| 08 | 9 | 8 | 1 | 2 | 40 | 0 | 3 | 0 | 2 | 3 |
| 09 | 10 | 5 | 5 | 4 | 38 | 0 | 3 | 0 | 6 | 3 |
| 10 | 17 | 12 | 5 | 1 | 29 | 0 | 7 | 0 | 7 | 9 |
| total | 96 | 70 | 31 | 21 | 354 | 0 | 48 | 1 | 45 | 35 |

## Lectures « à juger » et écart de clé E-3

| lot | unités à désaccord de lecture avant le comparateur | paires de lectures restantes (différentes ou à juger) | lectures sans lecture à comparer | unités dont une paire à juger a des classes de représentabilité différentes (information) | unités à écart de clé E-3 | dont E-3 est le seul désaccord | marquages visibles seulement par l'élément `type` | unités à précisions différentes (information) |
|---|---|---|---|---|---|---|---|---|
| 01 | 44 | 43 | 1 | 4 | 1 | 0 | 0 | 1 |
| 02 | 35 | 33 | 0 | 1 | 0 | 0 | 0 | 1 |
| 03 | 43 | 37 | 2 | 1 | 0 | 0 | 0 | 1 |
| 04 | 38 | 44 | 0 | 2 | 0 | 0 | 0 | 3 |
| 05 | 38 | 40 | 1 | 2 | 0 | 0 | 1 | 3 |
| 06 | 46 | 40 | 1 | 1 | 0 | 0 | 1 | 4 |
| 07 | 40 | 35 | 0 | 5 | 0 | 0 | 0 | 1 |
| 08 | 43 | 46 | 1 | 3 | 0 | 0 | 1 | 1 |
| 09 | 40 | 41 | 2 | 1 | 0 | 0 | 0 | 3 |
| 10 | 35 | 28 | 1 | 1 | 0 | 0 | 0 | 1 |
| total | 402 | 387 | 9 | 21 | 1 | 0 | 3 | 19 |

L'écart de clé E-3 est marqué, jamais retiré : il reste un désaccord de lecture que l'arbitre juge, sauf si le comparateur d'inclusion démontre l'équivalence des deux lectures (`sorties_par_inclusion_avec_ecart_cle_E3` dans `releve/`).

## Comparateur d'inclusion (GUIDE_ADJUDICATION.md § 2, point 3)

Interpréteur de référence indépendant (`semantique_reference/inclusion.py`) ; aucune sortie du moteur. Une paire de lectures de Φ non identique est éligible quand les deux lectures sont `representable_equivalente` (GUIDE_ANNOTATION.md § 7.2) ; elle est ensuite traduite sans perte, ou reste « à juger » avec la raison. Détail, traductions et preuves : `inclusion/`. Les décisions sont dans `outil/LISEZMOI.md`.

| lot | paires évaluées | non éligibles (classe) | éligibles | traduction impossible | équivalentes par inclusion | différentes | inconnu ou échec | lectures appariées par inclusion | dont Φ identique hors sorte | dont écart de vocabulaire Φ / `q_ref` | unités sorties | dont Φ de toutes leurs paires identiques hors sorte |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01 | 50 | 20 | 30 | 3 | 7 | 20 | 0 | 7 | 7 | 0 | 0 | 0 |
| 02 | 43 | 10 | 33 | 3 | 10 | 20 | 0 | 10 | 7 | 1 | 1 | 0 |
| 03 | 41 | 15 | 26 | 9 | 4 | 13 | 0 | 4 | 4 | 0 | 0 | 0 |
| 04 | 47 | 22 | 25 | 6 | 3 | 16 | 0 | 3 | 3 | 0 | 0 | 0 |
| 05 | 40 | 21 | 19 | 4 | 0 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| 06 | 45 | 11 | 34 | 8 | 5 | 21 | 0 | 5 | 5 | 0 | 0 | 0 |
| 07 | 43 | 20 | 23 | 2 | 8 | 13 | 0 | 8 | 8 | 0 | 0 | 0 |
| 08 | 49 | 18 | 31 | 7 | 3 | 21 | 0 | 3 | 3 | 0 | 0 | 0 |
| 09 | 48 | 25 | 23 | 5 | 4 | 14 | 0 | 4 | 4 | 0 | 0 | 0 |
| 10 | 37 | 15 | 22 | 6 | 7 | 9 | 0 | 7 | 7 | 0 | 0 | 0 |
| total | 443 | 177 | 266 | 53 | 51 | 162 | 0 | 51 | 48 | 1 | 1 | 0 |

Paires évaluées, par verdict et par raison :

| verdict | code | paires |
|---|---|---|
| a_juger | classe | 177 |
| a_juger | traduction:budget+budget | 2 |
| a_juger | traduction:genre | 1 |
| a_juger | traduction:sorte | 28 |
| a_juger | traduction:sorte+sorte | 21 |
| a_juger | traduction:syntaxe | 1 |
| differente | non_inclusion | 162 |
| equivalente_par_inclusion | inclusion_mutuelle | 51 |

## Annotateurs des lots traités

| lot | fiche 1 | fiche 2 | `annotateur` écrit dans les fiches (fiche 1 ; fiche 2) |
|---|---|---|---|
| 01 | E | F | E ; F |
| 02 | G | H | G ; H |
| 03 | I | J | annotateur_I ; J |
| 04 | K | M | K ; M |
| 05 | N | O | annotateur_N ; O |
| 06 | P | Q | P ; Q |
| 07 | R | T | R ; T |
| 08 | U | V | U ; V |
| 09 | W | X | W ; X |
| 10 | Y | Z | Y ; Z |

## Entrées

Les empreintes sont dans `MANIFESTE.json`. Fiches lues : annotations_initiales/E/fiches.json, annotations_initiales/F/fiches.json, annotations_initiales/G/fiches.json, annotations_initiales/H/fiches.json, annotations_initiales/I/fiches.json, annotations_initiales/J/fiches.json, annotations_initiales/K/fiches.json, annotations_initiales/M/fiches.json, annotations_initiales/N/fiches.json, annotations_initiales/O/fiches.json, annotations_initiales/P/fiches.json, annotations_initiales/Q/fiches.json, annotations_initiales/R/fiches.json, annotations_initiales/T/fiches.json, annotations_initiales/U/fiches.json, annotations_initiales/V/fiches.json, annotations_initiales/W/fiches.json, annotations_initiales/X/fiches.json, annotations_initiales/Y/fiches.json, annotations_initiales/Z/fiches.json.

