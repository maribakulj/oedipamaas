# Pistes d'optimisation du noyau, de l'indexation et du parallélisme, et mesures rejouées sur `main` (22/12)

Point 3 des priorités du 22/12 : exploiter les premières mesures computationnelles (`BANC_COMPARATIF_OUTILS_2112.md`, § 3)
pour identifier les principales possibilités d'optimisation, **sans modifier les garanties logiques**, puis rejouer les
mesures sur un état intégré et reproductible. **Aucun fichier du moteur n'est modifié par ce document** : les pistes sont
mesurées par des prototypes hors dépôt (enveloppes `wrap_predicate`, copies), et leur mise en œuvre fera l'objet de PR
séparées, avec tests et revue. Les données et les prototypes sont hors dépôt (§ 7).

## 0. En bref

- **Où part le temps.** Sur 400 textes (commande du moteur, délai de 30 s), le noyau fait 89 % du CPU, la sélection 10 %,
  le lecteur et l'analyseur moins de 0,5 %. Dans le noyau : raisonnement 46 %, indexation 22 %, vérification 21 % du CPU
  total. **Les 10 documents interrompus (2,5 %) consomment 17 % du CPU**, et presque tout leur temps est dans la
  vérification. Un lancement coûte en plus 85 à 105 s de CPU pour charger et revérifier K.
- **Trois pistes sûres et immédiates** : l'index des clés de codage (−20 à −24 % du CPU, mesuré), la libération de la base
  de travail du contrôle INV-C3 après le chargement (RSS 2,53 → 1,65 Go par processus, mesuré), un seul sha256 par fichier
  dans le contrôle de la chaîne (environ −5,5 s par lancement, calculé). Aucune ne change une sortie.
- **Une piste forte mais critique** : restreindre la recherche du vérificateur (pire document : plus de 30 min → 63 s ;
  documents interrompus à 30 s : 10 → 4 sur 10). Le vérificateur est un composant critique et indépendant : revue Opus
  ciblée et tests de rejet obligatoires.
- **Parallélisme** : un `fork` après le chargement partage K entre processus (×1,9 mesuré avec des tranches fixes, environ
  ×3,5 attendu avec une file) sans toucher au moteur ; les fils d'exécution (×3,3 mesuré) exigent de rendre locaux au
  fil une vingtaine de prédicats dynamiques partagés, avec un risque de course qui changerait une sortie sans erreur.
- **Deux points touchent une garantie** et ne seront pas faits sans décision (§ 5) : recharger un K déjà vérifié depuis un
  cache `.qlf` (E1), et toute mémoire qui change le décompte du budget du raisonnement (E2).
- **Mesures rejouées sur `main` (a1eb39f0, après la correction de la lecture)** : base et K reconstruits ; deux passes de
  la série de 400 textes donnent **388 documents complets identiques des deux côtés, 0 différent**. Les durées, elles, ne
  sont pas comparables à celles du 20/12 : la machine d'aujourd'hui exécute environ deux fois moins d'inférences par
  seconde, alors que le travail par document (inférences) est inchangé (§ 6).

## 1. Conditions de l'étude

- Machine : 4 cœurs Xeon, 16 Go, SWI-Prolog 11.0.3. Code étudié : `main` ea216ab4 en lecture seule. K et base du lot 3
  (construits pour 6aabd9f4), acceptés avec `OEDIPAMAAS_INDEX_PERIME=accepter` : **les temps des prototypes ne se comparent
  qu'entre eux** (A/B sur le même état chargé), pas aux séries du lot 3b.
- Les harnais appellent les prédicats internes de la commande ; sur 5 documents, leurs lignes sont identiques à celles de
  `commande.pl`, hors champs de durée.
- **Bruit** : un même document varie de ±15 % (parfois 40 %) d'un processus à l'autre. Seuls les totaux et les comparaisons
  A/B comptent ; une répétition par variante, deux passes pour A/B.
- « Identique » veut dire identique sur les 20 à 32 documents essayés, pas une preuve. Toutes les preuves de ces documents
  sont acceptées : **aucun chemin de rejet du vérificateur n'a été exercé**. Aucun document anglais n'a été profilé.

## 2. Profil

### 2.1 Part du CPU par étape (400 textes, recalcul sur `s.mesures_etapes.jsonl` du lot 3b)

| part du CPU | 400 documents | 390 complets | 10 interrompus |
|---|---|---|---|
| raisonnement | 46,3 % | 51,2 % | 21,6 % |
| indexation | 21,5 % | 24,9 % | 4,4 % |
| vérification | 21,2 % | 11,0 % | 72,4 % |
| sélection | 8,8 % | 10,3 % | 1,1 % |

### 2.2 Les constats qui comptent

1. **Indexation : 99 % du temps est `codage:cle/3`.** Les clés sont des termes `mot(T)` ou `nom(K)` en troisième argument ;
   l'index de SWI ne se fait que sur la langue, et chaque appel parcourt les 198 826 clauses : 9,2 ms par clé, contre
   0,47 ms avec le mot en premier argument (mêmes solutions, même ordre).
2. **Vérification des documents pathologiques.** La troisième clause de `verificateur:fait_du_couple/6` énumère tous les
   pas `inclus(A, B)` de K (25 586) pour chaque couple (nœud, sens), puis teste chacun par une fermeture en liste. Sur le
   pire document : 43 millions d'appels en 60 s pour 222 vérifications, 91 % du temps sous `fait_du_couple`.
3. **Raisonnement : des milliers de requêtes par document.** `retenus_conjoints/8` pèse 35 % en cumulé, `liens_pos/7` 33 % ;
   la lecture de `t_liens/3` (grands termes copiés à chaque lecture) fait 16 % du temps propre de l'étape chez les lents ;
   `term_hash/2` environ 5 %.
4. **Sélection : la ligne est écrite, relue, puis réécrite** (validation de ce que le client relira) : la relecture et les
   deux écritures en font l'essentiel.
5. **Chargement : K n'est ni consulté ni en `.qlf`.** Il est lu terme à terme et revérifié (empreinte, schéma, vue
   recalculée INV-C3, termes lus, interface) : 74 à 117 s de CPU selon les lancements. La base de travail de ce contrôle
   (`valider_db`, 695 Mo, 1,96 million de clauses) **n'est jamais libérée** sur le chemin du chargeur. Le contrôle de la
   chaîne de la base fait 91 sha256 pour 43 fichiers (9,7 s).
6. **Mémoire au repos** : 2,5 Go, dont `valider_db` 695 Mo, `connaissances_k` 240 Mo, `iconclass` 185 Mo (non lu par le
   chemin du noyau), `requetes_index` 104 Mo, `wordnet` 86 Mo, atomes 177 Mo.

## 3. Prototypes mesurés

Variantes installées par enveloppe, sans modifier le code : `cle` (mot en premier argument, mêmes clauses, même ordre) ;
`verif` (fermeture des inclusions mémorisée par K, mode, faits promus et nœud, vidée à chaque document) ; `verif2` (`verif`
et `fait_du_couple/6` qui parcourt la fermeture du nœud au lieu de tous les pas de K ; même ensemble de faits, trié par
l'appelant).

| 20 documents, sans délai, CPU (s) | total | indexation | raisonnement | vérification | sélection | lignes différentes |
|---|---|---|---|---|---|---|
| origine (passe 1) | 157,4 | 37,7 | 85,3 | 18,4 | 12,2 | — |
| `cle` | 125,1 | 0,5 | 89,3 | 18,4 | 13,0 | 0 |
| `cle` + `verif` | 108,6 | 1,9 | 79,6 | 11,3 | 11,8 | 0 |
| origine (passe 2) | 143,5 | 34,8 | 78,3 | 15,8 | 11,2 | — |
| `cle` + `verif2` | 117,5 | 1,8 | 86,9 | 11,6 | 12,7 | 0 |

Gain sur le total : 18 à 31 % selon la passe (le raisonnement, non modifié, fluctue de 78 à 91 s).

Le pire document (`fr-200-indetermine`), sans délai : origine **plus de 30 min** (arrêtée à la main) ; `verif` 184 s ;
`verif2` **63 s**, dont vérification 6,4 s. Sorties de `verif` et `verif2` identiques (179 codes, 262 preuves acceptées) ;
pas de sortie d'origine complète pour comparer.

Les 10 documents interrompus, délai de 30 s : origine 10/10 interrompus, 1 825 codes incomplets, 2 413 preuves non
vérifiées ; `cle` + `verif2` **4/10**, 630 codes incomplets, 940 preuves non vérifiées. C'est un gain de **complétude**,
pas de justesse : les codes gagnés restent conditionnels.

Parallélisme (32 documents, délai 600 s) :

| voie | mur | accélération | CPU total | mémoire | identité avec la série |
|---|---|---|---|---|---|
| série | 195 s | 1 | 195 s | RSS 2,29 Go | — |
| `fork` après chargement, 4 fils, tranches fixes | 104 s | 1,9 | 205 s | privé 0,44 à 0,59 Go par fils | 32/32 |
| 4 fils d'exécution, file partagée (copie modifiée) | 59 s | 3,3 | 217 s | 2,43 Go au total | 32/32 |

Référence du 20/12 : 4 processus indépendants, efficacité 0,45, environ 3 Go chacun. Le `fork` perd par le découpage
fixe (CPU des fils : 27, 103, 27, 48 s) ; avec une file, on attend environ ×3,5 (calculé). Linux seulement.

K écrit en `.qlf` après chargement et vérification (prototype dans un module à part) : 53,6 Mo, chargement **1,0 s** de
CPU, faits relus identiques à l'octet. Non branché sur le noyau (E1).

Sortie : 848 Mo pour 400 documents (médiane 1,9 Mo, maximum 8,5 Mo) ; une hypothèse est écrite jusqu'à quatre fois. gzip :
taille ×0,046 sans rien changer au format ; forme compacte (hypothèses par indice, sans `preuves[].terme`) : ×0,43.

## 4. Pistes classées

Gains en part du CPU total d'un lot sauf mention. « Mesuré » : prototype ; « calculé » : à partir du profil.

| rang | piste | gain | méthode | risque pour les garanties | effort | tests à joindre |
|---|---|---|---|---|---|---|
| P1 | Index des clés : mot ou nom en premier argument (`codage.pl`) | **−20 à −24 %** | mesuré | très faible : mêmes clauses, même ordre ; change `versions.regles` | petit | égalité indexé / exhaustif, comptes de clés, identité sur le banc |
| P2 | Vérificateur : recherche restreinte à la fermeture du nœud, fermetures mémorisées | interrompus 10 → 4 ; pire document >30 min → 63 s ; environ −4 % ailleurs | mesuré | **composant critique** : revue Opus ; mémo à clé complète (K, mode, faits promus) sinon verdict faux ; sous délai, sorties plus complètes | moyen | égalité des verdicts ancien / nouveau **sur des preuves rejetées et des mutants**, oracle, INC-4 avec faits promus |
| P3 | Libérer `valider_db` après le contrôle INV-C3 | **RSS 2,53 → 1,65 Go** par processus | mesuré | nul d'après la lecture du code | une ligne | base vide après chargement, refus C3 toujours levés |
| P4 | `fork` après chargement, avec une file | ×1,9 mesuré (tranches fixes), environ ×3,5 attendu | mesuré, 32/32 identiques | faible : moteur inchangé ; ordre de sortie à reconstituer ; sous délai, la charge change les interruptions | petit à moyen (pilote) | identité série / parallèle, échec d'un fils levé, manifeste |
| P4 bis | Fils d'exécution | ×3,3 mesuré, 2,4 Go au total | mesuré, un essai | **courses** sur une vingtaine de prédicats dynamiques partagés (preuves, verdicts, mémos) ; une course peut changer une sortie sans erreur | moyen à grand | identité répétée sous charge, K avec alias réfutés, K historique |
| P5 | Ne pas charger `iconclass.qlf` sur le chemin du noyau | −185 Mo, −2 s par lancement | mesuré, 32/32 identiques | faible à modéré : usage caché possible sur un autre chemin | petit | prédicats du module piégés sur tout le banc et la suite |
| P6 | Un seul sha256 par fichier dans le contrôle de la chaîne | environ −5,5 s par lancement | calculé | nul si le cache ne vit que le temps du contrôle | petit | refus `index_perime` inchangés |
| P7 | Cache vérifié du K (`.qlf`) | 89-105 s → 1 s par lancement | mesuré (chargement seul) | **modifie la garantie d'intégrité du chargeur** : E1 | moyen | altération détectée, version de SWI, identité des faits et des sorties |
| P8 | Écrire la ligne une seule fois | environ −2 % | calculé | nul (octets identiques) | petit | identité octet pour octet |
| P9 | Sortie gzip, ou forme compacte | taille ×0,05 ou ×0,43 | mesuré sur la taille | gzip nul ; compacte : nouveau format, version de protocole | nul / moyen | aller-retour compact → complet |
| P10 | Raisonnement : valeurs de `t_liens` plus légères, clés internées | au plus −20 % du raisonnement chez les lents | calculé, **non prototypé** | faible si solutions et ordre conservés | moyen | identité des preuves et de leur ordre, `memo(non)` = `memo(oui)` |
| P11 | Raisonnement : mémoriser les candidats d'un atome par document | inconnu | **non mesuré** | **change le décompte du budget** : E2 | moyen | égalité sous budget fini |

Ordre proposé : P1, P3, P6 (sûrs, immédiats) ; P2 avec revue Opus ; P4 par `fork` ; P5 et P8 ; puis le raisonnement (P10),
qui devient le poste dominant une fois P1 et P2 faits. P7 et P11 attendent une décision.

Effet combiné attendu (calcul, non mesuré ensemble) : environ −25 à −30 % du CPU par document avec P1 et P2, moins de
documents interrompus, environ 1,7 Go par processus avec P3, et un débit de la machine multiplié par 3 environ avec P4
au lieu de 1,8 aujourd'hui avec 4 processus indépendants.

## 5. Ce qui touche une garantie

- **E1. Cache du K.** Recharger un K déjà vérifié depuis un `.qlf` sans le revérifier ? Options : (a) non, garder environ
  90 s par lancement et l'amortir par le `fork` (P4) : **proposé par défaut**, puisqu'un lot massif lance peu de
  processus ; (b) oui, scellé par le sha256 de `k.pl`, du manifeste, des violations, des sources du chargeur et la version
  de SWI (précédent : `requetes_index.qlf`), avec une option de vérification complète ; l'empreinte protège de la
  péremption, pas d'une altération volontaire du `.qlf` ; (c) accélérer le chargeur sans rien retirer (non étudié). Ne
  sera soumis à la propriétaire que si le chargement redevient un poste limitant.
- **E2.** Toute mémoire dans `satisfaction.pl` qui évite des appels à `appui/7` change le budget consommé, donc le point
  d'interruption. Non proposé sans décision.
- **E3.** Sous délai, toute accélération change des sorties (des documents deviennent complets) : c'est voulu, mais les
  séries de référence sont à refaire et les comparaisons avant / après se font à délai long.
- **E4.** Valider la ligne sans la relire en JSON gagnerait environ 0,4 s par document mais retirerait le contrôle « ce que
  le client relira » : **non proposé**.

## 6. Mesures rejouées sur `main` (lot 3c)

État : `main` a1eb39f0 (correction de la lecture texte par texte, PR 84), base et K reconstruits par la recette du banc
(base 1 245 s, K 916 s), acceptés **sans** `OEDIPAMAAS_INDEX_PERIME`. Les empreintes de `definitions_index.pl`,
`requetes_index.pl`, des graines et de `k.pl` diffèrent de celles du lot 3 (le code a changé) ; violations 9 945 au lieu
de 9 951. Commande du moteur, délai de 30 s, un processus.

**Déterminisme.** Deux passes de la série de 400 textes : **388 documents complets des deux côtés, 388 identiques, 0
différent** (règle de `docs/REPRODUCTIBILITE_LECTURE.md` § 5, champs de durée exclus) ; 12 documents incomplets de chaque
côté.

**Durées.** Le CPU médian par document passe de 3,47 s (lot 3b, 20/12) à 6,75 s. **Ce n'est pas un effet du code** :

| série de 400 | inférences, total | inférences par document, médiane | CPU des documents | inférences par seconde |
|---|---|---|---|---|
| lot 3b (20/12, 6aabd9f4 et outils de #76) | 18,7 G | 28,90 M | 2 033 s | 9,2 M/s |
| lot 3c, passe 1 (22/12, a1eb39f0) | 16,9 G | 28,97 M | 3 252 s | 5,2 M/s |
| lot 3c, passe 2 | 16,5 G | — | 3 809 s | 4,3 M/s |

Le travail par document est le même à 0,2 % près ; la machine en fait deux fois moins par seconde (hôte différent, Xeon
annoncé à 2,1 GHz au lieu de 2,3 GHz, et vitesse variable d'une passe à l'autre). Les étapes dont le code n'a pas changé
(lecteur, analyseur, écriture, indexation) ralentissent dans les mêmes proportions. Les 2 documents interrompus de plus
(12 au lieu de 10) en sont la conséquence attendue : le délai est un temps de mur (E3).

Contrôle sur 60 textes (`entree_60`, une passe chacun, même machine, le 22/12 à 14 h UTC) : l'**ancien code** (ea216ab4,
base et K du lot 3) prend 549 s de CPU (3,7 M inférences/s), contre **255 s le 20/12** pour la même entrée (10,0 M/s) ; le
nouveau code, lancé juste après, 379 s (5,9 M/s). Le même code est donc plus de deux fois plus lent aujourd'hui, et la
vitesse de la machine varie d'un lancement à l'autre de ±30 % : l'écart entre ancien et nouveau code ce jour-là n'est pas
interprétable.

**Conséquence pour la mesure.** Le temps ne se compare qu'à machine égale et dans la même session ; **le nombre
d'inférences par document**, déjà enregistré par l'instrumentation, est la mesure du travail qui se compare d'une machine
à l'autre. Les rapports suivants le donneront à côté du CPU, et les gains des pistes seront mesurés en A/B sur la même
machine.

Reste à rejouer sur cet état : le bloc parallèle (au plus 3 processus) et les variantes d'indexation ; le premier essai a
été refusé par le contrôle de charge de l'outil, qui a joué son rôle (machine encore occupée par la série).

## 7. Limites et données

- Prototypes sur la base et le K du lot 3 avec `INDEX_PERIME=accepter`, une répétition, 20 à 32 documents, aucun document
  anglais profilé, aucun rejet du vérificateur exercé ; les fils d'exécution essayés une seule fois.
- Les gains combinés sont calculés, pas mesurés ensemble.
- Données (hors dépôt) : étude complète et prototypes `/home/user/brouillons/prolog-engineer_profil/` (`ETUDE_PROFIL.md`,
  `ab.pl`, `par.pl`, `qlf_k.pl`, profils bruts) ; lot 3c `/home/user/donnees/banc_comparatif/lot3c/` (`JOURNAL.md`,
  `determinisme_serie400.json`, `COMPARAISON_3B.md`, `SHA256SUMS`). Archive privée : § 8 de ce document une fois faite.

## 8. Mise en œuvre de P1, P3 et P6 (23/12)

Décision de la propriétaire du 22/12 au soir : engager P1, P3 et P6, sans modifier de garantie logique. Branche
`claude/optim-p1-p3-p6`, un commit par piste.

| piste | ce qui change | mesure A/B (même session, 60 textes, délai 600 s, commande) |
|---|---|---|
| P1 | `codage.pl` : clés rangées à plat, le mot ou le nom en premier argument ; `cle/3` en est la vue | indexation 54,3 s → 0,32 s ; CPU médian par document 2,67 → 2,07 s |
| P3 | `connaissances_k.pl`, `valider.pl` : les termes de `valider_db` rendus après le contrôle INV-C3 ; l'index `hyper_ab` (environ 33 000 clauses, 8 Mo) reste | RSS après chargement 2,50 → **1,81 Go** (et non 1,65 Go : l'index gardé et le reste du tas), pic 2,95 → 2,80 Go |
| P6 | `empreinte_code.pl` : un sha256 par fichier distinct, cache local à un contrôle | 91 → 43 hachages ; chargement de la base 18,7 → 9,7 s |

**Choix de P3 (orchestrateur)** : l'option qui garde `hyper_ab`. Vider aussi cet index demandait de modifier un test
existant (`test_k_perf.pl`, qui l'exige après `charger/1`) pour 0,01 Go de plus : non retenu.

Vérifications : sorties identiques sur les 60 textes (hors durées et `versions.regles`) ; tests indépendants
(`tests/plunit/test_optim_conformite.pl`, 21 mutants sur 21 détectés ; index réel identique dans le même ordre, 196 562
clés ; 58 K sains et altérés chargés à l'identique ; 200 bases synthétiques contrôlées à l'identique) ; revue ciblée :
intégrable, aucun bloquant (P1 : 24 000 motifs comparés sans écart, l'ordre n'est de toute façon pas observable en aval,
les lecteurs trient ; P3 : plus aucun lecteur de `valider_db` après la libération, refus C3 calculés avant ; P6 : refus
identiques à l'octet sur 14 scénarios d'altération). La suite plunit a les mêmes 8 fichiers en échec sur la branche et sur
`main` (données absentes de cet environnement ou cause antérieure).

**Conséquences à connaître.** `versions.regles` change (P1 et P3 touchent des fichiers comptés). P6 change
`empreinte_code.pl`, qui fait partie de l'empreinte de la chaîne : **toute base existante devient `index_perime`** et se
reconstruit (`outils/base/reconstruire_chaine.pl BASE --tout --analyses=…`) ; les produits reconstruits sont identiques à
l'octet. Ne pas contourner ce refus par `OEDIPAMAAS_INDEX_PERIME=accepter`. Un `retractall` partiel sur `codage:cle/3`
vide désormais toute la vue (aucun appelant ne le fait). Limite : machine bruitée, une passe par côté.
