# Relevé des désaccords pour l'adjudication des lots de développement (guide v2.1)

Calculé par `outil/preparer_adjudication.py` (mesure seule : aucune fiche n'est jugée ni modifiée). Règles : `GUIDE_ADJUDICATION.md` § 2 ; motif « conformité » : `ERRATA_GUIDE_V2_1.md` E-5. Détail par unité : `releve/releve_lot_NN.json`. Les définitions sont dans `outil/LISEZMOI.md`.

## Lots ignorés

| lot | annotateurs attendus | raison |
|---|---|---|
| 02 | G + H | absent : G, H, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 03 | I + J | absent : I, J, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 04 | K + M | absent : K, M, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 05 | N + O | absent : N, O, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 06 | P + Q | absent : P, Q, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 07 | R + T | absent : R, T, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 08 | U + V | absent : U, V, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 09 | W + X | absent : W, X, feuille_1.md (lot non annoté ou en cours d'annotation) |
| 10 | Y + Z | absent : Y, Z, feuille_1.md (lot non annoté ou en cours d'annotation) |

## Unités à adjuger, par lot

| lot | unités | à adjuger avant le comparateur | à adjuger | sorties par inclusion | dont à adjuger par le seul motif sorte | dont à adjuger par le seul motif écart `q_ref`/Φ | avec désaccord (1 à 5) | dont majeur (1 à 4, sorte, écart) | mineur seul (marquage) | conformité seule | conformité aussi, avec désaccord |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 01 | 52 | 9 | 9 | 0 | 2 | 0 | 9 | 8 | 1 | 0 | 0 |
| total | 52 | 9 | 9 | 0 | 2 | 0 | 9 | 8 | 1 | 0 | 0 |

« À adjuger » = unités avec au moins un désaccord (points 1 à 5 du § 2) + unités sans désaccord dont une fiche est `non_conforme` ou `indetermine` (motif « conformité seule », ERRATA E-5). « Conformité aussi » compte les unités déjà en désaccord dont une fiche est aussi `non_conforme` ou `indetermine` (information).

## Désaccords par motif (nombre d'unités ; une unité peut compter pour plusieurs motifs)

| lot | 1. constructions | dont sans correspondante | dont fonctions différentes | 2. ambiguïté | 3. lectures | 4. représentabilité | sorte des référents | écart `q_ref`/Φ | 5. marquage (mineur) | conformité (toutes) |
|---|---|---|---|---|---|---|---|---|---|---|
| 01 | 2 | 2 | 0 | 0 | 6 | 0 | 2 | 0 | 1 | 0 |
| total | 2 | 2 | 0 | 0 | 6 | 0 | 2 | 0 | 1 | 0 |

## Lectures « à juger » et écart de clé E-3

| lot | unités à désaccord de lecture avant le comparateur | paires de lectures restantes (différentes ou à juger) | lectures sans lecture à comparer | unités dont une paire à juger a des classes de représentabilité différentes (information) | unités à écart de clé E-3 | dont E-3 est le seul désaccord | marquages visibles seulement par l'élément `type` | unités à précisions différentes (information) |
|---|---|---|---|---|---|---|---|---|
| 01 | 8 | 6 | 0 | 2 | 0 | 0 | 0 | 0 |
| total | 8 | 6 | 0 | 2 | 0 | 0 | 0 | 0 |

L'écart de clé E-3 est marqué, jamais retiré : il reste un désaccord de lecture que l'arbitre juge, sauf si le comparateur d'inclusion démontre l'équivalence des deux lectures (`sorties_par_inclusion_avec_ecart_cle_E3` dans `releve/`).

## Comparateur d'inclusion (GUIDE_ADJUDICATION.md § 2, point 3)

Interpréteur de référence indépendant (`semantique_reference/inclusion.py`) ; aucune sortie du moteur. Une paire de lectures de Φ non identique est éligible quand les deux lectures sont `representable_equivalente` (GUIDE_ANNOTATION.md § 7.2) ; elle est ensuite traduite sans perte, ou reste « à juger » avec la raison. Détail, traductions et preuves : `inclusion/`. Les décisions sont dans `outil/LISEZMOI.md`.

| lot | paires évaluées | non éligibles (classe) | éligibles | traduction impossible | équivalentes par inclusion | différentes | inconnu ou échec | lectures appariées par inclusion | dont Φ identique hors sorte | dont écart de vocabulaire Φ / `q_ref` | unités sorties | dont Φ de toutes leurs paires identiques hors sorte |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01 | 8 | 2 | 6 | 4 | 2 | 0 | 0 | 2 | 2 | 0 | 0 | 0 |
| total | 8 | 2 | 6 | 4 | 2 | 0 | 0 | 2 | 2 | 0 | 0 | 0 |

Paires évaluées, par verdict et par raison :

| verdict | code | paires |
|---|---|---|
| a_juger | classe | 2 |
| a_juger | traduction:sorte | 1 |
| a_juger | traduction:sorte+sorte | 3 |
| equivalente_par_inclusion | inclusion_mutuelle | 2 |

## Annotateurs des lots traités

| lot | fiche 1 | fiche 2 | `annotateur` écrit dans les fiches (fiche 1 ; fiche 2) |
|---|---|---|---|
| 01 | E | F | E ; F |

## Entrées

Les empreintes sont dans `MANIFESTE.json`. Fiches lues : annotations_initiales/E/fiches.json, annotations_initiales/F/fiches.json.

