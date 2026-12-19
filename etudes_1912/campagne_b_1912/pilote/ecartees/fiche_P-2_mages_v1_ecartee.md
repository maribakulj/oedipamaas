# Fiche de relecture : P-2 « les Mages », version v1

> **Fiche préparée par script (étape 1 du § 6 de la procédure). Elle est vide de tout jugement.** Les champs B, C, D (tableau des individus), E, F, G, H et I sont à remplir par le relecteur ; une case vide veut dire « non fait ». Aucune sortie du moteur sur des textes, aucun texte du corpus ni du banc n'y figure (aveugle, § 7.3). Ce qui est pré-rempli vient d'Iconclass (notations, libellés, listes de noms compilées) et de comptes agrégés ; **rien de cela n'est une attestation** : ni la présence d'une clé ou d'une notation, ni un effectif, ne ferme un ensemble d'individus (§ 2).

## A. Identification

| champ | valeur |
|---|---|
| famille | P-2 « les Mages » (groupe nommé ; effectif et noms non donnés par la source primaire) ; choix de l'orchestrateur, 19/12 (pilote limité aux personnes et groupes nommés) |
| version de la fiche | v1 (fichier `fiche_P-2_v1.md` ; une correction après signature est une nouvelle version, jamais une modification sur place) |
| code du relecteur | … |
| date de début / date de fin | … / … |
| version de la procédure | `PROCEDURE_RELECTURE.md` (campagne B, 17/12/2026), SHA-256 `449c3f07ee3a09cb62024a3f71e7eecf8f2146d3f3302fbb63ac776e69ecc30c` |
| avenant du 19/12 appliqué à cette fiche | le périmètre d'une clôture est un objet explicite : le champ B porte une portée structurée `portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)` ; chaque décision de clôture du champ G cite l'identifiant de sa portée. Cet avenant n'est pas encore reporté dans le document de procédure. |
| base Iconclass compilée | `base_main_1912` : `requetes_index.pl` SHA-256 `66f378d5059445a44b05d7fca9b1f3eb2c2524f6b0a516ebca48beb3924051ef` ; `iconclass.pl` SHA-256 `a644bc56ca15c0af3fed3a3bf8decc139c20ce8aba750947818fe69451debc1c` |
| générateur | `construire_fiches.py` SHA-256 `046880a0e35a14c2c244c167b069ac5a562560c9283dad15e710e0bc8d3ccf9c` ; préparée le 2026-12-19 |

### A.1 Clés (L, Cle) couvertes et effectifs agrégés

Une « clé » est ce que le moteur calcule d'un nom (`normaliser_nom`), non un individu. Les clés ci-dessous sont celles de la famille **relevées** dans les atomes `nom` de la base compilée ou dans la liste des clés lues dans le corpus réel (4 000 textes ; 2 000 par langue) ; aucune n'est inventée. Colonnes : `notations` = notations dont une condition porte la clé ; `S`, `N` = notations où la clé est **requise** par la condition suffisante, nécessaire ; `individu` = notations de type individu ; `textes`, `institutions` = effectifs agrégés du corpus (nombre de textes sur 2 000 où le moteur lit la clé, nombre d'institutions). **Information de priorité seulement : elle ne sert pas à juger.**

| langue | clé | présente dans | notations | S | N | individu | textes | institutions | types des notations |
|---|---|---|---|---|---|---|---|---|---|
| fr | `MAGES` | corpus | 0 | 0 | 0 | 0 | 2 | 2 | — |
| fr | `ROIS MAGES` | corpus | 0 | 0 | 0 | 0 | 1 | 1 | — |
| fr | `GASPARD` | base+corpus | 1 | 0 | 0 | 0 | 4 | 1 | classe 1 |
| fr | `MELCHIOR` | base | 1 | 0 | 0 | 0 | 0 | 0 | classe 1 |
| fr | `MELCHIORE` | corpus | 0 | 0 | 0 | 0 | 4 | 1 | — |
| fr | `BALTHAZAR` | corpus | 0 | 0 | 0 | 0 | 4 | 1 | — |
| fr | `BALTHASAR` | base | 1 | 0 | 0 | 0 | 0 | 0 | classe 1 |
| en | `MAGI` | base+corpus | 1 | 1 | 1 | 0 | 7 | 2 | classe 1 |
| en | `WISE MEN` | base | 5 | 5 | 5 | 0 | 0 | 0 | scene 5 |
| en | `THREE MAGI` | corpus | 0 | 0 | 0 | 0 | 1 | 1 | — |
| en | `CASPAR` | base+corpus | 1 | 0 | 0 | 0 | 1 | 1 | classe 1 |
| en | `MELCHIOR` | base+corpus | 1 | 0 | 0 | 0 | 1 | 1 | classe 1 |
| en | `BALTHASAR` | base | 1 | 0 | 0 | 0 | 0 | 0 | classe 1 |

Clés cherchées et **absentes** de la base et du corpus lu (aucune n'est créée) : fr:`MAGI`, fr:`MAGE`, fr:`THREE KINGS`, fr:`THREE WISE MEN`, fr:`WISE MEN`, fr:`THREE MAGI`, fr:`TROIS ROIS`, fr:`TROIS MAGES`, fr:`GASPAR`, fr:`CASPAR`, fr:`KASPAR`, fr:`JASPER`, fr:`BALTASAR`, fr:`BALTAZAR`, en:`MAGES`, en:`MAGE`, en:`ROIS MAGES`, en:`THREE KINGS`, en:`THREE WISE MEN`, en:`TROIS ROIS`, en:`TROIS MAGES`, en:`GASPARD`, en:`GASPAR`, en:`KASPAR`, en:`JASPER`, en:`MELCHIORE`, en:`BALTHAZAR`, en:`BALTASAR`, en:`BALTAZAR`.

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

**Plusieurs portées sont possibles** : pour un groupe dont les sources donnent des listes différentes, une portée **par liste de source** ; chaque liste est gardée séparément, sans fusion (§ 3.2). L'effectif et les noms ne sont pas donnés par la source primaire : ne rien supposer.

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

**D.1.a Notations à nom entre parenthèses, groupées par notation de base (0 base(s))**

_Aucune notation à nom entre parenthèses ne porte une clé de la famille._

**D.1.b Autres notations (sans nom entre parenthèses : classes, scènes…), une ligne par notation (9 notation(s))**

| notation | type | libellé fr | libellé en | clés de la famille (fr) | requise (fr) | listes de noms (fr) | clés de la famille (en) | requise (en) | listes de noms (en) |
|---|---|---|---|---|---|---|---|---|---|
| `73B52` | scene | voyage des Rois mages à Jérusalem | journey of the three Wise Men to Jerusalem | — | — | — | WISE MEN | N,S | [WISE MEN] |
| `73B53` | scene | première visite des Rois mages au roi Hérode | first visit of the three Wise Men to King Herod | — | — | — | WISE MEN | N,S | [WISE MEN] |
| `73B54` | scene | seconde visite des Rois mages à Hérode | second visit of the three Wise Men to Herod | — | — | — | WISE MEN | N,S | [WISE MEN] |
| `73B551` | classe | the Magi rest on their journey | the Magi rest on their journey | — | — | — | MAGI | N,S | [MAGI] |
| `73B56` | scene | l'arrivée des Rois mages à Bethléem | the arrival of the three Wise Men in Bethlehem | — | — | — | WISE MEN | N,S | [WISE MEN] |
| `73B57` | scene | adoration des Rois mages : les trois offrent des présents à l'enfant Jésus (de l'or, de l'encens et de la myrrhe) | adoration of the kings: the Wise Men present their gifts to the Christ-child (gold, frankincense and myrrh) | — | — | — | WISE MEN | N,S | [WISE MEN] |
| `73B591` | classe | (vie ultérieure de) Melchior, le roi barbu, 'l'Asiatique' | (later life of) Melchior, the bearded 'Asian' king | MELCHIOR | aucune | [MELCHIOR] | MELCHIOR | aucune | [MELCHIOR] |
| `73B592` | classe | (vie ultérieure de) Gaspard, le jeune roi, 'l'Européen' | (later life of) Caspar, the youthful 'European' king | GASPARD | aucune | [GASPARD] | CASPAR | aucune | [CASPAR] |
| `73B593` | classe | (vie ultérieure de) Balthasar, le roi noir, 'l'Africain' | (later life of) Balthasar, the black 'African' king | BALTHASAR | aucune | [BALTHASAR] | BALTHASAR | aucune | [BALTHASAR] |

**D.1.c Notations voisines portées par une clé générique, NON retenue** (section `73B5*`, celle des notations retenues). La compilation donne à ces scènes une clé de nom commun (fr:`ROIS`, en:`MEN`) et non la clé d'un nom du groupe : elles sont listées pour que le relecteur voie ce qu'Iconclass dit du groupe hors des clés nommées. Ce ne sont pas des candidats de la famille au même titre que D.1.a et D.1.b.

| notation | langue | type | libellé (dans la langue de la ligne) | clé générique portée |
|---|---|---|---|---|
| `73B5` | en | classe | the story of the three Wise Men (kings or Magi) (Matthew 2:1-12) | MEN |
| `73B51` | en | scene | the three Wise Men see a star and are astonished by its magnitude | MEN |
| `73B511` | en | scene | one of the kings sees the star | MEN |
| `73B511` | fr | scene | un des Rois mages voit l'étoile | ROIS |
| `73B512` | en | scene | the star contains an image of Christ | MEN |
| `73B52` | en | scene | journey of the three Wise Men to Jerusalem | MEN |
| `73B52` | fr | scene | voyage des Rois mages à Jérusalem | ROIS |
| `73B521` | en | scene | the three Wise Men meet at the crossroads | MEN |
| `73B53` | en | scene | first visit of the three Wise Men to King Herod | MEN |
| `73B53` | fr | scene | première visite des Rois mages au roi Hérode | ROIS |
| `73B531` | en | classe | Herod questions the Sanhedrin | MEN |
| `73B532` | en | scene | Herod sends a servant to the three Wise Men | MEN |
| `73B532` | fr | scene | Hérode envoie un serviteur aux Rois mages | ROIS |
| `73B54` | en | scene | second visit of the three Wise Men to Herod | MEN |
| `73B54` | fr | scene | seconde visite des Rois mages à Hérode | ROIS |
| `73B55` | en | scene | the star appears again and guides the three Wise Men to Bethlehem | MEN |
| `73B551` | en | classe | the Magi rest on their journey | MEN |
| `73B56` | en | scene | the arrival of the three Wise Men in Bethlehem | MEN |
| `73B56` | fr | scene | l'arrivée des Rois mages à Bethléem | ROIS |
| `73B57` | en | scene | adoration of the kings: the Wise Men present their gifts to the Christ-child (gold, frankincense and myrrh) | MEN |
| `73B57` | fr | scene | adoration des Rois mages : les trois offrent des présents à l'enfant Jésus (de l'or, de l'encens et de la myrrhe) | ROIS |
| `73B571` | en | scene | Mary distributing the gifts among the poor | MEN |
| `73B58` | en | scene | the three Wise Men are warned in a dream by an angel not to return to Herod | MEN |
| `73B581` | en | scene | the three Wise Men depart for their own countries | MEN |
| `73B582` | en | scene | Herod has the ships in the harbour of Tarsus burned | MEN |
| `73B59` | en | classe | later life of the three Wise Men | MEN |
| `73B59` | fr | classe | vie ultérieure des Rois mages | ROIS |
| `73B591` | en | classe | (later life of) Melchior, the bearded 'Asian' king | MEN |
| `73B592` | en | classe | (later life of) Caspar, the youthful 'European' king | MEN |
| `73B593` | en | classe | (later life of) Balthasar, the black 'African' king | MEN |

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

### G.fr:MAGES

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `MAGES`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:ROIS MAGES

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `ROIS MAGES`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:GASPARD

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `GASPARD`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:MELCHIOR

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `MELCHIOR`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:MELCHIORE

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `MELCHIORE`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:BALTHAZAR

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `BALTHAZAR`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.fr:BALTHASAR

| champ | valeur |
|---|---|
| clé (L, Cle) | (fr, `BALTHASAR`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:MAGI

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `MAGI`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:WISE MEN

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `WISE MEN`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:THREE MAGI

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `THREE MAGI`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:CASPAR

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `CASPAR`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:MELCHIOR

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `MELCHIOR`) |
| régime (S / R / P / C / O) |  |
| identifiant de la portée (B) |  |
| énoncé en une phrase |  |
| ce que la clôture n'affirme pas (obligatoire) |  |
| raisons d'un O |  |
| points à soumettre à l'orchestrateur |  |
| ligne obligatoire | cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché  (X = …) |

### G.en:BALTHASAR

| champ | valeur |
|---|---|
| clé (L, Cle) | (en, `BALTHASAR`) |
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
| fr | `MAGES` | `MAGES` | `MAGES` | oui | oui |
| fr | `ROIS MAGES` | `ROIS MAGES` | `ROIS MAGES` | oui | oui |
| fr | `GASPARD` | `GASPARD` | `GASPARD` | oui | oui |
| fr | `MELCHIOR` | `MELCHIOR` | `MELCHIOR` | oui | oui |
| fr | `MELCHIORE` | `MELCHIORE` | `MELCHIORE` | oui | oui |
| fr | `BALTHAZAR` | `BALTHAZAR` | `BALTHAZAR` | oui | oui |
| fr | `BALTHASAR` | `BALTHASAR` | `BALTHASAR` | oui | oui |
| en | `MAGI` | `MAGI` | `MAGI` | oui | oui |
| en | `WISE MEN` | `WISE MEN` | `WISE MEN` | oui | oui |
| en | `THREE MAGI` | `THREE MAGI` | `THREE MAGI` | oui | oui |
| en | `CASPAR` | `CASPAR` | `CASPAR` | oui | oui |
| en | `MELCHIOR` | `MELCHIOR` | `MELCHIOR` | oui | oui |
| en | `BALTHASAR` | `BALTHASAR` | `BALTHASAR` | oui | oui |

**A1.b Formes lues dans les mots clés d'Iconclass des notations candidates** (mots clés « Nom (St) » ; seules sont gardées celles dont la clé v1 ou v2 est une clé de la famille ou figure dans une liste de noms candidate)

_Aucune forme à signaler._

**A1.c Variantes graphiques dérivées mécaniquement des clés retenues** (essai, **sans valeur d'attestation** : ce ne sont pas des formes relevées dans une source ; elles montrent seulement ce que chaque clé replie)

| langue | clé relevée | variante essayée | forme essayée | clé v1 | v1 rejoint la clé relevée | clé v2 | v2 rejoint la v2 de la clé relevée |
|---|---|---|---|---|---|---|---|
| fr | `MAGES` | minuscules sauf initiale | `Mages` | `MAGES` | oui | `MAGES` | oui |
| fr | `ROIS MAGES` | traits d'union à la place des espaces | `ROIS-MAGES` | `ROIS-MAGES` | **non** | `ROIS MAGES` | oui |
| fr | `GASPARD` | minuscules sauf initiale | `Gaspard` | `GASPARD` | oui | `GASPARD` | oui |
| fr | `MELCHIOR` | minuscules sauf initiale | `Melchior` | `MELCHIOR` | oui | `MELCHIOR` | oui |
| fr | `MELCHIORE` | minuscules sauf initiale | `Melchiore` | `MELCHIORE` | oui | `MELCHIORE` | oui |
| fr | `BALTHAZAR` | minuscules sauf initiale | `Balthazar` | `BALTHAZAR` | oui | `BALTHAZAR` | oui |
| fr | `BALTHASAR` | minuscules sauf initiale | `Balthasar` | `BALTHASAR` | oui | `BALTHASAR` | oui |
| en | `MAGI` | minuscules sauf initiale | `Magi` | `MAGI` | oui | `MAGI` | oui |
| en | `WISE MEN` | traits d'union à la place des espaces | `WISE-MEN` | `WISE-MEN` | **non** | `WISE MEN` | oui |
| en | `THREE MAGI` | traits d'union à la place des espaces | `THREE-MAGI` | `THREE-MAGI` | **non** | `THREE MAGI` | oui |
| en | `CASPAR` | minuscules sauf initiale | `Caspar` | `CASPAR` | oui | `CASPAR` | oui |
| en | `MELCHIOR` | minuscules sauf initiale | `Melchior` | `MELCHIOR` | oui | `MELCHIOR` | oui |
| en | `BALTHASAR` | minuscules sauf initiale | `Balthasar` | `BALTHASAR` | oui | `BALTHASAR` | oui |

**A1.d Clés de la même langue qui se confondent en v2 avec une clé retenue** (base et corpus lu)

_Aucune : aucune autre clé de la base ni du corpus lu ne se confond avec une clé retenue en v2._

Les orthographes d'un même nom que ni v1 ni v2 ne rapprochent (par exemple deux graphies d'un prénom) ne sont pas des variantes de clé : si le relecteur les tient pour un même individu, c'est un **alias** du champ E, à déclarer avec sa source.

## Annexe 2. Clés voisines, non retenues

Clés contenant un mot de la famille (ou, pour les clés génériques, clés données par la compilation aux scènes de la famille), relevées dans la base et dans le corpus lu. **Elles ne sont pas retenues** : le relecteur dit en H s'il faut les ajouter. Aucun motif d'exclusion n'est avancé ici.

| langue | clé | présente dans | notations | S | N | individu | textes | institutions | notations ou bases (3 premières) |
|---|---|---|---|---|---|---|---|---|---|
| en | `ANTIOCHUS IV EPIPHANES` | base | 4 | 4 | 4 | 0 | 0 | 0 | `71Z322`, `71Z33`, `71Z36` … |
| en | `BUDDHIST TEN KINGS` | corpus | 0 | 0 | 0 | 0 | 5 | 1 |  |
| en | `CASPAR DAVID FRIEDRICH` | corpus | 0 | 0 | 0 | 0 | 4 | 2 |  |
| en | `CASPAR NETSCHER` | corpus | 0 | 0 | 0 | 0 | 1 | 1 |  |
| en | `EPIPHANY` | corpus | 0 | 0 | 0 | 0 | 1 | 1 |  |
| en | `FOUR HEAVENLY KINGS` | corpus | 0 | 0 | 0 | 0 | 1 | 1 |  |
| en | `IV EPIPHANES` | base | 2 | 2 | 2 | 0 | 0 | 0 | `71Z11`, `98B(LAENAS, C.P.)` |
| en | `JASPER JOHNS` | corpus | 0 | 0 | 0 | 0 | 2 | 1 |  |
| en | `JOHANN KASPAR LAVATER` | corpus | 0 | 0 | 0 | 0 | 2 | 1 |  |
| en | `KINGS` | corpus | 0 | 0 | 0 | 0 | 5 | 1 |  |
| en | `MAGI FOLLOW` | corpus | 0 | 0 | 0 | 0 | 1 | 1 |  |
| en | `MAGO` | base | 13 | 13 | 13 | 0 | 0 | 0 | `98B(MAGO)` |
| en | `NEGRO MAGUS` | corpus | 0 | 0 | 0 | 0 | 1 | 1 |  |
| en | `SIMON MAGUS` | base | 20 | 18 | 17 | 8 | 0 | 0 | `11I72(SIMON MAGUS)`, `73F21241`, `73F212411` … |
| fr | `EPIPHANE` | base | 7 | 7 | 7 | 0 | 0 | 0 | `71Z11`, `71Z322`, `71Z33` … |
| fr | `EPIPHANIE` | base | 1 | 1 | 1 | 0 | 0 | 0 | `43A144` |
| fr | `JAN CASPAR GEVAERTS` | corpus | 0 | 0 | 0 | 0 | 1 | 1 |  |
| fr | `MAGO` | base | 13 | 13 | 13 | 0 | 0 | 0 | `98B(MAGO)` |
| fr | `ROIS` | base+corpus | 153 | 145 | 144 | 0 | 2 | 2 | `71K21`, `71K211`, `71K2111` … |
| fr | `SIMON MAGUS` | base | 8 | 8 | 8 | 8 | 0 | 0 | `11I72(SIMON MAGUS)` |
| en | `MEN` | base+corpus | 23 | 23 | 23 | 0 | 3 | 2 | `73B5`, `73B51`, `73B511` … |

---
_Fin de la fiche P-2 v1 (générée par `construire_fiches.py`)._
