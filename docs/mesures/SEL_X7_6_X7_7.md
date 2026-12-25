# Mesures X7.6 (cohérence), X7.7 (préférences de sélection) et rôles sur le jeu SEL principal (25/12)

> **Statut.** Données de **développement** : les références sont des jugements de deux annotateurs **modèles**, sans
> validation humaine. Les chiffres orientent le choix des politiques ; ils ne qualifient rien et ne modifient pas la
> production. Aucune donnée de qualification n'a été lue.

## 1. Objet

Trois politiques contextuelles de classement des sens, en Prolog, mesurées contre B2 (rang de traduction cumulé) sur le
même jeu, avec le même évaluateur et la même forme de rapport que X7.3 et X7.4 (`SEL_X7_3_X7_4.md`) :

- **X7.6, cohérence entre les occurrences** d'un même lemme dans un même texte, en seconde passe
  (`oedipamaas/socle/contexte_coherence.pl`) ;
- **X7.7, préférences de sélection** d'après les cadres de VerbNet
  (`oedipamaas/socle/contexte_selection.pl`) ;
- **rôles et structure argumentative** d'après les rôles du moteur et les cadres de WordNet
  (`oedipamaas/socle/contexte_roles.pl`).

Les trois **classent** : aucun candidat n'est retiré (`PRINCIPES_INTERPRETATION.md`, § 3.2). Aucune n'est branchée sur le
moteur ; le noyau, le registre des politiques et les fichiers de X7.3 et X7.4 ne sont pas modifiés.

### 1.1 Ce que l'analyse du moteur fournit pour les rôles

- `interpretation.pl` (hors noyau) donne `role(V, R, E)` avec R parmi agent, patient, destinataire, instrument et lieu.
  Ces rôles sont pris tels quels.
- La table de diathèse de `PRINCIPES_INTERPRETATION.md`, § 4.1 (`arg(E, a1..a3)`) **n'est pas réalisée** par le moteur.
- Les relations entre entités (`relation/5`) ne sont pas exploitées : aucune ressource ne donne une sorte attendue pour
  elles.

La mesure « rôles » est donc **partielle** : elle ne porte que sur ce que le moteur donne hors du noyau. Rien n'a été
écrit dans le moteur. X7.7 a besoin de fonctions syntaxiques que le moteur ne donne pas : le module de sélection les
calcule lui-même sur l'arbre UD (§ 2.2), pour la mesure seulement.

## 2. Définitions

L'analyse est celle du moteur (UDPipe 1.4.0, modèles UD 2.5 `english-ewt` et `french-gsd`). L'occurrence est alignée sur
le jeton qui commence à sa position, sinon sur celui qui la contient. Les candidats d'un mot sont ceux de K E11 retenus au
tirage ; un sens sans synset WordNet (sens ouvert DBnary, AAT) est « inconnu ».

### 2.1 Cohérence (X7.6)

- **(i), descriptive** : pour les paires d'occurrences annotées de même (texte, langue, catégorie, lemme), aucune marquée
  X, part des paires dont les ensembles de sens A (A des deux annotateurs) se coupent. Secondaires : ensembles égaux ;
  lecture indulgente (A ou P).
- **(ii), seconde passe.** Les **frères** d'une occurrence sont les autres occurrences du même (texte, langue, catégorie,
  lemme) parmi toutes les occurrences candidates du texte, échantillonnées ou non. Chaque frère est classé par une
  première passe, avec sa propre phrase. Le **bonus** d'un sens est la somme, sur les frères, de sa part dans leur groupe
  de tête (1/taille du groupe s'il y est, 0 sinon), rationnel exact ; l'occurrence elle-même est exclue. Sans frère, la
  politique s'abstient.
- **Première passe** : (Lesk, B2), composition principale de X7.4 ; en secondaire (B2, Lesk), choisie en connaissant son
  résultat. **Seconde passe** : (cohérence, puis première passe) en principal, (première passe, puis cohérence) en
  secondaire.

### 2.2 Préférences de sélection (X7.7)

- Population : les noms arguments d'un verbe. **Diathèse** sur l'arbre UD : sujet actif → sujet ; sujet passif → objet ;
  objet direct → objet (`objet2` avec un objet indirect) ; objet indirect → objet ; complément d'agent → sujet ; oblique
  introduit par p → pp(p) ; participe épithète présent → sujet, passé → objet ou sujet selon la transitivité des cadres ;
  relative : l'antécédent prend la fonction du pronom ; nom coordonné : la fonction du premier.
- **Classes VerbNet** (`CADRES_VERBAUX.md`) : en anglais par le lemme ; en français, les classes dont un membre a pour sens
  un synset que K donne au verbe. **Verb∋Net n'est pas disponible localement ; rien n'a été téléchargé**, FrameNet non
  plus. Les prépositions de VerbNet étant anglaises, le français ne lit que les sujets et les objets.
- **Types ramenés aux synsets** WordNet 3.0 par une table écrite à la main, `types_verbnet_wn30_1`
  (`types_synsets/2`). Un sens appartient à un type si sa fermeture par hyperonymie (et instance) touche un de ces
  synsets. `refl`, `plural`, `elongated`, `nonrigid` et `pointy` n'ont pas de correspondance (« inconnu »).
- **Restrictions** : logique de Kleene (et = minimum, ou = maximum). **Clé** : 0 compatible avec au moins une restriction
  attendue, 1 inconnu, 2 incompatible avec toutes ; sans restriction attendue, abstention.

### 2.3 Rôles

- **Occurrence de verbe** portant au moins un rôle : un sens est compatible si un de ses cadres WordNet
  (`cadre_wn`, `schema_cadre`) a un objet exactement quand a2 est réalisé, avec des sortes (somebody, something) que les
  arguments permettent. Clé : 0 compatible, 1 sens sans cadre, 2 aucun cadre compatible.
- **Occurrence de nom** participant d'un événement : les cadres des synsets du verbe donnent la sorte attendue à la
  position du rôle. S'il n'y en a qu'une : 0 sens de cette sorte, 1 sans synset, 2 l'autre sorte ; sinon abstention.

### 2.4 Compositions, référence, métriques

Comme à X7.4 (§ 2.4) : (politique, B2) en principal, (B2, politique) en secondaire, politique seule ; références stricte et
indulgente ; avec et sans poids N_h/n_h ; bootstrap apparié par texte (10 000 tirages, graine 20261219) ; McNemar exact
avec correction de Holm, ici sur six comparaisons. N@1 compte les têtes jugées N : plus bas vaut mieux. Évaluateur : `outils/sel/evaluer_x7_67.py`, qui réemploie
`evaluer_x7_34.py` sans le modifier.

## 3. Préinscription

`PREINSCRIPTION.json` (SHA-256 `0b01226d312f1102a87ee0d6ba6245a59bfc1abcb181778a33803323fb4081ca`), écrite le 25/12 à
01:15 UTC, avant tout calcul de ces politiques et avant toute jointure avec les étiquettes. Elle fixe les définitions du
§ 2, la liste des mots de personnification, les six comparaisons principales et les critères d'arrêt.

**Critères d'arrêt** (sans poids ; si les lectures stricte et indulgente divergent, « non tranché ») :

- **X7.6** : (i) < 85 % dans une langue → poids nul pour cette langue ; (ii) ΔA@1 de la seconde passe contre sa première
  passe < 0,02 → abandon.
- **X7.7** : couverture < 10 % des occurrences du jeu → arrêt ; « N@1 augmente sur `nr-` » → arrêt. Aucun cas `nr-` n'a
  d'annotation de sens : **l'indicateur préinscrit est le A@1 sur le pivot** des cas nr-019, nr-020 et nr-021 ; arrêt s'il
  baisse. Ce n'est pas la mesure de N@1 que demande le tableau X7.
- **Rôles** : pas de ligne au tableau X7 ; succès et abandon du § 4.7 (succès : borne basse > 0 et Δ ≥ 0,05 ; abandon :
  borne haute < 0,03).

**Après la préinscription**, aucune définition ni aucun paramètre n'a changé. Corrections d'exécution :

- avant toute jointure : l'option `--noms-joints` (lexique exigé par le lecteur du moteur) ; une variable non transmise à
  une lambda (module de sélection et outil), qui arrêtait le premier passage ;
- après la première évaluation : le compte au manifeste des lemmes sans candidat, prévu par la préinscription et oublié.
  Le passage final, depuis le commit `0f1fd5b1` propre, rend des sorties **identiques à l'octet** au premier.

## 4. Couverture

| sur 400 occurrences | fr | en |
|---|---|---|
| exclues X / noms / alignées | 18 / 280 / 400 | 31 / 280 / 400 |
| X7.6 : avec au moins un frère | 76 (19 %) | 68 (17 %) |
| X7.7 : concernées (au moins une restriction attendue) | 49 (12,25 %) | 74 (18,5 %) |
| X7.7 : la politique départage | 45 (11,25 %) | 52 (13 %) |
| rôles : concernées (dont verbes ; noms) | 39 (9,75 %) (36 ; 3) | 58 (14,5 %) (50 ; 8) |
| rôles : la politique départage | 28 (7 %) | 39 (9,75 %) |

- X7.7, ensemble : 123 occurrences sur 800 (15,4 %). Parmi les 280 noms : 17,5 % (fr), 26,4 % (en).
- **Politique seule en abstention complète** (fr ; en) : cohérence sur (Lesk, B2) 80,1 % ; 82,4 % ; sélection
  88,7 % ; 86,2 % ; rôles 93,2 % ; 90,0 %.
- **Lemmes sans candidat** dans le fichier du tirage (arguments et verbes, sans information) : 29 (fr), 8 (en).

## 5. Résultats

Valeurs en %, écarts en points, intervalle à 95 %. Sans poids, sauf mention. Tables complètes (toutes les politiques,
B0, strates, poids) : `sorties/mesure/RESULTATS.md` et `resultats.json` (§ 8).

### 5.1 X7.6 (i) : identité de sens entre occurrences

| | paires (textes) | ensembles A qui se coupent | A égaux | A ou P qui se coupent |
|---|---|---|---|---|
| fr | 41 (21) | **97,6 [90,6 ; 100]** | 92,7 [81,2 ; 100] | 100 |
| en | 15 (11) | **100** | 93,3 [76,9 ; 100] | 100 |
| ensemble | 56 (32) | 98,2 [93,5 ; 100] | 92,9 [83,7 ; 98,4] | 100 |

Le seuil de 85 % est franchi dans les deux langues, sur un petit nombre de paires.

### 5.2 Comparaisons principales (préinscrites), contre B2

| | B2 (A@1 strict) | politique | ΔA@1 strict | ΔA@1 indulgent | ΔN@1 | ΔNDCG@3 | ΔA@1 strict avec poids |
|---|---|---|---|---|---|---|---|
| X7.6 fr, (cohérence, (Lesk, B2)) | 54,9 | 54,2 | −0,7 [−5,1 ; +3,8] | −3,5 [−8,4 ; +1,5] | +3,7 [−1,1 ; +8,5] | −1,2 [−3,5 ; +1,1] | +3,0 [−2,7 ; +8,9] |
| X7.6 en, (cohérence, (Lesk, B2)) | 58,1 | 51,5 | **−6,7 [−12,6 ; −0,6]** | −4,4 [−10,4 ; +1,5] | +5,1 [−0,3 ; +10,6] | −3,8 [−7,1 ; −0,7] | −7,0 [−13,1 ; −0,6] |
| X7.7 fr, (sélection, B2) | 54,9 | 56,0 | +1,2 [+0,1 ; +2,4] | +1,0 [−0,1 ; +2,3] | −1,1 [−2,2 ; −0,1] | +0,6 [−0,1 ; +1,4] | +0,3 [−1,0 ; +1,5] |
| X7.7 en, (sélection, B2) | 58,1 | 55,1 | **−3,1 [−6,0 ; −0,3]** | −3,2 [−6,0 ; −0,5] | +0,4 [−1,4 ; +2,3] | −1,9 [−3,4 ; −0,5] | −2,5 [−5,5 ; +0,2] |
| rôles fr, (rôles, B2) | 54,9 | 54,6 | −0,2 [−0,9 ; +0,3] | −0,5 [−1,2 ; +0,1] | +0,4 [−0,1 ; +1,1] | −0,5 [−1,4 ; +0,2] | −0,1 [−0,8 ; +0,4] |
| rôles en, (rôles, B2) | 58,1 | 57,8 | −0,3 [−1,6 ; +0,9] | −0,3 [−1,5 ; +0,9] | +0,8 [0,0 ; +1,8] | −0,5 [−1,3 ; +0,1] | +0,1 [−1,4 ; +1,6] |

McNemar exact (A@1 strict, départage par le nœud ; gagnées / perdues ; p ; p de Holm) :

| | fr (351 occurrences) | en (344 occurrences) |
|---|---|---|
| X7.6 | 37 / 40 ; 0,82 ; 1 | 45 / 68 ; 0,038 ; 0,19 |
| X7.7 | 5 / 1 ; 0,22 ; 0,88 | 4 / 14 ; 0,031 ; 0,19 |
| rôles | 1 / 1 ; 1 ; 1 | 2 / 3 ; 1 ; 1 |

Aucune différence ne passe la correction de Holm.

### 5.3 X7.6 (ii) : la seconde passe contre sa première passe

| (cohérence, P1) contre P1 | ΔA@1 strict | ΔA@1 indulgent | sur les seules occurrences avec frère (strict) |
|---|---|---|---|
| fr, P1 = (Lesk, B2) | −0,3 [−0,9 ; 0,0] | −0,3 [−0,9 ; 0,0] | −1,3 [−4,5 ; 0,0] |
| en, P1 = (Lesk, B2) | +1,2 [−0,3 ; +3,1] | +0,8 [−1,1 ; +2,9] | +6,6 [−2,0 ; +15,6] |
| fr, P1 = (B2, Lesk), secondaire | −0,3 [−0,9 ; 0,0] | −0,3 [−0,9 ; 0,0] | −1,3 [−4,5 ; 0,0] |
| en, P1 = (B2, Lesk), secondaire | 0,0 | 0,0 | 0,0 |

- L'ordre secondaire (P1, puis cohérence) ne change aucun A@1.
- Les frères ont les mêmes candidats et la même clé B2 : avec P1 = (B2, Lesk), la cohérence ne peut promouvoir qu'un sens
  du groupe de tête de B2. En anglais, B2 n'a presque pas d'ex æquo, d'où un effet nul.
- (cohérence, (B2, Lesk)) contre B2 : fr +3,8 [+1,3 ; +6,3], en 0,0. Ce gain est celui de (B2, Lesk) (+4,1), déjà vu à
  X7.4 ; la cohérence n'y ajoute rien.

### 5.4 Lignes de base et autres compositions (A@1 strict)

| | B0 | B2 | B3 | Lesk seul | (Lesk, B2) | (B2, Lesk) |
|---|---|---|---|---|---|---|
| fr | 34,3 | 54,9 | 41,6 | 48,6 | 54,5 | 58,9 |
| en | 27,2 | 58,1 | 30,2 | 48,0 | 50,3 | 58,1 |

| | cohérence seule | sélection seule | (sélection, B2) | (B2, sélection) | rôles seuls | (rôles, B2) | (B2, rôles) |
|---|---|---|---|---|---|---|---|
| fr | 40,2 | 36,6 | 56,0 | 55,6 | 34,6 | 54,6 | 54,9 |
| en | 31,7 | 27,2 | 55,1 | 58,1 | 28,1 | 57,8 | 58,1 |

B2 et Lesk, recalculés ici, sont identiques à ceux de X7.4 (40 380 couples, aucune différence). (B2, sélection) contre
B2 : fr +0,7 [+0,1 ; +1,5], en 0,0.

### 5.5 Sous-ensembles concernés et strates (descriptif, sans correction)

| (politique, B2) sur ses occurrences concernées | occurrences | B2 (A@1 strict) | politique | ΔA@1 strict | N@1 : B2 → politique |
|---|---|---|---|---|---|
| sélection fr | 47 | 50,2 | 59,3 | +9,1 [+0,9 ; +18,4] | 41,8 → 33,0 |
| sélection en | 73 | 55,1 | 39,9 | **−15,2 [−28,2 ; −1,7]** | 41,1 → 43,2 |
| rôles fr | 37 | 37,7 | 35,2 | −2,5 [−10,5 ; +2,8] | 42,3 → 46,8 |
| rôles en | 56 | 67,9 | 66,0 | −1,9 [−10,9 ; +5,9] | 26,8 → 32,1 |

- (sélection, B2) change la tête de 17 occurrences évaluées en français et de 32 en anglais ; (rôles, B2) de 10 et 8.
- Par catégorie (ΔA@1 strict contre B2 ; noms, verbes, adjectifs) : (cohérence, (Lesk, B2)) fr +2,2, −6,0, −12,8 ; en −3,7,
  −14,5, −12,5. (sélection, B2), noms : fr +1,6, en −4,3.

### 5.6 Personnifications (cas de développement nr-016 à nr-021)

36 textes (descriptions et variantes), 396 occurrences de nom à au moins deux sens. Aucune annotation de sens.

| | tous les noms | mots de personnification |
|---|---|---|
| occurrences | 396 | 25 |
| concernées par la sélection | 169 | 11 |
| têtes changées par (sélection, B2) | 56 | 7 |
| têtes changées par (rôles, B2) | 0 | 0 |
| tête = sens de personne (espérance) : B2 → (sélection, B2) | 79,4 → 89,6 | **0 → 2** |

**Pivot** (nr-019 à nr-021, 17 occurrences) : B2 11/17, (sélection, B2) **9/17**, (rôles, B2) 11/17.

Changements sur les mots de personnification, donnés sans jugement de sens (à annoter par un autre agent) :

- `justice`, nr-017#v1 (en) et nr-017#v5 (fr) : la tête devient `wn30:10225219-n` (« judge, justice, jurist »), un sens de
  personne ;
- `fortitude`, nr-019 et nr-019#v4 (les deux pertes sur le pivot) : un concept AAT sans synset (`aat:300410287`) passe devant
  le sens abstrait, jugé incompatible ;
- `charité`, nr-021#v1 : des sens ouverts DBnary (dont un nom propre) passent devant ; `charity`, nr-021#v2 : le synset de la
  plante *Polemonium* ;
- `force`, nr-019#v1 : les synsets de la puissance et de la force au sens physique.

## 6. Verdicts (critères préinscrits)

- **X7.6 : abandon de la seconde passe.** (i) franchit le seuil (97,6 % et 100 %). (ii) n'atteint +2 points contre sa
  première passe dans aucune langue, en lecture stricte comme indulgente. Contre B2 (§ 4.7) : pas de succès ; abandon en
  anglais (strict et indulgent) et en français indulgent, pas en français strict (borne haute +3,8).
- **X7.7 : arrêt.** La couverture passe le seuil de 10 % dans les deux langues, mais l'indicateur préinscrit des
  personnifications baisse (11/17 → 9/17). Indépendamment de cet indicateur, le § 4.7 conclut à l'abandon dans les deux
  langues et les deux lectures (borne haute < +3).
- **Rôles : pas de succès ; abandon (§ 4.7)** dans les deux langues et les deux lectures. Le verdict porte sur la mesure
  partielle du § 1.1, non sur la table de diathèse du § 4 des principes.

La suite revient à l'orchestrateur.

## 7. Limites et ce qui n'est pas mesuré

Les points 2 à 5 ont été vus **après** la mesure ; rien n'a été changé.

1. Références : jugements de modèles, sur des données de développement ; deuxième lot de politiques mesuré sur ce jeu.
2. **« Inconnu » passe devant « incompatible »** : un sens sans synset (AAT, DBnary) est promu quand les sens WordNet sont
   écartés. Nouvelles têtes de (sélection, B2), sur les 400 occurrences : en, 12 AAT et 21 WordNet sur 33 ; fr, sur 18,
   10 vers des sens ouverts DBnary (dont 2 à égalité avec l'AAT) et 8 vers WordNet.
3. **Restrictions larges** : union sur toutes les classes du verbe, sans désambiguïser d'abord le verbe.
4. **Coordination** : un nom coordonné hérite de la fonction du premier, y compris celle que donne un participe ou une
   relative ; c'est parfois faux.
5. Table des types écrite à la main, non revue ; français ramené à VerbNet par les synsets de K, sans Verb∋Net ; pp
   français ignorés.
6. **N@1 sur `nr-` n'est pas mesuré** (indicateur de substitution, 17 occurrences). Les changements du § 5.6 restent à
   annoter.
7. **Rôles** : mesure partielle (§ 1.1) ; a3 non contraint ; les rôles de noms sont rares.
8. X7.6 (i) : 56 paires, entre occurrences échantillonnées seulement ; une cohérence propre aux annotateurs n'est pas
   contrôlée.
9. Mesures hors moteur, sur la projection par occurrence, comme X7.1 à X7.4. Les poids N_h/n_h sont approchés.
10. Les tests plunit et pytest ont été écrits par l'implémenteur ; une revue indépendante reste due.

**Tests au 25/12**, sur la branche : `test_contexte_x7_67.pl` (36 tests, 87 sous-tests), `test_contexte_politiques.pl`
(42), `test_preference_spec.pl` (140, dont le test statique), `pytest tests/sel/` (89) et
`pytest tests/test_plunit.py -k contexte` (2) passent. La suite complète n'a pas été lancée.

## 8. Fichiers et reproduction

Code : `oedipamaas/socle/contexte_{coherence,selection,roles}.pl`, `outils/sel/classer_x7_67.pl`,
`outils/sel/evaluer_x7_67.py`, tests `tests/plunit/test_contexte_x7_67.pl` et `tests/sel/test_evaluer_x7_67.py`.

Données (hors dépôt), sous `/home/user/donnees/sel_principal_2412/x7_6_7/` : `PREINSCRIPTION.json`, `outils/`
(`classer.sh`, `preparer_nr.pl`), `sorties/` (`jeu/`, `mesure/`), `nr/` (mini-jeu et sorties). Les tables de X7.4 sont
relues dans `x7_3_4/tables/`. Cadres verbaux : `/home/user/donnees/k/cadres_2412/cadres_2412_v03/`. Archive privée
(textes tiers) dans `/mnt/project-files/sel_principal_2412/`.

```
x7_6_7/outils/classer.sh DEPOT JEU x7_3_4/tables SORTIE
python3 outils/sel/evaluer_x7_67.py mesurer --annotations JEU/annotations --arbitrage JEU/annotations/arbitrage/arbitrage_AN.tsv \
  --classements SORTIE/classements.tsv --classements-x7-34 x7_3_4/sorties/classements.tsv --infos SORTIE/occurrences.tsv \
  --occurrences JEU/cle/sel_occurrences.tsv --noeuds JEU/cle/sel_noeuds.tsv --sortie MESURE
```

Personnifications : `preparer_nr.pl analyser`, `outils/sel/candidats_k.pl`, `preparer_nr.pl assembler`, clé B2 par
l'outil `classer_pilote.pl` du jeu, `classer.sh DEPOT x7_6_7/nr/jeu aucune SORTIE`, puis `evaluer_x7_67.py nr`.

## Revue indépendante et réserves (25/12)

Une revue de code ne trouve aucun point bloquant (rapport archivé dans `revues_2412/sel_x7_67/`). Elle relève trois
défauts majeurs dans la **réalisation** de X7.7. Le verdict « arrêt » juge donc cette réalisation, et non la méthode
des préférences de sélection.

1. L'union des classes ignore les classes qui n'attendent rien. Une classe au moins laisse la position libre dans 81
   des 123 occurrences concernées, et la limite « restrictions larges » dit l'inverse de l'effet.
2. La table des types : `+location & -region` est presque impossible à satisfaire avec ces synsets.
3. La diathèse a trois défauts :
   - le participe anglais en -ing, étiqueté `VerbForm=Ger` par UDPipe, n'est jamais reconnu ;
   - le passif réduit, les participes `amod` et le sujet partagé par des verbes coordonnés ne sont pas traités ;
   - deux tests masquaient ces défauts avec des jetons que l'analyseur ne produit pas.

Le test-engineer a relevé en plus que le lecteur du moteur ne donne aucun rôle à un sujet pronom. La règle préinscrite
« he/she : somebody ; it : something » ne s'applique donc jamais, et la mesure « rôles » ne contraint pas ces sujets.

Il a aussi relevé deux points mineurs :
- l'évaluateur refuse un X décidé à l'arbitrage, alors que la préinscription le prévoit ;
- `evaluer_x7_34.py` lève une erreur si une langue n'a aucune occurrence à domaines différents.

**Suite.** Ces défauts seront corrigés par un amendement daté de la préinscription. X7.7 corrigé sera remesuré sur des
**occurrences neuves**, tirées dans des textes SEL non encore employés, et non sur ces données, déjà consultées. X7.6 et
les rôles gardent leur verdict d'abandon. Tous les jugements sont des jugements de modèle.

## Corrections de la réalisation (25/12, amendement, non remesurées)

Amendement daté, écrit avant le code : `PREINSCRIPTION_AMENDEMENT_2512.json` (à côté de `PREINSCRIPTION.json` ; SHA-256
`ea0c6f0d9393b244aa692b1adf7e886618cedf076fb4871a19bbd89626ffabf6`). **Aucune mesure** n'a été refaite sur ce jeu,
déjà consulté. Les chiffres des § 4 à § 6 sont ceux de l'ancienne réalisation (commit `0f1fd5b1`) ; le § 2.2 la décrit.

- **Position libre.** Les types admis sont l'union sur les classes et les cadres : un cadre qui a la position avec un
  rôle sans restriction la rend libre, et l'occurrence n'a alors aucune attente. Même union sur les positions et les
  verbes d'un même nom.
- **Table des types** (`types_verbnet_wn30_2`), refaite ligne à ligne d'après la
  [figure des restrictions de VerbNet](https://verbs.colorado.edu/verbnet/images/selrestr.gif) et la hiérarchie de
  WordNet ; chaque ligne est documentée dans `contexte_selection.pl`. `location` couvre les objets et les lieux ;
  `region` (regionPP) est une propriété du syntagme, qu'aucun nom n'a ; `int_control` ne contient plus `organization`.
  Reste insatisfiable, parce que VerbNet l'écrit ainsi : `animate` ET `organization`, `concrete` ET `organization`.
- **Diathèse.** Participe en -ing (`Ger`), passif réduit (« crowned by angels »), participes `amod`, sujet partagé par
  des verbes coordonnés de même voix.
- **Pronom sujet** (mesure « rôles ») : lu dans l'arbre quand le lecteur ne donne pas l'argument. Le noyau n'est pas
  touché.
- **X à l'arbitrage.** Le fichier d'arbitrage (colonnes `sens`, `etiquette`, séparées par une tabulation) admet, pour
  marquer une occurrence X, une ligne sur sa ligne M : `<occurrence>-M<TAB>X`, par exemple `SEL-fr-0001-M<TAB>X`. X
  n'est admis que sur une ligne `-M`, et une ligne `-M` n'admet que X.
- **`evaluer_x7_34.py`** (modifié ici) : une langue sans occurrence à domaines différents rend `sans_objet` pour X7.3.

**Non traité.** Coordination à voix mixtes (« is crowned and holds ») : le § 4.1 partage l'argument a1, la syntaxe
partage le sujet, et les deux divergent ; aucune fonction n'est ajoutée, le point reste à trancher. Restent aussi :
objet partagé à droite, `advcl`, composé en -ing, nominalisation, « de » agent en français, participe étiqueté `ADJ`,
coordination avec un prédicat non verbal, verbe sans classe VerbNet (il n'ajoute rien à l'union).

**À savoir avant de remesurer.** La position libre réduit la couverture : sur les 4 577 lemmes de VerbNet, le sujet
reste restreint pour 3 167 et l'objet pour 1 961. Le seuil de couverture de 10 % n'est pas acquis.

## Correction après la revue de l'amendement (25/12, avant la remesure)

La revue de `5ee6d8bd` relève un point majeur : la règle « au passif, l'agent du premier verbe est aussi celui du
second » ne valait que pour la première coordination de la phrase (coupure dans `coordonne/3`). La coupure est retirée.
Un test à deux coordinations, sur la sortie réelle d'UDPipe, le vérifie (« The king stands and raises his sword, and the
saint is crowned and adorned by angels. »). Deux emplois du module par l'outil, que la revue montrait non testés (sujet
pronom ; union avec une position libre), ont leurs tests dans `test_classer_x7_67.pl`. Correction faite avant toute
mesure sur le tirage 2.

**Conséquence déclarée des conjonctions insatisfiables (non modifiées, préinscrites).** Quand l'union des attentes ne
contient qu'une conjonction qu'aucun synset ne satisfait (`animate` ET `organization`, `concrete` ET `organization`),
tous les sens WordNet sont « incompatibles » (clé 2) et les sens sans synset (AAT, sens ouverts DBnary) « inconnus »
(clé 1) : **ces derniers passent devant tous les sens WordNet**. L'attente ne s'abstient pas. La revue compte 21 lemmes
anglais dont le sujet est dans ce cas (`control`, `detain`, `enforce`, `get out`, `pay`…) et 2 pour un `pp(to)`
(`count`, `matter`).

Remesure sur des occurrences neuves (tirage 2) : `SEL_TIRAGE2.md`.
