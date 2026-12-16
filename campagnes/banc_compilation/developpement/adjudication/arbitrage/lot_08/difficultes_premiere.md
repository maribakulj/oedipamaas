# Lot 08 : difficultés de la lecture première (arbitre A8)

Premier temps seulement (GUIDE_ADJUDICATION § 3). 47 fiches dans `premiere/<id>.json`, `annotateur` « A8-premiere »,
guide 2.1, journal R-1 à R-36. Elles passent toutes le schéma 2.1 (Draft 2020-12), les contrôles croisés du § 10, R-F1
et la règle fixe du § 7.2. Les q_ref passent aussi la lecture stricte des contraintes (une variable liée seulement
dans les branches d'un `ou` n'est pas admise). Le validateur et ses contre-épreuves (12, toutes rejetées) sont dans le
brouillon de l'arbitre. Rien n'est scellé ici.

## 1. Les unités en difficulté

| unité | notation | la difficulté |
|---|---|---|
| f86b15b3 | 98C(SPARTAN WOMEN)4 | « relationships » est lu comme un nom d'action ou d'état (le gabarit l'oppose à « activities ») : pas de D4, les femmes sont agents. Le guide ne dit pas si ce mot est un nom d'action ; s'il ne l'est pas, c'est un D4 et une possession. |
| 628e70c7 | 31AA25433 | Un nom de geste entre guillemets apposé à un infinitif : écrit par R-10 (un référent processus). « une autre personne » suppose un agent non nommé. La portée de « deux » sur « mains » est lue d'après l'anglais « both ». Confiance basse. |
| 14545aa1 | 71Y2(Eccles. 1:4) | La citation est un `source_texte` sans D6. Le 4.3 est appliqué à la lettre : le sujet du theme est le texte (R-28 ne vise que les notations à nom de figure). Fiche intrinsèque : rien ne tranche entre `cardinalite_figuree` et `epithete_d_un_ensemble` pour « the three ages of man ». |
| 48552508 | 71E31211 | D1 entre deux participes d'un même sujet (« faites et utilisées ») : aucune fonction de la liste ne convient, d'où `autre`. Le but « à rassembler le peuple » est écrit en concept (R-13 et R-25 étendus à « à »). |
| 21d3c13e | 98B(SABINUS, J.)61 | La clé « SABINUS, J. » est refusée (E-3). Le point-virgule entre deux propositions est lu comme un D1 `autre`. Le moyen (« en lui montrant ») est écrit par R-31 (non représentable). « pitié » est pris pour un nom d'état, d'où pas de D4. |
| e692b636 | 92M136 | L'informatrice (« apprend de la nymphe Aréthuse ») n'a pas de rôle dans la liste : écrite par une relation `lex:de` de l'événement. Conflit libellé / enfants (Hécate, Apollon) : les enfants n'excluent rien, selon la pratique de E-8. |
| 22847b7f | 71E13852 | La parenthèse narrative « (quand la nuée s'élève …) » n'est ni facultative ni un renvoi : elle est mise dans Φ (5.1). Doute : elle peut n'être qu'une note. « alors » et « quand » sont écrits par R-31. |
| 69b08b97 | 71O952 | Les enfants (« Tyrus as a wealthy ship … ~ Ezekiel's prophecies ») ne montrent pas Ézéchiel. Une lecture en rubrique (theme sur Tyr) les couvrirait, mais pas la scène que le libellé dit. Retenue : la scène seule ; les enfants n'excluent rien (E-8). |
| 940705a5 | 71P34 | La règle mécanique du 3.2 (un seul des termes parmi les mots-clés : « châtiment ») donne `synonymes` pour « le châtiment et la libération ». Le Φ est une union, la même qu'en énumération ; la conjonction des deux est écartée par les enfants. |
| 0220e8ff | 11HH(SOPHIA)7 | « (Foi, Espérance et Charité) » est lu comme des variantes de noms (des clés, sans D1). Le nombre « trois filles » est porté par trois référents nommés et distincts (pas d'élément `nombre`), si bien que le Φ est le même en épithète. L'énumération des aspects est écrite en disjonction, parce que les rôles diffèrent (patient, agent). |
| 81735781 | 31A35 | Le numéral « five » est dans une glose qui marque le sens. Il est relevé en D12 (`epithete_d_un_ensemble`) à la lettre du 2.1, et la glose fait un concept (5.4). |
| 5c80da08 | 42D119 | Pas de D1 : la virgule sépare un groupe verbal et un groupe nominal (pas de même nature). |
| 55b13fa2 | 41B123 | La combustion, nom d'action, est écrite comme un événement qui tient le rôle d'agent du passif (« dégagé par »). |
| 8b600958 | 71C1291 | « his army commander » est décomposé (5.2) ; l'autre langue rattache « his » à l'armée. Le chef est relié à l'armée par `lex:of` sans `mots` (comme R-24). |
| 023f9ee0 | 83(OVID, Metamorphoses III:638-691) | D1 « ship and crew » : `coordination_entites` faute de mieux (une chose et un groupe). Le possessif partagé est écrit par un D13 `tete_seule`. |
| 8d339fd6 | 98B(AQUILIUS, M'.)8 | La clé « AQUILIUS, M'. » est refusée (E-3). Le générique est une `difference` parce que la sœur 6 et le parent ne le portent pas (§ 6 à la lettre), alors qu'il est `non_distinctif` dans fdb022ba, où toutes les sœurs le portent. |

## 2. Les clés refusées par le motif `cle_nom` (E-3)

Pour 21d3c13e et 8d339fd6, la clé de la notation est gardée en tête, avec la virgule retirée : « SABINUS J. » et
« AQUILIUS M'. ». Viennent ensuite les formes du libellé (« JULIUS SABINUS », « MOENIUS AQUILIUS »). R-2 ne vise que
« & ». L'errata ne fixe pas de pratique unique (G et H ont contourné le défaut chacun à leur façon). L'adjudication
compare ces unités modulo la clé.

## 3. Les critères généraux adoptés, que ni le guide ni le journal ne donnent

1. Un point-virgule entre deux propositions à verbe conjugué est un D1 de fonction `autre` (conjonction des deux
   scènes) : 21d3c13e, 3a2fcbb7.
2. `distincts` n'est écrit qu'entre des figures (personnes, animaux, groupes), jamais avec un objet. Deux exceptions,
   où la construction l'exige : la possession D4 (3.7) et la coprésence D1 (3.3).
3. Un verbe conjugué à sujets ou objets coordonnés donne un seul événement. R-5 n'est appliqué qu'aux noms d'action :
   05bd3907, « temptation of male saint » pour un couple.
4. Une origine (« de Padoue », « of Bethany ») est une relation, même quand la clé de la notation la contient
   (ANTONY OF PADUA, puis ANTOINE).
5. Les `sujets` d'un `theme` sont tous les référents et tous les événements de X.
6. Un nom de sentiment ou d'état (« pitié ») ne fait pas de D4, comme un nom d'action. Un nom d'attribut (« gloire »)
   en fait un.
7. Le but introduit par « à » + infinitif après « utiliser » est traité comme un contenu non figuré (concept,
   `theme`), par extension de R-13 et R-25.
8. Une citation entre guillemets qui désigne le texte de la notation est un `source_texte` sans D6. Sa coordination
   interne ne compte pas.
9. La source d'une information (« apprendre de X ») est écrite par une relation `lex:de` de l'événement vers X.
10. Une liste de variantes de noms entre parenthèses donne des clés, même si elle contient « et » : pas de D1.
11. Le titre « St » et le générique « saint » d'une même figure font chacun leur élément `type`, même si les deux
    portent `lex:saint` (b7b082f8).

## 4. Escalade

Aucune escalade bloquante : chaque feuille est complète et lisible, et aucune contradiction du guide n'a empêché une
fiche valide. Plusieurs critères généraux du § 3, dont la classe de « relationships » et le point-virgule entre
propositions, mériteraient une règle du journal au second temps, si les fiches X et Y y divergent.
