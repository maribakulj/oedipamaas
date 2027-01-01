# Chantier R : exécution des arbitrages du 19/12

Ce document dit comment les décisions de la propriétaire du 19/12 sur le chantier R (registre,
`docs/REGISTRE_DECISIONS.md`, § XIII, Q-R0 à Q-R15) se traduisent en lots de travail. Pour chaque lot, il fixe la
spécification, les critères d'acceptation et les mesures **avant** toute implémentation et toute exécution.

L'étude d'origine est hors dépôt : `etudes_1812/chantier_recits/` sur la branche `donnees/banc-graphes`
(`R4_architectures/PROPOSITIONS_V2.md`, `R1A_audit/AUDIT.md`). On y renvoie par « l'étude », avec le paragraphe.

## 1. Cadre

- **Le chantier R ne bloque rien.** Les chantiers A (compilation), B (lexicalisation) et C (sélection des sens)
  continuent sans l'attendre. Le lot D-c (récits dans la compilation) reste dans le chantier A.
- **Pas de nouveau chantier théorique** sans limitation démontrée ni objectif mesurable. Chaque lot ci-dessous répond
  à une limitation mesurée par l'étude (écarts E1, E2, sondes S05 à S13, transferts C3/C4) et a son critère.
  Les deux études séparées demandées (Q-R5, Q-R13 (b)) sont bornées et mesurées (§ 5).
- **Le noyau 0.4, son oracle et son vérificateur ne changent pas** (Q-R7 (a) ; Q-R0 (b)). Les lots D0-b et D-r
  touchent le lecteur (`interpretation.pl`) et la commande. Ils reçoivent une revue Opus ciblée de sûreté, parce
  qu'ils décident de ce qui peut appuyer une conclusion.
- **Le chemin historique** (`--raisonneur historique-t1t2`) est une baseline figée : aucun lot ne le change.

## 2. Les canaux et leurs invariants (Q-R0, Q-R3, Q-R4, Q-R8, Q-R10, Q-R14)

| canal | contenu | invariant | usage d'entraînement |
|---|---|---|---|
| **figure** (`sortie_fig`, la sortie actuelle du noyau) | codes de ce que l'image montre, d'après la seule description | **NI stricte** : ni le titre, ni le sujet, ni N, ni `iconographie`, ni une identification n'y changent un code, un statut, une preuve, l'empreinte du graphe ou `complet` (X0, X0-titre : 0 différence) | le seul canal qui peut en fournir pour la figure |
| **sujets déclarés** (A⁻, `sortie_sujet`) | désignations tirées du titre et du sujet, statuts de Q-R15 | processus séparé ; aucun statut sur l'échelle de la figure | données documentaires, qualifiées pour leur propre usage (Q-R4) |
| **exploratoire** | conclusions sous identification (Q-R8 (b)), lectures d'un nom d'épisode autres que compositionnelles (Q-R5, étude), apports du titre ou du récit | statut ≤ `candidat` ; aucune certification positive ; jamais fusionné dans `sortie_fig` | aucun |
| **présentation** (Q-R10) | un classement des codes de figure selon la désignation | vue calculée après coup, optionnelle et réversible ; ne change ni les codes, ni les statuts, ni les preuves, ni l'empreinte de `sortie_fig` | aucun |

Ordre de réalisation (Q-R3) : figure (existe), puis sujets déclarés (A⁻), puis comparaisons (après `ancrage/2`), puis
identifications (B1, hors noyau, Q-R7).

Les trois mondes de C restent distincts (Q-R14 (a)) : `iconographie(E)` (convention de figuration lue dans Iconclass,
jamais un fait du récit), `recit(E, V)` (faits du récit, par variante, non attestés), `recit_rapporte(Doc)` (ce que
le document dit du récit, lot D-r). Aucune règle ne fait passer un fait d'un monde à l'autre.

## 3. Les relations entre canaux (CR-LIENS)

« La séparation des canaux ne doit pas entraîner la perte des relations entre eux. » Forme retenue *(orchestrateur,
dans le cadre de la décision)* :

- **Identifiants.** Chaque enregistrement de chaque canal a un identifiant stable :
  `<document>/<canal>/<numéro>`, par exemple `doc-17/fig/3` pour le troisième code de figure, `doc-17/sujet/1`.
  Le document garde son `id` d'entrée ; le canal est l'un de `fig`, `sujet`, `expl`, `doc` (déclarations).
- **Provenance.** Chaque enregistrement dit d'où il vient : le champ d'entrée (`description`, `texte`, `titre`,
  `sujet`), l'empreinte de ce texte, la ressource (Iconclass, Wikidata figé, N) et sa version, la règle.
- **Correspondances.** Une correspondance est un enregistrement à part : `correspondance(Id1, Id2, Relation, Source)`,
  avec `Relation` parmi `meme_code`, `code_plus_general`, `meme_episode`, `contredit`, `sans_rapport_etabli`, et la
  règle ou le calcul qui l'établit. **Elle relie ; elle ne transporte aucun statut.** Un code de figure correspondant à
  une désignation du titre garde son statut de figure, et la désignation garde le sien.
- **Calcul.** Les correspondances se calculent en aval, sur les sorties sérialisées des canaux (S3′ de l'étude), dans
  un processus distinct. La sortie de figure ne les lit jamais.
- **Déjà réalisé :** les déclarations de titre de la 1.4 (`declarations.titre`, F-37) sont la première pièce du canal
  `doc` ; elles portent l'`id` du document.

Ce schéma est fixé avant A⁻ ; son implémentation vient avec A⁻ (premier canal qui en a besoin).

## 4. Lots

| lot | décision | état | dépend de |
|---|---|---|---|
| D0 | F-37 / Q-R1 | PR #62 (intégrée par un autre fil) | — |
| **D0-b** | Q-R2 (b) + mode strict | implémenté (§ 4.1, § 4.4) | D0 |
| **D-r** | Q-R13 (a) | implémenté (§ 4.2, § 4.4) | D0 |
| D-c | récits dans la compilation (F-28.Q2) | chantier A | — |
| A⁻ | Q-R3, Q-R4, Q-R15, CR-LIENS | après D0-b et D-r ; X-norm hors banc | D0 |
| `ancrage/2`, D-p | Q-R12 (orchestrateur, D3 du 29/11) | après A⁻ ; revue Opus | — |
| `iconographie(E)`, X-ic | Q-R14 (a) | après A⁻ | — |
| N (C-txt) | Q-R6 : prototype d'une vingtaine d'épisodes | après X-ic | Q-R14 |
| B1 | Q-R7 (a), Q-R8 (b) | en dernier, canal exploratoire | A⁻ |
| `lettre` | Q-R11 (mot ≠ référent) | différé | lecteur de titres |

### 4.1 Lot D0-b : les genres non descriptifs (Q-R2 (b))

**Limitation démontrée.** Un `texte` de genre `notice`, `cartel` ou `savant` est lu comme une description : en C4
(`texte` + `notice`), 2 033 codes, dont 41D2651 `candidat` (étude, § 3.1). Ce que le texte ne rattache pas à l'image
n'est pas une preuve de figuration.

**Spécification.**

1. Sur le chemin du noyau, l'ancrage dans l'image est **requis** pour les genres `cartel`, `notice` et `savant` : une
   assertion n'y garde la portée `represente` que si le texte la rattache à l'image ; sinon elle prend une autre
   portée (`non_ancre`, `histoire` ou `oeuvre`) et n'appuie rien (`qualifie/5` exige `represente`). Le mécanisme est
   l'ancrage v2 existant (`mondes.pl`, REFONTE F1, `ASSERTIONS.md:31`), aujourd'hui actif seulement sous
   `OEDIPAMAAS_REFONTE=1`. Il n'est pas réécrit dans ce lot : on change son déclenchement.

   **Amendement du 19/12 (orchestrateur) : la variante d'ancrage est la v1.** L'ancrage v2 (`mondes.pl`, deux mondes)
   lit toute proposition au présent ou sans verbe comme figurée : il ne produit pas `non_ancre`, et les trois textes
   sans rattachement de A3 y gardent `represente` (3, 49 et 20 codes `conditionnel`). Le constat vient des deux agents,
   indépendamment, sur les exemples de la spécification, avant toute mesure sur un banc. La v2 ne réalise donc pas
   « `non_ancre` par défaut » de Q-R2 (b). La v1 (`ancre_base/2` puis propagation par les relations, les rôles, la
   coordination, les compléments du nom et la coréférence ; `requalifier_portee/4`) le réalise : `non_ancre` sauf
   rattachement. Les critères A1 à A6 ne changent pas. Le coût attendu est une perte de rappel sur les notices (de
   l'ordre de la moitié des éléments d'après F3) : A6 la publie. La v2 reste disponible comme réglage de comparaison.
   **Amendement 2 du 19/12 (orchestrateur), après la revue de sûreté et la mesure.** La v1 telle quelle ne réalise pas
   non plus « `non_ancre` sauf rattachement » : elle prend pour ancres le sujet ou l'objet de tout verbe d'action
   (« Judith tue Holopherne. », notice : 14 codes `conditionnel`), le porteur d'une posture, le sujet d'un verbe qui a
   un cadre spatial (« vécut au milieu du désert ») ; elle laisse `represente` à un événement sans participant
   (« Il mourut en 1520. ») ; elle propage l'ancrage d'une entité à tout événement dont elle est un participant (« le
   lion de saint Marc, qui mourut à Alexandrie ») ; et elle ancre « voir » quelle que soit la personne qui voit
   (« Bethsabée vue par David »). Sur le banc R, C4 passe de 2 033 à 99 codes, au lieu de 0. Sous ancrage requis, et
   seulement là, le rattachement à l'image est donc restreint ainsi (le reste de la v1 est inchangé) :
   - **ancres** : le complément d'un pont (verbe ou nom de représentation ou de monstration : « représenter »,
     « montrer », « portrait de », « on y voit », « is visible ») ; une entité placée elle-même dans un cadre de l'image
     (« au premier plan », « on the left ») ; « voir/see » n'est un pont que si celui qui voit est le spectateur
     (« on », « nous », « we », « one », « the viewer », un nom d'œuvre) ou s'il est au passif sans complément d'agent.
     Un verbe d'action, une posture ou un cadre non pictural (« au milieu du désert ») n'ancrent rien ;
   - **propagation** : d'une entité ancrée vers un événement, seulement si l'événement n'est pas un verbe fini au passé
     (`Tense=Past`, passé composé compris) ; les autres voies (relations, coordination, compléments du nom,
     coréférence) inchangées ;
   - **événement ou assertion sans participant** : `non_ancre`.
   Les critères A1 à A6 ne changent pas. Les contre-exemples de la revue deviennent des tests de régression.

   **Amendement 3 du 19/12 (orchestrateur), après la seconde revue.** Sous ancrage requis :
   - le sujet d'un verbe d'apparition (« figurer », « apparaître », « appear ») n'est pas une ancre (« Le Christ apparaît
     à Marie-Madeleine. ») ; un lion qui « figure au centre » est ancré par le cadre ;
   - un nom de pont dans une locution n'ancre rien (« à l'image de », « en vue de », « à la figure de », « in view of »,
     « in the image of », « in the likeness of ») ;
   - **un pont verbal** (représenter, montrer, peindre, depict, show…) n'ancre son complément que si son sujet est le
     spectateur, l'œuvre (un nom d'œuvre) ou absent (passif sans complément d'agent personnel), comme « voir » ; un
     sujet personne en fait une action du récit (« Moïse montre les tables de la Loi au peuple. »). « Rubens a représenté
     un lion » perd son ancre : perte de rappel acceptée ;
   - « voir/see » au passif n'ancre que sous forme de participe sans auxiliaire ou au présent (« vu de dos », « seen at
     left »), jamais au passé fini (« Saint Pierre fut vu à Rome. ») ;
   - l'événement pont lui-même et son sujet œuvre sont `non_ancre`, sans propagation par leurs rôles ;
   - pas de propagation par une apposition ni par les compléments du nom d'une apposition (« Portrait de Charles Quint,
     vainqueur des Turcs à Tunis. »).
   « Portrait de X » reste un pont : un sujet déclaré qui dit « portrait of Augustus » est rattaché à l'image, et ses
   codes ne relèvent pas de A6 (« issu d'un texte sans ancrage »).

2. Le genre `description` n'est jamais soumis à l'ancrage requis (ancré par construction).
3. **`inconnu`** : hors mode strict, il est lu comme une description, comme aujourd'hui (compatibilité). En **mode
   strict**, il est traité comme un genre non descriptif (point 1). Aucun refus de la commande.
4. **Mode strict** : option de lot `--strict` et option de document `options.strict` (booléen ; celle du document
   l'emporte). Par défaut : non strict.
5. **La sortie le dit.** Champ additif `lecture` sur chaque ligne du noyau qui a un texte de figure :
   `{"genre": <genre effectif>, "ancrage": "requis" | "par_construction", "strict": <bool>}`. Le manifeste compte les
   documents par valeur d'`ancrage`. Un usage d'entraînement peut ainsi exiger `ancrage = requis` ou `genre =
   description`, et refuser `inconnu` hors mode strict. Champ ajouté : protocole **1.5** (les versions antérieures
   restent valides pour le validateur).
6. **Variables d'environnement** : `OEDIPAMAAS_REFONTE` ne gouverne plus le chemin du noyau ; elle garde son effet
   ailleurs (outils de mesure). `OEDIPAMAAS_ANCRAGE=v1` reste un réglage de comparaison, déclaré dans `versions`
   s'il est actif.
7. Le chemin historique ne change pas.

**Critères d'acceptation (fixés avant l'implémentation).**

- A1. Un document de genre `description`, ou `inconnu` hors mode strict, a la même ligne qu'en 1.4 à l'octet près,
  hors `protocole`, `versions.regles`, `couts_ms`, le champ `lecture` et l'empreinte de la liste M dans `versions`
  (lot D-r, point 4).
  **Amendé le 31/12 (A1-D0b, `DECISIONS.md`)** : sont aussi admis les changements d'une liste fermée tirée des protocoles 1.6 à
  1.10 (`tests/plunit/aide_ref_1912.pl`), sur la base d'époque ; tout autre écart fait échouer le test.
  **Amendé le 1er janvier (A1-D0b (iv))** : l'empreinte `graphe(H)` est comparée après retrait des seuls faits de la désignation
  relationnelle (liste fermée tirée de la spécification).
- A2. Le chemin historique est inchangé à l'octet près (hors `protocole`, et hors `versions.regles` et
  `historique.versions.regles`, l'empreinte du code, qui change avec toute modification des sources : précision du 19/12).
  **Amendé le 30/12 (A2-D0b, `DECISIONS.md`)** : sont aussi admis les seuls champs d'une liste fermée tirée du protocole en
  vigueur (`tests/plunit/donnees_d0b/champs_documentes.pl`), à leur valeur documentée ; tout autre champ ajouté fait échouer le test.
- A3. Genre `notice`, `cartel`, `savant` (et `inconnu` strict) : un texte sans aucun rattachement à l'image (« Le
  Sacrifice d'Isaac. », « Abraham sacrifie son fils Isaac. », « Saint Jérôme, vers 1603. ») ne donne **aucun code ≥
  `conditionnel`** ; un texte rattaché (« On y voit un ange qui retient le bras d'Abraham. », « The painting shows a
  lion. ») garde des assertions `represente` pour les référents rattachés.
- A4. `options.strict` du document l'emporte sur `--strict` ; `inconnu` strict ≡ `notice` sur les assertions.
- A5. Le validateur 1.5 refuse une ligne sans `lecture` quand il y a un texte de figure, et toute valeur hors schéma.
- A6. Mesure sur le banc R (développement seulement) : X1 en C4 (`texte` + `notice`) et en C8 (`cartel`, `savant`,
  `inconnu` strict) : **0 code ≥ `conditionnel`** issu d'un texte sans ancrage. Tout autre résultat est un échec,
  rapporté tel quel. La perte de rappel sur les notices est publiée (étude F3 : ancrage v2, rappel 0,897), sans seuil.

### 4.2 Lot D-r : le récit rapporté (Q-R13 (a))

**Limitation démontrée.** Une description qui rapporte le récit (« selon la Genèse, Abraham sacrifie Isaac ») est lue
en figure : sondes S09, S12 et S13 de l'audit (R1A, E2). L'option `OEDIPAMAAS_SURETE=citations` marque l'énonciateur
`cite(X)`, mais `qualifie/5` accepte tout énonciateur : le marquage ne protège rien.

**Spécification.**

1. **La liste M**, déclarée, versionnée, dans un fichier de données Prolog du lecteur. Chaque marqueur a au moins un
   exemple et un contre-exemple écrits dans le fichier :
   - « selon X », « d'après X » (proposition), « according to X » ;
   - « dans l'histoire / le récit (de X) », « in the (biblical) story (of X) », « la légende veut que »,
     « the legend tells (that) » ;
   - « X raconte que », « as told in X ».
   Contre-exemples obligatoires : « gravure d'après Rubens » (complément d'un nom d'œuvre : `autre_oeuvre`, déjà
   traité), « selon un axe diagonal », « according to the inscription » (si X désigne l'œuvre ou une de ses parties,
   ce n'est pas un récit).
2. **La portée syntaxique** d'un marqueur rattaché à un prédicat de proposition (`obl`, `advmod`, `advcl`, ou verbe
   de récit dont la proposition est le `ccomp`) : la tête gouvernée et ses dépendants `xcomp`, `ccomp`, `advcl`, plus
   les conjoints sans sujet propre. Un marqueur rattaché à un nom n'ouvre aucune portée.
3. Dans cette portée, les assertions prennent `portee(A, source)` et `enonciateur(A, cite(X))`, ou
   `cite(recit_non_nomme)` sans source nommée. Un référent introduit **seulement** dans la portée a la portée `source` ;
   un référent qui a une mention figurée hors de la portée (coréférence) garde la sienne.
4. Actif par défaut sur le chemin du noyau, pour tous les genres. Le chemin historique ne change pas. Pas de changement
   de forme de la sortie (les assertions sont internes) ; la liste M a une empreinte, écrite dans `versions`.
5. Le noyau n'est pas modifié : une assertion de portée `source` n'appuie rien.
6. **Amendement 2 du 19/12 (orchestrateur), après la revue de sûreté.**
   - **Ordre** : les portées de M se calculent **avant** l'ancrage ; un jeton dans une portée n'est jamais une ancre, et
     l'ancrage ne se propage pas par les rôles ni les relations d'une assertion en portée (« Saint Georges, qui selon la
     légende tue le dragon, est originaire de Cappadoce. » : Georges ne doit pas être ancré par le récit).
   - **Marqueur en incise rattaché à un argument** (« Abraham, selon la Bible, lève son couteau ») : un marqueur de M
     placé entre virgules et rattaché par l'analyseur à un argument (`nsubj`, `obj`, `obl`) d'un prédicat ouvre la portée
     de ce prédicat, sauf si cet argument est un nom d'œuvre (« Gravure, d'après Rubens, … » reste `autre_oeuvre`).
   - **Marqueur en tête de phrase** : il couvre aussi les propositions coordonnées à la principale, même avec leur propre
     sujet (« Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras. »).
   - Le jeu X-desc reste celui qui a été figé (sel4 comprise).
7. **Amendement 3 du 19/12.** Une incise entre parenthèses ou entre tirets vaut une incise entre virgules. Chaque ligne
   du noyau dit dans `lecture.marqueurs_sans_portee` le nombre d'occurrences d'un marqueur de M qui n'ont ouvert aucune
   portée (marqueur rattaché à un nom, parataxe, incise non fermée) : un usage d'entraînement exclut les documents où
   ce nombre n'est pas nul.

**Critères d'acceptation (fixés avant l'implémentation).**

- R1. Le jeu X-desc (`tests/plunit/donnees_d_r/`), **écrit et figé avant l'implémentation, sans lire le banc** :
  au moins 30 phrases (fr et en) avec un marqueur de M, 10 contre-exemples, 10 phrases à récit non marqué. Critère :
  **0** assertion `affirme`/`represente` dans la portée d'un marqueur ; les contre-exemples gardent leur lecture ; les
  phrases non marquées sont comptées et publiées comme hors garantie, sans seuil.
- R2. Les sondes S09, S12 et S13 de l'audit (fichier de sondes, hors banc) : aucun code ≥ `conditionnel` tiré de la
  portée.
- R3. Une description sans marqueur de M a la même sortie qu'avant le lot, hors `versions`. **Amendé le 31/12** comme A1 de D0-b
  (R3-Dr, `DECISIONS.md`).
- R4. Mesure sur le banc R (développement) : X1 et X2 du lot rapportés à part (gains et pertes, avec leur cause).

### 4.3 Ce qui reste écrit d'avance pour plus tard

- **A⁻** : statuts de Q-R15 (a) (`declare` seulement sur une référence explicite du sujet ; sinon
  `designe_sous_hypothese(usage_conventionnel)`, au plus) ; normalisation déclarée (étude, § 4.1) ; table Iconclass et
  Wikidata figé ; X-norm hors banc. Q-R4 : données documentaires, jamais de figure.
- **Q-R5 (a), « sans accomplissement présumé »** : dès maintenant, aucune règle nouvelle ne présume l'accomplissement
  d'un événement à partir d'un nom d'épisode. Les présomptions existantes (audit R1A, § 5) sont d'abord relevées par
  l'étude du § 5 ; leur correction demande l'aspect (`ancrage/2`) et vient avec lui, sans quoi elle retirerait des
  appariements justes sans cible mesurée.
- **N** : une vingtaine d'épisodes figés sans le banc, versions et sources explicites, licences par épisode ; aucun
  enrichissement avant la mesure d'utilité.

### 4.4 État au 19/12 : résultats et réserves

**Tests.** Acceptation D0-b 26/26 (+54 sous-tests), D-r 13/13 (+6) ; régressions de l'implémentation, 87 tests ;
`test_d0_titre` 58/58 ; CI verte. Le jeu X-desc est celui qui a été figé (sel4 comprise).

**Mesures** (banc R, développement ; `/home/user/donnees/etudes/chantier_r_1912/`, mesures 1 à 3) :

| | avant (1.4) | mesure 1 (v1) | mesure 2 (am. 2) | mesure 3 (am. 3) |
|---|---|---|---|---|
| C4 et C8 à ancrage requis : codes ≥ conditionnel / documents | 2 033 / 62 | 99 / 4 | 9 / 1 | 9 / 1 |
| C1, C2 (descriptions) : identité avec la 1.4 | — | 64/64 | 64/64 | 64/64 |
| proxy hors critère « description lue comme notice » : rappel | 0,507 | 0,242 | 0,068 | 0,061 |

- **A6.** Les 9 codes restants viennent d'un seul sujet déclaré, « Roman silver denarius, portrait of Augustus. », qui
  contient un pont (« portrait of ») : il est rattaché à l'image, et A6 ne porte que sur les textes sans ancrage. Les 63
  autres documents ont 0 code. A6 est tenu à la lettre ; ce cas est rapporté à part.
- **X2 (C1)** : inchangé (rappel 0,5065 ; précision sur jugés 0,778). Le banc R ne contient aucun marqueur de M : il
  n'exerce pas D-r, que seuls les tests R1 et R2 couvrent.
- **Coût de Q-R2 (b).** Une description lue comme une notice perd presque tout son rappel (0,507 → 0,061 ; précision sur
  jugés 0,778 → 0,925). Ce n'est qu'un proxy : le banc n'a pas de vraies notices. La mesure sur de vraies notices est à
  faire avant tout usage d'entraînement de ce genre.
- **Exclusion d'environnement** : `versions.reglages.index_perime` (l'index accepté périmé liste les sources modifiées).

**Réserves de la revue finale (hors garantie déclarée ; à trancher si une mesure les montre fréquentes).** Toutes
existaient avant l'amendement 3 avec autant ou plus de codes.
- (a) Convention iconographique au passif : « Saint Georges a souvent été représenté à cheval. » (44 codes). Relève de la
  mise en œuvre de Q-R14.
- (b) « vu comme », « seen as » au sens de « considéré comme » (17 à 30 codes).
- (c) Le nom de pont lui-même reste `represente` : « Portrait de X » donne 4 codes parasites (45E, 45E1, 48A71, 82B).
  **Corrigée le 20/12** (amendement 4, § 4.5).
  C'est la forme la plus fréquente des notices : à corriger en premier (symétrie avec le sujet œuvre de N5).
- (d) « on » + voir au passé fini (« On voyait autrefois un ange… »).
- (e) Un nom d'œuvre qui désigne une œuvre littéraire (« L'œuvre d'Ovide montre Narcisse… »).
- (f) « Selon lui, … » : une source pronominale n'est pas dans M ; le compteur `marqueurs_sans_portee` vaut 0. Un compte
  nul ne prouve pas que le récit est borné (suite du récit dans la phrase suivante, formes hors M).
- Hypothèses non exécutées : « Le peintre fut présenté à Charles Quint. », « Le Christ, apparu à Marie-Madeleine, … ».

### 4.5 Suite du 20/12 (arbitrages du 20/12, § 9 ; registre, § XIV)

**Amendement 4 (orchestrateur) : le nom de pont n'est plus figuré.** Sous ancrage requis seulement :
- un nom de pont (`nom_de_pont/1` : portrait, représentation, image, vue, effigie, figuration, autoportrait, depiction,
  representation, view, picture, likeness, portrayal, illustration, self-portrait ; pas « figure », ambigu) est
  `non_ancre`, avec ou sans complément ; study, étude, sketch, esquisse sont aussi `non_ancre` mais n'ancrent pas leur
  complément (amendement 4 bis) ; une entité coréférente d'un nom de pont (apposition, copule : « Roman silver denarius,
  portrait of Augustus » : denarius) le suit, **sauf si elle est elle-même une ancre de base** (4 bis) ; il n'est ni une
  ancre ni une voie de propagation ; une relation dont il est une extrémité est `non_ancre` ;
- son complément ancré (« portrait **de X** ») reste `represente` ; un conjoint du nom de pont garde l'ancrage de la
  tête seulement si celle-ci était une graine avant l'amendement, à chaque maillon (4 bis) (« On voit un portrait et
  un lion » : le lion reste ancré) ;
- pertes de rappel connues, du côté sûr (contre-revue de 4 bis) : un référent ancré par propagation, et non comme ancre
  de base, perd l'ancrage par coréférence (« On voit un roi et sa femme, image de la Vierge » : la femme devient
  `non_ancre`) ; dans une chaîne de conjoints, chaque maillon intermédiaire doit être un nom de pont (« un lion, un
  portrait et un chien » : le chien devient `non_ancre`) ; un portrait figuré comme objet devient `non_ancre` ;
- effet : « Portrait de Charles Quint. » 4 → 0 codes parasites ; « Portrait of a man. » 35 → 30 ; « Roman silver
  denarius, portrait of Augustus. » 9 → 3 (les trois codes d'Auguste) ; « Study of a lion. » 0 → 0 (le lion n'est
  pas ancré). Le banc R ne contient aucune de ces formes en C1 : sa mesure ne change pas. Les tests d'acceptation
  sont inchangés et verts.

**Amendement 4 bis (orchestrateur, 20/12, après revue ciblée : `/mnt/project-files/revues_2012/REVUE_AMENDEMENT4.md`).**
L'amendement 4 doit être **strictement soustractif** : sous ancrage requis, l'ensemble des entités et relations ancrées
avec l'amendement est inclus dans celui de la base sans amendement, sur toute entrée.
- **Conjoint.** Le conjoint d'une entité de Np ne garde l'ancrage du pont que si la tête était elle-même une graine
  avant l'amendement (hors sujet œuvre d'un pont, hors portée de récit), à chaque maillon (« À gauche, l'image et le
  texte montrent un lion » : texte reste `non_ancre`).
- **Coréférence.** La fermeture par apposition ou copule n'ajoute pas à Np une entité qui est elle-même une ancre de
  base (« On voit un lion, image de la force » : lion reste `represente` ; « Portrait de Louis XIV, image du pouvoir
  absolu » : Louis XIV reste `represente`). Le denarius, ancré par rien, reste dans Np.
- **study, étude, sketch, esquisse** sont dans Np seulement : ils deviennent `non_ancre` mais ne créent aucune ancre
  (« Study of a lion. » reste à 0 code ; « Vasari a écrit une étude du siège de Florence » : rien d'ancré).
- **Test de monotonie** : sur un corpus fixé (phrases des tests D0-b et D-r, contre-exemples de la revue), l'ancrage
  avec amendement est inclus dans l'ancrage de la base (commit de fusion avec main, interpretation.pl sans
  amendement).

**Mesure sur de vraies notices** (`/home/user/donnees/etudes/chantier_r_2012/`, privé ; empreintes et protocole
archivés). 240 textes tirés avec une graine fixée : Cleveland Museum of Art (CC0, anglais) et Joconde (Licence
Ouverte 2.0, français), 40 par langue et par strate : cartel (substitut : courte description), notice, description
mixte. Chaque texte est passé avec son genre (R : ancrage requis) et comme description (D). 120 codes tirés dans ce que
R garde et 120 dans ce que R retire, jugés à l'aveugle (sans condition ni moteur) par deux annotateurs indépendants
(accord brut 236/240 ; les 4 écarts opposent `juste` et `indéterminé`).

| | R garde | R retire |
|---|---|---|
| codes ≥ conditionnel | 7 716 (145 textes sur 240) | 32 338 |
| justes (deux annotateurs) | 3/120 = 2,5 % [0,9 ; 7,1] | 4/120 = 3,3 % [1,3 ; 8,3] |
| motif des faux : « absent » (rien dans le texte) | 104 | 101 à 104 |
| motif des faux : « hors image » | 3 à 4 | 6 |
| motif des faux : « sens » | 5 à 6 | 2 à 6 |

Lecture :
- **Sur de vraies notices, la précision est d'environ 3 %, avec ou sans ancrage requis.** Presque tous les faux sont
  « absents » : le code n'a rien de commun avec le texte. C'est la surgénération du codage libre déjà vue en c5, non une
  erreur d'ancrage ; les faux « hors image », que l'ancrage vise, sont rares dans les deux populations.
- L'ancrage requis retire environ 80 % des codes sans changer la précision ; il retire aussi des codes justes
  (estimation pondérée : environ 1 070 sur 32 338, intervalle large).
- **Conséquence : aucun genre documentaire (cartel, notice, mixte) n'est qualifiable pour l'entraînement en l'état.**
  La priorité est la fidélité de la compilation, des alignements et de la sélection des sens (arbitrages du 20/12,
  § 1), non l'ancrage. Les réserves (a), (b), (d), (e), (f) sont rares dans ce corpus (11 textes sur 240 par motifs
  mécaniques ; (b), (d), (f) : 0).
- Limites : annotateurs de la même famille de modèles, sans contre-annotation humaine ; strate « cartel » substituée ;
  unité de tirage le code (un document riche pèse plus) ; base de travail dont l'index est accepté périmé.

## 5. Études séparées (bornées)

| étude | question | mesure et borne |
|---|---|---|
| **Q-R5** désignation conventionnelle | un nom d'épisode dans une description (« le Sacrifice d'Isaac ») : quand désigne-t-il l'épisode plutôt que l'événement figuré ? Et où le moteur présume-t-il l'accomplissement (audit R1A, § 5 : nom compilé `type(e,sacrifice)`, hyperonymie WordNet sacrifice ⊑ kill) ? | relevé, sur le banc R de développement, des codes dont l'appui passe par un nom d'épisode ou par une hyperonymie d'accomplissement ; aucune lecture (b)/(c) hors du canal exploratoire. Décision ensuite, avec ses options |
| **Q-R13 (b)** passé narratif | `non_ancre` pour le passé narratif sans ancrage visuel : quel coût de rappel ? | X1/X2 sur le banc R de développement, avec et sans ; comparaison avec les sondes ; rapport sans changement du défaut |

### 5.1 Résultats du 20/12 (arbitrages du 20/12, § 9)

Protocoles fixés avant toute exécution : `/home/user/donnees/etudes/chantier_r_2012/etudes_s9/PROTOCOLES.md`
(sha256 3a7c383a…, archivé). Aucune étude ne change le défaut du moteur. Jugements à l'aveugle par deux annotateurs
indépendants (même famille de modèles, sans contre-annotation humaine) ; désaccords adjugés par l'orchestrateur.

**E1, désignation conventionnelle et accomplissement présumé (Q-R5).** Banc R de développement (66 documents) et
15 sondes ; 13 383 codes ≥ conditionnel. 13 codes seulement (0,1 %) s'appuient sur un nom d'épisode compilé en type
d'événement ou sur une hyperonymie d'accomplissement : 71C131 par « le sacrifice d'Isaac » (2 sondes), 43C1131 par
sacrifice ⊑ kill, 31E1 par fall ⊑ die (2), et 8 par polysémie (« sang » → assassinat, « end », « rest » → death,
« cadavre » → mort). **Aucun des 13 n'est un accomplissement affirmé par le texte** (12 et 11 « non », 1 et 2
« indéterminé » ; accord 12/13). La présomption est rare mais toujours fausse là où elle agit : elle a désormais une
cible mesurée (§ 4.3 attendait cette cible). Classement mécanique et jugements : `etudes_s9/E1/`.

**Q-R5, variantes de correction mesurées (21/12).** Diagnostic des 13 codes : 2 (71C131) sont la lecture
compositionnelle du nom d'épisode lui-même, sans aucun accomplissement inféré (le code *est* l'épisode) : ce ne sont
pas des présomptions ; 3 viennent d'une hyperonymie d'accomplissement (fall ⊑ die, sacrifice ⊑ kill) ; 8 d'une
polysémie lexicale (un sens supposé du mot, hypothèse `lecture_sens` déjà dite dans la preuve). Trois plafonds de
statut, posés dans `codage.pl` après le vérificateur (noyau, vérificateur et oracle inchangés), ont été mesurés sur le
même lot de 81 documents :

| variante | codes retirés | dont des 13 | pertes `exact` / `generalisation` (258) |
|---|---|---|---|
| V1, hyperonymie d'accomplissement | 3 | 3 | 0 |
| V2, V1 + lecture supposée sur un atome d'accomplissement | 28 | 11 | 0 |
| V3, V2 + nom d'épisode | 30 | 13 | 0 |

Sur le banc, aucune perte (borne supérieure ≈ 1,4 % à 95 %), mais le banc ne contient aucun nom d'épisode légitime en
position de type. Sur des témoins construits, V2 et V3 retirent des appariements justes (« The assassination of
Caesar » → 44G5111, « Caïn tue Abel » → 31E1, « La décapitation de saint Jean Baptiste » → 44G34) ; V1 les garde. Toute
variante active par défaut change la référence figée de `test_d_r_recit` (`r3_sortie_identique`), qu'aucun agent ne
re-fige d'après une sortie du moteur. Conclusion : pas de correction par défaut maintenant. V3 est écartée (elle
retire la lecture compositionnelle, contre Q-R5 (a)). V1, seule variante sans perte sur les témoins, sera mise en
œuvre avec `ancrage/2` (§ 4.3), comme option désactivée par défaut, sortie identique à l'octet sans elle, sous une
raison nommée ajoutée au protocole et avec revue ciblée ; V2 reste une mesure de polysémie, pas une règle. Retirer un
code ne corrige pas la lecture : seul l'aspect dira qu'une chute n'est pas une mort. Proposition, patch non fusionné,
listes et comparaisons : `etudes_s9/QR5/` (branche `donnees/banc-graphes`).

**E2, aspect : passé narratif sans ancrage visuel (Q-R13 (b)).** Option expérimentale `--experience passe_narratif`,
désactivée par défaut (sortie identique à l'octet sans elle ; relue ; conditionnel et subjonctif exclus après relecture ;
`docs/INTEGRATION_NOYAU.md`). Mesurée avant l'exclusion du conditionnel, sur le banc R de développement : 522 codes
retirés sur 13 383 (3,9 %), aucun ajouté ; 514 retraits hors étalon, 1 surspécification, **7 pertes sur 258 codes
`exact` ou `generalisation` (2,7 % [1,3 ; 5,5])**, dont 6 viennent de l'étiquetage de l'analyseur (participe ou présent
étiqueté passé fini : « seated », « joined », « surround » ; « lit » de « lire » est un autre cas connu) et 1 d'un vrai
passé composé. X-desc inchangé (0 `represente` en portée d'un marqueur). Précision stricte sur le banc :
0,0192 → 0,0195. Lecture : le gain n'est pas mesurable sur l'étalon (presque tous les retraits sont hors étalon) et
les pertes dépendent surtout des traits morphologiques de l'analyseur. L'option reste expérimentale ; en faire un
défaut demanderait un jugement des retraits et une décision. Limite (revue de la PR 74, B3) : « aucun ajouté »
vaut pour les portées ; au niveau des statuts du noyau, l'option peut faire monter un statut par la non-monotonie de la
négation (une assertion niée qui cesse d'être `represente` ne réfute plus : « Un agnelet dort. Le berger partit sans
agneau. », `type(v(x), agnelet)` : contradictoire sans l'option, établi avec). Compte sur le banc (sorties existantes, 81 documents) : 0 montée,
2 descentes (`conditionnel` vers `non_certifie`, B018 31A35 et B046 44A5, hors étalon) sur 12 908 codes communs. Ce
zéro est sans garantie générale : le banc n'a presque aucun code `etabli` ni `contradictoire`. Détail :
`etudes_s9/E2/RESULTATS.md` § 7.

**E3, iconographie contre texte (Q-R14, X-ic).** 20 épisodes figés sans le banc (12 bibliques, 8 des *Métamorphoses* ;
rang par nombre d'œuvres Wikidata ; critère d'« épisode » écrit et appliqué notation par notation). Sources : Louis
Segond 1910 et KJV (domaine public, eBible.org) ; Ovide latin (Magnus 1892) et anglais (More 1922) de Perseus (CC BY-SA
3.0 sur la page, mention non commerciale dans l'en-tête TEI) ; français de Nisard 1850 (Wikisource, CC BY-SA 4.0).
Ces trois sources sont remplacées depuis le 22/12 par des éditions du domaine public (voir plus bas) ; les jugements
X-ic ne sont pas refaits. 190 faits atomiques tirés des libellés Iconclass (notation et sous-notations
directes). Accord des annotateurs 173/190 (κ = 0,81). Après adjudication : 131 appuyés, 42 non appuyés, 6 contredits,
11 indéterminés. **59 faits sur 190 (31,1 % [24,9 ; 38,0]) n'ont pas d'appui dans le texte source**, dont 48 non
appuyés ou contredits (25,3 % [19,6 ; 31,9]). Les faits de « représentation » (8/8) et la plupart des objets sont des
conventions de figuration ; les contradictions portent sur des circonstances (« Marie est seule », « l'ange n'est pas
là », « le Christ seul »). Un fait dépend de la version (Judas : « payèrent » LSG, « covenanted » KJV). Cela confirme
Q-R14 (a) : les faits d'Iconclass relèvent d'`iconographie(E)`, jamais de `recit(E, V)`.

**N, prototype narratif (Q-R6).** `/home/user/donnees/ressources/n_prototype/` : schéma, 4 541 faits `recit(E, V)` sur
les 20 épisodes et toutes les versions, 43 divergences entre versions, statut `connaissance_non_attestee`. Contrôle
indépendant d'un échantillon stratifié : 236/240 fidèles au passage (98,3 % [95,8 ; 99,4]) ; écarts : un ordre du
discours pris pour l'ordre des événements, une fusion de deux passages d'évangiles harmonisés, un accompli tiré d'un
futur. Aucun accomplissement présumé d'un nom d'épisode dans l'échantillon. Limites : granularité inégale (de 43 à 412
faits par version), passages d'Ovide mal bornés pour 5 épisodes, références anglaises par rang de ligne. Aucun lien avec
le moteur ; aucune extension avant une mesure d'utilité, dont le protocole reste à écrire.

**Lecteur : analyses cycliques et identifiants en double.** Une analyse en dépendances dont les têtes forment un cycle
pouvait faire boucler l'ancrage v2 (`mondes.pl`) et, ailleurs, le lecteur (ou déborder la pile) ; beaucoup d'analyses
cycliques terminaient pourtant (91 sur 150 dans la revue de la PR 74). Elles sont désormais **toutes** refusées à
l'entrée (`jetons/2`) par une erreur de document au contexte clos ; le lot continue. Une phrase dont deux jetons ont le
même identifiant est refusée de même (`analyse_jetons_en_double(S, I)`), parce que la tête d'un identifiant n'y est
plus définie. Le contrôle est linéaire en nombre de jetons. Aucune analyse réelle observée n'est mal formée ; une tête
absente reste tolérée (sûre en v1 ; la v2, qui ne sert qu'à la comparaison, y échoue ouverte).

**X-ic bis, nature des écarts entre récits sources et conventions (22/12).** Les 59 faits sans appui ne forment pas
une seule catégorie. Typologie à deux classements indépendants (accord 48/59, κ = 0,78, 11 désaccords adjugés) : 15
attributs, gestes ou figures conventionnels ; 8 absences de composition (« Marie seule ») ; 7 traditions ou autres
sources ; 7 énoncés sur la représentation ; 7 appuis hors du passage retenu (artefact du protocole : en les tenant pour
appuyés, 27,4 % [21,5 ; 34,1] au lieu de 31,1 %, chiffre publié inchangé) ; 6 instants non narrés ; 4 interprétations
théologiques ; 2 rôles inférés ; 2 imprécisions du libellé ; 1 lieu ajouté. Les 6 contradictions de X-ic sont toutes
des absences de composition : les transférer dans N y écrirait des faits faux. L'écart se concentre dans les
sous-notations (36 % de leurs faits sans appui, contre 12,5 % pour la notation de l'épisode) : ce qui distingue une
variante iconographique est souvent ce que le texte ne dit pas. Relation avec N, représentée sans transfert : 113 des
131 faits appuyés ont un fait N correspondant (44 exacts). Limite relevée : la découpe des libellés retire le renvoi
`~`, qui peut fixer le sens de l'assertion (F066) ; jugement conservé. Détail : `etudes_s9/XIC2/` (`RAPPORT.md`).

**Utilité de N : protocole figé avant mesure (22/12).** Usages consultatifs seulement, dans le canal exploratoire :
reconnaissance d'épisode (U1), signalement d'un écart au récit, sans retrait ni baisse de statut (U2), choix d'une
sous-notation (U3, hypothèse nulle attendue d'après X-ic bis). Critères fixés d'avance ; aucune extension de N au-delà
d'une vingtaine d'épisodes sans nouvelle décision. `etudes/chantier_r_2012/utilite_n/PROTOCOLE.md` (sha256 f0410c4e…).

**Utilité de N : résultat (22/12), exploratoire et défavorable.** Population de 26 documents du banc R, dont 6
positifs seulement (les 240 notices n'ont pas d'étalon de développement) : aucun seuil applicable. Sur 26 épisodes
ajoutés par l'appariement, aucun n'est dans l'étalon du document ; le bon épisode n'est candidat que pour 1 positif sur
6, déjà rendu par le moteur. La règle figée compte des prépositions comme événements (12 ajouts n'ont pas d'autre
appui) ; jugement à l'aveugle non lancé, faute de cas qui puissent satisfaire le critère. Conclusion du protocole :
pas d'extension de N. Une mesure concluante demanderait des épisodes étalonnés en nombre et une règle v2 évaluée sur
une population non vue. `utilite_n/RESULTATS.md`, `DEFAUTS.md`.

**Sources d'Ovide du domaine public (décisions de la propriétaire du 22/12).** Les versions Perseus (latin, anglais)
et la transcription Wikisource de Nisard (CC BY-SA) sont remplacées : latin Magnus 1914 (scan Internet Archive, OCR
corrigé, relu vers par vers : 2 ponctuations corrigées), anglais Riley 1851 (Project Gutenberg, domaine public aux
États-Unis), français Nisard 1850 retranscrit du scan (relu : 1 graphie corrigée, un paragraphe hors bornes retiré).
Défauts des anciens passages révélés : latin Perseus décalé d'un vers (97CC6) et privé de III 251-252 (97C1). N v2 :
4 472 faits (Bible inchangée ; latin et anglais refaits ; français vérifié sur la nouvelle transcription, 30 citations
corrigées et 6 références réparées). Contrôle indépendant d'un échantillon stratifié de 240 faits : 237 fidèles
(98,8 % [96,4 ; 99,6]), 3 partiels, tous des rôles ; un fait infidèle hors échantillon retiré (Vénus agent d'une
métamorphose sur le seul « dit-elle »). Limite : Riley ajoute des mots entre accolades, perdues dans le texte source ;
169 citations en contiennent, 8 faits ne reposent que sur un mot ajouté (`MOTS_SUPPLEES.tsv`, signalé sans retrait).
Ressources : `ressources/ovide_domaine_public/`, `ressources/n_prototype/v2_domaine_public/`.

**Suite proposée.** `ancrage/2` et le lot D-p, avec la règle V1 de Q-R5 en option désactivée par défaut (mesure
avant/après sur le même lot) ; la mesure d'utilité de N avant tout enrichissement.

## 6. Fichiers

- Registre : `docs/REGISTRE_DECISIONS.md`, § XIII.
- Étude : branche `donnees/banc-graphes`, `etudes_1812/chantier_recits/`.
- Mesures des lots : sous `/home/user/donnees/`, archivées sur `donnees/banc-graphes` (`etudes_1912/chantier_r/`).
