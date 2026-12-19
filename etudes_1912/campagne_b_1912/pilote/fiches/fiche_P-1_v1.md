# Fiche de relecture : P-1 « Joseph », version v1

> **Fiche préparée par script (étape 1 du § 6 de la procédure). Elle est vide de tout jugement.** Les champs B, C, D (tableau des individus), E, F, G, H et I sont à remplir par le relecteur ; une case vide veut dire « non fait ». Aucune sortie du moteur sur des textes, aucun texte du corpus ni du banc n'y figure (aveugle, § 7.3). Ce qui est pré-rempli vient d'Iconclass (notations, libellés, listes de noms compilées) et de comptes agrégés ; **rien de cela n'est une attestation** : ni la présence d'une clé ou d'une notation, ni un effectif, ne ferme un ensemble d'individus (§ 2).

## A. Identification

| champ | valeur |
|---|---|
| famille | P-1 « Joseph » (personnes ; une clé, plusieurs référents) ; choix de l'orchestrateur, 19/12 (pilote limité aux personnes et groupes nommés) |
| version de la fiche | v1 (fichier `fiche_P-1_v1.md` ; une correction après signature est une nouvelle version, jamais une modification sur place) |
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
| fr | `JOSEPH` | base+corpus | 256 | 252 | 244 | 32 | 18 | 10 | classe 33, individu 32, scene 191 |
| fr | `JOSEPH DE NAZARETH` | base | 25 | 25 | 25 | 24 | 0 | 0 | individu 24, scene 1 |
| fr | `JOSEPH OF ARIMATHAEA` | base | 32 | 32 | 32 | 21 | 0 | 0 | individu 21, scene 11 |
| fr | `JOSEPH D'ARIMATHIE` | base | 32 | 32 | 32 | 21 | 0 | 0 | individu 21, scene 11 |
| fr | `JOSEPH;` | base | 2 | 2 | 2 | 0 | 0 | 0 | scene 2 |
| en | `JOSEPH` | base+corpus | 252 | 249 | 243 | 32 | 13 | 2 | classe 32, individu 32, scene 188 |
| en | `JOSEPH DE NAZARETH` | base | 25 | 25 | 25 | 24 | 0 | 0 | individu 24, scene 1 |
| en | `JOSEPH OF ARIMATHAEA` | base | 32 | 32 | 32 | 22 | 0 | 0 | individu 22, scene 10 |
| en | `JOSEPH D'ARIMATHIE` | base | 31 | 31 | 31 | 21 | 0 | 0 | individu 21, scene 10 |

Clés cherchées et **absentes** de la base et du corpus lu (aucune n'est créée) : fr:`JOSEPH OF NAZARETH`, fr:`JOSEPH OF ARIMATHEA`, fr:`JOSEPH D’ARIMATHIE`, fr:`JOSEPH D'ARIMATHEE`, fr:`SAINT JOSEPH`, fr:`ST JOSEPH`, fr:`SAINT-JOSEPH`, en:`JOSEPH OF NAZARETH`, en:`JOSEPH OF ARIMATHEA`, en:`JOSEPH D’ARIMATHIE`, en:`JOSEPH D'ARIMATHEE`, en:`JOSEPH;`, en:`SAINT JOSEPH`, en:`ST JOSEPH`, en:`SAINT-JOSEPH`.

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
| `11H(JOSEPH OF ARIMATHAEA)` | oui | 32 | individu 22, scene 11 | Joseph d'Arimathie, notable Juif; attributs possibles : Saint-Graal, instruments de la Passion (p.ex. trois clous, couronne d'épines) | the Jewish councillor Joseph of Arimathaea; possible attributes: Holy Grail, instruments of the Passion (e.g. three nails, crown of thorns) | JOSEPH D'ARIMATHIE, JOSEPH OF ARIMATHAEA | N,S | [JOSEPH D'ARIMATHIE ; JOSEPH OF ARIMATHAEA] ×20 ; [GRAAL (hors famille) ; JOSEPH D'ARIMATHIE ; JOSEPH OF ARIMATHAEA] ×12 ; [JOSEPH D'ARIMATHIE] ×8 | JOSEPH D'ARIMATHIE, JOSEPH OF ARIMATHAEA | N,S | [JOSEPH D'ARIMATHIE ; JOSEPH OF ARIMATHAEA] ×20 ; [GRAAL (hors famille) ; JOSEPH D'ARIMATHIE ; JOSEPH OF ARIMATHAEA] ×11 ; [JOSEPH OF ARIMATHAEA] ×2 |
| `11H(JOSEPH)` | oui | 30 | individu 24, scene 6 | Joseph de Nazareth, époux de Marie et père adoptif de Jésus; attributs possibles : bâton fleuri, lis, outils de charpentier | the foster-father of Christ, Joseph of Nazareth, husband of Mary; possible attributes: flowering rod or wand, lily, carpenter's tools | JOSEPH, JOSEPH DE NAZARETH | N,S | [CHRIST ⚠[retirée par la règle V6 du diagnostic] ; JOSEPH ; JOSEPH DE NAZARETH] ×25 ; [JOSEPH] ×6 | JOSEPH, JOSEPH DE NAZARETH | N,S | [CHRIST ⚠[complément d'un nom de relation (« père de X ») ; retirée par la règle V6 du diagnostic] ; JOSEPH ; JOSEPH DE NAZARETH] ×25 ; [JOSEPH] ×6 |
| `11H(LUKE)` | non | 1 | scene 1 | Luc l'Évangéliste; attributs possibles : livre, boeuf (ailé), portrait de la Vierge, instruments chirurgicaux, accessoires de peintre, rouleau | Luke the evangelist; possible attributes: book, (winged) ox, portrait of the Virgin, surgical instruments, painter's utensils, scroll | JOSEPH | S | [JOSEPH] | JOSEPH | S | [JOSEPH] |
| `11I62(JOSEPH)` | oui | 8 | individu 8 | Joseph (hors du contexte biblique) | Joseph (not in biblical context) | JOSEPH | N,S | [JOSEPH] ×8 | JOSEPH | N,S | [JOSEPH] ×8 |

**D.1.b Autres notations (sans nom entre parenthèses : classes, scènes…), une ligne par notation (217 notation(s))**

| notation | type | libellé fr | libellé en | clés de la famille (fr) | requise (fr) | listes de noms (fr) | clés de la famille (en) | requise (en) | listes de noms (en) |
|---|---|---|---|---|---|---|---|---|---|
| `71C3156` | scene | Rachel accouche de Joseph | Rachel gives birth to Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D` | classe | Genèse : histoire de Joseph | Genesis: the story of Joseph | JOSEPH | N,S | [JOSEPH] | — | — | — |
| `71D1` | classe | histoire de Joseph (1re part.) | story of Joseph (part I) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D11` | scene | Joseph encourt la haine de ses frères (Genèse 37:1-11) | Joseph incurs the hatred of his brothers (Genesis 37:1-11) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D111` | scene | Joseph gardant les moutons et les chèvres avec ses frères | Joseph tending the sheep and goats with his brothers | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D112` | scene | ayant été témoin d'une mauvaise action de ses frères, Joseph rapporte le fait à son père | having witnessed an evil deed of his brothers, Joseph reports it to his father | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D113` | scene | Jacob donne à Joseph une tunique multicolore | Jacob gives Joseph a coat of many colours | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D114` | scene | les frères de Joseph sont pleins de ressentiments et se plaignent auprès de leur père | Joseph's brothers are resentful and complain to their father | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D115` | classe | les rêves de Joseph | Joseph's dreams | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1151` | scene | premier rêve de Joseph : les onze gerbes de blé de ses frères entourent celle de Joseph et s'inclinent | first dream of Joseph: the eleven sheaves of wheat of his brothers form a circle round Joseph's sheaf and bow down | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D11511` | scene | Joseph raconte son premier rêve | Joseph relates his first dream | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1152` | scene | second rêve de Joseph : le soleil, la lune et onze étoiles donnent des marques de respect à Joseph | second dream of Joseph: the sun, moon and eleven stars make obeisance to Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D11521` | scene | Joseph raconte son second rêve | Joseph relates his second dream | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1153` | scene | Joseph raconte ses rêves (les deux rêves combinés) | Joseph relating his dreams (the two dreams combined) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D116` | scene | Jacob gronde Joseph pour ses rêves | Jacob rebuking Joseph for his dreams | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1161` | scene | Jacob méditant sur les rêves de Joseph | Jacob meditating upon Joseph's dreams | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D12` | scene | Joseph vendu en esclavage et emmené en Égypte (Genèse 37:12-35 | Joseph sold into slavery and taken to Egypt (Genesis 37:12-35) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D121` | scene | Jacob envoie Joseph vers ses frères, qui font paître le troupeau de leur père à Sichem | Jacob sends Joseph to his brothers, who are taking care of their father's flock at Shechem | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D122` | classe | Joseph en cours de route (rencontrant éventuellement un ange) | Joseph on his way (possibly encountering an angel) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1221` | scene | à Sichem Joseph rencontre un homme qui l'informe que ses frères sont partis pour Dotân | at Shechem Joseph meets a man who informs him that his brothers left for Dothan | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D123` | scene | les frères aperçoivent de loin Joseph qui arrive et complotent sa mort | the brothers see Joseph arriving in the distance and plot his death | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1231` | scene | Ruben intervient dans le complot de la mort de Joseph | Reuben intervenes in the plotting of Joseph's death | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D124` | scene | les frères dépouillent Joseph de sa tunique | Joseph's coat is stripped off by his brothers | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1241` | scene | Joseph est jeté dans une fosse (généralement représentée par un puits ou une citerne) | Joseph is thrown into a pit (usually depicted as a well or cistern) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D12411` | scene | Joseph est descendu dans une fosse à l'aide de cordes ou d'une poulie | Joseph is lowered into a pit by means of ropes or a pulley | JOSEPH | S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D125` | scene | pendant que les frères de Joseph mangent, une caravane de marchands Ismaélites (Madianites) passe : Juda propose de leur vendre Joseph | while Joseph's brothers are eating, a caravan of Ishmaelite (Midianite) merchants passes by: Judah proposes to sell Joseph to them | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1251` | scene | Joseph est retiré de la fosse | Joseph is pulled out of the pit | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1252` | scene | Joseph est vendu pour vingt pièces d'argent | Joseph is sold for twenty pieces of silver | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1253` | scene | le départ de Joseph (après avoir été vendu par ses frères) | Joseph's departure (after being sold by his brothers) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D126` | scene | Joseph en route vers l'Égypte avec les Ismaélites (Joseph peut être représenté pleurant sur la tombe de sa mère qu'ils viennent à passer) | Joseph on his way to Egypt with the Ishmaelites (Joseph may be shown weeping at the tomb of his mother as they pass by) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D127` | scene | Ruben trouve la fosse vide et déchire ses vêtements de douleur | Reuben finds the empty pit and tears his clothes in sorrow | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1271` | scene | les frères de Joseph tuent un chevreau | Joseph's brothers kill a kid | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D12711` | scene | les frères de Joseph tachent la tunique de Joseph avec le sang du chevreau | Joseph's brothers stain Joseph's coat with the kid's blood | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D128` | scene | la tunique tachée de Joseph est apportée et montrée à Jacob | Joseph's blood-stained coat is brought and shown to Jacob | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1281` | scene | Jacob déchire ses vêtements en reconnaissant la tunique | Jacob rending his garments on recognizing the robe | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1282` | scene | Jacob plongé dans le deuil pour Joseph; ses fils et filles sont incapables de le consoler | Joseph bewailed as dead by his father; the sons and daughters are unable to console him | JOSEPH, JOSEPH; | N,S | [JOSEPH] ; [JOSEPH;] | JOSEPH | N,S | [JOSEPH] |
| `71D13` | scene | Joseph dans la maison de Putéphar; la chasteté de Joseph (Genèse 37:36, 39:1-20) | Joseph in Potiphar's house; the chastity of Joseph (Genesis 37:36, 39:1-20) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D131` | scene | Joseph est vendu à Putéphar | Joseph is sold to Potiphar | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D132` | scene | Joseph trouve faveur aux yeux de Putéphar; celui-ci lui confie l'intendance de ses biens, qui prospèrent 'dans sa maison et dans ses champs' | Joseph honoured by Potiphar: he is entrusted with the management of the household which becomes very prosperous 'both at home and in the field' | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D133` | scene | la femme de Putéphar tente de séduire Joseph | Potiphar's wife trying to seduce Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1331` | scene | la femme de Putéphar le saisit par son vêtement, généralement alors qu'elle est couchée sur son lit; Joseph s'échappe en laissant son vêtement dans ses mains (peut-être en présence d'un enfant nu couché dans un berceau) | Potiphar's wife catches Joseph by his robe, usually while lying in bed; Joseph escapes leaving his cloak behind in her hands (possibly with a naked child lying in a crib) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D134` | scene | la femme de Putéphar devant son mari : elle accuse Joseph d'avoir voulu la violer et utilise son vêtement comme preuve | Potiphar's wife before her husband: she accuses Joseph of trying to violate her, using the cloak as evidence | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D135` | scene | Joseph est arrêté et envoyé en prison | Joseph is arrested and sent to prison | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D14` | classe | Joseph en prison (Genèse 39:21-23, 40) | Joseph in prison (Genesis 39:21-23, 40) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D141` | scene | Joseph gagne la faveur du geôlier; les autres prisonniers sont mis sous sa garde | Joseph is favoured by the gaoler; he is put in charge of the other prisoners | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D142` | scene | le Pharaon condamne son grand échanson et son panetier ~ histoire de Joseph | Pharaoh condemns the chief butler (cup-bearer) and baker ~ story of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D143` | scene | en prison l'échanson et le panetier sont mis sous la garde de Joseph | in prison the butler and the baker are placed in Joseph's charge | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D144` | scene | l'échanson et le panetier ont tous deux un rêve la nuit | the butler and the baker have a dream during the night | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1441` | scene | le rêve de l'échanson : une vigne à trois sarments dont les fruits sont pressés par l'échanson dans la coupe du roi | the butler's dream: the grape-vine with three branches whose fruit the butler squeezes into the king's cup | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D14411` | scene | Joseph interprète le rêve de l'échanson | Joseph interpreting the butler's dream | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1442` | scene | le rêve du panetier : des oiseaux picorent dans trois corbeilles de pain | the baker's dream: birds pecking at three baskets of bread | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D14421` | scene | Joseph interprète le rêve du panetier | Joseph interpreting the baker's dream | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D145` | scene | Joseph interprétant les rêves de l'échanson et du panetier (les deux rêves combinés) | Joseph interpreting the dreams of the butler and the baker (the two dreams combined) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D146` | scene | l'accomplissement des rêves : le Pharaon remet l'échanson à son ancien poste, mais le panetier est pendu ~ histoire de Joseph | the fulfilment of the dreams: Pharaoh restores the butler to his former position, but has the baker hanged ~ story of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D15` | scene | l'interprétation des rêves du Pharaon (Genèse 41:1-36) | Pharaoh's dreams interpreted (Genesis 41:1-36) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D151` | classe | les rêves du Pharaon ~ histoire de Joseph | Pharaoh's dreams ~ story of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1511` | scene | premier rêve du Pharaon : sept vaches grasses dévorées par sept vaches maigres ~ histoire de Joseph | first dream of Pharaoh: seven fat cows are devoured by seven lean cows ~ story of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1512` | classe | second rêve du Pharaon : sept épis de blé maigres dévorent sept épis gras ~ histoire de Joseph | second dream of Pharaoh: seven thin ears of corn devouring seven full ones ~ story of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D152` | scene | le Pharaon envoie appeler tous les magiciens d'Égypte ~ histoire de Joseph | Pharaoh sends for all the magicians of Egypt ~ story of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D153` | scene | l'échanson se souvenant de Joseph le recommande (comme interprète) au Pharaon | the butler, remembering Joseph, recommends him to the king as a (dream-) interpreter | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D154` | scene | Joseph est convoqué auprès du Pharaon et relâché de prison | Joseph is summoned before Pharaoh and released from prison | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D155` | scene | Joseph interprétant les rêves du Pharaon | Joseph interpreting Pharaoh's dreams | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1551` | scene | l'interprétation du rêve des vaches maigres et des vaches grasses | interpretation of the dream of the lean and the fat cows | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1552` | scene | l'interprétation du rêve des épis de blé maigres et des épis de blé gras | interpretation of the dream of the thin and the full ears of corn | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1553` | classe | les sept années d'abondance (allég.) | the seven years of plenty (alleg.) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1554` | classe | les sept années de disette (allég.) | the seven years of famine (alleg.) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D16` | scene | avancement et mariage de Joseph (Genèse 41:37-57) | elevation and marriage of Joseph (Genesis 41:37-57) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D161` | scene | le Pharaon ôte son anneau-sigillaire et le met au doigt de Joseph; Joseph est nommé surintendant | Pharaoh takes off his signet-ring and puts it on Joseph's finger; Joseph is appointed overseer | JOSEPH, JOSEPH; | N,S | [JOSEPH] ; [JOSEPH;] | JOSEPH | N,S | [JOSEPH] |
| `71D162` | scene | le triomphe de Joseph : revêtu d'habits royaux il monte, précédé d'un héraut, un des chars du Pharaon | triumph of Joseph: dressed in a royal attire he rides in one of Pharaoh's chariots, preceded by a herald | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D163` | classe | Joseph et Asnat | Joseph and Asenath | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1631` | scene | Joseph reçoit Asnat, fille du prêtre Poti-Phéra, pour femme | Joseph receives Asenath, daughter of the priest Potipherah, as wife | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1632` | scene | naissance de Manassé | birth of Manasseh | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1633` | scene | naissance d'Éphraïm | birth of Ephraim | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1634` | scene | la conversion d'Asnat : elle jette ses idoles par la fenêtre | Asenath's conversion: she throws her idols out of the window | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1635` | classe | la conspiration du fils du Pharaon contre Joseph et Asnat | the conspiracy of Pharaoh's son against Joseph and Asenath | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D16351` | scene | Asnat et ses gardes sont attaqués par les hommes de Dan et Gad, qui s'étaient joints à la conspiration du fils du Pharaon; Asnat parvient à s'échapper dans son char avec Benjamin | Asenath and her life-guards are attacked by the men of Dan and Gad, who joined the conspiracy of Pharaoh's son; Asenath manages to escape in her chariot with Benjamin | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D16352` | scene | Benjamin frappe d'une pierre le fils du Pharaon | Benjamin strikes Pharaoh's son with a stone | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D16353` | scene | Siméon et Lévi apportent le fils blessé devant le Pharaon | Simeon and Levi bring the wounded son before Pharaoh | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D164` | classe | Joseph comme surintendant du Pharaon | Joseph as overseer of Pharaoh | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1641` | scene | Joseph prend des dispositions pour la famine et emmagasine du grain | Joseph prepares for the famine and stores up corn | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1642` | scene | la famine survient en Égypte | famine in Egypt sets in | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D16421` | scene | les Égyptiens supplient qu'on leur donne du pain | the Egyptians crying for bread | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D164211` | scene | Joseph ouvre les magasins et vend du grain | Joseph opens the storehouse and sells corn | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D17` | scene | premier voyage des frères de Joseph en Égypte (Genèse 42) | first journey of Joseph's brothers to Egypt (Genesis 42) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D171` | scene | Jacob apprend qu'on vend du grain en Égypte | Jacob hears that corn is being sold in Egypt | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1711` | scene | Joseph jette du blé dans la rivière | Joseph drops wheat in the river | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1712` | scene | Jacob envoie ses dix fils en Égypte pour y acheter du grain et garde Benjamin, le cadet, chez lui | Jacob sends his ten sons to Egypt to buy corn, keeping the youngest, Benjamin, at home | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D172` | classe | les dix frères de Joseph en route vers l'Égypte | the ten brothers of Joseph on their way to Egypt | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D173` | scene | admis en présence de Joseph, les frères se prosternent | admitted in Joseph's presence, the brothers bow down before him | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1731` | scene | Joseph accuse ses frères d'être des espions et les jette en prison | Joseph accuses his brothers of being spies and throws them in prison | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D174` | scene | les frères de Joseph sont relâchés de prison | Joseph's brothers are released from prison | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D175` | scene | Joseph annonce à ses frères qu'il gardera en otage l'un d'eux en prison, et envoie les autres à la maison afin qu'ils lui ramènent Benjamin | Joseph announces to his brothers that he will retain one of them as hostage in prison, and sends the others home to bring Benjamin to him | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1751` | scene | les frères se souvenant du mal qu'ils ont fait à Joseph se repentent; celui-ci entend la conversation et s'éloigne en pleurant | the brothers of Joseph recall the harm they did to him and repent; Joseph overhears the conversation and departs weeping | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1752` | scene | Joseph revient, choisit Siméon et le fait ligoter | Joseph comes back, picks out Simeon and has him bound | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D176` | scene | les frères reçoivent du grain; Joseph ordonne de mettre en cachette de l'argent dans leurs sacs | Joseph's brothers are given corn; Joseph orders money to be placed secretly in their sacks | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D177` | scene | les frères de Joseph chargent leurs ânes et quittent l'Égypte | Joseph's brothers load their donkeys and leave Egypt | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1771` | scene | à leur campement l'un des frères de Joseph trouve l'argent dans son sac | at their camp one of Joseph's brothers finds money in his sack | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D178` | classe | à leur retour au pays de Canaan chez Jacob, les frères de Joseph vident leurs sacs et chacun d'eux y trouve une bourse avec de l'argent | Joseph's brothers, back in Canaan with Jacob, empty their sacks and each of them discovers a bag of money | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1781` | scene | Jacob s'oppose à ce que Benjamin soit emmené en Égypte malgré les exhortations de Ruben | Jacob refuses to have Benjamin taken to Egypt in spite of Reuben's exhortation | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D18` | scene | deuxième voyage des frères de Joseph en Égypte (Genèse 43) | second journey of Joseph's brothers to Egypt (Genesis 43) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D181` | scene | Juda persuade Jacob, qui désolé consent au départ de Benjamin | Judah persuades the afflicted Jacob to consent to the departure of Benjamin | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1811` | classe | les adieux de Jacob et de Benjamin | Jacob's farewell to Benjamin | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D182` | classe | les frères de Joseph en route vers l'Égypte avec Benjamin et des présents pour Joseph | Joseph's brothers on their way to Egypt with Benjamin, and with gifts for Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D183` | scene | Joseph reçoit ses frères et Benjamin | Joseph receives his brothers and Benjamin | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1831` | scene | Joseph fait préparer dans sa maison un banquet pour ses frères | Joseph orders a feast to be prepared in his house | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1832` | scene | à l'entrée de la maison de Joseph ses frères parlent avec l'intendant; Siméon leur est ramené | at the door of Joseph's house his brothers talk with the steward; Simeon is brought to them | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1833` | scene | préparatifs du banquet dans la maison de Joseph | preparations for the feast at Joseph's house | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D18331` | scene | les frères de Joseph lavent leurs pieds | Joseph's brothers wash their feet | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D184` | scene | quand Joseph rentre à la maison il accueille ses frères; ceux-ci se prosternent devant lui et lui offrent les présents | when Joseph gets home, he receives his brothers; they bow down before him and give him the presents | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1841` | scene | la vue de Benjamin met Joseph au bord des larmes; il se retire de la pièce | on seeing Benjamin, Joseph is moved to tears and leaves the room | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D18411` | scene | Joseph se lavant le visage | Joseph washing his face | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D185` | scene | le banquet à la maison de Joseph : les frères sont surpris d'être assis selon leur âge; Benjamin est favorisé avec des portions supplémentaires de nourriture | the feast at Joseph's house: the amazement of his brothers at being seated according to their age; Benjamin is honoured with extra food | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1851` | scene | Joseph tenant sa coupe divinatoire révèle le nom et l'âge de chacun de ses frères | Joseph holding his divining-cup reveals the name and age of each of the brothers | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D19` | classe | la coupe manquante ~ histoire de Joseph (Genèse 44-45) | the missing cup ~ story of Joseph (Genesis 44-45) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D191` | scene | Joseph fait mettre sa coupe d'argent dans le sac de Benjamin | Joseph has his silver cup placed in Benjamin's sack | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D192` | scene | les frères de Joseph s'apprêtent à partir | Joseph's brothers set out on their journey home | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1921` | classe | les serviteurs de Joseph à la poursuite de ses frères | Joseph's servants in pursuit of his brothers | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1922` | scene | la coupe est trouvée dans le sac de Benjamin | the cup is found in Benjamin's sack | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1923` | scene | les frères de Joseph retournent en ville | Joseph's brothers returning to the city | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D193` | scene | les frères devant Joseph : Juda plaide pour Benjamin et demande à être retenu comme esclave à sa place | the brothers before Joseph: Judah pleads for Benjamin and offers to be retained as a slave in his stead | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D1931` | scene | Joseph révèle son identité et en pleurant accorde à ses frères son pardon pour leur méfait du passé | Joseph reveals his identity and in tears forgives his brothers' past misdeed | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D194` | scene | le Pharaon envoie les frères de Joseph avec des chariots chercher leurs familles et Jacob | Pharaoh sends Joseph's brothers with wagons to fetch their families and Jacob | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D195` | scene | les frères de Joseph avec des chariots et des ânes chargés de grain retournent chez Jacob | Joseph's brothers with wagons and donkeys loaded with corn return to Jacob | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D196` | scene | Jacob apprend la condition élevée de Joseph | Jacob is told of Joseph's position | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2` | classe | histoire de Joseph (2e part.) | story of Joseph (part II) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D21` | scene | Jacob et sa famille vont en Égypte (Genèse 46:1-27) | Jacob and his family go to Egypt (Genesis 46:1-27) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D211` | scene | Jacob offre un sacrifice à Bersabée | Jacob offering a sacrifice at Beersheba | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D212` | scene | la vision de Jacob : Dieu lui apparaît la nuit et sanctionne son voyage en Égypte | Jacob's vision: God appears to him at night and sanctions his journey to Egypt | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D213` | scene | Jacob avec sa famille, son cheptel et ses biens se mettent en route pour l'Égypte avec les chariots | Jacob with his family, livestock and possessions sets out for Egypt with the wagons | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D22` | classe | Jacob et sa famille en Égypte (Genèse 46:28-34, 47:1-12) | Jacob and his family in Egypt (Genesis 46:28-34, 47:1-12) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D221` | scene | Juda est envoyé en avant pour annoncer la venue de Jacob | Judah is sent ahead into Egypt to announce Jacob's arrival | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2211` | scene | Joseph va à Goshèn à la rencontre de son père | Joseph goes to Goshen to meet his father | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D222` | scene | la rencontre de Jacob et de Joseph à Goshèn | the meeting of Jacob and Joseph in Goshen | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D223` | scene | Joseph et cinq de ses frères annoncent au Pharaon la venue de Jacob | Joseph and five of his brothers tell Pharaoh of Jacob's arrival | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D224` | scene | Jacob est présenté au Pharaon | Jacob is presented to Pharaoh by Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D225` | scene | Jacob et ses fils s'établissent au pays de Goshèn | Jacob and his sons settle in the land of Goshen | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D226` | scene | Joseph fournit de la nourriture à son père, ses frères et leurs familles | Joseph provides food for his father, brothers and family | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D23` | classe | la famine en Égypte (suite) (Genèse 47:13-26) | famine in Egypt (continued) (Genesis 47:13-26) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D231` | scene | les Égyptiens réclament du pain; ils vendent leur bétail pour du grain | the Egyptians crying for bread; they sell their cattle for corn | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D232` | scene | les Égyptiens vendent leurs terres pour acheter du grain; tout le pays devient la propriété du Pharaon, sauf la terre appartenant au clergé | the Egyptians sell their land to buy corn; all the land becomes Pharaoh's property, save the land that belonged to the priests | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2321` | scene | Joseph décrète qu'un cinquième de la production du sol doit appartenir au roi | Joseph makes the law that one-fifth of the production of the soil should belong to the king | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D24` | classe | Jacob au déclin de sa vie (Genèse 47:27, 49:32) | Jacob's last days (Genesis 47:27 - 49:32) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D241` | scene | le vieux Jacob fait venir Joseph et lui demande de jurer de le faire enterrer au pays de Canaan | the old Jacob calls for Joseph and asks him to swear that he will bury him in Canaan | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D242` | scene | Joseph amène ses deux fils, Manassé et Éphraïm, auprès de Jacob alité | Joseph takes his two sons, Manasseh and Ephraim to see Jacob on his sick-bed | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2421` | scene | Jacob les bras croisés bénit Manassé et Éphraïm; il se peut que Joseph essaie de lui décroiser les bras, ou bien qu'il exprime (avec Asnat) sa désapprobation | Jacob blesses Manasseh and Ephraim with arms crossed; Joseph may be shown trying to uncross them or expressing (with Asenath) his disapproval | JOSEPH | S | [JOSEPH] | JOSEPH | S | [JOSEPH] |
| `71D24211` | scene | Jacob bénit avec les bras non croisés Manassé et Éphraïm | Jacob blesses Manasseh and Ephraim with arms uncrossed | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2422` | scene | Jacob bénit Joseph | Jacob blesses Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D243` | scene | Jacob bénit ses fils | Jacob blesses his sons | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2431` | scene | Jacob bénit Juda : 'Juda est un lionceau' | Jacob blessing Judah: 'Judah is a lion's whelp' | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D24311` | classe | le lion de Juda | the lion of Judah | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D2432` | scene | Jacob maudissant Siméon et Lévi | Jacob cursing Simeon and Levi | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D25` | scene | la mort de Jacob (Genèse 49:33, 50:1-14) | Jacob's death (Genesis 49:33, 50:1-14) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D251` | scene | Joseph ordonne d'embaumer Jacob | Joseph commanding the embalmment of Jacob | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D252` | scene | Joseph fait transporter en grande pompe la dépouille de son père au pays de Canaan | Joseph has his father's corpse brought to Canaan with great pomp | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D253` | scene | Jacob est enterré dans la grotte de Makpéla | Jacob is buried in the cave of Machpelah | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D254` | scene | Joseph et ses frères rentrent en Égypte | Joseph and his brothers return to Egypt | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D26` | classe | fin de la vie de Joseph (Genèse 50:15-26) | later years of Joseph (Genesis 50:15-26) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D261` | scene | les frères de Joseph craignant une éventuelle vengeance de Joseph implorent son pardon | Joseph's brothers fear the possible vengeance of Joseph and beg his forgiveness | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71D262` | scene | la mort de Joseph | Joseph's death | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71E1211` | scene | Moïse prend les ossements de Joseph avec lui | Moses takes the bones of Joseph with him | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71E5473` | scene | les ossements de Joseph sont enterrés à Sichem | the bones of Joseph are buried at Shechem | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `71I71` | scene | Jéroboam nommé surveillant des recrutés de la maison de Joseph (Éphraïm et Manassé) | Jeroboam appointed ruler over the house of Joseph (Ephraim and Manasseh) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A222` | scene | représentations élargies de 'Sainte Anne Trinitaire' (avec Joseph et Joachim, les trois maris d'Anne, ses filles et leurs sept enfants | extended representations of 'Anna selbdritt' (Joseph and Joachim, three husbands, three daughters with seven children) | JOSEPH | N,S | [JOSEPH] | — | — | — |
| `73A2221` | classe | 'Sainte Anne Trinitaire' avec Joseph | 'Anna selbdritt' with Joseph present | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A2222` | scene | 'Sainte Anne Trinitaire' avec Joseph et Joachim | 'Anna selbdritt' with Joseph and Joachim present | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A2223` | scene | 'Sainte Anne Trinitaire' avec les trois maris d'Anne, et parfois aussi Joseph | 'Anna selbdritt' with Anna's three husbands and sometimes also Joseph present | JOSEPH | S | [JOSEPH] | JOSEPH | S | [JOSEPH] |
| `73A4` | classe | Marie et Joseph | Mary and Joseph | JOSEPH | aucune | [JOSEPH] | JOSEPH | aucune | [JOSEPH] |
| `73A411` | scene | Joseph est choisi comme époux parce que sa branche (parfois avec une colombe posée dessus) a fleuri | Joseph is chosen as husband because his rod is flowering (sometimes a dove on it) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A412` | scene | Joseph ayant été choisi, les autres soupirants montrent leur dépit; il se peut qu'un d'eux casse sa branche | after Joseph is chosen as husband the other suitors show their dismay; perhaps one of them breaking his rod | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A42` | scene | le mariage de Marie et de Joseph, 'Sposalizio' : ils sont mariés par le grand prêtre | marriage of Mary and Joseph, 'Sposalizio': they are married by the high priest | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A423` | scene | Joseph menant Marie à sa maison | Joseph leading Mary to his house | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A4231` | scene | le cortège nuptial de Marie et de Joseph | the marriage procession of Mary and Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A424` | scene | installation de Marie dans la maison de Joseph | Mary's settlement in the house of Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A4241` | classe | Joseph au travail dans son atelier de menuiserie | Joseph at work in his carpenter's workshop | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A571` | scene | Marie annonce à Joseph qu'elle est enceinte; il se peut que Joseph soit représenté lui faisant des reproches | Mary tells Joseph she is pregnant; Joseph may be shown reproaching her | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A572` | scene | Joseph se fait du souci à propos de la grossesse de Marie; l'annonce par songe à Joseph (Matthieu 1:19:25) | Joseph worrying about Mary's pregnancy; annunciation to Joseph in a dream (Matthew 1:19:25) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A5731` | scene | Marie et Joseph subissant l'ordalie des eaux amères | Mary and Joseph drinking the water of ordeal | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A574` | scene | Marie pardonne à Joseph | Mary pardons Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A575` | classe | le repentir de Joseph | Joseph's repentance | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A576` | scene | Joseph reconnaît Marie comme étant la mère du Messie | Joseph recognizing Mary as the mother of the Messiah | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73A6` | scene | la Visitation (il se peut que Joseph et/ou Zacharie soi(en)t présent(s) (Luc 1:39-56) | Visitation (possibly Joseph and/or Zacharias present) (Luke 1:39-56) | JOSEPH | S | [JOSEPH] | — | — | — |
| `73B12` | scene | Marie et Joseph en route vers Bethléem | journey of Mary and Joseph to Bethlehem | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B121` | scene | Marie et Joseph en route vers Bethléem, en compagnie du premier fils de Joseph | journey of Mary and Joseph to Bethlehem, first son of Joseph present | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B123` | scene | le recensement du peuple à Bethléem : Marie et Joseph sont inscrits | the people's census at Bethlehem: Mary and Joseph are registered | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B124` | scene | Marie et Joseph ne sont pas admis dans l'auberge | Mary and Joseph are not admitted to the inn | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B125` | scene | Marie et Joseph trouvent refuge dans une étable | Mary and Joseph find shelter in a stable | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B1251` | scene | Joseph bouchant un trou du mur de l'étable | Joseph mending a hole in the wall of the stable | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B1252` | scene | Joseph fabricant une mangeoire | Joseph making a manger | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B13` | scene | Marie, Joseph et Jésus nouveau-né (la Nativité) | Mary, Joseph and the new-born Christ (Nativity) | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B1322` | scene | Joseph prépare un repas ~ soins donnés à Jésus nouveau-né | Joseph makes a meal ~ care of the new-born Christ-child | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B1323` | classe | Joseph séchant les couches | Joseph drying napkins | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B1324` | scene | Joseph découpant un de ses vêtements pour emmailloter l'enfant Jésus | Joseph cutting some of his clothes to swathe the Christ-child | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B23` | scene | adoration de l'enfant Jésus par Marie et Joseph | adoration of the Christ-child by Mary and Joseph | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B24` | scene | adoration de l'enfant Jésus par Marie, Joseph, Élisabeth et Jean Baptiste | adoration of the Christ-child by Mary, Joseph, Elisabeth and John the Baptist | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B25` | scene | adoration de l'enfant Jésus par les bergers; en présence de Marie et de Joseph | adoration of the Christ-child by the shepherds; Mary and Joseph present | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B251` | scene | adoration de l'enfant Jésus par les bergers; sans Marie et Joseph) | adoration of the Christ-child by the shepherds, without Joseph and Mary | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B27` | scene | les sages femmes adorant l'enfant Jésus, il se peut que Marie et Joseph soient présents | the midwives adoring the Christ-child, Mary and Joseph may be present | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B411` | scene | Joseph payant la redevance ~ purification de Marie | Joseph paying the ransom ~ purification of Mary | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B43` | scene | Marie et Joseph sont bénis par Siméon ~ présentation de l'enfant Jésus | Mary and Joseph blessed by Simeon ~ presentation of the Christ-child | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B62` | scene | un ange apparaît en songe à Joseph et l'invite à fuir en Égypte | an angel appearing to Joseph in a dream summons him to flee into Egypt | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B641` | scene | la fuite en Égypte : Marie, Joseph, et l'enfant Jésus (parfois en compagnie d'autres) en chemin; Marie monte généralement un âne | the flight into Egypt: Mary, Joseph, the child (and sometimes others) on their way; Mary usually riding on an ass | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B6411` | scene | la fuite en Égypte : le premier fils de Joseph conduisant l'âne | the flight into Egypt: the first son of Joseph leading the ass | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B68` | scene | un ange apparaît à Joseph en songe et l'exhorte à rentrer au pays | an angel appears to Joseph in a dream and admonishes him to return home | JOSEPH | N,S | [JOSEPH] | — | — | — |
| `73B72` | classe | Joseph et l'enfant Jésus ~ la vie de chaque jour à Nazareth | Joseph and the Christ-child ~ daily life in Nazareth | JOSEPH | aucune | [JOSEPH] | JOSEPH | aucune | [JOSEPH] |
| `73B721` | classe | Joseph et l'enfant Jésus (ainsi que Marie) dans l'atelier de menuiserie | Joseph with the Christ-child (and Mary) in his carpenter's workshop | JOSEPH | aucune | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B91` | scene | voyage de Marie, de Joseph et de Jésus vers Jérusalem | journey of Mary, Joseph and Christ to Jerusalem | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B92` | scene | Marie et Joseph rentrent chez eux; Jésus reste à Jérusalem | Mary and Joseph return home; Christ stays in Jerusalem | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73B921` | scene | Marie et Joseph cherchant leur enfant | Mary and Joseph searching for their child | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73D69` | scene | Joseph d'Arimathie demande le corps de Jésus-Christ à Pilate | Joseph of Arimathaea asks Pilate for the body of Christ | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73D691` | classe | Joseph d'Arimathie (en compagnie d'autres) en route vers le Calvaire | Joseph of Arimathaea (with others) on his way to Golgotha | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73D71` | scene | la descente de croix : Jésus-Christ est enlevé de la croix, généralement par Nicodème et Joseph d'Arimathie, montés sur des échelles (les deux bras du Christ sont détachés de la croix) | descent from the cross: Christ is taken down from the cross, usually by Nicodemus and Joseph of Arimathaea who are standing on the ladders (both arms of Christ detached) | JOSEPH | S | [JOSEPH] | JOSEPH | S | [JOSEPH] |
| `73E` | classe | événements allant de la Résurrection à la Pentecôte (Matthieu 28; Marc 16; Luc 4; Jean 20-21; Actes 1:3-11); et la mort de Marie et de Joseph | events from Resurrection to Pentecost (Matthew 28; Mark 16; Luke 24; John 20-21; Acts 1:3-11); Mary's and Joseph's death | JOSEPH | aucune | [JOSEPH] | JOSEPH | aucune | [JOSEPH] |
| `73E8` | scene | la mort de Joseph et son couronnement | Joseph's death and coronation | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73E81` | scene | Joseph sur son lit de mort; Jésus-Christ et Marie présents | Joseph on his deathbed; Christ and Mary present | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73E82` | scene | couronnement de Joseph au ciel | coronation of Joseph in heaven | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73F1511` | scene | Joseph (Barnabé) vend son champ et donne l'argent aux apôtres | Joseph (Barnabas) sells land and gives the money to the apostles | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |
| `73F2111` | scene | deux disciples sont présentés : Joseph, dit Barnabé (Barsabbas) et surnommé Justus, et Matthias | two disciples are appointed: Joseph called Barnabas (Barsabas, Justus), and Matthias | JOSEPH | N,S | [JOSEPH] | JOSEPH | N,S | [JOSEPH] |

**D.1.d Clés hors famille signalées dans les listes ci-dessus (⚠)**

| notation (base ou notation) | langue | clé hors famille | indicateurs |
|---|---|---|---|
| `11H(JOSEPH)` | en | `CHRIST` | complément d'un nom de relation (« père de X »); retirée par la règle V6 du diagnostic |
| `11H(JOSEPH)` | fr | `CHRIST` | retirée par la règle V6 du diagnostic |

### D.2 Individus (à remplir : une ligne par individu)

Identifiant interne `P-1-nn` stable (une correction ne le change pas). Les clés produites sont calculées avec `cles.py` (clé v1 = clé actuelle du moteur ; clé v2 = proposition non adoptée). Une clé produite par un nom **incertain** est marquée. « Incertitude » n'est jamais vide : « aucune » doit être justifié.

| id interne | nom principal (langue) | noms par langue (fr, en, latin, autres) avec statut certain/incertain et source | clés du moteur produites (L, Cle) | nature (personne, figure sacrée, divinité, groupe, lieu, autre) | éléments de distinction (dates, fonction, rôle narratif, attribut, source) | identifiants externes (notation Iconclass avec libellé lu ; identifiant d'autorité relevé dans la base, URL) | sources du fait (lignes de C) | incertitude |
|---|---|---|---|---|---|---|---|---|
| P-1-01 |  |  |  |  |  |  |  |  |
| P-1-02 |  |  |  |  |  |  |  |  |
| P-1-03 |  |  |  |  |  |  |  |  |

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

### G.fr:JOSEPH

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `JOSEPH`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:JOSEPH DE NAZARETH

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `JOSEPH DE NAZARETH`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:JOSEPH OF ARIMATHAEA

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `JOSEPH OF ARIMATHAEA`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:JOSEPH D'ARIMATHIE

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `JOSEPH D'ARIMATHIE`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:JOSEPH;

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `JOSEPH;`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:JOSEPH

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `JOSEPH`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:JOSEPH DE NAZARETH

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `JOSEPH DE NAZARETH`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:JOSEPH OF ARIMATHAEA

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `JOSEPH OF ARIMATHAEA`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:JOSEPH D'ARIMATHIE

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `JOSEPH D'ARIMATHIE`) |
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
| fr | `JOSEPH` | `JOSEPH` | `JOSEPH` | oui | oui |
| fr | `JOSEPH DE NAZARETH` | `JOSEPH DE NAZARETH` | `JOSEPH DE NAZARETH` | oui | oui |
| fr | `JOSEPH OF ARIMATHAEA` | `JOSEPH OF ARIMATHAEA` | `JOSEPH OF ARIMATHAEA` | oui | oui |
| fr | `JOSEPH D'ARIMATHIE` | `JOSEPH D'ARIMATHIE` | `JOSEPH D'ARIMATHIE` | oui | oui |
| fr | `JOSEPH;` | `JOSEPH;` | `JOSEPH;` | oui | oui |
| en | `JOSEPH` | `JOSEPH` | `JOSEPH` | oui | oui |
| en | `JOSEPH DE NAZARETH` | `JOSEPH DE NAZARETH` | `JOSEPH DE NAZARETH` | oui | oui |
| en | `JOSEPH OF ARIMATHAEA` | `JOSEPH OF ARIMATHAEA` | `JOSEPH OF ARIMATHAEA` | oui | oui |
| en | `JOSEPH D'ARIMATHIE` | `JOSEPH D'ARIMATHIE` | `JOSEPH D'ARIMATHIE` | oui | oui |

**A1.b Formes lues dans les mots clés d'Iconclass des notations candidates** (mots clés « Nom (St) » ; seules sont gardées celles dont la clé v1 ou v2 est une clé de la famille ou figure dans une liste de noms candidate)

| langue | forme (mot clé) | nb de notations où elle est mot clé | notations (3 premières) | clé v1 | clé v2 | v1 = v2 |
|---|---|---|---|---|---|---|
| en | `Christ` | 3 | `11H(JOSEPH OF ARIMATHAEA)34`, `11H(JOSEPH OF ARIMATHAEA)41`, `73E` | `CHRIST` | `CHRIST` | oui |
| en | `Joseph` | 14 | `11H(JOSEPH)`, `11H(LUKE)51`, `11I62(JOSEPH)` … | `JOSEPH` | `JOSEPH` | oui |
| en | `Joseph of Arimathaea` | 3 | `11H(JOSEPH OF ARIMATHAEA)`, `73D69`, `73D71` | `JOSEPH OF ARIMATHAEA` | `JOSEPH OF ARIMATHAEA` | oui |
| fr | `Christ` | 3 | `11H(JOSEPH OF ARIMATHAEA)34`, `11H(JOSEPH OF ARIMATHAEA)41`, `73E` | `CHRIST` | `CHRIST` | oui |
| fr | `Graal` | 1 | `11H(JOSEPH OF ARIMATHAEA)` | `GRAAL` | `GRAAL` | oui |
| fr | `Joseph` | 14 | `11H(JOSEPH)`, `11H(LUKE)51`, `11I62(JOSEPH)` … | `JOSEPH` | `JOSEPH` | oui |
| fr | `Joseph d'Arimathie` | 3 | `11H(JOSEPH OF ARIMATHAEA)`, `73D69`, `73D71` | `JOSEPH D'ARIMATHIE` | `JOSEPH D'ARIMATHIE` | oui |

**A1.c Variantes graphiques dérivées mécaniquement des clés retenues** (essai, **sans valeur d'attestation** : ce ne sont pas des formes relevées dans une source ; elles montrent seulement ce que chaque clé replie)

| langue | clé relevée | variante essayée | forme essayée | clé v1 | v1 rejoint la clé relevée | clé v2 | v2 rejoint la v2 de la clé relevée |
|---|---|---|---|---|---|---|---|
| fr | `JOSEPH` | minuscules sauf initiale | `Joseph` | `JOSEPH` | oui | `JOSEPH` | oui |
| fr | `JOSEPH DE NAZARETH` | traits d'union à la place des espaces | `JOSEPH-DE-NAZARETH` | `JOSEPH-DE-NAZARETH` | **non** | `JOSEPH DE NAZARETH` | oui |
| fr | `JOSEPH OF ARIMATHAEA` | traits d'union à la place des espaces | `JOSEPH-OF-ARIMATHAEA` | `JOSEPH-OF-ARIMATHAEA` | **non** | `JOSEPH OF ARIMATHAEA` | oui |
| fr | `JOSEPH D'ARIMATHIE` | traits d'union à la place des espaces | `JOSEPH-D'ARIMATHIE` | `JOSEPH-D'ARIMATHIE` | **non** | `JOSEPH D'ARIMATHIE` | oui |
| fr | `JOSEPH D'ARIMATHIE` | apostrophe typographique | `JOSEPH D’ARIMATHIE` | `JOSEPH D’ARIMATHIE` | **non** | `JOSEPH D'ARIMATHIE` | oui |
| en | `JOSEPH` | minuscules sauf initiale | `Joseph` | `JOSEPH` | oui | `JOSEPH` | oui |
| en | `JOSEPH DE NAZARETH` | traits d'union à la place des espaces | `JOSEPH-DE-NAZARETH` | `JOSEPH-DE-NAZARETH` | **non** | `JOSEPH DE NAZARETH` | oui |
| en | `JOSEPH OF ARIMATHAEA` | traits d'union à la place des espaces | `JOSEPH-OF-ARIMATHAEA` | `JOSEPH-OF-ARIMATHAEA` | **non** | `JOSEPH OF ARIMATHAEA` | oui |
| en | `JOSEPH D'ARIMATHIE` | traits d'union à la place des espaces | `JOSEPH-D'ARIMATHIE` | `JOSEPH-D'ARIMATHIE` | **non** | `JOSEPH D'ARIMATHIE` | oui |
| en | `JOSEPH D'ARIMATHIE` | apostrophe typographique | `JOSEPH D’ARIMATHIE` | `JOSEPH D’ARIMATHIE` | **non** | `JOSEPH D'ARIMATHIE` | oui |

**A1.d Clés de la même langue qui se confondent en v2 avec une clé retenue** (base et corpus lu)

_Aucune : aucune autre clé de la base ni du corpus lu ne se confond avec une clé retenue en v2._

Les orthographes d'un même nom que ni v1 ni v2 ne rapprochent (par exemple deux graphies d'un prénom) ne sont pas des variantes de clé : si le relecteur les tient pour un même individu, c'est un **alias** du champ E, à déclarer avec sa source.

## Annexe 2. Clés voisines, non retenues

Clés contenant un mot de la famille (ou, pour les clés génériques, clés données par la compilation aux scènes de la famille), relevées dans la base. **Elles ne sont pas retenues** : le relecteur dit en H s'il faut les ajouter. Aucun motif d'exclusion n'est avancé ici.

| langue | clé | présente dans | notations | S | N | individu | textes | institutions | notations ou bases (3 premières) |
|---|---|---|---|---|---|---|---|---|---|
| en | `ARIMATHAEA` | base | 3 | 3 | 2 | 0 | 0 | 0 | `73D69`, `73D691`, `73D71` |
| en | `HERMAN JOSEPH` | base | 30 | 30 | 30 | 22 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| en | `HERMAN JOSEPH OF STEINFELD` | base | 30 | 30 | 30 | 22 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| en | `HERMANN-JOSEPH` | base | 9 | 9 | 9 | 1 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| en | `HERMANN-JOSEPH DE STEINFELD` | base | 30 | 30 | 30 | 22 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| en | `NAZARETH` | base+corpus | 6 | 6 | 5 | 0 | 1 | 1 | `11F834`, `73B692`, `73B7` … |
| en | `SHECHEM JOSEPH` | base | 1 | 1 | 1 | 0 | 0 | 0 | `71D1221` |
| fr | `ARIMATHIE` | base | 3 | 3 | 2 | 0 | 0 | 0 | `73D69`, `73D691`, `73D71` |
| fr | `HERMAN JOSEPH` | base | 30 | 30 | 30 | 1 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| fr | `HERMAN JOSEPH OF STEINFELD` | base | 30 | 30 | 30 | 1 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| fr | `HERMANN-JOSEPH` | base | 30 | 30 | 30 | 1 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| fr | `HERMANN-JOSEPH DE STEINFELD` | base | 30 | 30 | 30 | 1 | 0 | 0 | `11H(HERMAN JOSEPH)` |
| fr | `NAZARETH` | base+corpus | 6 | 6 | 5 | 0 | 2 | 2 | `11F834`, `73B692`, `73B7` … |
| fr | `SICHEM JOSEPH` | base | 1 | 1 | 1 | 0 | 0 | 0 | `71D1221` |

En outre, 20 clé(s) lue(s) dans le corpus contiennent un mot de la famille sans figurer dans la base (sans notation Iconclass) ; elles ne sont pas listées.

---
_Fin de la fiche P-1 v1 (générée par `construire_fiches.py`)._
