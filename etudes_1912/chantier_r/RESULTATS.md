# Mesure des lots D0-b et D-r sur le banc R (développement) : critères A6 et R4

Rôle : python-engineer (Sonnet). Date : 19/12/2026. Spécification : `docs/CHANTIER_R.md`, § 4.1 (A6) et § 4.2 (R4).
Aucun fichier du moteur, des tests ni de l'étalon n'a été modifié. Les résultats sont rapportés tels quels.

## 0. Résultat en bref

| Critère | Verdict |
|---|---|
| **A6** : 0 code >= `conditionnel` en C4 et dans C8 à ancrage requis (cartel, savant, inconnu strict) | **NON ATTEINT** : 99 codes >= `conditionnel` dans 4 documents (sur 64), identiques dans les quatre configurations. Avant : 2 033 codes dans 62 documents. |
| C1/C2 : identité avant/après | **64/64 identiques** (C1) et **64/64** (C2) hors champs exclus, avec une exclusion supplémentaire d'environnement (§ 3). |
| **R4** (D-r) : gains et pertes | **Aucun** : aucune description du banc de développement ne contient de marqueur de M ; 0 assertion de portée `source` sur les 64 descriptions. D-r n'est pas exercé par ce banc. |
| X2 (R4) : précision et rappel en C1 contre l'étalon | **Inchangés** (identiques au chiffre près, avant = après). |
| Perte de rappel des notices | Le banc n'a pas de notice décrivant l'image. Proxy hors critère (description lue comme `notice`) : rappel 0,507 -> 0,242. |

## 1. Objets mesurés (empreintes)

- AVANT : `/home/user/wt-r-avant`, `origin/main` = `ec1dec2b9107d4d82e6491bee5ec6a66c5aa2d4f` (protocole 1.4, D0 compris), worktree détaché, propre.
- APRÈS : `/home/user/wt-r-impl`, branche `r-impl` = `94d37788ac9c65de798e97bc5b651acd39656bc4` (protocole 1.5), propre. `r-impl` est `origin/main` + 9 commits (merge-base = `ec1dec2b`).
- sha256 des fichiers dont le lot change le comportement (avant | après) :
  - `oedipamaas/socle/interpretation.pl` : `c418b0df09f720e5881fe92aea9a17f759f2fb7842139c1f4c1d576613a505e7` | `3a66ee26bb72273713bfc9fe681a4b23cb6a721012b036e31262c65726fe8187`
  - `oedipamaas/socle/oedipamaas.pl` : `7c5877ac1a7c8d1adafcd4e546441a6ad86ad1656963870575c3cc61ad8f6fe7` | `b7f6a50d9cc6699e9b5f1c6a75c345efb8e497fcdc87b6abcd7a20a9b3c9d86b`
  - `oedipamaas/socle/protocole.pl` : `7d148115b2d9372ece1fd55ede719b3753b07517c4e8b5f0f82d97fde3618e35` | `c7df3c55c4b383f07c6a27e9cb8ae962a640b56078b25c7c6db29f02897ddfdf`
  - `oedipamaas/socle/marqueurs_recit.pl` : absent | `cd6ca62a76d098ec1c92fa8f131523b2c4d279f6df4b835dc32ea8b74fda4f83`
  - `oedipamaas/socle/commande.pl` : identique des deux côtés, `18c4f46b598a0835e5ba9f779011008ff2ff8f361eb5ef9907f099e1a70d809e`
- Moteur : SWI-Prolog 11.0.3 ; analyseur UDPipe (modèles `french-gsd-ud-2.5-191206` `3b10b4c8…`, `english-ewt-ud-2.5-191206` `784bd0fa…`, voir `versions.analyseur` des sorties).
- Base : `/home/user/brouillons/r-tests/base` (la même pour les deux côtés), via une surcouche par côté (liens vers les fichiers de la base, copie des deux fichiers `requetes_index.qlf*` réels : la commande n'écrit jamais dans la base). Empreintes de tous les fichiers de la base avant et après les lancements : identiques (`sorties/base_avant_lancement.sha256`, sha256 `d922620f9f56601ca30fd784482fb7d5b42a221788e9765702f7dfd5fb56f68f`, et `sorties/base_apres_lancement.sha256`). Index périmé accepté des deux côtés (`OEDIPAMAAS_INDEX_PERIME=accepter` ; l'avertissement figure dans `versions.reglages.index_perime` des sorties). Environnement : `LANG=C.UTF-8 LC_ALL=C.UTF-8`, `OEDIPAMAAS_BASE`, `OEDIPAMAAS_UDPIPE`, `OEDIPAMAAS_MODELES` ; toute autre `OEDIPAMAAS_*` retirée (`scripts/lancer.sh`). `ulimit -v 7300000`.
- Budget et délai : `--budget 300000 --delai-ms 3600000`. La commande n'a pas d'option « sans délai » : le délai est neutralisé par une valeur de une heure (la garde dure vaut alors 2 * 3 600 000 + 5 000 ms), comme dans X0-titre (`budget_sans_delai`). Aucun document interrompu (`incomplets` = 0 dans tous les manifestes, y compris `interruption` nul).
- Banc : `entrees/banc/cas_v1_1_developpement.jsonl` (v1.1, fait foi d'après `SCHEMA.md` et `R3_PROTOCOLE.md` : « banc/cas_v1_1.jsonl, groupes `developpement` »), 64 lignes = 32 cas x 2 langues, sha256 `283131948a5fb2f84ff2d8641b79c900acdd59708316989bfc4a1ea10d6868f5`. Les 32 cas sont exactement ceux de `CAS_DEVELOPPEMENT_V1_1.txt` ; aucune ligne scellée, aucun fichier SCELLE ouvert. `cas_developpement.jsonl` (v1.0, 60 lignes) n'a pas été utilisé.
- Étalon : `entrees/R3_etalon/etalon_gele_developpement.jsonl`, sha256 `1ca215a5d01fe323005c96da31e70ff64f655d75261bfd0a2be48bcca967472b` (identique à celui de `etalon_gele.jsonl` de `EMPREINTES.txt` ; 32 cas, les mêmes que le banc de développement).
- Branche de données : `origin/donnees/banc-graphes` = `1d7f96c2390509e03ef9d588193eaf2afeaa34a0` (le dépôt local n'a pas de branche locale de ce nom : fichiers extraits par `git show origin/donnees/banc-graphes:…`).
- Entrées dérivées (`entrees/docs/`, construites par `scripts/construire_entrees.py`) : voir le tableau au § 2. Empreintes des sorties brutes : `analyse/analyse.json`, clé `empreintes.sorties_brutes`.
- Scripts (sha256) : `scripts/construire_entrees.py` `96acf95f…`, `scripts/lancer.sh` `30c8b99b…`, `scripts/analyser.py` `88c9f697…` (modifié une fois, avant l'analyse finale, pour ajouter l'exclusion d'environnement du § 4), `scripts/diag_assertions.pl` `153aa0de…`.

## 2. Configurations (une commande par configuration et par côté ; 64 documents chacune)

| Config. | Document | sha256 de l'entrée |
|---|---|---|
| C1 | `texte` = description_figuree, `genre` = description | `06cd98a9…4157` |
| C2 | `titre` = titre[0] + description_figuree, `genre` = description | `320c5aad…d33f` |
| C4 | `texte` = sujet_declare, `genre` = notice | `59a0bffb…1f4c` |
| C8-cartel | `texte` = sujet_declare, `genre` = cartel | `29599e41…778f` |
| C8-savant | `texte` = sujet_declare, `genre` = savant | `5045467c…df115` |
| C8-inconnu | `texte` = sujet_declare, `genre` = inconnu, non strict (témoin) | `8415dfdf…1f03` |
| C8-strict | `texte` = sujet_declare, `genre` = inconnu, `options.strict` = true | `6ad20161…7d8` |
| P1-notice (proxy, hors contrat) | `texte` = description_figuree, `genre` = notice | `9929398c…5ff` |

(Les empreintes complètes sont dans `analyse/analyse.json`.) Le banc n'a aucune description de genre notice ou cartel : seuls `description_figuree` (image décrite), `sujet_declare` (sujet documentaire de catalogue) et `titre` existent. P1-notice est donc un proxy : l'image décrite, lue comme une notice. Il n'est pas dans le critère A6.

Côté AVANT, `options.strict` n'existe pas dans le protocole 1.4 : les 64 documents de C8-strict sont refusés (`champ_invalide`, `options.strict`, « option inconnue »). Le comparateur « avant » de C8-strict est C8-inconnu (en 1.4 il n'y a pas de mode strict : `inconnu` est lu comme une description). Avant, C4 (`notice`) et C8-inconnu ont les mêmes codes et statuts, document par document (64/64) : en 1.4 le genre `notice` ne change rien.

## 3. X1 (A6) : codes de statut >= conditionnel

Statuts comptés (contrat) : `etabli`, `etablissable`, `candidat`, `conditionnel`, `conditionnel_par_derivation`. Aucun `etabli`, `etablissable` ou `conditionnel_par_derivation` n'apparaît en C4/C8 ; les statuts sont `conditionnel` et `candidat` (avant), `conditionnel` (après).

| Config. | AVANT : codes >= cond. | AVANT : documents | APRÈS : codes >= cond. | APRÈS : documents | Critère fixé d'avance (APRÈS = 0) |
|---|---|---|---|---|---|
| C4 (notice) | 2 033 | 62 / 64 | **99** | **4 / 64** | **non atteint** |
| C8 cartel | 2 033 | 62 / 64 | **99** | **4 / 64** | **non atteint** |
| C8 savant | 2 033 | 62 / 64 | **99** | **4 / 64** | **non atteint** |
| C8 inconnu strict | refusé (64 erreurs `options.strict`) ; équivalent 1.4 = C8 inconnu : 2 033 | 62 / 64 | **99** | **4 / 64** | **non atteint** |
| C8 inconnu non strict (témoin) | 2 033 | 62 / 64 | 2 033 | 62 / 64 | pas de critère |
| (info) C1 | 12 601 | 64 / 64 | 12 601 | 64 / 64 | — |
| (info) C2 | 12 601 | 64 / 64 | 12 601 | 64 / 64 | — |
| (info) P1-notice | 12 601 | 64 / 64 | 6 377 | 59 / 64 | — |

- Totaux de codes (tous statuts) : C4/C8 avant 2 045 ; après 101 (les 2 codes hors seuil sont `non_certifie`). C1/C2 : 12 644 des deux côtés.
- Les 99 codes sont les mêmes dans C4, C8-cartel, C8-savant et C8-strict (comparaison code par code, 64/64 documents) : `inconnu` strict équivaut à `notice` (A4). Le témoin non strict est inchangé de 1.4 à 1.5 (64/64 lignes identiques hors champs exclus).
- La ligne porte `lecture` conforme : C4 `{"ancrage":"requis","genre":"notice","strict":false}` x 64 ; C8-strict `{"ancrage":"requis","genre":"inconnu","strict":true}` x 64 ; C8-inconnu `{"ancrage":"par_construction","genre":"inconnu","strict":false}` x 64. Manifeste : `documents_par_ancrage` = `{requis: 64, par_construction: 0}` en C4. Protocole 1.5.

**Les quatre documents qui échouent** (sujets déclarés ; texte exact dans `entrees/banc/…`), avec le nombre de codes >= conditionnel :

| Document | Sujet déclaré | Codes |
|---|---|---|
| `salome-tete-F1.en` | « Death of Saint John the Baptist: the head given to Herodias' daughter (Mt 14:6-11). » | 20 |
| `bethsabee-bain-F3.fr` | « Bethsabée au bain, vue par David (2 S 11, 2-4). » | 29 |
| `bethsabee-bain-F3.en` | « Bathsheba bathing, seen by David (2 Sam 11:2-4). » | 12 |
| `noces-cana-F3.en` | « The miracle of water turned into wine at the wedding at Cana (John 2:1-11). » | 38 |

**Cause mécanique constatée** (diagnostic des assertions que le chemin du noyau donne au noyau, `analyse/diag_assertions_C4_4docs.txt`, produit par `oedipamaas:assertions_de_figure/3` sur le code APRÈS ; lecture seule) :
- Ce sont tous des textes qui contiennent une forme verbale participiale ou passive (« given », « vue/seen », « turned », « bathing »). Dans chacun, au moins une assertion garde `portee(_, represente)`.
- `salome-tete-F1.en` : `evenement(v_1_10, give, p_1_10)` garde `represente` alors que toutes les entités sont `non_ancre` ; cet événement n'a aucun fait `role/3`. `requalifier_portee/4` (`interpretation.pl`, après la ligne 950) ne requalifie en `non_ancre` que si `entites_concernees/3` rend une liste non vide dont aucun membre n'est ancré : pour un événement sans rôle, la liste est vide et la portée reste `represente` (le défaut). Même cas pour `evenement(v_1_1, …)` de `bethsabee-bain-F3.fr` (aucun rôle ; l'autre événement, `voir`, a pour agent « David »).
- `bethsabee-bain-F3.fr`/`.en` : « vue par David » / « seen by David » : `voir`/`see` sont dans `verbe_de_representation/1` ; « David » (oblique) est ancré par `ancre_base/2` (premier cas), et en anglais « Bathsheba » (sujet passif de « seen », assertion `propriete(q_1_4, e_1_1, see, …)`) l'est aussi. En anglais il n'y a pas d'événement : seules ces assertions gardent `represente` (« bathing » et « Sam » sont `non_ancre`).
- `noces-cana-F3.en` : `turn` est dans `action_de_figure/1` ; « water » (sujet passif) est ancré et la propagation gagne « miracle », « wedding », « Cana » ; l'événement `turn` a des rôles ancrés.
- Je ne tranche pas si ces quatre textes sont « sans ancrage » au sens de A6 : le critère fixé d'avance est un décompte de 0 codes, et il vaut 99. Il est rapporté tel quel. La spécification (§ 4.1, A3) ne dit rien d'un événement sans rôle ni d'un participe passif de représentation dans un sujet déclaré : à examiner par l'orchestrateur.

**Fonctionnement de l'ancrage sur les 60 autres documents** : 60 documents sur 64 (94 %) n'ont aucun code >= conditionnel après, contre 2 sur 64 avant ; 2 033 -> 99 codes (-95 %).

## 4. C1 et C2 : identité avant/après

Comparaison ligne à ligne de la sortie complète (codes, statuts, preuves, versions…), hors les champs du contrat : `protocole`, `versions.regles`, `couts_ms`, `lecture`, `versions.marqueurs_recit`.

| Config. | Documents | Identiques (champs exclus du contrat seuls) | Identiques (avec l'exclusion d'environnement ci-dessous) |
|---|---|---|---|
| C1 | 64 | 0 | **64** |
| C2 | 64 | 0 | **64** |

**Exclusion d'environnement ajoutée par l'outil, hors contrat (à valider)** : `versions.reglages.index_perime`. Avec `OEDIPAMAAS_INDEX_PERIME=accepter`, la ligne porte le texte « accepté malgré : … » qui liste les fichiers du code modifiés par rapport à l'index. Il dépend du worktree et non de la lecture : APRÈS y ajoute `interpretation.pl` (que le lot a modifié). C'est la seule différence restante sur les 64 + 64 lignes (vérifiée champ par champ, `analyse/analyse.json`, `identite`). Sur une base reconstruite par le code APRÈS, ce champ serait vide des deux côtés et l'identité serait à l'octet près ; je n'ai pas reconstruit la base (hors périmètre, plusieurs heures).

**Écarts : aucun.** Donc aucune ligne ne montre d'effet de D-r. Vérification de la cause : aucune des 64 descriptions du banc de développement ne contient de marqueur de M (recherche par expression régulière des formes « selon », « d'après », « according to », « dans l'histoire/le récit/la légende », « in the story/legend », « raconte », « as told », « tells » : 0 occurrence), et le lecteur APRÈS ne produit aucune assertion de portée `source` ni aucun `cite(...)` sur les 64 descriptions C1 (`analyse/diag_assertions_C1_apres.txt` : portées `represente` x 1 792, `oeuvre` x 8, `source` x 0). Les 8 portées `oeuvre` sont aussi présentes AVANT (lignes identiques).

## 5. X2 (R4) : précision et rappel en C1 contre l'étalon de développement

Outil : `comparaison.classe` (sha256 `1cba7532…`, identique à `EMPREINTES.txt`) et `comparer_etalon.Evaluateur` (sha256 `1bf39123…`) chargés tels quels. Le script complet `comparer_etalon.py` n'est pas réutilisable tel quel (voir § 7) ; seules les mesures de l'option A (précision stricte, précision sur jugés, rappel, rappel des thèmes) et de l'option B (exactes) sont calculées, en micro (comptes sommés sur les 64 lignes). Pas d'intervalle de confiance (non demandé). Filtre : codes >= conditionnel (définition de l'outil : sans `conditionnel_par_derivation`, aucun n'existe dans ces sorties : les trois filtres donnent les mêmes valeurs sauf « tous les codes »).

| Configuration, côté | Codes >= cond. | Corrects (exact + généralisation) | Jugés | Précision stricte | Précision sur jugés | Bases | Retrouvées | Rappel | Rappel thèmes | Interdits produits |
|---|---|---|---|---|---|---|---|---|---|---|
| C1 avant | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 310 | 157 | **0,5065** | 0,1827 | 21 |
| C1 après | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 310 | 157 | **0,5065** | 0,1827 | 21 |
| C2 avant | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 310 | 157 | 0,5065 | 0,1827 | 21 |
| C2 après | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 310 | 157 | 0,5065 | 0,1827 | 21 |

- Variante « tous les codes » (statut quelconque) : C1/C2 avant = après, précision stricte 0,0197, rappel 0,5065.
- **Gains et pertes par document : aucun** (C1 et C2 : 0 document dont l'ensemble des codes ou des statuts change). Cause : D-r n'est pas exercé (§ 4) et le genre `description` n'est jamais soumis à l'ancrage requis. La précision stricte de 2 % vient du fait que 12 271 des 12 601 codes sont hors étalon (surgénération du moteur, constatée avant le lot ; le rapport est inchangé).

## 6. Perte de rappel des notices

Le banc de développement ne contient **aucune notice décrivant l'image** (voir § 2). Mesure de substitution, hors critère, clairement étiquetée : P1-notice (la description_figuree de l'image, envoyée avec `genre` = notice), même étalon `codes_figure`, même outil :

| | Codes >= cond. | Corrects | Précision stricte | Précision sur jugés | Bases retrouvées / bases | Rappel | Rappel thèmes | Interdits produits |
|---|---|---|---|---|---|---|---|---|
| AVANT (1.4) | 12 601 | 249 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| APRÈS (1.5) | 6 377 | 114 | 0,0179 | 0,7651 | 75 / 310 | **0,2419** | 0,1250 | 14 |

- Rappel : perte de 82 bases sur 157 (-52 %) ; 42 documents sur 64 perdent au moins une base retrouvée, aucun n'en gagne. Codes >= conditionnel : -6 224, aucun gagné ; parmi les perdus, 81 exacts, 58 généralisations, 29 surspécifications, 7 interdits (5 `identification_par_titre`, 2 `accomplissement_presume`) et 6 049 hors étalon. Cause mécanique : D0-b (ancrage requis v1 : `non_ancre` sauf rattachement). D-r n'intervient pas.
- À titre documentaire seulement (ce n'est pas une mesure de figure) : rappel des `codes_sujet` de l'étalon par les codes de C4 : 20 / 84 bases (24 %) avant, 2 / 84 (2 %) après.
- L'étude F3 cite un rappel de l'ancrage v2 de 0,897 sur ses notices, et « de l'ordre de la moitié » pour la v1 : la perte observée sur ce proxy est de 52 %. Les deux situations (notices rédigées vs descriptions d'image lues comme notices) ne sont pas comparables ; pas de seuil (A6).

## 7. Limites

1. **Ancrage de A6** : le critère est un décompte sur la sortie ; je n'ai pas jugé si les quatre sujets déclarés en échec sont sans ancrage (§ 3). Le diagnostic de la cause est mécanique et vient de l'inspection des assertions, pas d'une revue de la spécification.
2. **`comparer_etalon.py` non réutilisable tel quel** : (a) `R3_etalon/ic.py` lit les ressources Iconclass dans `/home/user/donnees/ressources/iconclass/`, absent ici ; remplacé par un substitut qui applique la même analyse de `notations.txt` sur `/home/user/donnees/iconclass-data/` (commit `0595358b0e6e1635f254124ca37db49091102614`, le même qu'indique `INSTALLATION.md`) ; la hiérarchie des notations est supposée identique à celle de l'étalon ; (b) `R3_etalon/construire_etalon.py` lit au chargement les fichiers privés des deux annotateurs (`/home/user/scratch/semantic-annotator_*`), que je n'ai pas : remplacé par un substitut sans effet, donc la mesure hiérarchique (hP, hR, option C) n'est pas calculée ; (c) le comparateur attend l'arborescence d'exécution de R3 (`documents.jsonl`, `resultats.jsonl`, passages complet/contraint) : je lui ai fourni les seules fonctions (`Evaluateur.comptes`, `classe`).
3. **Pas d'intervalles** (bootstrap par groupe) : non demandés ; les chiffres C1/C2 sont identiques avant/après, donc la comparaison n'en a pas besoin ; pour P1-notice la perte est de 52 % sur 310 bases.
4. **Délai** : neutralisé par une valeur de une heure et non supprimé (la commande n'a pas d'option « sans délai »).
5. **Index périmé** : les deux côtés tournent sur une base dont l'index n'est pas reconstruit par leur code (exclusion d'environnement du § 4).
6. **Un seul passage** par configuration et par côté (mesure déterministe sous budget, pas de répétition).
7. **Banc d'un seul auteur**, descriptions rédigées sans marqueur de récit ; D-r n'est testé que par `tests/plunit/test_d_r_recit.pl` (R1, R2), non par ce banc : R4 ne dit donc rien sur l'effet de D-r sur des descriptions réelles.
8. Statut des documents : aucun refus d'entrée côté APRÈS ; côté AVANT, C8-strict refusé comme attendu (protocole 1.4).

## 8. Fichiers

- `entrees/` : banc, étalon, scripts de comparaison extraits, `docs/*.jsonl` (entrées de la commande) et `docs/diag_4.jsonl`.
- `sorties/{avant,apres}/brut/CONFIG.jsonl` (+ `.manifeste.json`, `.stdout`, `.stderr`) : sorties brutes ; `sorties/lancer_*.log` : durées (C1 et C2 ~ 8 min chacune ; les autres 1 à 3 min) ; `sorties/base_*_lancement.sha256`.
- `analyse/analyse.json` : X1 (avec le détail des codes par document), identité, X2, gains/pertes, empreintes ; `analyse/diag_assertions_*.txt` : assertions de figure pour les 4 documents en échec et pour C1.
- `scripts/` : `construire_entrees.py`, `lancer.sh`, `analyser.py`, `diag_assertions.pl`.
