# Lot 05 : les difficultés de la lecture première (arbitre A5)

Premier temps seulement (GUIDE_ADJUDICATION § 3). J'ai écrit chaque fiche d'après la feuille seule, le guide v2.1, les errata
et le journal figé (R-1 à R-27, sha256 58e44c51…). Les 42 fiches de `premiere/` passent le schéma (Draft 2020-12),
les contrôles croisés du § 10 et R-F1. Le validateur, le générateur et les contre-épreuves sont dans le brouillon de l'arbitre
(`arbitre_A5/valider.py`, `lib.py`, `unites1.py` à `unites5.py`, `contre_epreuves.py`).

Aucune escalade bloquante : toutes les feuilles sont complètes et lisibles, et chaque fiche a pu être rendue valide.

## 1. Des critères généraux que ni le guide ni le journal ne donnent

Je les ai appliqués de la même façon dans tout le lot. Ce sont des candidats au journal, à examiner au second temps.

- **G-1. « R ~ G », où G est le générique qui reprend la figure X** (« post-mortem occurrences ~ male saint », « aspects
  spécifiques ~ saint », « événements posthumes ~ personnage de l'antiquité classique », « (autres) aspects particuliers ~ Eve »).
  - J'écris un seul `theme`, de `mots` « ~ ». Ses sujets sont X, le référent qui porte G en élément `type`. Son aspect est la rubrique R.
  - Le 4.3 pris à la lettre (sujets : ce qui est avant le « ~ ») donnerait l'inverse : la rubrique en sujet, la figure seulement dans l'aspect.
  - Pour 317adccc et 0b108c2d, les enfants, qui figurent Eve ou le saint, écartent l'ordre littéral.
  - Unités : 18e8073f, 0b108c2d, 6a6d8cc9, 317adccc.
- **G-2. Des adjectifs coordonnés sur une tête commune** (« legendary/historical addition », « adjonctions
  légendaires/historiques », « tropical and sub-tropical regions », « psychotic and psychiatric art », « human and animal forms »).
  - Je relève un D1 et un D13 `tete_elidee`, d'après R-26. Φ est l'union des termes restitués, écrits en types composés (5.2).
  - La fonction suit le départage (3.2, R-11). Après la restitution, les termes sont des groupes nominaux, et R-9 ne joue plus.
- **G-3. Un générique de gabarit quand la notation nomme plusieurs figures** (E-3).
  - 18e8073f : « male saint » porte sur Barlaam et sur Josaphat. La sœur 3, « personal devotion of St. Barlaam & Josaphat », est la source.
  - 1147da7d : « male saint » et « founder » portent sur le référent du groupe.
- **G-4. Un nom propre de lieu ou d'ordre après « de », « of »** (« Ignace de Loyola », « John of Capestrano »,
  « Antoine de Padoue », « fondateur de la Compagnie de Jésus »).
  - L'origine n'est pas une clé (5.3) : c'est une relation vers un référent nommé. La clé de la notation vient d'abord.
  - Un ordre religieux n'est pas une figure : pas de D4.
- **G-5. Un complément nominal sans préposition** (« coronation procession »). Je l'écris par une relation `lex:of` sans `mots`,
  sur le modèle de R-24.

## 2. Des tensions entre une règle du journal et le guide

- **R-25 contre la fiche exemplaire 98B(HYPERIDES)68.**
  - La fiche exemplaire donne la sorte `concept` à « antiquité » (classique). R-25 donnerait `individu`, faute de marque de non-figuré.
  - J'ai suivi l'exemplaire pour les génériques de même nature : « classical history » (2fb3dd2d), « antiquité » (6a6d8cc9),
    « Ancien Testament » et « Old Testament » (91ec8a64, 8b871800, 6e99cd0f). CHANGEMENTS_V2_1, F5, va dans le même sens.
  - Partout ailleurs, j'ai appliqué R-25 : « riddle » (c2611d43) et « division » (c1b4962d) sont en `individu`.
  - **À décider** : laquelle des deux l'emporte.
- **R-9 sur une liste de participes d'activité** (cf26c4f9, « male saint writing, studying, teaching, dictating »).
  - R-9 exclut l'énumération. Il reste une lecture conjointe (les quatre activités ensemble), que je juge probablement trop étroite.
  - Aucune source de la feuille ne la réfute : il n'y a pas d'enfant, et les mots-clés séparés ne sont qu'un indice.
  - Confiance basse. **À décider** : R-9 vise-t-elle aussi les participes d'activité ? Options : (a) R-9 telle quelle, la
    lecture conjointe ; (b) restreindre R-9 aux participes d'état, et garder l'énumération disjonctive ; (c) une ambiguïté intrinsèque.
- **R-15 étendue à un astre** (52d70331, « Polaris, Pole star »). R-15 vise « une même figure ». Je l'applique à un astre
  nommé : Polaris est une clé, « Pole star » un type. Sans cela, le D1 de synonymes n'aurait pas d'union possible.

## 3. Les difficultés par unité (une phrase chacune)

- **207485a9 (11FF4322 fr).** La conjonction de la base « (Jésus à la gauche de Marie) » et de la qualification « - FF - l'enfant Jésus
  à la droite de Marie » est insatisfiable : je retiens la qualification seule, et je signale un conflit interne au libellé (4.10 ne le prévoit pas).
- **f2408b7c (71H26662 fr).** Je marque l'unité en ambiguïté intrinsèque : ce qui suit le « : » est soit une scène figurée, soit la teneur non figurée de la décision de David, et aucune source ne tranche (confiance basse).
- **cf26c4f9 (11H(SERVATIUS)12 en).** J'applique R-9 et j'en doute (§ 2).
- **1147da7d (11H(FOURTEEN HOLY HELPERS)13 en).** Le groupe et ses quatorze membres nommés ne se relient par aucune relation
  écrivable (le « : » n'a pas de mot) ; les 91 `distincts` ont pour `mots` la liste coordonnée (confiance basse).
- **a2dc736d (48A96 en).** « art » n'est pas dans la liste lexicale du D7 (4.1). J'en relève pourtant un, parce que le parent classe les œuvres par style : guide muet, confiance basse.
- **c3cb405b (48A9823 en).** La glose après le « ; » fait un D1 (énumération par le départage). Dans l'union, chaque terme est un seul type : la structure interne de « human and animal forms mixed » (D1 et D13) disparaît de Φ.
- **8ee3c676 (73D733 fr).** Je ne relève aucune construction. « en compagnie de » n'est pas dans la liste du D3. Ce « en » de locution n'est pas un D5. « autres » ne marque pas une classe résiduelle. « Homme de Douleurs » se décompose, faute de source du 5.2.
- **31bac024 (11P341 fr).** Je n'écris pas de D11 pour « et autres préposés du culte » : c'est le sens de « les autres » (contre-indice du 4.5, que j'étends). Le dernier terme de l'union garde « autre » (`lex:autre_préposé_du_culte`).
- **21e6b2da (73D351 fr) et 4ecb98d8 (71Z21 en).** Des enfants couvrent des scènes d'avant ou d'après (préparatifs, plaies ; mort, lamentations) qu'aucune lecture fidèle ne couvre : je ne les prends pas comme source d'exclusion (pratique d'E-8).
- **2f8c4d84 (95B(COMAETHO)7 fr).** Le parent français dit « (histoire des) Danaïdes ». C'est un défaut de la ressource, de même nature que E-4 et E-7, à verser au relevé ; je suis le parent anglais.
- **ebd167c2 (44BB16511 en).** Je fais de la souveraine la patiente du couronnement, d'après le parent qualifié 44BB1651. « coronation procession » se décompose, avec la relation de G-5.
- **fcf1dbaf (71Z16 en).** Le guide ne traite pas le causatif « has the temple purified and re-dedicated » : j'écris Judas agent des deux événements. La coordination de deux verbes prend la fonction `autre`, comme 51457a4d.
- **c15a11e9 (71L2113 fr).** Je garde « tenir … sur pied de guerre » en une locution verbale (`lex:tenir_sur_pied_de_guerre`). Je relève un D2, parce qu'une armée est un groupe de figures.
- **587b567f (94B155 en) et 51457a4d (71R14231 fr).** Je relève un D2 même quand la seconde figure n'est liée que par une relation (la monture « on Arion », d'après R-3 ; la tête du roi). Pour 51457a4d, j'assimile le pronom possessif « la sienne » aux possessifs du D4.
- **ed83d575 (31A4413 fr).** « un seul oeil » fait un D12. « ne … que » / « seul » donne une quantification exclusive (L8) : la lecture est non représentable.
- **77bc78c5 (25FF62 fr).** La glose « (cheval/poisson) » fait un D1 : épithètes coordonnées (conjonction), au plus près ; « autre » serait l'autre choix.
- **3c97972c (11H(LIVINUS)119 en).** « cloak, 'Schutzmantel' » est un D1, énumération par le départage (les deux sont des mots-clés). Un concept `oc:` aurait été l'autre écriture possible.
- **38df9919 (25KK1 en).** Je relève deux D7 (« landscapes … », « ideal landscapes »). Un élément `genre` ne peut pas porter de propriété : « ideal landscape » est donc un type composé.
- **c1b4962d (73C7476 en).** J'écarte la lecture « teneur d'une parole » : le libellé n'a ni verbe de parole ni guillemets, et la condition « sayings » du parent va dans `contexte_ancetres`. La relation `lex:on` part du patient (R-3, adaptée).
