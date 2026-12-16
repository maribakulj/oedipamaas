# Difficultés de l'annotateur Y (guide 2.1)

Une ligne par point où le guide ne m'a pas permis de trancher, avec l'id de l'unité et ce que j'ai fait.

## Motif `cle_nom`
- 7169ad54 (98B(PAULUS, L.A.)69) : la clé de notation « PAULUS, L.A. » (virgule) est refusée par le motif. Écrit « PAULUS L.A. » en première clé, puis les formes du libellé.

## « en » + nom (D5) : lettre du § 2.1 contre le sens
- e3009ec1 (« ange(s) en adoration »), 89a8334d (« en exil »), 8ba1b80f (« dessin en perspective »), 741b354b (« en conversation ») : le « en » + nom déclenche D5 par la lettre, mais c'est une manière ou un état, pas un rôle ni une apparence. Relevé D5 avec `autre_entite` (relation lex:en), sauf 8ba1b80f (`meme_figure`, par l'anglais « perspective drawing »). Le guide devrait dire si D5 vaut pour « en + nom d'état ou de manière ». « en Assyrie » (lieu) : non relevé.
- 6057d0d6, 11H(...) autres : non concernés.

## Orientation du « ~ » (§ 4.3)
- da56f995, 438efd64, f065f1a9, 5072a5b0, 0ff294c1, b8dc3d87, 98c94bd1, 40c5439e, be6345d8 : la règle « sujets = référents de X, aspect = éléments de Y » donne, pour « post-mortem occurrences ~ St. Genevieve », le sujet « occurrences » et l'aspect « Geneviève ». J'ai suivi la lettre (sujets = X avant le « ~ »), mais le sens est l'inverse (les occurrences au sujet de Geneviève). Le guide ne dit pas où vont les éléments d'un tiret (« - finding, transportation… ») quand ils suivent un « ~ » ; je les ai mis dans l'aspect avec le reste de Y.
- be6345d8 (« banquet ~ nature morte ») : « ~ » + mot de genre. Le guide ne dit pas comment combiner theme (« ~ ») et genre/sujet_oeuvre (D7) : j'ai écrit genre, sujet_oeuvre et theme (redondants, tous non représentables).

## D1 : virgule entre adjectifs, « / », point-virgule entre propositions
- f065f1a9 (« fabulous, clearly legendary extensions ») : virgule entre deux adjectifs de nom non figuré. `epithetes_coordonnees` (3.12 vise des noms de qualité d'une figure) ; Φ = deux propriétés conjointes ; une union reste possible.
- 9b64a7fc, bf2b1640 (« legendary/historical ») : « / » entre adjectifs, lu comme alternative (union de propriétés), `alternative_explicite` ; la lecture « et » (conjonction) n'est exclue par aucune source ; non développée en seconde lecture.
- 92670c1b, 741b354b : « ; » entre deux propositions, « et » entre verbes d'un même sujet, ou participes passifs coordonnés (ca4dfce9) : relevés D1 avec la fonction `autre` (description écrite) ; le guide ne dit pas si deux propositions sont « de même nature ».
- 2360d434, 3ef17b5c, d8ae936d : « ; » entre une liste de noms et une liste de noms cités (Ripa) : un D1 par liste ; le « ; » n'est pas relevé à part. Les noms cités (variantes d'un nom) sont classés `enumeration` par le départage 3.2 (aucune source de synonymie) alors que ce sont des variantes de nom ; Φ les rend par des clés de nom.
- 8735e83f : le même groupe « religions, cults and doctrines » écrit deux fois : deux D1 aux étendues distinctes (le guide interdit la même étendue pour le même déclencheur) mais un seul référent.

## Départage 3.2 mécanique, résultats surprenants
- a63470b0 (« petite enfance, enfance, éducation ») : les mots-clés ne contiennent qu'un terme tel quel (« petite enfance »), d'où `synonymes`, alors que l'anglais a trois termes ; Φ identique à une énumération.
- 11G… non concerné.

## Quand le D2 est-il déclenché ?
- efbea02b (« entre le Bien et le Mal ») : Bien et Mal sont des abstractions ; je les ai tenues pour des figures (personnifications) pour le D2 « entre X et Y ». Le mot-clé unique « bien et mal » est un indice de paire lexicalisée, que j'ai écarté par la règle « des figures ne font jamais une paire ».
- 280c787b (« praying for the dead ») : « the dead » pris comme figures (D2) ; bénéficiaire = relation lex:for (pas de rôle).
- f20b4eca (« amoureux de ») : un état à deux figures écrit en relation lex:amoureux_de plutôt qu'en événement avec `porteur` (qui rend L5).
- b9555c34 (« donne l'ordre de tuer tous les enfants ») : discours rapporté (5.6) : le contenu est un concept, les enfants ne sont pas figurés, donc pas de D2 ; discutable.
- 0c4e699b (« alliance de Dieu avec Moïse ») : « alliance » pris comme nom d'action (D2, co_agent) plutôt que D4.
- 9577164e (« le Pharisien priant … avec le collecteur d'impôts repentant ») : « avec » = compagnon (D3) ou participant régi (D2, co_agent) : deux lectures (ambiguïté intrinsèque).

## D3 et « with » sans objet ni figure
- aa52f74b (« man with dropsy »), c58a79e4 (« l'Enfer … avec le diable ») : « with » entre une figure et une maladie / un lieu : D3 par la lettre, le sens est une propriété ou un cadre.
- 57f69b37 : portée de « in the temple » (Alexandre seul ou aussi Jaddus ?) : relation de la seule figure, selon 3.6.

## « of » : figure ou chose ?
- d8ae936d (« guardian of the winds ») : les vents sont-ils des figures (D4) ? Traités comme choses (relation lex:of).
- 71E… : « alliance de Dieu » : voir plus haut.

## Mots de rubrique et noms d'action
- fa319a15 (« early life of male saint ») : « life » n'est pas dans la liste des mots de rubrique (4.9 : « life-story », « vie ») ; traité comme rubrique (theme L1).
- aaf1c29a, 618cb185 (« exploits majeurs », « les amours ») : non listés en rubrique : noms d'action, événement dont X est agent (choix du 5.6 pour le rôle).
- 8393cca2 : « Non co-operation » : préfixe « non » d'un nom, pas D10 : un seul type lex:non_co_operation.

## Marquage et héritage
- 5c7f3c7a (« saddle ») : le parent « saddle and bridle » nomme la selle sans qu'on sache s'il l'implique : marqué `difference`.
- 5e885f59 (« sitting on the ground ») : figure héritée du parent (« sitting figure »), marquée non distinctive.
- Éléments d'un union dont le parent contient un seul terme (068a3c26, b118c166) : marqués non distinctifs car impliqués (la classe générale).

## Numéral
- 89a8334d (« dix tribus »), caea1c9c (« 12 hours ») : `epithete_d_un_ensemble` ou `cardinalite_figuree` : aucune source n'exclut ; deux lectures. 0ff294c1 (« sept sacrements ») : cardinalité écartée par les enfants. Pour l'ensemble, j'ai écrit une propriété (lex:dix, lex:12) plutôt qu'aucun élément ; le guide dit seulement « pas d'élément nombre ».

## Autres
- Écriture de « larger than normal » (48ab2695), « church interior » (82945214), « chimney ornaments » (3f025436) : décomposés (aucune source ne les donne d'un mot) ; la façon d'écrire un complément comparatif ou un nom modificateur n'est pas fixée.
- Sorte d'un référent pour une discipline, une notion (sociology, literacy) ou un événement-nom (tournament) : `concept` ou `individu`, événement ou référent ; non réglé.
- « (chemin de fer) », « (planète) » : gloses de domaine ou de sens sans « or » : pas de construction ; écrites en propriété ou en type.
- Notations 83(OVID, Metamorphoses III:…) : la référence est dans la notation, non dans le libellé : ni D8 (aucun suffixe) ni source_texte.
- 6057d0d6 (« 'Torah' and other books ») : « other books » n'est pas relevé D11 (« other » = autre que la Torah, non résiduel des sœurs) ; un nom propre et un type ne se mettent pas en union : deux référents en disjonction.
