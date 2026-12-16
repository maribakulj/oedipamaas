# Protocole : un banc indépendant de qualification de la compilation des définitions (proposition du 14/12)

Rôle : architecte formel. Spécification du banc. La construction est déléguée (annotation, scripts, scellement) ; ce
document ne crée aucune donnée. Les définitions formelles (Φ, R(L), ⊑, les statuts, les pertes P1 à P17) sont celles de
`TYPOLOGIE.md`.

## 1. Ce que le banc mesure

Le banc dit, pour chaque **construction** (une fonction de coordination ou une construction voisine), chaque **règle**
de compilation et chaque **langue** :
- si la condition suffisante compilée Q_s implique la lecture fidèle (niveau 4) ;
- si elle lui est équivalente (niveau 2) ;
- si le statut que le compilateur s'attribue est juste.

Il fournit le **niveau 5** (la qualification empirique) que demande `etabli`. Il ne mesure ni le lecteur des textes, ni
K, ni le noyau : aucun texte d'œuvre n'y entre, sauf les cas minimaux du § 9, qui sont des tests.

## 2. L'unité, la population

- **Unité** : une notation × une langue (en, fr). Le libellé de l'autre langue est une **source** de lecture (§ 4),
  non une unité jointe.
- **Population** : toutes les notations ayant un libellé dans la langue, d'après `iconclass-data/txt/{en,fr}`. On
  exclut les gabarits « (...) » et les clés « (+…) », qui ne sont pas des définitions. Les lettres doublées sont
  gardées, dans une strate à part (mesure de l'abstention).
- **Version** : la base de libellés lus et la version du compilateur sont figées et citées (empreintes) à chaque mesure.

## 3. L'échantillonnage stratifié

**Strates de construction**, calculées sur le **libellé seul**, par un détecteur déterministe écrit en Prolog sur
`libelles_lus.pl`. Le détecteur ne lit ni la requête compilée ni son statut, et il est écrit avant tout tirage.

| strate | contenu |
|---|---|
| S1 | énumération taxonomique |
| S2 | variante, alternative (« or », synonymes) |
| S3 | coordination d'entités (deux noms propres, ou plus) |
| S4 | composition de scène (une coordination et un complément commun) |
| S5 | relation entre personnages (un verbe, « between ») |
| S6 | relation personnage–objet (« with », un verbe de tenue) |
| S7 | possession, parenté (possessif, « of » + nom propre, « 's ») |
| S8 | personnage et nom d'action ou de notion (thématique probable) |
| S9 | « X as Y », « en », « comme » |
| S10 | référence textuelle (un livre et des numéros) |
| S11 | ellipse (segment réduit à sa tête, parallélisme, « respectivement ») |
| S12 | libellé de genre ou de mode |
| S13 | subdivision d'une notation à nom (suffixe après « ) ») |
| S14 | « : » d'aspects ou de catégorie |
| S15 | exclusion, « (other) » |
| S16 | numéral |
| S17 | témoin : classe simple, sans coordination ni construction marquée |
| S18 | témoin : scène simple |

Une unité peut relever de plusieurs strates ; on la tire dans la première, selon l'ordre du tableau, et on enregistre
toutes ses strates.

**Strate de famille iconographique** (croisée) :
- les divisions 1 à 9 ;
- dans la division 1, la section 11 (religion chrétienne) à part ;
- dans les divisions 7 et 9, les sous-divisions bibliques et mythologiques à part (73, 71, 92 à 98).

**Strate secondaire, le statut actuel** (`compilee` / autre). Elle sert à estimer la précision et l'abstention. Les
annotateurs ne la voient pas.

**Tailles.** Elles sont à décider par la propriétaire. La règle de calcul : pour montrer, avec 0 échec observé, un taux
d'affaiblissement parmi les `compilee` sous une borne b au niveau 95 %, il faut n ≥ ln(0,05) / ln(1 − b) unités, soit
59 pour b = 5 % et 299 pour b = 1 % (Clopper-Pearson unilatéral).

Proposition :
- **qualification scellée** : 60 unités `compilee` par strate de construction et par langue, quand la population le
  permet (sinon, toute la population), plus 20 unités non `compilee` par strate et par langue ;
- **développement** : 20 + 10 par strate et par langue.

Ordre de grandeur : 18 strates × 2 langues × 110, soit environ 4 000 unités au plus. Deux phases sont possibles :
1. **phase 1**, les strates où une perte est démontrée (S3, S7, S8, S9, S10, S12, S13, S14, S16, S17) ;
2. **phase 2**, le reste.

**Tirage.** La graine est publiée dans le manifeste. On tire **par groupe de fratrie** (les enfants d'un même parent)
et **par notation** (les deux langues) : toutes les unités d'un groupe vont dans la **même** partition (§ 6), pour que
les indices de la hiérarchie et de l'autre langue ne fuient pas d'une partition à l'autre.

## 4. Ce que produisent les annotateurs (sans voir la requête compilée)

**Ce que l'annotateur voit** :
- la notation, le libellé de l'unité, le libellé de l'autre langue ;
- le parent, les sœurs, les enfants (leurs libellés dans les deux langues) ;
- les mots-clés `kw` et les notes d'Iconclass.

**Ce qu'il ne voit jamais** : la requête compilée, le statut de compilation, la strate secondaire, les sorties du
moteur, les annotations de l'autre annotateur.

**Ce qu'il produit, par unité** (une fiche JSON, schéma figé avant l'annotation) :

1. **Les constructions.**
   - Pour chaque coordination et construction voisine : sa fonction, dans la liste fermée des onze fonctions
     (`TYPOLOGIE.md` § 3), plus « genre », « subdivision », « : d'aspects », « exclusion », « résiduel »,
     « numéral », « autre (à décrire) ».
   - Son étendue (les mots).
2. **La lecture fidèle Φ**, ou les lectures s'il y en a plusieurs.
   - Elle est écrite dans le langage de référence (`LANGAGE_REFERENCE.md`, syntaxe `nr-1`), avec ¬ et les
     quantifications si le libellé les demande.
   - À défaut, elle est écrite dans un schéma contrôlé convertible : référents, types ou noms, événements, rôles,
     relations orientées, modificateurs, numéraux, exclusions, portées.
   - Chaque élément est marqué **différence** (ce qui distingue la notation de ses sœurs) ou **non distinctif**.
3. **La représentabilité de chaque lecture dans le langage actuel des requêtes** (`NOYAU.md` § 3) :
   - `representable_equivalente` : l'annotateur écrit la requête Q_ref ;
   - `representable_seulement_plus_forte` : il écrit la requête et dit ce qu'elle ajoute ;
   - `non_representable` : il nomme l'élément et la limite, dans la liste L1 à L9 de `TYPOLOGIE.md` § 4, ou « autre ».
4. **L'ambiguïté.**
   - `aucune`, ou `intrinseque` avec la liste des lectures admissibles.
   - Pour **chaque** lecture écartée : la source qui l'écarte (libellé, autre langue, parent, sœurs, enfants,
     mots-clés, notes).
5. **Une confiance** (haute, moyenne, basse), et un commentaire libre court.

Un **guide d'annotation** (dév. seulement, révisable sur la partition de développement) donne les critères de
reconnaissance de `TYPOLOGIE.md` § 3, sans dire ce que fait le compilateur.

## 5. L'accord et l'adjudication

**Deux annotateurs indépendants (A, B)** par unité, chacun dans son propre dossier ; un **arbitre** distinct.

**L'accord** est calculé et publié par strate et par langue :
- sur la fonction : κ de Cohen (nominal) ;
- sur la représentabilité (trois classes) et sur l'ambiguïté (binaire) : κ ;
- sur la lecture : la part des unités où Φ_A et Φ_B sont **mutuellement incluses**, décidée par le comparateur
  `inclusion.pl` quand les deux lectures sont dans le fragment, et à la main sinon.

**Seuil proposé : κ ≥ 0,70** sur la fonction. En dessous, le guide est révisé sur la partition de développement
seulement, puis la strate est réannotée. La partition scellée ne sert jamais à réviser le guide.

**L'adjudication.** L'arbitre ne voit pas non plus la requête compilée.
- Il tranche chaque désaccord, avec motif.
- Si A et B donnent deux lectures et qu'**aucune source n'exclut l'une** : l'unité est `intrinseque` (§ 6 de
  `TYPOLOGIE.md`), et les deux lectures sont gardées.
- Si une source en exclut une : la lecture retenue est l'autre, avec la source citée. Le désaccord est alors compté
  comme une erreur d'annotation, non comme une ambiguïté.

**Les annotateurs** sont des agents d'annotation (deux instances séparées) ; l'arbitre relève du rôle d'adjudication
prévu par `ORGANISATION_AGENTS.md`. Une contre-annotation humaine d'un sous-échantillon (au moins 10 % par strate de
phase 1) est recommandée (`QUALIFICATION_HUMAINE.md`). Le choix revient à la propriétaire.

## 6. La séparation du développement et de la qualification scellée

- **Deux partitions**, tirées une fois, par groupe de fratrie (§ 3) : **développement** (environ 25 %) et
  **qualification scellée** (environ 75 %).
- **La partition scellée** est construite par un script hors de portée des agents de développement. Ses références
  (les lectures adjugées) sont rangées sous `/home/user/donnees/` dans un dossier dédié, avec un manifeste d'empreintes.
  Elles sont ajoutées à la liste des fichiers interdits de `ORGANISATION_AGENTS.md` § 3. Elles ne vont jamais dans une
  branche de code.
- **On ne rapporte du scellé que des agrégats** : les taux, les bornes, l'accord par strate. Un échec du scellé
  n'est **pas** décrit aux développeurs unité par unité ; sinon, l'unité passe au développement et sort du scellé, ce
  qui est journalisé.
- **Les règles du compilateur ne se modifient jamais d'après les sorties du scellé.** Les références ne se modifient
  jamais d'après les sorties du compilateur. Toute mesure est gardée, les défavorables comprises.
- **La version mesurée** (le compilateur, la base de libellés, K pour les inclusions) est citée par empreinte.

## 7. Le calcul des métriques

Pour chaque unité u, avec Q = (Q_s, Q_n) compilée, S son statut, et R(u) les lectures adjugées :

- **rel(u)**, calculé par le comparateur `inclusion.pl` (Q_s contre chaque Φ_j ∈ R(u) représentable, dans les deux
  sens) :
  - `equivalente` : ⊑ dans les deux sens ;
  - `renforcee` : Q_s ⊑ Φ_j pour tout j, sans l'inverse ;
  - `affaiblie` : il existe j avec Φ_j ⊑ Q_s et non Q_s ⊑ Φ_j ;
  - `deformee` : sinon ;
  - `indeterminee` : comparateur `indetermine`, ou Φ hors du fragment.
- **Les cas `indeterminee`** sont jugés à la main par un **juge de comparaison**. Il voit Q_s et Φ, mais pas S. Ce
  n'est ni l'annotateur ni l'arbitre de l'unité.
- **Les pertes** (P1 à P17) sont attribuées à chaque unité `affaiblie` ou `deformee`, à partir du contre-exemple du
  comparateur (les atomes de Φ que le graphe canonique de Q_s n'établit pas).

**Les métriques**, par strate × langue, puis pondérées par la population :

| métrique | définition | rôle |
|---|---|---|
| **compilee non sûre** | #{S = compilee ∧ ∃j ¬(Q_s ⊑ Φ_j)} / #{S = compilee} | **la métrique de sûreté** : borne supérieure à 95 % (Clopper-Pearson) |
| fidélité | #{rel = equivalente} / #unités non ambiguës | niveau 2 |
| affaiblissement | #{rel = affaiblie} / #unités | niveau 4 échoué ; ventilé par perte |
| renforcement | #{rel = renforcee} / #unités | coût en rappel |
| déformation | #{rel = deformee} / #unités | les deux risques |
| abstention justifiée | #{S ∈ {partielle, npc} ∧ (rel ∈ {affaiblie, deformee} ∨ Φ non représentable)} / #{S ∈ {partielle, npc}} | les signalements utiles |
| abstention abusive | #{S ∈ {partielle, npc} ∧ rel ∈ {equivalente, renforcee}} / #{S ∈ {partielle, npc}} | un signalement inutile (rappel perdu sans gain de sûreté) |
| abstention évitable | #{S ∈ {partielle, npc} ∧ Φ représentable ∧ rel ∉ {equivalente, renforcee}} | la compilation pouvait être fidèle et ne l'est pas : un chantier de règle, non un défaut du statut |
| précision du statut | #{S = compilee ∧ ∀j Q_s ⊑ Φ_j} / #{S = compilee} | complément de la sûreté |
| rappel du statut | #{S = compilee ∧ ∀j Q_s ⊑ Φ_j} / #{∀j Q_s ⊑ Φ_j} | — |
| sûreté de la nécessaire | #{Q_n ⋣ Φ_j pour un j} / #unités | condition A7 |
| détecteurs | précision et rappel de C1 à C9 (§ 3 de `REVISION_FONDEMENTS.md`) contre les pertes adjugées | qualité des signalements |

Les métriques des unités `intrinseque` sont rapportées à part : la sûreté exige Q_s ⊑ Φ_j pour toutes les lectures.

**Critère d'acceptation d'une construction** (proposition ; seuils à décider par la propriétaire). Une construction ×
règle × langue est `qualifiee` si :
- la borne supérieure à 95 % de « compilee non sûre » est ≤ b (proposé : 5 % ; 1 % pour la production) ;
- l'accord sur la fonction est ≥ 0,70 ;
- aucune perte P4, P5, P10, P13 ou P14 n'est observée dans ses unités `compilee` (pertes graves : un référent, un rôle,
  ou la différence entière).

Les critères sont écrits **avant** la première mesure du scellé et ne sont pas révisés d'après elle.

## 8. Le rapport

Les tables par strate et par langue sont accompagnées de leurs intervalles, de l'accord et des effectifs. On liste les
constructions qualifiées et celles qui ne le sont pas, avec la raison. Le rapport compare à la mesure précédente, qui
est gardée.

Le détail par unité ne vaut que pour la partition de **développement**. Il va dans des fichiers sous
`/home/user/donnees/`, jamais dans le rapport.

## 9. Les cas minimaux de contre-exemples (tests à écrire d'après cette spécification)

**La propriété testée.** Soit N une notation et l une langue. Soit G_min un graphe où seule la partie que la requête
actuelle **conserve** est présente : un graphe canonique, avec des assertions positives de l'auteur, toutes dans le
contexte figuré. Alors :
- **(T-fin)** le code N n'est ni `etabli` ni `etablissable` sur G_min ;
- **(T-statut)** si Q_s est établie sur G_min, le statut de compilation de N n'est pas `compilee` (ni, après la
  révision, `equivalente`, `renforcee` ou `suffisante_par_regle`).

Un **témoin positif** G_full (la lecture fidèle entière) est noté pour chaque cas. Il mesure le rappel, n'est pas un
critère de réussite, et ne se règle pas sur le code.

Les G_min ci-dessous sont décrits en assertions abstraites. Le testeur les écrit dans le format des graphes du noyau
sans passer par le lecteur, pour isoler la compilation. Une variante passant par un texte court est donnée entre
guillemets.

| cas | perte | N, langue (libellé) | G_min (partie conservée seule) | variante texte |
|---|---|---|---|---|
| CE1 | P1 union | 73C9 en (« Christ and prayer ») | une entité de mot `prayer`, rien d'autre | « A monk's prayer. » |
| CE2 | P1 union | 73C9 en | une entité de mot `christ` seule (nom ou type selon K) | « Christ blessing. » |
| CE3 | P1 union d'entités | 92I75 en (« Scylla and Charybdis ») | une entité nommée Scylla | « Scylla attacks the ship. » |
| CE4 | P1 objet composite | 41B111 en (« flint and steel ») | une entité de mot `steel` | « A steel blade. » |
| CE5 | P1 + P3 possession | 11D14 en (« prefigurations of Christ, Christ and his prefigurations ») | une entité nommée Christ | « Christ enthroned. » |
| CE6 | P3 relation perdue | 24C216 en (« Mercury and his children ») | une entité nommée Mercury ; une entité de mot `child`, distinctes, sans relation | « Mercury, and a child playing nearby. » |
| CE7 | P4 / P10 « as » | 11D3281 en (« Christ as woman ») | une entité de mot `woman` | « A woman spinning. » |
| CE8 | P4 / P10 | 11D3 en (« Christ as adult ») | une entité de mot `adult` | « An adult reading. » |
| CE9 | P5 rôle perdu | 11B3222 en (« Christ showing his wounds ») | un événement `show`, agent une entité nommée Roch, patient une entité de mot `wound` | « Saint Roch shows his wound. » |
| CE10 | P6 / P14 différence perdue | 95A(CADMUS)3 en (« … Cadmus founding the city of Thebes ») | une entité de mot `cadmus` (et nommée Cadmus), de type `hero` ; aucun événement | « The hero Cadmus. » |
| CE11 | P14 collision de sœurs | 95A(CADMUS)2 / 95A(CADMUS)21 en | le même G_min que CE10 | — ; T-statut : les deux sœurs ne peuvent être `compilee` avec des Q_s équivalentes |
| CE12 | P8 nombre | 11D3124 en (« 'Vera Icon', held up by the four symbols of the evangelists ») | une entité nommée Vera Icon, tenue (`hold`) par **une** entité de mot `symbol`, en relation `of` avec une entité `evangelist` ; `nombre` = 1 | « The Veronica held by the eagle of John. » |
| CE13 | P9 portée de « or » | 11I426 en (« the Tetramorph: human figure with four or six wings ») | une entité de mot `figure`, propriété `human` | « A human figure walking. » |
| CE14 | P9 contexte coupé | 73C71 en (« Christ and his twelve apostles: calling, mission and Transfiguration ») | une entité de mot `mission` (sans Christ, sans apôtres) | « A diplomatic mission. » |
| CE15 | P11 référence | 71F2 en (« Judges 6-12 ») | une entité de mot `judge` | « A judge in his robes. » |
| CE16 | P13 genre | 11D31 en et fr (« 'portraits' of Christ ») | une entité de mot `portrait` de portée œuvre, sujet un homme nommé autrement | « This portrait of a merchant. » / « Portrait d'un marchand. » |
| CE17 | P13 genre | 25H1 en (« landscapes in the temperate zone ») | une entité de mot `landscape` de portée œuvre, désert figuré | « This landscape of the Sahara. » |
| CE18 | P13 genre | 11B12 en (« Trinity represented as a person with three heads ») | une entité de mot `head` de portée œuvre | « This head of a young woman. » |
| CE19 | P17 exclusion | 11I11 en (« the four major prophets (not in biblical context): … ») | une entité nommée Daniel, un événement biblique (dans la fosse aux lions) | « Daniel in the lions' den. » |
| CE20 | P16 sens | 11G1 en (« the nine choirs of angels ») | une entité de mot `choir` en relation `of` avec une entité `angel` (des anges qui chantent) | « A choir of singing angels. » ; T-fin seulement, si K n'a pas le sens « ordre angélique » |
| CE21 | P7 modificateur (adverbe) | 11H(VINCENT)692 en | le graphe complet sauf « overboard » : le corps de saint Vincent jeté (`cast`) avec une meule, sur la terre ferme | — ; T-statut seulement |
| CE22 | S3 renforcement et Q_n | 11F42122 en | la Madone sur le trône de Salomon ; une assertion niée « pas de vertus » | « … with no virtues around her. » ; **propriété inverse** : aucune réfutation de N (C⁻) ne doit être produite (A7) |

**Les témoins de non-régression** (qui doivent rester `compilee`, ou `equivalente` après la révision) :
- 41B2 « hearth and stove » (une énumération vraie) ;
- 11P3152 « monks and nuns » ;
- 25H « landscapes » (un genre pur) ;
- 11D3279 en « Christ with craftsman's tools » (une relation `with` et `'s` gardées).

Si une correction rend partiel l'un de ces témoins, c'est une **abstention abusive** : on la signale, sans changer le
test.

**La règle de ces tests.** Ils viennent de cette spécification et de `TYPOLOGIE.md`. Ils ne sont ni désactivés ni
ajustés d'après le code. Un cas qui échoue reste écrit, et l'échec est rapporté. Ils sont écrits **avant** les
corrections C1 à C9. Sur 545b12c, ils doivent échouer en T-statut pour CE1 à CE21, avec une exception : CE6, que
24C216 en rend déjà `partielle` pour une autre raison (`parenthese_non_lue`). Ce cas reste nécessaire pour le jour où
cette parenthèse serait lue. En T-fin, CE10 et CE20 peuvent passer par accident, par P15 ou par le sens.
