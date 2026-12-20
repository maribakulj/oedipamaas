# Allocation proposée pour la campagne suivante (ne tire rien)

## en (objectif de demi-largeur : 3 points, lambda 1,21, tous les contrôles : True)

| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |
|---|---|---|---|---|---|---|
| en|commun|S1|11111111|pr0 | 33 | 0,61 % | 15 | 33 | 18 | strate entière |
| en|commun|S1|11111111|pr1 | 455 | 8,41 % | 26 | 430 | 404 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S2|11111111|pr0 | 3803 | 70,26 % | 23 | 1298 | 1275 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S2|11111111|pr1 | 1050 | 19,40 % | 15 | 540 | 525 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|gagne|S1|01111111 | 72 | 1,33 % | 20 | 72 | 52 | strate entière |
| **total en** | 5413 | 100 % | 99 | 2373 | **2274** | |

## fr (objectif de demi-largeur : 3 points, lambda 1,164, tous les contrôles : True)

| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |
|---|---|---|---|---|---|---|
| fr|commun|S1|11111111|pr0lx0 | 299 | 0,42 % | 15 | 87 | 72 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr0lx1 | 31 | 0,04 % | 15 | 18 | 3 | plancher x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr1lx0 | 1654 | 2,34 % | 25 | 276 | 251 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr1lx1 | 104 | 0,15 % | 15 | 40 | 25 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr0lx0 | 51195 | 72,41 % | 20 | 1994 | 1974 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr0lx1 | 1145 | 1,62 % | 15 | 154 | 139 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr1lx0 | 13830 | 19,56 % | 15 | 822 | 807 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr1lx1 | 1734 | 2,45 % | 15 | 207 | 192 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|gagne|S1|00000011 | 17 | 0,02 % | 2 | 17 | 15 | strate entière |
| fr|gagne|S1|01111111 | 161 | 0,23 % | 18 | 54 | 36 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|gagne|S2|00000011 | 362 | 0,51 % | 30 | 75 | 45 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|perdu|S1|11111100 | 24 | 0,03 % | 20 | 24 | 4 | strate entière |
| fr|perdu|S2|11000000 | 12 | 0,02 % | 3 | 12 | 9 | strate entière |
| fr|perdu|S2|11111100 | 129 | 0,18 % | 27 | 38 | 11 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| **total fr** | 70697 | 100 % | 235 | 3818 | **3583** | |

Échantillon total (n_h, couples déjà jugés compris) : en 2373, fr 3818, total 6191. Charge totale (couples à juger = n_h moins les couples déjà jugés, au moins 0 par strate) : en 2274, fr 3583, total 5857. Tous les critères atteints : True.
