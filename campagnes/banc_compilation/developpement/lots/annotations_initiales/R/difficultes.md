# Difficultés rencontrées par l'annotateur R (guide 2.1)

Une ligne par point où le guide ne m'a pas permis de trancher : l'id de l'unité, ce que j'ai fait.

## Motif `cle_nom`
- 658e5fda, 52c090bd (95B(HERO & LEANDER)6 et 1) : la clé de la notation « HERO & LEANDER » est refusée par le motif (« & »). Écrit HERO et LEANDER, deux référents distincts, sans la clé de la notation.
- e5a71b60, 46fb8b61 (83(OVID, Metamorphoses XIII:…)) : la clé « OVID, Metamorphoses XIII:576-622 » est refusée (virgule, minuscules, deux-points). Non écrite : la notation désigne un passage, non une figure.

## D2 (nom d'action ou verbe à plusieurs figures)
- 658e5fda, 52c090bd : « (story of) Hero and Leander - suffering / early life » : deux figures nommées participent à un nom d'action (gabarit 4.9). D2 relevé au sens littéral, bien que ce ne soit pas une relation entre elles (deux patients). Signalé en commentaire.
- 573b5ce4 : « Mary Magdalene, Martha and Lazarus … are set in a boat » : D2 relevé au sens littéral (plusieurs figures patients), mêmes réserves.
- 5d888499, 82f8ccbd, 5086b675, c492e7dd, 204ecde7 : D2 sans difficulté (verbe ou passif à deux figures).
- fee0a866 : « des anges portent l'âme d'Étienne » : une âme n'est pas dans la liste des figures (personnes, êtres divins, animaux, personnifications) : pas de D2 ; seul le D4 « l'âme d'Étienne ». Doute.
- cb144dae : « guerre avec la Syrie et avec Israël » : Syrie et Israël lus comme des entités politiques, non des figures ; pas de D2, relations `lex:avec` de la guerre. Le guide ne dit rien des pays.
- 40f29e85 : « flagellation by soldiers, Christ usually tied to a column » : le Christ est dans la partie facultative (« usually ») ; je n'hérite pas le Christ du parent pour la victime ; pas de D2.
- ffb91b25 : « ordered to leave Egypt with Sarah » : traité en discours rapporté (5.6) : le contenu en `concept`, Sarah non figurée et pas de D3, bien que Sarah soit dans le parent. « summoned before Pharaoh » : Pharaon relié par `lex:before`, pas par un rôle. Confiance basse.

## Rôles
- 69b27313, 51584a1d, 52a0f05a, c8733ae7 : « infancy, upbringing », « relationships of X » : rôle `patient` ou `agent` pour le complément en « of » ; le guide ne dit pas pour un nom d'état (`porteur` aurait fait sortir Φ du langage) ni pour « relationships ». Choisi patient (état) et agent (activités, relations).
- 82f8ccbd : « complains to Christ about Mary » : Marie en `theme`, choix hors guide.
- 5a6fb55f : « montrant le portrait à la Madone » : patient pour le portrait, destinataire pour la Madone ; l'anglais dit « portrait of the Madonna » (autre rattachement) ; je juge le français.
- c5d02580 : « ressuscite … de la mort » : « de la mort » écrit comme relation `lex:de` du duc vers un référent « mort » ; le guide ne traite pas ce complément.
- fee0a866 : le but « au ciel » est une relation de l'âme (le porté) ; 3.6 ne donne que le déplacement d'un sujet.

## D3 : « with » de manière ou de matière
- 4df475d9 : « blowing with rounded cheeks » : D3 sur « with » de manière ; le vent est lu comme une personnification (figure).
- b93d67c1 : « making man with a clod of earth » : D3 plutôt qu'un rôle `instrument` ; le guide ne dit pas lequel quand « with » donne la matière.
- 520efcaf : « hand holding the breast » : pas de D3 ni de D2 (une main n'est pas une figure) ; l'événement `hold` s'écrit dans Φ.

## Construction D1 : virgule, « / », « etc. »
- 1b7755de : « Lazare de Béthanie, évêque de Marseille, frère de … » : les virgules sont des appositions en chaîne, non un D1 (le guide traite « and », non la virgule d'épithètes).
- 5086b675 : « un/des » : le « / » est un D1 littéral ; fonction `autre` (alternative de nombre), sans effet sur Φ.
- ec91069e, 4c8ff123 : « etc. » : pas de D13 relevé (le guide ne le cite pas).
- 2d21dadf, 7d99d003, 33d107db : départages synonymes / énumération appliqués à la lettre (règle 2 du 3.2) ; pour « garment, 'ephod' » cela donne des synonymes, bien que « garment » soit plus général.

## Mots de rubrique et générique de gabarit
- e39dbd5e (« attributs de Vulcain ») : « attributs » n'est pas dans la liste des mots de rubrique du 4.9 ; lu comme possédé (D4). Une lecture thématique n'est pas exclue par une source.
- 4c8ff123 : « descendants, compagnons, suite, etc. de divinités non-chrétiennes » : le générique n'est pas un D4, mais le guide ne dit pas comment relier une énumération non rubrique à X ; relation `lex:de` ajoutée.
- 51584a1d, 52a0f05a : le même générique est `non_distinctif` pour Pythagoras (toutes les sœurs l'ont) et `difference` pour Navius (la sœur 98B(NAVIUS)5 ne l'a pas) : conséquence stricte de la règle 6.
- cb144dae : « histoire d'Achaz » après un « ~ » : D4 au sens littéral ; « histoire » n'est pas traité comme mot de rubrique hors du gabarit tiret.

## Sens marqué, noms, types
- 33d107db, 6df6ea08 : « 'ephod' », « 'Libertas' » : type ou nom ? Écrit comme types dans une union ; aucun concept déclaré.
- 3899a4f3 : « the Preacher » écrit comme nom (majuscule dans les deux langues) ; la citation entre guillemets simples est un contenu rapporté (concept d'un seul type).
- 26d3ed19 : « Gorgon's head » est mot-clé entier (un seul type possible) mais « 's » est un déclencheur : écrit deux référents (type `gorgon`, jamais Méduse). Le français (0aa0b9c9) dit « Méduse » et est écrit avec un nom.
- 06d943a8 : « the Evangelist » : type, non surnom.
- 0475b35f : « 'Eolo' (Ripa) » : renvoi D6 ; « Eolo » pris comme variante de nom.
- 8133c8a1 : « the Servites » : nom de groupe, mais le français dit « Servants ».
- 294cd9e9 : « (enfant) » : glose qui précise l'âge ; écrite comme type de plus (le guide ne la traite pas).

## Numéraux
- 96975e2e, e040a6b9 : deux lectures (cardinalité figurée ou épithète d'un ensemble) sans source qui écarte l'une.
- 6df6ea08 : « seven gifts » : épithète d'un ensemble, écartée par « one of » et la sœur, sans `nombre`.
- aa592a3c : « triple » n'est pas un numéral du guide.

## Élément `autre` et événements
- 631fcd61, 96975e2e : un gérondif « en portant » ou « pendant » relie deux événements ; aucune limite L ne le couvre : élément `autre`, limite `autre`.
- 4df475d9, 8d973347, 408f4ff7, 0940f365 : un nom d'action sans participant est un événement ; une relation d'événement (« sur tissu », « in the open air ») : exprimable selon moi, le guide n'en dit rien.
- 5baa8222 : « empoisonnement : ergotisme » : la règle de la catégorie impose un seul référent ; un référent de sorte `processus`, sans événement.
- c8733ae7 : propriété (« friendly ») d'un événement : tenue pour exprimable.
- de31f540 : sorte `individu` pour « day and night » (le guide ne dit pas comment sortir les durées).

## Marquage
- cb144dae, d9644787 : le « ~ Y » est non distinctif parce que le parent porte déjà Y ; pour d9644787 aucune sœur n'a de « ~ », marquage sur le seul parent « tablettes à écrire » : doute.
- c662b587 : « combustion » non distinctive d'après le parent français « mode de combustion », alors que l'anglais dit « burning ».

## Point de langue
- 71T : « le livre de Tobit » : titre d'œuvre (D6) ; pas de D4 pour « de Tobit », interne au titre ; la lecture « un livre de Tobit » est écartée par le parent et les enfants.
- 5fcdb740, b26b2652 : cadre de lieu avec verbe de déplacement : relation de la figure vers le lieu.
