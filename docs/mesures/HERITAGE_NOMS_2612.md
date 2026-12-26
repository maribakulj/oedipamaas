# E-H : l'héritage n'élargit plus un nom aux autres individus (26/12)

Spécification : « l'héritage d'une personne n'élargit pas un nom aux autres individus » (E-H, v0.1). Code :
`oedipamaas/socle/requetes_iconclass.pl`, `heritage/5`.

## La règle

Sur la variable qui porte déjà le nom `K` d'une personne (forme H1), l'héritage ajoutait toutes les clés de nom de
l'ancêtre. Une liste de noms est une disjonction : « story of David and Goliath » faisait qu'un Goliath seul satisfaisait
une scène de David.

- **Condition suffisante.** Seules sont ajoutées les clés de l'ancêtre que la ressource déclare être des noms du même
  individu que `K`, c'est-à-dire la liste des noms d'une notation d'individu ou de récit d'une personne. Les noms propres
  cités par un libellé « story of X » ne déclarent rien. La liste d'une paire « A & B » est celle de deux individus et ne
  dit pas quelle clé va à qui. Dans ces deux cas la liste reste `[K]`.
- **Condition nécessaire.** Elle ne change pas : elle doit rester impliquée par toute lecture, et en retirer des noms la
  rendrait plus forte, au risque d'écarter un code légitime.
- **Forme H3** (`nom(v(personne), Ks)`) et raison `personne_heritee_non_liee` : inchangées. La raison reste jugée sur la
  forme à toutes les clés, y compris là où la suffisante n'en ajoute plus aucune.

## Mesures

Avant : la base de référence de `main` au commit `20bebdf7`. Après : la même base, seul `requetes_index` reconstruit.
Comparaison des 81 394 lignes (notation, langue).

| | en | fr | total |
|---|---|---|---|
| lignes changées | 516 | 458 | 974 |
| suffisantes changées | 516 | 458 | 974 |
| nécessaires changées (à l'octet) | 0 | 0 | 0 |
| statuts changés | 0 | 0 | 0 |
| `compilee` (avant = après) | 5 118 | 4 707 | 9 825 |

- **Ancêtre** des lignes changées : « story of » pour 869 (469 en, 400 fr), une paire pour 105 (47 en, 58 fr).
- **Raisons :** 5 lignes changent : `non_couvert(psyco)` ajoutée (`92D19213` en) ; `collision_de_soeurs` retirée de quatre
  lignes dont les suffisantes ne sont plus identiques (`71A814`, `71A815` fr ; `73A237`, `73A238` en). Aucune ligne ne
  devient `compilee`.
- **Les 497 lignes `compilee` du diagnostic** restent `compilee`. 107 sont réduites à `[K]`. 390 gardent la liste entière
  d'un individu : 373 ne contiennent que des variantes, 17 contiennent une clé impure (13 nettes, 4 douteuses), à la
  lecture d'un seul agent.
- **Inclusion.** Les 974 formules changées ne diffèrent que par des listes de noms réduites (contrôle structurel,
  0 écart) : la nouvelle suffisante implique l'ancienne, donc aussi la nécessaire, inchangée. `inclusion.pl` rend 526
  `oui`, 0 `non`, 448 `indetermine(cas_non_etabli)` ; sur ces 448, l'inclusion d'une requête dans elle-même est aussi
  indéterminée, c'est une limite de la méthode.
- **Typage :** `typage_libelles.pl` et `typage_parentheses.pl` identiques à l'octet.
- **Tests plunit** (160 fichiers), sans base et avec base : mêmes codes de sortie et mêmes tests signalés que sur
  `main` (des échecs antérieurs à E-H subsistent, inchangés). Aucun test n'est modifié.
- **CI `chaine-complete-sur-extraits`** rejouée en local : 85 réussis. L'index des extraits est identique à celui de
  `main` : la CI n'exerce pas ce cas et ne prouve rien sur E-H.
- **Non mesuré :** l'effet sur les codes rendus (banc, notices neuves, codes faux évités, codes justes perdus), prévu par
  la spécification.

## Limites

- **Listes de noms impures.** Ce défaut vient de la construction des listes des notations d'individu, hors du périmètre
  de E-H : l'héritage les reprend comme avant, et les notations les portent elles-mêmes. À la lecture des 1 371 listes
  distinctes, 149 portent au moins une clé qui n'est pas un nom de l'individu. 1 842 lignes de l'index les portent dans
  leur suffisante, dont 132 `compilee`. Une ligne peut relever de deux catégories.

| catégorie | exemples | listes | lignes | dont `compilee` |
|---|---|---|---|---|
| autre individu | `AUGUSTINE` (Nicolas de Tolentino), `PAUL` (Barnabé), `VENUS` (Énée) | 32 | 317 | 22 |
| ordre religieux | `BENEDICTINE`, `DOMINICAN`, `CARMELITE` | 16 | 405 | 18 |
| lieu | `CANTERBURY`, `ANTIOCH`, `SPARTA` | 14 | 295 | 17 |
| adjectif ou peuple | `ROMAN`, `AMERICAN`, `CUMAEAN` | 18 | 170 | 32 |
| nom commun | `GRAAL`, `MARTYRS`, `CAT` | 13 | 164 | 19 |
| titre ou fragment | `STS`, `C`, `M`, `THEO` | 8 | 122 | 8 |
| douteux | `AGRICOLA`, `LEBUIN`, `DONATIEN`, `MARCUS` | 17 | 298 | 20 |
| libellé français décalé (95B) | `HYPSIPYLE` (Hélène), `AMAZONES` (Alceste) | 38 | 191 | 0 |

  Le jugement est celui d'un seul agent ; il est à vérifier avant toute correction. Les libellés français de la famille
  95B sont décalés d'une entrée dans la ressource ; le registre des défauts (C14) le connaît, et aucune des lignes
  concernées n'est `compilee`. Les noms que le lecteur tire directement des libellés (hors listes d'individu) n'ont pas
  été examinés ; `['STS']` seul et `['STS COME']` seul y apparaissent (18 lignes, aucune `compilee`).
- **Paires.** La suffisante d'une scène d'une paire perd les équivalences de langue (`COSMAS` ne reçoit plus `COME`). Elle
  est plus stricte, pas plus juste quand `K` n'est pas un nom (`STS`).
- **Forme H3** inchangée : `nom(v(personne), Ks)` garde toute la liste de l'ancêtre, plusieurs individus compris.
