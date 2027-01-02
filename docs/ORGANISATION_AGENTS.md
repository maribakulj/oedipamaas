# L'organisation des agents et la délégation entre modèles (28/11)

**Le principe, fixé par la propriétaire :**
- la qualité scientifique, formelle et technique est une contrainte absolue ;
- une tâche va au modèle le moins coûteux dont on a raisonnablement établi qu'il la fait à qualité égale ;
- l'équivalence ne se présume pas : elle se qualifie, sur un petit échantillon, par des critères indépendants du modèle
  (§ 6).

La politique courte est dans `CLAUDE.md`. Ce document en donne le détail. Les instructions propres à chaque rôle sont
dans `.claude/agents/<rôle>.md`.

## 1. Ce que l'environnement prend en charge (vérifié le 28/11, Claude Code 2.1.332)

- **Le frontmatter d'un sous-agent** (`.claude/agents/<nom>.md`) prend en charge, entre autres champs : `name`,
  `description`, `tools`, `disallowedTools`, `model` (`opus`, `sonnet`, `haiku`, un identifiant complet, ou `inherit`),
  `effort` (`low` à `max`, selon le modèle), `permissionMode`, `maxTurns` et `color`. Les fichiers ajoutés pendant une
  session sont pris en compte sans la redémarrer. Source : la documentation des sous-agents de Claude Code.
- **Quel modèle s'applique.** L'ordre est le suivant :
  1. le paramètre `model` passé à l'outil Agent ;
  2. le `model` du frontmatter ;
  3. `CLAUDE_CODE_SUBAGENT_MODEL` ;
  4. le modèle de la conversation.

  Aucune de ces variables n'est définie dans l'environnement. **L'orchestrateur ne passe donc pas de `model` à l'appel :
  c'est le frontmatter qui décide.**
- **Quel effort s'applique.** `effort` du frontmatter fixe l'effort du sous-agent. Seule `CLAUDE_CODE_EFFORT_LEVEL`
  passerait avant lui, et elle n'est pas définie.
- **Le modèle effectivement employé se vérifie** dans la transcription du sous-agent, par le champ `model` de ses
  réponses, et non par son nom ni par sa spécialité :
  ```bash
  grep -o '"model":"[^"]*"' ~/.claude/projects/<projet>/<session>/subagents/agent-<id>.jsonl | sort | uniq -c
  ```
  Le résultat est consigné au journal (§ 7).
- **Ce qui a été constaté le 28/11 :**
  - la session a d'abord refusé l'appel par `subagent_type`, alors que le dossier `.claude/agents/` venait d'être créé
    comme lien symbolique ;
  - une fois le lien remplacé par un vrai dossier, les rôles sont apparus après quelques minutes ;
  - les agents lancés entre-temps ont été appelés comme agents généraux, avec le `model` et l'`effort` du rôle passés
    explicitement, et un prompt qui leur fait lire d'abord le fichier du rôle.

  Leur modèle a été vérifié dans la transcription, comme pour les autres. Le dossier doit être un vrai dossier : un lien
  symbolique ne semble pas suivi.

## 2. Les rôles

| agent | modèle | effort | ce qu'il fait |
|---|---|---|---|
| `formal-architect` | opus | high | fondements, décisions formelles et ontologiques, propriétés de sûreté, expressivité, contradictions entre spécifications, contre-modèles difficiles |
| `semantic-auditor` | opus | high | revue ciblée des modifications critiques (noyau, vérificateur, oracle, interpréteur de référence) ; adjudication des désaccords sémantiques complexes |
| `prolog-engineer` | sonnet | high | implémentation Prolog d'après une spécification approuvée |
| `python-engineer` | sonnet | high | implémentation Python : outils, validateurs, adaptateurs, interpréteur de référence |
| `test-engineer` | sonnet | high | tests unitaires, génératifs, différentiels et métamorphiques, écrits d'après la spécification et non d'après le code |
| `semantic-annotator` | sonnet | high | annotation indépendante des bancs, au niveau (a), selon le guide |
| `formal-representer` | sonnet | high | représentation formelle des cas dans le langage de référence (nr-1), sans voir la référence ; **délégation en qualification** (§ 6) |
| `researcher` | sonnet | high | études bibliographiques et analyses de ressources, avec des références vérifiées |
| `code-reviewer` | sonnet | high | première revue indépendante d'une implémentation ; lecture et exécution seulement |
| `data-operator` | haiku | low | inventaires, extractions, manifestes, archivage, conversions simples, contrôles de format |
| `ci-investigator` | haiku | low | extraction des résultats de CI et première analyse des journaux |

**L'orchestrateur** est la session principale (Opus). Il garde :
- les corrections de la proposition de sûreté ;
- les décisions formelles ;
- la spécification de la supervaluation ;
- les arbitrages conceptuels ;
- l'intégration (commits, PR, fusions) ;
- la synthèse.

Il ne fait pas lui-même l'implémentation ordinaire qui peut être déléguée. Il ne relit pas les résultats bruts : il lit
les synthèses et les fichiers qu'elles citent.

**Un script plutôt qu'un modèle** dès qu'une tâche est déterministe : un comptage, une somme de contrôle, une
comparaison de statuts, un manifeste.

## 3. Le contrat d'une tâche déléguée

Chaque délégation donne, et seulement ce qui est nécessaire :

```
Objectif :
Spécification : fichiers et sections à lire (pas tout le corpus des fondements, pas l'historique)
Périmètre : ce que la tâche touche
Invariants : ce qui doit rester vrai
Interdit : ce qu'elle ne lit pas et ce qu'elle ne modifie pas
Critères d'acceptation :
Tests attendus :
Escalade : quand s'arrêter et remonter (§ 5)
Langage : Prolog pour une responsabilité du moteur (ARCHITECTURE_LANGAGES § 5) ; sinon la justification écrite
Sortie : le fichier de résultats détaillés ; la synthèse à rendre
```

**Les règles communes,** rappelées dans chaque fichier d'agent :
- **Les agents ne commitent ni ne poussent.** C'est l'orchestrateur qui le fait, après la revue. Une seule exception : l'archivage
  mécanique sur la branche de données, quand le contrat le demande (`data-operator`). La ligne `Co-Authored-By` du
  commit nomme alors le modèle qui l'a fait.

  Cette exception est validée par la propriétaire, à trois conditions :
  - l'archivage est mécanique, contrôlé, et limité au périmètre autorisé ;
  - les caches, les fichiers `.pyc` et les artefacts régénérables inutiles en sont exclus ;
  - **la licence de chaque ressource est vérifiée avant tout archivage public**, puisque le dépôt est public. Un
    fichier tiré d'une ressource dont la licence n'est pas vérifiée n'est pas archivé. Il est seulement décrit, avec
    son empreinte et le moyen de le régénérer.
- **Chaque agent a son propre dossier de brouillon**, sous le scratchpad de la session : `<scratchpad>/<rôle>_<tâche>/`.
  Ne jamais partager un dossier entre deux agents, en particulier entre deux annotateurs (une indépendance a été perdue
  ainsi, `BANCS_PHASE1.md`, § 9.5).
- **Les résultats détaillés vont dans des fichiers.** Le rapport final est une synthèse courte qui cite ces fichiers et
  nomme le modèle employé.
- **Les données restent hors des branches de code.** Elles vont sous `/home/user/donnees/` et sur la branche orpheline
  `donnees/banc-graphes`.
- **La séparation entre développement et qualification est impérative.** Aucun agent n'ouvre :
  - `/home/user/donnees/banc_qualif/reference.json`, `/home/user/donnees/banc_qualif2/reference_*.json`,
    `/home/user/donnees/banc_scelle/reference.json`, ni aucun `reference_autorisee.json` ;
  - le jeu indépendant : `jeu.json` de la branche `donnees/qualification-independante`,
    `/home/user/donnees/qualification_independante/`, le worktree `/home/user/oedipamaas-qualif-wt` ;
  - les scripts de construction de ces jeux : `build_ref.py`, `verif.py`, `build1.py`, `check1.py`, `build_ref2.py`,
    `verify_ref2.py`, `build3.py`, `check3.py`.
- **L'oracle, les références et les critères d'acceptation ne se modifient jamais d'après les sorties du moteur.** Un test
  ne s'ajuste pas pour faire passer une implémentation. On ne désactive aucun test. On garde les mesures défavorables et
  anciennes. Pas de repli silencieux.
- **Aucune information personnelle de la propriétaire** dans une requête extérieure.
- Le français pour les documents et les rapports.

## 4. La vérification et l'indépendance

- **Celui qui implémente n'est pas celui qui vérifie.** Pour une implémentation ordinaire, la première revue
  indépendante est faite par `code-reviewer` (Sonnet), qui reçoit la spécification et le code, non le raisonnement de
  l'implémenteur.
- **Les tests d'une spécification** sont écrits par `test-engineer`, d'après la spécification. Il peut lire le code pour
  l'interface, non pour en tirer les valeurs attendues.
- **Pour une modification critique,** Opus (`semantic-auditor` ou l'orchestrateur) fait en plus une revue ciblée : les
  invariants, les contre-exemples et l'adéquation à la spécification. Sont critiques les modifications :
  - du noyau, du vérificateur et de l'oracle ;
  - de l'interpréteur de référence ;
  - des règles de certification ;
  - d'une référence de banc.

  Cette revue ne refait pas tout le travail : elle porte sur ce qui peut rompre la sûreté.
- **Les annotateurs et les rédacteurs de représentations formelles** ne voient ni le code du moteur, ni ses sorties, ni
  les statuts relatifs à K, ni la référence adjugée, ni le travail des autres annotateurs, ni `inventaire.json` ou
  `repartition.json`.

## 5. L'escalade

Un agent s'arrête et remonte, à l'orchestrateur ou au modèle supérieur, quand :
- la spécification est ambiguë ou contradictoire ;
- une décision conceptuelle est nécessaire ;
- un invariant paraît violé ;
- une preuve ou une réfutation est contestable ;
- l'oracle et le moteur divergent sans explication ;
- deux corrections successives n'ont pas résolu le problème ;
- la tâche dépasse manifestement ce qu'il peut garantir.

**L'escalade donne :**
- ce qui est fait ;
- les tentatives ;
- les contre-exemples, minimaux ;
- la difficulté exacte ;
- les fichiers.

L'agent supérieur reprend à partir de là, sans refaire l'exploration.

Les décisions de la propriétaire ne sont jamais prises par un agent. Elles sont formulées par l'orchestrateur, avec leurs
options, et soumises à la propriétaire.

## 6. La qualification de la délégation

**Une famille de tâches n'est déléguée à un modèle moins coûteux qu'après une comparaison ciblée,** quand l'équivalence
est incertaine. La comparaison se fait sur un petit échantillon représentatif, déjà traité par Opus, avec des critères
fixés d'avance et indépendants du modèle :
- l'accord avec la référence ou avec le résultat attendu ;
- les erreurs et les omissions ;
- les défauts de sûreté non détectés : un statut plus fort que la référence sur un axe, une certification indue ;
- le taux de reprise nécessaire ;
- les escalades ;
- la consommation, quand elle est accessible (le nombre de jetons du sous-agent).

On élargit la délégation par étapes, et on ne lance pas de grande campagne redondante pour comparer.

**La décision de la propriétaire (28/11).** L'organisation est validée, ainsi que la délégation de l'annotation et de la
représentation formelle à Sonnet, à deux conditions : les contrôles par échantillonnage et les arbitrages indépendants
continuent. Les pilotes ne démontrent pas une équivalence générale entre Sonnet et Opus. La consommation par cas du
pilote de représentation formelle est élevée. On regroupe donc les missions pour amortir l'apprentissage des
spécifications. On mesure, quand c'est possible, la consommation **totale** d'une tâche : reprises, arbitrages et
coordination compris.

| famille de tâches | état |
|---|---|
| implémentation, tests, revue de code, documentation technique, études | déléguée à Sonnet (capacité établie pour des contrats explicites ; l'implémentation reste revue) |
| inventaires, extractions, manifestes, CI | déléguée à Haiku, ou à un script ; le résultat se vérifie mécaniquement |
| annotation sémantique des bancs (niveau (a)) | **déléguée à Sonnet le 28/11** après le pilote (`docs/mesures/QUALIFICATION_DELEGATION.md`, § 1) ; désaccords arbitrés à l'aveugle par Opus |
| représentation formelle des cas (nr-1) | **déléguée à Sonnet le 28/11** après le pilote (même document, § 2), par lots ; écarts revus par Opus |
| adjudication des désaccords complexes, décisions formelles, sûreté | Opus |

**Un biais à garder en tête :** la référence adjugée vient d'annotations Opus. L'accord avec elle favorise Opus. La
comparaison regarde donc aussi les écarts de sûreté, sur chaque axe, et fait juger les désaccords par `semantic-auditor`
sur un échantillon, sans lui dire quel modèle a produit quoi.

## 7. Le journal des délégations

Chaque tâche importante y est inscrite, avec :
- l'agent et le modèle vérifié ;
- l'effort ;
- les escalades et leurs raisons ;
- le rapport.

| date | tâche | agent | modèle vérifié | effort | escalade | rapport |
|---|---|---|---|---|---|---|
| 28/11 | bancs v3 : annotations A et B, adjudications, représentations formelles des cas de base, langage de référence | agents généraux | Opus (hérité de la session, avant cette organisation) | — | — | `BANCS_PHASE1.md` § 9.5, `docs/mesures/FORMEL_BANCS.md` |
| 28/11 | vérification de la configuration (champs du frontmatter, ordre de priorité du modèle) | claude-code-guide | non vérifié (agent intégré) | — | — | § 1 |
| 28/11 | état de la CI de `claude/bancs-v3` | ci-investigator (agent général, modèle et effort passés à l'appel) | Haiku (transcription : 13 réponses) | low | — | brouillon `ci-investigator_bancs-v3/ci.md` ; un commit sans exécution, poussé avec le suivant |
| 28/11 | L22 : implémentation du statut local ER_H | python-engineer (idem) | Sonnet (65 réponses) | high | 2 doutes de spécification remontés, tranchés par l'orchestrateur ; la spécification a été corrigée deux fois | commit 5b37eb4 |
| 28/11 | L22 : tests d'après la spécification | test-engineer (idem) | Sonnet (68) | high | 4 doutes remontés et tranchés | 51 tests, 8 mutations tuées |
| 28/11 | L22 : première revue indépendante | code-reviewer | Sonnet (50) | high | — | 6 mutations vivantes, renvoyées aux tests ; 3 doutes tranchés |
| 28/11 | pilote : représentation formelle de 16 cas de base, déjà écrits par Opus | formal-representer (idem) | Sonnet (45) | high | — | `QUALIFICATION_DELEGATION.md`, § 2 |
| 28/11 | pilote : annotation de 9 cas et de leurs variantes (62 éléments) | semantic-annotator (idem) | Sonnet (13) | high | — | même document, § 1 |
| 28/11 | arbitrage à l'aveugle des 16 désaccords du pilote d'annotation | semantic-auditor | Opus (27) | high | 2 contradictions de spécification remontées | même document, § 1 |
| 28/11 | audit des langages : inventaire mécanique | data-operator | Haiku (26) | low | — | `/home/user/donnees/audit_langages/` |
| 28/11 | audit des langages : étude comparative et expérimentation Python / Prolog | researcher | Sonnet (92) | high | 5 points remontés (`AUDIT_LANGAGES.md` § 7.3) | `docs/AUDIT_LANGAGES.md` |
| 28/11 | archivage des pilotes et de l'audit sur `donnees/banc-graphes` | data-operator | Haiku | low | — | commit 5279353 ; un fichier de 22 Mo exclu, régénérable |
| 28/11 | audit des langages : arbitrage | orchestrateur | Opus | — | — | `docs/ARCHITECTURE_LANGAGES.md` |
| 29/11 | état de la CI des PR 21 à 26 | ci-investigator | Haiku (38) | low | — | — |
| 29/11 | implémentation des décisions du 29/11 | python-engineer | Sonnet (178) | high | — | — |
| 29/11 | tests d'après les décisions du 29/11 | test-engineer | Sonnet (167) | high | — | — |
| 29/11 | annotation isolée B2 (rq) | semantic-annotator | Sonnet (21) | high | — | — |
| 29/11 | annotation isolée B2 (ep) | semantic-annotator | Sonnet (11) | high | — | — |
| 29/11 | annotation isolée B2 (mn) | semantic-annotator | Sonnet (17) | high | — | — |
| 29/11 | inventaire des licences et lettres | researcher | Sonnet (261) | high | — | — |
| 29/11 | intégration, étape 2 | prolog-engineer | Sonnet (419) | high | reprise après limite d'usage | — |
| 29/11 | tests de protocole et de bout en bout | test-engineer | Sonnet (248) | high | reprise après limite d'usage | — |
| 29/11 | tranche verticale K | prolog-engineer | Sonnet (934) | high | reprise après limite d'usage | — |
| 29/11 | tests d'invariants de K | test-engineer | Sonnet (521) | high | reprise après limite d'usage | — |
| 29/11 | révision de 38 tests contredits | test-engineer | Sonnet (167) | high | — | — |
| 29/11 | remplacement de la licence du #22 | python-engineer | Sonnet (96) | high | — | — |
| 29/11 | corrections de licence sur la branche de données | data-operator | Haiku (21) | low | — | — |
| 29/11 | revue des changements d'interpréteur du 29/11 | code-reviewer | Sonnet (105) | high | — | — |
| 29/11 | audit de sûreté du 29/11 | semantic-auditor | Opus (106) | high | reprise après limite d'usage | — |
| 29/11 | revue, intégration étape 2 | code-reviewer | Sonnet (140) | high | reprise après limite d'usage | — |
| 29/11 | exposition à la certification, étape 2 | semantic-auditor | Opus (214) | high | reprise après limite d'usage | — |
| 29/11 | sûreté de la tranche K | semantic-auditor | Opus (234) | high | reprise après limite d'usage | — |
| 29/11 | revue de la tranche verticale K | code-reviewer | Sonnet (110) | high | reprise après limite d'usage | — |
| 29/11 | arbitrage à l'aveugle des désaccords A/B2 | semantic-auditor | Opus (79) | high | — | — |
| 06/12 | profil instrumenté des performances | prolog-engineer | Sonnet (37) | high | — | — |
| 06/12 | extraction des lignes manquantes du journal des délégations | data-operator (déduit) | Haiku (23) | low | — | — |
| 06/12 | réadjudication à l'aveugle de 27 désaccords d'annotation | semantic-auditor (déduit) | Opus (39) | high | — | — |
| 06/12 | contrat NOYAU 0.4 : architecture formelle | formal-architect (déduit) | Opus (88) | high | — | — |
| 06/12 | adjudication de référence des bancs v3 | semantic-auditor (déduit) | Opus (104) | high | — | — |
| 06/12 | second adjudicateur de référence des bancs v3 | semantic-auditor (déduit) | Opus (101) | high | — | — |
| 06/12 | tests de NOYAU 0.4 (rôle test-engineer) | test-engineer | Sonnet (102) | high | — | — |
| 06/12 | application de décisions d'adjudication à une référence de banc | data-operator (déduit) | Haiku (22) | low | — | — |
| 06/12 | tâche Prolog NOYAU 0.4 (rôle lu dans le fichier d'agent) | prolog-engineer | Sonnet (78) | high | — | — |
| 06/12 | tâche Python NOYAU 0.4 (rôle lu dans le fichier d'agent) | python-engineer | Sonnet (85) | high | — | — |
| 06/12 | tâche Python sur le moteur hors ligne (lecteur, K) | python-engineer (déduit) | Sonnet (283) | high | — | — |
| 06/12 | tâche Prolog : commande publique et interface du moteur | prolog-engineer (déduit) | Sonnet (495) | high | — | — |
| 06/12 | tâche Prolog NOYAU 0.4 (rôle lu dans le fichier d'agent) | prolog-engineer | Sonnet (252) | high | — | — |
| 06/12 | remplacement de l'enveloppe du délai doux par un délai explicite | prolog-engineer (déduit) | Sonnet (263) | high | — | — |
| 06/12 | vérification des justifications des 11 mutants survivants de K | test-engineer (déduit) | Sonnet (208) | high | — | — |
| 06/12 | petite tâche ciblée sur K (worktree k-mutants) | prolog-engineer (déduit) | Sonnet (21) | high | — | — |
| 06/12 | revue de sûreté de NOYAU 0.4, tranche 1 | semantic-auditor (déduit) | Opus (119) | high | — | — |
| 06/12 | oracle indépendant de NOYAU 0.4, corrections 7 à 9 | python-engineer (déduit) | Sonnet (49) | high | — | — |
| 06/12 | tests de NOYAU 0.4 issus de l'audit de sûreté | test-engineer (déduit) | Sonnet (94) | high | — | — |
| 06/12 | commande publique et protocole JSON de NOYAU 0.4, tranche 1 | prolog-engineer (déduit) | Sonnet (337) | high | reprise après limite d'usage | — |
| 23/12 | revue ciblée de la PR #94 (lecture du début d'un texte, mémoire de la commande, références du flux) | semantic-auditor | Opus (frontmatter ; 68 appels) | high | — | /mnt/project-files/revues_2312/pr94/REVUE_PR94.md : non bloquant |
| 06/12 | corrections 7 à 9 de NOYAU 0.4 et défaut du vérificateur | prolog-engineer (déduit) | Sonnet (145) | high | — | — |
| 06/12 | oracle indépendant de NOYAU 0.4, point 10 | python-engineer (déduit) | Sonnet (39) | high | — | — |
| 06/12 | tests de NOYAU 0.4, point 10, et isolement de test_k_verticale | test-engineer (déduit) | Sonnet (121) | high | — | — |
| 06/12 | point 10 de NOYAU 0.4 côté K, référence et vérificateur | prolog-engineer (déduit) | Sonnet (76) | high | — | — |
| 06/12 | alignement de neuf tests d'invariants de K sur le point 10 | test-engineer (déduit) | Sonnet (44) | high | — | — |
| 06/12 | tranche 1 de NOYAU 0.4 dans le moteur optimisé | prolog-engineer (déduit) | Sonnet (622) | high | reprise après limite d'usage | — |
| 06/12 | adjudication de 27 désaccords référence, oracle, moteur optimisé | semantic-auditor (déduit) | Opus (86) | high | — | — |
| 06/12 | différentiel de régression 0.3 contre les moteurs 0.4 | python-engineer (déduit) | Sonnet (103) | high | — | — |
| 06/12 | outils de mesure passés à l'interface du noyau 0.4 | python-engineer (déduit) | Sonnet (100) | high | — | — |
| 06/12 | chemin canonique du moteur optimisé, point 12 de NOYAU 0.4 | prolog-engineer (déduit) | Sonnet (54) | high | — | — |
| 06/12 | moteur de référence de NOYAU 0.4 rendu polynomial | prolog-engineer (déduit) | Sonnet (90) | high | — | — |
| 06/12 | revue de code de l'intégration NOYAU 0.4 avant PR | code-reviewer (déduit) | Sonnet (162) | high | — | — |
| 06/12 | oracle indépendant et différentiel, points 11 et 12 | python-engineer (déduit) | Sonnet (123) | high | — | — |
| 06/12 | qualification empirique de NOYAU 0.4 sur les bancs de développement | python-engineer (déduit) | Sonnet (153) | high | — | — |
| 06/12 | point 13 de NOYAU 0.4 dans le moteur optimisé | prolog-engineer (déduit) | Sonnet (32) | high | — | — |
| 06/12 | oracle indépendant de NOYAU 0.4, point 13 | python-engineer (déduit) | Sonnet (52) | high | — | — |
| 06/12 | revue de sûreté du moteur optimisé de NOYAU 0.4 | semantic-auditor (déduit) | Opus (175) | high | — | — |
| 06/12 | cas d'acceptation du point 13 de NOYAU 0.4 | test-engineer (déduit) | Sonnet (78) | high | — | — |
| 06/12 | deux fragilités de la mise en commun du moteur optimisé | prolog-engineer | Sonnet (90) | high | — | — |
| 06/12 | décision Q3 de NOYAU 0.4 et deux constats de revue | prolog-engineer (déduit) | Sonnet (120) | high | — | — |
| 06/12 | outils périmés passés à l'interface 0.4, constats I3 et I4 | python-engineer (déduit) | Sonnet (202) | high | — | — |
| 06/12 | point 13 de NOYAU 0.4 dans K, référence et vérificateur | prolog-engineer (déduit) | Sonnet (214) | high | — | — |
| 06/12 | tests d'après la spécification, sans modifier le code (rôle test-engineer) | test-engineer | Sonnet (107) | high | — | — |
| 06/12 | requalification NOYAU 0.4 sur le banc v3, correction d'un outil | python-engineer | Sonnet (75) | high | — | — |
| 06/12 | étude en lecture seule de la première cause d'omission du moteur | prolog-engineer | Sonnet (160) | high | — | — |
| 07/12 | construction de K sur les ressources intégrales, mesures | prolog-engineer (déduit) | Sonnet (892) | high | reprise après limite d'usage | — |
| 07/12 | tâche Prolog sans commit (rôle lu dans le fichier d'agent) | prolog-engineer | Sonnet (37) | high | — | en cours |
| 07/12 | tâche Prolog sans commit, raisonnement gelé (rôle lu dans le fichier) | prolog-engineer | Sonnet (42) | high | — | — |
| 07/12 | expérimentation Python de mesure, sans code de production | python-engineer | Sonnet (19) | high | — | en cours |
| 07/12 | journal des délégations du 06/12 au 07/12 | data-operator | Haiku | low | — | — |
| 07/12 | tests de négation nue (cas Q1) d'après la spécification | test-engineer | Sonnet (92) | high | — | worktree `/home/user/oedipamaas-neg-wt` (`tests/plunit/donnees_noyau04/cas_negation_nue_04.pl`) |
| 07/12 | revue de la correction F1/S2, lecture seule | code-reviewer | Sonnet (132) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/code-reviewer_f1/REVUE.md |
| 07/12 | étude en lecture seule : index des requêtes périmé | prolog-engineer | Sonnet (139) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_index_requetes/ETUDE.md |
| 07/12 | construction du K Iconclass (P1), corrections C1, D1, C2 | prolog-engineer | Sonnet (542) | high | — | réponse seule, aucun fichier cité |
| 07/12 | contrôle de fraîcheur de l'index, sans modifier la base | prolog-engineer | Sonnet (303) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_index_fraicheur/RAPPORT.md |
| 07/12 | tests de spécification F1/S2 d'après la spécification | test-engineer | Sonnet (138) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/test-engineer_f1/RAPPORT.md |
| 07/12 | revue de sûreté ciblée du K Iconclass | semantic-auditor | Opus (132) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/semantic-auditor_k_iconclass/REVUE.md |
| 07/12 | qualification empirique avec le K Iconclass, mesure | python-engineer | Sonnet (275) | high | oui : trois points remontés (dont la conditionnelle co-022#0, à examiner) | `/home/user/donnees/bancs_phase1/v3/mesure_noyau04_3eccd53/` |
| 07/12 | étude de la qualité des hypothèses du K Iconclass, mesure | python-engineer | Sonnet (319) | high | — | `/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/LISEZMOI.md` |
| 07/12 | diagnostic de co-022#0 (participe composé), proposition | prolog-engineer | Sonnet (169) | high | — | `/home/user/donnees/bancs_phase1/v3/diagnostic_co022/LISEZMOI.md` |
| 07/12 | inventaire mécanique des fichiers de base non contrôlés | data-operator | Haiku (42) | low | — | `/home/user/donnees/integration_noyau04/inventaire_base_fraicheur.md` |
| 07/12 | implémentation de R-ANT dans le lecteur | prolog-engineer | Sonnet (129) | high | oui : prémisse E7 fausse, à trancher | worktree `/home/user/oedipamaas-ant-wt` ; mesures `/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_r_ant/mesure/` |
| 07/12 | tests de spécification R-ANT, indépendants de l'implémentation | test-engineer | Sonnet (96) | high | — | `/home/user/oedipamaas-ant-wt/tests/plunit/test_anteriorite_spec.pl` |
| 07/12 | revue ciblée de R-ANT (vocabulaire fermé des assertions) | semantic-auditor | Opus (110) | high | oui : décision sur le point 1 (invariant), à trancher | `/home/user/donnees/bancs_phase1/v3/diagnostic_co022/REVUE_R_ANT.md` |
| 07/12 | corrections de R-ANT après revue | prolog-engineer | Sonnet (59) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_r_ant2/mesure/resultats_c4_ant2.json |
| 07/12 | compléments de tests de spécification R-ANT après revue | test-engineer | Sonnet (89) | high | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/test-engineer_r_ant2/ |
| 07/12 | causes de l'explosion de sélectivité c5, mesure | python-engineer | Sonnet (137) | high | — | `/home/user/donnees/bancs_phase1/v3/etude_selectivite_c5/` |
| 07/12 | étude instrumentée du chargeur du K Iconclass | prolog-engineer | Sonnet (224) | high | — | `/home/user/donnees/k/etude_chargeur_iconclass/LISEZMOI.md` |
| 07/12 | adaptation de la CI « chaîne complète » à 0.4 | prolog-engineer | Sonnet (88) | high | — | réponse seule ; `tests/plunit/test_k_ci.pl` modifié, aucun fichier de rapport cité |
| 07/12 | correctifs de performance (A) du chargeur de K | prolog-engineer | Sonnet (187) | high | — | worktree `/home/user/oedipamaas-perfk-wt` ; mesures `/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_perf_k/` |
| 07/12 | échec du job tests de la PR 31, lecture seule | ci-investigator | Haiku (11) | low | — | /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/ci-investigator_pr31/ci.md |
| 07/12 | revue ciblée des correctifs de performance de K | semantic-auditor | Opus (56) | high | oui : E1, défaut préexistant du lecteur (termes non clos), à décider | `/home/user/donnees/k/etude_chargeur_iconclass/REVUE_PERF_K.md` |
| 07/12 | suites de la revue de performance de K et termes non clos | prolog-engineer | Sonnet (91) | high | — | worktree `/home/user/oedipamaas-perfk-wt` ; mesures `/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_perf_k2/` |
| 07/12 | journal des délégations du 07/12 | data-operator | Haiku (non compté : session en cours) | low | — | `docs/ORGANISATION_AGENTS.md` § 7 (worktree `/home/user/oedipamaas-n04-wt`) |
| 07/12 | Requalification c1–c5 avec le code final | python-engineer | Sonnet (119) | high | — | — |
| 14/12 | Tirage de l'échantillon de précision c5 | python-engineer | Sonnet (110) | high | — | — |
| 14/12 | Corriger coupure tabulée SWI 11.0.3 | prolog-engineer | Sonnet (113) | high | — | — |
| 14/12 | Implémenter les usages (protocole 1.2) | prolog-engineer | Sonnet (309) | high | — | — |
| 14/12 | Tests des usages d'après la spécification | test-engineer | Sonnet (68) | high | — | — |
| 14/12 | Concevoir la politique de préférence | formal-architect | Opus (118) | high | — | — |
| 14/12 | CI à versions maîtrisées | researcher | Sonnet (224) | high | — | — |
| 14/12 | Étude sélection contextuelle des sens | researcher | Sonnet (226) | high | — | — |
| 14/12 | Tranche 2 : moteur et K | prolog-engineer | Sonnet (577) | high | — | — |
| 14/12 | Tranche 2 : vérificateur et référence | prolog-engineer | Sonnet (93) | high | — | — |
| 14/12 | Tranche 2 : oracle Python indépendant | python-engineer | Sonnet (217) | high | — | — |
| 14/12 | Tranche 2 : tests tirés du contrat | test-engineer | Sonnet (160) | high | — | — |
| 14/12 | Implémenter la politique de préférence | prolog-engineer | Sonnet (416) | high | — | — |
| 14/12 | Tests T1-T11 de la politique | test-engineer | Sonnet (110) | high | — | — |
| 14/12 | Annotation précision fr, annotateur A | semantic-annotator | Sonnet (5) | high | — | — |
| 14/12 | Annotation précision fr, annotateur B | semantic-annotator | Sonnet (5) | high | — | — |
| 14/12 | Annotation précision en, annotateur A | semantic-annotator | Sonnet (4) | high | — | — |
| 14/12 | Annotation précision en, annotateur B | semantic-annotator | Sonnet (4) | high | — | — |
| 14/12 | Adjudication à l'aveugle (précision c5) | semantic-auditor | Opus (5) | high | — | — |
| 14/12 | Feuilles X7.1 : sens témoins des 200 codes | python-engineer | Sonnet (113) | high | — | — |
| 14/12 | Annotation X7.1 fr, annotateur A | semantic-annotator | Sonnet (15) | high | — | — |
| 14/12 | Annotation X7.1 fr, annotateur B | semantic-annotator | Sonnet (27) | high | — | — |
| 14/12 | Annotation X7.1 en, annotateur A | semantic-annotator | Sonnet (17) | high | — | — |
| 14/12 | Annotation X7.1 en, annotateur B | semantic-annotator | Sonnet (26) | high | — | — |
| 14/12 | Adjudication à l'aveugle X7.1 | semantic-auditor | Opus (24) | high | — | — |
| 14/12 | Étude : lexicalisation française de K (E1) | researcher | Sonnet (92) | high | — | — |
| 14/12 | Revue Opus ciblée : préférence dans le noyau | semantic-auditor | Opus (124) | high | — | — |
| 14/12 | Étude factuelle de beads et alternatives | researcher | Sonnet (48) | high | — | — |
| 14/12 | Compléter le journal des délégations | data-operator | Haiku (17) | low | — | — |
| 15/12 | Étude O3 : alignement au niveau du sens (F-16) | researcher | Sonnet (93) | high | — | `/home/user/donnees/etudes/o3_alignement_sens/ETUDE_O3.md` |
| 15/12 | Étude des licences O5, O6, D7 (F-16, F-18) | researcher | Sonnet (80) | high | — | `/home/user/donnees/etudes/licences_o5_o6_d7/ETUDE_LICENCES.md` |
| 15/12 | G1 (F-26 b) : implémentation | prolog-engineer | Sonnet (32) | high | 4 tests de l'ancien contrat en échec, non modifiés | branche `claude/project-thread-fg1g4c` |
| 15/12 | G1 : tests tirés de la spécification | test-engineer | Sonnet (34) | high | — | `tests/plunit/test_preference_g1_spec.pl` |
| 15/12 | G1 : 4 tests de l'ancien contrat, contre un noyau sans G1 reconstitué, et jumeaux | test-engineer | Sonnet (16) | high | — | `tests/plunit/test_preference_classe.pl` |
| 15/12 | Revue Opus ciblée : G1 | semantic-auditor | Opus (43) | high | — | accepter avec corrections ; archive `etudes_1512/revue_g1/` |
| 15/12 | G1 : corrections documentaires C1 à C5 | prolog-engineer | Sonnet (10) | high | — | `docs/POLITIQUE_PREFERENCE.md` |
| 15/12 | F-12 et F-19 : révisions de FONDEMENTS § 3.2 et de la minimisation locale | formal-architect | Opus (50) | high | lecture de F-12 à confirmer (A3 distincte de l'union) | `docs/FONDEMENTS.md`, `docs/POLITIQUE_PREFERENCE.md` § 6.1 ter |
| 15/12 | F-21 : protocole de contre-annotation humaine | researcher | Sonnet (28) | high | — | `docs/CONTRE_ANNOTATION_HUMAINE.md` |
| 15/12 | Revue Opus ciblée : PR 46 (F-12, F-19, F-21) | semantic-auditor | Opus (56) | high | lecture de F-12 à confirmer | accepter avec corrections ; archive `etudes_1512/revue_pr46/` |
| 15/12 | PR 46 : corrections de revue | researcher | Sonnet (27) | high | — | `docs/` (6 fichiers) |
| 15/12 | Reconstruction de la base locale (trois passages) | data-operator | Haiku (24, 20, 21) | low | WOLF, AAT, Stanza | `/home/user/donnees/base/RECONSTRUCTION_1512.md` |
| 15/12 | F-27 : implémentation du découplage Q_n / complétude décisionnelle, protocole 1.3 | prolog-engineer | Sonnet 5.5 (rapport de l'agent) | défaut de l'agent | — | `/home/user/scratch/prolog-engineer_f27/RAPPORT.md` (hors dépôt) |
| 15/12 | F-27 : tests d'après la spécification, sans lire l'implémentation | test-engineer | Sonnet 5.5 (idem) | défaut de l'agent | 8 ambiguïtés remontées (A1–A8), tranchées par l'orchestrateur | `/home/user/scratch/test-engineer_f27/RAPPORT.md` |
| 15/12 | F-27 : revue ciblée de la modification critique | semantic-auditor | Opus 5.5 (idem) | défaut de l'agent | 3 bloquants (B1–B3), corrigés ; B3 tranché par l'orchestrateur (avenant A-1) | `/home/user/scratch/semantic-auditor_f27/REVUE.md` |
| 15/12 | F-27 : corrections de la revue | prolog-engineer | Sonnet 5.5 (idem) | défaut de l'agent | — | même rapport, « Corrections de revue » |
| 15/12 | F-27 : régénération des références du flux | data-operator | Haiku 5.5 (idem) | défaut de l'agent | oui : conflit avec la règle « jamais d'après le code testé » ; tâche annulée, références gardées | — |
| 15/12 | F-27 : projection 1.3 → 1.2 dans les tests du flux | test-engineer | Sonnet 5.5 (idem) | défaut de l'agent | — | `/home/user/scratch/test-engineer_flux/RAPPORT.md` |
| 16/12 | F-27 : fusion de main (F-28 Q1), alignement de deux tests F-28 sur la 1.3 | session principale | Opus 5.5 | — | — | conflits `codage.pl`, `sortie_noyau.pl` ; projection vérifiée des champs 1.3 dans `test_renforcement_limites_*` (modification mécanique, faite sans délégation) |

Les délégations du 15/12 antérieures aux deux lignes du 15/12 « Étude O3 » et « Étude des licences O5, O6, D7 » (revue de F-5 (a), adjudications aveugles, second arbitre, M1 (c)) ne sont
pas reportées : leurs transcriptions ne sont pas disponibles dans l'environnement actuel. Elles sont citées au bilan, § D-9.
| 15/12 | F-28 Q1 : implémentation (note, registre, plafond, validateur, comptes) | prolog-engineer | Sonnet 5.5 (rapport) | frontmatter | — | `docs/RENFORCEMENT_SUFFISANTE.md` ; un défaut de comptage R7 trouvé par les tests, corrigé par l'orchestrateur |
| 15/12 | F-28 Q1 : tests d'après la spécification | test-engineer | Sonnet 5.5 (rapport) | frontmatter | — | `tests/plunit/test_renforcement.pl`, `test_renforcement_base.pl` (84 tests) |
| 15/12 | F-28 Q1 : revue ciblée (codage, validateur, compilateur) | semantic-auditor | Opus 5.5 (rapport) | frontmatter | — | accepter avec corrections : plafond contourné dans deux outils de mesure (latent), 5 mutations vivantes |
| 15/12 | F-28 Q1 : corrections de la revue (R3 bis, R4 bis) | prolog-engineer | Sonnet 5.5 (rapport) | frontmatter | — | `codage:statut_plafonne/11`, preuves sous la racine, arrêt du lot |
| 15/12 | F-28 Q1 : tests de branchement et mutations | test-engineer | Sonnet 5.5 (rapport) | frontmatter | — | `tests/plunit/test_renforcement_branchements.pl` (80 tests) ; 30 mutations sur 30 tuées |
| 17/12 | Campagne A : spécification (K synthétique, oracles, mutations) | formal-architect | Opus 5.5 (frontmatter) | frontmatter | — | `SPEC_CAMPAGNE_A.md` (hors dépôt) ; (b2) réfutée, G-1, G-5, G-6 |
| 17/12 | Campagne B : dossier de clés prioritaires et procédure de relecture | researcher | Sonnet 5.5 (frontmatter) | frontmatter | — | 48 clés, 174 individus candidats (hors dépôt) |
| 17/12 | Campagne A, lot A1 : 76 cas ciblés et attendus | test-engineer | Sonnet 5.5 (rapport) | frontmatter | — | `tests/plunit/donnees_campagne_a/ksa_cas.pl` |
| 17/12 | Campagne A, lot A3 : oracle O1 étendu | python-engineer | Sonnet 5.5 (rapport) | frontmatter | — | MO1 à MO5 tués |
| 17/12 | Campagne A, lot A4 : oracle sémantique O2 | python-engineer | Sonnet 5.5 (rapport) | frontmatter | — | `tests/oracle/oracle_monde_t2.py`, sans lecture du noyau ni de O1 |
| 17/12 | Campagne A, lot A2 : module de K, générateurs, export, harnais | prolog-engineer | Sonnet 5.5 (frontmatter) | frontmatter | — | `tests/plunit/campagne_a/` |
| 17/12 | Campagne A, lot A5 : mutations | test-engineer | Sonnet 5.5 (frontmatter) | frontmatter | — | MN12 survivant, cas séparateur proposé |
| 17/12 | Campagne A, lot A6 : couche compilée | prolog-engineer | Sonnet 5.5 (frontmatter) | frontmatter | — | défaut G-8 trouvé (escalade) |
| 17/12 | G-8 : correctif du qualifier et test | prolog-engineer | Sonnet 5.5 (rapport) | frontmatter | — | PR #60 ; revue ciblée de l'orchestrateur sur le diff |
| 17/12 | Campagne A : adjudication INV-X2 appliquée, KSA-2 | test-engineer | Sonnet 5.5 (rapport) | frontmatter | — | couche C scindée ; cas `f4_09` |
| 17/12 | Campagne A, lot A7 : mesures | test-engineer | Sonnet 5.5 (frontmatter) | frontmatter | — | `docs/mesures/CAMPAGNE_A_1712.md` |
| 19/12 | Chantier R, D0-b et D-r : implémentation, puis amendements 1 à 3 (4 délégations) | prolog-engineer | Sonnet (frontmatter) | frontmatter | A3 non tenu par l'ancrage v2, puis écarts tests/spécification : tranchés par l'orchestrateur (amendements de `docs/CHANTIER_R.md`) | commits 0fb526d à 876a19a ; brouillons `r-impl/` |
| 19/12 | Chantier R, D0-b et D-r : tests d'acceptation d'après la spécification, jeu X-desc figé | test-engineer | Sonnet (frontmatter) | frontmatter | A3 incompatible avec l'ancrage v2 ; 9 ambiguïtés de spécification | commit 7d70da0 |
| 19/12 | Chantier R, D0-b et D-r : revues de sûreté ciblées (2) | semantic-auditor | Opus (frontmatter) | frontmatter | revue 1 : 3 fuites graves ; revue 2 : N1 à N7 | brouillons `r-revue/`, `r-revue2/` |
| 19/12 | Chantier R, D0-b et D-r : mesures sur le banc R de développement (2) | python-engineer | Sonnet (frontmatter) | frontmatter | A6 non atteint (99 puis 9 codes en C4) | `/home/user/donnees/etudes/chantier_r_1912/` |
| 20/12 | Chantier R, amendement 4 (noms de pont) puis 4 bis (strictement soustractif) | prolog-engineer | Sonnet (frontmatter) | frontmatter | revue de l'amendement 4 (fil d'intégration) : 3 bloquants, tranchés par l'amendement 4 bis | commits 2dfa896a, 7fda6780, 0d11923d |
| 20/12 | Chantier R, test de monotonie de l'amendement 4 | test-engineer | Sonnet (frontmatter) | frontmatter | — | commit a829d558 |
| 20/12 | Chantier R, mesure sur 240 notices : corpus, tirage, jugement à l'aveugle (2 annotateurs) | python-engineer, semantic-annotator | Sonnet (frontmatter) | frontmatter | — | `/home/user/donnees/etudes/chantier_r_2012/` |
| 20/12 | Canal A⁻ : implémentation, réconciliation, D1 à D16, tables v1 à v4 (5 délégations) | prolog-engineer | Sonnet (frontmatter) | frontmatter | lectures imposées par les tests ; ambiguïtés tranchées (§ 7 bis, § 7 ter) | branche a-moins-impl |
| 20/12 | Canal A⁻ : tests d'acceptation d'après la spécification (3 délégations) | test-engineer | Sonnet (frontmatter) | frontmatter | tests de nom_seul qui passaient à vide, corrigés | commits df61ddda, 24619752, 2e73640e |
| 20/12 | Canal A⁻ : extraits Wikidata, classes d'œuvre et de sujet, corpus X-norm, mesures X-norm (6 délégations) | python-engineer | Sonnet (frontmatter) | frontmatter | cible X-norm 200 non atteinte (180) | `outils/sujets/acquisition_wikidata.py` ; `/home/user/donnees/etudes/chantier_r_2012/` |
| 20/12 | Canal A⁻ : revues ciblées (3) | semantic-auditor | Opus (frontmatter) | frontmatter | revue 1 : B1 à B3 ; revue 2 : N1, N2 ; revue 3 : intégrable | brouillons `audit-a/`, `audit-a2/`, `audit-a3/` |
| 20/12 | Archivage des mesures du 20/12 | data-operator | Haiku (frontmatter) | frontmatter | RESULTATS.md des notices exclu (cite des textes) | `donnees/banc-graphes`, `etudes_2012/chantier_r/` |
| 19/12 | campagne B : échantillon de descriptions réelles (Joconde, Cleveland, AIC), licences vérifiées | researcher | Sonnet 5.5 (rapport) | frontmatter | — | `CAMPAGNE_B_PILOTE.md` § 2 ; `campagne_b_1912/corpus/RAPPORT_CORPUS.md` |
| 19/12 | campagne B : diagnostic des défauts de noms D1 à D4, base compilée depuis `main` | prolog-engineer | Sonnet 5.5 (rapport) | frontmatter | 4 décisions remontées (lettres doublées, clé v2, épithètes, « le Baptiste ») | `CAMPAGNE_B_PILOTE.md` § 4 ; `campagne_b_1912/diagnostic_noms/DIAGNOSTIC.md` |
| 19/12 | campagne B : priorités recalculées sur 4 000 descriptions réelles | python-engineer | Sonnet 5.5 (rapport) | frontmatter | 5 points remontés (homonymes, unité de relecture, rôle, typologie, familles) | `CAMPAGNE_B_PILOTE.md` § 3 ; `campagne_b_1912/priorites_reelles/RESULTATS.md` |
| 19/12 | campagne B : fiches pré-remplies et kit du pilote | python-engineer | Sonnet 5.5 (rapport) | frontmatter | P-2 (Mages) jugée faible : remplacée par l'orchestrateur | `CAMPAGNE_B_PILOTE.md` § 6 ; `campagne_b_1912/pilote/RAPPORT.md` |
| 19/12 | campagne B : archivage sur `donnees/banc-graphes` sans texte de notice | data-operator | Haiku 5.5 (rapport) | frontmatter | textes CC0 et CC BY non archivés (`NOTICES.md`) : Q-B4 | commit `1d7f96c2` |
| 19/12 | campagne B : portée explicite des clôtures, choix des familles, plan de résolution | orchestrateur | Opus 5.5 | — | — | `CAMPAGNE_B_PILOTE.md` § 4 à § 7 |
| 20/12 | Banc comparatif du codage libre : profil des familles de c5 (E7) | data-operator | Haiku (rapport ; transcription non consultable) | frontmatter | — | `BANC_COMPARATIF_CODAGE_LIBRE.md` § 6.2 ; `etudes_2012/banc_comparatif/` |
| 20/12 | Banc comparatif du codage libre : licences des lignes de base et travaux antérieurs | researcher | Sonnet (frontmatter ; transcription non consultable) | frontmatter | — | `docs/mesures/ETUDE_LIGNES_DE_BASE_2012.md` |
| 20/12 | Chantier R, terminaison du lecteur sur analyse cyclique : diagnostic, correction, contrôle à l'entrée | prolog-engineer | Sonnet (frontmatter) | frontmatter | tête absente tolérée (écart à la consigne, retenu) | commits b22ff605, d47b3a51 |
| 20/12 | Chantier R, études du § 9 : E1 relevé, E2 mesure | python-engineer | Sonnet (frontmatter) | frontmatter | — | `/home/user/donnees/etudes/chantier_r_2012/etudes_s9/` |
| 20/12 | Chantier R, E2 : option expérimentale passé narratif et suites de revue | prolog-engineer | Sonnet (frontmatter) | frontmatter | — | commits 9c36ed73, a9557b80 |
| 20/12 | Chantier R, E3 : épisodes, sources, faits Iconclass | researcher | Sonnet (frontmatter) | frontmatter | critère d'épisode absent du protocole ; licence Perseus ambiguë | `etudes_s9/E3/` |
| 20/12 | Chantier R, jugements E1 et X-ic (2), faits N, contrôle de N | semantic-annotator | Sonnet (frontmatter) | frontmatter | volume de N au-delà de la consigne | `etudes_s9/`, `n_prototype/` |
| 20/12 | Chantier R, relectures (terminaison ; option E2) | code-reviewer | Sonnet (frontmatter) | frontmatter | aucun bloquant | brouillons `revue-bug/`, `revue-e2/` |

| 20/12 | Banc comparatif, lot 1 : L0, L1a, L1b, univers U-tout | python-engineer | Sonnet (frontmatter ; transcription non consultable) | frontmatter | — | `BANC_COMPARATIF_OUTILS_2112.md` § 1 |
| 20/12 | Banc comparatif, lot 1 : tests de conformité d'après la spécification | test-engineer | Sonnet (frontmatter) | frontmatter | — | 237 tests, aucun écart |
| 20/12 | Banc comparatif, lot 3 : moteur sur T-c5, score ordinal, U-K | prolog-engineer | Sonnet (frontmatter) | frontmatter | — | identique à E7 de c5 ; écarts au § 4 |
| 20/12 | Banc comparatif, lot 3b : instrumentation par étape, script de mesure | prolog-engineer | Sonnet (frontmatter) | frontmatter | — | `docs/MESURE_ETAPES.md` |
| 20/12 | Banc comparatif, lot 4 : attribution des omissions | prolog-engineer | Sonnet (frontmatter) | frontmatter | — | essai sur 88 omissions de visée |
| 20/12 | Banc comparatif : revue ciblée de l'instrumentation (moteur) | semantic-auditor | Opus (frontmatter) | frontmatter | — | accepté avec réserves, aucune bloquante |
| 20/12 | Banc comparatif : revue des outils des lots 3 et 4 | code-reviewer | Sonnet (frontmatter) | frontmatter | — | acceptés avec réserves |
| 20/12 | Banc comparatif : corrections des réserves ; agrégateur en flux | prolog-engineer (2) | Sonnet (frontmatter) | frontmatter | — | sorties inchangées octet pour octet |
| 20-21/12 | Banc comparatif, lot 3b : exécution des mesures (2) ; archivage privé et public | data-operator (3) | Haiku (rapports) | frontmatter | arrêt sur dépassement de pile de l'agrégateur, corrigé puis relancé | `BANC_COMPARATIF_OUTILS_2112.md` § 3 |
| 20/12 | campagne B : archives privée et publique (Q-B4), restauration vérifiée | data-operator | Haiku 5.5 (rapport) | frontmatter | — | commit `417cd073` (donnees/banc-graphes) |
| 20/12 | campagne B, lot 1 (D2, D1b) : implémentation, v1 à v4, intégration de D2 sur main | prolog-engineer | Sonnet 5.5 (rapport) | frontmatter | 6 points (particules, tests figés, formes du nom, R-K par langue) tranchés par l'orchestrateur | `CAMPAGNE_B_LOT1.md` |
| 20/12 | campagne B, lot 1 : tests d'après la spécification (v1 à v4), mutations | test-engineer | Sonnet 5.5 (rapport) | frontmatter | 5 ambiguïtés de spécification remontées puis tranchées | 192 tests D2 ; 115 mutations sur 117 tuées (v4) |
| 20/12 | campagne B, lot 1 : première revue de code | code-reviewer | Sonnet 5.5 (rapport) | frontmatter | perte de rappel (formes du nom dans l'autre langue) : amendement v3 | aucun point bloquant |
| 20/12 | campagne B, lot 1 : revue ciblée | semantic-auditor | Opus 5.5 (rapport) | frontmatter | D1b : affaiblissement de requêtes et performance : D1b différé | D2 accepté avec corrections |
| 20/12 | campagne B, lot 1 : mesure avant/après sur descriptions réelles | python-engineer | Sonnet 5.5 (rapport) | frontmatter | banc v3 introuvable ; bruit d'exécution de 2 % constaté | `CAMPAGNE_B_LOT1.md` § 8 |
| 21/12 | campagne B, lot 1 : spécification v1 à v4, arbitrages, découpage D2 / D1b | orchestrateur | Opus 5.5 | — | — | `CAMPAGNE_B_LOT1.md` |
| 22/12 | point 4 : gardes de séparation figure / canal A⁻ / N, mutations | test-engineer | Sonnet 5.6 (commit) | frontmatter | angle mort des gardes existantes (`xref_uses_file/3`) remonté | `test_separation_couches.pl`, 23 tests, 13 mutations tuées |
| 22/12 | canal A⁻ : D17 (segment-personnage et référence) | prolog-engineer | Sonnet 5.6 (commit) | frontmatter | monotonie générale non tenue : options O0-O3 remontées, O0 retenue | 0 ligne réelle changée, 0 montée sur charge construite |
| 22/12 | canal A⁻ : revue ciblée de D17 | semantic-auditor | Opus 5.5 (rapport) | frontmatter | — | non bloquant ; faux conflits prudents documentés ; 3 mutants à tuer |
| 22/12 | canal A⁻ : tests des clauses de D17, correction des gardes `separation` | test-engineer | Sonnet 5.6 (commit) | frontmatter | — | 3 mutants tués ; 261 tests |
| 22/12 | X-ic bis : typologie des écarts récits sources / conventions, relation avec N | researcher | Sonnet (rapport) | frontmatter | point d'accomplissement X-ic / N remonté | `etudes_s9/XIC2/RAPPORT.md` |
| 22/12 | X-ic bis : second classement à l'aveugle | semantic-annotator | Sonnet (rapport) | frontmatter | — | accord 48/59, κ 0,78 |
| 22/12 | X-ic bis : adjudication des 11 désaccords | semantic-auditor | Opus 5.5 (rapport) | frontmatter | F066 (découpe du renvoi `~`) remonté ; jugement X-ic conservé | `TYPOLOGIE_FINALE.tsv` |
| 22/12 | point 4 : protocole d'utilité de N, synthèses | orchestrateur | Opus 5.5 | — | — | `utilite_n/PROTOCOLE.md`, CHANTIER_R § 5.1 |
| 22/12 | utilité de N : population, règle figée, appariement | python-engineer | Sonnet (rapport) | frontmatter | 240 notices sans étalon ; défaut des prépositions | `utilite_n/`, exploratoire, défavorable |
| 22/12 | Ovide : éditions du domaine public (latin, anglais), puis Nisard depuis le scan | researcher | Sonnet (rapport) | frontmatter | licence de la transcription Nisard remontée, tranchée par la propriétaire | `ressources/ovide_domaine_public/` |
| 22/12 | Ovide : relectures indépendantes (latin et anglais ; français) | semantic-annotator | Sonnet (rapport) | frontmatter | — | 2 + 2 corrections, 1 borne |
| 22/12 | N v2 : faits latins et anglais, puis faits français sur le scan | semantic-annotator | Sonnet (rapport) | frontmatter | mots suppléés de Riley ; identités tirées du contexte | `n_prototype/v2_domaine_public/` |
| 22/12 | N v2 : contrôle d'échantillon indépendant | semantic-auditor | Opus 5.5 (rapport) | frontmatter | statut des mots suppléés : signalés sans retrait (orchestrateur) | 237/240 fidèles ; 1 fait infidèle retiré |
| 22/12 | N v2 : table des mots suppléés, retrait d'un fait | data-operator | Haiku (rapport) | frontmatter | — | `MOTS_SUPPLEES.tsv` |
| 22/12 | point 3 : profilage du noyau, du chargement et du parallélisme, prototypes A/B hors dépôt | prolog-engineer | Sonnet (rapport) | frontmatter | E1 (cache du K), E2 (budget), E3 (délai) remontés | `brouillons/prolog-engineer_profil/ETUDE_PROFIL.md` |
| 22/12 | point 3 : base et K reconstruits sur a1eb39f0, série de 400 rejouée deux fois | data-operator | Haiku (rapport) | frontmatter | arrêt sur le contrôle de charge avant le bloc parallèle | `banc_comparatif/lot3c/JOURNAL.md` |
| 22/12 | point 3 : classement des pistes, contrôle machine (inférences par seconde), synthèse | orchestrateur | Opus 5.5 | — | — | `docs/mesures/OPTIMISATION_PISTES_2212.md` |
| 23/12 | précision E11 : outil de tirage, tirage sans réemploi, feuilles, mention des libellés absents | python-engineer (3 délégations) | Sonnet (rapport) | frontmatter | 2 escalades : réemploi du 19/12 et contexte des feuilles ; libellé fr absent (option b) | `precision_e11/LISEZMOI.md` |
| 23/12 | précision E11 : vérification indépendante du tirage et des feuilles | test-engineer | Sonnet (rapport) | frontmatter | seuil de recensement absent de la spécification transmise, rectifié par l'orchestrateur | 89 tests, aucun défaut bloquant |
| 23/12 | précision E11 : double annotation à l'aveugle (2 518 couples, exemplaires A et B, 20 lots) | semantic-annotator (12 délégations) | Sonnet (rapport) | frontmatter | — | accord 98,8 % |
| 23/12 | précision E11 : adjudication des 30 désaccords ; contre-annotation à l'aveugle de 15 % | semantic-auditor (3 délégations) | Opus (alias du frontmatter ; version exacte non vérifiée) | frontmatter | — | κ 0,81 (fr), 0,93 (en) |
| 23/12 | précision E11 : estimation et intervalles ; revue indépendante | python-engineer ; code-reviewer | Sonnet (rapport) | frontmatter | — | `docs/mesures/PRECISION_E11_2312.md` |
| 23/12 | précision E11 : archives privée et publique | data-operator | Haiku (rapport) | frontmatter | — | banc-graphes 303a03ed |
| 21/12 | campagne B, lot 1 : réfection des références de la commande en flux (D2) | python-engineer | Sonnet 5.5 (rapport) | frontmatter | outil de réfection perdu, reconstruit | `tests/donnees_flux/LISEZMOI.md`, sixième étape |
| 22-23/12 | campagne B, pilote : fiches v2 et v3 (après D2, après #84) | python-engineer (2) | Sonnet (rapports) | frontmatter | lecture des libellés dégradée après #84 : signalée | dossier `pilote_v3_2312` (fichiers du projet) |
| 22-24/12 | campagne B, D1c : implémentation, amendements v2 et § 9, vérification sur main | prolog-engineer (3) | Sonnet (rapports) | frontmatter | test existant sans lexique ; élargissement du lexique retiré | `CAMPAGNE_B_D1C.md` |
| 22-24/12 | campagne B, D1c : tests d'après la spécification (v1, v2, § 9), mutations | test-engineer (3) | Sonnet (rapports) | frontmatter | ambiguïtés de spécification remontées puis tranchées | 81 + 63 tests ; mutations 42/50 puis 63/71 tuées |
| 23/12 | campagne B, D1c : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | homonymes laïcs, « d’ » : limites déclarées (§ 8) | accepté avec corrections, aucune bloquante |
| 22-24/12 | campagne B, D1c : spécification, amendements, décisions § 8 et § 9 | orchestrateur | Opus 5.5 | — | — | `CAMPAGNE_B_D1C.md` |
| 25/12 | vérification de `tirer_jeu_independant.py` par simulation (contexte séparé, données fictives) | test-engineer | Sonnet 5.6 (rapport) | frontmatter | contradiction d'objet § 7.3 / QUALIFICATION_SEMANTIQUE § 4 ; sort du jeu du 27/11 | non conforme (ni P1 ni P2) ; rapport privé `qualification/verif_tirage_independant_2512/` |
| 25/12 | outil de tirage P1 `tirer_codes_qualification.py` : implémentation | python-engineer | Sonnet 5.6 (rapport) | frontmatter | clés du résumé, écriture décimale de π : choix confirmés | — |
| 25/12 | outil de tirage P1 : tests d'après la spécification, Monte-Carlo, mutants | test-engineer | Sonnet 5.6 (rapport) | frontmatter | — | 111/111 (149 avec une seconde graine) ; chaque mutant tué |
| 25/12 | outil de tirage P1 : spécification et revue ciblée | orchestrateur | Opus 5.5 | — | — | `SPEC_TIRAGE_CODES_QUALIFICATION.md` |
| 25/12 | campagne B, R-P (nom relationnel) : inventaire, implémentation v1 à v3 | prolog-engineer (3) | Sonnet 5.6 (rapports) | frontmatter | point D-d retiré (contredisait I-P1) | `CAMPAGNE_B_RP.md` |
| 25/12 | campagne B, R-P : tests d'après la spécification (v1, v2), mutations | test-engineer (2) | Sonnet (rapports) | frontmatter | 7 ambiguïtés remontées puis tranchées (§ 6) | 94 tests ; mutations 49/51 tuées |
| 25/12 | campagne B, 9 cas de désignation (PR 127) : analyse des causes ; R-P : spécification, amendement | orchestrateur | Opus 5.5 | — | — | `CAMPAGNE_B_RP.md` |
| 25/12 | campagne B, R-P : revue indépendante (B1, B2 bloquants), puis contre-revue après la v3.1 | code-reviewer (2) | Sonnet (rapports) | frontmatter | constat C1 (nom coupé) remonté, tranché (§ 7.2) | `REVUE_PR132.md`, `CONTRE_REVUE_PR132.md` (données) |
| 25-26/12 | campagne B, R-P v3 à v3.4 : formes relationnelles, nom complet, fusions de main, bases | prolog-engineer (5) | Sonnet (rapports) | frontmatter | 12 points remontés, tranchés aux §§ 7.1 à 7.4 ; un commit intermédiaire cassé, corrigé | 932 sondes : 32 perdus, 565 gagnés |
| 25-26/12 | campagne B, R-P v3 à v3.2 : tests d'après la spécification | test-engineer (3) | Sonnet (rapports) | frontmatter | 5 ambiguïtés remontées, tranchées | `test_rp_v3_spec.pl` |
| 25-26/12 | campagne B, R-P : amendements v3 à v3.4, arbitrages ; spécification de la désignation relationnelle | orchestrateur | Opus 5.5 | — | — | `CAMPAGNE_B_RP.md`, `CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md` |
| 26/12 | documentation : README (prise en main du moteur actuel), cahier des charges § 12.2 ; première revue indépendante | code-reviewer | Sonnet (frontmatter ; transcription non relue) | — | — | 1 bloquant (couverture « sans seuil en V1 » contraire à QC-4) et remarques, corrigés dans la même PR |
| 26/12 | requête fermée 1.1 : options de substitution (implémentation, amendement 1, points de revue) | prolog-engineer (3) | Sonnet 5.6 (rapport) | frontmatter | contradiction « octet pour octet » / champs de source ; restriction vide ; mot égal (A5) | branche claude/substitution-1798297471 ; `/mnt/project-files/substitution_2612/SPEC_OUTIL.md` |
| 26/12 | tests d'acceptation des options de substitution (écriture, révision A3) | test-engineer (2) | Sonnet 5.6 (rapport) | frontmatter | 16 ambiguïtés de la spécification (AMB-n) | `tests/plunit/test_requete_fermee_substitution.pl` |
| 26/12 | revue des options de substitution | code-reviewer | Sonnet (frontmatter) | frontmatter | sans bloquant, 5 points corrigés | `/mnt/project-files/revues_2612/substitution/REVUE.md` |
| 26/12 | diagnostic par substitution : graphes, conditions, sens à l'aveugle (deux lecteurs) | semantic-annotator (28) | Sonnet (frontmatter) | frontmatter | conventions lieu/relation, pluriels, noms d'action (précisions après pilote) | `/mnt/project-files/substitution_2612/` |
| 26/12 | adjudication de quatre désaccords du diagnostic par substitution | semantic-auditor | Opus (frontmatter) | frontmatter | E-F122 : parenthésé du libellé, principe non tranché | `/mnt/project-files/substitution_2612/adjudication/` |
| 26/12 | pertes de la définition fidèle : conditions aveugles (justes et leurres mélangés, deux lecteurs) | semantic-annotator (6) | Sonnet (frontmatter) | frontmatter | rubriques « X et Y » lues en conjonction (signalé par trois lecteurs) | `/mnt/project-files/substitution_2612/pertes/` |
| 26/12 | pertes de la définition fidèle : adjudication de 5 désaccords et causes | semantic-auditor | Opus (frontmatter) | frontmatter | P1-P6 non tranchés | `pertes/adjudication/ADJUDICATION_PERTES.md` |
| 26/12 | requête fermée 1.1, Amendement 3 : implémentation | prolog-engineer | Sonnet (frontmatter) | frontmatter | portée d'A3-3, intersection vide (tranchés en A3-5) | `outils/mesure/requete_fermee.pl` |
| 26/12 | requête fermée 1.1, Amendement 3 : tests d'après la spécification | test-engineer | Sonnet (frontmatter) | frontmatter | AMB-17 à AMB-21 | `tests/plunit/test_requete_fermee_substitution.pl` |
| 26-27/12 | campagne B, désignation relationnelle générale : moteur, lecteur, ressources, fusion de main, bases | prolog-engineer (6) | Sonnet (rapports) | frontmatter | règle « tous les sens » fausse à l'exécution, remplacée par le sens dominant (§§ 11 à 13) ; débordement de pile du lecteur corrigé | `CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md` ; 932 sondes : 25 perdus, 565 gagnés |
| 26-27/12 | campagne B, désignation relationnelle : oracle et vérificateur, auteur distinct du moteur | prolog-engineer (6) | Sonnet (rapports) | frontmatter | écarts moteur–oracle remontés et tranchés dans la spécification | 0 écart sur 16 000 graphes |
| 26-27/12 | campagne B, désignation relationnelle : tests d'après la spécification | test-engineer (4) | Sonnet (rapports) | frontmatter | 3 limites de l'analyseur marquées `fixme` | `test_designation_relationnelle_spec.pl` |
| 26-27/12 | campagne B, désignation relationnelle : revues de la spécification, revue ciblée, contrôle des corrections | semantic-auditor (4) | Opus (frontmatter) | frontmatter | R-1 (`codage:statut`) et R-2, non bloquants, transmis | `REVUE_CIBLEE_DR.md` (données) |
| 27/12 | PR 132 : référence du flux de la CI, portage déclaré de D0-b, R-J et `coref_atteint`, puis corrections de la revue | prolog-engineer (2) | Sonnet (rapports) | frontmatter | deux constats de la revue contestés, tranchés par l'intégration | `tests/donnees_flux/LISEZMOI.md`, dixième étape |
| 26-27/12 | campagne B, désignation relationnelle : spécification §§ 0 à 16, arbitrages, orchestration | orchestrateur | Opus 5.5 | — | politique « un membre seul ou une somme de groupes » en attente de la propriétaire | `CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md` |
| 27/12 | aucun autochargement sous délai, garde par document : implémentation (S1, S2) puis amendements 1 et 2 | prolog-engineer (3) | Sonnet (frontmatter) | trailers des commits | E1 témoin et sondes ; E2 imports paresseux des bibliothèques (tranchés : amendement 1) | `/mnt/project-files/delai_2712/impl/`, `amend/`, `amend2/` |
| 27/12 | aucun autochargement sous délai, garde par document : tests d'après la spécification | test-engineer (5) | Sonnet (frontmatter) | trailers des commits | A1 contre S1.6 (tranché : appels seulement) ; journal du témoin coupé par le délai (corrigé) | `/mnt/project-files/delai_2712/tests/` |
| 27/12 | aucun autochargement sous délai, garde par document : revue ciblée et revue de contrôle | semantic-auditor (2) | Opus (frontmatter) | frontmatter | C1-C4, K1, K2 (corrigés) ; aucun bloquant | `/mnt/project-files/delai_2712/revue/`, `revue2/` |
| 28/12 | pile épuisée à la validation d'une ligne : ramassage, hachage par blocs (C1-C8) | prolog-engineer (4) | Sonnet (frontmatter) | trailers des commits | limite du hachage d'un grand fichier (tranchée : C7) ; écriture de la ligne (tranchée : C8) | `/mnt/project-files/pile_2812/` |
| 28/12 | pile épuisée à la validation d'une ligne : tests d'après la spécification | test-engineer (2) | Sonnet (frontmatter) | trailers des commits | aucune | `tests/plunit/test_ramassage_ligne.pl` |
| 30/12 | pile épuisée à la validation d'une ligne : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | écriture de la ligne sans ramassage (corrigé) ; tests des mutants (ajoutés) | `/mnt/project-files/pile_2812/revue/` |
| 31/12 | VER-26 option C : règle des versions du libellé | prolog-engineer | Sonnet (frontmatter) | frontmatter | 4 points de spécification, tranchés (amendements A1-A8) | `docs/VERSIONS_LIBELLE.md` |
| 31/12 | VER-26 option C : tests d'après la spécification, montages voisins | test-engineer | Sonnet (frontmatter) | frontmatter | monotonie violée par la v0.1 (corrigée) ; repli silencieux du registre (corrigé) | `tests/plunit/test_versions_libelle_spec.pl` |
| 31/12 | VER-26 option C : annotation aveugle des versions, deux mesures et un contrôle | semantic-annotator (18) | Sonnet (frontmatter) | frontmatter | — | `/mnt/project-files/versions_ver26_3112/` |
| 31/12 | VER-26 option C : arbitrages (8 cas) et revue ciblée du code | semantic-auditor (3) | Opus (frontmatter) | frontmatter | aucun bloquant pour la fusion ; trois avant activation | `/mnt/project-files/versions_ver26_3112/``revue/` |
| 28/12 | PR #163, analyseur des libellés inscrit : revue indépendante | code-reviewer | Sonnet (frontmatter) | frontmatter | aucun bloquant ; deux points importants (traités par #165) | `/mnt/project-files/revues_2712/pr163/` |
| 28/12 | PR #165 : revue indépendante | code-reviewer | Sonnet (frontmatter) | frontmatter | réserve à corriger (R1, R2, corrigés) | `/mnt/project-files/revues_2812/pr165/` |
| 30/12 | PR #168, attentes des tests D0-b : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | aucun bloquant ; corrections suggérées | `/mnt/project-files/revues_3012/pr168/REVUE_ATTENTES_PR168.md` |
| 30/12 | PR #168, job de nuit : revue, puis contre-revue | code-reviewer (2) | Sonnet (frontmatter) | frontmatter | trois défauts importants (corrigés), puis quatre mineurs | `/mnt/project-files/revues_3012/pr168/` |
| 31/12 | PR #172, FCR : contre-vérification ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | aucun bloquant | `/mnt/project-files/revues_3112/pr172/` |
| 31/12 | PR #173, registre des arbitrages : revue de fidélité, puis complément avec le message source | code-reviewer | Sonnet (frontmatter) | frontmatter | message source illisible à la première passe, fourni pour la seconde | `/mnt/project-files/revues_3112/pr173/` |
| 31/12 | PR #175, périmètre symbolique : revue de fidélité | code-reviewer | Sonnet (frontmatter) | frontmatter | aucun bloquant ; deux points importants, corrigés (dont D20) | `/mnt/project-files/revues_3112/pr175/` |
| 31/12 | PR #142, résolution des conflits de la reprise de main : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | comptes de FCR faux sous l'option (corrigés) | `/mnt/project-files/revues_3112/pr142/REVUE_RESOLUTION_PR142.md` |
| 31/12 | FCR v0.8 et v0.8.1 : implémentation et mesures sur base intégrale | prolog-engineer | Sonnet (signature des commits) | frontmatter | quatre lectures à confirmer, tranchées dans la spécification | `docs/mesures/FCR_SUITE_3112.md` |
| 31/12 | FCR v0.8 et v0.8.1 : tests indépendants d'après la spécification | test-engineer | Sonnet (signature des commits) | frontmatter | attentes de `test_fcr_spec` antérieures à la v0.8, adaptées avec un motif par test | `/mnt/project-files/fidelite_complements_3012/` |
| 31/12 | FCR v0.8 : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | aucun bloquant ; quatre points tranchés par la v0.8.1 | `/mnt/project-files/revues_3112/fcr_v08/REVUE_FCR_v08.md` |
| 31/12 | FCR v0.8.1 : relecture ciblée du code (ddd7e286..c9d996f4) | session principale | Opus | — | aucun bloquant ; lecture du code, sans nouvelle sonde exécutée | ce journal |
| 31/12 | Rectification : PR #142, #158 et #172 | session principale | Opus | — | la session avait réécrit la signature de commits produits par des agents Sonnet en signature Opus ; `main` n'est pas réécrite, le modèle de ces commits d'implémentation et de tests est Sonnet | ce journal |
| 27/12 | PR #132 : imports explicites contre l'autochargement sous délai, garde § 16.2, reprises de main (652be28, 82a0f2f) | prolog-engineer (4) | Sonnet (frontmatter) | trailers des commits | cause du dépassement de délai d'abord mal attribuée à la charge (rectifiée) | `/mnt/project-files/campagne_b_rp/`, `enquete_sous_delai_2712/` |
| 27/12 | PR #132 : témoin d'autochargement, tests de la garde, fichiers sautés en CI | test-engineer (3) | Sonnet (frontmatter) | trailers des commits | 4 échecs de `test_heritage_noms.pl` (adjugés, PR #167) | `/mnt/project-files/campagne_b_rp/`, `sautes_7c108d5b/` |
| 28/12 | PR #132 : clôture des extraits de la CI (WOLF, WordNet, hyperonymes) | prolog-engineer (2) | Sonnet (frontmatter) | trailers des commits | tête WordNet manquante (§ 12.1) | `/mnt/project-files/campagne_b_rp/`, `cloture_extraits_ci_2812/` |
| 31/12 | PR #132 : reprise de main (d0c569a) et référence du flux, étapes 11 à 13 | prolog-engineer | Sonnet (frontmatter) | trailers des commits | un export perdu par la fusion automatique (corrigé) ; sonde à construire à l'exécution | `/mnt/project-files/campagne_b_rp/`, `remise_0101/` |
| 31/12 | PR #132 : partition de `Tetes` mot à mot (§ 17.3) | prolog-engineer | Sonnet (frontmatter) | trailers des commits | aucune | `oedipamaas/socle/signature_famille.pl` |
| 31/12 | PR #132 : tests de la partition de `Tetes` d'après la spécification | test-engineer | Sonnet (frontmatter) | trailers des commits | aucune | `tests/plunit/test_signature_tetes.pl` |
| 31/12 | PR #132 : tests de l'ordre des étapes et du statut (§ 17.5), sonde | test-engineer | Sonnet (frontmatter) | trailers des commits | aucune ; 11 mutants tués | `tests/plunit/test_ordre_designation_fcr.pl` |
| 01/01 | PR #132 : attendu de `test_rp_impl.pl` pour les libellés lus par Stanza, dérivé de main et de la règle R-P | test-engineer | Sonnet (frontmatter) | trailers des commits | aucune | `tests/plunit/test_rp_impl.pl` |
| 01/01 | PR #132 : reprise de main et mineurs, revue ciblée (fil d'intégration) | semantic-auditor | Opus (frontmatter) | frontmatter | I1 (singulier et partitif français, corrigé : R-P § 7.5) ; M3 et M4 reportés | `/mnt/project-files/revues_0101/pr132/` |
| 01/01 | PR #132 : nombre de la tête et partitif (R-P § 7.5), implémentation | prolog-engineer | Sonnet (frontmatter) | trailers des commits | graphie invariable sans indice ; définition de l'invariable (tranchées au § 7.5) | `oedipamaas/socle/interpretation.pl` |
| 01/01 | PR #132 : nombre de la tête et partitif (R-P § 7.5), tests d'après la spécification | test-engineer | Sonnet (frontmatter) | trailers des commits | « Fils de Noé » seul ; nombre contradictoire entre branche et jonction (tranchées au § 7.5) | `tests/plunit/test_rp_nombre_spec.pl` |
| 01/01 | PR #132 : références du flux, étapes 12 à 15 | prolog-engineer | Sonnet (frontmatter) | trailers des commits | aucune ; 0 écart inexpliqué | `tests/donnees_flux/LISEZMOI.md` |
| 01/01 | PR #132 : empreinte du graphe dans la comparaison à la 1.4 (amendement (iv)) | test-engineer | Sonnet (frontmatter) | trailers des commits | liste des faits répartie sur plusieurs paragraphes de la spécification (acceptée) | `tests/plunit/aide_ref_1912.pl` |
| 01/01 | PR #132 : contre-revue de la tête 012abad4 (fil d'intégration) | semantic-auditor | Opus (frontmatter) | frontmatter | J1 et J2 (corrigés : R-P § 7.5 amendé) ; J3 et J4 déclarés ou corrigés | `/mnt/project-files/revues_0101/pr132/` |
| 01/01 | PR #132 : forme écrite et apposition (R-P § 7.5 amendé), implémentation puis tests | prolog-engineer ; test-engineer | Sonnet (frontmatter) | trailers des commits | la morphologie du noyau est anglaise (tranché : indice 3 en anglais seulement) ; 27 codes écartés à tort, trouvés par les 932 sondes (apposition bornée aux personnes) ; morphologie absente de l'accès public au lecteur, trouvée par `test_d0b_genres` sur base intégrale | `oedipamaas/socle/interpretation.pl`, `tests/plunit/test_rp_nombre_spec.pl` |
| 01/01 | PR #191 (lexique refusé) : implémentation, tests d'après la spécification, revue puis contre-vérification | prolog-engineer ; test-engineer ; code-reviewer | Sonnet (frontmatter) | frontmatter | aucun bloquant ; I1 (lexique tronqué) et M1 (lexique d'une base refusée gardé) corrigés ; ordre des contrôles repris par l'orchestrateur ; M2 (limite d'inférences enveloppée) déclaré | `/mnt/project-files/campagne_b_rp/petite_pr_lexique_0101/revue/REVUE.md` |
| 31/12 | option `discours`, implémentation (1.0, 1.1) | prolog-engineer | Sonnet (frontmatter) | frontmatter | cas litigieux arbitrés dans la spécification ; corrections 1.2 et 1.3 par l'orchestrateur, après revue | branche |
| 31/12 | option `discours`, tests indépendants | test-engineer | Sonnet (frontmatter) | frontmatter | trois points arbitrés (1.1), deux titres mal analysés (1.3) | `tests/plunit/test_discours.pl` |
| 31/12 | option `discours`, deux lectures de revue | code-reviewer | Sonnet (frontmatter) | frontmatter | aucun bloquant ; quatre retraits de sujets ordinaires (corrigés ou déclarés) | `/mnt/project-files/revues_0101/discours/REVUE.md` |
| 01/01 | option `etiquettes`, implémentation (1.0 à 1.3) | prolog-engineer | Sonnet (frontmatter) | frontmatter | ambiguïtés tranchées dans la spécification ; quatre retouches par l'orchestrateur après la seconde relecture | branche |
| 01/01 | option `etiquettes`, tests indépendants | test-engineer | Sonnet (frontmatter) | frontmatter | réfléchis manqués (défaut du code), phrase perdue de la spécification, limites de l'analyseur | `tests/plunit/test_etiquettes.pl` |
| 01/01 | option `etiquettes`, revue puis relecture | semantic-auditor | Opus (frontmatter) | frontmatter | aucun bloquant ; cinq sortes d'étiquettes fausses, d'où la 1.3 | `/mnt/project-files/revues_0101/etiquettes/REVUE.md` |
| 01/01 | mesure des étiquettes : deux lecteurs à l'aveugle (958 mots chacun) | semantic-annotator | Sonnet (frontmatter) | frontmatter | délégation en qualification ; 21 désaccords | `/mnt/project-files/mes_etiquettes_0101/jug/` |
| 01/01 | mesure des étiquettes : contre-annotation (160) et adjudication (21) | semantic-auditor | Opus (frontmatter) | frontmatter | deux points de consigne à préciser | même dossier |
| 01/01 | Protocole 1.10 (PR #187) : identité des entités, catégories, versions attestées | prolog-engineer (3 passes) | Sonnet | trailers des commits | C1 de la revue (preuve hors régime) ; W1 trop permissif à la lettre, tranché par conjonction (v0.3.1) | `/mnt/project-files/chemin_2612/` |
| 01/01 | Protocole 1.10 : tests d'après la spécification | test-engineer (4 passes) | Sonnet | trailers des commits | générateurs qui perdaient des cas en échec (corrigé) ; quelques lignes de l'implémentation affichées par mégarde, sans attendu tiré | `tests/plunit/test_identite_categories_*independant.pl` |
| 01/01 | Protocole 1.10 : revue ciblée et contre-vérification | semantic-auditor (2 passes) | Opus | — | bloquant C1, puis non bloquant | `/mnt/project-files/revues_0101/proto110/REVUE_OPUS.md` |
| 01/01 | Versions des 69 libellés d'éléments naturels, annotation A | semantic-annotator | Sonnet (frontmatter) | frontmatter | 40 contrôles vus sur 40 | `/mnt/project-files/versions_ver26_3112/res/m3.txt` |
| 01/01 | Versions des 69 libellés d'éléments naturels, annotation B | semantic-auditor | Opus (frontmatter) | frontmatter | 40 contrôles vus sur 40 ; 216 types égaux sur 218 avec A | idem |
| 01/01 | Population figée des attestations, implémentation | prolog-engineer (2 passes) | Sonnet (frontmatter) | frontmatter | deux contradictions de la spécification signalées, tranchées (v1.1) ; diff relu par la session principale | `/mnt/project-files/versions_ver26_3112/SPEC_POPULATION.md` |
| 01/01 | Population figée des attestations, tests d'après la spécification | test-engineer (2 passes) | Sonnet (frontmatter) | frontmatter | même contradiction trouvée séparément ; deux mutants de départage tués | `tests/plunit/test_versions_population_independant.pl` |
| 01/01 | Population figée des attestations (PR #188) : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | aucun bloquant ; trois réserves de méthode, écrites dans `docs/VERSIONS_LIBELLE.md` § 4 | `/mnt/project-files/revues_0101/pr188/REVUE_OPUS.md` |
| 01/01 | PR #188, reprise de la PR 132 : groupe `vp_garde_branche` | test-engineer | Sonnet (frontmatter) | frontmatter | montage périmé de `test_garde_famille_a_branche` signalé, adapté sans changer d'attendu | `tests/plunit/test_versions_population_independant.pl` |
| 31/12–01/01 | Mots de genre (SPEC_GENRE v0.1, v0.2) : implémentation et mesure | prolog-engineer | Sonnet (signature des commits) | frontmatter | C-3 non tenu pour 25H, G5 contre C-1 : tranchés par la v0.2 | `docs/mesures/GENRE_OEUVRE_3112.md` |
| 31/12–01/01 | Mots de genre : tests indépendants d'après la spécification | test-engineer | Sonnet (signature des commits) | frontmatter | quatre ambiguïtés, tranchées par la v0.2 | `tests/plunit/test_genre_oeuvre.pl` |
| 01/01 | Mots de genre : relecture ciblée du code | session principale | Opus | — | aucun bloquant ; lecture du diff | ce journal |
| 01/01 | Degré (FCR v0.9) : implémentation, contrôle sur base intégrale de la PR 185, reprise de main | prolog-engineer | Sonnet (signature des commits) | frontmatter | aucune | `docs/mesures/FCR_DEGRE_0101.md` |
| 01/01 | Degré (FCR v0.9) : tests indépendants d'après la spécification | test-engineer | Sonnet (signature des commits) | frontmatter | lectures prises signalées | `tests/plunit/test_fcr_degre.pl` |
| 01/01 | Degré (FCR v0.9) : relecture ciblée du code | session principale | Opus | — | aucun bloquant ; lecture du diff | ce journal |
| 01–02/01 | FDEF : implémentation v0.1 à v0.3, mesure sur base intégrale | prolog-engineer | Sonnet (signature des commits) | frontmatter | lectures de FDEF-8, 9 et 10, tranchées | `docs/mesures/FDEF_0101.md` |
| 01–02/01 | FDEF : tests indépendants d'après la spécification | test-engineer | Sonnet (signature des commits) | frontmatter | « another » / « un autre », tranché | `tests/plunit/test_fidelite_definitions.pl` |
| 01–02/01 | FDEF : jugements à l'aveugle (deux populations de 200, second juge sur les désaccords) | semantic-auditor | Opus | frontmatter | aucune ; seuils non tenus, mesures gardées | `docs/mesures/FDEF_0101.md` |
| 01–02/01 | FDEF : relecture ciblée du code | session principale | Opus | — | aucun bloquant ; lecture du module | ce journal |
| 01/01 | Hypothèse de même sens (protocole 1.11) : implémentation ; correction de la fusion des deux passes | prolog-engineer | Sonnet (signature des commits) | frontmatter | spécification muette sur le contrôle de `mot` : ajouté (v1.1) par la session principale | `docs/HYPOTHESE_MEME_SENS.md` |
| 01/01 | Hypothèse de même sens : tests d'après la spécification | test-engineer | Sonnet (frontmatter) | frontmatter | même silence sur `mot` trouvé séparément | `tests/plunit/test_meme_sens_independant.pl` |
| 01/01 | Hypothèse de même sens : aides des tests existants, contrôle de `mot`, v1.1 et v1.2 | session principale | Opus | — | intégration ; aucune attente existante changée | ce journal |
| 01/01 | Hypothèse de même sens : revue ciblée | semantic-auditor | Opus (frontmatter) | frontmatter | un bloquant (§ 4, A2) et trois points de spécification, corrigés en v1.2 | `/mnt/project-files/chemin_2612/meme_sens_0101/REVUE.md` |
