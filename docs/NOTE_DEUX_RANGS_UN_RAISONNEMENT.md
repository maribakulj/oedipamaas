# Les deux rangs en un seul raisonnement : note de faisabilité (26/12)

Cette note répond au point 6 de l'arbitrage de la propriétaire du 26/12 : « À terme, étudier la possibilité de produire les
deux rangs au cours d'un même raisonnement, […] sans sacrifier les garanties logiques. » C'est une étude, et rien n'est
implémenté. Les modes de sortie sont décrits dans `USAGES_SORTIE.md`, § 3 bis.

## 1. Le coût mesuré des deux modes

Les mesures portent sur les 400 textes de l'étape 0, avec 3 fils et un délai de 30 s, sans autre travail lancé sur la machine
(ce qui n'est pas vérifiable après coup). Les K sont ceux du contrôle réel du 25/12. Sources : archive privée
`modes_2612/cout_modes.tar.xz` (journal `cout/tout.out`). Une première mesure, perturbée par une revue qui tournait en même
temps (563, 1 036 et 574 s), est gardée dans la même archive (`cout_charge_4cba5352/`). La mesure du 25/12 au protocole 1.7
(461 s et 1 838 s, `USAGES_SORTIE.md`) a été prise sur un autre jour ; la vitesse de la machine varie d'un jour à l'autre.

| Mode | Étapes | Temps mural |
|---|---|---|
| opérationnel (par défaut) | une passe sur le K `cache` | 382 s |
| exploratoire | passe 1 (382 s), passe 2 sur le K marqué (784 s), fusion (474 s) | 1 640 s, soit 4,3 fois plus |

Le mode exploratoire écrit 32 984 codes au rang 1, les mêmes que le mode opérationnel, et 39 932 codes au rang 2.

D'où vient le surcoût :
- **La passe 2 refait tout le rang 1.** Elle relit, recompile et repasse tous les codes de la passe 1.
- **Elle cherche aussi les codes du rang 2.** Ils sont plus nombreux que ceux du rang 1.
- **La fusion** relit et réécrit les deux sorties JSON.

## 2. Pourquoi un passage unique ne suffit pas aujourd'hui

Le noyau ne garde qu'une preuve par code, et cela à deux niveaux :
- **une combinaison d'appuis par code,** la première compatible dans l'ordre lexicographique des atomes (`satisfaction.pl`,
  `retenus_conjoints/8` : `once(choix_conjoint(…))`) ;
- **un chemin par sens** (`chemin_canon/11`, `msort`, puis le premier).

Sur le K marqué, la preuve retenue peut donc s'appuyer sur un sens de rang 2 alors qu'il en existe une de rang 1. Mettre le
rang en tête de l'ordre des candidats de chaque atome ne suffit pas. L'ordre lexicographique peut rendre (atome 1 au rang 1,
atome 2 au rang 2) avant d'essayer (atome 1 autrement, atome 2 au rang 1).

Ce qu'il faut est le minimum, sur les preuves, du maximum des rangs de leurs prémisses. Ce n'est pas un ordre local.

## 3. La propriété à garantir

Le rang d'un fait vaut 1 ou 2 (§ 3 bis de `PIVOT_SENS_A_SENS.md`). Le rang d'une preuve est le maximum des rangs de ses
prémisses. Le rang d'un code est le minimum sur ses preuves acceptées.

C'est une annotation de provenance dans le semi-anneau (min, max) sur {1, 2}, au sens des semi-anneaux de provenance des
bases de données (Green, Karvounarakis et Tannen, 2007). Comme il n'y a que deux valeurs, le minimum se calcule par strates,
sans énumérer les preuves, **sous une hypothèse de monotonie** :
- un code est de rang 1 si et seulement s'il a une preuve sur la vue de K réduite aux faits de rang 1 ;
- un code est de rang 2 s'il n'en a pas, mais en a une sur la vue complète.

**Hypothèse, non démontrée.** Cette équivalence suppose qu'une preuve acceptée sur la vue réduite le reste sur la vue
complète, et l'inverse. Ce n'est pas acquis : un jugement sur une relation de rang 2 peut changer la classe d'un fait (point
D-J, `USAGES_SORTIE.md` § 3), et la contradiction, la réfutation locale et le nécessaire ne sont pas monotones. La définition
par le maximum des rangs des prémisses diffère aussi de A1, qui ne compte que les hypothèses propres de la preuve.

**Ce que dit I9, et ce qu'il ne dit pas.** L'invariant I9 (`PIVOT_SENS_A_SENS.md`, précision 0.3.1) ne porte que sur les sens
de concept : sur eux, la vue de rang 1 coïncide avec le K `cache`, et le contrôle réel l'a vérifié sur 162 989 sens. Sur les
sens ouverts, les deux K diffèrent : sur le K du 19/12, 7 049 sens sont ouverts en `cache` sans l'être en `visible_marque`.
Un filtre qui masque les faits de rang 2 ne crée pas ces sens ouverts. La vue filtrée n'est donc pas, en l'état, exactement
le K `cache` ; c'est à démontrer (§ 4), ou à obtenir autrement.

## 4. Trois voies

**(a) Deux strates dans un même processus, sans toucher au noyau.** La commande charge le K marqué une fois. Elle raisonne
d'abord sur la vue de rang 1, puis, seulement pour les candidats que cette strate n'a pas établis, sur la vue complète.

La vue de rang 1 serait un filtre de l'interface de K (`connaissances_k`). Le filtre masque les faits dont toutes les
relations sont de rang 2. Le noyau et le vérificateur restent inchangés : chaque strate est un raisonnement ordinaire sur
une vue de K, avec ses garanties.

Gains attendus :
- on économise la seconde lecture et la seconde compilation des requêtes, ainsi que toute la fusion (474 s) ;
- la strate 2 ne recherche plus les codes déjà établis au rang 1.

Le coût de la strate 2 reste dominé par les codes du rang 2 eux-mêmes. Mon estimation, non mesurée, est de 900 à 1 100 s
pour le mode exploratoire, contre 1 640 s aujourd'hui.

Ce qu'il faut démontrer :
- le filtre rend exactement le K `cache`, sens ouverts compris (I9 ne couvre que les sens de concept, § 3) ;
- l'hypothèse de monotonie du § 3, ou, à défaut, que la strate 1 est la passe 1 sur la vue `cache` elle-même ;
- la strate 2 ne réécrit aucun code de la strate 1 ;
- la sortie est identique à l'octet à la fusion actuelle sur les 400 textes. C'est le critère d'acceptation, déjà mesurable.

**(b) Strates dans le choix des appuis (dans le noyau).** `retenus_conjoints` essaierait d'abord la combinaison avec les seuls
candidats de rang 1, puis tous les candidats ; `chemin_canon` ferait de même pour les chemins. C'est exact à ces deux
niveaux, mais il faut vérifier que rien d'autre dans la recherche ne retient une seule solution avant le choix des appuis.

C'est une modification du noyau. Elle demande une spécification formelle, une revue Opus et des contre-modèles. Le gain
serait proche de (a), avec le risque en plus.

**(c) Preuves factorisées : toutes les preuves minimales par rang.** C'est la représentation la plus générale, et elle
servirait aussi à classer les propositions. Mais elle change l'énumération du noyau, qui ne garde aujourd'hui qu'une preuve,
et son coût mémoire sur Iconclass est inconnu. Cette voie est à reconsidérer seulement si (a) ne suffit pas.

## 5. Recommandation

La voie (a) d'abord, quand le mode exploratoire servira réellement : c'est une modification de la commande et de l'interface
de K, sans le noyau. Le critère est déjà fixé : une sortie identique à l'octet à la fusion sur les 400 textes, avec un coût
mesuré. Les voies (b) et (c) ne se justifient que si un besoin d'expressivité, comme le classement des propositions,
dépasse le seul coût.

Le mode opérationnel, qui est le défaut, n'a pas ce surcoût. Il calcule le seul rang 1, en 382 s sur les 400 textes, et il
déclare `second_rang = "non_calcule"`.
