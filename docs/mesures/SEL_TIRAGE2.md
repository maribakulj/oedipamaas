# Jeu SEL, tirage 2 : épreuve de H1 et H2 (25/12)

> **Statut.** Données de **développement**. Les références sont des **jugements de modèle** (deux annotateurs agents et un
> arbitrage par l'orchestrateur), sans validation humaine ; des erreurs communes aux deux modèles sont possibles. Les
> résultats orientent le choix des politiques ; ils ne qualifient rien et ne modifient pas la production. Aucune donnée
> de qualification n'a été lue.

## 1. Ce qui était fixé

- Préinscription : `sel_principal_2412/tirage2/PREINSCRIPTION_HYPOTHESES.md`, avec les décisions de l'orchestrateur
  (SHA-256 `d3a1f7cc9592876d05191cf249558ac99786f99cae33a8863eb7927bb081a71d`, vérifié contre la copie du dossier du
  projet **avant** tout calcul). Les deux hypothèses ont été formées sur le tirage 1.
- **H1** : en français, (B2, Lesk) bat B2 ; retenue si ΔA@1 strict ≥ 3 points **et** borne inférieure de l'IC à 95 % > 0.
- **H2** : X7.7 corrigé, (sélection, B2) contre B2 sur les occurrences concernées, par langue ; arrêt si la couverture
  est < 10 % des occurrences de la langue ; succès si borne inférieure > 0 et Δ ≥ 5 points ; abandon si borne supérieure
  < 3 points.
- Famille de Holm : H1 fr, H2 fr, H2 en. Tout le reste est descriptif.
- Jeu : 368 occurrences françaises et 400 anglaises, textes disjoints de ceux du tirage 1.

**Fixé par l'implémenteur avant tout calcul, faute de détail dans la préinscription** (`PLAN_AVANT_CALCUL.json`, SHA-256
`a266ffec…`) :

- p bootstrap bilatérale : dual de l'intervalle percentile préinscrit, p = min(1, 2 × (1 + min(n≤0, n≥0)) / 10 001), sur
  les mêmes 10 000 rééchantillonnages par texte (graine 20261219) que les intervalles ;
- H2 lu en strict et en indulgent, « non tranché » si les verdicts divergent ;
- un verdict « retenue » ou « succès » dont la p de Holm serait ≥ 0,05 aurait été rendu « non tranché ».

Aucune de ces règles n'a joué de façon à départager un résultat.

## 2. Réalisation

- Dépôt au commit `297fc2d1`, arbre propre. Ce commit ajoute à l'amendement de X7.7 la correction demandée par sa revue
  (agent partagé au-delà de la première coordination), faite avant la mesure.
- Lesk : `preparer_contexte.pl tables` et le classeur de campagne de `x7_3_4`, paramètres inchangés. Les fichiers qui ne
  dépendent pas du jeu (lemmes des gloses et des définitions) sont identiques à l'octet à ceux de `x7_3_4`.
- Sélection : `classer_x7_67.pl` avec `--tables`. B2 et Lesk des deux classeurs sont identiques (38 030 couples).
- Évaluation : `evaluer_x7_34.py` et `evaluer_x7_67.py`, inchangés ; `decider.py` (campagne) n'ajoute que la p bootstrap,
  Holm et les verdicts, et vérifie que ses écarts et intervalles sont ceux de l'évaluateur.
- Rejeu des deux classements : mêmes octets.
- Référence : 272 désaccords sur les lignes de sens, dont 8 désaccords A/N arbitrés ; exclues X : 21 (fr), 27 (en).

## 3. Résultats décisifs

A@1 strict, sans poids, ex æquo comptés pour leur espérance ; écarts en points, IC à 95 % (bootstrap par texte).

| comparaison | population évaluée | B2 → politique | ΔA@1 [IC 95 %] | p | p (Holm) | verdict |
|---|---|---|---|---|---|---|
| **H1 fr** | 307 occurrences | 52,2 → 56,8 | **+4,6 [+1,7 ; +7,4]** | 0,0012 | 0,0036 | **retenue** |
| **H2 fr** | 4 concernées | 18,8 → 37,5 | +18,8 [0,0 ; +25,0] | 0,073 | 0,146 | **arrêt (couverture 1,6 %)** |
| **H2 en** | 35 concernées | 57,1 → 54,3 | −2,9 [−14,6 ; +10,0] | 0,83 | 0,83 | **ni succès ni abandon** |

- Couverture de la sélection : français 6 / 368 (**1,6 %**, sous le seuil de 10 %) ; anglais 42 / 400 (**10,5 %**, au
  seuil à deux occurrences près).
- H2 fr : l'écart porte sur 4 occurrences de 3 textes ; il n'a pas de portée.
- H2 en : la sélection n'est ni validée ni écartée par les seuils ; elle n'est pas retenue.
- Lecture indulgente : H1 fr +3,5 [+0,8 ; +6,3] (p de Holm 0,029) ; H2 fr +18,8 [0,0 ; +25,0] ; H2 en 0,0
  [−11,9 ; +13,9]. Les verdicts de H2 sont les mêmes.

## 4. Descriptif (ne décide rien)

### 4.1 Sensibilités de H1 et H2

| | ΔA@1 strict [IC 95 %] |
|---|---|
| H1 fr avec poids N_h/n_h | +5,7 [+1,2 ; +10,2] |
| **H1 fr, ex æquo départagés par le nœud K** | **+3,6 [−0,7 ; +7,7]** |
| H1 en | 0,0 [0,0 ; 0,0] (B2 n'a presque pas d'ex æquo : 1 tête changée sur 373) |
| H2 fr, toutes les occurrences | +0,2 [0,0 ; +0,6] |
| H2 en, toutes les occurrences | −0,3 [−1,6 ; +0,9] |
| H2 en, concernées, avec poids | −0,6 [−17,0 ; +18,6] |

- H1 fr : N@1 −2,7 [−5,2 ; −0,2] ; NDCG@3 +2,4 [+1,1 ; +3,7] ; 110 têtes changées sur 347.
- H2 en, occurrences concernées : N@1 −7,7 [−20,0 ; +2,5] ; 14 têtes changées sur 373.
- **Sensibilité au départage des ex æquo.** Le gain est établi en espérance sur les ordres compatibles, qui est la
  comparaison principale préinscrite. Si les deux bras sont départagés par le nœud K, l'écart vaut +3,6 [−0,7 ; +7,7] et
  l'intervalle contient 0. Cette même sensibilité donnait +3,7 [+0,3 ; +7,1] sur le tirage 1, et elle vaut +5,2
  [+1,4 ; +9,0] en lecture indulgente. Aucun de ces chiffres ne mesure le gain en production : par défaut, le noyau suit
  la politique `historique`, et sous B2 il départage par les hypothèses puis par l'appui.
- H1 fr par strate : noms +5,2 [+1,4 ; +8,9], verbes +2,4 [−3,3 ; +8,3], adjectifs +4,4 [−4,0 ; +13,0] ; 2-3 sens +1,9,
  4-9 sens +3,9, 10-60 sens +7,3 ; cartel ou notice +5,3 [+1,8 ; +8,7], description visuelle +1,6 [−1,4 ; +4,9].

### 4.2 Autres politiques sur le tirage 2 (contre B2, sans correction)

| politique | fr | en |
|---|---|---|
| (Lesk, B2), X7.4 | +0,2 [−5,2 ; +5,7] | −1,8 [−7,9 ; +4,3] |
| (domaines, B2), X7.3, occurrences à domaines différents | −8,1 [−14,6 ; −2,9] | −6,3 [−12,1 ; −0,9] |
| (cohérence, (Lesk, B2)), X7.6 | +0,2 [−5,2 ; +5,7] | −1,2 [−6,9 ; +4,4] |
| (rôles, B2) | −0,3 [−1,4 ; +0,8] | +0,3 [−1,2 ; +1,8] |

X7.6 (i), ensembles A qui se coupent : 100 % (fr, 20 paires), 92,3 % (en, 13 paires). Les verdicts antérieurs ne sont
pas rouverts.

### 4.3 Pourquoi la couverture de la sélection est faible

Diagnostic fait **après** la mesure, sans rien changer (`outils/entonnoir_couverture.pl`), sur les noms arguments d'un
verbe :

| | fr | en |
|---|---|---|
| noms (sur les occurrences) | 248 | 280 |
| arguments d'un verbe | 86 | 150 |
| une position au moins laissée libre | 39 | 60 |
| verbe sans classe VerbNet | 22 | 30 |
| préposition, non lue en français | 19 | — |
| position absente des cadres | — | 18 |
| **avec restriction attendue** | **6** | **42** |

La position libre, corrigée par l'amendement, est la première cause dans les deux langues.

### 4.4 Personnifications (`nr-`, cas consultés)

Avec la réalisation corrigée : pivot 11 / 17 pour B2 comme pour (sélection, B2) ; aucun des 25 mots de personnification
n'a de restriction attendue ; 10 têtes changées sur 396 noms, sans annotation de sens.

### 4.5 Conjonctions insatisfiables

Aucune occurrence du tirage 2 n'a pour seule attente une conjonction insatisfiable (`animate` ET `organization`,
`concrete` ET `organization`) : la conséquence déclarée dans `SEL_X7_6_X7_7.md` n'a pas joué ici.

## 5. Limites

1. Jugements de modèle, données de développement. Les désaccords M/X ne sont pas arbitrés (une marque X suffit à
   exclure).
2. H2 en repose sur 35 occurrences : l'intervalle (environ ±12 points) ne permet de voir ni un gain de 5 points ni une
   perte comparable.
3. Français : 368 occurrences au lieu de 400, répartition par classe d'ambiguïté différente de celle du tirage 1 ; il ne
   reste aucun texte français neuf pour un troisième tirage dans la part SEL actuelle.
4. Poids N_h/n_h approchés.
5. La correction de la coordination et la mesure sont du même agent. Une revue indépendante a ensuite été faite
   (archivée dans `revues_2412/sel_tirage2/`) : aucun point bloquant ni majeur, et H1 fr est recalculé à l'identique
   (+4,56 [+1,70 ; +7,34]). Le nouveau test ne couvre ni trois verbes dans une même coordination ni le passif réduit.
6. Le critère d'arrêt `nr-` de H2 a été retiré du verdict par une décision de l'orchestrateur prise avant
   l'annotation (préinscription, section des décisions) : les cas `nr-` étaient déjà consultés. La disjonction avec
   le jeu de qualification n'a pas été vérifiée par l'auteur du tirage. Elle repose sur le partage des parts du 23/12.
6. `decider.py` a échoué à sa première exécution (nom de clé) avant d'écrire ou d'afficher un résultat ; corrigé sur ces
   deux seules lignes (`outils/decider.avant_correction.py` conservé). Aucune règle, aucun paramètre n'a changé.
7. Mesures hors moteur, sur la projection par occurrence.

## 6. Fichiers

Données (hors dépôt, privées : textes tiers) : `/home/user/donnees/sel_principal_2412/tirage2/mesure/` : plan
(`PLAN_AVANT_CALCUL.json`), `jeu/`, `tables/`, `sorties_x7_34/`, `sorties_x7_67/`, `x7_34/` et `x7_67/`
(`RESULTATS.md`, `resultats.json`), `decisions/decisions.json`, `nr/`, `outils/`. Archive :
`/mnt/project-files/sel_principal_2412/sel_principal_2412_tirage2_mesure.tar.xz`.
