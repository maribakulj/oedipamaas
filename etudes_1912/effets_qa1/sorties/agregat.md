### T1. Faits d'individus émis, par nature

| K | alias | dont attestés | dont non attestés | dont contestés | distincts | dont attestés | dont non attestés | dont contestés | manifeste : non certains (alias / distincts) |
|---|---|---|---|---|---|---|---|---|---|
| avant_synthetique_a | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 | (absent) / (absent) |
| apres_synthetique_a | 12 | 8 | 2 | 2 | 8 | 6 | 2 | 0 | 4 / 2 |
| avant_synthetique_a_attestees | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 | (absent) / (absent) |
| apres_synthetique_a_attestees | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 | 0 / 0 |

- apres_synthetique_a : alias non certains 4, conflits F-2 (alias non certain à extrémités certainement distinctes) 3 : [i03-i04-direct_isole,i05-i06-direct_isole,i07-i08-sur_chemin(3)]
- apres_synthetique_a_attestees : alias non certains 0, conflits F-2 (alias non certain à extrémités certainement distinctes) 0 : []
- avant_synthetique_a : alias non certains 0, conflits F-2 (alias non certain à extrémités certainement distinctes) 0 : []

### T3. Statuts AVANT -> APRÈS, mode `complet`, par forme de requête

| forme | requêtes | inchangées | gains | pertes | latéraux | pertes `etablie` -> moins | gains -> `etablie` |
|---|---|---|---|---|---|---|---|
| a | 72 | 72 | 0 | 0 | 0 | 0 | 0 |
| b | 628 | 620 | 8 | 0 | 0 | 0 | 0 |
| c | 628 | 608 | 0 | 20 | 0 | 0 | 0 |
| d | 628 | 608 | 0 | 20 | 0 | 0 | 0 |
| e | 628 | 608 | 4 | 0 | 16 | 0 | 0 |
| tous | 2584 | 2516 | 12 | 40 | 16 | 0 | 0 |

### T3b. Triplets (AVANT, K⁻, APRÈS) en mode `complet`, hors triplets constants

| groupe | AVANT | K⁻ | APRÈS | requêtes |
|---|---|---|---|---|
| touche | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue | 16 |
| touche | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee | 16 |
| touche | etablie_sous_hypotheses | inconnue | inconnue | 4 |
| touche | etablie_sous_hypotheses | non_certifiee | non_certifiee | 4 |
| touche | inconnue | etablie_sous_hypotheses | etablie_sous_hypotheses | 4 |
| touche | inconnue | inconnue | non_certifiee | 16 |
| touche | non_certifiee | etablie_sous_hypotheses | etablie_sous_hypotheses | 4 |
| touche | non_certifiee | non_certifiee | etablie_sous_hypotheses | 4 |

(2516 requêtes sur 2584 ont le même statut AVANT, sous K⁻ et APRÈS.)

### T4. Critères du prototype sur les requêtes APRÈS à preuve (`etablie` ou `etablie_sous_hypotheses`), contre le témoin K⁻

| statut APRÈS | APRÈS plus fort que K⁻ | C_E depend | C_E independant | C_X depend | C_C contamine |
|---|---|---|---|---|---|
| etablie | plus_fort (0 requêtes) | 0 | 0 | 0 | 0 |
| etablie | non (158 requêtes) | 0 | 158 | 0 | 0 |
| etablie_sous_hypotheses | plus_fort (4 requêtes) | 4 | 0 | 4 | 4 |
| etablie_sous_hypotheses | non (1154 requêtes) | 0 | 1154 | 0 | 8 |

### T5. `complet` contre `attestees_seules`, par forme (requêtes dont les statuts diffèrent)

| forme | AVANT : diffèrent | APRÈS : diffèrent | dont complet plus fort | dont complet plus faible | dont latéral |
|---|---|---|---|---|---|
| a | 0 | 0 | 0 | 0 | 0 |
| b | 0 | 8 | 8 | 0 | 0 |
| c | 0 | 20 | 0 | 20 | 0 |
| d | 0 | 20 | 0 | 20 | 0 |
| e | 0 | 20 | 4 | 0 | 16 |
| tous | 0 | 68 | 12 | 40 | 16 |

### T5b. Mêmes statuts, natures d'hypothèses différentes entre `complet` et `attestees_seules`

AVANT : 0 requêtes ; APRÈS : 0 requêtes.

### T6. Requêtes qui changent de statut (langues fr-fr et en-en ; les couples fr-en / en-fr sont dans le TSV)

| forme | clés | langues | AVANT | K⁻ | APRÈS (hypothèses) | C_E | C_X | C_C | attestees_seules (AVANT = APRÈS) |
|---|---|---|---|---|---|---|---|---|---|
| b | [GONTRAN,IVON] | fr | non_certifiee | non_certifiee | etablie_sous_hypotheses [designation,designation] | depend | depend | contamine | non_certifiee |
| b | [HILDEGARDE,IVON] | fr | non_certifiee | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee] | independant | independant | contamine | non_certifiee |
| c | [CADOC,DAGOBERT] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [ERWAN,FAUSTINE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,HILDEGARDE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,IVON] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [HILDEGARDE,IVON] | fr | etablie_sous_hypotheses | non_certifiee | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| d | [CADOC,DAGOBERT] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [ERWAN,FAUSTINE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,HILDEGARDE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,IVON] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [HILDEGARDE,IVON] | fr | etablie_sous_hypotheses | inconnue | inconnue [] | - | - | - | etablie_sous_hypotheses |
| e | [CADOC,DAGOBERT] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [ERWAN,FAUSTINE] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,HILDEGARDE] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,IVON] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [HILDEGARDE,IVON] | fr | inconnue | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee] | independant | independant | contamine | inconnue |
| b | [GONTRAN,IVON] | en | non_certifiee | non_certifiee | etablie_sous_hypotheses [designation] | depend | depend | contamine | non_certifiee |
| b | [HILDEGARDE,IVON] | en | non_certifiee | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee] | independant | independant | contamine | non_certifiee |
| c | [CADOC,DAGOBERT] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [ERWAN,FAUSTINE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,HILDEGARDE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,IVON] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [HILDEGARDE,IVON] | en | etablie_sous_hypotheses | non_certifiee | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| d | [CADOC,DAGOBERT] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [ERWAN,FAUSTINE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,HILDEGARDE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,IVON] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [HILDEGARDE,IVON] | en | etablie_sous_hypotheses | inconnue | inconnue [] | - | - | - | etablie_sous_hypotheses |
| e | [CADOC,DAGOBERT] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [ERWAN,FAUSTINE] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,HILDEGARDE] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,IVON] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [HILDEGARDE,IVON] | en | inconnue | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee,designation,designation] | independant | independant | contamine | inconnue |

### T7. Requêtes par paire de clés : une ligne par paire dont au moins une requête change de statut, et les paires à distincts non attesté (langues égales, fr-fr / en-en)

| paire | requêtes (4 langues x 4 formes b-e) qui changent | forme(s) | gain | perte | latéral |
|---|---|---|---|---|---|
| [CADOC,DAGOBERT] | 12 | [c,d,e] | 0 | 8 | 4 |
| [ERWAN,FAUSTINE] | 12 | [c,d,e] | 0 | 8 | 4 |
| [GONTRAN,HILDEGARDE] | 12 | [c,d,e] | 0 | 8 | 4 |
| [GONTRAN,IVON] | 16 | [b,c,d,e] | 4 | 8 | 4 |
| [HILDEGARDE,IVON] | 16 | [b,c,d,e] | 8 | 8 | 0 |

- paire [ALDOVRAND,BERENGUER] (distincts non attesté) : 16 requêtes mesurées, 0 changent de statut.

- paire [YSOLINE,YSOLINE] (distincts non attesté) : 16 requêtes mesurées, 0 changent de statut.

