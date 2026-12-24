# Étape 0 de la V1 : règle de sortie et attribution par la preuve (24/12)

Statut : étape 0 du chemin de l'audit du 23/12, menée après que la propriétaire a confirmé la cible de la V1 le 24/12 :
95 % de justesse des codes certifiés, avec abstention possible et rappel publié. Aucun nouveau protocole de mesure : on
amende `docs/USAGES_SORTIE.md` (protocole de sortie 1.6) et on ajoute un outil de lecture des sorties
(`outils/mesure/attribution_preuve.py`, `outils/mesure/ATTRIBUTION_PREUVE.md`).

**Ce n'est pas un filtre qui tient lieu de correction** (message de la propriétaire du 24/12, § 2). Aucun code n'est
retiré, aucun statut ni aucune preuve ne change. Les codes faux ne deviennent pas justes ; ils sont seulement présentés
pour ce qu'ils sont. Les corrections relèvent des étapes 1 à 5.

## 1. Ce qui change dans la sortie

- **Deux sorties.** La **sortie certifiée** contient les codes d'usage `certifie`, c'est-à-dire les codes exploitables.
  Elle s'obtient avec l'option existante `usages: [certifie]`. Les **propositions** sont tous les autres codes rendus :
  ils restent accessibles, mais sans garantie. Toute mesure de précision de la V1 porte sur la sortie certifiée, et une
  mesure des propositions le dit.
- **Une définition partielle ne certifie rien.** C'était déjà vrai : une compilation partielle rend un code
  inexploitable. L'amendement étend la règle à la meilleure classe de propositions. Un code `appui_lexical_direct` exige
  maintenant une définition `compilee` (règle 2). Un code partiel est donc au plus `exploratoire`, et sa raison le dit.
- Le validateur contrôle cette règle à partir de la version 1.6 du protocole. Les documents 1.0 à 1.5 restent valides.
- Les références de la CI (`tests/donnees_flux/`) ont été refaites selon leur procédure, la neuvième étape de leur
  `LISEZMOI.md`. L'écart avec les anciennes références est contrôlé et se limite à trois points : 39 codes rétrogradés,
  24 raisons de codes compilés (mention « définition compilée ») et un compteur du manifeste.

## 2. Mesure sur l'état intégré

Les sorties lues sont celles de la commande, et non du harnais de c5. Conditions de la mesure :
- code : `main` 0a6b919e ;
- base de référence commune du 23/12, variante A, et K reconstruit (`k.pl` 288af76e…) ;
- les 400 textes de T-c5, en fork à 3 processus, avec un délai de 30 s ;
- 390 documents complets, 10 interrompus par le délai, aucun perdu, 76 029 codes rendus ;
- jugements de la mesure E11, joints par document × notation : 2 082 codes jugés retrouvés sur 2 518 ; les 436 autres
  ne sont plus rendus dans cet état.

Les données sont hors du dépôt, dans `/home/user/donnees/etape0/`, avec une archive privée dans
`/mnt/project-files/banc_comparatif_2412/`.

**Sortie certifiée : 0 code**, en français comme en anglais. C'est le point de départ attendu. Aucune connaissance
française n'est attestée, et le moteur ne certifie rien qui repose sur une hypothèse de sens.

Le tableau à quatre cases (outil, sans intervalle : les précisions par case sont descriptives) :

| définition | preuve | fr : part du volume | fr : précision | en : part du volume | en : précision |
|---|---|---|---|---|---|
| complète | mot du texte = mot du libellé | 0,8 % | 61,0 % | 2,9 % | 68,3 % |
| partielle | mot du texte = mot du libellé | 2,5 % | 13,6 % | 9,5 % | 25,2 % |
| complète | inclusion entre sens | 19,0 % | 1,8 % | 19,0 % | 9,4 % |
| partielle | inclusion entre sens | 70,1 % | 2,6 % | 68,3 % | 2,9 % |

Les précisions sont pondérées par les poids du tirage E11. Le tableau retrouve celui de l'audit, établi sur les preuves
du harnais du 20/12 : 61 % et 66 % pour la meilleure case, 14 % et 22 % pour la case partielle à mot égal. Le critère
d'arrêt de l'étape est rempli : le tableau se recalcule en une seule commande sur un lot neuf, avec ou sans jugements.

Les sorties mesurées sont écrites en protocole 1.5, c'est-à-dire avant la règle 2 ; les chiffres « en 1.6 » ci-dessous
en sont recalculés. Écarts avec l'audit : un autre état du moteur (lecture des libellés de la PR 94, base reconstruite),
la commande au lieu du harnais, et 436 couples jugés qui ne sont plus rendus.

Effet de la règle 2 sur les propositions, par l'usage `appui_lexical_direct` (**un effet de sélection, pas un gain** :
les mêmes codes sont seulement rangés autrement) :
- en français, 2 342 codes, précision 27,5 % ; en anglais, 677 codes, précision 38,1 % ;
- dans la version 1.6, cet usage est contenu dans la meilleure case (définition complète, mot égal), dont la précision
  vaut 61 % en français (544 codes) et 68,3 % en anglais (159 codes) ; il n'en garde que les codes complets, établis ou
  conditionnels.

## 3. Les cinq familles d'erreurs (message de la propriétaire, § 2)

L'outil range, pour chaque code, les indicateurs lus dans sa preuve dans les cinq familles du § 2. **Un indicateur n'est
pas une cause.** Il dit qu'une prémisse de cette famille reste ouverte ou incomplète. Un code juste peut en porter, et un
code faux en porter plusieurs.

Part des faux jugés qui portent chaque indicateur (en anglais, multi-étiquettes) :

| famille | indicateur | part des faux |
|---|---|---|
| compilation des définitions | définition partielle | 80 % (dont parenthèse non lue 30 %, divergence des langues 35 %, coordination non résolue 15 %) |
| alignement lexical | connaissance non attestée | 68 % |
| interprétation syntaxique et sémantique | désignation, identité | 5 % ; les erreurs de lecture du texte ne laissent aucune trace dans la preuve |
| sélection des sens | lecture de sens, inventaire non clos, appui par inclusion | 97 % |
| raisonnement formel | aucune trace dans une preuve acceptée | 0 preuve rejetée ; le noyau n'est pas en cause quand une conclusion valide repose sur une prémisse fausse |

En français, les parts sont du même ordre : 76 % pour la compilation, 96 % pour l'alignement et 96 % pour la sélection
des sens. L'alignement y est peu discriminant : il porte aussi 98 % des justes, puisqu'aucune lexicalisation française
n'est attestée.

La cause d'un faux ne s'établit que par un classement manuel. L'outil prépare un échantillon de faux à classer, tiré
par graine publique dans chaque case et chaque langue, sans texte : 160 couples dans
`/home/user/donnees/etape0/attribution/faux_a_classer.jsonl`. Ce classement n'est pas fait ici.

## 4. Limites

- Les jugements E11 datent d'un autre état du moteur, et 436 couples jugés ne sont plus rendus. La précision par case
  n'est pas une mesure neuve : la mesure neuve viendra d'un tirage frais, après les étapes 1 et 2.
- Les jugements sont des jugements de modèle, non validés par un humain.
- Les textes de T-c5 sont des textes du banc de développement, pas un jeu de qualification.
- Un jugement sans poids vaut 1. L'outil compte ces lignes (`sans_poids`) et signale un fichier qui mêle des jugements
  pondérés et non pondérés (`melange_pondere`, avec un avertissement dans le `.md` et sur stderr), sans refus ni
  changement des estimations (réserve R4 de la revue). Les chiffres de cette page ont été produits avant ce signalement.
- Le raisonnement formel n'est pas mesuré par cet outil. Il s'éprouve par les contre-modèles et les oracles
  indépendants.
