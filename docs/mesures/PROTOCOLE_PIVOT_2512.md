# Protocole de mesure du pivot « un sens vers un sens » (25/12)

Statut : version 1.1. Figé le 25/12, **avant** l'implémentation de la règle et avant toute mesure de codes, puis archivé dans
`/mnt/project-files/pivot_2512/` avec sa somme. Il n'est modifié d'après aucune sortie du moteur : un changement donne
une nouvelle version datée, et l'ancienne reste. La règle mesurée est spécifiée dans `docs/PIVOT_SENS_A_SENS.md`.
Exécution : le fil du banc (« Comparer Oedipamaas à des approches simples ») mesure. Le fil qui implémente la règle ne
mesure pas.

## 1. Question

Les codes que le moteur ne produit qu'avec des sens français de **rang 2** (donnés par la seule forme anglaise) sont-ils
moins justes que ceux qu'il produit avec le seul rang 1 ? Combien de codes justes passent au rang 2 ?

Ce n'est pas une mesure de la sortie certifiée. Ni la règle 0.1 ni la règle 0.2 n'attestent un sens français : la
sortie certifiée française vaut 0 dans les deux états. La mesure porte sur les **propositions**, rangées en deux rangs.

## 2. États comparés

Un seul commit du moteur pour les deux états, Lesk non branché (`satisfaction.pl` de `main` sans contexte de
préférence), la même base (`/mnt/project-files/base_ref_2412b/`, variante A), la même commande et le même corpus :

- **État A** : K construit par la configuration de l'étape 0 (`iconclass_04_aat202612`), règle
  `pivot_traduction_anglaise_0_1`.
- **État B** : la même configuration, avec `config(regle_pivot_dbnary, pivot_sens_a_sens_0_2)`. Rien d'autre ne
  change.

Corpus : les 400 textes de T-c5 (`entree_c5_400.jsonl`), commande parallèle à 3 fils, délai de 30 s, comme à l'étape 0.

**Rangs des propositions.** Un code de B est au **rang 1**. Un code de A absent de B est au **rang 2**. Un code de B
absent de A est un **code nouveau**. Il est attendu seulement quand un mot français perd tous ses sens visibles et
que le noyau lit alors le mot lui-même (repli D20). Les codes nouveaux restent au rang 1. Ils sont comptés, jugés quand E11
les a jugés, et chacun est rapporté à sa cause.

**Périmètre de comparaison.** Seuls comptent les documents complets dans les deux états. Les documents interrompus par
le délai dans l'un ou l'autre état sont comptés et listés à part.

## 3. Jugements

- Les jugements E11 pondérés (`jugements_e11.jsonl`, champ `poids`), joints par document × notation, comme à l'étape 0.
- **Les 160 couples de diagnostic** (`faux_a_classer.jsonl`) sont **exclus** de toutes les estimations : ils ont servi à
  établir la cause et ne prouvent pas le gain. Leur répartition entre les rangs est donnée à part, pour information.
- Les jugements sont des jugements de modèle, non validés humainement, et ils datent d'un autre état du moteur. Aucun
  nouveau jugement n'est fait dans cette mesure. Un code rendu non jugé n'entre pas dans les précisions, mais il entre
  dans les volumes.

## 4. Grandeurs, par langue

Pour le français (langue principale) et pour l'anglais (contrôle) :

- **Volumes** : codes de A, codes de rang 1, codes de rang 2, codes nouveaux, et pour chacun le nombre de codes jugés.
- **Précisions pondérées** : P(A), P(rang 1), P(rang 2).
- **Rappel relatif du rang 1** : R1 = (poids des codes justes jugés de rang 1) / (poids des codes justes jugés de A).
- **Quatre cases** de `attribution_preuve.py` pour A et pour le rang 1.
- **Coût** : inférences et durée murale de la commande, par état.
- **Couverture des jugements par rang** (amendement 1.1) : la part des codes rendus de chaque rang qui sont jugés, brute
  et pondérée. Les jugements E11 viennent d'un autre état du moteur, et le rang le mieux couvert peut dominer la
  comparaison.

Intervalles : bootstrap **par document** (dépendance entre les codes d'un même texte), 10 000 tirages, graine 20261227,
percentiles à 95 %, unilatéraux pour les critères.

## 5. Critère d'adoption (fixé avant la mesure)

La règle 0.2 est **adoptée comme règle du rang 1** des propositions françaises si les trois conditions tiennent :

- **C0, invariants.** Les codes anglais de A et de B sont identiques, sur les documents complets dans les deux états. Tout
  code nouveau français vient du repli D20 d'un mot qui a perdu tous ses sens visibles. À défaut, la mesure s'arrête et
  la cause est examinée avant toute conclusion. Le délai de 30 s fait varier les interruptions d'une exécution à l'autre :
  une différence d'interruption n'est pas un défaut, mais une différence anglaise sur un document complet dans les deux
  états en est un (amendement 1.1).
- **C1, discrimination.** En français, P(rang 2) < P(rang 1), et la borne supérieure unilatérale à 95 % de
  P(rang 2) − P(rang 1) est négative.
- **C2, rappel.** En français, la borne inférieure unilatérale à 95 % de R1 est d'au moins **0,50** : le rang 1 garde au
  moins la moitié des codes justes jugés de A.

Lecture des issues :
- **C0, C1 et C2 tiennent** : on propose d'adopter la règle 0.2 pour le K de production, le rang 2 étant gardé. Le
  rangement des propositions en deux rangs dans la sortie demande une modification du protocole de sortie, proposée à
  part. Elle n'est pas faite ici.
- **C1 tient et C2 non** : le rang 2 est moins juste, mais il porte trop de codes justes. La règle est trop stricte telle
  quelle. On le documente, et on n'adopte rien.
- **C1 ne tient pas** : la séparation des rangs ne discrimine pas sur ces jugements. On n'adopte rien.
- **Indécidable sur E11** (amendement 1.1) : en français, le rang 1 ou le rang 2 a moins de **30 codes jugés** ou moins
  de **10 documents distincts** portant un code jugé. C1 et C2 ne sont alors pas évalués, et l'issue n'est pas « C1 ne
  tient pas ». Il faut de nouveaux jugements, selon un plan écrit à part avant d'être exécuté.

Le seuil de 0,50 est un choix de l'orchestrateur, et non de la propriétaire. Il est fait parce qu'aucun code n'est retiré
(le rang 2 reste rendu), et parce que la cible de la V1 met la justesse avant le rappel, avec un plancher de rappel de 10 %
au jalon J1 pour la sortie certifiée.

## 6. Mesures secondaires (descriptives, sans critère)

- La part des 160 couples de diagnostic dans chaque rang, et celle des 19 fiches L2.
- Les précisions par case pour le rang 2.
- Aucune autre variante n'est mesurée dans ce protocole. En particulier, l'attache au sens sans détermination (37 758
  couples) ne l'est pas.

## 7. Conservation

Avant la mesure : ce protocole, la spécification, le script du diagnostic de grandeur et les sommes sont dans
`/mnt/project-files/pivot_2512/`. Après la mesure : les deux K (ou leurs empreintes et la recette, s'ils dépassent la
règle de taille de `docs/CONSERVATION_DONNEES.md`), les deux sorties de la commande, les rapports, le script d'analyse et
le journal sont archivés, avec les sommes, une restauration testée et une inscription au registre, dans le tour même de
la mesure. Les sorties qui recopient des textes de notices sont privées.

## 8. Historique

- 1.0 (25/12, avant l'implémentation) : première version, archivée dans `pivot_2512/PROTOCOLE_PIVOT_2512.md`.
- 1.1 (25/12, avant toute mesure, après relecture par le fil du banc) : l'issue « indécidable sur E11 », la couverture des
  jugements par rang, et la précision de C0 sur les interruptions. Aucun seuil de C1 ou de C2 n'est changé.
