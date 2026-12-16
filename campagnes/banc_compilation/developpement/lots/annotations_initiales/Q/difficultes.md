# Difficultés de l'annotateur Q (guide 2.1)

Une ligne par point où le guide n'a pas permis de trancher : id (notation) : ce que j'ai fait.

## Schéma
- 1294fe20 (98B(TORQUATUS, T.M.)2) et 95978174 (98B(JUBELLIUS TAUREA, T.)68) : le motif `cle_nom` refuse la virgule des notations. J'ai écrit `TORQUATUS T.M.` et `JUBELLIUS TAUREA T.` (virgule retirée). Le point est accepté par le motif. `&` (11H(BARLAAM & JOSAPHAT), etc.) n'apparaît pas dans mes 100 unités.
- Le `choix` n'existe que pour les constructions à plusieurs fonctions ou à précisions en alternative : un rattachement ambigu (dcd7f4da, 71D1833 ; d53531ba, 92C35) n'a donc pas de `choix` ; les deux lectures ne diffèrent que par leur Φ.

## Déclencheurs lexicaux contre sens
- 5645ea4f (43C941) : « danses en groupe de gens… » : « en » + nom est un D5 lexical, mais ce n'est pas une apparence de figure ; je l'ai traité comme nom à complément (non-déclencheur), Φ décomposé. Même décision pour « en l'honneur de » (86eb2c8d, 12F92(LUDI MEGALENSES)) et « en plein air » (7dc76976, 48CC73513). À trancher par le guide.
- 1f6e3373 (73C465) : « courbée en deux » : numéral lexical (D12) et « en » (D5) à la fois, aucune précision ne convient ; non relevé, locution en un type.
- 422a42cb (33CC333) : « entre richesse et jeunesse » : D2 lexical (« entre X et Y ») sur deux notions, non des figures. Relevé (relation_personnages) avec le doute écrit ; le D1 « richesse et jeunesse » en `autre`.
- ddcdde56 (73A2354) : « Anna's pregnancy » : D4 par « 's » (la liste ne fait pas l'exception du nom d'action) ; mais la grossesse est un état, qui s'écrirait événement + porteur. Gardé en possession.
- 98305b41 (71L122), 01697854 (94L4116), 613fc969 (73F2147) : « 's » devant un nom d'action (« Abijah's war », « Hercules' fight », « Peter's escape ») : j'ai appliqué la règle de « of » + nom d'action (événement, pas de D4), par analogie ; le D4 dit « 's » sans exception.
- f3ec2395 (31A26212) : « une jambe devant l'autre, un genou plié; qui allonge une botte » : virgule entre deux groupes nominaux d'une même posture ; relevé comme D1 `autre` (traits cumulatifs). « qui allonge une botte » sans antécédent : événement sans agent.
- 9e44861d (71F21882) : « Abimélek a la tête fracassée par une meule lancée par une femme » : aucun verbe n'a deux figures comme participants, donc pas de D2, alors que la scène en a deux ; D2 non relevé.
- d643ec03 (71E1112) : « le Pharaon ordonne le harcèlement du peuple juif » : pas de D2 retenu ; ordre lu comme événement + thème (non comme discours rapporté).
- 8b35ffc5 etc. : « seconde » ordinal : modificateur, pas de numéral.
- 9af1b315 (92I7117) : « (one of the Gorgons) » : partitif, non relevé comme D4.
- 1227cadf (31AA237) : « (by the arms, legs, etc.) » : exemples, traité en facultatif (le guide ne cite pas « etc. » dans les marqueurs) ; ni D1 ni D13.
- fec02744 (31A2361) : D3 relevé par « avec » alors que la figure n'est pas dans le libellé (héritée du parent).
- 50fcee28 (83(OVID…V:385-424)) : « Calliope sings: Dis and the rape of Proserpine » : « : » en catégorie (scène + description figurée) ; une lecture « chant, contenu non figuré » (5.6) reste possible. « Dis and the rape of Proserpine » : coordonne un personnage et un événement, `coordination_entites` par défaut.

## Fonctions et départage
- 06771660 (11S711) : « beauty, 'Pulchritudo' » : les deux termes sont mots-clés, donc énumération (3.2) ; 'Pulchritudo' est peut-être un nom de personnification (5.3), traité en type de l'union. Idem 8633f989 (26F22, 'Pruina'), où le départage donne des synonymes.
- 3c6b1f7d (92K11) : « Achéloüs; 'Acheloo' (Ripa) » : énumération par le départage, mais ce sont deux noms de la même figure (identité non dite) ; les enfants excluent la coprésence ; Φ : un nom à deux clés.
- 0c678dbf (12L13(ODIN)) : « la sagesse et de la magie » : le départage donne des synonymes (l'anglais n'a qu'un terme), Φ est une union, contre-intuitive.
- 553e4dd1 (45B433) : « décorations, médailles et autres marques… » : le « autres » se rapporte à la liste, le guide (4.5) fixe le residu par rapport aux sœurs ; synonymes par la règle 1.
- a403006e (73D322) et 8620f0f7 / 7e27bf1e (83(OVID)…) : `designation_d_episode` retenu (renvoi dans le libellé ; parent = recueil de récits). Pour les deux Ovide, le passage est dans la notation, non dans le libellé : j'ai pris le parent comme recueil.
- 1227cadf, 7dc76976, e9595039 : lettres doublées : tout non distinctif (cas permis par 6).
- e9595039 (41AA193) : « civic architecture: inside » : « : » pris en catégorie, `inside` en type sur la péniche : sens non tranché.
- 6da1b61d (25F38(BUSTARD)), fe657b4e (25F37(TROCHILUS)) : « oiseaux coureurs et gallinacés » : pas d'ellipse (gallinacés est un nom), énumération.

## Notation et Φ
- 8166caf9 (11H(HOMOBONUS)13), fe460a60 (11H(GILES)1), 0dde56ec (11H(WENCESLAS)2), da72222f (95A(GERYON)8) : le « ~ » ou le tiret qui suit un mot de rubrique avec le générique « saint » après : j'ai pris sujets = la figure, aspect = la rubrique (4.9), contre la lecture littérale de 4.3 (sujets = ce qui précède « ~ »). « early life of St. Wenceslas » : pas de D4 pour « of » + nom propre après un mot de rubrique.
- 11H(NAME) nus : l'ordre des clés quand la notation et le libellé donnent la même forme : une seule clé.
- 459c9758 (11H(JUDOC)) : « prince breton » gardé en un type dans la conjonction (épithètes coordonnées) ; « prieur général » et « Minister General » décomposés ; « male saint » en un type (l'autre langue en un mot). Aucune règle ne couvre une conjonction de types composés.
- 5a9c8e15, 96e81815, f7ad7aaf : « of Maastricht », « of Liège » : relations lex:of depuis la figure, sans distinguer origine et siège.
- Rôles non prévus : « visions of X » (patient), « amours de X » (agent), « receiving » (agent), « against » (patient), « fight with » (co_agent, plus forte, seul cas de plus forte).
- 4c3aa075 (92E41) : nom marqué en différence (il distingue de la sœur) alors que le parent « Hesperus and Phosphorus » pourrait l'impliquer.
- 06771660 : « one of the seven » : `epithete_d_un_ensemble`, sans nombre ; « one » non numéral.
- a295911a (98C(CORNELIA)51) : « two young sons, Tiberius and Gaius S. Gracchus » : écrit en deux référents nommés (sans collection ni nombre) ; nom de famille partagé non restitué.
- 98305b41, 613fc969, 95978174 : l'antériorité (« had shown off », « et puis », « after ») n'a pas d'élément propre ; « after » en relation entre événements (non vérifiable dans le langage des requêtes : variable d'événement dans une `relation`).
- 95978174 (98B(JUBELLIUS TAUREA, T.)68) : contenu d'un « pour montrer… » écrit en un type unique ; D4 « la clémence du Sénat » relevé sans élément propre.
- 3e88a7b6, 4e1db6a1 : le second parent de 4e1db6a1 porte un « ~ » que le libellé n'a pas ; ignoré.
- 995aa293 (92LL7141) : le rôle d'agent des centaures est écrit hérité du parent qualifié ; doute sur l'opportunité de l'écrire.
