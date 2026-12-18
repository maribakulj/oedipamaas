# Chantier R, phase R1-B : ressources et formalismes de représentation narrative

> **Statut.** Étude bibliographique et de ressources, faite le 17/12/2026 par l'agent `researcher` (modèle Sonnet 5.5).
> Aucune modification du dépôt, aucune implémentation, aucune proposition d'architecture : ce document dit ce que
> chaque ressource ou formalisme *permettrait de représenter* et *quel risque il introduirait*. Les propositions
> d'architecture relèvent de R4.
>
> **Convention de lecture.**
> - **Source** : ce que dit la source (citation ou paraphrase proche). **Analyse** : ce que j'en conclus. **Incertain** :
>   ce que je n'ai pas pu établir.
> - Références : **[vérifié]** = notice vue sur une source primaire ou faisant autorité (Crossref, page de l'éditeur,
>   site officiel, fichier lu) ; la source de la vérification est donnée. **[non vérifié]** = de mémoire ou par
>   recoupement secondaire. **[lu]** = j'ai lu le texte ou un extrait. **[mesuré]** = chiffre obtenu par une commande
>   de ce document.
> - Une notice vérifiée garantit l'existence, les auteurs, l'année et le support. Elle ne garantit pas que mon
>   résumé du contenu soit exact : seuls les travaux marqués **[lu]** ont été lus.
> - Distinctions du chantier : **D1** satisfaction compositionnelle d'une description ; **D2** résolution d'une
>   désignation d'individu ; **D3** résolution d'une désignation de sujet ou de récit ; **D4** connaissances internes au
>   récit ; **D5** assertions sur la situation effectivement figurée ; **D6** assertions documentaires sur le sujet
>   déclaré de l'œuvre.
> - Risques : **RQ** connaissance non qualifiée (sans énonciateur, source, portée) ; **RF** monde fermé implicite
>   (l'absence vaut négation, l'achèvement est présumé) ; **RM** fusion du récit et du figuré ; **RT** un titre ou un
>   sujet déclaré traité comme preuve de figuration (heurte D15 et I2) ; **RL** risque de licence.
> - **Requêtes extérieures.** Toutes les requêtes web et SPARQL sont génériques (titres d'œuvres célèbres, noms de
>   vocabulaires, identifiants publics). Aucune information sur la propriétaire ni sur le projet n'a quitté la machine.
> - **Fichiers.** Brouillon : `/home/user/scratch/researcher_recits_ressources/` (scripts dans `scripts/`, pages
>   récupérées dans `web/`). Ressources téléchargées, chacune dans un dossier neuf avec `MANIFESTE.json` :
>   voir § 9.

---

## 0. Résumé

1. **Le cas pivot existe déjà dans les ressources, sous trois formes qui ne se recouvrent pas.** Getty IA a une
   notice `901000268` « Sacrifice of Isaac by Abraham (Abrahamic religion narrative) », de type *Event/Narrative*, qui
   raconte l'arrêt de la main d'Abraham. Wikidata a l'élément `Q5007906` (étiquette anglaise « Binding of Isaac »,
   française « sacrifice d'Isaac »), typé entre autres *human sacrifice*. Iconclass a l'ombrelle `71C131` « the sacrifice
   of Isaac (Genesis 22) » et des notations de phase (`71C1313` le couteau, `71C13131` la main retenue, `71C1314` le
   bélier). Aucune des trois ne dit, sous forme structurée, que l'événement nommé n'est pas accompli. Seule une note
   en texte libre (IA) ou le libellé d'une notation de phase (Iconclass) le porte.
2. **Les ressources de désignation (IA, Wikidata, Iconclass) répondent à D3, un peu à D2, peu à D4, et leurs liens
   vers l'œuvre (P921, P180, P1257, « Specific Subject ») sont des assertions documentaires (D6) qui se présentent
   comme des assertions de figuration (D5).** C'est la zone de risque principale (RM, RT).
3. **Les textes sources du domaine public sont la seule ressource qui porte D4 sans intermédiaire**, avec un système
   de référence stable au niveau du verset ou du vers (Gn 22:1-24 identique dans trois éditions mesurées ; Ovide,
   *Métam.* 1.452-567 résolu par CTS). Les chapitres d'hagiographie, eux, ne se référencent pas de façon stable
   (numérotation différente selon les éditions).
4. **Aucun formalisme étudié ne suffit seul.** CIDOC CRM sépare nommément « est à propos de » (P129, sujet principal)
   et « dépeint / représente » (P62, P138). Ce que ni lui ni LRMoo ne font : distinguer un événement accompli d'un
   événement interrompu, ou typer un récit. Les ontologies narratives (NOnt, Drammar, OntoMedia) séparent fabula,
   intrigue et narration, mais aucune ne traite l'événement nommé non accompli. La sémantique formelle de
   l'imperfectif (Dowty et suivants) donne la seule analyse de ce phénomène, au niveau de la langue.
5. **Licences à signaler sans les trancher** (détail en § 8) : Iconclass (CC0 dans le dépôt de données, ODbL sur le
   site) ; Getty (le site annonce CC0 pour les vocabulaires AAT/TGN/ULAN en décembre 2026, et l'extrait AAT du projet
   a été pris sous ODC-By ; IA n'a ni téléchargement ni licence explicite) ; KJV (lettres patentes au Royaume-Uni) ;
   Perseus (CC BY-SA 4.0) ; Fordham (« No permission is granted for commercial use »).
6. **Hors ligne.** Reproductible dès maintenant : Iconclass (copie épinglée), Bibles (3 éditions téléchargées),
   Ovide latin (Perseus), extraits Wikidata (requêtes ciblées figées). **Non reproductible aujourd'hui : Getty IA**
   (aucun vidage, interface web annoncée comme fermée en juin 2027).

---

## 1. Le cas pivot, vu dans chaque ressource (mesures M1 à M7)

| Ressource | Ce qui est dit de « Sacrifice d'Isaac » | Ce qui n'est pas dit |
|---|---|---|
| Getty IA, notice `901000268` | Type *Event/Narrative*. Nom préféré « Sacrifice of Isaac by Abraham (Abrahamic religion narrative) ». Note : « From Genesis 22, to test Abraham's faith, God ordered him to sacrifice his only child Isaac. Abraham bound Isaac, laid him on the altar, and drew his knife to kill him. At that moment, an angel appeared and held back Abraham's hand [...] ». Relations : *actor is* Abraham `901000475`, *actor is* Isaac `901000952` ; AAT : *topic is* « sacrifice (religious ceremony) ». Sources : LC `sh 85068323`, Catholic Encyclopedia 1913. | L'interruption n'est que dans la note. La relation AAT *topic is sacrifice* est correcte pour un récit, fausse si elle est lue comme « une scène de sacrifice a lieu ». |
| Wikidata `Q5007906` | `P31` : *Bible story*, *artistic theme*, *human sacrifice*. `P674` : Abraham, Isaac. `P361` : Livre de la Genèse. `P1343` : Genèse 22. `P1256` (notation Iconclass) : `71C1312`. `P5986` (IA) : `901000268`. | Aucune propriété ne porte l'issue. `P31 = human sacrifice` est une assertion de classe qui contredit le récit pour un lecteur littéral. `P1256 = 71C1312` (« préparatifs ») est une phase, pas l'ombrelle `71C131`. |
| Iconclass | `71C131` « the sacrifice of Isaac (Genesis 22) », avec `R 71C112`. Phases : `71C1311` voyage, `71C1312` préparatifs, `71C1313` « Abraham picks up the knife to kill Isaac », `71C13131` « when Abraham has his hand raised to kill Isaac, God or the hand of God restrains Abraham's hand », `71C131311` (un ange), `71C1314` bélier sacrifié « instead of Isaac », `71C1315` retour. | Le lien entre l'ombrelle et ses phases est une hiérarchie de **parties du récit**, pas une subsomption (la phase « retour à Bersabée » n'est pas un sacrifice). |
| Texte biblique | Gn 22:2 « offer him there for a burnt offering » ; 22:10 « took the knife to slay his son » ; 22:12 « Lay not thine hand upon the lad » ; 22:13 le bélier. Argument de chapitre (Challoner) : « He is stayed from the act by an angel. » | — |

**Source** : Getty IA (page lue le 17/12/2026), Wikidata (SPARQL, M4), Iconclass (copie locale, M1), textes (M6).
**Analyse** : la connaissance « l'événement nommé n'est pas accompli » n'est exploitable par règle que dans le
*texte du récit* (D4), et, de façon locale, dans le libellé des notations de phase d'Iconclass. Elle est absente des
champs structurés des trois ressources de désignation.

---

## 2. Les ressources

### 2.1 Getty Iconography Authority (IA)

**Contenu.** *Source* (flyer Getty, avril 2016 [lu]) : IA « includes named events, religious & mythological
iconography, fictional characters & places, themes from literature », « proper names of subjects referenced in art
and cultural heritage but not covered by the other Getty vocabularies (AAT = generic concepts, TGN = real places, ULAN
= real people, CONA = names of art objects and architecture) ». Facettes : *Legend, Religion, Mythology* ; *Literature
and Performing Arts* ; *Named Events* ; *Miscellaneous Allegory, Symbolism* ; *Miscellaneous Characters* ;
*Miscellaneous Legendary Places* ; *Miscellaneous Themes and Narrative*. Thésaurus avec relations hiérarchiques
(polyhiérarchie), d'équivalence et d'association ; liens vers Iconclass et les autorités de la Bibliothèque du Congrès.
Selon le diaporama de formation de P. Harpring (2019, diapositive « Choosing the Hierarchical Context (Parent) ») [lu], les relations hiérarchiques de l'IA sont « generally
instance or whole/part (rather than genus/species) ».

**Structure observée** [mesuré, M5]. Chaque notice : identifiant `9010xxxxx`, *Record Type* (observés :
*Event/Narrative*, *Character/Person*, *Literature*, *Allegory/Symbolism/Theme*, *Legendary*, *Guide*), noms multilingues
avec indicateurs (préféré, langue), note textuelle, position hiérarchique, **relations typées** (observées dans 29
notices : *actor is* 12 occurrences, *protagonist is* 4, *source is* 2, *has as focus*, *is source for*, *librettist is*), relations
AAT (*role/characteristic is*, *culture/religion is*, *topic is*), sources citées. Les relations d'IA décrivent qui agit
et d'où vient le récit. Elles ne décrivent ni les phases ni l'issue.

**Distinction IA / AAT.** *Source* : AAT = concepts génériques, IA = noms propres de sujets (flyer). *Analyse* :
l'AAT donne le *type* (« sacrifice (religious ceremony) », « martyrdom ») ; l'IA donne l'*individu narratif* (« Sacrifice
of Isaac by Abraham »). Le projet utilise déjà l'AAT (extrait sous ODC-By, manifeste du 28/11/2026). L'IA est un autre
vocabulaire, d'un autre statut d'accès (ci-dessous). L'IA relie ses récits à l'AAT par *topic is*, ce qui est le
chemin par lequel un type d'événement (*sacrifice*, *martyrdom* classé sous *deaths*) pourrait être transféré
indûment vers une figuration.

**Aveu de la ressource sur le décalage titre/événement.** *Source* (notice `901001245`) : « Martyrdom of Saint
Sebastian » : « Although he was not killed by this attempted execution, but later was beaten to death, the shooting
with arrows is the most common iconographical theme associated with Sebastian and is called his "martyrdom." » avec
*topic is martyrdom* (AAT, sous *deaths*). **Analyse** : l'autorité documente elle-même qu'un nom de sujet peut
désigner un épisode dont l'événement nommé n'a pas eu lieu. C'est un cas d'étude pour le banc.

**Accès et licence.**
- *Source* (FAQ des vocabulaires Getty, consultée le 17/12/2026) : « Due to shifts in Getty's infrastructure and
  strategic roadmap, the Cultural Objects Name Authority (CONA) and the Getty Iconography Authority (IA) web
  interfaces will sunset in June 2027. We intend to preserve both datasets and make them available to the public.
  Plans for future access are still being assessed. »
- *Source* (même FAQ) : en 2026, AAT, TGN et ULAN ont migré vers une plateforme Linked Art (JSON-LD ; SKOS RDF pour
  l'AAT) ; « Application of CC0 designation to Getty Vocabularies data. The CC0 designation supersedes the previous
  ODC-By license ». Les tables relationnelles et les téléchargements XML sont retirés.
- *Source* (documentation de l'API, « Last updated: 2026-12-03 ») : « This dataset is available under CC0 » ; les
  téléchargements annoncés concernent « AAT, TGN, ULAN » ; « Data Downloads (In Progress) ».
- **[mesuré, M5]** `https://data.getty.edu/vocab/ia/901000268` et `.../cona/700002034` répondent HTTP 404 « Record Not
  Found » ; `https://data.getty.edu/vocab/aat/300033973` répond 200. L'IA n'est donc **pas** dans la nouvelle API.
  Les notices IA restent consultables en HTML sur l'ancienne interface CONA (`CONAIconographyRecord.aspx?iconid=...`).
- **Incertain** : aucune licence explicite n'est attachée à l'IA. Le flyer de 2016 cite ODC-By pour AAT, TGN, ULAN
  seulement et dit « Consult AAT, TGN, ULAN, and CONA free of charge on the Getty Web site ». La CC0 de 2026 est
  énoncée pour les « Getty Vocabularies » dans le cadre de la migration AAT/TGN/ULAN. **Je ne tranche pas** si elle
  couvre l'IA (§ 8, L2). Le diaporama de formation porte la mention « For educational purposes only. Do not
  distribute » : je ne l'ai pas copié dans `donnees` et il ne doit pas servir de source de données.

**Usage hors ligne reproductible.** *Analyse* : **non établi aujourd'hui.** Pas de vidage, pas de licence explicite,
fermeture annoncée de l'interface. Un moissonnage des pages HTML contournerait l'absence de licence : je ne le
recommande pas, et mon échantillon (M5, 69 identifiants) sert à mesurer, pas à constituer une copie. Voie propre :
(a) suivre l'annonce de Getty sur l'accès futur ; (b) en attendant, n'utiliser de l'IA que les **identifiants**
(`P5986` de Wikidata, 1081 correspondances, CC0) pour des alignements.

**Taille** [mesuré, estimation grossière, M5]. Sur 69 identifiants distincts sondés, 42 notices existent : 27 sur
41 identifiants consécutifs de `901000250` à `901000290`, 12 sur 15 sondages espacés jusqu'à `901002500`, 0 sur 10
sondages de `901003000` à `901100000`. Ordre de grandeur : un à deux milliers de notices (la densité de 27/41 appliquée à
`901000001`-`901002500` donnerait environ 1 600). **Incertain** (échantillon non aléatoire, erreurs HTTP 500/400 reproductibles que
j'interprète comme des identifiants inexistants).

**Distinctions couvertes.** D3 (noms, variantes multilingues, hiérarchie des récits) ; D2 en partie (personnages :
Abraham `901000475`) ; D4 en texte libre seulement ; D6 (la ressource est conçue pour l'indexation du « Specific
Subject » d'une œuvre, avec les types d'indexation *ofness / aboutness / isness* de Panofsky et de FRSAD d'après le
diaporama) ; D1 et D5 : non.

**Risques.** RM (le champ « sujet spécifique » d'une œuvre contient un récit ; la note du récit raconte l'issue) ;
RT ; RQ si la note est exploitée comme fait ; RL (accès et licence).

### 2.2 Wikidata

**Licence.** *Source* (`Wikidata:Licensing`, consultée le 17/12/2026) : « All structured data (i.e. the main,
Property, Lexeme, and EntitySchema namespaces) is released into the public domain under Creative Commons Zero. Text in
other namespaces is copyrighted and available under the Creative Commons Attribution-ShareAlike 4.0 License. »

**Propriétés pertinentes** [lu : descriptions interrogées par SPARQL, M4] :

| Propriété | Libellé et description (extraits) | Rôle ici |
|---|---|---|
| `P180` depicts | « entity visually depicted in an image, literarily described in a work, or otherwise incorporated into an audiovisual or other medium; see also P921 » | D5 déclaré (voir fiabilité) |
| `P921` main subject | « primary topic of a work or act of communication » ; instructions : « Should not be confused with genre (P136) » | D6 |
| `P136` genre | « Use main subject (P921) to relate creative works to their topic » | exclut le sujet |
| `P1299` depicted by | inverse de `P180` | D5/D6 depuis le sujet |
| `P1257` depicts Iconclass notation | « Iconclass code depicted in an artwork » ; déclarée sous-propriété de `P180` (`P1647`) | D5 déclaré, via Iconclass |
| `P1256` Iconclass notation | « code that corresponds with an artistic theme or concept » | D3 (alignement) |
| `P5986` Getty Iconography Authority ID | identifiant IA | D3 (alignement) |
| `P674` characters | personnages d'une œuvre | D2, D4 |
| `P5800` narrative role | rôle narratif d'un personnage, qualificateur de `P674` | D4 |
| `P1441` present in work | entité fictive présente dans une œuvre | D2/D4 |
| `P1080` from narrative universe | entité fictive dans un univers narratif | D4 |
| `P6962` narrative motif | unité thématique d'un récit | D4 |
| `P144` based on | œuvre servant de base | liens d'adaptation |
| `P4969` derivative work | œuvre dérivée | variantes (par œuvre) |
| `P179` part of the series ; `P155`/`P156` follows/followed by | série ; qualificateurs d'ordre | ordre des épisodes |
| `P361`/`P527` part of / has part | méréologie | épisode dans un livre |
| `P1343` described by source | « work where this item is described » | provenance du récit |
| `P1382` partially coincident with | recouvrement partiel (Binding of Ishmael) | variantes |
| `P5102` nature of statement ; `P1480` sourcing circumstances ; `P3831` object has role ; `P518` applies to part ; `P5961` depicted part | qualificateurs | qualification possible, rarement employée |

**Comment Wikidata distingue sujet déclaré et contenu figuré.** *Source* : par deux propriétés, `P921` (sujet
principal) et `P180` (« depicts »), dont chacune renvoie à l'autre en « see also » et que les descriptions ne séparent
pas par une règle de décision. *Analyse* : la distinction est une **convention d'usage**, pas une sémantique. Les
mesures suivantes [mesuré, M4, requête `q8`] la montrent :

| Élément narratif | œuvres liées par `P921` ou `P180` | avec `P921` | avec `P180` | avec les deux |
|---|---|---|---|---|
| Binding of Isaac `Q5007906` | 233 | 217 | 39 | 23 |
| Judith et Holopherne `Q13077250` | 343 | 339 | 33 | 29 |
| Martyre de saint Sébastien `Q65508996` | 365 | 359 | 18 | 12 |
| Sacrifice d'Iphigénie `Q26709674` | 40 | 38 | 11 | 9 |
| Apollon et Daphné `Q14376066` | 58 | 58 | 5 | 5 |
| Orphée et Eurydice `Q7103994` | 33 | 32 | 7 | 6 |
| Jonas et la baleine `Q61611345` | 11 | 8 | 7 | 4 |

Un récit est presque toujours relié par `P921`, donc comme **sujet déclaré** ; `P180` y est minoritaire. Pour une
œuvre précise (Caravaggio, `Q2284829`), `P180` liste à la fois des individus (Abraham, Isaac), des types
(*sacrifice*, *knife*, *angel*, *ram*, *mountain*) **et le récit lui-même** (`Q5007906`) : les niveaux D2, D3 et D5 sont
mélangés dans une même propriété. `P180` y contient *sacrifice* alors que la scène figure l'arrêt du sacrifice.
`P1257` (notations Iconclass de l'œuvre) distingue mieux la phase : pour les 217 œuvres à `P921 = Q5007906`, 144
n'ont aucune notation `71C131*`, 73 ont au moins une ; parmi les notations, `71C131311` (l'ange retient la main) est la
plus fréquente (42 œuvres), devant `71C13131` (10), `71C1313` (8), `71C131` (6), `71C1311` (6), `71C1314` (4).
**Analyse** : quand une œuvre est cataloguée avec une notation de phase, le contenu figuré est mieux documenté que par
le sujet déclaré, mais cela concerne un tiers des œuvres de l'échantillon.

**Fiabilité.** *Analyse* (mesures, pas de comparaison à un étalon) : (i) hétérogénéité du typage `P31` des récits :
les sept éléments ont sept combinaisons de classes `P31` différentes (parmi : *Bible story*, *Hebrew Bible episode*, *episode in Greek mythology*,
*martyrdom*, *human sacrifice*, *fictional duo*, *couple of mythological Greek characters*, *artistic theme*) ;
(ii) `P31 = human sacrifice` sur `Q5007906` et sur `Q26709674` (Iphigénie), `P31 = martyrdom` sur le récit de
Sébastien : des classes d'événement accompli attribuées à des épisodes à issue non accomplie (Isaac, Sébastien) ou
variable (Iphigénie) ; (iii) granularité Iconclass : `Q5007906 P1256 = 71C1312` (phase) et non `71C131` (ombrelle) ;
(iv) collision de titres : les cinq libellés « Sacrifice of Isaac », « Binding of Isaac », « Le Sacrifice d'Isaac »,
« Sacrifice d'Isaac », « Sacrifice of Isaac by Abraham » désignent **70 éléments distincts**, dont 52 peintures, 8
sculptures, 2 pages d'homonymie, et **un seul** élément de récit (`Q5007906`, où « Sacrifice of Isaac » n'est qu'un
alias anglais et « sacrifice d'Isaac » l'étiquette française) [mesuré, q1, q15]. **Incertain** : aucune estimation
d'exactitude au sens strict (pas d'étalon) ; ces mesures ne montrent que des écarts de modélisation.

**Ce qui manque.** Aucune propriété pour l'issue, pour la phase d'un épisode, pour un événement interrompu. Les
propriétés narratives (`P674`, `P5800`, `P6962`, `P1441`) sont éparses et relèvent de l'œuvre littéraire, pas de
l'épisode.

**Vidages hors ligne.** *Source* (en-têtes HTTP, 17/12/2026) : `latest-all.json.bz2` 104 412 760 500 octets (≈ 104 Go),
`latest-truthy.nt.bz2` 43 852 175 972 octets (≈ 44 Go) ; instantanés datés dans
`https://dumps.wikimedia.org/wikidatawiki/entities/` (le dernier : `20261216/`). Hors de portée pour cette étude
(consigne) et inutile : le périmètre utile est petit. **[mesuré]** `P5986` : 1081 éléments ; `P1256` : 4110 ; les deux :
260 ; `P1257` : 65 873 éléments (245 250 déclarations) ; `P31 = Bible story` : 194 ; `P31 = artistic theme` : 992.
Voie reproductible : extraire par SPARQL les éléments à `P1256`, `P5986`, `P31 ∈ {Bible story, artistic theme, …}` et
leurs voisins, enregistrer les `lastrevid` ; `Special:EntityData/Qxxx.json?revision=<lastrevid>` renvoie un contenu
identique à la version courante pour la même révision [mesuré, `ed.json`]. L'extraction **gèle** un instantané daté ;
elle ne rend pas Wikidata stable.

**Distinctions couvertes.** D3 (éléments « thème artistique »), D2 (individus : Abraham `Q9181`), D4 faiblement (`P674`,
`P361`, `P1343`), D5 et D6 (`P180`, `P921`, `P1257`, mélangés). D1 : non.

**Risques.** RM (même propriété pour récit, type et individu) ; RT (`P921` est un sujet déclaré) ; RQ (déclarations
peu qualifiées : `P5102`/`P1480` rarement employés, **non mesuré**) ; RF (une absence de `P180` ne dit rien).

### 2.3 Iconclass

**Licence et version.** La copie locale `/home/user/donnees/ressources/iconclass/` est épinglée au commit
`0595358b0e6e1635f254124ca37db49091102614` (HEAD distant du 28/11/2026), avec empreintes SHA-256 dans
`MANIFESTE.json`. *Source* : le fichier `LICENSE` du dépôt de données est le texte de CC0 1.0 Universal. *Source* (page
`https://iconclass.org/help/license`, consultée le 17/12/2026) : « ICONCLASS is made available under the Open
Database License: http://opendatacommons.org/licenses/odbl/1.0/. Any rights in individual contents of the database
are licensed under the Database Contents License ». **Les deux énoncés diffèrent : signalé en § 8 (L1), non tranché.**
Citation demandée par le README : H. van de Waal, *Iconclass, an iconographic classification system*, Amsterdam,
1972-1985, édition en ligne E. Posthumus et J.P.J. Brandhorst, 2024 [vérifié : README local].

**Format** [lu, copie locale]. `notations.txt` : blocs séparés par `$`. Champs `N` (notation), `K` (clé applicable),
`C` (enfants ; valeurs répétées après `;`), `R` (renvoi « voir aussi »), `T` (un cas). Comptes [M1] : 40 717
notations ; 14 263 `C` ; 4 114 `R` ; 40 700 `K`. Textes : `txt/{en,fr}/txt_*.txt`, lignes `notation|libellé` (EN 40 712
entrées, FR 40 689, 40 687 communes). Mots-clés : `kw/fr/` seulement (pas de `kw/en` dans la copie) ; `kw_fr_refs.txt` :
renvois entre mots-clés. 
**Clés et noms entre parenthèses.** *Source* (README local) : les « keys » (sous-arbres activables, ex. `7k` pour la
Bible : `7k0` variante, `7k1` Trinité, `7k3` anges, `7k4` démons, `7k5` donateurs) multiplient les nœuds au-delà du
million ; les « bracketed text » `11H(...)` sont des emplacements à remplir par un nom de saint. *Source* (page LOD) :
une notation à clé s'écrit `25F23(+46)` et le `+` doit être encodé en `%2B`. **[mesuré]** 18 233 clés de `txt` contiennent
des parenthèses. **Analyse** : l'identification d'un *individu* en Iconclass passe par une ouverture (`(NAME)`) et non par
une autorité fermée : `11I62(ABRAHAM)` existe (« Abraham (not in biblical context); possible attribute: knife »),
`11I62(ISAAC)` n'est pas dans l'inventaire. L'entrée d'Abraham rattache l'attribut *couteau* à Gn 22 : c'est un
indice d'identification par attribut (D2, abductif), pas un fait.

**Gn 22 et cinq autres épisodes** [lu, copie locale, citations exactes ; EN | FR]

| Récit | Notation | Libellé EN | Libellé FR |
|---|---|---|---|
| Gn 22 ombrelle | `71C131` | the sacrifice of Isaac (Genesis 22) | le sacrifice d'Isaac (Genèse 22) |
| phase : couteau levé | `71C1313` | Abraham picks up the knife to kill Isaac | Abraham prend le couteau pour tuer Isaac |
| phase : interruption | `71C13131` | when Abraham has his hand raised to kill Isaac, God or the hand of God restrains Abraham's hand | quand Abraham lève la main pour tuer Isaac, Dieu, ou la main de Dieu, le retient |
| phase : ange | `71C131311` | … an angel restrains Abraham's hand | … un ange le retient |
| phase : substitution | `71C1314` | a ram caught in a thicket is sacrificed instead of Isaac | un bélier pris dans un fourré est sacrifié à la place d'Isaac |
| Iphigénie | `94D132` ; `94D1321` | the sacrifice of Iphigenia ; Iphigenia is saved by Diana, who puts a stag (hind) in her place | le sacrifice d'Iphigénie ; Diane sauve Iphigénie en lui substituant une biche (ou un cerf) |
| Judith | `71U4272` ; `71U4273` ; `71U42731` | Judith prays before killing Holofernes ; Holofernes beheaded by Judith with his own sword… ; Judith with Holofernes' head and the sword | Judith prie avant de tuer Holopherne ; Holopherne est décapité… ; Judith avec la tête et l'épée d'Holopherne |
| Jonas | `71V1341` ; `71V22` | Jonah is swallowed by a great fish… ; after a three-day sojourn in the belly of the monster Jonah is cast on dry land… | Jonas est englouti… ; … est rejeté sur terre ferme… |
| Orphée | `94O2122` ; `94O2123` | when leaving the underworld, Orpheus looks back and loses Eurydice for ever ; Orpheus attempts to follow Eurydice but is refused admission into Hades | … se retourne et perd à jamais Eurydice ; Orphée tente de suivre Eurydice mais est empêché d'entrer aux Enfers |
| Daphné | `92B325` (`R 97AA1`) ; `97AA1` | Apollo pursuing the nymph Daphne (as yet not metamorphosed) ; Daphne changed into a laurel-tree… (Ovid, Metamorphoses I 548) | Apollon poursuit la nymphe Daphné (avant sa métamorphose) |
| Sébastien | `11H(SEBASTIAN)62` ; `…63` ; `…68` | St. Sebastian, tied to a tree or a pillar, is pierced by arrows ; … is nursed by the widow Irene, who removes the arrows ; … is scourged or clubbed to death | St Sébastien, lié à un arbre ou un pilier, est percé de flèches ; la veuve Irène soigne… ; … est fouetté ou bâtonné à mort |

**Ce que montre Iconclass, source et analyse.**
- *Source* : les épisodes sont découpés en **phases** qui séparent l'avant, l'événement, l'interruption et l'après
  (`71U4272`/`71U4273`/`71U42731` ; `71C1313`/`71C13131`/`71C1314`). Des qualificatifs explicites existent : « (as yet not
  metamorphosed) », « instead of », « attempts … but is refused », « saved by ».
- *Analyse* : les notations sont des **types de situation figurée** (ce que l'image montre à ce moment), pas des noms
  de récit. L'ombrelle `71C131` est un titre ; ses enfants sont des définitions de scène. C'est ce qui permet à D1/D5
  (les définitions iconographiques du moteur) de s'appuyer dessus, et c'est aussi ce qui rend l'ombrelle dangereuse.
- *Analyse* : la hiérarchie est **partie-tout du récit**, pas genre-espèce. `71C1315` « le retour à Bersabée » est un
  enfant de `71C131` « le sacrifice d'Isaac ». Une règle de subsomption sur cette hiérarchie classerait le retour
  comme un sacrifice. Le diaporama d'IA le dit aussi de l'IA (instance ou partie-tout, pas genre-espèce).
- *Source* : `71C131` a `R 71C112` (« Abraham communicating with God (in general) »). **Incertain** : le README local ne
  définit pas `R` ; je le lis comme « voir aussi » d'après les données.
- **[mesuré, M1]** Marqueurs lexicaux de non-accomplissement dans les 40 712 libellés EN (indicateur, non mesure de
  rappel ; aucune validation manuelle exhaustive) : « about to » 16 ; « attempt » 28 ; « try/tries/trying to » 83 ;
  « prevent » 21 ; « restrain » 9 ; « instead of / in place of » 23 ; « saved/rescued » 32 ; « as yet not » 8 (tous en
  section 9, mythologie) ; « threaten » 20 ; « intends/plans/decides to » 10. Répartition par section : majoritairement 7
  (Bible) et 9 (mythologie). Précision partielle : sur les trois exemples relus de « prevent », deux sont de vraies
  interruptions (`11H(NICHOLAS)54`, `11HH(MARY OF EGYPT)31`), un est un but (`11H(NICHOLAS)41`) ; sur les « instead of »
  (`11H(BONAVENTURA)681`, `11H(PANTALEON)68`) ce sont des substitutions, pas des interruptions.
- **[mesuré, M1]** 6013 notations en 71/72/73 ; 821 libellés EN de 71/73 (sur 6010) citent une référence biblique
  entre parenthèses (« (Genesis 22) »). Les autres ne portent pas de référence.

**Hors ligne.** Reproductible : copie locale épinglée, empreintes. Limites : pas de `kw/en` ; les notations à clés
sont générées (non listées) ; la version n'est pas datée par le projet Iconclass lui-même (commit).

**Distinctions couvertes.** D3 (ombrelles), D5 (notations de phase : *classification* de scènes figurables), D4
localement (le libellé de phase est un fragment du récit), D2 partiellement (`(NAME)`, attributs), D1 (les
définitions de notations sont la cible des descriptions). D6 : seulement par l'usage externe (un catalogueur assigne
une notation à une œuvre).

**Risques.** RM (une notation d'ombrelle lue comme figuration ; la phase est l'unité de figuration) ; RQ ; RT (assignation
d'une notation par un catalogueur ≠ preuve) ; RF (« Isaac » absent de l'inventaire n'est pas « Isaac absent ») ; RL
(§ 8, L1).

### 2.4 Textes sources du domaine public

**Éditions retenues, téléchargées et mesurées (M6).**

| Édition | Source | Licence, texte cité | Hors ligne |
|---|---|---|---|
| Louis Segond 1910, USFM | `https://ebible.org/Scriptures/fraLSG_usfm.zip` (mis à jour le 07/12/2026) | « Cette Bible est dans le domaine public. Il n'est pas protégé par copyright. This Bible is in the Public Domain. It is not copyrighted. » (page `find/details.php?id=fraLSG`) | `donnees/ressources/bible_segond1910_ebible/` + SHA-256 |
| KJV, Cambridge Paragraph Bible, USFM | `https://ebible.org/Scriptures/engkjvcpb_usfm.zip` | « Public Domain » ; « Letters patent issued by King James with no expiration date means that to print this translation in the United Kingdom [...] you need permission [...] This royal decree has no effect outside of the UK, where this work is firmly in the Public Domain. » | `.../bible_kjv_cambridge_paragraph_ebible/` |
| Douay-Rheims (révision Challoner), Gutenberg #1581 | `https://www.gutenberg.org/cache/epub/1581/pg1581.txt` | « Copyright : Public domain in the USA. » (ne dit rien hors États-Unis) ; licence Project Gutenberg en en-tête | `.../bible_douay_rheims_gutenberg1581/` |
| Ovide, *Métamorphoses*, latin (Magnus 1892), TEI | `PerseusDL/canonical-latinLit`, `phi0959.phi006.perseus-lat2.xml` | « Unless otherwise indicated, all contents of this repository are licensed under a Creative Commons Attribution-ShareAlike 4.0 International License » ; « Materials within the Perseus DL have varying copyright status » | `.../ovide_metamorphoses_perseus_latin/` (branche non épinglée) |

Traductions d'Ovide dans le même dépôt (`__cts__.xml`) : Brookes More (Boston, 1922) et Arthur Golding (Londres,
1567), à examiner séparément pour la licence. Non téléchargées.

**Légende dorée.** *Source* : traductions françaises numérisées par Wikisource : Roze (1902, 3 tomes) et Wyzewa (1910) ;
Wyzewa (1862-1917) est sur Gutenberg `#69917` (« Public domain in the USA ») ; Wikisource indique « Statut des droits
d'auteur : domaine public » pour l'œuvre ; le texte des pages Wikisource est sous CC BY-SA. Anglais : Fordham,
« Medieval Sourcebook », fondé sur l'édition *Temple Classics* de 1900 (Caxton, éd. F. S. Ellis), avec le texte :
« Unless otherwise indicated the specific electronic form of the document is copyright. [...] No permission is granted for
commercial use. © Paul Halsall, September 2000 ». **Non téléchargées** (hors périmètre mesurable, et la licence de la forme
électronique est restrictive pour Fordham). Latin : édition Graesse (1846) : **[non vérifié]**.

**Référencement stable d'un épisode** [mesuré, M6].
- Bible : Gn 22 a **24 versets dans les trois éditions** (LSG1910, KJV-CPB, Douay-Rheims) ; les versets 10, 12 et 13
  correspondent (couteau, main retenue, bélier). L'épisode « ligature d'Isaac » est donc adressable par
  `Gn 22:1-19` (fin du récit au v. 19, retour à Bersabée ; les v. 20-24 sont la généalogie de Nahor, que
  `71C13151` code à part). **Incertain** : la numérotation diffère entre traditions pour d'autres livres (Psaumes,
  Daniel, deutérocanoniques), que je n'ai pas mesuré. Standard d'adressage : OSIS (`Gen.22.1`) et USFM ; **la licence de la
  spécification OSIS n'est pas établie** (le wiki CrossWire indique GNU FDL 1.3 pour son propre contenu, pas pour le
  schéma) ; USFM est maintenu par `usfm-bible` (page de documentation lue, licence non lue).
- Douay-Rheims fournit en plus un **argument de chapitre** : « The faith and obedience of Abraham is proved in his
  readiness to sacrifice his son Isaac. He is stayed from the act by an angel. Former promises are renewed to him. »
  *Analyse* : c'est de la paratextualité (commentaire de Challoner), à marquer comme telle.
- Ovide : références CTS `urn:cts:latinLit:phi0959.phi006.perseus-lat2:livre.vers` ; `1.452` « Primus amor Phoebi Daphne
  Peneia, quem non » ; `1.567` « adnuit utque caput visa est agitasse cacumen » ; 15 livres [mesuré, `ovid_cts.py`].
  Note : Iconclass cite « Ovid, Metamorphoses I 548 » pour `97AA1` : la citation d'Iconclass est un point dans le
  passage 1.452-567.
- Hagiographie : *Source* (recherche et page Fordham) : saint Sébastien est le chapitre « 104 » chez Caxton/Ellis, « 23 »
  dans la table de Ryan (1993). **Analyse** : la numérotation d'un épisode hagiographique est **propre à l'édition** ;
  une référence stable doit citer l'édition (traduction, éditeur, année) et le chapitre ou le folio, pas le seul
  nom du saint. **[non vérifié]** : la numérotation de Graesse.

**Ressource connexe repérée** : *Theographic Bible Metadata* (viz.bible, Robert Rouse). *Source* (pages
`viz.bible/bible-data/` et `theographic.netlify.app/about`, 17/12/2026) : tous les versets de la KJV reliés aux personnes,
lieux et événements ; 3067 individus, 1274 lieux, **450 événements** (de la Création aux Actes) « with dates, duration,
predecessors, participants, locations, and verses » ; licence « CC BY-SA 4.0 » ; code GPL v3. **Analyse** : donne
D4 structuré (participants et versets d'un événement) hors ligne, au prix du partage dans les mêmes conditions. Un
résultat de recherche secondaire avait suggéré CC BY 4.0 ; les deux pages lues indiquent CC BY-SA 4.0. **Non téléchargée.**

**Distinctions couvertes.** D4 (texte du récit, au verset près) ; D3 comme **ancre de référence** (un récit est
`Gn 22:1-19`) ; D2 par les noms du texte. D5, D6 : non.

**Risques.** RQ (une édition précise, des variantes de récit non marquées : Wikidata rapproche `Q5007906` de « Binding of
Ishmael » par `P1382` ; que les traditions juive, chrétienne et musulmane racontent l'épisode différemment est de ma
connaissance, **non vérifié**) ; RF (un texte ne dit pas tout : l'absence de l'âne dans un verset ne l'enlève pas du récit) ; RL (SA, NC,
Royaume-Uni).

---

## 3. Les formalismes

*Rappel.* `docs/ETAT_DE_L_ART_SEMANTIQUE.md` couvre déjà CIDOC CRM (§ 10.1), Panofsky/ICON (§ 10.2), la sémantique de la
dépiction (§ 9.3), SEM/LODE (§ 12.2), le calcul des événements et des situations (§ 12.4). Je n'y reviens que pour ce
qui concerne la séparation récit / œuvre / sujet déclaré / situation figurée, et je vérifie ce qui n'y était pas.

### 3.1 CIDOC CRM 7.1.3, LRMoo 1.0, FRBRoo

- **Version et licence.** *Source* (page des versions, 17/12/2026) : la 7.1.3 (février 2024) porte le statut « Official
  (ISO Correspondence) » ; la 7.2.4 à la 7.4 (août 2026) sont « Draft ». La page de titre du PDF 7.1.3 porte « CC BY 4.0 »
  [lu]. LRMoo 1.0 (approuvé en avril 2024, aligné sur la 7.1.3) porte aussi « CC BY 4.0 » en page de titre [lu].
- **Séparation.** *Source* [lu, PDF 7.1.3] : `P67 refers to` (E89 → E1) a pour sous-propriétés `P129 is about` et
  `P138 represents` ; la note de `P129` : « it describes the primary subject or subjects of an instance of E89
  Propositional Object », par différence avec `P67`. `P62 depicts` (E24 → E1) et `P138` (E36 → E1) sont les relations de
  figuration, avec `P62.1`/`P138.1` *mode of depiction/representation*. LRMoo 1.0 : `LRM-R12 Work has as subject Res`
  est rendu par `P129 is about` ; `Res` = `E1 CRM Entity` (« any entity in the universe of discourse »).
- **Analyse.** CIDOC CRM sépare **au niveau des propriétés** le sujet principal (`P129`, D6) et la figuration (`P62`,
  `P138`, D5). C'est la séparation la plus nette de toutes les ressources. Il ne distingue pas événement accompli et
  événement interrompu, n'a pas de classe « récit-épisode » (on peut utiliser E89 pour un récit comme objet
  propositionnel, ou E5 pour un événement), et `P62` reste extensionnel (note du dépôt : § 9.3). LRMoo sépare Œuvre,
  Expression, Manifestation, Item (F1, F2, F3, F5) : un récit biblique serait une F1 *Work*, un texte donné une F2
  *Expression*, mais le récit comme *contenu raconté* n'a pas de classe propre. FRBRoo 2.4 est le prédécesseur (2015).
- **Risques.** RQ (aucune qualification d'énonciateur sans E13 *Attribute Assignment*, que le modèle fournit mais
  n'impose pas) ; RM (si le récit est modélisé en E1 *dépeint* par `P62`, la figuration est affirmée) ; RF.

### 3.2 Linked Art 1.0 (le profil CRM utilisé par Getty depuis 2026)

*Source* (documentation, consultée le 17/12/2026) : page « Objects: Aboutness » avec les sections *Depiction*,
*Depictions of Unidentified Instances*, *Subject* ; liens de recherche distincts `workAbout…` et `workRepresents…`.
Licence de la documentation : « Published under the CC BY 4.0 license ». **Analyse** : Linked Art garde la distinction
« à propos de / représente » du CRM. **Incertain** : je n'ai pas lu le détail du modèle de *Depiction*.

### 3.3 OntoMedia

*Source* [notice vérifiée par la page du dépôt de l'Université d'Oxford, texte non lu : le PDF Southampton est
derrière une protection anti-robot (Anubis), que je n'ai pas contournée] : Lawrence, Tuffield, Jewell, Prugel-Bennett,
Millard, Nixon, schraefel, Shadbolt (2005), « OntoMedia : creating an ontology for marking up the contents of
heterogeneous media ». Un résumé d'un moteur de recherche indique : cœur générique et ontologies d'extension,
éléments narratifs et événements rapportés à une ou plusieurs lignes du temps *portrayed in the media item*, proche
du CRM pour le contenu fictionnel. **Analyse** : l'idée utile est de séparer le support (média) du contenu raconté.
**Incertain** : licence de l'ontologie, traitement des événements non accomplis ; je n'ai pas pu lire l'article.

### 3.4 Simple Event Model (SEM) et LODE

*Source* [vérifié : Crossref] : van Hage et al. (2011), SEM ; Shaw, Troncy, Hardman (2009), LODE. *Source* (page de
spécification de SEM lue) : classes `Event`, `Actor`, `Place`, `Time` ; propriétés `hasActor`, `hasSubEvent`,
`eventType` ; **`sem:accordingTo` avec la classe `Authority`** pour attribuer une assertion à une autorité. **Analyse** :
SEM est le seul de la famille événementielle à avoir un mécanisme de point de vue natif (utile pour RQ), mais il ne
sépare pas fabula et figuration, et ne dit rien de l'aboutissement d'un événement. **Incertain** : la page de SEM lue ne
porte aucune licence.

### 3.5 Ontologies narratives : NOnt, Drammar, NarrativeML

- **Narrative Ontology (NOnt)** existe. *Source* [vérifié : Crossref] : Meghini, Bartalesi, Metilli (2021), « Representing
  narratives in digital libraries: The narrative ontology », *Semantic Web* 12(2), p. 241-264, DOI 10.3233/SW-200421.
  Thèse de D. Metilli (Pise, cycle XXXIII, ~2021) lue en partie [lu : §§ 4, 5.5] : un récit comprend une **fabula** (réseau
  d'événements en ordre chronologique), une intrigue et une **narration** ; trois dimensions des événements
  (méréologique, temporelle, causale) ; schémas d'événements comme sous-classes d'*Event* ; fondée sur le CRM et FRBRoo,
  exprimée en logique du premier ordre, en OWL et SWRL. Passage utile : « we view each narrative as a separate KB, and a
  DL as a set of narratives, possibly sharing a common set of factual components » (§ 4, pour éviter qu'une
  contradiction entre versions ne rende la base inconsistante). **Analyse** : **chaque récit est une base de
  connaissances séparée**, ce qui est exactement la séparation voulue entre D4 et le graphe des faits figurés. NOnt ne
  traite pas non plus l'événement nommé non accompli. **Incertain** : licence de l'ontologie (site `dlnarratives.eu` non
  joignable depuis cette machine).
- **Drammar** [vérifié : Crossref] : Lombardo, Damiano, Pizzo (2018), « Drammar: A Comprehensive Ontological Resource on
  Drama », ISWC 2018, LNCS, p. 103-118, DOI 10.1007/978-3-030-00668-6_7. *Source* (page du CIRMA, Université de Turin,
  26/06/2018) : ontologie publiée sur `www.purl.org/drammar`, en OWL DL, licence « Attribution 4.0 International
  (CC BY 4.0) » ; couvre unités d'histoire, personnages ou agents, actions, intentions ou plans, buts, conflits, valeurs,
  émotions. **Analyse** : modélise **buts, plans et résultat d'actions** : c'est le pont possible entre l'intention
  (Abraham veut sacrifier) et le résultat (non accompli), à condition de typer l'action comme *tentée*.
- **NarrativeML** n'est **pas une ontologie** : *Source* [vérifié : Crossref, notice] Mani (2013), *Computational
  Modeling of Narrative*, Synthesis Lectures on Human Language Technologies 18, Morgan & Claypool, DOI
  10.2200/S00459ED1V01Y201212HLT018 (Crossref renvoie vers 10.1007/978-3-031-02147-3). *Source* (recension indexée) :
  schéma d'annotation de textes qui prolonge TimeML. **Incertain** : je n'ai pas lu le schéma ; usage limité aux textes,
  pas aux œuvres d'art.

### 3.6 Frames, scripts, FrameNet

- **Minsky (1974)** [vérifié : DSpace MIT, handle 1721.1/6089] introduit les *frames* et les systèmes de frames ;
  **Schank et Abelson (1977)** [vérifié : notices Routledge et bibliographie indexée] les *scripts*, plans, buts et la
  représentation des histoires. **Analyse** : un script est un récit stéréotypé avec ses participants par défaut :
  c'est exactement la connaissance « implicite » de D4 (Abraham, Isaac, un autel, un couteau, un ange, un bélier) ;
  les *valeurs par défaut* sont le mécanisme de RF et de RQ (on remplit ce qui n'est pas dit).
- **FrameNet 1.7** (copie locale, CC BY 3.0 Unported d'après `index.xml` du dépôt nltk_data ; **non re-vérifié sur le site
  de FrameNet**). **[mesuré, M3]** 1221 cadres. Cadres utiles : `Attempt` (« An Agent attempts to achieve a Goal. The
  Outcome may also be mentioned explicitly. »), `Attempt_means`, `Thwarting` (« a Preventing_cause interferes with the
  ability of a Protagonist to complete an intended Action »), `Preventing_or_letting`, `Hindering`, `Interrupt_process`,
  `Rescuing`, `Killing`, `Execution`, `Offering`, `Sacrificing_for` (se priver pour une cause, **pas** le rite) ;
  `Attempting_and_resolving_scenario` (but, moyen, réussite ou échec). **Pas de cadre « sacrifice rituel »** parmi les
  noms testés. Relations entre cadres : 781 `Inheritance`, 556 `Using`, 217 `ReFraming_Mapping`, 131 `Subframe`, 127
  `Perspective_on`, 89 `Precedes`, 86 `See_also`, 60 `Causative_of`, 19 `Inchoative_of`. **Analyse** : FrameNet a le
  vocabulaire de la tentative et de l'empêchement et une structure de scénario (`Subframe`, `Precedes`), mais pas de
  mécanisme d'assertion contextualisée.

### 3.7 Calcul des événements et des situations

*Source* [vérifié : Crossref] : Kowalski et Sergot (1986), « A logic-based calculus of events », *New Generation
Computing*, DOI 10.1007/BF03037383 ; autres références dans l'état de l'art du dépôt. **Analyse** : `Initiates`,
`Terminates` et `HoldsAt` donnent une représentation naturelle des phases : *HoldsAt(raised(knife), t)* ; *Happens(stay(angel,
hand), t')* ; absence de `Happens(kill(Abraham, Isaac))`. Sous **négation par l'échec**, l'absence de `Happens(kill)` vaut
« n'a pas eu lieu » : c'est un monde fermé (RF) acceptable *dans le monde du récit* si le récit est complet, **inacceptable**
dans le graphe des faits figurés. Le calcul des événements, abductif, sait déduire l'état résultant et suppose une
description complète des événements (**incertain** : je n'ai pas relu le calcul pour cette étude).

### 3.8 Sémantique des événements non accomplis

- **Le paradoxe de l'imperfectif.** *Source* [vérifié : Crossref, notice ; texte non lu] : Dowty (1977), « Toward a
  semantic analysis of verb aspect and the English "imperfective" progressive », *Linguistics and Philosophy* 1(1),
  p. 45-77, DOI 10.1007/BF00351936. Le point (résumé de ma part, connaissance de la littérature) : « John was crossing the
  street » n'implique pas « John crossed the street » ; Dowty analyse le progressif par des mondes où l'événement
  suit son cours inertiel.
- **Parsons (1989)**, « The progressive in English: events, states and processes », *Linguistics and Philosophy* 12,
  DOI 10.1007/BF00627660 [vérifié : Crossref] : distinction entre *Hold* (l'événement a lieu en cours) et *Cul*
  (il culmine). **Landman (1992)**, « The progressive », *Natural Language Semantics* 1, DOI 10.1007/BF02342615 [vérifié :
  Crossref] : le progressif porte sur des continuations raisonnables. **Portner (1998)**, « The progressive in modal
  semantics », *Language* 74(4), DOI 10.2307/417002 [vérifié : Crossref]. **Bonomi (1997)**, *J. of Semantics* 14(2),
  DOI 10.1093/jos/14.2.173 [vérifié : Crossref]. **Copley et Harley (2015)**, « A force-theoretic framework for event
  structure », *Linguistics and Philosophy* 38, DOI 10.1007/s10988-015-9168-x [vérifié : Crossref]. Résumés de ma part,
  textes non lus.
- **Verbes de tentative, prédicats d'interruption.** FrameNet (§ 3.6). **Incertain** : l'alternance conative (Levin
  1993) n'est pas vérifiée ici.
- **Analyse.** Cette littérature traite le cas à l'échelle de la *phrase* (« Abraham was sacrificing Isaac »). Le cas
  de ce chantier est différent et plus difficile : « Le Sacrifice d'Isaac » est un **nom propre conventionnel d'épisode**
  (dérivé nominal figé), non un syntagme verbal à aspect. Pour le nom d'épisode, aucune sémantique de l'imperfectif ne
  s'applique directement. Elle s'applique aux *énoncés de D4* (« Abraham lève le couteau pour tuer Isaac ») et à la
  lecture d'un participe (« Abraham sacrifiant Isaac »).

### 3.9 Vérité dans la fiction et dépiction

*Source* [vérifié : Crossref, réimpression] : Lewis, « Truth in Fiction », *Philosophical Papers*, vol. 1, Oxford
University Press, 1983, DOI 10.1093/0195032047.003.0015 (première publication : *American Philosophical Quarterly*
15(1), 1978 : **[non vérifié]**). Le point (résumé de ma part) : « In the fiction F, φ » s'analyse comme une vérité dans
les mondes les plus proches où l'histoire est racontée comme un fait connu. **Analyse** : donne un opérateur de
portée `IN(récit, φ)` distinct de la vérité simple ; avec Walton (1990) et Zimmermann/Abusch/Greenberg
(déjà dans le dépôt), c'est le cadre philosophique de la séparation D4/D5. Aucune ressource étudiée ne l'implémente.

### 3.10 Niveaux de Panofsky, ICON

*Source* : Panofsky (1939) [référence du dépôt, non revérifiée ici] : sujet primaire (préiconographique), secondaire
(iconographique), signification intrinsèque (iconologique). ICON (Sartini et al. 2023, référence du dépôt) : classes
*Preiconographical / Iconographical / Iconological Subject*. Le diaporama d'IA invoque Panofsky pour *ofness/aboutness/isness*.
**Analyse** : « Le Sacrifice d'Isaac » est un sujet **secondaire/conventionnel** (niveau iconographique) : il
est identifié par le titre ou par des attributs, non par le seul contenu projectif. C'est la justification théorique
de D3 distinct de D1 et de D5.

### 3.11 Qualification et provenance : CRMinf, PROV-O

*Source* : CRMinf (page CIDOC CRM, lue) : « formal ontology intended to be used as a global schema for integrating
metadata about argumentation and inference making in descriptive and empirical sciences » ; PROV-O, W3C Recommendation
du 30 avril 2013 [vérifié : page W3C, lue en-tête]. **Analyse** : fournissent les patrons pour marquer une assertion
comme *croyance de* quelqu'un, *inférée par* une règle, ou *dérivée de* une source. **Incertain** : licence de CRMinf non lue ;
la licence de PROV-O est celle des documents W3C (non relue).

---

## 4. Table ressource × (contenu, licence, hors ligne, distinctions, risques)

Légende : **++** couvre en structure, **+** partiel ou texte libre, **–** non.

| Ressource | Contenu utile | Licence (texte cité) | Hors ligne reproductible | D1 | D2 | D3 | D4 | D5 | D6 | Risques |
|---|---|---|---|---|---|---|---|---|---|---|
| **Getty IA** | ~1-2 milliers de notices (estimation) : récits, personnages, événements nommés ; noms multilingues ; *actor is*, *source is* ; notes narratives | Aucune explicite pour l'IA. CC0 annoncé en 2026 pour « Getty Vocabularies data » (AAT/TGN/ULAN) | **Non** : pas de vidage ; interface fermée en 06/2027 ; accès futur « still being assessed » | – | + | ++ | + (note) | – | ++ (indexation du sujet) | RM, RT, RQ, RL |
| **AAT** (déjà dans le projet) | Concepts génériques (*sacrifice*, *martyrdom*, genres) | ODC-By 1.0 (manifeste 28/11/2026) ; CC0 annoncé en 12/2026 | Oui (extrait local) | + (types) | – | – | – | – | – | RM (type d'événement accompli transféré) |
| **Wikidata** | Éléments de récit/thème (194 *Bible story*, 992 *artistic theme*), alignements `P1256` (4110), `P5986` (1081), `P1257` (65 873 éléments) | CC0 (données structurées) | Oui par extraits SPARQL datés avec `lastrevid` ; vidages 44-104 Go hors portée | – | ++ | + | + | + (mélangé) | + (`P921`) | RM, RT, RQ, RF |
| **Iconclass** | 40 717 notations ; phases des épisodes ; clés ; noms `(NAME)` ; renvois `R` ; EN/FR | CC0 (dépôt) / ODbL + DbCL (site) : **litige L1** | **Oui** : commit épinglé, SHA-256 | ++ (définitions-cible) | + | ++ | + (phases) | ++ (types de scène) | – | RM (ombrelle), RQ, RT, RF |
| **Bibles (LSG, KJV, DR)** | Récit de référence au verset ; DR : arguments et notes | PD (LSG) ; PD hors Royaume-Uni (KJV) ; PD aux États-Unis (DR) | Oui (3 dossiers + manifestes) | – | + | + (ancres `Gn 22:1-19`) | ++ | – | – | RQ (édition, variantes), RF, RL (UK) |
| **Ovide, Perseus** | Texte latin, citation livre.vers (CTS) | CC BY-SA 4.0 (dépôt) | Oui (fichier + SHA-256 ; branche non épinglée) | – | + | + | ++ | – | – | RQ, RL (SA) |
| **Légende dorée** (Roze, Wyzewa, Caxton/Ellis) | Vies de saints | PD pour les textes ; Gutenberg « PD in the USA » ; Fordham : copyright de la forme électronique, pas d'usage commercial ; Wikisource CC BY-SA | Non téléchargé | – | + | + (chapitre propre à l'édition) | ++ | – | – | RQ, RL |
| **Theographic** | 450 événements bibliques avec participants et versets | CC BY-SA 4.0 | Possible (non téléchargé) | – | ++ | – | ++ | – | – | RQ (chronologie d'un auteur), RL (SA) |
| **FrameNet 1.7** (local) | 1221 cadres, scénarios, relations | CC BY 3.0 (index nltk_data ; non re-vérifié) | Oui (zip local) | + | – | – | + (scénarios) | – | – | RF (valeurs par défaut) |

---

## 5. Table formalisme × distinctions

**++** structure explicite ; **+** partiel ou possible avec extension ; **–** non ; **?** non établi. « Sépare » : le
formalisme distingue-t-il (R) le récit, (Œ) l'œuvre, (S) le sujet déclaré, (F) la situation figurée.

| Formalisme | Licence de la spécification | D1 | D2 | D3 | D4 | D5 | D6 | Sépare | Événement non accompli | Risque introduit |
|---|---|---|---|---|---|---|---|---|---|---|
| CIDOC CRM 7.1.3 | CC BY 4.0 (page de titre) | – | ++ | + (E89, E55) | – | + (`P62`, `P138`) | ++ (`P129`) | Œ, S, F oui ; R non | – | RM si le récit est un E1 dépeint ; RQ sans E13 |
| LRMoo 1.0 / FRBRoo 2.4 | CC BY 4.0 (LRMoo) ; FRBRoo ? | – | + | + (F1) | – | – | ++ (R12) | Œ (F1/F2/F3/F5), S ; R comme contenu non | – | RM (Res = tout) |
| Linked Art 1.0 | CC BY 4.0 (documentation) | – | + | + | – | + | + (about/represents) | oui comme le CRM | – | idem CRM |
| OntoMedia | ? | – | + | ? | + | ? | ? | média/contenu : oui (selon résumé) | ? | non lu |
| SEM, LODE | ? (non indiquée) | – | + | – | + | – | – | non ; `accordingTo` pour le point de vue | – | RF (événement = fait) |
| NOnt (Narrative Ontology) | ? | – | + | + | ++ | – | – | **récit = base séparée** ; fabula/intrigue/narration | – | RQ si les bases sont fusionnées |
| Drammar | CC BY 4.0 | – | + | – | ++ (buts, plans, actions) | – | – | non (l'œuvre est un drame) | + (intention vs action) | RQ (psychologie par défaut) |
| NarrativeML | ? | – | – | – | + (texte) | – | – | non | – | usage textuel seulement |
| Frames, scripts (Minsky ; Schank et Abelson) | publications (droit d'auteur) | + | – | – | ++ | – | – | non | + (FrameNet) | RF/RQ (valeurs par défaut) |
| FrameNet 1.7 | CC BY 3.0 (index nltk_data) | + | – | – | + (scénarios) | – | – | non | + (`Attempt`, `Thwarting`) | RF |
| Calcul des événements/situations | publications | + | – | – | ++ (phases) | – | – | oui si contextes séparés | + (absence de `Happens`) | **RF** (NAF) |
| Sémantique de l'imperfectif | publications | + | – | – | + (énoncés) | – | – | n/a | ++ (phrase) | ne s'applique pas au nom d'épisode |
| Vérité dans la fiction (Lewis), Walton | publications | – | + | + | ++ (`IN(récit, φ)`) | + | – | oui (portée) | – | aucune ressource ne l'implémente |
| Panofsky, ICON | publications ; ICON : ? | + | + | ++ | – | ++ | – | niveaux 1/2/3 | – | non |
| CRMinf, PROV-O | CRMinf ? ; PROV-O : document W3C | – | – | – | – | – | – | provenance transversale | n/a | patrons de qualification (réduisent RQ) |

---

## 6. Ce que cela implique pour R2 à R4 (contraintes seulement, pas d'architecture)

1. **Trois couches de connaissance distinctes sont déjà dans les sources** : *désignation* (IA, Wikidata, Iconclass
   ombrelles), *récit* (textes, notes IA, phases Iconclass), *figuration* (assignations par œuvre : `P180`, `P1257`,
   *Specific Subject*). Aucune ressource ne garantit que ces couches ne se mélangent pas dans un même champ ; les trois
   le font à un endroit (`P180` ; ombrelle ; *topic is*).
2. **Le libellé de phase d'Iconclass est la seule source structurée de la forme « interrompu »**, localement,
   en langue naturelle. Une règle ne peut l'exploiter sans lire le libellé.
3. **Une référence d'épisode stable existe** pour la Bible et Ovide, **pas** pour l'hagiographie (numérotation propre à
   l'édition). Tout lien « récit → texte » devra porter l'édition.
4. **Les licences et la reproductibilité** restreignent l'IA (non reproductible), les textes SA et NC, et Iconclass
   (litige). Les ressources librement reproductibles aujourd'hui : Iconclass local, Wikidata (extraits), Bibles, Ovide
   latin.
5. **Limites des mesures** : Wikidata évolue (les nombres du 17/12/2026 ne seront pas stables) ; l'échantillon IA est
   séquentiel et non aléatoire ; les marqueurs d'Iconclass sont lexicaux et n'ont pas été étiquetés.

---

## 7. Mesures reproductibles

Toutes les commandes se lancent depuis `/home/user/scratch/researcher_recits_ressources`. Les scripts sont dans `scripts/`
et lisent les données en lecture seule (`python3 -I`, scripts hors du dossier des données).

| Id | Mesure | Commande | Résultat obtenu le 17/12/2026 |
|---|---|---|---|
| M1 | Iconclass : tailles, références bibliques, marqueurs de non-accomplissement, enfants de `71C131` | `python3 -I scripts/iconclass_mesures.py /home/user/donnees/ressources/iconclass` | 40 717 notations ; 40 712 libellés EN, 40 689 FR ; 6013 notations 71/72/73 ; 821/6010 libellés 71/73 avec référence biblique ; marqueurs en § 2.3 |
| M2 | Iconclass : libellés exacts | `grep -n -E "^(71C13[0-9]*\|94O212[23]\|92B325\|71U427[23]1?)" /home/user/donnees/ressources/iconclass/txt/en/*.txt` et `grep -n -A12 "^N 71C131$" /home/user/donnees/ressources/iconclass/notations.txt` | libellés du § 2.3 |
| M3 | FrameNet : cadres de tentative et d'empêchement, relations | `python3 -I scripts/framenet_mesures.py /home/user/donnees/ressources/framenet_v17.zip` ; `python3 -I scripts/framenet_rel.py /home/user/donnees/ressources/framenet_v17.zip` | 1221 cadres ; relations en § 3.6 |
| M4 | Wikidata : requêtes ciblées | `scripts/wdq.sh q.rq q.json` avec les fichiers `q1..q15` de `/home/user/donnees/ressources/wikidata_echantillon_recits_20261217/` ; exemple : `bash scripts/wdq.sh /home/user/donnees/ressources/wikidata_echantillon_recits_20261217/q8.rq /tmp/out.json` | collisions de titres (q1, q15) ; propriétés de `Q5007906` (q2) ; descriptions de propriétés (q3, q12) ; `P180`/`P921` (q4, q8) ; comptes `P5986`/`P1256` (q5b) ; `P1257` (q9) ; sous-propriétés (q11) ; sept récits (q13) ; phases `P1257` sur les œuvres à `P921 = Q5007906` (q14) |
| M5 | Getty : FAQ, API, échantillon IA | `curl -sL https://www.getty.edu/research-conservation/tools-databases/vocabularies/faqs` (puis `python3 -I scripts/htmltext.py faqs.html "sunset\|CC0" 500 3`) ; `curl -s -o /dev/null -w "%{http_code}\n" https://data.getty.edu/vocab/ia/901000268` (→ 404) et `.../aat/300033973` (→ 200) ; `python3 -I scripts/ia_sample.py web/ia 901000268 901001245 $(seq 901000250 901000290)` | FAQ et API en § 2.1 ; échantillon : 69 identifiants distincts sondés (4 séries), 42 notices existantes |
| M6 | Textes : référencement stable | `python3 -I scripts/biblecount.py` ; `python3 -I scripts/ovid_cts.py /home/user/donnees/ressources/ovide_metamorphoses_perseus_latin/phi0959.phi006.perseus-lat2.xml` | Gn 22 : 24 versets dans LSG1910, KJV-CPB, DR ; Ovide : 15 livres, `1.452` et `1.567` résolus |
| M7 | Wikidata : taille des vidages | `curl -sIL https://dumps.wikimedia.org/wikidatawiki/entities/latest-all.json.bz2 \| grep -i content-length` | ≈ 104,4 Go (json.bz2), ≈ 43,9 Go (truthy nt.bz2) |
| M8 | Licences : textes cités | `curl -sL https://iconclass.org/help/license` ; `curl -sL https://www.wikidata.org/wiki/Wikidata:Licensing` ; `curl -sL https://ebible.org/find/details.php?id=fraLSG` ; `curl -sL https://www.gutenberg.org/ebooks/1581` ; `curl -sL https://raw.githubusercontent.com/PerseusDL/canonical-latinLit/master/README.md` | citations en §§ 2 et 8 |

**Limites.** (a) Les sorties M4 dépendent de l'état de Wikidata au 17/12/2026 ; le dossier d'échantillon fige les
réponses brutes, pas la base. (b) Les erreurs HTTP de l'échantillon IA sont reproductibles ; je les interprète comme des
identifiants inexistants, sans preuve. (c) M1 : les marqueurs lexicaux ne distinguent pas but, tentative, substitution et
interruption ; ce sont des indicateurs de présence, pas une mesure de rappel ni de précision. (d) Ni la fiabilité de
`P180`/`P921` au sens d'une exactitude, ni l'usage réel de `P5102`/`P1480` n'ont été mesurés. (e) Le texte LSG extrait par
mon nettoyage rapide perd les espaces (balises `\w`) : je n'en cite que le nombre de versets.

---

## 8. Licences : points ambigus ou en litige, signalés sans être tranchés

| Id | Objet | Ce que disent les sources | Pourquoi c'est ambigu |
|---|---|---|---|
| L1 | Iconclass | Dépôt de données (`LICENSE`, commit épinglé) : CC0 1.0 Universal ; site `iconclass.org/help/license` : ODbL 1.0 pour la base, DbCL 1.0 pour les contenus individuels | CC0 n'impose rien ; ODbL impose attribution et partage dans les mêmes conditions pour une base dérivée. Le MANIFESTE local note CC0. |
| L2 | Getty IA | Pas de licence explicite pour l'IA ; 2016 : ODC-By seulement pour AAT, TGN, ULAN ; 2026 : « CC0 designation » pour les « Getty Vocabularies data » lors de la migration de AAT/TGN/ULAN ; IA : « Plans for future access are still being assessed » | On ne sait pas si la CC0 couvre l'IA ; aucun vidage n'existe ; les pages HTML ont des « Terms of Use » non lues |
| L3 | AAT (extrait local) | Manifeste 28/11/2026 : ODC-By 1.0 ; FAQ 12/2026 : CC0 « supersedes the previous ODC-By license » ; attribution « no longer required » mais « citing [...] is still encouraged » | La licence a changé après la prise de l'extrait. La mention d'attribution reste sûre. À décider par la propriétaire. |
| L4 | KJV | eBible : PD hors Royaume-Uni ; lettres patentes sans échéance au Royaume-Uni | Le droit britannique relève de la Couronne ; Cambridge University Press confirme un droit privilégié (page non lue, 403 ; confirmé par recoupement de recherches) |
| L5 | Perseus (Ovide latin) | CC BY-SA 4.0 « unless otherwise indicated » ; « varying copyright status » | Partage dans les mêmes conditions pour les dérivés |
| L6 | Fordham, Légende dorée | « copyright » de la forme électronique ; « No permission is granted for commercial use » | Le texte sous-jacent est du domaine public, la mise en forme non |
| L7 | Gutenberg | « Public domain in the USA » seulement | Le statut hors États-Unis n'est pas dit |
| L8 | Theographic | CC BY-SA 4.0 (deux pages lues) ; un résumé de recherche donnait CC BY 4.0 | La contradiction vient d'un résumé secondaire, non des pages ; je retiens CC BY-SA 4.0 |
| L9 | Diaporama Getty (IA) | « For educational purposes only. Do not distribute. » | Document de formation, à ne pas redistribuer ; cité sans reprise |

---

## 9. Ressources téléchargées

Chacune dans un dossier neuf de `/home/user/donnees/ressources/`, avec `MANIFESTE.json` (URL, date, version,
licence citée, SHA-256) :

- `bible_segond1910_ebible/` (zip USFM, 3 474 531 octets)
- `bible_kjv_cambridge_paragraph_ebible/` (zip USFM, 1 797 996 octets)
- `bible_douay_rheims_gutenberg1581/` (texte brut, 5 880 580 octets)
- `ovide_metamorphoses_perseus_latin/` (TEI, 931 299 octets ; branche `master` non épinglée)
- `wikidata_echantillon_recits_20261217/` (requêtes `.rq`, résultats `.json`, `wdq.sh` : 28 fichiers)

Les pages Getty (FAQ, API, notices IA de l'échantillon, diaporama) restent dans le brouillon
(`web/`, `web/ia*`) et ne sont **pas** versées dans `donnees` : licence non établie (L2, L9).

---

## 10. Bibliographie

**Ressources, spécifications et pages web** (consultées le 17/12/2026)

- Getty Research Institute. *The Getty Vocabularies: Getty Iconography Authority* (flyer, avril 2016).
  https://getty.edu/research/tools/vocabularies/vocab_ia_flier.pdf [vérifié : lu].
- Harpring, P. (2019). *Getty Iconography Authority* (diaporama de formation, © J. Paul Getty Trust).
  https://www.getty.edu/research/tools/vocabularies/cona_ia_in_depth.pdf [vérifié : lu ; « Do not distribute »].
- Getty Vocabularies. *FAQs*. https://www.getty.edu/research-conservation/tools-databases/vocabularies/faqs [vérifié : lu].
- Getty. *Getty Vocabularies API Documentation* (« Last updated: 2026-12-03 »).
  https://data.getty.edu/vocabularies/docs ; même contenu :
  https://www.getty.edu/research-conservation/tools-databases/vocabularies/data-services [vérifié : lu].
- Getty IA, notices `901000268` (Sacrifice of Isaac by Abraham), `901001245` (Martyrdom of Saint Sebastian), `901000475`
  (Abraham), `901000952` (Isaac). `https://www.getty.edu/cona/CONAIconographyRecord.aspx?iconid=<id>` [vérifié : lu].
- Wikidata. *Licensing*. https://www.wikidata.org/wiki/Wikidata:Licensing [vérifié : lu].
- Wikidata, éléments `Q5007906`, `Q2284829`, `Q13077250`, `Q61611345`, `Q7103994`, `Q14376066`, `Q65508996`, `Q26709674`
  et propriétés `P180`, `P921`, `P1256`, `P1257`, `P5986`, `P674`, `P5800` (requêtes SPARQL du 17/12/2026) [vérifié : lu].
- Wikimedia. *Wikidata entity dumps*. https://dumps.wikimedia.org/wikidatawiki/entities/ [vérifié : en-têtes HTTP].
- Iconclass. Dépôt de données, commit `0595358b0e6e1635f254124ca37db49091102614`, `LICENSE` CC0 1.0 ;
  https://github.com/iconclass/data [vérifié : copie locale]. Pages `https://iconclass.org/help/license` et
  `https://iconclass.org/help/lod` [vérifié : lues].
- van de Waal, H. (1972-1985). *Iconclass, an iconographic classification system*, completed and edited by L. D. Couprie,
  E. Tholen et G. Vellekoop, Amsterdam ; édition en ligne E. Posthumus et J. P. J. Brandhorst, 2024 [vérifié : README local].
- CIDOC CRM SIG. *Definition of the CIDOC Conceptual Reference Model, version 7.1.3* (février 2024), CC BY 4.0.
  https://cidoc-crm.org/sites/default/files/cidoc_crm_version_7.1.3.pdf [vérifié : lu `P67`, `P129`, `P138`] ;
  page des versions https://cidoc-crm.org/versions-of-the-cidoc-crm [vérifié : lue].
- Bekiari, C., Doerr, M., Le Bœuf, P., Riva, P. (éd.). *LRMoo version 1.0* (approuvé en avril 2024), CC BY 4.0.
  https://cidoc-crm.org/sites/default/files/LRMoo_V1.0.pdf [vérifié : lu `LRM-R12`].
- Linked Art Editorial Board. *Linked Art Model 1.0*, « Objects: Aboutness ». https://linked.art/model/object/aboutness/
  [vérifié : lu en partie] ; licence CC BY 4.0 (https://linked.art/).
- CIDOC CRM SIG. *CRMinf*. https://cidoc-crm.org/crminf/ [vérifié : lu en partie].
- W3C (2013). *PROV-O: The PROV Ontology*, Recommendation du 30/04/2013. https://www.w3.org/TR/prov-o/ [vérifié : en-tête].
- eBible.org. *Louis Segond 1910*. https://ebible.org/find/details.php?id=fraLSG ; *KJV Cambridge Paragraph Bible*.
  https://ebible.org/engkjvcpb/copyright.htm [vérifié : lues].
- Project Gutenberg. *The Bible, Douay-Rheims, Complete*, eBook #1581. https://www.gutenberg.org/ebooks/1581 ;
  *La légende dorée* (Wyzewa), #69917. https://www.gutenberg.org/ebooks/69917 [vérifié : lues].
- Perseus Digital Library. *canonical-latinLit*, README et `phi0959.phi006.perseus-lat2.xml` (Ovide, *Metamorphoses*,
  éd. H. Magnus, Gotha, 1892). https://github.com/PerseusDL/canonical-latinLit [vérifié : fichiers lus].
- Fordham University. *The Golden Legend (Caxton / Ellis, Temple Classics 1900)*, Internet Medieval Source Book.
  https://sourcebooks.web.fordham.edu/halsall/basis/goldenlegend/GL-vol1-goldenlegend.asp [vérifié : lue].
- Wikisource (fr). *Légende dorée* (traductions Roze 1902, Wyzewa 1910).
  https://fr.wikisource.org/wiki/L%C3%A9gende_dor%C3%A9e [vérifié : lue].
- Rouse, R. *Theographic Bible Metadata*. https://viz.bible/bible-data/ ; https://theographic.netlify.app/about [vérifié : lues].
- USFM. https://docs.usfm.bible ; OSIS. https://wiki.crosswire.org/OSIS_Bibles [vérifié : pages lues ; licences des
  spécifications non établies].
- Baker, C. F., Fillmore, C. J., Lowe, J. B. (1998), FrameNet, et *FrameNet 1.7* : copie locale
  `/home/user/donnees/ressources/framenet_v17.zip` [vérifié : lue] ; licence d'après `index.xml` de nltk_data.

**Travaux scientifiques**

- Lawrence, K. F., Tuffield, M. M., Jewell, M. O., Prugel-Bennett, A., Millard, D. E., Nixon, M. S., schraefel, m. c.,
  Shadbolt, N. R. (2005). OntoMedia: creating an ontology for marking up the contents of heterogeneous media.
  https://cs.ox.ac.uk/publications/publication13025-abstract.html [vérifié : notice (titre, auteurs, année) ; texte
  non lu ; lieu de publication non indiqué sur la page].
- Meghini, C., Bartalesi, V., Metilli, D. (2021). Representing narratives in digital libraries: The narrative ontology.
  *Semantic Web*, 12(2), p. 241-264. DOI 10.3233/SW-200421 [vérifié : Crossref].
- Metilli, D. (≈ 2021). *Enhancing the Computational Representation of Narrative and Its Extraction from Text*. Thèse,
  Università di Pisa. https://iris.cnr.it/bitstream/20.500.14243/430908/1/prod_459796-doc_179091.pdf [vérifié : lu en
  partie ; l'année exacte n'est pas portée par la page de titre lue : « XXXIII Cycle »].
- Lombardo, V., Damiano, R., Pizzo, A. (2018). Drammar: A Comprehensive Ontological Resource on Drama. *The Semantic Web
  – ISWC 2018*, LNCS, p. 103-118. DOI 10.1007/978-3-030-00668-6_7 [vérifié : Crossref] ; page de l'ontologie
  https://www.cirma.unito.it/2018/06/26/ontology-drammar-published-on-permanent-url/ [vérifié : lue].
- Mani, I. (2013). *Computational Modeling of Narrative*. Synthesis Lectures on Human Language Technologies 18, Morgan &
  Claypool. DOI 10.2200/S00459ED1V01Y201212HLT018 [vérifié : Crossref ; l'année varie 2012/2013 selon les catalogues].
- van Hage, W. R., Malaisé, V., Segers, R., Hollink, L., Schreiber, G. (2011). Design and use of the Simple Event Model
  (SEM). *Journal of Web Semantics*, 9(2), p. 128-136. DOI 10.1016/j.websem.2011.03.003 [vérifié : dépôt, § 16].
- Shaw, R., Troncy, R., Hardman, L. (2009). LODE: Linking Open Descriptions of Events. *The Semantic Web*, LNCS,
  p. 153-167. DOI 10.1007/978-3-642-10871-6_11 [vérifié : Crossref].
- Minsky, M. (1974). *A Framework for Representing Knowledge*. MIT AI Memo 306.
  https://dspace.mit.edu/handle/1721.1/6089 [vérifié : notice DSpace].
- Schank, R. C., Abelson, R. P. (1977). *Scripts, Plans, Goals, and Understanding*. Hillsdale (NJ): Lawrence Erlbaum
  Associates [vérifié : notices Routledge et bibliographie indexée ; pagination variable selon les sources].
- Kowalski, R., Sergot, M. (1986). A logic-based calculus of events. *New Generation Computing*, 4, p. 67-95.
  DOI 10.1007/BF03037383 [vérifié : Crossref ; volume et pages non vérifiés].
- Dowty, D. R. (1977). Toward a semantic analysis of verb aspect and the English "imperfective" progressive.
  *Linguistics and Philosophy*, 1(1), p. 45-77. DOI 10.1007/BF00351936 [vérifié : Crossref].
- Parsons, T. (1989). The progressive in English: events, states and processes. *Linguistics and Philosophy*, 12.
  DOI 10.1007/BF00627660 [vérifié : Crossref ; numéro et pages non vérifiés].
- Landman, F. (1992). The progressive. *Natural Language Semantics*, 1. DOI 10.1007/BF02342615 [vérifié : Crossref ;
  pages non vérifiées].
- Portner, P. (1998). The progressive in modal semantics. *Language*, 74(4). DOI 10.2307/417002 [vérifié : Crossref ;
  numéro et pages non vérifiés].
- Bonomi, A. (1997). The progressive and the structure of events. *Journal of Semantics*, 14(2), p. 173 sq.
  DOI 10.1093/jos/14.2.173 [vérifié : Crossref].
- Copley, B., Harley, H. (2015). A force-theoretic framework for event structure. *Linguistics and Philosophy*, 38,
  p. 103-158. DOI 10.1007/s10988-015-9168-x [vérifié : Crossref].
- Lewis, D. (1983). Truth in fiction. Dans *Philosophical Papers*, vol. I, Oxford University Press.
  DOI 10.1093/0195032047.003.0015 [vérifié : Crossref] ; première publication, *American Philosophical Quarterly*
  15(1), 1978 [non vérifié].
- Levin, B. (1993). *English Verb Classes and Alternations*. University of Chicago Press [non vérifié].
- Panofsky, E. (1939). *Studies in Iconology*. Oxford University Press [référence du dépôt ; non revérifiée ici].
- Références déjà vérifiées dans `docs/ETAT_DE_L_ART_SEMANTIQUE.md` § 16 et réutilisées sans revérification : Walton
  (1990), Zimmermann (2016), Abusch (2020), Greenberg (2013 ; 2021), Sartini et al. (2023, ICON), Fillmore (1982),
  Baker, Fillmore et Lowe (1998), Moens et Steedman (1988), Parsons (1990).

---

## 11. Ce qui n'a pas été fait ni établi

- Aucune licence n'a été tranchée (§ 8). Aucune de ces décisions n'est celle d'un agent.
- IA : aucune copie de données ; pas de décompte exact de notices ; licence et accès futur inconnus.
- OntoMedia, SEM, NOnt, ICON : licences non établies ; OntoMedia : article non lu (accès bloqué par une protection
  anti-robot, non contournée).
- Wikidata : pas de mesure d'exactitude ; pas de mesure de l'usage des qualificateurs `P5102`/`P1480`.
- Textes : Légende dorée, Graesse, traductions d'Ovide, Theographic non téléchargés ; numérotation des tradition
  bibliques autres que Gn 22 non mesurée.
- Les résumés de Dowty, Parsons, Landman, Portner, Lewis, Schank et Abelson viennent de ma connaissance de la
  littérature : seules les notices sont vérifiées.
