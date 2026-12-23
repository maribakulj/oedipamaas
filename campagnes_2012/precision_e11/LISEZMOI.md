# Tirage de précision à +/- 5 points : E11, commande publique, P-comp (sans réemploi)

Conservation privée (textes). Outil de mesure indépendant du moteur ; aucun couple jugé, aucun jugement du 19/12 réutilisé ni recopié. Rien de P-réel.

## Commande

    python3 -I -B scripts/tirer_precision_e11.py

Graine principale 20261223. Graine des identifiants : `20261223:ids`. Graines des ordres des feuilles : `20261223:ordre:A:en`, `20261223:ordre:A:fr`, `20261223:ordre:B:en`, `20261223:ordre:B:fr`.
La commande exacte et les empreintes sont dans `MANIFESTE.json` ; contrôle : `sha256sum -c SHA256SUMS` ; tests (chemin `tests` seul, pour ne pas collecter
ceux de l'archive) : `PYTHONDONTWRITEBYTECODE=1 python3 -m pytest -q -p no:cacheprovider tests`.

## Ancien tirage (remplacé)

`tirage_v1_avec_reemploi/` : le premier tirage, qui réutilisait les jugements du 19/12, déplacé intact (son `SHA256SUMS` se vérifie depuis ce dossier). Il n'est pas
à annoter. Ses fichiers privés disent quels couples avaient été jugés le 19/12 : ne pas les remettre aux annotateurs. Les chemins de son MANIFESTE sont ceux
d'avant le déplacement ; ne pas relancer son script sur place (il récrirait l'archive).

## Fichiers

- `feuilles/{A,B}/{fr,en}.{json,md}` : seuls fichiers à remettre aux annotateurs, au format des feuilles du 19/12 (question, table des réponses,
  accompagnement, format de réponse, ancêtres et libellés). A et B : mêmes éléments, mêmes identifiants, ordres différents. `controle_format.json` :
  comparaison automatique des clés et des textes fixes avec les feuilles du 19/12.
- `cle_privee.json` (PRIVÉ) : identifiant opaque, couple, strate, probabilité d'inclusion. `tirage.json` (PRIVÉ) : strates, couples tirés, probabilités,
  critères sur les tailles réalisées. Aucun des deux ne dit quels couples avaient été jugés le 19/12.
- `population_e11.jsonl` (PRIVÉ, porte statut et strate), `effectifs.json`, `allocation.json`/`.md` (sortie de `allouer_echantillon.py`, non modifié),
  `notations_tirees.txt` et `parents.tsv` (ancêtres, `03_arbre_parents.pl` du 19/12), `exclusions.json` (tout ce qui est écarté, avec la raison).

## Effectifs

`n_h alloc.` est l'échantillon total de `allocation.md` ; `n_h` est la taille réalisée (seule différence : `nouveau_E11`, recensée). Tous les couples
tirés sont à juger : la charge est n_h. La colonne « dont jugés au 19/12 » est un nombre donné à titre d'information. Dans `allocation.md`, la colonne
« déjà jugés » vaut 0 parce que l'allocation est lancée sans réemploi (les n_h n'en dépendent pas) et sa « charge » ignore le recensement.

| strate | N_h (19/12) | N_h (E11) | n_h alloc. | n_h (à juger) | dont jugés au 19/12 |
|---|---|---|---|---|---|
| en\|commun\|S1\|11111111\|pr0 | 33 | 33 | 28 | 28 | 12 |
| en\|commun\|S1\|11111111\|pr1 | 455 | 455 | 188 | 188 | 11 |
| en\|commun\|S2\|11111111\|pr0 | 3803 | 3803 | 567 | 567 | 5 |
| en\|commun\|S2\|11111111\|pr1 | 1050 | 1050 | 236 | 236 | 3 |
| en\|gagne\|S1\|01111111 | 72 | 67 | 49 | 49 | 14 |
| en\|nouveau_E11 | 0 | 0 (vide) | | 0 | 0 |
| fr\|commun\|S1\|11111111\|pr0lx0 | 299 | 298 | 26 | 26 | 3 |
| fr\|commun\|S1\|11111111\|pr0lx1 | 31 | 31 | 18 | 18 | 9 |
| fr\|commun\|S1\|11111111\|pr1lx0 | 1654 | 1644 | 94 | 94 | 3 |
| fr\|commun\|S1\|11111111\|pr1lx1 | 104 | 104 | 18 | 18 | 6 |
| fr\|commun\|S2\|11111111\|pr0lx0 | 51195 | 51002 | 702 | 702 | 0 |
| fr\|commun\|S2\|11111111\|pr0lx1 | 1145 | 1133 | 55 | 55 | 0 |
| fr\|commun\|S2\|11111111\|pr1lx0 | 13830 | 13795 | 288 | 288 | 0 |
| fr\|commun\|S2\|11111111\|pr1lx1 | 1734 | 1731 | 74 | 74 | 0 |
| fr\|gagne\|S1\|00000011 | 17 | 17 | 17 | 17 | 2 |
| fr\|gagne\|S1\|01111111 | 161 | 144 | 35 | 35 | 5 |
| fr\|gagne\|S2\|00000011 | 362 | 359 | 35 | 35 | 3 |
| fr\|nouveau_E11 | 0 | 29 | 18 | 29 | 0 |
| fr\|perdu\|S1\|11111100 | 24 | 24 | 24 | 24 | 20 |
| fr\|perdu\|S2\|11000000 | 12 | 0 (vide) | | 0 | 0 |
| fr\|perdu\|S2\|11111100 | 129 | 127 | 35 | 35 | 8 |
| **total en** | 5413 | 5408 | 1068 | **1068** | 45 |
| **total fr** | 70697 | 70438 | 1439 | **1450** | 59 |

Charge (couples à juger) : en 1068, fr 1450, total 2518 ; dont jugés au 19/12 : en 45, fr 59, total 104 (couples de l'échantillon du 19/12, réemplois du 14/12 compris).

## Erratum au protocole (§ 12)

Les « 1 256 fr et 883 en » du § 12 de PROTOCOLE_C5_SUIVANTE_RAPPEL.md correspondent à l'étape 1 (analytique) seule de l'allocation
(`mesure_v2/RESULTATS_V2.md`, « Sensibilité à l'objectif »). La procédure complète (étape 2, mise à l'échelle par simulation) donne environ 1 433 fr et
1 070 en sur les effectifs du 19/12 (même document, « Charge nette selon l'objectif »). Sur E11 : étape 1 fr 1259, en 881 ; procédure complète fr 1439, en 1068.
Le protocole n'est pas modifié ici (correction au dépôt par l'orchestration).

## Écarts au format du 19/12

Libellé Iconclass absent (décision de l'orchestration, option (b)) : libellé absent d'Iconclass dans la langue d'un champ : le champ porte la mention de cette langue (« (pas de libellé français dans Iconclass) » ; « (no English label in Iconclass) ») ; clés et types inchangés, aucune autre langue recopiée, aucun couple écarté.
Éléments portant la mention : en 0, fr 1 (compte par feuille, identique en A et B ; détail des champs dans `controle_format.json` et `MANIFESTE.json`).
Hors ces mentions, les feuilles suivent le format du 19/12 (clés et textes fixes vérifiés).

## Exclusions

Textes retenus : 395 sur 400. Écartés : fr-126-negatif (effet_delai), fr-200-indetermine (interrompu_deux_fois), fr-42-indetermine (interrompu_deux_fois), fr-70-indetermine (interrompu_deux_fois), fr-84-indetermine (effet_delai).
Couples `non_certifie` écartés des textes retenus : en 11, fr 603. Couples jugés le 19/12 hors de la population E11 : 7.

## Critères sur les tailles réalisées

| langue | (a) | (b) | (c) | couverture KG minimale | demi-largeur garantie maximale (espérance simulée) |
|---|---|---|---|---|---|
| en | True | True | True | 0.9605 | 0.0499 |
| fr | True | True | True | 0.9535 | 0.0497 |

## Probabilités d'inclusion et limites

- Dans chaque strate : tirage aléatoire simple sans remise de n_h couples parmi les N_h ; probabilité d'inclusion n_h/N_h, sans condition.
- Écart avec le § 5 du protocole (« les couples déjà jugés le 19/12 comptent dans l'échantillon de leur strate ») : décision de l'orchestration, les
  jugements du 19/12 ne sont pas réutilisés. Le § 5 est à corriger au dépôt.
- Un annotateur qui a jugé au 19/12 peut reconnaître un couple : à prendre en compte pour le choix des annotateurs.
- L'allocation (inchangée) garde parmi ses hypothèses de taux les taux observés au 19/12 par strate (agrégats) : cela peut peser sur les tailles, non sur le
  choix des couples dans une strate.
- Strates et attributs (S1/S2, filtres) : ceux du 19/12, non ceux de E11.
- L'objectif de 5 points vaut pour la langue entière ; `nouveau_E11` est recensée, son taux supposé n'a pas d'effet.
