# Préparation du pilote de la campagne B : fiches de relecture et kit du relecteur (19/12/2026)

Rôle : `python-engineer` (Sonnet 5.5). Étape 1 du § 6 de `PROCEDURE_RELECTURE.md` (préparation par script, sans relecteur). **Aucune relecture n'est faite ; aucun champ de jugement n'est rempli** (individus retenus, alias, distinctions, clôture : vides, vérifié par test). Rien n'a été modifié dans `/home/user/oedipamaas` ni dans les dossiers d'entrée ; rien n'est commité. Langage : Python, outillage documentaire hors moteur, comme la chaîne du 17/12 (`python3 -I`) ; la seule dépendance au moteur est un test qui appelle `swipl` en lecture seule.

## 1. Livrables

| chemin (sous `/home/user/donnees/campagne_b_1912/pilote/`) | contenu |
|---|---|
| `fiches/fiche_P-1_v1.md`, `fiches/fiche_P-2_v1.md` | fiches A à I, vides et pré-remplies (A, D.1, annexes) ; portée structurée (B), ligne obligatoire de portée dans chaque bloc G, tableau des variantes de clés v1/v2 (annexe 1), clés voisines non retenues (annexe 2), durée par phase (A.2) |
| `kit/CONSIGNE_PILOTE.md`, `kit/journal.tsv` + `kit/journal.ancre` (vides, avec colonnes), `kit/journal.py`, `kit/cles.py` | kit du relecteur |
| `outils/construire_fiches.py`, `outils/lecture_requetes.py`, `outils/rejouer.sh` | génération (un script, reproductible) ; `outils/stats_fiches.json`, `outils/ENTREES.sha256` (entrées, empreintes), `outils/*.log` |
| `tests/` | 57 tests pytest (`test_journal.py`, `test_cles.py`, `test_fiches.py`, `moteur_cles.pl`) |
| `MANIFESTE.sha256` | empreintes de tous les fichiers livrés |

Rejeu : `sh outils/rejouer.sh` (fiches, tests, manifeste ; environ une minute). Entrées en lecture seule : `base_main_1912/requetes_index.pl` et `iconclass.pl`, `priorites_reelles/freq/freq_reel.tsv` (**seules** les colonnes langue, clé, n_textes, n_institutions sont lues ; ni `formes`, ni `sources`, ni `strates`), `diagnostic_noms/sorties/d2_variante_0.tsv`, `d2_variante_6.tsv`, `d2_contexte.tsv` (indicateurs de clés parasites), la procédure.

## 2. Clés relevées par famille (ni inventées ni reprises de mémoire : chacune existe dans la base compilée ou dans la liste des clés lues dans le corpus)

**P-1 « Joseph » : 9 clés.** fr : `JOSEPH` (256 notations ; 18 textes), `JOSEPH DE NAZARETH` (25), `JOSEPH OF ARIMATHAEA` (32), `JOSEPH D'ARIMATHIE` (32), `JOSEPH;` (2 ; défaut de ponctuation D4, DIAGNOSTIC.md § 5.2). en : `JOSEPH` (252 ; 13 textes), `JOSEPH DE NAZARETH` (25), `JOSEPH OF ARIMATHAEA` (32), `JOSEPH D'ARIMATHIE` (31). Cherchées et **absentes** (15) : `JOSEPH OF NAZARETH`, `JOSEPH OF ARIMATHEA`, `JOSEPH D’ARIMATHIE` (apostrophe typographique), `JOSEPH D'ARIMATHEE`, `SAINT JOSEPH`, `ST JOSEPH`, `SAINT-JOSEPH` dans les deux langues, et `en:JOSEPH;`. Aucune clé fr/en « Josephe » ou « Joseph Arimathie » sans « D' » n'existe.

**P-2 « les Mages » : 13 clés.** en : `MAGI` (1 notation, 7 textes), `WISE MEN` (5), `THREE MAGI` (corpus : 1 texte), `CASPAR`, `MELCHIOR`, `BALTHASAR` (1 notation chacune). fr : `MAGES` (corpus : 2 textes), `ROIS MAGES` (corpus : 1), `GASPARD` (1 notation ; 4 textes), `MELCHIOR`, `BALTHASAR` (1 notation), `MELCHIORE` (corpus : 4), `BALTHAZAR` (corpus : 4). Cherchées et **absentes** (29) dont `THREE KINGS`, `THREE WISE MEN`, `TROIS ROIS`, `JASPER`, `GASPAR`, `KASPAR`, `BALTASAR`, `BALTAZAR` (aucune clé exacte, en ou fr).

## 3. Candidats tirés d'Iconclass

| famille | notations candidates | dont à nom entre parenthèses | autres (classes, scènes) | clés voisines non retenues (annexe 2) |
|---|---|---|---|---|
| P-1 | **288** | 4 bases (`11H(JOSEPH)`, `11H(JOSEPH OF ARIMATHAEA)`, `11H(LUKE)`, `11I62(JOSEPH)`) | 217 | 14 (+ 20 clés du corpus sans notation, non listées) |
| P-2 | **9** | **0** | 9 (`73B52`, `73B53`, `73B54`, `73B551`, `73B56`, `73B57`, `73B591`, `73B592`, `73B593`) | 21 ; en outre 30 lignes (`73B5*`) portées par les clés génériques `fr:ROIS` et `en:MEN`, listées en D.1.c, non retenues |

**P-1** : la clé `JOSEPH` est portée par des notations de référents distincts, que la fiche donne à départager : `11H(JOSEPH)` (Joseph de Nazareth), `11I62(JOSEPH)` (« Joseph (hors du contexte biblique) »), `11H(JOSEPH OF ARIMATHAEA)`, et, sans nom entre parenthèses, les classes de l'histoire de Joseph (71D…, patriarche), les scènes de la Sainte Famille (73A…, 73E…). `11H(LUKE)` porte `JOSEPH` par une sous-notation de scène (son nom n'est pas une clé de la famille : colonne « son nom est une clé » = non).

**P-2 : doute à trancher (voir § 5).**

## 4. Clés parasites rencontrées

Mécaniques, sans correction (indicateurs : règle V6 du diagnostic ; contexte « complément d'un nom de relation » ; clé égale au nom d'une autre notation d'individu) :
- `CHRIST` dans la liste de `11H(JOSEPH)` : en (complément de nom de relation + retirée par V6), fr (retirée par V6). Cas déjà décrit au DIAGNOSTIC.md § 3.
- Aucune autre clé hors famille n'est signalée par ces indicateurs, dans P-1 comme dans P-2 (les fichiers V0/V6 ne couvrent que les types individu et récit, donc pas les scènes et classes de P-2).
- Clé hors famille **non signalée** mais affichée « (hors famille) » : `GRAAL` dans 11 (en) ou 12 (fr) des 32 notations de `11H(JOSEPH OF ARIMATHAEA)` (mot clé « Graal (Saint) » ; question de sens du diagnostic, non tranchée ici).
- Hors du champ des indicateurs, constaté : le fr de `73B551` reprend le libellé anglais (« the Magi rest on their journey ») : libellé non traduit de la ressource (famille M5 du diagnostic).

## 5. Doutes, écarts et points à remonter

1. **P-2 : peu de candidats Iconclass, et d'un autre genre.** 9 notations seulement, aucune à nom entre parenthèses ; les trois membres (`73B591` Melchior, `73B592` Caspar/Gaspard, `73B593` Balthasar) sont des classes « vie ultérieure de », où la clé du membre n'est **jamais requise** (S = N = 0 pour GASPARD, MELCHIOR, BALTHASAR, CASPAR) ; les scènes françaises de l'Adoration portent la clé générique `ROIS` (nom commun, 153 notations au total), non `ROIS MAGES` ; les scènes anglaises portent `WISE MEN` (5) et la clé `MEN`. Ce n'est pas « presque aucun candidat » au sens strict (9 notations, dont 5 scènes requises), mais la notion de famille « une clé, plusieurs référents » s'applique mal à ce groupe : le pilote mesurera surtout le coût d'un groupe sans individu nommé dans Iconclass. **À décider par l'orchestrateur** : garder P-2 comme deuxième famille, ou la remplacer.
2. **Choix des familles et § 6.3 de la procédure** : le pilote y est prévu sur deux familles **hors du lot 1**, par exemple F20 (Isaac) et G07 (Dioscures) ; les familles du pilote sont ici celles de l'orchestrateur (P-1, P-2). Je n'ai pas vérifié leur appartenance au lot 1 (`CLES_PRIORITAIRES.md` non lu) ; la consigne reprend la règle « ni la fiche ni les critères ne sont corrigés d'après le pilote ».
3. **Avenant du 19/12 (portée explicite)** : appliqué aux fiches (champ B structuré, identifiant de portée cité dans chaque bloc G, ligne obligatoire reproduite telle quelle, une portée par liste de source pour P-2) ; il n'est **pas** reporté dans `PROCEDURE_RELECTURE.md` (je n'y touche pas). Les fiches le disent en A.
4. **Une action de plus au journal** : `seance`, ajoutée aux cinq actions du § 7.1 (ouverture, signature, seconde lecture, désaccord, retrait) pour consigner chaque séance de travail et sa durée. Un mot dans `journal.py` ; à retirer si l'orchestrateur préfère n'utiliser que `ouverture`.
5. **Noms de fichiers** : `fiche_<famille>_v<n>.md` (instruction du 19/12) au lieu de `<famille>_v<n>.md` (§ 4 de la procédure) ; les identifiants de famille sont `P-1` et `P-2`.
6. **Aveugle (§ 7.3), séparation tenue.** Les fiches ne contiennent que des clés, des effectifs agrégés (textes, institutions : lecture du moteur sur le corpus, déjà agrégée par la chaîne `priorites_reelles`), des notations Iconclass avec leurs libellés et leurs listes de noms. Les `formes` de surface lues dans le corpus ne sont pas reprises (test). **Réserve** : les clés « corpus seul » (`fr:MELCHIORE`, `fr:BALTHAZAR`, `fr:MAGES`, `fr:ROIS MAGES`, `en:THREE MAGI`, et en annexe 2 de P-2 `en:MAGI FOLLOW`, `en:NEGRO MAGUS`, `en:KINGS`…) sont, au sens strict, des sorties du moteur sur des textes ; je les ai incluses parce que la consigne demande « la base ou le corpus réel ». Si l'orchestrateur veut un aveugle plus strict, il suffit de ne garder que les clés de la base (`voisines_base_seulement`, et le filtre `existe` de `retenir`).
7. **Clé v2 = proposition non adoptée**, réimplémentée dans `kit/cles.py` (DIAGNOSTIC.md § 2.4 A1 et § 5.3 N1) : tirets `- ‐ ‑ – —` ramenés à l'espace, `’` ramenée à `'`, capitales puis pli NFD sans marques, `Œ` → OE, `Æ` → AE, puis une seconde mise en capitales (pour l'idempotence). **Ce que je n'ai pas choisi** : le pliage de `ß`, `ø`, `ł`, `đ` (sans décomposition NFD) et la ponctuation finale `;` (option N4) ne sont pas traités ; la fusion Pâris/Paris est conservée. Sur les clés de ces deux familles, v1 et v2 ne diffèrent que pour les variantes à trait d'union ou à apostrophe typographique **dérivées** par script (annexe 1.c, marquées « sans valeur d'attestation ») ; aucune clé relevée ne se confond avec une autre en v2 (annexe 1.d), et les graphies voisines (`MELCHIOR`/`MELCHIORE`, `BALTHASAR`/`BALTHAZAR`, `GASPARD`/`CASPAR`) ne sont rapprochées ni par v1 ni par v2 : ce sont des alias à déclarer par le relecteur (dit dans la fiche).
8. **Clé v1 et moteur** : `cles.cle_v1` égale `normaliser_nom/2` sur plus de 2 000 formes (une clé de la base sur sept, en trois graphies), sur 50 noms choisis (accents, ligatures, espaces insécables) et sur **tous les points de code Unicode** (1 112 063), à une réserve mesurée : 55 points de code dont la majuscule est une lettre ajoutée par Unicode 16, inconnue de la base de Python 3.13 (Unicode 15.1) ; le test exige que tout écart se limite à ce cas (majuscule absente de la base de Python) et reste inférieur à 100. Deux points de détail traités et testés : `normalize_space` du moteur ne tient pas U+001C à U+001F pour des espaces (Python oui) ; les majuscules sont les majuscules **simples** (ß, ŉ, ﬁ restent inchangés ; ᾳ → ᾼ).
9. **Journal** : l'ancre `journal.ancre` s'ajoute au journal demandé (même principe que `historique_ancre` de K) ; elle rend visible une troncature. **Limite** : un journal et son ancre réécrits ensemble, en entier et de façon cohérente, ne se détectent pas ; l'empreinte de tête affichée à chaque ajout est à noter hors du dossier.
10. L'analyseur de `requetes_index.pl` est la copie de celui du 17/12 (SHA-256 `31260fce…`), plus la lecture du 6e argument ; il redonne les nombres (notations, S, N) des 17 560 clés de `nom_cles_agreg.tsv` sans écart (test).

## 6. Tests lancés

`python3 -m pytest -q tests` depuis ce dossier : **57 passés** (aucun désactivé, aucun ajusté) ; journal 20, clés 25, fiches 12.
- chaîne d'empreintes : altération d'une ligne passée (avec ou sans recalcul de l'empreinte de la ligne), ligne retirée, troncature (ancre), ajout refusé sur chaîne altérée et **rien n'est écrit** ;
- refus de réécriture : numéro existant ou sauté, entrées invalides, nom de fiche invalide, ancre absente (jamais recréée en silence), fiche signée modifiée sur place, code de sortie de la ligne de commande ;
- clés v1 identiques au moteur, appelé par `swipl` (`tests/moteur_cles.pl`, `LC_ALL=C.UTF-8`), v2 conforme aux exemples du diagnostic, idempotente ;
- fiches : reconstruction identique deux fois et identique aux fiches livrées ; aucun champ de jugement rempli (B, C, D.2, E, F, G, A, I, H) ; portée, exemple « sans valeur » et ligne obligatoire présents dans chaque bloc G ; absence des `formes` du corpus et des marques de sources ; clés relevées présentes dans la base ou le corpus, effectifs égaux à ceux de `nom_cles_agreg.tsv` et `freq_reel.tsv`.

## 7. Cas non couverts

- Aucune source externe n'a été consultée (aucun identifiant d'autorité n'est donné : le champ est du relecteur). Les libellés viennent d'`iconclass.pl` seul (fr, en).
- Les notations `11HH(…)` (saintes) ne sont pas compilées (DIAGNOSTIC.md § 4) : ne concerne ni Joseph ni les Mages ; le champ H reçoit ce que le relecteur constate.
- Les indicateurs de clé parasite n'existent que pour les notations de type individu et récit (fichiers V0/V6 du diagnostic) ; aucun jugement n'est porté sur les clés non signalées.
- Pas de seconde lecture, pas de prise en main chronométrée : le kit les permet (journal), rien n'a été mesuré.
- La fiche est longue pour P-1 (217 lignes en D.1.b) : c'est l'effet de la clé `JOSEPH` (252 notations) ; le pilote dira si cela pèse sur la charge.

## 6. Avenant de l'orchestrateur (19/12/2026, après ce rapport)

- **P-2 remplacée.** Les Mages n'ont aucune notation à nom entre parenthèses et leurs clés ne sont jamais requises pour les membres (S = N = 0) : une clôture n'y aurait aucun effet sur le codage. P-2 devient **« Jupiter (Zeus) »** : personne mythologique, un référent probable porté par plusieurs clés selon la tradition (latine, grecque), avec un homonyme astronomique (planète). Clés retenues : fr:JUPITER (115 notations, 3 textes réels), fr:ZEUS (53, 1), en:JUPITER (124, 8), en:ZEUS (53, 6), en:JOVE (corpus seul, 1). 126 notations candidates. Contraste avec P-1 : P-1 = une clé, plusieurs référents ; P-2 = plusieurs clés, un référent probable, alias interlingue et inter-traditions à qualifier (certain ou incertain).
- La fiche des Mages est gardée sous `ecartees/fiche_P-2_mages_v1_ecartee.md` ; les sections 2 et 3 ci-dessus la décrivent encore et ne sont pas réécrites.
- `voisines_base_seulement=True` pour P-2 (aveugle plus strict, réserve 5 du § 5).
- Deux tests encodaient le choix des Mages : `test_cles_retenues_attendues_de_lorchestrateur` (attendus de P-2 remplacés par les clés de Jupiter) et la consigne propre aux groupes de `test_portee_explicite_et_ligne_obligatoire`, désormais conditionnée à `stats['groupe']`. C'est un changement de spécification (le choix de famille), non un ajustement à l'implémentation. Rejeu : 57 tests passés.
