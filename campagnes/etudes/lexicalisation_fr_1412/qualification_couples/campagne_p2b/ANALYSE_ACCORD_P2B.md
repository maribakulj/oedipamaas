# Accord des deux annotateurs sur la campagne P2b (descriptif, avant adjudication)

Sources : `campagne_p2b/reponses/p2b_A.json` et `p2b_B.json` (613 réponses chacune, fusionnées par `scripts/24_lots_p2b.py` avec contrôles), feuilles `campagne_p2b/feuilles/p2b_A.json|md` et `p2b_B.json|md` pour les éléments. La clé `cle/` n'est pas ouverte : ce document ne parle ni de strate ni de source. **Ce document ne contient aucun taux d'erreur de K** : les étiquettes finales ne sont connues qu'après l'adjudication. Il ne doit pas être remis à l'adjudicateur. Aucune réponse n'est modifiée. Le regroupement par thème (§ 5) se fait par des marques mécaniques dans les justifications des deux annotateurs, sans juger qui a raison. Produit par `scripts/28_analyse_accord_p2b.py`.

## 1. Accord global

- Réponse identique : **577 sur 613** (94,1 %, Wilson à 95 % : 92,0 à 95,7) ; κ de Cohen (`kappa` de `04_estimateur.py`, trois étiquettes oui / non / indecidable) **0,879**.
- Réponses : A, 373 oui, 240 non, 0 indecidable ; B, 345 oui, 267 non, 1 indecidable.
- Désaccords de réponse : **36**, dont 31 (A oui, B non) et 4 (A non, B oui) ; sur ces deux sens seulement (35), test des signes bilatéral exact : p = 3,5e-06. Restent 1 désaccords qui mettent en jeu `indecidable` (voir § 4).
- Motifs : sur 236 « non » communs, **209 identiques** (88,6 %) ; 27 différents (voir § 3).
- Éléments à adjudiquer : **63** (36 réponses différentes + 27 motifs différents), soit 10,3 % des 613 unités. Ni A ni B n'est identifié dans les fichiers remis à l'adjudicateur.
- Justifications : A 13,1 mots en moyenne (maximum 30), B 14,6 (maximum 29) ; 0 justifications de A et 0 de B dépassent 30 mots. « doute » figure dans 119 justifications de A (19,4 %) et 146 de B (23,8 %) ; parmi les 63 éléments à adjudiquer, 36 (A) et 37 (B) ; hors de ces 63 éléments, 83 (A) et 109 (B) sur 550.
- Concordance complète (même réponse et même motif) par lot de la feuille (lots de 123, 123, 123, 122, 122) : ordre A, 104, 107, 114, 113, 112 ; ordre B, 110, 107, 110, 113, 110. Les deux ordres couvrent les mêmes éléments dans des lots différents.

## 2. Matrice des réponses (lignes : A ; colonnes : B)

| A \ B | oui | non | indecidable | total A |
|---|---:|---:|---:|---:|
| oui | 341 | 31 | 1 | 373 |
| non | 4 | 236 | 0 | 240 |
| indecidable | 0 | 0 | 0 | 0 |
| total B | 345 | 267 | 1 | 613 |

Diagonale : 341 + 236 + 0 = 577. Hors diagonale : 36.

## 3. Motifs

- Motifs employés (A / B) : `autre_sens_du_mot_anglais` 87 / 106 ; `sens_voisin` 91 / 96 ; `autre_categorie` 0 / 0 ; `autre_casse` 62 / 65 ; `autre` 0 / 0.
- Sur les 236 « non » communs : `autre_sens_du_mot_anglais` 79 ; `sens_voisin` 71 ; `autre_casse` 59 (motifs identiques).
- Motifs différents (27, A contre B) : A `sens_voisin` contre B `autre_sens_du_mot_anglais` : 16 ; A `autre_sens_du_mot_anglais` contre B `autre_casse` : 5 ; A `autre_sens_du_mot_anglais` contre B `sens_voisin` : 3 ; A `autre_casse` contre B `autre_sens_du_mot_anglais` : 3.
- Quand un seul des deux dit « non » (35 éléments), le motif donné est : A `sens_voisin` 4 ; B `sens_voisin` 22 ; B `autre_sens_du_mot_anglais` 8 ; B `autre_casse` 1.
- Frontière `sens_voisin` / `autre_sens_du_mot_anglais` : sur les 63 éléments à adjudiquer, 19 ont un `non` de chaque côté avec ces deux motifs (A `sens_voisin` contre B `autre_sens_du_mot_anglais` : 16 ; l'inverse : 3).

## 4. Indécidables

- A : 0 ; B : 1 ; **les deux** : 0.
- Un seul des deux : 1 élément(s) (désaccords), listé(s) au § 9 ; avec `oui` 1, avec `non` 0.
  - `5d737de3` « doric » -> « Doric » ; A / B : oui / indecidable ; A : « Dorien : dialecte grec antique de Doride ; doute, forme française rare. » ; B : « « Doric » français rare : dialecte grec ou scots ? Je ne sais pas ; glose grec ancien non confirmable. ».

## 5. Désaccords par thème (marques mécaniques dans les justifications)

Chaque thème est une **liste fixe de marques** (sous-chaînes en minuscules, apostrophes normalisées) cherchées dans les justifications de A et de B ; un élément est rangé dans **tous** les thèmes dont une marque figure dans l'une des deux justifications (un élément peut figurer dans plusieurs thèmes ; les effectifs ne s'additionnent donc pas). Les marques ont été choisies après une première lecture des justifications des 63 éléments, puis appliquées mécaniquement aux 613 : elles sont données pour qu'on puisse les contester ; une marque courte (« action », « cause », « rare », « agent », « relation ») peut aussi apparaître hors du sens visé, **les effectifs sont des bornes hautes de repérage, non des jugements**. Aucun jugement sur la justesse d'un avis. Les éléments sont désignés par l'identifiant de la feuille P2b.

| thème | éléments à adjudiquer | dont réponses différentes | dont motifs différents | sur les 613 : éléments repérés | dont à adjudiquer (%) |
|---|---:|---:|---:|---:|---:|
| indication jointe citée | 7 | 7 | 0 | 14 | 50,0 |
| le français a aussi le sens du synset (affirmé dans une justification) | 22 | 18 | 4 | 48 | 45,8 |
| deux lectures déclarées | 7 | 3 | 4 | 13 | 53,8 |
| casse (majuscule, minuscule) | 9 | 1 | 8 | 73 | 12,3 |
| propre et figuré, sens étendu | 13 | 7 | 6 | 44 | 29,5 |
| plus général, plus particulier, plus précis | 18 | 11 | 7 | 55 | 32,7 |
| action, agent, résultat, cause, effet | 5 | 2 | 3 | 48 | 10,4 |
| une relation est nommée (mot « relation ») | 20 | 12 | 8 | 85 | 23,5 |
| « sans relation nommable » ou « sans rapport » | 10 | 1 | 9 | 44 | 22,7 |
| sens spécialisé, technique ou rare | 8 | 5 | 3 | 13 | 61,5 |
| reste : aucun des thèmes ci-dessus | 1 | 1 | 0 | | |
| *pour mémoire* : « doute » dans une justification | 46 | 34 | 12 | 180 | 25,6 |

Éléments rangés dans au moins un thème : 62 ; dans plusieurs : 38 ; dans aucun (reste) : 1 ; total 63.

**indication jointe citée** (7)

- `e8c9f679` « abime » -> « gulf » ; A / B : oui / non (sens_voisin) ; marques : « indication ».
- `f9395213` « angle » -> « angle » ; A / B : oui / non (sens_voisin) ; marques : « indication ».
- `af9129ed` « gorge » -> « gorge » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « indication ».
- `e0f9bc8a` « gouffre » -> « pit » ; A / B : oui / non (sens_voisin) ; marques : « indication ».
- `f1ca76e2` « rachat » -> « redemption » ; A / B : oui / non (sens_voisin) ; marques : « indication ».
- `6b26170c` « radiation » -> « radiation » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « indication ».
- `64b031ae` « répertoire » -> « directory » ; A / B : oui / non (sens_voisin) ; marques : « indication ».

**le français a aussi le sens du synset (affirmé dans une justification)** (22)

- `3e8bb3e6` « agitateur » -> « stirrer » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « désigne aussi ».
- `f9395213` « angle » -> « angle » ; A / B : oui / non (sens_voisin) ; marques : « existe en français ».
- `867608a7` « axe » -> « axis » ; A / B : oui / non (sens_voisin) ; marques : « existe en français ».
- `5fe03ff1` « bois » -> « timber » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « désigne aussi ».
- `f6ec5d13` « carré » -> « square » ; A / B : oui / non (sens_voisin) ; marques : « désigne aussi ».
- `31d839b0` « charge » -> « charge » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « désigne aussi », « sens français ».
- `f8ebae90` « couverture » -> « cover » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « sens français », « sens courant ».
- `832f2ddf` « câble » -> « cable » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « existe en français ».
- `33ed0db1` « céramique » -> « ceramic » ; A / B : oui / non (sens_voisin) ; marques : « désigne aussi », « sens français ».
- `3686f2e3` « embarras » -> « embarrassment » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « sens du français ».
- `af9129ed` « gorge » -> « gorge » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « sens attesté », « attesté en français ».
- `16b42516` « main » -> « hand » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « existe en français ».
- `e3e4995e` « météo » -> « meteorology » ; A / B : oui / non (sens_voisin) ; marques : « abrège aussi ».
- `e5e4ebdd` « nom » -> « name » ; A / B : oui / non (sens_voisin) ; marques : « existe en français », « courant en français ».
- `632cdf30` « patriarcat » -> « patriarchate » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « sens du français », « français a aussi ».
- `f1ca76e2` « rachat » -> « redemption » ; A / B : oui / non (sens_voisin) ; marques : « désigne aussi », « aussi un sens », « sens français ».
- `48ecfffc` « rang » -> « ranking » ; A / B : oui / non (sens_voisin) ; marques : « désigne bien ».
- `64b031ae` « répertoire » -> « directory » ; A / B : oui / non (sens_voisin) ; marques : « existe en français », « sens français ».
- `f795e4c6` « sabbat » -> « sabbath » ; A / B : non (autre_casse) / non (autre_sens_du_mot_anglais) ; marques : « désigne aussi ».
- `f247c6af` « sol » -> « sol » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « existe en français », « terme français ».
- `68f99192` « tubercule » -> « tubercle » ; A / B : oui / non (sens_voisin) ; marques : « sens attesté », « attesté en français ».
- `85549087` « échantillonnage » -> « sampling » ; A / B : oui / non (sens_voisin) ; marques : « désigne aussi ».

**deux lectures déclarées** (7)

- `e546585b` « Alsacien / alsacien » -> « Alsatian » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « deux lectures ».
- `af9129ed` « gorge » -> « gorge » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « deux lectures ».
- `fc35e6f9` « mars » -> « March » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « deux lectures ».
- `e5e4ebdd` « nom » -> « name » ; A / B : oui / non (sens_voisin) ; marques : « deux lectures ».
- `632cdf30` « patriarcat » -> « patriarchate » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « deux lectures ».
- `20233da0` « Polonais » -> « Pole » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « deux lectures ».
- `f795e4c6` « sabbat » -> « sabbath » ; A / B : non (autre_casse) / non (autre_sens_du_mot_anglais) ; marques : « deux lectures ».

**casse (majuscule, minuscule)** (9)

- `e546585b` « Alsacien / alsacien » -> « Alsatian » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « casse », « minuscule ».
- `f2797b07` « Angle » -> « Angle » ; A / B : non (autre_casse) / non (autre_sens_du_mot_anglais) ; marques : « casse », « majuscule », « minuscule ».
- `17395d41` « Géant » -> « Giant » ; A / B : oui / non (autre_casse) ; marques : « casse », « majuscule », « minuscule ».
- `fc35e6f9` « mars » -> « March » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « casse », « minuscule ».
- `4b502b38` « ordonnance » -> « order » ; A / B : non (autre_casse) / non (autre_sens_du_mot_anglais) ; marques : « majuscule », « minuscule ».
- `20233da0` « Polonais » -> « Pole » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « casse », « majuscule », « minuscule ».
- `bf9855bf` « pride » -> « Pride » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « casse », « majuscule », « minuscule ».
- `fca8fc92` « pride » -> « Pride » ; A / B : non (autre_sens_du_mot_anglais) / non (autre_casse) ; marques : « majuscule », « minuscule ».
- `f795e4c6` « sabbat » -> « sabbath » ; A / B : non (autre_casse) / non (autre_sens_du_mot_anglais) ; marques : « casse », « majuscule ».

**propre et figuré, sens étendu** (13)

- `e8c9f679` « abime » -> « gulf » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `f9395213` « angle » -> « angle » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `e40e018d` « cime » -> « peak » ; A / B : non (sens_voisin) / oui ; marques : « sens propre », « figuré ».
- `e0f9bc8a` « gouffre » -> « pit » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « sens propre », « figuré », « figurée ».
- `c763c9a0` « heures supplémentaires » -> « overtime » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « étendu ».
- `16b42516` « main » -> « hand » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « étendu ».
- `e5e4ebdd` « nom » -> « name » ; A / B : oui / non (sens_voisin) ; marques : « étendu ».
- `a8851d24` « piège » -> « trap » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « figuré », « figurée », « par extension ».
- `a6b0e413` « pyramide » -> « pyramid » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « étendu ».
- `f1ca76e2` « rachat » -> « redemption » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `c64f6e93` « support » -> « base » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « sens propre », « figuré ».
- `76fa78ea` « tare » -> « flaw » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `5e826d9d` « trou » -> « hole » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « figuré ».

**plus général, plus particulier, plus précis** (18)

- `8f4fcba3` « actualité » -> « news » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `3e8bb3e6` « agitateur » -> « stirrer » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « plus particulier ».
- `598eb7ad` « colle » -> « paste » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `3673be53` « consommation » -> « drink » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « plus particulier ».
- `95c2de1d` « contretemps » -> « contretemps » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « plus particulier ».
- `7b974a96` « cuneus » -> « cuneus » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « plus général ».
- `75aaafbf` « découpe » -> « cutting » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « plus particulier ».
- `bc02b868` « enquête » -> « enquiry » ; A / B : non (sens_voisin) / oui ; marques : « plus particulier ».
- `ef6b4451` « forme » -> « form » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `0db693c7` « gemme » -> « gem » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `18b7f835` « merde » -> « garbage » ; A / B : non (sens_voisin) / oui ; marques : « plus particulier ».
- `8299894d` « nouvelle lune » -> « new moon » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `a7b671ec` « noyau » -> « core » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « plus particulier ».
- `56c85c57` « poule » -> « hen » ; A / B : non (sens_voisin) / oui ; marques : « plus général ».
- `48ecfffc` « rang » -> « ranking » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `a53ada3f` « remarque » -> « comment » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier ».
- `d6be0a52` « stand » -> « stand » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « plus particulier ».
- `68f99192` « tubercule » -> « tubercle » ; A / B : oui / non (sens_voisin) ; marques : « plus particulier », « plus spécialisé ».

**action, agent, résultat, cause, effet** (5)

- `75aaafbf` « découpe » -> « cutting » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « action ».
- `b8034f58` « méthode » -> « technique » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « cause », « effet ».
- `d0855b12` « simulation » -> « simulation » ; A / B : oui / non (sens_voisin) ; marques : « action », « résultat ».
- `62baa4f8` « transfert » -> « transfer » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « action », « agent ».
- `85549087` « échantillonnage » -> « sampling » ; A / B : oui / non (sens_voisin) ; marques : « action », « résultat ».

**une relation est nommée (mot « relation »)** (20)

- `e8c9f679` « abime » -> « gulf » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `f9395213` « angle » -> « angle » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `867608a7` « axe » -> « axis » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `f6ec5d13` « carré » -> « square » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `33ed0db1` « céramique » -> « ceramic » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `cdae3acb` « exil » -> « exile » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `e0f9bc8a` « gouffre » -> « pit » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `c763c9a0` « heures supplémentaires » -> « overtime » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `580e6c92` « maintenance » -> « maintenance » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `b8034f58` « méthode » -> « technique » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « relation ».
- `e3e4995e` « météo » -> « meteorology » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `f1ca76e2` « rachat » -> « redemption » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `48ecfffc` « rang » -> « ranking » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `d0855b12` « simulation » -> « simulation » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `c64f6e93` « support » -> « base » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `76fa78ea` « tare » -> « flaw » ; A / B : oui / non (sens_voisin) ; marques : « relation ».
- `e8e69519` « taux » -> « rate » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `62baa4f8` « transfert » -> « transfer » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `5e826d9d` « trou » -> « hole » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation ».
- `85549087` « échantillonnage » -> « sampling » ; A / B : oui / non (sens_voisin) ; marques : « relation ».

**« sans relation nommable » ou « sans rapport »** (10)

- `95c2de1d` « contretemps » -> « contretemps » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « sans rapport ».
- `cdae3acb` « exil » -> « exile » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation nommable », « pas de relation ».
- `c763c9a0` « heures supplémentaires » -> « overtime » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation nommable », « sans relation ».
- `580e6c92` « maintenance » -> « maintenance » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation nommable », « sans relation ».
- `b8034f58` « méthode » -> « technique » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « sans relation ».
- `4b502b38` « ordonnance » -> « order » ; A / B : non (autre_casse) / non (autre_sens_du_mot_anglais) ; marques : « sans rapport ».
- `6b26170c` « radiation » -> « radiation » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « sans rapport ».
- `c64f6e93` « support » -> « base » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation nommable », « sans relation ».
- `e8e69519` « taux » -> « rate » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation nommable », « sans relation ».
- `5e826d9d` « trou » -> « hole » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « relation nommable », « sans relation ».

**sens spécialisé, technique ou rare** (8)

- `7b974a96` « cuneus » -> « cuneus » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « rare ».
- `832f2ddf` « câble » -> « cable » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « technique », « rare ».
- `5d737de3` « doric » -> « Doric » ; A / B : oui / indecidable ; marques : « rare ».
- `ef6b4451` « forme » -> « form » ; A / B : oui / non (sens_voisin) ; marques : « spécialisé ».
- `580e6c92` « maintenance » -> « maintenance » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « technique ».
- `b8034f58` « méthode » -> « technique » ; A / B : non (autre_sens_du_mot_anglais) / non (sens_voisin) ; marques : « technique ».
- `6b26170c` « radiation » -> « radiation » ; A / B : oui / non (autre_sens_du_mot_anglais) ; marques : « spécialisé ».
- `68f99192` « tubercule » -> « tubercle » ; A / B : oui / non (sens_voisin) ; marques : « spécialisé ».

**reste : aucun des thèmes ci-dessus** (1)

- `79ab21fd` « feuillage » -> « foliage » ; A / B : oui / non (sens_voisin).

## 6. Casse (repère tiré de la feuille, indépendant des justifications)

Pour chaque élément, on compare le **mot anglais** de la traduction aux **lemmes anglais du synset visé**, casse comprise. **Casse inverse** : le mot anglais commence par une majuscule alors que le lemme du synset qui lui correspond est en minuscules (par exemple « Pride » face au synset « pride »). Le repère ne dit pas quelle réponse est juste.

| catégorie | éléments | concordance complète | oui / oui | non / non (même motif) | désaccords de réponse | motifs différents | dont à adjudiquer (%) |
|---|---:|---:|---:|---:|---:|---:|---:|
| mot anglais identique à un lemme du synset, casse comprise | 542 | 488 | 338 | 150 | 35 | 19 | 10,0 |
| casse inverse : mot anglais à majuscule initiale, lemme du synset en minuscules | 22 | 15 | 3 | 12 | 1 | 6 | 31,8 |
| mot anglais en minuscules, lemme du synset à majuscule | 49 | 47 | 0 | 47 | 0 | 2 | 4,1 |

Casse inverse (22 éléments) : réponses (A / B) : non/non 18 ; oui/oui 3 ; oui/non 1.
Parmi eux, à adjudiquer : 7. Mot français à majuscule : 12 ; mot français en minuscules : 10 (le mot anglais est à majuscule dans tous les cas).

| élément | mot français : majuscule ? | A / B | à adjudiquer |
|---|---|---|---|
| `e546585b` « Alsacien / alsacien » -> « Alsatian » | oui | non (autre_sens_du_mot_anglais) / non (autre_casse) | oui |
| `f2797b07` « Angle » -> « Angle » | oui | non (autre_casse) / non (autre_sens_du_mot_anglais) | oui |
| `8581f12a` « av » -> « Ab » | non | non (autre_casse) / non (autre_casse) | non |
| `02ca7df0` « EDGE » -> « EDGE » | oui | non (autre_casse) / non (autre_casse) | non |
| `17395d41` « Géant » -> « Giant » | oui | oui / non (autre_casse) | oui |
| `eee29b44` « hémisphère est » -> « Eastern Hemisphere » | non | oui / oui | non |
| `04c04e47` « ladino » -> « Ladino » | non | non (autre_casse) / non (autre_casse) | non |
| `fc35e6f9` « mars » -> « March » | non | non (autre_sens_du_mot_anglais) / non (autre_casse) | oui |
| `374362a2` « Nord-Est » -> « Northeast » | oui | oui / oui | non |
| `99403c09` « PAT » -> « PAT » | oui | non (autre_casse) / non (autre_casse) | non |
| `20233da0` « Polonais » -> « Pole » | oui | non (autre_sens_du_mot_anglais) / non (autre_casse) | oui |
| `8d5568a7` « Polonais » -> « Pole » | oui | non (autre_casse) / non (autre_casse) | non |
| `c65e2670` « Polonais » -> « Pole » | oui | non (autre_casse) / non (autre_casse) | non |
| `bf9855bf` « pride » -> « Pride » | non | non (autre_sens_du_mot_anglais) / non (autre_casse) | oui |
| `fca8fc92` « pride » -> « Pride » | non | non (autre_sens_du_mot_anglais) / non (autre_casse) | oui |
| `2c8a80f4` « pêche » -> « Fish » | non | non (autre_casse) / non (autre_casse) | non |
| `dd2c59a9` « pêche » -> « Fish » | non | non (autre_casse) / non (autre_casse) | non |
| `7470305b` « Romain / romain » -> « Roman » | oui | oui / oui | non |
| `1fb3117e` « sol » -> « G » | non | non (autre_casse) / non (autre_casse) | non |
| `f0c4165b` « sonorisation » -> « PA » | non | non (autre_casse) / non (autre_casse) | non |
| `49e4f3db` « T » -> « T » | oui | non (autre_casse) / non (autre_casse) | non |
| `b5fdb38a` « Épiphanie » -> « Epiphany » | oui | non (autre_casse) / non (autre_casse) | non |

Repère croisé : des 73 éléments dont une justification parle de casse, de majuscule ou de minuscule, 9 sont à adjudiquer et 64 concordent ; 22 d'entre eux sont dans la catégorie « casse inverse » ci-dessus.
Casse inverse sans désaccord (même réponse et même motif) : `02ca7df0` (non (autre_casse) / non (autre_casse)), `04c04e47` (non (autre_casse) / non (autre_casse)), `1fb3117e` (non (autre_casse) / non (autre_casse)), `2c8a80f4` (non (autre_casse) / non (autre_casse)), `374362a2` (oui / oui), `49e4f3db` (non (autre_casse) / non (autre_casse)), `7470305b` (oui / oui), `8581f12a` (non (autre_casse) / non (autre_casse)), `8d5568a7` (non (autre_casse) / non (autre_casse)), `99403c09` (non (autre_casse) / non (autre_casse)), `b5fdb38a` (non (autre_casse) / non (autre_casse)), `c65e2670` (non (autre_casse) / non (autre_casse)), `dd2c59a9` (non (autre_casse) / non (autre_casse)), `eee29b44` (oui / oui), `f0c4165b` (non (autre_casse) / non (autre_casse)).

## 7. Indication jointe contre synset (repère tiré de la feuille)

L'indication jointe accompagne la traduction ; elle peut viser un autre sens du mot français que le synset visé. Le repère ci-dessous est la seule présence d'une indication (colonne de la feuille) ; la mention « indication » dans une justification est comptée au § 5 (thème « indication jointe citée »).

| groupe | éléments | à adjudiquer | % | réponse oui de A (%) | réponse oui de B (%) |
|---|---:|---:|---:|---:|---:|
| aucune indication | 268 | 21 | 7,8 | 63,1 | 61,2 |
| une indication | 264 | 29 | 11,0 | 58,0 | 51,1 |
| deux indications ou plus | 81 | 13 | 16,0 | 63,0 | 56,8 |

Justifications qui citent l'indication (marque « indication ») : 14 éléments sur 613, dont 7 à adjudiquer ; parmi ceux-là, A / B : oui/oui 7 ; oui/non 7.
Parmi les 7 éléments à adjudiquer qui citent l'indication : `e8c9f679` « abime » -> « gulf », `f9395213` « angle » -> « angle », `af9129ed` « gorge » -> « gorge », `e0f9bc8a` « gouffre » -> « pit », `f1ca76e2` « rachat » -> « redemption », `6b26170c` « radiation » -> « radiation », `64b031ae` « répertoire » -> « directory ».

## 8. Propre et figuré (marques dans les justifications)

Marques : « propre et figuré », « sens propre », « figuré », « figurée », « étendu », « par extension ». Sur les 613 éléments, 44 ont une justification qui en contient une ; 13 sont à adjudiquer (29,5 %) ; hors de ce thème, 50 sur 569 (8,8 %) sont à adjudiquer.
Parmi les 44 éléments repérés : A / B : non/non 25 ; oui/oui 12 ; oui/non 6 ; non/oui 1.
Éléments repérés et à adjudiquer :
- `e8c9f679` « abime » -> « gulf » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `f9395213` « angle » -> « angle » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `e40e018d` « cime » -> « peak » ; A / B : non (sens_voisin) / oui ; marques : « sens propre », « figuré ».
- `e0f9bc8a` « gouffre » -> « pit » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « sens propre », « figuré », « figurée ».
- `c763c9a0` « heures supplémentaires » -> « overtime » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « étendu ».
- `16b42516` « main » -> « hand » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « étendu ».
- `e5e4ebdd` « nom » -> « name » ; A / B : oui / non (sens_voisin) ; marques : « étendu ».
- `a8851d24` « piège » -> « trap » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « figuré », « figurée », « par extension ».
- `a6b0e413` « pyramide » -> « pyramid » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « étendu ».
- `f1ca76e2` « rachat » -> « redemption » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `c64f6e93` « support » -> « base » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « sens propre », « figuré ».
- `76fa78ea` « tare » -> « flaw » ; A / B : oui / non (sens_voisin) ; marques : « propre et figuré », « figuré ».
- `5e826d9d` « trou » -> « hole » ; A / B : non (sens_voisin) / non (autre_sens_du_mot_anglais) ; marques : « figuré ».

## 9. Les 63 éléments (réponses de A et de B ; thèmes)

| élément | A / B | thèmes |
|---|---|---|
| `e8c9f679` « abime » -> « gulf » | oui / non (sens_voisin) | indication jointe citée ; propre et figuré, sens étendu ; une relation est nommée (mot « relation ») |
| `8f4fcba3` « actualité » -> « news » | oui / non (sens_voisin) | plus général, plus particulier, plus précis |
| `3e8bb3e6` « agitateur » -> « stirrer » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) ; plus général, plus particulier, plus précis |
| `e546585b` « Alsacien / alsacien » -> « Alsatian » | non (autre_sens_du_mot_anglais) / non (autre_casse) | deux lectures déclarées ; casse (majuscule, minuscule) |
| `f2797b07` « Angle » -> « Angle » | non (autre_casse) / non (autre_sens_du_mot_anglais) | casse (majuscule, minuscule) |
| `f9395213` « angle » -> « angle » | oui / non (sens_voisin) | indication jointe citée ; le français a aussi le sens du synset (affirmé dans une justification) ; propre et figuré, sens étendu ; une relation est nommée (mot « relation ») |
| `867608a7` « axe » -> « axis » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; une relation est nommée (mot « relation ») |
| `5fe03ff1` « bois » -> « timber » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) |
| `f6ec5d13` « carré » -> « square » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; une relation est nommée (mot « relation ») |
| `31d839b0` « charge » -> « charge » | oui / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) |
| `e40e018d` « cime » -> « peak » | non (sens_voisin) / oui | propre et figuré, sens étendu |
| `598eb7ad` « colle » -> « paste » | oui / non (sens_voisin) | plus général, plus particulier, plus précis |
| `3673be53` « consommation » -> « drink » | non (autre_sens_du_mot_anglais) / non (sens_voisin) | plus général, plus particulier, plus précis |
| `95c2de1d` « contretemps » -> « contretemps » | non (autre_sens_du_mot_anglais) / non (sens_voisin) | plus général, plus particulier, plus précis ; « sans relation nommable » ou « sans rapport » |
| `f8ebae90` « couverture » -> « cover » | oui / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) |
| `7b974a96` « cuneus » -> « cuneus » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | plus général, plus particulier, plus précis ; sens spécialisé, technique ou rare |
| `832f2ddf` « câble » -> « cable » | oui / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) ; sens spécialisé, technique ou rare |
| `33ed0db1` « céramique » -> « ceramic » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; une relation est nommée (mot « relation ») |
| `5d737de3` « doric » -> « Doric » | oui / indecidable | sens spécialisé, technique ou rare |
| `75aaafbf` « découpe » -> « cutting » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | plus général, plus particulier, plus précis ; action, agent, résultat, cause, effet |
| `3686f2e3` « embarras » -> « embarrassment » | oui / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) |
| `bc02b868` « enquête » -> « enquiry » | non (sens_voisin) / oui | plus général, plus particulier, plus précis |
| `cdae3acb` « exil » -> « exile » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » |
| `79ab21fd` « feuillage » -> « foliage » | oui / non (sens_voisin) | reste |
| `ef6b4451` « forme » -> « form » | oui / non (sens_voisin) | plus général, plus particulier, plus précis ; sens spécialisé, technique ou rare |
| `0db693c7` « gemme » -> « gem » | oui / non (sens_voisin) | plus général, plus particulier, plus précis |
| `af9129ed` « gorge » -> « gorge » | oui / non (autre_sens_du_mot_anglais) | indication jointe citée ; le français a aussi le sens du synset (affirmé dans une justification) ; deux lectures déclarées |
| `e0f9bc8a` « gouffre » -> « pit » | oui / non (sens_voisin) | indication jointe citée ; propre et figuré, sens étendu ; une relation est nommée (mot « relation ») |
| `17395d41` « Géant » -> « Giant » | oui / non (autre_casse) | casse (majuscule, minuscule) |
| `c763c9a0` « heures supplémentaires » -> « overtime » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | propre et figuré, sens étendu ; une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » |
| `16b42516` « main » -> « hand » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) ; propre et figuré, sens étendu |
| `580e6c92` « maintenance » -> « maintenance » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » ; sens spécialisé, technique ou rare |
| `fc35e6f9` « mars » -> « March » | non (autre_sens_du_mot_anglais) / non (autre_casse) | deux lectures déclarées ; casse (majuscule, minuscule) |
| `18b7f835` « merde » -> « garbage » | non (sens_voisin) / oui | plus général, plus particulier, plus précis |
| `b8034f58` « méthode » -> « technique » | non (autre_sens_du_mot_anglais) / non (sens_voisin) | action, agent, résultat, cause, effet ; une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » ; sens spécialisé, technique ou rare |
| `e3e4995e` « météo » -> « meteorology » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; une relation est nommée (mot « relation ») |
| `e5e4ebdd` « nom » -> « name » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; deux lectures déclarées ; propre et figuré, sens étendu |
| `8299894d` « nouvelle lune » -> « new moon » | oui / non (sens_voisin) | plus général, plus particulier, plus précis |
| `a7b671ec` « noyau » -> « core » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | plus général, plus particulier, plus précis |
| `4b502b38` « ordonnance » -> « order » | non (autre_casse) / non (autre_sens_du_mot_anglais) | casse (majuscule, minuscule) ; « sans relation nommable » ou « sans rapport » |
| `632cdf30` « patriarcat » -> « patriarchate » | oui / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) ; deux lectures déclarées |
| `a8851d24` « piège » -> « trap » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | propre et figuré, sens étendu |
| `20233da0` « Polonais » -> « Pole » | non (autre_sens_du_mot_anglais) / non (autre_casse) | deux lectures déclarées ; casse (majuscule, minuscule) |
| `56c85c57` « poule » -> « hen » | non (sens_voisin) / oui | plus général, plus particulier, plus précis |
| `bf9855bf` « pride » -> « Pride » | non (autre_sens_du_mot_anglais) / non (autre_casse) | casse (majuscule, minuscule) |
| `fca8fc92` « pride » -> « Pride » | non (autre_sens_du_mot_anglais) / non (autre_casse) | casse (majuscule, minuscule) |
| `a6b0e413` « pyramide » -> « pyramid » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | propre et figuré, sens étendu |
| `f1ca76e2` « rachat » -> « redemption » | oui / non (sens_voisin) | indication jointe citée ; le français a aussi le sens du synset (affirmé dans une justification) ; propre et figuré, sens étendu ; une relation est nommée (mot « relation ») |
| `6b26170c` « radiation » -> « radiation » | oui / non (autre_sens_du_mot_anglais) | indication jointe citée ; « sans relation nommable » ou « sans rapport » ; sens spécialisé, technique ou rare |
| `48ecfffc` « rang » -> « ranking » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; plus général, plus particulier, plus précis ; une relation est nommée (mot « relation ») |
| `a53ada3f` « remarque » -> « comment » | oui / non (sens_voisin) | plus général, plus particulier, plus précis |
| `64b031ae` « répertoire » -> « directory » | oui / non (sens_voisin) | indication jointe citée ; le français a aussi le sens du synset (affirmé dans une justification) |
| `f795e4c6` « sabbat » -> « sabbath » | non (autre_casse) / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) ; deux lectures déclarées ; casse (majuscule, minuscule) |
| `d0855b12` « simulation » -> « simulation » | oui / non (sens_voisin) | action, agent, résultat, cause, effet ; une relation est nommée (mot « relation ») |
| `f247c6af` « sol » -> « sol » | oui / non (autre_sens_du_mot_anglais) | le français a aussi le sens du synset (affirmé dans une justification) |
| `d6be0a52` « stand » -> « stand » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | plus général, plus particulier, plus précis |
| `c64f6e93` « support » -> « base » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | propre et figuré, sens étendu ; une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » |
| `76fa78ea` « tare » -> « flaw » | oui / non (sens_voisin) | propre et figuré, sens étendu ; une relation est nommée (mot « relation ») |
| `e8e69519` « taux » -> « rate » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » |
| `62baa4f8` « transfert » -> « transfer » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | action, agent, résultat, cause, effet ; une relation est nommée (mot « relation ») |
| `5e826d9d` « trou » -> « hole » | non (sens_voisin) / non (autre_sens_du_mot_anglais) | propre et figuré, sens étendu ; une relation est nommée (mot « relation ») ; « sans relation nommable » ou « sans rapport » |
| `68f99192` « tubercule » -> « tubercle » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; plus général, plus particulier, plus précis ; sens spécialisé, technique ou rare |
| `85549087` « échantillonnage » -> « sampling » | oui / non (sens_voisin) | le français a aussi le sens du synset (affirmé dans une justification) ; action, agent, résultat, cause, effet ; une relation est nommée (mot « relation ») |

## 10. Limites

- Aucun incident d'isolation déclaré n'est consigné dans les fichiers lus ; s'il y en a, l'orchestrateur les ajoute.
- Le κ dépend de la prévalence de `oui` (60,8 % des réponses de A, 56,3 % de celles de B) : il n'est pas comparable à celui de P1 ou de P2a sans précaution. Le désaccord de réponse est très asymétrique (31 fois A `oui` et B `non`, 4 fois l'inverse) : c'est un fait de mesure, qui ne dit pas laquelle des deux réponses est la bonne.
- Les thèmes sont des marques de surface : une justification peut parler de casse sans que la casse fasse le désaccord, ou ne pas employer le mot. D'autres lectures sont possibles ; les marques sont données pour qu'on puisse les contester. Rien ici ne dit la justesse des réponses.
- Le repère « casse inverse » compare des chaînes de caractères (mot anglais, lemmes du synset) ; il ne tient compte ni des lemmes qui diffèrent par la forme, ni de la casse du mot français.
