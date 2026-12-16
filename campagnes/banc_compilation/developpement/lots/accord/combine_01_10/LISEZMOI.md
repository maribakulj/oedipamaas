# Accord, lots 01 à 10 réunis (993 unités, partition de développement, guide v2.1)

Mesure seule : aucune adjudication, aucune fiche modifiée. Le script `scripts/accord_lots_v21.py generique` reçoit deux
fichiers obtenus par concaténation des fiches initiales archivées (`annotations_initiales/*/fiches.json`, empreintes dans
`annotations_initiales/SHA256SUMS.txt`) :

- annotateur 1 : E, G, I, K, N, P, R, U, W, Y (premier annotateur des lots 01 à 10) ;
- annotateur 2 : F, H, J, M, O, Q, T, V, X, Z.

**Étiquettes.** Le rapport nomme les colonnes « W » et « X » : le script prend le nom d'un annotateur parmi les fiches
concaténées. Lire « annotateur 1 » et « annotateur 2 ». Les κ portent sur la réunion des constructions des dix lots, non
sur une moyenne. L'IC bootstrap tire les unités (graine 1412), sans regrouper par lot ; il ne tient pas compte de l'effet
« paire d'annotateurs ». Les κ par lot sont dans `lot_01` à `lot_10`.

Les fichiers concaténés ne sont pas archivés : ils se reconstruisent à l'identique à partir des fiches archivées, dans
l'ordre des lots.
