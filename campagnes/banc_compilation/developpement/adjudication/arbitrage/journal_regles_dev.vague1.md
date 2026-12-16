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
