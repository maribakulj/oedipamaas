# F-2 et F-26 : fréquence des conflits d'alias et de l'incomplétude de la première combinaison, avec le K Iconclass (AAT du 17/12)

Rôle : `prolog-engineer` (Sonnet), contrat « deux mesures décidées le 15/12 (F-2, F-26) », 17/12/2026.
Aucun fichier suivi par git n'a été modifié (`git status` vide, HEAD `ab375f7e265d05df14154d8a58e89eb2a4b42a57`). Le critère A n'est pas implémenté : la
recherche exhaustive est un outil de mesure à part (`outils/hook_f26.pl`), qui enveloppe le moteur en mémoire. Aucune référence scellée, aucun jeu
indépendant, aucun script de construction de qualification n'ont été ouverts. Aucune référence de développement non plus : la commande de
mesure est `outils/bancs/mesurer_moteur.pl` appelée directement, sans `--reference`.

**L'AAT de ce K est l'extraction par le point SPARQL de `data.getty.edu/vocab` du 17/12/2026 (modèle Linked Art converti ; CC0), et non `explicit.zip`**
(introuvable depuis le 15/12). Les comptes d'AAT et les empreintes de `explicit.zip` ne s'appliquent pas à ce K.

## 0. Résultats en bref

| mesure | résultat |
|---|---|
| **F-2** : conflits « alias non certain contre `distincts` certain » dans ce K | **0**. Le K ne contient **aucun individu** : 0 `designe`, 0 `alias`, 0 `distincts`, 0 `exhaustif(designe)`. Couples d'individus ou de clés, chemins, composantes touchées : tous à 0. Le taux n'est pas défini (0 individu), il n'est pas « 0 % ». |
| F-2, suite (effet sur INC-6, excès de prudence de F-3) | **non mesuré** : la condition posée (« si des conflits existent ») n'est pas remplie. INC-6 n'a rejeté aucune combinaison dans les 7 certifications à au moins deux noms analysées (une seule classe de couple de noms peut la déclencher : il faut des individus). |
| **F-26** : incomplétudes de la première combinaison, banc de développement `v3/cas` (216 cas, 1 494 textes) | **0** sur 5 certifications à au moins deux atomes `nom` (3 requêtes). Wilson 95 % : [0 ; 0,434] (certifications), [0 ; 0,562] (requêtes). |
| F-26, codage libre du banc vertical de développement, **sous-échantillon 1/5** (40 fiches, 120 textes ; les 600 textes ne sont pas disponibles ici) | **0** sur 2 certifications à au moins deux atomes `nom`. Wilson 95 % : [0 ; 0,658]. |
| F-26, total | **0 sur 7** certifications à au moins deux noms ; Wilson 95 % [0 ; 0,354]. 0 requête changerait de statut avec le critère A : `etablie` 0 → 0, `etablie_sous_hypotheses` 47 → 47 ; au codage `conditionnel` 17 270 → 17 270, `etabli` 0 → 0. |

**Ce que le 0 veut dire.** Il est **structurel**, non statistique. Le motif de l'incomplétude (`docs/POLITIQUE_PREFERENCE.md`, § 6.1 bis) demande au moins deux
atomes `nom` « couplés par INC-5 étendue ou INC-6 ». Ces deux incompatibilités ne lisent que les candidats de nom à `individus_retenus/6` **non vide**
(`satisfaction.pl`, `inc5_appuis_violee/3`, `comp_de_classe/7` : `Is \== []`), c'est-à-dire des `designe` dans K. Avec un K sans individu, `Dom(L, C)` est vide pour toute clé :
INC-5 étendue et INC-6 ne peuvent jamais mordre, et aucun candidat de nom n'a de couple relié. La mesure le confirme : 0 candidat de nom relié à un individu de K dans les 7
certifications (le contrôle positif en compte 5 et 4, § 5). De plus, dans ce K aucune désignation n'est certainement exhaustive (aucune source de clôture : P-1, F-1) ; tout candidat
de nom est donc `designation_par_cle` sous `designation_supposee`, et toute certification à nom est sous hypothèses quel que soit l'ordre des combinaisons. Pour 5 des 7
certifications, les hypothèses de contrainte `Hc` ne sont de plus pas vides (`distinction_supposee` entre deux noms), ce qui interdit toute combinaison sans hypothèse.
**Conséquence pour les décisions : cette mesure ne peut ni confirmer ni infirmer le motif tant que K ne déclare pas d'individus** ; elle dit seulement que, sur
K Iconclass, le critère A n'aurait aucun effet, et qu'aucun alias ne peut y être en conflit.

## 1. Versions, empreintes

| objet | valeur |
|---|---|
| dépôt | `/home/user/oedipamaas`, `main`, HEAD `ab375f7e265d05df14154d8a58e89eb2a4b42a57` (fusion PR #49), arbre propre avant et après |
| SWI-Prolog | 11.0.3 (la CI teste 11.0.0 ; écart déjà consigné dans `RECONSTRUCTION_1512.md`) |
| Python | 3.13.18 (dépouillement seulement) ; Stanza 1.10.1 (définitions, comme `mesurer_moteur.pl`) ; UDPipe 1 : `english-ewt-ud-2.5-191206.udpipe` 784bd0fa…d9957, `french-gsd-ud-2.5-191206.udpipe` 3b10b4c8…bea30 (textes) |
| K | `/home/user/donnees/k/iconclass_04_aat202612/`, K nommé `k_iconclass_0_4_aat202612`, mode `complet`, usage `normal`, empreinte de K `15fd3608eb2c86be3dfaa3ab3fed32a6950cf8a18f9508eb8e71fb76ca2a9597`, SHA-256 de `k.pl` `a36ed2f6e04585c0f9a1ec68df275c6668334203cbfd0fbea409c0f3f7d50b5f` (`journaux/empreintes_k.txt`) |
| configuration de K | `/home/user/donnees/k/configs_locales/iconclass_04_aat202612.pl`, SHA-256 `7eaeb9a3c36e600269440bda4c97496c483d1d61e5309986dbbc81673c06ceb4` ; construit le 17/12 à 02:00 (code 0, 795 s) |
| AAT du K | `SPARQL data.getty.edu/vocab, extraction du 2026-12-17, modèle Linked Art converti` (CC0 1.0) ; **pas** `explicit.zip` |
| base | `/home/user/donnees/base/` (chaîne reconstruite le 15/12 sur `b4c6dae`) ; empreintes dans `journaux/empreintes_base.txt` (`requetes_index.pl`, `libelles_lus.pl`, `definitions_index.pl`, `ressources.qlf`, `iconclass.qlf`, `wordnet.qlf`, manifestes…) |
| **base périmée par rapport à `main`** | `reconstruire_chaine.pl --controle` dit « chaîne à refaire » : 7 fichiers de code ont changé depuis `b4c6dae` (`definitions.pl`, `preference.pl`, `protocole.pl`, `satisfaction.pl`, `sortie_noyau.pl`, `requetes_iconclass.pl`, `outils/requetes/compiler_tout.pl`) : G1, F-28 (notes de renforcement, aucune règle au registre), commentaires. La base n'a pas été reconstruite (hors contrat). Le banc `v3/cas` compile ses définitions à l'exécution et ne lit pas `requetes_index.pl` ; le codage, lui, lit `requetes_index.pl` de la chaîne du 15/12. Le diff de compilation est un remaniement et des notes, non une règle nouvelle, mais **l'égalité des requêtes compilées avec celles de `main` n'a pas été vérifiée** (limite). |

## 2. Commandes (toutes dans `outils/`, journaux dans `journaux/`, sorties brutes dans `brut/`)

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
# entrée du banc de développement : les 216 cas de bancs_phase1/v3/cas, tels que l'outil les lit (charger_cas puis entree)
python3 -I outils/preparer_entree.py /home/user/oedipamaas donnees_entree/bancs_phase1/v3/cas donnees_entree/entree_dev_v3.json   # 216 cas, 1 494 textes
# (a) mesure sans crochet, (b) avec crochet : la commande de c5 de la campagne mesure_noyau04_6f09031 (ulimit -v 9 Go, --stack-limit=3g)
outils/lancer_dev_v3.sh dev_v3_sans_crochet sans
outils/lancer_dev_v3.sh dev_v3_avec_crochet avec_crochet    # swipl --stack-limit=3g hook_f26.pl outils/bancs/mesurer_moteur.pl BASE ENTREE SORTIE --k …/iconclass_04_aat202612
# codage libre, banc vertical de développement, sous-échantillon 1/5 (outils/vertical/coder.pl, OEDIPAMAAS_DELAI=300)
python3 -I outils/preparer_textes_vertical.py donnees_entree/textes_vertical_branche.json donnees_entree/fiches_vertical_1sur5.json
outils/lancer_codage.sh codage_v1sur5_avec_crochet avec_crochet
outils/lancer_codage.sh codage_v1sur5_sans_crochet sans
# F-2 : compteur de conflits de K (Prolog), sur K Iconclass puis quatre contrôles du harnais de test
swipl --stack-limit=3g outils/f2_conflits.pl /home/user/oedipamaas /home/user/donnees/k/iconclass_04_aat202612 brut/f2_iconclass_04_aat202612.json
swipl outils/f2_conflits.pl /home/user/oedipamaas --module-harnais kc_direct|kc_chemin|kc_aucun|kc_certain journaux/f2_controle_<cas>.json
# contrôle positif de F-26 (le contre-exemple ce_incompletude)
F26_DEPOT=/home/user/oedipamaas F26_SORTIE=… F26_COMPTES=… swipl outils/hook_f26.pl outils/controle_positif_f26.pl
# dépouillement
python3 -I outils/depouiller.py dev … ; python3 -I outils/depouiller.py codage … ; python3 -I outils/tableau_certifications.py …
```
Durées : dev v3 sans crochet 197 s, avec 149 s (le chargement de K seul prend 70 à 100 s) ; codage 1/5 avec crochet 1 110 s ; F-2 71 s.

**Les bancs.** Les 216 cas sont ceux de `bancs_phase1/v3/cas` (neuf familles de 24 cas), lus sur la branche `donnees/banc-graphes` (le dossier `/home/user/donnees/bancs_phase1/`
n'existe pas dans ce conteneur ; empreintes identiques à celles du worktree de données, `journaux/sha256_cas_branche.txt`). Contrôle de la partition : les 216 cas n'ont que des
constructions et des familles lexicales de **développement** dans `bancs/phase1/repartition.json` (0 hors développement) ; aucun cas de qualification. Comme à la mesure du
07/12 (c5), 216 cas, 1 494 textes (743 en, 751 fr).
**Le codage.** Les 600 textes de `vertical/textes.json` et `fiches.json` ne sont **nulle part** dans cet environnement ni dans l'archive de données. La branche contient
`banc_graphes/textes_vertical.json` : « une fiche sur cinq, 40 fiches et 120 textes » du développement vertical (`docs/BANC_GRAPHES.md`, § 1). J'ai mesuré ce sous-échantillon
(SHA-256 de l'entrée `8447b46f…3eb1`) ; les notations visées (fiches.json) manquent et sont remplacées par « inconnue » : la mesure ne lit que les statuts de tous les codes.

## 3. F-2 : les conflits d'alias dans K Iconclass

Outil : `outils/f2_conflits.pl` (Prolog ; lecture de K chargé et validé par `choix_k`, INV-K5 compris ; ne modifie rien). Le **conflit** est défini comme `lies_inc5/3` (B5) :
deux individus d'une même composante d'alias quelconques dont les classes d'alias certains sont séparées par un `distincts` certain ; couple relié par INC-6, non relié par INC-5.
Les certitudes sont celles du moteur (`certain_fondement/1`).

| quantité | K Iconclass `aat202612` |
|---|---|
| individus (nœuds d'alias, de distincts ou de designe) | **0** |
| `designe` / `exhaustif(designe)` / termes `individu` | 0 / 0 / 0 |
| alias certains / non certains | 0 / 0 |
| `distincts` certains / non certains | 0 / 0 |
| paires de classes d'alias certains séparées par un `distincts` certain | 0 |
| **conflits** : paires de classes en conflit / couples d'individus / couples de clés | **0 / 0 / 0** |
| composantes d'alias touchées ; avec un alias non certain | 0 ; 0 |
| chemins d'alias (plus court chemin par paire en conflit) | aucun ; exemples : aucun |
| conflits directs (un pas non certain) / par chemin | 0 / 0 |
| violations d'INV-K5 | 0 |
| recompte indépendant par les prédicats du moteur (`alias_mem/5` mode `tout` ET `certainement_distincts/4`, tous les couples) | 0, concordant |

Vérification au fichier : `k.pl` ne contient aucun terme `individu(`, `relation_individus(`, `designe(`, `alias(`, `distincts(`, `exhaustif(` (grep : 0) ; `rapport.txt` de la construction : `compiler_alias`, `compiler_designe`,
`compiler_distincts`, `compiler_exhaustifs_designation`, `compiler_relations_d_individus_non_attestees` à 0. Les individus d'un K n'y entrent que par `individu(Id, Source, Noms)`
(`oedipamaas/k/compiler.pl`, `individus_k/11`), déclaré dans la configuration ; seules les configurations de la verticale en déclarent (six individus, avec quelques `relation_individus` : alias et distinctions ; ces K ne sont pas construits ici). Les relations `instance`
de WordNet (1 743) restent des relations entre concepts.

**Réponse à la décision F-2/F-3.** La mesure ne trouve pas de perte de preuves due à un alias que K réfute (0 conflit, INC-6 n'a rien rejeté) : rien n'appuie un revirement de (a) sur INC-6
(F-3). Cette absence tient à l'absence d'individus, non à une propriété des alias : la question reste ouverte tant que K ne déclare pas d'individus, d'alias et de distinctions. La mesure se rejoue telle
quelle sur tout K futur (`f2_conflits.pl`).

## 4. F-26 : l'incomplétude de la première combinaison

Outil : `outils/hook_f26.pl`. Il enveloppe `satisfaction:resoudre/6` en mémoire (`prolog_wrap`), laisse le résultat du moteur intact et lit ensuite les certifications `M:cert/1` que le moteur
vient de poser. Pour chaque certification à au moins deux atomes `nom` : (i) le statut rendu de la requête ; (ii) la classe de la certification ; (iii) **la recherche exhaustive d'une combinaison sans
hypothèse**, copie de `z_existe/6` (note formelle du 15/12, `gen_classe.pl`) : candidats de L = 0 de chaque atome, `choix_conjoint/7` (INC-1 à INC-5, par rebroussement) puis `inc6_violee/5`, sous `Hc = []` ;
(iv) le contrôle que la première combinaison recalculée a la même classe que celle du moteur ; (v) le nombre de candidats de nom reliés à des individus de K, le nombre de combinaisons atteignables et
admissibles. **Incomplet** = classe `sous` et combinaison sans hypothèse existante (le motif de § 6.1 bis).

### 4.1 Banc de développement `v3/cas` (216 cas, 1 494 textes ; politique `historique`, G1 fusionnée)

| quantité | valeur |
|---|---|
| paires mesurées (requête suffisante × texte) | 1 494 (en 743, fr 751) |
| statuts rendus (identiques avec et sans crochet, 1 494 sur 1 494) | `etablie_sous_hypotheses` 47 (en 29, fr 18), `inconnue` 1 447, `etablie` 0 |
| cas (définitions) dont la requête a au moins un / au moins deux atomes `nom` | 104 / 49 sur 216 |
| requêtes (paires) à au moins un / au moins deux atomes `nom` | 715 / 335 sur 1 494 |
| requêtes à nom ayant une certification (`etablie_sous_hypotheses`) | 13 (16 certifications à au moins un nom) |
| **certifications à au moins deux noms** | **5** (3 requêtes : `ep-018` en, `ep-018` fr, `mn-006` en) ; 5 sous hypothèses, 0 vraie |
| combinaison sans hypothèse (recherche exhaustive) | impossible pour les 5 : `Hc` non vide (`distinction_supposee` entre deux noms) |
| **incomplétudes** | **0** (Wilson 95 % : 0/5 [0 ; 0,434] ; 0/3 requêtes [0 ; 0,562]) |
| candidats de nom reliés à un individu de K ; combinaisons écartées par INC-1 à INC-5 / INC-6 | 0 ; 0 / 0 |
| alertes du crochet (première combinaison différente, `vraie` sans combinaison nulle) ; analyses interrompues | 0 ; 0 |
| couverture : `etablie` contre `etablie_sous_hypotheses` avec le critère A | 0 → 0 ; 47 → 47 (aucun changement) |

### 4.2 Codage libre, sous-échantillon 1/5 du banc vertical de développement (40 fiches, 120 textes, 20 en et 20 fr ; K Iconclass ; `historique`)

| quantité | valeur |
|---|---|
| requêtes résolues (suffisantes et nécessaires, tous textes) | 288 264 (`etablie_sous_hypotheses` 78 970, `inconnue` 208 334, `non_certifiee` 960) |
| requêtes à au moins un / au moins deux atomes `nom` | 12 788 / 2 550 |
| certifications à au moins un nom | 422 (toutes sous hypothèses) |
| **certifications à au moins deux noms** | **2** (`73A236` en, `97C41` en ; 2 requêtes) ; statut rendu `etablie_sous_hypotheses`, classe `sous` |
| combinaison sans hypothèse (recherche exhaustive) | n'existe pas (`Hc` vide, mais aucun candidat de nom de L = 0 : `designation_par_cle`) |
| **incomplétudes** | **0** (Wilson 95 % : 0/2 [0 ; 0,658]) |
| candidats de nom reliés à un individu de K ; combinaisons écartées par INC-6 | 0 ; 0 |
| codes par statut (40 fiches, 3 textes chacune ; 2 textes interrompus à 300 s, garde-fou) | `conditionnel` 17 270, `sans_suffisante` 42 848, `non_certifie` 97, `etabli` 0 |
| couverture : `conditionnel` contre `etabli` avec le critère A | 17 270 → 17 270 ; 0 → 0 |

**Non-perturbation du codage** : la même passe sans crochet (1 096 s contre 1 110 s) donne exactement les mêmes comptes de codes pour les 120 textes (0 texte dont les comptes diffèrent ; les 2 mêmes textes interrompus à 300 s).

### 4.3 Les 7 certifications à au moins deux noms (`brut/tableau_certifications.md`)

| banc | requête | langue du texte | statut rendu | classe de la certification | atomes nom | Hc vide | recherche exhaustive d'une combinaison sans hypothèse | candidats de nom reliés à un individu de K | combinaisons atteignables / admissibles INC-6 |
|---|---|---|---|---|---|---|---|---|---|
| dev v3 | ep-018 | en | etablie_sous_hypotheses | sous | 4 | non | impossible (Hc non vide) | 0 | 78 / 78 |
| dev v3 | ep-018 | en | etablie_sous_hypotheses | sous | 4 | non | impossible (Hc non vide) | 0 | 78 / 78 |
| dev v3 | mn-006 | en | etablie_sous_hypotheses | sous | 2 | non | impossible (Hc non vide) | 0 | 320 / 320 |
| dev v3 | ep-018 | fr | etablie_sous_hypotheses | sous | 4 | non | impossible (Hc non vide) | 0 | 55 / 55 |
| dev v3 | ep-018 | fr | etablie_sous_hypotheses | sous | 4 | non | impossible (Hc non vide) | 0 | 55 / 55 |
| codage 1/5 | 73A236 | en | etablie_sous_hypotheses | sous | 2 | oui | n existe pas | 0 | 2 / 2 |
| codage 1/5 | 97C41 | en | etablie_sous_hypotheses | sous | 2 | oui | n existe pas | 0 | 48 / 48 |

(Les deux lignes `ep-018` en sont deux certifications distinctes d'une même requête ; de même les deux lignes `ep-018` fr.)

### 4.4 Taux

Parmi les requêtes à au moins deux atomes `nom` : 3 sur 335 sont certifiées au banc `v3/cas` (0,9 % ; Wilson [0,3 ; 2,6] %), 2 sur 2 550 au codage (0,08 % ; [0,02 ; 0,29] %).
Parmi les certifications à au moins deux noms, 0 sur 7 est incomplète (Wilson 95 % [0 ; 35,4] %). Le nombre de cas est trop petit pour une borne serrée : **le résultat repose sur
l'argument structurel du § 0, pas sur ces intervalles**.

## 5. Contrôles de l'outillage

- **Contrôle positif de F-26** (`outils/controle_positif_f26.pl`, copie réduite de `ce_incompletude`) : `historique` rend `etablie_sous_hypotheses` ; le crochet rapporte **exactement 1 incomplétude**
  (combinaison sans hypothèse trouvée ; 14 combinaisons atteignables sur 18 : INC-5 étendue mord ; 5 candidats de nom reliés à des individus). Cas négatif (deux noms visant le même individu) :
  `etablie`, 0 incomplétude (`journaux/controle_positif*`). Même verdict que la mesure du 15/12.
- **Non-perturbation, banc `v3/cas`** : 1 494 textes comparés, 0 différence de résultat du noyau (statut, détail, hypothèses, natures) entre exécution avec et sans crochet.
- **Contrôles positifs de F-2** (`journaux/f2_controle_*.json`, K de test du harnais) : conflit direct DAVID/GOLIATH (alias proposé, `distincts` attesté) : 1 conflit, 1 direct ; conflit par chemin
  i1 – i2 – i3 : 1 conflit, 0 direct ; alias proposé sans `distincts` : 0 ; alias certain et distincts dans des composantes séparées : 0. Le recompte par les prédicats du moteur concorde dans les quatre cas.
- **Tests plunit existants** (`journaux/tests_plunit_existants.log`) : `test_preference_classe` 32/32, `test_preference_g1` 7/7, `test_preference_g1_spec` 48/48, `test_noms_propres` 149/149, `test_k_iconclass` 34/34 : tous réussis.

## 6. Limites et cas non couverts

1. **La mesure est vide par construction** (§ 0) : K Iconclass n'a aucun individu. Elle ne dit rien d'un K qui en déclarerait (clôtures par relecteur, F-1 (b) ; K de la verticale : six individus d'essai, avec des alias et des distinctions, non construit ici). La fréquence réelle de l'incomplétude ne sera mesurable qu'avec ce genre de K.
2. **Codage : sous-échantillon 1/5 seulement** (120 textes sur 600), notations visées inconnues ; les 600 textes ne sont pas disponibles. Deux textes ont atteint le garde-fou de 300 s (comme 8 sur 600 à la mesure du 07/12) : leurs requêtes déjà résolues sont comptées, le reste non.
3. **Base périmée par rapport à `main`** (§ 1) : `requetes_index.pl` date de la chaîne du 15/12 ; non reconstruit, hors contrat.
4. **Le crochet ne regarde que les requêtes dont la résolution est allée à terme** (statut `etablie*`, `complet`) : une requête interrompue avec des certifications partielles n'est pas analysée (0 cas observé).
5. **Seule la politique `historique`** est mesurée (G1 fait que la politique ne change pas la classe).
6. **F-2** : le compteur donne les conflits au niveau des classes d'alias (la règle par couple de B5). La limite déclarée de B5 (conflit sur un nœud intermédiaire d'un chemin, lecture exacte NP-complète) n'est pas mesurée à part ; sans individu, elle est vide.
7. **F-3 (b)** « appliquer à INC-6 la règle de couple de B5 » n'est pas définie assez précisément pour être simulée (que remplace-t-on dans `comp_de_classe/7` ?) : non simulée, et sans objet ici (0 conflit).
8. Durées et mémoire ne sont pas des mesures de performance (processus parallèles possibles pendant la mesure).

## 7. Fichiers

`RESULTATS.md` ; `SHA256SUMS` ; `outils/` (`hook_f26.pl`, `f2_conflits.pl`, `controle_positif_f26.pl`, `preparer_entree.py`, `preparer_textes_vertical.py`, `depouiller.py`, `tableau_certifications.py`, `lancer_dev_v3.sh`, `lancer_codage.sh`) ;
`brut/` (sorties brutes : `brut_dev_v3_*.json`, `f26_*.jsonl`, `f26_comptes_*.json`, `codage_*.json`, `f2_iconclass_04_aat202612.json`, `depouillement_*.json`, `tableau_certifications.md`) ;
`journaux/` (journaux, durées, contrôles, tests, empreintes de K et de la base) ; `donnees_entree/` (entrées des bancs, copiées de la branche de données, jamais modifiées).

**Justification de Python** (`docs/ARCHITECTURE_LANGAGES.md`, § 5) : trois petits scripts de préparation et de dépouillement (JSON, intervalles de Wilson, tableaux) qui ne touchent aucune connaissance ni composant du moteur
(`docs/AUDIT_LANGAGES.md`, ligne 16, outils de mesure). Tout ce qui interroge K ou le moteur est en Prolog.
