# Classes d'écarts autorisés du lot « lecture indépendante du lot » (gelées avant toute production, 22/12/2026)

Le lot : le seul diff de `oedipamaas/socle/udpipe.pl` de la PR #84 (`--immediate`). Écarts autorisés entre les références
produites par l'arbre « avant » (lot D2 après, 0a61e781) et l'arbre « après » (le même + ce diff), même procédure :

- C1 : l'empreinte du code et de l'index dans `versions.base` (udpipe.pl est dans l'empreinte des trois maillons de la base).
- C2 : dans la base de la CI, une analyse de libellé (libelles_lus) ne change que si la lecture de ce libellé dans son lot
  (avant) diffère de sa lecture seul ; une ligne de `definitions_index.pl` ou de `requetes_index.pl` ne change que si sa
  notation a un tel libellé (ou en dépend par l'arbre).
- C3 : dans les sorties, une ligne de document ne change (codes, statuts, preuves, hypothèses) que si (a) sa lecture dans le
  lot de la commande (avant) diffère de sa lecture seule, ou (b) le code touché a une ligne d'index modifiée (C2) ;
  les comptes des manifestes ne changent que par ces lignes.
- Tout autre écart arrête la procédure.
Contrôle préalable : l'arbre « avant », avec sa base de la CI, reproduit les références actuelles octet pour octet.
