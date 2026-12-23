# Passif réduit des libellés anglais (PR-1) : qualification du 23/12

Spécification et données de qualification : hors dépôt (`etudes/compil_non_lie_2212/`, archive privée `qualif_pr1_2312/`). Lecteurs : modèles, contextes séparés, à l'aveugle ; aucune validation humaine. Critères fixés avant la première mesure et jamais modifiés.

| version | échantillon | justes après | justes avant | critère 1 (Wilson ≥ 0,90, by + sans_by) | critère 2 (compilee) | critère 3 (objets) | verdict |
|---|---|---|---|---|---|---|---|
| v0.3 | 90, graine 20261222 | 81 | 10 | 51/60, 0,739 | 15/15 | 15/15 | non qualifiée |
| v0.5 | 80 neufs, graine 20261223 | 79 | 11 | 60/60, 0,940 (2 cas adjugés) | 5/5 | 14/15 (`lieu=likeness`) | non qualifiée |
| v0.6 | 13 objets jamais vus | 13 | — | repris de v0.5 | repris de v0.5 | 13/13 | qualifiée |

v0.7 (revue Opus) ne fait que retirer des rôles ou rendre des lignes `partielle` : aucun rôle ajouté, aucun passage vers `compilee` entre v0.6 et v0.7, donc les mesures restent valables. Différentiel final contre main : `requetes_index` en 20 `partielle` → `compilee` (toutes par « by ») et 5 en sens inverse ; fr 1 et 1 (C9) ; `definitions_index` 67 `compilee` → `partielle`, aucun en sens inverse.

Limites : effectifs faibles sur les strates compilee et objet ; les rôles manquants ne sont pas jugés ; deux corrections de règle tirées d'échantillons, chacune requalifiée sur des cas jamais vus ; portée de la négation sur les conjoints non corrigée ; « caused by ship », « driven by water » perdent leur agent (perte prudente).

v0.8 (des principes au lieu de listes, § 3 octies) : la lecture change par rapport à la v0.7 (177 occurrences sur le chemin des requêtes, presque toutes des rôles retirés). Elle n'est **pas qualifiée** : la requalification fixée par la spécification reste à faire. Les mesures ci-dessus portent sur les versions antérieures.
