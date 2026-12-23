# Précision du codage libre de la commande E11 (23/12)

**Provenance des jugements.** Deux agents ont annoté à l'aveugle, puis un troisième a adjugé leurs désaccords. Un modèle
distinct a contre-annoté, lui aussi à l'aveugle et dans un contexte séparé. Ce sont des **jugements de modèle**, sans
validation humaine (décision de la propriétaire du 22/12). Toute valeur ci-dessous en dépend.

## 1. Portée et plan

- **Population.** Les codes conclus (statut `conditionnel`) que rend la **commande publique** E11 (db3cf034) sur les
  textes P-comp complets et identiques d'une passe à l'autre : 395 textes sur 400 (fr 295, en 100), soit 75 846 couples
  (texte, notation). Les 614 codes `non_certifie` et les 5 textes interrompus en sont exclus, avec leur compte. P-réel
  n'est pas couvert.
- **Strates.** Celles du 19/12, reconstruites exactement. Les 29 couples absents de cette population forment une strate
  `nouveau_E11`, recensée en entier.
- **Allocation.** Faite par l'outil de la mesure v2 (`allouer_echantillon.py`), pour une demi-largeur de 5 points de
  l'intervalle garanti. Les critères (a), (b) et (c) sont tenus sur les tailles réalisées.
- **Tirage.** Aléatoire simple sans remise dans chaque strate (graine 20261223) : 2 518 couples, fr 1 450 et en 1 068.
- **Aucun jugement du 19/12 n'est réutilisé.** On ne peut pas exclure que le développement ait été orienté par ces
  jugements. 104 des couples tirés avaient déjà été jugés le 19/12 ; ils sont rejugés sans que ce passé soit signalé à
  l'annotateur.
- **Inférence.** Elle repose sur le plan de sondage (probabilité d'inclusion n_h/N_h). Elle ne suppose donc pas que les
  couples d'un même texte sont indépendants. Un bootstrap par texte, à l'intérieur des strates, sert de contrôle.
- **Vérifications indépendantes.** Un agent a écrit 89 tests sur le tirage et les feuilles, à partir de la spécification.
  Un autre a recalculé l'estimation sans l'outil de mesure. Aucun défaut bloquant n'a été trouvé.

## 2. Accord des jugements

- **Annotateurs A et B.** Accord de 98,8 % en fr (1 433 sur 1 450) comme en en (1 055 sur 1 068). Les 30 désaccords
  sont adjugés, dont 21 avec une certitude faible.
- **Contre-annotation** (15 % tirés au hasard). Accord de 214 sur 218 en fr (κ = 0,81) et de 158 sur 160 en en
  (κ = 0,93). Les écarts portent surtout sur la frontière entre « fausse » et « indécidable ».

## 3. Résultats (intervalle garanti à 95 %, le seul qui vaille comme intervalle)

| | précision | codes justes (population) | justes pour 1 000 descriptions | heures CPU pour 1 000 justes |
|---|---|---|---|---|
| fr | 2,81 % [0,93 ; 6,54] | 1 974 [744 ; 4 379] | 6 693 [2 523 ; 14 843] | 0,41 [0,18 ; 1,08] |
| en | 7,06 % [4,01 ; 11,35] | 381 [242 ; 582] | 3 805 [2 419 ; 5 819] | 0,07 [0,04 ; 0,11] |
| ensemble | 3,11 % [1,10 ; 7,05] | 2 355 [945 ; 5 084] | 5 962 [2 392 ; 12 871] | 0,35 [0,16 ; 0,87] |

- **Ventilation S1 et S2** (intervalles ligne par ligne) :
  - fr : S1 28,8 % [14,2 ; 47,8] sur 2 262 couples ; S2 1,95 % [0,62 ; 4,82] sur 68 147 ;
  - en : S1 35,1 % [24,6 ; 47,2] ; S2 3,9 % [2,0 ; 6,7].
- **Coût.** C'est le temps processeur de la commande, compté par document sur les textes retenus. Le chargement de K
  n'y entre pas. Si l'on impute aussi aux justes le temps des 5 textes écartés, l'ensemble passe à 0,53 h pour 1 000
  justes : c'est la mesure la moins favorable, publiée elle aussi.
- **Comparaison avec le rappel.** Les « justes » sont ici tous les codes justes, y compris les détails accessoires
  (parties du corps, objets). Les 1 491 codes pour 1 000 descriptions de R-B sont les codes d'une référence ouverte
  retrouvés par le moteur. Les deux nombres ne se comparent pas.

## 4. Lecture

- **Le codage libre, tel quel, n'est pas exploitable.** Environ 3 codes sur 100 sont justes. S1 (environ 30 %) est
  meilleur que S2, mais il reste loin des seuils de qualification (QC-1, niveau B : au plus 9 erreurs sur 200).
- La qualification doit donc passer par la sélection et les familles du § 9 bis, et non par le flux brut. Cette mesure
  sert d'état de départ pour mesurer les gains de la correction des définitions compilées et de la sélection
  contextuelle.
- Les ordres de grandeur rejoignent ceux du 19/12 (fr 1,45 %, en 8,1 % pour E7). La largeur visée est atteinte : en fr,
  la demi-largeur de l'intervalle garanti est de 2,8 points.

## 5. Erratum au protocole (`PROTOCOLE_C5_SUIVANTE_RAPPEL.md`)

- **§ 12.** Les charges indiquées à ± 5 points (1 256 fr, 883 en) sont celles de la seule étape 1 de l'allocation. La
  procédure complète donne 1 433 fr et 1 070 en sur les effectifs du 19/12, et 1 439 fr et 1 068 en sur E11.
- **§ 5.** Le réemploi des couples jugés le 19/12 est abandonné pour la raison donnée au § 1.

## 6. Limites

- Les jugements sont des jugements de modèle. La règle stricte des annotateurs (« ne permet pas d'attribuer » range en
  `fausse` beaucoup de cas ouverts) tire vers le bas les justes et les indécidables.
- La référence ne garde pas la spécificité (`adequate` ou `trop_generale`) : la mesure ne dit rien de l'adéquation.
- L'intervalle garanti est volontairement conservateur. Korn-Graubard, plus étroit (fr [2,0 ; 3,8]), n'est
  qu'indicatif.
- **Données** (hors dépôt) : `campagnes_2012/c5_suivante/precision_e11/` (tirage, feuilles, annotations scellées,
  adjudication, contre-annotation, `mesure/RESULTATS_PRECISION_E11.md`).
