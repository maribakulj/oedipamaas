# Bilan de l'arbitre A4 : lot 04, partition de développement (vague 2)

Rôle : arbitre `A4`. Guide v2.1 ; GUIDE_ADJUDICATION § 4 à § 6 ; décisions O-1 à O-12 de l'orchestrateur ; errata
E-1 à E-7. Le journal `journal_regles_dev.md` (R-1 à R-18) est figé (O-12) et n'a pas été écrit.

Ce bilan décrit les fichiers suivants, sous `arbitrage/lot_04/` :

| fichier | contenu |
|---|---|
| `decisions/<notation>_<langue>.json` | 42 décisions, au schéma decision-arbitre/2 |
| `adjugees/<id>.json` | 42 fiches adjugées : annotateur `adjudication`, valides au schéma, au § 10 et à R-F1, avec une q_ref engendrée depuis Φ |
| `regles_proposees.md` | les règles A4-1 et A4-2 |
| `premiere/` | les lectures premières, scellées et inchangées ; leur empreinte (SCELLE_PREMIERE.sha256) est citée dans chaque décision |

## 1. Résultat

- 42 unités adjugées sur 42, aucune laissée sans décision ; 72 points décidés.
- Chaque point retient une écriture : X, Y, la lecture première, une nouvelle, ou les deux (intrinsèque). Aucune valeur n'est
  retenue par défaut.
- Validation par script dans le brouillon :
  - fiches adjugées : 42/42 ;
  - décisions : 42/42 (schéma, empreintes, chemins, éléments cités, règles connues) ;
  - contre-épreuve : deux fiches altérées sont rejetées.

## 2. Classements

| classement | points | dont en | dont fr |
|---|---|---|---|
| erreur_annotation | 50 | 21 | 29 |
| erreur_des_deux | 9 | 7 | 2 |
| desaccord_de_forme | 12 | 3 | 9 |
| intrinseque | 1 | 1 | 0 |
| lecture_ajoutee | 0 | 0 | 0 |
| **total** | **72** | 32 | 40 |

Fiche fautive :
- `erreur_annotation` : 25 de X, 25 de Y ;
- `erreur_des_deux` : 9, qui comptent chacun pour X et pour Y.

Les fiches restent anonymes : la levée de l'anonymat appartient au script de l'orchestrateur.

Il y a 11 points de sorte (O-5, O-8). Chacun est écrit `lN.phi` avec la mention « point de sorte » dans la décision et le
motif. Trois unités ont une ambiguïté intrinsèque dans la fiche adjugée :
- 73DD652 et 71P133 : les deux fiches s'accordaient sur cette ambiguïté ;
- 73B3 : la décision la retient.

## 3. Ventilation O-11

| classement | texte du guide seul | règle du journal (`regles` non vide) | règle proposée A4 (citée au motif) |
|---|---|---|---|
| erreur_annotation | 37 | 9 | 4 |
| erreur_des_deux | 8 | 1 | 0 |
| desaccord_de_forme | 11 | 1 | 0 |
| intrinseque | 1 | 0 | 0 |

Règles du journal appliquées :

| règle | points |
|---|---|
| R-3 | 5 |
| R-4 | 2 |
| R-7 | 1 |
| R-9 | 1 |
| R-15 | 1 |
| R-1 | 1 (forme) |

Règles proposées A4 :
- A4-1 : 47F, deux points ;
- A4-2 : 71F311 et 46C5131.

**Écart de schéma.** Le motif `^R-[1-9][0-9]*$` des items de `regles` (et de `regles_creees`) refuse un identifiant
`A4-n`. La consigne demande pourtant de citer ces règles dans `regles`. Voici ce qui a été fait :
- `regles` ne contient que des R-n ;
- la règle A4-n est nommée dans le motif ;
- les points concernés sont comptés ci-dessus « avec règle » (colonne A4) ;
- `regles_creees` est vide.

Après la fusion au journal, les décisions pourront citer le numéro R-n que l'orchestrateur leur donnera. C'est une
décision de l'orchestrateur.

## 4. Accords rouverts (O-9), comptés à part

| unité | point | fondement | classement |
|---|---|---|---|
| 92N1 (en) | constructions : le D1 de synonymes retiré (chaîne d'appositions) | O-4 (non conforme R-F1) et R-15 | erreur_des_deux (première) |
| 12A755 (en) | point de sorte « duties » : concept | texte explicite 5.13 (aspect d'un thème) | erreur_des_deux (première) |
| 48C5155 (en) | point de sorte « implements », « painter » : concept | texte explicite 5.13 | erreur_des_deux (première) |
| 71W64(Job 41) (en) | point de sorte Dieu, Job : concept | texte explicite 5.13 | erreur_des_deux (nouvelle) |
| 96B71 (fr) | point de sorte « Latium » : concept | texte explicite 5.13 | erreur_des_deux (première) |

Ce sont 5 points rouverts, tirés d'unités déjà en désaccord (O-9) : ils ne mesurent pas la justesse des accords en
général. Le texte du 5.13 (« concept pour ce qui n'est pas figuré : l'aspect d'un thème ») est appliqué de la même façon
dans toutes les unités du lot qui ont un theme.

## 5. Accords contraires à une règle née après eux, non rouverts (O-10)

Ces accords sont gardés dans la fiche adjugée. Ils sont à réannoter en v2.2.

| unité | accord | règle |
|---|---|---|
| 31A26252 (fr) | figure héritée lex:figure, porteuse de « debout » et de la relation « sur » | R-3 (la relation part de l'événement si la figure n'est pas dite) |
| 92L314 (fr) | sorte entite de « nymphe(s) » | R-8 |
| 71P133 (fr) | rôle lieu de « jeter » pour la fournaise | R-3 |
| 71P133 (fr) | aucun distincts entre les Hébreux et les exécuteurs | R-17 |
| 11H(BERNARDINO)33 (fr) | fonction enumeration du D1 « renonçant aux biens terrestres, vie ascétique » | R-9 |
| 46C5131 (fr) | sorte individu du chemin, contenu de la demande | A4-2 (proposée) |
| 92L72168 (fr) | rôle lieu de « blesser » pour le genou | R-3 |

## 6. Ancrage

| mesure | valeur |
|---|---|
| points où la décision finale diffère de la lecture première | 18 sur 72 (25 %) ; ancrage 75 % |
| unités où `premiere_differe` est vrai | 23 sur 42 |
| accord de la lecture première avec X, sur les points en désaccord | 29 sur 72 |
| accord de la lecture première avec Y, sur les points en désaccord | 24 sur 72 |

Les 23 unités comptent celles où la fiche adjugée garde, contre la lecture première, un accord des deux fiches.

Ces mesures suivent les conventions suivantes :
- **Points de forme.** La lecture première est comptée d'accord avec la décision quand elle dit la même lecture.
- **Accord avec X ou Y.** Il est compté point par point. Sur un point rouvert ou en `erreur_des_deux`, la lecture
  première ne compte ni pour X ni pour Y, sauf à 71W64(Job 41), où X, Y et la première disaient tous individu.
- **Calcul.** Les surcharges de la règle par défaut sont dans le script `comptes.py` du brouillon.

Changements d'avis par rapport à la lecture première : chacun est dans `premiere_differe.pourquoi`. Les principaux :

| unité | changement |
|---|---|
| 47F | D13 et union restituée, au lieu d'éléments autre |
| 73B3 | ambiguïté intrinsèque du rattachement de « in the temple » |
| 46C285 | marquage, d'après le parent dans ses deux langues |
| 11Q21 | D5 et précision autre_entite |
| 23H321 | type lex:december_march |
| 11H(BERNARDINO)33 | énumération gardée |

## 7. Unités non décidées, signalements

**Unités non décidées.** Aucune.

**Signalements (sans erreur d'annotation), à reporter aux errata :**
- **73B3 (en), ddb3a703.** L'enfant 73B31 (« circumcision of the Christ-child by Mary ») n'a pas de prêtre : il
  contredit les deux lectures gardées. C'est un conflit de la feuille. Il ne tranche pas le rattachement et ne change pas
  Φ.
- **92L72168 (fr), 51184852.** Le parent français 92L7216 est fautif (« (histoire de) Chiron - attributs » ; en
  « suffering, misfortune of Chiron »). C'est un défaut de la ressource ; le marquage suit l'anglais. La fiche
  adjugée (d'après X) ne reprend pas ce libellé dans contexte_ancetres.

**Doutes de l'arbitre**, à examiner par l'orchestrateur :
1. **O-9 et O-10 à 92N1.** L'unité est venue par O-4, ce qui permet de la rouvrir (O-9). Sa correction applique
   pourtant R-15, née après l'accord, ce que O-10 interdit pour un accord ordinaire. L'unité est rouverte et comptée
   (§ 4).
2. **71P133, lecture 1.** « trois Hébreux » est écrit par un type (lex:hébreu), selon l'accord des fiches. Le 5.3
   (majuscule dans les deux langues, sans article indéfini) ferait de « Hébreux » un nom. L'accord n'est pas rouvert :
   le 5.3 vise un groupe nommé, non le compte de ses membres, et ce n'est pas un texte explicite pour ce cas.
3. **11Q21.** Le « Dans Φ » du 3.9 (précision autre_entite : deux référents et une relation lex:en) est préféré au 5.6
   (prière, nom d'action : un événement). Le D5 est relevé par les deux fiches, et c'est la construction qui fixe son
   écriture.
4. **46C285 (fr).** Le marquage s'appuie sur le parent dans les deux langues (« manoeuvre maritime » ; « ~ ship »).
5. **97A, 83(OVID…) et 97D.** La description de l'élément autre retenue est celle que le 5.6 donne mot pour mot. Dans
   mes notes, les deux premières unités retenaient d'abord Y ; je les ai révisées par cohérence avant d'écrire toute
   décision.

## 8. Écarts entre le validateur de l'arbitre et les fiches du paquet

Le validateur est `valider2.py`, dans le brouillon. Il ajoute au validateur du premier temps l'annotateur en paramètre
et un contrôle de fidélité : la q_ref doit être égale, à l'aplatissement des et/ou près, à la q_ref engendrée depuis Φ.

| fiches | résultat | échec |
|---|---|---|
| fiches X | 41/42 | 92N1 (6d1b78a5), R-F1 : variante_alternative sans union ni disjonction |
| fiches Y | 41/42 | le même |
| lectures premières | 42/42 | aucun |
| fiches adjugées | 42/42 | aucun |

**Fiches X et Y.**
- Le seul échec est celui que le relevé donne non conforme (venue par O-4).
- Écart de sensibilité : le relevé (E-5) dit « indetermine » X à 47F et Y à 45C8 (une union dont les mots ne couvrent
  pas toute l'étendue). Le validateur de l'arbitre les accepte : son contrôle R-F1 vérifie la présence d'une union ou
  d'une disjonction, non la couverture de l'étendue. Dans la fiche adjugée de 45C8, les mots de l'union couvrent
  l'étendue du D1.
- Les 57 lectures representable_equivalente des fiches (27 de X, 30 de Y) ont une q_ref identique à celle qu'engendre
  leur Φ : aucun écart q_ref/Φ.

**Lectures premières.** Deux écrivaient une conjonction aplatie là où Φ porte une conjonction de types. C'est une forme
équivalente, acceptée par le contrôle.

## 9. Table par unité

Abréviations :
- classements : EA = erreur_annotation, E2 = erreur_des_deux, F = desaccord_de_forme, I = intrinseque ;
- entre parenthèses, la fiche fautive ;
- entre crochets, les règles appliquées (R-n du journal, A4-n proposées).

| # | unité | points (classement, fiche fautive, règles) | première diffère |
|---|---|---|---|
| 1 | 31A140 (fr), 4812c851 | l1.phi F | non |
| 2 | 97A (fr), d625e9e0 | l1.phi F | non |
| 3 | 83(OVID, Metamorphoses V:200-249) (en), 42c8db0d | l1.phi F | non |
| 4 | 71E5284 (en), ab15a4a3 | l1.phi F ; marquage:e6 EA(Y) | oui |
| 5 | 31A26252 (fr), d7155901 | l1.phi EA(X) sorte | oui |
| 6 | 41AA196 (fr), 0a682fc2 | l1.phi EA(X) | non |
| 7 | 11Q21 (fr), d93fef28 | l1.phi EA(Y) ; c1.etendue EA(Y) | oui |
| 8 | 92N1 (en), 6d1b78a5 | constructions E2(X+Y) [R-15] rouvert | non |
| 9 | 73DD652 (en), 55315fd9 | c1.fonctions EA(X) ; l1.phi EA(X) ; l2.phi EA(X) | oui |
| 10 | 46C285 (fr), a2733b49 | marquage:e2 EA(X) ; marquage:e3 EA(X) | oui |
| 11 | 48CC75611 (fr), 7d72bd0b | l1.phi F | non |
| 12 | 11H(PETER NOLASCO) (en), 08129883 | l1.phi EA(Y) | oui |
| 13 | 11HH(GERTRUDE OF NIVELLES)51 (fr), fe62868f | l1.phi F [R-1] ; l1.phi F | oui |
| 14 | 12A755 (en), f42599a7 | l1.phi E2(X+Y) ; l1.phi EA(Y) sorte ; l1.phi E2(X+Y) rouvert sorte | non |
| 15 | 23H321 (en), bf5c262e | ambiguite EA(X) ; l1.phi E2(X+Y) | oui |
| 16 | 12L13(THOR) (fr), 7327abb5 | constructions EA(Y) ; c1.fonctions EA(Y) ; c1.etendue EA(Y) ; ambiguite EA(Y) ; l1.phi EA(Y) | non |
| 17 | 71C11822 (fr), 3138bc92 | l1.phi EA(Y) [R-3] | non |
| 18 | 48C5155 (en), d1b6a619 | marquage:e6 EA(Y) ; l1.phi E2(X+Y) rouvert sorte | non |
| 19 | 92D19219 (fr), fc6fd799 | l1.phi F | oui |
| 20 | 11HH(BRIDGET)6 (en), 3f6fc71d | l1.phi EA(Y) ; l1.phi EA(X) sorte ; l1.phi EA(Y) ; marquage:e10 EA(X) | oui |
| 21 | 71M53 (en), 21af68af | marquage:e1 EA(X) ; marquage:e6 EA(X) | non |
| 22 | 92L314 (fr), 940661ef | l1.phi F | oui |
| 23 | 47I15(HOE) (en), 83751167 | l1.phi EA(Y) [R-4] sorte | non |
| 24 | 71P133 (fr), ef818e19 | l1.phi EA(Y) ; l2.phi EA(Y) | oui |
| 25 | 47F (fr), e4b31cf7 | c1.fonctions EA(X) [R-9] ; c1.etendue EA(Y) ; constructions EA(X) [A4-1] ; l1.phi EA(Y) [A4-1] | oui |
| 26 | 73F2632 (en), 5dc8df68 | l1.phi EA(X) [R-3] | non |
| 27 | 11H(BERNARDINO)33 (fr), 57969c0e | l1.phi EA(Y) ; l1.phi EA(X) ; l1.phi E2(X+Y) | oui |
| 28 | 71W64(Job 41) (en), fd3cc35a | l1.phi F ; l1.phi E2(X+Y) rouvert sorte | oui |
| 29 | 71F311 (fr), 4b2c07ad | l1.phi EA(X) [A4-2] | oui |
| 30 | 97D (fr), d4e1eef9 | l1.phi F | non |
| 31 | 93A111 (en), d28a2037 | l1.phi EA(Y) [R-3] | non |
| 32 | 11H(BENEDICT) (en), 1039b8cf | l1.phi EA(Y) ; l1.phi EA(X) sorte | non |
| 33 | 96B71 (fr), 2a3babdf | l1.phi EA(X) sorte ; l1.phi EA(Y) ; l1.phi E2(X+Y) rouvert sorte | oui |
| 34 | 73B3 (en), ddb3a703 | ambiguite I ; l1.phi E2(X+Y) | oui |
| 35 | 71C2151 (fr), 7c9d05ae | l1.phi EA(X) [R-3] | non |
| 36 | 41C27(SKIMMER) (fr), 7557f13d | l1.phi EA(X) [R-4] sorte | non |
| 37 | 71C2151 (en), 099410ac | l1.phi EA(X) [R-3] | non |
| 38 | 45C8 (fr), 83de8c34 | l1.phi EA(X) ; l1.phi EA(Y) | oui |
| 39 | 71S412 (en), a31acb45 | l1.phi EA(X) [R-7] | oui |
| 40 | 46C5131 (fr), 4386ae04 | l1.phi EA(X) [A4-2] | oui |
| 41 | 49E3951 (fr), 4d01cef3 | l1.phi F | oui |
| 42 | 92L72168 (fr), 51184852 | l1.phi EA(Y) | oui |
