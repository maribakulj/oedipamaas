# Journal des règles de l'adjudication : partition de développement

Règles nées au second temps du lot 01 (arbitre A1), au format du § 5 de GUIDE_ADJUDICATION.md. Toutes sont à l'état `proposee` : c'est l'orchestrateur qui décide d'une révision du guide. Une règle s'applique aux unités adjugées après elle ; les décisions citent les règles qu'elles appliquent. Les règles ne portent que sur les points en désaccord entre les fiches X et Y ; un accord des deux fiches contraire à une règle n'a pas été rouvert (voir lot_01/BILAN_ARBITRE.md).

## R-1

- **Énoncé.** Un nom se lemmatise au singulier en gardant le genre du mot du libellé : « martyres » donne lex:martyre, « la sainte » lex:sainte (non lex:martyr, lex:saint). Les adjectifs ne sont pas visés par cette règle.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (normalisation des lemmes).
- **Motif.** La normalisation fixe du 5.2 énumère ce qui change (casse, nombre, infinitif, soulignés) et ne dit rien du genre ; deux fiches écrivaient la même lecture avec lex:martyr et lex:martyre. Garder le mot du libellé est l'écriture qui ne choisit rien.
- **Date et unité d'origine.** 15/12/2026 ; 11HH(JUSTA & RUFINA)84 (fr), feuille c464c93d.
- **Unités où elle est appliquée.** 11HH(JUSTA & RUFINA)84 (fr).
- **État.** `proposee`.

## R-2

- **Énoncé.** Quand la clé de notation nomme plusieurs figures jointes par « & » (« JUSTA & RUFINA », « HERO & LEANDER »), chaque figure reçoit d'abord sa part de la clé (JUSTA ; RUFINA), puis la forme du libellé si elle diffère (JUSTE) ; une forme identique ne se répète pas (HERO).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.3 (ordre des clés, point 1) ; erratum E-3.
- **Motif.** Le point 1 du 5.3 demande la clé de notation « telle quelle », ce que le motif cle_nom refuse (E-3) et qui nommerait deux figures d'une seule clé. Les fiches divergeaient (clé omise ou partagée).
- **Date et unité d'origine.** 15/12/2026 ; 11HH(JUSTA & RUFINA)84 (fr), feuille c464c93d.
- **Unités où elle est appliquée.** 11HH(JUSTA & RUFINA)84 (fr), 95B(HERO & LEANDER)3 (fr), 95B(HERO & LEANDER)7 (fr).
- **État.** `proposee`.

## R-3

- **Énoncé.** Un complément de lieu introduit par une préposition (le but, l'origine ou le lieu d'un déplacement ou d'une position : « to the synagogue », « at company station », « on one leg ») s'écrit par une relation lex:<préposition> de la figure vers le lieu ; si le libellé ne dit pas la figure, la relation part de l'événement. Il ne s'écrit ni par le rôle lieu, ni par une figure ajoutée.
- **Paragraphe complété.** GUIDE_ANNOTATION § 3.6 (origine, but et lieu d'un déplacement) et § 5.6.
- **Motif.** Le 3.6 écrit ces compléments par des relations de la figure, mais ne dit pas quoi faire quand la figure n'est pas dite ; les fiches employaient tantôt le rôle lieu, tantôt une relation, tantôt une figure inventée.
- **Date et unité d'origine.** 15/12/2026 ; 12A751 (en), feuille 0251b6af.
- **Unités où elle est appliquée.** 12A751 (en), 31A262321 (en), 45B13 (en).
- **État.** `proposee`.

## R-4

- **Énoncé.** Un référent qui porte un type de catégorie au pluriel de gabarit et un type d'espèce (« fruits : figue », « arbres : avocatier ») prend la sorte que donne le mot de l'espèce : individu s'il est au singulier.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.13 (sorte d'un référent) et § 4.3 (catégorie).
- **Motif.** Le 5.13 donne individu au singulier et entite au pluriel, sans dire quel mot compte quand un même référent en porte deux de nombre différent ; le pluriel de la catégorie est celui du gabarit commun aux sœurs.
- **Date et unité d'origine.** 15/12/2026 ; 25G21(FIG) (fr), feuille ec6fee78.
- **Unités où elle est appliquée.** 25G21(FIG) (fr), 25G3(AVOCADO) (fr), 25G41(ORCHID) (fr).
- **État.** `proposee`.

## R-5

- **Énoncé.** Un nom d'action au pluriel dont le complément coordonne plusieurs figures (« the deaths of Polydorus and Polyxena ») s'écrit par un événement par figure, chacune dans son rôle ; les variables d'événement ne sont pas distinctes, si bien qu'un événement commun reste couvert.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (noms d'action) et § 5.5.
- **Motif.** Un seul événement à plusieurs patients exige une action commune que le libellé ne dit pas ; le 5.6 ne dit pas comment écrire un nom d'action pluriel à plusieurs compléments.
- **Date et unité d'origine.** 15/12/2026 ; 83(OVID, Metamorphoses XIII:429-480) (en), feuille d4525625.
- **Unités où elle est appliquée.** 83(OVID, Metamorphoses XIII:429-480) (en).
- **État.** `proposee`.

## R-6

- **Énoncé.** Une capitale écrite sans accent (« l'Ame ») reprend son accent au lemme (lex:âme).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (accents gardés).
- **Motif.** Le 5.2 garde les accents ; l'absence d'accent sur une capitale est typographique, et deux fiches écrivaient lex:ame et lex:âme.
- **Date et unité d'origine.** 15/12/2026 ; 11D511 (fr), feuille d47cfbec.
- **Unités où elle est appliquée.** 11D511 (fr).
- **État.** `proposee`.

## R-7

- **Énoncé.** L'objet direct d'un verbe transitif (« jouant un instrument ») tient le rôle patient, comme le complément d'objet d'un nom d'action.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (rôles).
- **Motif.** Le 5.6 fixe patient pour le complément d'objet d'un nom d'action, non pour l'objet d'un verbe ; les fiches hésitaient entre patient et theme.
- **Date et unité d'origine.** 15/12/2026 ; 48CC7523 (fr), feuille 25082dfd.
- **Unités où elle est appliquée.** 48CC7523 (fr), 71E127 (en).
- **État.** `proposee`.

## R-8

- **Énoncé.** Un nom à pluriel facultatif (« clavier(s) », « Ker(es) ») prend la sorte de son singulier.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.13 (sorte) et § 5.5 (« (s) »).
- **Motif.** Le 5.5 dit que « (s) » ne compte pas, sans dire la sorte ; le singulier est le mot écrit, le pluriel une option.
- **Date et unité d'origine.** 15/12/2026 ; 48CC7523 (fr), feuille 25082dfd.
- **Unités où elle est appliquée.** 48CC7523 (fr), 92N4 (en).
- **État.** `proposee`.

## R-9

- **Énoncé.** L'énumération demande des termes qui sont des groupes nominaux nus. Des termes qui portent chacun un article (« a boar, a ram and a bull »), ou qui ne sont pas des groupes nominaux (des participes d'état d'une même figure : « couché sur un flanc, étendu »), l'excluent : le libellé est la source qui l'écarte.
- **Paragraphe complété.** GUIDE_ANNOTATION § 3.1 (reconnaissance de l'énumération) et § 8.2.
- **Motif.** Le 3.1 donne la reconnaissance sans dire si son défaut exclut l'énumération ; deux fiches gardaient une lecture disjonctive faute de source extérieure au libellé.
- **Date et unité d'origine.** 15/12/2026 ; 12F2123(SUOVETAURILIA) (en), feuille 31b99c28.
- **Unités où elle est appliquée.** 12F2123(SUOVETAURILIA) (en), 31A2363 (fr).
- **État.** `proposee`.

## R-10

- **Énoncé.** Un nom propre de rite ou d'événement apposé à un nom d'action (« 'Suovetaurilia', offering of … ») s'écrit par un seul référent de sorte processus, qui porte le nom et le nom d'action en élément type, et qui sert d'événement aux rôles.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.13, § 5.3, § 5.6 ; décision 6 de l'orchestrateur (variable événement et référent).
- **Motif.** Un nom propre ne peut pas porter un élément evenement, et le 5.13 veut un référent par figure : sans cette écriture, le nom et l'offrande restent sans lien. Le guide (7.1) ne dit pas la sorte d'une telle variable.
- **Date et unité d'origine.** 15/12/2026 ; 12F2123(SUOVETAURILIA) (en), feuille 31b99c28.
- **Unités où elle est appliquée.** 12F2123(SUOVETAURILIA) (en).
- **État.** `proposee`.

## R-11

- **Énoncé.** Un désaccord sur la fonction d'un D1 qui ne change pas Φ (enumeration ou variante_alternative, une même union) est un désaccord de forme ; la fonction retenue est celle que fixe la règle de départage du 3.2 (« / » n'y est pas « or »).
- **Paragraphe complété.** GUIDE_ADJUDICATION § 4.2 bis ; GUIDE_ANNOTATION § 3.2 (départage).
- **Motif.** Le § 4.2 bis traite ainsi les précisions (décision 2 de l'orchestrateur), non les fonctions ; le 3.2 dit lui-même que le Φ est le même.
- **Date et unité d'origine.** 15/12/2026 ; 11I62(ISH-BOSHETH)5 (en), feuille 469b7b8e.
- **Unités où elle est appliquée.** 11I62(ISH-BOSHETH)5 (en), 11I62(ISH-BOSHETH)5 (fr).
- **État.** `proposee`.

## R-12

- **Énoncé.** Une marque entre parenthèses répétée à l'identique dans le libellé ne donne qu'une construction, d'étendue la marque seule ; Φ garde un élément par occurrence, chacun à sa place (dans l'aspect d'un theme s'il y est).
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1, § 2.2 (une étendue, un déclencheur) et § 5.1.
- **Motif.** Le 2.2 donne la même étendue aux deux occurrences et le 2.1 interdit deux constructions du même déclencheur sur la même étendue, alors que le 5.1 veut dans Φ tout ce que dit le libellé.
- **Date et unité d'origine.** 15/12/2026 ; 11I62(ISH-BOSHETH)5 (fr), feuille 068fbe36.
- **Unités où elle est appliquée.** 11I62(ISH-BOSHETH)5 (fr).
- **État.** `proposee`.

## R-13

- **Énoncé.** Le complément infinitif d'un verbe d'incitation ou d'ordre (« encourager à », « ordonner de ») est un contenu non figuré, écrit comme un discours rapporté : un référent concept, rôle theme, de type le contenu ; ni son événement ni ses participants ne sont écrits, et ils ne comptent pas pour un D2.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (discours rapporté) et § 2.1 (D2).
- **Motif.** Le 5.6 ne traite que la parole ; les fiches figuraient tantôt l'action ordonnée, que des sœurs couvrent par ailleurs (le voyage, la mise à mort).
- **Date et unité d'origine.** 15/12/2026 ; 73F2911 (fr), feuille 13bd446c.
- **Unités où elle est appliquée.** 71I232 (fr), 73F2911 (fr).
- **État.** `proposee`.

## R-14

- **Énoncé.** L'adversaire d'une action (« against X », « contre X ») est un participant de l'événement : rôle patient, non une relation.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (un rôle par participant).
- **Motif.** Le guide n'emploie une relation que pour ce qui n'a pas de rôle (le compagnon, le lieu d'un déplacement) ; il n'a pas de rôle d'adversaire, et les fiches écrivaient une relation lex:against de la figure ou de l'événement.
- **Date et unité d'origine.** 15/12/2026 ; 71E127 (en), feuille 685d0db9.
- **Unités où elle est appliquée.** 71E127 (en).
- **État.** `proposee`.

## R-15

- **Énoncé.** Une suite de noms et de titres d'une même figure séparés par des virgules (« Cybèle, Rhéa Cybèle, Grande Déesse, Mère des Dieux », « Bacchus (Dionysus), Liber ») est une chaîne d'appositions, non un D1 : les noms sont des clés ; une désignation dont la tête est un nom commun (« Grande Déesse », « Mère des Dieux ») est un type, avec ses propriétés et ses déclencheurs (un D4 pour un nom de parenté et son complément) ; seule une épithète adjectivale (« le Grand », « the Elder ») est un surnom.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (apposition) et § 5.3 (noms, titres, surnoms).
- **Motif.** Le 2.1 exclut l'apposition mais compte la virgule entre noms ; le 5.3 distingue titre, surnom et nom commun à majuscule sans trancher pour « Grande Déesse ». Les fiches relevaient un D1 de synonymes sans union possible.
- **Date et unité d'origine.** 15/12/2026 ; 92L211 (fr), feuille a7057432.
- **Unités où elle est appliquée.** 92L16 (en), 92L211 (fr).
- **État.** `proposee`.

## R-16

- **Énoncé.** Un gérondif anglais en -ing (« learning to walk ») est une forme du verbe : son lemme est l'infinitif (lex:learn_to_walk).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (verbes à l'infinitif).
- **Motif.** Le 5.2 garde un nom d'action tel quel et met les verbes à l'infinitif, sans dire où range le gérondif.
- **Date et unité d'origine.** 15/12/2026 ; 42AA511 (en), feuille 16cf738b.
- **Unités où elle est appliquée.** 42AA511 (en).
- **État.** `proposee`.

## R-17

- **Énoncé.** Les participants de deux verbes coordonnés, désignés par deux noms différents (« ressuscite des morts et guérit des malades »), sont deux figures : distincts entre eux.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.8 (distinction des référents).
- **Motif.** La liste du 5.8 ne cite pas ce cas ; sans distincts, un seul référent pourrait satisfaire les deux noms (3.3).
- **Date et unité d'origine.** 15/12/2026 ; 73F26121 (fr), feuille 9609632f.
- **Unités où elle est appliquée.** 73F26121 (fr).
- **État.** `proposee`.

## R-18

- **Énoncé.** Une incarnation, un avatar ou une forme d'un être (« 5th incarnation of Vishnu ») n'est pas une figure distincte de lui : pas de distincts entre eux, même quand un D4 les relie.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.8 (jamais entre une figure et son apparence) et § 3.7.
- **Motif.** Le 3.7 écrit distincts entre possesseur et possédé ; le 5.8 l'exclut entre une figure et sa propre apparence. Avec distincts, l'image devrait montrer le dieu à côté de son incarnation.
- **Date et unité d'origine.** 15/12/2026 ; 12H13(VAMANA)11 (en), feuille c217dd8f.
- **Unités où elle est appliquée.** 12H13(VAMANA)11 (en).
- **État.** `proposee`.


# Vague 2 (lots 02, 03, 04 ; arbitres A2, A3, A4), fusion par l'orchestrateur le 15/12/2026
Les règles ci-dessous ont été proposées pendant la vague 2, le journal R-1 à R-18 étant figé (O-12). Elles reçoivent ici leur numéro R (O-13) ; les décisions de la vague 2 les citent sous leur numéro d'arbitre, dans le motif. Le texte de chaque règle est repris tel quel de `lot_NN/regles_proposees.md` ; seul le titre change. Elles s'appliquent aux unités adjugées après cette fusion (vague 3 et suivantes).

## Table de correspondance (O-13)

| règle d'arbitre | numéro au journal | lot |
|---|---|---|
| A2-1 | R-19 | 02 |
| A2-2 | R-20 | 02 |
| A2-3 | R-21 | 02 |
| A3-1 | R-22 | 03 |
| A3-2 | R-23 | 03 |
| A3-3 | R-24 | 03 |
| A3-4 | R-25 | 03 |
| A4-1 | R-26 | 04 |
| A4-2 | R-27 | 04 |

## Notes de l'orchestrateur sur la fusion

- Aucune contradiction trouvée entre ces règles ni avec R-1 à R-18. R-21 étend R-15 au point-virgule ; R-22 traite « (or Y) » d'un même nom comme une clé ; R-25 encadre la sorte `concept` et englobe R-13 et R-27 ; R-27 restreint R-7 (le contenu d'une parole n'est pas un patient).
- R-20 classe en désaccord de forme un désaccord patient/theme sur un complément prépositionnel d'objet, alors que les décisions du lot 01 fondées sur R-7 classent un désaccord patient/theme en `erreur_annotation`. Les décisions ne sont pas réécrites ; dans les comptes, les points de rôle sont rapportés à part (dépendance nommée : « classement des désaccords de rôle »), et la v2.2 devra trancher.

## R-19 (proposée comme A2-1)

- **Énoncé.**
  - Le cas visé : un mot de rubrique du 4.9 (story, histoire, life-story, vie, scenes, scènes…) suivi de « of » ou « de » et d'une figure, hors du préfixe de gabarit entre parenthèses. Exemples : « story of Saul », « histoire d'Esther ».
  - La construction : le D4 se relève, selon la lettre du 2.1.
  - Φ s'écrit comme le mot de rubrique d'un tiret (4.9) : un `theme` dont la figure est le sujet, et dont le mot de rubrique et la relation `lex:of` ou `lex:de` forment l'aspect (L1).
  - Deux écritures sont écartées :
    - la possession littérale, c'est-à-dire un référent « histoire » figuré, distinct de la figure ;
    - la seule figure, sans le mot de rubrique.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.9 (mot de rubrique), § 3.7 (D4 et générique), § 2.1 (préfixe « (story of) »).
- **Motif.**
  - La lecture littérale est trop étroite, par le § 8.2 (source `enfants`) :
    - pour 71G, les enfants 71G1 « Saul chosen as king (1 Samuel 9-12) » et 71G4 « further achievements of Saul » relèvent de la notation sans montrer d'objet « histoire » ;
    - pour 71Q, ce sont les enfants 71Q2 « Esther devient reine (Esther 1 - 2:20) » et 71Q6 « Esther devant Assuérus (Esther 5:1-4) ».
  - La lecture `theme` couvre ces enfants.
  - La seule figure retire un mot que le libellé dit (5.1). Le 2.1 n'exempte que le préfixe entre parenthèses.
  - Un enfant qui ne nomme pas la figure (71Q4 « le complot d'Aman contre les Juifs ») n'est couvert par aucune des lectures, puisque le sujet d'un `theme` est conjoint. Il n'exclut donc rien, conformément à la consigne de l'orchestrateur sur le § 8.2.
- **Date et unité d'origine.** 15/12/2026 ; 71G (en), feuille d532922d.
- **Unités où elle est appliquée.** 71G (en) ; 71Q (fr), feuille 3a18804c.
- **État.** `proposee`.

## R-20 (proposée comme A2-2)

- **Énoncé.**
  - Le cas visé : le complément prépositionnel d'un verbe ou d'une locution verbale, quand l'autre langue le rend par un objet direct. Exemples : « renonce au monde » / « renounces the world » ; « makes accusations about Judas Maccabeus » / « accuse Judas Maccabée ».
  - Ce complément tient le rôle `patient`, comme l'objet direct (R-7). Le rôle `theme` reste au contenu d'une parole (5.6).
  - Un désaccord patient/theme sur un tel complément est un désaccord de forme : les deux fiches lisent la même scène.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (rôles) ; R-7 ; GUIDE_ADJUDICATION § 4.2.
- **Motif.**
  - Le guide ne dit pas le rôle d'un complément prépositionnel d'objet.
  - Le rôle n'est pas un point de lecture (8.1), et l'autre langue montre la fonction d'objet.
  - Sans critère, ce choix resterait arbitraire d'une fiche à l'autre.
- **Date et unité d'origine.** 15/12/2026 ; 11H(ALOYSIUS GONZAGA)33 (fr), feuille c25f6902.
- **Unités où elle est appliquée.** 11H(ALOYSIUS GONZAGA)33 (fr) ; 71Z18 (en), feuille be5937cd.
- **État.** `proposee`.

## R-21 (proposée comme A2-3)

- **Énoncé.**
  - Le cas visé : un point-virgule entre deux désignations d'une même figure, par exemple son nom avec ses appositions et le nom qu'un auteur cité lui donne : « Borée (Aquilo), le vent du nord; 'Boreo overo Aquilone' (Ripa) ».
  - Ce point-virgule sépare des appositions, comme la virgule de R-15 : pas de D1. Chaque nom est une clé (5.3).
  - Qu'il s'agit d'une même figure se montre par une source de la feuille : des enfants qui ne traitent que d'elle, ou des mots-clés qui donnent les deux noms.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D1, apposition), § 5.3 (clés) ; R-15.
- **Motif.**
  - R-15 ne vise que la virgule. Sans cette extension, le D1 demanderait une union, que des clés de nom ne peuvent porter.
  - L'unité 92E51 (fr) est venue par O-4, pour cette non-conformité R-F1 des deux fiches.
  - Elle a été décidée avec les règles en vigueur (O-14).
- **Date et unité d'origine.** 15/12/2026 ; 92E51 (fr), feuille 90315b94.
- **Unités où elle est appliquée.** 92E51 (fr).
- **État.** `proposee`.

## R-22 (proposée comme A3-1)
- **Énoncé.** Un autre nom d'une même figure donné entre parenthèses et introduit par « or », « ou » (« Simon Zelotes
  (or Simon the Canaanite) ») est une variante du nom : une clé (5.3), non un D1. Cela vaut quand l'autre langue le
  rend par un surnom ou une variante sans « ou » (« dit le Cananéen »). Un « or » qui ouvre une vraie alternative entre
  deux figures ou deux structures reste un D1 (3.2).
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (déclencheurs : « or » d'une part, variantes d'un nom entre
  parenthèses d'autre part) ; § 3.2 (contre-indice : « or » d'explication) ; § 5.3.
- **Motif.** Le 2.1 compte « or » parmi les déclencheurs et exclut aussi les variantes d'un nom entre parenthèses, sans
  dire lequel l'emporte ; il ne réserve le « or » que pour un nom commun. Relevé en D1, une alternative de noms n'a ni
  union ni disjonction possible (R-F1), alors que la liste de clés dit déjà l'alternative.
- **Date et unité d'origine.** 15/12/2026 ; 11H(SIMON) (en), feuille 6fa71380.
- **Unités où elle est appliquée.** 11H(SIMON) (en).
- **État.** `proposee`.

## R-23 (proposée comme A3-2)
- **Énoncé.** « etc. » à la fin d'une liste se traite comme « and others » (3.1) : un D13 sur « etc. », précision
  `autre`, avec une restitution (« et autres du même genre ») ; dans Φ, une disjonction entre ce que disent les termes
  nommés et un élément `autre` (« un autre … du même genre »). La lecture est `representable_seulement_plus_forte` si
  le reste s'écrit dans le langage (Q : l'un des termes nommés).
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D13), § 3.1 (« and others »), § 3.11, § 7.2.
- **Motif.** Le 3.1 décrit « and variants », « and similar », « and others », non « etc. » ; les fiches le relevaient
  ou non, et aucune ne l'écrivait dans Φ, ce qui rend la lecture trop étroite quand des enfants couvrent d'autres termes
  (47C52 « consolidating », 47C56 « blunting » sous « smoothing, polishing, etc. »).
- **Date et unité d'origine.** 15/12/2026 ; 91B1119 (fr), feuille b83f2972.
- **Unités où elle est appliquée.** 91B1119 (fr), 47C5 (en).
- **État.** `proposee`.

## R-24 (proposée comme A3-3)
- **Énoncé.** Après le tiret d'un libellé de notation à nom (« X - aspect »), un nom relationnel qui n'est ni un nom
  d'action ni un mot de rubrique (« progéniture, compagnon(s), suite ») se lit avec X pour possesseur : une relation
  `lex:de` (`lex:of`) du terme vers X, et `distincts`, sans `mots` (le libellé n'a pas de préposition).
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.9 (« l'aspect se lit avec X pour participant ») et § 3.7.
- **Motif.** Le 4.9 ne dit l'écriture que pour un nom d'action (événement) et un mot de rubrique (theme) ; les fiches
  laissaient le terme sans lien (5.8) ou en faisaient un theme. Les sœurs qui écrivent l'aspect en toutes lettres le
  rattachent à X par « de » (« les amours de Saturne », « souffrance, mésaventures de Saturne »).
- **Date et unité d'origine.** 15/12/2026 ; 91B1119 (fr), feuille b83f2972.
- **Unités où elle est appliquée.** 91B1119 (fr).
- **État.** `proposee`.

## R-25 (proposée comme A3-4)
- **Énoncé.** La sorte `concept` (5.13 : « ce qui n'est pas figuré ») se donne à un référent que le libellé marque comme
  non figuré : l'aspect d'un theme (« ~ », mot de rubrique), le contenu d'une parole ou d'un ordre (5.6, R-13), la
  cause ou le but introduits par « pour », « for », « because of ». Sans une telle marque, un référent nommé au
  singulier est `individu`, au pluriel ou par un nom collectif `entite` (5.13).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.13 (la sorte d'un référent).
- **Motif.** Le 5.13 définit concept par « ce qui n'est pas figuré » et ne donne que deux exemples ; les fiches
  divergeaient sur des noms au singulier sans marque (« caution », « chemin de la croix », « 'commedia dell'arte' »).
  Sans critère tiré du libellé, la sorte dépend du sens que l'annotateur prête au mot.
- **Date et unité d'origine.** 15/12/2026 ; 48C8543 (en), feuille 85464687.
- **Unités où elle est appliquée.** 48C8543 (en), 92C5911 (fr), 44G3191 (fr), 73D431 (fr).
- **État.** `proposee`.

## R-26 (proposée comme A4-1)

- **Énoncé.** Un terme coordonné ne se lit pas toujours sans un complément (ou une tête) que le libellé n'écrit qu'avec
  un autre terme : c'est le cas d'une préposition sans son complément (« avant et après la production »). Ce terme donne :
  - un D13 sur lui-même, avec la précision `tete_elidee` si c'est la tête qui manque, `autre` si c'est le complément ;
  - la restitution (« avant la production et après la production ») ;
  - un Φ qui est la lecture restituée : chaque terme restitué est un type composé dans l'union (5.2).

  Un terme complet par lui-même (« à la religion et au bien-être physique ») ne donne pas de D13 : la portée d'un
  complément commun y est un point de portée (3.11). Le complément commun reste hors de l'étendue du D1 (2.2).
- **Paragraphe complété.** GUIDE_ANNOTATION § 3.11 (reconnaissance de l'ellipse), § 2.2 (D1 sans le complément
  commun), § 5.2 (termes composés d'une union restituée).
- **Motif.** Le 2.2 retire le complément commun de l'étendue du D1, sans dire s'il fait une ellipse. Le 3.11 ne nomme
  que l'élision d'une tête ou d'un modificateur. Les fiches divergeaient :
  - l'une relevait un D13, l'autre non ;
  - l'une écrivait les prépositions comme des propriétés de leur complément, ce que le 5.2 exclut (un complément est
    une relation).

  La restitution donne une écriture représentable, conforme au modèle « armes à manche et d'hast » (45C14).
- **Date et unité d'origine.** 15/12/2026 ; 47F (fr), feuille e4b31cf7.
- **Unités où elle est appliquée.** 47F (fr).
- **État.** `proposee`.

## R-27 (proposée comme A4-2)

- **Énoncé.** L'objet d'un verbe ou d'un nom d'action de parole est le contenu de la parole. Sont visés notamment
  « annoncer », « annonce », « demander », « ask » (« l'annonce … de la naissance de Samson », « demander le chemin »).
  Ce contenu s'écrit comme un discours rapporté (5.6) :
  - un référent de sorte `concept`, rôle `theme`, de type le contenu ;
  - sans son événement ni ses participants, qui ne comptent pas pour un D2.

  R-7 (l'objet direct en patient) ne s'applique pas à ce contenu.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (discours rapporté), § 5.13 (sorte concept) ; journal R-7, R-13.
- **Motif.** Le 5.6 n'illustre le discours rapporté que par des verbes de dire suivis d'une proposition (« dit de
  prendre garde », « says: … »), et R-13 ne l'étend qu'aux verbes d'ordre à complément infinitif. Les fiches
  divergeaient :
  - l'une écrivait le contenu d'une annonce comme un événement figuré (la naissance, Samson patient), alors que la sœur
    71F315 couvre la naissance figurée ;
  - pour l'objet de « demander », l'une écrivait un patient, l'autre un theme, sur un référent individu.
- **Date et unité d'origine.** 15/12/2026 ; 71F311 (fr), feuille 4b2c07ad.
- **Unités où elle est appliquée.**
  - 71F311 (fr) : le contenu de l'annonce.
  - 46C5131 (fr) : le rôle theme.

  À 46C5131, la sorte `concept` que la règle demande pour le chemin n'est pas appliquée : l'accord des deux fiches
  (sorte individu) est antérieur à la règle, et il n'est pas rouvert (O-10).
- **État.** `proposee`.


# Vague 3 (lots 05, 06, 07 ; arbitres A5, A6, A7), fusion par l'orchestrateur le 15/12/2026
Les règles ci-dessous ont été proposées pendant la vague 3, le journal R-1 à R-27 étant figé (O-12 ; sha256 58e44c51…f7f, copie dans `journal_regles_dev.vague2.md`). Elles reçoivent ici leur numéro R (O-13) ; les décisions de la vague 3 les citent sous leur numéro d'arbitre, dans le motif. Le texte de chaque règle est repris tel quel de `lot_NN/regles_proposees.md` ; seul le titre change. Elles s'appliquent aux unités adjugées après cette fusion (vague 4 et suivantes).

## Table de correspondance de la vague 3 (O-13)

| règle d'arbitre | numéro au journal | lot |
|---|---|---|
| A5-1 | R-28 | 05 |
| A5-2 | R-29 | 05 |
| A6-1 | R-30 | 06 |
| A6-2 | R-31 | 06 |
| A6-3 | R-32 | 06 |
| A6-4 | R-33 | 06 |
| A7-1 | R-34 | 07 |
| A7-2 | R-35 | 07 |
| A7-3 | R-36 | 07 |

## Notes de l'orchestrateur sur la fusion de la vague 3

- **R-28 (A5-1) et R-33 (A6-4) disent la même chose** sur « R ~ X » / « R ~ G » d'une notation à nom : un seul `theme`, de sujets la figure, d'aspect la rubrique ; le 4.3 littéral est écarté. Elles sont nées indépendamment dans deux lots, et l'arbitre A7 a adopté le même critère en lecture première (son G4). R-28 est la forme générale, R-33 le cas du mot de rubrique ; elles ne se contredisent pas. R-34 (A7-1) range sous le même gabarit l'aspect formé sur « life » / « vie ». La contradiction 4.3/4.9 du guide est un point v2.2.
- R-29 étend R-15 à tout individu nommé ; R-30 restreint le D4 dans Φ (pas de possession devant un nom d'action, comme le 3.7 pour « of », « de ») ; R-31 écrit la succession et le but entre événements figurés par un élément `autre` (lecture non représentable) ; R-32 précise le § 6 pour un parent fait d'une liste ; R-35 garde une locution prépositionnelle entière ; R-36 écrit le « with » régi par un verbe en rôle `instrument`.
- Aucune contradiction trouvée entre ces règles ni avec R-1 à R-27. Points de cohérence entre lots restés ouverts (comptés à part, v2.2) : conflit entre la fiche exemplaire 98B(HYPERIDES)68 et R-25 (O-16) ; portée de R-9 (O-17) ; sorte d'un nom d'action écrit comme référent (31A4629(ERGOTISM), R-25 contre 5.6) ; lecture de « implique » au § 6 pour le marquage ; étendue d'un D2 ; classement des rôles (O-15) ; base et qualification FF contradictoires (O-18).

## R-28 (proposée comme A5-1)

- **Énoncé.** Le libellé d'une notation à nom entre parenthèses peut avoir la forme « R ~ X », où X est le nom, ou
  « R ~ G », où G est le générique qui reprend X (« saint », « personnage », « male saint »…). Ce libellé suit le
  gabarit du 4.9 : un seul theme, de sujets X (avec le générique comme type sur X), et d'aspect les éléments de R. Le
  4.3 littéral ne s'applique pas : il ne fait ni de R le sujet, ni de « ~ G » un second theme.
- **Paragraphes complétés.** 4.3 (règle du « ~ »), 4.9 (gabarits, générique = type sur X), 8.1.
- **Motif.** Le 4.3 donne Φ = theme, de sujets les éléments de X et d'aspect les éléments de Y. Appliqué à la lettre à
  « aspects particuliers ~ Ève » ou à « mort ~ personnage », il prend la rubrique pour sujet, ou le générique pour un
  second objet. Il perd alors ce que dit le 4.9 : le générique qualifie la figure nommée. Les deux paragraphes
  s'opposent sur la même forme de libellé, et le guide ne dit pas lequel prévaut. Pour les notations à nom, la
  rubrique est un aspect de la figure, non une chose représentée à part.
- **Date et unité d'origine.** 15/12/2026, unité 317adccc (11I63(EVE)3, fr).
- **Unités où la règle est appliquée.** 317adccc (11I63(EVE)3, fr), 0b108c2d (11H(JOHN THE BAPTIST)1, fr),
  6a6d8cc9 (98B(SOCRATES)7, fr), 18e8073f (11H(BARLAAM & JOSAPHAT)8, en). Quatre points `l1.phi`, classés
  `erreur_annotation`.
- **État.** `proposee`.

## R-29 (proposée comme A5-2)

- **Énoncé.** R-15 lit une chaîne « Nom, désignation » d'une même figure comme une apposition : ce n'est pas un D1,
  le nom est un nom et la désignation dont la tête est un nom commun est un type (5.3). Cette lecture vaut pour tout
  individu nommé, figure humaine ou non : un astre, un lieu, un objet singulier.
- **Paragraphe complété.** 2.1 (exclusion de l'apposition), à travers R-15.
- **Motif.** R-15 parle d'une « même figure ». Le critère qui la fonde, la désignation d'un seul individu par un nom
  puis par une description, ne dépend pas de ce que l'individu soit une personne. Sans l'extension, « Polaris, Pole
  star » deviendrait une énumération, ou un nom à deux clés. Or un nom ne peut entrer dans une union, et « Pole star »
  n'est pas un nom propre.
- **Date et unité d'origine.** 15/12/2026, unité 52d70331 (24D1(POLARIS), en). Cette unité est venue par O-4 :
  l'accord est rouvert selon O-9 et O-14.
- **Unités où la règle est appliquée.** 52d70331 seulement : deux points, `constructions` et `l1.phi`, classés
  `erreur_des_deux`.
- **État.** `proposee`.

## R-30 (proposée comme A6-1)

- **Énoncé.** Un « 's » ou un déterminant possessif devant un nom d'action (« Abijah's war », « son choix ») est un
  déclencheur D4, relevé à la lettre du 2.1. Dans Φ, il ne donne pas de possession : le possesseur prend le rôle que le
  5.6 donne au complément du nom d'action (agent, patient), sans relation `lex:'s`, `lex:of` ni `lex:de` de l'événement
  vers lui.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D4), § 3.7 (après un nom d'action : pas de possession), § 5.6.
- **Motif.** Le 2.1 compte « 's » et les possessifs parmi les D4 sans condition, mais le 3.7 n'exclut la possession après
  un nom d'action que pour « of », « de ». Le génitif et le possessif disent la même chose que « de » (l'autre langue les
  rend ainsi : « guerre d'Abiam ») ; la relation de l'événement vers son agent ajoute une condition sans contenu.
- **Date et unité d'origine.** 15/12/2026 ; 71L122 (en), feuille 98305b41.
- **Unités où elle est appliquée.** 71L122 (en) ; 73A2354 (en), feuille ddcdde56 ; 94L4116 (en), feuille 01697854.
- **État.** `proposee`.

## R-31 (proposée comme A6-2)

- **Énoncé.** Un lien que le libellé dit entre deux événements figurés, et qui n'est ni un rôle ni un lieu, s'écrit par
  un élément `autre` qui porte sur ces événements, de `mots` le marqueur du libellé, et de description le lien :
  - la succession (« et puis », « puis », « then », « and finally ») ;
  - le but d'une action quand l'action visée est elle-même écrite comme un événement (« il se tue pour montrer … »).

  Le lien n'est pas omis, et il ne s'écrit pas par une `relation` entre variables d'événement. La lecture est
  `non_representable` (limite `autre`, 7.2), puisqu'aucune requête n'implique ce lien. Quand le terme de repère n'est
  pas figuré, ce cas ne s'applique pas : une partie du récit désignée par le temps est un `source_texte` (3.10), et un
  but non figuré est un concept (R-25).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.1 (tout ce que dit le libellé), § 5.6, § 7.2 et § 7.3 (limite
  `autre`) ; § 2.1 (« et puis » : D1 de fonction `autre`).
- **Motif.**
  - Le guide ne dit pas comment écrire l'ordre ou le but entre deux scènes figurées.
  - Omettre le lien rend Φ plus large que le libellé, contre le 5.1. Le langage des requêtes n'a ni ordre ni but (7.1).
  - Une `relation` entre deux variables d'événement prêterait au langage un sens qu'il n'a pas. Elle rendrait
    représentable un lien que rien dans l'image ne fixe.
- **Date et unité d'origine.** 15/12/2026 ; 98B(JUBELLIUS TAUREA, T.)68 (fr), feuille 95978174.
- **Unités où elle est appliquée.** 98B(JUBELLIUS TAUREA, T.)68 (fr).
- **État.** `proposee`.

## R-32 (proposée comme A6-3)

- **Énoncé.** Un parent dont le libellé est une liste de noms coordonnés, et que ses enfants reprennent séparément,
  n'implique au sens du § 6 aucun de ces noms en particulier. Deux cas sont visés :
  - la liste des personnages d'un livre ou d'un récit : « Ajax, Ulysses, Polyxena, Hecuba… » ;
  - une coordination dont les enfants reprennent les termes un à un : « Hesperus and Phosphorus ».

  Un tel parent ne rend pas non distinctif le nom qu'une notation enfant reprend. Le nom est `non_distinctif` seulement
  si toutes les sœurs le contiennent ; sinon il est la `difference`.
- **Paragraphe complété.** GUIDE_ANNOTATION § 6 (« le libellé d'un parent l'implique ») et § 3.1 (une énumération
  n'exige qu'un terme).
- **Motif.**
  - Le § 6 ne dit pas ce qu'implique un parent fait d'une liste.
  - Lue comme une énumération (3.1 : « les enfants reprennent les termes un à un »), la liste n'implique que l'union
    de ses termes.
  - Lue comme une coprésence, elle exigerait tous les personnages d'un livre dans chaque image d'un épisode, ce que
    ses enfants démentent.
  - Les fiches divergeaient sur ce point : « Ulysse est dans le parent » d'un côté, « il distingue la notation de ses
    sœurs » de l'autre.
- **Date et unité d'origine.** 15/12/2026 ; 83(OVID, Metamorphoses XIII:123-381) (en), feuille fbf7c1f1.
- **Unités où elle est appliquée.**
  - 83(OVID, Metamorphoses XIII:123-381) (en) ;
  - 92E41 (en), feuille 4c3aa075 ;
  - 83(OVID, Metamorphoses V:385-424) (en), feuille 50fcee28 ;
  - 12L13(ODIN) (fr), feuille 0c678dbf.
- **Note sur la date.** La décision de 83(OVID, Metamorphoses XIII:123-381) a d'abord été écrite en sens contraire,
  puis corrigée avant la remise, quand le cas de 92E41 a montré l'incohérence. Le BILAN le signale.
- **État.** `proposee`.

## R-33 (proposée comme A6-4)

- **Énoncé.** Le cas visé : un mot de rubrique du 4.9 (aspects spécifiques, specific aspects, allegorical aspects…)
  placé avant un « ~ », suivi de la figure de la notation à nom (« aspects spécifiques ~ St Hommebon ») ou de son
  générique (« specific aspects ~ male saint »).
  - On écrit un seul `theme`. Ses sujets sont la figure, référent conjoint, avec son nom. Son aspect est le mot de
    rubrique, sorte `concept`.
  - Le gabarit inverse donc l'ordre littéral du 4.3, qui donnerait le mot de rubrique pour sujet et la figure pour
    aspect.
  - La lecture littérale est écartée : elle fait d'un concept non figuré le sujet, et ne laisse la figure que dans
    l'aspect.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.3 (« X ~ Y ») et § 4.9 (mot de rubrique : `theme`, sujets X ;
  générique qui reprend X) ; R-19.
- **Motif.**
  - Le 4.9 écrit un mot de rubrique par un `theme` dont X est le sujet, et le 4.3 écrit « X ~ Y » avec pour sujets ce
    qui précède le « ~ ». Quand le mot de rubrique précède le « ~ », les deux textes se contredisent.
  - Le gabarit est celui du parent et des sœurs (« specific aspects ~ male saint »). Les sœurs et les enfants sont des
    images de la figure elle-même (« St. Homobonus as patron of tailors », « … - male saint ~ confirmation of Order »).
  - R-19 retient déjà la figure pour sujet et le mot de rubrique pour aspect, quand ils sont reliés par « of ».
- **Date et unité d'origine.** 15/12/2026 ; 11H(HOMOBONUS)13 (fr), feuille 8166caf9.
- **Unités où elle est appliquée.** 11H(HOMOBONUS)13 (fr).
- **État.** `proposee`.

## R-34 (proposée comme A7-1)

- **Énoncé.**
  - Le cas visé : l'aspect d'un libellé de gabarit (après le tiret d'une notation à nom) formé sur « life » ou « vie ».
    Exemples : « early life, prime youth », « première période de la vie, petite enfance ».
  - Cet aspect est un mot de rubrique du 4.9. Il donne un `theme`, dont X est le sujet et l'aspect le concept ; limite L1.
  - Il n'est pas un nom d'état ou d'action : pas d'événement dont X serait le patient.
  - Il ne déclenche donc pas de D2, même quand X est un couple.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.9 (liste des mots de rubrique : « life-story, … vie ») et § 2.1 (D2).
- **Motif.**
  - La liste du 4.9 cite « vie » et « life-story », mais ne dit pas si un aspect formé sur ce mot en relève.
  - L'aspect « première période de la vie » a pour tête « période », et « petite enfance » peut se lire comme un nom
    d'état.
  - Les fiches divergeaient : un événement subi (avec un D2 pour un couple), ou un theme.
  - L'autre langue montre le mot de rubrique (« life » / « vie »). La notation couvre des images de l'enfance du
    personnage, non une action qu'il subit.
- **Date et unité d'origine.** 15/12/2026 ; 95B(HERO & LEANDER)1 (en), feuille 52c090bd.
- **Unités où elle est appliquée.** 95B(HERO & LEANDER)1 (en) ; 12H13(VISHNU)1 (fr), feuille 7d99d003.
- **État.** `proposee`.

## R-35 (proposée comme A7-2)

- **Énoncé.**
  - Le cas visé : une locution prépositionnelle (« en route vers », « on his way to »).
  - Elle est le mot d'une seule `relation`, qui garde tous ses mots : `lex:en_route_vers`.
  - On ne réduit pas le lemme à la dernière préposition (`lex:vers`). On ne fait pas non plus une propriété à part
    (`lex:en_route`) et une relation.
  - R-3 s'applique avec la locution pour préposition : la relation va de la figure vers le lieu.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (« un participe et sa préposition, ensemble » : `lex:doté_de` ; « une
  locution verbale garde ses mots ») et § 5.7 ; R-3.
- **Motif.**
  - Le 5.2 garde ensemble les mots d'une locution verbale et d'un participe suivi de sa préposition. Il ne dit rien
    d'une locution prépositionnelle.
  - Les deux fiches donnaient les mêmes `mots` (« en route vers »), mais deux lemmes différents (`lex:vers`,
    `lex:en_route_vers`).
  - Garder la locution entière ne choisit rien et ne perd aucun mot du libellé (5.1).
- **Date et unité d'origine.** 15/12/2026 ; 94A11 (fr), feuille 631fcd61.
- **Unités où elle est appliquée.** 94A11 (fr).
- **État.** `proposee`.

## R-36 (proposée comme A7-3)

- **Énoncé.**
  - Le cas visé : un « with » ou un « avec » régi par un verbe ou un participe, qui n'est donc pas un D3 (2.1, 3.6).
    Exemple : « Cura making man with a clod of earth ».
  - Il introduit un participant de l'événement, le moyen ou la matière : le rôle `instrument` (5.6).
  - Il ne s'écrit pas par la relation `lex:with` de la figure vers l'objet, qui est l'écriture du D3.
- **Paragraphe complété.** GUIDE_ANNOTATION § 3.6 (« non régi par un verbe » ; « Dans Φ » du D3) et § 5.6 (rôles).
- **Motif.**
  - Le 2.1 et le 3.6 excluent du D3 le « with » régi par un verbe, sans dire comment l'écrire dans Φ.
  - Les fiches écrivaient soit un rôle `instrument`, soit la relation du D3. Cette relation fait de l'objet un compagnon
    de la figure, alors qu'elle est réservée au cas que le guide vient d'exclure.
  - L'autre langue montrait la matière (« façonne l'homme d'une motte de terre »).
- **Date et unité d'origine.** 15/12/2026 ; 91E12 (en), feuille b93d67c1.
- **Unités où elle est appliquée.** 91E12 (en).
- **Réserve.** Dans 26C6 (feuille 4df475d9), « blowing with rounded cheeks », X et Y s'accordent sur la relation
  `lex:with`. L'accord est antérieur à la règle : il n'a pas été rouvert (O-9, O-10).
- **État.** `proposee`.


# Vague 4 (lots 08, 09, 10 ; arbitres A8, A9, A10), fusion par l'orchestrateur le 15/12/2026
Règles proposées pendant la vague 4, le journal R-1 à R-36 étant figé (O-12 ; sha256 e157fe31…6848, copie dans `journal_regles_dev.vague3.md`). Numérotées ici (O-13) ; les décisions de la vague 4 les citent sous leur numéro d'arbitre, dans le motif. Texte repris tel quel de `lot_NN/regles_proposees.md` ; seul le titre change. Toutes les unités de développement étant adjugées, ces règles ne s'appliquent plus à aucune unité de la partition : elles alimentent la révision v2.2.

## Table de correspondance de la vague 4 (O-13)

| règle d'arbitre | numéro au journal | lot |
|---|---|---|
| A8-1 | R-37 | 08 |
| A8-2 | R-38 | 08 |
| A8-3 | R-39 | 08 |
| A8-4 | R-40 | 08 |
| A8-5 | R-41 | 08 |
| A8-6 | R-42 | 08 |
| A8-7 | R-43 | 08 |
| A9-1 | R-44 | 09 |
| A9-2 | R-45 | 09 |
| A10-1 | R-46 | 10 |
| A10-2 | R-47 | 10 |
| A10-3 | R-48 | 10 |
| A10-4 | R-49 | 10 |

## Notes de l'orchestrateur sur la fusion de la vague 4

- R-40 (A8-4, clé à virgule refusée par `cle_nom`, E-3) fixe la pratique que les arbitres A8 et A9 ont suivie chacun de leur côté (clé sans la virgule, en tête) ; R-49 (A10-4) étend R-22 au « , ou » d'explication hors des parenthèses ; R-46 (A9-2) étend R-19 à « story of » suivi d'un événement ; R-41 (A8-5) étend R-13 aux verbes de tentative ; R-39 (A8-3) range les noms d'état éprouvé avec les noms d'action (pas de D4), dans la ligne de R-30.
- R-48 (A10-3) s'écarte de la lettre du 4.3 (« les référents de X ») ; R-47 (A10-1) dit que le « en » d'état, de manière ou de lieu n'est pas un D5, ce que les quatre premiers arbitres avaient tous signalé : deux points v2.2.
- Aucune contradiction trouvée entre ces règles ni avec R-1 à R-36. Points ouverts entre lots, comptés à part : O-15 (rôles), O-16, O-17, O-18, sorte d'un nom d'action écrit comme référent, lecture de « implique » au § 6, unité 7195d83c (« tournament »).

## R-37 (proposée comme A8-1)

- **Énoncé.**
  - Le cas visé : un groupe nommé par la notation (« 98C(SPARTAN WOMEN) »), que le libellé désigne par un nom commun
    suivi d'une origine (« the women of Sparta »).
  - La clé de la notation reste la première clé, telle quelle (5.3, point 1), même si elle contient l'origine.
  - La désignation du libellé ne donne pas de clé : le nom commun est un `type` sur le référent du groupe, et l'origine
    une `relation` (`lex:of`, `lex:de`) du groupe vers un référent de lieu.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.3 (clés, point 2 ; « une origine n'est pas une clé ») et § 3.7.
- **Motif.**
  - Le point 2 du 5.3 demande « le nom tel que le libellé l'écrit » ; la même section dit qu'une origine n'est pas une
    clé.
  - Quand la désignation du libellé est un nom commun suivi d'une origine, les deux phrases se contredisent.
  - Les fiches divergeaient : une clé « WOMEN OF SPARTA », ou un type et une relation d'origine.
- **Date et unité d'origine.** 15/12/2026 ; f86b15b3 (98C(SPARTAN WOMEN)4, en).
- **Unités où elle est appliquée.** f86b15b3 (point `l1.phi`, `erreur_annotation` de X). Cohérente avec b7b082f8
  (11H(ANTONY OF PADUA)81, fr), décidée par le texte du 5.3 seul.
- **État.** `proposee`.

## R-38 (proposée comme A8-2)

- **Énoncé.** Un mot composé à trait d'union (« rain-storm ») est un seul mot, non un groupe de mots : il donne un seul
  type composé (`lex:rain_storm`). Le test « un mot ou plusieurs ? » du 5.2, qui demande une source, ne vaut que pour
  un groupe de mots séparés par des espaces.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (normalisation : « les traits d'union deviennent un souligné » ;
  « un mot ou plusieurs ? »).
- **Motif.**
  - La normalisation du 5.2 suppose des lemmes à trait d'union (`lex:pear_tree`), mais le test « un mot ou plusieurs ? »
    ne dit pas s'il s'applique à eux.
  - Une fiche décomposait « rain-storm » en type `lex:storm` et propriété `lex:rain`, sur la foi de mots-clés séparés.
    Or « rain » n'est pas un adjectif.
- **Date et unité d'origine.** 15/12/2026 ; d1762503 (96B431, en).
- **Unités où elle est appliquée.** d1762503 (point `l1.phi`, `erreur_annotation` de Y).
- **État.** `proposee`.

## R-39 (proposée comme A8-3)

- **Énoncé.**
  - Le cas visé : un nom d'état ou de sentiment (« la pitié de l'empereur », « suffering of X »), dont le complément
    en « de », « of » est celui qui éprouve l'état.
  - Il se range avec les noms d'action du 2.1 et du 5.6 : « de » suivi d'une figure n'y fait pas de D4 ; dans Φ, le
    complément prend le rôle du 5.6.
  - Un nom de qualité ou d'attribut possédé (« la gloire du Seigneur ») n'est pas visé : il garde le D4.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D4 : « quand la tête n'est pas un nom d'action ») et § 5.6 (noms
  d'action, dont « suffering of X »).
- **Motif.**
  - Le 2.1 n'exclut du D4 que le nom d'action ; le 5.6 range pourtant parmi eux des noms d'état, quand le complément
    « subit l'état » (« death of X », « suffering of X »).
  - Les fiches divergeaient sur « la pitié de l'empereur » : un D4, ou un nom d'état sans D4.
- **Date et unité d'origine.** 15/12/2026 ; 21d3c13e (98B(SABINUS, J.)61, fr).
- **Unités où elle est appliquée.** 21d3c13e (point `constructions`, `erreur_annotation` de Y).
- **État.** `proposee`.

## R-40 (proposée comme A8-4)

- **Énoncé.**
  - Le cas visé : une clé de notation que le motif `cle_nom` refuse à cause d'une virgule (« SABINUS, J. »,
    « AQUILIUS, M'. »), ce que décrit l'erratum E-3.
  - La fiche de référence écrit cette clé sans la virgule, le reste gardé tel quel (« SABINUS J. », « AQUILIUS M'. »).
    Elle reste la première clé (5.3, point 1) ; les formes du libellé suivent.
  - Un désaccord sur cette seule clé se compare modulo la clé (E-3). C'est un désaccord de forme, non une erreur.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.3 (ordre des clés) ; erratum E-3 ; R-2 (le cas de « & »).
- **Motif.**
  - E-3 constate le défaut du schéma et ne dit pas comment écrire la clé.
  - Les fiches l'omettaient, l'écrivaient sans virgule, ou ne gardaient que son premier mot.
  - Retirer la seule virgule est l'écriture qui perd le moins de la clé de notation.
- **Date et unité d'origine.** 15/12/2026 ; 21d3c13e (98B(SABINUS, J.)61, fr).
- **Unités où elle est appliquée.** 21d3c13e et 8d339fd6 (98B(AQUILIUS, M'.)8, fr), un point `l1.phi`
  `desaccord_de_forme` chacune.
- **État.** `proposee`.

## R-41 (proposée comme A8-5)

- **Énoncé.** Le complément infinitif d'un verbe de tentative (« essayer de », « tenter de », « try to ») est un
  contenu non figuré : un référent `concept`, rôle `theme`, de type le contenu (`lex:exciter_la_pitié`). Ni son
  événement ni ses participants ne sont écrits. C'est l'extension de R-13 (verbes d'incitation et d'ordre) aux verbes
  de tentative. Elle vaut a fortiori quand le libellé dit l'échec (« en vain »).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (discours rapporté) ; R-13, R-25.
- **Motif.**
  - L'action tentée n'est pas dite accomplie : l'écrire comme un événement l'affirme figurée, et « essaie en vain »
    la nie.
  - Faire une locution des deux verbes (`lex:essayer_d_exciter`) sort du 5.2, qui ne garde ensemble que les mots
    d'une locution verbale.
  - Les deux fiches divergeaient entre ces deux écritures.
- **Date et unité d'origine.** 15/12/2026 ; 21d3c13e (98B(SABINUS, J.)61, fr).
- **Unités où elle est appliquée.** 21d3c13e (point `l1.phi`, `erreur_des_deux`).
- **État.** `proposee`.

## R-42 (proposée comme A8-6)

- **Énoncé.**
  - Le cas visé : un complément prépositionnel d'un verbe qui n'a pas de rôle dans la liste fermée et qui n'est pas un
    lieu ; par exemple, la source d'une information (« Cérès apprend de la nymphe Aréthuse »).
  - Il s'écrit par une `relation` `lex:<préposition>` de l'événement vers le complément (5.7 : de la tête vers le
    complément).
  - Il ne s'écrit ni par une relation de la figure sujet, ni en empruntant les rôles d'un autre verbe (« tell » de
    l'autre langue).
  - Le sujet du verbe actif reste l'agent (5.6).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (rôles), § 5.7 (sens des relations) ; R-3 (qui ne vise que les
  lieux).
- **Motif.**
  - R-3 fait partir de la figure la relation d'un complément de lieu. Il ne dit rien d'un complément qui n'est pas un
    lieu.
  - Les fiches écrivaient soit les rôles du verbe de l'autre langue, soit une relation de la figure. Une relation de
    la figure fait de la nymphe un complément de Cérès (« Cérès d'Aréthuse »).
- **Date et unité d'origine.** 15/12/2026 ; e692b636 (92M136, fr).
- **Unités où elle est appliquée.** e692b636 (point `l1.phi`, `erreur_des_deux`).
- **État.** `proposee`.

## R-43 (proposée comme A8-7)

- **Énoncé.** Un verbe pronominal garde son pronom au lemme : « se remplit » donne `lex:se_remplir`, « s'élève »
  `lex:s_élever`. Un désaccord sur ce seul lemme est un désaccord de forme.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (verbes à l'infinitif ; « une locution verbale garde ses mots »).
- **Motif.**
  - Le 5.2 met les verbes à l'infinitif, sans dire si le pronom réfléchi en fait partie. Le pronom change pourtant le
    sens (« élever » / « s'élever »).
  - Les fiches écrivaient `lex:remplir` ou `lex:se_remplir`.
- **Date et unité d'origine.** 15/12/2026 ; 22847b7f (71E13852, fr).
- **Unités où elle est appliquée.** 22847b7f (point `l1.phi`, `desaccord_de_forme`). Dans 3a2fcbb7
  (11H(BENEDICT)531, fr), X et Y s'accordent sur `lex:briser` pour « se brise ». L'accord est antérieur à la règle :
  il n'est pas rouvert (O-10).
- **État.** `proposee`.

## R-44 (proposée comme A9-1)

- **Énoncé.** Le nom propre d'un rite, d'une fête ou de jeux s'écrit avec un référent de sorte `processus`, qui porte ce
  nom. Cela vaut quand le parent ou le gabarit commun aux sœurs range ce nom parmi des événements (« plays and games in
  honour of the Roman gods (with NAME) »), et même sans nom d'action apposé. La sorte `individu` est écartée : le nom ne
  désigne pas une chose figurée au singulier. Les relations et les rôles qui en partent (« in honour of »…) ont ce
  référent pour origine.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.13 (sortes), § 5.3 (noms propres) ; étend R-10, qui vise seulement le
  nom apposé à un nom d'action (« 'Suovetaurilia', offering of … »).
- **Motif.**
  - R-10 donne la sorte `processus` au nom propre d'un rite quand un nom d'action lui est apposé. Elle ne dit rien quand
    le nom est seul.
  - Le 5.13 ne nomme pas la sorte d'un nom propre d'événement.
  - Les fiches divergeaient : `processus` pour X, `individu` pour Y.
  - Le parent et les sœurs (« 'Ludi Romani', in honour of Jupiter ») montrent que le nom remplit un gabarit de jeux,
    c'est-à-dire des événements. Le critère tient à cette source, non à la présence d'un nom d'action.
- **Date et unité d'origine.** 15/12/2026 ; 12F92(SAECULARES LUDI) (en), feuille bd13671c.
- **Unités où elle est appliquée.** 12F92(SAECULARES LUDI) (en).
- **État.** `proposee`.

## R-45 (proposée comme A9-2)

- **Énoncé.**
  - Le cas visé : un mot de rubrique du 4.9 (story, histoire, récit, life-story, vie…) suivi de « of » ou « de » et d'un
    **événement**, hors du préfixe de gabarit entre parenthèses. Exemple : « story of the wedding of … ».
  - L'écriture : un `theme`, dont le sujet est l'événement (élément conjoint, avec ses rôles) et dont l'aspect est le
    mot de rubrique (référent de sorte `concept`), avec la limite L1.
  - Pas de D4 sur ce « of » : il ne précède pas une figure (3.7).
  - Deux écritures sont écartées :
    - omettre le mot de rubrique, comme si c'était le préfixe « (story of) » ;
    - un référent « histoire » figuré, possédé par l'événement.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.9 (mot de rubrique ; préfixe entre parenthèses), § 5.1 (tout mot du
  libellé est dans Φ), § 3.7 (« of » suivi d'une figure) ; étend R-19, qui vise seulement « story of » suivi d'une
  **figure**.
- **Motif.**
  - Le 4.9 et le 2.1 n'exemptent que le préfixe entre parenthèses. Sans parenthèses, le 5.1 garde « story » dans Φ.
  - R-19 traite le même mot de rubrique devant une figure. Devant un événement, rien ne change dans la lecture : l'image
    traite de l'événement, sans figurer un récit.
  - Les fiches divergeaient : un theme pour X ; « story of » omis pour Y.
- **Date et unité d'origine.** 15/12/2026 ; 73F2921 (en), feuille 50737c2e.
- **Unités où elle est appliquée.** 73F2921 (en).
- **État.** `proposee`.

## Critères examinés et non érigés en règle

- **R-13 étendu, R-31 étendu à la cause, critère G5 (« vouloir » + action), critère G2.** Aucun n'a été appliqué au
  second temps. Les unités concernées ont été tranchées par le texte du guide ou par les règles telles qu'elles sont
  écrites.
- **Placement de « as patron of » dans un theme de rubrique** (92G47, 95B(POLYXENA)7). La décision s'appuie sur le
  texte du 4.9, qui cite « specific aspects, allegorical aspects, as patron of » comme mot de rubrique, sur le 3.9 et
  sur la source `enfants`. Ce n'est pas une règle.
- **Lecture de « implique » au § 6** (94F1 : un parent qui borne une suite d'épisodes). Elle a été tranchée par la lettre
  du § 6, qui demande « implique » pour le parent et « contiennent ou impliquent » pour les sœurs. Ce point reste ouvert
  entre les lots : il est marqué en dépendance, sans règle A9.

## R-46 (proposée comme A10-1)

- **Énoncé.**
  - Le cas visé : un « en » d'état, de manière, de destination ou de lieu après un nom ou un verbe : « en adoration », « en
    conversation », « en perspective », « en exil », « en Assyrie ».
  - Ce « en » n'est pas un D5. Le D5 ne vise que le « en » d'apparence ou de rôle d'une figure, « X en Y » où Y est ce que X
    paraît ou joue (« Christ en femme »).
  - Dans Φ, il s'écrit selon ce qu'il dit :
    - une activité, par un événement dont la figure est l'agent (« en adoration », « en conversation ») ;
    - une manière, par une propriété (« en perspective » : `lex:en_perspective`) ;
    - un lieu, par une relation de la figure vers le lieu (R-3).
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D5 : « as », « en ») et § 3.9 (reconnaissance et contre-indices du rôle
  ou de l'apparence).
- **Motif.**
  - Le 2.1 cite « en » parmi les marques du D5 sans le restreindre.
  - Le 3.9 n'écarte que le « en » de résultat d'une transformation.
  - Plusieurs fiches relevaient un D5 sur un « en » d'état ou de manière, en le doutant elles-mêmes. L'autre langue n'y met
    jamais « as » (« talking with », « perspective drawing »).
- **Date et unité d'origine.** 15/12/2026 ; 11G25 (fr), feuille e3009ec1.
- **Unités où elle est appliquée.** 11G25 (fr) ; 71N1342 (fr), feuille 741b354b ; 48C5255 (fr), feuille 8ba1b80f ; 71K422
  (fr), feuille 89a8334d. Dans 71K422, l'écriture de Φ (un référent « exil » et la relation lex:en) est l'accord des fiches
  et n'est pas rouverte (O-10).
- **État.** `proposee`.

## R-47 (proposée comme A10-2)

- **Énoncé.**
  - Le cas visé : un adjectif au comparatif et son terme de comparaison (« larger than normal », « plus grand que nature »).
  - Ils forment une seule propriété composée : `lex:larger_than_normal`.
  - Le terme de comparaison n'est pas un référent : il ne désigne rien de figuré.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (« un mot ou plusieurs ? »).
- **Motif.**
  - Le 5.2 ne règle la décomposition que pour un groupe nominal : la tête en type, les adjectifs en propriétés, les
    compléments en relations.
  - Une fiche avait décomposé le comparatif en une propriété, un référent « normal » et une relation lex:than. Ce référent
    n'aurait aucune sorte tenable : il n'est pas figuré, et R-25 ne le marque pas comme concept.
- **Date et unité d'origine.** 15/12/2026 ; 25FF91 (en), feuille 48ab2695.
- **Unités où elle est appliquée.** 25FF91 (en).
- **État.** `proposee`.

## R-48 (proposée comme A10-3)

- **Énoncé.**
  - Les sujets du `theme` d'un « X ~ Y » sont les référents de X (4.3) : ni ses propriétés, ni ses relations, ni ses rôles.
  - Si la tête de X est un nom d'action dont aucun participant n'est nommé (« mariage à l'église »), l'événement est aussi
    un sujet.
  - Si X nomme les participants (« confiscation … of 'Torah' and other books »), les sujets ne sont que ces référents.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.3 (précision `aspect` : « sujets : les référents de X »).
- **Motif.**
  - Le 4.3 suppose que X est fait de référents.
  - Quand X est un nom d'action sans participant, la lettre ne laisse pour sujet qu'un complément (« l'église »), et le
    theme ne porte plus sur ce que X désigne.
  - Les fiches mettaient tantôt les événements seuls, tantôt les référents seuls, tantôt les deux, ou une relation.
- **Date et unité d'origine.** 15/12/2026 ; 11Q7326 (fr), feuille 0ff294c1.
- **Unités où elle est appliquée.**
  - 11Q7326 (fr).
  - 12A943 (en), feuille 6057d0d6, a contrario : les participants sont nommés.
  - Elle est conforme aux décisions de 73D682 (fr, 5072a5b0) et de 12C5 (en, 98c94bd1), prises par la lettre du 4.3.
- **État.** `proposee`.

## R-49 (proposée comme A10-4)

- **Énoncé.**
  - Le cas visé : un autre nom d'une même figure ou d'un même groupe, donné hors de parenthèses par un « ou » d'explication
    (« l'ordre des Mineurs, ou Franciscains »).
  - C'est une variante du nom : une clé (5.3), non un D1.
  - Il en est ainsi quand l'autre langue donne ce nom en variante, entre parenthèses ou sans « or » (« (Franciscans) »).
  - Un « ou » qui ouvre une vraie alternative entre deux figures ou deux structures reste un D1 (3.2).
- **Paragraphe complété.**
  - GUIDE_ANNOTATION § 2.1 (déclencheurs ; variantes d'un nom) ;
  - § 3.2 (contre-indice : « or » d'explication) ;
  - § 5.3 (clés, noms de groupe) ;
  - R-22, qu'elle étend hors des parenthèses.
- **Motif.**
  - Le 3.2 écarte de l'alternative le « or » d'explication, sans dire comment écrire le nom qu'il introduit.
  - R-22 ne vise que la variante entre parenthèses.
  - Relevé en D1, le second nom n'a ni union ni disjonction possible (R-F1), puisque des clés ne s'unissent pas. L'écrire en
    types contredit le 5.3 pour un groupe nommé.
- **Date et unité d'origine.** 15/12/2026 ; 11H(FRANCIS) (fr), feuille e0d0f3be.
- **Unités où elle est appliquée.** 11H(FRANCIS) (fr).
- **État.** `proposee`.
