# Classes d'écarts autorisés du lot « PR-1, passif réduit des libellés Iconclass anglais » (gelées avant toute production, 23/12/2026)

Le lot : `git diff 1f660bf8 eba877f8` (main, tête de la branche après fusion de main) restreint à cinq fichiers moteur :
`oedipamaas/socle/interpretation.pl`, `oedipamaas/socle/requetes_iconclass.pl`, `oedipamaas/socle/definitions.pl`,
`oedipamaas/socle/compilation.pl`, `outils/definitions/compiler_definitions.pl`. Ni docs, ni tests ;
`outils/bancs/adaptateur_scene.pl` n'est pas repris (il n'est pas dans la chaîne de la CI : seul `outils/bancs/mesurer_moteur.pl` le charge).
Arbre de départ : l'arbre « après » de la huitième étape, a921e52cf4e4e49fa2c29c87fb4a83cdae38c4ae.

Soit L l'ensemble des couples (notation, langue) dont la ligne de `requetes_index.pl` diffère entre la base de la CI construite
depuis l'arbre « avant » et celle construite depuis l'arbre « après ». L est calculé sur les bases seules, sans les sorties.

Écarts autorisés entre les références produites par l'arbre « avant » et par l'arbre « après » :

- P1 : l'empreinte dans `versions.base` (lignes de sortie et manifestes). `versions.regles` est neutralisée, comme toujours.
- P2 : dans les sorties, un écart ne porte que sur un code Iconclass dont le couple (notation, langue du document) est dans L :
  son statut, sa preuve, sa présence (code ajouté ou retiré), `compilation.raisons`. La recopie de `compilation.raisons` dans la
  raison de non-établissement `compilation_partielle` en découle (précédent des étapes 3 à 5). Les codes dont le couple n'est
  pas dans L ne changent par aucune feuille, et l'ordre relatif des codes gardés ne change pas.
- P3 : conséquence arithmétique de P2, et d'elle seule : les comptes des manifestes et des récapitulatifs qui comptent les codes
  ou les statuts touchés par P2. Chaque compte changé est recalculé depuis les lignes de la sortie.
- Tout autre écart arrête la procédure.

Contrôle préalable : l'arbre « avant », avec sa base de la CI, reproduit les sept références actuelles octet pour octet.
