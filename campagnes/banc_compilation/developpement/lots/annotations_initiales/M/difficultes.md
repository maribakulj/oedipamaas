# Difficultés de l'annotateur M (guide 2.1)

Format : id de la feuille (notation, langue) : point où le guide ne tranche pas ; ce que j'ai fait.

## Schéma
- Aucune clé de notation réelle n'a été refusée par le motif `cle_nom` : je n'ai eu à écrire ni virgule ni « & » (les notations 83(OVID, Metamorphoses …) n'ont pas de clé de nom, puisque la figure n'est pas la notation à nom).
- Éléments `propriete` et `relation` portant sur une variable d'événement (« mortellement », « non agressives », « lors du ») et `role` dont le participant est un événement (« condemning the corruption ») : le § 7.1 ne dit pas si c'est permis dans le langage des requêtes. J'ai supposé que oui (les événements sont des variables) et classé les lectures `representable_*`.

## Constructions et déclencheurs
- 45B621 (fr), « soldats en compagnie joyeuse » ; 11Q21 (fr), « une personne en prière » : « en » + nom est un D5 par la liste, mais ce n'est ni un rôle ni une apparence (« in gay company », « praying »). J'ai relevé D5 `autre_entite` (relation lex:en), confiance basse. Le même « en » dans « en plein air » (48CC75611) n'est pas relevé (cadre de lieu sans verbe, 2.1).
- 47F (fr), « avant et après la production » : la coordination de deux prépositions n'a pas de fonction : D1 `autre` et ellipse `autre` (complément de « avant » élidé). Φ écrit « avant »/« après » comme propriétés du référent « production » faute de sujet nommé.
- 71P133 (fr), 71E5284 (en), 73DD652 (en) : un « ; » entre deux propositions est-il un D1 ? Relevé en `autre` (71P133, 71E5284) ; en 73DD652 relevé en `coordination_entites` (deux groupes nominaux). Doute dans les trois cas. « ligotés et jetés » (71P133), « washes … and throws away … » (73C4121) : D1 `autre` (prédicats cumulés), aucune fonction de la liste ne convient.
- 71E5284 (en) : le contenu de « Joshua decrees that … » est lu comme discours rapporté (5.6) : j'ai relevé aucun déclencheur à l'intérieur (« and », « servants of the Israelites »). Le guide ne dit pas si les déclencheurs d'un discours rapporté se relèvent ; le type du concept est le contenu entier.
- 73F2632 (en) : « who is travelling … » rattaché à « the Eunuch » : exclu par le libellé et l'autre langue (grammaire). Je ne l'ai pas traité comme ambiguïté.
- 71S412 (en), 94I82 (en), 98B(ALEXANDER THE GREAT)5111 (en) : D2 non relevé quand la seconde figure n'est que le complément d'un nom d'action (« the corruption of the priests ») ou le possesseur (« Darius' last words ») ; doute.
- 71C3241, 94L5121, etc. : sans difficulté. 71C11822 (fr) : les carcasses sont-elles une figure (animaux) ? Lues comme un objet ; pas de second D2.
- 11H(PETER NOLASCO) (en) et 11H(BENEDICT), 11HH(BRIDGET)6 : « of the Mercedarians », « of the Benedictine Order » : un ordre est lu comme une chose/groupe institutionnel (pas de D4), type et non nom de groupe (5.3 : l'autre langue le traduit par « l'ordre des … »). Dans 11H(BENEDICT) et 11H(FRANCIS OF SALES) la conjonction de types sur un référent ne dit pas à quel titre se rattache « of Monte Cassino » / « of Geneva ».
- 11H(NICHOLAS OF TOLENTINO) (fr) : « ermite de St Augustin » : D4 lexical (de + figure) ; l'anglais « the Augustine hermit » suggère une appartenance d'ordre. Gardé.
- 12L13(THOR) (fr) : « dieu de la guerre et du tonnerre » : D1 `epithetes_coordonnees` plus D13 `tete_elidee` (sur le modèle de 45C14) ; l'énumération (union) serait aussi possible.
- 11H(BARTHOLOMEW)84 (fr), 11H(BERNARDINO)33 (fr) : « renonçant aux biens terrestres, vie ascétique » : participe + nom, pas strictement « de même nature » ; relevé en D1 énumération. « vie » (mot de rubrique de la liste) donne un `theme`.
- 71M53 (en) : « a loaf of bread and … are usually at Elijah's head » : toute la proposition est lue comme facultative (« usually »). « usually » pourrait ne couvrir que « at Elijah's head ».
- 93A111 (en) : « (in the air, possibly on the clouds) » : « possibly » traité comme marqueur de facultatif (5.9 ne le liste pas) ; « banquets, feasts of the gods » : noms d'événement (agent : les dieux), pas de D4.
- 71Y2(Eccles. 3:3) (en), 71W64(Job 41) (en) : une citation entre guillemets qui désigne un passage : `source_texte` (comme un titre), sans D6 (aucun livre + numéros dans le libellé) et sans relever sa coordination interne. Le guide n'a pas de règle pour la citation.
- 49E3951 (fr) : « Magnum opus: les étapes… » : `contexte_restrictif` plutôt que `categorie` (par le sens des mots, aucune source n'exclut formellement) ; D12 « quatre » lu comme ensemble par les enfants (une étape suffit).

## Fonctions et précisions
- 51D3 (en), « Symmetry; 'Simmetria' (Ripa) » : énumération (les deux mots-clés) ; un terme entre guillemets est un nom (5.3), mais je l'ai écrit comme type dans l'union (une union de nom et de type n'a pas de règle).
- 23H321 (en) : « other concepts » (D11 `autres`) : les sœurs ont la même formule, donc le « sauf » n'est pas dans la feuille ; `sauf` est une description. « three seasons » : deux lectures (nombre figuré / ensemble nommé), aucune source ne tranche.
- 71P133 (fr), 73DD652 (en) : un numéral qui n'est pas un nombre de figures (« sept fois plus que de coutume ») : D12 sans précision applicable, élément `autre`.

## Écriture de Φ
- 31A140 (fr), « représentation allégorique de … » : genre écrit en un seul type (`lex:représentation_allégorique`) ; « allégorique » pourrait être un symbole (L9). « de figure humaine » après un mot de genre : sujet, pas D4.
- 31A26252 (fr), « debout sur une jambe, l'autre jambe … » : aucun nom de figure dans le libellé ni dans le parent ; j'ai posé un référent hérité inventé `lex:figure` (marqué `herite`). Le guide n'a pas de règle pour un porteur implicite.
- 98B(TARQUIN THE ELDER)4 (fr) : « l'Ancien » est un surnom : pas de clé ; clés TARQUIN THE ELDER, TARQUIN, TARQUINIUS PRISCUS. « relations agressives » : événement avec agent (choix du rôle).
- Rôles : j'ai pris `patient` pour l'objet d'un verbe transitif (« manoeuvrer un navire », « sees the ghost »), `theme` après une préposition (« listens to », « renoncer à »), `lieu` pour le complément de lieu d'un verbe, `agent` pour un intransitif (« grandissant »). Le guide ne règle pas ces cas.
- Bri(d)gettines (11HH(BRIDGET)6, en) : lettres entre parenthèses dans un type : écrit `lex:bridgettine`.
- 73B3 (en), « circumcision … by the priest in the temple » : rattachement de « in the temple » (au prêtre ou à la circoncision) : deux lectures, aucune source ne tranche.
- 83(OVID, Metamorphoses …) (en, deux unités) : la référence à Ovide est dans la notation, non dans le libellé : pas de D6 ni D8 (aucun suffixe après la parenthèse). Mis dans `contexte_ancetres`. « Mercury, Battus and the stolen cattle » : D1 `designation_d_episode` par le parent (recueil de récits).

## Marquage
- Les éléments génériques de gabarit (« personnage de l'antiquité classique », « god or goddess ») sont `difference` quand une sœur ne les porte pas (98B(TARQUIN THE ELDER)5, 98C(SOPHONISBE)6, 12H13(VISHNU)4), même si le gabarit de 4.9 les fait « de gabarit ».
- 46C285 (fr) : tout est `non_distinctif` (le parent, dans les deux langues, implique manoeuvre et navire) : aucune différence ne se dégage.
- 45C8 (fr), 48C5113 (en) : « ~ Y » que le parent ne porte pas exactement (« de l'armée » ; « painter at work ») : marqué `difference`.
