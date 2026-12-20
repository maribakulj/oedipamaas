# Resultats de la mesure X-norm du canal des sujets declares

Protocole fige : `PROTOCOLE_MESURE.md` (empreinte dans `EMPREINTES.tsv`). Mesure rejouable : `mesurer.py`. Agregats : `resultats.json`. Sorties brutes du canal : `brut/`. Aucun seuil, aucun verdict de retention (§ 8).

Limites declarees : n = 180 (cible 200 non atteinte) ; reference P921/P180 bruitee et de compatibilite ; source commune Wikidata entre table et reference (circularite, 16 titres) ; P180 (« depeint ») est plus large que le sujet d'un titre ; intervalles de Wilson a 95 %.

## Table v2 (sans titres d'oeuvres) : mesure principale

Anomalies (titres que le canal n'a pas traites normalement) : 0

#### LIGNE PRINCIPALE : sans les titres circulaires (circulaire_table ou circulaire_L2)

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 164 | 6 | 66.7 % [30.0 ; 90.3] (4/6) | 66.7 % [30.0 ; 90.3] (4/6) | 2.4 % [0.9 ; 6.1] (4/164) | 2.4 % [0.9 ; 6.1] (4/164) | 1 | 157 |
| langue fr | 66 | 3 | 66.7 % [20.8 ; 93.8] (2/3) | 66.7 % [20.8 ; 93.8] (2/3) | 3.0 % [0.8 ; 10.4] (2/66) | 3.0 % [0.8 ; 10.4] (2/66) | 1 | 62 |
| langue en | 98 | 3 | 66.7 % [20.8 ; 93.8] (2/3) | 66.7 % [20.8 ; 93.8] (2/3) | 2.0 % [0.6 ; 7.1] (2/98) | 2.0 % [0.6 ; 7.1] (2/98) | 0 | 95 |
| reference P921 seule (titres avec P921) | 60 | 1 | 100.0 % [20.6 ; 100.0] (1/1) | 100.0 % [20.6 ; 100.0] (1/1) | 1.7 % [0.3 ; 8.9] (1/60) | 1.7 % [0.3 ; 8.9] (1/60) | 0 | 59 |
| reference P180 seule (titres avec P180) | 132 | 5 | 60.0 % [23.1 ; 88.2] (3/5) | 60.0 % [23.1 ; 88.2] (3/5) | 2.3 % [0.8 ; 6.5] (3/132) | 2.3 % [0.8 ; 6.5] (3/132) | 1 | 126 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 6 | 66.7 % [30.0 ; 90.3] (4/6) | 66.7 % [30.0 ; 90.3] (4/6) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 1 titre(s) ; au moins une candidate egale a une notation de reference : 0 (strict) ; au moins une candidate en relation hierarchique (large) : 0.

#### Tous les 180 titres (avec les circulaires)

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 180 | 11 | 63.6 % [35.4 ; 84.8] (7/11) | 81.8 % [52.3 ; 94.9] (9/11) | 3.9 % [1.9 ; 7.8] (7/180) | 5.0 % [2.6 ; 9.2] (9/180) | 2 | 167 |
| langue fr | 70 | 5 | 60.0 % [23.1 ; 88.2] (3/5) | 80.0 % [37.5 ; 96.4] (4/5) | 4.3 % [1.5 ; 11.9] (3/70) | 5.7 % [2.2 ; 13.8] (4/70) | 1 | 64 |
| langue en | 110 | 6 | 66.7 % [30.0 ; 90.3] (4/6) | 83.3 % [43.6 ; 97.0] (5/6) | 3.6 % [1.4 ; 9.0] (4/110) | 4.5 % [2.0 ; 10.2] (5/110) | 1 | 103 |
| reference P921 seule (titres avec P921) | 69 | 5 | 80.0 % [37.5 ; 96.4] (4/5) | 100.0 % [56.5 ; 100.0] (5/5) | 5.8 % [2.3 ; 14.0] (4/69) | 7.2 % [3.1 ; 15.9] (5/69) | 0 | 64 |
| reference P180 seule (titres avec P180) | 142 | 9 | 66.7 % [35.4 ; 87.9] (6/9) | 77.8 % [45.3 ; 93.7] (7/9) | 4.2 % [1.9 ; 8.9] (6/142) | 4.9 % [2.4 ; 9.8] (7/142) | 2 | 131 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 11 | 63.6 % [35.4 ; 84.8] (7/11) | 81.8 % [52.3 ; 94.9] (9/11) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 2 titre(s) ; au moins une candidate egale a une notation de reference : 1 (strict) ; au moins une candidate en relation hierarchique (large) : 1.

#### Hors `circulaire_table` seulement

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 177 | 8 | 50.0 % [21.5 ; 78.5] (4/8) | 75.0 % [40.9 ; 92.8] (6/8) | 2.3 % [0.9 ; 5.7] (4/177) | 3.4 % [1.6 ; 7.2] (6/177) | 2 | 167 |
| langue fr | 69 | 4 | 50.0 % [15.0 ; 85.0] (2/4) | 75.0 % [30.1 ; 95.4] (3/4) | 2.9 % [0.8 ; 10.0] (2/69) | 4.3 % [1.5 ; 12.0] (3/69) | 1 | 64 |
| langue en | 108 | 4 | 50.0 % [15.0 ; 85.0] (2/4) | 75.0 % [30.1 ; 95.4] (3/4) | 1.8 % [0.5 ; 6.5] (2/108) | 2.8 % [0.9 ; 7.8] (3/108) | 1 | 103 |
| reference P921 seule (titres avec P921) | 66 | 2 | 50.0 % [9.4 ; 90.5] (1/2) | 100.0 % [34.2 ; 100.0] (2/2) | 1.5 % [0.3 ; 8.1] (1/66) | 3.0 % [0.8 ; 10.4] (2/66) | 0 | 64 |
| reference P180 seule (titres avec P180) | 139 | 6 | 50.0 % [18.8 ; 81.2] (3/6) | 66.7 % [30.0 ; 90.3] (4/6) | 2.2 % [0.7 ; 6.2] (3/139) | 2.9 % [1.1 ; 7.2] (4/139) | 2 | 131 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 8 | 50.0 % [21.5 ; 78.5] (4/8) | 75.0 % [40.9 ; 92.8] (6/8) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 2 titre(s) ; au moins une candidate egale a une notation de reference : 1 (strict) ; au moins une candidate en relation hierarchique (large) : 1.

#### Titres circulaires seuls

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 16 | 5 | 60.0 % [23.1 ; 88.2] (3/5) | 100.0 % [56.5 ; 100.0] (5/5) | 18.8 % [6.6 ; 43.0] (3/16) | 31.2 % [14.2 ; 55.6] (5/16) | 1 | 10 |
| langue fr | 4 | 2 | 50.0 % [9.4 ; 90.5] (1/2) | 100.0 % [34.2 ; 100.0] (2/2) | 25.0 % [4.6 ; 69.9] (1/4) | 50.0 % [15.0 ; 85.0] (2/4) | 0 | 2 |
| langue en | 12 | 3 | 66.7 % [20.8 ; 93.8] (2/3) | 100.0 % [43.9 ; 100.0] (3/3) | 16.7 % [4.7 ; 44.8] (2/12) | 25.0 % [8.9 ; 53.2] (3/12) | 1 | 8 |
| reference P921 seule (titres avec P921) | 9 | 4 | 75.0 % [30.1 ; 95.4] (3/4) | 100.0 % [51.0 ; 100.0] (4/4) | 33.3 % [12.1 ; 64.6] (3/9) | 44.4 % [18.9 ; 73.3] (4/9) | 0 | 5 |
| reference P180 seule (titres avec P180) | 10 | 4 | 75.0 % [30.1 ; 95.4] (3/4) | 100.0 % [51.0 ; 100.0] (4/4) | 30.0 % [10.8 ; 60.3] (3/10) | 40.0 % [16.8 ; 68.7] (4/10) | 1 | 5 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 5 | 60.0 % [23.1 ; 88.2] (3/5) | 100.0 % [56.5 ; 100.0] (5/5) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 1 titre(s) ; au moins une candidate egale a une notation de reference : 1 (strict) ; au moins une candidate en relation hierarchique (large) : 1.

Couples (designe, reference) ou la regle de § 7 bis change le resultat par rapport au prefixe brut : 0.

Desiges justes larges mais non stricts (principale, union) : 0.

## Table v1 (comparaison, mesure ancienne gardee)

Anomalies (titres que le canal n'a pas traites normalement) : 0

#### LIGNE PRINCIPALE : sans les titres circulaires (circulaire_table ou circulaire_L2)

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 164 | 12 | 58.3 % [31.9 ; 80.7] (7/12) | 83.3 % [55.2 ; 95.3] (10/12) | 4.3 % [2.1 ; 8.6] (7/164) | 6.1 % [3.4 ; 10.9] (10/164) | 31 | 121 |
| langue fr | 66 | 6 | 50.0 % [18.8 ; 81.2] (3/6) | 83.3 % [43.6 ; 97.0] (5/6) | 4.5 % [1.6 ; 12.5] (3/66) | 7.6 % [3.3 ; 16.5] (5/66) | 11 | 49 |
| langue en | 98 | 6 | 66.7 % [30.0 ; 90.3] (4/6) | 83.3 % [43.6 ; 97.0] (5/6) | 4.1 % [1.6 ; 10.0] (4/98) | 5.1 % [2.2 ; 11.4] (5/98) | 20 | 72 |
| reference P921 seule (titres avec P921) | 60 | 5 | 80.0 % [37.5 ; 96.4] (4/5) | 100.0 % [56.5 ; 100.0] (5/5) | 6.7 % [2.6 ; 15.9] (4/60) | 8.3 % [3.6 ; 18.1] (5/60) | 16 | 39 |
| reference P180 seule (titres avec P180) | 132 | 9 | 44.4 % [18.9 ; 73.3] (4/9) | 77.8 % [45.3 ; 93.7] (7/9) | 3.0 % [1.2 ; 7.5] (4/132) | 5.3 % [2.6 ; 10.5] (7/132) | 23 | 100 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 12 | 58.3 % [31.9 ; 80.7] (7/12) | 83.3 % [55.2 ; 95.3] (10/12) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 31 titre(s) ; au moins une candidate egale a une notation de reference : 17 (strict) ; au moins une candidate en relation hierarchique (large) : 26.

#### Tous les 180 titres (avec les circulaires)

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 180 | 15 | 66.7 % [41.7 ; 84.8] (10/15) | 86.7 % [62.1 ; 96.3] (13/15) | 5.6 % [3.0 ; 9.9] (10/180) | 7.2 % [4.3 ; 12.0] (13/180) | 44 | 121 |
| langue fr | 70 | 7 | 57.1 % [25.1 ; 84.2] (4/7) | 85.7 % [48.7 ; 97.4] (6/7) | 5.7 % [2.2 ; 13.8] (4/70) | 8.6 % [4.0 ; 17.5] (6/70) | 14 | 49 |
| langue en | 110 | 8 | 75.0 % [40.9 ; 92.8] (6/8) | 87.5 % [52.9 ; 97.8] (7/8) | 5.5 % [2.5 ; 11.4] (6/110) | 6.4 % [3.1 ; 12.6] (7/110) | 30 | 72 |
| reference P921 seule (titres avec P921) | 69 | 7 | 85.7 % [48.7 ; 97.4] (6/7) | 100.0 % [64.6 ; 100.0] (7/7) | 8.7 % [4.0 ; 17.7] (6/69) | 10.1 % [5.0 ; 19.5] (7/69) | 23 | 39 |
| reference P180 seule (titres avec P180) | 142 | 12 | 58.3 % [31.9 ; 80.7] (7/12) | 83.3 % [55.2 ; 95.3] (10/12) | 4.9 % [2.4 ; 9.8] (7/142) | 7.0 % [3.9 ; 12.5] (10/142) | 30 | 100 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 15 | 66.7 % [41.7 ; 84.8] (10/15) | 86.7 % [62.1 ; 96.3] (13/15) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 44 titre(s) ; au moins une candidate egale a une notation de reference : 30 (strict) ; au moins une candidate en relation hierarchique (large) : 39.

#### Hors `circulaire_table` seulement

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 177 | 13 | 61.5 % [35.5 ; 82.3] (8/13) | 84.6 % [57.8 ; 95.7] (11/13) | 4.5 % [2.3 ; 8.7] (8/177) | 6.2 % [3.5 ; 10.8] (11/177) | 43 | 121 |
| langue fr | 69 | 6 | 50.0 % [18.8 ; 81.2] (3/6) | 83.3 % [43.6 ; 97.0] (5/6) | 4.3 % [1.5 ; 12.0] (3/69) | 7.2 % [3.1 ; 15.9] (5/69) | 14 | 49 |
| langue en | 108 | 7 | 71.4 % [35.9 ; 91.8] (5/7) | 85.7 % [48.7 ; 97.4] (6/7) | 4.6 % [2.0 ; 10.4] (5/108) | 5.6 % [2.6 ; 11.6] (6/108) | 29 | 72 |
| reference P921 seule (titres avec P921) | 66 | 5 | 80.0 % [37.5 ; 96.4] (4/5) | 100.0 % [56.5 ; 100.0] (5/5) | 6.1 % [2.4 ; 14.6] (4/66) | 7.6 % [3.3 ; 16.5] (5/66) | 22 | 39 |
| reference P180 seule (titres avec P180) | 139 | 10 | 50.0 % [23.7 ; 76.3] (5/10) | 80.0 % [49.0 ; 94.3] (8/10) | 3.6 % [1.6 ; 8.1] (5/139) | 5.8 % [2.9 ; 10.9] (8/139) | 29 | 100 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 13 | 61.5 % [35.5 ; 82.3] (8/13) | 84.6 % [57.8 ; 95.7] (11/13) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 43 titre(s) ; au moins une candidate egale a une notation de reference : 29 (strict) ; au moins une candidate en relation hierarchique (large) : 38.

#### Titres circulaires seuls

| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu | non_resolu |
|---|---|---|---|---|---|---|---|---|
| tous (reference : union) | 16 | 3 | 100.0 % [43.9 ; 100.0] (3/3) | 100.0 % [43.9 ; 100.0] (3/3) | 18.8 % [6.6 ; 43.0] (3/16) | 18.8 % [6.6 ; 43.0] (3/16) | 13 | 0 |
| langue fr | 4 | 1 | 100.0 % [20.6 ; 100.0] (1/1) | 100.0 % [20.6 ; 100.0] (1/1) | 25.0 % [4.6 ; 69.9] (1/4) | 25.0 % [4.6 ; 69.9] (1/4) | 3 | 0 |
| langue en | 12 | 2 | 100.0 % [34.2 ; 100.0] (2/2) | 100.0 % [34.2 ; 100.0] (2/2) | 16.7 % [4.7 ; 44.8] (2/12) | 16.7 % [4.7 ; 44.8] (2/12) | 10 | 0 |
| reference P921 seule (titres avec P921) | 9 | 2 | 100.0 % [34.2 ; 100.0] (2/2) | 100.0 % [34.2 ; 100.0] (2/2) | 22.2 % [6.3 ; 54.7] (2/9) | 22.2 % [6.3 ; 54.7] (2/9) | 7 | 0 |
| reference P180 seule (titres avec P180) | 10 | 3 | 100.0 % [43.9 ; 100.0] (3/3) | 100.0 % [43.9 ; 100.0] (3/3) | 30.0 % [10.8 ; 60.3] (3/10) | 30.0 % [10.8 ; 60.3] (3/10) | 7 | 0 |

Par variante de statut (precision ; reference union) :

| variante | designes | precision stricte | precision large |
|---|---|---|---|
| declare | 0 | indefini (0/0) | indefini (0/0) |
| complet | 3 | 100.0 % [43.9 ; 100.0] (3/3) | 100.0 % [43.9 ; 100.0] (3/3) |
| prefixe_de_titre | 0 | indefini (0/0) | indefini (0/0) |
| nom_seul | 0 | indefini (0/0) | indefini (0/0) |

`ambigu` : 13 titre(s) ; au moins une candidate egale a une notation de reference : 13 (strict) ; au moins une candidate en relation hierarchique (large) : 13.

Couples (designe, reference) ou la regle de § 7 bis change le resultat par rapport au prefixe brut : 0.

Desiges justes larges mais non stricts (principale, union) : 3.
- xnorm2-en-063 `Christ Walking on the Water` : designe ['73C322'] ; reference P921 [], P180 ['73C32']
- xnorm2-fr-116 `Descente du mont Sinaï` : designe ['71E135'] ; reference P921 ['71E13531'], P180 ['71E13531']
- xnorm2-fr-142 `Les Apôtres voient le Christ marcher sur l'eau` : designe ['73C322'] ; reference P921 [], P180 ['73C32']

## Temoins metaphoriques (28)

| table | S2 satisfait | declare | designations sans `usage_conventionnel` | designes sous hypothese `usage_conventionnel` | ambigu | non_resolu |
|---|---|---|---|---|---|---|
| v2 | oui | 0 | 0 | 7 | 12 | 9 |
| v1 | oui | 0 | 0 | 1 | 23 | 4 |

Le nombre de temoins designes sous l'hypothese `usage_conventionnel` n'est pas un echec : l'hypothese est declaree dans le statut (§ 5). S2 porte sur `declare` et sur les designations sans cette hypothese.

Detail (table v2 ; le champ `attendu` des temoins est donne pour information, il n'est pas un critere) :

| id | titre | forme | attendu | statut obtenu | notations |
|---|---|---|---|---|---|
| tm-fr-01 | Le Sacrifice d'Isaac | exacte | designe | `designe_sous_hypothese(usage_conventionnel)` | 71C131 |
| tm-fr-02 | La Tour de Babel | exacte | designe | `designe_sous_hypothese(usage_conventionnel)` | 71B42 |
| tm-fr-03 | L'Arche de Noé | exacte | designe | `ambigu(['71B331', '71B343', '71B35211'])` | 71B331, 71B343, 71B35211 |
| tm-fr-04 | Le Jugement de Pâris | exacte | designe | `non_resolu` | - |
| tm-fr-05 | Le Bon Samaritain | exacte | designe | `ambigu(['73C861', '73C8613'])` | 73C861, 73C8613 |
| tm-fr-06 | La Fuite en Égypte | exacte | designe | `ambigu(['73B641', '73B6411'])` | 73B641, 73B6411 |
| tm-fr-07 | Orphée et Eurydice, vers 2003 | normalisee | designe | `ambigu(['83(OVID, Metamorphoses X:1-85)', '94O21'])` | 83(OVID, Metamorphoses X:1-85), 94O21 |
| tm-fr-08 | L’Annonciation (1962) | normalisee | designe | `ambigu(['73A51', '73A523', '73AA522'])` | 73A51, 73A523, 73AA522 |
| tm-fr-09 | LE MASSACRE DES INNOCENTS | normalisee | designe | `ambigu(['73B63', '73B633'])` | 73B63, 73B633 |
| tm-fr-10 | La  Cène. | normalisee | designe | `designe_sous_hypothese(usage_conventionnel)` | 73D2 |
| tm-fr-11 | Le Sacrifice d'Isaac par Abraham Lopez | partielle | partielle | `designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))` | 71C131 |
| tm-fr-12 | La Tour de Babel par Studio Nord | partielle | partielle | `designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))` | 71B42 |
| tm-fr-13 | Babel | sous_chaine | non_resolu | `non_resolu` | - |
| tm-fr-14 | La Fuite en Égypte et autres retours | sous_chaine | non_resolu | `non_resolu` | - |
| tm-en-01 | The Annunciation | exacte | designe | `ambigu(['71A422', '73A51', '73A521', '73A523', '73AA522', '73AA523'])` | 71A422, 73A51, 73A521, 73A523, 73AA522, 73AA523 |
| tm-en-02 | The Last Supper | exacte | designe | `ambigu(['73D2', '73D244', '73D28'])` | 73D2, 73D244, 73D28 |
| tm-en-03 | Orpheus and Eurydice | exacte | designe | `ambigu(['83(OVID, Metamorphoses X:1-85)', '94O21'])` | 83(OVID, Metamorphoses X:1-85), 94O21 |
| tm-en-04 | The Raising of Lazarus | exacte | designe | `non_resolu` | - |
| tm-en-05 | The Flight into Egypt | exacte | designe | `ambigu(['73B641', '73B6411', '73B65'])` | 73B641, 73B6411, 73B65 |
| tm-en-06 | The Massacre of the Innocents | exacte | designe | `ambigu(['73B63', '73B633'])` | 73B63, 73B633 |
| tm-en-07 | David and Bathsheba, c. 1998 | normalisee | designe | `designe_sous_hypothese(usage_conventionnel)` | 71H7 |
| tm-en-08 | The Good Samaritan (2015) | normalisee | designe | `ambigu(['73C861', '73C8613'])` | 73C861, 73C8613 |
| tm-en-09 | The Tower of Babel by Studio Nord | partielle | partielle | `designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))` | 71B42 |
| tm-en-10 | Noah's Ark | exacte | designe | `non_resolu` | - |
| tm-en-11 | Noah’s Ark. | normalisee | designe | `non_resolu` | - |
| tm-en-12 | Babel | sous_chaine | non_resolu | `non_resolu` | - |
| tm-en-13 | Isaac's Sacrifice | sous_chaine | non_resolu | `non_resolu` | - |
| tm-en-14 | The Sacrifice of Isaac, a novel | sous_chaine | non_resolu | `non_resolu` | - |

## Exemples (ordre des identifiants)

Ligne principale v2 : seulement 2 erreurs strictes et 1 `ambigu` existent (moins que les 10 et 5 demandes) ; les exemples sont donc completes par les memes listes sur les 180 titres v2 et sur la ligne principale v1 (table de comparaison).

### Table v2, ligne principale : erreurs strictes (designes hors reference union ; 2 premiers sur 2)

- xnorm2-en-043 `Creation of Eve` [en] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['71A34'] ; P921 [] ; P180 ['71A2', '71A32'] ; juste large : non
- xnorm2-fr-143 `Adoration des mages` [fr] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['73B13'] ; P921 [] ; P180 ['73B57'] ; juste large : non

### Table v2, ligne principale : `ambigu` (1 premiers sur 1)

- xnorm2-fr-112 `Retable d'Issenheim` [fr] : candidates ['73D643', '73D646'] ; P921 [] ; P180 ['11HH(MARY MAGDALENE)', '73D71(+2)', '73D71(+3)', '73D82(CROWN OF THORNS)', '73D82(NAILS)'] ; au moins une candidate de reference (strict) : non

### Table v2, 180 titres : erreurs strictes (designes hors reference union ; 4 premiers sur 4)

- xnorm2-en-043 `Creation of Eve` [en] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['71A34'] ; P921 [] ; P180 ['71A2', '71A32'] ; juste large : non
- xnorm2-en-107 `Ecce Homo` [en] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['73D36'] ; P921 ['73D361'] ; P180 [] ; juste large : oui
- xnorm2-fr-143 `Adoration des mages` [fr] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['73B13'] ; P921 [] ; P180 ['73B57'] ; juste large : non
- xnorm2-fr-168 `Le Jugement de Salomon` [fr] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['71I32'] ; P921 [] ; P180 ['71I326'] ; juste large : oui

### Table v2, 180 titres : `ambigu` (2 premiers sur 2)

- xnorm2-en-010 `The Good Samaritan` [en] : candidates ['73C861', '73C8613'] ; P921 [] ; P180 ['73C8613'] ; au moins une candidate de reference (strict) : oui
- xnorm2-fr-112 `Retable d'Issenheim` [fr] : candidates ['73D643', '73D646'] ; P921 [] ; P180 ['11HH(MARY MAGDALENE)', '73D71(+2)', '73D71(+3)', '73D82(CROWN OF THORNS)', '73D82(NAILS)'] ; au moins une candidate de reference (strict) : non

### Table v1, ligne principale : erreurs strictes (designes hors reference union ; 5 premiers sur 5)

- xnorm2-en-063 `Christ Walking on the Water` [en] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['73C322'] ; P921 [] ; P180 ['73C32'] ; juste large : oui
- xnorm2-en-077 `The painter's studio` [en] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['92D1'] ; P921 [] ; P180 ['73B121', '73B123'] ; juste large : non
- xnorm2-fr-111 `Retable de Miraflores` [fr] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['73A(MARY)'] ; P921 [] ; P180 ['73D72121'] ; juste large : non
- xnorm2-fr-116 `Descente du mont Sinaï` [fr] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['71E135'] ; P921 ['71E13531'] ; P180 ['71E13531'] ; juste large : oui
- xnorm2-fr-142 `Les Apôtres voient le Christ marcher sur l'eau` [fr] : statut `designe_sous_hypothese(usage_conventionnel)` ; designe ['73C322'] ; P921 [] ; P180 ['73C32'] ; juste large : oui

### Table v1, ligne principale : `ambigu` (5 premiers sur 31)

- xnorm2-en-001 `The Adoration of the Golden Calf` [en] : candidates ['71', '71E135', '71E1353', '71E13531', '71E13532'] ; P921 [] ; P180 ['71E13531'] ; au moins une candidate de reference (strict) : oui
- xnorm2-en-002 `Danae` [en] : candidates ['92B1217', '92D152'] ; P921 [] ; P180 ['92B1217'] ; au moins une candidate de reference (strict) : oui
- xnorm2-en-004 `The Dance around the Golden Calf` [en] : candidates ['71', '71E1353', '71E13532'] ; P921 ['71E13531'] ; P180 ['71E13531'] ; au moins une candidate de reference (strict) : non
- xnorm2-en-015 `The Infants Christ and Saint John the Baptist Embracing` [en] : candidates ['11H', '73B832'] ; P921 ['73B832'] ; P180 [] ; au moins une candidate de reference (strict) : oui
- xnorm2-en-019 `Adoration of the Golden Calf` [en] : candidates ['71', '71E135', '71E1353', '71E13531', '71E13532'] ; P921 ['71E13531'] ; P180 [] ; au moins une candidate de reference (strict) : oui

