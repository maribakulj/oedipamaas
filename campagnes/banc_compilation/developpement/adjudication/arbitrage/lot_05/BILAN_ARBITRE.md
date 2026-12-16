# Bilan de l'arbitre A5 : lot 05, second temps (guide d'adjudication v2.1, § 4 à § 6)

Date : 15/12/2026. Partition de développement. Les comptes sont produits par un script (`compter.py`, dans le
brouillon de l'arbitre), qui relit les décisions publiées et vérifie qu'elles concordent avec ses données.

## 1. Vue d'ensemble

| | en | fr | total |
|---|---|---|---|
| unités du lot | 23 | 19 | 42 |
| unités décidées (`decisions/`, `adjugees/`) | 23 | 18 | 41 |
| unités non tranchées | 0 | 1 | 1 |
| points décidés | 48 | 37 | 85 |

La strate n'est pas connue de l'arbitre (§ 1). La ventilation par strate se fait par script après la levée de
l'anonymat.

**Contrôles.**
- Les 41 décisions valident le schéma decision-arbitre/2. Leur champ `regles` est limité à R-1…R-27, et leurs
  motifs ont au plus 600 caractères.
- Les 41 fiches adjugées valident le schéma de fiche, le § 10 et R-F1. Leur annotateur est `adjudication`.
- Le q_ref de chaque lecture équivalente est régénéré depuis Φ. Il est fidèle à Φ, et ses variables appartiennent
  toutes à Φ.
- `premiere/` est intacte : `sha256sum -c SCELLE_PREMIERE.sha256` passe. `premiere.empreinte` reprend l'empreinte
  scellée.

## 2. Classements (par point)

| classement | en | fr | total |
|---|---|---|---|
| `erreur_annotation` | 25 | 25 | 50 |
| `desaccord_de_forme` | 15 | 10 | 25 |
| `erreur_des_deux` | 8 | 2 | 10 |
| `intrinseque` | 0 | 0 | 0 |
| `lecture_ajoutee` | 0 | 0 | 0 |

**Fiche fautive** (`erreur_de`, y compris les erreurs des deux) :

| | en | fr | total |
|---|---|---|---|
| X | 18 | 17 | 35 |
| Y | 23 | 12 | 35 |

Les 50 erreurs d'annotation se partagent en 25 de X seul et 25 de Y seul. Le texte retenu se répartit ainsi : X
sur 38 points, Y sur 37, la lecture première sur 10 (les erreurs des deux).

Par unité (une unité compte une fois par classement présent) :
- 31 unités ont au moins une erreur d'annotation ;
- 21 ont au moins un désaccord de forme ;
- 8 ont au moins une erreur des deux.

Aucune ambiguïté intrinsèque n'est retenue, et aucune lecture n'est ajoutée. Ma lecture première de f2408b7c
proposait une l2 intrinsèque ; je l'ai écartée (5.6).

## 3. Ventilation O-11

- Sur 85 points, **62** reposent sur le **texte du guide seul**, avec `regles` vide.
- **23** reposent sur **une règle** :
  - 19 citent une règle R-k dans `regles` ;
  - 4 n'appliquent qu'une règle A5-k, citée dans le motif (O-13).
- Par unité : 18 unités ont au moins un point à règle, et 23 sont au texte seul.
- Règles R-k citées : R-11 (4), R-25 (4), R-3 (3), R-7 (2), R-14 (2), R-15 (2), R-20 (1), R-23 (1).
- Règles A5 appliquées :
  - A5-1 sur 4 points (317adccc, 0b108c2d, 6a6d8cc9, 18e8073f) ;
  - A5-2 sur 2 points (52d70331), qui citent aussi R-15.

## 4. Accords rouverts (O-9, comptés à part)

Six points dans cinq unités. Tous sont classés `erreur_des_deux`, avec la lecture première retenue.

| unité | notation | langue | point | fondement |
|---|---|---|---|---|
| 52d70331 | 24D1(POLARIS) | en | constructions | O-4 (O-14, R-15, A5-2) |
| 52d70331 | 24D1(POLARIS) | en | l1.phi | O-4 (O-14, R-15, A5-2) |
| 21e6b2da | 73D351 | fr | constructions | texte explicite du guide (2.1 D2) |
| 587b567f | 94B155 | en | l1.phi (winged horse) | texte explicite du guide (5.2) |
| c3cb405b | 48A9823 | en | l1.phi (union) | texte explicite du guide (5.2) |
| ebd167c2 | 44BB16511 | en | l1.phi (female ruler) | texte explicite du guide (5.2) |

Les deux points de 52d70331 viennent d'une unité arrivée par O-4. Les quatre autres sont rouverts contre un texte
explicite du guide.

## 5. Accords contraires à une règle née après eux, non rouverts (O-10)

- 51457a4d (71R14231, fr) : « au visage » est en rôle lieu chez X et chez Y, alors que R-3 demande une relation.
- 8b871800 (11I62(JABAL)5, en) et 6e99cd0f (11I63(EVE)5, en) :
  - le D13 « legendary » (tête élidée, R-26) manque ;
  - « Old Testament » est de sorte concept, alors que R-25 donnerait individu (O-16 ne couvre que « antiquité »).
- 91ec8a64 (11I62(JABAL)5, fr) :
  - deux D10 pour une marque répétée (R-12) ;
  - l'étendue du second D10 n'est pas rouverte, puisqu'elle dépend de R-12 ;
  - le D13 « légendaires » manque (R-26) ;
  - « Ancien Testament » est de sorte concept (R-25).
- afa32f70 (45C17, fr) : le Φ de « etc. » est un élément autre conjoint, alors que R-23 demande une disjonction.
- cf26c4f9 (11H(SERVATIUS)12, en) : les participes sont en énumération, ce que R-9 exclurait (O-17).
  - Avis de l'arbitre, versé au motif : la lecture conjointe serait trop étroite.

Il y a 11 entrées dans 6 unités. O-16 est appliquée en outre deux fois : à 6a6d8cc9 (« antiquité », le cas exact
de l'exemplaire) et à 2fb3dd2d (« classical history », traité comme ce cas). R-25 n'est pas appliquée à ces deux
accords.

## 6. Points de rôle (O-15) et points de sorte

**Points de rôle : 9.**
- Patient ou theme au sens strict : 2 points.
  - f2408b7c : la part, patient (R-7), X retenu.
  - c1b4962d : la division, patient (R-7), Y retenu.
- Lieu ou relation (R-3) : 3 points.
  - 51457a4d : Y retenu.
  - 587b567f : X retenu.
  - c1b4962d : X retenu.
- Agent ou theme (R-20) : f6001511, forme, X retenu.
- Agent ou destinataire : f2408b7c, forme, Y retenu.
- Agent ou co_agent ou patient (R-14) : 4ecb98d8, sur deux points (Φ et représentabilité), erreur des deux.

**Points de sorte (R-25), écrits `l1.phi` avec la mention « point de sorte » (O-8) : 3.**
- c1b4962d : « division », individu, Y retenu.
- c3cb405b : « ornament », individu, Y retenu.
- c3cb405b : termes de l'aspect, concept, X retenu.

## 7. Ancrage (§ 6)

Il est jugé point par point sur la valeur disputée. Une valeur « partielle » est la même alternative sur le point,
mais une autre écriture. Par exemple, sur le choix entre un nom et un type, « type lex:old_testament » s'oppose à
« type lex:testament + propriété lex:old ».

**Décision finale contre lecture première.**
- Identiques : **66 / 85** (77,6 %).
- Partielles : 5.
- Différentes : **14** (16,5 %) :
  - 04a926ae ;
  - 2f8c4d84, ×2 ;
  - 2fb3dd2d ;
  - 3233056e (étendue) ;
  - 3c97972c (oc:schutzmantel) ;
  - 51457a4d (D4, D2) ;
  - 77bc78c5, ×3 ;
  - afa32f70 (Φ) ;
  - c15a11e9 (Φ) ;
  - fcf1dbaf.
- Par langue : en 40 / 48, fr 26 / 37.
- `premiere_differe` est vrai pour 25 unités sur 41. Ce champ compte aussi des différences hors des points disputés :
  accords non rouverts, critère abandonné.

**Lecture première contre fiches.**

| la lecture première s'accorde avec | points |
|---|---|
| X | 38 (+3 partiels) |
| Y | 28 (+2 partiels) |
| ni X ni Y | 14 |

- Par langue :
  - en : 18 avec X, 17 avec Y ;
  - fr : 20 avec X, 11 avec Y.
- Dans les 14 cas « ni X ni Y », la décision suit la lecture première 10 fois : ce sont les 10 erreurs des deux.

**Changements d'avis** (détail dans `premiere_differe`) :
- J'abandonne mon critère G-4 (« de Loyola », « de Padoue », « of Capestrano » comme origine) : voir 04a926ae,
  f6001511 et 678309e3.
- J'abandonne le D7 « art » de a2dc736d : la liste des déclencheurs est fermée.
- J'abandonne la lecture intrinsèque ajoutée de f2408b7c.
- Je me range à X ou à Y :
  - 77bc78c5 : `autre`, 3.12 ;
  - 2f8c4d84 : même nature, 2.1 ;
  - 3c97972c : oc:, 5.4 ;
  - c15a11e9 : propriété ;
  - ebd167c2 : relation héritée ;
  - fcf1dbaf : causatif have ;
  - 2fb3dd2d : non distinctif.

## 8. Unité non tranchée (signalée, sans défaut retenu)

**207485a9 (11FF4322, fr).**
- **La difficulté.** Le 4.10 veut que Φ soit la conjonction de la base et de la qualification. Or la qualification
  FF (« l'enfant Jésus à la droite de Marie ») contredit la base (« (Jésus à la gauche de Marie) »). Aucune des sept
  sources ne départage : le parent qualifié et les trois sœurs portent la même contradiction.
- **Les options.**
  - (a) Le 4.10 à la lettre : la conjonction (fiche X).
  - (b) Une ambiguïté intrinsèque : la conjonction et le remplacement (fiche Y).
  - (c) Une règle de principe : la qualification d'une notation à lettres doublées remplace ce qu'elle contredit
    dans la base.
- **Recommandation : (c).** La conjonction littérale rend la notation vide. La règle toucherait aussi 11FF4321,
  11FF4323 et 11FF4324.
- **Ce que je n'écris pas.** Il n'y a ni décision ni fiche adjugée pour cette unité. Je ne retiens par défaut ni X,
  ni Y, ni l'ambiguïté.

## 9. Écarts entre mon validateur et les fiches des paquets

- **c2611d43, X et Y.** Mon analyseur de q_ref rejette l'atome `'\'s'`, qu'il attendait sous la forme `'''s'`.
  SWI-Prolog lit `'\'s'` comme l'atome « 's » (vérifié). L'écart vient donc de mon analyseur, non des fiches. Dans
  la fiche adjugée, le q_ref est régénéré sous la forme doublée.
- **317adccc, Y.** Le D8 attendu manque. Ce n'est pas un défaut du validateur, mais une vraie erreur de Y : c'est le
  point `constructions`, où X est retenu.
- **R-F1.** Mon contrôle ne cherchait d'abord l'union que dans les types et les prédicats. Il rejetait ainsi
  8b871800, 6e99cd0f et 91ec8a64, qui portent une union dans une `propriete`. Je l'ai corrigé. Je l'ai ensuite
  revérifié : 0 échec sur mes 42 lectures premières, et les 9 contre-épreuves sont toujours rejetées.
- **Le relevé.** Il ne signale pas les écarts d'étendue ou de précision entre deux constructions qu'il a appariées.
  Une comparaison par script en a trouvé quatre, que j'ai ajoutés comme points :
  - 3233056e c2.etendue ;
  - 51457a4d c1.etendue ;
  - 3c97972c c2.etendue ;
  - b85b82b6 c2.fonctions, précision designation_d_episode.

## 10. Autres signalements

- **2f8c4d84 (95B(COMAETHO)7, fr).** Le parent français est fautif. C'est un défaut de ressource, non une erreur
  d'annotation, et il n'est classé contre aucune fiche.
- **Règles proposées** (`regles_proposees.md`) :
  - A5-1 : « R ~ X » d'une notation à nom suit le gabarit du 4.9 (un theme, sujets X, aspect R) ;
  - A5-2 : R-15 vaut pour tout individu nommé.
- **Errata.** Aucune décision ne cite un erratum E-1 à E-7. Aucun point n'est classé en erreur d'annotation sur le
  seul fondement de E-3.
