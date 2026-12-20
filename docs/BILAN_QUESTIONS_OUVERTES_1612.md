# Bilan numéroté des questions ouvertes (16/12) : O3, SEL, LIC, CAH

> **Document historique (20/12).** Ce bilan est conservé tel qu'il a été rédigé le 16/12 (PR #48, remplacée). La
> plupart de ses arbitrages A1 à A5 et plusieurs différés ont été tranchés le 20/12 (`docs/REGISTRE_DECISIONS.md`, § XIV).
> **L'état courant de chaque question est tenu dans le registre, « État des questions »** ; en cas d'écart, le registre
> fait foi.

Ce document répond à la demande de la propriétaire du 16/12 : regrouper les questions ouvertes des quatre études, et
distinguer trois sortes de questions :
- les décisions scientifiques structurantes ;
- les décisions juridiques ou opérationnelles ;
- les choix techniques que l'orchestrateur prend seul.

Pour chaque arbitrage, le document donne les résultats disponibles, les options, les conséquences, une recommandation
et les travaux bloqués.

Les décisions F-0 à F-30 (`docs/REGISTRE_DECISIONS.md`) ne sont pas soumises de nouveau. Aucun résultat nouveau ne les
remet substantiellement en cause. Le § 0.2 signale les deux points où une option de question rouvrirait l'une d'elles.

## 0. Sources, faits nouveaux, conventions

### 0.1 Sources

| sigle | document | version |
|---|---|---|
| O3 | `etudes_1512/o3_alignement_sens/ETUDE_O3.md`, § 6 (branche de données) | `c7e825da` |
| SEL | `docs/ETUDE_SELECTION_CONTEXTUELLE.md`, § 7 | main `3ff67955` |
| LIC | `etudes_1512/licences_o5_o6_d7/ETUDE_LICENCES.md`, § 8 (branche de données) | `c7e825da` |
| CAH | `docs/CONTRE_ANNOTATION_HUMAINE.md`, § 8 (PR #46, non fusionnée) | `b46dabbc` |

Les 43 questions sont extraites mot pour mot en fiches, avec leurs résultats et leurs options. Les fiches sont dans le
dossier de l'étude, hors dépôt de code. Les chiffres de ce document viennent des sources ; quand un chiffre est nouveau,
le document le dit.

**Effectif.** CAH compte 14 questions et non 12 : CAH.Q13 et CAH.Q14 existent. Le total est donc 10 + 10 + 9 + 14 = 43.

### 0.2 Faits nouveaux depuis les études

1. **Les fichiers des campagnes du 14/12 ne sont pas perdus.**
   - Ce que CAH § 1.2 et le constat D-10 tenaient pour perdu existe dans le conteneur de travail de l'orchestrateur :
     P1, P2a, P2b, X7.1, c5 (population, tirage, graine 20261214, manifeste), G0 et le banc de compilation (vague 0).
   - Cause : ces fichiers n'avaient jamais été poussés sur la branche de données. Les autres sessions travaillent dans
     des conteneurs distincts et ne les voyaient pas.
   - Ils sont en cours d'archivage, avec licences et cloisonnement contrôlés. Le rapport précis est
     `docs/CONSERVATION_CAMPAGNES_1412.md` (à venir).
   - Conséquences :
     - CAH.Q9 change de nature (§ 3, C12) ;
     - les effectifs de CAH, dits « à recalculer », peuvent maintenant l'être sur les fichiers ;
     - la phrase « fichiers perdus » de CAH § 1.2 et du bilan D-10 est à corriger.
2. **X7.1 existe déjà sur le développement** (`diagnostic_x71_dev`, double annotation adjugée). Résultats en lecture
   prudente, par appui :

   | | fr | en |
   |---|---|---|
   | E1 (« le mot n'a pas ce sens ») | 70 % | 3 % |
   | E2 (« hors contexte ») | 20 % | 69 % |

   - Codes faux : en français, 54 sur 81 n'ont que des preuves avec E1. En anglais, 61 sur 79 n'ont que des défauts E2
     ou K.
   - Le critère de X7.1 donne donc deux leviers différents :
     - en français, la lexicalisation de K, c'est-à-dire O3 et le chantier A ;
     - en anglais, la sélection contextuelle.
   - Cela confirme l'ordre VIII (1)–(3) pour le français et donne un argument pour avancer X7.0 en anglais.
   - Ce n'est pas encore la mesure sur le jeu indépendant que SEL prévoit.
3. **La prémisse de SEL.Q9 est inexacte** (§ 3, C8).
4. **La licence du fichier OMW dérivé du Wiktionnaire a été lue par LIC** : CC BY-SA 3.0 et GFDL, extraction de 2013.
   O3 l'écrivait « non vérifiée ». La divergence entre O3.Q5 et LIC est traitée en C5.
5. **Les prototypes O1, O2 et O3-A sont mesurés** (§ 1, A1).
   - Le levier mesuré sur les couples est la provenance (O2), non O3-A tel qu'il est spécifié.
   - Aucune règle mesurée n'atteint aujourd'hui une erreur démontrée ≤ 5 %.
   - Ces résultats changent la recommandation de A1.
6. **Options qui rouvriraient une décision** (signalées, non recommandées) :
   - LIC.Q1 (c) et LIC.Q4 (b) (renoncer aux ressources à partage à l'identique) rouvriraient F-16, parce que O3 repose
     sur DBnary et que DBnary français est déjà dans K ;
   - O3.Q3 (b) rouvrirait F-17.
   - Deux options sortent de la lettre de F-21 (b), et le document le dit à chaque fois :
     - CAH.Q12 (a) contre-annote moins que la lettre ;
     - CAH.Q3 (plancher, couverture totale) contre-annote plus.

### 0.3 Doublons

| doublon | traitement |
|---|---|
| CAH.Q11 = SEL.Q1 | une seule question, A2 |
| SEL.Q6 ≈ LIC.Q4 (LIC le déclare) | une seule question, A5 |
| O3.Q4 ≈ LIC.Q6 | O3.Q4 = explorer (C4), LIC.Q6 = seuil d'intégration (B3) |
| O3.Q8 | condition de garantie de A1 ; ses moyens humains relèvent de A2 |

### 0.4 Répartition

| groupe | nombre | questions |
|---|---|---|
| **A.** Arbitrages à rendre maintenant (§ 1) | 5 arbitrages, 17 questions | O3.Q1, O3.Q8 ; CAH.Q1, Q2, Q4, Q7, SEL.Q1 = CAH.Q11 ; CAH.Q3, Q10 ; SEL.Q4, Q5 ; LIC.Q1, LIC.Q4 = SEL.Q6 |
| **B.** Arbitrages différés, avec leur déclencheur (§ 2) | 10 arbitrages, 15 questions | O3.Q6, Q7, Q9 ; SEL.Q2, Q3, Q7, Q8 (conditions) ; LIC.Q2, Q3, Q5, Q6, Q8, Q9 ; CAH.Q6, Q12 |
| **C.** Choix techniques ou de statu quo pris par l'orchestrateur (§ 3) | 14 choix | O3.Q2, Q3, Q4, Q5, Q10 ; SEL.Q8 (noms), Q9, Q10 ; LIC.Q7 ; CAH.Q5, Q8, Q9, Q13, Q14 |

Les 43 questions sont toutes classées. SEL.Q8 apparaît dans B (les conditions) et dans C (le renommage). CAH.Q11 et
SEL.Q6 sont comptées avec leur doublon.

**Ce qu'aucune de ces questions ne bloque** :
- la récupération constructive du compilateur (lot 1 en cours) ;
- les prototypes O1, O2 et O3-A et leurs mesures M1 à M4 ;
- F-5 (a) et la mesure du protocole 1.3 ;
- la préparation de la nouvelle campagne de codage libre.

Le travail continue sans attendre les réponses.

---

## 1. Arbitrages à rendre maintenant

Ils sont rangés par effet sur l'objectif fixé le 16/12 : une amélioration mesurable de la précision et de la couverture
du codage libre.

### A1. Ce qu'une règle automatique peut retirer : « faux démontré » (O3.Q1, avec O3.Q8) — scientifique, structurant

**Question.** F-16 demande de distinguer les couples « démontrés faux » des couples incertains, et de ne pas garder
indéfiniment une erreur connue. Mais `SPECIFICATION_K.md` § 11.2 réserve `rejeté` à une relecture humaine nommée. Une
classe calculée par une règle (`refute`) peut-elle sortir un couple du calcul des hypothèses, ou seulement le
rétrograder ?

**Résultats disponibles.**
- Aucun signal isolé de la littérature n'atteint une précision qui mériterait le mot « démontré » : de 0,64 à 0,68 pour
  l'alignement par définition, de 74 à 90 % pour la triangulation (O3 § 2.4).
- Pour borner l'erreur à 5 % sans aucune erreur observée, il faut au moins 59 unités (O3 § 3.5).
- En français, 54 des 81 codes faux de c5 n'ont que des preuves où le mot n'a pas le sens (E1) (§ 0.2).
- **Prototypes O1, O2 et O3-A (16/12, résultat nouveau).** Les couples nominaux de K sont classés en Prolog, puis
  évalués par un évaluateur Python indépendant, qui retrouve d'abord à l'identique les chiffres de P1 du bilan.
  La moitié « évaluation » donne, en part de couples faux parmi les retenus (P1, intervalles par grappes sur le
  lemme) :

  | variante | couples faux | couples retenus | vrais perdus |
  |---|---|---|---|
  | K0 (K actuel, couples nominaux) | 63,5 % [58,0 ; 68,8] | 100 % | 0 |
  | O3-A, rétention R2 (retire `couple_non_soutenu`) | 63,1 % | 98,8 % | 0 |
  | **O2-r** (DBnary seulement par pivot monosémique) | **43,9 % [37,1 ; 50,9]** | 53 % | 21,9 % [14,8 ; 31,0] |
  | O3-A, rétention R3 | 13,1 % | 4,1 % | 91 % |

  Lecture :
  - L'écart O2-r − K0 est de −19,6 points [−25,1 ; −14,2].
  - O3-A tel qu'il est spécifié ne gagne presque rien en R2, et détruit la couverture en R3.
  - Le levier mesuré est la **provenance** (strates de P1) :

    | strate | couples faux |
    |---|---|
    | DBnary seul par casse repliée | 100 % [85,1 ; 100] |
    | DBnary seul par pivot à 4 synsets ou plus | 89,6 % [77,7 ; 95,5] |
    | DBnary seul par pivot à 2 ou 3 synsets | 64,8 % |
    | couples attestés par DBnary et WOLF ensemble | 31,7 % |

  - La classe `refute(casse)` a une précision de 93,9 % [80,4 ; 98,3] sur 33 unités P2b, puis de 27/27 [87,5 ; 100]
    sur la seconde moitié.
- **Conséquence chiffrée pour le seuil.** Avec le seuil proposé ci-dessous (erreur ≤ 5 % démontrée), **aucune** règle
  mesurée ne peut aujourd'hui retirer quoi que ce soit :
  - seule la casse repliée en approche, et il faut plus d'unités ;
  - O2-r retire 99 couples faux contre 24 vrais : son erreur de retrait est d'environ 20 %.
- Ces mesures portent sur les couples, non sur les codes. L'effet sur le codage libre (M5) se mesure dans la campagne c6.

**Options.**
- **(a)** « Démontré » est réservé à l'attestation humaine. `refute` ne fait que rétrograder (rang).
- **(b)** Une règle versionnée dont la précision mesurée dépasse un seuil fixé par la propriétaire peut sortir un couple
  du calcul des hypothèses. Le retrait est inscrit au certificat.
- **(c)** Aucun automatisme : les classes ne sont que des rangs.
- **(d)** (ajoutée par l'orchestrateur après les mesures) **Qualifier sans retirer.**
  - La classe d'un couple (provenance O2, classe O3) qualifie l'appui dans la preuve. C'est O3.Q2 (a) : aucune valeur
    de statut nouvelle dans K, et le noyau n'est pas modifié.
  - Rien n'est retiré du calcul. La présentation range « autres conclusions » les codes dont **toutes** les preuves
    reposent sur un couple d'une classe faible déclarée, par exemple un pivot polysémique DBnary seul ou une casse
    repliée.
  - Les codes restent accessibles, et la qualification figure au certificat.

**Conséquences.**
- **Sous (a) et (c)**, O3 ne change pas les codes produits pour le choix des sens des noms. En effet, G1 (F-26) interdit
  qu'un rang modifie l'ordre des candidats des atomes `nom`. Le gain se limite alors aux vues de présentation et au
  classement. La seconde exigence de F-16 (ne pas garder indéfiniment une erreur connue) ne peut alors être tenue que par
  une relecture humaine, couple par couple.
- **Sous (b) avec un seuil strict**, presque rien ne qualifie aujourd'hui. Avec un seuil d'environ 80 %, O2-r
  qualifierait, mais il retire 22 % des couples vrais du calcul. Les conclusions qui en dépendent sont alors perdues
  pour tout le monde, et pas seulement présentées à part.
- **Sous (d)**, le gain de précision porte sur les codes **proposés**, et il est mesurable dans c6 (abstention × K).
  Aucune conclusion n'est perdue, aucune garantie n'est touchée et aucun seuil de démonstration n'est requis. En
  revanche, F-16 (« ne pas conserver indéfiniment une erreur connue ») n'est tenue qu'en présentation : l'erreur reste
  dans le calcul.
- **Ce que (b) et (d) ne permettent jamais**, au regard des garanties du 14/12 :
  - retirer un appui ne fait que retirer des preuves (F-0, B5) ;
  - aucune conclusion ne devient plus forte ;
  - en monde ouvert, l'absence d'un couple n'est pas une négation ;
  - le retrait ou la qualification ne tient pas au rang, mais à une classe définie par une règle ;
  - rien n'est définitif.

**Recommandation : (d) maintenant, et (b) avec un seuil strict pour plus tard, avec le vocabulaire de (a).**
- (d) donne le gain mesurable demandé le 16/12 sans rien retirer ni rien démontrer. Il entre dans c6 comme variante
  de l'abstention. Le protocole de c6 passe alors en version 2 avant le tirage, la version 1 étant conservée.
- (b) reste le cadre du retrait effectif. Une règle n'est jamais dite « démontrer » : la classe s'appelle
  `refute_par_regle(R, Version)`. Elle ne sort un couple du calcul des hypothèses que si **toutes** ces conditions sont
  réunies :
  1. le seuil est fixé **avant** la mesure. Proposition : borne haute de Wilson à 95 % du taux d'erreur de la règle
     ≤ 5 %, mesurée sur un échantillon tiré hors des unités qui ont servi à écrire la règle ;
  2. les unités `refute` reçoivent une contre-annotation humaine avant tout retrait effectif (O3.Q8 (a)), avec les
     moyens de A2 ;
  3. le couple reste dans K, au statut `proposee`. Le retrait est inscrit au certificat, et la vue sans la règle reste
     toujours calculable (ablation publiée) ;
  4. un test montre qu'aucune conclusion négative n'apparaît du fait d'un retrait ;
  5. la règle est retirée si une mesure ultérieure dépasse le seuil.

  Première candidate : la casse repliée, quand l'effectif le permettra.

**Bloque :**
- (d) : la variante « qualification » de c6, et son passage en production ;
- (b) : le passage en production d'une politique de rétention qui retire (R2, R3, O2), le choix O3.Q7 et O3.Q9 (b).

**Ne bloque pas** les prototypes ni leurs mesures.

### A2. Qui fait la contre-annotation humaine, et comment (CAH.Q1, Q2, Q4, Q7 ; SEL.Q1 = CAH.Q11) — opérationnel, avec un volet scientifique (le dispositif)

**Résultats disponibles.** Charges estimées par CAH § 7, avec des temps unitaires non mesurés :

| dispositif | 10 % | 15 % |
|---|---|---|
| A (un humain, second lecteur ciblé) | 36,4 h | 45,5 h |
| B (deux humains indépendants) | 55,7 h | 74,4 h |
| C (un humain seul) | 22,0 h | 28,4 h |

- Le dispositif A est biaisé vers les agents. Le biais est calculé, par exemple : erreur réelle 0,30, mesurée 0,25 à
  0,27.
- Le dispositif C ne mesure pas la fiabilité de l'humain.
- Le jeu de sélection (SEL) demande environ 11 000 jugements par annotateur. La proposition de SEL (deux agents et un
  arbitre, un quart relu par un humain) donne environ 2 750 jugements humains, non chiffrés en heures.

**Options et recommandation.**

| question | options | recommandation |
|---|---|---|
| CAH.Q1 qui | (a) la propriétaire ; (b) externes ; (c) un externe en H1, la propriétaire en arbitre de dernier recours (lecture première puis finale, F-22 (b)) ; (d) un humain par compétence | **(c)**. En (a), la propriétaire connaît les chiffres attendus : l'aveugle est incomplet. Si aucun externe n'est disponible à court terme, (a) reste possible, déclaré « non aveugle » : c'est à elle d'en décider. |
| CAH.Q2 combien | A, B, C | **A**, avec un test-retest de 10 % à 7 jours ou plus, et l'erreur publiée aussi selon H1 seul (C13). |
| CAH.Q4 conditions | bénévolat, forfait horaire, convention | Pas de recommandation sur le montant. À régler en tout cas : les licences des textes remis (Joconde LO 2.0, Chicago CC BY 4.0, Cleveland CC0 le permettent ; à vérifier pour RKD et Wikidata), la confidentialité, des codes d'annotateur et jamais de noms dans le dépôt. |
| CAH.Q7 ordre | P1 et c5 d'abord ; ou le banc d'abord | **P1 et c5 d'abord** (recommandation du bilan). Le banc vient après, quand B8 sera tranché. |
| SEL.Q1 = CAH.Q11 jeu de sélection | (a) deux agents isolés et un arbitre, un quart relu par un humain ; (b) deux humains sur tout le jeu ; (c) humains en français, agents en anglais | **(a)**, par le même H1. L'option (c) donne 0 % d'humains en anglais : elle ne tient la lettre de F-21 (« par campagne ») que si la campagne n'est pas comptée par langue. Elle n'est pas recommandée. |

**Bloque :**
- toute contre-annotation F-21 (b), donc toute publication de chiffres « validés » ;
- X7.0, et par lui X7.2 à X7.11 ;
- le retrait effectif par O3 (A1, condition 2).

### A3. Taille des échantillons et seuil fixé avant les chiffres (CAH.Q3, CAH.Q10) — scientifique

**Résultats disponibles.**
- Intervalle de Wilson à 10 % d'erreur observée : il fait 27 points pour n = 20 et 12 points pour n = 92.
- À 10 %, c5 (20 éléments) et G0 (26 éléments) ne donnent qu'un ordre de grandeur.
- Un plancher de 40 éléments pour G0, c5 et X7.1 donne 409 éléments à 10 % (dispositif A : 39,1 h) et 565 à 15 %
  (46,5 h).
- La couverture totale de c5 et de G0 coûte environ 19,5 h.
- Ces effectifs viennent du bilan. Ils seront recalculés sur les populations retrouvées avant le tirage : c'est une
  tâche de l'orchestrateur, et elle ne change pas les options.

**Options.**
- CAH.Q3 : 10 % ; 15 % ; un plancher de 40 éléments ; la couverture totale de c5 et de G0. Le plancher et la couverture
  totale dépassent la lettre de F-21. Il faut l'accord explicite de la propriétaire, sans rouvrir F-21 : il s'agit de
  plus de contre-annotation, non de moins.
- CAH.Q10 : fixer ou non, **avant** de voir les chiffres, un seuil qui déclenche une révision de la consigne et une
  réannotation.

**Recommandation.**
- **CAH.Q3** : 10 % par campagne, avec un plancher de 40 éléments pour c5, G0 et X7.1.
- **CAH.Q10** : oui, fixer le seuil maintenant. Proposition : réviser la consigne et réannoter la campagne si la borne
  **basse** de Wilson à 95 % du taux d'erreur relevé par l'humain sur les éléments où les agents s'accordaient dépasse
  5 %.
  - La borne basse sert à déclencher sur une erreur établie, non sur l'incertitude. Une borne haute déclencherait à tout
    coup sur les petits échantillons.
  - Dans tous les cas, l'intervalle est publié.

**Bloque** le tirage des feuilles et l'interprétation des résultats.

### A4. Le jeu de sélection : granularité, textes, liste d'exclusion (SEL.Q5, SEL.Q4) — scientifique (Q5), opérationnel (Q4)

**Résultats disponibles.**
- Accord inter-annotateur publié sur des tâches de sens comparables : de 0,67 à 0,85 selon la granularité, et 0,37
  seulement pour des mots-clés Iconclass alignés vers l'AAT.
- Licences compatibles :
  - Joconde : 8 779 notices avec description, Licence Ouverte 2.0 ;
  - Chicago : 998 cartels, CC BY 4.0 ;
  - Cleveland : 15 123 cartels, CC0.
- La liste d'exclusion exige les identifiants des textes de **tous** les bancs, y compris ceux de qualification. Or le
  côté développement n'a pas le droit de les ouvrir.

**Options et recommandation.**
- **SEL.Q5** : (a) synset de K ; (b) synset avec plusieurs sens acceptables (A@1 ou P) ; (c) supersens.
  **Recommandation : (b) comme métrique principale, (c) en mesure complémentaire.** C'est le moins exposé au plafond
  d'accord, sans perdre la finesse dont dépend le codage Iconclass.
- **SEL.Q4, textes** : Joconde, Chicago et Cleveland, par tirage disjoint de tous les bancs. **Recommandation : oui.**
- **SEL.Q4, détenteur de la liste.** Trois options :
  - (i) la propriétaire fournit la liste ;
  - (ii) un agent isolé, du côté qualification, reçoit les seuls fichiers d'entrée des bancs scellés. Il rend
    uniquement les empreintes des textes normalisés (fonction à sens unique, sans identifiant, étiquette ni référence).
    Le côté développement ne reçoit que ces empreintes ;
  - (iii) on renonce à l'exclusion : ce n'est pas acceptable, il y a un risque de fuite.

  **Recommandation : (ii).** Elle demande une autorisation explicite de la propriétaire, parce que c'est une exception
  encadrée à la séparation du § 3 de `ORGANISATION_AGENTS.md`.

**Bloque** X7.0 : le guide, les métriques préinscrites et le tirage.

### A5. Position sur DBnary et le partage à l'identique (LIC.Q1, LIC.Q4 = SEL.Q6) — juridique

**Résultats disponibles.**
- Le site de DBnary annonce CC BY-SA 4.0. Les dépôts Zenodo annoncent CC BY 4.0. Le Wiktionnaire est sous CC BY-SA 4.0
  et GFDL.
- Lecture de LIC, qui n'est pas un avis juridique : une extraction ne peut pas être plus permissive que sa source.
- DBnary français est déjà dans K. O3 en dépend.

**Options.**
- **LIC.Q1** : (a) traiter DBnary comme CC BY-SA 4.0, dans une couche séparée, et demander confirmation à l'auteur ;
  (b) s'appuyer sur la licence de Zenodo ; (c) renoncer, ce qui rouvrirait F-16.
- **LIC.Q4** : (a) accepter les couches SA avec `NOTICES` ; (b) n'accepter aucune ressource SA, ce qui rouvrirait
  F-16 ; (c) DBnary seul.

**Recommandation.**
- **LIC.Q1 (a)** : la propriétaire écrit à l'auteur, ou désigne qui le fait. L'orchestrateur prépare un brouillon de
  message sans aucune information personnelle. Aucun agent n'écrit à un tiers.
- **LIC.Q4 (c) maintenant** : DBnary seul, en couche séparable avec `NOTICES`. Toute autre ressource SA (fastText,
  WoNeF, wordnets SA d'OMW) se décide au cas par cas, quand son gain est mesuré (B3, B4, B10).

**Bloque :**
- la lecture en production de DBnary anglais (O5) ;
- la diffusion de K.

**Ne bloque ni** l'usage interne **ni** la mesure.

---

## 2. Arbitrages différés : aucun n'est nécessaire maintenant

Chacun a son déclencheur. L'orchestrateur le soumettra quand le déclencheur approchera, avec les résultats obtenus
d'ici là.

| n° | questions | nature | déclencheur | état et recommandation provisoire |
|---|---|---|---|---|
| B1 | O3.Q7 politique de rétention R1/R2/R3 | S | les courbes précision/couverture M1 à M4 des prototypes (en cours) | La source recommande de mesurer les trois et de choisir après la courbe. R2 et R3 supposent A1. |
| B2 | O3.Q9 portée sur WOLF seul | S | après le prototype A | (a), classement seulement, dans un second temps. (b) supposerait A1. |
| B3 | LIC.Q6 seuil de gain pour DBnary anglais (O5) | S | **avant** le lancement du prototype C : un critère d'acceptation se fixe avant la mesure | Pas de valeur proposée tant que A et B ne sont pas mesurés. |
| B4 | O3.Q6, SEL.Q2, LIC.Q8 : artefacts appris, figés, hors ligne (encodeurs, borne neuronale, fastText) | S, L | avant X7.8 ou X7.11 | Statu quo : aucun artefact appris. Une seule décision de principe couvrira les trois questions. |
| B5 | SEL.Q3 restriction des sens admissibles | S | après X7.9 | Déjà cadrée par la garantie du 14/12 : aucune exclusion définitive au seul motif du rang. Seule une hypothèse déclarée (`lecture_sens`) resterait discutable. |
| B6 | SEL.Q7 usage des corpus RKD, Wikidata, Joconde | S | avant X7.2 | (a) partition par identifiant et empreinte. |
| B7 | SEL.Q8 les quatre conditions de « évaluée indépendamment » | S | avant X7.9 | Conditions proposées par SEL § 4.8, à confirmer à ce moment-là. |
| B8 | CAH.Q6 forme (mode V ou E), CAH.Q12 population du banc | S | avant la contre-annotation du banc (après P1 et c5) | Mode V. N = 1 440 plutôt que 660 : l'option à 660 sort de la lettre de F-21. |
| B9 | LIC.Q3 séparation de la table E3 et du jeu d'annotations, LIC.Q5 relecture juridique, LIC.Q9 UDPipe 1 (NC) dans la V1 | L | avant toute diffusion de K, de la table E3 ou des annotations (V1) | Q3 : (a) identifiants et jugements seuls, et deux versions du jeu d'annotations. Q5 : oui, avant la V1. Q9 : exclure UDPipe 1 de la V1 diffusée ; le remplaçant se choisit par mesure, après clarification de la licence de Stanza. Tout nouvel analyseur est une nouvelle dépendance, donc une décision de la propriétaire. |
| B10 | LIC.Q2 WoNeF | L | avant le diagnostic O7 (verbes, adjectifs) | (b) usage interne pour mesurer, puis (a) écrire aux auteurs si l'apport est établi. |

---

## 3. Choix pris par l'orchestrateur

Ce sont des choix techniques, ou des maintiens du statu quo. Ils sont réversibles. Aucun ne touche une garantie,
une licence ou un critère d'acceptation.

| n° | question | choix | justification |
|---|---|---|---|
| C1 | O3.Q10 catégories | Noms d'abord (prototype A). Verbes et adjectifs par un diagnostic O7 séparé. | F-16 (O7) interdit d'extrapoler les résultats nominaux. Les verbes ont 18,5 synsets par lemme. |
| C2 | O3.Q2 statut K des classes | (a) Aucune nouvelle valeur de statut : les classes qualifient la preuve d'un fait `proposee`. | Statu quo. (b) toucherait au treillis des statuts de K ; l'orchestrateur ne la propose pas. |
| C3 | O3.Q3 gloses et liens de sens de DBnary | (a), déjà appliquée. | Réglée par F-17 : signal expérimental, toujours rapporté en ablation (variante O3-A+). |
| C4 | O3.Q4 DBnary anglais | (a) Prototype C hors de K, sur échantillon, après A et B. | Étude de pertinence autorisée par F-16. L'intégration relève de A5 et de B3. |
| C5 | O3.Q5 fichier OMW du Wiktionnaire | Ne pas l'employer. | LIC a lu la licence (CC BY-SA 3.0, GFDL, 2013) et juge le fichier redondant avec DBnary. Les sources n'établissent pas qu'O3 et LIC parlent du même fichier ; la question se rouvre seulement si O7 en a besoin. |
| C6 | LIC.Q7 triangulation par wordnets étrangers (O6) | Pas maintenant. | LIC le recommande : gain et bruit inconnus, erreurs de pivot recopiées. |
| C7 | SEL.Q8 noms des classes RG1 à RG4 | Dans tout nouveau document : « rang 1 », « rangs 2-3 », « rang ≥ 4 ». | Le mot « plausibilité » est réservé à une méthode évaluée indépendamment (cadre du 14/12). Les conditions relèvent de B7. |
| C8 | SEL.Q9 « classement historique » | **Correction de la prémisse.** Voir l'encadré sous la table. | La définition de SEL (§ 4.6) est corrigée dans le document. |
| C9 | SEL.Q10 ordre de X7.0 et X7.1 | X7.0 démarre dès que A2 et A4 sont tranchés, sans attendre la version finale de B2. X7.1 a déjà une version de développement (§ 0.2). | La sélection est le levier mesuré en anglais. Les mesures de B2 attendront sa version finale, comme SEL le prévoit. |
| C10 | CAH.Q5 outil | (a) Feuilles TSV pour le pilote. Le choix final est revu après le pilote. | Aucune dépendance nouvelle ; c'est ce que la source recommande. |
| C11 | CAH.Q8 E3 dans X7.1 | Pas de contre-annotation de E3 dans X7.1. | G0 couvre E3 (F-18.D6). La consigne E3 de X7.1 n'était pas indépendante (D-4). |
| C12 | CAH.Q9 campagnes « perdues » | Les deux branches de l'alternative deviennent possibles, et on fait les deux. | Les campagnes passées sont contre-annotées sur leurs populations archivées et vérifiées. La nouvelle campagne de codage libre est conçue avec sa contre-annotation dès le départ (F-21, par campagne). |
| C13 | CAH.Q13 dispositif A, cas « H1 = agents ≠ H2 » | (a) Un troisième lecteur à l'aveugle. On publie toujours aussi l'erreur selon H1 seul, et l'écart obtenu en attribuant le cas aux agents ou à H2. | Le choix est conforme à F-22 (b) et sans objet si A2 retient B. Le biais est publié, non corrigé en silence. |
| C14 | CAH.Q14 unité de tirage | « Grappe ∩ cellule ». | Voir l'encadré sous la table. |

**C8 en détail.** La politique `historique` range les candidats par `msort` des termes `(L-Hs)-Ap` :
1. le plus petit nombre d'hypothèses d'abord ;
2. puis l'ordre standard des termes sur les hypothèses ;
3. puis sur l'appui.

Ce n'est **pas** « l'appui de rang minimal ». Il n'y a pas non plus d'ordre de repli par fréquence. Le « 0/19 » de X7.10
pour la première preuve en est cohérent. B3, la ligne de base de SEL, est donc la politique `historique` telle que
`docs/POLITIQUE_PREFERENCE.md` § 4.1 la définit.

**C14 en détail.** Le nombre de grappes tirées g_h est fixé avant le tirage. Ainsi π_i = (g_h/G_h) × min(k, m_g)/m_g est
exact. L'effectif réalisé est aléatoire et déclaré. Une simulation contre un tirage exact le vérifie avant le tirage.

---

## 4. Ce que l'orchestrateur fait sans attendre

- **Récupération constructive du compilateur.** Le lot 1 est en cours : renvoi biblique sans verset, libellé réduit à
  un verbe. Il sera adjugé intégralement avant toute acceptation.
- **Prototypes O1, O2, O3-A.** La classification et l'évaluateur indépendant sont en cours. Les mesures M1 à M4
  alimentent A1 et B1.
- **F-5 (a) et le protocole 1.3.** La mesure demandée avant la fusion est en cours : calcul complet, délai et budget.
- **Archivage reproductible des campagnes et rapport de conservation.**
- **Nouvelle campagne de codage libre, comparable à la base du 14/12.** Les gains seront ventilés par abstention, par
  correction de K, par compilation et par sélection de preuve. La contre-annotation est prévue dès la conception (C12) ;
  son exécution attend A2 et A3.
- **Recalcul des effectifs de CAH** sur les populations retrouvées (A3).
