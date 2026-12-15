# O3 : alignement au niveau du sens des traductions DBnary vers les synsets WordNet

Étude bibliographique et spécification proposée. Chantier B (lexicalisation française de K), décision du 15/12 (F-16 : O3 devient objectif prioritaire).
Rôle : agent d'étude (Sonnet). Date : 15/12/2026. Ce document **ne décide rien** : les recommandations et la spécification sont des **propositions** ; les décisions de la propriétaire sont au § 6.

## 0. Résumé

1. **Ce que O3 doit corriger.** K rattache un lemme français à *tous* les synsets dont un lemme anglais a la clé de recherche (pliée en minuscules) de la traduction DBnary : règle `pivot_traduction_anglaise_0_1`, `oedipamaas/k/transformer.pl`. Le sens source de la traduction n'est pas lu, et la casse est repliée. Sur les 284 appuis DBnary faux d'un couple faux, 212 viennent de ce pivot ou de la casse (bilan D-7).
2. **Ce que dit la littérature (vérifié).** Aucune méthode publiée ne fait *exactement* ce que demande O3 (rattacher une traduction du Wiktionnaire français à un synset précis). Les travaux se répartissent en trois problèmes voisins : (A) rattacher une traduction à son sens source par la glose (Tchechmedjiev et al. 2014 ; F1 0,826 en français sur un étalon endogène biaisé) ; (B) aligner les sens d'un dictionnaire sur les synsets, en anglais seulement (Meyer et Gurevych 2011 : P 0,674, R 0,649, F1 0,661 ; Pilehvar et Navigli 2014 : F1 0,71 à 0,73) ; (C) induire des lexicalisations par pivot ou triangulation (Bond et Foster 2013 ; Sagot et Fišer ; Hanoka et Sagot 2012 : précision de 74 % à 90 % selon le seuil). **Même l'alignement monolingue anglais Wiktionary–WordNet plafonne vers 65 à 68 % de précision par glose seule.** On ne peut donc pas attendre d'un signal unique la précision qu'exige le mot « démontré ».
3. **Correction d'une lecture du bilan.** D-ter dit « à la manière de Bond et Foster 2013 ». Cet article n'attache pas une traduction à un synset par le sens source : il aligne les **sens du Wiktionnaire anglais** sur les synsets (recouvrement de traductions dans 20 wordnets + similarité des définitions), puis importe les traductions de ces sens. Cela correspond à notre prototype C (§ 5), pas à O3 pris comme désambiguïsation du Wiktionnaire français.
4. **Bornes mesurées (§ 1.3).** Sur le dump DBnary français du 01/12/2026 (point d'accès public) : 196 154 traductions fr → en, dont **25,4 % seulement portent une glose**, et 25,3 % un lien de sens ; **75,1 % des entrées françaises n'ont qu'une seule forme anglaise**. Dans WordNet 3.0, 48,8 % des synsets nominaux ont deux lemmes ou plus. La convergence de traductions (le signal le plus fiable de la littérature) ne peut donc concerner qu'une minorité d'appuis : O3 ne peut pas être un seul signal.
5. **Spécification (§ 3).** O3 classe chaque *appui* (entrée française, traduction, synset candidat) en `corrobore`, `refute` ou `incertain` (avec une raison), puis agrège au couple. `refute` exige un certificat positif (règle de forme, de casse, de catégorie, de conflit de sens) ; **une absence de preuve ne produit jamais `refute`**. `corrobore` exige au moins deux familles de signaux indépendantes (indépendance mesurée comme au § 7.1 de la mesure des ressources lexicales). Les signaux fondés sur les glosses et les indications de sens de DBnary sont **expérimentaux** (F-17) et sont toujours rapportés avec et sans eux (ablation).
6. **Question conceptuelle à trancher avant tout code (§ 6, Q1).** « Faux démontré » par une règle automatique n'est pas « rejeté » au sens de `SPECIFICATION_K.md` § 11.2 (relecture humaine nommée). Je propose de nommer la classe automatique `refute` (réfuté par règle) et de réserver « démontré » à ce que la propriétaire décidera. Un `refute` porte sur l'**appui**, pas sur le couple : un couple n'est écarté que si tous ses appuis sont réfutés *et* qu'aucune autre source ne le soutient.
7. **Prototypes (§ 5), dans l'ordre.** (A) Filtres formels (catégorie, casse exacte) + convergence de traductions + monosémie exacte, sans gloses, avec les seules données déjà dans K. (B) Recouvrement de définitions translingue par lexique bilingue interne, avec gloses et liens de sens en signal expérimental. (C) Seconde route par l'édition anglaise de DBnary (alignement sens anglais → synset, puis traductions anglais → français) ; elle dépend de la décision sur DBnary anglais.
8. **Mesure (§ 4).** Les mêmes bancs que O1 et O2 : P1 (915 couples), P2a/P2b (687 et 613 unités), les 152 éléments E1, les 200 codes X7.1, la précision du codage libre c5. Métriques : précision des couples, couverture lexicale, omissions, effet sur E1, effet sur le codage libre. Découpage par lemme avant tout réglage ; un échantillon neuf avant toute affirmation.

**Marques utilisées.** « vérifié » : article, page ou fichier lu (lien donné). « vérifié (extrait) » : page de métadonnées ou résultat de recherche, texte non lu. « mesuré » : chiffre que j'ai calculé, avec le script ou la requête dans `/home/user/donnees/etudes/o3_alignement_sens/scripts/`. « non vérifié » : à confirmer. « bilan » : repris du bilan de NOYAU 0.4 (`origin/claude/n04-docs`, `docs/BILAN_NOYAU_0_4.md`).

**Ce que je n'ai pas fait.**
- Je n'ai modifié aucun fichier du dépôt. Je n'ai ouvert aucune référence scellée ni le jeu indépendant (§ 3 de `docs/ORGANISATION_AGENTS.md`).
- Je n'ai pas relu `/home/user/donnees/etudes/lexicalisation_fr_1412/` : ce dossier **n'existe pas dans cette session** (ni `/home/user/donnees/ressources/` avant mes téléchargements, ni les dumps DBnary locaux). Tous les chiffres sur P1, P2a, P2b, E1, X7.1 et c5 viennent du bilan, pas des fichiers de campagne.
- Je n'ai implémenté aucun prototype et n'ai mesuré aucune méthode sur les données de K.
- Les requêtes web ne contenaient que des titres d'articles et des mots courants (« pierre », « roche »). Aucune information sur la propriétaire ni sur le projet.

---

## 1. Le problème, tel que K le pose

### 1.1 Ce que fait K aujourd'hui (vérifié, code lu)

- `importer_dbnary.pl` lit, pour chaque traduction fr → en, la forme anglaise, l'entrée traduite, et **la liste des sens liés** (`sens-Ss`, venue du fichier `enhancement`, jointure `tr_sens_trouve`). Les définitions des sens (`skos:definition`) et les relations lexicales réifiées (`vartrans:lexicalRel`) sont **déclarées hors extraction** (`role_anonyme/2`). Les glosses (`dbnary:gloss`) ne sont pas lues.
- `transformer.pl`, `alignements_dbnary/4` : pour chaque entrée nominale française, pour chaque traduction anglaise, pour chaque synset **nominal** dont un lemme a la même `cle_recherche` que la forme écrite : un alignement `alignement_automatique(pivot_traduction_anglaise_0_1)`, `proposee`. La liste des traductions « via » est conservée. **Le champ `sens-Ss` n'est pas consulté.**
- `cles.pl` : `cle_recherche` fait un pliage de casse complet. « Stone » et « stone » sont donc une même clé.
- `importer_wordnet.pl` : WordNet 3.0, les verbes et adjectifs en option. Le transformateur ne retient que les noms.

### 1.2 Ce que disent les mesures déjà faites (bilan)

- **P1** (915 couples, 11 strates, κ 0,884) : 56,6 % de couples faux pour K entier [53,5 ; 59,7] ; DBnary seul 81,6 % ; WOLF seul 49,5 % ; les deux 28,3 %. Pour DBnary seul, la part de faux va de **36,6 % (pivot à un synset)** à 91,4 % (quatre synsets ou plus). Même un pivot non ambigu reste donc faux plus d'une fois sur trois : monosémie du pivot et justesse de la traduction sont deux choses.
- **D-7** (attribution) : sur 284 appuis DBnary faux d'un couple faux, 212 viennent du pivot ou de la casse, 72 de la traduction. WOLF : 40,4 % [36,3 ; 44,6] de liens faux. Le pivot polysémique est le premier mécanisme (47,5 % des faux classés, lecture large) ; la part « transformation » vaut 38,8 % en lecture large et 25,5 % en lecture stricte (F-14).
- **P2a** : 599 oui, 84 non (dont 77 `sens_voisin`) sur 687 unités (traduction, mot anglais). **P2b** : même population réduite aux unités dont P2a vaut oui ; question « ce synset est-il le sens traduit par ce mot anglais ? » ; motifs de non : `autre_sens_du_mot_anglais`, `sens_voisin`, `autre_casse`.
- **X7.1** : 81 % des appuis E1 ≠ oui ont un appui DBnary, presque tous par un lemme anglais polysémique. L'accord DBnary + WOLF ne suffit pas (23 éléments sur 53 restent E1 ≠ oui).
- **Codage libre c5** : précision 4,5 % [0,1 ; 8,9] en français, 10,3 % [4,4 ; 16,2] en anglais. 55 % des sens employés dans les preuves françaises sont absurdes.
- **O2** (D-ter) : 47 % des couples nominaux retirés, 4,2 % des lemmes sans sens, sur les 152 éléments : 48 E1 = non écartés pour 5 E1 = oui perdus.
- **F-17** : glosses et indications de sens de DBnary diagnostiques tant que leur fiabilité n'est pas qualifiée ; étudiables comme signal expérimental dans O3.

**Limite à garder en tête (bilan D-6).** Tous ces jugements sont des jugements d'agents du même modèle : le κ mesure la reproductibilité de la consigne, pas la justesse. Aucune précision donnée ici n'est « vraie » au sens d'une référence humaine.

### 1.3 Mesures nouvelles (mesuré)

**a) DBnary français, point d'accès public, dump `20261201`.** Script : `scripts/requetes_sparql.sh`, exécuté le 15/12/2026. Ce n'est pas le dump local de K (01/11/2026 ; 195 676 traductions fr → en dans `MESURE_RESSOURCES_LEXICALES.md` § 1) : les écarts sont de l'ordre de 0,3 %.

| Grandeur | Valeur |
|---|---|
| Traductions fr → en | 196 154 |
| avec glose (`dbnary:gloss`) | 49 741 (**25,4 %**) |
| avec lien de sens (`isTranslationOf` vers un `__ws_`) | 49 718 (25,3 %) ; tous portent une glose |
| Entrées françaises avec au moins une traduction anglaise | 129 177 |
| ... avec une seule forme anglaise distincte | 97 018 (**75,1 %**) |
| ... avec deux formes | 20 026 (15,5 %) |
| ... avec trois formes ou plus | 12 133 (9,4 %) |

Le chiffre de 25,4 % est cohérent avec Sérasset 2025 (« 34,6 % des traductions de mots français » ont une glose textuelle, toutes langues cibles confondues) et avec Tchechmedjiev et al. 2014 (27 % en 2014 : 136 319 glosses sur 504 061 traductions). Les glosses sont **rares** et leur couverture ne s'améliore pas.

**b) WordNet 3.0** (script `scripts/wn_stats.py`, sortie `wn_stats.json`). Statistiques de types, non pondérées par la fréquence d'usage.

| Catégorie | Synsets | Synsets avec ≥ 2 lemmes | Clés repliées dont les casses diffèrent | Clés monosémiques en casse exacte mais polysémiques repliées |
|---|---|---|---|---|
| Noms | 82 115 | 40 061 (**48,8 %**) | 1 221 | 1 101 |
| Verbes | 13 767 | 5 726 (41,6 %) | 2 | 2 |
| Adjectifs | 18 156 | 6 803 (37,5 %) | 59 | 54 |
| Adverbes | 3 621 | 1 221 (33,7 %) | 0 | 0 |

Lecture : (i) un synset à lemme unique ne peut jamais être corroboré par la *convergence de deux traductions* ; (ii) le pliage de casse de K rend polysémiques 1 101 clés nominales qui seraient monosémiques en casse exacte, et fait entrer dans les pivots des homonymes propres (« Stone »).

**c) Exemple vérifié : « pierre » (nom) → *stone*.**
- DBnary (requête Q5 du script) : une seule traduction anglaise, « stone », glose « roche », rattachée par l'enhancement aux sens 2 (« Bloc de roche employé dans la construction des édifices ») et 5 (« Bloc de taille variable ; quartier de roche, caillou »). Le sens 1 (« Roche solide… »), qui contient pourtant le mot « roche », n'est pas rattaché. C'est un seul exemple : je n'en tire aucun taux.
- WordNet 3.0 : *stone* nom a 13 synsets. **6 sont des personnes à lemme « Stone »** (majuscule : 11319134, 11319244, 11319413, 11319570, 11319704, 11319810). Les 7 autres : 04326084, 04629958 (insensibilité), 09416076 {rock, stone}, 11684739 {stone, pit, endocarp}, 13720600 (unité de poids), 14696793 {rock, stone}, 14699752 {gem, gemstone, stone}. La casse exacte retire 6 synsets sur 13 ; elle ne retire pas l'unité de poids ni le noyau de fruit.
- La glose « roche » se traduit en « rock » par DBnary (une seule traduction, entrée `roche__nom__1`). « rock » et « stone » sont ensemble dans 09416076 et 14696793 : une convergence de deux formes indépendantes sur ces deux synsets, aucune sur l'unité de poids. C'est le mécanisme du prototype B (§ 5) : il ne marche que si la glose existe, et il laisse deux synsets voisins (granularité de WordNet).

### 1.4 Conséquences de conception

1. O3 est un problème à **deux côtés** : le sens source (quel sens du mot français la traduction porte-t-elle ?) et le synset cible (quel sens du mot anglais ?). DBnary n'apporte que le premier côté, pour 25 % des traductions.
2. Pour juger un **couple** (lemme français, synset), le sens source n'a pas à être résolu : il suffit qu'*un* sens du lemme corresponde au synset. Le sens source sert à *restreindre* les traductions comparées (convergence au niveau du sens, non de l'entrée).
3. Pour 75 % des entrées, il n'y a qu'**une** forme anglaise : la convergence de traductions est hors de portée, et seuls les signaux de définition, de relation ou la seconde route (édition anglaise) peuvent trancher.
4. Un pivot monosémique reste faux plus d'une fois sur trois (P1) : O2 est une règle de *classement* de la preuve, pas une preuve.

---

## 2. État de l'art

### 2.1 Cartographie

| Problème | Entrée | Sortie | Travaux principaux |
|---|---|---|---|
| **A. Rattacher une traduction à son sens source** | traduction + glose ou numéro, sens du mot source | un ou plusieurs sens de l'entrée source | Tchechmedjiev et al. 2014 ; Meyer et Gurevych 2012 ; Sérasset 2025 |
| **B. Aligner les sens d'un dictionnaire sur les synsets** | sens Wiktionnaire (définition, synonymes, traductions) | synset WordNet | Meyer et Gurevych 2011 ; Matuschek et Gurevych 2013 ; Pilehvar et Navigli 2014 ; Miller et Gurevych 2014 ; Bond et Foster 2013 |
| **C. Induire des lexicalisations (wordnet français) par pivot ou triangulation** | lexiques bilingues, graphe de traductions, wordnets de pivot | couples (littéral, synset) | Sagot et Fišer 2008, 2012 ; Hanoka et Sagot 2012 ; Pradet et al. 2014 ; de Melo et Weikum 2009 ; Mausam et al. 2009 ; Tanaka et Umemura 1994 |
| **D. Nettoyer** | wordnet bruité + corpus | synsets suspects | Sagot et Fišer 2012 |

O3 est le produit de A (côté source) et B/C (côté cible), appliqué au Wiktionnaire français.

### 2.2 Fiches

Chaque fiche sépare **ce que dit la source**, **ce que j'en conclus** et **ce qui reste incertain**. Chiffres lus dans les textes (téléchargés dans `/home/user/donnees/ressources/o3_articles_20261215/`, avec MANIFESTE ; textes extraits dans `texte_articles/`).

#### R1. Tchechmedjiev, Sérasset, Goulian, Schwab (2014), « Attaching Translations to Proper Lexical Senses in DBnary »
3rd Workshop on Linked Data in Linguistics (LDL-2014), Reykjavik, pp. 5–12. https://hal.science/hal-00990870 — vérifié (PDF lu).
- **Source.** Chaque traduction du Wiktionnaire porte parfois une glose textuelle ou un numéro de sens. Les auteurs mesurent le recouvrement flou (indice de Tversky, distance de Levenshtein normalisée au niveau des mots) entre la glose et les définitions des sens de l'entrée source. Le sens retenu est celui de score maximal, avec une fenêtre δ pour en accepter plusieurs. Paramètres retenus : Levenshtein normalisé, α = 1 − β = 0,1, δ = 0,10 pour le français. Étalon **endogène** : les traductions dont la glose contient à la fois un texte et un numéro de sens (28 114 en français).
- **Chiffres (français).** P 0,8267 ; R 0,8313 ; F1 0,8263 ; baseline premier sens F1 0,3542 ; aléatoire 0,3767.
- **Données de 2014.** Français : 291 365 entrées, 379 224 sens, 504 061 traductions, 136 319 glosses, 28 821 avec numéro de sens.
- **Erreurs.** Pas de recouvrement ; recouvrement avec l'étiquette de domaine ou les exemples (non extraits) ; numéros de sens décalés dans le Wiktionnaire.
- **Ressources et licence.** DBnary : données CC BY-SA 4.0, extracteurs MIT (vérifié, https://kaiko.getalp.org/about-dbnary/).
- **Hors ligne, sans LLM.** Oui. **Déterminisme.** Oui (paramètres fixes). **Prolog.** Oui : distance d'édition, ensembles de mots, arithmétique rationnelle.
- **Conclusion pour O3.** Le F1 de 0,826 est mesuré sur les seules traductions bien annotées (texte et numéro) ; il surestime la qualité sur le reste. Sérasset 2025 écrit que ce F1 a été **sous-estimé** par l'étalon automatique (numéros désynchronisés) et donne « 0,82 à 0,96 ». Ce résultat sert de **base de signal S4** (§ 3.4) : il vaut pour les 25 % de traductions glosées, **pas** pour les autres. Son usage comme signal d'alignement reste sous F-17 tant que sa fiabilité n'est pas qualifiée sur nos données.

#### R2. Sérasset (2025), « Towards Sense to Sense Linking across DBnary Languages »
LDK 2025, Naples, pp. 318–327. https://aclanthology.org/2025.ldk-1.32 — vérifié (PDF lu). Licence de l'article : CC BY 4.0 (note de l'ACL Anthology).
- **Source.** Tâche : relier des sens de deux éditions à partir des traductions glosées. Étalon manuel : 96 pages anglaises, 2 927 paires de traduction annotées par six annotateurs (α de Krippendorff 0,966 pour la tâche monolingue, **0,674 pour la tâche translingue**, juste au-dessus du seuil usuel de 0,667). Comparaison de similarités : fastText aligné, encodeurs de phrases multilingues, traduction automatique puis similarité monolingue.
- **Chiffres.** Tâche translingue (F1, moyenne de six langues cibles) : aléatoire 0,310 ; premier sens 0,421 ; modèles ouverts de 0,34 à 0,59 (`paraphrase` 0,591 ; `translation+paraphrase` 0,592) ; modèles d'un fournisseur fermé jusqu'à 0,642. Pour le français : aléatoire 0,222, premier sens 0,383, meilleur modèle ouvert 0,611 (`paraphrase`). Tâche monolingue : la méthode de R1 reste difficile à dépasser.
- **Conclusion pour O3.** **(1)** Le lien de sens à sens entre éditions reste faible, même avec des encodeurs neuronaux (F1 d'environ 0,6) : on ne peut pas y fonder un `corrobore`. **(2)** L'auteur écrit que les liens ne sont pas encore assez bons pour être distribués avec DBnary : ce qui confirme F-17. **(3)** Il note l'absence de couverture : seules les traductions glosées sont traitables. **(4)** Les modèles ouverts sont des artefacts entraînés : leur usage hors ligne suppose des poids figés, avec licence et empreinte ; non Prolog (question Q6).

#### R3. Meyer et Gurevych (2012), « To Exhibit is not to Loiter: A Multilingual, Sense-Disambiguated Wiktionary for Measuring Verb Similarity »
COLING 2012, Mumbai, pp. 1763–1780. https://aclanthology.org/C12-1108/ — vérifié (PDF lu, § 3 et tableaux 3 et 4).
- **Source.** Désambiguïsation des relations et des **traductions** du Wiktionnaire (anglais, allemand) par une cascade de traits : monosémie de la cible, étiquette de domaine commune, recouvrement de relations, lemme source dans la définition cible, relation inverse, Lesk étendu (Banerjee et Pedersen 2003), rang du sens. Pour le translingue, les définitions sont traduites par un service de traduction automatique (Bing).
- **Chiffres (traductions, tableau 4, colonnes en→de et de→en).** Monosémie : P 0,96 et 0,88, couverture 0,08. Lesk étendu avec seuil : P 0,87 et 0,93, couverture 0,15 et 0,17. Lemme source : P 0,50 et 0,38 (« ne marche pas du tout en translingue »). Relation inverse : P 0,68 et 0,67. Rang 1 : P 0,62 et 0,64. Les accords des annotateurs en translingue sont plus bas qu'en monolingue (κ au-dessus de 0,67).
- **Conclusion pour O3.** **(1)** Les traits individuels très précis (monosémie, Lesk étendu) ont une couverture de 8 à 17 % : une cascade est nécessaire, et la couverture reste partielle. **(2)** Le lemme source dans la définition cible échoue en translingue (ambiguïtés parallèles entre les deux langues, comme *commission/Kommission*, que la traduction automatique ne lève pas). **(3)** La méthode dépend d'une traduction automatique de définitions : à remplacer par un lexique bilingue interne (prototype B), avec perte probable de précision. **(4)** Hors ligne, déterministe, Prolog : oui, une fois la traduction automatique écartée. Licence des données UKP : non vérifiée.

#### R4. Meyer et Gurevych (2011), « What Psycholinguists Know About Chemistry: Aligning Wiktionary and WordNet… »
IJCNLP 2011, pp. 883–892. https://aclanthology.org/I11-1099/ — vérifié (PDF lu). Jeu de données : CC BY-SA 4.0 (vérifié (extrait) : https://b2find.eudat.eu/dataset/50fbf0ed-119a-59af-97ca-3d179c023d16).
- **Source.** Alignement automatique des sens du Wiktionnaire **anglais** sur les synsets : cosinus de sacs de mots (synonymes + glose + hyperonyme du synset ; mot + glose + exemples + synonymes du sens) et Personalized PageRank. 2 423 paires de sens, annotées par dix personnes (κ par paire de 0,58 à 0,80).
- **Chiffres.** COS&PPR : exactitude 0,914 ; P 0,674 ; R 0,649 ; F1 0,661. Premier sens F1 0,399 ; aléatoire 0,313. 98 faux positifs et 110 faux négatifs. Faux positifs : sens très voisins (*host*). Les auteurs notent que la tâche est plus difficile que WordNet–Wikipedia (F1 0,78 chez Niemann et Gurevych 2011).
- **Conclusion pour O3.** Plafond de référence : **aligner deux dictionnaires de la même langue par définition seule ne donne que 65 à 68 % de précision**. Les faux positifs sont des sens voisins, que P2a/P2b rangent aussi en non (`sens_voisin` : 77 des 84 non de P2a).

#### R5. Matuschek et Gurevych (2013), « Dijkstra-WSA: A Graph-Based Approach to Word Sense Alignment »
TACL 1:151–164. https://aclanthology.org/Q13-1013/ — vérifié (PDF lu en partie ; chiffres lus dans le tableau de R6).
- **Source.** Distance de plus court chemin entre les graphes de relations des deux ressources, dont les arêtes sont désambiguïsées par les lexèmes monosémiques (« monosemous linking ») ; réglable vers la précision ou le rappel ; combinée à une similarité de gloses en repli.
- **Chiffres (WordNet–Wiktionnaire, tels que rapportés par R6).** P 0,680 ; R 0,270 ; F1 0,390 ; exactitude 0,890 (réglage précision). Combiné avec un repli par glose : au-dessus de l'état de l'art selon les auteurs.
- **Conclusion pour O3.** Le gain d'un graphe vient de la **structure** (relations lexicales) : DBnary français ne fournit pas de relations de sens à sens utilisables (§ 1.1) tant que `vartrans:lexicalRel` est hors extraction.

#### R6. Pilehvar et Navigli (2014), « A Robust Approach to Aligning Heterogeneous Lexical Resources »
ACL 2014, Baltimore, pp. 468–478. https://aclanthology.org/P14-1044/ — vérifié (tableaux 3 et 4 lus).
- **Source.** SemAlign : comparaison des signatures de Personalized PageRank des sens (similarité structurelle) combinée à une similarité de définitions. Jeux : 320, 484 et 315 concepts WordNet alignés à Wikipédia, Wiktionnaire et OmegaWiki.
- **Chiffres (WordNet–Wiktionnaire).** Non supervisé : P 0,642 ; R 0,799 ; F1 0,712 ; exactitude 0,923. Réglé sur un sous-ensemble : P 0,672 ; R 0,799 ; F1 0,730. Validation croisée : F1 0,722. Composante structurelle seule : P 0,604 ; R 0,643 ; F1 0,623.
- **Conclusion pour O3.** Même l'état de l'art récent plafonne à environ 0,67 de précision sur WordNet–Wiktionnaire. La signature de PageRank se précalcule (hors ligne) ; ce n'est pas un calcul Prolog raisonnable sur 117 659 synsets sans artefact intermédiaire.

#### R7. Miller et Gurevych (2014), « WordNet–Wikipedia–Wiktionary: Construction of a Three-way Alignment »
LREC 2014, Reykjavik, pp. 2094–2100. https://aclanthology.org/L14-1345/ — vérifié (résumé et fiche Zenodo ; texte parcouru).
- **Source.** Construction d'alignements à n voies à partir d'alignements deux à deux ; couverture plus grande, granularité plus grossière, « au prix de la précision ». Jeu de données : https://zenodo.org/records/5167591, CC BY 4.0 (vérifié (extrait)), WordNet 3.0 ↔ Wiktionnaire anglais de 2010 environ.
- **Conclusion pour O3.** Un alignement **prêt à l'emploi** existe pour l'anglais, mais ses identifiants de sens (JWKTL, 2010) ne sont pas ceux de DBnary 2026 : correspondance **non vérifiée**. Il pourrait servir d'étalon ou d'amorce pour le prototype C.

#### R8. Bond et Foster (2013), « Linking and Extending an Open Multilingual Wordnet »
ACL 2013, Sofia, pp. 1352–1362. https://aclanthology.org/P13-1133/ — vérifié (PDF lu, § 3.2 et résultats).
- **Source.** Les sens du **Wiktionnaire anglais** (et non d'une édition source étrangère) sont alignés sur les synsets : un sens est candidat s'il partage au moins une traduction avec un synset dans 20 wordnets de la grille ; scores de Jaccard sur les lemmes anglais et sur tous les lemmes, puis `sim_c = sim_t + β sim_d` (similarité de définitions, cosinus). Seuils réglés par recherche en grille. Clé de sens : `defkey` = SHA-1 de (langue, entrée, catégorie, glose courte).
- **Chiffres.** Sur 500 000 définitions anglaises du Wiktionnaire, environ 130 000 ont des traductions. 700 000 alignements possibles, 220 000 après élagage. Échantillon de 551 candidats : 136 corrects, 48 « assez proches ». Échantillon final de 160 alignements : **exactitude 90 %**. 49 951 sens anglais alignés. Pour le français, les données dérivées du Wiktionnaire donnent 20 449 synsets et 27 150 sens (tableau 2). Le tableau 3 de précision par langue **ne contient pas le français**.
- **Ressources et licence.** Les données issues du Wiktionnaire sont des fichiers séparés « pour garder les licences aussi libres que possible » (vérifié). La licence du fichier français n'est pas dans l'article ; `index.toml` de `omw-data` ne le déclare pas (vérifié (local), `/home/user/donnees/ressources/o3_omw_index_20261215/index.toml`) : **licence non vérifiée**, probablement CC BY-SA.
- **Conclusion pour O3.** **(1)** Cet article est la source de D-ter (« à la manière de Bond et Foster »), mais il aligne des sens *de l'édition anglaise* : il correspond à mon prototype C, pas à la désambiguïsation des traductions du Wiktionnaire français. **(2)** La précision de 90 % est celle de l'alignement *anglais* ; la précision des lemmes français qui en sont dérivés n'est pas publiée. **(3)** Les 27 150 sens français sont une ressource à examiner pour O5/O6 (Q5).

#### R9. Sagot et Fišer (2008) ; Sagot et Fišer (2012) ; Hanoka et Sagot (2012)
- Sagot, B. et Fišer, D., « Building a free French wordnet from multilingual resources », OntoLex 2008, LREC, Marrakech. https://hal.science/inria-00614708 — vérifié (extrait). WOLF : corpus parallèles alignés dans cinq langues, désambiguïsés par les wordnets de ces langues, plus lexiques bilingues de Wikipédia pour les mots monosémiques.
- Sagot, B. et Fišer, D., « Cleaning noisy wordnets », LREC 2012, pp. 3468–3472. https://aclanthology.org/L12-1666/ — vérifié (PDF lu). Détection de synsets aberrants par comparaison des contextes des littéraux dans de grands corpus monolingues. Sur les candidats signalés : **67 % sont réellement faux en français** (64 % en slovène), contre un taux d'erreur global estimé à 12 % ; précision de WOLF estimée à 86 % (version 0.2). Les auteurs notent que la polysémie translingue est une autre cause majeure de bruit.
- Hanoka, V. et Sagot, B., « Wordnet creation and extension made simple », LREC 2012, pp. 3473–3478. https://aclanthology.org/L12-1669/ — vérifié (PDF lu). Graphe orienté de traductions et de synonymes de 18 Wiktionnaires et de Wikipédia français, filtré (paires présentes dans au moins 3 traductions : 9 916 345 paires brutes, 1 584 370 conservées) ; classement des candidats de chaque synset par **rétro-traduction** (bonus a = w/10, b = w/50). Évaluation manuelle de 400 couples (littéral, synset) : précision **74,1 %** pour les 10 568 candidats (65 % pour les 6 119 absents de WOLF) ; **85,2 % à 90,5 %** avec des seuils stricts (par exemple 2 245 candidats à 90,5 %) ; sur ces synsets, les couples de WOLF valent 87 %. L'exemple « salamandre » → {poker, stove poker, fire hook, salamander} y est déjà une erreur de sortie.
- **Conclusion pour O3.** **(1)** La précision des lexicalisations françaises dépend fortement de la politique de seuil (74 → 90 %) au prix de la couverture : c'est exactement le compromis de la mesure M1/M2. **(2)** Le chiffre de 86 % pour WOLF est pondéré par les synsets, non par les mots fréquents et polysémiques ; notre 40,4 % de liens faux est sur un autre échantillon (P1, strates) : **les deux ne sont pas comparables** et leur écart n'est pas expliqué à ce jour. **(3)** « Salamandre » → *poker* est aussi une des erreurs que `MESURE_RESSOURCES_LEXICALES.md` § 7.2 trouve dans toutes les ressources : aucun vote ne la voit. **(4)** La rétro-traduction est implémentable en Prolog.

#### R10. Pradet, de Chalendar, Baguenier Desormeaux (2014), WoNeF
GWC 2014. https://aclanthology.org/W14-0105.pdf — vérifié (PDF lu, et `docs/ETUDE_RESSOURCES_LEXICALES.md` § 4.3). Sélecteurs (monosémie, unicité, multiples sources, Levenshtein, similarité de synonymes, hyperonymes/hyponymes, méronymes…) : version haute précision 93,3 % pour 15 625 couples. Mesure locale (`MESURE_RESSOURCES_LEXICALES.md` § 6.2) : sélecteurs fondés sur la monosémie ou la forme fiables ; **`simsyn1.4` (30 X sur 64 couples jugés), `simsyn2.1` (20 sur 39) et `hyperhypo` (16 sur 39) sont la source principale du bruit**. **Licence discordante** (CC BY-SA 3.0 FR sur le site, LGPL-LR dans l'article) : traitée comme CC BY-SA. Conclusion pour O3 : les signaux de similarité de synonymes et de hiérarchie, seuls, ne corroborent pas ; ils peuvent entrer comme second avis pondéré après convergence ou monosémie.

#### R11. Autres travaux (lus en partie ou en extrait)
- **de Melo et Weikum (2009)**, « Towards a universal wordnet by learning from combined evidence », CIKM, pp. 513–522, doi 10.1145/1645953.1646020 — vérifié (extrait). Combine par apprentissage statistique des preuves de wordnets, dictionnaires bilingues et corpus parallèles ; environ 1,5 million de liens pour 800 000 mots dans plus de 200 langues. Chiffres de précision non lus. Apprentissage supervisé et grands modèles : pas dans le cadre d'un moteur Prolog hors ligne.
- **Mausam et al. (2009)**, « Compiling a Massive, Multilingual Dictionary via Probabilistic Inference », ACL-IJCNLP, pp. 262–270. https://aclanthology.org/P09-1030/ — vérifié (extrait). Triangulation probabiliste (PanDictionary) : quatre fois plus de traductions que le plus grand Wiktionnaire, précision 0,90. Cité par Hanoka et Sagot comme piste d'amélioration du graphe.
- **Tanaka et Umemura (1994)**, « Construction of a Bilingual Dictionary Intermediated by a Third Language », COLING. https://aclanthology.org/C94-1048/ — vérifié (PDF parcouru : « inverse consultation », une et deux fois, figures 2 et 3). C'est l'ancêtre de la **consultation inverse** : un équivalent est retenu selon le recoupement entre les entrées de la langue pivot obtenues par le dictionnaire inverse. Chiffres non lus.
- **Navigli et Ponzetto (2012)**, « BabelNet… », Artificial Intelligence 193:217–250, doi 10.1016/j.artint.2012.07.001 — vérifié (extrait). Fusion de WordNet et de Wikipédia, plus traduction automatique. **Licence non commerciale, réservée à la recherche : exclu** (`ETUDE_RESSOURCES_LEXICALES.md` § 4.8).
- **Segonne, Candito, Crabbé (2019)**, « Using Wiktionary as a resource for WSD: the case of French verbs », IWCS (W19-0422). https://aclanthology.org/W19-0422/ — vérifié (extrait). Sens du Wiktionnaire français et exemples pour la désambiguïsation des verbes ; jeu FrenchSemEval. Utile pour les verbes (O7) ; non lu.
- **Ahmadi, McCrae et al. (2020)**, « A Multilingual Evaluation Dataset for Monolingual Word Sense Alignment », LREC, pp. 3232–3242. https://aclanthology.org/2020.lrec-1.395 — vérifié (extrait). Étalons d'alignement de sens entre dictionnaires monolingues, avec relations (équivalent, plus large, plus étroit, voisin) : la **relation de voisinage explicite** est un modèle pour traiter `sens_voisin` sans le compter comme faux.
- Cités par d'autres articles, **non lus** : Dyvik (1998), Resnik et Yarowsky (1997), Pianta et al. (2002) (désambiguïsation multilingue, via Hanoka et Sagot) ; Tversky (1977, *Psychological Review* 84(2):327–352) et Lesk (1986) (via R1) ; Banerjee et Pedersen (2003) (via R3) ; Gurevych et al. (2012), UBY (via R1). Sérasset (2015), *Semantic Web* 6(4):355–361, doi 10.3233/SW-140147 (vérifié (extrait)) : description de DBnary.

### 2.3 Synthèse par méthode

| Méthode | Signal | Précision/rappel publiés | Ressources, licence | Hors ligne sans LLM | Déterminisme | Prolog |
|---|---|---|---|---|---|---|
| Glose → sens source (R1) | Tversky flou glose/définitions | fr : P 0,827 R 0,831 F1 0,826 (étalon endogène biaisé) | DBnary CC BY-SA 4.0 | oui | oui | oui |
| Cascade de traits translingue (R3) | monosémie, Lesk étendu, relation inverse | Lesk étendu P 0,87–0,93 (couv. 0,15–0,17) ; monosémie P 0,88–0,96 (couv. 0,08) | Wiktionnaire ; MT | oui si MT remplacée | oui | oui |
| Définitions + synonymes + hyperonyme, cosinus et PPR (R4) | texte | P 0,674 R 0,649 F1 0,661 | jeu CC BY-SA 4.0 (extrait) | oui | oui | cosinus oui ; PPR avec artefact |
| Dijkstra-WSA (R5) | distance de graphe | P 0,680 R 0,270 (réglage précision) | idem | oui | oui | non (graphe lourd) |
| SemAlign (R6) | signatures PPR + définitions | P 0,64–0,67 R 0,80 F1 0,71–0,73 | idem | oui, avec artefact | oui (flottants à figer) | non |
| Alignement des sens du Wiktionnaire anglais (R8) | recouvrement de traductions + définitions | exactitude 90 % (160 alignements anglais) ; français non publié | OMW ; licence du fichier fr non vérifiée | oui | oui | oui (ensembles, cosinus rationnel) |
| Rétro-traduction sur graphe (R9 : Hanoka et Sagot) | traductions multilingues | P 74,1 % (tout) à 90,5 % (seuil strict) | Wiktionnaires CC BY-SA | oui | oui | oui |
| Triangulation probabiliste (Mausam et al.) | graphe de traductions | P 0,90 | idem | oui | oui | difficile |
| Consultation inverse (Tanaka et Umemura) | dictionnaire inverse | non lu | — | oui | oui | oui |
| Détection d'aberrants (R9 : Sagot et Fišer 2012) | contextes en corpus | 67 % des signalés sont faux (taux de base 12 %) | grand corpus monolingue | oui, artefact | oui | non |
| WoNeF (R10) | sélecteurs | 93,3 % (version précision) | CC BY-SA 3.0 FR / LGPL-LR (discordance) | oui | oui | oui |
| Encodeurs multilingues (R2) | similarité sémantique | F1 translingue 0,59 (fr : 0,611) | modèles à licences variées | oui avec poids figés | si figés | non |
| BabelNet | fusion | — | non commerciale | — | — | exclu |

### 2.4 Ce que permet de conclure la littérature

1. **Ce que dit la source.** L'alignement de sens par définition donne P ≈ 0,64 à 0,68 en anglais ; la désambiguïsation de traductions par glose donne F1 ≈ 0,83 en français sur des cas bien annotés et ≈ 0,5 à 0,6 en translingue neuronal ; la triangulation donne 74 à 90 % selon les seuils.
2. **Ce que j'en conclus.** Aucun signal isolé n'atteint la précision qu'exigerait « démontré ». Le seul chemin vers une classe fiable est la **conjonction de signaux indépendants** (traductions + définitions + structure + seconde route), avec un seuil strict et une couverture réduite. La précision d'une classe `corrobore` est une **mesure**, pas une propriété de la règle.
3. **Ce qui reste incertain.**
   - Les chiffres publiés ne sont pas comparables entre eux (étalons, unités, définitions de « correct » différents) ni à nos P1/P2 (annotateurs, consigne, population).
   - Aucune des méthodes n'a été évaluée sur le Wiktionnaire français vers WordNet au niveau du synset.
   - Les performances sur le vocabulaire iconographique (techniques, attributs de saints, noms propres) sont inconnues.

---

## 3. Spécification proposée de O3

### 3.1 Principes (hérités de K, du bilan et de la consigne)

- **P-1. Une absence n'est pas une négation.** `refute` exige un fait positif. Un lemme sans glose, une entrée sans sens, un synset sans lemme second restent `incertain` (raison `sans_signal`, `lacune_*`).
- **P-2. Le vote ordonne, il n'atteste pas.** Les classes ne changent pas le statut K (`proposee`). Elles qualifient la preuve.
- **P-3. Déterminisme.** Aucune dépendance à l'ordre de hachage ou à des flottants : arithmétique entière ou rationnelle, ensembles triés, départage par identifiant. Deux exécutions donnent la même empreinte.
- **P-4. Pas de LLM à l'exécution.** Les artefacts calculés hors ligne ne sont admis que s'ils sont figés, versionnés, empreints, et déclarés (Q6).
- **P-5. Provenance complète.** Chaque classe porte son certificat (§ 3.8).
- **P-6. F-17.** Les signaux S3 et S4 sont `experimental_f17` : ils ne comptent comme famille indépendante qu'après qualification (§ 4.3, point 6), et toute mesure est donnée avec et sans eux.
- **P-7. Couches de licence.** Tout fait dérivé de DBnary relève de CC BY-SA 4.0 ; de WOLF, de CeCILL-C ; de WordNet, de sa notice. Le certificat cite la couche.
- **P-8. Aucune modification des références ni de l'oracle d'après les sorties.** Les seuils se règlent sur une moitié des lemmes (§ 4.3) ; les références P1/P2 ne bougent jamais.

### 3.2 Objets

- `e` : entrée française (DBnary), catégorie `c` (noun, verb, adjective, adverb) ; `S(e)` ses sens (identifiants `__ws_N_`), avec définition `D(s)` (texte français) quand elle est lue.
- `t` : traduction fr → en de `e`, forme `w`, glose `g(t)` éventuelle, liens de sens `L(t) ⊆ S(e)` éventuels.
- `W(e, s)` : ensemble des formes anglaises normalisées des traductions de `e` dont le lien de sens contient `s` ; si le sens de `t` est inconnu (pas de lien), `t` entre dans `W(e, ⊥)` ; `W(e)` = toutes les formes de `e`.
- WordNet : `Λ(σ)` lemmes du synset `σ`, `γ(σ)` sa glose et ses exemples, `H(σ)` ses hyperonymes jusqu'à deux niveaux.
- `Σ(w, c)` : synsets de catégorie `c` ayant un lemme **égal à `w` en casse exacte** (après normalisation de `_`, des espaces et de NFC). `Σ~(w, c)` : synsets atteints **seulement** par la clé repliée de K.
- **Appui** : le triplet `a = (e, t, σ)` avec `σ ∈ Σ(w, c) ∪ Σ~(w, c)` ; c'est ce que produit aujourd'hui `alignements_dbnary/4`.
- **Couple** : `(lemme fr, σ)` ; les appuis d'un couple viennent de DBnary (≥ 0), de WOLF (≤ 1), de toute autre source.

### 3.3 Normalisation et filtres formels

| Id | Règle | Effet |
|---|---|---|
| N1 | Normaliser NFC ; `_` et espaces équivalents ; retirer les parenthèses explicatives des formes DBnary et les articles ou « to » initiaux **après mesure** de leur fréquence | formes comparables |
| N2 | Catégorie : `c(e)` = `c(σ)` (noun, verb, adjective, adverb) ; une traduction dont la forme est une locution descriptive sans lemme WordNet n'a pas d'appui (rien à classer) | appui impossible plutôt que faux |
| N3 | **Casse exacte** : si `Σ(w, c) ≠ ∅`, tout `σ ∈ Σ~ \ Σ` est un appui candidat de classe `refute(casse)` | « Stone » écarté pour « stone » |
| N4 | Si `Σ(w, c) = ∅` et `Σ~(w, c) ≠ ∅`, les appuis par pliage de casse sont `incertain(casse_seule)` | ni retirés, ni corroborés |

Le motif « autre_casse » de P2b donne la vérification de N3 (et sa règle inverse : mot anglais à majuscule, synset en minuscules).

### 3.4 Signaux

| Id | Définition | Source | Famille | Statut | Couverture (indicative) |
|---|---|---|---|---|---|
| S1 | monosémie exacte : `|Σ(w, c)| = 1` | WordNet | M | stable | forte (la règle O2) |
| S2 | convergence de traductions : `n2(σ) = |Λ(σ) ∩ W(e, s)|` en formes distinctes (sens `s` si connu, sinon entrée) ; `n2 ≥ 2` = convergence | DBnary + WordNet | T | stable | au plus 25 % des entrées (§ 1.3) ; synsets à ≥ 2 lemmes seulement |
| S3 | glose traduite : les mots pleins de `g(t)` traduits en anglais par DBnary quand cette traduction est unique, formant `G_en` ; `n3(σ) = |Λ(σ) ∩ G_en|` (voir « roche » → *rock*) | DBnary | T' | **expérimental F-17** | ≤ 25 % des traductions |
| S4 | accord de sens : `L(t) ≠ ∅` ; restreint `W(e, s)` et sert aux règles R-F3 | DBnary enhancement | D | **expérimental F-17** | 25,3 % |
| S5 | recouvrement de définitions : `B_en(s)` (mots pleins de `D(s)` traduits par le lexique bilingue interne) contre `B(σ) = Λ(σ) ∪ γ(σ) ∪ H(σ)` ; indice de Tversky rationnel, `α` petit comme en R1 ; marge entre le meilleur et le suivant | DBnary + WordNet | D | stable (prototype B) | 100 % des entrées avec définitions lues, précision modérée |
| S6 | structure : `H(σ)` contient un lemme qui traduit un hyperonyme de `s` (relations lexicales DBnary, à lire) | DBnary + WordNet | R | stable, **à importer** | faible (relations hors extraction aujourd'hui) |
| S7 | accord WOLF : `(lemme fr, σ)` est un lien WOLF | WOLF | W | stable | selon WOLF |
| S8 | accord WoNeF (sélecteurs fiables seulement : monosémie, unicité, Levenshtein) | WoNeF | N | optionnel (licence discordante) | selon WoNeF |
| S9 | consultation inverse par l'édition anglaise de DBnary (prototype C) | DBnary en | E | stable (prototype C) | à mesurer |
| S10 | rang et fréquence du sens (numéro dans le lemme WordNet, `cntlist`) | WordNet | — | **préférence**, jamais preuve | — |

**Familles.** Deux signaux comptent comme deux familles seulement si l'accord d'un second sur les erreurs du premier est faible : on réutilise le rapport « part des erreurs de A reprises par B » / « part des corrects de A repris par B » de `MESURE_RESSOURCES_LEXICALES.md` § 7.1. Valeurs actuelles : WOLF ↔ DBnary filtré 0,10 (indépendants) ; WOLF ↔ DBnary brut 0,64 (**non** indépendants) ; AAT pivot ↔ DBnary brut 0,76. La table des familles de O3 se recalcule sur les unités P2b avant tout seuil.

### 3.5 Règles de classe d'un appui (ordre d'évaluation fixe)

**Classe `refute`** : un certificat parmi

| Id | Prémisses (toutes positives) | Raison |
|---|---|---|
| R-F1 | N3 : `w` est une chaîne de DBnary, `Σ(w, c) ≠ ∅`, `σ ∈ Σ~ \ Σ` | `casse` |
| R-F2 | `c(e) ≠ c(σ)` pour une entrée de catégorie déclarée par DBnary et un synset de catégorie WordNet | `categorie` |
| R-F3 | `L(t) ≠ ∅` ; `σ` a `n2 ≥ 2` ou `S5` fort **pour un sens `s'` ∉ L(t)** et `S5 = 0` pour tout sens de `L(t)` | `sens_source_autre` (**expérimental F-17**) |

**Classe `corrobore`** : toutes les conditions suivantes

1. aucun certificat `refute` ;
2. au moins **deux familles indépendantes** parmi {T (S2), D (S5, avec S4 s'il est qualifié), R (S6), W (S7), E (S9), N (S8)} appuient `σ` ;
3. aucun autre candidat de `Σ(w, c)` n'est appuyé par au moins deux familles de plus que `σ` ;
4. aucune famille n'a un signal **contraire** (un autre synset de la même entrée strictement mieux appuyé sur le même sens source).

**Classe `incertain`** : le reste, avec une raison parmi :

| Raison | Condition |
|---|---|
| `sans_signal` | aucun signal S1 à S9 |
| `signal_unique` | une seule famille |
| `ambigu` | plusieurs candidats à égalité de familles pour la même traduction |
| `sens_source_inconnu` | `L(t) = ∅` et le seul signal est au niveau de l'entrée |
| `casse_seule` | N4 |
| `conflit` | deux familles se contredisent |
| `lacune_cible` | aucun candidat dans WordNet pour `w` (silence de WordNet : jamais `refute`) |

**Le « démontré ».** Un `corrobore` ou un `refute` est « démontré » seulement **par rapport à une règle versionnée** (§ 3.8) dont la précision est mesurée (§ 4). Sa précision doit être publiée avec son intervalle (borne de Wilson ; pour zéro erreur, il faut au moins 59 unités pour une borne supérieure de 5 %). Tant que la propriétaire n'a pas défini le seuil (Q1), le rapport emploie `corrobore` et `refute`, jamais « démontré ».

### 3.6 Agrégation au couple

Soit `C = (l, σ)` avec l'ensemble `A(C)` de ses appuis (DBnary, WOLF).

| Classe du couple | Condition |
|---|---|
| `couple_corrobore` | au moins un appui `corrobore`, ou un lien WOLF avec au moins une famille indépendante |
| `couple_non_soutenu` | tous les appuis DBnary sont `refute`, et il n'y a pas de lien WOLF ni d'autre source |
| `couple_incertain` | le reste |

**`couple_non_soutenu` n'est pas « le couple est faux ».** Aucun fait ne démontre qu'un lemme *n'a pas* un sens : seulement qu'aucun appui ne le fonde et que le seul appui présent est réfuté. Les liens WOLF seuls (49,5 % de faux dans P1) restent `couple_incertain` quand aucune famille DBnary ne les corrobore et qu'aucun appui n'est réfuté. Une extension de O3 à ces liens est une décision (Q9).

### 3.7 Politique de rétention (décision, § 6 Q7)

Options pour ce que K garde, sans qu'aucune règle ne retire une ressource entière (décision du 14/12) :

- **R1.** Tout garder ; la classe sert de rang dans la préférence (cas O1 amélioré).
- **R2.** Garder `couple_corrobore` et `couple_incertain` avec rang ; mettre `couple_non_soutenu` hors du calcul des hypothèses, en l'enregistrant dans le certificat (jamais effacé).
- **R3.** Ne garder que `couple_corrobore` et les liens WOLF corroborés ; le reste est ouvert (un sens `ouvert(Id)` de K).

La mesure donne les trois politiques sur les mêmes données (§ 4.2).

### 3.8 Provenance et format du certificat

Un fait de classe sous la forme d'un terme K (nom de relation proposé : `classe_alignement/6`) :

```
classe_alignement(IdAlignement, Classe, Raison, Certificat, Regle, Version)
Certificat = [ p(Ressource, VersionRessource, IdOrigine, Role) , ... ]   % chaque prémisse citée
Role ∈ { traduction, glose, sens, definition, lemme_wordnet, lien_wolf, ... }
Regle = o3(r_f1_casse | r_a_deux_familles | ...)    Version = « o3_0_1 »
```

Ajouts exigés dans le manifeste de K : version de la règle, empreinte du fichier de seuils, empreintes des intermédiaires triés (comme `index/4` pour DBnary), couche de licence. Les seuils sont dans un fichier séparé et empreint, jamais dans le code.

### 3.9 Déterminisme, complexité, Prolog

- **Langage.** Prolog (par défaut, `docs/ARCHITECTURE_LANGAGES.md`). L'évaluation (mesure, jugements) reste dans `outils/` en Python, **justifiée par l'indépendance de l'oracle** : le code qui classe et le code qui mesure ne doivent pas être le même. L'exploration du prototype C est en Python (justification : expérimentation, § 5).
- **Structures.** Index WordNet (lemme exact → synsets, lemme replié → synsets), `Σ` et `Σ~` ; index des traductions par entrée ; lexique bilingue fr → en (traductions uniques) ; tous tenus comme faits triés ou `assoc`. Le flux reste obligatoire pour DBnary (`SPECIFICATION_K.md` § 8.5) : le prototype B demande une passe de lecture des définitions et des glosses, par jointure sur fichiers triés.
- **Arithmétique.** Tversky en rationnels (entiers de GMP) ou entiers mis à l'échelle ; aucun flottant dans une décision.
- **Départage.** Par identifiant de synset, dans l'ordre alphabétique des offsets.
- **Mémoire.** WordNet noms + verbes + adjectifs : quelques centaines de milliers de faits. DBnary français : traité en flux, comme `importer_dbnary.pl`.

---

## 4. Mesure

### 4.1 Populations et cibles (bilan ; fichiers non relus)

| Banc | Unité | Étiquette | Ce qu'il mesure pour O3 |
|---|---|---|---|
| **P1** (915 couples, 11 strates, pondérations par strate) | couple (lemme fr, synset) | oui / non / indécidable ; motif | précision des couples, omissions, par strate de source et de polysémie |
| **P2a** (687 unités) | (couple, mot anglais) | la traduction rend-elle un sens du mot ? | justesse de la traduction (côté source) |
| **P2b** (613 unités, adjudication en cours) | (couple, mot anglais) | ce synset est-il le sens traduit ? ; motifs `autre_sens_du_mot_anglais`, `sens_voisin`, `autre_casse` | **côté cible : l'étalon naturel de O3** ; calibrage de `refute(casse)` |
| **152 éléments E1/E2** | appui d'un code | sens que le mot n'a pas / sens réel hors contexte / correct | omissions et éliminations comparables à O2 (48 éliminés pour 5 perdus) |
| **X7.1** (200 codes) | appui de preuve | E1/E2/correct | effet sur les appuis réels |
| **Codage libre c5** (100 couples par langue) | (texte, code) | juste / faux | précision du codage libre : 4,5 % fr, 10,3 % en |

Ces bancs ne sont ni les références scellées ni le jeu indépendant, mais ils sont connus de l'équipe : je les traite comme des bancs de développement. Une affirmation sur O3 exige un échantillon neuf (§ 4.3, point 7).

### 4.2 Métriques (comparables à O1 et O2)

| Id | Définition | Valeurs de référence (bilan) |
|---|---|---|
| **M1** précision des couples lexicaux | part pondérée de couples **faux** (P1 = non) parmi les couples retenus par la politique R1, R2 ou R3 ; avec intervalle par grappes (lemme) ; par strate source (D seul, W seul, DW), par polysémie du pivot, par catégorie | K : 56,6 % ; D seul 81,6 % ; W seul 49,5 % ; DW 28,3 % ; pivot à un synset 36,6 % |
| **M1b** précision des classes | `corrobore` : part de vrais ; `refute` : part de faux, avec borne de Wilson ; table classe × étiquette P2b et P1 | à produire |
| **M2** couverture lexicale | part des lemmes (types et occurrences) du vocabulaire de mesure avec **au moins un sens retenu** ; par catégorie et par lot de familles A/B (`MESURE_RESSOURCES_LEXICALES.md` § 9) ; **couverture du sens utile** quand un banc de contexte existe | O2 : 4,2 % de lemmes sans sens |
| **M3** omissions | part pondérée des couples **vrais** (P1 = oui) qui ne sont pas retenus ; et, sur les 152 éléments, le nombre de E1 = oui perdus | O2 : 5 E1 = oui perdus pour 48 E1 = non écartés |
| **M4** effet sur les appuis réels | sur les appuis X7.1 et sur les 152 éléments : part des appuis E1 ≠ oui classés `refute` ou `incertain`, part des appuis corrects classés `corrobore` | O2 ; retirer D seul : 60 % [49 ; 70] des E1 = non écartés, 49,7 % des couples nominaux retirés |
| **M5** précision du codage libre | rejouer c5 avec le nouveau K selon le protocole du 14/12 ; **sur les mêmes couples** quand ils sont encore émis (appariement), plus les codes disparus ou apparus | 4,5 % fr [0,1 ; 8,9], 10,3 % en [4,4 ; 16,2] |
| **M6** coût et reproductibilité | temps, pic de mémoire, empreinte identique à deux exécutions | spécification K : 150 s et 315 Mo pour le flux ontolex seul |

**Lecture obligatoire.** Une politique plus sévère améliore M1 mécaniquement : M1, M2 et M3 se donnent **ensemble**, sous forme de courbe précision/couverture (une politique est comparée aux autres à couverture égale), jamais séparément. Les écarts de M5 sont très probablement inférieurs à la largeur des intervalles (± 8 points) : M5 ne conclura que par appariement ou par un échantillon plus grand.

### 4.3 Protocole contre le sur-ajustement

1. **Pré-enregistrement.** La règle (§ 3), les définitions de M1 à M6 et les seuils candidats sont figés dans un fichier daté et empreint **avant** de calculer un score sur le banc d'évaluation.
2. **Découpage par lemme.** Chaque lemme français est affecté à `calibrage` ou `evaluation` par un hachage fixe de sa clé de recherche (mi-mi). Aucun lemme n'est dans les deux. Les seuils se règlent sur `calibrage` seulement.
3. **Familles.** Une correction conçue sur le lot A est évaluée sur le lot B et réciproquement (`MESURE_RESSOURCES_LEXICALES.md` § 9).
4. **Aucune modification de l'oracle ni de P1/P2 d'après la sortie du moteur.** Les désaccords entre O3 et un jugement se rapportent, ils ne corrigent pas le jugement.
5. **Mesures défavorables conservées**, y compris les classes dont la précision est insuffisante.
6. **Qualification de S3/S4 (F-17).** Annoter environ 150 traductions glosées (double annotation aveugle, κ rapporté, adjudication) : « le sens rattaché par DBnary est-il le bon ? ». Sans cela S3/S4 ne comptent pas comme famille. Une lecture stricte de l'indication, qui fait passer 15 éléments de P2b de oui à non (F-17), donne déjà un indice de fragilité.
7. **Échantillon neuf avant toute conclusion publique** : nouveau tirage (autre graine, lemmes hors `calibrage`) ; annotation par un code et par une consigne gelés.
8. **Justesse.** Les annotateurs sont des agents d'un même modèle (bilan D-6) : une contre-annotation humaine d'un sous-échantillon est la seule façon de borner la justesse (Q8).

### 4.4 Tableau de comparaison à remplir

| | M1 faux % | M2 lemmes sans sens | M3 vrais perdus | M4 (E1 écartés / E1 = oui perdus) | M5 codage libre fr/en | M6 |
|---|---|---|---|---|---|---|
| K actuel | 56,6 | — | 0 | 0 / 0 | 4,5 / 10,3 | — |
| O1 (classement par classe de preuve, aucun retrait) | = K (rang seul : précision en tête de classement à mesurer) | = K | 0 | 0 / 0 | à mesurer | — |
| O2 (pivot monosémique pour D seul) | à mesurer | 4,2 % | à mesurer | 48 / 5 | à mesurer | — |
| O3-A | à produire | à produire | à produire | à produire | à produire | à produire |
| O3-B | idem | | | | | |
| O3-C | idem | | | | | |

### 4.5 Effectifs

- P1 : 915 couples en 11 strates. Pour une borne supérieure de 5 % avec zéro erreur, il faut 59 unités. `refute` : sur P2b, la sous-population `autre_casse` est petite (8 motifs « autre_casse contre autre_sens » cités en D-5) : la règle R-F1 aura peu d'unités ; prévoir un échantillon neuf **ciblé** (tirage sur les clés WordNet à casses multiples, 1 221 noms) plutôt que d'attendre qu'il apparaisse.
- Intervalles : par grappes sur le lemme (D-7 : estimateur conforme, couverture simulée 94,1 % pour 95 %) ; pour comparer deux politiques sur les mêmes couples, test apparié (McNemar), comme R4.

### 4.6 Limites

- Les bancs ne sont pas un échantillon de K (bilan : « aucune précision de K n'est démontrée » pour les 152 éléments) ; P1 l'est, par strates.
- Seule la précision et l'omission **sur les couples de K** sont mesurées. Les couples absents de K (silences de toutes les ressources, `MESURE_RESSOURCES_LEXICALES.md` § 6.3) ne sont pas évalués : O3 ne crée rien, il classe.
- `sens_voisin` : P1/P2 le rangent en « non ». O3 sera pénalisé sur les synsets très voisins de WordNet. La relation de voisinage de l'étalon ELEXIS (Ahmadi et al.) permet de **rapporter** `sens_voisin` à part, sans changer l'étalon.

---

## 5. Prototypes, dans l'ordre

### A. Filtres formels + convergence + monosémie exacte (sans glose)

- **Idée.** Corriger ce que le code montre déjà : pliage de casse, sens source ignoré, monosémie évaluée sur des clés repliées.
- **Entrées.** Celles de K aujourd'hui : traductions DBnary (avec `sens-Ss` s'il existe), WordNet, WOLF. Aucune ressource nouvelle.
- **Règles.** N1–N4, R-F1, R-F2 ; signaux S1, S2, S7 ; `corrobore` = S2 + S7 (famille T + famille W, dont l'indépendance est à vérifier : rapport 0,10 sur DBnary filtré), ou S2 niveau sens + S1 ; sinon `incertain`.
- **Étape 0 (instrumentation, sans classe).** Pour chaque unité de P2b et chaque couple de P1 : disponibilité de chaque signal (S1, S2 niveau entrée et niveau sens, lien de sens, WOLF) ; distribution du nombre de formes ; part de synsets à lemme unique. Cela fixe les plafonds de couverture avant tout seuil.
- **Sortie.** `classe_alignement/6` par appui ; agrégation par couple ; tableau M1 à M6 pour R1, R2, R3.
- **Langage.** Prolog ; l'évaluation en Python (`outils/`).
- **Critères d'arrêt.** Succès : `refute(casse)` ≥ 95 % de précision (borne de Wilson) sur l'échantillon ciblé, et M3 ≤ 2 points. Échec : `corrobore` sans meilleure précision que S1 seul (O2) à couverture égale.
- **Risques.** (i) La convergence ne concerne qu'une minorité d'entrées ; (ii) 51 % des synsets nominaux n'ont qu'un lemme ; (iii) les homonymes de casse sont peu nombreux en type (1 221 clés) mais fréquents en usage : à mesurer sur P2b.
- **Coût.** Le plus bas.

### B. Recouvrement de définitions translingue par lexique interne (F-17 expérimental)

- **Idée.** Aligner chaque sens français sur les synsets candidats de ses traductions par recouvrement flou entre ses mots traduits et le texte du synset, dans la ligne de R1 et R3 mais **sans traduction automatique**.
- **Entrées nouvelles.** Les définitions des sens français (`skos:definition`, aujourd'hui hors extraction), les glosses (`dbnary:gloss` : texte et rang). **Le lexique bilingue interne** : traductions fr → en uniques de DBnary (une seule forme anglaise, ou lien de sens), restreint aux mots pleins.
- **Règles.** S3, S4, S5 ; R-F3 ; `corrobore` si deux familles (T ou T', D, R, W).
- **Ablation obligatoire.** (B0) sans S3/S4 ; (B1) avec S3 seul ; (B2) avec S3 et S4. Les trois résultats sont rapportés (F-17). Qualification de S3/S4 sur 150 traductions glosées (§ 4.3, point 6).
- **Langage.** Prolog ; exploration éventuelle des paramètres de Tversky (α, β, δ) en Python (expérimentation), puis portage ; seuils en fichier.
- **Critères d'arrêt.** Succès : gain de précision de `corrobore` par rapport à A à couverture égale, intervalle disjoint ; S4 qualifié ≥ seuil décidé. Échec : S5 sans valeur ajoutée sur les entrées à une seule traduction (75 %).
- **Risques.** Faux positifs par recouvrement lexical (« salamandre » : « esprit du feu » et *fire iron*) ; qualité du lexique bilingue (72 appuis sur 284 viennent déjà de la traduction elle-même) ; coût de l'importation des définitions (mémoire : DBnary fr 5,2 Go chargé entier ; le flux par jointure s'impose).
- **Coût.** Moyen : extension de l'importeur DBnary, nouveau module.

### C. Seconde route par l'édition anglaise de DBnary (consultation inverse)

- **Idée.** Aligner les sens du Wiktionnaire anglais sur les synsets (à la manière de R8, avec les définitions anglaises et les traductions en → fr déjà glosées), puis composer : le lemme `l` est soutenu par `σ` si une entrée anglaise `w` a un sens aligné sur `σ` et que la liste de traductions françaises de ce sens contient `l`. C'est la **consultation inverse** de Tanaka et Umemura, au niveau du sens, avec une édition **indépendante** de l'édition française (éditeurs distincts).
- **Entrées nouvelles.** DBnary anglais (CC BY-SA 4.0, 221 Mo en Turtle selon la mesure du 28/11). **Décision requise (Q4)** : c'est une ressource nouvelle (O5/O6). Contrainte connue : SWI-Prolog échoue vers 11 Go si l'on charge DBnary français et anglais ensemble (`SPECIFICATION_K.md` § 8.5) : le traitement en flux et en deux passes est obligatoire.
- **Étapes.** C0 : explorer en Python (justification : expérimentation, indépendance du protocole d'étude) sur 300 lemmes français, avec alignement WordNet–Wiktionnaire anglais par recouvrement de lemmes et de définitions (R4 et R8) ; mesurer précision, couverture et recouvrement avec A. C1 : si la précision de `E` dépasse celle de `D` et que son recouvrement avec les erreurs de A est faible (rapport ≤ 0,25), portage en Prolog avec artefact précalculé et empreint.
- **Critères d'arrêt.** Succès : famille E indépendante de T et W (rapport mesuré) et précision `E` ≥ celle de `T`. Échec : couverture trop faible (R8 n'a de traductions que pour environ 26 % des définitions anglaises).
- **Risques.** Licence et empreinte ; l'alignement anglais plafonne à environ 0,67 de précision (R4, R6) ; la qualité des listes de traductions « en → fr » du Wiktionnaire anglais est inconnue pour notre vocabulaire (non mesurée).
- **Coût.** Le plus élevé ; dépend de Q4.

**Pourquoi cet ordre.** A est la seule étape sans décision ni ressource nouvelle, et mesure ce que la casse, le sens source et la convergence peuvent corriger à eux seuls. B ajoute le signal le plus discuté (F-17) en ablation, et exige l'extension de l'importeur. C n'a de sens que si A et B laissent une part importante d'appuis `incertain`, et il dépend d'une décision de ressources.

---

## 6. Questions pour la propriétaire (formulées avec leurs options)

**Q1. Que veut dire « faux démontré » pour une règle automatique ?** `SPECIFICATION_K.md` § 11.2 réserve `rejeté` à une relecture humaine nommée.
- (a) Les classes automatiques s'appellent `corrobore` et `refute`, et « démontré » est réservé à l'attesté humain. *Recommandation.*
- (b) « Démontré » = dérivé par une règle versionnée dont la précision mesurée (borne de Wilson) dépasse un seuil que vous fixez (par exemple 95 %). L'étiquette est relative à la règle.
- (c) Aucun automatisme n'est « démontré » ; les classes sont des rangs de confiance.
- *Conséquence.* Le choix décide si `refute` peut sortir un appui du calcul des hypothèses ou seulement le rétrograder.

**Q2. Le statut K des classes.** (a) Les classes restent des qualifications de preuve d'un fait `proposee` (aucune nouvelle valeur de statut). (b) Une nouvelle valeur `contredit_par_regle`, distincte de `rejeté` (humain). *Recommandation : (a).*

**Q3. Les gloses et les liens de sens de DBnary (F-17).** (a) Signal strictement expérimental, jamais compté comme famille indépendante tant que la qualification (~150 traductions) n'a pas été faite. *Recommandation.* (b) Autorisé comme famille dès maintenant, sous ablation. (c) Écarté de O3.

**Q4. DBnary anglais (prototype C).** (a) Le prototype C est exploré hors K, sur un échantillon, pour mesurer l'intérêt avant toute décision. *Recommandation.* (b) Autorisé comme ressource de K après étude de licence et de mémoire. (c) Non.

**Q5. Le wordnet français dérivé du Wiktionnaire d'OMW** (20 449 synsets, 27 150 sens ; Bond et Foster 2013). (a) Étudier licence et origine du fichier avant tout usage (O5/O6). *Recommandation.* (b) Ne pas l'employer.

**Q6. Artefacts calculés hors ligne.** Faut-il admettre un artefact figé issu d'un modèle ouvert (poids, version, empreinte, licence), sans LLM à l'exécution ? (a) Non pour O3. *Recommandation : non dans cette étape ; les encodeurs ne donnent que F1 ≈ 0,6 (R2).* (b) Oui, en ablation seulement. (c) Oui, comme signal.

**Q7. Politique de rétention.** R1, R2 ou R3 (§ 3.7). Elle règle la précision contre la couverture. *Recommandation : mesurer les trois ; ne choisir qu'après la courbe.*

**Q8. Justesse des jugements.** Une contre-annotation humaine d'un sous-échantillon (par exemple 150 couples : P1 et unités `refute`) pour borner la justesse des classes. (a) Oui. (b) Non, avec la limite déclarée. *Recommandation : (a) pour les classes `refute` avant qu'elles ne retirent quoi que ce soit.*

**Q9. Portée sur WOLF.** O3 s'applique-t-il aux liens WOLF seuls (49,5 % faux), en les croisant avec les signaux de DBnary ? (a) Oui, en classement. (b) Oui, en classement et en réfutation. (c) Non, DBnary seulement. *Recommandation : (a) dans un second temps.*

**Q10. Catégories.** Noms d'abord (le transformateur ne retient que les noms), ou verbes et adjectifs dès le premier prototype (O7) ? Les verbes ont 18,5 synsets par lemme employé en moyenne pondérée par les occurrences (`ETUDE_RESSOURCES_LEXICALES.md` § 2.3), et WOLF seul n'a aucun critère de support. *Recommandation : noms pour A, verbes et adjectifs pour B.*

---

## 7. Références

Les numéros R1 à R11 renvoient au § 2.2. Les textes de R1 à R9 sont conservés dans `/home/user/donnees/ressources/o3_articles_20261215/` (MANIFESTE et empreintes), extraits dans `/home/user/donnees/etudes/o3_alignement_sens/texte_articles/`.

| Id | Référence complète | Lien | Vérification |
|---|---|---|---|
| R1 | Tchechmedjiev, A., Sérasset, G., Goulian, J., Schwab, D. (2014). Attaching Translations to Proper Lexical Senses in DBnary. 3rd Workshop on Linked Data in Linguistics, Reykjavik, pp. 5–12. | https://hal.science/hal-00990870 | lu |
| R2 | Sérasset, G. (2025). Towards Sense to Sense Linking across DBnary Languages. LDK 2025, Naples, pp. 318–327. | https://aclanthology.org/2025.ldk-1.32 | lu |
| R3 | Meyer, C. M., Gurevych, I. (2012). To Exhibit is not to Loiter: A Multilingual, Sense-Disambiguated Wiktionary for Measuring Verb Similarity. COLING 2012, Mumbai, pp. 1763–1780. | https://aclanthology.org/C12-1108/ | lu (§ 3) |
| R4 | Meyer, C. M., Gurevych, I. (2011). What Psycholinguists Know About Chemistry: Aligning Wiktionary and WordNet for Increased Domain Coverage. IJCNLP 2011, Chiang Mai, pp. 883–892. | https://aclanthology.org/I11-1099/ | lu |
| R5 | Matuschek, M., Gurevych, I. (2013). Dijkstra-WSA: A Graph-Based Approach to Word Sense Alignment. TACL 1:151–164. doi 10.1162/tacl_a_00217 | https://aclanthology.org/Q13-1013/ | lu en partie |
| R6 | Pilehvar, M. T., Navigli, R. (2014). A Robust Approach to Aligning Heterogeneous Lexical Resources. ACL 2014, Baltimore, pp. 468–478. | https://aclanthology.org/P14-1044/ | tableaux lus |
| R7 | Miller, T., Gurevych, I. (2014). WordNet–Wikipedia–Wiktionary: Construction of a Three-way Alignment. LREC 2014, Reykjavik, pp. 2094–2100. Données : Zenodo 5167591 (CC BY 4.0). | https://aclanthology.org/L14-1345/ ; https://zenodo.org/records/5167591 | extrait + Zenodo |
| R8 | Bond, F., Foster, R. (2013). Linking and Extending an Open Multilingual Wordnet. ACL 2013, Sofia, pp. 1352–1362. | https://aclanthology.org/P13-1133/ | lu |
| R9a | Sagot, B., Fišer, D. (2008). Building a free French wordnet from multilingual resources. OntoLex 2008 (LREC), Marrakech. | https://hal.science/inria-00614708 | extrait |
| R9b | Sagot, B., Fišer, D. (2012). Cleaning noisy wordnets. LREC 2012, Istanbul, pp. 3468–3472. | https://aclanthology.org/L12-1666/ | lu |
| R9c | Hanoka, V., Sagot, B. (2012). Wordnet creation and extension made simple: A multilingual lexicon-based approach using wiki resources. LREC 2012, pp. 3473–3478. | https://aclanthology.org/L12-1669/ | lu |
| R10 | Pradet, Q., de Chalendar, G., Baguenier Desormeaux, J. (2014). WoNeF, an improved, expanded and evaluated automatic French translation of WordNet. GWC 2014. | https://aclanthology.org/W14-0105 | lu (et `ETUDE_RESSOURCES_LEXICALES.md`) |
| R11a | de Melo, G., Weikum, G. (2009). Towards a universal wordnet by learning from combined evidence. CIKM 2009, pp. 513–522. doi 10.1145/1645953.1646020 | https://doi.org/10.1145/1645953.1646020 | extrait |
| R11b | Mausam, Soderland, S., Etzioni, O., Weld, D., Skinner, M., Bilmes, J. (2009). Compiling a Massive, Multilingual Dictionary via Probabilistic Inference. ACL-IJCNLP 2009, pp. 262–270. | https://aclanthology.org/P09-1030/ | extrait |
| R11c | Tanaka, K., Umemura, K. (1994). Construction of a Bilingual Dictionary Intermediated by a Third Language. COLING 1994. | https://aclanthology.org/C94-1048/ | parcouru |
| R11d | Navigli, R., Ponzetto, S. P. (2012). BabelNet: The automatic construction, evaluation and application of a wide-coverage multilingual semantic network. Artificial Intelligence 193:217–250. doi 10.1016/j.artint.2012.07.001 | https://doi.org/10.1016/j.artint.2012.07.001 | extrait |
| R11e | Segonne, V., Candito, M., Crabbé, B. (2019). Using Wiktionary as a resource for WSD: the case of French verbs. IWCS 2019 (W19-0422). | https://aclanthology.org/W19-0422/ | extrait |
| R11f | Ahmadi, S., McCrae, J. P. et al. (2020). A Multilingual Evaluation Dataset for Monolingual Word Sense Alignment. LREC 2020, pp. 3232–3242. | https://aclanthology.org/2020.lrec-1.395 | extrait |
| R11g | Sérasset, G. (2015). DBnary: Wiktionary as a Lemon-based multilingual lexical resource in RDF. Semantic Web 6(4):355–361. doi 10.3233/SW-140147 | https://journals.sagepub.com/doi/10.3233/SW-140147 | extrait |
| L1 | DBnary, page « about » : données CC BY-SA 4.0, extracteurs MIT. | https://kaiko.getalp.org/about-dbnary/ | lu |
| L2 | Wiktionnaire, modèle `trad-début` : paramètre 1 = libellé du sens, paramètre 2 = numéro de définition. | https://fr.wiktionary.org/wiki/Mod%C3%A8le:trad-d%C3%A9but | lu |
| L3 | `omw-data/index.toml` (paquets OMW ; WOLF CeCILL-C ; pas de paquet Wiktionnaire déclaré). | https://raw.githubusercontent.com/omwn/omw-data/main/index.toml | lu |
| L4 | Dataset Wiktionary–WordNet de Meyer et Gurevych (2011), licence CC BY-SA 4.0. | https://b2find.eudat.eu/dataset/50fbf0ed-119a-59af-97ca-3d179c023d16 | extrait |

**Références non vérifiées ou non retrouvées.** Je n'ai pas trouvé de source publiée pour (i) la précision des couples français dérivés du Wiktionnaire dans OMW, (ii) la licence du fichier OMW français issu du Wiktionnaire, (iii) une correspondance entre les identifiants de sens de Miller et Gurevych (2014) et ceux de DBnary, (iv) une évaluation de la désambiguïsation DBnary sur les traductions fr → en non glosées. Ces points sont à traiter comme inconnus.

---

## Annexe A. Reproductibilité

Dossier : `/home/user/donnees/etudes/o3_alignement_sens/`.
- `scripts/wn_stats.py` : `python3 -I scripts/wn_stats.py /home/user/donnees/WordNet-3.0/dict > wn_stats.json`. Lit `data.noun`, `data.verb`, `data.adj`, `data.adv` ; compte les synsets, les synsets à plusieurs lemmes, les clés repliées à casses multiples.
- `scripts/requetes_sparql.sh` : cinq requêtes (Q1 à Q5) sur `http://kaiko.getalp.org/sparql`. **Le résultat dépend du dump servi** (`20261201` le 15/12/2026) : relancer à une autre date donne d'autres comptes.
- `scripts/manifeste.py` et `urls_articles.tsv` : écriture du MANIFESTE des articles téléchargés (SHA-256 de chaque PDF).
- Ressources téléchargées : `/home/user/donnees/ressources/o3_articles_20261215/` (14 PDF, environ 6 Mo, avec `MANIFESTE.json`) et `/home/user/donnees/ressources/o3_omw_index_20261215/index.toml` (SHA-256 `3e08c2c11d2b1ced…`). Aucune ressource lourde (pas de dump DBnary, pas de wordnet) n'a été téléchargée.
- PDF lus uniquement avec `pdftotext` (texte, pas d'exécution) ; aucun script n'a été lancé depuis un dossier de ressources.

## Annexe B. Points d'incertitude et d'escalade éventuelle

- **Q1 est une décision conceptuelle** : je n'ai pas implémenté d'automatisme d'écartement. Rien ne bloque l'étude.
- **Écart non expliqué** entre la précision publiée de WOLF (86 %, Sagot et Fišer 2012 ; 87 % dans Hanoka et Sagot sur leur échantillon) et nos 40,4 % de liens faux. Unités et populations diffèrent. Il faudra le rapporter sans le trancher.
- **Données absentes de la session** : `lexicalisation_fr_1412/` et les campagnes P1/P2 n'étaient pas accessibles. Les définitions exactes de E1/E2 et des 152 éléments sont celles du bilan ; avant le prototype A, relire `ETUDE.md` et `REGLE_ATTRIBUTION.md`.
- **Hypothèses non vérifiées dans mon raisonnement.** (i) Que les 25 % de traductions glosées recoupent les appuis D de K dans les mêmes proportions que l'ensemble. (ii) Que le motif `autre_casse` de P2b recouvre le cas « Stone » (6 synsets à majuscule pour *stone*) plutôt que d'autres cas. (iii) Que les liens de sens de l'enhancement du dump local (11/2026) ont la même couverture que ceux du point d'accès.
