# Génitif dont la tête est un nom d'action : mesure dans l'index des requêtes (après les lots 1 et 2) — 16/12

Rôle : researcher (agent `researcher_lot3`). Décision F-32 de la propriétaire : « mesurer d'abord le nombre de lignes touchées ; puis `partielle` ; puis une règle déclarée comme étape suivante ». Ce document est la première étape et prépare la spécification du détecteur de la deuxième. Aucun code du moteur, aucun index, aucune référence n'a été modifié ; aucun K Iconclass n'a été chargé (l'index est lu en flux, sans K).

Entrées (lecture seule) :
- l'index `/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl` (sha256 `13647723…dc9307`), faits `requete_compilee/8` : code, langue, genre, Q_s, Q_n, statut, raisons, signature ;
- `libelles_lus.pl` du même dossier (lien vers la base du lot 1 L11s ; sha256 `da4e5bd9…bb4935`) pour le libellé ;
- l'analyse formelle `conventions_moteur_guide/ANALYSE.md` (§ 2 à 4 et § 8, Q-B), le guide v2.1 (§ 3.7, § 5.6, § 4 « of / de : la règle complète »).

Les sources, les conclusions et les incertitudes sont séparées : § 1 (résumé), § 2–§ 7 (faits mesurés, avec leur méthode), § 8 (licences), § 9 (limites : ce qui reste incertain).

---

## 1. Résumé

1. **Lignes touchées par un génitif.** Sur les 11 048 lignes `compilee` (fr 5 374, en 5 674), **2 605 portent une relation génitive** `de` / `of` / `'s` dans Q_s (fr 1 397, en 1 208) : 23,6 %. Avec `de` / `of` seuls : 2 357 lignes (fr 1 397, en 960). Le repère de 2 471 n'est pas retrouvé ; l'écart n'est pas expliqué (§ 2).
2. **Lignes dont la tête est un nom d'action : de 200 à 1 300 selon le critère** ; le choix du critère est la vraie variable (§ 4). Les critères stricts (tous les sens d'un synset d'action) donnent 202 lignes (en) et 141 (fr) mais ne couvrent que 15 à 40 % des vraies têtes d'action. Les critères larges donnent environ 1 000 lignes ou plus par langue pour une précision de 43 à 50 %.
3. **Détecteur proposé (§ 7), sûreté d'abord :** une relation génitive est marquée si la tête a un sens WordNet d'action, d'événement ou de processus (sans `noun.communication`), ou un sens de communication et, pour le même lemme, un lien morphosémantique `event` vers un verbe, ou (anglais) une entrée VERB-NOM de NOMLEX-PLUS, ou un gérondif ; (français) ou un suffixe nominal d'action. Il marque **802 lignes en anglais et 951 en français : 1 753 lignes, soit 15,9 % des lignes `compilee`** (1 872 lignes, 16,9 %, si le français utilise aussi l'alignement DBnary).
4. **Sûreté mesurée :** rappel estimé sur les relations 98 % [92 ; 100] en anglais et 96 % [90 ; 99] en français (estimation stratifiée, § 5.4). Un tirage frais dans les relations non marquées (§ 5.5) ne trouve aucune tête d'action stricte oubliée (0 sur 40 en anglais, 0 sur 50 en français) ; le rappel recalculé avec ce tirage est de 99 % dans les deux langues, borne basse 95 % et 96 %. **Coût en rappel :** précision estimée 60 % [45 ; 73] (en) et 68 % [55 ; 79] (fr) : environ 4 relations marquées sur 10 en anglais, 3 sur 10 en français, ne sont pas des têtes d'action (« symbole », « partie », « livre » exclu, « représentation », « type »…).
5. **Parmi les têtes d'action jugées, le génitif est presque toujours un rôle** (sur 153 têtes jugées O : patient 59 %, agent 35 %, thème 3 %, autre 3 % : lieu, source, nature) : le génitif d'un nom d'action ne se confond pas avec la possession, ce qui conforte la lecture de l'analyse formelle (§ 3 du document ANALYSE).
6. **NomBank / NOMLEX-PLUS (C3) n'est pas nécessaire** : il ajoute 4 points de rappel (94 % → 98 %). Sa licence n'est pas établie pour une intégration au moteur (§ 8). Je recommande de ne pas en dépendre.
7. **Limites principales (§ 9) :** annotateur unique, non indépendant de l'auteur de la mesure ; échantillons de 30, donc des intervalles larges ; des critères définis après un premier tour d'échantillonnage (précision estimée en partie « dans l'échantillon ») ; le rappel du détecteur final a été validé sur un tirage frais.

---

## 2. Isoler le génitif dans l'index

**Source.** `requete_compilee(Code, Lang, Genre, Q_s, Q_n, Statut, Raisons, Signature)` ; Q_s est la requête `requete(Code, Formule)` de la certification positive (la plus riche), Q_n la nécessaire. Vérifié sur les 11 048 lignes `compilee` (`scripts/verif_qn.pl`) : **aucune Q_n ne contient de relation génitive**, et le parcours de tous les sous-termes de Q_s redonne les mêmes 2 605 lignes (exemple : `11A3` en : Q_s contient `relation(v(e_1_3), '\'s', v(e_1_1))`, Q_n non). Le génitif n'existe donc que dans la certification positive ; marquer `partielle` ne touche pas Q_n.

**Définition retenue.** Une *relation génitive* est un atome `relation(N, P, X)` de Q_s, avec `P` dans `{de, of, 's}`, N variable de la tête, X variable du complément. Le script `scripts/extraire_genitifs.pl` (Prolog, lecture en flux) en extrait une ligne par relation : code, langue, préposition, portée (`top` ou imbriquée sous `ou` / `non`), types de la tête (`type`, `nom`, `evenement`, `propriete` portés par la variable N), description du complément, nombre de relations génitives de la ligne, libellé. Le lemme de la tête est celui de `type(N, lemme)`.

| mesure | fr | en | total |
|---|---|---|---|
| lignes `compilee` | 5 374 | 5 674 | 11 048 |
| lignes à relation génitive (`de`, `of`, `'s`) | 1 397 | 1 208 | **2 605** |
| dont `de` / `of` seuls | 1 397 | 960 | 2 357 |
| relations génitives | 1 577 | 1 378 | 2 955 |
| lignes à plusieurs relations génitives | 163 | 145 | 308 |
| relations dont la tête n'a aucun `type` (nom propre seul) | 14 | 33 | 47 |

- **Aucun `du`, `des` ni `d'` dans l'index** : le français est normalisé en `de` ; `'s` est la marque possessive anglaise (317 relations, 248 lignes de plus). Je l'ai gardé, parce que le guide traite « 's » comme `of` après un nom d'action (« Abel's death », « the death of Abel ») ; les comptes séparent `de`/`of` (colonne ci-dessus).
- **Toutes les têtes sont des `type` (nom commun) ou des `nom` (nom propre) ; aucune n'est un `evenement`.** Les 47 relations à tête sans `type` sont comptées « non action » (têtes comme `n(['BABEL'])`).
- **Écart avec le repère.** Le repère de 2 471 lignes `compilee` à relation génitive ne se retrouve ni avec `de`/`of` (2 357, identique sur l'index avant lot 2 `base_p0`), ni avec `'s` en plus (2 605), ni avec `from` (2 374). Je n'ai pas pu en reconstruire l'origine. La notion de génitif s'isole proprement ; la divergence porte seulement sur le comptage de référence.
- Les prépositions voisines non retenues : `from` (25 relations), `en`/`in` (208), `à`/`to` (160), `contre`/`against` (43). Elles ne relèvent pas de cette décision (H3 de l'analyse pour « contre »).
- Une relation n'est pas toujours un vrai génitif : `israélite de Kushân-Rishéatayim` (71F121 fr) vient d'un rattachement erroné de l'analyse syntaxique (« délivre les Israélites de Kushân… »). Cela fait des faux positifs de l'extraction, rares dans l'échantillon (au moins 2 sur 526 jugés).

---

## 3. Les critères de « nom d'action » et les ressources

**Sens retenu.** « Nom d'action » suit le guide v2.1 (§ 5.6) : un nom qui, dans le libellé, désigne une action, un événement ou un processus que le guide écrirait en événement avec ses rôles (*mort*, *creation*, *naissance*, *guerre*, *prière*, *prophétie*, *vision*, *supplice*). L'annotation (§ 5) retient trois valeurs : O (oui), D (douteux : état ou attitude vécue comme *maladie*, *colère*, *règne*, récit comme *story*, *histoire*, *fête*, *office*, verbe support comme *prendre possession*), N (non : objet, partie, parenté, titre, texte comme *livre*, *épître*, symbole, période, qualité comme *wisdom*, nom d'agent comme *fondateur*).

### 3.1 Anglais (WordNet 3.0 directement)

Lemme de `type(N, lemme)` → index.noun (ordre des sens = ordre de fréquence) → synsets. Le lemme est déjà normalisé par l'index (formes fléchies absentes) ; je retombe sur `noun.exc` sinon. Couverture : 1 325 relations sur 1 378 (96 %), 1 171 lignes sur 1 208.

| critère | définition |
|---|---|
| **C1a** | au moins un sens dont le `lexname` est `noun.act`, `noun.event`, `noun.communication` ou `noun.process` (les quatre de la demande) |
| C1b | idem sans `noun.communication` (*symbol*, *book*, *letter*, *riddle*… sont de la communication) |
| C1p, C1bp | le premier sens (le plus fréquent) est dans les quatre / dans les trois |
| C1t | tous les sens sont dans les quatre |
| **C2x** | le synset d'un sens du lemme porte un pointeur lexical `+` (dérivationnel) de WordNet vers un verbe (porté par un de ses mots : voir la mise en garde ci-dessous) |
| C2m | le synset d'un sens porte un lien du fichier `morphosemantic-links.xls` (17 739 liens, 14 relations) |
| **C2e** | le synset d'un sens porte un lien morphosémantique de type `event` (8 158 liens), c'est-à-dire « essentiellement une identité » entre nom et verbe (README du fichier) |
| **C3** | le lemme a une entrée NOMLEX-PLUS (fichier `NOMLEX-plus-clean.1.0`) de `NOM-TYPE VERB-NOM` : 3 573 noms (entrées `NOM`, `NOMLIKE`, `NOMING`, `ABLE-NOM`) ; C3s : entrées `NOM` seules (2 552 noms) |
| **C4** | **intersection stricte au niveau du sens** : un *même* sens est dans les quatre lexnames et porte un lien verbal (C4e : lien `event` ; C4b, C4be : sans `noun.communication`) |
| C6en | gérondif : lemme en `-ing` dont le radical est un verbe de WordNet (*crowning*, *blinding*) |

Observations de fait :
- Pour les têtes mesurées, tout lien morphosémantique est aussi un pointeur dérivationnel de WordNet (C2m ⊂ C2x, et les comptes de C2x et de C2d sont identiques) ; le fichier ne fait que typer les liens.
- **Mise en garde sur le niveau du lien (anglais comme français).** Le pointeur `+` et le lien morphosémantique s'attachent à un mot d'un synset, mais je les ai appliqués au synset entier, donc à tous ses mots. Exemple vérifié : *prophecy* est dans C2e parce que le synset `05775407` (`noun.cognition`, « knowledge of the future ») contient aussi *prognostication* et *vaticination*, liés par `event` aux verbes *prognosticate* et *vaticinate* ; **WordNet 3.0 n'a pas de lien entre *prophecy* et *prophesy***. Le synset de communication (`06750154`, « a prediction uttered under divine inspiration ») ne porte qu'un lien `result` (vers *divine*). Un critère strict au niveau du mot aurait perdu *prophecy*. C'est un hasard heureux de synonymie, non une propriété robuste : à retenir pour toute règle qui lirait le verbe lié.

### 3.2 Français : l'alignement, et ce qu'il perd

Le français n'a pas WordNet 3.0 : je passe par **OMW 1.4, fichier `fra/wn-data-fra.tab` (WOLF)**. Le lemme `type(N, lemme)` est cherché en minuscules comme lemme français d'un nom ; les décalages (offset-pos) sont ceux de WordNet 3.0, donc **les critères anglais s'appliquent aux synsets** : C1 (lexname du synset), C2 (liens du synset : un pointeur `+` d'un de ses mots, ou un lien morphosémantique du synset), C4 (même synset). Couverture : 1 413 relations sur 1 577 (89,6 %), 1 255 lignes sur 1 397.

Ce que perd l'alignement (faits mesurés ou lisibles dans les données) :
1. **La couverture** : 150 relations à tête typée (sur 164 non couvertes, dont 14 sans type) dont le lemme n'est pas un nom de WOLF (*mésaventure*, *ensevelissement*, *supplice*, *partage*, *profanation*, *insincérité*…) : elles échappent à C1, C2, C4. Dans l'échantillon sans critère (§ 6), c'est la source des oublis.
2. **La polysémie automatique** de WOLF (alignement automatique, précision incomplète) : un lemme reçoit des synsets d'autres sens ; les critères « un sens » (C1a, C2) gagnent donc en rappel et perdent en précision.
3. **Le niveau du lien** : le pointeur dérivationnel de WordNet est entre deux mots-sens ; au niveau du synset je n'ai pas la paire de lemmes. Un synset est marqué si l'un de ses mots est dérivé d'un verbe, même si le mot français ne l'est pas.
4. **Pas de NomLex français** : aucun équivalent de C3 (l'état de l'art du dépôt le signale aussi). Pas de Démonette.
5. **Le niveau du sens** : sans désambiguïsation, les critères « un sens » sont des critères du lemme.

**Alignement secondaire (sans effet sur les comptes principaux).** `dbnary_trad.tsv` (paires fr>en du Wiktionnaire, lexique de la mesure des ressources lexicales ; sha256 `0433314e…130359`) : le lemme français est traduit en lemmes anglais, et les critères anglais s'appliquent à l'union de leurs sens (préfixe `alt_`). Couverture : 1 368 lignes sur 1 397. Il améliore le rappel, mais élargit : « un sens d'une traduction ».

**Critère morphologique (français, heuristique) C5fr** : le lemme finit par un suffixe d'action nominal (-tion, -sion, -ment, -age, -ure, -ance, -ence, -ade, -aison, -ée), longueur ≥ 6. Il attrape les lemmes hors WOLF (*ensevelissement*, *profanation*, *partage*), mais *pompage* (artefact), *monument*… sont des pièges. Liste fermée, sans ressource externe.

---

## 4. Comptes par critère et par langue (lignes touchées)

Colonnes : relations (une relation = une tête génitive) et lignes (un couple code/langue ; une ligne est comptée si l'une de ses relations remplit le critère) ; précision et rappel sont estimés au § 5.

### 4.1 Anglais (1 208 lignes ; 1 378 relations)

| critere | relations | lignes | precision (O) [IC 95 %] | precision (O+D) | rappel (O) [IC 95 %] |
|---|---|---|---|---|---|
| C1a : un sens act/event/communication/process | 898 | 834 | 50 % [36 ; 64] | 58 % | 91 % [82 ; 97] |
| C1b : un sens act/event/process (sans communication) | 671 | 638 | 76 % [60 ; 89] | 80 % | 88 % [79 ; 94] |
| C1bp : premier sens act/event/process | 354 | 344 | 94 % [76 ; 99] | 94 % | 64 % [53 ; 76] |
| C1p : premier sens des quatre | 541 | 517 | 62 % [45 ; 78] | 69 % | 70 % [56 ; 82] |
| C1t : tous les sens dans les quatre | 206 | 202 | 90 % [67 ; 99] | 90 % | 38 % [29 ; 49] |
| C2x : un sens avec lien derivationnel ou morphosemantique vers un verbe | 1039 | 954 | 45 % [33 ; 56] | 53 % | 95 % [88 ; 99] |
| C2e : un sens avec lien morphosemantique `event` | 689 | 647 | 67 % [52 ; 80] | 74 % | 91 % [82 ; 97] |
| C3 : NOMLEX-PLUS VERB-NOM (NOM, NOMLIKE, NOMING) | 643 | 612 | 65 % [50 ; 78] | 74 % | 86 % [74 ; 94] |
| C3s : NOMLEX-PLUS VERB-NOM, entrees NOM seules | 472 | 459 | 73 % [56 ; 86] | 87 % | 71 % [58 ; 83] |
| C4 : meme sens dans les quatre ET lien verbal (C1 ET C2 au niveau du sens) | 737 | 693 | 59 % [44 ; 73] | 66 % | 85 % [74 ; 93] |
| C4e : meme sens dans les quatre ET lien `event` | 581 | 556 | 73 % [56 ; 87] | 80 % | 81 % [70 ; 90] |
| C4be : meme sens act/event/process ET lien `event` | 506 | 492 | 86 % [69 ; 96] | 86 % | 78 % [68 ; 88] |
| C4e ET C3 (intersection stricte avec NOMLEX) | 461 | 449 | 84 % [67 ; 94] | 88 % | 76 % [64 ; 87] |
| C6en : gerondif (lemme en -ing dont le radical est un verbe) | 73 | 73 | 83 % [26 ; 99] | 83 % | 12 % [4 ; 17] |

### 4.2 Français (1 397 lignes ; 1 577 relations)

| critere | relations | lignes | precision (O) [IC 95 %] | precision (O+D) | rappel (O) [IC 95 %] |
|---|---|---|---|---|---|
| C1a : un synset WOLF act/event/communication/process | 994 | 923 | 56 % [42 ; 69] | 62 % | 82 % [75 ; 89] |
| C1b : un synset WOLF act/event/process | 737 | 700 | 71 % [55 ; 84] | 77 % | 75 % [66 ; 83] |
| C1t : tous les synsets WOLF dans les quatre | 146 | 141 | 69 % [39 ; 91] | 69 % | 15 % [9 ; 21] |
| C2x : un synset WOLF avec lien derivationnel ou morphosemantique vers un verbe | 1170 | 1055 | 48 % [36 ; 59] | 54 % | 81 % [74 ; 87] |
| C2e : un synset WOLF avec lien `event` | 812 | 754 | 64 % [49 ; 77] | 73 % | 75 % [65 ; 83] |
| C4 : meme synset dans les quatre ET lien verbal | 840 | 782 | 63 % [48 ; 77] | 71 % | 77 % [68 ; 85] |
| C4e : meme synset dans les quatre ET lien `event` | 691 | 648 | 73 % [56 ; 87] | 83 % | 70 % [61 ; 79] |
| C4be : meme synset act/event/process ET lien `event` | 605 | 576 | 75 % [57 ; 88] | 82 % | 65 % [55 ; 74] |
| alt_C1a : DBnary fr>en, un sens d'une traduction dans les quatre | 1236 | 1146 | 55 % [44 ; 66] | 61 % | 96 % [92 ; 99] |
| alt_C1b : DBnary fr>en, act/event/process | 1007 | 949 | 66 % [53 ; 77] | 70 % | 91 % [84 ; 96] |
| alt_C2e : DBnary fr>en, lien `event` | 944 | 870 | 64 % [50 ; 76] | 71 % | 83 % [76 ; 89] |
| C5fr : suffixe nominal d'action (heuristique) | 474 | 456 | 83 % [68 ; 93] | 87 % | 56 % [46 ; 66] |

Lecture des deux tableaux :
- **Les critères « un sens » (C1a, C2x) sont larges** : ils marquent 66 à 79 % des lignes à génitif, et la moitié environ des relations marquées ne sont pas des têtes d'action.
- **Retirer `noun.communication` (C1b) gagne 15 à 26 points de précision pour 3 à 7 points de rappel** : la communication contient *symbol*, *book*, *letter*, *riddle*, *story*.
- **Le premier sens des trois (C1bp : 94 % de précision) et « tous les sens » (C1t : 90 % en anglais) sont précis mais perdent** 36 % et 62 % des têtes d'action (*prophecy*, *vision*, *return* ont plusieurs sens) ; le premier sens des quatre (C1p) perd 30 % des têtes pour 62 % de précision seulement.
- **C2e (lien `event`) est le meilleur critère simple**, nettement supérieur à C2x (+16 à +22 points de précision pour −4 à −6 points de rappel).
- **L'intersection C4 au niveau du sens est plus précise mais perd du rappel.** Surtout : *prophecy* / *prophétie*, l'exemple de la décision, n'est **pas** dans C4e / C4ce : son sens de communication ne porte pas lui-même le lien `event` (c'est le sens `noun.cognition`, par ses synonymes, qui le porte). C'est ce qui motive la définition lemmatique (C1a ET C2e) du détecteur (§ 7).
- **NomLex (C3) est un bon critère anglais mais incomplet** (rappel 86 %), et il n'apporte que 4 points de rappel au détecteur final.

---

## 5. Échantillons, annotation et précision

### 5.1 Protocole

- **Unité** : la relation génitive. **Tirage** : au hasard, graine `20261216` (`random.Random` sur une chaîne `graine|tour|langue|critère`), triés par rang de la relation dans `relations_genitives_annotees.tsv`.
- **Tour 1** (263 relations jugées) : 30 relations par critère principal et par langue : C1a, C2x, C4 (fr, en), C3 (en), plus 30 dans l'ensemble « aucun de ces critères » (NON) par langue. Les relations ont été **jugées sans voir le critère** : la feuille n'affiche que le libellé, la tête et le complément, dans un ordre mélangé.
- **Tour 2** (95 relations) : tirage dans le reste des strates sous-échantillonnées (A : C1a ; B1 : C2x hors C1a ; N : aucun critère en français), pour resserrer les rappels.
- **Tour 3** (78) et **tour 4** (90) : tirages dans le complément d'un détecteur (§ 5.5).
- **Jugement** (fichier `jugements.tsv`) : A = la tête est-elle un nom d'action dans ce libellé (O, D, N) ? B = si O ou D, rôle du génitif : *agent* (le complément accomplit ou subit comme sujet), *patient*, *theme* (contenu d'une vision, d'une annonce ; porteur d'un état), *autre* (lieu, source, nature) ; pour N, la nature du génitif (possession, partie, matière, apposition, parenté, lieu…) est dans la note.
- **Jugé par l'auteur de la mesure** : aucun second juge. Une ligne douteuse est D, jamais forcée en O. Une erreur de tête (la tête de la relation jugée est « relic », non « translocation ») a été corrigée en cours de route (jugement 362).

### 5.2 Précision des critères principaux (échantillons de 30, intervalles de Wilson à 95 %)

« O » : la tête est un nom d'action ; « O+D » compte les douteux ; « O et rôle » : la tête est un nom d'action ET le génitif y exprime un rôle (agent, patient, thème).

| langue | critere | population (relations) | tete = nom d'action (O) | O ou douteux (O+D) | O et genitif = role (agent, patient, theme) |
|---|---|---|---|---|---|
| en | C1a | 898 | 17/30 = 57 % [39 ; 73] | 18/30 = 60 % [42 ; 75] | 17/30 = 57 % [39 ; 73] |
| en | C2x | 1039 | 12/30 = 40 % [25 ; 58] | 17/30 = 57 % [39 ; 73] | 11/30 = 37 % [22 ; 54] |
| en | C3 | 643 | 20/30 = 67 % [49 ; 81] | 21/30 = 70 % [52 ; 83] | 20/30 = 67 % [49 ; 81] |
| en | C4 | 737 | 18/30 = 60 % [42 ; 75] | 20/30 = 67 % [49 ; 81] | 18/30 = 60 % [42 ; 75] |
| fr | C1a | 994 | 16/30 = 53 % [36 ; 70] | 18/30 = 60 % [42 ; 75] | 15/30 = 50 % [33 ; 67] |
| fr | C2x | 1170 | 15/30 = 50 % [33 ; 67] | 17/30 = 57 % [39 ; 73] | 14/30 = 47 % [30 ; 64] |
| fr | C4 | 840 | 17/30 = 57 % [39 ; 73] | 20/30 = 67 % [49 ; 81] | 15/30 = 50 % [33 ; 67] |

Echantillon « aucun critere » (C1a, C2x, C3, C4 tous faux ; relations a tete typee) :
- fr : population 313 ; tetes d'action O 11/30 = 37 % [22 ; 54] ; O+D 11/30 = 37 % [22 ; 54]
- en : population 233 ; tetes d'action O 2/30 = 7 % [2 ; 21] ; O+D 2/30 = 7 % [2 ; 21]

Les trois colonnes se confondent presque : quand la tête est un nom d'action, le génitif y est un rôle dans 97 % des cas jugés (§ 6). La précision dépend donc de la tête, non de la nature du génitif.

### 5.3 Précision et rappel de tous les critères (estimation stratifiée)

La précision des critères secondaires (C1b, C4e…) se lit sur la restriction des échantillons d'un critère plus large (un échantillon uniforme du sur-ensemble, restreint au sous-ensemble, est un échantillon uniforme du sous-ensemble). Le **rappel** est estimé en trois strates : A (C1a), B1 (C2x hors C1a), B2 (C3 hors C1a, C2x), N (aucun critère), avec un échantillon de chaque strate et une loi Beta (Jeffreys) sur le taux de têtes d'action de chaque strate ; les tableaux donnent la médiane et l'intervalle à 95 % de 20 000 tirages. Les rappels sont **sur les relations**.

Estimation du nombre total de relations dont la tête est un nom d'action (lecture O ; la valeur dépend un peu du détecteur qui sert de partition, d'où les fourchettes) : environ **500 à 530 [370 ; 640] en anglais** (sur 1 378) et **680 à 720 [530 ; 840] en français** (sur 1 577) ; avec les douteux : 580 à 620 et 770 à 810.

### 5.4 Les unions et les détecteurs finaux

| critere | relations | lignes | precision (O) [IC 95 %] | precision (O+D) | rappel (O) [IC 95 %] |
|---|---|---|---|---|---|
| U1 = C1a OU C2x | 1107 | 1014 | 43 % [32 ; 54] | 50 % | 97 % [91 ; 99] |
| U3 = C1b OU C4ce OU C3 OU C6en | 858 | 797 | 60 % [45 ; 73] | 70 % | 98 % [92 ; 100] |
| R_en = C1b OU (C1a ET C2e) OU C3 OU C6en  (detecteur propose) | 863 | 802 | 60 % [45 ; 73] | 70 % | 98 % [92 ; 100] |
| R_en sans C3 (sans NOMLEX/NomBank) | 781 | 725 | 64 % [49 ; 78] | 72 % | 94 % [86 ; 98] |

| critere | relations | lignes | precision (O) [IC 95 %] | precision (O+D) | rappel (O) [IC 95 %] |
|---|---|---|---|---|---|
| U1 = C1a OU C2x | 1250 | 1129 | 46 % [35 ; 57] | 52 % | 85 % [78 ; 90] |
| U2 = C1a OU alt_C1a | 1260 | 1163 | 53 % [42 ; 64] | 58 % | 97 % [92 ; 99] |
| U7 = C1b OU C4ce OU C5fr | 975 | 914 | 73 % [59 ; 84] | 79 % | 93 % [87 ; 97] |
| U9 = C1a OU C2x OU C5fr | 1381 | 1250 | 50 % [40 ; 60] | 55 % | 99 % [97 ; 100] |
| R1_fr = C1b OU (C1a ET C2e) OU C5fr  (detecteur propose, sans DBnary) | 1016 | 951 | 68 % [55 ; 79] | 74 % | 96 % [90 ; 99] |
| R2_fr = R1_fr OU alt_C1b OU (alt_C1a ET alt_C2e)  (avec DBnary) | 1161 | 1070 | 60 % [48 ; 71] | 66 % | 98 % [94 ; 100] |

### 5.5 Validation du rappel (tirages dans le complément)

Le rappel d'un détecteur se vérifie en tirant dans les relations qu'il **ne marque pas**. Le tour 3 (complément de U3 en, U7 fr) est **exploratoire** : il a révélé *prophétie* hors de U7 et a conduit à la définition lemmatique « C1a ET C2e ». Le tour 4 a été tiré **après** la fixation des détecteurs finaux (`scripts/detecteurs.py`, non modifié ensuite), **dans les relations non marquées et non encore jugées** ; les relations déjà jugées du complément sont comptées exactement (recensement).

Tour 3 (exploratoire) :

- en, complement de U3_en (population 487 relations a tete typee) : 1/40 = 2 % [0 ; 13] ; lecture O ; oubliees estimees : 12
- en, complement de U3_en (population 487 relations a tete typee) : 1/40 = 2 % [0 ; 13] ; lecture OD ; oubliees estimees : 12
  - lemmes oublies : incensation (O)
- fr, complement de U7_fr (population 588 relations a tete typee) : 4/50 = 8 % [3 ; 19] ; lecture O ; oubliees estimees : 47
- fr, complement de U7_fr (population 588 relations a tete typee) : 7/50 = 14 % [7 ; 26] ; lecture OD ; oubliees estimees : 82
  - lemmes oublies : repas (D), prophétie (O), règne (D), cécité (D), festin (O), préparatif (O), supplice (O)
- fr, restriction au complement de U5 (WOLF + DBnary + suffixes) : 1/30 = 3 % [1 ; 17] (O)
  - lemmes oublies : repas, prophétie, règne, cécité

Tour 4 (validation, détecteurs fixés) :

- en, detecteur EN_R, lecture O : complement 482 relations (dont 86 jugees avant le tirage 4 : 1 tetes d'action ; reste 396, tirage frais 0/40 = 0 % [0 ; 9]) ; oubliees estimees 1 [1 ; 36] ; rappel estime 99 % [95 ; 100]
- en, detecteur EN_R, lecture OD : complement 482 relations (dont 86 jugees avant le tirage 4 : 1 tetes d'action ; reste 396, tirage frais 1/40 = 2 % [0 ; 13]) ; oubliees estimees 11 [3 ; 52] ; rappel estime 98 % [93 ; 100]
  - tetes d'action oubliees dans le tirage frais : blindness (D)
- fr, detecteur FR_R1, lecture O : complement 547 relations (dont 104 jugees avant le tirage 4 : 3 tetes d'action ; reste 443, tirage frais 0/50 = 0 % [0 ; 7]) ; oubliees estimees 3 [3 ; 35] ; rappel estime 99 % [96 ; 100]
- fr, detecteur FR_R1, lecture OD : complement 547 relations (dont 104 jugees avant le tirage 4 : 9 tetes d'action ; reste 443, tirage frais 2/50 = 4 % [1 ; 13]) ; oubliees estimees 27 [14 ; 69] ; rappel estime 96 % [92 ; 98]
  - tetes d'action oubliees dans le tirage frais : incrédulité (D), oeuvres (D)
  - restriction du tirage frais au complement de FR_R2 (avec DBnary) : 0/34 = 0 % [0 ; 10]

Lecture : le complément du détecteur final ne contient pas de tête d'action stricte dans les 40 (en) et 50 (fr) relations tirées ; la borne haute de Wilson (9 % et 7 %) donne au plus ~36 et ~32 relations oubliées parmi les 396 et 443 relations non encore jugées (lecture O), à ajouter aux 1 et 3 déjà recensées. Le rappel de T7 (99 %) et celui du § 5.4 (98 % et 96 %) sont deux estimations du même nombre par deux voies ; elles s'accordent aux intervalles près. Avec les douteux : *blindness* (en), *incrédulité* et *oeuvres* (fr), toutes des états ou des attitudes.

---

## 6. Faux positifs et faux négatifs

### 6.1 Rôle du génitif sur les têtes d'action jugées (non pondéré, tous échantillons)

- anglais : patient 40, agent 34, thème 1, autre 1 (76 têtes O) ;
- français : patient 50, agent 19, thème 4, autre 4 (77 têtes O).

Sur 153 têtes O (en 76, fr 77) : patient 59 % (90), agent 35 % (53), thème 3 % (5 : contenu d'une vision ou d'une annonce), **autre 3 %** (5) (*bataille de Megiddo*, *départ de la maison*, *pérégrination de Troie*, *tentation de la chair*, *noces de Cana* : lieu, source, nature). **Plus d'un tiers des génitifs de noms d'action sont des agents** : la règle « le complément d'un nom d'action est le patient » est fausse un tiers du temps, ce qui confirme que la règle déclarée de Q-B (b) devra distinguer. Je ne peux pas dire, avec ces échantillons, comment prédire agent ou patient. D'après mes jugements, cela dépend du verbe lié : *mort*, *naissance*, *destruction*, *fondation* → patient ; *vision*, *prophétie*, *voyage*, *guerre*, *procession* → agent (c'est la règle du guide § 5.6, non une mesure).

### 6.2 Faux positifs dominants (têtes marquées mais non actions, jugées N)

Lemmes les plus fréquents parmi les relations jugées N flagguées par C1a ou C2x :

- en : book (11), symbol (9), part (5), epistle (5), group (3), wall (3), parable (3), riddle (2), house (2), reel (2), shroud (2), age (2), queen (2), cave (2), news (2), swarm (2), legend (2), body (2), conqueror (1), doctrine (1), time (1), captain (1), badge (1), garland (1), principle (1)
- fr : livre (10), symbole (5), épître (5), groupe (5), fille (5), partie (4), grotte (3), modèle (2), jour (2), représentation (2), forme (2), fondateur (2), tombe (2), corps (2), mois (2), plan (2), reine (2), génie (1), tête (1), lion (1), cantique (1), cendre (1), période (1), poème (1), nymphe (1)

Trois familles dominent, et elles sont fermées :
1. **Noms de représentation** : *symbol / symbole* (le premier faux positif : 9 en anglais, 5 en français), *representation*, *model*, *plan*, *personification*. En anglais, *symbol* entre dans le détecteur par C3 (NOMLEX le classe `NOMLIKE`, avec *symbolize*), pas par C1b ; en français, *symbole* y entre par « C1a ET C2e » au niveau du lemme (un synset de *symbole* porte un lien `event`). (*attribute / attribut*, 12 relations jugées N dans chaque langue, n'est marqué par aucun critère.)
2. **Noms relationnels de partie, de groupe, de type** : *part / partie*, *group*, *type*, *form / forme*, *piece*, *reel*. Ce sont des méronymes ou des quantificateurs ; leur génitif est « partie de », « type de », pas un rôle.
3. **Textes** : *book / livre*, *epistle / épître*, *parable*, *legend*, *story / histoire / récit* (D), *letter*. Ils sont retirés du détecteur par l'exclusion de `noun.communication` hors lien `event`.

Parmi les 76 relations jugées marquées par le détecteur final et jugées N (45 en, 31 fr), 36 (47 %) ont une tête de ces familles (*symbol*, *part*, *group*, *type*, *form*, *piece*, *model*, *plan*, *representation*, *personification*, *reel*). Titres et fonctions (*roi*, *queen of Sheba*), parenté, lieux et possession ne sont presque jamais marqués : ils n'ont pas de sens d'action. *Part* / *partie* est marqué parce qu'il a un sens `noun.act`. Les lexnames des têtes sont dans `relations_genitives_annotees.tsv`, colonne `lexnames`.

### 6.3 Faux négatifs (têtes d'action sans aucun critère principal)

- en : 4 relations jugees ; blinding [hors ressource] x1; blindness [dans la ressource, sens non action : noun.state] x1; crowning [hors ressource] x1; incensation [hors ressource] x1
- fr : 22 relations jugees ; broderie [hors ressource ; alt DBnary] x1; cécité [dans la ressource, sens non action : noun.state] x1; ensevelissement [hors ressource ; suffixe] x2; incrédulité [dans la ressource, sens non action : noun.cognition] x1; insincérité [hors ressource] x1; mésaventure [hors ressource ; suffixe ; alt DBnary] x10; oeuvres [hors ressource] x1; partage [hors ressource ; suffixe ; alt DBnary] x1; pompage [dans la ressource, sens non action : noun.artifact ; suffixe] x1; profanation [hors ressource ; suffixe ; alt DBnary] x1; sabbat [dans la ressource, sens non action : noun.time] x1; supplice [hors ressource ; alt DBnary] x1

- **Anglais** : très peu (2 sur 30 dans NON ; 4 relations jugées au total) : des gérondifs nominalisés absents de WordNet (*crowning*, *blinding*), *incensation*, *blindness* (état). C6en les attrape pour les deux premiers.
- **Français** : **11 sur 30** (37 %) dans l'échantillon sans critère (313 relations ; 22 relations O ou D sur les 50 jugées de cette strate, tours 1 et 2) : *mésaventure* (10 relations : « souffrance, mésaventures de X »), *ensevelissement*, *supplice*, *partage*, *profanation*, *pompage*, *broderie*. Leurs causes : hors WOLF (*mésaventure*, *ensevelissement*, *supplice*, *partage*, *profanation*), ou sens non action dans WOLF (*pompage* : artefact). Le suffixe C5fr (*ensevelissement*, *profanation*, *partage*, *pompage*) et l'alignement DBnary (*mésaventure*, *supplice*, *partage*, *profanation*) comblent presque tout. Restent *insincérité*, *cécité*, *incrédulité*, *oeuvres*, des états et attitudes (D).
- **La famille *mésaventure*** (10 des 50 relations jugées de cette strate, le libellé « souffrance, mésaventure(s) de X » du chapitre 98) montre que des libellés répétitifs pèsent beaucoup : un seul lemme absent de WOLF coûte 10 relations. L'ajout du lemme à une liste fermée serait la seule voie robuste pour ce cas (voir § 7, variante).

---

## 7. Recommandation : un détecteur sûr

### 7.1 Le détecteur

*Une ligne `compilee` est marquée `partielle` (raison à nommer, par exemple `genitif_nom_d_action`) si l'une de ses relations génitives `relation(N, de|of|'s, X)` de Q_s a une tête N dont le lemme `type(N, lemme)` remplit :*

**En anglais (R_en)**, au moins un de :
1. un sens WordNet de lexname `noun.act`, `noun.event` ou `noun.process` (C1b) ;
2. un sens de lexname `noun.communication`, ET un sens (le même ou un autre) du même lemme portant un lien morphosémantique `event` (C1a ET C2e) ;
3. (facultatif) une entrée VERB-NOM de NOMLEX-PLUS (C3) ;
4. un gérondif nominalisé (lemme en -ing dont le radical est un verbe) (C6en).

**En français (R1_fr)**, au moins un de :
1. un synset WOLF de lexname `noun.act`, `noun.event` ou `noun.process` (C1b) ;
2. un synset WOLF de `noun.communication` ET un lien `event` (au niveau du lemme) (C1a ET C2e) ;
3. un suffixe nominal d'action (C5fr).

Avec l'alignement DBnary en plus (R2_fr) : voir § 8, licence CC BY-SA 4.0.

| | lignes marquées | relations marquées | précision (O) | rappel (O) | oubliées (tirage frais, O) |
|---|---|---|---|---|---|
| en, R_en | **802** / 1 208 | 863 | 60 % [45 ; 73] | 98 % [92 ; 100] | 0/40 |
| en, R_en sans C3 | 725 | 781 | 64 % [49 ; 78] | 94 % [86 ; 98] | non tiré |
| fr, R1_fr | **951** / 1 397 | 1 016 | 68 % [55 ; 79] | 96 % [90 ; 99] | 0/50 |
| fr, R2_fr (avec DBnary) | 1 070 | 1 161 | 60 % [48 ; 71] | 98 % [94 ; 100] | 0/34 |

**Total : 1 753 lignes (15,9 % des 11 048 lignes `compilee`) avec R_en et R1_fr ; 1 872 (16,9 %) avec R2_fr.** Parmi elles, environ 60 à 70 % des relations sont de vraies têtes d'action. La liste est dans `lignes_marquees_detecteur.tsv` (colonnes : marquée par le détecteur final, marquée avec DBnary).

### 7.2 Pourquoi ce critère et pas un autre

- **Sûreté d'abord (la règle donnée) :** le critère qui maximise le rappel à précision tolérable est une *union lemmatique*. Les critères stricts (en anglais : C1t, C1bp, C4be) ont 86 à 94 % de précision mais ne couvrent que 38 à 78 % des têtes d'action : ils laisseraient des lignes infidèles.
- **Pas C1a ni C2x seuls** : ils gardent 81 à 95 % du rappel, mais leur précision de 45 à 56 % envoie en `partielle` une relation sur deux sans raison (*symbol*, *book*, *epistle*, *part*).
- **Pas l'intersection C4 au niveau du sens comme détecteur** : elle perd *prophecy / prophétie*, l'exemple de F-32 (20 relations en anglais, 17 en français). C4 sert à une règle déclarée, pas à un détecteur de sûreté.
- **L'exclusion de `noun.communication`** est le gain le plus net (précision +15 à +26 points, rappel −3 à −7), et sa correction par « ET lien `event` » ramène *prophecy* et *prophétie*.
- **Le français doit passer par les suffixes** : WOLF seul (U8 = C1b OU C4ce) a 79 % de rappel ; avec C5fr (U7), 93 % ; avec la définition lemmatique de R1, 96 %.

### 7.3 Variantes, selon ce que la propriétaire préfère

1. **Anglais sans NOMLEX (R_en sans C3)** : rappel 94 % [86 ; 98] au lieu de 98 %, 76 lignes de moins. À préférer tant que la licence de NomBank n'est pas confirmée (§ 8).
2. **Français sans DBnary (R1_fr)** : retenu comme principal : la licence de WOLF (CeCILL-C) et celle de WordNet sont déjà dans le moteur ; DBnary ajoute 119 lignes marquées pour +2 points de rappel (96 → 98 %) et une dépendance CC BY-SA 4.0.
3. **Une liste fermée d'exclusion de lemmes de représentation, de partie et de type** (*symbol*, *part*, *group*, *type*, *form*, *piece*, *model*, *plan*, *representation*, *personification*, *reel*) retirerait 36 des 76 faux positifs de l'échantillon, mais la liste a été construite sur cet échantillon : son gain est surestimé. **Je ne la recommande pas dans le détecteur de sûreté** : chaque lemme exclu est une ligne qui peut redevenir infidèle (*plan*, *représentation*, *form* ont des sens d'action). Elle sert la règle déclarée de l'étape suivante.
4. **Une liste fermée de lemmes ajoutés** pour les familles très fréquentes absentes des ressources (*mésaventure*) : sûre, peu coûteuse ; chaque lemme est une décision d'annotateur à tracer.

### 7.4 Ce que le détecteur ne fait pas

- **Il ne dit rien du rôle** (agent, patient, thème, autre) : il marque sans interpréter. La règle déclarée de Q-B (b) a besoin du pont de Q-A (b) et d'une qualification empirique ; pour elle, ce sont les critères **précis** (C4be, C1bp, C3s ET C4e, 84–94 % de précision) qui comptent, avec le verbe lié (le `source` de NOMLEX / le lien `event`) pour prédire le rôle, et non le critère large du détecteur.
- **Il ne couvre pas les noms d'agent** (*fondateur de l'ordre*, *conqueror of the beast*, *adversary of*, *protecteur de*) : 10 relations jugées N sur 343 (3 %) ; le génitif d'un nom d'agent est l'objet du verbe (patient). Ils ne sont pas des noms d'action, mais la même question se pose (« fondateur de l'ordre » : Φ écrirait `fonder` avec patient). C'est un périmètre voisin, non mesuré ici.
- **Il ne couvre que les génitifs.** Les autres prépositions après un nom d'action (« arrival in Jerusalem », « combat contre X », « consecration à Dieu ») posent le même problème (H3, Q-A) et ne sont pas comptées.

---

## 8. Licences (par ressource, texte exact lu ou source citée)

| ressource | usage ici | licence | statut pour le moteur |
|---|---|---|---|
| **WordNet 3.0** (`/home/user/donnees/WordNet-3.0`, `LICENSE`) | lexnames, index, pointeurs `+`, `noun.exc`, `index.verb` | « Permission to use, copy, modify and distribute this software and database and its documentation for any purpose and without fee or royalty is hereby granted, provided that you agree to comply with the following copyright notice and statements » (WordNet 3.0 Copyright 2006 Princeton University) | **déjà dans le moteur** ; notice à conserver sur toute copie. |
| **morphosemantic-links.xls** (`/home/user/donnees/ressources/`, sha256 `6fd95478…99068b`) | liens C2m, C2e | Le fichier ne porte pas de licence. La page « standoff files » de Princeton dit que Princeton met WordNet à disposition des utilisateurs de recherche et commerciaux sans frais, aux conditions de sa licence, avec citation ; `INSTALLATION.md` du dépôt consigne « licence de WordNet 3.0 (Princeton) ». **Je n'ai pas trouvé le texte de licence propre au fichier : non vérifié au-delà de la page Princeton.** | **déjà dans le moteur** (`compiler_ressources.py`) ; conserver la mention. |
| **OMW 1.4, `fra/wn-data-fra.tab` (WOLF)** | alignement français | CeCILL-C (en-tête du fichier et `fra/LICENSE`) | **déjà dans le moteur** ; licence de type LGPL : redistribution permise sous conditions de notice et de partage des modifications de l'œuvre. |
| **DBnary fr>en** (`dbnary_trad.tsv`, dérivé du Wiktionnaire) | alignement secondaire `alt_` | CC BY-SA 4.0 (manifeste : « données CC BY-SA 4.0 (dérivées du Wiktionnaire) ; extracteurs MIT ») | disponible dans le dépôt ; **le partage à l'identique s'étendrait à toute base qui en dérive** (la liste des lemmes qu'il fait marquer). R2_fr en dépend ; R1_fr non. |
| **NomBank 1.0 / NOMLEX-PLUS** (`nombank.1.0.zip`, sha256 `eb7c4228…d90c76`, fichier `NOMLEX-plus-clean.1.0` sha256 `1abb611d…75f224`) | C3 (anglais) | **Aucune licence dans le paquet** (les `readme` ne contiennent que la mention des fichiers « qui demandent une licence LDC » : COMNOM, corpus WSJ). L'index NLTK le publie avec « Distributed with permission ». La page de NomBank (NYU, `nlp.cs.nyu.edu/meyers/NomBank.html`) ne donne aucune licence ni condition de redistribution ; celle de NOMLEX dit pour la version 2001 « freely available for use by all » (consultée le 16/12). `docs/INSTALLATION.md` et `audit_licences/RAPPORT.md` du dépôt disent déjà « à reconfirmer avant toute redistribution ». | **Utilisable pour cette mesure (analyse hors ligne, aucune redistribution des données).** **Je ne propose pas de l'intégrer au moteur** : un droit de redistribution n'est pas établi. Le détecteur R_en **sans C3** perd 4 points de rappel (94 %, [86 ; 98]) ; ce seul manque ne justifie pas l'intégration. Décision de la propriétaire si elle veut C3. |
| Iconclass (libellés des listes TSV) | libellés recopiés dans les TSV | CC0 1.0 | libre. |
| FrameNet 1.7, VerbNet 3.3 | non utilisés | — | — |

Les listes TSV de ce dossier contiennent des libellés Iconclass (CC0), des lemmes, des jugements et des drapeaux de critères ; elles ne contiennent aucune entrée de NomBank (seulement un drapeau booléen C3 par ligne), aucune paire de DBnary (seulement un drapeau).

---

## 9. Limites et incertitudes

**Ce que les données établissent.** Les comptes de lignes, de relations et de critères (§ 2, § 4) sont exacts : ils sont calculés sur la totalité de l'index, sans échantillon, par un script déterministe.

**Ce qui est estimé (avec intervalle).** Les précisions, rappels et totaux de têtes d'action (§ 5) reposent sur des échantillons de 30 à 100 relations par strate : intervalles de ±12 à ±17 points pour une précision de critère, plus large pour un sous-critère (C6en, C1t : n < 10). Ne pas lire une différence de 5 points entre deux critères.

**Ce qui reste incertain.**
1. **Annotateur unique, non indépendant.** L'auteur de la mesure a défini les critères et jugé les lignes. Les tours 1 et 2 ont été jugés sans voir les critères ; les tours 3 et 4 portent sur des relations non marquées, que j'ai jugées en sachant qu'elles étaient dans le complément (biais possible vers « non »). **La frontière O / D / N pour les états et les attitudes** (*maladie*, *colère*, *règne*, *wisdom*, *youth*, *incrédulité*) est une décision de lecture ; la lecture large (O+D) est donnée en parallèle. Un second juge indépendant est nécessaire avant d'inscrire des seuils.
2. **Critères définis après le tour 1.** C1a, C2x, C3, C4 viennent de la demande ; C1b, C4b-e, C5fr, alt_, U*, R* ont été définis après avoir vu les faux positifs du tour 1. Leurs précisions sont donc *en partie dans l'échantillon* (optimistes). Le rappel des détecteurs R a été validé par le tour 4 (échantillon frais) ; la précision de R ne l'a pas été.
3. **Sondage non uniforme pour les strates A et B1** : le tour 2 tire dans les relations non encore jugées (pour ne pas rejuger), ce qui retire 5 à 8 % des relations de la strate, non uniformément. Le biais attendu est de l'ordre du point.
4. **Le rappel du français dépend des lemmes absents de WOLF**, fortement groupés (une famille de libellés « mésaventure » pèse 10 relations).
5. **Le jugement porte sur la tête de la relation tirée**, non sur la ligne : une ligne à deux relations (308 lignes) peut être marquée par l'une et pas par l'autre ; le compte de lignes est par « au moins une relation ».
6. **La tête vient de l'analyse syntaxique.** Un rattachement erroné donne une fausse relation (au moins 2 cas sur 526 jugés : `71F121` fr, `23R2` fr) ; je ne l'ai pas corrigé.
7. **Les critères sont des critères du lemme**, non du sens en contexte : un lemme à plusieurs sens (*construction*, *possession*, *story*) est marqué même quand son sens dans le libellé ne l'est pas. Le moteur n'a pas de désambiguïsation fiable ; c'est le prix de la sûreté.
8. **Le repère 2 471** n'a pas été reproduit (§ 2).
9. **Non mesuré** : l'effet des lots suivants sur ces nombres ; les autres prépositions ; les noms d'agent.

---

## 10. Reproduction et fichiers

Ordre (aucun K Iconclass n'est chargé ; `LANG=C.UTF-8 LC_ALL=C.UTF-8`, `ulimit -v 7300000`) :

1. `swipl -q -s scripts/extraire_genitifs.pl -g "main(['requetes_index.pl','libelles_lus.pl','genitifs_brut.tsv','stats.tsv'])" -t halt` (Prolog ; 4 s) ;
2. `python3 -I scripts/mesure_criteres.py DOSSIER` (Python, justifié : expérimentation hors moteur, lecture de `.xls` et de fichiers WordNet ; les chemins des ressources et du fichier `genitifs_brut.tsv` sont écrits en tête du script) → `relations_genitives_annotees.tsv`, `comptes_criteres.json` ;
3. `python3 -I scripts/tirage.py … ; tirage2.py ; tirage3.py ; tirage4.py` (graine fixée ; les quatre feuilles ont été retrouvées à l'octet près par un second lancement) ;
4. jugement manuel : `feuille_annotation.tsv` (numéros) → `jugements.tsv` ;
5. `python3 -I scripts/analyse2.py DOSSIER` → `resultats_calculs.md`, `resultats_calculs.json` ;
6. `python3 -I scripts/assembler.py` → `lignes_marquees_detecteur.tsv`, `echantillon_jugements.tsv`.

Fichiers de ce dossier :
- `MESURE.md` (ce document), `SHA256SUMS.txt` ;
- `relations_genitives_annotees.tsv` (2 955 relations avec tous les drapeaux de critères) ;
- `lignes_marquees_detecteur.tsv` (2 605 lignes ; marquées par R_en, R1_fr, R2_fr) ;
- `echantillon_jugements.tsv` (526 relations jugées avec les drapeaux), `feuille_annotation.tsv`, `jugements.tsv`, `tirage1_appartenances.tsv`, `tirage3_appartenances.tsv`, `tirage4_appartenances.tsv` ;
- `resultats_calculs.md` / `.json` (tous les tableaux, y compris ceux qui ne sont pas repris ici), `comptes_criteres.json`, `comptes_extraction_index.tsv`, `ressources_meta.json` ;
- `scripts/` : `extraire_genitifs.pl`, `mesure_criteres.py`, `tirage.py`, `tirage2.py`, `tirage3.py`, `tirage4.py`, `detecteurs.py`, `analyse2.py`, `assembler.py`, `verif_qn.pl`.

**Une première version de l'analyse (`analyse_echantillons.py`) n'est pas versée** : elle ne reposait que sur les échantillons du tour 1, avec un estimateur du rappel incohérent (totaux et vrais positifs tirés séparément) ; ses résultats de précision (30 par critère) sont repris à l'identique au § 5.2.

### Empreintes complètes des entrées (sha256)

| fichier | sha256 |
|---|---|
| index requetes | `136477239259ec10b4f1092fc2fd8f0e981ce22f5b1d80435f3cc65020dc9307` |
| libelles_lus.pl | `da4e5bd926d3445170e289a6eefaf4a7df224d54336b798700f9d093d6bb4935` |
| morphosemantic-links.xls | `6fd954785e04295c62ab7dd81a802f4bc53ce90e39a1fa0e33e23cd3db99068b` |
| nombank.1.0.zip | `eb7c4228bdaf6d528630db60f818e53dd69d4ef7a5722f7066a920c0c7d90c76` |
| NOMLEX-plus-clean.1.0 | `1abb611d3e78f046b9601181d38b7214618cb1b38e6b024bdfffe4057575f224` |
| omw fra wn-data-fra.tab | `0e6a4761389f6bcf30872a477e5a6c00d6f4f1e5fc73b58d8bd7be68699dc648` |
| dbnary_trad.tsv | `0433314e7b5d37136aef83be3e337bf0088551b36ac0e36aea2b82c483130359` |
| WordNet data.noun | `489f145e0f68877c0be5bd0eb4117adaaac52f38f6204eb8d85dbe2158b614cc` |
| WordNet index.noun | `a490d99d93d017bf4822fe2f0ffa51fd73911ce271dc7535fade21f8814b5a04` |
| WordNet index.verb | `c7c79b558d787f1e31c6f8b3eeadb8fcbb26a64545ecc1241e21d9b61f95ee8e` |
| WordNet lexnames | `4767e2a1c6e68c1a93aa6b7c4ef7ebe9a815b50d7d5aac2788696f2cf3633bf1` |
| WordNet noun.exc | `2b5d675c380b39ecf595af9fa9d4e7feb1d58c643b0bff08c40ed5bfe41fab7a` |

---

## 11. Décisions à formuler pour la propriétaire (aucune n'est prise ici)

1. **Quel détecteur de sûreté ?** (a) R_en + R1_fr (1 753 lignes, rappel estimé 96–98 %, sans dépendance nouvelle sauf NOMLEX en anglais) ; (b) R_en sans C3 + R1_fr (1 676 lignes, rappel 94 % en anglais) ; (c) avec DBnary (1 872 lignes, rappel 96–98 %, dépendance CC BY-SA 4.0).
2. **NomBank / NOMLEX-PLUS** : l'intégrer au moteur exige une licence de redistribution confirmée (contact des auteurs). Ce n'est pas nécessaire pour le détecteur de sûreté.
3. **Liste fermée de lemmes ajoutés** (*mésaventure*, …) : un seul lemme de libellés répétitifs vaut 10 relations ; qui tient la liste ?
4. **Second juge** pour les 154 têtes O et les 30 D ou un échantillon de 100 N, avant d'écrire la règle déclarée (Q-B (b)).
5. **Le périmètre** : étendre la mesure aux prépositions autres que le génitif et aux noms d'agent ?
