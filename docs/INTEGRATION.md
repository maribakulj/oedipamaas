# L'intégration des PR (28/12)

Ce document rassemble les règles que suit le fil d'intégration. Il ne remplace ni le registre des décisions
(`docs/REGISTRE_DECISIONS.md`, INT-20b au § XV) ni `CLAUDE.md` ; il note les consignes de travail qui en découlent.

## 1. Quand une PR est fusionnée (INT-20b)

Une PR est fusionnée dès que :
- ses tests passent sur `main` à jour ;
- la revue nécessaire est faite, sans point bloquant ;
- les invariants et les décisions sont respectés ;
- ses résultats et ses limites sont documentés.

Elle ne reste ouverte que pour une raison explicite. L'intégration est centralisée dans un seul fil. On fusionne par
des commits de fusion et on contrôle la CI de `main` après chacune. Les jobs bloquants de la CI sont `tests` et
`chaine-complete-sur-extraits` ; `compat-swipl` ne l'est pas.

Une modification critique (noyau, vérificateur, oracle, interpréteur de référence, certification, références) reçoit,
en plus de la revue de code, une revue ciblée par l'auditeur sémantique.

## 2. Les fichiers plunit sautés en CI (règle du 27/12, précisée le 28/12)

En CI, une partie des fichiers plunit, ou de leurs groupes et tests, est sautée. La liste est
`outils/ci/tests_sautes.tsv` : elle est régénérée du journal du job `tests` de `main` à partir de toutes les lignes
`PLUNIT-SAUT` (311 sauts dans 76 fichiers au 1/1/2027, commit `32736e12` ; commande : `docs/TESTS_BASE_INTEGRALE.md`). Elle
n'est pas tenue à la main. Un contrôle omis dans le corps d'un test réussi, ou un groupe déclaré seulement avec une base
(`:- if`), n'y figure pas.

**Contrôle sur base intégrale, condition de fusion (§ 10 des arbitrages du 31/12).** Une CI verte sur extraits ne
suffit pas. Le contrôle ci-dessous est exigé pour toute PR qui touche l'empreinte de la chaîne de la base, le moteur,
le noyau, le vérificateur ou la compilation, même sous une option désactivée. Il ne l'est pas pour une PR de
documentation ou de tests seuls, sauf si elle modifie un fichier sauté en CI. La base n'est reconstruite que si
`reconstruire_chaine.pl BASE --controle` le demande, toujours sur une copie de travail. Les données d'acceptation des
tests sautés se désignent par `outils/ci/env_base_integrale.sh` (`docs/TESTS_BASE_INTEGRALE.md`). Le résultat est écrit
dans la PR. Plusieurs PR peuvent partager un contrôle si c'est leur fusion combinée qui est testée. Tant qu'aucun job
GitHub n'est activé (question de coût à part), le contrôle se lance à la main dans le conteneur.

**Avant chaque fusion qui touche le moteur, la compilation ou la chaîne de la base :**
1. On joue les fichiers de `tests_sautes.tsv` sur `main` et sur la branche, chacun avec sa base, avec
   `OEDIPAMAAS_EXIGER_DONNEES=1` : un saut que l'environnement doit lever est alors un échec nommé
   (`ERROR: PLUNIT-ECHEC-SAUT`, donnée manquante comprise). Le mode n'agit que si `installer_plunit_sauts` est appelé
   (commande : `docs/TESTS_BASE_INTEGRALE.md`, « Lancement »).
2. Les libellés sont lus par la base Stanza en vigueur (D18 bis) et les textes par UDPipe. On ne construit plus de base
   de référence avec `--udpipe`, qui est réservé à la base de la CI.
3. Un échec nouveau sur la branche bloque la fusion. Les échecs déjà présents sur `main` ne bloquent pas, mais le
   compte rendu les cite. On ne compte que les lignes `**FAILED`, `ERROR:` et le code de retour de chaque fichier
   (un avertissement `Test succeeded with choicepoint` n'est pas un échec). Avec les données d'acceptation, il n'y a
   plus d'échec connu de référence : celui de `73A237` (invariant d'E-H) est retiré depuis DEG (FCR v0.9), qui rend la
   ligne `partielle` parce que son comparatif n'était représenté que par son lemme.
4. Le compte rendu liste aussi les sauts (lignes `PLUNIT-SAUT`), et il est archivé sous `/mnt/project-files/`, avec
   ses sommes de contrôle.

Plusieurs PR prêtes peuvent être groupées en une seule exécution, à condition qu'un échec puisse ensuite être
attribué à sa PR.

**Une PR qui périme la base** (parce qu'elle change l'empreinte du code de la chaîne) se compare avec une base
temporaire de la branche. On la reconstruit à partir des analyses Stanza archivées, ou le fil propriétaire la fournit.
Cette base n'est pas inscrite comme référence. Après la fusion, le fil propriétaire de la base de référence la
reconstruit et vérifie que son contenu est identique.

## 3. Les bases de référence

Les bases de référence sont rangées sous `/mnt/project-files/base_ref_*`, avec :
- une recette ;
- des sommes de contrôle ;
- une restauration testée ;
- une ligne au registre de conservation.

Les bases antérieures restent intactes. **Une base archivée ne se charge jamais sur place** : on travaille sur une copie.
En effet, le chargement écrit des fichiers compilés (`*.qlf`) et des fichiers temporaires dans le dossier de la base.
L'incident du 27/12 sur `base_ref_2712b` est inscrit au registre de conservation. Les bases `base_ref_2312` à `base_ref_2712b` ont lu les libellés avec UDPipe,
à l'écart de D18 bis : les mesures faites dessus gardent leurs chiffres, avec la réserve écrite dans
`docs/mesures/RESERVE_ANALYSEUR_LIBELLES_2712.md`.
