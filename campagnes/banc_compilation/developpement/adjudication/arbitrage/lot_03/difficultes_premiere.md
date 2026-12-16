# Lot 03 : difficultés de la lecture première (arbitre A3)

Premier temps seulement (GUIDE_ADJUDICATION.md § 3). 49 fiches dans `premiere/<id>.json`, `annotateur` `A3-premiere`,
guide 2.1. Toutes passent le schéma (Draft 2020-12), les contrôles croisés du § 10 et R-F1. Le validateur est dans le
brouillon de l'arbitre. Règles du journal appliquées : R-1, R-3, R-4, R-5 (par analogie), R-7, R-8, R-9, R-10 (pour la
sorte), R-13 (par analogie), R-14, R-15 (par son motif), R-16. Aucune feuille n'est incomplète ou illisible. Aucune clé
n'a été refusée par le motif `cle_nom` (E-3) dans ce lot.

## 1. Critères généraux adoptés, que ni le guide ni le journal ne donnent

Chacun peut devenir une règle au second temps si un désaccord en dépend. Ce ne sont pas des règles du journal.

- **G1. Un possessif ou un « 's » sur un nom d'action** (« son Couronnement », « Christ's death ») : le D4 est relevé,
  parce que le déclencheur est lexical (2.1). Φ suit le 5.6 : un événement, et le possesseur dans son rôle (patient),
  non une relation de possession. Unités 9c3a7fe7 et 6a4bf4fd.
- **G2. Le « en » d'une locution** (« en conflit avec », « en route vers », « mise en liberté ») n'est pas un D5 : il
  n'introduit ni rôle ni apparence, et la seule fonction du D5 (`role_apparence`) serait fausse. Le 3.9 n'exclut que le
  « en » de résultat. Unités b11b4ded, 16c1f3a7 et e289368b.
- **G3. « etc. »** est traité comme « and others » (3.1) : un D1, plus un D13 sur « etc. » (précision `autre`). Φ est
  une disjonction entre les termes nommés et un élément `autre` (« un autre du même genre »). La classe est
  `representable_seulement_plus_forte` : Q ne garde que les termes nommés. Unités a0e4fe16 et b83f2972. Dans a0e4fe16,
  les enfants montrent que la liste est ouverte.
- **G4. Un contenu non figuré au-delà de la parole.** Le complément nominal d'un verbe d'ordre ou d'interdiction
  (« forbids the burial of… ») et un but (« pour la construction de son palais ») s'écrivent comme le contenu d'un
  discours (5.6) : un référent `concept`, de type le contenu, sans son événement ni ses participants. C'est R-13 étendu
  au complément nominal et au but. Un D4 qui est dans ce contenu reste relevé, mais il n'a pas de trace propre dans Φ.
  Unités ef94062e et 99671e82.
- **G5. Une glose de genre entre parenthèses** (« (historical epoch) », « (industrial processes) », « (one of the four
  main directions) ») : ce sont des types de plus sur le même référent (5.13), non un concept (5.4), puisque les lemmes
  disent ce sens. Unités 82cb0cd1, a0e4fe16 et 5affb18b.
- **G6. Une variante de nom entre parenthèses introduite par « or »** (« Simon Zelotes (or Simon the Canaanite) ») est
  une clé, non un D1. Le 2.1 exclut les variantes d'un nom sans réserver le « or », alors qu'il le réserve pour un nom
  commun. Un D1 de synonymes n'aurait pas d'union possible (c'est le motif de R-15). Unité 6fa71380.
- **G7. Un mot de rubrique avec « ~ » dans un gabarit de notation à nom** (« aspects spécifiques ~ saint », « post-mortem
  occurrences ~ person… », « specific aspects ~ St. Peter Canisius ») : un seul `theme`, dont les sujets sont la figure
  de la notation et l'aspect la rubrique (4.9, « theme (sujets : X) »). Le sens littéral du 4.3 (sujets à gauche du
  « ~ ») n'est pas suivi dans ce cas. Hors de ces gabarits, j'applique le 4.3 tel quel. Unités e8930924, 8a56b7dc,
  473e9868, c0418a8e, a69192d5 et e6f8a751.
- **G8. Un Ordre religieux est une institution, non une figure** : « of the Jesuit Order » et « founder of Order » ne
  font pas de D4. Unités e3860801 et a69192d5.
- **G9. Le lien de l'aspect d'un tiret avec X, quand l'aspect n'est ni une action ni une rubrique** (« Saturne -
  progéniture, compagnon(s), suite etc. ») : une relation `lex:de` et des `distincts`, écrits **sans mots**, parce que le
  libellé n'a pas de mot pour ce lien (4.9 : « l'aspect se lit avec X pour participant »). Unité b83f2972. Le rôle sans
  mots de b4741b6b relève de la même idée.
- **G10. Des synonymes dont le rôle de X diffère d'un terme à l'autre** (« baptism, consecration, taking vows of male
  saint ») s'écrivent par une disjonction de groupes, non par une union sur un seul événement. Unité 98ef44df.

## 2. Unités en difficulté

- **ef94062e (94B161 en), confiance basse.** Les enfants (94B1613, le suicide d'Eurydice ; 94B1611, Antigone enterre son
  frère) ne montrent pas Créon qui interdit. Le libellé désigne donc aussi un épisode et sa suite. Le guide n'a pas
  d'autre écriture que Φ (3.3, `designation_d_episode`). Par l'argument des enfants (8.2), la lecture en scène serait trop
  étroite. Je la garde et je le signale. Il faudra peut-être un principe : **à décider**.
- **329f2c76 (46E61 fr), confiance basse.** Pour « (morse) », le 2.1 n'offre que l'union ou le concept. Le concept limité
  au morse est exclu par l'enfant « télex ». L'union est retenue faute de mieux, alors que « morse » n'est pas un
  synonyme de « télégraphie ».
- **44c59746 (47F en), confiance basse.** Pour « before and after production », aucune fonction de la liste ne convient :
  j'ai pris `autre`. Les enfants imposent une disjonction. Le repère « production » n'est pas un récit, donc pas un
  `source_texte` (3.10). J'ai écrit des éléments `autre`. C'est une lacune du guide.
- **741e2b5d (11C14 en), confiance basse.** « ~ symbol of God the Father » est écrit en `theme` (4.3), avec un D4
  lexical. Une écriture par un élément `symbole` (3.9, L9) serait aussi fidèle. Les deux sont non représentables.
- **0f687859 (29 fr), confiance basse.** J'ai relevé deux D1 de synonymes (départage mécanique du 3.2) et un D7. Comme
  l'élément `genre` ne porte pas de propriété, j'ai fondu le mot de genre et ses adjectifs en types. J'ai lu
  « fantastiques » comme un adjectif.
- **b83f2972 (91B1119 fr), confiance basse.** G3 et G9 s'y appliquent ensemble.
- **a2699f69 (92L71 en), ambiguïté intrinsèque.** Je lis le 4.5 ainsi : la lecture résiduelle s'écrit si une source la
  suggère (ici la sœur « single named centaurs »), et ne remplace la générale que si une source exclut celle-ci. Aucune
  ne l'exclut, donc les deux restent. Une autre lecture du 4.5 garderait la seule lecture générale.
- **04e6eb02 (92LL714112 en).** Le rattachement de « female centaurs » à Eurytion s'appuie sur le parent qualifié et sur
  la sœur « the centaur Eurytion ». Ce rattachement est moins net que dans 44GG522.
- **473e9868 (98C(CAMMA)7 en).** Il manque le générique « person from classical history » à la sœur 98C(CAMMA)5, et le
  parent ne le porte pas. Au sens strict du § 6, il est donc une `difference`, ce qui va contre l'esprit du gabarit. Dans
  98B(PYTHAGORAS)8, au contraire, il est dans toutes les sœurs, et il est `non_distinctif`.
- **43e02903 (11HH(PETRONILLA)82 en).** « handling » suit R-16 (`lex:handle`), mais « occurring during » garde la forme du
  participe et sa préposition (5.2, comme `armed_with`). La frontière entre R-16 et le 5.2 n'est pas tracée.
- **6202f0ee (31AA2363 fr).** R-9 exclut l'énumération, et j'ai pris `epithetes_coordonnees` pour deux participes d'état.
  Les états sont écrits en propriétés, non en une conjonction de types, car le 3.12 vise des noms.
- **b3e65947 (83(OVID…II:496-507) en).** J'ai relevé un D2 pour un verbe commun à deux figures (3.4, comme « Joab and his
  army marching »), et écrit un événement par figure (R-5 par analogie). Le résultat de « become » est un élément
  `autre` (L5).
- **99671e82 (73F29221 fr).** Les objets coordonnés « de l'or et de l'argent » sont en `coordination_entites`,
  `copresence`. R-9 exclut l'énumération. Le parent est une histoire, mais ces objets ne désignent pas l'épisode.
- **9c3a7fe7 et 6a4bf4fd.** G1.
- **8b1e8ed1 (97F fr).** L'enfant 97F4 (« Sciron's bones changed into cliffs ») n'a pas d'homme pour patient. C'est un
  doute sur l'étroitesse de Φ. Je l'ai gardé.
- **e8930924 (11H(LEO THE GREAT)1 fr).** J'ai pris les clés `LEO THE GREAT` et `LEON IER LE GRAND`. Le 5.3 rattache le
  surnom à la désignation, mais ne dit pas s'il entre dans la forme du libellé.

## 3. Escalade

Aucune unité n'est bloquée. Les points à décider, que je ne tranche pas en règle, sont G1 à G10 (en particulier G2, G3
et G4, qui touchent à la liste fermée des déclencheurs ou au contenu figuré) et le cas des libellés d'épisode dont les
enfants ne sont pas des sous-scènes (ef94062e).
