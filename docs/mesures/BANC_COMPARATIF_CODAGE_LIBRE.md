# Banc comparatif du codage libre : Oedipamaas et des approches simples (protocole, version 0.2)

Document de l'orchestrateur, du 20/12. **Aucune mesure n'est faite ici.** Le protocole, les courbes à produire et les
critères de qualification sont écrits **avant** toute exécution des lignes de base, tout tirage et toute annotation. Ils
ne se modifieront pas d'après les résultats. Un écart de mise en œuvre sera consigné au journal de la campagne, avec sa
raison, sans effacer cette version.

**Version 0.2 (20/12, soir), avant toute mesure.** Recentrage de la propriétaire du 20/12 (message « Recentrage
scientifique et nouvelle politique d'intégration », § 1 à 3) : Oedipamaas ne concurrence pas les modèles neuronaux sur
la classification de textes ; les comparaisons servent à **isoler l'apport du raisonnement**, et les comparaisons
lexicales simples sont les comparaisons principales ; le codage direct par LLM est facultatif et secondaire, sans chantier
coûteux (il sort du programme, § 2.6) ; R7 n'est plus une condition de qualification (§ 7.2) ; les performances
computationnelles du moteur se mesurent pour elles-mêmes (§ 4.8). La version 0.1 reste lisible dans l'historique de la
branche ; aucune mesure n'avait été faite.

Demande de la propriétaire : message du 20/12, § 10 (inscrit au registre, section XIV, par le fil d'intégration ; ce
document n'y ajoute rien). Cadre repris : § 1 (les cinq fidélités à distinguer), § 5 (intervalles non dégénérés, gains
par abstention et par correction, ensemble commun de textes complets, rappel de bout en bout et attribution des
omissions), § 7 (contre-annotation humaine), § 8 (SEL.Q2 : comparaisons neuronales en évaluation hors ligne seulement,
sans dépendance du moteur ni référence de vérité ; SEL.Q8 : le mot « plausibilité » réservé) et § 11 (reproductibilité).
Antécédents : `docs/QUALIFICATION_SEMANTIQUE.md` § 5 (les baselines sont des comparaisons, jamais des composants),
`docs/PLAN_V1.md` § 3 et § 4 (ligne de base BM25, cibles D21), campagne c5 (`CAMPAGNE_C5_1912.md` et `_RESULTATS.md`,
PR #67).

Pièces jointes : `ETUDE_LIGNES_DE_BASE_2012.md` (licences des composants et travaux antérieurs, vérifiés sur sources
primaires le 20/12) ; profil des familles de la campagne c5 (§ 6.2, fichiers hors dépôt, § 10).

## 0. Ce que le banc doit établir, et ce qu'il ne doit pas faire

**L'objet.** Le projet est la formalisation des définitions d'Iconclass, leur interprétation logique et la détermination
des conditions sous lesquelles un texte les satisfait. La valeur attendue du moteur est le caractère explicite,
inspectable, reproductible et modifiable de ses connaissances et de ses raisonnements, son abstention, et des annotations
justifiées à faible coût de calcul, sans GPU. Le banc **n'est pas une compétition de performances brutes** : il mesure ce
que le raisonnement ajoute à un appui lexical sans raisonnement, et ce que coûte, en calcul, une annotation justifiée.

**Les questions**, dans l'ordre de leur importance pour la production de données d'entraînement :

- **Q1 (apport du raisonnement à couverture égale).** À nombre égal de codes émis par texte, Oedipamaas est-il plus précis
  qu'un appui lexical sans raisonnement (L0, L1) ? À précision égale, produit-il plus de codes justes ?
- **Q2 (valeur de la qualification).** Les statuts, les usages et les filtres du moteur séparent-ils les codes justes des
  faux mieux qu'un score de similarité ? Autrement dit : le moteur sait-il quand il a raison ?
- **Q3 (sûreté).** Sur les négations, les absences, les variantes et les textes négatifs, combien de codes faux chaque
  système émet-il ?
- **Q4 (traçabilité).** Parmi les codes justes, quelle part repose sur une preuve qui donne **la bonne raison** ?
- **Q5 (familles).** Dans quelles familles de notations le moteur a-t-il, ou peut-il atteindre, une précision, un volume
  et un coût compatibles avec la production de données d'entraînement ?
- **Q6 (omissions).** Quels codes justes le moteur manque-t-il, et à quelle étape (compilation, K, lecteur, noyau,
  sélection) ?
- **Q7 (coût de calcul).** Combien coûte, en temps CPU, en mémoire et en débit, une annotation justifiée, puis une
  annotation exploitable, et quelle part de ce coût revient à la compilation, au lecteur, au noyau et à la sélection ?

**Les interdits :**

- Aucune ligne de base ne devient une dépendance du moteur, un générateur obligatoire de candidats, ni une référence de
  vérité. Un composant externe ne sert qu'à mesurer.
- Aucun réglage du moteur, de K, des lignes de base ou des seuils sur les textes annotés du banc. Les paramètres des lignes
  de base sont fixés au § 2, ou réglés sur une partition de réglage séparée (§ 3.3).
- Aucune référence scellée ni le jeu indépendant ne sont ouverts (`docs/ORGANISATION_AGENTS.md`, § 3). Ce banc est un
  banc de **développement**. La qualification renforcée (§ 7) se mesure plus tard, sur un jeu indépendant, une seule fois.
- Le résultat d'une ligne de base sur une famille est **un signal sur la représentation de cette famille**, non une raison
  d'adopter la ligne de base (`QUALIFICATION_SEMANTIQUE.md`, § 5). Le banc mesure ce que le raisonnement formel apporte ;
  il ne cherche pas un remplaçant. **Une famille fiable ne devient pas invalide parce qu'un autre système fait mieux**
  (§ 7.2).

**Les cinq fidélités du § 1.** Le banc mesure directement la **pertinence empirique** des codes (juste ou faux, pour
tous les systèmes) et leur **exploitabilité** pour l'entraînement (§ 7). Les trois autres fidélités ne valent que pour le
moteur ; elles servent à **attribuer** ses erreurs et ses omissions (§ 4.7) : fidélité de la compilation au libellé et à
la notation contextualisée (étape compilation), fidélité de la représentation du texte (étape lecteur), validité formelle
de la conclusion (étape noyau, qui n'est pas mise en cause par un code faux si les prémisses sont fausses). Un code juste
pour une mauvaise raison est compté juste en pertinence et signalé en traçabilité (Q4).

## 1. Les textes

### 1.1 Deux corpus

| corpus | contenu | rôle | effectif visé |
|---|---|---|---|
| **T-c5** | périmètre comparable de c5 : 292 textes français, 100 textes anglais indéterminés | continuité avec c5 et le 14/12 ; réemploi des 334 jugements de c5 | tous |
| **T-réel** | descriptions réelles tirées du réservoir de `sel_jeu` (Joconde, Art Institute of Chicago, Cleveland), complétées par les descriptions visuelles comparables que le fil de sélection contextuelle ajoutera (SEL.Q4) | proche de la production ; genres documentaires | 150 par langue |

- **Disjonction.** T-réel est tiré **après** les tirages du pilote et du jeu SEL, dans le reste du réservoir, pour que les
  deux campagnes ne partagent aucun texte. Les 729 quasi-doublons internes du réservoir sont retirés avant le tirage.
  La disjonction avec les bancs de qualification passe par la liste d'empreintes normalisées produite par l'agent isolé du
  côté qualification (SEL.Q4). **Tant que cette liste n'existe pas, T-réel n'est pas tiré** ; T-c5 avance seul.
- **Strates de T-réel** : langue × genre (notice ou cartel ; description visuelle ; texte savant si le réservoir en a)
  × source. Graine publique **20261220**. Le genre reste confondu avec la source tant que le réservoir n'a pas de
  descriptions visuelles comparables dans les deux langues ; c'est une limite déclarée, non corrigée par pondération.
- **Licences des textes.** Les textes restent hors des branches publiques ; Joconde est traité comme partiellement soumis au
  droit d'auteur (`PREPARATIONS_1912.md`). Aucun texte n'est transmis à un service extérieur (§ 2.6).

### 1.2 L'ensemble commun

Les systèmes sont comparés **sur les seuls textes dont l'exécution est complète pour tous** (§ 5 de la demande). Un texte
interrompu par le délai du moteur (300 s, comme c5) ou en erreur dans un système est exclu de l'ensemble commun et
compté ; ses résultats partiels sont gardés à part. Pour isoler l'effet du délai, le moteur est exécuté **deux fois** sur
T-c5 et T-réel : délai de 300 s et délai long (3 600 s). Les textes qui finissent seulement sous délai long forment la
strate « délai », rapportée séparément.

## 2. Les systèmes comparés

Tous les systèmes rendent le même format : une ligne JSONL par (texte, notation) avec `systeme`, `version`, `score`
(réel, plus grand = plus sûr), `rang` dans le texte, et pour le moteur ses champs de statut et d'usage. Un même univers de
notations est imposé (§ 2.7).

**Comparaisons principales et secondaires.** Les comparaisons principales opposent le moteur aux approches lexicales sans
raisonnement, L0 et L1, et aux hybrides construits sur L1 : elles isolent l'apport du raisonnement à appui lexical
comparable. L2 et L3 (recherche dense, reclasseur) sont **secondaires et facultatives** : exécutées si le lot 2 est fait,
rapportées en analyse descriptive, hors des comparaisons préinscrites. L4 sort du programme.

### 2.1 O : Oedipamaas

- État figé : le commit de `main` au moment du lancement, avec le K `iconclass_04_aat202612` (empreinte consignée), sa base
  et ses ressources, comme dans c5. Calcul intégral : toutes les vues restent disponibles (§ 5 de la demande).
- **Vues** (filtres de lecture, rien n'est retiré de K) : O-tout ; O-c (vue (c), appui lexical direct) ; O-rang (première
  preuve de rang 1 sous `rang_traduction_cumule`) ; O-exploitable (codes exploitables, vide dans c5) ; O-établie (sans
  hypothèse).
- **Score ordinal du moteur**, fixé ici, pour tracer une courbe et non un point. Niveaux, du plus sûr au moins sûr :
  1. exploitable ;
  2. vue (c) **et** première preuve de rang 1 ;
  3. vue (c) ;
  4. première preuve de rang 1 ;
  5. établie sans hypothèse ;
  6. le reste.

  Dans un niveau : moins d'hypothèses d'abord, puis plus de preuves, puis la notation (ordre lexicographique, pour un
  départage déterministe). Ce score n'est **pas** une politique : il ne sert qu'à décrire la courbe du moteur. Une autre
  échelle pourra être évaluée sur un banc suivant, non choisie d'après celui-ci.

### 2.2 L0 : appui lexical direct, sans raisonnement

Une notation est proposée quand un lemme de contenu du texte est égal au lemme d'un mot-clé Iconclass de la notation, ou au
noyau nominal de son libellé, dans la langue du texte. Même lemmatiseur que le moteur (UDPipe, mêmes modèles), pour que
l'écart avec O ne tienne pas à l'analyse. Score : somme des IDF des lemmes appariés (IDF calculé sur les libellés et
mots-clés de l'univers, § 2.7). Pas de WordNet, pas de hiérarchie, pas de négation. **L0 mesure ce que donne l'appui
lexical seul**, ce qui situe la vue (c) du moteur.

### 2.3 L1 : BM25

Documents : une notation = son libellé et ses mots-clés dans la langue du texte (L1a) ; plus les libellés de ses ancêtres
(L1b). Requête : le texte entier, lemmatisé comme en L0, sans mots vides. Paramètres fixés : k1 = 1,2, b = 0,75
(Robertson et Zaragoza 2009). Une notation sans libellé dans la langue du texte reçoit son libellé anglais (consigné).
La ligne de base historique de la version 0.2 (`PLAN_V1.md`, § 5) n'est pas reprise telle quelle : elle restreignait au
sujet de la description et dépendait du socle remplacé.

### 2.4 L2 : recherche dense

Similarité cosinus entre le texte et la notation (libellé avec le chemin de ses ancêtres, dans la langue du texte).
Modèle principal : **multilingual-e5-large** (MIT) ; analyse de sensibilité : **BGE-M3** (MIT). Préfixes d'usage du
modèle (`query:` / `passage:` pour E5). Révision exacte des poids (empreinte du dépôt du modèle) consignée. Exécution CPU.
Pourquoi ces deux : licence permissive vérifiée, français et anglais, usage documenté en recherche
(`ETUDE_LIGNES_DE_BASE_2012.md`, § 1). **Secondaire et facultative.**

### 2.5 L3 : classement contextuel

Les 100 premières notations de L1b et de L2 fusionnées par rang réciproque (RRF, k = 60), puis reclassées par un
reclasseur croisé multilingue : **bge-reranker-v2-m3** (Apache 2.0). Le texte entier est le contexte. **Secondaire et facultative** : L3 situe le
moteur par rapport à un classement neuronal, sans entrer dans les comparaisons préinscrites ni dans les critères.

### 2.6 L4 : codage direct par LLM (hors programme)

La comparaison avec un LLM est facultative et secondaire ; aucun chantier spécifique n'est engagé (recentrage du 20/12,
§ 2). Si elle se fait un jour, ce sera un LLM local à poids ouverts sous licence permissive, en évaluation seulement,
jamais par un service distant qui ferait sortir des textes sous droits. Deux risques restent déclarés pour ce cas : la
possible indulgence des annotateurs agents envers des codes produits par un LLM (§ 3.5), et la tentation d'en faire une
compétition, que l'objet du banc exclut (§ 0). Licences des modèles candidats : `ETUDE_LIGNES_DE_BASE_2012.md`, § 3.

### 2.7 Les hybrides, qui isolent l'apport du raisonnement

| hybride | définition | ce qu'il isole |
|---|---|---|
| H1 | les codes de L1b, restreints à ceux que le moteur conclut (O-tout) | le moteur comme filtre d'admissibilité : à classement lexical égal, que retire le raisonnement ? |
| H2 | les codes de O-tout, ordonnés par le score de L1b | le classement : la surgénération du moteur se corrige-t-elle par un simple classement lexical ? |
| H3 | les codes de L1b, restreints aux notations que K sait compiler | la couverture de la compilation, sans le raisonnement par texte |

Si le lot 2 est fait, les mêmes hybrides sont recalculés sur L3, en analyse secondaire.

**L'univers des notations.** Deux univers, rapportés tous les deux :
- **U-K** : les notations pour lesquelles K a une requête compilée. Toutes les comparaisons de Q1 à Q4 se font dans U-K,
  pour que l'écart ne tienne pas à la couverture de la compilation.
- **U-tout** : toutes les notations Iconclass de la version des données employée, sauf les clés (`+`) et les notations à
  texte libre entre parenthèses, que seules les lignes de base pourraient proposer sans contrôle. Les codes de U-tout hors
  U-K sont des **omissions de compilation** du moteur (§ 4.7).

## 3. La référence

### 3.1 Unité, consigne, réponses

L'unité est le couple (texte, notation), comme dans c5. La consigne est celle du 14/12 reprise par c5 (`PROTOCOLE.md`,
« Question et réponses ») : `juste`, `fausse`, `indecidable`, avec la spécificité (`adequate`, `trop_generale`). Les
points de protocole de c5 non tranchés (frontière fausse/indécidable, implicature, portée de `trop_generale`) sont
appliqués comme dans c5 et l'analyse de sensibilité est refaite. Un couple déjà jugé dans c5 (même texte, même notation)
reprend son jugement adjugé, marqué comme réemploi.

### 3.2 La mise en commun (pool) et le tirage

Pour chaque texte, le pool est l'union, sur les systèmes, des notations de rang 1 à 10, de toute la vue O-c, et d'un
**tirage plus profond** dans chaque liste, à probabilité connue :

| rangs dans la liste d'un système | probabilité d'inclusion |
|---|---|
| 1 à 10 | 1 |
| 11 à 50 | 0,2 |
| 51 à 200 | 0,05 |
| au-delà | 0,01 |

Un couple proposé par plusieurs systèmes est jugé une fois ; sa probabilité d'inclusion est celle de l'union (calcul
exact, les tirages par système étant indépendants). La précision à chaque seuil de chaque système est estimée par
pondération d'inclusion (Horvitz-Thompson, estimateur par ratio).

**Textes annotés.** Le pool d'un texte peut dépasser 60 couples. On annote donc un échantillon de textes : **pilote** de
10 textes par langue (T-c5), qui mesure la taille réelle des pools, l'accord et la durée ; puis **campagne principale** de
60 textes par langue (30 de T-c5, 30 de T-réel, stratifiés par genre). Plafond : 4 000 nouveaux couples ; au-delà, le
nombre de textes est réduit **avant** le tirage, jamais les profondeurs. Le nombre de textes est fixé d'après la taille
**moyenne** attendue des textes de la langue, pour que la fraction tirée soit exacte (§ 7.3) : le plafond est donc tenu en
moyenne, pas à chaque tirage (sur la population des tests, 24 % des tirages le dépassent, de 18 % au quantile à 95 %).
Une borne dure à fraction exacte reste possible (nombre de textes fixé d'après les plus grands textes, ou d'après un
quantile de la taille totale) ; c'est à revoir si le plafond engage une dépense. Avec `--reemploi` (campagne qui suit le
pilote), l'exactitude de la fraction n'est pas établie : un modèle jouet donne un rapport de 0,984 pour les grands textes ;
ce cas est simulé avant la campagne principale.

### 3.3 La référence ouverte, pour le rappel

Un pool ne voit que ce qu'un système a proposé. Pour mesurer les omissions, **20 textes par langue** parmi les textes
annotés reçoivent d'abord un **codage libre** : l'annotateur, qui n'a vu aucune sortie, cherche lui-même les notations
justifiées dans l'arborescence Iconclass. Puis il juge le pool. Les deux passes sont gardées séparément. L'ensemble des
justes d'un texte est l'union des justes des deux passes ; le rappel est rapporté **relativement à cet ensemble**, qui
reste une borne : un code juste trouvé par personne n'y est pas.

Partition de réglage : 10 textes par langue, hors banc, servent seulement à vérifier que les lignes de base marchent
(format, langue, préfixes). Aucun paramètre n'y est choisi d'après la précision.

### 3.4 Annotation et adjudication

Comme c5 : deux annotateurs agents isolés, chacun dans son dossier, puis adjudication à l'aveugle (lecture première
scellée, puis lecture avec les avis). **Les feuilles ne disent ni le système, ni le rang, ni le score, ni le nombre de
systèmes qui proposent le couple** ; l'ordre des couples d'un texte est aléatoire. La contre-annotation humaine suit les
arbitrages CAH du 20/12 (§ 7 de la demande) : tirage stratifié de 15 %, plancher de 40 éléments, couverture suffisante des
accords entre agents, TSV, troisième lecteur à l'aveugle en cas de désaccord, résultats du premier lecteur publiés à part,
règle CAH.Q10.

### 3.5 Contrôle du biais des annotateurs agents

La strate « système d'origine » est une variable du tirage humain : chaque système (et chaque hybride) a au moins
10 éléments contre-annotés par langue. On rapporte le taux de désaccord agent–humain **par système d'origine**. Un écart
dont l'intervalle exclut zéro entre deux systèmes est un biais déclaré ; les comparaisons qui touchent ces systèmes
deviennent descriptives.

## 4. Les mesures

### 4.1 Grandeurs par système et par seuil

Pour un système *s* et un seuil *t* de son score (ou une vue du moteur) :

- **N** : codes émis, par 100 textes ;
- **J** : codes justes estimés, par 100 textes, **en nombre absolu** et avec leur intervalle ;
- **P** = J / N, la précision ; `trop_generale` compté juste dans la mesure principale et rapporté à part (précision
  stricte) ; `indecidable` exclu du rapport et compté ;
- **R** : le rappel relatif à la référence ouverte (§ 3.3) ;
- **Ω** : les omissions, J_ref − J, par 100 textes ;
- **couverture des textes** : la part des textes qui reçoivent au moins un code, et au moins un code juste ;
- **coût** (§ 4.4).

### 4.2 Les courbes

Pour chaque langue, et pour l'ensemble commun :

1. **précision en fonction des codes émis** (P contre N), une courbe par système, les vues du moteur en points, les
   hybrides en courbes ;
2. **codes justes en fonction de la précision** (J contre P) : c'est la courbe de production, qui dit combien de codes
   justes on obtient à 90 %, 95 %, 97 % de précision ;
3. **rappel et omissions** en fonction de N, sur la référence ouverte ;
4. **coût par code juste** en fonction de P.

Chaque courbe est donnée avec sa bande de confiance (bootstrap). Les mêmes courbes sont déclinées par **genre**, par
**famille de notations** (N1, et N3 pour les familles candidates du § 6), et par **nature des appuis** (appui lexical
direct, appui par relation lexicale, sans appui lexical ; pour le moteur seulement).

### 4.3 Comparaisons préinscrites (Q1 à Q4)

Au plus huit comparaisons principales, correction de Holm :

1. ΔP entre O-c et L0 **au même N** (le seuil de L0 qui donne le N de O-c, en moyenne par texte) : à appui lexical
   direct comparable, ce que la vérification de la définition ajoute ; par langue ;
2. ΔP entre O-rang et L1b au même N ; par langue ;
3. ΔJ entre O (meilleure vue déclarée avant mesure : O-c en français, O-rang en anglais, d'après c5) et L1b **à la même
   précision** ;
4. ΔP entre H1 et L1b au même N (apport du moteur comme filtre) ;
5. ΔP entre H2 et O-tout au même N (apport d'un classement lexical au moteur) ;
6. **Q2, séparation** : aire sous la courbe ROC du score ordinal du moteur contre celle du score de L1b, sur les mêmes
   couples jugés ;
7. **Q3, sûreté** : taux de codes faux sur les entités niées, absentes ou modalisées (§ 4.5), O-c contre L0 ;
8. **Q4, traçabilité** : part des justes du moteur dont la preuve donne la bonne raison (§ 4.6).

Intervalles : bootstrap stratifié par texte (10 000 tirages, graine 20261220). **Dans une strate sans juste observé**, le
bootstrap est dégénéré (c5, § 3) : on donne en plus la borne exacte de Clopper-Pearson par strate et une borne combinée
par la méthode de Wilson pondérée ; aucune strate ne reçoit un intervalle de largeur nulle. L'incertitude sur la
proportion de justes conservés par un filtre (J du filtre / J de O-tout) est estimée par le même bootstrap (§ 5 de la
demande).

### 4.4 Le coût de production

- **Calcul** : pour le moteur, les grandeurs du § 4.8 ; pour les lignes de base, temps CPU par texte et coût unique de
  construction (index BM25, et plongements si le lot 2 est fait), sur le même matériel.
- **Vérification humaine** : si un lot de production exige une vérification humaine pour atteindre la précision visée, son
  coût est le nombre de codes à lire par code juste gardé (1/P) fois la durée moyenne d'un jugement mesurée dans le pilote
  humain (CAH). On rapporte **le coût par 1 000 codes justes**, avec et sans vérification.
- **Gains par abstention et par correction** : pour chaque vue, la part du gain de précision obtenue en retirant des faux
  (abstention) est distinguée de celle qui vient de codes justes ajoutés (correction) ; un gain de précision avec perte de
  justes est déclaré comme tel.

### 4.5 Le sous-banc de sûreté

Textes : les textes négatifs de T-c5 (français), les variantes de C6.4 des bancs de développement (négation, absence,
modalité, citation, comparaison), et les occurrences niées ou modalisées repérées dans T-réel par un marquage fait avant
la mesure. Mesure : codes faux qui portent sur l'entité niée ou absente, par 100 textes, par système. Une ligne de base
ne traite pas la négation : c'est attendu, et c'est l'un des apports que le banc doit chiffrer.

### 4.6 La traçabilité

Sur un échantillon de 50 codes justes du moteur par langue, un annotateur lit la première preuve (ses appuis et ses
liaisons) et répond : **la preuve donne la bonne raison**, **raison partielle** (bonne notation, appui juste mais
incomplet), **mauvaise raison** (juste par accident). Pour les lignes de base, on rapporte seulement les mots appariés
(L0, L1), sans jugement de raison.

### 4.7 L'attribution des omissions du moteur (Q6)

Pour chaque notation juste de la référence ouverte que O-tout n'émet pas, un outil Prolog déterministe (lot 4, § 9)
range l'omission dans la **première** étape qui la cause, dans cet ordre :

1. **compilation** : la notation est hors U-K, ou sa requête est `partielle` ou refusée ;
2. **K** : la requête existe, mais K n'a pas l'appui lexical que le texte demanderait (mot du texte sans sens aligné vers
   le concept requis) ;
3. **lecteur** : l'appui existe, mais la représentation du texte ne porte pas l'entité ou la relation requise ;
4. **noyau** : la représentation la porte, mais aucune conclusion n'est atteinte (ou elle ne l'est que sous un statut non
   conclu) ;
5. **sélection** : le code est conclu, mais retiré par la vue mesurée, ou interrompu par le délai.

Les cas que l'outil ne sait pas ranger sont comptés « non attribués », jamais répartis. Les codes justes des lignes de base
absents du moteur sont rangés de la même manière : ils disent ce que les approches simples trouvent et que le moteur
manque.

### 4.8 Les performances computationnelles du moteur (Q7)

Mesurées **pour elles-mêmes**, indépendamment de toute comparaison : la capacité à traiter des corpus patrimoniaux
massifs sans GPU est un objectif du projet (recentrage du 20/12, § 3). Elles ne demandent aucune annotation et peuvent
commencer dès le lot 3.

**Matériel et conditions.** CPU seulement ; machine décrite (modèle de processeur, nombre de cœurs, mémoire, système,
version de SWI-Prolog) ; pas d'autre charge ; trois répétitions, la médiane rapportée avec l'étendue. Les mesures dans un
conteneur partagé sont marquées comme telles.

**Grandeurs.**

| grandeur | définition |
|---|---|
| temps par document | temps CPU et temps de mur par texte : médiane, 95e centile, maximum ; par langue et par genre ; textes interrompus par le délai comptés à part |
| débit en lot | textes par heure et par cœur, puis par machine, en traitement JSONL par lots |
| mémoire | pic de mémoire résidente par processus ; mémoire au repos après chargement de K et de la base |
| coût de compilation initiale | temps et mémoire de construction de K, de `definitions_index`, de `requetes_index` et des `.qlf`, une fois par version ; taille des fichiers produits |
| coût par étape | temps CPU du **lecteur** (analyse et représentation du texte, analyseur externe compté à part), du **noyau** (recherche des preuves et statuts) et de la **sélection** (vues, préférence, sortie), séparément |
| parallélisation | débit avec 1, 2, 4, 8 processus (ou le maximum de la machine) ; efficacité = débit / (débit à 1 × processus) ; identité des sorties entre série et parallèle (I9) |
| indexation et cache | effet, sur le temps par document, de l'index des requêtes (`requetes_index` chargé ou non), des `.qlf` contre les sources, et de la tabulation ou des caches existants : chaque option activée puis désactivée, une à la fois, sur les mêmes textes |
| rendement | **annotations justifiées produites par heure CPU** (codes conclus avec preuve) et **annotations exploitables par heure CPU** ; puis justes estimées par heure CPU, avec la précision du § 4.1 |
| coût par millier | heures CPU et coût estimé (au tarif d'une machine CPU de référence, cité avec sa date) **par 1 000 annotations exploitables**, et par 1 000 annotations justes estimées dans chaque vue |

**Instrumentation.** Le découpage par étape demande des points de mesure dans le moteur (temps CPU et inférences au début
et à la fin de chaque étape, écrits dans un champ de trace optionnel). Ils ne doivent changer ni l'ensemble des codes, ni
les statuts, ni les preuves : un test de non-interférence compare les sorties avec et sans instrumentation. Tant que
l'instrumentation n'existe pas, seul le temps total par document est rapporté, et le découpage est dit manquant.

**Ce qui n'est pas mesuré ici.** Aucune comparaison de vitesse avec un LLM. Les temps des lignes de base sont donnés
seulement pour situer le coût de l'appui lexical seul.

## 5. Ce qui est rapporté dans tous les cas

- Toutes les mesures défavorables au moteur, et les mesures des systèmes qui le dominent.
- Les tailles d'échantillon, les textes exclus, les textes de la strate « délai », les couples indécidables.
- L'accord des agents (κ par langue et par système d'origine), les résultats du premier lecteur humain et l'adjudication.
- La version de chaque système, de chaque modèle et de chaque ressource, avec leurs empreintes.
- Ce qui est reproductible et ce qui ne l'est pas (§ 8).

## 6. Prioriser les familles de notations pour la production

### 6.1 La grille, fixée avant mesure

Une famille (niveau N3 d'Iconclass, par exemple `25F`, `41D`, `31A`) est évaluée par langue sur cinq critères :

| critère | mesure | source sur le banc de développement |
|---|---|---|
| **V** volume potentiel | codes justes par 1 000 descriptions réelles, toutes méthodes confondues (union des justes du pool et de la référence ouverte) | T-réel |
| **F** fidélité de la compilation | part des notations de la famille dont la requête est jugée fidèle au libellé contextualisé (banc de compilation) et non `partielle` | banc de compilation (qualification de son périmètre complet, § 7 de la demande) |
| **P** pertinence | précision de la meilleure vue du moteur dans la famille, avec son intervalle | ce banc |
| **S** sûreté | codes faux de la famille sur le sous-banc de sûreté | ce banc |
| **E** exploitabilité | part des codes justes qui sont exploitables, ou pourraient l'être sans changer de garantie | ce banc |

Le classement proposé : d'abord les familles dont V est élevé, F haut et P haut ; une famille où une ligne de base est
nettement meilleure que le moteur est un **diagnostic** (représentation de la famille), non une famille abandonnée. Aucun
poids n'est appliqué mécaniquement : le classement est une proposition à la propriétaire, avec les cinq colonnes.

### 6.2 Ce que montre déjà la campagne c5 (descriptif, non une mesure du banc)

Profil des 75 945 couples conclus par E7 et des 283 couples jugés qui y figurent (fichiers au § 10). Les effectifs jugés
par famille sont petits (de 1 à 87 au niveau N1) : ces chiffres orientent, ils ne qualifient rien.

- **Volume (couples conclus, français)** : `31A` figure humaine (7 032), `48C` arts (3 625), `41A` logement (3 458),
  `46C` transport (2 592), `43C` sports et jeux (2 016), `46B` commerce (1 848), `41D` vêtement (1 832), `25F` animaux
  (1 754), `41C` alimentation (1 567). En anglais : `31A`, `41A`, `32B`, `48C`, `46A`, `46C`, `11Q`, `11P`, `31D`.
- **Familles avec au moins un juste observé** : en français `11H`, `11P`, `25H`, `25I`, `26B`, `31A`, `31D`, `33C`, `41A`,
  `41C`, `42E`, `46A`, `46C`, `48C`, `49G`, `73D`, `94M`, `95A` ; en anglais `11H`, `25A`, `25F`, `31A`, `31D`, `31F`,
  `41A`, `41D`, `44B`, `46B`, `71K`, `92B`, `92C`.
- **Par division** (vue (c), précision pondérée, très incertaine) : la division 3 (l'être humain) est la meilleure dans les
  deux langues (fr 0,63, en 0,71 sur 21 et 7 jugés) ; la Bible (7) et la religion (1) sont les plus faibles en anglais
  (moins de 0,10).

### 6.3 La proposition de départ

Trois rangs, à confirmer par le banc :

1. **Rang 1, entités explicitement décrites** : animaux (`25F`), plantes (`25G`), paysage et vue de ville (`25H`, `25I`),
   habitat et mobilier (`41A`), alimentation (`41C`), vêtement (`41D`), transport (`46C`), figure humaine, corps, âges et
   postures (`31A`, `31D`). Volume élevé, notations compilées pour l'essentiel, justes observés dans c5, et ce sont les
   catégories des cibles D21 les plus exigeantes (précision 0,95, rappel 0,85). Le risque déclaré : `31A` surgénère
   (ancêtres et sens figurés), d'où l'importance de la précision stricte.
2. **Rang 2, personnes et figures désignées** : saints (`11H`), personnages bibliques et mythologiques nommés (`71`, `73`,
   `92`, `94` au niveau de la figure, non de l'épisode). Valeur élevée pour l'entraînement ; dépend de la campagne B
   (désignations, clôtures, notations à lettre doublée sous Q-B2) et du canal A⁻ du chantier R.
3. **Rang 3, épisodes et allégories** : épisodes nommés ou déduits (`71`, `73`, `92`, `95`), allégories (`4x` à
   personnification). Le moteur y est faible aujourd'hui et le prototype narratif est limité à une vingtaine d'épisodes :
   pas de production avant une mesure d'utilité.

## 7. Critères de qualification, proposés avant mesure

### 7.1 Deux niveaux séparés

- **Qualification générale du moteur** : inchangée. Ce sont les critères de `PLAN_V1.md` (§ 3, § 4) et de
  `QUALIFICATION_SEMANTIQUE.md` (§ 6), avec les cibles D21. Ce banc les informe ; il ne les remplace pas.
- **Qualification renforcée d'une famille pour la production de données d'entraînement** : nouvelle, par **famille ×
  langue × genre de texte × vue du moteur**. Elle se mesure sur un jeu indépendant (non sur ce banc), une seule fois par
  configuration figée. Une famille non qualifiée reste codée par le moteur ; ses codes ne sont simplement pas versés dans
  les données d'entraînement « fiables ».

### 7.2 Les critères (QC-1 tranchée le 22/12 : deux niveaux)

Décision de la propriétaire du 22/12 : le **niveau B** sert à avancer ; un **niveau A**, plus exigeant, est gardé
au-dessus. Une famille est qualifiée à un niveau, pour une langue, un genre de texte et une vue du moteur, si **tous** les
critères de ce niveau tiennent.

| n° | critère | niveau B (opérationnel) | niveau A (supérieur) |
|---|---|---|---|
| R1 | **précision stricte** (`trop_generale` compté faux) de la vue retenue, borne inférieure de confiance **selon le plan** (§ 7.3) | ≥ **0,92** ; repère pour 200 codes jugés indépendants et de même probabilité : au plus **9** erreurs | ≥ **0,95** ; repère pour 200 codes : au plus **4** erreurs |
| R2 | **précision par genre** (genre avec au moins 50 codes jugés ; sinon le genre n'est pas qualifié, ni agrégé) | borne ≥ 0,879 (repère : au plus 2 erreurs sur 50 ; la proposition du 22/12 arrondissait à 0,88) | borne ≥ 0,90 (repère : au plus 1 sur 50) |
| R3 | **sûreté** : codes faux portant sur une entité niée ou absente | borne supérieure ≤ **2 pour 100 textes** (au moins 200 textes de sûreté : 0 faux sur 200, ou au plus 1 sur 300) | idem |
| R4 | **traçabilité** | au moins 90 % des justes échantillonnés ont une preuve « bonne raison » (borne ≥ 0,80 ; 50 justes par langue) | idem |
| R5 | **contre-annotation** | règle CAH.Q10 non déclenchée (borne basse à 95 % du taux d'erreur des accords d'agents ≤ 5 %) ; plancher de **40 contre-annotations par famille et par langue** au pilote ; intervalles publiés dans tous les cas | idem |
| R6 | **volume utile** | au moins 20 codes justes pour 1 000 descriptions du genre visé : critère de **priorité**, non de qualification | idem |
| R8 | **exploitabilité** | codes exploitables au sens du moteur, ou vue déclarée comme exception par la propriétaire ; aucun code certifié par un alias réfuté (C_E, QB5-1) | idem |
| R9 | **reproductibilité** | état du moteur, K, ressources et modèles archivés avec empreintes ; restauration vérifiée dans un environnement distinct (§ 8) | idem |

**Ce que les niveaux disent, et ne disent pas.** Le niveau B dit qu'avec 95 % de confiance la précision stricte de la
famille est d'au moins 0,92. Il ne garantit **pas** une précision réelle de 0,955, même si l'estimation ponctuelle d'un
résultat à 9 erreurs sur 200 vaut 0,955 : une famille vraiment à 0,95 passe B environ 45 fois sur 100. Le niveau A dit :
au moins 0,95 avec 95 % de confiance ; une famille vraiment à 0,98 le passe environ 63 fois sur 100, à 0,99 environ 95 fois.

**Convention de la borne.** Borne **unilatérale** à 95 % (Clopper-Pearson exact quand les observations sont
indépendantes et de même probabilité). Pour 4 erreurs sur 200, elle vaut 0,9548 ; la borne d'un intervalle **bilatéral** à
95 % (2,5 % de chaque côté) vaudrait 0,9496, juste sous 0,95. Le niveau A ainsi défini repose donc sur la convention
unilatérale ; un rapport qui donne un intervalle bilatéral le dit et ne s'en sert pas pour la décision. Pour 9 erreurs sur
200 : unilatérale 0,9228, bilatérale 0,9163.

**Nature des jugements.** Jusqu'à nouvel ordre, toutes les annotations et contre-annotations sont faites par des modèles
(décision de la propriétaire du 22/12 : contre-annotation par un modèle, en contexte séparé et à l'aveugle ; aucun
annotateur humain pour l'instant). Une famille qualifiée A ou B l'est donc **sur des jugements de modèles** : ses données
sont « qualifiées semi-automatiquement », jamais « validées humainement » (§ 7.4). Limite déclarée : des annotateurs, un
contre-annotateur et un adjudicateur issus de la même famille de modèles peuvent partager les mêmes erreurs, que leur
accord ne révèle pas ; le plancher de 40 contre-annotations n'est pas, à lui seul, une certification statistique.

**Ordre de travail.** Qualifier effectivement **quelques familles prometteuses** d'abord (décision du 22/12), plutôt que
les dix familles du rang 1 à la fois : les deux familles de désignation du pilote de la campagne B (Joseph, Jupiter/Zeus)
et une ou deux familles d'entités décrites choisies sur le pilote du banc.

**Historique des seuils.** Version 0.2 du protocole (20/12), remplacée par la décision du 22/12 : R1 borne unilatérale ≥
0,95 sur au moins 150 codes jugés (au plus 2 erreurs sur 150, ou 8 sur 300) ; R2 aucun genre de borne < 0,90 ; R3 à R9
comme ci-dessus ; R5 appelé « contrôle humain ». Proposition du 22/12 et probabilités de qualification :
`QC1_PROPOSITION_SEUILS_2212.md`.

**R7, retiré** (recentrage du 20/12, § 2). La version 0.1 suspendait la qualification d'une famille dominée par une ligne
de base. Ce n'est plus une condition : une famille d'annotations fiable ne devient pas invalide parce qu'un autre système
obtient de meilleures performances. La comparaison reste **rapportée** par famille, comme diagnostic de la représentation
de la famille. La numérotation des autres critères est conservée.

### 7.3 Les intervalles selon le plan de tirage

Les nombres d'erreurs du § 7.2 sont des **repères** : ils supposent des codes jugés indépendants et de même probabilité
d'inclusion. Les codes réels ne le sont pas : plusieurs couples viennent du même texte (erreurs corrélées : un texte mal lu
produit plusieurs faux), et le pool les tire avec des probabilités inégales (§ 3.2). **C'est la borne calculée selon le
plan qui décide**, pas le compte d'erreurs.

- Estimateur : ratio de Horvitz-Thompson (§ 3.2), pondéré par l'inverse de la probabilité d'inclusion de chaque couple et,
  entre langues ou strates, par la fraction de tirage des textes (`estimation_pool.py`).
- **Biais du ratio** (simulation du 24/12, `test_inclusion_simulee.py`) : les totaux de Horvitz-Thompson sont sans biais,
  le ratio ne l'est qu'approximativement (biais d'ordre 1/n). Sur une population défavorable (justesse liée à la taille
  des textes), le biais maximal vaut 0,026 à 6 textes annotés sur 12 par langue, 0,019 à 10 sur 24 (taille du pilote) et
  0,003 à 60 sur 120 (une autre graine donne 0,030 et 0,016 ; au plafond, k_L = 4, il atteint 0,060). Ce ne sont pas des
  bornes : le signe et la grandeur du biais dépendent de la population. Une précision du pilote peut être surestimée ou
  sous-estimée de quelques points ; le rapport du pilote le dit à côté de chaque estimation (l'outil d'estimation ne le
  calcule pas).
- **Estimation descriptive** (banc de développement, rapports) : estimateur pondéré et intervalle par **bootstrap par
  texte** (on rééchantillonne les textes, avec tous leurs couples jugés, dans chaque strate du tirage, en gardant les poids
  d'inclusion ; 10 000 répliques, graine publique). Il est publié, il ne décide pas.
- **Borne de décision** (niveaux A et B) : borne unilatérale de Clopper-Pearson sur la taille effective n' = n / d et le
  nombre effectif d'erreurs e' = n' × (1 − p̂), avec un **effet de plan fixé par la seule structure de l'échantillon**,
  d = n × Σ_t W_t² / (Σ_t W_t)², où W_t est la somme des poids (inverses des probabilités d'inclusion) des codes jugés du
  texte t. C'est l'effet de plan d'une corrélation intra-texte totale combinée à l'inégalité des poids (formule de Kish
  appliquée aux textes) : à poids égaux, d = Σ m_t² / n (m_t : codes jugés du texte t) ; à un code par texte, d est l'effet
  de plan de Kish des poids. Un code de poids écrasant réduit donc n' presque à 1. d se calcule sur les codes décidés (hors `indecidable`, exclus du dénominateur) : il ne dépend pas
  de la répartition entre juste, trop général et faux ; la part d'indécidables de la cellule est publiée à côté. d ne dépend pas des jugements : la borne baisse toujours quand un juste devient faux, et vaut le repère du
  § 7.2 quand chaque texte fournit un seul code (d = 1). e' non entier : loi bêta.
- Conséquence de plan : l'échantillon de qualification tire **peu de codes jugés par texte**, pour que d reste proche
  de 1. Sur le banc de développement, où un texte fournit des dizaines de couples, d est grand et aucune cellule n'y est
  qualifiée : c'est voulu, le banc ne qualifie pas.
- (Deux règles essayées le 23/12 et écartées parce qu'elles n'étaient pas monotones en nombre d'erreurs : le minimum du
  percentile du bootstrap et de Clopper-Pearson sur un effet de plan estimé d'après les jugements, avec ou sans effet de plan
  forcé en cas de bootstrap dégénéré ; contre-exemples conservés dans les tests.)
- **Plan du jeu indépendant (rectificatif du 24/12).** La version précédente prescrivait un tirage aléatoire de textes
  ayant au moins un code de la famille, puis d'un code par texte, et le disait « à probabilités égales ». C'est faux : un
  code d'un texte qui en porte M_t a la probabilité π = (n/T) × 1/M_t, où T est le nombre de textes de la cellule et n
  le nombre de textes tirés ; elle dépend de M_t (simulation sur 30 textes, 10 à 1 code, 10 à 3 et 10 à 10 : π = 0,40,
  0,133 et 0,040 pour M_t = 1, 3 et 10, quand n/T = 0,4 ; un texte à un code y pèse 33 % de l'échantillon pour 7 % des
  codes ; `outils/comparaisons/tests/test_inclusion_simulee.py`). La cellule est la population des codes de la vue
  retenue, d'une famille et d'une langue, sur l'ensemble des textes du jeu ; T est son nombre de textes, N son nombre de
  codes, M_t le nombre de ses codes portés par le texte t (à distinguer de m_t, codes jugés du texte, dans la formule de
  d), et n désigne désormais le nombre de codes tirés. Deux plans sont admis (d'autres donnent aussi des probabilités
  égales, par exemple le tirage de textes avec tous leurs codes, mais ne sont pas retenus) :
  - **(P1) tirage aléatoire simple sans remise de n codes** parmi les N de la cellule : π = n/N pour chaque code (avec
    remise, π vaudrait 1 − (1 − 1/N)^n, et un code pourrait être tiré deux fois). Un texte peut
    fournir plusieurs codes ; d (ci-dessus) le compte, et la borne reste prudente ;
  - **(P2) tirage des textes avec une probabilité proportionnelle à M_t** (tirage systématique sur l'ordre aléatoire des
    textes, sans remise, de pas N/n et de **départ continu** u uniforme sur [0, N/n), ou l'un des N points de pas 1/n ;
    un départ entier avec un pas arrondi ⌊N/n⌋ ne donne pas des probabilités égales : tailles (1, 1, 1, 1, 6) et n = 3,
    π = 0,267 et 0,322 au lieu de 0,3), puis d'un code uniforme dans le texte : π = (n M_t/N) × 1/M_t = n/N. Il donne un code par
    texte (d = 1) si n M_t ≤ N pour tout texte ; un texte où n M_t > N est pris avec certitude et fournit
    ⌊n M_t/N⌋ ou ⌈n M_t/N⌉ codes tirés sans remise (π = n/N encore), que d compte.
  Si l'on demande des familles de plusieurs niveaux, la fraction n/N est la même dans toutes les cellules agrégées (ou la
  cellule est prise au niveau le plus large demandé) ; sinon le contrôle des probabilités égales refuse la déclaration.
  L'outil de tirage écrit π et la cellule de chaque code ; un test de simulation vérifie, avant le tirage réel, que la
  fréquence d'inclusion de chaque code approche π (comme pour le pool). La borne de décision ci-dessus s'applique, et le
  bootstrap est publié à côté. À probabilités égales et un code par texte, d = 1 et la borne est celle, exacte, de
  Clopper-Pearson. À poids inégaux, la formule de Kish suppose les poids sans lien avec les verdicts ; quand ce
  n'est pas le cas, la borne est optimiste, sans borne générale (essai : 6,9 % de qualifications à tort au lieu de 5 % au
  plus, pour une précision vraie de 0,90 ; construction : jusqu'à 90 % de qualifications à tort). Une décision de
  qualification n'est donc prise que sur un échantillon à probabilités égales ; ailleurs, les niveaux sont émis avec le
  statut « indicatif ». Sans déclaration du plan, tous les niveaux sont indicatifs : l'égalité observée des probabilités
  d'inclusion est nécessaire, pas suffisante. La déclaration nomme la vue tirée ; les autres vues restent indicatives
  sur cet échantillon. Sous une déclaration, tout code du pool, toutes familles et toutes langues, indécidables
  compris, appartient à la vue nommée ; sinon la déclaration est refusée. De même, les codes tirés ont la même probabilité
  d'inclusion dans chaque famille demandée en sortie (quel que soit son niveau) et chaque langue, et dans chaque famille
  N3 du pool et chaque langue, sortie ou non ; sinon la déclaration est refusée.
- **Outil de tirage du jeu indépendant.** Vérifié le 25/12 par un agent à contexte séparé, sur données fictives :
  `outils/qualification/tirer_jeu_independant.py` n'applique ni P1 ni P2 (notations stratifiées par division, arrondis
  puis troncature lexicographique : certaines notations ont π = 0 ; π non écrite). Il ne sert à aucun tirage de
  qualification ; le jeu du 27/11 qu'il a tiré est gardé en historique, scellé et intact (choix du 25/12, modifiable par
  la propriétaire). L'outil conforme est `outils/qualification/tirer_codes_qualification.py` (P1, π et cellule écrites,
  `docs/SPEC_TIRAGE_CODES_QUALIFICATION.md`, tests de simulation dans `outils/qualification/tests/`).
- R2, R3 et R4 se calculent de la même façon (par texte pour R3, qui compte des textes).

### 7.4 Ce qui est publié, et sous quelle étiquette

Pour chaque famille, langue et vue, dans tous les cas, favorables ou non : précision stricte et large (estimation, borne
selon le plan, taille effective), **rappel** relatif à la référence ouverte (§ 3.3, borne déclarée), **nombre absolu de codes
justes** estimé (avec son intervalle), omissions par cause (§ 4.7), **coût de production** (CPU par document et pour 1 000
codes justes, § 4.4 et § 4.8, chemin d'exécution déclaré : commande du moteur ou harnais de c5), et l'origine des jugements.

Étiquettes des données produites : **référence validée humainement** (jugements humains adjugés ; aucune pour l'instant) ;
**qualifiée semi-automatiquement, niveau A ou B** (famille qualifiée sur des jugements de modèles, codes produits par le
moteur sans relecture) ; **non qualifiée** (codée, non versée dans les données d'entraînement fiables). L'étiquette suit
chaque code dans les données livrées.

### 7.5 Ce qui n'est pas un critère

Aucun critère ne porte sur le rappel global : une famille peut être qualifiée avec un rappel modeste, à condition que les
omissions soient **mesurées et rapportées** (le rappel conditionne le volume, R6, et la représentativité des données, qui
fait l'objet d'un compte rendu, pas d'un seuil). Le rang d'une notation ne sert jamais à exclure définitivement un code
(SEL.Q3).

### 7.6 Objectifs progressifs de rappel, de couverture et de volume (tranchés le 25/12 : QC-4)

Cette section répond à la demande de la propriétaire du 24/12, § 6 : « éviter une situation dans laquelle le moteur
atteindrait 95 % de précision simplement en ne produisant qu'un nombre insignifiant de codes. Proposer des objectifs
progressifs de rappel, de couverture et de volume de production, sans diminuer l'exigence de précision. » Le § 7.5 ne
change pas pour une famille : on qualifie une famille sans seuil de rappel. Les objectifs ci-dessous portent sur la
**sortie certifiée du moteur entier**, à chaque jalon du chemin vers la V1.

**Grandeurs** (sur un jeu neuf de notices réelles, jamais vu, comme au § 7.3) :
- **rappel certifié** : part des notations de la référence ouverte (§ 3.3) que la sortie certifiée retrouve justes ;
- **couverture** : part des notices qui reçoivent au moins un code certifié juste ;
- **volume** : nombre de codes certifiés justes pour 1 000 notices, estimé avec son intervalle ;
- publiés à côté : taux d'abstention (notices sans code certifié), précision et coût (§ 7.4).

**Règle.** L'exigence de précision ne baisse jamais. Un jalon n'est atteint que si sa précision **et** ses trois
planchers le sont ensemble. Une précision atteinte sous les planchers n'est pas un jalon : c'est le cas que la
propriétaire veut éviter. Les planchers ne s'abaissent pas d'après les sorties du moteur. Si un plancher n'est pas
atteint, on le publie, et on revoit le plan (audit du 23/12, « Ce qui ferait réviser le plan »), pas le seuil.

Le volume est à peu près le rappel multiplié par le nombre de notations de référence par notice : son plancher se
déduit de celui du rappel sur la densité observée, et il sert de garde si le jeu de qualification est moins dense que R-B.
Il est publié en nombre absolu, comme le demande le § 7.4.

**Planchers proposés** (ordre de grandeur : 3,9 notations de référence par notice sur R-B ; rappel du flux actuel
0,42 ; estimations de l'audit pour J1 et J2) :

| jalon | après | précision de la sortie certifiée | rappel certifié | couverture | volume (justes pour 1 000 notices) |
|---|---|---|---|---|---|
| J1 | étapes 0 à 2 | niveau B (§ 7.2) | ≥ 0,10 | ≥ 25 % | ≥ 400 |
| J2 | étapes 3 à 5 | niveau B | ≥ 0,20 | ≥ 45 % | ≥ 750 |
| V1 (J3) | étape 6 | niveau A | ≥ 0,25 | ≥ 55 % | ≥ 1 000 |
| après la V1 | | niveau A | croissant à chaque version | croissante | croissant |

Les planchers de J1 et J2 sont sous les estimations de l'audit (rappel de 0,15 à 0,20 pour J1, de 0,20 à 0,35 pour J2),
pour qu'un jalon manqué signale un vrai défaut du plan et non un aléa. Le plancher de la V1 est fixé au milieu de
l'estimation, parce qu'une V1 qui retrouverait moins du quart des notations ne serait pas un premier ensemble
substantiel. **La propriétaire a validé ces planchers le 25/12 (QC-4) : ce sont des planchers, pas des plafonds.** La V1
garde sa borne inférieure de confiance de 95 % sur la précision des codes certifiés, avec abstention permise et sans
exclusion préalable d'aucune famille de notations Iconclass. Les jugements de modèles restent distincts des références
validées humainement ; les plans de qualification tiennent compte des dépendances et garantissent les probabilités
d'inclusion déclarées (§ 7.3) ; le script de tirage indépendant est vérifié avant toute nouvelle qualification.

### 7.7 Où se mesurent les améliorations (26/12)

**Les mesures d'amélioration passent sur des notices réelles.** C'est un choix du coordinateur, modifiable. On mesure sur
le corpus de développement de la campagne B : 4 000 descriptions réelles, dont 2 000 en français tirées de Joconde, 1 000 en
anglais de l'AIC et 1 000 de Cleveland. On en retire les textes déjà consommés (définis plus bas). T-c5 (les 400 textes de l'étape 0) reste
un contrôle de non-régression.

**La raison.** Sur la même case, définition compilée et mot égal, la précision vaut 59 % en français (29 sur 49 ; 61 % pondéré par les poids
E11) et 68 % en anglais (48 sur 71 ; 68 % pondéré) sur T-c5, avec tous les jugements E11. Sur des notices réelles, elle
tombe à 48 % (28 sur 58) et 31 % (12 sur 39), comptes bruts, d'après des
jugements par modèle, à l'aveugle, sur un échantillon aléatoire de la mesure de la figuration. L'écart, sur les comptes bruts, est
significatif en anglais (test exact, p = 0,0003) et ne l'est pas en français (p = 0,33). Une précision sur T-c5 où l'on retire les textes des
160 faux du diagnostic n'est pas une mesure : ce retrait vide la case de ses faux (97 à 100 %).

**Les règles du lot :**
- **« Consommé » a un sens étroit.** Un texte est consommé quand il a servi, à partir du 25/12, à une mesure jugée ou à un
  diagnostic, et qu'il est inscrit dans la liste. Un texte libre n'est pas un texte jamais vu : le moteur a lu les
  4 000 textes, et des mesures antérieures (D2, D1c, priorités de la campagne B) les ont employés. Un gain mesuré sur des
  textes libres est donc un gain de développement, pas une qualification ; il ne vaut pas pour les jalons QC-4 (§ 7.6),
  qui exigent un jeu jamais vu. Ces textes restent exclus des qualifications.
- **La liste des textes consommés est tenue à part.** Elle est dans les fichiers privés du projet
  (`corpus_dev_campagne_b/TEXTES_CONSOMMES.tsv`, avec son `LISEZMOI.md`), et non dans le dépôt, car ce sont des données.
- **Le tirage précède la mesure.** On tire parmi les textes libres, avec une graine et un plan écrits avant, et on les inscrit
  dans la liste avant de mesurer.
- **Un texte consommé ne mesure plus une amélioration.** Il peut encore servir à contrôler une non-régression.
- **Les corrections peuvent partager une passe.** Plusieurs corrections passent alors sur les mêmes textes, avec une passe de
  référence et une passe par correction, et l'effet de chacune reste séparé.
- **Le français libre est rare.** Le nombre de textes libres se lit dans la liste au moment du tirage (il baisse à chaque
  mesure). On ne tire que la taille nécessaire.
- **Recoupements non vérifiés :** avec le jeu scellé du 27/11 et avec P-réel. Aucun texte n'est publié : Joconde reste en
  conservation privée, l'AIC exige l'attribution.

## 8. Reproductibilité (§ 11 de la demande)

- **Avant tout lancement** : ce protocole est figé par un commit (empreinte reportée au journal) ; la liste des systèmes,
  versions et empreintes est écrite dans `MANIFESTE.json`.
- **Archives** : privée complète (textes, sorties de tous les systèmes, K, bases, index, plongements des notations,
  consignes, feuilles, jugements) dans les fichiers du projet ; publique sur `donnees/banc-graphes` avec ce que les
  licences permettent (codes, scores, jugements, empreintes des textes, recettes), jamais les textes tiers.
- **Modèles externes** : nom, révision exacte (empreinte de commit du dépôt du modèle), empreinte de chaque fichier de poids,
  licence ; une copie privée des poids si la licence le permet, sinon la recette de récupération.
- **Restauration vérifiée** : les archives sont restaurées dans un conteneur neuf et une passe de contrôle refait, sur
  10 textes, les sorties de chaque système. L'égalité attendue est **couple par couple** (et score par score pour les
  lignes de base déterministes), non seulement en comptes de codes. Ce qui diffère est consigné, avec la cause si elle est
  connue (par exemple un calcul flottant non déterministe sur un autre processeur).

## 9. Mise en œuvre

### 9.1 Le langage (justification écrite avant l'implémentation, `ARCHITECTURE_LANGAGES.md` § 5)

- **L0 à L3, hybrides, mise en commun, mesures** : Python, dans un dossier d'outils expérimentaux séparé
  (`outils/comparaisons/`). Justification : expérimentation et mesure (catégorie admise), **indépendance** des lignes de
  base envers le moteur (elles ne doivent partager aucun code de raisonnement avec lui), et dépendance à des bibliothèques
  d'inférence neuronale (plongements, reclasseurs) qui n'existent pas en Prolog, pour le lot 2 facultatif. Le moteur ne dépend d'aucun de
  ces outils.
- **Score ordinal du moteur, attribution des omissions (§ 4.7), univers U-K, instrumentation par étape (§ 4.8)** :
  Prolog. Ces outils lisent les traces, les
  requêtes compilées et K ; ils relèvent des interfaces natives du moteur.

### 9.2 Les lots

| lot | contenu | dépend de | rôle |
|---|---|---|---|
| 0 | ce protocole | — | orchestrateur |
| 1 | format commun de sortie ; L0 et L1 ; univers U-tout ; tests d'après le § 2 | — | python-engineer, test-engineer |
| 2 | **facultatif** : L2 et L3 (poids téléchargés, empreintes) | lot 1 ; accès réseau aux dépôts de modèles | python-engineer |
| 3 | exécution de O sur T-c5 (300 s et 3 600 s) ; score ordinal ; U-K | — | prolog-engineer |
| 3b | instrumentation par étape et test de non-interférence ; mesures computationnelles du § 4.8 | lot 3 pour les textes | prolog-engineer, test-engineer, revue ciblée (noyau) |
| 4 | outil d'attribution des omissions | lot 3 | prolog-engineer, revue ciblée |
| 5 | pool, tirage, feuilles, pilote d'annotation (T-c5) | lots 1 à 3 | python-engineer, semantic-annotator ×2, semantic-auditor |
| 6 | T-réel : tirage après la liste d'empreintes de la qualification | SEL.Q4 | data-operator |
| 7 | campagne principale, référence ouverte, sûreté, traçabilité, contre-annotation humaine | lot 5 | annotateurs, CAH |
| 8 | mesures, courbes, rapport | lot 7 | python-engineer, code-reviewer |

Les lots 1, 3, 3b et 4 n'attendent aucun arbitrage et peuvent commencer. Le lot 2 se fait seulement s'il reste
peu coûteux ; il n'est pas une condition du rapport.

## 10. Fichiers de ce document

- `docs/mesures/ETUDE_LIGNES_DE_BASE_2012.md` : licences (plongements, reclasseurs, LLM, BM25) et travaux antérieurs sur
  Iconclass à partir de texte, vérifiés le 20/12.
- Profil des familles de c5 (§ 6.2) : `profil_familles.py`, `.json`, `.md`, tirés de la copie privée de c5 ; branche
  `donnees/banc-graphes`, dossier `etudes_2012/banc_comparatif/`, et copie dans les fichiers du projet
  (`banc_comparatif_2012/`). Contrôles : 75 945 couples E7 concordants avec `couples.jsonl` ; 283 jugés en E7, 50 hors E7.
  Note : un couple c5 est identifié par (langue, fiche, notation, **type de texte**), une même fiche existant sous plusieurs
  types.

## 11. Questions pour la propriétaire

Seules celles qui changent une garantie, engagent une dépense ou demandent une décision :

- **QC-1 : tranchée le 22/12 par la propriétaire, deux niveaux** (§ 7.2) : niveau B, borne unilatérale ≥ 0,92 (repère :
  au plus 9 erreurs sur 200) ; niveau A, borne ≥ 0,95 (repère : au plus 4 sur 200). Bornes calculées selon le plan
  (§ 7.3). Contre-annotation par un modèle pour l'instant, plancher de 40 par famille et par langue au pilote (§ 7.4).
  Historique des seuils au § 7.2 ; proposition du 22/12 : `QC1_PROPOSITION_SEUILS_2212.md`.
- **QC-2 (codage direct par LLM)** : **tranchée** le 20/12 par le recentrage : facultatif et secondaire, aucun chantier
  coûteux ; L4 sort du programme (§ 2.6).
- **QC-3 (ICARUS, volume potentiel).** Le jeu ICARUS (Zenodo, CC BY 4.0 au niveau de l'enregistrement, titres et notations
  Iconclass de 19 collections) pourrait estimer la fréquence réelle des familles (critère V) hors de nos textes. La licence
  des métadonnées de chaque collection n'est pas vérifiée. Proposition : l'employer seulement pour des fréquences agrégées
  par famille, sans republier de titre, après vérification des licences par collection.
- **QC-4 : tranchée le 25/12 par la propriétaire, planchers adoptés** (§ 7.6). Proposition du 24/12 : les planchers de rappel certifié, de couverture et de volume par jalon (§ 7.6) :
  J1 ≥ 0,10 / 25 % / 400 ; J2 ≥ 0,20 / 45 % / 750 ; V1 ≥ 0,25 / 55 % / 1 000 codes justes pour 1 000 notices, la précision
  restant au niveau B puis A. Options : les adopter ; les relever (V1 à 0,35, haut de l'estimation de l'audit) ; ne fixer
  que la V1 et publier les jalons sans plancher.
