# E2 : passé narratif sans ancrage visuel (Q-R13 (b)) : résultats (sans verdict)

Rôle : ingénieur Python (mesure E2). Protocole : `../PROTOCOLES.md`, section E2 (sha256 `3a7c383a…f2ee`, vérifié, non modifié). Règle de l'option :
`/home/user/brouillons/e2/REGLE.md`. Python est un outil de mesure hors moteur (relevé de sorties sérialisées, appels de lecture) ; le moteur n'appelle rien
de ce dossier. Aucun seuil, aucun verdict : les chiffres sont rapportés tels quels, les mesures défavorables comprises.

## 1. Objets mesurés

- Moteur : worktree `/home/user/wt-e2`, branche `e2-passe`, commit `9c36ed73217a58fb2dacfc8fa4dd6ee997dc520e` (propre avant et après, non modifié). Option
  `--experience passe_narratif` de `swipl oedipamaas/socle/commande.pl` (noyau seulement). SWI-Prolog et UDPipe de l'environnement ; modèles de `OEDIPAMAAS_MODELES`.
- Base : `/home/user/brouillons/r-tests/base` en surcouche (liens, copie des deux fichiers `requetes_index*` réels), `OEDIPAMAAS_INDEX_PERIME=accepter`, autres
  `OEDIPAMAAS_*` retirées. Budget 300000, délai 3 600 000 ms (neutralisé), raisonneur noyau, genre `description`, `ulimit -v 7300000` : comme `E1/scripts/lancer.sh`.
- Lot : `entrees/docs.jsonl` = copie de `E1/entrees/docs.jsonl` (sha256 `ad650a86…`, même fichier) : 81 documents (66 du banc R de développement, qui couvrent
  les 124 lignes de `cas_developpement.jsonl` et `cas_v1_1_developpement.jsonl`, et 15 sondes), genre `description`. Deux exécutions : sans l'option (`sorties/sans.jsonl`)
  et avec (`sorties/avec.jsonl`), en parallèle sur la même machine (le temps de calcul n'est pas une mesure de cette étude). 0 erreur, 0 incomplet des deux côtés.
- X1 (textes non descriptifs du banc) : `sujet_declare` du banc v1.1 (64 lignes) en trois configurations (mêmes entrées que `chantier_r_1912` : C4, C8inconnu, C8strict ;
  sha256 identiques à ceux de cette mesure) : `entrees/x1_*.jsonl`, sorties `sorties/x1_*_{sans,avec}.jsonl`.
- X-desc : le jeu figé des tests D-r (`tests/plunit/donnees_d_r/x_desc.pl` du worktree, empreinte contrôlée par le test D-r ; 35 marquées, 11 contre-exemples,
  10 non marquées), lu en genre `description` par `scripts/lecture.pl xdesc` (mêmes prédicats que `oedipamaas:assertions_de_figure/3`, contexte avec/sans `experience`).
- Jugements de développement : `chantier_r_1912/entrees/R3_etalon/etalon_gele_developpement.jsonl` (sha256 `1ca215a5…`, 32 cas) classés par `R3_etalon/comparaison.py`
  (`classe`, chargé tel quel). Les 66 documents du banc de développement relèvent de ces 32 cas ; les 15 sondes et ceux qui n'ont pas de cas n'ont pas de jugement.
- Empreintes de tous les fichiers : `EMPREINTES.tsv`. Rejeu : `scripts/rejouer.sh`. Tableaux générés : `analyse/tables.md` ; détail : `analyse/analyse.json`.

## 2. Contrôle : sans l'option, la sortie est celle de E1

E1 a tourné sur d023b4c9 (le parent direct de 9c36ed73 : le commit E2 ne touche que `interpretation.pl`, `oedipamaas.pl`, `protocole.pl` et un test). Sur les 81 documents,
la sortie sans option est identique à `E1/sorties/brut.jsonl` hors deux champs, **les seuls qui diffèrent** : `couts_ms` (les temps) et `versions.regles` (l'empreinte des
sources, qui change puisque le code a changé). Aucune autre différence (comparaison récursive de toute la ligne) ; les 13 383 codes de statut ≥ conditionnel de E1 se retrouvent.
L'écart de code à E1 est donc exactement l'option : pas de repli sur d023b4c9 nécessaire.

## 3. X2 : codes ≥ conditionnel (statuts du contrat X1) sur les 81 documents

| | sans | avec |
|---|---|---|
| codes ≥ conditionnel | 13 383 | 12 861 |
| documents avec au moins un code | 76 | 76 |
| codes ajoutés par l'option (≥ conditionnel avec, non sans) | | 0 |
| **codes retirés** (≥ conditionnel sans, pas ≥ conditionnel avec : 520 absents, 2 présents au statut `non_certifie`) | | **522** (3,9 %, IC95 Wilson 3,6 à 4,2 %) |

Les 522 retraits sont dans 15 documents sur 81 (79 lus en figure ; les sondes S01 et S15 n'ont pas de texte de figure). Par classe de jugement de développement
(522 retraits, tous dans des documents jugés ; **0 retrait sans jugement** : aucun des 428 codes des documents sans jugement n'est touché) :

| classe | retirés | codes ≥ cond. sans l'option (dénominateur) |
|---|---|---|
| `exact` (perte) | 5 | 150 |
| `generalisation` (perte) | 2 | 108 |
| `interdit:*` (gain) | 0 | 22 |
| `surspecification` (gain, faux au sens strict de `comparaison.py`) | 1 | 50 |
| `hors_etalon` (gain « hors étalon » ; l'étalon ne se prononce pas) | 514 | 12 625 |
| certitude basse (non jugés) | 0 | 10 |
| sans jugement (comptés à part) | 0 | 428 |

Pertes `exact` + `generalisation` : **7 sur 258** codes exact/généralisation (2,7 %, IC95 Wilson 1,3 à 5,5 %) ; `exact` seul 5/150 (3,3 %, 1,4 à 7,6 %) ; `generalisation` seule 2/108
(1,9 %, 0,5 à 6,5 %). Les IC de Wilson comptent les codes comme indépendants, ce qu'ils ne sont pas (4 cas sur 32, 4 documents sur 66 portent les 7 pertes) : ils sont
indicatifs et optimistes.

Précision et rappel contre l'étalon (66 documents jugés, ≥ conditionnel ; définitions de `comparer_etalon` : jugé = certitude non basse ; correct = exact + généralisation ; rappel d'une
base haute/moyenne = un code produit lui est égal ou plus spécifique) :

| | sans | avec |
|---|---|---|
| codes jugés | 12 945 | 12 423 |
| codes corrects (exact + généralisation) | 249 | 242 |
| précision stricte | 0,0192 | 0,0195 |
| bases retrouvées / bases | 157 / 314 | 151 / 314 |
| bases retrouvées en `exact` | 147 | 142 |

Les 6 bases de l'étalon retrouvées sans l'option et plus avec elle : `45C13(DAGGER)` (B010), `11G19` (B014 : retrouvée sans l'option via le code retiré `11G1922`, classé `surspecification`),
`25K16` (B016), `44B113` et `45B` (B020), `31A56` (B043).

### 3.1. Les 7 pertes (`exact` ou `generalisation`), une à une

Cause = les assertions que les preuves du code (acceptées, sans l'option) citent en référent et que l'option rend `non_ancre`, la proposition d'où elles viennent, et la forme finie
au passé que la règle retient d'après l'analyse UDPipe (`analyse/pertes.json` : propositions, traits, preuves). Les 7 pertes sont toutes de certitude haute dans l'étalon ; une seule preuve acceptée chacune.

| # | document (cas) | code | classe | assertion rendue `non_ancre` | proposition | prédicat et forme finie retenue |
|---|---|---|---|---|---|---|
| 1 | B010 (mort-cesar-F1) | `45C13(DAGGER)` | exact | entité `dagger` (« daggers ») | « About ten togaed men surround him brandishing daggers; … » | `brandishing` (xcomp, sans forme finie propre) hérite de `surround` (root, `Tense=Past`, `VerbForm=Fin`) |
| 2 | B010 | `45C1` | généralisation | même assertion `dagger` | idem | idem |
| 3 | B016 (tentation-christ-F2) | `25K16` | exact | entité `desert` | « In a rocky desert, a man in a tunic, hands joined, turns away from a creature … » | `joined` (root, `Tense=Past`, `VerbForm=Fin`) |
| 4 | B020 (jugement-salomon-F2) | `44B113` | exact | entité `king` | « A crowned king, seated on a throne on a dais, points with his hand to a soldier who holds … » | `seated` (root, `Tense=Past`, `VerbForm=Fin`) |
| 5 | B020 | `44B1` | généralisation | même assertion `king` | idem | idem |
| 6 | B020 | `45B` | exact | entité `soldier` | idem | idem (`seated`) |
| 7 | B043 (mort-cleopatre-F4) | `31A56` | exact | entité `servante` | « À ses pieds, une servante s'est effondrée ; près du lit, une corbeille de figues renversée. » | `effondrée` (root) avec `est` (`aux:tense`, `Tense=Pres`) : passé composé |

Faits notés, sans verdict : dans 6 des 7 pertes (n° 1 à 6), la forme que l'analyseur étiquette en passé fini (`surround`, `joined`, `seated`) est, dans la phrase du texte, une forme
qui n'est pas un verbe conjugué au passé (`surround` est ici au présent comme les autres verbes de la phrase, `joined` et `seated` sont des participes en incise) ; la règle E2 lit les traits de l'analyse
et ne les corrige pas (REGLE.md, « Effets à connaître »). La perte n° 7 est un vrai passé composé (état résultant d'une description). Chaque proposition des pertes est une phrase du banc de développement
dont l'étalon retient le code en figure.

### 3.2. Gains (retirés jugés faux ou hors étalon)

- `interdit:*` : **0** code retiré (22 codes interdits ≥ conditionnel sans l'option, tous conservés avec).
- `surspecification` : 1 (`11G1922`, B014 ; c'est aussi la cause de la base `11G19` non retrouvée ci-dessus).
- `hors_etalon` : **514** codes retirés (l'étalon ne se prononce pas sur eux ; ce ne sont pas des erreurs jugées). La précision stricte passe de 249/12 945 à 242/12 423 : les corrects diminuent de 7, les non-corrects de 515.
- Sans jugement : 0.

Les retraits par document (une ligne par code retiré : classe, statut, référents rendus `non_ancre`) : `analyse/retraits.tsv`. Les 16 occurrences de prédicat qui causent les changements de lecture
(`B001 brandit`, `B003 assis`, `B010 surround/brandishing`, `B014 turned`, `B016 joined`, `B018 turned`, `B020 seated`, `B026 clasped`, `B029 tombés`, `B042 pointed`, `B043 effondrée`, `B046 veiled`, `B050 withered`,
`B061 étendue`, `B062 pointed`) sont dans `analyse/predicats_causes.tsv`. Nature des 84 assertions changées (T6 de `analyse/tables.md`) : 65 sous une forme finie étiquetée `Tense=Past`, 17 sous un passé composé
français, 2 par héritage d'un gouverneur ; par genre : 51 entités, 16 événements, 10 propriétés, 7 relations ; 0 assertion rendue `represente` par l'option ; le reste des assertions (hors portée) est identique dans les 79 documents.

## 4. X1 et X-desc

### X1 au sens du banc R (codes issus de textes non descriptifs)

Le banc ne porte pas de texte de notice ou de cartel : il porte `sujet_declare` (64 lignes, v1.1), lu comme `notice` (C4), comme `inconnu` strict (C8strict) et comme `inconnu` non strict (C8inconnu).

| config. | ancrage | option | codes ≥ cond. sans | avec | retirés | ajoutés | documents identiques |
|---|---|---|---|---|---|---|---|
| C4 (notice) | requis | ignorée (`appliquee: false`, 64/64) | 3 | 3 | 0 | 0 | 64/64 |
| C8strict | requis | ignorée (`appliquee: false`, 64/64) | 3 | 3 | 0 | 0 | 64/64 |
| C8inconnu (non strict) | par construction | appliquée (`appliquee: true`, 64/64) | 2 033 | 1 992 | 41 | 0 | 63/64 |

Les 41 codes retirés de C8inconnu (`analyse/x1_C8inconnu_retires.tsv`) ne sont pas jugés ici (l'étalon de développement est un étalon de figure ; aucun étalon de sujet n'a été appliqué).

### X-desc (jeu figé du lot D-r, genre `description`)

| classe | phrases | assertions | `represente` sans | `represente` avec | phrases touchées | assertions changées |
|---|---|---|---|---|---|---|
| marquées (marqueur de M) | 35 | 267 | 0 | 0 | 0 | 0 |
| contre-exemples | 11 | 70 | 54 | 54 | 0 | 0 |
| non marquées | 10 | 52 | 52 | 35 | 4 | 17 |

- Dans la portée d'un marqueur (35 phrases, 174 assertions dans la portée, les mêmes avec et sans) : assertions `portee = represente` : **0 sans, 0 avec** ; `represente` et `modalite = affirme` : **0 sans, 0 avec**. L'option n'a rien à retirer là (la portée y est `source`).
- Contre-exemples : 24/24 lemmes gardent leur portée attendue sans l'option et avec ; 1/1 source reste `source`.
- Phrases non marquées (hors garantie D-r) : 52 assertions `represente` sans, 35 avec (4 phrases sur 10 touchées, 17 assertions rendues `non_ancre`) ; détail dans `analyse/analyse.json`, clé `xdesc.non_marquees_touchees`.

## 5. Limites, cas non couverts

- Les jugements de développement sont des jugements de figure (32 cas) ; les 428 codes ≥ conditionnel de documents sans jugement (sondes, 2 documents propres au fichier v1.0) ne sont ni gains ni pertes ici (aucun n'est retiré).
  Une perte ou un gain dans le banc scellé n'est pas mesuré (interdit).
- 98 % des retraits (514 sur 522) sont `hors_etalon` : le jugement n'en dit rien ; aucun jugement à l'aveugle n'est fait ici (hors protocole).
- Dépendance à l'analyseur : les causes des pertes sont des étiquettes de temps de UDPipe (§ 3.1). L'étude ne mesure pas l'effet d'une analyse corrigée.
- Les IC de Wilson supposent l'indépendance des codes ; les codes d'un document et d'un cas sont corrélés. Pas de bootstrap par cas (7 pertes dans 4 cas : trop peu).
- L'ancrage est « par construction » (genre description, inconnu non strict) : l'option est sans effet, avec mention, sur les genres qui requièrent l'ancrage (X1 C4, C8strict : 0 changement).
- Les deux lancements ont tourné en parallèle ; aucun temps de calcul n'est à tirer de `couts_ms`.
- Base périmée acceptée (`index_perime`), comme en E1 : les requêtes compilées sont celles de la base, pas celles que le code de tête produirait.
- Le lot D-r et sa mesure R4 ne sont pas un objet de cette étude ; X-desc est lu avec les prédicats du lecteur, pas avec la commande (les codes de X-desc ne sont pas calculés).

## 6. Fichiers

`RESULTATS.md` ; `EMPREINTES.tsv` ; `scripts/` (`rejouer.sh`, `lancer.sh`, `lancer_x1.sh`, `construire_x1.py`, `lecture.pl`, `analyser.py`) ; `entrees/` ; `sorties/` (`sans.jsonl`, `avec.jsonl`, manifestes,
stderr, `lancement_*.txt`, `moteur_HEAD.txt`, `lecture_docs.jsonl`, `xdesc.jsonl`, `x1_*`) ; `analyse/` (`tables.md`, `analyse.json`, `retraits.tsv`, `pertes.json`, `predicats_causes.tsv`, `x1_C8inconnu_retires.tsv`).

## 7. Montées de statut (ajout du 2026-12-21)

Motif : une revue (PR 74, `ce_negation_entite.pl`) a montré que l'option, en retirant des `represente`, peut faire monter un statut par la non-monotonie de la négation. Cette section compte, sur les sorties existantes (`sorties/sans.jsonl`, `sorties/avec.jsonl`, moteur non relancé), les changements de statut des codes présents des deux côtés.
Outil : `scripts/montees.py` (lecture seule) ; détail : `analyse/analyse.json`, clé `montees_de_statut` ; montées : `analyse/montees.tsv` (en-tête seul : aucune).

**Ordre retenu** (le protocole n'a pas d'échelle explicite ; on prend l'ordre de déclaration de `statuts_noyau/1`, `oedipamaas/socle/protocole.pl` l.107-108, du plus fort au plus faible) : `etabli` > `etablissable` > `candidat` > `conditionnel` > `conditionnel_par_derivation` > `contradictoire` > `non_certifie` > `suffisante_ecartee` > `incomplet` > `rejete_par_le_verificateur` > `sans_suffisante` > `suffisante_mal_formee`. Les statuts au-delà de `conditionnel_par_derivation` ne forment pas une échelle de force démontrée ; la matrice des transitions est dans `analyse.json` pour reclasser (seule transition observée : `conditionnel` -> `non_certifie`).

| 81 documents | nombre |
|---|---|
| codes présents des deux côtés | 12 908 |
| inchangés | 12 906 |
| **montées** | **0** |
| **descentes** | **2** |
| codes apparus avec l'option | 0 |
| codes disparus (présents sans, absents avec) | 522 (520 `conditionnel`, 2 `non_certifie`) |

- Montées : aucune (liste vide).
- Descentes (toutes `conditionnel` -> `non_certifie`, jugement de développement `hors_etalon`) : B018 / `31A35` (cas `joseph-putiphar-F2`) ; B046 / `44A5` (cas `abraham-fils-identite-F4`).
- `ecartes` est vide dans les 162 sorties : aucun code n'est passé en réfutation hors de `codes`.
- Limite : la non-monotonie est donc possible en droit (contre-exemple de la revue) mais n'apparaît pas sur ce banc de développement (81 documents, un seul état de la base) ; ce zéro n'est pas une garantie. Le banc ne porte presque aucun code `etabli` ni `contradictoire` (statuts présents : `conditionnel`, `non_certifie`, `candidat`, `etablissable`), donc le scénario du contre-exemple (contradictoire -> établi) n'y est guère exposé.
