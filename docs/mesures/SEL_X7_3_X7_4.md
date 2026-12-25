# Mesures X7.3 (domaines) et X7.4 (Lesk étendu) sur le jeu SEL principal (24/12)

> **Statut.** Données de **développement** : les références sont des jugements de deux annotateurs **modèles**, sans
> validation humaine. Les chiffres orientent le choix des politiques ; ils ne qualifient rien et ne modifient pas la
> production. Aucune donnée de qualification n'a été lue.

## 1. Objet

Deux politiques contextuelles de classement des sens sont implémentées en Prolog et mesurées contre B2 (rang de
traduction cumulé) et B0 (aucun classement, tous les sens ex æquo) :

- **X7.4, Lesk étendu** (`oedipamaas/socle/contexte_lesk.pl`) ;
- **X7.3, affinité de domaine** (`oedipamaas/socle/contexte_domaines.pl`).

Les deux **classent** : aucun candidat n'est retiré (`PRINCIPES_INTERPRETATION.md`, § 3.2). La composition avec B2 est un
départage lexicographique (`oedipamaas/socle/contexte_classement.pl`, `composer/3`).

**Elles ne sont pas branchées sur le moteur.** L'interface de politique (`POLITIQUE_PREFERENCE.md`, § 4) ne transmet
aujourd'hui que `ctx(LT, LQ)` à `cle_candidat/4` : une politique à contexte de phrase ou de document demande une nouvelle
version de l'interface (§ 4.4), donc une modification de `satisfaction.pl` (noyau) et du registre de production, qui est
figé et testé. Ces modules sont donc purs, sans appelant dans le moteur, et la mesure passe par un outil hors dépôt qui
reprend la clé de B2 déjà calculée pour le jeu. Le test statique de `tests/plunit/test_preference_spec.pl` est inchangé
et passe.

## 2. Définitions

### 2.1 Contexte

Analyse : UDPipe 1.4.0 avec les modèles UD 2.5 `english-ewt` et `french-gsd`, comme au tirage du jeu. **Mots pleins** :
UPOS `NOUN`, `PROPN`, `VERB`, `ADJ` ou `ADV`, lemme en minuscules, au moins une lettre. Le contexte d'une occurrence est
double : les lemmes de la **phrase** qui contient le mot marqué, puis ceux du **texte** entier. Le lemme cible est retiré
du contexte et des signatures.

### 2.2 Lesk étendu

La **signature** d'un sens est l'ensemble des lemmes de sa base et des bases de ses **voisins** (toutes les cibles d'un
pointeur WordNet 3.0 du synset, à distance 1). La base dépend de la langue :

| sens | base |
|---|---|
| anglais, synset | la glose WordNet (définition et exemples) |
| français, synset | les définitions DBnary **liées au sens** si elles existent ; sinon la glose anglaise du synset et les lemmes français WOLF |
| sens ouvert DBnary (sans synset) | la définition de son acception, sans voisins |
| AAT et autres sens sans synset | signature vide, score nul |

**Liaison d'une définition DBnary à un synset** (choix d'implémentation, à relire) : K n'aligne que des *entrées* DBnary
sur des synsets. On prend les traductions qui fondent l'alignement, puis les *sens* DBnary auxquels
`fr_dbnary_enhancement` rattache ces traductions, et leurs `skos:definition`. Pour le candidat, seules comptent les
entrées dont le libellé est le lemme ; pour un voisin, toute entrée alignée.

**Score** : somme des idf des lemmes distincts communs au contexte et à la signature. `idf = arrondi(10^6 ×
ln((N+1)/(df+1)))`, avec N les gloses WordNet (anglais) ou les définitions de `fr_dbnary_ontolex` (français). **Clé** :
score de phrase décroissant, puis score de texte décroissant. La longueur de la signature n'est pas normalisée.

### 2.3 Domaines

Les domaines d'un synset sont les cibles de ses pointeurs `;c` (WordNet 3.0), directes, sans héritage. **WordNet
Domains n'est pas disponible localement ; rien n'a été téléchargé.** Le **profil** d'un texte : chaque occurrence de mot
plein, hors lemme cible, répartit un poids de 1 à parts égales entre les synsets WordNet que K lui donne, et chaque part
va à chaque domaine du synset. Le **score** d'un candidat est la somme, sur ses domaines, des poids du profil (rationnels
exacts). Clé : score décroissant.

### 2.4 Compositions, ex æquo, référence, métriques

- Compositions : (politique, B2) en **principal**, (B2, politique) en secondaire, et la politique seule.
- Ex æquo : espérance sur tous les ordres compatibles ; en sensibilité, départage par l'ordre du nœud K, comme le noyau.
- Référence : les occurrences marquées X sont exclues ; les désaccords A/N sont remplacés par l'arbitrage ; les autres
  sont gardés. **Stricte** : A des deux. **Indulgente** : chacun dit A ou P. N@1 : N des deux (en sensibilité, d'au moins
  un). NDCG@3 : gains moyens des deux annotateurs (A = 2, P = 1, N = I = 0).
- Dénominateurs : A@1 strict sur les occurrences à au moins un sens A strict ; indulgent et NDCG@3 à au moins un sens
  indulgent ; N@1 sur toutes ; en parallèle A@1 sur toutes (les M comptent comme échecs).
- Intervalles : bootstrap apparié par texte, 10 000 tirages, graine 20261219. Test : McNemar exact sur les comparaisons
  principales, correction de Holm.
- Évaluateur : `outils/sel/evaluer_x7_34.py`, en Python pour rester indépendant du moteur et des politiques (étude,
  § 2.8). `evaluer_x7_1.py` ne convient pas à ce jeu (autre format, politiques figées, ni NDCG ni poids).

## 3. Préinscription

`PREINSCRIPTION.json` (SHA-256 `10ba8ace0ef66b3236c981f513902c378f4a4064697112b43efaafc65292d578`), écrite le 24/12 avant
tout calcul de ces politiques et avant toute jointure avec les étiquettes. Elle fixe les définitions du § 2, les quatre
comparaisons principales et les critères d'arrêt du tableau X7. Ce qui avait déjà été vu y est déclaré : le diagnostic
X7.1 sur les pilotes, les premières lignes des feuilles d'un annotateur (tronquées avant l'étiquette) et le fichier
d'arbitrage (4 lignes).

**Critères d'arrêt** (sans poids, lectures stricte et indulgente ; si elles divergent, verdict « non tranché ») :

- **X7.4** : arrêt si ΔA@1 de (Lesk, B2) contre B2 est inférieur à 0,03 dans les deux langues. Le tableau X7 ajoute
  « ou si sensible au masquage des gloses (R-gloses) ».
- **X7.3** : arrêt, par langue, si ΔA@1 de (domaines, B2) contre B2 est nul ou négatif sur les occurrences dont les
  candidats n'ont pas tous les mêmes domaines.

**Amendements après la préinscription :** aucun paramètre n'a été changé. Des erreurs d'exécution des outils (lecture du
lemme de l'occurrence, arité d'un appel) et le délai de lemmatisation (passée en quatre lots parallèles, sortie
identique) ont été corrigés avant toute jointure avec les étiquettes. Aucune de ces corrections ne change une
définition.

## 4. Couverture des ressources

| | fr | en |
|---|---|---|
| occurrences (dont exclues X) | 400 (18) | 400 (31) |
| occurrences sans sens A strict / sans sens A ou P | 31 / 20 | 25 / 9 |
| occurrences dont les deux annotateurs disent que le bon sens manque (M) | 21 | 12 |
| occurrences dont les candidats ont des domaines différents | 100 | 118 |
| … dont au moins deux ensembles non vides distincts | 45 | 47 |
| politique seule en abstention complète (Lesk ; domaines) | 21,5 % ; 90,1 % | 5,4 % ; 90,8 % |

- **Bases des signatures**, pour les couples (lemme, sens) du jeu : en, 2 072 gloses WordNet et 76 sens sans glose ; fr,
  1 153 définitions DBnary liées au synset, 1 354 replis sur la glose anglaise et WOLF, 993 sens ouverts DBnary avec leur
  définition, 79 sens sans glose. Pour les synsets français, la définition DBnary n'est liée que dans **46 %** des cas ;
  le reste compare un contexte français à une base surtout anglaise.
- **Domaines `;c`** : **259 des 3 775 synsets** candidats en ont un (7 %). La politique s'abstient presque toujours.
- Aucune des 800 occurrences n'a un lemme différent de celui de l'analyse à sa position (contrôle du tirage).
- Accord des annotateurs : 195 sens et 9 lignes M en désaccord, dont 4 A/N arbitrés (tous P).

## 5. Résultats

Valeurs en %, écarts en points, intervalle à 95 %. Sans poids, sauf mention. Tables complètes (toutes les politiques,
B0, strates, poids) : `sorties/mesure/RESULTATS.md` et `resultats.json` (§ 8).

### 5.1 Comparaisons principales (préinscrites), contre B2

| | B2 (A@1 strict) | politique | ΔA@1 strict | ΔA@1 indulgent | ΔN@1 | ΔNDCG@3 | ΔA@1 strict avec poids |
|---|---|---|---|---|---|---|---|
| X7.4 fr, (Lesk, B2) | 54,9 | 54,5 | −0,4 [−4,7 ; +4,0] | −3,2 [−8,1 ; +1,7] | +3,4 [−1,4 ; +8,2] | −1,0 [−3,2 ; +1,3] | +3,0 [−2,7 ; +8,9] |
| X7.4 en, (Lesk, B2) | 58,1 | 50,3 | **−7,8 [−14,0 ; −1,8]** | −5,3 [−11,1 ; +0,5] | +6,0 [+0,8 ; +11,3] | −4,6 [−8,1 ; −1,2] | −8,5 [−14,7 ; −2,1] |
| X7.3 fr, (domaines, B2), domaines différents (93) | 28,9 | 18,6 | **−10,3 [−16,9 ; −5,1]** | −11,1 [−17,8 ; −5,7] | +12,2 [+6,3 ; +18,6] | −4,6 [−7,9 ; −1,5] | −7,7 [−11,9 ; −4,0] |
| X7.3 en, (domaines, B2), domaines différents (109) | 45,9 | 34,9 | **−11,0 [−17,7 ; −5,2]** | −11,4 [−17,8 ; −5,7] | +12,7 [+6,6 ; +19,5] | −4,9 [−7,6 ; −2,4] | −11,5 [−21,4 ; −3,5] |

McNemar exact (A@1 strict, départage par le nœud), corrigé par Holm : X7.4 fr, 37 gagnées pour 39 perdues, p = 0,91 ;
X7.4 en, 45 pour 72, p = 0,03 ; X7.3 fr et en, 0 gagnée pour 12 perdues chacune, p = 0,002.

### 5.2 Lignes de base et autres compositions

| A@1 strict | B0 | B2 | B3 (ordre du nœud) | Lesk seul | (Lesk, B2) | (B2, Lesk) | domaines seuls | (domaines, B2) | (B2, domaines) |
|---|---|---|---|---|---|---|---|---|---|
| fr | 34,3 | 54,9 | 41,6 | 48,6 | 54,5 | 58,9 | 33,5 | 52,1 | 54,7 |
| en | 27,2 | 58,1 | 30,2 | 48,0 | 50,3 | 58,1 | 26,2 | 54,7 | 58,1 |

- **Lesk seul** fait nettement mieux que B0 (+14,3 fr ; +20,7 en) et reste sous B2 (−6,3 [−10,8 ; −1,7] fr ;
  −10,2 [−16,9 ; −3,7] en).
- **(B2, Lesk), composition secondaire** : fr +4,1 [+1,7 ; +6,4] strict, +4,4 [+1,8 ; +7,0] indulgent, N@1 −4,0, NDCG@3
  +2,4 ; avec poids +6,8 [+3,4 ; +9,9]. Il reste +3,7 [+0,3 ; +7,1] contre B2 départagé par le nœud. En anglais, **aucun
  effet** : B2 n'y laisse presque pas d'ex æquo. Ce n'est pas une comparaison principale : elle n'entre ni dans Holm ni
  dans le critère d'arrêt, et ne doit pas servir à renverser le verdict. C'est une hypothèse à tester, pas un résultat
  établi.
- **Domaines seuls** : au niveau de B0 (−0,8 fr, −1,0 en). Quand la politique s'exprime (environ 10 % des occurrences),
  son A@1 sélectif est de 5,7 % (fr) et 3,2 % (en) : elle préfère alors presque toujours un mauvais sens.

### 5.3 Catégories, classes, genre (ΔA@1 strict de (Lesk, B2) contre B2)

| | noms | verbes | adjectifs | 2-3 sens | 4-9 | 10-60 |
|---|---|---|---|---|---|---|
| fr | +2,6 [−2,7 ; +8,1] | −6,0 [−16,5 ; +3,7] | −12,8 [−31,9 ; +4,3] | −3,1 [−10,4 ; +4,8] | −3,8 [−10,3 ; +3,3] | +5,2 [−1,8 ; +12,6] |
| en | −4,9 [−12,2 ; +2,6] | −14,5 [−26,7 ; −2,8] | −15,6 [−34,3 ; +3,4] | −3,4 [−12,4 ; +5,2] | −4,3 [−14,7 ; +7,0] | −16,1 [−27,5 ; −4,6] |

(domaines, B2) n'améliore aucune catégorie, classe, genre ni source. Ces strates sont descriptives, sans correction.

### 5.4 R-gloses

Le contrôle du § 4.3 (cacher les gloses aux **annotateurs** sur un sous-échantillon) **n'a pas été fait** : il demande une
nouvelle annotation. Les feuilles aveugles à gloses masquées du sous-échantillon préinscrit (20 % par langue, 160
occurrences) sont prêtes dans `r_gloses/`. Les lemmes des synsets y restent visibles. L'indicateur de substitution (Lesk
sans la base propre du candidat) ne change pas la conclusion : (cette variante, B2) contre B2 donne +0,4 [−3,7 ; +4,4] en
français et −5,2 [−11,0 ; +0,6] en anglais. **Ce n'est pas le contrôle du § 4.3** : il porte sur la politique, pas sur le
biais des annotateurs.

## 6. Verdicts (critères préinscrits)

- **X7.4 : arrêt**, en lecture stricte comme indulgente : (Lesk, B2) n'atteint +3 points dans aucune des deux langues.
  En anglais, l'écart est négatif. La condition R-gloses du tableau X7 devient sans objet pour ce verdict. Au sens du
  § 4.7 : pas de succès ; abandon (borne haute < +3) en anglais strict et indulgent et en français indulgent, pas en
  français strict (+4,0).
  Avec les poids, le français strict vaut +2,996 points, juste sous le seuil ; le critère préinscrit est sans poids.
- **X7.3 (pointeurs `;c`) : arrêt** dans les deux langues et les deux lectures : la politique **dégrade** les occurrences
  qu'elle devait aider. Cela ne juge pas WordNet Domains ni les domaines iconographiques, non mesurés.

La suite (garder (B2, Lesk) comme hypothèse pour X7.9, essayer une autre ressource de domaines) revient à
l'orchestrateur.

## 7. Limites et ce qui n'est pas mesuré

1. Références : jugements de modèles, sur des données de développement ; première consultation de ce jeu par cet
   implémenteur.
2. **Lesk** : pas de liste de mots vides (« have », « être » comptent), pas de normalisation par la longueur (les synsets
   à nombreux voisins sont favorisés), base française souvent anglaise, liaison DBnary-sens par les traductions.
3. **Domaines** : un poids non nul suffit à faire passer un sens spécialisé devant le sens courant, sans seuil. Héritage
   des domaines et WordNet Domains non essayés.
4. Les préférences sont mesurées **hors moteur**, sur la projection par occurrence (pas de preuve ni d'interaction entre
   atomes), comme X7.1.
5. Les mesures sur les super-sens (étude, § 4.4) et la calibration ne sont pas produites. K ne relie pas une acception
   DBnary à un synset (le vote est celui de l'entrée).
6. Les poids N_h/n_h sont approchés.
7. Les tests plunit et pytest ont été écrits par l'implémenteur ; une revue indépendante reste due.

**Tests au 25/12.** Les 42 tests plunit des politiques, les 13 tests de l'évaluateur et le test statique de
`test_preference_spec.pl` passent. Dans la suite complète (`OEDIPAMAAS_K_SAUTER=1`), 31 cas de cinq fichiers plunit
échouent sur la branche comme sur `main` (`4624beac`), à l'identique : des données absentes du conteneur (liste C24,
index d'autres campagnes). Ceux qui demandent la base passent avec une copie de `base_ref_2412b` reconstruite ; la base
locale par défaut n'a pas les index attendus.

## 8. Fichiers et reproduction

Code : `oedipamaas/socle/contexte_{classement,lesk,domaines}.pl`, `outils/sel/{ressources_contexte,preparer_contexte}.pl`,
`outils/sel/evaluer_x7_34.py`, tests `tests/plunit/test_contexte_politiques.pl` et `tests/sel/test_evaluer_x7_34.py`.

Données (hors dépôt), sous `/home/user/donnees/sel_principal_2412/x7_3_4/` : `PREINSCRIPTION.json`, `outils/`
(configuration, `classer_contexte.pl`), `tables/`, `sorties/` (classements, `mesure/`), `r_gloses/`. Archive dans
`/mnt/project-files/sel_principal_2412/`, privée (textes tiers).

```
swipl --stack-limit=6g outils/sel/preparer_contexte.pl extraire CONFIG TABLES
swipl --stack-limit=6g outils/sel/preparer_contexte.pl tables   CONFIG TABLES
swipl x7_3_4/outils/classer_contexte.pl --depot=DEPOT --jeu=JEU --tables=TABLES --sortie=SORTIES
python3 outils/sel/evaluer_x7_34.py mesurer --annotations JEU/annotations --arbitrage JEU/annotations/arbitrage/arbitrage_AN.tsv \
  --classements SORTIES/classements.tsv --infos SORTIES/occurrences.tsv --occurrences JEU/cle/sel_occurrences.tsv \
  --noeuds JEU/cle/sel_noeuds.tsv --sortie SORTIES/mesure
```

K utilisé : E11 de développement (le même que les candidats du jeu). WordNet 3.0, WOLF (OMW 1.4), DBnary
`fr_dbnary_ontolex` et `_enhancement`, UDPipe et ses deux modèles : sommes dans `x7_3_4/SHA256_ENTREES`.

## Revue indépendante et réserves (25/12)

Une revue de code ne trouve aucun point bloquant (rapport archivé dans `revues_2412/sel_x7_34/`). Les classements et
les résultats ont été rejoués et sont identiques à l'octet. Deux points majeurs ressortent.

- **Tests.** Huit règles de la spécification n'étaient gardées par aucun test. Elles le sont depuis le commit
  09c7ec7b : chaque mutation est tuée. Les tests ont été écrits par un autre agent que l'implémenteur.
- **Ordre de composition.** Le verdict « X7.4 : arrêt » porte sur la composition préinscrite (Lesk, B2), pas sur Lesk
  comme signal. Avec la composition (B2, Lesk), où Lesk ne départage que les ex æquo du rang de traduction, le
  français gagne +4,1 points (IC [+1,7 ; +6,4]) en lecture stricte. Cette observation a été faite **après** la
  mesure, sur ces mêmes données : le verdict préinscrit reste valable, et la composition (B2, Lesk) n'est qu'une
  **hypothèse**. Elle est préinscrite pour être éprouvée sur des occurrences neuves du jeu de développement, tirées dans
  des textes SEL non encore employés, avant tout usage (X7.9).

D'autres mesures étaient préinscrites ou annoncées et n'ont pas été produites : l'ablation sur le sous-échantillon
R-gloses (feuilles masquées prêtes, annotation à faire), A@1 sur toutes les occurrences, les strates de genre et de
source. Aucune ne change un verdict. La suite complète donne 42 échecs, et non 31 : ce sont les mêmes sur `main`, faute
de données dans le conteneur.
