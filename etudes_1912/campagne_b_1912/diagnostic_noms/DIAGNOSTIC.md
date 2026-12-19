# Diagnostic des défauts de compilation et de lecture des noms propres (campagne B, préparation des clés)

Rôle : `prolog-engineer` (diagnostic seul, aucun fichier du dépôt modifié). Date : 19/12/2026. Dépôt : `/home/user/oedipamaas`, `main`
au commit `16e54e63e5e9a9a5ded9e12fd32c8f1044573f44` (arbre propre avant et après : `git status` vide).
Entrée : les quatre constats D1 à D4 de `CLES_PRIORITAIRES.md` (§ 2.4, § 4.2, § 5), mesurés le 17/12 sur une base périmée du 15/12.
Tous les nombres ci-dessous sont mesurés sur la base construite pour ce diagnostic (§ 1), à partir de `main` ; chacun renvoie à un
fichier de `sorties/` (TSV) produit par un script de `scripts/`. Les expériences de correction se font dans des COPIES du dépôt sous le
brouillon (`experiences/*.diff` donne les différences avec `main`) ; rien n'est écrit dans le dépôt.

## 0. Résumé

| | Constat de départ | Verdict de la mesure | Cause | Étendue (base `main`) | Recommandation |
|---|---|---|---|---|---|
| D1 | appariements manqués (traits d'union, nom commun inclus, Baptist, Joseph of Arimathea) | **confirmé, 4 causes distinctes** | clé : `noms_propres.pl:21` garde le trait d'union ; lecture : `interpretation.pl:173` (tout PROPN, même minuscule, entre dans un nom), `:198` (« of » joint seulement avec un titre de saint), `:183` (« Baptist » est un `compound` d'un NOM, hors grappe) | 3 clés citées : JEAN BAPTISTE 110 notations fr (0 sous JEAN-BAPTISTE), MARIE MADELEINE 39 (0), RAPHAEL 10 fr / 5 en (0 sous ANGEL RAPHAEL) ; 75 clés fr et 14 clés en à trait d'union ; 801 clés fr et 1 117 clés en à plusieurs mots ; 168 clés « nom commun + clé » | clé v2 versionnée (pli du trait d'union, des tirets et de l'apostrophe typographique) ; lecture : majuscule exigée pour un mot de nom, jointure « NOM of LIEU » par WordNet |
| D2 | clés parasites dans les listes de noms | **confirmé** : 770 clés gardées (1,8 %) sont le complément d'un nom de relation (« père de Marie ») ; 74 clés de 5 notations viennent de mots clés qui nomment des membres d'un groupe ou des co-participants | `definitions.pl:486` (règle du nom unique, sans contrôle) et `:474` (mot clé « (St) » sans contrôle du nom) | 22 278 listes (11 147 en, 11 131 fr), 43 892 clés ; règle proposée (V6) : −1 038 clés, +0, aucune clé de notation perdue, 514 notations touchées | règle générale en deux volets (complément d'un nom de relation ; mots clés qui nomment plusieurs personnes), appliquée **après** le filtre existant (suppression pure) |
| D3 | notations à lettres doublées non compilées | **le constat est faux sur un point, vrai sur l'autre** : le prédicat exclut une lettre doublée de LA NOTATION (niveau `double(L)` d'Iconclass), jamais un nom entre parenthèses ; ISAAC, ANNE, MATTHEW ne sont pas exclus | `requetes_iconclass.pl:213` et `:726` | 5 607 notations exclues par construction (9 559 lignes, chiffre du dossier retrouvé) ; 2 171 notations à double lettre DANS le nom sont compilées normalement ; 1 386 notations de type `individu` exclues, dont 1 306 en 11HH | lever l'exclusion pour les seuls types `individu`/`recit` (mesuré : 0 effet de bord, 187 compilées + 2 585 partielles), **sous décision de la propriétaire sur le sens des lettres doublées** |
| D4 | pliage des accents, traits d'union conservés | **confirmé, avec deux défauts de plus** : le pli est asymétrique (minuscules/capitales) et ne couvre que 18 caractères | `noms_propres.pl:21-28` | `JÉRÔME` donne `JERÔME` (≠ `JEROME`) ; 88 lettres sur 94 non (ou à moitié) pliées ; 11 + 13 clés compilées non ASCII ; 22 clés fr finissent par `;` | clé v2 versionnée (avec D1) ; ne pas plier plus que la spécification (`cle_recherche`) sans décision |

**Par famille** : *compilation Iconclass (requêtes)* : D3 (`requetes_iconclass.pl`) et D2 (les listes de noms viennent de `definitions.pl`, lu par les requêtes) ; *lecture du texte (extraction des noms)* : D1-b (`interpretation.pl`) ; *normalisation des clés* : D1-a et D4 (`noms_propres.pl`, lue aussi par K et par le noyau).

**Décisions à prendre (escalades, § 7)** : (1) sens des lettres doublées pour un individu nommé (D3) ; (2) dégel de `normaliser_nom`
« figée pour T1/T2 » (`SPECIFICATION_K.md`, § 4) ou clé v2 versionnée (D1, D4) ; (3) statut des épithètes dans un nom
(« ATHANASIUS THE GREAT », « DOMINICAN », « CARMELITE », « ROMAN ») (D2). Les autres corrections sont techniques et sans invariant du noyau.

## 1. La base construite, et la lecture du moteur

**Emplacement : `/home/user/donnees/base_main_1912/`** (`/home/user/donnees/base` n'est pas touchée).

Construction (script : `scripts/construire_base_main_1912.sh`, journal : `sorties/construction_base.log`) :
`compiler_iconclass` (Iconclass `0595358b…`), `compiler_wordnet` (WordNet 3.0), `compiler_ressources` (liens morphosémantiques de Princeton,
SHA-256 `6fd95478…` = celui de la CI ; WOLF/OMW 1.4, `wn-data-fra.tab` SHA-256 `0e6a4761…` = celui de `tests/donnees_ci/MANIFESTE.json`),
`qcompile`, `construire_base` (six index), puis `reconstruire_chaine.pl --tout --udpipe --sans-registre` et `--controle` (« chaîne à jour »).
Durée totale 25 min 10 s (12:17:34 à 12:42:44 UTC) : libelles_lus 203 s, definitions_index 675 s, requetes_index 263 s. SWI-Prolog 11.0.3
(le poste ; la référence de la CI est 11.0.0). La première exécution de `commande.pl` sur cette base a écrit `requetes_index.qlf` et son empreinte dans le dossier (comportement documenté de la commande).

Résultat : `requete_compilee` 81 394 lignes (en 40 697, fr 40 697) : compilee 9 896, partielle 54 760, non_prise_en_charge 16 054, invalide 684.
Empreintes SHA-256 de tous les fichiers : `BASE_EMPREINTES_pl_json.sha256` et `BASE_EMPREINTES_qlf.sha256` (à côté de ce fichier). Les principales :
`libelles_lus.pl` `76153c67…`, `definitions_index.pl` `e991e440…`, `requetes_index.pl` `66f378d5…`.

**Écarts avec la base de production (déclarés, aucun repli silencieux)** :
- libellés lus par **UDPipe 1** (`--udpipe`, comme la CI) et non par Stanza (D18) : les analyses diffèrent de celles de la base intégrale ; les
  conclusions de ce diagnostic portent sur la chaîne de compilation, pas sur la justesse de l'analyseur. Les 81 394 lignes ne sont donc pas
  comparables ligne à ligne à celles du 15/12 ; les comptes de `CLES_PRIORITAIRES.md` sont retrouvés à 1 près (JEAN BAPTISTE 110 contre 109,
  MARIE MADELEINE 39, RAPHAEL 10 contre 9 ; lettres doublées 9 559 lignes, identique).
- **sans registre C14** (`--sans-registre`) : le registre des défauts de la ressource n'est pas à `/home/user/donnees/` ; 0 ligne porte
  `defaut_de_ressource`. Cela ne change aucune liste de noms (C14 agit sur les statuts) mais peut changer quelques statuts.
- WOLF vient du paquet `omw-1.4` de `nltk_data` (même octets que la référence, empreinte égale), les liens morphosémantiques de Princeton ; DBnary et AAT ne servent pas à cette chaîne.

**Lire un texte avec le moteur et obtenir les faits `nom`** :
```bash
export LC_ALL=C.UTF-8 OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
cd /home/user/donnees/campagne_b_1912/diagnostic_noms/scripts
swipl lire_noms.pl /home/user/donnees/base_main_1912 --texte="Saint Jean-Baptiste dans le désert." --langue=fr          # un texte
swipl lire_noms.pl /home/user/donnees/base_main_1912 --entree=../entrees/d1_d4_textes.tsv                             # ID<TAB>langue<TAB>texte par ligne
swipl lire_noms.pl BASE --texte="…" --langue=en --faits      # tous les faits du lecteur sur la sortie d'erreur
```
Sortie TSV : `id, langue, tête de l'entité, nom brut (nom/4), clé du moteur (normaliser_nom/2), identifiant d'assertion`. C'est le chemin de la commande
(`udpipe:analyser_lot`, `interpretation:interpreter/6`). La commande complète (noyau 0.4, K historique), pour voir quelles notations un texte déclenche :
`scripts/repro_commande.sh BASE LANGUE "TEXTE" 'REGEX_NOTATION'` (appelle `swipl oedipamaas/socle/commande.pl --base BASE --texte … --langue …`, JSON filtré par `jq`).
`OEDIPAMAAS_DEPOT` désigne la racine du dépôt (défaut `/home/user/oedipamaas`) : pour tester une copie corrigée, pointer vers elle.

Mesures de base réutilisables : `sorties/cles_requetes.tsv` (langue, clé, notations, compilee, partielle : 8 450 couples, en 4 261 clés, fr 4 189), `sorties/lignes_requetes.tsv`
(une ligne par ligne d'index : type, statut, première raison, nombre d'atomes `nom`), `sorties/d2_variante_0.tsv` (les 22 278 listes de noms), `sorties/d2_provenance.tsv`
(d'où vient chaque clé de chaque liste).

## 2. D1 : appariements manqués

### 2.1 Reproduction (lecture : `sorties/lecture_d1_d4.tsv`, `sorties/d1_analyses_udpipe.txt`)

| texte | faits `nom` du lecteur | clés | ce qui manque |
|---|---|---|---|
| « Saint Jean-Baptiste dans le désert. » (fr) | `Jean-Baptiste` | `JEAN-BAPTISTE` | la clé compilée est `JEAN BAPTISTE` (110 notations fr) |
| « Sainte Marie-Madeleine au pied de la croix. » (fr) | `Marie-Madeleine` | `MARIE-MADELEINE` | `MARIE MADELEINE` (39) |
| « The angel Raphael and Tobias. » (en) | `angel Raphael` | `ANGEL RAPHAEL` (3 notations) | `RAPHAEL` (5 en, 10 fr) ; le nom commun « angel » est dans le nom |
| « Saint John the Baptist preaching. » (en) | `John` et `Baptist` (deux noms) | `JOHN`, `BAPTIST` | `JOHN THE BAPTIST` (48 en) ; `BAPTIST` seul est une clé de 77 notations |
| « Joseph of Arimathea takes down the body of Christ. » (en) | `Joseph`, `Arimathea`, `Christ` | `JOSEPH`, `ARIMATHEA`, `CHRIST` | la notation est `11H(JOSEPH OF ARIMATHAEA)` ; **le texte déclenche `11H(JOSEPH)`, pas elle** (`sorties/d1_reproduction_commande.txt`) |
| même texte avec « Saint Joseph of Arimathaea » | `Joseph of Arimathaea` (un nom) | `JOSEPH OF ARIMATHAEA` | apparié : le titre de saint joint la grappe |
| « The Baptist in the wilderness. » | aucun nom : UDPipe l'étiquette NOM | | « le Baptiste » seul n'est pas une désignation |

Hypothèse du dossier « Joseph of Arimathea peut-être lu Joseph seul » : **confirmée** (et c'est pire : la notation à orthographe « Arimathaea » n'est pas appariée, `JOSEPH` l'est avec une autre).

### 2.2 Causes exactes

Elles sont de deux ordres, et il faut les séparer :

**(a) La normalisation des clés (famille « normalisation »).** `oedipamaas/socle/noms_propres.pl:21-23` (`normaliser_nom/2`) ne touche pas au trait d'union : `JEAN-BAPTISTE ≠ JEAN BAPTISTE`.
Iconclass écrit « Jean Baptiste (St) » (mot clé fr, sans trait d'union) mais aussi « Jésus-Christ » (492 notations fr sous `JESUS-CHRIST`, 2 sous `JESUS CHRIST`) :
la ressource n'a pas de convention ; l'analyseur sort `Jean-Baptiste` en un seul jeton (`flat:name`). Les deux formes de clé sont produites par le même `normaliser_nom` des deux côtés.
`normaliser_nom` est « figée pour T1/T2 » (`SPECIFICATION_K.md`, § 4) et lue par `K:cle_de_nom` (`k/cle_noyau.pl:11`, `k/connaissances_k.pl:367`, `k/compiler.pl:672`) : c'est le point unique de clé du noyau, des requêtes et de K.

**(b) La lecture du texte (famille « extraction des noms », `socle/interpretation.pl`).**
- `:173` `mot_du_nom/2` : tout mot étiqueté PROPN entre dans le nom, **même en minuscule** : UDPipe étiquette « angel » PROPN (`compound` de Raphael) ; d'où `angel Raphael`. Dans les libellés d'Iconclass lus, 248 formes distinctes sont des PROPN à initiale minuscule (`friar` 198 notations, `god` 152, `monk` 60, `abbess` 58, `river` 32 ; `sorties/d1_propn_minuscule.tsv`).
- `:183` `lien_de_grappe/1` et `:187-199` `dans_grappe/2` : un `compound` n'est joint que si sa tête est un mot du nom ; « Baptist » est `compound` du NOM « preaching » : hors grappe, donc un second nom.
- `:198` : « Joseph of Arimathea » n'est joint (`nmod` + `case of`) que si `titre_attache/2` : un titre de saint est attaché. Le commentaire du dépôt dit pourquoi : « Crucifixion de Rubens », « Sacrifice d'Isaac » doivent rester deux référents. C'est un choix de conception, pas un bogue, mais il laisse « Joseph » seul satisfaire les 256 notations fr / 252 en dont une liste contient `JOSEPH`.
Côté compilation, les libellés sont lus par `definitions.pl:340-353` (`noms/2`, `suite_propre/2`), qui joint « of/de » entre deux noms propres sans exiger de titre : les libellés disent donc `JOSEPH OF ARIMATHAEA` quand le texte dit `JOSEPH` + `ARIMATHEA`. La lecture des textes et celle des libellés n'ont pas la même règle de jointure.

### 2.3 Étendue mesurée (base `main`)

- Clés avec trait d'union dans les requêtes : **75 fr, 14 en** (sur 4 189 fr et 4 261 en) ; `JESUS-CHRIST` 492 notations, `HERMANN-JOSEPH` 30, `NOTRE-DAME-DE-LA-MERCI` 27, `SAINT-ESPRIT` 25, `AMON-RE` 17.
  Une seule clé existe sous les deux graphies (`JESUS CHRIST`/`JESUS-CHRIST`) : **replier le trait d'union ne crée aucune collision nouvelle dans le vocabulaire d'Iconclass compilé** (une classe de deux membres).
- Clés fr à deux mots fréquentes dont l'usage français est à trait d'union : `JEAN BAPTISTE` 110, `FRANCOIS XAVIER` 39, `JEAN NEPOMUCENE` 38, `JUDE THADEE` 36, `MARIE MADELEINE` 39 (`sorties/cles_requetes.tsv`) : le défaut dépasse les trois cas du dossier.
- 801 clés fr et 1 117 clés en à plusieurs mots (les candidates à une variante graphique).
- Clés « nom commun + clé » (premier mot nom commun de WordNet/WOLF, reste = autre clé) : **168** (en 149, fr 19) : `KING X` 58, `EMPEROR X` 8, `ARCHANGEL X` 3, `ANGEL RAPHAEL`… ; une partie légitime (ASH WEDNESDAY, EAST ASIA) : `sorties/d1_nom_commun_inclus.tsv` (mesure par candidats, non triée à la main).
- Motif « NOM de/of LIEU » dans les libellés : **1 175 notations** (964 motifs en, 507 fr ; `Catherine of Alexandria` 42, `Antony of Padua` 36, `Mary of Egypt` 31…) : `sorties/d1_nom_de_lieu.tsv`.

### 2.4 Options et effet attendu

| option | où | effet | sûreté / invariants |
|---|---|---|---|
| **A1 : clé v2** : `-`, `‐‑–—` et l'apostrophe `’` ramenés à l'espace ou à `'` dans `normaliser_nom` (dégel) | `noms_propres.pl` | `JEAN-BAPTISTE`=`JEAN BAPTISTE`, 89 clés réécrites, 1 paire fusionnée dans Iconclass | surgénération : aucune mesurée dans Iconclass ; **touche l'invariant « figée pour T1/T2 »** et toutes les clés de K (INV-N1) : reconstruire definitions, requêtes, K ; décision |
| **A2 : fermeture à la compilation** : ajouter à chaque liste de noms `nom(…)` la variante trait d'union ↔ espace | `definitions.pl`/`requetes_iconclass.pl` et le compilateur de K | JEAN BAPTISTE ajoute JEAN-BAPTISTE | non invasif ; double la taille de 1 918 clés multi-mots ; la clé reste asymétrique côté texte |
| A3 : tolérance à l'appariement dans le noyau | `satisfaction.pl` | | **touche le noyau** : écartée |
| **B1 : majuscule exigée** pour un mot de nom (sauf particules `of de du van von d'`) | `interpretation.pl:173` | « angel Raphael » devient `Raphael` (+ type `angel`) ; 248 formes de libellés | réduit les faux noms ; une clé de moins là où le mot est un type |
| B2 : jointure « NOM de/of LIEU » (sens de lieu de WordNet, `noms_propres:sens_de_lieu/1`) sans titre | `interpretation.pl:198` | `Joseph of Arimathea`, `Catherine of Alexandria` jointes ; « Sacrifice d'Isaac », « Crucifixion de Rubens » (Isaac, Rubens non lieux) restent séparées | surgénération faible (le nom joint est plus spécifique) ; 1 175 notations de libellés ont le motif ; à mesurer sur textes réels |
| B3 : « le Baptiste » comme désignation | lecteur | | **décision conceptuelle** (Q-R11 : occurrence lexicale ≠ désignation d'un référent) : différer |

**Recommandation D1.** (1) Une clé v2 unique, **versionnée** (la spécification le prévoit : « les index sont reconstruits avec ces clés, et versionnés »), dans `noms_propres.pl`,
lue par les trois consommateurs (requêtes, noyau par `cle_noyau.pl`, compilateur de K) ; T1/T2 garde la v1 par un paramètre. (2) Si le dégel est refusé : A2. (3) B1 et B2
sont des corrections de lecture indépendantes, sans toucher aux clés ; B2 est à mesurer sur des descriptions réelles avant d'être adopté (le banc ne l'exerce pas).
Pour le relecteur humain : poser `JEAN BAPTISTE`, `JEAN-BAPTISTE`, `JOHN THE BAPTIST` comme clés d'une même famille en attendant (`CLES_PRIORITAIRES.md`, § 4.2), et noter que `ANGEL RAPHAEL`/`ARCHANGEL RAPHAEL` sont des lectures fausses de `RAPHAEL`.

## 3. D2 : clés parasites dans les listes de noms

### 3.1 Reproduction

`sorties/d2_reproduction_commande.txt` (commande complète, noyau 0.4) :
- « Le Christ en croix. » (fr) déclenche `11H(JOSEPH)` (compilee, conditionnel, `designation_supposee(…,'CHRIST',['CHRIST'])`).
- « A view of Paris with a bridge. » (en) déclenche `11H(DENIS)` (`PARIS`) ; « Mary and the child. » (en) déclenche `11H(JOACHIM)` (`MARY`).
- « Saint Georges et le dragon. » (fr) déclenche `11H(FOURTEEN HOLY HELPERS)` (partielle, conditionnel) par `GEORGES`.
Le statut est « conditionnel » (le noyau pose `designation_supposee` : P6/P7, une clé n'est pas une preuve d'identité) : la surgénération est donc visible mais atténuée ; elle pèse sur la liste des candidats et sur la revue humaine.

### 3.2 D'où viennent les clés (`scripts/d2_provenance.pl`, `sorties/d2_provenance.tsv`, `sorties/d2_bruts.tsv`)

Le rejeu des cinq sources de `definitions.pl:421-436` (`conditions(individu, …)`) redonne **exactement** les 22 278 listes stockées dans `definitions_index.pl` (contrôle intégré, erreur sinon). Sources (nombre de clés, en / fr) :

| source | ce qu'elle est | en | fr |
|---|---|---|---|
| `notation` | le nom entre parenthèses de la notation (`11H(JOSEPH)` → JOSEPH) | 10 400 | 10 384 |
| `segment` | noms propres du premier segment du libellé (avant `:` ou `;`), après le filtre `noms_de_la_personne/3` | 9 694 | 10 233 |
| dont `regle_un` | gardé parce que c'est le **seul** nom du segment (`definitions.pl:486`) : **aucun contrôle de rapport avec la notation** | 3 868 | 7 308 |
| dont `regle_mot` | gardé parce qu'il partage un mot de 4 lettres avec la notation (`meme_personne/2`, `:489`) | 625 | 274 |
| `variante` | variante entre parenthèses du libellé (« Denis (Dionysius) ») | 1 145 | 987 |
| `mot_cle` + `titre_st` | mot clé d'Iconclass « Nom (St) » ; **gardé sans contrôle du nom** (`definitions.pl:474-476`) | 508 / 430 | 508 / 430 |
| `autre_langue` | mêmes sources dans le libellé de l'autre langue (`autre_langue/3`, `:543`) | 10 000 | 9 878 |

Les trois cas du dossier se lisent dans les données : `11H(JOSEPH)` : CHRIST = `regle_un` du segment `the foster-father of Christ` (premier segment, avant la virgule) en en, `autre_langue` en fr ;
`11H(JOACHIM)` : MARY = `regle_un` (« the father of Mary ») ; `11H(DENIS)` : PARIS = `regle_un` (« the bishop of Paris, Denis (Dionysius) » : le premier segment est « the bishop of Paris ») ;
`11H(FOURTEEN HOLY HELPERS)` : 25 noms **tous** `mot_cle,titre_st` : les mots clés « Barbara (St) », « Blaise (St) »… de la notation de groupe sont pris pour des noms du groupe.

### 3.3 Les mécanismes de pollution, mesurés

| mécanisme | clés | fichier |
|---|---|---|
| **M1 complément d'un nom de relation** : un nom propre précédé de `of/de/du/des/d'` dont le mot précédent n'est pas propre (« father **of Mary** », « bishop **of Paris** », « king of England ») et gardé par `regle_un` ou la jointure | **770 gardées** (en 523, fr 247) ; 102 déjà écartées par le filtre à plusieurs noms | `d2_contexte.tsv` (contexte de chaque nom : `debut`, `apres_commun`, `complement`) |
| **M2 mots clés « Nom (St) » qui nomment plusieurs personnes** (groupe : les membres ; scène : les co-participants) | **75 notations** ont, dans une langue, des mots clés de ≥ 2 personnes distinctes (`d2_groupes_mots_cles.tsv` : 11 à ≥ 3 noms, dont FOURTEEN HOLY HELPERS 14, 60 à 2 noms dont 8 paires « A & B ») ; **5 notations** en gardent des clés dans leur liste (74 clés : FOURTEEN HOLY HELPERS 50, JEROME 122, ELISABETH…) | `d2_groupes_mots_cles.tsv`, `d2_variante_4.tsv` contre `d2_variante_6.tsv` |
| M3 listes de subdivisions qui ont des clés que la personne de base n'a pas | 598 listes sur 18 756 sous-notations ; 8 clés sont le nom d'une autre notation | |
| M4 mot commun ou adjectif de nationalité lu comme nom (ROMAN 50, CARMELITE, DOMINICAN, CARTHUSIAN) | 772 clés « mot commun » (`d2_mots_communs.tsv`, **bruité** : BARBE, GUI, ANNE, COME sont des prénoms) | |
| M5 libellés fr/en de la ressource **désalignés** (`95B(DANAE)` fr « (histoire d') Érigone », `95B(HECUBA)` fr « Héro et Léandre », `95B(MINYAN WOMEN)` fr « Niobé ») | non dénombré : la clé vient du libellé de l'autre langue ; c'est un défaut de la ressource, non de la compilation | `d2_bruts.tsv`, libellés d'Iconclass |
| M6 groupes à clés propres légitimes (COSMAS & DAMIAN : COSMAS, DAMIAN, COME, DAMIEN) | 5 clés (liste la plus longue hors groupe) | disjonction : un seul membre suffit pour le groupe (question de sens, § 7) |

Distribution des tailles : 6 955 listes à 1 clé, 9 648 à 2, 5 143 à 3, 496 à 4, 36 à 5 ou plus (dont les deux listes de 26 clés).

### 3.4 Règle générale proposée (aucune liste d'exceptions)

**Une clé n'est un nom de la personne que si elle l'identifie : elle ne doit pas être le complément d'un nom de relation, ni le nom d'une autre notation d'individu.**
- **R-C (syntaxique).** Dans le premier segment (et celui de l'autre langue), exclure un nom propre introduit par un lien (`of`, `de`, `du`, `des`, `d'`, `von`, `van`, `da`, `di`) dont le mot précédent n'est pas un nom propre, **sauf** s'il est (ou partage un mot de 4 lettres avec) le nom de la notation. Appliquée **après** le filtre `noms_de_la_personne/3` (suppression pure) : sinon, en retirant d'abord un nom d'une liste à plusieurs noms, la règle du nom unique en retient un autre (+182 clés parasites mesurées : CARMELITE 40, « I » 24…).
- **R-K.** Si les mots clés anglais « Nom (St) » d'une notation désignent **au moins deux personnes** (noms sans mot commun de 4 lettres), la notation n'est pas celle d'une seule personne : ces noms (et leurs traductions) sont ceux des membres ou des co-participants, pas du référent ; on ne les ajoute pas à sa liste. La paire « A & B » est exclue de la règle (§ 7, question M6 : ses deux membres sont-ils des noms de la paire ?). Une corroboration obligatoire de **tous** les mots clés (variante V3 testée) est **trop forte** : elle retire des traductions légitimes (BARNABE, BENOIT, DOMINIQUE, ERASME, 171 clés de plus que R-C).

### 3.5 Effet mesuré (copie de travail, `experiences/d2_definitions_experience.diff`)

`scripts/d2_variantes.pl` recalcule les 22 278 listes avec chaque variante (V0 = `main`, identique à l'index stocké : contrôle `cmp`) :

| variante | clés retirées | clés ajoutées | clé de notation perdue | liste vide |
|---|---|---|---|---|
| V1 (R-C avant filtre, si la notation a un nom) | 964 | **182** | 0 | 0 |
| V2 (R-C avant filtre, toujours) | 990 | **182** | 0 | 0 |
| V3 (corroboration obligatoire des mots clés, sans R-C) | 1 211 | 182 | 0 | 0 |
| V4 (R-C après filtre, si la notation a un nom) | 964 (en 524, fr 440) | 0 | 0 | 0 |
| V5 (R-C après filtre, toujours) | 990 | 0 | 0 | 0 |
| **V6 (V4 + R-K, paires « A & B » exclues)** | **1 038** (en 561, fr 477) | **0** | **0** | **0** |
| V7 (V4 + R-K, au moins trois personnes) | 1 014 | 0 | 0 | 0 |

V6 : 942 listes changent, 446 passent de plusieurs clés à une seule, 514 notations touchées ; les listes à 5 clés ou plus passent de 36 à 30.
`11H(JOSEPH)` : `JOSEPH | JOSEPH DE NAZARETH` ; `11H(JOACHIM)` : `JOACHIM` ; `11H(DENIS)` : en `DENIS | DIONYSIUS`, fr `DENIS` ; `11H(FOURTEEN HOLY HELPERS)` : `FOURTEEN HOLY HELPERS` seul (50 clés retirées par R-K : les noms des membres, anglais et français). `COSMAS & DAMIAN` est inchangée (paire).
**Mesure de bout en bout (V6 recompilée jusqu'à `requetes_index`, copie de travail ; `sorties/lignes_requetes_d2v6.tsv`, `d2_v6_lignes_changees.tsv`, `d2_reproduction_commande_v6.txt`).**
Sur les 81 394 lignes, **81 381 gardent leur statut** ; 13 changent : 11 passent de compilee à partielle (`personne_heritee_non_liee` ×8, `collision_de_soeurs` ×2, `divergence_des_langues` ×1 : la personne héritée d'une sous-notation n'a plus la clé retirée, la requête devient prudente) et 2 passent de partielle à compilee
(`11H(FOURTEEN HOLY HELPERS)` en et fr : la raison `groupe_lu_comme_union` disparaît avec les 25 noms de membres ; la notation exige maintenant le nom du groupe). Les quatre faux positifs reproduits au § 3.1 **disparaissent**
(« Le Christ en croix. » ne donne plus `11H(JOSEPH)` ; « A view of Paris… » plus `11H(DENIS)` ; « Mary and the child. » plus `11H(JOACHIM)` ; « Saint Georges et le dragon. » plus `11H(FOURTEEN HOLY HELPERS)`), tandis que `11H(GEORGE)` reste (conditionnel).
Nombre de notations par clé (base → V6) : `CHRIST` en 600 → 575, fr 271 → 246 ; `MARY` en 294 → 264, fr 30 → 0 ; `PARIS` en 76 → 43 ; `GEORGES` en 51 → 40 ; `JOSEPH` inchangé (252, 256).

**Sûreté.** Suppression pure : aucune clé n'est ajoutée, donc aucune surgénération nouvelle ; au pire un code n'est plus *candidat* par un nom parasite. Le risque inverse (rappel) :
une clé retirée à tort qui était un vrai nom. Les clés retirées sont dominées par des toponymes et des noms de parents (MARY 60, GENEVA 58, MARTHA 56, ENGLAND 56, CHRIST 48, FLORENCE 46, VERONA 44…), jamais
la clé de la notation (0 perdue, mesuré) ; aucune liste ne devient vide. Un échantillon exhaustif n'a pas été relu à la main ; les relecteurs de la campagne B peuvent le faire sur `d2_variante_0.tsv` contre `d2_variante_4.tsv`.
Invariants du noyau : aucun (changement de compilation, `designe`/`exhaustif` inchangés ; INV-K5 n'est pas concerné).
Coût : `definitions_index` (675 s) puis `requetes_index` (263 s) à reconstruire. Une erreur de mon propre protocole a été trouvée et corrigée en cours de route : une première série V4/V5 laissait la corroboration de V3 active (1 185 clés retirées) ; les nombres ci-dessus sont ceux de la série corrigée (V4 : 964).

## 4. D3 : lettres doublées

### 4.1 Ce que le prédicat exclut exactement

`requetes_iconclass.pl:213` : `pas_pris_en_charge(N, _, lettres_doublees) :- lettres_doublees(N), !.`, dernière clause après `cle`, `gabarit_a_remplir`, `type(rubrique|attribut|concept|inconnu)`.
`requetes_iconclass.pl:726-727` : `lettres_doublees(N)` : une capitale non chiffre **répétée**, et **aucune parenthèse avant elle**. Le test `append(Av, [A,A|_], Cs), \+ ( member(X, Av), X == 0'( )` écarte
exactement les doubles situés dans le nom entre parenthèses.
**Vérification exhaustive** (`scripts/d3_double_structurel.pl`, `sorties/d3_textuel_vs_structurel.tsv`) : sur les 40 716 notations d'`iconclass.qlf`, le prédicat textuel et le niveau structurel `double(L)` de
`notation:analyser/2` (grammaire de la notation, `notation.pl:8`, `:132`) **coïncident sans écart** : 5 607 notations des deux côtés. Le prédicat est donc exactement « la notation a un niveau à lettre doublée » ; le sens d'Iconclass, pas un test de graphie.

Le constat de départ (« tout nom entre parenthèses qui contient deux capitales identiques (ISAAC, ANNE, MATTHEW) ») **est faux** :
- 2 171 notations ont une lettre doublée **dans le nom seulement** et aucune dans le préfixe : toutes compilées normalement (`11H(MATTHEW)` compilee ; sur les lignes en de ces notations : 402 compilee, 866 `aspect_non_lie_a_la_personne`, etc.) ; **0** porte la raison `lettres_doublees` (`sorties/d3_notations.tsv`, colonne `doublee_dans_parenthese`).
- les 2 035 notations `11HH(…)` sont exclues à cause de `HH`, pas du nom : `11H(...)` est « male saints (with NAME) », `11HH` est « female saints » (Iconclass, `txt/en`). 313 notations ont des doubles dans le préfixe **et** dans le nom.

### 4.2 Pourquoi il a été écrit

Introduit au commit `3680406` (25/11/2026, « C3 mesuré contre 200 requêtes de référence annotées à part : familles corrigées (lettres doublées, …) », section 45/200 notations) ; commentaire du dépôt :
« une section à lettres doublées (31AA : figure féminine ; 25FF : fabuleux ; 48CC, 25HH…) : **le trait que la lettre doublée déclenche n'est pas dans le libellé de la notation ; sans lui la requête est trop faible** ».
Le cahier des charges (`CAHIER_DES_CHARGES.md`, T10 ; `docs/PLAN_V1.md`, C8 point 3 ; `CONCEPTION.md`, ligne « lettre doublée ») fixe la règle : « trait déclencheur de la section (féminin, opposé, plein air, fabuleux, variante) **exigé**, sinon le jumeau simple ». Sans ce trait, la requête
de « `25FF32(BLACKBIRD)` : *song-birds: blackbird - FF - fabulous animals* » serait « blackbird » : un merle ordinaire établirait un merle fabuleux. **La mesure confirme la raison** (§ 4.4, variante 3).
Les autres prédicats du même nom (`definitions.pl:510`, `fidelite.pl:420`) sont une autre chose : une *partie de libellé* de ≤ 3 lettres majuscules (« - AA - »), pas une notation.

### 4.3 Étendue

- 5 607 notations (120 sections ; 11HH 2 035, 31AA 646, 25FF 342, 25GG 198, 48CC 154, 25HH 136, 44BB 120, 31EE 112, 11DD 74…) ; **9 559 lignes d'index** sous la raison `lettres_doublees` (en 4 782, fr 4 777), nombre du dossier retrouvé ; les 1 655 autres lignes de ces notations ont une raison antérieure (clé, gabarit à remplir, type).
- par type (lignes, par langue) : classe 1 639 / 1 635, scène 1 716 / 1 715, **individu 1 386 / 1 386**, genre 41 / 41.
- Individus nommés exclus : **1 386** par langue (94 noms nus, 1 292 subdivisions typées individu) ; 11HH 1 306, 82AA 38, 12LL 16… À titre de comparaison, les individus 11H(…) non exclus : 388 compilee, 3 162 partielle, 565 non prise en charge.
- Conséquence pour la campagne B : les clés de saintes (F12 Marie-Madeleine, F16 Anne, F21 Marguerite) n'ont aujourd'hui **aucune notation `11HH(...)` compilée** (la désignation par nom n'y a aucun effet) ; ex. `MARY MAGDALENE` en 36 notations, 0 compilee ; `BARBARA` 31/0.

### 4.4 Options, mesurées (copie `experiences/d3_requetes_iconclass_experience.diff`, index complet recompilé, 3 variantes × 4 min)

| variante | levée pour | lignes levées → statut | effet sur les autres lignes |
|---|---|---|---|
| **V1** | types `individu` et `recit` | 2 772 : **187 compilee, 2 585 partielle**, 0 non prise en charge (en : 95 / 1 291 ; fr : 92 / 1 294) | **aucun changement** de statut hors lignes levées (comparaison ligne à ligne, 81 394 lignes) |
| V2 | V1 + toute notation à nom entre parenthèses | + classes : 548 → compilee, 181 partielle ; + scènes : 61 compilee, 1 360 partielle | aucun ; **609 lignes de plus en compilee SANS le trait déclencheur** (25FF32(BLACKBIRD), 25GG3(OAK)…) |
| V3 | toutes | 601 classes et 67 scènes en compilee | montre ce que l'exclusion évite |

Avec V1, `11HH(BARBARA)`, `11HH(MARY MAGDALENE)`, `11HH(CATHERINE)`, `11HH(MARGARET)` passent compilee ; « Sainte Barbara dans sa tour. » déclenche `11HH(BARBARA)` en conditionnel (`sorties/d3_reproduction_commande_v1.txt`, copie de travail) ; « Marie-Madeleine au pied de la croix. » ne déclenche rien tant que D1 n'est pas levé (la même phrase avec « Marie Madeleine » oui).
Les clés de saintes gagnent des notations : `MARIE MADELEINE` 39 → 62 fr, `BARBARA` 31 → 62 en, `ANNA` 50 → 80 en, `MARGARET` 30 → 54 en.

**Sûreté de V1.** Un individu nommé est défini par son nom : le trait « féminin » de 11HH ne restreint rien de plus que l'individu (le libellé de `11HH(BARBARA)` ne dit pas « female » non plus). Ce n'est **pas** le cas des classes et des scènes (V2), où la lettre doublée est la distinction de la notation.
Reste un risque propre aux noms : `11HH(...)` et `11H(...)` n'ont pas le même sexe, un nom ambigu (ANNE) est déjà ambigu dans 11H ; la désignation reste `designation_supposee`. Invariants du noyau : aucun (requêtes seules, 4,5 min de recompilation).

**Recommandation D3.** V1, **après décision de la propriétaire** : le sens d'une lettre doublée pour un individu nommé (« la lettre n'ajoute rien à un nom ») est une décision de sémantique d'Iconclass, pas un détail de compilation. Alternative prudente si la décision tarde : compiler ces lignes en `partielle` avec une raison propre
(`lettre_doublee_trait_implicite`) : le candidat existe, l'établissement non. Ne rien lever pour classes, genres, scènes.

## 5. D4 : normalisation `normaliser_nom/2`

### 5.1 Ce qu'elle fait, exactement (`noms_propres.pl:21-28`)

`atom_codes` → chaque lettre de la table `accent/2` (18 cas : é è ê ë à â î ï ô ö ù û ü ç et É È À Ç) est remplacée → `upcase_atom` → `normalize_space`. Deux défauts de plus que le dossier :
1. **le pli précède la mise en capitales** : la table ne contient que des lettres minuscules (hormis 4 capitales) : `Pâris` → `PARIS` mais `PÂRIS` → `PÂRIS` ; `Jérôme` → `JEROME` mais **`JÉRÔME` → `JERÔME`** (≠ `JEROME`) ; `Île` → `ÎLE`. Les titres en capitales sont courants dans les descriptions ;
2. la table est étroite : sur les 94 lettres minuscules latines de U+00C0 à U+017F ayant une capitale, **6 sont pliées en toutes casses** (à ç è é ı ſ), **10 seulement en minuscule** (â ê ë î ï ô ö ù û ü), **78 jamais** (á ä å æ ñ ó ú ý ø œ č š ž ł…) : `Œdipe` → `ŒDIPE` ≠ `OEDIPE` (`sorties/d4_table_pliage.tsv`, `d4_batterie.tsv`).
3. aucun traitement du trait d'union (D1), des tirets `‐ ‑ – —`, de l'apostrophe `’` (`JOSEPH D’ARIMATHIE` ≠ `JOSEPH D'ARIMATHIE`), ni de la ponctuation de jeton (`Jérôme;` → `JEROME;`).

### 5.2 Étendue

- **Accents** : `PARIS` (Pâris, Paris) : seul cas notoire ; sur 10 004 formes propres distinctes des libellés lus, **51 groupes** de formes qui ne diffèrent que par l'accent reçoivent la même clé (50 fr, 1 en) : variantes d'un même nom pour la plupart (`leucothoé`, `leucothoë`, `venus`/`vénus`, `saul`/`saül`) ; homographes vrais : PARIS, LAIS/LAÏS (`sorties/d4_collisions.tsv`).
  Le dossier a donc raison : Pâris et Paris sont fusionnés ; la spécification (`SPECIFICATION_K.md`, § 4) le sait : « `Pâris` n'a la même clé que `Paris` que par la clé historique ».
- Lettres non pliées dans les clés compilées : **11 clés en et 13 clés fr** contiennent encore une lettre non ASCII (SÄCKINGEN 27 notations, PEÑAFORT 27, RAYMOND DE PEÑAFORT 31, MÜNCHAUSEN, LÖWE…).
- Ponctuation de jeton : **22 clés fr** finissent par `;` (« Jésus; », 48 couples clé-notation) : l'analyseur colle le `;` de fin de libellé au dernier mot (`libelles_lus.pl`, `'Jésus;'`). Les clés à virgule (`BRUTUS, L.J.`) sont légitimes (nom de notation d'Iconclass).
- Texte : toute description écrite en capitales avec un accent circonflexe, un tréma ou une ligature ne s'apparie pas.

### 5.3 Options

| option | effet | invariants / sûreté |
|---|---|---|
| **N1 : corriger la fonction** : plier **après** `upcase_atom` (capitales et minuscules), via la décomposition NFD sans marques (ou une table complète), `œ→OE`, `æ→AE`, `’→'`, tirets → trait d'union | `JÉRÔME`=`JEROME`, `Œdipe`=`OEDIPE` ; fusionne Pâris/Paris comme avant (inchangé) | `normaliser_nom` « figée pour T1/T2 » : **dégel**, toutes les clés indexées changent ; mêmes conséquences que D1-A1 |
| **N2 : clé v2 versionnée** (avec D1-A1), v1 conservée pour T1/T2 ; `K:cle_de_nom` → v2 | tout ce qui précède, sans casser la baseline historique | recommandé ; INV-N1 (collisions rapportées, pas fusionnées) à contrôler sur K |
| N3 : adopter `cle_recherche` de la spécification (casse pliée, aucun retrait de diacritique) | sépare Pâris et Paris (clé `pâris` ≠ `paris`) | **décision conceptuelle** : sépare `JEROME`/`JÉRÔME` accentués des textes, exige que K porte les formes accentuées : plus lourd ; non recommandé avant des textes réels |
| N4 : retirer la ponctuation finale d'un jeton PROPN à la lecture des libellés | 22 clés | local à `libelles_iconclass.pl`/lecture ; à faire avec la chaîne |

**Recommandation D4.** N2 avec D1 (une seule v2 : trait d'union, apostrophe, pli complet et symétrique), en gardant la fusion historique Pâris/Paris et en la documentant ; ne pas passer à `cle_recherche` sans corpus. N4 en parallèle.

## 6. Cas non couverts, limites

- Les comptes viennent d'une base à **UDPipe 1**, sans registre C14 ; la base de production (Stanza) peut différer sur la lecture des libellés (D1-B, D2-M1) ; la **direction** des défauts est établie, pas leur nombre exact en production.
- Aucun texte réel : le banc de développement n'a pas été relu ici ; la fréquence réelle de « Jean-Baptiste », « Joseph of Arimathea », « Œdipe » dans de vraies descriptions n'est pas mesurée (la mesure porte sur le vocabulaire des libellés et sur quinze phrases écrites pour le diagnostic : `entrees/d1_d4_textes.tsv`).
- M4 (mots communs lus comme noms) n'est pas réglé par une règle : le critère « mot commun de WordNet » confond des prénoms (BARBE, GUI, ANNE). M5 (libellés fr/en désalignés) relève du registre des défauts de la ressource (C14), pas du compilateur.
- D2 : la règle R-C est syntaxique et ne traite que les prépositions listées ; « Antony **of Padua** » est déjà joint (nom propre avant le lien : `apres_propre`, 2 cas).
- L'extension aux **sous-notations** (heritage de `personne(Ks)`) n'est pas mesurée séparément ; elle suit la liste de la personne de base.
- Le K compilé de la campagne B (individus, `designe`) n'est pas dans cette base : l'effet sur `designe` et sur INV-N1 se mesure sur K, pas ici.
- Non mesuré : l'effet de D2-V4 sur la liste des candidats d'un texte réel au-delà des quatre reproductions ; l'effet de B2 (jointure de lieu) sur des textes.

## 7. Escalades

1. **Sens des lettres doublées pour un individu nommé** (D3) : décision de la propriétaire sur la sémantique d'Iconclass ; options V1 (lever) ou `partielle` ; classes et scènes inchangées.
2. **Dégel ou version de `normaliser_nom`** (D1, D4) : l'invariant « figée pour T1/T2 » (`SPECIFICATION_K.md`, § 4) est touché par toute correction de clé ; il touche aussi `K:cle_de_nom`, le compilateur de K et tous les index.
3. **Épithètes dans un nom** (D2) : « ATHANASIUS THE GREAT », « FRANCIS OF ASSISI » (gardés), « DOMINICAN », « CARMELITE », « ROMAN » (adjectifs) ; le groupe COSMAS & DAMIAN comme disjonction de ses membres. La règle R-C ne tranche pas ces cas.
4. **Statut de B3** (« le Baptiste » : occurrence lexicale ou désignation) : à renvoyer à Q-R11.

## 8. Fichiers

Les trois bases expérimentales (`base_d3_v1`, `base_d3_v2`, `base_d3_v3`, `base_d2_v6` : liens vers la base `main`, sauf `requetes_index.pl`/`definitions_index.pl` recompilés par la copie) et les deux copies de travail du dépôt sont dans le brouillon, `/home/user/brouillons/prolog-engineer_diagnostic_noms_b/` (non conservées comme données).


Scripts (`scripts/`) : `construire_base_main_1912.sh`, `lire_noms.pl`, `repro_commande.sh`, `d2_repro.sh`, `mesure_cles_requetes.pl`, `d1_nom_commun_inclus.pl`, `d1_nom_de_lieu.pl`,
`d1_propn_minuscule.pl`, `d2_provenance.pl`, `d2_contexte.pl`, `d2_variantes.pl`, `d2_mots_communs.pl`, `d3_doubles_notations.pl`, `d3_double_structurel.pl`, `lettres_doublees_depot.pl` (extrait du dépôt),
`d4_table_pliage.pl`, `d4_batterie.pl`, `d4_collisions_accents.pl`. Sorties (`sorties/`) : un TSV par script ; `experiences/*.diff` : les deux copies de travail. Empreintes : `MANIFESTE.sha256` (scripts, sorties, expériences).
Entrées : `entrees/d1_d4_textes.tsv`. Langage : Prolog (scripts d'analyse du moteur, `docs/ARCHITECTURE_LANGAGES.md`, § 5) ; shell et `jq` pour la commande ; aucun Python hors outils de la base déjà existants.
