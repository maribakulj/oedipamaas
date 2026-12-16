# Bilan de l'arbitre A1 : partition de développement, lot 01

Second temps de l'adjudication (GUIDE_ADJUDICATION.md, § 4 à § 6), guide d'annotation v2.1. Le fichier est écrit par le script `bilan.py` du brouillon de l'arbitre, à partir des 49 décisions de `decisions/`. Les comptes de classement sont calculés. L'ancrage repose sur un jugement de l'arbitre, point par point, inscrit dans une table du script.

L'arbitre ne connaît ni la strate des unités ni l'identité des annotateurs (§ 1). Les comptes sont donc donnés par langue et par fiche (X, Y). La ventilation par strate et par annotateur se fait par script, après la levée de l'anonymat (§ 6).

## 1. Périmètre

- Unités adjugées : 49 (fr : 23 ; en : 26). Décisions : 49. Fiches adjugées : 49.
- Points adjugés : 86, soit 10 points de marquage (désaccords mineurs, § 2, point 5, comptés à part) et 76 autres.
- Seuls les points en désaccord entre X et Y sont adjugés. Un accord de X et de Y n'est rouvert que s'il contredit un texte explicite du guide (§ 4.3 du guide d'adjudication). Cela concerne 4 points de 4 unités, tous classés `erreur_des_deux` : 31A262321 (en), 33C9 (fr), 92L211 (fr), 92L16 (en).

## 2. Classements

### 2.1 Par classement et par langue

| classement | fr | en | total | dont marquage |
|---|---|---|---|---|
| `erreur_annotation` | 24 | 27 | 51 | 9 |
| `intrinseque` | 0 | 0 | 0 | 0 |
| `erreur_des_deux` | 7 | 5 | 12 | 1 |
| `lecture_ajoutee` | 0 | 0 | 0 | 0 |
| `desaccord_de_forme` | 14 | 9 | 23 | 0 |
| total | 45 | 41 | 86 | 10 |

### 2.2 Erreurs d'annotation, par fiche fautive

| fiche en erreur | fr | en | total | dont marquage | unités touchées |
|---|---|---|---|---|---|
| X | 13 | 11 | 24 | 2 | 19 |
| Y | 11 | 16 | 27 | 7 | 15 |

Erreurs des deux : 12 points dans 6 unités (11 retenant la lecture première, 1 une lecture nouvelle).

### 2.3 Par genre de point

| genre | `erreur_annotation` | `intrinseque` | `erreur_des_deux` | `lecture_ajoutee` | `desaccord_de_forme` | total |
|---|---|---|---|---|---|---|
| constructions | 7 | 0 | 2 | 0 | 0 | 9 |
| fonctions | 4 | 0 | 4 | 0 | 2 | 10 |
| étendue | 3 | 0 | 1 | 0 | 0 | 4 |
| Φ | 21 | 0 | 4 | 0 | 12 | 37 |
| sorte | 0 | 0 | 0 | 0 | 9 | 9 |
| représentabilité | 4 | 0 | 0 | 0 | 0 | 4 |
| ambiguite | 3 | 0 | 0 | 0 | 0 | 3 |
| marquage | 9 | 0 | 1 | 0 | 0 | 10 |

Un point de sorte est écrit `lN.phi`, parce que le motif `point` du schéma decision-arbitre/2 n'admet pas `lN.sorte:eK` (voir § 5.1). Son texte de décision porte la mention « point de sorte ».

### 2.4 Ambiguïté intrinsèque et lectures ajoutées

- Aucun point n'est classé `intrinseque` ni `lecture_ajoutee`.
- 2 fiches adjugées restent `intrinseque` : 11HH(JUSTA & RUFINA)84_fr, 92L71_fr. Dans les deux cas, X et Y gardaient les deux mêmes lectures et s'accordaient sur l'ambiguïté ; aucun point adjugé ne la remet en cause. Pour 11HH(JUSTA & RUFINA)84, la lecture première n'avait qu'une des deux lectures : c'est inscrit dans `premiere_differe`.
- Trois fiches, deux du côté Y et une du côté X, avaient marqué l'unité intrinsèquement ambiguë sans que l'autre le fasse : 12F2123(SUOVETAURILIA) (en, Y), 31A2363 (fr, X) et 73G3261 (fr, Y). Dans les trois cas, une source exclut la lecture de plus. Le point est classé `erreur_annotation`.

## 3. Ancrage

Pour chaque point, la valeur de la lecture première (`valeur_premiere`) est comparée à la décision, puis aux valeurs de X et de Y : `=` identique, `~` partiellement identique (le point a plusieurs composantes et la lecture première n'en partage qu'une partie), `≠` différent. Ce jugement est fait à la main.

| comparaison | = | ~ | ≠ | part de `=` |
|---|---|---|---|---|
| décision / lecture première | 70 | 3 | 13 | 81 % |
| lecture première / X | 36 | 3 | 47 | 42 % |
| lecture première / Y | 29 | 5 | 52 | 34 % |

Sur les 76 points autres que de marquage :

| comparaison | = | ~ | ≠ |
|---|---|---|---|
| décision / lecture première | 61 | 3 | 12 |
| lecture première / X | 29 | 3 | 44 |
| lecture première / Y | 27 | 5 | 44 |

Par classement, décision / lecture première :

| classement | = | ~ | ≠ |
|---|---|---|---|
| `erreur_annotation` | 41 | 2 | 8 |
| `erreur_des_deux` | 11 | 0 | 1 |
| `desaccord_de_forme` | 18 | 1 | 4 |

Points où la décision diffère de la lecture première, en tout ou en partie :

| unité | point | classement | retenue | décision/1re | 1re/X | 1re/Y |
|---|---|---|---|---|---|---|
| 11HH(JUSTA & RUFINA)84_fr | l2.phi | `desaccord_de_forme` | Y | ≠ | ≠ | ≠ |
| 11I62(ISH-BOSHETH)5_fr | l1.phi | `erreur_annotation` | X | ≠ | ≠ | ≠ |
| 11I62(ISH-BOSHETH)5_fr | marquage:e13 | `erreur_des_deux` | nouvelle | ≠ | ≠ | ≠ |
| 11Q7441_fr | l1.phi | `desaccord_de_forme` | Y | ≠ | ≠ | ≠ |
| 12F2123(SUOVETAURILIA)_en | l1.phi | `erreur_annotation` | X | ≠ | ≠ | ≠ |
| 41A3914_fr | l1.phi | `desaccord_de_forme` | Y | ≠ | ~ | ~ |
| 71E127_en | l1.phi | `erreur_annotation` | X | ≠ | ≠ | ~ |
| 73F26121_fr | l1.phi | `erreur_annotation` | Y | ≠ | = | ≠ |
| 73F2911_fr | constructions | `erreur_annotation` | Y | ~ | ≠ | ~ |
| 73G325_en | l1.phi | `erreur_annotation` | Y | ≠ | = | ≠ |
| 73G3261_fr | l1.phi | `desaccord_de_forme` | Y | ~ | ≠ | ~ |
| 92N4_en | l1.phi | `desaccord_de_forme` | Y | ≠ | = | ≠ |
| 95B(HERO & LEANDER)3_fr | constructions | `erreur_annotation` | Y | ≠ | = | ≠ |
| 95B(HERO & LEANDER)79_en | constructions | `erreur_annotation` | Y | ≠ | = | ≠ |
| 95B(HERO & LEANDER)7_fr | l1.phi | `erreur_annotation` | Y | ≠ | ≠ | ~ |
| 96B431_fr | l1.phi | `erreur_annotation` | X | ~ | ~ | ≠ |

**Changements d'avis hors des points adjugés.** 21 décisions sur 49 ont `premiere_differe` à vrai. Le motif est écrit dans chaque décision. Une bonne part de ces écarts porte sur des points où X et Y s'accordent contre la lecture première : ils ne sont pas adjugés et n'entrent pas dans les comptes ci-dessus. Unités : 11HH(JUSTA & RUFINA)84_fr, 11HH(LUCY)34_en, 11I62(ISH-BOSHETH)5_fr, 11Q7441_fr, 12F2123(SUOVETAURILIA)_en, 33C9_fr, 41A3914_fr, 42AA511_en, 42B122_en, 46C57_fr, 71H72_en, 73F26121_fr, 73F2911_fr, 73G325_en, 73G3261_fr, 83(OVID, Metamorphoses III:165-205)_en, 83(OVID, Metamorphoses XIII:429-480)_en, 92N4_en, 95B(HERO & LEANDER)3_fr, 95B(HERO & LEANDER)79_en, 95B(HERO & LEANDER)7_fr.

## 4. Unités non tranchées

Aucune. Aucun désaccord du lot ne repose sur un principe que le guide et le journal laissent ouvert au point de devoir être nommé comme dépendance. Les points de confiance basse sont signalés au § 5.3.

## 5. Signalements

### 5.1 Conflit de schéma : les points de sorte

La consigne demandait un point `<lecture>.sorte:<référent>`. Le motif `point` de decision_arbitre.schema.json (decision-arbitre/2) ne l'admet pas. Il admet seulement `cN.fonctions`, `cN.etendue`, `constructions`, `lN.phi`, `lN.representabilite`, `lectures`, `ambiguite` et `marquage:eN`. Les 9 points de sorte sont donc écrits `lN.phi`. Le texte de leur décision commence par « sorte de … » et porte la mention « point de sorte ». Pour les compter à part sans cette convention textuelle, il faut que l'orchestrateur décide d'étendre le motif du schéma.

### 5.2 Accords de X et de Y contraires à une règle du journal, non rouverts

Ces accords ne sont pas adjugés. La fiche adjugée garde l'écriture commune, et l'unité est signalée pour une éventuelle reprise après l'adoption des règles :

- 71H72 (en) : X et Y donnent au message, objet direct de « sends », le rôle theme. R-7 demande patient. La lecture première avait patient.
- 42B122 (en) : X et Y donnent à « daughter(s) » la sorte entite. R-8 donne la sorte du singulier, individu. La lecture première avait individu.
- 95B(HERO & LEANDER)3 (fr) : X et Y écrivent « exploits majeurs » comme un seul événement à deux agents. R-5, née pour un nom d'action pluriel à plusieurs figures (« deaths »), pourrait demander un événement par figure, mais un exploit commun aux deux est aussi lisible. À voir à la révision de R-5.

### 5.3 Décisions de confiance basse

- 92L211 (fr) : la chaîne de noms et de titres de Cybèle (R-15). Les deux fiches lisent un D1. La décision en fait des appositions, avec un D4 « Mère des Dieux » que les deux fiches omettent. C'est la décision la plus exposée du lot.
- 33C9 (fr) : la précision du deux-points (contexte_restrictif, l'Amour symbolisé par les allégories), que le guide ne règle pas pour ce cas. Les deux fiches sont en erreur sur la fonction.
- 95B(HERO & LEANDER)79 (en) : « veneration, honoured by » lu comme un nom et un participe, donc sans D1 ; l'intention d'une liste d'aspects reste douteuse.
- 95B(HERO & LEANDER)7 (fr) : « en tant que protecteur de », tronqué (le type seul), porte sur les deux figures ; le parent est pris en anglais (erratum E-4).
- 23G2 (en) : « two » reste hors de Φ, si bien que rien ne distingue plus 23G2 de 23G3 (lacune du guide).
- 11H(VINCENT DE PAUL) (en) : la fonction du « and » (coprésence faute de mieux), le D4 « Congregation (of Mission Priests) » et l'exigence des congrégations dans l'image.
- 71E127 (en) et 71E121 (fr), confiance moyenne : Israël est pris pour les Israélites (R-14 pour le rôle).

### 5.4 Erreurs du schéma ou des fiches relevées en validation

Le validateur de l'arbitre, appliqué aux fiches des paquets avant le second temps, rejette :

- côté X, 2 fiches sur 49 : 12F2123(SUOVETAURILIA), pour un rôle rattaché à un référent processus servant d'événement, admis depuis R-10 ; et 92L211, pour la règle R-F1 du § 10 ;
- côté Y, 3 fiches sur 49 : les deux mêmes, plus 73G3261, pour un appui sur le parent sans notation.

Le validateur de l'arbitre est une lecture indépendante du § 10. L'écart avec la validation faite à la constitution des paquets n'a pas été examiné plus avant. Les 49 fiches adjugées passent le schéma et tous les contrôles du § 10.

## 6. Règles et validation

- Journal : `arbitrage/journal_regles_dev.md`, 18 règles (R-1 à R-18), toutes à l'état `proposee`. Chaque décision cite dans `regles` les règles qu'elle applique, et dans `regles_creees` celles qui y sont nées.
- Contrôles exécutés :
  - `vd.py` : 49 décisions sur 49 valides au schéma decision-arbitre/2. L'empreinte de chaque décision est égale à celle du scellé et à celle du fichier. Toute règle citée est listée et figure au journal, et toute règle est née dans sa décision d'origine.
  - `valide.py --adj` : 49 fiches adjugées sur 49 valides au schéma et au § 10.
  - `fidele.py` : aucun écart entre q_ref et Φ dans les lectures `representable_equivalente` des fiches adjugées.
