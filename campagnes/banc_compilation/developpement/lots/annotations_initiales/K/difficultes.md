# Difficultés de l'annotateur K (guide 2.1)

Format : id de l'unité (notation, langue) — point où le guide n'a pas permis de trancher — ce qui a été fait.

## Motif `cle_nom` et notations
- Aucune clé de nom réelle n'a été refusée par le motif `cle_nom` : toutes les clés écrites (espaces, chiffres romains, tirets) passent. Les notations à virgule (83(OVID, Metamorphoses V:200-249), 83(OVID, Metamorphoses II:676-707)) passent dans `unite.notation` (aucun motif).

## Déclencheurs et constructions
- 71E5284 (en), 71P133 (fr), 73DD652 (en), 73C4121 (en) — un « ; » ou un « and » entre deux propositions ou deux verbes à sujet commun : le guide ne nomme pas de fonction pour une coordination d'événements ; relevé en D1 de fonction `autre` avec description.
- 71E5284 (en) — « decrees that … » : discours rapporté (5.6) ou action figurée ? J'ai suivi le 5.6 : le contenu est un référent concept, sans D4 (« servants of the Israelites ») ni D1 (« cut wood and carry water ») ; confiance basse.
- 11Q21 (fr) — « une personne en prière » : « en » + nom est un D5 de la liste ; mais « en prière » est un état ; Φ écrit un événement « prière » dont la personne est agent, non un type `prière` sur la personne (3.9 non réglé pour un état). « une » non relevé comme numéral.
- 45B621 (fr) — « soldats en compagnie joyeuse » : D5 `autre_entite` (relation `lex:en`), alors que l'anglais « in » suggère un cadre ; le guide ne dit pas si un « en » locatif est un D5.
- 48CC75611 (fr), 48CC7332 (en) — « en plein air », « out of doors » (CC) : cadre de lieu sans verbe, non D5 ; écriture en relation `en`/`out_of` vers `plein_air`/`door`, forme non fixée par le guide.
- 71P133 (fr) — « sept fois plus que de coutume » : D12 par la liste mais c'est un degré, non un nombre de figures ; précision `epithete_d_un_ensemble` par défaut, pas de `nombre`, propriété composée sur l'événement.
- 71P133 (fr), 73DD652 (en) — « les trois Hébreux », « the three crosses » : aucune source n'exclut cardinalité ou ensemble connu : deux lectures chacune (ambiguïté intrinsèque).
- 12L13(THOR) (fr) — « dieu de la guerre et du tonnerre » : énumération (union, mots-clés séparés) ou conjonction des deux domaines (`autre`) : deux lectures, aucune source n'exclut.
- 47F (fr) — « avant et après la production » : prépositions de temps coordonnées, aucun référent ; j'ai écrit un référent concept dont le type est l'union de deux termes composés (« avant_la_production », « après_la_production »).
- 49E3951 (fr) — « Magnum opus: les quatre étapes… » : fonction du « : » non fixée (`contexte_restrictif` choisi) ; le Magnum opus est un référent sans relation.
- 41AA196 (fr) — « architecture civique : intérieur » (qualification AA) : `categorie` ou `contexte_restrictif` ; Φ identique ; `categorie` choisi.
- 23H321 (en) — « other concepts » : D11 par le mot, mais les sœurs ne sont pas des cas exclus ; `sauf` renvoie à la première série, absente de la feuille. « December - March » : tiret de période, non déclencheur ; type composé.
- 71Y2(Eccles. 3:3) (en), 71W64(Job 41) (en) — citation entre guillemets : ni D6 (pas de livre + numéros dans le libellé) ni titre ; je l'écris en `source_texte` (L2). Le « and » interne à la citation n'est pas relevé. Lacune du guide.
- 51D3 (en) — « Symmetry; 'Simmetria' (Ripa) » : énumération par le départage (deux mots-clés) ; « 'Simmetria' » écrit comme type, non comme nom (guillemets), car c'est un nom commun italien.
- 11H(NICHOLAS OF TOLENTINO) (fr) — « ermite de St Augustin » : D4 à la lettre (« de » + figure) alors que le sens est une appartenance à un ordre.
- 93A111 (en) — « banquets, feasts of the gods » : nom d'action ou nom d'événement ? Traité comme nom d'action (agent, pas de D4). « possibly » traité comme marqueur de facultatif par analogie.
- 71M53 (en) — « usually » au milieu d'une proposition : toute la proposition « a loaf of bread and a jar of water are usually at Elijah's head » mise en facultatif.
- 71F311 (fr) — « annonce … de la naissance de Samson » : traité comme discours rapporté (contenu concept, Samson non référent) ; l'autre écriture (événement naissance, Samson patient) est possible.
- 92L72168 (fr) — « lors du combat » : relation entre événements (`lors_de`), forme non fixée ; « avec les centaures » : `co_agent`, lecture plus forte.
- 31A26252 (fr) — la figure qui se tient debout n'est pas dite : référent hérité (marqué non distinctif) alors que le parent ne la nomme pas non plus.
- 31A140 (fr) — « représentation allégorique de … » : D7 ; « allégorique » est une propriété du genre, sans expression dans le langage (L3 de toute façon).
- 98B(TARQUIN THE ELDER)4, 98C(SOPHONISBE)1, 12H13(VISHNU)6, 11HH(BRIDGET)6 — le générique de gabarit est `difference` à la lettre du § 6 quand une sœur ne l'a pas ; le guide (4.9) le tenait pour gabarit.
- 11H(...) en général — le « saint » du parent n'est pas dans le libellé : mis dans `contexte_ancetres`, non dans Φ.
- 98B(TARQUIN THE ELDER)4 (fr), 11H(MARTIAL)51 (fr) — rôle du complément de « relations / guérisons de X » : agent, par analogie ; le guide ne le fixe pas.
- 11H(ANDREW CORSINI) (fr) — « frère carmélite et évêque » : une conjonction de types avec l'adjectif « carmélite » en propriété du référent, rattachement non fixé.
- 11H(BERNARDINO)33 (fr) — D1 entre un participe et un nom (« renonçant aux biens terrestres, vie ascétique ») : traité comme énumération de deux aspects.
