# Banc comparatif du codage libre : outils des lots 1, 3, 3b et 4, et premières mesures computationnelles (21/12)

Exécution des lots du § 9.2 de `BANC_COMPARATIF_CODAGE_LIBRE.md` (protocole 0.2) qui n'attendaient aucun arbitrage. **Aucune
précision n'est mesurée ici** : rien n'est tiré ni annoté, et aucun jugement n'a été lu par les outils. Les chiffres de
volume et de temps sont des constats, pas des résultats du banc. Données : `/home/user/donnees/banc_comparatif/` ; archive
privée complète dans les fichiers du projet (`banc_comparatif_2012/banc_comparatif_prive.tar.xz`, sha256 `3f37048d…`,
restauration vérifiée : 354 fichiers sur 354 identiques) ; archive publique sur `donnees/banc-graphes`,
`etudes_2012/banc_comparatif/outils_2112/` (commit d889dc49, sans aucun texte de notice).

## 1. Ce qui est livré

| lot | outil (dépôt) | langage | vérification |
|---|---|---|---|
| 1 | `outils/comparaisons/` : `lancer_lexicales.py`, L0 (appui lexical direct), L1a et L1b (BM25), univers U-tout | Python (§ 9.1) | 237 tests de conformité écrits d'après la spécification par un autre agent que l'implémenteur, avec des valeurs calculées à la main et des mutants ; tous passent |
| 3 | `score_ordinal.pl`, `produire_o.pl`, `univers_k.pl` | Prolog | revue de code : acceptés avec réserves, réserves corrigées ; 31 + 21 + 13 tests |
| 3b | `oedipamaas/socle/mesure_etapes.pl` (instrumentation facultative), `commande.pl` (chargement conditionnel), `mesurer_performances.sh`, `agreger_mesures.pl`, `mesurer_variantes_codage.pl` ; `docs/MESURE_ETAPES.md` | Prolog | revue ciblée de la modification du moteur : aucun point bloquant ; une réserve (compteur de profondeur qui pouvait fuir) corrigée et couverte par des tests ; non-interférence vérifiée octet pour octet, y compris sur des documents interrompus et sur le raisonneur historique |
| 4 | `attribuer_omissions.pl` et sa ligne de commande | Prolog | revue de code : accepté avec réserves, réserves corrigées ; 50 tests |

Sans l'option `OEDIPAMAAS_MESURE_ETAPES`, `commande.pl` ne charge pas l'instrumentation et la sortie du moteur est
inchangée ; aucun fichier compté dans `versions.regles` ni dans les empreintes de la chaîne de base n'est modifié.

## 2. Les sorties sur T-c5 (400 textes : 300 français, 100 anglais indéterminés)

| système | couples émis | couples par texte | remarque |
|---|---|---|---|
| O (harnais de c5, délai 300 s) | 73 259 dans U-tout, plus 2 686 hors U-tout | 183 | **identique à E7 de c5, couple par couple et champ par champ** (75 945) ; 4 textes interrompus à 300 s, tous finis sous 3 600 s |
| L0 | 100 648 | 252 | sans plafond, comme spécifié |
| L1a | 76 947 | 192 | 200 premières notations par texte |
| L1b | 78 864 | 197 | idem, avec les libellés des ancêtres |

- **Univers.** U-tout : 22 478 notations. U-K : 32 754 notations à requête `compilee` ou `partielle` (celles que le
  moteur essaie), dont 6 311 en `compilee` seule ; les deux listes sont écrites. U-K est plus grand que U-tout parce qu'il
  compte les notations à clé et à parenthèses. Toutes les comparaisons se feront dans l'intersection, comme le § 2.7 le
  demande.
- **Score ordinal du moteur.** Sur T-c5, seuls deux niveaux sont occupés : 2 632 couples au niveau 3 (vue (c)) et 70 627
  au niveau 6. Aucun code n'est exploitable (niveau 1) ni `etabli` (niveau 5), comme dans c5. Les niveaux 2 et 4
  demandent `a_pref_rang`, non calculé (§ 4).
- **Attribution des omissions, essai.** Sur les 88 notations visées des textes positifs français que E7 ne conclut pas
  (la visée n'est pas un jugement de justesse : c'est un essai de l'outil) : compilation 50, hors U-tout 27, K 5,
  lecteur 6, noyau 0, sélection 0, non attribué 0. Contrôle inverse : sur 96 couples émis, l'outil ne range aucun couple
  conclu en K ou en lecteur. Le chemin « noyau » n'est validé que par les tests.

## 3. Les performances computationnelles (§ 4.8)

Machine : 4 cœurs Intel Xeon à 2,3 GHz, 16 Go, SWI-Prolog 11.0.3, CPU seulement, charge au départ inférieure à 0,2.
Chemin mesuré : **la commande du moteur** (`commande.pl`, délai par défaut de 30 s par document). Rapports :
`lot3b/serie_400/rapport.json`, `lot3b/mesures_60/rapport.json`, `lot3b/variantes_10/`.

| grandeur | 400 textes, 1 passe | 60 textes, 3 répétitions |
|---|---|---|
| CPU par document, médiane | 3,47 s | 1,37 s (1,35 à 1,39) |
| CPU par document, 95e centile | 12,1 s | 11,9 s |
| débit par cœur, en régime (sans le chargement) | 825 textes/h | 1 083 textes/h |
| débit par cœur, de bout en bout | 611 textes/h | 567 textes/h |
| part du CPU par étape | noyau 89 %, sélection 10 %, analyseur externe 0,4 %, lecteur 0,03 % | noyau 89 %, sélection 10 %, analyseur externe 1,5 % |
| mémoire au repos après chargement de K et de la base | 2,5 Go | 2,5 Go |
| pic de mémoire (VmHWM) | 3,9 Go | 3,0 Go |
| documents interrompus par le délai de 30 s | 10 | 2 par répétition |

- **Noyau.** Sur les 400 textes, le noyau se répartit en indexation (28 % de son CPU), raisonnement (57 %, préférence
  comprise : elle n'est pas séparable sans toucher au noyau) et vérification (12 %).
  *Rectificatif du 22/12* : ces parts excluent les 10 documents interrompus. Sur les 400 documents, la vérification fait
  21 % du CPU total (72 % chez les interrompus, qui consomment 17 % du CPU) ; voir `OPTIMISATION_PISTES_2212.md`, § 2.1.
- **Parallélisation (60 textes).** Débit de la machine : 617 textes/h à 1 processus, 903 à 2, 1 113 à 4 ; efficacité
  1,00, 0,73 et 0,45. Chaque processus charge sa propre copie de K et de la base (environ 3 Go chacun) : le parallélisme
  est borné par la mémoire et par le chargement. Les sorties sont identiques à celles de la série pour les 58 textes non
  interrompus.
- **Chargement et compilation.** Chargement de K et de la base : 12,6 s de CPU avec les `.qlf`, 15,8 s s'il faut régénérer
  `requetes_index.qlf`. *Rectificatif du 22/12* : ces 12,6 s ne comptent que la base ; le chargement et la vérification de K
  coûtent en plus 73 à 85 s de CPU (enregistrement `chargement_k` des mêmes séries), soit 85 à 100 s par lancement. Compilation initiale, mesurée au lot 3 (une fois, machine partagée avec un second processus) :
  chaîne de la base 919 s (dont `definitions_index` 589 s et `requetes_index` 260 s), K 652 s.
- **Index et caches (3 textes seulement).** CPU de codage : 5,5 s avec l'index (mode par défaut), 263 s sans (×48), 380 s
  sans mémo (×69) ; codes identiques dans les trois cas.
- **Rendement.** 158 000 annotations justifiées (codes conclus avec preuve vérifiée) par heure CPU sur les 400 textes ;
  **0 annotation exploitable**, donc pas de coût par millier d'annotations exploitables. Aucun tarif de machine n'est fixé :
  le coût monétaire n'est pas calculé. Ces annotations justifiées sont celles du codage libre, dont c5 a mesuré la faible
  précision (1,4 % en français, 8,1 % en anglais) : leur nombre ne dit rien de leur justesse.

## 4. Écarts et limites, déclarés

1. **Le délai long (§ 1.2)** n'a été appliqué qu'aux 4 textes interrompus à 300 s. Le déterminisme des textes complets a
   été vérifié (5 textes rejoués au délai long : 930 couples identiques).
2. **`a_pref_rang` n'est pas calculé** (il demande une exécution complète sous la politique de rang). La vue O-rang et les
   niveaux 2 et 4 du score ordinal manquent ; c'est à faire avant le pool (lot 5).
3. **Deux chemins d'exécution du moteur.** O (lot 3) passe par le harnais de c5 (lecteur historique, sans le routage par
   genre de la commande), pour rester comparable à c5 et à ses 334 jugements. Les mesures de performance passent par la
   commande (lecteur C7 et noyau, protocole 1.5). Les codes de la commande sur les 400 textes sont conservés
   (`lot3b/serie_400/serie_r1/s.jsonl`, archive privée) mais **pas encore comparés** à O. Le banc devra dire lequel des
   deux est « le moteur » des comparaisons, ou rapporter les deux.
4. **Délais différents.** La commande interrompt à 30 s (10 textes sur 400), le harnais à 300 s (4 textes). Les
   ensembles communs de textes complets (§ 1.2) devront être calculés par chemin.
5. **U-K** comprend les requêtes `partielle` ; le § 2.7 dit « requête compilée ». Les deux univers sont fournis ; le
   rapport du banc donnera les deux.
6. **Couples du moteur hors U-tout** (notations à clé ou à parenthèses, 3,5 %) : écrits à part. Le protocole supposait que
   seules les lignes de base pouvaient en proposer.
7. **Attribution des omissions** : un couple conclu mais retiré par la vue est rangé en « sélection » même si sa requête
   est `partielle` (la compilation n'a pas empêché la conclusion) ; le critère K est une borne basse (des mots outils
   peuvent appuyer un concept par la hiérarchie). L'essai a employé la base et le K de `donnees_1912` (requêtes
   `65c7b649…`), différents de ceux reconstruits au lot 3 (`8cde07e3…`, identiques à E7).
8. **Mesures.** GNU `time` est absent du conteneur : le pic de mémoire vient de `/proc` (VmHWM). Les variantes d'index et
   de cache ne portent que sur 3 textes. La différence de médiane entre 400 et 60 textes vient de l'échantillon (les 60
   excluent les 4 textes les plus longs). L'agrégateur compte comme « différentes » les sorties des documents interrompus
   par le délai dans la comparaison série/parallèle : il faut les en sortir (correction à faire). `tableau.md` affiche
   des dictionnaires bruts : `rapport.json` fait foi.
9. **Archive.** `lot3/univers_k.comptes.json` a été régénéré après son manifeste (ajout du compte des requêtes
   `invalide`) : empreinte différente, contenu vérifié. La base et le K ne sont pas dans l'archive : ils se reconstruisent
   par la recette `RECETTE_BASE_K.md` et leurs empreintes sont au manifeste du lot 3.

## 5. Suite

Lot 5 (pool, tirage, feuilles, pilote d'annotation sur T-c5) : il demande `a_pref_rang` et le choix du chemin du moteur
(point 3). Lot 6 (T-réel) attend la liste d'empreintes de la qualification (SEL.Q4). Les hybrides H1 à H3 se calculent au
lot 5 à partir de O et de L1b. Le lot 2 (recherche dense, reclasseur) reste facultatif.
