# Protocole préinscrit du jeu indépendant de sélection contextuelle des sens (SEL) : version 0.2, projet à figer

> **Version 0.2 du 20/12/2026** (rôle `researcher`) : intègre les décisions de la propriétaire du 20/12 (SEL.Q1, Q2, Q3, Q4, Q5, Q6 / Q-B4, Q7, Q8) et le réservoir v2 (§ 2.4 à 2.6, § 3.6). **La version 0.1 est gardée telle quelle** (`PROTOCOLE_SEL_v0.1.md`, SHA-256 `233b4faf…`) ;
> les mesures et chiffres du 19/12 qu'elle contient restent valables pour le réservoir v1 (`reservoir/`, inchangé). Les passages modifiés ou ajoutés sont marqués **[0.2]** ; ce qui reste ouvert est marqué **[OUVERT]**. Aucune annotation n'a été faite.
>
> **Statut : projet.** Rédigé le 19/12/2026 par le rôle `researcher` pour X7.0 de `docs/ETUDE_SELECTION_CONTEXTUELLE.md` (§§ 3.5, 4.1 à 4.7, 6 et 7). **Il n'est pas figé.**
> Il le sera, avant toute annotation, par l'orchestrateur : commit du fichier, SHA-256 noté au journal, puis version numérotée ; toute modification postérieure est une
> nouvelle version, justifiée, et les mesures faites sous l'ancienne restent rapportées. **Aucune annotation n'a été faite** ; le jeu principal n'est pas tiré ; le pilote est
> préparé en partie seulement (§ 12).
>
> **Ce jeu n'est pas le « jeu indépendant » de qualification du moteur** (bancs scellés, `QUALIFICATION_HUMAINE.md`). Il sert à mesurer des **politiques de classement** des sens
> admissibles de K (étude, § 5.1) ; il ne qualifie ni le moteur ni le codage, et il n'autorise pas à employer le mot « plausibilité » (§ 4.8 de l'étude ; SEL.Q8).
>
> **Décisions de la propriétaire du 20/12** (citées par l'orchestrateur ; elles remplacent, quand elles les contredisent, les « hypothèses de travail » de la version 0.1) : **SEL.Q1** deux agents indépendants plus adjudication, cible de 25 % annoté par des humains, répartie entre les langues ; **SEL.Q2** comparaisons neuronales hors ligne autorisées, en évaluation seulement, sous réserve de licences, jamais comme référence ni comme dépendance ; **SEL.Q3** classement et abstention explicites, restriction sous budget avec classes non examinées et incomplétude, aucune exclusion par le seul rang ; **SEL.Q4** compléter le réservoir par des descriptions visuelles comparables en français et en anglais ; **SEL.Q5** plusieurs sens admissibles, mesures fines plus supersens ; **SEL.Q6 / Q-B4** n'archiver publiquement que les textes dont la réutilisation est effectivement permise, avec provenance, attribution et licence explicites ; en cas d'incertitude, conservation privée et archivage public des seuls identifiants, empreintes et recettes de récupération ; jamais de contenu tiers sous CC0 par défaut ; DBnary traitée comme CC BY-SA ; **SEL.Q7** signaux de corpus patrimoniaux externes autorisés, strictement partitionnés ; **SEL.Q8** « plausibilité » réservée aux méthodes évaluées indépendamment.

> **Décision de la propriétaire du 19/12** (citée par l'orchestrateur) : « préparer […] le jeu indépendant de sélection contextuelle avec plusieurs sens de référence
> admissibles ». Elle correspond à SEL.Q5 (b), demandée désormais (consigne de la tâche). Les autres choix ouverts (§ 11) **ne sont pas tranchés** ; quand le protocole en suppose un pour avancer, il est
> marqué **[provisoire]** et n'engage personne.
>
> **Étiquettes** : [E] repris de l'étude (lu dans `docs/ETUDE_SELECTION_CONTEXTUELLE.md`) ; [R] repris du registre (`docs/REGISTRE_DECISIONS.md`) ; [L] mesuré ou produit localement le 19/12 (scripts de `scripts/`) ;
> [NV] non vérifié ; [P] proposition de ce protocole, à ratifier.

---

## 1. Objet et limites

1.1 **Objet** [E § 4.1] : mesurer, sur des occurrences de mots polysémiques en contexte, si une politique de classement met en tête un sens acceptable, avec des annotateurs isolés
et des textes distincts des bancs de développement et de qualification.

1.2 **Ce que le jeu ne fait pas.** Il ne retire aucun sens (I8, F-18 : jamais d'exclusion logique ; SEL.Q3 reste ouverte) ; il ne lit ni les statuts, ni les preuves, ni les références de K ; il ne
mesure pas l'effet sur les preuves ni sur la précision du codage (X7.10, sur le banc de développement, puis qualification par l'orchestrateur).

1.3 **Séparation avec la qualification.** Les annotateurs et le jeu ne voient aucun banc de qualification ; la disjonction des textes avec ces bancs **ne peut pas être vérifiée par cet auteur**,
qui n'a pas ouvert leurs références (§ 3.5 et SEL.Q4). Elle repose sur une liste d'exclusion à compléter par l'orchestrateur.

---

## 2. Textes sources

### 2.1 Réservoir tiré [L]

Téléchargé le 19/12/2026 (User-Agent générique, sans clé d'API, sans information sur le projet) ; manifestes dans `brut/*/MANIFESTE.json`.

| source | langue, genre | accès | licence lue au téléchargement | champ texte | notices lues | éligibles (≥ 15 mots) | réservoir |
|---|---|---|---|---|---|---|---|
| Art Institute of Chicago (AIC) | en, cartel | API publique `api.artic.edu/api/v1/artworks/search`, 139 pages | `info.license_text` de **chaque réponse** : le champ `description` en **CC BY 4.0**, « all other data » en CC0 1.0 (conditions d'artic.edu) | `description` (HTML retiré) | 13 875 (total annoncé 13 875) | 13 843 | 2 000 |
| Cleveland Museum of Art (CMA) | en, cartel | `openaccess-api.clevelandart.org/api/artworks/?cc0=1`, 43 pages | champ `share_license_status` = **CC0** pour les 42 634 notices ; champ `copyright` vide partout ; la licence de `description` n'est pas distinguée de celle de la notice | `description` | 42 634 (annoncé 42 635 : une notice absente des réponses, non identifiée) | 15 681 | 2 000 |
| Joconde (POP, musées de France) | fr, notice | fichier `joconde.csv` (1 260 833 876 octets, SHA-256 `03affbb3…da3b`, `Last-Modified` 16/12/2026) du jeu data.gouv.fr `5b448216a3a729752eb11d6f` | **Licence Ouverte v2.0** au niveau du jeu (`license` = `lov2`) ; **réserve de POP** (§ 2.2) | `Description` | 1 074 350 | 208 214 | 4 000 |

Total : **8 000 textes**, 4 000 par langue (cible de l'étude : 2 000 à 5 000 par langue). Le français vient d'une seule source : l'anglais de deux.
Les notices ont au moins 15 mots ; la langue est vérifiée par un décompte de mots-outils (douze notices AIC, trois CMA et 1 755 Joconde écartées pour langue). Les doublons exacts de texte normalisé
sont retirés avant tirage (4 446 pour AIC, 6 657 pour CMA, 26 704 pour Joconde : séries et reprises de formules). Tirage : rang SHA-256(« 20261219|source|identifiant »), plafond par département (AIC, CMA : 400)
ou par musée (Joconde : 60, comme la mesure du 28/11), sans autre stratification. `reservoir/MANIFESTE_RESERVOIR.json` (SHA-256 de `reservoir.jsonl` : `990ba93c…8802`) ; le rejeu donne les mêmes octets.

Deux tentatives de téléchargement abandonnées sont conservées à part (`brut/*_tentative1_abandonnee`, avec leur note) : pagination refusée par l'API d'AIC au-delà de 1 000 résultats (403), arrêt prématuré de
mon script pour Cleveland (condition d'arrêt fausse). Aucun texte de ces tentatives n'est dans le réservoir.

### 2.2 Réserve de licence sur Joconde (à trancher : SEL.Q4)

La page `pop.culture.gouv.fr/donnees-ouvertes` (lue le 19/12) dit que les informations consultables sur POP sont « pour partie soumises, expressément ou supposément, au droit d'auteur » et que seules les informations
publiques téléchargeables sur `data.culture.gouv.fr` sont librement réutilisables. Le fichier a été pris à l'adresse de ressource du jeu de données `data.gouv.fr` (celle que `outils/moisson/joconde.py` emploie déjà) ;
`data.culture.gouv.fr` redirige (301) vers `culture.data.gouv.fr`, qui n'est pas joignable depuis la session. La licence est donc celle **du jeu de données**, sans licence par champ. Les descriptions sont des textes rédigés
par les musées. Je retiens la Licence Ouverte v2.0 (mention de la source, du producteur et de la date de mise à jour : 16/12/2026) ; **la propriétaire doit confirmer** que cela suffit pour un usage d'évaluation interne et pour toute
diffusion du jeu. Le champ `Artiste_sous_droits` est renseigné pour 9 879 notices éligibles (droit de l'artiste sur l'œuvre, non sur la description) : conservé dans les métadonnées, non filtré.

### 2.3 Limites du réservoir v1 [L] (la version 2 les corrige en partie : § 2.4 à 2.6)

- **Genres.** `QUALIFICATION_HUMAINE.md` § 1 et l'étude (§ 4.2) demandent au moins 15 % pour chacun des genres (notice, cartel, description visuelle, texte savant). Les trois sources imposées ne donnent que « notice »
  (fr) et « cartel » (en) : le genre est **confondu avec la langue** et deux genres manquent (L3, § 11).
- **Contenu.** La médiane est de 33 mots pour Joconde, 100 pour AIC, 80 pour CMA. Beaucoup de descriptions Joconde sont techniques (« Mine de plomb. Annotations de couleurs… »). Aucun filtre sur le contenu iconographique
  n'est appliqué (L9).
- **Quasi-doublons internes.** À 50 % d'inclusion de 5-grammes, 1 909 paires touchent 729 textes du réservoir (AIC 422, CMA 129, Joconde 1 358 paires ; `reservoir/rapport_quasi_doublons.json`). **[0.2]** Le réservoir v2 applique la règle du § 3.6 (mesure refaite le 20/12 : 1 909 paires et 729 textes, identiques).

### 2.4 Complément du 20/12 : descriptions visuelles [0.2] [L]

**Objectif** (SEL.Q4) : limiter la confusion entre langue, genre et établissement source, en ajoutant des textes qui décrivent **ce que montre l'objet ou l'image**, en français et en anglais. **Méthode** : recherche de sources (consultées le 20/12/2026, sans clé ni compte, requêtes en termes généraux), lecture de la licence à la source, téléchargement dans des dossiers neufs
de `brut_2012/` (un manifeste chacun), extraction (`scripts/extraire_corpus_2012.py`), tirage (`scripts/tirer_reservoir_v2.py`). Rapport complet des sources écartées : `MANIFESTE_2012.json`.

**Critère de genre** (fixé avant lecture des volumes) : le genre « description visuelle » est celui d'un **champ** dont la source dit qu'il décrit l'apparence de l'objet ou de l'image (texte alternatif d'accessibilité ; champ « Description » d'une notice d'objet décrivant sa forme et son décor),
non d'un cartel ni d'une notice documentaire. **Le genre est donc déclaré par le champ, non établi texte par texte** ; un échantillon de sept textes par source a été lu pour contrôle (non un jugement de chaque texte ; aucune annotation du jeu).

| source retenue | langue | champ et licence lue à la source | éligibles (≥ 15 mots) | dans le réservoir v2 |
|---|---|---|---|---|
| AIC, texte alternatif des images (`thumbnail.alt_text`) | en | **CC0 1.0** : « All other data in this response is licensed under a Creative Commons Zero (CC0) 1.0 designation and the Terms and Conditions of artic.edu » (`info.license_text` du dump complet ; seul `description` est en CC BY 4.0) | 1 336 (sur 124 210 textes alternatifs ; **22 314 écartés : gabarit « A work made of … » généré à partir du champ medium**) | 400 |
| Cooper Hewitt (Smithsonian), `notes[Description]` | en | **CC0** (`metadata_usage.access` de chaque enregistrement, 3 492 sur 3 492) | 2 374 | 370 |
| NMAAHC (Smithsonian), `notes[Description]` | en | **CC0** (1 443 enregistrements ; 1 010 « None » écartés) | 1 187 | 200 |
| NMAfA, Smithsonian Gardens (Smithsonian) | en | **CC0** | 7 ; 27 | 7 ; 26 |
| Palissy (POP, ministère de la Culture), `Description` | fr | « Licence Ouverte / Open Licence » (`fr-lo`, **v1.0**) au niveau du jeu data.gouv.fr 615bcdd729be9185b3b0681a ; **réserve de POP** ; champ `Copyright` par notice | 52 081 (50 303 détenteur ministère seul ; 1 778 détenteur tiers ou non indiqué) | 1 000 |

Fragments Smithsonian : 16 sur 256 par unité (préfixes de hachage 00 à 0f), partition aléatoire par construction. Palissy : 296 338 notices lues.

**Sources écartées** (détails et vérifications dans `MANIFESTE_2012.json`) : Met (aucun champ descriptif) ; NGA (aucune description visuelle : bibliographie, expositions) ; Rijksmuseum (descriptions visuelles en néerlandais, anglais sans description visuelle) ; Cleveland (champs complémentaires vides) ;
**Paris Musées (jeton exigé : inscription, écartée)** ; Europeana (clé) ; Wikimedia Commons / Wikidata (licence par fichier, texte en CC BY-SA, légendes courtes ; HTTP 429, volume non mesuré) ; V&A (visuel en anglais, licence « section 9 » non lue : **privé seulement si utilisé**, non téléchargé) ; Louvre (aucune licence ouverte trouvée) ;
Inventaire normand (pas de champ de description) ; Mérimée (téléchargé, non utilisé : 720 notices sur 46 816) ; SMK (injoignable).

### 2.5 Réservoir v2 : strates et comptes [0.2] [L]

Réservoir v2 : **10 003 textes** (`reservoir_v2/`, SHA-256 de `reservoir_v2.jsonl` au manifeste), dont 60 textes du pilote conservés en priorité (marqués). Chaque texte a : langue, genre, **groupe de genre** (cartel_notice ou description_visuelle), établissement, strate, licence du champ, statut d'archivage.

| langue | genre (groupe) | source | établissement | textes | statut d'archivage |
|---|---|---|---|---|---|
| en | cartel | AIC `description` | Art Institute of Chicago | 2 000 | public (CC BY 4.0, attribution) |
| en | cartel | Cleveland | Cleveland Museum of Art | 2 000 | public (CC0 de la notice) |
| en | description visuelle | AIC `alt_text` | Art Institute of Chicago | 400 | public (CC0 du champ) |
| en | description visuelle | Smithsonian | Cooper Hewitt 370 ; NMAAHC 200 ; Smithsonian Gardens 26 ; NMAfA 7 | 603 | public (CC0) |
| fr | notice | Joconde | 324 noms distincts de musées (plafond 60 par musée) | 4 000 | **privé seulement** (réserve de POP) |
| fr | description visuelle | Palissy | ministère seul 500 ; détenteurs tiers : Seine-et-Marne 170, Champagne-Ardenne et Aube 170, AGIR-Pic 160 | 1 000 | **privé seulement** |

Total : en 5 003 (4 000 cartel, 1 003 visuelle), fr 5 000 (4 000 notice, 1 000 visuelle). **Établissements par cellule** : en cartel 2, en visuelle 5 (dont AIC, commun avec les cartels), fr notice 324 noms, fr visuelle 5 (« établissement » = détenteur indiqué dans la notice, voir ci-dessous).
Détail : `reservoir_v2/comptes_strates_v2.json`, `reservoir_v2/reservoir_v2_ids.tsv` (archivable), `reservoir_v2/rapport_tirage_v2.json`.

**Confusions qui subsistent [dites sans détour]** :
1. **En français, le genre reste lié à l'établissement.** Les notices viennent de musées (Joconde), les descriptions visuelles du patrimoine mobilier protégé (Palissy) ; « établissement » y est le détenteur du droit indiqué dans la notice (ministère, ou département, région, association), non un musée. Aucun cartel français, aucune description visuelle de musée français sous licence ouverte lisible sans inscription n'a été trouvé.
2. **En anglais, un seul établissement (AIC) a les deux genres** : c'est le seul contraste genre/établissement net (texte alternatif contre `description`, mêmes œuvres exclues l'une de l'autre : un texte par objet).
3. **Longueur** : médiane de 19 mots pour les textes alternatifs d'AIC contre 100 pour ses cartels ; 26 (Palissy) contre 33 (Joconde) ; 35 (Cooper Hewitt). Le genre est confondu avec la longueur en anglais.
4. **Biais de sélection du seuil de 15 mots** : il ne garde que 1,1 % des textes alternatifs d'AIC (1 336 sur 124 210) ; les 94 % de gabarits « A work made of … » sont écartés par une règle de contenu ajoutée après lecture d'un échantillon (essai 1 abandonné, `corpus_extrait_2012_essai1_abandonne/NOTE.txt`).
5. **Contenu iconographique** (L9) : Palissy décrit surtout la forme et la matière (« Calice en argent, avec sa coupe… ») plus que des scènes ; Cooper Hewitt est mêlé d'estampes, de dessins et de textiles. Aucun filtre.
6. **Anglais et français ne sont pas appariés par œuvre.** Les genres ne sont pas annotés texte par texte.

### 2.6 Licences et archivage [0.2] (SEL.Q6 / Q-B4)

Règle appliquée par le champ `statut_archivage` de `reservoir_v2_ids.tsv` : **public** seulement si la licence du champ texte est lue à la source et ne laisse pas de réserve de tiers ; sinon **prive_seulement**. Dans tous les cas : provenance (URL, date), attribution et licence de la source restent attachées au texte (`licence_champ_texte`,
`motif_statut`) ; **la licence de la source est conservée, jamais remplacée par CC0**. Public possible, avec attribution : AIC `description` (CC BY 4.0, mention obligatoire), AIC `alt_text` (CC0 de la source, conditions d'artic.edu), Cleveland (CC0 de la notice), Smithsonian (CC0 ; droits de tiers non garantis).
**Privé seulement** : Joconde et Palissy (réserve de POP sur le droit d'auteur ; Palissy : détenteurs tiers nommés dans le champ `Copyright` pour une part des notices). Pour ces textes, **seuls les identifiants, empreintes (`sha256_texte`, `empreinte_normalisee`) et recettes de récupération (scripts, URL, dates, SHA-256 des fichiers)** s'archivent publiquement.
**Conséquence** : l'archive publique du jeu ne contiendrait aucun texte français ; la décision de publier ou non les textes anglais est celle de la propriétaire. Les feuilles d'annotation qui reproduisent des définitions DBnary sont traitées comme **CC BY-SA 4.0** (partage à l'identique) : elles ne s'archivent publiquement que sous cette licence ou pas du tout.
**[OUVERT]** la propriétaire doit dire si la Licence Ouverte (v1.0 pour Palissy, v2.0 pour Joconde) lève la réserve de POP pour les notices au détenteur unique « ministère » (alors Palissy-ministère et Joconde deviendraient publics avec attribution : source, producteur, date) ; **[NV]** la page `si.edu/openaccess/faq` n'a pas pu être lue (HTTP 403), les conditions du Smithsonian ne sont connues que par extrait de recherche et par la valeur de chaque enregistrement.

---

## 3. Disjonction et liste d'exclusion

3.1 **Ce qui est exclu** [L] (`exclusion/collecte_20261219/`, produit par `scripts/collecter_bancs.py`) : 160 898 chaînes distinctes de 8 jetons normalisés au moins (empreinte SHA-256 du texte normalisé), tirées de
12 658 fichiers de la branche `origin/donnees/banc-graphes` (extraite par `git archive` dans le brouillon, hors dépôt), 228 de `sources_1412/`, 3 des textes de la campagne c5 et 30 de la contre-annotation `cah_p1_c5` (dossier `cle/` non ouvert) ; seuls les fichiers .json, .jsonl, .json.gz, .tsv, .txt, .md, .log, .out sont lus (comme des chaînes).
Niveau T1 (chemins `bancs_phase1`, `banc_graphes`, `banc_compilation`, `mesure_ressources_lexicales`, `entrees`, `textes`, `joconde`) : 68 077 chaînes ; niveau T2 (reste de la branche, balayage large) : 92 821.
Les dossiers `verbnet` (ressource) sont écartés.

3.2 **Règles d'exclusion appliquées au pool** (2,5 fois la cible par source, 20 000 textes) [L] : (a) identifiant de notice cité dans les données de développement (motifs `joconde:`, `aic:`, `cma:` : **aucun trouvé**) ;
(a') pour Joconde, la **tranche de tirage** de `outils/moisson/joconde.py` reconstituée : `sha256(référence)[:8] < 5 % × 2³²` (le tirage `tirage3` est déclaré à 3 % dans l'étude § 3.2 ; non vérifié sur un manifeste : on prend 5 %) ;
(b) empreinte exacte du texte normalisé ; (c) recouvrement de 5-grammes : texte du pool contenu à plus de 50 % dans une chaîne de développement, ou chaîne de développement (au moins 4 5-grammes) contenue à plus de 80 % dans le texte.
**Résultat** : 500 textes du pool exclus (498 par la tranche Joconde, 2 par recouvrement : une notice AIC dont un extrait figure dans un fichier d'arbitrage de `campagnes/banc_compilation/developpement/`, une notice Joconde dont un extrait figure dans `c3_contre_expertise/sites_pr16.jsonl` : les données de développement contiennent donc des extraits de notices réelles ; zéro par
empreinte exacte, zéro par identifiant) ; 338 textes ont un recouvrement partiel entre 20 % et la limite (non exclus, listés dans le rapport). `reservoir/rapport_recouvrement.json`, `reservoir/exclus_du_pool.tsv`.

3.3 **Règles pour le jeu principal** [P] : (i) exclure les textes du pilote (`pilote_textes_ids.tsv`) ; (ii) **[0.2] appliquer la règle de quasi-doublons du § 3.6 (déjà appliquée au réservoir v2)** ; (iii) ré-appliquer la liste d'exclusion **complétée** (3.5) ;
(iv) un texte ne figure que dans un seul degré du tirage.

3.4 **Ce qui manque à la liste, et qui est dit sans détour.**
- Les anciens fichiers `joconde/tirage3.jsonl` (25 679 notices), `joconde/entree.jsonl` (2 977 notices), `cartels/` (998 notices AIC, 15 123 CMA) et `mesure_ressources_lexicales/corpus/joconde_textes.jsonl` **n'existent plus** sur
  le disque ni sur la branche ; seul le manifeste du corpus Joconde (1 989 documents, graine 20261128) subsiste. Les notices qui y étaient ne peuvent être exclues que par la règle (a') pour Joconde ; **pour Chicago et Cleveland, rien ne permet de savoir
  lesquelles ont servi aux bancs** (le corpus de cartels de 15 123 notices CMA correspond presque au jeu éligible actuel : 15 681).
- **Les bancs de qualification** (dont le banc scellé de « 150 textes réels (notices, cartels, descriptions) », `PLAN_V1.md` § 0) et le jeu indépendant de qualification **n'ont pas été ouverts** : **la disjonction n'est pas vérifiable
  ici.** Le risque est réel : les sources sont les mêmes que celles que le projet emploie pour ses textes réels.

3.5 **Détenteur de la liste (SEL.Q4) [0.2].** La propriétaire autorise un **agent isolé du côté qualification** à calculer les empreintes de ses textes d'entrée autorisés. Le paquet est préparé (`paquet_qualification/`, **non exécuté**) : script de normalisation identique à celui du développement (copie octet pour octet, empreintes comparées à l'arrivée), consigne stricte (lire seulement les textes autorisés ; ne transmettre que la liste d'empreintes normalisées et le compte de quasi-doublons, aucun identifiant, référence, jugement ni contenu), format de sortie à clés fixes, contrôle à l'arrivée essayé sur un jeu synthétique. **Limite** : l'empreinte exacte ne voit ni extrait ni reformulation (le 19/12 : 0 texte exclu par empreinte exacte, 2 par recouvrement) ; la variante par hachages de 5-grammes est décrite mais **exige un accord écrit** **[OUVERT]**. 

3.5 bis **Formulation du 19/12, toujours valable en attendant l'exécution du paquet.** [P, provisoire] L'orchestrateur lance `collecter_bancs.py` sur les textes des bancs de qualification et du jeu indépendant de qualification
(il n'a pas à me les communiquer) puis refait `tirer_reservoir_v2.py` (ou `tirer_reservoir.py` pour le v1) avec `COLLECTE1,COLLECTE2` : le tirage est déterministe, les exclus sont remplacés par les suivants du rang. Tant que cela n'est pas fait, **le réservoir est dit « disjoint des bancs
de développement accessibles » et rien de plus**.

3.6 **Règle de quasi-doublons [0.2]** (fixée le 20/12 **avant** toute application ; `scripts/regle_quasi_doublons.py`) :
- *mesure* : inclusion de 5-grammes de mots, |S(A) ∩ S(B)| / min(|S(A)|, |S(B)|), S(T) = empreintes 64 bits des 5-grammes de jetons du texte normalisé ; **seuil 0,5** ; aucun plafond de fréquence (celui du 19/12, « plus de 50 textes », est abandonné : il sous-estimait) ; le Jaccard est rapporté, non décisif ;
- *représentant* : règle gloutonne dans un ordre fixe (textes du pilote, puis aic, cleveland, joconde, aic_alt, cooperhewitt, nmaahc, nmafa, hac, palissy ; dans chaque source, rang SHA-256 « graine|source|identifiant ») ; un candidat est écarté s'il est quasi-doublon d'un texte déjà retenu ; **les textes retirés sont remplacés par les suivants du rang** (les cibles 2 000, 2 000, 4 000 sont tenues) ;
- *un texte par objet* (un seul de `aic:ID` ou `aic_alt:ID` pour la même œuvre) ;
- *application* : au réservoir entier (v1 et complément) ; contrôle indépendant `scripts/verifier_quasi_doublons_v2.py`.
**Résultats [L]** : mesure du 19/12 reproduite sur le réservoir v1 (1 909 paires, 729 textes) ; sur le v2, **416 textes du v1 sont retirés** (AIC 84, Cleveland 96, Joconde 236) et remplacés ; **478 candidats refusés pour quasi-doublon** pendant le tirage (Joconde 264, Cleveland 101, AIC 88, Palissy 17, AIC alt 8) ; contrôle final : **0 paire à inclusion ≥ 0,5** parmi les 10 003 textes ; 1 396 paires entre 0,3 et 0,5 (sensibilité) ; Jaccard maximal 0,314 ; 0 objet en double.
Exclusions de développement ré-appliquées (160 898 chaînes, collecte du 19/12 inchangée) sur un pool de 87 459 textes : 809 exclus (805 tranche de tirage Joconde, 4 recouvrement de 5-grammes) ; les 500 exclus du 19/12 sont retrouvés. **Les textes retirés pour quasi-doublon et leurs partenaires sont exclus de toute estimation de signal (§ 10.2, SEL.Q7).**
Trois essais de réglage ont précédé le tirage retenu (pool des sources rares, plafond de strate par établissement × région, bornes par détenteur pour Palissy) ; aucun ne dépendait du contenu des textes ; le premier essai et la règle de contenu pour les gabarits sont notés dans le dossier `…_essai1_abandonne`.

---

## 4. Unités et strates

4.1 **Unité** [E § 4.2] : une **occurrence** (texte, début et fin de caractère, lemme, catégorie, langue) **dont K admet au moins deux sens**. Identifiant : `identifiant_du_texte#début-fin` (positions dans le texte, fin exclue).

4.2 **Analyse du texte** [P] : UDPipe 1.4 avec les modèles UD 2.5 (EWT en anglais, GSD en français) du projet, un appel par texte (`scripts/pilote_textes.py`), jetons dont l'UPOS est NOUN, VERB ou ADJ, de lemme alphabétique d'au moins trois lettres (noms propres, auxiliaires,
adverbes exclus). Les erreurs de lemmatisation et d'étiquetage sont attendues ; elles se déclarent par l'étiquette d'occurrence **X** (L7, § 11), non par un filtre silencieux.

4.3 **Candidats** [E § 4.2, consigne] : exactement ceux de `K:sens/4` pour le K de E7 (`/home/user/donnees/campagnes_1912/c5_ablations/etats/E7/k`, K nommé `k_iconclass_0_4_aat202612`, mode `complet`), **sens ouverts et AAT compris**.
Empreinte de K consignée [L] : **`3a6e52b31ebfe78dc59ca90cdeca6b1fe7d11b63d52bc67d2ba2f064d9088596`** (`rapport.txt` ; empreinte de `k.pl` : `cfb82010…c6bc` ; empreinte de code `04697e51…3c7e` ; de configuration `1117968f…e138` ; toutes au `manifeste.pl`).
L'extraction passe par l'outil spécifié dans `SPEC_OUTIL_CANDIDATS_K.md` (non écrit). Un synset qui figure sous deux nœuds (entier et `ouvert(Id)`) est présenté une fois et compte pour un candidat (L2).

4.4 **Éligibilité** [P, provisoire] : 2 à 30 candidats après dédoublonnage par identifiant de ressource. **Les occurrences à plus de 30 candidats ne sont pas tirées mais comptées et rapportées par strate** (L1). Une émulation grossière (lecture textuelle de `k.pl`, qui **n'est pas** `K:sens/4`) sur les textes du pilote
laisse penser que **jusqu'à 22 % des occurrences françaises** dépasseraient 30 candidats [indicatif, fixture de test non conservée dans le jeu] : si l'outil le confirme, le plafond écarte une part importante de la plus forte ambiguïté ; c'est la première chose à trancher après le pilote.

4.5 **Strates** [E § 4.2, QUALIFICATION_HUMAINE § 1] :
- **langue** : moitié-moitié (1 000 occurrences par langue pour la cible, 400 pour la version minimale) ;
- **source** : en : AIC et CMA à parts égales ; fr : Joconde ;
- **genre** : voir § 2.3 (confondu avec la langue) ;
- **catégorie grammaticale** : noms 70 %, verbes 20 %, adjectifs 10 % (cible de l'étude) ;
- **classe d'ambiguïté** (nombre de candidats distincts) : 2-3, 4-9, 10-30 ; **[provisoire]** un tiers par classe (l'étude ne donne pas de répartition ; l'ambiguïté naturelle est concentrée dans les classes hautes) ;
- **type d'objet du texte** (champ `categorie` du réservoir regroupé par une table fixée avant le tirage : estampe, dessin, peinture, sculpture, objets, autres) : table **à produire** avant le gel ; sert à l'allocation des textes, non à un objectif d'effectif par occurrence.

4.6 **Tirage à deux degrés** [P] : (1) textes, par rang SHA-256(« 20261219|jeu|identifiant ») dans chaque cellule langue × source × type d'objet, jusqu'à environ 170 textes par langue (70 pour la version minimale), à 6 occurrences par texte
en moyenne et 8 au plus ; (2) occurrences dans le texte, par rang SHA-256(« 20261219|jeu_occ|occurrence »), dans les cellules catégorie × classe. Les probabilités d'inclusion sont consignées (poids = inverse) ; les estimations sont rapportées
**avec et sans poids**. Un texte à trop peu d'occurrences éligibles est remplacé par le suivant du rang (consigné). Le rapport rend les cellules non remplies, sans les combler en silence.

---

## 5. Annotation

5.1 **Présentation** [E § 4.3] : le texte entier, le mot marqué (`⟦mot⟧`), puis les sens candidats **dans un ordre aléatoire fixé** (SHA-256(« 20261219|ordre|occurrence|nœud »)), **sans rang, sans provenance, sans score, sans notation, sans libellé Iconclass, sans statut de K**.
Chaque sens est décrit par : sa glose WordNet et ses lemmes anglais (WordNet 3.0, licence de Princeton, notice à reproduire) ; ses lemmes français (WOLF, CeCILL-C) ; en français, les définitions du Wiktionnaire (DBnary, CC BY-SA 4.0) ; pour un concept AAT, ses
libellés fr et en (AAT, ODC-By 1.0). Les annotateurs ne voient ni le moteur, ni ses sorties, ni le travail de l'autre annotateur (`ORGANISATION_AGENTS.md` § 4). **Le titre de la notice n'est pas montré** (L4) : le jeu annote le texte que la politique analyse (un titre n'est pas une preuve, D15).

5.2 **Limite de l'affichage** [L] : K ne relie pas une acception DBnary à un synset, seulement une **entrée** (le vote de `vote/6` porte sur l'entrée). Pour un candidat WordNet en français, les définitions affichées sont celles de **toutes les acceptions des entrées qui ont voté** pour ce synset :
non alignées sur le candidat. Seuls les sens ouverts issus de DBnary (`ouvert_dbnary`) ont la définition exacte de leur acception. Les candidats ouverts hors WordNet, AAT et DBnary n'ont aucune glose (dit sur la feuille). Cela influence le jugement ; **sensibilité** : on rapporte les résultats par type de candidat, et
(R-gloses, § 4.3 de l'étude) on cache les gloses à un sous-échantillon d'occurrences pour mesurer leur effet.

5.3 **Étiquettes par sens candidat** [E § 4.3 ; définitions provisoires [P]] :
- **A** acceptable : le texte admet ce sens du mot sans réserve ;
- **P** possible : le texte ne tranche pas entre ce sens et un autre, ou ce sens est compatible sans être celui que le texte appelle ;
- **N** non acceptable : le sens est exclu par le texte ou n'a aucun rapport avec lui ;
- **I** indécidable : le texte ou la glose est trop obscur pour juger.

**Plusieurs A (et plusieurs P) sont permis par occurrence** : c'est la mise en œuvre de SEL.Q5 (b) et de la position de D30 (§ 1.5 de l'étude). Deux synsets voisins (hyperonyme et hyponyme, WordNet et AAT) peuvent être tous deux A.
Par occurrence : **M** « aucun sens de K ne convient » (sens manquant) ; **X** [P, L7] « lemme ou catégorie mal analysés » (le mot n'est pas ce que l'analyseur a dit) : l'occurrence sort des dénominateurs et est comptée.

5.4 **Diagnostics [0.2]** (décision du 20/12 : **quatre cas distincts**, là où la version 0.1 en avait trois) : **D1 sens absent** (le sens que le texte appelle n'est pas dans K) ; **D2 sens mal aligné** (K contient un sens voisin, mais lié au mauvais synset ou à une définition qui ne correspond pas : E1 de 0.1 = D1 + D2) ; **D3 sens valide hors contexte** (sens réel du mot, que ce texte n'appelle pas : E2) ; **D4 sens valide peu pertinent pour l'iconographie** (sens réel, hors du champ iconographique : E3). **[OUVERT]** la frontière D1/D2 (quand un sens voisin « suffit-il » ?) et la liste des cas limites sont à écrire dans le guide ; la correspondance avec E1/E2/E3 permet de rapporter les deux nomenclatures. Attribution : **[Provisoire]** attribué **par l'arbitre seul, dans une seconde phase, après clôture de la première**, sur les sens N qui sont en tête d'au moins une
des lignes de base B1 à B4 (liste produite après la phase 1 : les annotateurs ne voient jamais de sortie de politique) ; la classification est refaite pour toute politique ajoutée, sans toucher aux étiquettes A/P/N/I.

5.5 **Annotateurs** (SEL.Q1, **décidée le 20/12 [0.2]** : deux agents indépendants plus adjudication ; **cible de 25 % annoté par des humains, répartie entre les langues**) : deux agents `semantic-annotator` dans des dossiers de brouillon **distincts**, qui jugent le jeu entier ; un troisième agent arbitre les désaccords **A contre N** et les désaccords sur M et X, en jugeant **d'abord seul, à l'aveugle**, puis en voyant
les deux avis, **les deux lectures étant conservées** (F-22 (b)). Le jeu sera annoté par des agents n'ayant ni le code du moteur ni sa sortie. **Un agent ne doit pas annoter un jeu qu'il a contribué à construire** (cet auteur n'annote pas).
**Sous-échantillon humain** (F-21 (b), F-18.D6 (b)) : [R] **10 à 15 % au moins**, stratifié, incluant des éléments sur lesquels les agents sont d'accord ; l'étude propose 25 % (environ 2 750 jugements pour 1 000 occurrences par langue).
**[0.2] Cible 25 % (décision du 20/12), répartie entre les langues : 25 % des occurrences de chaque langue**, non 25 % du total pris dans une seule langue ; le plancher de 15 % reste une hypothèse de travail **[OUVERT : non décidé]**. Tirés **par texte** (unité de grappe, comme CAH.Q14), stratifiés par langue × genre × catégorie × classe d'ambiguïté (le genre est une strate depuis le réservoir v2). **[OUVERT]** disponibilité d'annotateurs humains pour chaque langue ; qui adjuge les désaccords complexes (l'arbitre agent, puis l'orchestrateur ?). Les humains annotent les mêmes feuilles, indépendamment, à l'aveugle des agents. La contre-annotation n'est pas faite ; **on ne la présente pas comme réalisée**.

5.6 **Guide** : à écrire (non fait ici). Il contient les définitions du § 5.3, les règles de présentation (§ 5.1), des exemples tirés **du développement** (jamais du jeu), et il est essayé sur le pilote (§ 12) et sur un sous-ensemble à part, jamais sur le jeu. Arrêt [E X7.0] : si α < 0,67 après deux révisions du guide, on demande un autre dispositif d'annotation.

5.7 **Étiquette finale d'un sens** : l'accord des deux annotateurs ; sinon la lecture de l'arbitre. **Ensembles de référence** : `Adm(o)` = sens finalement A ; `Adm⁺(o)` = sens finalement A ou P. I est « non évalué » : il compte comme non-A dans A@1 strict, comme non-(A ou P) dans A@1 indulgent, et la part des têtes de classement qui sont I est rapportée.

---

## 6. Accord

[E § 4.3, QUALIFICATION_HUMAINE § 3] **α de Krippendorff ordinal** (A > P > N ; I traité comme donnée manquante, sa part rapportée) par langue, par catégorie grammaticale et par classe d'ambiguïté ; pour les ensembles de sens acceptables, **α avec la distance MASI** sur
`Adm` et sur `Adm⁺` (Passonneau 2006 [NV : non relu ; l'implémentation de α avec MASI est à écrire et à tester sur des cas calculés à la main]). **Seuil de recevabilité α ≥ 0,67** ; en dessous, la catégorie n'est pas qualifiable et le guide se revoit sur une autre partie. Accord brut et accord par paires rapportés aussi.
Intervalles : bootstrap par texte (10 000 rééchantillonnages, graine 20261219). Plafond à garder en tête : 0,65 à 0,80 d'accord observé pour des sens fins de WordNet [E, Jurgens 2013 table 2]. **Agents contre humains** : accord rapporté sur le sous-échantillon humain, avant arbitrage.

---

## 7. Métriques

Soit *y(s)* l'étiquette finale du sens *s* de l'occurrence *o*, et *r(o)* le classement d'une politique, **ordre faible** (ex æquo permis). Les ex æquo comptent pour leur **espérance sur tous les ordres compatibles** : un classement entièrement à égalité équivaut au hasard (B0), non à un premier sens.

| métrique | définition (espérance sur les ex æquo) | dénominateur |
|---|---|---|
| **A@1 strict** | part du premier groupe *G₁* dont les sens sont A | occurrences à `Adm(o)` non vide, hors X |
| **A@1 indulgent** | même chose avec A ou P | occurrences à `Adm⁺(o)` non vide, hors X |
| **N@1** | part de *G₁* dont les sens sont N | toutes les occurrences hors X |
| **Rappel de A@k**, k = 1, 2, 3 | nombre espéré de sens A parmi les k premiers rangs, divisé par `|Adm(o)|` | occurrences à `Adm(o)` non vide, hors X |
| **NDCG@3** | gains A = 2, P = 1, N = 0, I = 0 ; DCG@3 = Σᵢ gᵢ / log₂(i+1) avec gain espéré aux rangs d'un groupe ex æquo ; divisé par le DCG@3 idéal | occurrences à `Adm⁺(o)` non vide, hors X |
| **Abstention** | part des occurrences dont le classement est un seul groupe (« abstention » déclarée, I6) ; **exactitude sélective** : A@1 strict sur les occurrences non abstenues | toutes ; occurrences non abstenues |
| **Couverture de K** | part des occurrences à `Adm(o)` vide (M ou aucun A) : plafond de toute politique, relève de E1 | toutes hors X |
| **Calibration** | seulement si la politique rend un score ; condition du mot « plausibilité » (§ 4.8 de l'étude, SEL.Q8) | sans objet pour le critère principal |

**[0.2] Mesures fines et supersens (SEL.Q5, décidée le 20/12)** : plusieurs sens admissibles par occurrence (déjà prévu : `Adm`, `Adm⁺`). Mesures **fines** : celles du tableau ci-dessus, au niveau du synset de K. **Mesures par supersens** (fichiers lexicaux de WordNet : `noun.artifact`, `noun.person`, `verb.motion`…) en complément : une occurrence est réussie si le supersens du premier groupe est celui d'un sens A. **[OUVERT]** les candidats AAT et les sens ouverts hors WordNet n'ont pas de supersens : leur traitement (« sans supersens », compté à part, ou table de correspondance à écrire avant le gel) est à décider ; les deux familles de mesures sont rapportées côte à côte, sans fusion.

**[0.2] Classement, abstention, restriction (SEL.Q3, décidée le 20/12)** : toute politique rend un **classement faible explicite** et une **abstention explicite** (un seul groupe : « je ne sais pas ») ; l'abstention est rapportée, jamais reclassée. La **restriction sous budget** (examiner seulement les *k* premiers rangs, ou les classes dans l'ordre jusqu'à épuisement du budget) se **simule** par le rappel de A@k et se rapporte avec : la part des classes **non examinées**, marquées **incomplètes**, et le sens perdu (A hors des *k* premiers). **Aucune exclusion par le seul rang** : un sens placé après le rang *k* n'est pas déclaré inadmissible ; il est « non examiné ». Aucune mesure ne présente un classement comme une restriction logique.

**Critère principal [P]** : ΔA@1 **indulgent et strict** contre B2, par langue. Le dénominateur principal est celui des occurrences à ensemble admissible non vide (ci-dessus) ; **la variante « toutes les occurrences, M comptées comme échec »** est rapportée en parallèle (L6).
Estimations **par occurrence** (micro) avec bootstrap par texte, et **par strate** (macro) ; avec et sans poids de tirage. Les effets sur les preuves et sur la précision du codage (X7.10) sont hors de ce jeu.

---

## 8. Taille et puissance

- **Version minimale : 400 occurrences par langue ; cible : 1 000 par langue** [E § 4.2 et § 4.5]. Jugements : environ 5,5 candidats par occurrence en moyenne **[hypothèse de l'étude, à réestimer sur le pilote]** (jusqu'à 30 ici), soit environ 2 200 jugements par annotateur et par langue
  à 400, 5 500 à 1 000.
- **Écart minimal détectable** (test apparié de McNemar, approximation de Connor, bilatéral, α 0,05, puissance 0,8, *d* = 0,3 d'occurrences discordantes) [E § 4.5, calculé par `puissance.py` de l'étude, **non recalculé ici**] : 400 occurrences : 0,076 (effet de plan 1,0), 0,090 (1,4), 0,108 (2,0) ;
  1 000 par langue : 0,048, 0,057, 0,068 ; 2 000 occurrences fusionnées : 0,034, 0,041, 0,048. Les hypothèses *d* = 0,3 et ρ = 0,10 à 0,25 (effet de plan 1 + (m − 1)ρ) **sont des hypothèses de conception**, à réestimer sur le pilote.
- Le pilote (40 occurrences par langue) ne mesure rien d'utilisable sur l'exactitude (écart détectable de 0,19 à 0,27 à 60 occurrences) : il sert à essayer le guide, à estimer le temps par occurrence et par jugement, la part des occurrences à plus de 30 candidats, celle de X, et à donner une première idée de *d* et de ρ.

---

## 9. Pilote [L, préparation mécanique seulement]

40 occurrences par langue, **hors du jeu** [consigne] : textes du pilote = les 30 premiers (par langue) du réservoir au rang SHA-256(« 20261219|pilote|identifiant ») (`pilote/etape1_textes/`, 60 textes, 1 939 occurrences candidates, 1 387 triplets distincts) ;
tirage des occurrences = `scripts/pilote_tirer.py` après l'outil de `SPEC_OUTIL_CANDIDATS_K.md` : éligibles à 2-30 candidats, **quotas** n 28, v 8, a 4 et 2-3 : 14, 4-9 : 13, 10-30 : 13 (par langue), 4 occurrences au plus par texte, rang SHA-256(« 20261219|pilote_occ|occurrence »), ordre des sens aléatoire fixé.
Feuilles au format du § 5.1 : une ligne par sens, une ligne **M** par occurrence, colonne `etiquette_A_P_N_I` vide ; la clé (nœuds, identifiants, fondements) est dans `cle/`, **jamais remise à un annotateur**. Si un quota n'est pas atteint, le rapport le dit ; on ne le relâche pas (on augmente le nombre de textes du pilote : le préfixe est stable).

**État** : les étapes 1 (textes, occurrences) et 3 (script de tirage et de feuilles, essayé sur une **fixture de test non utilisable pour le pilote**) sont prêtes ; **l'étape 2, l'extraction des candidats, est spécifiée et non écrite** : le pilote n'est donc pas tiré (§ 12).

---

## 10. Lignes de base et analyse préinscrite

### 10.1 Lignes de base [E § 4.6]

| code | définition |
|---|---|
| B0 | aléatoire : espérance sur tous les ordres |
| B1 | premier sens : rang de fréquence de WordNet (`tag_cnt` de `cntlist`) ; en français, rang du synset parmi ceux que K donne au mot, par fréquence décroissante (définition de l'étude du 07/12) ; les sens non WordNet sont en queue d'ex æquo [P] |
| B2 | rang de traduction cumulé (DBnary + WordNet), politique `rang_traduction_cumule` (F-20 : expérimentale) |
| B3 | classement historique : politique `historique`, défaut du moteur (F-20). SEL.Q9 « réglée de fait » [R] ; la définition de l'étude (ordre d'émission de c5) est à confirmer **[provisoire : B3 = ordre de la politique `historique`]** |
| B4 | meilleure combinaison sans contexte : B2 plus provenance (WOLF et DBnary, WOLF seul) et désalignement |
| B5 | **[0.2] comparaison neuronale hors ligne (SEL.Q2, décidée le 20/12)** : autorisée **en évaluation seulement**, sous réserve de licences vérifiées ; **jamais référence d'étiquetage, jamais dépendance du moteur** ; rien n'est distribué. **[OUVERT]** choix des modèles (ConSeC, EWISER, AMuSE-WSD [C7 dans l'étude]) et lecture de leurs licences et de celles de leurs données [NV] ; calcul sur un sous-ensemble ou le jeu entier |
| plafond | l'accord des annotateurs : une politique ne peut pas être « meilleure » que lui sans que la référence soit mise en cause |

### 10.2 Analyse [E § 4.7, reprise]

- **Au plus 8 comparaisons principales** (une par famille de méthode, plus la combinaison), déclarées avant l'annotation ; **correction de Holm**.
- **Critère de succès [proposé, à ratifier]** : borne inférieure de l'IC à 95 % de ΔA@1 (politique contre B2) strictement positive **et** Δ ≥ 0,05. **Critère d'abandon** : borne supérieure < 0,03. **X7.1** : si E2 + E3 < 30 % des N@1 de B2, la priorité est la qualité de K, non le contexte.
- **Le jeu est employé une seule fois par configuration figée** ; chaque consultation est consignée ; les poids d'une combinaison se règlent sur le développement, jamais sur le jeu. Un jeu consulté trop souvent n'est plus indépendant : on en tire un nouveau.
- **Intervalles** : bootstrap apparié par texte (10 000 rééchantillonnages, graine 20261219) ; McNemar en contrôle de sensibilité.
- **Rapports** par langue, source, catégorie, classe d'ambiguïté, type de candidat (WordNet, AAT, ouvert), type d'erreur (E1, E2, E3) ; **les mesures défavorables sont gardées**. Les résultats de la famille Lesk sont rapportés séparément (R-gloses, § 5.2).
- **[0.2] Vocabulaire (SEL.Q8, décidée le 20/12)** : le mot « plausibilité » (et « plausible ») est **réservé aux méthodes évaluées indépendamment**, c'est-à-dire évaluées sur ce jeu, annoté sans leur sortie, sur des partitions disjointes, **après** le gel du protocole et de la méthode (conditions du § 4.8 de l'étude, non relues ici **[NV]**). Avant cela, on dit « rang », « classement », « score », « préférence ». **[OUVERT]** la liste exacte des conditions qui valent « évaluée indépendamment » est à fixer avec la propriétaire.
- **Interdits** : modifier l'étiquetage, la référence, les ensembles admissibles ou les critères d'après la sortie d'une politique ou du moteur ; changer le dénominateur après coup ; désactiver une mesure ; replier en silence.
- **Règles anti-circularité** [E § 3.5, R1 à R6] : l'annotation se fait sans codes ni libellés Iconclass ; les signaux sont estimés sur des partitions disjointes des textes du jeu (par identifiant et par empreinte) ; *leave-notation-out* pour S1 à S3 dès que la mesure touche le codage ; aucun signal ne lit à l'exécution les codes de références du texte ;
  un signal ordonne seulement ; chaque signal est évalué par ablation. **Les textes du réservoir et leurs quasi-doublons sont exclus de toute estimation de signal (S4, S5)** (SEL.Q7). **[0.2]** SEL.Q7 est décidée : les signaux de corpus patrimoniaux externes sont autorisés, **strictement partitionnés** par identifiant, par empreinte et par la règle du § 3.6 ; les listes de textes retirés et de leurs partenaires sont la liste de partition.
- Tests métamorphiques I1 à I7 de l'interface de préférence [E § 5.1] : hors de ce protocole (harnais de X7.0 à écrire).

---

## 11. Choix : décisions du 20/12 et ce qui reste ouvert [0.2]

« **Décidée** » = décision de la propriétaire du 20/12 (citée par l'orchestrateur). « Hypothèse » = ce que le protocole suppose pour avancer, **[provisoire]**. **[OUVERT]** = ce que la décision ne tranche pas.

| id | question | options | hypothèse de travail [provisoire] |
|---|---|---|---|
| **SEL.Q1** | qui annote | (a) deux agents isolés plus un arbitre, un quart relu par un humain ; (b) deux humains pour tout le jeu ; (c) mixte | **Décidée** : deux agents indépendants plus adjudication ; **25 % annoté par des humains, réparti entre les langues**. **[OUVERT]** plancher de 15 % (hypothèse) ; qui adjuge les désaccords complexes ; annotateurs humains disponibles par langue |
| **SEL.Q2** | borne neuronale d'évaluation | (a) non ; (b) oui, évaluation seule, modèle non commercial ; (c) sous-ensemble | **Décidée** : comparaisons neuronales hors ligne **autorisées en évaluation seulement**, sous réserve de licences ; jamais référence ni dépendance. **[OUVERT]** modèles et licences [NV] ; B5 du § 10.1 |
| **SEL.Q3** | restriction des sens admissibles | (a) jamais ; (b) comme ordre d'examen sous budget ; (c) restriction nommée en hypothèse déclarée | **Décidée** : classement et abstention explicites ; restriction sous budget avec classes non examinées et incomplétude ; **aucune exclusion par le seul rang** (§ 7). **[OUVERT]** valeur du budget et définition d'une classe « examinée » pour la mesure du coût |
| **SEL.Q4** | textes du jeu ; détenteur de la liste d'exclusion | sources et détenteur | **Décidée** : compléter par des descriptions visuelles comparables fr et en (fait : § 2.4 à 2.6) ; un agent isolé côté qualification calcule les empreintes de ses textes autorisés (paquet préparé, § 3.5). **[OUVERT]** les confusions du § 2.5 ; la variante par hachages de 5-grammes ; l'exécution du paquet |
| **SEL.Q5** | granularité de la métrique | (a) synset de K ; (b) synset avec sens acceptables multiples ; (c) supersens en complément | **Décidée** : plusieurs sens admissibles, **mesures fines plus supersens** (§ 7). **[OUVERT]** supersens des candidats non WordNet |
| **SEL.Q6** | licences des tables dérivées ; archivage (Q-B4) | accepter le partage à l'identique ou limiter | **Décidée** (SEL.Q6 / Q-B4) : n'archiver publiquement que les textes dont la réutilisation est permise, avec provenance, attribution et licence explicites ; incertitude : conservation privée, archivage public des seuls identifiants, empreintes et recettes ; jamais CC0 par défaut ; **DBnary traitée comme CC BY-SA**. **[OUVERT]** Licence Ouverte contre réserve de POP (§ 2.6) ; WordNet Domains (CC BY 3.0) à ajouter à l'audit |
| **SEL.Q7** | usage des corpus (RKD, Wikidata, Joconde) pour des signaux S4, S5 | (a) oui, avec partition ; (b) non | **Décidée** : (a), signaux de corpus patrimoniaux externes autorisés, **strictement partitionnés** (§ 3.6, § 10.2). **[OUVERT]** la liste des corpus et la partition de chacun |
| **SEL.Q8** | vocabulaire RG1 à RG4 | renommer ou garder | **Décidée** : « plausibilité » réservée aux méthodes évaluées indépendamment (§ 10.2). **[OUVERT]** les conditions exactes ; rien n'est renommé dans les documents existants |
| **SEL.Q9** | « classement historique » | ordre d'émission du moteur c5, ou politique `historique` | B3 = politique `historique` (F-20) ; **à confirmer** |
| **SEL.Q10** | ordre et budget de X7.0 et X7.1 | lancer avant la fin du classement par rang de traduction, ou après | l'annotation ne dépend pas de B2 : pilote, puis décisions Q1 et Q4, puis jeu principal ; **les mesures de B2 attendent sa version finale** |

**Points locaux** (non numérotés dans l'étude ; à décider, **hypothèse de travail** donnée) :

| id | point | hypothèse de travail [provisoire] |
|---|---|---|
| L1 | plafond de candidats (§ 4.4) ; options : 30 avec rapport de l'exclusion ; 60 en deux pages ; aucun plafond avec pré-tri | 30, rapport par strate ; à rouvrir après le pilote |
| L2 | un synset sous deux nœuds de K | une fiche par identifiant de ressource, nœuds joints dans la clé ; la classe d'ambiguïté compte les fiches |
| L3 | genres manquants (§ 2.3) | **[0.2] traité en partie par le réservoir v2 (§ 2.5)** : genre rapporté avec ses confusions restantes (établissement en français, longueur en anglais) ; le genre « texte savant » manque toujours **[OUVERT]** |
| L4 | titre de la notice | non montré |
| L5 | diagnostics | **[0.2] D1 à D4 (§ 5.4)**, arbitre seul, phase 2 ; E1/E2/E3 gardés comme regroupement |
| L6 | dénominateurs et traitement de I, M (§ 7) | comme au § 7 ; variante « toutes » rapportée |
| L7 | étiquette X (analyse erronée) | adoptée (§ 5.3) ; l'énoncé de la tâche ne nomme que A, P, N, I et M |
| L8 | poids du tirage à deux degrés | rapporter avec et sans poids |
| L9 | contenu iconographique des textes (descriptions techniques de Joconde ; descriptions de forme de Palissy) | aucun filtre ; rapporter par type d'objet et par genre |
| L10 | mentions de licence sur les feuilles et le jeu | source, producteur, date, licence par texte (`reservoir_v2_ids.tsv`, colonnes `licence_champ_texte`, `statut_archivage`) ; mention de Princeton pour les gloses ; feuilles à définitions DBnary en CC BY-SA |
| L11 | alignement des définitions DBnary (§ 5.2) | affichage non aligné déclaré ; sensibilité par masquage des gloses |

---

## 12. Ce qui est fait, ce qui ne l'est pas, ce qui bloque

| élément | état |
|---|---|
| Réservoir v1 (8 000 textes), manifestes, licences | **fait** [L] ; réserve Joconde (§ 2.2) |
| **[0.2] Réservoir v2 (10 003 textes), descriptions visuelles, quasi-doublons, licences par texte** | **fait** [L] (§ 2.4 à 2.6, § 3.6) ; confusions restantes (§ 2.5) |
| **[0.2] Paquet pour l'agent isolé côté qualification** | **préparé, non exécuté** (`paquet_qualification/`) |
| Liste d'exclusion des développements accessibles ; rapport de recouvrement | **fait** [L] ; **incomplète** : bancs de qualification et jeu indépendant non ouverts (SEL.Q4) |
| Protocole | **ce document (0.2)**, à figer ; 0.1 gardée |
| Tables de strates (type d'objet), guide d'annotation, α avec MASI, harnais d'évaluation, tests I1 à I7 | **à faire** |
| Pilote : textes, occurrences, mots à interroger | **fait** [L] |
| Pilote : candidats de K | **bloqué** : outil Prolog à écrire (`SPEC_OUTIL_CANDIDATS_K.md`) |
| Pilote : tirage et feuilles | script **prêt**, essayé sur fixture seulement ; **non exécuté** sur les vrais candidats |
| Jeu principal | **non tiré** (après gel du protocole, décisions Q1 et Q4, pilote) |
| Annotation (agents, humains) | **non faite** |
| **[0.2] Guide : définitions de D1 à D4, supersens des candidats non WordNet, budget de restriction, conditions de « plausibilité », variante par hachages** | **[OUVERT]** |

## 13. Sources

Étude : `docs/ETUDE_SELECTION_CONTEXTUELLE.md` §§ 1.5, 3.5, 4.1 à 4.8, 5.1, 6, 7. Registre : `docs/REGISTRE_DECISIONS.md` (SEL.Q1 à Q10, F-18, F-20, F-21, F-22). `docs/QUALIFICATION_HUMAINE.md` §§ 1 à 3 ; `docs/ORGANISATION_AGENTS.md` § 4.
Données : Art Institute of Chicago, API https://api.artic.edu/docs/ (licence lue dans `info.license_text`) ; Cleveland Museum of Art, Open Access https://openaccess-api.clevelandart.org/ ; Joconde, jeu data.gouv.fr 5b448216a3a729752eb11d6f (« Collections des musées de France : base Joconde »),
fichier https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/joconde.csv ; page https://pop.culture.gouv.fr/donnees-ouvertes (réserve de droit d'auteur).
**[0.2] Sources consultées le 20/12/2026** : AIC, dump https://artic-api-data.s3.amazonaws.com/artic-api-data.tar.bz2 (info.json lu ; README https://github.com/art-institute-of-chicago/api-data) et conditions https://www.artic.edu/terms ; Smithsonian Open Access https://smithsonian-open-access.s3-us-west-2.amazonaws.com/metadata/edan/ (README https://github.com/Smithsonian/OpenAccess ; conditions https://www.si.edu/termsofuse par extrait de recherche, https://www.si.edu/openaccess/faq non lue : HTTP 403) ;
Palissy : https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/palissy.csv, jeu data.gouv.fr 615bcdd729be9185b3b0681a (API data.gouv.fr lue par l'outil de lecture de pages) ; NGA https://github.com/NationalGalleryOfArt/opendata ; Met https://collectionapi.metmuseum.org/ ; Rijksmuseum https://data.rijksmuseum.nl/ ; Paris Musées https://apicollections.parismusees.paris.fr/ (accès refusé sans jeton) ; V&A https://api.vam.ac.uk/ (licence non lue).
Références de la littérature : toutes **reprises de l'étude** avec ses étiquettes ; aucune n'a été revérifiée ici (Jurgens 2013, N13-1062 ; Erk, McCarthy, Gaylord 2013, J13-3003 ; Passonneau et al. 2006 pour MASI **[NV]**).
