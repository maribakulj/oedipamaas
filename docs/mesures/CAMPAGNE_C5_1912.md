# Précision du codage libre, campagne du 19/12 comparable à la baseline du 14/12, avec ablations : protocole

Protocole de l'orchestrateur, fixé le 19/12 **avant tout tirage et toute annotation**. Il ne se modifie pas d'après les
résultats ; un écart de mise en œuvre est consigné au journal de la campagne, avec sa raison, sans effacer cette version.

Demande de la propriétaire (19/12, priorités scientifiques, § 5) : une nouvelle campagne **comparable à la baseline du
14/12**, avec des **ablations qui attribuent chaque gain à sa cause** ; « qualifier sans retirer » reste la baseline
lexicale. Cadre : registre, VIII (distinguer les gains **par abstention**, **par correction des connaissances**, **par
amélioration de la compilation** et **par sélection des preuves**) ; F-16 (aucune restriction lexicale intégrée
automatiquement dans K de production) ; F-21 (b).

Baseline : `bancs_phase1/v3/precision_codage_libre/` (`PROTOCOLE.md`, `RESULTATS.md`), archivée sur la branche
`donnees/banc-graphes` sous `campagnes/`. Moteur 6c9eadb, K `iconclass_04`, 200 fiches de `vertical/textes.json`, pas 1.

## 1. Ce qui est perdu, et ce que cela change

Constaté le 19/12 (conteneurs de deux sessions, branche de données) :

1. **Les listes de codes de la baseline** (`population.jsonl`, `codage_preuves.jsonl`, `alternatives.jsonl`) ne sont
   nulle part : les archives `gros_fichiers.tar.xz` de la branche sont vides (membres retirés pour licence) et la copie
   retenue hors branche n'existe plus. Restent : les **comptes de codes par texte** de la mesure 6f09031
   (`mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json`), les **200 couples tirés** et leurs annotations
   adjugées (`echantillon/cle.json`, `adjudication/`).
2. **Le fichier `vertical/textes.json`** n'est nulle part. Les textes se retrouvent dans les entrées de la mesure de
   préférence (`mesure_preference_c5f8ca7/brut/commande_production/entrees/`) : **les 300 textes français** et **les 100
   textes anglais indéterminés**. **Les 200 textes anglais positifs et négatifs sont perdus** ; aucun n'est réécrit.
3. **Le K `iconclass_04` du 14/12** n'est pas reconstructible à l'identique : l'AAT `explicit.zip` du 17/10 n'est plus
   distribué par le Getty, et les dumps DBnary et WOLF ont changé. Le seul K Iconclass disponible est construit sur
   l'extraction Getty du 17/12 (`iconclass_04_aat202612`).

Conséquences, déclarées d'avance :
- **Périmètre comparable** : les 300 textes français (moins les textes exclus au § 3.4) et les 100 textes anglais
  indéterminés. Les résultats anglais ne portent que sur les textes indéterminés ; ils se comparent à la cellule
  `en|indetermine` de la baseline, jamais à son estimation anglaise pondérée.
- **La comparaison à la baseline passe par un rejeu** : le moteur 6c9eadb est rejoué sur les ressources d'aujourd'hui
  (état E0, § 2). La dérive des ressources est **mesurée** (comptes par texte de E0 contre ceux de 6f09031, § 4.1), non
  supposée nulle.
- **Les annotations du 14/12 restent valables** pour tout couple (texte, notation) identique : la question posée
  (« la description justifie-t-elle cette notation ? ») ne dépend ni du moteur ni de K. Elles sont réemployées telles
  quelles, et marquées comme telles.

## 2. Les états mesurés : une chaîne d'intégration, pas après pas

Chaque gain doit être attribué à un changement réel du code, non à une estimation. On rejoue donc la **même mesure** sur
une suite d'états de `main`, dans l'ordre historique de leurs fusions, avec **les mêmes ressources, la même lecture des
libellés et les mêmes textes**. Chaque état ne diffère du précédent que par les PR fusionnées entre eux.

| état | commit de `main` | PR ajoutées depuis l'état précédent | cause principale déclarée (classée avant mesure) |
|---|---|---|---|
| E0 | `6c9eadb` | — (moteur de la baseline) | référence |
| E1 | `467c586` | #32, #33, #34, #35, #36, #37 (tranche 2 : individus, noms propres ; protocole 1.2) | connaissances (noms propres, individus) |
| E2 | `c6745e4` | #38 (corrections conservatrices C1 à C13 de la compilation) | compilation |
| E3 | `bdfba75` | #39 (préférence, défaut `historique`), #40, #41 (INV-NEC), #42 (C14, défauts de ressource) | connaissances (défauts de ressource) ; #39 et #41 neutres par contrat |
| E4 | `0a36e4d` | #43, #45 (G1), #46, #44 (F-28, suffisante renforcée) | abstention (renforcement, plafond `etablissable`) ; G1 neutre par contrat |
| E5 | `9c5aa55` | #49, #47 (F-27), #54 (F-5 a, nécessaire compilée à part) | compilation (nécessaire) ; F-27 : complétude |
| E6 | `d883734` | #55, #56, #58 (lots 1 à 3 de récupération constructive) | compilation (récupération) |
| E7 | `main` du 19/12 (`853b607` ou suivant) | #59, #52, #60 (G-8, clôtures de désignation), #61, #57 | connaissances (construction de K) |

Règles :
- **K.** Chaque état construit son K avec **son propre code** (`oedipamaas/k/`) et la même configuration et les mêmes
  ressources. Un état dont le code de K ne lit pas ces ressources est signalé, non corrigé.
- **La chaîne de la base.** `libelles_lus` est commun à tous les états : les analyses sont réemployées
  (`OEDIPAMAAS_LIBELLES_ANALYSES`) ; un texte de libellé nouveau dans un état est une anomalie consignée. Les maillons
  `definitions_index` et `requetes_index` sont refaits par le code de chaque état.
- **L'attribution est celle de la chaîne historique.** Elle dépend de l'ordre ; c'est le seul ordre dans lequel le code
  existe. Une PR dite neutre par contrat (#39, #41, #45) qui change l'ensemble des codes est un constat à remonter.
- **Pas de réglage.** Le délai, le budget et le pas sont ceux de la baseline (délai de mur 300 s, pas 1, 200 fiches).

## 3. Les ablations sur l'état final (sans nouvelle exécution du moteur)

Sur E7, on mesure aussi des **sous-ensembles** des codes conclus. Ce sont des filtres de lecture de la sortie, jamais un
retrait de K ni du moteur (F-16, « qualifier sans retirer »).

| ablation | filtre | cause |
|---|---|---|
| A-c | la vue (c) : le type de la requête est un mot du texte, sans inclusion (règle b2 de la baseline ; classe `appui_lexical_direct` quand la sortie la porte) | abstention (présentation) |
| A-cert | les codes certifiés (exploitables) | abstention (certification) |
| A-renf | les codes sans la note `renforcee` (F-28) | abstention (renforcement) |
| A-lex | les codes qui ont au moins une preuve dont chaque appui lexical français a deux signaux indépendants (classement de `outils/k/classer_alignements.pl`, PR #50) | connaissances qualifiées, lues comme abstention ; exploratoire tant que #50 n'est pas fusionnée |
| A-pref | les codes dont la première preuve, sous `--preference rang_traduction_cumule`, n'emploie que des sens de rang 1 ; contre le même filtre sous `historique` | sélection des preuves |

A-pref demande `rangs_sens.pl` (environ 4 h de construction) et une seconde exécution de E7 ; l'ensemble des codes et
leurs statuts doivent être identiques sous les deux politiques (invariant de la politique de préférence ; un écart est
un constat). A-lex dépend de l'état de la PR #50 : si l'outil ne s'applique pas au K de E7 sans modification, l'ablation
est reportée et dite reportée.

## 4. Population, tirage, annotation

### 4.1 Contrôle de rejeu

Avant tout tirage : comptes de codes conclus par texte de E0 contre ceux de 6f09031. Rapport : textes égaux, textes
différents, distribution des écarts. **Aucun seuil n'arrête la campagne** ; l'écart qualifie la comparabilité, et il
est rapporté avec tous les résultats.

### 4.2 Unité et population

L'unité est le couple (texte, notation) conclu (`etablie` ou `etablie_sous_hypotheses`), comme le 14/12. La
**population d'union** U est l'ensemble des couples conclus dans au moins un état E0 à E7. Chaque couple porte sa
**signature** : le vecteur de ses présences dans E0…E7, et de ses appartenances aux filtres du § 3 dans E7.

### 4.3 Strates et tirage

- Strates : langue × S1/S2 (règle b2, calculée dans l'état où le couple apparaît le premier) × **classe de signature** :
  - `commun` : présent dans E0 et E7 ;
  - `perdu` : présent dans E0, absent de E7 ;
  - `gagne` : absent de E0, présent dans E7 ;
  - `transitoire` : absent de E0 et de E7, présent dans un état intermédiaire.
- Tirage uniforme sans remise dans chaque strate, graine **20261219**, avec les effectifs suivants par langue (fr ;
  en indéterminé) : `commun` S1 30, S2 30 ; `perdu` S1 20, S2 30 ; `gagne` S1 20, S2 30 ; `transitoire` 20. Une strate
  plus petite que son effectif est prise entière. Si le budget total dépasse 520 nouveaux couples, les effectifs sont
  réduits proportionnellement, **avant** le tirage.
- **Réemploi** : un couple tiré qui figure parmi les 200 couples annotés du 14/12 reçoit leur référence adjugée, sans
  nouvelle annotation. Les 200 couples du 14/12 entrent aussi comme échantillon de leur propre population (E0 au
  14/12) ; leur poids reste celui de la baseline.

### 4.4 Textes exclus

Un texte interrompu par le délai dans un état est exclu **de cet état** et compté. Les textes exclus au 14/12 le restent
dans E0 pour la comparaison à la baseline.

### 4.5 Annotation

Identique au protocole du 14/12 (`PROTOCOLE.md`, « Ce que voit l'annotateur », « Question et réponses », « Annotation et
adjudication ») : deux `semantic-annotator` isolés, chacun dans son dossier, puis adjudication à l'aveugle par le
`semantic-auditor` (F-22 b : lecture première seule, puis lecture avec les avis ; les deux conservées). Les feuilles ne
disent ni l'état, ni la signature, ni la strate, ni le filtre. Les points de protocole relevés le 14/12 (frontière
fausse/indécidable, parties du corps, implicature, codes résiduels) **sont appliqués comme le 14/12** et l'analyse de
sensibilité est refaite.

## 5. Mesures et attribution

- **Précision** de chaque état et de chaque filtre = juste / (juste + fausse), estimée sur U par pondération
  d'inclusion (Horvitz-Thompson par strate), intervalle par bootstrap stratifié **par texte** (10 000 tirages, graine
  20261219). Les `indecidable` sont comptés à part.
- **Volume** : nombre de couples conclus par texte (positif, négatif, indéterminé), et **justes estimés par texte**
  (précision × volume). Un gain de précision obtenu en perdant des justes est un gain **par abstention**, même s'il
  vient d'un changement de compilation ou de K : on rapporte toujours les deux.
- **Attribution pas à pas** : pour chaque transition Ei-1 → Ei, couples ajoutés et retirés, avec la précision estimée
  de chacun des deux ensembles ; Δ précision et Δ justes par texte. La transition est rangée dans la cause déclarée au
  § 2 ; si elle retire surtout des couples faux sans en ajouter, elle est **requalifiée « abstention »** dans le
  rapport, avec sa cause d'origine en regard.
- **Comparaison à la baseline** : sur le périmètre comparable seulement (§ 1). Trois lectures : 14/12 publié ; E0
  rejoué ; E7.
- **Accord** : κ de Cohen avant adjudication, par langue.

## 6. Limites déclarées d'avance

- Bancs de développement seulement ; aucune référence scellée ni le jeu indépendant ne sont ouverts.
- L'anglais est réduit aux textes indéterminés (§ 1).
- K et ressources diffèrent du 14/12 ; E0 rejoué mesure cette dérive sans l'annuler.
- Annotateurs agents d'un même type ; la contre-annotation humaine (F-21 b) est préparée à part et non réalisée.
- L'attribution suit l'ordre historique ; une autre ordonnance des mêmes changements donnerait d'autres parts.
- Les effectifs par strate sont petits : une transition qui touche peu de couples n'a qu'un ordre de grandeur.
