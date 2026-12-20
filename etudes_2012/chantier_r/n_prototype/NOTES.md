# Prototype narratif N : notes d'annotation

Annotateur sémantique (Sonnet), 20/12/2026. Schéma suivi : `SCHEMA.md`. Sorties : `faits.tsv`, `DIVERGENCES.tsv`, ce fichier.
Entrées lues : `EPISODES.tsv`, `SOURCES.tsv` (liste des versions) et les fichiers de `SOURCES/` des vingt épisodes. Aucun autre fichier.
Aucune connaissance extérieure au passage (tradition, Iconclass, autres textes) : un fait n'est écrit que si les mots cités le portent.

## Volume

Total : 4541 faits, 43 divergences listées. Les épisodes bibliques sont deux versions (lsg, kjv) ; les épisodes d'Ovide trois (lat, fr, en).

| épisode | rang | faits par version |
|---|---|---|
| 73D6 | 1 | lsg 113, kjv 113 |
| 73B57 | 2 | lsg 47, kjv 47 |
| 73A5 | 3 | lsg 50, kjv 50 |
| 73B25 | 4 | lsg 55, kjv 55 |
| 73D4 | 5 | lsg 53, kjv 53 |
| 73D71 | 6 | lsg 57, kjv 56 |
| 73D31 | 7 | lsg 73, kjv 73 |
| 73D2 | 8 | lsg 82, kjv 85 |
| 73D36 | 9 | lsg 63, kjv 62 |
| 71A4 | 10 | lsg 43, kjv 43 |
| 73C13 | 11 | lsg 57, kjv 57 |
| 73E1 | 12 | lsg 89, kjv 89 |
| 94N32 | 13 | lat 141, fr 142, en 142 |
| 92C421 | 14 | lat 78, fr 78, en 78 |
| 97CC6 | 15 | lat 91, fr 90, en 102 |
| 97C1 | 16 | lat 90, fr 90, en 90 |
| 92B423 | 17 | lat 63, fr 62, en 62 |
| 96A1821 | 18 | lat 77, fr 77, en 77 |
| 92C35211 | 19 | lat 77, fr 76, en 76 |
| 94P21 | 20 | lat 353, fr 352, en 412 |

## Écart au volume indicatif (10 à 30 faits)

Le brief dit que 10 à 30 faits par épisode et version « suffisent ». J'ai pris cela comme un minimum suffisant, non comme un plafond, et j'ai dépassé largement :
de 43 à 141 faits par version pour la plupart des épisodes, 350 à 410 pour 94P21. Raisons :
- les passages bibliques sont des harmonies de quatre évangiles (ou d'extraits de plusieurs livres) : un même épisode porte plusieurs récits parallèles à couvrir ;
- un événement donne en général quatre faits (evenement, role(s), accomplissement, éventuellement lieu/temps/ordre), pas un ;
- les passages d'Ovide enchaînent beaucoup d'actions brèves.

La granularité n'est pas homogène. L'épisode 94P21 (rang 20, écrit en dernier) est annoté plus finement que les autres : il comporte 81 événements d'Ovide et 11 de récit anglais seul, avec des rôles par version.
Quiconque compare les volumes entre épisodes doit tenir compte de cet écart ; il ne reflète pas la richesse du texte seul.
Si le prototype doit rester proche de 10-30 faits par épisode, il faut un tri a posteriori (par exemple ne garder que les événements portant un accomplissement et un agent) : décision à prendre.

## Méthode et vérifications

Chaque ligne est produite par un script (scratchpad de l'annotateur) à partir de lignes `version | terme | citation(s)` écrites à la main :
le script retrouve chaque citation dans le fichier source de sa version (insensible aux blancs et aux variantes d'apostrophe et de guillemet),
écrit la citation exacte de la source, calcule la référence, numérote les ids et refuse la ligne si une citation manque, dépasse 25 mots,
ou si un événement employé n'est pas déclaré par un `evenement` de la même version.
Contrôles passés sur `faits.tsv` : 8 colonnes partout ; ids uniques ; statut unique `connaissance_non_attestee` ;
chaque terme est lu par `swipl` (`read_term`) comme un terme unique et sans variable (le contrôle a été vérifié sur un terme fautif) ;
chaque citation figure telle quelle (au blancs près) dans le fichier source de sa version ; aucune citation de plus de 25 mots ;
le foncteur du terme est la sorte de la ligne ; chaque événement employé dans un rôle, un ordre, un lieu, un temps ou un accomplissement est déclaré dans la même version.
Aucun événement sans `accomplissement`.

## Références

- Bible : livre abrégé (Mt, Mc, Lc, Jn, Gn) et chapitre:verset, calculés d'après la ligne source. Les passages étant des harmonies, le même verset peut se répéter : la référence est celle de la première occurrence de la citation dans le fichier.
- Latin : `Mét. <livre>, <vers>` d'après la numérotation Perseus du fichier.
- Français (Nisard 1850) : `phrase <paragraphe>.<phrase>`, selon les repères du fichier source (pas de numéro de vers).
- Anglais (More 1922) : texte non numéroté ; la référence est `ligne N du passage` (rang de la ligne dans le fichier, hors en-têtes).
Les trois versions d'Ovide ne sont pas alignées vers à vers : les références ne se comparent pas d'une version à l'autre.

## Conventions retenues

- `lieu(Ev, L)` sur un événement de déplacement désigne la destination, sauf mention contraire ; sur un autre événement, le lieu où il a lieu.
- Un jet ou un coup manqué est `tente` ; un acte nié ou seulement conditionnel (« il l'aurait prise pour un marbre ») est `non_accompli` ; un événement dit au futur ou en promesse est `annonce`.
- Une mort seulement impliquée, non dite, est `indetermine` (la mort du monstre en 94P21, celle d'Actéon en latin, celle d'Ancée en latin et en anglais).
- Les récits rapportés (« dit-on », « putatur », « 'Tis said », « Fame declares ») sont codés `accompli` comme faits du monde du récit (Q-R14) ; le marqueur de ouï-dire n'est pas écrit en plus.
- Les événements sont locaux à un épisode (e1, e2…), et l'identifiant d'un événement peut désigner des événements voisins d'une version à l'autre quand les lignes propres à une version le disent ; la correspondance se lit dans `DIVERGENCES.tsv`.
- Les identités par anaphore ou par contexte du passage sont écrites mais non justifiées par un mot unique : « ils » de 73D4 (codé `captors`, les ravisseurs, sans les identifier à des soldats), `hospes` ou `Abantiades` ou `Inachides` pour Persée, le père et la mère d'Andromède pour Céphée et Cassiope (nommés plus loin dans le passage), la chasseresse « tégéenne » ou la vierge « de Nonacris » de la version latine.
  Dans ces cas la version latine garde un participant non nommé (`'tegean huntress'`, `'nonacrian maiden'`, `'son of juno'`) distinct du nom donné par le français et l'anglais.
- Les identifications de dieux par épithète (Minerve = « bellica virgo ») s'appuient sur la ligne suivante du même passage (sacrifice à Minerve), jamais sur la tradition.
- Les mobiles et les comparaisons (les similes d'Ovide, « comme le navire » ; la crainte d'Andromède d'être jugée coupable) ne sont pas codés : le vocabulaire n'a pas de relation de cause ou de comparaison.

## Passages tronqués ou mal bornés

- 97CC6 (rang 15) : le latin s'arrête à 1.667, au milieu d'une phrase ; l'anglais va plus loin (ordre donné à Mercure, Argus), faits propres à l'anglais.
- 97C1 (rang 16) : le latin s'arrête en milieu de phrase (3.252).
- 94N32 (rang 13) : le latin commence à 8.270 par « Huius », antécédent hors passage (le sujet n'est pas nommé dans le latin).
- 92C421 (rang 14) : le latin comporte deux plages, 10.519-559 et 10.708-739 ; seuls les faits des deux plages sont écrits.
- 92C35211 (rang 19) : l'anglais déborde largement le latin et le français ; il ajoute l'épisode d'Arcas et la mise aux étoiles (faits propres à l'anglais).
- 94P21 (rang 20) : l'anglais continue après les noces avec le banquet et le récit de Persée (Méduse, Pégase, serpents) ; ces faits (e90 à e100) ne sont écrits que pour l'anglais. Le latin et le français finissent aux préparatifs du banquet.

## Réserves et doutes

- Trois versions d'un même épisode n'ont pas les mêmes événements ; les ids d'événement (e1…) sont réutilisés d'une version à l'autre quand l'événement correspond, sinon ils sont propres à une version. Un lecteur qui joint par id doit contrôler le type d'événement.
- L'agent de l'attache des ailes dans le latin (« Pennis ligat ille resumptis », 94P21) est le pronom `ille`, dont l'antécédent grammatical le plus proche est Lucifer ; je l'ai codé Persée d'après la suite (« vidit Abantiades »). Hypothèse de lecture notée ici.
- Nombre de coups : « ter quater » (latin, 94P21), « plonge et replonge » (français) et « times more than three » (anglais) sont tous rendus par `stab_repeatedly`, sans nombre ; l'écart entre versions n'est donc pas écrit.
- Les fichiers sources portent une licence douteuse pour certaines versions (en-têtes Perseus) : voir les en-têtes des fichiers ; non traité ici.
- Les faits ont tous le statut `connaissance_non_attestee` : aucun relecteur humain.
