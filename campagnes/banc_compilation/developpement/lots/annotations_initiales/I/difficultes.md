# Difficultés de l'annotateur I (guide 2.1)

Une ligne par point où le guide ne m'a pas permis de trancher. Entre crochets : l'indice de l'unité dans la feuille, puis son `id`.

## Schéma
- [89] 1ac5bdf7 (98B(GRACCHUS, TIB. S.)3) : le motif `cle_nom` refuse la virgule de la clé de la notation « GRACCHUS, TIB. S. ». J'ai écrit « GRACCHUS TIB. S. » (virgule retirée) puis « TIBERIUS SEMPRONIUS GRACCHUS ». Aucune autre clé réelle n'a été refusée (l'apostrophe de « COMMEDIA DELL'ARTE » passe).

## Le « ~ » (4.3, 4.9)
- [0] a69192d5, [4] e6f8a751, [30] 8a56b7dc, [41] e8930924, [58] 473e9868, [70] c0418a8e : un « ~ » après ou avant un mot de rubrique (« specific aspects ~ saint », « occurrences ~ person… »). Le 4.3 dit sujets = X, aspect = Y, mais le 4.9 dit que le générique après le « ~ » reprend la figure X et qu'un mot de rubrique donne un theme dont la figure est le sujet. J'ai pris le sujet = la figure, l'aspect = le mot de rubrique (concept `lex:aspect` + propriété). Le guide ne les concilie pas.
- [4] e6f8a751 : deux « ~ » dans un même libellé : deux theme, un D9 à deux précisions `aspect`.
- [27] 2d2f26fc, [57] 51dabd24, [64] ee6dce68, [6] dde95b5a, [40] 741e2b5d : « X ~ Y » à la lettre du 4.3 (sujets X, aspect Y). Dans [64], la catégorie après « : » est mise sur le référent X, comme 47D8(PLANE), non sur « birds ».

## Union de termes qui ne sont pas des types nus (5.2, 3.1)
- [4] e6f8a751, [6] dde95b5a, [14] d9d3f356, [63] 98ef44df, [65] 2ba02109, [85] 481df815, [92] 6a4bf4fd, [18] 0f687859 : les termes énumérés sont des structures (événement + participant, nom propre, chose et événement). Le 5.2 ne parle que d'unions de types sur un référent ; un nom propre n'a pas d'union ; j'ai écrit une `disjonctions` à plusieurs groupes. Dans [33], [17], [86], [76], où les termes sont des noms d'action sans participant propre, une union de prédicats sur un événement.
- [17] 95A(ANCHISES)4, [51] 98B(SCIPIO…)4 : « activities, relationships » : événement dont X est agent ; adjectifs coordonnés en union de propriétés sur l'événement (ellipse `tete_seule` écartant la portée étroite par la sœur 5). Le guide ne dit pas si un nom d'état (« relations ») est un nom d'action.

## Départage synonymes / énumération (3.2) : la règle mécanique donne parfois un résultat contre-intuitif
- [2] 09228e2b (« oeufs, plats d'oeufs »), [18] 0f687859, [33] 36573d46, [63] 98ef44df (baptême, consécration, prise de voeux : trois événements), [86] b90b8489 : synonymes par un mot-clé unique ou par moins de termes dans l'autre langue ; je l'ai suivie. Dans [63] et [18], le Φ ne peut alors pas rester une union de types (rôles différents, genre et chose mêlés).
- [52] 48C514 : énumération (aucune source) ; l'union « peinture, tableau » est impliquée par le parent « peinture », donc non distinctive : j'ai lu `implique` à la lettre, sans différence. Doute.

## Déclencheurs douteux
- [10] f9e09bee, [19] 7ce0a98f : « avec » + objet sous un participe. D3 relevé (3.5 renvoie à 3.6), alors que D3 dit « non régi par un verbe ». Φ : rôle `instrument` dans [10], relation lex:avec dans [19].
- [15] 16c1f3a7, [71] b11b4ded : « en route », « en conflit » : locutions, pas de D5 (« en » + nom, mais ni rôle ni apparence).
- [18] 0f687859 : « représentations surréalistes » = D7 (aucune source ne l'écarte), mais Φ n'a pas de place pour « surréalistes » (genre composé `lex:représentation_surréaliste`). Liste mixte (chose, genre, adjectif) : fonction et structure incertaines (confiance basse).
- [34] 42AA361 : « other person than mother » : D10 `sauf`, non D11 (« other … than » n'est pas un résiduel).
- [36] f07736bb : « the book of Judith » : D6 `libelle_entier` sans numéros ; « of Judith » n'est pas un D4 (titre).
- [40] 741e2b5d : « symbol of God the Father » : D4 par la lettre (« of » + figure divine), mais écrit avec un élément `symbole` (L9) dans l'aspect, non une relation lex:of.
- [53] 0a615356 : « X is betrayed and Y kills her » : D1 de deux propositions, fonction `autre` (aucune ne convient) ; je lis les deux événements comme exigés.
- [55] b3e65947 : `designation_d_episode` par lecture large du 3.3 (parent = livre d'un recueil de récits) ; [14] d9d3f356 par la lettre « renvoi au passage ». Φ identique à `copresence`.
- [66] 5affb18b : numéral dans une glose entre parenthèses (« one of the four main directions ») : D12 `epithete_d_un_ensemble`.
- [46] 91B1119, [76] 47C5 : « etc. » : non relevé (pas dans la liste ; le 3.1 ne cite que « and variants/similar/others »).
- [84] 71C3123 : « fait voeu de n'adorer que Dieu » lu comme discours rapporté : pas de D2 (Dieu non figuré), « ne … que » non écrit.
- [87] 44c59746 : « before and after production » : D1 entre deux prépositions de temps, fonction `enumeration` faute de mieux (enfants) ; aucun référent figuré : un concept, union de deux composés. Confiance basse.
- [67] 6202f0ee : « couché sur un flanc, étendu » : épithètes conjointes ou postures alternatives, aucune source ne tranche : deux lectures.
- [77] a2699f69 : « (in general) » avec la sœur « single named centaurs » : la lecture résiduelle est suggérée sans que rien exclue la générale : deux lectures, `precisions_en_alternative`.
- [98] 6fa71380 : « (or Simon the Canaanite) » : D1 `alternative_explicite`, mais Φ en nom à alias (un seul référent).
- [85] 481df815 : « de Saragosse (ou de Valence) » : origine alternative, disjonction de deux lieux.

## Rôles et relations entre événements
- [7] eade4d4b : « listens to » : rôle `theme` pour Posidonius (pas de rôle « stimulus »). [10], [19], [78] 9b026897 (« against Creon » : relation lex:against, pas de rôle), [75] 175bb6ee (« contre lui » : destinataire).
- [16], [24], [25], [38], [61], [93] : relations entre deux événements (`lex:during`, `lex:avant`, `lex:combiné_avec`, `lex:pour`, `lex:sous`) : je ne sais pas si le langage de requêtes admet une variable d'événement dans `relation`. Les Q sont écrites ainsi.
- [25] 9c3a7fe7, [92] 6a4bf4fd : un possessif ou « 's » devant un nom d'action : D4 (déclencheur lexical) mais Φ en rôle `patient`, non en relation lex:de.
- [5] f38fdf32 : « triumph of Caesar » : rôle `agent` du complément (analogie avec « the dance of Salome »).
- [73] 7b6cec6c : « the son of Odin and Frigg » : Odin et Frigg écrits comme figurés (fidélité à Φ), alors que c'est peut-être une simple désignation.

## Marquage (6)
- [58] 473e9868, [70] c0418a8e, [89] 1ac5bdf7 : le générique « person from classical history » est non distinctif quand toutes les sœurs l'ont ([70]), `difference` quand une sœur ou le parent ne l'a pas ([58], [89]) : lecture littérale.
- [0] a69192d5 : « male » est `difference` (la sœur 11H(PETER CANISIUS)12 ne l'a pas).
- [23] 25FF39(WRYNECK), [34], [39], [44], [72] : lettres doublées à deux parents : aucun élément n'est une différence.
- [23] : le « sauf » du `residu` reprend les sœurs de la feuille, qui ne sont pas les sœurs de « other birds » : portée du residu incertaine.

## Noms et clés (5.3)
- « Antoine de Padoue » [12], « Bernard de Clairvaux » [43, 91] : « de Padoue / de Clairvaux » fait partie du nom (la clé de la notation le porte), non une origine ; contraire à « bishop of Hippo » [3, 80], « d'Hippone », traités comme relation lex:de.
- [37] e3860801 : « the Jesuit Order » : nom de groupe (majuscules dans les deux langues) ; doute.
- [69] 48C8543 : « 'commedia dell'arte' » : nom d'un type iconographique (5.3), sorte `entite` choisie sans règle.
- [13], [68], [47], [62] : une glose entre parenthèses (« (planet) », « (historical epoch) », « (morse) ») écrite comme type de plus sur le même référent.
- [41] e8930924 : clés « LEO THE GREAT », « LEON IER » ; le surnom « le Grand » n'est pas une clé.

## Autres
- [46] 91B1119 : « - progéniture, compagnon(s), suite etc. » sous « (histoire de) X » : aucun lien avec Saturne n'est écrit (appartenance non dite, 5.8), alors que la notation sœur dit « de Pallas » ; Φ est appauvri.
- [14] d9d3f356 : D2 sur « la poursuite de Zébah et Çalmunna » (deux figures patients) ; le poursuivant n'est pas nommé.
- [50] 49E2111 : « théorie de la relativité » décomposé en deux concepts (mots-clés séparés) ; on pourrait y lire un seul nom de théorie.
- [93] 73F29221 : « son palais » lié au roi par l'autre langue (« build him a palace »).
