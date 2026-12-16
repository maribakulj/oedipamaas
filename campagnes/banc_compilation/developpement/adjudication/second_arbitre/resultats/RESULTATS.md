# Contrôle de l'adjudication par un second arbitre : résultats (15/12)

136 points tirés dans 122 unités (graine 20261215) ; trois seconds arbitres S1, S2, S3 (lecture première scellée sur la feuille seule, puis décision des seuls points tirés, sans connaître la décision du premier arbitre). Comparaison par `outil/comparer.py`. Les 52 cas « indéterminés » (deux lectures libres) ont été jugés à l'aveugle (ordre A/B tiré, auteurs cachés ; clé dans `prive/cle_jugement.json`) par un juge d'équivalence distinct : 46 accords, 6 désaccords ; lecture stricte (3 accords « par silence » basculés) : 43 / 9.

| strate | points | accord sur la valeur retenue (jugée / stricte) | accord sur le classement | accord conjoint (jugé / strict) |
|---|---|---|---|---|
| P1 accords rouverts | 56 | 69,6 % [56,7 ; 80,1] / 66,1 % | 80,4 % | 69,6 % / 66,1 % |
| P2 erreurs fondées sur une règle | 40 | 95,0 % [83,5 ; 98,6] / 92,5 % | 95,0 % | 95,0 % / 92,5 % |
| P3 tirage de contrôle | 40 | 92,5 % [80,1 ; 97,4] / 92,5 % | 85,0 % | 77,5 % / 77,5 % |
| P3 pondéré par lot | — | 92,6 % | 85,3 % | — |

Lecture :
- Les décisions ordinaires (P3) et celles qui appliquent une règle du journal (P2) sont reproduites dans plus de 90 % des cas : l'adjudication est fiable sur ces points.
- Les **accords rouverts** (P1 : le premier arbitre a jugé fausses les deux annotations alors qu'elles s'accordaient) sont la partie fragile : un tiers environ ne sont pas reproduits. Dans 7 cas, le second arbitre maintient l'accord des annotateurs que le premier avait rouvert. Limite : 38 des 56 points P1 montrent l'accord X = Y au second arbitre, ce qui peut favoriser son maintien.
- Les classements diffèrent surtout entre `desaccord_de_forme` et `erreur_annotation` (P3 : 5 cas) : la frontière entre forme et contenu est à préciser en v2.2.

Constats pour la v2.2 du guide : pas de classement pour un accord confirmé ou maintenu (S1, S2 l'ont rangé en `desaccord_de_forme`) ; échappement d'une apostrophe dans une clé (`'AQUILIUS M'.'` illisible par SWI-Prolog) ; « female saint » (lettre du 5.2 contre la pratique) ; R-25 contre 5.6 pour un nom d'action écrit comme référent ; lecture de « implique » (§ 6) ; listes des critères manquants dans `arbitres/S*/BILAN.md`.

Fichiers : `comparaison.{md,json}` (sans jugement), `comparaison_jugee.{md,json}`, `comparaison_jugee_stricts.{md,json}`, `jugement/` (CAS.md, jugements.json, jugements_stricts.json, MOTIFS.md), `construire_jugement.py`.
