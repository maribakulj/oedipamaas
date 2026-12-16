# Bilan de l'arbitre A10 (lot 10, second temps)

L'arbitre a travaillé avec le guide v2.1, le journal R-1 à R-36 figé (sha256 e157fe31…6848) et les décisions O-1 à O-18. Les
lectures premières sont scellées (SCELLE_PREMIERE.sha256, sha256 62aad5db…41db9). Chaque décision a été validée par script :
- le schéma decision-arbitre/2 ;
- l'empreinte de la lecture première ;
- les fiches citées ;
- la fiche adjugée, contrôlée par le schéma de fiche, le § 10, R-F1, la règle fixe du 7.2 et l'analyseur de `q_ref`.

## 1. Unités

- 47 unités ; 46 adjugées (`decisions/`, `adjugees/`) ; 1 non tranchée (§ 7).
- 87 points de décision, dont 11 points de sorte (écrits `lN.phi`, mention « point de sorte », O-8).
- `premiere_differe` est vrai pour 10 décisions.

## 2. Comptes par classement

| classement | points | retenue |
|---|---|---|
| erreur_annotation | 65 | X 34 / Y 31 |
| erreur_des_deux | 17 | premiere 15 / nouvelle 2 |
| desaccord_de_forme | 5 | X 2 / Y 3 |
| intrinseque | 0 | |
| lecture_ajoutee | 0 | |

**Par fiche fautive.**
- X est fautive sur 51 points : 34 seule, 17 avec Y.
- Y est fautive sur 48 points : 31 seule, 17 avec X.

## 3. Ventilation O-11

Un point est rangé « avec règle » si son champ `regles` porte un R-n, ou si son motif cite une règle A10-k (O-13).

| classement | texte du guide seul | avec règle | dont A10-k seule |
|---|---|---|---|
| erreur_annotation | 34 | 31 | 8 |
| erreur_des_deux | 9 | 8 | 3 |
| desaccord_de_forme | 1 | 4 | 0 |

**Règles du journal citées :**
- R-25 : 9 ;
- R-11 : 5 ;
- R-3 : 4 ;
- R-21 et R-28 : 3 chacune ;
- R-15 et R-34 : 2 chacune ;
- R-4, R-7, R-14, R-27, R-31, R-32, R-36 : 1 chacune.

**Règles A10 citées** (`regles_proposees.md`) :
- A10-1 : 6 points ;
- A10-4 : 2 ;
- A10-3 : 2 ;
- A10-2 : 1.

**Points de rôle (O-15) :** 1 point, c6914c07, sur le rôle theme ou patient d'un objet direct (R-7), classé erreur.

## 4. Accords rouverts (comptés à part, O-9 et O-14)

Il y a 10 points, sur 7 unités : 9 erreur_des_deux et 1 desaccord_de_forme. Tous retiennent la lecture première.

- **Venues par O-4, rouvertes par O-14 :**
  - 2360d434 (53A22 fr) et 3ef17b5c (57A7 en) : le D1 sur les noms de Ripa est supprimé (R-15, R-21).
  - b118c166 (11P110 fr) : les mots de l'union, en forme.
- **Contraires à un texte explicite du guide :**
  - aa52f74b (73C463 en), 2 points : « a man with dropsy », un seul type composé (2.1, 5.2, l'autre langue dit « hydropique ») ; pas de D3.
  - 8735e83f (12U(THEOSOPHY)10 en) : « personified or symbolized », symbole, L9 (le 7 range la personnification sous L9).
  - 280c787b (71Z41 en) : le bénéficiaire est un rôle absent, L5 (table des limites).
  - e0d0f3be (11H(FRANCIS) fr) : un « ou » d'explication n'est pas une alternative (3.2).
  - 068a3c26 (11Q7112 fr), 2 points : la tête élidée, « modèle d'église (ou de chapelle) » (3.11).

**Remarque.** Comme aux lots précédents, les accords rouverts suivent tous la lecture première. Ces sept unités sont à
soumettre au second arbitre en priorité.

## 5. Accords contraires à une règle, non rouverts (O-10, pour la réannotation v2.2)

| unité | accord de X et Y | règle |
|---|---|---|
| e3009ec1 (11G25 fr) | sorte entite d'un nom à « (s) » | R-8 |
| aa52f74b (73C463 en) | lemme lex:healing | R-16 |
| da56f995 (11HH(GENEVIEVE)81 en) | lemme lex:finding | R-16 |
| 6057d0d6 (12A943 en) | lemme lex:burning | R-16 |
| 3710467e (31E23332 fr) | relation causé_par entre deux événements | R-31 |
| 5072a5b0 (73D682 fr) | D1 énumération et disjonction sur trois propositions | R-9 (O-17) |
| 5072a5b0 (73D682 fr) | sorte individu de Jésus-Christ, dans l'aspect d'un theme | R-25 |
| d8d489e7 (46C1595 fr) | D1 énumération sur deux groupes prépositionnels à article | R-9 (O-17) |
| 92670c1b (73G412 en) | D1 de synonymes et union de types sur « (Devil, Satan) » | R-15 |
| 8ba1b80f (48C5255 fr) | sorte individu du dessin, but de « pour » | R-25 |
| 89a8334d (71K422 fr) | référent « exil » et relation lex:en | A10-1 |

**Un accord douteux, non rouvert faute de texte explicite :** 5bf4ccdf (11I425 en). « symbols of the evangelists » est
écrit par un type et une relation lex:of, non par un élément symbole (L9). Le guide ne cite pour L9 que « X as symbol of
Y » et la personnification. C'est un point pour la v2.2.

## 6. Ancrage

| | points | décision = lecture première | lecture première = X | lecture première = Y |
|---|---|---|---|---|
| tous | 87 | 77 (89 %) | 35 (40 %) | 32 (37 %) |
| hors accords rouverts | 77 | 67 (87 %) | 35 (45 %) | 31 (40 %) |

L'ancrage est plus fort qu'au pilote (81 %). La décision s'écarte de la lecture première sur 10 points, dont :
- 1c789084 : le nom de groupe ;
- 741b354b : le référent de « la requête » ;
- 8735e83f : la sorte concept ;
- 5072a5b0 et 6057d0d6 : les sujets du theme ;
- be6345d8 : le theme omis ;
- f20b4eca : un D4 relevé à tort ;
- 0ff294c1 : l'ordinal en tête ;
- d8d489e7 : la conjonction par R-9, non retenue (O-10) ;
- 89a8334d : la sorte de « exil ».

## 7. Unité non tranchée

**7195d83c (43C3963 en), « tournament ».** X l'écrit comme un événement, Y comme un référent individu. Aucune décision ni
fiche adjugée n'est écrite, et l'unité est sortie des taux (pratique de O-18).
- **La dépendance nommée :** qu'est-ce qu'un « nom d'action » au sens du 5.6 ? Un nom d'événement qui n'est pas formé sur
  un verbe (tournoi, fête, bataille) est-il un événement ou un référent ?
- **Les options :**
  - (a) tout nom qui désigne une action ou un événement est un nom d'action ;
  - (b) seul un nom formé sur un verbe l'est ; les autres sont des référents ;
  - (c) l'une ou l'autre, avec une sorte de référent fixée.
- **Le voisinage :** le point A7 « sorte d'un nom d'action écrit comme référent » (31A4629(ERGOTISM)). D'autres accords du
  lot en dépendent sans être rouverts : « accident » (d8d489e7), « mariage » (0ff294c1, décidé comme nom d'action formé
  sur un verbe).

## 8. Écarts entre le validateur de l'arbitre et les fiches des paquets

- **Rejetées par le validateur de l'arbitre (R-F1 : un D1 sans union ni disjonction) :** d8ae936d Y et e0d0f3be Y. Le relevé
  les juge aussi non conformes ; les deux D1 sont écartés par les décisions (R-21, A10-4).
- **Acceptées par le validateur de l'arbitre, non conformes au contrôle externe :** 2360d434 X et Y, 3ef17b5c X et Y.
  - Le validateur de l'arbitre exige une union ou une disjonction dans la lecture, sans vérifier qu'elle porte sur l'étendue
    du D1.
  - Il ne rend pas non plus le verdict « indéterminé » : X de fedfa01a, 8735e83f, d8d489e7, b118c166, 068a3c26 ; Y de
    fedfa01a, 8735e83f.
  - Les fiches adjugées n'ont donc été contrôlées pour R-F1 qu'à ce niveau.
  - Celle de 8735e83f garde l'accord de X et Y sur l'étendue du D1 (avec « miscellaneous »). Les mots de son union n'en
    couvrent qu'une partie : le contrôle externe la dirait probablement indéterminée.
- **L'avertissement accepté :** un rôle dont le participant est un événement. C'est le seul, dans la fiche adjugée de
  0c4e699b (l'alliance patiente de « confirmer », le sacrifice instrument).

## 9. Signalements à l'orchestrateur

1. **O-10 et O-17 sur 5072a5b0 et d8d489e7.**
   - La consigne demandait d'appliquer R-9 telle qu'écrite.
   - Dans ces deux unités, l'énumération est un accord de X et Y, qui n'est pas l'objet du relevé. R-9 est née après
     l'annotation : l'accord est gardé (O-10) et listé au § 5.
   - Si l'orchestrateur juge que O-17 doit primer sur O-10, ces deux décisions sont à reprendre.
   - Mon désaccord sur la portée de R-9 : pour d8d489e7, des groupes prépositionnels que l'autre langue donne comme deux cas.
     Il est écrit dans le motif.
2. **A10-3 déroge à la lettre du 4.3** (« les référents de X ») quand X est un nom d'action sans participant (0ff294c1).
   Point v2.2, avec la contradiction 4.3/4.9 déjà notée.
3. **A10-4 étend R-22 hors des parenthèses,** à la demande du coordinateur ; e0d0f3be a été rouverte par le texte du 3.2.
