# Mesure : deux noms dits identiques ne sont pas dits distincts (DIS), 01/01

Changement : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 15. Spécification : `SPEC_DISTINCTION.md`, v0.1.

## Méthode

Index entiers, avant (`1bdf27a4`) et après, reconstruits par `outils/base/reconstruire_chaine.pl` :

- **Stanza** : deux copies de `campagne_b_rp/base_finale_0101/base/` (libellés repris), `definitions_index.pl` et `requetes_index.pl` refaits ;
- **UDPipe** : copie de `base_ref_2712b/base/`, chaîne entière refaite (`--tout --udpipe --base-ci`) avec le code d'avant, puis les deux index avec la
  règle. Ce n'est pas une base de référence.

Les 81 394 lignes sont comparées (aucune recompilation partielle). Le contrôle de D-2 recalcule la fermeture des `meme` sans code du moteur : la
suffisante d'après doit être celle d'avant privée, dans chaque conjonction, des seuls `distincts` entre membres d'une même classe.

## Critères D-1 et D-2

| | Stanza avant | Stanza après | UDPipe avant | UDPipe après |
|---|---|---|---|---|
| suffisantes | 66 202 | 66 202 | 65 896 | 65 896 |
| avec une branche qui exige `meme` et `distincts` (fermeture comprise) | 371 | **0** | 325 | **0** |
| dont entièrement insatisfiables | 364 | **0** | 321 | **0** |
| sonde `contra.pl` (paire directe) : entièrement insatisfiables | 342 | **0** | 297 | **0** |
| dont `compilee` | 11 | **0** | 3 | **0** |

- **D-1 tenu.** La fermeture trouve 22 lignes (Stanza) et 24 (UDPipe) de plus que la sonde : la paire y passe par une chaîne de `meme`.
- **D-2 tenu.** Lignes changées : 371 (Stanza) et 325 (UDPipe), exactement les lignes contradictoires d'avant ; 119 clés communes. Seuls des
  `distincts` entre membres d'une même classe sont retirés. Statut, nécessaire, raisons et type identiques ; **aucun statut ne monte**. Le champ
  dérivé `famille` (la liste des foncteurs) change sur 179 et 196 lignes, celles dont le dernier `distincts` tombe. `definitions_index.pl` est
  identique à l'octet.
- Statuts des lignes changées : 11 `compilee`, 352 `partielle`, 8 `non_prise_en_charge` (Stanza) ; 3, 317 et 5 (UDPipe).
- La spécification donnait 7 `compilee` insatisfiables sous UDPipe ; il en reste 3 sur le code d'avant (qui contient le genre et DEG).

## Consommateurs de `distincts`

`requetes.pl` (forme), `satisfaction.pl`, `satisfaction_reference.pl`, `verificateur.pl`, `inclusion.pl`, `signature_famille.pl`,
`sortie_noyau.pl` : ils lisent la contrainte ; aucun ne change. Les `distincts/3` de K portent sur des individus et ne sont pas en cause. La
nécessaire ne porte jamais de `distincts`.

## Où la règle s'applique

`distinctions/2`, sur les conditions d'une lecture, qui portent alors tous ses `meme`. L'héritage des noms ajoute un `nom` ou en élargit la liste,
sans `meme` ; le renommage des variables d'un terme renomme ensemble `meme` et `distincts`. Avec l'option `--coordination-classes` (désactivée, aucun
des index ci-dessus ne l'emploie), la distribution d'un dépendant réunit les atomes de deux lectures : la règle y est appliquée à nouveau
(`sans_distinctions_dites/2`, trois points de réunion). Ce chemin n'a pas de mesure sur index entier.

## Identités réunies (pour D-3, non jugées)

La liste des lignes changées donne les noms réunis : `/mnt/project-files/distinction_0101/lignes_changees.tsv` (Stanza) et
`lignes_changees_udpipe.tsv`. Le risque annoncé y est visible : des énumérations lues comme des appositions (`MARY MAGDALENE = MARTHA`, 29 lignes
sous Stanza), dans des lignes `partielle` ; et une `compilee` réunit `SOLOMON = SONG` (`71X2` en). L'échantillon de D-3 n'est pas tiré ici.
