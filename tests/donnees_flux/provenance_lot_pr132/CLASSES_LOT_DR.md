# Classes d'écart du lot R-P v3.4 et désignation relationnelle (PR 132), gelées avant toute production depuis l'arbre de référence

Source de la déclaration : le rapport d'intégration du lot (job « chaine-complete-sur-extraits », sortie de la tête projetée
contre l'ancienne référence : écart sur les seuls termes `graphe(H)`). Ces classes sont donc écrites après l'observation de
l'échec de la CI sur la tête, mais avant toute production depuis l'arbre de référence.

Écarts autorisés entre les anciennes et les nouvelles références :

1. dans `sortie_reference_descriptions_ci.jsonl.gz`, l'argument `H` des termes `graphe(H)` des preuves ; le nombre de ces
   termes, leur place et tout le reste de chaque ligne sont inchangés.

Aucun autre écart n'est autorisé : les six autres fichiers de référence (sorties `avec_fautes` et `texte`, deux manifestes,
deux récapitulatifs) sont identiques octet pour octet ; aucun code, statut, preuve (hors `graphe(H)`), hypothèse, compte,
`versions.base` ni protocole ne change. Un écart hors de cette classe arrête la procédure : la référence n'est pas écrite.
