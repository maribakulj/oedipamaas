# Bilan de l'arbitre A7 : lot 07, second temps (développement)

Toutes les décisions sont dans `decisions/`, au schéma decision-arbitre/2, et les fiches adjugées dans `adjugees/`
(`annotateur` : `adjudication`). Les règles nées pendant ce temps sont dans `regles_proposees.md` (A7-1 à A7-3). Le
journal R-1 à R-27 n'a pas été modifié. Les lectures premières, scellées, n'ont pas été touchées : l'empreinte de chaque
décision a été recontrôlée contre `SCELLE_PREMIERE.sha256` et contre le fichier.

Tous les fichiers sont validés par script :
- les décisions, au schéma ;
- les empreintes ;
- les chemins des fiches ;
- les fiches adjugées : schéma, contrôles croisés du § 10, R-F1, q_ref fidèle à Φ.

Résultat : 50 décisions, 0 en erreur.

## 1. Comptes

- **Unités et points.** 50 unités sont décidées, pour 88 points. Aucune unité n'est laissée non tranchée.
- **Classements.**

  | classement | points |
  |---|---|
  | `erreur_annotation` | 72 |
  | `erreur_des_deux` | 5 |
  | `desaccord_de_forme` | 11 |
  | `intrinseque` | 0 |
  | `lecture_ajoutee` | 0 |

- **Lecture retenue.** X sur 45 points, Y sur 38, ma lecture première sur 5 (les cinq erreurs des deux).

### 1.1 Erreurs par fiche

Les deux fiches ont chacune **36** points en `erreur_annotation`. Le détail :

| fiche fautive | marquage | hors marquage, texte du guide seul | hors marquage, avec règle | total |
|---|---|---|---|---|
| X | 13 | 15 | 8 | 36 |
| Y | 7 | 16 | 13 | 36 |

Les cinq `erreur_des_deux` touchent X et Y à la fois : 3 reposent sur le texte du guide seul, 2 aussi sur une règle.

### 1.2 Ventilation O-11

Un point compte « avec règle » s'il cite une règle du journal (champ `regles`) ou une règle A7 dans son motif (O-13).

| classement | texte du guide seul | avec règle | dont journal | dont A7 |
|---|---|---|---|---|
| `erreur_annotation` | 51 | 21 | 15 | 6 |
| `erreur_des_deux` | 3 | 2 | 2 | 0 |
| `desaccord_de_forme` | 9 | 2 | 1 | 1 |

- Les 20 points de marquage sont tous jugés sur le texte du § 6.
- Hors marquage, les `erreur_annotation` sont 31 sur le texte seul et 21 avec règle.
- **Règles du journal appliquées.**

  | règle | points | unités |
  |---|---|---|
  | R-4 | 5 | 25G3(APPLE-TREE), 25G3(DATE-PALM), 25G3(INDIAN BANYAN), 25G3(PINE), 47D8(GRINDSTONE) |
  | R-25 | 5 | 11S714 (×2), 23R, 31A4629(ERGOTISM), 47D8(GRINDSTONE) |
  | R-7 | 3 | 11H(LUKE)52, 71C11443, 71H9242 |
  | R-24 | 2 | 12H13(VISHNU)9 (×2) |
  | R-3 | 2 | 71E522, 73F3564 |
  | R-11 | 1 | 11HH(MARY MAGDALENE)41 |

- **Règles A7 appliquées.**

  | règle | points | unités |
  |---|---|---|
  | A7-1 | 5 | 95B(HERO & LEANDER)1 (3 points), 12H13(VISHNU)1 (2 points) |
  | A7-2 | 1 | 94A11 |
  | A7-3 | 1 | 91E12 |

### 1.3 Par type de point

| type de point | `erreur_annotation` | `erreur_des_deux` | `desaccord_de_forme` |
|---|---|---|---|
| constructions, étendues, fonctions | 12 | — | 1 |
| Φ | 21 | 3 | 10 |
| sorte (point de sorte, O-8) | 10 | 2 | — |
| rôle patient/theme (O-15) | 3 | — | — |
| représentabilité | 6 | — | — |
| marquage | 20 | — | — |

- Une erreur des deux comptée en « sorte » est en réalité un point de nature, non de sorte : 41B123, où la combustion
  devient un événement (§ 3).
- **Points de rôle patient/theme (O-15), comptés à part.** Il y en a 3 : 11H(LUKE)52, 71C11443 et 71H9242. Tous trois
  sont classés `erreur_annotation` par R-7, l'objet direct d'un verbe. Aucun complément prépositionnel n'entrait dans
  le cas de R-20.
- **Points hors relevé.** J'ai décidé 3 étendues que le relevé appariait sans signaler l'écart :
  - 11I72(MALEFACTORS)7, c4 ;
  - 12H13(VISHNU)9, c3 ;
  - 91E12, c1.

  Le guide d'adjudication (§ 4.2 bis) les classe en `erreur_annotation` sur l'étendue seule. Dans les deux premiers
  cas, R-F1 laissait Y indéterminé, à cause du « etc. » compris dans l'étendue.

## 2. Accords rouverts (O-9)

Deux points ont été rouverts, chacun parce que l'accord contredit un texte explicite. Les deux retiennent ma lecture
première ; ils sont à soumettre en priorité au contrôle d'un second arbitre (observation de la vague 2).

| unité | accord rouvert | texte contredit | décision |
|---|---|---|---|
| 73F3564 (fr) | pas de `distincts` entre les anges et l'âme | 5.8 : `distincts` entre « l'agent et le patient d'un verbe non réfléchi » | `distincts` ajouté |
| 41B123 (en) | « combustion » écrit comme référent | 5.6 : « Un nom d'action … : un événement de prédicat le nom » | « combustion » devient un événement, et le point de sorte tombe avec lui |

Hors réouverture, j'ai appliqué la même lettre du 5.8 à un point **en désaccord** : 31A251611 (en), « hand holding the
breast ».

## 3. Accords contraires à une règle née après eux (O-10), non rouverts

À réannoter en v2.2 :

| unité | ce que X et Y écrivent | règle contredite |
|---|---|---|
| 12H13(VISHNU)9 (fr) | « etc. » sans D13 ni disjonction | R-23 |
| 11I72(MALEFACTORS)7 (fr) | « etc. » sans D13 ni disjonction | R-23 |
| 46C5134 (fr) | sorte `entite` pour « voyageur(s) » et « bandit(s), voleur(s) » | R-8 (sorte du singulier) |
| 11HH(MARY MAGDALENE)41 (en) | « in a boat » écrit par le rôle `lieu` | R-3 (relation de la figure vers le lieu) |
| 11S714 (en) | « freedom, 'Libertas' » relevé en D1, avec une union | R-15 (chaîne d'appositions, 'Libertas' clé de nom) |

**Autres accords non rouverts (O-9) où ma lecture première différait.** Le détail est dans le champ
`premiere_differe` des décisions. Ces écarts tiennent à des critères G de ma lecture première, que le guide ne donne
pas :
- noms à complément en un seul type (G5) : 94P34, 11F42122 ;
- types composés que les mots-clés ou le parent appuient : 25G3(INDIAN BANYAN), 22E34, 49L6453 ;
- « de » rendant un « ~ » (G7) : 47D8(GRINDSTONE) ;
- citation en `source_texte` : 71Y2(Eccles. 12:11) ;
- apposition « the Order of the Servites » : 11H(PHILIP BENIZZI) ;
- Ancien et Nouveau Testament en clés de nom : 11I62(GIDEON)5, 11I72(MALEFACTORS)7 ;
- co_agent pour « avec » : 71L232 ;
- D2 avec l'âme : 73F3564 ;
- un événement par figure : 95B(HERO & LEANDER)6 ;
- instrument pour « with rounded cheeks » : 26C6 ;
- patient pour « sur tissu » : 47H521 ;
- ambiguïté intrinsèque : 11H(LUKE)52.

## 4. Ancrage

| mesure | points | part |
|---|---|---|
| décision égale à ma lecture première | 66 sur 88 | 75 % |
| décision égale à ma lecture première, hors accords rouverts | 64 sur 86 | 74 % |
| lecture première égale à X | 46 sur 88 | 52 % |
| lecture première égale à Y | 32 sur 88 | 36 % |

- Ces mesures sont établies point par point, à la main ; le tableau de travail est gardé dans mon brouillon.
- Un point de forme où ma lecture première avait la même lecture que les deux fiches compte comme égal aux deux.
- `premiere_differe` vaut vrai pour 21 unités sur 50. Il est vrai dès que la fiche adjugée s'écarte de ma lecture
  première, y compris sur un accord non rouvert.
- **Écarts à ma lecture première dans le sens des fiches.**
  - Le marquage par implication du parent ou des sœurs : 42A312, 91E12, 49L6453, 11F42122. Je l'avais lu à la lettre ;
    je l'ai élargi au second temps, à la lumière des fiches.
  - `distincts` entre l'agent et le patient : 31A251611.
  - L'étendue d'un D2 jusqu'à l'instrument : 91E12.
  - Le D2 de 95B(HERO & LEANDER)6.

  Cet élargissement du marquage est à surveiller (§ 6).

## 5. Unités non tranchées

Aucune.

## 6. Doutes, et points pour l'orchestrateur ou la v2.2

1. **Sorte d'un nom d'action écrit comme référent (31A4629(ERGOTISM)).**
   - X donne `etat`, Y `processus`. J'ai appliqué R-25 telle qu'écrite (O-17) : un référent singulier sans marque de
     non figuré est `individu`, soit une erreur des deux.
   - L'autre option est le 5.6 (`processus`, ou `etat` si c'est évident), qui vise les événements.
   - C'est voisin de O-7. Une décision de principe changerait ce point.
2. **Événement participant d'un autre événement (41B123).** « combustion » y est l'agent de « liberated ». C'est une
   variable à la fois événement et participant, cas couvert par O-7 (point v2.2).
3. **Le but d'un verbe transitif de transport (73F3564, « porter l'âme au ciel »).** J'ai fait partir la relation de
   l'agent, selon 3.6 (« la figure est l'agent du verbe ») et R-3. Y la faisait partir du patient. Le guide ne décrit
   pas ce cas.
4. **11H(LUKE)52 (fr).** Le français « montrant le portrait à la Madone » et l'anglais « showing the portrait of the
   Madonna » disent deux scènes différentes.
   - X et Y s'accordent sur une seule lecture (la Madone destinataire), et je ne l'ai pas rouverte (O-9).
   - Je juge cet accord fondé sur la grammaire du libellé : un complément du nom s'écrirait « de la Madone ».
   - L'écart des deux langues tient à la ressource, non à l'annotation. Je l'ai tranché d'après la feuille seule.
   - Ma lecture première le tenait pour une ambiguïté intrinsèque.
5. **Fonction d'un D1 sans effet sur Φ (11HH(MARY MAGDALENE)41).** Le désaccord porte sur `coordination_entites` contre
   `composition_scene`. J'ai appliqué la proposition générale de R-11 : désaccord de forme, et la fonction que fixe le
   texte, ici le 3.4 (« with » commun).
   - La parenthèse de R-11 ne cite que enumeration et variante_alternative.
   - Si R-11 devait se lire restrictivement, le point deviendrait une `erreur_annotation` de X.
6. **Le marquage « implique » (§ 6).**
   - J'ai admis une implication par le sens des mots :
     - « wet-nurse » implique l'enfant allaité ;
     - « creation of man » implique « making man » ;
     - « tablettes à écrire » implique un « support d'écriture » ;
     - Marie avec l'enfant implique la Madone.
   - Le guide ne borne pas « implique ». Les fiches, et d'autres arbitres, peuvent le lire plus étroitement. C'est un
     point de cohérence entre lots.
7. **Étendue d'un D2 (2.2, « du premier participant nommé au dernier »).** J'ai compté pour participant un non-figure
   qui a un rôle dans Φ (un instrument, un lieu) :
   - 91E12 ;
   - 11HH(MARY MAGDALENE)41, où l'étendue de la fiche adjugée est corrigée et s'arrête au bateau.

## 7. Écarts entre mon validateur et les fiches des paquets

- Les 100 fiches X et Y des paquets passent mon validateur : schéma, § 10, R-F1, q_ref. 0 écart.
- **Un défaut de mon validateur, trouvé et corrigé pendant ce temps.**
  - Le défaut : il ne lisait pas un atome Prolog cité contenant une apostrophe échappée. Cela vaut pour les deux
    écritures : doublée (`'''s'`, fiche X de 94P34) ou avec barre oblique (`'\'s'`, fiche Y).
  - La conséquence : il rejetait à tort les q_ref des deux fiches de 94P34, et la fiche adjugée tirée de Y.
  - La correction porte sur deux points : la lecture des deux échappements et la normalisation du lemme.
  - Après correction, les 50 lectures premières restent valides. La fiche adjugée de 94P34 garde le q_ref de Y tel
    quel.
