# M1 (c) : dépouillement (justesse du sens des témoins)

Fichier produit par `depouillement/depouiller_m1c.py` (sortie chiffrée : `resultats_m1c.json`). Le script compte les réponses déjà données ; il ne juge aucun élément.

## Ce qui est mesuré, et ce qui ne l'est pas

- **Accord entre annotateurs** : l'accord de A et de B avant adjudication (κ de Cohen), repris de `accord/resultats_accord_m1c.json`. Il ne dit rien de la justesse.
- **Justesse des annotations** : l'adjudication. Pour les éléments où A et B divergent ou ont exprimé un doute, la valeur finale est la décision de l'arbitre ; ailleurs, la réponse commune de A et de B (vérifiée identique et sans incertain).
- **Justesse du sens (la mesure)** : la proportion des éléments de la strate dont le sens témoin, dans le jeu adjugé, est celui dans lequel le mot est employé dans le texte (E2 = oui). Un élément dont E1 vaut non (le sens proposé n'est pas un sens du mot) compte comme échec. Deux lectures : *stricte* (E2 incertain = échec) et *indulgente* (E2 incertain = succès). Un élément dont E1 est incertain et E2 est oui compte comme succès dans les deux lectures (définition littérale : E2 = oui).
- **Ce n'est pas la précision des codes** (M4 (ii), docs/POLITIQUE_PREFERENCE.md, § 9) : la justesse du sens d'un témoin porte sur le sens employé dans une preuve, pas sur la pertinence du code iconographique qui en résulte.

Définitions des strates (MANIFESTE.json) : H_seul = témoin dans la passe historique et dans aucune preuve de la passe `rang_traduction_cumule` ; R_seul = l'inverse ; commun = témoin dans les deux passes. Chaque strate compte 40 éléments par langue, tirés au sort ; les effectifs de population sont : fr : H_seul 1340, R_seul 1540, commun 17389; en : H_seul 487, R_seul 540, commun 6381.

Méthodes : IC de Wilson à 95 % pour chaque proportion ; différence H_seul − R_seul avec l'IC de Newcombe (méthode 10, hybride de Wilson), les deux échantillons étant indépendants ; estimation par politique = (N_H_seul·p_H_seul + N_commun·p_commun) / (N_H_seul + N_commun) pour H, de même avec R_seul pour R ; IC par bootstrap stratifié (10000 tirages avec remise dans chaque strate, graine 20261215, IC par percentiles), la différence R − H étant calculée sur les mêmes tirages (strate commune partagée). Les mêmes tirages d'indices servent aux deux lectures.

## Langue : fr

#### Jeu adjugé (fr) : mesure principale

Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 23 (57.5 %) | 1 (2.5 %) | 16 (40.0 %) | 5 (12.5 %) | 0 (0.0 %) | 19 (47.5 %) | 16 (40.0 %) |
| R_seul | 40 | 30 (75.0 %) | 3 (7.5 %) | 7 (17.5 %) | 10 (25.0 %) | 3 (7.5 %) | 20 (50.0 %) | 7 (17.5 %) |
| commun | 40 | 20 (50.0 %) | 0 (0.0 %) | 20 (50.0 %) | 4 (10.0 %) | 0 (0.0 %) | 16 (40.0 %) | 20 (50.0 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 5/40 = 12.5 % [5.5 ; 26.1] | 5/40 = 12.5 % [5.5 ; 26.1] |
| R_seul | 10/40 = 25.0 % [14.2 ; 40.2] | 13/40 = 32.5 % [20.1 ; 48.0] |
| commun | 4/40 = 10.0 % [4.0 ; 23.1] | 4/40 = 10.0 % [4.0 ; 23.1] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -12.5 pt | [-29.2 ; +4.9] |
| indulgente | -20.0 pt | [-37.0 ; -1.6] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 10.2 % [2.9 ; 19.6] | 11.2 % [3.7 ; 20.6] | +1.0 pt [-0.3 ; +2.4] |
| indulgente | 10.2 % [2.9 ; 19.6] | 11.8 % [4.3 ; 21.2] | +1.7 pt [+0.3 ; +3.1] |

### Sensibilité

#### Avant adjudication, annotateur A seul (fr)

Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 21 (52.5 %) | 4 (10.0 %) | 15 (37.5 %) | 5 (12.5 %) | 0 (0.0 %) | 20 (50.0 %) | 15 (37.5 %) |
| R_seul | 40 | 26 (65.0 %) | 6 (15.0 %) | 8 (20.0 %) | 10 (25.0 %) | 4 (10.0 %) | 18 (45.0 %) | 8 (20.0 %) |
| commun | 40 | 14 (35.0 %) | 8 (20.0 %) | 18 (45.0 %) | 4 (10.0 %) | 0 (0.0 %) | 18 (45.0 %) | 18 (45.0 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 5/40 = 12.5 % [5.5 ; 26.1] | 5/40 = 12.5 % [5.5 ; 26.1] |
| R_seul | 10/40 = 25.0 % [14.2 ; 40.2] | 14/40 = 35.0 % [22.1 ; 50.5] |
| commun | 4/40 = 10.0 % [4.0 ; 23.1] | 4/40 = 10.0 % [4.0 ; 23.1] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -12.5 pt | [-29.2 ; +4.9] |
| indulgente | -22.5 pt | [-39.5 ; -3.8] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 10.2 % [2.9 ; 19.6] | 11.2 % [3.7 ; 20.6] | +1.0 pt [-0.3 ; +2.4] |
| indulgente | 10.2 % [2.9 ; 19.6] | 12.0 % [4.5 ; 21.4] | +1.9 pt [+0.4 ; +3.3] |

#### Avant adjudication, annotateur B seul (fr)

Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 23 (57.5 %) | 2 (5.0 %) | 15 (37.5 %) | 5 (12.5 %) | 0 (0.0 %) | 20 (50.0 %) | 15 (37.5 %) |
| R_seul | 40 | 29 (72.5 %) | 5 (12.5 %) | 6 (15.0 %) | 11 (27.5 %) | 4 (10.0 %) | 19 (47.5 %) | 6 (15.0 %) |
| commun | 40 | 17 (42.5 %) | 4 (10.0 %) | 19 (47.5 %) | 5 (12.5 %) | 0 (0.0 %) | 16 (40.0 %) | 19 (47.5 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 5/40 = 12.5 % [5.5 ; 26.1] | 5/40 = 12.5 % [5.5 ; 26.1] |
| R_seul | 11/40 = 27.5 % [16.1 ; 42.8] | 15/40 = 37.5 % [24.2 ; 53.0] |
| commun | 5/40 = 12.5 % [5.5 ; 26.1] | 5/40 = 12.5 % [5.5 ; 26.1] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -15.0 pt | [-31.9 ; +2.8] |
| indulgente | -25.0 pt | [-42.0 ; -6.0] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 12.5 % [3.4 ; 22.3] | 13.7 % [4.9 ; 23.5] | +1.2 pt [-0.1 ; +2.6] |
| indulgente | 12.5 % [3.4 ; 22.3] | 14.5 % [5.8 ; 24.5] | +2.0 pt [+0.6 ; +3.4] |

#### Jeu adjugé sans les sens de mots outils (fr) : 1 élément(s) exclu(s) (2d792b59 en commun : E1 oui, E2 oui)


Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 23 (57.5 %) | 1 (2.5 %) | 16 (40.0 %) | 5 (12.5 %) | 0 (0.0 %) | 19 (47.5 %) | 16 (40.0 %) |
| R_seul | 40 | 30 (75.0 %) | 3 (7.5 %) | 7 (17.5 %) | 10 (25.0 %) | 3 (7.5 %) | 20 (50.0 %) | 7 (17.5 %) |
| commun | 39 | 19 (48.7 %) | 0 (0.0 %) | 20 (51.3 %) | 3 (7.7 %) | 0 (0.0 %) | 16 (41.0 %) | 20 (51.3 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 5/40 = 12.5 % [5.5 ; 26.1] | 5/40 = 12.5 % [5.5 ; 26.1] |
| R_seul | 10/40 = 25.0 % [14.2 ; 40.2] | 13/40 = 32.5 % [20.1 ; 48.0] |
| commun | 3/39 = 7.7 % [2.7 ; 20.3] | 3/39 = 7.7 % [2.7 ; 20.3] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -12.5 pt | [-29.2 ; +4.9] |
| indulgente | -20.0 pt | [-37.0 ; -1.6] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 8.0 % [0.9 ; 17.2] | 9.1 % [2.0 ; 18.1] | +1.1 pt [-0.3 ; +2.4] |
| indulgente | 8.0 % [0.9 ; 17.2] | 9.7 % [2.8 ; 18.7] | +1.7 pt [+0.3 ; +3.1] |

### Accord et adjudication (fr)

| Mesure | κ de Cohen | Accord brut |
|---|---|---|
| E1_trois_categories | 0.770 | 86.7 % |
| E1_binarise_oui_contre_non_ou_incertain | 0.833 | 91.7 % |
| E1_binarise_oui_ou_incertain_contre_non | 0.870 | 94.2 % |
| E2 | 0.886 | 94.7 % |

Éléments adjugés : 29 sur 120 ; origines (champ `origine` de decision_finale) : incertain_persistant 3, lecture_premiere_maintenue 22, revisee_apres_avis 4. Éléments révisés après avis : 4. Provenance dans le jeu adjugé : accord 91, arbitre 29.

## Langue : en

#### Jeu adjugé (en) : mesure principale

Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 40 (100.0 %) | 0 (0.0 %) | 0 (0.0 %) | 4 (10.0 %) | 0 (0.0 %) | 36 (90.0 %) | 0 (0.0 %) |
| R_seul | 40 | 39 (97.5 %) | 0 (0.0 %) | 1 (2.5 %) | 18 (45.0 %) | 1 (2.5 %) | 20 (50.0 %) | 1 (2.5 %) |
| commun | 40 | 40 (100.0 %) | 0 (0.0 %) | 0 (0.0 %) | 8 (20.0 %) | 1 (2.5 %) | 31 (77.5 %) | 0 (0.0 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 4/40 = 10.0 % [4.0 ; 23.1] | 4/40 = 10.0 % [4.0 ; 23.1] |
| R_seul | 18/40 = 45.0 % [30.7 ; 60.2] | 19/40 = 47.5 % [32.9 ; 62.5] |
| commun | 8/40 = 20.0 % [10.5 ; 34.8] | 9/40 = 22.5 % [12.3 ; 37.5] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -35.0 pt | [-51.3 ; -15.6] |
| indulgente | -37.5 pt | [-53.7 ; -17.9] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 19.3 % [8.0 ; 31.1] | 22.0 % [11.0 ; 33.9] | +2.7 pt [+1.3 ; +4.0] |
| indulgente | 21.6 % [10.0 ; 33.6] | 24.5 % [12.9 ; 36.8] | +2.8 pt [+1.5 ; +4.2] |

### Sensibilité

#### Avant adjudication, annotateur A seul (en)

Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 40 (100.0 %) | 0 (0.0 %) | 0 (0.0 %) | 4 (10.0 %) | 2 (5.0 %) | 34 (85.0 %) | 0 (0.0 %) |
| R_seul | 40 | 39 (97.5 %) | 0 (0.0 %) | 1 (2.5 %) | 18 (45.0 %) | 2 (5.0 %) | 19 (47.5 %) | 1 (2.5 %) |
| commun | 40 | 40 (100.0 %) | 0 (0.0 %) | 0 (0.0 %) | 8 (20.0 %) | 2 (5.0 %) | 30 (75.0 %) | 0 (0.0 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 4/40 = 10.0 % [4.0 ; 23.1] | 6/40 = 15.0 % [7.1 ; 29.1] |
| R_seul | 18/40 = 45.0 % [30.7 ; 60.2] | 20/40 = 50.0 % [35.2 ; 64.8] |
| commun | 8/40 = 20.0 % [10.5 ; 34.8] | 10/40 = 25.0 % [14.2 ; 40.2] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -35.0 pt | [-51.3 ; -15.6] |
| indulgente | -35.0 pt | [-51.8 ; -14.6] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 19.3 % [8.0 ; 31.1] | 22.0 % [11.0 ; 33.9] | +2.7 pt [+1.3 ; +4.0] |
| indulgente | 24.3 % [12.5 ; 37.5] | 27.0 % [15.2 ; 39.8] | +2.7 pt [+1.2 ; +4.1] |

#### Avant adjudication, annotateur B seul (en)

Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).

| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |
|---|---|---|---|---|---|---|---|---|
| H_seul | 40 | 40 (100.0 %) | 0 (0.0 %) | 0 (0.0 %) | 6 (15.0 %) | 0 (0.0 %) | 34 (85.0 %) | 0 (0.0 %) |
| R_seul | 40 | 39 (97.5 %) | 0 (0.0 %) | 1 (2.5 %) | 18 (45.0 %) | 2 (5.0 %) | 19 (47.5 %) | 1 (2.5 %) |
| commun | 40 | 40 (100.0 %) | 0 (0.0 %) | 0 (0.0 %) | 9 (22.5 %) | 0 (0.0 %) | 31 (77.5 %) | 0 (0.0 %) |

Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).

| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |
|---|---|---|
| H_seul | 6/40 = 15.0 % [7.1 ; 29.1] | 6/40 = 15.0 % [7.1 ; 29.1] |
| R_seul | 18/40 = 45.0 % [30.7 ; 60.2] | 20/40 = 50.0 % [35.2 ; 64.8] |
| commun | 9/40 = 22.5 % [12.3 ; 37.5] | 9/40 = 22.5 % [12.3 ; 37.5] |

Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).

| Lecture | Différence | IC 95 % |
|---|---|---|
| stricte | -30.0 pt | [-47.1 ; -9.9] |
| indulgente | -35.0 pt | [-51.8 ; -14.6] |

Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).

| Lecture | Politique H | Politique R | R − H |
|---|---|---|---|
| stricte | 22.0 % [10.4 ; 34.1] | 24.3 % [12.7 ; 36.6] | +2.3 pt [+0.9 ; +3.7] |
| indulgente | 22.0 % [10.4 ; 34.1] | 24.6 % [13.1 ; 37.0] | +2.7 pt [+1.2 ; +4.1] |

#### Jeu adjugé sans les sens de mots outils (en) : aucun élément exclu (aucun sens `mot(...)` dans la feuille)

Identique au jeu adjugé.

### Accord et adjudication (en)

| Mesure | κ de Cohen | Accord brut |
|---|---|---|
| E1_trois_categories | 1.000 | 100.0 % |
| E1_binarise_oui_contre_non_ou_incertain | 1.000 | 100.0 % |
| E1_binarise_oui_ou_incertain_contre_non | 1.000 | 100.0 % |
| E2 | 0.885 | 95.0 % |

Éléments adjugés : 7 sur 120 ; origines (champ `origine` de decision_finale) : incertain_persistant 2, lecture_premiere_maintenue 5. Éléments révisés après avis : 0. Provenance dans le jeu adjugé : accord 113, arbitre 7.

## Synthèse chiffrée (jeu adjugé)

| Langue | Lecture | H_seul | R_seul | H_seul − R_seul [Newcombe] | H pondéré | R pondéré | R − H [bootstrap] |
|---|---|---|---|---|---|---|---|
| fr | stricte | 12.5 % | 25.0 % | -12.5 pt [-29.2 ; +4.9] | 10.2 % | 11.2 % | +1.0 pt [-0.3 ; +2.4] |
| fr | indulgente | 12.5 % | 32.5 % | -20.0 pt [-37.0 ; -1.6] | 10.2 % | 11.8 % | +1.7 pt [+0.3 ; +3.1] |
| en | stricte | 10.0 % | 45.0 % | -35.0 pt [-51.3 ; -15.6] | 19.3 % | 22.0 % | +2.7 pt [+1.3 ; +4.0] |
| en | indulgente | 10.0 % | 47.5 % | -37.5 pt [-53.7 ; -17.9] | 21.6 % | 24.5 % | +2.8 pt [+1.5 ; +4.2] |

## Limites

- n = 40 par strate et par langue : les IC sont larges ; une différence dont l'IC contient 0 n'est ni confirmée ni infirmée.
- Un seul arbitre adjuge les éléments en désaccord ou en doute ; son jugement n'a pas de second lecteur.
- Les annotateurs (A, B) et l'arbitre sont des modèles, pas des annotateurs humains ; leur indépendance mutuelle n'est pas établie au-delà de la séparation des feuilles.
- La mesure porte sur des sens témoins tirés dans des appuis lexicaux des preuves de codes conditionnels, sur les textes mesurés complets dans les deux passes ; elle ne s'étend pas aux textes exclus.
- La justesse du sens d'un témoin n'est pas la précision des codes (M4 (ii)) ; aucune conclusion n'est tirée ici sur la précision du codage, ni sur la cause des écarts éventuels entre politiques.
- Éléments adjugés par l'arbitre : fr 29 sur 120, en 7 sur 120 ; le reste du jeu adjugé est la réponse commune de A et de B.

