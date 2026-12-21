# Campagne B, lot 1 : mesure avant / après (D2, D1b), 20 et 21/12/2026

Rôle : python-engineer (Sonnet 5.5). Mesure seule : aucun fichier du dépôt, de `wt-lot1`, des bases ni du corpus n'a été modifié ; rien n'est commité.
Spécification : `../SPEC_LOT1.md` § 3. **Aucune référence n'est disponible** : les jugements du § 5 sont des lectures (libellé de la notation, extrait du texte), pas des mesures de justesse.
Prérequis d'exécution : `LANG=C.utf8 LC_ALL=C.utf8`, UDPipe 1, noyau 0.4, K historique, genre inconnu, délai de la commande 30 s par document (défaut).

## 0. États comparés et ce qui a été fait exactement

| état | code (copie dans le brouillon, empreintes dans `code_hashes/`) | base |
|---|---|---|
| **avant** | `ec1dec2b` (commit de départ de `wt-lot1`), extrait par `git archive` (le dépôt n'a pas été touché) | `/home/user/donnees/base_main_1912/` |
| **d2seul** | copie de `wt-lot1` avec `interpretation.pl` de `ec1dec2b` (D1b absent) | `lot1/base_lot1_d2seul/` |
| **apres** (D2 + D1b) | copie de `wt-lot1` (non commité) | `lot1/base_lot1/` |

Écarts à signaler :
1. **Code « main » = `ec1dec2b`, non `origin/main` (`64837c01`)** : `origin/main` a un `interpretation.pl` très différent (+615 lignes), qui aurait mêlé d'autres changements à ceux du lot. `ec1dec2b` est le parent exact des modifications du lot ; ses `definitions.pl`, `fidelite.pl` et `interpretation.pl` sont ceux dont la base `base_main_1912` a été construite.
2. **`base_main_1912` est jugée périmée par le code `ec1dec2b`** (`index_perime`) : sa chaîne a été produite avec un `oedipamaas.pl` et un `protocole.pl` plus anciens (le reste du code est identique). Elle est lue avec `OEDIPAMAAS_INDEX_PERIME=accepter` (avertissement de la commande). Les deux autres bases se chargent sans cette option. La différence ne porte que sur ces deux fichiers (commande, protocole), identiques dans les trois états de la mesure ; je n'ai pas reconstruit une base « avant » pour le vérifier.
3. **Banc de développement v3 (1 494 éléments) introuvable** dans `/home/user/donnees/` et `/mnt/project-files/donnees_1912/` (seul `bancs_phase1/v3/precision_codage_libre` y figure : c'est le banc de précision c5, 200 fiches, pas le banc des 1 494 éléments). Je ne l'ai pas cherché ailleurs (consigne). **La mesure porte sur l'échantillon réel seul** (4 000 textes : 2 000 Joconde, 1 000 AIC, 1 000 Cleveland).
4. La commande est lancée **par blocs de 50 documents, un processus par état, trois états en parallèle**, dans un ordre mélangé (graine 20261220) ; le texte envoyé est celui de `hyp_noyau.py` (titre + « . » + description + « . » + précisions). Un bloc dont le processus est mort (pile de 1 Go, manifeste) est relu depuis le fichier `.partiel` puis les documents manquants sont relancés. Détail : `journaux/`, `scripts/lancer_commande.py`.
5. Les faits `nom` sont lus par `priorites_reelles/outils/lire_corpus.py` (un texte par appel), pour **avant** et **apres**. L'état **d2seul** a le même `interpretation.pl` que **avant** (empreinte identique) : sa lecture est donc celle d'avant, non relancée.

## 1. Faits `nom` changés (lecture du texte, avant → après ; 4 000 textes lus, 0 échec)

| langue | faits avant | faits après | identiques | modifiés | disparus | apparus |
|---|---|---|---|---|---|---|
| fr (2 000 textes) | 6 901 | 6 766 | 6 717 | 39 (39 textes) | 145 (105 textes) | 10 (8 textes) |
| en (2 000 textes) | 14 458 | 14 390 | 14 097 | 229 (181 textes) | 132 (117 textes) | 64 (52 textes) |

(`tables/faits_nom_resume_avant_apres.tsv`, détail `tables/faits_nom_diff_avant_apres.tsv`. Modifié = un fait avant et un fait après de même texte aux passages qui se recouvrent.)

Exemples, fréquents et conformes à la règle 7 (la minuscule sort du nom) :
- en : « la Pintura » → « Pintura » (38 fois), « Roman god » → « Roman », « god Apollo » → « Apollo », « Roman nobleman Camillo Borghese » → « Roman » + « Camillo Borghese » (apparu), « Ferdinand de » → « Ferdinand », « Hispanic artisans » → « Hispanic » ; disparus : « 17th », « 16th », « millefiori », « god », « royal », « earth », « pseudo-Kufic » ;
- fr : « Atlas in-folio » → « Atlas », « Qing jusqu’ » → « Qing », « Commedia dell’ » → « Commedia » ; disparus : « qu’ » (28), « jusqu’ » (13), « der », « épouse », « sensō-e ».

**Mesures défavorables ou à signaler :**
- **« Martin van den Enden » → « Martin » + « Enden »** (`joconde:06190026567`) : « den » n'est pas dans l'ensemble des particules de D-b ({of, de, du, des, von, van, da, di, del, della, der}) ; le nom composé est coupé. Conforme à la spécification, perte de cohésion réelle.
- **« :Ozanne » (17 textes) et « :Album » (Joconde, « Album Ozanne Pierre -2- »)** disparaissent : le jeton lu par l'analyseur est collé à un « : » (artefact de la forme du texte), dont l'initiale n'est pas une capitale ; le nom « Ozanne » n'est plus lu. L'ancien fait était déjà un artefact (« :Ozanne »), mais le nom de la personne est perdu.
- Un adjectif en capitale (« Roman », « Greek ») qui précédait un nom commun en minuscule (« Roman god Jove ») reste un nom isolé (« Roman ») : le nom plus long est coupé, un adjectif devient un nom propre de plus ; pas d'invention de lettre, mais une lecture douteuse.

## 2. Codes déclenchés (commande complète) : ensemble commun

### 2.1 Complétude (3), ensemble commun
`tables/completude.tsv`. Code déclenché = élément de `codes` de la sortie de la commande ; **ok** = document `complet: true`, sans interruption ni erreur.

| état | ok | interrompus (délai 30 s) | erreur | sans sortie |
|---|---|---|---|---|
| avant | 3 773 | 218 | 8 | 1 |
| d2seul | 3 774 | 218 | 7 | 1 |
| apres | 3 774 | 217 | 8 | 1 |

**Ensemble commun** = textes `ok` dans les trois états : **3 767 sur 4 000 (94,2 %)**, soit fr 1 838 / 2 000 et en 1 929 / 2 000 (seuil d'escalade de 90 % tenu). **233 textes exclus** : 213 interrompus dans les trois états, 6 en erreur dans les trois (débordement de pile 1 Go, ou garde dure `delai_depasse`), 1 sans sortie (`joconde:05630000116`), et 13 qui diffèrent d'un état à l'autre (interrompus dans un état seulement, etc.). Interrompus dans au moins un état : 224 (fr 153, en 71 ; Joconde « longue » 137, « courte » 16 ; AIC 50, Cleveland 21).
Codes du commun : avant fr 214 478 / en 320 733 ; après fr 214 465 / en 321 306.

### 2.2 Totaux avant → après (ensemble commun, 3 767 textes), par langue
`tables/tableaux_total.tsv`, `tables/synthese_total.tsv`. Colonnes : codes gagnés, perdus, statuts changés (compilation, satisfaction ou exploitabilité), raisons de compilation changées (même statut), listes de noms de la preuve changées (même code), autres hypothèses changées (noms d'entités effacés) ; textes touchés (un code gagné, perdu, ou statut/raisons/noms/hyp changé).

| | gagnés | perdus | statuts changés | raisons changées | noms changés | hyp changées | textes touchés |
|---|---|---|---|---|---|---|---|
| **total** | 887 | 327 | **2** | 286 | 37 | 1 364 | 660 |
| en (1 929) | 832 | 259 | 1 | 206 | 24 | 1 196 | 542 |
| fr (1 838) | 55 | 68 | 1 | 80 | 13 | 168 | 118 |

Textes avec au moins un code gagné ou perdu : 387 (fr 33, en 354). Notations distinctes : 396 gagnées, 113 perdues.
**Statuts changés : 2 seulement** (`31A274` fr, `45D21` en : `non_certifie` → `conditionnel`, deux textes touchés par D1b). Les lignes de la base dont le statut de compilation change (8 selon `IMPLEMENTATION.md`, v4.4) touchent peu de textes de l'échantillon : `11H(FOURTEEN HOLY HELPERS)` (partielle → compilee, mais le code est surtout perdu, § 5) n'apparaît dans aucun cas gagné.

### 2.3 Par genre de texte (`tables/synthese_total.tsv`, `dimension = genre`)
Joconde (domaine ; un texte compte pour chacun de ses domaines) :

| domaine | textes | gagnés | perdus | textes touchés |
|---|---|---|---|---|
| dessin | 728 | 35 | 3 | 19 |
| estampe | 374 | 11 | 14 | 40 |
| peinture | 283 | 2 | 9 | 31 |
| beaux-arts | 302 | 15 | 2 | 18 |
| sculpture | 175 | 2 | **40** (35 dans un seul texte, `joconde:M0332001943`, non attribué, § 4) | 14 |
| art contemporain | 141 | 14 | 5 | 5 |
| arts décoratifs / céramique / textile / vitrail | 159 / 166 / 44 / 4 | 0 / 0 / 0 / 0 | 2 / 0 / 0 / 1 | 7 / 9 / 1 / 1 |

EN (institution) :

| institution | textes | gagnés | perdus | statuts | raisons | noms | textes touchés |
|---|---|---|---|---|---|---|---|
| Art Institute of Chicago | 950 | 462 | 149 | 1 | 98 | 16 | 294 |
| Cleveland Museum of Art | 979 | 370 | 110 | 0 | 108 | 8 | 248 |

**Le lot agit surtout sur l'anglais** (832 gagnés sur 887, 259 perdus sur 327) et sur les notices de musées américains.

### 2.4 Par famille de notations (première chiffre de la notation ; deux premiers caractères dans `synthese_total.tsv`)

| division | codes avant | gagnés | perdus | statuts | raisons | noms | hyp |
|---|---|---|---|---|---|---|---|
| 1 (religion) | 47 033 | 95 | **217** | 0 | 8 | 36 | 199 |
| 2 (nature) | 62 073 | 121 | 19 | 0 | 0 | 0 | 76 |
| 3 (homme) | 82 204 | 120 | 12 | 1 | 0 | 0 | 290 |
| 4 (société) | 294 129 | 403 | 59 | 1 | 0 | 1 | 539 |
| 6 (histoire) | 4 778 | 8 | 0 | 0 | 0 | 0 | 3 |
| 7 (Bible) | 23 569 | 42 | 3 | 0 | 278 | 0 | 53 |
| 8 (littérature) | 5 024 | 0 | 1 | 0 | 0 | 0 | 118 |
| 9 (histoire classique) | 16 401 | 98 | 16 | 0 | 0 | 0 | 86 |

Les pertes sont concentrées dans `11` (religion : `11H(JOSEPH)`, `11H(DENIS)`, `11H(EDWARD)`… : 215 des 217 de la division 1) ; les gains sont répartis dans toutes les divisions, surtout 4 (403), 2 et 3. Les « raisons changées » de la division 7 (278) viennent surtout d'une requête recompilée (`73A22231` : `divergence_des_langues` ajoutée), répétée dans les textes qui la déclenchent.

### 2.5 Par nature des appuis (nom / autre)
Un code est « à appui nom » si une preuve s'appuie sur une liste de noms (`nom(v(_),[…])`) ou une hypothèse de désignation ; « autre » sinon. État où le code existe.

| | gagnés | perdus | noms changés (même code) |
|---|---|---|---|
| appui nom | 112 | **228** | 37 |
| appui autre | 775 | 99 | 0 |

Les pertes sont à 70 % des codes à appui nom (D2 : listes de noms), les gains à 87 % des codes à appui autre (D1b : un mot en minuscule redevenu nom commun, et la lecture des libellés recompilée).

## 3. Attribution : D2 seul contre D1b

`tables/tableaux_D2.tsv` (avant → d2seul), `tables/tableaux_D1b.tsv` (d2seul → apres), `tables/causes.tsv`, `tables/attribution.tsv` (motif de présence avant/d2seul/après par code).

| | gagnés | perdus | statuts | raisons | noms changés | hyp | textes avec gain/perte |
|---|---|---|---|---|---|---|---|
| **D2 seul** (en 63 / fr 11 gagnés ; en 219 / fr 68 perdus) | 74 | **287** | 0 | 0 | 36 | 309 | 217 |
| **D1b** (en 771 / fr 44 gagnés ; en 42 / fr 0 perdus) | **815** | 42 | 2 | 286 | 1 | 1 109 | 202 |

- **D2** ne fait que **perdre** des codes à appui nom (218 des 287 pertes sont attribuées mécaniquement : la clé qui désignait le code a été retirée de la liste de noms de sa notation) ; les 69 autres pertes de D2 et ses 74 gains ne sont liés à aucune liste (voir § 4 : bruit d'exécution). 36 codes gardés ont une liste de noms de preuve plus courte (même code, clé en moins).
- **D1b** ne fait presque que **gagner** : 711 des 815 gains sont dans des textes dont un fait `nom` a changé ; 84 viennent de requêtes recompilées (lecture D1b des libellés : ex. `47F31` « warehouse, depot, silo » et `44B45` « alliance, league, union » où « depot » et « league », lus avant comme noms propres, deviennent des noms communs : 30 et 28 textes gagnent ces codes) ; 20 non attribués. 42 pertes : 4 attribuées à une lecture de texte, 5 à une requête recompilée (`11F81`, § 5), 33 non attribuées (concentrées dans quelques textes).
- **Attribution mécanique** (`causes.tsv`, comparaison « total ») : codes gagnés/perdus = 1 214 ; attribués à D2 (clé retirée) 218 ; à une lecture de texte D1b (au niveau du texte) 734 ; à une requête recompilée 89 ; **non attribués 173** (77 gagnés, 96 perdus), dans **25 textes** seulement.

## 4. Délai et bruit d'exécution (séparés)

Fichier : `tables/delai.txt`, `tables/bruit_avant_vs_controle.tsv`, `scripts/delai.py`, `scripts/bruit.py`.

**Le délai.** Les interruptions sont des propriétés du texte : 213 textes sont interrompus dans les trois états, 11 seulement varient d'un état à l'autre (4 + 2 + 1 + 1 + 1 + 1 + 1 « interrompu dans un état, ok dans un autre »). Exclus de l'ensemble commun, ils ne pèsent pas sur la comparaison. Si on les gardait, la comparaison serait **illisible** : sur les 222 textes interrompus (hors erreur), avant → après donnerait 1 663 codes gagnés, 1 903 perdus et 1 635 statuts changés (contre 887, 327 et 2 sur le commun) ; un texte interrompu rend en moyenne 758 codes (partiels, non complets) contre 142 pour un texte complet. Relancé avec un délai de 120 s (échantillon seedé de 45 de ces textes, graine 20261221, trois états) : 31 / 31 / 29 sont complets, 14 restent interrompus ; sur les 29 complets dans les trois états, les codes de 30 s absents à 120 s sont 882 (avant), 549 (d2seul) et 473 (apres) contre 4 dans l'autre sens : **l'interruption fabrique des codes en trop** ; la comparaison à 120 s sur ces 29 textes donne D2 : 0 gagné, 1 perdu ; D1b : 12 gagnés, 0 perdu, 8 raisons changées (même sens qu'au § 3). **Effet du délai sur le résultat du commun : nul par construction** (les textes touchés sont exclus), **sur la couverture : 5,8 % de textes en moins**.

**Le bruit d'exécution (constat nouveau, non lié au lot).** Deux exécutions de **l'état avant**, avec des blocs différents (contrôle : 600 textes complets, graine 20261221), donnent des codes différents sur 12 de ces textes (2,0 %) : 78 codes perdus, 32 gagnés, 220 hypothèses différentes (entités ou sens retenus : « island → earth », « porter → redouter »…). Les temps de ces textes sont bien inférieurs au délai ; ce n'est donc pas une interruption : le choix des sens supposés n'est pas reproductible d'une exécution à l'autre (ordre ou composition des blocs, état mémoire de la commande : cause non investiguée). Conséquence : une partie des différences non attribuées ci-dessus (25 textes, 0,66 % du commun, 173 codes) est de ce bruit ; deux des textes non attribués (`aic:60812`, `cma:310206`) se retrouvent dans le contrôle et y changent entre deux exécutions identiques de l'état avant. Les trois états ont été exécutés dans les mêmes blocs, ce qui rend ce bruit moins grand entre eux que dans le contrôle (0,66 % contre 2,0 % des textes). **Les colonnes « hyp » des tableaux (1 364) sont dominées par ce choix de preuve et ne sont pas des effets du lot.**

## 5. Codes perdus examinés (327 perdus avant → après ; > 50 : échantillon seedé de 50, graine 20261220, et regroupement de tous)

Fichiers : `tables/perdus_echantillon50_juges.tsv` (50, chaque ligne avec libellé, extrait et jugement), `tables/perdus_groupes_juges.tsv` (les 327 regroupés par cause, notation, clé), `tables/perdus_tous_327.tsv`. **Aucune référence n'est disponible** : « parasite retiré » veut dire que le libellé et l'extrait montrent que la clé qui déclenchait le code n'est pas la personne ou la chose du code ; ce n'est pas un jugement de justesse du moteur.

Les 327 : **203 parasites retirés** (gain de précision attendu), **16** codes `11H(FOURTEEN HOLY HELPERS)` déclenchés par le nom d'un seul membre du groupe, **2** `11I62(NOAH'S SONS)` par « Noé », **6 pertes de rappel** (`11F81`), **4** non jugeables, **96 non attribués**.
Échantillon de 50 : 30 parasites retirés, 5 « membre du groupe », 1 perte de rappel (`11F81`), 14 non attribués.

| groupe | codes | lecture |
|---|---|---|
| `11H(JOSEPH)`, clé CHRIST | 68 | parasite retiré : « foster-father of Christ », le texte parle du Christ |
| `11H(DENIS)`, clé PARIS | 67 | parasite retiré : la ville de Paris |
| `11H(EDWARD)`, ENGLAND | 19 | parasite retiré |
| `11H(JOACHIM)`, MARY | 14 | parasite retiré (Marie, avec ou sans Joseph et l'Enfant) |
| `11H(ZENOBIUS)`, FLORENCE | 12 | parasite retiré (la ville) |
| `98B(SEVEN SAGES)`, GREECE | 12 | parasite retiré (« ancient Greece », « History of Greece ») |
| `11H(LAZARUS)` MARTHA, `11H(ILDEFONSO)` TOLEDO, `11H(FRANCIS OF SALES)` GENEVA, `11I62(NOAH'S SONS)` NOE | 2 + 2 + 2 + 2 | parasites retirés (autre personne ou lieu ; NOE : le père, limite déclarée du § 7) |
| `11H(FOURTEEN HOLY HELPERS)`, clé d'un membre | 16 | **à confirmer par relecture** : « George C. Stevens », « Maurice Denis », « Saint Gilles (quartier de Caen) », « église Saint Blaise » sont des homonymes ; mais « Saints Andrew, Barbara, George… », « Saint Catherine et Saint Barbara », « Ste Catherine d'Alexandrie » citent le saint lui-même : R-K retire le code du groupe quand un membre est nommé seul, ce que la spécification veut ; un rappel perdu pour ceux-là n'est pas jugeable sans référence |
| **`11F81`** (« miraculous statues of Mary or the Madonna »), clé MADONNA | 6 | **perte de rappel, régression D1b** : avant, la requête de la notation cherchait le nom MADONNA ; avec la lecture D1b du libellé (« madonna » en minuscule), l'analyseur donne `type(na)` et le nom `MADON` (« madon na ») : MADONNA n'est plus cherchée. Les textes cités (« the nursing Madonna ») perdent le code. **Mesure défavorable, gardée** (`base_lot1/requetes_index.pl` contre `base_lot1_d2seul/`) |
| `91A12` (Gaea / Earth), clé EARTH | 3 | parasite retiré : « earth » en minuscule, nom commun, n'est plus lu comme nom propre |
| `48C91*` (aic:4352 « Greek god Apollo ») | 4 | non jugeable (changement de lecture « Greek god Apollo » → « Apollo » + « Greek ») |
| non attribués | 96 | 11 textes (dont `joconde:M0332001943` : 35 codes, `aic:74242` : 19, `aic:60812` : 11, `joconde:05290000218` : 5…) : aucun lien avec une liste de noms, un fait `nom` ou une requête recompilée ; même profil que le bruit du § 4 (le contrôle reproduit `aic:60812` et `cma:310206`) |

Le seul gain « précision » sans réserve est donc la suppression de parasites de type lieu ou parent dans les notations de saints (203 codes, une dizaine de notations) ; la seule perte de rappel nette est `11F81` (6 codes), à corriger dans la lecture des libellés (le lot 1 l'introduit).

## 6. Gains : ce qui apparaît (mesure, non jugée)
815 codes gagnés par D1b (346 notations, 192 textes, médiane 1 par texte, maximum 31) et 74 par D2 (non attribués : bruit). Le plus grand nombre vient de notations dont le libellé contient un mot en minuscule lu avant comme nom propre (« depot », « league », « god »…) : recompilé, il devient un nom commun et se retrouve plus souvent dans les textes (`47F31` 30 textes, `44B45` 28, `71F2411` 22, `11A4` 18, `31B8` 14). Cela augmente le rappel de ces notations et, en même temps, le risque de faux positifs de mots courants : **non mesuré ici, sans référence**.

## 7. Limites, doutes, non couvert
- Banc v3 introuvable : pas de mesure sur les 1 494 éléments (§ 0, point 3).
- Base « avant » lue avec `index_perime=accepter` (§ 0, point 2).
- Bruit d'exécution à cause inconnue (§ 4) : l'ensemble commun garantit seulement l'absence d'interruption ; il ne garantit pas un résultat reproductible. Les différences « hyp » sont dominées par ce bruit.
- « Attribué à D1b » est un attribut du texte (au moins un fait `nom` changé), non du code.
- Les 12 textes différents du contrôle sont tirés d'un échantillon de 600 : l'estimation de 2,0 % est approximative.
- Aucun jugement de justesse (pas de référence) ; les jugements du § 5 sont des lectures.

## 8. Fichiers
`tables/` (TSV, JSON des listes de noms par base, des requêtes changées), `scripts/` (lancer_commande.py, compacter.py, comparer.py, comparer_noms.py, expliquer.py, synthese.py, delai.py, bruit.py, listes_noms.py, preparer_examen.py, examen_perdus.py), `brut/` (sorties brutes de la commande compressées, par état ; contrôle ; relance à 120 s), `lecture/` (faits `nom` avant et après), `journaux/`, `code_hashes/`, `MANIFESTE.sha256`.
Rejouer : `lancer_commande.py ETAT CODE BASE CORPUS SORTIE --fragments 1 --melange 20261220` pour chaque état, puis `compacter.py`, `comparer.py`, `comparer_noms.py`, `expliquer.py`, `synthese.py`, `examen_perdus.py`, `delai.py` (arguments dans l'en-tête de chaque script).
