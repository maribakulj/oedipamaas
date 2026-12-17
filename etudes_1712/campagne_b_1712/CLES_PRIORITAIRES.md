# Campagne B : clés prioritaires de désignation (dossier préparatoire, 17/12/2026)

> **Rien dans ce dossier n'est une attestation.** Aucun relecteur n'est désigné, aucune liste d'individus n'a été relue, aucune clôture n'est attestée. Le fait qu'un individu soit nommé dans une ressource ne dit rien de l'exhaustivité d'une désignation (F-1, décision du 17/12). Ce document identifie des clés, des candidats, des sources et des ambiguïtés ; il ne ferme aucune liste.

Rôle : `researcher`. Contrat : décision de la propriétaire du 17/12 sur F-1, campagne B. Aucune référence scellée, aucun jeu indépendant, aucun script de construction de qualification n'ont été ouverts ; aucun fichier du dépôt n'a été modifié. Données et scripts : `sources/` (voir `sources/MANIFESTE.md`). Rédigé avec des requêtes web génériques (`sources/requetes_web.md`).

## 1. Ce que « clé » veut dire ici

Le moteur appelle **clé** un nom propre normalisé (`normaliser_nom/2` : capitales, quelques accents retirés, espaces simples ; « Jérôme » devient JEROME) et la désignation d'un nom dans une langue est le couple (langue, clé) : `designe(L, Cle, I)` et `exhaustif(designe(L, Cle))` (docs/NOYAU_0_4.md, § 6 ; `oedipamaas/socle/noms_propres.pl`). C'est le sens retenu ici.

**Écart avec la consigne.** La consigne parle de « clés Iconclass ». Iconclass a deux mécanismes proches mais différents (R02) : les *clés* au sens d'Iconclass, précédées du signe plus (`25F23(LION)(+12)`), qui nuancent une notation, et les **noms entre parenthèses** (`11H(JEROME)`, 11H pour les saints et 11HH pour les saintes, R03), que le compilateur du moteur lit pour produire les atomes `nom(…)`. Ce dossier part de ces atomes : une « clé prioritaire » est un couple (langue, clé du moteur) ; ses **notations Iconclass** (notation et libellé lus dans `iconclass.pl`) sont données comme ancres. Si la propriétaire voulait les clés `(+…)` d'Iconclass, la question serait différente (elles ne désignent pas d'individus) : à confirmer.

**Unité de travail : la famille.** Une famille regroupe les clés du moteur qui visent les mêmes individus (JOHN, JEAN, JOHN THE EVANGELIST, BAPTIST pour Jean). Le relecteur traite une famille d'un seul tenant : alias et distinctions se décident entre langues. On compte 48 clés (L, Cle) dans 29 familles (21 de personnes, 8 de groupes dénombrés).

## 2. Comment les clés ont été choisies

### 2.1 Données lues (hors jeu scellé)

| objet | quoi | empreinte |
|---|---|---|
| notations et libellés | `/home/user/donnees/base/iconclass.pl` (Iconclass, commit 0595358b…, CC0) | SHA-256 `a644bc56…debc1c` (conforme au manifeste local) |
| requêtes compilées | `/home/user/donnees/base/requetes_index.pl` (chaîne reconstruite le 15/12 ; **périmée** par rapport à `main` : 7 fichiers de code ont changé depuis, d'après `donnees/mesures/f26_f2_1712/RESULTATS.md`) | SHA-256 `65c7b649…b76e8f81a72` |
| banc de développement v3 | 216 cas, 1 494 textes (743 en, 751 fr) : sorties du moteur du 17/12 : `donnees/mesures/f26_f2_1712/brut/brut_dev_v3_avec_crochet.json` ; contrôle de partition : aucun cas de qualification (RESULTATS.md, § 2) | SHA-256 `29b06e48…d95b0` (conforme à `SHA256SUMS`) |

Le banc vertical (600 textes) n'est pas disponible ; l'échantillon au cinquième (120 textes, `textes_vertical_branche.json`) n'a pas servi à la fréquence : les sorties n'y gardent pas les noms lus. Une mesure de remplacement a été essayée puis écartée (§ 2.4).

### 2.2 Les mesures par clé (toutes recalculables : `sources/outils/lancer.sh`)

- **cas_dev** : nombre de cas (sur 216) où le moteur lit, dans au moins un texte de la langue L, un nom dont la clé est (L, Cle) ; **textes_dev** : nombre de textes (sur 1 494). C'est la fréquence « dans les bancs ».
- **hyp** : nombre de textes dont le noyau porte une hypothèse `designation_supposee` sur cette clé : c'est l'effet **observé** de l'absence de clôture sur un statut (les conclusions par nom sont alors conditionnelles).
- **S** : nombre de notations (de la langue L) dont la condition suffisante compilée contient la clé dans un atome `nom` **requis** (présent dans toute lecture de la formule : conjonctions, intersection des alternatives). Établir ces codes par la clé demande donc la désignation ; sans clôture, ils restent conditionnels. **N** : idem pour la condition nécessaire (un code qui peut être écarté si la désignation échoue). C'est l'effet **structurel** sur la fiabilité des annotations.

### 2.3 Critère de priorité

Une clé (L, Cle) est retenue si elle appartient à une famille de **personnes** ou de **groupes nommés** (nature jugée par le rédacteur, `sources/entrees_manuelles/typologie_cles.tsv`) et remplit l'une des trois conditions, appliquées dans cet ordre :

- **A (fréquence)** : cas_dev ≥ 3 et S ≥ 1 ; rang par (cas_dev, S) décroissants. 33 clés.
- **E (effet observé)** : sinon, hyp ≥ 1. 7 clés (ABRAHAM en, ISAAC en, ABEL en et fr, CAIN en et fr, MARGARET en).
- **B (groupe dénombré)** : clé d'un groupe nommé à effectif fixé, hors fréquence du banc, avec au moins 5 notations ; 8 clés, qui servent de cas de clôture par une liste que la source définit. Choix du rédacteur : cette condition n'est **pas** une mesure de fréquence.

Le script **refuse** une clé de la typologie qui ne remplit aucune des trois conditions. Les clés de lieux, d'objets et de techniques lues par le moteur (ANVERS, BIBLE, ROME, FLORENCE, FRESCO, ETCHING, etc.) sont écartées et listées en § 4 : c'est un choix de périmètre, à valider.

**Couverture de ce choix.** Les 48 clés touchent 3 442 des 41 397 couples (notation, langue) dont la condition suffisante exige un atome nom (8,3 %). Pour toucher 50 % de ces couples, un recouvrement glouton demande 322 clés ; 75 %, 782 ; 90 %, 1 267 ; 100 %, 3 153 (sur 7 770 clés distinctes). Ces chiffres sont structurels (Iconclass seul, aucune fréquence de corpus) : **la liste prioritaire est un début, pas une couverture**.

### 2.4 Limites de cette mesure

- **Le banc est écrit par des agents pour tester des phénomènes**, non tiré d'un catalogue réel : la fréquence d'une clé y reflète le plan de test (24 cas par famille de phénomènes). Une fréquence réelle exige un corpus de descriptions réelles, que ce dossier n'a pas.
- Le moteur lit comme « nom » des mots qui n'en sont pas (FRESCO, ETCHING, 17TH, BOOK, TAPISSERIE, BAPTIST) et fusionne parfois un nom commun avec un nom (ANGEL RAPHAEL) : la typologie corrige à la main, non le décompte.
- **Mesure essayée et écartée.** Sur le banc vertical (1/5), les requêtes de statut `etablie_sous_hypotheses` dont la formule contient une clé ne se rattachent pas à la présence de cette clé dans le texte (ex. KU KLUX KLAN, `etablie_sous_hypotheses` sur 29 textes) : le statut vient d'une autre alternative de la formule. Elle n'est donc pas utilisée.
- La compilation peut avoir changé depuis le 15/12 (base périmée) ; l'égalité des requêtes avec celles de `main` n'est pas vérifiée.
- Les 2 035 notations `11HH(…)` (saintes) et tout nom à lettres doublées sont **non compilées** (`lettres_doublees`, 9 559 lignes de requêtes dans l'index) : pour ces notations, la désignation par nom n'a aujourd'hui aucun effet sur le codage. Les clés de saintes du lot (F12, F16, F21) pèsent donc moins que leur fréquence n'indique, tant que ce point n'est pas levé.
- Hypothèse du rédacteur, non mesurée : la clôture se fera par famille et non par clé isolée.

## 3. Les 48 clés par rang

| rang | critère | famille | langue | clé | cas /216 | textes /1 494 | hyp | S | N | cas du banc (jusqu'à 3) |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | A | F01 | fr | VIERGE | 24 | 69 | 0 | 26 | 26 | co-017, ep-002, ep-006 |
| 2 | A | F01 | en | VIRGIN | 24 | 62 | 1 | 6 | 6 | co-017, co-023, ep-002 |
| 3 | A | F02 | fr | CHRIST | 23 | 78 | 0 | 251 | 221 | co-020, co-023, ep-005 |
| 4 | A | F02 | en | CHRIST | 22 | 66 | 3 | 504 | 391 | co-020, co-023, ep-005 |
| 5 | A | F03 | en | JOHN | 12 | 39 | 0 | 187 | 169 | co-002, co-022, ep-005 |
| 6 | A | F18 | en | PARIS | 11 | 36 | 0 | 74 | 74 | co-018, dc-009, dc-018 |
| 7 | A | F18 | fr | PARIS | 11 | 41 | 0 | 42 | 42 | co-018, dc-009, dc-018 |
| 8 | A | F04 | fr | JOSEPH | 10 | 26 | 0 | 251 | 251 | dc-012, dc-023, mn-014 |
| 9 | A | F04 | en | JOSEPH | 9 | 25 | 0 | 250 | 250 | dc-023, mn-010, mn-015 |
| 10 | A | F03 | fr | JEAN | 9 | 17 | 0 | 106 | 83 | co-002, pi-006, pi-014 |
| 11 | A | F05 | en | PETER | 6 | 19 | 0 | 125 | 122 | co-024, ep-010, ep-023 |
| 12 | A | F05 | fr | PIERRE | 6 | 19 | 0 | 123 | 115 | co-024, ep-010, ep-023 |
| 13 | A | F06 | fr | JEROME | 6 | 20 | 0 | 42 | 42 | ep-007, nr-007, pi-013 |
| 14 | A | F07 | fr | JUDITH | 6 | 17 | 0 | 29 | 24 | ee-009, nr-010, pi-021 |
| 15 | A | F08 | fr | HOLOPHERNE | 6 | 15 | 0 | 24 | 19 | ee-009, nr-010, pi-021 |
| 16 | A | F09 | en | TOBIAS | 5 | 10 | 0 | 48 | 47 | ee-005, ep-017, pi-001 |
| 17 | A | F09 | fr | TOBIE | 5 | 26 | 0 | 48 | 47 | ee-005, ep-017, pi-001 |
| 18 | A | F06 | en | JEROME | 5 | 16 | 0 | 41 | 41 | ep-007, pi-013, rq-004 |
| 19 | A | F07 | en | JUDITH | 5 | 21 | 0 | 29 | 24 | ee-009, mn-019, pi-021 |
| 20 | A | F10 | fr | HERODE | 5 | 14 | 0 | 27 | 27 | co-022, co-024, ep-013 |
| 21 | A | F01 | fr | MARIE | 4 | 15 | 0 | 265 | 255 | dc-012, mn-024, sa-004 |
| 22 | A | F11 | fr | MARTIN | 4 | 18 | 0 | 41 | 41 | co-007, mn-007, nr-004 |
| 23 | A | F12 | en | MARY MAGDALENE | 4 | 13 | 0 | 39 | 38 | ep-008, nr-001, sa-009 |
| 24 | A | F14 | fr | SALOME | 4 | 16 | 0 | 15 | 15 | co-022, ep-013, mn-009 |
| 25 | A | F13 | fr | RAPHAEL | 4 | 15 | 0 | 7 | 7 | ee-005, ep-017, pi-001 |
| 26 | A | F01 | en | MARY | 3 | 3 | 0 | 288 | 280 | mn-010, sa-004, sa-010 |
| 27 | A | F15 | fr | ABRAHAM | 3 | 12 | 0 | 163 | 163 | mn-006, nr-006, pi-005 |
| 28 | A | F03 | en | BAPTIST | 3 | 7 | 0 | 75 | 74 | ep-005, ep-013, rq-019 |
| 29 | A | F16 | fr | ANNE | 3 | 6 | 0 | 73 | 73 | nr-005, sa-010, sa-014 |
| 30 | A | F17 | en | MINERVA | 3 | 10 | 0 | 68 | 68 | ee-006, pi-009, rq-017 |
| 31 | A | F11 | en | MARTIN | 3 | 3 | 0 | 41 | 41 | co-007, nr-004, pi-003 |
| 32 | A | F08 | en | HOLOFERNES | 3 | 18 | 0 | 26 | 21 | ee-009, pi-021, rq-021 |
| 33 | A | F03 | en | JOHN THE EVANGELIST | 3 | 6 | 0 | 25 | 25 | nr-024, pi-010, pi-014 |
| 34 | E | F21 | en | MARGARET | 1 | 5 | 2 | 30 | 30 | mn-023 |
| 35 | E | F15 | en | ABRAHAM | 2 | 6 | 1 | 163 | 163 | mn-006, nr-006 |
| 36 | E | F20 | en | ISAAC | 2 | 5 | 1 | 90 | 87 | mn-006, nr-006 |
| 37 | E | F19 | en | ABEL | 2 | 7 | 1 | 39 | 39 | ee-017, ep-018 |
| 38 | E | F19 | fr | ABEL | 2 | 7 | 1 | 39 | 39 | ee-017, ep-018 |
| 39 | E | F19 | en | CAIN | 1 | 6 | 1 | 31 | 31 | ep-018 |
| 40 | E | F19 | fr | CAIN | 2 | 7 | 1 | 30 | 30 | ee-017, ep-018 |
| 41 | B | G01 | en | SEVEN SLEEPERS | 0 | 0 | 0 | 34 | 34 | — |
| 42 | B | G02 | en | FOURTEEN HOLY HELPERS | 0 | 0 | 0 | 30 | 30 | — |
| 43 | B | G03 | en | SEVEN MACCABEES | 0 | 0 | 0 | 30 | 30 | — |
| 44 | B | G06 | en | MUSES | 0 | 0 | 0 | 25 | 25 | — |
| 45 | B | G07 | en | DIOSCURI | 0 | 0 | 0 | 19 | 19 | — |
| 46 | B | G05 | en | SEVEN SAGES | 0 | 0 | 0 | 13 | 13 | — |
| 47 | B | G04 | en | THREE HEBREWS | 0 | 0 | 0 | 10 | 10 | — |
| 48 | B | G08 | en | CROWNED MARTYRS, FOUR | 0 | 0 | 0 | 5 | 5 | — |

Lecture : un rang élevé veut dire fréquent dans le banc (A) ou effet observé (E) ; les groupes (B) sont classés par S. Les effectifs des clés des groupes dans le banc sont nuls : leur priorité est structurelle.

## 4. Clés lues dans le banc et écartées, appariements manqués

### 4.1 Écartées (non éligibles : lieux, objets) ; avec fréquence, pour que l'écart reste visible

| langue | clé | cas | textes | hyp | S |
|---|---|---|---|---|---|
| fr | ANVERS | 13 | 39 | 0 | 2 |
| en | BIBLE | 6 | 16 | 0 | 4 |
| en | VENICE | 6 | 18 | 0 | 7 |
| en | ROME | 5 | 10 | 0 | 53 |
| en | SIENA | 5 | 15 | 0 | 2 |
| fr | BIBLE | 5 | 15 | 0 | 1 |
| fr | ROME | 5 | 24 | 0 | 87 |
| fr | VENISE | 5 | 22 | 0 | 4 |
| en | ANTWERP | 4 | 18 | 0 | 2 |
| en | COLOGNE | 4 | 18 | 0 | 2 |
| fr | FLORENCE | 4 | 14 | 0 | 49 |
| en | ENGLAND | 3 | 3 | 0 | 33 |
| en | HOURS | 3 | 16 | 0 | 1 |
| en | JERUSALEM | 3 | 4 | 0 | 160 |
| fr | EGYPTE | 3 | 13 | 0 | 66 |
| fr | FRANCE | 3 | 8 | 0 | 1 |
| fr | ITALIE | 3 | 3 | 0 | 5 |
| en | COLOSSEUM | 1 | 6 | 4 | 1 |

Si la propriétaire veut inclure les lieux, ROME (fr 87, en 53 notations), JERUSALEM (160) et FLORENCE (49) sont les plus lourds.

### 4.2 Appariements manqués (nom lu sans notation de même clé, alors qu'une variante de graphie en a)

| langue | clé lue dans le banc | cas | textes | notations de cette clé | variante qui en a |
|---|---|---|---|---|---|
| fr | JEAN-BAPTISTE | 5 | 21 | 0 | JEAN BAPTISTE : 109 |
| fr | MARIE-MADELEINE | 2 | 6 | 0 | MARIE MADELEINE : 39 |
| en | ANGEL RAPHAEL | 4 | 8 | 0 | RAPHAEL : 9 |

Ces trois lignes sont des **faits mesurés** (agreg.tsv) ; leur cause (normalisation des traits d'union, inclusion du nom commun) est du ressort du moteur, non de ce dossier. Pour la clôture, elles imposent de poser les variantes comme clés distinctes de la même famille.

## 5. Ambiguïtés transversales

1. **Une clé n'est pas un individu** (docs/SPECIFICATION_K.md, § 4) : PARIS, JEROME, JOHN, HEROD, ANNE couvrent plusieurs individus dans le banc ou les ressources.
2. **Accents.** `normaliser_nom` replie « Pâris » et « Paris » : une seule clé PARIS, alors que la clé de recherche de la spécification les distingue.
3. **Traits d'union et noms composés** : § 4.2.
4. **Clés parasites dans les listes de noms compilées** (faits vus dans `requetes_index.pl`) : la liste de noms de 11H(JOSEPH) est [CHRIST, JOSEPH, JOSEPH DE NAZARETH] (le libellé dit « père adoptif du Christ ») ; celle de 11H(JOACHIM) est [JOACHIM, MARY] ; celle de 11H(DENIS) est [DENIS, DIONYSIUS, PARIS] ; celle des Quatorze saints auxiliaires a 25 noms. Un atome `nom` est satisfait par un seul nom de sa liste : CHRIST, MARY ou PARIS suffisent à rapprocher ces notations. Cela touche le sens de toute clôture sur ces clés ; la correction éventuelle est une affaire de compilation, hors de ce dossier.
5. **Titre contre nom** : Vierge, Christ, Baptiste.
6. **Nom commun contre nom propre** : PIERRE, INNOCENTS ; **inscription contre désignation** : « MINERVA » sur une médaille (rq-017).
7. **FR/EN** : les alias entre langues sont à poser (Tobie/Tobias, Jérôme/Jerome/Hieronymus, Jean/John, Hérode/Herod, Pierre/Peter) ; chaque langue a ses clés et ses notations.
8. **Noms variables selon les bases** : le fil d'Iconclass R03 relève ADALBERT, ADALBERT OF EGMOND, ADALBERT VON EGMOND pour un même saint ; Iconclass lui-même laisse un nom libre entre parenthèses (R02, R03) : **Iconclass ne peut pas clore** les individus d'un nom, il en reçoit toujours de nouveaux.

## 6. Fiche par famille

Chaque fiche donne : clés (mesures du § 3), notations ancres (libellés lus dans `iconclass.pl`, en/fr), individus candidats (et ce qui est vérifié), sources (références du § 7), ambiguïtés, régime de clôture atteignable (**anticipation du rédacteur, non vérifiée**). Les extraits de contexte du banc sont dans `sources/donnees/exemples_banc.tsv`.

### F01. Marie, mère de Jésus (« la Vierge »)

- **Clés** : fr:VIERGE (rang 1), en:VIRGIN (rang 2), fr:MARIE (rang 21), en:MARY (rang 26).
- **Notations ancres** : 11F « la Vierge Marie » (rubrique, sans atome de nom) ; 11F2 « Marie (sans l'enfant Jésus) » ; 11F235 « Vierge ouvrante » (un type de statue, pas un individu) ; 11H(BRUNO)34 « la Sainte Vierge apparaît à St Bruno » (porte VIERGE) ; 11H(JOACHIM) « père de Marie », dont la liste de noms contient MARY (clé parasite, voir § 5).
- **Individus candidats** : Vérifiés au niveau du titre d'article : Marie, mère de Jésus (R22) ; Marie-Madeleine (R07, famille F12) ; Marie d'Égypte, Marie de Cléophas, Marie mère de Jean Marc (R22, titres d'index, pages non ouvertes). À établir : les autres saintes Marie (R33, R34) ; les porteurs du prénom hors Bible (le banc contient « Marie-Anne de Bourbon », cas dc-019, qui n'est pas Marie).
- **Sources** : R22, R07 ; R33 et R34 pour les saintes ; R01 pour les notations.
- **Ambiguïtés de désignation** : « Vierge » est un titre de Marie, mais aussi un type d'objet (Vierge ouvrante, 11F235), un type d'image et un qualificatif (saintes « vierges et martyres », libellé de 11HH(MARGARET)). VIERGE (fr, 26 notations) et VIRGIN (en, 6) ne couvrent pas les mêmes notations : l'alias VIERGE = MARIE = VIRGIN = MARY doit être posé explicitement, et il est certain seulement dans le domaine de l'iconographie chrétienne. MARIE (fr) et MARY (en) comptent 298 et 325 notations ; dans le banc, MARIE en anglais apparaît une fois comme nom français dans un texte anglais.
- **Clôture atteignable (anticipation)** : Aucune source ne clôt « tous les individus nommés Marie ». Au mieux : relecteur, pour un périmètre déclaré (personnages bibliques et saintes d'une source d'autorité) ; sinon postulée.

### F02. Jésus-Christ

- **Clés** : fr:CHRIST (rang 3), en:CHRIST (rang 4).
- **Notations ancres** : 11D « le Christ » ; 73C « la vie publique de Jésus-Christ » ; 73D « la Passion » ; 73E « de la Résurrection à la Pentecôte » ; 11H(JOSEPH) dont la liste de noms contient CHRIST (libellé « père adoptif du Christ ») : clé parasite, voir § 5.
- **Individus candidats** : Un individu : Jésus de Nazareth (R22, titre d'index « Jesus Christ »). Alias à poser : CHRIST, JESUS, JESUS-CHRIST, CHRIST-CHILD (Enfant Jésus, 11D232). Candidats d'homonymie à établir : « Christ » comme type d'image (Christ de pitié) ou comme titre d'autres figures.
- **Sources** : R22 (titre d'index) ; R01.
- **Ambiguïtés de désignation** : Trois clés françaises pour un seul individu (CHRIST 271, JESUS 216, JESUS-CHRIST 505 notations) : si une seule est close, les conclusions diffèrent selon le mot employé par le texte. L'enfant et l'adulte sont le même individu à deux âges (identité narrative, pas une question de clôture). CHRIST apparaît en liste de noms de 24 notations « individu » (11H(JOSEPH) et ses sous-notations) pour une autre raison que la désignation.
- **Clôture atteignable (anticipation)** : Le plus simple de la liste : un individu. Relecteur plausible ; source seule insuffisante (R22 non lu en détail).

### F03. Jean (l'Évangéliste, le Baptiste, autres)

- **Clés** : en:JOHN (rang 5), fr:JEAN (rang 10), en:BAPTIST (rang 28), en:JOHN THE EVANGELIST (rang 33).
- **Notations ancres** : 11H(JOHN) « l'apôtre Jean l'Évangéliste » (liste de noms : JEAN, JOHN, JOHN THE EVANGELIST) ; 11H(JOHN THE BAPTIST) « Jean Baptiste » ; 11H(JOHN & PAUL) « les frères martyrs Jean et Paul de Rome » ; 73C1 « histoire de Jean Baptiste » ; 73A « Jean le Baptiste et la Vierge ».
- **Individus candidats** : Vérifiés au niveau du titre : Jean l'Évangéliste (R08), Jean le Baptiste (R09) ; Jean de Rome, martyr avec Paul (libellé Iconclass). À établir : Jean Marc (R22, titre d'index), Jean de Patmos (identité avec l'Évangéliste : à lire dans R08, non fait), les saints Jean (Chrysostome, de la Croix, de Dieu, etc.) par R33, R34.
- **Sources** : R08, R09, R22 ; R33, R34 ; R01.
- **Ambiguïtés de désignation** : La clé JOHN est celle de 11H(JOHN) (l'Évangéliste), alors que dans le banc elle désigne le Baptiste (co-022, ep-005) ou l'Évangéliste (co-002) : la clé ne tranche pas. BAPTIST (3 cas) est une épithète lue comme un nom. Graphies : « Jean-Baptiste » avec trait d'union (fr, 5 cas, 21 textes) a pour clé JEAN-BAPTISTE, sans aucune notation, alors que « Jean Baptiste » sans trait d'union a 109 notations : appariement manqué. « Jean l'Évangéliste » : clé JEAN L'EVANGELISTE (2 notations) distincte de JOHN THE EVANGELIST.
- **Clôture atteignable (anticipation)** : Relecteur, sur périmètre déclaré. La question d'identité entre l'apôtre, l'Évangéliste et l'auteur de l'Apocalypse exige une source dite ; elle n'est pas tranchée ici.

### F18. Pâris (Troie), Paris (ville)

- **Clés** : en:PARIS (rang 6), fr:PARIS (rang 7).
- **Notations ancres** : 95A(PARIS) « Pâris (Alexandre) » ; 11H(DENIS) « Denis, évêque de Paris » dont la liste de noms contient PARIS (le lieu : clé parasite, § 5) ; 94C à 94H (guerre de Troie).
- **Individus candidats** : Vérifiés : Pâris, prince troyen (R28, Iconclass 95A(PARIS)) ; Paris, la ville et son archidiocèse (R20). Saint Denis n'est pas un « Paris ».
- **Sources** : R20, R28 ; R01.
- **Ambiguïtés de désignation** : C'est l'exemple de docs/SPECIFICATION_K.md, § 4. Dans le banc, 11 cas portent la clé PARIS (identiques en français et en anglais) : **10 sont le lieu de production de l'œuvre** (co-018, dc-009, dc-018, dc-019, ee-010, mn-010, mn-018, pi-005, rq-010, sa-022) et un seul, pi-009, est Pâris le Troyen (« Jugement de Pâris »). Les notations d'Iconclass visées par la clé sont celles de Pâris le Troyen (42 en fr, 74 en en) : le rapprochement entre le lieu de production et le prince troyen est exactement l'erreur que la clôture doit empêcher. « Pâris » (fr, avec accent) et « Paris » ont la même clé du moteur (accents pliés), pas la même clé de recherche de la spécification.
- **Clôture atteignable (anticipation)** : Source pour la ville (un lieu, une référence géographique) ; relecteur pour le prince. À traiter en lot 1.

### F04. Joseph

- **Clés** : fr:JOSEPH (rang 8), en:JOSEPH (rang 9).
- **Notations ancres** : 11H(JOSEPH) « Joseph de Nazareth, époux de Marie » ; 11I62(JOSEPH) « Joseph (hors du contexte biblique) » (personnages masculins de l'Ancien Testament) ; 71D « Genèse : histoire de Joseph ».
- **Individus candidats** : Vérifiés au niveau du titre : Joseph de Nazareth (R10), Joseph d'Arimathie (R22, titre d'index) ; le patriarche, fils de Jacob (Iconclass 71D, 11I62(JOSEPH)). À établir : les saints Joseph (R33, R34).
- **Sources** : R10, R22 ; R01 ; R33, R34.
- **Ambiguïtés de désignation** : Au moins trois Joseph bibliques très fréquents en iconographie. Dans le banc, « Joseph of Arimathea » (cas mn-015) est lu avec la forme « Joseph » seule (contexte relevé dans exemples_banc.tsv) : lecture tronquée possible, à confirmer par l'ingénieur du moteur.
- **Clôture atteignable (anticipation)** : Relecteur sur périmètre biblique : une concordance du texte biblique peut clore la liste des Joseph du canon (clôture attestée par source pour l'énumération, par relecteur pour l'identification).

### F05. Pierre

- **Clés** : en:PETER (rang 11), fr:PIERRE (rang 12).
- **Notations ancres** : 11H(PETER) « l'apôtre Pierre, premier évêque de Rome » ; 11H(PETER NOLASCO) « co-fondateur de l'ordre des Mercédaires » ; 73F « vies et actes des apôtres ».
- **Individus candidats** : Vérifiés : Pierre l'apôtre (R11) ; Pierre Nolasque (libellé Iconclass). À établir : les autres saints Pierre (R33, R34).
- **Sources** : R11 ; R01 ; R33, R34.
- **Ambiguïtés de désignation** : « Simon Pierre » et « Simon » sont des alias de naissance à poser (clé SIMON, hors lot). PIERRE est aussi le nom commun « pierre » : la clé est la même, l'individu n'est pas visé.
- **Clôture atteignable (anticipation)** : Relecteur sur périmètre déclaré.

### F06. Jérôme

- **Clés** : fr:JEROME (rang 13), en:JEROME (rang 18).
- **Notations ancres** : 11H(JEROME) « le moine et ermite Jérôme (Hieronymus) » (liste de noms : HIERONYMUS, JEROME).
- **Individus candidats** : Vérifiés : Jérôme de Stridon (R06), Jérôme de Prague (R26), Jérôme de Pavie, Jérôme Émilien, Jérôme Hermosilla (R27). Homonyme hors hagiographie, connaissance générale du rédacteur non vérifiée ici : le peintre Hieronymus Bosch (Jérôme Bosch).
- **Sources** : R06, R26, R27 ; R32 (chapitre de la Légende dorée sur Jérôme) ; R01.
- **Ambiguïtés de désignation** : La clé accent-pliée JEROME confond « Jérôme » et « Jerome ». HIERONYMUS est une clé distincte, à poser comme alias certain de JEROME (latin). Le dépôt garde déjà la perte « JEROME contre JEROME DE PRAGUE » du K vertical (docs/BILAN_NOYAU_0_4.md, D-quater) : ce cas est réel.
- **Clôture atteignable (anticipation)** : Relecteur sur périmètre (saints et auteurs de la tradition latine) ; source seule insuffisante.

### F07. Judith

- **Clés** : fr:JUDITH (rang 14), en:JUDITH (rang 19).
- **Notations ancres** : 71U « le livre de Judith » ; 71U41 « Judith et Holopherne ». Aucune notation « à nom » 11HH(JUDITH) n'a de libellé.
- **Individus candidats** : Vérifié : Judith, héroïne du livre de Judith (R12). Homonymes à établir (autres Judith bibliques et saintes).
- **Sources** : R12 ; R31 (Liber Iudith, texte non ouvert).
- **Ambiguïtés de désignation** : L'ambiguïté du banc est celle du texte : « Judith ou Tomyris » (mn-019), « n'est pas Judith : c'est Salomé » (pi-022). La clôture de la clé n'y répond pas ; la distinction entre Judith, Salomé et Tomyris est un fait de K (distincts).
- **Clôture atteignable (anticipation)** : Source (livre de Judith) + relecteur pour l'identification.

### F08. Holopherne

- **Clés** : fr:HOLOPHERNE (rang 15), en:HOLOFERNES (rang 32).
- **Notations ancres** : 71U2 « la campagne d'Holopherne » ; 71U21, 71U22.
- **Individus candidats** : Vérifié : Holopherne, général dans le livre de Judith (R12). Autres porteurs : à établir.
- **Sources** : R12 ; R31.
- **Ambiguïtés de désignation** : Graphies HOLOPHERNE (fr), HOLOFERNES (en) : alias de graphie, certains. Le banc donne 6 cas en français, 3 en anglais.
- **Clôture atteignable (anticipation)** : Source + relecteur, périmètre biblique.

### F09. Tobie et Tobit

- **Clés** : en:TOBIAS (rang 16), fr:TOBIE (rang 17).
- **Notations ancres** : 71T « le livre de Tobit » ; 71T7 « histoire de Tobias : le retour de Tobias » ; 71T8 « mort de Tobit ».
- **Individus candidats** : Vérifiés : Tobias (le fils) et Tobias l'Ancien, père, dit aussi Tobit (R13). Le banc (pi-001, sa-014) montre les deux.
- **Sources** : R13 ; R31 (Liber Thobis) ; R01.
- **Ambiguïtés de désignation** : Les deux personnages portent le même nom en tradition latine ; Iconclass FR distingue « Tobie » (fils) et « Tobit » (père, 32 notations) : TOBIT est une clé distincte, hors lot, à poser avec TOBIAS/TOBIE. La répartition des noms entre les deux individus change selon la tradition (R13 ; à confirmer par le relecteur dans R31).
- **Clôture atteignable (anticipation)** : Source (livre) + relecteur ; effectif minimal 2.

### F10. Hérode

- **Clés** : fr:HERODE (rang 20).
- **Notations ancres** : 11I72(HEROD) « Hérode (hors du contexte biblique) » ; 73B (naissance et jeunesse du Christ) ; 73C (vie publique).
- **Individus candidats** : Vérifiés : Hérode le Grand, Archélaüs, Antipas, Agrippa I, Agrippa II (R14) ; Hérode de Chalcis et « Hérode II Philippe » en plus (R23). Hérodiade est une autre personne (clé HERODIADE, hors lot).
- **Sources** : R14, R23 ; R22 (titre d'index) ; R01.
- **Ambiguïtés de désignation** : Même clé, individus différents selon la scène : Hérode le Grand (massacre des Innocents), Antipas (Baptiste, Passion), Agrippa I (Actes). Dans le banc, « le roi Hérode » ordonne la mort de Jean-Baptiste (mn-009) : le texte dit « roi » alors qu'Antipas est tétrarque (R23) ; identification par le contexte narratif. En anglais, la clé est HEROD ; les listes d'Iconclass portent aussi les clés de l'autre langue.
- **Clôture atteignable (anticipation)** : Source (dynastie hérodienne) pour l'énumération ; relecteur pour l'identification par scène.

### F11. Martin

- **Clés** : fr:MARTIN (rang 22), en:MARTIN (rang 31).
- **Notations ancres** : 11H(MARTIN) « Martin, évêque de Tours ».
- **Individus candidats** : Vérifié : Martin de Tours (R17). À établir : les autres saints Martin, les papes Martin (R33, R34).
- **Sources** : R17 ; R32 ; R33, R34.
- **Ambiguïtés de désignation** : Nom très courant, aussi patronyme et toponyme (Saint-Martin) : la clé ne distingue pas. Le banc ne montre que Martin de Tours (cas co-007, nr-004, pi-003, la cape partagée).
- **Clôture atteignable (anticipation)** : Relecteur sur périmètre déclaré.

### F12. Marie-Madeleine

- **Clés** : en:MARY MAGDALENE (rang 23).
- **Notations ancres** : 11HH(MARY MAGDALENE) « la pécheresse pénitente » : **notation non compilée** (lettres doublées, § 5) ; 73D17 et 73E25 (scènes) ; 11M30 « les trois Vertus théologales ~ Barbe, Catherine et Marie Madeleine ».
- **Individus candidats** : Vérifié : Marie-Madeleine (R07). Les traditions qui fusionnent ou distinguent Marie de Béthanie et la pécheresse sont à lire dans R07 (non fait ici) ; le libellé Iconclass « la pécheresse pénitente » choisit une identification.
- **Sources** : R07 ; R22 ; R01.
- **Ambiguïtés de désignation** : Graphie : « Marie-Madeleine » avec trait d'union (fr, 2 cas, 6 textes) a pour clé MARIE-MADELEINE, sans notation ; la clé MARIE MADELEINE (sans trait d'union) a 39 notations : appariement manqué.
- **Clôture atteignable (anticipation)** : Relecteur ; identité composite.

### F14. Salomé

- **Clés** : fr:SALOME (rang 24).
- **Notations ancres** : 11I73(SALOME) « Salomé (hors du contexte biblique) » ; 73C (vie publique, la mort du Baptiste).
- **Individus candidats** : Vérifiés : deux Salomé, la fille d'Hérodiade et la sainte femme du Calvaire et du tombeau (R16).
- **Sources** : R16 ; R01.
- **Ambiguïtés de désignation** : Dans le banc, c'est toujours la fille d'Hérodiade (co-022, ep-013, mn-009, rq-019). L'origine du nom donné à cette dernière (le texte évangélique ne la nomme pas) est une connaissance générale du rédacteur, non vérifiée ici.
- **Clôture atteignable (anticipation)** : Source (R16) + relecteur ; effectif minimal 2.

### F13. Raphaël

- **Clés** : fr:RAPHAEL (rang 25).
- **Notations ancres** : 71T51 « la rencontre de Tobie et de l'ange Raphaël » ; 71T43 ; 11G (anges).
- **Individus candidats** : Vérifiés : l'archange Raphaël (R15) ; Raphaël, le peintre (R15, titre d'index ; R35 pour l'enregistrement ULAN « Raphael », dates non lues).
- **Sources** : R15, R35 ; R01.
- **Ambiguïtés de désignation** : Le banc ne contient que l'ange (ep-017, ee-005, pi-001, sa-014), mais un catalogue d'œuvres cite souvent « d'après Raphaël » : l'homonymie ange/peintre est la plus aiguë ici et le banc ne l'exerce pas. En anglais, « angel Raphael » est lu comme un seul nom ANGEL RAPHAEL (4 cas, 8 textes), sans notation, alors que RAPHAEL en a 9.
- **Clôture atteignable (anticipation)** : Relecteur ; deux individus au moins.

### F15. Abraham

- **Clés** : fr:ABRAHAM (rang 27), en:ABRAHAM (rang 35).
- **Notations ancres** : 11I62(ABRAHAM) « Abraham (hors du contexte biblique) » ; 71C « Genèse : les patriarches ».
- **Individus candidats** : Un individu attendu : le patriarche (aucune source n'a été ouverte pour Abraham dans ce dossier ; chercher dans R31 et R22). Alias Abram avant Genèse 17 : connaissance générale, non vérifiée.
- **Sources** : R31 (texte non ouvert) ; R01.
- **Ambiguïtés de désignation** : Le noyau a posé une hypothèse designation_supposee sur ABRAHAM (en) dans un texte du banc (mn-006) : l'effet est observé.
- **Clôture atteignable (anticipation)** : Relecteur ; simple.

### F16. Anne

- **Clés** : fr:ANNE (rang 29).
- **Notations ancres** : 96D(ANNA) « Anna, sœur de Didon » (compilée) ; 11HH(ANNA) « Anna, mère de Marie » (non compilée) ; 73A222 « Sainte Anne Trinitaire » (scène, porte la clé ANNE) ; 71T1 « le mariage de Tobit et d'Anna » ; 71F8112 « Elqana offre un sacrifice avec Anne et Peninna » (en : Hannah, mère de Samuel).
- **Individus candidats** : Vérifiés par libellés Iconclass : Anne mère de Marie, Anne sœur de Didon, Anna épouse de Tobit, Anne (Hannah en anglais) mère de Samuel. Vue dans le banc : la prophétesse Anne (sa-010), en plus d'Anne mère de Tobie (sa-014) et d'Anne sœur de Didon (nr-005). Soit au moins cinq individus pour la seule clé ANNE, trois d'entre eux dans trois cas du banc. Aucune source ouverte pour la prophétesse.
- **Sources** : R01 ; R31 (Luc, Tobit, 1 Samuel : textes non ouverts) ; R33, R34.
- **Ambiguïtés de désignation** : Une même clé française couvre cinq individus au moins ; en anglais le même individu (la mère de Samuel) s'écrit Hannah (clé HANNAH, hors lot) : l'alias FR/EN n'est pas l'identité de clé. Parmi les notations « à nom » compilées, la seule est 96D(ANNA) (la sœur de Didon) alors que 11HH(ANNA), la mère de Marie, n'est pas compilée : un texte sur « sainte Anne » est donc rapproché d'abord du récit de l'Énéide au niveau des notations à nom, tandis que les scènes de Sainte Anne (73A) portent la clé sans notation à nom. Le banc contient aussi « Marie-Anne de Bourbon » (dc-019), qui n'est pas Anne.
- **Clôture atteignable (anticipation)** : Relecteur ; effectif attendu 5 ou plus ; la plus ambiguë des clés du lot.

### F17. Minerve (Athéna)

- **Clés** : en:MINERVA (rang 30).
- **Notations ancres** : 92C2 « Minerve (Pallas, Athéna) ».
- **Individus candidats** : Une divinité, trois noms dans le libellé Iconclass (Minerve, Pallas, Athéna). MINERVE (fr) a 71 notations, MINERVA (en) 71.
- **Sources** : R01 ; R30 est consacré aux Muses seulement : une source pour Athéna reste à choisir (non vérifiée).
- **Ambiguïtés de désignation** : Le banc contient une inscription « MINERVA » sur une médaille (rq-017) : une inscription est lue comme un nom. L'alias Minerve = Pallas = Athéna est une identification entre panthéons.
- **Clôture atteignable (anticipation)** : Relecteur ; simple, mais source à choisir.

### F21. Marguerite

- **Clés** : en:MARGARET (rang 34).
- **Notations ancres** : 11HH(MARGARET) « Marguerite d'Antioche, vierge et martyre » : **non compilée** ; 11H(FOURTEEN HOLY HELPERS) (la liste de noms contient MARGARET, voir G02).
- **Individus candidats** : Vérifiés au niveau du titre : Marguerite d'Antioche (R18), Marguerite d'Écosse et Marguerite de Cortone (R18, titres d'index) ; la Légende dorée (R32) a deux chapitres « Marguerite » (l'un dit « aussi appelée Pélagie »).
- **Sources** : R18, R32 ; R33, R34 ; R01.
- **Ambiguïtés de désignation** : Dans le banc, « St Margaret » du cas mn-023 est Marguerite d'Antioche (la Légende dorée est citée dans le texte) ; hypothèse designation_supposee observée sur MARGARET (en, 2 textes). La clé MARGARET (en) compte 30 notations, presque toutes les notations du groupe des Quatorze saints auxiliaires, non celles de la sainte seule (non compilées). MARGUERITE et MARGARET sont deux clés ; MARGUERITE apparaît aussi dans la même liste de noms.
- **Clôture atteignable (anticipation)** : Relecteur ; effectif minimal 3.

### F20. Isaac

- **Clés** : en:ISAAC (rang 36).
- **Notations ancres** : 71C2 « histoire d'Isaac ».
- **Individus candidats** : Un individu attendu : le patriarche (aucune source ouverte pour Isaac). Homonymes à établir.
- **Sources** : R31 (non ouvert) ; R01.
- **Ambiguïtés de désignation** : Hypothèse designation_supposee observée sur ISAAC (en), cas mn-006. La clé fr ISAAC a la même graphie (92 notations dans les deux langues).
- **Clôture atteignable (anticipation)** : Relecteur ; simple.

### F19. Caïn et Abel

- **Clés** : en:ABEL (rang 37), fr:ABEL (rang 38), en:CAIN (rang 39), fr:CAIN (rang 40).
- **Notations ancres** : 11I62(ABEL) « Abel (hors du contexte biblique) » ; 71A81 « le sacrifice de Caïn et d'Abel » ; 71A7 « enfance de Caïn et d'Abel ». Aucune notation « à nom » (CAIN).
- **Individus candidats** : Deux individus attendus : Caïn, Abel (aucune source ouverte pour ce dossier ; R31, Genèse).
- **Sources** : R31 (texte non ouvert) ; R01.
- **Ambiguïtés de désignation** : Le noyau a posé designation_supposee sur CAIN et ABEL en anglais et en français (cas ep-018, ee-017) : effet observé. Iconclass a une notation à nom pour Abel et aucune pour Caïn (asymétrie).
- **Clôture atteignable (anticipation)** : Relecteur ; simple.

### G01. Les Sept Dormants d'Éphèse (groupe)

- **Clés** : en:SEVEN SLEEPERS (rang 41).
- **Notations ancres** : 11H(SEVEN SLEEPERS) « les Sept Dormants (enfants) d'Éphèse » (29 notations « individu »).
- **Individus candidats** : Sept individus par liste ; **trois listes de noms** dans R05 : Syméon Métaphraste (Maximillian, Jamblichos, Martin, John, Dionysios, Exakostodianos, Antoninos) ; Grégoire de Tours (Achillides, Diomedes, Diogenus, Probatus, Stephanus, Sambatus, Quiriacus) ; Martyrologe romain, 27 juillet (Maximianus, Malchus, Martinianus, Dionysius, Joannes, Serapion, Constantinus). Identité d'un nom à l'autre : incertaine (Maximianus et Maximillian ?).
- **Sources** : R05, R32 ; R01.
- **Ambiguïtés de désignation** : Variante de clé : SEVEN SLEEPERS OF EPHESUS (30 notations en, 31 fr). Le groupe est un individu collectif ; ses membres en sont d'autres : le K doit dire lequel la clé désigne.
- **Clôture atteignable (anticipation)** : Clôture attestée par source possible **relativement à une liste** (le Martyrologe, par exemple) ; les trois listes ne sont pas fusionnables sans jugement.

### G02. Les Quatorze saints auxiliaires (groupe)

- **Clés** : en:FOURTEEN HOLY HELPERS (rang 42).
- **Notations ancres** : 11H(FOURTEEN HOLY HELPERS) : libellé « Acace, Barbe, Blaise, Catherine, Christophe, Cyriaque, Denis, Érasme, Eustache, Georges, Gilles, Marguerite, Pantaléon, Vital » ; sa liste de noms compilée est un seul atome de 25 noms alternatifs.
- **Individus candidats** : Quatorze membres (libellé Iconclass), variantes entre listes : Acace/Agathius, Érasme/Elme, Marguerite d'Antioche/la Vierge ; substitutions régionales (Antoine, Léonard, Nicolas, Sébastien, Oswald, Sixte II, Apolline, Dorothée, Wolfgang, Roch) ; la France ajoute la Vierge (R24). Date du culte à Vierzehnheiligen : 24/09/1445 (R24).
- **Sources** : R24 (consultation) ; R01 ; R33.
- **Ambiguïtés de désignation** : Un atome à 25 noms alternatifs signifie qu'un seul de ces noms (« Barbara ») suffit à satisfaire la désignation du groupe : question de compilation, hors de ce dossier, mais qui conditionne le sens de la clôture.
- **Clôture atteignable (anticipation)** : Source pour une liste donnée (R24 est une consultation, pas une source de clôture) ; une source primaire est à choisir.

### G03. Les Sept Maccabées (groupe)

- **Clés** : en:SEVEN MACCABEES (rang 43).
- **Notations ancres** : 11H(MACCABEES, SEVEN) « les sept Maccabées ».
- **Individus candidats** : Sept frères et leur mère, **non nommés** dans R19 (2 Maccabées 7 selon R19). Les noms des traditions tardives ne sont pas vérifiés ici.
- **Sources** : R19 ; R31 (Liber II Maccabaeorum, non ouvert).
- **Ambiguïtés de désignation** : Clôture par comptage (sept) sans noms : K a besoin d'identifiants d'individus, pas de noms. Modéliser sept individus anonymes est une décision à prendre. Clés voisines : SEVEN MACCABEES, MACCABEES, SEVEN.
- **Clôture atteignable (anticipation)** : Comptage par source ; noms par relecteur ou jamais.

### G06. Les Muses (groupe)

- **Clés** : en:MUSES (rang 44).
- **Notations ancres** : 92D41 « les Muses agissant ensemble (en groupe) » ; 92D « divinités secondaires du Ciel ».
- **Individus candidats** : Neuf noms (R30, avec Hésiode, Théogonie 75, R29 vers confirmés par reproductions seulement) : Calliope, Clio, Uranie, Thalie, Melpomène, Polymnie, Érato, Euterpe, Terpsichore (graphies de R30). Des traditions à nombre différent existent (connaissance générale non vérifiée).
- **Sources** : R29 (partiel), R30 ; R01.
- **Ambiguïtés de désignation** : Graphies multiples (Clio/Cleio/Kleio, Polymnie/Polyhymnie) : autant d'alias de graphie. La clé MUSES ne nomme pas de membre ; chaque membre a sa clé (hors lot).
- **Clôture atteignable (anticipation)** : Clôture attestée par source possible (liste canonique d'Hésiode), à confirmer sur le texte.

### G07. Les Dioscures (groupe)

- **Clés** : en:DIOSCURI (rang 45).
- **Notations ancres** : 94R « histoire des Dioscures : Castor (le dompteur de chevaux) et Pollux (le boxeur) ».
- **Individus candidats** : Deux individus (libellé Iconclass) : Castor et Pollux. Alias Polydeucès : connaissance générale, non vérifiée.
- **Sources** : R01 ; source primaire à choisir.
- **Ambiguïtés de désignation** : Clés DIOSCURI et DIOSCURES (variantes de graphie, 19 et 18 notations).
- **Clôture atteignable (anticipation)** : Source à choisir ; la liste de deux membres est donnée par le libellé.

### G05. Les Sept Sages de la Grèce (groupe)

- **Clés** : en:SEVEN SAGES (rang 46).
- **Notations ancres** : 98B(SEVEN SAGES) : libellé « Bias, Chilon, Cléobule, Périandre (ou bien Myson), Pittacus, Solon, Thalès ».
- **Individus candidats** : Sept individus selon la liste de Platon (Thalès, Pittacos, Bias, Solon, Cléobule, Myson, Chilon) ; Diogène Laërce met Périandre à la place de Myson ; Éphore et Plutarque mettent Anacharsis ; Épiménide aussi cité ; Dicéarque en donne dix, Hippobotos douze, Hermippos dix-sept (R25, consultation). Le libellé Iconclass embrasse déjà la variante Périandre/Myson.
- **Sources** : R25 (consultation) ; R36 (Platon, non vérifié) ; R01.
- **Ambiguïtés de désignation** : Le « sept » ne suffit pas à clore : la liste dépend de la source ; l'ensemble des candidats atteint au moins onze noms.
- **Clôture atteignable (anticipation)** : Clôture par source **relative à la liste de Platon** possible ; absolue impossible.

### G04. Les Trois Hébreux de la fournaise (groupe)

- **Clés** : en:THREE HEBREWS (rang 47).
- **Notations ancres** : 11I62(THREE HEBREWS) « Trois Hébreux (hors du contexte biblique) ».
- **Individus candidats** : Trois individus ; noms en double jeu (hébreux et babyloniens ; formes grecque et latine) : connaissance générale du rédacteur (livre de Daniel), **non vérifiée dans ce dossier** (le texte de Daniel n'a pas été ouvert).
- **Sources** : R31 (index seulement) ; R01.
- **Ambiguïtés de désignation** : Clés TROIS HEBREUX (fr), THREE HEBREWS (en). Les noms d'un individu sont plusieurs ; l'alias entre jeux de noms doit être sourcé.
- **Clôture atteignable (anticipation)** : Source (livre de Daniel) à ouvrir ; relecteur pour l'alias.

### G08. Les Quatre saints couronnés (groupe)

- **Clés** : en:CROWNED MARTYRS, FOUR (rang 48).
- **Notations ancres** : 11H(CROWNED MARTYRS, FOUR) (sous-notations 11H(CROWNED MARTYRS, FOUR)11 et 12).
- **Individus candidats** : R21 donne cinq noms pour « quatre » (Claude, Nicostrate, Simpronien/Symphorien, Castorius/Castor, Simplice), signale une orthographe variable, et distingue quatre martyrs d'Albano (Secundus, Severianus, Carpophorus, Victorinus) sans lien avec le groupe.
- **Sources** : R21 ; R01.
- **Ambiguïtés de désignation** : Deux groupes « quatre » distincts dans la tradition, sous un même nom commun : l'ambiguïté est dans la source.
- **Clôture atteignable (anticipation)** : Source (R21, reproduction) + relecteur pour trancher les noms.

## 7. Références

Détail, URL, état de vérification du 17/12/2026 et droits : `sources/references_verifiees.tsv`. Résumé :

| id | référence | état | droits |
|---|---|---|---|
| R01 | Iconclass, données ouvertes (dépôt iconclass/data), commit 0595358b0e6e1635f254124ca37db49091102614 ; citation demandée par le README : H. van de Waal, Iconclass, an iconographic classification system, completed and edited by L.D.… (https://github.com/iconclass/data) | vérifié (copie locale) | CC0 1.0 (LICENSE local) |
| R02 | Iconclass, page « Basics » : notations à texte entre parenthèses (25G41(ROSE)) admises au navigateur selon la garantie littéraire ; les clés Iconclass portent le signe plus (25F23(LION)(+12)) (https://iconclass.org/help/basics) | vérifié | non relevée |
| R03 | Iconclass forum, fil « List: Saints missing in Iconclass » (ouvert le 10/10/2022, dernière réponse datée du 28/11/2026 selon la page) : saints absents saisis sous la forme 11H(NOM) pour les hommes et 11HH(NOM) pour les femmes ; no… (https://forum.iconclass.org/t/list-saints-missing-in-iconclass/148) | vérifié | non relevée |
| R04 | Wikidata:Licensing : données structurées des espaces principal, Property, Lexeme et EntitySchema sous CC0 (https://www.wikidata.org/wiki/Wikidata:Licensing) | vérifié (licence) ; identifiants non vérifiés | CC0 |
| R05 | A. Fortescue, « The Seven Sleepers of Ephesus », The Catholic Encyclopedia, vol. 5, New York, Robert Appleton Company, 1909 : trois listes de noms (Syméon Métaphraste, Grégoire de Tours, Martyrologe romain) (https://www.newadvent.org/cathen/05496a.htm) | vérifié | texte de 1909 ; droits du site non vérifiés |
| R06 | L. Saltet, « St. Jerome », The Catholic Encyclopedia, New York, Robert Appleton Company, 1910 (article sur Jérôme de Stridon, mort en 420 ; ne mentionne pas Jérôme de Prague) (https://www.newadvent.org/cathen/08341a.htm) | vérifié | idem |
| R07 | H. Pope, « St. Mary Magdalen », The Catholic Encyclopedia, 1910 (https://www.newadvent.org/cathen/09761a.htm) | vérifié | idem |
| R08 | L. Fonck, « St. John the Evangelist », The Catholic Encyclopedia, New York, Robert Appleton Company, 1910 (https://www.newadvent.org/cathen/08492a.htm) | vérifié | idem |
| R09 | C. Souvay, « St. John the Baptist », The Catholic Encyclopedia, 1910 (https://www.newadvent.org/cathen/08486b.htm) | vérifié | idem |
| R10 | C. Souvay, « St. Joseph », The Catholic Encyclopedia, 1910 (https://www.newadvent.org/cathen/08504a.htm) | vérifié | idem |
| R11 | J. P. Kirsch, « St. Peter, Prince of the Apostles », The Catholic Encyclopedia, New York, Robert Appleton Company, 1911 (https://www.newadvent.org/cathen/11744a.htm) | vérifié | idem |
| R12 | H. Pope, « Book of Judith » (entrée d'index : « Judith, Book of »), The Catholic Encyclopedia, New York, Robert Appleton Company, 1910 (https://www.newadvent.org/cathen/08554a.htm) | vérifié | idem |
| R13 | W. Drum, « Tobias », The Catholic Encyclopedia, New York, Robert Appleton Company, 1912 : distingue Tobias (le fils) et Tobias l'Ancien (le père, dit aussi Tobit) (https://www.newadvent.org/cathen/14749c.htm) | vérifié | idem |
| R14 | J. Tierney, « Herod », The Catholic Encyclopedia, Robert Appleton Company, 1910 : Hérode le Grand, Archélaüs, Antipas, Agrippa I, Agrippa II ; entrée d'index voisine « Herodias » (07292a, page non ouverte) (https://www.newadvent.org/cathen/07289c.htm) | vérifié (07289c) ; 07292a titre d'index seulement | idem |
| R15 | J. F. Driscoll, « St. Raphael », The Catholic Encyclopedia, 1911 ; entrée d'index distincte « Raphael » (le peintre) : 12640c, page non ouverte (https://www.newadvent.org/cathen/12640b.htm) | vérifié (12640b) | idem |
| R16 | J. F. Driscoll, « Salome », The Catholic Encyclopedia, Robert Appleton Company, 1912 : deux Salomé (fille d'Hérodiade ; sainte femme au Calvaire et au tombeau) (https://www.newadvent.org/cathen/13403a.htm) | vérifié | idem |
| R17 | L. Clugnet, « St. Martin of Tours », The Catholic Encyclopedia, 1910 (https://www.newadvent.org/cathen/09732b.htm) | vérifié | idem |
| R18 | J. MacRory, « St. Margaret », The Catholic Encyclopedia, New York, Robert Appleton Company, 1910 ; entrées d'index voisines « Margaret of Scotland, Saint » (09655c) et « Margaret of Cortona, Saint » (09653b), pages non ouvertes (https://www.newadvent.org/cathen/09652b.htm) | vérifié (09652b) | idem |
| R19 | F. Bechtel, « The Machabees », The Catholic Encyclopedia, New York, Robert Appleton Company, 1910 : sept frères avec leur mère, non nommés dans l'article (https://www.newadvent.org/cathen/09493b.htm) | vérifié | idem |
| R20 | « Paris » (ville et archidiocèse), The Catholic Encyclopedia ; auteur non relevé (https://www.newadvent.org/cathen/11480c.htm) | vérifié partiellement (auteur non relevé) | idem |
| R21 | J. P. Kirsch, « Four Crowned Martyrs », The Catholic Encyclopedia (1907-1912 d'après la reproduction), noms : Claude, Nicostrate, Simpronien/Symphorien, Castorius/Castor, Simplice (cinq noms pour « quatre ») ; quatre martyrs d'Alb… (https://www.catholic.com/encyclopedia/four-crowned-martyrs) | vérifié (reproduction) | droits de la reproduction non vérifiés |
| R22 | « The Blessed Virgin Mary », The Catholic Encyclopedia (auteur non relevé) ; entrées d'index voisines : « Mary of Egypt, Saint » (09763a), « Mary of Cleophas » (09748b), « Mary, Mother of John Mark » (09749a), « Mary, Name of » (0… (https://www.newadvent.org/cathen/15464b.htm) | vérifié partiellement | idem |
| R23 | « Herodian dynasty », Wikipedia (en) : Hérode le Grand, Archélaüs, Antipas, Agrippa, Agrippa II, Hérode de Chalcis, « Herod II Philip » (https://en.wikipedia.org/wiki/Herodian_dynasty) | vérifié (consultation) | CC BY-SA (licence habituelle de Wikipédia, non revérifiée ce jour) |
| R24 | « Fourteen Holy Helpers », Wikipedia (en) : quatorze noms, variantes (Acace/Agathius, Érasme/Elme, Marguerite d'Antioche/la Vierge), substitutions régionales, date 24/09/1445 (Vierzehnheiligen) (https://en.wikipedia.org/wiki/Fourteen_Holy_Helpers) | vérifié (consultation) | idem |
| R25 | « Seven Sages of Greece », Wikipedia (en) : liste de Platon (Protagoras), liste de Diogène Laërce (Périandre pour Myson), variantes (Anacharsis, Épiménide ; Dicéarque dix noms, Hippobotos douze, Hermippos dix-sept) (https://en.wikipedia.org/wiki/Seven_Sages_of_Greece) | vérifié (consultation) | idem |
| R26 | « Jerome of Prague », Wikipedia (en) : 1379-30/05/1416, condamné au concile de Constance (https://en.wikipedia.org/wiki/Jerome_of_Prague) | vérifié (consultation) | idem |
| R27 | « Saint Jerome (disambiguation) », Wikipedia (en) : Jérôme de Pavie, Jérôme Émilien, Jérôme Hermosilla (https://en.wikipedia.org/wiki/Saint_Jerome_(disambiguation)) | vérifié (consultation) | idem |
| R28 | « Paris (disambiguation) », Wikipedia (en) : entrée « Paris (mythology) » ; la page ne contient pas d'entrée pour la ville elle-même ni pour saint Denis (https://en.wikipedia.org/wiki/Paris_(disambiguation)) | vérifié (consultation) | idem |
| R29 | Hésiode, Théogonie, trad. H. G. Evelyn-White, Cambridge (Mass.) et Londres, Harvard University Press et William Heinemann, 1914, dans Perseus Digital Library (texte 1999.01.0130) ; les vers 75 à 79 (neuf Muses) n'ont pas pu être o… (https://www.perseus.tufts.edu/hopper/text?doc=Perseus:text:1999.01.0130) | vérifié partiellement (vers 75-79 non ouverts) | non relevée |
| R30 | Theoi Project (Aaron J. Atsma), « Muses (Mousai) » : liste des neuf Muses avec sources antiques (Hésiode, Théogonie 75 ; Apollodore 1.13 ; Diodore 4.7.1 ; Hymne orphique 76) ; pied de page : © 2000-2017 Aaron J. Atsma (https://www.theoi.com/Ouranios/Mousai.html) | vérifié | droits réservés (pied de page) : consultation seulement, ne pas redistribuer d'extraits |
| R31 | Nova Vulgata, Bibliorum Sacrorum Editio, seconde édition typique, Libreria Editrice Vaticana, sur vatican.va : index et index de l'Ancien Testament (Liber Thobis, Liber Iudith, Prophetia Danielis, Liber II Maccabaeorum) ; les text… (https://www.vatican.va/archive/bible/nova_vulgata/documents/nova-vulgata_index_lt.html) | vérifié partiellement (index) | droits du Saint-Siège non vérifiés |
| R32 | Jacques de Voragine, La Légende dorée (Legenda aurea, 1275), trad. anglaise de William Caxton (1483), éd. F. S. Ellis, Temple Classics, 1900, Internet History Sourcebooks (Fordham) : chapitres sur Jérôme, les Sept Dormants, Margue… (https://sourcebooks.fordham.edu/basis/goldenlegend/) | vérifié partiellement (index) | non relevée |
| R33 | Lexikon der christlichen Ikonographie, éd. Engelbert Kirschbaum puis Wolfgang Braunfels, 8 vol., Rome, Fribourg, Bâle, Vienne, Herder, 1968-1976 (vol. 1-4 iconographie générale ; vol. 5-8 iconographie des saints) (https://catalogue.bnf.fr/ark:/12148/cb37154805f) | vérifié partiellement (notice non ouverte) | ouvrage sous droits |
| R34 | Bibliotheca Sanctorum, Rome, Istituto Giovanni XXIII nella Pontificia Università Lateranense, 1961-1970 (12 volumes alphabétiques, un volume d'index et un supplément selon certains catalogues : nombre de volumes et dates divergent… (https://catalogue.bnf.fr/ark:/12148/cb35114377t) | non vérifié en détail | ouvrage sous droits |
| R35 | Getty Union List of Artist Names (ULAN), enregistrement « Raphael » (identifiant 500023578) ; l'identifiant vient d'une page de collection tierce ressortie par la recherche ; la page Getty du 17/12 a pour titre « Raphael / ULAN » … (https://www.getty.edu/research/vocabularies/ulan/500023578) | vérifié partiellement (dates non lues) | ULAN : licence non relevée (le K local déclare CC0 1.0 pour l'AAT extraite le 17/12) |
| R36 | Platon, Protagoras 343a (liste des sept sages) ; passage rapporté par les résultats de recherche et par R25 ; page Perseus non ouverte (HTTP 503) (non vérifiée) | non vérifié | — |

Aucun identifiant Wikidata, VIAF ou ULAN n'est donné, hormis R35 (partiel) : l'API Wikidata a refusé les requêtes (limite de débit) et un identifiant ULAN essayé au hasard s'est révélé être celui d'un autre artiste. Les identifiants externes sont à relever par le relecteur dans les bases elles-mêmes.

## 8. Doutes, limites, points à trancher

1. **Sens de « clé »** (§ 1) : à confirmer par la propriétaire.
2. **Lieux et objets** exclus (§ 4.1) : à valider.
3. **Fréquence** : un banc de test, non un corpus (§ 2.4) : si un corpus réel de descriptions devient disponible, refaire la mesure (le script est prêt, `sources/outils/lancer.sh`).
4. **Clés parasites et appariements manqués** (§ 4.2, § 5.4) : à signaler à l'orchestrateur et à l'ingénieur du moteur ; ce dossier ne les corrige pas.
5. **11HH non compilé** : les clés de saintes pèsent peu tant que la compilation ne les prend pas en charge.
6. **Groupes** : la désignation d'un groupe (« les Sept Dormants ») et celle de ses membres sont deux objets de K ; la modélisation est une décision conceptuelle (voir PROCEDURE_RELECTURE.md, § 9).
7. **Périmètre d'une clôture** : voir PROCEDURE_RELECTURE.md, § 2 et § 9.
8. Les candidats « à établir » le sont réellement : aucun effectif d'individus n'est donné comme établi au-delà du minimum vérifié (`sources/entrees_manuelles/familles.tsv`, colonne `n_min_verifie`).

