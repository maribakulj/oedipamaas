# Réserve sur l'analyseur des libellés des bases de référence (27/12)

## Le constat

D18 bis (`DECISIONS.md`, appliquée le 25/11) veut que les libellés d'Iconclass soient lus par Stanza 1.10.1 à la compilation.
Les textes restent lus par UDPipe 1 au moteur. Or les bases de référence `base_ref_2312` à `base_ref_2712b` ont lu les libellés
avec UDPipe 1 (`reconstruire_chaine.pl --udpipe`). Seule la recette de `base_ref_2312` le déclare comme un écart (« Stanza
n'est pas installé »), en citant D18, déjà remplacée par D18 bis ; celle de `base_ref_2412` y renvoie ; celles de `base_ref_2412b`
à `base_ref_2712b` ne le disent pas. Aucune décision ne l'a voulu.

La CI ne l'a pas vu. Les tests qui l'auraient montré demandent une base compilée et se sautaient en silence. Tri des échecs :
`/mnt/project-files/chemin_2612/tests_masques_2712/` (privé).

## L'effet, à code identique

Chaque ligne compare les deux analyseurs au même commit ; les commits diffèrent d'une ligne à l'autre.

| | commit | UDPipe | Stanza |
|---|---|---|---|
| `test_compilation_fidelite.pl` | `652be28` (`base_ref_2712b` contre les analyses Stanza du 19/12) | 272 / 314 | 314 / 314 |
| requêtes `compilee` | `0f5ed897` (`base_cmp_udpipe_0f5ed897` contre `base_ref_2712s`) | 9 825 | 10 699 |
| compilées sous un seul analyseur | `0f5ed897` | 1 058 | 1 932 |
| compilées sous les deux, suffisante différente | `0f5ed897` | 788 | 788 |

Les attentes de `test_compilation_fidelite.pl` ont été établies sous Stanza : le test mesure l'écart à D18 bis, pas une justesse
absolue de l'un ou l'autre analyseur.

La remesure de C0 qui suit est faite au commit `960998de`, avec `base_ref_2712s` reconstruite à ce commit et une base UDPipe
construite pour ce seul usage (`base_cmp_udpipe_960998de`).

Sur la configuration C0 du chemin complet (K `p1_022`, 400 textes T-c5), le fil du banc a jugé 755 codes à l'aveugle. Ce sont
des jugements par modèle, pas une qualification. Résultat dans la case « compilée × mot égal » :

- fr : 62,6 % sous Stanza contre 67,9 % sous UDPipe. L'écart, −5,3 points, est tranché : Stanza fait entrer 190 codes, moins
  justes, et en fait sortir 68.
- en : 63,4 % contre 64,8 %. L'écart n'est pas tranché.

Les cellules publiées le 24/12 (61 % fr, 68 % en, étape 0) portaient sur la case sans filtre de schéma et un autre estimateur :
elles ne se comparent pas directement à ces valeurs. Rappel sur la moitié P-comp de R-B (tous codes produits) : fr 37,0 % sous
Stanza contre 34,3 % sous UDPipe ; en 43,8 % des deux côtés (`/mnt/project-files/c0_stanza_jugements_2812/`).

Les obstacles cumulés gardent la même structure : FAMILLE bloque 100 % des codes, et aucun code n'a un seul obstacle ou moins.

## Ce que la réserve couvre

On n'efface aucune mesure et on ne recalcule aucun chiffre publié. Toute mesure faite sur une base `base_ref_2312` à
`base_ref_2712b` porte la réserve suivante :

> Réserve (27/12) : mesure faite sur une base dont les libellés étaient lus par UDPipe 1, alors que D18 bis prévoit Stanza.
> Les comparaisons entre deux bras sur la même base restent valables dans cette configuration ; les chiffres absolus et les
> jugements de fidélité des définitions sont à refaire sur une base Stanza.

| Sorte de mesure | Exemples | Portée de la réserve |
|---|---|---|
| Deux bras sur la même base | PR 129 (pivot), 131 et 133 (deux rangs), 141 (modes), 142 (codes, critère 1), 132, 149, 158, mesures de figuration | Le verdict vaut dans la configuration UDPipe. Son effet sous Stanza n'est pas mesuré. Aucune raison précise connue de le croire inversé. |
| Chiffres absolus | étape 0 (PR 117 : 61/68 %), causes des 160 faux (PR 127), vérification de l'audit externe (48/31 %), obstacles de C0 (`docs/CHEMIN_COMPLET_2612.md` § 2), diagnostic par substitution, pertes de la définition fidèle, étude de clôture, série de cas opposés | À refaire sur base Stanza avant d'être cités comme l'état du moteur. Pour C0, c'est fait (ci-dessus). |
| Fidélité des définitions compilées | PR 142, critères 2 et 2 bis | L'échec reste acquis pour la tête jugée, dans cette configuration. La PR n'est pas activée : rien n'est rejugé. |
| Temps de calcul | PR 141, 149 | Ordres de grandeur inchangés. Sur C0, la base Stanza est un peu plus rapide (676 s contre 774 s sur 300 notices). |

## Ce qui empêche la récidive

- PR 163 : l'analyseur est inscrit dans `libelles_lus.pl` et dans `manifeste-libelles.json`. `--analyses` refuse un autre
  analyseur. `--udpipe` exige `--base-ci`.
- Suite de la PR 163 : une version de Stanza autre que 1.10.1 est refusée, sauf avec le drapeau d'expérience
  `--stanza-hors-d18bis`, inscrit au manifeste.
- PR 159 : les tests plunit sautés sont visibles dans le compte rendu de pytest.
- Reste à faire : exécuter régulièrement les tests qui demandent une base compilée et UDPipe.

## Une question pour la suite

D18 bis a été prise sur la justesse des rôles (12 faux sur 18 avec UDPipe). En français, la case « compilée × mot égal » perd
5,3 points sous Stanza. Les deux constats ne se contredisent pas : des définitions plus fidèles peuvent faire entrer dans la case
des codes que d'autres verrous rendent faux. Les causes de ces 190 entrées ne sont pas analysées. D18 bis reste en vigueur.
