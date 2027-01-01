# Classes des écarts autorisés, lot « DIS » (deux noms dits identiques ne sont pas dits distincts ; écrites avant la production des sorties de référence, 01/01/2027)

Lot : règle DIS (`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 15). Diff : `lot.diff` (un fichier moteur).

Ce qui avait été vu avant d'écrire ces classes, à déclarer : les bases de la CI construites depuis la tête de la branche, avant et après le lot, avaient
été comparées. Dans `requetes_index.pl`, une seule ligne changeait (`71A3`, anglais) ; `definitions_index.pl` était identique ; l'empreinte de l'index
passait de `45ac0701…` à `94096efe…`. Aucune sortie de document de l'arbre « après » de cette étape n'avait été produite ni comparée. Les classes
ci-dessous sont tirées de la spécification de la règle.

Index de la base de la CI (`requetes_index.pl`) : seules changent les lignes dont la suffisante, ou une de ses alternatives, portait `distincts(X, Y)`
alors que X et Y sont reliés par les `meme` de la même conjonction (fermeture réflexive, symétrique, transitive) ; ces atomes sont retirés, la famille
suit la forme de la suffisante. Ni statut, ni raisons, ni nécessaire, ni type, ni `meme` ne changent. Aucune autre ligne. `definitions_index.pl` et
`libelles_lus.pl` : identiques.

Sorties : `versions.base` (l'empreinte de l'index). Pour un code d'une ligne de la classe ci-dessus seulement : sa condition, contradictoire avant,
devient satisfiable ; un établissement ou une preuve qui en découle, sans le `distincts` retiré, est admis et devra être déclaré ligne à ligne. Aucun
autre code ajouté, retiré ou déplacé ; les récapitulatifs et les comptes des manifestes ne changent que par ce qui en découle exactement.
