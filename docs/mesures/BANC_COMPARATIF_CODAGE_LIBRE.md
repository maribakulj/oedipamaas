# Banc comparatif du codage libre : Oedipamaas et des approches simples (protocole, version 0.1)

Document de l'orchestrateur, du 20/12. **Aucune mesure n'est faite ici.** Le protocole, les courbes à produire et les
critères de qualification sont écrits **avant** toute exécution des lignes de base, tout tirage et toute annotation. Ils
ne se modifieront pas d'après les résultats. Un écart de mise en œuvre sera consigné au journal de la campagne, avec sa
raison, sans effacer cette version.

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

**Les questions**, dans l'ordre de leur importance pour la production de données d'entraînement :

- **Q1 (apport à couverture égale).** À nombre égal de codes émis par texte, Oedipamaas est-il plus précis qu'une approche
  simple ? À précision égale, produit-il plus de codes justes ?
- **Q2 (valeur de la qualification).** Les statuts, les usages et les filtres du moteur séparent-ils les codes justes des
  faux mieux qu'un score de similarité ? Autrement dit : le moteur sait-il quand il a raison ?
- **Q3 (sûreté).** Sur les négations, les absences, les variantes et les textes négatifs, combien de codes faux chaque
  système émet-il ?
- **Q4 (traçabilité).** Parmi les codes justes, quelle part repose sur une preuve qui donne **la bonne raison** ?
- **Q5 (familles).** Dans quelles familles de notations le moteur a-t-il, ou peut-il atteindre, une précision, un volume
  et un coût compatibles avec la production de données d'entraînement ?
- **Q6 (omissions).** Quels codes justes le moteur manque-t-il, et à quelle étape (compilation, K, lecteur, noyau,
  sélection) ?

**Les interdits :**

- Aucune ligne de base ne devient une dépendance du moteur, un générateur obligatoire de candidats, ni une référence de
  vérité. Un composant externe ne sert qu'à mesurer.
- Aucun réglage du moteur, de K, des lignes de base ou des seuils sur les textes annotés du banc. Les paramètres des lignes
  de base sont fixés au § 2, ou réglés sur une partition de réglage séparée (§ 3.3).
- Aucune référence scellée ni le jeu indépendant ne sont ouverts (`docs/ORGANISATION_AGENTS.md`, § 3). Ce banc est un
  banc de **développement**. La qualification renforcée (§ 7) se mesure plus tard, sur un jeu indépendant, une seule fois.
- Le résultat d'une ligne de base sur une famille est **un signal sur la représentation de cette famille**, non une raison
  d'adopter la ligne de base (`QUALIFICATION_SEMANTIQUE.md`, § 5). Le banc mesure ce que le raisonnement formel apporte ;
  il ne cherche pas un remplaçant.

**Les cinq fidélités du § 1.** Le banc mesure directement la **pertinence empirique** des codes (juste ou faux, pour
tous les systèmes) et leur **exploitabilité** pour l'entraînement (§ 7). Les trois autres fidélités ne valent que pour le
moteur ; elles servent à **attribuer** ses erreurs et ses omissions (§ 5.6) : fidélité de la compilation au libellé et à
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
(`ETUDE_LIGNES_DE_BASE_2012.md`, § 1).

### 2.5 L3 : classement contextuel

Les 100 premières notations de L1b et de L2 fusionnées par rang réciproque (RRF, k = 60), puis reclassées par un
reclasseur croisé multilingue : **bge-reranker-v2-m3** (Apache 2.0). Le texte entier est le contexte. L3 est la meilleure
approche simple sans structure du banc.

### 2.6 L4 : codage direct par LLM hors ligne (facultatif, soumis à la question QC-2)

Un LLM à poids ouverts sous Apache 2.0, exécuté **localement** (Mistral Small 3.2 ou Qwen3.5 de taille comparable, choisi
avant mesure), reçoit le texte et les 50 premières notations de L3 avec leurs libellés, et rend les notations qu'il juge
justifiées, avec un score déclaré. Sortie contrôlée contre l'univers ; une notation inventée est comptée comme erreur de
format, pas comme code. Température 0, consigne figée et publiée. Variante sans liste (génération libre de notations) :
seulement en analyse secondaire, à cause des notations inventées.

**Deux risques déclarés.** (a) Les annotateurs du banc sont des agents fondés sur un LLM : ils pourraient être plus
indulgents envers des codes produits par un LLM. Le contrôle est au § 4.4. (b) Un service distant (par exemple une API)
ferait sortir les textes de l'environnement : **exclu** sans décision de la propriétaire, à cause des licences des textes
(Joconde) et du coût.

### 2.7 Les hybrides, qui isolent l'apport du raisonnement

| hybride | définition | ce qu'il isole |
|---|---|---|
| H1 | les codes de L3, restreints à ceux que le moteur conclut (O-tout) | le moteur comme filtre d'admissibilité : à classement égal, que retire le raisonnement ? |
| H2 | les codes de O-tout, ordonnés par le score de L3 | le classement : la surgénération du moteur se corrige-t-elle par un simple classement ? |
| H3 | les codes de L3, restreints aux notations que K sait compiler | la couverture de la compilation, sans le raisonnement par texte |

**L'univers des notations.** Deux univers, rapportés tous les deux :
- **U-K** : les notations pour lesquelles K a une requête compilée. Toutes les comparaisons de Q1 à Q4 se font dans U-K,
  pour que l'écart ne tienne pas à la couverture de la compilation.
- **U-tout** : toutes les notations Iconclass de la version des données employée, sauf les clés (`+`) et les notations à
  texte libre entre parenthèses, que seules les lignes de base pourraient proposer sans contrôle. Les codes de U-tout hors
  U-K sont des **omissions de compilation** du moteur (§ 5.6).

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
nombre de textes est réduit **avant** le tirage, jamais les profondeurs.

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
dont l'intervalle exclut zéro entre L4 et les autres systèmes est un biais déclaré ; il est rapporté avec les résultats
de L4, qui deviennent alors descriptifs.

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

1. ΔP entre O-c et L3 **au même N** (le seuil de L3 qui donne le N de O-c dans chaque texte, en moyenne) ; par langue ;
2. ΔP entre O-rang et L3 au même N ; par langue ;
3. ΔJ entre O (meilleure vue déclarée avant mesure : O-c en français, O-rang en anglais, d'après c5) et L3 **à la même
   précision** ;
4. ΔP entre H1 et L3 au même N (apport du moteur comme filtre) ;
5. ΔP entre H2 et O-tout au même N (apport d'un classement au moteur) ;
6. **Q2, séparation** : aire sous la courbe ROC du score ordinal du moteur contre celle du score de L3, sur les mêmes
   couples jugés ;
7. **Q3, sûreté** : taux de codes faux sur les entités niées, absentes ou modalisées (§ 4.5), O-c contre L3 ;
8. **Q4, traçabilité** : part des justes du moteur dont la preuve donne la bonne raison (§ 4.6).

Intervalles : bootstrap stratifié par texte (10 000 tirages, graine 20261220). **Dans une strate sans juste observé**, le
bootstrap est dégénéré (c5, § 3) : on donne en plus la borne exacte de Clopper-Pearson par strate et une borne combinée
par la méthode de Wilson pondérée ; aucune strate ne reçoit un intervalle de largeur nulle. L'incertitude sur la
proportion de justes conservés par un filtre (J du filtre / J de O-tout) est estimée par le même bootstrap (§ 5 de la
demande).

### 4.4 Le coût de production

- **Calcul** : temps CPU par texte (médiane, 95e centile), mémoire, sur un matériel décrit ; coût unique de construction
  (K, index BM25, plongements des notations).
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

### 7.2 Les critères proposés (seuils à décider par la propriétaire, QC-1)

Une famille est qualifiée pour la production dans une langue et un genre si **tous** ces critères tiennent :

| n° | critère | seuil proposé |
|---|---|---|
| R1 | **précision stricte** (`trop_generale` compté faux) de la vue retenue | borne inférieure unilatérale à 95 % (Clopper-Pearson, ou bootstrap par texte si plus prudent) ≥ **0,95**, sur au moins **150** codes jugés |
| R2 | **précision par genre** | aucun genre de texte avec une borne inférieure < 0,90 ; un genre trop peu représenté est exclu de la qualification, non agrégé |
| R3 | **sûreté** | codes faux de la famille sur le sous-banc de sûreté : borne supérieure à 95 % ≤ **2 pour 100 textes** |
| R4 | **traçabilité** | au moins **90 %** des justes échantillonnés ont une preuve « bonne raison » (borne inférieure ≥ 0,80) |
| R5 | **contrôle humain** | règle CAH.Q10 non déclenchée sur la famille (borne basse à 95 % du taux d'erreur des accords d'agents ≤ 5 %) ; intervalles publiés dans tous les cas |
| R6 | **volume utile** | au moins **20 codes justes par 1 000 descriptions** du genre visé ; sinon la famille est qualifiable mais non prioritaire |
| R7 | **non-domination** | aucune ligne de base n'a, au même nombre de codes, une précision supérieure dont l'intervalle de différence exclut zéro ; si c'est le cas, la qualification est suspendue et un diagnostic de la famille ouvert |
| R8 | **exploitabilité** | les codes versés sont exploitables au sens du moteur, ou la vue retenue est explicitement déclarée comme exception par la propriétaire ; aucun code dont la certification dépend d'un alias réfuté (C_E, QB5-1) |
| R9 | **reproductibilité** | état du moteur, K, ressources et modèles archivés avec empreintes ; restauration vérifiée dans un environnement distinct (§ 8) |

Calcul indicatif pour R1 : avec 150 codes jugés, la borne unilatérale de Clopper-Pearson atteint 0,95 avec au plus
**2** erreurs (0,959 ; 3 erreurs donnent 0,949) ; avec 300 codes, avec au plus **8** (0,952). Le seuil de 0,95 suit le critère de réception du cahier
(`PLAN_V1.md` § 3) ; il est plus strict, puisqu'il porte sur la borne et non sur la valeur estimée, parce qu'un code faux
dans des données d'entraînement se propage sans être revu.

### 7.3 Ce qui n'est pas un critère

Aucun critère ne porte sur le rappel global : une famille peut être qualifiée avec un rappel modeste, à condition que les
omissions soient **mesurées et rapportées** (le rappel conditionne le volume, R6, et la représentativité des données, qui
fait l'objet d'un compte rendu, pas d'un seuil). Le rang d'une notation ne sert jamais à exclure définitivement un code
(SEL.Q3).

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

- **L0 à L4, hybrides, mise en commun, mesures** : Python, dans un dossier d'outils expérimentaux séparé
  (`outils/comparaisons/`). Justification : expérimentation et mesure (catégorie admise), **indépendance** des lignes de
  base envers le moteur (elles ne doivent partager aucun code de raisonnement avec lui), et dépendance à des bibliothèques
  d'inférence neuronale (plongements, reclasseurs, LLM locaux) qui n'existent pas en Prolog. Le moteur ne dépend d'aucun de
  ces outils.
- **Score ordinal du moteur, attribution des omissions (§ 4.7), univers U-K** : Prolog. Ces outils lisent les traces, les
  requêtes compilées et K ; ils relèvent des interfaces natives du moteur.

### 9.2 Les lots

| lot | contenu | dépend de | rôle |
|---|---|---|---|
| 0 | ce protocole | — | orchestrateur |
| 1 | format commun de sortie ; L0 et L1 ; univers U-tout ; tests d'après le § 2 | — | python-engineer, test-engineer |
| 2 | L2 et L3 (poids téléchargés, empreintes) | lot 1 ; accès réseau aux dépôts de modèles | python-engineer |
| 3 | exécution de O sur T-c5 (300 s et 3 600 s) ; score ordinal ; U-K | — | prolog-engineer |
| 4 | outil d'attribution des omissions | lot 3 | prolog-engineer, revue ciblée |
| 5 | pool, tirage, feuilles, pilote d'annotation (T-c5) | lots 1 à 3 | python-engineer, semantic-annotator ×2, semantic-auditor |
| 6 | T-réel : tirage après la liste d'empreintes de la qualification | SEL.Q4 | data-operator |
| 7 | campagne principale, référence ouverte, sûreté, traçabilité, contre-annotation humaine | lot 5 | annotateurs, CAH |
| 8 | mesures, courbes, rapport | lot 7 | python-engineer, code-reviewer |
| L4 | codage direct par LLM local | QC-2 | python-engineer |

Les lots 1, 3 et 4 n'attendent aucun arbitrage et peuvent commencer.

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

- **QC-1 (seuils de la qualification renforcée, § 7.2).** Les seuils proposés (R1 : borne ≥ 0,95 sur au moins 150 codes, soit au plus 2 erreurs sur 150 ; R3 :
  2 faux pour 100 textes ; R4 : 90 % ; R6 : 20 justes pour 1 000 descriptions) conviennent-ils, ou faut-il les durcir ou les
  assouplir ? Ils doivent être fixés avant la mesure sur le jeu indépendant ; ils ne bloquent pas le banc de développement.
- **QC-2 (codage direct par LLM, § 2.6).** (a) LLM local à poids ouverts sous Apache 2.0, sur CPU ou sur une machine à GPU
  louée (dépense à chiffrer) ; (b) pas de LLM, le banc s'arrête à L3 ; (c) un service distant, exclu par défaut à cause des
  licences des textes. Proposition : (a) si une machine adaptée est disponible, sinon (b).
- **QC-3 (ICARUS, volume potentiel).** Le jeu ICARUS (Zenodo, CC BY 4.0 au niveau de l'enregistrement, titres et notations
  Iconclass de 19 collections) pourrait estimer la fréquence réelle des familles (critère V) hors de nos textes. La licence
  des métadonnées de chaque collection n'est pas vérifiée. Proposition : l'employer seulement pour des fréquences agrégées
  par famille, sans republier de titre, après vérification des licences par collection.
