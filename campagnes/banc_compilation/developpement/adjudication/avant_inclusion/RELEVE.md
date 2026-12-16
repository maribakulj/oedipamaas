# Relevé des désaccords pour l'adjudication des lots de développement (guide v2.1)

Calculé par `outil/preparer_adjudication.py` (mesure seule : aucune fiche n'est jugée ni modifiée). Règles : `GUIDE_ADJUDICATION.md` § 2 ; motif « conformité » : `ERRATA_GUIDE_V2_1.md` E-5. Détail par unité : `releve/releve_lot_NN.json`. Les définitions sont dans `outil/LISEZMOI.md`.

## Lots ignorés

| lot | annotateurs attendus | raison |
|---|---|---|
| 07 | R + T | absent : R, T (lot non annoté ou en cours d'annotation) |
| 08 | U + V | absent : U, V (lot non annoté ou en cours d'annotation) |
| 09 | W + X | absent : W, X (lot non annoté ou en cours d'annotation) |
| 10 | Y + Z | absent : Y, Z (lot non annoté ou en cours d'annotation) |

## Unités à adjuger, par lot

| lot | unités | à adjuger | avec désaccord (1 à 5) | dont majeur (1 à 4) | mineur seul (marquage) | conformité seule | conformité aussi, avec désaccord |
|---|---|---|---|---|---|---|---|
| 01 | 100 | 49 | 49 | 46 | 3 | 0 | 2 |
| 02 | 100 | 48 | 45 | 38 | 7 | 3 | 1 |
| 03 | 100 | 49 | 47 | 43 | 4 | 2 | 1 |
| 04 | 100 | 42 | 41 | 38 | 3 | 1 | 2 |
| 05 | 100 | 42 | 41 | 39 | 2 | 1 | 0 |
| 06 | 100 | 52 | 50 | 47 | 3 | 2 | 3 |
| total | 600 | 282 | 273 | 251 | 22 | 9 | 9 |

« À adjuger » = unités avec au moins un désaccord (points 1 à 5 du § 2) + unités sans désaccord dont une fiche est `non_conforme` ou `indetermine` (motif « conformité seule », ERRATA E-5). « Conformité aussi » compte les unités déjà en désaccord dont une fiche est aussi `non_conforme` ou `indetermine` (information).

## Désaccords par motif (nombre d'unités ; une unité peut compter pour plusieurs motifs)

| lot | 1. constructions | dont sans correspondante | dont fonctions différentes | 2. ambiguïté | 3. lectures | 4. représentabilité | 5. marquage (mineur) | conformité (toutes) |
|---|---|---|---|---|---|---|---|---|
| 01 | 12 | 7 | 6 | 3 | 44 | 0 | 3 | 2 |
| 02 | 9 | 7 | 2 | 2 | 35 | 0 | 8 | 4 |
| 03 | 7 | 6 | 1 | 2 | 43 | 0 | 4 | 3 |
| 04 | 3 | 2 | 3 | 3 | 38 | 0 | 3 | 3 |
| 05 | 13 | 8 | 5 | 3 | 38 | 0 | 2 | 1 |
| 06 | 7 | 6 | 2 | 1 | 46 | 0 | 3 | 5 |
| total | 51 | 36 | 19 | 14 | 244 | 0 | 23 | 18 |

## Lectures « à juger » et écart de clé E-3

| lot | paires de lectures à juger | lectures sans lecture à comparer | unités dont une paire à juger a des classes de représentabilité différentes (information) | unités à écart de clé E-3 | dont E-3 est le seul désaccord | marquages visibles seulement par l'élément `type` | unités à précisions différentes (information) |
|---|---|---|---|---|---|---|---|
| 01 | 50 | 1 | 4 | 1 | 0 | 0 | 1 |
| 02 | 43 | 0 | 1 | 0 | 0 | 0 | 1 |
| 03 | 41 | 2 | 1 | 0 | 0 | 0 | 1 |
| 04 | 47 | 0 | 2 | 0 | 0 | 0 | 3 |
| 05 | 40 | 1 | 2 | 0 | 0 | 1 | 3 |
| 06 | 45 | 1 | 1 | 0 | 0 | 1 | 4 |
| total | 266 | 5 | 11 | 1 | 0 | 2 | 13 |

Le comparateur d'inclusion n'est pas branché : deux lectures de Φ normalisé identique (sans marque) sont équivalentes, toute autre paire est « à juger ». L'écart de clé E-3 est marqué, jamais retiré : il reste un désaccord de lecture que l'arbitre juge.

## Annotateurs des lots traités

| lot | fiche 1 | fiche 2 | `annotateur` écrit dans les fiches (fiche 1 ; fiche 2) |
|---|---|---|---|
| 01 | E | F | E ; F |
| 02 | G | H | G ; H |
| 03 | I | J | annotateur_I ; J |
| 04 | K | M | K ; M |
| 05 | N | O | annotateur_N ; O |
| 06 | P | Q | P ; Q |

## Entrées

Les empreintes sont dans `MANIFESTE.json`. Fiches lues : annotations_initiales/E/fiches.json, annotations_initiales/F/fiches.json, annotations_initiales/G/fiches.json, annotations_initiales/H/fiches.json, annotations_initiales/I/fiches.json, annotations_initiales/J/fiches.json, annotations_initiales/K/fiches.json, annotations_initiales/M/fiches.json, annotations_initiales/N/fiches.json, annotations_initiales/O/fiches.json, annotations_initiales/P/fiches.json, annotations_initiales/Q/fiches.json.

