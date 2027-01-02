# Mesure : le degré d'un adjectif ou d'un adverbe (FCR v0.9, DEG), 01/01

Changement : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 13.1. Spécification : `SPEC_COMPLEMENT_NON_REPRESENTE.md`, v0.9.

## Méthode

Trois bases construites l'une après l'autre sur des copies de `base_ref_3112t` (Stanza 1.10.1 ; `libelles_lus.pl` identique à l'octet dans les
trois, le contrôle n'exigeant de refaire que `definitions_index.pl` et `requetes_index.pl`) : `main` (`f655d5ac`), PR 185 (`0902a8f1`), DEG
(`b4209b39`). Index comparés ligne à ligne par un script Prolog. Variante avec registre seulement ; pas de base UDPipe.

154 occurrences de la partie 1 ou d'un gabarit sont concernées (`ADJ` ou `ADV`, `Degree=Cmp` ou `Sup`, forme différente du lemme), toutes en
anglais.

## PR 185 contre DEG

| index | lignes changées | `compilee` → `partielle` | `partielle` qui reçoit la raison | mots ajoutés à la raison |
|---|---|---|---|---|
| requêtes | 47 | 8 | 25 | 14 |
| définitions | 14 | 13 | 1 | 0 |

- I1 : aucun écart. Seuls le statut (`compilee` → `partielle`) et la raison `complement_non_represente` changent ; ni suffisante, ni nécessaire, ni
  type, ni famille, ni autre raison. Aucune ligne ne gagne `compilee`. Toutes les lignes changées portent une occurrence de degré.
- Requêtes devenues `partielle` (toutes en anglais) : `11G19`, `25F7`, `25G14`, `25G5`, `31A2243`, `31A2253`, `41D23` (`lower`), `73A237` (`later`).
- Définitions devenues `partielle` (en anglais) : les mêmes, plus `26A3` (`lower`), `42D2141` (`best`), `71A84`, `71D26`, `73A238` (`later`).
- Attendus de la spécification tenus : `73A237`, `31A2243`, `31A2253`, `25F7` en `partielle` avec le comparatif nommé ;
  `98C(AGRIPPINA THE YOUNGER)`, `11H(JAMES THE LESS)`, `49B3` inchangés.

### Les 20 lignes `compilee` du constat

20 lignes `compilee` de `requetes_index.pl` (`base_ref_3112t`) portent un trait `Degree=Cmp|Sup` : 8 changent ; 10 ont une forme égale au lemme
(`most` : 6 lignes `individu`, `more`, `further` deux fois, `Less`) ; 2 sont hors champ (`98C(AGRIPPINA THE YOUNGER)`, récit ;
`71Y2(Eccles. 6:3)`, gabarit, `better`).

### Ce qui reste `compilee`

72 définitions `compilee` de `definitions_index.pl` portent encore une occurrence de degré : 10 hors champ (`individu`, `recit`), 62 **non
examinées** par D5 parce que la requête de `compiler/3` n'est pas `compilee` (34 `non_prise_en_charge`, 28 `partielle`). C'est la limite D5 du
§ 13.2, ici visible : `projection.pl` lit ces définitions (par exemple `92D` « lesser », `25FF91` « larger »).

### Un cas à noter

`98C(AGRIPPINA THE YOUNGER)61` (en, `scene`, déjà `partielle`) : « Younger » s'ajoute à la raison. Le seul atome qui porte cette forme est le nom
hérité `nom(v(personne), …)`, qui ne vient d'aucune occurrence (v0.4) ; l'atome local est `nom(v(e_1_1), ['AGRIPPINA'])`. Aucun statut ne change.

## `main` contre PR 185 (pour mémoire)

388 lignes de requêtes changent, toutes sans occurrence de degré (mots de genre, `docs/mesures/GENRE_OEUVRE_3112.md`) : 2 `compilee` → `partielle`
(`25H` en et fr), 13 `partielle` → `non_prise_en_charge` (en français). Les définitions sont identiques.

## Tests

Les 55 fichiers sautés en CI et `test_genre_oeuvre.pl`, sur `main` et sur `b4209b39`, avec les données de `docs/TESTS_BASE_INTEGRALE.md` ; les
fichiers qui diffèrent ont aussi été joués sur la PR 185. SWI-Prolog 11.0.3 (11.0.0 en CI).

- **`73A237`** (`test_heritage_noms.pl`, invariant « aucune ligne ne gagne `compilee` ») : échoue sur `main` et sur la PR 185, passe sur DEG.
- **Aucun échec nouveau.** Deux échecs restent, présents aussi sur `main` :
  - `test_lot3_detecteurs_impl.pl`, groupe `index_avant` (2 tests) : il compare l'index courant à l'index d'avant le lot 3 et attend 10 725 lignes
    `compilee` ; il en trouve 10 554 (`main`), 10 552 (PR 185, `25H`), 10 544 (DEG, les 8 lignes ci-dessus).
  - `test_defauts_ressource.pl` : avec le registre local du conteneur (1.0.1, périmé), `c14_lecteur_reel` échoue (139 entrées au lieu de 157). Avec le
    registre 1.1.0 restauré de `donnees/banc-graphes`, ce groupe passe et `c14_base_registre` échoue (41 passages au lieu de 40 : `94S21` fr).
    Les deux, à l'identique sur `main` et sur DEG.
- `test_genre_oeuvre.pl` n'existe pas sur `main` ; son groupe `genre_index`, rejoué avec les index (`main` avant ; PR 185, puis DEG, après), passe.
- Sur base, hors de la liste : `test_fcr_spec.pl`, `test_fcr_v08.pl`, `test_ordre_coordination_fcr.pl` passent sur `main` et sur DEG. Sans base, un
  test de `test_fcr_spec.pl` échoue (`exemple_coupe_reel`, lexique des noms joints absent), sur la PR 185 comme sur DEG.
- Chaîne de la CI sur extraits (base construite sur DEG) : 88 réussis. `requetes_index.pl` de la base de la CI est identique à l'octet à celui des
  références (`0712d15c…`) : les références du flux ne sont pas refaites.

## Fichiers

Archive : `/mnt/project-files/revues_0101/pr185_degre/` (index des trois bases, comparaisons, listes des statuts changés, journaux).

## Après la fusion de `main` (`8128dc04`, PR 132)

Les mesures ci-dessus sont celles de la branche avant la fusion et restent telles quelles. Aucune nouvelle base entière n'a été construite.

- **Références du flux** : refaites en seizième étape, mots de genre et degré ensemble (`tests/donnees_flux/LISEZMOI.md`). L'index de la base de la
  CI passe de `9c9309d0…` à `45ac0701…` : dix lignes, toutes de genre ; le degré n'y change rien. La phrase plus haut (« les références du flux ne
  sont pas refaites ») vaut pour le degré seul, contre la PR 185.
- **Disjonction avec la PR 132** : nos lignes changées (`main` → DEG : 435 lignes de requêtes, 14 définitions) n'ont aucune ligne ni aucune notation
  commune avec celles de la PR 132 (393 lignes de requêtes, 329 définitions). Celles-ci sont reconstituées en comparant l'index `main` `f655d5ac` de
  notre archive à celui de `campagne_b_rp/base_finale_0101/base/` (la remise `remise_0101b/statuts/` n'en donne que des exemples) : on retrouve ses
  393 lignes et ses deux changements de statut. Aucune recompilation n'était donc demandée. La composition des deux
  changements a été vérifiée ensuite, à l'intégration, sur la base entière du code fusionné : mêmes 435 lignes de requêtes et 14 définitions, mêmes valeurs.
- **Tests sur le code fusionné** (`25dbaf78`) :
  - chaîne de la CI sur extraits : 89 réussis, 0 échec ;
  - sans base : `test_fcr_degre` 14 (+53 sous-tests), `test_genre_oeuvre` 16 (+103), `test_fcr_spec` 43 (+55), `test_fcr_v08` 51 (+140),
    `test_coord_classes_spec` 5 ; tous passent, les groupes sur base et sur index sont sautés et annoncés ;
  - `test_fcr_degre` sur base : 21 (+61), aucun saut, sur la base de la PR 132 (`base_finale_0101/base/`) avec les index d'avant et d'après DEG de
    notre archive (antérieurs à la fusion). `base_ref_3112t` ne convient plus : antérieure aux noms relationnels, le code fusionné la refuse.
  - suite `pytest` sans base, une fois (toutes les variables `OEDIPAMAAS_*` effacées, `OEDIPAMAAS_K_SAUTER=1`) : 2347 réussis, 217 sautés,
    **1 échec**, `test_defauts_ressource` (`c14_lecteur_reel`) : le registre local du conteneur est en 1.0.1 (139 entrées au lieu de 157). Avec le
    registre 1.1.0 de `origin/donnees/banc-graphes`, ce groupe passe ; le fichier a alors aussi joué `c14_base_registre` (une base était posée dans
    l'environnement, `/home/user/donnees/base`), qui échoue comme déjà relevé sur `main` (41 au lieu de 40 : `94S21` fr).
- **`73A237`** : son annonce comme échec attendu est retirée de `docs/TESTS_BASE_INTEGRALE.md` et de `docs/INTEGRATION.md`. La ligne n'est pas de
  celles que la PR 132 change.
