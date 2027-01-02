# Classes des écarts autorisés, lot « DIS » v0.2 (identité dite par la forme ; écrites avant la production des sorties de référence, 02/01/2027)

Lot : règle DIS v0.2 avec les amalgames français (`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 15). Diff : `lot.diff` (trois fichiers moteur). Il
remplace le lot de la v0.1, jamais intégré (D-3 non tenu).

Ce qui avait été vu avant d'écrire ces classes, à déclarer : les index des bases de la CI de `main` et de la tête de la branche avaient été comparés :
une seule ligne de `requetes_index.pl` change (`71A3`, anglais), qui reçoit `identite_non_etablie('GARDEN','GENESIS')` en gardant ses `distincts` ;
`definitions_index.pl` est identique. Aucune sortie de document de l'arbre « après » de cette étape n'avait été produite ni comparée. Les classes
ci-dessous sont tirées de la spécification.

Index de la base de la CI (`requetes_index.pl`) : seuls changent (1) le retrait de `distincts(X, Y)` entre identités établies par la forme (la famille
suit la forme de la suffisante) ; (2) l'ajout, à la fin des raisons, de `identite_non_etablie(N1, N2)` sur une ligne dont la suffisante exige encore
`meme` et `distincts` d'un couple ; (3) avec (2), le passage de `compilee` à `partielle` (notes `recuperee` retirées). Aucun statut ne monte ; ni
nécessaire, ni type, ni `meme`. `definitions_index.pl` et `libelles_lus.pl` : identiques.

Sorties : `versions.base` (l'empreinte de l'index). Pour un code d'une ligne changée : la raison ajoutée paraît dans les raisons de sa compilation, et
ce qui découle d'un statut abaissé ; chaque feuille doit être déclarée ligne à ligne. Aucun autre code ajouté, retiré ou déplacé ; les récapitulatifs
et les comptes des manifestes ne changent que par ce qui en découle exactement.
