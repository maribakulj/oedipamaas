# Allocation proposée pour la campagne suivante (ne tire rien)

## en (objectif de demi-largeur : 5 points, lambda 1,21, tous les contrôles : True)

| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |
|---|---|---|---|---|---|---|
| en|commun|S1|11111111|pr0 | 33 | 0,61 % | 0 | 28 | 28 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S1|11111111|pr1 | 455 | 8,41 % | 0 | 188 | 188 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S2|11111111|pr0 | 3803 | 70,32 % | 0 | 567 | 567 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S2|11111111|pr1 | 1050 | 19,42 % | 0 | 236 | 236 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|gagne|S1|01111111 | 67 | 1,24 % | 0 | 49 | 49 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| **total en** | 5408 | 100 % | 0 | 1068 | **1068** | |

## fr (objectif de demi-largeur : 5 points, lambda 1,1412, tous les contrôles : True)

| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |
|---|---|---|---|---|---|---|
| fr|commun|S1|11111111|pr0lx0 | 298 | 0,42 % | 0 | 26 | 26 | (c) glouton x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr0lx1 | 31 | 0,04 % | 0 | 18 | 18 | plancher x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr1lx0 | 1644 | 2,33 % | 0 | 94 | 94 | (c) glouton x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr1lx1 | 104 | 0,15 % | 0 | 18 | 18 | plancher x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr0lx0 | 51002 | 72,41 % | 0 | 702 | 702 | (c) glouton x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr0lx1 | 1133 | 1,61 % | 0 | 55 | 55 | (c) glouton x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr1lx0 | 13795 | 19,58 % | 0 | 288 | 288 | (c) glouton x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr1lx1 | 1731 | 2,46 % | 0 | 74 | 74 | (c) glouton x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|gagne|S1|00000011 | 17 | 0,02 % | 0 | 17 | 17 | strate entière |
| fr|gagne|S1|01111111 | 144 | 0,20 % | 0 | 35 | 35 | plancher x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|gagne|S2|00000011 | 359 | 0,51 % | 0 | 35 | 35 | plancher x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|nouveau_E11 | 29 | 0,04 % | 0 | 18 | 18 | plancher x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| fr|perdu|S1|11111100 | 24 | 0,03 % | 0 | 24 | 24 | strate entière |
| fr|perdu|S2|11111100 | 127 | 0,18 % | 0 | 35 | 35 | plancher x échelle 1,1412 (simulation : (b) et (c) sur le garanti publié) |
| **total fr** | 70438 | 100 % | 0 | 1439 | **1439** | |

Échantillon total (n_h, couples déjà jugés compris) : en 1068, fr 1439, total 2507. Charge totale (couples à juger = n_h moins les couples déjà jugés, au moins 0 par strate) : en 1068, fr 1439, total 2507. Tous les critères atteints : True.
