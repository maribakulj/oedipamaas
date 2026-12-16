# Bilan de l'arbitre A6 : lot 06, second temps

Ce bilan porte sur les 52 unités du lot 06, partition de développement, guide v2.1.

- **Décisions.** `decisions/<notation>_<langue>.json`, 52 fichiers, schéma decision-arbitre/2.
- **Fiches adjugées.** `adjugees/<id>.json`, 52 fichiers, annotateur `adjudication`.
- **Règles proposées.** `regles_proposees.md`, A6-1 à A6-4.
- **Lecture première.** Elle est restée scellée : `SCELLE_PREMIERE.sha256`, d'empreinte 3390818818dc63ff…5191. Ni `premiere/` ni `difficultes_premiere.md` n'ont changé. Chaque `premiere.empreinte` est celle du sceau.

Tout a été validé par script, dans mon brouillon, lors d'une passe finale sur les 104 fichiers. La passe a contrôlé :
- le schéma de décision ;
- le schéma de fiche, les contrôles croisés du § 10 et R-F1 ;
- la fidélité de `q_ref` à Φ ;
- `regles` (R-n seulement, O-13) ;
- l'accord entre les règles A6-k citées dans les motifs et la ventilation ;
- la mention « point de sorte » (O-8) ;
- la longueur des motifs ;
- l'existence des fiches citées.

Aucune erreur n'a été relevée.

## 1. Comptes

**Total.** 52 unités, 94 points décidés. Chaque unité a au moins un point.

### Par classement

| classement | points | retenue |
|---|---|---|
| `erreur_annotation` | 63 | X : 37, Y : 26 |
| `erreur_des_deux` | 12 | lecture première : 10, nouvelle : 2 |
| `desaccord_de_forme` | 17 | X : 7, Y : 10 |
| `intrinseque` | 2 | les deux |

### Par fiche fautive

Les points `erreur_annotation` et `erreur_des_deux` comptent ensemble.

| | fiche X | fiche Y |
|---|---|---|
| points fautifs | 38 | 49 |
| unités ayant au moins une faute | 26 | 32 |
| points fautifs hors rôle (O-15) | 36 | 49 |

### Comptes à part

**Points de rôle patient/theme (O-15) : 3.**
- 2 en `erreur_annotation`, X fautif, par R-7 : aa069bb4 et a295911a.
- 1 en `desaccord_de_forme` : 422a42cb (theme ou relation `entre`).
- Le classement des désaccords de rôle reste une dépendance nommée de la fusion R-7/R-20 ; je ne la tranche pas.

**Points de sorte (O-8) : 12**, tous en `erreur_annotation`. Y est fautif 8 fois, X 4 fois.

**Points de marquage : 11**, tous en `erreur_annotation`. Y est fautif 9 fois, X 2 fois.

**Répartition par type de point :**

| type de point | points |
|---|---|
| `lN.phi` | 61 |
| `marquage` | 11 |
| `constructions` | 9 |
| `fonctions` | 5 |
| `etendue` | 4 |
| `representabilite` | 2 |
| `lectures` | 1 |
| `ambiguite` | 1 |

## 2. Ventilation O-11

Un point compte « avec règle » s'il a un champ `regles` non vide ou si son motif cite une règle A6-k.

**Texte du guide seul : 63 points.**
- 40 en `erreur_annotation` ;
- 16 en `desaccord_de_forme` ;
- 5 en `erreur_des_deux` ;
- 2 en `intrinseque`.

**Avec règle : 31 points.**
- Par classement : 23 en `erreur_annotation`, 7 en `erreur_des_deux`, 1 en `desaccord_de_forme`.
- 12 points citent une règle A6-k : A6-3 cinq fois, A6-1 trois fois, A6-2 trois fois, A6-4 une fois.
- 19 points ne citent que des R-n.
- Les R-n citées :

| règle | citations |
|---|---|
| R-4 | 5 |
| R-25 | 4 |
| R-3 | 3 |
| R-7 | 2 |
| R-12 | 2 |
| R-11 | 1 |
| R-13 | 1 |
| R-21 | 1 |
| R-22 | 1 |
| R-27 | 1 |

## 3. Accords rouverts : 4 points

Ces 4 points sont comptés à part, au titre d'O-9. Tous sont en `erreur_des_deux`, retenue : la lecture première.

**Deux unités venues par O-4**, auxquelles j'applique les règles en vigueur (O-14) :
- b029506f, 73F25211 (en), point `constructions` : le D1 sur « (or Matthias) » tombe par R-22.
- 3c6b1f7d, 92K11 (fr), point `constructions` : le D1 sur « ; » tombe par R-21.

**Deux points contre un texte explicite du guide :**
- 613fc969, 73F2147 (en), `l1.representabilite` : une partie du récit désignée par le temps est un `source_texte` (3.10), donc `non_representable` (7.2).
- 995aa293, 92LL7141 (en), `constructions` : le second D11 tombe (2.2, avec R-12).

## 4. Accords contraires à une règle, non rouverts (O-10)

Dans chacun de ces cas, X et Y s'accordent contre une règle née après leur accord. La décision suit l'accord, et l'écart est consigné dans `premiere_differe` quand la lecture première suivait la règle.

| unité | accord de X et Y | règle contraire |
|---|---|---|
| 459c9758, 11H(JUDOC) (fr) | D1 épithètes coordonnées sur des titres séparés par des virgules | R-15 |
| 06771660, 11S711 (en) | D1 énumération sur une chaîne d'appositions | R-15 |
| 8633f989, 26F22 (en) | D1 synonymes sur une apposition (Pruina) | R-15, application discutable |
| dcd7f4da, 71D1833 (en) | festin de sorte individu, alors que c'est le but de « for » | R-25 |
| 95978174, 98B(JUBELLIUS TAUREA, T.)68 (fr) | « montrer » écrit comme événement figuré, après « pour » | R-25 |
| 0c678dbf, 12L13(ODIN) (fr) | union « sagesse et magie » de sorte concept | R-25 |
| 422a42cb, 33CC333 (fr) | relation `lex:de` pour « son choix » | A6-1, proposée, née après l'accord |

D'autres accords non rouverts ne sont contraires à aucune règle. Ils s'écartent seulement de la lecture première, et `premiere_differe` dit pourquoi :
- d643ec03 : clé PHARAON ;
- a295911a : clé TIBERIUS ;
- 5f86b2c6 : étendue du D1 ;
- a403006e : étendue du D1 ;
- b029506f : étendue du D2 ;
- e9595039 : D9 categorie ;
- fb969bef : relation `where` ;
- 9af1b315 : pas de D4 partitif ;
- d53531ba : ambiguïté intrinsèque ;
- 9e44861d : sens de la relation `lex:avoir` ;
- fbf7c1f1 : relation `lex:over` ;
- 4e1db6a1 : un seul type pour « fabulous animals » ;
- 96e81815 : « Franciscan Order » décomposé plutôt qu'écrit comme un nom ;
- 50fcee28 : contenu du chant figuré (voir § 6).

## 5. Ancrage

Sur les 94 points :
- **décision = lecture première** : 75 points, soit 80 %. Hors désaccords de forme, 61 sur 77, soit 79 %.
- **lecture première = X** : 37 points, soit 39 %.
- **lecture première = Y** : 33 points, soit 35 %.
- **lecture première = ni X ni Y** : 24 points. Dans 14 d'entre eux, la décision suit pourtant la lecture première : 10 en `erreur_des_deux` « première », et 4 points retenus à X ou Y dans une écriture ajustée sur la lecture première : 06771660, 459c9758, 8633f989 (`marquage:e2`) et c413af08.

`premiere_differe` est vrai pour 28 unités. Les 19 points où la décision s'écarte de la lecture première se répartissent ainsi :
- **14 changements d'avis à la lecture des fiches :**
  - distincts omis par la première : 1337690d, 2cd3ddd5, 5b398861, 9e44861d ;
  - marquage : 0f078999 (deux points), 50fcee28, fbf7c1f1 ;
  - sorte de l'Ordre : 8166caf9 ;
  - autres : 9af1b315, 06771660, 8633f989, 50fcee28 (distincts) ;
  - forme : 634a20f8.
- **3 points où la décision ne correspond à aucune des trois valeurs**, dans 95978174 : le but « pour » écrit par A6-2, et le lemme du contenu.
- **2 points d'ambiguïté** dans dcd7f4da (intrinsèque), où la première ne gardait qu'une lecture.

## 6. Les quatre points de principe

1. **Épisode à sous-scènes**, unités 45080d52, 1337690d et 01697854. Tranché par le texte et la consigne 8.2 citée dans R-19, sans règle nouvelle.
   - Les enfants qui sont des sous-scènes n'excluent rien : aucune lecture admissible ne les couvre.
   - Les accords ne sont pas rouverts.
2. **« X sings: »**, unité 50fcee28. **Non tranché sur le fond, signalé pour la v2.2.**
   - Le 5.6 ne nomme comme discours rapporté que les verbes de dire, et rien ne fait expressément d'un chant une parole.
   - L'accord de X et Y, qui figurent le contenu du chant, n'est donc pas rouvert (O-9).
   - La lecture première, qui en faisait un contenu non figuré, est écartée par O-9. Elle n'est pas jugée fausse.
3. **« et puis »**, unité 95978174. Tranché par la **règle A6-2**.
   - La succession, ou le but, entre deux événements figurés s'écrit par un élément `autre`.
   - La lecture est alors `non_representable`.
4. **« autres » renvoyant aux termes coordonnés**, unité 553e4dd1. Tranché par le texte explicite du 4.5 (`residu` « sauf » les sœurs), sans règle nouvelle.
   - La lecture première, qui lisait « autres » par rapport aux seuls termes coordonnés, est écartée.

## 7. Règles proposées

Chaque règle est dans `regles_proposees.md`, au format du § 5, à l'état `proposee`. Elles sont citées dans les motifs, jamais dans `regles` (O-13), et `regles_creees` reste vide.

**A6-1.** Un « 's » ou un possessif devant un nom d'action est un D4, relevé à la lettre du 2.1. Dans Φ, il donne le rôle du 5.6, sans relation de possession.
- Née à 71L122 (98305b41).
- Appliquée à 73A2354 (ddcdde56) et à 94L4116 (01697854).

**A6-2.** Un lien de succession ou de but entre deux événements figurés s'écrit par un élément `autre`, de `mots` le marqueur. La lecture est `non_representable`. La règle ne vaut pas si le repère n'est pas figuré (3.10, R-25).
- Née et appliquée à 98B(JUBELLIUS TAUREA, T.)68 (95978174).

**A6-3.** Un parent fait d'une liste de noms coordonnés, que ses enfants reprennent séparément, n'implique aucun de ces noms au sens du § 6.
- Née à 83(OVID, Met. XIII) (fbf7c1f1).
- Appliquée à 92E41 (4c3aa075), 83(OVID, Met. V) (50fcee28) et 12L13(ODIN) (0c678dbf).

**A6-4.** Un mot de rubrique placé avant un « ~ », suivi de la figure nommée ou de son générique, donne un `theme` de sujets la figure et d'aspect le mot de rubrique.
- Née et appliquée à 11H(HOMOBONUS)13 (8166caf9).
- **À signaler :** cette règle tranche une contradiction entre la lettre du 4.3 (sujets : ce qui précède le « ~ ») et le 4.9. Elle déroge donc à la lettre d'un paragraphe. L'orchestrateur peut préférer en faire une question pour la v2.2 ; la décision 8166caf9 dépend de ce choix.

## 8. Correction avant remise

La décision de fbf7c1f1, 83(OVID, Metamorphoses XIII:123-381) (en), a d'abord été écrite en sens contraire : Ulysse non distinctif, Y retenu. Je l'ai réécrite avant la remise : Ulysse est une différence et X est retenu, par A6-3. La réécriture tient à la cohérence avec 4c3aa075 et 50fcee28. La note sur la date dans `regles_proposees.md` le dit aussi.

## 9. Unités non tranchées

**Aucune.** Chaque point en désaccord a reçu une décision.

Trois décisions reposent sur un choix que l'orchestrateur peut vouloir confirmer :
- **50fcee28, « X sings: ».** L'accord a été maintenu par O-9, sans trancher le fond. Question signalée pour la v2.2.
- **8166caf9, règle A6-4.** La règle déroge à la lettre du 4.3, voir § 7.
- **0f078999, 12A52111 (fr).** J'ai marqué non distinctives la relation « du grand prêtre » et la distinction, en suivant X.
  - Toutes les sœurs portent « … du grand prêtre ».
  - Je m'appuie sur l'analogie avec l'exemple 24C216 du § 6, où une relation est commune à toutes les sœurs alors qu'un de ses termes varie.
  - Je n'ai pas fait de règle, car l'exemple est dans le guide. La lecture première marquait ces deux éléments comme différences.

## 10. Écarts entre mon validateur et les fiches des paquets

Mon validateur applique le schéma, le § 10, R-F1 et un contrôle de lisibilité et de fidélité de `q_ref`. Je l'ai passé sur les 104 fiches X et Y. Il relève les écarts suivants :
- **3c6b1f7d (92K11, fr), fiches X et Y.** R-F1 non conforme : c1 (`enumeration`) n'a ni union ni disjonction dans l1. C'est le D1 sur « ; », que R-21 fait tomber. Le relevé du paquet donne le même verdict.
- **b029506f (73F25211, en), fiches X et Y.** R-F1 non conforme : c2 (`variante_alternative`) n'a ni union ni disjonction dans l1. C'est le D1 sur « (or Matthias) », que R-22 fait tomber. Le relevé du paquet donne le même verdict.
- **d53531ba (92C35, fr), fiche Y.** Le `q_ref` de l1 et de l2 est illisible : l'atome `activité` est non ASCII et sans apostrophes. Il s'ensuit un avertissement de fidélité (« activité » manque). La fiche adjugée corrige l'écriture.

Le relevé du paquet donne R-F1 « indéterminé » pour 553e4dd1 X, 9af1b315 Y et 0c678dbf X. Mon validateur n'y relève rien.

Aucune fiche adjugée ne présente d'écart.
