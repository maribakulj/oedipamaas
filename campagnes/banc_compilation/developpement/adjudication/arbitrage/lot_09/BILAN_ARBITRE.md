# Bilan de l'arbitre A9 : lot 09, développement, second temps

- **Lot.** 47 unités, adjugées toutes. Aucune n'est non tranchée.
- **Fichiers.**
  - 47 décisions dans `decisions/` ;
  - 47 fiches adjugées dans `adjugees/` ;
  - les règles proposées dans `regles_proposees.md`.
- **Sceau.** La lecture première, scellée dans `SCELLE_PREMIERE.sha256` (sha256 6da36317…5949), est inchangée : les 47
  empreintes ont été vérifiées à la fin du travail.
- **Journal.** `journal_regles_dev.md` (R-1 à R-36, sha256 e157fe31…) a été lu et n'a pas été écrit.
- **Validation.**
  - Les 47 décisions passent `decision_arbitre.schema.json`. Leur champ `regles` ne contient que des R-n, et chaque
    motif fait au plus 600 signes.
  - Les 47 fiches adjugées passent le schéma, le contrôle du § 10, R-F1 et la règle fixe (7.2), dans mon validateur.

## 1. Comptes

**97 points** au total.

| classement | points | fiche fautive |
|---|---|---|
| erreur_annotation | 78 | Y 43, X 35 |
| desaccord_de_forme | 10 | |
| erreur_des_deux | 5 | retenue `premiere` 5 |
| intrinseque | 4 | retenue `les_deux` |
| lecture_ajoutee | 0 | |

**Points comptés à part.** Ils sont inclus dans les 97 ci-dessus.

- **Points de rôle (O-15) : 5**, tous en erreur_annotation (X 3, Y 2).
  - 3f2e9ca1, 50737c2e, 69719534, 9b318650, c3b950f5.
- **Points de sorte (O-8, `lN.phi`, mention « point de sorte ») : 12**, tous en erreur_annotation (X 7, Y 5).
- **Points ordinaires** (hors rôle et hors sorte) : 80.
  - 61 en erreur_annotation (Y 36, X 25) ;
  - 10 de forme ;
  - 5 en erreur_des_deux ;
  - 4 intrinsèques.
- **Marquage : 19 points**, tous en erreur_annotation (Y 13, X 6).
  - Hors marquage : 78 points, dont 59 en erreur_annotation (Y 35, X 34).

**Points en erreur_des_deux.**
- 3adb2f05 (l1.phi) ;
- 3fef24e5 (l1.phi, « etc. » dans Φ, R-23) ;
- 6efe058e (l1.phi) ;
- 9610e15d (l1.phi, R-28) ;
- ff1dcede (l1.phi, R-15).

3adb2f05 et 6efe058e sont le même cas : un ordre religieux en apposition à un nom de groupe (un référent, un nom de
groupe et le type `ordre`).

**Points intrinsèques.**
- bde52d5d : lectures et ambiguïté ;
- 5139a0e0 : c1.fonctions et ambiguïté.

## 2. Ventilation O-11

| | texte du guide seul | avec règle |
|---|---|---|
| tous les points (97) | 70 | 27 |
| dont erreur_annotation (78) | 57 | 21 |
| dont desaccord_de_forme (10) | 7 | 3 (R-11) |
| dont erreur_des_deux (5) | 2 | 3 |
| dont intrinseque (4) | 4 | 0 |
| points de rôle (5) | 2 | 3 |
| points de sorte (12) | 6 | 6 |

**Règles citées dans `regles`** (nombre de points) :
- 3 points chacune : R-3, R-7, R-11, R-25, R-32 ;
- 2 points chacune : R-10, R-23, R-26, R-28 ;
- 1 point chacune : R-9, R-15, R-16, R-19, R-27.

**Règles A9.** Deux points comptés « avec règle » citent une règle A9 dans leur motif, en plus d'une R-n :
- A9-1 : bd13671c, avec R-10 ;
- A9-2 : 50737c2e, avec R-19.

Aucune autre règle A9 n'a été créée. Les critères de la lecture première qui allaient au-delà des règles n'ont pas été
appliqués au second temps : G2, G5, G10, G12, G13, G16, R-13 étendu, R-31 étendu à la cause, R-17 par analogie, R-32
par analogie. Voir `regles_proposees.md`, dernière section.

## 3. Accords rouverts (O-9)

- 30a13c77 (97O, fr), l1.phi : unité venue par O-4 (R-F1 de Y indéterminé), rouverte selon O-9 et O-14. Classement :
  désaccord de forme, retenue X.

Aucun accord n'a été rouvert contre un texte explicite du guide.

## 4. Accords contraires à une règle, non rouverts (O-10)

Dans chacune de ces 10 unités, X et Y s'accordent sur une écriture qu'une règle née après eux contredit. L'accord est
gardé ; ma lecture première suivait la règle.

| unité | notation | règle | objet de l'accord |
|---|---|---|---|
| df168233 | 11H(MARTIAL)59 (fr) | R-28 | 4.3 littéral (« R ~ X ») |
| ff1dcede | 11H(JOHN)1 (en) | R-33 | 4.3 littéral (rubrique ~ figure) |
| 4dd133b5 | 11H(SIMEON STYLITES)13 (en) | R-33 | 4.3 littéral (rubrique ~ figure) |
| 05eb695f | 98B(BRUTUS, L.J.)68 (fr) | R-31 | relation `lex:dans` entre deux événements |
| 9b318650 | 71S412 (fr) | R-27 | corruption figurée (contenu de parole) |
| 4eb46a7e | 48C8548 (fr) | R-25 | sorte `concept` de « littérature » |
| 5139a0e0 | 12L13(THOR) (en) | R-25 | sorte `concept` de war et de thunder |
| 3f2e9ca1 | 12F2123(TAUROBOLIA) (en) | R-10 | `meme` entre le nom du rite et l'événement |
| 73443919 | 94G6 (en) | R-20 | relation `lex:for` |
| 999aa721 | 31A32 (en) | R-16 | `lex:listening` (gérondif) |

**Accords non rouverts qui contredisaient ma lecture première sans être contraires à une règle (O-9).** Ces accords ne
sont pas des points de décision ; ils sont notés dans les métadonnées :
- df168233 : ambiguïté de portée ;
- 23c93ab6 : body-painting écrit en référent ;
- 48877fa4 : D2 et événement « vouloir immoler » (G5) ;
- 69719534 : relation `lex:causé_par` (R-31 étendu à la cause) ;
- 7a403d0c : Mercedarians en type (G13) ;
- 9610e15d : le générique « personnage » marqué `difference` (G12) ;
- 5139a0e0 : « god » marqué `difference` ;
- aaddae0a : pas de `distincts` entre Minerve et les autres (R-17 par analogie) ;
- bde52d5d : l'exil en référent (G16).

## 5. Ancrage

L'ancrage se compte par point. Le point de forme l2.phi de df168233 n'a pas de valeur dans la lecture première ; il est
compté à part.

| | points (96) |
|---|---|
| décision = lecture première | 72 (75 %) |
| lecture première = X | 43 |
| lecture première = Y | 35 |
| lecture première ≠ X et ≠ Y | 18 |

- **Points de rôle :** la décision rejoint la lecture première 5 fois sur 5.
- **Points de sorte :** 9 fois sur 12.

**Par unité.** La décision diffère de la lecture première dans 20 unités sur 47 (`premiere_differe`). Ce sont :

- 11H(MARTIAL)59, 11H(RAYMUND), 11H(SIMEON STYLITES)13 ;
- 11I62(GOG & MAGOG)5, 11I62(JOSEPH)5, 11I72(JUDAS ISCARIOT)5 ;
- 12F2123(TAUROBOLIA), 12H13(RAMA)61, 12L13(THOR) ;
- 31A32, 46B51, 48C8548 ;
- 71S412, 73D325 ;
- 92G47, 95B(POLYXENA)7 ;
- 94G6, 94L4114 ;
- 98B(BRUTUS, L.J.)68, 98B(VESPASIAN)7.

**Causes principales des écarts.**
- **O-10.** Il garde l'accord contraire à une règle que ma lecture première appliquait.
- **Les critères G de la lecture première, qui ne sont pas des sources du § 8.2.**
  - 5139a0e0 : G2 ;
  - 92G47 et 95B(POLYXENA)7 : G10. La disjonction de la lecture première est abandonnée : le 4.9 cite le libellé
    entier comme mot de rubrique.
- **Les trois unités du Testament** (274c2f80, a5b6e791, f4872298).
  - La lecture première écrivait l'Ancien Testament comme un nom et donnait à l'exclusion une portée vide.
  - La décision retient le type décomposé (5.2) et la portée « biblical context ».

## 6. Unités non tranchées (O-18)

Aucune.

**Décisions qui dépendent d'un point de cohérence resté ouvert entre les lots.** Ces décisions sont tranchées par le
texte du guide. Leurs points sont marqués `dependance` dans les métadonnées de l'arbitre.

- **« Sorte d'un nom d'action écrit comme référent » (R-25 contre 5.6) :** 3 points, tranchés par le texte du 5.6.
  - 20045593, l1.phi ;
  - ef9bb669, l1.phi ;
  - 999aa721, l1.phi.
- **« Lecture de « implique » au § 6 pour le marquage » :** 3 points, dans l'unité 687390bf (94F1, en), marquage:e1 à
  e3.
  - Le parent borne une suite d'épisodes (« from the quarrel about Briseis to the death of Patroclus »).
  - Je l'ai tranché par la lettre du § 6 : pour le parent, le guide dit « implique » ; pour les sœurs, « contiennent ou
    impliquent ». La décision retient `difference` (X).
  - Si l'orchestrateur adopte la lecture « contient », ces trois points changent de fiche fautive.

## 7. Écarts entre mon validateur et les fiches des paquets

- **Premier état du validateur.** Son analyseur de `q_ref` rejetait une chaîne Prolog qui contient une apostrophe
  doublée (`'''s'`). Les fiches touchées étaient 50737c2e Y (l1 et l2) et 73443919 X (l1).
  - Ces écarts venaient de mon validateur, non des fiches.
  - Après la correction, les 94 fiches X et Y passent mon validateur sans erreur.
- **Un avertissement reste :** 3f2e9ca1 Y, l1/e5, « élément non hérité sans mots ». Il est sans effet sur la décision.
- **Le relevé n'a pas signalé quatre désaccords d'étendue** (4.2 bis), que j'ai ajoutés comme points :
  - 4eb46a7e : c1.etendue ;
  - 7a403d0c : c1.etendue ;
  - dd2652bc : c1.etendue ;
  - 52108caf : c2.etendue.
- **Une précision de fonction n'est pas relevée comme désaccord :** aaddae0a c1 (copresence contre
  designation_d_episode). Elle est adjugée sans point.
- **Le relevé note R-F1 indéterminé pour les deux fiches** de 23c93ab6. Les deux sont conformes en substance ; c'est
  un accord, non rouvert.

## 8. Défauts de ressource

Ils sont sans effet sur le classement. Un défaut de ressource n'est jamais une erreur d'annotation.

- 92L7213 : E-7 (d31ad6b9).
- Parent 95B(POLYXENA) : son libellé français porte « Scylla » (E-7, 04ef077b). Il n'est pas utilisé.

## 9. Tableau par unité

Abréviations :
- EA : erreur_annotation ;
- F : forme ;
- E2 : erreur_des_deux ;
- I : intrinsèque.

Chaque point se lit `point classement/retenue/fiche fautive`.

| feuille | notation | points | diffère de la première |
|---|---|---|---|
| 04ef077b | 95B(POLYXENA)7 (en) | l1.phi EA/X/err Y | oui |
| 05eb695f | 98B(BRUTUS, L.J.)68 (fr) | l1.phi F/X | oui |
| 0eba78b9 | 83(OVID, Metamorphoses III:402-436) (en) | marquage:e1 EA/X/err Y | non |
| 1e32f244 | 31E23334 (fr) | marquage:e4 EA/X/err Y | non |
| 20045593 | 33C3211 (fr) | constructions EA/X/err Y; l1.phi EA/Y/err X; l1.phi EA/Y/err X | non |
| 21d7f59d | 31AA4512 (en) | l1.phi EA/X/err Y | non |
| 2305fc33 | 83(OVID, Metamorphoses III:50-94) (en) | marquage:e1 EA/Y/err X | non |
| 23c93ab6 | 12S72 (en) | l1.phi EA/Y/err X; marquage:e2 EA/Y/err X; marquage:e5 EA/X/err Y | non |
| 26c7a46d | 31AA3332 (fr) | l1.phi EA/Y/err X | non |
| 274c2f80 | 11I72(JUDAS ISCARIOT)5 (fr) | c3.fonctions F/Y; l1.phi EA/Y/err X; l1.phi EA/Y/err X; marquage:e7 EA/X/err Y | oui |
| 30a13c77 | 97O (fr) | l1.phi F/X | non |
| 34f8c442 | 47B1823 (fr) | l1.phi F/Y | non |
| 3adb2f05 | 11H(NORBERT) (fr) | l1.phi E2/premiere/err XY | non |
| 3f2e9ca1 | 12F2123(TAUROBOLIA) (en) | l1.phi EA/X/err Y; l1.phi EA/Y/err X; l1.phi EA/Y/err X; l1.phi EA/X/err Y | oui |
| 3fef24e5 | 11H(ALL SAINTS)69 (fr) | constructions EA/X/err Y; l1.phi E2/premiere/err XY; l1.phi EA/X/err Y | non |
| 43cb7174 | 73D325 (fr) | marquage:e4 EA/X/err Y; marquage:e9 EA/X/err Y | oui |
| 48877fa4 | 94L4114 (fr) | l1.phi EA/X/err Y; l1.phi EA/Y/err X | oui |
| 4dd133b5 | 11H(SIMEON STYLITES)13 (en) | l1.phi EA/Y/err X; marquage:e5 EA/Y/err X; l1.phi EA/X/err Y; marquage:e9 EA/Y/err X | oui |
| 4e45f1f3 | 71L3234 (fr) | l1.phi EA/X/err Y | non |
| 4eb46a7e | 48C8548 (fr) | c1.etendue EA/X/err Y; l1.phi F/X | oui |
| 50737c2e | 73F2921 (en) | l1.phi EA/X/err Y; l1.phi EA/Y/err X; ambiguite EA/X/err Y; l1.phi EA/Y/err X | non |
| 5139a0e0 | 12L13(THOR) (en) | c1.fonctions I/les_deux; ambiguite I/les_deux | oui |
| 52108caf | 71H15211 (fr) | c2.etendue EA/X/err Y; marquage:e4 EA/X/err Y | non |
| 67a93ab6 | 23R31 (en) | l1.phi EA/Y/err X | non |
| 687390bf | 94F1 (en) | marquage:e1 EA/X/err Y; marquage:e2 EA/X/err Y; marquage:e3 EA/X/err Y | non |
| 69719534 | 31E23331 (fr) | l1.phi EA/Y/err X; l1.phi EA/Y/err X; marquage:e6 EA/Y/err X | non |
| 6efe058e | 11H(FRANCIS) (en) | l1.phi E2/premiere/err XY | non |
| 73443919 | 94G6 (en) | marquage:e9 EA/X/err Y | oui |
| 7a403d0c | 11H(RAYMUND) (en) | constructions EA/Y/err X; c1.etendue EA/Y/err X; l1.phi EA/Y/err X | oui |
| 9610e15d | 98B(VESPASIAN)7 (fr) | l1.phi E2/premiere/err XY; l1.phi EA/Y/err X | oui |
| 999aa721 | 31A32 (en) | l1.phi EA/Y/err X; l1.phi EA/Y/err X | oui |
| 9b318650 | 71S412 (fr) | l1.phi EA/X/err Y | oui |
| a5b6e791 | 11I62(JOSEPH)5 (en) | c3.fonctions F/X; l1.phi EA/X/err Y; l1.phi EA/X/err Y; marquage:e7 EA/Y/err X | oui |
| aaddae0a | 94I84 (fr) | l1.phi F/X | non |
| b723c871 | 11QQ140 (en) | l1.phi EA/X/err Y | non |
| bd13671c | 12F92(SAECULARES LUDI) (en) | l1.phi EA/X/err Y | non |
| bde52d5d | 12H13(RAMA)61 (en) | lectures I/les_deux; ambiguite I/les_deux; l1.phi EA/X/err Y | oui |
| c3b950f5 | 94D211 (en) | l1.phi EA/X/err Y; l1.phi EA/Y/err X | non |
| c93bd9f0 | 92G47 (en) | l1.phi EA/X/err Y | oui |
| cc7083bf | 92E41 (fr) | marquage:e1 EA/X/err Y | non |
| d31ad6b9 | 92L7213 (fr) | constructions EA/X/err Y; l1.phi F/X | non |
| dd2652bc | 23F (fr) | c1.etendue EA/X/err Y; l1.phi EA/Y/err X; l1.phi EA/X/err Y | non |
| df168233 | 11H(MARTIAL)59 (fr) | l1.phi EA/Y/err X; l1.phi EA/X/err Y; l2.phi F/Y | oui |
| e8eafe27 | 73F2721 (en) | c1.fonctions EA/Y/err X; lectures EA/X/err Y; ambiguite EA/X/err Y | non |
| ef9bb669 | 46B51 (fr) | constructions EA/Y/err X; l1.phi EA/X/err Y; l1.phi EA/X/err Y | oui |
| f4872298 | 11I62(GOG & MAGOG)5 (en) | c4.fonctions F/Y; l1.phi EA/Y/err X; l1.phi EA/Y/err X; marquage:e7 EA/X/err Y | oui |
| ff1dcede | 11H(JOHN)1 (en) | l1.phi EA/Y/err X; l1.phi E2/premiere/err XY | non |
