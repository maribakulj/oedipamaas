# Campagne c5 suivante et mesure du rappel de bout en bout : protocole (projet 0.3)

> Statut : **projet, non figé.** Il se fige (version 1.0, empreinte publiée) avant le premier tirage, et rien ne s'y
> modifie ensuite d'après les sorties du moteur. Il répond aux arbitrages de la propriétaire du 20/12, § 5 (campagne
> suivante, omissions et rappel), § 6 (« qualifier sans retirer » reste la baseline lexicale) et § 11 (reproductibilité).
> Ces arbitrages sont inscrits à la section XIV de `docs/REGISTRE_DECISIONS.md` ; ce document y renvoie et n'en reformule
> aucun. Il prolonge `CAMPAGNE_C5_1912.md` (protocole du 19/12) et `CAMPAGNE_C5_1912_RESULTATS.md`, dont il corrige les
> limites.

## 0. Ce que ce protocole ne fait pas

- Il n'ouvre ni référence scellée, ni jeu indépendant, ni leurs scripts de construction (`docs/ORGANISATION_AGENTS.md`,
  § 3). Le banc de développement (216 cas) et ses références de développement sont ouverts au développement.
- Il ne fait d'aucun filtre une politique : la vue (c) et le rang de traduction sont mesurés comme **lectures** d'un même
  calcul intégral, qui reste produit et archivé en entier.
- Il n'intègre aucune variante à K de production ; une ablation sur K se fait dans un K d'essai nommé.

## 1. Correspondance avec les demandes du 20/12

| demande (§ 5) | section |
|---|---|
| corriger les intervalles dégénérés dans les strates sans code juste observé | 5 |
| incertitude sur la proportion de codes justes conservés | 6 |
| distinguer abstention et correction effective des connaissances | 7 |
| ensemble commun de textes à exécution complète, effets du délai isolés | 4 |
| cohérence des dénombrements et des estimateurs | 8 |
| séparation du titre et genres documentaires, en ablations distinctes | 2, 3 |
| ventilation par langue, genre, famille de notations, nature des appuis | 9 |
| mesure explicite des omissions et du rappel de bout en bout, attribuée à la compilation, à K, au lecteur, au noyau ou à la sélection | 10 |
| identité des états, reproductibilité (§ 11) | 11 |

## 2. États et ablations

La chaîne du 19/12 (E0 6c9eadb … E7 853b607) est gardée ; ses sorties archivées servent sans rejeu, après contrôle
d'empreinte (§ 11). S'y ajoutent :

| état | commit | ce qui change par rapport à l'état de référence | référence |
|---|---|---|---|
| E8 (D0) | ec1dec2b (#62) | le titre est une déclaration, hors du processus de figure | E7 |
| E9 (D0-b, D-r) | b35d32f4 (#63) | genres non descriptifs et récit rapporté, mode non strict par défaut | E8 |
| E9-strict | b35d32f4, `--strict` | genre déclaré lu strictement | E9 |
| E10 | tête de `main` au gel | tout ce qui suit #63 (dont #64) | E9 |

- **Distinction des ablations.** D0 et D0-b sont mesurés séparément : E8 contre E7 isole le titre, E9 contre E8 isole les
  genres et le récit rapporté. Si l'implémentation permet de désactiver D-r seul (option déclarée, sans modification de
  code), une ablation E9 sans D-r est ajoutée ; sinon, D0-b et D-r restent confondus et c'est écrit.
- **Entrées.** Une ablation n'a d'effet que si l'entrée porte ce qu'elle traite. Les textes comparables au 14/12 n'ont ni
  titre ni genre autre que `description` : sur eux, E8 et E9 doivent rendre les mêmes couples que E7, ce qui est un
  **contrôle**, pas une mesure. L'effet du titre et des genres se mesure sur la population P-réel (§ 3), dont chaque
  document est soumis deux fois : avec le titre en champ séparé et le genre déclaré d'après la source, puis avec le
  titre concaténé au texte et le genre `inconnu`.
- **Filtres.** Lectures mesurées sur chaque état, sans en faire une sortie par défaut : A-c (vue (c)), A-pref (rang de
  traduction), A-lex (« qualifier sans retirer » : la variante qui retire est une ablation, jamais une politique),
  A-cert, A-renf.
- **Réglages.** Ceux de la baseline (délai de mur 300 s, pas 1, 200 fiches), plus le second passage du § 4.

## 3. Populations

- **P-comp** : les textes de la baseline du 14/12 retrouvés le 19/12 (fr 300, en indéterminé 100 ; les 200 textes
  anglais positifs et négatifs sont perdus et le restent). Elle garantit la comparabilité avec le 14/12 et le 19/12.
- **P-réel** : une partition du réservoir SEL v2 (`campagnes_1912/sel_jeu/reservoir_v2/`), disjointe du jeu SEL :
  - partition déterministe par SHA-256(« c5-reel-v1 » ‖ identifiant), publiée avant tirage ;
  - exclusion des quasi-doublons (inclusion de 5-grammes ≥ 0,5) avec tout texte du jeu SEL et, dès que la liste existe,
    avec les empreintes normalisées côté qualification (§ 8, Q4 du 20/12) ;
  - cinq strates : langue × genre de source (fr : notice Joconde, description Palissy ; en : étiquette AIC, étiquette
    Cleveland, description visuelle) ; 40 textes par strate, soit 200 textes ;
  - un titre non vide est exigé (ablation D0) ; il est repris **tel quel** dans le fichier brut de la source quand le
    réservoir ne l'a pas (Palissy, descriptions visuelles), avec sa provenance ; un titre qui n'est qu'un nom d'objet est
    gardé et marqué (`titre_nom_objet`, règle mécanique, borne basse) ;
  - construite le 22/12 : `campagnes_2012/c5_suivante/p_reel/` (manifeste, empreintes) ; le futur jeu SEL principal
    exclut P-réel et ses quasi-doublons ;
  - les textes français restent en conservation privée (réserve POP) ; seuls leurs identifiants et empreintes sont
    archivés publiquement.
- Le **genre** est celui de la source, jamais celui que le moteur infère.

## 4. Ensemble commun et délai

- **Ensemble commun C** : les textes exécutés jusqu'au bout dans **tous** les états comparés, au délai de 300 s. Toutes
  les comparaisons entre états se font sur C ; les textes hors de C sont comptés et listés par état.
- **Second passage** : les textes interrompus dans au moins un état sont rejoués dans tous les états avec un délai de
  3 600 s. L'**effet du délai** est la différence, sur ces textes, entre le passage à 300 s et celui à 3 600 s, dans un
  même état. L'**effet du code** est mesuré sur C, et sur les textes complets à 3 600 s dans tous les états. Un gain qui
  n'apparaît qu'en dehors de C est déclaré « non départagé entre code et délai » (comme le texte de E6 le 19/12).
- Le temps de mur, le temps processeur et le pic de mémoire sont relevés par texte et par état. La machine, le nombre de
  processus parallèles et la limite de mémoire sont les mêmes pour tous les états, et notés au manifeste.

## 5. Estimateurs et intervalles

> Révisé le 20/12 (projet 0.2) après validation par simulation sur les données du 19/12
> (`campagnes_2012/c5_suivante/mesure_v2/`, `RESULTATS_V2.md` § 0). La méthode Beta de Jeffreys du projet 0.1 échoue
> (couverture minimale 42,6 %), comme Korn-Graubard (62,5 %), Wilson à taille effective (60,5 %) et le bootstrap. Ces
> échecs viennent du plan du 19/12 : en français, 20 couples tirés pour une strate de 72 % du volume.

- **Plan** : population union des couples, strates appartenance × S1/S2 × cellules de pondération, graine publiée ;
  **taille par strate calculée avant tirage** par `allouer_echantillon.py`, avec trois critères :
  - (a) dans toute strate de plus de 5 % du volume, P(aucun juste observé | taux 2 %) ≤ 5 % ;
  - (b) couverture simulée de l'intervalle approché (Korn-Graubard) ≥ 93 % dans tous les scénarios ;
  - (c) demi-largeur de l'intervalle garanti au plus égale à l'objectif retenu par la propriétaire (§ 12).
  Les couples déjà jugés le 19/12 comptent dans l'échantillon de leur strate.
- **Estimation principale** : proportion de Horvitz-Thompson par langue, rapport des justes estimés aux couples jugés.
- **Intervalle principal** : Clopper-Pearson **simultané** par strate (niveau 1 − α/H, Bonferroni), combiné par les poids
  de volume, étendu aux indécidables par un second Clopper-Pearson simultané sur la part de couples jugés. Sa couverture
  est garantie par construction (simulée : ≥ 99,9 %). La forme sans indécidables est publiée à côté.
- **Intervalles approchés** (Korn-Graubard, bootstrap par texte) : publiés à titre indicatif, avec leur couverture
  simulée ; jamais cités comme intervalles à 95 % sans cette validation.
- **Par strate** : Clopper-Pearson ; avec 0 juste sur n, borne haute 1 − 0,025^(1/n), publiée.
- **Validation** avant usage, par simulation sur des populations synthétiques aux strates de la campagne (taux vrais de 0 ;
  0,5 % ; 2 % ; 10 %, homogènes ou réalistes). Critère : couverture ≥ 95 % pour l'intervalle garanti, estimation
  ponctuelle toujours dans l'intervalle. Un échec bloque la publication et remonte.
- **Comparaisons entre états** : là où deux états ont les mêmes couples sur l'ensemble commun, la différence est nulle
  exactement (dénombrement), sans intervalle. Là où ils diffèrent, la différence porte sur les seuls couples changés,
  tirés en entier quand ils sont peu nombreux.
- **Effet de grappe** : la garantie est de plan de sondage (tirage simple dans chaque cellule). La dépendance entre
  couples d'un même texte est décrite par le bootstrap par texte, publié en secondaire.

## 6. Proportion de codes justes conservés par un filtre

Le 19/12, « aucun juste observé dans l'échantillon des couples écartés » a été lu comme « aucune perte ». Cette lecture
est retirée : ne rien observer ne borne la perte qu'au niveau de la taille de l'échantillon.

- **Grandeur** : R_f = J_garde / (J_garde + J_ecarte), par filtre f et par langue.
- **Échantillon des écartés** : un tirage propre dans les couples que f écarte, stratifié par nature d'appui (§ 9), avec
  sur-représentation des strates où un juste est le plus plausible (appui lexical direct, famille déjà présente parmi
  les couples gardés du texte) ; les poids de Horvitz-Thompson corrigent ce choix.
- **Intervalle** : Korn-Graubard sur J_garde et J_ecarte séparément, puis encadrement monotone
  (R_bas = J_garde,bas / (J_garde,bas + J_ecarte,haut)) ; couverture simulée ≥ 96,9 % sur 35 scénarios. La borne basse de
  R_f est le résultat publié, avec J_ecarte maximal plausible en nombre de codes.
- **Taille** : pour démontrer R_f ≥ 0,75 sans juste écarté observé, il faut, d'après les effectifs du 19/12, environ
  1 100 écartés tirés pour A-c et 900 pour A-pref en français ; pour A-lex, plus de 65 000, hors de portée. La perte de
  A-lex ne se mesure donc que par le rappel R-B (§ 10), qui en donne une estimation indépendante.

## 7. Abstention et correction effective

Pour une transition S → S' sur l'ensemble commun C, les couples se partagent en gardés, retirés (S seul), ajoutés
(S' seul) et gardés avec un statut changé.

- **Identité comptable** : J(S') = J(S) − J_retirés + J_ajoutés ; N(S') = N(S) − N_retirés + N_ajoutés. Elle est
  vérifiée sur les estimations (§ 8).
- **Gain par abstention** : l'effet des retraits seuls, P_abst = (J − J_retirés) / (N − N_retirés).
- **Gain par ajout** : l'effet des ajouts seuls, P_ajout = (J + J_ajoutés) / (N + N_ajoutés).
- **Partage exact** de ΔP = P(S') − P(S) entre les deux : moyenne des deux ordres (valeur de Shapley à deux facteurs).
  La somme des deux parts est ΔP, sans résidu.
- **Correction effective des connaissances** : un couple ajouté et juste dont la preuve, dans S', emploie un élément de K
  modifié entre S et S' (différence des preuves, `codage_preuves.jsonl`). Un ajout juste sans élément de K modifié est
  attribué au lecteur ou au noyau, d'après le module modifié par la transition. Un **remplacement** est un couple faux
  retiré et un couple juste ajouté, sur le même texte et dans la même famille à deux caractères ; il est compté à part.
- **Justes par texte** : la variation de J par texte est publiée avec la précision, car une précision qui monte par
  abstention peut s'accompagner d'une perte de justes.

## 8. Contrôles de cohérence (bloquants)

Chaque contrôle est un test automatique du programme de mesure ; un échec arrête la publication.

1. Σ_h N_h = taille de la population union ; pour chaque état, le nombre de couples de la population = celui de
   `couples.jsonl` de l'état, texte par texte.
2. Un seul estimateur des justes : la somme des estimations par texte est égale à l'estimation d'ensemble, à l'arrondi
   flottant près. L'écart de 3 % du 19/12 (M-1) vient de deux définitions différentes ; une seule est gardée, l'autre
   est supprimée du rapport et la différence expliquée.
3. Identité comptable du § 7 pour chaque transition.
4. Moyenne des répliques bootstrap à moins d'une demi-largeur d'intervalle de l'estimation ponctuelle.
5. Chaque couple tiré appartient à sa strate dans la population reconstruite ; chaque jugement porte sur un couple tiré.
6. Les comptes d'une ablation qui ne touche pas l'entrée (E8, E9 sur P-comp) sont égaux à ceux de l'état de référence,
   et les couples aussi, octet pour octet après normalisation (§ 11).

## 9. Ventilations

Chaque grandeur des § 5 à 7 est publiée par :

- **langue** : fr, en ;
- **genre** : genre de source sur P-réel ; P-comp n'a qu'un genre ;
- **famille de notations** : premier chiffre d'Iconclass (0 à 9), et les deux premiers caractères quand l'effectif le
  permet ; les notations à nom (crochets, parenthèses) et les clés forment des familles à part ;
- **nature de l'appui**, lue dans la preuve, une seule par couple selon cet ordre :
  1. nom propre (tranche 2) ;
  2. appui lexical direct dans la langue du texte (règle b2) ;
  3. traduction par une ressource nommée (DBnary, WOLF, OMW), avec son rang ;
  4. relation de K (hyperonymie, inclusion) ;
  5. postulat ou hypothèse.

Une cellule de moins de 20 couples jugés est publiée avec son intervalle et sans commentaire comparatif.

## 9 bis. Validité sémantique et exploitabilité par famille (22/12)

La propriétaire demande que les résultats montrent des gains effectifs de validité sémantique et d'exploitabilité, et non
un nombre de tests ou de conclusions démontrées. La campagne mesure donc, en plus des grandeurs d'ensemble :

- **Familles candidates** : au plus quatre familles N3 par langue, prises dans le classement du banc comparatif
  (`BANC_COMPARATIF_CODAGE_LIBRE.md`, § 6), sans en choisir d'après les sorties des nouveaux états.
- **Sur-tirage** : dans chaque famille candidate, et dans la meilleure vue de lecture de E7 pour cette famille, une strate
  propre tirée jusqu'à 150 couples jugés (ou la strate entière) ; les poids corrigent ce sur-tirage pour les grandeurs
  d'ensemble.
- **Validité sémantique** : la précision de la famille dans cette vue, avec son intervalle de Clopper-Pearson, et la part
  de codes justes à la bonne spécificité (ni trop générale, ni trop précise). Ce sont les grandeurs du critère R1 du banc
  comparatif, que celui-ci reprend.
- **Exploitabilité** : codes justes et bien spécifiques par texte et pour 1 000 descriptions (critère R6), et leur coût en
  temps processeur (`docs/MESURE_ETAPES.md`) : secondes par annotation exploitable et coût pour 1 000 annotations
  exploitables.
- **Gain** : la différence de ces grandeurs entre E7 et l'état le plus récent, sur les mêmes textes et les mêmes jugements
  (un couple présent dans les deux états a le même jugement). Un gain n'est annoncé que si l'intervalle de la différence
  exclut 0.

## 10. Rappel de bout en bout et omissions

Le rappel est la part des codes qu'un texte justifie et que le moteur produit. Il se mesure par deux instruments
complémentaires, puis chaque omission est attribuée à une étape.

### 10.1 R-A : instruments déterministes (révisé le 20/12)

Le projet 0.1 prévoyait un code attendu par paire du banc de développement. C'était une erreur : les définitions de ce
banc sont inventées et n'ont pas de notation Iconclass (`docs/BANCS_PHASE1.md` ; `outils/bancs/adaptateur_scene.pl`).
R-A se fait donc avec deux instruments, sans annotation :

- **R-A1, fiches de P-comp.** Chaque texte positif de P-comp a été écrit pour une fiche qui porte une notation. Cette
  notation est le code attendu, **sous l'hypothèse déclarée** que le texte positif la justifie (hypothèse non vérifiée ;
  R-B la contrôle sur son échantillon). Un code attendu est **retrouvé** si le codage libre de l'état le produit, quel
  que soit le statut ; **retrouvé en amont** si un ancêtre strict est produit ; **omis** sinon. Les sorties de E0 à E7
  existent : aucun nouveau codage n'est nécessaire. L'anglais positif est perdu : R-A1 est français seulement.
- **R-A2, banc de développement en requête fermée.** 216 cas, 1 494 textes, référence de développement v3.2 (SHA-256
  `6c7e243d…`). Les omissions de la requête fermée (référence `etablie`, moteur non `etablie`) sont attribuées par les
  règles 0 à 4 du § 10.3, sur l'état E7 puis sur la tête de `main`, en comparaison des 250 / 238 omissions du bilan 0.4.
  Il ne mesure pas la sélection du codage libre.
- Ces instruments sont construits : leur rappel ne s'étend pas à une population. Ils servent à attribuer les omissions
  et à suivre les états.

### 10.2 R-B : référence ouverte sur un échantillon de textes

- **Échantillon** : 60 textes de P-comp (40 fr, 20 en) et 60 de P-réel (12 par strate), tirés avant toute sortie des
  nouveaux états.
- **Partition (23/12).** Les deux moitiés n'ont pas le même statut :
  - la moitié P-comp est **exploratoire**. Ses omissions, notation par notation, sont remises au développement (correction
    des définitions compilées). Elle mesure le suivi des états, pas un gain indépendant ;
  - la moitié P-réel est **réservée**. Sa référence est construite, mais aucune sortie de moteur n'y est comparée, et rien
    n'en est montré au développement, avant la mesure du gain. Elle sert alors une seule fois, sur l'état corrigé et sur
    l'état de départ (E11). Si elle est ouverte plus tôt, elle devient exploratoire et c'est écrit.
- **Provenance des jugements.** Chaque référence porte sa provenance : « annotation par agents, adjugée », ou « contre-
  annotation par modèle, en contexte séparé et à l'aveugle » (décision de la propriétaire du 22/12 : pas d'annotateur
  humain pour le moment). Aucune n'est présentée comme une validation humaine.
- **Phase 1, annotation ouverte et aveugle** : pour chaque texte, la liste des notations que le texte justifie, cherchées
  dans Iconclass (`/home/user/donnees/iconclass-data`) sans aucune sortie de moteur ; deux annotateurs indépendants, puis
  adjudication (F-22 b : première lecture scellée).
- **Phase 2, jugement d'un regroupement** : l'union des couples de tous les états et lectures (filtres compris), et des
  approches simples du banc comparatif (`BANC_COMPARATIF_CODAGE_LIBRE.md`, PR #68) quand elles existent, moins les notations déjà
  listées en phase 1. Les éléments sont mélangés, sans origine, sans statut et sans preuve ; même consigne de jugement
  que le 19/12, avec la spécificité.
- **Référence** = notations justes de phase 1 ∪ notations justes de phase 2. Rappel = codes de la référence produits par
  l'état ÷ codes de la référence, par texte puis en moyenne pondérée (grappe = texte ; bootstrap par texte). Rappel
  exact et rappel en amont (ancêtre) publiés séparément.
- **Incomplétude** : la part de la référence trouvée seulement en phase 1 (absente de tout regroupement) mesure ce que
  les systèmes ne proposent pas ; la part trouvée seulement en phase 2 mesure ce que l'annotation ouverte manque. Les
  codes qu'aucune des deux phases ne trouve ne sont pas mesurables ; c'est écrit avec le résultat.
- **Contre-annotation humaine** : R-B entre dans le dispositif CAH v2 (15 %, plancher 40, lecteur externe, Q10), comme
  P1 et c5 ; aucun engagement de tiers sans l'accord de la propriétaire.
- **Filtres** : un code de la référence produit par l'état mais écarté par un filtre est une perte de rappel du filtre.
  Cette estimation de la perte est indépendante de celle du § 6.

### 10.3 Attribution des omissions

Pour chaque code omis (r, t), une **requête fermée** de r sur t est posée à l'état (`outils/bancs/mesurer_moteur.py`, ou
l'outil Prolog qui le remplace), et les atomes de la requête compilée sont relevés. La cause est la première étape de la
chaîne qui échoue :

| ordre | cause | règle |
|---|---|---|
| 0 | hors portée | r n'a pas de définition compilable par principe (notation textuelle, clé non prise en charge, structure déclarée hors langage) |
| 1 | compilation | la définition de r n'est pas compilée en entier |
| 2 | K, lexicalisation | un mot candidat de la bonne sorte n'a aucun sens dans K |
| 2 | K, connaissances | les mots ont des sens, aucun n'atteint le type requis |
| 3 | lecteur | aucune assertion candidate de la bonne sorte dans le graphe du texte |
| 4 | noyau | tous les atomes sont satisfaits un à un, la requête fermée n'est pas établie (identité, structure, modalité, titre, genre, récit rapporté) |
| 5 | sélection, génération | la requête fermée conclut, le codage libre ne propose jamais r |
| 5 | sélection, budget ou délai | r est hors des 200 fiches, ou le texte est interrompu |
| 5 | sélection, filtre | r est produit, puis écarté par la lecture filtrée (lectures filtrées seulement) |
| — | mixte | plusieurs atomes manquent pour des causes différentes |
| — | non attribuée | aucune règle ne s'applique |

- **Outil** : `outils/mesure/requete_fermee.pl` (remplace le script de mesure 0.4, 0 écart sur R-A1). La cause 3
  (lecteur) n'est jamais donnée à un atome dont les candidats ne sont pas calculés (`candidats: null`) ou sont comptés
  plus strictement que par le noyau (`candidats_plus_stricts_que_le_noyau`) : ces atomes vont en « non attribuée », avec
  leur nombre. Une cause K n'est donnée qu'à un atome non satisfait.
- Trois lectures sont publiées : **première cause** (tableau), **ensemble des causes** (une omission mixte compte dans
  chacune), et lecture **stricte** pour K (tous les candidats sans sens) à côté de la lecture **littérale** (un seul
  suffit). L'écart entre elles est la sensibilité de l'attribution, qui était non chiffrée au bilan 0.4.
- Une omission de cause 4 ou 5 est relue par un agent qui n'a pas implémenté l'étape ; un désaccord remonte à
  l'orchestration.
- **Contrefactuels**, là où ils sont mécaniques : délai porté à 3 600 s (cause 5, budget ou délai) ; K d'essai où le sens
  manquant est ajouté pour l'omission seule (cause 2) ; jamais dans K de production.

## 11. Identité des états et reproductibilité

L'égalité des nombres de codes ne prouve pas que deux états sont identiques. Chaque état est identifié par :

- le commit et l'état du worktree (`git status` vide exigé) ;
- les empreintes de K (`empreinte_k`, `k.pl`), de la base (fichier par fichier) et de chaque ressource déclarée ;
- l'empreinte, par texte, des couples normalisés (notation, statut, nombre d'hypothèses, triés) et des preuves
  normalisées ;
- les réglages (délai, pas, budget, options, variables d'environnement lues par le moteur) et la machine.

Deux états sont dits **identiques en sortie** si les empreintes par texte des couples et des preuves sont égales sur C.
Un rejeu de E0 à E7 est **vérifié** à ce niveau, pas au niveau des comptes. Un document `REPRODUCTIBILITE.md`, archivé
avec la campagne, dit pour chaque artefact s'il est reproductible (et par quelle commande), restaurable seulement (archive
privée), ou perdu. Les archives suivent `outils/archives/` : archive privée complète, archive publique compatible avec les
licences, manifeste contrôlé, et test de restauration dans un répertoire distinct, avec rejeu d'une mesure.

**Condition d'exécution (22/12).** Deux exécutions du même état ont divergé sur 12 textes de 600 (`docs/CAMPAGNE_B_LOT1.md`,
choix des sens supposés). Aucun état n'est exécuté pour cette campagne avant que cette divergence soit expliquée. Chaque
état est exécuté **deux fois** sur P-comp et P-réel, sur la même machine, et les empreintes par texte des couples et des
preuves sont comparées :
- un texte complet dans les deux exécutions mais avec des empreintes différentes est un **défaut de déterminisme** : il est
  compté, la campagne s'arrête et l'écart remonte ;
- un texte complet dans une exécution et interrompu dans l'autre est un **effet du délai** : il est compté et sort de C.

## 12. Exécution

1. Programme de mesure corrigé (§ 5 à 9), avec les contrôles du § 8 et la validation de couverture du § 5, écrit et testé
   par des agents distincts. Python, comme l'outil de mesure du 19/12 : outil de mesure indépendant du moteur.
2. Construction de P-réel et des entrées doubles (titre, genre) ; exécution des états E8 à E10 sur P-comp et P-réel ;
   second passage au délai long.
3. R-A sur le banc de développement (sans annotation).
4. Gel du protocole (1.0), tirages, feuilles, annotations, adjudication.
5. R-B phase 1 puis phase 2 ; attribution des omissions.
6. Résultats, archives, test de restauration.

Les étapes 1 à 3 ne demandent aucun jugement et commencent avant le gel ; le gel précède tout tirage.

**Charge du tirage de précision** (`allocation.md`, couples à juger, P-comp seule, y compris ceux déjà jugés le 19/12) :

| objectif de demi-largeur (intervalle garanti) | fr | en | total | dont contre-annotation humaine à 15 % |
|---|---|---|---|---|
| 2 points | 7 108 | 2 801 | 9 909 | environ 1 490 |
| 3 points | 3 818 | 2 373 | 6 191 | environ 930 |
| 5 points | 1 256 | 883 | 2 139 | environ 320 |
| 19/12 (pour mémoire) | 235 | 99 | 334 | — |

Ces charges s'ajoutent à R-B (§ 10.2) et à l'échantillon des écartés (§ 6). **Objectif retenu le 22/12 : ± 5 points**
(choix de la coordination, en l'absence de réponse de la propriétaire qui a demandé de ne pas attendre les arbitrages non
bloquants ; elle peut le changer). La contre-annotation humaine (CAH v2, 15 %) est préparée sur cet échantillon, mais
aucun annotateur externe n'est engagé sans son accord (arbitrage du 20/12, § 7, Q4).

## 13. Limites connues dès maintenant

- P-comp a perdu ses 200 textes anglais positifs et négatifs ; l'anglais comparable n'est que la strate indéterminée.
- R-B mesure un rappel relatif à ce que deux annotateurs et les systèmes réunis trouvent ; il surestime le rappel vrai
  d'une quantité non mesurable.
- L'attribution est une règle d'ordre : une omission a souvent plusieurs causes, d'où les trois lectures.
- Le banc de développement a servi à concevoir le moteur : R-A n'est pas une mesure de généralisation.
