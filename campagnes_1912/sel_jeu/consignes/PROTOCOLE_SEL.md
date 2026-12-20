# Protocole préinscrit du jeu indépendant de sélection contextuelle des sens (SEL) : version 0.1, projet à figer

> **Statut : projet.** Rédigé le 19/12/2026 par le rôle `researcher` pour X7.0 de `docs/ETUDE_SELECTION_CONTEXTUELLE.md` (§§ 3.5, 4.1 à 4.7, 6 et 7). **Il n'est pas figé.**
> Il le sera, avant toute annotation, par l'orchestrateur : commit du fichier, SHA-256 noté au journal, puis version numérotée ; toute modification postérieure est une
> nouvelle version, justifiée, et les mesures faites sous l'ancienne restent rapportées. **Aucune annotation n'a été faite** ; le jeu principal n'est pas tiré ; le pilote est
> préparé en partie seulement (§ 12).
>
> **Ce jeu n'est pas le « jeu indépendant » de qualification du moteur** (bancs scellés, `QUALIFICATION_HUMAINE.md`). Il sert à mesurer des **politiques de classement** des sens
> admissibles de K (étude, § 5.1) ; il ne qualifie ni le moteur ni le codage, et il n'autorise pas à employer le mot « plausibilité » (§ 4.8 de l'étude ; SEL.Q8).
>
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

### 2.3 Limites du réservoir [L]

- **Genres.** `QUALIFICATION_HUMAINE.md` § 1 et l'étude (§ 4.2) demandent au moins 15 % pour chacun des genres (notice, cartel, description visuelle, texte savant). Les trois sources imposées ne donnent que « notice »
  (fr) et « cartel » (en) : le genre est **confondu avec la langue** et deux genres manquent (L3, § 11).
- **Contenu.** La médiane est de 33 mots pour Joconde, 100 pour AIC, 80 pour CMA. Beaucoup de descriptions Joconde sont techniques (« Mine de plomb. Annotations de couleurs… »). Aucun filtre sur le contenu iconographique
  n'est appliqué (L9).
- **Quasi-doublons internes.** À 50 % d'inclusion de 5-grammes, 1 909 paires touchent 729 textes du réservoir (AIC 422, CMA 129, Joconde 1 358 paires ; `reservoir/rapport_quasi_doublons.json`). Le jeu principal retirera
  un texte par paire (§ 3.3).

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

3.3 **Règles pour le jeu principal** [P] : (i) exclure les textes du pilote (`pilote_textes_ids.tsv`) ; (ii) retirer un texte par paire de quasi-doublons (inclusion ≥ 50 %) ; (iii) ré-appliquer la liste d'exclusion **complétée** (3.5) ;
(iv) un texte ne figure que dans un seul degré du tirage.

3.4 **Ce qui manque à la liste, et qui est dit sans détour.**
- Les anciens fichiers `joconde/tirage3.jsonl` (25 679 notices), `joconde/entree.jsonl` (2 977 notices), `cartels/` (998 notices AIC, 15 123 CMA) et `mesure_ressources_lexicales/corpus/joconde_textes.jsonl` **n'existent plus** sur
  le disque ni sur la branche ; seul le manifeste du corpus Joconde (1 989 documents, graine 20261128) subsiste. Les notices qui y étaient ne peuvent être exclues que par la règle (a') pour Joconde ; **pour Chicago et Cleveland, rien ne permet de savoir
  lesquelles ont servi aux bancs** (le corpus de cartels de 15 123 notices CMA correspond presque au jeu éligible actuel : 15 681).
- **Les bancs de qualification** (dont le banc scellé de « 150 textes réels (notices, cartels, descriptions) », `PLAN_V1.md` § 0) et le jeu indépendant de qualification **n'ont pas été ouverts** : **la disjonction n'est pas vérifiable
  ici.** Le risque est réel : les sources sont les mêmes que celles que le projet emploie pour ses textes réels.

3.5 **À confirmer par la propriétaire (SEL.Q4).** Qui détient la liste d'exclusion complète. [P, provisoire] L'orchestrateur lance `collecter_bancs.py` sur les textes des bancs de qualification et du jeu indépendant de qualification
(il n'a pas à me les communiquer) puis refait `tirer_reservoir.py` avec `COLLECTE1,COLLECTE2` : le tirage est déterministe, les exclus sont remplacés par les suivants du rang. Tant que cela n'est pas fait, **le réservoir est dit « disjoint des bancs
de développement accessibles » et rien de plus**.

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

5.4 **Type d'erreur** [E § 4.3 ; L5] : E1 (défaut d'inventaire ou d'alignement), E2 (sens réel du mot, hors contexte), E3 (sens réel, hors du champ iconographique). **[Provisoire]** attribué **par l'arbitre seul, dans une seconde phase, après clôture de la première**, sur les sens N qui sont en tête d'au moins une
des lignes de base B1 à B4 (liste produite après la phase 1 : les annotateurs ne voient jamais de sortie de politique) ; la classification est refaite pour toute politique ajoutée, sans toucher aux étiquettes A/P/N/I.

5.5 **Annotateurs** (SEL.Q1, ouverte) [P, provisoire] : deux agents `semantic-annotator` dans des dossiers de brouillon **distincts**, qui jugent le jeu entier ; un troisième agent arbitre les désaccords **A contre N** et les désaccords sur M et X, en jugeant **d'abord seul, à l'aveugle**, puis en voyant
les deux avis, **les deux lectures étant conservées** (F-22 (b)). Le jeu sera annoté par des agents n'ayant ni le code du moteur ni sa sortie. **Un agent ne doit pas annoter un jeu qu'il a contribué à construire** (cet auteur n'annote pas).
**Sous-échantillon humain** (F-21 (b), F-18.D6 (b)) : [R] **10 à 15 % au moins**, stratifié, incluant des éléments sur lesquels les agents sont d'accord ; l'étude propose 25 % (environ 2 750 jugements pour 1 000 occurrences par langue).
[Provisoire] **cible 25 %, plancher 15 %**, tirés **par texte** (unité de grappe, comme CAH.Q14), stratifiés par langue × catégorie × classe d'ambiguïté. Les humains annotent les mêmes feuilles, indépendamment, à l'aveugle des agents. La contre-annotation n'est pas faite ; **on ne la présente pas comme réalisée**.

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
| B5 | borne neuronale (évaluation seule) : **seulement si SEL.Q2 le permet** ; **[provisoire : non]** |
| plafond | l'accord des annotateurs : une politique ne peut pas être « meilleure » que lui sans que la référence soit mise en cause |

### 10.2 Analyse [E § 4.7, reprise]

- **Au plus 8 comparaisons principales** (une par famille de méthode, plus la combinaison), déclarées avant l'annotation ; **correction de Holm**.
- **Critère de succès [proposé, à ratifier]** : borne inférieure de l'IC à 95 % de ΔA@1 (politique contre B2) strictement positive **et** Δ ≥ 0,05. **Critère d'abandon** : borne supérieure < 0,03. **X7.1** : si E2 + E3 < 30 % des N@1 de B2, la priorité est la qualité de K, non le contexte.
- **Le jeu est employé une seule fois par configuration figée** ; chaque consultation est consignée ; les poids d'une combinaison se règlent sur le développement, jamais sur le jeu. Un jeu consulté trop souvent n'est plus indépendant : on en tire un nouveau.
- **Intervalles** : bootstrap apparié par texte (10 000 rééchantillonnages, graine 20261219) ; McNemar en contrôle de sensibilité.
- **Rapports** par langue, source, catégorie, classe d'ambiguïté, type de candidat (WordNet, AAT, ouvert), type d'erreur (E1, E2, E3) ; **les mesures défavorables sont gardées**. Les résultats de la famille Lesk sont rapportés séparément (R-gloses, § 5.2).
- **Interdits** : modifier l'étiquetage, la référence, les ensembles admissibles ou les critères d'après la sortie d'une politique ou du moteur ; changer le dénominateur après coup ; désactiver une mesure ; replier en silence.
- **Règles anti-circularité** [E § 3.5, R1 à R6] : l'annotation se fait sans codes ni libellés Iconclass ; les signaux sont estimés sur des partitions disjointes des textes du jeu (par identifiant et par empreinte) ; *leave-notation-out* pour S1 à S3 dès que la mesure touche le codage ; aucun signal ne lit à l'exécution les codes de références du texte ;
  un signal ordonne seulement ; chaque signal est évalué par ablation. **Les textes du réservoir et leurs quasi-doublons sont exclus de toute estimation de signal (S4, S5)** (SEL.Q7).
- Tests métamorphiques I1 à I7 de l'interface de préférence [E § 5.1] : hors de ce protocole (harnais de X7.0 à écrire).

---

## 11. Choix ouverts : options, et hypothèse de travail

Rien n'est tranché ici. « Hypothèse » = ce que le protocole suppose pour avancer, **[provisoire]**.

| id | question | options | hypothèse de travail [provisoire] |
|---|---|---|---|
| **SEL.Q1** | qui annote | (a) deux agents isolés plus un arbitre, un quart relu par un humain ; (b) deux humains pour tout le jeu (environ 22 000 jugements humains) ; (c) mixte : humains sur le français, agents sur l'anglais | (a), avec **cible 25 % et plancher 15 %** humains (encadrement : F-21 (b) 10 à 15 %, F-18.D6 (b) 15 %) |
| **SEL.Q2** | borne neuronale d'évaluation | (a) non ; (b) oui, évaluation seule, modèle non commercial (ConSeC, EWISER, AMuSE-WSD [C7 dans l'étude]), rien distribué ; (c) oui sur un sous-ensemble (anglais) | (a) : pas de B5 |
| **SEL.Q3** | restriction des sens admissibles | (a) jamais ; (b) seulement comme ordre d'examen sous budget, classes non examinées `incomplet` ; (c) restriction nommée en hypothèse déclarée (`lecture_sens`), après X7.9 | (a) : le jeu ne teste que des classements ; le rappel de A@k (k = 1 à 3) permet de **simuler** le coût d'une restriction sans la décider |
| **SEL.Q4** | textes du jeu ; détenteur de la liste d'exclusion | Joconde, AIC, CMA (licences § 2), ou d'autres sources (descriptions visuelles, textes savants) ; détenteur : la propriétaire, l'orchestrateur ou une agence tierce | les trois sources du réservoir ; l'orchestrateur complète la liste (§ 3.5) ; **la réserve de licence de Joconde (§ 2.2) et l'absence de deux genres (§ 2.3) à trancher** |
| **SEL.Q5** | granularité de la métrique | (a) synset de K ; (b) synset avec sens acceptables multiples (A ou P) ; (c) supersens (fichiers lexicaux), mesure fine en complément | **(b)**, demandée le 19/12 ; la mesure par supersens en complément si l'accord par synset est insuffisant |
| **SEL.Q6** | licences des tables dérivées (partage à l'identique) | accepter la couche CC BY-SA 4.0 (DBnary) et CC BY-SA 3.0 (fastText) dans K ou limiter aux ressources sans partage à l'identique ; WordNet Domains (CC BY 3.0) à ajouter à l'audit | **le jeu et ses feuilles restent internes** tant que ce n'est pas tranché : les feuilles reproduisent des définitions DBnary (CC BY-SA 4.0), des textes AIC (CC BY 4.0, attribution) et des gloses WordNet (notice de Princeton) ; la compatibilité de la Licence Ouverte v2.0 avec ces licences n'est pas vérifiée [NV] |
| **SEL.Q7** | usage des corpus (RKD, Wikidata, Joconde) pour des signaux S4, S5 | (a) oui, avec partition par identifiant et empreinte (R2) ; (b) non | (a), les textes du réservoir et leurs quasi-doublons exclus de toute estimation (§ 10.2) |
| **SEL.Q8** | vocabulaire RG1 à RG4 | renommer (« rang 1 », « rangs 2-3 », « rang ≥ 4 ») ou garder ; les quatre conditions du § 4.8 définissent-elles « évaluée indépendamment » | **aucun emploi du mot « plausible » dans les rapports du jeu**, sauf pour citer ; rien n'est renommé dans les documents existants |
| **SEL.Q9** | « classement historique » | ordre d'émission du moteur c5, ou politique `historique` | B3 = politique `historique` (F-20) ; **à confirmer** |
| **SEL.Q10** | ordre et budget de X7.0 et X7.1 | lancer avant la fin du classement par rang de traduction, ou après | l'annotation ne dépend pas de B2 : pilote, puis décisions Q1 et Q4, puis jeu principal ; **les mesures de B2 attendent sa version finale** |

**Points locaux** (non numérotés dans l'étude ; à décider, **hypothèse de travail** donnée) :

| id | point | hypothèse de travail [provisoire] |
|---|---|---|
| L1 | plafond de candidats (§ 4.4) ; options : 30 avec rapport de l'exclusion ; 60 en deux pages ; aucun plafond avec pré-tri | 30, rapport par strate ; à rouvrir après le pilote |
| L2 | un synset sous deux nœuds de K | une fiche par identifiant de ressource, nœuds joints dans la clé ; la classe d'ambiguïté compte les fiches |
| L3 | genres manquants (§ 2.3) | rapporter le genre comme confondu avec la langue ; ajouter une source seulement par décision de SEL.Q4 |
| L4 | titre de la notice | non montré |
| L5 | type d'erreur E1/E2/E3 | arbitre seul, phase 2 (§ 5.4) |
| L6 | dénominateurs et traitement de I, M (§ 7) | comme au § 7 ; variante « toutes » rapportée |
| L7 | étiquette X (analyse erronée) | adoptée (§ 5.3) ; l'énoncé de la tâche ne nomme que A, P, N, I et M |
| L8 | poids du tirage à deux degrés | rapporter avec et sans poids |
| L9 | contenu iconographique des textes (descriptions techniques de Joconde) | aucun filtre ; rapporter par type d'objet |
| L10 | mentions de licence sur les feuilles et le jeu | source, producteur, date, licence par texte (`reservoir_ids.tsv`) ; mention de Princeton pour les gloses |
| L11 | alignement des définitions DBnary (§ 5.2) | affichage non aligné déclaré ; sensibilité par masquage des gloses |

---

## 12. Ce qui est fait, ce qui ne l'est pas, ce qui bloque

| élément | état |
|---|---|
| Réservoir (8 000 textes), manifestes, licences | **fait** [L] ; réserve Joconde (§ 2.2) |
| Liste d'exclusion des développements accessibles ; rapport de recouvrement | **fait** [L] ; **incomplète** : bancs de qualification et jeu indépendant non ouverts (SEL.Q4) |
| Protocole | **ce document**, à figer |
| Tables de strates (type d'objet), guide d'annotation, α avec MASI, harnais d'évaluation, tests I1 à I7 | **à faire** |
| Pilote : textes, occurrences, mots à interroger | **fait** [L] |
| Pilote : candidats de K | **bloqué** : outil Prolog à écrire (`SPEC_OUTIL_CANDIDATS_K.md`) |
| Pilote : tirage et feuilles | script **prêt**, essayé sur fixture seulement ; **non exécuté** sur les vrais candidats |
| Jeu principal | **non tiré** (après gel du protocole, décisions Q1 et Q4, pilote) |
| Annotation (agents, humains) | **non faite** |

## 13. Sources

Étude : `docs/ETUDE_SELECTION_CONTEXTUELLE.md` §§ 1.5, 3.5, 4.1 à 4.8, 5.1, 6, 7. Registre : `docs/REGISTRE_DECISIONS.md` (SEL.Q1 à Q10, F-18, F-20, F-21, F-22). `docs/QUALIFICATION_HUMAINE.md` §§ 1 à 3 ; `docs/ORGANISATION_AGENTS.md` § 4.
Données : Art Institute of Chicago, API https://api.artic.edu/docs/ (licence lue dans `info.license_text`) ; Cleveland Museum of Art, Open Access https://openaccess-api.clevelandart.org/ ; Joconde, jeu data.gouv.fr 5b448216a3a729752eb11d6f (« Collections des musées de France : base Joconde »),
fichier https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/joconde.csv ; page https://pop.culture.gouv.fr/donnees-ouvertes (réserve de droit d'auteur).
Références de la littérature : toutes **reprises de l'étude** avec ses étiquettes ; aucune n'a été revérifiée ici (Jurgens 2013, N13-1062 ; Erk, McCarthy, Gaylord 2013, J13-3003 ; Passonneau et al. 2006 pour MASI **[NV]**).
