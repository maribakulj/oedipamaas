# Précision de l'indexation libre (c5) : résultats (14/12)

Protocole : `PROTOCOLE.md`. Population et tirage : moteur fusionné 6c9eadb, K iconclass_04 (k.pl 34d8056a), graine 20261214 (`echantillon/manifeste.json`).
Référence : accord des deux annotateurs (194 éléments sur 200), ou décision de l'adjudicateur à l'aveugle (6 éléments).
Mesures : `adjudication/mesures.json`, produites par `scripts/mesurer_precision.py`.

## Accord avant adjudication

| langue | accord brut | κ de Cohen (réponse) | accord avec la spécificité |
|---|---|---|---|
| fr | 98/100 | 0,937 | 98/100 |
| en | 98/100 | 0,942 | 96/100 |

Les deux annotateurs sont des agents du même type, isolés l'un de l'autre. Leurs erreurs peuvent être corrélées, et le κ peut surestimer l'accord qu'auraient des annotateurs humains.

## Précision = juste / (juste + fausse), intervalle de Wilson à 95 %

Aucune réponse `indecidable` ne reste après adjudication.

| langue × strate | juste | fausse | précision | IC 95 % |
|---|---|---|---|---|
| fr S1 (appui lexical direct) | 17 | 23 | 42,5 % | 28,5–57,8 |
| fr S2 (le reste) | 2 | 58 | 3,3 % | 0,9–11,4 |
| en S1 | 17 | 23 | 42,5 % | 28,5–57,8 |
| en S2 | 4 | 56 | 6,7 % | 2,6–15,9 |

Par type de texte (effectifs petits, intervalles larges) : voir `adjudication/mesures.json`.
- En S2, la précision est d'au plus 9 % dans tous les types.
- En S1, elle va de 29 % (en, négatif) à 60 % (en, indéterminé).

Estimation par langue, pondérée par les effectifs de strate. L'intervalle vient d'une approximation normale stratifiée.

| langue | précision | IC 95 % | poids de S1 dans la population |
|---|---|---|---|
| fr | 4,5 % | 0,1–8,9 | 3,0 % |
| en | 10,3 % | 4,4–16,2 | 10,2 % |

Tous les codes de l'échantillon ont le statut `conditionnel` : aucun n'est certifié dans c5.
`trop_generale` : 1 juste sur 19 en fr, 2 sur 21 en en.

## Lecture

- **Résultat observé.** L'indexation libre sous hypothèses produit surtout des codes faux : en population, plus de 9 codes sur 10 en français et environ 9 sur 10 en anglais. La largeur des hypothèses de sens et de connaissance est confirmée.
- **Vue (c) : plus que de la concision, mais pas assez.** S1 est nettement meilleure que S2 dans les deux langues (42,5 % contre 3 à 7 %), avec des intervalles disjoints. Pourtant, 57,5 % des codes S1 restent faux.
  - L'appui lexical direct ne garantit pas la justesse : il ne dit rien de la validité sémantique du sens.
  - Cela confirme la règle de terminologie du 14/12 : `appui_lexical_direct` ne vaut pas plausibilité.
- **Textes positifs.** La précision n'y est pas meilleure, parce qu'elle porte sur les codes libres, qui diffèrent de la notation visée.
- **Ce que la mesure ne dit pas.** Elle ne dit pas si la préférence entre preuves ou une sélection contextuelle des sens améliorerait la précision. Elle sert de point de départ pour mesurer ces changements à périmètre égal (M1 de POLITIQUE_PREFERENCE, X7 de l'étude de sélection contextuelle).

## Sensibilité aux points de protocole relevés par l'adjudicateur

1. **Frontière `fausse` / `indecidable`** quand le texte se tait sur le trait qui définit la notation : la règle appliquée est `fausse` (5f201a4c fr S1, 51bff53e en S1).
2. **Codes de parties du corps** : une partie nommée comme repère visible compte comme montrée (ebd13eba fr S1, 5be8faa1 en S1).
3. **« Implique nécessairement » face à une implicature forte.** Une lecture stricte ferait passer ebd13eba et 5be8faa1 à `fausse`. S1 descendrait alors à 40,0 % en fr comme en en.
4. **Code résiduel (« other industries ») attribué faute de précision** : jugé `fausse` (4a03a6fa en S2). La lecture contraire porterait en S2 à 8,3 %.
5. **Ensemble des lectures les plus favorables** (5f201a4c juste, 4a03a6fa juste) : fr S1 45,0 %, en S2 8,3 %.

Aucune de ces lectures ne change la conclusion. Les points 1 à 4 restent des dépendances du protocole à trancher avant une qualification humaine ; ce ne sont pas des règles établies.

## Limites (déclarées d'avance, rappelées)

- Bancs de développement.
- 100 couples par langue.
- Annotateurs agents, non iconographes.
- S1 est perceptible dans les feuilles (limite 6 du manifeste).
- L'identité des codes avec la mesure 6f09031 n'est contrôlée que par les comptes par texte : ils sont égaux sur 592 textes, et 8 textes fr sont exclus.
