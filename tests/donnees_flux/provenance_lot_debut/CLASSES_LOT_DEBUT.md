# Classes d'écarts autorisés du lot « début d'un texte lu seul » (gelées avant toute production, 23/12/2026)

Le lot : le diff de `oedipamaas/socle/udpipe.pl` (`relire_debuts/5` : un texte dont la première phrase commence par
une abréviation coupée, « St » « . », ou par un guillemet ouvrant collé au mot suivant, est relu précédé d'une phrase « . »)
et celui de `oedipamaas/socle/oedipamaas.pl` (mémoire de la commande : relecture d'une ligne par un fichier en mémoire, ligne
trop grande signalée en `erreur_interne`, hachage de la sortie par `crypto_file_hash/3`). Amendement du 23/12, AVANT toute
production : ajout du second fichier ; le hunk du hachage ne s'applique pas à l'arbre de départ, qui n'a pas
`sha256_du_fichier/2` (déclaré dans `controle_hunks.txt`).
Écarts autorisés entre les références produites par l'arbre « avant » (l'arbre « après » de la septième étape, 0a628bf6) et
l'arbre « après » (le même + ce diff), même procédure :

- C1 : l'empreinte du code et de l'index dans `versions.base` (udpipe.pl est dans l'empreinte des trois maillons de la base),
  et l'empreinte des règles (`versions.regles` : udpipe.pl et oedipamaas.pl en font partie).
- C4 : le diff de `oedipamaas.pl` ne change aucune autre feuille (aucune ligne des références n'approche la limite de pile).
- C2 : dans la base de la CI, une ligne `partie/7` de `libelles_lus.pl` ne change que si son libellé déclenche la relecture
  (`debut_defectueux/1` vrai pour sa lecture seule, AVANT) ; une ligne `type/2` ou `aspect/3` ne change que pour une
  notation qui a un tel libellé ; une ligne de `definitions_index.pl` ou de `requetes_index.pl` ne change que si sa
  notation a un tel libellé, ou en dépend par l'arbre (parent, enfant, notation à clé de la même racine).
- C3 : dans les sorties, une ligne de document ne change (codes, statuts, preuves, hypothèses) que si (a) le texte du
  document déclenche la relecture, ou (b) le code touché a une ligne d'index modifiée (C2) ; les comptes des manifestes ne
  changent que par ces lignes.
- Tout autre écart arrête la procédure.
Contrôle préalable : l'arbre « avant », avec sa base de la CI, reproduit les références actuelles octet pour octet (constaté
le 22/12 pour la septième étape ; les références n'ont pas changé depuis sur main).
