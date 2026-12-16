# Accord des deux annotateurs sur la campagne P2a (descriptif, avant adjudication)

Sources : `campagne_p2a/reponses/p2a_A.json` et `p2a_B.json` (687 réponses chacune, fusionnées par `scripts/19_lots_p2a.py` avec contrôles), feuilles `feuilles/p2a_A.json|md` et `p2a_B.json|md` pour les éléments. La clé `cle/` n'est pas ouverte : ce document ne parle ni de strate ni de source. **Ce document ne contient aucun taux d'erreur de K** : les étiquettes finales ne sont connues qu'après l'adjudication. Il ne doit pas être remis à l'adjudicateur. Aucune réponse n'est modifiée. Le regroupement par thème (§ 5) se fait d'après les justifications des deux annotateurs, sans juger qui a raison.

## 1. Accord global

- Réponse identique : **645 sur 687** (93,9 %, Wilson à 95 % : 91,8 à 95,4) ; κ de Cohen (`kappa` de `04_estimateur.py`, trois étiquettes oui / non / indecidable) **0,764**.
- Réponses : A, 576 oui, 105 non, 6 indecidable ; B, 591 oui, 89 non, 7 indecidable.
- Désaccords de réponse : **42**, dont 9 (A oui, B non) et 26 (A non, B oui) ; sur ces deux sens seulement (35), test des signes bilatéral exact : p = 0,0060. Les 7 autres mettent en jeu `indecidable` (voir § 4).
- Motifs : sur 78 « non » communs, **76 identiques** (97,4 %) ; 2 différents (voir § 3).
- Éléments à adjudiquer : **44** (42 réponses différentes + 2 motifs différents), soit 6,4 % des 687 unités. Le plan supposait environ 15 % de désaccords (hypothèse non mesurée) : la mesure est 6,4 %.
- Justifications : A 7,0 mots en moyenne (maximum 24), B 7,6 (maximum 27) ; 0 justifications de A et 0 de B dépassent 30 mots. « doute » figure dans 155 justifications de A (22,6 %) et 130 de B (18,9 %) ; parmi les 44 éléments à adjudiquer, 36 (A) et 34 (B).
- Accord par lot de la feuille (nombre d'accords ; lots de 115, 115, 115, 114, 114, 114) : ordre A, 109, 108, 107, 106, 110, 105 ; ordre B, 107, 107, 110, 108, 109, 104. Les deux ordres couvrent les mêmes éléments dans des lots différents.

## 2. Matrice des réponses (lignes : A ; colonnes : B)

| A \ B | oui | non | indecidable | total A |
|---|---:|---:|---:|---:|
| oui | 564 | 9 | 3 | 576 |
| non | 26 | 78 | 1 | 105 |
| indecidable | 1 | 2 | 3 | 6 |
| total B | 591 | 89 | 7 | 687 |

Diagonale : 564 + 78 + 3 = 645. Hors diagonale : 42.

## 3. Motifs

- Motifs employés (A / B) : `sans_rapport` 7 / 5 ; `sens_voisin` 97 / 79 ; `autre_categorie` 0 / 1 ; `forme_fautive` 0 / 1 ; `autre` 1 / 3.
- Sur les 78 « non » communs : `sens_voisin` 70 ; `sans_rapport` 5 ; `autre` 1 (motifs identiques).
- Motifs différents (2) : `6052d7f4` « épiscopal » -> « episcopalian », A `sens_voisin` contre B `autre_categorie` ; `76744488` « mèche » -> « ploy », A `sans_rapport` contre B `sens_voisin`.
- Quand un seul des deux dit « non » (38 éléments), le motif donné est : A `sens_voisin` 26 ; A `sans_rapport` 1 ; B `sens_voisin` 8 ; B `autre` 2 ; B `forme_fautive` 1.

## 4. Indécidables

- A : 6 ; B : 7 ; **les deux** : 3 (`5005f393` « ab » -> « Ab », `9b3b4073` « ab » -> « ab », `b562796a` « Lab » -> « Lab »).
- Un seul des deux : 7 éléments (désaccords), listés au § 6 ; avec `oui` 4, avec `non` 3.
  - `5005f393` « ab » -> « Ab » : A : « Je ne connais pas le mot français « ab » comme nom ; sens inconnu, peut-être mois hébraïque. » ; B : « Sens du mot français 'ab' inconnu ; 'Ab' (mois hébraïque, etc.) est une forme à majuscule distincte. ».
  - `9b3b4073` « ab » -> « ab » : A : « Je ne connais pas « ab » comme nom français (abdo ?) ; sens non identifiable, donc pile ou face. » ; B : « Ab est trop rare ou ambigu : mois hébraïque (français) ou abdominal (anglais familier) ; je ne sais pas quel sens est visé ni s'ils se correspondent. ».
  - `b562796a` « Lab » -> « Lab » : A : « Je ne sais pas ce que désigne « Lab » en français (Labour, abréviation ?) ; impossible de juger. » ; B : « Sens du mot français 'Lab' (sigle ou nom propre) incertain ; je ne peux pas juger. ».

## 5. Désaccords par thème (d'après les justifications)

Chaque élément à adjudiquer est rangé dans **tous** les thèmes que ses justifications nomment (un élément peut figurer dans plusieurs thèmes ; les effectifs ne s'additionnent donc pas). L'affectation est faite à la lecture, mais chaque rattachement est **vérifié mécaniquement** : une marque (mot ou groupe de mots) doit figurer dans l'une des deux justifications (colonne « marque »). Les six premiers thèmes sont ceux de la demande ; les deux suivants apparaissent dans les justifications et sont ajoutés ; le dernier groupe est le reste. Aucun jugement sur la justesse d'un avis. Les éléments sont désignés par l'identifiant de la feuille P2a.

| thème | éléments | dont réponses différentes | dont motifs différents |
|---|---:|---:|---:|
| casse entre français et anglais | 6 | 6 | 0 |
| emprunts | 2 | 2 | 0 |
| genre (hero / heroine) | 1 | 1 | 0 |
| sigles et mots rares ou inconnus | 6 | 6 | 0 |
| faux amis | 2 | 2 | 0 |
| équivalent moins courant (usage, âge) | 11 | 11 | 0 |
| variété britannique ou américaine (hors liste de la spécification) | 5 | 5 | 0 |
| l'anglais traduit un autre mot français voisin (hors liste) | 3 | 2 | 1 |
| reste : aucun des thèmes ci-dessus | 16 | 15 | 1 |

Éléments rangés dans au moins un thème : 28 ; dans plusieurs : 8 ; dans aucun (reste) : 16 ; total 44.

**casse entre français et anglais** (6)

- `54eb478c` « doric » -> « Doric » ; A / B : indecidable / non (autre) ; marque : « majuscule ».
- `fab066a7` « Géant » -> « Giant » ; A / B : indecidable / oui ; marque : « majuscule ».
- `ad995f00` « hipparque » -> « hipparchus » ; A / B : indecidable / non (forme_fautive) ; marque : « minuscule ».
- `98ae6ce5` « pride » -> « Pride » ; A / B : oui / indecidable ; marque : « majuscule ».
- `f32659e3` « python » -> « Python » ; A / B : oui / non (autre) ; marque : « majuscule ».
- `012a5b9a` « pêche » -> « Fish » ; A / B : oui / non (sens_voisin) ; marque : « majuscule ».

**emprunts** (2)

- `89b318a9` « curate » -> « curate » ; A / B : oui / indecidable ; marque : « emprunt ».
- `98ae6ce5` « pride » -> « Pride » ; A / B : oui / indecidable ; marque : « anglicisme ».

**genre (hero / heroine)** (1)

- `242b13ce` « héroïne » -> « hero » ; A / B : non (sens_voisin) / oui ; marque : « forme masculine ».

**sigles et mots rares ou inconnus** (6)

- `89b318a9` « curate » -> « curate » ; A / B : oui / indecidable ; marque : « rare ».
- `54eb478c` « doric » -> « Doric » ; A / B : indecidable / non (autre) ; marque : « inconnu ».
- `fab066a7` « Géant » -> « Giant » ; A / B : indecidable / oui ; marque : « inconnu ».
- `ad995f00` « hipparque » -> « hipparchus » ; A / B : indecidable / non (forme_fautive) ; marque : « je ne sais pas ».
- `cf170a32` « Mat » -> « AB » ; A / B : non (sans_rapport) / indecidable ; marque : « sigle ».
- `428c4008` « PAT » -> « PAT » ; A / B : oui / indecidable ; marque : « sigle ».

**faux amis** (2)

- `2aeec1b0` « aménité » -> « amenity » ; A / B : non (sens_voisin) / oui ; marque : « faux ami ».
- `9525ae02` « plume » -> « plume » ; A / B : non (sens_voisin) / oui ; marque : « faux ami ».

**équivalent moins courant (usage, âge)** (11)

- `2aeec1b0` « aménité » -> « amenity » ; A / B : non (sens_voisin) / oui ; marque : « vieilli ».
- `f849649f` « camarade » -> « fellow » ; A / B : non (sens_voisin) / oui ; marque : « archaïque ».
- `3d1abdb6` « combinaison » -> « petticoat » ; A / B : non (sens_voisin) / oui ; marque : « vieilli ».
- `318276ac` « concordance » -> « concord » ; A / B : non (sens_voisin) / oui ; marque : « plus rare ».
- `91d37728` « directeur » -> « administrator » ; A / B : non (sens_voisin) / oui ; marque : « plus usuels ».
- `991da2e9` « ennui » -> « lassitude » ; A / B : oui / non (sens_voisin) ; marque : « vieilli ».
- `74b5884b` « fuite » -> « run » ; A / B : non (sens_voisin) / oui ; marque : « plus usuel ».
- `ebe5ebdd` « gros bonnet » -> « big deal » ; A / B : non (sens_voisin) / oui ; marque : « moins courant ».
- `beaa678f` « platine » -> « platter » ; A / B : oui / non (sens_voisin) ; marque : « usuel ».
- `9525ae02` « plume » -> « plume » ; A / B : non (sens_voisin) / oui ; marque : « plus courant ».
- `00fa741c` « puissance » -> « force » ; A / B : non (sens_voisin) / oui ; marque : « plus courant ».

**variété britannique ou américaine (hors liste de la spécification)** (5)

- `97a4206b` « apothicaire » -> « chemist » ; A / B : non (sens_voisin) / oui ; marque : « britannique ».
- `9f18ca5f` « bassine » -> « dishpan » ; A / B : oui / non (sens_voisin) ; marque : « américain ».
- `a272b1d1` « potager » -> « garden » ; A / B : non (sens_voisin) / oui ; marque : « américain ».
- `ce8dee20` « semestre » -> « term » ; A / B : non (sens_voisin) / oui ; marque : « britannique ».
- `d2b29637` « sous-vêtement » -> « pants » ; A / B : oui / non (sens_voisin) ; marque : « britannique ».

**l'anglais traduit un autre mot français voisin (hors liste)** (3)

- `91d37728` « directeur » -> « administrator » ; A / B : non (sens_voisin) / oui ; marque : « traduit administrateur ».
- `3b11bfa3` « donnée » -> « premise » ; A / B : non (sens_voisin) / oui ; marque : « traduit prémisse ».
- `6052d7f4` « épiscopal » -> « episcopalian » ; A / B : non (sens_voisin) / non (autre_categorie) ; marque : « traduit épiscopalien ».

**reste : aucun des thèmes ci-dessus** (16)

- `2c7a11bd` « allumeuse » -> « flirt » ; A / B : non (sens_voisin) / oui.
- `36e996bd` « arrondi » -> « roundness » ; A / B : non (sens_voisin) / oui.
- `7c248555` « atmosphère » -> « air » ; A / B : non (sens_voisin) / oui.
- `44774f77` « attitude » -> « position » ; A / B : non (sens_voisin) / oui.
- `92987807` « bassine » -> « tub » ; A / B : non (sens_voisin) / oui.
- `df7edabe` « casse-pied » -> « gadfly » ; A / B : non (sens_voisin) / oui.
- `a8ed8197` « couvre-lit » -> « quilt » ; A / B : non (sens_voisin) / oui.
- `f43c7621` « effort » -> « load » ; A / B : oui / non (sens_voisin).
- `527c1e88` « fervent » -> « admirer » ; A / B : non (sens_voisin) / oui.
- `905d4a4c` « histoire » -> « account » ; A / B : non (sens_voisin) / oui.
- `cf946f20` « jeu » -> « looseness » ; A / B : non (sens_voisin) / oui.
- `3814d603` « malchance » -> « adversity » ; A / B : oui / non (sens_voisin).
- `76744488` « mèche » -> « ploy » ; A / B : non (sans_rapport) / non (sens_voisin).
- `3a5d919c` « méfait » -> « malfeasance » ; A / B : non (sens_voisin) / oui.
- `e6227026` « pie » -> « loudmouth » ; A / B : non (sens_voisin) / oui.
- `718a44d1` « terme » -> « expression » ; A / B : oui / non (sens_voisin).

## 6. Les 44 éléments (réponses de A et de B ; thèmes)

| élément | A / B | thèmes |
|---|---|---|
| `2c7a11bd` « allumeuse » -> « flirt » | non (sens_voisin) / oui | reste |
| `2aeec1b0` « aménité » -> « amenity » | non (sens_voisin) / oui | faux amis ; équivalent moins courant (usage, âge) |
| `97a4206b` « apothicaire » -> « chemist » | non (sens_voisin) / oui | variété britannique ou américaine (hors liste de la spécification) |
| `36e996bd` « arrondi » -> « roundness » | non (sens_voisin) / oui | reste |
| `7c248555` « atmosphère » -> « air » | non (sens_voisin) / oui | reste |
| `44774f77` « attitude » -> « position » | non (sens_voisin) / oui | reste |
| `92987807` « bassine » -> « tub » | non (sens_voisin) / oui | reste |
| `9f18ca5f` « bassine » -> « dishpan » | oui / non (sens_voisin) | variété britannique ou américaine (hors liste de la spécification) |
| `f849649f` « camarade » -> « fellow » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) |
| `df7edabe` « casse-pied » -> « gadfly » | non (sens_voisin) / oui | reste |
| `3d1abdb6` « combinaison » -> « petticoat » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) |
| `318276ac` « concordance » -> « concord » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) |
| `a8ed8197` « couvre-lit » -> « quilt » | non (sens_voisin) / oui | reste |
| `89b318a9` « curate » -> « curate » | oui / indecidable | emprunts ; sigles et mots rares ou inconnus |
| `91d37728` « directeur » -> « administrator » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) ; l'anglais traduit un autre mot français voisin (hors liste) |
| `3b11bfa3` « donnée » -> « premise » | non (sens_voisin) / oui | l'anglais traduit un autre mot français voisin (hors liste) |
| `54eb478c` « doric » -> « Doric » | indecidable / non (autre) | casse entre français et anglais ; sigles et mots rares ou inconnus |
| `f43c7621` « effort » -> « load » | oui / non (sens_voisin) | reste |
| `991da2e9` « ennui » -> « lassitude » | oui / non (sens_voisin) | équivalent moins courant (usage, âge) |
| `527c1e88` « fervent » -> « admirer » | non (sens_voisin) / oui | reste |
| `74b5884b` « fuite » -> « run » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) |
| `ebe5ebdd` « gros bonnet » -> « big deal » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) |
| `fab066a7` « Géant » -> « Giant » | indecidable / oui | casse entre français et anglais ; sigles et mots rares ou inconnus |
| `ad995f00` « hipparque » -> « hipparchus » | indecidable / non (forme_fautive) | casse entre français et anglais ; sigles et mots rares ou inconnus |
| `905d4a4c` « histoire » -> « account » | non (sens_voisin) / oui | reste |
| `242b13ce` « héroïne » -> « hero » | non (sens_voisin) / oui | genre (hero / heroine) |
| `cf946f20` « jeu » -> « looseness » | non (sens_voisin) / oui | reste |
| `3814d603` « malchance » -> « adversity » | oui / non (sens_voisin) | reste |
| `cf170a32` « Mat » -> « AB » | non (sans_rapport) / indecidable | sigles et mots rares ou inconnus |
| `76744488` « mèche » -> « ploy » | non (sans_rapport) / non (sens_voisin) | reste |
| `3a5d919c` « méfait » -> « malfeasance » | non (sens_voisin) / oui | reste |
| `428c4008` « PAT » -> « PAT » | oui / indecidable | sigles et mots rares ou inconnus |
| `e6227026` « pie » -> « loudmouth » | non (sens_voisin) / oui | reste |
| `beaa678f` « platine » -> « platter » | oui / non (sens_voisin) | équivalent moins courant (usage, âge) |
| `9525ae02` « plume » -> « plume » | non (sens_voisin) / oui | faux amis ; équivalent moins courant (usage, âge) |
| `a272b1d1` « potager » -> « garden » | non (sens_voisin) / oui | variété britannique ou américaine (hors liste de la spécification) |
| `98ae6ce5` « pride » -> « Pride » | oui / indecidable | casse entre français et anglais ; emprunts |
| `00fa741c` « puissance » -> « force » | non (sens_voisin) / oui | équivalent moins courant (usage, âge) |
| `f32659e3` « python » -> « Python » | oui / non (autre) | casse entre français et anglais |
| `012a5b9a` « pêche » -> « Fish » | oui / non (sens_voisin) | casse entre français et anglais |
| `ce8dee20` « semestre » -> « term » | non (sens_voisin) / oui | variété britannique ou américaine (hors liste de la spécification) |
| `d2b29637` « sous-vêtement » -> « pants » | oui / non (sens_voisin) | variété britannique ou américaine (hors liste de la spécification) |
| `718a44d1` « terme » -> « expression » | oui / non (sens_voisin) | reste |
| `6052d7f4` « épiscopal » -> « episcopalian » | non (sens_voisin) / non (autre_categorie) | l'anglais traduit un autre mot français voisin (hors liste) |

## 7. Limites

- Aucun incident d'isolation déclaré n'est consigné dans les fichiers lus ; s'il y en a, l'orchestrateur les ajoute.
- Le κ dépend de la prévalence de `oui` (83,8 % des réponses de A) : il n'est pas comparable à celui de P1 sans précaution.
- Le regroupement par thème est une lecture des justifications : d'autres lectures sont possibles, et les marques sont données pour qu'on puisse la contester. Il ne dit rien de la justesse des réponses.
