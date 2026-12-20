# Précision du codage libre, campagne du 19/12 : résultats

Protocole : `CAMPAGNE_C5_1912.md` (fixé avant tirage, commit 3ad6bf3). Données et scripts : branche `donnees/banc-graphes`,
dossier `campagnes_1912/c5_ablations/` (archivage au § 8). Bancs de développement seulement ; ni référence scellée ni jeu
indépendant ouverts. Les annotateurs sont des agents ; la contre-annotation humaine est préparée, non réalisée.

## 0. Rectificatif du 20/12 : intervalles

Les intervalles publiés ci-dessous (bootstrap par texte) **sont trop étroits et ne doivent plus être cités comme
intervalles à 95 %.** La mesure v2 (`campagnes_2012/c5_suivante/mesure_v2/`, `RESULTATS_V2.md`, protocole
`PROTOCOLE_C5_SUIVANTE_RAPPEL.md`) a validé les méthodes par simulation : bootstrap, Beta de Jeffreys (couverture
minimale 42,6 %), Korn-Graubard (62,5 %) et Wilson à taille effective (60,5 %) échouent. Cause : en français, la strate
« commun S2 » porte 72 % des couples (51 195) pour 20 couples tirés, tous faux ; aucune estimation de variance ne voit ce
qui n'est pas tiré. C'est un défaut du plan d'échantillonnage du 19/12, pas des estimateurs ponctuels.

- **Seul intervalle validé** : Clopper-Pearson simultané par strate (Bonferroni), garanti par construction (couverture
  simulée ≥ 99,9 %), étendu aux indécidables. Il est large :
  - E0 : fr 1,3 % **[0,3 ; 33,0]**, en 7,9 % **[1,6 ; 37,2]** ;
  - E7 : fr 1,4 % **[0,4 ; 33,2]**, en 8,1 % **[1,6 ; 38,4]** ;
  - A-c (fr) : 46,8 % **[17,2 ; 78,9]** ;
  - A-pref (en) : 26,7 % **[7,0 ; 59,9]**.
- **Ce qui reste établi** : les estimations ponctuelles (Horvitz-Thompson, inchangées) ; l'identité des ensembles de
  couples entre états (§ 4), qui est un dénombrement exact et non une estimation : les transitions sans couple changé
  n'ont aucun effet, sans incertitude.
- **Ce qui ne l'est plus** :
  - « les filtres gardent tous les justes » : la proportion de justes gardés par A-c en français vaut 1,00, avec un
    intervalle validé de [0,16 ; 1,00] ; aucune absence de perte n'est démontrée ;
  - tout écart de niveau entre la précision du 14/12 et celle du 19/12.
- **Pour la campagne suivante** : un plan qui donne un intervalle utile, calculé par `allouer_echantillon.py`.

## 1. Résumé

- **Le travail fusionné depuis le 14/12 n'a pas changé la précision du codage libre.** Sur le périmètre comparable, la
  précision passe de 1,4 % (E0, moteur du 14/12 rejoué) à 1,4 % (E7, `main` du 19/12) en français, et de 7,9 % à 8,1 %
  en anglais (textes indéterminés). Le gain se compte en couples : environ +0,13 juste par texte en français et +0,18 en
  anglais, tous venus de la tranche 2 (noms propres et individus).
- **Les PR de compilation (C1 à C13, F-5 a, lots 1 à 3), de renforcement (F-28) et de construction de K (G-8) ne changent
  presque pas l'ensemble des codes conclus librement** : 12 couples retirés par #38, un échange de 150 à 380 couples
  concentré sur trois textes par les lots 1 à 3, rien d'autre. Leur effet porte sur les notations visées et les statuts,
  non sur le codage libre mesuré ici.
- **Les seuls leviers mesurés de la précision sont des filtres de lecture (abstention)**, qui ne retirent rien de K :
  - en français, la vue (c) (A-c) monte la précision à **47 %** [31 ; 63] et garde **tous les justes estimés** (3,6 par
    texte contre 3,4) : aucun des 94 couples S2 tirés n'est juste ;
  - en anglais, la première preuve de rang 1 sous `rang_traduction_cumule` (A-pref) monte la précision à **27 %**
    [15 ; 41] en gardant **91 % des justes** (4,0 par texte sur 4,4), pour 15 codes par texte au lieu de 54 ; la vue (c)
    y atteint 39 % mais perd la moitié des justes.
- **Le filtre des alignements corroborés (A-lex, PR #50) n'améliore pas la précision** en français : 0,9 % (2,0 % si une
  preuve sans appui lexical est retenue), et 20 % [6 ; 36] en S1 contre 47 % pour la vue (c) entière.

## 2. Ce qui a été mesuré

- Huit états de `main`, E0 (6c9eadb, la baseline) à E7 (853b607), rejoués avec les mêmes textes, ressources, libellés et
  délai (300 s, pas 1). Chaque état a construit sa base et son K avec son propre code ; les huit K sont sans violation.
- **Contrôle de rejeu** : E0 rejoué donne les mêmes comptes de codes par texte que la mesure 6f09031 sur les 392 textes
  comparables (100 %). La dérive des ressources ne se voit donc pas sur les comptes.
- Population d'union : 76 110 couples (fr 70 697, en 5 413). Signatures : 75 333 couples présents partout ; fr : 161 gagnés
  en E1, 12 perdus en E2, 153 perdus et 379 gagnés en E6 ; en : 72 gagnés en E1 ; aucun couple transitoire.
- Échantillon : 334 couples (240 en première phase, 94 en complément pour les filtres, écart au § 4.3 consigné au
  manifeste avant toute annotation), dont 1 réemploi du 14/12. Double annotation à l'aveugle (κ 0,92 en français,
  0,95 en anglais), 15 éléments adjugés à l'aveugle (7 désaccords de réponse, 8 de spécificité ; lectures premières
  scellées).

## 3. Comparaison à la baseline (périmètre comparable)

| | fr (292 textes) | en (100 textes indéterminés) |
|---|---|---|
| 14/12 publié | 4,5 % [0,1 ; 8,9] | 10,8 % [0,3 ; 21,3] (cellule indéterminée) |
| E0 rejoué | 1,4 % [0,9 ; 2,0] (*) | 7,9 % [3,9 ; 12,9] |
| E0, échantillons du 14/12 et du 19/12 réunis | 2,6 % [1,2 ; 4,6] | — |
| E7 | 1,4 % [0,9 ; 2,0] (*) | 8,1 % [4,2 ; 13,1] |
| couples par texte (E7) | 238,6 | 54,1 |
| justes estimés par texte (E7) | 3,4 [2,2 ; 4,9] | 4,4 [2,3 ; 7,1] |

(*) Intervalle de bootstrap dégénéré : la strate S2 (97 % des couples) n'a aucun juste sur 94 tirés, et le
rééchantillonnage par texte ne lui donne aucune variance. La borne de Wilson de S2 seule va jusqu'à 3,9 %. L'écart entre
1,4 % et 4,5 % est **un effet d'échantillonnage** dans S2 (2 justes sur 60 le 14/12, 0 sur 94 ici ; probabilité 0,04),
non une dérive : les 100 couples français du 14/12 sont tous dans E0, et l'estimation réunie (2,6 %) contient le chiffre
publié. Revue indépendante : `campagnes_1912/c5_ablations/revue/REVUE.md`, I-1.

## 4. Attribution par transition (chaîne historique)

| transition | cause déclarée | effet sur les couples | précision des ajoutés / retirés | Δ justes par texte |
|---|---|---|---|---|
| E0 → E1 | connaissances (tranche 2 : noms propres, individus) | fr +155, en +72 | fr 24 % [5 ; 47] ; en 25 % [10 ; 44] | fr +0,13 [0,03 ; 0,24] ; en +0,18 [0,07 ; 0,32] |
| E1 → E2 | compilation (#38, C1 à C13) | fr −12 | retirés : 3 fausses sur 3 tirées | 0 : à requalifier en **abstention** |
| E2 → E5 | C14, G1, F-28, F-27, F-5 (a) | aucun | — | 0 |
| E5 → E6 | compilation (lots 1 à 3) | fr −153, +379, sur 3 textes | 0 juste tiré de part et d'autre | ≈ 0 |
| E6 → E7 | connaissances (G-8) | aucun | — | 0 |

- **Par cause** (registre, VIII) : **connaissances** : tout le gain, +0,13 et +0,18 juste par texte, à précision
  constante ; **compilation** : nul sur le codage libre ; **abstention** : nulle dans le code fusionné (F-28 ne retire
  rien : le registre des règles renforcées est vide) ; **sélection des preuves** : nulle dans le code fusionné (#39 et G1
  ne changent aucun couple, comme leur contrat le dit).
- Les PR dites neutres (#39, #41, #45) n'ont changé aucun couple : constat conforme.
- E5 → E6 repose sur trois textes : l'indéterminé 104 (151 des 153 couples perdus), les positifs 156 et 68. Le texte 156,
  interrompu par le délai de E0 à E5, va à bout en E6 : ce gain peut tenir au délai plutôt qu'au code (non départagé).

## 5. Ablations sur E7 (filtres de lecture, rien n'est retiré de K)

Périmètre comparable ; précision [IC] ; couples par texte ; justes estimés par texte.

| filtre | cause | fr | en |
|---|---|---|---|
| E7 entier | — | 1,4 % ; 238,6 ; 3,4 | 8,1 % ; 54,1 ; 4,4 |
| A-c, vue (c) | abstention (présentation) | **47,0 %** [30,8 ; 63,2] ; 7,6 ; 3,6 | 38,9 % [25,4 ; 51,5] ; 5,6 ; 2,2 |
| A-pref, `historique` | sélection des preuves | 1,4 % [0,1 ; 3,4] ; 41,9 ; 0,6 | 23,5 % [8,2 ; 41,0] ; 10,8 ; 2,6 |
| A-pref, `rang_traduction_cumule` | sélection des preuves | 4,7 % [2,8 ; 7,0] ; 58,9 ; 2,8 | **26,7 %** [14,5 ; 41,0] ; 15,1 ; 4,0 |
| A-pref, retenus sous rang seulement | sélection des preuves | 10,9 % [4,6 ; 24,8] ; 17,0 ; 1,9 | 38,9 % [16,7 ; 60,0] ; 4,2 ; 1,6 |
| A-lex (null = non retenu) | connaissances qualifiées (exploratoire, #50) | 0,9 % [0,3 ; 1,6] ; 10,3 ; 0,1 | — |
| A-lex (null = retenu) | idem | 2,0 % ; 10,9 ; 0,2 | — |
| A-cert | abstention (certification) | vide | vide |
| A-renf | abstention (renforcement) | identique à E7 | identique à E7 |

- En S1, A-pref `rang` garde 49,9 % de précision en français, contre 78,6 % sous `historique` (14 éléments, intervalle
  [20 ; 94]) ; en S2 français, aucun filtre ne produit de juste.
- `rang_traduction_cumule` change l'ordre des preuves, jamais l'ensemble des couples ni leurs statuts (invariant vérifié
  sur 75 706 couples ; 24 couples changent de nombre d'hypothèses). Le texte 156, interrompu dans le rejeu de A-pref,
  sort du périmètre complet seulement.
- Les intervalles des filtres en S2 français sont dégénérés pour la même raison qu'au § 3.

## 6. Lecture

1. **La surgénération du codage libre ne vient pas d'un défaut que les PR fusionnées corrigeaient.** Elle vient de la
   largeur des hypothèses de sens, que ni la compilation ni K ne touchent ici.
2. **En français, la vue (c) est un filtre presque gratuit** sur ce banc : elle garde tous les justes observés et retire
   97 % des couples. Elle reste fausse plus d'une fois sur deux.
3. **En anglais, la sélection des preuves par rang de traduction est le meilleur compromis mesuré** : précision ×3,3 pour
   9 % de justes perdus. En français, elle ne vaut pas la vue (c), conformément au diagnostic du 14/12 (les défauts
   français sont d'inventaire, E1, et le rang vient des mêmes traductions).
4. **La corroboration des alignements (A-lex) n'est pas un levier de précision du codage libre** : elle ne garde que
   0,1 à 0,2 juste par texte sur 3,4, sans meilleure précision. Cela conforte « qualifier sans retirer » comme baseline
   lexicale.
5. Aucun de ces chiffres ne rend un code exploitable : aucun couple n'est certifié dans aucun état.

## 7. Limites

- Bancs de développement ; annotateurs agents d'un même type ; κ élevé possiblement surestimé.
- Anglais réduit aux 100 textes indéterminés : les 200 textes positifs et négatifs du 14/12 sont perdus (§ 1 du protocole).
- K et ressources du 19/12, différents de ceux du 14/12 (AAT du Getty du 17/12) ; le contrôle de rejeu ne montre pas
  d'effet sur les comptes.
- Intervalles de bootstrap dégénérés dans les strates sans juste (§ 3) ; une borne exacte reste à ajouter à `mesurer.py`
  (revue, I-1). Les deux définitions des justes par texte diffèrent de 3 % (revue, M-1) ; le tableau donne
  « précision × volume ».
- Points de protocole d'adjudication non tranchés (frontière fausse/indécidable, implicature, portée de
  `trop_generale`) ; l'adjudicateur a renversé un accord des deux annotateurs sur la réponse (une « juste » devenue
  « fausse » : sens sportif d'« adversaire »). Sensibilité : `adjudication/points_de_protocole.md`.
- L'attribution suit l'ordre historique des fusions.

## 8. Fichiers

Branche `donnees/banc-graphes`, dossier `campagnes_1912/c5_ablations/`, commit 99d0ed58, `CAMPAGNE.json` de sha256
`6929657473e3d8d45d9bf954396866fe7603ea5958c4b1a5c032d89bf325543d` (vérifié, code 0) : `etats/` (synthèse, contrôle de
rejeu, couples par état, journaux, scripts adaptés), `echantillon/`, `feuilles/`, `annotations/`, `adjudication/`
(lectures premières scellées), `reference.json`, `mesures/mesures.json`, `scripts/`, revue. Exclus de la branche publique,
avec empreinte et recette (`etats/lancer_tout.sh`) : les K, les bases, les preuves détaillées (`codage_preuves`,
`alternatives`), les graines, et les fichiers de filtres A-pref et A-lex (appuis dérivés de DBnary et WOLF, licence à
déclarer). Une copie privée complète est dans les fichiers du projet (`c5_1912/campagnes_1912_prive.tar.xz`, sha256
`5dab7a1fd08ffddb6c627b6202065879aaae49d5a00b2a37ee26d100c7e607e9`).

Préparations (`PREPARATIONS_1912.md`) : `campagnes_1912/cah_p1_c5/` (commit 02cefd4b, sans les clés de désaveuglement ni
les étiquettes des agents, qui ne doivent pas être publiques avant la contre-annotation) et `campagnes_1912/sel_jeu/`
(commit ad6e68df, sans les textes tiers).
