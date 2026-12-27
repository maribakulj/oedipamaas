# E-H : correction partielle de l'héritage des noms (26-27/12)

Spécification : « l'héritage d'une personne n'élargit pas un nom aux autres individus » (E-H, v0.2). Code :
`oedipamaas/socle/requetes_iconclass.pl`, `heritage/5`. Revue ciblée : 26/12, archivée avec ses relevés dans le dossier
du projet (`heritage_noms_2612/revue_2612/`).

**C'est une correction partielle.** Elle n'exécute pas H-1 (« seules les clés du même individu sont ajoutées ») : la
ressource actuelle ne permet pas de le décider clé par clé. Des suffisantes admettent encore un autre individu (limite 3).
Elle est un retrait pur sur les suffisantes : aucune ne devient plus large que sur `main`.

## La règle

Sur la variable qui porte déjà le nom `K` d'une personne (forme H1), l'héritage ajoutait toutes les clés de nom de
l'ancêtre. Une liste de noms est une disjonction : « story of David and Goliath » faisait qu'un Goliath seul satisfaisait
une scène de David.

Le choix se fait désormais **par ancêtre** :

- **liste d'une notation d'individu ou de récit** qui n'est ni un libellé « story of X » ni une paire : elle vaut
  déclaration de variantes et reste entière (D-EH-A) ;
- **libellé « story of X » ou paire « A & B »** : rien n'est déclaré, la liste reste `[K]` (D-EH-A, D-EH-P).

La condition **nécessaire** ne change pas : elle doit rester impliquée par toute lecture, et en retirer des noms la
rendrait plus forte, au risque d'écarter un code légitime. La forme H3 (`nom(v(personne), Ks)`) et la raison
`personne_heritee_non_liee` sont inchangées ; la raison reste jugée sur la forme à toutes les clés.

## Mesures

Avant : la base de référence de `main` au commit `20bebdf7`. Après : la même base, seul `requetes_index` reconstruit.
Comparaison des 81 394 lignes (notation, langue). La reprise d'un `main` plus récent est mesurée plus bas.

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
  lecture d'un seul agent. Aucune n'est ramenée à une sous-liste de variantes.
- **Inclusion.** Les 974 formules changées ne diffèrent que par des listes de noms réduites (contrôle structurel,
  0 écart) : la nouvelle suffisante implique l'ancienne, donc aussi la nécessaire, inchangée. `inclusion.pl` rend 526
  `oui`, 0 `non`, 448 `indetermine(cas_non_etabli)` ; sur ces 448, l'inclusion d'une requête dans elle-même est aussi
  indéterminée, c'est une limite de la méthode.
- **Typage :** `typage_libelles.pl` et `typage_parentheses.pl` identiques à l'octet.
- **Tests plunit** (160 fichiers), sans base et avec base : mêmes codes de sortie et mêmes tests signalés que sur
  `main` (des échecs antérieurs à E-H subsistent, inchangés). Aucun test n'est modifié.
- **CI `chaine-complete-sur-extraits`** rejouée en local : 85 réussis. L'index des extraits est identique à celui de
  `main` : la CI n'exerce pas ce cas et ne prouve rien sur E-H.

## Reprise de `main` (27/12)

`main` a avancé deux fois : `7c1b3caa`, puis `343dbcee` (PR #156, politique d'approbation et témoins), qui ajoute une
ligne à `requetes_iconclass.pl` et un module. Chaque fois, des fichiers qui entrent dans les empreintes de code de
`definitions_index` et de `requetes_index` changent : les deux index ont été reconstruits
(`--depuis=definitions_index`), avec le code de `main` d'une part, avec celui de la branche fusionnée d'autre part.

| produit (sha256) | `main` (`7c1b3caa` et `343dbcee`) | branche fusionnée (les deux fois) | avant puis après E-H sur `20bebdf7` |
|---|---|---|---|
| `definitions_index.pl` | `59aed6c9…` | `59aed6c9…` | `59aed6c9…`, inchangé |
| `requetes_index.pl` | `c036cf1f…` | `0b4de02a…` | `c036cf1f…`, puis `0b4de02a…` |

- **La fusion ne change rien aux mesures :** les index sont identiques à l'octet à ceux mesurés plus haut. Les comptes
  par ligne valent donc sur `343dbcee`. Aucune base de référence n'est régénérée : les reconstructions sont des copies de
  travail.
- Sur l'index fusionné à `7c1b3caa` (mêmes octets qu'à `343dbcee`), rejoués : les quatre contre-exemples de la limite 3
  (`oui` pour les quatre, comme sur `main`), les 729 lignes, les statuts des relevés des 127 et des 217 lignes.
- **CI `chaine-complete-sur-extraits`** rejouée en local sur chaque fusion : 85 réussis ; index des extraits identique à
  celui de `main`.
- **Tests plunit** sur la fusion à `343dbcee`, un processus par fichier, deux à la fois au plus ; mêmes codes de sortie,
  mêmes résumés et mêmes tests signalés que sur `main` `343dbcee` :

  | condition | fichiers | réussis | échoués | fichiers en code non nul |
  |---|---|---|---|---|
  | sans base | 168 | 8 813 | 30 | 4 |
  | avec base (fichiers qui la lisent) | 34 | 3 656 | 160 | 15 |

  Les échecs sont ceux de `main` à l'identique ; ils ne viennent pas d'E-H et ne sont pas corrigés ici. Les 134 autres
  fichiers ne lisent pas `OEDIPAMAAS_BASE` : leur résultat ne dépend pas de la base et n'a été pris que sans elle. Les
  tests d'acceptation d'E-H ne sont pas sur cette branche.
  - Un fichier (`test_defauts_ressource_dev`, avec base, sur `main`) a d'abord donné 10 échecs : des dossiers temporaires
    d'un processus antérieur de même numéro existaient déjà. Rejoué seul : 18 sur 18. Le premier journal est gardé.
  - `test_f27_decouplage` échoue (5 tests, groupe `vue_1_2`) sur `main` `343dbcee` comme sur la fusion, et passait à
    `7c1b3caa` : le groupe charge `sortie_noyau.pl` du commit `bdfba75`, qui appelle `codage:famille_justifiee/1`,
    disparu avec la PR #156. Sans ce commit (dépôt sans historique), le groupe est sauté.

## Limites

### 1. Le choix est fait par ancêtre, pas par clé

La liste de l'ancêtre est gardée entière ou réduite à `[K]` ; aucune clé n'est distinguée à l'intérieur d'une liste. Sur
8 052 lignes H1, 3 680 gardent une liste d'au moins deux clés (journal de H1 de la revue).

### 2. Les récits sont comptés comme déclarations de variantes

C'est la lecture de « même source » retenue par D-EH-A. Elle garde les synonymes portés par des notations de récit
(`HERCULES` / `HERACLES`, `JUPITER` / `ZEUS`) ; elle garde aussi les listes de récit impures. La lecture « notations
d'individu seulement » perdrait environ 1 891 lignes de synonymes (compte du testeur, non refait ici).

### 3. D'autres individus restent ajoutés par H1 : H-1 n'est pas atteint sur ces lignes

La liste d'une notation d'individu ou de récit réunit des noms du libellé, des parenthèses, des mots clés et de l'autre
langue. Ce n'est pas une déclaration d'identité. Quatre contre-exemples, exécutés par la revue (on remplace la liste par
le seul nom de l'autre individu : la requête obtenue est incluse dans la suffisante) :

| ligne | statut | situation qui satisfait la suffisante |
|---|---|---|
| `98B(DAMON)6` fr | compilee | « souffrances de Damon » est satisfaite par Phintias seul |
| `11H(NICHOLAS OF TOLENTINO)54` en | compilee | « Nicolas sauve un navire » est satisfaite par Augustin |
| `98B(CURTIUS, M.)6` fr | compilee | Marcus Curtius y est remplacé par Manlius |
| `92B2911` fr | partielle | « les Cyclopes forgent » est satisfaite par Vulcain |

Ces lignes sont les mêmes sur `main` : E-H ne crée pas ce défaut, il ne le corrige pas.

Deux comptes, de deux critères différents :

- **Critère des tests d'acceptation** (une liste de récit qui contient un autre individu ou un non-nom) : **45 lignes**,
  dont 5 `compilee`, toutes françaises.

  | famille | notations (préfixe et suffixes) | lignes | dont `compilee` |
  |---|---|---|---|
  | Cyclopes et Vulcain | `92B291` 1, 11, 12, 13, 2, 21, 22, 23 (fr) | 8 | 0 |
  | Mort et Hypnos | `92N51`, `92N52` (fr) | 2 | 0 |
  | Curtius et Manlius | `98B(CURTIUS, M.)` 6 (en, fr), 68 (fr), 69 (en, fr) | 5 | 1 |
  | Damon et Phintias | `98B(DAMON)` 6, 61, 68, 69 (en, fr) | 8 | 1 |
  | Dion et sa femme | `98C(DION'S WIFE)` 6, 61, 68, 69 (en, fr) | 8 | 1 |
  | Hasdrubal et sa femme | `98C(HASDRUBAL'S WIFE)` 6, 68, 69 (en, fr) | 6 | 1 |
  | Femmes romaines | `98C(ROMAN WOMEN)` 5, 51 (en) | 2 | 0 |
  | La femme de Sestos | `98C(SESTOS, WOMAN OF)` 6, 68, 69 (en, fr) | 6 | 1 |

- **Jugement de l'implémenteur** sur les 1 371 listes distinctes (individu et récit) : **217 lignes** ajoutent encore par
  H1 une liste impure, dont **14 `compilee`** (les 5 ci-dessus et 9 lignes d'individu), 197 `partielle`,
  6 `non_prise_en_charge`. Relevé : `revue_2612/h1_impures.tsv`. Ce jugement est celui d'un seul agent.

L'épuration de ces listes relève de D2 (ressources, règles R-C et R-K de `definitions.pl`), hors E-H.

### 4. Des clés du même individu sont perdues : 127 lignes

| famille | exemples | lignes | dont `compilee` |
|---|---|---|---|
| paires « A & B » (formes de l'autre langue) | `COSMAS` / `COME`, `GERVASE` / `GERVAIS`, `CYRICUS` / `CYR` | 88 | 0 |
| `BAPTIST` / `JOHN` (familles 73A et 73C, en) | épithète seule | 34 | 0 |
| `BABEL` / `TOWER` (`71B42` et sa famille, en) | `TOWER` est lu comme un nom propre : perte discutable | 5 | 3 (`71B42`, `71B422`, `71B42211`) |

Relevé ligne à ligne : `revue_2612/pertes_meme_individu.tsv`. L'appariement des langues tiré de la ressource, pour les
paires, est un travail à reprendre.

### 5. Une paire n'est reconnue qu'au « & »

Des couples sans « & » passent pour un seul individu : `98B(DAMON)`, les notations « X'S WIFE » ou « WOMAN OF X », dont
la liste contient le conjoint ou le lieu.

### 6. La forme H3 garde les listes à plusieurs individus

`nom(v(personne), Ks)` reçoit toute la liste de l'ancêtre (H-3).

### 7. L'effet sur les codes rendus n'est pas mesuré

Voir « Mesure prévue ».

### Raison qui ne décrit plus la suffisante

**729 lignes** gardent `personne_heritee_non_liee` alors que leur suffisante ne contient plus aucun nom hérité
(698 `partielle`, 31 `non_prise_en_charge`). C'est conforme à H-3 et prudent : la raison est jugée sur la forme à toutes
les clés.

### Listes de noms impures, au-delà de l'héritage

À la lecture des 1 371 listes distinctes, 149 portent au moins une clé qui n'est pas un nom de l'individu. 1 842 lignes de
l'index les portent dans leur suffisante (héritées ou non), dont 132 `compilee`. Une ligne peut relever de deux
catégories.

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

Le jugement est celui d'un seul agent ; il est à vérifier avant toute correction. Les libellés français de la famille 95B
sont décalés d'une entrée dans la ressource ; le registre des défauts (C14) le connaît, et aucune des lignes concernées
n'est `compilee`. Les noms que le lecteur tire directement des libellés (hors listes d'individu) n'ont pas été examinés ;
`['STS']` seul et `['STS COME']` seul y apparaissent (18 lignes, aucune `compilee`).

## Mesure prévue (v0.2), non faite

Fixée avant toute lecture de codes. Les références de qualification ne s'ouvrent pas pour elle.

- **Lignes :** changées par langue, statuts, listes avant et après, part des 497 lignes ramenées à des variantes (faite,
  ci-dessus).
- **Codes :** sur le banc et des notices neuves hors diagnostic, codes faux évités et codes justes perdus, par case.
- **Exposition, d'abord :** le nombre d'items du banc et de notices dont un code, avant ou après, établi ou candidat,
  porte l'une des 974 lignes ; la puissance qui en résulte est écrite avant de lire les codes.
- **Codes établis et candidats** comptés séparément.
- **Les 127 lignes** de la limite 4 sont des pertes attendues, vérifiées une par une.
- **Code juste perdu :** sur une paire ou un `BAPTIST`, c'est une perte de la limite D-EH-P ou D-EH-A, comptée à part ;
  tout autre code juste perdu que justifie le nom de l'individu est un défaut.

## Mesure des codes (banc, 27/12)

Passe partagée avec la PR 142, sur 348 notices neuves (148 fr, 200 en), plan d'analyse figé avant la passe (§ v0.2 de
la spécification). Une seule notice est exposée aux 974 lignes : un code exploratoire faux retiré, rien d'autre. Aucune
des 127 pertes attendues n'est rencontrée, aucun effet de bord. Puissance nulle : **l'effet utile n'est pas mesuré**.
Les 127 pertes attendues restent une limite connue. Rapport du banc :
`/mnt/project-files/coord_classes_2512/mesure_banc_2712/RESULTAT_MESURE_142_158_2712.md`.
