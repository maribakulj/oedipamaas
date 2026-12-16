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
