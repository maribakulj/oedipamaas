# Fiche de relecture : P-2 « Jupiter (Zeus) », version v1

> **Fiche préparée par script (étape 1 du § 6 de la procédure). Elle est vide de tout jugement.** Les champs B, C, D (tableau des individus), E, F, G, H et I sont à remplir par le relecteur ; une case vide veut dire « non fait ». Aucune sortie du moteur sur des textes, aucun texte du corpus ni du banc n'y figure (aveugle, § 7.3). Ce qui est pré-rempli vient d'Iconclass (notations, libellés, listes de noms compilées) et de comptes agrégés ; **rien de cela n'est une attestation** : ni la présence d'une clé ou d'une notation, ni un effectif, ne ferme un ensemble d'individus (§ 2).

## A. Identification

| champ | valeur |
|---|---|
| famille | P-2 « Jupiter (Zeus) » (personne mythologique ; un référent probable, plusieurs clés selon la tradition (latine, grecque), homonyme astronomique) ; choix de l'orchestrateur, 19/12, en remplacement des Mages (aucune notation à nom entre parenthèses : une clôture n'y aurait aucun effet sur le codage ; fiche écartée gardée sous ecartees/) |
| version de la fiche | v1 (fichier `fiche_P-2_v1.md` ; une correction après signature est une nouvelle version, jamais une modification sur place) |
| code du relecteur | … |
| date de début / date de fin | … / … |
| version de la procédure | `PROCEDURE_RELECTURE.md` (campagne B, 17/12/2026), SHA-256 `449c3f07ee3a09cb62024a3f71e7eecf8f2146d3f3302fbb63ac776e69ecc30c` |
| avenant du 19/12 appliqué à cette fiche | le périmètre d'une clôture est un objet explicite : le champ B porte une portée structurée `portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)` ; chaque décision de clôture du champ G cite l'identifiant de sa portée. Cet avenant n'est pas encore reporté dans le document de procédure. |
| base Iconclass compilée | `base_main_1912` : `requetes_index.pl` SHA-256 `66f378d5059445a44b05d7fca9b1f3eb2c2524f6b0a516ebca48beb3924051ef` ; `iconclass.pl` SHA-256 `a644bc56ca15c0af3fed3a3bf8decc139c20ce8aba750947818fe69451debc1c` |
| générateur | `construire_fiches.py` SHA-256 `6835ab784470daeb428f1cf1cba06dc2bef37257b58cc1d2841555bff26c7da3` ; préparée le 2026-12-19 |

### A.1 Clés (L, Cle) couvertes et effectifs agrégés

Une « clé » est ce que le moteur calcule d'un nom (`normaliser_nom`), non un individu. Les clés ci-dessous sont celles de la famille **relevées** dans les atomes `nom` de la base compilée ou dans la liste des clés lues dans le corpus réel (4 000 textes ; 2 000 par langue) ; aucune n'est inventée. Colonnes : `notations` = notations dont une condition porte la clé ; `S`, `N` = notations où la clé est **requise** par la condition suffisante, nécessaire ; `individu` = notations de type individu ; `textes`, `institutions` = effectifs agrégés du corpus (nombre de textes sur 2 000 où le moteur lit la clé, nombre d'institutions). **Information de priorité seulement : elle ne sert pas à juger.**

| langue | clé | présente dans | notations | S | N | individu | textes | institutions | types des notations |
|---|---|---|---|---|---|---|---|---|---|
| fr | `JUPITER` | base+corpus | 115 | 113 | 110 | 0 | 3 | 3 | classe 23, recit 3, scene 89 |
| fr | `ZEUS` | base+corpus | 53 | 53 | 51 | 0 | 1 | 1 | classe 21, recit 3, scene 29 |
| en | `JUPITER` | base+corpus | 124 | 121 | 117 | 0 | 8 | 2 | classe 25, recit 3, scene 96 |
| en | `JOVE` | corpus | 0 | 0 | 0 | 0 | 1 | 1 | — |
| en | `ZEUS` | base+corpus | 53 | 53 | 51 | 0 | 6 | 2 | classe 21, recit 3, scene 29 |

Clés cherchées et **absentes** de la base et du corpus lu (aucune n'est créée) : fr:`JUPPITER`, fr:`IUPITER`, fr:`JOVE`, fr:`JOVIS`, fr:`ZEUS OLYMPIEN`, fr:`JUPITER AMMON`, fr:`JUPITER CAPITOLIN`, fr:`OLYMPIAN ZEUS`, en:`JUPPITER`, en:`IUPITER`, en:`JOVIS`, en:`ZEUS OLYMPIEN`, en:`JUPITER AMMON`, en:`JUPITER CAPITOLIN`, en:`OLYMPIAN ZEUS`.

### A.2 Durée par phase (min)

À consigner à la minute, séance par séance (séances de 90 minutes au plus). Chaque séance est aussi ajoutée au journal (`journal.py`). Ces durées remplacent les hypothèses du § 8 ; elles ne servent pas à juger le relecteur.

| phase | séance 1 | séance 2 | séance 3 | séance 4 | total (min) | remarque |
|---|---|---|---|---|---|---|
| prise en main (lecture de la consigne et de la fiche) |  |  |  |  |  |  |
| ouverture de la famille (notations ancres, candidats Iconclass) |  |  |  |  |  |  |
| sources : recherche et lecture (C) |  |  |  |  |  |  |
| individus (D) |  |  |  |  |  |  |
| alias et distinctions (E) |  |  |  |  |  |  |
| critères (F) |  |  |  |  |  |  |
| décision de clôture (G) |  |  |  |  |  |  |
| relecture de la fiche et signature (H, I) |  |  |  |  |  |  |
| autre (à préciser) |  |  |  |  |  |  |
| **total** |  |  |  |  |  |  |

## B. Périmètre (E1) : portée de la clôture

Une clôture est toujours **relative à une portée**. La portée est un objet de la fiche, pas un détail : `portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)`. Elle **n'est pas** le `perimetre(iconographie_fr)` que déclare un K nommé. Une attestation relative à un corpus ne devient jamais, implicitement, une exhaustivité globale.

Une famille peut avoir plusieurs portées (par exemple une par source ou par corpus). Donner un identifiant à chacune.

Gabarit (à remplir ; une ligne par portée) :

```
portee(<id>, '<corpus>', '<édition>', '<AAAA-MM-JJ>', [<types d'individus>], [<langues>]).
```

Exemple, **sans valeur** (il montre la forme ; il n'atteste rien, ne concerne pas cette famille et ne doit pas être recopié) :

```
portee(p_vulgate_nt, 'Nova Vulgata', 'editio typica altera', '2026-12-19', [personne], [la, fr, en]).   % exemple, sans valeur
```

| id de portée | corpus | édition | date | types d'individus | langues | raisons du choix | hors périmètre, et pourquoi |
|---|---|---|---|---|---|---|---|
|  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |

Ligne `portee(…)` correspondante (une par portée ci-dessus) :

```
…
```

## C. Sources consultées (E2, E3)

Une ligne par source. Les extraits ne sont conservés que si la licence le permet ; sinon : la référence, l'URL, le passage cité en une ligne et l'empreinte de ce qui a été lu. Un identifiant externe est relevé **dans la base consultée**, avec URL et date : jamais de mémoire.

| id source | référence complète | URL ou cote | licence | date de consultation | état (ouverte et lue / index seulement / non ouverte) | requête ou parcours | nb de résultats | individus nouveaux | extrait (droit de conservation ?) | empreinte de ce qui a été lu |
|---|---|---|---|---|---|---|---|---|---|---|
|  |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |  |  |  |

## D. Individus

### D.1 Candidats tirés d'Iconclass (information de départ, pas une liste d'individus)

Notations de la base compilée dont une condition (suffisante S ou nécessaire N) porte l'une des clés retenues en A.1, avec leurs libellés fr et en lus dans `iconclass.pl`. Une notation candidate n'est **pas** un individu de la famille : c'est ce qu'Iconclass associe à la clé. La liste des individus se construit d'après les sources du tableau C, non d'après cette liste. **Clés hors famille** : les listes de noms compilées contiennent parfois la clé d'un autre individu ou d'un autre objet (« clés parasites », DIAGNOSTIC.md § 3) ; elles sont signalées **sans être corrigées**. Les indicateurs ⚠ sont mécaniques (règle V6 du diagnostic : suppression d'un complément de nom de relation ou de noms de membres de groupe ; contexte « complément » ; clé égale au nom d'une autre notation d'individu) ; ils n'établissent rien. Une clé hors famille sans ⚠ est simplement affichée « (hors famille) ».

**D.1.a Notations à nom entre parenthèses, groupées par notation de base (4 base(s))**

| notation de base | son nom est une clé de la famille | notations sous la base portant une clé | types | libellé fr | libellé en | clés de la famille (fr) | requise (fr) | listes de noms (fr) | clés de la famille (en) | requise (en) | listes de noms (en) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `12F51(FLAMEN DIALIS)` | non | 1 | scene 1 | 'flamen Dialis', prêtre de Jupiter (religion de la Rome antique) | 'flamen Dialis', priest of Jupiter (Roman religion) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `96C(ROMULUS)` | non | 1 | scene 1 | (histoire de) Romulus (et Remus) | (story of) Romulus and Remus | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `98B(ANCUS MARTIUS)` | non | 1 | scene 1 | (histoire du) roi Ancus Martius | (story of) King Ancus Martius (Marcius) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `98B(OTHRYADES)` | non | 1 | scene 1 | (histoire d') Othriadès, le Spartiate | (story of) Othryades, the Spartan | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |

**D.1.b Autres notations (sans nom entre parenthèses : classes, scènes…), une ligne par notation (122 notation(s))**

| notation | type | libellé fr | libellé en | clés de la famille (fr) | requise (fr) | listes de noms (fr) | clés de la famille (en) | requise (en) | listes de noms (en) |
|---|---|---|---|---|---|---|---|---|---|
| `11C22` | scene | Dieu le Père en jeune homme ou en adulte semblable à Jupiter | God the Father as young or adult man resembling Jupiter | JUPITER | S | [JUPITER] | JUPITER | S | [JUPITER] |
| `24C12` | classe | Jupiter (planète) | Jupiter (planet) | — | — | — | JUPITER | N,S | [JUPITER] |
| `24C212` | classe | Jupiter et ses 'enfants' ('Planetenkinder') | Jupiter and his children ('Planetenkinder') | — | — | — | JUPITER | aucune | [JUPITER] |
| `24C222` | classe | Jupiter et ses 'enfants' ('Planetenkinder') ~ Poissons et Sagittaire | Jupiter and his children ('Planetenkinder') ~ Pisces and Sagittarius | — | — | — | JUPITER | aucune | [JUPITER] |
| `24C36` | scene | Jupiter comme représentation d’étain | Jupiter representing tin | — | — | — | JUPITER | N,S | [JUPITER] |
| `25M4` | classe | statue de Zeus par Phidias (une des Sept Merveilles du Monde) | statue of Zeus by Phidias (Wonder of the World) | ZEUS | N,S | [ZEUS] | ZEUS | N,S | [ZEUS] |
| `73F223151` | scene | Paul et Barnabé guérissent un infirme; les gens de Lystre les prennent pour Mercure et Jupiter | Paul and Barnabas heal a cripple; the people of Lystra think they are Mercury and Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `73F223152` | scene | on amène des boeufs et des guirlandes au temple de Jupiter pour y offrir un sacrifice ~ Paul et Barnabé à Lystre | preparation of the sacrificial celebration with oxen and garlands in front of the temple of Jupiter ~ Paul and Barnabas at Lystra | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91B111411` | scene | Rhéa donne à Saturne une pierre à avaler à la place de Jupiter, son nouveau-né | Saturn devouring the stone, given to him by Rhea, instead of the new-born Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91B11161` | scene | la castration de Saturne : Jupiter mutile Saturne | Saturn castrated by Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91C1` | scene | guerre des Titans contre Jupiter et ses alliés : la titanomachie | war of the Titans against Jupiter and allies: titanomachy | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91C311` | scene | guerre de Typhon contre Jupiter : il coupe les tendons des pieds et des mains de Jupiter et les cache | fight of Typhon with Jupiter: he cuts out the sinews of Jupiter's hands and feet and hides them | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91D1` | scene | Jupiter, Neptune et Pluton jetant les dés pour la domination du ciel, de la mer et de l'enfer | Jupiter, Neptune and Pluto throwing dice for the lordship of the sky, the sea, and the underworld | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91D11` | scene | prise de possession des cieux par Jupiter (et Junon) | Jupiter (and Juno) take possession of Heaven | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91E121` | scene | Jupiter animant l'homme fabriqué par Cura | Jupiter animating Cura's man | — | — | — | JUPITER | N,S | [JUPITER] |
| `91E122` | scene | Cura en discussion avec Jupiter et Tellus | Cura arguing with Jupiter and Tellus | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91E123` | scene | Saturne réglant le différend entre Cura et Jupiter | Saturn settling the argument of Cura and Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91E453` | scene | Prométhée, ayant à décider quelle part des victimes l'homme aurait à offrir aux dieux, trompe Jupiter avec une peau de boeuf remplie d'os et de graisse | Prometheus, having to arbitrate in the question, which part of the victim should be offered to the gods, cheats Jupiter with an oxhide filled with bones and fat | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `91E7` | scene | le déluge de Deucalion; Jupiter envoie un déluge pour détruire la race humaine; Deucalion et Pyrrha flottent sur l'eau | Deucalion's flood; Jupiter sends a great flood to destroy mankind; Deucalion and Pyrrha afloat | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92A` | classe | les dieux olympiens conjointement : Jupiter, Junon, Neptune, Cérès, Apollon, Diane, Mars, Venus, Mercure, Minerve, Vulcain, Vesta (ou Bacchus) | the Olympian gods together: Jupiter, Juno, Neptune, Ceres, Apollo, Diana, Mars, Venus, Mercury, Minerva, Vulcan, Vesta (or Bacchus) | JUPITER | aucune | [JUPITER] | — | — | — |
| `92B1` | recit | (histoire de) Jupiter (Zeus) | (story of) Jupiter (Zeus) | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B11` | classe | première période de la vie, petite enfance de Jupiter | early life, prime youth of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B111` | scene | naissance de Jupiter : il est dissimulé par Rhéa | birth of Jupiter: he is hidden away by Rhea | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B112` | scene | enfance, éducation de Jupiter | infancy, upbringing of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1121` | scene | la nymphe Amalthée, généralement sous la forme d'une chèvre, allaite Jupiter, nouveau-né | Amalthea, the nymph, usually in the shape of a goat, suckles the new-born Jupiter | JUPITER, ZEUS | S | [JUPITER ; ZEUS] | JUPITER, ZEUS | S | [JUPITER ; ZEUS] |
| `92B11211` | scene | le petit Jupiter est gardé par les Curètes | the infant Jupiter is guarded by the Curetes | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1122` | scene | les nymphes remplissent la corne de la chèvre Amalthée de fleurs et de fruits, celle-ci devient ainsi la Corne d'Abondance | the nymphs fill the horn of the goat Amalthea with flowers and fruits; it thus becomes the Cornucopia | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B11221` | classe | 'Cornucopia', la Corne d'Abondance | 'Cornucopia', Horn of Plenty | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B12` | scene | les amours de Jupiter | love-affairs of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B121` | scene | les amours de Jupiter ~ femmes (I) : première série | love-affairs of Jupiter ~ females (I): first series | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1211` | classe | Jupiter changé en aigle ou en flamme courtise ou enlève Égine, la fille d'Asopus | Jupiter, in the form of an eagle or a flame, woos or abducts Aegina, daughter of Asopus | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1212` | classe | Jupiter, sous la forme d'Amphitryon, et Alcmène, mère d'Hercule | Jupiter, in the guise of Amphitryon, and Alcmene, mother of Hercules | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1213` | scene | Jupiter, sous la forme d'un satyre, s'approchant d'Antiope; il se peut que l'aigle soit présent | Jupiter, disguised as a satyr, approaches the sleeping Antiope; the eagle may be standing nearby | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1214` | classe | Jupiter, changé en aigle, lutte avec Astérie (avant sa métamorphose) | Jupiter, in the form of an eagle, wrestles with Asteria (as yet not metamorphosed) | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1215` | classe | Jupiter, sous la forme de Diane, et Callisto | Jupiter, in the guise of Diana, and Callisto | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1216` | classe | Jupiter amoureux de Cérès | Jupiter in love with Ceres | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1217` | scene | Jupiter séduit sous la forme d'une pluie d'or Danaé, qui est généralement couchée sur un lit | Jupiter wooing Danae; she is usually lying in bed receiving a shower of gold | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1218` | scene | Jupiter, généralement sous la forme d'un taureau blanc, enlève Europe et la transporte sur les eaux | Jupiter, usually in the shape of a white bull, abducts Europa and carries her across the water | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | S | [JUPITER ; ZEUS] |
| `92B12181` | scene | Europe et ses compagnes jouent avec le taureau, et/ou le décorent de fleurs | Europa and her maidens play with the bull, and/or adorn it with flowers | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B12182` | classe | Jupiter et Europe en amoureux | Jupiter and Europa as lovers | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1219` | scene | Jupiter, enveloppé d'un nuage, courtise Io, la fille d'Inachus; il se peut que Junon épie les amoureux | Jupiter, shrouded in a cloud, woos Io, daughter of Inachus; Juno may be watching the lovers | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B122` | scene | les amours de Jupiter ~ femmes (II) : seconde série | love-affairs of Jupiter ~ females (II): second series | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1221` | classe | Jupiter et Junon en amoureux | Jupiter and Juno as lovers | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B12211` | classe | Jupiter, sous la forme d'un coucou, sur les genoux de Junon | Jupiter, in the form of a cuckoo, in Juno's lap | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1222` | classe | Jupiter, sous la forme d'un cygne, et Léda | Jupiter, in the shape of a swan, and Leda | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1223` | classe | Jupiter rend nuitamment visite sur le mont Cyllène à Maïa, une des Pléiades | Jupiter visits Maia, one of the Pleiades, in the dead of night on Mount Cyllene | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1224` | classe | Jupiter, déguisé en berger, et Mnémosyne, une des Titanides et mère des Muses | Jupiter, in the guise of a shepherd, and Mnemosyne, Titaness and mother of the Muses | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1225` | classe | Jupiter, sous la forme d'un serpent, et Proserpine | Jupiter, in the form of a snake, and Proserpina | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1226` | scene | Jupiter courtisant Sémélé | Jupiter wooing Semele | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B12261` | scene | Jupiter apparaît dans toute sa gloire à Sémélé, qui meurt foudroyée | Jupiter kills Semele by coming to her with his lightning and thunderbolts | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B12262` | scene | Jupiter sauve le petit Bacchus | Jupiter rescues the baby Bacchus | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B13` | recit | (histoire de) Jupiter (Zeus) - exploits majeurs | (story of) Jupiter (Zeus) - most important deeds | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B14` | classe | activités et relations agressives, hostiles de Jupiter | aggressive, unfriendly activities and relationships of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B141` | scene | Jupiter en visite chez Lycaon, fils de Pélasgus; quand Lycaon lui sert de la chair humaine à manger, Jupiter le foudroie (ainsi que ses fils) | Jupiter's visit to Lycaon, son of Pelasgus; when offered human flesh to eat, Jupiter strikes Lycaon (and his sons) with his lightning | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER] ; [JUPITER ; ZEUS] |
| `92B142` | scene | Jupiter arrache la langue à Lara; généralement en présence de Mercure | Jupiter deprives Lara of her tongue; usually Mercury present | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B143` | scene | Jupiter prend Até par les cheveux et la précipite du haut de l'Olympe, éventuellement par ce qu'elle retardait la naissance d'Hercule | Jupiter seizes Ate by her hair and hurls her down from Olympus, possibly because of the delayed birth of Hercules | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B144` | scene | Jupiter avale Mêtis, une des Océanides et mère de Minerve | Jupiter swallows Metis, the Oceanid and mother of Minerva | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B15` | scene | activités et relations non-agressives, amicales ou neutres de Jupiter | non-aggressive, friendly or neutral activities and relationships of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B151` | scene | Jupiter pèse les destinées humaines dans la balance | Jupiter weighing fates in the scales | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B16` | scene | souffrance, mésaventures de Jupiter | suffering, misfortune of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B161` | scene | Junon, Minerve et Neptune, ainsi qu'éventuellement les autres Olympiens sauf Vesta, essaient de maîtriser Jupiter et le ligotent | Juno, Minerva and Neptune, possibly also the other Olympians except Vesta, try to overpower Jupiter and bind him | JUPITER, ZEUS | S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1611` | scene | Jupiter est libéré par Briarée, un des Hécatonchires, appelé au secours de Jupiter par Thétis | Jupiter is saved by Briareus, one of the Centimani, summoned by Thetis to Jupiter's aid | JUPITER, ZEUS | N,S | [JUPITER] ; [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER] ; [JUPITER ; ZEUS] |
| `92B168` | scene | souffrance, mésaventures de Jupiter - apothéose, déification (+ variante) | suffering, misfortune of Jupiter - death | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B169` | scene | souffrance, mésaventures de Jupiter - apothéose, déification | suffering, misfortune of Jupiter - apotheosis, deification | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B17` | classe | aspects spécifiques, aspects allégoriques de Jupiter; Jupiter en tant que protecteur | specific aspects, allegorical aspects of Jupiter; Jupiter as patron | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B171` | classe | Jupiter, roi du Ciel | Jupiter as king of Heaven | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1711` | classe | Jupiter et Junon en roi et reine du Ciel | Jupiter and Juno as king and queen of Heaven | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B1712` | classe | les portes du Ciel, les portes de Jupiter, c.-à-d. Fata Homerica; avec éventuellement les Heures comme gardiennes | the gates of Heaven, the gates of Jupiter, i.e. Fata Homerica; possibly with the Hours as guardians | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B179` | scene | culte de Jupiter | veneration of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B18` | classe | attributs de Jupiter | attributes of Jupiter | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B181` | scene | l'aigle de Jupiter est abreuvé par Ganymède, Hébé ou d'autres | the eagle of Jupiter is given a drink by Ganymede, Hebe or others | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B19` | recit | (histoire de) Jupiter (Zeus) - progéniture, compagnon(s), suite etc. | (story of) Jupiter (Zeus) - offspring, companion(s), train etc. | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] | JUPITER, ZEUS | N,S | [JUPITER ; ZEUS] |
| `92B21211` | scene | Vulcain est précipité de l'Olympe par Jupiter | Vulcan is cast out of Olympus by Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B2521` | scene | Vulcain forge la foudre de Jupiter | Vulcan forging Jupiter's thunderbolt | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B29111` | scene | les Cyclopes forgeant la foudre de Jupiter | the Cyclopes forging Jupiter's thunderbolt | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B29121` | scene | les Cyclopes remettant la foudre à Jupiter | the Cyclopes handing over the thunderbolt to Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B343` | scene | Apollon tue les Cyclopes pour les punir d'avoir fabriqué la foudre avec laquelle Jupiter foudroya Esculape | Apollo kills the Cyclopes, because they had made the thunderbolt with which Jupiter slayed Aesculapius | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B347` | scene | Apollon en conflit avec Hercule pour le trépied sacré de Delphes; Jupiter intervient avec ses foudres | Apollo in conflict with Hercules for the sacred tripod of Delphi; Jupiter intervenes with his thunderbolts | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B39111` | scene | Phaéton est nargué par Épaphus, fils de Io et de Jupiter, pour ne pas avoir de père | Phaethon is taunted with not having a father, by Epaphus, son of Io and Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B39117` | scene | la chute de Phaéton; il est foudroyé par Jupiter | fall of Phaethon; he is struck by a thunderbolt of Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92B523` | scene | Mercure courtise la nymphe Lara alors qu'il la conduit aux Enfers après que Jupiter l'eut privée de sa langue | Mercury woos the nymph Lara when conveying her to the underworld, after Jupiter had deprived her of her tongue | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92C161` | scene | Jupiter punit Junon : elle est suspendue au ciel avec une enclume aux chevilles | Jupiter punishing Juno: she is hung up from the sky with an anvil at her ankles | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92C211` | scene | naissance de Minerve; elle sort toute armée du crâne de Jupiter | birth of Minerva; she emerges fully armed from Jupiter's head | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92C243` | scene | dispute de Minerve avec Neptune pour la souveraineté sur Athènes : Minerve fait pousser l'olivier, Neptune crée le cheval; Jupiter et d'autres Olympiens sont témoins de la scène | Minerva in contest with Neptune for Athens: Minerva creates the olive-tree, Neptune the horse; Jupiter and other Olympians look on | — | — | — | JUPITER | N,S | [JUPITER] |
| `92C354` | scene | Diane implorant Jupiter de lui accorder une virginité éternelle | Diana asks Jupiter to give her eternal virginity | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92D192173` | scene | l'aigle de Jupiter cherche de l'eau du Styx avec la jarre de Psyché | the eagle of Jupiter fetches water from the Styx with Psyche's jar | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92E2169` | scene | apothéose des Pléiades : Jupiter les place parmi les étoiles | apotheosis of the Pleiades: they are set among the stars by Jupiter | — | — | — | JUPITER | N,S | [JUPITER] |
| `92F268` | scene | mort d'Esculape : Jupiter le foudroie | death of Aesculapius: Jupiter strikes him with a thunderbolt | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92L111` | scene | naissance de Bacchus : il sort de la cuisse de Jupiter, dans laquelle il avait été cousu (éventuellement par Mercure) | birth of Bacchus: he is born from Jupiter's thigh, where he had been sewn in (possibly by Mercury) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92L17131` | scene | Minerve ramasse le coeur de Zagreus et l'apporte à Jupiter, qui soit le donne à Sémélé, soit l'avale | Minerva rescues the heart of Zagreus and brings it to Jupiter, who either gives it to Semele or swallows it himself | JUPITER | N,S | [JUPITER] | JUPITER | S | [JUPITER] |
| `92M1211` | scene | Iasion foudroyé par Jupiter | Iasion killed by Jupiter's lightning | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92M137` | classe | Cérès devant Jupiter | Ceres before Jupiter | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `92M138` | scene | Jupiter règle le différend entre Cérès et Pluton | Jupiter settles the problem between Ceres and Pluto | — | — | — | JUPITER | N,S | [JUPITER] |
| `94B151` | scene | mort de Capanée : alors qu'il escalade la muraille de Thèbes il est foudroyé par Jupiter | death of Capaneus: while climbing the wall of Thebes he is struck down by Jupiter's thunderbolt | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94C111` | scene | les trois déesses, Vénus, Junon et Minerve, se disputent la pomme; Jupiter les envoie à Pâris | the three goddesses Venus, Juno and Minerva quarrel about the golden apple; Jupiter sends them to Paris | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94D12` | scene | sacrifices à Jupiter et à Apollon : un serpent engloutit un nid de huit oisillons et leur mère; le devin Calchas explique le présage | sacrifice to Jupiter and Apollo: a snake swallows a nest of eight young birds and their mother; the augur Calchas explains the portent | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94F122` | scene | Thétis demande à Jupiter de soutenir son fils, Achille | Thetis asks Jupiter to support her son (Achilles) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94F743` | scene | Jupiter est entraîné par Junon portant la ceinture de Vénus | Jupiter is lured away by Juno wearing Venus' girdle | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94F744` | scene | pendant l'absence de Jupiter Neptune tourne la bataille à l'avantage des Grecs | during Jupiter's absence Neptune turns the battle in favour of the Greeks | — | — | — | JUPITER | N,S | [JUPITER] |
| `94F745` | classe | Jupiter se réveille et rétablit l'ordre | Jupiter awakes and restores order | JUPITER | aucune | [JUPITER] | JUPITER | aucune | [JUPITER] |
| `94H232` | scene | Priam, Hécube et leurs filles se réfugient près de l'autel de Jupiter dans la cour du palais | Priam, Hecuba and their daughters take refuge at the altar of Jupiter in the courtyard of the palace | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94I1831` | scene | le vaisseau d'Ulysse est détruit par la foudre de Jupiter; seul Ulysse arrive à se sauver et porté sur le mât il est ramené sain et sauf à Charybde | Ulysses' ship is destroyed by Jupiter's lightning; only Ulysses gets off, and is safely carried back to Charybdis on the mast | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94K311` | scene | le naufrage d'Ajax, fils d'Oïlée; alors qu'il tâche de se hisser sur le rivage Minerve fend avec la foudre de Jupiter le rocher auquel il s'agrippe | Ajax the Lesser shipwrecked; while he is scrambling ashore Minerva splits the rocks with Jupiter's thunderbolt | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94L41181` | scene | après avoir tué Cycnus Hercule blesse Mars; Jupiter sépare les combattants avec sa foudre | after slaying Cycnus, Hercules wounds Mars; Jupiter parts the combatants with a thunderbolt | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94L422` | scene | Hercule, faisant chemin avec le troupeau de Géryon, doit combattre les Liguriens; il est assisté par Jupiter, qui dispense une pluie de pierres | Hercules, driving Geryon's cattle, has to fight the Ligurians; Jupiter assists Hercules by sending a shower of stones | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94M33` | scene | la dispute de Thésée avec le roi Minos : Minos prouve qu'il est le fils de Jupiter quand à sa prière la foudre se manifeste; Thésée prouve qu'il est le fils de Neptune en descendant au fond de la mer et en ramenant l'anneau que Minos y avait jeté | Theseus' dispute with King Minos: Minos proves himself a son of Jupiter, his prayer is answered by thunder; Theseus proves himself a son of Neptune, he jumps into the sea and brings back the ring Minos threw into it | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94P121` | scene | Acrisius enferme Danaé et Persée, le fils de celle-ci et de Jupiter, dans un coffre de bois, qu'il jette à la mer | Acrisius puts Danae and Perseus, her child by Jupiter, in a chest and casts it into the sea | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94Q111` | scene | Hyriée offrant l'hospitalité à Jupiter, Mercure et Neptune | Hyrieus entertaining Jupiter, Mercury and Neptune | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `94R681` | scene | Castor ayant été tué Pollux implore Jupiter de ne pas le laisser en vie, mais celui-ci lui permet de partager son immortalité avec Castor; les frères passent ainsi leurs jours alternativement sur l'Olympe et aux Enfers | after Castor's death Pollux prays to Jupiter to let him die too, but Jupiter permits him to share his immortality with Castor; hence they spend their days alternatively on Olympus and in Hades | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `96B16` | scene | Énée et ses compagnons offrent des sacrifices à Jupiter et célèbrent des jeux sur la plage d'Actium | sacrifices are made to Jupiter and games are held on the shore of Actium by Aeneas and his crew | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `96B324` | scene | Iarbas se plaint à Jupiter, qui envoie Mercure à Énée | Iarbas complains to Jupiter, who sends Mercury to Aeneas | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `96B8341` | scene | Jupiter pèse dans la balance les destinées de Turnus et d'Énée | Jupiter weighs in a pair of scales the destinies of Turnus and Aeneas | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `96B8342` | scene | Jupiter envoie une des Furies, qui sous la forme d'un oiseau sinistre frappe de son aile le visage et le bouclier de Turnus | Jupiter sends one of the Furies in the form of a dark bird which flies into Turnus' face and beats against his shield | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97C2` | scene | Cérastes changés en boeufs : en châtiment des sacrifices humains qu'ils offraient à Jupiter, les Cérastes (peuple de Chypre au front surmonté de deux cornes) sont changés en boeufs par Vénus (Ovide, Métamorphoses X 222) | Cerastae changed into bullocks: because they sacrifice human beings to Jupiter, the Cerastae (horned people of Cyprus) are changed into bullocks by Venus (Ovid, Metamorphoses X 222) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97C4` | scene | Lycaon changé en loup : en punition pour lui avoir offert à table de la chair humaine à manger Jupiter change Lycaon en loup; la maison de Lycaon est frappée de la foudre (Ovide, Métamorphoses I 237) | Lycaon changed into a wolf: Jupiter changes Lycaon into a wolf as punishment for offering the god, who is sitting at table, human flesh to eat; Lycaon's house is struck with lightning (Ovid, Metamorphoses I 237) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97C41` | scene | Lycaon pour avoir voulu tuer Jupiter au lit est transformé en loup | Lycaon is changed into a wolf when attempting to kill Jupiter, who is lying in bed | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97D24` | scene | les Molosses changés en oiseaux : les enfants du roi des Molosses étant cernés dans leur maison, que des brigands avaient incendiée, sont sauvés par Jupiter, qui les change en oiseaux (Ovide, Métamorphoses XIII 717) | Molussus and family changed into birds: Jupiter changes Molossus and his family into birds to save them from their house, which is set on fire by robbers (Ovid, Metamorphoses XIII 717) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97D27` | scene | Périphas et Phéné changés en aigle et aigle de mer : à la demande d'Apollon, Jupiter, irrité par Périphas et Phéné, consent à ne pas les anéantir mais à les changer en un aigle et un aigle de mer (Ovide, Métamorphoses VII 400) | Periphas and Phene changed into eagle and fish-hawk: Jupiter, at Apollo's request, changes Periphas and Phene into an eagle and a fish-hawk instead of slaying them for having aroused his enmity (Ovid, Metamorphoses VII 400) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97G1` | scene | Arcas changé en constellation : comme Arcas est sur le point d'abattre l'ourse, c.-à-d. sa mère Callisto métamorphosée, Jupiter le change en constellation (Ovide, Métamorphoses II 506) | Arcas changed into a constellation: when Arcas is about to shoot the bear into which his mother, Callisto, has been changed, Jupiter turns him into a constellation (Ovid, Metamorphoses II 506) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97L2` | scene | les fils de Callirrhoé prennent de l'âge anormalement : les fils de Callirrhoé passent d'un coup de l'enfance à l'âge adulte, une faveur de Jupiter, qui leur permet de se venger de Phégée et de ses fils, les assassins de leur père, Alcméon (Ovide, Métamorphoses IX 432) | Callirrhoe's sons age unnaturally: Callirrhoe's sons leap from infancy to manhood, a favour of Jupiter to enable them to revenge themselves on their father Alcmaeon's murderers, Phegeus and his sons (Ovid, Metamorphoses IX 432) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |
| `97N1` | scene | des fourmis se changent en hommes : à la prière d'Éaque Jupiter transforme des fourmis en hommes, les Myrmidons (Ovide, Métamorphoses VII 635) | ants changed to men: in answer to the prayer of Aeacus, Jupiter changes ants into men, the Myrmidons (Ovid, Metamorphoses VII 635) | — | — | — | JUPITER | N,S | [JUPITER] |
| `97N72` | scene | un serpent, après avoir englouti huit oisillons et leur mère (lors du rassemblement des Grecs à Aulis avant leur départ pour Troie) est pétrifié par Jupiter | a snake is turned into stone by Jupiter, after swallowing eight young birds and their mother (when the Greeks are assembled in Aulis before sailing to Troy) | JUPITER | N,S | [JUPITER] | JUPITER | N,S | [JUPITER] |

**D.1.d Clés hors famille signalées dans les listes ci-dessus (⚠)**

_Aucune clé hors famille n'est signalée par les indicateurs mécaniques._

### D.2 Individus (à remplir : une ligne par individu)

Identifiant interne `P-2-nn` stable (une correction ne le change pas). Les clés produites sont calculées avec `cles.py` (clé v1 = clé actuelle du moteur ; clé v2 = proposition non adoptée). Une clé produite par un nom **incertain** est marquée. « Incertitude » n'est jamais vide : « aucune » doit être justifié.

| id interne | nom principal (langue) | noms par langue (fr, en, latin, autres) avec statut certain/incertain et source | clés du moteur produites (L, Cle) | nature (personne, figure sacrée, divinité, groupe, lieu, autre) | éléments de distinction (dates, fonction, rôle narratif, attribut, source) | identifiants externes (notation Iconclass avec libellé lu ; identifiant d'autorité relevé dans la base, URL) | sources du fait (lignes de C) | incertitude |
|---|---|---|---|---|---|---|---|---|
| P-2-01 |  |  |  |  |  |  |  |  |
| P-2-02 |  |  |  |  |  |  |  |  |
| P-2-03 |  |  |  |  |  |  |  |  |

## E. Alias et distinctions (E5)

Une paire d'individus ne peut pas être à la fois alias certain et distincte certaine (INV-K5). Deux graphies qui ne se rejoignent ni en clé v1 ni en clé v2 (voir l'annexe 1) sont un **alias à déclarer ici**, pas une variante de clé.

**Alias** (entre individus ou entre formes)

| forme ou individu 1 | forme ou individu 2 | langue(s) | certain / incertain | source (ligne de C) |
|---|---|---|---|---|
|  |  |  |  |  |
|  |  |  |  |  |
|  |  |  |  |  |

**Distinctions** (couple d'individus de même clé)

| individu 1 | individu 2 | clé commune (L, Cle) | élément qui les distingue | source (ligne de C) | certain / incertain |
|---|---|---|---|---|---|
|  |  |  |  |  |  |
|  |  |  |  |  |  |
|  |  |  |  |  |  |

## F. Critères E1 à E9

Une ligne par critère : **rempli / non rempli / sans objet**, avec la preuve. Un critère non rempli est écrit « non rempli » et la famille reste O (§ 3). Les colonnes S, R, P rappellent ce que chaque régime exige.

| id | critère | preuve sur la fiche | S | R | P | état (rempli / non rempli / sans objet) | preuve |
|---|---|---|---|---|---|---|---|
| E1 | Périmètre déclaré : corpus, édition, date, types d'individus, langues | tuple de portée, en B | exigé | exigé | exigé (énoncé) |  |  |
| E2 | Sources nommées : auteur, titre, édition, année, lieu, URL ou cote, licence, date de consultation, état de vérification | tableau C, une ligne par source | exigé (≥ 1) | exigé (≥ 3 indépendantes) | non |  |  |
| E3 | Règle d'énumération reproductible : requête, recherche en texte, sommaire parcouru, nombre de résultats | requêtes consignées, extrait conservé si la licence le permet | exigé | exigé | non |  |  |
| E4 | Saturation : deux sources supplémentaires consécutives, indépendantes des précédentes, n'ajoutent aucun individu | colonne « nouveaux individus » du tableau C | non | exigé | non |  |  |
| E5 | Alias et distinctions : noms par langue, clés produites, élément qui distingue deux individus de même clé, avec sa source | tableaux D et E | exigé | exigé | exigé (par les cas) |  |  |
| E6 | Identification des individus : identifiant interne stable et au moins un identifiant externe relevé dans la base elle-même (jamais de mémoire) | colonne identifiants externes, avec URL | exigé | exigé | non |  |  |
| E7 | Contrôle de rappel : tirage seedé de n individus dans une source non utilisée pour construire la liste (§ 3.1) | tirage, résultat, graine | facultatif | exigé | non |  |  |
| E8 | Signature et version : code relecteur, date, version de la fiche, empreinte ; seconde lecture selon le dispositif | bloc I | exigé | exigé | non |  |  |
| E9 | Contre-exemple (postulat seulement) : un cas où le postulat ne doit pas s'appliquer, testé | cas et test | non | non | exigé |  |  |

## G. Décision de clôture, par clé (L, Cle)

Régime : **S** (clôture attestée par source), **R** (attestée par relecteur), **P** (postulée), **C** (par comptage), **O** (non close). Chaque décision cite l'**identifiant de sa portée** (champ B). Pour un O : « raisons d'un O » ; une clôture S ou R reste vraie **pour sa portée seulement**.

> **Ligne obligatoire** (à recopier telle quelle dans chaque bloc, en remplaçant X par l'identifiant de portée de B ; ne pas la retirer) :
>
> « cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché »

### G.fr:JUPITER

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `JUPITER`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:ZEUS

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `ZEUS`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:JUPITER

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `JUPITER`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:JOVE

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `JOVE`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:ZEUS

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `ZEUS`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

## H. Remarques

Doutes sur la consigne, sur la source, sur la compilation Iconclass (clés parasites, appariements manqués, notations `11HH`) : consignés, **jamais corrigés d'office**.

- consigne : …
- sources : …
- compilation Iconclass : …

## I. Traçabilité et signature

Chaque séance et chaque acte s'ajoutent au journal en ajout seul (`journal.py`), avec l'empreinte SHA-256 de cette fiche à cet instant. Une fiche signée ne change plus (une correction est la version suivante).

| champ | valeur |
|---|---|
| code du relecteur |  |
| date de signature |  |
| version | v1 |
| empreinte SHA-256 de la fiche à la signature (celle du journal) |  |
| numéro de la ligne de signature dans le journal |  |
| seconde lecture (code, date, ligne du journal) |  |
| désaccord (si oui : renvoi à la version suivante) |  |

## Annexe 1. Variantes de clés : clé actuelle (v1) et clé v2 proposée

**Clé v2 = PROPOSITION NON ADOPTÉE** (DIAGNOSTIC.md § 2.4 option A1 et § 5.3 option N1) : tirets et traits d'union ramenés à l'espace, apostrophe typographique ramenée à `'`, accents pliés **après** la mise en capitales ; elle n'est lue par aucun composant du moteur. Clé v1 = `normaliser_nom/2` actuel (pli des 18 lettres de sa table **avant** la mise en capitales ; le trait d'union et l'apostrophe typographique sont conservés). Les deux sont calculées par `cles.py` (essayer un autre nom : `python3 -I cles.py "…"`).

**A1.a Les clés retenues elles-mêmes**

| langue | clé relevée | clé v1 de cette clé | clé v2 | v1 = v2 | v1 = clé relevée |
|---|---|---|---|---|---|
| fr | `JUPITER` | `JUPITER` | `JUPITER` | oui | oui |
| fr | `ZEUS` | `ZEUS` | `ZEUS` | oui | oui |
| en | `JUPITER` | `JUPITER` | `JUPITER` | oui | oui |
| en | `JOVE` | `JOVE` | `JOVE` | oui | oui |
| en | `ZEUS` | `ZEUS` | `ZEUS` | oui | oui |

**A1.b Formes lues dans les mots clés d'Iconclass des notations candidates** (mots clés « Nom (St) » ; seules sont gardées celles dont la clé v1 ou v2 est une clé de la famille ou figure dans une liste de noms candidate)

| langue | forme (mot clé) | nb de notations où elle est mot clé | notations (3 premières) | clé v1 | clé v2 | v1 = v2 |
|---|---|---|---|---|---|---|
| en | `Jupiter` | 63 | `11C22`, `24C12`, `24C212` … | `JUPITER` | `JUPITER` | oui |
| fr | `Jupiter` | 63 | `11C22`, `24C12`, `24C212` … | `JUPITER` | `JUPITER` | oui |

**A1.c Variantes graphiques dérivées mécaniquement des clés retenues** (essai, **sans valeur d'attestation** : ce ne sont pas des formes relevées dans une source ; elles montrent seulement ce que chaque clé replie)

| langue | clé relevée | variante essayée | forme essayée | clé v1 | v1 rejoint la clé relevée | clé v2 | v2 rejoint la v2 de la clé relevée |
|---|---|---|---|---|---|---|---|
| fr | `JUPITER` | minuscules sauf initiale | `Jupiter` | `JUPITER` | oui | `JUPITER` | oui |
| fr | `ZEUS` | minuscules sauf initiale | `Zeus` | `ZEUS` | oui | `ZEUS` | oui |
| en | `JUPITER` | minuscules sauf initiale | `Jupiter` | `JUPITER` | oui | `JUPITER` | oui |
| en | `JOVE` | minuscules sauf initiale | `Jove` | `JOVE` | oui | `JOVE` | oui |
| en | `ZEUS` | minuscules sauf initiale | `Zeus` | `ZEUS` | oui | `ZEUS` | oui |

**A1.d Clés de la même langue qui se confondent en v2 avec une clé retenue** (base et corpus lu)

_Aucune : aucune autre clé de la base ni du corpus lu ne se confond avec une clé retenue en v2._

Les orthographes d'un même nom que ni v1 ni v2 ne rapprochent (par exemple deux graphies d'un prénom) ne sont pas des variantes de clé : si le relecteur les tient pour un même individu, c'est un **alias** du champ E, à déclarer avec sa source.

## Annexe 2. Clés voisines, non retenues

Clés contenant un mot de la famille (ou, pour les clés génériques, clés données par la compilation aux scènes de la famille), relevées dans la base. **Elles ne sont pas retenues** : le relecteur dit en H s'il faut les ajouter. Aucun motif d'exclusion n'est avancé ici.

| langue | clé | présente dans | notations | S | N | individu | textes | institutions | notations ou bases (3 premières) |
|---|---|---|---|---|---|---|---|---|---|
| fr | `EAQUE JUPITER` | base | 1 | 1 | 1 | 0 | 0 | 0 | `97N1` |
| fr | `JUPITER NEPTUNE` | base | 1 | 1 | 1 | 0 | 0 | 0 | `94F744` |

En outre, 1 clé(s) lue(s) dans le corpus contiennent un mot de la famille sans figurer dans la base (sans notation Iconclass) ; elles ne sont pas listées.

---
_Fin de la fiche P-2 v1 (générée par `construire_fiches.py`)._
