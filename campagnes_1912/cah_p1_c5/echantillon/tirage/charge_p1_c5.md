# Charge humaine recalculée (§ 7 de docs/CONTRE_ANNOTATION_HUMAINE.md) avec les effectifs réels du tirage

> **Estimation de plan, non mesurée.** Aucun humain n'a annoté. Les temps unitaires sont des hypothèses du § 7.1 ; le pilote les
> remplacera. Heures = heures-annotateur ; pas de conversion en jours-calendrier ni en coût.

Formules (annexe C) : charge = n × t(min) × 1,2 / 60 ; dispositif A : + n × 0,32 × t × 1,2 / 60 × (1 + 0,10 × 3) ; dispositif B : + n × t × 1,2 / 60 + n × 0,15 × 3 × t × 2 × 1,2 / 60. Temps unitaires bas / central / haut : P1 0,5 / 0,75 / 1,5 min ; c5 2 / 3 / 5 min.

## 1. Premier lecteur seul (hors coûts fixes)

| ensemble | n à 10 % | h (10 %) central | bas–haut | n à 15 % | h (15 %) central | bas–haut |
|---|---|---|---|---|---|---|
| P1 (tiré) | 92 | 1,4 | 0,9–2,8 | 138 | 2,1 | 1,4–4,1 |
| c5 (tiré, plancher de 40) | 40 | 2,4 | 1,6–4,0 | 40 | 2,4 | 1,6–4,0 |
| c5 sans plancher (non tiré ; § 7.2) | 20 | 1,2 | 0,8–2,0 | 30 | 1,8 | 1,2–3,0 |

## 2. Totaux selon le dispositif, coûts fixes compris (P1 + c5)

Coûts fixes par annotateur : 2 h de prise en main + 1 h par consigne × 2 consignes = **4 h** (le § 7.1 compte 9 h pour 7 consignes ; avec 9 h, ajouter 5 h par annotateur). Dispositif C : 1 annotateur ; A et B : 2.

| dispositif | ensemble | fraction | central | bas–haut | avec 9 h fixes (central) |
|---|---|---|---|---|---|
| C, un humain seul | P1 + c5 (plancher de 40) | 10 % | 7,8 h | 6,5–10,8 h | 12,8 h |
| C, un humain seul | P1 + c5 (plancher de 40) | 15 % | 8,5 h | 7,0–12,1 h | 13,5 h |
| A, humain + second lecteur ciblé | P1 + c5 (plancher de 40) | 10 % | 13,4 h | 11,6–17,6 h | 23,4 h |
| A, humain + second lecteur ciblé | P1 + c5 (plancher de 40) | 15 % | 14,3 h | 12,2–19,5 h | 24,3 h |
| B, deux humains + discussion | P1 + c5 (plancher de 40) | 10 % | 19,0 h | 15,3–27,6 h | 29,0 h |
| B, deux humains + discussion | P1 + c5 (plancher de 40) | 15 % | 21,0 h | 16,6–31,6 h | 31,0 h |
| C, un humain seul | P1 + c5 sans plancher | 10 % | 6,6 h | 5,7–8,8 h | 11,6 h |
| C, un humain seul | P1 + c5 sans plancher | 15 % | 7,9 h | 6,6–11,1 h | 12,9 h |
| A, humain + second lecteur ciblé | P1 + c5 sans plancher | 10 % | 11,7 h | 10,4–14,7 h | 21,7 h |
| A, humain + second lecteur ciblé | P1 + c5 sans plancher | 15 % | 13,5 h | 11,7–18,1 h | 23,5 h |
| B, deux humains + discussion | P1 + c5 sans plancher | 10 % | 15,5 h | 13,0–21,8 h | 25,5 h |
| B, deux humains + discussion | P1 + c5 sans plancher | 15 % | 19,2 h | 15,5–28,7 h | 29,2 h |

## 3. Hors formule du § 7 : test-retest (premier lecteur, central)

| campagne | doublons de retest (cœur + extension) | heures supplémentaires (central) |
|---|---|---|
| P1 | 15 | 0,23 h |
| c5 | 3 | 0,18 h |

Les doublons comptés sont ceux du cœur et de l'extension (15 %) ; à 10 %, seuls ceux du cœur. Le pilote (10 éléments par consigne) est déjà compris dans les coûts fixes du § 7.1.
Les éléments en attente de texte (c5 en) ne sont pas chiffrés à part : ils font partie de n.

## 4. Ce que ces chiffres ne disent pas

Le temps réel dépendra de l'annotateur, de l'outil et du pilote (§ 7.5). Les fourchettes sont larges à dessein. La majoration de 20 %
est une hypothèse. La consigne remise rend obligatoire une remarque pour `indecidable`, pour un doute et pour une gêne : cela peut allonger le temps unitaire de P1 (0,75 min) au-delà de l'hypothèse centrale.
