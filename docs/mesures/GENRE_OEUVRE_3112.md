# Mesure : les mots de genre (règles G1 à G5), 31/12 au 01/01

Changement : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 14. Spécification v0.2 ; critères C-1 à C-4 ; C-5 (codes) n'est pas mesuré ici.

## Méthode

Première mesure (v0.1, bases entières) : les produits qui dépendent du code, reconstruits sur la même base (Stanza et UDPipe, requêtes avec et sans
registre, définitions), comparés ligne à ligne, par un script Prolog, aux index v0.8.1 archivés, dont les empreintes concordent avec le code du
commit de départ (`74a10cc2`).

Seconde mesure (v0.2, branche fusionnée avec `7c95082e`) : les seules lignes de type `genre` et leurs sœurs, dans les deux langues, par la suite
d'étapes de `compiler_tout.pl` (C8, C9, C14, lots 2 et 3, coordination, FCR) : 1218 lignes (Stanza), 1302 (UDPipe), avec et sans
`--coordination-classes`. Avec l'option, l'« avant » est le code de `74a10cc2` compilé de la même façon.

Le reste ne dépend pas du changement : seule la clause du genre de `compiler/3` (et sa coordination) est modifiée ; une ligne d'un autre type ne
peut en dépendre que par C8 (sœurs), C9 (même notation) ou la seconde passe de la coordination (sœurs), et toutes sont dans l'ensemble (L11s ne
porte que sur des suffisantes d'un événement). Contrôle de la méthode : sur UDPipe sans option, l'ensemble recompilé est identique, ligne à ligne,
aux mêmes lignes de l'index entier de la v0.1.

## Comptes, sans option (contre le code de départ)

| index entier (v0.1) | lignes changées (toutes de type genre) | G1 seule restriction | G2 | `collision_de_soeurs` ajoutée | `compilee` avant, après |
|---|---|---|---|---|---|
| Stanza, avec registre | 388 | 371 | 13 | 178 | 10554, 10552 |
| Stanza, sans registre | 388 | 371 | 13 | 178 | 10631, 10629 |
| UDPipe, avec registre | 383 | 374 | 6 | 173 | 9701, 9699 |
| UDPipe, sans registre | 383 | 374 | 6 | 173 | 9777, 9775 |

Les causes se cumulent sur une même ligne (FCR : mots ajoutés à `complement_non_represente`, ou raison ajoutée). Les index des définitions sont
identiques. Aucune ligne d'un autre type ne change ; aucune ne gagne `compilee` ; aucun atome `genre(W)` d'une suffisante n'échappe à G1. Toutes les
lignes G2 sont en français.

La v0.2 redonne ces nombres de lignes, de G2 et de collisions. Écart avec la v0.1 : **10 lignes Stanza** (`48B3`, `48C13`, `48C23`, `48C32`, `48C42`,
`48C513`, `48C523`, `48C532`, `48C613`, `48C623`, en), dont la suffisante garde aussi `genre('self-portrait')` (G1, trait d'union) ; le mot n'est
plus dans `complement_non_represente` ; aucun statut ne change. Aucune différence sur UDPipe.

La spécification v0.1 donnait 387 requêtes de genre (374 avec un mot hors lexique, 50 sans aucun mot de genre) : relevé à analyse incomplète ; le
compte sur la base d'avant est 398, 385 et 51 (392 lignes sur la base UDPipe).

## Comptes, avec `--coordination-classes` (ensemble des genres et de leurs sœurs, contre le code de départ)

| base | lignes changées (toutes de type genre) | G1 seule restriction | G2 | `collision_de_soeurs` ajoutée | `divergence_des_langues` retirée |
|---|---|---|---|---|---|
| Stanza | 388 | 359 | 25 | 166 | 2 (`25K1` fr, `73C8414` en) |
| UDPipe | 383 | 361 | 19 | 161 | 1 (`25K1` fr) |

Les retraits de `divergence_des_langues` viennent de C9 : l'autre langue passe en G2, il n'y a plus deux suffisantes à comparer ; la ligne reste
`partielle`. Écart avec la v0.1 (lignes de genre seules, `compiler/3`, Stanza) : 4 lignes passent en G2 (`11B22`, `11B23`, `73C74`, `73C75` en ; G5
v0.2) et les 10 lignes « self-portrait » ci-dessus.

## Critères

- **C-1 tenu dans les deux modes** (zéro violation contre le code de départ), Stanza et UDPipe.
- **C-2 tenu.**
- **C-3 non tenu : `25H` (en et fr) passe de `compilee` à `partielle`** (`collision_de_soeurs('25K')`). C'est une perte réelle : le libellé de `25H`
  (« landscapes ») est fidèle, mais `25K`, dont le sujet est perdu, a désormais la même suffisante et C8 marque les deux sœurs. C8 n'est pas du
  lot ; accepté parce que le changement ne fait que retirer. Hors `25H` : la nécessaire est identique, ou `aucune` par G2 ; aucune ligne ne gagne
  `compilee`.
- **C-4** : les autres changements sont ceux de C8, C9 et FCR ci-dessus.
- Les attendus de la spécification sont tenus pour `48C510`, `71O921`, `23L42` (en), `11E3` (fr) et `73E14` (en) ; l'attendu de la v0.1 sur `25H`
  était faux.

## Tests, sur la tête finale

- Suite sans base (job `tests`) : 2330 réussis, 217 sautés, 1 échec (`test_defauts_ressource`), présent sur le commit de départ.
- Chaîne CI sur extraits (job complet) : 88 réussis. Les références de `tests/donnees_flux` ne changent pas depuis la v0.1.
- `test_fcr_spec` (base Stanza) : 911 réussis, 3 échecs, les mêmes qu'en v0.1 (0 sur le code de départ) : `exemple_coupe_reel` (`11E4`, devenu G2)
  et les deux tests de `73D25`, qui ne chargent pas le corpus (le lemme français retombe sur « représentations », hors des listes, d'où G2 ; avec
  le corpus chargé, la ligne reste `partielle`).
- `test_coord_classes_spec` (base Stanza) : 564 réussis, 55 échecs (21 sur le code de départ, 45 en v0.1). Les échecs nouveaux de la v0.1 écrivent
  l'ancienne suffisante de genre ; les 10 de plus en v0.2 portent tous sur `11B22` et `11B23` (en), passées en G2 par G5.
- Les autres fichiers plunit avec base n'ont été joués qu'en v0.1 (7 en échec, identiques avant et après).

L'implémenteur n'a désactivé ni modifié aucun test. Après la fusion de la branche du testeur, dont les attendus suivent la v0.2 (un motif par test) :
`test_genre_oeuvre` réussit entièrement, sans base et sur `base_ref_3112t` ; `test_fcr_spec`, `test_fcr_v08` et `test_coord_classes_spec` réussissent sans base.
