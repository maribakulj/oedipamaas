# Mesure : les mots de genre (règles G1 à G5), 31/12 au 01/01

Changement : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 14. Critères C-1 à C-4 de la spécification ; C-5 (codes) n'est pas mesuré ici.

## Méthode

Avant : index v0.8.1 archivés, dont les empreintes concordent avec le code du commit de départ (`74a10cc2`). Après : les produits qui dépendent du
code, reconstruits sur la même base (Stanza et UDPipe, requêtes avec et sans registre, définitions). Comparaison ligne à ligne par un script Prolog.
Avec `--coordination-classes` : les seules lignes de type `genre` (494, base Stanza), compilées avant et après.

## Comptes

| index | lignes changées (toutes de type genre) | G1 seule restriction | G2 | `collision_de_soeurs` ajoutée | `compilee` avant, après |
|---|---|---|---|---|---|
| Stanza, avec registre | 388 | 371 | 13 | 178 | 10554, 10552 |
| Stanza, sans registre | 388 | 371 | 13 | 178 | 10631, 10629 |
| UDPipe, avec registre | 383 | 374 | 6 | 173 | 9701, 9699 |
| UDPipe, sans registre | 383 | 374 | 6 | 173 | 9777, 9775 |

Les causes se cumulent sur une même ligne (FCR : mots ajoutés à `complement_non_represente`, ou raison ajoutée). Les index des définitions sont
identiques. Aucune ligne d'un autre type ne change ; aucune ne gagne `compilee` ; aucun atome `genre(W)` d'une suffisante n'échappe à G1. Toutes les
lignes G2 sont en français.

La spécification donne 387 requêtes de genre (374 avec un mot hors lexique, 50 sans aucun mot de genre) ; le même compte sur la base d'avant donne
398, 385 et 51 (392 lignes sur la base UDPipe). Écart non expliqué avec certitude.

## Écarts aux critères

- **C-3 non tenu : `25H` (en et fr) passe de `compilee` à `partielle`** (`collision_de_soeurs('25K')`), dans les quatre index. La suffisante de `25K`
  (« landscapes in non-temperate zone ») devient `genre(landscape)`, celle de `25H` ; C8 marque les deux sœurs quel que soit leur statut. C8 n'a pas
  été modifié (hors périmètre). À trancher : l'accepter, ou changer C8 pour ce cas.
- **C-1 non tenu avec l'option, sur 4 lignes** (`11B22`, `11B23`, `73C74`, `73C75`, en anglais) : le mot de genre est distribué depuis le contexte à
  chaque terme, la conjonction ne garde que lui et n'implique plus l'ancienne. G5 est appliquée à la lettre. Variante essayée, non retenue (une
  alternative n'est dicible que si tous ses mots sont de genre) : ces 4 lignes passent en G2 (25 G2 au lieu de 21), aucune violation, aucune autre
  différence.
- Les attendus de la spécification sont tenus pour `48C510`, `71O921`, `23L42` (en), `11E3` (fr) et `73E14` (en) ; pas pour `25H`.
- C-2 tenu.

## Tests

- Suite sans base (job `tests`) : 2326 réussis, 217 sautés, 3 échecs identiques sur le commit de départ.
- Flux CI : les références de `tests/donnees_flux` ont été refaites (douzième étape, seule `versions.base` change) ; 45 tests réussis.
- plunit avec base Stanza (39 fichiers) : 7 fichiers en échec avant comme après ; **`test_fcr_spec` échoue après seulement, sur 3 tests** :
  `exemple_coupe_reel` (`11E4`, devenu G2) et les deux tests de `73D25`. Pour `73D25`, ces tests ne chargent pas le corpus : le lemme français
  retombe alors sur la forme plurielle (« représentations »), qui n'est pas dans les listes, d'où G2 ; avec le corpus chargé, la ligne reste
  `partielle` avec `genre(représentation)`. Aucun pluriel de ce genre dans les index Stanza et UDPipe.
- `test_coord_classes_spec` : 24 échecs de plus qu'avant (21 avant, 45 après), dont les attendus écrivent l'ancienne suffisante de genre.

Aucun test n'a été désactivé ni modifié.
