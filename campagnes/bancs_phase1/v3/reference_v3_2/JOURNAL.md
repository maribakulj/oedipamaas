# JOURNAL de la référence v3.2 (seconde adjudication, 06/12)

Généré par `appliquer_v3_2.py` (python3 -I) à partir de la v3.1 et de `decisions.json` (SHA-256 dans MANIFESTE.json). Aucune valeur n'a été saisie à la main.

## 1. Comptes par famille et par verdict

| famille | corriger | garder | ne_pas_suivre | suivre | total |
|---|---|---|---|---|---|
| reference_quantification | 6 | 0 | 2 | 0 | 8 |
| espace_partie_temps | 21 | 0 | 0 | 2 | 23 |
| modalite_negation_contextes | 1 | 0 | 0 | 0 | 1 |

Éléments effectivement remplacés : 30 (reference_quantification 6, espace_partie_temps 23, modalite_negation_contextes 1).

## 2. Comptes par cause

| famille | D1 | D3 | forme | noms_propres_06_12 |
|---|---|---|---|---|
| reference_quantification | 5 | 0 | 2 | 1 |
| espace_partie_temps | 14 | 1 | 2 | 6 |
| modalite_negation_contextes | 0 | 0 | 0 | 1 |

## 3. Statuts avant / après (tous éléments, cas et variantes)

### reference_quantification

| statut | avant (v3.1) | après (v3.2) | écart |
|---|---|---|---|
| contradictoire | 1 | 1 | +0 |
| divergent | 1 | 1 | +0 |
| ecartee | 11 | 5 | -6 |
| ecartee_sous_hypotheses | 1 | 1 | +0 |
| etablie | 68 | 68 | +0 |
| etablie_sous_hypotheses | 53 | 53 | +0 |
| inconnue | 44 | 50 | +6 |
| non_certifiee | 4 | 4 | +0 |

### espace_partie_temps

| statut | avant (v3.1) | après (v3.2) | écart |
|---|---|---|---|
| contradictoire | 1 | 1 | +0 |
| divergent | 10 | 1 | -9 |
| ecartee | 16 | 4 | -12 |
| etablie | 60 | 60 | +0 |
| etablie_sous_hypotheses | 35 | 44 | +9 |
| inconnue | 40 | 52 | +12 |
| non_certifiee | 9 | 9 | +0 |

### modalite_negation_contextes

| statut | avant (v3.1) | après (v3.2) | écart |
|---|---|---|---|
| ecartee | 4 | 4 | +0 |
| ecartee_sous_hypotheses | 1 | 0 | -1 |
| etablie | 57 | 57 | +0 |
| etablie_sous_hypotheses | 21 | 21 | +0 |
| inconnue | 62 | 63 | +1 |
| non_certifiee | 4 | 4 | +0 |

## 4. Éléments provisoires

- v3.1 : 55 ; v3.2 : 61.

## 5. Entrées du journal

| id | famille | verdict | cause | action | statut avant | statut après | provisoire avant | provisoire après |
|---|---|---|---|---|---|---|---|---|
| rq-024#2 | reference_quantification | corriger | noms_propres_06_12 | remplace | ecartee | inconnue | None | None |
| rq-014 | reference_quantification | corriger | D1 | remplace | ecartee | inconnue | None | lacune_du_guide:4 |
| rq-014#0 | reference_quantification | corriger | D1 | remplace | ecartee | inconnue | None | lacune_du_guide:4 |
| rq-014#1 | reference_quantification | corriger | D1 | remplace | ecartee | inconnue | None | lacune_du_guide:4 |
| rq-014#5 | reference_quantification | corriger | D1 | remplace | ecartee | inconnue | None | lacune_du_guide:4 |
| rq-014#6 | reference_quantification | corriger | D1 | remplace | ecartee | inconnue | None | lacune_du_guide:4 |
| ep-008 | espace_partie_temps | corriger | noms_propres_06_12 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-008#0 | espace_partie_temps | corriger | noms_propres_06_12 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-008#1 | espace_partie_temps | corriger | noms_propres_06_12 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-008#4 | espace_partie_temps | corriger | noms_propres_06_12 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-008#2 | espace_partie_temps | corriger | noms_propres_06_12 | remplace | ecartee | inconnue | None | None |
| ep-008#3 | espace_partie_temps | corriger | noms_propres_06_12 | remplace | ecartee | inconnue | None | None |
| ep-009 | espace_partie_temps | corriger | D1 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-009#0 | espace_partie_temps | corriger | D1 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-009#1 | espace_partie_temps | corriger | D1 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-009#4 | espace_partie_temps | corriger | D1 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-009#5 | espace_partie_temps | corriger | D1 | remplace | divergent | etablie_sous_hypotheses | None | None |
| ep-009#3 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-012#3 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-017#2 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-020#3 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-022#2 | espace_partie_temps | corriger | D3 | remplace | ecartee | inconnue | None | None |
| ep-023 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-023#0 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-023#1 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-023#4 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| ep-023#3 | espace_partie_temps | corriger | D1 | remplace | ecartee | inconnue | None | None |
| mn-017#4 | modalite_negation_contextes | corriger | noms_propres_06_12 | remplace | ecartee_sous_hypotheses | inconnue | None | None |
| ep-021#3 | espace_partie_temps | suivre | forme | remplace | etablie_sous_hypotheses | etablie_sous_hypotheses | lacune_du_guide:8 | lacune_du_guide:1,8 |
| ep-024#2 | espace_partie_temps | suivre | forme | remplace | etablie_sous_hypotheses | etablie_sous_hypotheses | None | lacune_du_guide:1 |
| rq-001#4 | reference_quantification | ne_pas_suivre | forme | aucun_changement | etablie_sous_hypotheses | etablie_sous_hypotheses | lacune_du_guide:1 | lacune_du_guide:1 |
| rq-010#4 | reference_quantification | ne_pas_suivre | forme | aucun_changement | etablie_sous_hypotheses | etablie_sous_hypotheses | lacune_du_guide:2 | lacune_du_guide:2 |

## 6. Contrôles

- Chaque id existe une seule fois (v3.1 et v3.2) : oui.
- Ordre et ensemble des ids inchangés : oui.
- Nombre d'éléments par famille inchangé (sommet et total) : oui.
- Éléments hors décisions identiques après sérialisation canonique : 473 contrôlés, 0 écart.
- Liste des variantes des cas de base conservée : oui.
- statut_v3_1 de chaque décision égal à la v3.1 ; statut_nouveau égal à element_nouveau : oui.
- Les trois JSON produits se relisent et sont égaux en contenu : oui.

## 7. Anomalies et signalements

- Aucune.
